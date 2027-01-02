--!strict
-- Loose models that fly, float or sit on somebody for a moment, and the little effects that go with them. Used by CurseController and
-- BeastController. Everything lives in one folder and cannot be bumped into.
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Art = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Art"))
local Fx = require(script.Parent:WaitForChild("Fx"))
local Obey = require(script.Parent:WaitForChild("Obey"))

local Props = {}

export type Piece = { part: BasePart, at: CFrame }
export type Prop = { pieces: { Piece }, scale: number }

local SETS = { "CreaturePieces", "BeachPieces", "MuseumPieces", "CastlePieces", "CavernPieces", "GraveyardPieces", "FarmPieces", "KeepPieces", "ArcticPieces", "CandyPieces", "FairPieces", "HotelPieces", "VolcanoPieces", "UnderwaterPieces", "MoonPieces", "AirportPieces", "JunglePieces", "PoolPieces", "ZooPieces", "CruisePieces", "ThemeParkPieces", "GearPieces" } -- where loose models may be
local folder: Folder?
local function home(): Folder
	local art = folder or Instance.new("Folder")
	if not folder then
		art.Name, art.Parent = "CurseArt", workspace
		folder = art
	end
	return art
end

function Props.plain(size: Vector3, color: Color3, shape: Enum.PartType?): Part
	local part = Instance.new("Part")
	part.Size, part.Color, part.Material, part.Shape = size, color, Enum.Material.SmoothPlastic, shape or Enum.PartType.Block
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
	part.Parent = home()
	return part
end

function Props.has(name: string): boolean
	for _, set in SETS do
		local folder = ReplicatedStorage:FindFirstChild(set)
		if folder and folder:FindFirstChild(name) then
			return true
		end
	end
	return false
end

-- One of the loose models, or a ball that stands in for it.
function Props.make(name: string, scale: number, color: Color3): Prop
	local pieces: { Piece } = {}
	local all: { Instance } = {}
	for _, set in SETS do
		local folder = ReplicatedStorage:FindFirstChild(set)
		if folder then
			table.move(folder:GetChildren(), 1, #folder:GetChildren(), #all + 1, all)
		end
	end
	for _, ready in all do
		if ready.Name == name then
			local part = ready:Clone() :: BasePart
			part.Size *= scale
			part.CastShadow, part.Parent = false, home()
			table.insert(pieces, { part = part, at = CFrame.new((ready:GetAttribute("Centre") :: Vector3) * scale) })
		end
	end
	if #pieces == 0 then
		table.insert(pieces, { part = Props.plain(Vector3.one * 1.4 * scale, color, Enum.PartType.Ball), at = CFrame.identity })
	end
	return { pieces = pieces, scale = scale }
end

function Props.put(item: Prop, at: CFrame?)
	for _, piece in item.pieces do
		piece.part.CFrame = if at then at * piece.at else CFrame.new(0, -500, 0)
	end
end

-- A model that stays where it is and goes together with the part it belongs to. False if there is none, then the caller builds something plain.
function Props.stand(on: Instance, name: string, at: CFrame): { BasePart }?
	if not Props.has(name) then
		return nil
	end
	local item = Props.make(name, 1, Color3.new(1, 1, 1))
	Props.put(item, at)
	local parts = {}
	for i, piece in item.pieces do
		piece.part.Parent = on
		parts[i] = piece.part
	end
	return parts
end

function Props.drop(item: Prop)
	for _, piece in item.pieces do
		piece.part:Destroy()
	end
end

function Props.near(at: Vector3, far: number): number
	return math.clamp(1 - (workspace.CurrentCamera.CFrame.Position - at).Magnitude / far, 0, 1)
end

function Props.puffs(at: Vector3, count: number, size: number)
	for i = 1, count do
		Fx.Step(at + Vector3.new(math.sin(i * 2.4), 0.5 * i, math.cos(i * 2.4)), size)
	end
end

-- Coloured drops that jump out of a spot and shrink.
function Props.burst(at: Vector3, color: Color3, count: number, wide: number)
	for i = 1, count do
		local ball = Props.plain(Vector3.one * (0.5 + i % 3 * 0.3), color, Enum.PartType.Ball)
		ball.Material, ball.Transparency = Enum.Material.Neon, 0.2
		ball.CFrame = CFrame.new(at + Vector3.yAxis * 0.4)
		local turn = i * 2.4
		local goal = at + Vector3.new(math.sin(turn) * wide * (0.4 + i % 4 * 0.2), 1.4 + i % 3, math.cos(turn) * wide * (0.4 + i % 4 * 0.2))
		TweenService:Create(ball, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = CFrame.new(goal), Size = Vector3.one * 0.05, Transparency = 1 }):Play()
		Debris:AddItem(ball, 0.6)
	end
end

-- Flames that stand and loop, filmed in 3D with Flare 2.0 (vfx/Fire). The part they rise from may be as wide as a shelf. Until the film is
-- uploaded a live game shows the painted ones from before, and so does a flame that gets a colour of its own: orange cannot be dyed.
function Props.flames(from: BasePart | Attachment, size: number, rate: number, lasts: NumberRange?, dyed: Color3?): ParticleEmitter
	local filmed = not dyed and Art.known("FxFire.png")
	local item = Instance.new("ParticleEmitter")
	item.Texture, item.Rate, item.EmissionDirection = Art.of(if filmed then "FxFire.png" else "FxFlame.png"), rate * Obey.look().particles, Enum.NormalId.Top
	item.FlipbookLayout, item.FlipbookFramerate = if filmed then Enum.ParticleFlipbookLayout.Grid8x8 else Enum.ParticleFlipbookLayout.Grid4x4, if filmed then NumberRange.new(25, 30) else NumberRange.new(13, 17)
	item.FlipbookMode, item.FlipbookStartRandom, item.FlipbookBlendFrames = Enum.ParticleFlipbookMode.Loop, true, filmed
	local full = size * (if filmed then 1.15 else 1)
	item.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, full * 0.7, full * 0.1), NumberSequenceKeypoint.new(0.3, full, full * 0.15), NumberSequenceKeypoint.new(1, full * 0.6, full * 0.1) })
	item.Lifetime, item.Speed, item.LightEmission, item.LightInfluence, item.Brightness = lasts or NumberRange.new(0.7, 1.1), NumberRange.new(0.5, 1.5), if filmed then 0.15 else 0.4, 0, if filmed then 1.3 else 1.5
	item.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0), NumberSequenceKeypoint.new(0.7, 0.1), NumberSequenceKeypoint.new(1, 1) })
	item.Color = ColorSequence.new(dyed or Color3.new(1, 1, 1))
	item.Parent = from
	return item
end

-- A breath of fire out of a mouth. from looks where it goes. Balls of burning gas fly along, open, roll and go out, and the first of them is
-- always where the danger is: speed and flies (seconds) come from the strike. Without the film it is a row of the painted flames.
function Props.breath(from: BasePart, speed: number, flies: number, wide: number): ParticleEmitter
	local filmed = Art.known("FxBreath.png")
	local item = Props.flames(from, wide, 34, NumberRange.new(flies, flies * 1.05))
	item.EmissionDirection, item.Speed, item.SpreadAngle = Enum.NormalId.Front, NumberRange.new(speed * 0.97, speed), Vector2.new(3, 3)
	local full = wide * (if filmed then 1.5 else 1)
	item.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, full * 0.36, full * 0.04), NumberSequenceKeypoint.new(0.3, full * 0.72, full * 0.08), NumberSequenceKeypoint.new(1, full, full * 0.12) })
	item.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.85, 0), NumberSequenceKeypoint.new(1, 1) })
	if filmed then
		item.Texture, item.FlipbookLayout, item.FlipbookMode, item.FlipbookStartRandom = Art.of("FxBreath.png"), Enum.ParticleFlipbookLayout.Grid8x8, Enum.ParticleFlipbookMode.OneShot, false
		item.Rotation, item.RotSpeed = NumberRange.new(-180, 180), NumberRange.new(-50, 50)
	else
		item.Rotation = NumberRange.new(-25, 25)
	end
	return item
end

function Props.lamp(at: BasePart, color: Color3, range: number, bright: number): PointLight
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = color, range, bright, false, at
	return light
end

return Props
