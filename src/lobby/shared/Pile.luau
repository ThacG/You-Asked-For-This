--!strict
-- What somebody owns, put in order and searched. Pure rules, so that they are tested without Studio. The screen is StuffView.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Common = ReplicatedStorage:WaitForChild("Common")
local Items = require(Common:WaitForChild("Items")) :: any
local Mutations = require(Common:WaitForChild("Mutations")) :: any

local Pile = {}

-- i: its number, never used twice. k: kind. v: what it sells for. m: mutations. lock: by its owner. s: the stand in the office it is on.
export type Thing = { i: number, k: string, v: number, m: { string }?, lock: boolean?, s: number? }
Pile.Orders = { "Price", "Rarity", "New", "Name" }

function Pile.name(thing: Thing): string
	local row = Items.Rows[thing.k]
	return if row then row.name elseif string.sub(thing.k, 1, 6) == "Trophy" then "Trophy" else "Something old"
end

-- Can it be sold right now?
function Pile.free(thing: Thing): boolean
	return not thing.lock and not thing.s
end

-- The rarest thing about it counts, so a golden mug stands beside the other rare finds.
function Pile.rank(thing: Thing): number
	local best = Items.rank(thing.k)
	for _, id in thing.m or {} do
		best = math.max(best, Mutations.rank(id))
	end
	return best
end

function Pile.sorted(list: { Thing }, order: string): { Thing }
	local now = table.clone(list)
	local names: { [Thing]: string }, ranks: { [Thing]: number } = {}, {}
	for _, thing in now do
		names[thing], ranks[thing] = string.lower(Pile.name(thing)), Pile.rank(thing)
	end
	table.sort(now, function(a, b)
		if order == "Name" and names[a] ~= names[b] then
			return names[a] < names[b]
		elseif order == "Rarity" and ranks[a] ~= ranks[b] then
			return ranks[a] > ranks[b]
		elseif order ~= "New" and a.v ~= b.v then
			return a.v > b.v
		end
		return a.i > b.i -- the newest first
	end)
	return now
end

local function plain(words: string): string
	return (string.gsub(string.lower(words), "[^%w]", ""))
end

-- Everything one can call it: its name, its rarity, the place it comes from and its mutations.
local function words(thing: Thing): string
	local rarity = Items.rarity(thing.k)
	local all = { plain(Pile.name(thing)), if rarity then plain(rarity.id) else "", plain(Items.Home[thing.k] or "general") }
	for _, id in thing.m or {} do
		local row = Mutations.Rows[id]
		if row then
			table.insert(all, plain(row.name))
			table.insert(all, plain(row.id))
		end
	end
	if thing.lock then
		table.insert(all, "locked")
	end
	return table.concat(all, "|")
end

-- "golden mug" finds what is golden and a mug. rare: common does not find uncommon, so a rarity has to be the whole word.
function Pile.search(list: { Thing }, text: string): { Thing }
	local asked = {}
	for word in string.gmatch(string.sub(text, 1, 60), "%S+") do
		local bare = plain(word)
		if bare ~= "" then
			table.insert(asked, bare)
		end
	end
	if #asked == 0 then
		return list
	end
	local good = {}
	for _, thing in list do
		local all, rarity = words(thing), Items.rarity(thing.k)
		local fits = true
		for _, word in asked do
			if word == "common" then
				fits = fits and rarity ~= nil and rarity.id == "Common"
			else
				fits = fits and string.find(all, word, 1, true) ~= nil
			end
		end
		if fits then
			table.insert(good, thing)
		end
	end
	return good
end

-- For "sell all common ones": nothing locked, nothing shown and nothing with a mutation.
function Pile.dull(thing: Thing): boolean
	return Pile.free(thing) and Items.rank(thing.k) <= 1 and #(thing.m or {}) == 0
end

function Pile.sum(list: { Thing }, picked: { [number]: boolean }): (number, { number })
	local money, numbers = 0, {}
	for _, thing in list do
		if picked[thing.i] and Pile.free(thing) then
			money += thing.v
			table.insert(numbers, thing.i)
		end
	end
	return money, numbers
end

return Pile
