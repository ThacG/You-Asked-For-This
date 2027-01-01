--!strict
-- Whole cruise ships, many of them: three decks over each other, every room reached on foot and by hunters over the stairwells alone, also
-- with every door shut and the safe at either end of its track, and whatever slides never leaves the floor. from, to: the seeds of this part.
return function(run: any, server: any, from: number, to: number): string
	local load = require :: any
	local maze, Storeys, Ship = load(server.Backrooms.Maze).of("Cruise"), load(server.Storeys), load(server.Backrooms.Ship)
	local Grid, DepthMap, Cruise, Furniture, Smash = load(server.Creatures.Grid), load(server.DepthMap), load(run.Cruise), load(run.Furniture), load(server.Smash)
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
	local function overlap(a: any, b: any): boolean
		return math.abs(a.x - b.x) * 2 < a.w + b.w - 0.02 and math.abs(a.z - b.z) * 2 < a.d + b.d - 0.02
	end
	local function id(x: number, z: number): number
		return math.round(z / maze.Step) * maze.Side + math.round((x + maze.Half) / maze.Step) + 1
	end
	local slowest, slow, spares, two = 0, 0, 0, 0
	for now = from, to do
		seed = now
		local clock = os.clock()
		local plan = Storeys.add(maze.plan(seed), maze, "Cruise", seed)
		local took = os.clock() - clock
		slowest, slow = math.max(slowest, took), slow + took
		spares += if plan.seed ~= seed then 1 else 0
		local net = plan.ship
		check("has a ship", net ~= nil)
		if not net then
			continue
		end
		check("one deck below and one above", #plan.storeys == 3 and plan.storeys[2] == -1 and plan.storeys[3] == 1 and net.lower == 1 and net.upper == 2)
		local wells = { [1] = 0, [2] = 0 }
		for _, stair in plan.stairs do
			check("every stairwell begins on the middle deck", stair.from == 0)
			wells[stair.to] += 1
		end
		check("stairs to both decks", wells[1] >= 1 and wells[2] >= 1)
		two += if wells[1] == 2 and wells[2] == 2 then 1 else 0

		-- On the worst moment: every door has fallen shut, and the safe stands at one end or the other.
		local safe = net.safe
		for _, side in { -1, 1 } do
			local worst = table.clone(plan)
			worst.walls, worst.things = table.clone(plan.walls), table.clone(plan.things)
			for _, shift in plan.shifts do
				table.insert(worst.walls, shift.wall)
			end
			table.insert(worst.things, { kind = "ShipSafe", room = safe.room, x = safe.x + side * safe.run, z = safe.z, w = 7, d = 6, h = 8 })
			for _, thing in plan.things do
				check("nothing stands on the track of the safe", not overlap(thing, { x = safe.x, z = safe.z, w = safe.run * 2 + 7, d = 6 }), thing.kind)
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
					check("hunters fit through every wide one", link.kind ~= "Wide" or hunter[id(link.x, link.z)] ~= nil, `{plan.rooms[link.a].kind} {plan.rooms[link.b].kind}`)
				end
			end
			for name, list in { loot = plan.loot, food = plan.food, hides = plan.hides, starts = { plan.chicken, plan.hunter } } :: { [string]: { any } } do
				for _, spot in list do
					check(`{name} are reached`, foot[id(spot.x, spot.z)] ~= nil)
				end
			end
			-- Everything there is to do has free floor beside it, within reach of an arm.
			local function near(x: number, z: number, reach: number): boolean
				for dx = -14, 14, 2 do
					for dz = -14, 14, 2 do
						local px, pz = math.round(x / 2) * 2 + dx, math.round(z / 2) * 2 + dz
						if (px - x) ^ 2 + (pz - z) ^ 2 <= reach * reach and foot[id(px, pz)] then
							return true
						end
					end
				end
				return false
			end
			for name, list in { dome = net.domes, swan = net.swans, pump = net.pumps, lift = net.lift, wheel = { net.wheel }, rope = { net.rope }, stage = { net.stage }, guest = { net.guest }, safe = { { x = safe.x + safe.mark * safe.run, z = safe.z } } } :: { [string]: { any } } do
				for _, one in list do
					check(`a {name} is in reach`, near(one.x, one.z, if name == "swan" then 6 elseif name == "stage" then 15 else 7), `{one.x} {one.z}`)
				end
			end
			for name, list in { lift = net.lift, pump = net.pumps, stage = { net.stage }, guest = { net.guest }, wheel = { net.wheel } } :: { [string]: { any } } do
				for _, one in list do -- its front looks into the room, and not at a wall
					local thing = one.thing and plan.things[one.thing]
					local room, x, z = plan.rooms[one.room], one.x - math.sin(one.turn) * 3, one.z + math.cos(one.turn) * 3
					check(`the front of a {name} looks into its room`, math.abs(x - room.box.x) < room.box.w / 2 - 1 and math.abs(z - room.box.z) < room.box.d / 2 - 1, `{one.x} {one.z} {one.turn} {thing and thing.kind}`)
				end
			end
			for _, room in plan.rooms do
				if room.wide and room.kind ~= "Stairs" then
					local found = false
					for x = room.box.x - room.box.w / 2 + 8, room.box.x + room.box.w / 2 - 8, 2 do
						for z = room.box.z - room.box.d / 2 + 8, room.box.z + room.box.d / 2 - 8, 2 do
							found = found or hunter[id(x, z)] ~= nil
						end
					end
					check("a big hunter gets into every wide room", found, room.kind)
				end
			end
		end

		-- The ballroom goes through all decks, and its stairs meet the gallery and the hold.
		local at: { [string]: any }, count: { [string]: number } = {}, {}
		for _, room in plan.rooms do
			at[room.kind] = at[room.kind] or room
			count[room.kind] = (count[room.kind] or 0) + 1
			check("a deck has names of its own", room.storey == nil or room.kind == "Stairs" or (room.name ~= nil and room.name ~= ""))
		end
		for _, kind in { "Hall", "Hold", "Gallery", "Engine", "Sundeck", "Bridge", "Boats", "Funnels", "Office", "Waiting", "Copy", "Meeting", "Kitchen" } do
			check(`has a {kind}`, at[kind] ~= nil)
		end
		local hall, hold, gallery = at.Hall, at.Hold, at.Gallery
		check("the gallery lies over the ballroom, and the hold under it", hold.box.x == hall.box.x and hold.box.z - 400 == hall.box.z and gallery.box.x == hall.box.x and gallery.box.z - 800 == hall.box.z)
		check("no hunter on the gallery", not gallery.wide)
		local pieces: { [string]: any }, many: { [string]: number } = {}, {}
		for _, thing in plan.things do
			pieces[thing.kind] = thing
			many[thing.kind] = (many[thing.kind] or 0) + 1
			check("only what is known", Furniture.List[thing.kind] ~= nil and Smash.Class[thing.kind] ~= nil, thing.kind)
			check("nothing solid in front of the capsule", thing.room ~= 1 or not overlap(thing, { x = 0, z = 14, w = 34, d = 28 }), thing.kind)
		end
		for _, name in { "ShipStairs", "ShipHatch", "ShipVoid", "ShowStage", "ShipBridge", "ShipFunnel", "Lifeboat", "SunPool" } do
			check(`one {name}`, many[name] == 1, tostring(many[name]))
		end
		check("two tables, two pumps, two engines, two ends of the lift", many.BuffetTable == 2 and many.ShipPump == 2 and many.ShipEngine == 2 and many.DumbWaiter == 2)
		if pieces.ShipHatch and pieces.ShipStairs then
			check("the way down begins between the stairs", pieces.ShipHatch.x == pieces.ShipStairs.x and pieces.ShipHatch.z - 400 == pieces.ShipStairs.z and math.abs((pieces.ShipHatch.turn - pieces.ShipStairs.turn) % (math.pi * 2)) < 0.01)
		end

		-- Whatever slides stays on the floor, away from stairs, and comes to rest where people get to.
		local floor, foot = Grid.new(maze, plan, 2), maze.walk(plan, maze.Body.Player)
		local moved = 0
		for _, side in { -1, 1 } do
			for _, spot in plan.loot do
				local x = spot.x
				for _ = 1, 70 do
					x = Cruise.slide(net, x, spot.z, side * 1.4, function(px, pz)
						return not Grid.open(floor, px, pz)
					end)
				end
				moved += math.abs(x - spot.x)
				check("it slides along its own deck", math.abs(x) <= 180)
				check("nothing slides in front of the capsule or onto stairs", x == spot.x or Cruise.free(net, x, spot.z))
				local close = false
				for dx = -6, 6, 2 do
					for dz = -6, 6, 2 do
						close = close or foot[id(math.round(x / 2) * 2 + dx, math.round(spot.z / 2) * 2 + dz)] ~= nil
					end
				end
				check("people get to it", close, `{x} {spot.z}`)
			end
		end
		check("things move at all", moved / #plan.loot > 6, tostring(moved / #plan.loot))
		check("doors on both sides or at least four", #net.doors >= 4)
		check("portholes are in the hull", #net.portholes >= 4)
		check("much to hold on to", #net.holds > 60)
		check("enough to find", #plan.loot >= 40, tostring(#plan.loot))
		local spots = DepthMap.new(maze, plan, {}, seed).spots
		check("places for tasks", #spots >= 20, tostring(#spots))
		for _, spot in spots do
			check("no task on stairs or on the track", Cruise.free(net, spot.x, spot.z))
		end

		-- Something too big for a ceiling gets the middle deck alone.
		local flat = Storeys.add(maze.plan(seed), maze, "Cruise", seed, true)
		check("one deck for giants", flat.ship ~= nil and flat.ship.flat == true and #(flat.storeys or { 0 }) == 1 and not flat.ship.wheel)
	end
	check("nearly always two stairwells to each deck", two >= (to - from + 1) * 0.8, tostring(two))
	for rule, n in kinds do
		table.insert(failed, 1, `{n} times: {rule}`)
	end
	assert(#failed == 0, `{#failed}+ of {checks} failed:\n{table.concat(failed, "\n")}`)
	return string.format("%d checks, %d ships, %d on another ground, %d with all four stairwells, %.0f ms to plan one, %.0f at most", checks, to - from + 1, spares, two, slow / (to - from + 1) * 1000, slowest * 1000)
end
