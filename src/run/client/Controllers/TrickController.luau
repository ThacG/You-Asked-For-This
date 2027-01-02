--!strict
-- How the tricks of a target look and sound: ice, peels and melted ice cream on the floor, a flash, a flush, steam, stolen loot, voices
-- from the wrong corner. What they do is decided in TrickService.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local CollectionService = game:GetService("CollectionService")
local Client = script.Parent.Parent
local Fx = require(Client:WaitForChild("Fx"))
local Lifting = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Lifting"))
local LootArt = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("LootArt"))
local RunConfig = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunConfig"))
local RunText = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunText"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Tricks = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Tricks"))
local Settings = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Settings"))
local Ui = require(script.Parent.Parent:WaitForChild("Ui"))
local Sticker = require(script.Parent.Parent:WaitForChild("Sticker"))

local TrickController = {}

local ICE, WATER, CREAM, SKIN = Color3.fromHex("BFEFFF"), Color3.fromHex("6FB9DE"), Color3.fromHex("F9B8CC"), Color3.fromHex("FFE14A")
local spots: { [BasePart]: boolean } = {} -- everything that lies about right now
local white: Frame?

local function plain(on: Instance, size: Vector3, at: CFrame, color: Color3, shape: Enum.PartType?): Part
	local part = Instance.new("Part")
	part.Name, part.Size, part.CFrame, part.Color, part.Material = "MessArt", size, at, color, Enum.Material.SmoothPlastic
	part.Shape = shape or Enum.PartType.Block
	part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
	part.Parent = on
	return part
end

local function disc(on: Instance, at: Vector3, radius: number, high: number, color: Color3, clear: number?): Part
	local part = plain(on, Vector3.new(high, radius * 2, radius * 2), CFrame.new(at + Vector3.yAxis * high / 2) * CFrame.Angles(0, 0, math.pi / 2), color, Enum.PartType.Cylinder)
	part.Transparency = clear or 0
	return part
end

-- Everything here is a child of the server's part, so it goes when that goes.
local looks: { [string]: (BasePart, number) -> () } = {}

function looks.Ice(zone, radius)
	local at = zone.Position
	disc(zone, at, radius, 0.08, Color3.new(1, 1, 1), 0.25)
	disc(zone, at, radius * 0.9, 0.12, ICE, 0.2).Reflectance = 0.25
	for i = 1, 3 do -- scratches from its belly
		local turn = at.X * 3 + i * 1.1
		plain(zone, Vector3.new(0.07, 0.02, radius * (0.6 + i % 2 * 0.3)), CFrame.new(at + Vector3.new(math.sin(turn) * radius * 0.35, 0.13, math.cos(turn) * radius * 0.35)) * CFrame.Angles(0, turn * 1.7, 0), Color3.new(1, 1, 1))
	end
end

-- Spilt water: the puddle of the fire drill, never twice the same way round, which runs out over the floor
function looks.Water(zone, radius)
	local at = zone.Position
	local set = ReplicatedStorage:FindFirstChild("GearPieces")
	local ready = if set then set:FindFirstChild("GearDrillPuddle") else nil
	if ready and ready:IsA("BasePart") then
		local part = ready:Clone()
		local k = radius * 2 / math.max(ready.Size.X, ready.Size.Z)
		local full = Vector3.new(ready.Size.X * k, math.min(ready.Size.Y, 0.16), ready.Size.Z * k)
		part.Name, part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = "MessArt", true, false, false, false, false
		part.Transparency, part.Reflectance = 0.3, 0.12
		part.Size, part.CFrame = full * Vector3.new(0.35, 1, 0.35), CFrame.new(at + Vector3.yAxis * 0.05) * CFrame.Angles(0, at.X * 3 + at.Z, 0)
		part.Parent = zone
		TweenService:Create(part, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = full }):Play()
		return
	end
	disc(zone, at, radius * 0.8, 0.07, WATER, 0.25)
	for i = 1, 6 do
		local turn, far = i * 1.05 + at.X, radius * (0.6 + i % 3 * 0.12)
		disc(zone, at + Vector3.new(math.sin(turn) * far, 0, math.cos(turn) * far), radius * (0.2 + i % 2 * 0.1), 0.06 + i * 0.002, WATER, 0.25)
	end
end

function looks.Goo(zone, radius)
	local at = zone.Position
	disc(zone, at, radius * 0.86, 0.12, CREAM)
	for i = 1, 6 do
		local turn, far = i * 1.05 + at.X, radius * (0.62 + i % 3 * 0.1)
		disc(zone, at + Vector3.new(math.sin(turn) * far, 0, math.cos(turn) * far), radius * (0.24 + i % 2 * 0.1), 0.11 + i * 0.004, CREAM)
	end
	disc(zone, at + Vector3.new(radius * 0.2, 0, -radius * 0.15), radius * 0.4, 0.17, Color3.fromHex("FFE3EA"))
end

function looks.Rainbow(zone, radius) -- the unicorn's trail, which shines in the dark
	local at = zone.Position
	for i, colour in { "F0455A", "F5882A", "FFC933", "6FD97A", "3D7BD9", "7A4BC0" } do
		local stripe = plain(zone, Vector3.new(0.3, 0.05, radius * 1.6), CFrame.new(at + Vector3.new((i - 3.5) * 0.3, 0.08, 0)), Color3.fromHex(colour))
		stripe.Material = Enum.Material.Neon
	end
end

function looks.Peel(zone)
	local at = CFrame.new(zone.Position) * CFrame.Angles(0, zone.Position.X * 7, 0)
	for i = 1, 4 do -- four flaps and the stalk
		local flap = at * CFrame.Angles(0, i * math.pi / 2, 0)
		plain(zone, Vector3.new(0.5, 0.12, 0.8), flap * CFrame.new(0, 0.42, -0.42) * CFrame.Angles(-0.65, 0, 0), SKIN)
		plain(zone, Vector3.new(0.42, 0.1, 0.75), flap * CFrame.new(0, 0.1, -1.05) * CFrame.Angles(-0.12, 0, 0), SKIN)
		plain(zone, Vector3.new(0.3, 0.05, 1), flap * CFrame.new(0, 0.2, -0.8) * CFrame.Angles(-0.4, 0, 0), Color3.fromHex("FFF6CF"))
	end
	plain(zone, Vector3.new(0.3, 0.6, 0.3), at * CFrame.new(0, 0.9, 0) * CFrame.Angles(0, 0, 0.2), Color3.fromHex("8A5A33"))
end

function looks.Echo(zone) -- a duck that is not there
	Sfx.at(zone.Position + Vector3.yAxis * 2, "DuckQuack", 0.85, 120)
	local stand, bubble = Instance.new("Attachment"), Instance.new("BillboardGui")
	stand.Position, stand.Parent = Vector3.new(0, 3.5, 0), zone
	bubble.Size, bubble.LightInfluence, bubble.MaxDistance, bubble.Adornee = UDim2.fromScale(9, 1.7), 0, RunConfig.LabelReach.Speech, stand
	local words, corner = Instance.new("TextLabel"), Instance.new("UICorner")
	local lines = RunText.Pets.Duck.Talk
	words.Size, words.TextScaled, words.Text = UDim2.fromScale(1, 1), true, lines[math.random(#lines)]
	words.BackgroundColor3, words.TextColor3 = Color3.fromHex("FFF4D3"), Color3.fromHex("202440")
	words.FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold)
	corner.CornerRadius, corner.Parent = UDim.new(0.3, 0), words
	words.Parent, bubble.Parent = bubble, zone
	Sticker.bubble(words)
end

function looks.Puff(zone)
	Fx.Step(zone.Position, 0.6)
	Sfx.at(zone.Position + Vector3.yAxis, "ProblemSwap", 0.45, 60, 1.6)
end

local function lie(zone: BasePart)
	local kind = zone:GetAttribute("Kind") or (zone:GetAttributeChangedSignal("Kind"):Wait() and zone:GetAttribute("Kind"))
	if type(kind) == "string" and looks[kind] and zone.Parent then
		looks[kind](zone, zone:GetAttribute("Radius") :: number)
		spots[zone] = true
	end
end

-- Is somebody at this place standing on something of this kind?
function TrickController.On(kind: string, at: Vector3): boolean
	for zone in spots do
		if zone:GetAttribute("Kind") == kind then
			local gap = at - zone.Position
			if math.abs(gap.Y) < 5 and gap.X * gap.X + gap.Z * gap.Z < (zone:GetAttribute("Radius") :: number) ^ 2 then
				return true
			end
		end
	end
	return false
end

function TrickController.Slips(at: Vector3): boolean -- nobody can stop here
	return TrickController.On("Ice", at) or TrickController.On("Water", at)
end

-- Only whoever looks at it. A soft white that fades, never a strobe, and much weaker with reduced motion.
local function flash(body: BasePart)
	Fx.Sparkle(body.Position)
	Sfx.at(body.Position, "SurpriseChime", 0.8, 110, 1.7)
	local camera = workspace.CurrentCamera
	local way = body.Position - camera.CFrame.Position
	local character = Players.LocalPlayer.Character
	local root = character and character.PrimaryPart
	if Settings.of(Players.LocalPlayer, "NoFlash") or not root or (root.Position - body.Position).Magnitude > Tricks.List.Diamond.near * 1.4 or way.Unit:Dot(camera.CFrame.LookVector) < 0.72 then
		return
	end
	local rules = RaycastParams.new()
	rules.FilterDescendantsInstances, rules.FilterType = { character :: Instance }, Enum.RaycastFilterType.Exclude
	if workspace:Raycast(camera.CFrame.Position, way, rules) then
		return
	end
	local sheet = white
	if not sheet then
		local screen, new = Instance.new("ScreenGui"), Instance.new("Frame")
		screen.Name, screen.IgnoreGuiInset, screen.DisplayOrder, screen.ResetOnSpawn = "Flash", true, 40, false
		new.Size, new.BackgroundColor3, new.BorderSizePixel, new.Parent = UDim2.fromScale(1, 1), Color3.fromHex("EAFBFF"), 0, screen
		screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
		white, sheet = new, new
	end
	local cover = sheet :: Frame
	cover.BackgroundTransparency = 1
	TweenService:Create(cover, TweenInfo.new(0.18), { BackgroundTransparency = if Ui.calm() then 0.55 else 0.08 }):Play()
	task.delay(0.7, function()
		TweenService:Create(cover, TweenInfo.new(1.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 1 }):Play()
	end)
end

local function flush(body: BasePart)
	local floor = body.Position - Vector3.yAxis * body.Size.Y / 2
	local ring = disc(workspace, floor, 1.5, 0.35, Color3.fromHex("7FC8F2"), 0.25)
	local wide = Tricks.List.Toilet.near * 2 + 3
	TweenService:Create(ring, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = Vector3.new(0.35, wide, wide), Transparency = 1 }):Play()
	task.delay(0.6, ring.Destroy, ring)
	for i = 1, 6 do
		local turn = i * math.pi / 3
		Fx.Splash(floor + Vector3.new(math.sin(turn) * 4, 0.3, math.cos(turn) * 4))
	end
end

-- The target itself: what it stole, how hot it is, and its big moments.
local function follow(model: Model)
	local body = model:WaitForChild("Body", 10) :: BasePart?
	if not body then
		return
	end
	local stolen: BasePart?
	model:GetAttributeChangedSignal("Loot"):Connect(function()
		if stolen then
			stolen:Destroy()
			stolen = nil
		end
		local kind = model:GetAttribute("Loot")
		if type(kind) == "string" then
			local item = LootArt.make(kind)
			item.Parent, stolen = model, item
			task.spawn(function()
				while item.Parent and body.Parent do
					item.CFrame = body.CFrame * CFrame.new(0, body.Size.Y / 2 + 1.7 + LootArt.height(kind) / 2 + math.sin(os.clock() * 9) * 0.12, 0) * CFrame.Angles(0, 0, math.sin(os.clock() * 7) * 0.12)
					RunService.PreRender:Wait()
				end
				item:Destroy()
			end)
		end
	end)
	model:GetAttributeChangedSignal("Flash"):Connect(function()
		flash(body)
	end)
	model:GetAttributeChangedSignal("Flush"):Connect(function()
		flush(body)
	end)
	model:GetAttributeChangedSignal("Cheer"):Connect(function()
		Fx.Heal(body.Position)
	end)
	model:GetAttributeChangedSignal("Pop"):Connect(function() -- the balloon bursts where it was, not where the next one is
		local at = model:GetAttribute("PopAt") :: Vector3?
		if at then
			Fx.Sparkle(at)
			Fx.Step(at, 1)
			Sfx.at(at, "SmashCans", 1, 150, 2.4)
		end
	end)
	model:GetAttributeChangedSignal("Kick"):Connect(function()
		Fx.Step(body.Position - Vector3.yAxis * body.Size.Y / 2, 0.5)
		Sfx.at(body.Position, "SmashCans", 0.45, 80, 0.7)
	end)
	local glow: Part?
	model:GetAttributeChangedSignal("Lit"):Connect(function() -- the candle of the pumpkin, and how far its light keeps them out
		if glow then
			glow:Destroy()
			glow = nil
			Fx.Step(body.Position, 0.4)
		end
		if model:GetAttribute("Lit") then
			local ring = disc(model, body.Position, Tricks.List.Pumpkin.wide, 0.06, Color3.fromHex("FFB03A"), 0.72)
			local lamp = Instance.new("PointLight")
			lamp.Color, lamp.Range, lamp.Brightness, lamp.Shadows, lamp.Parent = Color3.fromHex("FFC933"), Tricks.List.Pumpkin.wide * 1.6, 1.6, false, ring
			glow = ring
			task.spawn(function()
				while ring.Parent and body.Parent do
					ring.CFrame = CFrame.new(body.Position - Vector3.yAxis * (body.Size.Y / 2 - 0.15)) * ring.CFrame.Rotation
					RunService.PreRender:Wait()
				end
				ring:Destroy()
			end)
		end
	end)
	model:GetAttributeChangedSignal("Note"):Connect(function()
		local note = (model:GetAttribute("Note") or 0) :: number
		Sfx.at(body.Position, "CoinJingle", if model:GetAttribute("Soft") then 0.2 else 0.85, if model:GetAttribute("Soft") then 40 else 130, ({ 1, 1.12, 1.26, 1.5, 1.33 })[note % 5 + 1])
		Fx.Step(body.Position + Vector3.yAxis * body.Size.Y / 2, 0.25)
	end)
	model:GetAttributeChangedSignal("Whistle"):Connect(function()
		Sfx.at(body.Position, "ProblemWhistle", 0.9, 130, 1.5)
		Fx.Step(body.Position + Vector3.yAxis * body.Size.Y / 2, 0.6)
	end)
	model:GetAttributeChangedSignal("Bump"):Connect(function()
		Sfx.at(body.Position, "SmashCans", 0.6, 90, 0.8)
		Fx.Step(body.Position, 0.5)
	end)
	for name, sound in { Honks = { "ClownHonk", 0.7, 90, 1.5 }, Cries = { "GooseHonk", 0.5, 90, 1.7 }, Cracks = { "SlimeSquish", 0.7, 60, 1.6 } } do
		model:GetAttributeChangedSignal(name):Connect(function()
			Sfx.at(body.Position, sound[1] :: string, sound[2] :: number, sound[3] :: number, sound[4] :: number)
		end)
	end
	local steam = 0
	model:GetAttributeChangedSignal("Heat"):Connect(function()
		local heat = model:GetAttribute("Heat") :: number?
		if heat and heat > 0.3 and os.clock() - steam > 0.75 - 0.5 * math.min(1, heat) then
			steam = os.clock()
			Fx.Hot(body.Position + Vector3.yAxis, heat)
		end
	end)
end

-- Furniture that a magnet pulls at: it shakes and leans that way on this screen only. Nothing moves far enough to shut anybody in.
local creeping: { [Instance]: { [BasePart]: CFrame } } = {}
local rattled = 0

local function still(home: Instance)
	for part, at in creeping[home] or {} do
		if part.Parent then
			part.CFrame = at
		end
	end
	creeping[home] = nil
end

local function shuffle()
	local clock = os.clock()
	for home, parts in creeping do
		local way = home:GetAttribute("Creep") :: Vector3?
		if not way or home:GetAttribute("Broken") then
			continue
		end
		local shake = if Ui.calm() then 0 else math.sin(clock * 34) * 0.07
		local by = way * (0.75 + 0.25 * math.sin(clock * 7)) + way:Cross(Vector3.yAxis) * shake
		local first: BasePart? = nil
		for part, at in parts do
			if part.Parent then
				part.CFrame, first = at + by, part
			end
		end
		if first and clock - rattled > 0.8 then
			rattled = clock
			Sfx.at(first.Position, "SmashCans", 0.2, 50, 1.8)
		end
	end
end

local function creep(home: Instance)
	local parts = {}
	for _, part in home:GetDescendants() do
		if part:IsA("BasePart") and part.Anchored then
			parts[part] = part.CFrame
		end
	end
	creeping[home] = parts
end

-- Whoever holds the balloon comes down slowly. Everybody owns their own character, so their own screen does it.
-- Whoever has the toy car in their arms is driven by it: fast, and only wide turns. Their own screen steers, as with the balloon.
local heading: Vector3? = nil
local function steer(dt: number)
	local player = Players.LocalPlayer
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not humanoid or player:GetAttribute("Carrying") ~= "ToyCar" then
		heading = nil
		return
	end
	local want = humanoid.MoveDirection
	if want.Magnitude < 0.1 then
		heading = nil
		return
	end
	local from = heading or want.Unit
	local turn = math.acos(math.clamp(from:Dot(want.Unit), -1, 1))
	local most = Tricks.List.ToyCar.turn * dt
	if turn > most then
		local side = if from:Cross(want).Y >= 0 then 1 else -1
		want = CFrame.Angles(0, side * most, 0):VectorToWorldSpace(from)
	end
	heading = want.Unit
	player:Move(heading :: Vector3, false)
end
RunService:BindToRenderStep("ToyCarSteer", Enum.RenderPriority.Input.Value + 1, steer)

local function float()
	local player = Players.LocalPlayer
	local root = player.Character and player.Character.PrimaryPart
	if root and (player:GetAttribute("Balloon") or player:GetAttribute("Glide") or player:GetAttribute("LootGlide")) then
		local speed = root.AssemblyLinearVelocity
		local slow = Lifting.fall(speed.Y)
		if slow ~= speed.Y then
			root.AssemblyLinearVelocity = Vector3.new(speed.X, slow, speed.Z)
		end
	end
end

function TrickController.Start()
	CollectionService:GetInstanceAddedSignal("Creeping"):Connect(creep)
	CollectionService:GetInstanceRemovedSignal("Creeping"):Connect(still)
	for _, home in CollectionService:GetTagged("Creeping") do
		creep(home)
	end
	RunService.PreRender:Connect(shuffle)
	RunService.PreSimulation:Connect(float)
	local function look(item: Instance)
		if item.Name == "Mess" and item:IsA("BasePart") then
			task.spawn(lie, item)
		elseif item:IsA("Model") and item:GetAttribute("Creature") and not item:GetAttribute("Hunter") then
			task.spawn(follow, item)
		end
	end
	local function map(folder: Instance)
		if folder.Name == "ContractMap" then
			for _, item in folder:GetChildren() do
				look(item)
			end
			folder.ChildAdded:Connect(look)
			folder.ChildRemoved:Connect(function(item)
				spots[item :: BasePart] = nil
				local body = if item:GetAttribute("Fake") then item:FindFirstChild("Body") :: BasePart? else nil
				if body then -- only crumbs
					Fx.Step(body.Position, 0.5)
					Sfx.at(body.Position, "SmashCans", 0.35, 50, 1.5)
				end
			end)
		end
	end
	workspace.ChildAdded:Connect(map)
	workspace.ChildRemoved:Connect(function(folder)
		if folder.Name == "ContractMap" then
			table.clear(spots)
			table.clear(creeping)
		end
	end)
	for _, item in workspace:GetChildren() do
		map(item)
	end
end

return TrickController
