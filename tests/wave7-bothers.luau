--!strict
-- Snow, the loudspeaker, the quiz and the meeting on the pretend server: one and four people, somebody who leaves, and a second round.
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
	local told, noises, stuck, hunters = {} :: { string }, {} :: { any }, {} :: { any }, {} :: { any }
	local facing, holds = {} :: { [any]: any }, {} :: { [any]: any }
	here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Contains = function(at)
		return at.Z < 0
	end })
	here.stand(base .. "Floor.luau", { at = function()
		return 0
	end, map = function(at)
		return -at.X, at.Z
	end })
	local Creature = { Hunters = function()
		return hunters
	end, Noise = function(_, at, far)
		table.insert(noises, { at = at, far = far })
	end, Stick = function(one, seconds)
		table.insert(stuck, { one = one, seconds = seconds })
	end, Facing = function(player)
		local way = facing[player] or { 0, 1 }
		return way[1], way[2]
	end } :: any
	here.stand(base .. "Services/CreatureService.luau", Creature)
	here.stand(base .. "Services/StorageService.luau", { Held = function(player)
		return holds[player]
	end })
	here.stand(base .. "Services/SmashService.luau", { Watch = function() end })
	here.stand(base .. "Services/StateService.luau", { Tell = function(player, why)
		table.insert(told, `{player.Name} {why}`)
	end })
	local Service = here.load(base .. "Services/BotherService.luau")
	local Bothers, Quiz = here.load("src/run/shared/Bothers.luau"), here.load("src/run/shared/Quiz.luau")
	local Problems = here.load("src/run/shared/Problems.luau")
	local Grid = here.load(base .. "Creatures/Grid.luau")
	local plan = Layout.plan(3)
	local floor = Grid.new(Layout, plan, 1)
	local more = 0
	Service.Extend = function(seconds)
		more += seconds
	end

	local crew: { any } = {}
	local function stands(player: any, x: number, z: number, speed: number?)
		local root = player.Character.PrimaryPart
		root.CFrame = CF.new(-x, 3, z)
		root.AssemblyLinearVelocity = V.new(speed or 0, 0, 0)
	end
	for i, name in { "Ann", "Ben", "Cyd", "Dee" } do
		crew[i] = here.join(i, name, V.new(0, 3, -5))
		crew[i].Character.PrimaryPart.Size = V.new(2, 2, 1)
	end
	local ann, ben, cyd, dee = crew[1], crew[2], crew[3], crew[4]
	local spots = {}
	for _, spot in plan.loot do
		table.insert(spots, V.new(spot.x, 0, spot.z))
	end
	-- a spot with room on every side
	local wide = { x = 0, z = 60 }
	for _, room in plan.rooms do
		local x, z = room.box.x, room.box.z
		if z > 45 and Grid.open(floor, x, z) and Grid.open(floor, x + 4, z) and Grid.open(floor, x - 4, z) and Grid.open(floor, x, z + 9) and Grid.open(floor, x, z + 4) then
			wide = { x = x, z = z }
			break
		end
	end
	local folder: any, clock, openAt = nil, 100, 100
	local function load(...: string)
		if folder then
			folder:Destroy()
		end
		folder = here.make("Folder", "ContractMap", here.workspace)
		hunters, holds, facing, more = {}, {}, {}, 0
		table.clear(told)
		table.clear(noises)
		table.clear(stuck)
		for _, player in crew do
			stands(player, 0, -5)
			player:SetAttribute("Gait", nil)
		end
		openAt = clock
		Service.Load({ folder = folder, plan = plan, layout = Layout, place = function(at)
			return CF.new(-at.X, at.Y, at.Z)
		end }, { ... }, 11, spots)
	end
	local function outside(): { any }
		local list = {}
		for _, player in here.players:GetPlayers() do
			local root = player.Character and player.Character.PrimaryPart
			if root and root.Position.Z >= 0 and player.Character:FindFirstChildOfClass("Humanoid").Health > 0 then
				table.insert(list, { player = player, root = root })
			end
		end
		return list
	end
	local function play(seconds: number, each: (() -> boolean?)?): number
		local time = 0
		while time < seconds do
			time += 0.1
			clock += 0.1
			here.run(0.1)
			Service.Step(clock, openAt, outside)
			if each and each() then
				break
			end
		end
		return time
	end
	local function heard(what: string): boolean
		return table.find(told, what) ~= nil
	end

	-- Nothing of it in an ordinary contract
	load("Fog")
	play(1)
	check("an ordinary contract has none of it", Service.Look() == nil and Creature.Snow == nil)

	-- Snow
	for round = 1, 2 do
		load("Snow")
		stands(ann, wide.x, wide.z, 10)
		play(5)
		check(`round {round}: thin at first`, folder:GetAttribute("SnowDeep") == 0 and ann:GetAttribute("SnowPace") == nil)
		play(60)
		check("deeper, and slower", folder:GetAttribute("SnowDeep") == 3 and math.abs(ann:GetAttribute("SnowPace") - 0.85) < 0.001)
		check("for monsters as well", math.abs(Creature.Snow(wide.x + 50, wide.z) - 0.85) < 0.001)
		check("not aboard", ben:GetAttribute("SnowPace") == nil)
		stands(ann, wide.x, wide.z + 8, 10)
		play(0.2)
		stands(ann, wide.x, wide.z, 10)
		play(1.5)
		check("on her own path she is as fast as ever", ann:GetAttribute("SnowPace") == nil and folder:GetAttribute("Trod") ~= nil)
		check("and so is a monster", Creature.Snow(wide.x, wide.z) == 1)
		Service.Press(ann, false)
		check("no ball, no throw", folder:GetAttribute("Ball") == nil)
		ann:SetAttribute("Gait", "Sneak")
		stands(ann, wide.x, wide.z)
		play(1.2)
		check("crouching makes a ball", ann:GetAttribute("Snowball") == true)
		local beast = { name = "beast" }
		hunters = { { x = wide.x, z = wide.z + 9, hunter = beast } }
		facing[ann] = { 0, 1 }
		Service.Press(ann, false)
		check("it hits the monster, which shakes its head", folder:GetAttribute("Ball") ~= nil and #stuck == 1 and stuck[1].one == beast and stuck[1].seconds == 2 and heard("Ann SnowStopped"))
		check("the ball is gone", ann:GetAttribute("Snowball") == nil)
		play(1.5)
		Service.Press(ann, false)
		check("the same monster is ready for the next one", #stuck == 1 and heard("Ann SnowUsed"))
		hunters = {}
		stands(ben, wide.x, wide.z + 8)
		play(1.5)
		Service.Press(ann, false)
		check("a colleague only laughs", heard("Ben SnowHit") and heard("Ann SnowThrown"))
		play(1.5)
		stands(ann, 0, -5)
		play(0.2)
		check("it melts aboard", ann:GetAttribute("Snowball") == nil)
		Service.Unload()
		check("all gone with the contract", Creature.Snow == nil and ann:GetAttribute("SnowPace") == nil)
	end

	-- The loudspeaker
	load("Loudspeaker")
	local horns = {}
	for _, item in folder:GetChildren() do
		if item.Name == "Horn" then
			table.insert(horns, item)
		end
	end
	check(`{#horns} horns`, #horns >= 1 and #horns <= 3)
	stands(ann, wide.x, wide.z)
	play(24)
	check("who stands still with nothing is not mentioned", folder:GetAttribute("Announced") == "Nobody is doing anything. Thank you." and #noises == 0)
	stands(ben, wide.x, wide.z + 4, 24)
	play(30)
	local line = folder:GetAttribute("Announced")
	check(`it tells on Ben: {line}`, line:find("running in the") and #noises == 1 and noises[1].far >= 1000 and (noises[1].at - ben.Character.PrimaryPart.Position).Magnitude < 4)
	horns[1].Turn.Triggered:Fire(ann)
	check("not from far away", horns[1]:GetAttribute("Turned") == nil or (ann.Character.PrimaryPart.Position - horns[1].Position).Magnitude < 12)
	ann.Character.PrimaryPart.CFrame = CF.new(horns[1].Position + V.new(3, 0, 0))
	horns[1].Turn.Triggered:Fire(ann)
	check("turned round", horns[1]:GetAttribute("Turned") == true and heard("Ann HornTurned") and horns[1].Turn.Enabled == false)
	play(30)
	line = folder:GetAttribute("Announced")
	check(`it praises the wrong corner: {line}`, line:find("Excellent work") and #noises == 2 and (noises[2].at - ben.Character.PrimaryPart.Position).Magnitude > 20)
	check("once, then it looks back", horns[1]:GetAttribute("Turned") == nil and horns[1].Turn.Enabled == true)

	-- The quiz, alone and with a crew of four
	local function toQuestion()
		play(70, function()
			return Service.Look().open ~= nil
		end)
	end
	local function step(player: any, side: number)
		local root = player.Character.PrimaryPart
		root.CFrame = CF.new(player:GetAttribute("QuizAt") + player:GetAttribute("QuizWay") * side)
	end
	local function toEnd()
		play(20, function()
			return Service.Look().open == nil
		end)
	end
	load("Quiz")
	stands(ann, wide.x, wide.z)
	toQuestion()
	play(0.2)
	local onRight = folder:GetAttribute("QuizRight")
	check("a question hangs there", Quiz.List[folder:GetAttribute("Question")] and ann:GetAttribute("QuizAt") ~= nil and ben:GetAttribute("QuizAt") == nil)
	local way = ann:GetAttribute("QuizWay")
	check("right is where her right hand is", math.abs(way.Magnitude - 1) < 0.01 and Grid.open(floor, wide.x - way.X * 3, wide.z + way.Z * 3))
	step(ann, if onRight then 3 else -3)
	toEnd()
	check("right: 15 seconds more", more == 15 and heard("Ann QuizRight") and ann:GetAttribute("QuizAt") == nil and #noises == 0)
	toQuestion()
	play(0.2)
	onRight = folder:GetAttribute("QuizRight")
	step(ann, if onRight then -3 else 3)
	toEnd()
	check("wrong: a buzzer that carries 150 studs", more == 15 and heard("Ann QuizWrong") and #noises == 1 and noises[1].far == 150)
	toQuestion()
	toEnd()
	check("no answer is no answer", heard("Ann QuizNobody") and #noises == 2)
	stands(ann, 0, -5)
	toQuestion()
	toEnd()
	check("with everybody aboard nothing happens", #noises == 2 and more == 15)
	for i, player in crew do
		stands(player, wide.x + (i - 2) * 1.5, wide.z)
	end
	toQuestion()
	play(0.2)
	onRight = folder:GetAttribute("QuizRight")
	local good = if onRight then 3 else -3
	step(ann, good)
	step(ben, good)
	step(cyd, -good)
	stands(dee, 0, -5) -- and one runs aboard
	toEnd()
	check("four people: most of them decide", more == 30)

	-- The meeting
	load("Meeting")
	stands(ann, wide.x, wide.z, 16)
	local time = play(30, function()
		return ann:GetAttribute("Call") ~= nil
	end)
	check(`her phone rings after {time} s`, time > 15 and time < 18 and ann:GetAttribute("Call") == "Ring1" and noises[1].far == 40 and heard("Ann CallRings"))
	Service.Press(ann, false)
	check("Mm-hm does nothing yet", ann:GetAttribute("Call") == "Ring1")
	play(2.1)
	check("louder", ann:GetAttribute("Call") == "Ring2" and noises[2].far == 70)
	local beast = {}
	hunters = { { x = wide.x + 20, z = wide.z, hunter = beast } }
	stands(ann, wide.x, wide.z)
	play(0.7)
	check("standing still picks it up, and the monster waits politely", ann:GetAttribute("Call") == "Talk" and stuck[1] and stuck[1].one == beast)
	for i = 1, 3 do
		play(6, function()
			return ann:GetAttribute("Cue") ~= nil
		end)
		Service.Press(ben, false) -- somebody else cannot answer for her
		check("only she can say it", ann:GetAttribute("Cue") ~= nil)
		Service.Press(ann, false)
		check(`Mm-hm {i}`, if i < 3 then ann:GetAttribute("Said") == i and ann:GetAttribute("Cue") == nil else ann:GetAttribute("Call") == nil)
	end
	check("a good talk, and no noise", heard("Ann CallDone") and #noises == 2)
	local count = #stuck
	play(2)
	check("the monster goes on", #stuck == count)
	stands(ben, wide.x, wide.z + 6)
	play(50, function()
		return ben:GetAttribute("Call") ~= nil
	end)
	check("the next one is somebody else's", ben:GetAttribute("Call") ~= nil and ann:GetAttribute("Call") == nil)
	Service.Press(ben, true)
	check("hanging up: all phones ring", ben:GetAttribute("Call") == nil and ann:GetAttribute("Buzz") ~= nil and heard("Dee BossAngry") and #noises >= 4)
	stands(ann, 0, -5)
	play(60, function()
		return ben:GetAttribute("Call") ~= nil
	end)
	check("rings again", ben:GetAttribute("Call") ~= nil)
	here.quit(ben)
	ben.Character.PrimaryPart.CFrame = CF.new(0, 3, -5)
	play(0.3)
	check("whoever leaves takes the call along", Service.Look().call == nil)
	stands(cyd, wide.x, wide.z)
	play(60, function()
		return cyd:GetAttribute("Call") ~= nil
	end)
	Service.Unload()
	check("the end of a contract ends the call", cyd:GetAttribute("Call") == nil and cyd:GetAttribute("Said") == nil)
	Service.Press(cyd, false)
	Service.Press(cyd, true)
	load("Meeting", "Snow", "Loudspeaker")
	stands(cyd, wide.x, wide.z)
	play(20)
	check("several at once, in a new round", cyd:GetAttribute("Call") ~= nil and folder:GetAttribute("SnowDeep") == 1)
	check("nothing was warned about", #here.warned == 0)
	local wave = Problems.wave("Quiz", 11, 0)
	check("the quiz comes only after a while", wave.step == "Calm" and wave.left >= 20)
	check("three numbers that belong together", Bothers.Call.says == 3)

	for _, rule in failed do
		print(`failed: {rule}`)
	end
	return `{checks - #failed} passed, {#failed} failed`
end
