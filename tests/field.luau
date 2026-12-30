--!strict
-- Checks the open places as a builder would see them. Field: with of(). seeds: how many of each.
return function(Field: any, Lands: any, Furniture: any, id: string, seeds: number): string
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
	local outlines, kinds = {}, {}
	for seed = 1, seeds do
		local clock = os.clock()
		local plan = field.plan(seed)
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
		for i, room in plan.rooms do
			check("rooms are numbered", room.id == i)
			table.insert(shape, `{room.kind}{room.c}{room.r}`)
			if room.wide then
				check("a zone with a name", land.zones[room.kind] ~= nil)
			end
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
				if thing.kind ~= other.kind then
					check("nothing in each other", math.abs(thing.x - other.x) >= (thing.w + other.w) / 2 or math.abs(thing.z - other.z) >= (thing.d + other.d) / 2)
				end
			end
		end
		local index = {}
		for _, piece in plan.pieces do
			kinds[piece.kind] = (kinds[piece.kind] or 0) + 1
			for _, i in piece.things do
				check("one piece each", not index[i] and plan.things[i].kind == piece.kind)
				index[i] = true
			end
		end
		for _, list in { plan.loot, plan.food, plan.hides, { plan.chicken, plan.hunter } } do
			for _, spot in list do
				check("everything can be reached", foot[at(spot.x, spot.z)] ~= nil)
			end
		end
		check("the hunter starts far away", math.sqrt(plan.hunter.x ^ 2 + plan.hunter.z ^ 2) >= 120 and hunter[at(plan.hunter.x, plan.hunter.z)] ~= nil)
		check("cover nearly everywhere", Field.covered(plan) >= 0.8)
		check("time enough", plan.seconds >= 240 and plan.seconds <= 360)
		-- Hills: flat where the doors open, never steep, and nothing hides in a hollow.
		check("level at the doors", math.abs(plan.height(0, 0)) < 0.01 and math.abs(plan.height(12, 6)) < 0.05)
		for x = -160, 160, 16 do
			for z = 8, 312, 16 do
				local slope = math.max(math.abs(plan.height(x + 2, z) - plan.height(x - 2, z)), math.abs(plan.height(x, z + 2) - plan.height(x, z - 2))) / 4
				longest = math.max(longest, slope)
				check("no steep ground", slope < 0.5)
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
	return `{id}: {seeds} lands, {checks} checks, {math.round(tries / seeds * 10) / 10} tries each, slowest {math.round(slowest * 1000)} ms, {spots // seeds} loot spots, {pieces // seeds} models, `
		.. `{math.round(cover / seeds * 100)}% near cover, longest walk {far}, steepest {math.round(longest * 100) / 100}\n{table.concat(seen, ", ")}{if #bad > 0 then "\nFAILED: " .. table.concat(bad, " | ") else ""}`
end
