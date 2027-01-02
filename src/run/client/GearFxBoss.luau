--!strict
-- The inflatable boss, see vfx/GearBoss/BRIEF.md. He hangs on the unseen part in workspace.GearWorld, so whoever comes later sees him stand
-- there as well. Moment 0 is when he is full. How long he lasts can change, because everybody who argues with him makes it shorter. That he
-- has burst only the server says: until then he holds his breath. He is put together from seven models, and each of them swells on its own.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Client = script.Parent
local Fx = require(Client:WaitForChild("GearFx"))
local Poses = require(Client:WaitForChild("Poses"))

local GearFxBoss = {}

local V, CF, A, S, K, N = Vector3.new, CFrame.new, CFrame.Angles, NumberSequence.new, NumberSequenceKeypoint.new, NumberRange.new
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local SUIT, CREAM, ORANGE, SKIN, SAND = Color3.fromHex("4B4147"), Color3.fromHex("FFF1D2"), Color3.fromHex("E9731F"), Color3.fromHex("EBA67D"), Color3.fromHex("DCC49A")
local BEGINS = 0.95 -- seconds between the press and a full boss
local SLAPS, POPS = -0.81, -0.74
local FULL, BREATH = 1.2, 0.14 -- the last seconds in which he is too full, and the very last in which he holds his breath
local TALL = 15 -- as he was modelled
local NECK, SHOULDER, KNOT, VALVE = V(0, 11, 0), V(3.5, 9.95, -0.1), V(0, 11, -2.35), V(-4.45, 3.95, -2.78)
local LIES = 3.4 -- seconds after the bang until the last of him is gone
local span, soft, out, over, keys, roll = Fx.span, Fx.soft, Fx.out, Fx.over, Fx.keys, Fx.roll

GearFxBoss.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow
GearFxBoss.Hand = function(_: number): Vector3? -- set by GearShow
	return nil
end

type Boss = { cast: Fx.Cast, at: Vector3, face: Vector3, begins: number, stops: number, high: number, by: number, part: BasePart?, said: number, words: number, bang: { at: number, flat: boolean, wide: number }? }
local bosses: { [string]: Boss } = {}

local function key(at: Vector3): string
	return `Boss {math.round(at.X)} {math.round(at.Y)} {math.round(at.Z)}`
end

local function lying(at: Vector3, normal: Vector3): CFrame
	local right = normal:Cross(Vector3.zAxis)
	return CFrame.fromMatrix(at, if right.Magnitude > 0.05 then right.Unit else Vector3.xAxis, normal)
end

local function drop(model: Fx.Model?)
	for _, piece in if model then model.pieces else {} do
		piece.part:Destroy()
	end
end

local function puffs(cast: Fx.Cast, at: CFrame, count: number, speed: NumberRange, size: number, wide: number, flat: number)
	Fx.throw(Fx.spot(cast, at), "PaperPuff", count, { Color = SAND, EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(wide, flat), Speed = speed, Lifetime = N(0.35, 0.7), Size = Fx.swell(0.35 * size, size, 1.35 * size, 0.3), Transparency = Fx.fade(0.12, 0.45), Drag = 2 })
end

local function start(name: string, given: { at: Vector3, face: Vector3, from: number, begins: number, stops: number, high: number, by: number, part: BasePart? }): Boss
	local at, face = given.at, given.face
	local calm, heard = Fx.calm(), GearFxBoss.Sound
	local lite = calm or Fx.few(10) < 7 -- a phone
	local k = given.high / TALL
	local pace = math.max(0.2, given.begins - given.from) / BEGINS
	local hit = Fx.ray(at + UP * 2, UP * -5)
	local floor = lying((if hit then hit.Position else at) + (if hit then hit.Normal else UP) * 0.05, if hit then hit.Normal else UP)
	local stand = CFrame.lookAlong(at, face)
	local me = Players.LocalPlayer
	local mine = me ~= nil and given.by == me.UserId
	local boss: Boss = nil :: any
	local cast: Fx.Cast
	local pack: Fx.Model?
	local body: Fx.Model, head: Fx.Model, arms: { Fx.Model }, tie: Fx.Model, tape: Fx.Model, plug: Fx.Model
	local ring: BasePart, dust: Decal
	local home: Model
	local jets: { { beam: Beam, a: Attachment, b: Attachment, turn: number, high: number, when: number } } = {}
	local light: PointLight, lightAt: Attachment
	local hand: Vector3? = nil
	local fat, fed = 0, 0 -- how full he has got by arguing, and how full he wants to be
	local jolt, jolts = 99, 0 -- seconds since somebody said something to him, and who
	local lastSaid = 0
	-- After the bang
	local rags: { { model: Fx.Model, go: Vector3, turn: Vector3, size: number, lands: number, ends: CFrame? } } = {}
	local limp: Fx.Model?, lip: Fx.Model?
	local trail: ParticleEmitter?, trailAt: Attachment?
	local room = 10
	local lies = at.Y

	local function bring(model: string, size: Vector3, middle: Vector3, color: Color3): Fx.Model
		local one = Fx.model(cast, model) or Fx.plain(cast, { { "Bit", size, middle, color } }, size)
		if #one.pieces == 1 and not one.pieces[1].centre then -- a stand-in hangs round the same origin
			one.pieces[1].centre = middle
		end
		for _, piece in one.pieces do
			piece.part.CastShadow = true
			piece.part.Parent = home
		end
		Fx.hide(one)
		return one
	end

	local function build()
		home = Instance.new("Model")
		home.Name, home.Parent = "Rubber", cast.folder
		local line = Instance.new("Highlight") -- drawn in ink, and a little light of his own where no lamp reaches
		line.FillColor, line.FillTransparency, line.OutlineColor, line.OutlineTransparency = Color3.fromHex("FFC890"), 0.93, Color3.fromHex("1A1114"), 0.15
		line.DepthMode, line.Adornee, line.Parent = Enum.HighlightDepthMode.Occluded, home, home
		ring = Fx.part(cast, "Ring", V(1, 0.05, 1), Color3.new(1, 1, 1), Enum.Material.Fabric)
		ring.Transparency = 1
		dust = Fx.picture(ring, "BossRing", Enum.NormalId.Top)
		light = Fx.light(cast, Color3.fromHex("FFE0A8"), 40)
		lightAt = Fx.spot(cast, CF(at + (face * 10 + UP * 10) * k)) -- in front of him, or only the walls would see it
		light.Parent = lightAt
	end
	local function stands()
		if body then
			return
		end
		body = bring("GearBossBody", V(11, 11, 10), V(0, 5.5, 0), SUIT)
		head = bring("GearBossHead", V(4.4, 4.4, 3.8), V(0, 1.8, 0), SKIN)
		arms = { bring("GearBossArm", V(5.8, 3.2, 3.2), V(-2.1, 0, 0), SUIT), bring("GearBossArm", V(5.8, 3.2, 3.2), V(-2.1, 0, 0), SUIT) }
		tie = bring("GearBossTie", V(2, 6.5, 0.5), V(0, -3.4, -1.6), ORANGE)
		tape = bring("GearBossTape", V(1.9, 2.1, 0.2), V(-3, 6, -4.9), CREAM)
		plug = bring("GearBossPlug", V(1.4, 1.4, 1.2), V(0, 0.8, -2.3), ORANGE)
		-- Air from his seams: on both sides, at his back and under his arm
		for i = 1, if calm then 2 elseif lite then 3 else 4 do
			local a, b = Fx.spot(cast, CF(at)), Fx.spot(cast, CF(at))
			local beam = Fx.beam(cast, "BossJet", a, b, { LightInfluence = 0.15, Segments = 10 })
			beam.Enabled = false
			jets[i] = { beam = beam, a = a, b = b, turn = ({ 44, -62, -160, 128 })[i], high = ({ 7.4, 5.2, 7.8, 4.2 })[i], when = ({ -0.95, -0.72, -0.5, -0.36 })[i] }
		end
	end

	local function breaks()
		local bang = boss.bang :: any
		drop(pack)
		pack = nil
		if body then
			for _, one in { body, head, arms[1], arms[2], tie, tape } do
				drop(one)
			end
		end
		for _, jet in jets do
			jet.beam:Destroy()
		end
		table.clear(jets)
		room = 11 * math.max(0.7, k)
		for i = 0, 7 do -- how much room there is for somebody who flies about
			local way = V(math.sin(i * math.pi / 4), 0, math.cos(i * math.pi / 4))
			local wall = Fx.ray(at + UP * 4 * k, way * (room + 2))
			if wall then
				room = math.max(2, math.min(room, (wall.Position - at).Magnitude - 2.2))
			end
		end
		lies = at.Y
		for i = 1, if calm then 3 elseif lite then 4 else 7 do
			local turn = (i + 0.5 * roll(i, 3)) / (if lite then 4 else 7) * math.pi * 2
			local a, b = roll(i, cast.seed), roll(i + 9, cast.seed)
			local way = V(math.sin(turn), 0, math.cos(turn))
			local speed = math.min(bang.wide * (0.75 + 0.5 * a), room * 1.6)
			local go = way * speed + UP * (if bang.flat then 9 + 7 * b else 20 + 16 * b) * math.sqrt(k)
			local high = (3 + 7 * b) * k
			-- when it is down again: high + go.Y t - 30 t^2 = 0
			local lands = (go.Y + math.sqrt(go.Y ^ 2 + 120 * high)) / 60
			rags[i] = { model = bring("GearBossRag", V(4.2, 4.3, 0.3), Vector3.zero, SUIT), go = go, turn = V(5 + 7 * a, 4 * b, 9 * (a - 0.5)), size = (0.85 + 0.6 * a) * math.max(0.6, k), lands = lands, ends = CF(at + way * (1.5 * k + math.min(speed * lands, room)) + UP * 0.35) * A(-math.pi / 2 + 0.12, b * 6, 0) }
		end
		limp = bring("GearBossLimp", V(5.5, 5.4, 0.8), V(0, 1.7, 0), SKIN)
		lip = bring("GearBossMoustache", V(4, 0.8, 1.8), V(0, 0.4, 0), Color3.fromHex("352629"))
		if not calm then
			trailAt = Fx.spot(cast, CF(at))
			trail = Fx.emitter(trailAt :: Attachment, "BossPuff", { LightInfluence = 0.45, EmissionDirection = Enum.NormalId.Bottom, SpreadAngle = Vector2.new(16, 16), Speed = N(5, 11), Lifetime = N(0.45, 0.85), Size = Fx.swell(0.5, 1.9 * math.max(0.7, k), 0.5, 0.35), Rotation = N(0, 360), RotSpeed = N(-90, 90), Transparency = Fx.fade(0.05, 0.6) })
			;(trail :: ParticleEmitter).Rate = Fx.few(24)
		end
	end

	-- Everything until the bang. u: seconds since the press at his own pace, below 0 until he is full. s: until he is due, below 0
	local function alive(t: number, dt: number, u: number, s: number)
		if u < -0.62 then -- the pack sails over, slaps down, and its valve pops
			local one = pack
			if not one then
				one = bring("GearBossPack", V(1.1, 0.5, 0.9), Vector3.zero, SUIT)
				pack = one
				hand = GearFxBoss.Hand(given.by) or at - face * -6 + UP * 3
			end
			local v = span(u, -BEGINS, SLAPS)
			local size = (1 + 2.6 * soft(v)) * k
			local spot = (hand :: Vector3):Lerp(at + UP * 0.25 * size, v) + UP * 9 * v * (1 - v)
			local flat = keys(u, { SLAPS, 1, SLAPS + 0.025, 0.45, SLAPS + 0.07, 1.25, SLAPS + 0.11, 0.95, -0.7, 1, -0.62, 1.9 })
			Fx.set(one :: Fx.Model, CFrame.lookAlong(spot, face) * A(if calm then 0 else (1 - out(v, 2)) * 7, 0, 0), V(size * (1.5 - 0.5 * flat), size * flat, size * (1.5 - 0.5 * flat)), 0)
			return
		elseif pack then
			drop(pack)
			pack = nil
		end
		stands()
		local strain = if calm then 0.5 * soft(span(s, -FULL, -BREATH)) else span(s, -FULL, -BREATH) ^ 1.3
		local still = s >= -BREATH -- nobody breathes
		fat += (fed - fat) * (1 - math.exp(-5 * dt))
		local wobble = if calm or still then 0 else math.exp(-jolt * 3.2) * math.sin(jolt * 17)
		local breath = if calm or still then 0 else 0.012 * math.sin(t * 3.1)
		local tremor = if calm or still then 0 else strain * 0.055 * math.sin(t * 53)
		local more = 1 + fat + 0.2 * strain - (if still then 0.035 else 0)
		-- Limb by limb, each past its size and back
		local tall = if calm then soft(span(u, -0.62, -0.1)) else over(span(u, -0.66, -0.24), 2.1)
		local broad = if calm then tall else over(span(u, -0.58, -0.12), 1.7)
		tall = math.max(0.05, tall) * (1 + 0.045 * wobble + breath + 0.02 * strain)
		broad = (0.22 + 0.78 * broad) * (more - 0.055 * wobble - breath)
		local sway = if calm or still then 0 else (1 - strain) * 0.022 * math.sin(t * 1.7) + 0.05 * strain * math.sin(t * 11)
		local lean = (if calm then 0 else 0.05 * wobble) + sway
		local base = stand * A(0, 0, lean) * CF(0, 0, 0)
		local wide = V(broad * k, tall * k, broad * k * (1 + tremor))
		Fx.set(body, base, wide, 0)
		-- His head: it pops out last, nods at every word, and sinks between his shoulders as they swell
		local pops = if calm then soft(span(u, -0.3, 0)) else over(span(u, -0.27, -0.05), 2.6)
		local nods = if calm or still then 0 else keys(jolt, { 0, 0, 0.07, 0.30, 0.18, -0.16, 0.30, 0.18, 0.42, -0.05, 0.55, 0 })
		local shakes = if calm or still then 0 else (if jolts % 2 == 1 then keys(jolt, { 0, 0, 0.1, 0.38, 0.24, -0.36, 0.38, 0.28, 0.52, -0.12, 0.62, 0 }) else 0)
		local neck = base * CF(NECK * V(0, tall, 0) * k - UP * (0.85 * strain + 1.2 * fat) * k)
		Fx.set(head, neck * A(nods - 0.12 * strain, shakes, 0.5 * sway), Vector3.one * k * math.max(0.01, pops) * (1 + 0.10 * strain + 0.035 * wobble) * V(1 + 0.05 * strain, 1, 1), if pops < 0.02 then 1 else 0)
		-- His arms stand out further the fuller he is
		for i, arm in arms do
			local side = if i == 1 then -1 else 1
			local comes = if calm then soft(span(u, -0.4, -0.1)) else over(span(u, -0.42 + 0.07 * i, -0.16 + 0.07 * i), 2.4)
			local waves = if calm or still then 0 else 0.10 * math.sin(t * 2.3 + i * 2) * (1 - strain) + 0.42 * math.exp(-jolt * 4) * math.sin(jolt * 15 + i) + 0.06 * strain * math.sin(t * 47 + i)
			local up = -0.16 + 0.52 * strain + waves + (if u < 0 and not calm then keys(u, { -0.35 + 0.07 * i, 1.1, -0.1, -0.5, 0, -0.16 }) else 0)
			local root = base * CF(SHOULDER * V(side * broad * 0.97, tall, 1) * k)
			Fx.set(arm, root * (if side == 1 then A(0, math.pi, 0) else CF()) * A(0, 0, -up), V(math.max(0.01, comes), (0.4 + 0.6 * comes) * (1 + 0.14 * strain), (0.4 + 0.6 * comes) * (1 + 0.14 * strain)) * k, if comes < 0.02 then 1 else 0)
		end
		-- The tie rolls down his shirt, and flaps when he is shouted at
		local unrolls = if calm then pops else over(span(u, -0.18, 0.06), 1.8)
		local flap = if calm or still then 0 else 0.10 * math.abs(wobble) + 0.03 * strain * (1 + math.sin(t * 41))
		Fx.set(tie, base * CF(KNOT * V(1, tall, broad) * k) * A(flap, 0, 0), V(k * (0.6 + 0.4 * broad), k * tall * math.max(0.02, unrolls), k * broad), if unrolls < 0.03 then 1 else 0)
		-- The tape holds, and holds, and does not
		local off = s + 0.62
		if u < -0.1 then
			Fx.hide(tape)
		elseif off < 0 or calm then
			Fx.set(tape, base * CF(0, 0, if calm then 0 else -0.05 * strain), wide * (1 + 0.004 * strain), 0)
		else -- it curls up at one end, lets go and sails off
			local flies = base * CF(V(-3.2, 6, -5.2) * k) * CF(V(-3.4, 2.6, -5) * k * off * 1.7 - UP * 13 * off * off) * A(off * 9, off * 4, off * 6) * CF(V(3, -6, 4.9) * k)
			Fx.set(tape, flies, Vector3.one * k, if off > 0.75 then 1 else 0)
		end
		-- The plug dances in its hole, and is out
		local place = base * CF(VALVE * V(broad, tall, broad) * k)
		local way = (stand.Rotation * V(VALVE.X, 0, VALVE.Z * 1.3)).Unit
		local comes = if calm then soft(span(u, -0.5, -0.3)) else over(span(u, -0.64, -0.5), 2)
		local dances = if calm then 0 elseif still then 0.55 + 0.1 * math.sin(t * 7) else keys(u, { -0.64, 1.5, -0.5, -0.6, -0.38, 0.4, -0.25, 0 }) + 0.16 * wobble + strain * 0.5 * math.sin(t * 31)
		Fx.set(plug, CFrame.lookAlong(place.Position, way) * A(-0.35 + dances, 0.25 * dances, 0), Vector3.one * k * math.max(0.01, comes) * (if still and not calm then 1.3 else 1), 0)
		for _, jet in jets do
			local open = if calm then 0.6 * soft(span(s, jet.when, jet.when + 0.4)) else out(span(s, jet.when, jet.when + 0.12), 2)
			local blows = open > 0.02 and not (still and not calm)
			jet.beam.Enabled = blows
			if blows then
				local a = math.rad(jet.turn)
				local goes = base.Rotation * V(-math.sin(a), 0.16, -math.cos(a))
				local from = (base * CF(V(-math.sin(a) * 5.4 * broad, jet.high * tall, -math.cos(a) * 5 * broad) * k)).Position
				local long = (4.6 + 3.4 * strain) * k * open * (1 + (if calm then 0 else 0.13 * math.sin(t * 37 + jet.turn)))
				jet.a.WorldCFrame, jet.b.WorldCFrame = CF(from + goes * long), CF(from)
				jet.beam.Width0, jet.beam.Width1, jet.beam.Transparency = 3.4 * k * open, 1.3 * k * open, S(0.06)
			end
		end
		-- His shadow, and the floor that his air sweeps
		local grows = (0.45 + 0.55 * soft(span(u, -0.6, -0.1))) * (1 + 0.5 * out(span(s, -FULL, -0.2), 2))
		ring.Size = V(17.5 * k * grows * more, 0.05, 17.5 * k * grows * more)
		ring.CFrame = floor * A(0, if calm then 0 else strain * 0.35, 0)
		dust.Transparency = 1 - 0.95 * soft(span(u, -0.6, -0.2))

		for i, when in { -0.62, -0.44, -0.3, -0.16 } do -- with every limb some dust goes
			Fx.beat(cast, u, when, `swells{i}`, function()
				if i == 1 then
					heard("BoFill", at, 0.8, 70)
				end
				if not calm then
					puffs(cast, floor * CF(0, 0.6, 0) * A(0, i * 1.7, 0), 3, N(14, 26), 1.7 * k, 180, 8)
				end
			end)
		end
		Fx.beat(cast, s, -FULL, "creaks", function()
			heard("BoCreak", at, 0.9, 80)
		end)
		Fx.beat(cast, s, -0.62, "tape", function()
			heard("BoFlop", at, 0.5, 45)
		end)
		if strain > 0 and not calm and not still then -- what lies round him is blown away from his feet
			local n = math.floor((s + FULL) / 0.16)
			Fx.beat(cast, s, n * 0.16 - FULL, `sweeps{n}`, function()
				puffs(cast, floor * CF(0, 0.5, 0) * A(0, n * 2.4, 0) * CF(0, 0, -5.5 * k), 2, N(12, 20), 1.3 * k, 50, 6)
			end)
		end
		if still and (at - workspace.CurrentCamera.CFrame.Position).Magnitude < 45 then
			Fx.push(-2.5, 0)
		end
		light.Brightness, light.Enabled = (0.9 + 0.8 * strain) * Fx.dim() * soft(span(u, -0.6, 0)), not lite
	end

	-- After it. b: seconds since the bang
	local function burst(b: number, bang: { at: number, flat: boolean, wide: number })
		if not limp then
			breaks()
			lightAt.WorldCFrame = CF(at + UP * 7 * k)
			heard("BoBang", at, 1, 120)
			heard("BoRasp", at, 0.9, 90)
			if mine then
				Fx.ink(cast, at + UP * 6 * k)
			end
			local middle = CF(at + UP * (if bang.flat then 2 else 7 * k))
			if not calm then
				Fx.throw(Fx.spot(cast, middle), "BossBang", 1, { LightInfluence = 0, Speed = 0, Lifetime = N(0.24), Size = S({ K(0, 17 * k), K(0.25, 27 * k), K(1, 33 * k) }), Rotation = N(-20, 20), ZOffset = 3, Transparency = Fx.fade(0, 0.55) })
				Fx.throw(Fx.spot(cast, middle), "BossPuff", 12, { LightInfluence = 0.3, SpreadAngle = Vector2.new(180, 180), Speed = N(38 * k, 70 * k), Drag = 3.5, Lifetime = N(0.3, 0.55), Size = Fx.swell(1.5 * k, 4.2 * k, 1.5 * k, 0.3), Rotation = N(0, 360), RotSpeed = N(-200, 200), Transparency = Fx.fade(0, 0.6) })
			end
			for i = 0, 3 do
				puffs(cast, floor * CF(0, 0.7, 0) * A(0, i * math.pi / 2, 0) * CF(0, 0, -4 * k), if calm then 2 else 7, N(bang.wide * 1.6, bang.wide * 3), 3.2 * k, 46, 9)
			end
		end
		-- The ring of air and dust
		local runs = if calm then soft(b / 0.6) else out(b / 0.42, 2.4)
		local wide = (17 * k + (bang.wide * 2.5 - 17 * k) * runs)
		ring.Size, ring.CFrame = V(wide, 0.05, wide), floor * A(0, 0.35 + 0.5 * runs, 0)
		dust.Transparency = 1 - 0.95 * (1 - soft(span(b, 0.3, 1.1)))
		Fx.knock(light, b, { 0, 4, 0.05, 2.4, 0.1, 1.3, 0.2, 0.5, 0.32, 0 })
		-- Seven rags of him
		for _, rag in rags do
			local goes = 1 - soft(span(b, 2 + 0.5 * roll(rag.lands * 10, 1), 2.7 + 0.5 * roll(rag.lands * 10, 1)))
			local unfolds = if calm then 1 else keys(b, { 0, 1.9, 0.07, 1.3, 0.16, 0.9, 0.26, 1 })
			local place
			if b < rag.lands then
				local spot = at + UP * 5 * k + rag.go * b - UP * 30 * b * b
				local there = (rag.ends :: CFrame).Position
				local v = b / rag.lands
				place = CF(V(at.X + (there.X - at.X) * out(v, 1.4), math.max(spot.Y, lies + 0.3), at.Z + (there.Z - at.Z) * out(v, 1.4))) * A(rag.turn.X * b * 1.6, rag.turn.Y, rag.turn.Z * b * 1.3)
				place = place:Lerp(CF(place.Position) * (rag.ends :: CFrame).Rotation, soft(span(v, 0.75, 1)))
			else -- and one last ripple when it is down
				place = (rag.ends :: CFrame) * A(0, 0, if calm then 0 else 0.25 * math.exp(-(b - rag.lands) * 7) * math.sin((b - rag.lands) * 30))
			end
			Fx.set(rag.model, place, Vector3.one * rag.size * math.max(0.01, goes) * unfolds, if goes < 0.03 then 1 else 0)
		end
		if not plug then -- who came too late to see him
		elseif not calm and b < 1.5 then -- and the plug flies like a cork
			local x = stand * V(VALVE.X * 1.2 * k, 0, VALVE.Z * 1.6 * k)
			local go = ((x - at) * FLAT).Unit
			local high = math.max(at.Y + 0.4, at.Y + 4 * k + 34 * b - 55 * b * b)
			Fx.set(plug, CF(x + go * math.min(room * 0.8, 15 * b) + UP * (high - x.Y)) * A(b * 17, b * 5, b * 11), Vector3.one * k * (1 - soft(span(b, 1.2, 1.5))), if b > 1.47 then 1 else 0)
		else
			Fx.hide(plug)
		end
		-- The longest raspberry in the history of the company: his head and one sleeve, once round the room and up and down
		local v = span(b, 0.04, 1.62)
		local flown = limp :: Fx.Model
		local function way(x: number): Vector3
			local w = 15.5 * x ^ 0.85 + cast.seed
			local r = room * math.sin(math.pi * math.min(1, x * 1.08)) ^ 0.8 * (0.75 + 0.25 * math.sin(x * 23))
			local high = (8 * k) * (1 - x) ^ 1.1 + 4.5 * k * math.sin(x * 15) * (1 - x) + 0.6
			return at + V(math.sin(w) * r, math.max(0.5, high), math.cos(w) * r)
		end
		if calm then
			Fx.set(flown, CFrame.lookAlong(at + UP * math.max(0.45, 8 * k * (1 - soft(b / 0.9))), if b < 0.9 then face else UP), Vector3.one * k, if b > 2.4 then 1 else 0)
		elseif v < 1 then
			local spot, next_ = way(v), way(math.min(1, v + 0.012))
			local go = next_ - spot
			go = if go.Magnitude > 0.01 then go.Unit else UP
			local x = go:Cross(UP)
			x = if x.Magnitude > 0.05 then x.Unit else Vector3.xAxis
			local flaps = math.sin(b * 55)
			Fx.set(flown, CFrame.fromMatrix(spot, x, go) * A(0, b * 9, 0.25 * flaps), V(1 + 0.16 * flaps, 1.12 - 0.12 * flaps, 1) * k * 1.15, 0)
			if trailAt then
				trailAt.WorldCFrame = CFrame.fromMatrix(spot - go * 1.5 * k, x, go)
			end
		else -- flop
			local down = b - 1.62
			local goes = 1 - soft(span(down, 1, 1.4))
			local flat = keys(down, { 0, 1.5, 0.06, 0.8, 0.16, 1.1, 0.26, 1 })
			local spot = way(1)
			Fx.set(flown, CFrame.fromMatrix(V(spot.X, lies + 0.35, spot.Z), face:Cross(UP), face * -1) * A(0, 0, 0), V(flat, flat, 1) * k * 1.15 * math.max(0.01, goes), if goes < 0.03 then 1 else 0)
		end
		if trail then
			trail.Enabled = v > 0 and v < 0.97
		end
		Fx.beat(cast, b, 1.62, "flop", function()
			heard("BoFlop", way(1), 0.6, 50)
			if not calm then
				puffs(cast, CF(way(1)), 5, N(6, 12), 1.3 * k, 180, 8)
			end
		end)
		-- And the last rag, with the moustache on it
		local falls = span(b, 0.35, 2.2)
		local goes = 1 - soft(span(b, LIES - 0.45, LIES - 0.1))
		local swings = if calm then 0 else math.sin(b * 4.6) * (1 - falls ^ 3)
		local right = stand.RightVector
		local there = at + face * 3.2 * k + right * swings * 2.2 * k + UP * (11 * k * (1 - falls) + 0.15 + 0.5 * math.abs(swings) * (1 - falls))
		if b < 0.12 or goes < 0.03 then
			Fx.hide(lip :: Fx.Model)
		else
			Fx.set(lip :: Fx.Model, CFrame.lookAlong(there, face) * A(0.12 * swings - (if calm then 0.3 else 0.3 + 0.9 * (1 - falls ^ 4)), 0.3 * swings, -0.45 * swings), Vector3.one * math.max(0.75, 0.95 * k) * goes * (if calm then 1 else over(span(b, 0.12, 0.35), 2)), 0)
		end
		if b < 0.6 and not calm and (at - workspace.CurrentCamera.CFrame.Position).Magnitude < 60 then
			Fx.push(keys(b, { 0, 6, 0.1, 3.5, 0.55, 0 }), keys(b, { 0, 0.5, 0.08, 0, 0.14, 0.22, 0.24, 0 }))
		end
	end

	cast = Fx.start(name, given.begins, given.stops - given.begins + 2, function(t, dt)
		if not home then
			build()
		end
		jolt += dt
		if boss.said > lastSaid then
			lastSaid, jolt, jolts = boss.said, 0, jolts + 1
			fed = math.min(0.16, fed + 0.02)
		end
		local bang = boss.bang
		if bang then
			burst(t - bang.at, bang)
			return
		end
		local u = if t < 0 then t / pace else t
		Fx.beat(cast, u, SLAPS, "slap", function()
			heard("BoSlap", at, 0.7, 55)
			if not calm then
				puffs(cast, floor * CF(0, 0.3, 0), 5, N(7, 13), 1.2 * k, 180, 8)
			end
		end)
		alive(t, dt, u, t - (boss.stops - boss.begins))
	end)
	boss = { cast = cast, at = at, face = face, begins = given.begins, stops = given.stops, high = given.high, by = given.by, part = given.part, said = 0, words = 0, bang = nil }
	bosses[name] = boss
	table.insert(cast.undo, function()
		if bosses[name] == boss then
			bosses[name] = nil
		end
	end)
	return boss
end

function GearFxBoss.Cast(event: any)
	local at = event.at :: Vector3
	if Fx.far(at) or bosses[key(at)] then
		return
	end
	start(key(at), { at = at, face = event.face or Vector3.zAxis, from = event.from or event.when - BEGINS, begins = event.when, stops = event.stops or event.when + 7, high = event.high or TALL, by = event.by })
end

local finished: { [BasePart]: boolean } = setmetatable({}, { __mode = "k" }) :: any
function GearFxBoss.Watch(clock: number)
	local world = workspace:FindFirstChild("GearWorld")
	for name, boss in bosses do
		local part = boss.part
		if part and not part.Parent and not boss.bang then
			boss.part = nil
			task.delay(0.4, function() -- the word that he has burst may come a moment after the part is gone
				if bosses[name] == boss and not boss.bang then
					Fx.stop(name)
				end
			end)
		end
	end
	for _, part in if world then world:GetChildren() else {} do
		local till = part:GetAttribute("Until") :: number?
		if part.Name == "Boss" and till and not finished[part :: BasePart] then
			local at = (part :: BasePart).CFrame
			local boss = bosses[key(at.Position)]
			if boss then
				boss.part = part :: BasePart
				if not boss.bang and boss.stops ~= till then
					boss.stops = till
					boss.cast.ends = till - boss.begins + 2
				end
			elseif till > clock and not Fx.far(at.Position) then
				start(key(at.Position), { at = at.Position, face = at.LookVector, from = part:GetAttribute("From") or clock, begins = part:GetAttribute("Begins") or clock, stops = till, high = part:GetAttribute("High") or TALL, by = part:GetAttribute("By") or 0, part = part :: BasePart })
			end
		end
	end
end

function GearFxBoss.Bang(event: any)
	local boss = bosses[key(event.at)]
	if not boss then -- for somebody who has only just come near
		if Fx.far(event.at) then
			return
		end
		boss = start(key(event.at), { at = event.at, face = event.face or Vector3.zAxis, from = event.when - 2, begins = event.when - 1, stops = event.when, high = event.high or TALL, by = event.by, part = nil })
	end
	if boss.bang then
		return
	end
	if boss.part then
		finished[boss.part] = true
	end
	local t = workspace:GetServerTimeNow() - boss.begins -- from when the word arrives, or the best frame of it would be missing
	boss.bang = { at = t, flat = event.flat == true, wide = event.wide or 16 }
	boss.cast.ends = t + LIES
end

function GearFxBoss.Off(event: any)
	Fx.stop(key(event.at))
end

-- A monster that tells him what it thinks: it leans over, hops with every word, and the words fly to him ----------------------------------------

type Talk = { when: number, cast: Fx.Cast }
local talks: { [Model]: Talk } = {}
function GearFxBoss.Argue(event: any)
	local body = event.body :: Model?
	local root = body and body.Parent and (body.PrimaryPart or body:FindFirstChildWhichIsA("BasePart")) :: BasePart?
	local boss = bosses[key(event.at)]
	if boss then
		boss.words += 1
		boss.said = boss.words
	end
	if not body or not root or Fx.far(event.at) then
		return
	end
	local calm = Fx.calm()
	local talk = talks[body]
	local toward = (event.at - root.Position) * FLAT
	local way = if toward.Magnitude > 0.1 then toward.Unit else Vector3.zAxis
	if not talk then
		local new: Talk = { when = event.when, cast = nil :: any }
		new.cast = Fx.start(`Argue {Fx.id(body)}`, event.when, 1.2, function()
			if not body.Parent then
				Fx.stop(new.cast.name)
				return
			end
			local t = workspace:GetServerTimeNow() - new.when
			if calm then
				return
			end
			-- Down, up on its toes with the word, and three little hops of temper
			local hop = keys(t, { 0, 0, 0.06, -0.1, 0.14, 1, 0.24, 0, 0.32, 0.45, 0.4, 0, 0.47, 0.25, 0.54, 0 })
			local lean = keys(t, { 0, 0, 0.06, -0.14, 0.15, 0.30, 0.45, 0.20, 0.8, 0 })
			local axis = UP:Cross(way)
			Fx.Tugs[body] = CF(UP * math.max(0, hop) * math.clamp(root.Size.Y * 0.09, 0.3, 1)) * CFrame.fromAxisAngle(axis.Unit, lean) * CFrame.fromAxisAngle(way, 0.1 * math.sin(t * 21) * math.exp(-t * 3))
		end)
		talks[body] = new
		talk = new
		table.insert(new.cast.undo, function()
			talks[body] = nil
			Fx.Tugs[body] = nil
		end)
	end
	talk.when = event.when
	talk.cast.ends = event.when - talk.cast.when + 1.1
	local size = math.clamp(root.Size.Y * 0.42, 2.2, 5)
	local mouth = root.Position + UP * root.Size.Y * 0.42 + way * (root.Size.Z * 0.4 + 0.5)
	GearFxBoss.Sound("BoTalk", mouth, 0.4, 45)
	Fx.throw(Fx.spot(talk.cast, CFrame.lookAlong(mouth, (way * 0.7 + UP * 0.9).Unit)), "BossWords", 1, { LightInfluence = 0.1, EmissionDirection = Enum.NormalId.Front, Speed = N(5, 6), Drag = 2, Lifetime = N(0.85), Rotation = N(-9, 9), ZOffset = 2, Transparency = Fx.fade(0, 0.8),
		Size = if calm then S(size) else S({ K(0, 0.2), K(0.1, size * 1.25), K(0.18, size * 0.93), K(0.26, size), K(0.85, size), K(1, size * 0.3) }) })
end

-- Somebody who is thrown through the air by wind, and quite pleased about it. Also for the letter opener ---------------------------------------
local TOSSED = {
	Root = CF(0, 0.2, 0) * A(0.55, 0, 0.2), Waist = A(-0.3, 0, 0), Neck = A(0.35, 0, 0), LeftHip = A(0.9, 0, -0.45), RightHip = A(0.35, 0, 0.5), LeftKnee = A(-0.9, 0, 0), RightKnee = A(-0.35, 0, 0),
	LeftShoulder = A(2.7, 0, -0.75), RightShoulder = A(2.3, 0, 0.95), LeftElbow = A(0.4, 0, 0), RightElbow = A(0.8, 0, 0), LeftAnkle = A(-0.4, 0, 0), RightAnkle = A(-0.5, 0, 0),
} :: Poses.Pose
function GearFxBoss.Bounce(event: any)
	local player = if event.who then Players:GetPlayerByUserId(event.who) else nil
	if not player or Fx.far(event.at) then
		return
	end
	local cast = Fx.start(`Tossed {event.who}`, workspace:GetServerTimeNow(), 1.1, function() end)
	Fx.throw(Fx.spot(cast, CF(event.at - UP * 2)), "PaperPuff", 4, { Color = SAND, EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(70, 70), Speed = N(6, 13), Lifetime = N(0.3, 0.5), Size = Fx.swell(0.5, 1.5, 1.9, 0.3), Transparency = Fx.fade(0.15, 0.45) })
	if Fx.calm() then
		return
	end
	local link = RunService.Stepped:Connect(function()
		local character = player.Character
		if character and character.Parent and not Fx.own(player) then
			local share = keys(workspace:GetServerTimeNow() - cast.when, { 0, 0, 0.08, 1, 0.7, 1, 1.05, 0 })
			if share > 0.02 then
				Poses.apply(character, TOSSED, share)
			end
		end
	end)
	table.insert(cast.undo, function()
		link:Disconnect()
	end)
end

return GearFxBoss
