--!strict
-- Pod launch: cough, embarrassed pause, gather, ignition, climb, glint, replacement drop.
-- Presentation only. The server owns the room state and never waits for this module.
local CollectionService = game:GetService("CollectionService")
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local JET, IGNITE, SMOKE, TORN, GLINT = "flare://jet", "flare://ignite", "flare://smoke", "flare://torn", "flare://glint"
local SCORCH, STRAIN, PAPERS = "flare://scorch", "flare://strain", "flare://papers"
local CREAM, DUST, SOOT = Color3.fromRGB(255, 236, 214), Color3.fromRGB(214, 160, 128), Color3.fromRGB(112, 96, 108)
local HOLD, IGNITION, LIFT, VANISH, LOWER, DROP, LAND, SETTLED = 2.3, 2.7, 2.85, 6.2, 8.6, 10.36, 10.5, 11.4 -- between HOLD and IGNITION nothing moves at all

task.spawn(function()
	local holders = {}
	for _, id in { JET, IGNITE, SMOKE, TORN, GLINT, SCORCH, STRAIN, PAPERS } do
		local image = Instance.new("ImageLabel")
		image.Image = id
		table.insert(holders, image)
	end
	pcall(ContentProvider.PreloadAsync, ContentProvider, holders)
	for _, image in holders do
		image:Destroy()
	end
end)

type Piece = { part: BasePart, source: BasePart, size: Vector3, offset: Vector3 }

local function curve(...: { number }): NumberSequence
	local keys = {}
	for _, k in { ... } do
		table.insert(keys, NumberSequenceKeypoint.new(k[1], k[2], k[3] or 0))
	end
	return NumberSequence.new(keys)
end

local function nearestCapsule(position: Vector3): Instance?
	local best, distance = nil, 24
	for _, item in CollectionService:GetTagged("Capsule") do
		if item:IsA("PVInstance") and item:IsDescendantOf(workspace) then
			local gap = (item:GetPivot().Position - position) * Vector3.new(1, 0, 1)
			if gap.Magnitude < distance then
				best, distance = item, gap.Magnitude
			end
		end
	end
	return best
end

local function anchor(folder: Instance, cf: CFrame): (Part, Attachment)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Transparency, p.Size, p.CFrame = 1, Vector3.one * 0.2, cf
	p.Parent = folder
	local a = Instance.new("Attachment")
	a.Parent = p
	return p, a
end

local function emitter(parent: Instance, image: string, props: { [string]: any }): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Enabled, e.Rate, e.Texture, e.LightInfluence = false, 0, image, 0
	if image == JET or image == IGNITE or image == SMOKE then
		e.FlipbookLayout = if image == SMOKE then Enum.ParticleFlipbookLayout.Grid4x4 else Enum.ParticleFlipbookLayout.Grid8x8
		e.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
	end
	for key, value in props do
		(e :: any)[key] = value
	end
	e.Parent = parent
	return e
end

return function(cast)
	local folder, rng = cast.folder, Random.new(cast.seed)
	local me = Players.LocalPlayer -- its settings are attributes, see src/common/shared/Settings.luau
	local reduced = GuiService.ReducedMotionEnabled or me:GetAttribute("SetCalm") == true
	local density = (if reduced then 0.5 else 1) * (if me:GetAttribute("SetGraphics") == "Low" then 0.5 else 1)
	local source = nearestCapsule(cast.casterCFrame.Position)
	if not source then
		return
	end

	-- A local stand-in moves. The real capsule stays put, hidden, and is always restored.
	local parts = if source:IsA("BasePart") then { source } else {}
	for _, d in source:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(parts, d)
		end
	end
	if #parts == 0 then
		return
	end
	local turn, low, high = (parts[1] :: BasePart).CFrame.Rotation, Vector3.one * math.huge, Vector3.one * -math.huge
	for _, p: any in parts do
		local at = turn:PointToObjectSpace(p.Position)
		low, high = low:Min(at - p.Size / 2), high:Max(at + p.Size / 2)
	end
	local base = turn * CFrame.new((low.X + high.X) / 2, low.Y, (low.Z + high.Z) / 2)
	local span = high - low
	local rig: { Piece } = {}
	for _, p: any in parts do
		local c = p:Clone()
		for _, child in c:GetChildren() do
			child:Destroy()
		end
		for _, t in CollectionService:GetTags(c) do
			CollectionService:RemoveTag(c, t)
		end
		c.Anchored, c.CanCollide, c.CanTouch, c.CanQuery = true, false, false, false
		c.Parent = folder
		table.insert(rig, { part = c, source = p, size = p.Size, offset = base:PointToObjectSpace(p.Position) })
	end
	local function showReal(visible: boolean)
		for _, piece in rig do
			piece.source.LocalTransparencyModifier = if visible then 0 else 1
			piece.part.LocalTransparencyModifier = if visible then 1 else 0
		end
	end
	cast.onCleanup(function()
		for _, piece in rig do
			piece.source.LocalTransparencyModifier = 0
		end
	end)
	showReal(false)
	local function pose(cf: CFrame, squash: number)
		local s = Vector3.new(1 + squash * 0.45, 1 - squash, 1 + squash * 0.45)
		for _, piece in rig do
			piece.part.Size = piece.size * s
			piece.part.CFrame = cf * CFrame.new(piece.offset * s)
		end
	end

	-- Flame: one leaning column and two shorter, later side jets.
	local reach = math.clamp(span.X * 0.36, 5, 9.6)
	local jets = {
		{ x = 0.4, delay = 0, length = 30, width = 9.5, lean = 6 },
		{ x = -reach, delay = 0.05, length = 17, width = 5.2, lean = 11 },
		{ x = reach, delay = 0.14, length = 12, width = 4.4, lean = -3 },
	}
	local flames = {}
	for i, jet in jets do
		local top, a0 = anchor(folder, base)
		local tip, a1 = anchor(folder, base)
		local beams = {}
		for k = 1, 2 do
			local b = Instance.new("Beam")
			b.Texture, b.TextureMode, b.TextureLength, b.TextureSpeed = TORN, Enum.TextureMode.Static, jet.length * (0.7 + k * 0.35), 2.4 + k * 0.9
			b.Attachment0, b.Attachment1, b.FaceCamera, b.Segments = a0, a1, true, 8
			b.LightEmission, b.LightInfluence, b.Brightness = 0.35, 0, 1.5
			b.Transparency = curve({ 0, 0.05 }, { 0.55, 0.2 }, { 1, 1 })
			b.Enabled, b.ZOffset, b.Parent = false, k * 0.4, top
			table.insert(beams, b)
		end
		local fire = emitter(a0, JET, {
			Lifetime = NumberRange.new(0.35, 0.62), Speed = NumberRange.new(jet.length * 0.9, jet.length * 1.4), SpreadAngle = Vector2.new(9, 9),
			EmissionDirection = Enum.NormalId.Bottom, Size = curve({ 0, jet.width * 0.8, 1 }, { 0.5, jet.width * 1.35, 1.4 }, { 1, jet.width * 0.5 }),
			Rotation = NumberRange.new(150, 210), LightEmission = 0.25, Brightness = 1.4, Transparency = curve({ 0, 0.1 }, { 0.7, 0.3 }, { 1, 1 }),
		})
		flames[i] = { jet = jet, top = top, tip = tip, beams = beams, fire = fire, wobble = rng:NextNumber(0, 6) }
	end
	local glow = Instance.new("PointLight")
	glow.Color, glow.Range, glow.Brightness, glow.Parent = Color3.fromRGB(255, 160, 70), 46, 0, flames[1].top

	-- Smoke that belongs to the pod, and smoke that belongs to the floor.
	local smokeAt, smokePoint = anchor(folder, base)
	local column = emitter(smokePoint, SMOKE, {
		Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 176, 104)), ColorSequenceKeypoint.new(0.18, CREAM), ColorSequenceKeypoint.new(1, Color3.fromRGB(236, 190, 176)) }),
		Lifetime = NumberRange.new(3.4, 5.4), Speed = NumberRange.new(0.5, 2.6), SpreadAngle = Vector2.new(180, 180), Drag = 1.5, Acceleration = Vector3.new(1.6, 0.8, -0.5),
		Size = curve({ 0, 6, 1.5 }, { 0.25, 11, 3 }, { 1, 15, 3 }), Rotation = NumberRange.new(-28, 28), RotSpeed = NumberRange.new(-7, 7), Transparency = curve({ 0, 0 }, { 0.6, 0.08 }, { 1, 0.7 }),
	})
	local coughAt = anchor(folder, base * CFrame.new(span.X * 0.40, span.Y * 0.80, 2))
	local cough = emitter(coughAt, SMOKE, {
		Color = ColorSequence.new(SOOT, Color3.fromRGB(214, 196, 200)), Lifetime = NumberRange.new(0.8, 1.7), Speed = NumberRange.new(4, 11), SpreadAngle = Vector2.new(55, 40), Drag = 3,
		EmissionDirection = Enum.NormalId.Right, Acceleration = Vector3.new(0, 5, 0), Size = curve({ 0, 2.4 }, { 0.4, 5.5, 1.2 }, { 1, 7 }), Rotation = NumberRange.new(-30, 30), Transparency = curve({ 0, 0 }, { 0.6, 0.1 }, { 1, 0.8 }),
	})
	-- Five unequal lobes. The longest runs past one side of the deck, so waiting players stay visible.
	local lobes = {}
	for i, l in { { 38, 26, 13 }, { -66, 19, 10 }, { 78, 22, 11 }, { 152, 14, 7 }, { -138, 16, 8 } } do
		local at = anchor(folder, base * CFrame.Angles(0, math.rad(l[1] + rng:NextNumber(-6, 6)), 0) * CFrame.new(0, 1.6, 6) * CFrame.Angles(math.rad(-5), 0, 0))
		lobes[i] = { count = l[3], e = emitter(at, SMOKE, {
			Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 170, 92)), ColorSequenceKeypoint.new(0.22, Color3.fromRGB(255, 214, 172)), ColorSequenceKeypoint.new(1, CREAM) }), Lifetime = NumberRange.new(1.5, 3.2), Speed = NumberRange.new(l[2] * 0.5, l[2] * 2.7), SpreadAngle = Vector2.new(5, 19), Drag = 3,
			EmissionDirection = Enum.NormalId.Back, Size = curve({ 0, 3, 0.8 }, { 0.2, 7.5, 1.8 }, { 1, 10.5, 2 }), Rotation = NumberRange.new(-24, 24), RotSpeed = NumberRange.new(-9, 9), Transparency = curve({ 0, 0 }, { 0.6, 0.06 }, { 1, 0.6 }),
		}) }
	end
	local burst = emitter(smokePoint, IGNITE, { Lifetime = NumberRange.new(0.55, 0.85), Speed = NumberRange.new(3, 14), SpreadAngle = Vector2.new(70, 30), Size = curve({ 0, 9, 2 }, { 0.4, 19, 5 }, { 1, 23, 5 }), Rotation = NumberRange.new(0, 360), LightEmission = 0.2, Brightness = 1.3, Transparency = curve({ 0, 0 }, { 0.6, 0.15 }, { 1, 1 }) })
	-- Dust drawn in before ignition, deck side first.
	local gather = {}
	for i, g in { { 12, 17, 1.45 }, { -48, 14, 1.62 }, { 118, 12, 1.9 }, { -150, 13, 2.05 } } do
		local at = anchor(folder, base * CFrame.Angles(0, math.rad(g[1]), 0) * CFrame.new(0, 0.8, g[2]))
		gather[i] = { from = g[3], done = false, e = emitter(at, SMOKE, {
			Color = ColorSequence.new(DUST), Lifetime = NumberRange.new(0.6, 0.95), Speed = NumberRange.new(13, 20), SpreadAngle = Vector2.new(6, 22), EmissionDirection = Enum.NormalId.Front,
			Size = curve({ 0, 1.6 }, { 0.5, 4.2, 1 }, { 1, 1.4 }), Rotation = NumberRange.new(-40, 40), Transparency = curve({ 0, 1 }, { 0.3, 0.25 }, { 1, 1 }),
		}) }
	end

	-- The soda can that did not make it. It pops out with the cough, is blown aside by the launch and is still there at the end.
	local tin: { BasePart } = {}
	for i, v in { { 2.7, 1.7, 236, 92, 40 }, { 2.95, 1.5, 214, 216, 224 }, { 0.5, 1.74, 255, 214, 92 } } do
		local c = Instance.new("Part")
		c.Shape, c.Size, c.Color, c.Material = Enum.PartType.Cylinder, Vector3.new(v[1], v[2], v[2]), Color3.fromRGB(v[3], v[4], v[5]), if i == 2 then Enum.Material.Metal else Enum.Material.SmoothPlastic
		c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.Transparency = true, false, false, false, 1
		c.Parent = folder
		tin[i] = c
	end
	local side = if rng:NextNumber() < 0.5 then -1 else 1
	local hops = { { 0.42, 0.86, 3.2, 2.4 }, { 0.86, 1.12, 0, 1.4 }, { 1.12, 1.28, 0, 0.5 } }
	local function canPose(t: number)
		local out, blown = math.clamp((t - 0.42) / 0.86, 0, 1), 1 - math.exp(-math.max(t - IGNITION - 0.04, 0) * 2.2)
		local y = 0
		for _, h in hops do
			if t >= h[1] and t < h[2] then
				local u = (t - h[1]) / (h[2] - h[1])
				y = h[3] * (1 - u * u) + h[4] * 4 * u * (1 - u)
			end
		end
		y += 5 * math.max(0, math.sin(math.clamp((t - IGNITION - 0.04) / 0.5, 0, 1) * math.pi))
		local roll = -(out * 7 + blown * 15)
		local at = base * CFrame.new(side * (1 + 3.5 * out + 10 * blown), y + 0.85, 5.5 + 7 * out + 3 * blown) * CFrame.Angles(0, math.rad(24) * side + blown * 2.2, 0) * CFrame.Angles(roll, 0, if y > 0 then 0.5 * side else 0)
		for _, c in tin do
			c.CFrame, c.Transparency = at, if t < 0.42 then 1 else math.clamp((t - 12.2) * 2, 0, 1)
		end
	end

	-- The company's claw. It brings the replacement, lets go a little too early and leaves.
	local claw: { { part: BasePart, at: CFrame, arm: number } } = {}
	local wide, YELLOW, DARK = span.X * 0.34, Color3.fromRGB(255, 180, 44), Color3.fromRGB(54, 48, 66)
	local function iron(size: Vector3, at: CFrame, color: Color3, arm: number, round: boolean?)
		local p = Instance.new("Part")
		p.Shape = if round then Enum.PartType.Cylinder else Enum.PartType.Block
		p.Size, p.Color, p.Material = size, color, Enum.Material.Metal
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.CFrame, p.Parent = CFrame.new(0, -900, 0), folder
		table.insert(claw, { part = p, at = at, arm = arm })
	end
	iron(Vector3.new(140, 0.7, 0.7), CFrame.new(0, 76, 0) * CFrame.Angles(0, 0, math.pi / 2), DARK, 0, true)
	iron(Vector3.new(4.6, 2.4, 3), CFrame.new(0, 5.6, 0), YELLOW, 0)
	iron(Vector3.new(1.4, 3.2, 3.2), CFrame.new(0, 7.2, 0) * CFrame.Angles(0, 0, math.pi / 2), DARK, 0, true)
	for _, k in { -1, 1 } do -- arm: which side it opens to, around its joint at the hub
		local reachOut = Vector2.new(wide - 1.6, 2.6)
		iron(Vector3.new(reachOut.Magnitude + 1, 1.5, 1.7), CFrame.new(k * reachOut.X / 2, -reachOut.Y / 2, 0) * CFrame.Angles(0, 0, -k * math.atan2(reachOut.Y, reachOut.X)), YELLOW, k)
		iron(Vector3.new(2.2, 2.2, 2.2), CFrame.new(k * reachOut.X, -reachOut.Y, 0) * CFrame.Angles(0, math.pi / 2, 0), DARK, k, true)
		iron(Vector3.new(1.5, 6, 1.7), CFrame.new(k * (reachOut.X + 0.3), -reachOut.Y - 3, 0), YELLOW, k)
		iron(Vector3.new(1.2, 2.4, 2.6), CFrame.new(k * (reachOut.X - 0.3), -reachOut.Y - 6, 0), DARK, k)
	end
	local function clawPose(t: number, pod: CFrame)
		local up = math.clamp((t - LAND - 0.35) / 1.3, 0, 1)
		local home = if t < DROP then pod else base * CFrame.new(0, 1.6 + 130 * up * up, 0)
		local grip = math.clamp((t - DROP) / 0.16, 0, 1) * math.rad(26)
		for _, c in claw do
			local seen = t > LOWER and up < 1
			if seen then
				local hub = home * CFrame.new(0, span.Y + 0.6, 0)
				c.part.CFrame = if c.arm == 0 then hub * c.at else hub * CFrame.new(c.arm * 1.6, 5.2, 0) * CFrame.Angles(0, 0, c.arm * grip) * c.at
			end
			c.part.Transparency = if seen then 0 else 1
		end
	end

	local starAt, starPoint = anchor(folder, base)
	local star = emitter(starPoint, GLINT, { Lifetime = NumberRange.new(0.35), Speed = NumberRange.new(0), Size = curve({ 0, 2 }, { 0.3, 14 }, { 1, 0 }), Rotation = NumberRange.new(-12, 18), LightEmission = 1, Brightness = 3 })
	-- Landing dust in three broken arcs.
	local thud = {}
	for i, l in { { 20, 18 }, { 140, 10 }, { -100, 13 } } do
		local at = anchor(folder, base * CFrame.Angles(0, math.rad(l[1]), 0) * CFrame.new(0, 0.6, 7))
		thud[i] = { count = l[2], e = emitter(at, SMOKE, {
			Color = ColorSequence.new(DUST, CREAM), Lifetime = NumberRange.new(0.8, 1.6), Speed = NumberRange.new(14, 34), SpreadAngle = Vector2.new(3, 38), Drag = 4, EmissionDirection = Enum.NormalId.Back,
			Size = curve({ 0, 2 }, { 0.4, 6, 1.4 }, { 1, 7.5 }), Rotation = NumberRange.new(-30, 30), Transparency = curve({ 0, 0 }, { 0.5, 0.15 }, { 1, 0.8 }),
		}) }
	end

	-- What the fire does to the desk: loose paper takes off, and the pad keeps a burnt patch until the replacement stands on it.
	local papers = {}
	for i, a in { 64, -58, 128 } do
		local at = anchor(folder, base * CFrame.Angles(0, math.rad(a), 0) * CFrame.new(0, 1, 11) * CFrame.Angles(math.rad(-48), 0, 0))
		papers[i] = emitter(at, PAPERS, {
			FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2, FlipbookMode = Enum.ParticleFlipbookMode.Loop, FlipbookStartRandom = true, FlipbookFramerate = NumberRange.new(0),
			Lifetime = NumberRange.new(2.2, 3.6), Speed = NumberRange.new(20, 46), SpreadAngle = Vector2.new(26, 26), Drag = 2, EmissionDirection = Enum.NormalId.Back, Acceleration = Vector3.new(0, -9, 0),
			Size = curve({ 0, 1.5 }, { 0.1, 4.2, 1 }, { 0.9, 3.8, 0.8 }, { 1, 0 }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-150, 150), LightInfluence = 0.35,
		})
	end
	local burnt = anchor(folder, base * CFrame.new(0, 0.12, 0))
	burnt.Size = Vector3.new(span.X * 0.86, 0.05, span.X * 0.86)
	local mark = Instance.new("Decal")
	mark.Texture, mark.Face, mark.Transparency, mark.Parent = SCORCH, Enum.NormalId.Top, 1, burnt
	local _, crown = anchor(folder, base * CFrame.new(0, span.Y * 0.86 + 3.4, 1))
	local strain = emitter(crown, STRAIN, { Lifetime = NumberRange.new(0.38), Speed = NumberRange.new(0), Size = curve({ 0, 5 }, { 0.25, 9 }, { 1, 9.5 }), Transparency = curve({ 0, 0 }, { 0.75, 0 }, { 1, 1 }), ZOffset = 3 })

	local fired: { [string]: boolean } = {}
	local function once(name: string, at: number, t: number, fn: () -> ())
		if t >= at and not fired[name] then
			fired[name] = true
			if t < at + 0.5 then -- a late joiner skips missed bursts instead of playing them all at once
				fn()
			end
		end
	end
	local function count(n: number): number
		return math.max(1, math.floor(n * density))
	end
	local carry, last = 0, workspace:GetServerTimeNow()

	local function step()
		local now = workspace:GetServerTimeNow()
		local t, dt = now - cast.start, math.min(now - last, 0.1)
		last = now
		if t < 0 then
			pose(base, 0)
			return
		end
		local cf, squash = base, 0
		if t < 0.35 then
			cf *= CFrame.new(0, -0.35 * math.sin(t / 0.35 * math.pi * 0.5), 0)
		elseif t < 0.75 then
			local u = (t - 0.35) / 0.4
			cf *= CFrame.new(0.25 * u, 0.9 * 4 * u * (1 - u), 0) * CFrame.Angles(0, 0, math.rad(-9) * math.sin(u * math.pi))
		elseif t < 1.45 then
			local u = t - 0.75
			squash = 0.07 * math.exp(-u * 9)
			cf *= CFrame.new(0.25 * (1 - u / 0.7), 0, 0) * CFrame.Angles(0, 0, math.rad(4.4) * math.sin(u * 15) * math.exp(-u * 5.5))
		elseif t < IGNITION then
			local u = math.min((t - 1.45) / (HOLD - 1.45), 1)
			local shake = if reduced or t >= HOLD then 0 else 0.24 * u * u -- it holds its breath
			squash = 0.09 * u ^ 1.4
			cf *= CFrame.new(shake * math.sin(t * 71), 0, shake * math.sin(t * 57 + 1)) * CFrame.Angles(0, 0, shake * 0.03 * math.sin(t * 63))
		elseif t < VANISH then
			local u = math.max(t - LIFT, 0)
			local h = 260 * (u / (VANISH - LIFT)) ^ 3 + 1.2 * math.min(u / 0.4, 1)
			squash = -0.06 * math.clamp((t - IGNITION) / 0.2, 0, 1) * math.clamp(1 - u, 0, 1)
			local sway = math.rad(5) * math.min(u, 1)
			cf *= CFrame.new((1.4 + 1.6 * u) * math.sin(u * 2.6), h, 5 * u * 0.4) * CFrame.Angles(sway * 0.6 * math.sin(u * 3.1), math.rad(25) * (u / 3.35) ^ 2, -sway * math.cos(u * 2.4))
		elseif t < LOWER then
			cf *= CFrame.new(0, 600, 0)
		elseif t < DROP then
			local u = math.clamp((t - LOWER) / 1.35, 0, 1) -- brakes just above the pad and swings a little
			local swing = math.rad(4) * math.sin((t - LOWER) * 6) * math.exp(-(t - LOWER) * 1.1)
			cf *= CFrame.new(0, 1.6 + 110 * (1 - u) ^ 3, 0) * CFrame.new(0, 60, 0) * CFrame.Angles(0, 0, swing) * CFrame.new(0, -60, 0)
			squash = -0.03 * u
		elseif t < LAND then
			local u = (t - DROP) / (LAND - DROP)
			cf *= CFrame.new(0, 1.6 * (1 - u * u), 0)
		elseif t < SETTLED then
			local u = t - LAND
			squash = 0.18 * math.exp(-u * 6) * math.cos(u * 15)
		end
		pose(cf, squash)
		if t >= SETTLED then
			once("real", SETTLED, SETTLED, function()
				showReal(true)
			end)
		end

		local pilot = math.clamp((t - 1.5) / 0.7, 0, 1) * (if t > HOLD and t < IGNITION then 0.35 else 1)
		for _, f in flames do
			local jet, begin = f.jet, IGNITION + f.jet.delay
			local power = if t >= begin and t < VANISH then math.clamp((t - begin) / 0.12, 0, 1) else 0
			local idle = if t < begin and jet.x ~= 0.4 then 0 elseif t < begin then pilot * 0.13 else 0
			local size = math.max(power * (1 + 0.14 * math.sin(t * 31 + f.wobble)), idle)
			local root = cf * CFrame.new(jet.x, 1.2, 0)
			f.top.CFrame = root
			f.tip.CFrame = root * CFrame.Angles(math.rad(jet.lean), 0, math.rad(2.5 * math.sin(t * 17 + f.wobble))) * CFrame.new(0, -jet.length * math.max(size, 0.01), 0)
			for k, b in f.beams do
				b.Enabled = size > 0.02
				b.Width0, b.Width1 = jet.width * (0.75 + 0.3 * k) * math.max(size, 0.25 * pilot), jet.width * 0.5 * size
				b.Color = ColorSequence.new(if power > 0 then Color3.new(1, 1, 1) else Color3.fromRGB(120, 190, 255))
			end
			f.fire.Enabled = power > 0
			f.fire.Rate = 26 * density
		end
		glow.Brightness = if t >= IGNITION and t < 5 then 2.4 * math.clamp(1 - (t - IGNITION) / 2.3, 0, 1) + 0.4 * math.sin(t * 40) * math.clamp(4 - t, 0, 1) else pilot * (if t < IGNITION then 0.8 else 0)
		smokeAt.CFrame = cf * CFrame.new(0, -2, 0)
		if t > LIFT and t < VANISH - 0.3 then -- puffs by distance and time, thinner with height
			carry += dt * (if t < 4.3 then 34 else 22) * density
			local n = math.floor(carry)
			carry -= n
			if n > 0 then
				column:Emit(n)
			end
		end
		canPose(t)
		clawPose(t, cf)

		once("cough", 0.35, t, function()
			cough:Emit(count(12))
		end)
		once("wisp", 0.95, t, function()
			cough:Emit(1)
		end)
		for i, g in gather do
			if t >= g.from and t < HOLD - 0.35 then
				g.e.Enabled, g.e.Rate = true, (9 + i * 2) * density
			else
				g.e.Enabled = false
			end
		end
		once("burst", IGNITION, t, function()
			burst:Emit(count(5))
		end)
		once("lobes", IGNITION + 0.02, t, function()
			for i, l in lobes do
				task.delay((i - 1) * 0.035, function()
					if folder.Parent then
						l.e:Emit(count(l.count))
					end
				end)
			end
		end)
		once("lobes2", IGNITION + 0.4, t, function()
			for i, l in lobes do
				if i ~= 4 then
					l.e:Emit(count(l.count * 0.45))
				end
			end
		end)
		starAt.CFrame = cf
		once("strain", HOLD, t, function()
			strain:Emit(1)
		end)
		once("papers", IGNITION + 0.06, t, function()
			for i, e in papers do
				e:Emit(count(5 - i))
			end
		end)
		mark.Transparency = if t < IGNITION then 1 else math.clamp((t - LAND) / 1.6, 0.05, 1)
		once("star", VANISH - 0.08, t, function()
			star:Emit(1)
		end)
		once("thud", LAND, t, function()
			for _, l in thud do
				l.e:Emit(count(l.count))
			end
		end)
	end

	step()
	local connection = RunService.RenderStepped:Connect(step)
	return function()
		connection:Disconnect()
	end
end
