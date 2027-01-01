--!strict
-- The hungry plant: does it get everywhere, does it see only what it should, and can it be put to sleep by hand or by switching off a torch?
local now_: number
return function(T: any)
	local test, play, field, person, Kind, Common, Huge = T.test, T.play, T.field, T.person, T.Kind, T.Common, T.Huge
	for _, id in T.open do
		test(`{id}: it grows through the whole map, and leaves the capsule alone`, function()
			local seen, most, squeezed = 0, 0, 0
			for seed = 1, 2 do
				local map, been = field(id, seed), {}
				local mind, quiet = Kind.new(map, seed, 6), person(1, 0, 24)
				local stats = play(map, mind, { depth = 1, people = { quiet }, now = 0, stands = function()
					return true
				end }, 300, function() end)
				assert(quiet.hits == 0, "hurt at the capsule")
				assert(Common.far(mind, { x = 0, z = 0 }) >= Kind.Far - 1, "the pot stands beside the capsule")
				for _, vine in mind.vines do
					T.parts(map, been, vine.x, vine.z)
					assert(Common.clear(vine.x, vine.z, 9), "a vine beside the capsule")
					assert(Common.stand(map, vine.x, vine.z), "a vine where nobody can get")
				end
				most = math.max(most, #mind.vines)
				assert(#mind.vines <= Kind.Most, "too many")
				seen += T.count(been) / 2
				squeezed += stats.Squeeze or 0
			end
			assert(seen >= (if id == "Beach" then 5 else 6), `only {seen} of 9 parts`) -- the sea takes its share of the beach
			return `{most} pieces in {seen} of 9 parts, {squeezed} houses squeezed`
		end)
	end
	for _, id in { "Desert", "City", "Forest", "Backrooms", "Supermarket" } do
		test(`{id}: walking past flowers gets you grabbed, sneaking up and closing them does not`, function()
			local hits, droops, caught = { careless = 0, careful = 0 }, 0, 0
			for how in hits do
				for seed = 1, 5 do
					local map, random = field(id, seed % 3 + 1), Random.new(seed)
					local mind, one = Kind.new(map, seed, 4), T.start(map, random, 1)
					local world: any = { depth = 1, people = { one }, now = 0 }
					play(map, mind, world, 240, function(now)
						table.clear(mind.tosses)
						local strike = T.covers(world, one)
						if how == "careless" then
							if one.turnAt == nil or now >= one.turnAt then
								one.to = Common.somewhere(map, {}, now, random, one, 40, 10) -- here and there, as somebody does who looks for something
								one.turnAt = now + 14
							end
							if one.to then
								T.towards(one, map, one.to, now, 16)
							else
								T.wander(one, map, random, now, 16)
							end
						elseif strike then
							T.go(one, map, T.out(one, strike), 16)
						elseif mind.droops > 0 then
							T.go(one, map, nil, 0)
						else -- to the next flower that is awake, slowly once it could see
							local best, near = nil :: any, math.huge
							for _, vine in mind.vines do
								if vine.flower and now >= vine.asleep and Common.far(vine, one) < near and Common.far(vine, mind) > Kind.Reach + 6 then
									best, near = vine, Common.far(vine, one)
								end
							end
							if best and near < 8 then
								Kind.cover(mind, now, best.id)
							elseif best then
								T.towards(one, map, best, now, if near < 24 then 8 else 16)
							else
								T.go(one, map, nil, 0)
							end
						end
					end)
					hits[how] += one.hits / 5
					droops += if how == "careful" and mind.droops > 0 then 1 else 0
				end
			end
			assert(droops >= 4, `only {droops} of 5 got it to sleep`)
			assert(hits.careful <= 1, `{hits.careful} hits for somebody who knows the trick`)
			assert(hits.careless >= 1, `{hits.careless} hits in 240 s`)
			return `{math.round(hits.careless * 10) / 10} hits in 240 s without a care, {math.round(hits.careful * 10) / 10} with the trick, asleep in {droops} of 5`
		end)
	end
	test("in the dark only a torch wakes it", function()
		for _, lamp in { true, false } do
			local map, random = field("Desert", 1), Random.new(2)
			local mind, one = Kind.new(map, 1, 1), person(1, 0, 60)
			local stats = play(map, mind, { depth = 1, people = { one }, now = 0, dark = true }, 200, function(now)
				one.lamp, one.face = lamp, math.atan2(one.vx, one.vz)
				table.clear(mind.tosses)
				if #mind.vines > 12 then
					local vine = mind.vines[(now // 8) % #mind.vines + 1]
					one.x, one.z = vine.x + 5, vine.z
				end
				one.vx = 12
				_ = random
			end)
			assert((stats.Snatch ~= nil) == lamp, `torch {lamp}: {stats.Snatch}`)
			assert(lamp or not stats.Snap, "it snaps at somebody it cannot see")
		end
		return nil
	end)
	test("whoever it has is let go soon, sooner when they kick or the flower is closed, and never kept when somebody leaves", function()
		local map = field("Desert", 1)
		local mind, one = Kind.new(map, 1, 1), person(1, 0, 24)
		local function ready(): any
			for _, vine in mind.vines do
				if vine.flower and now_ and vine.asleep <= now_ and vine.holds == nil then
					return vine
				end
			end
			return nil
		end
		play(map, mind, { depth = 1, people = { one }, now = 0 }, 60, function() end)
		local clock = 60
		local function run(seconds: number, left: number?)
			for _ = 1, seconds * 10 do
				clock += 0.1
				Kind.step(mind, { now = clock, depth = 1, people = { one }, left = left })
				table.clear(mind.strikes)
			end
		end
		now_ = clock
		local vine = ready()
		assert(vine and Kind.grab(mind, clock, 1, vine.x, vine.z) == vine, "no grip")
		run(Kind.Dangle - 1)
		assert(#mind.tosses == 0 and vine.holds == 1, "too early")
		run(1.5)
		assert(#mind.tosses == 1 and vine.holds == nil and Common.stand(map, mind.tosses[1].x, mind.tosses[1].z), "not let go")
		table.clear(mind.tosses)
		Kind.grab(mind, clock, 1, vine.x, vine.z)
		Kind.free(mind, clock, 1)
		assert(#mind.tosses == 1, "kicking does nothing")
		table.clear(mind.tosses)
		local held = Kind.grab(mind, clock, 1, vine.x, vine.z)
		assert(Kind.cover(mind, clock, held.id) == 1 and #mind.tosses == 1, "closing it does nothing")
		assert(Kind.cover(mind, clock, held.id) == nil, "twice")
		table.clear(mind.tosses)
		held.asleep = 0
		held = Kind.grab(mind, clock, 2, vine.x, vine.z)
		run(0.2)
		assert(held.holds == nil and #mind.tosses == 0, "it holds somebody who is gone")
		assert(Kind.grab(mind, clock, 1, vine.x, vine.z, 8) == nil, "at the last moment")
		held = Kind.grab(mind, clock, 1, vine.x, vine.z)
		run(0.2, 5)
		assert(held.holds == nil and #mind.tosses == 1, "kept when the doors shut")
		table.clear(mind.tosses)
		held = Kind.grab(mind, clock, 1, vine.x, vine.z)
		assert(Kind.flinch(mind, clock, held.x, held.z, 8, 2) and #mind.tosses == 1, "a stamp does nothing")
		return nil
	end)
	test("it wakes up again, smaller, and goes on growing", function()
		local map = field("Farm", 1)
		local mind = Kind.new(map, 1, 1)
		play(map, mind, { depth = 1, people = {}, now = 0 }, 150, function() end)
		local before, clock = #mind.vines, 150
		for _, vine in table.clone(mind.vines) do
			if mind.mode ~= "Droop" and vine.flower then
				Kind.cover(mind, clock, vine.id)
			end
		end
		assert(mind.mode == "Droop" and mind.closed == Huge.Plant.need, `{mind.closed} closed`)
		for _ = 1, (Huge.Plant.droop + 1) * 10 do
			clock += 0.1
			Kind.step(mind, { now = clock, depth = 1, people = {} })
			assert(#mind.strikes == 0 or mind.mode == "Awake", "it does something in its sleep")
			table.clear(mind.strikes)
		end
		assert(mind.mode == "Awake" and #mind.vines < before, "still asleep")
		local ids = {}
		for _, vine in mind.vines do
			ids[vine.id] = true
		end
		for _, vine in mind.vines do
			assert(vine.up == nil or ids[vine.up], "a piece that hangs on nothing")
		end
		for _ = 1, 600 do
			clock += 0.1
			Kind.step(mind, { now = clock, depth = 1, people = {} })
		end
		assert(#mind.vines > Kind.Most // 2 + 5, "it does not grow back")
		return nil
	end)
end
