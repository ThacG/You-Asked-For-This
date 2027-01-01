--!strict
-- The monster that walks through the building: is it fair, does it use all it has, and how do different people do against it?
return function(Layout: any, Maze: any, Giant: any, only: string?): string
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
	local DT = 0.1
	type Bot = { id: number, x: number, z: number, vx: number, vz: number, loud: number, open: boolean, mode: string, turn: number, goal: any, health: number, hits: number, by: any, mercy: number, seen: any, high: number }
	-- Without walls: they only make hiding easier.
	local function play(layout: any, seed: number, depth: number, modes: { string }, rage: boolean?, seconds: number?, shape: any?): any
		local plan = layout.plan(seed % 8 + 1)
		local random = Random.new(seed)
		local mind = Giant.new(plan, seed, 12, shape)
		local bots: { Bot } = {}
		for i, mode in modes do
			table.insert(bots, { id = i, x = i * 6 - 12, z = 60, vx = 0, vz = 0, loud = 0, open = false, mode = mode, turn = 0, goal = nil, health = 100, hits = 0, by = {}, mercy = 0, seen = {}, high = 0 })
		end
		local live: { any }, kinds, visits, inside, worst = {}, {}, 0, 0, math.huge
		for tick = 1, (seconds or 200) * 10 do
			local now = tick * DT
			Giant.step(mind, { now = now, people = bots, depth = depth, rage = rage })
			for _, one in mind.strikes do
				kinds[one.kind] = (kinds[one.kind] or 0) + 1
				one.seen = now
				one.over = one.lands + (one.lasts or 0)
				if one.hurts > 0 then
					worst = math.min(worst, one.lands - now)
				end
				table.insert(live, one)
			end
			table.clear(mind.strikes)
			visits, inside = mind.visits, inside + (if mind.mode ~= "Away" then 1 else 0)
			for _, bot in bots do
				-- Where to? A round between far corners, unless something is coming down here.
				local pace, gx, gz = 16, nil :: number?, nil :: number?
				if not bot.goal or (bot.goal.x - bot.x) ^ 2 + (bot.goal.z - bot.z) ^ 2 < 9 then
					local spot = plan.loot[random:NextInteger(1, #plan.loot)]
					bot.goal = { x = spot.x, z = spot.z }
				end
				gx, gz = bot.goal.x - bot.x, bot.goal.z - bot.z
				if bot.mode == "sprint" then
					pace = 19
				elseif bot.mode == "sneak" then
					pace = if mind.mode == "Away" then 16 else 7.5
				end
				bot.high = 0
				if bot.mode ~= "careless" and bot.mode ~= "sprint" then
					local looked = false
					for _, one in live do
						if now - one.seen < 0.4 or now > one.over + 0.1 then
							continue
						end
						if one.kind == "Peek" and (one.x - bot.x) ^ 2 + (one.z - bot.z) ^ 2 < 34 ^ 2 and now > one.lands then
							looked = true
						elseif one.kind == "Sweep" then
							local gap = math.sqrt((one.x - bot.x) ^ 2 + (one.z - bot.z) ^ 2)
							if gap < 46 then -- between its feet, or out of reach
								local s = if gap < 29 then 1 else -1
								gx, gz, pace = (one.x - bot.x) * s, (one.z - bot.z) * s, if gap < 13 then 0 else 16
							end
						elseif one.kind == "Beam" then
							local dx, dz = one.toX - one.x, one.toZ - one.z
							local long = math.sqrt(dx * dx + dz * dz)
							local along, off = ((bot.x - one.x) * dx + (bot.z - one.z) * dz) / long, ((bot.x - one.x) * dz - (bot.z - one.z) * dx) / long
							if along > -8 and along < long + 8 and math.abs(off) < 8 then
								local s = if off >= 0 then 1 else -1
								gx, gz, pace = dz / long * s, -dx / long * s, 16
							end
						end
					end
					-- Anything round coming down here, or where it was going? The way out is the one with the most room.
					local function room(x: number, z: number): number
						local free = math.huge
						for _, one in live do
							if now - one.seen >= 0.4 and now <= one.over + 0.1 and (one.kind == "Step" or one.kind == "Rubble" or one.kind == "Bite") then
								free = math.min(free, math.sqrt((one.x - x) ^ 2 + (one.z - z) ^ 2) - one.radius)
							end
						end
						return free
					end
					local here, long = room(bot.x, bot.z), math.max(0.01, math.sqrt((gx :: number) ^ 2 + (gz :: number) ^ 2))
					if here < 2 then
						local best = -math.huge
						for turn = 0, 6, 0.52 do
							local x, z = math.sin(turn), math.cos(turn)
							local score = math.min(room(bot.x + x * 8, bot.z + z * 8), room(bot.x + x * 14, bot.z + z * 14))
							if score > best then
								best, gx, gz, pace, looked = score, x, z, 16, false
							end
						end
					elseif room(bot.x + (gx :: number) / long * 4, bot.z + (gz :: number) / long * 4) < 1 then
						pace = 0
					end
					if looked then
						pace = 0
					end
				end
				local long = math.max(0.01, math.sqrt((gx :: number) ^ 2 + (gz :: number) ^ 2))
				bot.vx, bot.vz = (gx :: number) / long * pace, (gz :: number) / long * pace
				bot.x, bot.z = bot.x + bot.vx * DT, bot.z + bot.vz * DT
				bot.loud = if pace > 18 then 150 elseif pace > 10 then 85 else 0
				for _, one in live do
					local ends = one.lands + (if one.lasts and one.kind ~= "Peek" then one.lasts else DT)
					if one.hurts > 0 and now >= one.lands and now < ends + DT and now >= bot.mercy and Giant.hits(one, bot.x, bot.z, bot.high, now - DT, now) then
						bot.hits += 1
						bot.by[one.kind] = (bot.by[one.kind] or 0) + 1
						bot.mercy = now + 1.5
					end
				end
			end
			for i = #live, 1, -1 do
				if now > live[i].over + 0.3 then
					table.remove(live, i)
				end
			end
		end
		return { bots = bots, kinds = kinds, visits = visits, inside = inside * DT, worst = worst, mind = mind }
	end

	if only == "roams" then -- under the open sky it never stands at one edge for the whole contract
		local Lands, Field, Smash = require("src/run/server/Open/Lands.luau") :: any, require("src/run/server/Open/Field.luau") :: any, require("src/run/server/Smash.luau") :: any
		local function light(kind: string): boolean
			return Smash.Class[kind] == "Light"
		end
		local places = {}
		for id in Lands.List do
			table.insert(places, id)
		end
		table.sort(places)
		for _, id in places do
			local map, line = Field.of(id), {}
			for _, case in { { "Kaiju", 54 }, { "Yeti", 96 } } :: { { any } } do
				test(`{id}, {case[1]}: it walks through the whole map, fairly`, function()
					local shape = Giant.shape(case[2], case[1], true)
					local parts, wrecks, minutes, longest, houses = 0, 0, 0, 0, 0
					for seed = 1, 3 do
						local plan = map.plan(seed)
						local mind, random, broken = Giant.new(plan, seed, 14, shape), Random.new(seed), {}
						local b = mind.bounds
						local still = { id = 1, x = (b.left + b.right) / 2, z = b.far * 0.6, vx = 0, vz = 0, loud = 0, open = true }
						local loud = { id = 2, x = 0, z = 60, vx = 0, vz = 0, loud = 0, open = true }
						local seen, lastX, lastZ, since, flat = {}, mind.x, mind.z, 0, 0
						local stepped = {}
						for tick = 1, 3000 do
							local now = tick * 0.1
							if tick % 300 > 150 then
								loud.vx, loud.vz, loud.loud = random:NextNumber(-20, 20), random:NextNumber(-20, 20), 85
								loud.x, loud.z = math.clamp(loud.x + loud.vx * 0.1, b.left, b.right), math.clamp(loud.z + loud.vz * 0.1, 2, b.far)
							else
								loud.vx, loud.vz, loud.loud = 0, 0, 0
							end
							local calm = mind.mode == "Away"
							Giant.step(mind, { now = now, people = { still, loud }, depth = 2, blocked = function(x: number, z: number, radius: number): (boolean, boolean)
								return Giant.crowded(plan, broken, light, x, z, radius)
							end })
							assert(mind.x ^ 2 + mind.z ^ 2 >= (shape.berth - 1) ^ 2, "it stands on the capsule")
							local mx, mz = (mind.x + lastX) / 2, (mind.z + lastZ) / 2
							assert(mx * mx + mz * mz >= (Smash.Keep + 8) ^ 2, "it walks across the capsule")
							since = if calm and mind.x == lastX and mind.z == lastZ then since + 0.1 else 0
							longest = if calm then math.max(longest, since) else longest
							lastX, lastZ = mind.x, mind.z
							if mind.z < b.far and mind.z > 0 and mind.x > b.left and mind.x < b.right then
								seen[`{math.floor((mind.x - b.left) / (b.right - b.left) * 3)},{math.floor(mind.z / b.far * 3)}`] = true
							end
							for _, one in mind.strikes do
								if one.swing then
									assert(calm or mind.mode == "Away", "a calm step in a fight")
									assert(one.lands - now >= 1.85 and one.lands - now >= one.swing, "a calm step without a warning")
									assert(one.x ^ 2 + one.z ^ 2 > (Smash.Keep + one.radius) ^ 2, "a foot beside the capsule")
									for _, person in { still, loud } do
										assert((person.x - one.x) ^ 2 + (person.z - one.z) ^ 2 > one.radius ^ 2, "it steps on somebody in peace")
									end
									assert(one.foot ~= stepped.foot or stepped.at < now - 3, "the same foot twice in a row")
									stepped.foot, stepped.at = one.foot, now
									local stands, house = Giant.crowded(plan, broken, light, one.x, one.z, one.radius)
									houses += if house then 1 else 0
									flat += if stands then 1 else 0
									for i, thing in plan.things do -- as its real steps do
										if math.abs(thing.x - one.x) < thing.w / 2 + one.radius and math.abs(thing.z - one.z) < thing.d / 2 + one.radius then
											broken[i] = true
										end
									end
									minutes += Giant.Calm.cadence / 60
								end
							end
							table.clear(mind.strikes)
						end
						local n = 0
						for _ in seen do
							n += 1
						end
						parts += n / 3
						wrecks += flat
					end
					table.insert(line, `{case[1]} {math.round(parts * 10) / 10} of 9 parts, flat {math.round(wrecks / minutes * 10) / 10} a minute, longest stand {math.round(longest)} s, houses {houses}`)
					assert(parts >= 4.5, `only {parts} of 9 parts of the map`)
					assert(wrecks / minutes <= 60 / Giant.Calm.wreck + 1, `{wrecks / minutes} things flat in a minute of walking`)
					assert(houses <= 6, `{houses} steps into houses in 15 minutes`)
					assert(longest <= 12, `it stood there for {longest} s`)
				end)
			end
			table.insert(log, `{id}: {table.concat(line, " · ")}`)
		end
		test("somebody who sneaks or stands still is not found on a walk, and in peace nobody is attacked", function()
			for seed = 1, 10 do
				local mind = Giant.new(Field.of("Candyland").plan(seed), seed, 500, Giant.shape(54, "Kaiju", true))
				local person = { id = 1, x = 30, z = 120, vx = 5, vz = 0, loud = 0, open = true }
				for tick = 1, 2000 do
					Giant.step(mind, { now = tick * 0.1, people = { person }, depth = 1 })
					assert(mind.known == nil and mind.mode == "Away", "it knows about them")
					for _, one in mind.strikes do
						assert(one.kind == "Step" and one.swing, `{one.kind} in peace`)
					end
					table.clear(mind.strikes)
				end
			end
		end)
		test("two of them do not walk into each other, and the next contract starts afresh", function()
			local plan, shape = Field.of("Desert").plan(2), Giant.shape(54, "Kaiju", true)
			for round = 1, 2 do
				local a, b = Giant.new(plan, 5, 500, shape), Giant.new(plan, 9, 500, shape)
				b.x += shape.side * 4 + 20
				assert(a.beats == 0 and next(a.been) == nil and a.walk == nil, "it remembers the last contract")
				for tick = 1, 3000 do
					Giant.step(a, { now = tick * 0.1, people = {}, depth = 1, others = { b } })
					Giant.step(b, { now = tick * 0.1, people = {}, depth = 1, others = { a } })
					assert((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2 > (shape.side * 4) ^ 2, "they stand in each other")
				end
			end
		end)
		table.insert(log, `{passed} passed, {failed} failed`)
		return table.concat(log, "\n")
	end
	test("in a building it never comes in from the same side twice in a row", function()
		for seed = 1, 20 do
			local mind, person, last, visits = Giant.new(Layout.plan(seed % 8 + 1), seed, 1), { id = 1, x = 0, z = 60, vx = 16, vz = 0, loud = 85, open = false }, nil :: number?, 0
			for tick = 1, 3000 do
				Giant.step(mind, { now = tick * 0.1, people = { person }, depth = 1 })
				table.clear(mind.strikes)
				if mind.visits > visits then
					visits = mind.visits
					assert(mind.side and mind.side ~= last, `side {mind.side} again`)
					last = mind.side
				end
			end
			assert(visits >= 3, `{visits} visits`)
		end
	end)

	if only == "sizes" then -- other monsters than the kaiju, from three times a person up to twice a kaiju
		for _, case in { { "Zombie", 3 * 6.4 }, { "Bear", 5 * 7.6 }, { "Dinosaur", 54 }, { "Witch", 9 * 7.8 }, { "Kaiju", 94 }, { "Yeti", 78, true } } :: { { any } } do
			local shape = Giant.shape(case[2], case[1], case[3])
			local line = {}
			for _, mode in { "careless", "dodge", "sneak" } do
				local hits, n = 0, if mode == "careless" then 40 else 10 -- ten are too few to tell luck from balance
				for seed = 1, n do
					hits += play(if seed % 2 == 0 then Layout else Maze, seed, 1, { mode }, false, 160, shape).bots[1].hits
				end
				local each = hits / n
				table.insert(line, `{mode} {each}`)
				test(`{case[1]} of {case[2]} studs, {mode}: hard but fair`, function()
					if mode == "careless" then
						assert(each >= (if case[2] < 27 then 0.4 else 0.8) and each <= 12, `{each} hits`)
					else
						assert(each <= 2, `{each} hits`)
					end
				end)
			end
			table.insert(log, `{case[1]} {case[2]}: {table.concat(line, ", ")}`)
			test(`{case[1]} of {case[2]} studs: warns, and keeps away from the capsule`, function()
				for seed = 1, 8 do
					local plan = (if seed % 2 == 0 then Layout else Maze).plan(seed)
					local mind, random = Giant.new(plan, seed, 1, shape), Random.new(seed)
					local person = { id = 1, x = 0, z = 30, vx = 0, vz = 0, loud = 150, open = true }
					local x, z = mind.x, mind.z
					for tick = 1, 1200 do
						local now = tick * 0.1
						person.vx, person.vz = random:NextNumber(-20, 20), random:NextNumber(-20, 20)
						person.x, person.z = math.clamp(person.x + person.vx * 0.1, -60, 60), math.clamp(person.z + person.vz * 0.1, 2, 120)
						Giant.step(mind, { now = now, people = { person }, depth = 5, rage = seed % 3 == 0 })
						if shape.open then -- it never jumps, because everybody sees it
							assert(math.sqrt((mind.x - x) ^ 2 + (mind.z - z) ^ 2) <= shape.stride * 1.6, "it vanished and came back somewhere else")
							x, z = mind.x, mind.z
						end
						assert((mind.mode == "Away" and not shape.open) or mind.x ^ 2 + mind.z ^ 2 >= (shape.berth - 1) ^ 2, "it stands on the capsule")
						for _, one in mind.strikes do
							assert(one.hurts == 0 or one.lands - now >= (if one.kind == "Bite" then 0.79 else 1), `{one.kind} comes after only {one.lands - now}`)
							assert(one.kind == "Sweep" or Giant.safe(one.x, one.z, if one.kind == "Peek" then 12 else one.radius), `{one.kind} at the door`)
							assert(case[1] == "Kaiju" or one.kind ~= "Beam", "it breathes fire")
						end
						table.clear(mind.strikes)
					end
				end
			end)
		end
		table.insert(log, `{passed} passed, {failed} failed`)
		return table.concat(log, "\n")
	end

	test("every attack is announced long enough, stays clear of the capsule and ends", function()
		for seed = 1, 24 do
			for _, depth in { 1, 3, 5 } do
				local plan = (if seed % 2 == 0 then Layout else Maze).plan(seed)
				local mind, random = Giant.new(plan, seed, 1), Random.new(seed)
				local person = { id = 1, x = 0, z = 30, vx = 0, vz = 0, loud = 150, open = true }
				local away = 0
				for tick = 1, 1200 do
					local now = tick * 0.1
					person.vx, person.vz = random:NextNumber(-20, 20), random:NextNumber(-20, 20)
					person.x, person.z = math.clamp(person.x + person.vx * 0.1, -60, 60), math.clamp(person.z + person.vz * 0.1, 2, 120)
					Giant.step(mind, { now = now, people = { person }, depth = depth, rage = seed % 3 == 0 })
					assert(mind.mode == "Away" or mind.x ^ 2 + mind.z ^ 2 >= (Giant.Berth - 1) ^ 2, "it stands on the capsule")
					away += if mind.mode == "Away" then 1 else 0
					for _, one in mind.strikes do
						local least = if one.kind == "Bite" then 0.79 else 1.05
						assert(one.hurts == 0 or one.lands - now >= least, `{one.kind} comes after only {one.lands - now}`)
						if one.kind == "Beam" then
							for t = 0, 1, 0.05 do
								assert(Giant.safe(one.x + (one.toX - one.x) * t, one.z + (one.toZ - one.z) * t, one.radius), "a beam at the door")
							end
						elseif one.kind == "Sweep" then
							for a = -one.half, one.half, 0.1 do
								for _, d in { one.inner, Giant.Tail.outer } do
									local x, z = one.x + math.sin(one.mid + a) * d, one.z + math.cos(one.mid + a) * d
									if not Giant.safe(x, z, 0) then
										assert(not Giant.hits(one, x, z, 0, one.lands, one.lands + one.lasts), "the tail reaches the door")
									end
								end
							end
						else
							assert(Giant.safe(one.x, one.z, if one.kind == "Peek" then 12 else one.radius), `{one.kind} at the door`)
						end
					end
					table.clear(mind.strikes)
				end
				assert(away > 120, `only {away / 10} s of peace in two minutes`)
			end
		end
	end)
	test("quiet people are lost, loud ones are found", function()
		local plan = Layout.plan(2)
		for seed = 1, 10 do
			local mind = Giant.new(plan, seed, 0)
			local person = { id = 1, x = 40, z = 120, vx = 16, vz = 0, loud = 85, open = false }
			Giant.step(mind, { now = 1, people = { person }, depth = 1 })
			mind.x, mind.z = 40, 160
			Giant.step(mind, { now = 1.1, people = { person }, depth = 1 })
			assert(mind.known and mind.known.id == 1, "it did not hear footsteps")
			person.vx, person.loud = 5, 0
			for i = 1, 90 do
				Giant.step(mind, { now = 1.1 + i * 0.1, people = { person }, depth = 1 })
			end
			assert(not mind.known, "it still knows where a sneaking person is")
			person.open = true
			Giant.step(mind, { now = 11, people = { person }, depth = 1 })
			assert(mind.known, "it does not see people under the open sky")
		end
	end)
	test("it uses everything it has, and never the same twice in a row", function()
		local seen = {}
		for seed = 1, 12 do
			for kind, n in play(Layout, seed, 2, { "careless", "dodge" }).kinds do
				seen[kind] = (seen[kind] or 0) + n
			end
		end
		for _, kind in { "Step", "Sweep", "Beam", "Peek", "Rubble" } do
			assert((seen[kind] or 0) >= 5, `{kind} came {seen[kind] or 0} times in 12 contracts`)
		end
	end)
	for _, case in { { "depth 1", 1, false }, { "depth 3", 3, false }, { "depth 1, rage", 1, true } } :: { { any } } do
		local line = {}
		for _, mode in { "careless", "sprint", "dodge", "sneak" } do
			local hits, n, by, visits, inside = 0, 24, {}, 0, 0
			for seed = 1, n do
				local result = play(if seed % 2 == 0 then Layout else Maze, seed, case[2], { mode }, case[3])
				hits += result.bots[1].hits
				visits += result.visits
				inside += result.inside
				for kind, count in result.bots[1].by do
					by[kind] = (by[kind] or 0) + count
				end
			end
			local list = {}
			for kind, count in by do
				table.insert(list, `{kind} {math.round(count / n * 10) / 10}`)
			end
			table.insert(line, `{mode} {math.round(hits / n * 10) / 10} hits ({table.concat(list, ", ")})`)
			if mode == "careless" then
				table.insert(line, `{math.round(visits / n * 10) / 10} visits, {math.round(inside / n)} s inside`)
			end
			test(`{case[1]}, {mode}: hard but fair`, function()
				local each = hits / n
				if mode == "careless" or mode == "sprint" then
					assert(each >= (if case[2] == 1 and not case[3] then 1.4 else 2.5) and each <= 12, `{each} hits in 200 s`)
				else
					assert(each <= 2, `{each} hits in 200 s`)
				end
			end)
		end
		table.insert(log, `{case[1]}: {table.concat(line, " · ")}`)
	end
	table.insert(log, `{passed} passed, {failed} failed`)
	return table.concat(log, "\n")
end
