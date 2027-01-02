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
local GLUE, THICK, PALE, MINT = Color3.fromHex("DDAE62"), Color3.fromHex("B8741F"), Color3.fromHex("FFF0CC"), Color3.fromHex("7CF0C0")
local MADE, TOP, LOW = 4.4, 0.55, 0.37 -- of the finished puddle: half as wide as it is, how high its rim is, and its thin middle
local AGES = 2 -- seconds in which it dries at the end
local FLIES = 0.45 -- seconds in the air, which the flight is made for
local BODIES = 4 -- more than these are not drawn with strings
local RIM, MIDDLE, CLEAR = 0.12, 0.27, 0.56 -- how much of the floor shows through the thick rim, the thin middle and a bubble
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
-- One of the smaller models round its own origin, or something plain of that size in its place.
local function bit(cast: Fx.Cast, name: string, size: Vector3, at: Vector3, color: Color3): Fx.Model
	return Fx.model(cast, name) or Fx.plain(cast, { { "Bit", size, at, color } }, size)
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

local function lay(part: BasePart)
	local lands, till = part:GetAttribute("Lands") :: number, part:GetAttribute("Until") :: number
	local big = ((part:GetAttribute("Radius") or 4.5) :: number) / 4.5
	local normal = (part:GetAttribute("Normal") or UP) :: Vector3
	local spot = part.Position
	local calm = Fx.calm()
	local few = Fx.few(10) < 7 -- a phone draws one bubble and one form
	local down = normal * FLAT -- the longest finger runs down the slope
	local turn = roll(lands % 91, 3) * math.pi * 2
	local way = if down.Magnitude > 0.06 then down.Unit else V(math.sin(turn), 0, math.cos(turn))
	local middle = lying(spot, normal, -way) -- its longest finger is at +Z
	local lasts = till - lands
	local wet: Fx.Model, thin: Fx.Model, first: Fx.Model, dry: Fx.Model
	local shade: BasePart, shaded: Decal
	local bubbles: { { shell: Fx.Model, shine: Fx.Model, at: Vector3, from: number, stays: number, size: number, popped: boolean } } = {}
	local notes: { { model: Fx.Model, at: CFrame } } = {}
	local gleams: { Fx.Model } = {}
	local one: Lies
	local cast: Fx.Cast
	local function skin(x: number, z: number, high: number): Vector3
		return (middle * CFrame.new(x * big, high * big, z * big)).Position
	end
	local function rises(i: number, from: number): Vector3 -- where the next bubble comes up, each on its own side
		local a, far = i * 2.6 + cast.seed + 1.7 * roll(from, i), 1.0 + 1.1 * roll(from, i + 3)
		return skin(math.sin(a) * far, math.cos(a) * far, LOW)
	end
	cast = Fx.start(`Glue {math.round(spot.X)} {math.round(spot.Z)} {lands}`, lands, lasts + 0.35, function(t)
		if not wet then
			wet, first, dry = puddle(cast, "GearGluePuddle"), puddle(cast, "GearGluePuddle"), puddle(cast, "GearGlueDry")
			thin = bit(cast, "GearGlueCore", V(6.6, 0.08, 6.6), V(0, 0.3, 0), GLUE)
			gleams = { bit(cast, "GearGlueGleam", V(0.3, 0.02, 1.2), V(0.9, 0.55, 2.9), PALE), bit(cast, "GearGlueGleamB", V(1.2, 0.02, 0.3), V(-2.4, 0.55, 1), PALE) }
			shade, shaded = plate(cast, "Shade", "GlueShade")
			for i = 1, 3 do
				local ring, art = plate(cast, "Ring", "GlueRing")
				one.rings[i] = { part = ring, art = art, from = -9, wide = 1, at = spot }
			end
			for i = 1, 2 do
				local from = ({ 0.5, 1.1 })[i]
				bubbles[i] = { shell = bit(cast, "GearGlueBubble", V(1.7, 0.86, 1.7), V(0, 0.43, 0), PALE), shine = bit(cast, "GearGlueBubbleGleam", V(0.3, 0.02, 0.3), V(0.3, 0.86, 0.3), PALE), at = spot, from = from, stays = 3.2 + 2.5 * roll(cast.seed, i), size = ({ 1.15, 0.72 })[i], popped = false }
				bubbles[i].at = rises(i, from)
			end
			for i = 1, 2 do -- forms that lay there and stick to it
				local a, far = i * 3.0 + 0.9 + cast.seed, 1.7 + 0.5 * roll(cast.seed, i + 5)
				notes[i] = { model = bit(cast, "GearGlueNote", V(1.3, 0.05, 1), V(0, 0.15, 0), Fx.IVORY), at = middle * CFrame.new(math.sin(a) * far * big, (LOW - 0.02) * big, math.cos(a) * far * big) * CFrame.Angles(0.12 * (roll(cast.seed, i + 11) - 0.5), a * 1.7, 0.2 * (roll(cast.seed, i + 15) - 0.5)) }
			end
		end
		local now = cast.when + t
		if Fx.far(spot) or t < 0 then
			for _, model in { wet, thin, first, dry, gleams[1], gleams[2], notes[1].model, notes[2].model, bubbles[1].shell, bubbles[1].shine, bubbles[2].shell, bubbles[2].shine } do
				Fx.hide(model)
			end
			shaded.Transparency = 1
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
			local across, up = big * wide * (1 + breath + shake * 0.3), big * high * (1 + breath * 2 + shake)
			local scale = V(across, up, across)
			Fx.set(wet, middle, scale, 1 - comes * (1 - RIM))
			Fx.set(thin, middle, scale, 1 - comes * (1 - MIDDLE))
			Fx.hide(dry)
			-- The light of the lamps: it goes from one side of the rim to the other and back, and always lies on the skin
			local turns = if calm then 0.5 else 0.5 + 0.5 * math.sin((t - 0.6) * 1.15)
			local wakes = soft(span(t, 0.35, 0.8)) * (1 - soft(span(ages, -0.9, -0.1)))
			for i, gleam in gleams do
				local share = (if i == 1 then turns else 1 - turns) * wakes
				if wakes < 0.5 then
					Fx.hide(gleam)
				else
					Fx.set(gleam, middle, scale, 0.58 - 0.5 * share)
				end
			end
		else -- dull, cracked, and then it shrinks to flakes
			local pinch = keys(ages, { 0, 1, 0.16, 0.975, 0.3, 0.99, 0.7, 0.985, 1.2, 0.95 })
			local sinks = V(big * pinch, big * math.max(0.02, 1 - ages * 2.4), big * pinch)
			Fx.set(wet, middle, sinks, if ages < 0.3 then RIM else 1)
			Fx.set(thin, middle, sinks, if ages < 0.3 then MIDDLE else 1)
			for _, gleam in gleams do
				Fx.hide(gleam)
			end
			local flakes = big * pinch * (1 - 0.9 * gone)
			Fx.set(dry, middle * CFrame.Angles(0, 0.5 * gone, 0), V(flakes, big * 1.25 * (1 - 0.6 * gone), flakes), if ages < 0.12 or gone >= 1 then 1 else 0)
			Fx.beat(cast, ages, 1.3, "flakes", function()
				Fx.throw(Fx.spot(cast, middle * CFrame.new(0, 0.4, 0)), "GearScrap", 10, { Color = THICK, EmissionDirection = Enum.NormalId.Top, Speed = N(6, 15), SpreadAngle = Vector2.new(80, 80), Drag = 2, Acceleration = UP * -18, Lifetime = N(0.5, 0.9), Size = S(0.45 * big, 0.2) })
			end)
			Fx.beat(cast, ages, 1.92, "pip", function()
				GearFxGlue.Sound("GlDry", spot, 0.35, 30)
				Fx.throw(Fx.spot(cast, middle * CFrame.new(0, 0.5, 0)), "GearPop", 1, { Color = PALE, Lifetime = 0.15, Speed = 0, Size = S(0.5, 1.3), LightInfluence = 0.1 })
			end)
		end
		local early = not calm and t < 0.9
		if early then
			local across = big * keys(t, { 0, 0.3, 0.07, 0.62, 0.3, 0.68, 0.9, 0.6 })
			Fx.set(first, middle * CFrame.Angles(0, 2.5, 0), V(across, big * keys(t, { 0, 0.5, 0.08, 1.3, 0.35, 1.5, 0.9, 0.5 }), across), RIM)
		else
			Fx.hide(first)
		end
		shade.Size, shade.CFrame = V(MADE * 2.9 * big * wide, 0.05, MADE * 2.9 * big * wide), middle * CFrame.new(0, 0.03, 0) * CFrame.Angles(0, math.pi, 0) -- on a top side the upper edge of a picture is at +Z
		shaded.Color3, shaded.Transparency = Color3.fromHex("3A1E08"), 1 - 0.42 * comes * (1 - soft(span(ages, 0.9, 1.9)))
		for i, note in notes do
			if t < 0.3 + 0.1 * i or ages > 1.3 or (few and i == 2) then
				Fx.hide(note.model)
			else
				Fx.set(note.model, note.at * CFrame.new(0, if calm then 0 else 0.03 * math.sin(t * 1.3 + i), 0), Vector3.one * 0.92 * big ^ 0.5)
			end
		end
		-- Large clear bubbles. They swell out of it, tremble for a while, and burst
		for i, bubble in bubbles do
			local u = t - bubble.from
			local grown = if calm then 1 else over(u / 0.9, 1.1) * (1 + 0.015 * math.sin(t * 2.6 + i) + (if u > bubble.stays - 0.35 then 0.12 * soft((u - bubble.stays + 0.35) / 0.35) + 0.025 * math.sin(u * 60) else 0))
			if u < 0 or ages > -0.3 or (few and i == 2) then
				Fx.hide(bubble.shell)
				Fx.hide(bubble.shine)
			elseif u < bubble.stays or calm then
				local size = math.max(0.05, bubble.size * big ^ 0.75 * grown)
				local at = lying(bubble.at, normal, way) * CFrame.Angles(0, i * 2, 0)
				local scale = V(size, size * (if calm then 1 else 0.6 + 0.4 * math.min(1, u / 0.6)), size)
				Fx.set(bubble.shell, at, scale, CLEAR)
				Fx.set(bubble.shine, at, scale, 0.18)
			else
				Fx.hide(bubble.shell)
				Fx.hide(bubble.shine)
				if u < bubble.stays + 0.3 then
					ripple(bubble.at, bubble.size * 3.4, 0.4)
					drops(CFrame.new(bubble.at + normal * 0.5), cast, 5, 0.42 * big, N(8, 16), 55, N(0.3, 0.45))
				end
				bubble.from = t + 0.7 + 1.5 * roll(t, i)
				bubble.stays = 3.5 + 3 * roll(t, i + 3)
				bubble.at = rises(i, bubble.from)
			end
		end
		for _, ring in one.rings do
			local u = (now - ring.from) / 0.5
			ring.art.Transparency = if u < 0 or u >= 1 then 1 else 0.15 + 0.85 * soft(u)
			if u < 1 then
				local size = ring.wide * (0.45 + 1.1 * out(u, 2))
				ring.part.Size, ring.part.CFrame = V(size, 0.05, size), (middle - middle.Position) + (ring.at - normal * (ring.at - spot):Dot(normal) + normal * (LOW + 0.1) * big)
			end
		end
	end)
	one = { cast = cast, part = part, at = middle, big = big, shaken = -9, rings = {}, next = 0 }
	lies[part] = one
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
			lay(part :: BasePart)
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
	local blots: { { model: Fx.Model, way: Vector3, size: number } } = {}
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
				local a = (roll(cast.seed, i) - 0.5) * 2.6 + (if i % 3 == 0 then math.pi else 0)
				blots[i] = { model = bit(cast, "GearGlueBlot", V(0.9, 0.3, 0.9), V(0, 0.15, 0), GLUE), way = CFrame.Angles(0, a, 0):VectorToWorldSpace(way) * radius * (1.25 + 0.55 * roll(cast.seed, i + 8)), size = (0.42 + 0.45 * roll(cast.seed, i + 4)) * big }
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
		shade.Size, shade.CFrame = V(dark, 0.05, dark), floor * CFrame.new(0, 0.05, 0) * CFrame.Angles(0, math.pi, 0)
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
			if t < 0 or shrinks < 0.05 then
				Fx.hide(blot.model)
			else
				local across = shrinks * (0.9 + 0.9 * down) * slap
				Fx.set(blot.model, lying(lands + UP * depth * v, normal, way), V(across, shrinks * (2.4 - 1.5 * down), across), 0.06)
			end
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
	local reach = ((event.radius or 4.5) :: number) * 0.62
	local calm = Fx.calm()
	local seconds = math.max(0.45, event.stops - event.when)
	local list = pulls(seconds)
	local strings: { { model: Fx.Model, mound: Fx.Model, side: number, up: number, far: number, turn: number, snaps: number, size: number, torn: boolean } } = {}
	local tails: { { model: Fx.Model, from: number, at: Vector3, to: Vector3, size: number, hangs: boolean } } = {} -- what is left of the last two that snapped
	local nextTail = 0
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
	cast = Fx.start(`Stuck {event.who or Fx.id(body :: Model)}`, event.when, seconds + 3.2, function(t)
		local feet = stands()
		if not feet then
			Fx.stop(cast.name)
			return
		end
		local seen = not Fx.own(player)
		if #strings == 0 then
			-- The thin ones go first, one or two with each tug, and the thickest at the very end
			local count = if few then 4 else 6
			for i = 1, count do
				local rank = ({ 6, 3, 5, 1, 4, 2 })[i]
				if few then
					rank = ({ 4, 2, 3, 1 })[i]
				end
				local tug = list[math.clamp(math.ceil(rank / count * #list), 1, #list)]
				strings[i] = {
					model = bit(cast, "GearGlueString", V(0.35, 0.35, 4), V(0, 0, -2), GLUE), mound = bit(cast, "GearGlueMound", V(0.8, 0.9, 0.8), V(0, 0.45, 0), GLUE), side = ({ 0.6, -0.45, -0.95, 1.0, 0.05, 0.7 })[i], up = high * ({ 0.56, 0.47, 0.34, 0.30, 0.62, 0.20 })[i],
					far = ({ 0.95, 1.0, 0.8, 0.85, 1.0, 0.9 })[i], turn = ({ 0.55, -0.40, -1.15, 1.45, 0.08, 2.3 })[i] + 0.25 * (roll(cast.seed, i + 6) - 0.5), snaps = if rank == count then seconds else math.min(seconds - 0.05 * (count - rank), tug.at + 0.12 + 0.05 * (rank % 2)),
					size = ({ 1.35, 0.95, 1.2, 0.8, 1.05, 0.85 })[i] * thick ^ 0.8, torn = false,
				}
			end
			for i = 1, 4 do
				tails[i] = { model = bit(cast, "GearGlueTorn", V(0.3, 0.3, 2), V(0, 0, -1), GLUE), from = -9, at = feet.Position, to = feet.Position, size = 1, hangs = i % 2 == 0 }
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
			for i, one in strings do
				one.snaps = math.min(one.snaps, t + 0.03 * i)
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
			local size = if player then 0.76 * wide else 0.66 * thick
			if t > seconds then
				local foot = if player then player.Character and (player.Character:FindFirstChild("RightFoot") or player.Character:FindFirstChild("Right Leg")) :: BasePart? else nil
				stays = i == 2 and foot ~= nil and t < seconds + 2.9
				if foot then -- one lump goes along on the shoe
					spot = foot.CFrame * CFrame.new(0, -foot.Size.Y / 2 - 0.12, 0)
					size *= 0.5 * (1 - soft(span(t, seconds + 2.2, seconds + 2.9)))
				end
			end
			Fx.pose(model, spot, size * (1 + 0.12 * math.max(0, pull)), size * grows * (1 + 0.45 * math.max(0, pull)), if seen and stays and t >= 0 then 0.06 else 1)
		end
		for i, one in strings do
			-- They trail behind it, from its back and its legs into the puddle, and one stands in front
			-- Spread over the puddle behind it, like a fan, and never closer to the body than it is wide
			local open = CFrame.fromAxisAngle(UP, one.turn):VectorToWorldSpace(-away)
			local base = pool + open * reach * one.far
			local off = (base - feet.Position) * FLAT
			if off.Magnitude < wide * 1.15 then
				base += open * (wide * 1.15 - off.Magnitude)
				local out = (base - pool) * FLAT
				base = pool + (if out.Magnitude > reach * 1.2 then out.Unit * reach * 1.2 else out)
			end
			base += UP * (LOW - 0.13 * one.size)
			local holds = onto(0, one.up, 0) + lean:VectorToWorldSpace(axis * one.side * wide * 0.5 - away * wide * 0.36 * math.cos(one.turn))
			local u = t - one.snaps
			local starts = 0.04 + 0.03 * i
			if not seen or t < starts then
				Fx.hide(one.model)
				Fx.hide(one.mound)
			elseif u < 0 then
				local climbs = out(span(t, starts, starts + 0.16), 2)
				-- Longer and thinner when the body pulls, fat and lazy when it gives up
				local hard = math.max(0, pull)
				local thinner = one.size * (1 - 0.3 * hard - (if u > -0.14 then 0.3 * (1 + u / 0.14) else 0)) * (if calm then 1 else 1 + 0.05 * math.sin(t * 5 + i * 2) * (1 - hard))
				-- The puddle is pulled up under it
				local level = (holds - base) * FLAT
				local stand = CFrame.lookAlong(base, if level.Magnitude > 0.1 then level.Unit else away)
				local tall = one.size * (0.75 + 0.45 * hard) * climbs
				local peak = stand * CFrame.new(0, tall * 0.84, -tall * 0.23)
				Fx.set(one.mound, stand, V(one.size * (0.95 - 0.12 * hard), math.max(0.05, tall), one.size * (0.95 - 0.12 * hard)), 0.06)
				local tip = peak.Position:Lerp(holds, math.max(0.1, climbs))
				Fx.set(one.model, CFrame.lookAt(peak.Position, tip), V(thinner, thinner, (tip - peak.Position).Magnitude / 4), 0.06)
			else
				Fx.hide(one.model)
				if not one.torn then -- it snaps in the middle: one end whips into the puddle, the other hangs from the body
					one.torn = true
					for k, where in { base, holds } do
						nextTail = nextTail % #tails + 1
						local tail = tails[nextTail]
						tail.from, tail.at, tail.to, tail.size, tail.hangs = one.snaps, where, if k == 1 then holds else base, one.size, k == 2
					end
					drops(CFrame.new(base:Lerp(holds, 0.55)), cast, 6, 0.42 * thick, N(8, 19), 110, N(0.35, 0.6))
					if u < 0.25 and one.snaps < seconds - 0.05 then
						heard("GlSnap", holds, 0.35, 40)
					end
				end
				local sinks = soft(u / 0.5)
				if sinks >= 1 then
					Fx.hide(one.mound)
				else -- it falls back into the puddle
					Fx.set(one.mound, CFrame.lookAlong(base, away), V(one.size * (1 + 0.5 * sinks), one.size * 0.9 * (1 - sinks), one.size * (1 + 0.5 * sinks)), 0.06)
				end
				Fx.beat(cast, t, one.snaps + 0.15, `ring{i}`, function()
					ripple(base, 2.8 * thick, 0.6)
				end)
			end
		end
		for i, tail in tails do
			local u = t - tail.from
			if tail.from < 0 or u > 0.62 or not seen or calm then
				Fx.hide(tail.model)
			else
				local long = (tail.to - tail.at).Magnitude * (if tail.hangs then keys(u, { 0, 0.42, 0.1, 0.2, 0.2, 0.27, 0.62, 0.16 }) else keys(u, { 0, 0.55, 0.1, 0.24, 0.17, 0.32, 0.3, 0.2, 0.62, 0.03 }))
				local toward = (tail.to - tail.at).Unit:Lerp(if tail.hangs then -UP else UP, soft(u / 0.25) * 0.8) + axis * 0.5 * math.sin(u * 30 + i) * (1 - math.min(1, u / 0.5))
				local fat = tail.size * (1 - 0.7 * soft(span(u, 0.4, 0.62)))
				Fx.set(tail.model, CFrame.lookAt(tail.at, tail.at + toward), V(fat, fat, math.max(0.05, long / 2)), 0.06)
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
					one.part.CFrame = lying(hit.Position + hit.Normal * (0.03 + 0.004 * steps), hit.Normal, way) * CFrame.new((if steps % 2 == 0 then -0.5 else 0.5) * wide, 0, 0) * CFrame.Angles(0, math.pi, 0)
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
