--!strict
-- Overtime, see vfx/GearOvertime/BRIEF.md: the midnight oil burns on the back of whoever works late. The punch of the card is an event.
-- Running and panting hang on the attributes OverFrom, OverUntil and PantUntil of the player, so that somebody who comes later sees the rest
-- of it. Moment 0 is when the speed comes. Every piece is made once and used again. Only looks.
local Lighting: Lighting? = nil
pcall(function() -- not on the pretend client of the tests
	Lighting = game:GetService("Lighting")
end)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Client = script.Parent
local Fx = require(Client:WaitForChild("GearFx"))
local Poses = require(Client:WaitForChild("Poses"))

local GearFxOvertime = {}

local V, CF, A, N, S, K = Vector3.new, CFrame.new, CFrame.Angles, NumberRange.new, NumberSequence.new, NumberSequenceKeypoint.new
local UP, FLAT, WHITE = Vector3.yAxis, Vector3.new(1, 0, 1), Color3.new(1, 1, 1)
local BRASS, IVORY, GREY = Color3.fromHex("C8952F"), Color3.fromHex("FFF1D2"), Color3.fromHex("CFCBD8")
local LONG = 15 -- studs, the longest lock in the last hour
local STEP, COOLS = 4.5, 1.9 -- of one piece of the track, and the seconds until it is dark
local LOCKS = { "OverLockA", "OverLockB", "OverLockC" } -- round the own view
local FLAMES = { "OverFlameA", "OverFlameB", "OverFlameC" } -- the mane that others see: few broad tongues
local OUTSIDE = { mane = true, core = true, dusk = true } :: { [string]: boolean }
local LOWS, GAP = 9, 0.85 -- low flames on the fresh track, and the studs between two of them
local span, soft, out, over, keys, roll = Fx.span, Fx.soft, Fx.out, Fx.over, Fx.keys, Fx.roll

GearFxOvertime.Sound = function(_: string, _: Vector3, _: number, _: number, _: number?) end -- set by GearShow
GearFxOvertime.Step = function(_: number) end -- the hand of the own eyes pumps along, set by GearShow

-- Thrown forward, arms back like the tail of a kite. And afterwards: hanging from the own shoulders
local RUNS = { Root = A(-0.34, 0, 0), Waist = A(-0.2, 0, 0), Neck = A(0.42, 0, 0) } :: Poses.Pose
local ARMS = { LeftShoulder = A(-1.15, 0, -0.34), RightShoulder = A(-1.15, 0, 0.34), LeftElbow = A(0.12, 0, 0), RightElbow = A(0.12, 0, 0) } :: Poses.Pose
local PANTS = { Waist = A(-0.62, 0, 0), Neck = A(-0.12, 0, 0) } :: Poses.Pose
local HANGS = { LeftShoulder = A(0.62, 0, 0.06), RightShoulder = A(0.62, 0, -0.06), LeftElbow = A(0.12, 0, 0), RightElbow = A(0.12, 0, 0) } :: Poses.Pose

-- The colours ----------------------------------------------------------------------------------------------------------------------------------
-- Of the three hours, from the root of a lock to its tip. fire, night and heart are what the runner sees around the own view. mane, core and
-- dusk are the mane as others see it: the mass of the fire, its white heart, and a few dark tongues behind it.
local HOURS = {
	fire = { { "FFE2A0", "FF8A32", "4A2A86" }, { "FFF3C4", "FFBE3C", "6A3A90" }, { "E6FAFF", "2E9CFF", "1E1C86" } },
	night = { { "6A3A7A", "33237A", "140F3C" }, { "7C4A7E", "3C2A88", "171142" }, { "3C5CC8", "1E2A92", "0C0E3E" } },
	mane = { { "FFE08A", "FF7E1A", "FF430E" }, { "FFF0B0", "FFB820", "FF9410" }, { "D8F4FF", "2C98FF", "1B52F0" } },
	core = { { "FFFFF2", "FFEDAE", "FF9A2A" }, { "FFFFF2", "FFE998", "FFBE2C" }, { "FFFFFF", "CDF2FF", "55B8FF" } },
	dusk = { { "FF7A20", "A8402C", "3A2878" }, { "FFC040", "A86C40", "3E2C80" }, { "3CA0FF", "2448C0", "12125C" } },
	drop = { { "FFB040", "FF7E1A", "FF430E" }, { "FFE070", "FFB820", "FF9410" }, { "9ADCFF", "2C98FF", "1B52F0" } }, -- what tore off: no white root any more
	heart = { { "FFF6DC", "FFC870", "FF8A32" }, { "FFFCEC", "FFE38C", "FFB83C" }, { "FFFFFF", "A8E6FF", "3AA4FF" } },
} :: { [string]: { { any } } }
for _, hours in HOURS do
	for _, row in hours do
		for i, hex in row do
			row[i] = Color3.fromHex(hex)
		end
	end
end
local tones: { [string]: { [number]: ColorSequence } } = { fire = {}, night = {}, heart = {}, mane = {}, core = {}, dusk = {}, drop = {} }
local function tone(kind: string, hour: number): ColorSequence -- hour: 0 to 2, in between it is mixed. Each mix is made once
	local nth = math.floor(hour * 10 + 0.5)
	local known = tones[kind][nth]
	if not known then
		local from = math.clamp(nth // 10, 0, 1)
		local a, b, u = HOURS[kind][from + 1], HOURS[kind][from + 2], nth / 10 - from
		local function mix(i: number): Color3
			return a[i]:Lerp(b[i], u)
		end
		known = ColorSequence.new({ ColorSequenceKeypoint.new(0, mix(1)), ColorSequenceKeypoint.new(0.3, mix(2)), ColorSequenceKeypoint.new(1, mix(3)) })
		tones[kind][nth] = known
	end
	return known
end
local clears: { [number]: NumberSequence } = {}
local function clear(much: number): NumberSequence
	local nth = math.floor(math.clamp(much, 0, 1) * 20 + 0.5)
	clears[nth] = clears[nth] or S(nth / 20)
	return clears[nth]
end

local function root(player: Player): BasePart?
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
end
local function title(player: Player): string
	return `Overtime {player.UserId}`
end
local SPARK = { LightInfluence = 0, LightEmission = 0.85, Brightness = 2, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = N(90, 90) } :: { [string]: any }
local function sparks(on: Instance, color: Color3, props: { [string]: any }): ParticleEmitter
	local all = table.clone(SPARK)
	all.Color = color
	for key, value in props do
		all[key] = value
	end
	return Fx.emitter(on, "ConflictSpark", all)
end

-- The clock that is not there -----------------------------------------------------------------------------------------------------------

function GearFxOvertime.Cast(event: any)
	local player = Players:GetPlayerByUserId(event.who or event.by)
	local body = player and root(player)
	if not player or not body or Fx.far(body.Position) then
		return
	end
	local pace = math.max(0.1, event.when - (event.from or event.when - 0.35)) / 0.35
	local clock: Fx.Model, card: Fx.Model, scale: number
	local cast: Fx.Cast
	local own = Fx.own(player)
	cast = Fx.start(`Clock {player.UserId}`, event.when, 0.55, function(t)
		local u = if t < 0 then t / pace else t
		local now = root(player)
		if not now then
			Fx.stop(cast.name)
			return
		end
		if not clock then
			clock = Fx.model(cast, "GearClock") or Fx.plain(cast, {
				{ "Case", V(2.2, 2.6, 1.1), V(0, 1.3, 0), BRASS, nil, Enum.Material.Metal },
				{ "Face", V(1.5, 1.4, 0.14), V(0, 1.5, -0.56), IVORY, nil },
			}, V(2.2, 2.6, 1.1))
			scale = (if own then 1.25 else 1.7) / clock.size.Y
			card = Fx.model(cast, "GearCard") or Fx.plain(cast, { { "Card", V(0.7, 1.1, 0.06), V(0, 0.55, 0), IVORY, nil } }, V(0.7, 1.1, 0.06))
		end
		-- In front of the chest, a little to the right, so that the own eyes see it too. It is knocked down, jumps and is gone
		local base = now.CFrame * CF(if own then 1.5 else 1.2, if own then -0.7 else -0.3, -3.1) * A(0, math.pi + 0.35, 0)
		local size = over(span(u, -0.35, -0.24), 1.6) * (1 - soft(span(u, 0.06, 0.26)))
		local high = size * keys(u, { -0.21, 1, -0.18, 0.66, -0.11, 1.14, -0.06, 1 })
		Fx.pose(clock, base * A(0, 0, keys(u, { -0.21, 0, -0.18, 0.1, -0.1, -0.04, 0, 0, 0.1, 0.5 })) * CF(0, 2.2 * span(u, 0.04, 0.26) ^ 2, 0), math.max(size, 0.02) * scale, math.max(high, 0.02) * scale)
		local drop = span(u, -0.32, -0.21) ^ 2
		Fx.pose(card, base * CF(0, (if own then 1.35 else 1.9) * (1 - drop) + (if own then 0.7 else 1), 0), if u < -0.16 then 0.8 else 0.01, if u < -0.16 then 0.8 else 0.01)
		Fx.beat(cast, u, -0.35, "punch", function()
			GearFxOvertime.Sound("OtPunch", now.Position, 0.6, 40)
		end)
		Fx.beat(cast, u, -0.21, "sparks", function() -- all to one side
			sparks(Fx.spot(cast, base * CF(0, 1.1, 0) * A(0, 0, -0.9)), HOURS.heart[1][2], { EmissionDirection = Enum.NormalId.Top, Speed = if own then N(3, 7) else N(7, 20), SpreadAngle = Vector2.new(26, 26), Acceleration = UP * -40, Lifetime = N(0.2, 0.5), Size = Fx.swell(0.3, 0.7, 0, 0.2) }):Emit(Fx.few(if own then 6 else 12))
		end)
		Fx.beat(cast, u, -0.20, "inhale", function()
			GearFxOvertime.Sound("OtInhale", now.Position, 0.4, 40)
		end)
	end)
end

-- One lock of fire --------------------------------------------------------------------------------------------------------------------------

type Lock = { beam: Beam, a: Attachment, b: Attachment, kind: string, home: Vector3, fan: Vector3, long: number, wide: number, phase: number, size: number, goal: number, due: number, nth: number, from: Vector3?, to: Vector3?, hour: ColorSequence?, fade: NumberSequence? }
local LOOKS = {
	fire = { LightInfluence = 0, LightEmission = 0.35, Brightness = 1.55, ZOffset = 0.1 },
	night = { LightInfluence = 0.2, LightEmission = 0, Brightness = 1, ZOffset = -0.5 },
	heart = { LightInfluence = 0, LightEmission = 0.7, Brightness = 1.7, ZOffset = 0.45 },
	mane = { LightInfluence = 0, LightEmission = 0.3, Brightness = 1.35, ZOffset = 0.1 }, -- hardly see-through, or there would be no mass
	core = { LightInfluence = 0, LightEmission = 0.5, Brightness = 1.4, ZOffset = 0.5 },
	dusk = { LightInfluence = 0.1, LightEmission = 0, Brightness = 1, ZOffset = -1.8 },
} :: { [string]: { [string]: any } }
local function lock(cast: Fx.Cast, kind: string, i: number, segments: number): Lock
	local a, b = Fx.spot(cast, CF()), Fx.spot(cast, CF())
	local beam = Fx.beam(cast, (if OUTSIDE[kind] then FLAMES else LOCKS)[i % 3 + 1], a, b, LOOKS[kind])
	beam.Segments, beam.Enabled, beam.Width0, beam.Width1 = segments, false, 0, 0
	return { beam = beam, a = a, b = b, kind = kind, home = Vector3.zero, fan = Vector3.zero, long = 1, wide = 1, phase = i * 2.4, size = 1, goal = 1, due = 0, nth = i }
end
-- A lock from here to there. leaves, comes: which way it goes at its root and at its tip. as: in the colours of another kind.
local function lay(one: Lock, from: Vector3, to: Vector3, leaves: Vector3, comes: Vector3, wide: number, hour: number, gone: number, flat: boolean?, as: string?)
	local beam, way = one.beam, to - from
	local far = way.Magnitude
	beam.Enabled = far > 0.06 and gone < 0.97 and wide > 0.01
	if not beam.Enabled then
		return
	end
	local function turned(at: Vector3, look: Vector3): CFrame
		look = if look.Magnitude > 0.01 then look.Unit else way.Unit
		look = if math.abs(look.Y) > 0.995 then (look + V(0.08, 0, 0.05)).Unit else look
		return CFrame.lookAlong(at, look) * A(0, math.pi / 2, 0) * (if flat then A(-math.pi / 2, 0, 0) else CFrame.identity)
	end
	one.a.WorldCFrame, one.b.WorldCFrame = turned(from, leaves), turned(to, comes)
	beam.CurveSize0, beam.CurveSize1 = far * 0.34, far * 0.34
	beam.Width0, beam.Width1 = wide * 0.8, wide * 1.25
	local now, fade = tone(as or one.kind, hour), clear(gone)
	if one.hour ~= now then
		one.hour, beam.Color = now, now
		if one.kind == "mane" or one.kind == "core" then -- each hour burns brighter than the one before
			beam.Brightness = LOOKS[one.kind].Brightness * (1 + 0.08 * hour)
		end
	end
	if one.fade ~= fade then
		one.fade, beam.Transparency = fade, fade
	end
end
-- Flames do not grow smoothly. Each has its own moments to jump to another length, and every third time it is another drawing.
local function flicker(one: Lock, t: number, dt: number, jumps: boolean): number
	if not jumps then
		return 1 + 0.09 * math.sin(t * 3 + one.phase)
	end
	if t >= one.due or t < one.due - 1 then
		one.nth += 1
		one.due = t + 0.085 + 0.05 * roll(one.nth, one.phase)
		one.goal = 0.72 + 0.46 * roll(one.phase, one.nth)
		if one.nth % 3 == 0 then
			one.goal = 0.66
			one.beam.Texture = Fx.art((if OUTSIDE[one.kind] then FLAMES else LOCKS)[(one.nth // 3 + math.floor(one.phase)) % 3 + 1])
		end
	end
	one.size += (one.goal - one.size) * math.min(1, dt * 20)
	return one.size
end

-- Where on the body they grow, seen from its chest: neck, shoulders, back, waist, head. None at the legs, the fire streams away from the back
local HOMES = { V(0, 1.3, 0.35), V(-0.95, 0.85, 0.3), V(0.95, 0.8, 0.3), V(0, 0.75, 0.55), V(-0.55, 0.3, 0.6), V(0.5, 0.4, 0.6), V(0, -0.15, 0.55), V(0, 1.85, 0.25), V(-0.6, -0.45, 0.45), V(0.6, -0.5, 0.45), V(0.5, 1.15, 0.4), V(-0.5, 1.1, 0.4) }
local HEART = V(0, 0.4, 0.5) -- the middle of it, where its long axis begins
local KINDS = { "mane", "core", "mane", "mane", "core", "mane", "dusk" }

-- The run and what comes after -------------------------------------------------------------------------------------------------------------

local function run(player: Player, from: number, till: number, pant: number)
	local cast: Fx.Cast
	local last, ends = till - from, pant - from
	local second, third = last / 3, last - 2 -- when the next hour begins
	local calm, heard = Fx.calm(), GearFxOvertime.Sound
	local jumps = Fx.flashes()
	local lite = calm or Fx.few(10) < 7
	local built = false
	local mane: { Lock }, crown: { Lock }, kicks: { Lock }, edge: { Lock }, rush: { Lock }, tiny: { Lock } = {}, {}, {}, {}, {}, {}
	local bursts: { { born: number, at: Vector3, size: number, hour: number } } = {}
	local torn: { Lock }, tears: { { born: number, at: Vector3, way: Vector3, size: number } } = {}, {} -- small flames that tore off
	local nthTear, tearAt = 0, 0
	local lows: { Lock }, lit_: { { born: number, at: Vector3, size: number } } = {}, {}
	local nthLow, walked = 0, 0
	local kicked: { { born: number, at: Vector3, way: Vector3 } } = {}
	local track: { { beam: Beam, a: Attachment, b: Attachment, born: number, hour: number, from: Vector3?, to: Vector3? } } = {}
	local wisps: { { beam: Beam, a: Attachment, b: Attachment } } = {}
	local now_ = 0 -- the piece of the track that grows right now
	local heels: Attachment, mouth: Attachment, crest: Attachment
	local chips: ParticleEmitter, embers: ParticleEmitter, breath: ParticleEmitter, grey: ParticleEmitter
	local light: PointLight
	local grade: ColorCorrectionEffect?
	local seen: Vector3? = nil
	local slow: Vector3? = nil -- where the tips still think it goes
	local foot, stepped, nthKick, ticked, breaths, breathed = 1, 0, 0, 0, 0, -9
	local quick, looked, low = 0, -9, 0

	local function build()
		built = true
		local own = Fx.own(player)
		local many = if lite or player == Players.LocalPlayer then 16 else 24 -- the own eyes see theirs only when something else has the camera
		for i = 1, many do
			local kind = KINDS[(i - 1) % #KINDS + 1]
			local one = lock(cast, kind, i, if lite then 6 else 9)
			local home = HOMES[(i - 1) % #HOMES + 1]
			one.home = home + V((roll(7, i) - 0.5) * 0.45, (roll(8, i) - 0.5) * 0.4, 0)
			-- How far along the axis it reaches. Those near the middle are the longest, so that all together end in one point
			local outside = math.min(1, ((home - HEART) * V(1, 0.8, 0)).Magnitude / 1.3)
			one.long = if kind == "core" then 0.3 + 0.22 * roll(9, i) elseif kind == "dusk" then 0.42 + 0.14 * roll(9, i) else 1.12 - 0.34 * outside - 0.5 * roll(9, i) ^ 1.2
			one.wide = (if kind == "core" then 1.7 elseif kind == "dusk" then 1.5 else 3.5) * (0.85 + 0.4 * roll(10, i)) * (if many < 24 then 1.25 else 1) -- fewer have to be as full
			mane[i] = one
		end
		for i = 1, if calm then 0 elseif lite or player == Players.LocalPlayer then 5 else 10 do
			torn[i] = lock(cast, "mane", i, 4)
			tears[i] = { born = -9, at = Vector3.zero, way = UP, size = 1 }
		end
		for i = 1, if calm then 0 elseif lite then 8 else 14 do
			crown[i] = lock(cast, if not own then "mane" elseif i % 4 == 0 then "night" else "fire", i, 6)
		end
		for i = 1, if calm then 0 else 6 do
			kicks[i] = lock(cast, "mane", i, 4)
			kicked[i] = { born = -9, at = Vector3.zero, way = UP }
		end
		for i = 1, if lite then 5 else LOWS do
			lows[i] = lock(cast, "mane", i, 5)
			lit_[i] = { born = -9, at = Vector3.zero, size = 1 }
		end
		for i = 1, 3 do
			tiny[i] = lock(cast, if i == 1 then "heart" else "fire", i, 4)
		end
		if player == Players.LocalPlayer then
			for i = 1, if lite then 7 else 11 do
				edge[i] = lock(cast, if i == 2 or i >= 10 then "heart" elseif i == 3 or i == 4 or i == 5 then "night" else "fire", i, 8)
			end
			for i = 1, if calm then 0 elseif lite then 7 else 14 do
				rush[i] = lock(cast, "fire", i, 2)
			end
			if not calm and Lighting then
				local new = Instance.new("ColorCorrectionEffect")
				new.Name, new.Parent, grade = "GearOvertime", Lighting, new
			end
		end
		for i = 1, if lite then 6 else 10 do
			local a, b = Fx.spot(cast, CF()), Fx.spot(cast, CF())
			local beam = Fx.beam(cast, "OverTrack", a, b, { Segments = 1, FaceCamera = false, Width0 = 2.5, Width1 = 2.5, LightInfluence = 0, LightEmission = 0.3, Brightness = 1.3, ZOffset = 0.05 })
			beam.Enabled = false
			track[i] = { beam = beam, a = a, b = b, born = -9, hour = 0, from = nil, to = nil }
		end
		for i = 1, if lite then 1 else 2 do
			local a, b = Fx.spot(cast, CF()), Fx.spot(cast, CF())
			local beam = Fx.beam(cast, "OverWisp", a, b, { Segments = 10, Width0 = 0.25, Width1 = 1.5, TextureMode = Enum.TextureMode.Wrap, TextureLength = 3.6, TextureSpeed = 0.5 + 0.2 * i, LightInfluence = 0.7, LightEmission = 0.1, Color = ColorSequence.new(GREY), Transparency = S({ K(0, 0.3), K(0.4, 0.45), K(1, 1) }) })
			beam.Enabled = false
			wisps[i] = { beam = beam, a = a, b = b }
		end
		heels, mouth, crest = Fx.spot(cast, CF()), Fx.spot(cast, CF()), Fx.spot(cast, CF())
		chips = sparks(heels, HOURS.heart[1][2], { EmissionDirection = Enum.NormalId.Back, Speed = N(4, 15), SpreadAngle = Vector2.new(40, 40), Acceleration = UP * -22, Lifetime = N(0.3, 0.6), Size = Fx.swell(0.3, 0.6, 0, 0.2) })
		embers = sparks(crest, HOURS.fire[1][2], { EmissionDirection = Enum.NormalId.Back, Speed = N(10, 24), SpreadAngle = Vector2.new(20, 20), Drag = 0.8, Acceleration = UP * 2, Lifetime = N(0.4, 0.8), Size = Fx.swell(0.15, 0.4, 0, 0.15) })
		breath = Fx.emitter(mouth, "ConflictMist", { Color = Color3.fromHex("F2F0F6"), EmissionDirection = Enum.NormalId.Front, Speed = N(4, 7), Drag = 3, SpreadAngle = Vector2.new(9, 9), Acceleration = UP * 2, RotSpeed = N(-40, 40), Rotation = N(0, 360), Lifetime = N(0.7, 1), Size = Fx.swell(0.3, 1, 1.6, 0.15), Transparency = S({ K(0, 0.35), K(0.4, 0.5), K(1, 1) }) })
		grey = Fx.emitter(crest, "ConflictMistB", { Color = Color3.fromHex("9C97AA"), EmissionDirection = Enum.NormalId.Top, Speed = N(2, 7), Drag = 2, SpreadAngle = Vector2.new(60, 60), Acceleration = UP * 5, RotSpeed = N(-50, 50), Rotation = N(0, 360), Lifetime = N(0.8, 1.5), Size = Fx.swell(0.7, 2.6, 4, 0.3), Transparency = S({ K(0, 0.25), K(0.35, 0.5), K(1, 1) }) })
		light = Fx.light(cast, HOURS.fire[1][2], 20)
	end

	-- How much of the mane is there
	local function grown(t: number): number
		if calm then
			return 0.85 * soft(span(t, 0, 0.5)) * (1 - 0.55 * soft(span(t, last - 0.8, last)))
		end
		local size = if t < 0 then 0.17 * over(span(t, -0.14, -0.06), 1.4) else keys(t, { 0, 0.17, 0.05, 1, 0.09, 1.5, 0.2, 0.84, 0.32, 1.07, 0.42, 1 })
		for _, at in { second, third } do
			size *= keys(t - at, { -0.14, 1, -0.02, 0.36, 0.06, 1.45, 0.17, 0.88, 0.29, 1.06, 0.4, 1 })
		end
		return size * keys(t - last, { -0.8, 1, -0.7, 0.5, -0.56, 1.1, -0.42, 0.38, -0.28, 0.85, -0.16, 0.24, -0.06, 0.55, 0, 0.5 })
	end

	cast = Fx.start(title(player), from, ends + 0.2, function(t, dt)
		local body = root(player)
		if not body or (player:GetAttribute("OverFrom") == nil and player:GetAttribute("PantUntil") == nil) then
			Fx.stop(cast.name)
			return
		end
		if not built then
			build()
		end
		local camera = workspace.CurrentCamera
		local own = Fx.own(player)
		local hidden = Fx.far(body.Position)
		local thin = camera ~= nil and (camera.CFrame.Position - body.Position).Magnitude > 60 -- from far away every second lock is enough
		local at = body.CFrame
		local moved = if seen then (body.Position - seen) * FLAT else Vector3.zero
		seen = body.Position
		if moved.Magnitude > 12 then -- carried off somewhere else: nothing may be drawn from there to here
			moved = Vector3.zero
			if track[now_] then
				now_ = now_ % #track + 1
				track[now_].from = nil
			end
		end
		quick += ((if dt > 0 then math.min(60, moved.Magnitude / dt) else 0) - quick) * math.min(1, dt * 12)
		local speed = quick
		local back = if moved.Magnitude > 0.02 then -moved.Unit else -(at.LookVector * FLAT + V(0, 0, 1e-3)).Unit
		local lagged = (slow or back):Lerp(back, math.min(1, dt * 7))
		lagged = if lagged.Magnitude > 0.05 then lagged.Unit else back
		slow = lagged
		local side = back:Cross(UP)
		local feet = body.Position - UP * 2.95
		if t >= looked then -- where the floor really is: not every body stands at the same height
			looked = t + 0.08
			local floor = if hidden then nil else Fx.ray(body.Position, UP * -7)
			low = if floor then floor.Position.Y else feet.Y
		end
		local ground = V(feet.X, if math.abs(low - feet.Y) < 2.5 then low else feet.Y, feet.Z)
		local runs, loose = t >= 0 and t < last, t - last
		local hour = if calm then 2 * soft(span(t, second, third)) else span(t, second, second + 0.12) + span(t, third, third + 0.12)
		local grows = grown(t)
		local hot: Color3 = HOURS.fire[math.clamp(math.floor(hour + 1.5), 1, 3)][2]

		-- Light out of the room, into the back. Afterwards the same locks are the crown
		local draws = span(t, -0.22, -0.08)
		for i, one in crown do
			if t < 0 then
				local turn = (i + 0.7 * roll(cast.seed, i)) / #crown * math.pi * 2
				local reach = 5 + 4 * roll(cast.seed, i + 20)
				local way = V(math.cos(turn), 0.15 + 0.75 * roll(cast.seed, i + 40), math.sin(turn)).Unit
				local goal = body.Position + UP * 0.5 - at.LookVector * (if own then -1.5 else 0.6)
				local near, far = reach * (1 - soft(span(draws, 0, 0.8))), reach * (1 - draws ^ 2) * 1.15
				local round = way:Cross(UP)
				lay(one, goal + way * near * 0.5, goal + way * far, (way + round * 0.9).Unit, (way - round * 0.6).Unit, if hidden or draws <= 0 then 0 else (if own then 0.3 else 0.5) * (1 - 0.5 * draws), 0, if own then 0.35 else 0.15)
			else
				local burst = bursts[1 + (i - 1) % math.max(1, #bursts)]
				local u = if burst then t - burst.born else 9
				if burst and burst.hour == 2 and not own then
					-- The last hour: a ring of low flames that runs along round the feet for a second
					local gone = soft(span(u, 0.75, 1.15))
					if gone >= 0.97 or hidden or not runs then
						one.beam.Enabled = false
					else
						local turn = (i + 0.7 * roll(7, i)) / #crown * math.pi * 2
						local way = V(math.cos(turn), 0, math.sin(turn))
						local high = (1.3 + 1.5 * roll(8, i)) * keys(u, { 0, 0, 0.07, 1.7, 0.22, 1, 0.75, 0.9, 1.15, 0.3 }) * flicker(one, t, dt, jumps)
						local sway = math.sin(t * 12 + one.phase)
						local start = ground + way * (1 + 0.9 * out(u * 5)) + back * 0.5
						local up = (UP + way * 0.45 + back * 0.75 + side * sway * 0.2).Unit
						one.beam.FaceCamera = true
						lay(one, start, start + up * high, way * 0.8 + UP, UP * 0.7 + back + side * sway * 0.5, 1.15 * (0.5 + 0.5 * math.min(1.6, high / 2)), 2, gone)
						one.beam.Width0 *= 0.35
					end
					continue
				end
				local flat = i % 2 == 0
				local gone = soft(span(u, if flat then 0.2 else 0.12, if flat then 0.62 else 0.4))
				if not burst or gone >= 0.97 or hidden then
					one.beam.Enabled = false
				else
					local seed = cast.seed + burst.born
					local turn = (i + 0.9 * (roll(seed, i) - 0.5)) / #crown * math.pi * 2
					local way = V(math.cos(turn), 0, math.sin(turn))
					local long = burst.size * (5 + 5.5 * roll(seed, i + 20)) * (if own then 1.7 else 1) -- the own eyes only see the floor from six studs on
					local far = long * keys(u, { 0, 0.05, 0.1, 1.1, 0.2, 1, 0.9, 1.15 })
					local near = math.min(far * 0.96, 0.9 + long * 0.4 * soft(span(u, 0.1, if flat then 0.7 else 0.45))) -- its root runs after its tips
					local slim = math.min(1, 0.15 + 1.1 * (far - near) / long) -- it gets thinner as it burns away, or a stump would stay
					if flat then
						one.beam.FaceCamera = false
						lay(one, burst.at + way * near + UP * 0.1, burst.at + way * far + UP * (0.1 + 0.02 * i), way, (way + way:Cross(UP) * 0.5 * (roll(seed, i + 30) - 0.5)).Unit, 2.6 * burst.size * slim, burst.hour, gone, true, if own then (if gone > 0.3 then "night" else nil) else "mane")
					else
						one.beam.FaceCamera = true
						lay(one, burst.at + way * near, burst.at + way * far * 0.72 + UP * far * 0.55, (way + UP * 0.1).Unit, (way * 0.25 + UP).Unit, 2.2 * burst.size * slim, burst.hour, gone, false, if own then (if gone > 0.3 then "night" else nil) else "mane")
					end
				end
			end
		end
		local function burst(size: number, hour_: number)
			bursts[1] = { born = t, at = if own then feet else ground, size = size, hour = hour_ }
			embers.Color, chips.Color = ColorSequence.new(HOURS.fire[hour_ + 1][2]), ColorSequence.new(HOURS.heart[hour_ + 1][2])
			if not hidden then
				embers:Emit(Fx.few(math.floor(18 * size)))
				chips:Emit(Fx.few(math.floor(12 * size)))
			end
		end

		-- The mane
		local trunk = player.Character and (player.Character:FindFirstChild("UpperTorso") or player.Character:FindFirstChild("Torso")) :: BasePart?
		local chest = if trunk then trunk.CFrame * CF(0, if trunk.Name == "Torso" then 0 else -0.4, 0) else at -- it bends forward, and the fire with it
		local lean = 0.3 + 0.66 * math.min(1, speed / 17)
		local reach = LONG * (0.72 + 0.24 * hour) * math.min(1.2, grows) * (0.5 + 0.5 * math.min(1, speed / 15))
		local shown = not own and not hidden and t > -0.14 and loose < 0.55
		local stream = (lagged * lean + UP * (1.16 - lean)).Unit -- it rises a little, so that it has a point from behind too
		local burns = if calm then hour elseif t >= third then 2 elseif t >= second then 1 else 0 -- from one picture to the next, or gold would turn grey on its way to blue
		local heart = chest * HEART
		local rises = side:Cross(stream).Unit -- across the fire, up or down
		rises = if rises.Y < 0 then -rises else rises
		for i, one in mane do
			if not shown or (thin and i % 2 == 0) or (t < 0 and one.kind ~= "core") then
				one.beam.Enabled = false
			elseif loose >= 0 then -- let go: it stays where it was and goes out from its root
				local a, b = one.from, one.to
				if a and b then
					local late = 0.14 * roll(11, i)
					local u = soft(span(loose, late, late + 0.38))
					local rise = UP * 1.6 * loose
					lay(one, a:Lerp(b, u * 0.9) + rise, b + rise * 1.6, b - a, b - a + UP * 2, one.wide * 0.7 * (1 - 0.5 * u), 2, u)
				else
					one.beam.Enabled = false
				end
			else
				local long = reach * one.long * flicker(one, t, dt, jumps)
				local start = chest * one.home
				-- A wave runs from the root to the tip: the tip does later what the root does now, and both ends bend the same way, which is an S
				local swing = t * (if calm then 2.6 else 9.5) + one.phase * 0.35
				local wave, lift = math.sin(swing - 4.4), math.cos(swing * 0.83 - 4.4 + one.phase)
				local off = start - heart
				local share = math.min(1, one.long * 0.95)
				-- All tips lean in towards one axis, so that it is a comet and never a fan or a wing
				local tip = heart + stream * long + off * (0.95 - 0.7 * share) + (rises * wave * 0.1 + side * lift * 0.05) * long
				if tip.Y < ground.Y + 1.2 then
					tip = V(tip.X, ground.Y + 1.2, tip.Z)
				end
				local wide = one.wide * (0.86 + 0.14 * burns) * math.clamp(0.2 + 0.85 * grows, 0.2, 1.25)
				local bend = if calm then 0.3 else 0.72
				lay(one, start, tip, stream + off * 0.16 + rises * math.cos(swing) * bend * 0.5 + side * lift * 0.15, stream - off * 0.1 + rises * (0.18 + math.cos(swing - 1.3) * bend * 1.3), wide, burns, if one.kind == "dusk" then 0.5 else 0)
				if t >= tearAt and runs and grows > 0.5 and #torn > 0 and one.kind == "mane" and i % 5 == nthTear % 5 and speed > 6 then -- its tip tears off
					tearAt = t + 0.07
					nthTear = nthTear % #torn + 1
					local new = tears[nthTear]
					new.born, new.at, new.size = t, start:Lerp(tip, 0.8), 1.5 + 1.3 * roll(nthTear, t)
					new.way = (stream + rises * 0.25 * wave + side * 0.2 * lift).Unit
				end
				one.from, one.to = start, tip
			end
		end

		for i, one in torn do
			local tear = tears[i]
			local age = t - tear.born
			if age > 0.42 or not shown then
				one.beam.Enabled = false
			else
				local u = age / 0.42
				local from_ = tear.at + tear.way * 5 * age + UP * 3 * age
				lay(one, from_, from_ + tear.way * tear.size * (1.5 - 0.7 * u), tear.way + UP * 0.4, tear.way - UP * 0.3, tear.size * 0.55 * (1 - 0.6 * u), burns, soft(span(u, 0.4, 1)), false, "drop")
				one.beam.Width0 = 0 -- a point at both ends
			end
		end

		-- The own eyes: fire from the lower corners and the sides, and off the fist. The middle stays free
		local inside = own and camera ~= nil and not hidden
		local pump = math.abs(math.sin(stepped / 4.6 * math.pi * 0.5))
		for i, one in edge do
			if not inside or t < -0.14 or loose > 0.35 or not camera or (t < 0 and i > 3) then
				one.beam.Enabled = false
				continue
			end
			local view = camera.CFrame
			local high = math.tan(math.rad(camera.FieldOfView) / 2) * 2.7
			local wide = high * (if camera.ViewportSize.Y > 0 then camera.ViewportSize.X / camera.ViewportSize.Y else 1.78)
			local size = grows * (0.82 + 0.12 * hour) * flicker(one, t, dt, jumps)
			local sway = math.sin(t * 9 + one.phase)
			local start, go: Vector3, bulk = Vector3.zero, UP, 0.9
			if i <= 3 then -- the fist
				start = V(1.34 + 0.07 * (i - 2), -1.16 + 0.12 * pump, -2.75)
				go = V(0.34 + 0.24 * (i - 2) + 0.14 * sway, 0.75 - 0.10 * i, 0.35)
				size *= 1.5
				bulk = 0.42
			else -- i 4 to 11: in turn left and right, out of the lower corners, the outer ones the highest. Their roots are below the view
				local which = if i % 2 == 0 then -1 else 1
				local inner = (i - 4) // 2
				start = V(which * wide * (1.05 - 0.13 * inner), high * (-1.32 + 0.05 * pump), -2.7)
				go = V(which * (0.05 - 0.05 * inner) + 0.06 * sway, 1, 0.08)
				size *= (1.8 - 0.36 * inner) * high
				bulk = (0.66 - 0.06 * inner) * high
			end
			local a, b = view * start, view * (start + go * size)
			local away = if loose > 0 then soft(loose / 0.35) else 0
			lay(one, a, b, view:VectorToWorldSpace(go + V(0.5 * sway, 0, 0)), view:VectorToWorldSpace(go + V(-0.7 * sway, 0.1, 0)), bulk * (if one.kind == "night" then 1.5 else 1) * math.min(1.2, 0.3 + grows), hour, 0.12 + 0.88 * away)
		end
		for i, one in rush do -- light that rushes by, each at its own distance
			if not inside or not runs or speed < 7 or not camera then
				one.beam.Enabled = false
				continue
			end
			local turn = (i + 0.6 * roll(12, i)) / #rush * math.pi * 2
			local far = 4.2 + 3.4 * roll(13, i)
			local long = 3.5 + 4 * roll(14, i)
			local place = (t * (30 + speed * 1.3 + 9 * hour) * (0.8 + 0.5 * roll(15, i)) + 26 * roll(16, i)) % 26
			local high = math.max(-3.8, math.sin(turn) * far * 0.75)
			local middle = camera.CFrame.Position + side * math.cos(turn) * far + UP * high + back * (place - 22)
			lay(one, middle, middle + back * long, back, back, 0.36 * grows, hour, 1 - 0.75 * soft(place / 6))
		end

		-- Steps. Fire kicks up at each heel, and the card moves in the own fist
		local fall = (body :: any).AssemblyLinearVelocity
		local touches = fall ~= nil and math.abs(fall.Y) < 8
		stepped += moved.Magnitude
		heels.WorldCFrame = CFrame.lookAlong(feet + UP * 0.4, -back)
		crest.WorldCFrame = CFrame.lookAlong((at * CF(0, 0.9, 0.5)).Position, -back)
		if runs and touches and speed > 6 and stepped > 4.6 then
			stepped, foot = 0, -foot
			if player == Players.LocalPlayer then
				GearFxOvertime.Step(0.35)
			end
			if not hidden then
				chips:Emit(Fx.few(3))
				for k = 1, if calm then 0 else 2 do
					nthKick = nthKick % #kicked + 1
					local one = kicked[nthKick]
					one.born, one.at, one.way = t, feet + side * 0.5 * foot + UP * 0.1, (back * (1.1 - 0.45 * k) + UP * (0.25 + 0.4 * k) + side * foot * (0.5 * k - 0.6)).Unit
				end
			end
		end
		for i, one in kicks do
			local kick = kicked[i]
			local u = span(t - kick.born, 0, 0.34)
			if u >= 1 or own or hidden then
				one.beam.Enabled = false
			else
				local far = (2.3 + 0.5 * hour) * out(u * 2)
				lay(one, kick.at + kick.way * far * soft(u) * 0.5, kick.at + kick.way * far + UP * 0.9 * u, back, kick.way + UP * 0.6, 1.1 * (1 - 0.5 * u), burns, soft(span(u, 0.45, 1)), false, "mane")
			end
		end

		-- Low flames that dance on the fresh track, the highest at the heel. Each stays where it was lit
		if runs and touches and speed > 5 and not own and not hidden and not calm then
			walked += math.min(moved.Magnitude, GAP * #lows)
			while walked >= GAP do
				walked -= GAP
				nthLow = nthLow % #lows + 1
				local new = lit_[nthLow]
				new.born, new.at, new.size = t, ground + back * walked + side * 1.1 * (roll(nthLow, t) - 0.5), 0.7 + 0.6 * roll(t, nthLow)
			end
		end
		for i, one in lows do
			local low_ = lit_[i]
			local from_, age = low_.at, t - low_.born
			if calm then -- nothing is lit and goes out: they glide along behind
				from_, age = ground + back * (1.3 * i), if runs and speed > 5 then 0.1 else 9
			end
			local far = ((from_ - ground) * FLAT).Magnitude
			local high = (3.1 + 0.4 * burns) * low_.size * (1 - math.min(1, far / 8.2)) ^ 0.75 * math.min(1, age / 0.05) * (1 - soft(span(age, 0.45, 0.8)))
			if high < 0.12 or own or hidden or loose > 0.3 or far > 8.2 then
				one.beam.Enabled = false
			else
				high *= flicker(one, t, dt, jumps)
				local sway = math.sin(t * (if calm then 3 else 14) + one.phase)
				lay(one, from_, from_ + (UP + back * 0.55 + side * sway * 0.16) * high, UP - back * 0.3, UP * 0.6 + back * 0.9 + side * sway * 0.4, 0.8 + 0.45 * high, burns, if loose > 0 then soft(loose / 0.3) else 0)
				one.beam.Width0 *= 0.5 -- narrow at the ground, or it looks like a fist
			end
		end

		-- The track that cools down
		if runs and touches and speed > 5 and not hidden then
			local one = track[math.max(1, now_)]
			now_ = math.max(1, now_)
			if one.from and one.to and (one.to - one.from).Magnitude >= STEP then
				local goes = one.to
				now_ = now_ % #track + 1
				one = track[now_]
				one.from = goes
			elseif not one.from or t - one.born > 0.5 then
				one.from = ground
			end
			one.to, one.born, one.hour = ground, t, hour
		elseif track[now_] and not touches then
			now_ = now_ % #track + 1
			track[now_].from = nil
		end
		for _, one in track do
			local a, b, age = one.from, one.to, t - one.born
			local on = a ~= nil and b ~= nil and age < COOLS and not hidden and (b - a).Magnitude > 0.3
			one.beam.Enabled = on
			if on and a and b then
				local way = (b - a).Unit
				way = if math.abs(way.Y) > 0.9 then back else way
				local lies = CFrame.lookAlong(Vector3.zero, way) * A(0, math.pi / 2, 0) * A(-math.pi / 2, 0, 0)
				one.a.WorldCFrame, one.b.WorldCFrame = lies + (a + UP * 0.1), lies + (b + UP * 0.1)
				local cold = span(age, 0.1, COOLS * 0.8)
				local mix = math.floor(cold * 12) / 12
				if (one :: any).mix ~= mix or (one :: any).hue ~= one.hour then
					(one :: any).mix, (one :: any).hue = mix, one.hour
					local nth = math.clamp(math.floor(one.hour + 1.5), 1, 3)
					one.beam.Color = ColorSequence.new(HOURS.fire[nth][2]:Lerp(Color3.new(), 0.72 * out(mix, 1.6)))
				end
				one.beam.Transparency = clear(0.08 + 0.92 * soft(span(age, COOLS * 0.4, COOLS)))
			end
		end

		-- The moments
		Fx.beat(cast, t, 0, "go", function()
			heard("OtGo", body.Position, 0.6, 60)
			burst(1, 0)
		end)
		for i, when in { second, third } do
			Fx.beat(cast, t, when, `hour{i}`, function()
				heard("OtSurge", body.Position, 0.5 + 0.1 * i, 60, if i == 1 then 1 else 1.12)
				burst(if i == 1 then 0.72 else 1.12, i)
			end)
		end
		Fx.beat(cast, t, last, "out", function()
			heard("OtSnuff", body.Position, 0.6, 50)
			if not hidden and not own then
				grey:Emit(Fx.few(9))
			end
		end)
		if runs and last - t < 2 and math.floor((last - t) * 4) ~= ticked then
			ticked = math.floor((last - t) * 4)
			heard("OtTick", body.Position, 0.35, 25)
		end
		embers.Enabled, embers.Rate = runs and speed > 6 and not own and not hidden, Fx.few(16)

		-- One light, which the fire needs in a hall and hardly under the sun
		local power = if loose >= 0 then 1 - span(loose, 0, 0.15) else math.min(1.3, grows)
		if jumps then
			power *= 1 + 0.14 * math.sin(t * 13) * math.sin(t * 7.7)
			power += 1.5 * math.max(keys(t, { 0, 0, 0.02, 1, 0.16, 0 }), 0.7 * keys(t - second, { 0, 0, 0.02, 1, 0.16, 0 }), keys(t - third, { 0, 0, 0.02, 1, 0.16, 0 }))
		end
		light.Color, light.Brightness = hot, math.max(0, power) * (if own then 0.935 else 2.8 + 0.5 * hour) * Fx.dim()
		light.Enabled = light.Brightness > 0.02 and not hidden
		light.Range = if own then 20 else 24
		cast.anchor.CFrame = CF(body.Position + back * (if own then 0.5 else 2.2) + UP * (if own then 0.8 else 0.2))

		-- Breath, slower each time, and the smoke of a wick
		local head = player.Character and player.Character:FindFirstChild("Head") :: BasePart?
		if loose >= 0 and t < ends - 0.3 and loose > 0.35 + breaths * 0.72 + breaths * breaths * 0.07 then
			breaths += 1
			breathed = t
			heard("OtPant", body.Position, 0.35, 35)
			if head and not hidden then
				mouth.WorldCFrame = CFrame.lookAlong((head.CFrame * CF(0, -0.35, -0.8)).Position, (at.LookVector + UP * (if own then -0.5 else -0.1)).Unit)
				breath:Emit(Fx.few(4))
			end
		end
		local lit = ends - 1.5 -- the last little flame
		local smokes = soft(span(loose, 0.1, 0.5)) * (1 - soft(span(t, lit - 0.4, lit)))
		for i, one in wisps do
			one.beam.Enabled = smokes > 0.02 and head ~= nil and not own and not hidden
			if one.beam.Enabled and head then
				local start = head.Position + UP * (head.Size.Y * 0.45) + side * 0.25 * (i - 1.5)
				local drift = back * math.min(3, speed * 0.28) + side * 0.5 * math.sin(t * 1.3 + i * 2)
				one.a.WorldCFrame = CFrame.lookAlong(start, (UP + drift * 0.1 + V(0.01, 0, 0)).Unit) * A(0, math.pi / 2, 0)
				one.b.WorldCFrame = CFrame.lookAlong(start + UP * (3.1 + 0.9 * i) * smokes + drift, (UP + drift * 0.3 + V(0.01, 0, 0)).Unit) * A(0, math.pi / 2, 0)
				one.beam.CurveSize0, one.beam.CurveSize1 = 1.2, 1.2
				one.beam.Width0, one.beam.Width1 = 0.3 * smokes, 1.7 * smokes
			end
		end
		local small = if t < lit then 0 else over(span(t, lit, lit + 0.16), 2.2) * keys(t - lit, { 0.4, 1, 0.5, 0.55, 0.62, 1.15, 0.74, 0.5, 0.82, 0.9, 0.9, 0 })
		for i, one in tiny do
			if small < 0.03 or hidden or not head or (own and not camera) then
				one.beam.Enabled = false
			else
				local sway = math.sin(t * 8 + i * 2) * 0.16
				local scale = (if own then 0.24 else 1.35) * small * (1 - 0.18 * i) * flicker(one, t, dt, jumps)
				local start = if own and camera then camera.CFrame * V(0.02 * (i - 2), -0.62, -1.75) else head.Position + UP * head.Size.Y * 0.45 + side * 0.12 * (i - 2)
				lay(one, start, start + (UP + side * (sway + 0.16 * (i - 2))) * scale, UP + side * 0.5 * (i - 2), UP - side * sway * 3, scale * 0.62, 0, 0)
			end
		end
		Fx.beat(cast, t, lit + 0.9, "pff", function()
			heard("OtSnuff", body.Position, 0.15, 20, 1.6)
			if head and not hidden then
				if own and camera then
					mouth.WorldCFrame = CFrame.lookAlong(camera.CFrame * V(0, -1.3, -4.5), (UP + V(0.01, 0, 0)).Unit)
				else
					mouth.WorldCFrame = CFrame.lookAlong(head.Position + UP * 0.9, (UP + V(0.01, 0, 0)).Unit)
				end
				breath:Emit(if own then 1 else Fx.few(3))
			end
		end)

		-- What it does to the view
		if player == Players.LocalPlayer and not calm then
			local wide = keys(t, { -0.22, 0, -0.07, -5, 0, -5, 0.07, 6, 0.5, 2 }) * (1 - soft(span(loose, 0, 0.4)))
			if runs and t > 0.5 then
				wide += 1.1 * hour
				for _, when in { second, third } do
					wide += keys(t - when, { -0.14, 0, -0.02, -3.5, 0.06, 3, 0.45, 0 })
				end
			end
			wide -= 1.8 * keys(t - breathed, { 0, 0, 0.22, 1, 0.7, 0 })
			if own then
				Fx.push(wide, 0)
			end
			if grade then
				local dark = keys(t, { -0.22, 0, -0.08, 1, 0, 1, 0.05, 0 })
				local tired = soft(span(loose, 0, 0.3)) * (1 - soft(span(t, lit - 0.5, lit + 0.5)))
				local flash = if jumps then math.max(keys(t, { 0, 0, 0.02, 1, 0.1, 0 }), 0.6 * keys(t - third, { 0, 0, 0.02, 1, 0.1, 0 })) else 0
				grade.Enabled = own
				grade.Brightness, grade.Contrast = 0.10 * flash - 0.10 * dark, 0.10 * dark + (if runs then 0.05 else 0)
				grade.Saturation = (if runs then 0.10 + 0.05 * hour else 0) * (1 - dark) - 0.28 * tired - 0.3 * dark
				grade.TintColor = if runs then WHITE:Lerp(hot, 0.07) else WHITE
			end
		end
	end)

	-- The body: thrown forward, and then hanging. Full arms stay where they are
	local poses = RunService.Stepped:Connect(function()
		local character = player.Character
		if not character or not character.Parent or not built or Fx.own(player) or calm then
			return
		end
		local t = workspace:GetServerTimeNow() - from
		local full = player:GetAttribute("Carrying") or player:GetAttribute("Bucket") or player:GetAttribute("TaskBag")
		local share = soft(span(t, 0, 0.1)) * (1 - soft(span(t, last - 0.05, last + 0.2))) * math.min(1, quick / 14)
		if share > 0.01 then
			Poses.apply(character, RUNS, share)
			if not full then
				Poses.apply(character, ARMS, share * 0.9)
			end
		end
		local tired = soft(span(t, last, last + 0.3)) * (1 - soft(span(t, ends - 0.7, ends - 0.1)))
		if tired > 0.01 then
			tired *= 0.86 + 0.14 * math.cos((t - breathed) * 4.4)
			Poses.apply(character, PANTS, tired)
			if not full then
				Poses.apply(character, HANGS, tired * 0.8)
			end
		end
	end)
	table.insert(cast.undo, function()
		poses:Disconnect()
		if grade then
			grade:Destroy()
		end
	end)
end

-- Called a few times each second for everybody. Starts what the attributes ask for, and ends what they do not ask for any more.
local known: { [Player]: number } = {}
function GearFxOvertime.Watch(player: Player, clock: number)
	local from, till = player:GetAttribute("OverFrom") :: number?, player:GetAttribute("OverUntil") :: number?
	if not from or not till then
		known[player] = nil
		return
	end
	local pant = (player:GetAttribute("PantUntil") or till) :: number
	if known[player] ~= from and clock < pant and root(player) then
		known[player] = from
		run(player, from, till, pant)
	end
end

function GearFxOvertime.Off(event: any)
	local player = Players:GetPlayerByUserId(event.who or event.by)
	if player then
		Fx.stop(title(player))
		Fx.stop(`Clock {player.UserId}`)
	end
end

function GearFxOvertime.Gone(player: Player)
	known[player] = nil
	Fx.stop(title(player))
	Fx.stop(`Clock {player.UserId}`)
end

return GearFxOvertime
