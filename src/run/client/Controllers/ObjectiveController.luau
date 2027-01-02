--!strict
-- Shows where the task goes on: a yellow diamond with the distance, at the edge of the screen when it is behind you. The places come
-- from the server for each player, because parts far away do not exist here while the map is streamed.
local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Client = script.Parent.Parent
local Compass = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Compass"))
local Hardware = require(Client:WaitForChild("Hardware"))
local Kit = require(Client:WaitForChild("Kit"))
local Objectives = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Objectives"))
local Tricks = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Tricks"))
local Sfx = require(Client:WaitForChild("Sfx"))
local State = require(Client:WaitForChild("State"))
local Ui = require(Client:WaitForChild("Ui"))
local Sticker = require(script.Parent.Parent:WaitForChild("Sticker"))

local ObjectiveController = {}

type Goal = { x: number, y: number, z: number, l: string, t: string? } -- t: words of its own
type Mark = { base: Frame, gem: Frame, drop: ImageLabel, arrow: Frame, words: Sticker.Words, at: Vector2?, text: string }

local MOST = 3 -- the closest ones. More would only be noise
local EDGE = 46 -- from the edge of the screen
local NEAR, READ = 7, 45 -- closer than this it is in the way, and from further away only the distance is shown
local CLICK = "rbxasset://sounds/volume_slider.ogg" -- comes with Roblox
local me = Players.LocalPlayer
local gui: ScreenGui
local marks: { Mark } = {}
local goals: { Goal } = {}
local flash: Frame

local function build(i: number): Mark
	local base = Ui.make("Frame", { Name = `Goal{i}`, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(120, 58), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, base)
	local arrow = Ui.make("Frame", { Name = "Arrow", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(60, 18), Size = UDim2.fromOffset(62, 62), BackgroundTransparency = 1 }, base)
	local tip = Ui.make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(12, 12), Rotation = 45, BackgroundColor3 = Kit.YELLOW }, arrow)
	Ui.make("UIStroke", { Color = Hardware.INK, Thickness = 2 }, tip)
	local gem = Ui.make("Frame", { Name = "Gem", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(60, 18), Size = UDim2.fromOffset(20, 20), Rotation = 45, BackgroundColor3 = Kit.YELLOW }, base)
	Ui.make("UICorner", { CornerRadius = UDim.new(0, 4) }, gem)
	Ui.make("UIStroke", { Color = Hardware.INK, Thickness = 2.5 }, gem)
	local drop = Sticker.icon(base, "Arrow", UDim2.fromOffset(60, 34), 32)
	local words = Sticker.words(base, "", 0, 34, 120, 22, 17, Kit.WHITE, Enum.TextXAlignment.Center)
	return { base = base, gem = gem, drop = drop, arrow = arrow, words = words, at = nil, text = "" }
end

-- What the server says. The capsule gets no marker here, it is on the strip of CompassController.
local function read()
	table.clear(goals)
	if State.get("Phase") ~= "Contract" then
		return
	end
	local text = me:GetAttribute("TaskGoals")
	if type(text) == "string" then
		for _, goal in HttpService:JSONDecode(text) do
			table.insert(goals, goal)
		end
	end
end

-- The thing lies somewhere. Its model is always there, so its place needs no message.
local function burden(list: { Goal })
	local sheet, task = State.list("Sheet"), State.list("Task")
	local target = State.get("Target")
	if State.get("Phase") ~= "Contract" or not sheet then
		return
	end
	local map = workspace:FindFirstChild("ContractMap")
	if target == "Floor" or (task and task.stage == "Carry" and target == "Loose") then
		for _, item in if map then map:GetChildren() else {} do
			if item:IsA("Model") and item.Name == sheet.spec.target and item:GetAttribute("Creature") and not item:GetAttribute("Fake") and item.PrimaryPart then
				local at = item.PrimaryPart.Position
				table.insert(list, { x = at.X, y = at.Y + 2, z = at.Z, l = if Tricks.List[sheet.spec.target] and Tricks.List[sheet.spec.target].trick == "Ball" then "Ball" else "Target" })
				return
			end
		end
	end
end

local function draw(dt: number)
	local camera = workspace.CurrentCamera
	local character = me.Character
	local root = character and character.PrimaryPart
	local list = table.clone(goals)
	burden(list)
	local hidden = not root or camera.CameraType == Enum.CameraType.Scriptable or me:GetAttribute("Sheltered") == true or me:GetAttribute("Watching") ~= nil
	if hidden then
		table.clear(list)
	end
	local from = if root then root.Position else Vector3.zero
	local function far(goal: Goal): number
		return ((Vector3.new(goal.x, goal.y, goal.z) - from) * Vector3.new(1, 0, 1)).Magnitude
	end
	table.sort(list, function(a, b)
		return far(a) < far(b)
	end)
	local room = gui.AbsoluteSize
	local beat = if Ui.calm() then 0 else math.sin(os.clock() * 4) * 1.5
	local taken: { Vector2 } = {} -- where nearer ones already point from the edge of the screen
	for i, mark in marks do
		local goal = list[i]
		local gap = if goal then far(goal) else 0
		local on = goal ~= nil and gap > NEAR
		mark.base.Visible = on
		if not on then
			mark.at = nil
			continue
		end
		local at = camera.CFrame:PointToObjectSpace(Vector3.new(goal.x, goal.y, goal.z))
		local seen, front = camera:WorldToScreenPoint(Vector3.new(goal.x, goal.y, goal.z)), at.Z < -0.5
		local middle = room / 2
		local big = mark.base.AbsoluteSize.Y / 58
		local low = math.max(EDGE * 2.6, 134 * big) -- the pockets, with the bar and the name above them
		local spot = Vector2.new(seen.X, seen.Y) - gui.AbsolutePosition -- both count from below the top bar
		local inside = front and spot.X > EDGE and spot.X < room.X - EDGE and spot.Y > EDGE * 2 and spot.Y < room.Y - low
		if not inside then
			local way = Vector2.new(at.X, if front then -at.Y else math.abs(at.Z) * 0.6)
			way = if way.Magnitude < 0.01 then Vector2.new(0, 1) else way.Unit
			local reach = Vector2.new(middle.X - EDGE, middle.Y - low) -- free of the clock and of the belt
			local grow = math.min(reach.X / math.max(math.abs(way.X), 1e-3), reach.Y / math.max(math.abs(way.Y), 1e-3))
			spot = middle + way * grow
			mark.arrow.Rotation = math.deg(math.atan2(way.Y, way.X))
		end
		for _, other in if inside then {} else taken do -- one sign for all that lie the same way
			if (other - spot).Magnitude < 70 then
				on = false
			end
		end
		if not on then
			mark.base.Visible, mark.at = false, nil
			continue
		elseif not inside then
			table.insert(taken, spot)
		end
		mark.arrow.Visible, mark.gem.Visible, mark.drop.Visible = not inside, not inside, inside
		mark.words.base.Position = UDim2.fromOffset(0, if inside then -6 else 34) -- over the arrow, or under the diamond at the edge
		local before = mark.at
		local now = if before and (before - spot).Magnitude < 160 then before:Lerp(spot, 1 - math.exp(-22 * dt)) else spot
		now = Vector2.new(now.X, Ui.below(gui, now.X, 30 * big, now.Y + 30 * big, 50 * big) - 30 * big) -- not behind the clock
		mark.at = now
		mark.base.Position = UDim2.fromOffset(math.round(now.X), math.round(now.Y))
		mark.gem.Size, mark.drop.Position = UDim2.fromOffset(20 + beat, 20 + beat), UDim2.fromOffset(60, 34 + beat)
		local way = Compass.far(gap)
		local label = if inside and gap < READ and i == 1 then goal.t or Objectives.Labels[goal.l] or way else way
		if label ~= mark.text then
			mark.text = label
			mark.words.set(label)
		end
	end
end

-- The flash of your own camera. Short, small and never white over the whole screen.
local function snap()
	Sfx.play(CLICK, 1, 1.6)
	if Ui.calm() then
		return
	end
	flash.BackgroundTransparency = 0.65
	TweenService:Create(flash, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
end

function ObjectiveController.Start()
	gui = Kit.gui("RunGoals", 3)
	flash = Ui.make("Frame", { Name = "Flash", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Kit.IVORY, BackgroundTransparency = 1, ZIndex = 0 }, gui)
	for i = 1, MOST do
		marks[i] = build(i)
	end
	me:GetAttributeChangedSignal("TaskGoals"):Connect(read)
	State.on({ "Phase", "Task" }, read)
	State.Notice.OnClientEvent:Connect(function(reason: string)
		local task = State.list("Task")
		if reason == "Snap" then
			snap()
		elseif reason == "TaskStep" or (reason == "TaskDone" and task) then
			Sfx.play("SurpriseChime", 0.5, if reason == "TaskDone" then 1.2 else 1)
		elseif reason == "TheyNoticed" then
			Sfx.play("LaserAlarm", 0.6)
		end
	end)
	RunService.PreRender:Connect(draw)
end

return ObjectiveController
