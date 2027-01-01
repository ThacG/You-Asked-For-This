--!strict
-- Wave six on the pretend server: the four things in somebody's arms, and that a new contract starts clean.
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
	local told, noises, bows, wants = {} :: { any }, {} :: { any }, 0, 0
	local pins, moves, tumbles = {} :: { number }, {} :: { any }, 0
	local hunters: { any } = {}
	local lying: { any } = {}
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
		return hunters
	end, Tumble = function()
		tumbles += 1
	end, Pin = function(seconds)
		table.insert(pins, seconds)
	end, Look = function()
		return nil
	end, Confine = function() end, Noise = function(_, _, loud)
		table.insert(noises, loud)
	end, Warm = function()
		return false
	end, Bow = function()
		bows += 1
	end, Want = function()
		wants += 1
	end })
	here.stand(base .. "Services/StorageService.luau", { Held = function()
		return nil
	end, Lying = function()
		return lying
	end, Return = function(id, at)
		table.insert(moves, { id = id, at = at })
	end })
	here.stand(base .. "Ledger.luau", {})
	here.stand(base .. "Services/StateService.luau", { Tell = function(player, why)
		table.insert(told, `{player.Name} {why}`)
	end })
	for _, name in { "StrikeService", "SmashService", "AilmentService" } do
		here.stand(base .. `Services/{name}.luau`, { Load = function() end, Unload = function() end, Step = function() end, Watch = function() end, Breach = function() end, Legs = function()
			return 1
		end })
	end
	local ann = here.join(1, "Ann", V.new(0, 3, 60))
	local ben = here.join(2, "Ben", V.new(6, 3, 60))
	for _, who in { ann, ben } do
		local root = who.Character.PrimaryPart
		root.Size = V.new(2, 2, 1)
		root.AssemblyLinearVelocity = V.zero
		root.CFrame = CF.new(root.Position)
	end
	local folder = here.make("Folder", "ContractMap", here.workspace)
	local map = { folder = folder, plan = nil, id = "Supermarket", place = function(at)
		return CF.new(-at.X, at.Y, at.Z)
	end }

	local Tricks = here.load(base .. "Services/TrickService.luau")
	local drops, clock, light = 0, 100, {} :: { [any]: boolean }
	Tricks.Drop = function()
		drops += 1
	end
	Tricks.Light = function(player, on)
		light[player] = on or nil
	end
	local model: any
	local function carry(target: string)
		model = here.make("Model", target, folder)
		local body = here.make("Part", "Body", model)
		body.Position = V.new(0, 3, 60)
		model.PrimaryPart = body
		Tricks.Load(map, target, model, 1, 1)
		Tricks.Look().last = clock
		drops = 0
		table.clear(told)
	end
	local function go(seconds: number, who: any, where: string?)
		for _ = 1, math.round(seconds * 10) do
			here.run(0.1)
			clock += 0.1
			Tricks.Step(clock, where or if who then "Carried" else "Floor", who)
		end
	end
	local function said(what: string): number
		local n = 0
		for _, line in told do
			n += if string.find(line, what, 1, true) then 1 else 0
		end
		return n
	end

	carry("LuckyBlock")
	go(40, nil)
	check("nothing happens before somebody picks it up", said("Lucky") == 0)
	go(24, ann)
	check("nothing for 25 seconds", said("Lucky") == 0)
	go(2, ann)
	check("then there is one surprise", said("Ann Lucky") == 1)
	go(128, ann)
	check("six surprises, half good", said("Ann Lucky") == 6 and said("Ann LuckySweets") == 1 and said("Ann LuckyHop") == 1 and said("Ann LuckyGlue") == 1)
	check("whoever nothing happened to is not told", said("Ben LuckyHop") == 0 and said("Ben LuckyGlue") == 0 and said("Ben LuckyCall") == 1)
	go(1, nil, "Aboard")
	check("it opens once at the capsule", said("Ann LuckyOpen") == 1 and Tricks.Bonus() > 0 and Tricks.Bonus() <= 0.15)
	carry("LuckyBlock")
	check("and a new contract starts clean", Tricks.Bonus() == 0 and next(light) == nil)

	carry("Umbrella")
	check("nobody but the carrier opens it", not Tricks.Toggle(ann))
	go(0.2, ann)
	check("closed it is slim", model:GetAttribute("Build") < 0.5)
	check("closed, a meteor gets through", not Tricks.Shades(ann, "Meteor"))
	check("the carrier opens it", Tricks.Toggle(ann) and not Tricks.Toggle(ben))
	go(0.2, ann)
	check("open it is wide", model:GetAttribute("Build") == 1)
	check("open: slow fall", ann:GetAttribute("Glide") == true and not ben:GetAttribute("Glide"))
	check("and nothing from above gets through", Tricks.Shades(ann, "Meteor") and Tricks.Shades(ann, "Rubble") and not Tricks.Shades(ann, "Grabbed") and not Tricks.Shades(ben, "Meteor"))
	go(12, ann)
	check("a draught pulls", said("Ann Draught") >= 1)
	go(0.2, nil)
	check("put down, it is closed", not ann:GetAttribute("Glide") and not Tricks.Shades(ann, "Meteor"))

	carry("Crown")
	go(29, ann)
	check("the king is marked, small ones bow", ann:GetAttribute("King") == true and bows > 0 and wants > 0 and drops == 0)
	go(2, ann)
	check("after 30 seconds it falls off", drops >= 1 and said("Ann CrownFell") >= 1)
	go(0.2, nil)
	check("no king on the floor", not ann:GetAttribute("King"))
	check("the other one takes it", Tricks.Lift(ben) and not Tricks.Lift(ann))
	check("and is told why", Tricks.Why(ann) == "CrownTurn" and Tricks.Why(ben) == "StillHot")
	local mate = ben.Character:FindFirstChildOfClass("Humanoid")
	local well = mate.Health
	mate.Health = 0
	go(7, nil)
	check("with the mate down, the last king may again", Tricks.Lift(ann))
	mate.Health = well
	go(1, ben)
	check("and then the first may again", Tricks.Lift(ann) == false and ben:GetAttribute("King") == true)
	Tricks.Unload()
	check("nothing of it is left behind", not ben:GetAttribute("King") and not ann:GetAttribute("Glide"))

	local plain = map.plan
	map.plan = { loot = { { x = 0, z = 60 }, { x = 90, z = 60 } } } :: any
	carry("Star")
	go(400, nil)
	check("a star that goes out is dark on every screen", said("Ann StarOut") >= 1 and said("Ann StarFell") >= 1)
	check("and its body on the server never shows", model.PrimaryPart.Transparency ~= 0 or model.PrimaryPart.Transparency == nil)
	Tricks.Unload()
	carry("Star")
	table.clear(told)
	for _ = 1, 4000 do
		here.run(0.1)
		Tricks.Step(here.workspace:GetServerTimeNow(), "Loose", nil, true)
	end
	check("while a task moves it, a star neither falls nor goes out", said("Ann StarOut") == 0 and said("Ann StarFell") == 0)
	Tricks.Unload()
	map.plan = plain

	-- The three problems.
	local state = here.make("Configuration", "RunState", here.replicated)
	for _, who in { ann, ben } do
		who.Character.GetScale = function()
			return 1
		end
	end
	local Trouble = here.load(base .. "Services/ProblemService.luau")
	local root = ann.Character.PrimaryPart
	local function put(who: any, x: number, z: number)
		who.Character:PivotTo(CF.new(x, 3, z))
		who.Character.PrimaryPart.CFrame = CF.new(x, 3, z)
	end
	local time_ = 1000
	local function pass(seconds: number, each: (() -> ())?)
		for _ = 1, math.round(seconds * 10) do
			time_ += 0.1
			here.run(0.1)
			if each then
				each()
			end
			Trouble.Step(time_)
		end
	end
	local function start(twist: string)
		Trouble.Load(map, { twists = { twist }, seed = 3 }, {})
		Trouble.Open(time_)
		table.clear(told)
	end

	local hunter = { mind = { x = 10, z = 50, mode = "Chase", way = {}, step = 1 } }
	hunters = { { hunter = hunter } }
	put(ann, 0, 40)
	put(ben, 5, 40)
	start("Lag")
	pass(17)
	put(ann, 0, 90)
	put(ben, 5, -5) -- aboard
	hunter.mind.x = 30
	pass(6)
	check("lag takes back the last moment", said("Ann Lagged") == 1 and ann.Character:GetPivot().Position.Z == 40)
	check("monsters too", hunter.mind.x == 10)
	check("but never anybody out of the capsule", said("Ben Lagged") == 0 and ben.Character:GetPivot().Position.Z == -5)
	ann:SetAttribute("Swallowed", true)
	put(ann, 0, 40)
	pass(30)
	put(ann, 0, 90)
	pass(8)
	check("whoever is held stays", ann.Character:GetPivot().Position.Z == 90)
	ann:SetAttribute("Swallowed", nil)
	Trouble.Unload()

	hunters = {}
	put(ann, 0, 40)
	put(ben, 5, 40)
	ann.Character.PrimaryPart.AssemblyLinearVelocity = V.new(10, 0, 0)
	start("TrafficLight")
	pass(45)
	local reds = said("Ann RedHonk")
	check("moving in red is honked at, once in each red", reds >= 1 and reds <= 3 and #pins == reds)
	check("standing still is not", said("Ben RedHonk") == 0)
	table.clear(told)
	ann:SetAttribute("Current", V.new(1, 0, 0))
	pass(45)
	check("nor whoever a river carries", said("Ann RedHonk") == 0)
	ann:SetAttribute("Current", nil)
	ann.Character.PrimaryPart.AssemblyLinearVelocity = V.zero
	Trouble.Unload()

	put(ben, 0, 46)
	ann.Character.PrimaryPart.CFrame = CF.lookAt(V.new(0, 3, 40), V.new(0, 3, 50))
	ann.Character:PivotTo(ann.Character.PrimaryPart.CFrame)
	lying = { { id = 4, position = V.new(0, 1, 44), heavy = false }, { id = 5, position = V.new(0, 1, 30), heavy = false } }
	start("Sneeze")
	pass(17)
	check("nobody sneezes at once", said("Tickle") == 0)
	pass(2)
	check("first a tickle", said("Ann Tickle") == 1 and said("Ann Sneezed") == 0)
	pass(2)
	check("then a sneeze, one after the other", said("Ann Sneezed") == 1 and said("Ben Sneezed") == 0)
	check("what lies in front flies, what lies behind stays", #moves >= 1 and moves[1].id == 4 and #moves == 1)
	check("and small monsters tumble", tumbles == 1)
	Trouble.Unload()
	check("no tickle left", not ann:GetAttribute("Tickle"))

	return (if #failed > 0 then "FAILED " .. table.concat(failed, "\nFAILED ") .. "\n" else "") .. `{checks - #failed} passed, {#failed} failed`
end
