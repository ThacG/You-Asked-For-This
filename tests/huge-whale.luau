--!strict
-- The sky whale: does it get everywhere, does it only take what was announced, is everybody let out again, and do three turns of the
-- pepper mill make it sneeze?
return function(T: any)
	local test, play, field, person, Kind, Common, Huge = T.test, T.play, T.field, T.person, T.Kind, T.Common, T.Huge
	local function rides(mind: any): number
		return T.count(mind.riders)
	end
	for _, id in T.open do
		test(`{id}: it swims over the whole map, eats and blows out again`, function()
			local seen, longest, things, houses, spouts = 0, 0, 0, 0, 0
			for seed = 1, 2 do
				local map, been, gone, broken = field(id, seed), {}, {}, {}
				local mind, quiet = Kind.new(map, seed, 6), person(1, 0, 24)
				local stats = play(map, mind, { depth = 2, people = { quiet }, now = 0, broken = broken, stands = function(i: number)
					return not gone[i]
				end }, 300, function()
					T.parts(map, been, mind.x, mind.z)
					for _, meal in mind.takes do
						if meal.house then
							assert(not gone[meal.house], "the same house twice")
							gone[meal.house] = true
							houses += 1
						else
							assert(not broken[meal.index], "the same thing twice")
							broken[meal.index] = true
							things += 1
						end
					end
					table.clear(mind.takes)
					assert(mind.x ^ 2 + mind.z ^ 2 >= (Kind.Far - 1) ^ 2, "it hangs over the capsule")
					assert(#mind.belly <= Kind.Most, "it bursts")
				end)
				assert(quiet.hits == 0 and rides(mind) == 0, "somebody at the capsule")
				assert(#(map.plan.homes or {}) == 0 or T.count(gone) < #map.plan.homes, "all houses are gone")
				seen += T.count(been) / 2
				spouts += stats.Spout or 0
				longest = math.max(longest, stats.longest)
			end
			assert(seen >= 4.5, `only {seen} of 9 parts`)
			assert(longest <= 75, `{longest} s in one mood`)
			assert(spouts > 0, "it keeps everything")
			return `{seen} of 9 parts, {things} things and {houses} houses eaten, {spouts} blown out`
		end)
	end
	for _, id in { "Desert", "City", "Forest", "Beach", "Backrooms", "Supermarket" } do
		test(`{id}: it finds whoever does not look, and the pepper mill is its end`, function()
			local rounds = if id == "Desert" then 10 else 5 -- the widest place, where luck counts for more
			local hits, guests, sneezes, first, longest = { careless = 0, careful = 0 }, { careless = 0, careful = 0 }, 0, 0, 0
			for how in hits do
				for seed = 1, rounds do
					local map, random = field(id, seed % 3 + 1), Random.new(seed)
					local mind, one = Kind.new(map, seed, 4), T.start(map, random, 1)
					local world: any = { depth = 1, people = { one }, now = 0, broken = {} }
					local up, done = nil :: number?, nil :: number?
					local stats = play(map, mind, world, 240, function(now)
						for _, meal in mind.takes do
							if meal.index then
								world.broken[meal.index] = true
							end
						end
						table.clear(mind.takes)
						done = done or (if mind.sneezes > 0 then now else nil)
						for _, to in mind.tosses do
							assert(up and Common.stand(map, to.x, to.z), `put down at {to.x}, {to.z}`)
							one.safe, one.x, one.z = false, to.x, to.z
							one.mercy = now + Huge.Fly + 0.2
							longest = math.max(longest, now - (up :: number))
							up = nil
						end
						table.clear(mind.tosses)
						if up then
							if how == "careful" then
								Kind.grind(mind, now, 1)
							end
							return
						end
						local ring, bad = nil :: any, nil :: any
						for _, strike in world.live or {} do
							if strike.kind == "Inhale" then
								ring = strike
							elseif Common.far(strike, one) < strike.radius + 2 then
								bad = strike
							end
						end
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
						elseif bad then
							T.go(one, map, T.out(one, bad), 16)
						elseif ring and mind.sneezes == 0 and mind.mode == "Suck" then -- up there, on purpose
							if Common.far(ring, one) > 4 then
								T.towards(one, map, ring, now, 16)
							else
								T.go(one, map, nil, 0)
							end
						elseif mind.sneezes == 0 and mind.mode == "Swim" and Common.far(mind, one) > 20 then
							T.towards(one, map, mind, now, 16)
						elseif mind.sneezes > 0 and ring and Common.far(ring, one) < ring.radius + 2 then
							T.go(one, map, T.out(one, ring), 16)
						else
							T.go(one, map, nil, 0)
						end
						if ring and now >= ring.lands and now < ring.lands + 0.1 and Common.far(ring, one) <= ring.radius and Kind.board(mind, now, 1) then
							one.safe, up = true, now
							guests[how] += 1 / rounds
						end
					end)
					hits[how] += (one.hits - (stats.hitInhale or 0)) / rounds
					if how == "careful" and done then
						sneezes += 1
						first += done
					end
				end
			end
			assert(longest <= Huge.Whale.stay + 3.5, `{longest} s in there`)
			assert(sneezes >= rounds * 0.8, `only {sneezes} of {rounds} make it sneeze`)
			assert(hits.careful <= 1, `{hits.careful} hits for somebody who knows the trick`)
			assert(hits.careless + guests.careless >= 2 and hits.careless <= 9, `{hits.careless} hits and {guests.careless} times a guest in 240 s`)
			local function short(n: number): number
				return math.round(n * 10) / 10
			end
			return `{short(hits.careless)} hits and {short(guests.careless)} times a guest in 240 s without a care, {short(hits.careful)} hits with the trick, sneezed in {sneezes} of {rounds}, after {math.round(first / math.max(1, sneezes))} s`
		end)
	end
	local function ready(seed: number, place: string?): (any, any, any)
		local map = field(place or "Desert", 1)
		local mind, one = Kind.new(map, seed, 0), person(1, 0, 24)
		mind.suckAt, mind.spoutAt, mind.crumbAt = 999, 999, 999
		local clock, world = 1, { depth = 1, people = { one, person(2, 0, 25) } } :: any
		local function run(seconds: number, left: number?): number
			for _ = 1, math.round(seconds * 10) do
				clock += 0.1
				world.now, world.left = clock, left
				Kind.step(mind, world)
			end
			return clock
		end
		run(1)
		return mind, run, world
	end
	test("a guest gets out by wish, by itself, before the doors shut, and when a friend leaves the game", function()
		local mind, run, world = ready(1)
		assert(Kind.board(mind, run(0.1), 1), "no room")
		assert(not Kind.board(mind, run(0.1), 1), "twice")
		run(Huge.Whale.stay - 1)
		assert(#mind.tosses == 0, "too early")
		run(1.5)
		assert(#mind.tosses == 1 and rides(mind) == 0, "never")
		table.clear(mind.tosses)
		Kind.board(mind, run(0.1), 1)
		Kind.off(mind, 1)
		Kind.off(mind, 1)
		assert(#mind.tosses == 1, "on their wish")
		table.clear(mind.tosses)
		assert(not Kind.board(mind, run(0.1), 1, 20), "up there just before the end")
		Kind.board(mind, run(0.1), 1)
		run(0.2, 10)
		assert(#mind.tosses == 1 and rides(mind) == 0, "still up there when the doors shut")
		for id = 1, 4 do
			table.insert(world.people, person(id + 2, 0, 24))
			assert(Kind.board(mind, run(0.1), id), "four fit in")
		end
		assert(not Kind.board(mind, run(0.1), 5), "five do not")
		table.remove(world.people, 1)
		run(0.2)
		assert(rides(mind) == 3, "it keeps somebody who left")
		return nil
	end)
	test("three turns in time make it sneeze, and nobody flies into what comes down", function()
		for seed = 1, 20 do
			local mind, run = ready(seed, if seed % 2 == 0 then "City" else nil)
			mind.belly = { "House", "Thing", "Thing", "House", "Thing" }
			Kind.board(mind, run(0.1), 1)
			Kind.board(mind, run(0.1), 2)
			assert(Kind.grind(mind, run(0.2), 1) == nil, "on the way up")
			assert(Kind.grind(mind, run(Huge.Whale.rise), 1) == 2, "first")
			assert(Kind.grind(mind, run(0.1), 1) == nil, "too quick")
			run(Huge.Whale.window + 1)
			assert(Kind.grind(mind, run(0.1), 1) == 2, "it forgets")
			assert(Kind.grind(mind, run(0.5), 2) == 1, "together")
			assert(Kind.grind(mind, run(0.5), 3) == nil, "somebody who is not in there")
			assert(Kind.grind(mind, run(0.5), 1) == 0 and mind.mode == "Sneeze", "the third")
			table.clear(mind.strikes)
			table.clear(mind.tosses)
			run(Huge.Whale.sneeze + 0.2)
			assert(mind.mode == "Dizzy" and #mind.tosses == 2 and rides(mind) == 0 and #mind.belly == 0, "somebody is still in there")
			assert(#mind.strikes >= 2, `only {#mind.strikes} things come out`)
			for _, to in mind.tosses do
				for _, strike in mind.strikes do
					assert(Common.far(to, strike) > strike.radius, "under a wardrobe")
				end
			end
			table.clear(mind.strikes)
			assert(not Kind.board(mind, run(0.1), 1), "it breathes in with the hiccups")
			run(Huge.Whale.dizzy - 1)
			assert(#mind.strikes == 0, "it does something with the hiccups")
			run(1)
			assert(mind.mode == "Swim", "for ever")
		end
		return nil
	end)
	test("something heavy against its belly frees its guests, and there is time to leave the swirl", function()
		local mind, run = ready(3)
		Kind.board(mind, run(0.1), 1)
		local now = run(0.1)
		assert(Kind.flinch(mind, now, mind.x, mind.z, 8, 2) and #mind.tosses == 1, "it did not mind")
		assert(not Kind.flinch(mind, now, mind.x, mind.z, 8, 2), "twice at once")
		assert(Kind.Inhale.person / 16 < Huge.Whale.suck and Kind.Crumb.radius / 16 < Kind.Crumb.warn, "too quick")
		return nil
	end)
end
