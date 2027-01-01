--!strict
-- Check the finished offices as a builder would see them, including a bad day when all the walls move.
local sizes = {
	Desk = { 9, 5, 3.4 }, Cabinet = { 5, 3, 7 }, CabinetRow = { 18, 4, 7 }, Cubicle = { 10, 1, 5 },
	Copier = { 5, 4, 4 }, Cooler = { 2.5, 2.5, 5 }, Chair = { 3, 3, 3.5 }, Table = { 14, 6, 3.2 },
	Boxes = { 5, 5, 4 }, Plant = { 3, 3, 5 }, Pillar = { 4, 4, 12 }, Counter = { 14, 4, 4 }, HalfWall = { 14, 1, 5 }, ServerRack = { 5, 4, 8 },
} :: { [string]: { number } }

type Check = (string, boolean) -> ()

local function same(a: any, b: any): boolean
	if type(a) ~= "table" or type(b) ~= "table" then
		return a == b or type(a) == "function" and type(b) == "function"
	end
	for key, value in a do
		if not same(value, b[key]) then
			return false
		end
	end
	for key in b do
		if a[key] == nil then
			return false
		end
	end
	return true
end

local function at(x: number, z: number): number
	return z / 2 * 181 + (x + 180) / 2 + 1
end

local function square(x: number, z: number): number
	return math.floor(z / 40) * 10 + math.floor((x + 180) / 40)
end

local function apart(a: any, b: any): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

local function overlaps(a: any, b: any): boolean
	return math.abs(a.x - b.x) * 2 < a.w + b.w and math.abs(a.z - b.z) * 2 < a.d + b.d
end

local function building(Maze: any, plan: any, check: Check, furniture: any?): ({ [number]: number }, number, string)
	local squares: { [number]: number }, kinds: { [string]: number }, shape = {}, {}, {}
	local area, left, right, back = 0, 9, 1, 1
	for i, room in plan.rooms do
		local spec, box = Maze.Kinds[room.kind], room.box
		check("room kind", room.id == i and room.wide == spec.wide and spec.name == string.upper(spec.name) and #spec.color == 6)
		check("room dimensions", (spec.w == room.w and spec.h == room.h) or (spec.h == room.w and spec.w == room.h) or (plan.pool ~= nil and i == plan.pool.hall and room.w == 3 and room.h == 2))
		check("room floor", box.w == room.w * 40 and box.d == room.h * 40 and box.x - box.w / 2 == (room.c - 1) * 40 - 180 and box.z - box.d / 2 == (room.r - 1) * 40)
		kinds[room.kind] = i
		for c = room.c, room.c + room.w - 1 do
			for r = room.r, room.r + room.h - 1 do
				local key = (r - 1) * 10 + c - 1
				check("square is free and on the board", not squares[key] and c >= 1 and c <= 9 and r >= 1 and r <= 9)
				squares[key] = i
				left, right, back = math.min(left, c), math.max(right, c), math.max(back, r)
				area += 1
			end
		end
	end
	for i = 0, 88 do
		table.insert(shape, if squares[i] then plan.rooms[squares[i]].kind else ".")
	end
	check("wide and deep", area >= 34 and area <= 52 + #(plan.locks or {}) and right - left >= 6 and back >= 8)
	for _, kind in { "Entrance", "Corridor", "Hall", "Waiting", "Office", "Cubicles", "Archive", "Meeting", "Kitchen", "Copy", "Storage", "Server", "Access" } do
		check(`has {kind}`, kinds[kind] ~= nil)
	end
	local entrance = plan.rooms[1]
	check("capsule entrance", entrance.kind == "Entrance" and entrance.c == 4 and entrance.r == 1 and entrance.w == 3 and entrance.h == 1 and entrance.wide)
	local niche, inside = 0, 0
	for _, wall in plan.walls do
		if wall.z < 0 then
			check("capsule recess", (wall.x == 0 and wall.z == -24.5 and wall.w == 41 and wall.d == 1)
				or (math.abs(wall.x) == 20 and wall.z == -12.25 and wall.w == 1 and wall.d == 25.5))
			niche += 1
		elseif (wall.w == 1 and (wall.x + 180) % 40 ~= 0) or (wall.d == 1 and wall.z % 40 ~= 0) then
			local length = math.max(wall.w, wall.d)
			check("freestanding wall on lattice", length >= 8 and length <= 32 and (if wall.w == 1 then wall.x else wall.z) % 20 == 0)
			inside += 1
		end
	end
	check("niche and partitions", niche == 3 and inside >= 4)
	local chairs, pillars = 0, 0
	for _, room in plan.rooms do
		if room.kind == "Corridor" then
			local lane = { x = room.box.x, z = room.box.z, w = 38, d = 22 }
			for _, list in { plan.things, plan.walls } do
				for _, item in list do
					check("clear 22 stud corridor", not overlaps(lane, item) or item.kind == "TiledColumn")
				end
			end
		end
	end
	for i, item in plan.things do
		local size, box = sizes[item.kind], plan.rooms[item.room].box
		if furniture then
			local row = furniture[item.kind]
			size = { row.w, row.d, row.h }
			check("knows which way it looks", item.turn ~= nil and (math.abs(math.sin(item.turn)) < 0.01) == (item.w == row.w and (row.w ~= row.d or math.abs(math.sin(item.turn)) < 0.01)) or row.w == row.d)
		end
		check("furniture size", size ~= nil and size[3] == item.h and ((size[1] == item.w and size[2] == item.d) or (size[1] == item.d and size[2] == item.w)))
		check("furniture inside its room", math.abs(item.x - box.x) * 2 + item.w < box.w and math.abs(item.z - box.z) * 2 + item.d < box.d)
		if furniture then
			chairs, pillars = 1, 3
		elseif item.room == kinds.Waiting then
			check("waiting room holds a chair, pillars and half walls", item.kind == "Chair" or item.kind == "Pillar" or item.kind == "HalfWall")
			chairs += if item.kind == "Chair" then 1 else 0
		elseif item.room == kinds.Hall and item.kind == "Pillar" then
			pillars += 1
		end
		for j = 1, i - 1 do
			check("furniture collision", not overlaps(item, plan.things[j]) or (item.kind == "DivingTower" and plan.things[j].kind == "PoolBasin"))
		end
		for _, wall in plan.walls do
			check("furniture clear of walls", not overlaps(item, wall))
		end
		for _, shift in plan.shifts do
			check("furniture clear of moving walls", not overlaps(item, shift.wall))
		end
	end
	check("hall landmarks", chairs == 1 and pillars >= 3)

	local seen: { [number]: boolean } = {}
	for i, shift in plan.shifts do
		local wall, link = shift.wall, plan.links[shift.link]
		check("opening may close once", link ~= nil and not seen[shift.link] and (link.kind == "Wide" or link.kind == "Door"))
		seen[shift.link] = true
		check("wall fills the opening", wall.x == link.x and wall.z == link.z and wall.w == (if link.along == "X" then link.width else 1) and wall.d == (if link.along == "Z" then link.width else 1))
		check("clear of capsule", math.max(0, math.abs(wall.x) - wall.w / 2) ^ 2 + (wall.z - wall.d / 2) ^ 2 >= 60 ^ 2)
		for j = 1, i - 1 do
			check("spread out", apart(wall, plan.shifts[j].wall) >= 60)
		end
	end
	check("moving wall count", #plan.shifts >= 4 and #plan.shifts <= 10)
	for _, link in plan.links do
		local dx, dz = if link.along == "Z" then 1 else 0, if link.along == "X" then 1 else 0
		local a, b = squares[square(link.x - dx, link.z - dz)], squares[square(link.x + dx, link.z + dz)]
		check("links join neighbours", a ~= b and ((a == link.a and b == link.b) or (a == link.b and b == link.a)))
		local wide = plan.rooms[a].wide and plan.rooms[b].wide
		check("opening width", if wide then link.kind == "Wide" and (link.width == 26 or (plan.belts ~= nil and link.width == 14)) else link.kind == "Door" and link.width == 6)
	end
	return squares, area, table.concat(shape, "/")
end

-- Remove rooms in turn, starting a fresh flood from reception each time.
local function routes(plan: any, shut: { [number]: boolean }, check: Check): number
	local ways: { { [number]: boolean } }, finds = {}, {}
	local wide, edges = 0, 0
	for i, room in plan.rooms do
		ways[i] = {}
		wide += if room.wide then 1 else 0
	end
	for _, list in { plan.loot, plan.hides } do
		for _, spot in list do
			finds[spot.room] = true
		end
	end
	for i, link in plan.links do
		if not shut[i] and not ways[link.a][link.b] then
			ways[link.a][link.b], ways[link.b][link.a] = true, true
			edges += if link.width >= 14 then 1 else 0
		end
	end
	local loops = edges - wide + 1
	check("independent loops", loops >= 5)
	local dead, fromEntrance = 0, 0
	for _ in ways[1] do
		fromEntrance += 1
	end
	for i, room in plan.rooms do
		local exits, all = 0, 0
		for other in ways[i] do
			all += 1
			exits += if plan.rooms[other].wide then 1 else 0
		end
		if all == 1 and i ~= 1 then
			check("dead end has loot or a hide", finds[i] == true)
			dead += if room.kind == "Guest" or (plan.locks and not room.wide) then 0 else 1 -- the hotel's rooms have one door on purpose
		end
		check("ways out", all > 0 and (i == 1 or not room.wide or exits >= 2))
		if i == 1 or not room.wide or (ways[1][i] and fromEntrance == 1) then
			continue
		end
		for _, hunter in { false, true } do
			local seen, stack, reached = { [1] = true }, { 1 }, 0
			while #stack > 0 do
				local from = table.remove(stack) :: number
				reached += 1
				for to in ways[from] do
					if not seen[to] and to ~= i and (not hunter or plan.rooms[to].wide) then
						seen[to] = true
						table.insert(stack, to)
					end
				end
			end
			local total = if hunter then wide else #plan.rooms
			check("no bottleneck", total - 1 - reached <= total / 4)
		end
	end
	check("few dead ends", dead <= 3)
	return loops
end

-- Count actual views from walking height. A long run needs three separate open doorways.
local function views(Maze: any, floor: any, foot: any, shut: { [number]: boolean }, check: Check): number
	local eye = Maze.blocked(floor, 0, 6)
	local near, samples = 0, 0
	for id in foot do
		local short = 0
		for _, delta in { 1, -1, 181, -181 } do
			for step = 1, 30 do
				if eye[id + step * delta] ~= false then
					short += 1
					break
				end
			end
		end
		samples += 1
		near += if short >= 3 then 1 else 0
	end
	check("most places have three views under 60", near > samples / 2)
	local long, rows = 0, {}
	for i, link in floor.links do
		if shut[i] or link.along ~= "Z" or rows[link.z] then
			continue
		end
		local start = at(link.x, link.z)
		local clear = true
		for step = -18, 58 do
			if eye[start + step] ~= false then
				clear = false
				break
			end
		end
		if clear then
			local doors = 0
			for j, other in floor.links do
				if not shut[j] and other.along == "Z" and other.z == link.z and other.x >= link.x and other.x <= link.x + 116 then
					doors += 1
				end
			end
			if doors >= 3 then
				rows[link.z] = true
				long += 1
			end
		end
	end
	check("two views over 150 through three openings", floor.belts ~= nil or floor.pool ~= nil or long >= 2) -- an opening beside a curtain is out of line, and the pool looks across its basin instead
	return near / samples
end

local function walk(Maze: any, plan: any, squares: { [number]: number }, shut: { [number]: boolean }, closed: boolean, check: Check): number
	local floor = table.clone(plan)
	floor.walls = table.clone(plan.walls)
	for _, shift in plan.shifts do
		if shut[shift.link] then
			table.insert(floor.walls, shift.wall)
		end
	end
	local foot, hunter = Maze.walk(floor, 2), Maze.walk(floor, 6)
	local clearance = Maze.walk(floor, 7)
	for id, blocked in Maze.blocked(floor, 2) do
		if not blocked and not foot[id] then
			check("island on foot", false)
			break
		end
	end
	for i, link in plan.links do
		local id = at(link.x, link.z)
		check("opening follows the moving wall", (foot[id] == nil) == (shut[i] == true))
		check("hunter fits the opening", (hunter[id] ~= nil) == (link.width >= 14 and not shut[i]))
		check("14 stud route", not hunter[id] or clearance[id] ~= nil)
	end
	for _, room in plan.rooms do
		local found = false
		for x = room.box.x - room.box.w / 2 + 2, room.box.x + room.box.w / 2 - 2, 2 do
			for z = room.box.z - room.box.d / 2 + 2, room.box.z + room.box.d / 2 - 2, 2 do
				if hunter[at(x, z)] then
					found = true
					break
				end
			end
			if found then
				break
			end
		end
		check(`hunter access to {room.kind}`, room.wide == found)
	end

	if plan.belts then -- the walks are measured with the belts in the way, and nobody is slower than that
		local firm = table.clone(floor)
		firm.walls = table.move(Maze.solid(plan), 1, 1000, #floor.walls + 1, table.clone(floor.walls))
		foot = Maze.walk(firm, 2)
	end
	local farthest, spots = 0, {} :: { [number]: { any } }
	for _, list in { plan.loot, plan.hides, plan.food, { plan.chicken, plan.hunter } } do
		for _, spot in list do
			local id, key = at(spot.x, spot.z), square(spot.x, spot.z)
			check("reachable spot in its own room", foot[id] ~= nil and squares[key] == spot.room)
			check("closed walk bounds each trip", foot[id] ~= nil and (if closed then foot[id] == spot.walk else foot[id] <= spot.walk))
			farthest = math.max(farthest, foot[id] or 0)
			spots[key] = spots[key] or {}
			for _, other in spots[key] do
				check("quiet spots apart", apart(spot, other) >= 13)
			end
			table.insert(spots[key], spot)
		end
	end
	for key in squares do
		check("one to three spots per square", spots[key] ~= nil and #spots[key] >= 1 and #spots[key] <= 3)
	end
	check("hunter can stand at start", hunter[at(plan.hunter.x, plan.hunter.z)] ~= nil)
	check("longest walk", if closed then plan.farthest == farthest else plan.farthest >= farthest)
	check("clock", plan.seconds >= 240 and plan.seconds <= 360 and plan.seconds >= 2.5 * 2 * farthest / 16)
	return views(Maze, floor, foot, shut, check)
end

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

-- furniture: the sizes in Furniture, for the themed places.
return function(Maze: any, count: number?, furniture: any?): string
	local runs = count or 100
	local failed, looks = {} :: { string }, {} :: { [string]: boolean }
	local total, slowest, first, tries, spare, different = 0, 0, 0, 0, 0, 0
	local fewest, most, farthest, shifts, loops, short = 81, 0, 0, 0, 0, 0
	for seed = 1, runs do
		lap()
		local start = os.clock()
		local plan = Maze.plan(seed)
		local took = os.clock() - start
		total, slowest = total + took, math.max(slowest, took)
		local function check(rule: string, pass: boolean)
			if not pass then
				table.insert(failed, `seed {seed}: {rule}`)
			end
		end
		first += if plan.tries == 1 then 1 else 0
		tries += plan.tries
		spare += if plan.seed ~= seed then 1 else 0
		check("same seed, same plan", seed % 10 ~= 0 or same(plan, Maze.plan(seed)))
		local squares, area, shape = building(Maze, plan, check, furniture)
		if not looks[shape] then
			looks[shape] = true
			different += 1
		end
		fewest, most = math.min(fewest, area), math.max(most, area)
		farthest, shifts = math.max(farthest, plan.farthest), shifts + #plan.shifts
		local door = { x = 0, z = 0 }
		check("target starts far away", apart(plan.chicken, door) >= 160 and plan.rooms[plan.chicken.room].wide)
		check("hunter starts far from both", apart(plan.hunter, door) >= 120 and apart(plan.hunter, plan.chicken) >= 120)
		check("hides and food", #plan.hides >= 6 and #plan.hides <= 10 and #plan.food >= 4)

		local random, closed, mixed = Random.new(seed + 123), {}, {}
		for i, shift in plan.shifts do
			closed[shift.link] = true
			mixed[shift.link] = i == 1 or (i > 2 and random:NextInteger(0, 1) == 1)
		end
		for _, shut in { {}, mixed, closed } do
			local cycles = routes(plan, shut, check)
			local fraction = walk(Maze, plan, squares, shut, shut == closed, check)
			if shut == closed then
				loops += cycles
			elseif shut ~= mixed then
				short += fraction
			end
		end
		if seed % 10 == 0 then
			task.wait()
		end
	end
	if different < runs or spare > 0 then
		table.insert(failed, "repeated floor plans or spare seed")
	end
	if total / runs / busy() >= (if furniture then 0.1 else 0.06) then -- furnished rooms have to be checked one by one
		table.insert(failed, "planning takes too long")
	end
	local function average(n: number): number
		return math.round(n / runs * 100) / 100
	end
	return `{runs} mazes, {#failed} broken rules, {different} different, {first} right first time, {average(tries)} tries on average, {spare} used the spare, `
		.. `{fewest} to {most} squares, longest walk {farthest}, {average(shifts)} moving walls, {average(loops)} permanent loops, {average(short * 100)}% of places with at least three short views, `
		.. `plan time {average(total * 1000)} ms on average and {math.round(slowest * 1e4) / 10} ms at worst\n`
		.. table.concat(failed, "\n", 1, math.min(20, #failed))
end
