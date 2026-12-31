--!strict
-- Nobody loses the way home to a teleport: who may be moved, where a hop goes, and somebody all alone who fetches the thing while SWAP is
-- on, in many generated maps. of: the generator of a place. theatre: the pretend server.
return function(Homeward: any, Grid: any, Problems: any, RunConfig: any, Places: any, of: (string) -> any, places: { string }, theatre: (boolean) -> any): string
	local checks, failed, notes = 0, {} :: { string }, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and #failed < 20 and not table.find(failed, rule) then
			table.insert(failed, rule)
		end
	end
	local function who(x: number, z: number, more: { [string]: boolean }?): any
		return { x = x, z = z, laden = (more or {} :: any).laden == true, carried = (more or {} :: any).carried == true }
	end
	check("far away with free hands", Homeward.moves(who(0, 100)) and Homeward.grabs(who(0, 100)))
	check("never with full arms", not Homeward.moves(who(0, 100, { laden = true })))
	check("a monster may grab them, what they carry stays behind", Homeward.grabs(who(0, 100, { laden = true })))
	check("never while a colleague carries them", not Homeward.moves(who(0, 100, { carried = true })) and not Homeward.grabs(who(0, 100, { carried = true })))
	check("never within 45 studs", not Homeward.moves(who(30, 30)) and not Homeward.grabs(who(0, 44)) and Homeward.moves(who(0, 46)))
	check("not right above the capsule either", not Homeward.moves(who(10, 420)) and Homeward.moves(who(0, 490)))

	local function hopped(floor: any, home: any, x: number, z: number, random: any): (number?, number?)
		local hunter = { x = x + random:NextNumber(-30, 30), z = z + random:NextNumber(-30, 30) }
		local spot = Homeward.hop(floor, home, { x = x, z = z }, random, { hunter })
		if not spot then
			return nil, nil
		end
		check("a hop is short", math.sqrt((spot.x - x) ^ 2 + (spot.z - z) ^ 2) <= 25)
		check("a hop ends where somebody can stand", Grid.open(floor, spot.x, spot.z))
		check("a hop never leads away from the capsule", home[Grid.nearest(floor, spot.x, spot.z)] <= home[Grid.nearest(floor, x, z)] and Homeward.away(spot) <= Homeward.away({ x = x, z = z }))
		check("a hop is not into a monster", (hunter.x - spot.x) ^ 2 + (hunter.z - spot.z) ^ 2 > Homeward.Calm ^ 2)
		return spot.x, spot.z
	end

	-- One trip. They walk to the thing and back, SWAP comes when it comes. clumsy: the thing falls out of their arms again and again, and
	-- in those moments they may be moved. Answers with how long it took.
	local function trip(floor: any, home: any, plan: any, goal: any, seed: number, clumsy: boolean): number
		local random = Random.new(seed)
		local x, z, clock, laden, wave = 0, 2, 0, false, -1
		local lying, way, step, loose = { x = goal.x, z = goal.z }, nil :: any, 1, 0
		local dt = 0.25
		while clock < 2000 do
			clock += dt
			local now = Problems.wave("Swap", seed, clock)
			if now.step == "On" and now.index ~= wave then
				wave = now.index
				if Homeward.moves(who(x, z, { laden = laden })) then
					local nx, nz = hopped(floor, home, x, z, random)
					if nx and nz then
						x, z, way = nx, nz, nil
					end
				end
			end
			if laden and clumsy and random:NextNumber() < dt / 9 then -- about every 9 seconds something knocks it out of their arms
				laden, lying, way, loose = false, { x = x, z = z }, nil, clock + 2
			end
			if clock < loose then
				continue
			end
			local aim = if laden then { x = 0, z = 2 } else lying
			way = way or Grid.path(floor, { x = x, z = z }, aim)
			if not way then
				return math.huge
			end
			local go = dt * (if laden then RunConfig.Speed.Carry else RunConfig.Speed.Walk)
			local at = { x = x, z = z }
			step = 1
			while way[step] and go > 0 do
				go = Grid.step(at, way[step], go)
				if at.x == way[step].x and at.z == way[step].z then
					table.remove(way, step)
				end
			end
			x, z = at.x, at.z
			if #way == 0 then
				if laden then
					return clock
				end
				laden, way = true, nil
			end
		end
		return math.huge
	end

	local trips, worst, where, asked, hops = 0, 0, "", 0, 0
	for _, place in places do
		local maze = of(place)
		for seed = 1, 3 do
			local plan = maze.plan(seed)
			local floor = Grid.new(maze, plan, 1)
			local home = Homeward.map(floor)
			local clock = Places.time(place, plan.seconds) * RunConfig.MinTime
			local random = Random.new(seed)
			for _ = 1, 25 do
				local spot = plan.loot[random:NextInteger(1, #plan.loot)]
				asked += 1
				hops += if hopped(floor, home, spot.x, spot.z, random) then 1 else 0
			end
			local far, most = plan.chicken, 0
			for _, spot in plan.loot do -- the thing is never further off than the furthest loot
				local id = Grid.nearest(floor, spot.x, spot.z)
				local cost = id and home[id] or 0
				if cost > most then
					far, most = spot, cost
				end
			end
			for _, one in { { goal = plan.chicken, clumsy = false }, { goal = plan.chicken, clumsy = true }, { goal = far, clumsy = false } } do
				local took = trip(floor, home, plan, one.goal, seed * 7, one.clumsy)
				trips += 1
				check(`{place} {seed}{if one.clumsy then " clumsy" else ""}: alone with SWAP it took {math.round(took)} of {math.round(clock)} s`, took <= clock)
				if took / clock > worst then
					worst, where = took / clock, `{place} {seed}`
				end
			end
		end
	end
	check("there is nearly always somewhere to hop", hops > asked * 0.8)
	table.insert(notes, `{hops} hops from {asked} places. {trips} trips alone, the slowest took {math.round(worst * 100)}% of the time ({where})`)

	-- The same on the server, with one, two and three players.
	local here = theatre(true)
	local base = "src/run/server/"
	local V, CF = here.Vector3, here.CFrame
	local maze = of(places[1])
	local plan = maze.plan(2)
	local told: { string } = {}
	here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Contains = function(at)
		return at.Z < 0
	end, Home = function(at)
		return at.Z < 0
	end })
	here.stand(base .. "Floor.luau", { at = function()
		return 0
	end, up = function()
		return nil
	end, map = function(position)
		return -position.X, position.Z
	end })
	here.stand(base .. "Services/CreatureService.luau", { Hunters = function()
		return {}
	end, Noise = function() end })
	here.stand(base .. "Services/StorageService.luau", { Lying = function()
		return {}
	end })
	here.stand(base .. "Services/AilmentService.luau", { Load = function() end, Unload = function() end, Step = function() end })
	here.stand(base .. "Services/SmashService.luau", { Watch = function() end })
	here.stand(base .. "Services/StrikeService.luau", {})
	here.stand(base .. "Services/StateService.luau", { Tell = function(player, why)
		table.insert(told, `{player.Name} {why}`)
	end })
	local Trouble = here.load(base .. "Services/ProblemService.luau")
	local crew = {}
	for i, name in { "Ann", "Ben", "Cleo" } do
		crew[i] = here.join(i, name, V.new(0, 3, 10))
		crew[i].Character.PrimaryPart.Size = V.new(2, 2, 1)
		crew[i].Character.GetScale = function()
			return 1
		end
	end
	local map = { folder = here.make("Folder", "ContractMap"), plan = plan, layout = maze, place = function(at)
		return CF.new(-at.X, at.Y, at.Z)
	end }
	local floor = Grid.new(maze, plan, 1)
	local spots = {}
	for _, spot in plan.loot do
		local id = Grid.nearest(floor, spot.x, spot.z)
		if id and Homeward.away(Grid.at(floor, id)) > 60 then
			table.insert(spots, Grid.at(floor, id))
		end
	end
	local starts = { spots[1], spots[#spots // 2], spots[#spots] }
	local function put(player: any, at: any)
		player.Character:PivotTo(CF.new(-at.x, 3, at.z))
	end
	local function at(player: any): any
		local p = player.Character:GetPivot().Position
		return { x = -p.X, z = p.Z }
	end
	local function same(player: any, spot: any): boolean
		return Homeward.away({ x = at(player).x - spot.x, z = at(player).z - spot.z }) < 0.1
	end
	local time_ = 1000
	local function wave() -- from the start to just after the first swap
		Trouble.Load(map, { twists = { "Swap" }, seed = 5 }, { V.new(0, 0, 90) })
		Trouble.Open(time_)
		table.clear(told)
		for _ = 1, 130 do
			time_ += 0.25
			Trouble.Step(time_)
		end
		Trouble.Unload()
	end
	for i, player in crew do
		put(player, starts[i])
	end
	wave()
	check("three with free hands trade places", same(crew[1], starts[2]) and same(crew[2], starts[3]) and same(crew[3], starts[1]) and #told == 3)
	for i, player in crew do
		put(player, starts[i])
	end
	crew[2]:SetAttribute("Carrying", "Duck")
	wave()
	check("whoever carries something is left out", same(crew[1], starts[3]) and same(crew[2], starts[2]) and same(crew[3], starts[1]) and #told == 2)
	put(crew[1], starts[1])
	put(crew[3], { x = 0, z = 30 })
	wave()
	check("near the capsule nobody is moved", same(crew[3], { x = 0, z = 30 }) and same(crew[2], starts[2]))
	check("the only one left gets a short hop", not same(crew[1], starts[1]) and Homeward.away({ x = at(crew[1]).x - starts[1].x, z = at(crew[1]).z - starts[1].z }) <= 25
		and Homeward.away(at(crew[1])) <= Homeward.away(starts[1]) and #told == 1)
	crew[1]:SetAttribute("TaskBag", 2)
	put(crew[1], starts[1])
	wave()
	check("not with parts of the job in the bag", same(crew[1], starts[1]) and #told == 0)
	crew[1]:SetAttribute("TaskBag", nil)
	crew[2]:SetAttribute("Carrying", nil)
	here.make("Weld", "Carried", crew[2].Character.PrimaryPart)
	put(crew[2], starts[2])
	put(crew[1], { x = 0, z = -5 })
	wave()
	check("not in somebody's arms", same(crew[2], starts[2]) and #told == 0)

	return table.concat(notes, "\n") .. "\n" .. (if #failed > 0 then "FAILED " .. table.concat(failed, "\nFAILED ") .. "\n" else "") .. `{checks - #failed} passed, {#failed} failed`
end
