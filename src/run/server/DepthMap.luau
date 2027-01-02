--!strict
-- Reserve clear cells on the same connected floor as the doors.
local Grid = require(script.Parent.Creatures.Grid)
local Belts = require(game:GetService("ReplicatedStorage").Run.Belts)
local Candy = require(game:GetService("ReplicatedStorage").Run.Candy)
local Cold = require(game:GetService("ReplicatedStorage").Run.Cold)
local Jungle = require(game:GetService("ReplicatedStorage").Run.Jungle)
local Cruise = require(game:GetService("ReplicatedStorage").Run.Cruise)
local Pool = require(game:GetService("ReplicatedStorage").Run.Pool)
local Rides = require(game:GetService("ReplicatedStorage").Run.Rides)
local Zoo = require(game:GetService("ReplicatedStorage").Run.Zoo)
local Vale = require(script.Parent.Open.Vale)
local DepthMap = {}

function DepthMap.new(layout: any, plan: any, loot: { Vector3 }, seed: number)
	local floor = if plan then Grid.new(layout, Vale.solid(plan), 2) else nil
	local reach = if floor then Grid.search(floor, { x = 0, z = 0 }, math.huge) else nil
	local dry: any, home: any = nil, nil -- with the belts of the airport as walls: what there is to do can be brought home without crossing one
	if plan and plan.belts then
		local walled = table.clone(plan)
		walled.walls = table.clone(plan.walls)
		for _, belt in layout.solid(plan) do
			table.insert(walled.walls, belt)
		end
		dry = Grid.new(layout, walled, 2)
		home = Grid.search(dry, { x = 0, z = 10 }, math.huge)
	end
	local spots = {} :: { any }
	local safe = if layout then layout.Safe else 20
	local function add(x: number, z: number, room: number)
		local id = floor and Grid.nearest(floor, x, z)
		if floor and not (id and reach.cost[id]) or plan and plan.rooms[room] and plan.rooms[room].locked then
			return
		end
		local p = if floor then Grid.at(floor, id) else { x = x, z = z }
		if p.x ^ 2 + p.z ^ 2 < (safe + 4) ^ 2 or plan and plan.lake and Cold.cell(plan.lake, p.x, p.z) or plan and plan.river and (Candy.near(plan.river, p.x, p.z) < Candy.Half + 3 or Candy.caught(plan.caramel, p.x, p.z) or Candy.caught(plan.jellies, p.x, p.z)) or plan and plan.volcano and p.z > 74 or plan and plan.belts and Belts.near(plan.belts, p.x, p.z, 3) or plan and plan.vale and Jungle.off(plan.vale, p.x, p.z) or plan and plan.pool and Pool.near(plan.pool, p.x, p.z, 3) or plan and plan.zoo and Zoo.off(plan.zoo, p.x, p.z, 1) or plan and plan.rides and Rides.off(plan.rides, p.x, p.z, 1) or plan and plan.ship and not Cruise.free(plan.ship, p.x, p.z) then -- nothing to do in a pool or in front of a slide, on a belt, on thin ice, in the chocolate, in caramel or in jelly, nor where the lava comes
			return
		end
		if dry then
			local foot = Grid.nearest(dry, p.x, p.z)
			local at = if foot and home.cost[foot] then Grid.at(dry, foot) else nil
			if not at or (at.x - p.x) ^ 2 + (at.z - p.z) ^ 2 > 9 then
				return
			end
		end
		for _, other in spots do
			if (p.x - other.x) ^ 2 + (p.z - other.z) ^ 2 < 25 then
				return
			end
		end
		table.insert(spots, { x = p.x, z = p.z, room = room, walk = if id then reach.cost[id] else math.abs(x) + z })
	end
	if plan then
		for _, p in plan.loot do
			add(p.x, p.z, p.room)
		end
		for i, r in plan.rooms do
			if r.kind ~= "Stairs" then
				add(r.box.x, r.box.z, i)
			end
		end
		-- A volcano keeps its tasks on the top terrace, so it needs more places up there than the loot gives.
		if plan.volcano then
			for x = -150, 150, 25 do
				for z = 20, 70, 25 do
					for i, r in plan.rooms do
						if math.abs(x - r.box.x) < r.box.w / 2 and math.abs(z - r.box.z) < r.box.d / 2 then
							add(x, z, i)
							break
						end
					end
				end
			end
		end
	else
		for i, p in loot do
			add(p.X, p.Z, i)
		end
	end
	Random.new(seed + 812):Shuffle(spots)
	return { spots = spots, free = table.clone(spots), floor = floor, reach = reach, used = {} :: { [number]: number }, taken = {} :: { any }, safe = safe, pool = plan and plan.pool }
end

-- The nearest wall or shelf of a place: which way to go, and how far the floor is free that way.
local LEAN = 16 -- no thing is pushed further than this to stand against something
local function wall(s: any, p: any): (number, number, number?)
	local floor = s.floor
	local bx, bz, best = 0, 1, nil :: number? -- out in the open it looks back to the capsule
	for _, way in if floor then { { 0, -1 }, { 1, 0 }, { 0, 1 }, { -1, 0 } } else {} do
		local dx, dz = way[1], way[2]
		for step = 1, LEAN / floor.step do
			local x, z = p.x + dx * floor.step * step, p.z + dz * floor.step * step
			if Grid.solid(floor, x, z) then
				-- It has to be flat on both sides, or the thing would stand at a corner or beside a door.
				if Grid.solid(floor, x + dz * 2, z + dx * 2) and Grid.solid(floor, x - dz * 2, z - dx * 2) and (not best or step * floor.step < best) then
					bx, bz, best = dx, dz, step * floor.step
				end
				break
			end
		end
	end
	return bx, bz, best
end

-- What stands free shows its front to the side with the most room, so that it is seen from afar and nothing hides it.
local VIEW = 32
local function openest(s: any, p: any, dx: number, dz: number): (number, number)
	local floor, bx, bz, most = s.floor, dx, dz, -1
	for _, way in if floor then { { -dx, -dz }, { dz, dx }, { -dz, -dx }, { dx, dz } } else {} do
		local free = 0
		for step = 1, VIEW / floor.step do
			if Grid.solid(floor, p.x + way[1] * floor.step * step, p.z + way[2] * floor.step * step) then
				break
			end
			free = step
		end
		if free > most then
			bx, bz, most = -way[1], -way[2], free
		end
	end
	return bx, bz
end

-- Turns a place away from the nearest wall. deep: how deep the thing is that will stand with its back against that wall, nil for what stands free.
local function settle(s: any, p: any, deep: number?)
	local dx, dz, room = wall(s, p)
	if not deep then
		dx, dz = openest(s, p, dx, dz)
	end
	p.turn = math.atan2(dx, -dz) -- the front of every model looks along Z, and the map is mirrored in X
	if not deep or not room then
		return
	end
	local go = math.max(0, room - 1 - deep / 2)
	local x, z = p.x + dx * go, p.z + dz * go
	for _, other in s.taken do
		if other ~= p and (other.x - x) ^ 2 + (other.z - z) ^ 2 < 25 then
			return
		end
	end
	if x ^ 2 + z ^ 2 >= (s.safe + 4) ^ 2 and not (s.pool and Pool.near(s.pool, x, z, 3)) then
		p.x, p.z = x, z
	end
end

-- This free spot is taken from now on.
local function claim(s: any, index: number, deep: number?): any
	local p = table.remove(s.free, index)
	s.used[p.room] = (s.used[p.room] or 0) + 1
	settle(s, p, deep)
	table.insert(s.taken, p)
	return p
end

-- One of the free spots by how far they are to walk: 0 is the farthest, 1 the nearest.
function DepthMap.far(s: any, where: number): any
	local order = {}
	for i, p in s.free do
		order[i] = { i = i, walk = p.walk }
	end
	table.sort(order, function(a, b)
		return if a.walk == b.walk then a.i < b.i else a.walk > b.walk
	end)
	local pick = order[math.min(#order, math.floor(where * #order) + 1)]
	return if pick then claim(s, pick.i) else nil
end

-- The same among the lockers to hide in, or nil where there are none. gadgets: of the map, see Gadgets.
function DepthMap.locker(s: any, plan: any, gadgets: { any }?, where: number): any
	local order = {}
	for i, one in if s.floor then gadgets or {} else {} do
		local at = one.at
		local x, z = at.x + at.outX * 3, at.z + at.outZ * 3 -- where somebody stands in front of it
		local id = if at.kind == "Locker" and not plan.rooms[at.room].locked then Grid.nearest(s.floor, x, z) else nil
		local walk = if id then s.reach.cost[id] else nil
		if walk and x ^ 2 + z ^ 2 >= (s.safe + 4) ^ 2 then
			table.insert(order, { i = i, walk = walk, gadget = one })
		end
	end
	table.sort(order, function(a, b)
		return if a.walk == b.walk then a.i < b.i else a.walk > b.walk
	end)
	local pick = order[math.min(#order, math.floor(where * #order) + 1)]
	return if pick then pick.gadget else nil
end

-- deep: for what stands against a wall, see settle.
function DepthMap.take(s: any, far: boolean?, deep: number?): any
	local best, score = nil, -math.huge
	for i, p in s.free do
		local value = if far then p.walk else -(s.used[p.room] or 0)
		if deep and value + 0.5 > score and select(3, wall(s, p)) then
			value += 0.5 -- of two rooms with as little in them, the one where there is something to lean on
		end
		if value > score then
			best, score = i, value
		end
	end
	if not best then
		return nil
	end
	return claim(s, best, deep)
end

-- Nothing new within so many studs of these.
function DepthMap.avoid(s: any, taken: { any }, gap: number)
	table.move(taken, 1, #taken, #s.taken + 1, s.taken)
	for i = #s.free, 1, -1 do
		for _, other in taken do
			if (s.free[i].x - other.x) ^ 2 + (s.free[i].z - other.z) ^ 2 < gap * gap then
				table.remove(s.free, i)
				break
			end
		end
	end
end

function DepthMap.near(s: any, x: number, z: number): any
	local best, gap = nil, math.huge
	if s.floor then
		local id = Grid.nearest(s.floor, x, z)
		if id then
			local p = Grid.at(s.floor, id)
			if p.x ^ 2 + p.z ^ 2 >= (s.safe + 4) ^ 2 and Grid.path(s.floor, { x = 0, z = 0 }, p) then
				return p
			end
		end
	end
	for _, p in s.spots do
		local d = (p.x - x) ^ 2 + (p.z - z) ^ 2
		if d < gap then
			best, gap = p, d
		end
	end
	return best
end

-- Where the thing of a task waits. In a volcano on the highest terrace, because the lava takes the others.
function DepthMap.home(s: any, plan: any): any
	if not plan.volcano or plan.chicken.z <= 74 then
		return plan.chicken
	end
	return DepthMap.near({ spots = s.spots }, plan.chicken.x, 60)
end
return DepthMap
