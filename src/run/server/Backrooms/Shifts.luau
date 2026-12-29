--!strict
-- The offices change behind the crew. Times are seconds since the capsule opened.
local Maze = require(script.Parent.Maze)
local Grid = require(script.Parent.Parent.Creatures.Grid)
local Brain = require(script.Parent.Parent.Creatures.Brain)

local Shifts = {}

export type Person = { x: number, z: number, lookX: number?, lookZ: number? } -- without a direction they may be looking anywhere
export type Change = { index: number, closed: boolean }
export type State = {
	plan: Maze.Plan, random: Random, closed: { boolean }, count: number,
	near: { number }, rest: { number }, nextAt: number, stopped: boolean,
	broken: { [number]: boolean }?,
}

-- Give the caller the initial walls in closed, in the same order as plan.shifts.
-- On a breakable floor, pass Smash's live list so shortcuts through wreckage count too.
function Shifts.new(plan: Maze.Plan, seed: number, broken: { [number]: boolean }?): State
	local random, order = Random.new(seed), {}
	local size = #plan.shifts
	for i = 1, size do
		order[i] = i
	end
	random:Shuffle(order)
	local closed = table.create(size, false) :: { boolean }
	for i = 1, size // 2 do
		closed[order[i]] = true
	end
	return {
		plan = plan, random = random, closed = closed, count = size // 2, broken = broken,
		near = table.create(size, -math.huge), rest = table.create(size, 0), nextAt = 25, stopped = false,
	}
end

-- Measure to the nearest part of the wall. The ends of a wide door are 13 studs from its middle.
local function distanceSquared(wall: Maze.Rect, at: Grid.Point): number
	local dx = math.max(0, math.abs(at.x - wall.x) - wall.w / 2)
	local dz = math.max(0, math.abs(at.z - wall.z) - wall.d / 2)
	return dx * dx + dz * dz
end

-- The segment and the box must overlap on X, Z and the normal to the segment.
local function crosses(wall: Maze.Rect, from: Grid.Point, dx: number, dz: number): boolean
	local x, z = wall.x - from.x, wall.z - from.z
	return math.abs(2 * x - dx) <= wall.w + math.abs(dx)
		and math.abs(2 * z - dz) <= wall.d + math.abs(dz)
		and 2 * math.abs(x * dz - z * dx) <= wall.w * math.abs(dz) + wall.d * math.abs(dx)
end

local function hidden(state: State, index: number, person: Person, dx: number, dz: number): boolean
	for _, wall in state.plan.walls do
		if crosses(wall, person, dx, dz) then
			return true
		end
	end
	for i, shift in state.plan.shifts do
		if i ~= index and state.closed[i] and crosses(shift.wall, person, dx, dz) then
			return true
		end
	end
	return false
end

local function watched(state: State, index: number, person: Person): boolean
	local wall = state.plan.shifts[index].wall
	local distance = distanceSquared(wall, person)
	if distance < 30 ^ 2 then
		return true
	elseif distance > 100 ^ 2 then
		return false
	end
	-- Check both jambs as well as the middle. A corner may hide only part of the opening.
	local lookX, lookZ = person.lookX, person.lookZ
	local facing, visible = lookX == nil, false
	for _, part in { 0, -0.49, 0.49, -0.25, 0.25 } do
		local dx = wall.x - person.x + (if wall.w > wall.d then part * wall.w else 0)
		local dz = wall.z - person.z + (if wall.d > wall.w then part * wall.d else 0)
		facing = facing or dx * (lookX or 0) + dz * (lookZ or 0) > 0.2 * math.sqrt(dx * dx + dz * dz)
		visible = visible or not hidden(state, index, person, dx, dz)
		if facing and visible then
			return true
		end
	end
	return false
end

local function safe(state: State, index: number, people: { Person }, beasts: { Grid.Point }): boolean
	for _, beast in beasts do
		if distanceSquared(state.plan.shifts[index].wall, beast) < 24 ^ 2 then
			return false
		end
	end
	for _, person in people do
		if watched(state, index, person) then
			return false
		end
	end
	return true
end

-- Layout.walk's four neighbours and start. Dense arrays keep the two floods inside a server step.
local function walk(plan: Maze.Plan): { number }
	local blocked = Maze.blocked(plan, Maze.Body.Player)
	local side, step = Maze.Side, Maze.Step
	local first = 8 / step * side + Maze.Half / step + 1
	local queue = table.create(#blocked) :: { number }
	local distance = table.create(#blocked) :: { number }
	local head, tail = 1, 1
	queue[1], distance[first] = first, 8
	while head <= tail do
		local id = queue[head]
		head += 1
		local far, column = distance[id] + step, (id - 1) % side
		if column > 0 and not blocked[id - 1] and not distance[id - 1] then
			tail += 1
			queue[tail], distance[id - 1] = id - 1, far
		end
		if column < side - 1 and not blocked[id + 1] and not distance[id + 1] then
			tail += 1
			queue[tail], distance[id + 1] = id + 1, far
		end
		if blocked[id - side] == false and not distance[id - side] then
			tail += 1
			queue[tail], distance[id - side] = id - side, far
		end
		if blocked[id + side] == false and not distance[id + side] then
			tail += 1
			queue[tail], distance[id + side] = id + side, far
		end
	end
	return distance
end

-- Compare the same square on both walks, even for somebody leaning against a wall.
local function fair(state: State, index: number, people: { Person }): boolean
	local plan = table.clone(state.plan)
	plan.walls = table.clone(plan.walls)
	for i, shift in plan.shifts do
		if state.closed[i] then
			table.insert(plan.walls, shift.wall)
		end
	end
	local broken = state.broken
	if broken then
		plan.things = {}
		for i, thing in state.plan.things do
			if not broken[i] then
				table.insert(plan.things, thing)
			end
		end
	end
	local before = walk(plan)
	table.insert(plan.walls, plan.shifts[index].wall)
	local after = walk(plan)
	local floor: Grid.Floor? = nil
	for _, person in people do
		local id = math.round(person.z / Maze.Step) * Maze.Side + math.round((person.x + Maze.Half) / Maze.Step) + 1
		if not before[id] then
			floor = floor or Grid.new(Maze, plan, Maze.Body.Player)
			local nearest = Grid.nearest(floor, person.x, person.z)
			if not nearest or not before[nearest] then
				return false
			end
			id = nearest
		end
		if not after[id] or after[id] - before[id] > 120 then
			return false
		end
	end
	return true
end

function Shifts.step(state: State, now: number, people: { Person }, beasts: { Grid.Point }): { Change }
	if state.stopped then
		return {}
	end
	local shifts = state.plan.shifts
	for i, shift in shifts do
		for _, person in people do
			if distanceSquared(shift.wall, person) <= 60 ^ 2 then
				state.near[i] = now
				break
			end
		end
	end
	if now < state.nextAt then
		return {}
	end
	state.nextAt = now + state.random:NextInteger(7, 14)
	local recent, others = {}, {}
	for i in shifts do
		if now < state.rest[i] or (not state.closed[i] and state.count >= #shifts * 2 // 3) then
			continue
		end
		if safe(state, i, people, beasts) then
			local left = state.near[i] < now and now - state.near[i] <= 60
			table.insert(if left then recent else others, i)
		end
	end
	-- Usually let an unfamiliar doorway wait for somebody to pass it.
	local choices = if #recent > 0 then recent else others
	if #choices == 0 or (#recent == 0 and state.random:NextInteger(1, 4) ~= 1) then
		return {}
	end
	local index = choices[state.random:NextInteger(1, #choices)]
	local closed = not state.closed[index]
	if closed and #people > 0 and not fair(state, index, people) then
		return {}
	end
	state.closed[index], state.rest[index] = closed, now + 40
	state.count += if closed then 1 else -1
	return { { index = index, closed = closed } }
end

function Shifts.stop(state: State)
	state.stopped = true
end

-- Call after Smash.wall closes a door. Brain.move follows saved corners without consulting the floor.
function Shifts.reroute(mind: Brain.Mind, floor: Grid.Floor): boolean
	local from: Grid.Point = mind
	for i = mind.step, #mind.way do
		local to = mind.way[i]
		if not Grid.clear(floor, from, to) then
			Brain.follow(mind, Grid.path(floor, mind, mind.way[#mind.way]), mind.want)
			return true
		end
		from = to
	end
	return false
end

return Shifts
