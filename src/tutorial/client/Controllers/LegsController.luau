--!strict
-- Sprint and sneak with the same keys and buttons as in a run, and how it looks: crouching, a mug in the hand, a chicken in both arms. It is
-- a small version of GaitController, which needs a running contract. It also notices when somebody looks around.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Hardware = require(Client:WaitForChild("Hardware")) :: any
local Kit = require(Client:WaitForChild("Kit")) :: any
local RunConfig = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunConfig")) :: any
local Settings = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Settings")) :: any
local Thumbs = require(Client:WaitForChild("Thumbs")) :: any
local Wire = require(Client:WaitForChild("Wire"))

local LegsController = {}
local me = Players.LocalPlayer
local want, held = "Walk", true -- held: false when a single press started it, so standing still ends it
local buttons: { [string]: any } = {}
local covered = false
local FROM = { Sprint = 2, Sneak = 4 } -- from which room on their button is on a touch screen

local function legs()
	local humanoid = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
	local view = Wire.view
	if humanoid then
		humanoid.WalkSpeed = if view and view.hen == "Arms" then RunConfig.Speed.Carry else RunConfig.Speed[want]
	end
end

local function set(new: string, hold: boolean?)
	held = hold == true
	if want ~= new then
		want = new
		Wire.ask("Gait", new)
	end
	legs() -- at once, without waiting for the server
	for name, button in buttons do
		button.set(name == want)
	end
end

local function toggle(name: string)
	set(if want == name then "Walk" else name)
end

local function draw()
	local view = Wire.view
	for name, button in buttons do
		button.base.Visible = not covered and view ~= nil and not view.over and view.room >= FROM[name] and view.hen ~= "Arms" and UserInputService.PreferredInput == Enum.PreferredInput.Touch
	end
end

-- The strip of the boss and every other paper need the room of the thumb buttons.
function LegsController.Cover(on: boolean)
	covered = on
	draw()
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
			if Settings.of(me, name) == "Toggle" then
				toggle(name)
			else
				set(name, true)
			end
		end)
		hold.Released:Connect(function()
			if want == name and Settings.of(me, name) ~= "Toggle" then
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

-- The same poses as in GaitController
local BEND = math.rad(52)
local CROUCH = {
	Root = CFrame.new(0, -0.62, 0.15) * CFrame.Angles(-0.12, 0, 0), Waist = CFrame.Angles(-0.42, 0, 0), Neck = CFrame.Angles(0.4, 0, 0),
	LeftHip = CFrame.Angles(BEND, 0, 0), RightHip = CFrame.Angles(BEND, 0, 0), LeftKnee = CFrame.Angles(-BEND * 1.75, 0, 0), RightKnee = CFrame.Angles(-BEND * 1.75, 0, 0),
	LeftAnkle = CFrame.Angles(BEND * 0.75, 0, 0), RightAnkle = CFrame.Angles(BEND * 0.75, 0, 0),
} :: { [string]: CFrame }
local GRIP = { RightShoulder = CFrame.Angles(0.75, 0, 0), RightElbow = CFrame.Angles(0.75, 0, 0) } :: { [string]: CFrame }
local HOLD = { LeftShoulder = CFrame.Angles(1.25, 0, 0.12), RightShoulder = CFrame.Angles(1.25, 0, -0.12), LeftElbow = CFrame.Angles(0.35, 0, 0), RightElbow = CFrame.Angles(0.35, 0, 0) } :: { [string]: CFrame }
local joints: { any }, whose: Model?, low = {}, nil, 0

local function pose(_: number, dt: number)
	local character, view = me.Character, Wire.view
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not humanoid or humanoid.Health <= 0 or not view then
		return
	end
	if whose ~= character or #joints < 13 then
		whose, joints = character, {}
		for _, item in character:GetDescendants() do
			if (CROUCH[item.Name] or HOLD[item.Name]) and (item:IsA("Motor6D") or item:IsA("AnimationConstraint")) then
				table.insert(joints, item)
			end
		end
	end
	local aim = if want == "Sneak" and view.hen ~= "Arms" then 1 else 0
	low += (aim - low) * (1 - math.exp(-14 * dt))
	low = if math.abs(aim - low) < 0.01 then aim else low
	for _, joint in joints do
		if low > 0 and CROUCH[joint.Name] then
			joint.Transform *= CFrame.new():Lerp(CROUCH[joint.Name], low)
		elseif view.hen == "Arms" and HOLD[joint.Name] then
			joint.Transform = HOLD[joint.Name]
		elseif view.mug == "Hand" and GRIP[joint.Name] then
			joint.Transform = GRIP[joint.Name]
		end
	end
end

local turned, before, askedAt = 0, nil :: Vector3?, 0
local function look()
	local view, camera = Wire.view, workspace.CurrentCamera
	if not view or view.task ~= "Look" or not camera then
		turned, before = 0, nil
		return
	end
	local now = camera.CFrame.LookVector
	if before then
		turned += math.acos(math.clamp(now:Dot(before), -1, 1))
	end
	before = now
	if turned > 1.1 and os.clock() - askedAt > 1 then -- about a sixth of a full turn
		askedAt = os.clock()
		Wire.ask("Look")
	end
end

function LegsController.Start()
	local gui = Kit.gui("LessonLegs", 4)
	for name, icon in { Sprint = "Shoe", Sneak = "Sneak" } do
		local button = Hardware.round(gui, name, icon, 76, function()
			toggle(name)
		end)
		button.base.Visible = false
		Thumbs.place(gui, button.base, name)
		buttons[name] = button
	end
	bind(gui)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(draw)
	Wire.follow(function()
		draw()
		legs()
	end)
	RunService.Stepped:Connect(pose)
	RunService.PreRender:Connect(look)
	local still, since = 0, 0
	while true do
		local humanoid = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
		still = if humanoid and humanoid.MoveDirection.Magnitude < 0.1 then still + 1 else 0
		if want == "Sprint" and not held and still > 5 then
			set("Walk")
		end
		since += 1
		if since >= 20 and want ~= "Walk" then -- a lost message would leave the server with the wrong gait
			since = 0
			Wire.ask("Gait", want)
		end
		task.wait(0.1)
	end
end

return LegsController
