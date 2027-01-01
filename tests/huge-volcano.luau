--!strict
-- The walking volcano: does it get everywhere, do its lakes cool down and leave every way free again, does it always sit down after it was
-- sick, and can one person on foot make it dizzy?
return function(T: any)
	local test, play, field, person, Kind, Common, Huge = T.test, T.play, T.field, T.person, T.Kind, T.Common, T.Huge
	for _, id in T.open do
		test(`{id}: it walks through the whole map, and its lakes cool down`, function()
			local seen, longest, lakes, sits, most, shut = 0, 0, 0, 0, 0, 0
			for seed = 1, 2 do
				local map, been, hot = field(id, seed), {}, {}
				local mind, quiet = Kind.new(map, seed, 6), person(1, 0, 24)
				local was = mind.mode
				local pools = {}
				local stats = play(map, mind, { depth = 2, people = { quiet }, now = 0 }, 300, function(now)
					T.parts(map, been, mind.x, mind.z)
					assert(mind.x ^ 2 + mind.z ^ 2 >= (Kind.Far - 1) ^ 2, "it stands beside the capsule")
					if mind.mode ~= was then
						assert(was ~= "Heave" or mind.mode == "Sit", "it does not sit down after it was sick")
						sits += if mind.mode == "Sit" then 1 else 0
						was = mind.mode
					end
					local count, here = 0, {}
					for i = #pools, 1, -1 do
						local pool = pools[i]
						if now > pool.lands + pool.lasts then
							table.remove(pools, i)
						elseif now >= pool.lands then
							count += 1
							here[`{pool.x // 8},{pool.z // 8}`] = true
						end
					end
					for key in hot do
						hot[key] = if here[key] then hot[key] else nil
					end
					for key in here do
						hot[key] = hot[key] or now
						shut = math.max(shut, now - hot[key])
					end
					most = math.max(most, count)
				end, function(one)
					if one.kind == "Lava" then
						lakes += 1
						table.insert(pools, one)
					end
				end)
				assert(quiet.hits == 0, "hurt at the capsule")
				seen += T.count(been) / 2
				longest = math.max(longest, stats.longest)
			end
			assert(seen >= 4.5, `only {seen} of 9 parts`)
			assert(longest <= 40, `{longest} s in one mood`)
			assert(sits >= 10, `it was sick {sits} times`)
			assert(most <= 18, `{most} lakes at once`)
			assert(shut <= 40, `lava in one place for {shut} s`)
			return `{seen} of 9 parts, {lakes} lakes, {most} at once at most, none for longer than {math.round(shut)} s, sick {sits} times`
		end)
	end
	for _, id in { "Desert", "City", "Forest", "Beach", "Backrooms", "Supermarket" } do
		test(`{id}: it burns whoever does not look, and running round it is its end`, function()
			local hits, naps, first = { careless = 0, careful = 0 }, 0, 0
			for how in hits do
				for seed = 1, 5 do
					local map, random = field(id, seed % 3 + 1), Random.new(seed)
					local mind, one = Kind.new(map, seed, 4), T.start(map, random, 1)
					local world: any = { depth = 1, people = { one }, now = 0 }
					local done, way = nil :: number?, 1
					play(map, mind, world, 240, function(now)
						done = done or (if mind.naps > 0 then now else nil)
						if how == "careless" then
							if one.turnAt == nil or now >= one.turnAt then
								one.to = Common.landing(map, random, one, 15, 60)
								one.turnAt = now + random:NextNumber(2, 4.5)
							end
							if one.to and Common.far(one, one.to) > 3 then
								T.towards(one, map, one.to, now, 16)
							else
								T.go(one, map, nil, 0)
							end
							return
						end
						local worst = T.covers(world, one)
						if worst then -- out of all of them at once
							local ax, az = 0, 0
							for _, strike in world.live do
								local gap = Common.far(strike, one)
								if strike.hurts > 0 and gap < strike.radius + 5 then
									ax += (one.x - strike.x) / math.max(0.3, gap) ^ 2
									az += (one.z - strike.z) / math.max(0.3, gap) ^ 2
								end
							end
							T.go(one, map, if ax * ax + az * az < 1e-4 then T.out(one, worst) else math.atan2(ax, az), 16)
							return
						end
						local gap = Common.far(mind, one)
						local function clear(turn: number): boolean -- not into the next lake
							for _, strike in world.live or {} do
								for off = 3, 9, 3 do
									if strike.hurts > 0 and (one.x + math.sin(turn) * off - strike.x) ^ 2 + (one.z + math.cos(turn) * off - strike.z) ^ 2 < (strike.radius + 1.5) ^ 2 then
										return false
									end
								end
							end
							return true
						end
						local function dash(turn: number)
							for try = 0, 8 do
								local other = turn + math.ceil(try / 2) * 0.4 * (if try % 2 == 0 then 1 else -1)
								if clear(other) then
									T.go(one, map, other, 16)
									return
								end
							end
							T.go(one, map, nil, 0)
						end
						if mind.naps > 0 then
							if mind.mode ~= "Nap" and mind.mode ~= "Away" and gap < 60 then
								dash(T.out(one, mind))
							else
								T.go(one, map, nil, 0)
							end
						elseif map.open and (mind.mode == "Walk" or mind.mode == "Sit") then
							if gap > 40 then
								T.towards(one, map, mind, now, 16)
							else -- round and round
								local out = T.out(one, mind)
								dash(out + math.pi / 2 + math.clamp((gap - 25) / 12, -0.9, 0.9))
							end
						elseif mind.side and (mind.mode == "Look" or mind.mode == "Sit") then -- to and fro before its nose
							local side = mind.side
							local off = (one.x - side.x) * side.outZ + (one.z - side.z) * side.outX
							way = if off > 9 then -1 elseif off < -9 then 1 else way
							local spot = { x = side.x - side.outX * 15 + side.outZ * way * 13, z = side.z - side.outZ * 15 + side.outX * way * 13 }
							if gap > 46 then
								T.towards(one, map, spot, now, 16)
							else
								dash(math.atan2(spot.x - one.x, spot.z - one.z))
							end
						else
							T.go(one, map, nil, 0)
						end
					end)
					hits[how] += one.hits / 5
					if how == "careful" and done then
						naps += 1
						first += done
					end
				end
			end
			assert(naps >= 4, `only {naps} of 5 make it dizzy`)
			assert(hits.careful <= 1.2, `{hits.careful} hits for somebody who knows the trick`)
			assert(hits.careless >= 2 and hits.careless <= 11, `{hits.careless} hits in 240 s`)
			return `{math.round(hits.careless * 10) / 10} hits in 240 s without a care, {math.round(hits.careful * 10) / 10} with the trick, asleep in {naps} of 5, after {math.round(first / math.max(1, naps))} s`
		end)
	end
	local function ready(seed: number): (any, any, any)
		local map = field("Desert", 1)
		local mind, one = Kind.new(map, seed, 0), person(1, 0, 24)
		mind.x, mind.z = 0, map.far * 0.55
		local clock, world = 1, { depth = 1, people = { one } } :: any
		local function run(seconds: number, each: (() -> ())?): number
			for _ = 1, math.round(seconds * 10) do
				clock += 0.1
				world.now = clock
				if each then
					each()
				end
				Kind.step(mind, world)
			end
			return clock
		end
		return mind, run, one
	end
	test("it is sick, then it sits and does nothing to anybody, and every step is a lake", function()
		local mind, run = ready(1)
		for _ = 1, 400 do
			run(0.1)
			if mind.mode == "Heave" then
				break
			end
		end
		assert(mind.mode == "Heave", "never")
		local feet, pools = 0, 0
		for _, one in mind.strikes do
			feet += if one.kind == "Squash" then 1 else 0
			pools += if one.kind == "Lava" then 1 else 0
			assert(one.kind ~= "Lava" or (one.lasts <= 12 and one.radius <= 9 and one.why == "LavaLake"), "too much lava")
		end
		assert(feet >= 6 and pools >= feet, `{feet} steps and {pools} lakes`)
		table.clear(mind.strikes)
		run(Huge.Peak.heave + 0.1)
		local sits, spat = 0, 0
		for _, one in mind.strikes do
			sits += if one.kind == "Sit" then 1 else 0
			spat += if one.kind == "Spew" then 1 else 0
		end
		assert(mind.mode == "Sit" and sits == 1 and spat >= 4, `{mind.mode}, {spat} mouthfuls`)
		table.clear(mind.strikes)
		run(Huge.Peak.rest)
		assert(#mind.strikes == 0, "it does something while it sits")
		run(Huge.Peak.sit + 3)
		assert(mind.mode == "Walk" and #mind.strikes > 0, "it sits for ever")
		return nil
	end)
	test("one has to go round, standing there or turning back does nothing, and it gives up after a while", function()
		local mind, run, one = ready(2)
		local turn = 0
		local function circle(speed: number): () -> ()
			return function()
				turn += speed * 0.1
				one.x, one.z = mind.x + math.sin(turn) * 24, mind.z + math.cos(turn) * 24
			end
		end
		one.x, one.z = mind.x + 24, mind.z
		run(0.5)
		assert(Kind.share(mind) < 0.1, "by standing there")
		for _ = 1, 8 do
			run(1.2, circle(0.65))
			run(1.2, circle(-0.65))
		end
		assert(mind.mode ~= "Daze" and mind.naps == 0, "to and fro is enough")
		mind.turned = 0
		for _ = 1, 400 do
			run(0.1, circle(0.65))
			if mind.mode == "Daze" then
				break
			end
		end
		assert(mind.mode == "Daze", `not dizzy, {Kind.share(mind)}`)
		table.clear(mind.strikes)
		run(Huge.Peak.daze + 0.2)
		assert(mind.mode == "Nap" and mind.naps == 1, mind.mode)
		run(Huge.Peak.nap - 1, circle(0.65))
		assert(#mind.strikes == 0 and mind.mode == "Nap", "it does something in its sleep")
		run(2)
		assert(mind.mode == "Walk", "for ever")
		-- Half a round, and then somebody waits: it must not stand there for good.
		one.x, one.z = mind.x + 24, mind.z
		turn = math.pi / 2
		local steps, held, longest = mind.steps, 0, 0
		for tick = 1, 900 do
			run(0.1, circle(if tick % 80 < 40 then 0.5 else 0.02))
			if mind.mode == "Nap" or mind.mode == "Daze" then
				break
			end
			held = if mind.steps == steps and mind.mode == "Walk" then held + 0.1 else 0
			steps = mind.steps
			longest = math.max(longest, held)
		end
		assert(longest <= Kind.Tired + 5, `it stands there for {longest} s`)
		return nil
	end)
	test("something heavy in its belly gives everybody a moment, and there is time to leave every ring", function()
		local mind, run = ready(3)
		local now = run(3)
		assert(Kind.flinch(mind, now, mind.x, mind.z, 8, 2), "it did not mind")
		assert(not Kind.flinch(mind, now, mind.x, mind.z, 8, 2), "twice at once")
		assert(Kind.Lake.step / 16 < Huge.Peak.tread and Kind.Lake.spew / 16 < Kind.Spew.warn and Huge.Peak.bottom / 16 < Huge.Peak.sit, "too quick")
		return nil
	end)
end
