--!strict
-- Swinging from both ends: the script of a client moves a pretend body, the server checks it, and every message takes its time in between.
-- A slow line has to feel like a fast one, and nobody honest may ever be put back.
return function(_: any, theatre: any): string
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
		local base, client = "src/run/server/", "src/run/client/"
		local V, CF = here.Vector3, here.CFrame
		local Jungle = here.load("src/run/shared/Jungle.luau")
		local told, trips = {} :: { string }, 0
		-- A remote that takes its time.
		local post: { { at: number, act: () -> () } } = {}
		local function later(act: () -> ())
			table.insert(post, { at = here.now + lag, act = act })
		end
		local me = here.join(1, "me", V.new(0, 3, 60))
		local remote: any = { OnServerEvent = here.signal(), OnClientEvent = here.signal() }
		function remote:FireServer(...: any)
			local list = table.pack(...)
			later(function()
				remote.OnServerEvent:Fire(me, table.unpack(list, 1, list.n))
			end)
		end
		function remote:FireClient(_: any, ...: any)
			local list = table.pack(...)
			later(function()
				remote.OnClientEvent:Fire(table.unpack(list, 1, list.n))
			end)
		end

		-- The server, with one vine over the gorge and flat ground all around.
		local v: any = { side = 1, lane = 120, temple = { x = 120, z = 280 }, ladders = { { x = -90, z = 143, way = 1 } }, crossings = {}, line = 0, pool = -150, vines = { { x = 0, z = 150, y = Jungle.Tied, tree = 1, line = true } }, nests = {}, plants = {}, flocks = {}, doors = {}, trees = {} }
		local function ground(x: number, z: number): number
			return -Jungle.down(v, x, z)
		end
		here.load(base .. "Body.luau")
		here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Contains = function()
			return false
		end })
		here.stand(base .. "Services/CarryService.luau", { Refloat = function() end })
		here.stand(base .. "Services/CreatureService.luau", { Hunters = function()
			return {}
		end, Trip = function()
			trips += 1
		end, Loose = function() end, Reroute = function() end, Noise = function() end })
		here.stand(base .. "Services/SmashService.luau", { Pit = function() end, Broken = function()
			return {}
		end })
		here.stand(base .. "Services/StateService.luau", { Vine = remote, Tell = function(_, why)
			table.insert(told, why)
		end })
		here.stand(base .. "Services/StorageService.luau", { Lying = function()
			return {}
		end, Ledger = function()
			return here.load(base .. "Ledger.luau").new(here.load("src/run/shared/RunConfig.luau"))
		end, Held = function() end, Spawn = function()
			return { id = 1 }
		end, Return = function() end })
		local folder = here.make("Folder", "ContractMap", here.workspace)
		folder:SetAttribute("Place", "Jungle")
		local hook = here.make("Part", "VineHook", folder)
		hook.CFrame = CF.new(0, Jungle.Tied, 150)
		hook:SetAttribute("Index", 1)
		here.tag(hook, "JungleVine")
		local plate = here.make("Part", "IdolPlate", folder)
		local now: any = {
			row = { wade = 0.75 }, random = Random.new(1), reward = 1, now = 0, opened = 0, spots = {},
			map = { folder = folder, plan = { vale = v, crossings = {}, things = {}, pieces = {} }, place = function(at)
				return CF.new(-at.X, at.Y + ground(at.X, at.Z), at.Z)
			end, jungle = { vines = { hook }, bridges = {}, nests = {}, plants = {}, flocks = {}, stone = plate, plate = plate, folder = folder, deck = function() end } },
		}
		local act = here.load(base .. "JungleActs.luau")({ toMap = function(position)
			return -position.X, position.Z
		end, everybody = function() end, hit = function() end, refloat = function() end }).Vines
		act.load(now)
		now.jungle.idol = nil -- no temple here

		-- The client, on a phone that draws 30 frames a second.
		local none = function() end
		local drawn: { [string]: any } = {}
		-- A plant as the server builds it, a flock, and the arm of the sloth.
		local bed = here.make("Model", "SnapPlant", folder)
		local foot = CF.new(20, 0, 110)
		local mouth, jaw = here.make("Part", "Hook", bed), here.make("Part", "SnapJawTop", bed)
		mouth.CFrame = foot * CF.new(0, 1, 0)
		local hinge = foot * CF.new(0, 4.9, -3.1)
		jaw.CFrame = hinge * CF.Angles(Jungle.Open, 0, 0) * CF.new(0, 1, 3)
		here.tag(mouth, "JunglePlant")
		local perch = here.make("Part", "Flock", folder)
		perch.CFrame = CF.new(-20, 0.5, 110)
		here.tag(perch, "JungleFlock")
		local arm = here.make("Part", "BreakSlothArm", folder)
		local shoulder = CF.new(30, 2.45, 110)
		arm.CFrame = shoulder * CF.new(0, 0, 1)
		arm:SetAttribute("Joint", shoulder)
		here.tag(arm, "JungleLimb")
		for name, value in {
			Fx = { Step = none, Splash = none, Feathers = none }, Sfx = { at = none, play = none, share = function()
				return 1
			end }, Poses = { apply = none, Hero = {} }, Ui = { calm = function()
				return false
			end, make = none },
			Props = { has = function()
				return false
			end, plain = function()
				return here.make("Part", "Art")
			end, burst = none, puffs = none, drop = none, make = function(name)
				return { name = name, pieces = {} }
			end, put = function(item, at)
				drawn[item.name or "Wing"] = at
			end },
		} :: { [string]: any } do
			here.stand(`{if name == "Ui" then "src/lobby/client/" else client}{name}.luau`, value)
		end
		here.stand(client .. "Sticker.luau", { bubble = function() end })
		here.stand("src/common/shared/Art.luau", { of = function()
			return ""
		end })
		here.services.UserInputService.JumpRequest = here.signal()
		here.players.LocalPlayer = me
		local state = here.make("Configuration", "RunState", here.replicated)
		remote.Name = "Vine"
		state.Vine = remote
		here.workspace.CurrentCamera = { CFrame = CF.new(0, 10, 100) }
		local root, humanoid = me.Character:FindFirstChild("HumanoidRootPart"), me.Character:FindFirstChildOfClass("Humanoid")
		root.Size, root.AssemblyLinearVelocity = V.new(2, 2, 1), V.zero
		humanoid.HipHeight, humanoid.JumpHeight, humanoid.MoveDirection, humanoid.PlatformStand = 2, 7.2, V.zero, false
		function humanoid.ChangeState() end
		local function floor(at: any): number
			return ground(-at.X, at.Z)
		end
		here.workspace.ChildRemoved = here.signal()
		here.workspace.Blockcast = none
		here.ray = function(from: any, way: any): any
			return if from.Y + way.Y <= floor(from) then { Position = from } else nil
		end
		local controller = here.load(client .. "Controllers/JungleController.luau")
		controller.Start()

		-- Time: frames of the phone, physics, the post, and the steps of the server.
		local frame, steps = 0, 0
		local fall = 0
		local function pass(seconds: number, each: (() -> ())?)
			for _ = 1, math.round(seconds * 30) do
				here.run(1 / 30)
				frame += 1
				if each then
					each()
				end
				here.services.RunService.PreSimulation:Fire(1 / 30)
				if not humanoid.PlatformStand then -- walking: gravity and the ground, and the legs say how fast
					local high = root.Position.Y - 3 - floor(root.Position)
					fall = if high > 0.05 then fall - 196.2 / 30 else 0
					root.AssemblyLinearVelocity = humanoid.MoveDirection * 16 + V.new(0, fall, 0)
				else
					fall = 0
				end
				local goal = root.Position + root.AssemblyLinearVelocity / 30
				root.CFrame = CF.new(goal.X, math.max(goal.Y, floor(goal) + 3), goal.Z)
				here.services.RunService.PreRender:Fire(1 / 30)
				for i = #post, 1, -1 do
					if here.now >= post[i].at then
						table.remove(post, i).act()
					end
				end
				here.heartbeat:Fire(1 / 30)
				if frame % 4 == 0 then
					steps += 1
					now.now = here.now
					act.step(now, here.now)
				end
			end
		end
		pass(1.5)
		local function press()
			here.services.UserInputService.JumpRequest:Fire()
		end
		local way = (jaw.CFrame.Position - hinge.Position)
		check(say("a waiting plant is open, and turns in its hinge"), math.abs(way.Magnitude - math.sqrt(10)) < 0.01 and way.Y > 2 and way.Z > 0)
		mouth:SetAttribute("State", "Hold")
		pass(1)
		way = jaw.CFrame.Position - hinge.Position
		check(say("and shuts around somebody"), math.abs(way.Magnitude - math.sqrt(10)) < 0.01 and way.Y < 2.4)
		check(say("parrots stand on the ground and wear their wings"), drawn.Parrot and math.abs((drawn.Parrot * V.new(0, 0.5, 0.1)).Y) < 0.05 and drawn.Wing and math.abs(drawn.Wing.Position.Y - 0.6) < 0.5)
		check(say("the arm of the sloth hangs down until somebody has waited"), arm.CFrame.Position.Y < shoulder.Position.Y - 0.5)
		press()
		check(say("no vine, no swing"), humanoid.PlatformStand == false)
		root.CFrame = CF.new(0, 3, 128)
		humanoid.MoveDirection = V.new(0, 0, 1)
		pass(0.9)
		press() -- at the edge, running
		check(say("it holds at once"), humanoid.PlatformStand == true)
		local lowest = math.huge
		local function high()
			lowest = math.min(lowest, root.Position.Y)
		end
		pass(0.2, press) -- the thumb stays on the button
		check(say("holding the button does not let go again"), humanoid.PlatformStand == true)
		pass(0.6, high)
		check(say("the server agrees"), me:GetAttribute("Vine") == 1 and hook:GetAttribute("Rider") == 1)
		-- Two swings with the stick held forward, then jump at the far end.
		local top = 0
		for _ = 1, 300 do
			pass(1 / 30, high)
			top = math.max(top, root.Position.Z)
			if here.now > 7 and root.AssemblyLinearVelocity.Z > 0 and root.Position.Z > 162 then
				break
			end
		end
		press()
		pass(3, high)
		check(say("over the gorge and on your feet"), humanoid.PlatformStand == false and root.Position.Z > Jungle.Middle + Jungle.Half and math.abs(root.Position.Y - 3) < 0.2)
		check(say("dry"), lowest > -8)
		check(say("nobody honest is put back"), #told == 0)
		check(say("the vine is free again"), hook:GetAttribute("Rider") == nil and me:GetAttribute("Vine") == nil)
		check(say("and nothing is left over"), next(now.jungle.riders) == nil and next(now.jungle.flyers) == nil)

		-- Somebody else has it: you fall, and stand up again.
		local other = here.join(2, "other", V.new(0, 3, 138))
		local legs, chest = other.Character:FindFirstChildOfClass("Humanoid"), other.Character:FindFirstChild("HumanoidRootPart")
		legs.HipHeight, chest.Size, chest.AssemblyLinearVelocity = 2, V.new(2, 2, 1), V.zero
		now.jungle.riders[other] = { vine = 1, since = now.jungle.time, from = V.new(0, 0, 138), last = V.new(0, 8, 138), lastX = 0, lastZ = 138, lost = -100, took = false }
		humanoid.MoveDirection = V.zero
		root.CFrame = CF.new(0, 3, 142.5)
		pass(0.1)
		press()
		check(say("their own screen cannot know yet"), humanoid.PlatformStand == true)
		pass(lag * 2 + 0.3)
		check(say("the server says no, and it lets go"), humanoid.PlatformStand == false and me:GetAttribute("Vine") == nil)
		pass(3)
		local legs, chest = other.Character:FindFirstChildOfClass("Humanoid"), other.Character:FindFirstChild("HumanoidRootPart")
		legs.HipHeight, chest.Size, chest.AssemblyLinearVelocity = 2, V.new(2, 2, 1), V.zero
		now.jungle.riders[other] = nil

		-- The map goes while somebody hangs on a vine.
		root.CFrame = CF.new(0, 3, 142.5)
		pass(0.3)
		press()
		pass(0.6)
		check(say("swinging again"), me:GetAttribute("Vine") == 1 and humanoid.PlatformStand == true)
		act.unload(now)
		folder.Parent = nil
		here.workspace.ChildRemoved:Fire(folder)
		check(say("the end of a contract puts everybody on their feet"), humanoid.PlatformStand == false and me:GetAttribute("Vine") == nil)
		press()
		check(say("and jumping is only jumping again"), humanoid.PlatformStand == false)
		check(table.concat(here.errors, "; "), #here.errors == 0)
	end
	return if #failed == 0 then `PASS jungle-client ({checks} checks)` else `{checks} checks, {#failed} failed. FAILED {table.concat(failed, "; ")}`
end
