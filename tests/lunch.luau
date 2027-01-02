--!strict
return function(Lunch: any, theatre: any, base: any): string
	local checks = 0
	local function check(name: string, pass: any)
		assert(pass, name)
		checks += 1
	end
	check("door", Lunch.refuse(16, 30, 100) == "GearHome")
	check("closing", Lunch.refuse(17, 20, 100) == "GearLate")
	check("overlap", Lunch.refuse(17, 21, 64) == "GearLunch")
	check("separate", not Lunch.refuse(17, 21, 65))
	local giant = { mind = { nextAt = 1 }, lunch = 0 }
	for i = 1, 4 do check("one giant step in four", Lunch.skip(giant, 1) == (i < 4)) end
	check("giant deadline", giant.mind.nextAt == 4)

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
	here.stand("src/common/server/Perks.luau", { loadout = function()
		return { Skill1 = { id = "LunchBreak", grade = 1 } }
	end })
	local State, Capsule = here.load(S .. "StateService.luau"), here.load(S .. "CapsuleService.luau")
	here.floor = Capsule.Threshold.Y
	State.Init()
	local Creatures = here.load(S .. "CreatureService.luau")
	local Gear, Strike = here.load(S .. "GearService.luau"), here.load(S .. "StrikeService.luau")
	local Layout = here.load(server .. "Open/Field.luau").of("City")
	local plan = Layout.plan(1)
	local folder = here.make("Folder", "ContractMap", here.workspace)
	local function place(at: any): any
		return Capsule.Threshold * CF.new(-at.X, at.Y, at.Z)
	end
	local map = { id = "City", plan = plan, layout = Layout, folder = folder, homes = {}, place = place }
	Creatures.Start()
	Creatures.Load(map, 1, 1, {}, { id = "Zombie", form = "Whole", scale = 1, size = "Usual" }, "Chicken", 1)
	Creatures.Open()
	Strike.Load(map)
	local hunter = Creatures.Hunters()[1].hunter
	local mind = hunter.mind
	local center = place(V.new(0, 3, 70))
	local function join(id: number, x: number)
		local player = here.join(id, "Worker" .. id, center.Position + V.new(x, 0, 0))
		local human = player.Character:FindFirstChildOfClass("Humanoid")
		player.Character.PrimaryPart.Size, human.HipHeight, human.FloorMaterial = V.new(2, 2, 1), 2, here.Enum.Material.Wood
		return player
	end
	local ann, ben, cam = join(1, -10), join(2, 32), join(3, 32.01)
	local function clock(): number return here.workspace:GetServerTimeNow() end
	local threshold = Capsule.Threshold
	local deadline = clock() + 100
	local function reset()
		Gear.Load(map)
		Gear.Open(function() return deadline end)
	end
	local function advance(dt: number)
		here.now += dt
		Gear.Step(clock())
	end
	local function cast(player: any)
		Gear.Use(player, "Skill1", 0, 0)
	end
	reset()
	local start = clock()
	cast(ann)
	cast(ben)
	check("second cast refused", not ben:GetAttribute("ReadySkill1"))
	advance(1.45)
	check("wind-up", not ben:GetAttribute("LunchBy"))
	ann.Character:PivotTo(center)
	hunter.model:PivotTo(center)
	mind.mode, mind.since, mind.until_ = "Windup", Creatures.Clock(), Creatures.Clock() + 0.7
	local x, z, since = mind.x, mind.z, mind.since
	local hits, farHits = 0, 0
	Strike.Hit = function(_, _, why)
		if why == "Outside" then farHits += 1 else hits += 1 end
	end
	Strike.Add({ kind = "Lava", x = -40, z = 70, radius = 5, lands = start + 1.85, lasts = 4, hurts = 10, why = "Outside" })
	local puddle = Strike.Add({ kind = "Lava", x = 0, z = 70, radius = 6, lands = start + 1.85, lasts = 4, hurts = 10, why = "Lava" })
	advance(0.06)
	local pin = here.workspace:FindFirstChild("GearWorld"):FindFirstChild("LunchBreak")
	check("HIT center and reach", pin and pin.Position == center.Position and pin:GetAttribute("Reach") == 32)
	check("32 included", ben:GetAttribute("LunchBy") == 1 and ben.Character.PrimaryPart.Anchored)
	check("outside and caster free", not cam:GetAttribute("LunchBy") and not ann:GetAttribute("LunchBy"))
	check("hunter caught", hunter.model:GetAttribute("LunchBy") == 1)
	check("no damage or action", Gear.Takes(ben, nil) and not here.load(server .. "Body.luau").near(ben, center.Position, 50))
	local late = join(4, 0)
	cam.Character:PivotTo(center)
	ann.Character:PivotTo(center + V.new(40, 0, 0))
	advance(1)
	Strike.Step(clock())
	check("puddle waits", puddle and hits == 0)
	check("outside puddle runs", farHits > 0)
	check("no recapture", not late:GetAttribute("LunchBy") and not cam:GetAttribute("LunchBy") and pin.Position == center.Position)
	Creatures.Carry(hunter, x + 9, z)
	Creatures.Noise("Clatter", center.Position, 500)
	for _ = 1, 20 do here.heartbeat:Fire(0.0501) end
	check("mind still", mind.x == x and mind.z == z and mind.since == since and mind.mode == "Windup")
	local old = ben.Character.PrimaryPart
	ben.Character:FindFirstChildOfClass("Humanoid").Health = 0
	advance(0.1)
	check("death releases", not old.Anchored and not ben:GetAttribute("LunchBy"))
	Gear.Drop(ben)
	here.quit(ben)
	ben = join(2, 0)
	advance(0.1)
	check("return free", not ben:GetAttribute("LunchBy") and not ben.Character.PrimaryPart.Anchored)
	advance(2.8)
	check("normal end", not pin.Parent and not hunter.model:GetAttribute("LunchBy"))
	check("wind-up has time left", math.abs(mind.until_ - Creatures.Clock() - 0.7) < 0.001)
	check("capsule and deadline unchanged", math.abs(deadline - clock() - 94.49) < 0.01 and Capsule.Threshold == threshold)
	Strike.Step(clock())
	check("no immediate hit", hits == 0 and puddle:GetAttribute("Lands") > clock())
	advance(0.5)
	Strike.Step(clock())
	check("puddle goes on", hits > 0)
	ann.Character:PivotTo(center)
	reset()
	cast(ann)
	advance(1.55)
	Gear.Drop(ann)
	check("caster leaves", not ben.Character.PrimaryPart.Anchored and not Gear.Takes(ben, nil))
	reset()
	cast(ann)
	advance(1.55)
	ann.Character:FindFirstChildOfClass("Humanoid").Health = 0
	advance(0.1)
	check("caster dies", not ben.Character.PrimaryPart.Anchored and not cam:GetAttribute("LunchBy"))
	ann.Character:FindFirstChildOfClass("Humanoid").Health = 100
	reset()
	cast(ann)
	advance(1.55)
	Gear.Drop(ben)
	check("friend leaves", not ben.Character.PrimaryPart.Anchored and cam:GetAttribute("LunchBy") == 1)
	reset()
	check("new contract", not cam.Character.PrimaryPart.Anchored and not cam:GetAttribute("LunchBy") and not ann:GetAttribute("ReadySkill1"))
	return `{checks} checks, 0 failed`
end
