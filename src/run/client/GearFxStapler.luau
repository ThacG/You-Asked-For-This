--!strict
-- The grappling stapler, see vfx/GearStapler/BRIEF.md. The server says where the staple bites and when whoever hangs on it is there.
local Players = game:GetService("Players")

local Client = script.Parent
local Fx = require(Client:WaitForChild("GearFx"))

local GearFxStapler = {}

local V = Vector3.new
local UP = Vector3.yAxis
local STEEL, IVORY = Color3.fromHex("B9BEC6"), Color3.fromHex("FFF1D2")
local BITE, TIGHT = 0.09, 0.20 -- the staple is in, the chain is straight
local LINK = 3.6 -- studs of chain on one length of the picture, which are two paper clips
local span, soft, out, over, keys = Fx.span, Fx.soft, Fx.out, Fx.over, Fx.keys

GearFxStapler.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow
GearFxStapler.Hand = function(_: number): Vector3? -- where the stapler is held, set by GearShow
	return nil
end

type Chain = { a: Attachment, m: Attachment, b: Attachment, n: Attachment, one: Beam, two: Beam, near: Beam, far: Beam }

-- Two crossed ribbons for each half, so that there is a chain to see from every side.
local function chain(cast: Fx.Cast): Chain
	local a, m, b = Fx.spot(cast, CFrame.new()), Fx.spot(cast, CFrame.new()), Fx.spot(cast, CFrame.new())
	local props = { TextureMode = Enum.TextureMode.Wrap, TextureLength = LINK, Width0 = 0.95, Width1 = 0.95, Segments = 18, LightInfluence = 0.5 }
	return { a = a, m = m, b = b, n = m, one = Fx.beam(cast, "GearChain", a, m, props), two = Fx.beam(cast, "GearChain", m, b, props) } :: any
end

-- swing: how far the middle is beside the straight line. loose: how deep both halves hang.
local function lay(line: Chain, from: Vector3, to: Vector3, swing: Vector3, clear: number)
	local way = to - from
	local far = way.Magnitude
	if far < 0.3 then
		line.one.Enabled, line.two.Enabled = false, false
		return
	end
	local along = way.Unit
	local mid = from + way / 2 + swing
	local function look(at: Vector3, dir: Vector3): CFrame
		local up = if math.abs(dir.Y) > 0.95 then V(1, 0, 0) else UP
		return CFrame.fromMatrix(at, dir, dir:Cross(up).Unit:Cross(dir))
	end
	line.a.WorldCFrame = look(from, (along * far * 0.5 + swing * 2.2).Unit)
	line.m.WorldCFrame = look(mid, along)
	line.b.WorldCFrame = look(to, (along * far * 0.5 - swing * 2.2).Unit)
	for _, beam in { line.one, line.two } do
		beam.CurveSize0, beam.CurveSize1 = far * 0.17, far * 0.17
		beam.Transparency = NumberSequence.new(clear)
		beam.Enabled = clear < 0.99
	end
end

local function hook(cast: Fx.Cast): Fx.Model
	return Fx.model(cast, "GearHook") or Fx.plain(cast, {
		{ "Bar", V(1.5, 0.28, 0.28), V(0, 0.14, 0), STEEL, nil, Enum.Material.Metal },
		{ "Leg", V(0.28, 0.9, 0.28), V(-0.61, 0.6, 0), STEEL, nil, Enum.Material.Metal },
		{ "Leg", V(0.28, 0.9, 0.28), V(0.61, 0.6, 0), STEEL, nil, Enum.Material.Metal },
	}, V(1.5, 1.05, 0.28))
end

-- Sparks and plaster jump back out of the wall, flat along it and not as a ball.
local function bites(cast: Fx.Cast, at: Vector3, normal: Vector3)
	local face = Fx.spot(cast, CFrame.lookAlong(at + normal * 0.15, normal))
	local tone = Fx.ground(at + normal * 0.5 - UP * 0.5).color
	Fx.throw(face, "Spark", 12, { Color = Color3.fromHex("FFB066"), LightEmission = 1, LightInfluence = 0, EmissionDirection = Enum.NormalId.Front, Speed = NumberRange.new(16, 42), SpreadAngle = Vector2.new(74, 74), Drag = 3, Acceleration = UP * -50, Lifetime = NumberRange.new(0.22, 0.45), Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = 90, Size = NumberSequence.new(2.4, 0.5) })
	Fx.throw(face, "GearToner", 7, { Color = tone:Lerp(Color3.new(1, 1, 1), 0.35), EmissionDirection = Enum.NormalId.Front, Speed = NumberRange.new(5, 16), SpreadAngle = Vector2.new(70, 70), Drag = 5, Lifetime = NumberRange.new(0.45, 0.8), Size = Fx.swell(0.4, 1.7, 2, 0.3) })
	Fx.throw(face, "GearPop", 1, { Lifetime = 0.12, Speed = 0, LightInfluence = 0, Size = NumberSequence.new(1.4, 3) })
end

-- to(t): where the far end is, t is in seconds since the press. ends: seconds until whoever hangs on it has arrived.
local function shoot(event: any, name: string, ends: number, to: (number) -> Vector3?, wall: Vector3?)
	local line: Chain
	local claw: Fx.Model
	local clips: { { model: Fx.Model, from: Vector3, way: Vector3, turn: number } } = {}
	local glint: ParticleEmitter, shine: Attachment
	local plate: BasePart, mark: Texture
	local normal = -Vector3.zAxis
	local calm = Fx.calm()
	local a, b = event.at :: Vector3, event.at :: Vector3
	local cast: Fx.Cast
	cast = Fx.start(name, event.when, math.max(ends + 1.6, if wall then 6 else 0), function(t)
		local hand = GearFxStapler.Hand(event.by) or a
		local goal = to(t) or b
		if not line then
			line, claw = chain(cast), hook(cast)
			if wall then
				local way = (wall - hand)
				way = if way.Magnitude > 0.1 then way.Unit else Vector3.zAxis
				local hit = Fx.ray(wall - way * 1.5, way * 3)
				normal = if hit then hit.Normal else -way
				plate = Fx.part(cast, "Mark", V(2.3, 2.3, 0.05), Color3.new(1, 1, 1))
				plate.Transparency = 1
				plate.CFrame = CFrame.lookAlong(wall + normal * 0.05, normal, if math.abs(normal.Y) > 0.9 then Vector3.zAxis else UP)
				mark = Fx.mark(plate, "Staple", Enum.NormalId.Front, 2.3, 2.3)
			end
		end
		local own = Fx.own(Players:GetPlayerByUserId(event.by)) -- nothing large right in front of the own eyes
		Fx.beat(cast, t, 0, "shoot", function()
			GearFxStapler.Sound("GsShoot", hand, 0.6, 60)
			Fx.throw(Fx.spot(cast, CFrame.lookAt(hand, goal)), "GearToner", 2, { Color = Fx.IVORY, EmissionDirection = Enum.NormalId.Front, Speed = NumberRange.new(4, 9), Drag = 4, SpreadAngle = Vector2.new(30, 30), Lifetime = NumberRange.new(0.25, 0.35), Size = if own then Fx.swell(0.1, 0.3, 0.35) else Fx.swell(0.3, 0.9, 1.1) })
		end)
		Fx.beat(cast, t, BITE, "bite", function()
			GearFxStapler.Sound("GsHook", goal, 0.6, 60)
			if wall then
				bites(cast, wall, normal)
			else
				Fx.throw(Fx.spot(cast, CFrame.new(goal)), "GearToner", 4, { Color = Color3.fromHex("D8CFBE"), EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(4, 9), SpreadAngle = Vector2.new(70, 70), Drag = 4, Lifetime = NumberRange.new(0.4, 0.6), Size = Fx.swell(0.3, 1.2, 1.4, 0.2) })
				Fx.throw(Fx.spot(cast, CFrame.new(goal + UP * 0.4)), "GearPop", 1, { Lifetime = 0.12, Speed = 0, LightInfluence = 0, Size = NumberSequence.new(1, 2.2) })
			end
		end)
		Fx.beat(cast, t, 0.16, "twang", function()
			GearFxStapler.Sound("GsTwang", hand, 0.5, 50)
			if Fx.flashes() then -- a glint runs from the far end to the hand
				shine = Fx.spot(cast, CFrame.new(goal))
				glint = Fx.emitter(shine, "GearPop", { Color = IVORY, LightEmission = 1, LightInfluence = 0, Rate = 45, Speed = NumberRange.new(0), Lifetime = 0.09, Size = NumberSequence.new(1.1, 0.5) })
				glint.Enabled = true
			end
		end)
		Fx.beat(cast, t, TIGHT, "pull", function()
			GearFxStapler.Sound("GsPull", hand, 0.4, 50)
		end)

		local flies = out(t / BITE, 1.4)
		a = hand
		b = hand:Lerp(goal, flies)
		local way = goal - hand
		local far = way.Magnitude
		local along = if far > 0.1 then way / far else Vector3.zAxis
		local side = if math.abs(along.Y) > 0.95 then V(1, 0, 0) else along:Cross(UP).Unit
		-- Loops while it flies, one whip up and down, and then a tremble that dies
		local swing = UP * far * (if calm then 0 else keys(t, { 0, -0.02, 0.05, -0.10, BITE, -0.07, 0.125, 0.11, 0.165, -0.045, TIGHT, 0 }))
			+ side * far * (if calm then 0 else keys(t, { 0, 0.03, 0.05, 0.07, BITE, 0.05, 0.14, -0.03, TIGHT, 0 }))
		if t > TIGHT and t < ends then
			swing = UP * 0.16 * math.sin(t * 95) * math.exp(-(t - TIGHT) * 7)
		end
		if glint then
			local u = span(t, 0.16, 0.27)
			shine.WorldCFrame = CFrame.new(goal:Lerp(hand, u))
			glint.Enabled = u < 1
		end
		if t < ends then
			line.one.Width0 = if own then 0.45 else 0.95
			lay(line, a, b, swing, 0)
			local size = 2 / math.max(claw.size.X, claw.size.Z)
			-- Its legs point where it flies
			Fx.pose(claw, CFrame.lookAt(b, b + along, if math.abs(along.Y) > 0.95 then Vector3.zAxis else UP) * CFrame.Angles(-math.pi / 2, 0, 0) * CFrame.new(0, -claw.size.Y * size * 0.6, 0), size, size)
		end
		if t >= ends and line.one.Enabled ~= false or (t >= ends and not cast.done.drop) then
			Fx.beat(cast, t, ends, "drop", function()
				GearFxStapler.Sound("GsDrop", a, 0.35, 30)
				for i = 1, if calm then 3 else 5 do
					local u = (i - 0.5) / 5
					local model = Fx.model(cast, "GearClip") or Fx.plain(cast, { { "Clip", V(0.3, 0.06, 0.8), V(0, 0, 0), STEEL, nil, Enum.Material.Metal } }, V(0.3, 0.06, 0.8))
					local spot = a + (b - a) * u * math.min(1, 9 / math.max(1, (b - a).Magnitude)) + along * (if own then 3.5 else 0.6)
					table.insert(clips, { model = model, from = spot, way = side * (Fx.roll(cast.seed, i) - 0.5) * 9 + UP * (3 + 4 * Fx.roll(cast.seed, i + 5)), turn = Fx.roll(cast.seed, i + 9) * 6 })
				end
			end)
			cast.done.drop = true
			lay(line, a, b, UP * 0, 1)
			for _, piece in claw.pieces do
				if not wall then
					piece.part.Parent = nil
				end
			end
		end
		-- Loose clips rain down, hop once, and the last one spins like a coin
		local u = t - ends
		for i, clip in clips do
			local floor = (clip :: any).floor
			if not floor then
				local hit = Fx.ray(clip.from, UP * -30)
				floor = if hit then hit.Position.Y else clip.from.Y - 3;
				(clip :: any).floor = floor
			end
			local drop = clip.from.Y - floor
			local lands = (clip.way.Y + math.sqrt(clip.way.Y ^ 2 + 2 * 70 * math.max(0, drop))) / 70
			local hop = math.clamp(u - lands, 0, 0.22)
			local high = if u < lands then drop + clip.way.Y * u - 35 * u * u else 7.7 * hop - 35 * hop * hop
			local still = span(u, lands + 0.1, lands + 0.25)
			local spins = i == #clips and u > lands and u < 1.5
			local turn = clip.turn + (if spins then 26 * (1 - (1 - math.min(1, (u - lands) / 1.1)) ^ 2) * 1.1 else u * 9 * (1 - still))
			local at = CFrame.new(clip.from.X + clip.way.X * math.min(u, lands + 0.2), floor + math.max(0, high) + 0.05 + (if spins then 0.38 * (1 - span(u, lands + 0.5, lands + 1.1)) else 0), clip.from.Z + clip.way.Z * math.min(u, lands + 0.2))
			local tips = if spins then math.pi / 2 * (1 - soft(span(u, lands + 0.4, lands + 1.1))) else (1 - still) * u * 14
			local size = 1 / math.max(clip.model.size.X, clip.model.size.Z)
			Fx.pose(clip.model, at * CFrame.Angles(0, turn, 0) * CFrame.Angles(tips, 0, 0), size, size, soft(span(u, 1.3, 1.58)))
		end
		if mark then
			mark.Transparency = if t < BITE then 1 else soft(span(t, 4.9, 6))
			if t > ends then
				for _, piece in claw.pieces do
					piece.part.Transparency = soft(span(t, 4.9, 6))
				end
			end
		end
	end)
end

local function body(id: number): BasePart?
	local player = Players:GetPlayerByUserId(id)
	return player and player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

function GearFxStapler.Pull(event: any)
	if Fx.far(event.at) and Fx.far(event.hook) then
		return
	end
	local own = event.by == event.who
	shoot(event, `Chain {event.by}`, math.max(0.25, event.stops - event.when), function()
		if own then
			return event.hook
		end
		local root = body(event.who) -- a colleague is pulled by the belt
		return if root then root.Position - UP * 0.8 else event.hook
	end, if own then event.hook else nil)
end

function GearFxStapler.Loot(event: any)
	if Fx.far(event.at) then
		return
	end
	local ends = math.max(0.2, event.stops - event.when)
	shoot(event, `Chain {event.by}`, ends, function(t)
		local u = span(t, 0, ends)
		return event.at:Lerp(event.to, u) + UP * (0.7 + 3 * u * (1 - u)) -- the same way the server moves it
	end, nil)
end

-- A monster that loses its step for a moment: the chain tugs once, and springs back.
function GearFxStapler.Snag(event: any)
	if Fx.far(event.at) then
		return
	end
	shoot(event, `Chain {event.by}`, 0.42, function(t)
		local hand = GearFxStapler.Hand(event.by) or event.at
		local low = event.at - UP * 1.4
		local way = hand - low
		return low + (if way.Magnitude > 1 then way.Unit else Vector3.zero) * 1.3 * keys(t, { TIGHT, 0, 0.26, 1, 0.36, 0.5, 0.42, 0.8 })
	end, nil)
	local cast = Fx.get(`Chain {event.by}`)
	if cast then
		task.delay(0.24, function()
			if not cast.gone then
				Fx.throw(Fx.spot(cast, CFrame.new(event.at - UP * 2.6)), "GearToner", 6, { Color = Fx.ground(event.at - UP * 2).color:Lerp(Color3.new(1, 1, 1), 0.35), EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(6, 13), SpreadAngle = Vector2.new(84, 84), Drag = 5, Lifetime = NumberRange.new(0.4, 0.7), Size = Fx.swell(0.5, 1.7, 2, 0.2) })
			end
		end)
	end
end

return GearFxStapler
