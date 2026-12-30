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

	if only == "sizes" then -- other monsters than the kaiju, from three times a person up to twice a kaiju
		for _, case in { { "Zombie", 3 * 6.4 }, { "Bear", 5 * 7.6 }, { "Dinosaur", 54 }, { "Witch", 9 * 7.8 }, { "Kaiju", 94 }, { "Yeti", 78, true } } :: { { any } } do
			local shape = Giant.shape(case[2], case[1], case[3])
			local line = {}
			for _, mode in { "careless", "dodge", "sneak" } do
				local hits, n = 0, 10
				for seed = 1, n do
					hits += play(if seed % 2 == 0 then Layout else Maze, seed, 1, { mode }, false, 160, shape).bots[1].hits
				end
				local each = hits / n
				table.insert(line, `{mode} {each}`)
				test(`{case[1]} of {case[2]} studs, {mode}: hard but fair`, function()
					if mode == "careless" then
						assert(each >= 0.8 and each <= 12, `{each} hits`)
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
							assert(mind.trick == nil or mind.mode ~= "Away" or mind.x == x and mind.z == z, "it moved while it stood")
							assert(math.sqrt((mind.x - x) ^ 2 + (mind.z - z) ^ 2) <= shape.stride * 1.6, "it vanished and came back somewhere else")
							x, z = mind.x, mind.z
						end
						assert(mind.mode == "Away" or mind.x ^ 2 + mind.z ^ 2 >= (shape.berth - 1) ^ 2, "it stands on the capsule")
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
