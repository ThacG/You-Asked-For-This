--!strict
-- Wave six: the crocodile, Santa and the rats. Pure rules, the monsters on a real map without parts. What the server does with them is
-- in wave6-server.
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
	local Santa = require(creatures.Santa) :: any

	local function stage(name: string, seed: number): any
		local plan = Layout.plan(seed)
		local row = Kinds.List[name]
		local floor = Hunter.floor(Layout, plan, row.body)
		local rooms = {}
		for _, room in plan.rooms do
			local id = room.wide and Grid.nearest(floor, room.box.x, room.box.z)
			local at = if id then Grid.at(floor, id) else nil
			if at and Brain.away(at, { x = 0, z = 0 }) > 60 then
				table.insert(rooms, at)
			end
		end
		local start = rooms[seed % #rooms + 1]
		local mind = Hunter.new(name, start.x, start.z, seed)
		mind.kind = row
		local world = { floor = floor, now = 0, people = {} :: { any }, noises = Stimuli.new(), crew = 1, depth = 1, food = {}, hides = {}, spots = rooms, rooms = rooms, lures = {} } :: any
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
		local person = { id = #s.world.people + 1, x = s.mind.x + math.sin(best) * math.min(far, most), z = s.mind.z + math.cos(best) * math.min(far, most), speed = 0, crouched = false, high = 0, load = 0 }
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

	local function crocodile()
		for seed = 1, 6 do
			local s = stage("Crocodile", seed)
			local person = ahead(s, 8)
			local x, z = s.mind.x, s.mind.z
			play(s, 20)
			check(`crocodile {seed}: eight studs away it never moves`, count(s, "Hit") == 0 and s.mind.x == x and s.mind.z == z)
			person.x, person.z, person.high = x + (person.x - x) * 0.5, z + (person.z - z) * 0.5, 3
			play(s, 3)
			check(`crocodile {seed}: somebody jumping over it is safe`, count(s, "Hit") == 0)
			person.high = 0
			local began: number?, landed: number?
			play(s, 1.5, function()
				if s.mind.mode == "Windup" and not began then
					began = s.world.now
				end
				if count(s, "Hit") > 0 and not landed then
					landed = s.world.now
				end
			end)
			check(`crocodile {seed}: step on it and it snaps, after a warning`, began and landed and landed - began >= 0.4)
			table.remove(s.world.people, 1)
			play(s, 3)
			check(`crocodile {seed}: on land it soon lies down`, s.mind.mode == "Tired")
			play(s, 8)
			check(`crocodile {seed}: and is a log again`, s.mind.mode == "Lie")
		end
		local s = stage("Crocodile", 2)
		s.world.wet = function(x: number, z: number): boolean
			return Brain.away({ x = x, z = z }, s.rooms[1]) < 3
		end
		play(s, 1)
		check("it lies in the water when there is some", s.world.wet(s.mind.x, s.mind.z))
		check("six studs, three seconds", Kinds.Croc.near == 6 and Kinds.Croc.quick == 3)
	end

	local function santa()
		check("the fullest bag is naughty", Santa.judge(3, 3, false) == "Take" and Santa.judge(1, 3, false) == nil)
		check("empty hands get one present", Santa.judge(0, 3, false) == "Gift" and Santa.judge(0, 3, true) == nil)
		check("nobody is naughty without a thing", Santa.judge(0, 0, false) == "Gift")
		for seed = 1, 6 do
			local s = stage("Santa", seed)
			local person = ahead(s, 14)
			person.load = 2
			local began: number?, took: number?
			play(s, 8, function()
				if s.mind.mode == "Windup" and not began then
					began = s.world.now
				end
				if count(s, "Take") > 0 and not took then
					took = s.world.now
				end
			end)
			check(`santa {seed}: he looks first, then takes one thing`, began and took and took - began >= 1.4 and count(s, "Take") == 1)
			check(`santa {seed}: he never hits`, count(s, "Hit") == 0)
			person.load = 0
			person.x, person.z, s.mind.judged = s.mind.x, s.mind.z, {} -- he comes by again
			play(s, 40)
			check(`santa {seed}: a present for empty hands, only once`, count(s, "Gift") == 1)
		end
	end

	local function rats()
		for seed = 1, 6 do
			local s = stage("Rat", seed)
			local nest = s.rooms[(seed + 3) % #s.rooms + 1]
			s.world.claims, s.world.nest = {}, nest
			local prize: any = nil
			for _, room in s.rooms do
				if Brain.away(room, nest) > 25 and Brain.away(room, s.mind) < 90 then
					prize = { id = 5, x = room.x, z = room.z }
					break
				end
			end
			if not prize then
				continue
			end
			s.world.prizes = { prize }
			play(s, 40, function()
				if s.mind.haul then
					prize.x, prize.z = s.mind.x, s.mind.z
				end
			end)
			check(`rat {seed}: it carries what lies about to the nest`, count(s, "Stash") == 1 and Brain.away(prize, nest) <= Kinds.Rats.pile)
			check(`rat {seed}: and leaves it there`, s.mind.haul == nil)
			-- steps that run
			local t = stage("Rat", seed)
			t.world.claims, t.world.nest = {}, nest
			t.world.prizes = {}
			t.mind.haul = { id = 7 }
			t.world.claims[7] = t.mind
			local runner = ahead(t, 6)
			runner.speed, runner.sprints = 21, true
			play(t, 0.5)
			check(`rat {seed}: running steps scatter it and it lets go`, t.mind.mode == "Flee" and t.mind.haul == nil and t.world.claims[7] == nil)
			local u = stage("Rat", seed)
			u.world.claims, u.world.nest, u.world.prizes = {}, nest, {}
			local walker = ahead(u, 6)
			walker.speed = 0
			play(u, 0.5)
			check(`rat {seed}: quiet ones do not`, u.mind.mode ~= "Flee")
		end
		check("a crowd of twelve", Kinds.List.Rat.count(1, 1) == 12 and Kinds.List.Rat.count(4, 5) == 12)
		check("no health lost to a rat or Santa", Kinds.Hurts.Nibbled[1] == 0 and Kinds.Hurts.Listed[1] == 0)
	end

	local function words()
		for word, id in { crocodile = "Crocodile", alligator = "Crocodile", caiman = "Crocodile", santa = "Santa", santaclaus = "Santa", christmaself = "Santa", rat = "Rat", mouse = "Rat", mice = "Rat" } do
			check(`{word} is {id}`, shared.Blanks.match("Monster", word) == id)
		end
		for _, id in { "Crocodile", "Santa", "Rat" } do
			check(`{id} is told how to beat`, shared.RunText.MonsterTips[id] and shared.Fit.Rows.Monsters[id] and Kinds.List[id])
		end
	end

	local function things()
		local Toys, Tricks = shared.Toys, shared.Tricks
		local random = Random.new(4)
		for round = 1, 5 do
			local bag, good = Toys.bag(random), 0
			for _, effect in bag do
				good += if table.find(Toys.Good, effect) then 1 else 0
			end
			check(`lucky {round}: six surprises, half of them good`, #bag == 6 and good == 3)
		end
		check("every 25 seconds", Tricks.List.LuckyBlock.every == 25)
		local brolly = Toys.brolly()
		check("it opens", Toys.toggle(brolly, 1) and brolly.open)
		check("not twice at once", not Toys.toggle(brolly, 1.1) and brolly.open)
		check("and closes", Toys.toggle(brolly, 2) and not brolly.open)
		local star, outs, falls = Toys.star(), {} :: { number }, {} :: { number }
		for i = 1, 1200 do
			local what = Toys.shine(star, 0.1, false)
			if what then
				table.insert(if what == "Out" then outs else falls, i / 10)
			end
		end
		check("a star goes out after 40 seconds", math.abs(outs[1] - 40) < 0.5)
		check("and a new one falls every 60", math.abs(falls[1] - 60) < 0.5 and math.abs(falls[2] - 120) < 0.5)
		local held = Toys.star()
		local odd = false
		for _ = 1, 2000 do
			odd = odd or Toys.shine(held, 0.1, true) ~= nil
		end
		check("held, it neither goes out nor moves", not odd and not held.out)
		local crown = Toys.crown()
		local fell: number?
		for i = 1, 400 do
			if not fell and Toys.reign(crown, 0.1, "Ann", i / 10) == "Fall" then
				fell = i / 10
			end
		end
		check("30 seconds on one head", fell and math.abs(fell - 30) < 0.5)
		local sly, falls_ = Toys.crown(), 0
		for i = 1, 3000 do -- 29 seconds on the head, one on the floor
			falls_ += if Toys.reign(sly, 0.1, if i % 300 < 290 then "Ann" else nil, i / 10) == "Fall" then 1 else 0
		end
		check("a short pause on the floor does not cheat it", falls_ >= 8)
		check("then another head", not Toys.crowns(crown, "Ann", 3, fell :: number + 60) and Toys.crowns(crown, "Ben", 3, fell :: number))
		check("alone after a rest", not Toys.crowns(crown, "Ann", 0, fell :: number + 1) and Toys.crowns(crown, "Ann", 0, fell :: number + 7))
		for word, id in { luckyblock = "LuckyBlock", mysterybox = "LuckyBlock", surprise = "LuckyBlock", umbrella = "Umbrella", parasol = "Umbrella", parachute = "Umbrella", star = "Star", shootingstar = "Star", wish = "Star", sun = "Star", crown = "Crown", king = "Crown", queen = "Crown", princess = "Crown" } do
			check(`{word} is {id}`, shared.Blanks.match("Target", word) == id)
		end
		for _, id in { "LuckyBlock", "Umbrella", "Star", "Crown" } do
			check(`{id} is a whole thing`, table.find(shared.Contract.targets, id) and Tricks.List[id] and shared.RunText.TargetTips[id] and shared.Fit.Rows.Targets[id] and require(creatures.Pets)[id])
		end
	end

	local function problems()
		local Problems = shared.Problems
		local lag = Problems.Kinds.Lag.wave
		check("every 35 seconds, 4 seconds back", lag.every == 35 and Problems.Lag.back == 4 and lag.warn == 1)
		local list: { any } = {}
		for i = 0, 100 do
			Problems.remember(list, i / 10, i / 10)
		end
		local then_ = Problems.recall(list, 10 - 4)
		check("where it was four seconds ago", then_ and then_ <= 6 and then_ > 5.6)
		check("nothing older is kept", #list <= 32 and Problems.recall(list, 1) == nil)
		for seed = 1, 4 do
			local greens, step, since, last = {} :: { number }, "Calm", 0, 0
			while since < 200 do
				since += 0.1
				local now = Problems.wave("TrafficLight", seed, since)
				if now.step ~= step then
					if step == "Calm" then
						table.insert(greens, since - last)
					elseif step == "Warn" then
						check(`light {seed}: red after yellow`, now.step == "On")
					else
						last = since
					end
					step = now.step
				end
			end
			local fine = #greens > 5
			for _, long in greens do
				fine = fine and long > 11.8 and long < 20.3
			end
			check(`light {seed}: green for 12 to 20 seconds`, fine)
		end
		check("yellow for 2, red for 4", Problems.Kinds.TrafficLight.wave.warn == 2 and Problems.Kinds.TrafficLight.wave.lasts == 4)
		check("in front only", Problems.ahead(0, 0, 0, 1, 0, 6) and not Problems.ahead(0, 0, 0, 1, 0, -6) and not Problems.ahead(0, 0, 0, 1, 0, 30))
		for word, id in { lag = "Lag", glitch = "Lag", wifi = "Lag", loading = "Lag", trafficlight = "TrafficLight", redlight = "TrafficLight", greenlight = "TrafficLight", stop = "TrafficLight", sneeze = "Sneeze", flu = "Sneeze", cold = "Sneeze", allergy = "Sneeze", pepper = "Sneeze" } do
			check(`{word} is {id}`, shared.Blanks.match("Twist", word) == id)
		end
		for _, id in { "Lag", "TrafficLight", "Sneeze" } do
			check(`{id} is a problem`, table.find(shared.Contract.twists, id) and shared.RunText.Twists[id] and Problems.Kinds[id] and shared.Fit.Rows.Problems[id])
		end
	end

	for _, test in { crocodile, santa, rats, things, problems, words } do
		test()
	end
	return (if #failed > 0 then "FAILED " .. table.concat(failed, "\nFAILED ") .. "\n" else "") .. `{checks - #failed} passed, {#failed} failed`
end
