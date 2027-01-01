--!strict
-- The rover and the tractor on a screen: the real VehicleController with pretend models, a pretend line and the rules of the server.
return function(theatre: any): string
	local checks, failed = 0, {} :: { string }
	local worst, walls = 0, 0
	for _, id in { "Rover", "Tractor" } do
		for _, dressed in { true, false } do -- with the models of Blender, and with the plain blocks of the server
			local function check(what: string, fine: any)
				checks += 1
				local words = `{id}{if dressed then "" else ", plain"}: {what}`
				if not fine and not table.find(failed, words) then
					table.insert(failed, words)
				end
			end
			local here = theatre(true)
			local V, CF = here.Vector3, here.CFrame
			local function none() end
			local client = "src/run/client/"
			local sounds, view = {} :: { [string]: number }, { Pressed = {}, speed = -1 } :: any
			function view.Start() end
			function view.Show(mode)
				view.mode = mode
			end
			function view.Draw(speed, _, wheel, fuel)
				view.speed, view.wheel, view.fuel = speed, wheel, fuel
			end
			here.stand(client .. "DriveView.luau", view)
			here.stand(client .. "Fx.luau", { Step = none, Chips = none })
			here.stand("src/lobby/client/Obey.luau", { look = function()
				return { extras = true }
			end })
			local calm = false
			here.stand("src/lobby/client/Ui.luau", { calm = function()
				return calm
			end })
			here.stand("src/common/client/Keys.luau", { attach = none })
			here.stand("src/common/shared/Art.luau", { hear = none })
			here.stand("src/common/shared/Published.luau", { Sounds = {} })
			here.stand(client .. "Sfx.luau", { at = function(_, file)
				sounds[file] = (sounds[file] or 0) + 1
			end, share = function()
				return 1
			end, heard = function()
				return 1
			end })
			local Vehicles, Moon, Tractor = here.load("src/run/shared/Vehicles.luau"), here.load("src/run/shared/Moon.luau"), here.load("src/run/shared/Tractor.luau")
			local row = Vehicles.List[id]
			local render: ((number) -> ())?
			local order = 0
			here.services.RunService.BindToRenderStep = function(_, _, at, act)
				render, order = act, at
			end
			here.services.UserInputService.JumpRequest = here.signal()
			local me = here.join(1, "Me", V.new(0, 3, 90))
			here.make("Folder", "PlayerGui", me)
			here.players.LocalPlayer = me
			local state = here.make("Configuration", "RunState", here.replicated)
			local said = {} :: { { any } }
			local steer = here.make("UnreliableRemoteEvent", "Steer", state)
			here.make("Terrain", "Terrain", here.workspace)
			-- A slope, so that the ground counts
			local function ground(z: number): number
				return 5 + z * 0.05
			end
			local wallAt = 1e9
			local fixed = "" -- any kind of thing that stops both
			for kind, one in here.load("src/run/shared/Furniture.luau").List do
				fixed = if one.class == "Fixed" then kind else fixed
			end
			function here.ray(from: any, way: any): any
				if way.X == 0 and way.Z == 0 then
					return { Position = V.new(from.X, ground(from.Z), from.Z) }
				elseif way.Z > 0 and from.Z < wallAt and from.Z + way.Z > wallAt then
					local folder = here.make("Folder", "Thing")
					return { Instance = here.make("Part", fixed, folder), Position = from }
				end
				return nil
			end
			here.workspace.CurrentCamera = { CFrame = CF.new(0, 10, 90) * CF.Angles(0, 1, 0), CameraType = "Custom" }

			-- The server: the same rules, 20 times a second, and a line of 60 ms each way
			local origin = CF.new(0, 0, 0)
			local model = here.make("Model", id, here.workspace)
			local body = here.make("Part", "Body", model)
			body.CFrame = CF.new(0, ground(100) + row.up, 100)
			if id == "Tractor" then
				here.make("Part", "Bed", model)
			end
			for i = 1, if id == "Tractor" then #Tractor.Seats else #Moon.Seats do
				here.make("Seat", `Seat{i}`, model)
			end
			for _, wheel in if dressed then {} else row.wheels do
				local part = here.make("Part", "Wheel", model)
				part.Size, part.CFrame = V.new(1, wheel.y * 2, wheel.y * 2), body.CFrame * CF.new(wheel.x, wheel.y - row.up, wheel.z)
			end
			if dressed then
				local set = here.make("Folder", row.set, here.replicated)
				for _, name in { row.body, "FarmTrailer", row.wheels[1].name, row.wheels[3].name } do
					if not set:FindFirstChild(name) then
						here.make("Part", name, set):SetAttribute("Centre", V.new(0, 0.5, 0))
					end
				end
			end
			local rig: any = if id == "Tractor" then Tractor.new(0, 100, 0, function()
				return false
			end) else Moon.rover(0, 100, 0)
			rig.fuel = 1e9
			local ack, ackAt, drove, due = 0, 0, 0, 0
			local want, gas = 0, 0
			local function solid(_: number, z: number): boolean
				return z > wallAt
			end
			local line = {} :: { { at: number, act: () -> () } }
			local function later(act: () -> ())
				table.insert(line, { at = here.now + 0.06, act = act })
			end
			local offs, honks = 0, 0
			rawset(steer, "FireServer", function(_, a, b, n)
				table.insert(said, { a, b, n })
				later(function()
					if a == "Off" then
						offs += 1
					elseif a == "Horn" then
						honks += 1
						model:SetAttribute("Horns", honks)
					elseif Vehicles.newer(n, ack) then
						want, gas, ack, ackAt = a, b, n, drove
					end
				end)
			end)
			local function tell()
				local done
				if id == "Tractor" then
					done = Tractor.step(rig, 0.05, want, gas, solid, function()
						return false
					end)
				else
					done = Moon.drive(rig, 0.05, want, gas, solid)
				end
				drove += 0.05
				local text = Vehicles.pack({ t = 1000 + here.now, x = rig.x, z = rig.z, yaw = rig.yaw, speed = rig.speed, wheel = rig.wheel, ack = ack, held = drove - ackAt, stop = if id == "Rover" then rig.stop elseif done == "Bump" then 1 else 0, bend = rig.tyaw or 0, high = ground(rig.z) })
				later(function()
					model:SetAttribute("Motion", text)
				end)
			end
			model:SetAttribute("Kind", id)
			model:SetAttribute("Origin", origin)
			tell()
			line[1].act()
			table.clear(line)
			here.tag(model, "Vehicle")
			here.load(client .. "Controllers/VehicleController.luau").Start()
			check("right before the camera", order == 195)
			local function pass(seconds: number, each: (() -> ())?)
				for _ = 1, math.round(seconds * 60) do
					here.run(1 / 60)
					due += 1 / 60
					if due >= 0.05 then
						due -= 0.05
						tell()
					end
					for i = #line, 1, -1 do
						if here.now >= line[i].at then
							table.remove(line, i).act()
						end
					end
					(render :: any)(1 / 60)
					if each then
						each()
					end
				end
			end
			local function at(): any
				return body.CFrame.Position
			end
			pass(0.5)
			local art = here.workspace:FindFirstChild("VehicleArt")
			check("it has a body to look at", art ~= nil and (not dressed or art:FindFirstChild(row.body) ~= nil) and math.abs(at().Z - 100) < 0.3) -- the slope tips its middle back a little
			check("it lies on the slope", math.abs(at().Y - row.up - ground(100)) < 0.2)
			check("nobody is asked for anything", #said == 0 and not view.mode)

			-- Driving: the same frame, no shaking, and the view comes along
			me:SetAttribute("Ride", row.drive)
			pass(0.5)
			check("the dashboard is there", view.mode == "Drive" and #said > 3)
			local look = here.workspace.CurrentCamera.CFrame.LookVector
			check("the driver looks ahead", look.Z > 0.9)
			local z = at().Z
			view.Pressed.Gas = true
			pass(2 / 60)
			check("it obeys at once", at().Z > z)
			pass(2)
			local last, step, rough = at(), 0, 0
			pass(2, function()
				local now = at()
				local far = (now - last).Magnitude
				rough = if step > 0 then math.max(rough, math.abs(far - step)) else 0
				last, step = now, far
			end)
			last = at()
			worst = math.max(worst, rough)
			check(`no frame jumps, {string.format("%.3f", rough)} studs`, rough < 0.1)
			check("it gets to its speed", math.abs(view.speed - row.top) < 1)
			check("the seat comes along", (model:FindFirstChild("Seat1").Position - at()).Magnitude < 8)
			view.Pressed.Right = true
			local before, from = here.workspace.CurrentCamera.CFrame.LookVector, body.CFrame.LookVector
			pass(1)
			local after, to = here.workspace.CurrentCamera.CFrame.LookVector, body.CFrame.LookVector
			check("right is right", at().X < last.X - 0.5) -- the map runs the other way round
			check("the view turns as the body does", math.abs(math.acos(math.clamp(before.X * after.X + before.Z * after.Z, -1, 1)) - math.acos(math.clamp((from * V.new(1, 0, 1)).Unit:Dot((to * V.new(1, 0, 1)).Unit), -1, 1))) < 0.04)
			check("the server agrees", ((at() - V.new(-rig.x, at().Y, rig.z)) :: any).Magnitude < row.top * 0.2)
			view.Pressed.Right, view.Pressed.Gas = nil, nil
			local wheel: any
			for _, part in (if dressed then art else model):GetChildren() do
				wheel = wheel or (if part.Name == (if dressed then row.wheels[1].name else "Wheel") then part else nil)
			end
			local was = wheel.CFrame:ToObjectSpace(body.CFrame).Rotation
			pass(0.1)
			check("the wheels turn", wheel.CFrame:ToObjectSpace(body.CFrame).Rotation ~= was)
			pass(5)
			z = at()
			check("it rolls out", view.speed == 0)
			pass(0.5)
			check("and then stands quite still", (at() - z).Magnitude < 0.01 and ((z - V.new(-rig.x, z.Y, rig.z)) :: any).Magnitude < 0.3)
			for i = 2, #said do
				check("numbers only grow", type(said[i][3]) ~= "number" or type(said[i - 1][3]) ~= "number" or said[i][3] > said[i - 1][3])
			end

			-- Into a wall
			local face = body.CFrame.LookVector.Z * (if id == "Rover" then 1 else -1)
			if face > 0.3 then
				wallAt = at().Z + 30
				view.Pressed.Gas = true
				local deep, back, top = 0, 0, at().Z
				pass(9, function()
					top = math.max(top, at().Z)
					back = math.max(back, top - at().Z)
					deep = math.max(deep, at().Z + row.long * face - wallAt)
				end)
				check(`it stops in front of a wall, {string.format("%.2f", deep)} deep`, deep < 1.5 and deep > -4 and (view.speed == 0 or id == "Rover")) -- the rover scrapes along it unless it hit it head-on
				check(`and does not bounce, {string.format("%.2f", back)}`, back < (if id == "Rover" then 4 else 1)) -- the tail swings round while the rover turns off
				check(`it is heard, {sounds.CarBump} times`, id == "Tractor" or (sounds.CarBump or 0) >= 1 and sounds.CarBump <= 4)
				local there = at()
				view.Pressed.Gas, view.Pressed.Brake = nil, true
				pass(if id == "Rover" then 4 else 1)
				check("and gets away again", if id == "Rover" then (at() - there).Magnitude > 5 else at().Z < top - 2)
				view.Pressed.Brake, wallAt = nil, 1e9
				pass(4)
				walls += 1
			end

			-- Horn and off
			local context = me:FindFirstChild("PlayerGui"):FindFirstChild("DriveKeys"):FindFirstChild("Driving") -- in a screen of its own, or it is gone after a knock-down
			check("its keys count", context.Enabled == true)
			view.Horn()
			view.Horn()
			pass(1)
			check("one honk, heard once", honks == 1 and sounds.TaxiHorn == 1)
			honks += 1
			model:SetAttribute("Horns", honks + 5)
			pass(1)
			here.services.UserInputService.JumpRequest:Fire()
			pass(0.2)
			check("off is asked for", offs == 1)
			me:SetAttribute("Ride", row.ride)
			z = at()
			pass(1 / 60)
			check("changing to another seat does not jump", (at() - z).Magnitude < 0.3)
			check("passengers only read how to get off", view.mode == "Ride" and context.Enabled == false)
			local count = #said
			view.Pressed.Gas = true
			pass(0.5)
			check("passengers send nothing", #said == count)
			me:SetAttribute("Ride", nil)
			pass(0.1)
			check("on foot there is no dashboard", view.mode == nil)
			here.services.UserInputService.JumpRequest:Fire()
			pass(0.1)
			check("a jump on foot is only a jump", offs == 1)

			-- Somebody else drives
			want, gas, step, rough = 0.3, 1, 0, 0
			pass(2)
			last = at()
			pass(2, function()
				local now = at()
				local far = (now - last).Magnitude
				rough = if step > 0 then math.max(rough, math.abs(far - step)) else 0
				last, step = now, far
			end)
			worst = math.max(worst, rough)
			check(`others see it glide, {string.format("%.3f", rough)} studs`, rough < 0.12 and step > 0.1)
			calm = true
			pass(0.5)
			-- The end of the contract
			model:Destroy()
			pass(0.1)
			check("nothing is left", here.workspace:FindFirstChild("VehicleArt") == nil)
			check("no errors " .. table.concat(here.errors, " / "), #here.errors == 0)
		end
	end
	do -- The dashboard itself: what it writes, and that a thumb that is gone lets go
		local function check(what: string, fine: any)
			checks += 1
			if not fine and not table.find(failed, what) then
				table.insert(failed, what)
			end
		end
		local here = theatre(true)
		local Enum_ = Enum :: any
		local me = here.join(1, "Me")
		here.make("Folder", "PlayerGui", me)
		here.players.LocalPlayer = me
		local hands = here.services.UserInputService
		hands.PreferredInput = Enum_.PreferredInput.Touch
		hands.GetStringForKeyCode = function()
			return ""
		end
		here.stand("src/common/client/Keys.luau", { follow = function() end, name = function()
			return "F"
		end, sign = function()
			return "Y"
		end })
		local view = here.load("src/run/client/DriveView.luau")
		view.Start()
		local gui = me.PlayerGui.DriveHud
		local function words(under: any): string
			local all = ""
			for _, item in under:GetDescendants() do
				all ..= if item.Text and item.Text ~= "" then item.Text .. "|" else ""
			end
			return all
		end
		check("hidden on foot", gui.Dashboard.Visible == false and gui.PassengerNote.Visible == false and not gui.Gas.Visible)
		view.Show("Drive", "TRACTOR", true)
		view.Draw(17.4, 20, -1, 0.5)
		check("speed, gear and fuel", string.find(words(gui.Dashboard), "1|7|D|GEAR", 1, true) and string.find(words(gui.Dashboard), "FUEL", 1, true))
		check("pedals and steering on a phone", gui.Dashboard.Visible and gui.Gas.Visible and gui.Brake.Visible and gui.Left.Visible and gui.Right.Visible)
		local thumb = { UserInputType = Enum_.UserInputType.Touch }
		gui.Gas.Face.InputBegan:Fire(thumb)
		check("a thumb on the pedal", view.Pressed.Gas == true)
		hands.InputEnded:Fire({ UserInputType = Enum_.UserInputType.Touch })
		check("another thumb changes nothing", view.Pressed.Gas == true)
		hands.InputEnded:Fire(thumb)
		check("and off it", view.Pressed.Gas == nil)
		gui.Brake.Face.InputBegan:Fire(thumb)
		view.Show("Ride", "TRACTOR", true)
		gui.Brake:GetPropertyChangedSignal("Visible"):Fire() -- the pretend one does not tell by itself
		check("who no longer drives no longer brakes", view.Pressed.Brake == nil and not gui.Brake.Visible and not gui.Dashboard.Visible)
		check("passengers read how to get off", gui.PassengerNote.Visible and string.find(words(gui.PassengerNote), "GET OFF", 1, true))
		hands.PreferredInput = Enum_.PreferredInput.KeyboardAndMouse
		view.Show("Drive", "MOON ROVER", false)
		view.Draw(-9, 34, 0, nil)
		check("keys for a keyboard", string.find(words(gui.Dashboard), "EXIT\nSPACE", 1, true) and string.find(words(gui.Dashboard), "HORN\n", 1, true) and not gui.Gas.Visible)
		check("reverse", string.find(words(gui.Dashboard), "0|9|R|", 1, true))
		local pressed = 0
		view.Exit = function()
			pressed += 1
		end
		gui.Dashboard:GetDescendants()
		for _, item in gui.Dashboard:GetDescendants() do
			if item.ClassName == "TextButton" and string.find(item.Text, "EXIT", 1, true) then
				item.Activated:Fire()
			end
		end
		check("exit can be tapped", pressed == 1)
		view.Show(nil)
		check("gone again", not gui.Dashboard.Visible and not gui.PassengerNote.Visible)
		check("no errors " .. table.concat(here.errors, " / "), #here.errors == 0)
	end
	if walls < 2 then
		table.insert(failed, `only {walls} walls were hit`)
	end
	return if #failed == 0 then `PASS vehicles-client ({checks} checks), the worst frame was {string.format("%.3f", worst)} studs off its neighbour` else `{checks} checks, {#failed} failed. FAILED {table.concat(failed, "; ")}`
end
