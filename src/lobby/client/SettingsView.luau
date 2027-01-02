--!strict
-- The settings, a complaints form to head office on a clipboard. After assets/previews/ui/Concept_Settings_A.png. The lobby and a run share it.
-- new only draws and reports. attach connects it to the player: a change counts at once here, the server checks and saves it.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Settings = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Settings"))
local Keys = require(ReplicatedStorage.Common:WaitForChild("Client"):WaitForChild("Keys"))
local TutorialText = require(ReplicatedStorage.Common:WaitForChild("TutorialText"))
local Kit = require(script.Parent:WaitForChild("Kit"))
local ThumbView = require(script.Parent:WaitForChild("ThumbView"))
local Ui = require(script.Parent:WaitForChild("Ui"))

local SettingsView = {}
local make, CUT = Ui.make, Kit.CUT
local CENTER = Enum.TextXAlignment.Center
local ROW, LEFT = 58, 250 -- height of a row, where its control begins

export type Data = {
	place: "Lobby" | "Run",
	read: (id: string) -> any,
	change: (id: string, value: any) -> (), -- at once, at every step of a slider
	send: (id: string, value: any) -> (), -- at most four times a second for each setting
	close: () -> (),
	arrange: (() -> ())?, -- opens what moves the parts of the screen, see ThumbView
}
export type View = { show: (boolean) -> (), draw: () -> (), pick: (string) -> (), panel: Frame }
type Row = { base: Frame, draw: () -> () }

local TABS = { Sound = CUT.Sun, Picture = CUT.Leaf, Comfort = CUT.Lilac, Controls = CUT.Sky, Keys = CUT.Coral, Players = CUT.Orange } :: { [string]: Color3 }
local LINES = {
	Sound = "The band has been told. It did not listen either.",
	Picture = "We can change the picture, not the view.",
	Comfort = "Your comfort is our second highest cost.",
	Controls = "Please keep your hands on the job at all times.",
	Keys = "Choose a key, then press the new one.",
	Players = "Colleagues can be turned down, not off.",
} :: { [string]: string }
-- The section Keys looks different on every device, and only its keys are called keys.
local function device(): (string, string, string)
	local with = UserInputService.PreferredInput
	if with == Enum.PreferredInput.Gamepad then
		return "Pad", "BUTTONS", "Choose a button, then press the new one."
	elseif with == Enum.PreferredInput.Touch then
		return "Spot", "BUTTONS", "Your thumbs, your rules."
	end
	return "Key", "KEYS", LINES.Keys
end
local WHERE = { Run = "During a run.", Lobby = "In the lobby." } :: { [string]: string }

function SettingsView.new(gui: ScreenGui, data: Data): View
	local desk = Kit.desk(gui, "Settings")
	local panel = desk.panel
	local pick: (string) -> ()

	-- From the back to the front: monster and tabs, the board, the form, the clip and the pencil.
	Kit.art(panel, "Listener", 566, -12, 150, 102)
	local list = {}
	for _, section in Settings.Sections do
		table.insert(list, { id = section, name = section:upper(), color = TABS[section] or CUT.Grey })
	end
	local tabs = Kit.tabs(panel, 686, 100, list, function(id)
		pick(id)
	end)
	Kit.piece(panel, "Scrap", 12, 66, 688, 380, CUT.Brown, 0, 0, 7)
	Kit.piece(panel, "Paper", 32, 86, 648, 348, Kit.WHITE, 0, 0, 5)
	Kit.art(panel, "Clip", 432, 22, 130, 82)
	Kit.scraps(panel, "SETTINGS", 128, 12, 50)

	local roll = make("ScrollingFrame", { Name = "Rows", Position = UDim2.fromOffset(52, 104), Size = UDim2.fromOffset(622, ROW * 4 + 4), BackgroundTransparency = 1, ScrollBarThickness = 9, ScrollBarImageColor3 = CUT.Ink, ScrollBarImageTransparency = 0.35, CanvasSize = UDim2.new(), Selectable = false, ScrollingDirection = Enum.ScrollingDirection.Y }, panel)
	local hint = Kit.text(panel, "", 116, 340, 552, 34, 15, Kit.SLATE, nil, Kit.PLAIN)
	hint.TextWrapped, hint.TextTruncate = true, Enum.TextTruncate.None

	local pending: { [string]: any } = {}
	local waiting = false
	local function change(id: string, value: any)
		data.change(id, value)
		pending[id] = value
		if not waiting then
			waiting = true
			task.delay(0.25, function()
				waiting = false
				local now = pending
				pending = {}
				for name, last in now do
					data.send(name, last)
				end
			end)
		end
	end

	local rows: { Row } = {}
	local function draw()
		for _, row in rows do
			row.draw()
		end
	end
	local function explain(setting: Settings.Setting)
		local place = if setting.place ~= "Both" and setting.place ~= data.place then ` {WHERE[setting.place]}` else ""
		if setting.id == "Graphics" and data.read("Graphics") == "Auto" then
			local _, name = Settings.look("Auto", UserInputService.TouchEnabled, UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value)
			place = ` Right now: {name}.`
		end
		hint.Text = setting.text .. place
	end
	local function watch(key: GuiButton, setting: Settings.Setting)
		for _, signal in { key.MouseEnter, key.SelectionGained } :: { any } do
			signal:Connect(function()
				explain(setting)
			end)
		end
	end

	local function slider(base: Frame, setting: Settings.Setting): () -> ()
		local min, max, step = setting.min :: number, setting.max :: number, setting.step :: number
		local ruler = Kit.piece(base, "Scrap", LEFT, 14, 270, 30, CUT.Sun, 0, 0, 3)
		for i = 0, 20 do
			local tall = if i % 5 == 0 then 13 else 7
			Kit.box(ruler.base, 14 + i * 12, 30 - tall, 2, tall, CUT.Ink)
		end
		local track = make("Frame", { Position = UDim2.fromOffset(LEFT + 15, 0), Size = UDim2.fromOffset(240, ROW), BackgroundTransparency = 1 }, base)
		local clip = Kit.art(track, "Paperclip", 0, 0, 18, 52)
		clip.AnchorPoint, clip.Rotation = Vector2.new(0.5, 0.5), 9
		local value = Kit.text(base, "", LEFT + 278, 0, 76, ROW, 21, CUT.Ink, CENTER, Kit.COMIC)
		local key = make("TextButton", { Name = setting.id, Position = UDim2.fromOffset(LEFT - 6, 3), Size = UDim2.fromOffset(282, ROW - 6), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, SelectionImageObject = Kit.halo() }, base)
		key:SetAttribute("Sfx", "") -- the clip ticks along the ruler instead
		key.NextSelectionLeft, key.NextSelectionRight = key, key -- left and right move the clip
		local function put(new: number)
			local clean = Settings.clean(setting.id, new)
			if clean ~= nil and clean ~= data.read(setting.id) then
				change(setting.id, clean)
				script.Parent:SetAttribute("Slid", clean) -- heard by ClickController
				explain(setting)
				draw()
			end
		end
		local function follow(input: InputObject)
			put(min + math.clamp((input.Position.X - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1) * (max - min))
		end
		key.InputBegan:Connect(function(input)
			local touch = input.UserInputType == Enum.UserInputType.Touch
			if not touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
				return
			end
			roll.ScrollingEnabled = false -- a thumb that moves the clip must not move the form
			follow(input)
			local moved: RBXScriptConnection?, ended: RBXScriptConnection?
			moved = UserInputService.InputChanged:Connect(function(now)
				if now == input or (not touch and now.UserInputType == Enum.UserInputType.MouseMovement) then
					follow(now)
				end
			end)
			ended = UserInputService.InputEnded:Connect(function(now)
				if (now == input or (not touch and now.UserInputType == Enum.UserInputType.MouseButton1)) and moved and ended then
					moved:Disconnect()
					ended:Disconnect()
					roll.ScrollingEnabled = true
				end
			end)
		end)
		key.SelectionGained:Connect(function() -- a controller: hold the pad or the stick to one side
			task.spawn(function()
				while GuiService.SelectedObject == key and panel.Visible do
					local by = 0
					for _, state in UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1) do
						if state.KeyCode == Enum.KeyCode.Thumbstick1 and math.abs(state.Position.X) > 0.6 then
							by = math.sign(state.Position.X)
						end
					end
					if UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.DPadRight) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then
						by = 1
					elseif UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.DPadLeft) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then
						by = -1
					end
					if by ~= 0 then
						put(data.read(setting.id) + by * step)
					end
					task.wait(0.11)
				end
			end)
		end)
		watch(key, setting)
		return function()
			local now = data.read(setting.id)
			clip.Position = UDim2.fromScale((now - min) / (max - min), 0.5)
			value.Text = if setting.kind == "Percent" then `{now}%` else tostring(now)
		end
	end

	-- Two or more chips of paper. A pen has circled the chosen one.
	local function chips(base: Frame, setting: Settings.Setting, options: { { value: any, name: string, color: Color3 } }): () -> ()
		local wide = math.min(112, (356 - (#options - 1) * 10) / #options)
		local all = {}
		for i, option in options do
			local press = Kit.press(base, option.name:upper(), LEFT + (i - 1) * (wide + 10), 7, wide, ROW - 16, CUT.White, CUT.Ink, if wide < 90 then 16 else 18, function()
				if data.read(setting.id) ~= option.value then
					change(setting.id, option.value)
					explain(setting)
					draw()
				end
			end)
			press.key.Name = `{setting.id}{i}`
			press.key:SetAttribute("Sfx", if setting.kind == "Switch" then (if option.value then "SwitchOn" else "SwitchOff") else "PencilTick")
			watch(press.key, setting)
			all[i] = { press = press, ring = Kit.circle(press.key), option = option }
		end
		return function()
			local now = data.read(setting.id)
			for _, chip in all do
				local on = chip.option.value == now
				chip.ring.Visible = on
				chip.press.set(true, nil, if on then chip.option.color else CUT.White)
			end
		end
	end

	-- A keycap, or a button of a controller. Press it, then the new one. Whoever had that before gets the old one, so none ever does two things.
	local function keycap(base: Frame, setting: Settings.Setting): () -> ()
		local waiting_, pad = false, setting.kind == "Pad"
		local function face(name: string): string
			return Keys.word((Enum.KeyCode :: any)[name])
		end
		local cap: Kit.Press
		local function put(new: string)
			local old, other = data.read(setting.id), Settings.holder(data.read, new)
			if new == old then
				return
			end
			if other then
				change(other, old)
				hint.Text = `{(Settings.get(other) :: any).name} is now {face(old)}. They have swapped.`
			else
				hint.Text = "Noted. We have told your fingers."
			end
			change(setting.id, new)
		end
		cap = Kit.press(base, "", LEFT, 7, 172, ROW - 16, CUT.White, CUT.Ink, 20, function()
			waiting_ = true
			draw()
			hint.Text = if pad then `Press the new button for {setting.name}. Wait, and it stays as it is.` else `Press the new key for {setting.name}. Escape leaves it as it is.`
			Keys.ask(setting.kind, function(name, why)
				waiting_ = false
				if name then
					put(name)
				elseif why == "Taken" then
					hint.Text = if pad then "That button is taken by Roblox. Please use another one." else "Roblox needs that key itself. Please take another one."
				else
					explain(setting)
				end
				if base.Parent then
					draw()
					if pad then
						GuiService.SelectedObject = cap.key
					end
				end
			end)
		end)
		cap.key.Name = setting.id
		cap.key:SetAttribute("Sfx", "PencilTick")
		watch(cap.key, setting)
		local back = Kit.press(base, `BACK TO {face(setting.default)}`, LEFT + 184, 7, 168, ROW - 16, CUT.Grey, CUT.Ink, 16, function()
			put(setting.default)
			draw()
		end)
		back.key.Name = `{setting.id}Back`
		return function()
			local now = data.read(setting.id)
			cap.set(true, if waiting_ then (if pad then "PRESS IT" else "PRESS A KEY") else face(now), if waiting_ then CUT.Sun else CUT.White)
			back.base.Visible = now ~= setting.default
		end
	end

	local function rename()
		local _, called = device()
		local label = (tabs.keys.Keys :: any):FindFirstChild("Word", true) :: TextLabel
		label.Text = called
	end
	local function fill(id: string)
		Keys.cancel()
		local kind, _, line = device()
		rename()
		tabs.set(id)
		for _, row in rows do
			row.base:Destroy()
		end
		table.clear(rows)
		-- A row with one button that leads somewhere else.
		local function leads(name: string, words: string, go: string, label: string, act: () -> ())
			local base = make("Frame", { Name = name, Position = UDim2.fromOffset(4, #rows * ROW), Size = UDim2.fromOffset(608, ROW), BackgroundTransparency = 1 }, roll)
			Kit.text(base, words, 2, 2, LEFT - 16, ROW - 4, 20, CUT.Ink, nil, Kit.COMIC)
			Kit.box(base, 0, ROW - 2, 604, 2, Color3.fromHex("9DB8C0")).BackgroundTransparency = 0.35
			local press = Kit.press(base, go, LEFT, 7, 172, ROW - 16, CUT.Sun, CUT.Ink, 20, act)
			press.key.Name = name .. "Go"
			for _, signal in { press.key.MouseEnter, press.key.SelectionGained } :: { any } do
				signal:Connect(function()
					hint.Text = label
				end)
			end
			table.insert(rows, { base = base, draw = function() end })
			return base
		end
		local function arrange()
			if data.arrange then
				data.arrange()
			end
		end
		if id == "Comfort" then -- beside the size of the words, where everybody looks for it, on every device
			leads("Arrange", "MOVE THE SCREEN", "MOVE THINGS", "Clock, crew, pockets: each where you want it, and as large as you want it.", arrange)
		end
		if id == "Comfort" and data.place == "Lobby" and Players.LocalPlayer:GetAttribute("TutorialOpen") then -- see TutorialController
			local words = TutorialText.Setting
			local base = make("Frame", { Name = "Tour", Position = UDim2.fromOffset(4, #rows * ROW), Size = UDim2.fromOffset(608, ROW), BackgroundTransparency = 1 }, roll)
			Kit.text(base, words.name:upper(), 2, 2, LEFT - 16, ROW - 4, Kit.size(words.name, LEFT - 16, 20), CUT.Ink, nil, Kit.COMIC)
			Kit.box(base, 0, ROW - 2, 604, 2, Color3.fromHex("9DB8C0")).BackgroundTransparency = 0.35
			local press = Kit.press(base, words.go, LEFT, 7, 172, ROW - 16, CUT.Sun, CUT.Ink, 18, function()
				data.close()
				Players.LocalPlayer:SetAttribute("TutorialAsk", os.clock())
			end)
			for _, signal in { press.key.MouseEnter, press.key.SelectionGained } :: { any } do
				signal:Connect(function()
					hint.Text = words.text
				end)
			end
			table.insert(rows, { base = base, draw = function() end })
		end
		for _, setting in Settings.List do
			if setting.section ~= id or setting.kind == "Spot" or setting.kind == "Layout" or (id == "Keys" and setting.kind ~= kind) then
				continue
			end
			local base = make("Frame", { Name = setting.id, Position = UDim2.fromOffset(4, #rows * ROW), Size = UDim2.fromOffset(608, ROW), BackgroundTransparency = 1 }, roll)
			local name = Kit.text(base, setting.name:upper(), 2, 2, LEFT - 16, ROW - 4, 20, CUT.Ink, nil, Kit.COMIC)
			name.TextWrapped, name.TextTruncate = true, Enum.TextTruncate.None
			Kit.box(base, 0, ROW - 2, 604, 2, Color3.fromHex("9DB8C0")).BackgroundTransparency = 0.35
			local paint
			if setting.kind == "Switch" then
				paint = chips(base, setting, { { value = false, name = "No", color = CUT.Grey }, { value = true, name = "Yes", color = CUT.Leaf } })
			elseif setting.kind == "Choice" then
				local options = {}
				for _, option in setting.options :: { any } do
					table.insert(options, { value = option.id, name = option.name, color = CUT.Sun })
				end
				paint = chips(base, setting, options)
			elseif setting.kind == "Key" or setting.kind == "Pad" then
				paint = keycap(base, setting)
			else
				paint = slider(base, setting)
			end
			table.insert(rows, { base = base, draw = paint })
		end
		if id == "Keys" and kind == "Spot" then
			local base = leads("Thumbs", "THUMB BUTTONS", "MOVE THEM", line, arrange)
			local note = Kit.text(base, "Sprint, sneak, drop, torch and point. Move them anywhere and choose their size. Jump and the walking stick belong to Roblox.", 2, ROW + 8, 600, 70, 17, Kit.SLATE, nil, Kit.PLAIN)
			note.TextWrapped, note.TextYAlignment, note.TextTruncate = true, Enum.TextYAlignment.Top, Enum.TextTruncate.None
		end
		roll.CanvasSize, roll.CanvasPosition = UDim2.fromOffset(0, #rows * ROW), Vector2.zero
		hint.Text = if id == "Keys" then line else LINES[id] or ""
		draw()
	end

	local asked = 0 -- when the first press came. Only a second one within four seconds resets anything.
	local reset: Kit.Press
	reset = Kit.press(panel, "RESET ALL", 116, 378, 150, 46, CUT.Grey, CUT.Ink, 20, function()
		if asked == 0 then
			local mine = os.clock()
			asked = mine
			reset.set(true, "REALLY?", CUT.Orange)
			task.delay(4, function()
				if asked == mine then
					asked = 0
					reset.set(true, "RESET ALL", CUT.Grey)
				end
			end)
			return
		end
		asked = 0
		reset.set(true, "RESET ALL", CUT.Grey)
		for _, setting in Settings.List do
			if data.read(setting.id) ~= setting.default then
				change(setting.id, setting.default)
			end
		end
		hint.Text = "Everything is as it was. We will act surprised."
		draw()
	end, nil, -1)
	reset.key.Name = "Reset"
	Kit.press(panel, "DONE", 452, 374, 212, 52, CUT.Coral, CUT.White, 32, data.close, nil, -1).key.Name = "Done"
	Kit.art(panel, "CrewPencil", -2, 340, 106, 102)

	Kit.keys(gui, panel, {
		[Enum.KeyCode.ButtonB] = data.close,
		[Enum.KeyCode.ButtonL1] = function()
			tabs.step(-1)
		end,
		[Enum.KeyCode.ButtonR1] = function()
			tabs.step(1)
		end,
	})
	local current = Settings.Sections[1]
	function pick(id: string)
		local selected = GuiService.SelectedObject
		local inside = selected ~= nil and selected:IsDescendantOf(panel)
		current = id
		fill(id)
		if inside then -- what was selected may be gone
			GuiService.SelectedObject = tabs.keys[id]
		end
	end
	pick(current)
	local changed = UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		if current == "Keys" then
			pick(current)
		else
			rename()
			tabs.set(current)
		end
	end)
	gui.Destroying:Once(function()
		changed:Disconnect()
	end)
	if Players.LocalPlayer then
		Ui.focus(panel, function()
			return tabs.keys[current]
		end)
	end
	return {
		panel = panel, draw = draw, pick = pick,
		show = function(on)
			if on then
				draw()
			else
				Keys.cancel()
			end
			desk.show(on)
		end,
	}
end

export type Handle = { set: (boolean) -> (), toggle: () -> (), shown: () -> boolean }

-- Everything a place needs. changed is told when the form opens and closes.
function SettingsView.attach(place: "Lobby" | "Run", changed: ((boolean) -> ())?): Handle
	local me = Players.LocalPlayer
	local gui, screen = Kit.gui("SettingsUI", 12), Kit.gui("ThumbsUI", 13) -- the second one measures like the HUD, without the notch
	local function read(id: string): any
		return Settings.of(me, id)
	end
	local function change(id: string, value: any)
		me:SetAttribute("Set" .. id, value)
	end
	local function send(id: string, value: any)
		local office = ReplicatedStorage:FindFirstChild("Office")
		local remote = office and office:FindFirstChild("Settings")
		if remote and remote:IsA("RemoteEvent") then
			remote:FireServer(id, value)
		end
	end
	local view: View
	local away: (() -> ())? = nil -- while the parts of the screen are being moved
	local function set(on: boolean)
		if away then
			away()
			away = nil
			if not on then
				view.show(true) -- so that closing counts
			end
		end
		if view.panel.Visible ~= on then
			view.show(on)
			if changed then
				changed(on)
			end
		end
	end
	view = SettingsView.new(gui, {
		place = place,
		read = read, change = change, send = send,
		close = function()
			set(false)
		end,
		arrange = function()
			view.show(false)
			away = ThumbView.open(screen, {
				read = read, change = function(id, value)
					change(id, value)
					send(id, value)
				end,
				close = function()
					if away then
						away()
						away = nil
					end
					view.show(true)
				end,
			})
		end,
	})
	me.AttributeChanged:Connect(function(name)
		if view.panel.Visible and string.sub(name, 1, 3) == "Set" then
			view.draw()
		end
	end)
	Ui.freeMouse("SettingsPointer", function()
		return view.panel.Visible or away ~= nil
	end)
	return {
		set = set,
		toggle = function()
			set(not view.panel.Visible)
		end,
		shown = function()
			return view.panel.Visible
		end,
	}
end

-- To look at it without a server: SettingsView.example(gui, "Comfort"). gui can be an empty ScreenGui in StarterGui, in Edit.
function SettingsView.example(gui: ScreenGui, section: string?): View
	local values = Settings.all({ Music = 80, Captions = true, Shake = 40, Mouse = 130 })
	local view: View
	view = SettingsView.new(gui, {
		place = "Lobby",
		read = function(id)
			return values[id]
		end,
		change = function(id, value)
			values[id] = value
		end,
		send = function() end,
		close = function()
			view.show(false)
		end,
	})
	view.pick(section or "Sound")
	view.show(true)
	return view
end

return SettingsView
