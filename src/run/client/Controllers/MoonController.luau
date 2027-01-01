--!strict
-- What the moon looks and sounds like: the blue planet in the black sky, round helmets, the footprints, falling meteors and their craters,
-- red lamps before a shower and a world that is hardly heard outdoors. Also sends what the driver of the rover wants. Only looks and
-- input: the prints, the hits and the rover itself are the server's.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Client = script.Parent.Parent
local Art = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Art"))
local Props = require(Client:WaitForChild("Props"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Ui = require(Client:WaitForChild("Ui"))
local Moon = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Moon"))

local SEND = 1 / 15 -- seconds between two messages of the driver
local PRINT, DUST = Color3.fromHex("55545C"), Color3.fromHex("B6B5BC")
local SEA, LAND = Color3.fromHex("2E6FD8"), Color3.fromHex("4FA864")
local RED = Color3.fromHex("FF3B30")
local TOWARDS = Vector3.new(-0.35, 0.5, -0.8).Unit -- where the planet hangs
local FAR = 1600

local LocalPlayer = Players.LocalPlayer
local MoonController = {}

local map: Instance?
local links: { RBXScriptConnection } = {}
local things: { Instance } = {} -- everything this has made
local planet: Model?
local prints: { [string]: BasePart } = {}
local falling: { [Instance]: { shadow: BasePart, rock: BasePart, at: Vector3, since: number } } = {}
local lamps: { [Light]: Color3 } = {}
local helmets: { [Model]: BasePart } = {}
local steer: UnreliableRemoteEvent?
local controls: any
local sentAt, checked = 0, 0

local function make(size: Vector3, color: Color3, shape: Enum.PartType?, material: Enum.Material?): Part
	local part = Props.plain(size, color, shape)
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
	part.Material = material or Enum.Material.SmoothPlastic
	table.insert(things, part)
	return part
end

-- A flat disk, lying.
local function disk(at: Vector3, wide: number, color: Color3, clear: number): Part
	local part = make(Vector3.new(0.12, wide, wide), color, Enum.PartType.Cylinder)
	part.CFrame, part.Transparency = CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2), clear
	part.Parent = workspace
	return part
end

local function sky()
	local model = Instance.new("Model")
	model.Name = "BluePlanet"
	local ball = make(Vector3.one * 260, SEA, Enum.PartType.Ball, Enum.Material.Neon)
	ball.Transparency, ball.Parent = 0.1, model
	model.PrimaryPart = ball
	for _, spot in { { 0.5, 0.45, 0.74, 110 }, { -0.55, 0.1, 0.83, 90 }, { 0.1, -0.5, 0.86, 70 } } do
		local land = make(Vector3.one * spot[4], LAND, Enum.PartType.Ball, Enum.Material.Neon)
		land.CFrame, land.Parent = CFrame.new(Vector3.new(spot[1], spot[2], spot[3]).Unit * (132 - spot[4] / 2)), model
	end
	model.Parent = workspace
	table.insert(things, model)
	planet = model
end

local function print_(folder: Instance, name: string)
	local at = folder:GetAttribute(name)
	local part = prints[name]
	if typeof(at) ~= "Vector3" then
		if part then
			part:Destroy()
			prints[name] = nil
		end
		return
	end
	if not part then
		part = disk(at, 1.3, PRINT, 0.1)
		prints[name] = part
	end
	(part :: BasePart).CFrame = CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2)
end

local function meteor(mark: Instance)
	if not mark:IsA("Vector3Value") then
		return
	end
	local at = mark.Value
	local rock = make(Vector3.one * 2.4, Color3.fromHex("FF9A4A"), Enum.PartType.Ball, Enum.Material.Neon)
	rock.CFrame, rock.Parent = CFrame.new(at + Vector3.new(20, 90, 0)), workspace
	falling[mark] = { shadow = disk(at, 1, Color3.fromHex("1A1A20"), 0.35), rock = rock, at = at, since = os.clock() }
end

local function gone(mark: Instance)
	local one = falling[mark]
	if not one then
		return
	end
	falling[mark] = nil
	one.shadow:Destroy()
	one.rock:Destroy()
	Props.puffs(one.at, if Ui.calm() then 3 else 9, 3)
	Sfx.at(one.at, "LootThud", 0.8, 70)
end

local function crater(mark: Instance)
	if mark.Name == "Crater" and mark:IsA("Vector3Value") then
		local ring = disk(mark.Value, 6, DUST, 0)
		local hole = disk(mark.Value + Vector3.yAxis * 0.08, 4, PRINT, 0)
		mark.Destroying:Once(function()
			ring:Destroy()
			hole:Destroy()
		end)
	end
end

-- Red lamps for as long as rocks fall or are about to.
local function warn(folder: Instance)
	local red = folder:GetAttribute("Meteor") ~= nil
	if red and not next(lamps) then
		for _, item in folder:GetDescendants() do
			if item:IsA("Light") then
				lamps[item] = item.Color
				item.Color = RED
			end
		end
		Sfx.play("SurpriseBeep", 0.6)
	elseif not red then
		for light, color in lamps do
			light.Color = color
		end
		table.clear(lamps)
	end
end

-- A round glass helmet for everybody. Not the Glass material, which would hide what is behind it.
local function helmet(character: Model)
	local head = character:FindFirstChild("Head") :: BasePart?
	if not head or (helmets[character] and helmets[character].Parent) then
		return
	end
	local part = make(Vector3.one * math.max(2.2, head.Size.Y * 1.8), Color3.fromHex("DDF2FF"), Enum.PartType.Ball)
	part.Name, part.Anchored, part.Massless, part.Transparency = "MoonHelmet", false, true, 0.72
	part.CFrame = head.CFrame
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1, weld.Parent = head, part, part
	part.Parent = character
	helmets[character] = part
end

local function leave()
	for _, link in links do
		link:Disconnect()
	end
	for _, thing in things do
		thing:Destroy()
	end
	for light, color in lamps do
		light.Color = color
	end
	table.clear(links)
	table.clear(things)
	table.clear(prints)
	table.clear(falling)
	table.clear(lamps)
	table.clear(helmets)
	map, planet = nil, nil
	Sfx.quiet(1)
end

local function enter(new: Instance)
	if new.Name ~= "ContractMap" then
		return
	end
	task.defer(function()
		if new.Parent ~= workspace or new:GetAttribute("Place") ~= "Moon" then
			return
		end
		leave()
		map = new
		if not Art.known("SkyLunarBk.png") then -- the painted sky has the planet in it
			sky()
		end
		local marks, meteors = new:WaitForChild("Prints", 20), new:WaitForChild("Meteors", 20)
		if map ~= new or not marks or not meteors then
			return
		end
		table.insert(links, marks.AttributeChanged:Connect(function(name)
			print_(marks, name)
		end))
		for name in marks:GetAttributes() do
			print_(marks, name)
		end
		table.insert(links, meteors.ChildAdded:Connect(meteor))
		table.insert(links, meteors.ChildRemoved:Connect(gone))
		table.insert(links, new.ChildAdded:Connect(crater))
		for _, item in new:GetChildren() do
			crater(item)
		end
		table.insert(links, new:GetAttributeChangedSignal("Meteor"):Connect(function()
			warn(new)
		end))
		warn(new)
	end)
end

local function wish(): Vector2 -- thumbstick, stick or keys: to the side, and ahead
	if not controls then
		local scripts = LocalPlayer:FindFirstChild("PlayerScripts")
		local module = scripts and scripts:FindFirstChild("PlayerModule")
		if module then
			local ok, found = pcall(function()
				return (require :: any)(module):GetControls()
			end)
			controls = if ok then found else nil
		end
	end
	local way: Vector3 = if controls then controls:GetMoveVector() else Vector3.zero
	return Vector2.new(way.X, -way.Z)
end

local function frame()
	if not map then
		return
	elseif not map.Parent then
		leave()
		return
	end
	local now, camera = os.clock(), workspace.CurrentCamera
	if planet and camera then
		planet:PivotTo(CFrame.lookAt(camera.CFrame.Position + TOWARDS * FAR, camera.CFrame.Position) * CFrame.Angles(0, math.pi, 0))
	end
	for _, one in falling do
		local share = math.clamp((now - one.since) / Moon.Fall, 0, 1)
		one.shadow.Size = Vector3.new(0.12, 1 + (Moon.Hit * 2 - 1) * share, 1 + (Moon.Hit * 2 - 1) * share)
		one.rock.CFrame = CFrame.new(one.at + Vector3.new(20, 90, 0) * (1 - share))
	end
	Sfx.quiet(if LocalPlayer:GetAttribute("Airless") then Moon.Muffle else 1)
	if LocalPlayer:GetAttribute("Ride") == "RoverDrive" and steer and now - sentAt > SEND then
		sentAt = now
		local way = wish()
		steer:FireServer(way.X, way.Y)
	end
	if now - checked > 1 then
		checked = now
		for _, player in Players:GetPlayers() do
			if player.Character then
				helmet(player.Character)
			end
		end
	end
end

function MoonController.Start()
	task.spawn(function()
		steer = ReplicatedStorage:WaitForChild("RunState"):WaitForChild("Steer") :: UnreliableRemoteEvent
	end)
	workspace.ChildAdded:Connect(enter)
	local existing = workspace:FindFirstChild("ContractMap")
	if existing then
		enter(existing)
	end
	RunService.RenderStepped:Connect(frame)
end

return MoonController
