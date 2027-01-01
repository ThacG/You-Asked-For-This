--!strict
-- The glue bottle, see vfx/GearGlue/BRIEF.md. The puddle hangs on its unseen part in workspace.GearWorld, so that whoever comes later sees it
-- too. The flight, the splash, the strings on a body and the giant's shoe are moments of their own. Moment 0 is the slap on the floor.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Client = script.Parent
local Common = game:GetService("ReplicatedStorage"):WaitForChild("Common")
local Art = require(Common:WaitForChild("Art"))
local Fx = require(Client:WaitForChild("GearFx"))
local Poses = require(Client:WaitForChild("Poses"))

local GearFxGlue = {}

local V, S, K, N = Vector3.new, NumberSequence.new, NumberSequenceKeypoint.new, NumberRange.new
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local GLUE, THICK, PALE, MINT = Color3.fromHex("FFD995"), Color3.fromHex("C9812E"), Color3.fromHex("FFF0CC"), Color3.fromHex("7CF0C0")
local MADE, TOP = 4.4, 0.6 -- of the finished puddle: half as wide as it is, and how high its skin is
local AGES = 2 -- seconds in which it dries at the end
local FLIES = 0.45 -- seconds in the air, which the flight is made for
local BODIES = 4 -- more than these are not drawn with strings
-- Where its fingers end: the turn from its longest one, and how far out.
local TIPS = { { 0, 4.3 }, { 0.79, 3.9 }, { 1.57, 4.2 }, { 2.36, 3.9 }, { 3.14, 4.3 }, { 3.93, 3.9 }, { 4.71, 4.2 }, { 5.11, 4.2 } }
local span, soft, out, over, keys, roll = Fx.span, Fx.soft, Fx.out, Fx.over, Fx.keys, Fx.roll

GearFxGlue.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow
GearFxGlue.Step = function(_: number) end -- both hands give a jerk, set by GearShow
GearFxGlue.Trod = -9 -- when a giant last stepped into one, so that the ink of the stamp stays away from it

local LUMPY = Enum.PartType.Ball
local function puddle(cast: Fx.Cast, name: string): Fx.Model
	return Fx.model(cast, name) or Fx.plain(cast, {
		{ "Puddle", V(0.5, 8.2, 8.2), V(0, 0.25, 0), GLUE, Enum.PartType.Cylinder },
		{ "Finger", V(0.44, 3.6, 3.6), V(0, 0.22, 2.9), GLUE, Enum.PartType.Cylinder },
	}, V(MADE * 2, 0.5, MADE * 2))
end
local function lump(cast: Fx.Cast): Fx.Model
	return Fx.model(cast, "GearGlueLump") or Fx.plain(cast, { { "Lump", V(2.2, 1.6, 2.2), V(0, 0.5, 0), GLUE, LUMPY } }, V(2.5, 1.27, 2.4))
end
local function plate(cast: Fx.Cast, name: string, art: string): (BasePart, Decal)
	local part = Fx.part(cast, name, V(1, 0.05, 1), Color3.new(1, 1, 1), Enum.Material.Fabric) -- anything smoother mirrors the sky from the side
	part.Transparency = 1
	return part, Fx.picture(part, art, Enum.NormalId.Top)
end
-- Lies on a floor with this normal, and looks that way.
local function lying(at: Vector3, normal: Vector3, way: Vector3): CFrame
	local right = normal:Cross(-way)
	right = if right.Magnitude > 0.05 then right.Unit else Vector3.xAxis
	return CFrame.fromMatrix(at, right, normal)
end
local DROPS = { EmissionDirection = Enum.NormalId.Top, Acceleration = UP * -95, LightInfluence = 0.55, Orientation = Enum.ParticleOrientation.VelocityParallel } :: { [string]: any }
local function drops(at: CFrame, cast: Fx.Cast, count: number, size: number, speed: NumberRange, wide: number, life: NumberRange)
	local props = table.clone(DROPS)
	props.Speed, props.SpreadAngle, props.Lifetime, props.Size = speed, Vector2.new(wide, wide), life, S({ K(0, size, size * 0.25), K(0.75, size * 0.85, size * 0.2), K(1, 0) })
	Fx.throw(Fx.spot(cast, at), "GlueDrops", count, props)
end

-- The puddle -----------------------------------------------------------------------------------------------------------------------------

type Lies = { cast: Fx.Cast, part: BasePart, at: CFrame, big: number, shaken: number, rings: { { part: BasePart, art: Decal, from: number, wide: number, at: Vector3 } }, next: number }
local lies: { [BasePart]: Lies } = {}

-- A ripple on the nearest puddle, and the whole of it trembles.
local function ripple(at: Vector3, wide: number, hard: number)
	local clock = workspace:GetServerTimeNow()
	for _, one in lies do
		if ((one.at.Position - at) * FLAT).Magnitude < MADE * one.big + 2 and not one.cast.gone and #one.rings > 0 then
			one.next = one.next % #one.rings + 1
			local ring = one.rings[one.next]
			ring.from, ring.wide, ring.at = clock, wide, at
			one.shaken = clock + hard * 0.25
		end
	end
end

local function lay(part: BasePart, clock: number)
	local lands, till = part:GetAttribute("Lands") :: number, part:GetAttribute("Until") :: number
	local big = ((part:GetAttribute("Radius") or 4.5) :: number) / 4.5
	local normal = (part:GetAttribute("Normal") or UP) :: Vector3
	local spot = part.Position
	local calm = Fx.calm()
	local down = normal * FLAT -- the longest finger runs down the slope
	local turn = roll(lands % 91, 3) * math.pi * 2
	local way = if down.Magnitude > 0.06 then down.Unit else V(math.sin(turn), 0, math.cos(turn))
	local middle = lying(spot, normal, -way) -- its longest finger is at +Z
	local lasts = till - lands
	local wet: Fx.Model, first: Fx.Model, dry: Fx.Model
	local shade: BasePart, shaded: Decal
	local bubbles: { { part: BasePart, at: Vector3, from: number, grows: number, size: number, done: boolean } } = {}
	local scraps: { { part: BasePart, at: CFrame } } = {}
	local glint: { { spot: Attachment, item: ParticleEmitter } } = {}
	local shone = 0
	local one: Lies
	local cast: Fx.Cast
	local function skin(x: number, z: number, high: number): Vector3
		return (middle * CFrame.new(x * big, high * big, z * big)).Position
	end
	cast = Fx.start(`Glue {math.round(spot.X)} {math.round(spot.Z)} {lands}`, lands, lasts + 0.35, function(t)
		if not wet then
			wet, first, dry = puddle(cast, "GearGluePuddle"), puddle(cast, "GearGluePuddle"), puddle(cast, "GearGlueDry")
			shade, shaded = plate(cast, "Shade", "GlueShade")
			for i = 1, 3 do
				local ring, art = plate(cast, "Ring", "GlueRing")
				one.rings[i] = { part = ring, art = art, from = -9, wide = 1, at = spot }
			end
			for i = 1, 3 do
				local ball = Fx.part(cast, "Bubble", V(1, 1, 1), PALE)
				;(ball :: any).Shape = Enum.PartType.Ball
				ball.Transparency = 1
				bubbles[i] = { part = ball, at = spot, from = ({ 0.34, 0.5, 2.6 })[i], grows = ({ 0.34, 0.42, 1.2 })[i], size = ({ 1.5, 1.05, 1.3 })[i], done = false }
			end
			for i = 1, 3 do -- what lay there sticks to it
				local a, far = roll(cast.seed, i) * 6.3, 1.4 + 1.9 * roll(cast.seed, i + 5)
				local sheet = Fx.part(cast, "Sheet", V(0.95, 0.04, 0.7), Fx.IVORY, Enum.Material.Fabric)
				sheet.Transparency = 1
				scraps[i] = { part = sheet, at = middle * CFrame.new(math.sin(a) * far * big, (TOP - 0.02) * big, math.cos(a) * far * big) * CFrame.Angles(0.28 * (roll(cast.seed, i + 11) - 0.3), a * 2, 0.35 * (roll(cast.seed, i + 15) - 0.5)) }
			end
			for i, tip in TIPS do
				local at = skin(math.sin(tip[1]) * tip[2] * 0.9, math.cos(tip[1]) * tip[2] * 0.9, TOP * 0.75)
				local on = Fx.spot(cast, CFrame.new(at + normal * 0.1))
				glint[i] = { spot = on, item = Fx.emitter(on, "GlueShine", { Lifetime = 0.95, Speed = 0, LightInfluence = 0.1, LightEmission = 0.25, ZOffset = 0.9, Size = S({ K(0, 0.3 * big), K(0.35, 0.85 * big), K(1, 0.4 * big) }), Transparency = S({ K(0, 1), K(0.3, 0), K(0.6, 0.1), K(1, 1) }) }) }
			end
		end
		local now = cast.when + t
		if Fx.far(spot) or t < 0 then
			for _, model in { wet, first, dry } do
				Fx.pose(model, middle, 0.02, 0.02, 1)
			end
			shaded.Transparency = 1
			for _, sheet in scraps do
				sheet.part.Transparency = 1
			end
			for _, bubble in bubbles do
				bubble.part.Transparency = 1
			end
			for _, ring in one.rings do
				ring.art.Transparency = 1
			end
			return
		end
		-- It swells over the edge of its own first shape, goes too far, draws back, and then it only breathes
		local ages = t - (lasts - AGES)
		local shake = if calm then 0 else math.max(0, one.shaken - now) * 0.16 * math.sin(t * 46)
		local breath = if calm then 0 else 0.007 * math.sin(t * 1.3)
		local wide = if calm then 1 else keys(t, { 0, 0.26, 0.05, 0.5, 0.16, 0.56, 0.5, 0.98, 0.66, 1.07, 0.84, 0.985, 1.0, 1 })
		local high = if calm then 1 else keys(t, { 0, 0.5, 0.06, 0.8, 0.2, 1.25, 0.5, 1.15, 0.68, 0.8, 0.86, 1.08, 1.0, 1 })
		local comes = if calm then soft(t / 0.3) else 1
		local gone = soft(span(ages, 1.25, 1.95))
		if ages < 0 then
			Fx.pose(wet, middle, big * wide * (1 + breath + shake * 0.3), big * high * (1 + breath * 2 + shake), 1 - comes)
			Fx.pose(dry, middle, 0.02, 0.02, 1)
		else -- dull, cracked, and then it shrinks to flakes
			local pinch = keys(ages, { 0, 1, 0.16, 0.975, 0.3, 0.99, 0.7, 0.985, 1.2, 0.95 })
			Fx.pose(wet, middle, big * pinch, big * math.max(0.02, 1 - ages * 2.4), if ages < 0.3 then 0 else 1)
			Fx.pose(dry, middle * CFrame.Angles(0, 0.5 * gone, 0), big * pinch * (1 - 0.9 * gone), big * 1.25 * (1 - 0.6 * gone), if ages < 0.12 or gone >= 1 then 1 else 0)
			Fx.beat(cast, ages, 1.3, "flakes", function()
				Fx.throw(Fx.spot(cast, middle * CFrame.new(0, 0.4, 0)), "GearScrap", 10, { Color = THICK, EmissionDirection = Enum.NormalId.Top, Speed = N(6, 15), SpreadAngle = Vector2.new(80, 80), Drag = 2, Acceleration = UP * -18, Lifetime = N(0.5, 0.9), Size = S(0.45 * big, 0.2) })
			end)
			Fx.beat(cast, ages, 1.92, "pip", function()
				GearFxGlue.Sound("GlDry", spot, 0.35, 30)
				Fx.throw(Fx.spot(cast, middle * CFrame.new(0, 0.5, 0)), "GearPop", 1, { Color = PALE, Lifetime = 0.15, Speed = 0, Size = S(0.5, 1.3), LightInfluence = 0.1 })
			end)
		end
		local early = not calm and t < 0.9
		Fx.pose(first, middle * CFrame.Angles(0, 2.5, 0), big * (if early then keys(t, { 0, 0.3, 0.07, 0.62, 0.3, 0.68, 0.9, 0.6 }) else 0.02), big * (if early then keys(t, { 0, 0.5, 0.08, 1.3, 0.35, 1.5, 0.9, 0.5 }) else 0.02), if early then 0 else 1)
		shade.Size, shade.CFrame = V(MADE * 2.9 * big * wide, 0.05, MADE * 2.9 * big * wide), middle * CFrame.new(0, 0.03, 0)
		shaded.Color3, shaded.Transparency = Color3.fromHex("3A1E08"), 1 - 0.55 * comes * (1 - soft(span(ages, 0.9, 1.9)))
		for i, sheet in scraps do
			sheet.part.CFrame = sheet.at * CFrame.new(0, if calm then 0 else 0.04 * math.sin(t * 1.3 + i), 0)
			sheet.part.Transparency = if t < 0.25 + 0.1 * i or ages > 1.3 then 1 else 0
		end
		-- Two bubbles while it creeps, and one now and then
		for i, bubble in bubbles do
			local u = t - bubble.from
			if u < 0 or ages > -0.5 or calm then
				bubble.part.Transparency = 1
			else
				if bubble.part.Transparency == 1 and not bubble.done then
					local a = roll(cast.seed + bubble.from, i) * 6.3
					bubble.at = skin(math.sin(a) * (1 + i * 0.6), math.cos(a) * (1 + i * 0.6), TOP - 0.05)
				end
				local size = bubble.size * big * over(u / bubble.grows, 1.4) * (1 + (if u > bubble.grows * 0.8 then 0.06 * math.sin(u * 70) else 0))
				bubble.part.Size, bubble.part.CFrame = Vector3.one * math.max(0.05, size), CFrame.new(bubble.at - normal * size * 0.14)
				bubble.part.Transparency = 0.38
				if u > bubble.grows then
					bubble.part.Transparency, bubble.done = 1, false
					if u < bubble.grows + 0.3 then
						ripple(bubble.at, bubble.size * 2.1, 0.3)
						drops(CFrame.new(bubble.at), cast, 3, 0.5 * big, N(8, 15), 45, N(0.3, 0.45))
					end
					bubble.from, bubble.grows = t + 2.2 + 3.5 * roll(t, i) + i, 0.9 + 0.5 * roll(t, i + 3)
				end
			end
		end
		for _, ring in one.rings do
			local u = (now - ring.from) / 0.5
			ring.art.Transparency = if u < 0 or u >= 1 then 1 else 0.15 + 0.85 * soft(u)
			if u < 1 then
				local size = ring.wide * (0.45 + 1.1 * out(u, 2))
				ring.part.Size, ring.part.CFrame = V(size, 0.05, size), (middle - middle.Position) + (ring.at - normal * (ring.at - spot):Dot(normal) + normal * (TOP + 0.06) * big)
			end
		end
		-- The light of a window wanders along the rim, one finger after the other
		if t > 0.5 and ages < -0.8 and math.floor(t / 0.42) ~= shone then
			shone = math.floor(t / 0.42)
			glint[shone % #glint + 1].item:Emit(1)
			if shone % 3 == 0 then
				glint[(shone * 5 + 4) % #glint + 1].item:Emit(1)
			end
		end
	end)
	one = { cast = cast, part = part, at = middle, big = big, shaken = -9, rings = {}, next = 0 }
	lies[part] = one
	if clock - lands > 1.2 then
		shone = math.floor((clock - lands) / 0.42)
	end
end

-- Called a few times each second.
function GearFxGlue.Watch(clock: number)
	local world = workspace:FindFirstChild("GearWorld")
	for part, one in lies do
		if not part.Parent then
			if not one.cast.gone and clock < (part:GetAttribute("Until") or 0) :: number - 0.3 then
				Fx.stop(one.cast.name) -- taken away before its time. At its time it ends by itself
			end
			lies[part] = nil
		end
	end
	for _, part in if world then world:GetChildren() else {} do
		if part.Name == "Glue" and not lies[part :: BasePart] and part:GetAttribute("Until") and part:GetAttribute("Until") :: number > clock then
			lay(part :: BasePart, clock)
		end
	end
end

-- The flight and the splash ----------------------------------------------------------------------------------------------------------------

function GearFxGlue.Cast(event: any)
	local at, radius = event.at :: Vector3, (event.radius or 4.5) :: number
	if Fx.far(at) then
		return
	end
	local normal = (event.normal or UP) :: Vector3
	local big = radius / 4.5
	local me = Players.LocalPlayer
	local mine = me ~= nil and event.by == me.UserId
	local caster = Players:GetPlayerByUserId(event.by)
	local root = caster and caster.Character and caster.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hand = GearFxGlue.Hand(event.by)
	local way = if root then (at - root.Position) * FLAT else UP * 0
	way = if way.Magnitude > 0.5 then way.Unit else V(0, 0, 1)
	local from = (hand or (at - way * 8 + UP * 3)) + way * 1.2 + UP * 0.3
	local pace = math.max(0.15, event.when - (event.from or event.when - FLIES)) / FLIES
	local bow = 2.6 + 0.10 * (at - from).Magnitude
	local calm = Fx.calm()
	local floor = lying(at, normal, way)
	local blob: Fx.Model, crown: Fx.Model, inner: Fx.Model
	local beads: { BasePart } = {}
	local shade: BasePart, shaded: Decal, ring: BasePart, rung: Decal
	local blots: { { part: BasePart, way: Vector3, size: number } } = {}
	local sizes, heard = { 0.72, 0.5, 0.34 }, GearFxGlue.Sound
	local function along(u: number): Vector3
		return from:Lerp(at + normal * 0.9, u) + UP * bow * 4 * u * (1 - u)
	end
	local cast: Fx.Cast
	cast = Fx.start(`Splat {event.by} {math.round(at.X)} {math.round(at.Z)}`, event.when, 3.4, function(t)
		if not blob then
			blob = Fx.model(cast, "GearGlueBlob") or Fx.plain(cast, { { "Blob", V(1.3, 1.3, 2.4), V(0, 0.65, 0), GLUE, LUMPY } }, V(1.3, 1.2, 3.1))
			crown = Fx.model(cast, "GearGlueCrown") or Fx.plain(cast, { { "Crown", V(3, 5.2, 5.2), V(0, 1.5, 0), GLUE, Enum.PartType.Cylinder } }, V(5.8, 4.6, 5.5))
			inner = Fx.model(cast, "GearGlueCrown") or Fx.plain(cast, { { "Crown", V(3.4, 3.6, 3.6), V(0, 1.7, 0), GLUE, Enum.PartType.Cylinder } }, V(5.8, 4.6, 5.5))
			for i, size in sizes do
				beads[i] = Fx.part(cast, "Bead", Vector3.one * size, GLUE)
				;(beads[i] :: any).Shape = Enum.PartType.Ball
			end
			shade, shaded = plate(cast, "Shade", "GlueShade")
			ring, rung = plate(cast, "Ring", "GlueRing")
			for i = 1, 6 do -- blots that stay where they fall
				local ball = Fx.part(cast, "Blot", Vector3.one, GLUE)
				;(ball :: any).Shape = Enum.PartType.Ball
				ball.Transparency = 1
				local a = (roll(cast.seed, i) - 0.5) * 2.6 + (if i % 3 == 0 then math.pi else 0)
				blots[i] = { part = ball, way = CFrame.Angles(0, a, 0):VectorToWorldSpace(way) * radius * (1.25 + 0.55 * roll(cast.seed, i + 8)), size = (0.42 + 0.45 * roll(cast.seed, i + 4)) * big }
			end
		end
		Fx.beat(cast, t, -FLIES * pace, "squirt", function()
			heard("GlSquirt", from, 0.6, 40)
			drops(CFrame.new(from, from + way) * CFrame.Angles(-math.pi / 2, 0, 0), cast, 5, 0.34, N(9, 20), 24, N(0.25, 0.4))
		end)
		Fx.beat(cast, t, -0.33 * pace, "fly", function()
			heard("GlFly", along(0.4), 0.35, 40)
		end)
		-- In a bow, stretched in front. Just above the floor it hangs for three frames, flat below
		local s = t / pace
		local u = keys(s, { -0.45, 0, -0.06, 0.945, -0.015, 0.965, 0, 1 })
		local here = along(u)
		local hangs = span(s, -0.075, -0.05)
		local swells = 1.35 * big ^ 0.5 * (if s < -0.36 then over((s + 0.45) / 0.09, 2.2) else 1)
		local clear = if t >= 0 or s < -0.45 then 1 else 0
		local face = along(math.min(1, u + 0.03)) - here
		local turn = CFrame.lookAlong(here, (if face.Magnitude > 0.01 then face.Unit else way):Lerp(way, hangs))
		local wobble = if calm then 0 else 0.12 * math.sin(s * 44)
		Fx.pose(blob, turn * CFrame.new(0, -0.6 * swells, 0), swells * (1 + 0.3 * hangs - wobble * 0.5), swells * (1 - 0.34 * hangs + wobble), clear)
		for i, bead in beads do
			local behind = math.max(0, u - 0.05 - 0.055 * i)
			bead.CFrame = CFrame.new(along(behind) - UP * 0.3 * i * behind)
			bead.Transparency = if clear == 1 or u < 0.06 * i then 1 else 0
			bead.Size = Vector3.one * sizes[i] * swells * (1 + 0.15 * math.sin(s * 50 + i))
		end
		local near = span(s, -0.38, -0.02)
		local dark = (5.5 - 3.1 * near) * big
		shade.Size, shade.CFrame = V(dark, 0.05, dark), floor * CFrame.new(0, 0.05, 0)
		shaded.Color3, shaded.Transparency = Color3.fromHex("2A1606"), if t < 0 and s > -0.4 then 0.95 - 0.7 * near else 1
		-- Flat in two frames, then a crown that holds still, and falls into itself
		if t < 0 or t > 0.42 or calm then
			Fx.pose(crown, floor, 0.02, 0.02, 1)
			Fx.pose(inner, floor, 0.02, 0.02, 1)
		else
			local wide = big * keys(t, { 0, 0.85, 0.018, 1.25, 0.05, 0.94, 0.12, 1, 0.2, 1.1, 0.42, 1.5 })
			local tall = big ^ 0.6 * keys(t, { 0, 0.12, 0.018, 0.16, 0.05, 1.08, 0.075, 1, 0.135, 1.02, 0.22, 0.72, 0.42, 0.05 })
			Fx.pose(crown, floor * CFrame.Angles(0, cast.seed, 0), wide * 1.08, tall, 0)
			Fx.pose(inner, floor * CFrame.Angles(0, cast.seed + 0.45, 0), wide * 0.72, tall * (if t < 0.12 then 1.18 else 0.86), 0) -- thinner inside, higher, and the first to fall
		end
		Fx.beat(cast, t, 0, "splat", function()
			heard("GlSplat", at, 0.9, 80)
			if not calm then
				local lean = CFrame.lookAlong(at + normal * 0.7, way) * CFrame.Angles(-0.55, 0, 0)
				drops(lean, cast, 5, 1.5 * big, N(24, 40), 38, N(0.5, 0.8))
				drops(lean, cast, 13, 0.8 * big, N(26, 52), 52, N(0.5, 0.9))
				drops(lean, cast, 22, 0.36 * big, N(20, 62), 66, N(0.4, 0.9))
			end
		end)
		Fx.beat(cast, t, 0.15, "creep", function()
			heard("GlCreep", at, 0.5, 45)
		end)
		if (mine or (root and not Fx.far(at))) and t >= 0 and t < 0.3 and (workspace.CurrentCamera.CFrame.Position - at).Magnitude < 34 then
			Fx.push(keys(t, { 0, -2.6, 0.05, -1.2, 0.12, 1.1, 0.3, 0 }) * (if mine then 1 else 0.6), 0)
		end
		local wave = span(t, 0, 0.34)
		local size = radius * (0.9 + 2.3 * out(wave, 2.5))
		ring.Size, ring.CFrame = V(size, 0.05, size), floor * CFrame.new(0, 0.07, 0)
		rung.Transparency = if t < 0 then 1 else 0.1 + 0.9 * soft(wave)
		for i, blot in blots do
			local v = span(t, 0.01, 0.34 + 0.03 * i)
			local lands = (at + blot.way) + UP * 7 * big ^ 0.5 * v * (1 - v)
			local down = Fx.span(v, 0.97, 1)
			local shrinks = blot.size * (1 - soft(span(t, 2.5 + 0.1 * i, 3.3)))
			local slap = if down >= 1 then 1 + 0.5 * math.exp(-(t - 0.4) * 12) else 1
			local depth = -normal:Dot(blot.way) / math.max(0.5, normal.Y)
			blot.part.CFrame = lying(lands + UP * depth * v, normal, way)
			blot.part.Size = V(shrinks * (1 + 0.9 * down) * slap, math.max(0.05, shrinks * (1 - 0.66 * down)), shrinks * (1 + 0.9 * down) * slap)
			blot.part.Transparency = if t < 0 or shrinks < 0.05 then 1 else 0
		end
	end)
end
GearFxGlue.Hand = function(_: number): Vector3? -- set by GearShow
	return nil
end

function GearFxGlue.Off(event: any)
	local at = event.at :: Vector3
	Fx.stop(`Splat {event.by} {math.round(at.X)} {math.round(at.Z)}`)
end

-- Somebody is stuck --------------------------------------------------------------------------------------------------------------------------

-- Pulls with the whole body: bent forward, arms ahead, and one foot that wants to come along.
local TUG = {
	Root = CFrame.Angles(-0.38, 0, 0), Waist = CFrame.Angles(-0.3, 0, 0), Neck = CFrame.Angles(0.45, 0, 0),
	LeftHip = CFrame.Angles(-0.25, 0, 0), RightHip = CFrame.Angles(1.05, 0, 0.1), LeftKnee = CFrame.Angles(-0.05, 0, 0), RightKnee = CFrame.Angles(-1.0, 0, 0),
	LeftShoulder = CFrame.Angles(1.5, 0, -0.5), RightShoulder = CFrame.Angles(1.1, 0, 0.7), LeftElbow = CFrame.Angles(0.5, 0, 0), RightElbow = CFrame.Angles(0.8, 0, 0),
	LeftAnkle = CFrame.Angles(0.5, 0, 0), RightAnkle = CFrame.Angles(-0.35, 0, 0),
} :: Poses.Pose

type Tug = { at: number, strong: number }
-- When it pulls: every half second and a little, each time harder. The last one is at the end, and that one works.
local function pulls(seconds: number): { Tug }
	local count, list = math.max(1, math.floor((seconds - 0.15) / 0.62 + 0.5)), {}
	for i = 1, count do
		table.insert(list, { at = 0.2 + (seconds - 0.5) * (i / count) ^ 1.15 * (if i == count then 1 else 0.96), strong = 0.35 + 0.65 * i / count })
	end
	return list
end
local function strain(list: { Tug }, t: number): number -- 0 is slack, 1 as far as it goes
	local most = 0
	for i, one in list do
		local u = t - one.at
		if u > 0 then
			most = one.strong * (if i == #list then keys(u, { 0, 0, 0.13, 1, 0.3, 1.12 }) else keys(u, { 0, 0, 0.11, 1, 0.24, 0.93, 0.36, 0.12, 0.48, 0 }))
		end
	end
	return most
end

local held = 0
function GearFxGlue.Hold(event: any)
	local player = if event.who then Players:GetPlayerByUserId(event.who) else nil
	local body = event.body :: Model?
	local pool = event.at :: Vector3
	if Fx.far(pool) or (not player and not body) then
		return
	end
	local own = player ~= nil and player == Players.LocalPlayer
	if held >= BODIES and not own then
		return
	end
	-- Where its feet are, how wide it stands and how high it is
	local wide, high, sole = 1.1, 4.6, 3
	local function stands(): CFrame?
		if player then
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			return if root then root.CFrame * CFrame.new(0, -sole, 0) else nil
		end
		local root = body and body.Parent and (body.PrimaryPart or body:FindFirstChildWhichIsA("BasePart")) :: BasePart?
		return if root then root.CFrame * CFrame.new(0, -root.Size.Y / 2, 0) else nil
	end
	if player then
		local human = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if human and root and human.HipHeight and human.HipHeight > 0.5 then
			sole = human.HipHeight + root.Size.Y / 2
			wide, high = 1.1 * sole / 3, 4.6 * sole / 3
		end
	elseif body then
		local root = (body.PrimaryPart or body:FindFirstChildWhichIsA("BasePart")) :: BasePart?
		if not root then
			return
		end
		wide, high = math.clamp(math.max(root.Size.X, root.Size.Z * 0.6) / 2, 0.7, 7), math.clamp(root.Size.Y, 1.5, 26)
	end
	local first = stands()
	if not first then
		return
	end
	local thick = math.clamp(wide / 1.1, 0.75, 3.4) ^ 0.75
	local reach = ((event.radius or 4.5) :: number) * 0.84
	local calm = Fx.calm()
	local seconds = math.max(0.45, event.stops - event.when)
	local list = pulls(seconds)
	local strings: { { beam: Beam, from: Attachment, to: Attachment, side: number, up: number, far: number, snaps: number, size: number, torn: boolean } } = {}
	local lumps: { Fx.Model } = {}
	local prints: { { part: BasePart, art: Decal, at: number } } = {}
	local stepped, steps = first.Position, 0
	local edge: ImageLabel?
	local few = calm or (Fx.few(10) < 7)
	local heard = GearFxGlue.Sound
	local away = (first.Position - pool) * FLAT
	away = if away.Magnitude > 0.8 then away.Unit else first.LookVector * FLAT
	local pull = 0
	local free = false
	local cast: Fx.Cast
	held += 1
	cast = Fx.start(`Stuck {event.who or tostring(body)}`, event.when, seconds + 3.2, function(t)
		local feet = stands()
		if not feet then
			Fx.stop(cast.name)
			return
		end
		local seen = not Fx.own(player)
		if #strings == 0 then
			local count = if few then 4 else 8
			for i = 1, count do
				local from, to = Fx.spot(cast, feet), Fx.spot(cast, feet)
				local size = ({ 1.5, 0.95, 1.25, 0.8, 1.1, 0.7, 1.35, 0.85 })[i] * thick * (if player then 1.35 else 1.15)
				local beam = Fx.beam(cast, "GlueString", from, to, { Width0 = size, Width1 = size, LightInfluence = 0.55, ZOffset = 0.05 })
				beam.Enabled = false
				-- The thin ones first, and the thickest at the very end
				local order = ({ 8, 4, 6, 2, 5, 1, 7, 3 })[i] / 8
				strings[i] = { beam = beam, from = from, to = to, side = ({ -0.35, 0.3, 0.75, -0.8, 0.05, -0.15, -0.6, 0.55 })[i], up = high * (if player then 1.2 else 1) * ({ 0.40, 0.55, 0.26, 0.33, 0.50, 0.14, 0.18, 0.44 })[i], far = (if i == 6 then -1.5 else ({ 2.1, 3.1, 1.3, 1.7, 2.7, 1, 1.1, 2.3 })[i] + 0.5 * roll(cast.seed, i + 6)) * thick, snaps = seconds - 0.34 * (1 - order), size = size, torn = false }
			end
			for i = 1, 2 do
				lumps[i] = lump(cast)
			end
			for i = 1, 5 do
				local part, art = plate(cast, "Print", "GluePrint")
				prints[i] = { part = part, art = art, at = -9 }
			end
			local home = own and player and player:FindFirstChild("PlayerGui")
			if home then
				local gui, image = Instance.new("ScreenGui"), Instance.new("ImageLabel")
				gui.Name, gui.IgnoreGuiInset, gui.DisplayOrder, gui.ResetOnSpawn = "GearGlue", true, 1, false
				image.BackgroundTransparency, image.Image, image.AnchorPoint = 1, Art.of("FxGlueEdge.png"), Vector2.new(0.5, 1)
				image.Position, image.Size, image.ImageTransparency = UDim2.fromScale(0.5, 1.6), UDim2.fromScale(1.04, 0.52), 1
				image.Parent, gui.Parent, edge = gui, home, image
				table.insert(cast.undo, function()
					gui:Destroy()
				end)
			end
		end
		-- Free before the time was over: the server has let go of them
		if player and not free and t > 0.35 and t < seconds - 0.35 and not player:GetAttribute("Stuck") then
			for _, one in strings do
				one.snaps -= seconds - t
			end
			seconds = t
		end
		local snapped = t >= seconds
		pull = if snapped then (if calm then 0 else keys(t - seconds, { 0, 1.1, 0.05, 1.5, 0.16, -0.35, 0.3, 0.08, 0.4, 0 })) else strain(list, t) * (if calm then 0.5 else 1)
		local shiver = if calm or snapped or pull < 0.55 then 0 else 0.035 * math.sin(t * 75) * pull
		-- It leans away from the middle of the puddle, over its own feet
		local axis = UP:Cross(away)
		local lean = if pull == 0 then CFrame.identity else CFrame.fromAxisAngle(axis, (0.36 * pull + shiver) / (if high > 12 then 1.7 else 1))
		if body then
			Fx.Tugs[body] = if snapped and t > seconds + 0.45 then nil else lean + away * wide * 0.30 * pull
		end
		local function onto(x: number, y: number, z: number): Vector3
			return feet.Position + lean:VectorToWorldSpace(V(x, y, z)) + away * wide * 0.30 * pull
		end
		if edge then
			local up = if snapped then 1.18 + 0.5 * soft((t - seconds) / 0.16) else 1.5 - 0.42 * out(t / 0.16) - 0.06 * pull
			edge.Position, edge.ImageTransparency = UDim2.fromScale(0.5 + shiver * 0.06, up), if t > seconds + 0.18 then 1 else 0
		end
		-- The glue climbs the feet with a slap
		for i, model in lumps do
			local side = if i == 1 then -1 else 1
			local grows = keys(t, { 0, 0.3, 0.07, 1.25, 0.14, 0.9, 0.22, 1 })
			local spot, stays = feet * CFrame.new(side * wide * 0.52, 0, 0.1 * wide), true
			local size = 0.56 * thick
			if t > seconds then
				local foot = if player then player.Character and (player.Character:FindFirstChild("RightFoot") or player.Character:FindFirstChild("Right Leg")) :: BasePart? else nil
				stays = i == 2 and foot ~= nil and t < seconds + 2.9
				if foot then -- one lump goes along on the shoe
					spot = foot.CFrame * CFrame.new(0, -foot.Size.Y / 2 - 0.12, 0)
					size *= 0.62 * (1 - soft(span(t, seconds + 2.2, seconds + 2.9)))
				end
			end
			Fx.pose(model, spot, size * (1 + 0.12 * math.max(0, pull)), size * grows * (1 + 0.45 * math.max(0, pull)), if seen and stays and t >= 0 then 0 else 1)
		end
		for i, one in strings do
			-- They trail behind it, from its back and its legs into the puddle, and one stands in front
			local base = feet.Position - away * (wide * 0.5 + one.far) + axis * one.side * (wide * 1.3 + one.far * 0.25)
			local off = (base - pool) * FLAT
			base = pool + (if off.Magnitude > reach then off.Unit * reach else off) + UP * TOP * 0.5
			local holds = onto(0, one.up, 0) + lean:VectorToWorldSpace(axis * one.side * wide * 0.62 - away * wide * (if one.far < 0 then -0.35 else 0.42))
			local u = t - one.snaps
			local starts = 0.04 + 0.03 * i
			if not seen or t < starts or u > 0.2 then
				one.beam.Enabled = false
			elseif u < 0 then
				local climbs = out(span(t, starts, starts + 0.13), 2)
				local top = base:Lerp(holds, climbs)
				local long = (top - base).Magnitude
				local slack = math.max(0, 1 - pull * 1.5)
				-- Longer and thinner when the body pulls, and sagging when it gives up
				one.from.WorldCFrame = CFrame.fromMatrix(top, (base - top).Unit:Lerp(-UP, 0.5 * slack + 0.15), axis)
				one.to.WorldCFrame = CFrame.fromMatrix(base, ((base - top) * FLAT + UP * -0.4 * long * (0.35 + slack)).Unit, axis)
				one.beam.CurveSize0, one.beam.CurveSize1 = long * 0.34, long * (0.22 + 0.25 * slack)
				local thin = 1 / (1 + 0.55 * math.max(0, pull) * (if u > -0.12 then 1.6 else 1))
				one.beam.Width0, one.beam.Width1 = one.size * 0.85 * thin, one.size * 1.1 * (0.55 + 0.45 * thin)
				one.beam.Enabled = true
			else -- it lets go at the top and whips back into the puddle
				if not one.torn then
					one.torn = true
					one.beam.Texture = Art.of("FxGlueTorn.png")
					local from = one.from
					one.from, one.to = one.to, from
					one.beam.Attachment0, one.beam.Attachment1 = one.from, one.to
					drops(CFrame.new(holds), cast, 3, 0.34 * thick, N(7, 16), 90, N(0.3, 0.5))
				end
				local back = out(u / 0.18, 1.7)
				local tip = base + (holds - base) * (0.82 * (1 - back)) + axis * math.sin(u * 42 + i) * 0.5 * thick * (1 - back)
				one.from.WorldCFrame = CFrame.fromMatrix(base - UP * 0.1, (UP + (holds - base).Unit).Unit, axis)
				one.to.WorldCFrame = CFrame.fromMatrix(tip + UP * 0.05, (tip - base + UP * 0.1).Unit, axis)
				one.beam.CurveSize0, one.beam.CurveSize1 = (tip - base).Magnitude * 0.3, (tip - base).Magnitude * 0.3
				one.beam.Width0, one.beam.Width1 = one.size * 1.1, one.size * 0.9
				one.beam.Enabled = true
				Fx.beat(cast, t, one.snaps + 0.15, `ring{i}`, function()
					ripple(base, 2.4 * thick, 0.6)
				end)
			end
		end
		Fx.beat(cast, t, 0, "step", function()
			heard("GlStep", feet.Position, 0.6, 45)
			ripple(feet.Position, 4.2 * thick, 1)
			if seen then
				drops(CFrame.new(feet.Position + UP * 0.6), cast, 7, 0.45 * thick, N(10, 22), 62, N(0.35, 0.6))
			end
		end)
		for i, one in list do
			Fx.beat(cast, t, one.at, `tug{i}`, function()
				if not snapped then
					heard("GlStretch", feet.Position, 0.3 + 0.3 * one.strong, 40)
					ripple(feet.Position, (2.6 + 2 * one.strong) * thick, one.strong)
					if own then
						GearFxGlue.Step(0.5 + one.strong)
					end
				end
			end)
		end
		if snapped then
			if not free then
				free = true
				stepped = feet.Position
			end
			Fx.beat(cast, t, seconds, "snap", function()
				heard("GlSnap", feet.Position, 0.8, 60)
				ripple(feet.Position, 5.5 * thick, 1.4)
				if seen then
					local spot = Fx.spot(cast, CFrame.new(feet.Position + UP * math.min(1.2, high * 0.2) + away * wide))
					Fx.throw(spot, "GearPop", 1, { Color = MINT, Lifetime = 0.2, Speed = 0, LightInfluence = 0.1, ZOffset = 1.4, Size = S({ K(0, 0.8 * thick), K(0.3, 2.7 * thick), K(1, 1.9 * thick) }) })
					drops(CFrame.new(feet.Position + UP * 0.5), cast, 9, 0.5 * thick, N(14, 30), 60, N(0.4, 0.7))
				end
			end)
			-- Each step leaves a pale print
			if player and steps < #prints and t < seconds + 2.9 and ((feet.Position - stepped) * FLAT).Magnitude > 2.4 and math.abs(feet.Position.Y - stepped.Y) < 1.5 then
				local way = ((feet.Position - stepped) * FLAT).Unit
				local hit = Fx.ray(feet.Position + UP, UP * -2.5)
				steps += 1
				stepped = feet.Position
				if hit then
					local one = prints[steps]
					one.at = t
					one.part.Size = V(1.35 * wide, 0.05, 1.35 * wide)
					one.part.CFrame = lying(hit.Position + hit.Normal * (0.03 + 0.004 * steps), hit.Normal, way) * CFrame.new((if steps % 2 == 0 then -0.5 else 0.5) * wide, 0, 0)
				end
			end
		end
		for i, one in prints do
			one.art.Transparency = if one.at < 0 then 1 else 0.12 * i - 0.05 + (1.05 - 0.12 * i) * soft(span(t, seconds + 1.7 + 0.15 * i, seconds + 2.9))
		end
	end)
	table.insert(cast.undo, function()
		held -= 1
		if body then
			Fx.Tugs[body] = nil
		end
	end)
	if player and not calm and not Fx.own(player) then -- the joints are set after the animations. In the own eyes the view would swing along
		local character = player.Character :: Model
		local link = RunService.Stepped:Connect(function()
			if character.Parent and pull > 0.02 then
				Poses.apply(character, TUG, math.min(1, pull))
			end
		end)
		table.insert(cast.undo, function()
			link:Disconnect()
		end)
	end
end

-- A giant takes it along ---------------------------------------------------------------------------------------------------------------------

function GearFxGlue.Giant(event: any)
	local at, big = event.at :: Vector3, ((event.radius or 4.5) :: number) / 4.5
	GearFxGlue.Trod = event.when
	for part, one in lies do -- what lay there is now under the shoe
		if ((one.at.Position - at) * FLAT).Magnitude < 1 then
			Fx.stop(one.cast.name)
		end
	end
	if Fx.far(at) then
		return
	end
	local map, giant, side, near = workspace:FindFirstChild("ContractMap"), nil :: BasePart?, "FootL", 40
	for _, part in if map then map:GetChildren() else {} do
		for _, name in { "FootL", "FootR" } do
			local foot = part:GetAttribute(name) :: Vector3?
			local far = if foot then ((foot - at) * FLAT).Magnitude else math.huge
			if far < near then
				giant, side, near = part :: BasePart, name, far
			end
		end
	end
	local heard, calm = GearFxGlue.Sound, Fx.calm()
	local sheet: Fx.Model, rest: Fx.Model, drip: Fx.Model
	local strings: { { beam: Beam, from: Attachment, to: Attachment, out: Vector3, snaps: number } } = {}
	local lumps: { { model: Fx.Model, way: Vector3, from: Vector3, late: number } } = {}
	local highest = 0
	local cast: Fx.Cast
	cast = Fx.start(`Shoe {math.round(at.X)} {math.round(at.Z)}`, event.when, 2.6, function(t)
		if not sheet then
			sheet, rest = puddle(cast, "GearGluePuddle"), puddle(cast, "GearGluePuddle")
			drip = Fx.model(cast, "GearGlueCrown") or lump(cast)
			for i = 1, if calm then 4 else 6 do
				local from, to = Fx.spot(cast, CFrame.new(at)), Fx.spot(cast, CFrame.new(at))
				local beam = Fx.beam(cast, "GlueString", from, to, { LightInfluence = 0.75 })
				beam.Enabled = false
				local a = i * math.pi / 3 + roll(cast.seed, i)
				strings[i] = { beam = beam, from = from, to = to, out = V(math.sin(a), 0, math.cos(a)), snaps = 0.5 + 0.07 * ((i * 5) % 6) }
			end
			for i = 1, 4 do
				local a = i * 1.7 + cast.seed
				lumps[i] = { model = lump(cast), way = V(math.sin(a) * 7, 0, math.cos(a) * 7), from = at, late = 0.62 + 0.09 * i }
			end
		end
		local foot = (if giant and giant.Parent then giant:GetAttribute(side) else nil) :: Vector3?
		local lift = if foot then math.clamp(foot.Y - at.Y, 0, 26) else 0
		lift = math.max(lift, if foot == nil then 0 else 9 * soft(span(t, 0.16, 0.7))) -- even when this foot stands, its edge peels up
		highest = math.max(highest, lift)
		local under = if foot then V(foot.X, at.Y + lift, foot.Z) else at
		local press = keys(t, { 0, 1, 0.05, 0.25, 0.14, 0.35, 0.3, 1 })
		-- One sheet that hangs from the sole, gets narrow, and tears
		local torn = soft(span(t, 0.62, 0.78))
		local hangs = math.min(1, lift / 6)
		Fx.pose(sheet, CFrame.new(under - UP * 0.45 * big) * CFrame.Angles(0.03 * math.sin(t * 13), 0.4, 0.04 * math.sin(t * 17)), big * (1.12 - 0.3 * hangs) * (1 - 0.2 * torn), big * press * 1.2, if t < 0 or t > 2.3 then 1 else 0)
		-- What hangs down from it in points is the crown, upside down
		local long = if t < 0.14 then 0 else hangs * keys(t, { 0.14, 0.5, 0.5, 1.55, 0.66, 1.7, 0.76, 0.75, 0.95, 1, 1.9, 0.7 })
		Fx.pose(drip, CFrame.new(under - UP * 0.3 * big) * CFrame.Angles(math.pi, 0, 0), big * 1.35 * (1 - 0.25 * hangs), math.max(0.02, big ^ 0.7 * long), if long < 0.05 or t > 2.3 then 1 else 0)
		Fx.pose(rest, CFrame.new(at) * CFrame.Angles(0, 2.1, 0), big * (0.66 - 0.4 * soft(span(t, 1.4, 2.5))), big * 0.5 * (1 - 0.8 * soft(span(t, 1.4, 2.5))), if t < 0.2 or t > 2.5 then 1 else 0)
		for i, one in strings do
			local base, top = at + one.out * 2.9 * big + UP * 0.3, under + one.out * 2.2 * big - UP * big
			local u = t - one.snaps
			if t < 0.14 or u > 0 then
				one.beam.Enabled = false
			else
				local long = (top - base).Magnitude
				one.from.WorldCFrame, one.to.WorldCFrame = CFrame.fromMatrix(top, (-UP - one.out * 0.4).Unit, one.out:Cross(UP)), CFrame.fromMatrix(base, (-UP + one.out * 0.5).Unit, one.out:Cross(UP))
				one.beam.CurveSize0, one.beam.CurveSize1 = long * 0.3, long * 0.3
				one.beam.Width0 = 3.4 * big / (1 + long * 0.06)
				one.beam.Width1 = one.beam.Width0 * 1.25
				one.beam.Enabled = long > 0.6
			end
			Fx.beat(cast, t, one.snaps, `snap{i}`, function()
				drops(CFrame.new(base:Lerp(top, 0.5)), cast, 4, 1.1 * big, N(10, 26), 90, N(0.4, 0.8))
			end)
		end
		for _, one in lumps do
			local u = t - one.late
			if u < 0 then
				one.from = under - UP * 1.5 * big
				Fx.pose(one.model, CFrame.new(one.from), 0.02, 0.02, 1)
			else
				local falls = one.from + one.way * u - UP * 60 * u * u
				local down = falls.Y <= at.Y
				local size = big * 0.8 * (1 - soft(span(t, 1.7, 2.5)))
				Fx.pose(one.model, CFrame.new(V(falls.X, math.max(at.Y, falls.Y), falls.Z)), size * (if down then 1.35 else 0.8), size * (if down then 0.6 else 1.5), if size < 0.05 then 1 else 0)
			end
		end
		Fx.beat(cast, t, 0.02, "tread", function()
			heard("GlStep", at, 0.9, 90)
			drops(CFrame.new(at + UP * 0.6), cast, 16, 1.2 * big, N(22, 46), 74, N(0.5, 0.9))
		end)
		Fx.beat(cast, t, 0.2, "peel", function()
			heard("GlStretch", at, 0.9, 90)
		end)
		Fx.beat(cast, t, 0.7, "tear", function()
			heard("GlSnap", at + UP * 4, 0.9, 100)
			drops(CFrame.new(under), cast, 14, 1.3 * big, N(10, 30), 120, N(0.6, 1.1))
		end)
	end)
end

return GearFxGlue
