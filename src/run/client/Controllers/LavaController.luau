--!strict
-- What the volcano looks like: the lava as one glowing sheet, the glow of a terrace before it goes, the horn, the smoking trousers and
-- the steam of the vents. Only looks: where the lava is and whom it catches is the server's.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local UserInputService = game:GetService("UserInputService")

local Art = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Art"))
local Client = script.Parent.Parent
local Fx = require(Client:WaitForChild("Fx"))
local Obey = require(Client:WaitForChild("Obey"))
local Props = require(Client:WaitForChild("Props"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Ui = require(Client:WaitForChild("Ui"))
local Volcano = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Volcano"))

local LAVA, GLOW = Color3.fromHex("FF6A12"), Color3.fromHex("FF9A2E")
local SEA = Color3.fromHex("2C5C86")
local WIDE = 420 -- the sheet lies under the whole crater
local PLUME = 195 -- how far behind the middle of the land the ash rises, out in the lake
local N, S, K = NumberRange.new, NumberSequence.new, NumberSequenceKeypoint.new
local NEAR = 140 -- smoke and steam are only made this close to the camera

local LavaController = {}

type Plume = { part: Part, all: { ParticleEmitter }, rates: { number }, tall: Part, body: ParticleEmitter, count: number, seen: number }
local map: Instance?
local sheet: Part?
local band: Part?
local sea: Part?
local plume: Plume?
local coming: RBXScriptConnection?
local skins: { { layer: Texture, speed: number, from: number } } = {}
local shown, warned, smoke, steam = Volcano.Low, 0, 0, 0

local function flat(name: string, color: Color3, clear: number): Part
	local part = Props.plain(Vector3.new(1, 0.4, 1), color)
	part.Name, part.Material, part.Transparency = name, Enum.Material.Neon, clear
	part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
	part.Parent = workspace
	return part
end

local function leave()
	for _, part in { sheet, band, sea } do
		if part then
			part:Destroy()
		end
	end
	if plume then
		plume.part:Destroy()
		plume.tall:Destroy()
	end
	map, sheet, band, sea, plume = nil, nil, nil, nil, nil
	table.clear(skins)
	if coming then
		coming:Disconnect()
		coming = nil
	end
end

-- A red skin with dark crust drifts over the glow. Only a stream that a cold crust covers has none, because that lies above it.
local function skin(part: BasePart, face: Enum.NormalId, wide: number, speed: number)
	for _, old in part:GetChildren() do -- it streamed out and came back
		if old:IsA("Texture") and old.Face == face then
			return
		end
	end
	local layer = Instance.new("Texture")
	layer.Texture, layer.Face, layer.StudsPerTileU, layer.StudsPerTileV = Art.of("PlaceSurfaceLava.png"), face, wide, wide
	local from = if part.Name == "LavaStream" then part.Size.Z / 2 - part.Position.Z else 0 -- so the pieces of a stream join without a seam
	layer.OffsetStudsV, layer.Parent = from % wide, part
	table.insert(skins, { layer = layer, speed = speed, from = from })
end

local function dress(part: Instance)
	if part:IsA("BasePart") and part.Name == "LavaStream" then
		skin(part, Enum.NormalId.Top, 26, 2.2)
	elseif part:IsA("BasePart") and part.Name == "LavaPool" then
		skin(part, Enum.NormalId.Right, 26, 0.8)
	elseif part:IsA("BasePart") and part.Name == "LavaBend" then
		for _, face in { Enum.NormalId.Top, Enum.NormalId.Front, Enum.NormalId.Back } do
			skin(part, face, 14, 6)
		end
	elseif part:IsA("BasePart") and part.Name == "LavaFall" then
		skin(part, Enum.NormalId.Front, 14, 6)
		skin(part, Enum.NormalId.Back, 14, 6)
	end
end

-- One slow column of ash over the lake, a landmark. Its foot is filmed with the light of the lava from below, see vfx/Volcano.
-- Roblox stops particles that nobody looks at, and then the sky is empty at the next look. So "body" fills the whole column once.
local BODY, UNSEEN = 130, 5 -- how high that is, and after how many seconds without a look
local function column(): Plume
	local part = flat("AshColumn", LAVA, 1)
	part.Size = Vector3.new(34, 1, 34)
	local few = UserInputService.PreferredInput == Enum.PreferredInput.Touch or not Obey.look().extras
	local calm = Ui.calm()
	local tall = flat("AshBody", LAVA, 1)
	tall.Size = Vector3.new(30, BODY, 30)
	local function heap(art: string, props: { [string]: any }, parent: Part?): ParticleEmitter
		local item = Instance.new("ParticleEmitter") :: any
		item.Texture, item.EmissionDirection, item.SpreadAngle = Art.either(art, "FxDustPuff.png"), Enum.NormalId.Top, Vector2.new(5, 5)
		item.FlipbookLayout, item.FlipbookMode, item.FlipbookStartRandom, item.FlipbookBlendFrames = Enum.ParticleFlipbookLayout.Grid8x8, Enum.ParticleFlipbookMode.Loop, true, true
		for key, value in props do
			item[key] = value
		end
		item.Parent = parent or part
		return item
	end
	local slow = if calm then 0.6 else 1
	local all = {
		heap("FxBillow.png", {
			Size = S({ K(0, 36, 5), K(0.35, 68, 9), K(1, 122, 16) }), Transparency = S({ K(0, 1), K(0.14, 0.1), K(0.6, 0.16), K(1, 1) }), Color = ColorSequence.new(Color3.fromHex("5B4C55"), Color3.fromHex("A58FB0")),
			Lifetime = N(13, 16), Speed = N(11 * slow, 15 * slow), Acceleration = Vector3.new(0.7, 0.1, 0) * slow, FlipbookFramerate = N(6, 8), Rotation = N(-20, 20), LightInfluence = 0.45,
		}),
		heap("FxAsh.png", {
			Size = S({ K(0, 34, 4), K(1, 78, 9) }), Transparency = S({ K(0, 1), K(0.12, 0.05), K(0.5, 0.25), K(1, 1) }), Lifetime = N(6, 7.5), Speed = N(9 * slow, 12 * slow), Acceleration = Vector3.new(0.5, 0, 0) * slow,
			FlipbookFramerate = N(7, 9), Rotation = N(-12, 12), LightInfluence = 0.1, ZOffset = 8,
		}),
	}
	local share = (if few then 0.55 else 1) * (if calm then 0.5 else 1)
	local body = heap("FxBillow.png", {
		Size = S({ K(0, 62, 12), K(1, 104, 14) }), Transparency = S({ K(0, 1), K(0.06, 0.14), K(0.5, 0.2), K(1, 1) }), Color = ColorSequence.new(Color3.fromHex("6A5962"), Color3.fromHex("A58FB0")),
		Lifetime = N(8, 11), Speed = N(11 * slow, 14 * slow), Acceleration = Vector3.new(0.7, 0.1, 0) * slow, FlipbookFramerate = N(6, 8), Rotation = N(-20, 20), LightInfluence = 0.45, Rate = 0,
		Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
	}, tall)
	return { part = part, all = all, rates = { 1.5 * share, 1.2 * share }, tall = tall, body = body, count = math.ceil(13 * share), seen = -math.huge }
end

local function enter(new: Instance)
	if new.Name ~= "ContractMap" then
		return
	end
	task.defer(function()
		if new.Parent ~= workspace or new:GetAttribute("Place") ~= "Volcano" then
			return
		end
		leave()
		map, shown, warned = new, new:GetAttribute("LavaLevel") or Volcano.Low, 0
		local lake = flat("LavaSheet", LAVA, 0)
		skin(lake, Enum.NormalId.Top, 60, 1.1)
		sheet = lake
		for _, part in new:GetDescendants() do
			dress(part)
		end
		coming = new.DescendantAdded:Connect(dress) -- the streams may arrive after the map
		band = flat("LavaGlow", GLOW, 1)
	end)
end

local function near(at: Vector3): boolean
	local camera = workspace.CurrentCamera
	return camera ~= nil and (camera.CFrame.Position - at).Magnitude < NEAR
end

local function frame(dt: number)
	local folder, lava, glow = map, sheet, band
	if not folder or not lava or not glow then
		return
	end
	local middle = folder:GetAttribute("Middle") :: CFrame?
	local floor = folder:GetAttribute("FloorY") :: number?
	if not middle or not floor then
		return
	end
	if not sea then -- the volcano is an island: open sea all around it, below the lake
		local water = flat("Sea", SEA, 0)
		water.Material, water.Reflectance = Enum.Material.SmoothPlastic, 0.12
		water.Size, water.Position = Vector3.new(2048, 1, 2048), Vector3.new(middle.X, floor + Volcano.floor(4) - 12, middle.Z)
		sea = water
	end
	local calm, t = Ui.calm(), os.clock()
	local ash = plume
	if not ash then
		ash = column()
		plume = ash
		ash.part.CFrame = middle * CFrame.new(0, 0, PLUME)
		for i, item in ash.all do
			item.Rate = ash.rates[i]
		end
	end
	-- The level follows what the server says, so somebody who joins late sees the same.
	shown += ((folder:GetAttribute("LavaLevel") or Volcano.Low) - shown) * math.min(1, dt * 4)
	local foot = middle * CFrame.new(0, floor + shown + 3 - middle.Y, PLUME)
	if math.abs(ash.part.Position.Y - foot.Y) > 0.2 then
		ash.part.CFrame = CFrame.new(foot.Position)
	end
	local _, looked = workspace.CurrentCamera:WorldToViewportPoint(foot.Position + Vector3.yAxis * 40)
	if looked then
		if t - ash.seen > UNSEEN then
			ash.tall.CFrame = CFrame.new(foot.Position + Vector3.yAxis * (BODY / 2 + 14))
			ash.body:Emit(ash.count)
			for _, item in ash.all do
				item:Emit(2)
			end
		end
		ash.seen = t
	end
	lava.Size = Vector3.new(WIDE, 0.4, WIDE)
	lava.CFrame = middle + Vector3.yAxis * (floor + shown - 0.2 - middle.Y + (if calm then 0 else math.sin(t * 1.3) * 0.08))

	if not calm then
		for _, one in skins do
			one.layer.OffsetStudsV = (t * one.speed + one.from) % one.layer.StudsPerTileV
		end
	end

	local k = folder:GetAttribute("Warn") :: number?
	if k then
		local from, to = Volcano.Rims[k - 1], Volcano.Rims[k] or Volcano.Back
		glow.Size = Vector3.new(360, 0.2, to - from)
		glow.CFrame = middle * CFrame.new(0, floor + Volcano.floor(k) + 0.25 - middle.Y, (from + to) / 2 - 180) -- Middle is half way down the land
		glow.Transparency = if calm then 0.7 else 0.65 + 0.2 * math.sin(t * 7)
		if warned ~= k then
			warned = k
			Sfx.at(glow.Position, "TaxiHorn", 0.9, 500, 0.45) -- the old horn of the mine
			Sfx.at(glow.Position, "CeilingCreak", 0.8, 300, 0.7)
		end
	else
		glow.Transparency = 1
	end

	local now = workspace:GetServerTimeNow()
	smoke -= dt
	if smoke <= 0 then
		smoke = if calm then 0.6 else 0.2
		for _, player in Players:GetPlayers() do
			local root = player.Character and (player.Character :: Model):FindFirstChild("HumanoidRootPart") :: BasePart?
			if root and (player:GetAttribute("Smoke") or 0) > now and near(root.Position) then
				if player == Players.LocalPlayer then -- their own smoke stays at the feet, or they cannot see the way out
					Props.puffs(root.Position - Vector3.yAxis * 2.8, 1, 0.35)
				else
					Props.puffs(root.Position - Vector3.yAxis, if calm then 1 else 2, 1)
				end
			end
		end
	end
	steam -= dt
	local blow = folder:GetAttribute("Blow") :: number?
	if blow and steam <= 0 and blow - now < 1.5 then
		steam = if calm then 0.7 else 0.25
		for _, vent in CollectionService:GetTagged("LavaVent") do
			if vent:IsA("BasePart") and vent:IsDescendantOf(folder) and near(vent.Position) then
				Fx.Vent(vent.Position + Vector3.yAxis, if blow - now < 0.3 then (if calm then 2 else 3) else 1.2)
			end
		end
	end
end

function LavaController.Start()
	local there = workspace:FindFirstChild("ContractMap")
	if there then
		enter(there)
	end
	workspace.ChildAdded:Connect(enter)
	workspace.ChildRemoved:Connect(function(old)
		if old == map then
			leave()
		end
	end)
	RunService.RenderStepped:Connect(frame)
end

return LavaController
