--!strict
-- Buildings with several storeys: is every floor there, can everybody and everything that hunts walk to it, and does nothing go through
-- a tall hall or a stairwell? A monster walks up and down here step by step.
return function(Storeys: any, Maze: any, Secrets: any, Grid: any, Brain: any, Stimuli: any, Places: any, id: string, seeds: number, Toys: any, Train: any, Rolling: any): string
	local failed: { [string]: number }, checks = {}, 0
	local function check(rule: string, pass: boolean)
		checks += 1
		if not pass then
			failed[rule] = (failed[rule] or 0) + 1
		end
	end
	local maze, levels = Maze.of(id), Storeys.Levels[id]
	local SHIFT = Storeys.Shift
	local pairs_, slowest, upstairs, most, rooms, missing = 0, 0, 0, 0, 0, 0
	for seed = 1, seeds do
		local ground = maze.plan(seed)
		local clock = os.clock()
		local plan = Storeys.add(ground, maze, id, seed)
		slowest = math.max(slowest, os.clock() - clock)
		if #(plan.storeys or { 0 }) ~= #levels + 1 then
			missing += 1
			continue
		end
		for i, level in levels do
			check("the storeys are in order", plan.storeys[i + 1] == level)
		end
		check("the same again", #Storeys.add(ground, maze, id, seed).things == #plan.things)
		check("the ground stays", plan.seed ~= seed or #ground.rooms < #plan.rooms and ground.rows == nil and plan.rooms[1] == ground.rooms[1])
		for i, room in plan.rooms do
			check("rooms are numbered", room.id == i)
		end
		for _, thing in plan.things do
			local box = plan.rooms[thing.room].box
			check("things are in their room", math.abs(thing.x - box.x) < box.w / 2 and math.abs(thing.z - box.z) < box.d / 2)
			check("no furniture on the stairs", plan.rooms[thing.room].kind ~= "Stairs")
		end
		-- Which cells each storey uses, as they lie over each other.
		local cells: { { [string]: any } } = {}
		for _, room in plan.rooms do
			local k = Storeys.of(room.box.z)
			cells[k + 1] = cells[k + 1] or {}
			for c = room.c, room.c + room.w - 1 do
				for r = room.r, room.r + room.h - 1 do
					local where = `{c},{r - k * 10}`
					check("one room in one place", cells[k + 1][where] == nil)
					check("inside the grid", c >= 1 and c <= 9 and r - k * 10 >= 1 and r - k * 10 <= 9)
					cells[k + 1][where] = room
				end
			end
		end
		for k = 2, #plan.storeys do
			for where, room in cells[k] do
				local under = cells[1][where]
				check("nothing in a tall hall", not (under and under.great and levels[1] > 0))
				check("nothing over the way in", tonumber(string.split(where, ",")[2]) :: number >= 2)
			end
		end
		check("a stairwell for every storey", #plan.stairs >= #levels)
		pairs_ += if #plan.stairs == #levels * 2 then 1 else 0
		for _, stair in plan.stairs do
			local room = plan.rooms[stair.room]
			local where = `{room.c},{room.r - stair.from * 10}`
			check("a stairwell keeps its place on both storeys", cells[stair.from + 1][where] == room and cells[stair.to + 1][where] == nil)
			check("stairs rise", Storeys.rise(stair, stair.x - stair.dx * 19, stair.z - stair.dz * 19) == 0 and Storeys.rise(stair, stair.x + stair.dx * 19, stair.z + stair.dz * 19) == 1 and Storeys.rise(stair, stair.x, stair.z) == 0.5)
		end
		local whole = Secrets.add(plan, maze, nil, seed)
		rooms += #plan.rooms
		most = math.max(most, plan.seconds)
		check("not too far for the clock", plan.seconds <= Storeys.Longest and plan.seconds >= maze.Slack * plan.farthest * 2 / 16 * 0.8)
		if Storeys.of(plan.chicken.z) > 0 then
			upstairs += 1
		end
		for _, body in { 2, 6 } do
			local floor = Grid.new(maze, whole, body)
			local search = Grid.search(floor, { x = 0, z = 8 }, math.huge)
			local lost, open = 0, 0
			for at, blocked in floor.blocked do
				if not blocked then
					open += 1
					lost += if search.cost[at] then 0 else 1
				end
			end
			check(`a body of {body} gets nearly everywhere`, if body == 2 then lost == 0 else lost < open * 0.2)
			for k = 1, #plan.storeys - 1 do
				-- Walk there and back, and look at every step.
				local target = nil
				for _, room in whole.rooms do
					if Storeys.of(room.box.z) == k and room.wide and room.kind ~= "Stairs" then
						local near = Grid.nearest(floor, room.box.x, room.box.z)
						target = if near and search.cost[near] then Grid.at(floor, near) else target
					end
				end
				check(`a body of {body} finds storey {k}`, target ~= nil)
				if not target then
					continue
				end
				for _, trip in { { { x = 0, z = 8 }, target }, { target, { x = 0, z = 8 } } } do
					local way = Grid.path(floor, trip[1], trip[2])
					check("there is a way", way ~= nil)
					if not way then
						continue
					end
					local mind = Brain.new(trip[1].x, trip[1].z, 1)
					Brain.follow(mind, way, 20)
					local function spot(): (number, number, number)
						local storey, share = Storeys.of(mind.z), 0
						for _, stair in plan.stairs do
							if stair.from == storey then
								local rise = Storeys.rise(stair, mind.x, mind.z)
								if rise then
									share = rise * (plan.storeys[stair.to + 1] - plan.storeys[storey + 1])
								end
							end
						end
						return mind.x, mind.z - storey * SHIFT, (plan.storeys[storey + 1] + share) * 18
					end
					local x, z, y = spot()
					local steps = 0
					while not Brain.arrived(mind) and steps < 6000 do
						Brain.move(mind, 1 / 30)
						steps += 1
						local nx, nz, ny = spot()
						check("nobody jumps between storeys", math.abs(nx - x) + math.abs(nz - z) < 1.6 and math.abs(ny - y) < 1.1)
						x, z, y = nx, nz, ny
					end
					check("it arrives", Brain.arrived(mind) and (mind.x - trip[2].x) ^ 2 + (mind.z - trip[2].z) ^ 2 < 25)
				end
			end
			for _, stair in plan.stairs do
				local ahead = (stair.to - stair.from) * SHIFT
				local below, above = { x = stair.x, z = stair.z }, { x = stair.x + stair.dx * 28, z = stair.z + stair.dz * 28 + ahead }
				check("up the stairs one sees whoever stands at the top", Grid.sees(floor, below, above))
				check("and no further", not Grid.sees(floor, { x = 0, z = 8 }, above))
			end
		end
		-- What is led or kicked comes home from every storey too. Two maps are enough.
		for k = 1, if seed <= 2 then #plan.storeys - 1 else 0 do
			local floor = Grid.new(maze, whole, 1.5)
			local from = nil
			for _, room in whole.rooms do
				from = if Storeys.of(room.box.z) == k and room.wide and room.kind ~= "Stairs" then Grid.nearest(floor, room.box.x, room.box.z) or from else from
			end
			local start = Grid.at(floor, from)
			local led, now = Toys.led(start.x, start.z), 0
			while Storeys.of(led.z) > 0 and now < 240 do
				Toys.home(led, floor, { x = 0, z = -4 }, 14, now, 0.1)
				now += 0.1
			end
			while led.z > 0 and now < 300 do
				Toys.home(led, floor, { x = 0, z = -4 }, 14, now, 0.1)
				now += 0.1
			end
			check(`a unicorn is led home from another storey, {math.round(led.x)} {math.round(led.z)} {math.round(now)} s`, led.z <= 0)
		end
		for _, stair in if seed <= 2 then plan.stairs else {} do
			local floor = Grid.new(maze, whole, 1.5)
			local ahead = (stair.to - stair.from) * SHIFT
			local ends = { { x = stair.x + stair.dx * 6, z = stair.z + stair.dz * 6 }, { x = stair.x + stair.dx * 28, z = stair.z + stair.dz * 28 + ahead } }
			local ground = {
				drag = 1,
				open = function(x: number, z: number): boolean
					return Grid.open(floor, x, z) or Grid.through(floor, x, z) ~= nil
				end,
				through = function(x: number, z: number): number?
					return Grid.through(floor, x, z)
				end,
				inside = function(): boolean
					return false
				end,
				way = function(): boolean
					return true
				end,
			}
			for i = 1, 2 do
				local one, two = ends[i], ends[3 - i]
				local train = Train.new(one.x, one.z)
				Train.whistle(train, 1)
				for _ = 1, 100 do
					local goal = if Storeys.of(train.z) == Storeys.of(two.z) then two else Grid.exit(floor, train, two)
					check("a train finds the stairs", goal ~= nil)
					Train.step(train, ground, goal.x, goal.z, 0.1)
				end
				check("a train follows over the stairs", Storeys.of(train.z) == Storeys.of(two.z) and (train.x - two.x) ^ 2 + (train.z - two.z) ^ 2 < 25)
				local ball = Rolling.new(one.x, one.z)
				local way = if i == 1 then 1 else -1
				Rolling.kick(ball, ground, stair.dx * way, stair.dz * way, 40)
				for _ = 1, 30 do
					Rolling.step(ball, ground, 0.05)
				end
				check("a ball rolls through", Storeys.of(ball.z) == Storeys.of(two.z))
			end
			check("a wall is a wall beside the opening", Grid.through(floor, stair.x + stair.dx * 20 + math.abs(stair.dz) * 7.5, stair.z + stair.dz * 20 + math.abs(stair.dx) * 7.5) == nil)
		end
		-- Somebody runs up the stairs: a hunter behind them notices where they went.
		local stair = plan.stairs[1]
		local floor = Grid.new(maze, whole, 6)
		local mind = Brain.new(stair.x, stair.z, 1)
		mind.yaw = math.atan2(stair.dx, stair.dz)
		local world = { floor = floor, now = 1, people = { { id = 1, x = stair.x + stair.dx * 28, z = stair.z + stair.dz * 28 + (stair.to - stair.from) * SHIFT, speed = 20, crouched = false } }, noises = Stimuli.new(), crew = 1 }
		local ok = pcall(function()
			Brain.sense(mind, world, { sight = 60, crouched = 20, view = 0.2, close = 8 })
		end)
		check("a hunter sees them on the next storey", ok and mind.known[1] ~= nil and mind.known[1].z == world.people[1].z)
	end
	check(`{missing} of {seeds} buildings without their storeys`, missing == 0)
	check(`two stairwells nearly always, {pairs_} of {seeds}`, pairs_ >= seeds * 0.8)
	check("Places.Floors says the same", Places.Floors[id] == #levels + 1)
	local words = {}
	for rule, count in failed do
		table.insert(words, `{rule} x{count}`)
	end
	return `storeys {id}: {checks} checks, target upstairs {upstairs} of {seeds}, {math.round(rooms / math.max(1, seeds - missing))} rooms, up to {most} s, {math.round(slowest * 1000)} ms, ` .. (if #words == 0 then "all pass" else "\nFAILED: " .. table.concat(words, ", "))
end
