--!strict
-- Walk the changing offices, then check the creatures' floors and the routes they already chose.
-- How much slower than usual this computer is right now, because something else is running on it. Time limits are judged against that.
local laps: { number } = {}
local function lap()
	local start, list = os.clock(), table.create(6400, 0)
	for round = 1, 60 do
		for i = 1, 6400 do
			list[i] = (list[i] * 31 + i) % 1009
		end
	end
	table.insert(laps, os.clock() - start)
end
local function busy(): number
	table.sort(laps)
	return math.max(1, laps[math.ceil(#laps / 2)] / 0.0016)
end

local function standing(plan: any, closed: { boolean }, broken: { [number]: boolean }?): any
	local copy = table.clone(plan)
	copy.walls, copy.things = table.clone(plan.walls), {}
	for i, shift in plan.shifts do
		if closed[i] then
			table.insert(copy.walls, shift.wall)
		end
	end
	for i, thing in plan.things do
		if not broken or not broken[i] then
			table.insert(copy.things, thing)
		end
	end
	return copy
end

-- Clip the view to each wall independently of the rules' line test.
local function clear(walls: { any }, door: any, person: any, x: number, z: number): boolean
	for _, wall in walls do
		if wall == door then
			continue
		end
		local first, last = 0, 1
		for _, axis in { "x", "z" } do
			local delta = (if axis == "x" then x else z) - person[axis]
			local middle = wall[axis] - person[axis]
			local half = (if axis == "x" then wall.w else wall.d) / 2
			if delta == 0 then
				if math.abs(middle) > half then
					last = -1
				end
			else
				local a, b = (middle - half) / delta, (middle + half) / delta
				first, last = math.max(first, math.min(a, b)), math.min(last, math.max(a, b))
			end
		end
		if first <= last then
			return false
		end
	end
	return true
end

local function away(door: any, at: any): number
	local x = math.clamp(at.x - door.x, -door.w / 2, door.w / 2)
	local z = math.clamp(at.z - door.z, -door.d / 2, door.d / 2)
	return math.sqrt((door.x + x - at.x) ^ 2 + (door.z + z - at.z) ^ 2)
end

local function safe(walls: { any }, door: any, people: { any }, beasts: { any }): boolean
	for _, beast in beasts do
		if away(door, beast) < 24 then
			return false
		end
	end
	for _, person in people do
		if away(door, person) < 30 then
			return false
		end
		local dx, dz = door.x - person.x, door.z - person.z
		local far = math.sqrt(dx * dx + dz * dz)
		if far <= 100 and dx * person.lookX + dz * person.lookZ > 0.2 * far then
			for _, part in { -0.49, -0.25, 0, 0.25, 0.49 } do
				local x = door.x + (if door.w > door.d then door.w * part else 0)
				local z = door.z + (if door.d > door.w then door.d * part else 0)
				if clear(walls, door, person, x, z) then
					return false
				end
			end
		end
	end
	return true
end

-- Pick a real destination. Follow the shortest four-way path until a new wall cuts it.
local function route(floor: any, start: number, goal: number): { number }
	local side, blocked = floor.side, floor.blocked
	local queue, from = table.create(#blocked), table.create(#blocked)
	queue[1], from[start] = start, start
	local head = 1
	local directions = { -side, side, 1, -1 }
	while not from[goal] do
		local id = assert(queue[head], "walker stranded")
		head += 1
		for _, delta in directions do
			local to = id + delta
			if blocked[to] == false and not from[to] and not (math.abs(delta) == 1 and (id - 1) // side ~= (to - 1) // side) then
				from[to] = id
				table.insert(queue, to)
			end
		end
	end
	local way = {}
	while goal ~= start do
		table.insert(way, goal)
		goal = from[goal]
	end
	return way
end

local function move(random: Random, floor: any, plan: any, walker: any, tick: number)
	for _ = 1, 2 do -- sixteen studs a second
		if #walker.way == 0 then
			local goal = plan.loot[random:NextInteger(1, #plan.loot)]
			walker.goal = goal.z / floor.step * floor.side + (goal.x + floor.half) / floor.step + 1
		end
		if #walker.way == 0 or floor.blocked[walker.way[#walker.way]] then
			walker.way = route(floor, walker.id, walker.goal)
		end
		walker.id = table.remove(walker.way) or walker.id
	end
	walker.x = (walker.id - 1) % floor.side * floor.step - floor.half
	walker.z = (walker.id - 1) // floor.side * floor.step
	assert(not floor.blocked[walker.id], "walker in wall")
	if tick % 4 == 0 then
		local turn = random:NextNumber(0, math.pi * 2)
		walker.lookX, walker.lookZ = math.sin(turn), math.cos(turn)
	end
end

local function contracts(Maze: any, Shifts: any, Grid: any): string
	local changes, different, walks, closures, seconds, worst = 0, 0, 0, 0, 0, 0
	for seed = 1, 60 do
		local plan, random = Maze.plan(seed), Random.new(700 + seed)
		local state, replay = Shifts.new(plan, seed), Shifts.new(plan, seed)
		local closed, last = table.clone(state.closed), {}
		local count = 0
		for i, value in closed do
			assert(replay.closed[i] == value, "different starting walls")
			count += if value then 1 else 0
		end
		assert(count == #plan.shifts // 2, "wrong starting count")
		local current = standing(plan, closed)
		local floor = Grid.new(Maze, current, Maze.Body.Player)
		local home = Maze.walk(current, Maze.Body.Player)
		local people, beasts = {}, { plan.hunter, plan.chicken }
		for _ = 1, (seed - 1) % 4 + 1 do
			table.insert(people, { id = Grid.nearest(floor, 0, 8), way = {} })
		end
		local previous = -math.huge
		for tick = 0, 959 do
			local now = tick / 4
			if tick % 120 == 0 then
				lap()
			end
			for _, walker in people do
				move(random, floor, plan, walker, tick)
			end
			local due = state.nextAt
			local start = os.clock()
			local list = Shifts.step(state, now, people, beasts)
			local took = os.clock() - start
			assert(#list <= 1, "two changes at once")
			if seed % 10 == 0 then
				local again = Shifts.step(replay, now, people, beasts)
				assert(#list == #again and (#list == 0 or (list[1].index == again[1].index and list[1].closed == again[1].closed)), "replay differs")
			end
			if now >= due then
				assert(state.nextAt >= now + 7 and state.nextAt <= now + 14, "wrong interval")
			end
			if #list == 0 then
				continue
			end
			local i, shut = list[1].index, list[1].closed
			local where = `seed {seed}, {now}s, wall {i}`
			assert(now >= 25 and now >= due and now - previous >= 7 and now - (last[i] or -math.huge) >= 40, where)
			assert(shut ~= closed[i] and state.closed[i] == shut, where)
			assert(safe(current.walls, plan.shifts[i].wall, people, beasts), where)
			count += if shut then 1 else -1
			assert(count <= #plan.shifts * 2 // 3 and count == state.count, where)
			closed[i], last[i], previous = shut, now, now
			changes += 1
			if shut then
				closures, seconds, worst = closures + 1, seconds + took, math.max(worst, took)
			end
			current = standing(plan, closed)
			floor.blocked = Maze.blocked(current, Maze.Body.Player)
			local after = Maze.walk(current, Maze.Body.Player)
			for _, walker in people do
				local id = walker.id
				assert(after[id] and after[id] - home[id] <= 120, where)
				walks += 1
				different += if after[id] ~= home[id] then 1 else 0
			end
			home = after
		end
		Shifts.stop(state)
		for now = 240, 360 do
			assert(#Shifts.step(state, now, people, beasts) == 0, "changed after stop")
		end
		for i, value in closed do
			assert(state.closed[i] == value, "wall moved after stop")
		end
	end
	local average = seconds * 1000 / closures / busy()
	assert(average < 15, `closing steps averaged {average} ms`)
	assert(changes >= 8 * 60 and changes <= 16 * 60, `{changes / 60} changes per contract`)
	return string.format("60 contracts, %.2f changes each, %d/%d walks home changed length (%.1f%%), %d closing steps averaged %.2f ms, worst %.2f ms",
		changes / 60, different, walks, different * 100 / walks, closures, average, worst * 1000)
end

-- A straight walk with a way round both ends. Make the divider longer to put the detour over budget.
local function hall(span: number): any
	local walls = {}
	for _, side in { -1, 1 } do
		table.insert(walls, { x = side * (span + 13) / 2, z = 160, w = span - 13, d = 1 })
	end
	return {
		rooms = { { wide = true, box = { x = 0, z = 160, w = 240, d = 320 } } },
		walls = walls, things = {}, hunter = { x = 0, z = 120 },
		shifts = {
			{ wall = { x = 0, z = 160, w = 26, d = 1 } },
			{ wall = { x = -80, z = 80, w = 1, d = 26 } },
			{ wall = { x = 80, z = 80, w = 1, d = 26 } },
		},
	}
end

local function examples(Shifts: any)
	local function try(plan: any, closed: boolean, person: any, beast: any?, broken: any?): boolean
		local state = Shifts.new(plan, 1, broken)
		state.closed, state.count = { closed, not closed, false }, 1
		state.rest[2], state.rest[3] = 40, 40
		Shifts.step(state, 10, { { x = 0, z = 130, lookX = 0, lookZ = -1 } }, {})
		local changes = Shifts.step(state, 25, { person }, if beast then { beast } else {})
		return #changes == 1 and changes[1].index == 1
	end
	local back = { x = 0, z = 240, lookX = 0, lookZ = 1 }
	local facing = { x = 0, z = 240, lookX = 0, lookZ = -1 }
	assert(try(hall(58), false, back), "exactly 120 extra studs is fair")
	assert(not try(hall(60), false, back), "124 extra studs")
	assert(not try(hall(46), false, back, { x = 12, z = 182 }), "beast at the jamb")
	assert(not try(hall(46), true, facing), "wall hides itself")
	local plan = hall(46)
	local cover = { x = 0, z = 200, w = 24, d = 1, h = 8, kind = "CabinetRow", room = 1 }
	plan.things = { cover }
	assert(not try(plan, true, facing), "furniture counted as cover")
	plan.things, plan.shifts[2].wall = {}, cover
	assert(try(plan, false, facing), "closed shift should hide the door")
	assert(not try(plan, true, facing), "open shift counted as cover")
	table.insert(plan.walls, cover)
	assert(try(plan, true, facing), "permanent wall should hide the door")
	cover.w = 6
	assert(not try(plan, true, facing), "one end in view")
end

local function floors(Maze: any, Smash: any, Grid: any, Dinosaur: any, plan: any)
	local state, closed = Smash.new(plan, Maze, 7), {}
	local function build(current: any, body: number, ignore: any): any
		return if body == Dinosaur.Body then Dinosaur.floor(Maze, Smash.without(current, ignore)) else Grid.new(Maze, current, body)
	end
	for _, ignore in { {}, { Light = true }, { Light = true, Firm = true, Tall = true } } do
		Smash.watch(state, build(plan, Dinosaur.Body, ignore), Dinosaur.Body, ignore, true)
	end
	Smash.watch(state, Grid.new(Maze, plan, 2), 2)
	local checks = 0
	local function check()
		local current = standing(plan, closed, state.broken)
		for i, watched in state.watched do
			local expected = build(current, watched.body, watched.ignore)
			for _, key in { "blocked", "tall", "low" } do
				local actual = watched.floor[key]
				for id, value in expected[key] do
					if actual[id] ~= value then
						local at = Grid.at(expected, id)
						error(`after action {checks + 1}, floor {i}: {key} at {at.x}, {at.z} should be {value}`)
					end
				end
			end
		end
		checks += 1
	end
	local function wall(i: number, shut: boolean)
		closed[i] = shut
		Smash.wall(state, plan.shifts[i].wall, shut)
		check()
	end
	local function hit(i: number)
		Smash.hit(state, i, 0, 1, true)
		check()
	end
	for i in plan.shifts do
		wall(i, true)
	end
	hit(1)
	wall(1, false)
	wall(1, true)
	hit(2)
	local random = Random.new(98)
	for _ = 1, 6 do
		local i = random:NextInteger(1, #plan.shifts)
		wall(i, not closed[i])
		hit(random:NextInteger(1, #plan.things))
	end
	for i in plan.shifts do
		wall(i, false)
	end
	return checks
end

-- Both brains pick their own way between two places on opposite sides of the divider.
local function patrol(Maze: any, Shifts: any, Smash: any, creatures: any, hunter: boolean): string
	local Grid, Stimuli = require(creatures.Grid) :: any, require(creatures.Stimuli) :: any
	local animal = if hunter then require(creatures.Dinosaur) :: any else require(creatures.Chicken) :: any
	local plan = hall(46)
	local floor = if hunter then animal.floor(Maze, plan) else Grid.new(Maze, plan, animal.Body)
	local state = Smash.new(plan, Maze, 7)
	Smash.watch(state, floor, animal.Body, nil, hunter)
	local mind = animal.new(0, 120, 7, if hunter then "Hungry" else "Greedy")
	local goal = { x = 0, z = 200 }
	local world = { floor = floor, now = 0, people = {}, noises = Stimuli.new(), crew = 1, food = {}, hides = {}, rooms = { goal }, spots = { goal }, lures = {} }
	local wall, closed = plan.shifts[1].wall, false
	local changed, arrived, still, longest, nextAt = 0, 0, 0, 0, 0
	for tick = 1, 2400 do
		world.now = tick / 20
		if tick % 4 == 1 then
			animal.think(mind, world)
		end
		local crossing = (mind.z - wall.z) * (goal.z - wall.z) < 0 and mind.step <= #mind.way
		if not closed and crossing and world.now >= nextAt and away(wall, mind) >= 24 then
			Smash.wall(state, wall, true)
			assert(Shifts.reroute(mind, floor) and #mind.way > 0, "no detour")
			changed += 1
			closed = true
		end
		local x, z = mind.x, mind.z
		animal.move(mind, world, 1 / 20)
		assert(Grid.open(floor, mind.x, mind.z), `inside wall at {world.now}s, {mind.x}, {mind.z}`)
		still = if x == mind.x and z == mind.z then still + 1 else 0
		longest = math.max(longest, still)
		assert(still <= 80, `stuck in {mind.mode} at {world.now}s`)
		if mind.x == goal.x and mind.z == goal.z then
			arrived += 1
			goal.z = 320 - goal.z
			if closed then
				Smash.wall(state, wall, false)
				closed, nextAt = false, world.now + 8
			end
		end
	end
	assert(changed >= 2 and arrived >= changed - 1, "too few detours")
	return `{changed} reroutes, {arrived} arrivals, longest pause {longest / 20}s`
end

return function(Maze: any, Shifts: any, Smash: any, creatures: any, onlyFloors: boolean?): string
	local Grid, Dinosaur = require(creatures.Grid) :: any, require(creatures.Dinosaur) :: any
	if not onlyFloors then
		examples(Shifts)
		return contracts(Maze, Shifts, Grid)
	end
	-- A chair and a cabinet share the doorway's clearance, on opposite sides.
	local plan = hall(46)
	plan.things = {
		{ x = 0, z = 158, w = 3, d = 3, h = 3.5, kind = "Chair", room = 1 },
		{ x = 8, z = 162, w = 5, d = 3, h = 7, kind = "Cabinet", room = 1 },
	}
	local checks = floors(Maze, Smash, Grid, Dinosaur, plan)
	for _, seed in { 1, 4, 11 } do -- a smashed counter and a closed door change access to kitchen corners
		checks += floors(Maze, Smash, Grid, Dinosaur, Maze.plan(seed))
	end
	local dinosaur = patrol(Maze, Shifts, Smash, creatures, true)
	local chicken = patrol(Maze, Shifts, Smash, creatures, false)
	return `{checks} actions on four watched floors, 120s each\ndinosaur: {dinosaur}\nchicken: {chicken}`
end
