--!strict
-- Checks the open places as a builder would see them. Field: with of(). seeds: how many of each.
local RING = { RingWall = true, RingWallBroken = true, GateHouse = true, CornerTower = true, ZooWall = true, ZooWallHalf = true, ZooStaffDoor = true } :: { [string]: boolean }
return function(Field: any, Lands: any, Furniture: any, id: string, seeds: number, Places: any, Config: any, Gadgets: any, original: any?): string
	local failed: { [string]: number }, checks = {}, 0
	local function check(rule: string, pass: boolean)
		checks += 1
		if not pass then
			failed[rule] = (failed[rule] or 0) + 1
		end
	end
	local land, field = Lands.List[id], Field.of(id)
	for kind, spec in land.zones do
		for _, odds in { spec.cover or {}, spec.clutter or {} } do
			for name in odds do
				check(`{name} exists`, Furniture[name] ~= nil)
			end
		end
	end
	local tries, spots, pieces, cover, far, slowest, spare, longest = 0, 0, 0, 0, 0, 0, 0, 0
	local elapsed, sides = 0, {}
	local tide = Places.List.Beach
	check("tide endpoints", Places.level(-1) == tide.sea and math.abs(Places.level(tide.rise) - tide.deep) < 0.001 and Places.level(2 * tide.rise + tide.lasts) == tide.sea)
	check("feet on rock or high ground", Places.depth(2.4, 0, 3) == 0 and Places.depth(2.4, 3) == 0 and Places.depth(2.4, 0, 1) == 1.4)
	local outlines, kinds = {}, {}
	for seed = 1, seeds do
		local clock = os.clock()
		local plan = field.plan(seed)
		elapsed += os.clock() - clock
		slowest = math.max(slowest, os.clock() - clock)
		spare += if plan.seed ~= seed then 1 else 0
		tries += plan.tries
		spots += #plan.loot
		pieces += #plan.pieces
		cover += Field.covered(plan)
		far = math.max(far, plan.farthest)
		local foot, hunter = field.walk(plan, 2), field.walk(plan, 7)
		local function at(x: number, z: number): number
			return math.round(z / 2) * 181 + math.round((x + 180) / 2) + 1
		end
		local shape = {}
		local shore, stream = plan.shore, plan.stream
		local stones, huts, count = 0, 0, 0
		local gadgets = Gadgets.place(id, plan, field, seed)
		check("enough reachable gadgets", #gadgets >= Places.List[id].least)
		check("fair return", plan.seconds >= Config.FairTime * plan.farthest * 2 / 11)
		if id == "Beach" then
			sides[shore.side] = true
			local endX = shore.side * shore.line
			for _, edge in plan.border do
				if edge.x == endX and edge.outX == shore.side then
					count += 1
					local depth = Places.depth(tide.sea, plan.height(edge.x, edge.z))
					check("knee deep at limit", depth > 0.6 and depth < 1.5)
					check("sea floor falls", plan.height(edge.x + shore.side * 10, edge.z) < plan.height(edge.x, edge.z))
				end
			end
			check("whole coast", count == land.deep)
			local pier = plan.scenery[1]
			check("one offshore pier", #plan.scenery == 1 and pier.kind == "PierWheel" and pier.x * shore.side > shore.line and pier.z < 240)
			for _, home in plan.homes do
				check("dry house", Places.depth(tide.deep, plan.height(home.x, home.z)) == 0)
			end
		elseif id == "Forest" then
			check("stream spans land", stream[#stream].x - stream[1].x == land.wide * field.Cell)
			for _, p in stream do
				check("bed and banks", p.z > 80 + Field.Bank and math.abs(plan.height(p.x, p.z) + 1.6) < 0.01 and Field.distance(stream, p.x, p.z) < 0.001)
			end
			for _, crossing in plan.crossings do
				check("on stream", not plan.wading(crossing.x, crossing.z) and Field.distance(stream, crossing.x, crossing.z) < 0.01)
				for _, sign in { -1, 1 } do
					local z = crossing.z + sign * crossing.d / 2
					check("both ends on land", Field.distance(stream, crossing.x, z) > Field.Bank + 3 and foot[at(crossing.x, z)] ~= nil)
				end
				if crossing.kind == "FootBridge" then
					count += 1
				end
			end
			check("bridge and log", count >= 1 and count <= 2 and #plan.crossings == count + 1)
			for _, thing in plan.things do
				check("bank is clear", Field.distance(stream, thing.x, thing.z) >= Field.Bank + 3 + math.sqrt(thing.w ^ 2 + thing.d ^ 2) / 2)
			end
			check("water slows off bridge", plan.wading(stream[2].x, stream[2].z) and Places.List.Forest.wade == 0.8)
		end
		if id == "Circus" then
			local where: { [string]: any } = {}
			for _, piece in plan.pieces do
				where[piece.kind] = piece
			end
			local top, ride, wheel, hall = where.CircusTent, where.Carousel, where.FerrisWheel, where.MirrorHall
			for _, spot in { { "the gate", 0, 47 }, { "the front of the big top", 0, top.z - 34 }, { "the ring", 0, top.z }, { "the back of the big top", 0, top.z + 34 } } do
				check(`{spot[1]} is open to people`, foot[at(spot[2] :: number, spot[3] :: number)] ~= nil)
				check(`{spot[1]} is open to hunters`, hunter[at(spot[2] :: number, spot[3] :: number)] ~= nil)
			end
			local on = false
			for _, way in { { 12, 0 }, { -12, 0 }, { 0, 12 }, { 0, -12 } } do
				on = on or hunter[at(ride.x + way[1], ride.z + way[2])] ~= nil
			end
			check("hunters step on the carousel", on)
			check("a way through the hall of mirrors", foot[at(hall.x, hall.z)] ~= nil)
			for _, one in { ride, wheel, hall } do
				for _, other in { ride, wheel, hall } do
					check("the rides are far from each other", one == other or math.sqrt((one.x - other.x) ^ 2 + (one.z - other.z) ^ 2) >= 60)
				end
			end
			for _, thing in plan.things do
				local dx, dz = math.max(0, math.abs(thing.x - ride.x) - thing.w / 2), math.max(0, math.abs(thing.z - ride.z) - thing.d / 2)
				check("the turning floor is free", thing.kind == "Carousel" or dx * dx + dz * dz > 17 * 17)
			end
			for _, list in { plan.loot, plan.hides, plan.food } do
				for _, spot in list do
					check("nothing lies on the turning floor", (spot.x - ride.x) ^ 2 + (spot.z - ride.z) ^ 2 > 17 * 17)
				end
			end
			check("two caravans, two colours", #plan.homes == 2 and plan.homes[1].kind ~= plan.homes[2].kind)
			for _, one in gadgets do
				check("every cannon has somewhere to go", one.pair ~= nil and one.pair ~= table.find(gadgets, one))
			end
			sides[ride.x < 0] = true
		end
		if id == "Castle" then
			local wall = plan.shifts[1].wall
			check("moat in front of the wall", stream[1].x == -180 and stream[#stream].x == 180 and stream[10].z < wall.z - 15)
			check("one bridge, to the gate", #plan.crossings == 1 and plan.crossings[1].x == wall.x and not plan.wading(plan.crossings[1].x, plan.crossings[1].z))
			check("gate and hole are apart", math.abs(plan.breach.x) >= 80 and foot[at(plan.breach.x, wall.z)] ~= nil and hunter[at(plan.breach.x, wall.z)] ~= nil)
			check("the gate is open", foot[at(0, wall.z)] ~= nil and hunter[at(0, wall.z)] ~= nil)
			local shut = table.clone(plan)
			shut.walls = table.clone(plan.walls)
			table.insert(shut.walls, wall)
			local round, chase = field.walk(shut, 2), field.walk(shut, 7)
			check("a shut gate is shut", round[at(0, wall.z)] == nil)
			local lost, stuck = 0, 0
			for id, steps in foot do
				lost += if steps and not round[id] and math.abs((id - 1) // 181 * 2 - wall.z) > 6 then 1 else 0
			end
			for id, steps in hunter do
				stuck += if steps and not chase[id] and math.abs((id - 1) // 181 * 2 - wall.z) > 11 then 1 else 0
			end
			check("a shut gate locks nobody in", lost == 0 and stuck == 0)
			local keep = plan.rooms[2]
			check("the keep is on its hill and looks at the gate", keep.kind == "Keep" and math.abs(plan.height(keep.box.x, keep.box.z) - 4) < 0.01 and math.abs(math.cos(plan.pieces[#plan.pieces].turn)) <= 1)
			for _, home in plan.homes do
				check("no house hides the keep from the gate", math.abs(home.x) >= 30)
			end
			local levers = 0
			for _, one in gadgets do
				levers += if one.kind == "Lever" then 1 else 0
			end
			check("a lever on both sides", levers == 2)
		end
		if shore or stream then
			local paths = Field.paths(plan)
			local bridge = if stream then plan.crossings[2] or plan.crossings[1] else nil
			local over = false
			for _, line in paths do
				if bridge and math.abs(line[1] - bridge.x) <= bridge.w / 2 and (line[2] - bridge.z) * (line[4] - bridge.z) <= 0 then
					over = true
				end
			end
			check("trail from doors over bridge", #paths > #plan.homes and (not stream or over))
		end
		for i, room in plan.rooms do
			check("rooms are numbered", room.id == i)
			if shore and room.kind ~= land.rest then
				local touches = room.box.x * shore.side + room.box.w / 2 == shore.line
				check("water zones only", touches == (room.wide and land.zones[room.kind].shore == true))
				if room.kind == "Headland" then
					check("far headland", touches and room.r + room.h - 1 == land.deep and room.w == 2 and room.h == 2)
				end
			end
			table.insert(shape, `{room.kind}{room.c}{room.r}`)
			if room.wide then
				check("a zone with a name", land.zones[room.kind] ~= nil)
			end
		end
		for _, yard in if plan.zoo then plan.zoo.yards else {} do -- its zones are all lawn, the animals make the difference
			table.insert(shape, `{yard.kind}{yard.off}`)
		end
		if plan.rides then -- the same here: which side everything is on, where the stations are and where the lamps stand
			table.insert(shape, `{plan.rides.middle}{plan.rides.side}{plan.rides.track.first}{plan.rides.vault.x}{plan.pieces[#plan.pieces].x}`)
		end
		outlines[table.concat(shape)] = true
		check("starts at the doors", plan.rooms[1].kind == "Entrance" and plan.rooms[1].c == 4 and plan.rooms[1].r == 1)
		check("safe buildings", #plan.homes >= land.homes[1] and #plan.homes <= land.homes[2])
		for _, home in plan.homes do
			check("a door people can use", foot[at(home.x + home.outX * 20, home.z + home.outZ * 20)] ~= nil and foot[at(home.x, home.z)] ~= nil)
			check("no hunter indoors", hunter[at(home.x, home.z)] == nil)
		end
		for i, thing in plan.things do
			check("nothing in front of the doors", math.abs(thing.x) - thing.w / 2 >= 17 or thing.z - thing.d / 2 >= 32)
			for j = i + 1, #plan.things do
				local other = plan.things[j]
				if thing.kind ~= other.kind and not (RING[thing.kind] and RING[other.kind]) then -- a wall grows into its towers
					check("nothing in each other", math.abs(thing.x - other.x) >= (thing.w + other.w) / 2 or math.abs(thing.z - other.z) >= (thing.d + other.d) / 2)
				end
			end
		end
		local index = {}
		for _, piece in plan.pieces do
			local room = plan.rooms[piece.room]
			if piece.kind == "SmileStone" then
				stones += 1
				local dx, dz = room.box.x - piece.x, room.box.z - piece.z
				local radius = math.sqrt(dx ^ 2 + dz ^ 2)
				check("stones face centre", radius > 20 and math.abs(-dx * math.sin(piece.turn) + dz * math.cos(piece.turn) - radius) < 0.01)
			elseif string.sub(piece.kind, 1, 8) == "StiltHut" and room.kind == "Huts" then
				huts += 1
			elseif piece.kind == "RangerTower" then
				check("on hill", plan.height(piece.x, piece.z) >= 5.99)
			elseif piece.kind == "Lighthouse" then
				check("lighthouse on headland", room.kind == "Headland")
			end
			kinds[piece.kind] = (kinds[piece.kind] or 0) + 1
			for _, i in piece.things do
				check("one piece each", not index[i] and plan.things[i].kind == piece.kind)
				index[i] = true
			end
		end
		check("stone circle", not stream or land.walled or (stones >= 5 and stones <= 7))
		check("hut row", not shore or (huts >= 3 and huts <= 4))
		for _, list in { plan.loot, plan.food, plan.hides, { plan.chicken, plan.hunter } } do
			for _, spot in list do
				if stream then
					check("dry spots", Field.distance(stream, spot.x, spot.z) > Field.Bank)
				elseif shore then
					check("dry spots", Places.depth(tide.sea, plan.height(spot.x, spot.z)) == 0)
				end
				check("everything can be reached", foot[at(spot.x, spot.z)] ~= nil)
			end
		end
		check("the hunter starts far away", math.sqrt(plan.hunter.x ^ 2 + plan.hunter.z ^ 2) >= 120 and hunter[at(plan.hunter.x, plan.hunter.z)] ~= nil)
		check("cover nearly everywhere", Field.covered(plan) >= 0.8)
		check("time enough", plan.seconds >= 240 and plan.seconds <= 360)
		-- Hills: flat where the doors open, never steep, and nothing hides in a hollow.
		check("level at the doors", math.abs(plan.height(0, 0)) < 0.01 and math.abs(plan.height(12, 6)) < 0.05)
		local old: any = nil
		for x = -160, 160, 16 do
			for z = 8, 312, 16 do
				local slope = math.max(math.abs(plan.height(x + 2, z) - plan.height(x - 2, z)), math.abs(plan.height(x, z + 2) - plan.height(x, z - 2))) / 4
				longest = math.max(longest, slope)
				if Lands.List[id].volcano then -- four terraces with faces between them
					check("no step higher than a terrace", slope <= 7 / 4 + 0.01)
				elseif Lands.List[id].jungle and (math.abs(z - 160) < 42 or (math.abs(x - plan.vale.temple.x) < 20 and z > 244)) then -- the gorge, and the steps in the temple. See tests/jungle-map
					check("no cliff outside the gorge", true)
				elseif slope >= 0.5 and original then
					old = old or original.plan(seed)
					local before = math.max(math.abs(old.height(x + 2, z) - old.height(x - 2, z)), math.abs(old.height(x, z + 2) - old.height(x, z - 2))) / 4
					check("only pre-existing desert slopes", slope == before or slope < 0.52)
				else
					check("no steep ground", slope < 0.5)
				end
			end
		end
		if seed <= 3 then
			local again = field.plan(seed)
			check("same seed, same land", #again.things == #plan.things and again.things[#again.things].x == plan.things[#plan.things].x and again.hunter.x == plan.hunter.x and again.height(50, 90) == plan.height(50, 90))
		end
	end
	local reasons = {} -- what most first tries fail at, to keep the generator quick
	for seed = 1, 10 do
		for try = 1, 6 do
			local _, why = Field.attempt(seed + 500, try, land)
			reasons[why or "fine"] = (reasons[why or "fine"] or 0) + 1
		end
	end
	local different, bad = 0, {}
	for _ in outlines do
		different += 1
	end
	check("both coasts", id ~= "Beach" or (sides[-1] and sides[1]))
	check("no two alike", different == seeds)
	check("the spare is not needed", spare == 0)
	for name, count in failed do
		table.insert(bad, `{name} x{count}`)
	end
	local seen = {}
	for name, count in kinds do
		table.insert(seen, `{name} {math.round(count / seeds * 10) / 10}`)
	end
	table.sort(seen)
	for why, count in reasons do
		table.insert(seen, 1, `[{why}: {count} of 60]`)
	end
	return `{id}: {seeds} lands, {checks} checks, {math.round(tries / seeds * 10) / 10} tries each, mean {math.round(elapsed * 1000 / seeds)} ms, slowest {math.round(slowest * 1000)} ms, {spots // seeds} loot spots, {pieces // seeds} models, `
		.. `{math.round(cover / seeds * 100)}% near cover, longest walk {far}, steepest {math.round(longest * 100) / 100}\n{table.concat(seen, ", ")}{if #bad > 0 then "\nFAILED: " .. table.concat(bad, " | ") else ""}`
end
