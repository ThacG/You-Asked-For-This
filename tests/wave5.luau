--!strict
-- Wave five: the octopus, the frog and grandma, the potato, egg, unicorn, teddy and toy car, earthquake, gold and dance. Pure rules,
-- the monsters on a real map without parts. What the server does with them is in wave5-server.
return function(Layout: any, creatures: any, shared: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and #failed < 30 then
			table.insert(failed, rule)
		end
	end
	local DT = 1 / 20
	local Hunter, Kinds = require(creatures.Hunter) :: any, require(creatures.Kinds) :: any
	local Brain, Grid, Stimuli = require(creatures.Brain) :: any, require(creatures.Grid) :: any, require(creatures.Stimuli) :: any
	local Toys, Tricks, Problems = shared.Toys, shared.Tricks, shared.Problems

	local function stage(name: string, seed: number): any
		local plan = Layout.plan(seed)
		local row = Kinds.List[name]
		local floor = Hunter.floor(Layout, plan, row.body)
		local rooms = {}
		for _, room in plan.rooms do
			local id = room.wide and Grid.nearest(floor, room.box.x, room.box.z)
			local at = if id then Grid.at(floor, id) else nil
			if at and Brain.away(at, { x = 0, z = 0 }) > 50 then
				table.insert(rooms, at)
			end
		end
		local start = rooms[seed % #rooms + 1]
		local mind = Hunter.new(name, start.x, start.z, seed)
		mind.kind = row
		local world = { floor = floor, now = 0, people = {} :: { any }, noises = Stimuli.new(), crew = 1, depth = 1, food = {}, hides = {}, spots = rooms, rooms = rooms, lures = {} }
		return { mind = mind, world = world, floor = floor, rooms = rooms, events = {} :: { any }, frames = 0 }
	end
	local function ahead(s: any, far: number): any
		local best, most = 0, -1
		for i = 0, 31 do
			local turn = i * math.pi / 16
			local free = 0
			while free < 60 and Grid.open(s.floor, s.mind.x + math.sin(turn) * (free + 1), s.mind.z + math.cos(turn) * (free + 1)) do
				free += 1
			end
			if free > most then
				best, most = turn, free
			end
		end
		s.mind.yaw = best
		local person = { id = 1, x = s.mind.x + math.sin(best) * math.min(far, most), z = s.mind.z + math.cos(best) * math.min(far, most), speed = 0, crouched = false, high = 0 }
		table.insert(s.world.people, person)
		return person
	end
	local function play(s: any, seconds: number, each: (() -> ())?)
		for _ = 1, math.round(seconds / DT) do
			s.frames += 1
			s.world.now += DT
			if each then
				each()
			end
			if s.frames % 4 == 0 then
				Hunter.think(s.mind, s.world)
			end
			Hunter.move(s.mind, s.world, DT)
			for _, event in s.mind.events do
				table.insert(s.events, event)
			end
			table.clear(s.mind.events)
		end
	end
	local function count(s: any, what: string): number
		local n = 0
		for _, event in s.events do
			n += if event[1] == what then 1 else 0
		end
		return n
	end

	local function octopus()
		for seed = 1, 6 do
			local s = stage("Octopus", seed)
			local person = ahead(s, 20)
			play(s, 4)
			check(`octopus {seed}: empty hands are left alone`, count(s, "Steal") == 0)
			person.holds = true
			play(s, 3)
			check(`octopus {seed}: it takes what you carry`, count(s, "Steal") == 1)
			check(`octopus {seed}: it never hits`, count(s, "Hit") == 0)
			s.mind.arms = Kinds.Octopus.arms
			table.clear(s.events)
			play(s, 12)
			check(`octopus {seed}: with full arms it only watches`, count(s, "Steal") == 0)
			Stimuli.add(s.world.noises, s.world.now, "Clatter", s.mind.x + 3, s.mind.z, 90)
			play(s, 1)
			check(`octopus {seed}: a loud noise makes it drop everything and move`, count(s, "DropAll") == 1 and s.mind.arms == 0 and s.mind.mode == "Move")
		end
		check("26 studs, six arms", Kinds.List.Octopus.attack.reach == 26 and Kinds.Octopus.arms == 6)
	end

	local function frog()
		local hit, smashed = 0, 0
		for seed = 1, 10 do
			local s = stage("Frog", seed)
			local person = ahead(s, 16)
			if not Grid.sees(s.floor, s.mind, person) then
				continue
			end
			local began: number?, out: number?
			play(s, 3, function()
				if s.mind.mode == "Windup" and not began then
					began = s.world.now
				end
				if not out and (count(s, "Hit") > 0 or count(s, "Tongue") > 0) then
					out = s.world.now
				end
			end)
			if began and out then
				check(`frog {seed}: cheeks first`, out - began >= 0.95)
			end
			hit += count(s, "Hit")
			local t = stage("Frog", seed)
			local hider = ahead(t, 16)
			t.mind.mode, t.mind.since, t.mind.dx, t.mind.dz = "Windup", -5, math.sin(t.mind.yaw), math.cos(t.mind.yaw)
			local open = Grid.open
			Grid.open = function(floor: any, x: number, z: number): boolean -- something stands half way
				local far = math.sqrt((x - t.mind.x) ^ 2 + (z - t.mind.z) ^ 2)
				return (far < 7 or far > 9) and open(floor, x, z)
			end
			Hunter.move(t.mind, t.world, DT)
			Grid.open = open
			for _, event in t.mind.events do
				smashed += if event[1] == "Tongue" then 1 else 0
				check(`frog {seed}: furniture takes the tongue for you`, event[1] ~= "Hit" or Brain.away(hider, t.mind) < 8)
			end
		end
		check("the tongue lands often enough", hit >= 6)
		check("and takes furniture that is in the way", smashed >= 8)
		check("24 studs, double in water", Kinds.List.Frog.attack.reach == 24 and Kinds.Tongue.wet == 2)
	end

	local function grandma()
		for seed = 1, 6 do
			local s = stage("Grandma", seed)
			local person = ahead(s, 6)
			play(s, 90)
			check(`grandma {seed}: ignored three times, the handbag`, count(s, "Hit") >= 1)
			check(`grandma {seed}: she asks first`, count(s, "Ask") >= 3)

			local a = stage("Grandma", seed)
			local helper = ahead(a, 6)
			local Granny = require(creatures.Granny) :: any
			play(a, 1)
			a.mind.mode = "Follow"
			check(`grandma {seed}: no arm unless she asks`, not Granny.asking(a.mind) and not Granny.take(a.mind, 1, a.world.now))
			a.mind.mode = "Ask"
			check(`grandma {seed}: she takes an arm`, Granny.asking(a.mind) and Granny.take(a.mind, 1, a.world.now))
			play(a, 30, function() -- walking about, always beside her
				helper.x, helper.z = a.mind.x + math.sin(a.world.now) * 4, a.mind.z + math.cos(a.world.now) * 4
			end)
			check(`grandma {seed}: in the end she sits down`, count(a, "Seated") == 1 and count(a, "Hit") == 0)
			check(`grandma {seed}: and not on your arm again while she knits`, not Granny.take(a.mind, 1, a.world.now))
			person.x = person.x
		end
		check("60 seconds, 25 health, three times", Kinds.Granny.knits == 60 and Kinds.Granny.heals == 25 and Kinds.Granny.patience == 3)
	end

	local function potato()
		local state = Toys.potato()
		check("seven seconds", Toys.heat(state, 6.9, 1, {}) == nil and Toys.heat(state, 0.2, 1, {}) == "Drop")
		check("it has to cool", state.cool == 4)
		Toys.heat(state, 3, nil, {})
		check("not cool after three", state.cool > 0)
		Toys.heat(state, 1.1, nil, {})
		check("cool after four", state.cool == 0)
		Toys.heat(state, 1, 1, {})
		Toys.heat(state, 5, nil, { warm = true })
		check("fire keeps it hot", state.cool == 4)
		Toys.heat(state, 0.1, nil, { wet = true })
		check("water cools it at once", state.cool == 0)
		check("somebody else starts from nothing", Toys.heat(state, 6, 1, {}) == nil and Toys.heat(state, 6, 2, {}) == nil)
	end

	local function egg()
		local state = Toys.egg()
		check("one crack", Toys.knock(state) == "Cracked" and state.cracks == 1)
		check("not twice from one knock", Toys.knock(state) == nil)
		Toys.nurse(state, 2, false)
		check("two", Toys.knock(state) == "Cracked")
		Toys.nurse(state, 2, false)
		check("the third scrambles, and the next one is whole", Toys.knock(state) == "Scrambled" and state.cracks == 0)
		check("90 careful seconds hatch it", Toys.nurse(state, 89, true) == nil and Toys.nurse(state, 1.1, true) == "Hatched")
		check("a chick does not crack", Toys.knock(state) == nil)
	end

	local function others()
		local teddy = Toys.teddy()
		check("quiet in arms", not Toys.cry(teddy, 60, true))
		check("quiet for 5 seconds", not Toys.cry(teddy, 4.9, false))
		check("then it cries", Toys.cry(teddy, 0.2, false))
		check("not all the time", not Toys.cry(teddy, 1, false))
		check("heard 90 studs away", Tricks.List.Teddy.loud == 90)
		check("it trusts empty hands that walk", Toys.trusts(false, false) and not Toys.trusts(true, false) and not Toys.trusts(false, true))
	end

	local function car()
		local floor = Hunter.floor(Layout, Layout.plan(3), 2.5)
		local lap = { { x = 0, z = 60 }, { x = 40, z = 60 }, { x = 40, z = 100 }, { x = 0, z = 100 } }
		local car = Toys.car(lap)
		local honks = 0
		for i = 1, 200 do
			honks += if Toys.drive(car, {}, i * DT, DT) == "Honk" then 1 else 0
		end
		check("it honks before corners", honks >= 3)
		check("faster than a sprint", Tricks.List.ToyCar.speed > 21)
		local c = Toys.car(lap)
		check("somebody in the way turns it", Toys.drive(c, { { x = 4, z = 60 } }, 1, DT) == "Turn" and c.way == -1)
		local both = Toys.car(lap)
		both.x = 20
		check("two at both ends have it", Toys.drive(both, { { x = 24, z = 60 }, { x = 14, z = 60 } }, 1, DT) == "Stuck" and both.stopped > 0)
		local alone = Toys.car(lap)
		local had = false
		for i = 1, 3 do
			alone.x, alone.z, alone.way, alone.at = 20, 60, 1, 2
			had = Toys.drive(alone, { { x = 24, z = 60 } }, i, DT) == "Dizzy"
		end
		check("alone: turned three times it is dizzy", had and alone.stopped >= 3)
		local wound = Toys.car(lap)
		local stops = false
		for i = 1, 41 * 20 do
			stops = stops or Toys.drive(wound, {}, i * DT, DT) == "Unwound"
		end
		check("its spring runs down", stops)
		check("a lap over real ground", #Toys.lap(floor, { { x = 0, z = 40 }, { x = 30, z = 90 }, { x = -30, z = 90 } }) > 2)
	end

	local function home()
		check("thrown only by the own drop", Toys.throws("Heat", true) and not Toys.throws("Heat", nil) and not Toys.throws("Comfort", true))
		check("a new body is not the leader", Toys.same("a", "a", 100) and not Toys.same("a", "b", 100) and not Toys.same("a", "a", 0))
		for seed = 1, 6 do
			local floor = Hunter.floor(Layout, Layout.plan(seed), 2.5)
			local far = stage("Grandma", seed).mind
			local led, walls, inside, at = Toys.led(far.x, far.z), 0, false, ""
			for i = 1, 1200 do
				Toys.home(led, floor, { x = 0, z = -14 }, 15, i * DT, DT)
				walls += if led.z > 4 and not Grid.open(floor, led.x, led.z) then 1 else 0
				if at == "" and walls > 0 then at = `{i} {led.x},{led.z} {led.step}/{#led.way} from {far.x},{far.z} walls`; end
				inside = inside or led.z < -3
			end
			check(`the way home {seed}: round the walls, not through them {at} {walls}`, walls <= 4) -- a path may clip the rounded edge of a cell, a wall is dozens of steps
			check(`the way home {seed}: and in through the door`, inside)
		end
	end

	-- Every place, open and indoors: the car has a lap worth the name.
	local function laps()
		for id, places in shared.Places do
			for seed = 1, 5 do
				local plan = places.plan(seed)
				local floor = Grid.new(places, plan, shared.Rolling.Body)
				local lap = Toys.route(floor, plan.chicken, plan.loot)
				local open = true
				for _, point in lap do
					open = open and Grid.open(floor, point.x, point.z)
				end
				check(`{id} {seed}: a lap of {math.floor(Toys.length(lap))} studs`, open and Toys.length(lap) >= 120)
				local car = Toys.car(lap)
				Toys.place(car, plan.chicken.x, plan.chicken.z)
				local driven = 0
				for i = 1, 40 do
					local x, z = car.x, car.z
					Toys.drive(car, {}, i * DT, DT)
					driven += Brain.away(car, { x = x, z = z })
				end
				check(`{id} {seed}: and it drives`, driven > 30)
			end
		end
		local nest = Toys.furthest({ { x = 1, z = 40 }, { x = -90, z = 200 }, { x = 3, z = 90 } })
		check("the next egg waits far off", nest and nest.z == 200)
	end

	local function problems()
		local function walls(across: boolean): (number, number) -> boolean
			return function(x: number, z: number): boolean
				return if across then math.abs(x) < 4 else math.abs(x) < 4 and math.abs(z) < 4
			end
		end
		check("a doorway has walls on two sides and a way through", Problems.doorway(walls(true), 0, 0))
		check("a small room is not one", not Problems.doorway(walls(false), 0, 0))
		check("nor is open ground", not Problems.doorway(function()
			return true
		end, 0, 0))
		local quake, dance = Problems.Kinds.Earthquake.wave, Problems.Kinds.Dance.wave
		check("45, 3 and 5 seconds", quake.every == 45 and quake.warn == 3 and quake.lasts == 5)
		check("a song of 9 about every 40", dance.every == 40 and dance.lasts == 9)
		check("gold is worth half more", Problems.Golden.more == 1.5 and Problems.Golden.statue == 4)
	end

	local function words()
		for blank, list in {
			Monster = { octopus = "Octopus", squid = "Octopus", kraken = "Octopus", tentacle = "Octopus", frog = "Frog", toad = "Frog", tadpole = "Frog", grandma = "Grandma", granny = "Grandma", nana = "Grandma", oldlady = "Grandma", grandpa = "Grandma" },
			Target = { potato = "Potato", chips = "Potato", fries = "Potato", spud = "Potato", egg = "NestEgg", easteregg = "NestEgg", omelette = "NestEgg", unicorn = "Unicorn", pony = "Unicorn", magicalhorse = "Unicorn", teddy = "Teddy", teddybear = "Teddy", plushie = "Teddy", doll = "Teddy", stuffedanimal = "Teddy", car = "ToyCar", toycar = "ToyCar", vehicle = "ToyCar", truck = "ToyCar", race = "ToyCar" },
			Twist = { earthquake = "Earthquake", quake = "Earthquake", shaking = "Earthquake", gold = "Gold", golden = "Gold", midas = "Gold", dance = "Dance", disco = "Dance", dancing = "Dance", partymusic = "Dance" },
		} do
			for word, id in list do
				check(`{word} is {id}`, shared.Blanks.match(blank, word) == id)
			end
		end
		local monsters = {}
		for id in shared.Fit.Rows.Monsters do
			table.insert(monsters, id)
		end
		for _, list in { shared.Contract.targets, shared.Contract.places, monsters } do
			for _, id in list do
				check(`{id} is shown with a name`, not string.find(id, "%l%u") or shared.RunText.name(id) ~= id)
			end
		end
		for _, id in shared.Contract.twists do
			check(`{id} is shown with a name`, not string.find(id, "%l%u") or shared.RunText.Twists[id] and shared.RunText.Twists[id].name ~= nil)
		end
		for _, id in { "Octopus", "Frog", "Grandma" } do
			check(`{id} is told how to beat`, shared.RunText.MonsterTips[id] and shared.Fit.Rows.Monsters[id] and Kinds.List[id])
		end
		for _, id in { "Potato", "NestEgg", "Unicorn", "Teddy", "ToyCar" } do
			check(`{id} is a whole thing`, table.find(shared.Contract.targets, id) and Tricks.List[id] and shared.RunText.TargetTips[id] and shared.Fit.Rows.Targets[id] and require(creatures.Pets)[id])
		end
		for _, id in { "Earthquake", "Gold", "Dance" } do
			check(`{id} is a problem`, table.find(shared.Contract.twists, id) and shared.RunText.Twists[id] and Problems.Kinds[id] and shared.Fit.Rows.Problems[id])
		end
	end

	for _, test in { octopus, frog, grandma, potato, egg, others, car, laps, home, problems, words } do
		test()
	end
	return (if #failed > 0 then "FAILED " .. table.concat(failed, "\nFAILED ") .. "\n" else "") .. `{checks - #failed} passed, {#failed} failed`
end
