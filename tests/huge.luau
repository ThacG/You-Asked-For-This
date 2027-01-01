--!strict
-- Everything that is huge by nature, played out on the real maps without parts: do they get everywhere, is everything announced, does
-- the trick against each of them work on foot, and does it always end?
return function(only: string, load: (any) -> any, paths: any): string
	local Huge, Common = load(`{paths.run}/Huge.luau`), load(`{paths.server}/Creatures/Huge/Common.luau`)
	local Grid, Homeward, Giant = load(`{paths.server}/Creatures/Grid.luau`), load(`{paths.server}/Homeward.luau`), load(`{paths.server}/Creatures/Giant.luau`)
	local RunConfig, Lands, Field, Maze = load(`{paths.run}/RunConfig.luau`), load(`{paths.server}/Open/Lands.luau`), load(paths.field), load(paths.maze)
	local Kind = load(`{paths.server}/Creatures/Huge/{only}.luau`)
	local log, passed, failed = {}, 0, 0
	local function test(name: string, run: () -> string?)
		local ok, said = pcall(run)
		passed += if ok then 1 else 0
		failed += if ok then 0 else 1
		if not ok or said then
			table.insert(log, `{name}: {said}`)
		end
	end
	local DT = 0.1
	local open, halls = {}, { "Backrooms", "Mansion", "Museum", "Hospital" }
	for id in Lands.List do
		table.insert(open, id)
	end
	table.sort(open)
	local fields: { [string]: any } = {}
	local function field(id: string, seed: number): any
		local key = `{id}{seed}`
		if not fields[key] then
			local layout = if id == "Supermarket" then load(paths.layout) elseif Lands.List[id] then Field.of(id) else Maze.of(id)
			local plan = layout.plan(seed)
			local floor = Grid.new(layout, plan, 1)
			fields[key] = Common.field(plan, floor, Lands.List[id] ~= nil, Homeward.map(floor))
		end
		return fields[key]
	end
	local function person(id: number, x: number, z: number): any
		return { id = id, x = x, z = z, vx = 0, vz = 0, loud = 0, open = true, hits = 0, mercy = 0 }
	end
	local function go(one: any, map: any, turn: number?, speed: number) -- on the grid where it can, or it stands
		one.vx, one.vz = 0, 0
		if turn then
			for try = 0, 8 do
				local way = (turn :: number) + math.ceil(try / 2) * 0.5 * (if try % 2 == 0 then 1 else -1)
				local x, z = one.x + math.sin(way) * speed * DT, one.z + math.cos(way) * speed * DT
				if Grid.open(map.floor, x, z) and (x * x + z * z) > 20 ^ 2 then
					one.vx, one.vz = math.sin(way) * speed, math.cos(way) * speed
					one.x, one.z = x, z
					break
				end
			end
		end
		local pace = math.sqrt(one.vx ^ 2 + one.vz ^ 2)
		one.loud = if pace > 18 then 150 elseif pace > 10 then 85 else 0
		one.sneaks = pace > 0 and pace <= 10
	end
	local function start(map: any, random: any, id: number): any
		local at = Common.landing(map, random, { x = 0, z = map.far * 0.5 }, 0, 120) or { x = 0, z = 60 }
		return person(id, at.x, at.z)
	end
	-- Plays one contract. act: what everybody does, and it says who gets hit by what.
	local function play(map: any, mind: any, world: any, seconds: number, act: (number) -> (), seen: ((any, number) -> ())?): { [string]: number }
		local live, stats = {}, { strikes = 0 }
		local modeAt, mode = 0, mind.mode
		for tick = 1, seconds * 10 do
			local now = tick * DT
			world.now = now
			act(now)
			Kind.step(mind, world)
			if mind.mode ~= mode then
				mode, modeAt = mind.mode, now
			end
			stats.longest = math.max(stats.longest or 0, if mode == "Walk" and only == "Cyclops" then 0 else now - modeAt)
			for _, one in mind.strikes do
				stats.strikes += 1
				stats[one.kind] = (stats[one.kind] or 0) + 1
				if one.kind ~= "Peek" then
					assert(Common.clear(one.x, one.z, one.radius - 0.01), `{one.kind} at {one.x}, {one.z} is beside the capsule`)
					assert(one.lands - now >= (if one.kind == "Step" then 1.35 else 1.2), `{one.kind} comes after {one.lands - now} s`)
				end
				assert(one.x == one.x and one.z == one.z, "nowhere")
				if seen then
					seen(one, now)
				end
				table.insert(live, one)
			end
			table.clear(mind.strikes)
			for i = #live, 1, -1 do
				local one = live[i]
				local stays = one.kind == "March" or one.kind == "Lava" -- these go on hurting until they are over
				if now >= one.lands then
					if not stays or one.gone or now >= one.lands + one.lasts then
						table.remove(live, i)
						if stays then
							continue
						end
					end
					for _, who in world.people do
						if one.hurts > 0 and not who.safe and now >= who.mercy and Giant.hits(one, who.x, who.z, 0, now - DT, now) then
							who.hits += 1
							who.mercy = now + 1.5
							stats.hits = (stats.hits or 0) + 1
							stats["hit" .. one.kind] = (stats["hit" .. one.kind] or 0) + 1
						end
					end
				end
			end
			world.live = live
		end
		return stats
	end
	local function covers(world: any, one: any): any -- the mark on the ground somebody stands in
		for _, strike in world.live or {} do
			if strike.hurts > 0 and (strike.x - one.x) ^ 2 + (strike.z - one.z) ^ 2 < (strike.radius + 2) ^ 2 then
				return strike
			end
		end
		return nil
	end
	local function out(one: any, strike: any): number
		return if (one.x - strike.x) ^ 2 + (one.z - strike.z) ^ 2 < 0.1 then 0 else math.atan2(one.x - strike.x, one.z - strike.z)
	end
	-- On foot to there. The way is only looked for now and then.
	local function towards(one: any, map: any, to: any, now: number, speed: number)
		local way = one.way
		if not way or now >= way.again or Common.far(way.to, to) > 6 then
			way = { again = now + 1.5, to = { x = to.x, z = to.z }, path = Grid.path(map.floor, one, to) or {}, next = 2 }
			one.way = way
		end
		while way.path[way.next] and Common.far(way.path[way.next], one) < 2 do
			way.next += 1
		end
		local spot = way.path[way.next] or to
		go(one, map, math.atan2(spot.x - one.x, spot.z - one.z), speed)
	end
	local function wander(one: any, map: any, random: any, now: number, speed: number)
		if now >= (one.turnAt or 0) then
			one.turn, one.turnAt = random:NextNumber(0, 6.28), now + random:NextNumber(1.5, 5)
		end
		go(one, map, one.turn, speed)
	end
	local function parts(map: any, been: { [string]: boolean }, x: number, z: number)
		if Common.inside(map, x, z, 0) then
			been[tostring(Common.cell(map, x, z))] = true
		end
	end
	local function count(set: any): number
		local n = 0
		for _ in set do
			n += 1
		end
		return n
	end
	local worst = RunConfig.MostHurt or 1.5
	for name, hurts in Kind.Hurts do
		test(`{name} leaves somebody with full health standing`, function()
			assert(math.min(90, hurts * worst) < 100 and hurts * worst < 100, `{hurts} times {worst}`)
			return nil
		end)
	end
	test("everybody who is let go lands on ground that leads home", function()
		for _, id in { "Desert", "Beach", "City", "Volcano", "Backrooms", "Supermarket" } do
			local map, random = field(id, 1), Random.new(4)
			for _ = 1, 30 do
				local from = Common.landing(map, random, { x = 0, z = map.far / 2 }, 0, 150)
				assert(from, `{id}: no spot at all`)
				local to = Common.landing(map, random, from, 50, 120) or Common.anywhere(map, from, 30)
				assert(to and Common.stand(map, to.x, to.z), `{id}: nowhere to land from {from.x}, {from.z}`)
			end
		end
		return nil
	end)

	if only == "Sandworm" then
		for _, id in { table.unpack(open), } do
			test(`{id}: it gets around, comes up where it may and always goes on`, function()
				local seen, bursts, longest = 0, 0, 0
				for seed = 1, 2 do
					local map = field(id, seed)
					local mind, been, quiet = Kind.new(map, seed, 14), {}, person(1, 0, map.far * 0.5)
					local world = { depth = 2, people = { quiet }, now = 0 }
					local stats = play(map, mind, world, 300, function()
						parts(map, been, mind.x, mind.z)
						assert(mind.mode == "Deep" or Common.clear(mind.x, mind.z, 0), "the hill is beside the capsule")
					end, function(one)
						assert(Kind.soft(map, one.x, one.z, one.radius - 0.01), `{one.kind} in rock or off the map`)
					end)
					assert((stats.hits or 0) == 0, "it found somebody who stood still")
					seen += count(been) / 2
					bursts += stats.Erupt or 0
					longest = math.max(longest, stats.longest)
				end
				assert(seen >= 4.5, `only {seen} of 9 parts`)
				assert(bursts >= 2, `it came up {bursts} times in ten minutes`)
				assert(longest <= 45, `{longest} s in one mood`)
				return `{seen} of 9 parts, {bursts} bursts, longest mood {math.round(longest)} s`
			end)
		end
		for _, id in { "Desert", "City", "Backrooms", "Supermarket" } do
			test(`{id}: running gets you swallowed, standing still when it comes does not`, function()
				local hits = { run = 0, careful = 0 }
				for how in hits do
					for seed = 1, 8 do
						local map, random = field(id, seed % 3 + 1), Random.new(seed)
						local mind, one = Kind.new(map, seed, 5), start(map, random, 1)
						local world: any = { depth = 1, people = { one }, now = 0 }
						play(map, mind, world, 200, function(now)
							local strike = covers(world, one)
							if how == "run" then
								wander(one, map, random, now, 21)
							elseif strike then
								go(one, map, out(one, strike), 16)
							elseif mind.mode == "Hunt" and Common.far(mind, one) < 70 then
								go(one, map, nil, 0)
							else
								wander(one, map, random, now, 16)
							end
						end)
						hits[how] += one.hits / 8
					end
				end
				assert(hits.careful <= 0.5, `{hits.careful} hits in 200 s for somebody who knows the trick`)
				assert(hits.run >= 0.4, `{hits.run} hits in 200 s for somebody who runs`)
				return `{hits.run} hits in 200 s running, {hits.careful} with the trick`
			end)
		end
		test("a noise somewhere else gets it there, and it counts as fooled", function()
			local map = field("Desert", 1)
			local mind = Kind.new(map, 3, 1)
			local world: any = { depth = 1, people = { person(1, 0, 40) }, noises = {}, now = 0 }
			play(map, mind, world, 120, function(now)
				if mind.mode == "Roam" and #world.noises == 0 then
					local spot = Common.somewhere(map, {}, now, mind.random, mind, 60, 20)
					table.insert(world.noises, { x = mind.x + (spot.x - mind.x) * 0.4, z = mind.z + (spot.z - mind.z) * 0.4, loud = 60, at = now })
				elseif mind.mode == "Deep" then
					table.clear(world.noises)
				end
			end)
			assert(mind.fooled >= 2, `fooled {mind.fooled} times`)
			return nil
		end)
		test("it eats a house only when nobody is near, and never the last one", function()
			local eaten = 0
			for seed = 1, 6 do
				local map = field("Desert", seed)
				local gone, mind = {}, Kind.new(map, seed, 2)
				local one = person(1, map.plan.homes[1].x, map.plan.homes[1].z)
				local world = { depth = 1, people = { one }, now = 0, stands = function(i: number): boolean
					return not gone[i]
				end }
				play(map, mind, world, 400, function() end, function(strike)
					if strike.house then
						assert(mind.meal and Common.far(one, strike) > 25, "with somebody in it")
						gone[mind.meal.house] = true
						eaten += 1
					end
				end)
				assert(count(gone) < #map.plan.homes, "all houses are gone")
			end
			assert(eaten >= 2, `{eaten} houses in 40 minutes`)
			return `{eaten} houses in 40 minutes`
		end)
		test("a stamp makes it lose the trail", function()
			local map = field("Desert", 1)
			local mind, one = Kind.new(map, 1, 1), person(1, 20, 100)
			local random, felt = Random.new(1), false
			play(map, mind, { depth = 1, people = { one }, now = 0 }, 60, function(now)
				wander(one, map, random, now, 21)
				if mind.mode == "Hunt" and not felt then
					felt = Kind.flinch(mind, now, mind.x, mind.z, 10, 2)
					assert(felt and mind.mode == "Roam" and not mind.trail and not Kind.flinch(mind, now, mind.x, mind.z, 10, 2), "it did not mind")
				end
			end)
			assert(felt, "it never hunted")
			return nil
		end)
	elseif only == "Cyclops" then
		local function blockedOf(map: any): any
			return function(x: number, z: number, radius: number): (boolean, boolean)
				return Giant.crowded(map.plan, {}, function()
					return false
				end, x, z, radius)
			end
		end
		local step = Kind.step
		local blocked: any
		Kind.step = function(mind: any, world: any)
			step(mind, world, blocked)
			table.clear(mind.takes)
		end
		for _, id in open do
			test(`{id}: it gets around and throws nothing at whom it cannot see`, function()
				local seen, longest = 0, 0
				for seed = 1, 2 do
					local map = field(id, seed)
					blocked = blockedOf(map)
					local mind, been = Kind.new(map, seed, 14, 54), {}
					local hidden = person(1, 0, map.far * 0.5)
					hidden.covered = true
					local stats = play(map, mind, { depth = 2, people = { hidden }, now = 0 }, 300, function()
						parts(map, been, mind.x, mind.z)
					end)
					assert(not stats.Boulder, "it throws at somebody it cannot see")
					assert(not stats.hits, "it steps on somebody")
					seen += count(been) / 2
					longest = math.max(longest, stats.longest)
				end
				assert(seen >= 4, `only {seen} of 9 parts`)
				return `{seen} of 9 parts`
			end)
		end
		for _, id in { "Desert", "City", "Backrooms", "Supermarket" } do
			test(`{id}: walking on gets you hit now and then, a torch in its eye and quiet feet do not`, function()
				local hits, dazzled, thrown = { careless = 0, careful = 0 }, 0, 0
				for how in hits do
					for seed = 1, 6 do
						local map, random = field(id, seed % 3 + 1), Random.new(seed)
						blocked = blockedOf(map)
						local mind, one = Kind.new(map, seed, 5, 54), start(map, random, 1)
						local world: any = { depth = 1, people = { one }, now = 0 }
						local stats = play(map, mind, world, 240, function(now)
							local strike = covers(world, one)
							one.lamp, one.face = false, nil
							if how == "careless" then
								wander(one, map, random, now, 16)
							elseif strike then
								go(one, map, out(one, strike), 16)
							elseif mind.mode == "Blind" then
								wander(one, map, random, now, 8)
							elseif Kind.sees(mind, world, one) and Common.far(mind, one) < Kind.Shine then
								local eye = Kind.eye(mind)
								go(one, map, nil, 0)
								one.lamp, one.face = true, math.atan2(eye.x - one.x, eye.z - one.z)
							else
								wander(one, map, random, now, 16)
							end
						end)
						assert(stats.longest <= 24, `{stats.longest} s in one mood`)
						hits[how] += one.hits / 6
						thrown += if how == "careless" then (stats.Boulder or 0) / 6 else 0
						dazzled += if how == "careful" then mind.dazzled / 6 else 0
					end
				end
				assert(thrown >= 1.5, `{thrown} throws in 240 s`)
				assert(hits.careful <= 0.5, `{hits.careful} hits with the trick`)
				assert(dazzled >= 0.5, `dazzled {dazzled} times`)
				return `{math.round(thrown * 10) / 10} throws and {math.round(hits.careless * 10) / 10} hits in 240 s walking on, {math.round(hits.careful * 10) / 10} hits with the trick, dazzled {math.round(dazzled * 10) / 10} times`
			end)
		end
		test("blind it throws at the noise, not at the quiet one beside it", function()
			local map = field("Desert", 1)
			blocked = blockedOf(map)
			local mind = Kind.new(map, 1, 1, 54)
			local quiet, at, thrown = person(1, 0, 0), { x = 0, z = 0 }, false
			local world: any = { depth = 1, people = { quiet }, noises = {}, now = 0 }
			play(map, mind, world, 90, function(now)
				if math.abs(now - 40) < 0.01 then
					quiet.x, quiet.z = mind.x + math.sin(mind.gaze) * 30, mind.z + math.cos(mind.gaze) * 30
					assert(Kind.flash(mind, now, quiet.x, quiet.z), "the flash did nothing")
					assert(not Kind.flash(mind, now, quiet.x, quiet.z), "twice at once")
				elseif mind.mode == "Blind" then
					local x, z = math.clamp(mind.x + 50, map.left + 10, map.right - 60), math.max(70, mind.z)
					world.noises = { { x = x, z = z, loud = 60, at = now } }
					at = { x = x, z = z }
				end
			end, function(one, now)
				if one.kind == "Boulder" and now > 40 and now < 49 then
					assert(Common.far(one, at) < 1, "it aims at somebody it cannot see or hear")
					thrown = true
				end
			end)
			assert(thrown, `it threw nothing at {at.x}, {at.z}, dazzled {mind.dazzled}`)
			assert(mind.mode ~= "Blind", "blind for ever")
			return nil
		end)
		test("a stamp on its foot makes it drop what it holds", function()
			local map = field("Desert", 1)
			blocked = blockedOf(map)
			local mind, one = Kind.new(map, 2, 1, 54), person(1, 0, 0)
			local done = false
			play(map, mind, { depth = 1, people = { one }, now = 0 }, 120, function(now)
				if mind.mode == "Walk" then
					one.x, one.z, one.vx = mind.x + math.sin(mind.gaze) * 50, math.max(10, mind.z + math.cos(mind.gaze) * 50), 10
				elseif mind.mode == "Pick" and not done then
					done = Kind.flinch(mind, now, mind.x, mind.z, 12, 2)
					assert(done and not mind.holds and mind.mode == "Walk", "it held on")
				end
			end)
			assert(done, "it never picked anything up")
			return nil
		end)
	elseif only == "HauntedHouse" then
		for _, id in open do
			test(`{id}: there is room for it, it wanders and sits down every time`, function()
				local seen, spots, longest, least = 0, 0, 0, math.huge
				for seed = 1, 2 do
					local map = field(id, seed)
					local mind, been, quiet = Kind.new(map, seed, 14), {}, person(1, 0, 24)
					assert(#mind.spots >= 6, `{#mind.spots} spots`)
					least = math.min(least, #mind.spots)
					local sits = 0
					local stats = play(map, mind, { depth = 2, people = { quiet }, now = 0 }, 400, function()
						parts(map, been, mind.x, mind.z)
						assert(mind.beats <= 70, "it walks and walks")
						assert(mind.x ^ 2 + mind.z ^ 2 >= (Kind.Far - 1) ^ 2, "it stands beside the capsule")
					end, function(one)
						if one.kind == "Sit" then
							sits += 1
						end
					end)
					assert(sits >= 3, `it sat down {sits} times`)
					spots += sits
					seen += count(been) / 2
					longest = math.max(longest, stats.longest)
				end
				assert(seen >= 3.5, `only {seen} of 9 parts`)
				assert(longest <= 70, `{longest} s in one mood`)
				return `{least} spots or more, {seen} of 9 parts, sits down every {math.round(800 / spots)} s, longest mood {math.round(longest)} s`
			end)
		end
		for _, id in { "Desert", "City", "Forest", "Backrooms", "Supermarket" } do
			test(`{id}: whoever stays is carried off and put down on the way home, whoever leaves or knocks is not`, function()
				local rides, longest = 0, 0
				for seed = 1, 6 do
					local map = field(id, seed % 3 + 1)
					for _, how in { "stay", "leave", "knock" } do
						local mind, one = Kind.new(map, seed, 3), person(1, 0, 24)
						local took, back, world = nil :: number?, 0, { depth = 1, people = { one }, now = 0 }
						play(map, mind, world, 90, function(now)
							if one.safe then
								assert(now - (took :: number) < 16, "nobody lets them out")
								one.x, one.z = mind.x, mind.z -- it has them with it
							elseif mind.mode == "Still" then
								one.x, one.z = if mind.side then mind.side.x + mind.side.outX * 4 else mind.x, if mind.side then mind.side.z + mind.side.outZ * 4 else mind.z
								assert(Kind.within(mind, one.x, one.z), "the middle is not inside")
								if how == "knock" and now - mind.since > 3 then
									Kind.knock(mind, now)
								end
							elseif mind.mode == "Stir" and how == "leave" then
								one.x, one.z = 0, 24
							elseif mind.mode == "Sleep" then
								assert(how == "knock", "it sleeps by itself")
							end
							for _, rider in mind.boards do
								assert(how == "stay" and rider == 1 and not one.safe, `{how}: taken`)
								one.safe, took = true, now
							end
							table.clear(mind.boards)
							for _, to in mind.tosses do
								assert(to.id == 1 and one.safe and Common.stand(map, to.x, to.z), `put down at {to.x}, {to.z}`)
								one.safe, one.x, one.z = false, to.x, to.z
								rides, back = rides + 1, now
								longest = math.max(longest, now - (took :: number))
							end
							table.clear(mind.tosses)
							if how == "stay" and back > 0 and not one.safe then
								one.x, one.z = 0, 24
							end
						end)
						assert(one.hits == 0 or how ~= "knock", "hurt by a house that sleeps")
						assert(how ~= "knock" or mind.slept >= 1, "knocking does nothing")
						assert(how ~= "stay" or back > 0, "it never took anybody")
						assert(next(mind.riders) == nil or one.safe, "riders it knows nothing of")
					end
				end
				return `{rides} rides, the longest {math.round(longest * 10) / 10} s`
			end)
		end
		test("knocking from inside makes it set everybody down, and nobody is taken just before the doors shut", function()
			local map = field("Desert", 1)
			local mind, one = Kind.new(map, 1, 1), person(1, 0, 24)
			local world: any = { depth = 1, people = { one }, now = 0 }
			local knocked, out_ = false, 0
			play(map, mind, world, 60, function(now)
				if mind.mode == "Still" and not one.safe and out_ == 0 then
					one.x, one.z = mind.x, mind.z
				end
				if #mind.boards > 0 then
					one.safe = true
					table.clear(mind.boards)
				end
				if mind.mode == "Walk" and mind.beats == 2 and not knocked then
					knocked = true
					assert(Kind.knock(mind, now) == 2 and Kind.knock(mind, now) == 1 and Kind.knock(mind, now) == 0, "it does not count")
				end
				if #mind.tosses > 0 then
					one.safe, out_ = false, now
					one.x, one.z = 0, 24
					table.clear(mind.tosses)
				end
			end)
			assert(out_ > 0 and mind.slept == 1, "it did not fall asleep")
			local late, two = Kind.new(map, 2, 1), person(2, 0, 24)
			play(map, late, { depth = 1, people = { two }, now = 0, left = 12 }, 60, function()
				if late.mode == "Still" then
					two.x, two.z = late.x, late.z
				end
				assert(#late.boards == 0, "taken along at the last moment")
			end)
			return nil
		end)
		test("a stamp makes it drop its guests", function()
			local map = field("Desert", 1)
			local mind, one = Kind.new(map, 1, 1), person(1, 0, 24)
			local done = false
			play(map, mind, { depth = 1, people = { one }, now = 0 }, 60, function(now)
				if mind.mode == "Still" and not done then
					one.x, one.z = mind.x, mind.z
				elseif #mind.boards > 0 then
					one.safe = true
					table.clear(mind.boards)
				elseif mind.mode == "Walk" and mind.beats == 2 and not done then
					done = Kind.flinch(mind, now, mind.x, mind.z, 10, 2)
					assert(done and #mind.tosses == 1 and not next(mind.riders), "it held on to them")
				end
			end)
			assert(done, "it never walked")
			return nil
		end)
	end
	if paths.more then -- whoever came after these three has a file of its own
		paths.more({
			test = test, play = play, field = field, person = person, go = go, start = start, covers = covers, out = out, wander = wander, towards = towards, parts = parts, count = count,
			open = open, Kind = Kind, Common = Common, Huge = Huge, Grid = Grid, DT = DT, log = log, load = load, paths = paths,
		})
	end
	test("its words are its own, and before it is ready they mean what they meant", function()
		local Blanks, Unfinished, Fit = load(`{paths.run}/Blanks.luau`), load(`{paths.run}/Unfinished.luau`), load(`{paths.run}/Fit.luau`)
		local words = { Sandworm = { "sandworm", "worm", "Earthworm" }, Cyclops = { "cyclops", "cyclop" }, HauntedHouse = { "hauntedhouse", "house", "babayaga" }, Colossus = { "colossus", "golem", "stonegiant" }, Flytrap = { "flytrap", "plant", "piranhaplant" }, Hydra = { "hydra", "ghidorah" }, Jellyfish = { "jellyfish", "blimp" }, Centipede = { "centipede", "caterpillar", "millipede" }, SkyWhale = { "whale", "skywhale", "wale" }, WalkingVolcano = { "volcano", "lavamonster", "vulcano" } }
		for _, word in words[only] do
			local id = Blanks.match("Monster", word)
			assert(id == only, `{word} is {id}`)
		end
		for place in Fit.Rows.Places do
			assert(Fit.monster(place, only).form == "Outside", `{place}: it does not fit`)
		end
		assert(table.find(Unfinished.Monster, only), "it is not held back any more: take this line out, and look at the whole list in ADDING_CONTENT")
		local before = Blanks.Things
		Blanks.Things = table.clone(before)
		Blanks.hold({ Monster = Unfinished.Monster })
		local id = Blanks.match("Monster", words[only][1])
		Blanks.Things = before
		assert(id == ({ Sandworm = "Shark", Cyclops = "Kaiju", HauntedHouse = "Ghost", Colossus = "Kaiju", Flytrap = "Statue", Hydra = "Kaiju", Jellyfish = "Octopus", Centipede = "Spider", SkyWhale = "Kaiju", WalkingVolcano = "Kaiju" } :: any)[only], `held back it is {id}`)
		return nil
	end)
	test("a new one knows nothing of the last, and without anybody there it does no harm", function()
		local map = field("Forest", 1)
		for seed = 1, 3 do
			local more = if only == "Cyclops" then 54 else nil
			local a, b = Kind.new(map, seed, 5, more), Kind.new(map, seed, 5, more)
			for tick = 1, 600 do
				Kind.step(a, { now = tick * DT, depth = 1, people = {} })
				Kind.step(b, { now = tick * DT, depth = 1, people = {} })
				assert(a.x == b.x and a.z == b.z and a.mode == b.mode and #a.strikes == #b.strikes, "not the same twice")
				table.clear(a.strikes)
				table.clear(b.strikes)
			end
		end
		return nil
	end)
	table.insert(log, `{passed} passed, {failed} failed`)
	return table.concat(log, "\n")
end
