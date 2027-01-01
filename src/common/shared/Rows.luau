--!strict
-- Things and rewards that are not in our own lists, because only the Extras of a server know them (see Common.Extras). The server learns them
-- at its start and shows clients a row once somebody has the thing. Our lists never contain them, so nothing that goes through a list can
-- roll, sell, count or display one by accident. Their kinds begin with Prefix. One that nobody knows is still a thing, with a plain look.
local HttpService = game:GetService("HttpService")

local Rows = {}

Rows.Prefix = "X_"
Rows.Attribute = "Shown" -- on this module, for clients

export type Raw = { name: string, rarity: string?, value: number?, size: { number }?, color: string?, shape: string?, food: boolean?, heavy: boolean?, slot: string?, text: string?, from: string? }

local raws: { [string]: Raw } = {} -- as the server was told
local things: { [string]: any } = {} -- rows like those in Items
local goods: { [string]: any } = {} -- rows like those in Shop
local shown: { [string]: Raw } = {}

local PLAIN: Raw = { name = "Something odd", rarity = "Rare", value = 30, size = { 1.2, 1.2, 1.2 }, color = "F4EFE2", shape = "Block" }

function Rows.is(kind: any): boolean
	return type(kind) == "string" and string.sub(kind, 1, #Rows.Prefix) == Rows.Prefix
end

local function thing(raw: Raw): any
	local size = raw.size or PLAIN.size :: { number }
	return {
		name = raw.name, rarity = raw.rarity or "Rare", value = raw.value or 30, size = Vector3.new(size[1], size[2], size[3]), color = Color3.fromHex(raw.color or "F4EFE2"),
		shape = raw.shape or "Block", food = raw.food, heavy = raw.heavy, odds = 0, alone = true, -- alone: it never mutates and nothing else turns up in its place
	}
end

local function add(kind: string, raw: Raw)
	if raw.slot then
		goods[kind] = {
			id = kind, section = if raw.slot == "Title" then "Style" elseif raw.slot == "Keepsake" then "Keepsake" else "Capsule", name = raw.name, words = if raw.slot == "Title" then raw.name else nil,
			text = raw.text or "", price = {}, slot = raw.slot, color = raw.color, earned = raw.from or "",
		}
	else
		things[kind] = thing(raw)
	end
end

-- On the server: what there is. Anything without our prefix is ignored.
function Rows.learn(list: { [string]: Raw })
	for kind, raw in list do
		if Rows.is(kind) and type(raw) == "table" and type(raw.name) == "string" then
			raws[kind] = raw
			add(kind, raw)
		end
	end
end

function Rows.forget() -- for tests
	table.clear(raws)
	table.clear(things)
	table.clear(goods)
	table.clear(shown)
end

-- On the server: somebody has these, so the screens need to know them. Kinds of our own lists cost nothing.
function Rows.show(kinds: { string })
	local new = false
	for _, kind in kinds do
		if Rows.is(kind) and raws[kind] and not shown[kind] then
			shown[kind], new = raws[kind], true
		end
	end
	if new then
		pcall(function() -- never worth an error: without it screens show a plain thing
			script:SetAttribute(Rows.Attribute, HttpService:JSONEncode(shown))
		end)
	end
end

-- The row of a thing. Always one for our prefix, never one for anything else.
local plain: any = nil
function Rows.thing(kind: any): any
	if not Rows.is(kind) then
		return nil
	end
	plain = plain or thing(PLAIN)
	return things[kind] or plain
end

-- A title or the like. Nil when nobody knows it, then nobody wears it either.
function Rows.good(id: any): any
	return if type(id) == "string" then goods[id] else nil
end

-- What of this somebody owns, for the shop shelves.
function Rows.goods(owned: { [string]: number }): { any }
	local list = {}
	for id, item in goods do
		if (owned[id] or 0) > 0 then
			table.insert(list, item)
		end
	end
	table.sort(list, function(a, b)
		return a.id < b.id
	end)
	return list
end

-- Lets one of our lists answer for these, without ever being in it.
Rows.meta = { __index = function(_: any, kind: any): any
	return Rows.thing(kind)
end }

-- On clients: what the server has shown so far, and everything after that.
function Rows.watch()
	local function read()
		local text = script:GetAttribute(Rows.Attribute)
		local ok, list = pcall(function()
			return HttpService:JSONDecode(text :: string)
		end)
		for kind, raw in if ok and type(list) == "table" then list else {} do
			add(kind, raw)
		end
	end
	script:GetAttributeChangedSignal(Rows.Attribute):Connect(read)
	read()
end

return Rows
