--!strict
-- What a driver sees: a see-through pane over the pockets with the speed, a gauge, the steering, the gear and the fuel, and the
-- keys for horn and exit. Phones get pedals where SPRINT and SNEAK are otherwise, which nobody needs in a seat, and two steering buttons
-- where the walking stick is. Passengers only read how to get off. Only looks and buttons, VehicleController does the driving.
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = script.Parent
local Common = ReplicatedStorage:WaitForChild("Common")
local Hardware = require(Client:WaitForChild("Hardware"))
local Keys = require(Common:WaitForChild("Client"):WaitForChild("Keys"))
local Kit = require(Client:WaitForChild("Kit"))
local Sticker = require(Client:WaitForChild("Sticker"))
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
local UNLIT = Hardware.STEEL_DARK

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

local function build()
	dash = group("Dashboard", WIDE, HIGH)
	local plate = Hardware.pane(dash, 0, 0, WIDE, HIGH, 16)
	for i = 1, 2 do -- a place of its own for each digit, so that nothing wobbles
		digits[i] = Sticker.loud(Kit.text(plate, "", 12 + (i - 1) * 32, 6, 34, 60, 48, Sticker.SUN, CENTER))
	end
	gear = Kit.text(plate, "", 88, 9, 40, 34, 28, Sticker.SUN, CENTER)
	Kit.text(plate, "GEAR", 88, 46, 40, 16, 13, Kit.WHITE, CENTER)

	for i = 1, BARS do
		bars[i] = Kit.box(plate, 136 + (i - 1) * GAP, 11, GAP - 3, 14, UNLIT, 3)
	end
	-- The steering: a groove with a notch in the middle
	local groove = Kit.box(plate, 134, 36, BARS * GAP + 1, 6, Hardware.INK, 3)
	Kit.box(groove, (BARS * GAP + 1) / 2 - 1, -2, 2, 10, Kit.WHITE)
	needle = Ui.make("Frame", { Name = "Wheel", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(16, 14), BackgroundColor3 = Sticker.SKY, ZIndex = 3 }, groove)
	Ui.make("UICorner", { CornerRadius = UDim.new(0, 7) }, needle)
	Ui.make("UIStroke", { Color = Hardware.INK, Thickness = 2 }, needle)
	-- The last line: what this is, or how much is in the tank
	name = Kit.text(plate, "", 132, 49, BARS * GAP + 5, 17, 15, Kit.WHITE, CENTER)
	tank = Ui.make("Frame", { Name = "Tank", Position = UDim2.fromOffset(136, 49), Size = UDim2.fromOffset(BARS * GAP, 17), BackgroundTransparency = 1 }, plate)
	Kit.text(tank, "FUEL", 0, 0, 40, 17, 15, Kit.WHITE)
	lights = Kit.box(tank, 42, 4, BARS * GAP - 45, 9, Hardware.INK, 5)
	level = Kit.box(lights, 1, 1, 10, 7, Kit.MINT, 4)

	hornKey = Hardware.key(plate, "HORN", 308, 7, 62, 58, 15, function()
		press("Horn")
	end)
	exitKey = Hardware.key(plate, "EXIT", 376, 7, 62, 58, 15, function()
		press("Exit")
	end)
	for _, key in { hornKey, exitKey } do
		key.Selectable = false
	end

	note = group("PassengerNote", 220, 46)
	leaveKey = Hardware.key(note, "", 5, 4, 210, 40, 17, function()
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
			bar.BackgroundColor3 = if i > lit then UNLIT elseif i > BARS * 0.75 then Kit.YELLOW else Kit.MINT
		end
	end
	local now = if speed < -0.3 then "R" elseif speed > 0.3 then "D" else "N"
	if now ~= shown.gear then
		shown.gear = now
		gear.Text, gear.TextColor3 = now, if now == "R" then Kit.WHITE else Sticker.SUN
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
