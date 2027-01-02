--!strict
-- INDEX: the ring binder with everything there is to discover. The left page shows one page of it, the right one what was chosen. What nobody
-- has found yet is a dark card with "???": the server only says how rare it is. After assets/previews/ui/Concept_Index_A.png.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Common = ReplicatedStorage:WaitForChild("Common")
local Index = require(Common:WaitForChild("Index")) :: any
local Items = require(Common:WaitForChild("Items")) :: any
local Jokes = require(Common:WaitForChild("Jokes"))
local Mutations = require(Common:WaitForChild("Mutations")) :: any
local Shop = require(Common:WaitForChild("Shop"))
local OfficeText = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("OfficeText"))
local Wishes = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Wishes"))
local Client = script.Parent
local Icons = require(Client:WaitForChild("Icons"))
local ItemCard = require(Client:WaitForChild("ItemCard"))
local Kit = require(Client:WaitForChild("Kit"))
local Shelf = require(Client:WaitForChild("Shelf"))
local Ui = require(Client:WaitForChild("Ui"))

local IndexView = {}
IndexView.Maps = "Maps" -- the page with one card for every place. A card leads to the page of its place. The server does not know this page
local make, CUT, hex = Ui.make, Kit.CUT, Color3.fromHex
local CENTER, LEFT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Left
local WORDS = OfficeText.Index
local DARK = hex("4A4D55")

export type Seen = { id: string, count: number, best: number, day: number }
export type Page = { id: string, open: { Seen }, locked: { number } }
export type Total = { have: number, of: number, times: number?, face: string? } -- times: contracts there. face: the rarest thing they have from there
export type Totals = { have: number, of: number, pages: { [string]: Total }, more: number? } -- pages: only those they may know about. more: so many other places
export type Act = { tab: (string) -> (), close: () -> (), page: (id: string) -> () }
export type View = { panel: Frame, show: (boolean) -> (), totals: (Totals, bonus: any) -> (), draw: (Page?) -> (), leaves: ({ any }) -> (), at: () -> string, step: (by: number) -> (), turn: (id: string) -> () }
type Spot = { seen: Seen?, rank: number, own: any?, map: { page: any, total: Total }? } -- own: the row of a loose leaf, as the server sent it. map: on the page of the maps

-- The tabs along the upper edge, each opens the first page of its kind.
local PARTS = {
	{ page = "General", icon = "Box", color = CUT.Orange }, { page = "@", icon = "Map", color = CUT.Leaf }, { page = "Mutations", icon = "Sparkles", color = CUT.Lilac }, { page = "Monsters", icon = "Monster", color = CUT.Sky },
	{ page = "Catches", icon = "Paw", color = CUT.Orange }, { page = "Objectives", icon = "Contract", color = CUT.Mustard }, { page = "Problems", icon = "Flame", color = CUT.Coral }, { page = "Clashes", icon = "Broken", color = CUT.Sky }, { page = "Finds", icon = "Ghost", color = CUT.Teal }, { page = "Gear", icon = "Wrench", color = CUT.Lilac },
}
local ICONS = { X = "Broken", S = "Contract", B = "Monster", C = "Paw", O = "Contract", P = "Flame", F = "Ghost", T = "Cup", M = "Sparkles", I = "Box", G = "Wrench" }

local OBJECTIVES = {
	Photo = "Camera", Feed = "Burger", Pinata = "Broken", Catch = "Paw", Deliver = "Box", Wake = "Clock", Collect = "Bag", Guard = "Lifebuoy", Find = "Map", Rainbow = "Sparkles", Escort = "Steps", Swap = "Run", Assemble = "Wrench",
}

local PROBLEMS = {
	Gold = "Coins", Speed = "Run", Slippery = "Spill", Overtime = "Clock", Swap = "Bag", Friendship = "Heart", Invisible = "Ghost", Double = "Monster", Birthday = "Burger", Dance = "Steps", Bubbles = "Sparkles",
	GiantHeads = "Crown", LowGravity = "Mountain", Earthquake = "Broken", Lag = "Wrench", Tag = "Paw", Flood = "Lifebuoy", TrafficLight = "Calendar",
	Snow = "Mountain", Loudspeaker = "Steps", Quiz = "Contract", Meeting = "Clock",
}

local function icon(entry: Index.Entry): string
	return if entry.kind == "O" then (OBJECTIVES :: any)[entry.of] or ICONS.O elseif entry.kind == "P" then (PROBLEMS :: any)[entry.of] or ICONS.P else (ICONS :: any)[entry.kind]
end

-- An active item or ability looks here as it does in the shop.
local function goods(parent: Instance, entry: Index.Entry, at: UDim2, size: number): boolean
	local item = if entry.kind == "G" then Shop.get(entry.of) else nil
	if item then
		Icons.goods(parent, item, at, size)
	end
	return item ~= nil
end

-- The picture of an entry, for this screen and for others that show something new.
function IndexView.picture(parent: Instance, entry: Index.Entry, at: UDim2, size: number)
	if entry.kind == "I" or entry.kind == "T" or entry.kind == "M" then
		local view = ItemCard.window(parent, 0, 0, size, size)
		view.AnchorPoint, view.Position = Vector2.new(0.5, 0.5), at
		ItemCard.fill(view, if entry.kind == "I" then entry.of elseif entry.kind == "T" then "Trophy" .. entry.of else "Mug", if entry.kind == "M" then { entry.of } else nil, 1.05)
	elseif not goods(parent, entry, at, size) and not ((entry.kind == "B" or entry.kind == "C") and Icons.being(parent, entry.of, at, size)) then
		Icons.paper(parent, icon(entry), at, size)
	end
end

-- The picture of a card on a loose leaf, if the server sent one.
local function pictured(parent: Instance, own: any, at: UDim2, size: number): boolean
	if type(own.picture) ~= "string" or string.sub(own.picture, 1, 13) ~= "rbxassetid://" then
		return false
	end
	make("ImageLabel", { Name = "Picture", AnchorPoint = Vector2.new(0.5, 0.5), Position = at, Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, Image = own.picture, ScaleType = Enum.ScaleType.Fit }, parent)
	return true
end

local function part(page: any): number
	for i, one in PARTS do
		if one.page == page.id or (one.page == "@" and page.group == "Places") then
			return i
		end
	end
	return 1 -- special things and trophies stand beside the general ones
end

local function percent(share: number): string
	return `+{math.floor(share * 100 + 0.5)}%`
end

function IndexView.new(gui: ScreenGui, act: Act): View
	local desk = Kit.desk(gui, "Index")
	local panel = desk.panel
	local pages: { any } = {} -- see gather
	local loose: { any } = {} -- the loose leaves behind them, see leaves
	local at = 1 -- the page, as a number in pages
	local spots: { Spot } = {}
	local chosen = 1
	local totals: Totals? = nil
	local loading = true
	local open: (number) -> ()

	-- All pages they may see. The pages of the places come right after the one with all maps, and none they have not been to is among them.
	local function gather()
		pages = {}
		local among = false
		for _, page in Index.Pages do
			if page.group == "Places" and not among then
				among = true
				table.insert(pages, { id = IndexView.Maps, name = WORDS.Maps, group = "Places", entries = {}, maps = true })
			end
			if page.group ~= "Places" or (totals and totals.pages[page.id]) then
				table.insert(pages, page)
			end
		end
		for _, one in loose do
			table.insert(pages, { id = one.id, name = one.name, group = "Leaves", entries = {}, leaf = true, have = one.have, of = one.of, line = one.line })
		end
	end
	gather()
	-- The page before or after this one. The places are one floor below: from there one goes on to the next place, and back to all maps.
	local function beside(by: number): number
		local below = pages[at].place ~= nil
		local i = at
		repeat
			i = (i - 1 + by) % #pages + 1
		until if below then pages[i].maps or (by > 0 and pages[i].place ~= nil) or pages[i].group ~= "Places" else pages[i].place == nil
		if below and pages[i].group ~= "Places" then -- behind the last place
			for number, page in pages do
				i = if page.maps then number else i
			end
		end
		return i
	end
	local function turn(id: string)
		for number, page in pages do
			if page.id == id then
				open(number)
				return
			end
		end
	end

	-- From the back to the front: tabs, covers, pages, rings.
	local parts: { Kit.Press } = {}
	for i, one in PARTS do
		local key = Kit.press(panel, "", 214 + (i - 1) * 46, 42, 43, 52, one.color, CUT.Ink, 15, function()
			for number, page in pages do
				if one.page == page.id or (one.page == "@" and page.group == "Places") then
					open(number)
					return
				end
			end
		end)
		key.key.Name = one.page
		key.key:SetAttribute("Sfx", "PageFlip")
		Icons.paper(key.face, one.icon, UDim2.new(0.5, 0, 0, 19), 34)
		parts[i] = key
	end
	local tabs = Kit.tabs(panel, 688, 124, Kit.Own, act.tab)
	tabs.set("Index")
	Kit.piece(panel, "Scrap", 6, 76, 702, 370, hex("A3283C"), 0, 0, 7)
	Kit.piece(panel, "Paper", 16, 84, 340, 354, Kit.WHITE, 0.2, 0, 3)
	Kit.piece(panel, "Paper", 358, 84, 340, 354, Kit.WHITE, -0.2, 0, 3)
	for i = 0, 7 do
		Kit.art(panel, "Ring", 338, 96 + i * 42, 38, 21)
	end
	Kit.scraps(panel, WORDS.Title, 22, 16, 52)
	local tag = Kit.piece(panel, "Scrap", 678, 12, 84, 40, CUT.White, 2, 0, 4)
	Kit.box(tag.face, 8, 15, 9, 9, CUT.Coral, 5)
	local share = Kit.text(tag.face, "", 17, 0, 64, 40, 21, CUT.Red, CENTER, Kit.COMIC)
	Kit.close(panel, 768, 4, act.close)

	-- The left page
	local name = Kit.marker(panel, "", 66, 92, 236, 36, 22)
	local function arrow(x: number, turn: number, by: number): Kit.Press
		local press = Kit.press(panel, "", x, 89, 42, 42, CUT.White, CUT.Ink, 20, function()
			open(beside(by))
		end)
		press.key.Name = if by > 0 then "Next" else "Before"
		press.key:SetAttribute("Sfx", "PageFlip")
		Icons.sign(press.face, "Back", UDim2.fromScale(0.5, 0.5), 20, CUT.Ink).Rotation = turn
		return press
	end
	arrow(26, 0, -1)
	arrow(304, 180, 1)
	local shelf: Shelf.View
	local drawRight: () -> ()
	local W, H = 100, 104
	shelf = Shelf.new(panel, 28, 134, 318, 238, 3, W + 2, H + 6, function(parent)
		local mine, drawn = 0, nil :: Spot?
		local card = ItemCard.new(parent, W, H, function()
			local spot = spots[mine]
			if spot and spot.map then
				turn(spot.map.page.id)
				return
			end
			chosen = mine
			shelf.refresh()
			drawRight()
		end)
		local cover = make("Frame", { Name = "Cover", Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(W - 6, H - 31), BackgroundTransparency = 1, ZIndex = 4 }, card.base)
		local function plain(spot: Spot) -- everything that has no model here: its sign, and the dark card of what is unknown
			cover:ClearAllChildren()
			local entry = if spot.seen then Index.Rows[spot.seen.id] else nil
			if spot.map then
				local name = Kit.box(cover, 0, H - 56, W - 6, 25, CUT.White)
				name.BackgroundTransparency = 0.12
				local words = tostring(spot.map.page.name)
				local label = Kit.text(name, words:upper(), 3, 0, W - 12, 25, Kit.size(words, W - 12, 15), CUT.Ink, CENTER, Kit.COMIC)
				label.TextWrapped, label.TextTruncate = true, Enum.TextTruncate.None
				if not spot.map.total.face then
					Icons.paper(cover, "Map", UDim2.new(0.5, 0, 0, 25), 42)
				end
				local times = spot.map.total.times or 0
				if times > 0 then
					Kit.text(cover, `x{times}`, W - 46, 1, 36, 16, 13, CUT.Ink, Enum.TextXAlignment.Right, Kit.COMIC)
				end
			elseif spot.own then
				if not pictured(cover, spot.own, UDim2.new(0.5, 0, 0, 24), 46) then
					Icons.paper(cover, spot.own.icon or "Contract", UDim2.new(0.5, 0, 0, 28), 44)
				end
				local label = Kit.text(cover, tostring(spot.own.name):upper(), 3, 44, W - 12, 31, Kit.size(tostring(spot.own.name), W - 14, 14, 2), CUT.Ink, CENTER, Kit.COMIC)
				label.TextWrapped, label.TextTruncate = true, Enum.TextTruncate.None
			elseif not entry then
				local dark = Kit.box(cover, 14, 8, W - 34, H - 46, DARK, 14)
				dark.Rotation = -2
				Kit.text(dark, WORDS.Unknown, 0, 0, W - 34, H - 46, 26, CUT.White, CENTER, Kit.HAND)
			elseif entry.kind ~= "I" and entry.kind ~= "T" and entry.kind ~= "M" then
				if (entry.kind == "B" or entry.kind == "C") and Icons.being(cover, entry.of, UDim2.new(0.5, 0, 0, 38), 74) then
					return
				end
				if not goods(cover, entry, UDim2.new(0.5, 0, 0, 24), 42) then
					Icons.paper(cover, icon(entry), UDim2.new(0.5, 0, 0, 28), 44)
				end
				local label = Kit.text(cover, entry.name:upper(), 3, 44, W - 12, 31, Kit.size(entry.name, W - 14, 14, 2), CUT.Ink, CENTER, Kit.COMIC)
				label.TextWrapped, label.TextTruncate = true, Enum.TextTruncate.None
			end
		end
		return {
			base = card.base, key = card.key,
			bind = function(spot: Spot, index: number)
				mine = index
				local entry = if spot.seen then Index.Rows[spot.seen.id] else nil
				card.bind("", if spot.map then `{spot.map.total.have}/{spot.map.total.of}` elseif entry and (entry.kind ~= "G" or spot.seen.count > 1) then `x{spot.seen.count - (if entry.kind == "G" then 1 else 0)}` else "", nil, { chosen = index == chosen })
				if spot.map then
					card.tint(if spot.map.total.have >= spot.map.total.of then CUT.Leaf else CUT.Sun, 0)
				elseif pages[at].maps then
					card.tint(CUT.Grey, 0)
				else
					card.tint(Items.Rarities[spot.rank].color, spot.rank)
				end
				if spot ~= drawn then -- picking a card binds all of them again, and nobody paints the same thing twice
					drawn = spot
					card.paint(nil, nil)
				end
				plain(spot)
			end,
			paint = function(spot: Spot)
				local entry = if spot.map then Index.Rows[spot.map.total.face or ""] elseif spot.seen then Index.Rows[spot.seen.id] else nil
				if entry and entry.kind == "I" then
					card.paint(entry.of, nil)
				elseif entry and entry.kind == "T" then
					card.paint("Trophy" .. entry.of, nil)
				elseif entry and entry.kind == "M" then
					card.paint("Mug", { entry.of })
				end
			end,
		}
	end)
	local count = Kit.text(panel, "", 32, 386, 74, 36, 26, CUT.Ink, CENTER, Kit.COMIC)
	local bar = Kit.box(panel, 108, 394, 124, 20, CUT.White, 10)
	make("UIStroke", { Color = CUT.Ink, Thickness = 3 }, bar)
	local fill = Kit.box(bar, 0, 0, 0, 20, CUT.Pine, 10)
	local burst = Kit.art(panel, "Burst", 238, 352, 108, 96)
	burst.Rotation = -6
	local prize = Kit.text(burst, "", 12, 20, 84, 56, 15, CUT.Ink, CENTER, Kit.COMIC)
	prize.TextWrapped, prize.TextTruncate = true, Enum.TextTruncate.None

	-- The right page
	local X = 384
	local view = ItemCard.window(panel, X + 58, 92, 180, 104)
	local large = make("Frame", { Name = "Large", Position = UDim2.fromOffset(X + 58, 92), Size = UDim2.fromOffset(180, 104), BackgroundTransparency = 1 }, panel)
	local title = Kit.marker(panel, "", X, 198, 300, 38, 24)
	local rows = {}
	for i, color in { CUT.Leaf, CUT.Sky, CUT.Lilac, hex("F2A0B4") } do
		local y = 240 + (i - 1) * 29
		local all = make("Frame", { Name = `Row{i}`, Position = UDim2.fromOffset(X + 6, y), Size = UDim2.fromOffset(288, 27), BackgroundTransparency = 1 }, panel)
		local label = Kit.piece(all, "Strip", 0, 0, 110, 26, color, 0, 0, 0)
		rows[i] = {
			all = all, word = Kit.text(label.face, "", 0, 0, 110, 26, 17, CUT.Ink, CENTER, Kit.COMIC),
			value = Kit.text(all, "", 122, 0, 166, 27, 19, CUT.Ink, LEFT, Kit.COMIC),
		}
		Kit.box(all, 118, 25, 170, 1.5, hex("CDBFA4"))
	end
	for i = 0, 15 do
		Kit.box(panel, X + 4 + i * 18.4, 361, 11, 2, CUT.Ink)
	end
	local line = Kit.text(panel, "", X + 4, 364, 292, 44, 17, CUT.Ink, CENTER, Kit.HAND)
	line.TextWrapped, line.TextTruncate = true, Enum.TextTruncate.None
	local bonusText = Kit.text(panel, "", X + 2, 410, 296, 20, 15, CUT.Pine, CENTER, Kit.PLAIN)

	local back = Kit.press(panel, WORDS.Maps:upper(), X - 8, 94, 64, 40, CUT.Leaf, CUT.Ink, 16, function()
		turn(IndexView.Maps)
	end)
	back.key.Name = "AllMaps"
	back.key:SetAttribute("Sfx", "PageFlip")

	local function unknown()
		title.Text = WORDS.Unknown
		local dark = Kit.box(large, 48, 4, 84, 96, DARK, 18)
		dark.Rotation = -3
		Kit.text(dark, WORDS.Unknown, 0, 0, 84, 96, 34, CUT.White, CENTER, Kit.HAND)
	end
	local function say(list: { { string } })
		title.TextSize, line.TextSize = Kit.size(title.Text, 268, 24), Kit.size(line.Text, 292, 18, 2)
		for i, row in rows do
			row.all.Visible = list[i] ~= nil
			if list[i] then
				row.word.Text, row.value.Text = list[i][1], list[i][2]
				row.value.TextSize = Kit.size(list[i][2], 164, 19)
			end
		end
	end
	-- Beside all maps: what they have seen of the world, or one dark card.
	local function drawWorld()
		local now = totals :: Totals
		local been, have, of, most, best = 0, 0, 0, 0, nil :: string?
		for _, page in pages do
			local one = if page.place then now.pages[page.id] else nil
			if one then
				been, have, of = been + 1, have + one.have, of + one.of
				if (one.times or 0) > most then
					most, best = one.times or 0, page.name
				end
			end
		end
		local more = now.more or 0
		line.Text = if more > 0 then WORDS.Elsewhere else WORDS.Everywhere
		if spots[chosen] and not spots[chosen].map then
			unknown()
			say({})
			return
		end
		title.Text = WORDS.Maps:upper()
		Icons.paper(large, "Map", UDim2.fromScale(0.5, 0.5), 104)
		local list = { { WORDS.Visited, `{been} / {been + more}` }, { WORDS.Things, `{have} / {of}` } }
		if best then
			table.insert(list, { WORDS.Favourite, best:upper() })
		end
		say(list)
	end

	drawRight = function()
		view:ClearAllChildren()
		large:ClearAllChildren()
		local spot = spots[chosen]
		local page = pages[at]
		local kind = if page.leaf or page.maps then "" else string.sub(page.entries[1], 1, 1)
		if page.maps and totals and not loading then
			drawWorld()
			return
		elseif not spot then
			title.Text, line.Text = "", if loading then WORDS.Loading else ""
			title.TextSize, line.TextSize = 24, Kit.size(line.Text, 292, 18, 2)
			for _, row in rows do
				row.all.Visible = false
			end
			return
		end
		if page.leaf then -- nothing here is worth anything, so there is only what it says
			local own = spot.own
			title.Text = if own then tostring(own.name):upper() else WORDS.Unknown
			title.TextSize = Kit.size(title.Text, 268, 24)
			line.Text = if own then "" else page.line or ""
			line.TextSize = Kit.size(line.Text, 292, 18, 2)
			for _, row in rows do
				row.all.Visible = false
			end
			if own then
				if not pictured(large, own, UDim2.fromScale(0.5, 0.5), 104) then
					Icons.paper(large, own.icon or "Contract", UDim2.fromScale(0.5, 0.5), 96)
				end
				local words = Kit.text(large, tostring(own.line or ""), -58, 150, 296, 190, Kit.size(tostring(own.line or ""), 290, 21, 6), CUT.Ink, CENTER, Kit.HAND)
				words.TextWrapped, words.TextTruncate, words.TextYAlignment, words.RichText = true, Enum.TextTruncate.None, Enum.TextYAlignment.Top, true
			else
				local dark = Kit.box(large, 48, 4, 84, 96, DARK, 18)
				dark.Rotation = -3
				Kit.text(dark, WORDS.Unknown, 0, 0, 84, 96, 34, CUT.White, CENTER, Kit.HAND)
			end
			return
		end
		local seen = spot.seen
		local entry = if seen then Index.Rows[seen.id] else nil
		local rarity = Items.Rarities[spot.rank]
		local list: { { string } } = { { WORDS.Rarity, rarity.id:upper() } }
		if entry and seen then
			title.Text = entry.name:upper()
			if entry.kind == "I" or entry.kind == "T" then
				ItemCard.fill(view, if entry.kind == "I" then entry.of else "Trophy" .. entry.of, nil, 1.05)
				table.insert(list, { WORDS.Price, if entry.kind == "I" and not Items.Special[entry.of] then `{Kit.money(rarity.least)} - {Kit.money(rarity.most)}` else Kit.money((Items.Rows[entry.of] or { value = seen.best }).value) })
			elseif entry.kind == "M" then
				ItemCard.fill(view, "Mug", { entry.of }, 1.05)
				local row = Mutations.Rows[entry.of]
				table.insert(list, { WORDS.Worth, `x{row.times}` })
				table.insert(list, { WORDS.Chance, `1 IN {Kit.money(math.floor(1 / row.chance + 0.5)):gsub("%$", "")}` })
			elseif not goods(large, entry, UDim2.fromScale(0.5, 0.5), 92) and not ((entry.kind == "B" or entry.kind == "C") and Icons.being(large, entry.of, UDim2.fromScale(0.5, 0.5), 118)) then
				Icons.paper(large, icon(entry), UDim2.fromScale(0.5, 0.5), 104)
			end
			if entry.kind == "G" then
				table.insert(list, { WORDS.Kind, if (Shop.get(entry.of) :: Shop.Item).section == "Items" then "ITEM" else "ABILITY" })
			end
			table.insert(list, { (WORDS.Count :: any)[entry.kind], tostring(seen.count - (if entry.kind == "G" then 1 else 0)) }) -- see Index.gear
			if (entry.kind == "I" or entry.kind == "T") and seen.best > 0 then
				table.insert(list, { WORDS.Best, Kit.money(seen.best) })
			end
			line.Text = entry.line or Jokes[entry.of] or ""
			local wish = if entry.kind == "C" then Wishes.of(entry.of) else nil
			if wish then
				line.Text = if seen.best > 0 then wish.index else WORDS.Wish
			end
		else
			unknown()
			local gain = Index.Prizes[spot.rank]
			table.insert(list, { WORDS.Prize, `{Kit.money(gain.money)} + {gain.xp} XP` })
			line.Text = (WORDS.How :: any)[kind]
		end
		say(list)
	end

	local function drawLeft()
		local page = pages[at]
		local mine = if totals then totals.pages[page.id] else nil
		name.Text = page.name:upper()
		name.TextSize = Kit.size(page.name, 206, 23)
		local have, of = if page.leaf then page.have elseif mine then mine.have else 0, if page.leaf then page.of else #page.entries
		if page.maps then
			have, of = 0, if totals then totals.more or 0 else 0
			for _, one in pages do
				have += if one.place then 1 else 0
			end
			of += have
		end
		count.Text = `{have}/{of}`
		back.base.Visible = page.place ~= nil
		count.TextSize = Kit.size(count.Text, 72, 26)
		fill.Size, fill.Visible = UDim2.fromOffset(math.max(20, 124 * have / math.max(1, of)), 20), have > 0
		prize.Text = (if have >= of then WORDS.Full else WORDS.Sales):format(percent(Index.PageSell))
		burst.Visible = not page.leaf and not page.maps -- it is worth nothing, and says so
		burst.ImageColor3 = if have >= of then CUT.Leaf else CUT.White
		local here = part(page)
		for i, key in parts do
			key.base.Position = UDim2.fromOffset(214 + (i - 1) * 46, if i == here then 28 else 42)
		end
	end

	open = function(number: number)
		at, chosen, loading = number, 1, true
		spots = {}
		shelf.set(spots, true)
		drawLeft()
		drawRight()
		act.page(pages[at].id)
	end

	-- The same page stays open when others come or go.
	local function again()
		local id = pages[at].id
		gather()
		for number, page in pages do
			if page.id == id then
				at = number
				drawLeft()
				return
			end
		end
		open(1)
	end

	Kit.keys(gui, panel, {
		[Enum.KeyCode.ButtonB] = act.close,
		[Enum.KeyCode.ButtonL1] = function()
			tabs.step(-1)
		end,
		[Enum.KeyCode.ButtonR1] = function()
			tabs.step(1)
		end,
		[Enum.KeyCode.ButtonL2] = function()
			open(beside(-1))
		end,
		[Enum.KeyCode.ButtonR2] = function()
			open(beside(1))
		end,
	})
	if Players.LocalPlayer then
		Ui.focus(panel, function()
			local first = shelf.cell(1)
			return if first and #spots > 0 then first.key else tabs.keys.Index
		end)
	end
	drawLeft()
	return {
		panel = panel, show = desk.show,
		totals = function(new, bonus)
			totals = new
			share.Text = `{math.floor(new.have / math.max(1, new.of) * 100)}%`
			local good = {}
			if bonus and bonus.sell > 0 then
				table.insert(good, `sales {percent(bonus.sell)}`)
			end
			if bonus and bonus.mutation > 0 then
				table.insert(good, `mutations {percent(bonus.mutation)}`)
			end
			bonusText.Text = if #good > 0 then WORDS.Bonus:format(table.concat(good, ", ")) else WORDS.NoBonus
			bonusText.TextSize = Kit.size(bonusText.Text, 292, 15)
			again()
		end,
		draw = function(page) -- nil: something went wrong, the page stays empty
			loading = false
			if page and page.id ~= pages[at].id then
				return -- somebody has turned the page meanwhile
			end
			spots = {}
			if pages[at].maps then
				for _, one in pages do
					if one.place and totals and totals.pages[one.id] then
						table.insert(spots, { rank = 1, map = { page = one, total = totals.pages[one.id] } })
					end
				end
				for _ = 1, if totals then totals.more or 0 else 0 do
					table.insert(spots, { rank = 1 })
				end
				chosen = math.clamp(chosen, 1, math.max(1, #spots))
				shelf.set(spots)
				drawRight()
				return
			end
			for _, own in if page then (page :: any).rows or {} else {} do
				table.insert(spots, { seen = { id = tostring(own.name), count = 1, best = 0, day = 0 }, rank = 1, own = own })
			end
			local leaf = spots[1] ~= nil
			for _, seen in if page then page.open else {} do
				if Index.Rows[seen.id] then
					table.insert(spots, { seen = seen, rank = Index.Rows[seen.id].rank })
				end
			end
			for _, rank in if page then page.locked else {} do
				table.insert(spots, { rank = rank })
			end
			table.sort(spots, function(a, b) -- what is known first, then by rarity
				if (a.seen ~= nil) ~= (b.seen ~= nil) then
					return a.seen ~= nil
				elseif a.rank ~= b.rank then
					return a.rank < b.rank
				end
				return if a.seen and b.seen and not leaf then a.seen.id < b.seen.id else false
			end)
			chosen = math.clamp(chosen, 1, math.max(1, #spots))
			shelf.set(spots)
			drawRight()
		end,
		leaves = function(list) -- { id, name, have, of }, what the server says is in this binder besides the index
			loose = list
			again()
		end,
		at = function()
			return pages[at].id
		end,
		step = function(by)
			open(beside(by))
		end,
		turn = turn,
	}
end

-- To look at it without a server: IndexView.example(gui, "Mutations").
function IndexView.example(gui: ScreenGui, page: string?): View
	local random, book = Random.new(5), {}
	for id, row in Index.Rows do
		if random:NextNumber() < 0.55 or row.page == "Supermarket" and random:NextNumber() < 0.7 then
			Index.add(book, id, random:NextInteger(1, 40), random:NextInteger(5, 900), 20000)
		end
	end
	local view: View
	view = IndexView.new(gui, {
		tab = function() end,
		close = function()
			view.show(false)
		end,
		page = function(id)
			task.defer(function()
				view.draw(Index.view(book, id) :: any)
			end)
		end,
	})
	local have, of = Index.count(book)
	local all: Totals = { have = have, of = of, pages = {}, more = 0 }
	for _, one in Index.Pages do
		local h, o = Index.count(book, one.id)
		if Index.known(book, nil, one.id) and not (one.place and random:NextNumber() < 0.5) then
			all.pages[one.id] = { have = h, of = o, times = random:NextInteger(1, 12) }
			for _, entry in one.entries do
				all.pages[one.id].face = if book[entry] then entry else all.pages[one.id].face
			end
		else
			all.more = (all.more or 0) + 1
		end
	end
	view.totals(all, Index.bonus(book))
	view.draw(Index.view(book, view.at()) :: any)
	view.show(true)
	if page then
		view.turn(page)
	end
	return view
end

return IndexView
