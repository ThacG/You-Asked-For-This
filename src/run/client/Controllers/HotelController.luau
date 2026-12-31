--!strict
-- What the hotel looks like: the gates of the lift and its dial, the pictures on the keys and doors, the keys you carry, the pillow and the
-- good piano. Only looks and sounds: where the lift goes, who has a key and what is behind a door is the server's, see HotelActs.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Client = script.Parent.Parent
local Hotel = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Hotel"))
local Kit = require(Client:WaitForChild("Kit"))
local Props = require(Client:WaitForChild("Props"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Ui = require(Client:WaitForChild("Ui"))

local GOLD, INK, BRASS = Color3.fromHex("FFE9A8"), Color3.fromHex("16302E"), Color3.fromHex("B68A47")

local HotelController = {}

local map: Instance?
local made: { Instance } = {} -- everything of this map that is only on this client
local links: { RBXScriptConnection } = {}
local gates: { [number]: { part: BasePart, shut: CFrame, up: number, look: Props.Prop? } } = {}
local hands: { { hand: BasePart?, look: Props.Prop?, pivot: CFrame, angle: number } } = {}
local keys: { [BasePart]: { at: CFrame, gui: { SurfaceGui } } } = {}
local looks: { Props.Prop } = {} -- the models of the doors, they are no Instances
local lift: Instance?
local mode, hum, note = "Open", 0, 0
local held: ScreenGui?

local function keep<T>(item: T): T
	table.insert(made, item :: any)
	return item
end

local function model(name: string): Props.Prop?
	if not Props.has(name) then
		return nil
	end
	local made = Props.make(name, 1, BRASS)
	table.insert(looks, made)
	return made
end

local function follow(signal: RBXScriptSignal, act: (...any) -> ())
	table.insert(links, signal:Connect(act))
end

-- The picture of a mark: white shapes, so it reads without colour.
local function picture(on: GuiObject, mark: string)
	for _, one in Hotel.Pictures[mark] or {} do
		local shape = Instance.new("Frame")
		shape.AnchorPoint, shape.Position, shape.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(one[1], one[2]), UDim2.fromScale(one[3], one[4])
		shape.BackgroundColor3, shape.BorderSizePixel, shape.Rotation, shape.Parent = GOLD, 0, one[6], on
		if one[5] == 1 then
			local round = Instance.new("UICorner")
			round.CornerRadius, round.Parent = UDim.new(1, 0), shape
		end
	end
end

local function square(parent: Instance, size: UDim2, at: UDim2): Frame
	local plate = Instance.new("Frame")
	plate.Size, plate.Position, plate.AnchorPoint, plate.BackgroundColor3, plate.BorderSizePixel = size, at, Vector2.new(0.5, 0.5), INK, 0
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.Parent = plate
	plate.Parent = parent
	return plate
end

local function painted(part: BasePart, mark: string, high: number, wide: number?): { SurfaceGui }
	local list = {}
	for _, face in if part.Size.X >= part.Size.Z then { Enum.NormalId.Front, Enum.NormalId.Back } else { Enum.NormalId.Left, Enum.NormalId.Right } do
		local gui = keep(Instance.new("SurfaceGui"))
		gui.Face, gui.SizingMode, gui.PixelsPerStud, gui.LightInfluence, gui.Adornee = face, Enum.SurfaceGuiSizingMode.PixelsPerStud, 60, 0.4, part
		picture(square(gui, UDim2.fromScale(wide or 0.9, wide or 0.9), UDim2.fromScale(0.5, high)), mark)
		gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
		table.insert(list, gui)
	end
	return list
end

local function gate(part: Instance)
	if part:IsA("BasePart") and map and part:IsDescendantOf(map) then
		gates[part:GetAttribute("Door") :: number] = { part = part, shut = part.CFrame, up = 0, look = model("LiftGate") }
	end
end

-- The dial: a mark for every door with as many dots as over the door, and a hand. It shows where the lift goes, once the gate is shut.
local function angle(door: number): number
	return if door == 0 then -1.55 else math.rad(60) - (door - 1) * math.rad(40)
end

local function dial(part: Instance)
	if not (part:IsA("BasePart") and map and part:IsDescendantOf(map)) then
		return
	end
	local look = model("LiftHand") -- the fan of the real lift is wider
	local pivot, reach = if look then part.CFrame else part.CFrame * CFrame.new(0, -0.9, 0.25), if look then 2.9 else 2
	for door = 1, 4 do
		for dot = 1, door do
			local one = keep(Instance.new("Part"))
			one.Size, one.Color, one.Material, one.Anchored, one.CanCollide, one.CanQuery, one.CastShadow = Vector3.new(0.16, 0.16, 0.1), if look then INK else GOLD, if look then Enum.Material.SmoothPlastic else Enum.Material.Neon, true, false, false, false
			one.CFrame = pivot * CFrame.Angles(0, 0, angle(door) - (dot - (door + 1) / 2) * 0.09) * CFrame.new(0, reach, 0)
			one.Parent = workspace
		end
	end
	if look then
		table.insert(hands, { look = look, pivot = pivot, angle = angle(1) })
		return
	end
	local hand = keep(Instance.new("Part"))
	hand.Size, hand.Color, hand.Material, hand.Anchored, hand.CanCollide, hand.CanQuery, hand.CastShadow = Vector3.new(0.18, 1.8, 0.12), BRASS, Enum.Material.Metal, true, false, false, false
	hand.CFrame = pivot * CFrame.new(0, 0.9, 0)
	hand.Parent = workspace
	table.insert(hands, { hand = hand, pivot = pivot, angle = angle(1) })
end

local function key(part: Instance)
	if part:IsA("BasePart") and map and part:IsDescendantOf(map) then
		keys[part] = { at = part.CFrame, gui = painted(part, part:GetAttribute("Mark") :: string, 0.5) }
		follow(part:GetPropertyChangedSignal("CFrame"), function()
			local one = keys[part]
			if one and (part.Position - one.at.Position).Magnitude > 0.5 then
				one.at = part.CFrame -- it was dropped somewhere else
			end
		end)
	end
end

local function leaf(part: Instance)
	if not (part:IsA("BasePart") and map and part:IsDescendantOf(map)) then
		return
	end
	local shut = part.CFrame
	local look = model("GuestLeaf")
	painted(part, part:GetAttribute("Mark") :: string, if look then 0.3 else 0.35, if look then 0.42 else nil)
	if look then
		local way = shut:ToObjectSpace(CFrame.lookAlong(shut.Position, -(part:GetAttribute("Out") :: Vector3)))
		Props.put(look, shut * way)
		follow(part:GetPropertyChangedSignal("CFrame"), function()
			Props.put(look, part.CFrame * way)
		end)
		follow(part.AncestryChanged, function()
			if not part:IsDescendantOf(workspace) then -- something broke the door
				Props.put(look, nil)
			end
		end)
	end
	follow(part:GetAttributeChangedSignal("Open"), function()
		local wide = math.max(part.Size.X, part.Size.Z)
		local along = if part.Size.X >= part.Size.Z then Vector3.xAxis else Vector3.zAxis
		local hinge = shut * CFrame.new(-along * wide / 2)
		local goal = hinge * CFrame.Angles(0, math.rad(100), 0) * CFrame.new(along * wide / 2)
		if Ui.calm() then
			part.CFrame = goal
		else
			TweenService:Create(part, TweenInfo.new(0.5, Enum.EasingStyle.Quad), { CFrame = goal }):Play()
		end
		Sfx.at(shut.Position, "LockerDoor", 0.8, 60, 0.8)
	end)
	follow(part:GetAttributeChangedSignal("Knocked"), function()
		Sfx.at(shut.Position, "SmashWood", 0.3, 40, 1.6)
		local cough = part:GetAttribute("Knocked") == "KnockCough"
		if cough then
			task.delay(0.6, function()
				Sfx.at(shut.Position, "ProblemYawn", 0.8, 45, 1.5)
			end)
		end
	end)
	follow(part:GetAttributeChangedSignal("Pillow"), function()
		local out = part:GetAttribute("Out") :: Vector3
		local pillow = keep(Instance.new("Part"))
		pillow.Size, pillow.Color, pillow.Material, pillow.Anchored, pillow.CanCollide, pillow.CanQuery = Vector3.new(2.6, 1.8, 0.9), Color3.fromHex("F4EFE2"), Enum.Material.SmoothPlastic, true, false, false
		local round = Instance.new("SpecialMesh")
		round.MeshType, round.Scale, round.Parent = Enum.MeshType.Sphere, Vector3.new(1.2, 1.2, 1), pillow
		pillow.CFrame = CFrame.lookAlong(shut.Position, out)
		pillow.Parent = workspace
		TweenService:Create(pillow, TweenInfo.new(0.25), { CFrame = pillow.CFrame + out * 4 }):Play()
		task.delay(0.25, function()
			if pillow.Parent then
				TweenService:Create(pillow, TweenInfo.new(0.5, Enum.EasingStyle.Bounce), { CFrame = (pillow.CFrame - Vector3.yAxis * 3.5) * CFrame.Angles(math.pi / 2, 0, 0.4) }):Play()
			end
		end)
		Sfx.at(shut.Position, "LootThud", 0.9, 60, 1.4)
	end)
end

-- The pictures of the keys in your pocket, small and out of the way of thumbs.
local function pockets()
	if held then
		held:Destroy()
		held = nil
	end
	local marks = Players.LocalPlayer:GetAttribute("HotelKeys") :: string?
	if not marks or not map then
		return
	end
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn = "HotelKeys", false
	local row = Instance.new("Frame")
	row.AnchorPoint, row.Position, row.Size, row.BackgroundTransparency = Vector2.new(1, 0), UDim2.new(1, -12, 0.3, 0), UDim2.new(0, 260, 0, 44), 1
	local list = Instance.new("UIListLayout")
	list.FillDirection, list.HorizontalAlignment, list.Padding, list.Parent = Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, UDim.new(0, 6), row
	for _, mark in string.split(marks, ",") do
		local plate = square(row, UDim2.fromOffset(44, 44), UDim2.fromScale(0, 0))
		local edge = Instance.new("UIStroke")
		edge.Color, edge.Thickness, edge.Parent = Kit.YELLOW, 2, plate
		picture(plate, mark)
	end
	row.Parent = gui
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	held = gui
end

local function changed()
	local folder = lift
	if not folder then
		return
	end
	local now, at = folder:GetAttribute("Mode") :: string?, folder:GetAttribute("At") :: number?
	local one = at and gates[at]
	if now and now ~= mode then
		if one and now == "Shutting" then
			Sfx.at(one.shut.Position, "LockerDoor", 0.7, 60, 0.6)
		elseif one and now == "Open" and mode == "Riding" then
			Sfx.at(one.shut.Position, "CallBell", 1, 90, 1.5)
		end
		mode = now
	end
end

local function leave()
	map, lift, mode = nil, nil, "Open"
	for _, link in links do
		link:Disconnect()
	end
	for _, item in made do
		item:Destroy()
	end
	for _, look in looks do
		Props.drop(look)
	end
	table.clear(looks)
	table.clear(links)
	table.clear(made)
	table.clear(gates)
	table.clear(hands)
	table.clear(keys)
	pockets()
end

local TAGS = { HotelGate = gate, HotelDial = dial, HotelKey = key, HotelLeaf = leaf, HotelLift = function(folder: Instance)
	if map and folder:IsDescendantOf(map) then
		lift = folder
		follow(folder:GetAttributeChangedSignal("Mode"), changed)
		changed()
	end
end } :: { [string]: (Instance) -> () }

local function enter(folder: Instance)
	if folder.Name ~= "ContractMap" or folder:GetAttribute("Place") ~= "Hotel" then
		return
	end
	leave()
	map = folder
	for tag, take in TAGS do
		follow(CollectionService:GetInstanceAddedSignal(tag), take)
		for _, item in CollectionService:GetTagged(tag) do
			take(item)
		end
	end
	pockets()
end

local function frame(dt: number)
	if not map then
		return
	end
	local folder, calm = lift, Ui.calm()
	local at = folder and (folder:GetAttribute("At") :: number?) or 1
	local goal = folder and (folder:GetAttribute("Goal") :: number?) or -1
	local shown = angle(if goal and goal >= 0 then goal else at or 1)
	for _, one in hands do
		one.angle += (shown - one.angle) * math.min(1, dt * (if calm then 20 else 1.6))
		if one.look then
			Props.put(one.look, one.pivot * CFrame.Angles(0, 0, one.angle - math.pi / 2)) -- its hand lies on its side
		elseif one.hand then
			one.hand.CFrame = one.pivot * CFrame.Angles(0, 0, one.angle) * CFrame.new(0, 0.9, 0)
		end
	end
	for _, one in gates do
		one.up += ((if one.part:GetAttribute("Open") then 8.6 else 0) - one.up) * math.min(1, dt * 5)
		one.part.CFrame = one.shut + Vector3.yAxis * one.up
		if one.look then
			Props.put(one.look, one.part.CFrame)
		end
	end
	local t = os.clock()
	for part, one in keys do
		local there = part.Transparency < 0.5
		part.CFrame = one.at * CFrame.Angles(0, if calm then 0 else t % (math.pi * 2), 0)
		for _, gui in one.gui do
			gui.Enabled = there
		end
	end
	-- Terrible music for whoever rides.
	local character = Players.LocalPlayer.Character
	local here = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if mode == "Riding" and here and t >= hum then
		for _, one in gates do
			if (here.Position - one.shut.Position).Magnitude < 14 then
				note += 1
				hum = t + 0.45
				Sfx.play("CoinJingle", 0.25, ({ 0.7, 0.88, 1.05, 0.79, 0.94 })[note % 5 + 1])
				break
			end
		end
	end
	-- And the good piano, for everybody near it.
	if t >= hum then
		for _, part in CollectionService:GetTagged("Find") do
			if part:IsA("BasePart") and (part:GetAttribute("Playing") or 0) > workspace:GetServerTimeNow() then
				note += 1
				hum = t + 0.3
				Sfx.at(part.Position, "CoinJingle", 0.6, 70, ({ 1, 1.25, 1.5, 1.12, 1.33, 1.68 })[note % 6 + 1])
			end
		end
	end
end

function HotelController.Start()
	local now = workspace:FindFirstChild("ContractMap")
	if now then
		enter(now)
	end
	workspace.ChildAdded:Connect(enter)
	workspace.ChildRemoved:Connect(function(old)
		if old == map then
			leave()
		end
	end)
	Players.LocalPlayer:GetAttributeChangedSignal("HotelKeys"):Connect(pockets)
	RunService.RenderStepped:Connect(frame)
end

return HotelController
