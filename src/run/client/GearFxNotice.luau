--!strict
-- The notice of termination, see vfx/GearNotice/BRIEF.md. Somebody writes a name on a form, and a clock of wet ink comes down over the one it
-- means. The whole crew sees how long it still has. At zero it gets a box with its things, waves, and goes out through a door that nobody has
-- seen before. Only its mug stays. Moment 0 of the letter is the last stroke of the pen on the server, moment 0 of the farewell is zero on the
-- clock. Only looks.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting: Lighting? = nil
pcall(function()
	Lighting = game:GetService("Lighting")
end)

local Client = script.Parent
local Art = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Art"))
local Film = require(Client:WaitForChild("GearFilm"))
local Fx = require(Client:WaitForChild("GearFx"))
local Hands = require(Client:WaitForChild("Controllers"):WaitForChild("HandsController"))
local RunText = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunText"))
local Shock = require(Client:WaitForChild("GearFxShock"))

local GearFxNotice = {}

local V, CF, A, N = Vector3.new, CFrame.new, CFrame.Angles, NumberRange.new
local UP, FLAT, WHITE = Vector3.yAxis, Vector3.new(1, 0, 1), Color3.new(1, 1, 1)
local INK, PAPER, WARM, LILAC, CARD = Color3.fromHex("5A1FD0"), Color3.fromHex("EFE2C4"), Color3.fromHex("FFDDA8"), Color3.fromHex("9A72FF"), Color3.fromHex("C08A4E")
local WRITES, FLIPS, CUTS, STAMPS, HOME = 0.12, 0.88, 1.02, 1.3, 2.35 -- the pen begins, the board comes up, the film begins, the clock is down, back in the own eyes
local LAST = 10 -- seconds in which the clock gets nervous
-- The farewell: the box in its arms, the head hangs, the door is there, it is open, it waves, the mug falls, it goes, and shut
local BOX, HANGS, DOOR, OPENS, WAVES, MUG, GOES, SHUTS, FOLDS = 0.42, 0.7, 1, 1.35, 1.65, 2.72, 3, 4.15, 4.6
local OVER = 5.1
local BEFORE = 0.4 -- studs: the door stands so much nearer than it walks
local STAYS = 30 -- seconds for the mug
local WIDE, HIGH, HINGE, FRONT, GRIP = 4.3, 7.75, 2.11, 0.42, V(-3.64, 3.65, -0.24) -- of the door, see GearFxStaff
local VIEW, BACK, PIXELS = 13, 4, 40
local span, soft, out, over, keys, roll = Fx.span, Fx.soft, Fx.out, Fx.over, Fx.keys, Fx.roll

GearFxNotice.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow
GearFxNotice.Form = function(_: any) end -- set by NoticeController: somebody is asked for a name
GearFxNotice.Done = function() end -- and the name was taken

type Farewell = { when: number, way: Vector3, far: number, feet: Vector3?, own: CFrame?, sees: boolean? }
type Letter = { cast: Fx.Cast, leaves: Farewell?, off: number? }
local letters: { [Model]: Letter } = {}

local function flat(way: Vector3, other: Vector3): Vector3
	local new = way * FLAT
	return if new.Magnitude > 0.05 then new.Unit else other
end
local function yaw(way: Vector3): number
	return math.atan2(-way.X, -way.Z)
end
local function rootOf(body: Model): BasePart?
	return body.PrimaryPart or body:FindFirstChildWhichIsA("BasePart") :: any
end
local function drops(cast: Fx.Cast, at: Vector3, count: number, speed: number, size: number)
	Fx.throw(Fx.spot(cast, CF(at)), "NoticeInk", count, { LightInfluence = 0.4, Speed = N(speed * 0.3, speed), SpreadAngle = Vector2.new(180, 180), Drag = 1.6, Acceleration = UP * -34, Rotation = N(-14, 14), Lifetime = N(0.5, 1), Size = Fx.swell(size * 0.6, size, size * 0.7, size * 0.4) })
end

-- The board in the own hands, and the name on it ---------------------------------------------------------------------------------------------
local function writing(cast: Fx.Cast, name: string, lite: boolean): (number) -> ()
	local board, pen = Shock.bring(cast, "GearNoticeBoard", V(2.7, 3.7, 0.2), Color3.fromHex("1E1B30")), Shock.bring(cast, "GearClausePen", V(0.4, 2.5, 0.4), Color3.fromHex("1E1B24"))
	local sheet = Fx.part(cast, "Line", V(2.2, 0.62, 0.02), WHITE)
	sheet.Transparency = 1
	local gui, clip, label = Instance.new("SurfaceGui") :: any, Instance.new("Frame"), Instance.new("TextLabel")
	pcall(function()
		gui.Name, gui.Face, gui.LightInfluence, gui.Brightness, gui.SizingMode, gui.PixelsPerStud, gui.Enabled = "Name", Enum.NormalId.Front, 0, 1.6, Enum.SurfaceGuiSizingMode.PixelsPerStud, 200, false
		clip.BackgroundTransparency, clip.ClipsDescendants, clip.Size = 1, true, UDim2.fromScale(0, 1)
		label.BackgroundTransparency, label.Size, label.Text, label.TextColor3, label.TextScaled = 1, UDim2.fromOffset(440, 124), name, Color3.fromHex("6A1CF0"), true
		label.FontFace = Font.new("rbxasset://fonts/families/PermanentMarker.json")
		label.Parent, clip.Parent, gui.Parent = clip, gui, sheet
	end)
	local lamp = Fx.light(cast, LILAC, 7)
	local spot = Fx.spot(cast, CF())
	lamp.Parent = spot
	local place = CF()
	local wide = math.clamp(#name * 0.15, 0.7, 2.1) -- where the name ends
	local function hold(): ({ Vector3 }?, { Vector3 }?)
		local t = workspace:GetServerTimeNow() - cast.when
		if t > CUTS or Fx.calm() then
			return nil
		end
		local up = soft(span(t, -0.1, 0.14))
		local x = -wide / 2 + wide * soft(span(t, WRITES, 0.78))
		local dips = if t > WRITES and t < 0.8 then 0.03 * math.sin(t * 70) else 0
		local lifts = soft(span(t, 0.78, 0.9))
		return { V(0.34 + x * 0.3 + 0.5 * lifts, -0.98 - 1 * (1 - up) + dips - 0.5 * lifts, -1.75), V(-0.35, 0.8, -0.5), V(-0.8, 0.2, 0.5) }, { V(-0.66, -0.62 - 1.2 * (1 - up), -1.95), V(0.15, 0.9, -0.3), V(0.7, 0.3, 0.6) }
	end
	Hands.Sign = hold
	table.insert(cast.undo, function()
		if Hands.Sign == hold then
			Hands.Sign = nil
		end
	end)
	return function(t)
		local camera = workspace.CurrentCamera
		if not camera or t >= CUTS + 0.05 then
			Fx.hide(board)
			Fx.hide(pen)
			gui.Enabled, lamp.Brightness = false, 0
			if Hands.Sign == hold then
				Hands.Sign = nil
			end
			return
		end
		local up, flips = over(span(t, -0.1, 0.2), 1.1), soft(span(t, FLIPS, CUTS - 0.02)) ^ 1.6
		place = camera.CFrame * CF(0, -0.28 - 1.7 * (1 - up) + 0.3 * flips, -2.15 + 1.62 * flips) * A(-0.22 + 0.22 * flips, math.pi, 0.05 * (1 - flips))
		Fx.set(board, place, Vector3.one * (0.4 + 0.25 * flips), 0)
		local line = place * CF(0, -0.3 * (1 + 0.6 * flips), -0.088)
		local u = soft(span(t, WRITES, 0.78))
		sheet.CFrame, sheet.Size = line, V(2.2, 0.62, 0.02) * (0.4 + 0.25 * flips)
		gui.PixelsPerStud = 200 / (0.4 + 0.25 * flips)
		gui.Enabled, clip.Size = u > 0, UDim2.fromScale(0.5 + (u - 0.5) * (wide + 0.2) / 2.2, 1)
		gui.Brightness = 1.4 + 1.6 * math.sin(math.pi * span(t, 0.7, FLIPS))
		spot.WorldPosition = (line * CF(0, 0, -0.6)).Position
		lamp.Brightness = if t < WRITES then 0 else 0.35 * Fx.dim()
		if t < FLIPS then
			local x = (wide / 2 - wide * u) * 0.4 -- a front runs to the left
			local wags = if u > 0 and u < 1 then 0.03 * math.sin(t * 78) else 0
			Fx.set(pen, line * CF(x, wags - 0.02, -0.02) * A(-0.75, 0, 0.6), Vector3.one * 0.3 * up, 0)
		else
			Fx.hide(pen)
		end
		if u > 0 and u < 1 and not lite then
			local n = math.floor(t * 16)
			Fx.beat(cast, t, n / 16, `fleck{n}`, function()
				Fx.throw(Fx.spot(cast, line * CF((wide / 2 - wide * u) * 0.4, 0, -0.05)), "NoticeInk", 1, { LightInfluence = 0, Speed = N(0.3, 1), SpreadAngle = Vector2.new(180, 180), Acceleration = UP * -2, Lifetime = N(0.3, 0.5), Size = Fx.swell(0.03, 0.05, 0.02, 0.02) })
			end)
		end
	end
end

-- The door ----------------------------------------------------------------------------------------------------------------------------------
type Door = { frame: Fx.Model, leaf: Fx.Model, handle: Fx.Model, pane: BasePart, gui: any, view: ImageLabel, patch: BasePart, glow: ImageLabel, lamp: PointLight, beam: SpotLight, stands: CFrame, size: number, long: number }
local function raise(cast: Fx.Cast, stands: CFrame, size: number): Door
	local steel = Color3.fromHex("A8A29A")
	local pane = Fx.part(cast, "Pane", V(WIDE * size, HIGH * size, 0.05), Color3.fromHex("FFF3D0"), Enum.Material.SmoothPlastic)
	pane.CFrame, pane.Transparency = stands * CF(0, (0.15 + HIGH / 2) * size, 0.12), 1
	local gui, view = Instance.new("SurfaceGui") :: any, Instance.new("ImageLabel")
	gui.Face, gui.SizingMode, gui.PixelsPerStud, gui.LightInfluence, gui.Brightness = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, PIXELS / size, 0, 1.15
	gui.ClipsDescendants, gui.Active, gui.Enabled, gui.MaxDistance = true, false, false, 220
	view.AnchorPoint, view.BackgroundTransparency, view.Image = Vector2.new(0.5, 0.5), 1, Art.of("FxNoticePark.png")
	view.Parent, gui.Parent = gui, pane
	local wall = Fx.ray(stands.Position + UP * 1.2 + stands.LookVector, stands.LookVector * 18)
	local patch = Fx.part(cast, "Patch", V(18, 0.05, 1), WHITE, Enum.Material.SmoothPlastic)
	patch.Transparency = 1
	local sheet, glow = Instance.new("SurfaceGui") :: any, Instance.new("ImageLabel")
	sheet.Name, sheet.Face, sheet.SizingMode, sheet.CanvasSize, sheet.LightInfluence, sheet.Brightness, sheet.MaxDistance = "Light", Enum.NormalId.Top, Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(512, 512), 0, 2.6, 220
	sheet.Active, glow.BackgroundTransparency, glow.Size, glow.Image, glow.ImageTransparency, glow.Rotation = false, 1, UDim2.fromScale(1, 1), Art.of("FxStaffLight.png"), 1, -90
	glow.Parent, sheet.Parent = sheet, patch
	local lamp = Fx.light(cast, WARM, 26)
	lamp.Parent = Fx.spot(cast, stands * CF(-1.5, 3.4 * size, -4))
	local beam = Instance.new("SpotLight")
	beam.Face, beam.Angle, beam.Range, beam.Color, beam.Shadows, beam.Brightness = Enum.NormalId.Front, 62, 34, WARM, false, 0
	beam.Parent = Fx.spot(cast, stands * CF(0, 6.6 * size, -0.2) * A(-0.38, 0, 0))
	return {
		frame = Shock.bring(cast, "GearStaffFrame", V(6, 8.9, 1.5), steel), leaf = Shock.bring(cast, "GearStaffLeaf", V(4.2, 7.8, 0.4), steel), handle = Shock.bring(cast, "GearStaffHandle", V(1.5, 0.6, 0.8), steel),
		pane = pane, gui = gui, view = view, patch = patch, glow = glow, lamp = lamp, beam = beam, stands = stands, size = size, long = if wall then math.clamp((wall.Position - stands.Position).Magnitude, 4, 18) else 18,
	}
end

local function swing(door: Door, s: number, calm: boolean)
	local size, stands = door.size, door.stands
	local up = if calm then soft(span(s, DOOR, DOOR + 0.3)) * (1 - soft(span(s, FOLDS, OVER))) else keys(s, { DOOR, 0, DOOR + 0.13, 1.12, DOOR + 0.22, 0.95, DOOR + 0.32, 1, FOLDS, 1, FOLDS + 0.08, 1.06, FOLDS + 0.26, 0 })
	local open = if calm then soft(span(s, OPENS, OPENS + 0.4)) * (1 - soft(span(s, SHUTS - 0.3, SHUTS))) else keys(s, { OPENS, 0, OPENS + 0.26, 1.08, OPENS + 0.44, 0.96, OPENS + 0.6, 1, SHUTS - 0.24, 1, SHUTS, 0 })
	local knock = if calm or s < SHUTS then 0 else 0.04 * math.exp(-(s - SHUTS) * 9) * math.sin((s - SHUTS) * 55)
	local base = stands * A(0, 0, knock)
	local scale = V(size * (1 + 0.25 * (1 - math.min(1, up))), size * up, size)
	local clear = if up < 0.02 then 1 else 0
	local hinge = base * CF(HINGE * size, 0, -FRONT * size) * A(0, -open * math.rad(112), 0)
	Fx.set(door.frame, base, scale, clear)
	Fx.set(door.leaf, hinge, scale, clear)
	Fx.set(door.handle, hinge * CF(GRIP * scale), scale, clear)
	local seen = open > 0.01 and up > 0.5
	door.gui.Enabled, door.pane.Transparency = seen, if seen then 0 else 1
	local camera = workspace.CurrentCamera
	if seen and camera then
		local eye = door.pane.CFrame:PointToObjectSpace(camera.CFrame.Position) / size
		local far = math.max(0.2, -eye.Z)
		local share = far / (far + BACK)
		local y = (eye.Y + HIGH / 2 - 4.4) * (1 - share) + 4.4 - HIGH / 2
		door.view.Size = UDim2.fromOffset(VIEW * share * PIXELS, VIEW * share * PIXELS)
		door.view.Position = UDim2.fromOffset((WIDE / 2 - eye.X * (1 - share)) * PIXELS, (HIGH / 2 - y) * PIXELS)
	end
	local share = math.clamp(open, 0, 1)
	local long = math.max(0.1, door.long * share ^ 1.5)
	door.patch.Size, door.patch.CFrame = V(18 * size, 0.05, long), stands * CF(0, 0.2, -long / 2 - 0.3)
	door.glow.ImageTransparency = if share < 0.03 then 1 else 1 - 0.55 * (0.55 + 0.45 * Fx.dim()) * share
	door.lamp.Brightness, door.beam.Brightness = 0.45 * Fx.dim() * share, 3.4 * (0.35 + 0.65 * Fx.dim()) * share ^ 2
end

-- The letter ----------------------------------------------------------------------------------------------------------------------------------
local function start(event: any): Letter
	local body = event.body :: Model
	local calm, heard = Fx.calm(), GearFxNotice.Sound
	local lite = calm or Fx.few(10) < 7
	local by, me = Players:GetPlayerByUserId(event.by), Players.LocalPlayer
	local mine = by ~= nil and by == me and not event.late
	local key = `Notice {Fx.id(body)}`
	local lasts = math.max(1, (event.stops or event.when + 40) - event.when)
	local letter: Letter = { leaves = nil, off = nil } :: any
	local cast: Fx.Cast
	local cries = RunText.name(tostring(event.name or "")):upper()

	local clock: Fx.Model, hand: Fx.Model, box: Fx.Model
	local writes: ((number) -> ())? = nil
	local lamp: PointLight, drip: ParticleEmitter
	local sign: BillboardGui?, tells: TextLabel?
	local spotlight: BasePart, spotted: Decal
	local halo: BasePart, shines: { Decal }, shaft: Beam, lower: Attachment
	local door: Door?
	local hush: ColorCorrectionEffect?
	local built, hidden, looked = false, true, 0
	local root = rootOf(body)
	local high, broad = 6, 4
	local place = CF(event.at or Vector3.zero)
	local filmed: boolean? = nil
	local seat: Film.Side? = nil
	local eyes = CF()

	local function build()
		built = true
		clock, hand = Shock.bring(cast, "GearNoticeClock", V(3.3, 3.3, 0.2), INK), Shock.bring(cast, "GearNoticeHand", V(0.3, 1.2, 0.2), INK)
		box = Shock.bring(cast, "GearNoticeBox", V(3, 1.45, 1.9), CARD)
		lamp = Fx.light(cast, LILAC, 15)
		lamp.Parent = Fx.spot(cast, place)
		drip = Fx.emitter(Fx.spot(cast, place), "NoticeInk", { LightInfluence = 0.5, EmissionDirection = Enum.NormalId.Bottom, Speed = N(0, 0.6), SpreadAngle = Vector2.new(40, 40), Acceleration = V(0, -26, 0), Lifetime = N(0.35, 0.6), Size = Fx.swell(0.12, 0.26, 0.2, 0.08) })
		drip.Rate, drip.Enabled = 0, false
		spotlight = Fx.part(cast, "Spot", V(1, 0.05, 1), WHITE)
		spotlight.Transparency = 1
		spotted = Fx.picture(spotlight, "NoticeSpot", Enum.NormalId.Top)
		spotted.Transparency = 1
		halo = Fx.part(cast, "Halo", V(1, 1, 0.05), WHITE)
		halo.Transparency = 1
		shines = { Fx.picture(halo, "NoticeHalo", Enum.NormalId.Front) }
		shines[1].Transparency = 1
		lower = Fx.spot(cast, place)
		shaft = Fx.beam(cast, "NoticeShaft", Fx.spot(cast, place), lower, { LightInfluence = 0, LightEmission = 0.6, Segments = 1, Enabled = false })
		pcall(function() -- through walls, for whoever is far away
			local gui, line, rest, edge = Instance.new("BillboardGui"), Instance.new("TextLabel"), Instance.new("TextLabel"), Instance.new("UIStroke")
			gui.Name, gui.Size, gui.AlwaysOnTop, gui.LightInfluence, gui.MaxDistance, gui.Enabled = "Notice", UDim2.fromOffset(150, 44), true, 0, 700, false
			for i, label in { line, rest } do
				label.BackgroundTransparency, label.TextColor3, label.FontFace = 1, if i == 1 then Color3.fromHex("E6D8FF") else WHITE, Font.new("rbxasset://fonts/families/LuckiestGuy.json")
				label.Size, label.Position, label.TextScaled, label.Parent = UDim2.fromScale(1, if i == 1 then 0.42 else 0.58), UDim2.fromScale(0, if i == 1 then 0 else 0.42), true, gui
				local stroke = if i == 1 then edge else edge:Clone()
				stroke.Color, stroke.Thickness, stroke.Parent = Color3.fromHex("2A1060"), 2, label
			end
			line.Text = cries
			gui.Adornee, gui.Parent = cast.anchor, cast.folder
			sign, tells = gui, rest
		end)
	end

	-- The film: what the ink does to the one it means
	local function shoot(t: number, face: Vector3)
		if filmed == nil then
			local camera = workspace.CurrentCamera
			eyes = if camera then camera.CFrame else eyes
			filmed = Film.begin(key)
		end
		if not filmed or not Film.on(key) then
			return
		end
		if t >= HOME then
			Film.home()
			return
		end
		Film.body(false)
		local middle = place.Position + UP * (high * 0.62)
		seat = seat or Film.side(middle, face, 6 + broad * 1.3, 0, { 0.3, -0.3, 0.7, -0.7, 1.1, -1.1, 1.7, -1.7, 2.4, -2.4, 3.1 }, true)
		local side = seat :: Film.Side
		local u = span(t, CUTS, HOME)
		local hits = if t > STAMPS then math.exp(-(t - STAMPS) * 8) else 0
		local n = math.floor(t * 36)
		local shake = V(roll(4, n) - 0.5, roll(5, n) - 0.5, roll(6, n) - 0.5) * 0.6 * hits
		local far = math.min(side.far, (3.6 + broad * 1.05) + 1.8 * out(span(t, STAMPS, STAMPS + 0.3), 2) + 0.5 * u)
		local at = middle + A(0, 0.16 - 0.3 * u, 0):VectorToWorldSpace(side.way) * far + UP * (-high * 0.34) + shake
		local goal = middle + UP * (if t < STAMPS then -0.4 + 1.2 * soft(span(t, CUTS, STAMPS)) else 1 + 0.3 * u)
		Film.to(at, goal, 66 + 12 * hits)
	end

	cast = Fx.start(key, event.when, lasts + 20, function(t, dt)
		if not built then
			build()
		end
		root = if root and root.Parent then root else rootOf(body)
		local leaves = letter.leaves
		local s = if leaves then event.when + t - leaves.when else -1
		local lives = body.Parent ~= nil and root ~= nil
		if letter.off and not (leaves and s > GOES) or not lives and not leaves then -- nothing comes of it
			if clock.pieces[1].part.Transparency < 1 and t > STAMPS then
				drops(cast, cast.anchor.Position, if lite then 4 else 12, 12, 0.5)
			end
			Fx.stop(key)
			return
		end
		if leaves and s > OVER then
			Fx.stop(key)
			return
		end
		if lives then
			local part = root :: BasePart
			place = CF(part.Position - UP * part.Size.Y / 2) * CFrame.lookAlong(Vector3.zero, flat(part.CFrame.LookVector, Vector3.zAxis))
			local tall, wide = Fx.Measure(body)
			if s < 0 then
				high += ((tall or part.Size.Y) - high) * (1 - math.exp(-6 * dt))
				broad += ((if wide then math.min(wide, 9) else math.max(part.Size.X, part.Size.Z)) - broad) * (1 - math.exp(-6 * dt))
			end
		end
		local camera = workspace.CurrentCamera
		local eye = if camera then camera.CFrame.Position else place.Position + UP * 4 + Vector3.zAxis * 10
		local face = place.LookVector

		-- The name
		if mine and not calm and t < HOME + 0.3 then
			writes = writes or writing(cast, cries, lite);
			(writes :: (number) -> ())(t)
			Fx.beat(cast, t, 0.02, "writes", function()
				heard("NtWrite", eye, 0.8, 30)
			end)
			Fx.beat(cast, t, FLIPS, "flips", function()
				heard("NtFlip", eye, 0.7, 30)
			end)
			if t >= CUTS then
				shoot(t, face)
			end
		elseif filmed then
			Film.cut(key)
			filmed = false
		end

		-- The clock
		local size = math.clamp(broad / 3.9, 0.85, 1.9)
		local tops = place.Position + UP * (high + 1.9 * size)
		if t > STAMPS - 0.16 and s < 0.2 then
			local falls = if calm then 0 else span(t, STAMPS, STAMPS - 0.16)
			local left = math.max(0, lasts - t)
			local x = t - math.floor(t)
			local nervous = if calm then 0 else span(left, LAST, 0)
			local beat = if calm then 0 else math.exp(-x * 9) * (0.05 + 0.10 * nervous)
			local squash = if calm then 1 else keys(t, { STAMPS, 0.72, STAMPS + 0.07, 1.14, STAMPS + 0.16, 0.96, STAMPS + 0.26, 1 })
			local bursts = if s > 0 then s / 0.2 else 0
			local shakes = 0.05 * nervous * math.sin(t * 40)
			local look = CFrame.lookAlong(tops + UP * (falls * 9 + (if calm then 0 else 0.12 * math.sin(t * 1.6))), flat(eye - tops, Vector3.zAxis))
			local scale = V(size * (2 - squash) * (1 + 0.5 * falls + beat + 0.4 * bursts), size * squash * (1 + 0.5 * falls + beat + 0.4 * bursts), size)
			cast.anchor.CFrame = look
			Fx.set(clock, look * A(0, 0, shakes), scale, if bursts >= 1 then 1 else 0)
			local whirls = if calm then 0 else (1 - out(span(t, STAMPS, STAMPS + 0.75), 3)) * 15
			local jumps = if calm then t / lasts else (math.floor(t) + over(span(x, 0, 0.16), 1.4)) / lasts
			Fx.set(hand, look * CF(0, 0, -0.1 * size) * A(0, 0, math.pi * 2 * math.min(1, jumps) - whirls + shakes * 2), scale * V(1, 1, 1), if bursts >= 1 then 1 else 0);
			(lamp.Parent :: Attachment).WorldPosition = look.Position + look.LookVector * 1.6
			local shows = (1 - bursts) * soft(span(t, STAMPS - 0.02, STAMPS + 0.25))
			local wide = 2 * 3.5 * size * (1 + 0.04 * math.sin(t * 2.2) + 0.5 * beat) -- the rim of the clock lies at half of the picture
			halo.CFrame, halo.Size = look * CF(0, 0, 0.16 * size) * A(0, 0, 0.05 * math.sin(t * 0.9)), V(wide, wide, 0.05)
			shines[1].Transparency = 1 - 0.95 * shows
			local head = shaft.Attachment0 :: Attachment
			head.WorldPosition, lower.WorldPosition = look.Position - UP * 1.1 * size, place.Position + UP * 0.1
			shaft.Width0, shaft.Width1 = 2.2 * size, broad + 3.5
			shaft.Transparency, shaft.Enabled = NumberSequence.new(1 - 0.62 * shows), shows > 0.02
			spotlight.Size, spotlight.CFrame = V(broad + 4, 0.05, broad + 4), CF(place.Position + UP * 0.17)
			spotted.Transparency = 1 - 0.5 * shows
			lamp.Brightness = (0.45 + 1.6 * beat + (if t < STAMPS + 0.4 and Fx.flashes() then 1.2 * (1 - span(t, STAMPS, STAMPS + 0.4)) else 0)) * Fx.dim() * (1 - bursts);
			(drip.Parent :: Attachment).WorldPosition = look * V((roll(3, math.floor(t * 5)) - 0.5) * 2.4 * size, -1.75 * size, 0)
			drip.Enabled, drip.Rate = not calm and t > STAMPS + 0.2, if lite then 1.5 else 3 + 7 * nervous
			if sign and tells then
				local hides = (look.Position - eye).Magnitude
				if math.floor(t * 3) ~= looked then
					looked = math.floor(t * 3)
					hidden = hides > 45 or Fx.ray(eye, (look.Position - eye) * 0.97) ~= nil
				end
				sign.Enabled = hidden and t > STAMPS and s < 0 and not Film.on(key)
				tells.Text = `{math.floor(left / 60)}:{string.format("%02d", math.ceil(left) % 60)}`
			end
			if t > STAMPS + 0.9 and s < 0 and (look.Position - eye).Magnitude < 46 then
				Fx.beat(cast, t, math.floor(t), `tick{math.floor(t)}`, function()
					heard("NtTick", look.Position, 0.16 + 0.34 * nervous, 46)
				end)
			end
			Fx.beat(cast, t, STAMPS, "stamps", function()
				heard("NtStamp", look.Position, 1, 110)
				if not calm then
					drops(cast, look.Position, if lite then 7 else 20, 24, 0.8 * size)
					Fx.throw(Fx.spot(cast, CF(place.Position + UP * 0.4)), "HugeDust", if lite then 3 else 6, { Color = Shock.floor(place.Position + UP, 3):Lerp(WHITE, 0.5), EmissionDirection = Enum.NormalId.Top, Speed = N(15, 24), SpreadAngle = Vector2.new(88, 88), Drag = 4, Lifetime = N(0.3, 0.55), Size = Fx.swell(0.4, 1.1, 1.3, 0.2) })
				end
			end)
		else
			Fx.hide(clock)
			Fx.hide(hand)
			shines[1].Transparency, shaft.Enabled = 1, false
			lamp.Brightness, drip.Enabled = 0, false
			if sign then
				sign.Enabled = false
			end
		end
		if s < 0 then
			if lives and not calm and t > STAMPS and t < STAMPS + 0.7 then -- it did not see that coming
				Fx.Tugs[body] = CF(UP * 0.9 * math.abs(math.sin(span(t, STAMPS + 0.05, STAMPS + 0.45) * math.pi))) * CFrame.fromAxisAngle(place.RightVector, keys(t, { STAMPS, 0, STAMPS + 0.07, -0.3, STAMPS + 0.4, 0.14, STAMPS + 0.7, 0 }))
			elseif t < STAMPS + 1 then
				Fx.Tugs[body] = nil
			end
			return
		end

		-- The farewell ----------------------------------------------------------------------------------------------------------------------
		local bye = leaves :: Farewell
		if not bye.feet then
			bye.feet, bye.own, bye.sees = place.Position, place, (eye - place.Position).Magnitude < 50
			if bye.sees and not calm and Lighting then
				local new = Instance.new("ColorCorrectionEffect")
				new.Name, new.Parent, hush = "GearNotice", Lighting, new
			end
		end
		local feet, own = bye.feet :: Vector3, bye.own :: CFrame
		local way, far = bye.way, bye.far - BEFORE
		if hush then
			local much = soft(span(s, 0, 0.4)) * (1 - soft(span(s, OPENS, OPENS + 0.7)))
			hush.Saturation, hush.Brightness, hush.Contrast = -0.5 * much, -0.05 * much, 0.08 * much
		end
		Fx.beat(cast, s, 0, "hush", function()
			heard("NtHush", feet, 0.9, 90)
			if not calm then
				drops(cast, cast.anchor.Position, if lite then 8 else 24, 15, 0.7 * size)
			end
		end)
		local ring = (broad + 5) * (if calm then 1 else over(span(s, 0.05, 0.35), 1))
		spotlight.Size, spotlight.CFrame = V(math.max(0.1, ring), 0.05, math.max(0.1, ring)), CF((if lives then place.Position else feet) + UP * 0.17)
		spotted.Transparency = 1 - 0.7 * soft(span(s, 0.05, 0.3)) * (1 - 0.75 * soft(span(s, OPENS, OPENS + 0.4))) * (1 - soft(span(s, GOES, GOES + 0.5)))

		-- Whom it looks at: nobody, then whoever looks at it, then the door
		local looks = flat(eye - feet, own.LookVector)
		local from, mid, to = yaw(own.LookVector), yaw(looks), yaw(way)
		local function near(a: number, b: number): number
			return a + (b - a + math.pi) % (2 * math.pi) - math.pi
		end
		mid = near(from, mid)
		to = near(mid, to)
		local heading = from + (mid - from) * soft(span(s, WAVES - 0.35, WAVES)) + (to - mid) * soft(span(s, MUG - 0.1, GOES + 0.05))
		local hangs = soft(span(s, HANGS, HANGS + 0.4)) * (1 - soft(span(s, WAVES - 0.3, WAVES))) + 0.5 * soft(span(s, MUG - 0.1, GOES + 0.1))
		local waves = if calm then 0 else span(s, WAVES, WAVES + 0.15) * (1 - span(s, MUG - 0.25, MUG - 0.1))
		local steps = if s > GOES and not calm then math.abs(math.sin((s - GOES) * 11)) else 0
		local catches = if calm then 0 else keys(s, { BOX, 0, BOX + 0.06, 1, BOX + 0.2, -0.35, BOX + 0.32, 0 })
		local facing = CFrame.fromAxisAngle(UP, heading)
		local sides = facing.LookVector
		if lives then
			local at = place.Position
			Fx.Tugs[body] = CF(UP * (0.12 * steps + 0.35 * waves * math.abs(math.sin(s * 9)))) * CFrame.fromAxisAngle(facing.RightVector, -0.2 * hangs - 0.12 * catches) * CFrame.fromAxisAngle(sides, waves * 0.13 * math.sin(s * 9)) * CFrame.fromAxisAngle(UP, heading - yaw(face))
			local goes = (at - feet):Dot(way) -- studs of its way
			local into = span(goes, far - broad * 0.62 - 0.4, far - broad * 0.2)
			Fx.Shown[body] = if s > GOES and into > 0 then { fill = Color3.fromHex("FFE9B8"), share = 0.9 * into, line = 0, hide = into >= 1 } else nil
			local load_ = math.clamp(broad / 3.9, 0.7, 1.8) * 0.66
			local drop = if calm then 0 else (1 - span(s, BOX - 0.3, BOX)) ^ 1
			local carried = CF(at + UP * (0.72 * load_ + high * 0.1 + 14 * drop * drop - 0.3 * catches * load_ + 0.1 * steps)) * facing * CF(-math.min(broad, 6) * 0.24 * waves, 0, -(math.min(broad, 6) * 0.42 + 0.75 * load_)) * A(-0.14 * hangs + 0.5 * drop, 0, waves * 0.07 * math.sin(s * 9))
			if s > BOX - 0.3 and into < 1 then
				Fx.set(box, carried, V(load_, load_ * (1 - 0.2 * math.max(0, catches)), load_) * (if calm then soft(span(s, BOX - 0.3, BOX)) else 1), 0)
			else
				Fx.hide(box)
			end
			if waves > 0.5 then
				for k = 0, 2 do
					Fx.beat(cast, s, WAVES + 0.12 + 0.33 * k, `wave{k}`, function()
						local side = (looks:Cross(UP)) * (broad * 0.5 + 0.5)
						Fx.throw(Fx.spot(cast, CF(at + side + UP * (high * 0.86))), "NoticeWave", 1, { LightInfluence = 0, Speed = N(0.4), EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.zero, Rotation = N(-8, 8), Lifetime = N(0.24), Size = Fx.swell(1.1 * size, 1.6 * size, 1.7 * size, 0) })
						heard("NtWave", at, 0.5, 45)
					end)
				end
			end
		else
			Fx.hide(box)
			Fx.Shown[body] = nil
		end
		Fx.beat(cast, s, BOX, "box", function()
			heard("NtBox", feet, 0.9, 70)
			if not calm then
				Fx.throw(Fx.spot(cast, CF(feet + UP * high * 0.45)), "HugeDust", if lite then 2 else 6, { Color = CARD:Lerp(WHITE, 0.45), Speed = N(3, 9), SpreadAngle = Vector2.new(180, 180), Drag = 4, Lifetime = N(0.3, 0.6), Size = Fx.swell(0.3, 0.9, 1, 0.2) })
			end
		end)

		-- The door nobody has seen before
		if s > DOOR - 0.05 and not door then
			local above = Fx.ray(feet + UP, UP * 24)
			local roof = if above then above.Distance + 1 else 24
			door = raise(cast, CFrame.lookAlong(feet + way * far, -way), math.max(0.6, math.min(math.clamp(math.max(broad / 3.7, high / 6.9), 0.95, 2), (roof - 0.2) / 8.9)))
		end
		if door then
			swing(door, s, calm)
		end
		Fx.beat(cast, s, DOOR + 0.1, "door", function()
			heard("NtDoor", feet + way * far, 0.9, 80)
			if not calm then
				Fx.throw(Fx.spot(cast, CF(feet + way * far + UP * 0.4)), "HugeDust", if lite then 3 else 8, { Color = Shock.floor(feet + UP, 3):Lerp(WHITE, 0.5), EmissionDirection = Enum.NormalId.Top, Speed = N(7, 15), SpreadAngle = Vector2.new(86, 86), Drag = 3.4, Lifetime = N(0.4, 0.8), Size = Fx.swell(0.5, 1.5, 1.7, 0.3) })
			end
		end)
		Fx.beat(cast, s, OPENS, "opens", function()
			heard("NtOpen", feet + way * far, 0.9, 80)
			for k = 1, if lite then 0 else 4 do
				Fx.throw(Fx.spot(cast, CFrame.lookAlong(feet + way * (far - k) + UP * (1 + k), -way)), "Spark", 3, { Color = Color3.fromHex("FFE2A6"), LightInfluence = 0, Speed = N(0.4, 2), SpreadAngle = Vector2.new(70, 70), Lifetime = N(1.6, 3), Size = Fx.swell(0.05, 0.16, 0.14, 0.3) })
			end
		end)
		Fx.beat(cast, s, SHUTS, "shuts", function()
			heard("NtShut", feet + way * far, 1, 80)
		end)
		Fx.beat(cast, s, FOLDS + 0.2, "gone", function()
			if not calm then
				Fx.throw(Fx.spot(cast, CF(feet + way * far + UP * 0.6)), "HugeDust", if lite then 2 else 5, { Color = PAPER, EmissionDirection = Enum.NormalId.Top, Speed = N(4, 9), SpreadAngle = Vector2.new(86, 86), Drag = 3.4, Lifetime = N(0.4, 0.7), Size = Fx.swell(0.5, 1.3, 1.5, 0.3) })
			end
		end)
		Fx.beat(cast, s, MUG, "mug", function()
			GearFxNotice.Mug(feet + facing.RightVector * (broad * 0.5 + 0.6), event.when + t, high * 0.4)
		end)
	end)
	letter.cast = cast
	letters[body] = letter
	table.insert(cast.undo, function()
		if letters[body] == letter then
			letters[body] = nil
		end
		Fx.Tugs[body], Fx.Shown[body] = nil, nil
		if hush then
			hush:Destroy()
		end
		Film.cut(key)
	end)
	return letter
end

-- What is left of it
local mugs = 0
function GearFxNotice.Mug(at: Vector3, when: number, from: number)
	mugs += 1
	local cast: Fx.Cast
	local mug: Fx.Model
	local foot = Fx.ray(at + UP * 3, UP * -10)
	local floor = if foot then foot.Position else at
	local calm, heard = Fx.calm(), GearFxNotice.Sound
	local steam: ParticleEmitter
	cast = Fx.start(`Mug {mugs}`, when, STAYS + 0.5, function(t)
		if not mug then
			mug = Shock.bring(cast, "GearNoticeMug", V(0.9, 1, 0.9), PAPER)
			steam = Fx.emitter(Fx.spot(cast, CF(floor + UP * 1.1)), "HugeDust", { Color = WHITE, LightInfluence = 0.8, EmissionDirection = Enum.NormalId.Top, Speed = N(0.5, 1), SpreadAngle = Vector2.new(8, 8), Lifetime = N(1, 1.6), Size = Fx.swell(0.06, 0.2, 0.26, 0.05), Transparency = Fx.fade(0.5, 0.4) })
			steam.Rate = 0
		end
		local high = if calm then 0 elseif t < 0.28 then from * (1 - (t / 0.28) ^ 2) else keys(t, { 0.28, 0, 0.38, 0.5, 0.48, 0, 0.53, 0.14, 0.58, 0 })
		local rolls = if calm or t > 1.1 then 0 else math.exp(-t * 3) * math.sin(t * 26) * 0.35
		local leaves = span(t, STAYS, STAYS + 0.3)
		Fx.set(mug, CF(floor + UP * high) * A(rolls * 0.6, cast.seed, rolls), Vector3.one * (1 - leaves) * (if t < 0 then 0.01 else 1), if leaves >= 1 then 1 else 0)
		steam.Rate = if t > 1 and t < STAYS - 2 and not calm then 2.2 else 0
		steam.Enabled = steam.Rate > 0
		Fx.beat(cast, t, 0.28, "clinks", function()
			heard("NtMug", floor, 0.7, 45)
		end)
	end)
end

function GearFxNotice.Stamp(event: any)
	if not event.body or not event.body.Parent then
		return
	end
	local me = Players.LocalPlayer
	if me and event.by == me.UserId and not event.late then
		GearFxNotice.Done()
	end
	start(event)
end

function GearFxNotice.Leave(event: any)
	local body = event.body :: Model?
	if not body or not body.Parent then
		return
	end
	local letter = letters[body] or start({ kind = event.kind, body = body, by = event.by, when = event.when - 60, stops = event.when, at = event.at, name = "", late = true })
	letter.leaves = { when = event.when, way = flat(event.way or Vector3.zAxis, Vector3.zAxis), far = event.far or 6 }
	letter.cast.ends = math.max(letter.cast.ends, event.when - letter.cast.when + OVER + 1)
end

function GearFxNotice.Off(event: any)
	local letter = event.body and letters[event.body]
	if letter then
		letter.off = event.when
	end
end

-- For whoever came later: the letters that are still running.
local looksAgain = 0
function GearFxNotice.Watch(clock: number)
	if clock < looksAgain then
		return
	end
	looksAgain = clock + 2
	local map = workspace:FindFirstChild("ContractMap")
	for _, body in if map then map:GetChildren() else {} do
		local till = body:GetAttribute("NoticeTill")
		if till and till > clock + 1 and body:IsA("Model") and not letters[body] then
			start({ body = body, by = 0, when = clock - 3, stops = till, at = body:GetPivot().Position, name = body:GetAttribute("NoticeName"), late = true })
		end
	end
end

return GearFxNotice
