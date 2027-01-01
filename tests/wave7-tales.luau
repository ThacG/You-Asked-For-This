--!strict
-- The trophy, the turtle, the map and the robot dog on the pretend server and a real floor: catching, leaving, going down, and a second round.
return function(theatre: any, Layout: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and #failed < 30 then
			table.insert(failed, rule)
		end
	end
	local base = "src/run/server/"
	local here = theatre(true)
	local V, CF = here.Vector3, here.CFrame
	local told, noises, said = {} :: { string }, {} :: { number }, {} :: { string }
	local hunters, food, lying, loud = {} :: { any }, {} :: { any }, {} :: { any }, false
	local look: any = { mode = "Run", mind = {} }
	local facing = { 0, 1 }
	here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Contains = function(at)
		return at.Z < 0
	end })
	here.stand(base .. "Floor.luau", { at = function()
		return 0
	end, map = function(at)
		return -at.X, at.Z
	end })
	here.stand(base .. "Services/CreatureService.luau", { Confine = function() end, Look = function()
		return look
	end, Hunters = function()
		return hunters
	end, Heard = function(_, _, _, _, after)
		return loud, after
	end, Say = function(kind)
		table.insert(said, kind)
	end, Noise = function(_, _, far)
		table.insert(noises, far)
	end, Facing = function()
		return facing[1], facing[2]
	end })
	here.stand(base .. "Services/StorageService.luau", { Lures = function()
		return food
	end, Eat = function(id)
		for i, one in food do
			if one.id == id then
				table.remove(food, i)
			end
		end
	end, Lying = function()
		return lying
	end, Weight = function()
		return false
	end, Float = function(id, at)
		for _, one in lying do
			if one.id == id then
				one.position = at
			end
		end
	end })
	here.stand(base .. "Services/StateService.luau", { Tell = function(player, why)
		table.insert(told, `{player.Name} {why}`)
	end })
	local Tales = here.load(base .. "Services/TaleService.luau")
	local Grid = here.load(base .. "Creatures/Grid.luau")
	local Tricks = here.load("src/run/shared/Tricks.luau").List
	local plan = Layout.plan(3)
	local floor = Grid.new(Layout, plan, 1)

	local crew: { any } = {}
	local function stands(player: any, x: number, z: number, speed: number?)
		local root = player.Character.PrimaryPart
		root.CFrame = CF.new(-x, 3, z)
		root.AssemblyLinearVelocity = V.new(speed or 0, 0, 0)
	end
	for i, name in { "Ann", "Ben", "Cyd", "Dee" } do
		crew[i] = here.join(i, name, V.new(0, 3, -5))
		crew[i].Character.PrimaryPart.Size = V.new(2, 2, 1)
		stands(crew[i], 0, -5)
	end
	local ann, ben = crew[1], crew[2]
	local start = plan.loot[4]
	local model: any, folder: any, clock, carrier, caught, done = nil, nil, 100, nil :: any, 0, 0
	Tales.Took = function()
		caught += 1
	end
	Tales.Deliver = function()
		done += 1
	end
	Tales.Hold = function(player, at)
		carrier = player
		if at then
			model:PivotTo(at)
		end
	end
	local function load(target: string, task: string?)
		if folder then
			folder:Destroy()
		end
		folder = here.make("Folder", "ContractMap", here.workspace)
		model = here.make("Model", target, folder)
		local body = here.make("Part", "Body", model)
		model.PrimaryPart = body
		model:PivotTo(CF.new(-start.x, 1.5, start.z))
		local prompt = here.make("ProximityPrompt", "Catch", body)
		prompt.ActionText, prompt.HoldDuration, prompt.Enabled = "Catch", 0.35, true
		carrier, caught, done, hunters, food, lying, loud = nil, 0, 0, {}, {}, {}, false
		table.clear(told)
		table.clear(said)
		table.clear(noises)
		for _, player in crew do
			stands(player, 0, -5)
		end
		Tales.Load({ folder = folder, plan = plan, place = function(at)
			return CF.new(-at.X, at.Y, at.Z)
		end }, target, model, 11, floor, task)
	end
	local function play(seconds: number, each: (() -> boolean?)?): number
		local time = 0
		while time < seconds do
			time += 0.1
			clock += 0.1
			here.run(0.1)
			Tales.Step(clock, carrier, true)
			if each and each() then
				break
			end
		end
		return time
	end
	local function heard(what: string): boolean
		return table.find(told, what) ~= nil
	end
	local function parts(kind: string): { any }
		local list = {}
		for _, item in folder:GetChildren() do
			if item:GetAttribute("Kind") == kind then
				table.insert(list, item)
			end
		end
		return list
	end

	-- The trophy, by one person who runs the whole round
	for round = 1, 2 do
		load("Trophy", "Catch")
		local flags = parts("Flag")
		check(`round {round}: five flags and a podium`, #flags == 5 and #parts("Podium") == 1)
		play(1)
		check("nothing lit before the bell", flags[1]:GetAttribute("State") == "Wait")
		check("the bell rings", Tales.Catch(ann) == true and heard("Dee RaceStarted") and noises[1] == Tricks.Trophy.loud)
		play(0.1)
		check("the first flag is lit, with its time", flags[1]:GetAttribute("State") == "Lit" and type(flags[1]:GetAttribute("Until")) == "number")
		check("a second ring does nothing", Tales.Catch(ben) == false)
		if round == 1 then -- nobody comes
			play(40)
			check("too slow, and everybody hears it", heard("Ann RaceLate") and flags[1]:GetAttribute("State") == "Wait" and caught == 0)
			check("again", Tales.Catch(ann) == true)
			play(0.1)
		end
		for i, flag in flags do
			stands(ann, -flag.Position.X, flag.Position.Z, 20)
			play(0.1)
			check(`flag {i} is done`, i == 5 or flag:GetAttribute("State") == "Done")
		end
		check("won, caught once", caught == 1 and #parts("Flag") == 0)
		check("the spotlight is on the winner only", (ann:GetAttribute("Winner") or 0) > 0 and ben:GetAttribute("Winner") == nil)
		check("from now on it is lifted like anything else", Tales.Catch(ben) == nil and Tales.Ready())
		Tales.Unload()
		check("the spotlight is off", ann:GetAttribute("Winner") == nil)
	end
	load("Trophy", "Escort")
	check("another task has no race", #parts("Flag") == 0 and Tales.Catch(ann) == nil)

	-- The turtle
	load("Turtle", "Catch")
	play(3)
	check("it does not go before somebody asks", caught == 0)
	check("off it goes", Tales.Catch(ann) == true and caught == 1)
	check("nobody lifts it", Tales.Catch(ben) == false and heard("Ben TurtleHeavy") and carrier == nil)
	local before = model:GetPivot().Position
	play(5)
	local five = (model:GetPivot().Position - before).Magnitude
	check(`slow: {five} studs in five seconds`, five > 8 and five < 21)
	local x, z = -model:GetPivot().Position.X, model:GetPivot().Position.Z
	stands(ann, x + 5, z)
	hunters = { { x = x + 20, z = z } }
	play(0.2)
	before = model:GetPivot().Position
	play(5)
	check("head in beside a monster", model:GetAttribute("Mode") == "Hide" and (model:GetPivot().Position - before).Magnitude < 0.1 and heard("Ann TurtleHides") and not heard("Cyd TurtleHides"))
	play(3)
	check("and out again", model:GetAttribute("Mode") == "Trot")
	hunters = {}
	play(10)
	loud = true
	play(0.2)
	check("a loud noise does the same", model:GetAttribute("Mode") == "Hide")
	loud = false
	play(7)
	before = model:GetPivot().Position
	food = { { id = 5, position = before + V.new(3, 0, 0) } }
	play(0.2)
	check("it eats what lies there", #food == 0 and heard("Ben TurtleSalad"))
	local time = play(200, function()
		return done > 0
	end)
	check(`it walks into the capsule by itself, {math.floor(time)} s`, done == 1)
	play(5)
	check("once", done == 1)

	-- The treasure map, alone and with others
	load("TreasureMap", "Catch")
	check("somebody has it, and nothing is caught yet", Tales.Catch(ann) == true and carrier == ann and caught == 0)
	check("a map in the capsule is no treasure", not Tales.Ready())
	stands(ann, start.x, start.z, 16)
	play(0.2)
	check("folded: they can run, and see nothing", ann:GetAttribute("Light") == true and ann:GetAttribute("MapOpen") == nil and ann:GetAttribute("Cross") == nil)
	check("nobody else can open it", not Tales.Toggle(ben) and ann:GetAttribute("MapOpen") == nil)
	check("no spade before it was read", #parts("Cross") == 0)
	check("it opens", Tales.Toggle(ann))
	play(0.2)
	check("open: no running, and no cross while walking alone", ann:GetAttribute("MapOpen") == true and ann:GetAttribute("Light") == nil and ann:GetAttribute("Cross") == nil and heard("Ann MapAlone"))
	stands(ann, start.x, start.z, 0)
	play(0.2)
	local cross = ann:GetAttribute("Cross")
	check("standing still it is there", cross ~= nil and ben:GetAttribute("Cross") == nil)
	stands(ann, start.x, start.z, 12)
	stands(ben, start.x + 4, start.z)
	play(0.2)
	check("with Ben out there also while walking", ann:GetAttribute("Cross") == cross)
	play(0.5)
	Tales.Toggle(ann)
	play(0.5)
	local mark = parts("Cross")[1]
	check("folding moves it a little", ann:GetAttribute("Cross") == nil and (mark.Position - cross).Magnitude > 1 and (mark.Position - cross).Magnitude <= Tricks.TreasureMap.drift + 0.1)
	check("one cross only", #parts("Cross") == 1)
	local dig = mark:FindFirstChild("Dig")
	check("digging takes three seconds", dig.HoldDuration == 3)
	dig.Triggered:Fire(ben)
	check("not from far away", caught == 0)
	ann.Character:FindFirstChildOfClass("Humanoid").Health = 0
	carrier = nil -- the contract puts it down
	play(0.3)
	check("whoever is down has nothing left of it", ann:GetAttribute("Light") == nil and ann:GetAttribute("MapOpen") == nil and ann:GetAttribute("Cross") == nil)
	check("Ben takes it", Tales.Catch(ben) == true and carrier == ben)
	play(0.3)
	check("only he carries it", ben:GetAttribute("Light") == true and not Tales.Toggle(ann))
	stands(ben, -mark.Position.X, mark.Position.Z)
	dig.Triggered:Fire(ben)
	check("the chest comes up", caught == 1 and model:GetAttribute("Stage") == "Chest" and carrier == nil and #parts("Cross") == 0)
	check("where the cross was", (model:GetPivot().Position - mark.Position).Magnitude < 1)
	dig.Triggered:Fire(ben)
	check("once", caught == 1)
	check("and it is lifted like anything else", Tales.Catch(ben) == nil and Tales.Ready() and ben:GetAttribute("Light") == nil)
	ann.Character:FindFirstChildOfClass("Humanoid").Health = 100
	load("TreasureMap", "Catch")
	Tales.Catch(ann)
	stands(ann, start.x, start.z)
	play(0.5)
	Tales.Toggle(ann)
	play(0.3)
	check("the second round starts anew", ann:GetAttribute("Cross") ~= nil and caught == 0 and model:GetAttribute("Stage") == nil)
	Tales.Unload()
	check("the end of a contract takes the map out of their hands", ann:GetAttribute("Cross") == nil and ann:GetAttribute("MapOpen") == nil and ann:GetAttribute("Light") == nil)
	check("and nothing answers any more", not Tales.Toggle(ann) and not Tales.Point(ann) and Tales.Catch(ann) == nil)

	-- The robot dog
	load("RobotDog", "Catch")
	look.mode = "Run"
	check("too fast to wind up", Tales.Catch(ann) == false and heard("Ann DogRuns") and caught == 0)
	look.mode = "Tired"
	play(0.1)
	check("two seconds on the key", model.PrimaryPart:FindFirstChild("Catch").HoldDuration == 2)
	stands(ann, start.x, start.z)
	check("wound up", Tales.Catch(ann) == true and caught == 1 and ann:GetAttribute("CanPoint") == "RobotDog")
	local other = plan.loot[5]
	stands(ann, other.x, other.z)
	play(20, function()
		return (model:GetPivot().Position - ann.Character.PrimaryPart.Position).Magnitude < 7
	end)
	check("it comes along", (model:GetPivot().Position - ann.Character.PrimaryPart.Position).Magnitude < 7)
	check("nobody else sends it", not Tales.Point(ben))
	check("nothing there", Tales.Point(ann) == true and heard("Ann PointedNowhere"))
	local prize = Tales.Look().spots[6]
	for _, spot in Tales.Look().spots do -- something that is not too far
		local gap = math.sqrt((spot.x - other.x) ^ 2 + (spot.z - other.z) ^ 2)
		if gap > 12 and gap < 50 then
			prize = spot
		end
	end
	lying = { { id = 7, position = V.new(-prize.x, 0, prize.z), heavy = false } }
	facing = { prize.x - other.x, prize.z - other.z }
	check("go", Tales.Point(ann) == true and Tales.Look().errand ~= nil)
	check("one at a time", Tales.Point(ann) == true and heard("Ann DogBusy"))
	play(25, function()
		return Tales.Look().errand == nil
	end)
	check("it brings it", (lying[1].position - V.new(-other.x, 0, other.z)).Magnitude < 9 and lying[1].position.Y < 1)
	check("and rests before the next one", Tales.Point(ann) and Tales.Look().errand == nil)
	table.clear(said)
	hunters = { { x = other.x + 50, z = other.z } }
	play(1)
	check("it barks before anybody sees the monster", table.find(said, "Warn"))
	hunters = {}
	play(Tricks.RobotDog.winds)
	check("the key runs down", heard("Cyd DogLow") and heard("Cyd DogStopped") and ann:GetAttribute("CanPoint") == nil and model:GetAttribute("Mode") == "Tired")
	before = model:GetPivot().Position
	stands(ann, start.x, start.z)
	play(3)
	check("it stands there", (model:GetPivot().Position - before).Magnitude < 0.1)
	stands(ben, other.x, other.z)
	check("anybody winds it again", Tales.Catch(ben) == true and caught == 1 and ben:GetAttribute("CanPoint") == "RobotDog")
	here.quit(ben)
	play(0.3)
	check("its leader left, so it goes with the nearest", Tales.Look().leader == ann and ann:GetAttribute("CanPoint") == "RobotDog")
	stands(ann, 0, -5)
	play(70, function()
		return done > 0
	end)
	check("home with its leader", done == 1)
	check("no more errands", not Tales.Point(ann))
	Tales.Unload()
	check("the whistle is gone", ann:GetAttribute("CanPoint") == nil)

	for _, rule in failed do
		print(`failed: {rule}`)
	end
	return `{checks - #failed} passed, {#failed} failed`
end
