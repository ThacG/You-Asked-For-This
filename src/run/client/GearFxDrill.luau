--!strict
-- The fire drill, see vfx/GearDrill/BRIEF.md. Somebody rings a hand bell, pipes grow out of the ceiling, one drop falls, and then a bell as wide as two
-- cars bursts through it and the sprinklers open. Moment 0 is the bell. Every monster that has to go out gets an umbrella, the first ones
-- also a cardboard man who shows the way. Under the open sky everything stands on pipes of its own. The server says who leaves and who slips.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Client = script.Parent
local Fx = require(Client:WaitForChild("GearFx"))
local Hands = require(Client:WaitForChild("Controllers"):WaitForChild("HandsController"))
local Poses = require(Client:WaitForChild("Poses"))
local Shock = require(Client:WaitForChild("GearFxShock"))

local GearFxDrill = {}

local V, CF, A, N, S, K = Vector3.new, CFrame.new, CFrame.Angles, NumberRange.new, NumberSequence.new, NumberSequenceKeypoint.new
local UP, FLAT, ONE = Vector3.yAxis, Vector3.new(1, 0, 1), Vector3.one
local RED, BRASS, STEEL, BLACK, PAPER, WATER = Color3.fromHex("D2221A"), Color3.fromHex("D69A35"), Color3.fromHex("8A847E"), Color3.fromHex("2A2A34"), Color3.fromHex("F4E6C4"), Color3.fromHex("9CC9EE")
local BEGINS = 0.8 -- seconds from the press to the bell
local PIPES = -0.55 -- when they grow
local DROP = -0.22 -- the one that falls while everything is still
local SKY = 55 -- a ceiling higher than this is none
local TOP = 25 -- and pipes never hang higher than this
local POST = 10 -- studs, a sprinkler under the open sky
local OPENS = { 0.1, 0.34 } -- the inner ring and the outer one
local BEATS = 5.2 -- of the hammer in a second
local WET = 7 -- seconds that the floor stays wet
local PIVOT = V(-7.1, 0, -1.35) -- of the hammer, from the middle of the bell
local JET = Color3.fromHex("B4D6F6") -- of the water
local CLEAR, CLOSE = NumberSequence.new({ K(0, 0.25), K(0.7, 0.42), K(1, 0.8) }), NumberSequence.new({ K(0, 0.8), K(1, 0.94) })
local span, soft, out, over, keys, roll = Fx.span, Fx.soft, Fx.out, Fx.over, Fx.keys, Fx.roll

GearFxDrill.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow
GearFxDrill.Hand = function(_: number): Vector3? -- set by GearShow
	return nil
end

local RINGS = { -- the arm straight up, and the other one on the hip
	Waist = A(0.05, 0, 0), Neck = A(0.16, 0, 0), RightShoulder = A(2.85, 0, 0.14), RightElbow = A(0.12, 0, 0), LeftShoulder = A(-0.35, 0, -0.75), LeftElbow = A(1.5, 0, 0.3),
	LeftHip = A(0, 0, -0.2), RightHip = A(0, 0, 0.2), LeftAnkle = A(0, 0, 0.18), RightAnkle = A(0, 0, -0.18),
} :: Poses.Pose

type Bar = { model: Fx.Model, from: Vector3, to: Vector3, late: number }
type Head = { at: Vector3, low: Vector3, model: Fx.Model, knee: Fx.Model, ring: number, late: number, beams: { Beam }, ends: { { top: Attachment, foot: Attachment, out: Vector3, far: number, down: boolean } }, wet: { ParticleEmitter }, close: boolean }

local function rootOf(player: Player?): BasePart?
	return player and player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

-- A pipe from here to there. share: how much of it has grown.
local function bar(one: Bar, share: number)
	local way = one.to - one.from
	local long = way.Magnitude * share
	if long < 1.3 then -- its collars would lie on one heap
		Fx.hide(one.model)
		return
	end
	Fx.set(one.model, CFrame.lookAlong(one.from, way.Unit, if math.abs(way.Unit.Y) > 0.9 then Vector3.zAxis else UP) * A(-math.pi / 2, 0, 0), V(1, long / 10, 1))
end

-- One wave of rings that the hand bell or the big one sends out to both sides. far: where they begin and how far they go
local function waves(list: { Fx.Model }, at: CFrame, t: number, near: number, far: number, size: number, share: number)
	local half = #list / 2
	for i, model in list do
		local side, k = if i > half then -1 else 1, (i - 1) % half
		local p = (t * 1.5 + k / half) % 1
		local r = near + (far - near) * p
		local s = size * (0.55 + 0.85 * p) * soft(span(p, 0, 0.16)) * (1 - soft(span(p, 0.8, 1))) * share
		if s < 0.03 then
			Fx.hide(model)
		else
			Fx.set(model, at * A(0, if side < 0 then math.pi else 0, 0) * CF(r - 4 * s, 0, 0), V(s, s, s))
		end
	end
end

local function start(event: any, hit: number, stops: number)
	local player = Players:GetPlayerByUserId(event.by)
	local mine = player ~= nil and player == Players.LocalPlayer
	local calm, heard = Fx.calm(), GearFxDrill.Sound
	local lite = calm or Fx.few(10) < 7 -- a phone
	local lasts = stops - hit
	local radius = event.radius or 40
	local cast: Fx.Cast
	local built, still = false, false
	local at, face, high, sky = event.at :: Vector3, Vector3.zAxis, event.high or 20, false
	local hung, size, ceiling = CF(), 1, 0
	local bell: Fx.Model, ghost: Fx.Model?, hammer: Fx.Model, strap: Fx.Model, hand: Fx.Model
	local arcs: { Fx.Model }, rings: { Fx.Model } = {}, {}
	local bars: { Bar }, heads: { Head } = {}, {}
	local puddles: { { model: Fx.Model, at: Vector3, size: number, turn: number, late: number } } = {}
	local clouds: { { part: BasePart, rain: ParticleEmitter } } = {}
	local lamp: PointLight
	local tint = STEEL
	local share = 0 -- of the arm that is up

	local function pipe(from: Vector3, to: Vector3, late: number)
		if (to - from).Magnitude > 0.3 then
			table.insert(bars, { model = Shock.bring(cast, "GearDrillPipe", V(1.2, 10, 1.2), RED), from = from, to = to, late = late })
		end
	end

	-- A sprinkler, its water and where that comes down
	local function head(where: Vector3, ring: number, late: number): Head
		local one: Head = { at = where, low = where, model = Shock.bring(cast, "GearDrillHead", V(2.2, 1.4, 2.2), BRASS), knee = Shock.bring(cast, "GearDrillKnee", V(1.3, 2, 1.3), RED), ring = ring, late = late, beams = {}, ends = {}, wet = {}, close = false }
		local mouth = where - UP * 2.4
		local floor = Fx.ray(mouth, UP * -40)
		one.low = if floor then floor.Position else V(where.X, at.Y, where.Z)
		local falls = math.max(1, mouth.Y - one.low.Y)
		local count = if lite then 2 else 4
		for k = 0, count do
			local turn = k * 6.283 / count + roll(k, cast.seed + where.X) * 0.5
			local way = if k == 0 then Vector3.zero else V(math.sin(turn), 0, math.cos(turn))
			local far = if k == 0 then 0 else math.min(2.9, falls * 0.2) * (0.85 + 0.3 * roll(k + 7, where.Z))
			local top, foot = Fx.spot(cast, CFrame.lookAlong(mouth, UP:Cross(if k == 0 then Vector3.xAxis else way))), Fx.spot(cast, CF(one.low))
			top.WorldCFrame = CFrame.fromMatrix(mouth + way * 0.5, if k == 0 then -UP else (way - UP * 0.15).Unit, UP:Cross(if k == 0 then Vector3.xAxis else way))
			foot.WorldCFrame = CFrame.fromMatrix(mouth, -UP, Vector3.xAxis)
			local beam = Fx.beam(cast, "DrillJet", top, foot, {
				TextureMode = Enum.TextureMode.Wrap, TextureLength = 9 + 4 * roll(k, where.X), TextureSpeed = (if calm then 1.2 else 2.6) + 0.8 * roll(k + 3, where.Z), Segments = if lite then 6 else 10,
				Width0 = 0.7, Width1 = math.min(2.4, 0.8 + falls * 0.12), CurveSize0 = far * 0.9, CurveSize1 = falls * 0.5, LightInfluence = 0.55, LightEmission = 0, Color = ColorSequence.new(JET), Enabled = false, ZOffset = if k == 0 then -0.3 else 0,
				Transparency = CLEAR,
			})
			table.insert(one.beams, beam)
			table.insert(one.ends, { top = top, foot = foot, out = way * far, far = far, down = false })
		end
		local splash = Fx.part(cast, "Splash", V(math.min(8, falls * 0.5), 0.1, math.min(8, falls * 0.5)), WATER)
		splash.CFrame, splash.Transparency = CF(one.low + UP * 0.12), 1
		local shape = { Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume }
		local crowns = Fx.emitter(splash, "DrillCrown", { Shape = shape.Shape, ShapeStyle = shape.ShapeStyle, LightInfluence = 0.75, Lifetime = N(0.3, 0.46), Size = Fx.swell(1.4, 2.5, 2.9, 0.35), ZOffset = 0.5, Speed = N(0), Rate = if calm then 2 else Fx.few(8) })
		local circles = Fx.emitter(splash, "DrillRipple", { Shape = shape.Shape, ShapeStyle = shape.ShapeStyle, Orientation = Enum.ParticleOrientation.VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top, LightInfluence = 0.3, Lifetime = N(0.6, 1), Size = S({ K(0, 0.3), K(1, 4.6, 1.2) }), Transparency = NumberSequence.new({ K(0, 0.25), K(0.5, 0.55), K(1, 1) }), Speed = N(0.02), ZOffset = 0, Rate = if calm then 1 else Fx.few(5) })
		one.wet = { crowns, circles }
		return one
	end

	local function build()
		built = true
		local root = rootOf(player)
		if root then
			local foot = Fx.ray(root.Position, UP * -12)
			at = if foot then foot.Position else root.Position - UP * 3
			face = root.CFrame.LookVector * FLAT
		end
		face = if face.Magnitude > 0.05 then face.Unit else Vector3.zAxis
		tint = Shock.floor(at, 6)
		sky = high >= SKY
		ceiling = if sky then POST else math.min(high, TOP)
		-- The bell hangs in front of whoever rang it, where there is room for it
		local middle = if sky then 13 else math.clamp(ceiling - 7.4 * math.clamp((ceiling - 5) / 15, 0.42, 1), 6, 12.5)
		local best, way = -1, face
		for _, turn in { 0, 0.5, -0.5, 1, -1, 1.6, -1.6, 2.4, -2.4, math.pi } do
			local try = A(0, turn, 0):VectorToWorldSpace(face)
			local wall = Fx.ray(at + UP * middle * 0.8, try * 22)
			local free = math.min(17, if wall then wall.Distance else 22) - math.abs(turn) * 2.5
			if free > best then
				best, way = free, try
			end
		end
		local far = math.clamp(best - 4, 7, 16)
		size = if sky then 1 else math.clamp((ceiling - 5) / 15, 0.42, 1)
		hung = CFrame.lookAlong(at + way * far + UP * middle, -way) * A(-0.16, 0, 0)
		strap = Shock.bring(cast, "GearDrillStrap", V(17, 12, 2), STEEL)
		bell = Shock.bring(cast, "GearDrillBell", V(12, 12, 4), RED)
		hammer = Shock.bring(cast, "GearDrillHammer", V(2.7, 5.4, 2), BRASS)
		hand = Shock.bring(cast, "GearDrillHandbell", V(0.65, 1.3, 0.65), BRASS)
		if not lite then
			ghost = Shock.bring(cast, "GearDrillBell", V(12, 12, 4), RED)
		end
		for _ = 1, if calm then 0 elseif lite then 4 else 8 do
			table.insert(arcs, Shock.bring(cast, "GearDrillArc", V(1.5, 6, 0.3), PAPER))
		end
		for _ = 1, if calm then 0 else 4 do
			table.insert(rings, Shock.bring(cast, "GearDrillArc", V(1.5, 6, 0.3), PAPER))
		end
		for _, side in if sky then {} else { 8.2, -7.1 } do -- what it hangs on goes on up to the ceiling
			local top = hung * V(side * size, 10.3 * size, 0.5 * size)
			pipe(V(top.X, at.Y + high, top.Z), top, 0)
		end
		if sky then -- a frame to hang it on, like a gong
			local y = at.Y + middle + 10.5
			local left, right = (hung * V(9.6, 0, 1.4)) * FLAT, (hung * V(-9.6, 0, 1.4)) * FLAT
			pipe(left + UP * at.Y, left + UP * y, 0)
			pipe(right + UP * at.Y, right + UP * y, 0)
			pipe(left + UP * y, right + UP * y, 0.1)
		end
		-- Two rings of sprinklers. Where a wall is in the way the water comes from in front of it
		for ring, row in { { radius * 0.34, if lite then 5 else 7 }, { radius * 0.68, if calm then 0 elseif lite then 7 else 11 } } do
			local wide, count = row[1], row[2]
			local list: { [number]: Head } = {}
			local y = at.Y + ceiling - (if sky then 0 else 1.1)
			for i = 1, count do
				local turn = (i + (if ring == 1 then 0.5 else 0)) * 6.283 / count + math.atan2(way.X, way.Z)
				local try = V(math.sin(turn), 0, math.cos(turn))
				local from = V(at.X, y - 1.5, at.Z)
				local wall = Fx.ray(from, try * (wide + 1.5))
				local reach = if wall then wall.Distance - 2 else wide
				if reach > wide * 0.55 then
					local new = head(from * FLAT + UP * y + try * reach, ring, 0.02 * i)
					list[i] = new
					table.insert(heads, new)
					if sky then
						local foot = Fx.ray(new.at + try * 1.8, UP * -40)
						local low = if foot then foot.Position else V(new.at.X, at.Y, new.at.Z) + try * 1.8
						pipe(low, V(low.X, y, low.Z), 0.02 * i)
						pipe(V(low.X, y, low.Z), new.at, 0.02 * i + 0.1)
					else
						pipe(new.at + UP * (high - ceiling + 1.1), new.at, 0.02 * i)
					end
				end
			end
			for i, one in if sky then {} else list do
				local next_ = list[i % count + 1]
				if next_ then
					local gap = next_.at - one.at
					if not Fx.ray(one.at, gap) then
						pipe(one.at, next_.at, 0.03 * i + 0.05)
					end
				end
			end
			for i, one in list do
				if (i + ring) % (if lite then 3 else 2) == 0 then
					table.insert(puddles, { model = Shock.bring(cast, "GearDrillPuddle", V(10, 0.2, 10), WATER), at = one.low, size = 0.55 + 0.45 * roll(i, cast.seed + ring), turn = i * 1.9, late = 0.25 + 0.3 * roll(i + 20, cast.seed) })
				end
			end
		end
		for i = 1, if lite then 2 else 5 do -- and some where people walk
			local turn = i * 2.4 + cast.seed
			table.insert(puddles, { model = Shock.bring(cast, "GearDrillPuddle", V(10, 0.2, 10), WATER), at = at + V(math.sin(turn), 0, math.cos(turn)) * (5 + 2.2 * i), size = 0.6 + 0.5 * roll(i, cast.seed), turn = turn, late = 0.5 + 0.1 * i })
		end
		for i = #puddles, 1, -1 do -- only on a floor that is flat and free
			local one = puddles[i]
			local low, top = math.huge, -math.huge
			for k = 0, 4 do
				local p = one.at + (if k == 0 then Vector3.zero else V(math.sin(k * 1.571), 0, math.cos(k * 1.571)) * 4.2 * one.size)
				local foot = Fx.ray(V(p.X, math.max(one.at.Y, at.Y) + 3, p.Z), UP * -8)
				low, top = math.min(low, if foot then foot.Position.Y else -99), math.max(top, if foot then foot.Position.Y else -99)
			end
			if top - low > 0.3 then
				for _, piece in one.model.pieces do
					piece.part:Destroy()
				end
				table.remove(puddles, i)
			else
				one.at = V(one.at.X, top, one.at.Z)
			end
		end
		for _ = 1, 4 do -- four fields round whoever looks, none of it right before the eyes
			local cloud = Fx.part(cast, "Cloud", V(40, 1, 26), WATER)
			cloud.Transparency = 1
			local rain = Fx.emitter(cloud, "DrillRain", { Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, EmissionDirection = Enum.NormalId.Bottom, Orientation = Enum.ParticleOrientation.VelocityParallel, Speed = N(58, 74), Rotation = N(90), Lifetime = N(0.3, 0.36), Size = S(1.5, 1.5), Squash = S(1.3), LightInfluence = 0.6, Color = JET, Transparency = S(0.5), Rate = if calm then 12 else Fx.few(50) })
			table.insert(clouds, { part = cloud, rain = rain })
		end
		lamp = Fx.light(cast, Color3.fromHex("FFD9A0"), 28)
		lamp.Parent = Fx.spot(cast, hung * CF(0, 1, -11))
	end

	cast = Fx.start(`Drill {event.by}`, hit, lasts + WET + 0.6, function(t)
		local u = if t < 0 then t * BEGINS / math.max(0.3, hit - (event.from or hit - BEGINS)) else t
		local s = t - lasts -- below 0 until it is over
		if not built and u > PIPES - 0.1 then
			build()
		elseif not built then
			local root = rootOf(player)
			if not root then
				return
			end
		end
		if not built then
			return
		end

		-- The hand bell
		share = if u > 0.55 then 0 else soft(span(u, -0.8, -0.62)) * (1 - soft(span(u, 0.25, 0.5)))
		local swings = if u < PIPES + 0.3 then math.sin(u * 40) * (if calm then 0.2 else 0.55) * span(u, -0.72, -0.6) * (1 - span(u, -0.3, -0.2)) else 0
		if share > 0.02 and player then
			local camera = workspace.CurrentCamera
			local held: CFrame
			if Fx.own(player) then
				held = camera.CFrame * CF(0.78, -2 + 1.5 * share, -2.5) * A(-0.2, 0, -0.18 + swings * 0.7)
				Fx.set(hand, held, ONE * 0.85)
			else
				local grip = GearFxDrill.Hand(event.by)
				held = CF(grip or at + UP * 6) * CFrame.lookAlong(Vector3.zero, face).Rotation * A(0, 0, swings)
				Fx.set(hand, held, ONE * 1.8 * share)
			end
			waves(rings, CFrame.lookAt((held * V(0, 1, 0)), camera.CFrame.Position), u + 1, if mine then 0.45 else 1, if mine then 1.3 else 3.4, if mine then 0.06 else 0.16, if u < -0.2 then span(u, -0.68, -0.58) else 0)
		else
			Fx.hide(hand)
			for _, model in rings do
				Fx.hide(model)
			end
		end
		Fx.beat(cast, u, -0.62, "hand", function()
			heard("FdHand", at, 0.9, 60)
		end)

		-- The pipes knock their way out of the ceiling
		Fx.beat(cast, u, PIPES, "pipes", function()
			heard("FdPipe", at + UP * ceiling, 0.8, 70)
		end)
		local back = if s < 0.7 then 0 else soft(span(s, 0.7, 1.3))
		if not still then
			for _, one in bars do
				local grown = if calm then soft(span(u, PIPES, 0)) else over(span(u, PIPES + one.late, PIPES + one.late + 0.16), 1.2)
				bar(one, math.max(0, math.min(1.04, grown)) * (1 - back))
			end
		end
		for _, one in heads do
			local pops = if calm then soft(span(u, -0.3, 0)) else math.max(0, over(span(u, PIPES + 0.18 + one.late, PIPES + 0.34 + one.late), 2.2))
			local scale = pops * (1 - back)
			if not still then
				if scale < 0.02 then
					Fx.hide(one.model)
					Fx.hide(one.knee)
				else
					Fx.set(one.knee, CF(one.at), ONE * scale)
					Fx.set(one.model, CF(one.at - UP * 1.3 * scale), ONE * scale)
				end
			end
			-- Its water: it falls down, spreads, and at the end the last of it falls
			local opens = OPENS[one.ring] + one.late
			local shuts = lasts - (if one.ring == 2 then 0.5 else 0.2)
			local wet = t > opens and t < shuts + 0.45
			local falls = span(t, opens, opens + 0.34) ^ 1.6
			local runs = span(t, shuts, shuts + 0.4) ^ 1.5
			local close = ((workspace.CurrentCamera.CFrame.Position - one.at) * FLAT).Magnitude < 9 -- a curtain right before the eyes
			for i, beam in one.beams do
				beam.Enabled = wet
				if close ~= one.close then
					beam.Transparency = if close then CLOSE else CLEAR
				end
				local ends = one.ends[i]
				if wet and (falls < 1 or runs > 0 or not ends.down) then
					ends.down = falls >= 1
					local mouth = one.at - UP * 2.4
					local foot = mouth:Lerp(one.low, falls) + ends.out * falls
					local top = mouth:Lerp(one.low, runs) + ends.out * (if runs > 0 then runs else 0.12)
					ends.foot.WorldPosition, ends.top.WorldPosition = foot, top
					beam.CurveSize0, beam.CurveSize1 = ends.far * 0.9 * falls * (1 - runs), (mouth.Y - one.low.Y) * 0.5 * falls * (1 - runs)
					beam.Width0 = 0.7 + 1.6 * runs
				end
			end
			one.close = close
			for _, item in one.wet do
				item.Enabled = t > opens + 0.3 and t < shuts + 0.35
			end
		end
		still = t > 0.6 and s < 0.5

		-- One drop, while everybody waits
		Fx.beat(cast, u, DROP, "drop", function()
			heard("FdDrop", at, 0.8, 50)
			local front = at + face * 5
			Fx.throw(Fx.spot(cast, CF(front + UP * math.min(ceiling - 2, 9))), "HugeDrop", 2, { Lifetime = 0.2, Speed = N(40), EmissionDirection = Enum.NormalId.Bottom, Size = S(0.5), LightInfluence = 0.2 })
		end)

		-- The bell
		if t >= 0 then
			local falls = if s > 1 then s - 1 else 0
			local comes = if calm then 1 - soft(span(t, 0, 0.3)) else keys(t, { 0, 1, 0.07, -0.16, 0.16, 0.07, 0.25, -0.03, 0.34, 0 })
			local rings_ = span(t, 0.06, 0.12) * (1 - span(s, -0.5, 0.05)) -- how hard it is beaten
			local beat = (t * BEATS) % 1
			local shakes = if calm then 0 else rings_ * 0.16 * math.exp(-beat * 3) * (if math.floor(t * 30) % 2 == 0 then 1 else -1)
			local hangs = if s < 0.1 then 0 elseif calm then 0.3 * soft(span(s, 0.1, 0.5)) else 0.42 * over(span(s, 0.1, 0.36), 3)
			local sways = if calm then 0 else 0.035 * math.sin(t * 5.1) * rings_
			local lift = hung * CF(0, comes * 13 * size, 0)
			local gone = soft(span(s, 2.6, 2.9))
			Fx.set(strap, lift * CF(0, 13 * size * soft(span(s, 1.3, 1.7)) * (if sky then 0 else 1), 0) * A(0, sways * 0.3, 0), ONE * size * (if sky then 1 - soft(span(s, 1.3, 1.6)) else 1), if s > 1.72 then 1 else 0)
			local place = lift * CF(-5.4 * size, 3 * size, 0) * A(0, 0, -hangs) * CF(5.4 * size, -3 * size, 0) * A(sways, 0, 0) * CF(shakes, shakes * 0.6, 0)
			if falls > 0 then -- the last screw
				local floor = at.Y + 3.1 * size
				local top = place.Position.Y
				local time = math.sqrt(2 * math.max(1, top - floor) / 150)
				local w = falls - time
				local y = if w < 0 then top - 75 * falls * falls else floor + keys(w, { 0, 0, 0.13, 1.9, 0.27, 0, 0.35, 0.5, 0.42, 0 }) * size
				local tips = span(falls, 0, time) * 1.1 + 0.22 * soft(span(w, 0, 0.3)) + (if w > 0.4 then 0.1 * math.exp(-(w - 0.4) * 5) * math.sin(w * 34) else 0)
				place = CF(place.Position * FLAT + UP * y) * place.Rotation * A(-tips, 0, 0)
				Fx.beat(cast, falls, time, "last", function()
					heard("FdLast", place.Position, 1, 110)
					if not calm then
						for k = 1, if lite then 3 else 7 do
							Shock.burst(cast, CF(place.Position * FLAT + UP * (at.Y + 0.4)) * A(0, k * 0.9, 0) * CF(0, 0, -3 * size) * A(0.3, 0, 0), tint, 1, 2.2)
						end
					end
				end)
			end
			Fx.set(bell, place, ONE * size * (1 - gone), if gone >= 1 then 1 else 0)
			if ghost then
				if rings_ > 0.1 then
					Fx.set(ghost, place * CF(-shakes * 2.6, -shakes * 1.5, 0.1), ONE * size * 1.035, 0.62)
				else
					Fx.hide(ghost)
				end
			end
			-- The hammer: quick there, slower back
			local swing = if calm then 0 else keys(beat, { 0, 0.62, 0.3, -0.25, 0.7, -0.1, 1, 0.62 }) * rings_ + 0.3 * (rings_ - 1)
			Fx.set(hammer, lift * CF(0, 13 * size * soft(span(s, 1.3, 1.7)) * (if sky then 0 else 1), 0) * CF(PIVOT * size) * A(0, 0, -swing), ONE * size * (if sky then 1 - soft(span(s, 1.3, 1.6)) else 1), if s > 1.72 then 1 else 0)
			waves(arcs, lift * CF(0, 0, -1.5 * size), t, 7 * size, 20 * size, 1.15 * size, rings_)
			lamp.Brightness = (0.25 + 0.55 * Fx.dim()) * span(t, 0, 0.1) * (1 - soft(span(s, 0, 0.8)))
			lamp.Enabled = lamp.Brightness > 0.02
		end
		Fx.beat(cast, t, 0, "bell", function()
			if calm then
				return
			end
			local hole = hung.Position + UP * (if sky then 0 else math.min(high, ceiling) - (hung.Position.Y - at.Y))
			for k = 1, if sky then 0 elseif lite then 3 else 8 do -- plaster and dust out of the ceiling
				local turn = k * 0.785
				Shock.burst(cast, CFrame.lookAlong(hole - UP * 0.5 + V(math.sin(turn), 0, math.cos(turn)) * 5 * size, V(math.sin(turn), -0.9, math.cos(turn))), Color3.fromHex("B9B2A8"), 1, 2.6)
			end
			for _ = 1, if lite then 0 else 3 do
				Fx.throw(Fx.spot(cast, hung * CF(0, 0, -2)), "Spark", 8, { Color = Color3.fromHex("FFD27A"), LightInfluence = 0, Speed = N(26, 60), SpreadAngle = Vector2.new(180, 180), Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = N(90), Lifetime = N(0.15, 0.35), Size = Fx.swell(0.4, 1.5, 0.2, 0.3) })
			end
		end)
		for k = 0, math.ceil(lasts / 0.96) - 1 do
			Fx.beat(cast, t, k * 0.96, `rings{k}`, function()
				heard("FdBell", hung.Position, if k == 0 then 1 else 0.75, 120)
			end)
		end
		for k = 0, math.ceil(lasts / 1.9) - 1 do
			Fx.beat(cast, t, 0.3 + k * 1.9, `rains{k}`, function()
				heard("FdRain", at, 0.7, 90)
			end)
		end
		if t >= 0 and t < 0.5 and (mine or (at - workspace.CurrentCamera.CFrame.Position).Magnitude < 30) then
			Fx.push(if calm then 0 else keys(t, { 0, 6, 0.06, -5, 0.16, 2.5, 0.3, -1, 0.45, 0 }), 0)
		end

		-- Rain round whoever looks, as long as they are inside
		if #clouds > 0 then
			local eye = workspace.CurrentCamera.CFrame.Position
			local flat = (eye - at) * FLAT
			local reach = math.max(0, radius - 24)
			flat = if flat.Magnitude > reach then flat.Unit * reach else flat
			for i, one in clouds do
				one.part.CFrame = CF(at + flat + UP * math.min(ceiling - 2, 22)) * A(0, i * math.pi / 2, 0) * CF(13, 0, 20)
				one.rain.Enabled = t > OPENS[1] + 0.1 and s < -0.25
			end
		end

		-- What stays on the floor for a while
		for _, one in puddles do
			local wide = out(span(t, one.late, one.late + 1.1), 2) * (1 - soft(span(s, WET - 2.6 + one.late, WET + 0.1)))
			if wide < 0.02 then
				Fx.hide(one.model)
			else
				local k = one.size * wide
				Fx.set(one.model, CF(one.at - UP * 0.05) * A(0, one.turn, 0), V(k, 0.8, k), 0.38)
			end
		end
	end)

	if mine then
		Hands.Sign = function()
			if share < 0.02 then
				return nil
			end
			return { V(0.78, -2.05 + 1.5 * share, -2.5), V(-0.15, 1, -0.3), V(-1, 0.1, 0.2) }, nil
		end
	end
	local link = RunService.Stepped:Connect(function()
		local character = player and player.Character
		if character and character.Parent and share > 0.02 and not Fx.own(player) then
			Poses.apply(character, RINGS, share)
		end
	end)
	table.insert(cast.undo, function()
		link:Disconnect()
		if mine then
			Hands.Sign = nil
		end
	end)
end

function GearFxDrill.Cast(event: any)
	if event.at and not Fx.far(event.at) then
		start(event, event.when, event.stops or event.when + 5)
	end
end

-- For somebody who comes when it rings already.
function GearFxDrill.Ring(event: any)
	if event.at and not Fx.far(event.at) and not Fx.get(`Drill {event.by}`) then
		start(event, event.when, event.stops or event.when + 5)
	end
end

function GearFxDrill.Off(event: any)
	local cast = Fx.get(`Drill {event.by}`)
	if cast and workspace:GetServerTimeNow() < cast.when then
		Fx.stop(cast.name)
	end
end

local guides = 0 -- cardboard men that run at the moment

-- Out of the building, in good order, with an umbrella.
function GearFxDrill.Leave(event: any)
	local body = event.body :: Model?
	local root = body and body.Parent and (body.PrimaryPart or body:FindFirstChildWhichIsA("BasePart")) :: BasePart?
	if not body or not root or Fx.far(event.at) then
		return
	end
	local calm, heard, now = Fx.calm(), GearFxDrill.Sound, workspace:GetServerTimeNow()
	local lasts = math.max(0.5, (event.stops or now + 4) - now)
	local tall, broad = root.Size.Y / 2, math.max(root.Size.X, root.Size.Z) -- from its middle to the crown of its head, and how broad it is
	local high, across = Fx.Measure(body)
	if high and across then
		tall, broad = math.min(high - root.Size.Y / 2, 30), math.min(across, 14)
	end
	local wide = math.clamp(broad * 0.24, 0.6, 3.4)
	local leads = guides < 3
	local cast: Fx.Cast
	local brolly: Fx.Model, man: Fx.Model?
	local way, last, floor, asked = root.CFrame.LookVector * FLAT, root.Position, root.Position.Y - root.Size.Y / 2, -1
	local spot: Attachment
	cast = Fx.start(`Leaves {Fx.id(body)}`, now, lasts + 0.5, function(t, dt)
		if not body.Parent or not root.Parent then
			Fx.stop(cast.name)
			return
		end
		if not brolly then
			brolly = Shock.bring(cast, "GearDrillUmbrella", V(6.7, 6.5, 6.7), BLACK)
			man = if leads then Shock.bring(cast, "GearDrillMan", V(0.45, 5.2, 3.1), PAPER) else nil
			spot = Fx.spot(cast, root.CFrame)
			heard("FdUmbrella", root.Position, 0.7, 50)
		end
		local at = root.Position
		local goes = (at - last) * FLAT
		last = at
		if goes.Magnitude > 0.02 then
			way = way:Lerp(goes.Unit, 1 - math.exp(-6 * dt))
		end
		local front = if way.Magnitude > 0.05 then way.Unit else Vector3.zAxis
		local opens = if calm then soft(t / 0.3) else over(t / 0.28, 2.4)
		local shuts = soft(span(t, lasts, lasts + 0.35))
		local open = math.max(0.06, opens * (1 - shuts))
		local steps = if calm then 0 else math.abs(math.sin(t * 7.4)) * 0.16 * wide
		local top = at + UP * (tall + 0.35 * wide + steps)
		local stands = CFrame.lookAlong(top, front) * CF(0.3 * wide, 0, -0.9 * wide) * A(0.1, 0, 0.05 * math.sin(t * 7.4))
		Fx.set(brolly, stands, V(wide * open, wide * (1.55 - 0.55 * math.min(1, open)) * (1 - shuts), wide * open), if shuts >= 1 then 1 else 0)
		spot.WorldCFrame = stands
		if man then
			if t - asked > 0.15 then
				asked = t
				local foot = Fx.ray(at + front * (root.Size.Z / 2 + 5) + UP * 3, UP * -12)
				floor = if foot then foot.Position.Y else at.Y - root.Size.Y / 2
			end
			local hops = if calm then 0 else math.abs(math.sin(t * 9))
			local there = at + front * (root.Size.Z / 2 + 4.5)
			local pops = (if calm then soft(t / 0.3) else over(span(t, 0.1, 0.36), 2)) * (1 - shuts)
			Fx.set(man, CFrame.lookAlong(V(there.X, floor + 0.9 * hops, there.Z), front) * A(0.12 * math.cos(t * 9), 0, 0), ONE * math.max(0.01, 0.95 * pops), if shuts >= 1 then 1 else 0)
		end
	end)
	if leads then
		guides += 1
		table.insert(cast.undo, function()
			guides -= 1
		end)
	end
end

-- A fire that the rain has put out. CurseController says which.
function GearFxDrill.Steam(zone: BasePart)
	local at, calm = zone.Position, Fx.calm()
	if Fx.far(at) then
		return
	end
	local size = zone:GetAttribute("Size") :: Vector3? or V(zone.Size.X, 1, zone.Size.X)
	local cast: Fx.Cast
	cast = Fx.start(`Steam {Fx.id(zone)}`, workspace:GetServerTimeNow(), 2.4, function(t)
		for k = 0, if calm then 1 else 4 do
			Fx.beat(cast, t, 0.16 * k, `puff{k}`, function()
				if k == 0 then
					GearFxDrill.Sound("FdSteam", at, 0.9, 60)
				end
				local from = CF(at + V((roll(k, at.X) - 0.5) * size.X, size.Y * 0.7, (roll(k, at.Z) - 0.5) * size.Z))
				Fx.throw(Fx.spot(cast, from), if k % 2 == 0 then "HugeDust" else "HugeDustB", 2, { Color = Color3.fromHex("F2F6FA"), LightInfluence = 0.6, EmissionDirection = Enum.NormalId.Top, Speed = N(5, 11), Drag = 0.8, SpreadAngle = Vector2.new(24, 24), Lifetime = N(1, 1.7), Size = Fx.swell(1.4, 3.4, 4.6, 0.3) })
			end)
		end
	end)
end

-- Whoever runs on a wet floor.
function GearFxDrill.Slip(event: any)
	local body = event.body :: Model?
	local root = body and body.Parent and (body.PrimaryPart or body:FindFirstChildWhichIsA("BasePart")) :: BasePart?
	if not body or not root or Fx.far(event.at) then
		return
	end
	local calm = Fx.calm()
	local lasts = math.max(0.6, (event.stops or event.when + 1.3) - event.when)
	local foot = root.Position - UP * root.Size.Y / 2
	local cast: Fx.Cast
	cast = Fx.start(`Slips {Fx.id(body)}`, event.when, lasts, function(t)
		if not body.Parent then
			Fx.stop(cast.name)
			return
		end
		Fx.beat(cast, t, 0, "slips", function()
			GearFxDrill.Sound("FdSlip", root.Position, 0.9, 60)
			Fx.throw(Fx.spot(cast, CF(foot + UP * 1.5)), "DrillCrown", 1, { Lifetime = N(0.5), Size = S(root.Size.X * 1.6 + 2), LightInfluence = 0.3, ZOffset = 1.5 })
			for k = 1, if calm then 1 else 4 do
				Fx.throw(Fx.spot(cast, CF(foot + UP * 0.5) * A(0, k * 1.57, 0) * A(0.7, 0, 0)), "HugeDrop", 3, { EmissionDirection = Enum.NormalId.Front, Speed = N(14, 26), SpreadAngle = Vector2.new(30, 20), Acceleration = UP * -70, Lifetime = N(0.4, 0.7), Size = S(0.45, 0.2) })
			end
		end)
		if calm then
			return
		end
		local lies = soft(span(t, 0, 0.3)) * (1 - soft(span(t, lasts - 0.35, lasts)))
		local hop = if t < 0.34 then math.sin(t / 0.34 * math.pi) * 1.4 else 0
		Fx.Tugs[body] = CF(UP * (hop - 0.15 * root.Size.Y * lies)) * A(0, out(t / lasts, 2.4) * 12.566, 0) * A(1.25 * lies, 0, 0)
	end)
	table.insert(cast.undo, function()
		Fx.Tugs[body] = nil
	end)
end

return GearFxDrill
