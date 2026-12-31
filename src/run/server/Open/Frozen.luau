--!strict
-- The arctic has a fixed shape with room for chance, as a town does: the frozen lake in the middle with snow all around it, the research
-- station behind it, a village of igloos on one side and the parcel workshop on the other. Field calls this instead of laying zones.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Cold = require(ReplicatedStorage.Run.Cold)

local Frozen = {}

local CELL = 40
local HALF = 180

local function middle(c: number, r: number): (number, number)
	return (c - 0.5) * CELL - HALF, (r - 0.5) * CELL
end

-- The zones. Returns the safe houses, or nothing when a bite took a square something needs.
function Frozen.lay(random: any, land: any, board: any, put: (...any) -> (), key: (number, number) -> number): { any }?
	local function free(c: number, r: number, w: number, h: number): boolean
		for x = c, c + w - 1 do
			for z = r, r + h - 1 do
				if board.at[key(x, z)] ~= false then
					return false
				end
			end
		end
		return true
	end
	local function place(kind: string, w: number, h: number, spots: { { number } }): any
		local open = {}
		for _, spot in spots do
			if free(spot[1], spot[2], w, h) then
				table.insert(open, spot)
			end
		end
		if #open == 0 then
			return nil
		end
		local at = open[random:NextInteger(1, #open)]
		put(board, kind, at[1], at[2], w, h, true)
		return board.rooms[#board.rooms]
	end
	board.face = {}
	put(board, "Entrance", 4, 1, 3, 1, true)
	put(board, "Lake", 4, 3, 3, 3, true)
	local side = random:NextInteger(0, 1) * 2 - 1 -- the village is here, the workshop opposite
	local village, houses = if side == -1 then 3 else 7, if side == -1 then 2 else 8
	if not free(village, 3, 1, 2) or not free(houses, 3, 1, 1) or not free(houses, 4, 1, 1) then
		return nil
	end
	put(board, "Village", village, 3, 1, 2, true)
	local homes = {}
	for _, r in { 3, 4 } do -- their tunnels look at the campfire
		local x, z = middle(houses, r)
		put(board, "Home", houses, r, 1, 1, false)
		table.insert(homes, { c = houses, r = r, x = x, z = z, outX = -side, outZ = 0, room = #board.rooms, kind = land.houses[1] })
	end
	local station = place("Station", 2, 2, { { 4, 7 }, { 5, 7 } })
	local shop = place("Workshop", 2, 2, if side == -1 then { { 7, 3 }, { 8, 3 } } else { { 1, 3 }, { 2, 3 } })
	if not station or not shop then
		return nil
	end
	board.face[station.id] = 2 -- the door looks at the lake and the capsule
	board.face[shop.id] = if side == -1 then 3 else 1
	station.full, shop.full = true, true
	if not place("Yard", 2, 1, if side == -1 then { { 7, 5 }, { 8, 5 }, { 7, 6 }, { 8, 6 } } else { { 1, 5 }, { 2, 5 }, { 1, 6 }, { 2, 6 } }) then
		return nil
	end
	if not place("Wood", 2, 2, if side == -1 then { { 1, 5 }, { 1, 6 }, { 2, 5 }, { 1, 7 }, { 2, 7 } } else { { 8, 5 }, { 8, 6 }, { 7, 5 }, { 8, 7 }, { 7, 7 } }) then
		return nil
	end
	place("Cliffs", 2, 1, { { 1, 7 }, { 2, 7 }, { 2, 8 }, { 3, 7 }, { 3, 8 }, { 6, 8 }, { 7, 7 }, { 7, 8 }, { 8, 7 } })
	for _ = 1, random:NextInteger(land.zones.Grove.count[1], land.zones.Grove.count[2]) do
		local spots = {}
		for c = 1, 9 do
			for r = 2, 8 do
				table.insert(spots, { c, r })
			end
		end
		place("Grove", 1, 1, spots)
	end
	for r = 1, land.deep do
		for c = 1, 9 do
			if board.at[key(c, r)] == false then
				put(board, land.rest, c, r, 1, 1, true)
			end
		end
	end
	return homes
end

-- Whether a box reaches out over the lake.
function Frozen.wet(x: number, z: number, w: number, d: number): boolean
	return math.abs(x) < 60 + w / 2 and math.abs(z - 140) < 60 + d / 2
end
Frozen.Stands = { IceHut = true, IceFloe = true } -- what belongs on it

-- Ten iron baskets along the paths around the lake.
Frozen.Fires = { { -32, 64 }, { 32, 64 }, { -68, 84 }, { 68, 84 }, { -68, 142 }, { 68, 142 }, { -68, 196 }, { 68, 196 }, { -30, 222 }, { 30, 222 } }

function Frozen.fires(random: any, board: any, try: (...any) -> boolean, key: (number, number) -> number): boolean
	local set = 0
	for _, spot in Frozen.Fires do
		for _, off in { { 0, 0 }, { 0, 6 }, { 0, -6 }, { 4, 0 }, { -4, 0 }, { 6, 10 }, { -6, -10 }, { 10, 4 }, { -10, -4 }, { 0, 14 }, { 0, -14 } } do
			local x, z = spot[1] + off[1] + random:NextNumber(-1, 1), spot[2] + off[2] + random:NextNumber(-1, 1)
			local room = board.at[key(math.floor((x + HALF) / CELL) + 1, math.floor(z / CELL) + 1)]
			if room and room.wide and try("SnowBrazier", x, z, 0, room.id, nil, nil, 4.6) then
				set += 1
				break
			end
		end
	end
	return set >= 10
end

-- The ice of one plan, with the cells under the hut safe.
function Frozen.lake(seed: number, things: { any }): Cold.Lake
	local lake = Cold.lake(seed)
	for _, thing in things do
		if Frozen.Stands[thing.kind] then
			Cold.shelter(lake, thing.x, thing.z, thing.w, thing.d)
		end
	end
	return lake
end

return Frozen
