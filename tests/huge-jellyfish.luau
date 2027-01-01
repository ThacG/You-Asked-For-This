--!strict
-- The jellyfish of the sky: does it get everywhere, does a lift cost nothing when one goes up at the right time, and does the cord put
-- its light out?
return function(T: any)
	local test, play, field, person, Kind, Common, Huge = T.test, T.play, T.field, T.person, T.Kind, T.Common, T.Huge
	for _, id in T.open do
		test(`{id}: it drifts through the whole map, and nothing of it comes near the capsule`, function()
			local seen, longest, cargo, hoists = 0, 0, 0, 0
			for seed = 1, 2 do
				local map, been = field(id, seed), {}
				local mind, quiet = Kind.new(map, seed, 6), person(1, 0, 24)
				local stats = play(map, mind, { depth = 2, people = { quiet }, now = 0, stands = function()
					return true
				end }, 300, function()
					T.parts(map, been, mind.x, mind.z)
					table.clear(mind.takes)
					assert(mind.x ^ 2 + mind.z ^ 2 >= (Kind.Far - 1) ^ 2, "it hangs over the capsule")
					for _, thread in mind.threads do
						assert(Common.far(thread, mind) < 18, "a thread without a jellyfish")
					end
				end)
				assert(quiet.hits == 0 and #mind.boards == 0, "somebody at the capsule")
				seen += T.count(been) / 2
				cargo += stats.Cargo or 0
				hoists += stats.Hoist or 0
				longest = math.max(longest, stats.longest)
			end
			assert(seen >= 4, `only {seen} of 9 parts`)
			assert(longest <= 32, `{longest} s in one mood`)
			assert(hoists == 0 or cargo > 0, "it keeps everything")
			return `{seen} of 9 parts, {hoists} things lifted, {cargo} dropped`
		end)
	end
	for _, id in { "Desert", "City", "Forest", "Backrooms", "Supermarket" } do
		test(`{id}: it hits whoever does not look, and the cord puts it out`, function()
			local hits, dims, zaps, longest = { careless = 0, careful = 0 }, 0, { careless = 0, careful = 0 }, 0
			for how in hits do
				for seed = 1, 6 do
					local map, random = field(id, seed % 3 + 1), Random.new(seed)
					local mind, one = Kind.new(map, seed, 4), T.start(map, random, 1)
					local world: any = { depth = 1, people = { one }, now = 0 }
					local up = nil :: number?
					play(map, mind, world, 240, function(now)
						table.clear(mind.takes)
						zaps[how] += #mind.zaps / 6
						table.clear(mind.zaps)
						for _, to in mind.tosses do
							assert(up and Common.stand(map, to.x, to.z), `put down at {to.x}, {to.z}`)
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
							if how == "careful" and now - up > 3.2 then
								Kind.pull(mind, now, 1)
							end
							return
						end
						local strike = T.covers(world, one)
						if how == "careless" then
							if one.turnAt == nil or now >= one.turnAt then
								one.to = Common.landing(map, random, mind, 2, 26)
								one.turnAt = now + random:NextNumber(1.5, 4)
							end
							if one.to and Common.far(one, one.to) > 3 then
								T.towards(one, map, one.to, now, 16)
							else
								T.go(one, map, nil, 0)
							end
						elseif strike then
							T.go(one, map, T.out(one, strike), 16)
						elseif mind.dims > 0 or mind.cord then
							if mind.cord and Common.far(one, mind.cord) < 16 then
								T.go(one, map, T.out(one, mind.cord), 16)
							else
								T.go(one, map, nil, 0)
							end
						elseif mind.mode == "Drift" and mind.sparkAt - now > 6 then -- there is time: to the nearest free thread
							local best, near = nil :: any, math.huge
							for _, thread in mind.threads do
								if not thread.cargo and now >= thread.rest and Common.far(thread, one) < near and Common.stand(map, thread.x, thread.z) then
									best, near = thread, Common.far(thread, one)
								end
							end
							if best then
								T.towards(one, map, best, now, 16)
							end
						elseif Common.far(one, mind) < 28 then -- and out from under it again
							T.go(one, map, T.out(one, mind), 16)
						else
							T.go(one, map, nil, 0)
						end
					end)
					hits[how] += one.hits / 6
					dims += if how == "careful" and mind.dims > 0 then 1 else 0
				end
			end
			assert(longest <= Kind.Ride + Huge.Jelly.charge + 0.5, `{longest} s up there`)
			assert(dims >= 5, `only {dims} of 6 put it out`)
			assert(hits.careful <= 1, `{hits.careful} hits for somebody who knows the trick`)
			assert(hits.careless + zaps.careless >= 1 and hits.careless <= 9, `{hits.careless} hits in 240 s`)
			return `{math.round(hits.careless * 10) / 10} hits and {math.round(zaps.careless * 10) / 10} sparks up there in 240 s without a care, {math.round(hits.careful * 10) / 10} and {math.round(zaps.careful * 10) / 10} with the trick, out in {dims} of 6, up there for {math.round(longest)} s at most`
		end)
	end
	-- Under a thread, somewhere with room.
	local function ready(seed: number): (any, any, any)
		local map = field("Desert", 1)
		local mind, one = Kind.new(map, seed, 0), person(1, 0, 24)
		mind.hoistAt, mind.sparkAt = 999, 999
		local clock, world = 1, { depth = 1, people = { one } } :: any
		local function run(seconds: number, left: number?): number
			for _ = 1, math.round(seconds * 10) do
				clock += 0.1
				world.now, world.left = clock, left
				Kind.step(mind, world)
			end
			return clock
		end
		run(1)
		return mind, run, one
	end
	local function lift(mind: any, run: any, one: any)
		for _ = 1, 300 do
			for _, thread in mind.threads do
				if math.sqrt(thread.x ^ 2 + thread.z ^ 2) > 50 then
					one.x, one.z, one.safe = thread.x, thread.z, false
				end
			end
			run(0.1)
			if mind.riders[1] then
				one.safe = true
				return
			end
		end
		error("no thread takes them")
	end
	test("up there one is let down again by itself, by wish, at the end, and when somebody leaves", function()
		local mind, run, one = ready(1)
		lift(mind, run, one)
		assert(#mind.boards == 1, "boards")
		run(Kind.Ride - 1)
		assert(#mind.tosses == 0, "too early")
		run(1.5)
		assert(#mind.tosses == 1 and not mind.riders[1], "never")
		table.clear(mind.tosses)
		lift(mind, run, one)
		Kind.off(mind, run(1), 1)
		Kind.off(mind, run(0.1), 1)
		assert(#mind.tosses == 1, "on their wish")
		table.clear(mind.tosses)
		lift(mind, run, one)
		run(0.2, 10)
		assert(#mind.tosses == 1 and not mind.riders[1], "still up there when the doors shut")
		one.safe = false
		local thread = mind.threads[1]
		thread.rest = 0
		one.x, one.z = thread.x, thread.z
		run(0.1, 20)
		assert(not mind.riders[1], "up again just before the end")
		table.clear(mind.tosses)
		lift(mind, run, one)
		mind.riders[1] = nil -- HugeService could not take them
		run(0.1)
		for _, other in mind.threads do
			assert(other.holds == nil or mind.riders[other.holds], "it holds somebody it does not have")
		end
		return nil
	end)
	test("a spark hurts whoever hangs there, and with the cord on the ground it only goes there", function()
		local mind, run, one = ready(2)
		lift(mind, run, one)
		table.clear(mind.strikes)
		mind.sparkAt = run(0.1)
		run(0.2)
		assert(mind.mode == "Charge" and #mind.strikes >= 3, `{mind.mode}, {#mind.strikes} rings`)
		run(Huge.Jelly.charge + 0.2)
		assert(#mind.zaps == 1 and #mind.tosses == 1 and mind.mode == "Drift", "no spark")
		table.clear(mind.tosses)
		mind.sparkAt = 999
		run(6)
		lift(mind, run, one)
		assert(not Kind.pull(mind, run(0.5), 1), "before they are up there")
		assert(not Kind.pull(mind, run(0.1), 2), "somebody else")
		local clock = run(3)
		assert(Kind.pull(mind, clock, 1), "the cord does not come")
		assert(not Kind.pull(mind, clock, 1) and #mind.tosses == 1, "twice")
		assert(mind.sparkAt >= clock + 2 and mind.sparkAt <= clock + 7, "no time to leave, or for ever")
		local x, z = mind.x, mind.z
		table.clear(mind.strikes)
		run(mind.sparkAt - clock + 0.3)
		assert(mind.x == x and mind.z == z, "it drifts away with the cord")
		assert(mind.mode == "Charge" and #mind.strikes == 1 and mind.strikes[1].radius == Kind.Shock.cord, `{#mind.strikes} rings`)
		run(Huge.Jelly.charge + 0.2)
		assert(mind.mode == "Dim" and mind.dims == 1 and not mind.cord, "still on")
		table.clear(mind.strikes)
		run(Huge.Jelly.dim - 1)
		assert(#mind.strikes == 0 and next(mind.riders) == nil, "it does something without light")
		run(2)
		assert(mind.mode == "Drift", "out for ever")
		return nil
	end)
	test("what it carries comes down with a warning, and not on the capsule", function()
		local map = field("City", 1)
		local mind = Kind.new(map, 1, 0)
		local thread = mind.threads[1]
		thread.cargo, thread.drop, mind.sparkAt = "House", 3, 999
		local clock = 1
		for _ = 1, 40 do
			clock += 0.1
			Kind.step(mind, { now = clock, depth = 1, people = {} })
		end
		local found
		for _, one in mind.strikes do
			found = if one.kind == "Cargo" then one else found
		end
		assert(thread.cargo == nil and found and found.lands - clock > -2 and found.holds == "House", "it never lets go")
		return nil
	end)
	test("a stamp beside a thread frees a friend", function()
		local mind, run, one = ready(3)
		lift(mind, run, one)
		local now, at = run(1), nil :: any
		for _, thread in mind.threads do
			at = if thread.holds == 1 then thread else at
		end
		assert(Kind.flinch(mind, now, at.x, at.z, 8, 2) and #mind.tosses == 1, "it did not mind")
		assert(not Kind.flinch(mind, now, at.x, at.z, 8, 2), "twice at once")
		assert(Kind.Shock.thread / 16 < Huge.Jelly.charge and (Kind.Shock.cord + 2) / 16 < Huge.Jelly.charge, "too quick")
		return nil
	end)
end
