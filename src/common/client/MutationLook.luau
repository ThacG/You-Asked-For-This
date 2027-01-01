--!strict
-- How a mutation looks, the same in the world, in the hand, in the pictures of the slots and at the buyer in the lobby.
--   paint   the surface and what sits on the item. Stays until the item is gone, works in a ViewportFrame too.
--   dress   particles, light and movement. Costs something, so whoever calls it decides for how many items, and stops it again.
-- When several come together the rarest surface shows, and sizes and effects add up. What a mutation is worth is in shared/Mutations.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Common = ReplicatedStorage:WaitForChild("Common")
local Art = require(Common:WaitForChild("Art")) :: any
local Mutations = require(Common:WaitForChild("Mutations")) :: any
local Settings = require(Common:WaitForChild("Settings")) :: any

local MutationLook = {}

type Skin = { color: Color3, material: Enum.Material, shine: number?, clear: number?, film: number? } -- film: how clear the coat is that lies over the painted model. Without it the model gets the skin itself
type Dress = { body: BasePart, side: number, k: number, locked: boolean, light: boolean, glow: number, share: number, list: { Instance }, ticks: { (number, number) -> () } }
export type Options = {
	k: number?, -- how much smaller everything is drawn, for the view of your own hands
	locked: boolean?, -- particles stay with the item
	light: boolean?, -- may it shine
	glow: number?, -- how strongly, 1 if nothing is said. Less close to walls
	float: boolean?, -- may it leave its place. Only for something that lies in the world.
}

local hex, V, N, S = Color3.fromHex, Vector3.new, NumberRange.new, NumberSequence.new
local K = NumberSequenceKeypoint.new
local DOT = "rbxasset://textures/particles/explosion01_core_main.dds" -- comes with Roblox: a soft round spot
local GLINT, NEEDLE, STAR, SMOKE, FLAME = Art.of("FxFlash.png"), Art.of("FxSpark.png"), Art.of("FxStar.png"), Art.of("FxDustPuff.png"), Art.of("FxFlame.png")
local FADE = S({ K(0, 1), K(0.2, 0), K(0.7, 0), K(1, 1) })
local function wink(size: number): NumberSequence -- opens and closes
	return S({ K(0, 0), K(0.5, size, size * 0.3), K(1, 0) })
end

local SKINS = {
	Rusty = { color = hex("A65A2E"), material = Enum.Material.CorrodedMetal },
	Golden = { color = hex("F2B42C"), material = Enum.Material.Metal, shine = 0.35 },
	Paper = { color = hex("F2EDE0"), material = Enum.Material.Cardboard },
	Frozen = { color = hex("A9E2FA"), material = Enum.Material.Ice, shine = 0.15, clear = 0.12 },
	Cuddly = { color = hex("F0A8C0"), material = Enum.Material.Fabric },
	Chrome = { color = hex("D5DEE6"), material = Enum.Material.Metal, shine = 0.8 },
	Chocolate = { color = hex("5E351D"), material = Enum.Material.SmoothPlastic, shine = 0.08 },
	Slimy = { color = hex("6CC832"), material = Enum.Material.SmoothPlastic, shine = 0.2, clear = 0.22 },
	Neon = { color = hex("F23DC0"), material = Enum.Material.Neon, film = 0.5 },
	Marble = { color = hex("EDEAE2"), material = Enum.Material.Marble, shine = 0.05 },
	Glass = { color = hex("CFF1F7"), material = Enum.Material.Glass, shine = 0.25, clear = 0.55 },
	Ghostly = { color = hex("CBE4F2"), material = Enum.Material.SmoothPlastic, clear = 0.58 },
	Radioactive = { color = hex("6FB61A"), material = Enum.Material.Neon, film = 0.5 },
	Shadow = { color = hex("0D0B12"), material = Enum.Material.SmoothPlastic },
	Lava = { color = hex("FF6A22"), material = Enum.Material.CrackedLava },
	Disco = { color = hex("E59CFF"), material = Enum.Material.Foil, shine = 0.35 },
	Diamond = { color = hex("A8F0FF"), material = Enum.Material.Glass, shine = 0.5, clear = 0.2 },
	Galaxy = { color = hex("1C1147"), material = Enum.Material.SmoothPlastic, shine = 0.12 },
	Rainbow = { color = hex("FF6FB0"), material = Enum.Material.Foil, shine = 0.15 },
} :: { [string]: Skin }

local me = Players.LocalPlayer

local function setting(id: string): any
	return Settings.of(me, id)
end

-- The share of all particles this player wants to see.
function MutationLook.share(): number
	local saved = 0
	pcall(function() -- a player's own quality level is not there on every device
		saved = (UserSettings() :: any).GameSettings.SavedQualityLevel.Value
	end)
	local look = Settings.look(setting("Graphics"), UserInputService.PreferredInput == Enum.PreferredInput.Touch, saved)
	return look.particles * (if GuiService.ReducedMotionEnabled or setting("Calm") then 0.5 else 1)
end

local function calm(): boolean
	return GuiService.ReducedMotionEnabled or setting("Calm") == true
end

-- The mutations of a body that can be seen. What a problem turned to gold looks like the mutation and is none.
function MutationLook.of(body: BasePart): { string }
	local list = Mutations.clean(body:GetAttribute("Mutations"))
	if body:GetAttribute("Gilded") and not table.find(list, "Golden") then
		table.insert(list, "Golden")
	end
	return list
end

-- How it stands: something weightless is upside down.
function MutationLook.pose(list: { string }?): CFrame
	return if list and table.find(list, "Weightless") then CFrame.Angles(math.pi, 0, 0) else CFrame.identity
end

-- Everything that belongs to the model itself and can be seen.
local function surfaces(body: BasePart): { BasePart }
	local list = {}
	if body.Transparency < 1 then
		table.insert(list, body)
	end
	for _, item in body:GetDescendants() do
		if item:IsA("BasePart") and not item:GetAttribute("Extra") and item.Transparency < 1 then
			table.insert(list, item)
		end
	end
	return list
end

local function strip(part: BasePart)
	if part:IsA("MeshPart") then
		part.TextureID = ""
	end
	for _, item in part:GetChildren() do
		if item:IsA("SurfaceAppearance") or item:IsA("Decal") or item:IsA("Texture") then
			item:Destroy()
		end
	end
end

-- A part that rides on the item.
local function ride(body: BasePart, part: BasePart, at: CFrame)
	part:SetAttribute("Extra", true)
	part.Anchored, part.Massless, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, true, false, false, false, false
	part.CFrame = body.CFrame * at
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1, weld.C0, weld.Parent = body, part, at, part
	part.Parent = body
end

-- A thin film over the surface, because the picture of a mesh cannot be tinted.
local function coat(body: BasePart, color: Color3, clear: number, material: Enum.Material?)
	for _, part in surfaces(body) do
		local film = part:Clone()
		film:ClearAllChildren()
		if film:IsA("MeshPart") then
			film.TextureID = ""
		end
		film.Name, film.Size, film.Color, film.Material, film.Transparency, film.Reflectance = "Film", part.Size * 1.025, color, material or Enum.Material.SmoothPlastic, clear, 0
		ride(body, film, body.CFrame:ToObjectSpace(part.CFrame))
	end
end

local function crown(body: BasePart)
	local wide = math.clamp(math.min(body.Size.X, body.Size.Z) * 0.55, 0.3, 1.1)
	local gold = hex("FFC93A")
	local function piece(size: Vector3, shape: Enum.PartType, at: CFrame, color: Color3)
		local part = Instance.new("Part")
		part.Name, part.Shape, part.Size, part.Color, part.Material, part.Reflectance = "Crown", shape, size, color, Enum.Material.Metal, 0.25
		ride(body, part, CFrame.new(0, body.Size.Y / 2 + wide * 0.32, 0) * CFrame.Angles(0, 0, math.rad(9)) * at)
	end
	piece(V(wide * 0.26, wide, wide), Enum.PartType.Cylinder, CFrame.Angles(0, 0, math.pi / 2), gold)
	for i = 0, 4 do
		local turn = CFrame.Angles(0, i * math.pi * 0.4, 0) * CFrame.new(0, wide * 0.3, wide * 0.42)
		piece(V(wide * 0.17, wide * 0.42, wide * 0.17), Enum.PartType.Block, turn, gold)
		piece(V(wide * 0.2, wide * 0.2, wide * 0.2), Enum.PartType.Ball, turn * CFrame.new(0, wide * 0.27, 0), hex("B04BE0"))
	end
end

-- Idempotent, so it can run again when a part of the item streams in later.
function MutationLook.paint(body: BasePart, list: { string }?)
	if not list or #list == 0 then
		return
	end
	local key = Mutations.skin(list)
	local skin = key and SKINS[key]
	for _, part in surfaces(body) do
		if part:GetAttribute("Painted") then
			continue
		end
		part:SetAttribute("Painted", true)
		if skin and not skin.film then
			local lit = part.Material == Enum.Material.Neon -- what shines goes on shining, in the new colour
			strip(part)
			part.Color = if lit then skin.color:Lerp(Color3.new(1, 1, 1), 0.35) else skin.color
			if not lit then
				part.Material, part.Reflectance = skin.material, skin.shine or 0
			end
			part.Transparency = math.max(part.Transparency, skin.clear or 0)
		end
		if table.find(list, "Wet") then
			part.Reflectance = math.max(part.Reflectance, 0.3)
		end
	end
	if not body:GetAttribute("Trimmed") then
		body:SetAttribute("Trimmed", true)
		if skin and skin.film then
			coat(body, skin.color, skin.film, skin.material)
		elseif not skin and table.find(list, "Toasted") then
			coat(body, hex("2A150A"), 0.42)
		elseif not skin and table.find(list, "Wet") then
			coat(body, hex("2F6FA8"), 0.78)
		end
		if table.find(list, "Boss") then
			crown(body)
		end
	end
end

-- Movement ----------------------------------------------------------------------------------------------------------

local moving: { [Dress]: boolean } = {}
local link: RBXScriptConnection?

local function step(dt: number)
	local now = os.clock()
	for dress in moving do
		for _, tick in dress.ticks do
			tick(now, dt)
		end
	end
end

-- Effects -----------------------------------------------------------------------------------------------------------

local function emit(dress: Dress, picture: string, rate: number, props: { [string]: any }): ParticleEmitter
	local item = Instance.new("ParticleEmitter") :: any
	item.Name, item.Texture = "Mutation", picture
	item.Rate = rate * dress.share
	item.Shape, item.ShapeStyle, item.ShapeInOut = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume, Enum.ParticleEmitterShapeInOut.Outward
	item.LockedToPart = dress.locked
	for key, value in props do
		item[key] = value
	end
	-- Sizes and speeds are written for an item of one and a half studs.
	local grow = math.clamp(dress.side / 1.5, 0.6, 2) * dress.k
	local keys = {}
	for i, point in (item.Size :: NumberSequence).Keypoints do
		keys[i] = K(point.Time, point.Value * grow, point.Envelope * grow)
	end
	item.Size = S(keys)
	item.Speed = N(item.Speed.Min * grow, item.Speed.Max * grow)
	item.Acceleration *= grow
	item.Parent = dress.body
	table.insert(dress.list, item)
	return item
end

local function smoke(dress: Dress, rate: number, color: Color3, size: number, clear: number, props: { [string]: any }?)
	local all: { [string]: any } = {
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid8x8, FlipbookMode = Enum.ParticleFlipbookMode.OneShot, Size = S(size, size * 1.7), Lifetime = N(1, 1.7), Speed = N(0.2, 0.6),
		EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(25, 25), Color = ColorSequence.new(color), Transparency = S({ K(0, 1), K(0.3, clear), K(1, 1) }), LightInfluence = 0.6, Rotation = N(-30, 30),
	}
	for key, value in props or {} :: { [string]: any } do
		all[key] = value
	end
	emit(dress, SMOKE, rate, all)
end

local function glints(dress: Dress, rate: number, color: Color3, size: number): ParticleEmitter
	return emit(dress, GLINT, rate, {
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, LockedToPart = true, Size = wink(size), Lifetime = N(0.45, 0.8), Speed = N(0), Rotation = N(0, 90), RotSpeed = N(-40, 40),
		Color = ColorSequence.new(color), LightEmission = 1, LightInfluence = 0, Brightness = 2, ZOffset = 0.3 * dress.k,
	})
end

local function shine(dress: Dress, color: Color3, range: number, bright: number): PointLight?
	if not dress.light then
		return nil
	end
	local lamp = Instance.new("PointLight")
	lamp.Name, lamp.Color, lamp.Range, lamp.Brightness, lamp.Shadows = "Mutation", color, range * math.min(1, 0.5 + dress.glow / 2), bright * dress.glow, false
	lamp.Parent = dress.body
	table.insert(dress.list, lamp)
	return lamp
end

-- A sign in front of the item, in studs, so it belongs to the item and not to the screen.
local function sign(dress: Dress, words: string, wide: number, ink: Color3, ground: Color3?, high: number, turn: number)
	local grow = math.clamp(dress.side / 1.5, 0.7, 1.6) * dress.k
	local gui = Instance.new("BillboardGui")
	gui.Name, gui.Size, gui.StudsOffsetWorldSpace, gui.LightInfluence, gui.MaxDistance = "Mutation", UDim2.fromScale(wide * grow, 0.42 * grow), V(0, high * dress.body.Size.Y, 0), 0.35, 45
	gui.ExtentsOffset = V(0, 0, 0.6) -- in front, never inside
	local label = Instance.new("TextLabel")
	label.AnchorPoint, label.Position, label.Size, label.Rotation = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.86, 0.72), turn
	label.Text, label.TextScaled, label.TextColor3, label.FontFace = words, true, ink, Font.new("rbxasset://fonts/families/FredokaOne.json")
	label.BackgroundTransparency, label.BackgroundColor3 = if ground then 0 else 1, ground or ink
	local edge = Instance.new("UIStroke")
	edge.Color, edge.Thickness, edge.ApplyStrokeMode, edge.Parent = ink, 2, Enum.ApplyStrokeMode.Border, label
	local corner = Instance.new("UICorner")
	corner.CornerRadius, corner.Parent = UDim.new(0.2, 0), label
	label.Parent, gui.Parent = gui, dress.body
	table.insert(dress.list, gui)
end

-- The painted surface changes its colour. wait: seconds between two changes.
local function colours(dress: Dress, wait: number, how: (number) -> Color3, also: ((Color3) -> ())?)
	local at = 0
	table.insert(dress.ticks, function(now)
		if now < at then
			return
		end
		at = now + wait
		local color = how(now)
		for _, part in surfaces(dress.body) do
			part.Color = color
		end
		if also then
			also(color)
		end
	end)
end

local FX = {} :: { [string]: (Dress) -> () }

function FX.Wet(d)
	emit(d, NEEDLE, 5, { Size = S(0.16, 0.1), Lifetime = N(0.35, 0.6), Speed = N(0), Acceleration = V(0, -16, 0), Orientation = Enum.ParticleOrientation.VelocityParallel, Color = ColorSequence.new(hex("BFE6FF")), LightInfluence = 0.5, Transparency = S(0.25) })
end

function FX.Golden(d)
	glints(d, 1.6, hex("FFF0B8"), 0.55)
end

function FX.Chrome(d)
	glints(d, 1.2, hex("F4FAFF"), 0.5)
end

function FX.Bubbly(d) -- real bubbles, five of them, that rise and pop
	if d.k < 1 then
		emit(d, DOT, 4, { Size = S(0.08, 0.2), Lifetime = N(0.8, 1.4), Speed = N(0.5, 0.9), EmissionDirection = Enum.NormalId.Top, Color = ColorSequence.new(hex("C8F4FF")), LightEmission = 0.4, Transparency = S(0.35) })
		return
	end
	for i = 1, math.max(2, math.ceil(5 * d.share)) do
		local bubble = Instance.new("Part")
		bubble.Name, bubble.Shape, bubble.Material, bubble.Color, bubble.Transparency, bubble.Reflectance = "Bubble", Enum.PartType.Ball, Enum.Material.Glass, hex("C8F4FF"), 0.45, 0.2
		bubble.Anchored, bubble.CanCollide, bubble.CanTouch, bubble.CanQuery, bubble.CastShadow = true, false, false, false, false
		bubble:SetAttribute("Extra", true)
		bubble.Parent = workspace
		table.insert(d.list, bubble)
		local shift = i * 0.61
		table.insert(d.ticks, function(now)
			local life = (now * 0.45 + shift) % 1
			local turn = shift * 9 + math.floor(now * 0.45 + shift) * 2.4
			local size = d.side * (0.1 + 0.1 * (i % 3) / 2) * math.min(1, life * 5)
			local half = d.body.Size / 2
			bubble.Size = V(size, size, size)
			bubble.Position = d.body.Position + V(math.cos(turn) * half.X * 0.8 + math.sin(now * 3 + i) * 0.05, half.Y * 0.3 + life * d.side * 0.9, math.sin(turn) * half.Z * 0.8)
		end)
	end
end

function FX.Frozen(d)
	smoke(d, 2, hex("D8F3FF"), 0.9, 0.72, { EmissionDirection = Enum.NormalId.Bottom, Speed = N(0.2, 0.5) })
	glints(d, 1, hex("EAFBFF"), 0.35)
end

function FX.Overdue(d)
	sign(d, "OVERDUE", 1.5, hex("C92F2F"), hex("FFF4EC"), 0.12, -11)
end

function FX.Cuddly(d)
	emit(d, DOT, 1.5, { Size = S(0.12), Lifetime = N(1.6, 2.4), Speed = N(0.1, 0.4), SpreadAngle = Vector2.new(180, 180), Color = ColorSequence.new(hex("FFE3EC")), Transparency = FADE, LightInfluence = 0.8 })
end

function FX.Chocolate(d)
	emit(d, DOT, 1.6, { Size = S(0.16, 0.12), Lifetime = N(0.6, 0.9), Speed = N(0), Acceleration = V(0, -6, 0), EmissionDirection = Enum.NormalId.Bottom, Color = ColorSequence.new(hex("4A2814")), LightInfluence = 1 })
end

function FX.Slimy(d)
	emit(d, DOT, 3.5, { Size = S({ K(0, 0.1), K(0.4, 0.24), K(1, 0.14) }), Lifetime = N(0.7, 1.1), Speed = N(0), Acceleration = V(0, -5, 0), Color = ColorSequence.new(hex("7FDB3C")), LightInfluence = 0.7, Transparency = S(0.15) })
end

function FX.Toasted(d)
	smoke(d, 2.2, hex("3A3230"), 0.7, 0.55, { Speed = N(0.7, 1.2) })
	emit(d, NEEDLE, 2, { Size = S(0.12, 0.03), Lifetime = N(0.6, 1.1), Speed = N(0.8, 1.6), EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(30, 30), Color = ColorSequence.new(hex("FFB14A")), LightEmission = 1, LightInfluence = 0 })
end

function FX.Neon(d)
	shine(d, hex("FF5FD2"), 9, 1.4)
end

function FX.Weightless(d)
	emit(d, DOT, 3, { Size = S({ K(0, 0), K(0.5, 0.14), K(1, 0) }), Lifetime = N(1.2, 2), Speed = N(0.4, 0.8), EmissionDirection = Enum.NormalId.Top, Color = ColorSequence.new(hex("CFCBFF")), LightEmission = 0.8, LightInfluence = 0 })
end

function FX.Electric(d)
	emit(d, NEEDLE, 9, {
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, Size = S(0.34, 0.05), Squash = S(0.6), Lifetime = N(0.12, 0.25), Speed = N(3, 6), SpreadAngle = Vector2.new(180, 180), Drag = 3, Orientation = Enum.ParticleOrientation.VelocityParallel,
		Color = ColorSequence.new(hex("FFF6B0"), hex("FFD21F")), LightEmission = 1, LightInfluence = 0, Brightness = 3,
	})
	local lamp = shine(d, hex("FFE75A"), 8, 0.8)
	if lamp and not setting("NoFlash") and not calm() then
		table.insert(d.ticks, function(now) -- uneven, gentle, less than three times a second
			lamp.Brightness = d.glow * (0.8 + 0.5 * math.noise(now * 2.4, d.side))
		end)
	end
end

function FX.Glass(d)
	glints(d, 1.4, hex("FFFFFF"), 0.45)
end

function FX.Ghostly(d)
	smoke(d, 3, hex("CFE8F5"), 1, 0.62, { Speed = N(0.5, 1), LightEmission = 0.4 })
end

function FX.Radioactive(d)
	shine(d, hex("A6F03C"), 10, 1.3)
	emit(d, DOT, 7, { Size = S({ K(0, 0), K(0.4, 0.17), K(1, 0) }), Lifetime = N(0.9, 1.5), Speed = N(0.5, 1.1), SpreadAngle = Vector2.new(180, 180), Color = ColorSequence.new(hex("CBFF6B")), LightEmission = 1, LightInfluence = 0, Brightness = 2 })
end

function FX.Confetti(d)
	for i, color in { "FF6B8A", "FFD23F", "5CB4FF", "7BE07A" } do
		emit(d, "rbxasset://textures/ui/InGameMenu/WhiteSquare.png", 1.6, { -- the plain square that comes with Roblox is just right
			Size = S(0.13), Squash = S({ K(0, 0.6), K(0.25, -0.6), K(0.5, 0.6), K(0.75, -0.6), K(1, 0.6) }), Lifetime = N(1, 1.6), Speed = N(2.2, 3.4),
			EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(35, 35), Acceleration = V(0, -5, 0), Drag = 1, Rotation = N(0, 360), RotSpeed = N(-200, 200), Color = ColorSequence.new(hex(color)), LightInfluence = 0.4, ZOffset = i * 0.01,
		})
	end
end

function FX.Shadow(d)
	smoke(d, 5, hex("0A0810"), 1, 0.25, { Speed = N(0.4, 0.9), LightInfluence = 1 })
end

function FX.Employee(d)
	sign(d, "★ OF THE MONTH", 2.1, hex("4A3000"), hex("FFD257"), 0.75, -4)
	emit(d, STAR, 1.6, { Size = S({ K(0, 0), K(0.3, 0.26), K(1, 0) }), Lifetime = N(1, 1.6), Speed = N(0.8, 1.4), EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(40, 40), Rotation = N(-30, 30), LightEmission = 0.4, LightInfluence = 0 })
end

function FX.Lava(d)
	shine(d, hex("FF7A2E"), 11, 1.6)
	emit(d, NEEDLE, 6, { Size = S(0.18, 0.04), Lifetime = N(0.7, 1.3), Speed = N(1.2, 2.6), EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(35, 35), Color = ColorSequence.new(hex("FFD27A"), hex("FF5A1E")), LightEmission = 1, LightInfluence = 0, Brightness = 2 })
	emit(d, FLAME, 1.4, {
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop, FlipbookFramerate = N(12, 15), FlipbookStartRandom = true, Size = S(0.75, 0.6), Lifetime = N(0.7, 1),
		Speed = N(0.3), EmissionDirection = Enum.NormalId.Top, Transparency = FADE, LightEmission = 0.5, LightInfluence = 0,
	})
	smoke(d, 1, hex("2A2422"), 0.8, 0.6, { Speed = N(1, 1.6) })
end

local PARTY = { hex("FF5C7A"), hex("FFD23F"), hex("54E08A"), hex("4FB3FF"), hex("B46BFF"), hex("FF8A3C") }

function FX.Disco(d)
	local lamp = shine(d, PARTY[1], 13, 1.5)
	local soft = calm() or setting("NoFlash")
	local beads = glints(d, 6, Color3.new(1, 1, 1), 0.5)
	colours(d, if soft then 0.1 else 0.55, function(now) -- a new colour twice a second is a dance. Whoever wants no flashes gets a slow fade.
		local at = now * (if soft then 0.25 else 1.8)
		local one, two = PARTY[math.floor(at) % #PARTY + 1], PARTY[(math.floor(at) + 1) % #PARTY + 1]
		return if soft then one:Lerp(two, at % 1) else one
	end, function(color)
		beads.Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.5))
		if lamp then
			lamp.Color = color
		end
	end)
end

function FX.Diamond(d)
	shine(d, hex("BFF6FF"), 9, 1)
	glints(d, 5, hex("FFFFFF"), 0.95)
	glints(d, 6, hex("8FE8FF"), 0.35)
end

function FX.Galaxy(d)
	shine(d, hex("7A5BFF"), 11, 1.3)
	emit(d, DOT, 22, { ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, LockedToPart = true, Size = wink(0.13), Lifetime = N(1, 2.2), Speed = N(0), Color = ColorSequence.new(hex("FFFFFF")), LightEmission = 1, LightInfluence = 0, Brightness = 3, ZOffset = 0.15 * d.k })
	emit(d, STAR, 0.8, { Size = wink(0.3), Lifetime = N(1.2, 1.8), Speed = N(0.2, 0.4), SpreadAngle = Vector2.new(180, 180), Rotation = N(-30, 30), LightEmission = 1, LightInfluence = 0 })
	smoke(d, 3, hex("8A5BFF"), 1.1, 0.7, { LightEmission = 0.8, LightInfluence = 0, SpreadAngle = Vector2.new(180, 180), RotSpeed = N(20, 45) })
	colours(d, 0.1, function(now) -- drifts between midnight blue and violet
		return hex("14124A"):Lerp(hex("3A1260"), 0.5 + 0.5 * math.sin(now * 0.5))
	end)
end

function FX.Rainbow(d)
	local lamp = shine(d, Color3.new(1, 1, 1), 11, 1.2)
	local beads = glints(d, 5, Color3.new(1, 1, 1), 0.7)
	local tail = emit(d, DOT, 9, { Size = S(0.2, 0), Lifetime = N(0.8, 1.3), Speed = N(0.5, 1), SpreadAngle = Vector2.new(180, 180), LightEmission = 0.9, LightInfluence = 0 })
	colours(d, 1 / 15, function(now)
		return Color3.fromHSV(now * (if calm() then 0.06 else 0.16) % 1, 0.72, 1)
	end, function(color)
		local hue = color:ToHSV()
		beads.Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.6))
		tail.Color = ColorSequence.new(Color3.fromHSV((hue + 0.5) % 1, 0.65, 1))
		if lamp then
			lamp.Color = color
		end
	end)
end

function FX.Boss(d)
	shine(d, hex("D9A2FF"), 9, 0.9)
	emit(d, STAR, 2.5, { Size = wink(0.28), Lifetime = N(1, 1.5), Speed = N(0.6, 1.1), EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(50, 50), Rotation = N(-30, 30), LightEmission = 0.6, LightInfluence = 0 })
end

MutationLook.Effects = FX
local MOST = 3 -- effects on one item. The rarest ones win.

-- Starts particles, light and movement. Call what comes back to end them.
function MutationLook.dress(body: BasePart, list: { string }?, options: Options?): () -> ()
	local want = options or {} :: Options
	local size = body.Size
	local dress: Dress = {
		body = body, side = math.max(size.X, size.Y, size.Z) / (want.k or 1), k = want.k or 1, locked = want.locked == true, light = want.light ~= false, glow = want.glow or 1, share = MutationLook.share(), list = {}, ticks = {},
	}
	local best = {}
	for _, id in list or {} do
		if FX[id] then
			table.insert(best, id)
		end
	end
	table.sort(best, function(a, b)
		return Mutations.Rows[a].times > Mutations.Rows[b].times
	end)
	local skin = Mutations.skin(list)
	for i, id in best do
		if i > MOST then
			break
		elseif Mutations.Rows[id].skin and id ~= skin and (id == "Disco" or id == "Rainbow" or id == "Galaxy") then
			continue -- these change the colour, which belongs to another one
		end
		FX[id](dress)
	end
	local home = body.CFrame
	if want.float and list and table.find(list, "Weightless") then
		local rest, still = home * MutationLook.pose(list), calm()
		table.insert(dress.ticks, function(now)
			body.CFrame = CFrame.new(0, 0.45 + (if still then 0 else math.sin(now * 1.3 + home.X) * 0.18), 0) * rest * (if still then CFrame.identity else CFrame.Angles(0, now * 0.5, 0))
		end)
	end
	if #dress.ticks > 0 then
		moving[dress] = true
		link = link or RunService.PreRender:Connect(step)
	end
	local ended = false
	local gone: RBXScriptConnection
	local function stop()
		if ended then
			return
		end
		ended = true
		gone:Disconnect()
		moving[dress] = nil
		if not next(moving) and link then
			link:Disconnect()
			link = nil
		end
		for _, item in dress.list do
			item:Destroy()
		end
		if want.float and body.Parent then
			body.CFrame = home
		end
	end
	gone = body.Destroying:Connect(stop)
	return stop
end

return MutationLook
