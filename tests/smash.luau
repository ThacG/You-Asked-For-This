--!strict
-- Rules for breaking a building: what is left of a wall or a roof, what holds, and that the floors creatures walk on agree with it.
return function(Layout: any, Maze: any, Smash: any, creatures: any, Field: any): string
	local Grid = (require :: any)(creatures.Grid)
	local log, failed, passed = {}, 0, 0
	local function test(name: string, run: () -> ())
		local ok, err = pcall(run)
		if ok then
			passed += 1
		else
			failed += 1
			table.insert(log, `{name}: {err}`)
		end
	end
	local function area(list: { any }): number
		local sum = 0
		for _, rect in list do
			sum += rect.w * rect.d
		end
		return sum
	end
	test("a hole takes exactly its own piece out of a roof", function()
		local random = Random.new(4)
		for _ = 1, 300 do
			local roof = { { x = 0, z = 0, w = 100, d = 60 } }
			local gone = 0
			for _ = 1, 6 do
				local hole = { x = random:NextInteger(-60, 60), z = random:NextInteger(-40, 40), w = random:NextInteger(2, 40), d = random:NextInteger(2, 40) }
				local new = {}
				for _, rect in roof do
					for _, piece in Smash.carve(rect, hole) do
						assert(math.abs(piece.x - hole.x) >= (piece.w + hole.w) / 2 - 1e-6 or math.abs(piece.z - hole.z) >= (piece.d + hole.d) / 2 - 1e-6, "roof left in the hole")
						table.insert(new, piece)
					end
				end
				gone += area(roof) - area(new)
				roof = new
			end
			assert(math.abs(area(roof) + gone - 6000) < 1e-3 and gone >= 0, "roof got lost")
		end
	end)
	for name, layout in { shop = Layout, maze = Maze } :: { [string]: any } do
		for seed = 1, 6 do
			test(`{name} {seed}: walls break, and every floor knows`, function()
				local plan = layout.plan(seed)
				local state, random = Smash.new(plan, layout, seed), Random.new(seed)
				local small, big = Grid.new(layout, plan, 2), Grid.new(layout, plan, 5)
				Smash.watch(state, small, 2)
				Smash.watch(state, big, 5)
				local before, total = #plan.walls, 0
				for i = 1, 60 do -- half of them right on a wall
					local wall = plan.walls[random:NextInteger(1, #plan.walls)]
					local at = if i % 2 == 0 then { x = wall.x + random:NextNumber(-0.4, 0.4) * wall.w, z = wall.z + random:NextNumber(-0.4, 0.4) * wall.d } else { x = random:NextNumber(-layout.Half, layout.Half), z = random:NextNumber(-10, layout.Half * 2) }
					for _, one in Smash.breach(state, { x = at.x, z = at.z, w = 14, d = 14 }) do
						total += 1
						local whole = area({ one.wall })
						assert(math.abs(area(one.left) + area({ one.gone }) - whole) < 1e-3, "a piece of wall got lost")
						assert(math.sqrt(one.gone.x ^ 2 + one.gone.z ^ 2) >= Smash.Keep - 1 and one.gone.z > 0, "a wall by the capsule broke")
						assert(math.max(one.gone.w, one.gone.d) <= 24, "too much wall went down at once")
					end
				end
				assert(total > 3, `only {total} walls broke`)
				assert(#plan.walls == before, "the plan itself changed")
				-- The same building, planned from the start with the holes in it.
				local after = table.clone(plan)
				after.walls = table.move(state.walls, 1, state.fixed, 1, {})
				for body, floor in { [2] = small, [5] = big } do
					local fresh = Grid.new(layout, after, body)
					for id = 1, #fresh.blocked do
						assert(fresh.blocked[id] == floor.blocked[id], `body {body} at {id}: {tostring(floor.blocked[id])} instead of {tostring(fresh.blocked[id])}`)
						assert(fresh.tall[id] == floor.tall[id], `sight at {(id - 1) % layout.Side * layout.Step - layout.Half}, {(id - 1) // layout.Side * layout.Step}: {tostring(floor.tall[id])}`)
					end
				end
			end)
		end
	end
	test("each power breaks what it should", function()
		local plan = Layout.plan(3)
		local function run(power: number): (number, number)
			local things, walls = 0, 0
			for i = 1, #plan.things, 3 do
				local state = Smash.new(plan, Layout, 5)
				local floor = Grid.new(Layout, plan, 5)
				local thing = plan.things[i]
				local mind = { mode = "Charge", power = power, x = thing.x, z = thing.z - 8, yaw = 0 }
				for step = 0, 30, 2 do
					local free, fates, breaches = Smash.ram(state, mind, floor, thing.x, thing.z - 8 + step, 5)
					for _, fate in fates do
						things += if Smash.class(state, fate.index) == "Light" then 0 else 1
					end
					walls += #breaches
					if not free and mind.force and mind.force < 0 then
						break
					end
				end
			end
			return things, walls
		end
		local t1, w1 = run(1)
		local t2, w2 = run(2)
		local t3, w3 = run(3)
		assert(t1 == 0 and w1 == 0, `the weak one broke {t1} things and {w1} walls`)
		assert(t2 > 5 and w2 == 0, `the dinosaur broke {t2} things and {w2} walls`)
		assert(t3 > t2 / 2 and w3 > 0, `the angry one broke {t3} things and {w3} walls`)
	end)
	test("only the strongest open an outer wall, and there is ground behind it", function()
		for name, layout in { shop = Layout, maze = Maze } :: { [string]: any } do
			local plan = layout.plan(2)
			for power = 1, 4 do
				local state, out, inner = Smash.new(plan, layout, 1), 0, 0
				for _, wall in plan.walls do
					for _, one in Smash.breach(state, { x = wall.x, z = wall.z, w = 12, d = 12 }, power) do
						if one.outX then
							out += 1
							assert(math.abs(one.outX) + math.abs(one.outZ) == 1, "a hole without a side")
							local deep = Smash.outside(state, one, 8)
							assert(deep >= 0 and deep <= 8, `a strip of {deep}`)
						else
							inner += 1
						end
					end
				end
				assert((out > 0) == (power == 4), `{name}: power {power} opened {out} outer walls`)
				assert(inner > 0, `{name}: no inner wall broke`)
			end
		end
	end)
	test("rock takes strength, and a pyramid only loses chips", function()
		local plan = Layout.plan(3)
		local kinds = { MossBoulder = 2, DesertRock = 2, Hoodoo = 3, StoneHead = 3, Pillar = 3, Lighthouse = 4, Pyramid = 5, DigMound = 5 }
		for kind, need in kinds do
			local bare = table.clone(plan)
			bare.things = { { kind = kind, x = 0, z = 90, w = 6, d = 6, h = 8 } }
			for power = 1, 4 do
				local state = Smash.new(bare, Layout, 1)
				local fates, chips = Smash.crush(state, 0, 86, 6, power)
				assert((#fates > 0) == (power >= need), `{kind} at power {power}: {#fates}`)
				assert((#chips > 0) == (need == 5 and power >= 3), `{kind} at power {power}: {#chips} chips`)
			end
		end
	end)
	for _, id in { "Desert", "Forest", "Beach", "Graveyard", "Farm" } do
		test(`{id}: a house comes down whole, and only for the strongest`, function()
			local layout = Field.of(id)
			local fell = 0
			for seed = 1, 6 do
				local plan = layout.plan(seed)
				for i, home in plan.homes do
					local weak = Smash.new(plan, layout, seed)
					local state = Smash.new(plan, layout, seed)
					local floor = Grid.new(layout, plan, 3)
					Smash.watch(state, floor, 3)
					local hole = { x = home.x - home.outX * 18, z = home.z - home.outZ * 18, w = 10, d = 10 }
					for _, one in Smash.breach(weak, hole, 3) do
						assert(not one.home, "power 3 took a house")
					end
					local done = Smash.breach(state, hole, 4)
					if #done == 0 then
						assert(math.sqrt(home.x ^ 2 + home.z ^ 2) - 14 <= Smash.Keep, "a house stands for ever")
						continue
					end
					fell += 1
					for _, one in done do
						assert(one.home == i, "the wrong house fell, or the edge of the map opened")
					end
					local left = 0
					for _, wall in state.walls do
						left += if wall.firm and math.sqrt((wall.x - home.x) ^ 2 + (wall.z - home.z) ^ 2) < 21 then 1 else 0
					end
					assert(left == 0, `{left} walls are left of the house`)
					local after = table.clone(plan)
					after.walls = table.move(state.walls, 1, state.fixed, 1, {})
					local fresh, off = Grid.new(layout, after, 3), 0
					for at = 1, #fresh.blocked do
						off += if fresh.blocked[at] ~= floor.blocked[at] then 1 else 0
					end
					assert(off == 0, `the floor is wrong in {off} places`)
				end
			end
			assert(fell > 5, `only {fell} houses fell`)
		end)
	end
	test("a light touch only moves light things", function()
		local plan = Layout.plan(3)
		local state = Smash.new(plan, Layout, 1)
		for i in plan.things do
			local class = Smash.class(state, i)
			for _, fate in Smash.hit(state, i, 0, 1, false) do
				assert(class ~= "Fixed" or fate.index ~= i, "a pillar fell over from a touch")
			end
		end
	end)
	table.insert(log, `{passed} passed, {failed} failed`)
	return table.concat(log, "\n")
end
