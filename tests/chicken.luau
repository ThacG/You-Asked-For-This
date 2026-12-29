--!strict
-- Plays the chicken against simple bots in generated shops, without parts or players. Run it in Studio.
-- Pass the server's Shop Layout module and its Creatures folder.
return function(Layout: any, creatures: any, count: number?): string
	local Grid, Stimuli = require(creatures.Grid) :: any, require(creatures.Stimuli) :: any
	local Brain, Chicken = require(creatures.Brain) :: any, require(creatures.Chicken) :: any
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
			floors[seed] = { plan = plan, floor = Grid.new(Layout, plan, Chicken.Body) }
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
		return { floor = here.floor, plan = here.plan, turn = 0, now = 0, people = {}, noises = Stimuli.new(), crew = crew, food = here.plan.food, hides = here.plan.hides, spots = spots, lures = {}, rooms = {} }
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
				Chicken.think(mind, w)
				local took = os.clock() - start
				slowest, thinking, thoughts = math.max(slowest, took), thinking + took, thoughts + 1
			end
			local x, z = mind.x, mind.z
			Chicken.move(mind, w, DT)
			jumped += if math.sqrt((mind.x - x) ^ 2 + (mind.z - z) ^ 2) > 26 * DT then 1 else 0
			w.turn += 1
			if w.turn % 7 == 0 and inside(w.plan, mind.x, mind.z) then
				blocked += 1
				where = `{mind.mode} at {mind.x},{mind.z} step {mind.step}/{#mind.way}`
			end
		end
		return nil
	end

	-- 1. Every nature lives alone for a while: it moves about, eats, makes noise and never stands inside anything.
	for i, nature in Chicken.Order do
		local w = world(i, 1)
		local plan = shop(i).plan
		local mind = Chicken.new(plan.chicken.x, plan.chicken.z, i, nature)
		local far, clucks, ate = 0, 0, false
		play(w, mind, 150, function()
			far = math.max(far, Brain.away(mind, plan.chicken))
			ate = ate or mind.mode == "Eat"
			for _, event in mind.events do
				clucks += if event[1] == "Cluck" then 1 else 0
			end
			table.clear(mind.events)
			return nil
		end)
		check(`{nature} explores`, far > 40)
		check(`{nature} eats`, ate)
		check(`{nature} can be heard`, clucks >= 8)
		check(`{nature} is calm alone`, mind.mode ~= "Run" and mind.mode ~= "Tired")
	end

	-- 2. How it reacts to somebody it can see, in the open.
	local function meet(nature: string, gait: string, from: number, behind: boolean, bait: boolean?): string
		local w = world(3, 1)
		local home = shop(3).plan.chicken
		local mind = Chicken.new(home.x, home.z, 5, nature)
		mind.yaw, mind.cluckAt = 0, 99
		-- somewhere straight ahead or straight behind with a clear view
		local z = 0
		w.plan = { walls = {}, things = {} }
		w.floor = { blocked = {}, tall = {}, low = {}, step = w.floor.step, side = w.floor.side, half = w.floor.half }
		mind.x, mind.z, z = 0, 180, 180 + (if behind then -from else from)
		local speed = ({ Sprint = 21, Walk = 16, Sneak = 8, Still = 0 } :: any)[gait]
		local person = { id = 1, x = 0, z = z, speed = speed, crouched = gait == "Sneak" }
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
	check("a sprint from the front scares it", meet("Greedy", "Sprint", 60, false) == "Startle")
	check("a sprint from behind is heard", meet("Greedy", "Sprint", 60, true) == "Startle")
	check("walking up to it scares it", meet("Greedy", "Walk", 40, false) == "Startle")
	check("sneaking up from behind works", meet("Greedy", "Sneak", 20, true) == "caught")
	check("sneaking up from behind works on a timid one", meet("Timid", "Sneak", 20, true) == "caught")
	check("standing far away does not scare it", meet("Greedy", "Still", 30, false) == "")
	check("food tempts it", meet("Greedy", "Still", 25, false, true) == "Eat")

	-- 3. It cannot run for ever.
	do
		local w = world(4, 1)
		local home = shop(4).plan.chicken
		local mind = Chicken.new(home.x, home.z, 4, "Greedy")
		local tired, ran, path = nil, 0, 0
		play(w, mind, 40, function(now)
			w.people = { { id = 1, x = mind.x - math.sin(mind.yaw) * 12, z = mind.z - math.cos(mind.yaw) * 12, speed = 21, crouched = false } }
			ran += if mind.mode == "Run" then DT else 0
			path += mind.speed * DT
			tired = if mind.mode == "Tired" then now else nil
			return tired ~= nil
		end)
		check("it tires", tired ~= nil)
		check("after about 8 seconds", ran > 6.5 and ran < 9.5)
		check("and got somewhere", path > 80)
		local since = w.now
		play(w, mind, 60, function()
			return mind.mode ~= "Tired"
		end)
		check("then rests about 3 seconds the first time", w.now - since > 2.5 and w.now - since < 3.5)
	end

	-- 4. Bots catch it. They only use what a player has: eyes, ears and legs.
	local function hunt(seed: number, crew: number, careful: boolean, trace: { string }?): (number?, string, number)
		local w = world(seed, crew)
		local plan = shop(seed).plan
		local mind = Chicken.new(plan.chicken.x, plan.chicken.z, seed)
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
				loud = math.max(loud, ({ Squawk = 90, Cluck = 55, Startle = 60, Peep = 34, Pant = 40 } :: any)[event[1]] or 0)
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
	return `{checks - #failed}/{checks} passed. Thinking {string.format("%.2f", thinking / thoughts * 1000)} ms on average, {string.format("%.1f", slowest * 1000)} at worst.\n{table.concat(lines, "\n")}{if #failed > 0 then "\nFAILED: " .. table.concat(failed, " | ") else ""}`
end
