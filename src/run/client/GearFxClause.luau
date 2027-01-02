--!strict
-- The immortality clause, see vfx/GearClause/BRIEF.md. Somebody goes down, and everything stops. A contract writes itself round them in light, is
-- signed and sealed, and three pairs of white wings open and put them back on their feet. One pair after the other falls to feathers: that is how
-- long it still lasts. Moment 0 is when the seal comes down. Running and blows that only hurt half hang on attributes of the player. Only looks.
local Lighting: Lighting? = nil
pcall(function()
	Lighting = game:GetService("Lighting")
end)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Client = script.Parent
local Film = require(Client:WaitForChild("GearFilm"))
local Fx = require(Client:WaitForChild("GearFx"))
local Poses = require(Client:WaitForChild("Poses"))
local Shock = require(Client:WaitForChild("GearFxShock"))

local GearFxClause = {}

local V, CF, A, N = Vector3.new, CFrame.new, CFrame.Angles, NumberRange.new
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local GOLD, SHINE, WHITE = Color3.fromHex("A27A4A"), Color3.fromHex("D89A2A"), Color3.new(1, 1, 1) -- neon comes out much brighter and yellower
local BEGINS, FILM, AFTER = 1, 1.25, 1.6 -- seconds before the seal, of the film after it, and until the last feather has gone
local SPREAD = 0.62 -- how large the contract winds round somebody
local BANDS = 8
local WRIST = Vector3.new(3.082, 2.127, 0) -- studs, where the hand of a wing turns, see ARM in scripts/blender/gear/clause.py
local EVERY = 2.6 -- seconds from one beat of the wings to the next
-- The pairs, the highest first: how large, how far it is turned up or down, and when it opens
local PAIRS = { { size = 1, turn = 0.1, late = 0 }, { size = 0.86, turn = -0.42, late = 0.05 }, { size = 0.6, turn = -0.95, late = 0.1 } }
-- The three rings behind the back: how large, how they lie, and how fast they turn
local RINGS = { { 1.3, 0.5, 0.35, 0.7 }, { 1.05, -0.9, 0.2, -1.1 }, { 0.8, 0.25, -0.8, 1.6 } }
-- The signature, as in vfx/GearClause/assets.py: from -1 to 1 across
local SIGN = { { -0.92, -0.16 }, { -0.78, 0.10 }, { -0.58, 0.34 }, { -0.50, 0.22 }, { -0.64, -0.08 }, { -0.70, -0.24 }, { -0.48, -0.04 }, { -0.34, 0.07 }, { -0.36, -0.12 }, { -0.20, 0.05 }, { -0.10, 0.08 }, { -0.14, -0.10 }, { 0.02, 0.05 }, { 0.12, 0.06 }, { 0.08, -0.12 }, { 0.26, 0 }, { 0.44, 0.06 }, { 0.62, 0 }, { 0.94, 0.14 } }
local span, soft, out, keys, roll = Fx.span, Fx.soft, Fx.out, Fx.keys, Fx.roll

GearFxClause.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow

-- Hit and falling backwards, hanging in the air, the wings open, and back on the feet
local FALLS = {
	Root = A(0.95, 0, 0.12), Waist = A(0.22, 0, 0), Neck = A(0.45, 0.2, 0), LeftHip = A(0.55, 0, -0.16), RightHip = A(0.95, 0, 0.12), LeftKnee = A(-0.5, 0, 0), RightKnee = A(-1.1, 0, 0), LeftAnkle = A(-0.3, 0, 0), RightAnkle = A(-0.3, 0, 0),
	LeftShoulder = A(1.5, 0, -0.85), RightShoulder = A(1.9, 0, 0.7), LeftElbow = A(0.35, 0, 0), RightElbow = A(0.5, 0, 0),
} :: Poses.Pose
local HANGS = {
	Root = A(0.28, 0, 0), Waist = A(-0.05, 0, 0), Neck = A(-0.35, 0, 0), LeftHip = A(0.12, 0, -0.05), RightHip = A(0.3, 0, 0.05), LeftKnee = A(-0.35, 0, 0), RightKnee = A(-0.7, 0, 0), LeftAnkle = A(-0.5, 0, 0), RightAnkle = A(-0.5, 0, 0),
	LeftShoulder = A(-0.12, 0, -0.35), RightShoulder = A(-0.12, 0, 0.35), LeftElbow = A(0.25, 0, 0), RightElbow = A(0.25, 0, 0),
} :: Poses.Pose
local RISES = {
	Root = A(0.06, 0, 0), Waist = A(0.24, 0, 0), Neck = A(0.3, 0, 0), LeftHip = A(-0.1, 0, -0.06), RightHip = A(0.95, 0, 0.05), LeftKnee = A(-0.35, 0, 0), RightKnee = A(-1.25, 0, 0), LeftAnkle = A(-0.55, 0, 0), RightAnkle = A(-0.3, 0, 0),
	LeftShoulder = A(0.35, 0, -1.15), RightShoulder = A(0.35, 0, 1.15), LeftElbow = A(0.55, 0, -0.3), RightElbow = A(0.55, 0, 0.3),
} :: Poses.Pose
local LANDS = {
	Root = CF(0, -0.42, 0) * A(-0.12, 0, 0), Waist = A(-0.2, 0, 0), Neck = A(0.1, 0, 0), LeftHip = A(0.9, 0, -0.18), RightHip = A(0.65, 0, 0.2), LeftKnee = A(-1.1, 0, 0), RightKnee = A(-1.0, 0, 0), LeftAnkle = A(0.3, 0, 0.14), RightAnkle = A(0.45, 0, -0.16),
	LeftShoulder = A(-0.3, 0, -0.7), RightShoulder = A(-0.3, 0, 0.7), LeftElbow = A(0.5, 0, 0), RightElbow = A(0.5, 0, 0),
} :: Poses.Pose

type Wing = { arm: Fx.Model, hand: Fx.Model, gold: { Fx.Model }, side: number, i: number, gone: boolean }
type Show = { off: number?, stops: number }
local shows: { [number]: Show } = {}

local function name(by: number): string
	return `Clause {by}`
end
local function rootOf(player: Player?): BasePart?
	local character = player and player.Character
	return character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
end
local function torsoOf(player: Player?): BasePart?
	local character = player and player.Character
	return character and (character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")) :: BasePart?
end

-- Where the nib is when this much of the name has been written.
local function nib(u: number): (number, number)
	local at = math.clamp(u, 0, 1) * (#SIGN - 1) + 1
	local i = math.min(#SIGN - 1, math.floor(at))
	local f = at - i
	return SIGN[i][1] + (SIGN[i + 1][1] - SIGN[i][1]) * f, SIGN[i][2] + (SIGN[i + 1][2] - SIGN[i][2]) * f
end

function GearFxClause.Cast(event: any)
	local calm, heard = Fx.calm(), GearFxClause.Sound
	local lite = calm or Fx.few(10) < 7
	local by, me = Players:GetPlayerByUserId(event.by), Players.LocalPlayer
	local mine = by ~= nil and by == me
	local key = name(event.by)
	local stops = event.stops or event.when + 20
	local lasts = math.max(1, stops - event.when)
	local show: Show = { off = nil, stops = stops }
	local cast: Fx.Cast

	local seal: Fx.Model, pen: Fx.Model
	local bands: { Fx.Model }, rings: { Fx.Model }, wings: { Wing } = {}, {}, {}
	local lamp: PointLight, glow: PointLight
	local ring: BasePart, ringed: Decal
	local written: SurfaceGui?, cut: Frame?
	local sheet: BasePart
	local wind: (number, number, number, number) -> ()
	local down: ParticleEmitter
	local shaft: BasePart, halo: Beam
	local grade: ColorCorrectionEffect?
	local built = false
	local feet = event.at - UP * 3
	local room = 3 -- studs of air above the head
	local lastBack = CF(event.at)
	local beatAt = 1.9
	local runs = 0
	local raised = 0
	local broke: { from: CFrame, floor: number }? = nil

	local function build()
		built = true
		local foot = Fx.ray(event.at, UP * -12)
		feet = if foot then foot.Position else feet
		local above = Fx.ray(event.at, UP * 8)
		room = if above then math.max(0, above.Distance - 2.8) else 5
		seal, pen = Shock.bring(cast, "GearClauseSeal", V(2.3, 2.3, 0.4), SHINE), Shock.bring(cast, "GearClausePen", V(0.4, 2.5, 0.4), Color3.fromHex("1E1B24"))
		local function golden(what: string, size: Vector3, color: Color3): Fx.Model
			local new = Shock.bring(cast, what, size, color)
			Shock.plain(new, color, Enum.Material.Neon)
			Fx.hide(new)
			return new
		end
		for i = 1, BANDS do
			bands[i] = golden("GearClauseBand", V(2.2, 1.2, 0.1), GOLD)
		end
		for i = 1, if lite then 1 else #RINGS do
			rings[i] = golden("GearClauseRing", V(6, 0.05, 6), GOLD)
		end
		for i = 1, if lite then 2 else #PAIRS do
			for _, side in { -1, 1 } do -- the right wing of the models is the one on the left of whoever looks at it from in front
				local hand = if side < 0 then "R" else "L"
				table.insert(wings, {
					arm = Shock.bring(cast, "GearClauseWingArm" .. hand, V(7.6, 4.5, 0.3), WHITE),
					hand = Shock.bring(cast, "GearClauseWingHand" .. hand, V(7.6, 6.9, 0.3), WHITE),
					gold = if lite then {} else { golden("GearClauseTrimArm" .. hand, V(3, 0.2, 0.3), GOLD), golden("GearClauseTrimHand" .. hand, V(2.5, 0.2, 0.3), GOLD) },
					side = side,
					i = i,
					gone = false,
				})
			end
		end
		down = Fx.emitter(Fx.spot(cast, CF(event.at)), "ClauseDown", { LightInfluence = 0.6, EmissionDirection = Enum.NormalId.Bottom, Speed = N(0.3, 1.4), SpreadAngle = Vector2.new(80, 80), Acceleration = V(0, -1.6, 0), Drag = 1.5, RotSpeed = N(-70, 70), Rotation = N(0, 360), Lifetime = N(1.2, 2.2), Size = Fx.swell(0.5, 0.5, 0.3, 0.12) })
		shaft = Fx.part(cast, "Shaft", V(0.16, 1, 0.16), Color3.fromHex("E8C98A"), Enum.Material.Neon)
		shaft.Transparency = 1
		halo = Fx.beam(cast, "LiftLight", Fx.spot(cast, CF(event.at)), Fx.spot(cast, CF(event.at + UP)), { Color = ColorSequence.new(Color3.fromHex("FFE9BE")), LightInfluence = 0, LightEmission = 0.7, Segments = 6, Enabled = false })
		ring = Fx.part(cast, "Ring", V(1, 0.05, 1), WHITE)
		ring.Transparency = 1
		ringed = Fx.picture(ring, "ClauseRing", Enum.NormalId.Top)
		lamp, glow = Fx.light(cast, Color3.fromHex("FFF1DA"), 30), Fx.light(cast, Color3.fromHex("FFF1DA"), 22)
		glow.Parent = Fx.spot(cast, CF(event.at))
		wind = Shock.dust(cast, feet + UP * 0.1, Shock.floor(event.at, 3), lite)
		sheet = Fx.part(cast, "Name", V(3.6, 1.575, 0.05), WHITE)
		sheet.Transparency = 1
		pcall(function()
			local gui = Instance.new("SurfaceGui") :: any
			gui.Name, gui.Face, gui.LightInfluence, gui.Brightness, gui.SizingMode, gui.PixelsPerStud, gui.Enabled = "Name", Enum.NormalId.Front, 0, 1.9, Enum.SurfaceGuiSizingMode.PixelsPerStud, 100, false
			local clip = Instance.new("Frame")
			clip.BackgroundTransparency, clip.ClipsDescendants, clip.Size = 1, true, UDim2.fromScale(0, 1)
			local image = Instance.new("ImageLabel")
			image.Name, image.BackgroundTransparency, image.Image, image.Size = "Ink", 1, Fx.art("ClauseSign"), UDim2.fromOffset(360, 157)
			image.Parent, clip.Parent, gui.Parent = clip, gui, sheet
			written, cut = gui, clip
		end)
		if mine and not calm and Lighting then
			local new = Instance.new("ColorCorrectionEffect")
			new.Name, new.Parent, grade = "GearClause", Lighting, new
		end
	end

	-- The film: out of the own eyes, round whoever hangs there, back to make room for the wings, and home
	local filmed, tried = false, false
	local seat: Film.Side? = nil
	local faced: Vector3? = nil
	-- Whoever stands between the lens and the person is drawn a little to the side
	local crowd: { Model }? = nil
	local function part(from: Vector3, to: Vector3)
		if not crowd then
			local new: { Model } = {}
			local map = workspace:FindFirstChild("ContractMap")
			for _, body in if map then map:GetChildren() else {} do
				if body:IsA("Model") and body:GetAttribute("Creature") and ((body:GetPivot().Position - from) * FLAT).Magnitude < 16 then
					table.insert(new, body)
				end
			end
			crowd = new
		end
		local line = (to - from) * FLAT
		local far, way = line.Magnitude, line.Unit
		for _, body in crowd :: { Model } do
			local _, broad = Fx.Measure(body)
			local gap = (body:GetPivot().Position - from) * FLAT
			local along = gap:Dot(way)
			local aside = gap - way * along
			local need = (broad or 4) / 2 + 1.2 + 2 * math.clamp(along / far, 0, 1)
			if along > -1 and along < far + 2 and aside.Magnitude < need then
				local go = if aside.Magnitude > 0.1 then aside.Unit else way:Cross(UP)
				Fx.Tugs[body] = CF(go * (need - aside.Magnitude))
			end
		end
	end
	local function shoot(t: number, root: BasePart, lift: number)
		if not tried then
			tried = true
			filmed = t < -0.6 and Film.begin(key)
		end
		if not filmed or not Film.on(key) then
			return
		end
		if not faced then
			local chest = root.CFrame.LookVector * FLAT
			faced = if chest.Magnitude > 0.1 then chest.Unit else Vector3.zAxis
		end
		local face = faced :: Vector3
		local middle = feet + UP * 2.6
		seat = seat or Film.side(middle, face, 10, 0.6, { 0.12, -0.12, 0.35, -0.35, 0.6, -0.6, 0.9, -0.9, 1.3, -1.3 }, true)
		local way, free = (seat :: Film.Side).way, (seat :: Film.Side).far
		local eyes = CFrame.lookAlong(feet + UP * 4.5, face)
		if t >= FILM then
			Film.wake(key, eyes.Position, eyes.Position + face)
			Film.home()
			return
		end
		Film.body(t > -0.94)
		local kick = if t < 0 then 0.22 * (1 - span(t, -0.9, -0.6)) else keys(t, { 0, 1, 0.3, 0.4, 0.7, 0 })
		local n = math.floor(t * 36)
		local shake = V(roll(4, n) - 0.5, roll(5, n) - 0.5, roll(6, n) - 0.5) * 0.45 * kick
		local turn = 0.34 * soft(span(t, -0.95, 0)) - 0.34
		local near = math.min(free, if t < 0 then 7 - 1.1 * soft(span(t, -0.9, -0.05)) else 5.9 + 3 * out(span(t, 0, 0.3), 2))
		local at = middle + A(0, turn, 0):VectorToWorldSpace(way) * near + UP * ((if t < 0 then -0.9 + 0.5 * span(t, -0.9, 0) else -1.3 + 0.3 * span(t, 0, 0.9)) + 0.4 * lift) + shake
		local look = middle + UP * (if t < 0 then 0.1 + lift * 0.6 else 0.35 + lift * 0.85)
		local cf = CFrame.lookAt(at, look) * A(0, 0, 0.07 * (1 - span(t, -0.9, 0)))
		part(middle, at)
		if t < -0.62 then
			cf = CFrame.lookAlong(eyes.Position, face):Lerp(cf, soft(span(t, -0.96, -0.62)))
		elseif t > 0.8 then
			local u = soft(span(t, 0.8, FILM - 0.03))
			local side = face:Cross(UP)
			side = if side:Dot(way) < 0 then -side else side
			local arc = at:Lerp(eyes.Position, u) + (side * 2.2 + UP * 1.3) * math.sin(u * math.pi)
			cf = CFrame.lookAt(arc, look:Lerp(eyes.Position + face * 14, u ^ 2.2)):Lerp(eyes, soft(span(u, 0.55, 1)))
			Film.body((arc - eyes.Position).Magnitude > 1.9)
		end
		Film.to(cf.Position, cf.Position + cf.LookVector, 62 + 14 * kick)
	end

	cast = Fx.start(key, event.when, lasts + AFTER + 0.2, function(t, dt)
		local clock = event.when + t
		local root, torso = rootOf(by), torsoOf(by)
		if not built then
			build()
		end
		local ends = math.min(stops, show.off or math.huge) -- the last feather
		local early = show.off ~= nil and (show.off :: number) < stops - 0.3
		local after = clock - ends
		if after > (if early then 0.5 else AFTER) then
			Fx.stop(key)
			return
		end
		local body = if root then root.CFrame else CF(event.at)
		local look = body.LookVector
		local camera = workspace.CurrentCamera
		local top = math.min(room, 2.7)
		local lift = if calm then 0 else keys(t, { -1, 0, -0.8, 0.5, -0.1, math.min(1.5, top), 0, math.min(1.4, top), 0.12, top, 0.42, top * 0.92, 0.98, 0 })
		raised = lift
		if mine and not calm and root and after < 0 and t < FILM + 0.3 then
			shoot(t, root, lift)
		else
			Film.cut(key)
		end
		local own = mine and Fx.own(by) and not Film.on(key)
		local back = if torso then torso.CFrame * CF(0, 0.12 * torso.Size.Y, torso.Size.Z / 2 + 0.12) else body * CF(0, 1, 0.6)
		lastBack = if after < 0 then back else lastBack
		local front = (look * FLAT + V(0, 0, 0.001)).Unit
		local facing = if seat and Film.on(key) then seat.way else front
		local across = facing:Cross(UP) -- to the right of whoever looks at it

		-- Everything stops ------------------------------------------------------------------------------------------------------------------
		Fx.beat(cast, t, -BEGINS, "stop", function()
			heard("ClStop", event.at, 1, 90)
			if mine then
				Fx.ink(cast, event.at)
			end
		end)
		if grade then
			grade.Saturation = keys(t, { -1, 0, -0.9, -0.85, -0.04, -0.7, 0.04, -0.3, 0.8, -0.2, 1.25, 0 })
			grade.Brightness = keys(t, { -1, 0, -0.88, -0.07, -0.04, -0.12, 0, 0.06, 0.16, -0.03, 0.9, -0.03, 1.25, 0 })
			grade.Contrast = keys(t, { -1, 0, -0.9, 0.14, 0, 0.1, 0.9, 0.1, 1.25, 0 })
		end

		-- The contract writes itself round whoever hangs there, from the floor upwards
		Fx.beat(cast, t, -0.8, "roll", function()
			heard("ClRoll", event.at, 0.9, 60)
		end)
		local burns = span(t, -0.02, 0.2)
		local spins = t * 1.1 + 2.4
		local hides = own
		for i, band in bands do
			local comes = out(span(t, -0.84 + 0.036 * i, -0.76 + 0.036 * i), 2)
			local goes = soft(span(burns, 0.05 * (BANDS - i), 0.05 * (BANDS - i) + 0.45))
			if comes <= 0 or goes >= 1 or hides or after >= 0 then
				Fx.hide(band)
			else
				local wide = SPREAD * (1 + 0.5 * goes) * (1.26 - 0.03 * i) -- wider at the foot
				Fx.set(band, CF(feet + UP * (0.35 + 0.45 * (i - 1) + 0.25 * lift)) * A(0, (i - 1) * math.pi / 4 - spins, 0), V(wide * comes, 0.72 * comes * (1 - goes), wide * comes), 0)
			end
		end

		-- It signs itself
		local writes = span(t, -0.44, -0.14)
		local plate = CFrame.lookAlong(feet + UP * (1.7 + 0.5 * lift) + facing * 2 + across * 2.3, facing) -- its front looks at the lens
		Fx.beat(cast, t, -0.46, "sign", function()
			heard("ClSign", event.at, 0.9, 50)
		end)
		if written and cut then
			local reach = -1
			for i = 0, 12 do
				reach = math.max(reach, (nib(writes * i / 12)))
			end
			written.Enabled = writes > 0 and t < 0.1 and not hides and not calm
			cut.Size = UDim2.fromScale((reach + 1) / 2 + 0.01, 1)
			sheet.CFrame = plate + (back.Position - plate.Position) * soft(span(t, -0.1, 0.02))
			local small = 1 - 0.85 * soft(span(t, -0.1, 0.02))
			sheet.Size = V(3.6 * small, 1.575 * small, 0.05)
			written.Brightness = 1.9 + 2 * span(t, -0.12, -0.04)
		end
		if t > -0.62 and t < 0.25 and not hides and not calm then
			local x, y = nib(writes)
			local comes, leaves = soft(span(t, -0.62, -0.46)), out(span(t, -0.1, 0.25), 2)
			local at = plate * V(-x * 1.8, y * 1.8, -0.1) + (across * 2.5 + UP * 2) * (1 - comes) + (across * 3.5 + UP * 3) * leaves -- the front of a plate runs to -X
			Fx.set(pen, CFrame.fromMatrix(at, across, UP) * A(-0.5, 0, -0.62 - 0.12 * math.sin(t * 60) * (if writes > 0 and writes < 1 then 1 else 0) - 6 * leaves), Vector3.one * 0.55 * (1 - leaves), 0)
		else
			Fx.hide(pen)
		end

		-- The seal comes down, and the wings open -----------------------------------------------------------------------------------------------
		Fx.beat(cast, t, 0, "hit", function()
			heard("ClSeal", event.at, 1, 130)
			heard("ClWings", event.at, 1, 160)
			if calm then
				return
			end
			local spot = Fx.spot(cast, CF(back.Position))
			Fx.throw(spot, "ClauseDown", 44, { LightInfluence = 0.6, Speed = N(5, 21), SpreadAngle = Vector2.new(180, 180), Drag = 3.4, Acceleration = UP * -2.4, RotSpeed = N(-110, 110), Rotation = N(0, 360), Lifetime = N(1.3, 2.8), Size = Fx.swell(0.55, 0.8, 0.5, 0.25) })
			Fx.throw(spot, "HugeGlint", 34, { Color = ColorSequence.new(Color3.fromHex("FFD98A")), LightInfluence = 0, LightEmission = 0.8, Speed = N(6, 30), SpreadAngle = Vector2.new(180, 180), Drag = 3, Acceleration = UP * 1.5, Lifetime = N(0.6, 1.7), Size = Fx.swell(0.05, 0.34, 0, 0.14) })
		end)
		-- a narrow shaft of light from above, and the golden circle on the floor
		local falls = if t < -0.14 or calm then 0 else math.min(out(span(t, -0.14, 0), 2), 1 - soft(span(t, 0.5, 1.05)))
		local roof = feet.Y + 6 + math.min(room, 14)
		shaft.Transparency = if falls <= 0 or hides then 1 else 0.3 + 0.7 * (1 - falls)
		shaft.Size, shaft.CFrame = V(0.08 * falls + 0.02, roof - feet.Y, 0.08 * falls + 0.02), CF(feet.X, (roof + feet.Y) / 2, feet.Z) * CF(-front * 2.4)
		halo.Enabled = falls > 0.02 and not hides
		if halo.Enabled then
			local top2, foot2 = halo.Attachment0 :: Attachment, halo.Attachment1 :: Attachment
			top2.WorldPosition, foot2.WorldPosition = V(feet.X, roof, feet.Z) - front * 2.6, feet - front * 2.6
			halo.Width0, halo.Width1, halo.Transparency = 1.6 + 1.4 * falls, 5 * falls + 1, NumberSequence.new(1 - 0.42 * falls)
		end
		local wide = (if calm then 13 else 3 + 11 * out(span(t, -0.02, 0.34), 2.6)) * (1 + 0.1 * span(t, 0.9, 1.5))
		ring.Size, ring.CFrame = V(wide, 0.05, wide), CF(feet + UP * 0.16) * A(0, cast.seed + t * 0.5, 0)
		ringed.Transparency = if t < -0.02 then 1 elseif calm then 0.35 + 0.65 * span(t, 0.3, 1.4) else 1 - span(t, -0.02, 0.08) * (1 - soft(span(t, 0.95, 1.5)))
		wind(1 + 11 * out(span(t, 0, 0.6), 2), 0.14, if t < 0 or calm or t > 0.9 then 1 else 0.6 + 0.4 * soft(span(t, 0.12, 0.8)), t * 0.4)
		lamp.Parent = if lamp.Parent ~= cast.anchor and lamp.Parent then lamp.Parent else Fx.spot(cast, back)
		;(lamp.Parent :: Attachment).WorldPosition = if own then (body * CF(0, 3.4, -1)).Position else feet + UP * (if t < 0 then 4 + lift else 5.5 + lift) + (if t < 0 then facing * 4.4 else front * 7 + front:Cross(UP) * 5)
		local left = math.clamp((stops - clock) / lasts, 0, 1) -- of the time
		if t < 0.8 then
			Fx.knock(lamp, t, { -0.9, 0.5, -0.44, 0.8, -0.1, 0.35, 0, 1.6, 0.07, 1, 0.2, 0.86, 0.6, 0.8, 0.79, 0.7 })
		else
			lamp.Brightness = (if own then 0.15 + 0.5 * math.max(1 - span(t, 1.7, 2.5), 0) else 0.65) * Fx.dim() * (if after > 0 then 1 - span(after, 0, 0.3) else 1)
		end

		-- a second one behind, or everybody but the one in front would see black wings
		;(glow.Parent :: Attachment).WorldPosition = (back * CF(0, 2.5, if t < 1.2 then 6.5 else 4.5)).Position
		glow.Enabled = not own and t > 0
		glow.Brightness = (if t < 0.8 then lamp.Brightness * 0.9 else 0.75 * Fx.dim()) * (if after > 0 then 1 - span(after, 0, 0.3) else 1)

		-- The seal on the back, and the rings of a clockwork round it
		local stamps = if calm then soft(span(t, -0.2, 0.1)) else span(t, -0.1, 0)
		local size = keys(t, { 0, 1.5, 0.08, 1.2, 0.2, 1.3, 0.9, 1.2, 1.5, 0.55 })
		if stamps > 0 and not own and after < 0 then
			local comes = if calm then 1 else 1 + 3.2 * (1 - stamps) ^ 1.5
			Fx.set(seal, back * CF(0, 0.35 * size, 0.2 + (if calm then 0 else 6 * (1 - stamps))) * A(0, math.pi, (1 - stamps) * 2), Vector3.one * size * comes, if calm then 1 - stamps else 0)
		else
			Fx.hide(seal)
		end
		for i, one in rings do
			local row = RINGS[i]
			local grows = if calm then 0 else out(span(t, -0.02 + 0.06 * i, 0.3 + 0.06 * i), 2.4) * (1 - soft(span(t, 0.62, 0.84)))
			if grows <= 0.01 or hides then
				Fx.hide(one)
			else
				local s = row[1] * grows * math.clamp(0.55 + room * 0.07, 0.6, 1)
				Fx.set(one, back * CF(0, 1.3, 0.9) * A(math.pi / 2 + row[2], 0, row[3]) * A(0, t * row[4] * (1 + 3 * (1 - grows)), 0), V(s, 1, s), 0)
			end
		end

		-- The wings. open: 0 folded, 1 wide. The arm goes up as it folds, and the hand turns down beside it
		local pace = if root then (root.AssemblyLinearVelocity * FLAT).Magnitude else 0
		runs += (math.clamp(pace / 18, 0, 1) - runs) * (1 - math.exp(-5 * dt))
		if t > beatAt and after < 0 then
			beatAt = t + EVERY
			if t > 1.5 and t < lasts - 1 then
				heard("ClFlap", back.Position, 0.35, 45)
			end
		end
		local u = t - (beatAt - EVERY)
		local flap = if calm or t < 1.5 then 0 else keys(u, { 0, 0, 0.16, 1, 0.4, -0.45, 0.72, 0 })
		local lags = if calm or t < 1.5 then 0 else keys(u - 0.08, { 0, 0, 0.16, 1, 0.4, -0.45, 0.72, 0 })
		local low = math.clamp((9 - room) / 5, 0, 1) -- under a low ceiling they open more to the sides than upwards
		local full = math.clamp((room + 1.6 - top) / (6.4 - 2 * low), 0.5, 0.86) -- how large there is room for
		local sizes = full * (if calm then 0.6 else keys(t, { 0, 0.3, 0.12, 1.04, 0.22, 1, 0.95, 1, 1.5, 0.66 }))
		if t > 1.5 and not calm then
			sizes = math.min(full, 0.7) * 0.7
		end
		local last = if after > 0 then 1 - span(after, 0, if early then 0.3 else 0.2) else 1
		local shown = t > 0 and last > 0 and not (own and calm)
		local own2 = own and t > FILM
		local peeks = if not own2 then 0 else math.max(1 - span(t, 1.7, 2.5), math.max(0, flap) * 0.8)
		for _, one in wings do
			local pair = PAIRS[one.i]
			-- the lowest pair goes first, and the highest lasts until the end
			local till = if one.i == 1 then lasts - 0.1 else lasts * (if one.i == 2 then 0.68 else 0.36) - (if one.side > 0 then 0.15 else 0)
			if t > till and not one.gone and t > 1 and not early then
				one.gone = true
				if not calm and not own then
					local hand = one.hand.pieces[1].part.Position
					Fx.throw(Fx.spot(cast, CF(hand:Lerp(back.Position, 0.35))), "ClauseDown", 14, { LightInfluence = 0.6, Speed = N(1, 7), SpreadAngle = Vector2.new(180, 180), Drag = 2.4, Acceleration = UP * -2.6, RotSpeed = N(-90, 90), Rotation = N(0, 360), Lifetime = N(1.1, 2.2), Size = Fx.swell(0.5, 0.6, 0.35, 0.15) })
					Fx.throw(Fx.spot(cast, CF(hand)), "HugeGlint", 8, { Color = ColorSequence.new(Color3.fromHex("FFD98A")), LightInfluence = 0, LightEmission = 0.8, Speed = N(2, 8), SpreadAngle = Vector2.new(180, 180), Drag = 3, Lifetime = N(0.5, 1.1), Size = Fx.swell(0.04, 0.22, 0, 0.1) })
				end
			end
			local melts = if calm then 0 else span(t, till - 0.12, till)
			if not shown or one.gone or last < 0.05 or (own and (peeks <= 0.01 or one.i > 1 or not camera)) then
				Fx.hide(one.arm)
				Fx.hide(one.hand)
				for _, trim in one.gold do
					Fx.hide(trim)
				end
				continue
			end
			local side = one.side
			local s = sizes * pair.size * last * (1 - 0.3 * melts)
			local open = if calm then 0.9 * soft(span(t, 0, 0.5)) else keys(t - pair.late, { 0, 0, 0.13, 1.12, 0.24, 0.94, 0.38, 1.02, 0.6, 0.97, 0.9, 1, 1.5, 0.35 })
			local sweep = if calm then 0.35 else keys(t - pair.late, { 0, 1.2, 0.13, -0.28, 0.3, 0.14, 0.5, -0.12, 0.78, 0.16, 1, 0, 1.5, 0.75 }) + 0.04 * math.sin(clock * 2.6 + one.i)
			local raise = pair.turn - 0.24 * low * (if one.i == 1 then 1 else 0.5)
			if t > 1.5 and not calm then
				open = 0.35 + 0.3 * runs + 0.4 * math.max(0, flap)
				sweep = 0.75 + 0.1 * runs - 0.35 * flap + 0.04 * math.sin(clock * 11 + one.i) * runs
				raise = pair.turn * 0.8 + 0.3 * flap - 0.1 + 0.03 * math.sin(clock * 2.1 + one.i * 1.4)
			end
			if not calm and t < 1.2 then -- it breathes while the body comes down
				raise += 0.10 * math.sin(math.max(0, t - 0.3) * 6.5 - one.i * 0.5) * span(t, 0.3, 0.5)
			end
			local shut = 1 - open
			local arm, hand
			if own then -- only the tips of the long feathers, in the upper corners of the own view
				s = 0.42
				hand = (camera :: Camera).CFrame * CF(side * 5.3, 4.1 + (1 - peeks) * 3.2, -5.4) * A(0.35, 0, side * (-1.75 + 0.2 * flap))
				arm = hand
			else
				arm = back * CF(side * 0.22, 0.3 - 0.14 * (one.i - 1), 0.16 + 0.14 * (one.i - 1)) * A(0, -side * sweep, 0) * A(0, 0, side * (raise + 0.75 * shut))
				hand = arm * CF(side * WRIST.X * s, WRIST.Y * s, 0.03) * A(0, 0, -side * (2.1 * shut + 0.1 * lags)) * A(0, -side * (0.12 + 0.35 * lags + 0.3 * math.max(0, shut)), 0)
			end
			local scale = Vector3.one * s
			if own then
				Fx.hide(one.arm)
			else
				Fx.set(one.arm, arm, scale, melts)
			end
			Fx.set(one.hand, hand, scale, melts)
			for k, trim in one.gold do
				if own then
					Fx.hide(trim)
				else
					Fx.set(trim, if k == 1 then arm else hand, scale, melts)
				end
			end
		end
		;(down.Parent :: Attachment).WorldPosition = (back * CF(0, 0.6, 1)).Position
		down.Rate = (if left < 0.2 then 7 else 2.5) * (if lite then 0.5 else 1)
		down.Enabled = t > 0.5 and after < 0 and not own and not calm
		Fx.beat(cast, t, 0.96, "land", function()
			if not calm then
				heard("ClLand", feet, 0.5, 50)
			end
		end)

		-- It has run out: the seal falls off and breaks
		if after >= 0 and not early then
			if not broke then
				local hit = Fx.ray(lastBack.Position + look * -0.4, UP * -12)
				broke = { from = lastBack, floor = if hit then hit.Position.Y else lastBack.Position.Y - 4 }
				heard("ClEnd", lastBack.Position, 0.8, 60)
				if not calm then
					Fx.throw(Fx.spot(cast, lastBack), "ClauseDown", 9, { LightInfluence = 0.6, Speed = N(2, 8), SpreadAngle = Vector2.new(180, 180), Drag = 2, Acceleration = UP * -2.5, RotSpeed = N(-90, 90), Rotation = N(0, 360), Lifetime = N(1, 1.9), Size = Fx.swell(0.5, 0.55, 0.3, 0.1) })
				end
			end
			local from = (broke :: any).from :: CFrame
			local drop = from.Position.Y - (broke :: any).floor - 0.2
			local lands = math.sqrt(math.max(0.1, drop) * 2 / 50)
			local away = -(from.LookVector * FLAT)
			if after < lands then
				Fx.set(seal, CF(from.Position + away * 3 * after - UP * 25 * after * after) * from.Rotation * A(-after * 5, math.pi, 0), Vector3.one * 0.55, 0)
			else
				Fx.hide(seal)
				Fx.beat(cast, after, lands, "break", function()
					local at = V(from.Position.X, (broke :: any).floor + 0.3, from.Position.Z) + away * 3 * lands
					heard("ClBreak", at, 0.6, 45)
					Fx.throw(Fx.spot(cast, CF(at)), "HugeClods", 10, { Color = Color3.fromHex("E8B04A"), EmissionDirection = Enum.NormalId.Top, Speed = N(5, 13), SpreadAngle = Vector2.new(65, 65), Acceleration = UP * -50, RotSpeed = N(-260, 260), Lifetime = N(0.5, 0.9), Size = Fx.swell(0.3, 0.36, 0.24, 0.12) })
				end)
			end
		end
	end)
	-- The body: thrown back, held, lifted, and put down. Only here does a pose win over the animation
	local poses = RunService.Stepped:Connect(function()
		local t = cast.last
		local character = by and by.Character
		if not character or calm or t < -1 or t >= 1.45 or show.off or (mine and not Film.on(key) and Fx.own(by)) then
			return
		end
		local function put(pose: Poses.Pose, share: number)
			if share > 0.01 then
				Poses.apply(character, pose, math.min(1, share))
			end
		end
		put(FALLS, out(span(t, -1, -0.84), 2) * (1 - soft(span(t, -0.6, -0.25))))
		put(HANGS, soft(span(t, -0.6, -0.25)) * (1 - span(t, 0, 0.05)))
		put(RISES, span(t, 0, 0.06) * (1 - soft(span(t, 0.72, 0.96))))
		put(LANDS, soft(span(t, 0.8, 0.98)) * (1 - soft(span(t, 1.05, 1.4))))
		if raised > 0.01 then
			put({ Root = CF(0, raised, 0) * (FALLS.Root:Lerp(CFrame.identity, span(t, -0.6, 0.02))) }, 1)
		end
	end)
	shows[event.by] = show
	table.insert(cast.undo, function()
		poses:Disconnect()
		if shows[event.by] == show then
			shows[event.by] = nil
		end
		if grade then
			grade:Destroy()
		end
		for _, body in crowd or {} do
			Fx.Tugs[body] = nil
		end
		Film.cut(key)
	end)
end

function GearFxClause.Fly(event: any)
	event.puff = 0
	Shock.Fly(event)
end

function GearFxClause.Off(event: any)
	local show = shows[event.by]
	if show and not show.off then
		show.off = event.when
	end
end

-- While it has not been needed, it is carried across the back, so that the crew knows. Also for somebody who came later.
local worn: { [Player]: BasePart } = {}
function GearFxClause.Gone(player: Player)
	if worn[player] then
		worn[player]:Destroy()
		worn[player] = nil
	end
end
function GearFxClause.Watch(player: Player, clock: number)
	local has = false
	for slot = 1, 2 do
		if player:GetAttribute("Item" .. slot) == "ImmortalityClause" and (player:GetAttribute("ItemLeft" .. slot) or 0) > 0 then
			has = true
		end
	end
	local torso = torsoOf(player)
	local till = player:GetAttribute("ClauseTill")
	if till and till > clock + 0.5 and not shows[player.UserId] and torso then
		local from = player:GetAttribute("ClauseFrom") or clock
		GearFxClause.Cast({ kind = "ImmortalityClause", what = "Cast", by = player.UserId, at = torso.Position, from = from - BEGINS, when = from, stops = till, level = 1 })
	end
	local is = worn[player]
	if not has or not torso or (is and (is.Parent ~= torso.Parent or not is.Parent)) then
		GearFxClause.Gone(player)
	end
	if has and torso and not worn[player] then
		local set = game:GetService("ReplicatedStorage"):FindFirstChild("GearPieces")
		local ready = set and set:FindFirstChild("GearClauseWorn") :: BasePart?
		if ready then
			local part = ready:Clone()
			local size = math.clamp(torso.Size.X / 2, 0.4, 3)
			part.Name, part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.Massless = "GearClauseWorn", false, false, false, false, true
			part.Size *= size * 0.95
			part.CFrame = torso.CFrame * CF(0, -0.18 * torso.Size.Y, torso.Size.Z / 2 + 0.3 * size) * A(0, math.pi, 0.5) * CF(((ready:GetAttribute("Centre") or Vector3.zero) :: Vector3) * size * 0.95)
			local weld = Instance.new("WeldConstraint")
			weld.Part0, weld.Part1, weld.Parent = torso, part, part
			part.Parent = torso.Parent
			worn[player] = part
		end
	end
end

return GearFxClause
