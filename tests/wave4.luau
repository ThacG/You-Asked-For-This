--!strict
-- Wave four: the gingerbread man, the gnome and the tornado, the pumpkin, piano and train, bubbles and the birthday. The rules run on real
-- maps without parts. Laces and the flight as the server does them run in the pretend server, with pretend players.
return function(part: string, Layout: any, creatures: any, shared: any, theatre: any?): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and #failed < 30 then
			table.insert(failed, rule)
		end
	end
	local function done(): string
		return (if #failed > 0 then "FAILED " .. table.concat(failed, "\nFAILED ") .. "\n" else "") .. `{checks - #failed} passed, {#failed} failed`
	end
	local DT = 1 / 20

	local Hunter, Kinds = require(creatures.Hunter) :: any, require(creatures.Kinds) :: any
	local Brain, Grid, Stimuli = require(creatures.Brain) :: any, require(creatures.Grid) :: any, require(creatures.Stimuli) :: any

	-- One monster on a real map, standing where there is the longest free line, and somebody on that line.
	local function stage(name: string, seed: number): any
		local plan = Layout.plan(seed)
		local row = Kinds.List[name]
		local floor = Hunter.floor(Layout, plan, row.body)
		local rooms = {}
		for _, room in plan.rooms do
			local id = room.wide and Grid.nearest(floor, room.box.x, room.box.z)
			local at = if id then Grid.at(floor, id) else nil
			if at and Brain.away(at, { x = 0, z = 0 }) > 50 then
				table.insert(rooms, at)
			end
		end
		local start = rooms[seed % #rooms + 1]
		local mind = Hunter.new(name, start.x, start.z, seed)
		mind.kind = row
		local world = { floor = floor, now = 0, people = {} :: { any }, noises = Stimuli.new(), crew = 1, depth = 1, food = {}, hides = {}, spots = rooms, rooms = rooms, lures = {} }
		return { mind = mind, world = world, floor = floor, rooms = rooms, hits = {} :: { any }, said = {} :: { string }, frames = 0 }
	end
	-- Turns it the way that is free for the longest, and puts somebody `far` down that way.
	local function ahead(s: any, far: number): any
		local best, most = 0, -1
		for i = 0, 31 do
			local turn = i * math.pi / 16
			local free = 0
			while free < 120 and Grid.open(s.floor, s.mind.x + math.sin(turn) * (free + 1), s.mind.z + math.cos(turn) * (free + 1)) do
				free += 1
			end
			local end_ = { x = s.mind.x + math.sin(turn) * far, z = s.mind.z + math.cos(turn) * far }
			if free > most and Brain.away(end_, { x = 0, z = 0 }) > 40 then
				best, most = turn, free
			end
		end
		s.mind.yaw = best
		local person = { id = 1, x = s.mind.x + math.sin(best) * far, z = s.mind.z + math.cos(best) * far, speed = 0, crouched = false, high = 0 }
		table.insert(s.world.people, person)
		return person
	end
	local function play(s: any, seconds: number, each: (() -> ())?)
		for _ = 1, math.round(seconds / DT) do
			s.frames += 1
			s.world.now += DT
			if each then
				each()
			end
			if s.frames % 4 == 0 then
				Hunter.think(s.mind, s.world)
			end
			Hunter.move(s.mind, s.world, DT)
			for _, event in s.mind.events do
				if event[1] == "Hit" then
					table.insert(s.hits, { at = s.world.now, id = event[2], why = event[3] })
				else
					table.insert(s.said, event[1])
				end
			end
			table.clear(s.mind.events)
			table.clear(s.mind.strikes)
		end
	end

	local function gingerbread()
		local rules = Kinds.Ginger
		check("he runs faster than anybody", rules.speed > 24 and rules.warn >= 1)
		local ran, stepped = 0, 0
		for seed = 1, 8 do
			for _, aside in { false, true } do
				local s = stage("Gingerbread", seed)
				local person = ahead(s, 24)
				if not Grid.sees(s.floor, s.mind, person) then
					continue
				end
				local began, yaw, turned, moved: number?, crumbs: number?, whole: number?
				play(s, 30, function()
					local mode = s.mind.mode
					if mode == "Windup" and not began then
						began = s.world.now
						if aside then
							person.x, person.z = person.x + s.mind.dz * 6, person.z - s.mind.dx * 6
						end
					elseif mode == "Charge" and not moved then
						moved, yaw = s.world.now, math.atan2(s.mind.dx, s.mind.dz)
					elseif mode == "Charge" then
						turned = turned or math.abs(math.atan2(s.mind.dx, s.mind.dz) - (yaw :: number)) > 0.01
					elseif mode == "Crumbs" and not crumbs then
						crumbs = s.world.now
						person.x, person.z = 0, 0 -- into the capsule, so that he does not start again
						table.clear(s.world.people)
					elseif mode ~= "Crumbs" and crumbs and not whole then
						whole = s.world.now
					end
				end)
				if not began or not moved then
					continue
				end
				ran += 1
				check(`gingerbread {seed}: a clear warning first`, moved - began >= rules.warn - 0.01)
				check(`gingerbread {seed}: he never turns while he runs`, not turned)
				if aside then
					stepped += 1
					check(`gingerbread {seed}: a step to the side is enough`, #s.hits == 0)
				else
					check(`gingerbread {seed}: stand still and he runs you over, once`, #s.hits == 1 and s.hits[1].why == "Crumbed")
				end
				if crumbs and whole then
					check(`gingerbread {seed}: whole again within 15 s`, whole - crumbs <= 15)
				end
				check(`gingerbread {seed}: something stops him`, crumbs ~= nil or s.mind.mode == "Rest")
			end
		end
		check("he ran often enough to judge", ran >= 8 and stepped >= 3)
		local s = stage("Gingerbread", 3)
		ahead(s, 24)
		s.world.wet = function()
			return true
		end
		s.mind.dx, s.mind.dz, s.mind.hits, s.mind.ran, s.mind.mode = math.sin(s.mind.yaw), math.cos(s.mind.yaw), {}, 0, "Charge"
		local x, z = s.mind.x, s.mind.z
		Hunter.move(s.mind, s.world, 0.2)
		check("water makes him slow", math.abs(Brain.away(s.mind, { x = x, z = z }) - rules.speed * rules.wet * 0.2) < 0.01)
	end

	local function gnome()
		local rules = Kinds.Gnome
		local tied, seen = 0, 0
		for seed = 1, 8 do
			local s = stage("Gnome", seed)
			local person: any = ahead(s, 14)
			person.lookX, person.lookZ = math.sin(s.mind.yaw), math.cos(s.mind.yaw) -- their back to it
			local rustled: number?, from: number?
			play(s, 14, function()
				if s.mind.mode == "Windup" and not rustled then
					rustled, from = s.world.now, s.world.now
				end
				person.laced = #s.hits > 0
			end)
			if #s.hits > 0 then
				tied += 1
				check(`gnome {seed}: it is heard just before`, rustled and s.hits[1].at - (from :: number) >= rules.tie - DT - 0.01)
				check(`gnome {seed}: once`, #s.hits == 1 and s.hits[1].why == "Laced")
			end
			local look = stage("Gnome", seed)
			local watcher: any = ahead(look, 14)
			watcher.lookX, watcher.lookZ = -math.sin(look.mind.yaw), -math.cos(look.mind.yaw)
			if Grid.sees(look.floor, watcher, look.mind) then
				seen += 1
				play(look, 1)
				check(`gnome {seed}: looked at, it giggles and runs`, look.mind.mode == "Flee" and table.find(look.said, "Giggle") and #look.hits == 0)
			end
		end
		check("it gets to shoelaces often enough", tied >= 6)
		check("it was looked at often enough", seen >= 6)
		check("no damage", Kinds.Hurts.Laced[1] == 0 and Kinds.Lace.help == 2 and Kinds.Lace.alone == 6)
	end

	local function tornado()
		local Whirl = require(creatures.Whirl) :: any
		check("never from around the capsule", not Whirl.takes({ x = 20, z = 20 }) and Whirl.takes({ x = 0, z = 60 }))
		check("the target is never moved much further off", Whirl.fine({ x = 0, z = 100 }, { x = 0, z = 155 }) and not Whirl.fine({ x = 0, z = 100 }, { x = 0, z = 170 }) and not Whirl.fine({ x = 0, z = 100 }, { x = 0, z = 10 }))
		local random = Random.new(4)
		for _ = 1, 200 do
			local from = { x = 0, z = 80 }
			local spot = Whirl.spot({ { x = 0, z = 10 }, { x = 0, z = 90 }, { x = 60, z = 90 }, { x = -60, z = 150 } }, from, random)
			check("it puts down far from the capsule and from where it was", spot and Whirl.takes(spot) and Brain.away(spot, from) > Kinds.Whirl.apart)
		end
		for seed = 1, 4 do
			local s = stage("Tornado", seed)
			ahead(s, 10)
			local x, z = s.mind.x, s.mind.z
			play(s, 20)
			check(`tornado {seed}: it wanders and hunts nobody`, #s.hits == 0 and s.mind.mode == "Roam" and Brain.away(s.mind, { x = x, z = z }) > 5 and Grid.open(s.floor, s.mind.x, s.mind.z))
		end
	end

	local function candles()
		local Candles = shared.Candles
		local rules = Candles.Pumpkin
		local c = Candles.new()
		check("its light is 14 studs wide", rules.light == 7)
		check("sprinting blows it out", Candles.pumpkin(c, 0.1, { blown = true }) == "Out" and not c.lit)
		for _ = 1, 39 do
			Candles.pumpkin(c, 0.1, { still = true })
		end
		check("not lit before 4 s of standing still", not c.lit)
		check("lit after 4 s", Candles.pumpkin(c, 0.11, { still = true }) == "Lit")
		Candles.pumpkin(c, 0.1, { blown = true })
		check("a fire or a lamp lights it at once", Candles.pumpkin(c, 0.1, { warm = true }) == "Lit")
		local b, rule = Candles.new(), Candles.Birthday
		for _ = 1, 399 do
			Candles.birthday(b, 0.1, {})
		end
		check("40 s of wax", b.lit)
		check("then it goes out", Candles.birthday(b, 0.2, {}) == "Out")
		check("it relights by itself after 8 s", Candles.birthday(b, rule.again - 0.1, {}) == nil and Candles.birthday(b, 0.2, {}) == "Lit")
		Candles.birthday(b, 30, {})
		Candles.birthday(b, 0.1, { friend = true })
		check("a friend within 6 studs fills it up", b.left == rule.wax and rule.friend == 6 and rule.song == 130)
		Candles.birthday(b, 41, {})
		check("alone, 5 s of standing still light it", Candles.birthday(b, 4.9, { still = true }) == nil and Candles.birthday(b, 0.2, { still = true }) == "Lit")
	end

	local function things()
		local Problems, Tricks, Train = shared.Problems, shared.Tricks, shared.Train
		check("a bubble lifts 12 studs where there is room", Problems.rise(20) == 12 and Problems.Bubble.lifts == 5)
		check("less under a low ceiling, and not at all with none", Problems.rise(10) == 6 and Problems.rise(6) == nil)
		local dx, dz = Tricks.downhill(function(x: number)
			return x * 0.3
		end, 0, 0)
		check("the piano rolls downhill", dx and dx < -0.9 and math.abs(dz :: number) < 0.1)
		check("and stays put on flat ground", Tricks.downhill(function()
			return 4
		end, 0, 0) == nil)
		local world = { open = function(x: number, z: number): boolean
			return (z >= 0 or math.abs(x) < 6 and z > -4) and not (x > 9 and x < 11 and z > 40)
		end, inside = function(x: number, z: number): boolean
			return z < -1 and math.abs(x) < 8
		end }
		local engine = Train.new(0, 60)
		check("it does nothing until somebody whistles", Train.step(engine, world, 0, 80, 1) == nil and engine.z == 60)
		Train.whistle(engine, 1)
		Train.step(engine, world, 0, 90, 1)
		check("it follows at walking speed", math.abs(engine.z - 60 - Train.Row.speed) < 0.01 and Train.Row.speed == 16)
		Train.whistle(engine, 1)
		local event
		for _ = 1, 40 do
			event = event or Train.step(engine, world, 40, engine.z, 0.1)
		end
		check("it bumps into a wall and waits", event == "Bump" and engine.follow == nil and engine.x <= 9)
		local x = engine.x
		Train.step(engine, world, 0, 80, 1)
		check("until somebody whistles again", engine.x == x)
		local home = Train.new(0, 20)
		Train.whistle(home, 1)
		event = nil
		for _ = 1, 60 do
			event = event or Train.step(home, world, 0, -5, 0.1)
		end
		check("led into the capsule it counts", event == "Inside")
		for _, start in { { 3, 5 }, { -40, 12 }, { 30, 3 }, { 12, 40 }, { -5, 6 } } do
			local far = Train.new(start[1], start[2])
			local doors = { open = function(x: number, z: number) return z > 1 or math.abs(x) < 4 end, inside = function(x: number, z: number) return z < 0 end }
			Train.whistle(far, 1)
			event = nil
			for _ = 1, 120 do
				event = event or Train.step(far, doors, 5, -6, 0.1)
			end
			check(`called from inside it finds the doors from {start[1]}, {start[2]}`, event == "Inside")
		end
	end

	local function words()
		local Blanks = shared.Blanks
		for blank, list in { Monster = { gingerbread = "Gingerbread", cookie = "Gingerbread", gingerbred = "Gingerbread", gnome = "Gnome", elf = "Gnome", nome = "Gnome", tornado = "Tornado", tornato = "Tornado" },
			Target = { pumpkin = "Pumpkin", pumkin = "Pumpkin", piano = "Piano", pianno = "Piano", train = "Train", choochoo = "Train" },
			Twist = { bubbles = "Bubbles", bubles = "Bubbles", birthday = "Birthday", party = "Birthday" } } :: { [string]: { [string]: string } } do
			for word, id in list do
				check(`{word} is {id}`, Blanks.match(blank, word) == id)
			end
		end
		for _, name in { "Gingerbread", "Gnome", "Tornado" } do
			check(`{name} is told how to beat`, shared.RunText.MonsterTips[name] and #shared.RunText.MonsterTips[name] >= 4)
		end
	end

	-- Laces and the flight as the server does them.
	local function server()
		local here = (theatre :: any)(true)
		local base = "src/run/server/"
		local V, CF = here.Vector3, here.CFrame
		local told = {} :: { any }
		local hunters: { any } = {}
		local rooms = { { x = 0, z = 60 }, { x = 40, z = 120 }, { x = -30, z = 180 } }
		here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Contains = function()
			return false
		end, Home = function(at)
			return at.Z < 0
		end })
		here.stand(base .. "Floor.luau", { at = function()
			return 0
		end, map = function(position)
			return -position.X, position.Z
		end })
		here.stand(base .. "Services/CreatureService.luau", { Map = function(at)
			return -at.X, at.Z
		end, Rooms = function()
			return rooms
		end, Hunters = function()
			return hunters
		end, Loose = function()
			return nil, nil
		end, Dunk = function() end, Move = function()
			return false
		end })
		here.stand(base .. "Services/StorageService.luau", { Lying = function()
			return {}
		end, Return = function() end })
		here.stand(base .. "Services/SmashService.luau", { Look = function()
			return nil
		end, Near = function()
			return {}
		end })
		for _, name in { "ProblemService", "StrikeService" } do
			here.stand(base .. `Services/{name}.luau`, {})
		end
		here.stand(base .. "Services/StateService.luau", { Tell = function(player, why)
			table.insert(told, `{player.Name} {why}`)
		end })
		local Curse = here.load(base .. "Services/CurseService.luau")
		Curse.Start()
		local state = here.make("Configuration", "RunState", here.replicated)
		local folder
		local function load()
			folder = here.make("Folder", "ContractMap")
			Curse.Load({ folder = folder, place = function(at)
				return CF.new(-at.X, at.Y, at.Z)
			end }, nil, Random.new(1))
		end
		local function go(seconds: number)
			for _ = 1, math.round(seconds * 4) do
				here.run(0.25)
				Curse.Step(1000 + here.now)
			end
		end
		load()
		local ann = here.join(1, "Ann", V.new(-10, 3, 60))
		local bob = here.join(2, "Bob", V.new(30, 3, 60))
		for _, player in { ann, bob } do
			local root, humanoid = player.Character.PrimaryPart, player.Character:FindFirstChild("Humanoid")
			humanoid.JumpHeight, humanoid.HipHeight, root.Size = 7, 2, V.new(2, 2, 1)
		end
		local root = ann.Character.PrimaryPart
		local function untieAt(): any
			local laces = root:FindFirstChild("Laces")
			return laces and laces:FindFirstChild("Untie")
		end

		Curse.Struck(ann, "Laced")
		local prompt = untieAt()
		check("her shoes are tied, with something to hold E on", ann:GetAttribute("Laced") and prompt and prompt.HoldDuration == 2)
		prompt.Triggered:Fire(ann)
		prompt.Triggered:Fire(bob)
		check("not by herself, and not from far away", ann:GetAttribute("Laced"))
		bob.Character:PivotTo(CF.new(root.Position + V.new(4, 0, 0)))
		prompt.Triggered:Fire(bob)
		check("a colleague unties her", not ann:GetAttribute("Laced") and not untieAt() and table.find(told, "Ann Untied"))
		Curse.Struck(ann, "Laced")
		go(12)
		check("with somebody around it stays", ann:GetAttribute("Laced"))
		go(19)
		check("but never longer than 30 s", not ann:GetAttribute("Laced"))
		here.quit(bob)
		Curse.Struck(ann, "Laced")
		go(5.5)
		check("alone: still tied after 5 s", ann:GetAttribute("Laced"))
		go(1)
		check("alone: free after 6 s", not ann:GetAttribute("Laced"))
		Curse.Struck(ann, "Laced")
		ann.Character:PivotTo(CF.new(0, 3, -5))
		go(0.25)
		check("laces never hold anybody out of the capsule", not ann:GetAttribute("Laced"))
		Curse.Struck(ann, "Laced")
		check("and none are tied in there", not ann:GetAttribute("Laced"))

		local eye = here.make("Model", "Tornado")
		eye.PrimaryPart = here.make("Part", "Body", eye)
		eye.PrimaryPart.CFrame = CF.new(0, 1, 70)
		local mind = { x = 0, z = 70, kind = Kinds.List.Tornado, random = Random.new(2) }
		table.insert(hunters, { x = 0, z = 70, walls = false, hunter = { mind = mind, model = eye } })
		ann.Character:PivotTo(CF.new(0, 3, 70))
		go(0.25)
		check("the funnel takes her up", ann:GetAttribute("Whirled") and root.Anchored and Curse.Safe(ann))
		local ride = Curse
		for _ = 1, 16 do
			here.run(0.25)
			here.heartbeat:Fire(0.25)
			ride.Step(1000 + here.now)
		end
		check("and puts her down within a few seconds, away from the capsule", not ann:GetAttribute("Whirled") and not root.Anchored and root.Position.Z >= 40 and not Curse.Safe(ann))
		ann.Character:PivotTo(CF.new(0, 3, 70))
		go(4)
		check("not again straight away", not ann:GetAttribute("Whirled"))
		go(Kinds.Whirl.safe)
		check("but later", ann:GetAttribute("Whirled"))
		for round = 1, 2 do
			Curse.Unload()
			check(`round {round}: the end of a contract puts everybody down`, not ann:GetAttribute("Whirled") and not root.Anchored)
			load()
			ann.Character:PivotTo(CF.new(0, 3, 70))
			go(0.5)
		end
		Curse.Struck(ann, "Laced")
		here.quit(ann)
		check("leaving cleans up", #here.errors == 0)
		if #here.errors > 0 then
			table.insert(failed, here.errors[1])
		end
	end

	-- Bubbles and the birthday as the server does them.
	local function problems()
		local here = (theatre :: any)(true)
		local base = "src/run/server/"
		local V, CF = here.Vector3, here.CFrame
		local told, noises = {} :: { any }, {} :: { any }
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
		here.stand(base .. "Services/CreatureService.luau", { Hunters = function()
			return {}
		end, Warm = function()
			return false
		end, Noise = function(kind, _, loud)
			table.insert(noises, { kind, loud })
		end, Float = function() end })
		here.stand(base .. "Services/StorageService.luau", { Lying = function()
			return {}
		end, Return = function() end })
		here.stand(base .. "Services/AilmentService.luau", { Load = function() end, Unload = function() end, Step = function() end, Legs = function()
			return 1
		end })
		for _, name in { "SmashService", "StrikeService" } do
			here.stand(base .. `Services/{name}.luau`, {})
		end
		here.stand(base .. "Services/StateService.luau", { Tell = function(player, why, value)
			table.insert(told, `{player.Name} {why} {value or ""}`)
		end })
		local Service = here.load(base .. "Services/ProblemService.luau")
		local ann = here.join(1, "Ann", V.new(-10, 3, 60))
		local bob = here.join(2, "Bob", V.new(-7, 3, 60))
		for _, player in { ann, bob } do
			local root, humanoid = player.Character.PrimaryPart, player.Character:FindFirstChild("Humanoid")
			humanoid.HipHeight, root.Size, root.AssemblyLinearVelocity = 2, V.new(2, 2, 1), V.new(10, 0, 0) -- walking about
			player.Character.GetScale, player.Character.ScaleTo = function()
				return 1
			end, function() end
		end
		local folder
		local function load(twist: string)
			folder = here.make("Folder", "ContractMap")
			Service.Load({ folder = folder, place = function(at)
				return CF.new(-at.X, at.Y, at.Z)
			end }, { twists = { twist }, seed = 7 }, { V.new(0, 0, 90) })
			Service.Open(1000 + here.now)
		end
		local function go(seconds: number)
			for _ = 1, math.round(seconds * 4) do
				here.run(0.25)
				Service.Step(1000 + here.now)
			end
		end
		load("Birthday")
		go(60)
		check("side by side the candles never go out", ann:GetAttribute("Candle") == true and #noises == 0)
		bob.Character:PivotTo(CF.new(40, 3, 60))
		go(39)
		check("apart they still burn after 39 s", ann:GetAttribute("Candle") == true)
		go(2)
		check("after 40 s they go out, everybody hears and so do hunters", ann:GetAttribute("Candle") == false and #noises == 2 and noises[1][1] == "Song" and noises[1][2] == 130 and table.find(told, "Bob HappyBirthday Ann"))
		go(9)
		check("and light again by themselves", ann:GetAttribute("Candle") == true)
		Service.Unload()
		check("the end of a contract takes the candles away", ann:GetAttribute("Candle") == nil and ann:GetAttribute("Wax") == nil)

		load("Bubbles")
		ann.Character:PivotTo(CF.new(0, 3, 90))
		go(0.5)
		check("stepping into a bubble lifts her, with the wind", ann:GetAttribute("Bubble") and ann:GetAttribute("BubbleHigh") == 15 and ann:GetAttribute("BubbleWay"))
		Service.Pop(bob)
		check("nobody else can pop it", ann:GetAttribute("Bubble"))
		Service.Pop(ann)
		check("a jump pops her own", ann:GetAttribute("Bubble") == nil)
		go(4)
		ann.Character:PivotTo(CF.new(0, 3, 90))
		go(3)
		check("there are never more than five", #folder:GetChildren() <= 5)
		ann.Character:PivotTo(CF.new(0, 3, -5))
		go(1)
		check("nobody is in a bubble in the capsule", ann:GetAttribute("Bubble") == nil)
		ann.Character:PivotTo(CF.new(0, 3, 90))
		for _ = 1, 40 do
			go(0.25)
			if ann:GetAttribute("Bubble") then
				break
			end
		end
		if ann:GetAttribute("Bubble") then
			go(5.5)
			check("a bubble ends after 5 s", ann:GetAttribute("Bubble") == nil)
		end
		for round = 1, 2 do
			Service.Unload()
			check(`round {round}: the bubbles are gone`, #folder:GetChildren() == 0 and ann:GetAttribute("Bubble") == nil)
			load("Bubbles")
			go(1)
		end
		here.quit(ann)
		go(3)
		check("leaving breaks nothing", #here.errors == 0)
	end

	-- The candle of the pumpkin and the wheels of the piano, as the server does them.
	local function tricks()
		local here = (theatre :: any)(true)
		local base = "src/run/server/"
		local V, CF = here.Vector3, here.CFrame
		local noises, mind, confined = {} :: { any }, { x = 0, z = 60 }, false
		local slope = 0
		here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Contains = function(at)
			return at.Z < 0
		end })
		here.stand(base .. "Floor.luau", { at = function(at)
			return -at.Z * slope
		end, map = function(position)
			return -position.X, position.Z
		end })
		local creature
		creature = { Wards = {}, Look = function()
			return { mode = "Tired", x = mind.x, z = mind.z, mind = mind }
		end, Noise = function(_, _, loud)
			table.insert(noises, loud)
		end, Confine = function()
			confined = true
		end, Unconfine = function()
			confined = false
		end }
		here.stand(base .. "Services/CreatureService.luau", creature)
		for _, name in { "SmashService", "StorageService", "StrikeService", "StateService" } do
			here.stand(base .. `Services/{name}.luau`, {})
		end
		local Service = here.load(base .. "Services/TrickService.luau")
		local folder = here.make("Folder", "ContractMap")
		local map = { folder = folder, loot = {}, place = function(at)
			return CF.new(-at.X, at.Y, at.Z)
		end }
		local function make(): any
			local model = here.make("Part", "Target") -- one part stands in for the whole model
			model.PrimaryPart = model
			model.CFrame = CF.new(0, 1.5, 60)
			return model
		end
		local ann = here.join(1, "Ann", V.new(3, 3, 60))
		local model = make()
		local function at(z: number)
			model.CFrame = CF.new(0, 1.5, z)
		end
		local function go(seconds: number, state: string, carrier: any, speed: number?, z: { number }?)
			for _ = 1, math.round(seconds * 10) do
				here.run(0.1)
				if speed and z then
					z[1] += speed * 0.1
					at(z[1])
				end
				Service.Step(1000 + here.now, state, carrier)
			end
		end
		check("they work whatever the task is", Service.Anytime("Pumpkin") and Service.Anytime("Piano"))

		Service.Load(map, "Pumpkin", model, 1, 1)
		go(1, "Loose")
		check("its light is a safe circle where it stands", model:GetAttribute("Lit") and creature.Glow and creature.Glow.wide == 7)
		local z = { 60 }
		ann:SetAttribute("Hurry", true)
		go(1, "Carried", ann, 12, z)
		check("running with it blows it out", model:GetAttribute("Lit") == false and creature.Glow == nil)
		ann:SetAttribute("Hurry", nil)
		go(4.5, "Carried", ann)
		check("standing still lights it", model:GetAttribute("Lit") and creature.Glow and math.abs(creature.Glow.z - z[1]) < 0.1)
		go(1, "Aboard")
		check("no circle once it is aboard", creature.Glow == nil)
		Service.Unload()
		check("and none after the contract", creature.Glow == nil)

		model = make()
		Service.Load(map, "Piano", model, 1, 1)
		z = { 60 }
		go(2, "Carried", ann, 10, z)
		check("a note with every step, softly with only one beside it: loud", #noises >= 4 and noises[#noises] == 120)
		local bob = here.join(2, "Bob", V.new(-2, 3, z[1]))
		ann.Character:PivotTo(CF.new(2, 3, z[1] + 2))
		go(0.5, "Carried", ann, 10, z)
		check("two beside it and it plays softly", noises[#noises] == 12)
		go(2, "Loose")
		check("on flat ground it stays where it is put", not confined and math.abs(model:GetPivot().Position.Z - z[1]) < 0.01)
		slope = 0.2
		go(0.3, "Carried", ann)
		go(2, "Loose")
		check("put down on a slope it rolls away downhill", confined and mind.z > z[1] + 8 and math.abs(model:GetPivot().Position.Z - mind.z) < 0.1)
		go(6, "Loose")
		check("and stops after a while", not confined)
		go(0.3, "Carried", ann)
		go(0.5, "Loose")
		go(0.2, "Carried", ann)
		check("picking it up stops it", not confined)
		Service.Unload()
		here.quit(bob)
		check("nothing breaks", #here.errors == 0)
	end

	if part == "server" then
		tricks()
		problems()
		server()
	else
		words()
		candles()
		things()
		tornado()
		gnome()
		gingerbread()
	end
	return done()
end
