--!strict
-- Candyland: the rules of the river, bridges, jelly, caramel, sweets and candles, its generated lands, and the server's part of it.
return function(run: any, server: any, Field: any, theatre: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and not table.find(failed, rule) then
			table.insert(failed, rule)
		end
	end
	local here = theatre(true)
	local base = "src/run/server/"
	local Candy = here.load("src/run/shared/Candy.luau")

	-- The river -----------------------------------------------------------------------------------------------
	local line = { { x = 40, z = 240 }, { x = 40, z = 100 }, { x = -40, z = 100 }, { x = -40, z = 28 } }
	check("its length", Candy.length(line) == 292)
	check("twelve wide", Candy.wet(line, 45, 180) and not Candy.wet(line, 46.5, 180) and Candy.wet(line, 0, 104))
	local x, z, t, done = 42, 240, 0, false
	while not done and t < 60 do
		x, z, done = Candy.drift(line, x, z, 0.1)
		t += 0.1
	end
	check("swims down to the landing at nine studs a second", done and math.abs(t - 292 / 9) < 1.5 and math.abs(x + 40) < 1 and math.abs(z - 28) < 1)
	local dx, dz = Candy.flow(line, 40, 200)
	check("the current runs downstream", dx and dz < -0.9)
	dx = Candy.flow(line, -40, 28)
	check("and stops at the landing", dx == nil)
	for n = 1, 12 do
		local lx, lz = Candy.landing(line, n)
		check("the landing is dry", not Candy.wet(line, lx, lz) and math.abs(lz - 28) < 4)
	end
	local walls = Candy.walls(line, { { x = 0, z = 100, w = 9, d = 18 } })
	local open = true
	for _, wall in walls do
		open = open and not (math.abs(wall.x) < wall.w / 2 and math.abs(wall.z - 100) < wall.d / 2)
	end
	check("the walls leave the bridge open", open and #walls == 4)

	-- Bridges, jelly, caramel, sweets, candles ----------------------------------------------------------------
	local bridge = {}
	check("two may stand on it", Candy.load(bridge, 2, false, 0) == nil and not bridge.back)
	check("a third breaks it", Candy.load(bridge, 3, false, 1) == "Broke")
	check("gone for forty seconds", Candy.load(bridge, 0, false, 40) == nil and bridge.back ~= nil)
	check("grows back", Candy.load(bridge, 0, false, 41.1) == "Grown" and not bridge.back)
	check("a big monster breaks it alone", Candy.load(bridge, 0, true, 50) == "Broke")
	local blobs = { { x = 0, z = 0, r = 10, high = 11 } }
	check("jelly throws whoever runs into it", Candy.jelly(blobs, 5, 0, 0, 0) == 1 and Candy.jelly(blobs, 11, 0, 0, 0) == nil)
	check("and whoever lands on it", Candy.jelly(blobs, 0, 0, 11, 0) == 1 and Candy.jelly(blobs, 0, 0, 20, 0) == nil)
	blobs[1].flat = 10
	check("a squashed one rests ten seconds", Candy.jelly(blobs, 0, 0, 0, 5) == nil and Candy.jelly(blobs, 0, 0, 0, 10) == 1)
	check("twenty four studs high", math.abs(Candy.launch(196.2, 24) ^ 2 / (2 * 196.2) - 24) < 0.01)
	local patch = { x = 10, z = 10, r = 6 }
	check("caramel holds", Candy.caught({ patch }, 12, 12) == 1 and Candy.caught({ patch }, 18, 10) == nil)
	local ox, oz = Candy.out(patch, 30, 10)
	check("pulled out on the helper's side", ox > 16 and math.abs(oz - 10) < 0.1 and not Candy.caught({ patch }, ox, oz))
	check("even from the very middle", not Candy.caught({ patch }, Candy.out(patch, 10, 10)))
	local given = {}
	check("one sweet a minute and machine", Candy.sweet(given, 1, 0) and not Candy.sweet(given, 1, 59) and Candy.sweet(given, 2, 1) and Candy.sweet(given, 1, 60))
	check("eight seconds of rush, four of crash", Candy.rush(0) == "Rush" and Candy.rush(7.9) == "Rush" and Candy.rush(8.1) == "Crash" and Candy.rush(12.1) == nil)
	local cake = Candy.cake()
	for i = 1, 7 do
		check("not before the last", not Candy.blow(cake, i, i))
	end
	check("they light again after twelve seconds", Candy.relight(cake, 14) and not cake.out[1])
	local opened = false
	for i = 1, 8 do
		opened = Candy.blow(cake, i, 20 + i)
	end
	check("all eight in time open it", opened and cake.done and not Candy.blow(cake, 1, 40))
	check("only eight candles", not Candy.blow(Candy.cake(), 9, 0) and not Candy.blow(Candy.cake(), 1.5, 0))

	-- The land ------------------------------------------------------------------------------------------------
	local field = Field.of("Candyland")
	local Gadgets = here.load(base .. "Backrooms/Gadgets.luau")
	local Furniture = here.load("src/run/shared/Furniture.luau")
	local Secrets = here.load(base .. "Backrooms/Secrets.luau")
	local function at(px: number, pz: number): number
		return math.round(pz / 2) * 181 + math.round((px + 180) / 2) + 1
	end
	local function reaches(foot: any, px: number, pz: number, wide: number): boolean
		for i = -wide, wide, 2 do
			for j = -wide, wide, 2 do
				if foot[at(px + i, pz + j)] then
					return true
				end
			end
		end
		return false
	end
	local cakes, springs = 0, 0
	for seed = 1, 40 do
		local plan = field.plan(seed)
		local river = plan.river
		check("there is a river and two bridges", river and #plan.bridges == 2)
		check("it starts far off and ends beside the capsule", river[1].z > 220 and river[#river].z < 40 and math.abs(river[#river].x) > 30)
		check("in bends", #river >= 5)
		check("jellies and caramel", #plan.jellies >= 3 and #plan.caramel >= 2)
		local factory, wheel = 0, 0
		for _, piece in plan.pieces do
			factory += if piece.kind == "SweetFactory" then 1 else 0
			wheel += if piece.kind == "LiquoriceWheel" then 1 else 0
		end
		check("one factory with its wheel", factory == 1 and wheel == 1)
		check("two gingerbread houses", #plan.homes == 2)
		for _, thing in plan.things do
			check("nothing stands in the river", thing.kind == "SweetFactory" or not Candy.touches(river, thing, 1))
		end
		for _, list in { plan.loot, plan.hides, plan.food, { plan.chicken, plan.hunter } } do
			for _, spot in list do
				check("nothing waits in the chocolate", not Candy.wet(river, spot.x, spot.z))
				check("nothing waits in caramel or jelly", not Candy.caught(plan.caramel, spot.x, spot.z) and not Candy.caught(plan.jellies, spot.x, spot.z))
			end
		end
		-- On foot, never through the chocolate, caramel or jelly: only the bridges.
		local safe = table.clone(plan)
		safe.walls = table.clone(plan.walls)
		for _, wall in Candy.walls(river, plan.bridges) do
			table.insert(safe.walls, wall)
		end
		for _, list in { plan.caramel, plan.jellies } do
			for _, one in list do
				table.insert(safe.walls, { x = one.x, z = one.z, w = one.r * 2, d = one.r * 2 })
			end
		end
		local foot = field.walk(safe, 2)
		for _, spot in plan.loot do
			check("loot is reached without a trap", reaches(foot, spot.x, spot.z, 4))
		end
		for _, home in plan.homes do
			check("home without a trap", reaches(foot, home.x + home.outX * 22, home.z + home.outZ * 22, 4))
		end
		local gadgets = Gadgets.place("Candyland", plan, field, seed)
		check("four gumball machines at least", #gadgets >= 4)
		for _, one in gadgets do
			check("a machine is reached without a trap", reaches(foot, one.x + one.outX * 3, one.z + one.outZ * 3, 2))
		end
		check("enough to find", #plan.loot >= 12)
		check("the thing to catch is on foot", reaches(foot, plan.chicken.x, plan.chicken.z, 4))
		if seed <= 16 then
			local with = Secrets.add(field.plan(seed), field, { "LayerCake", "LemonadeSpring" }, seed)
			for _, secret in with.finds or {} do
				check("finds are dry", not Candy.wet(river, secret.x, secret.z))
				if secret.id == "LayerCake" then
					cakes += 1
					local row = Furniture.List.CandyCake
					local cx, cz = secret.x - secret.outX * row.w / 2, secret.z - secret.outZ * row.d / 2
					local about = field.walk(with, 2)
					local lit = 0
					for i = 1, 8 do
						local turn = i / 8 * math.pi * 2
						lit += if reaches(about, cx + math.sin(turn) * (row.w / 2 + 0.6), cz + math.cos(turn) * (row.d / 2 + 0.6), 8) then 1 else 0
					end
					check("every candle can be blown out", lit == 8)
				else
					springs += 1
				end
			end
		end
	end
	check("the cake finds room", cakes >= 8)
	check("the spring finds room", springs >= 8)
	local same = field.plan(5)
	check("same seed, same river", same.river[3].x == field.plan(5).river[3].x and same.caramel[1].x == field.plan(5).caramel[1].x)

	-- The server's part, with pretend players ----------------------------------------------------------------
	local V, CF = here.Vector3, here.CFrame
	local told: { any }, beasts: { any }, lying: { any } = {}, {}, {}
	local loose: any = nil
	local carried, stuck, floated, moved, returned, floats, lost = {}, {}, {}, {}, {}, {}, {}
	local held: any = nil
	local capsule = false
	here.load(base .. "Body.luau")
	here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Home = function()
		return capsule
	end })
	here.stand(base .. "Services/CreatureService.luau", {
		Hunters = function()
			return beasts
		end,
		Loose = function()
			return if loose then loose.x else nil, if loose then loose.z else nil
		end,
		Move = function(x, z)
			table.insert(moved, { x = x, z = z })
		end,
		Carry = function(hunter, x, z)
			carried[hunter] = { x = x, z = z }
		end,
		Stick = function(hunter, seconds)
			stuck[hunter] = seconds
		end,
		Float = function(hunter, seconds)
			floated[hunter] = seconds
		end,
	})
	here.stand(base .. "Services/StateService.luau", { Tell = function(player, why)
		table.insert(told, { player = player, why = why })
	end })
	here.stand(base .. "Services/StorageService.luau", {
		Lying = function()
			return lying
		end,
		Return = function(id, to)
			returned[id] = to
		end,
		Float = function(id, to)
			floats[id] = to
		end,
		Held = function()
			return held
		end,
		Lose = function(userId, _, slot)
			table.insert(lost, { userId = userId, slot = slot })
			held = nil
			return true
		end,
	})
	local RunConfig = here.load("src/run/shared/RunConfig.luau")
	local plan = field.plan(5)
	local river = plan.river
	local folder = here.make("Folder", "ContractMap")
	folder:SetAttribute("FloorY", -0.1)
	local function place(point: any): any
		return CF.new(-point.X, point.Y, point.Z)
	end
	local function made(list: { any }, name: string): { any }
		local out = {}
		for i in list do
			local home = here.make("Folder", name)
			local part = here.make("Part", name)
			part.Transparency, part.CanCollide = 0, true
			part.Parent = home
			out[i] = home
		end
		return out
	end
	local spots = {}
	for _, one in Gadgets.place("Candyland", plan, field, 5) do
		table.insert(spots, { part = here.make("Part", "Gadget"), at = one, readyAt = 0 })
	end
	local broke = 0
	local act = here.load(base .. "CandyActs.luau")({
		toMap = function(position)
			return -position.X, position.Z
		end,
		everybody = function(why)
			broke += if why == "CandyBridge" then 1 else 0
		end,
	}).Sugar
	local crust = { bridges = made(plan.bridges, "Bridge"), jellies = made(plan.jellies, "Jelly") }
	local now: any = { map = { plan = plan, folder = folder, place = place, candy = crust }, spots = spots, random = Random.new(1), now = 0, opened = 0 }
	act.load(now)
	local clock = 0
	local function pass(seconds: number)
		for _ = 1, math.floor(seconds * 10 + 0.5) do
			clock += 0.1
			here.now, now.now = clock, clock
			act.step(now, clock)
		end
	end
	local function position(player: any, x: number, z: number, feet: number?)
		local root = player.Character:FindFirstChild("HumanoidRootPart")
		root.CFrame = CF.new(-x, (feet or 0) + 3, z) -- hips 2 above the feet, half the root below them
	end
	local function crew(id: number, x: number, z: number): any
		local player = here.join(id, `p{id}`, V.new(-x, 3, z))
		local root = player.Character:FindFirstChild("HumanoidRootPart")
		root.Size, root.AssemblyLinearVelocity = V.new(2, 2, 1), V.zero
		local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
		humanoid.HipHeight, humanoid.JumpHeight = 2, 7.2
		return player
	end
	local one = crew(1, 0, 14)
	pass(1)
	check("on dry ground nothing happens", one:GetAttribute("Current") == nil and one:GetAttribute("Wade") == nil)
	local sx, sz = Candy.at(river, 60)
	position(one, sx, sz, -1.5)
	held = { kind = "CandylandHeavy", slot = 1 }
	pass(0.2)
	local current = one:GetAttribute("Current")
	check("the river carries", current and math.abs(current.Magnitude - 9) < 0.1 and one:GetAttribute("Wade") == Candy.Swim)
	check("nothing heavy in the water", #lost == 1 and held == nil)
	position(one, 0, 14)
	pass(0.2)
	check("chocolate feet after climbing out", one:GetAttribute("Current") == nil and one:GetAttribute("Choco") ~= nil and one:GetAttribute("Wade") == Candy.ChocolatePace)
	pass(5.2)
	check("for five seconds", one:GetAttribute("Wade") == nil)

	-- Caramel, and somebody who pulls.
	local patch = plan.caramel[1]
	position(one, patch.x, patch.z)
	pass(0.2)
	local humanoid = one.Character:FindFirstChildOfClass("Humanoid")
	check("stuck in caramel", one:GetAttribute("Wade") == Candy.CaramelPace and humanoid.JumpHeight == 0)
	local prompt
	for _, item in one.Character:GetDescendants() do
		if item.ClassName == "ProximityPrompt" then
			prompt = item
		end
	end
	check("a colleague gets a prompt", prompt and prompt.HoldDuration == 1)
	local two = crew(2, patch.x + patch.r + 40, patch.z)
	if prompt then
		prompt.Triggered:Fire(one)
		prompt.Triggered:Fire(two)
		check("not by themselves and not from far", one:GetAttribute("Wade") == Candy.CaramelPace)
		position(two, patch.x + patch.r + 2, patch.z)
		prompt.Triggered:Fire(two)
		pass(0.1)
		local root = one.Character:FindFirstChild("HumanoidRootPart")
		check("pulled out", not Candy.caught(plan.caramel, -root.Position.X, root.Position.Z) and humanoid.JumpHeight == 7.2)
	end
	position(one, 0, 14)
	position(two, 6, 14)

	-- Jelly
	local blob = plan.jellies[1]
	position(one, blob.x, blob.z)
	pass(0.2)
	check("jelly throws", one:GetAttribute("Bounce") == 1 and one:GetAttribute("BounceHigh") == 24)
	position(one, 0, 14)

	-- Loot
	local jx, jz = blob.x + 1, blob.z
	lying = { { id = 1, position = V.new(-sx, -1, sz) }, { id = 2, position = V.new(-jx, 1, jz) } }
	pass(0.3)
	check("loot floats down", floats[1] and floats[1] ~= nil and floats[2] ~= nil)
	local last = river[#river]
	lying = { { id = 1, position = V.new(-last.x, -1, last.z + 0.5) } }
	pass(0.3)
	check("and lies at the landing", returned[1] and not Candy.wet(river, -returned[1].X, returned[1].Z))
	lying = {}

	-- All the way down, underneath both bridges. Loot, a hunter and the thing to catch.
	do
		local id, home = 9, nil
		lying = { { id = id, position = V.new(-sx, -1, sz) } }
		beasts = { { x = sx, z = sz, body = 3, hunter = "long" } }
		loose = { x = sx, z = sz }
		for _ = 1, 900 do
			pass(0.1)
			if returned[id] then
				lying, home = {}, returned[id]
			elseif floats[id] then
				lying = { { id = id, position = floats[id] } }
			end
			if carried.long then
				beasts[1].x, beasts[1].z = carried.long.x, carried.long.z
			end
			if #moved > 0 then
				loose = table.clone(moved[#moved])
			end
		end
		local lx, lz = Candy.landing(river, 1)
		check("loot comes all the way down", home and math.abs(home.X + lx) + math.abs(home.Z - lz) < 25)
		check("a hunter too", math.abs(beasts[1].x - lx) + math.abs(beasts[1].z - lz) < 1)
		check("and the thing to catch", loose and not Candy.wet(river, loose.x, loose.z))
		lying, floats, returned, carried, moved = {}, {}, {}, {}, {}
		position(one, plan.bridges[1].x, plan.bridges[1].z, -1.5)
		pass(0.2)
		check("a swimmer goes on under a bridge", one:GetAttribute("Current") ~= nil)
		position(one, 0, 14)
		pass(6)
	end

	-- Caught by caramel and by ice, in any order, and they still jump afterwards.
	do
		local Body, legs = here.load(base .. "Body.luau"), one.Character:FindFirstChildOfClass("Humanoid")
		Body.hold(legs, "Caramel")
		Body.hold(legs, "Ice")
		Body.free(legs, "Caramel")
		check("still frozen", legs.JumpHeight == 0)
		Body.jump(legs, 12)
		check("not before the last one lets go", legs.JumpHeight == 0)
		Body.free(legs, "Ice")
		check("then as high as said last", legs.JumpHeight == 12)
		Body.jump(legs, 7.2)
	end

	-- Monsters and the thing to catch
	beasts = { { x = sx, z = sz, body = 3, hunter = "small" }, { x = blob.x, z = blob.z, body = 5, hunter = "big" }, { x = patch.x, z = patch.z, body = 3, hunter = "walker" } }
	loose = { x = sx, z = sz }
	pass(0.3)
	check("a hunter swims down", carried.small and not carried.big)
	check("a big one squashes a jelly", crust.jellies[1]:GetAttribute("Flat") ~= nil and plan.jellies[1].flat ~= nil and not floated.big)
	check("caramel sticks a monster for three seconds", stuck.walker == 3)
	check("the thing to catch swims too", #moved >= 1)
	plan.jellies[1].flat = nil
	beasts = { { x = blob.x, z = blob.z, body = 3, hunter = "little" } }
	loose = nil
	pass(0.2)
	check("a small one bounces", floated.little ~= nil)

	-- Bridges
	local deck = plan.bridges[1]
	beasts = {}
	position(one, deck.x, deck.z, 0.25)
	position(two, deck.x + 2, deck.z, 0.25)
	pass(0.3)
	check("two cross", crust.bridges[1]:GetAttribute("Broken") == nil and one:GetAttribute("Current") == nil)
	beasts = { { x = deck.x, z = deck.z, body = 5, hunter = "heavy" } }
	pass(0.2)
	local plank = crust.bridges[1]:GetChildren()[1]
	check("a big monster breaks it", crust.bridges[1]:GetAttribute("Broken") and plank.CanCollide == false and plank.Transparency == 1 and broke == 1)
	beasts = {}
	position(one, deck.x, deck.z, -1.5)
	pass(0.2)
	check("and whoever was on it swims", one:GetAttribute("Current") ~= nil)
	position(one, 0, 14)
	position(two, 6, 14)
	pass(41)
	check("it grows back", crust.bridges[1]:GetAttribute("Broken") == nil and plank.CanCollide == true and plank.Transparency == 0)

	-- Sweets
	act.use(now, 1, one)
	check("a sugar rush", one:GetAttribute("Rush") ~= nil and one:GetAttribute("Crash") - one:GetAttribute("Rush") == 4)
	local had = one:GetAttribute("Rush")
	pass(5)
	act.use(now, 1, one)
	check("one a minute", one:GetAttribute("Rush") == had and told[#told].why == "CandyNoSweet")

	position(one, patch.x, patch.z)
	pass(3)
	act.unload(now)
	check("nothing stays behind", one:GetAttribute("Wade") == nil and one:GetAttribute("Rush") == nil and one:GetAttribute("Choco") == nil and humanoid.JumpHeight == 7.2)
	now.candy = nil
	position(one, 0, 14)
	act.load(now)
	act.use(now, 1, one)
	check("a new round gives a new sweet", one:GetAttribute("Rush") ~= nil and RunConfig.BorrowedSong.Candyland == "Circus")
	check(table.concat(here.errors, "; "), #here.errors == 0)

	return if #failed == 0 then `PASS candyland ({checks} checks)` else `FAILED {table.concat(failed, "; ")}`
end
