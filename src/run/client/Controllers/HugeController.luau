--!strict
-- Draws the sandworm, the cyclops and the haunted house on legs, what the cyclops throws, and everybody who is in a belly or a living
-- room right now. The server only says where each one is, what it is up to and where something lands, see HugeService. The rings on the
-- ground and the crashes belong to SurpriseController. Only for the eye, every client draws its own.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Client = script.Parent.Parent
local Fx = require(Client:WaitForChild("Fx"))
local GearFx = require(Client:WaitForChild("GearFx"))
local Huge = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Huge"))
local HugeArt = require(Client:WaitForChild("HugeArt"))
local HugeFxCyclops = require(Client:WaitForChild("HugeFxCyclops"))
local HugeFxHouse = require(Client:WaitForChild("HugeFxHouse"))
local HugeFxWorm = require(Client:WaitForChild("HugeFxWorm"))
local MoodController = require(script.Parent:WaitForChild("MoodController"))
local Poses = require(Client:WaitForChild("Poses"))
local Sfx = require(Client:WaitForChild("Sfx"))

-- What came after the first three: one module each with its plain blocks, how it moves, and where its guests sit.
type Body = {
	kinds: { [string]: any }, -- for HugeArt, by name. The first one is called like the monster
	draw: (now: any, time: number, dt: number) -> (),
	changed: ((now: any, mode: string) -> ())?, -- once, when it starts something else
	seat: ((now: any, player: Player, time: number) -> CFrame?)?, -- where somebody it has is right now
	pose: Poses.Pose?, -- and how that body is held
	busy: { [string]: boolean }, -- what it does then is close enough for the music
	out: string?, -- the sound when it lets somebody go
	part: ((now: any) -> ())?, -- it is gone
}
local BODIES: { [string]: Body } = {}
for _, name in { "Colossus", "Flytrap", "Hydra", "Jellyfish", "Centipede", "SkyWhale", "WalkingVolcano" } do
	BODIES[name] = require(Client:WaitForChild("HugeBodies"):WaitForChild(name)) :: any
	for kind, row in BODIES[name].kinds do
		HugeArt.add(kind, row)
	end
end

local HugeController = { Near = false } -- Near: one of them is busy with somebody, for the music

type Foot = { from: Vector3, at: Vector3, to: Vector3?, lands: number, swing: number }
type Shown = {
	rig: HugeArt.Rig, part: BasePart, kind: string, mode: string, at: Vector3, yaw: number, clock: number, feet: { [string]: Foot }, scale: number,
	own: any, nextAt: number, lift: number, lean: number, look: number, shut: number, door: number, cover: number, throwAt: number, holding: BasePart?, holds: string?, knock: number, low: number, done: { [string]: number }, arc: { from: Vector3, to: Vector3, at: number, out: boolean?, down: boolean? }?,
}
type Throw = { part: BasePart, from: Vector3, to: Vector3, start: number, lands: number, spin: CFrame, fx: string? }
type Held = { parts: { BasePart }, hidden: boolean, sparks: { ParticleEmitter }, flew: boolean }
local shown: { [Instance]: Shown } = {}
local throws: { [Instance]: Throw } = {}
local held: { [Player]: Held } = {}
local CHANNEL = "Creatures"

local function ease(from: number, to: number, speed: number, dt: number): number
	return from + (to - from) * (1 - math.exp(-speed * dt))
end
local function wrap(angle: number): number
	return (angle + math.pi) % (math.pi * 2) - math.pi
end
local function facing(way: Vector3): number -- the turn that makes +Z look this way
	return math.atan2(way.X, way.Z)
end
local function thump(at: Vector3, strength: number, far: number)
	MoodController.Thump(math.clamp(strength * (1 - (workspace.CurrentCamera.CFrame.Position - at).Magnitude / far), 0, 1))
end

-- A frame whose +Z looks along this way.
local function along(at: Vector3, way: Vector3): CFrame
	local up = if math.abs(way.Unit.Y) > 0.98 then Vector3.xAxis else Vector3.yAxis
	return CFrame.lookAlong(at, way, up) * CFrame.Angles(0, math.pi, 0)
end

-- Something in a hand or in the air: a rock, a bathtub, or a garden shed. Each model is one mesh around its own middle. Blocks without them.
local THROWN = { House = "CyclopsShed", Thing = "CyclopsThing" } :: { [string]: string }
local GROWN = { CyclopsShed = 1.35, CyclopsThing = 1.7, CyclopsRock = 1.5 } :: { [string]: number } -- its fist hides anything smaller
local function lump(what: string?): BasePart
	local set = ReplicatedStorage:FindFirstChild("CreaturePieces")
	local ready = set and set:FindFirstChild(what and THROWN[what] or "CyclopsRock")
	if ready and ready:IsA("BasePart") then
		local model = ready:Clone()
		model.Size *= GROWN[model.Name]
		model.Anchored, model.CanCollide, model.CanTouch, model.CanQuery = true, false, false, false
		model.Parent = workspace
		return model
	end
	local part = Instance.new("Part")
	part.Name, part.Material = "Lump", Enum.Material.SmoothPlastic
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
	if what == "House" then
		part.Size, part.Color = Vector3.new(12, 9, 12), Color3.fromHex("B08A5E")
		local roof = Instance.new("SpecialMesh")
		roof.MeshType, roof.Scale, roof.Parent = Enum.MeshType.Brick, Vector3.one, part
	elseif what == "Thing" then
		part.Size, part.Color, part.Material = Vector3.new(7, 6, 7), Color3.fromHex("9A6B3F"), Enum.Material.WoodPlanks
	else
		part.Size, part.Color, part.Material = Vector3.new(8, 7, 7.5), Color3.fromHex("7C8286"), Enum.Material.Slate
		local round = Instance.new("SpecialMesh")
		round.MeshType, round.Parent = Enum.MeshType.Sphere, part
	end
	part.Parent = workspace
	return part
end

-- The sandworm --------------------------------------------------------------------------------------------------

local SEGMENTS, PETALS = 10, 5

local function worm(now: Shown, time: number, dt: number)
	local rig, part, mode = now.rig, now.part, now.mode
	local here = part.Position
	now.at = if (now.at - here).Magnitude > 30 then here else now.at:Lerp(here, 1 - math.exp(-9 * dt))
	now.yaw += wrap(facing(part.CFrame.LookVector) - now.yaw) * (1 - math.exp(-6 * dt))
	-- The hill. It sinks when the ring is there, a moment before everything comes up. Whoever it passes under looks over it, never into it.
	local digs = mode == "Roam" or mode == "Hunt" or mode == "Rise"
	local eyes = (CFrame.new(now.at) * CFrame.Angles(0, now.yaw, 0)):PointToObjectSpace(workspace.CurrentCamera.CFrame.Position) / now.scale
	local gap = Vector3.new(math.max(0, math.abs(eyes.X) - 12), 0, math.max(0, eyes.Z - 10, -42 - eyes.Z)).Magnitude -- it is 52 long, and most of that is behind its tip
	local near = math.clamp(1 - gap / 8, 0, 1)
	now.lift = ease(now.lift, if not digs or mode == "Rise" then -9 else (if mode == "Hunt" then 0.6 else -0.4) - 7.5 * near, if near > 0 then 9 else 3, dt)
	local shake = if mode == "Rise" then 0.35 else 0.08
	local wobble = Vector3.new(math.noise(now.clock * 9, 1), math.noise(now.clock * 9, 2) * 0.6, math.noise(now.clock * 9, 3)) * shake
	if now.lift > -8 then
		HugeArt.set(rig, "Mound", CFrame.new(now.at + Vector3.yAxis * now.lift * now.scale + wobble) * CFrame.Angles(0, now.yaw, 0) * (GearFx.stagger(part)))
	else
		HugeArt.hide(rig, "Mound")
	end
	if digs and now.clock >= (now.done.Dig or 0) then
		now.done.Dig = now.clock + 5.4
		Sfx.at(now.at, "WormDig", if mode == "Roam" then 0.5 else 0.85, if mode == "Roam" then 90 else 150, if mode == "Rise" then 1.1 else 1, CHANNEL)
	end
	if digs and mode ~= "Rise" and now.lift > -6 then
		HugeFxWorm.dig(now, if mode == "Hunt" then 1 else 0.4, 11 * now.scale)
	end
	if mode == "Rise" or mode == "Hunt" then
		thump(now.at, if mode == "Rise" then 0.6 else 0.25, 80)
	end
	-- The jump. It goes on for as long as some of it is still above the ground, whatever the server thinks of next.
	local to = part:GetAttribute("To") :: Vector3?
	if mode == "Rise" and to and not now.arc then
		now.arc = { from = here, to = to, at = part:GetAttribute("Until") :: number }
		HugeFxWorm.leap(now, now.arc)
	end
	local arc = now.arc
	if not arc then
		return
	end
	local lasts, reach = Huge.Worm.arc, (arc.to - arc.from).Magnitude + Huge.Worm.high
	local t = (time - arc.at) / lasts
	if t < 0 then -- not a petal shows before the floor opens
		return
	end
	local function at(t: number): Vector3 -- and straight down at both ends
		local deep = if t < 0 then t * reach elseif t > 1 then (1 - t) * reach else 0
		return Huge.arc(arc.from, arc.to, math.clamp(t, 0, 1)) + Vector3.yAxis * deep
	end
	local function behind(name: string): number -- how much later this one is where the head was
		return -rig.joints[name].at.Z * now.scale / reach
	end
	local function put(name: string, when: number): CFrame
		local frame = along(at(when), at(when + 0.02) - at(when - 0.02))
		HugeArt.set(rig, name, frame)
		return frame
	end
	put("Head", t)
	for i = 1, SEGMENTS do
		put("Seg" .. i, t - behind("Seg" .. i))
	end
	-- Open on the way up, shut over whatever was there, and open again for the landing.
	local open = if t < 0.14 then 1 elseif t < 0.24 then 1 - (t - 0.14) * 10 elseif t > 0.55 and t < 0.72 then 0.7 else 0.05
	local middle = rig.joints.Head.at
	for i = 1, PETALS do
		local name = "Petal" .. i
		local joint = rig.joints[name]
		if joint then
			local out = (joint.at - middle) * Vector3.new(1, 1, 0)
			HugeArt.hang(rig, name, CFrame.fromAxisAngle(if out.Magnitude > 0.1 then Vector3.zAxis:Cross(out.Unit) else Vector3.xAxis, open * 1.15))
		end
	end
	if t >= 0 and not arc.out then
		arc.out = true
		thump(arc.from, 1.3, 190)
	elseif t >= 1 and not arc.down then
		arc.down = true
		thump(arc.to, 1, 160)
	elseif t > 1 + behind("Seg" .. SEGMENTS) * 1.2 then
		now.arc = nil
		for _, name in rig.order do
			if name ~= "Mound" then
				HugeArt.hide(rig, name)
			end
		end
	end
end

-- The cyclops ---------------------------------------------------------------------------------------------------

-- Where something it threw is, at this share of its way.
local function place(one: Throw, t: number): Vector3
	return one.from:Lerp(one.to, t) + Vector3.yAxis * (14 + (one.to - one.from).Magnitude * 0.12) * 4 * t * (1 - t)
end

local SWING = 0.85

local function cyclops(now: Shown, time: number, dt: number)
	local rig, part, mode, scale = now.rig, now.part, now.mode, now.scale
	if mode == "Away" then
		for _, name in rig.order do
			HugeArt.hide(rig, name)
		end
		if now.holding then
			now.holding:Destroy()
			now.holding, now.holds = nil, nil
		end
		now.done.Away = 1
		return
	end
	local index = part:GetAttribute("Index")
	local map = part.Parent
	local thrown: BasePart? = nil
	for _, zone in if map then map:GetChildren() else {} do
		if zone.Name == "Zone" and zone:GetAttribute("Giant") == index then
			local what, lands = zone:GetAttribute("Kind"), zone:GetAttribute("Lands") or 0
			if what == "Step" then
				local foot = now.feet[if zone:GetAttribute("Foot") == 1 then "R" else "L"]
				if foot and lands > foot.lands then
					foot.from, foot.to, foot.lands, foot.swing = foot.at, (zone :: BasePart).Position, lands, zone:GetAttribute("Swing") or SWING
				end
			elseif what == "Boulder" and not throws[zone] and time < lands then
				thrown = zone :: BasePart
			end
		end
	end
	if now.done.Away then -- back at another side of the building
		now.done.Away = nil
		now.at, now.yaw = part.Position, facing(part.CFrame.LookVector)
		for _, side in { "L", "R" } do
			local at = part:GetAttribute("Foot" .. side) :: Vector3?
			now.feet[side] = { from = at or now.at, at = at or now.at, to = nil, lands = 0, swing = SWING }
		end
		Sfx.at(now.at, "CyclopsGrunt", 0.9, 320, 0.95, CHANNEL)
	end
	local sum, tilt = Vector3.zero, 0
	for side, foot in now.feet do
		local stands = part:GetAttribute("Foot" .. side) :: Vector3?
		if stands and not foot.to and (stands - foot.at).Magnitude > 3 and time > foot.lands + 1.5 then -- a step that never reached this screen
			foot.from, foot.to, foot.lands, foot.swing = foot.at, stands, time + SWING, SWING
		end
		local to = foot.to
		if to then
			local p = math.clamp(1 - (foot.lands - time) / foot.swing, 0, 1)
			if p >= 1 then
				foot.at, foot.to = to, nil
			else
				local go = math.clamp(p / 0.8, 0, 1)
				foot.at = foot.from:Lerp(to, go * go * (3 - 2 * go)) + Vector3.yAxis * 12 * scale * math.sin(p * math.pi)
				tilt += (if side == "L" then -1 else 1) * math.sin(p * math.pi) * 0.08
			end
		end
		sum += foot.at * Vector3.new(0.5, 0, 0.5)
	end
	now.at = now.at:Lerp(sum + Vector3.yAxis * part.Position.Y, 1 - math.exp(-6 * dt))
	now.yaw += wrap(facing(part.CFrame.LookVector) - now.yaw) * (1 - math.exp(-2.5 * dt))
	local gaze = part:GetAttribute("Look") :: Vector3?
	local turn = math.clamp(wrap((if gaze then facing(gaze) else now.yaw) - now.yaw), -2.6, 2.6)
	now.look = ease(now.look, turn, if mode == "Blind" then 1.5 else 5, dt)

	local blind = mode == "Blind"
	now.cover = ease(now.cover, if blind then 1 else 0, 7, dt)
	now.lean = ease(now.lean, if mode == "Pick" then 1.05 elseif mode == "Lean" then 0.35 else 0.06, 4, dt)
	local root = CFrame.new(now.at) * CFrame.Angles(0, now.yaw, 0) * (GearFx.stagger(part))
	local drop = (1 - math.cos(now.lean)) * 6 * scale
	rig.joints.Body.frame = root * HugeArt.rest(rig, "Body") * CFrame.new(0, -drop, 0) * CFrame.Angles(now.lean, now.look * 0.35, tilt + math.sin(now.clock * 1.1) * 0.015)
	-- The head stays on its prey, however far its body bends. Its eye sees down to people.
	HugeArt.hang(rig, "Head", CFrame.Angles(-now.lean * 0.75 + 0.3 + now.cover * 0.25, now.look * 0.65, math.sin(now.clock * 0.8) * 0.04 + now.cover * math.sin(now.clock * 9) * 0.06))
	HugeArt.hang(rig, "Eye", CFrame.Angles(0.12, 0, 0))
	local wink = if now.clock % 5.3 < 0.16 then 1 else math.max(now.cover, 0)
	HugeArt.hang(rig, "Lid", CFrame.Angles(-1.25 * (1 - wink), 0, 0)) -- up under its brow, or down over the eye

	-- Its arms. The right one picks up and throws, both cover the eye.
	local fling = math.clamp((time - now.throwAt) / 0.5, 0, 1)
	local bent = -now.lean - 0.25
	local heave = math.clamp((time - (now.own.got or 0)) / 0.75, 0, 1) -- it is heavy, so it comes up slowly and then all the way
	local raise = if now.holds then bent + (-2.5 - bent) * heave * heave * (3 - 2 * heave) elseif fling < 1 then -2.5 + fling * 3 else 0
	local swing = math.sin(now.clock * 1.3) * 0.12
	local reach = if mode == "Pick" and not now.holding then bent else raise + swing
	local right = CFrame.Angles(reach * (1 - now.cover) - 1.78 * now.cover, 0, 0.1 * (1 - now.cover) + 0.74 * now.cover)
	local left = CFrame.Angles((-swing - now.lean * 0.5) * (1 - now.cover) - 1.78 * now.cover, 0, -0.1 * (1 - now.cover) - 0.74 * now.cover)
	HugeArt.hang(rig, "ArmR", right)
	HugeArt.hang(rig, "ArmL", left)
	local hand = HugeArt.hang(rig, "HandR", CFrame.Angles(-0.3 - now.cover * 0.95, 0, 0))
	HugeArt.hang(rig, "HandL", CFrame.Angles(-0.2 - now.cover * 1.05, 0, 0))
	local knee = root:VectorToWorldSpace(Vector3.zAxis)
	for _, side in { "L", "R" } do
		local hip = rig.joints["Leg" .. side].at - rig.joints.Body.at
		HugeArt.leg(rig, "Leg" .. side, "Shin" .. side, root * HugeArt.rest(rig, "Body") * CFrame.new(0, -drop, 0) * CFrame.new(hip * scale), now.feet[side].at, knee, Vector3.new(0, -rig.sole, 0))
	end

	-- What it has in its hand.
	local holds = part:GetAttribute("Holds") :: string?
	local function palm(item: BasePart): CFrame -- its fingers hold the lower end, and it stands upright
		local at = (hand * CFrame.new(0, -7 * scale - item.Size.Y * 0.42, 0)).Position
		return CFrame.lookAlong(at, (root.LookVector * Vector3.new(1, 0, 1)).Unit)
	end
	if thrown then
		local zone = thrown :: BasePart
		local lands = zone:GetAttribute("Lands") :: number
		local item = now.holding or lump(zone:GetAttribute("Holds") :: string?)
		local one: Throw = { part = item, from = palm(item).Position, to = zone.Position, start = time + 0.18, lands = lands, spin = CFrame.Angles(0, math.random() * 6, 0) }
		throws[zone] = one
		one.fx = HugeFxCyclops.throw(now, one, zone:GetAttribute("Holds") or "Rock", zone:GetAttribute("Radius") or 7.5, function(t)
			return place(one, t)
		end)
		now.holding, now.holds, now.throwAt = nil, nil, time
		Sfx.at(now.at, "CyclopsThrow", 1, 260, 1, CHANNEL)
	elseif holds and time > (part:GetAttribute("Until") or 0) - 0.5 then -- it has reached the ground
		if not now.holding then
			now.holding, now.holds, now.own.got = lump(holds), holds, time
			HugeFxCyclops.pick(now, Vector3.new(hand.X, part.Position.Y, hand.Z), function()
				return now.holding and now.holding.Position
			end)
			Sfx.at(now.at, "CyclopsPick", 0.9, 180, 1, CHANNEL)
		end
	elseif not holds and now.holding then
		now.holding:Destroy()
		now.holding, now.holds = nil, nil
	end
	if now.holding then
		now.holding.CFrame = palm(now.holding)
	end
	if blind and not now.own.dizzy then
		HugeFxCyclops.blind(now, part:GetAttribute("Since") or time, part:GetAttribute("Until") or time + Huge.Eye.blind, function()
			return rig.joints.Head.frame
		end)
	elseif now.own.dizzy and not blind then
		HugeFxCyclops.sees(now)
	end
	now.own.dizzy = blind
	if blind and now.clock >= now.nextAt then
		now.nextAt = now.clock + 2.6
		Sfx.at(now.at, "CyclopsBlind", 0.9, 240, 1, CHANNEL)
	end
end

local function fly(time: number)
	for zone, one in throws do
		local t = (time - one.start) / math.max(0.2, one.lands - one.start)
		if t >= 1 or not zone.Parent then
			one.part:Destroy()
			if t < 1 and one.fx then -- it never came down
				GearFx.stop(one.fx)
			end
			if time > one.lands + 1 or not zone.Parent then
				throws[zone] = nil
			end
		elseif t > 0 then
			one.part.CFrame = CFrame.new(place(one, t)) * one.spin * CFrame.Angles(t * 7, t * 2, 0)
		end
	end
end

-- The haunted house ------------------------------------------------------------------------------------------------

local CORNERS = { "FR", "BL", "BR", "FL" } -- as the server counts them
local SHUTTERS = { ShutOutL = -1, ShutInR = -1, ShutInL = 1, ShutOutR = 1 } :: { [string]: number } -- modelled open, and the way they shut

local function house(now: Shown, time: number, dt: number)
	local rig, part, mode, scale = now.rig, now.part, now.mode, now.scale
	local index, map = part:GetAttribute("Index"), part.Parent
	local open = part:GetAttribute("Open") == true
	if mode == "Away" then
		for _, name in rig.order do
			HugeArt.hide(rig, name)
		end
		if not now.done.Away then
			HugeFxHouse.gone(now)
		end
		now.done.Away = 1
		return
	elseif now.done.Away then
		now.done.Away = nil
		now.at, now.yaw = part.Position, facing(part.CFrame.LookVector)
		now.low = 12
	end
	for _, zone in if map then map:GetChildren() else {} do
		local kind = if zone.Name == "Zone" and zone:GetAttribute("Giant") == index then zone:GetAttribute("Kind") else nil
		if kind == "Sit" or kind == "Lean" then
			local lands = zone:GetAttribute("Lands") or 0
			if time >= lands and lands > (now.own.sat or 0) then
				now.own.sat = lands
				HugeFxHouse.sit(now, (zone :: BasePart).Position, lands, zone:GetAttribute("Radius") or 8, kind == "Lean")
			end
		elseif kind == "Tread" then
			local foot = now.feet[CORNERS[zone:GetAttribute("Foot") or 1]]
			local lands = zone:GetAttribute("Lands") or 0
			if foot and lands > foot.lands then
				foot.from, foot.to, foot.lands, foot.swing = foot.at, (zone :: BasePart).Position, lands, 0.9
			end
		end
	end
	local walks = mode == "Walk" or mode == "Carry"
	local sits = mode == "Still" or mode == "Sleep" or mode == "Lean"
	now.lift = ease(now.lift, if walks and open then Huge.House.legs * scale elseif mode == "Stir" then 1.2 else 0, if mode == "Sit" then 2.4 else 2, dt)
	now.low = ease(now.low, 0, 2.2, dt) -- it slides up to the wall of a building
	local goal = part.Position
	now.at = if (now.at - goal).Magnitude > 60 then goal else now.at:Lerp(goal, 1 - math.exp((if sits then -9 else -1.9) * dt))
	now.yaw += wrap(facing(part.CFrame.LookVector) - now.yaw) * (1 - math.exp(-3 * dt))
	local shake = if mode == "Stir" then 1 elseif walks then 0.35 else 0
	local sway = CFrame.Angles(math.sin(now.clock * 17) * 0.02 * shake + (if walks then math.sin(now.clock * 2.5) * 0.05 else 0), 0, math.sin(now.clock * 21) * 0.03 * shake + (if walks then math.cos(now.clock * 2.5) * 0.06 else 0))
	local breath = if mode == "Sleep" then math.sin(now.clock * 1.4) * 0.12 else 0
	local body = CFrame.new(now.at + Vector3.yAxis * (now.lift + breath - now.low)) * CFrame.Angles(0, now.yaw, 0) * sway * (GearFx.stagger(part))
	rig.joints.Body.frame = body
	-- Its eyes are the shutters. Somebody who watches it long enough sees them blink.
	local blink = if now.clock % 4.1 < 0.22 then 1 else 0
	now.shut = ease(now.shut, if mode == "Sleep" then 1 elseif sits then blink else (if now.clock % 1.3 < 0.2 then 0.8 else 0), 22, dt)
	if blink == 1 and mode == "Still" and now.clock >= (now.done.Blink or 0) then
		now.done.Blink = now.clock + 2
		Sfx.at(now.at + Vector3.yAxis * 14, "HouseShutter", 0.5, 45, 1, CHANNEL)
	end
	for name, way in SHUTTERS do
		HugeArt.hang(rig, name, CFrame.Angles(0, way * 2.75 * now.shut, 0))
	end
	now.door = ease(now.door, if walks or mode == "Sit" then 0 else 1, 6, dt)
	HugeArt.hang(rig, "DoorL", CFrame.Angles(0, 1.95 * now.door, 0))
	HugeArt.hang(rig, "DoorR", CFrame.Angles(0, -1.95 * now.door, 0))
	-- The end of its carpet lies in front of the door, and hangs out like a tongue as soon as it stands.
	HugeArt.hang(rig, "Tongue", CFrame.Angles(-1.45 * (1 - math.clamp(now.lift / 7, 0, 1)) + (if walks then math.sin(now.clock * 5) * 0.18 - 0.15 else 0), 0, 0))
	HugeArt.hang(rig, "Chimney", CFrame.Angles(0, 0, math.sin(now.clock * 13) * 0.08 * shake))
	HugeFxHouse.breathe(now, mode)
	-- Four legs, and none at all while it pretends.
	for number, corner in CORNERS do
		local foot = now.feet[corner]
		local to = foot.to
		if to then
			local p = math.clamp(1 - (foot.lands - time) / foot.swing, 0, 1)
			if p >= 1 then
				foot.at, foot.to = to, nil
				thump(foot.at, 0.6, 110)
				HugeFxHouse.step(now, corner, foot.at)
			else
				foot.at = foot.from:Lerp(to, p * p * (3 - 2 * p)) + Vector3.yAxis * 8 * math.sin(p * math.pi)
			end
		elseif sits or mode == "Stir" then
			foot.at = part:GetAttribute("Leg" .. number) or foot.at
		end
		if now.lift > 1.5 then
			local upper, lower = "Leg" .. corner, "Shin" .. corner
			local hang = body * HugeArt.rest(rig, upper)
			local out = body:VectorToWorldSpace(rig.joints[upper].at * Vector3.new(1, 0, 1))
			HugeArt.leg(rig, upper, lower, hang, foot.at, if out.Magnitude > 0.1 then out.Unit else Vector3.zAxis, Vector3.new(0, -rig.sole, 0))
		else
			HugeArt.hide(rig, "Leg" .. corner)
			HugeArt.hide(rig, "Shin" .. corner)
		end
	end
	local rap = part:GetAttribute("Knock") or 0
	if rap > now.knock then
		now.knock = rap
		Sfx.at(now.at + Vector3.yAxis * 4, "HouseKnock", 1, 70, 1, CHANNEL)
	end
	if mode == "Sleep" and now.clock >= now.nextAt then
		now.nextAt = now.clock + 5
		Sfx.at(now.at + Vector3.yAxis * 6, "HouseSnore", 0.7, 80, 1, CHANNEL)
	elseif mode == "Stir" then
		thump(now.at, 0.5, 45)
	end
end

local DRAW = { Sandworm = worm, Cyclops = cyclops, HauntedHouse = house } :: { [string]: (Shown, number, number) -> () }

-- What one hears once, when it starts something else.
local function changed(now: Shown, mode: string, was: string)
	local body = BODIES[now.kind]
	if body and body.changed then
		body.changed(now, mode)
	elseif now.kind == "Cyclops" and mode == "Pick" then
		Sfx.at(now.at, "CyclopsGrunt", 0.9, 260, 1, CHANNEL)
	elseif now.kind == "HauntedHouse" and (mode == "Stir" or mode == "Lean") then
		Sfx.at(now.at, "HouseRise", 1, 150, 1, CHANNEL)
		if mode == "Stir" then
			HugeFxHouse.stir(now, now.part:GetAttribute("Since") or workspace:GetServerTimeNow())
		end
	elseif now.kind == "HauntedHouse" and was == "Stir" and (mode == "Walk" or mode == "Carry") then
		HugeFxHouse.rise(now, mode == "Walk")
	end
end

local function meet(part: BasePart): Shown
	local kind, scale = part:GetAttribute("Creature") :: string, part:GetAttribute("Scale") or 1
	local now: Shown = {
		rig = HugeArt.build(kind, scale), part = part, kind = kind, mode = "", at = part.Position, yaw = facing(part.CFrame.LookVector), clock = 0, feet = {}, scale = scale,
		own = {}, nextAt = 0, lift = if kind == "Sandworm" then -9 else 0, lean = 0, look = 0, shut = 0, door = 1, cover = 0, throwAt = -10, holding = nil, holds = nil, knock = workspace:GetServerTimeNow(), low = 0, done = {}, arc = nil,
	}
	for _, name in if kind == "Cyclops" then { "L", "R" } else {} do
		local at = (part:GetAttribute("Foot" .. name) :: Vector3?) or part.Position
		now.feet[name] = { from = at, at = at, to = nil, lands = 0, swing = SWING }
	end
	for number, name in if kind == "HauntedHouse" then CORNERS else {} do
		local at = (part:GetAttribute("Leg" .. number) :: Vector3?) or part.Position
		now.feet[name] = { from = at, at = at, to = nil, lands = 0, swing = SWING }
	end
	return now
end

local function part(now: Shown)
	local body = BODIES[now.kind]
	if body and body.part then
		body.part(now)
	elseif now.kind == "Sandworm" then
		HugeFxWorm.gone(now)
	elseif now.kind == "Cyclops" then
		HugeFxCyclops.gone(now)
	elseif now.kind == "HauntedHouse" then
		HugeFxHouse.gone(now)
	end
	HugeArt.destroy(now.rig)
	if now.holding then
		now.holding:Destroy()
	end
end

-- Whoever is in there ----------------------------------------------------------------------------------------------------

local function see(mine: Held, hidden: boolean)
	if hidden then -- every frame, because other scripts show their own character again
		for _, piece in mine.parts do
			piece.LocalTransparencyModifier = 1
		end
	elseif mine.hidden then
		for _, piece in mine.parts do
			piece.LocalTransparencyModifier = 0
		end
		for _, spark in mine.sparks do
			spark.Enabled = true
		end
		table.clear(mine.sparks)
	end
	mine.hidden = hidden
end

local function carry(player: Player, time: number)
	local what, mine = player:GetAttribute("Swallowed") :: string?, held[player]
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local body = if what then BODIES[what] else nil
	if not what or not HugeArt.has(what) or not root or not character then
		if mine then
			see(mine, false)
			held[player] = nil
			if player == Players.LocalPlayer then
				workspace.CurrentCamera.CameraSubject = character and character:FindFirstChildOfClass("Humanoid") :: any
			end
		end
		return
	end
	if not mine then
		local new: Held = { parts = {}, hidden = false, sparks = {}, flew = false }
		for _, item in character:GetDescendants() do
			if item:IsA("BasePart") then
				table.insert(new.parts, item)
			elseif item:IsA("ParticleEmitter") and item.Enabled and what == "Sandworm" then
				item.Enabled = false
				item:Clear()
				table.insert(new.sparks, item)
			end
		end
		held[player], mine = new, new
	end
	local own = mine :: Held
	local by: Shown? = nil
	for _, now in shown do
		if now.kind == what and now.part:GetAttribute("Index") == player:GetAttribute("HugeBy") then
			by = now
		end
	end
	local out, from, to = player:GetAttribute("HugeOut") :: number?, player:GetAttribute("HugeFrom") :: Vector3?, player:GetAttribute("HugeTo") :: CFrame?
	if out and from and to and time >= out then -- out and through the air
		if not own.flew then
			own.flew = true
			see(own, false)
			Sfx.at(from, if body then body.out or "HouseThrow" elseif what == "Sandworm" then "WormSpit" else "HouseThrow", 1, 150, nil, CHANNEL)
		end
		local t = math.clamp((time - out) / Huge.Fly, 0, 1)
		root.CFrame = CFrame.new(Huge.flight(from, to.Position, t)) * to.Rotation * CFrame.Angles(-t * math.pi * 2, 0, 0)
	elseif by then
		if body then
			local at = if body.seat then body.seat(by, player, time) else nil
			if at then
				root.CFrame = at
			end
		elseif what == "Sandworm" then
			see(own, true)
			if by.arc then
				root.CFrame = by.rig.joints.Head.frame
			end
		else -- between the table and the wall, and then the other way round
			local seat = player.UserId % 4
			local rock = by.clock * 2.5 + seat
			root.CFrame = by.rig.joints.Body.frame * CFrame.new((seat % 2 * 2 - 1) * 2.6 + math.sin(rock) * 1.2, 3.6 + math.abs(math.sin(rock * 2)) * 0.7, (seat // 2 * 2 - 1) * 2.2) * CFrame.Angles(0, rock * 0.3, math.sin(rock) * 0.3)
		end
	end
end

local function draw(dt: number)
	local time = workspace:GetServerTimeNow()
	local map = workspace:FindFirstChild("ContractMap")
	for item, now in shown do
		if not item:IsDescendantOf(workspace) then
			part(now)
			shown[item] = nil
		end
	end
	local near = false
	for _, item in if map then map:GetChildren() else {} do
		if item.Name == "Huge" and item:IsA("BasePart") and HugeArt.has(item:GetAttribute("Creature") or "") and item:GetAttribute("Mode") then
			local now = shown[item]
			if not now then
				now = meet(item)
				shown[item] = now
			end
			now.clock += dt
			local mode = item:GetAttribute("Mode") :: string
			if mode ~= now.mode then
				local was = now.mode
				now.mode = mode
				changed(now, mode, was)
			end
			local body = BODIES[now.kind]
			;(if body then body.draw else DRAW[now.kind])(now, time, dt)
			HugeArt.draw(now.rig)
			near = near or (body ~= nil and body.busy[mode] == true) or mode == "Hunt" or mode == "Rise" or mode == "Arc" or mode == "Pick" or mode == "Aim" or mode == "Blind" or mode == "Stir"
		end
	end
	HugeController.Near = near
	if next(throws) then
		fly(time)
	end
	for _, player in Players:GetPlayers() do
		carry(player, time)
	end
end

function HugeController.Start()
	RunService.Stepped:Connect(function()
		for player, mine in held do -- nobody it has stands there as if they were falling
			local character, what = player.Character, player:GetAttribute("Swallowed") :: string?
			local body = if what then BODIES[what] else nil
			if character and not mine.hidden then
				Poses.apply(character, if mine.flew then Poses.Ball elseif body and body.pose then body.pose else Poses.Surf, 1)
			end
		end
	end)
	RunService.PreRender:Connect(draw)
	Players.PlayerRemoving:Connect(function(player)
		held[player] = nil
	end)
end

return HugeController
