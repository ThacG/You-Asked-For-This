--!strict
-- What a driver sees: a steel dashboard over the pockets with flip digits for the speed, a gauge, the steering, the gear and the fuel, and the
-- keys for horn and exit. Phones get pedals where SPRINT and SNEAK are otherwise, which nobody needs in a seat, and two steering buttons
-- where the walking stick is. Passengers only read how to get off. Only looks and buttons, VehicleController does the driving.
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = script.Parent
local Common = ReplicatedStorage:WaitForChild("Common")
local Hardware = require(Client:WaitForChild("Hardware"))
local Keys = require(Common:WaitForChild("Client"):WaitForChild("Keys"))
local Kit = require(Client:WaitForChild("Kit"))
local Thumbs = require(Client:WaitForChild("Thumbs"))
local TutorialText = require(Common:WaitForChild("TutorialText"))
local Ui = require(Client:WaitForChild("Ui"))

local DriveView = {}
DriveView.Pressed = {} :: { [string]: boolean } -- "Left", "Right", "Gas" and "Brake", for as long as a thumb is on them
DriveView.Horn = nil :: (() -> ())?
DriveView.Exit = nil :: (() -> ())?

local WIDE, HIGH = 452, 72
local OVER = 108 -- design pixels from the lower edge, which is where the pockets are
local BARS, GAP = 12, 13
local CENTER = Enum.TextXAlignment.Center
local DARK = Color3.fromHex("2A3138")

local gui: ScreenGui
local dash: Frame, note: Frame
local digits: { TextLabel } = {}
local bars: { Frame } = {}
local gear: TextLabel, name: TextLabel
local needle: Frame, tank: Frame, level: Frame, lights: Frame
local hornKey: TextButton, exitKey: TextButton, leaveKey: TextButton
local thumbs: { [string]: Hardware.Push } = {}
local mode: string? -- "Drive", "Ride" or nothing
local shown = { speed = -1, lit = -1, gear = "", fuel = -2 }

local function press(what: string)
	local act = if what == "Horn" then DriveView.Horn else DriveView.Exit
	if act then
		act()
	end
end

-- One scale for a group at the lower edge. What is inside keeps its distance to the edge at every size.
local function group(id: string, w: number, h: number): Frame
	local item = Ui.make("Frame", { Name = id, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.fromOffset(w, h + OVER), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, item)
	return item
end

local function card(parent: Instance, x: number, y: number, w: number, h: number, size: number): TextLabel -- a flip card
	local base = Kit.box(parent, x, y, w, h, Hardware.STEEL_DARK, 4)
	Ui.make("UIStroke", { Color = Hardware.INK, Thickness = 1.5 }, base)
	Ui.make("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.68, 0.68, 0.68)), Rotation = 90 }, base)
	local label = Kit.text(base, "", 0, 0, w, h, size, Kit.YELLOW, CENTER)
	Kit.box(base, 0, h / 2 - 1, w, 1, Hardware.INK).ZIndex = 3
	return label
end

local function build()
	dash = group("Dashboard", WIDE, HIGH)
	local plate = Hardware.steel(dash, 0, 0, WIDE, HIGH, 10)
	local window = Hardware.window(plate, 18, 8, 68, 54)
	for i = 1, 2 do
		digits[i] = card(window, 2 + (i - 1) * 30, 3, 28, 42, 38)
	end
	gear = card(plate, 94, 10, 30, 32, 24)
	Kit.text(plate, "GEAR", 89, 45, 40, 16, 13, Kit.IVORY, CENTER, Kit.BOLD)

	local well = Hardware.window(plate, 132, 8, BARS * GAP + 11, 22)
	for i = 1, BARS do
		bars[i] = Kit.box(well, 3 + (i - 1) * GAP, 3, GAP - 3, 10, DARK, 2)
	end
	-- The steering: a groove with a notch in the middle
	local groove = Kit.box(plate, 134, 37, BARS * GAP + 7, 8, Hardware.INK, 4)
	Kit.box(groove, (BARS * GAP + 7) / 2 - 1, -2, 2, 12, Kit.IVORY)
	needle = Ui.make("Frame", { Name = "Wheel", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(16, 14), BackgroundColor3 = Kit.BLUE, ZIndex = 3 }, groove)
	Ui.make("UICorner", { CornerRadius = UDim.new(0, 4) }, needle)
	Ui.make("UIStroke", { Color = Hardware.INK, Thickness = 1.5 }, needle)
	-- The last line: what this is, or how much is in the tank
	name = Kit.text(plate, "", 132, 49, BARS * GAP + 11, 17, 15, Kit.IVORY, CENTER, Kit.BOLD)
	tank = Ui.make("Frame", { Name = "Tank", Position = UDim2.fromOffset(132, 49), Size = UDim2.fromOffset(BARS * GAP + 11, 17), BackgroundTransparency = 1 }, plate)
	Kit.text(tank, "FUEL", 0, 0, 44, 17, 15, Kit.IVORY, nil, Kit.BOLD)
	lights = Kit.box(tank, 46, 4, BARS * GAP - 35, 9, Hardware.INK, 4)
	level = Kit.box(lights, 1, 1, 10, 7, Kit.MINT, 3)

	hornKey = Kit.button(plate, "HORN", 308, 7, 62, 58, Kit.YELLOW, Hardware.INK, 15, function()
		press("Horn")
	end)
	exitKey = Kit.button(plate, "EXIT", 376, 7, 62, 58, Kit.IVORY, Hardware.INK, 15, function()
		press("Exit")
	end)
	for _, key in { hornKey, exitKey } do
		key.Selectable = false
	end

	note = group("PassengerNote", 220, 46)
	local small = Hardware.steel(note, 0, 0, 220, 46, 10, true)
	leaveKey = Kit.button(small, "", 5, 4, 210, 40, Kit.IVORY, Hardware.INK, 17, function()
		press("Exit")
	end)
	leaveKey.Selectable = false
end

-- Thumb buttons that count for as long as they are held.
local function buildThumbs()
	local function add(id: string, icon: string, turn: number)
		local push = Hardware.round(gui, id, icon, Thumbs.SIZE, function() end)
		push.base.Visible = false
		local picture = push.face:FindFirstChild(icon) :: Frame?
		if picture then
			picture.Rotation = turn
		end
		thumbs[id] = push
		local finger: InputObject? = nil
		local function let()
			finger = nil
			DriveView.Pressed[id] = nil
			push.set(false)
		end
		push.face.InputBegan:Connect(function(input)
			if not finger and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
				finger = input
				DriveView.Pressed[id] = true
				push.set(true)
			end
		end)
		UserInputService.InputEnded:Connect(function(input) -- also when the thumb has slid off the button
			if input == finger then
				let()
			end
		end)
		UserInputService.WindowFocusReleased:Connect(let)
		push.base:GetPropertyChangedSignal("Visible"):Connect(function()
			if not push.base.Visible then
				let()
			end
		end)
	end
	add("Gas", "Go", -90)
	add("Brake", "Go", 90)
	add("Left", "Before", 0)
	add("Right", "After", 0)
	thumbs.Gas.tint(Kit.MINT)
	Thumbs.place(gui, thumbs.Gas.base, "Sprint") -- wherever this player has put those two
	Thumbs.place(gui, thumbs.Brake.base, "Sneak")
	local scales = {}
	for i, id in { "Left", "Right" } do
		scales[i] = Ui.make("UIScale", {}, thumbs[id].base)
	end
	Ui.sized(gui, function()
		local view = gui.AbsoluteSize
		local scale = math.max(0.4, math.min(view.X / 830, view.Y / 345, math.clamp(view.Y / 660, 1, 1.5) * Ui.text())) -- as in Thumbs
		for i, id in { "Left", "Right" } do
			scales[i].Scale = scale
			thumbs[id].base.Position = UDim2.new(0, (12 + Thumbs.SIZE / 2 + (i - 1) * (Thumbs.SIZE + 8)) * scale, 1, -(18 + Thumbs.SIZE / 2) * scale)
		end
	end)
end

local function jump(): string -- what Roblox calls the button that jumps
	local with = UserInputService.PreferredInput
	if with == Enum.PreferredInput.Gamepad then
		return TutorialText.key("ButtonA", UserInputService:GetStringForKeyCode(Enum.KeyCode.ButtonA))
	end
	return if with == Enum.PreferredInput.KeyboardAndMouse then "SPACE" else ""
end

local function words()
	local with = UserInputService.PreferredInput
	local horn = if with == Enum.PreferredInput.KeyboardAndMouse then Keys.name("KeyOther") elseif with == Enum.PreferredInput.Gamepad then Keys.sign("PadOther") else ""
	local off = jump()
	hornKey.Text = if horn ~= "" then `HORN\n{horn}` else "HORN"
	exitKey.Text = if off ~= "" then `EXIT\n{off}` else "EXIT"
	leaveKey.Text = if off ~= "" then `{off}  GET OFF` else "GET OFF"
	for _, push in thumbs do
		push.base.Visible = mode == "Drive" and with == Enum.PreferredInput.Touch
	end
end

-- mode: "Drive", "Ride" or nothing. title: what it is called. fuel: does it have a tank?
function DriveView.Show(new: string?, title: string?, fuel: boolean?)
	if not gui then
		return
	end
	mode = new
	Ui.show(dash, UDim2.new(0.5, 0, 1, -4), new == "Drive", Vector2.new(0, 30))
	Ui.show(note, UDim2.new(0.5, 0, 1, -4), new == "Ride", Vector2.new(0, 20))
	name.Text, name.Visible, tank.Visible = title or "", not fuel, fuel == true
	words()
end

-- speed: studs a second, backwards below 0. top: the most it does. wheel: -1 left to 1 right. fuel: 0 to 1, or nothing without a tank.
function DriveView.Draw(speed: number, top: number, wheel: number, fuel: number?)
	local fast = math.min(99, math.round(math.abs(speed)))
	if fast ~= shown.speed then
		shown.speed = fast
		digits[1].Text, digits[2].Text = tostring(fast // 10), tostring(fast % 10)
	end
	local lit = math.clamp(math.ceil(math.abs(speed) / top * BARS - 0.2), 0, BARS)
	if lit ~= shown.lit then
		shown.lit = lit
		for i, bar in bars do
			bar.BackgroundColor3 = if i > lit then DARK elseif i > BARS * 0.75 then Kit.YELLOW else Kit.MINT
		end
	end
	local now = if speed < -0.3 then "R" elseif speed > 0.3 then "D" else "N"
	if now ~= shown.gear then
		shown.gear = now
		gear.Text, gear.TextColor3 = now, if now == "R" then Kit.IVORY else Kit.YELLOW
	end
	needle.Position = UDim2.fromScale(0.5 + math.clamp(wheel, -1, 1) * 0.44, 0.5)
	local left = if fuel then math.clamp(fuel, 0, 1) else -1
	if math.abs(left - shown.fuel) > 0.004 then
		shown.fuel = left
		if fuel then
			level.Size = UDim2.new(left, -2, 1, -2)
			level.Visible = left > 0.02
			level.BackgroundColor3 = if left < 0.2 then Kit.Signal.danger elseif left < 0.4 then Kit.YELLOW else Kit.MINT
		end
	end
end

function DriveView.Start()
	gui = Kit.gui("DriveHud", 6)
	build()
	buildThumbs()
	words()
	Keys.follow(words)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(words)
end

return DriveView
