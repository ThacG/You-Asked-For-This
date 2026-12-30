--!strict
-- The song of a brainrot. While it chases somebody, everybody who hears it can only walk on the beat. The server says when the song began,
-- see Song in CreatureService, so all screens and the music agree. The numbers are in RunConfig.Song.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Fx = require(script.Parent:WaitForChild("Fx"))
local Kit = require(script.Parent:WaitForChild("Kit"))
local RunConfig = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunConfig"))
local RunText = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunText"))
local Sfx = require(script.Parent:WaitForChild("Sfx"))
local TrickController = require(script.Parent:WaitForChild("Controllers"):WaitForChild("TrickController"))
local Ui = require(script.Parent:WaitForChild("Ui"))

local Songs = {}

local RULES = RunConfig.Song
local FADES = 1.6 -- it is heard a little further than it reaches
local singers: { [Model]: BasePart } = {}
local music: AudioPlayer?
local sign: Frame
local dots: { Frame } = {}
local size: UIScale
local last = -1

local function aboard(at: Vector3): boolean
	local capsule: any = workspace:FindFirstChild("Capsule")
	local floor = capsule and capsule:FindFirstChild("Room") and capsule.Room:FindFirstChild("Floor") :: BasePart?
	if not floor then
		return false
	end
	local spot = floor.CFrame:PointToObjectSpace(at)
	return math.abs(spot.X) < floor.Size.X / 2 and math.abs(spot.Z) < floor.Size.Z / 2
end

-- The nearest one that sings, how far away it is, and how long it has been singing.
local function nearest(at: Vector3): (Model?, number, number)
	local found, far, since = nil, math.huge, 0
	for model, body in singers do
		local began = model:GetAttribute("Song") :: number?
		local gap = (body.Position - at).Magnitude
		if began and gap < far then
			found, far, since = model, gap, workspace:GetServerTimeNow() - began
		end
	end
	return found, far, math.max(since, 0)
end

function Songs.Goes(since: number): boolean -- may you take a step right now
	return since < RULES.grace or since % RULES.beat < RULES.go
end

local function me(): (BasePart?, Humanoid?)
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return root, if humanoid and humanoid.Health > 0 then humanoid else nil
end

-- Runs right after the controls, like SlipController.
local function legs()
	local root, humanoid = me()
	local caught, since = false, 0
	if root and humanoid and next(singers) then
		local _, far, time = nearest(root.Position)
		caught, since = far < RULES.far and not humanoid.Sit and not aboard(root.Position), time
		local map = workspace:FindFirstChild("ContractMap")
		if caught and not Songs.Goes(since) and not (map and map:GetAttribute("Slippery")) and not TrickController.On("Ice", root.Position) then -- on ice nobody can stop on the beat
			humanoid:Move(Vector3.zero, false)
		end
	end
	sign.Visible = caught
	if not caught then
		last = -1
		return
	end
	local beat = math.floor(since / RULES.beat)
	for i, dot in dots do
		dot.BackgroundColor3 = if beat % #dots + 1 == i then (if Songs.Goes(since) then Kit.MINT else Kit.RED) else Kit.CHARCOAL
	end
	size.Scale = if Ui.calm() then 1 else 1 + 0.07 * math.max(0, 1 - since % RULES.beat / 0.2)
	if beat ~= last then
		last = beat
		if root and not Ui.calm() then
			Fx.Step(root.Position - Vector3.yAxis * 2.8, 0.25)
		end
	end
end

local function play()
	local far, since = math.huge, 0
	if next(singers) then
		_, far, since = nearest(workspace.CurrentCamera.CFrame.Position)
	end
	local loud = math.clamp((RULES.far * FADES - far) / (RULES.far * (FADES - 0.4)), 0, 1)
	if loud <= 0 then
		if music then
			music:Destroy()
			music = nil
		end
		return
	end
	local song = music
	if not song then
		song = Sfx.make("BrainrotSong", 0, "Creatures")
		song.Looping = true
		song:Play()
		music = song
	end
	local player = song :: AudioPlayer
	player.Volume = 0.7 * loud
	local goal = since % RULES.loop
	local off = math.abs(player.TimePosition - goal)
	if player.IsReady and math.min(off, RULES.loop - off) > 0.12 then -- in time with everybody's feet
		player.TimePosition = goal
	end
end

function Songs.Watch(model: Model, body: BasePart)
	singers[model] = body
end

function Songs.Remove(model: Model)
	singers[model] = nil
end

function Songs.Start()
	local gui = Kit.gui("RunSong", 6)
	sign = Ui.make("Frame", { Name = "Beat", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0.7, 0), Size = UDim2.fromOffset(300, 58), BackgroundTransparency = 1, Visible = false }, gui)
	local plate = Kit.box(sign, 0, 0, 300, 58, Kit.WELL, 8)
	Ui.make("UIStroke", { Color = Kit.MINT, Thickness = 2.5 }, plate)
	Kit.text(plate, RunText.OnTheBeat, 0, 4, 300, 26, 21, Kit.MINT, Enum.TextXAlignment.Center)
	for i = 1, 4 do
		dots[i] = Kit.box(plate, 94 + (i - 1) * 30, 34, 22, 14, Kit.CHARCOAL, 7)
	end
	size = Ui.make("UIScale", {}, plate)
	Kit.fit(gui, sign)
	RunService:BindToRenderStep("Song", Enum.RenderPriority.Input.Value + 6, legs)
	RunService.Heartbeat:Connect(play)
end

return Songs
