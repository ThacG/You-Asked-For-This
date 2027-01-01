--!strict
-- What the three huge ones share: the lay of the land, where they may put something down, whom they can hear, and where they have not been
-- for a while. Pure rules in map space, without Roblox, so every contract can be played in a test.
local Grid = require(script.Parent.Parent.Grid)
local Smash = require(script.Parent.Parent.Parent.Smash)

local Common = {}

export type Point = { x: number, z: number }
export type Person = {
	id: any, x: number, z: number, vx: number, vz: number, loud: number, -- loud: how far they are heard, 0 for whoever sneaks or stands still
	safe: boolean?, -- nobody may touch them: in the capsule, in a shelter, or held by something already
	covered: boolean?, -- in tall corn
	open: boolean?, -- no roof over them
	sneaks: boolean?, lamp: boolean?, face: number?, -- lamp: their torch is on. face: which way they look, as a turn in map space
}
export type Noise = { x: number, z: number, loud: number, at: number }
export type World = {
	now: number, depth: number, rage: boolean?, people: { Person }, noises: { Noise }?,
	broken: { [number]: boolean }?, stands: ((number) -> boolean)?, -- what already lies there, and which houses still stand
	left: number?, -- seconds until the doors shut
	dark: boolean?, -- there is no light here but torches
}
export type Side = { x: number, z: number, outX: number, outZ: number } -- a spot in an outer wall, and the way out
export type Field = { left: number, right: number, far: number, rooms: { any }, plan: any, floor: Grid.Floor, open: boolean, home: { [number]: number }, sides: { Side }, firm: { any } }

Common.Keep = Smash.Keep -- nothing of them comes closer to the capsule door than this
Common.Near = 45 -- nobody is taken along from closer than this, as in Homeward
local GROUND = 380 -- further along Z begins the next storey

function Common.far(a: any, b: any): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end
local far = Common.far

function Common.wrap(angle: number): number
	return (angle + math.pi) % (math.pi * 2) - math.pi
end

-- Away from the capsule by at least this much, and not closer to it than Keep.
function Common.clear(x: number, z: number, radius: number): boolean
	return math.sqrt(x * x + z * z) >= Common.Keep + radius
end

local function outer(rooms: { any }): { Side }
	local list = {}
	local function free(x: number, z: number): boolean
		for _, room in rooms do
			local box = room.box
			if math.abs(x - box.x) < box.w / 2 and math.abs(z - box.z) < box.d / 2 then
				return false
			end
		end
		return true
	end
	for _, room in rooms do
		local box = room.box
		for _, way in { { -1, 0 }, { 1, 0 }, { 0, 1 } } do
			local x, z = box.x + way[1] * box.w / 2, box.z + way[2] * box.d / 2
			local ok = math.sqrt(x * x + z * z) >= Common.Near and z > 30
			for off = 4, 60, 8 do -- nothing else of the building is out there
				ok = ok and free(x + way[1] * off, z + way[2] * off)
			end
			if ok then
				table.insert(list, { x = x, z = z, outX = way[1], outZ = way[2] })
			end
		end
	end
	return list
end

-- home: from Homeward.map, how far every point is from the capsule on foot. What is not in it cannot be reached.
function Common.field(plan: any, floor: Grid.Floor, open: boolean, home: { [number]: number }): Field
	local field: Field = { left = math.huge, right = -math.huge, far = 0, rooms = {}, plan = plan, floor = floor, open = open, home = home, sides = {}, firm = {} }
	for _, room in plan.rooms do
		local box = room.box
		if box.z < GROUND then
			table.insert(field.rooms, room)
			field.left, field.right = math.min(field.left, box.x - box.w / 2), math.max(field.right, box.x + box.w / 2)
			field.far = math.max(field.far, box.z + box.d / 2)
		end
	end
	for _, thing in plan.things or {} do -- solid rock to the bottom
		if Smash.need(thing.kind) == math.huge or Smash.Never[thing.kind] then
			table.insert(field.firm, thing)
		end
	end
	field.sides = if open then {} else outer(field.rooms)
	return field
end

function Common.inside(field: Field, x: number, z: number, margin: number): boolean
	return x > field.left + margin and x < field.right - margin and z > margin and z < field.far - margin
end

-- Does this circle touch something that never gives way?
function Common.firm(field: Field, x: number, z: number, radius: number): boolean
	for _, thing in field.firm do
		if math.abs(x - thing.x) < thing.w / 2 + radius and math.abs(z - thing.z) < thing.d / 2 + radius then
			return true
		end
	end
	return false
end

-- Can somebody stand here, on the ground storey, and walk home from here?
function Common.stand(field: Field, x: number, z: number): boolean
	if z >= GROUND or not Grid.open(field.floor, x, z) then
		return false
	end
	local id = Grid.nearest(field.floor, x, z)
	return id ~= nil and field.home[id] ~= nil
end

-- A free spot to put somebody down, this far from here. Nothing when there is none.
function Common.landing(field: Field, random: any, from: Point, least: number, most: number, avoid: { Point }?, apart: number?): Point?
	local best, bestScore = nil :: Point?, -math.huge
	for try = 1, 60 do
		local turn, off = random:NextNumber(0, math.pi * 2), random:NextNumber(least, most)
		local x, z = math.round((from.x + math.sin(turn) * off) / 2) * 2, math.round((from.z + math.cos(turn) * off) / 2) * 2
		if Common.inside(field, x, z, 3) and x * x + z * z >= 24 ^ 2 and Common.stand(field, x, z) then
			local score = random:NextNumber(0, 20)
			for _, other in avoid or {} do
				score -= math.max(0, (apart or 20) - far(other, { x = x, z = z })) * 3
			end
			if score > bestScore then
				best, bestScore = { x = x, z = z }, score
			end
			if best and try >= 24 then
				break
			end
		end
	end
	return best
end

-- The last resort: any spot that leads home, the closest one that is far enough away.
function Common.anywhere(field: Field, from: Point, least: number): Point?
	local best, near = nil :: Point?, math.huge
	for id in field.home do
		local at = Grid.at(field.floor, id)
		local gap = far(at, from)
		if gap >= least and gap < near and at.z < GROUND and at.x * at.x + at.z * at.z >= 24 ^ 2 and Grid.open(field.floor, at.x, at.z) then
			best, near = at, gap
		end
	end
	return best
end

local CELLS = 3
function Common.cell(field: Field, x: number, z: number): number
	local column = math.clamp(math.floor((x - field.left) / (field.right - field.left) * CELLS), 0, CELLS - 1)
	return math.clamp(math.floor(z / field.far * CELLS), 0, CELLS - 1) * CELLS + column + 1
end

-- A part of the map it has not seen for the longest time. been: when it was in each one.
function Common.somewhere(field: Field, been: { [number]: number }, now: number, random: any, at: Point, clear: number, margin: number): Point
	local here, best, bestScore = Common.cell(field, at.x, at.z), 1, -math.huge
	for i = 1, CELLS * CELLS do
		local score = math.min(now - (been[i] or -400), 400) + random:NextNumber(0, 40)
		if i ~= here and score > bestScore then
			best, bestScore = i, score
		end
	end
	local column, row = (best - 1) % CELLS, (best - 1) // CELLS
	local x = math.clamp(field.left + (field.right - field.left) * (column + random:NextNumber(0.2, 0.8)) / CELLS, field.left + margin, field.right - margin)
	local z = math.clamp(field.far * (row + random:NextNumber(0.2, 0.8)) / CELLS, margin, field.far - margin)
	local gap = math.sqrt(x * x + z * z)
	if gap < clear then
		x, z = if gap < 1 then 0 else x / gap * clear, if gap < 1 then clear else z / gap * clear
	end
	return { x = x, z = z }
end

-- One move towards something, around the capsule and not off the map. Where it is then, and which way it looks.
function Common.go(field: Field, at: Point, yaw: number, want: number, step: number, clear: number, margin: number): (number, number, number)
	local was = math.sqrt(at.x ^ 2 + at.z ^ 2)
	for try = 0, 14 do
		local way = (if try == 0 then yaw else want) + math.ceil(try / 2) * math.rad(24) * (if try % 2 == 0 then 1 else -1)
		local x, z = at.x + math.sin(way) * step, at.z + math.cos(way) * step
		local gap = math.sqrt(x * x + z * z)
		if (gap >= clear or gap > was) and (Common.inside(field, x, z, margin) or not Common.inside(field, at.x, at.z, margin)) then
			return x, z, way
		end
	end
	return at.x, at.z, yaw
end

-- The loudest that reaches this spot: a person, or something that made a noise since then.
function Common.hear(world: World, at: Point, since: number, deaf: { Point }?): (Point?, Person?)
	local best, who, score = nil :: Point?, nil :: Person?, 0
	for _, person in world.people do
		local over = person.loud - far(person, at)
		if not person.safe and person.z < GROUND and over > score then
			best, who, score = { x = person.x, z = person.z }, person, over
		end
	end
	for _, noise in world.noises or {} do
		local over = noise.loud * 1.6 - far(noise, at) -- something that falls carries far through the ground
		local own = false
		for _, spot in deaf or {} do -- it does not run after what it did itself
			own = own or far(spot, noise) < 20
		end
		if noise.at > since and noise.z < GROUND and not own and over > score then
			best, who, score = { x = noise.x, z = noise.z }, nil, over
		end
	end
	return best, who
end

-- Is anybody this close? but: whoever does not count, such as those it carries.
function Common.crowd(world: World, x: number, z: number, radius: number, but: { [any]: boolean }?): boolean
	for _, person in world.people do
		if (person.x - x) ^ 2 + (person.z - z) ^ 2 < radius ^ 2 and not (but and but[person.id]) then
			return true
		end
	end
	return false
end

-- Every place where something this wide can sit down, on ground that is level enough, with a way round it. half: from its middle to its
-- side. keep: no closer to the capsule than this. Houses that stand there already, and whatever is to be avoided, stay free.
function Common.spots(field: Field, half: number, keep: number, avoid: { Point }?): { Point }
	local plan = field.plan
	for _, strict in { { 2, 8 }, { 3.5, 7 }, { 6, 5 }, { 99, 4 } } do
		local list = {}
		for x = field.left + half + 7, field.right - half - 7, 8 do
			for z = half + 7, field.far - half - 7, 8 do
				if math.sqrt(x * x + z * z) < keep or Common.firm(field, x, z, half + 3) then
					continue
				end
				local free, low, high = 0, math.huge, -math.huge
				for i = 0, 7 do
					local sx, sz = x + math.sin(i * math.pi / 4) * (half + 4), z + math.cos(i * math.pi / 4) * (half + 4)
					free += if Common.stand(field, sx, sz) then 1 else 0
					local level = if plan.height then plan.height(x + math.sin(i * math.pi / 4) * half, z + math.cos(i * math.pi / 4) * half) else 0
					low, high = math.min(low, level), math.max(high, level)
				end
				local ok = free >= strict[2] and high - low <= strict[1]
				for _, home in plan.homes or {} do
					ok = ok and far(home, { x = x, z = z }) > half + 17
				end
				for _, one in avoid or {} do
					ok = ok and far(one, { x = x, z = z }) > half + 13
				end
				if ok then
					table.insert(list, { x = x, z = z })
				end
			end
		end
		if #list >= 6 then
			return list
		end
	end
	return {}
end

-- The one of these spots that is farthest from everybody.
function Common.lonely(spots: { Point }, crew: { Point }): Point?
	local best, most = nil :: Point?, -1
	for _, spot in spots do
		local near = math.huge
		for _, one in crew do
			near = math.min(near, far(one, spot))
		end
		if near > most then
			best, most = spot, near
		end
	end
	return best
end

-- The side of a building to come to next: near somebody, and not the one it was at the last time.
function Common.side(field: Field, world: World, random: any, last: number): number?
	local best, bestScore = nil :: number?, math.huge
	for i, side in field.sides do
		local score = random:NextNumber(0, 60) + (if i == last then 200 else 0)
		for _, person in world.people do
			score += if person.safe then 0 else far(side, person) / #world.people
		end
		if score < bestScore then
			best, bestScore = i, score
		end
	end
	return best
end

export type Meal = { x: number, z: number, index: number?, house: number?, kind: string }

-- Something to take: a thing that is no bigger than most, or a whole house. Never where somebody is, never the last house.
function Common.prize(field: Field, world: World, random: any, at: Point, reach: number, most: number, apart: number, houses: boolean): Meal?
	local list: { Meal } = {}
	local broken = world.broken or {}
	for i, thing in field.plan.things or {} do
		local wide = math.max(thing.w, thing.d)
		if not broken[i] and thing.z < GROUND and wide <= most and wide >= 2.5 and (Smash.Class[thing.kind] or "Firm") ~= "Light" and not Smash.Never[thing.kind] and Smash.need(thing.kind) < 4
			and far(thing, at) < reach and Common.clear(thing.x, thing.z, 12) and not Common.crowd(world, thing.x, thing.z, apart) then
			table.insert(list, { x = thing.x, z = thing.z, index = i, kind = thing.kind })
		end
	end
	local stand = world.stands
	if houses and stand and field.plan.homes then
		local up = 0
		for i in field.plan.homes do
			up += if stand(i) then 1 else 0
		end
		for i, home in field.plan.homes do
			if up > 1 and stand(i) and far(home, at) < reach and Common.clear(home.x, home.z, 20) and not Common.crowd(world, home.x, home.z, apart + 8) then
				return { x = home.x, z = home.z, house = i, kind = home.kind or "House" }
			end
		end
	end
	return if #list > 0 then list[random:NextInteger(1, #list)] else nil
end

-- How much quicker it is: 1 at the first depth.
function Common.pace(world: World): number
	return (1 + 0.05 * math.clamp(world.depth - 1, 0, 4)) * (if world.rage then 1.15 else 1)
end

return Common
