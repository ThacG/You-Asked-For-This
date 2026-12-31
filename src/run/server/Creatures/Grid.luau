--!strict
-- The floor of a generated shop as points 2 studs apart: where a body can stand, what blocks a view, and how to get somewhere.
-- Pure rules in map space, so a chase can be played out in a test without parts or players.
local Corn = require(script.Parent.Parent.Open.Corn)
local Grid = {}

export type Floor = { corn: Corn.Corn?, blocked: { boolean }, tall: { boolean }, low: { boolean }, step: number, side: number, half: number }
export type Point = { x: number, z: number }
export type Danger = { x: number, z: number, near: number } -- paths go around it, within this many studs
export type Search = { cost: { [number]: number }, from: { [number]: number }, reached: { number } }

local DIAGONAL = math.sqrt(2)
local TALL, LOW = 6, 3 -- a shelf this high hides someone standing, a counter this high hides someone crouching

function Grid.new(Layout: any, plan: any, body: number): Floor
	return {
		blocked = Layout.blocked(plan, body), tall = Layout.blocked(plan, 0, TALL), low = Layout.blocked(plan, 0, LOW),
		step = Layout.Step, side = Layout.Side, half = Layout.Half, corn = plan.corn, -- the same one for everybody, so what is flat is flat for all
	}
end

local function index(floor: Floor, x: number, z: number): number?
	local column, row = math.round((x + floor.half) / floor.step), math.round(z / floor.step)
	if column < 0 or row < 0 or column >= floor.side or row >= floor.side then
		return nil
	end
	return row * floor.side + column + 1
end

function Grid.at(floor: Floor, id: number): Point
	return { x = (id - 1) % floor.side * floor.step - floor.half, z = (id - 1) // floor.side * floor.step }
end

function Grid.open(floor: Floor, x: number, z: number): boolean
	local id = index(floor, x, z)
	return id ~= nil and not floor.blocked[id]
end

-- The closest point a body can stand on.
function Grid.nearest(floor: Floor, x: number, z: number): number?
	local best, near = nil, math.huge
	for ring = 0, 8 do
		for dx = -ring, ring do
			for dz = -ring, ring do
				if math.max(math.abs(dx), math.abs(dz)) == ring then
					local id = index(floor, x + dx * floor.step, z + dz * floor.step)
					if id and not floor.blocked[id] then
						local at = Grid.at(floor, id)
						local far = (at.x - x) ^ 2 + (at.z - z) ^ 2
						if far < near then
							best, near = id, far
						end
					end
				end
			end
		end
		if best then
			return best
		end
	end
	return nil
end

local function line(floor: Floor, map: { boolean }, fine: number, ax: number, az: number, bx: number, bz: number): boolean
	local far = math.sqrt((bx - ax) ^ 2 + (bz - az) ^ 2)
	local steps = math.max(1, math.ceil(far / (floor.step * fine)))
	for i = 0, steps do
		local id = index(floor, ax + (bx - ax) * i / steps, az + (bz - az) * i / steps)
		if not id or map[id] then
			return false
		end
	end
	return true
end

-- Can a body go straight from a to b?
function Grid.clear(floor: Floor, a: Point, b: Point): boolean
	return line(floor, floor.blocked, 0.2, a.x, a.z, b.x, b.z)
end

-- Whoever leans on a wall is closest to a point inside that wall. They count as standing on the nearest free point beside it.
local function beside(floor: Floor, map: { boolean }, at: Point): Point
	local id = index(floor, at.x, at.z)
	if not id or not map[id] then
		return at
	end
	local best, near = at, floor.step * 1.1
	for dx = -1, 1 do
		for dz = -1, 1 do
			local other = index(floor, at.x + dx * floor.step, at.z + dz * floor.step)
			if other and not map[other] then
				local point = Grid.at(floor, other)
				local far = math.sqrt((point.x - at.x) ^ 2 + (point.z - at.z) ^ 2)
				if far < near then
					best, near = point, far
				end
			end
		end
	end
	return best
end

-- Corn between two points, or around one of them. Close by it hides nobody, see Corn.
function Grid.hidden(floor: Floor, a: Point, b: Point): boolean
	return floor.corn ~= nil and Corn.hides(floor.corn, a.x, a.z, b.x, b.z)
end

-- Is there a line of sight from a to b? Someone who crouches is hidden by lower things too.
function Grid.sees(floor: Floor, a: Point, b: Point, crouched: boolean?): boolean
	if Grid.hidden(floor, a, b) then
		return false
	end
	local map = if crouched then floor.low else floor.tall
	local from, to = beside(floor, map, a), beside(floor, map, b)
	return line(floor, map, 0.5, from.x, from.z, to.x, to.z)
end

-- Spreads out from a point, cheapest first, until it reaches the goal, enough says yes, or it has gone as far as the limit.
function Grid.search(floor: Floor, start: Point, limit: number, goal: Point?, dangers: { Danger }?, enough: ((number, number) -> boolean)?): Search
	local first = Grid.nearest(floor, start.x, start.z)
	local target = if goal then Grid.nearest(floor, goal.x, goal.z) else nil
	local cost: { [number]: number }, from: { [number]: number }, reached: { number } = {}, {}, {}
	if not first then
		return { cost = cost, from = from, reached = reached }
	end
	local side, step, blocked = floor.side, floor.step, floor.blocked
	local aim = if target then Grid.at(floor, target) else nil
	local ids, keys, size = { first }, { 0 }, 1 -- a small heap
	local done: { [number]: boolean } = {}
	cost[first] = 0
	while size > 0 do
		local id = ids[1]
		local lastId, lastKey = ids[size], keys[size]
		size -= 1
		local hole = 1
		while hole * 2 <= size do
			local child = hole * 2
			if child < size and keys[child + 1] < keys[child] then
				child += 1
			end
			if keys[child] >= lastKey then
				break
			end
			ids[hole], keys[hole] = ids[child], keys[child]
			hole = child
		end
		ids[hole], keys[hole] = lastId, lastKey
		if done[id] then
			continue
		end
		done[id] = true
		table.insert(reached, id)
		if id == target then
			break
		end
		local base, column = cost[id], (id - 1) % side
		if enough and enough(column * step - floor.half, (id - 1) // side * step) then
			break
		end
		for dx = -1, 1 do
			for dz = -1, 1 do
				if (dx == 0 and dz == 0) or column + dx < 0 or column + dx >= side then
					continue
				end
				local to = id + dz * side + dx
				if to < 1 or to > side * side or blocked[to] or done[to] then
					continue
				elseif dx ~= 0 and dz ~= 0 and (blocked[id + dx] or blocked[id + dz * side]) then
					continue -- no squeezing past a corner
				end
				local far = base + step * (if dx ~= 0 and dz ~= 0 then DIAGONAL else 1)
				local x, z = (to - 1) % side * step - floor.half, (to - 1) // side * step
				for _, danger in dangers or {} do
					local away = math.sqrt((x - danger.x) ^ 2 + (z - danger.z) ^ 2)
					if away < danger.near then
						far += (1 - away / danger.near) * step * 4
					end
				end
				if far <= limit and (not cost[to] or far < cost[to]) then
					cost[to], from[to] = far, id
					local key = far + (if aim then math.sqrt((x - aim.x) ^ 2 + (z - aim.z) ^ 2) else 0)
					size += 1
					local spot = size
					while spot > 1 and keys[spot // 2] > key do
						ids[spot], keys[spot] = ids[spot // 2], keys[spot // 2]
						spot //= 2
					end
					ids[spot], keys[spot] = to, key
				end
			end
		end
	end
	return { cost = cost, from = from, reached = reached }
end

local function passes(a: Point, b: Point, dangers: { Danger }): boolean
	local dx, dz = b.x - a.x, b.z - a.z
	local long = dx * dx + dz * dz
	for _, danger in dangers do
		local t = if long > 0 then math.clamp(((danger.x - a.x) * dx + (danger.z - a.z) * dz) / long, 0, 1) else 0
		if (a.x + dx * t - danger.x) ^ 2 + (a.z + dz * t - danger.z) ^ 2 < (danger.near * 0.7) ^ 2 then
			return true
		end
	end
	return false
end

-- The way to a point a search has reached, with every needless corner cut, but never closer past a danger.
function Grid.way(floor: Floor, search: Search, to: number, start: Point, dangers: { Danger }?): { Point }
	local points = {}
	local id: number? = to
	while id do
		table.insert(points, 1, Grid.at(floor, id))
		id = search.from[id]
	end
	local way: { Point } = {}
	local at, i = start, 1
	while i <= #points do
		local far = i
		for j = math.min(#points, i + 32), i + 1, -1 do
			if Grid.clear(floor, at, points[j]) and not (dangers and passes(at, points[j], dangers)) then
				far = j
				break
			end
		end
		at = points[far]
		table.insert(way, at)
		i = far + 1
	end
	return way
end

function Grid.path(floor: Floor, a: Point, b: Point, dangers: { Danger }?): { Point }?
	local goal = Grid.nearest(floor, b.x, b.z)
	if not goal then
		return nil
	end
	local found = Grid.search(floor, a, math.huge, b, dangers)
	return if found.cost[goal] then Grid.way(floor, found, goal, a, dangers) else nil
end

return Grid
