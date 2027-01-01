--!strict
-- Builds the looks of the own course and moves what moves in it: the toy, the chicken with its sign, the mug and the doors. Where the toy and
-- the chicken are comes from the server ten times a second, in between they glide.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Client = script.Parent.Parent
local Shared = ReplicatedStorage:WaitForChild("Tutorial")
local Course = require(Shared:WaitForChild("Course"))
local CreatureArt = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("CreatureArt")) :: any
local LootArt = require(ReplicatedStorage.Run:WaitForChild("LootArt")) :: any
local Dress = require(Client:WaitForChild("Dress"))
local Evening = require(Client:WaitForChild("Evening"))
local Kit = require(Client:WaitForChild("Kit")) :: any
local Obey = require(Client:WaitForChild("Obey")) :: any
local Published = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Published")) :: any
local Sfx = require(Client:WaitForChild("Sfx")) :: any
local Text = require(ReplicatedStorage.Common:WaitForChild("TutorialText")) :: any
local Ui = require(Client:WaitForChild("Ui")) :: any
local Wire = require(Client:WaitForChild("Wire"))

local SceneController = {}
local me = Players.LocalPlayer

type Loose = { part: BasePart, at: CFrame, size: Vector3, joint: string }
local origin: Vector3? = nil
local all: Folder
local server: Instance? = nil
local toy: { Loose } = {}
local toyAt, toyTurn, rolled, biting = Vector3.zero, 0, 0, 0
local hen: { Loose } = {}
local henAt, henTurn, henStep, henSize, squawk = Vector3.zero, 0, 0, 1, 0
local sign: TextLabel?, signBack: TextLabel? = nil, nil
local mug: Model
local doors: { { model: Model, side: number, room: number, open: number } } = {}

local function loose(model: Model): { Loose }
	local list = {}
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			table.insert(list, { part = part, at = part.CFrame, size = part.Size, joint = part.Name })
		end
	end
	return list
end

local function board(model: Instance) -- the sign on the chicken
	local part = Instance.new("Part")
	part.Name, part.Size, part.Color, part.Material = "Sign", Vector3.new(4.4, 1.6, 0.16), Color3.fromHex("E3BE8A"), Enum.Material.Cardboard
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.Parent = true, false, false, false, model
	local labels = {}
	for i, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local gui = Ui.make("SurfaceGui", { Face = face, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 60, LightInfluence = 0.5 }, part)
		labels[i] = Ui.make("TextLabel", { Size = UDim2.new(1, -12, 1, -8), Position = UDim2.fromOffset(6, 4), BackgroundTransparency = 1, Text = "", TextScaled = true, FontFace = Kit.HAND, TextColor3 = Kit.CUT.Ink }, gui)
	end
	sign, signBack = labels[1], labels[2]
	table.insert(hen, { part = part, at = CFrame.new(0, 5.4, -0.9), size = part.Size, joint = "Sign" })
end

local function build(at: Vector3)
	origin = at
	all = Instance.new("Folder")
	all.Name, all.Parent = "MyCourse", workspace
	local _, level = Obey.look()
	Dress.course(at, all, level ~= "Low")
	Evening.city(at, all)
	for _, item in Course.Scenery do
		if item.piece == "Banner" then -- the cloth is empty, the words are ours
			local plate = Instance.new("Part")
			plate.Name, plate.Size, plate.Transparency, plate.CFrame = "BannerText", Vector3.new(36, 4.6, 0.05), 1, CFrame.new(at + item.at + Vector3.new(0, 2.95, 0.9)) * CFrame.Angles(0, math.pi, 0)
			plate.Anchored, plate.CanCollide, plate.CanTouch, plate.CanQuery, plate.Parent = true, false, false, false, all
			local gui = Ui.make("SurfaceGui", { Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 20, LightInfluence = 0.3, MaxDistance = 400 }, plate)
			Ui.make("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = Text.Banner, TextScaled = true, FontFace = Kit.COMIC, TextColor3 = Kit.CUT.Red }, gui)
		end
	end
	toy = loose(Dress.make("WindUpDinosaur", all))
	toyAt = Course.place(4, Course.Ring.Dino) + Vector3.new(0, 0, 10)
	local bird = Instance.new("Model")
	bird.Name, bird.Parent = "Chicken", all
	for _, joint in CreatureArt.Kinds.Chicken.order do
		for _, item in CreatureArt.pieces("Chicken", joint) do
			item.part.Parent = bird
			table.insert(hen, { part = item.part, at = item.at, size = item.part.Size, joint = joint })
		end
	end
	board(bird)
	henAt = Course.place(5, Course.Ring.Yard) + Vector3.new(5, 0, 0)
	if LootArt.ready("Mug") then -- the one from the run
		mug = Instance.new("Model")
		local part = LootArt.make("Mug")
		part.CFrame = CFrame.new(0, LootArt.height("Mug") / 2, 0)
		part.Parent = mug
		mug.WorldPivot, mug.Parent = CFrame.identity, all
	else
		mug = Dress.make("Mug", all)
	end
	for room = 1, #Course.Rooms - 1 do
		for _, side in { -1, 1 } do
			table.insert(doors, { model = Dress.make("DoorFlap", all), side = side, room = room, open = 0 })
		end
	end
	local courses = workspace:WaitForChild("TutorialCourses", 20)
	server = courses and courses:WaitForChild(tostring(me.UserId), 20)
end

local function body(): (BasePart?, BasePart?)
	local character = me.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local hand = character and (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm"))
	return if root and root:IsA("BasePart") then root else nil, if hand and hand:IsA("BasePart") then hand else nil
end

local function glide(from: number, to: number, share: number): number -- the short way round
	return from + ((to - from + math.pi) % (math.pi * 2) - math.pi) * share
end

local function drawToy(base: Vector3, dt: number)
	local pose = server and server:GetAttribute("Toy")
	if typeof(pose) == "Vector3" then
		local share = 1 - math.exp(-10 * dt)
		local goal = Vector3.new(pose.X, 0, pose.Z)
		local before = toyAt
		toyAt = if (goal - toyAt).Magnitude > 8 then goal else toyAt:Lerp(goal, share)
		toyTurn = glide(toyTurn, pose.Y, share)
		rolled += (toyAt - before).Magnitude
	end
	biting = math.max(0, biting - dt)
	local rock = if Ui.calm() then 0 else math.sin(rolled * 1.3) * 0.045
	local frame = CFrame.new(base + toyAt) * CFrame.Angles(0, toyTurn, rock)
	for _, one in toy do
		local cf = one.at
		if one.joint == "Key" then -- turns on its shaft
			local axis = Vector3.new(0, cf.Y, -1.3)
			cf = CFrame.new(axis) * CFrame.Angles(0, rolled * 0.9, 0) * CFrame.new(-axis) * cf
		elseif one.joint == "Wheel" then
			cf = CFrame.new(cf.Position) * CFrame.Angles(rolled / 0.9, 0, 0) * cf.Rotation
		elseif one.joint == "Jaw" and biting > 0 then
			cf = CFrame.new(0, 4.5, 1) * CFrame.Angles(math.abs(math.sin(biting * 14)) * 0.35, 0, 0) * CFrame.new(0, -4.5, -1) * cf
		end
		one.part.CFrame = frame * cf
	end
end

local function drawHen(base: Vector3, dt: number, view: Wire.View)
	local frame: CFrame
	local size, pace = 1, 0
	local root = body()
	if view.hen == "Arms" and root then
		size = 0.6
		frame = root.CFrame * CFrame.new(0, -0.9, -1.55) * CFrame.Angles(0, math.rad(100), 0)
	elseif view.hen == "Home" then
		frame = CFrame.new(base + Course.anchor("Pad") - Vector3.yAxis * 0.4) * CFrame.Angles(0, math.rad(-60), 0)
	else
		local pose = server and server:GetAttribute("Hen")
		if typeof(pose) == "Vector3" then
			local share = 1 - math.exp(-10 * dt)
			local goal = Vector3.new(pose.X, 0, pose.Z)
			local before = henAt
			henAt = if (goal - henAt).Magnitude > 10 then goal else henAt:Lerp(goal, share)
			henTurn = glide(henTurn, pose.Y, share)
			pace = (henAt - before).Magnitude / math.max(dt, 1e-3)
			henStep += (henAt - before).Magnitude
		end
		frame = CFrame.new(base + henAt) * CFrame.Angles(0, henTurn, 0)
	end
	local stride = math.sin(henStep * CreatureArt.Kinds.Chicken.pace * 1.6) * math.min(0.8, pace * 0.12)
	local flap = if view.hen == "Arms" then math.abs(math.sin(os.clock() * 5)) * 0.25 else math.abs(math.sin(henStep * 2)) * math.min(0.7, pace * 0.06)
	local placed = CreatureArt.solve("Chicken", {
		LegL = CFrame.Angles(stride, 0, 0), LegR = CFrame.Angles(-stride, 0, 0), WingL = CFrame.Angles(0, 0, flap), WingR = CFrame.Angles(0, 0, -flap),
		Head = CFrame.Angles(math.sin(henStep * 3) * 0.08, 0, 0),
	})
	for _, one in hen do
		if size ~= henSize then
			one.part.Size = one.size * size
		end
		local cf = (placed[one.joint] or placed.Body or CFrame.identity) * one.at
		one.part.CFrame = frame * (cf.Rotation + cf.Position * size)
	end
	henSize = size
	squawk -= dt
	if pace > 5 and squawk <= 0 then
		squawk = 1.6
		SceneController.Sound("ChickenSquawk", base + henAt, 0.5)
	end
end

local function draw(dt: number)
	local base, view = origin, Wire.view
	if not base or not view then
		return
	end
	drawToy(base, dt)
	drawHen(base, dt, view)
	local _, hand = body()
	if view.mug == "Hand" and hand then
		mug:PivotTo(hand.CFrame * CFrame.new(0, -hand.Size.Y / 2 - 0.1, -0.35) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.new(0, -0.45, 0))
	elseif view.mug == "Pocket" or view.mug == "Hand" then
		mug:PivotTo(CFrame.new(base - Vector3.yAxis * 120)) -- out of sight
	else
		mug:PivotTo(CFrame.new(base + (if view.mug == "Floor" and view.mugAt then view.mugAt else Course.place(3, Course.Mug))))
	end
	for _, door in doors do
		local goal = if view.room > door.room or view.over then 1 else 0
		if door.open ~= goal or not door.model:GetAttribute("Set") then
			door.open = if Ui.calm() then goal else door.open + math.clamp(goal - door.open, -dt * 2.2, dt * 2.2)
			door.model:SetAttribute("Set", true)
			local hinge = base + Vector3.new(Course.Starts[door.room] + Course.Rooms[door.room].long, 0, door.side * Course.Door.Wide / 2)
			local turn = math.rad(105) * (1 - (1 - door.open) ^ 2)
			-- a flap is made to hang from its hinge along +Z
			door.model:PivotTo(CFrame.new(hinge) * CFrame.Angles(0, if door.side < 0 then turn else math.pi - turn, 0))
		end
	end
end

-- Where the arrow points, in the world. name: see Steps.target.
function SceneController.spot(name: string): Vector3?
	local base, view = origin, Wire.view
	if not base or not view then
		return nil
	elseif name == "Hen" then
		return base + henAt + Vector3.yAxis * 6
	elseif name == "Mug" and view.mug == "Floor" and view.mugAt then
		return base + view.mugAt + Vector3.yAxis
	end
	return base + Course.anchor(name) + Vector3.yAxis * (if name == "Pad" then 2 else 1)
end

function SceneController.Sound(name: string, at: Vector3?, volume: number)
	if RunService:IsStudio() or Published.Sounds[name] then
		if at then
			Sfx.at(at, name, volume, 70)
		else
			Sfx.play(name, volume)
		end
	end
end

function SceneController.Start()
	Evening.light()
	Wire.follow(function(view, before)
		if not origin then
			build(view.origin)
		end
		local word = view.word or "CHICKEN"
		if sign and signBack then
			sign.Text, signBack.Text = word, word
		end
		if before and origin then
			if view.room > before.room then
				SceneController.Sound("PassageWhoosh", nil, 0.3)
			end
			if before.hen == "Yard" and view.hen == "Arms" then
				SceneController.Sound("ChickenCaught", nil, 0.5)
			end
			if before.mug ~= "Floor" and view.mug == "Floor" and view.mugAt then
				SceneController.Sound("LootThud", origin + view.mugAt, 0.6)
			end
		end
	end)
	Wire.hear(function(what)
		if what == "Bump" or what == "Spot" then
			biting = 0.6
			if what == "Bump" and origin then
				SceneController.Sound("ClownHonk", origin + toyAt, 0.6)
			end
		end
	end)
	RunService.PreRender:Connect(draw)
end

return SceneController
