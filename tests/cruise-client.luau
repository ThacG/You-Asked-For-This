--!strict
-- The cruise ship from both ends: the script of a client moves a pretend body, the server sees it late and checks it, and every message
-- takes its time in between. The floor pushes, rails and crouching help, and the chandelier carries people on a slow line as well.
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
		local bound: { [string]: any } = {}
		function here.services.RunService.BindToRenderStep(_: any, name: string, _: any, act: any)
			bound[name] = act
		end
		function here.services.RunService.UnbindFromRenderStep(_: any, name: string)
			bound[name] = nil
		end
		local base, client = "src/run/server/", "src/run/client/"
		local V, CF = here.Vector3, here.CFrame
		local Cruise = here.load("src/run/shared/Cruise.luau")
		local DECK = 10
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

		-- The server on a real ship
		here.load(base .. "Body.luau")
		here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, DECK, 0), Origin = CF.new(0, DECK, -10), Contains = function(at)
			return at.Z < 0
		end })
		local none = function() end
		here.stand(base .. "Services/CarryService.luau", { Refloat = none })
		here.stand(base .. "Services/CreatureService.luau", { Hunters = function()
			return {}
		end, Prey = none, Look = none, Noise = none, Reroute = none, Trip = none })
		here.stand(base .. "Services/SmashService.luau", { Wall = none, Watch = none })
		here.stand(base .. "Tally.luau", { secret = none })
		here.stand(base .. "Services/StateService.luau", { Cruise = remote, Tell = none })
		here.stand("src/run/shared/LootArt.luau", { ready = function()
			return true
		end })
		here.stand(base .. "Services/StorageService.luau", { Lying = function()
			return {}
		end, Ledger = function()
			return { items = {} }
		end, Held = none, Return = none, Float = none, Spawn = function()
			return { id = 1 }
		end })
		here.make("Terrain", "Terrain", here.workspace)
		local Floor = here.load(base .. "Floor.luau")
		local map = here.load(base .. "Maps/Rooms.luau").Build(CF.new(0, DECK, 0), 3, { finds = { "LastBand", "LateGuest" } }, "Cruise")
		Floor.Deck = map.deck
		map.folder.Parent = here.workspace
		map.folder:SetAttribute("Place", "Cruise")
		for _, item in map.folder:GetDescendants() do -- the pretend service only finds what is on its list
			for _, tag in { "SwellPlate", "ShipJelly", "ShipChandelier", "ShipSafe", "ShipDome", "ShipPorthole", "ShipGuestDoor", "ShipStage", "ShipWheelUse", "ShipPumpUse", "ShipHorn", "ShipWaiter" } do
				if item:HasTag(tag) then
					here.tag(item, tag)
				end
			end
		end
		local net = map.plan.ship
		local now: any = { row = { stun = 3 }, random = Random.new(1), reward = 1, now = 0, opened = 0, spots = {}, gates = {}, map = map, seed = 3 }
		local act = here.load(base .. "CruiseActs.luau")({ toMap = Floor.map, everybody = none, refloat = none, gate = none }).Swell
		act.load(now)
		here.tag(now.ship.home, "ShipNet")
		local Grid, grid = here.load(base .. "Creatures/Grid.luau"), now.ship.floor

		-- The client
		local sounds, calm = {} :: { [string]: number }, false
		for name, value in {
			Fx = { Step = none, Splash = none, Sparkle = none, Mist = none },
			Sfx = { at = function(_, file)
				sounds[file] = (sounds[file] or 0) + 1
			end, play = none },
			Ui = { calm = function()
				return calm
			end },
			Props = { has = none, plain = function()
				return here.make("Part", "Art", here.workspace)
			end, burst = none },
			Poses = { apply = none, Hang = {} },
			Obey = { look = function()
				return { particles = 1 }
			end },
		} :: { [string]: any } do
			here.stand(`{if name == "Ui" or name == "Obey" then "src/lobby/client/" else client}{name}.luau`, value)
		end
		here.stand("src/common/shared/Art.luau", { of = function()
			return ""
		end })
		here.services.UserInputService.JumpRequest = here.signal()
		here.players.LocalPlayer = me
		local folder = here.make("Configuration", "RunState", here.replicated)
		remote.Name = "Cruise"
		folder.Cruise = remote
		here.workspace.CurrentCamera = { CFrame = CF.new(0, 20, 60) }
		local root, humanoid = me.Character:FindFirstChild("HumanoidRootPart"), me.Character:FindFirstChildOfClass("Humanoid")
		root.Size, root.AssemblyLinearVelocity = V.new(2, 2, 1), V.zero
		humanoid.HipHeight, humanoid.PlatformStand = 2, false
		here.workspace.ChildRemoved = here.signal()
		here.workspace.Blockcast = none
		local controller = here.load(client .. "Controllers/CruiseController.luau")
		controller.Start()

		local frame, backs = 0, 0
		local past: { { at: number, cf: any } } = {}
		local low: number? = nil -- the floor under the feet, or nothing for free fall
		local function pass(seconds: number, each: (() -> ())?)
			for _ = 1, math.round(seconds * 30) do
				here.run(1 / 30)
				frame += 1
				if each then
					each()
				end
				here.services.RunService.PreSimulation:Fire(1 / 30)
				if not humanoid.PlatformStand then
					local way = root.AssemblyLinearVelocity
					local goal = root.Position + way / 30
					root.CFrame = CF.new(goal.X, if low then low + 3 else goal.Y, goal.Z)
				end
				here.services.RunService.Stepped:Fire(here.now, 1 / 30)
				here.services.RunService.PreRender:Fire(1 / 30)
				table.insert(past, { at = here.now, cf = root.CFrame })
				while past[2] and past[2].at <= here.now - lag do
					table.remove(past, 1)
				end
				local cf = root.CFrame -- the server sees where they were a moment ago
				root.CFrame = past[1].cf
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
				backs += if (root.Position - past[1].cf.Position).Magnitude > 0.5 then 1 else 0
				root.CFrame = cf
			end
		end
		local function press()
			here.services.UserInputService.JumpRequest:Fire()
		end
		local function stand(x: number, z: number, high: number?)
			local at = map.place(V.new(x, 2.9 + (high or 0), z)).Position
			low = at.Y - 3
			root.CFrame, root.AssemblyLinearVelocity = CF.new(at), V.zero
			table.clear(past)
		end
		local function across(): number
			return -root.Position.X
		end
		pass(2)
		local opened = now.ship.opened
		local function time(): number
			return here.now + 1000 - opened
		end
		local function till(t: number)
			pass(math.max(0, t - time()))
		end
		check(say("nothing by itself"), not humanoid.PlatformStand and #asked == 0 and bound.ShipLean ~= nil)
		press()
		check(say("a jump is a jump"), not humanoid.PlatformStand and #asked == 0)

		-- A place with room to slide and nothing to hold on to
		local function room(deck: number, side: number): (number, number)
			local random = Random.new(deck + 9)
			for _ = 1, 80000 do
				local x, z = random:NextInteger(-85, 85) * 2, random:NextInteger(10, 170) * 2 + deck * Cruise.Deck
				local fine = true
				for far = -2, 30, 2 do
					fine = fine and Grid.open(grid, x + side * far, z) and Cruise.free(net, x + side * far, z) and not Cruise.hold(net.holds, x + side * far, z, 3)
				end
				if fine then
					return x, z
				end
			end
			check(say("there is room"), false)
			return 0, 300
		end
		local function swell(round: number, deck: number, before: (() -> ())?): number
			local way = now.ship.home:GetAttribute(`S{round}`) or Cruise.side(3, round)
			till(round * 45 - 2)
			local x, z = room(deck, way)
			stand(x, z)
			if before then
				before()
			end
			till(round * 45 + 7.3)
			return (across() - x) * way
		end
		local far = swell(1, 0)
		check(say(`the ship carries you to the lower side: {math.round(far)}`), far > 28 and far < 100)
		check(say("one hears it coming"), sounds.ShipWarn and sounds.ShipLean)
		check(say("loot hears that it is over"), map.folder:GetAttribute("Leaning") == nil)
		local anchor = lag == 0.1 -- in one of the three worlds it is an anchor in the arms, see LootLife
		me:SetAttribute("Gait", if anchor then "Walk" else "Sneak")
		me:SetAttribute("LootAnchor", if anchor then true else nil)
		check(say(if anchor then "an anchor holds" else "crouching holds"), math.abs(swell(2, 0, function()
			pass(4)
			check(say("loot knows that the ship leans"), map.folder:GetAttribute("Leaning") == true)
		end)) < 0.1)
		me:SetAttribute("LootAnchor", nil)
		me:SetAttribute("Gait", nil)
		for deck = 1, 2 do
			check(say(`it pushes on deck {deck} too`), swell(2 + deck, deck) > 25)
		end

		-- The safe, which is at its goal for the server at once, is drawn on its way
		local box = map.ship.safe
		till(225 - 1)
		local parts = box:GetDescendants()
		local core = box.PrimaryPart
		local way = now.ship.home:GetAttribute("S5")
		if Cruise.roll(now.ship.at, way, 7, net.safe.run) ~= now.ship.at then
			local from = -core.Position.X
			till(226.2)
			local on = (-core.Position.X - from) * way
			check(say(`the safe rolls: {math.round(on * 10) / 10}`), on > 8 and on < 18)
			till(232.5)
			check(say("and arrives"), math.abs(-core.Position.X - net.safe.x - now.ship.at) < 0.1)
		end
		check(say("it is made of something"), #parts > 0)

		-- A rail holds. One on the ground deck, with free floor beside it.
		till(260)
		local rail = nil :: any
		for _, one in net.holds do
			rail = rail or (if one.z < 360 and Cruise.free(net, one.x, one.z) then one else nil)
		end
		stand(rail.x, rail.z)
		till(277.3)
		check(say("a rail holds"), math.abs(across() - rail.x) < 0.1)
		stand(6, 12)
		till(322.3)
		check(say("in front of the capsule nobody is moved"), math.abs(across() - 6) < 0.1)

		-- The chandelier: from the gallery, in the middle of a swell
		local function seat(number: number): any
			local t = time()
			local a, b, c = Cruise.seat(Cruise.swing(t, now.ship.home:GetAttribute(`S{math.max(1, t // 45)}`)), number)
			return map.place(V.new(net.hall.x + a, c, net.hall.z + b)).Position
		end
		till(350)
		stand(0, 200)
		press()
		check(say("too far away for the chandelier"), not humanoid.PlatformStand)
		till(362)
		low = nil
		root.CFrame = CF.new(seat(2) + V.new(0, 1, 4))
		table.clear(past)
		pass(0.2, function()
			root.CFrame = CF.new(seat(2) + V.new(0, 1, 4))
		end)
		press()
		check(say("on it at once"), humanoid.PlatformStand == true)
		backs, refused = 0, 0
		pass(8)
		local number = me:GetAttribute("Lamp")
		check(say("the server agrees"), number ~= nil and me:GetAttribute("Ride") == "Chandelier" and refused == 0)
		check(say("it takes you along, and nobody is put back"), number and (root.Position - seat(number)).Magnitude < 5 and humanoid.PlatformStand and backs == 0)
		-- The model swings with the same sums as the seats.
		local light = map.ship.lights
		local arm = nil :: any
		for _, part in light:GetChildren() do
			if part.Name == "Arm" then
				for number_ = 1, 4 do
					local gap = part.Position - seat(number_)
					arm = math.min(arm or math.huge, gap.Magnitude)
				end
			end
		end
		check(say(`people stand on the ring, and not beside it: {math.round((arm or 99) * 10) / 10}`), arm and arm < 2.5)
		press()
		pass(0.5 + lag * 2)
		check(say("off again"), not humanoid.PlatformStand and me:GetAttribute("Lamp") == nil and next(now.ship.seats) == nil)
		root.AssemblyLinearVelocity = V.zero
		pass(1.2)
		for taken = 1, 4 do
			now.ship.seats[taken] = { Parent = true, UserId = 50 + taken, GetAttribute = none, SetAttribute = none, Character = nil } :: any
		end
		local keep = table.clone(now.ship.seats)
		local function full()
			now.ship.seats = table.clone(keep)
		end
		pass(0.2, function()
			full()
			root.CFrame = CF.new(seat(2) + V.new(0, 1, 4))
		end)
		press()
		check(say("their own screen cannot know"), humanoid.PlatformStand == true)
		pass(lag * 2 + 0.4, full)
		check(say("the server says no, and you let go"), not humanoid.PlatformStand and refused == 1)
		table.clear(now.ship.seats)
		root.AssemblyLinearVelocity = V.zero

		-- The camera tips, unless effects are reduced. The sea is only there from the open deck.
		till(408)
		local camera = here.workspace.CurrentCamera
		local level = CF.new(0, 20, 60)
		camera.CFrame = level
		bound.ShipLean()
		check(say("the camera tips a little"), math.abs(camera.CFrame.RightVector.Y) > 0.02 and math.abs(camera.CFrame.RightVector.Y) < 0.05)
		camera.CFrame, calm = level, true
		bound.ShipLean()
		check(say("never with reduced effects"), camera.CFrame.RightVector.Y == 0)
		calm = false
		check(say("no sea indoors"), me:GetAttribute("OnDeck") == nil)
		camera.CFrame = CF.new(-net.hall.x - 90 * (if net.hall.x > 0 then -1 else 1), DECK + 30, 200)
		pass(0.1)
		check(say("the night sea around the open deck"), me:GetAttribute("OnDeck") == true)
		camera.CFrame = CF.new(0, DECK - 14, 200)
		pass(0.1)
		check(say("and none in the hold"), me:GetAttribute("OnDeck") == nil)

		-- The map goes while somebody hangs up there
		low = nil
		pass(0.2, function()
			root.CFrame = CF.new(seat(1) + V.new(0, 1, 4))
		end)
		press()
		check(say("hanging again"), humanoid.PlatformStand == true)
		pass(0.6)
		act.unload(now)
		map.folder.Parent = nil
		here.workspace.ChildRemoved:Fire(map.folder)
		check(say("the end of a contract puts everybody on their feet"), not humanoid.PlatformStand and me:GetAttribute("Ride") == nil and me:GetAttribute("OnDeck") == nil and bound.ShipLean == nil)
		press()
		check(say("jumping is only jumping again"), not humanoid.PlatformStand)
		check(`{#here.errors} errors: {here.errors[1]}`, #here.errors == 0)
		map.folder:Destroy()
	end
	return if #failed == 0 then `PASS cruise-client ({checks} checks)` else `{checks} checks, {#failed} failed. FAILED {table.concat(failed, "; ")}`
end
