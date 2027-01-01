--!strict
-- The monster that does not fit through the door. While it is outside, the capsule's window shows it walking around the building,
-- stopping to look who is in there and roaring. When it wades in, the whole animal is here: every foot comes down where and when the server
-- said, see GiantService. The kaiju is one of them. Every other monster on two legs can come this big too, see Sizes. The marks on the floor belong to SurpriseController. Only for the eye, every client draws its own.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Client = script.Parent.Parent
local CreatureArt = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("CreatureArt"))
local Fit = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Fit"))
local Huge = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Huge"))
local Fx = require(Client:WaitForChild("Fx"))
local GearFx = require(Client:WaitForChild("GearFx"))
local MoodController = require(script.Parent:WaitForChild("MoodController"))
local SceneryController = require(script.Parent:WaitForChild("SceneryController"))
local Sfx = require(Client:WaitForChild("Sfx"))
local State = require(Client:WaitForChild("State"))

local KaijuController = {}

local HIGH = 54 -- the kaiju, see Fit. What is in studs below is for something this tall.
local GROWN = { Kaiju = 4.5 } :: { [string]: number } -- how much bigger than its model it is, for whatever was not modelled at its real size
local BACK, DOWN = 108, -9 -- how far behind the window it walks, on the far side of the little moon
local OUT = 170 -- here nobody can see it any more
local WALK, STARE, AWAY = 9, 7, 7 -- seconds for one way in or out, looking in, and being somewhere else
local ROUND = WALK * 2 + STARE + AWAY

type Shown = { part: BasePart, joint: string, at: CFrame, color: Color3?, along: number }
type Beast = { kind: string, scale: number, size: number, folder: Folder, shown: { Shown }, lamps: { { part: BasePart, at: Vector3 } } } -- lamps: the car park's from the front, its own fire from below

-- scale: as in Fit. high: in studs. build: how much wider than usual. bright: of the lamps around it. In the building they would drown everything
local function build(kind: string, scale: number, high: number, wide: number, bright: number): Beast
	local SCALE = scale * (GROWN[kind] or 1)
	local beast: Beast = { kind = kind, scale = SCALE, size = high / HIGH, folder = Instance.new("Folder"), shown = {}, lamps = {} }
	beast.folder.Name = kind
	for _, joint in CreatureArt.Kinds[kind].order do
		for _, item in CreatureArt.pieces(kind, joint) do
			local part = item.part
			part.Size *= SCALE
			if wide ~= 1 and item.at.Rotation == CFrame.identity then
				part.Size *= Vector3.new(wide, 1, wide)
			end
			part.CastShadow, part.Parent = false, beast.folder
			local glows = part.Material == Enum.Material.Neon
			table.insert(beast.shown, { part = part, joint = joint, at = item.at, color = if glows and kind == "Kaiju" then part.Color else nil, along = item.at.Position.Z })
		end
	end
	for _, lamp in { { Vector3.new(26, 46, 44), Color3.fromHex("FFC890"), 3 }, { Vector3.new(-24, 30, 40), Color3.fromHex("9CC4FF"), 1.6 }, { Vector3.new(0, 38, 22), Color3.fromHex("38B0FF"), 1.8 }, { Vector3.new(0, 9, 14), Color3.fromHex("38B0FF"), 1.4 } } :: { { any } } do
		local part, light = Instance.new("Part"), Instance.new("PointLight")
		part.Name, part.Size, part.Transparency = "Light", Vector3.one, 1
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
		light.Color, light.Brightness, light.Range, light.Shadows, light.Parent = lamp[2], lamp[3] * bright, 60, false, part
		if kind ~= "Kaiju" then -- it has no fire in it
			light.Color = Color3.fromHex("FFE2BE")
		end
		part.Parent = beast.folder
		table.insert(beast.lamps, { part = part, at = lamp[1] * beast.size })
	end
	beast.folder.Parent = workspace
	return beast
end

-- Puts every piece where its joint is. hot: how much brighter than usual its crystals are.
-- through: spots that must stay visible. Whatever is in front of them turns to glass.
local function place(beast: Beast, feet: CFrame, placed: { [string]: CFrame }, t: number, hot: number, through: { Vector3 }?)
	local parts, frames = table.create(#beast.shown), table.create(#beast.shown)
	local map = workspace:FindFirstChild("ContractMap")
	local clear = if map and map:GetAttribute("Invisible") then 0.94 else 0
	for i, piece in beast.shown do
		local at = placed[piece.joint] * piece.at
		parts[i], frames[i] = piece.part, feet * (at.Rotation + at.Position * beast.scale)
		if through then
			local half, covers = piece.part.Size / 2 + Vector3.one, false
			for _, spot in through do
				local off = frames[i]:PointToObjectSpace(spot):Abs()
				covers = covers or (off.X < half.X and off.Y < half.Y and off.Z < half.Z)
			end
			piece.part.LocalTransparencyModifier += ((if covers then 0.85 else clear) - piece.part.LocalTransparencyModifier) * 0.25
		end
		if piece.color then -- the glow runs from the tail to the head
			local wave = 0.72 + 0.28 * math.sin(t * 3 - piece.along * 0.5)
			piece.part.Color = (Color3.new() :: Color3):Lerp(piece.color, wave):Lerp(Color3.fromHex("D8F6FF"), hot * 0.55)
		end
	end
	for _, lamp in beast.lamps do
		table.insert(parts, lamp.part)
		table.insert(frames, feet * CFrame.new(lamp.at))
	end
	workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

-- The voice of something this big: its own, only much deeper.
local function roarOf(kind: string, size: number, volume: number)
	local sounds = CreatureArt.Kinds[kind].sounds
	local own = sounds.Roar or sounds.Spot or sounds.Attack
	Sfx.play(if own then own[1] else "KaijuRoar", volume, if kind == "Kaiju" then math.clamp(size ^ -0.2, 0.8, 1.2) else math.clamp(0.62 * size ^ -0.2, 0.45, 0.8), "Creatures")
end

-- Outside the window ------------------------------------------------------------------------------------------

local far: Beast?
local yaw, look, phase, clock = 0, 0, 0, 0
local stepped, roared = 0, false

local function hide()
	if far then
		far.folder:Destroy()
		far = nil
	end
end

-- Where it is on its round: how far to the side, and whether it stands still.
local function route(t: number): (number, boolean)
	local side = if math.floor(t / ROUND) % 2 == 0 then 1 else -1
	local now = t % ROUND
	if now < WALK then
		return side * OUT * (1 - now / WALK), false
	elseif now < WALK + STARE then
		return 0, true
	end
	return -side * OUT * math.min(1, (now - WALK - STARE) / WALK), false
end

local function wanted(): any
	local sheet = State.list("Sheet")
	return State.get("Phase") == "Contract" and sheet ~= nil and sheet.monster ~= nil and sheet.monster.form == "Outside" and not Huge.List[sheet.monster.id] and CreatureArt.Kinds[sheet.monster.id] ~= nil and SceneryController.Docked() and sheet.monster
end

-- inside: it is in the building right now, and nobody here is at the window.
local function drawOutside(dt: number, inside: boolean)
	local home = SceneryController.Home()
	local monster = wanted()
	if not home or not monster or (inside and (home.Position - workspace.CurrentCamera.CFrame.Position).Magnitude > 40) then
		hide()
		return
	elseif not far then
		local scale = monster.scale or 1
		far = build(monster.id, scale, (Fit.Rows.Monsters[monster.id].high) * scale, monster.build or 1, 1)
		clock, roared = WALK * 0.35, false -- already on its way when the doors open
	end
	clock += dt
	local x, still = route(clock)
	local next = route(clock + 0.1)
	local heading = if still then 0 else math.sign(next - x) * math.pi / 2
	local ease = 1 - math.exp(-2.2 * dt)
	yaw += (heading - yaw) * ease
	local eye = home:PointToObjectSpace(workspace.CurrentCamera.CFrame.Position)
	local toEye = math.atan2(eye.X - x, eye.Z - (SceneryController.Edge - BACK))
	look += (math.clamp(toEye - yaw, -0.9, 0.9) - look) * ease
	local walking = if still then 0 else 1
	phase += dt * 2.1 * walking / math.clamp((far :: Beast).size ^ 0.5, 0.5, 1.4)
	local step = math.floor(phase / math.pi)
	if step ~= stepped then
		stepped = step
		Sfx.at((home * CFrame.new(x, 0, SceneryController.Edge - BACK)).Position, "KaijuStep", 0.5 * math.clamp((far :: Beast).size, 0.4, 1.4), 170, math.clamp((far :: Beast).size ^ -0.25, 0.8, 1.3), "Creatures")
	end
	local since = clock % ROUND - WALK
	local roar = if still then math.clamp((since - 1.5) / 0.4, 0, 1) * math.clamp((4.6 - since) / 0.6, 0, 1) else 0
	if roar > 0 and not roared then
		roared = true
		roarOf((far :: Beast).kind, (far :: Beast).size, 0.75) -- the whole building hears it
	elseif not still then
		roared = false
	end
	if math.abs(x) > OUT * 0.98 and (home.Position - workspace.CurrentCamera.CFrame.Position).Magnitude > 40 then
		return -- nobody can see it from there
	end

	local swing, sin, t = math.sin(phase) * 0.42 * walking, math.sin, clock
	place(far :: Beast, home * CFrame.new(x, DOWN, SceneryController.Edge - BACK) * CFrame.Angles(0, yaw, 0), CreatureArt.solve((far :: Beast).kind, {
		Body = CFrame.new(0, sin(t * 1.1) * 0.08 + math.abs(math.cos(phase)) * 0.12 * walking, 0) * CFrame.Angles(0.05 - roar * 0.14, 0, sin(phase) * 0.05 * walking),
		Head = CFrame.Angles(0.12 - roar * 0.3, look, sin(t * 0.7) * 0.05),
		Jaw = CFrame.Angles(0.05 + roar * 0.5, 0, 0),
		Tail = CFrame.Angles(0, sin(t * 0.8) * 0.2, 0),
		TailTip = CFrame.Angles(-0.05, sin(t * 0.8 - 0.8) * 0.3, 0),
		ArmL = CFrame.Angles(swing * 0.6 - roar * 0.35, 0, 0),
		ArmR = CFrame.Angles(-swing * 0.6 - roar * 0.35, 0, 0),
		LegL = CFrame.Angles(-swing, 0, 0),
		LegR = CFrame.Angles(swing, 0, 0),
		ShinL = CFrame.Angles(math.max(0, math.cos(phase)) * 0.4 * walking, 0, 0),
		ShinR = CFrame.Angles(math.max(0, -math.cos(phase)) * 0.4 * walking, 0, 0),
	}), t, roar)
end

-- Inside ------------------------------------------------------------------------------------------------------

local SWING = 0.85 -- seconds that a foot is in the air, when the server does not say
local LIFT = 20 -- and how high
local ANKLE = 0.14 -- above the sole, as a share of how high the hip is. The kaiju: 0.75
local SETTLE = 1 -- seconds until a foot that stands in the wrong place takes a step to the right one
type Foot = { from: Vector3, at: Vector3, to: Vector3?, lands: number, swing: number, wrong: number } -- to: where it comes down, while it is on its way
type Visitor = { beast: Beast, part: BasePart, feet: { [string]: Foot }, middle: Vector3, yaw: number, lean: number, jaw: number, hot: number, look: number, clock: number, mode: string, sweep: Instance?, beam: Instance?, peek: Instance?, bite: Instance?, ray: BasePart?, hum: AudioPlayer?, bob: number, landed: number }
local visitors: { [Instance]: Visitor } = {}

-- Turns what pointed one way so that it points the other.
local function between(a: Vector3, b: Vector3): CFrame
	local axis, dot = a:Cross(b), a.Unit:Dot(b.Unit)
	return if axis.Magnitude < 1e-4 then CFrame.identity else CFrame.fromAxisAngle(axis.Unit, math.acos(math.clamp(dot, -1, 1)))
end

-- A leg from its hip to where the foot is, knee forward. All in the space of the model.
local function bend(kind: string, placed: { [string]: CFrame }, side: string, foot: Vector3)
	local joints = CreatureArt.Kinds[kind].joints
	local hip, knee = joints["Leg" .. side].at, joints["Shin" .. side].at
	local sole = hip.Y * ANKLE
	local ankle = Vector3.new(knee.X, sole, knee.Z + hip.Y * 0.065)
	local thigh, shin = knee - hip, ankle - knee
	local to = foot + Vector3.yAxis * sole - hip
	local long = math.clamp(to.Magnitude, hip.Y * 0.11, thigh.Magnitude + shin.Magnitude - 0.02)
	local way = to.Unit
	local front = Vector3.zAxis - way * way.Z
	front = if front.Magnitude > 0.05 then front.Unit else Vector3.yAxis
	local cos = math.clamp((thigh.Magnitude ^ 2 + long ^ 2 - shin.Magnitude ^ 2) / (2 * thigh.Magnitude * long), -1, 1)
	local bent = hip + way * thigh.Magnitude * cos + front * thigh.Magnitude * math.sqrt(1 - cos * cos)
	placed["Leg" .. side] = CFrame.new(hip) * between(thigh, bent - hip) * CFrame.new(-hip)
	placed["Shin" .. side] = CFrame.new(bent) * between(shin, hip + way * long - bent) * CFrame.new(-knee)
end

-- How far it has to bend for its neck to be this high, in the units of the model. low: how far its knees already bend.
local NECK, REACH = 17.5, 29 -- in studs
local function stoop(beast: Beast, high: number, low: number): number
	local joints = CreatureArt.Kinds[beast.kind].joints
	local body, neck = joints.Body.at, joints.Head.at
	local up, front = neck.Y - body.Y, neck.Z - body.Z
	return math.acos(math.clamp((high + low - body.Y) / math.sqrt(up * up + front * front), -0.9, 1)) - math.atan2(front, up)
end

local function gone(now: Visitor)
	now.beast.folder:Destroy()
	if now.ray then
		now.ray:Destroy()
	end
	if now.hum then
		now.hum:Destroy()
	end
end

local function lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end

local function wrap(angle: number): number
	return (angle + math.pi) % (math.pi * 2) - math.pi
end

local function facing(way: Vector3): number -- the turn that makes the front of the model look this way
	return math.atan2(way.X, way.Z)
end

local function drawInside(now: Visitor, time: number, dt: number)
	now.clock += dt
	local t, part, beast = now.clock, now.part, now.beast
	local kind, SCALE, size = beast.kind, beast.scale, beast.size
	local neck, joints = NECK * size ^ 0.6 / SCALE, CreatureArt.Kinds[kind].joints
	local dip = 4.5 / SCALE * size -- one step of the kaiju's model, in this one
	local index, mode = part:GetAttribute("Index"), part:GetAttribute("Mode") :: string
	if mode ~= now.mode then
		now.mode = mode
		if mode == "Roar" then
			roarOf(kind, size, 0.95)
		end
	end
	-- Which attack is going on? Zones know which monster they belong to.
	now.sweep, now.beam, now.peek, now.bite = nil, nil, nil, nil
	local map = part.Parent
	for _, zone in if map then map:GetChildren() else {} do
		if zone.Name == "Zone" and zone:GetAttribute("Giant") == index then
			local kind, lands = zone:GetAttribute("Kind"), zone:GetAttribute("Lands") or 0
			local over = lands + (zone:GetAttribute("Lasts") or 0)
			if kind == "Step" then
				local foot = now.feet[if zone:GetAttribute("Foot") == 1 then "R" else "L"]
				if lands > foot.lands then
					foot.from, foot.to, foot.lands, foot.swing = foot.at, (zone :: BasePart).Position, lands, zone:GetAttribute("Swing") or SWING
				end
			elseif kind == "Sweep" and time < over + 0.5 then
				now.sweep = zone
			elseif kind == "Beam" and time < over + 0.3 then
				now.beam = if now.beam and (now.beam :: Instance):GetAttribute("Lands") < lands then now.beam else zone
			elseif kind == "Peek" and time < over then
				now.peek = zone
			elseif kind == "Bite" and time < lands + 0.45 then
				local first = now.bite and ((now.bite :: Instance):GetAttribute("Lands") :: number) or math.huge
				now.bite = if lands < first then zone else now.bite
			end
		end
	end

	local want, hot, lean, jaw, twist = facing(part.CFrame.LookVector), 0, 0.12, 0.05, 0
	local sweep, beam, peek, bite = now.sweep, now.beam, now.peek, now.bite
	local calm = mode == "Away" -- between two attacks it only walks about
	local turnSpeed, lunge = if calm then 1.1 else 3, 0
	if sweep then -- it turns on the spot, tail first
		local lands, lasts, half, way = sweep:GetAttribute("Lands") :: number, sweep:GetAttribute("Lasts") :: number, sweep:GetAttribute("Half") :: number, sweep:GetAttribute("Way") :: number
		local p = (time - lands) / lasts
		local angle = way * (if p < 0 then -half - 0.25 else -half + 2 * half * math.min(p, 1.15))
		want, turnSpeed = facing(sweep:GetAttribute("Mid") :: Vector3) + math.pi + angle, if p < 0 then 4 else 40
		lean, twist = 0.35, -way * math.clamp(p * 4 + 0.5, 0, 1) * 0.3
	end
	if peek or bite then -- the head comes down, or the fists of those who have some
		local lands = if peek then peek:GetAttribute("Lands") :: number else 0
		local down = math.clamp((time - lands + 0.7) / 0.7, 0, 1)
		want = facing(((peek or bite) :: BasePart).Position - now.middle)
		lean = lerp(0.12, stoop(beast, neck, now.bob), down * down * (3 - 2 * down))
		hot = 0.5
		if bite then
			local left = (bite:GetAttribute("Lands") :: number) - time
			jaw = if left > 0.06 then 0.85 else 0
			lean = stoop(beast, if left > 0.2 then neck + dip elseif left > -0.25 then neck - 1.3 * dip else neck, now.bob)
			lunge = if left > 0.2 then -4 * size elseif left > -0.3 then math.clamp(((bite :: BasePart).Position - now.middle).Magnitude - REACH * size, -12 * size, 20 * size) else 0
			want = facing((bite :: BasePart).Position - now.middle)
			turnSpeed = 9
		else
			jaw = 0.12 + 0.08 * math.sin(t * 3)
		end
	end
	local target: Vector3?
	if beam then
		local lands, lasts, from, to = beam:GetAttribute("Lands") :: number, beam:GetAttribute("Lasts") :: number, (beam :: BasePart).Position, beam:GetAttribute("To") :: Vector3
		local p = (time - lands) / lasts
		local at = from:Lerp(to, math.clamp(p, 0, 1))
		want, lean, jaw, hot, turnSpeed = facing(at - now.middle), 0.45, 0.6, math.clamp(1 + (time - lands) / 1.2, 0, 1) + 0.6, 6
		target = if p >= 0 and p <= 1 then at else nil
		if not now.hum and time > lands - 1.1 then
			local hum = Sfx.make("KaijuBeam", 0.9, "Creatures")
			hum:Play()
			now.hum = hum
		end
	elseif now.hum then
		now.hum:Destroy()
		now.hum = nil
	end
	local roar = if mode == "Roar" then math.clamp((time - (part:GetAttribute("Since") or 0)) / 0.35, 0, 1) * math.clamp((2.5 - (time - (part:GetAttribute("Since") or 0))) / 0.4, 0, 1) else 0
	lean, jaw, hot = lean - roar * 0.35, jaw + roar * 0.7, math.max(hot, roar)

	now.yaw += wrap(want - now.yaw) * (1 - math.exp(-turnSpeed * dt))
	now.lean += (lean - now.lean) * (1 - math.exp(-9 * dt))
	now.jaw += (jaw - now.jaw) * (1 - math.exp(-24 * dt))
	now.hot += (hot - now.hot) * (1 - math.exp(-6 * dt))

	-- Feet: each one flies from where it stood to where the server said it lands.
	local sum, tilt = Vector3.zero, 0
	for side, foot in now.feet do
		-- A step that this screen never heard of, because it was too far away: it catches up with one of its own.
		local stands = part:GetAttribute("Foot" .. side) :: Vector3?
		foot.wrong = if stands and not foot.to and not sweep and (stands - foot.at).Magnitude > 3 * size then foot.wrong + dt else 0
		if stands and foot.wrong > SETTLE then
			foot.from, foot.to, foot.lands, foot.swing, foot.wrong = foot.at, stands, math.max(time + SWING, foot.lands), SWING, 0
		end
		local to = foot.to
		if to then
			local p = math.clamp(1 - (foot.lands - time) / foot.swing, 0, 1)
			if p >= 1 then
				foot.at, foot.to, now.landed = to, nil, t
			else
				local along = math.clamp(p / 0.8, 0, 1)
				along = along * along * (3 - 2 * along)
				foot.at = foot.from:Lerp(to, along) + Vector3.yAxis * LIFT * size * (if p < 0.72 then math.sin(p / 0.72 * math.pi / 2) else 1 - ((p - 0.72) / 0.28) ^ 1.6)
				tilt += (if side == "L" then -1 else 1) * math.sin(p * math.pi) * 0.09
			end
		end
		sum += foot.at * Vector3.new(1, 0, 1)
	end
	local ground = part.Position.Y
	local middle = sum / 2 + Vector3.yAxis * ground
	if sweep or peek or beam or bite then
		middle = part.Position + Vector3.new(math.sin(want), 0, math.cos(want)) * lunge -- it stands its ground
	end
	now.middle = now.middle:Lerp(middle, 1 - math.exp((if bite then -16 else -7) * dt))
	local root = CFrame.new(now.middle) * CFrame.Angles(0, now.yaw, 0)
	-- Low enough for both legs to reach their feet.
	local drop = 0
	for side, foot in now.feet do
		local hip, knee = joints["Leg" .. side].at, joints["Shin" .. side].at
		local sole = hip.Y * ANKLE
		local long = if kind == "Kaiju" then 4.75 else (hip - knee).Magnitude + knee.Y - sole - 0.02
		local spot = root:PointToObjectSpace(foot.at) / SCALE
		if sweep then -- small quick steps, always under its body
			spot = Vector3.new(hip.X * 1.25, 0, 0)
			foot.at = root * (spot * SCALE)
		end
		local flat = (Vector3.new(spot.X, 0, spot.Z) - Vector3.new(hip.X, 0, hip.Z)).Magnitude
		drop = math.max(drop, hip.Y - spot.Y - sole - math.sqrt(math.max((long * 0.15) ^ 2, long ^ 2 - flat ^ 2)))
	end
	now.bob += (math.clamp(drop, 0, joints.LegL.at.Y * 0.45) - now.bob) * (1 - math.exp(-10 * dt))
	local after = (t - now.landed) / 0.2 -- its weight comes down after the foot, and the knees give way a little
	local sinks = if after < 8 then after * math.exp(1 - after) * 1.3 * size else 0
	root *= CFrame.new(0, -now.bob * SCALE - sinks, 0)
	root *= (GearFx.stagger(part)) -- something heavy hit the ground beside it

	local head = math.sin(t * 1.7) * 0.1
	local player = Players.LocalPlayer.Character
	if calm then -- it looks around, and nobody can tell from its head whether it has seen them
		head = math.sin(t * 0.55) * 0.4
	elseif peek and not bite then -- left, right, and then at you
		head = math.sin(t * 1.5) * 0.45
	elseif player and player.PrimaryPart then
		head = math.clamp(wrap(facing(player.PrimaryPart.Position - now.middle) - now.yaw), -0.7, 0.7)
	end
	now.look += (head - now.look) * (1 - math.exp(-4 * dt))
	local sin = math.sin
	local placed = CreatureArt.solve(kind, {
		Body = CFrame.Angles(now.lean, 0, tilt + sin(t * 40) * 0.008 * roar),
		Head = CFrame.Angles(if peek then 0.35 - now.lean else -now.lean * 0.6 + (if beam then 0.5 else 0.15), now.look, 0),
		Jaw = CFrame.Angles(now.jaw, 0, 0),
		Tail = CFrame.Angles(if sweep then -0.2 + now.lean * 0.6 else now.lean * 0.7, sin(t * 1.3) * 0.16 + twist, 0),
		TailTip = CFrame.Angles(if sweep then -0.12 else 0.1, sin(t * 1.3 - 0.8) * 0.25 + twist * 1.2, 0),
		ArmL = CFrame.Angles(-0.3 - now.lean * 0.7 + sin(t * 1.6) * 0.1 - roar * 0.5, 0, 0),
		ArmR = CFrame.Angles(-0.3 - now.lean * (if bite and kind ~= "Kaiju" then 1.5 else 0.7) - sin(t * 1.6) * 0.1 - roar * 0.5, 0, 0),
	})
	for side, foot in now.feet do
		bend(kind, placed, side, root:PointToObjectSpace(foot.at) / SCALE)
	end
	local eye, through = workspace.CurrentCamera.CFrame.Position, {}
	if player and player.PrimaryPart and (player.PrimaryPart.Position - eye).Magnitude < 40 then
		for i = 0, 3 do
			table.insert(through, eye:Lerp(player.PrimaryPart.Position, i / 4))
		end
	end
	place(now.beast, root, placed, t, now.hot, through)

	-- The beam, from between its teeth to the floor.
	local mouth = placed.Jaw * CFrame.new(0, 10.4, 5.6)
	local from = root * (mouth.Position * SCALE)
	if target then
		local ray = now.ray
		if not ray then
			local new = Instance.new("Part")
			new.Name, new.Shape, new.Material, new.Color = "Ray", Enum.PartType.Cylinder, Enum.Material.Neon, Color3.fromHex("7FD4FF")
			new.Anchored, new.CanCollide, new.CanTouch, new.CanQuery, new.CastShadow = true, false, false, false, false
			local light = Instance.new("PointLight")
			light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = Color3.fromHex("7FD0FF"), 36, 2.5, false, new
			local hit = Instance.new("Attachment")
			hit.Name, hit.Parent = "Hit", new
			local glow = light:Clone()
			glow.Parent, new.Parent = hit, workspace
			now.ray, ray = new, new
		end
		local way = (target :: Vector3) - from
		local beamPart = ray :: BasePart
		local wide = 3.4 + 0.7 * sin(t * 45)
		beamPart.Size, beamPart.CFrame = Vector3.new(way.Magnitude, wide, wide), CFrame.lookAlong(from + way / 2, way) * CFrame.Angles(0, math.pi / 2, 0);
		(beamPart :: any).Hit.WorldPosition = (target :: Vector3) + Vector3.yAxis * 2
		if math.random() < dt * 20 then
			Fx.Step(target :: Vector3, 1.2, true)
		end
		MoodController.Thump(math.clamp(0.7 - ((target :: Vector3) - workspace.CurrentCamera.CFrame.Position).Magnitude / 90, 0, 0.6))
	elseif now.ray then
		now.ray:Destroy()
		now.ray = nil
	end
end

local function draw(dt: number)
	local map = workspace:FindFirstChild("ContractMap")
	local time = workspace:GetServerTimeNow()
	for part, now in visitors do
		if not part:IsDescendantOf(workspace) then
			gone(now)
			visitors[part] = nil
		end
	end
	for _, part in if map then map:GetChildren() else {} do
		if part.Name == "Giant" and part:IsA("BasePart") and part:GetAttribute("Mode") then
			local now = visitors[part]
			if not now then
				local kind = part:GetAttribute("Creature") or "Kaiju"
				local feet = {}
				for _, side in { "L", "R" } do
					local at = part:GetAttribute("Foot" .. side) :: Vector3
					feet[side] = { from = at, at = at, to = nil, lands = 0, swing = SWING, wrong = 0 }
				end
				now = { beast = build(kind, part:GetAttribute("Scale") or 1, part:GetAttribute("High") or HIGH, part:GetAttribute("Build") or 1, 0.15), part = part, feet = feet, middle = part.Position, yaw = facing(part.CFrame.LookVector), lean = 0.12, jaw = 0, hot = 0, look = 0, clock = math.random() * 9, mode = "", bob = 0, landed = -9 } :: Visitor
				visitors[part] = now
			end
			drawInside(now, time, dt)
		end
	end
	KaijuController.Near = false
	for part in visitors do -- in the open it also walks about and does nothing
		KaijuController.Near = KaijuController.Near or part:GetAttribute("Mode") ~= "Away"
	end
	drawOutside(dt, next(visitors) ~= nil)
end

function KaijuController.Start()
	RunService.PreRender:Connect(draw)
end

return KaijuController
