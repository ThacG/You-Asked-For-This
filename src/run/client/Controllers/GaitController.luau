--!strict
-- Sprint and sneak. Hold the key on a keyboard, press once on a gamepad or on screen. The server has the last word on both.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Ailments = require(game:GetService("ReplicatedStorage"):WaitForChild("Run"):WaitForChild("Ailments"))
local Keys = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Client"):WaitForChild("Keys"))
local GearRules = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("GearRules"))
local Hardware = require(Client:WaitForChild("Hardware"))
local Kit = require(Client:WaitForChild("Kit"))
local Problems = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Problems"))
local RunConfig = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunConfig"))
local State = require(Client:WaitForChild("State"))
local Thumbs = require(Client:WaitForChild("Thumbs"))
local Vehicles = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Vehicles"))
local Settings = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Settings"))

local GaitController = {}

GaitController.Place = Thumbs.place
GaitController.Refused = nil :: (() -> ())? -- somebody wants to sprint and has no breath left, see BreathController

local player = Players.LocalPlayer
local want = "Walk"
local held = true -- false when a single press started it, so standing still ends it
local buttons: { [string]: Hardware.Push } = {}

local function set(new: string, hold: boolean?)
	if new ~= "Walk" and State.get("Phase") ~= "Contract" then
		return
	end
	held = hold == true
	if new == "Sprint" and player:GetAttribute("Spent") then
		player:SetAttribute("Puffed", os.clock()) -- shakes the bar, see HudController
		if GaitController.Refused then
			GaitController.Refused()
		end
	end
	if want ~= new then
		want = new
		State.ask("Gait", new)
	end
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if humanoid and not (new == "Sprint" and (player:GetAttribute("Spent") or player:GetAttribute("Frog"))) then
		local speed = (RunConfig.Speed :: any)[new] -- at once, without waiting for the server
		local sheet = State.list("Sheet")
		humanoid.WalkSpeed = (if player:GetAttribute("Carrying") and not player:GetAttribute("Light") then math.min(speed, RunConfig.Speed.Carry * (player:GetAttribute("PerkCarry") or 1)) else speed) * (if sheet and State.get("Phase") == "Contract" then Problems.factor(sheet.twists, "legs", sheet.spec.location) * ((player:GetAttribute("MeetPace") or 1) :: number) else 1) * (player:GetAttribute("Pace") or 1) * Ailments.legs(player:GetAttribute("Clung") :: number?)
		-- shaken off their feet, or weighed down with gold, as the server says
		if ((player:GetAttribute("Fallen") or 0) :: number) > workspace:GetServerTimeNow() then
			humanoid.WalkSpeed *= Problems.Shake.slow
		end
		humanoid.WalkSpeed *= ((player:GetAttribute("Glue") or 1) :: number) * ((player:GetAttribute("SnowPace") or 1) :: number) * (if player:GetAttribute("Carrying") then (player:GetAttribute("Heft") or 1) :: number else 1)
		humanoid.WalkSpeed *= GearRules.legs(player, workspace:GetServerTimeNow())
		if math.max((player:GetAttribute("Pinned") or 0) :: number, (player:GetAttribute("Hugged") or 0) :: number, (player:GetAttribute("Stuck") or 0) :: number) > workspace:GetServerTimeNow() then
			humanoid.WalkSpeed = 0
		end
		humanoid.WalkSpeed *= math.max(Problems.Golden.least, 1 - Problems.Golden.slower * ((player:GetAttribute("Golden") or 0) :: number))
	end
	for name, button in buttons do
		button.set(name == want)
	end
end

local function toggle(name: string)
	set(if want == name then "Walk" else name)
end

local function bind(gui: ScreenGui)
	local context = Instance.new("InputContext")
	context.Name = "Legs"
	for name, keys in { Sprint = { "KeySprint", "PadSprint" }, Sneak = { "KeySneak", Keys.Spare, "PadSneak" } } :: { [string]: { string } } do
		local hold, press = Instance.new("InputAction"), Instance.new("InputAction")
		hold.Name, press.Name = name, name .. "Toggle"
		hold.Type, press.Type = Enum.InputActionType.Bool, Enum.InputActionType.Bool
		for _, key in keys do
			Keys.attach(if string.sub(key, 1, 3) == "Key" then hold else press, key)
		end
		hold.Pressed:Connect(function()
			if Settings.of(player, name) == "Toggle" then -- the settings can make a key work by single presses
				toggle(name)
			else
				set(name, true)
			end
		end)
		hold.Released:Connect(function()
			if want == name and Settings.of(player, name) ~= "Toggle" then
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

local redraw: () -> ()
-- An open drawer covers the thumb buttons, so they go away for that long.
function GaitController.Cover(on: boolean)
	if on ~= GaitController.Covered then
		GaitController.Covered = on
		redraw()
	end
end

local function build(): ScreenGui
	local gui = Kit.gui("RunLegs", 4)
	for name, icon in { Sprint = "Shoe", Sneak = "Sneak" } do
		local button = Hardware.round(gui, name, icon, Thumbs.SIZE, function()
			toggle(name)
		end)
		button.base.Visible = false
		GaitController.Place(gui, button.base, name)
		buttons[name] = button
	end
	local function show()
		local monster = (State.list("MonsterShift") or {}).owner == player.UserId -- has two buttons of its own there
		for _, button in buttons do
			button.base.Visible = not monster and UserInputService.PreferredInput == Enum.PreferredInput.Touch and State.get("Phase") == "Contract" and not GaitController.Covered and not player:GetAttribute("Zoom") and not Vehicles.of(player:GetAttribute("Ride")) -- a driver has pedals there
		end
	end
	redraw = show
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(show)
	player:GetAttributeChangedSignal("Ride"):Connect(show)
	player:GetAttributeChangedSignal("Zoom"):Connect(show) -- the camera of a contract has buttons there
	State.on({ "Phase", "MonsterShift" }, function()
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

-- How far down you are right now, from 0 to 1.
function GaitController.Low(): number
	return low[player] or 0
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
		local holds = humanoid ~= nil and humanoid.Health > 0 and (who:GetAttribute("Carrying") ~= nil or who:GetAttribute("Bucket") ~= nil or (who:GetAttribute("TaskBag") ~= nil and who:GetAttribute("Holding") == nil))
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
		wrong = if known and known ~= want and not (want == "Sprint" and (player:GetAttribute("Spent") or (player:GetAttribute("Carrying") and not player:GetAttribute("Light")) or player:GetAttribute("Frog"))) then wrong + 1 else 0
		if wrong > 7 then
			wrong = 0
			State.ask("Gait", want)
		end
		task.wait(0.1)
	end
end

return GaitController
