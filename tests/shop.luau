--!strict
-- Checks 100 generated supermarkets, without parts or players. Run it in Studio: pass the server's Shop Layout module.
return function(Layout: any, count: number?): string
	local shops = count or 100
	local failed: { string }, reasons: { [string]: number } = {}, {}
	local first, tries, spare, slowest, total, farthest = 0, 0, 0, 0, 0, 0
	local rooms, fewest, most = 0, 99, 0
	local looks: { [string]: boolean }, different = {}, 0

	local function shape(plan: any): string
		local words = {}
		for _, room in plan.rooms do
			table.insert(words, `{room.kind}{room.c},{room.r},{room.w}`)
		end
		return table.concat(words, " ") .. #plan.walls .. "/" .. #plan.things .. "/" .. plan.chicken.x .. "," .. plan.chicken.z
	end

	for seed = 1, shops do
		local start = os.clock()
		local plan = Layout.plan(seed)
		local took = os.clock() - start
		slowest, total = math.max(slowest, took), total + took
		local function check(rule: string, pass: boolean)
			if not pass then
				table.insert(failed, `seed {seed}: {rule}`)
			end
		end
		tries += plan.tries
		first += if plan.tries == 1 then 1 else 0
		spare += if plan.seed ~= seed then 1 else 0
		farthest = math.max(farthest, plan.farthest)
		rooms += #plan.rooms
		fewest, most = math.min(fewest, #plan.rooms), math.max(most, #plan.rooms)
		for try = 1, plan.tries - 1 do
			local _, why = Layout.attempt(seed, try)
			local short = why or "?"
			reasons[short] = (reasons[short] or 0) + 1
		end
		local look = shape(plan)
		if not looks[look] then
			looks[look] = true
			different += 1
		end
		check("the same seed gives the same shop", seed % 10 ~= 0 or shape(Layout.plan(seed)) == look)

		-- The rules again, worked out here instead of trusting the generator.
		local kinds: { [string]: number }, squares = {}, {}
		for _, room in plan.rooms do
			kinds[room.kind] = (kinds[room.kind] or 0) + 1
			for c = room.c, room.c + room.w - 1 do
				for r = room.r, room.r + room.h - 1 do
					check("no two rooms share a square", squares[r * 10 + c] == nil and c >= 1 and c <= 9 and r >= 1 and r <= 9)
					squares[r * 10 + c] = room.id
				end
			end
		end
		for _, kind in { "Entrance", "Checkouts", "Aisles", "Produce", "Warehouse", "Electrical" } do
			check(`has {kind}`, kinds[kind] ~= nil)
		end
		local ways: { [number]: { [number]: boolean } } = {}
		for _, room in plan.rooms do
			ways[room.id] = {}
		end
		for _, link in plan.links do
			local a, b = plan.rooms[link.a], plan.rooms[link.b]
			check("wide ways only between departments", (link.width >= 14) == (a.wide and b.wide))
			if link.width >= 14 then
				ways[link.a][link.b], ways[link.b][link.a] = true, true
			end
		end
		for _, room in plan.rooms do
			local exits = 0
			for _ in ways[room.id] do
				exits += 1
			end
			check(`{room.kind} has two ways out`, not room.wide or room.kind == "Entrance" or exits >= 2)
		end
		local onFoot, asHunter = Layout.walk(plan, Layout.Body.Player), Layout.walk(plan, Layout.Body.Hunter)
		local function reach(map: any, spot: any): number?
			return map[math.round(spot.z / 2) * 181 + math.round((spot.x + 180) / 2) + 1]
		end
		local found: { [number]: boolean } = {}
		for _, list in { plan.loot, plan.hides, plan.food, { plan.chicken, plan.hunter } } do
			for _, spot in list do
				check("every spot can be reached on foot", reach(onFoot, spot) ~= nil)
				found[(math.floor(spot.z / 40) + 1) * 10 + math.floor((spot.x + 180) / 40) + 1] = true
			end
		end
		for square in squares do
			check("something to find in every square", found[square])
		end
		for _, room in plan.rooms do
			if not room.wide then -- the dinosaur never gets into a staff room
				check(`{room.kind} is safe from the dinosaur`, reach(asHunter, { x = room.box.x, z = room.box.z + 8 }) == nil)
			end
		end
		local function far(a: any, x: number, z: number): number
			return math.sqrt((a.x - x) ^ 2 + (a.z - z) ^ 2)
		end
		check("the dinosaur starts far from the capsule", far(plan.hunter, 0, 0) >= 120 and reach(asHunter, plan.hunter) ~= nil)
		check("the dinosaur starts far from the chicken", far(plan.hunter, plan.chicken.x, plan.chicken.z) >= 120)
		check("the clock is fair", plan.seconds >= 2.5 * 2 * plan.farthest / 16)
		if seed % 10 == 0 then
			task.wait()
		end
	end
	local why = {}
	for reason, times in reasons do
		table.insert(why, `{times}x {reason}`)
	end
	return `{shops} shops, {#failed} broken rules, {different} different, {first} right first time, {tries / shops} tries on average, {spare} used the spare, `
		.. `{fewest} to {most} rooms, longest walk {farthest}, plan time {math.round(total / shops * 1e4) / 10} ms on average and {math.round(slowest * 1e4) / 10} ms at worst\n`
		.. table.concat(why, "; ") .. "\n" .. table.concat(failed, "\n", 1, math.min(#failed, 20))
end
