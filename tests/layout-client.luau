--!strict
-- MOVE THE SCREEN on the pretend client: the real editor with a mouse, a controller and a thumb, its row in the settings, and Layer, which
-- puts the parts of a run where the editor has saved them.
return function(theatre: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and not table.find(failed, rule) then
			table.insert(failed, rule)
		end
	end
	local client, lobby = "src/run/client/", "src/lobby/client/"
	local function stage(w: number, h: number, with: string): any
		local here = theatre(true)
		local one: any = { here = here, phase = "Contract", sent = {}, pad = {}, on = {} }
		local me = here.join(1, "Me")
		here.make("Folder", "PlayerGui", me)
		here.players.LocalPlayer = me
		local input = here.services.UserInputService
		input.PreferredInput = here.Enum.PreferredInput[with]
		input.GetGamepadState = function()
			return one.pad
		end
		here.services.GuiService.TopbarInset = { Min = { X = 180, Y = 0 }, Max = { X = w - 60, Y = 58 }, Width = w - 240 }
		here.stand(client .. "State.luau", { get = function(name)
			return if name == "Phase" then one.phase else nil
		end, on = function(_, act)
			table.insert(one.on, act)
		end })
		here.stand("src/common/client/Keys.luau", { attach = function() end, cancel = function() end, follow = function() end, word = function(code)
			return code.Name
		end })
		one.me, one.input = me, input
		function one.screen(name: string): any
			local gui = here.make("ScreenGui", name, me:FindFirstChild("PlayerGui"))
			gui.AbsoluteSize, gui.AbsolutePosition = Vector2.new(w, h), Vector2.zero
			return gui
		end
		function one.fine(what: string)
			check(`{what}: no errors: {here.errors[1]}`, #here.errors == 0)
		end
		function one.to(new: string) -- another phase
			one.phase = new
			for _, act in one.on do
				act()
			end
		end
		return one
	end
	local function find(top: any, name: string): any
		for _, item in top:GetDescendants() do
			if item.Name == name then
				return item
			end
		end
		return nil
	end

	-- The editor -------------------------------------------------------------------------------------------------------------------------
	local function edit(w: number, h: number, with: string, before: { [string]: any }?): any
		local one = stage(w, h, with)
		local Settings = one.here.load("src/common/shared/Settings.luau")
		one.Layout = one.here.load("src/common/shared/Layout.luau")
		for id, value in before or {} do
			one.me:SetAttribute("Set" .. id, value)
		end
		one.gui, one.changes, one.closed = one.screen("ThumbsUI"), 0, 0
		one.read = function(id: string): any
			return Settings.of(one.me, id)
		end
		local View = one.here.load(lobby .. "ThumbView.luau")
		one.away = View.open(one.gui, { read = one.read, change = function(id, value)
			check(`only clean values are sent: {id}`, Settings.clean(id, value) == value)
			one.changes += 1
			one.me:SetAttribute("Set" .. id, value)
		end, close = function()
			one.closed += 1
		end })
		one.fine("open")
		one.field = one.gui:FindFirstChild("ThumbField")
		one.sheet = one.field:FindFirstChild("Sheet")
		function one.press(name: string)
			find(one.sheet, name).Activated:Fire()
			one.fine(name)
		end
		function one.key(name: string)
			one.gui:FindFirstChild("ThumbFieldKeys"):FindFirstChild(name).Pressed:Fire()
			one.fine(name)
		end
		function one.words(): string
			return find(one.sheet, "Chosen").Text
		end
		function one.choose(name: string)
			for _ = 1, 14 do
				if string.find(one.words(), name, 1, true) == 1 then
					return
				end
				one.press("Next")
			end
			check(`{name} can be chosen`, false)
		end
		function one.plan(): any
			return one.Layout.read(one.read(if one.input.PreferredInput.Name == "Touch" then "ScreenTouch" else "ScreenKeys"))
		end
		local kinds = one.here.Enum.UserInputType
		function one.drag(grip: any, x: number, y: number) -- by so many pixels, from somewhere on it
			local touch = one.input.PreferredInput.Name == "Touch"
			local hand = { UserInputType = if touch then kinds.Touch else kinds.MouseButton1, Position = Vector3.new(50, 50, 0) }
			grip.InputBegan:Fire(hand)
			for i = 1, 4 do
				local at = Vector3.new(50 + x * i / 4, 50 + y * i / 4, 0)
				if touch then
					hand.Position = at
				end
				one.input.InputChanged:Fire(if touch then hand else { UserInputType = kinds.MouseMovement, Position = at })
				check("the paper is out of the way meanwhile", one.sheet.Visible == (math.sqrt(x * x + y * y) < 7)) -- a click leaves it there
			end
			one.input.InputEnded:Fire(hand)
			check("and back", one.sheet.Visible == true)
			one.fine("drag")
		end
		function one.hit(name: string): any
			return one.field:FindFirstChild(name):FindFirstChild("Hit")
		end
		function one.wheel(way: number)
			one.input.InputChanged:Fire({ UserInputType = kinds.MouseWheel, Position = Vector3.new(0, 0, way) })
			one.fine("wheel")
		end
		return one
	end

	-- A mouse
	local pc = edit(1280, 662, "KeyboardAndMouse")
	check("the real ones step aside", pc.me:GetAttribute("MovingThumbs") == true)
	for _, name in { "Clock", "Tips", "Messages", "Crew", "Pockets", "Settings", "TorchKey" } do
		check(`there is a copy: {name}`, pc.field:FindFirstChild(name))
	end
	check("no thumb buttons", not pc.field:FindFirstChild("Sprint") and not pc.field:FindFirstChild("Jump").Visible)
	check("no signs of a controller", not find(pc.sheet, "Pad").Visible)
	check("looking changes nothing", pc.changes == 0)
	pc.drag(pc.hit("Pockets"), -390, 0)
	check("the pockets lie at the left edge", pc.plan().Pockets and pc.plan().Pockets.x == 0 and pc.plan().Pockets.y == 1000)
	check("only for this kind of device", pc.read("ScreenTouch") == "")
	local was = pc.read("ScreenKeys")
	pc.drag(pc.hit("Pockets"), 0, -500)
	check("not on the crew", pc.read("ScreenKeys") == was and string.find(find(pc.sheet, "Sheet") and "" or pc.sheet:FindFirstChildWhichIsA("TextLabel").Text, "would cover", 1, true))
	pc.drag(pc.hit("Pockets"), 2, 1)
	check("a click moves nothing", pc.read("ScreenKeys") == was)
	pc.wheel(1)
	check("the wheel makes it larger", pc.plan().Pockets.size == 105)
	for _ = 1, 30 do
		pc.wheel(-1)
	end
	check("but never too small to read", pc.plan().Pockets.size == 60)
	pc.press("Larger")
	check("the button, too", pc.plan().Pockets.size == 70 and string.find(pc.words(), "70%%"))
	pc.press("Fade")
	check("see-through", pc.plan().Pockets.see == 20)
	for _ = 1, 3 do
		pc.press("Fade")
	end
	check("and round again", pc.plan().Pockets.see == 0)
	was = pc.read("ScreenKeys")
	pc.press("Hide")
	check("the pockets stay", pc.read("ScreenKeys") == was)
	for _, name in { "CREW", "TORCH KEY", "TIPS" } do
		pc.choose(name)
		pc.press("Hide")
		check(`hidden: {name}`, string.find(pc.words(), "HIDDEN", 1, true))
		pc.press("Hide")
		check(`and back: {name}`, not string.find(pc.words(), "HIDDEN", 1, true) and pc.read("ScreenKeys") == was)
	end
	pc.press("Larger")
	pc.press("Fade")
	check("tips have no size", pc.read("ScreenKeys") == was)
	pc.drag(pc.hit("Clock"), -440, 30)
	check("the clock goes, too", pc.plan().Clock and pc.plan().Clock.x ~= nil or string.find(pc.sheet:FindFirstChildWhichIsA("TextLabel").Text, "would cover", 1, true))
	pc.press("Small")
	check("small", pc.plan().Clock.size == 80 and pc.plan().Tips.off and pc.plan().Pockets.x == nil)
	pc.press("Large")
	check("large", pc.plan().Clock.size == 125 and pc.plan().Tips == nil)
	pc.press("Standard")
	check("standard", pc.read("ScreenKeys") == "")
	pc.press("Done")
	check("done", pc.closed == 1)
	pc.away()
	pc.fine("away")
	check("nothing is left", not pc.gui:FindFirstChild("ThumbField") and not pc.gui:FindFirstChild("ThumbFieldKeys") and not pc.me:GetAttribute("MovingThumbs"))
	local count = pc.changes
	pc.wheel(1)
	check("and nobody listens any more", pc.changes == count)

	-- As it was, and tips that the settings have switched off
	local again = edit(1280, 662, "KeyboardAndMouse", { ScreenKeys = "P0,1000,90,20", Hints = false })
	again.choose("TIPS")
	check("switched off in the settings is hidden here", string.find(again.words(), "HIDDEN", 1, true))
	again.press("Hide")
	check("and can be shown here", again.read("Hints") == true and not string.find(again.words(), "HIDDEN", 1, true))
	again.press("Large")
	again.press("Reset")
	check("as before", again.read("ScreenKeys") == "P0,1000,90,20" and again.read("Hints") == false)

	-- A controller
	local tv = edit(1920, 1022, "Gamepad")
	check("every button says which one it is", find(tv.sheet, "Pad").Visible and find(tv.sheet, "Done"):FindFirstChild("Pad").Text ~= "")
	tv.key("ButtonR1")
	tv.key("ButtonR1")
	tv.key("ButtonR1")
	check("the shoulder buttons choose", string.find(tv.words(), "CREW", 1, true) == 1)
	tv.key("ButtonL1")
	check("both ways", string.find(tv.words(), "MESSAGES", 1, true) == 1)
	tv.key("ButtonR1")
	tv.pad = { { KeyCode = tv.here.Enum.KeyCode.Thumbstick1, Position = Vector3.new(0, -1, 0) } }
	tv.here.run(0.5)
	check("nothing is saved on the way", tv.changes == 0 and not tv.sheet.Visible)
	tv.pad = {}
	tv.here.run(0.2)
	tv.fine("stick")
	check("the stick moves it, once let go it is saved", tv.changes == 1 and tv.plan().Crew and tv.plan().Crew.x == 0 and tv.plan().Crew.y > 200)
	tv.pad = { { KeyCode = tv.here.Enum.KeyCode.ButtonR2, Position = Vector3.new(0, 0, 1) } }
	tv.here.run(0.5)
	tv.pad = {}
	tv.here.run(0.2)
	check("the trigger makes it larger", tv.plan().Crew.size > 100 and tv.plan().Crew.size <= 125)
	tv.pad = { { KeyCode = tv.here.Enum.KeyCode.ButtonL2, Position = Vector3.new(0, 0, 1) } }
	tv.here.run(9)
	tv.pad = {}
	tv.here.run(0.2)
	check("the other one smaller", tv.plan().Crew.size == 60)
	tv.key("ButtonX")
	check("X fades", tv.plan().Crew.see == 20)
	tv.key("ButtonY")
	check("Y hides", tv.plan().Crew.off)
	tv.key("DPadDown")
	check("the cross has the ready ones", tv.plan().Clock.size == 80)
	tv.key("DPadUp")
	check("and the way back", tv.read("ScreenKeys") == "")
	tv.key("ButtonB")
	check("B is done", tv.closed == 1)
	tv.away()

	-- A thumb
	for _, size in { { 844, 332 }, { 667, 317 }, { 1180, 762 } } do
		local phone = edit(size[1], size[2], "Touch", { ScreenKeys = "C,,80,0" })
		for _, name in { "Sprint", "Sneak", "Drop", "Torch", "Point", "Use" } do
			check(`thumb button: {name}`, phone.field:FindFirstChild(name))
		end
		check("the jump button is marked", phone.field:FindFirstChild("Jump").Visible)
		local sprint = phone.field:FindFirstChild("Sprint"):FindFirstChild("Face")
		phone.drag(sprint, -size[1] * 0.28, -size[2] * 0.1)
		local put = phone.read("SpotSprint")
		check("a thumb button moves", put ~= "" or string.find(phone.sheet:FindFirstChildWhichIsA("TextLabel").Text, "would cover", 1, true))
		local before = phone.read("SpotSneak")
		phone.drag(phone.field:FindFirstChild("Sneak"):FindFirstChild("Face"), 76, 20)
		check("but not onto JUMP", phone.read("SpotSneak") == before)
		phone.drag(phone.hit("Crew"), 0, size[2] * 0.3)
		check("a part moves by thumb", phone.plan().Crew and phone.plan().Crew.y)
		check("the other layout stays", phone.read("ScreenKeys") == "C,,80,0")
		phone.press("Large")
		for _, name in { "Sprint", "Sneak", "Drop", "Torch", "Point", "Use" } do
			local spot = phone.read("Spot" .. name)
			check("large thumb buttons", spot == "" or tonumber(string.match(spot, "%d+$")) > 100)
		end
		phone.press("Standard")
		check("standard for the thumbs, too", phone.read("SpotSprint") == "" and phone.read("ScreenTouch") == "")
		phone.press("Reset")
		-- Somebody picks up a controller in the middle of it.
		phone.input.PreferredInput = phone.here.Enum.PreferredInput.Gamepad
		phone.input:GetPropertyChangedSignal("PreferredInput"):Fire()
		phone.fine("another device")
		check("other parts", not phone.field:FindFirstChild("Sprint") and phone.field:FindFirstChild("TorchKey"):FindFirstChild("Hit"))
		phone.choose("CLOCK")
		check("and the other layout", string.find(phone.words(), "80%%"))
		phone.away()
		phone.fine("thumb")
	end

	-- The row in the settings, on every device ---------------------------------------------------------------------------------------------
	for _, with in { "Touch", "Gamepad", "KeyboardAndMouse" } do
		for _, place in { "Lobby", "Run" } do
			local one = stage(1280, 662, with)
			local Settings = one.here.load("src/common/shared/Settings.luau")
			local opened = 0
			one.here.change(lobby .. "SettingsView.luau", function(source) -- nothing is found further down in here
				return (string.gsub(source, `:FindFirstChild%("Word", true%)`, `:GetDescendants()[1] or \{\}`))
			end)
			local view = one.here.load(lobby .. "SettingsView.luau").new(one.screen("SettingsUI"), { place = place, read = function(id)
				return Settings.of(one.me, id)
			end, change = function() end, send = function() end, close = function() end, arrange = function()
				opened += 1
			end })
			view.pick("Comfort")
			one.fine("settings")
			local row = find(view.panel, "ArrangeGo")
			check(`the row is there: {with} {place}`, row)
			check("first of all", find(view.panel, "Arrange").Position.Y.Offset == 0 and find(view.panel, "Calm").Position.Y.Offset > 0)
			check("the text itself is no row", not find(view.panel, "ScreenKeys") and not find(view.panel, "ScreenTouch"))
			row.Activated:Fire()
			check(`and opens it: {with} {place}`, opened == 1)
			view.pick("Keys")
			if with == "Touch" then
				find(view.panel, "ThumbsGo").Activated:Fire()
				check("the thumb buttons lead there, too", opened == 2)
			end
			one.fine("settings, keys")
		end
	end

	-- The run that obeys it --------------------------------------------------------------------------------------------------------------
	local run = stage(1280, 662, "KeyboardAndMouse")
	local Layer, Layout = run.here.load(client .. "Layer.luau"), run.here.load("src/common/shared/Layout.luau")
	local gui = run.screen("RunHud")
	local parts: { [string]: any } = {}
	for _, id in { "Clock", "Crew", "Pockets", "Settings", "TorchKey", "Messages" } do
		parts[id] = run.here.make("Frame", id, gui)
		parts[id].AbsoluteSize, parts[id].AbsolutePosition = Vector2.new(300, 70), Vector2.new(10, 10)
		Layer.add(gui, parts[id], id)
	end
	run.fine("layer")
	local function at(id: string, x: number, ox: number, y: number, oy: number): boolean
		return parts[id].Position == UDim2.new(x, ox, y, oy)
	end
	local function usual(): boolean
		return at("Clock", 0.5, 0, 0, 6) and at("Crew", 0, 10, 0, 10) and at("Pockets", 0.5, 0, 1, -4) and at("Settings", 1, -10, 0, 10) and at("TorchKey", 1, -16, 1, -16)
	end
	check("who changed nothing sees what everybody sees", usual())
	check("the clock has its edge", math.abs(Layer.under() - (70 * 1.08 + 4 + 6)) < 0.01 and Layer.across(parts.Messages) == UDim.new(0.5, 0) and Layer.spot("Messages") == nil)
	local scale = parts.Crew:FindFirstChildOfClass("UIScale").Scale
	run.me:SetAttribute("SetScreenTouch", "R500,1000,60,0h")
	check("the layout for touch is none of its business", usual() and not Layer.hidden("Crew"))
	local told = 0
	Layer.follow(function()
		told += 1
	end)
	run.me:SetAttribute("SetScreenKeys", "C0,300,80,0;M1000,500,100,0;R1000,1000,120,40;P,,125,0;T,,100,0h;H,,100,0h")
	run.fine("own layout")
	check("everybody hears of it", told > 0)
	check("hidden", Layer.hidden("TorchKey") and Layer.hidden("Tips") and not Layer.hidden("Crew") and not Layer.hidden("Clock"))
	check("larger", math.abs(parts.Crew:FindFirstChildOfClass("UIScale").Scale - scale * 1.2) < 0.001)
	local env = { w = 1280, h = 662, base = scale, touch = false, phone = false, compass = false, bar = { from = 180, to = 1220 } }
	local plan = Layout.read(run.me:GetAttribute("SetScreenKeys"))
	for id in parts do
		if id ~= "Messages" then
			local spot = Layout.spot(id, plan, env)
			check(`where the editor showed it: {id}`, math.abs(parts[id].Position.X.Scale * 1280 + parts[id].Position.X.Offset - spot.ax) <= 1 and math.abs(parts[id].Position.Y.Scale * 662 + parts[id].Position.Y.Offset - spot.ay) <= 1)
		end
	end
	check("messages have a place of their own", Layer.spot("Messages") ~= nil)
	check("see-through as a whole", parts.Crew.Parent.Name == "Inside" and math.abs(parts.Crew.Parent.Parent.GroupTransparency - 0.4) < 0.001 and parts.Clock.Parent == gui)
	local spot = parts.Crew.Parent.Parent
	check("no larger than it has to be", spot.Size.X.Offset < 340 and spot.Size.Y.Offset < 110 and spot.Position.X.Offset + parts.Crew.Parent.Position.X.Offset == 0)
	local across = Layer.across(parts.Messages)
	check("what hangs there follows, and stays on the screen", across.Scale == 0 and across.Offset >= 154)
	check("touched", Layer.touched("Crew") and not Layer.touched("Pockets"))
	run.to("Vote")
	check("between two contracts the forms have the screen", usual() and not Layer.hidden("TorchKey") and parts.Crew.Parent == gui and #gui:GetChildren() == 6 and Layer.spot("Messages") == nil)
	Layer.home("Pockets", UDim2.new(0.5, 0, 1, -170))
	check("above the desk of the vote", at("Pockets", 0.5, 0, 1, -170))
	Layer.home("Pockets", nil)
	run.to("Contract")
	check("and back again", not at("Pockets", 0.5, 0, 1, -170) and Layer.hidden("TorchKey"))
	run.me:SetAttribute("MovingThumbs", true)
	check("out of the way of the editor", parts.Clock.Position.X.Scale == -9 and (Layer.spot("Messages") :: UDim2).X.Scale == -9)
	run.me:SetAttribute("MovingThumbs", nil)
	run.me:SetAttribute("SetScreenKeys", "C0,1000,100,0")
	local top, least = Layer.under()
	check("under a low clock it hangs at the top instead", top == 6 and least == 6 and Layer.across(parts.Messages) == UDim.new(0.5, 0))
	run.me:SetAttribute("SetScreenKeys", "total nonsense")
	check("nonsense is no layout", usual())
	run.fine("run")
	return `{checks} checks, {#failed} failed{if #failed > 0 then "\n" .. table.concat(failed, "\n") else ""}`
end
