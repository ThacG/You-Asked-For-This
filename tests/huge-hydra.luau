--!strict
-- The hydra: does it get everywhere, is one head alone easy to dodge, and can one person on foot make two of them want the same thing?
return function(T: any)
	local test, play, field, person, Kind, Common, Huge = T.test, T.play, T.field, T.person, T.Kind, T.Common, T.Huge
	for _, id in T.open do
		test(`{id}: it gets around, takes things apart and leaves the capsule alone`, function()
			local seen, longest, torn, scraps = 0, 0, 0, 0
			for seed = 1, 2 do
				local map, been = field(id, seed), {}
				local mind, quiet = Kind.new(map, seed, 6), person(1, 0, 24)
				local stats = play(map, mind, { depth = 2, people = { quiet }, now = 0, stands = function()
					return true
				end }, 300, function()
					T.parts(map, been, mind.x, mind.z)
					assert(mind.x ^ 2 + mind.z ^ 2 >= (Kind.Far - 1) ^ 2, "it lies beside the capsule")
					table.clear(mind.takes)
				end, function(one)
					if one.kind == "Scrap" then
						assert(Common.inside(map, one.x, one.z, 4) and not Common.firm(map, one.x, one.z, 2), "a half lands nowhere")
					end
				end)
				assert(quiet.hits == 0, "hurt at the capsule")
				assert(mind.total == 0, "they quarrel about nothing")
				seen += T.count(been) / 2
				torn += stats.Tear or 0
				scraps += stats.Scrap or 0
				longest = math.max(longest, if stats.Belly then 0 else 300)
			end
			assert(seen >= 4, `only {seen} of 9 parts`)
			assert(longest == 0, "it never moves")
			assert(torn == 0 or scraps > 0, "nothing flies")
			return `{seen} of 9 parts, {torn} things taken apart, {scraps} halves`
		end)
	end
	for _, id in { "Desert", "City", "Forest", "Backrooms", "Supermarket" } do
		test(`{id}: it hits whoever does not look, and two rings on one spot are the way to beat it`, function()
			local hits, sulks, knots, peace, by = { careless = 0, careful = 0 }, 0, 0, 0, { Peck = 0, Belly = 0 } :: any
			for how in hits do
				for seed = 1, 6 do
					local map, random = field(id, seed % 3 + 1), Random.new(seed)
					local mind, one = Kind.new(map, seed, 4), T.start(map, random, 1)
					local world: any = { depth = 1, people = { one }, now = 0 }
					local stats = play(map, mind, world, 240, function(now)
						table.clear(mind.takes)
						local from = Kind.from(mind)
						if mind.side then
							from = { x = mind.side.x - mind.side.outX * 22, z = mind.side.z - mind.side.outZ * 22 }
						end
						if how == "careless" then -- about its own business, close to it
							if one.turnAt == nil or now >= one.turnAt then
								one.to = Common.landing(map, random, from, 4, 34)
								one.turnAt = now + random:NextNumber(1.5, 3.5)
							end
							if one.to and Common.far(one, one.to) > 3 then
								T.towards(one, map, one.to, now, 16)
							else
								T.go(one, map, nil, 0)
							end
							return
						end
						-- Waits in reach, and leaves when there are two rings, or when the first one is about to land.
						local first, rings = math.huge, 0
						local worst = nil :: any
						for _, strike in world.live or {} do
							if strike.hurts > 0 and Common.far(strike, one) < strike.radius + 2 then
								rings += 1
								if strike.lands < first then
									first, worst = strike.lands, strike
								end
							end
						end
						if worst and (rings >= 2 or first - now < 0.75 or worst.kind ~= "Peck") then
							T.go(one, map, T.out(one, worst), 16)
						elseif worst or mind.sulks > 0 then
							T.go(one, map, nil, 0)
						elseif Common.far(one, from) > (if mind.side then 10 else 28) then
							T.towards(one, map, from, now, 16)
						else
							T.go(one, map, nil, 0)
						end
					end)
					hits[how] += one.hits / 6
					if how == "careless" then
						for _, what in { "Peck", "Belly", "Scrap", "Tear" } do
							by[what] = (by[what] or 0) + (stats["hit" .. what] or 0) / 6
						end
					end
					if how == "careful" then
						sulks += if mind.sulks > 0 then 1 else 0
						knots += mind.total / 6
					else
						peace += mind.total / 6
					end
				end
			end
			assert(sulks >= 5, `only {sulks} of 6 got it to sulk, {knots} quarrels`)
			assert(hits.careful <= 1, `{hits.careful} hits for somebody who knows the trick`)
			assert(hits.careless >= 1 and hits.careless <= 9, `{hits.careless} hits in 240 s`)
			return `{math.round(hits.careless * 10) / 10} hits in 240 s without a care, {math.round(by.Peck * 10) / 10} of them pecks ({math.round(peace * 10) / 10} quarrels), {math.round(hits.careful * 10) / 10} with the trick, sulks in {sulks} of 6`
		end)
	end
	local function stand(map: any, seed: number): (any, any)
		local mind = Kind.new(map, seed, 0)
		mind.tearAt = 999
		local clock = 1
		local function run(seconds: number, world: any, each: ((number) -> ())?)
			for _ = 1, seconds * 10 do
				clock += 0.1
				world.now, world.depth = clock, world.depth or 1
				if each then
					each(clock)
				end
				Kind.step(mind, world)
				table.clear(mind.takes)
				table.clear(mind.strikes)
			end
			return clock
		end
		return mind, run
	end
	test("something that rattles is enough for a quarrel, without anybody near", function()
		local map = field("Desert", 1)
		local mind, run = stand(map, 2)
		local spot = { x = mind.x + 20, z = mind.z }
		run(12, { people = { person(1, 0, 24) }, noises = {} }, nil)
		spot = { x = mind.x, z = mind.z - 24 }
		local world: any = { people = { person(1, 0, 24) }, noises = {} }
		run(8, world, function(now)
			if mind.total == 0 then
				world.noises = { { x = spot.x, z = spot.z, loud = 60, at = now } }
			else
				world.noises = {}
			end
		end)
		assert(mind.total >= 1, `nobody wants it at {spot.x}, {spot.z}, it is {mind.mode} at {mind.x}, {mind.z}`)
		return nil
	end)
	test("two knots at once and it sulks, then everybody is free again", function()
		local map = field("Desert", 1)
		local mind, run = stand(map, 1)
		local one = person(1, 0, 0)
		local world: any = { people = { one }, noises = {} }
		local knotted = 0
		for _ = 1, 60 do
			run(1, world, function()
				one.x, one.z = mind.x, mind.z - 22
			end)
			local clock, n = world.now, 0
			for i, head in mind.heads do
				if clock < head.knot then
					n += 1
					assert(head.with and mind.heads[head.with].with == i, "tied to somebody who is not tied")
				end
			end
			knotted = math.max(knotted, n)
			if mind.mode == "Sulk" then
				break
			end
		end
		assert(mind.mode == "Sulk" and mind.sulks == 1 and knotted >= 2, `{mind.mode}, {knotted} knotted`)
		run(Huge.Heads.sulk + 1, world)
		assert(mind.mode == "Roam" and mind.quarrels == 0, "offended for ever")
		for _, head in mind.heads do
			assert(head.with == nil and world.now >= head.knot, "still tied")
		end
		return nil
	end)
	test("the blue one sleeps while it is quiet, and wakes up when it is not", function()
		local map = field("Desert", 1)
		for _, loud in { 0, 150 } do
			local mind, run = stand(map, 3)
			local one = person(1, 0, 0)
			one.loud = loud
			run(20, { people = { one } }, function()
				one.x, one.z = mind.x, mind.z - 30
			end)
			assert((mind.heads[4].upTill > 0) == (loud > 0), `loud {loud}`)
		end
		return nil
	end)
	test("four friends around it are not all pecked at once, and the numbers leave time to walk away", function()
		local map = field("Desert", 1)
		local mind, crew = Kind.new(map, 4, 0), {}
		for i = 1, 4 do
			crew[i] = person(i, 0, 0)
		end
		local live = {}
		play(map, mind, { depth = 1, people = crew, now = 0 }, 60, function(now)
			table.clear(mind.takes)
			for i, one in crew do
				one.x, one.z = mind.x + math.sin(i * 1.6) * 26, math.max(30, mind.z + math.cos(i * 1.6) * 26)
			end
			local busy = 0
			for _, lands in live do
				busy += if now < lands then 1 else 0
			end
			assert(busy <= Kind.Most, `{busy} heads at once`)
		end, function(one)
			if one.kind == "Peck" then
				table.insert(live, one.lands)
			end
		end)
		assert(Kind.Peck.radius / 16 < 1.2 and Kind.Walk.radius / 16 < Kind.Walk.warn, "too quick")
		return nil
	end)
	test("a stamp on its belly makes all of them stop", function()
		local map = field("Desert", 1)
		local mind, run = stand(map, 1)
		local now = run(5, { people = {} })
		assert(Kind.flinch(mind, now, mind.x, mind.z, 8, 2) and mind.peckAt >= now + 3 and mind.nextAt >= now + 2, "it did not mind")
		assert(not Kind.flinch(mind, now, mind.x, mind.z, 8, 2), "twice at once")
		return nil
	end)
end
