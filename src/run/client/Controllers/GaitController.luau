--!strict
-- Sprint and sneak. Hold the key on a keyboard, press once on a gamepad or on screen. The server has the last word on both.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Kit = require(Client:WaitForChild("Kit"))
local Problems = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Problems"))
local RunConfig = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunConfig"))
local State = require(Client:WaitForChild("State"))

local GaitController = {}

-- How far from the right edge the touch buttons end: just left of Roblox's jump button, which is bigger on a tablet.
function GaitController.Column(): number
	local view = workspace.CurrentCamera.ViewportSize
	return if math.min(view.X, view.Y) > 500 then 193 else 118
end

local player = Players.LocalPlayer
local want = "Walk"
local held = true -- false when a single press started it, so standing still ends it
local bar: Frame, fill: Frame
local buttons: { [string]: TextButton } = {}

local function set(new: string, hold: boolean?)
	if new ~= "Walk" and State.get("Phase") ~= "Contract" then
		return
	end
	held = hold == true
	if want ~= new then
		want = new
		State.ask("Gait", new)
	end
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if humanoid and not (new == "Sprint" and (player:GetAttribute("Spent") or player:GetAttribute("Frog"))) then
		local speed = (RunConfig.Speed :: any)[new] -- at once, without waiting for the server
		local sheet = State.list("Sheet")
		humanoid.WalkSpeed = (if player:GetAttribute("Carrying") then math.min(speed, RunConfig.Speed.Carry) else speed) * (if sheet and State.get("Phase") == "Contract" then Problems.factor(sheet.twists, "legs") else 1) * (player:GetAttribute("Pace") or 1)
	end
	for name, button in buttons do
		button.BackgroundColor3 = if name == want then Kit.YELLOW else Kit.IVORY
	end
end

local function toggle(name: string)
	set(if want == name then "Walk" else name)
end

local function bind(gui: ScreenGui)
	local context = Instance.new("InputContext")
	context.Name = "Legs"
	for name, keys in { Sprint = { Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL3 }, Sneak = { Enum.KeyCode.LeftControl, Enum.KeyCode.C, Enum.KeyCode.ButtonB } } :: { [string]: { Enum.KeyCode } } do
		local hold, press = Instance.new("InputAction"), Instance.new("InputAction")
		hold.Name, press.Name = name, name .. "Toggle"
		hold.Type, press.Type = Enum.InputActionType.Bool, Enum.InputActionType.Bool
		for _, key in keys do
			local binding = Instance.new("InputBinding")
			binding.KeyCode = key
			binding.Parent = if key == Enum.KeyCode.ButtonL3 or key == Enum.KeyCode.ButtonB then press else hold
		end
		hold.Pressed:Connect(function()
			set(name, true)
		end)
		hold.Released:Connect(function()
			if want == name then
				set("Walk")
			end
		end)
		press.Pressed:Connect(function()
			toggle(name)
		end)
		hold.Parent, press.Parent = context, context
	end
	context.Parent = gui
end

local function build(): ScreenGui
	local gui = Kit.gui("RunLegs", 4)
	local under = Kit.box(gui, 0, 0, 180, 92, Kit.CHARCOAL) -- hangs below the clock
	under.Name, under.BackgroundTransparency, under.AnchorPoint, under.Position = "Energy", 1, Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 4)
	bar = Kit.box(under, 0, 74, 180, 12, Kit.CHARCOAL, 6)
	fill = Kit.box(bar, 2, 2, 176, 8, Kit.MINT, 4)
	Kit.fit(gui, under)
	-- Beside the jump button, where the right thumb already is.
	local pad = Kit.box(gui, 0, 0, 76, 160, Kit.CHARCOAL)
	pad.Name, pad.BackgroundTransparency, pad.AnchorPoint, pad.Position, pad.Visible = "Touch", 1, Vector2.new(1, 1), UDim2.new(1, -GaitController.Column(), 1, -14), false
	for i, name in { "Sprint", "Sneak" } do
		local button = Kit.button(pad, name:upper(), 0, (i - 1) * 82, 76, 76, Kit.IVORY, Kit.CHARCOAL, 16, function()
			toggle(name)
		end)
		for _, item in { button :: GuiObject, button.Parent :: GuiObject } do
			(item:FindFirstChildOfClass("UICorner") :: UICorner).CornerRadius = UDim.new(0.5, 0)
		end
		buttons[name] = button
	end
	Kit.fit(gui, pad)
	local function show()
		pad.Position = UDim2.new(1, -GaitController.Column(), 1, -14)
		pad.Visible = UserInputService.PreferredInput == Enum.PreferredInput.Touch and State.get("Phase") == "Contract"
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(show)
	State.on({ "Phase" }, function()
		show()
		if State.get("Phase") ~= "Contract" then
			set("Walk")
		end
	end)
	return gui
end

-- Crouching, drawn on top of whatever animation is playing. Every client does this for the whole crew.
local BEND = math.rad(52)
local CROUCH = {
	Root = CFrame.new(0, -0.62, 0.15) * CFrame.Angles(-0.12, 0, 0), Waist = CFrame.Angles(-0.42, 0, 0), Neck = CFrame.Angles(0.4, 0, 0),
	LeftHip = CFrame.Angles(BEND, 0, 0), RightHip = CFrame.Angles(BEND, 0, 0), LeftKnee = CFrame.Angles(-BEND * 1.75, 0, 0), RightKnee = CFrame.Angles(-BEND * 1.75, 0, 0),
	LeftAnkle = CFrame.Angles(BEND * 0.75, 0, 0), RightAnkle = CFrame.Angles(BEND * 0.75, 0, 0),
} :: { [string]: CFrame }
-- One arm forward with whatever is in the hand.
local GRIP = { RightShoulder = CFrame.Angles(0.75, 0, 0), RightElbow = CFrame.Angles(0.75, 0, 0) } :: { [string]: CFrame }
-- Both arms out in front, for anything heavy.
local HOLD = { LeftShoulder = CFrame.Angles(1.25, 0, 0.12), RightShoulder = CFrame.Angles(1.25, 0, -0.12), LeftElbow = CFrame.Angles(0.35, 0, 0), RightElbow = CFrame.Angles(0.35, 0, 0) } :: { [string]: CFrame }
local low: { [Player]: number } = {}
local joints: { [Player]: { character: Model, list: { { any } } } } = {}

local function jointsOf(who: Player, character: Model): { { any } }
	local known = joints[who]
	if not known or known.character ~= character or #known.list < 13 then
		known = { character = character, list = {} }
		for _, item in character:GetDescendants() do
			if (CROUCH[item.Name] or HOLD[item.Name]) and (item:IsA("Motor6D") or item:IsA("AnimationConstraint")) then
				table.insert(known.list, { item, CROUCH[item.Name], HOLD[item.Name], GRIP[item.Name] })
			end
		end
		joints[who] = known
	end
	return known.list
end

local function crouch(_: number, dt: number)
	for _, who in Players:GetPlayers() do
		local character = who.Character
		local sneaks = if who == player then want == "Sneak" else who:GetAttribute("Gait") == "Sneak"
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local aim = if sneaks and humanoid and humanoid.Health > 0 and not humanoid.Sit then 1 else 0
		local now = low[who] or 0
		now += (aim - now) * (1 - math.exp(-14 * dt))
		low[who] = if math.abs(aim - now) < 0.01 then aim else now
		local holds = humanoid ~= nil and humanoid.Health > 0 and who:GetAttribute("Carrying") ~= nil
		local grips = not holds and humanoid ~= nil and humanoid.Health > 0 and who:GetAttribute("Holding") ~= nil
		if character and (now > 0.01 or holds or grips) then
			for _, joint in jointsOf(who, character) do
				if joint[2] then
					joint[1].Transform *= CFrame.new():Lerp(joint[2], now)
				elseif holds then
					joint[1].Transform = joint[3] -- walking must not swing them
				elseif grips and joint[4] then
					joint[1].Transform = joint[4]
				end
			end
		end
	end
end

function GaitController.Start()
	local gui = build()
	bind(gui)
	Players.PlayerRemoving:Connect(function(who)
		low[who], joints[who] = nil, nil
	end)
	RunService.Stepped:Connect(crouch)
	local still, wrong = 0, 0
	while true do
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		still = if humanoid and humanoid.MoveDirection.Magnitude < 0.1 then still + 1 else 0
		if want == "Sprint" and not held and still > 5 then
			set("Walk")
		end
		-- A lost message would leave the server with the wrong gait, so say it again.
		local known = player:GetAttribute("Gait")
		wrong = if known and known ~= want and not (want == "Sprint" and (player:GetAttribute("Spent") or player:GetAttribute("Carrying") or player:GetAttribute("Frog"))) then wrong + 1 else 0
		if wrong > 7 then
			wrong = 0
			State.ask("Gait", want)
		end
		local energy = player:GetAttribute("Energy") or 1
		bar.Visible = energy < 0.99 and State.get("Phase") == "Contract"
		fill.Size = UDim2.fromOffset(math.floor(176 * energy), 8)
		fill.BackgroundColor3 = if player:GetAttribute("Spent") then Kit.RED elseif energy < 0.35 then Kit.YELLOW else Kit.MINT
		task.wait(0.1)
	end
end

return GaitController
