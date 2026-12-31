--!strict
-- The tornado. How big it is, how it pulls, whom it takes, the way through the air and where that ends, what it breaks and how often. First the
-- rules on many generated maps, then the service with pretend players, loot and monsters. of: the generator of a place.
return function(M: any, of: (string) -> any, theatre: (boolean) -> any): string
	local Whirl, Whirling, Kinds, Grid, Brain, Homeward, Smash = M.Whirl, M.Whirling, M.Kinds, M.Grid, M.Brain, M.Homeward, M.Smash
	local rules, speed = Kinds.Whirl, M.RunConfig.Speed
	local checks, failed, notes = 0, {} :: { string }, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and #failed < 25 and not table.find(failed, rule) then
			table.insert(failed, rule)
		end
	end
	local random = Random.new(3)

	-- Size
	local low, high = { Small = 999, Usual = 999, Big = 999 }, { Small = 0, Usual = 0, Big = 0 }
	for i = 1, 300 do
		local size = ({ "Small", "Usual", "Big" })[i % 3 + 1]
		local shape = Whirl.shape(false, size, random)
		low[size], high[size] = math.min(low[size], shape.high), math.max(high[size], shape.high)
		check("60 to 90 high outdoors, about 10 at the foot and 40 at the top", shape.high >= 60 and shape.high <= 90 and shape.base >= 9 and shape.base <= 11 and shape.top >= 36 and shape.top <= 44)
		check("wider the higher it gets", Whirling.wide(shape, 0) == shape.base and math.abs(Whirling.wide(shape, 1) - shape.top) < 1e-6 and Whirling.wide(shape, 0.5) < (shape.base + shape.top) / 2)
		local inside = Whirl.shape(true, size, random)
		check("under a roof it fills a room and stands out of the hole", inside.high >= 30 and inside.high <= 38 and inside.base == 6 and inside.pull < shape.pull and inside.core < shape.core)
	end
	check("the size word counts", high.Small <= low.Usual + 1 and high.Usual <= low.Big + 1 and high.Big > 86)

	-- Pull
	for _, reach in { rules.pull, rules.pullIn } do
		local last = math.huge
		for far = 0, reach, 0.5 do
			local now = Whirling.pull(far, reach)
			check("stronger when closer", now < last or now == 0)
			check("a sprint straight away always beats it", now <= speed.Sprint + 1 and (far < 2 or now < speed.Sprint))
			check("behind something solid nearly nothing is left", Whirling.pull(far, reach, true) <= 3.4)
			last = now
		end
		check("nothing beyond its reach", Whirling.pull(reach, reach) == 0 and Whirling.pull(reach + 50, reach) == 0)
	end
	local function flee(far: number, legs: number): boolean -- from standing still beside it
		for _ = 1, 400 do
			far += (legs - Whirling.pull(far, rules.pull)) * 0.05
			if far < rules.core then
				return false
			end
		end
		return far >= rules.pull
	end
	check("at the edge a walk is enough, right beside it is not", flee(30, speed.Walk) and not flee(rules.core + 1, speed.Walk))
	check("a sprint gets away from right beside it", flee(rules.core + 1, speed.Sprint))
	check("full arms need more distance", flee(30, speed.Carry) and not flee(14, speed.Carry))
	check("whoever stands around is drawn in", not flee(40, 0))

	-- The way through the air
	for seed = 1, 60 do
		local shape = Whirl.shape(seed % 2 == 0, nil, random)
		local from, eye, to = Vector3.new(3, 3, 60), Vector3.new(0, 0, 62), Vector3.new(random:NextNumber(-40, 40), 3, random:NextNumber(60, 120))
		local last, release, peak, far = from, nil :: Vector3?, 0, 0
		for i = 0, math.ceil(Whirling.Lasts * 60) do
			local since = i / 60
			eye += Vector3.new(0, 0, 10 / 60) -- it wanders on meanwhile
			local at = Whirling.at(shape, from, eye, to, since, seed % 12, release)
			if since >= Whirling.Circles and not release then
				release = at
			end
			far = math.max(far, (at - last).Magnitude * 60)
			check("never under the ground", at.Y >= 2.9 or since < Whirling.Lift)
			if since > Whirling.Lift and since < Whirling.Circles then
				check("round the funnel, where everybody sees it", ((at - eye) * Vector3.new(1, 0, 1)).Magnitude > shape.base / 2 and ((at - eye) * Vector3.new(1, 0, 1)).Magnitude < shape.top / 2 + 3)
			end
			last, peak = at, math.max(peak, at.Y)
		end
		check("it begins where they stood", (Whirling.at(shape, from, eye, to, 0, seed % 12) - from).Magnitude < 1e-3)
		check("and ends exactly where the server says", (last - to).Magnitude < 1e-3)
		check("no jumps on the way", far < 200)
		check("up in the air for all to see", peak > (if shape.small then 12 else 24) and peak < shape.high)
		local slow = Whirling.at(shape, from, eye, to, Whirling.Lasts, seed % 12, nil, true)
		check("the calm way ends there too", (slow - to).Magnitude < 1e-3)
	end
	check("the screens know the same circle around the capsule", Whirling.Home == rules.home and rules.home == Homeward.Near)
	check("2 to 3 seconds round it", Whirling.Circles >= 2 and Whirling.Circles <= 3)

	-- What a landing costs
	for health = 1, 100 do
		for _, hurts in { 5, 18, 34, 70 } do
			local cost = Whirl.hurt(health, hurts)
			check("35 at most, and 10 always stay", cost >= 0 and cost <= 35 and (health - cost >= 10 or cost == 0))
		end
	end

	-- What it breaks: never twice in the same place, never too much at once, nothing near the capsule
	local rips, did, moves = { next = 0, turn = 0 }, {} :: { [string]: number }, 0
	for i = 0, 1199 do
		local what = Whirl.rip(rips, { x = i * 0.05 * 10, z = 100 }, i * 0.05)
		if what then
			did[what] = (did[what] or 0) + 1
			moves += 1
		end
	end
	check("walls, things and roofs", did.Walls and did.Things and did.Roof)
	check("at most five things in two seconds", moves <= 60 / rules.rips + 1 and moves > 60)
	rips = { next = 0, turn = 0 }
	moves = 0
	for i = 1, 200 do
		moves += if Whirl.rip(rips, { x = 0, z = 100 }, i * 0.05) then 1 else 0
	end
	check("standing still it breaks everything once", moves == 3)
	check("nothing around the capsule", Whirl.rip({ next = 0, turn = 0 }, { x = 0, z = 40 }, 5) == nil and not Whirl.takes({ x = 10, z = 430 }))

	-- Maps: where things come down, and where it wanders
	local BREAKS = { Light = true, Firm = true, Tall = true }
	local landed, asked, through, legs, slowest = 0, 0, 0, 0, 0
	local torn: { [string]: string } = {}
	for _, place in { "Forest", "City", "Beach", "Farm", "Desert", "Castle", "School", "Backrooms", "Mansion", "Hotel", "Museum" } do
		local maze, small = of(place), not M.Fit.Rows.Places[place].has.Sky
		for seed = 1, 3 do
			local plan = maze.plan(seed)
			local floor, wide, bare = Grid.new(maze, plan, 1), Grid.new(maze, plan, Kinds.List.Tornado.body), Grid.new(maze, Smash.without(plan, BREAKS), 0)
			local home = Homeward.map(floor)
			for _ = 1, 40 do
				local spot = plan.loot[random:NextInteger(1, #plan.loot)]
				local from = { x = spot.x + random:NextNumber(-1, 1), z = spot.z + random:NextNumber(-1, 1) }
				if not Whirl.takes(from) then
					continue
				end
				local to = Whirl.land(floor, from, random, small)
				asked += 1
				if to then
					landed += 1
					local far = Brain.away(from, to)
					check(`{place}: a landing is on free ground that is connected to the capsule`, Grid.open(floor, to.x, to.z) and home[Grid.nearest(floor, to.x, to.z)] ~= nil)
					check("not around the capsule, and at most 30 further from it", Homeward.away(to) >= rules.home and Homeward.away(to) <= Homeward.away(from) + rules.extra)
					check("a real throw, but not across the map", far >= (if small then rules.throwsIn else rules.throws)[1] and far <= (if small then rules.throwsIn else rules.throws)[2])
				end
			end
			check("nothing is taken out of solid ground", Whirl.land(floor, { x = 900, z = 900 }, random, small) == nil)
			-- it wanders, straight through walls where it can
			local rooms = {}
			for _, room in plan.rooms do
				local id = room.wide and Grid.nearest(wide, room.box.x, room.box.z)
				if id then
					table.insert(rooms, Grid.at(wide, id))
				end
			end
			local start = plan.hunter
			local mind = Brain.new(start.x, start.z, seed)
			mind.kind, mind.bare, mind.lands = Kinds.List.Tornado, bare, 5
			local world = { now = 0, floor = wide, rooms = rooms }
			local went, solid, most = 0, 0, 0
			local state, tear, walls, things = Smash.new(plan, maze, seed), { next = 0, turn = 0 }, 0, 0
			Smash.watch(state, floor, 1)
			local shape = Whirl.shape(small, nil, random)
			for step = 1, 2400 do
				world.now = step * 0.05
				if step % 4 == 0 then
					local before = mind.way
					Whirl.think(mind, world)
					if mind.way ~= before and #mind.way > 0 then
						legs += 1
						through += if #mind.way == 1 then 1 else 0
					end
				end
				local x, z = mind.x, mind.z
				Whirl.move(mind, world, 0.05)
				if world.now < 5 then
					check("only announced, it stays away", mind.mode ~= "Roam" and mind.x == start.x and mind.z == start.z)
				end
				local what = if step % 4 == 0 and mind.mode ~= "Gone" then Whirl.rip(tear, mind, world.now) else nil
				local clock = os.clock()
				if what == "Walls" then
					walls += #Smash.breach(state, { x = mind.x, z = mind.z, w = shape.base + 4, d = shape.base + 4 }, if small then 3 else 4)
				elseif what == "Things" then
					things += #Smash.crush(state, mind.x, mind.z, shape.base / 2 + 3, 3)
				end
				slowest = math.max(slowest, os.clock() - clock)
				went += Brain.away({ x = x, z = z }, mind)
				solid = if Grid.open(bare, mind.x, mind.z) then 0 else solid + 1
				most = math.max(most, solid)
				check(`{place}: its middle never gets near the capsule`, Homeward.away(mind) >= math.min(rules.keeps - 2, Homeward.away(start) - 1))
			end
			check(`{place} {seed}: it is on its way nearly all the time`, went > 600)
			check(`{place} {seed}: it leaves rubble behind`, walls + things >= 5)
			torn[place] = `{(torn[place] or "")} {walls}+{things}`
			check(`{place} {seed}: through walls, but never through rock`, most * 0.05 * 10 <= 6)
		end
	end
	check("nearly always there is somewhere to come down", landed > asked * 0.9)
	table.insert(notes, `{landed} landings from {asked} places. {math.round(through / math.max(legs, 1) * 100)}% of {legs} ways were straight`)
	local list = {}
	for place, words in torn do
		table.insert(list, `{place}{words}`)
	end
	table.sort(list)
	table.insert(notes, `walls and things broken in two minutes: {table.concat(list, ", ")}. The slowest took {math.round(slowest * 1e4) / 10} ms`)

	-- The service
	local here = theatre(true)
	local base = "src/run/server/"
	local V, CF = here.Vector3, here.CFrame
	local maze = of("Forest")
	local plan = maze.plan(1)
	local ground = Grid.new(maze, plan, 1)
	local told, hunters, broken = {} :: { string }, {} :: { any }, { Walls = 0, Things = 0, Roof = 0, Knock = 0 }
	local items, prey, lost = {} :: { any }, nil :: any, 0
	local heavy
	for kind, row in M.RunConfig.Loot do
		heavy = if row.heavy then kind else heavy
	end
	local dunked, moved = {} :: { any }, {} :: { any }
	here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Contains = function(at)
		return at.Z < 0
	end, Home = function(at)
		return at.Z < 0
	end })
	here.stand(base .. "Floor.luau", { at = function()
		return 0
	end, map = function(position)
		return -position.X, position.Z
	end })
	here.stand(base .. "Services/CreatureService.luau", { Map = function(at)
		return -at.X, at.Z
	end, Clock = function()
		return here.now
	end, Hunters = function()
		local list = {}
		for _, hunter in hunters do
			table.insert(list, { x = hunter.mind.x, z = hunter.mind.z, power = hunter.mind.power, hunter = hunter })
		end
		return list
	end, Prey = function()
		return prey
	end, Lift = function(animal, x, z, high)
		animal.mind.x, animal.mind.z, animal.mind.over = x, z, high
		animal.top = math.max(animal.top or 0, high)
	end, Drift = function(animal, dx, dz)
		animal.mind.x += dx
		animal.mind.z += dz
	end, Dunk = function(hunter, x, z, seconds)
		table.insert(dunked, { hunter = hunter, x = x, z = z, seconds = seconds })
	end, Move = function(x, z)
		table.insert(moved, { x = x, z = z })
		return true
	end })
	here.stand(base .. "Services/StorageService.luau", { Lying = function()
		local list = {}
		for id, item in items do
			table.insert(list, { id = id, position = item.at, heavy = false })
		end
		return list
	end, Return = function(id, at)
		items[id].at, items[id].down = at, true
	end, Float = function(id, at)
		items[id].at = at
		items[id].top = math.max(items[id].top or 0, at.Y)
	end, Weight = function(id)
		return items[id].weight == true
	end, Held = function()
		return { kind = heavy, slot = 1 }
	end, Lose = function()
		lost += 1
	end })
	here.stand(base .. "Services/SmashService.luau", { Look = function()
		return { state = { plan = plan } }
	end, Near = function()
		return {}
	end, Light = function()
		return true
	end, Watch = function() end, Knock = function()
		broken.Knock += 1
	end, Breach = function()
		broken.Walls += 1
		return 1
	end, Crush = function()
		broken.Things += 1
	end, Roof = function()
		broken.Roof += 1
	end })
	for _, name in { "ProblemService", "StrikeService" } do
		here.stand(base .. `Services/{name}.luau`, {})
	end
	here.stand(base .. "Services/StateService.luau", { Tell = function(player, why)
		table.insert(told, `{player.Name} {why}`)
	end })
	local Curse, Storm = here.load(base .. "Services/CurseService.luau"), here.load(base .. "Services/StormService.luau")
	local dropped = 0
	Curse.Start()
	Storm.Drop = function()
		dropped += 1
	end
	Storm.Hurt = function(player, hurts)
		local humanoid = player.Character:FindFirstChild("Humanoid")
		humanoid.Health -= Whirl.hurt(humanoid.Health, hurts)
	end
	local ann, bob, cleo = here.join(1, "Ann", V.new(0, 3, 10)), here.join(2, "Bob", V.new(0, 3, 10)), here.join(3, "Cleo", V.new(0, 3, 10))
	for _, player in { ann, bob, cleo } do
		player.Character:FindFirstChild("Humanoid").HipHeight, player.Character.PrimaryPart.Size = 2, V.new(2, 2, 1)
	end
	local start -- somewhere open where a storm has room
	for id = 1, #plan.loot do
		local spot = plan.loot[id]
		if Homeward.away(spot) > 100 and Whirl.land(ground, spot, random, false) then
			start = Grid.at(ground, Grid.nearest(ground, spot.x, spot.z))
			break
		end
	end
	local function world(at: any, y: number?): any
		return V.new(-at.x, y or 0, at.z)
	end
	local mind, model
	local function load()
		model = here.make("Model", "Tornado")
		model.PrimaryPart = here.make("Part", "Body", model)
		model.PrimaryPart.CFrame, model.PrimaryPart.Position = CF.new(world(start, 1.5)), world(start, 1.5)
		model.Parent = here.make("Folder", "ContractMap")
		mind = { x = start.x, z = start.z, kind = Kinds.List.Tornado, random = Random.new(2), power = 3, mode = "Roam" }
		hunters = { { mind = mind, model = model } }
		Curse.Load({ folder = model.Parent, plan = plan, layout = maze, place = function(at)
			return CF.new(-at.X, at.Y, at.Z)
		end }, { id = "Tornado" }, Random.new(1))
	end
	local function go(seconds: number)
		for _ = 1, math.round(seconds * 20) do
			here.run(0.05)
			here.heartbeat:Fire(0.05)
			Curse.Step(1000 + here.now)
		end
	end
	local function said(line: string): number
		local n = 0
		for _, one in told do
			n += if one == line then 1 else 0
		end
		return n
	end
	local root = ann.Character.PrimaryPart
	load()
	ann.Character:PivotTo(CF.new(world(start, 3)))
	go(rules.first - 0.4)
	check("quiet at first", said("Ann StormComes") == 0 and model:GetAttribute("Lands") ~= nil)
	go(1)
	check("then the siren, for everybody", said("Ann StormComes") == 1 and said("Cleo StormComes") == 1)
	go(2.5)
	check("four seconds in which nothing happens", not ann:GetAttribute("Whirled") and broken.Walls == 0 and mind.lands ~= math.huge)
	ann:SetAttribute("Carrying", "Duck")
	go(1.5)
	check("then it takes whoever stands there", ann:GetAttribute("Whirled") and root.Anchored and Curse.Safe(ann) and said("Ann Whirled") == 1)
	check("what she carried is set down first, the heavy thing too", heavy and dropped == 1 and lost == 1)
	check("the capsule is safe", not bob:GetAttribute("Whirled"))
	local to = ann:GetAttribute("WhirlTo")
	check("every screen knows the way", to and ann:GetAttribute("WhirlFrom") and ann:GetAttribute("WhirlSeed") and ann:GetAttribute("WhirlBy") == model:GetAttribute("Storm"))
	go(Whirling.Lasts + 0.5)
	local health = ann.Character:FindFirstChild("Humanoid").Health
	check("down where it said, standing free", not ann:GetAttribute("Whirled") and not ann:GetAttribute("WhirlTo") and not root.Anchored and (root.Position - to.Position).Magnitude < 0.01 and said("Ann SetDown") == 1)
	check("it hurt, but not much", health < 100 and health >= 65)
	ann.Character:PivotTo(CF.new(world(start, 3)))
	go(4)
	check("not again for 12 seconds", not ann:GetAttribute("Whirled"))
	go(rules.safe - 3)
	check("but later", ann:GetAttribute("Whirled"))
	ann.Character:FindFirstChild("Humanoid").Health = 0
	go(0.2)
	check("whoever goes down up there is let go", not ann:GetAttribute("Whirled") and not root.Anchored)
	ann.Character:FindFirstChild("Humanoid").Health = 100
	check("it breaks what is on its way, and no roofs under the open sky", broken.Walls > 0 and broken.Things > 0 and broken.Roof == 0)
	ann.Character:PivotTo(CF.new(0, 3, 10))

	bob.Character:PivotTo(CF.new(world(start, 3)))
	go(0.5)
	check("somebody else", bob:GetAttribute("Whirled"))
	here.quit(bob)
	go(1)
	check("who leaves in the air", #here.errors == 0 and not bob.Character.PrimaryPart.Anchored)

	-- loot, a weight, a monster, a big one and the thing to catch
	local near = Grid.at(ground, Grid.nearest(ground, start.x + 2, start.z))
	local aside
	for far = 12, 24, 2 do
		for turn = 0, 6, 0.5 do
			local at = { x = start.x + math.sin(turn) * far, z = start.z + math.cos(turn) * far }
			if not aside and Grid.open(ground, at.x, at.z) and Grid.clear(ground, at, start) and Grid.sees(ground, start, at) then
				aside = at
			end
		end
	end
	items = { { at = world(near) }, { at = world(near), weight = true }, { at = world(aside) } }
	local function beast(at: any, power: number, big: boolean?): any
		return { mind = { x = at.x, z = at.z, power = power, mode = "Roam", kind = {}, big = big }, world = { floor = ground }, model = model }
	end
	local wolf, giant = beast(near, 2), beast(near, 4, true)
	table.insert(hunters, wolf)
	table.insert(hunters, giant)
	prey = beast(near, 1)
	local gone, before = Homeward.away(aside), Homeward.away(near)
	go(1.5)
	check("loot flies, a weight of a lock does not", items[1].top and items[1].top > 6 and items[2].top == nil)
	check("a small monster flies, a big one does not", wolf.top and wolf.top > 6 and giant.top == nil)
	check("so does the thing to catch", prey.top and prey.top > 6)
	check("loot further away slides closer", Brain.away({ x = -items[3].at.X, z = items[3].at.Z }, start) < Brain.away(aside, start) - 1)
	go(3)
	check("the loot lies on the ground again", items[1].down and items[1].at.Y == 0)
	check("the monster lies there for a moment", #dunked == 1 and dunked[1].hunter == wolf and dunked[1].seconds == rules.dizzy and wolf.mind.over == 0)
	check("the thing to catch never lands much further off", #moved == 1 and Homeward.away(moved[1]) <= before + rules.extra and prey.mind.over == 0)
	prey.mind.x, prey.mind.z = near.x, near.z
	go(rules.safe)
	check("up again after a while", prey.mind.over > 0)
	local caught = prey
	prey = nil -- somebody has it now
	go(0.2)
	check("caught in the air it does not fly on", caught.mind.over == 0)

	for round_ = 1, 2 do
		cleo.Character:PivotTo(CF.new(world(start, 3)))
		load()
		go(rules.first + Whirling.Warn + 0.5)
		check(`round {round_}: it takes her`, cleo:GetAttribute("Whirled"))
		Curse.Unload()
		check(`round {round_}: the end of a contract puts everybody down`, not cleo:GetAttribute("Whirled") and not cleo:GetAttribute("WhirlTo") and not cleo.Character.PrimaryPart.Anchored)
		go(6)
		check(`round {round_}: and nothing goes on`, not Curse.Safe(cleo))
	end
	load()
	go(rules.first + Whirling.Warn + 0.5)
	Curse.Settle(cleo)
	check("the doors shut: down at once", not cleo:GetAttribute("Whirled"))
	if #here.errors > 0 then
		table.insert(failed, here.errors[1])
	end
	return table.concat(notes, "\n") .. "\n" .. (if #failed > 0 then "FAILED " .. table.concat(failed, "\nFAILED ") .. "\n" else "") .. `{checks - #failed} passed, {#failed} failed`
end
