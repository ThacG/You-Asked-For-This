--!strict
-- The page STRANGE PAIRS of the index: twelve dark cards. What stands on a card comes from the optional module "Pairs" and only for a pair
-- that this player has found, so nobody can read the others anywhere. Without the module there is no such page.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Extras = require(ServerScriptService.Common.Extras)
local Index = require(ReplicatedStorage.Common.Index)

local Strange = {}

local function count(book: any): number
	local have = 0
	for number = 1, Index.Strange.count do
		have += if book[Index.strange(number)] then 1 else 0
	end
	return have
end

-- The loose leaf for the binder, see IndexView.
function Strange.leaf(book: any): any
	return if Extras.has("Pairs") then { id = Index.Strange.id, name = Index.Strange.name, have = count(book), of = Index.Strange.count, line = Index.Strange.line } else nil
end

local function words(value: any, most: number): string
	return if type(value) == "string" then string.sub(value, 1, most) else ""
end

function Strange.page(book: any): any
	if not Extras.has("Pairs") then
		return nil
	end
	local rows, locked = {}, {}
	for number = 1, Index.Strange.count do
		local card = if book[Index.strange(number)] then Extras.call("Pairs", "Card", number) else nil
		if type(card) == "table" then
			table.insert(rows, { name = words(card.name, 60), line = words(card.line, 400), icon = if type(card.icon) == "string" then card.icon else nil, picture = if type(card.picture) == "string" then card.picture else nil })
		else
			table.insert(locked, Index.Strange.rank)
		end
	end
	return { id = Index.Strange.id, rows = rows, open = {}, locked = locked, have = #rows, of = Index.Strange.count }
end

return Strange
