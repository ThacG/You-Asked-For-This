--!strict
-- A thin haze around the few things near you that glow: crystals, mint mushrooms, and finds with a mutation that shines. It hangs in the
-- light of the thing and has its colour, so it goes when the light goes out. Only looks. Story and limits are in vfx/Glow/BRIEF.md.
-- Anything else that glows, a doorway of light for example: GlowController.Add(part), with a light in or on the part.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Art = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Art"))
local Obey = require(Client:WaitForChild("Obey"))
local Ui = require(Client:WaitForChild("Ui"))

local GlowController = {}

-- Pieces of a map. Lamps and windows are not in it: warm light is for finding your way, haze is for what is strange.
local STRANGE = {
	MoonCrystals = true, CrystalCluster = true, CrystalGiant = true, GemCluster = true, MintMushrooms = true, GiantMushroom = true,
	MushroomRing = true, OfferingStone = true, Reactor = true, HoloTable = true,
} :: { [string]: boolean }
local BARE = { MoonCrystals = Color3.fromHex("4FE3F0") } :: { [string]: Color3 } -- these glow without a light in the map, so the haze brings one
local NEAR, LEAVE = 60, 70 -- studs: where it begins, and where it ends, so that it does not flicker on the edge
local MOST, TOUCH = 4, 2 -- things at the same time
local EVERY = 0.5

type Haze = { part: Part, item: ParticleEmitter, color: Color3 }
local known: { [BasePart]: boolean } = {}
local hazes: { [BasePart]: Haze } = {}
local links: { RBXScriptConnection } = {}
local map: Instance?

local function light(body: BasePart): Light?
	for _, item in body:GetDescendants() do
		if item:IsA("Light") and item.Enabled and item.Brightness > 0.05 then
			return item
		end
	end
	return nil
end

local function thin(color: Color3): ColorSequence
	return ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.12))
end

local function raise(body: BasePart, color: Color3): Haze
	local calm, size = Ui.calm(), body.Size
	local wide = math.clamp(math.max(size.X, size.Z, size.Y * 0.7), 2.4, 13)
	local part = Instance.new("Part")
	part.Name, part.Size, part.Transparency = "Haze", Vector3.new(math.max(size.X, 1) * 1.2, math.max(size.Y, 1) * 0.7, math.max(size.Z, 1) * 1.2), 1
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
	part.CFrame = CFrame.new(body.Position)
	local item = Instance.new("ParticleEmitter")
	item.Texture, item.FlipbookLayout, item.FlipbookMode = Art.of("FxHaze.png"), Enum.ParticleFlipbookLayout.Grid8x8, Enum.ParticleFlipbookMode.Loop
	item.FlipbookFramerate, item.FlipbookStartRandom, item.FlipbookBlendFrames = if calm then NumberRange.new(4) else NumberRange.new(7, 11), true, true
	item.Shape, item.ShapeStyle, item.EmissionDirection = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume, Enum.NormalId.Top
	item.Lifetime, item.Rate, item.Speed = NumberRange.new(4.5, 6), 0.75 * math.max(0.5, Obey.look().particles), if calm then NumberRange.new(0) else NumberRange.new(wide * 0.03, wide * 0.07)
	item.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, wide * 1.4, wide * 0.15), NumberSequenceKeypoint.new(1, wide * 2.1, wide * 0.25) })
	item.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.5, 0.06), NumberSequenceKeypoint.new(0.65, 0.58, 0.06), NumberSequenceKeypoint.new(1, 1) })
	item.Color, item.LightEmission, item.LightInfluence, item.Brightness = thin(color), 0.5, 0, 1
	item.Rotation, item.ZOffset = NumberRange.new(-12, 12), -wide * 0.3 -- behind the thing, so its own outline stays clear
	if BARE[body.Name] then
		local glow = Instance.new("PointLight")
		glow.Color, glow.Range, glow.Brightness, glow.Shadows, glow.Parent = color, 16, 1.6, false, part
	end
	item.Parent, part.Parent = part, workspace
	return { part = part, item = item, color = color }
end

-- soft: no new haze comes, and what is there thins out by itself.
local function lower(body: BasePart, soft: boolean)
	local one = hazes[body]
	if not one then
		return
	end
	hazes[body] = nil
	if soft then
		one.item.Enabled = false
		task.delay(6.1, one.part.Destroy, one.part)
	else
		one.part:Destroy()
	end
end

local function look()
	local eye = workspace.CurrentCamera.CFrame.Position
	local near: { { body: BasePart, far: number, color: Color3 } } = {}
	local allowed = Obey.look().extras and Art.known("FxHaze.png")
	local function add(body: BasePart, lamp: Light?, bare: Color3?)
		local far = (body.Position - eye).Magnitude
		if far < (if hazes[body] then LEAVE else NEAR) then
			local lit = lamp or light(body)
			local color = if lit then lit.Color else bare
			if color then
				table.insert(near, { body = body, far = far - (if hazes[body] then 4 else 0), color = color }) -- the one that has it keeps it
			end
		end
	end
	if allowed then
		for body in known do
			if body:IsDescendantOf(workspace) then
				add(body, nil, if body:GetAttribute("Surface") == "Body" then BARE[body.Name] else nil)
			else
				known[body] = nil
			end
		end
		local mine = Players.LocalPlayer.Character
		for _, body in CollectionService:GetTagged("Mutated") do
			if body:IsA("BasePart") and body:IsDescendantOf(workspace) and not (mine and body:IsDescendantOf(mine)) then
				local lamp = body:FindFirstChild("Mutation") -- LootController gives a light to the nearest three
				if lamp and lamp:IsA("Light") then
					add(body, lamp)
				end
			end
		end
		table.sort(near, function(a, b)
			return a.far < b.far
		end)
	end
	local most = if UserInputService.PreferredInput == Enum.PreferredInput.Touch then TOUCH else MOST
	local keep: { [BasePart]: boolean } = {}
	for i = 1, math.min(most, #near) do
		keep[near[i].body] = true
	end
	for body in table.clone(hazes) do
		if not keep[body] then
			lower(body, body:IsDescendantOf(workspace))
		end
	end
	for i = 1, math.min(most, #near) do
		local body, color = near[i].body, near[i].color
		local one = hazes[body]
		if not one then
			hazes[body] = raise(body, color)
		else
			if one.color ~= color then -- a disco ball changes its mind twice a second, its haze follows slowly
				one.color = one.color:Lerp(color, 0.35)
				one.item.Color = thin(one.color)
			end
			if (one.part.Position - body.Position).Magnitude > 0.5 then -- somebody carries it
				one.part.CFrame = CFrame.new(body.Position)
			end
		end
	end
end

local function meet(item: Instance)
	if STRANGE[item.Name] and item:IsA("BasePart") then
		known[item] = true
	end
end

local function leave()
	for _, link in links do
		link:Disconnect()
	end
	table.clear(links)
	table.clear(known)
	for body in table.clone(hazes) do
		lower(body, false)
	end
	map = nil
end

local function enter(new: Instance)
	if new.Name ~= "ContractMap" then
		return
	end
	leave()
	map = new
	table.insert(links, new.DescendantAdded:Connect(meet)) -- far rooms stream in later
	for _, item in new:GetDescendants() do
		meet(item)
	end
end

-- Haze around something of your own, for as long as it is there and has a light that is on. In a run only, a new map forgets it.
function GlowController.Add(part: BasePart)
	known[part] = true
end

function GlowController.Remove(part: BasePart)
	known[part] = nil
end

function GlowController.Start()
	workspace.ChildAdded:Connect(enter)
	workspace.ChildRemoved:Connect(function(old)
		if old == map then
			leave()
		end
	end)
	local there = workspace:FindFirstChild("ContractMap")
	if there then
		enter(there)
	end
	Obey.follow({ "Graphics", "Calm" }, function() -- built again with the new setting
		for body in table.clone(hazes) do
			lower(body, false)
		end
	end)
	while true do
		look()
		task.wait(EVERY)
	end
end

return GlowController
