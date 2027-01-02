--!strict
-- Where the traps of a map lie, see shared/Traps. Pure rules in map space, so the suite `traps` can lay them in every place.
-- Spread out by the seed, most of them near the ways from the capsule to the far task spots, never in a doorway or on anything that moves,
-- and every solid one leaves a way past it to everywhere that could be reached without it.
local Run = game:GetService("ReplicatedStorage").Run
local Candy = require(Run.Candy)
local Cold = require(Run.Cold)
local Belts = require(Run.Belts)
local Traps = require(Run.Traps)
local Crater = require(script.Parent.Open.Crater)
local DepthMap = require(script.Parent.DepthMap)
local Field = require(script.Parent.Open.Field)
local Giant = require(script.Parent.Creatures.Giant)
local Grid = require(script.Parent.Creatures.Grid)

local Jungle = require(Run.Jungle)
local Cruise = require(Run.Cruise)
local Pool = require(Run.Pool)
local Funland = require(script.Parent.Open.Funland)
local Rides = require(Run.Rides)
local Zoo = require(Run.Zoo)
local Vale = require(script.Parent.Open.Vale)
local Park = require(script.Parent.Open.Park)

local TrapPlan = {}

export type Spot = { x: number, z: number }
export type Trap = { kind: string, x: number, z: number, phase: number }
export type Options = {
	difficulty: number, seed: number, loot: { Vector3 }?,
	height: ((number, number) -> number)?, -- of the ground. Nil: flat
	keep: { { x: number, z: number, r: number } }?, -- what nothing may lie this close to, on top of what the plan itself has
	around: { Spot }?, -- task spots that get two traps each
}
export type Laid = { traps: { Trap }, routes: { { Spot } }, met: number, spots: { Spot } }

local SPOT = 4.5 -- no solid one this close to a place that a task or a later job may use
local AROUND = 8 -- cells around a new trap that are looked at before the whole floor is

local function far2(ax: number, az: number, bx: number, bz: number): number
	return (ax - bx) ^ 2 + (az - bz) ^ 2
end

-- Water, lava, ice that can break and everything that drives or swings.
local function bad(plan: any, x: number, z: number): boolean
	if plan.wading and plan.wading(x, z) or plan.lake and Cold.cell(plan.lake, x, z) then
		return true
	elseif plan.river and (Candy.near(plan.river, x, z) < Candy.Half + 3 or Candy.caught(plan.caramel, x, z) or Candy.caught(plan.jellies, x, z)) then
		return true
	elseif plan.stream and Field.distance(plan.stream, x, z) < Field.Bank + 3 then
		return true
	elseif plan.shore and plan.shore.line - x * plan.shore.side <= plan.shore.sand + 6 then
		return true
	elseif plan.volcano and not Crater.clear(plan.volcano, { x = x, z = z, w = 5, d = 5 }, true) then
		return true
	elseif plan.vale and not (Vale.clear(plan.vale, { x = x, z = z, w = 5, d = 5 }, true) and not Jungle.off(plan.vale, x, z, 2)) then
		return true
	elseif plan.zoo and (Zoo.off(plan.zoo, x, z, 3) or not (Park.clear(plan.zoo, { x = x, z = z, w = 5, d = 5 }) or Zoo.at(plan.zoo, "Monkeys", x, z, 3))) then -- banana skins lie about where the monkeys live
		return true
	elseif plan.rides and (Rides.off(plan.rides, x, z, 3) or not Funland.clear(plan.rides, { x = x, z = z, w = 5, d = 5 })) then
		return true
	end
	for _, one in plan.crossings or {} do
		if math.abs(x - one.x) < one.w / 2 + 4 and math.abs(z - one.z) < one.d / 2 + 4 then
			return true
		end
	end
	for _, shift in plan.shifts or {} do
		local wall = shift.wall
		if math.abs(x - wall.x) < wall.w / 2 + 6 and math.abs(z - wall.z) < wall.d / 2 + 6 then
			return true
		end
	end
	for _, thing in plan.things do
		if (string.find(thing.kind, "Stair") or string.find(thing.kind, "Lift")) and math.abs(x - thing.x) < thing.w / 2 + 6 and math.abs(z - thing.z) < thing.d / 2 + 6 then
			return true
		end
	end
	if plan.belts and Belts.near(plan.belts, x, z, 5) or plan.pool and Pool.near(plan.pool, x, z, 5) or plan.ship and not Cruise.free(plan.ship, x, z) then
		return true
	end
	local rig = plan.tractor
	return rig ~= nil and far2(x, z, rig.x, rig.z) < 20 ^ 2
end

local function level(height: ((number, number) -> number)?, x: number, z: number): boolean
	if not height then
		return true
	end
	local here = height(x, z)
	for _, step in { { 3, 0 }, { -3, 0 }, { 0, 3 }, { 0, -3 } } do
		if math.abs(height(x + step[1], z + step[2]) - here) > 0.9 then
			return false
		end
	end
	return true
end

-- A flood over the whole floor, four ways, from the capsule. How many of the wanted points it reaches.
local function reaches(floor: Grid.Floor, shut: { number }, wanted: { [number]: boolean }, count: number): { [number]: boolean }
	local side, blocked = floor.side, floor.blocked
	local seen, found = table.create(#blocked, false), {} :: { [number]: boolean }
	local first = Grid.nearest(floor, 0, 0)
	if not first then
		return found
	end
	local queue, head, tail, left = { first }, 1, 1, count
	seen[first] = true
	while head <= tail and left > 0 do
		local id = queue[head]
		head += 1
		if wanted[id] and not found[id] then
			found[id] = true
			left -= 1
		end
		local column = (id - 1) % side
		for i = 1, 4 do
			local to = if i == 1 then id - side elseif i == 2 then id + side elseif i == 3 then id - 1 else id + 1
			local inside = if i == 3 then column > 0 elseif i == 4 then column < side - 1 else to >= 1 and to <= #blocked
			if inside and not seen[to] and not blocked[to] and (shut[to] or 0) == 0 then
				seen[to] = true
				tail += 1
				queue[tail] = to
			end
		end
		local beyond = floor.portals and floor.portals[id]
		if beyond and not seen[beyond] and (shut[beyond] or 0) == 0 then
			seen[beyond] = true
			tail += 1
			queue[tail] = beyond
		end
	end
	return found
end

type Way = { floor: Grid.Floor, body: number, shut: { number }, wanted: { [number]: boolean }, count: number }

-- A grid for a body this wide, and which of the spots it can get to without any trap.
local function way(layout: any, plan: any, body: number, spots: { Spot }): Way
	local floor = Grid.new(layout, plan, body)
	local wanted, count = {} :: { [number]: boolean }, 0
	for _, spot in spots do
		local id = Grid.nearest(floor, spot.x, spot.z)
		if id and not wanted[id] then
			wanted[id] = true
			count += 1
		end
	end
	local found = reaches(floor, {}, wanted, count)
	count = 0
	for _ in found do
		count += 1
	end
	return { floor = floor, body = body, shut = {}, wanted = found, count = count }
end

-- Puts a trap into the way, or takes it out again.
local function paint(one: Way, x: number, z: number, radius: number, by: number)
	local floor = one.floor
	local step, side, half = floor.step, floor.side, floor.half
	for row = math.max(0, math.ceil((z - radius) / step)), math.min((floor.rows or side) - 1, math.floor((z + radius) / step)) do
		for column = math.max(0, math.ceil((x - radius + half) / step)), math.min(side - 1, math.floor((x + radius + half) / step)) do
			if far2(column * step - half, row * step, x, z) < radius * radius then
				local id = row * side + column + 1
				one.shut[id] = (one.shut[id] or 0) + by
			end
		end
	end
end

-- The quick answer, after painting: nothing is cut off if everything that borders the new patch still hangs together close around
-- it, because whatever led across the patch can go round instead. False: unsure, so the whole floor has to be flooded.
local function around(one: Way, x: number, z: number, radius: number): boolean?
	local floor = one.floor
	local step, side, half = floor.step, floor.side, floor.half
	local rows = floor.rows or side
	local blocked, shut, portals = floor.blocked, one.shut, floor.portals
	local left, right = math.max(0, math.ceil((x - radius + half) / step)), math.min(side - 1, math.floor((x + radius + half) / step))
	local top, low = math.max(0, math.ceil((z - radius) / step)), math.min(rows - 1, math.floor((z + radius) / step))
	local ring, rim, first = {} :: { [number]: boolean }, 0, nil :: number?
	for row = top, low do
		for column = left, right do
			local id = row * side + column + 1
			if far2(column * step - half, row * step, x, z) < radius * radius and shut[id] == 1 and not blocked[id] then
				if one.wanted[id] then
					return false -- a spot itself would be shut
				elseif portals and portals[id] then
					return nil
				end
				for i = 1, 4 do
					local inside = if i == 1 then row > 0 elseif i == 2 then row < rows - 1 elseif i == 3 then column > 0 else column < side - 1
					local to = if i == 1 then id - side elseif i == 2 then id + side elseif i == 3 then id - 1 else id + 1
					if inside and not ring[to] and not blocked[to] and (shut[to] or 0) == 0 then
						ring[to] = true
						rim += 1
						first = first or to
					end
				end
			end
		end
	end
	if not first then
		return true
	end
	left, right = math.max(0, left - AROUND), math.min(side - 1, right + AROUND)
	top, low = math.max(0, top - AROUND), math.min(rows - 1, low + AROUND)
	local seen, queue, head, tail = { [first] = true } :: { [number]: boolean }, { first :: number }, 1, 1
	rim -= 1
	while head <= tail and rim > 0 do
		local id = queue[head]
		head += 1
		local column, row = (id - 1) % side, (id - 1) // side
		for i = 1, 4 do
			local inside = if i == 1 then row > top elseif i == 2 then row < low elseif i == 3 then column > left else column < right
			local to = if i == 1 then id - side elseif i == 2 then id + side elseif i == 3 then id - 1 else id + 1
			if inside and not seen[to] and not blocked[to] and (shut[to] or 0) == 0 then
				seen[to] = true
				tail += 1
				queue[tail] = to
				if ring[to] then
					rim -= 1
				end
			end
		end
	end
	return if rim == 0 then true else nil
end

local function passes(ways: { Way }, x: number, z: number, half: number): boolean
	local ok = true
	for _, one in ways do
		paint(one, x, z, half + one.body, 1)
	end
	for _, one in ways do
		local quick = around(one, x, z, half + one.body)
		if quick then
			continue
		elseif quick == false then
			ok = false
			break
		end
		local count = 0
		for _ in reaches(one.floor, one.shut, one.wanted, one.count) do
			count += 1
		end
		if count < one.count then
			ok = false
			break
		end
	end
	if not ok then
		for _, one in ways do
			paint(one, x, z, half + one.body, -1)
		end
	end
	return ok
end

function TrapPlan.lay(layout: any, plan: any, options: Options): Laid
	local laid: Laid = { traps = {}, routes = {}, met = 0, spots = {} }
	local difficulty = options.difficulty
	local target = Traps.meets(difficulty)
	if target == 0 then
		return laid
	end
	local random = Random.new(options.seed + 619)
	local kinds = Traps.kinds(difficulty)
	local ground = Vale.solid(plan) -- what nobody walks across counts as a wall
	local floor = Grid.new(layout, ground, 1)
	local roomy = Grid.new(layout, ground, 3) -- a point open here has space for a trap
	local sites = DepthMap.new(layout, plan, options.loot or {}, options.seed)
	laid.spots = sites.spots
	-- Ways from the capsule to far task spots. Who walks them meets the traps.
	local search = Grid.search(floor, { x = 0, z = 0 }, math.huge)
	local farthest = table.clone(sites.spots)
	table.sort(farthest, function(a, b)
		return if a.walk ~= b.walk then a.walk > b.walk else a.x * 1000 + a.z > b.x * 1000 + b.z
	end)
	for i = #farthest, math.max(9, #farthest // 3 + 1), -1 do
		farthest[i] = nil
	end
	random:Shuffle(farthest)
	local near: { [number]: number } = {} -- which ways pass each point, as bits
	local side, step, half = floor.side, floor.step, floor.half
	for _, spot in farthest do
		if #laid.routes >= 8 then
			break
		end
		local goal = Grid.nearest(floor, spot.x, spot.z)
		if not goal or not search.cost[goal] then
			continue
		end
		local points, id = {}, goal :: number?
		while id do
			table.insert(points, Grid.at(floor, id))
			id = search.from[id]
		end
		table.insert(laid.routes, points)
		local bit = 2 ^ (#laid.routes - 1)
		local reach = math.floor(Traps.Met / step)
		for _, point in points do
			local column, row = math.round((point.x + half) / step), math.round(point.z / step)
			for dr = -reach, reach do
				for dc = -reach, reach do
					local c, r = column + dc, row + dr
					if c >= 0 and r >= 0 and c < side and r < (floor.rows or side) and (dc * dc + dr * dr) * step * step <= Traps.Met ^ 2 then
						local cell = r * side + c + 1
						near[cell] = bit32.bor(near[cell] or 0, bit)
					end
				end
			end
		end
	end
	local routes = #laid.routes
	if routes == 0 then
		return laid
	end

	local keep = table.clone(options.keep or {})
	table.insert(keep, { x = 0, z = 0, r = Giant.Clear + Traps.Safe })
	for _, link in plan.links or {} do
		table.insert(keep, { x = link.x, z = link.z, r = Traps.Clear + 1 })
	end
	for _, stair in plan.stairs or {} do -- nobody trips on stairs
		table.insert(keep, { x = stair.x, z = stair.z, r = 24 })
	end
	for _, find in plan.finds or {} do
		if find.x then
			table.insert(keep, { x = find.x, z = find.z, r = Traps.Clear + 3 })
		end
	end
	local function fits(x: number, z: number): boolean
		if not Grid.open(roomy, x, z) then
			return false
		end
		for _, one in keep do
			if far2(x, z, one.x, one.z) < one.r ^ 2 then
				return false
			end
		end
		for _, trap in laid.traps do
			if far2(x, z, trap.x, trap.z) < Traps.Apart ^ 2 then
				return false
			end
		end
		return not bad(plan, x, z) and level(options.height, x, z)
	end

	-- The free way is kept for a body 5 studs wide, and where a passage is narrower than that, for a person.
	local ways = { way(layout, ground, Traps.Path, sites.spots), way(layout, ground, 1, sites.spots) }

	local met = table.create(routes, 0)
	local total = 0
	local function add(x: number, z: number, kind: string): boolean
		local row = (Traps :: any)[kind]
		if Traps.Solid[kind] then
			for _, spot in sites.spots do
				if far2(x, z, spot.x, spot.z) < SPOT ^ 2 then
					return false
				end
			end
			if not passes(ways, x, z, math.max(row.wide, row.deep) / 2) then
				return false
			end
		end
		table.insert(laid.traps, { kind = kind, x = x, z = z, phase = random:NextNumber(0, Traps.Cycle) })
		local cell = math.round(z / step) * side + math.round((x + half) / step) + 1
		for i = 1, routes do
			if bit32.btest(near[cell] or 0, 2 ^ (i - 1)) then
				met[i] += 1
				total += 1
			end
		end
		return true
	end
	local deal: { string } = {}
	local function place(x: number, z: number): boolean
		if #deal == 0 then
			deal = table.clone(kinds)
			random:Shuffle(deal)
		end
		local kind = deal[#deal]
		if add(x, z, kind) or (kind ~= "Glue" and add(x, z, "Glue")) then
			table.remove(deal)
			return true
		end
		return false
	end

	-- Two around every task spot of a hard thing.
	for _, spot in options.around or {} do
		local placed, turn = 0, random:NextNumber(0, 6.28)
		for i = 0, 23 do
			local angle, out = turn + i * 2.39996, 9.5 + i % 4 * 1.5
			local x, z = spot.x + math.sin(angle) * out, spot.z + math.cos(angle) * out
			x, z = math.round(x / step) * step, math.round(z / step) * step
			if placed < 2 and #laid.traps < Traps.Most and fits(x, z) and place(x, z) then
				placed += 1
			end
		end
	end

	local beside, anywhere = {} :: { number }, {} :: { number }
	for id = 1, #roomy.blocked do
		if not roomy.blocked[id] then
			table.insert(anywhere, id)
			if near[id] then
				table.insert(beside, id)
			end
		end
	end
	random:Shuffle(anywhere)
	random:Shuffle(beside)
	local at, other, turn = 1, 1, 0
	while total < target * routes and #laid.traps < Traps.Most and at <= #beside do
		turn += 1
		if turn % 5 == 0 and other <= #anywhere then -- some lie off the beaten way
			local spot = Grid.at(roomy, anywhere[other])
			other += 1
			if not near[anywhere[other - 1]] and fits(spot.x, spot.z) then
				place(spot.x, spot.z)
			end
			continue
		end
		local id = beside[at]
		at += 1
		local helps = false
		for i = 1, routes do
			helps = helps or met[i] < target and bit32.btest(near[id], 2 ^ (i - 1))
		end
		local spot = Grid.at(roomy, id)
		if helps and fits(spot.x, spot.z) then
			place(spot.x, spot.z)
		end
	end
	laid.met = total / routes
	return laid
end

return TrapPlan
