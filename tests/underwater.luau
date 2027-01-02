-- Under water: the rules of the air and the currents, generated lands, and the server's part of it with pretend players.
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
	local Deep = here.load("src/run/shared/Deep.luau")
	local Gadgets = here.load(base .. "Backrooms/Gadgets.luau")
	local Treasures = here.load("src/run/shared/Treasures.luau")
	local Places = here.load("src/run/shared/Places.luau")

	local field = Field.of("Underwater")
	local function at(x: number, z: number): number
		return math.round(z / 2) * 181 + math.round((x + 180) / 2) + 1
	end

	-- Real lands ----------------------------------------------------------------------------------------------
	for seed = 1, 60 do
		local plan = field.plan(seed)
		local foot = field.walk(plan, 2)
		local count = {} :: { [string]: number }
		for _, piece in plan.pieces do
			count[piece.kind] = (count[piece.kind] or 0) + 1
		end
		check("the wreck is there, in two halves", count.SunkenShip == 1 and count.ShipStern == 1)
		check("two domes to be safe in", #plan.homes == 2 and plan.homes[1].kind == "SeaDome" and plan.homes[2].kind == "SeaDome")
		check("vents", (count.BubbleVent or 0) >= 3)
		local bells = Gadgets.place("Underwater", plan, field, seed)
		check("enough bells to reach", #bells >= Places.List.Underwater.least)
		for _, one in bells do
			local thing = plan.things[one.thing]
			check("a bell can be walked to", foot[at(one.x + one.outX * 3, one.z + one.outZ * 3)] ~= nil)
			check("the turtle's stand is within reach of its bell", (one.x + one.outX * 3 - thing.x) ^ 2 + (one.z + one.outZ * 3 - thing.z) ^ 2 <= Deep.BellReach ^ 2)
		end
		local blocks = if plan.corn then plan.corn.blocks else {}
		check("kelp grows, and not too much", #blocks >= 30 and #blocks <= 120)
		for _, block in blocks do
			check("no kelp at the capsule", math.abs(block.x) >= 22 or block.z >= 52)
			check("kelp stands", not plan.corn.down[table.find(blocks, block)])
		end
		for _, spot in plan.loot do
			check("loot can be reached", foot[at(spot.x, spot.z)] ~= nil)
			check("no loot hidden in the kelp", not plan.corn.at(spot.x, spot.z))
		end
		check("two currents", #plan.tide == 2)
		for _, lane in plan.tide do
			check("they end beside the capsule, start far", math.abs(lane.tx) <= 24 and lane.tz <= 40 and lane.z >= 200)
			-- The whole way along, in both directions.
			local dx, dz = lane.tx - lane.x, lane.tz - lane.z
			local long = math.sqrt(dx * dx + dz * dz)
			for i = 0, 40 do
				local x, z = lane.x + dx * i / 40 * 0.999, lane.z + dz * i / 40 * 0.999
				for _, time in { 3, 43 } do
					local vx, vz = Deep.current(plan.tide, x, z, time)
					check("twelve studs a second all the way", near(math.sqrt(vx * vx + vz * vz), Deep.Push, 0.001))
					check("towards the capsule, then away", (vx * dx + vz * dz) * (if time < 40 then 1 else -1) > 0)
				end
				check("nothing outside the band", select(1, Deep.current(plan.tide, x + dz / long * 9, z - dx / long * 9, 3)) == 0)
			end
		end
	end

	-- The rules -----------------------------------------------------------------------------------------------------
	check("six bubbles for sixty seconds", Deep.bubbles(60) == 6 and Deep.bubbles(50) == 5 and Deep.bubbles(0.1) == 1 and Deep.bubbles(0) == 0)
	check("air goes a second a second", Deep.breathe(60, 1, false) == 59 and Deep.breathe(0.5, 1, false) == 0)
	check("full in four seconds", Deep.breathe(0, 4, true) == 60 and Deep.breathe(0, 2, true) == 30)
	local a, b = Deep.share(40, 10, 1)
	check("five a second from the fuller one", a == 35 and b == 15)
	a, b = Deep.share(10, 40, 1)
	check("whichever way round", a == 15 and b == 35)
	a, b = Deep.share(30, 28, 1)
	check("never past equal", a == 29 and b == 29)
	check("a column every fifteen seconds", Deep.blow(0, 0) == 0 and Deep.blow(1.9, 0) == 0 and Deep.blow(2.1, 0) == nil and Deep.blow(15, 0) == 1)
	check("currents turn every forty", Deep.way(39) == 1 and Deep.way(41) == -1 and Deep.way(81) == 1)
	check("five seconds of warning", not Deep.warns(34) and Deep.warns(36) and not Deep.warns(40))
	check("the clam shuts", Deep.clam(0) == "Pearl" and Deep.clam(2.9) == "Pearl" and Deep.clam(3.5) == "Caught" and Deep.clam(6) == "Shut" and Deep.clam(10) == "Pearl")
	local nx, nz = Deep.drifts(0, 100, 10, 110)
	check("forty towards the capsule", nx == 0 and near(nz :: number, 60))
	check("not outside the shadow", Deep.drifts(0, 100, 0, 170) == nil)
	check("never into the capsule", near(select(2, Deep.drifts(0, 30, 0, 30)) :: number, 10) and Deep.drifts(0, 8, 0, 8) == nil)
	check("floats eight for six seconds", Deep.float(3) == 8 and Deep.float(0.5) == 4 and Deep.float(6) == 0 and Deep.float(-1) == 0)
	check("water monsters are at home", Deep.Water.Croc and Deep.Water.Octopus and Deep.Water.Frog and not Deep.Water.Ghost)
	check("the numbers of the plan", Deep.Walk == 0.8 and Deep.Monster == 0.8 and Deep.Jump == 2 and Deep.Fall == 12 and Deep.Turtle == 3 and Deep.TurtleAir == 30)

	-- The server's part, with pretend players ----------------------------------------------------------------
	local V, CF = Vector3, CFrame
	local told, dropped, floated, returned, lying, items = {}, {}, {} :: { any }, {} :: { [number]: any }, {} :: { any }, {} :: { [number]: any }
	local held: { [any]: any } = {}
	here.load(base .. "Body.luau")
	here.stand(base .. "Services/CapsuleService.luau", {
		Home = function(position)
			return math.abs(position.X) < 8 and position.Z < 8 and position.Z > -12
		end,
		Contains = function()
			return false
		end,
	})
	here.stand(base .. "Services/CarryService.luau", { PutDown = function()
		return false
	end })
	local drops = 0
	here.stand(base .. "Services/CurseService.luau", { Drop = function()
		drops += 1
	end })
	here.stand(base .. "Services/StateService.luau", { Tell = function(player, why)
		table.insert(told, { player = player, why = why })
	end })
	here.stand(base .. "Services/StorageService.luau", {
		Held = function(player)
			return held[player]
		end,
		Lose = function(userId, at, slot)
			table.insert(dropped, { user = userId, at = at.Position, slot = slot })
			return true
		end,
		Lying = function()
			return lying
		end,
		Ledger = function()
			return { items = items }
		end,
		Return = function(id, at)
			returned[id] = at
		end,
		Float = function(id, at)
			table.insert(floated, { id = id, at = at })
		end,
	})
	local plan = field.plan(5)
	local function place(position: any): any
		return CF.new(-position.X, position.Y, position.Z)
	end
	local folder = here.make("Folder", "ContractMap")
	local gadgets = {}
	for _, one in Gadgets.place("Underwater", plan, field, 5) do
		local part = here.make("Part", "Gadget")
		table.insert(gadgets, { part = part, at = one, stand = place(V.new(one.x + one.outX * 3, 0, one.z + one.outZ * 3)), name = "" })
	end
	local hurt = 0
	local fell: { [number]: boolean } = {}
	here.stand(base .. "Services/SmashService.luau", {
		Stands = function(home)
			return not fell[home]
		end,
	})
	local act = here.load(base .. "DeepActs.luau")({
		toMap = function(position)
			return -position.X, position.Z
		end,
		everybody = function() end,
		rest = function() end,
		hit = function()
			hurt += 1
			return true
		end,
		uphill = function() end,
	}).Air
	local now: any = { row = Places.List.Underwater, map = { plan = plan, folder = folder, place = place, layout = field, gadgets = gadgets, id = "Underwater" }, spots = {}, random = Random.new(1), now = 0 }

	local function crew(id: number, x: number, z: number): any
		local player = here.join(id, `p{id}`, V.new(-x, 2.9, z))
		local root = player.Character:FindFirstChild("HumanoidRootPart")
		root.Size, root.AssemblyLinearVelocity, root.Anchored = V.new(2, 2, 1), V.zero, false
		local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
		humanoid.HipHeight, humanoid.JumpHeight = 2, 14.4
		return player
	end
	local function move(player: any, x: number, z: number)
		local root = player.Character:FindFirstChild("HumanoidRootPart")
		root.CFrame = CF.new(-x, 2.9, z)
	end
	local function where(player: any): (number, number)
		local position = player.Character:FindFirstChild("HumanoidRootPart").Position
		return -position.X, position.Z
	end
	local function anchored(player: any): boolean
		return player.Character:FindFirstChild("HumanoidRootPart").Anchored
	end
	local clock = 0
	local Trip, rode, off = here.load("src/run/shared/Trip.luau"), 0, 0 -- what the screens draw in between has to be where the server is
	local function rides()
		local list = {} :: { any }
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
	local function heard(player: any, why: string): number
		local n = 0
		for _, one in told do
			n += if one.player == player and one.why == why then 1 else 0
		end
		return n
	end

	-- A spot far from every bell, dome, vent and current, as far from the capsule as the land goes.
	local function lonely(taken: { any }, most: number?): (number, number)
		local walk = field.walk(plan, 2)
		for z = most or 330, 60, -2 do
			for x = -170, 170, 2 do
				local fine = walk[at(x, z)] ~= nil
				for _, one in gadgets do
					local thing = plan.things[one.at.thing]
					fine = fine and (thing.x - x) ^ 2 + (thing.z - z) ^ 2 > 20 ^ 2
				end
				for _, home in plan.homes do
					fine = fine and (math.abs(home.x - x) > 24 or math.abs(home.z - z) > 24)
				end
				for _, piece in plan.pieces do
					fine = fine and (piece.kind ~= "BubbleVent" or (piece.x - x) ^ 2 + (piece.z - z) ^ 2 > 14 ^ 2)
				end
				for _, other in taken do
					fine = fine and (other.x - x) ^ 2 + (other.z - z) ^ 2 > 30 ^ 2
				end
				for _, time in { 0, 40 } do
					local vx, vz = Deep.current(plan.tide, x, z, time)
					fine = fine and vx == 0 and vz == 0
				end
				if fine then
					return x, z
				end
			end
		end
		error("no lonely spot")
	end
	local ax, az = lonely({})
	local bx, bz = lonely({ { x = ax, z = az } })

	act.load(now)
	check("the screens learn of the vents and lanes", (folder:GetAttribute("Vents") or 0) >= 3 and folder:GetAttribute("Lane1From") ~= nil and folder:GetAttribute("Lane2To") ~= nil)
	local diver = crew(1, ax, az)
	held[diver] = { kind = "Stapler", slot = 2 }
	pass(10)
	check("air goes down", diver:GetAttribute("Air") == 50 or diver:GetAttribute("Air") == 51)
	check("a fifth slower", diver:GetAttribute("Wade") == 0.8)
	check("nothing pushes outside a current", diver:GetAttribute("Stream") == nil)
	pass(36)
	check("told once that it is low", heard(diver, "DeepLow") == 1)
	check("nobody fetched yet", not diver:GetAttribute("Turtle"))
	pass(14.5)
	check("the turtle comes at nothing", diver:GetAttribute("Turtle") ~= nil and heard(diver, "DeepTurtle") == 1 and anchored(diver))
	check("what was in the hand stays there", #dropped == 1 and dropped[1].slot == 2 and near(-dropped[1].at.X, ax, 1) and near(dropped[1].at.Z, az, 1))
	check("and it lies on the ground, not in the water above", dropped[1].at.Y <= 3.3)
	check("and it lets go of the others", drops == 1)
	held[diver] = nil
	pass(3.2)
	local x, z = where(diver)
	local best = math.huge
	local far = math.huge
	for _, one in gadgets do
		local sx, sz = one.at.x + one.at.outX * 3, one.at.z + one.at.outZ * 3
		best = math.min(best, (sx - ax) ^ 2 + (sz - az) ^ 2)
		if near(sx, x, 0.5) and near(sz, z, 0.5) then
			far = (sx - ax) ^ 2 + (sz - az) ^ 2
		end
	end
	check("set down at the nearest bell, from the far edge", far == best)
	check("on the ground, and free to go", not anchored(diver) and diver:GetAttribute("Turtle") == nil and near(diver.Character:FindFirstChild("HumanoidRootPart").Position.Y, 3.2, 0.3))
	check(`every screen can draw the turtle's way, {rode}, {off}`, rode > 20 and off < 0.01 and diver.Character.PrimaryPart:GetAttribute("Trip") == nil)
	check("it costs no health", hurt == 0 and diver.Character:FindFirstChildOfClass("Humanoid").Health > 0)
	pass(0.1)
	check("and there it is full again in no time", diver:GetAttribute("Air") >= 30)
	pass(4)
	check("a bell fills to the top", diver:GetAttribute("Air") == 60)

	-- Dome, capsule and vent.
	move(diver, ax, az)
	pass(20)
	local home = plan.homes[1]
	move(diver, home.x, home.z)
	pass(4.2)
	check("a dome fills too", diver:GetAttribute("Air") == 60)
	fell[1] = true
	local left = diver:GetAttribute("Air")
	pass(5)
	check("a dome that fell down gives none", diver:GetAttribute("Air") <= left - 4)
	fell[1] = nil
	move(diver, ax, az)
	pass(20)
	move(diver, 0, 2)
	pass(4.2)
	check("and the capsule", diver:GetAttribute("Air") == 60)
	check("no wading aboard", diver:GetAttribute("Wade") == nil)
	move(diver, ax, az)
	pass(40)
	local vent
	for _, piece in plan.pieces do
		if piece.kind == "BubbleVent" then
			vent = piece
			break
		end
	end
	-- Wait for a moment just before vent one blows.
	while Deep.blow(1000 + clock + 0.2, 1) == nil or Deep.blow(1000 + clock - 0.1, 1) ~= nil do
		move(diver, ax, az)
		pass(0.1)
		if diver:GetAttribute("Air") < 10 then
			move(diver, 0, 2)
			pass(2)
			move(diver, ax, az)
		end
	end
	local before = diver:GetAttribute("Air")
	move(diver, vent.x + 2, vent.z)
	pass(1.5)
	local after = diver:GetAttribute("Air")
	check("a column gives fifteen seconds, once", after >= math.min(60, before + 12) and after <= math.min(60, before + 15))

	-- Two share.
	local friend = crew(2, bx, bz)
	move(diver, 0, 2)
	pass(5)
	move(diver, ax, az)
	move(friend, bx, bz)
	pass(30)
	local mine, theirs = diver:GetAttribute("Air"), friend:GetAttribute("Air")
	move(diver, 0, 2)
	pass(3)
	move(diver, bx + 30, bz)
	pass(1)
	check("apart, nothing passes", math.abs(friend:GetAttribute("Air") - (theirs - 4)) <= 1)
	move(diver, bx + 5, bz)
	local low, high = friend:GetAttribute("Air"), diver:GetAttribute("Air")
	pass(2)
	check("side by side the one with more gives five a second", math.abs(friend:GetAttribute("Air") - (low + 8)) <= 1.5 and math.abs(diver:GetAttribute("Air") - (high - 12)) <= 1.5)
	pass(8)
	check("until both have the same", math.abs(friend:GetAttribute("Air") - diver:GetAttribute("Air")) <= 1)

	-- Air out of a safe, see LootLife: once, and never more than full.
	move(diver, bx + 60, bz)
	pass(4)
	local thin = diver:GetAttribute("Air")
	diver:SetAttribute("LootAir", 20)
	pass(0.2)
	check("a safe gives twenty seconds, once", math.abs(diver:GetAttribute("Air") - math.min(60, thin + 20)) <= 1 and diver:GetAttribute("LootAir") == nil)
	diver:SetAttribute("LootAir", 500)
	pass(0.2)
	check("and never more than full", diver:GetAttribute("Air") <= 60)
	move(diver, bx + 5, bz)
	pass(20)

	-- Taken by something: the breath is held, nothing drifts them.
	diver:SetAttribute("Frozen", true)
	local kept = diver:GetAttribute("Air")
	move(friend, ax, az)
	pass(10)
	check("a block of ice loses no air", diver:GetAttribute("Air") == kept and not diver:GetAttribute("Turtle"))
	diver:SetAttribute("Frozen", nil)

	-- Currents and clam.
	local lane = plan.tide[1]
	move(diver, (lane.x + lane.tx) / 2, (lane.z + lane.tz) / 2)
	pass(0.1)
	local stream = diver:GetAttribute("Stream")
	check("a current pushes at twelve", stream ~= nil and near(stream.Magnitude, 12, 0.1))
	diver:SetAttribute("Clammed", 1000 + clock + Deep.ClamHeld)
	pass(1)
	check("the clam holds", diver:GetAttribute("Wade") == 0 and diver.Character:FindFirstChildOfClass("Humanoid").JumpHeight == 0 and diver:GetAttribute("Stream") == nil)
	pass(2.5)
	check("for three seconds only", diver:GetAttribute("Wade") == 0.8 and diver.Character:FindFirstChildOfClass("Humanoid").JumpHeight == 14.4 and diver:GetAttribute("Clammed") == nil)

	-- The turtle's passenger is never left anchored.
	local function empty(player: any, spot: { number })
		move(player, spot[1], spot[2])
		for _ = 1, 1400 do
			pass(0.1)
			if player:GetAttribute("Turtle") then
				return
			end
			-- Somebody else near would give air.
		end
		check("the turtle came", false)
	end
	move(friend, 0, 2)
	empty(diver, { ax, az })
	diver:SetAttribute("Pawed", true)
	pass(0.2)
	check("a tiger takes them: not anchored", not anchored(diver) and diver:GetAttribute("Turtle") == nil)
	diver:SetAttribute("Pawed", nil)
	empty(diver, { ax, az })
	diver:SetAttribute("Detention", true)
	pass(0.2)
	check("detention anchors on its own, the turtle leaves that alone", anchored(diver) and diver:GetAttribute("Turtle") == nil)
	diver:SetAttribute("Detention", nil)
	diver.Character:FindFirstChild("HumanoidRootPart").Anchored = false
	empty(diver, { ax, az })
	diver.Character:FindFirstChildOfClass("Humanoid").Health = 0
	pass(0.2)
	check("out on the way: not anchored", not anchored(diver) and diver:GetAttribute("Turtle") == nil)
	diver.Character:FindFirstChildOfClass("Humanoid").Health = 100
	pass(0.2)
	check("and comes back with full lungs", diver:GetAttribute("Air") >= 59)
	empty(diver, { ax, az })
	local root = diver.Character:FindFirstChild("HumanoidRootPart")
	diver.Parent = nil
	pass(0.2)
	check("leaving on the way: not anchored", root.Anchored == false)

	-- What floats.
	local kind
	for one, row in Treasures.Rows do
		if row.place == "Underwater" and row.catch == "Float" then
			kind = one
		end
	end
	check("the treasure of the deep floats", kind ~= nil)
	-- In the middle of a current, where the water is open.
	local band = plan.tide[1]
	local open = field.walk(plan, 2)
	for _, t in { 0.5, 0.45, 0.55, 0.4, 0.6, 0.35, 0.65 } do -- the nearest to its middle where nothing stands
		ax, az = math.round((band.x + (band.tx - band.x) * t) / 2) * 2, math.round((band.z + (band.tz - band.z) * t) / 2) * 2
		if open[at(ax, az)] ~= nil then
			break
		end
	end
	check("that spot is open", field.walk(plan, 2)[at(ax, az)] ~= nil)
	items = { [1] = { kind = kind, place = "World" }, [2] = { kind = "Stapler", place = "World" } }
	lying = { { id = 1, position = V.new(-ax, 0.6, az), heavy = false }, { id = 2, position = V.new(-ax, 0.6, az), heavy = false } }
	pass(1)
	check("what has lain there from the start stays put", #floated == 0)
	items[1].place, items[2].place = "Hand", "Hand"
	lying = {}
	pass(0.2)
	items[1].place, items[2].place = "World", "World"
	lying = { { id = 1, position = V.new(-ax, 0.6, az), heavy = false }, { id = 2, position = V.new(-ax, 0.6, az), heavy = false } }
	table.clear(returned)
	pass(3)
	local top, slid = 0, false
	for _, one in floated do
		check("only the treasure rises, the rest slides along the floor", one.id == 1 or one.at.Y < 0.5)
		slid = slid or one.id == 2
		top = math.max(top, one.at.Y)
	end
	check("the current takes along what was let go of", slid)
	check("it rises to eight", #floated > 0 and near(top, 7.9, 0.2))
	pass(3.5)
	local down = returned[1]
	check("and comes down after six seconds, where somebody can walk", down ~= nil and near(down.Y, -0.1, 0.2) and field.walk(plan, 2)[at(math.round(-down.X / 2) * 2, math.round(down.Z / 2) * 2)] ~= nil)
	check("it drifted on the way", down ~= nil and (down - V.new(-ax, down.Y, az)).Magnitude > 3)
	items[1].place = "Hand"
	lying = {}
	pass(0.2)
	items[1].place = "World"
	lying = { { id = 1, position = V.new(0, 0.6, 2), heavy = false } }
	table.clear(floated)
	pass(1)
	check("aboard it stays where it is put", #floated == 0)

	-- The whale.
	move(friend, ax, az)
	pass(20)
	items = {}
	lying = { { id = 7, position = V.new(0, 0.6, 200), heavy = false }, { id = 8, position = V.new(0, 0.6, 300), heavy = false } }
	table.clear(returned)
	table.clear(floated)
	folder:SetAttribute("SongX", 0)
	folder:SetAttribute("SongZ", 195)
	folder:SetAttribute("Song", 1000 + clock)
	pass(0.2)
	check("the song fills everybody", friend:GetAttribute("Air") >= 59)
	pass(3.1)
	local moved = returned[7]
	check("loot under it drifts forty towards the capsule", moved ~= nil and near(moved.Z, 160, 8))
	check("onto a spot somebody can walk to", moved ~= nil and field.walk(plan, 2)[at(-moved.X, moved.Z)] ~= nil)
	check("loot further off stays", returned[8] == nil)
	lying = {}
	table.clear(returned)
	pass(4)
	check("once only", next(returned) == nil)

	-- The end, and a second round.
	empty(friend, { bx, bz })
	act.unload(now)
	check("cleaned up", not anchored(friend) and friend:GetAttribute("Turtle") == nil and friend:GetAttribute("Air") == nil and friend:GetAttribute("Wade") == nil and friend:GetAttribute("Stream") == nil)
	check("and jumps as on land again", friend.Character:FindFirstChildOfClass("Humanoid").JumpHeight == 7.2)
	folder:SetAttribute("Song", nil)
	clock += 100
	now.map.folder = here.make("Folder", "ContractMap")
	act.load(now)
	move(friend, bx, bz)
	pass(1)
	check("the second round starts with sixty", friend:GetAttribute("Air") >= 58 and not friend:GetAttribute("Turtle"))
	act.unload(now)
	check("nothing went wrong on the way", #here.errors == 0)

	return `underwater: {checks} checks, {if next(failed) then "" else "0 failed"}{(function()
		local bad = {}
		for rule, n in failed do
			table.insert(bad, `{rule} x{n}`)
		end
		table.sort(bad)
		return if #bad > 0 then "\nFAILED: " .. table.concat(bad, " | ") else ""
	end)()}`
end
