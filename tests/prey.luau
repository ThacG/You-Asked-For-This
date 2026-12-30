--!strict
-- Plays something that has to be caught against simple bots in generated maps, without parts or players.
-- Pass a map's Layout module, the server's Creatures folder and the kind. part: "rules" or one of the hunts, so they can run side by
-- side. "pet" is the rules and both hunts alone, for the many in Pets. class: what breaks how, from Smash.
return function(Layout: any, creatures: any, count: number?, name: string?, part: string?, class: any?): string
	local Grid, Stimuli = require(creatures.Grid) :: any, require(creatures.Stimuli) :: any
	local pets = require(creatures.Pets) :: any
	local pet = name ~= nil and pets[name] ~= nil -- one of the many, with habits of its own
	local Brain, Prey = require(creatures.Brain) :: any, if pet then pets[name] else require(creatures[name or "Chicken"]) :: any
	local cat = name == "Cat"
	local like = if Prey.Natures.Grumpy then "Grumpy" else "Greedy"
	local failed: { string } = {}
	local checks = 0
	local function check(rule: string, pass: boolean)
		checks += 1
		if not pass then
			table.insert(failed, rule)
		end
	end
	local DT = 1 / 20

	local floors: { [number]: any } = {}
	local function shop(seed: number): any
		if not floors[seed] then
			local plan = Layout.plan(seed)
			floors[seed] = { plan = plan, floor = Grid.new(Layout, plan, Prey.Body) }
		end
		return floors[seed]
	end
	local function world(seed: number, crew: number): any
		local here = shop(seed)
		local spots = {}
		for _, list in { here.plan.loot, here.plan.food, here.plan.hides } do
			for _, spot in list do
				table.insert(spots, spot)
			end
		end
		return { floor = here.floor, plan = here.plan, turn = 0, now = 0, people = {}, noises = Stimuli.new(), crew = crew, food = here.plan.food, hides = here.plan.hides, spots = spots, lures = {}, rooms = {}, toys = if class then Prey.toys and Prey.toys(here.plan, class) else nil }
	end

	local function inside(plan: any, x: number, z: number): boolean
		for _, list in { plan.walls, plan.things } do
			for _, item in list do
				if math.abs(x - item.x) < item.w / 2 + 0.7 and math.abs(z - item.z) < item.d / 2 + 0.7 then
					return true
				end
			end
		end
		return false
	end

	-- Runs one chicken. `act` moves the bots, once per step. Stops when it returns true.
	local slowest, thinking, thoughts, blocked, jumped = 0, 0, 0, 0, 0
	local where = ""
	local function play(w: any, mind: any, seconds: number, act: (number) -> boolean?): number?
		local think = 0
		while w.now < seconds do
			w.now += DT
			if act(w.now) then
				return w.now
			end
			if w.now >= think then
				think = w.now + 0.2
				Brain.footsteps(w)
				local start = os.clock()
				Prey.think(mind, w)
				local took = os.clock() - start
				slowest, thinking, thoughts = math.max(slowest, took), thinking + took, thoughts + 1
			end
			local x, z = mind.x, mind.z
			Prey.move(mind, w, DT)
			jumped += if math.sqrt((mind.x - x) ^ 2 + (mind.z - z) ^ 2) > Prey.legs(4).run * 1.06 * DT then 1 else 0
			w.turn += 1
			if w.turn % 7 == 0 and inside(w.plan, mind.x, mind.z) then
				blocked += 1
				where = `{mind.mode} at {mind.x},{mind.z} step {mind.step}/{#mind.way}`
			end
		end
		return nil
	end

	-- 1. Every nature lives alone for a while: it moves about, eats, makes noise and never stands inside anything.
	local rules = part == nil or part == "rules" or part == "pet"
	for i, nature in if rules then Prey.Order else {} do
		local w = world(i, 1)
		local plan = shop(i).plan
		local mind = Prey.new(plan.chicken.x, plan.chicken.z, i, nature)
		local far, clucks, ate, did = 0, 0, false, {} :: { [string]: boolean }
		play(w, mind, 150, function()
			far = math.max(far, Brain.away(mind, plan.chicken))
			ate = ate or mind.mode == "Eat"
			did[mind.mode] = true
			for _, event in mind.events do
				clucks += if event[1] == Prey.Says.Calm.kind or event[1] == "Purr" then 1 else 0
				did[event[1]] = true
			end
			table.clear(mind.events)
			return nil
		end)
		check(`{nature} explores`, far > 40)
		check(`{nature} eats`, ate)
		if cat then
			check(`{nature} naps`, did.Loaf)
			check(`{nature} pushes something over`, did.Knock)
		end
		check(`{nature} can be heard`, clucks >= 8)
		check(`{nature} is calm alone`, mind.mode ~= "Run" and mind.mode ~= "Tired")
	end

	-- 2. How it reacts to somebody it can see, in the open.
	local function meet(nature: string, gait: string, from: number, behind: boolean, bait: boolean?, look: number?): string
		local w = world(3, 1)
		local home = shop(3).plan.chicken
		local mind = Prey.new(home.x, home.z, 5, nature)
		mind.yaw, mind.cluckAt = 0, 99
		-- somewhere straight ahead or straight behind with a clear view
		local z = 0
		w.plan = { walls = {}, things = {} }
		w.floor = { blocked = {}, tall = {}, low = {}, step = w.floor.step, side = w.floor.side, half = w.floor.half }
		mind.x, mind.z, z = 0, 180, 180 + (if behind then -from else from)
		local speed = ({ Sprint = 21, Walk = 16, Sneak = 8, Still = 0 } :: any)[gait]
		local person = { id = 1, x = 0, z = z, speed = speed, crouched = gait == "Sneak", lookX = if look then 0 else nil, lookZ = if look then -look * math.sign(z - mind.z) else nil } -- look: 1 is a stare, -1 a back
		w.people = { person }
		if bait then
			w.lures = { { id = 7, x = 0, z = 190 } }
		end
		mind.mode, mind.until_ = "Wander", 5 -- it stands still for these five seconds
		local seen = ""
		play(w, mind, 5, function()
			local gap = person.z - mind.z
			if math.abs(gap) > 4 then
				person.z -= math.sign(gap) * speed * DT
			end
			if mind.mode == "Startle" or (mind.mode == "Eat" and mind.bait) then
				seen = mind.mode
				return true
			end
			return math.abs(gap) <= 7 and (function() seen = "caught" return true end)()
		end)
		return seen
	end
	if rules and pet then
		check("a sprint from the front scares it", meet(like, "Sprint", 60, false, nil, 1) == "Startle")
		check("a sprint from behind is heard", meet(like, "Sprint", 60, true, nil, 1) == "Startle")
		check("sneaking up from behind works", meet(like, "Sneak", 20, true, nil, 1) == "caught")
		check("standing far away does not scare it", meet(like, "Still", 30, false, nil, 0) == "")
		check("food tempts it", meet(if like == "Grumpy" then "Clingy" else like, "Still", 25, false, true, 0) == "Eat")
		if name == "Capybara" then
			check("walking up to it is fine", meet("Lazy", "Walk", 34, false, nil, 0) == "caught")
		elseif name == "Dog" then
			for i, nature in Prey.Order do
				local w = world(3, 1)
				w.plan = { walls = {}, things = {} }
				w.floor = { blocked = {}, tall = {}, low = {}, step = w.floor.step, side = w.floor.side, half = w.floor.half }
				local mind = Prey.new(0, 40, i, nature) -- with room to walk
				mind.yaw = 0
				local person = { id = 1, x = 0, z = 65, speed = 9, crouched = false, lookX = 0, lookZ = 1 }
				w.people = { person }
				local came = play(w, mind, 14, function()
					person.z += person.speed * DT
					return Brain.away(mind, person) < 8 -- an arm's length
				end)
				check(`{nature} follows whoever walks away`, came ~= nil)
			end
		end
	elseif rules and not cat then
		check("a sprint from the front scares it", meet("Greedy", "Sprint", 60, false) == "Startle")
		check("a sprint from behind is heard", meet("Greedy", "Sprint", 60, true) == "Startle")
		check("walking up to it scares it", meet("Greedy", "Walk", 40, false) == "Startle")
		check("sneaking up from behind works", meet("Greedy", "Sneak", 20, true) == "caught")
		check("sneaking up from behind works on a timid one", meet("Timid", "Sneak", 20, true) == "caught")
		check("standing far away does not scare it", meet("Greedy", "Still", 30, false) == "")
		check("food tempts it", meet("Greedy", "Still", 25, false, true) == "Eat")
	elseif rules then
		check("a sprint scares it", meet("Grumpy", "Sprint", 55, false, nil, 1) == "Startle")
		check("a sprint scares it even backwards", meet("Grumpy", "Sprint", 55, false, nil, -1) == "Startle")
		check("walking up to it with a stare scares it", meet("Grumpy", "Walk", 34, false, nil, 1) == "Startle")
		check("sneaking up from behind works", meet("Grumpy", "Sneak", 20, true, nil, 1) == "caught")
		check("sneaking up in full view does not", meet("Posh", "Sneak", 20, false, nil, 1) == "Startle")
		check("food tempts it", meet("Clingy", "Still", 25, false, true, 1) == "Eat")

		-- Turn your back on it and it comes. Turn round, and it is gone.
		for i, nature in Prey.Order do
			local w = world(3, 1)
			w.plan = { walls = {}, things = {} }
			w.floor = { blocked = {}, tall = {}, low = {}, step = w.floor.step, side = w.floor.side, half = w.floor.half }
			local mind = Prey.new(0, 180, i, nature)
			mind.yaw = 0
			local person = { id = 1, x = 0, z = 210, speed = 0, crouched = false, lookX = 0, lookZ = 1 }
			w.people = { person }
			local came = play(w, mind, 14, function()
				return Brain.away(mind, person) < Prey.Rub + 0.6
			end)
			check(`{nature} comes to a turned back`, came ~= nil)
			local grab = w.now + 1
			play(w, mind, grab, function() end)
			check(`{nature} stays long enough to be grabbed`, Brain.away(mind, person) < 7 and mind.mode ~= "Startle")
			person.lookZ = -1
			play(w, mind, w.now + 1.5, function() end)
			check(`{nature} leaves when you turn round`, mind.mode == "Startle" or mind.mode == "Run")
		end
	end

	-- 3. It cannot run for ever.
	if rules then
		local w = world(4, 1)
		local home = shop(4).plan.chicken
		local mind = Prey.new(home.x, home.z, 4, like)
		local tired, ran, path = nil, 0, 0
		play(w, mind, 40, function(now)
			w.people = { { id = 1, x = mind.x - math.sin(mind.yaw) * 12, z = mind.z - math.cos(mind.yaw) * 12, speed = 21, crouched = false } }
			ran += if mind.mode == "Run" then DT else 0
			path += mind.speed * DT
			tired = if mind.mode == "Tired" then now else nil
			return tired ~= nil
		end)
		check("it tires", tired ~= nil)
		local legs = Prey.legs(1)
		if Prey.rolls then -- it hits something long before that
			check("it is dizzy after a bump", ran < legs.stamina and mind.stamina > 0)
			legs = { run = legs.run, stamina = ran, rest = 2.2 }
		end
		check(`after about {legs.stamina} seconds`, math.abs(ran - legs.stamina) < 1.6 + legs.stamina * 0.1)
		check("and got somewhere", path > legs.run * legs.stamina * 0.45)
		local since = w.now
		play(w, mind, 60, function()
			return mind.mode ~= "Tired"
		end)
		check(`then rests about {legs.rest} seconds the first time`, math.abs(w.now - since - legs.rest) < 0.6)
	end

	-- Hoppers run over the furniture, and never sit down on top of it.
	if rules and Prey.hops and class then
		local w = world(4, 1)
		local plan = shop(4).plan
		local bare = table.clone(plan)
		bare.things = {}
		w.hop = Grid.new(Layout, bare, Prey.Body)
		local mind = Prey.new(plan.chicken.x, plan.chicken.z, 4, like)
		local over, stuck = 0, false
		local blockedBefore, jumpedBefore = blocked, jumped
		play(w, mind, 90, function()
			w.people = { { id = 1, x = mind.x - math.sin(mind.yaw) * 12, z = mind.z - math.cos(mind.yaw) * 12, speed = 21, crouched = false } }
			local top = not Grid.open(w.floor, mind.x, mind.z)
			over += if top and mind.mode == "Run" then 1 else 0
			stuck = stuck or (top and mind.mode == "Tired" and mind.speed < 0.1)
			return nil
		end)
		blocked, jumped = blockedBefore, jumpedBefore
		check("it hops over furniture", over > 3)
		check("it never rests on top of it", not stuck)
	end

	-- 4. Bots catch it. They only use what a player has: eyes, ears and legs.
	local function hunt(seed: number, crew: number, careful: boolean, trace: { string }?): (number?, string, number)
		local w = world(seed, crew)
		local plan = shop(seed).plan
		local mind = Prey.new(plan.chicken.x, plan.chicken.z, seed)
		local random = Random.new(seed)
		local bots = {}
		for i = 1, crew do
			bots[i] = { id = i, x = (i - 2) * 4, z = 8, speed = 0, crouched = false, energy = 4, way = {}, step = 1, hold = 0, spent = false, planAt = 0, clue = nil :: any }
		end
		w.people = bots
		local visited: { [any]: boolean } = {}
		local chases = 0
		local was = "Wander"
		local time = play(w, mind, plan.seconds, function(now)
			chases += if mind.mode == "Run" and was ~= "Run" then 1 else 0
			if trace and mind.mode ~= was then
				table.insert(trace, string.format("%.1f %s at %d,%d nearest %.0f stamina %.2f", now, mind.mode, mind.x, mind.z, Brain.away(mind, bots[1]), mind.stamina))
			end
			was = mind.mode
			local loud = 0
			for _, event in mind.events do
				for _, call in Prey.Says do
					loud = math.max(loud, if call.kind == event[1] then call.loud elseif event[1] == "Knock" then 60 else 0)
				end
			end
			table.clear(mind.events)
			for _, bot in bots do
				local far = Brain.away(bot, mind)
				local sees = far < 110 and Grid.sees(w.floor, bot, mind)
				if sees or far < loud then
					bot.clue = { x = mind.x, z = mind.z }
				end
				if far < 7 then
					bot.hold += DT
					if bot.hold >= 0.35 then
						return true
					end
				else
					bot.hold = 0
				end
				local pace = 16
				if careful and sees and far < 40 and mind.mode ~= "Run" and mind.mode ~= "Startle" and mind.mode ~= "Tired" then
					pace = 8
				elseif sees and not bot.spent and (mind.mode == "Run" or mind.mode == "Tired" or far < 30) and not (careful and mind.mode == "Eat") then
					pace = 21
				end
				bot.energy = math.clamp(bot.energy + (if pace == 21 then -DT else DT / 2), 0, 4)
				bot.spent = bot.energy == 0 or (bot.spent and bot.energy < 1.5)
				if now >= bot.planAt or bot.step > #bot.way then
					bot.planAt = now + (if sees then 0.4 else 1.5)
					if bot.clue and Brain.away(bot, bot.clue) < 6 then
						bot.clue = nil
					end
					if bot.clue then
						bot.way, bot.step = Grid.path(w.floor, bot, bot.clue) or {}, 1
					elseif bot.step > #bot.way then -- look somewhere new
						local best, near = nil, math.huge
						for _, spot in w.spots do
							local score = Brain.away(bot, spot) + random:NextNumber(0, 60)
							if not visited[spot] and score < near and Brain.away(bot, spot) > 20 then
								best, near = spot, score
							end
						end
						if best then
							visited[best] = true
							bot.way, bot.step = Grid.path(w.floor, bot, best) or {}, 1
						else
							table.clear(visited)
						end
					end
				end
				local left = pace * DT
				local moved = 0
				while left > 0 and bot.way[bot.step] do
					local goal = bot.way[bot.step]
					local gap = Brain.away(bot, goal)
					if gap <= left then
						bot.x, bot.z = goal.x, goal.z
						bot.step += 1
						left -= gap
						moved += gap
					else
						bot.x += (goal.x - bot.x) / gap * left
						bot.z += (goal.z - bot.z) / gap * left
						moved += left
						left = 0
					end
				end
				bot.speed, bot.crouched = moved / DT, pace == 8
			end
			return nil
		end)
		return time, mind.nature, chases
	end
	if count == 0 then -- one chase, step by step
		local trace: { string } = {}
		hunt(4, 1, false, trace)
		table.insert(trace, "--")
		hunt(7, 1, false, trace)
		table.insert(trace, "--")
		hunt(9, 1, true, trace)
		return table.concat(trace, "\n")
	end
	local lines = {}
	for _, case in { { "solo, rushing", 1, false }, { "solo, sneaking", 1, true }, { "two, rushing", 2, false }, { "four, rushing", 4, false } } :: { { any } } do
		if part and part ~= case[1] and not (part == "pet" and case[2] == 1) then -- alone is the hardest
			continue
		end
		local times, missed, chases = {}, 0, 0
		local byNature: { [string]: { number } } = {}
		for seed = 1, count or 30 do
			local time, nature, runs = hunt(seed, case[2], case[3])
			chases += runs
			local tally = byNature[nature] or { 0, 0 }
			byNature[nature] = tally
			tally[1] += 1
			if time then
				table.insert(times, time)
			else
				missed += 1
				tally[2] += 1
			end
		end
		table.sort(times)
		local misses = {}
		for nature, tally in byNature do
			table.insert(misses, `{nature} {tally[2]}/{tally[1]}`)
		end
		table.insert(lines, `{case[1]}: caught {#times}, missed {missed}, median {math.floor(times[math.ceil(#times / 2)] or 0)}s, fastest {math.floor(times[1] or 0)}s, slowest {math.floor(times[#times] or 0)}s, chases {string.format("%.1f", chases / (count or 30))} · missed by nature: {table.concat(misses, ", ")}`)
		check(`{case[1]}: at least two in three catch it`, #times >= (count or 30) * 0.66)
	end
	check(`it never stands inside anything {blocked} {where}`, blocked == 0)
	check("it never jumps", jumped == 0)
	check("thinking stays cheap", typeof(game) ~= "Instance" or slowest < 0.05) -- only Studio is a fair clock
	return `{checks - #failed}/{checks} passed. Thinking {string.format("%.2f", thinking / math.max(1, thoughts) * 1000)} ms on average, {string.format("%.1f", slowest * 1000)} at worst.\n{table.concat(lines, "\n")}{if #failed > 0 then "\nFAILED: " .. table.concat(failed, " | ") else ""}`
end
