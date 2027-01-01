--!strict
-- The giant centipede: does it get everywhere, over roofs too, is there always time to step aside, does it never shut a way for good,
-- and can one person tie three laces?
return function(T: any)
	local test, play, field, person, Kind, Common, Huge = T.test, T.play, T.field, T.person, T.Kind, T.Common, T.Huge
	local function pieces(mind: any, each: (number, number, number, number) -> ())
		if mind.mode ~= "Away" then
			for seg = 1, Huge.Long.pieces do
				local x, z, h = Kind.piece(mind, seg)
				each(x, z, h, seg)
			end
		end
	end
	for _, id in T.open do
		test(`{id}: it runs through the whole map, over roofs and never past the capsule`, function()
			local seen, longest, high, shut, houses = 0, 0, 0, 0, 0
			for seed = 1, 2 do
				local map, been = field(id, seed), {}
				local mind, quiet = Kind.new(map, seed, 6), person(1, 0, 24)
				local lies, gone = {}, {} -- since when it lies on this spot of the map
				local stats = play(map, mind, { depth = 2, people = { quiet }, now = 0, stands = function(i: number)
					return not gone[i]
				end }, 300, function(now)
					T.parts(map, been, mind.x, mind.z)
					for _, meal in mind.takes do
						assert(not gone[meal.house], "the same house twice")
						gone[meal.house] = true
						houses += 1
					end
					table.clear(mind.takes)
					local here = {}
					pieces(mind, function(x, z, h, seg)
						assert(x == x and z == z and h == h, "nowhere")
						assert(x * x + z * z >= (Kind.Far - 1) ^ 2, "it runs past the capsule")
						high = math.max(high, h)
						if h < 9 then
							here[`{x // 10},{z // 10}`] = true
						end
						if seg > 1 then
							local bx, bz, bh = Kind.piece(mind, seg - 1)
							assert((x - bx) ^ 2 + (z - bz) ^ 2 + (h - bh) ^ 2 < (Huge.Long.gap + 0.2) ^ 2, "it comes apart")
						end
					end)
					for key in lies do
						lies[key] = if here[key] then lies[key] else nil
					end
					for key in here do
						lies[key] = lies[key] or now
						shut = math.max(shut, now - lies[key])
					end
				end)
				assert(quiet.hits == 0, "hurt at the capsule")
				assert(#(map.plan.homes or {}) == 0 or T.count(gone) < #map.plan.homes, "all houses are gone")
				assert((stats.March or 0) > 60, `only {stats.March} rings`)
				seen += T.count(been) / 2
				longest = math.max(longest, stats.longest)
			end
			assert(seen >= 5, `only {seen} of 9 parts`)
			assert(longest <= 45, `{longest} s in one mood`)
			assert(shut <= 32, `it lies in the same place for {shut} s`)
			return `{seen} of 9 parts, {math.round(high)} studs up, {houses} houses down, nowhere longer than {math.round(shut)} s`
		end)
	end
	local function side(mind: any, one: any): any -- the nearest lace that is still loose
		local best, near = nil :: any, math.huge
		for i, lace in mind.laces do
			local at: any = Kind.shoe(mind, lace.seg, lace.side)
			if not lace.tied and Common.far(at, one) < near then
				best, near = { x = at.x, z = at.z, i = i }, Common.far(at, one)
			end
		end
		return best
	end
	for _, id in { "Desert", "City", "Forest", "Beach", "Backrooms", "Supermarket" } do
		test(`{id}: it runs over whoever does not look, and three laces are its end`, function()
			local hits, trips, tooLong, first = { careless = 0, careful = 0 }, 0, 0, 0
			for how in hits do
				for seed = 1, 4 do
					local map, random = field(id, seed % 3 + 1), Random.new(seed)
					local mind, one = Kind.new(map, seed, 4), T.start(map, random, 1)
					local world: any = { depth = 1, people = { one }, now = 0 }
					local kneels, tripped = 0, nil :: number?
					play(map, mind, world, 240, function(now)
						table.clear(mind.takes)
						if mind.trips > 0 and not tripped then
							tripped = now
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
							return
						end
						local worst = T.covers(world, one)
						if worst then -- off the way, not along it
							kneels = 0
							local ax, az = 0, 0
							for _, strike in world.live do
								local gap = Common.far(strike, one)
								if strike.hurts > 0 and not strike.gone and gap < strike.radius + 6 then
									ax += (one.x - strike.x) / math.max(0.3, gap) ^ 2
									az += (one.z - strike.z) / math.max(0.3, gap) ^ 2
								end
							end
							T.go(one, map, math.atan2(ax, az), 16)
							return
						end
						local lace = if mind.mode == "Rest" then side(mind, one) else nil
						if lace then
							if Common.far(lace, one) < 6 then
								T.go(one, map, nil, 0)
								kneels += 0.1
								if kneels > 0.8 then
									kneels = 0
									Kind.tie(mind, now, lace.i)
								end
							else
								T.towards(one, map, lace, now, 16)
							end
						else
							T.go(one, map, nil, 0)
						end
					end)
					hits[how] += one.hits / 4
					if how == "careful" and tripped then
						trips += 1
						first += tripped
					end
				end
			end
			assert(trips >= 3, `only {trips} of 4 tripped it`)
			assert(hits.careful <= 1.5, `{hits.careful} hits for somebody who knows the trick`)
			assert(hits.careless >= 1 and hits.careless <= 12, `{hits.careless} hits in 240 s`)
			return `{math.round(hits.careless * 10) / 10} hits in 240 s without a care, {math.round(hits.careful * 10) / 10} with the trick, in a knot in {trips} of 4, after {math.round(first / math.max(1, trips))} s`
		end)
	end
	local function ready(seed: number, until_: string): (any, (number) -> number, any)
		local map = field("Desert", 1)
		local mind, one = Kind.new(map, seed, 0), person(1, 0, map.far * 0.55)
		local clock, world = 1, { depth = 1, people = { one } } :: any
		local function run(seconds: number): number
			for _ = 1, math.round(seconds * 10) do
				clock += 0.1
				world.now = clock
				Kind.step(mind, world)
			end
			return clock
		end
		for _ = 1, 900 do
			run(0.1)
			if mind.mode == until_ then
				return mind, run, one
			end
		end
		error(`it never comes to {until_}`)
	end
	test("three laces, each only once, and it lies there for a while", function()
		local mind, run = ready(1, "Rest")
		assert(#mind.laces == 3, `{#mind.laces} laces`)
		local clock = run(0.1)
		assert(not Kind.tie(mind, clock, 9), "a shoe it does not have")
		assert(Kind.tie(mind, clock, 1) == 2 and not Kind.tie(mind, clock, 1) and Kind.tie(mind, clock, 2) == 1, "it does not count")
		table.clear(mind.strikes)
		assert(Kind.tie(mind, clock, 3) == 0 and mind.mode == "Trip" and #mind.strikes >= 4, `{mind.mode}, {#mind.strikes} rings`)
		for _, one in mind.strikes do
			assert(one.lands - clock >= 2, "no time to get away")
		end
		table.clear(mind.strikes)
		run(Huge.Long.trip + 1)
		local x, z = mind.x, mind.z
		run(Huge.Long.knot - 2)
		assert(mind.mode == "Knot" and mind.x == x and mind.z == z and #mind.strikes == 0, "it does something in its knot")
		run(2)
		assert(mind.mode == "Run" and mind.ties == 0 and #mind.strikes >= 4, "tied for ever")
		return nil
	end)
	test("what was tied stays tied until the next rest", function()
		local mind, run = ready(2, "Rest")
		Kind.tie(mind, run(0.1), 1)
		run(Kind.Rest + 3)
		assert(mind.mode == "Run" and mind.ties == 1 and #mind.laces == 0, `{mind.mode}, {mind.ties}`)
		assert(not Kind.tie(mind, run(0.1), 1), "tied while it runs")
		for _ = 1, 600 do
			if mind.mode == "Rest" then
				break
			end
			run(0.1)
		end
		Kind.tie(mind, run(0.1), 1)
		assert(Kind.tie(mind, run(0.1), 2) == 0, "three in all are enough")
		return nil
	end)
	test("it goes around somebody and leaves a way out", function()
		local around, least = 0, math.huge
		for seed = 1, 6 do
			local mind, _, one = ready(seed, "Rest")
			local near, ways = 0, {}
			for seg = 1, Huge.Long.pieces do
				local x, z = Kind.piece(mind, seg)
				local gap = Common.far({ x = x, z = z }, one)
				assert(gap > 12, "it lies on top of them")
				if gap < 26 then
					near += 1
					table.insert(ways, math.atan2(x - one.x, z - one.z))
				end
			end
			if near >= 9 then
				around += 1
				table.sort(ways)
				local wide = ways[1] + math.pi * 2 - ways[#ways]
				for i = 2, #ways do
					wide = math.max(wide, ways[i] - ways[i - 1])
				end
				wide = wide * Kind.Coil - Huge.Long.wide
				assert(wide > 6, `a way out of {wide} studs`)
				least = math.min(least, wide)
			end
		end
		assert(around >= 3, `only {around} of 6 times around somebody`)
		return `{around} of 6 times around somebody, the way out is {math.round(least)} studs wide or more`
	end)
	test("a stamp on its toes, and the numbers leave time to walk away", function()
		local mind, run = ready(1, "Rest")
		local x, z = Kind.piece(mind, 5)
		local now = run(0.1)
		assert(Kind.flinch(mind, now, x, z, 8, 2) and mind.tapAt >= now + 3, "it did not mind")
		assert(not Kind.flinch(mind, now, x, z, 8, 2), "twice at once")
		assert((Kind.Radius + 1) / 16 < 1.2 and 8.5 / 16 < Huge.Long.trip, "too quick")
		return nil
	end)
end
