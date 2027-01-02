--!strict
-- The firm handshake, see vfx/GearShake/BRIEF.md. Moment 0 is the punch. The gust runs away from the fist, and everything else happens when its
-- front gets there. How far it gets the server says with Punch, until then it is drawn as if nothing were in its way.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Client = script.Parent
local Film = require(Client:WaitForChild("GearFilm"))
local Fx = require(Client:WaitForChild("GearFx"))
local Hands = require(Client:WaitForChild("Controllers"):WaitForChild("HandsController"))
local Poses = require(Client:WaitForChild("Poses"))
local Shock = require(Client:WaitForChild("GearFxShock"))

local GearFxShake = {}

local V, CF, A, N = Vector3.new, CFrame.new, CFrame.Angles, NumberRange.new
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local WHITE, IVORY, GOLD, CLOTH = Color3.new(1, 1, 1), Color3.fromHex("FFF6E2"), Color3.fromHex("FFE2A0"), Color3.fromHex("EFE2C8")
local BEGINS = 0.95 -- seconds from the press to the punch, which all times before it are made for
local STILL = -0.22 -- no sound and no movement any more
local RUNS = 0.42 -- seconds until the front is at the end
local STARTS = 5 -- studs in front of the body where the ground opens
local SINKS, ENDS = 5, 6.6
local BACK = 0.95 -- the film is over
local OPENS = 0.5 -- the sky, seconds after the punch
local span, soft, out, over, keys, roll = Fx.span, Fx.soft, Fx.out, Fx.over, Fx.keys, Fx.roll

local ROLLS = { -- the left hand pulls up the right sleeve
	Root = CF(0, -0.1, 0) * A(0, -0.35, 0), Waist = A(-0.05, -0.2, 0), Neck = A(-0.3, -0.15, 0),
	LeftHip = A(0.15, 0, -0.14), RightHip = A(-0.1, 0, 0.16), LeftKnee = A(-0.2, 0, 0), RightKnee = A(-0.15, 0, 0), LeftAnkle = A(0.05, 0, 0.1), RightAnkle = A(0.2, 0, -0.1),
	LeftShoulder = A(0.9, 0, 0.75), RightShoulder = A(1.05, 0, -0.15), LeftElbow = A(1.15, 0, 0), RightElbow = A(0.75, 0, 0),
} :: Poses.Pose
local DRAWS = { -- low, sideways, the fist far back
	Root = CF(0, -0.75, 0.25) * A(0.05, -0.95, 0), Waist = A(-0.05, -0.35, 0), Neck = A(0, 1.05, 0),
	LeftHip = A(0.95, 0, -0.42), RightHip = A(0.15, 0, 0.55), LeftKnee = A(-1.15, 0, 0), RightKnee = A(-0.75, 0, 0), LeftAnkle = A(0.25, 0, 0.35), RightAnkle = A(0.55, 0, -0.45),
	LeftShoulder = A(1.35, 0, 0.5), RightShoulder = A(-0.75, 0, 0.35), LeftElbow = A(0.35, 0, 0), RightElbow = A(1.95, 0, 0),
} :: Poses.Pose
local HITS = { -- one straight line from the back foot to the fist
	Root = CF(0, -0.85, -0.7) * A(-0.08, 0.75, 0), Waist = A(-0.05, 0.4, 0), Neck = A(0.05, -1.05, 0),
	LeftHip = A(1.25, 0, -0.3), RightHip = A(-0.45, 0, 0.5), LeftKnee = A(-1.35, 0, 0), RightKnee = A(-0.12, 0, 0), LeftAnkle = A(0.1, 0, 0.25), RightAnkle = A(0.55, 0, -0.4),
	LeftShoulder = A(-0.65, 0, -0.3), RightShoulder = A(1.6, 0, 0.95), LeftElbow = A(1.5, 0, 0), RightElbow = A(0.02, 0, 0),
} :: Poses.Pose

GearFxShake.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow

type Punch = { cast: Fx.Cast, ends: number, hit: Model? }
local punches: { [string]: Punch } = {}

-- Your own arms in the first person, for everybody whose film is off.
local function fist(begins: number, pace: number)
	Hands.Sign = function()
		local p = workspace:GetServerTimeNow() - begins
		p = if p < 0 then p / pace else p
		if p < -BEGINS or p > 1.5 then
			return nil
		end
		if p < -0.5 then
			local up = soft(span(p, -BEGINS, -0.75))
			return { V(0.75, -2 + 1.1 * up, -2.3), V(-0.55, 0.5, -0.7), V(-0.4, 1, 0) }, { V(0.2 + 0.45 * span(p, -0.75, -0.55), -2.1 + 0.95 * up - 0.2 * span(p, -0.75, -0.55), -2.2), V(0.75, 0.3, -0.5), V(0, 1, 0) }
		end
		local back = soft(span(p, -0.5, STILL))
		local hit = if p < 0 then 0 else out(span(p, 0, 0.045), 2)
		local down = soft(span(p, 1, 1.5))
		return { V(0.75 + 0.35 * back * (1 - hit) - 0.5 * hit, -0.95 - 0.35 * back * (1 - hit) + 0.4 * hit - 1.6 * down, -2.3 + 0.8 * back * (1 - hit) - 1.5 * hit), V(-0.12, 0.16, -1), V(-0.35, 1, 0) }, nil
	end
end

local function track(from: Vector3, face: Vector3, far: number): Vector3 -- the ground under the gust
	local at = from + face * far
	local hit = Fx.ray(at + UP * 7, UP * -22)
	return if hit then hit.Position else at - UP * 3
end

-- The hole in the clouds over the end of the tunnel, only where there is a sky. Gives back how to draw it.
local function sky(cast: Fx.Cast, at: Vector3, face: Vector3, lite: boolean): ((number) -> ())?
	if Fx.ray(at + UP * 2, UP * 120) then
		return nil
	end
	local middle = at + face * 40 + UP * 62
	local lies = CFrame.lookAlong(middle, face) * A(-0.62, 0, 0) -- it leans towards whoever punched
	local parts, shafts = {}, {}
	for i = 1, if lite then 3 else 6 do
		parts[i] = Shock.bring(cast, "GearShakeCloud", V(16, 4, 8), WHITE)
	end
	for i = 1, if lite then 3 else 6 do
		local turn = i * 2.4
		local top = Fx.spot(cast, lies * CF(math.sin(turn) * 9, 0, math.cos(turn) * 9))
		local foot = Fx.spot(cast, CF(at + V(math.sin(turn), 0, math.cos(turn)) * (4 + 2 * (i % 3))))
		local beam = Fx.beam(cast, "GearJet", top, foot, { Width0 = 5, Width1 = 11 + 2 * (i % 3), LightEmission = 0.7, LightInfluence = 0, Color = ColorSequence.new(GOLD), FaceCamera = true, Segments = 1 })
		beam.Texture = ""
		shafts[i] = beam
	end
	return function(u) -- seconds since it opened
		local opens = over(span(u, 0, 0.35), 1.2)
		local goes = soft(span(u, 3.9, 5))
		for i, part in parts do
			if u < 0 then
				Fx.hide(part)
			else
				local size = 3.1 * (0.35 + 0.65 * opens + 0.12 * goes)
				Fx.set(part, lies * A(0, i * math.pi * 2 / #parts + u * 0.03, 0) * (if #parts == 3 then CF(0, 0, 0) else CFrame.identity), V(size, 3.1 * (0.5 + 0.5 * opens), size), math.max(1 - span(u, 0, 0.12), goes))
			end
		end
		for i, beam in shafts do
			local clear = 1 - 0.42 * soft(span(u, 0.1 + 0.03 * i, 0.4 + 0.03 * i)) * (1 - goes) * (0.85 + 0.15 * math.sin(u * 2 + i))
			beam.Enabled = u > 0.1 and clear < 0.995
			beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, math.min(1, clear - 0.1)), NumberSequenceKeypoint.new(0.6, clear), NumberSequenceKeypoint.new(1, 1) })
		end
	end
end

local function key(by: number): string
	return `Shake {by}`
end

function GearFxShake.Cast(event: any)
	if Fx.far(event.at) then
		return
	end
	local calm, heard = Fx.calm(), GearFxShake.Sound
	local lite = calm or Fx.few(10) < 7 -- a phone
	local name, by, me = key(event.by), Players:GetPlayerByUserId(event.by), Players.LocalPlayer
	local mine = me ~= nil and event.by == me.UserId
	local pace = math.max(0.3, event.when - (event.from or event.when - BEGINS)) / BEGINS
	local face, wide, long = event.face :: Vector3, event.wide :: number, event.long :: number
	local side = face:Cross(UP)
	local at = event.at :: Vector3
	local now: Punch
	local cast: Fx.Cast
	local built, shown = false, false
	local nose: Fx.Model, streaks: { Fx.Model }, rings: { { model: Fx.Model, far: number, size: number, high: number } } = nil :: any, {}, {}
	local trough: { { model: Fx.Model, at: CFrame, far: number } } = {}
	local plates: { { plate: Shock.Plate, far: number } } = {}
	local puffs: { { at: Vector3, far: number, done: boolean, tint: Color3 } } = {}
	local pulls: Fx.Model?
	local opened: ((number) -> ())? = nil
	local looked = false
	local cuff: Fx.Model?, rags: { Fx.Model } = nil, {}
	local light: PointLight, lamp: Attachment, tint: Color3
	local lens: Film.Side?

	local function build()
		built = true
		tint = Shock.floor(track(at, face, 12), 8)
		nose = Shock.bring(cast, "GearShakeNose", V(20, 20, 13), IVORY)
		if not calm then
			pulls = Shock.bring(cast, "GearShakeNose", V(20, 20, 13), IVORY)
		end
		for i = 1, if calm then 1 elseif lite then 2 else 4 do
			streaks[i] = Shock.bring(cast, "GearShakeStreaks", V(14, 14, 15), IVORY)
		end
		for i, row in if calm then { { 0.3, 0.8 } } elseif lite then { { 0.14, 0.72 }, { 0.5, 1.05 } } else { { 0.07, 0.62 }, { 0.22, 1.12 }, { 0.42, 0.92 }, { 0.66, 1.15 }, { 0.9, 0.85 } } do
			rings[i] = { model = Shock.bring(cast, "GearShockWind", V(20, 20, 4), IVORY), far = row[1] * long, size = row[2] * wide / 20, high = 4.2 }
		end
		light, lamp = Fx.light(cast, IVORY, 44), Fx.spot(cast, CF(at))
		light.Parent = lamp
		if not calm then
			cuff = Shock.bring(cast, "GearShakeCuff", V(1.4, 1.4, 1.4), CLOTH)
			for i = 1, if lite then 3 else 7 do
				rags[i] = Shock.bring(cast, "GearShakeRag", V(0.6, 0.4, 1.6), CLOTH)
			end
		end
	end

	-- The ground along the whole way, once the way is known. Nothing of it is seen before the front has passed.
	local function plough()
		local step, from = 9.4, at
		for far = STARTS + step / 2, math.max(STARTS + step, now.ends) - step * 0.3, step do
			local a, b = track(from, face, far - step / 2), track(from, face, far + step / 2)
			local way = if (b - a).Magnitude > 1 and math.abs(b.Y - a.Y) < 6 then (b - a).Unit else face
			tint = Shock.floor((a + b) / 2, 5)
			local model = Shock.bring(cast, "GearShakeTrough", V(14, 2, 10), tint, tint)
			table.insert(trough, { model = model, at = CFrame.lookAlong((a + b) / 2, way), far = far })
		end
		local gap, i = if calm then 14 elseif lite then 9 else 4.7, 0
		for far = STARTS, now.ends, gap do
			for _, hand in { -1, 1 } do
				i += 1
				local off = wide * (0.40 + 0.06 * roll(cast.seed, i + 200))
				local away = (side * hand + face * 0.35).Unit
				local size = 1.05 + 0.75 * roll(cast.seed, i + 240) * (if i % 5 == 0 then 1.5 else 1)
				local spot = track(from, face, far + gap * 0.5 * roll(cast.seed, i + 280)) + side * hand * off
				local floor = Fx.ground(spot + UP).color -- a road has other plates than its pavement
				table.insert(plates, { plate = Shock.plate(cast, spot, away, size, 0, i, floor), far = far })
				table.insert(puffs, { at = spot, far = far, done = false, tint = floor })
			end
		end
	end

	-- The film: the sleeve, the fist, and then over the shoulder along the whole tunnel
	local function shoot(p: number, root: BasePart)
		if not shown then
			shown = true
			if p > -BEGINS * 0.6 or not Film.begin(name) then
				return
			end
		end
		if not Film.on(name) then
			return
		elseif p >= BACK - 0.3 then
			Film.home()
			return
		end
		Film.body(true)
		local here = root.Position
		if p < -0.42 then
			local one = lens or Film.side(here + UP * 0.6, face, 6.5, 0.4, { -0.75, 0.75, -1.3, 1.3, -2, 2, 0 })
			lens = one
			local near = one.far * (1 - 0.1 * soft(span(p, -BEGINS, -0.42)))
			Film.to(here + one.way * near + UP * 0.9, here + UP * 0.55, 46)
			return
		end
		local held = soft(span(p, -0.42, STILL))
		local kick = keys(p, { 0, 0, 0.05, 1, 0.5, 0.35, BACK, 0 })
		local behind = math.min(6.5 + 2 * kick, (function()
			local wall = Fx.ray(here + UP * 2.2, (-face * 9 - side * 3.2))
			return if wall then math.max(2.4, wall.Distance - 1) else 20
		end)())
		local from = here - face * behind - side * (3.1 - 0.6 * held) + UP * (1.6 + 0.9 * kick)
		local shake = if p > 0 then (V(roll(1, math.floor(p * 30)), roll(2, math.floor(p * 30)), 0) - V(0.5, 0.5, 0)) * 0.5 * (1 - span(p, 0, 0.4)) else Vector3.zero
		Film.to(from + shake, here + face * 22 + UP * (2.6 + 2.4 * kick), 60 - 8 * held * (if p < 0 then 1 else 0) + 20 * kick)
	end

	cast = Fx.start(name, event.when, ENDS, function(t)
		local p = if t < 0 then t / pace else t
		local character = by and by.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not built then
			build()
		end
		if p < 0 and root then
			at = root.Position
		end
		if mine and not calm and pace > 0.6 and root and p < BACK then
			shoot(p, root)
		else
			Film.cut(name)
		end
		local arm = character and (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")) :: BasePart?
		local hand = if arm then arm.Position else at + face * 2

		Fx.beat(cast, p, -0.85, "roll", function()
			heard("SkRoll", at, 0.6, 60)
		end)
		Fx.beat(cast, p, -0.48, "pull", function()
			heard("SkPull", at, 0.6, 80)
		end)
		-- Air gathers at the fist and stands still
		if pulls then
			local comes = span(p, -0.48, STILL)
			Fx.set(pulls, CFrame.lookAlong(hand, face) * A(0, 0, -comes * 5), Vector3.one * (0.5 - 0.42 * soft(comes)), if p < -0.48 or p >= 0 then 1 else 0.75 - 0.4 * comes)
		end
		if cuff then
			local upper = character and character:FindFirstChild("RightLowerArm") :: BasePart?
			local own = mine and not Film.on(name)
			if upper and p >= 0 and p < ENDS - 0.2 and not own then
				Fx.set(cuff, upper.CFrame * CF(0, upper.Size.Y * 0.35, 0), V(upper.Size.X / 1.14, 1, upper.Size.Z / 1.14), 0)
			else
				Fx.hide(cuff)
			end
			for i, rag in rags do
				local u = p - 0.01 * i
				if u > 0 and u < 2.2 then
					local dir = (side * (roll(cast.seed, i) - 0.5) * 2.2 + UP * (0.5 + roll(cast.seed, i + 9)) - face * (0.2 + 0.8 * roll(cast.seed, i + 18))).Unit
					local gone = at + face * 1.5 + UP * 0.8 + dir * 9 * (1 - math.exp(-2.6 * u)) - UP * 2.6 * u * u
					Fx.set(rag, CF(gone) * A(u * (5 + i), u * 4 + i, u * 3), Vector3.one * (0.6 + 0.5 * roll(cast.seed, i + 27)), soft(span(u, 1.5, 2.2)))
				else
					Fx.hide(rag)
				end
			end
		end
		if p < 0 then
			if mine and not calm and not Film.on(name) then
				Fx.push(keys(p, { -0.5, 0, STILL, -5, 0, -5 }), 0)
			end
			return
		end

		Fx.beat(cast, p, 0, "hit", function()
			heard("SkHit", at, 1, 200)
			heard("SkTunnel", at, 0.8, 200)
			Fx.throw(Fx.spot(cast, CFrame.lookAlong(hand, face)), "HugeDust", 5, { Color = WHITE, EmissionDirection = Enum.NormalId.Front, Speed = N(30, 70), SpreadAngle = Vector2.new(24, 24), Drag = 4, Lifetime = N(0.4, 0.7), Size = Fx.swell(0.8, 2.4, 3, 0.3) })
		end)
		if not now then
			return
		end
		local ends = now.ends
		local front = math.min(ends, long * p / RUNS)
		local arrives = ends / long * RUNS
		Fx.beat(cast, p, 0.03, "plough", function()
			plough()
			heard("SkPlough", at + face * ends * 0.4, 0.8, 140)
		end)

		-- The nose of the gust: it has the shape of what runs away from the fist
		local girth = wide / 20 * 1.05
		if front < ends then
			local grows = soft(span(p, 0, 0.12))
			local lies = CFrame.lookAlong(at + face * front + UP * (1 - grows) * 0.5, face) * A(0, 0, p * 14)
			Fx.set(nose, lies, V(girth * (0.25 + 0.75 * grows), girth * (0.25 + 0.75 * grows), 0.7 + 0.5 * grows), 0.05)
		else -- it opens at the end
			local u = span(p, arrives, arrives + 0.3)
			Fx.set(nose, CFrame.lookAlong(at + face * ends + UP * 1.5, face) * A(0, 0, p * 14), V(girth * (1 + 1.1 * out(u, 2)), girth * (1 + 1.1 * out(u, 2)), 1.2 * (1 - 0.7 * u)), if u >= 1 then 1 else soft(u))
		end
		for i, one in streaks do -- they run past, again and again
			local cycle = (p * 2.6 + i / #streaks) % 1
			local far = math.min(front, cycle * ends)
			local thin = math.max(0.15 + 0.85 * soft(span(p, 0.5, 1.25)), 1 - math.sin(cycle * math.pi))
			Fx.set(one, CFrame.lookAlong(at + face * far + UP * 1.5, face) * A(0, 0, i * 1.7 + p * 3), V(wide / 14, wide / 14, 1.9), if p > 1.25 or far < 4 then 1 else thin)
		end
		for i, one in rings do
			local born = one.far / long * RUNS
			local u = p - born
			if u < 0 or one.far > ends or u > 1.5 then
				Fx.hide(one.model)
			else
				local grows = if calm then 1 else 0.3 + 0.7 * over(span(u, 0, 0.16), 1.7) + 0.16 * span(u, 0.3, 1.5)
				local tilt = A(0.12 * math.sin(i * 2.3), 0.16 * math.cos(i * 1.9), 0)
				Fx.set(one.model, CFrame.lookAlong(at + face * (one.far + 3 * out(span(u, 0, 1.5), 2)) + UP * (one.high - 2.2), face) * tilt * A(0, 0, -(u * 2.4 + i)), V(one.size * grows, one.size * grows, one.size * (1.25 - 0.5 * span(u, 0.5, 1.5))), soft(span(u, 0.7, 1.5)))
			end
		end

		for _, one in trough do
			local u = p - one.far / long * RUNS
			if u <= 0 or p > SINKS + 1 then
				Fx.hide(one.model)
			else
				local up = (if calm then soft(span(u, 0, 0.25)) else over(span(u, 0, 0.14), 1.6)) * (1 - soft(span(p, SINKS, SINKS + 0.9)))
				Fx.set(one.model, one.at * CF(0, 0.75 * up - 0.72, 0), V(wide / 14.4, 0.3 + 0.75 * up, 1.02), 0)
			end
		end
		for _, one in plates do
			Shock.stand({ one.plate }, p - one.far / long * RUNS, SINKS - 0.2, calm)
		end
		for i, one in puffs do
			if not one.done and p > one.far / long * RUNS then
				one.done = true
				if not (lite and i % 2 == 0) then
					local away = (one.at - at - face * (one.at - at):Dot(face)) * FLAT
					local spot = CFrame.lookAlong(one.at + UP, ((if away.Magnitude > 0.1 then away.Unit else side) + UP * 0.35 + face * 0.3).Unit)
					Shock.burst(cast, spot, one.tint, 1, 2.6)
				end
			end
		end

		-- And at its end the clouds are gone
		if p > OPENS and not calm then
			if not looked then
				looked = true
				opened = sky(cast, track(at, face, ends), face, lite)
				if opened then
					heard("SkSky", at, 0.5, 200)
				end
			end
			if opened then
				opened(p - OPENS)
			end
		end
		lamp.WorldCFrame = CF(at + face * math.min(front, 14) + UP * 2)
		Fx.knock(light, p, { 0, 3, 0.06, 2, 0.3, 1, 0.5, 0 })
		if mine and not calm and not Film.on(name) then
			Fx.push(keys(p, { 0, -5, 0.05, 6, 0.5, 0 }), keys(p, { 0, 0, 0.05, 0.4, 0.4, 0 }))
		end
	end)
	now = { cast = cast, ends = long, hit = nil }
	punches[name] = now
	local poses = RunService.Stepped:Connect(function()
		local p = cast.last / (if cast.last < 0 then pace else 1)
		local character = by and by.Character
		if not character or p < -BEGINS or p > 1.5 then
			return
		elseif p < -0.48 then
			Poses.apply(character, ROLLS, soft(span(p, -BEGINS, -0.75)))
		elseif p < 0 then
			Poses.apply(character, DRAWS, soft(span(p, -0.48, STILL)), ROLLS)
		else
			Poses.apply(character, HITS, if p < 0.9 then out(span(p, 0, 0.045), 2) else soft(span(p, 1.5, 0.9)), if p < 0.9 then DRAWS else nil)
		end
	end)
	if mine then
		fist(event.when, pace)
	end
	table.insert(cast.undo, function()
		poses:Disconnect()
		if mine then
			Hands.Sign = nil
		end
		if punches[name] == now then
			punches[name] = nil
		end
		Film.cut(name)
	end)
end

-- So far it got. What stands beyond that was stronger.
function GearFxShake.Punch(event: any)
	local now = punches[key(event.by)]
	if now then
		now.ends, now.hit = event.long, event.hit
	end
end

function GearFxShake.Off(event: any)
	Fx.stop(key(event.by))
end

return GearFxShake
