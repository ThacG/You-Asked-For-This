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
	here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Contains = function(at)
		return at.Z < 0
	end, Home = function(at)
		return at.Z < 0
	end })
	here.stand(base .. "Floor.luau", { at = function()
		return 0
	end })
	here.stand(base .. "Services/CreatureService.luau", { Wards = {}, Hunters = function()
		return {}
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
	end })
	here.stand(base .. "Services/StateService.luau", { Tell = function(player, why)
		table.insert(told, `{player.Name} {why}`)
	end })
	for _, name in { "StrikeService", "SmashService" } do
		here.stand(base .. `Services/{name}.luau`, { Load = function() end, Unload = function() end, Step = function() end, Watch = function() end, Breach = function() end })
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
	check("then the whole crew is told one surprise", said("Ann Lucky") == 1 and said("Ben Lucky") == 1)
	go(128, ann)
	check("six surprises, half good", said("Ann Lucky") == 6 and said("Ann LuckySweets") == 1 and said("Ann LuckyHop") == 1 and said("Ann LuckyGlue") == 1)
	go(1, nil, "Aboard")
	check("it opens once at the capsule", said("Ann LuckyOpen") == 1 and Tricks.Bonus() > 0 and Tricks.Bonus() <= 0.15)
	carry("LuckyBlock")
	check("and a new contract starts clean", Tricks.Bonus() == 0 and next(light) == nil)

	carry("Umbrella")
	check("nobody but the carrier opens it", not Tricks.Toggle(ann))
	go(0.2, ann)
	check("closed, a meteor gets through", not Tricks.Shades(ann, "Meteor"))
	check("the carrier opens it", Tricks.Toggle(ann) and not Tricks.Toggle(ben))
	go(0.2, ann)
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
	go(1, ben)
	check("and then the first may again", Tricks.Lift(ann) == false and ben:GetAttribute("King") == true)
	Tricks.Unload()
	check("nothing of it is left behind", not ben:GetAttribute("King") and not ann:GetAttribute("Glide"))

	return (if #failed > 0 then "FAILED " .. table.concat(failed, "\nFAILED ") .. "\n" else "") .. `{checks - #failed} passed, {#failed} failed`
end
