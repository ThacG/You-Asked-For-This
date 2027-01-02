--!strict
-- Looks over the houses of a place before they are needed, a few milliseconds at a time. Where a hunter can walk in them is worked out once
-- for each kind of house, see Upstairs, and all at once that would hold up the server for a second while it builds the map.
local Furniture = require(game:GetService("ReplicatedStorage").Run.Furniture)
local Lands = require(script.Parent.Open.Lands)
local Turns = require(script.Parent.Turns)
local Upstairs = require(script.Parent.Upstairs)

local Ahead = {}

local CALM, BRISK = 0.002, 0.006 -- seconds in one frame: while people walk about in the capsule, and while they wait for this map
Ahead.Own = { -- what no list of Lands names, because the plan of that place puts it there itself. The suite ahead finds what is missing
	Zoo = { "LookoutTower" },
} :: { [string]: { string } }

-- Everything that may stand there and has a way in or up, and whether it is a house people walk into.
function Ahead.list(id: string): { { kind: string, house: boolean } }
	local land, list, seen = Lands.List[id] :: any, {}, {} :: { [any]: boolean }
	if id == "Supermarket" then
		return { { kind = "Loft", house = false } }
	end
	local function add(word: any, house: boolean)
		if type(word) == "string" and not seen[word] and Furniture.List[word] then
			seen[word] = true
			table.insert(list, { kind = word, house = house })
		end
	end
	for _, kind in if land then land.houses else {} do
		add(kind, true)
	end
	for _, kind in Ahead.Own[id] or {} do
		add(kind, false)
	end
	local function walk(part: any)
		if type(part) == "table" and not seen[part] then
			seen[part] = true
			for key, value in part do
				add(key, false)
				add(value, false)
				walk(value)
			end
		end
	end
	walk(land)
	return list
end

function Ahead.work(id: string)
	for _, one in Ahead.list(id) do
		Upstairs.model(one.kind, one.house)
		Turns.pause()
	end
end

-- Waits until the houses of this place are done. Most of the time they are already.
function Ahead.ready(id: string)
	local job = Turns.new(function()
		Ahead.work(id)
	end)
	while not Turns.go(job, Turns.clock() + BRISK) do
		task.wait()
	end
end

-- All places, one after another, while the first crew still sits down and writes.
function Ahead.Start()
	task.spawn(function()
		local job = Turns.new(function()
			for id in Lands.List do
				Ahead.work(id)
			end
			Ahead.work("Supermarket")
		end)
		while not Turns.go(job, Turns.clock() + CALM) do
			task.wait()
		end
	end)
end

return Ahead
