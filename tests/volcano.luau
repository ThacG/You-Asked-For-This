-- The volcano: the rules of the lava, generated lands, and the server's part of it with pretend players.
return function(run: any, server: any, Field: any, theatre: any): string
	local checks, failed = 0, {} :: { [string]: number }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass then
			failed[rule] = (failed[rule] or 0) + 1
		end
	end
	local function near(a: number, b: number, by: number?): boolean
		return math.abs(a - b) < (by or 0.01)
	end
	local here = theatre(true)
	local base = "src/run/server/"
	local Volcano = here.load("src/run/shared/Volcano.luau")
	local Gadgets = here.load(base .. "Backrooms/Gadgets.luau")

	local field = Field.of("Volcano")
	local function at(x: number, z: number): number
		return math.round(z / 2) * 181 + math.round((x + 180) / 2) + 1
	end
	for seed = 1, 60 do
		local plan = field.plan(seed)
		local land = plan.volcano
		check("two streams, two bridges", #land.streams == 2 and #land.bridges == 2)
		check("six vents or at least one a terrace", #land.vents >= 3)
		check("three pumps", #land.pumps == 3)
		for _, pump in land.pumps do
			local k = Volcano.terrace(pump.z)
			check("pumps on the second and third terrace", k == 2 or k == 3)
		end
		check("barrels on both streams", #land.barrels >= 2)
		check("the lift reaches from the bottom to the top", Volcano.terrace(land.lift.z) == 4 and Volcano.terrace(land.lift.topZ) == 1)
		check("ramps down the middle", #land.ramps >= 3)
		check("four terraces", plan.height(0, 40) == 0 and plan.height(land.left + 1, 150) <= -0 and Volcano.floor(4) == -21)
		check("the top is high", plan.height(0, 0) == 0 and plan.height(20, 60) == 0)

		local list = Gadgets.place("Volcano", plan, field, seed)
		local count = { Pump = 0, Barrel = 0, Lift = 0 } :: { [string]: number }
		for _, one in list do
			count[one.kind] += 1
		end
		check("three pumps to use", count.Pump == 3)
		check("barrels to push", count.Barrel >= 2)
		check("one lift to ride", count.Lift == 1)

		-- Everything is reached on foot with the streams in the way, and with every terrace but the top lost the top is one piece.
		local solid = table.clone(plan)
		solid.walls = table.clone(plan.walls)
		for _, cell in Volcano.cells(land) do
			table.insert(solid.walls, cell)
		end
		local foot, big = field.walk(solid, 2), field.walk(solid, 7)
		for _, one in list do
			check("every prompt on foot", foot[at(one.x + one.outX * 3, one.z + one.outZ * 3)] ~= nil)
		end
		for _, ramp in land.ramps do
			check("a ramp is walked down", foot[at(ramp.x, ramp.rim + 24)] ~= nil and foot[at(ramp.x, ramp.rim - 6)] ~= nil)
		end
		for _, rim in Volcano.Rims do
			for x = land.left + 10, land.right - 10, 20 do
				local to = Volcano.way(land, rim, x, rim + 60)
				for _, stream in land.streams do
					check("the target flees without crossing a stream", to and (stream.z0 >= rim + 60 or math.abs(x - stream.x) < 6 or (to < stream.x) == (x < stream.x)))
				end
			end
		end
		if seed <= 3 then
			local Smash, Grid = here.load(base .. "Smash.luau"), here.load(base .. "Creatures/Grid.luau")
			local state = Smash.new(plan, field, seed)
			local small, large = Grid.new(field, plan, 3), Grid.new(field, plan, 7)
			Smash.watch(state, small, 3, nil, true)
			Smash.watch(state, large, 7, nil, true)
			local lake = { x = (land.left + land.right) / 2, z = 281, w = land.right - land.left, d = 78, wades = Volcano.Big }
			local function free(floor: any): number
				local n = 0
				for id in floor.blocked do
					n += if not floor.blocked[id] and (id - 1) // floor.side * floor.step > 244 then 1 else 0
				end
				return n
			end
			local puddle = { x = land.left + 1, z = 281, w = 0.1, d = 0.1, wades = Volcano.Big } -- has both floors worked out anew, so pockets nobody big gets into count on both sides
			Smash.pit(state, puddle, true)
			local before = free(large)
			check("the top is mostly one piece for big ones", before > 2000)
			Smash.pit(state, puddle, false)
			Smash.pit(state, lake, true)
			check("big ones wade, small ones do not", free(large) > before * 0.95 and free(small) < 60)
		end
		check("hunters reach the bottom", (function()
			for x = -160, 160, 2 do
				for z = 250, 300, 10 do
					if big[at(x, z)] then
						return true
					end
				end
			end
			return false
		end)())
		for _, home in plan.homes do
			check("home on the upper two terraces", Volcano.terrace(home.z) <= 2 and foot[at(home.x, home.z)] ~= nil)
		end
		check("one hut on top", Volcano.terrace(plan.homes[1].z) == 1)
		for _, thing in plan.things do
			for _, ramp in land.ramps do
				check("nothing on a ramp", math.abs(thing.x - ramp.x) >= (thing.w + 18) / 2 - 0.1 or thing.z + thing.d / 2 <= ramp.rim - 12 or thing.z - thing.d / 2 >= ramp.rim + 26)
			end
		end
		local low, high = 0, 0
		for _, spot in plan.loot do
			check("no loot in a stream", not Volcano.stream(land, spot.x, spot.z))
			if Volcano.terrace(spot.z) >= 3 then
				low += 1
			else
				high += 1
			end
		end
		check("most loot lies low", low > high)
		check("something to take", low + high >= 20)
		-- From anywhere the lava takes somebody, the shore is dry and on the map.
		for _, share in { 0.4, 0.65, 0.9 } do
			for x = land.left + 2, land.right - 2, 13 do
				for z = 4, 330, 17 do
					if Volcano.burns(land, share, x, z) then
						local sx, sz = Volcano.shore(land, share, x, z)
						check("the shore is dry", not Volcano.burns(land, share, sx, sz))
						check("the shore is near the map", sx > land.left and sx < land.right and sz >= 4 and sz < 320)
					end
				end
			end
		end
	end

	-- The rules -----------------------------------------------------------------------------------------------------
	check("starts below everything", Volcano.level(0) == Volcano.Low)
	for share, k in { [0.35] = 4, [0.6] = 3, [0.85] = 2 } do
		check("a terrace goes on time", not Volcano.flooded(k, share - 0.001) and Volcano.flooded(k, share))
		check("the lava is above it then", near(Volcano.level(share), Volcano.floor(k) + 0.6, 0.001))
	end
	local before = Volcano.Low
	for i = 0, 100 do
		local level = Volcano.level(i / 100)
		check("never falls", level >= before)
		before = level
	end
	check("the top always stays dry", not Volcano.flooded(1, 5) and Volcano.level(5) < -6)

	local clock = Volcano.clock(100)
	Volcano.tick(clock, 0)
	Volcano.tick(clock, 20)
	check("the clock runs", near(Volcano.share(clock), 0.2))
	check("no warning yet", Volcano.warning(clock, 20) == nil)
	Volcano.tick(clock, 26)
	local k, seconds = Volcano.warning(clock, 26)
	check("ten seconds before", k == 4 and near(seconds :: number, 9))
	Volcano.pump(clock, 26)
	check("a pump buys time", near(Volcano.left(clock, 4, 26), 34))
	Volcano.tick(clock, 40)
	check("and the lava stands", near(Volcano.share(clock), 0.26))
	Volcano.tick(clock, 60)
	check("then climbs again", near(Volcano.share(clock), 0.35))
	check("one pump counted", clock.used == 1)
	check("gone is nothing left", Volcano.left(clock, 4, 60) == 0 and Volcano.lowestDry(0.36) == 3 and Volcano.lowestDry(0.9) == 1)
	local k2 = Volcano.warning(clock, 60)
	check("next warning only when close", k2 == nil)

	check("four bites cost a second", near(Volcano.cost(0) * 4, Volcano.Hurt))
	check("deep down it costs double", near(Volcano.cost(6), Volcano.cost(1) * 2))
	local blows, wait = Volcano.blows(25)
	check("vents every twelve seconds", blows == 2 and near(wait, 11))

	-- The server's part, with pretend players ----------------------------------------------------------------
	local Places = here.load("src/run/shared/Places.luau")
	local V, CF = Vector3, CFrame
	local told, pits, dunked, noises = {}, {}, {} :: { any }, 0
	local beasts, lying, gone, returned, kinds = {} :: { any }, {} :: { any }, {}, {}, {} :: { any }
	here.load(base .. "Body.luau")
	here.stand(base .. "Services/CarryService.luau", { Refloat = function() end })
	here.stand(base .. "Services/CreatureService.luau", {
		Hunters = function()
			return beasts
		end,
		Dunk = function(hunter, x, z, seconds)
			table.insert(dunked, { x = x, z = z, seconds = seconds })
		end,
		Noise = function()
			noises += 1
		end,
		Reroute = function() end,
	})
	here.stand(base .. "Services/SmashService.luau", { Pit = function(rect, open)
		pits[rect] = if open then true else nil
	end })
	here.stand(base .. "Services/StateService.luau", { Tell = function(player, why)
		table.insert(told, why)
	end })
	here.stand(base .. "Services/StorageService.luau", {
		Lying = function()
			return lying
		end,
		Ledger = function()
			return { items = kinds }
		end,
		Return = function(id, at)
			returned[id] = at
		end,
		Eat = function(id)
			gone[id] = true
		end,
		Float = function() end,
	})
	local plan = field.plan(7)
	local land = plan.volcano
	local function place(at: any): any
		return CF.new(-at.X, at.Y + Volcano.height(land, at.X, at.Z), at.Z)
	end
	local folder = here.make("Folder", "ContractMap")
	folder:SetAttribute("FloorY", -0.1)
	local spots, rests = {}, {}
	for _, one in Gadgets.place("Volcano", plan, field, 7) do
		local part = here.make("Part", "Gadget")
		part.Position = V.new(-one.x, 1, one.z)
		table.insert(spots, { part = part, at = one, prompt = here.make("ProximityPrompt", "Gadget"), readyAt = 0 })
	end
	local hurt, walk = {}, nil :: any
	local acts = here.load(base .. "VolcanoActs.luau")({
		toMap = function(position)
			return -position.X, position.Z
		end,
		everybody = function(why)
			table.insert(told, why)
		end,
		rest = function(_, index, seconds)
			rests[index] = seconds
		end,
		burn = function(player, damage)
			table.insert(hurt, damage)
			player.Character:FindFirstChildOfClass("Humanoid").Health -= damage
			return true
		end,
		uphill = function(way)
			walk = way
		end,
	})
	local act = acts.Lava
	local now: any = { row = Places.List.Volcano, map = { plan = plan, folder = folder, place = place, layout = field }, spots = spots, random = Random.new(1), now = 0, lasts = 100 }
	act.load(now)
	check("starts low", folder:GetAttribute("LavaLevel") == Volcano.Low)
	local function crew(id: number, x: number, z: number): any
		local player = here.join(id, `p{id}`, V.new(-x, Volcano.height(land, x, z) + 2.9, z))
		local root = player.Character:FindFirstChild("HumanoidRootPart")
		root.Size, root.AssemblyLinearVelocity = V.new(2, 2, 1), V.zero
		player.Character:FindFirstChildOfClass("Humanoid").HipHeight = 2
		return player
	end
	local function where(player: any): (number, number)
		local at = player.Character:FindFirstChild("HumanoidRootPart").Position
		return -at.X, at.Z
	end
	local clock = 0
	local Trip, rode, off = here.load("src/run/shared/Trip.luau"), 0, 0 -- what the screens draw in between has to be where the server is
	local function rides()
		local list = folder:GetDescendants()
		for _, player in here.players:GetChildren() do
			table.insert(list, player.Character.PrimaryPart)
		end
		for _, part in list do
			local at = Trip.of(part, now.now)
			if at then
				rode += 1
				off = math.max(off, (at.Position - part.CFrame.Position).Magnitude)
			end
		end
	end
	local function pass(seconds: number)
		for _ = 1, math.floor(seconds * 10 + 0.5) do
			clock += 0.1
			here.now, now.now = clock, clock
			act.step(now, clock)
			rides()
		end
	end
	local low, top = crew(1, 0, 290), crew(2, 0, 30)
	lying = { { id = 1, position = V.new(0, -20, 290), heavy = false }, { id = 2, position = V.new(0, -20, 290), heavy = false } }
	kinds = { { kind = "Stapler" }, { kind = "Parcel" } }
	pass(27)
	check("warned before the first terrace goes", folder:GetAttribute("Warn") == 4 and table.find(told, "LavaWarn") ~= nil)
	check("nobody caught yet", #hurt == 0 and not gone[1])
	check("the thing to catch is given a way up", walk ~= nil and select(2, walk(0, 290)) < 290)
	pass(10)
	check("the lowest terrace is gone", Volcano.flooded(4, 0.36) and folder:GetAttribute("LavaLevel") > Volcano.floor(4))
	local bites, x, z = #hurt, where(low)
	check("it hurts for as long as somebody stands in it", bites >= 4 and low:GetAttribute("Smoke") ~= nil and low:GetAttribute("Wade") == Volcano.Pace)
	check("and leaves them where they are", near(x, 0) and near(z, 290))
	low.Character:PivotTo(CFrame.new(place(V.new(0, Volcano.height(land, 0, 30) + 2.9, 30)).Position))
	pass(1)
	check("out of it nothing hurts any more", #hurt == bites and low:GetAttribute("Wade") == nil)
	check("the top one is left alone", select(2, where(top)) == 30)
	check("loot sinks, the parcel does not", gone[1] == true and not gone[2] and returned[2] ~= nil)
	lying = {}
	table.insert(beasts, { x = 0, z = 290, body = 3, hunter = {} })
	pass(0.2)
	check("a hunter in the lava stands as stone", #dunked >= 1 and dunked[1].seconds == 8 and dunked[1].z < 240)
	table.clear(beasts)
	local pump, barrel, ride = nil :: number?, nil :: number?, nil :: number?
	for index, spot in spots do
		if spot.at.kind == "Pump" and not pump then
			pump = index
		elseif spot.at.kind == "Barrel" and not barrel and Volcano.terrace(spot.at.z) <= 3 then
			barrel = index
		elseif spot.at.kind == "Lift" then
			ride = index
		end
	end
	local before = folder:GetAttribute("LavaLevel")
	act.use(now, pump, top)
	pass(20)
	check("a pump holds it, and is loud", folder:GetAttribute("LavaLevel") == before and noises == 1 and rests[pump :: number] == math.huge)
	if barrel then
		local count = 0
		for _ in pits do
			count += 1
		end
		act.use(now, barrel, top)
		local after = 0
		for _ in pits do
			after += 1
		end
		check("a barrel makes a crust", after == count - 1 and folder:FindFirstChild("Crust") ~= nil)
		pass(31)
		check("that melts", folder:FindFirstChild("Crust") == nil)
	end
	act.unload(now)
	check("cleaned up", low:GetAttribute("Smoke") == nil and folder:FindFirstChild("LiftBasket") == nil)

	-- The next round starts fresh, and the lift carries somebody up.
	clock += 1
	act.load(now)
	check("the second round starts low", folder:GetAttribute("LavaLevel") == Volcano.Low)
	now.now = clock
	pass(1)
	local way = land.lift
	local rider = crew(3, way.x, way.z - 8)
	act.use(now, ride, rider)
	for _ = 1, 5 do
		pass(1)
		local rx, rz = where(rider)
		check("never below the ground on the way", rider.Character:FindFirstChild("HumanoidRootPart").Position.Y > Volcano.height(land, rx, rz) - 0.1 + 2)
	end
	pass(2)
	check(`every screen can draw the way of the lift, {rode}, {off}`, rode > 20 and off < 0.01 and rider.Character.PrimaryPart:GetAttribute("Trip") == nil)
	check("the lift ends at the top", select(2, where(rider)) < 80 and not rider.Character:FindFirstChild("HumanoidRootPart").Anchored)
	act.unload(now)

	return `volcano: {checks} checks, {if next(failed) then "" else "0 failed"}{(function()
		local bad = {}
		for rule, n in failed do
			table.insert(bad, `{rule} x{n}`)
		end
		table.sort(bad)
		return if #bad > 0 then "\nFAILED: " .. table.concat(bad, " | ") else ""
	end)()}`
end
