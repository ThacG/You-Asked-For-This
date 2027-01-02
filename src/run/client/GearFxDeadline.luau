--!strict
-- The final deadline, see vfx/GearDeadline/BRIEF.md. All of it is one use: paper is pulled into a ball (Cast), the ball shrinks and the light
-- goes out (Loose), the beam stands (Beam), and the walls it went through come down. Only looks, the server has already broken everything.
local Lighting: Lighting? = nil
pcall(function() -- not on the pretend client of the tests
	Lighting = game:GetService("Lighting")
end)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Client = script.Parent
local Film = require(Client:WaitForChild("GearFilm"))
local Fx = require(Client:WaitForChild("GearFx"))
local Hands = require(Client:WaitForChild("Controllers"):WaitForChild("HandsController"))
local Poses = require(Client:WaitForChild("Poses"))
local Shock = require(Client:WaitForChild("GearFxShock"))
local Swap = require(Client:WaitForChild("GearFxSwap"))

local GearFxDeadline = {}

local V, CF, A, N = Vector3.new, CFrame.new, CFrame.Angles, NumberRange.new
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local IVORY, VIOLET, INK, PAPER, EMBER, WHITE = Color3.fromHex("FFF4DA"), Color3.fromHex("9A5CFF"), Color3.fromHex("15131C"), Color3.fromHex("F4E9CF"), Color3.fromHex("FF8A2A"), Color3.new(1, 1, 1)
local COLD = Color3.fromHex("1A1311") -- what an ember becomes
local HITS, LASTS, ENDS = 0.45, 1.2, 5.4 -- the same as on the server, and how long the traces are to be seen
local FAST = 620 -- studs a second, the point of the beam
local LONG, MOUTH = 10, 6 -- of the models
local WALLS = 4
local FALLS = 1.9 -- seconds after the hit, when what is left of a wall comes down
local span, soft, out, over, keys, roll = Fx.span, Fx.soft, Fx.out, Fx.over, Fx.keys, Fx.roll

GearFxDeadline.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow

-- Low and wide, the ball between both hands. Then the same with straight arms, pushed back by what comes out
local HOLDS = {
	Root = CF(0, -0.42, 0) * A(-0.10, 0, 0), Waist = A(-0.14, 0, 0), Neck = A(0.14, 0, 0), LeftHip = A(0.72, 0, -0.16), RightHip = A(-0.22, 0, 0.2), LeftKnee = A(-0.78, 0, 0), RightKnee = A(-0.5, 0, 0), LeftAnkle = A(0.18, 0, 0.12), RightAnkle = A(0.5, 0, -0.14),
	LeftShoulder = A(1.0, 0, 0.10), RightShoulder = A(1.0, 0, -0.10), LeftElbow = A(0.55, 0, 0), RightElbow = A(0.55, 0, 0),
} :: Poses.Pose
local FIRES = {
	Root = CF(0, -0.62, 0.1) * A(0.06, 0, 0), Waist = A(-0.18, 0, 0), Neck = A(0.10, 0, 0), LeftHip = A(1.05, 0, -0.18), RightHip = A(-0.62, 0, 0.16), LeftKnee = A(-1.15, 0, 0), RightKnee = A(-0.28, 0, 0), LeftAnkle = A(0.14, 0, 0.14), RightAnkle = A(0.6, 0, -0.12),
	LeftShoulder = A(1.55, 0, 0.12), RightShoulder = A(1.55, 0, -0.12), LeftElbow = A(0.08, 0, 0), RightElbow = A(0.08, 0, 0),
} :: Poses.Pose

type Old = { part: BasePart, at: Vector3, size: Vector3, turn: CFrame, color: Color3, material: Enum.Material, art: { Texture }, seen: boolean } -- a wall as it was before
type Frame = { at: Vector3, face: Vector3, side: Vector3, far: number, pieces: { { model: Fx.Model, glow: Fx.Model, at: CFrame, size: Vector3, way: number } }, rest: { { part: BasePart, at: CFrame } }, tint: Color3 }
type Show = { loose: any, beam: any, off: number?, fizz: boolean, old: { Old }, name: string }
local shows: { [number]: Show } = {}

local function name(by: number): string
	return `Deadline {by}`
end

-- Lies flat on the floor and looks along `way`, for the two ends of a ribbon.
local function flatly(at: Vector3, way: Vector3): CFrame
	local go = way * V(1, 0.8, 1)
	return CF(at) * CFrame.lookAlong(Vector3.zero, if go.Magnitude > 0.05 then go.Unit else Vector3.zAxis) * A(0, math.pi / 2, 0) * A(-math.pi / 2, 0, 0)
end

-- The walls that stand in the way now, before anything breaks them.
local function standing(from: Vector3, way: Vector3, long: number): { Old }
	local list, here, left = {}, from, math.min(long, 150)
	for _ = 1, 14 do
		local hit = Fx.ray(here, way * left)
		if not hit or #list >= WALLS then
			break
		end
		local part = hit.Instance :: BasePart
		local go = (hit.Position - here).Magnitude + 0.5
		if part and part.ClassName ~= "Terrain" and math.abs(hit.Normal.Y) < 0.3 and part.Size.Y > 7 and math.max(part.Size.X, part.Size.Z) > 3.5 and math.min(part.Size.X, part.Size.Z) < 5 then
			local art = {}
			for _, item in part:GetChildren() do
				if item:IsA("Texture") then
					table.insert(art, item:Clone())
				end
			end
			local past = Fx.ray(hit.Position + way * 8, way * -8) -- from behind, which says how thick it is
			local deep = if past and past.Instance == part then (past.Position - hit.Position).Magnitude else math.min(part.Size.X, part.Size.Z)
			table.insert(list, { part = part, at = hit.Position + way * deep / 2, size = part.Size, turn = part.CFrame, color = part.Color, material = part.Material, art = art, seen = false })
			go += deep
		end
		here += way * go
		left -= go
		if left < 1 then
			break
		end
	end
	return list
end

-- What is left of a wall for a moment: a square with a round hole, and above and below it the wall as it was.
local function frame(cast: Fx.Cast, old: Old, way: Vector3, wide: number): Frame?
	local alongX = old.size.X > old.size.Z
	local face = if alongX then old.turn.LookVector else old.turn.RightVector
	face = if face:Dot(way) > 0 then -face else face
	local side = face:Cross(UP).Unit
	local at = old.at
	if Fx.ray(at - way * 2, way * 4) then
		return nil -- it held
	end
	local thick = math.min(old.size.X, old.size.Z) * 1.04
	local high = wide * 0.62
	local function room(to: Vector3): number
		local hit = Fx.ray(at + UP * math.min(1, high * 0.5), to * 14)
		return if hit then math.max(wide * 0.5, hit.Distance + 0.15) else wide * 0.62
	end
	local right, left = room(side), room(-side)
	local top, foot = old.turn.Position.Y + old.size.Y / 2, old.turn.Position.Y - old.size.Y / 2
	high = math.min(high, math.max(2, top - at.Y))
	local low = math.min(wide * 0.62, math.max(0.5, at.Y - foot))
	local one: Frame = { at = at, face = face, side = side, far = 0, pieces = {}, rest = {}, tint = old.color }
	local stands = CFrame.lookAlong(at, face) -- its right is -side
	for i, row in { { CFrame.identity, right, high, -1 }, { A(0, math.pi, 0), left, high, 1 }, { A(math.pi, 0, 0), right, low, -1 }, { A(0, 0, math.pi), left, low, 1 } } :: { any } do
		if i > 2 and at.Y - foot < wide * 0.3 then
			continue -- below the floor
		end
		local turn = row[1] :: CFrame
		local model = Shock.bring(cast, "GearDeadlineCorner", V(1, 1, 0.34), old.color, old.color)
		local glow = Shock.bring(cast, "GearDeadlineEmber", V(1, 1, 0.3), EMBER)
		Shock.plain(glow, EMBER, Enum.Material.Neon)
		table.insert(one.pieces, { model = model, glow = glow, at = stands * turn, size = V(row[2], if i > 2 then wide * 0.62 else row[3], thick / 0.32), way = row[4] })
	end
	for _, row in { { at.Y + high, top }, { foot, at.Y - wide * 0.62 } } do
		local tall = row[2] - row[1]
		if tall > 0.4 then
			local part = Fx.part(cast, "Wall", if alongX then V(left + right, tall, old.size.Z) else V(old.size.X, tall, left + right), old.color, old.material)
			part.CastShadow = true
			for _, item in old.art do
				item:Clone().Parent = part
			end
			table.insert(one.rest, { part = part, at = old.turn.Rotation + V(at.X, row[1] + tall / 2, at.Z) + side * (right - left) / 2 })
		end
	end
	return one
end

function GearFxDeadline.Cast(event: any)
	if Fx.far(event.at) then
		return
	end
	local calm, heard = Fx.calm(), GearFxDeadline.Sound
	local lite = calm or Fx.few(10) < 7
	local by, me = Players:GetPlayerByUserId(event.by), Players.LocalPlayer
	local mine = by ~= nil and by == me
	local who = Swap.Find(event.by, nil)
	local key = name(event.by)
	local from = event.from or event.when - 3.25
	local steps, widths = event.steps or { 0.6, 1.5, 2.5 }, event.widths or { 4, 7, 10 }
	local show: Show = { loose = nil, beam = nil, off = nil, fizz = false, old = {}, name = key }
	local cast: Fx.Cast
	local lastAt, lastWay = event.at, Vector3.zAxis

	-- The ball
	local shell: Fx.Model, coat: Fx.Model
	local heart: BasePart, mouthful: BasePart, well: BasePart
	local strips: { { beam: Beam, a: Attachment, b: Attachment } } = {}
	local scraps: ParticleEmitter, crumbs: ParticleEmitter?
	local ring: (number, number, number, number) -> ()
	local lane: { beam: Beam, a: Attachment, b: Attachment }
	local lamps: { PointLight } = {}
	local grade: ColorCorrectionEffect?
	local built = false
	local function build()
		built = true
		shell, coat = Shock.bring(cast, "GearDeadlineBall", V(2, 2, 2), PAPER), Shock.bring(cast, "GearDeadlineBall", V(2, 2, 2), PAPER)
		heart, mouthful = Fx.part(cast, "Heart", Vector3.one, VIOLET, Enum.Material.Neon), Fx.part(cast, "Heart", Vector3.one, IVORY, Enum.Material.Neon)
		;(heart :: any).Shape, (mouthful :: any).Shape = Enum.PartType.Ball, Enum.PartType.Ball
		well = Fx.part(cast, "Well", V(13, 9, 13), WHITE)
		well.Transparency = 1
		for i = 1, if lite then 5 else 11 do
			local a, b = Fx.spot(cast, CF(event.at)), Fx.spot(cast, CF(event.at))
			strips[i] = { a = a, b = b, beam = Fx.beam(cast, "LateStrip", a, b, { LightInfluence = 1, Color = ColorSequence.new(Color3.fromHex("D9C8A4")), Segments = 16, Width0 = 0, Width1 = 0, FaceCamera = false, TextureMode = Enum.TextureMode.Wrap, TextureLength = 2.6, TextureSpeed = -2.4 }) }
		end
		scraps = Fx.emitter(well, "GearScrap", { Color = PAPER, Shape = Enum.ParticleEmitterShape.Sphere, ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, Speed = N(9, 15), Lifetime = N(0.34, 0.5), Size = NumberSequence.new(0.8, 0.12), LightInfluence = 0.8 })
		if not calm then
			crumbs = Fx.emitter(well, "HugeClods", { Color = Fx.ground(event.at).color, Shape = Enum.ParticleEmitterShape.Cylinder, EmissionDirection = Enum.NormalId.Top, Speed = N(2, 6), Acceleration = UP * 5, Lifetime = N(0.6, 1.1), Size = Fx.swell(0.1, 0.34, 0.05, 0.4), RotSpeed = N(-90, 90) })
		end
		ring = Shock.dust(cast, event.at - UP * 2.9, Shock.floor(event.at - UP * 2, 4):Lerp(PAPER, 0.35), lite)
		local a, b = Fx.spot(cast, CF(event.at)), Fx.spot(cast, CF(event.at))
		lane = { a = a, b = b, beam = Fx.beam(cast, "LateLane", a, b, { LightInfluence = 0, Segments = 1, Width0 = 0, Width1 = 0, FaceCamera = false, TextureMode = Enum.TextureMode.Wrap, TextureLength = 9, TextureSpeed = -1, ZOffset = 0.06 }) }
		for i = 1, 3 do
			lamps[i] = Fx.light(cast, VIOLET, 30)
			lamps[i].Parent = Fx.spot(cast, CF(event.at))
		end
		if mine and not calm then
			local new = Instance.new("ColorCorrectionEffect")
			new.Name, new.Parent, grade = "GearDeadline", Lighting, new
		end
	end

	-- The beam, made while the ball shrinks
	type Piece = { ink: Fx.Model, vein: Fx.Model, core: Fx.Model }
	local mouth: Piece, tail: Piece
	local middle: { Piece } = {}
	local glow: { beam: Beam, a: Attachment, b: Attachment }
	local sheets: { { model: Fx.Model, at: number, turn: number, far: number, size: number, spin: number } } = {}
	local swarm: BasePart, flock: ParticleEmitter, sparks: ParticleEmitter
	local plates: { Shock.Plate } = {}
	local ways: { { mid: Vector3, char: Beam, hot: Beam, far: number } } = {}
	local frames: { Frame } = {}
	local stamp: BasePart, sign: Decal
	local aimed = false
	local function piece(kind: string): Piece
		local one = { ink = Shock.bring(cast, "GearDeadlineInk" .. kind, V(2, 2, if kind == "" then LONG else MOUTH), INK), vein = Shock.bring(cast, "GearDeadlineVein" .. kind, V(1.9, 1.9, if kind == "" then LONG else MOUTH), VIOLET), core = Shock.bring(cast, "GearDeadlineCore" .. kind, V(0.9, 0.9, if kind == "" then LONG else MOUTH), IVORY) }
		Shock.plain(one.vein, Color3.fromHex("7434E0"), Enum.Material.Neon)
		Shock.plain(one.core, Color3.fromHex("FFE6AE"), Enum.Material.Neon)
		return one
	end
	local function long(): number
		return if show.beam then show.beam.long or 40 else math.min((show.loose and show.loose.range) or 40, 120)
	end
	local function aim()
		aimed = true
		local loose = show.loose
		local at, way, wide = loose.at :: Vector3, loose.way or Vector3.zAxis, loose.width or 4
		local R = wide * 0.46
		mouth, tail = piece("Mouth"), piece("Mouth")
		for i = 1, math.clamp(math.ceil((loose.range or 40) / math.max(10, R * 5.2)), 2, if lite then 6 else 11) do
			middle[i] = piece("")
		end
		local a, b = Fx.spot(cast, CF(at)), Fx.spot(cast, CF(at))
		glow = { a = a, b = b, beam = Fx.beam(cast, "LateGlow", a, b, { LightInfluence = 0, LightEmission = 0.55, Segments = 1, Width0 = 0, Width1 = 0, TextureMode = Enum.TextureMode.Wrap, TextureLength = 30, TextureSpeed = -5, Transparency = NumberSequence.new(0.3), ZOffset = -1 }) }
		for i = 1, if lite then 5 else 15 do
			sheets[i] = { model = Shock.bring(cast, if i % 5 == 0 then "GearDeadlineSheetB" elseif i % 3 == 0 then "GearDeadlineScrap" else "GearDeadlineSheetA", V(1.5, 2, 0.2), PAPER), at = roll(cast.seed, i) * 60, turn = i * 2.4, far = 1.1 + 0.75 * roll(cast.seed, i + 20), size = (0.75 + 0.6 * roll(cast.seed, i + 40)) * (0.7 + R * 0.12), spin = 3 + 6 * roll(cast.seed, i + 60) }
		end
		swarm = Fx.part(cast, "Swarm", V(R * 2.6, R * 2.2, 10), WHITE)
		swarm.Transparency = 1
		flock = Fx.emitter(swarm, "GearScrap", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, PAPER), ColorSequenceKeypoint.new(0.55, PAPER), ColorSequenceKeypoint.new(0.75, EMBER), ColorSequenceKeypoint.new(1, COLD) }), EmissionDirection = Enum.NormalId.Front, Speed = N(40, 90), SpreadAngle = Vector2.new(16, 16), Lifetime = N(0.35, 0.8), Size = Fx.swell(0.5, 1.15, 0.3, 0.3), LightInfluence = 0.5 })
		sparks = Fx.emitter(swarm, "HugeEmber", { EmissionDirection = Enum.NormalId.Front, Speed = N(30, 70), SpreadAngle = Vector2.new(35, 35), Acceleration = UP * -30, Drag = 1, Lifetime = N(0.5, 1.1), Size = Fx.swell(0.2, 0.5, 0.05, 0.4), LightInfluence = 0, LightEmission = 0.6 })

		-- The furrow, as far as the beam goes along the floor
		local tint = Shock.floor(at - UP * 2, 4)
		local flat = (way * FLAT).Unit
		local side = flat:Cross(UP)
		local before: Vector3? = nil
		local most = math.min(loose.range or 40, if lite then 48 else 96)
		for i = 0, math.ceil(most / 12) do
			local far = 3.4 + 12 * i
			local over_ = at + way * far
			local hit = Fx.ray(over_, UP * -(R + 3))
			local foot = if hit and hit.Normal.Y > 0.6 then hit.Position + UP * 0.13 else nil
			if foot and before and math.abs(foot.Y - before.Y) < 3 then
				local p, q = Fx.spot(cast, flatly(before, foot - before)), Fx.spot(cast, flatly(foot, foot - before))
				local props = { Segments = 6, Width0 = 0, Width1 = 0, FaceCamera = false, TextureMode = Enum.TextureMode.Wrap, TextureLength = 14, LightInfluence = 1, ZOffset = 0.02 }
				local char = Fx.beam(cast, "LateChar", p, q, props)
				props.LightInfluence, props.LightEmission, props.ZOffset = 0, 0.5, 0.05
				table.insert(ways, { mid = (before + foot) / 2, char = char, hot = Fx.beam(cast, "LateHot", p, q, props), far = far - 12 })
				for k = 0, if lite then 0 else 1 do
					for _, s in { -1, 1 } do
						if #plates < (if lite then 6 else 18) then
							local n = #plates + 1
							local off = far - 10 + 5.5 * k + 2.5 * roll(cast.seed, n)
							plates[n] = Shock.plate(cast, V(0, foot.Y, 0) + (at + flat * off) * FLAT + side * s * (R * 0.95 + 0.5), (side * s + flat * 0.35).Unit, 0.42 + 0.34 * roll(cast.seed, n + 7) + R * 0.03, off / FAST + 0.02, n, tint)
						end
					end
				end
			end
			before = foot
		end
		for i = 1, if calm then 0 else 4 do -- and what breaks under the own feet
			local turn = math.pi + (i - 2.5) * 0.6
			local go = CFrame.Angles(0, turn, 0):VectorToWorldSpace(flat)
			table.insert(plates, Shock.plate(cast, at - UP * 3 + go * 3.1, go, 0.5 + 0.2 * roll(cast.seed, i), 0.02, i + 40, tint))
		end
		stamp = Fx.part(cast, "Late", V(5.4, 0.05, 2.7), WHITE)
		stamp.Transparency = 1
		sign = Fx.picture(stamp, "LateStamp", Enum.NormalId.Top)
		local foot = Fx.ray(at + flat * 6.5, UP * -9)
		stamp.CFrame = CFrame.lookAlong((if foot then foot.Position else at + flat * 6.5 - UP * 3) + UP * 0.12, -flat) * A(0, 0.12, 0)
	end

	-- The film: out of the own eyes and back to one side, and then from ahead while it comes past
	local filmed, tried = false, false
	local seats: { CFrame }? = nil
	local function seek(at: Vector3, way: Vector3): { CFrame }
		local flat = (way * FLAT).Unit
		local side = flat:Cross(UP)
		local R = (show.loose.width or 4) * 0.46
		local map = workspace:FindFirstChild("ContractMap")
		local function free(seat: Vector3, to: Vector3): boolean
			if Fx.ray(to, (seat - to) * 1.05) then
				return false
			end
			for _, body in if map then map:GetChildren() else {} do
				if body:IsA("Model") and body:GetAttribute("Creature") and ((body:GetPivot().Position - seat) * FLAT).Magnitude < 5 then
					return false
				end
			end
			return true
		end
		local first: CFrame?, second: CFrame?
		for _, share in { 1, 0.78, 0.58 } do
			for _, s in { -1, 1 } do
				local seat = at + (-flat * 7.5 + side * s * (4.8 + R * 0.6) + UP * 2.6) * share
				if not first and free(seat, at + UP * 1.5) then
					first = CFrame.lookAt(seat, at + flat * 15 + UP * 1.4)
				end
				local ahead = at + flat * (20 * share + 2) + side * s * (R + 6.5) + UP * 1.2
				if not second and free(ahead, at + flat * 3 + UP * 1.5) then
					second = CFrame.lookAt(ahead, at + flat * 3 + UP * 1.2)
				end
			end
		end
		first = first or CFrame.lookAt(at - flat * 3.4 + side * 1.8 + UP * 2.2, at + flat * 15 + UP * 1.4)
		return { first :: CFrame, second or first :: CFrame }
	end
	local function shoot(b: number, root: BasePart)
		if not tried then
			tried = true
			filmed = b < 0 and Film.begin(key)
		end
		if not filmed or not Film.on(key) then
			return
		end
		if b >= LASTS + 0.05 then
			Film.home()
			return
		end
		Film.body(true)
		local way = show.loose.way :: Vector3
		seats = seats or seek(root.Position, way)
		local kick = if b < 0 then 0 else keys(b, { 0, 1, 0.3, 0.5, LASTS, 0.25 })
		local n = math.floor(b * 34)
		local shake = V(roll(1, n) - 0.5, roll(2, n) - 0.5, roll(3, n) - 0.5) * 0.55 * kick
		if b < 0.66 or (seats :: any)[1] == (seats :: any)[2] then
			local flies = soft(span(b, -HITS, -HITS + 0.36))
			local eyes = CFrame.lookAlong(root.Position + UP * 1.5, way)
			local cf = eyes:Lerp((seats :: { CFrame })[1], flies) + (-way * FLAT) * (1.7 * out(span(b, 0, 0.14)) + 1.1 * span(b, 0.1, LASTS)) + shake
			Film.to(cf.Position, cf.Position + cf.LookVector, 62 + 14 * kick)
		else
			local cf = (seats :: { CFrame })[2] + way * FLAT * 3.5 * span(b, 0.66, LASTS) + shake * 0.7
			Film.to(cf.Position, cf.Position + cf.LookVector, 64)
		end
	end

	cast = Fx.start(key, event.when, 9, function(t)
		local clock = event.when + t
		local c = clock - from -- seconds of charging
		if not built then
			build()
		end
		local loose = show.loose
		local b = if loose then clock - loose.when else -9 -- seconds since the beam
		local goes = if loose then loose.from or loose.when - HITS else math.huge
		local part = who and Swap.Root(who)
		if show.off and clock > show.off + 1.1 and not (show.beam or loose) or b > ENDS then
			Fx.stop(key)
			return
		end
		if loose and not aimed then
			aim()
		end
		if loose and mine and not calm and part and b < LASTS + 0.35 and not show.off then
			shoot(b, part)
		else
			Film.cut(key)
		end
		local own = mine and Fx.own(by) and not Film.on(key)
		local camera = workspace.CurrentCamera
		local eye = if camera then camera.CFrame.Position else event.at
		local look = if part then part.CFrame.LookVector else lastWay
		if own and camera then
			look = camera.CFrame.LookVector
		end
		local flat = look * FLAT
		flat = if flat.Magnitude > 0.1 then flat.Unit else lastWay
		lastWay = flat
		local here = if part then part.Position else lastAt
		lastAt = here

		-- How large the ball is, and how hard it shakes
		local held = math.min(c, goes - from) -- it grows until it is let go
		local stage = 0
		for i, at in steps do
			if held >= at then
				stage = i
			end
			Fx.beat(cast, c, at, `step {i}`, function()
				if c <= goes - from + 0.02 and not show.off then
					heard("FdlStep", here, 0.55 + 0.15 * i, 70 + 20 * i)
					if own then
						Hands.Jab(0.6 + 0.3 * i)
					end
				end
			end)
		end
		Fx.beat(cast, c, 0, "begin", function()
			heard("FdlCrumple", here, 0.8, 70)
		end)
		local since = held - (if stage > 0 then steps[stage] else 0)
		local size = ({ 0.5, 0.95, 1.3, 1.65 } :: { number })[stage + 1]
		local before = ({ 0.06, 0.5, 0.95, 1.3 } :: { number })[stage + 1]
		local grown = before + (size - before) * (if stage == 0 then out(span(held, 0, steps[1])) else keys(since, { 0, 0, 0.07, -0.5, 0.2, 1.3, 0.3, 0.92, 0.38, 1 }))
		local shrinks = if b > -HITS and loose then soft(span(b, -HITS, -0.08)) else 0
		grown *= 1 - 0.7 * shrinks
		local gone = if show.off then soft(span(clock, show.off, show.off + 0.35)) else 0
		if b >= 0 then
			grown = math.max(grown, 0.5) * (1.6 - 0.5 * span(b, 0, 0.2)) * (1 - soft(span(b, LASTS - 0.15, LASTS + 0.1)))
		end
		local tremble = if calm then 0 else (0.012 + 0.016 * stage) * (1 - shrinks) + (if b > 0 and b < LASTS then 0.06 else 0)
		local n = math.floor(clock * 40)
		local jolts = V(roll(4, n) - 0.5, roll(5, n) - 0.5, 0) * tremble * 2
		local firing = b > -0.1
		local way = if loose then loose.way or flat else flat
		local middleOf: CFrame
		if own and camera then
			middleOf = camera.CFrame * CF(jolts + V(0.1, -1.28 + 0.16 * shrinks, -3.5))
			grown *= 0.42
		else
			if mine and Film.on(key) then -- it was small before the own eyes
				grown *= 0.42 + 0.58 * span(b, -HITS + 0.06, -HITS + 0.34)
			end
			middleOf = CFrame.lookAlong(here + flat * (if firing then 2.5 else 2 + 0.2 * stage) + UP * (if firing then 0.35 else 0.25), way) * CF(jolts)
		end
		local spin = c * (1.6 + stage * 1.3) + (if b > -HITS then (b + HITS) * 14 else 0)
		local hides = if gone >= 1 or grown < 0.03 then 1 else 0
		local open = CFrame.lookAlong(middleOf.Position, if firing or loose then way else middleOf.LookVector)
		Fx.set(shell, open * A(0, 0, spin), Vector3.one * grown * (1 - gone * 0.7), hides)
		if stage >= 2 and hides == 0 then -- a second layer that turns the other way
			Fx.set(coat, open * A(0, 0, -spin * 0.7 + 1), Vector3.one * grown * 1.13, 0)
		else
			Fx.hide(coat)
		end
		local pulse = 1 + 0.04 * math.sin(clock * (14 + 8 * stage))
		local lit = (0.25 + 0.25 * stage) * (1 - shrinks)
		heart.Size, heart.CFrame, heart.Transparency = Vector3.one * grown * 1.74 * pulse, middleOf, if hides == 1 then 1 else 0
		heart.Color = Color3.fromHex("2A1550"):Lerp(VIOLET, if b >= 0 then 1 else lit):Lerp(IVORY, if b >= 0 then 0.6 else 0)
		mouthful.Size, mouthful.CFrame, mouthful.Transparency = Vector3.one * grown * 1.2, open * CF(0, 0, -grown * 0.62), if hides == 1 then 1 else 0
		mouthful.Color = VIOLET:Lerp(IVORY, if b >= 0 then 1 else lit)

		-- Paper is pulled in from everywhere, more of it with every step
		local pulls = not loose and not show.off and c > 0
		for i, one in strips do
			local pace = 0.85 - 0.12 * stage
			local k = (c / pace + i * 0.381) % 1
			local turn = math.floor(c / pace + i * 0.381)
			if not pulls or i > 3 + stage * 3 then
				one.beam.Enabled = false
				continue
			end
			local x, y, z = roll(i, turn) * 2 - 1, roll(i + 20, turn), roll(i + 40, turn) * 2 - 1
			local go: Vector3
			if own and camera then -- never across the own face
				go = camera.CFrame:VectorToWorldSpace(V(x * 1.1, y * 1.1 - 0.75, -0.5 - math.abs(z) * 0.7)).Unit
			else
				go = V(x, y * 0.9 - 0.25, z).Unit
			end
			local far = (7.5 + 3 * roll(i + 60, turn)) * (1 - k ^ 1.6)
			local near = math.max(grown * 0.8, far - 5.5 * k - 1.2)
			local ball = middleOf.Position
			one.beam.Enabled = far > grown
			one.a.WorldCFrame = CFrame.lookAlong(ball + go * math.max(far, grown), go) * A(0, math.pi / 2, 0) * A(clock * 2 + i, 0, 0) * A(0, 0.9, 0)
			one.b.WorldCFrame = CFrame.lookAlong(ball + go * near * 0.55, go) * A(0, math.pi / 2, 0) * A(clock * 2 + i + 1.9, 0, 0) * A(0, -0.7, 0)
			one.beam.CurveSize0, one.beam.CurveSize1 = -3.4 - 2 * roll(i + 80, turn), -2.6
			one.beam.Width0, one.beam.Width1 = (if own then 0.46 else 0.8) * math.min(1, k * 5) * (1 - k * 0.5), 0.16
		end
		well.CFrame = CF(middleOf.Position)
		scraps.Enabled, scraps.Rate = pulls, Fx.few(10 + 22 * stage)
		if crumbs then
			crumbs.Enabled, crumbs.Rate = pulls and stage > 0 and not own, Fx.few(8 * stage)
		end
		local puff = if stage > 0 and pulls then since else 9
		ring(2 + (3.5 + 2 * stage) * out(span(puff, 0, 0.55)), 0.42 + 0.13 * stage, if puff > 0.6 or calm then 1 else 0.15 + 0.85 * span(puff, 0.15, 0.6), stage)

		-- Where it will go
		local wide = if stage > 0 then widths[stage] else 0
		local warns = (if loose then 1 - span(b, -0.1, 0) else 1) * (if show.off then 0 else 1)
		lane.beam.Enabled = wide > 0 and warns > 0
		if lane.beam.Enabled then
			local foot = here - UP * 2.86
			local hit = Fx.ray(here + flat * 3, UP * -8)
			foot = if hit then hit.Position + UP * 0.12 else foot
			local along = (if loose then way * FLAT else flat).Unit
			lane.a.WorldCFrame, lane.b.WorldCFrame = flatly(foot + along * 2.5 - (foot - here) * FLAT, along), flatly(foot + along * 46 - (foot - here) * FLAT, along)
			local w = wide * over(span(since, 0, 0.16), 1.6)
			lane.beam.Width0, lane.beam.Width1 = w, w
			lane.beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1 - 0.75 * warns), NumberSequenceKeypoint.new(0.5, 1 - 0.55 * warns), NumberSequenceKeypoint.new(1, 1) })
		end

		-- Light that leaks out, and goes out before the blow
		local bulb = lamps[1].Parent :: Attachment
		if b < 0 then
			bulb.WorldPosition = middleOf.Position - flat * (if own then -1 else 1.1) + UP * 0.9
			lamps[1].Color, lamps[1].Brightness, lamps[1].Range = VIOLET, (0.25 + 0.4 * stage) * pulse * (1 - shrinks) * (1 - gone) * (if own then 0.5 else 1), 12 + 5 * stage
			lamps[1].Enabled = lamps[1].Brightness > 0.01
		end
		if grade then
			local dark = math.min(1, stage * 0.28 + 0.1 * span(c, 0, 0.5)) * (1 - gone) * (if loose then 1 - span(b, -0.01, 0.02) else 1) + shrinks * 0.5 * (1 - span(b, -0.01, 0.02))
			grade.Brightness, grade.Contrast, grade.Saturation = -0.07 * dark, 0.10 * dark + 0.12 * (if b > 0 then 1 - span(b, 0, 0.3) else 0), -0.25 * shrinks * (1 - span(b, -0.01, 0.02))
		end
		if own and not calm then
			Fx.push(if loose then (if b < 0 then -3 * shrinks else keys(b, { 0, 6, LASTS, 3, LASTS + 0.3, 0 })) else -1.2 * stage * span(c, 0, 0.6), if b > 0 then 0.35 * (1 - span(b, 0, LASTS)) else 0)
		end
		Fx.beat(cast, clock, goes, "suck", function()
			heard("FdlSuck", here, 0.9, 110)
		end)
		if not loose or b < 0 then
			return
		end

		-- The beam ----------------------------------------------------------------------------------------------------------------------
		local at = loose.at :: Vector3
		local R = (loose.width or 4) * 0.46
		local full = long()
		local starts = if own and camera then middleOf.Position + way * 0.4 else at + way * 2.6 + UP * 0.05
		local axis = at + way * 2.6
		local reach = math.min(full - 2.6, if calm then full * span(b, 0, 0.15) else b * FAST)
		local fat = if calm then 1 - soft(span(b, LASTS - 0.25, LASTS)) else keys(b, { 0, 0.15, 0.04, 1.3, 0.1, 0.92, 0.17, 1.04, 0.66, 1, 0.74, 0.7, 0.8, 0.84, 0.94, 0.5, 1.0, 0.62, 1.12, 0.24, LASTS, 0 })
		local on = b < LASTS and reach > 1
		local sway = if calm then CFrame.identity else A(math.sin(b * 31) * 0.006, math.sin(b * 23) * 0.006, 0)
		local lies = CFrame.lookAlong(starts, axis + way * math.max(20, full) - starts) * sway
		local twist = b * 27
		local first = math.min(4 + R, reach)
		local function put(one: Piece, far: number, high: number, turn: number, back: boolean, thick: number, whole: number)
			local place = lies * CF(0, 0, -far) * A(0, if back then math.pi else 0, turn)
			local wobble = thick * (1 + (if calm then 0 else 0.05 * math.sin(b * 50 + far)))
			Fx.set(one.ink, place, V(wobble, wobble, high / whole), 0)
			Fx.set(one.vein, place, V(wobble * 1.04, wobble * 1.04, high / whole), 0)
			Fx.set(one.core, place, V(thick * 0.74, thick * 0.74, high / whole), 0)
		end
		local function blank(one: Piece)
			Fx.hide(one.ink)
			Fx.hide(one.vein)
			Fx.hide(one.core)
		end
		if on then
			local thick = R * fat
			put(mouth, 0, first, twist, false, thick, MOUTH)
			local ends = math.min(5 + R, math.max(0.5, reach - first)) -- it comes to a point
			local body = math.max(0, reach - first - ends)
			local gap = math.max(body / #middle, math.max(10, R * 5.2))
			for i, one in middle do
				local a = gap * (i - 1)
				if a < body - 0.2 then
					put(one, first + a, math.min(gap, body - a), twist + math.rad(216), false, thick, LONG)
				else
					blank(one)
				end
			end
			if reach > first + 0.5 then
				put(tail, first + body + ends, ends, -twist + 0.6, true, thick, MOUTH)
			else
				blank(tail)
			end
		else
			blank(mouth)
			blank(tail)
			for _, one in middle do
				blank(one)
			end
		end
		glow.beam.Enabled = on
		glow.a.WorldPosition, glow.b.WorldPosition = (lies * CF(0, 0, -1.5)).Position, (lies * CF(0, 0, -math.max(2, reach))).Position
		glow.beam.Width0, glow.beam.Width1 = R * 1.6 * fat, R * 5.2 * fat

		Fx.beat(cast, b, 0, "hit", function()
			heard("FdlBeam", at, 1, 260)
			heard("FdlRoar", at + way * 12, 0.9, 200)
			if mine then
				Fx.ink(cast, at + way * 20)
			end
			if not calm then
				Fx.throw(Fx.spot(cast, CF(starts + way * 0.6)), "LateBurst", 2, { Speed = N(0), Lifetime = N(0.16, 0.26), Rotation = N(0, 360), Size = NumberSequence.new((if own then 2 else 5) + R, (if own then 4 else 10) + R * 2), LightEmission = 0.5, LightInfluence = 0, ZOffset = 1 })
				local back = Fx.spot(cast, CFrame.lookAlong(at - UP * 2.6 - way * FLAT * 2, (-way * FLAT + UP * 0.35).Unit))
				local dust = Shock.floor(at - UP * 2, 4):Lerp(Color3.fromHex("6A5A86"), 0.6)
				for _, art in { "HugeDust", "HugeDustB" } do
					Fx.throw(back, art, 3, { Color = dust, EmissionDirection = Enum.NormalId.Front, Speed = N(16, 30), Drag = 3.5, SpreadAngle = Vector2.new(75, 8), Lifetime = N(0.5, 0.9), Size = Fx.swell(0.5, 1.5, 1.1, 0.3) })
				end
			end
		end)
		for i, lamp in lamps do -- three lights along it
			local spot = lamp.Parent :: Attachment
			local far = ({ 2, 17, 40 })[i]
			spot.WorldPosition = at + way * far + UP * (R * 0.6 + 2.2) + way:Cross(UP) * (if i == 2 then R + 2 else 0)
			lamp.Color, lamp.Range = (if i == 1 then Color3.fromHex("D9B8FF") else Color3.fromHex("A56BFF")), 34
			if reach < far then
				lamp.Enabled = false
			else
				Fx.knock(lamp, b, { 0, if own and i == 1 then 1.1 else 2, 0.06, 1.1, 0.16, 0.8, 0.7, 0.75, 0.8, 0.95, 0.95, 0.5, 1.12, 0.2, LASTS, 0 })
			end
		end

		-- Everything that flies with it
		local near = math.clamp(reach, 2, 70)
		swarm.Size, swarm.CFrame = V(R * 2.7, R * 2.3, near), lies * CF(0, 0, -near / 2 - 1)
		flock.Enabled, flock.Rate, sparks.Enabled, sparks.Rate = on and not calm, Fx.few(150), on and not calm, Fx.few(90)
		for i, sheet in sheets do
			local far = (sheet.at + b * (70 + 50 * roll(cast.seed, i + 80))) % math.max(8, math.min(near, 62)) + 2
			local turn = sheet.turn + b * 7
			local place = lies * CF(math.cos(turn) * R * sheet.far, math.sin(turn) * R * sheet.far, -far)
			local comes = math.min(1, far / 7, math.max(0.02, (reach - far) / 4))
			if b > LASTS + 0.25 or reach < far or (place.Position - eye).Magnitude < 5 then
				Fx.hide(sheet.model)
			else
				local dies = 1 - soft(span(b, LASTS - 0.1, LASTS + 0.25))
				Fx.set(sheet.model, place * A(b * sheet.spin + i, i * 1.7, b * sheet.spin * 0.6), Vector3.one * math.max(0.02, sheet.size * comes * dies), 0)
			end
		end

		-- The furrow: orange, then red, then only black
		Shock.stand(plates, b, 3.6, calm)
		local cools = span(b, 0.9, 2.9)
		for i, one in ways do
			local comes = out(span(b - one.far / FAST, 0, 0.1))
			local w = (loose.width or 4) * 1.18 * comes
			one.char.Enabled, one.hot.Enabled = comes > 0, comes > 0 and cools < 1
			one.char.Width0, one.char.Width1, one.hot.Width0, one.hot.Width1 = w, w, w, w
			one.char.Transparency = NumberSequence.new(0.06 + 0.94 * soft(span(b, 4.4, ENDS)))
			if i == 1 then -- it begins as a point
				one.char.Width0, one.hot.Width0 = w * 0.25, w * 0.15
			elseif i == #ways then
				one.char.Width1, one.hot.Width1 = w * 0.2, w * 0.1
			end
			one.hot.Transparency = NumberSequence.new(0.02 + 0.98 * soft(cools))
			one.hot.Color = ColorSequence.new(WHITE:Lerp(Color3.fromHex("C22A10"), cools))
			if not calm and i % 2 == 1 then
				Fx.beat(cast, b, 1.1 + 0.06 * i, `smoke {i}`, function()
					local spot = Fx.spot(cast, CF(one.mid))
					Fx.throw(spot, "HugeDust", 2, { Color = Color3.fromHex("4A3F48"), EmissionDirection = Enum.NormalId.Top, Speed = N(2, 5), SpreadAngle = Vector2.new(30, 30), Lifetime = N(1.2, 2), Size = Fx.swell(1, 2.6, 3.4, 0.3), Transparency = Fx.fade(0.35, 0.4) })
					Fx.throw(spot, "HugeEmber", 5, { EmissionDirection = Enum.NormalId.Top, Speed = N(3, 11), SpreadAngle = Vector2.new(40, 40), Acceleration = UP * -5, Lifetime = N(0.8, 1.6), Size = Fx.swell(0.15, 0.32, 0.05, 0.4), LightInfluence = 0, LightEmission = 0.6 })
				end)
			end
		end

		-- The walls: first a round hole with a glowing edge, then the rest comes down
		for _, old in show.old do
			local far = (old.at - at).Magnitude
			if not old.seen and show.beam and far < full and b > far / FAST + 0.02 and b < far / FAST + 0.6 then -- the server's hole may come a moment later
				do
					local one = frame(cast, old, way, (loose.width or 4) * 1.06)
					if one then
						old.seen = true
						one.far = far
						table.insert(frames, one)
						if not calm then -- a ring of paper, bricks and fire
							local rim = Fx.spot(cast, CFrame.lookAlong(one.at, way))
							Fx.throw(rim, "GearScrap", 16, { Color = PAPER, EmissionDirection = Enum.NormalId.Front, Speed = N(20, 46), SpreadAngle = Vector2.new(75, 75), Drag = 2.5, Acceleration = UP * -14, Lifetime = N(0.7, 1.4), Size = Fx.swell(0.5, 1.1, 0.5, 0.3) })
							Fx.throw(rim, "HugeEmber", 14, { EmissionDirection = Enum.NormalId.Front, Speed = N(18, 44), SpreadAngle = Vector2.new(80, 80), Drag = 2, Acceleration = UP * -20, Lifetime = N(0.5, 1.2), Size = Fx.swell(0.3, 0.6, 0.05, 0.4), LightInfluence = 0, LightEmission = 0.6 })
							Fx.throw(rim, "HugeClods", 8, { Color = old.color, EmissionDirection = Enum.NormalId.Front, Speed = N(18, 40), SpreadAngle = Vector2.new(60, 60), Acceleration = UP * -60, RotSpeed = N(-260, 260), Lifetime = N(0.6, 1.1), Size = Fx.swell(0.5, 1.1, 0.8, 0.3) })
						end
					end
				end
			end
		end
		for i, one in frames do
			local u = b - one.far / FAST - FALLS - 0.12 * i
			local cold = span(b, 1.0, 2.2)
			for k, bit in one.pieces do
				local late = math.max(0, u - 0.07 * k)
				if late > 0.75 then
					Fx.hide(bit.model)
					Fx.hide(bit.glow)
				else
					local falls = CF(0, -26 * late * late, 0)
					local tips = if calm then CFrame.identity else CFrame.fromAxisAngle(one.face, bit.way * late * 0.7) * CFrame.fromAxisAngle(one.side, late * 0.5)
					local place = falls * CF(one.at) * tips * CF(-one.at) * bit.at
					Fx.set(bit.model, place, bit.size, 0)
					Fx.set(bit.glow, place, bit.size * V(1, 1, 1.02), 0)
					for _, lump in bit.glow.pieces do
						lump.part.Color = EMBER:Lerp(Color3.fromHex("8A2A10"), math.min(1, cold * 1.6)):Lerp(COLD, math.max(0, cold * 2 - 1))
						lump.part.Material = if cold > 0.95 then Enum.Material.SmoothPlastic else Enum.Material.Neon
					end
				end
			end
			for k, rest in one.rest do
				local late = math.max(0, u - 0.05 * k)
				rest.part.CFrame = CF(0, -26 * late * late, 0) * rest.at * A(0, 0, late * 0.2)
				rest.part.Transparency = if late > 0.75 then 1 else 0
				for _, item in rest.part:GetChildren() do
					if item:IsA("Texture") and late > 0.75 then
						item.Transparency = 1
					end
				end
			end
			Fx.beat(cast, u, 0.38, `falls {i}`, function()
				heard("FdlAsh", one.at, 0.6, 90)
				if not calm then
					local foot = Fx.ray(one.at, UP * -12)
					for s = -1, 1 do
						Shock.burst(cast, CFrame.lookAlong((if foot then foot.Position else one.at - UP * 3) + one.side * s * 2.5 + UP * 0.5, (UP + one.face * 0.6).Unit), one.tint, 2, 1.5)
					end
				end
			end)
		end

		Fx.beat(cast, b, LASTS, "ends", function()
			heard("FdlAsh", at, 0.8, 90)
			if not calm then
				Fx.throw(Fx.spot(cast, CF(at + way * 9)), "GearScrap", 12, { Color = Color3.fromHex("5A4A48"), EmissionDirection = Enum.NormalId.Top, Speed = N(4, 14), SpreadAngle = Vector2.new(80, 80), Acceleration = UP * -9, Drag = 1.5, Lifetime = N(1, 2), Size = Fx.swell(0.3, 0.6, 0.2, 0.3) })
			end
		end)
		-- And one word
		local s = b - 1.55
		sign.Transparency = if s < 0 then 1 else soft(span(b, 4.5, ENDS))
		local thump = if s < 0 or calm then 1 else keys(s, { 0, 2.2, 0.09, 0.94, 0.16, 1.03, 0.22, 1 })
		stamp.Size = V(5.4 * thump, 0.05, 2.7 * thump)
		Fx.beat(cast, s, 0.08, "late", function()
			heard("FdlLate", stamp.Position, 0.8, 70)
		end)
	end)
	shows[event.by] = show

	local poses = RunService.Stepped:Connect(function()
		local clock = workspace:GetServerTimeNow()
		local character = by and by.Character
		if not character or not character.Parent or (mine and not Film.on(key) and Fx.own(by)) then
			return
		end
		local loose = show.loose
		local b = if loose then clock - loose.when else -9
		local share = soft(span(clock, from, from + 0.3)) * (1 - soft(span(b, LASTS + 0.05, LASTS + 0.4))) * (if show.off then 1 - span(clock, show.off, show.off + 0.3) else 1)
		if share <= 0 then
			return
		end
		local fires = if loose then soft(span(b, -0.12, 0.02)) else 0
		if fires < 1 then
			Poses.apply(character, HOLDS, share)
		end
		if fires > 0 then
			Poses.apply(character, FIRES, share * fires)
		end
	end)
	if mine then
		Hands.Sign = function()
			local clock = workspace:GetServerTimeNow()
			local loose = show.loose
			local b = if loose then clock - loose.when else -9
			if show.off or b > LASTS + 0.35 then
				return nil
			end
			local up = soft(span(clock, from, from + 0.22)) * (1 - soft(span(b, LASTS, LASTS + 0.3)))
			local stage = 0
			for i, at in steps do
				stage = if math.min(clock, if loose then loose.from or clock else clock) - from >= at then i else stage
			end
			local tight = if loose then soft(span(b, -HITS, -0.08)) else 0
			local wide = (0.42 + 0.14 * stage) * (1 - 0.5 * tight)
			local n = math.floor(clock * 40)
			local shake = if calm then 0 else 0.02 + 0.016 * stage + (if b > 0 then 0.05 else 0)
			local x, y = (roll(7, n) - 0.5) * shake, (roll(8, n) - 0.5) * shake
			local deep = -2.75 - 0.35 * (if b > 0 then 1 else 0)
			return { V(0.1 + wide + x, -2.7 + 1.35 * up + y, deep), V(0.15, 0.55, -0.82), V(-0.6, 0.75, 0.1) }, { V(0.1 - wide - x, -2.7 + 1.35 * up - y, deep), V(-0.15, 0.55, -0.82), V(0.6, 0.75, 0.1) }
		end
	end
	table.insert(cast.undo, function()
		poses:Disconnect()
		if mine then
			Hands.Sign = nil
		end
		if grade then
			grade:Destroy()
		end
		if shows[event.by] == show then
			shows[event.by] = nil
		end
		Film.cut(key)
	end)
end

function GearFxDeadline.Loose(event: any)
	local show = shows[event.by]
	if show then
		show.loose = event
		show.old = standing(event.at, event.way or Vector3.zAxis, event.range or 40)
	end
end

function GearFxDeadline.Beam(event: any)
	local show = shows[event.by]
	if show then
		show.beam = event
	end
end

-- Dropped, or it went out by itself: the paper falls.
function GearFxDeadline.Off(event: any)
	local show = shows[event.by]
	if not show or show.off then
		return
	end
	show.off, show.fizz = workspace:GetServerTimeNow(), event.fizz == true
	local cast = Fx.get(show.name)
	if cast and not show.loose then
		GearFxDeadline.Sound("FdlAsh", event.at, 0.7, 60)
		Fx.throw(Fx.spot(cast, CF(event.at + UP * 0.5)), "GearScrap", 18, { Color = PAPER, EmissionDirection = Enum.NormalId.Top, Speed = N(4, 14), SpreadAngle = Vector2.new(70, 70), Acceleration = UP * -14, Drag = 1.2, Lifetime = N(0.7, 1), Size = Fx.swell(0.4, 0.8, 0.5, 0.3) })
	end
end

return GearFxDeadline
