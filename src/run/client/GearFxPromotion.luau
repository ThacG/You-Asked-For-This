--!strict
-- The promotion, see vfx/GearPromotion/BRIEF.md. A letter, two jolts, one breath, and then somebody is six times as tall. The server jumps to
-- the full size at the hit and back at the end, everything in between is drawn here: every screen scales the body itself.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Client = script.Parent
local Film = require(Client:WaitForChild("GearFilm"))
local Fx = require(Client:WaitForChild("GearFx"))
local Hands = require(Client:WaitForChild("Controllers"):WaitForChild("HandsController"))
local Poses = require(Client:WaitForChild("Poses"))
local Shock = require(Client:WaitForChild("GearFxShock"))

local GearFxPromotion = {}

local V, CF, A, N = Vector3.new, CFrame.new, CFrame.Angles, NumberRange.new
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local PAPER, GOLD, WHITE = Color3.fromHex("F4E9CF"), Color3.fromHex("FFD58A"), Color3.new(1, 1, 1)
local JOLTS = { -0.7, -0.4 } -- seconds before the hit
local SHRINKS, COVERS = 1.5, 1.5 -- seconds of getting small, and how long the tie lies there
local FILM = 1.35 -- seconds after the hit, when the view is back in the own eyes
local PRINTS, LIES = 8, 6 -- footprints at once, and for how long
local LINKS = 9 -- of the tie
local span, soft, out, keys, roll = Fx.span, Fx.soft, Fx.out, Fx.keys, Fx.roll

GearFxPromotion.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow
GearFxPromotion.Thump = function(_: number) end -- shakes the view, set by MoodController

-- Reading, a jolt, holding the breath, the break, the knees, and the own hands
local READS = {
	Root = CFrame.identity, Waist = A(-0.1, 0, 0), Neck = A(-0.28, 0, 0), LeftHip = A(0.04, 0, -0.05), RightHip = A(-0.04, 0, 0.05), LeftKnee = A(-0.05, 0, 0), RightKnee = A(-0.05, 0, 0), LeftAnkle = CFrame.identity, RightAnkle = CFrame.identity,
	LeftShoulder = A(0.75, 0, 0.18), RightShoulder = A(0.75, 0, -0.18), LeftElbow = A(1.15, 0, 0), RightElbow = A(1.15, 0, 0),
} :: Poses.Pose
local JOLTED = {
	Root = CF(0, -0.18, 0), Waist = A(0.28, 0, 0), Neck = A(0.3, 0, 0), LeftHip = A(0.35, 0, -0.28), RightHip = A(0.1, 0, 0.3), LeftKnee = A(-0.5, 0, 0), RightKnee = A(-0.4, 0, 0), LeftAnkle = A(0.15, 0, 0.24), RightAnkle = A(0.3, 0, -0.26),
	LeftShoulder = A(-0.25, 0, -1.05), RightShoulder = A(-0.25, 0, 1.05), LeftElbow = A(0.75, 0, 0), RightElbow = A(0.75, 0, 0),
} :: Poses.Pose
local HOLDS = {
	Root = CF(0, -0.72, 0), Waist = A(-0.42, 0, 0), Neck = A(0.62, 0, 0), LeftHip = A(1.15, 0, -0.2), RightHip = A(0.95, 0, 0.22), LeftKnee = A(-1.55, 0, 0), RightKnee = A(-1.5, 0, 0), LeftAnkle = A(0.42, 0, 0.16), RightAnkle = A(0.55, 0, -0.18),
	LeftShoulder = A(0.6, 0, 0.35), RightShoulder = A(0.6, 0, -0.35), LeftElbow = A(1.5, 0, 0), RightElbow = A(1.5, 0, 0),
} :: Poses.Pose
local BREAKS = {
	Root = CF(0, 0.06, 0), Waist = A(0.26, 0, 0), Neck = A(0.22, 0, 0), LeftHip = A(0.1, 0, -0.3), RightHip = A(-0.1, 0, 0.3), LeftKnee = A(-0.08, 0, 0), RightKnee = A(-0.08, 0, 0), LeftAnkle = A(0, 0, 0.28), RightAnkle = A(0, 0, -0.28),
	LeftShoulder = A(2.3, 0, -0.75), RightShoulder = A(2.3, 0, 0.75), LeftElbow = A(0.35, 0, 0), RightElbow = A(0.35, 0, 0),
} :: Poses.Pose
local SINKS = {
	Root = CF(0, -0.5, 0) * A(-0.1, 0, 0), Waist = A(-0.25, 0, 0), Neck = A(0.05, 0, 0), LeftHip = A(0.95, 0, -0.34), RightHip = A(0.7, 0, 0.36), LeftKnee = A(-1.2, 0, 0), RightKnee = A(-1.1, 0, 0), LeftAnkle = A(0.3, 0, 0.3), RightAnkle = A(0.45, 0, -0.3),
	LeftShoulder = A(0.7, 0, -0.95), RightShoulder = A(0.7, 0, 0.95), LeftElbow = A(0.6, 0, 0), RightElbow = A(0.6, 0, 0),
} :: Poses.Pose
local LOOKS = {
	Root = CF(0, -0.05, 0), Waist = A(-0.05, 0, 0), Neck = A(-0.22, 0, 0), LeftHip = A(0.22, 0, -0.2), RightHip = A(-0.12, 0, 0.2), LeftKnee = A(-0.2, 0, 0), RightKnee = A(-0.12, 0, 0), LeftAnkle = A(0, 0, 0.18), RightAnkle = A(0.2, 0, -0.18),
	LeftShoulder = A(1.1, 0, -0.42), RightShoulder = A(1.1, 0, 0.42), LeftElbow = A(1.0, 0, 0), RightElbow = A(1.0, 0, 0),
} :: Poses.Pose

type Print = { part: BasePart, sign: Decal, at: number, size: number, plates: { Shock.Plate } }
type Show = { size: number, steps: { any }, shrink: number?, off: number? }
local shows: { [number]: Show } = {}
local posing: { [number]: (Model) -> () } = {}
local steady: { [Player]: RBXScriptConnection } = {}

local function name(by: number): string
	return `Promotion {by}`
end

-- A body that has been scaled -------------------------------------------------------------------------------------------------------------

-- Roblox scales how far an animation moves the whole body twice: a giant six times as tall sways 36 times as far and is beside itself. So
-- every screen takes one of them back, before anything else poses the body.
local function hold(player: Player)
	if steady[player] then
		return
	end
	local last: CFrame?, joint: any = nil, nil
	steady[player] = RunService.Stepped:Connect(function()
		local character = player.Character
		if not character or not character.Parent then
			return
		end
		if not joint or not joint.Parent or not joint:IsDescendantOf(character) then
			joint = character:FindFirstChild("Root", true)
			joint = if joint and joint:IsA("AnimationConstraint") then joint else nil
		end
		local scale = character:GetScale()
		if joint and scale > 1.05 and joint.Transform ~= last then -- the same one again when the animation was not worked out in this frame
			local is = joint.Transform
			joint.Transform = CF(is.Position / scale) * is.Rotation
		end
		local pose = posing[player.UserId]
		if pose then
			pose(character)
		end
		last = joint and joint.Transform
	end)
end
function GearFxPromotion.Gone(player: Player)
	if steady[player] then
		steady[player]:Disconnect()
		steady[player] = nil
	end
end
-- Also for somebody who came while it was already going on.
function GearFxPromotion.Watch(player: Player)
	local character = player.Character
	if (player:GetAttribute("Promoted") or 1) > 1.05 or posing[player.UserId] then
		hold(player)
	elseif steady[player] and (not character or character:GetScale() < 1.05) then
		GearFxPromotion.Gone(player)
	end
end

-- How much higher the own eyes are than where Roblox puts them: at the head of the giant, or lower where the ceiling or a door frame is in the
-- way. Asked in every frame by MoodController.
local eyes = 0
function GearFxPromotion.Eyes(dt: number): number
	local me = Players.LocalPlayer
	local size = (me and me:GetAttribute("Promoted") or 1) :: number
	local root = size > 1.05 and me.Character and me.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		eyes = 0
		return 0
	end
	local sits = 1.5 + (root.Size.Y - 2) / 2 -- where Roblox has them, above the middle of the body
	local want = 0.5 * (size - 1)
	local moves = root.AssemblyLinearVelocity * FLAT
	local ahead = if moves.Magnitude > 2 then moves.Unit else Vector3.zero
	for i = 0, 2 do
		local hit = Fx.ray(root.Position + ahead * 1.6 * i, UP * (sits + want + 1.6))
		if hit then
			want = math.min(want, hit.Distance - 1.6 - sits)
		end
	end
	eyes += (want - eyes) * (1 - math.exp((if want < eyes then -22 else -6) * dt))
	return eyes
end

-- How many times as tall. t: since the hit. over: how far it may shoot past it without going through the roof.
local function grown(t: number, size: number, over: number, calm: boolean): number
	if calm then
		return 1 + (size - 1) * soft(span(t, -0.7, 0.15))
	end
	return 1 + (size - 1) * keys(t, { -0.75, 0, -0.7, -0.03, -0.63, 0.135, -0.56, 0.1, -0.44, 0.1, -0.4, 0.07, -0.33, 0.37, -0.25, 0.3, -0.15, 0.3, -0.02, 0.24, 0.11, over, 0.21, 0.955, 0.3, 1 })
end
local function shrunk(u: number, size: number, calm: boolean): number -- u: since it began
	if calm then
		return 1 + (size - 1) * (1 - soft(span(u, 0, SHRINKS)))
	end
	return 1 + (size - 1) * keys(u, { 0, 1, 0.08, 1.05, 0.34, 0.7, 0.44, 0.78, 0.74, 0.42, 0.84, 0.5, 1.1, 0.16, 1.2, 0.24, 1.42, 0, SHRINKS, 0 })
end

-- The tie: points that hang on each other -------------------------------------------------------------------------------------------------

type Rope = { at: { Vector3 }, was: { Vector3 }, left: number, long: number }
local function rope(from: Vector3, long: number): Rope
	local one: Rope = { at = {}, was = {}, left = 0, long = long }
	for i = 1, LINKS + 1 do
		one.at[i] = from - UP * long * (i - 1)
		one.was[i] = one.at[i]
	end
	return one
end
local STEP = 1 / 90
-- hangs: where it is tied, nil: nowhere any more. stiff: how much all of it goes along when that place moves. long: of one piece. push: what the wind does to it. body: nothing goes through it.
local function swing(one: Rope, dt: number, hangs: Vector3?, long: number, push: Vector3, body: CFrame, size: number, floor: number, stiff: number)
	local more = long / one.long
	if hangs and math.abs(more - 1) > 0.001 then -- it grows with the body, or it would crumple up at the neck
		local top = one.at[1]
		for i, at in one.at do
			one.at[i], one.was[i] = top + (at - top) * more, top + (one.was[i] - top) * more
		end
	end
	one.long = long
	if hangs and stiff > 0 then
		local moved = (hangs - one.at[1]) * stiff
		for i, at in one.at do
			one.at[i], one.was[i] = at + moved, one.was[i] + moved
		end
	end
	one.left = math.min(one.left + dt, 0.1)
	while one.left >= STEP do
		one.left -= STEP
		for i, at in one.at do
			local was = one.was[i]
			one.was[i] = at
			one.at[i] = at + (at - was) * 0.985 + (push * (0.35 + 0.65 * i / #one.at) - UP * 60) * STEP * STEP
		end
		for _ = 1, 6 do
			if hangs then
				one.at[1] = hangs
			end
			for i = 1, #one.at - 1 do
				local way = one.at[i + 1] - one.at[i]
				local gap = way.Magnitude
				local fix = way * ((gap - long) / math.max(gap, 0.01)) / 2
				if i == 1 and hangs then
					one.at[2] -= fix * 2
				else
					one.at[i] += fix
					one.at[i + 1] -= fix
				end
			end
		end
		for i, at in one.at do
			local here = body:PointToObjectSpace(at)
			if hangs and here.Z > -0.74 * size and here.Z < 0.9 * size and math.abs(here.X) < 1.05 * size and here.Y > -2.9 * size then
				at = body:PointToWorldSpace(V(here.X, here.Y, -0.74 * size))
			end
			one.at[i] = if at.Y < floor then V(at.X, floor, at.Z) else at
		end
	end
end

-- The use ----------------------------------------------------------------------------------------------------------------------------------

-- Lies flat here with its upper edge towards `way`.
local function flatly(at: Vector3, way: Vector3): CFrame
	return CFrame.lookAlong(at, -way)
end

function GearFxPromotion.Cast(event: any)
	local calm, heard = Fx.calm(), GearFxPromotion.Sound
	local lite = calm or Fx.few(10) < 7
	local by, me = Players:GetPlayerByUserId(event.by), Players.LocalPlayer
	local mine = by ~= nil and by == me
	local key = name(event.by)
	local stops = event.stops or event.when + 8
	local base, over = event.scale or 1, event.over or 1
	local show: Show = { size = event.size or 6, steps = {}, shrink = nil, off = nil }
	local cast: Fx.Cast
	local most = show.size

	local badge, letter, knot, tip: Fx.Model
	local pieces: { Fx.Model }, buttons: { Fx.Model }, clouds: { { model: Fx.Model, at: Vector3, turn: number, far: number, high: number, free: boolean, look: number } } = {}, {}, {}
	local tie: Rope?
	local crack: BasePart, cracks: Decal
	local warn: BasePart, warns: Decal
	local lamp: PointLight
	local ring: (number, number, number, number) -> ()
	local plates: { Shock.Plate } = {}
	local prints: { Print } = {}
	local tint = WHITE
	local seenSteps = 0
	local built = false
	local lastRoot: CFrame? = nil
	local lastStep, stepAt = event.at :: Vector3, 0
	local nextFoot = 2

	local function build()
		built = true
		badge, letter = Shock.bring(cast, "GearPromotionBadge", V(2.2, 2.2, 0.5), GOLD), Shock.bring(cast, "GearPromotionLetter", V(1.6, 2, 0.1), PAPER)
		knot, tip = Shock.bring(cast, "GearPromotionKnot", V(1.4, 1, 0.5), Color3.fromHex("8E2436")), Shock.bring(cast, "GearPromotionTip", V(1, 1, 0.15), Color3.fromHex("8E2436"))
		for i = 1, LINKS - 1 do
			pieces[i] = Shock.bring(cast, "GearPromotionTie", V(1, 1, 0.15), Color3.fromHex("8E2436"))
		end
		for i = 1, if calm then 1 else 3 do
			buttons[i] = Shock.bring(cast, "GearPromotionButton", V(1.2, 1.2, 0.2), GOLD)
		end
		for i = 1, if lite then 3 else 6 do
			clouds[i] = { model = Shock.bring(cast, if i % 2 == 0 then "GearPromotionCloudA" else "GearPromotionCloudB", V(9, 3.4, 0.9), PAPER), at = event.at, turn = i / (if lite then 3 else 6) * math.pi * 2, far = 1.7 + 1.1 * roll(cast.seed, i), high = 1.0 + 0.75 * roll(cast.seed, i + 9), free = true, look = 0 }
		end
		tint = Shock.floor(event.at, 5)
		tint = tint:Lerp(Color3.fromHex("C9C4BC"), math.clamp(0.75 - math.max(tint.R, tint.G, tint.B), 0, 0.5)) -- broken asphalt is not black
		crack, warn = Fx.part(cast, "Crack", V(1, 0.05, 1), WHITE), Fx.part(cast, "Warn", V(1, 0.05, 2), WHITE)
		crack.Transparency, warn.Transparency = 1, 1
		cracks, warns = Fx.picture(crack, "PromoCrack", Enum.NormalId.Top), Fx.picture(warn, "PromoWarn", Enum.NormalId.Top)
		lamp = Fx.light(cast, Color3.fromHex("FFDDA8"), 34)
		ring = Shock.dust(cast, event.at + UP * 0.1, tint, lite)
		plates = Shock.ring(cast, event.at, 1.35 * show.size, if lite then 7 else 12, tint)
	end

	-- The film: from the floor in front of somebody who keeps getting taller, and up into their eyes
	local filmed, tried = false, false
	local seat: Film.Side? = nil
	local function shoot(t: number, root: BasePart, scale: number)
		if not tried then
			tried = true
			filmed = t < -0.3 and Film.begin(key)
		end
		if not filmed or not Film.on(key) then
			return
		end
		local feet = event.at :: Vector3
		local face = root.CFrame.LookVector * FLAT
		face = if face.Magnitude > 0.1 then face.Unit else Vector3.zAxis
		seat = seat or Film.side(feet + UP * 2, face, 4.6 * show.size, 0, { 0.3, -0.3, 0.7, -0.7, 0, 1.2, -1.2, 1.9, -1.9, 2.6 })
		local way = (seat :: Film.Side).way
		local top = feet + UP * 4.55 * base * scale -- where the head is
		local eyes = CFrame.lookAlong(feet + UP * 4.5 * base * show.size, face)
		if t >= FILM then
			Film.wake(key, eyes.Position, eyes.Position + face)
			Film.home()
			return
		end
		Film.body(true)
		local far = math.min(4.7 * scale ^ 0.9 + 0.8, (seat :: Film.Side).far)
		local kick = if t < 0 then 0 else keys(t, { 0, 1, 0.35, 0.45, 0.8, 0.1, 1, 0 })
		for _, at in JOLTS do
			kick = math.max(kick, if t >= at then 0.4 * (1 - span(t, at, at + 0.16)) else 0)
		end
		local n = math.floor(t * 34)
		local shake = V(roll(1, n) - 0.5, roll(2, n) - 0.5, roll(3, n) - 0.5) * 0.5 * kick
		local low = feet + way * far + UP * (1.1 + 0.12 * (scale - 1)) + shake
		local look = feet:Lerp(top, if t < 0 then 0.72 else 0.66)
		local cf = CFrame.lookAt(low, look) * A(0, 0, 0.09 * soft(span(t, -0.1, 0.1)) * (1 - span(t, 0.9, 1.2)))
		if t < -0.45 then
			cf = CFrame.lookAlong(feet + UP * 4.5 * base, face):Lerp(cf, soft(span(t, -0.88, -0.52)))
		elseif t > 0.95 then -- and up it goes
			local u = soft(span(t, 0.95, FILM - 0.03))
			local rises, comes = out(u, 2), u ^ 2.2
			local arc = V(0, low.Y + (eyes.Position.Y + 2.5 * show.size * math.sin(u * math.pi) - low.Y) * rises, 0) + low:Lerp(eyes.Position, comes) * FLAT
			cf = CFrame.lookAt(arc, look:Lerp(eyes.Position + face * 20, u ^ 3)):Lerp(eyes, soft(span(u, 0.6, 1)))
			Film.body((arc - eyes.Position).Magnitude > 1.5 * show.size)
		end
		Film.to(cf.Position, cf.Position + cf.LookVector, 66 + 12 * kick)
	end

	cast = Fx.start(key, event.when, stops - event.when + SHRINKS + COVERS + 1, function(t, dt)
		local clock = event.when + t
		local character = by and by.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local torso = character and (character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")) :: BasePart?
		if not built then
			build()
		end
		local ends = show.shrink
		if show.off and clock > show.off + (if ends then COVERS + 0.2 else 0.5) or ends and clock > ends + COVERS + 0.3 then
			Fx.stop(key)
			return
		end
		local gone = show.off ~= nil and ends == nil
		local shut = if gone then span(clock, show.off :: number, (show.off :: number) + 0.35) else 0
		-- How tall, and the body with it
		local shrinks = if ends then clock - (ends - SHRINKS) else -1
		local scale = if ends then shrunk(shrinks, show.size, calm) else grown(t, show.size, over, calm)
		if character and not gone and (t < 0.45 or ends and clock < (ends :: number) + 0.1) then
			if math.abs(character:GetScale() - base * scale) > 0.002 then
				character:ScaleTo(base * scale)
			end
		end
		if root then
			lastRoot = root.CFrame
		end
		local stands = lastRoot or CF(event.at + UP * 3)
		if mine and not calm and root and not show.off and t < FILM + 0.3 then
			shoot(t, root, scale)
		else
			Film.cut(key)
		end
		local camera = workspace.CurrentCamera
		local eye = if camera then camera.CFrame.Position else Vector3.zero
		local own = mine and Fx.own(by) and not Film.on(key)
		local full = most * base
		local size = base * scale
		local look, right = stands.LookVector, stands.RightVector
		local feet = stands.Position - UP * (if size > 0 then 2.95 * size else 3)

		-- The letter, and the badge that comes out of it
		Fx.beat(cast, t, -0.98, "letter", function()
			heard("PrLetter", stands.Position, 0.8, 50)
		end)
		local front = if torso then torso.CFrame * CF(0, 0, -torso.Size.Z / 2) else stands
		if t < -0.35 and not own and not gone then
			local opens, flies = soft(span(t, -1, -0.86)), span(t, JOLTS[1], -0.36)
			Fx.set(letter, front * CF(0.9 * flies, 0.1 * size + 2.4 * out(flies), -0.85 - 0.9 * flies) * A(-0.55 + 5 * flies, 0, 4 * flies), V(0.66, 0.66 * opens, 0.66) * (1 - soft(span(t, -0.5, -0.36))), 0)
		else
			Fx.hide(letter)
		end
		local pins = span(t, JOLTS[1] - 0.06, JOLTS[1] + 0.08)
		local left = (stops - clock)
		local blinks = if left < 1.6 and not ends then 1 + 0.2 * math.max(0, math.sin((1.6 - left) * 2.5 * math.pi * 2)) else 1
		if torso and not own and pins > 0 and not (ends and clock > ends) and shut < 1 then
			local w = torso.Size
			Fx.set(badge, torso.CFrame * CF(-w.X * 0.27 * soft(pins), w.Y * 0.16, -w.Z / 2 - 0.10 * size - 1.2 * (1 - soft(pins))) * A(0, 0, (1 - out(pins)) * 5), Vector3.one * size * 0.27 * blinks * Fx.over(pins, 2.6) * (1 - shut), 0)
		else
			Fx.hide(badge)
		end
		lamp.Parent = if lamp.Parent ~= cast.anchor and lamp.Parent then lamp.Parent else Fx.spot(cast, stands)
		;(lamp.Parent :: Attachment).WorldPosition = (front * CF(0, 0.2 * size, -1.6 * size)).Position
		Fx.knock(lamp, t, { JOLTS[1], 0.8, JOLTS[1] + 0.1, 0.2, JOLTS[2], 1.1, JOLTS[2] + 0.1, 0.3, -0.15, 0, 0, 2.4, 0.07, 1.2, 0.18, 0.7, 0.45, 0.25, 0.7, 0 })

		-- The tie. It keeps the size of the giant, and so it is the last thing that comes down
		local wears = if ends and clock > ends - 0.25 then nil else true
		local wide = if ends then full * math.max(0.55, 1 - 0.3 * span(shrinks, 0, SHRINKS)) else size
		if torso and pins > 0 and (not wears or shut < 1) then
			local neck = (torso.CFrame * CF(0, torso.Size.Y * 0.37, -torso.Size.Z / 2 - 0.14 * size)).Position
			local long = wide * 0.33
			local hang = tie or rope(neck, long)
			tie = hang
			local blow = if calm then Vector3.zero else (right * 210 * math.sin(t * 9) + UP * 240 + look * 60) * keys(t, { 0, 0, 0.03, 1, 0.5, 0.75, 1.2, 0.3, 1.5, 0 })
			blow += if ends and not calm then right * 120 * math.sin(shrinks * 13) + UP * 90 else Vector3.zero
			blow += right * 7 * math.sin(clock * 1.9) + look * 4 * math.sin(clock * 2.7)
			swing(hang, dt, if wears then neck else nil, long, if wears then blow else Vector3.zero, stands, size, feet.Y + 0.12 + (if wears then 0 else 0.2), if t < 0 then 1 else 0)
			local after = if ends then 1 - soft(span(clock, (ends :: number) + COVERS - 0.35, (ends :: number) + COVERS)) else 1 - shut
			local before = math.min(1, pins * 1.5)
			local w = wide * 0.32 * after * before
			for i = 1, LINKS do
				local a, b = hang.at[i], hang.at[i + 1]
				local model = if i == LINKS then tip else pieces[i]
				local up = a - b
				if after <= 0 or ((a + b) / 2 - eye).Magnitude < 0.55 * wide or (own and i < 3) then
					Fx.hide(model)
				else
					up = if up.Magnitude > 0.01 then up.Unit else UP
					local side = up:Cross(-look + UP * 0.02)
					side = if side.Magnitude > 0.15 then side.Unit else (up:Cross(right):Cross(up)).Unit
					Fx.set(model, CFrame.fromMatrix(a, side, up), V(w, math.max(0.05, (a - b).Magnitude) * (if i == LINKS then 1.15 else 1.03), w * 0.9), 0)
				end
			end
			if own or after <= 0 then
				Fx.hide(knot)
			else
				local first = hang.at[1]
				Fx.set(knot, if wears then torso.CFrame.Rotation + first else CFrame.lookAlong(first, look) * A(0.9, 0, 0.3), Vector3.one * w * 0.95, 0)
			end
		end
		if ends then
			Fx.beat(cast, clock, ends + 0.2, "tie", function()
				heard("PrTie", feet, 0.8, 60)
				Fx.throw(Fx.spot(cast, CF(feet + UP * 0.4)), "HugeDust", 5, { Color = tint:Lerp(WHITE, 0.5), EmissionDirection = Enum.NormalId.Top, Speed = N(5, 11), SpreadAngle = Vector2.new(85, 85), Drag = 4, Lifetime = N(0.5, 0.9), Size = Fx.swell(0.6, 1.8, 2.2, 0.3) })
			end)
		end

		-- The jolts and the hit
		for i, at in JOLTS do
			Fx.beat(cast, t, at, `jolt {i}`, function()
				heard("PrGrow", stands.Position, 0.6 + 0.2 * i, 60 + 30 * i)
				GearFxPromotion.Thump(math.clamp(0.5 + 0.1 * i - (eye - stands.Position).Magnitude / 60, 0, 1))
				if not calm then
					local spot = Fx.spot(cast, CF(event.at + UP * 0.5))
					Fx.throw(spot, "HugeDust", 4 + 2 * i, { Color = tint:Lerp(WHITE, 0.5), EmissionDirection = Enum.NormalId.Top, Speed = N(8 * i, 15 * i), SpreadAngle = Vector2.new(86, 86), Drag = 4, Lifetime = N(0.45, 0.8), Size = Fx.swell(0.5 * i, 1.5 * i, 1.8 * i, 0.3) })
					Fx.throw(spot, "HugeClods", 5 * i, { Color = tint:Lerp(WHITE, 0.15), EmissionDirection = Enum.NormalId.Top, Speed = N(10, 24), SpreadAngle = Vector2.new(60, 60), Acceleration = UP * -60, RotSpeed = N(-260, 260), Lifetime = N(0.4, 0.8), Size = Fx.swell(0.2, 0.42, 0.3, 0.3) })
				end
			end)
		end
		local opens = full * (if calm then 5.4 * soft(span(t, -0.1, 0.3)) else keys(t, { JOLTS[1], 0, JOLTS[1] + 0.06, 1.1, JOLTS[2], 1.15, JOLTS[2] + 0.07, 2.3, 0, 2.35, 0.09, 5.6, 0.2, 5.9 }))
		crack.Size, crack.CFrame = V(math.max(0.1, opens), 0.05, math.max(0.1, opens)), CF(event.at + UP * 0.14) * A(0, event.when % 6, 0)
		cracks.Transparency = if opens <= 0.1 then 1 else math.max(shut, soft(span(t, 5, 6.5)))
		Fx.beat(cast, t, 0, "hit", function()
			heard("PrBoom", event.at, 1, 260)
			GearFxPromotion.Thump(math.clamp(1.4 - (eye - event.at).Magnitude / 90, 0, 1))
			if mine then
				Fx.ink(cast, event.at + UP * 8)
			end
			if not calm then
				local dust = tint:Lerp(Color3.fromHex("FFF1DC"), 0.68)
				local lens = if seat and Film.on(key) then seat.way else nil -- nothing of it in front of the lens
				for i = 1, 6 do
					local away = CFrame.Angles(0, i * math.pi / 3 + 0.4, 0).LookVector
					if lens and away:Dot(lens) > 0.55 then
						continue
					end
					local spot = Fx.spot(cast, CFrame.lookAlong(event.at + away * full * 0.9 + UP * 0.8, (away + UP * 0.16).Unit))
					for _, art in { "HugeDust", "HugeDustB" } do
						Fx.throw(spot, art, 3, { Color = dust, EmissionDirection = Enum.NormalId.Front, Speed = N(5 * full, 9 * full), SpreadAngle = Vector2.new(38, 10), Drag = 3.4, Lifetime = N(0.9, 1.6), Size = Fx.swell(0.2 * full, 0.5 * full, 0.6 * full, 0.3) })
					end
					Fx.throw(spot, "HugeClods", 5, { Color = tint:Lerp(WHITE, 0.1), EmissionDirection = Enum.NormalId.Front, Speed = N(20, 50), SpreadAngle = Vector2.new(40, 50), Acceleration = UP * -70, RotSpeed = N(-260, 260), Lifetime = N(0.6, 1.2), Size = Fx.swell(0.4, 0.95, 0.6, 0.3) })
				end
				Fx.throw(Fx.spot(cast, CF(event.at + UP * 2)), "GearScrap", 22, { Color = PAPER, EmissionDirection = Enum.NormalId.Top, Speed = N(14, 46), SpreadAngle = Vector2.new(70, 70), Drag = 1.6, Acceleration = UP * -9, Lifetime = N(1.4, 2.8), Size = Fx.swell(0.6, 1.2, 0.7, 0.3) })
			end
		end)
		Shock.stand(plates, if gone then 99 else t, 4.6, calm)
		ring(1.2 * full + (if Film.on(key) then 2 else 3.4) * full * out(span(t, 0, 1)), 0.11 * full, if t < 0 or calm then 1 else 0.15 + 0.85 * soft(span(t, 0.3, 1.1)), t * 0.3)

		-- Torn clouds at the height of the knees, which are slower than whoever wades through them
		local lives = soft(span(t, 0.25, 0.9)) * (if ends then 1 - soft(span(shrinks, 0.3, 1.1)) else 1) * (1 - shut) * (if show.size > 2.6 then 1 else 0)
		for i, cloud in clouds do
			cloud.turn += dt * 0.16 * (if i % 2 == 0 then 1 else -1)
			local to = feet + V(math.sin(cloud.turn), 0, math.cos(cloud.turn)) * cloud.far * full + UP * (cloud.high * full + 0.5 * math.sin(clock * 0.9 + i * 2))
			cloud.at = cloud.at:Lerp(to, if lives <= 0 or t < 0.3 then 1 else 1 - math.exp(-1.7 * dt))
			if clock > cloud.look then -- never half in a wall
				cloud.look = clock + 0.2 + 0.05 * i
				cloud.free = Fx.ray(stands.Position, (cloud.at - stands.Position) * 1.25) == nil
			end
			local is = (cloud :: any).is or 0
			is += ((if cloud.free then 1 else 0) - is) * (1 - math.exp(-6 * dt))
			;(cloud :: any).is = is
			local w = lives * is * full / 6
			local away = cloud.at - eye
			if w < 0.03 or away.Magnitude < 5 then
				Fx.hide(cloud.model)
			else
				Fx.set(cloud.model, CFrame.lookAlong(cloud.at, (-away * FLAT + V(0.01, 0, 0)).Unit) * A(0, 0.25 * math.sin(i * 3), 0.05 * math.sin(clock * 0.8 + i)), V(w, w * (0.9 + 0.1 * math.sin(clock + i)), w), 0)
			end
		end

		-- Every step: a print, slabs at its edge, and dust to the side
		while seenSteps < #show.steps do
			seenSteps += 1
			local step = show.steps[seenSteps]
			if seenSteps > 1 or t > 0.5 then
				local moved = (step.at - lastStep) * FLAT
				local way = if moved.Magnitude > 2 and root and root.AssemblyLinearVelocity.Magnitude > 2 then (root.AssemblyLinearVelocity * FLAT + V(0, 0, 0.001)).Unit else look
				local s = step.size * base
				local side = way:Cross(UP) * (if step.foot == 1 then -1 else 1)
				local index = (seenSteps - 1) % PRINTS + 1
				local one = prints[index]
				if not one then
					local part = Fx.part(cast, "Print", V(s * 0.75, 0.05, s * 1.5), WHITE)
					part.Transparency = 1
					one = { part = part, sign = Fx.picture(part, "PromoSole", Enum.NormalId.Top), at = 0, size = 1, plates = {} }
					prints[index] = one
				end
				for _, plate in one.plates do
					for _, piece in plate.model.pieces do
						piece.part:Destroy()
					end
				end
				table.clear(one.plates)
				one.at, one.size = clock, s
				one.part.CFrame = flatly(step.at + UP * (0.15 + 0.004 * index), way)
				for i = 1, if lite then 0 elseif seenSteps % 2 == 0 then 4 else 3 do
					local turn = CFrame.Angles(0, (i - 2.4) * 0.85, 0):VectorToWorldSpace(side)
					one.plates[i] = Shock.plate(cast, step.at + turn * s * 0.5 + way * s * 0.55 * turn:Dot(way), turn, 0.13 * s * (0.8 + 0.5 * roll(seenSteps, i)), 0.02, seenSteps * 5 + i, tint)
				end
				heard("PrStep", step.at, 0.85, 150)
				GearFxPromotion.Thump(if own then 0.5 else math.clamp(0.9 - (eye - step.at).Magnitude / 70, 0, 1))
				if not calm then
					local dust = Fx.ground(step.at + UP).color:Lerp(WHITE, 0.5)
					local spot = Fx.spot(cast, CFrame.lookAlong(step.at + side * s * 0.4 + UP * 0.5, (side + UP * 0.25).Unit))
					for _, art in { "HugeDust", "HugeDustB" } do
						Fx.throw(spot, art, 3, { Color = dust, EmissionDirection = Enum.NormalId.Front, Speed = N(2 * s, 4.5 * s), SpreadAngle = Vector2.new(55, 10), Drag = 3.2, Lifetime = N(0.7, 1.2), Size = Fx.swell(0.2 * s, 0.5 * s, 0.62 * s, 0.3) })
					end
					Fx.throw(spot, "HugeClods", 5, { Color = dust, EmissionDirection = Enum.NormalId.Front, Speed = N(10, 28), SpreadAngle = Vector2.new(50, 45), Acceleration = UP * -60, RotSpeed = N(-260, 260), Lifetime = N(0.4, 0.9), Size = Fx.swell(0.25, 0.55, 0.4, 0.3) })
				end
			end
			lastStep, stepAt, nextFoot = step.at, clock, 3 - step.foot
			show.size = if ends then show.size else step.size
		end
		for _, one in prints do
			local age = clock - one.at
			local press = if calm then 1 else keys(age, { 0, 1.25, 0.08, 0.97, 0.16, 1 })
			one.part.Size = V(one.size * 0.75 * press, 0.05, one.size * 1.5 * press)
			one.sign.Transparency = math.max(shut, soft(span(age, LIES - 1.5, LIES)))
			Shock.stand(one.plates, age, 2.6, calm)
		end

		-- And where the next one will be
		local moves = if root then root.AssemblyLinearVelocity * FLAT else Vector3.zero
		local shown = false
		if moves.Magnitude > 3 and t > 1 and not ends and not gone and by and by:GetAttribute("Promoted") then
			local way = moves.Unit
			local s = show.size * base
			local rest = math.clamp((event.stride or 2.8 * show.size) - ((stands.Position - lastStep) * FLAT).Magnitude, 0, 40)
			local side = way:Cross(UP) * (if nextFoot == 1 then -1 else 1)
			local hit = Fx.ray(stands.Position + way * rest + side * 0.5 * s, UP * -(3 * s + 6))
			if hit and hit.Normal.Y > 0.7 then
				shown = true
				local comes = out(span(clock, stepAt, stepAt + 0.15))
				warn.Size = V(s * 0.75, 0.05, s * 1.5) * V(comes, 1, comes)
				warn.CFrame = flatly(hit.Position + UP * 0.2, way)
				warns.Transparency = 0.1 + 0.25 * math.abs(math.sin(clock * 12))
			end
		end
		if not shown then
			warns.Transparency = 1
		end

		-- It gets too much for the buttons
		for i, button in buttons do
			local u = clock - (stops - ({ 1.5, 0.9, 0.4 })[i])
			Fx.beat(cast, u, 0, `button {i}`, function()
				if not ends and not gone and torso then
					heard("PrButton", torso.Position, 0.8, 70)
					local flies = (look * (2.6 + roll(cast.seed, i)) + right * (if i % 2 == 0 then 1.2 else -1.3) + UP * 1.8) * (if own then 4 else 5.5)
					;(button :: any).from, (button :: any).go = (front * CF(0, (0.1 - 0.16 * i) * size, -0.3 * size)).Position, flies
				end
			end)
			local start, go = (button :: any).from, (button :: any).go
			if start and u >= 0 and u < 2 then
				local drop = start.Y - feet.Y - 0.2
				local fall = (go.Y + math.sqrt(go.Y ^ 2 + 2 * 42 * math.max(0, drop))) / 42 -- when it touches the ground
				local at = start + go * FLAT * math.min(u, fall + 0.45) + UP * (if u < fall then go.Y * u - 21 * u * u else 7 * math.max(0, 1 - ((u - fall) / 0.22 - 1) ^ 2) * 0.35 - drop)
				Fx.set(button, CF(at) * A(u * 11, u * 7, 0), Vector3.one * full * 0.26 * (1 - soft(span(u, 1.6, 2))), 0)
			else
				Fx.hide(button)
			end
		end

		-- All the air goes out again
		if ends then
			Fx.beat(cast, shrinks, 0, "shrink", function()
				heard("PrShrink", stands.Position, 1, 130)
			end)
			for i = 1, if calm then 0 else 11 do
				Fx.beat(cast, shrinks, 0.12 * i, `air {i}`, function()
					local side = if i % 2 == 0 then 1 else -1
					local spot = Fx.spot(cast, CFrame.lookAlong((stands * CF(side * 0.9 * size, 1.5 * size, 0)).Position, (right * side + UP * 0.35).Unit))
					Fx.throw(spot, "HugeDust", 3, { Color = Color3.fromHex("FFF1D2"), EmissionDirection = Enum.NormalId.Front, Speed = N(9, 9 + 5 * size), SpreadAngle = Vector2.new(16, 16), Drag = 3, Lifetime = N(0.35, 0.65), Size = Fx.swell(0.12 * size, 0.42 * size, 0.55 * size, 0.3) })
					Fx.throw(spot, "GearScrap", 2, { Color = PAPER, EmissionDirection = Enum.NormalId.Front, Speed = N(12, 30), SpreadAngle = Vector2.new(25, 25), Drag = 2, Acceleration = UP * -10, Lifetime = N(0.7, 1.3), Size = Fx.swell(0.3, 0.7, 0.4, 0.3) })
				end)
			end
		end
	end)
	shows[event.by] = show

	if by then
		hold(by)
		posing[event.by] = function(character)
			local clock = workspace:GetServerTimeNow()
			local t = clock - event.when
			local scale = math.max(0.2, character:GetScale() / base)
			local function put(pose: Poses.Pose, share: number)
				if share > 0.01 then -- how far the body moves is in studs, and so it has to grow with it
					local root = pose.Root
					local taller = table.clone(pose)
					taller.Root = CF(root.Position * scale * base) * root.Rotation
					Poses.apply(character, taller, math.min(share, 1))
				end
			end
			if show.off and not show.shrink or (mine and not Film.on(key) and Fx.own(by) and t < 1.5) then
				return
			end
			local ends = show.shrink
			if ends then
				local u = clock - (ends - SHRINKS)
				if u > 0 and u < SHRINKS + 0.15 and not calm then -- like a balloon that somebody has let go of
					local sways = math.sin(u * 13) * (1 - span(u, SHRINKS - 0.2, SHRINKS + 0.1))
					put({
						Root = CF(0.55 * sways, 0.25 * math.abs(math.cos(u * 13)), 0) * A(0, sways * 0.5, -0.3 * sways), Waist = A(0.1, 0, 0.22 * sways), Neck = A(0.25, 0, -0.25 * sways),
						LeftShoulder = A(2.2 + 0.5 * math.sin(u * 31), 0, -0.6), RightShoulder = A(2.2 - 0.5 * math.sin(u * 31), 0, 0.6), LeftElbow = A(0.5, 0, 0), RightElbow = A(0.5, 0, 0),
						LeftHip = A(0.5 + 0.5 * sways, 0, -0.15), RightHip = A(0.5 - 0.5 * sways, 0, 0.15), LeftKnee = A(-0.8, 0, 0), RightKnee = A(-0.8, 0, 0),
					}, soft(span(u, 0, 0.1)) * (1 - soft(span(u, SHRINKS - 0.1, SHRINKS + 0.15))))
				end
				return
			end
			if t > 1.5 or calm then
				return
			end
			put(READS, soft(span(t, -1, -0.86)) * (1 - span(t, 1.15, 1.5)))
			for _, at in JOLTS do
				put(JOLTED, span(t, at - 0.02, at + 0.05) * (1 - soft(span(t, at + 0.14, at + 0.26))))
			end
			put(HOLDS, soft(span(t, -0.26, -0.13)) * (1 - span(t, 0, 0.03)))
			put(BREAKS, span(t, -0.01, 0.06) * (1 - soft(span(t, 0.22, 0.36))))
			put(SINKS, soft(span(t, 0.22, 0.36)) * (1 - soft(span(t, 0.5, 0.68))))
			if t > 0.5 then
				local turns = 0.38 * math.sin((t - 0.55) * 7)
				local pose = table.clone(LOOKS)
				pose.Neck = LOOKS.Neck * A(0, turns, 0)
				put(pose, soft(span(t, 0.5, 0.68)) * (1 - soft(span(t, 1.15, 1.5))))
			end
		end
	end
	if mine then
		pcall(function() -- a giant sees the own shoes
			RunService:BindToRenderStep("PromotionShoes", Enum.RenderPriority.Last.Value + 2, function()
				local character = (by :: Player).Character
				if character and character:GetScale() > 1.5 * base and not Film.on(key) then
					for _, part in { "LeftFoot", "RightFoot", "LeftLowerLeg", "RightLowerLeg" } do
						local leg = character:FindFirstChild(part) :: BasePart?
						if leg then
							leg.LocalTransparencyModifier = 0
						end
					end
				end
			end)
		end)
		Hands.Sign = function() -- without the film: the letter trembles, and then one looks at the own hands
			local t = workspace:GetServerTimeNow() - event.when
			if show.off or t > 1.3 then
				return nil
			end
			local up = soft(span(t, -1, -0.8)) * (1 - soft(span(t, 1, 1.3)))
			local turn = if t > 0.45 then 0.35 * math.sin((t - 0.45) * 6) else 0
			return { V(0.75, -2.9 + 1.7 * up, -2.7), V(0.1, 0.9, -0.4), V(0.9, turn, 0.3) }, { V(-0.75, -2.9 + 1.7 * up, -2.7), V(-0.1, 0.9, -0.4), V(-0.9, -turn, 0.3) }
		end
	end
	table.insert(cast.undo, function()
		if shows[event.by] == show then
			shows[event.by], posing[event.by] = nil, nil
		end
		if mine then
			Hands.Sign = nil
			pcall(function()
				RunService:UnbindFromRenderStep("PromotionShoes")
			end)
		end
		Film.cut(key)
	end)
end

function GearFxPromotion.Step(event: any)
	local show = shows[event.by]
	if show and event.size then
		table.insert(show.steps, event)
	end
end

function GearFxPromotion.Shrink(event: any)
	local show = shows[event.by]
	if show then
		show.shrink = event.ends or event.when + SHRINKS
	end
end

function GearFxPromotion.Off(event: any)
	local show = shows[event.by]
	if show and not show.off then
		show.off = event.when
	end
end

return GearFxPromotion
