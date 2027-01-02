--!strict
-- What loot does to a real monster: a real zombie in the real city with its real brain, and the real service between them.
return function(theatre: any, base: any): string
	local log, failed, passed = {}, 0, 0
	local function test(name: string, run: () -> ())
		local ok, err = pcall(run)
		if ok then
			passed += 1
		else
			failed += 1
			table.insert(log, `FAILED {name}: {err}`)
		end
	end
	local here = theatre(false)
	setmetatable(here.services, { __index = function()
		return setmetatable({}, { __index = function(_, what: string): any
			return if string.find(what, "Added$") or string.find(what, "Removed$") then here.signal() else function() end
		end })
	end })
	here.workspace.Terrain = { FillBlock = function() end, Clear = function() end }
	here.replicated.Contracts = base
	local V, CF = here.Vector3, here.CFrame
	local server = "src/run/server/"
	local S = server .. "Services/"
	here.stand("src/run/shared/LootArt.luau", { make = function(kind)
		local part = here.make("Part", kind)
		part.Size, part.Anchored = V.new(1, 1, 1), true
		return part
	end, height = function()
		return 1
	end, size = function()
		return V.new(1, 1, 1)
	end, scale = function()
		return 1
	end, ready = function()
		return true
	end })
	local State, Capsule = here.load(S .. "StateService.luau"), here.load(S .. "CapsuleService.luau")
	local floor = Capsule.Threshold.Y
	here.floor = floor
	State.Init()
	local Creatures, Storage = here.load(S .. "CreatureService.luau"), here.load(S .. "StorageService.luau")
	local Life = here.load(S .. "LootLifeService.luau")
	local Field = here.load(server .. "Open/Field.luau").of("City")
	local plan = Field.plan(1)
	local folder = here.make("Folder", "ContractMap", here.workspace)
	local function place(at: any): any
		return Capsule.Threshold * CF.new(-at.X, at.Y, at.Z)
	end
	local map = { id = "City", plan = plan, layout = Field, folder = folder, homes = {}, place = place }
	here.ray = function(from: any, way: any): any
		return if way.Y < -1 and from.Y >= floor then { Position = V.new(from.X, floor, from.Z), Distance = from.Y - floor } else nil
	end
	Creatures.Start()
	local player: any, item: any, mind: any, x: number, z: number
	local AT = V.new(0, 3, 70)
	local id = 0
	local function clock(): number
		return here.workspace:GetServerTimeNow()
	end
	local function go(seconds: number)
		for _ = 1, math.ceil(seconds / 0.05) do
			here.now += 0.05
			here.heartbeat:Fire(0.05)
			Life.Step(clock())
		end
	end
	local function away(): number
		return math.sqrt((mind.x - x) ^ 2 + (mind.z - z) ^ 2)
	end
	-- One person with this thing in the road, and the zombie so far in front of them.
	local function begin(kind: string, far: number)
		if player then
			here.quit(player)
		end
		for _, one in Storage.Ledger().items do
			Storage.Eat(one.id)
		end
		Creatures.Unload()
		Creatures.Load(map, 1, 1, {}, { id = "Zombie", form = "Whole", scale = 1, size = "Usual" }, "Chicken", 1)
		Creatures.Open()
		Life.Open(map)
		id += 1
		player = here.join(id, `Worker{id}`, place(AT).Position)
		local human, root = player.Character:FindFirstChildOfClass("Humanoid"), player.Character.PrimaryPart
		root.Size, human.HipHeight, human.FloorMaterial, human.Sit = V.new(2, 2, 1), 2, here.Enum.Material.Wood, false
		root.AssemblyLinearVelocity = V.new(0, 0, 0)
		player:SetAttribute("Slot", 1)
		item = Storage.Spawn(kind, 100, place(V.new(AT.X, 0.5, AT.Z)), nil, true)
		item.value = 100
		assert(Storage.Grab(player, item.id), "not picked up")
		x, z = Creatures.Map(root.Position)
		mind = Creatures.Hunters()[1].hunter.mind
		mind.x, mind.z = x, z + far
		Life.Step(clock())
		here.now += 0.6
		Life.Step(clock())
	end
	local function use()
		-- along the map's Z, whatever way the capsule looks
		local way = (place(V.new(0, 0, 10)).Position - place(V.new(0, 0, 0)).Position).Unit
		assert(Life.Use(player, item.id, math.atan2(way.X, way.Z)), "no answer")
		assert(item.value < 100, "it cost nothing, so it did nothing")
	end

	test("a horn blows it back", function()
		begin("CityLoud", 9)
		local before = away()
		use()
		assert(away() > before + 8, `{before} and then {away()}`)
	end)
	test("a hubcap knocks it over, and after a moment it is up again", function()
		begin("CityRoll", 14)
		use()
		local mode = mind.mode
		assert(mode == "Rest" or mode == "Stunned", mode)
		local was = away()
		go(1)
		assert(math.abs(away() - was) < 0.5, "it walks on lying down")
		go(6)
		assert(mind.mode ~= mode or away() ~= was, "it never gets up")
	end)
	test("one beside the way is not hit", function()
		begin("CityRoll", 14)
		mind.x += 9
		use()
		assert(mind.mode ~= "Rest" and mind.mode ~= "Stunned", mind.mode)
	end)
	test("whoever pays is left alone for three seconds", function()
		begin("CityHeavy", 12)
		use()
		local was = away()
		go(2.5)
		assert(math.abs(away() - was) < 0.5, "it does not wait")
		go(8)
		assert(math.abs(away() - was) > 1, "it waits for ever")
	end)
	test("a plant is not seen, and a plant that walks is", function()
		-- Somewhere in the open, where nothing stands between them
		local function looks(): boolean
			for _ = 1, 12 do
				mind.yaw = math.atan2(x - mind.x, z - mind.z)
				go(0.1)
				if mind.target then
					return true
				end
			end
			return false
		end
		for _, spot in { V.new(0, 3, 70), V.new(0, 3, 90), V.new(20, 3, 60), V.new(-20, 3, 60), V.new(40, 3, 80), V.new(-40, 3, 80), V.new(0, 3, 120) } do
			AT = spot
			begin("Plant", 14)
			if looks() then
				break
			end
		end
		AT = V.new(0, 3, 70)
		assert(mind.target == player.UserId, "it never saw anybody, so this proves nothing")
		use()
		go(0.1)
		assert(mind.target ~= player.UserId, "it still sees the plant")
		go(3)
		assert(mind.target ~= player.UserId, "it sees the plant again")
		player.Character:PivotTo(CF.new(player.Character.PrimaryPart.Position + V.new(3, 0, 0)))
		go(0.3)
		x, z = Creatures.Map(player.Character.PrimaryPart.Position)
		mind.x, mind.z = x, z + 12
		Life.Step(clock())
		looks()
		assert(mind.target == player.UserId, "it never sees them again")
	end)
	test("what calls over there brings it there, and not here", function()
		begin("ReplyAll", 5)
		mind.x, mind.z = x, z + 90 -- it stands beyond the place that rings
		player:SetAttribute("LootHidden", true)
		use()
		local rings = z + 45
		local best = math.huge
		for _ = 1, 20 do
			go(0.25)
			player:SetAttribute("LootHidden", true)
			best = math.min(best, math.abs(mind.z - rings) + math.abs(mind.x - x))
		end
		assert(best < 40, `it came within {best} studs, and had 45 to go`)
	end)
	test("a puddle throws it once", function()
		begin("DesertHeavy", 30)
		use()
		mind.x, mind.z = x, z + 10
		go(0.3)
		assert(mind.mode == "Rest" or mind.mode == "Stunned", mind.mode)
		assert(not folder:FindFirstChild("Mess"), "the puddle is still there")
	end)
	test("nothing went wrong on the way", function()
		assert(#here.errors == 0, here.errors[1])
	end)
	table.insert(log, `{passed} checks, {failed} failed`)
	return table.concat(log, "\n")
end
