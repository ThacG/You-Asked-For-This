--!strict
-- The swimming pool from both ends: the script of a client moves a pretend body, the server sees it late and checks it, and every message
-- takes its time in between. A slow line has to feel like a fast one, and nobody honest may ever be put back.
return function(theatre: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and not table.find(failed, rule) then
			table.insert(failed, rule)
		end
	end
	for _, lag in { 0.02, 0.1, 0.25 } do -- seconds for one way
		local function say(rule: string): string
			return `{math.round(lag * 1000)} ms one way: {rule}`
		end
		local here = theatre(true)
		here.services.MaterialService, here.services.Debris = here.make("MaterialService"), here.make("Debris")
		local base, client = "src/run/server/", "src/run/client/"
		local V, CF = here.Vector3, here.CFrame
		local Pool = here.load("src/run/shared/Pool.luau")
		local DECK = 10
		local told = {} :: { string }
		local post: { { at: number, act: () -> () } } = {}
		local function later(act: () -> ())
			table.insert(post, { at = here.now + lag, act = act })
		end
		local me = here.join(1, "me", V.new(0, DECK + 3, 6))
		local remote: any = { OnServerEvent = here.signal(), OnClientEvent = here.signal() }
		local asked, refused = {} :: { string }, 0
		function remote:FireServer(...: any)
			local list = table.pack(...)
			table.insert(asked, list[1])
			later(function()
				remote.OnServerEvent:Fire(me, table.unpack(list, 1, list.n))
			end)
		end
		function remote:FireClient(_: any, ...: any)
			local list = table.pack(...)
			refused += 1
			later(function()
				remote.OnClientEvent:Fire(table.unpack(list, 1, list.n))
			end)
		end

		-- The server on a real building
		here.load(base .. "Body.luau")
		here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, DECK, 0), Origin = CF.new(0, DECK, -10), Contains = function(at)
			return at.Z < 0
		end })
		local none = function() end
		here.stand(base .. "Services/CarryService.luau", { Refloat = none })
		here.stand(base .. "Services/CreatureService.luau", { Hunters = function()
			return {}
		end, Prey = none, Noise = none, Stick = none })
		here.stand(base .. "Services/SmashService.luau", {})
		here.stand(base .. "Tally.luau", { secret = none })
		here.stand(base .. "Services/StateService.luau", { Pool = remote, Tell = function(_, why)
			table.insert(told, why)
		end })
		here.stand("src/run/shared/LootArt.luau", { ready = function()
			return true
		end })
		local number = 0
		here.stand(base .. "Services/StorageService.luau", { Lying = function()
			return {}
		end, Ledger = function()
			return { items = {} }
		end, Held = none, Return = none, Float = none, At = function()
			return V.zero
		end, Spawn = function()
			number += 1
			return { id = number }
		end })
		local terrain = here.make("Terrain", "Terrain", here.workspace)
		;(terrain :: any).FillBlock = none
		terrain.WaterWaveSize, terrain.WaterWaveSpeed = 0.15, 10
		local Floor = here.load(base .. "Floor.luau")
		local map = here.load(base .. "Maps/Rooms.luau").Build(CF.new(0, DECK, 0), 3, { finds = { "PoolDiver", "LostKey" } }, "Pool")
		Floor.Deck = map.deck
		map.folder.Parent = here.workspace
		map.folder:SetAttribute("Place", "Pool")
		for _, item in map.folder:GetDescendants() do -- the pretend service only finds what is on its list
			for _, tag in { "PoolWater", "PoolDuck", "PoolWheel", "PoolBell", "PoolChain", "PoolDoor", "PoolLeaf" } do
				if item:HasTag(tag) then
					here.tag(item, tag)
				end
			end
		end
		local net = map.plan.pool
		local now: any = { row = {}, random = Random.new(1), reward = 1, now = 0, opened = 0, spots = {}, map = map, seed = 3 }
		local act = here.load(base .. "PoolActs.luau")({ toMap = Floor.map, everybody = none, refloat = none }).Slides
		act.load(now)
		here.tag(now.pool.home, "PoolNet")
		here.tag(now.pool.diver.part, "PoolDiver")
		here.tag(now.pool.key.part, "PoolRing")

		-- The client, on a phone that draws 30 frames a second
		local sounds = {} :: { [string]: number }
		for name, value in {
			Fx = { Step = none, Splash = none, Sparkle = none, Mist = none }, Poses = { apply = none },
			Sfx = { at = function(_, file)
				sounds[file] = (sounds[file] or 0) + 1
			end, play = none, share = function()
				return 1
			end },
			Ui = { calm = function()
				return false
			end, text = function()
				return 1
			end, make = function(class, _, parent)
				return here.make(class, class, parent)
			end },
			Props = { has = function()
				return false
			end, plain = function()
				return here.make("Part", "Art")
			end, burst = none, puffs = none, drop = none },
		} :: { [string]: any } do
			here.stand(`{if name == "Ui" then "src/lobby/client/" else client}{name}.luau`, value)
		end
		here.stand(client .. "Sticker.luau", { bubble = function() end })
		here.stand("src/common/shared/Art.luau", { of = function()
			return ""
		end })
		here.services.UserInputService.JumpRequest = here.signal()
		here.services.ProximityPromptService.PromptButtonHoldBegan, here.services.ProximityPromptService.PromptButtonHoldEnded = here.signal(), here.signal()
		here.players.LocalPlayer = me
		local state = here.make("Configuration", "RunState", here.replicated)
		remote.Name = "Pool"
		state.Pool = remote
		here.workspace.CurrentCamera = { CFrame = CF.new(0, 20, 60) }
		local root, humanoid = me.Character:FindFirstChild("HumanoidRootPart"), me.Character:FindFirstChildOfClass("Humanoid")
		root.Size, root.AssemblyLinearVelocity = V.new(2, 2, 1), V.zero
		humanoid.HipHeight, humanoid.JumpHeight, humanoid.MoveDirection, humanoid.PlatformStand = 2, 7.2, V.zero, false
		function humanoid.ChangeState() end
		here.workspace.ChildRemoved = here.signal()
		here.workspace.Blockcast = none
		-- What is under a foot: the floor upstairs with its holes, the slides in them, and the ground with its water.
		local function floor(at: any): number
			local x, y, z = -at.X, at.Y - DECK, at.Z
			if y > Pool.Slide.top - 1 then
				for _, slide in net.slides do
					local along, aside = Pool.along(slide, x, z + 400)
					if along > 0 and along < Pool.Slide.hole and aside < 3.5 then
						local _, _, down = Pool.at(slide, along)
						return DECK + down
					end
				end
				return DECK + Pool.Slide.top - 0.1
			end
			return DECK - 0.1 - Pool.depth(net, x, z)
		end
		local controller = here.load(client .. "Controllers/PoolController.luau")
		controller.Start()

		local frame, fall, wades = 0, 0, 0
		local past: { { at: number, cf: any, way: any } } = {}
		local backs = 0
		local pace = 16
		local function pass(seconds: number, each: (() -> ())?)
			for _ = 1, math.round(seconds * 30) do
				here.run(1 / 30)
				frame += 1
				if each then
					each()
				end
				here.services.RunService.PreSimulation:Fire(1 / 30)
				if not humanoid.PlatformStand then
					local high = root.Position.Y - 3 - floor(root.Position)
					local swims = Pool.depth(net, -root.Position.X, root.Position.Z) > Pool.Swim and root.Position.Y < DECK + 3
					fall = if swims then (DECK + 0.5 - root.Position.Y) * 4 elseif high > 0.05 then fall - 196.2 / 30 else 0
					root.AssemblyLinearVelocity = humanoid.MoveDirection * pace + V.new(0, fall, 0)
				else
					fall = 0
				end
				local goal = root.Position + root.AssemblyLinearVelocity / 30
				root.CFrame = CF.new(goal.X, if humanoid.PlatformStand then goal.Y else math.max(goal.Y, floor(goal) + 3), goal.Z)
				here.services.RunService.Stepped:Fire(here.now, 1 / 30)
				here.services.RunService.PreRender:Fire(1 / 30)
				table.insert(past, { at = here.now, cf = root.CFrame, way = root.AssemblyLinearVelocity })
				while past[2] and past[2].at <= here.now - lag do
					table.remove(past, 1)
				end
				-- The server sees where they were a moment ago. If it moves them, they hear of it a moment later.
				local cf, way = root.CFrame, root.AssemblyLinearVelocity
				root.CFrame, root.AssemblyLinearVelocity = past[1].cf, past[1].way
				for i = #post, 1, -1 do
					if here.now >= post[i].at then
						table.remove(post, i).act()
					end
				end
				here.heartbeat:Fire(1 / 30)
				if frame % 4 == 0 then
					now.now = here.now
					act.step(now, here.now)
				end
				local moved = root.CFrame
				if (moved.Position - past[1].cf.Position).Magnitude > 0.5 then
					backs += 1
					later(function()
						root.CFrame = moved
					end)
				end
				root.CFrame, root.AssemblyLinearVelocity = cf, way
				wades += if me:GetAttribute("Wade") then 1 else 0
			end
		end
		local function press()
			here.services.UserInputService.JumpRequest:Fire()
		end
		pass(2)
		check(say("nothing by itself"), humanoid.PlatformStand == false and #asked == 0)
		press()
		check(say("a jump is a jump"), humanoid.PlatformStand == false)

		-- Every slide, walking and running
		for index, slide in net.slides do
			local m = slide.mouth
			for _, fast in { false, true } do
				me:SetAttribute("Gait", if fast then "Sprint" else nil)
				pace = if fast then 21 else 16
				root.CFrame = CF.new(-(m.x - m.dx * 8), DECK + Pool.Slide.top + 3, m.z - 400 - m.dz * 8)
				table.clear(past)
				backs, refused = 0, 0
				humanoid.MoveDirection = V.new(-m.dx, 0, m.dz)
				local took, tops = 0, 0
				pass(0.8, function()
					took += if humanoid.PlatformStand then 1 / 30 else 0
				end)
				check(say(`down slide {index}`), humanoid.PlatformStand == true)
				humanoid.MoveDirection = V.zero
				local before = root.Position
				pass(2.4, function()
					tops = math.max(tops, (root.Position - before).Magnitude)
					before = root.Position
				end)
				local lx, lz = Pool.at(slide, Pool.whole(slide, fast), fast)
				local x, z = -root.Position.X, root.Position.Z
				check(say(`feet on the ground again at the end of slide {index}, {if fast then "flying" else "gliding"}`), humanoid.PlatformStand == false and (x - lx) ^ 2 + (z - lz) ^ 2 < 9 and root.Position.Y < DECK + 3.5)
				check(say("no jolts on the way"), tops < 3)
				check(say(`nobody honest is put back on slide {index}`), backs == 0 and refused == 0)
				pass(0.5 + lag * 2)
				check(say("the server agrees that it is over"), me:GetAttribute("Ride") == nil and next(now.pool.riders) == nil)
				pass(1.5)
			end
		end
		me:SetAttribute("Gait", nil)
		pace = 16

		-- Running off at once after the ride is not a cheat
		local slide = net.slides[1]
		local m = slide.mouth
		root.CFrame = CF.new(-(m.x - m.dx * 3), DECK + Pool.Slide.top + 3, m.z - 400 - m.dz * 3)
		table.clear(past)
		backs = 0
		local fdx, fdz = slide.foot.dx, slide.foot.dz
		pass(5, function()
			humanoid.MoveDirection = if humanoid.PlatformStand or root.Position.Y > DECK + 10 then V.new(-m.dx, 0, m.dz) else V.new(-fdx, 0, fdz)
		end)
		check(say("running on after a slide is fine"), backs == 0 and humanoid.PlatformStand == false)
		humanoid.MoveDirection = V.zero

		-- Waves: one stands in the basin and is carried, and then holds on
		local opened = now.pool.opened
		local function wave(): string?
			return (Pool.now(here.now + 1000 - opened))
		end
		local function untilWave(what: string)
			local limit = here.now + 90
			while wave() ~= what and here.now < limit do
				pass(1 / 30)
			end
		end
		local ladder = now.pool.holds[1]
		local b = net.basin
		root.CFrame = CF.new(-b.x, DECK + 0.5, b.z + 15)
		untilWave("Run")
		backs = 0
		local z0 = root.Position.Z
		pass(3)
		check(say(`the waves carry you to the shallow end, {math.round(z0 - root.Position.Z)}`), z0 - root.Position.Z > 28)
		pass(6)
		check(say("and nobody is put back for it"), backs == 0)
		check(say("one hears the bell and the waves"), sounds.CallBell and sounds.TideRush)
		pass(10)
		untilWave("Bell")
		root.CFrame = CF.new(-(ladder.x + net.ladders[1].dx * 2), DECK + 0.5, ladder.z + net.ladders[1].dz * 2)
		table.clear(past)
		pass(0.5)
		press()
		check(say("holding on works at once"), humanoid.PlatformStand == true)
		pass(0.6 + lag * 2)
		check(say("the server agrees"), me:GetAttribute("HandHold") == 1)
		untilWave("Run")
		local stays = root.Position
		pass(6)
		check(say("whoever holds on stays"), (root.Position - stays).Magnitude < 0.1 and humanoid.PlatformStand == true and backs == 0)
		pass(3 + lag * 2)
		check(say("and is free after the wave"), humanoid.PlatformStand == false and me:GetAttribute("HandHold") == nil)

		-- The duck
		local function duck(): (number, number)
			local x, z = Pool.duck(net, Pool.drifted(now.pool.duck.far, now.pool.duck.at, now.pool.duck.drifts, here.now + 1000))
			return x, z
		end
		local x, z = duck()
		root.CFrame = CF.new(-x - 6, DECK + 3, z)
		table.clear(past)
		backs, refused = 0, 0
		pass(0.3 + lag)
		x, z = duck()
		root.CFrame = CF.new(-x - 6, DECK + 3, z)
		press()
		check(say("on the duck at once"), humanoid.PlatformStand == true)
		pass(4)
		x, z = duck()
		check(say("it takes you along"), me:GetAttribute("Duck") == 1 and (root.Position.X + x) ^ 2 + (root.Position.Z - z) ^ 2 < 36 and root.Position.Y > DECK + 5 and backs == 0 and refused == 0)
		press()
		pass(0.5 + lag * 2)
		check(say("and off again"), humanoid.PlatformStand == false and me:GetAttribute("Duck") == nil and next(now.pool.seats) == nil)

		-- The server says no: three others sit there already
		for seat = 1, 3 do
			now.pool.seats[seat] = { Parent = true, UserId = 50 + seat, GetAttribute = none, SetAttribute = none, Character = nil } :: any
		end
		local keep = table.clone(now.pool.seats)
		x, z = duck()
		root.CFrame = CF.new(-x - 6, DECK + 3, z)
		table.clear(past)
		pass(0.4, function()
			now.pool.seats = table.clone(keep)
		end)
		x, z = duck()
		root.CFrame = CF.new(-x - 6, DECK + 3, z)
		press()
		check(say("their own screen cannot know"), humanoid.PlatformStand == true)
		pass(lag * 2 + 0.3, function()
			now.pool.seats = table.clone(keep)
		end)
		check(say("the server says no, and you stand"), humanoid.PlatformStand == false and me:GetAttribute("Duck") == nil and refused == 1)
		table.clear(now.pool.seats)

		-- What one sees: the water sinks with the plug, the door opens
		now.pool.out = here.now + 1000
		now.pool.home:SetAttribute("Plug", now.pool.out)
		local sheet = map.pool.plates[1]
		pass(6)
		check(say("the canals run dry on the screen"), sheet.Transparency == 1 and map.pool.door:GetAttribute("Open") == true)
		pass(60)
		pass(6)
		check(say("and fill again"), sheet.Transparency < 1)

		-- The map goes while somebody is on a slide
		root.CFrame = CF.new(-(m.x - m.dx * 2), DECK + Pool.Slide.top + 3, m.z - 400 - m.dz * 2)
		table.clear(past)
		humanoid.MoveDirection = V.new(-m.dx, 0, m.dz)
		pass(0.6)
		check(say("sliding again"), humanoid.PlatformStand == true)
		act.unload(now)
		map.folder.Parent = nil
		here.workspace.ChildRemoved:Fire(map.folder)
		check(say("the end of a contract puts everybody on their feet"), humanoid.PlatformStand == false and me:GetAttribute("Ride") == nil)
		check(say("and the sea is as before"), terrain.WaterWaveSize == 0.15 and terrain.WaterWaveSpeed == 10)
		press()
		check(say("jumping is only jumping again"), humanoid.PlatformStand == false)
		check(`{#here.errors} errors: {here.errors[1]}`, #here.errors == 0)
		map.folder:Destroy()
	end
	return if #failed == 0 then `PASS pool-client ({checks} checks)` else `{checks} checks, {#failed} failed. FAILED {table.concat(failed, "; ")}`
end
