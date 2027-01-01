--!strict
-- What Candyland looks like: the chocolate that flows, jellies that wobble, the turning wheel, the fountain, candle flames, chocolate
-- feet and the sign of the sugar rush. It moves only your own body, and only as the server says in your attributes. Reduced effects:
-- nothing wobbles, nothing flows, nothing drips.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Client = script.Parent.Parent
local Art = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Art"))
local Candy = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Candy"))
local Drift = require(Client:WaitForChild("Drift"))
local Kit = require(Client:WaitForChild("Kit"))
local Props = require(Client:WaitForChild("Props"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Ui = require(Client:WaitForChild("Ui"))

local NEAR = 150 -- studs. nothing further away is moved
local CHOCOLATE = Color3.fromHex("5A2F1C")
local FLAME = Color3.fromHex("FFB347")

local CandyController = {}

local player = Players.LocalPlayer
local map: Instance?
local made: { Instance } = {} -- everything of this map that is only on this client
local flows: { { layer: Texture, from: number, speed: number } } = {}
local drips: { { part: Part, at: Vector3, phase: number } } = {}
local jellies: { [Instance]: { { part: BasePart, at: CFrame, size: Vector3 } } } = {}
local wheel: { core: CFrame, parts: { { part: BasePart, at: CFrame } } }? = nil
local flames: { [BasePart]: Part } = {}
local feet: { [Player]: { Instance } } = {}
local sign: TextLabel?
local gui: ScreenGui?
local glide = 0

local function thin(size: Vector3, color: Color3, clear: number): Part
	local part = Props.plain(size, color)
	part.Transparency, part.Parent = clear, workspace
	table.insert(made, part)
	return part
end

local function leave()
	for _, item in made do
		item:Destroy()
	end
	for _, list in feet do
		for _, item in list do
			item:Destroy()
		end
	end
	table.clear(made)
	table.clear(flows)
	table.clear(drips)
	table.clear(jellies)
	table.clear(flames)
	table.clear(feet)
	wheel, map = nil, nil
	if gui then
		Kit.show(gui, false)
	end
end

local function river(part: BasePart)
	if part:FindFirstChildOfClass("Texture") then -- it streamed out and came back
		return
	end
	local layer = Instance.new("Texture")
	local pool = (part :: Part).Shape == Enum.PartType.Cylinder -- it lies on its side and does not run anywhere
	layer.Texture, layer.Face, layer.StudsPerTileU, layer.StudsPerTileV, layer.Parent = Art.of("PlaceSurfaceChocolate.png"), if pool then Enum.NormalId.Right else Enum.NormalId.Top, 36, 36, part
	table.insert(made, layer)
	if pool then
		return
	end
	table.insert(flows, { layer = layer, from = part.Size.Z / 2, speed = Candy.Speed }) -- as fast as it carries you. Its front points down the river, and a larger offset moves the picture to the back.
end

local function fountain(core: BasePart)
	for i = 1, 6 do
		local turn = i / 6 * math.pi * 2
		table.insert(drips, { part = thin(Vector3.new(0.45, 0.7, 0.45), CHOCOLATE, 0.1), at = core.Position + Vector3.new(math.sin(turn) * 3.1, 7, math.cos(turn) * 3.1), phase = i / 6 })
	end
end

local function look(item: Instance)
	if item:IsA("BasePart") and item.Name == "LiquoriceWheel" and item.Parent then
		local parts = {}
		for _, part in item.Parent:GetDescendants() do
			if part:IsA("BasePart") then
				table.insert(parts, { part = part, at = item.CFrame:ToObjectSpace(part.CFrame) })
			end
		end
		wheel = { core = item.CFrame, parts = parts }
	elseif item:IsA("BasePart") and item.Name == "ChocolateFountain" then
		fountain(item)
	end
end

local function jelly(home: Instance)
	local list = {}
	for _, part in home:GetDescendants() do
		if part:IsA("BasePart") then
			table.insert(list, { part = part, at = part.CFrame, size = part.Size })
		end
	end
	jellies[home] = list
end

local function candle(part: Instance)
	if part:IsA("BasePart") then
		local flame = thin(Vector3.new(0.5, 0.9, 0.5), FLAME, 0.1)
		flame.Material, flame.Shape, flame.CFrame = Enum.Material.Neon, Enum.PartType.Ball, part.CFrame * CFrame.new(0, part.Size.Y / 2 + 0.5, 0)
		flames[part] = flame
	end
end

local function enter(new: Instance)
	if new.Name ~= "ContractMap" or new == map then
		return
	end
	leave()
	task.wait(1) -- its parts arrive after it
	if new.Parent ~= workspace or new:GetAttribute("Place") ~= "Candyland" then
		return
	end
	map = new
	for _, item in new:GetDescendants() do
		look(item)
	end
	for _, item in CollectionService:GetTagged("CandyRiver") do
		if item:IsA("BasePart") then
			river(item)
		end
	end
	for _, item in CollectionService:GetTagged("CandyJelly") do
		jelly(item)
	end
	for _, item in CollectionService:GetTagged("CandyCandle") do
		candle(item)
	end
end

-- Two brown lumps on the feet of whoever has just climbed out of the river.
local function chocolate(who: Player, on: boolean)
	local character = who.Character
	if on and not feet[who] and character then
		local list = {}
		for _, names in { { "LeftFoot", "Left Leg" }, { "RightFoot", "Right Leg" } } do
			local foot = character:FindFirstChild(names[1]) or character:FindFirstChild(names[2])
			if foot and foot:IsA("BasePart") then
				local lump = Props.plain(Vector3.new(foot.Size.X + 0.2, 0.55, foot.Size.Z + 0.3), CHOCOLATE)
				lump.Anchored, lump.Massless = false, true
				lump.CFrame = foot.CFrame * CFrame.new(0, 0.2 - foot.Size.Y / 2, 0)
				local weld = Instance.new("WeldConstraint")
				weld.Part0, weld.Part1, weld.Parent = foot, lump, lump
				lump.Parent = character
				table.insert(list, lump)
			end
		end
		feet[who] = list
	elseif not on and feet[who] then
		for _, item in feet[who] do
			item:Destroy()
		end
		feet[who] = nil
	end
end

local function throw(high: number, way: Vector3?)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not humanoid or not root or root.Anchored then
		return
	end
	humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	local flat = way or root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
	root.AssemblyLinearVelocity = Vector3.new(flat.X, Candy.launch(workspace.Gravity, high), flat.Z)
	Sfx.play("TurtlePop", 0.6, 1)
end

local function mine()
	player:GetAttributeChangedSignal("Bounce"):Connect(function()
		if player:GetAttribute("Bounce") then
			throw((player:GetAttribute("BounceHigh") :: number?) or Candy.High, player:GetAttribute("BounceWay") :: Vector3?)
		end
	end)
	player:GetAttributeChangedSignal("Geyser"):Connect(function()
		if player:GetAttribute("Geyser") then
			throw(Candy.Spring.high, nil)
			glide = os.clock() + Candy.Spring.glide
		end
	end)
end

-- Who swims goes underneath the bridges. Only for this player: whoever crosses above still stands on them.
local passing = false
local function under(on: boolean)
	if not on and not passing then
		return
	end
	passing = on
	for _, home in CollectionService:GetTagged("CandyBridge") do
		for _, part in home:GetDescendants() do
			if part:IsA("BasePart") and (part.Name == "Deck" or part.Name == "Rail") then
				part.CanCollide = not on and not home:GetAttribute("Broken")
			end
		end
	end
end

-- Before physics: the river carries you, and after the lemonade you glide where you look.
local function move(dt: number)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not humanoid or not root or root.Anchored then
		return
	end
	local current = player:GetAttribute("Current") :: Vector3?
	under(current ~= nil)
	if current then
		Drift.push(root, current, dt)
	elseif os.clock() < glide and humanoid.FloorMaterial == Enum.Material.Air then
		local ahead = (workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1))
		if ahead.Magnitude > 0.1 and root.AssemblyLinearVelocity.Y < 0 then
			local way = ahead.Unit * 20
			root.AssemblyLinearVelocity = Vector3.new(way.X, math.max(root.AssemblyLinearVelocity.Y, -9), way.Z)
		end
	end
end

local function frame(_: number)
	local t, clock = os.clock(), workspace:GetServerTimeNow()
	for _, who in Players:GetPlayers() do
		chocolate(who, map ~= nil and ((who:GetAttribute("Choco") :: number?) or 0) > clock)
	end
	if not map then
		return
	end
	local calm = Ui.calm()
	local eye = workspace.CurrentCamera.CFrame.Position
	for _, one in if calm then {} else flows do
		one.layer.OffsetStudsV = (one.from - t * one.speed) % one.layer.StudsPerTileV
	end
	for _, one in drips do
		local share = if calm then 0.5 else (t * 0.9 + one.phase) % 1
		one.part.CFrame = CFrame.new(one.at - Vector3.yAxis * share * 5)
		one.part.Transparency = if calm then 0.3 else share * 0.7
	end
	for home, list in jellies do
		local at = home:GetAttribute("At") :: Vector3?
		if not at or (at - eye).Magnitude > NEAR then
			continue
		end
		local flat = ((home:GetAttribute("Flat") :: number?) or 0) > clock
		local swell = if calm then 0 else math.sin(t * 3 + at.X) * 0.05
		local tall, wide = if flat then 0.2 else 1 + swell, if flat then 1.25 else 1 - swell / 2
		for _, one in list do
			local up = one.at.Position.Y - at.Y
			local lying = one.at.UpVector.Y > 0.5 -- the round steps lie on their side
			one.part.Size = if lying then Vector3.new(one.size.X * wide, one.size.Y * tall, one.size.Z * wide) else Vector3.new(one.size.X * tall, one.size.Y * wide, one.size.Z * wide)
			one.part.CFrame = one.at.Rotation + Vector3.new(one.at.Position.X, at.Y + up * tall, one.at.Position.Z)
		end
	end
	local turning = wheel
	if turning and not calm and (turning.core.Position - eye).Magnitude < NEAR * 2 then
		local spin = turning.core * CFrame.Angles(0, 0, t * 0.4)
		for _, one in turning.parts do
			one.part.CFrame = spin * one.at
		end
	end
	for part, flame in flames do
		flame.Transparency = if part.Parent == nil or part:GetAttribute("Out") then 1 else 0.1
		if not calm then
			flame.Size = Vector3.new(0.5, 0.9 + math.sin(t * 11 + part.Position.X) * 0.15, 0.5)
		end
	end
	local rush, crash = ((player:GetAttribute("Rush") :: number?) or 0) - clock, ((player:GetAttribute("Crash") :: number?) or 0) - clock
	if gui and sign then
		Kit.show(gui, crash > 0)
		if crash > 0 then
			sign.Text = if rush > 0 then `SUGAR RUSH {math.ceil(rush)}` else `SUGAR CRASH {math.ceil(crash)}`
			sign.TextColor3 = if rush > 0 then Kit.MINT else Kit.YELLOW
		end
	end
end

function CandyController.Start()
	local screen = Instance.new("ScreenGui")
	screen.Name, screen.ResetOnSpawn, screen.Enabled, screen.DisplayOrder = "Sugar", false, false, 4
	local label = Instance.new("TextLabel")
	label.AnchorPoint, label.Position, label.Size = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0.17), UDim2.fromOffset(230, 30)
	label.BackgroundTransparency, label.TextScaled, label.Font = 1, true, Enum.Font.GothamBlack
	local edge = Instance.new("UIStroke")
	edge.Thickness, edge.Parent = 2, label
	label.Parent = screen
	screen.Parent = player:WaitForChild("PlayerGui")
	gui, sign = screen, label
	mine()
	workspace.ChildAdded:Connect(function(new)
		enter(new)
	end)
	workspace.ChildRemoved:Connect(function(old)
		if old == map then
			leave()
		end
	end)
	CollectionService:GetInstanceAddedSignal("CandyCandle"):Connect(function(part)
		if map then
			candle(part)
		end
	end)
	RunService.RenderStepped:Connect(frame)
	RunService.PreSimulation:Connect(move)
	local now = workspace:FindFirstChild("ContractMap")
	if now then
		enter(now)
	end
end

return CandyController
