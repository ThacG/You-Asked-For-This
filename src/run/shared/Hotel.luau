--!strict
-- The hotel's numbers and shapes: how big the two kinds of lift cabin are, where the four doors stand in a plan, where riders are put,
-- where the room keys lie and what their pictures look like. Pure rules in map space, no parts. HotelActs runs it, HotelController draws it.
local Guests = require(script.Parent.Guests)
local Lift = require(script.Parent.Lift)

local Hotel = {}

-- In the coordinates of a lift door: from the middle of its cabin, the gate towards +Z. half: to both sides. back, gate: where the cabin
-- ends behind and at the front, and past is how far the gate reaches. front: where somebody stands who calls it from outside.
export type Cabin = { half: number, back: number, gate: number, past: number, front: number }
Hotel.Cabins = {
	Hall = { half = Lift.Reach, back = -Lift.Reach, gate = Lift.Reach, past = Lift.Reach + 2.6, front = 14 }, -- the brass lift, 12 by 12 inside
	Door = { half = 4.5, back = -1.5, gate = 1.2, past = 3, front = 6 }, -- its small sisters
} :: { [string]: Cabin }

Hotel.Forward = 5 -- the brass lift stands this far in front of the middle of the stairs
Hotel.Ahead = 6.5 -- a hunter this far in front of the gate has its nose in the lift and rides along
Hotel.Fits = 3.5 -- the widest hunter (to each side) that gets in at all
Hotel.Gallery = 12 -- how high the gallery is
Hotel.Rest = 2 -- seconds between two presses of the same button
Hotel.Under = 14 -- how long the flat of a hunter under the chandelier lasts
Hotel.Fallen = 30 -- what the chandelier takes from whoever stands under it
Hotel.Still = 1.5 -- seconds you hold the knife to the rope

export type Door = { index: number, kind: string, x: number, z: number, outX: number, outZ: number, turn: number }

local function door(index: number, kind: string, thing: any, forward: number): Door
	local outX, outZ = -math.sin(thing.turn), math.cos(thing.turn)
	outX, outZ = math.round(outX), math.round(outZ)
	return { index = index, kind = kind, x = thing.x + outX * forward, z = thing.z + outZ * forward, outX = outX, outZ = outZ, turn = thing.turn }
end

-- The four doors of a plan: first the brass lift in the lobby, then the three in the corridors.
function Hotel.doors(plan: any): { Door }
	local list: { Door } = {}
	for _, thing in plan.things do
		if thing.kind == "CurvedStairs" then
			table.insert(list, 1, door(1, "Hall", thing, Hotel.Forward))
		end
	end
	for _, thing in plan.things do
		if thing.kind == "LiftDoor" then
			table.insert(list, door(#list + 1, "Door", thing, 0))
		end
	end
	return list
end

-- A point of the door's own coordinates in map space, and back. The map runs mirrored along X.
function Hotel.toMap(one: Door, x: number, z: number): (number, number)
	return one.x - one.outZ * x + one.outX * z, one.z + one.outX * x + one.outZ * z
end

function Hotel.toDoor(one: Door, x: number, z: number): (number, number)
	local dx, dz = x - one.x, z - one.z
	return -one.outZ * dx + one.outX * dz, one.outX * dx + one.outZ * dz
end

-- Where is somebody who stands at x, z of this door? "Cabin", "Gate", "Front" (close enough to call it) or nil.
function Hotel.where(kind: string, x: number, z: number): string?
	local cabin = Hotel.Cabins[kind]
	if math.abs(x) < cabin.half and z > cabin.back - 0.6 and z < cabin.gate then
		return "Cabin"
	elseif math.abs(x) < 4 and z >= cabin.gate and z < cabin.past then
		return "Gate"
	elseif math.abs(x) < 9 and z >= cabin.past and z < cabin.front then
		return "Front"
	end
	return nil
end

-- Where a rider is put in the cabin of the other door: the same place as before, but never in a wall. A small cabin is shallow.
function Hotel.place(kind: string, x: number, z: number): (number, number)
	local cabin = Hotel.Cabins[kind]
	local half = cabin.half - 1.2
	local back, front = cabin.back + 0.9, cabin.gate - 0.8
	return math.clamp(x, -half, half), math.clamp(z, back, math.max(back, front))
end

-- Somebody stands in the gate and it closes anyway: in with them, or out.
function Hotel.push(kind: string, x: number, z: number): (number, number, boolean)
	local cabin = Hotel.Cabins[kind]
	if z < (cabin.gate + cabin.past) / 2 then
		local px, pz = Hotel.place(kind, x, z)
		return px, pz, true
	end
	return math.clamp(x, -3, 3), cabin.past + 1.5, false
end

-- Has a hunter its nose in the lift?
function Hotel.aboard(kind: string, x: number, z: number, body: number): boolean
	local cabin = Hotel.Cabins[kind]
	return body <= Hotel.Fits and math.abs(x) < 5 and z > cabin.back and z < cabin.gate + Hotel.Ahead
end

export type Key = { mark: string, x: number, z: number, wall: boolean, place: number }

local function locked(plan: any, x: number, z: number): boolean
	for _, lock in plan.locks or {} do
		local box = plan.rooms[lock.room].box
		if math.abs(x - box.x) < box.w / 2 and math.abs(z - box.z) < box.d / 2 then
			return true
		end
	end
	return false
end

-- Three keys hang on the wall behind the reception, three lie around the house, never in a guest room. count: how many rooms there are.
function Hotel.keys(plan: any, count: number, seed: number): { Key }
	local random = Random.new(seed + 91)
	local house = Guests.new(count, seed)
	local marks = {}
	for _, room in house.rooms do
		table.insert(marks, room.mark)
	end
	random:Shuffle(marks)
	local wall
	for _, thing in plan.things do
		if thing.kind == "KeyWall" then
			wall = thing
		end
	end
	local spots = {}
	for _, list in { plan.loot, plan.hides, plan.food } do
		for _, spot in list do
			if not locked(plan, spot.x, spot.z) and spot.x ^ 2 + spot.z ^ 2 > 40 ^ 2 then
				table.insert(spots, spot)
			end
		end
	end
	random:Shuffle(spots)
	local picked: { any } = {}
	for _, apart in { 70, 30, 0 } do
		for _, spot in spots do
			local fine = #picked < 3 and not table.find(picked, spot)
			for _, other in picked do
				fine = fine and (spot.x - other.x) ^ 2 + (spot.z - other.z) ^ 2 >= apart ^ 2
			end
			if fine then
				table.insert(picked, spot)
			end
		end
	end
	local keys: { Key } = {}
	for i, mark in marks do
		if wall and i <= 3 then
			local outX, outZ = math.round(-math.sin(wall.turn)), math.round(math.cos(wall.turn))
			local along, out = (i - 2) * 4.5, math.min(wall.w, wall.d) / 2 + 0.6
			table.insert(keys, { mark = mark, x = wall.x + outX * out - outZ * along, z = wall.z + outZ * out + outX * along, wall = true, place = i })
		else
			local spot = table.remove(picked) or plan.loot[1]
			table.insert(keys, { mark = mark, x = spot.x, z = spot.z, wall = false, place = 0 })
		end
	end
	return keys
end

-- The six pictures, as boxes and circles on a square of 1 by 1: { x, y, w, h, round, turn }. Shapes, so that nobody needs the colours.
Hotel.Pictures = {
	Bird = { { 0.45, 0.58, 0.5, 0.34, 1, 0 }, { 0.7, 0.36, 0.26, 0.26, 1, 0 }, { 0.87, 0.37, 0.16, 0.08, 0, 0 }, { 0.2, 0.46, 0.34, 0.1, 0, 35 }, { 0.4, 0.82, 0.06, 0.18, 0, 0 }, { 0.54, 0.82, 0.06, 0.18, 0, 0 } },
	Fish = { { 0.42, 0.5, 0.6, 0.36, 1, 0 }, { 0.8, 0.5, 0.24, 0.24, 0, 45 }, { 0.26, 0.45, 0.08, 0.08, 1, 0 } },
	Moon = { { 0.3, 0.5, 0.18, 0.46, 1, 0 }, { 0.44, 0.24, 0.3, 0.16, 1, -30 }, { 0.44, 0.76, 0.3, 0.16, 1, 30 }, { 0.6, 0.18, 0.16, 0.08, 1, 0 }, { 0.6, 0.82, 0.16, 0.08, 1, 0 } },
	Star = { { 0.5, 0.5, 0.16, 0.86, 0, 0 }, { 0.5, 0.5, 0.86, 0.16, 0, 0 }, { 0.5, 0.5, 0.11, 0.6, 0, 45 }, { 0.5, 0.5, 0.11, 0.6, 0, -45 } },
	Tree = { { 0.5, 0.3, 0.44, 0.4, 1, 0 }, { 0.33, 0.48, 0.34, 0.3, 1, 0 }, { 0.67, 0.48, 0.34, 0.3, 1, 0 }, { 0.5, 0.76, 0.12, 0.36, 0, 0 } },
	Crown = { { 0.5, 0.7, 0.66, 0.24, 0, 0 }, { 0.22, 0.45, 0.14, 0.34, 0, -14 }, { 0.5, 0.4, 0.14, 0.44, 0, 0 }, { 0.78, 0.45, 0.14, 0.34, 0, 14 }, { 0.5, 0.16, 0.14, 0.14, 1, 0 } },
} :: { [string]: { { number } } }

return Hotel
