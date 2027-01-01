--!strict
-- Whole swimming pools, many of them: does everybody get everywhere with dry feet or up to the knee, do the canals lead to the capsule,
-- does a slide ever end in a wall, and can nobody be locked in when the basin runs empty? from, to: the seeds of this part.
return function(modules: any, from: number, to: number): string
	local maze, Storeys, Grid, DepthMap, TrapPlan = modules.maze, modules.Storeys, modules.Grid, modules.DepthMap, modules.TrapPlan
	local Pool, Furniture, Smash = modules.Pool, modules.Furniture, modules.Smash
	local checks, failed, kinds = 0, {} :: { string }, {} :: { [string]: number }
	local seed = 0
	local function check(rule: string, pass: boolean, more: string?)
		checks += 1
		if not pass then
			kinds[rule] = (kinds[rule] or 0) + 1
			if kinds[rule] <= 2 then
				table.insert(failed, `seed {seed}: {rule} {more or ""}`)
			end
		end
	end
	local function overlap(a: any, b: any, gap: number?): boolean
		return math.abs(a.x - b.x) * 2 < a.w + b.w + (gap or 0) * 2 - 0.02 and math.abs(a.z - b.z) * 2 < a.d + b.d + (gap or 0) * 2 - 0.02
	end
	local function id(x: number, z: number): number
		return math.round(z / maze.Step) * maze.Side + math.round((x + maze.Half) / maze.Step) + 1
	end
	local slowest, slow, water, shapes, short = 0, 0, 0, {} :: { [string]: boolean }, math.huge
	for now = from, to do
		seed = now
		local clock = os.clock()
		local ground = maze.plan(seed)
		local plan = Storeys.add(ground, maze, "Pool", seed)
		local took = os.clock() - clock
		slowest, slow = math.max(slowest, took), slow + took
		local net = plan.pool
		check("its own seed, no spare", ground.seed == seed)
		check("two storeys", plan.storeys ~= nil and #plan.storeys == 2)
		if not net then
			check("has water", false)
			continue
		end

		-- On foot everywhere, on the worst day, without a slide and without swimming. The basin counts as a wall.
		local worst = table.clone(plan)
		worst.walls = table.clone(plan.walls)
		for _, shift in plan.shifts do
			table.insert(worst.walls, shift.wall)
		end
		local foot, hunter = maze.walk(worst, maze.Body.Player), maze.walk(worst, maze.Body.Hunter + 1)
		local lost = 0
		for at, solid in maze.blocked(worst, maze.Body.Player) do
			lost += if not solid and not foot[at] then 1 else 0
		end
		check("nobody is locked in", lost == 0, tostring(lost))
		local moves: { [number]: boolean } = {}
		for _, shift in plan.shifts do
			moves[shift.link] = true
		end
		for i, link in plan.links do
			if not moves[i] then
				check("every opening is reached", foot[id(link.x, link.z)] ~= nil)
				check("hunters fit through every wide one", link.kind ~= "Wide" or hunter[id(link.x, link.z)] ~= nil)
			end
		end
		for name, list in { loot = plan.loot, food = plan.food, hides = plan.hides, starts = { plan.chicken, plan.hunter } } :: { [string]: { any } } do
			for _, spot in list do
				check(`{name} are reached`, foot[id(spot.x, spot.z)] ~= nil)
				check(`{name} lie dry`, spot.z > 380 or Pool.depth(net, spot.x, spot.z) == 0)
				for _, slide in net.slides do
					check(`{name} are not under a slide`, not Pool.within(slide.free, spot.x, spot.z, 0))
				end
			end
		end
		check("enough to find", #plan.loot >= 30, tostring(#plan.loot))

		-- The basin, as the brief has it.
		local basin, hall = net.basin, plan.rooms[net.hall].box
		check("70 by 50 and 14 deep", basin.w == 70 and basin.d == 50 and Pool.depth(net, basin.x, basin.z + 20) == 14)
		check("knee-deep on the side of the capsule", Pool.depth(net, basin.x + 30, basin.z - 20) == Pool.Canal.deep)
		local before = 0
		for z = basin.z - 25, basin.z + 25 do -- a floor one can walk out on
			local deep = Pool.depth(net, basin.x, z)
			check("the bottom rises to the shallow end without a step", z == basin.z - 25 or deep - before <= 1.01, `{z - basin.z}`)
			before = deep
		end
		check("in the middle of its hall", hall.x == basin.x and hall.z == basin.z and hall.w == 120 and hall.d == 80)
		check("the pump room lies under no canal", net.pump.z - net.pump.d / 2 == basin.z + 26)
		local count: { [string]: number } = {}
		for _, thing in plan.things do
			count[thing.kind] = (count[thing.kind] or 0) + 1
			if thing.kind ~= "PoolBasin" and thing.z < 380 then
				check("nothing stands in a canal", not Pool.near({ canals = net.canals, spread = net.spread, slides = {}, basin = { x = 0, z = -900, w = 1, d = 1 } }, thing.x, thing.z, 0), thing.kind)
			end
			check("only what is known", Furniture.List[thing.kind] ~= nil and Smash.Class[thing.kind] ~= nil, thing.kind)
			check("nothing solid in front of the capsule", thing.room ~= 1 or not overlap(thing, { x = 0, z = 14, w = 34, d = 28 }), thing.kind)
		end
		for _, wall in plan.walls do
			check("no wall in front of the capsule", wall.z < 1 or not overlap(wall, { x = 0, z = 14, w = 34, d = 28 }))
			for _, one in net.canals do
				check("no wall across a canal", wall.slide or not overlap(wall, one, -0.2), `{wall.x} {wall.z}`)
			end
		end
		for _, name in { "PoolBasin", "DivingTower", "LifeguardChair", "WaveMachine" } do
			check(`one {name}`, count[name] == 1, tostring(count[name]))
		end
		for name, least in { SaunaHut = 1, TowelRail = 2, TiledColumn = 2, PoolLockers = 1, IceKiosk = 0 } :: { [string]: number } do
			check(`enough {name}`, (count[name] or 0) >= least, tostring(count[name]))
		end

		-- From everywhere in the water the waves carry a crate home, in so many of them.
		local total = 0
		for _, one in net.canals do
			total += one.long
			check("a canal is straight", (one.a.x == one.b.x) ~= (one.a.z == one.b.z))
		end
		water = math.max(water, total)
		local starts = { { x = basin.x, z = basin.z + 20 }, { x = basin.x + 30, z = basin.z }, { x = basin.x - 30, z = basin.z - 20 }, net.canals[#net.canals].a }
		if net.spread then
			table.insert(starts, { x = net.spread.x + 9, z = net.spread.z - 9 })
		end
		for _, one in net.canals do
			table.insert(starts, one.a)
		end
		for _, start in starts do
			local x, z = Pool.afloat(net, start.x, start.z)
			check("a start floats", x ~= nil)
			local steps = 0
			while x and steps < 900 and not Pool.home(net, x, z) do
				local nx, nz = Pool.step(net, x, z, 0.1, {}, true)
				check("it stays in the water", Pool.depth(net, nx, nz) > 0)
				x, z = nx, nz
				steps += 1
			end
			check("the waves carry it to the capsule", x ~= nil and steps < 900, `from {start.x} {start.z} to {x} {z}`)
		end
		-- And one person pushes it there, walking behind it.
		local x, z = Pool.afloat(net, net.exit.x, net.exit.z)
		local walked = 0
		while x and walked < 600 and not Pool.home(net, x, z) do
			local dx, dz = Pool.flow(net, x, z)
			x, z = Pool.step(net, x, z, 0.1, { { x = x - dx * 3, z = z - dz * 3 } }, false)
			walked += 1
		end
		check("one person pushes it home", x ~= nil and walked < 600, `{walked}`)
		check("the last canal ends beside the door", math.abs(net.home.x) > 17 and net.home.z <= 21 and math.abs(net.dry.x) >= 17 and Pool.depth(net, net.dry.x, net.dry.z) == 0)
		check("beside the door one stands on free floor", foot[id(net.dry.x, net.dry.z)] ~= nil or foot[id(net.dry.x + 1, net.dry.z + 1)] ~= nil)
		for _, ladder in net.ladders do
			check("a ladder hangs at the edge over deep water or the shelf", math.abs(math.abs(ladder.x - basin.x) - basin.w / 2) < 0.1 or math.abs(ladder.z - basin.z - basin.d / 2) < 0.1)
			local out = id(math.round((ladder.x - ladder.dx * 4) / 2) * 2, math.round((ladder.z - ladder.dz * 4) / 2) * 2)
			check("above it one stands on the deck", foot[out] ~= nil)
		end

		-- Three slides, from upstairs into three rooms, with free floor in front of them.
		check("three slides", #net.slides == 3, tostring(#net.slides))
		local rooms: { [number]: boolean } = {}
		for _, slide in net.slides do
			check("each into another room", not rooms[slide.room])
			rooms[slide.room] = true
			local m = slide.mouth
			check("it begins upstairs", m.z > 380 and plan.rooms[slide.top].box.z > 380 and foot[id(math.round((m.x - m.dx * 4) / 2) * 2, math.round((m.z - m.dz * 4) / 2) * 2)] ~= nil)
			check("somebody in the mouth is found", Pool.along(slide, m.x + m.dx, m.z + m.dz) == 1)
			local box = plan.rooms[slide.room].box
			check("it ends in a large room, not in the basin or beside the capsule", slide.room ~= net.hall and slide.room ~= 1 and box.w * box.d >= 3200)
			local _, _, _, dx, dz = Pool.at(slide, slide.long)
			local px, pz, py = Pool.at(slide, 0)
			check("the way down begins under the mouth", math.abs(px - m.x) < 0.01 and math.abs(pz - m.z + 400) < 0.01 and py == Pool.Slide.top)
			for far = 1, Pool.whole(slide, true) do
				local x, z, y = Pool.at(slide, far, true)
				check("no jump on the way", (x - px) ^ 2 + (z - pz) ^ 2 + (y - py) ^ 2 < 2.4, `{far}`)
				check("always down", far >= slide.long or y <= py + 0.001)
				if y < Pool.Slide.high then
					check("the low part stays in its room", Pool.within(box, x, z, -2), `{far}`)
					local hit = false
					for _, wall in plan.walls do
						hit = hit or not wall.slide and Pool.within(wall, x, z, 1.9)
					end
					check("it never runs into a wall", not hit, `{far}`)
				end
				px, pz, py = x, z, y
			end
			for _, ahead in { 4, 10, 20 } do
				for _, shift in plan.shifts do
					check("no moving wall where people land", not Pool.within(shift.wall, slide.foot.x + dx * ahead, slide.foot.z + dz * ahead, 1))
				end
				check("people land on free floor", foot[id(math.round((slide.foot.x + dx * ahead) / 2) * 2, math.round((slide.foot.z + dz * ahead) / 2) * 2)] ~= nil, `{ahead}`)
			end
			for _, thing in plan.things do
				check("nothing stands where people land", not overlap(thing, slide.free), thing.kind)
			end
			local look = ""
			for _, one in slide.chutes do
				look ..= string.sub(one.kind, 1, 1)
			end
			shapes[look] = true
		end

		-- The duck fits through every opening it takes and never leaves the water.
		short = math.min(short, net.duckLong)
		for far = 0, net.duckLong * 2, 3 do
			local x, z = Pool.duck(net, far)
			check("the duck stays in the water", Pool.depth(net, x, z) > 0, `{far}`)
			check("and away from the capsule", z > 40)
			local hit = false
			for _, wall in plan.walls do
				hit = hit or not wall.slide and Pool.within(wall, x, z, 3.9)
			end
			check("it swims through no wall", not hit, `{far}`)
		end

		-- Tasks and traps keep out of it.
		local spots = DepthMap.new(maze, plan, {}, seed).spots
		check("places for tasks", #spots >= 12, tostring(#spots))
		for _, spot in spots do
			check("no task in the water", spot.z > 380 or not Pool.near(net, spot.x, spot.z, 2), `{spot.x} {spot.z}`)
		end
	end
	for rule, n in kinds do
		table.insert(failed, 1, `{n} times: {rule}`)
	end
	assert(#failed == 0, `{#failed}+ of {checks} failed:\n{table.concat(failed, "\n")}`)
	local seen = {}
	for look in shapes do
		table.insert(seen, look)
	end
	return string.format("%d checks, %d pools, %d shapes of slide, canals up to %d studs, %.0f ms to plan one, %.0f at most", checks, to - from + 1, #seen, water, slow / (to - from + 1) * 1000, slowest * 1000)
end
