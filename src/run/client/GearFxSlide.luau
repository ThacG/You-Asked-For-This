--!strict
-- The emergency slide, see vfx/GearSlide/BRIEF.md. It hangs on the unseen part in workspace.GearWorld, so whoever comes later sees it lie there
-- as well. Moment 0 is when it holds somebody, and from then on the server has a real floor under it. It is put together from straight pieces
-- and one rounded end, and each of them lies between two points of one line, so that waves and riders can bend it.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Client = script.Parent
local Fx = require(Client:WaitForChild("GearFx"))
local Poses = require(Client:WaitForChild("Poses"))

local GearFxSlide = {}

local V, CF, A, S, K, N = Vector3.new, CFrame.new, CFrame.Angles, NumberSequence.new, NumberSequenceKeypoint.new, NumberRange.new
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local RUBBER, LANE, LEATHER, BRASS = Color3.fromHex("E8641C"), Color3.fromHex("E9DEC8"), Color3.fromHex("4A2C28"), Color3.fromHex("C9953A")
local BEGINS = 0.8 -- seconds between the press and a slide that holds
local LANDS, OPENS, BREATH, ROLLS = -0.7, -0.68, -0.6, -0.52
local PIECE, LAST = 5, 5.47 -- how long a straight piece and the end were modelled
local TOP = 0.45 -- the lane over the line between both ends
local ROUND = 2.08 -- of the roll as it was modelled
local TIRED = 2 -- the last seconds in which it is out of breath
local WOUND, GONE = 0.5, 1.55 -- seconds after its time until it is rolled up, and until the case is gone
local span, soft, out, over, keys, roll = Fx.span, Fx.soft, Fx.out, Fx.over, Fx.keys, Fx.roll

GearFxSlide.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow
GearFxSlide.Hand = function(_: number): Vector3? -- set by GearShow
	return nil
end

type Slide = { cast: Fx.Cast, from: Vector3, to: Vector3, begins: number, stops: number, part: BasePart?, over: { at: number, flat: boolean }? }
local slides: { [string]: Slide } = {}

local function key(at: Vector3): string
	return `Slide {math.round(at.X)} {math.round(at.Y)} {math.round(at.Z)}`
end

-- Where somebody is on the line: how far along, how far beside it, and how high over it.
local function on(one: { from: Vector3, to: Vector3 }, at: Vector3): (number, number, number)
	local go = one.to - one.from
	local way = go.Unit
	local right = way:Cross(UP)
	right = if right.Magnitude > 0.01 then right.Unit else Vector3.xAxis
	local from = at - one.from
	return from:Dot(way), math.abs(from:Dot(right)), from:Dot(right:Cross(way))
end

-- People who ride on it -------------------------------------------------------------------------------------------------------------------------

local WHEE = {
	Root = CF(0, -1.45, 0.3) * A(0.25, 0, 0), Waist = A(-0.1, 0, 0), Neck = A(0.1, 0, 0), LeftHip = A(1.45, 0, -0.16), RightHip = A(1.3, 0, 0.2), LeftKnee = A(-0.2, 0, 0), RightKnee = A(-0.35, 0, 0),
	LeftShoulder = A(2.5, 0, -0.55), RightShoulder = A(2.7, 0, 0.5), LeftElbow = A(0.5, 0, 0), RightElbow = A(0.35, 0, 0), LeftAnkle = A(0.15, 0, 0), RightAnkle = A(0.15, 0, 0),
} :: Poses.Pose
type Rider = { share: number, at: number, slid: number, goes: boolean }

-- One slide ---------------------------------------------------------------------------------------------------------------------------------------

local function dusty(cast: Fx.Cast, at: CFrame, count: number, speed: NumberRange, size: number, wide: number, high: number)
	Fx.throw(Fx.spot(cast, at), "SlidePuff", count, { LightInfluence = 0.45, EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(wide, high), Speed = speed, Drag = 3.2, Lifetime = N(0.38, 0.72), Size = Fx.swell(0.3 * size, size, 0.8 * size, 0.3), Rotation = N(-12, 12), RotSpeed = N(-30, 30), Transparency = Fx.fade(0, 0.65), Acceleration = UP * 2 })
end

local function start(name: string, given: { from: Vector3, to: Vector3, pressed: number, begins: number, stops: number, by: number, part: BasePart? }): Slide
	local from, to = given.from, given.to
	local calm, heard = Fx.calm(), GearFxSlide.Sound
	local lite = calm or Fx.few(10) < 7 -- a phone
	local pace = math.max(0.2, given.begins - given.pressed) / BEGINS
	local long = math.max(4, (to - from).Magnitude)
	local base = CFrame.lookAt(from, to) + UP * TOP
	local ahead = ((to - from) * FLAT).Unit
	local lies = CFrame.lookAlong(from, ahead)
	local count = math.max(1, math.round((long - LAST) / PIECE))
	local stretch = long / (count * PIECE + LAST)
	local me = Players.LocalPlayer
	local mine = me ~= nil and given.by == me.UserId
	local one: Slide = nil :: any
	local cast: Fx.Cast
	local home: Model
	local pieces: { { model: Fx.Model, from: number, to: number, when: number, dust: boolean, low: Vector3? } } = {}
	local flats: { Fx.Model } = {}
	local wound: Fx.Model, box: Fx.Model, lid: Fx.Model
	local hose: { BasePart } = {}
	local jets: { { beam: Beam, a: Attachment, b: Attachment, at: number, side: number } } = {}
	local light: PointLight, lightAt: Attachment
	local hand: Vector3? = nil
	local case = lies
	local riders: { [Player]: Rider } = {}
	local dents: { [number]: number } = {}
	local trails: { [Player]: { at: Attachment, item: ParticleEmitter } } = {}

	local function bring(model: string, size: Vector3, middle: Vector3, color: Color3): Fx.Model
		local new = Fx.model(cast, model) or Fx.plain(cast, { { "Bit", size, middle, color } }, size)
		if #new.pieces == 1 and not new.pieces[1].centre then -- a stand-in hangs round the same origin
			new.pieces[1].centre = middle
		end
		for _, piece in new.pieces do
			piece.part.CastShadow = true
			piece.part.Parent = home
		end
		Fx.hide(new)
		return new
	end

	local function build()
		home = Instance.new("Model")
		home.Name, home.Parent = "Rubber", cast.folder
		local line = Instance.new("Highlight") -- drawn in ink
		line.FillColor, line.FillTransparency, line.OutlineColor, line.OutlineTransparency = Color3.fromHex("FFC890"), 0.95, Color3.fromHex("1A1114"), 0.15
		line.DepthMode, line.Adornee, line.Parent = Enum.HighlightDepthMode.Occluded, home, home
		for i = 0, count do
			local z = i * PIECE * stretch
			local ends = if i < count then z + PIECE * stretch else long
			local model = if i < count then bring("GearSlideSegment", V(7.9, 1.6, 5), V(0, 0.1, -2.5), RUBBER) else bring("GearSlideEnd", V(7.9, 1.6, 5.47), V(0, 0.1, -2.73), RUBBER)
			local middle = from:Lerp(to, (z + ends) / 2 / long)
			local low = Fx.ray(middle + UP, UP * -7)
			-- The roll has passed this place at that moment
			pieces[i + 1] = { model = model, from = z, to = ends, when = ROLLS * (1 - math.clamp(ends / long, 0, 1)) ^ (1 / 1.5), dust = low ~= nil, low = if low then low.Position else nil }
		end
		for i = 1, 2 do
			flats[i] = bring("GearSlideFlat", V(9, 0.4, 5), V(0, 0.2, -2.5), RUBBER)
		end
		wound = bring("GearSlideRoll", V(8, 3.6, 3.6), Vector3.zero, RUBBER)
		box = bring("GearSlideBox", V(3.2, 1.45, 2.1), V(0, 0.72, 0), LEATHER)
		lid = bring("GearSlideLid", V(3.2, 0.8, 2.1), V(0, 0.4, -1.03), LEATHER)
		-- The little case stands beside it, where there is a floor, and if it can where whoever kicked it sees it
		for _, off in { V(-5.7, 0, -3.6), V(5.7, 0, -3.6), V(-5.7, 0, 0.9), V(5.7, 0, 0.9), V(-5.7, 0, 2.4), V(0, 0, 1.5) } do
			local spot = lies * off
			local foot = Fx.ray(spot + UP * 1.5, UP * -3)
			if off.X == 0 or (foot and not Fx.ray(from + UP * 1.5, spot - from)) then
				case = CFrame.lookAlong(if foot then foot.Position else spot, ahead) * A(0, if off.X < 0 then -0.55 elseif off.X > 0 then 0.55 else 0, 0)
				break
			end
		end
		light = Fx.light(cast, Color3.fromHex("FFD9A0"), 34) -- a little of the lamps, or the rubber would be brown in a dark hall
		lightAt = Fx.spot(cast, base)
		light.Parent = lightAt
		for i = 1, if lite then 0 else 6 do
			local part = Fx.part(cast, "Hose", V(1, 0.34, 0.34), BRASS, Enum.Material.Metal) :: any
			part.Shape, part.Transparency, part.Parent = Enum.PartType.Cylinder, 1, home
			hose[i] = part
		end
		for i = 1, if lite then 0 else 3 do
			local a, b = Fx.spot(cast, base), Fx.spot(cast, base)
			local beam = Fx.beam(cast, "BossJet", a, b, { LightInfluence = 0.3, Segments = 8 })
			beam.Enabled = false
			jets[i] = { beam = beam, a = a, b = b, at = long * ({ 0.3, 0.62, 0.86 })[i], side = if i % 2 == 0 then 1 else -1 }
		end
	end

	-- How far the line is bent up or down, so many studs along it.
	local wave, much, sags = -99, 0, 0
	local function lift(z: number): number
		local x = z / long
		local high = -(0.1 + 0.55 * sags) * math.sin(math.pi * math.clamp(x, 0, 1))
		if much > 0 then
			high += much * math.exp(-((z - wave) / 4) ^ 2)
		end
		for _, rider in riders do
			high -= 0.24 * rider.share * math.exp(-((z - rider.at) / 2.4) ^ 2)
		end
		return high
	end
	local function between(a: number, b: number): CFrame
		local p, q = base * V(0, lift(a), -a), base * V(0, lift(b), -b)
		return CFrame.lookAt(p, q, base.UpVector)
	end

	-- The roll, when so much of it is on the floor already. full: of its size
	local function rolls(z: number, full: number, clear: number)
		local left = 1 - math.clamp(z / long, 0, 1)
		local radius = (1.25 + 2.9 * left ^ 0.45) * full * math.min(1, 0.45 + z / 14) -- smaller near whoever kicked it, or it would roll over their view
		local k = radius / ROUND
		Fx.set(wound, base * CF(0, lift(z) + radius - 0.25, -z) * A(-(z / 2.1) % (math.pi * 2), 0, 0), V(if full < 1 then 0.3 + 0.7 * full else 1, k, k), clear)
	end

	local function case_(at: CFrame, open: number, squash: number, size: number)
		local scale = V(1 + 0.4 * (1 - squash), squash, 1 + 0.4 * (1 - squash)) * size
		Fx.set(box, at, scale, if size < 0.02 then 1 else 0)
		Fx.set(lid, at * CF(0, 1.456 * scale.Y, 1.03 * scale.Z) * A(open, 0, 0), Vector3.one * size, if size < 0.02 then 1 else 0)
	end

	local function tube(shown: number)
		if #hose == 0 then
			return
		end
		local a = (case * CF(-2.1, 2.05, 0)).Position
		local d = base * V(if (case.Position - from):Dot(base.RightVector) < 0 then -3.6 else 3.6, 0.6, if (case.Position - from):Dot(ahead) > 1 then -3 else -0.5)
		local b, c = a + UP * 1.5 + (d - a) * 0.15, d + UP * 1.3
		local last = a
		for i, part in hose do
			local t = i / #hose
			local r = 1 - t
			local next_ = a * r ^ 3 + b * (3 * r * r * t) + c * (3 * r * t * t) + d * t ^ 3
			local go = next_ - last
			part.Size = V(go.Magnitude + 0.14, 0.34, 0.34)
			part.CFrame = CFrame.lookAlong((next_ + last) / 2, go.Unit) * A(0, math.pi / 2, 0)
			part.Transparency = if t <= shown + 0.01 then 0 else 1
			last = next_
		end
	end

	-- Everything until the rubber holds. u: at its own pace
	local function unrolls(u: number)
		-- The case flies from the hand, slaps down, its lid jumps, and it crouches
		local v = span(u, -BEGINS, LANDS)
		hand = hand or GearFxSlide.Hand(given.by) or from - ahead * 2 + UP * 3
		local spot = (hand :: Vector3):Lerp(case.Position, v) + UP * 5 * v * (1 - v)
		local squash = if calm then 1 else keys(u, { LANDS, 1, LANDS + 0.03, 0.7, LANDS + 0.07, 1.12, BREATH, 1, BREATH + 0.05, 0.74, ROLLS - 0.005, 0.72, ROLLS + 0.03, 1.35, ROLLS + 0.1, 0.93, ROLLS + 0.16, 1 })
		local open = if calm then 1.85 * soft(span(u, OPENS, BREATH)) else 1.9 * over(span(u, OPENS, OPENS + 0.1), 2.6)
		local size = if calm then 1 else 0.45 + 0.55 * v
		local opened = if calm then math.max(0, open) else math.max(0, open) - (if u > BREATH and u < ROLLS then 0.35 * span(u, BREATH, BREATH + 0.05) else 0)
		case_(CFrame.lookAlong(spot, case.LookVector) * A(if calm then 0 else (1 - v) * 4, 0, 0), opened, squash, size)
		tube(span(u, ROLLS, ROLLS + 0.12))
		if calm then
			Fx.hide(wound)
			return
		end
		local w = span(u, ROLLS, 0)
		local gone = long * (1 - (1 - w) ^ 1.5)
		if u < OPENS then
			Fx.hide(wound)
		elseif u < ROLLS then -- a fat roll looks out of it, far too large, and is pressed flat
			local looks = over(span(u, OPENS, OPENS + 0.09), 2) * (if u > BREATH then 1 - 0.35 * span(u, BREATH, BREATH + 0.05) else 1)
			Fx.set(wound, case * CF(0, 1.0 + 0.5 * looks, 0), V(0.34, 0.34 * looks, 0.36), 0)
		elseif w < 0.14 then -- out of the case and over to where it begins
			local x = w / 0.14
			local a, b = case * V(0, 1.5, 0), base * V(0, 1.7, 0)
			local full = 0.34 + 0.66 * x
			Fx.set(wound, CFrame.lookAlong(a:Lerp(b, x) + UP * 5 * x * (1 - x), ahead) * A(-5 * x, 0, 0), V(full, 0.34 + 0.56 * x, 0.34 + 0.56 * x), 0)
			gone = 0
		elseif w < 1 then
			rolls(gone, 1, 0)
		else
			Fx.hide(wound)
		end
		local used = 0
		for _, piece in pieces do
			if gone > piece.from and u < piece.when and used < 2 then -- only cloth so far
				used += 1
				local shown = math.min(gone, piece.to) - piece.from
				Fx.set(flats[used], between(piece.from, piece.from + shown), V(0.9, 1, math.max(0.02, shown / PIECE)), 0)
			end
		end
		for i = used + 1, 2 do
			Fx.hide(flats[i])
		end
	end

	-- The rubber itself. t: seconds since it holds, s: until its air is gone, below 0, and o: since then
	local function lie(t: number, u: number, s: number, o: number, flat: boolean)
		local tired = if calm then 0.6 * soft(span(s, -TIRED, 0)) else span(s, -TIRED, 0)
		sags = tired
		much = if calm or t < 0 then 0 else 1.1 * (1 - soft(span(t, 0.1, 0.5)))
		wave = long * (1 - t / 0.36)
		local later = if flat then 0.28 else 0 -- who has trodden it flat hears it first
		local winds = if o < 0 then 0 else span(o, later, later + WOUND)
		local left = long * (1 - winds ^ 1.5)
		if o >= 0 then -- it is only cloth now
			much, sags = 0, 0
		end
		local thin = if o < 0 then 0 else out(o / 0.12)
		for i, piece in pieces do
			local w = u - piece.when
			if (not calm and w < 0) or (o >= 0 and left <= piece.from + 0.05) then
				Fx.hide(piece.model)
				continue
			end
			local fat = if calm then (if u >= 0 then 1 else soft(span(u, -0.45, 0))) else keys(w, { 0, 0.3, 0.05, 1.42, 0.1, 0.84, 0.16, 1.1, 0.23, 1 })
			local wide = if calm then 1 else keys(w, { 0, 1.12, 0.05, 0.92, 0.1, 1.05, 0.18, 1 })
			local middle = (piece.from + piece.to) / 2
			if much > 0 then
				fat += 0.16 * much * math.exp(-((middle - wave) / 5) ^ 2)
			end
			if tired > 0 and o < 0 then -- soft, and it flutters
				fat *= 1 - 0.34 * tired + (if calm then 0 else 0.05 * tired * math.sin(t * 38 + i * 2))
				wide *= 1 + 0.05 * tired + (if calm then 0 else 0.012 * math.sin(t * 31 + i))
			elseif not calm and o < 0 then
				fat *= 1 + 0.012 * math.sin(t * 2.2 - i * 0.8)
			end
			fat, wide = fat * (1 - 0.74 * thin), wide * (1 + 0.07 * thin)
			local stops = if o >= 0 then math.min(piece.to, left) else piece.to
			Fx.set(piece.model, between(piece.from, stops) * CF(0, -0.3 * thin, 0), V(wide, math.max(0.1, fat), stretch * (stops - piece.from) / (piece.to - piece.from)), 0)
		end
		for _, jet in jets do
			local blows = o < 0 and tired > 0.05
			jet.beam.Enabled = blows
			if blows then
				local seam = base * CF(jet.side * 3.7, lift(jet.at) + 0.7, -jet.at)
				local goes = seam.Rotation * V(jet.side * 0.8, 0.75, 0.25).Unit
				local far = (2.4 + 2 * tired) * (1 + 0.15 * math.sin(t * 41 + jet.at))
				jet.a.WorldCFrame, jet.b.WorldCFrame = CF(seam.Position + goes * far), CF(seam.Position)
				jet.beam.Width0, jet.beam.Width1, jet.beam.Transparency = 2 * tired + 0.5, 0.7, S(0.05)
			end
		end
		if o < 0 then
			return
		end
		-- It winds itself up, jumps back, and the case shuts its mouth
		tube(1 - span(o, later + WOUND - 0.15, later + WOUND))
		local x = o - later - WOUND
		if calm or x > 0.12 then
			Fx.hide(wound)
		elseif x < 0 then
			if winds > 0.02 then
				rolls(left, 1, 0)
			end
		else
			local v = x / 0.12
			local a, b = base * V(0, 2, 0), case * V(0, 1.2, 0)
			local full = 0.65 - 0.4 * v
			Fx.set(wound, CFrame.lookAlong(a:Lerp(b, v) + UP * 8 * v * (1 - v), ahead) * A(6 * v, 0, 0), V(full, full * 1.4, full * 1.4), 0)
		end
		local shut = if calm then 1 - soft(span(x, 0, 0.3)) else keys(x, { 0.1, 1, 0.17, 0, 0.2, 0.12, 0.24, 0, 0.36, 0, 0.4, 0.34, 0.5, 0.3, 0.56, 0 })
		local squash = if calm then 1 else keys(x, { 0.1, 1, 0.14, 1.35, 0.2, 0.82, 0.28, 1.06, 0.34, 0.8, 0.4, 1.25, 0.5, 0.94, 0.58, 1, 0.84, 1, 0.9, 1.15, 1.02, 0.3 })
		local hops = if calm then 0 else keys(x, { 0.34, 0, 0.42, 0.9, 0.52, 0 })
		local size = 1 - soft(span(x, 0.88, 1.02))
		case_(case * CF(0, hops, 0) * A(0, 0, if calm then 0 else 0.1 * math.sin(x * 30) * math.exp(-math.max(0, x - 0.1) * 6)), 1.85 * shut, squash, size)
		Fx.beat(cast, x, 0.13, "shut", function()
			heard("SdShut", case.Position, 0.6, 45)
		end)
		Fx.beat(cast, x, 0.4, "burp", function() -- and says thank you
			heard("SdBurp", case.Position, 0.7, 50)
			dusty(cast, case * CF(0, 1.7, -1.3) * A(0.5, 0, 0), if calm then 1 else 3, N(3, 7), 1.5, 16, 16)
		end)
	end

	cast = Fx.start(name, given.begins, given.stops - given.begins + 2, function(t, dt)
		if not home then
			build()
		end
		local u = if t < 0 then t / pace else t
		local ends = one.over
		local o = if ends then t - ends.at else -1
		local s = if ends then 0 else t - (one.stops - one.begins)
		Fx.beat(cast, u, LANDS, "lands", function()
			heard("SdClick", case.Position, 0.7, 50)
			if not calm then
				dusty(cast, case * CF(0, 0.4, 0), 2, N(4, 7), 1.1, 180, 6)
			end
		end)
		Fx.beat(cast, u, ROLLS, "rolls", function()
			heard("SdUnroll", from, 0.95, 90)
		end)
		for _, row in if calm then {} else { { -0.3, 1 }, { -0.19, 2 }, { -0.09, 3 } } do -- what is quick has lines behind it
			Fx.beat(cast, u, row[1], `lines{row[2]}`, function()
				local z = long * (1 - (-row[1] / -ROLLS) ^ 1.5)
				for side = -1, 1, 2 do
					Fx.throw(Fx.spot(cast, base * CF(side * 2.6, 5.6 - 0.9 * row[2], -z + 1.5) * A(0.25, 0, 0)), "SlideStroke", 2, { LightInfluence = 0.2, EmissionDirection = Enum.NormalId.Front, Orientation = Enum.ParticleOrientation.VelocityParallel, SpreadAngle = Vector2.new(7, 9), Speed = N(9, 14), Lifetime = N(0.2, 0.3), Size = Fx.swell(1.5, 3.4, 2.6, 0.5), Transparency = Fx.fade(0, 0.6) })
				end
			end)
		end
		for i, piece in if calm then {} else pieces do -- slap, slap, slap
			Fx.beat(cast, u, piece.when, `slaps{i}`, function()
				if i == #pieces or not piece.dust then
					return
				end
				local low = piece.low :: Vector3
				for side = -1, 1, 2 do
					dusty(cast, CFrame.lookAlong(low + UP * 0.7, base.RightVector * side) * CF(0, 0, -3.3), if lite then 1 else 3, N(6, 15), 2.3, 46, 9)
				end
			end)
		end
		Fx.beat(cast, t, 0, "hit", function()
			heard("SdHit", to, 1, 100)
			if calm then
				return
			end
			local ground = CFrame.lookAlong(to + UP * 0.9, ahead)
			for i = -3, 3 do -- a whole bank of dust round its tongue
				dusty(cast, ground * CF(0, 0, 2.2) * A(0, i * 0.62, 0) * CF(0, 0, -3.6), if lite then 1 else 4, N(8, 24), 3.1, 24, 10)
			end
			Fx.throw(Fx.spot(cast, ground * CF(0, 0.6, 0)), "PaperTurn", 5, { Speed = N(16, 30), SpreadAngle = Vector2.new(70, 70), EmissionDirection = Enum.NormalId.Top, Drag = 2.4, Acceleration = UP * -16, Lifetime = N(1.1, 1.9), Size = S(1.3) })
			if (to - workspace.CurrentCamera.CFrame.Position).Magnitude < 24 or mine then
				Fx.push(4, 0.3)
			end
		end)
		if t > 0 and t < 0.35 and mine then
			Fx.push(4 * (1 - t / 0.35), 0.3 * (1 - t / 0.35))
		end
		Fx.beat(cast, s, -TIRED, "leaks", function()
			heard("SdLeak", from:Lerp(to, 0.5), 0.8, 70)
		end)
		if ends then
			Fx.beat(cast, o, if ends.flat then 0.28 else 0, "winds", function()
				heard("SdWind", to, 0.8, 80)
			end)
			Fx.beat(cast, o, 0, "flat", function()
				if ends.flat and not calm then
					heard("SdLeak", to, 1, 90)
					for i = 0, 3 do
						dusty(cast, base * CF(if i % 2 == 0 then -4 else 4, 0.3, -long * (0.2 + 0.2 * i)) * A(0, if i % 2 == 0 then math.pi / 2 else -math.pi / 2, 0), 3, N(10, 22), 2.6, 30, 16)
					end
				end
			end)
		end
		-- Whoever rides leaves a line of air behind, and it gives way under them
		for player, rider in riders do
			rider.share += ((if rider.goes then 1 else 0) - rider.share) * (1 - math.exp(-14 * dt))
			local trail = trails[player]
			if rider.goes and not trail and not calm then
				local at = Fx.spot(cast, base)
				trail = { at = at, item = Fx.emitter(at, "SlideStroke", { LightInfluence = 0.3, EmissionDirection = Enum.NormalId.Front, Orientation = Enum.ParticleOrientation.VelocityParallel, SpreadAngle = Vector2.new(5, 5), Speed = N(5, 8), Lifetime = N(0.18, 0.3), Size = Fx.swell(0.8, 2.2, 1.4, 0.4), Transparency = Fx.fade(0.05, 0.5) }) }
				trail.item.Rate = Fx.few(16)
				trails[player] = trail
			end
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if trail then
				trail.item.Enabled = rider.goes and root ~= nil and not Fx.own(player)
				if root then
					trail.at.WorldCFrame = CFrame.lookAlong(root.Position + root.CFrame.LookVector * -1.2 + UP * (0.6 + 0.8 * math.sin(t * 23)) + base.RightVector * 1.6 * math.sin(t * 31), if root.AssemblyLinearVelocity and root.AssemblyLinearVelocity.Magnitude > 1 then root.AssemblyLinearVelocity.Unit else base.LookVector)
				end
			end
			if rider.goes and root then
				rider.slid += dt
				if rider.slid > 0.55 then
					rider.slid = 0
					heard("SdRide", root.Position, 0.45, 50)
				end
				if Fx.own(player) then
					Fx.push(4.5 * rider.share, 0)
				end
			elseif not player.Parent then
				riders[player] = nil
			end
		end
		if t < 0 then
			unrolls(u)
		else
			for _, flat in flats do
				Fx.hide(flat)
			end
			if not ends then
				Fx.hide(wound)
				case_(case, 1.85 - 0.12 * (if calm then 0 else math.exp(-t * 4) * math.sin(t * 25)), 1, 1)
				tube(1)
			end
		end
		lie(t, u, s, o, ends ~= nil and ends.flat)
		lightAt.WorldCFrame = base * CF(-7, 7, -long * (0.3 + 0.35 * soft(span(u, ROLLS, 0))))
		light.Brightness, light.Enabled = 2 * Fx.dim() * soft(span(u, ROLLS, -0.1)) * (1 - soft(span(o, 0, 0.6))), not lite
	end)
	one = { cast = cast, from = from, to = to, begins = given.begins, stops = given.stops, part = given.part, over = nil }
	slides[name] = one
	-- Who is on it is seen by everybody in the same way: inside the lane and quickly downhill
	local link = RunService.Stepped:Connect(function()
		local t = workspace:GetServerTimeNow() - one.begins
		for _, player in Players:GetPlayers() do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
			local rider = riders[player]
			local goes = false
			if root and root.AssemblyLinearVelocity and t >= 0 and not one.over then
				local z, side, high = on(one, root.Position)
				local speed = root.AssemblyLinearVelocity:Dot(base.LookVector) * (if base.LookVector.Y > 0 then -1 else 1)
				goes = math.abs(base.LookVector.Y) > 0.18 and side < 2.8 and high > 0.5 and high < 5 and z > 0.5 and z < long and speed > 12
				if goes and not rider then
					rider = { share = 0, at = z, slid = 0.5, goes = true }
					riders[player] = rider
				elseif rider then
					rider.at = z
				end
			end
			if rider then
				rider.goes = goes
				if character and character.Parent and rider.share > 0.02 and not calm and not Fx.own(player) then
					Poses.apply(character, WHEE, rider.share)
				end
			end
		end
	end)
	table.insert(cast.undo, function()
		link:Disconnect()
		if slides[name] == one then
			slides[name] = nil
		end
	end)
	return one
end

function GearFxSlide.Cast(event: any)
	local from, to = event.at :: Vector3, event.to :: Vector3?
	if not to or Fx.far(from) and Fx.far(to) or slides[key(from)] or ((to - from) * FLAT).Magnitude < 1 then
		return
	end
	start(key(from), { from = from, to = to, pressed = event.from or event.when - BEGINS, begins = event.when, stops = event.stops or event.when + 20, by = event.by })
end

local finished: { [BasePart]: boolean } = setmetatable({}, { __mode = "k" }) :: any
function GearFxSlide.Watch(clock: number)
	local world = workspace:FindFirstChild("GearWorld")
	for name, one in slides do
		local part = one.part
		if part and not part.Parent and not one.over then
			one.part = nil
			task.delay(0.4, function() -- the word that it is over may come a moment after the part is gone
				if slides[name] == one and not one.over then
					Fx.stop(name)
				end
			end)
		end
	end
	for _, part in if world then world:GetChildren() else {} do
		local till, long = part:GetAttribute("Until") :: number?, part:GetAttribute("Long") :: number?
		if part.Name == "Slide" and till and long and not finished[part :: BasePart] then
			local at = (part :: BasePart).CFrame
			local one = slides[key(at.Position)]
			local to = at.Position + at.LookVector * long
			if one then
				one.part = part :: BasePart
			elseif till > clock and not (Fx.far(at.Position) and Fx.far(to)) then
				start(key(at.Position), { from = at.Position, to = to, pressed = part:GetAttribute("From") or clock, begins = part:GetAttribute("Begins") or clock, stops = till, by = part:GetAttribute("By") or 0, part = part :: BasePart })
			end
		end
	end
end

function GearFxSlide.Off(event: any)
	local one = slides[key(event.at)]
	if not one or one.over then
		return
	end
	if one.part then
		finished[one.part] = true
	end
	local t = workspace:GetServerTimeNow() - one.begins
	if t < 0 then -- it was never there
		Fx.stop(one.cast.name)
		return
	end
	one.over = { at = t, flat = event.flat == true }
	one.cast.ends = t + GONE + (if event.flat then 0.28 else 0)
end

-- A monster with smooth feet: both of them fly up, it lands on its back, thinks about it and gets up again -----------------------------------------

function GearFxSlide.Slip(event: any)
	local body = event.body :: Model?
	local root = body and body.Parent and (body.PrimaryPart or body:FindFirstChildWhichIsA("BasePart")) :: BasePart?
	if not body or not root or Fx.far(root.Position) then
		return
	end
	local calm = Fx.calm()
	local way = root.CFrame.LookVector * FLAT
	way = if way.Magnitude > 0.1 then way.Unit else Vector3.zAxis
	local axis = way:Cross(UP)
	local size = math.clamp(root.Size.Y * 0.55, 2.4, 6)
	local head = root.Position + UP * root.Size.Y * 0.55
	local cast: Fx.Cast
	cast = Fx.start(`Slip {Fx.id(body)}`, event.when, 1.7, function(t)
		if not body.Parent then
			Fx.stop(cast.name)
			return
		end
		Fx.beat(cast, t, 0, "oh", function()
			GearFxSlide.Sound("SdSlip", head, 0.8, 60)
			if not calm then
				Fx.throw(Fx.spot(cast, CF(head + UP * size * 0.5)), "SlideOh", 1, { LightInfluence = 0.1, Lifetime = N(0.55), ZOffset = 2, Transparency = Fx.fade(0, 0.75), Size = S({ K(0, 0.3), K(0.15, size * 1.2), K(0.3, size), K(1, size * 0.9) }) })
			end
		end)
		Fx.beat(cast, t, 0.36, "sits", function()
			if not calm then
				dusty(cast, CF(root.Position - UP * root.Size.Y * 0.4), 6, N(6, 13), 1.9, 180, 8)
			end
		end)
		if calm then
			Fx.Tugs[body] = CFrame.fromAxisAngle(axis, 0.3 * soft(span(t, 0, 0.3)) * (1 - soft(span(t, 1.1, 1.6))))
			return
		end
		local lifts = keys(t, { 0, 0, 0.1, 0.9, 0.2, 1.2, 0.36, 0, 0.46, 0.3, 0.56, 0 })
		local falls = keys(t, { 0, 0, 0.06, -0.16, 0.34, 1.45, 0.44, 1.28, 0.56, 1.42, 1.15, 1.42, 1.3, 1.5, 1.55, 0 })
		local kicks = if t > 0.36 and t < 1.2 then 0.07 * math.sin(t * 27) else 0
		Fx.Tugs[body] = CF(UP * lifts * root.Size.Y * 0.15 + way * root.Size.Y * 0.3 * math.clamp(falls, 0, 1)) * CFrame.fromAxisAngle(axis, falls) * CFrame.fromAxisAngle(way, kicks)
	end)
	table.insert(cast.undo, function()
		Fx.Tugs[body] = nil
	end)
end

return GearFxSlide
