--!strict
-- Conflict of interest, see vfx/GearConflict/BRIEF.md. Fire gathers in the right hand and ice in the left, both pull at the room, and then
-- they touch. Out of that comes a violet ball as tall as a house that rolls away without a sound, and what it has touched is gone. Moment 0 is
-- when the ball leaves the hands. Only looks.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting: Lighting? = nil
pcall(function()
	Lighting = game:GetService("Lighting")
end)

local Client = script.Parent
local Deadline = require(Client:WaitForChild("GearFxDeadline"))
local Film = require(Client:WaitForChild("GearFilm"))
local Fx = require(Client:WaitForChild("GearFx"))
local Hands = require(Client:WaitForChild("Controllers"):WaitForChild("HandsController"))
local Poses = require(Client:WaitForChild("Poses"))
local Shock = require(Client:WaitForChild("GearFxShock"))
local Swap = require(Client:WaitForChild("GearFxSwap"))

local GearFxConflict = {}

local V, CF, A, N, S, K = Vector3.new, CFrame.new, CFrame.Angles, NumberRange.new, NumberSequence.new, NumberSequenceKeypoint.new
local UP, FLAT, WHITE = Vector3.yAxis, Vector3.new(1, 0, 1), Color3.new(1, 1, 1)
local FIRE, ICE, VIOLET, LILAC = Color3.fromHex("FF7A1E"), Color3.fromHex("2E8BFF"), Color3.fromHex("A03CFF"), Color3.fromHex("E3B8FF")
local BEGINS = 1.9 -- seconds of charging, the same as on the server
local TOUCH = -0.5 -- both hands meet
local HOLDS, CUTS, TURNS, HOME, OVER = -1.15, -0.85, 0.04, 1.12, 1.44 -- of the film: a body needs a moment to be drawn again, both hands and the small ball, the large one, the own eyes again, the end
local SPEED = 40 -- studs a second, as on the server
local STEP = 6 -- studs, of one piece of the floor it leaves behind
local GAP = 9 -- and from one ring in the air to the next
local GLOWS = 3.4 -- seconds that its way glows
local STANDS = 1.7 -- and that the rest of a wall stands
local EDGE, ARC = 0.80, 0.86 -- where the edge is in the pictures of the ball and of the ring
local span, soft, out, over, keys, roll = Fx.span, Fx.soft, Fx.out, Fx.over, Fx.keys, Fx.roll

GearFxConflict.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow

-- Arms wide with something heavy in each hand. Then both together in front
local PULLS = {
	Root = CF(0, -0.3, 0) * A(-0.04, 0, 0), Waist = A(0.06, 0, 0), Neck = A(0.05, 0, 0), LeftHip = A(0.35, 0, -0.28), RightHip = A(0.1, 0, 0.3), LeftKnee = A(-0.5, 0, 0), RightKnee = A(-0.45, 0, 0), LeftAnkle = A(0.15, 0, 0.22), RightAnkle = A(0.3, 0, -0.24),
	LeftShoulder = A(1.15, 0, -0.95), RightShoulder = A(1.15, 0, 0.95), LeftElbow = A(0.35, 0, 0), RightElbow = A(0.35, 0, 0),
} :: Poses.Pose
local MEETS = {
	Root = CF(0, -0.62, 0.1) * A(0.06, 0, 0), Waist = A(-0.18, 0, 0), Neck = A(0.10, 0, 0), LeftHip = A(1.05, 0, -0.18), RightHip = A(-0.62, 0, 0.16), LeftKnee = A(-1.15, 0, 0), RightKnee = A(-0.28, 0, 0), LeftAnkle = A(0.14, 0, 0.14), RightAnkle = A(0.6, 0, -0.12),
	LeftShoulder = A(1.5, 0, 0.2), RightShoulder = A(1.5, 0, -0.2), LeftElbow = A(0.1, 0, 0), RightElbow = A(0.1, 0, 0),
} :: Poses.Pose

type Show = { cast: Fx.Cast, roll: any, off: number?, to: Vector3?, gone: ((Vector3, number) -> ())? }
local shows: { [number]: Show } = {}

-- A picture that hangs in the air and shines by itself
type Disc = { beam: Beam, a: Attachment, b: Attachment }
local function disc(cast: Fx.Cast, art: string, bright: number, glow: number, color: Color3?): Disc
	local a, b = Fx.spot(cast, CF()), Fx.spot(cast, CF())
	local beam = Fx.beam(cast, art, a, b, { LightInfluence = 0, LightEmission = glow, Brightness = bright, Segments = 1, CurveSize0 = 0, CurveSize1 = 0, FaceCamera = false, Width0 = 0, Width1 = 0, Color = ColorSequence.new(color or WHITE) })
	beam.Enabled = false
	return { beam = beam, a = a, b = b }
end
local function lay(one: Disc, at: Vector3, front: Vector3, size: number, turn: number, clear: number)
	local beam = one.beam
	beam.Enabled = size > 0.03 and clear < 0.99
	if not beam.Enabled then
		return
	end
	local side = if math.abs(front.Y) > 0.98 then Vector3.xAxis else UP:Cross(front).Unit
	local u = side * math.cos(turn) + front:Cross(side) * math.sin(turn)
	local turned = CFrame.fromMatrix(Vector3.zero, u, front:Cross(u), front)
	one.a.WorldCFrame, one.b.WorldCFrame = turned + (at - u * size / 2), turned + (at + u * size / 2)
	beam.Width0, beam.Width1, beam.Transparency = size, size, S(math.clamp(clear, 0, 1))
end
local function flatly(at: Vector3, way: Vector3): CFrame -- lies on the floor and looks along way, for the two ends of a ribbon
	return CF(at) * CFrame.lookAlong(Vector3.zero, way) * A(0, math.pi / 2, 0) * A(-math.pi / 2, 0, 0)
end
local function facing(at: Vector3): Vector3
	local camera = workspace.CurrentCamera
	local way = if camera then camera.CFrame.Position - at else Vector3.zAxis
	return if way.Magnitude > 0.05 then way.Unit else Vector3.zAxis
end
local function sparks(cast: Fx.Cast, at: CFrame, color: Color3, count: number, speed: number, size: number, wide: number)
	Fx.throw(Fx.spot(cast, at), "ConflictSpark", count, { Color = color, LightInfluence = 0, LightEmission = 0.85, Brightness = 2, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = N(90, 90), EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(wide, wide), Speed = N(speed * 0.35, speed), Drag = 2.6, Lifetime = N(0.35, 0.9), Size = Fx.swell(size * 0.3, size, 0, size * 0.3) })
end

-- The ball: a dark sphere with fire and ice in it, its fastest threads, and the edge that eats. Always the same from every side.
type Ball = (Vector3, number, number, number) -> ()
local function ball(cast: Fx.Cast, lite: boolean): Ball
	local halo = disc(cast, "ConflictOrb", 1, 0.9, VIOLET)
	local body = disc(cast, "ConflictBall", 1.55, 0)
	local layers = { { disc(cast, "ConflictThreads", 1.5, 0.8), 0.99, 1.7 }, { disc(cast, "ConflictThreads", 1.3, 0.8), 0.72, -2.9 }, { disc(cast, "ConflictRim", 1.9, 0.7), 1, 0.9 } } :: { { any } }
	if not lite then
		table.insert(layers, { disc(cast, "ConflictRim", 1.5, 0.85), 1.05, -1.6 })
	end
	local spun = 0
	return function(at, wide, dt, pace)
		local front = facing(at)
		spun += dt * pace
		local size = wide / EDGE
		-- Everything a little in front of its middle, so that floor and walls do not cut it
		for i, one in { halo, body } do
			one.beam.ZOffset = wide * 0.42 + i * 0.05
		end
		lay(halo, at, front, size * 1.9, spun * 0.3, 0.45)
		lay(body, at, front, size, spun, 0)
		for i, row in layers do
			(row[1] :: Disc).beam.ZOffset = wide * 0.42 + 0.1 + i * 0.05
			lay(row[1], at, front, size * row[2] * (if i == 3 then 1 + 0.012 * math.sin(spun * 9) else 1), spun + row[3] * cast.last * 0.9 + i, 0)
		end
	end
end

local function rootOf(player: Player?): BasePart?
	return player and player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

function GearFxConflict.Cast(event: any)
	local old = shows[event.by]
	if old then
		Fx.stop(old.cast.name)
	end
	local by, me = Players:GetPlayerByUserId(event.by), Players.LocalPlayer
	if Fx.far(event.at) or not rootOf(by) then
		return
	end
	local calm, heard = Fx.calm(), GearFxConflict.Sound
	local lite = calm or Fx.few(10) < 7
	local mine = by ~= nil and by == me
	local key = `Conflict {event.by}`
	local way = ((event.way or Vector3.zAxis) * FLAT).Unit
	local side = way:Cross(UP)
	local wide = event.width or 9
	local pace = math.max(0.3, event.when - (event.from or event.when - BEGINS)) / BEGINS
	local cast: Fx.Cast
	local show: Show
	local built, filmed, tried = false, false, false
	local start = event.at
	local orbs: { { core: Disc, skin: Disc, pulls: ParticleEmitter?, threads: { Disc }, color: Color3, at: Vector3 } } = {}
	local large: Ball
	local rings: { { disc: Disc, at: Vector3?, born: number, size: number, way: Vector3 } } = {}
	local nth = 1
	local arcs: { { disc: Disc, far: number, at: Vector3 } } = {}
	local track: { { beam: Beam, far: number } } = {}
	local walls: { any } = {}
	local frames: { { frame: any, born: number } } = {}
	local lamps: { PointLight } = {}
	local skids: { ParticleEmitter } = {}
	local grade: ColorCorrectionEffect?
	local held: CFrame? = nil
	local first: Film.Side?, second: Film.Side? = nil, nil
	local floors: { [number]: number } = {}
	local tint, mist = WHITE, WHITE

	local function ring(at: Vector3, size: number, t: number, front: Vector3?)
		local one = rings[nth]
		nth = nth % #rings + 1
		one.at, one.born, one.size, one.way = at, t, size, front or facing(at)
	end
	-- The floor under its way
	local function low(far: number): number
		local i = math.floor(far / 3 + 0.5)
		if not floors[i] then
			local hit = Fx.ray(start + way * i * 3 + UP * 2, UP * -12)
			floors[i] = if hit then hit.Position.Y else floors[i - 1] or start.Y - 3
		end
		return floors[i]
	end
	local function height(far: number): number
		local i = math.floor(far / 3)
		return low(i * 3) + (low(i * 3 + 3) - low(i * 3)) * (far / 3 - i)
	end

	local function build()
		built = true
		for i, color in { FIRE, ICE } do
			local one: any = { core = disc(cast, "ConflictOrb", 2.4, 0.85, color:Lerp(WHITE, 0.45)), skin = disc(cast, "ConflictOrb", 2, 0.8, color), pulls = nil, threads = {}, color = color, at = event.at }
			for k = 1, if lite then 0 else 4 do
				local thread = disc(cast, "AwayTail", 2, 0.85, color)
				thread.beam.FaceCamera, thread.beam.Segments = true, 14
				one.threads[k] = thread
			end
			if not calm then
				local shell_ = Fx.part(cast, "Pulls", V(6, 5, 6), WHITE)
				shell_.Transparency = 1
				one.pulls = Fx.emitter(shell_, "ConflictSpark", { Color = color, LightInfluence = 0, LightEmission = 0.85, Brightness = 1.6, Shape = Enum.ParticleEmitterShape.Sphere, ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = N(90, 90), Speed = N(8, 13), Lifetime = N(0.24, 0.36), Size = S({ K(0, 0.08), K(0.3, 0.5, 0.2), K(1, 0.1) }) })
			end
			orbs[i] = one
		end
		large = ball(cast, lite)
		for i = 1, if calm then 2 else 8 do
			rings[i] = { disc = disc(cast, "ConflictArc", 2.4, 0.8), at = nil, born = -9, size = 1, way = way }
		end
		for i, color in { VIOLET, FIRE, ICE } do
			lamps[i] = Fx.light(cast, color, if i == 1 then 42 else 18)
			lamps[i].Parent = Fx.spot(cast, CF(event.at))
		end
		tint = Shock.floor(event.at - UP * 2, 5)
		mist = tint:Lerp(Color3.fromHex("8C7CE0"), 0.66)
		for i, art in if calm then {} else { "ConflictMist", "ConflictMistB" } do
			local plate = Fx.part(cast, "Skid", V(wide * 0.5, 0.4, 2), WHITE)
			plate.Transparency = 1
			skids[i] = Fx.emitter(plate, art, { Color = mist, LightInfluence = 0.55, LightEmission = 0.1, EmissionDirection = Enum.NormalId.Top, Speed = N(3, 11), SpreadAngle = Vector2.new(80, 80), Drag = 3, Lifetime = N(1.1, 2.1), Size = Fx.swell(2, 5, 7, 0.35), Transparency = S({ K(0, 1), K(0.12, 0.5), K(0.5, 0.72), K(1, 1) }), RotSpeed = N(-25, 25) })
		end
		if not calm then
			local plate = Fx.part(cast, "Crumbs", V(wide * 0.9, 0.4, wide * 0.5), WHITE)
			plate.Transparency = 1
			skids[3] = Fx.emitter(plate, "HugeClods", { Color = tint:Lerp(Color3.fromHex("3A2C62"), 0.6), EmissionDirection = Enum.NormalId.Top, Speed = N(7, 16), SpreadAngle = Vector2.new(26, 26), Acceleration = UP * -45, Lifetime = N(0.35, 0.65), Size = Fx.swell(0.25, 0.7, 0.3, 0.4), RotSpeed = N(-260, 260) })
		end
		if Lighting then
			local new = Instance.new("ColorCorrectionEffect")
			new.Name, new.Parent, grade = "GearConflict", Lighting, new
		end
	end

	-- What the ball leaves behind, as far as it will come
	local function plan(far: number)
		start = show.roll.at or start
		table.clear(floors)
		for i = 0, math.ceil(far / STEP) - 1 do
			local a, b = i * STEP, math.min(far, (i + 1) * STEP)
			if b - a > 0.5 then
				local p, q = Fx.spot(cast, flatly(V(start.X, height(a) + 0.14, start.Z) + way * a, way)), Fx.spot(cast, flatly(V(start.X, height(b) + 0.14, start.Z) + way * b, way))
				local beam = Fx.beam(cast, "ConflictTrack", p, q, { Segments = 4, FaceCamera = false, Width0 = 0, Width1 = 0, CurveSize0 = 0, CurveSize1 = 0, TextureMode = Enum.TextureMode.Stretch, TextureLength = 1, LightInfluence = 0, LightEmission = 0.25, Brightness = 1.5, ZOffset = 0.03 })
				beam.Enabled = false
				table.insert(track, { beam = beam, far = a })
			end
		end
		for i = 1, if calm then 0 else math.floor(far / (if lite then GAP * 2 else GAP)) do
			local d = i * (if lite then GAP * 2 else GAP)
			table.insert(arcs, { disc = disc(cast, "ConflictArc", 1.9, 0.8), far = d, at = V(start.X, height(d) + wide * 0.47, start.Z) + way * d })
		end
		walls = if calm then {} else Deadline.Standing(V(start.X, low(0) + wide * 0.45, start.Z), way, far)
	end

	local function shoot(t: number, root: BasePart, at: Vector3, far: number)
		local camera = workspace.CurrentCamera
		if not tried then
			tried = true
			held = camera and camera.CFrame
			filmed = t < CUTS and held ~= nil and Film.begin(key)
			if filmed then
				Film.body(true)
				first = Film.side(root.Position, way, 6.4, 0.2, { 0.62, -0.62, 0.95, -0.95, 1.4, -1.4 })
				second = Film.side(root.Position, -way, 9, 2.4, { 0.55, -0.55, 0.3, -0.3, 0.85, -0.85, 1.2, -1.2 })
			end
		end
		if not filmed or not Film.on(key) then
			return
		end
		if t < CUTS then
			local eyes = held :: CFrame
			Film.to(eyes.Position, eyes.Position + eyes.LookVector * 4, 60)
		elseif t < TURNS then
			local one = first :: Film.Side
			local u = span(t, CUTS, TURNS)
			local from = root.Position + one.way * (one.far * (1 - 0.1 * u)) - UP * 0.9
			local shake = if t > -0.12 then 0.12 else 0.02
			Film.to(from + V(roll(1, math.floor(t * 40)) - 0.5, roll(2, math.floor(t * 40)) - 0.5, 0) * shake, root.Position + way * 1.3 + UP * 0.35, 58 - 6 * u)
		elseif t < HOME then
			local one = second :: Film.Side
			local u = span(t, TURNS, HOME)
			local from = root.Position + one.way * one.far * (1 - 0.16 * soft(u)) + UP * (one.far * 0.24)
			local shake = 0.5 * (1 - u) ^ 2
			-- It stays behind the shoulder for a moment and then flies after the ball, on the way that the ball has cleared
			local after = soft(span(t, 0.34, 0.9))
			from = from:Lerp(V(start.X, at.Y + 1.6, start.Z) + way * math.max(0, far - 15) + way:Cross(UP) * (one.way:Dot(way:Cross(UP)) * 2.2), after)
			Film.to(from + V(roll(3, math.floor(t * 40)) - 0.5, roll(4, math.floor(t * 40)) - 0.5, 0) * shake, (root.Position + UP * 1):Lerp(at, 0.55 + 0.45 * after), 66 - 8 * soft(u) + 10 * after)
		elseif t < OVER then
			Film.home()
		else
			Film.cut(key)
		end
	end

	cast = Fx.start(key, event.when, 9, function(t, dt)
		local root = rootOf(by)
		if not root then
			return
		end
		if not built then
			build()
		end
		local p = if t < 0 then t / pace else t
		local clock = workspace:GetServerTimeNow()
		local off = show.off and clock - show.off
		local own = Fx.own(by) and not Film.on(key)
		local camera = workspace.CurrentCamera
		if off and not show.roll then -- stopped while it was charging
			if off > 0.25 then
				Fx.stop(key)
				return
			end
		end
		if show.roll and #track == 0 then
			plan(show.roll.far or 30)
		end

		-- Two hands full
		local strong = soft(span(p, -1.75, -0.7)) * (if off and not show.roll then 1 - off / 0.25 else 1)
		local meets = soft(span(p, TOUCH - 0.13, TOUCH)) ^ 2
		local character = root.Parent
		for i, one in orbs do
			local s = if i == 1 then 1 else -1
			local beats = 1 + 0.14 * math.sin(p * 23 + i * 2) * strong
			local size, at
			if own and camera then
				local apart = 1.02 * (1 - 0.86 * meets)
				at = camera.CFrame * V(s * apart, -0.52 + 0.3 * strong - 0.1 * meets, -2.35)
				size = 1.05 * strong * beats
			else
				local hand = character and (character:FindFirstChild(if i == 1 then "RightHand" else "LeftHand") or character:FindFirstChild(if i == 1 then "Right Arm" else "Left Arm")) :: BasePart?
				at = (if hand then hand.Position else root.Position + side * s * 2) + way * 0.5
				at = at:Lerp(root.Position + way * 2.1 + UP * 0.35, if p > TOUCH then 0 else meets)
				size = (if Film.on(key) then 1.7 else 2.9) * strong * beats
			end
			one.at = at
			if p > TOUCH then -- and what is left on the hands that let it go
				size = if own or calm then 0 else 1.7 * soft(span(t, -0.05, 0.05)) * (1 - soft(span(t, 0.5, 1.1)))
			end
			local front = facing(at)
			one.skin.beam.ZOffset, one.core.beam.ZOffset = 0.3, 0.35
			lay(one.skin, at, front, size, p * 7 * s, 0.1)
			lay(one.core, at, front, size * 0.55, -p * 11 * s, 0)
			-- Threads out of the room: each hand pulls at its own side of it
			for k, thread in one.threads do
				local on = size > 0.1
				thread.beam.Enabled = on and p < TOUCH
				if thread.beam.Enabled then
					local a = roll(cast.seed, i * 10 + k) * 2.2 - 0.6
					local reach = (if own then 3.4 else 6.5) * (1.1 - 0.35 * strong)
					local wave = math.sin(p * 9 + k * 2)
					local right = if own and camera then camera.CFrame.RightVector else side
					local high = if own and camera then camera.CFrame.UpVector else UP
					local from = at + right * s * reach * math.cos(a) + high * (reach * math.sin(a) * 0.9 + 0.25 * wave) + (if own and camera then camera.CFrame.LookVector else way) * (roll(cast.seed, i * 10 + k + 5) - 0.3) * 2.5
					local goes = (at - from).Unit
					local bow = goes:Cross(if own and camera then camera.CFrame.LookVector else way)
					thread.a.WorldCFrame = CFrame.lookAlong(from, (goes + bow * 0.9 * wave + high * 0.01).Unit) * A(0, math.pi / 2, 0)
					thread.b.WorldCFrame = CFrame.lookAlong(at, (goes - bow * 1.3 * wave + high * 0.01).Unit) * A(0, math.pi / 2, 0)
					thread.beam.CurveSize0, thread.beam.CurveSize1 = reach * 0.4, reach * 0.4
					thread.beam.Width0, thread.beam.Width1 = 0.02, (if own then 0.05 elseif Film.on(key) then 0.07 else 0.16) * strong
					thread.beam.Transparency = S({ K(0, 1), K(0.5, 0.35), K(1, 0.05) })
				end
			end
			if one.pulls then
				(one.pulls.Parent :: BasePart).CFrame = CF(at)
				one.pulls.Enabled, one.pulls.Rate = size > 0.1 and not own and p < TOUCH, Fx.few(70 * strong)
			end
		end

		-- And what comes out of it
		local far = if show.roll then math.clamp(t, 0, (show.roll.far or 30) / SPEED) * SPEED else 0
		local at = V(start.X, height(far) + wide * 0.47, start.Z) + way * far
		local size = keys(t, { TOUCH, 0.05, TOUCH + 0.05, 1.5, TOUCH + 0.13, 0.9, -0.14, 1.8, 0.02, wide * 0.72, 0.14, wide * 1.07, 0.24, wide })
		if t < 0.14 then
			local hands = root.Position + way * 2.1 + UP * 0.35
			if own and camera then
				hands = camera.CFrame * V(0, -0.35, -2.6)
				size = math.min(size, 0.9)
			end
			at = hands:Lerp(V(start.X, height(far) + wide * 0.47, start.Z) + way * (far + 2.5), soft(span(t, -0.12, 0.14)))
		end
		local shut = if off and show.roll then 1 - soft(span(off, 0, 0.24)) else 1
		if calm then
			size = wide * soft(span(t, -0.3, 0))
		end
		size *= shut * (if p < TOUCH then 0 else 1)
		local away = camera and (at - camera.CFrame.Position) or way
		local spins = 2 + SPEED / (wide / 2) * (UP:Cross(way)):Dot(if away.Magnitude > 0.1 then -away.Unit else way) * 0.45
		large(at, if show.off and not show.roll then 0 else size, dt, if t < 0 then 9 else spins)

		for _, one in rings do
			local u = span(t, one.born, one.born + 0.6)
			if one.at then
				lay(one.disc, one.at, one.way, one.size * (0.1 + 0.9 * out(u, 2.6)) / ARC, t, if u >= 1 then 1 else u ^ 1.6)
			end
		end
		for _, one in arcs do
			local since = t - one.far / SPEED - 0.06
			lay(one.disc, one.at, way, if since < 0 then 0 else wide / ARC * (1.06 - 0.06 * out(span(since, 0, 0.3))), since * 0.5, soft(span(since, 0.5, GLOWS * 0.8)))
		end
		for _, one in track do
			local since = t - (one.far + STEP * 0.5) / SPEED
			one.beam.Enabled = since > 0 and since < GLOWS + 1
			if one.beam.Enabled then
				local grows = wide * 1.32 * (0.6 + 0.4 * out(span(since, 0, 0.16)))
				one.beam.Width0, one.beam.Width1 = grows, grows
				one.beam.Transparency = S(soft(span(since, GLOWS * 0.5, GLOWS + 1)))
				one.beam.LightEmission = 0.25
			end
		end

		-- Walls: a round hole with a violet edge, and then the rest of them
		for _, wall in walls do
			local d = ((wall.at - start) * FLAT).Magnitude
			if not wall.seen and t > d / SPEED + 0.02 and t < d / SPEED + 0.7 then
				local one = Deadline.Frame(cast, wall, way, wide * 1.02, VIOLET)
				if one then
					wall.seen = true
					table.insert(frames, { frame = one, born = t })
					ring(one.at - way * 0.5, wide * 1.7, t, way)
					heard("CiWall", one.at, 0.8, 100)
					sparks(cast, CFrame.lookAlong(one.at, way), LILAC, 20, 34, 1.3, 80)
					Fx.throw(Fx.spot(cast, CFrame.lookAlong(one.at, way)), "HugeClods", 10, { Color = wall.color, EmissionDirection = Enum.NormalId.Front, Speed = N(14, 36), SpreadAngle = Vector2.new(70, 70), Acceleration = UP * -60, RotSpeed = N(-260, 260), Lifetime = N(0.6, 1.1), Size = Fx.swell(0.5, 1.2, 0.8, 0.3) })
				end
			end
		end
		for i, one in frames do
			Deadline.Falls(one.frame, t - one.born - STANDS, VIOLET, span(t - one.born, 0.9, STANDS + 0.4))
			Fx.beat(cast, t, one.born + STANDS + 0.38, `falls {i}`, function()
				heard("FdlAsh", one.frame.at, 0.6, 90)
			end)
		end

		-- Dust under it, and crumbs that it pulls up
		local rolls = show.roll ~= nil and t > 0.05 and not show.off
		for i, one in skids do
			(one.Parent :: BasePart).CFrame = CFrame.lookAlong(V(at.X, height(far) + 0.4, at.Z) + way * (if i == 3 then wide * 0.35 else -wide * 0.1), way)
			one.Enabled, one.Rate = rolls, Fx.few(if i == 3 then 60 else 18)
		end

		local lit = (if Fx.flashes() then 1 else 0.6) * (0.35 + 0.65 * Fx.dim())
		for i, lamp in lamps do
			local spot = lamp.Parent :: Attachment
			if i == 1 then
				spot.WorldPosition = at + facing(at) * size * 0.55
				lamp.Brightness = lit * shut * keys(t, { TOUCH, 0, TOUCH + 0.04, 2.5, -0.2, 1.1, 0.02, 3.2, 0.3, 2 }) * (if own and t < 0 then 0.3 else 1)
			else
				local orb = orbs[i - 1]
				spot.WorldPosition = if t < TOUCH then orb.at else at + side * size * (if i == 2 then 0.6 else -0.6) - UP * size * 0.2
				lamp.Brightness = lit * shut * (if p < TOUCH then 1.5 * strong * (if own then 0.3 else 1) elseif t > 0 then 1.3 else 0)
			end
			lamp.Enabled = lamp.Brightness > 0.02
		end
		if grade then
			local near = if camera then 1 - soft(span((camera.CFrame.Position - at).Magnitude, 45, 80)) else 0
			local pale = if calm then 0.2 * strong * shut
				else math.max(keys(p, { -1.7, 0, TOUCH - 0.02, 0.35, TOUCH, if mine then 1 else 0.7, -0.14, if mine then 0.95 else 0.7, 0.04, 0.5 }) * shut, 0)
			pale *= 1 - soft(span(t, 1.6, 2.6))
			grade.Saturation, grade.Contrast = -pale * near, (if t > TOUCH and t < 0 and not calm then 0.28 else 0.12 * pale) * near
			grade.Brightness = if calm or not Fx.flashes() then 0 else keys(t, { TOUCH - 0.01, 0, TOUCH + 0.02, 0.35, TOUCH + 0.1, 0 }) * near
			grade.TintColor = WHITE:Lerp(Color3.fromHex("DCC8FF"), math.min(1, pale * 1.2) * near)
		end
		if mine and not calm then
			if own then
				Fx.push(keys(p, { -1.9, 0, -0.65, -5, TOUCH, 4, -0.3, 0 }), 0)
			end
			if t >= HOLDS then
				shoot(t, root, at, far)
			end
		end

		Fx.beat(cast, p, -1.8, "charge", function()
			heard("CiCharge", root.Position, 0.9, 70)
		end)
		Fx.beat(cast, t, TOUCH, "touch", function()
			heard("CiTouch", root.Position, 1, 110)
			if not calm then
				local middle = if own and camera then camera.CFrame * V(0, -0.35, -2.6) else root.Position + way * 2.1 + UP * 0.35
				ring(middle, if own then 5 else 13, t)
				ring(middle, if own then 3 else 7, t + 0.06)
			end
		end)
		Fx.beat(cast, t, 0, "leaves", function()
			heard("CiRoll", at, 1, 130)
			if calm then
				return
			end
			ring(root.Position + way * 4, wide * 2, t, way)
			sparks(cast, CFrame.lookAlong(root.Position + way * 3, way), FIRE, 12, 40, 1.5, 70)
			sparks(cast, CFrame.lookAlong(root.Position + way * 3, way), ICE, 12, 40, 1.5, 70)
			local foot = V(root.Position.X, low(0) + 0.5, root.Position.Z)
			for s = -1, 1, 2 do
				local spot = Fx.spot(cast, CFrame.lookAlong(foot + way * 2 + side * s * 2, (side * s + UP * 0.35).Unit))
				Fx.throw(spot, if s == 1 then "ConflictMist" else "ConflictMistB", 7, { Color = mist, LightInfluence = 0.55, LightEmission = 0.1, EmissionDirection = Enum.NormalId.Front, Speed = N(8, 26), SpreadAngle = Vector2.new(40, 14), Drag = 3, Lifetime = N(1, 1.9), Size = Fx.swell(1.6, 4.2, 5.6, 0.35), Transparency = S({ K(0, 1), K(0.1, 0.45), K(0.5, 0.7), K(1, 1) }), RotSpeed = N(-25, 25) })
				Fx.throw(spot, "HugeClods", 8, { Color = tint:Lerp(Color3.fromHex("3A2C62"), 0.6), EmissionDirection = Enum.NormalId.Front, Speed = N(16, 40), SpreadAngle = Vector2.new(36, 34), Acceleration = UP * -60, RotSpeed = N(-260, 260), Lifetime = N(0.6, 1.1), Size = Fx.swell(0.3, 0.8, 0.6, 0.3) })
			end
		end)
	end)
	show = { cast = cast, roll = nil, off = nil, to = nil, gone = nil }
	shows[event.by] = show
	show.gone = function(where, size)
		if built and not calm then
			local t = workspace:GetServerTimeNow() - cast.when
			ring(where, size, t)
			sparks(cast, CF(where), LILAC, 14, 22, 1, 180)
		end
	end

	local poses = RunService.Stepped:Connect(function()
		local character = by and by.Character
		if not character or not character.Parent or (mine and not Film.on(key) and Fx.own(by)) then
			return
		end
		local t = workspace:GetServerTimeNow() - event.when
		local p = if t < 0 then t / pace else t
		local share = soft(span(p, -1.85, -1.55)) * (1 - soft(span(t, 0.85, 1.25)))
		if show.off and not show.roll then
			share *= 1 - span(workspace:GetServerTimeNow(), show.off, show.off + 0.25)
		end
		if share > 0 then
			local meets = soft(span(p, TOUCH - 0.13, TOUCH))
			if meets < 1 then
				Poses.apply(character, PULLS, share)
			end
			if meets > 0 then
				Poses.apply(character, MEETS, share * meets)
			end
		end
	end)
	local function hold(): ({ Vector3 }?, { Vector3 }?)
		local t = workspace:GetServerTimeNow() - event.when
		local p = if t < 0 then t / pace else t
		if t > 0.5 or show.off and not show.roll then
			return nil
		end
		local up = soft(span(p, -1.9, -1.55)) * (1 - soft(span(t, 0.15, 0.45)))
		local meets = soft(span(p, TOUCH - 0.13, TOUCH)) ^ 2
		local n = math.floor(t * 40)
		local shake = if calm then 0 else 0.035 * soft(span(p, -1.5, TOUCH))
		local apart = 1.05 * (1 - 0.72 * meets)
		local x, y = (roll(7, n) - 0.5) * shake, (roll(8, n) - 0.5) * shake
		return { V(apart + x, -2.6 + 1.6 * up + y, -2.55), V(-0.1, 0.8, -0.55), V(-0.75, 0.35, 0.45) }, { V(-apart - x, -2.6 + 1.6 * up - y, -2.55), V(0.1, 0.8, -0.55), V(0.75, 0.35, 0.45) }
	end
	if mine then
		Hands.Sign = hold
	end
	table.insert(cast.undo, function()
		poses:Disconnect()
		if Hands.Sign == hold then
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

-- It rolls, and the server says how far
function GearFxConflict.Roll(event: any)
	local show = shows[event.by]
	if show then
		show.roll = event
	end
end

-- Something was in its way
function GearFxConflict.Gone(event: any)
	local show = shows[event.by]
	if show and show.gone then
		show.gone(event.at + UP * (if event.subject == "Loot" then 0.5 else 3), if event.subject == "Loot" then 5 else 12)
	end
	GearFxConflict.Sound("CiGone", event.at, 0.8, 90)
	if event.subject ~= "Loot" or not event.pay or event.pay <= 0 or Fx.far(event.at) then
		return
	end
	-- Lost loot is lost pay, and it says how much
	local board: BillboardGui?, words: TextLabel? = nil, nil
	local cast: Fx.Cast
	cast = Fx.start(`Erased {event.by} {event.body}`, workspace:GetServerTimeNow(), 2.2, function(t)
		local spot = board and board.Parent
		if not board or not words then
			local gui, text = Instance.new("BillboardGui"), Instance.new("TextLabel")
			pcall(function()
				gui.Name, gui.Size, gui.AlwaysOnTop, gui.LightInfluence, gui.MaxDistance = "Erased", UDim2.fromScale(6, 1.7), true, 0, 120
				text.BackgroundTransparency, text.Size, text.TextScaled, text.TextColor3, text.TextStrokeTransparency, text.TextStrokeColor3 = 1, UDim2.fromScale(1, 1), true, Color3.fromHex("F0D2FF"), 0, Color3.fromHex("2A0A52")
				text.Text, text.FontFace = `-${event.pay}`, Font.new("rbxasset://fonts/families/LuckiestGuy.json")
			end)
			text.Parent, gui.Parent = gui, Fx.spot(cast, CF(event.at + UP * 2.5))
			board, words, spot = gui, text, gui.Parent
		end
		(spot :: Attachment).WorldPosition = event.at + UP * (2.5 + 2.2 * out(span(t, 0, 1.4)));
		(words :: TextLabel).TextTransparency = soft(span(t, 1.4, 2.1));
		(words :: TextLabel).TextStrokeTransparency = soft(span(t, 1.4, 2.1))
	end)
end

-- The end of its way: it shuts, and is gone. Or somebody was stopped before it began.
function GearFxConflict.Off(event: any)
	local show = shows[event.by]
	if not show or show.off then
		return
	end
	local clock = workspace:GetServerTimeNow()
	show.off = clock
	if show.roll then
		show.cast.ends = clock - show.cast.when + GLOWS + 1.2
		GearFxConflict.Sound("CiShut", event.at, 0.9, 110)
		local at = event.at + UP * 1.5
		task.delay(0.2, function()
			if show.gone and not show.cast.gone then
				show.gone(at, 16)
			end
		end)
	end
end

function GearFxConflict.Leaves(player: Player)
	local show = shows[player.UserId]
	if show then
		Fx.stop(show.cast.name)
	end
end

return GearFxConflict
