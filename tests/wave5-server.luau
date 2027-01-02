--!strict
-- Wave five on the pretend server: the potato, egg and teddy in somebody's arms, gold and the dance, and that a new contract starts clean.
return function(theatre: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and #failed < 30 then
			table.insert(failed, rule)
		end
	end
	local here = theatre(true)
	local base = "src/run/server/"
	local V, CF = here.Vector3, here.CFrame
	local told, pins, noises = {} :: { any }, {} :: { number }, {} :: { any }
	local held: any = nil
	local published, olds = 0, {} :: { [number]: boolean }
	local items: { [number]: any } = {}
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
	here.stand(base .. "Services/CreatureService.luau", { Wards = {}, Hunters = function()
		return {}
	end, Look = function()
		return nil
	end, Pin = function(seconds)
		table.insert(pins, seconds)
	end, Noise = function(_, _, loud)
		table.insert(noises, loud)
	end, Warm = function()
		return false
	end })
	here.stand(base .. "Services/StorageService.luau", { Held = function()
		return held
	end, Ledger = function()
		return { items = items }
	end, Lying = function()
		return {}
	end, Publish = function()
		published += 1
	end, Refresh = function() end, Gild = function(item, value)
		item.value = value
		published += 1
	end, Old = function(id)
		return olds[id] == true
	end })
	here.stand(base .. "Ledger.luau", { get = function(_, id)
		return items[id]
	end })
	here.stand(base .. "Services/StateService.luau", { Tell = function(player, why)
		table.insert(told, `{player.Name} {why}`)
	end })
	for _, name in { "StrikeService", "SmashService", "AilmentService" } do
		here.stand(base .. `Services/{name}.luau`, { Load = function() end, Unload = function() end, Step = function() end, Watch = function() end, Legs = function()
			return 1
		end })
	end
	local state = here.make("Configuration", "RunState", here.replicated)
	local ann = here.join(1, "Ann", V.new(0, 3, 60))
	local root = ann.Character.PrimaryPart
	root.Size = V.new(2, 2, 1)
	ann.Character.GetScale = function()
		return 1
	end
	root.AssemblyLinearVelocity = V.zero
	root.CFrame = CF.new(root.Position)
	local folder = here.make("Folder", "ContractMap", here.workspace)
	local map = { folder = folder, plan = nil, place = function(at)
		return CF.new(-at.X, at.Y, at.Z)
	end }

	local Tricks = here.load(base .. "Services/TrickService.luau")
	local drops, clock = 0, 100
	Tricks.Drop = function()
		drops += 1
	end
	local function carry(target: string): any
		local model = here.make("Model", target, folder)
		local body = here.make("Part", "Body", model)
		body.Position = V.new(0, 3, 60)
		model.PrimaryPart = body
		Tricks.Load(map, target, model, 1, 1)
		Tricks.Look().last = clock
		drops = 0
		return model
	end
	local function go(seconds: number, who: any)
		for _ = 1, math.round(seconds * 10) do
			here.run(0.1)
			clock += 0.1
			Tricks.Step(clock, if who then "Carried" else "Floor", who)
		end
	end

	carry("Potato")
	go(6.8, ann)
	check("six seconds are fine", drops == 0)
	go(0.5, ann)
	check("after seven it has to go", drops == 1 and table.find(told, "Ann HotPotato"))
	check("nobody takes it while it cools", not Tricks.Lift(ann))
	go(4.2, nil)
	check("cool again", Tricks.Lift(ann))

	local egg = carry("NestEgg")
	local laid = 0
	Tricks.Relay = function()
		laid += 1
	end
	local hatched: any = nil
	Tricks.Hatch = function(player)
		hatched = player
	end
	go(0.2, ann)
	for _ = 1, 3 do
		Tricks.Struck(ann)
		go(2, ann)
	end
	check("three hits scramble it and a new one is laid", laid == 1 and drops == 1 and table.find(told, "Ann Scrambled"))
	go(91, ann)
	check("carried with care it hatches", hatched == ann and egg:GetAttribute("Hatched") and Tricks.Bonus() > 0)

	-- Running into something. Both arms are full, so a sprint is as fast as a walk.
	local shell = carry("NestEgg")
	rawset(here.workspace, "Raycast", function()
		return {}
	end)
	local function bump(gait: string, speed: number)
		ann:SetAttribute("Gait", if gait == "Sprint" then "Walk" else gait) -- nobody sprints with full arms, but they may try
		ann:SetAttribute("Hurry", gait == "Sprint" or nil)
		root.AssemblyLinearVelocity = V.new(0, 0, speed)
		go(1.6, ann)
		root.AssemblyLinearVelocity = V.zero
		go(0.2, ann)
	end
	bump("Walk", 12)
	bump("Walk", 13.8)
	bump("Sneak", 8)
	check("walking and sneaking into a wall are safe", (shell:GetAttribute("Cracks") or 0) == 0)
	bump("Sprint", 12)
	check("sprinting into it cracks the egg", shell:GetAttribute("Cracks") == 1)

	carry("Teddy")
	noises = noises
	local before = #noises
	go(5.5, nil)
	check("on the floor it cries", #noises > before and noises[#noises] == 90)
	check("not shielding what is not held", not Tricks.Shield(ann))
	go(0.2, ann)
	check("it takes the hit, also one from the floor", Tricks.Braces(ann) and drops == 1)
	go(0.2, ann)
	check("but not the next one straight away", not Tricks.Shield(ann))
	Tricks.Unload()
	check("nothing is left", Tricks.Look() == nil and not Tricks.Shield(ann) and Tricks.Bonus() == 0)

	local Problems = here.load(base .. "Services/ProblemService.luau")
	local sheet = { twists = { "Gold", "Dance" }, seed = 4 }
	Problems.Load(map, sheet, {})
	check("no statue before the doors open", not Problems.Golden(ann))
	local t = 2000
	Problems.Open(t)
	items[1] = { id = 1, kind = "Mug", value = 10, owner = 1 }
	held = items[1]
	Problems.Step(t + 0.1)
	Problems.Step(t + 0.2)
	check("held loot is worth half more, once", items[1].value == 15 and ann:GetAttribute("Golden") == 1)
	check("and slows", Problems.Legs(ann) < 1)
	check("one statue each", Problems.Golden(ann) and not Problems.Golden(ann))
	local function pick(id: number, value: number, z: number)
		root.Position = V.new(0, 3, z)
		items[id] = { id = id, kind = "Mug", value = value, owner = 1 }
		held = items[id]
		Problems.Step(t + 0.3)
		held = nil
	end
	local shown = published
	pick(2, 10, -5)
	check("nothing turns aboard", items[2].value == 10)
	held = items[2]
	root.Position = V.new(0, 3, 60)
	Problems.Step(t + 0.4)
	check("nor when carried out again", items[2].value == 10)
	olds[3] = true
	pick(3, 10, 60)
	check("nor what was brought from an earlier contract", items[3].value == 10)
	pick(4, 10, 60)
	items[5] = { id = 5, kind = "ToolGlove", value = 10, owner = 1 }
	held = items[5]
	Problems.Step(t + 0.3)
	check("a tool stays a tool", items[5].value == 10)
	check("screens are told of the new value", items[4].value == 15 and published > shown)
	root.Position = V.new(0, 3, 60)
	held = nil
	for i = 1, 600 do
		Problems.Step(t + i * 0.1)
	end
	check("a song stops the hunt", #pins >= 1 and pins[1] > 7)
	check("standing still at the end is seen", table.find(told, "Ann Spotlit") and table.find(noises, 2000))
	Problems.Unload()
	check("a new contract starts clean", not ann:GetAttribute("Golden") and not ann:GetAttribute("Dancing") and not ann:GetAttribute("Spotlit") and not Problems.Golden(ann))
	check("no errors", #here.errors == 0)
	if #here.errors > 0 then
		table.insert(failed, here.errors[1])
	end
	-- The frog spits out behind itself, unless there is a wall.
	local free = false
	for _, name in { "ProblemService", "StrikeService" } do
		here.stand(base .. `Services/{name}.luau`, {})
	end
	here.stand(base .. "Services/SmashService.luau", {})
	here.stand(base .. "Services/CreatureService.luau", { Map = function(at)
		return -at.X, at.Z
	end, Closest = function()
		return { x = 0, z = 60, yaw = 0 }, {}
	end, World = function(x, z)
		return V.new(-x, 0, z)
	end, Free = function()
		return free
	end })
	local Curse = here.load(base .. "Services/CurseService.luau")
	Curse.Load(map, nil, Random.new(1))
	rawset(ann.Character, "PivotTo", function(_: any, at: any)
		root.Position = at.Position
	end)
	root.Position = V.new(0, 3, 75)
	root.CFrame = CF.new(root.Position)
	Curse.Struck(ann, "Tongued")
	check("never into a wall", root.Position.Z == 75)
	free = true
	ann:SetAttribute("ClauseSafe", here.workspace:GetServerTimeNow() + 1)
	Curse.Struck(ann, "Tongued")
	check("nor whoever the immortality clause has just saved", root.Position.Z == 75)
	ann:SetAttribute("ClauseSafe", nil)
	Curse.Struck(ann, "Tongued")
	check(`behind the frog where there is room`, root.Position.Z == 55)

	return (if #failed > 0 then "FAILED " .. table.concat(failed, "\nFAILED ") .. "\n" else "") .. `{checks - #failed} passed, {#failed} failed`
end
