--!strict
-- The stone colossus: a hill that gets up, rolls rocks ahead of it, and carries whoever is clever enough to climb it.
return function(T: any)
	local test, play, field, person, Kind, Common, Huge = T.test, T.play, T.field, T.person, T.Kind, T.Common, T.Huge
	local stone = Huge.Stone
	for _, id in T.open do
		test(`{id}: there is room for the hill, it gets up and sits down again, and nobody far away is hurt`, function()
			local seen, sits, longest, least, rocks = 0, 0, 0, math.huge, 0
			for seed = 1, 2 do
				local map = field(id, seed)
				local mind, been, quiet = Kind.new(map, seed, 6), {}, person(1, 0, 24)
				assert(#mind.spots >= 5, `{#mind.spots} spots`)
				least = math.min(least, #mind.spots)
				local stats = play(map, mind, { depth = 2, people = { quiet }, now = 0 }, 400, function()
					T.parts(map, been, mind.x, mind.z)
					assert(mind.steps <= 54, "it walks and walks")
					assert(mind.x ^ 2 + mind.z ^ 2 >= (Kind.Far - 1) ^ 2, "it stands beside the capsule")
				end, function(one)
					if one.kind == "Roll" then
						assert(Common.clear(one.toX, one.toZ, one.radius) and Common.inside(map, one.toX, one.toZ, 3), "a rock rolls off the map or to the capsule")
					end
				end)
				assert(quiet.hits == 0, "hurt at the capsule")
				sits += stats.Sit or 0
				rocks += stats.Roll or 0
				seen += T.count(been) / 2
				longest = math.max(longest, stats.longest)
			end
			assert(sits >= 6, `it sat down {sits} times`)
			assert(seen >= 3, `only {seen} of 9 parts`)
			assert(rocks >= 10, `{rocks} rocks`)
			assert(longest <= 80, `{longest} s in one mood`)
			return `{least} spots or more, {seen} of 9 parts, sits down every {math.round(800 / sits)} s, {rocks} rocks, longest mood {math.round(longest)} s`
		end)
	end
	for _, id in { "Desert", "City", "Forest", "Backrooms", "Supermarket" } do
		test(`{id}: in front of it one gets hit now and then, behind it and on it nothing happens`, function()
			local hits, slept, longest = { front = 0, climb = 0 }, 0, 0
			for how in hits do
				for seed = 1, 6 do
					local map, random = field(id, seed % 3 + 1), Random.new(seed)
					local mind, one = Kind.new(map, seed, 4), T.start(map, random, 1)
					local up = nil :: number?
					local world: any = { depth = 1, people = { one }, now = 0 }
					local stats = play(map, mind, world, 240, function(now)
						for _, to in mind.tosses do
							assert(to.id == 1 and up and Common.stand(map, to.x, to.z), `put down at {to.x}, {to.z}`)
							one.safe, one.x, one.z = false, to.x, to.z
							longest = math.max(longest, now - (up :: number))
							up = nil
						end
						table.clear(mind.tosses)
						for _ in mind.boards do
							one.safe, up = true, now
						end
						table.clear(mind.boards)
						if up then
							one.x, one.z = mind.x, mind.z
							assert(now - up < 75, "nobody lets them down")
							if now - up > 2 and now % 1 < 0.05 then
								Kind.scratch(mind, now)
							end
							return
						end
						local strike = T.covers(world, one)
						if how == "front" then -- walks about in front of it, and minds nothing
							local turn = mind.yaw + math.sin(now * 0.35 + seed) * 0.8
							local goal = { x = mind.x + math.sin(turn) * 42, z = mind.z + math.cos(turn) * 42 }
							if map.open then
								T.go(one, map, math.atan2(goal.x - one.x, goal.z - one.z), if Common.far(one, goal) > 4 then 16 else 8)
							elseif mind.side and Common.far(one, mind.side) > 45 then
								local path = T.Grid.path(map.floor, one, { x = mind.side.x - mind.side.outX * 20, z = mind.side.z - mind.side.outZ * 20 })
								local next_ = if path and #path > 1 then path[2] else one
								T.go(one, map, math.atan2(next_.x - one.x, next_.z - one.z), 16)
							else
								T.wander(one, map, random, now, 16)
							end
						else
							local foot = Kind.ladder(mind)
							if strike then
								T.go(one, map, T.out(one, strike), 16)
							elseif (mind.mode == "Away" or mind.mode == "Reach") or mind.slept >= 1 then
								T.go(one, map, nil, 0)
							elseif Common.far(one, foot) < 13 then
								T.go(one, map, nil, 0)
								Kind.climb(mind, 1)
							else
								local path = T.Grid.path(map.floor, one, foot)
								local next_ = if path and #path > 1 then path[2] else foot
								T.go(one, map, math.atan2(next_.x - one.x, next_.z - one.z), 16)
							end
						end
					end)
					assert(stats.longest <= 80, `{stats.longest} s in one mood`)
					hits[how] += one.hits / 6
					slept += if how == "climb" and mind.slept > 0 then 1 else 0
				end
			end
			assert(slept >= 5, `only {slept} of 6 got it to sleep`)
			assert(hits.climb <= 0.5, `{hits.climb} hits for somebody who knows the trick`)
			assert(hits.front >= 0.3, `{hits.front} hits in 240 s in front of it`)
			return `{math.round(hits.front * 10) / 10} hits in 240 s in front of it, {math.round(hits.climb * 10) / 10} for the climber, asleep in {slept} of 6, up there for {math.round(longest)} s at most`
		end)
	end
	test("four fit up there, everybody gets down when they want, and nobody gets up just before the doors shut", function()
		local map = field("Desert", 1)
		local mind, crew = Kind.new(map, 1, 1), {}
		for i = 1, 5 do
			crew[i] = person(i, 0, 24)
			assert(Kind.climb(mind, i) == (i <= 4), `number {i}`)
		end
		assert(not Kind.climb(mind, 1), "twice")
		assert(#mind.boards == 4, "boards")
		for i = 1, 4 do
			crew[i].safe = true
		end
		Kind.step(mind, { now = 1, depth = 1, people = crew })
		Kind.off(mind, 2)
		Kind.off(mind, 2)
		assert(#mind.tosses == 1 and not mind.riders[2], "down once")
		table.remove(crew, 1) -- leaves the game
		Kind.step(mind, { now = 1.1, depth = 1, people = crew })
		assert(not mind.riders[1], "it still carries somebody who is gone")
		Kind.step(mind, { now = 1.2, depth = 1, people = crew, left = 12 })
		assert(next(mind.riders) == nil and #mind.tosses == 3, "still up there when the doors shut")
		assert(not Kind.climb(mind, 3, 20), "up again")
		return nil
	end)
	test("with somebody up there it rolls no rocks, and a stamp makes it sit down again", function()
		local map = field("Desert", 1)
		local mind, one = Kind.new(map, 1, 1), person(1, 0, 24)
		one.safe = true
		local stats = play(map, mind, { depth = 1, people = { one }, now = 0 }, 120, function()
			Kind.climb(mind, 1)
			table.clear(mind.boards)
			table.clear(mind.tosses)
		end)
		assert(stats.Stomp and not stats.Roll, "rocks")
		local other, felt = Kind.new(map, 2, 1), false
		play(map, other, { depth = 1, people = {}, now = 0 }, 80, function(now)
			if other.mode == "Wake" and not felt then
				felt = Kind.flinch(other, now, other.x, other.z, 10, 2)
				assert(felt and other.mode == "Still", "it did not mind")
			end
		end)
		assert(felt, "it never woke up")
		return nil
	end)
	test("the numbers leave time to walk away", function()
		assert((stone.rock + 1) / 16 < stone.warn and stone.foot / 16 < stone.tread and stone.bottom / 16 < stone.sit, "too quick")
		return nil
	end)
end
