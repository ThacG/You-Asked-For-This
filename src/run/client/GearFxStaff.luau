--!strict
-- The staff entrance, see vfx/GearStaff/BRIEF.md. Somebody only carries the handle. It stops dead in the air, and the door it belongs to falls down
-- behind it, here and beside the capsule at the same moment. Moment 0 is when both burst open. Behind each opening hangs a picture of the other
-- side on a plane some way back, and it is moved for every frame so that it looks like a room one could walk into. Both doors hang on one
-- unseen part in workspace.GearWorld, for whoever comes later. Who goes through only the server says, GearFxDoors draws that.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = script.Parent
local Art = require(ReplicatedStorage.Common.Art)
local Doors = require(Client:WaitForChild("GearFxDoors"))
local Fx = require(Client:WaitForChild("GearFx"))
local Shock = require(Client:WaitForChild("GearFxShock"))

local GearFxStaff = {}

local V, CF, A, N = Vector3.new, CFrame.new, CFrame.Angles, NumberRange.new
local UP, FLAT, WHITE = Vector3.yAxis, Vector3.new(1, 0, 1), Color3.new(1, 1, 1)
local STEEL, PAPER, WARM, COLD = Color3.fromHex("A8A29A"), Color3.fromHex("EFE2C4"), Color3.fromHex("FFDDA8"), Color3.fromHex("7FA8F0")
local GREEN, RED, OFF = Color3.fromHex("1FB85E"), Color3.fromHex("C4261A"), Color3.fromHex("27332C") -- of the lamp. Shining things come out brighter
local BEGINS = 2 -- seconds between the press and doors that open
local STOPS, SLAMS, DUSTS, LIT = -1.5, -0.95, { -0.72, -0.3 }, -0.24 -- the handle hangs in the air, the door is down, it shakes itself, the lamp goes on
local WIDE, HIGH = 4.3, 7.75 -- of the opening
local HINGE, FRONT = 2.11, 0.42 -- from the middle of the door to its leaf
local GRIP = V(-3.64, 3.65, -0.24) -- the handle on the leaf
local OPEN = math.rad(116)
local LAMPS = 8.88
local VIEW, BACK = 15, 4 -- how large the picture of the other side is and how far behind the door it hangs
local PIXELS = 40
local GLOW = 20 -- studs of light on the floor
local SLOW = 2 -- the last seconds
local GONE = 2.5 -- seconds after their time until all of it is gone
local span, soft, out, keys, roll = Fx.span, Fx.soft, Fx.out, Fx.keys, Fx.roll

GearFxStaff.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow
GearFxStaff.Hand = function(_: number): Vector3? -- set by GearShow
	return nil
end

type Door = {
	at: Vector3, stands: CFrame, frame: Fx.Model, leaf: Fx.Model, lamp: Fx.Model, lens: Fx.Model, handle: Fx.Model, pane: BasePart, gui: SurfaceGui, view: ImageLabel,
	patch: BasePart, glow: ImageLabel, long: number, light: PointLight, beam: SpotLight, slabs: { Fx.Slab }, tint: Color3, home: boolean, kick: number, still: boolean,
}
type Pair = { cast: Fx.Cast, name: string, begins: number, stops: number, part: BasePart?, doors: { Door }, over: { at: number, flat: boolean }? }
local pairs_: { [string]: Pair } = {}

local function key(at: Vector3): string
	return `Staff {math.round(at.X)} {math.round(at.Y)} {math.round(at.Z)}`
end

local function puff(cast: Fx.Cast, at: CFrame, tint: Color3, count: number, speed: number, size: number)
	Fx.throw(Fx.spot(cast, at), "HugeDust", count, { Color = tint:Lerp(WHITE, 0.45), EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(60, 14), Speed = N(speed * 0.4, speed), Drag = 3, Lifetime = N(0.5, 1), Size = Fx.swell(size * 0.4, size, size * 1.15, 0.3) })
end
local function papers(cast: Fx.Cast, at: CFrame, count: number, speed: NumberRange, wide: number, life: NumberRange, falls: number)
	Fx.throw(Fx.spot(cast, at), "PaperTurn", count, { LightInfluence = 0.5, EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(wide, wide * 0.7), Speed = speed, Drag = if falls > 0 then 1.6 else 0, Acceleration = UP * -falls, Lifetime = life, Size = Fx.swell(0.5, 1.3, 1.1, 0.3) })
end

-- What is behind the opening, for somebody who looks from here: a plane BACK studs away, seen through a window.
local function look(door: Door, camera: Vector3)
	local eye = door.pane.CFrame:PointToObjectSpace(camera)
	local far = -eye.Z
	if far < 0.2 then
		return
	end
	local share = far / (far + BACK)
	local size = VIEW * share * PIXELS
	local x = -eye.X * (1 - share) -- to the right of somebody in front of it is the left of the door
	local y = (eye.Y + HIGH / 2 - 4.2) * (1 - share) + 4.2 - HIGH / 2 -- the picture was taken 4.2 above the floor
	door.view.Size = UDim2.fromOffset(size, size)
	door.view.Position = UDim2.fromOffset((WIDE / 2 + x) * PIXELS, (HIGH / 2 - y) * PIXELS)
end

local function start(name: string, given: { at: Vector3, face: Vector3, to: Vector3, turn: Vector3, pressed: number, begins: number, stops: number, by: number, part: BasePart? }): Pair
	local calm, heard = Fx.calm(), GearFxStaff.Sound
	local lite = calm or Fx.few(10) < 7 -- a phone
	local pace = math.max(0.3, given.begins - given.pressed) / BEGINS
	local me = Players.LocalPlayer
	local mine = me ~= nil and given.by == me.UserId
	local pair: Pair = nil :: any
	local cast: Fx.Cast
	local home: Model
	local hand: Vector3? = nil

	local function raise(at: Vector3, face: Vector3, far: boolean): Door
		local stands = CFrame.lookAlong(at, face)
		local door: Door = { at = at, stands = stands, home = far, kick = 0, still = false, slabs = {} } :: any
		for field, row in { frame = { "GearStaffFrame", V(6, 8.9, 1.5) }, leaf = { "GearStaffLeaf", V(4.2, 7.8, 0.4) }, lamp = { "GearStaffLamp", V(2.5, 1.2, 1.2) }, lens = { "GearStaffLens", V(1.8, 0.8, 0.8) }, handle = { "GearStaffHandle", V(1.5, 0.6, 0.8) } } :: { [string]: { any } } do
			local model = Shock.bring(cast, row[1], row[2], STEEL);
			(door :: any)[field] = model
			for _, piece in model.pieces do
				piece.part.CastShadow = field ~= "lens"
				piece.part.Parent = home
			end
		end
		Shock.plain(door.lens, OFF, Enum.Material.Neon)
		local pane = Fx.part(cast, "Pane", V(WIDE, HIGH, 0.05), Color3.fromHex("0A0C12"), Enum.Material.SmoothPlastic)
		pane.CFrame, pane.Transparency, pane.CastShadow = stands * CF(0, 0.15 + HIGH / 2, 0.12), 1, false
		local gui, view = Instance.new("SurfaceGui"), Instance.new("ImageLabel")
		gui.Face, gui.SizingMode, gui.PixelsPerStud, gui.LightInfluence, gui.Brightness = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, PIXELS, 0, if far then 1.1 else 2.1
		gui.ClipsDescendants, gui.Active, gui.Enabled, gui.MaxDistance = true, false, false, 180
		view.AnchorPoint, view.BackgroundTransparency, view.Image = Vector2.new(0.5, 0.5), 1, Art.of(if far then "FxStaffHall.png" else "FxStaffHome.png")
		view.Parent, gui.Parent = gui, pane
		door.pane, door.gui, door.view = pane, gui, view
		local wall = Fx.ray(at + UP * 1.2 + face, face * GLOW)
		door.long = if wall then math.max(3, (wall.Position - at).Magnitude) else GLOW
		door.patch = Fx.part(cast, "Patch", V(20, 0.05, 1), WHITE, Enum.Material.SmoothPlastic)
		door.patch.Transparency, door.patch.CastShadow = 1, false
		local sheet, glow = Instance.new("SurfaceGui"), Instance.new("ImageLabel") -- a Decal would be as dark as the floor
		sheet.Name, sheet.Face, sheet.SizingMode, sheet.CanvasSize, sheet.LightInfluence, sheet.Brightness, sheet.MaxDistance = "Light", Enum.NormalId.Top, Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(512, 512), 0, if far then 1.6 else 3, 180
		sheet.Active, glow.BackgroundTransparency, glow.Size, glow.Image, glow.ImageTransparency = false, 1, UDim2.fromScale(1, 1), Art.of("FxStaffLight.png"), 1
		glow.ImageColor3, glow.Rotation = if far then COLD else WHITE, -90 -- on top of a part, up in the picture is its left side
		glow.Parent, sheet.Parent = sheet, door.patch
		door.glow = glow
		local spot = Fx.spot(cast, stands * CF(-1.5, 3.2, -6.5))
		door.light = Fx.light(cast, if far then COLD else WARM, if far then 16 else 24)
		door.light.Parent = spot
		local lamp = Fx.spot(cast, stands * CF(0, 6.6, -0.2) * A(-0.42, 0, 0))
		local beam = Instance.new("SpotLight") -- the printed light drowns in the shine of a wet floor, this one does not
		beam.Face, beam.Angle, beam.Range, beam.Color, beam.Shadows, beam.Brightness, beam.Enabled = Enum.NormalId.Front, 62, 30, if far then COLD else WARM, false, 0, false
		beam.Parent = lamp
		door.beam = beam
		door.tint = Shock.floor(at, 3)
		if not calm then
			door.slabs = Fx.slabs(cast, Fx.ground(at + face * 3), if lite then 5 else 9, 3, math.atan2(-face.X, -face.Z))
		end
		return door
	end

	-- One door for this frame. t: since it opened. u: the same at its own pace before that. s: until its time is over, below 0. o: since then
	local function draw(door: Door, i: number, t: number, dt: number, u: number, s: number, o: number, flat: boolean)
		local stands = door.stands
		local shut, tips = o - 0.16, if o >= 0 then span(o, 1.05, 1.42) ^ 2.2 else 0
		local gone = if o >= 0 then soft(span(o, 1.5, 1.72)) else 0
		if flat and o >= 0 then
			tips, gone = 0, soft(span(o, 1.2, 1.5))
		end
		-- The handle: out of the hand, round and round, and then it stops in the air as if a door were there
		local grip = stands * CF(HINGE, 0, -FRONT) * CF(GRIP)
		if u < SLAMS then
			if u < -BEGINS then
				Fx.hide(door.handle)
			else
				hand = hand or GearFxStaff.Hand(given.by) or door.at + UP * 4
				local v = span(u, -BEGINS, STOPS)
				local from = if i == 1 then hand :: Vector3 else grip.Position + UP * 12
				local place = from:Lerp(grip.Position, if i == 1 then v else v * v) + UP * (if i == 1 then 9 * v * (1 - v) else 0)
				local jolt = if calm or u < STOPS then 0 else 0.5 * math.exp(-(u - STOPS) * 9) * math.sin((u - STOPS) * 46)
				local asks = if u > -1.2 and u < -1.02 and not calm then -0.45 * math.sin(span(u, -1.2, -1.02) * math.pi) else 0 -- somebody tries it. Nothing there yet
				Fx.set(door.handle, CF(place) * stands.Rotation * A(0, 0, (1 - v) * 20 + jolt + asks), Vector3.one * (if i == 1 then 0.6 + 0.4 * v else 1))
			end
		end
		if u < SLAMS - 0.17 then
			return
		end
		-- The door itself
		local falls = if u < SLAMS then (span(u, SLAMS, SLAMS - 0.17)) else 0
		local squash = if calm then 1 elseif flat and o >= 0 then 1 - 0.82 * out(o / 0.09) else keys(u, { SLAMS, 0.9, SLAMS + 0.05, 1.05, SLAMS + 0.12, 0.985, SLAMS + 0.2, 1 })
		local shakes = span(u, DUSTS[1], DUSTS[2])
		local wag = if calm or u >= 0 then 0 else math.sin(shakes * math.pi) * math.sin(u * 62) * 0.085
		local hit = if calm then 0 elseif t >= 0 then 0.05 * math.exp(-t * 8) * math.sin(t * 52) else 0
		local knock = if calm or shut < 0 then 0 else 0.05 * math.exp(-shut * 10) * math.sin(shut * 60)
		local lean = if u < SLAMS then 0.05 else 0.028 -- it never stands quite straight
		local base = stands * CF(0, falls * 26 * (if calm then 0 else 1), 0) * CF(0, 0, 0.6) * A(tips * math.pi / 2, 0, 0) * CF(0, 0, -0.6) * A(hit, wag, lean + wag * 0.5 + knock)
		local size = V(1 + (1 - squash) * 0.3, squash, 1) * (1 - gone)
		local clear = if gone >= 1 then 1 else 0
		if calm and u < 0 and o < 0 then -- it is simply there
			size *= soft(span(u, SLAMS - 0.17, SLAMS + 0.2))
		end
		Fx.set(door.frame, base, size, clear)
		Fx.set(door.lamp, base * CF(0, LAMPS * squash * (1 - gone), 0), size, clear)
		Fx.set(door.lens, base * CF(0, LAMPS * squash * (1 - gone), 0), size, clear)
		local blinks = s > -SLOW and math.floor((s + SLOW) * (if calm then 1.5 else 4)) % 2 == 0
		local on = if o > 0.3 then OFF elseif o >= 0 then RED elseif u < LIT then (if u > SLAMS and u < SLAMS + 0.09 then GREEN else OFF) elseif s > -SLOW then (if blinks then RED else OFF) else GREEN
		for _, piece in door.lens.pieces do
			piece.part.Color = on
		end
		-- Its leaf. Whoever goes through gives it a push
		door.kick *= math.exp(-3.2 * dt)
		local swing = if calm then soft(span(t, 0, 0.35)) else keys(t, { 0, 0, 0.13, 1.2, 0.27, 0.9, 0.42, 1.05, 0.58, 0.985, 0.72, 1 })
		local sways = if calm or o >= 0 then 0 else 0.02 * math.sin(t * 1.7) + door.kick * math.sin(t * 13) * 0.16
		local closes = if o < 0 then 1 elseif calm then 1 - soft(o / 0.16) else 1 - span(o, 0, 0.16) ^ 2
		local open = OPEN * (swing + sways) * closes
		local hinge = base * CF(HINGE, 0, -FRONT)
		Fx.set(door.leaf, hinge * A(0, -open, 0), size, clear)
		if u >= SLAMS and (o < 0 or o < 0.72) then
			local presses = if calm then 0 else keys(u, { -0.14, 0, -0.06, 0.75, 0.05, 0.75, 0.16, 0 })
			Fx.set(door.handle, hinge * A(0, -open, 0) * CF(GRIP * V(1, squash, 1)) * A(0, 0, presses + wag * 2 + (if o > 0.3 and not calm then 0.5 * out(span(o, 0.3, 0.5)) + 0.08 * math.sin(o * 50) else 0)), size, clear)
		end
		-- Behind it
		local seen = t >= 0 and o < 0.17
		door.gui.Enabled = seen
		door.pane.Transparency = if seen then 0 else 1
		if seen then
			look(door, workspace.CurrentCamera.CFrame.Position)
		end
		-- And what falls out of it
		local share = math.clamp(open / OPEN, 0, 1.1)
		local flick = if s > -SLOW and not blinks and Fx.flashes() then 0.75 else 1
		local long = math.max(0.1, door.long * math.min(1, share) ^ 1.5)
		door.patch.Size = V(20, 0.05, long)
		door.patch.CFrame = stands * CF(0, 0.2, -long / 2 - 0.3)
		door.glow.ImageTransparency = if t < 0 or share < 0.03 then 1 else 1 - (if door.home then 0.5 else 0.9) * (0.55 + 0.45 * Fx.dim()) * math.min(1, share) * flick
		local flash = if t >= 0 and t < 0.3 and Fx.flashes() then 1 * (1 - t / 0.3) else 0
		door.light.Brightness = if t < 0 then 0 else ((if door.home then 0.4 else 0.45) * Fx.dim() + (if door.home then 0 else flash)) * math.min(1, share) * flick
		door.light.Enabled = door.light.Brightness > 0.02 and not (lite and door.home)
		door.beam.Brightness = if t < 0 then 0 else (if door.home then 2 else 7) * (0.35 + 0.65 * Fx.dim()) * math.min(1, share) ^ 2 * flick
		door.beam.Enabled = door.beam.Brightness > 0.02 and not (lite and door.home)
		-- The floor
		if t < 1 or o >= 0 then
			local sinks = 1 - soft(span(o, 1.4, 1.7))
			Fx.heave(door.slabs, CF(door.at), function(slab)
				return (if u < SLAMS then 0 else keys(u - SLAMS - slab.late, { 0, 0, 0.06, 1.1, 0.2, 0.6, 0.3, 0.72, 0.42, 0.66 })) * sinks
			end, 0)
		end
		if o < 0.72 then
			return
		end
		-- The joke. It was only ever held by one screw
		local w = o - 0.72
		local down = 3.65
		local drops = if w < 0.3 then down * (1 - (w / 0.3) ^ 2) else keys(w, { 0.3, 0, 0.42, 0.75, 0.54, 0, 0.6, 0.18, 0.66, 0 })
		local away = math.min(1, w / 0.66)
		local leaves = 1 - soft(span(w, 1.25, 1.5))
		local lies = stands * CF(HINGE + GRIP.X + 0.5 * away, 0.18 + drops, -0.75 - 1.5 * away)
		Fx.set(door.handle, lies * A(0, 1.9 * away, 0) * A(if calm then -math.pi / 2 else -math.pi / 2 * soft(span(w, 0, 0.5)), 0, if calm then 0 else (1 - away) * 9), Vector3.one * math.max(0.01, leaves), if leaves < 0.03 then 1 else 0)
	end

	cast = Fx.start(name, given.begins, given.stops - given.begins + 2, function(t, dt)
		if not home then
			home = Instance.new("Model")
			home.Name, home.Parent = "Staff", cast.folder
			local line = Instance.new("Highlight") -- drawn in ink
			line.FillColor, line.FillTransparency, line.OutlineColor, line.OutlineTransparency = Color3.fromHex("FFE0B8"), 0.93, Color3.fromHex("14141A"), 0.1
			line.DepthMode, line.Adornee, line.Parent = Enum.HighlightDepthMode.Occluded, home, home
			pair.doors = { raise(given.at, given.face, false), raise(given.to, given.turn, true) }
		end
		local u = if t < 0 then t / pace else t
		local ends = pair.over
		local o = if ends then t - ends.at else -1
		local s = if ends then 0 else t - (pair.stops - pair.begins)
		Fx.beat(cast, u, -1.95, "tosses", function()
			heard("SfToss", given.at, 0.5, 40)
		end)
		Fx.beat(cast, u, STOPS, "stops", function()
			heard("SfStop", given.at, 0.8, 55)
		end)
		Fx.beat(cast, u, SLAMS, "slams", function()
			heard("SfSlam", given.at, 1, 95)
			heard("SfSlam", given.to, 0.7, 70)
			for _, door in if calm then {} else pair.doors do
				for k = 1, if lite then 3 else 7 do
					local turn = k / (if lite then 3 else 7) * 6.283
					puff(cast, CF(door.at + UP * 0.6) * A(0, turn, 0) * CF(0, 0, -2.4) * A(0.15, 0, 0), door.tint, 2, 20, 2.6)
				end
				Fx.throw(Fx.spot(cast, CF(door.at + UP * 0.4)), "HugeClods", if lite then 4 else 9, { Color = door.tint, EmissionDirection = Enum.NormalId.Top, Speed = N(16, 34), SpreadAngle = Vector2.new(62, 62), Acceleration = UP * -80, RotSpeed = N(-260, 260), Lifetime = N(0.5, 0.9), Size = Fx.swell(0.35, 0.7, 0.45, 0.2) })
			end
		end)
		if u >= SLAMS and u < SLAMS + 0.25 and (mine or (given.at - workspace.CurrentCamera.CFrame.Position).Magnitude < 26) then
			Fx.push(-5 * (1 - span(u, SLAMS, SLAMS + 0.25)), 0)
		end
		for k = 1, if calm then 0 else 4 do -- like a wet dog
			Fx.beat(cast, u, DUSTS[1] + 0.1 * k, `dust{k}`, function()
				if k == 1 then
					heard("SfShake", given.at, 0.7, 50)
				end
				for _, door in pair.doors do
					local side = if k % 2 == 0 then 1 else -1
					puff(cast, door.stands * CF(3.1 * side, 2 + 1.5 * k, 0) * A(0, -side * math.pi / 2, 0), PAPER, if lite then 1 else 2, 12, 1.9)
				end
			end)
		end
		Fx.beat(cast, u, LIT, "lit", function()
			heard("SfLamp", given.at, 0.7, 45)
		end)
		Fx.beat(cast, t, 0, "opens", function()
			heard("SfOpen", given.at, 1, 90)
			heard("SfOpen", given.to, 0.7, 70)
			if calm then
				return
			end
			local first, second = pair.doors[1], pair.doors[2]
			for k = 1, if lite then 3 else 8 do -- what lies about is drawn in, and comes out at the capsule
				local turn = (k / 8 - 0.5) * 1.9
				local from = first.stands * CF((if turn < 0 then -1 else 1) * (3.5 + 3 * math.abs(math.sin(turn))), 0.6 + 3 * roll(k, cast.seed), -2.5 - 3 * math.cos(turn))
				papers(cast, CFrame.lookAt(from.Position, first.stands * V(0, 3.8, 0)), 1, N(24, 30), 4, N(0.2, 0.25), 0)
			end
			papers(cast, second.stands * CF(0, 4, -1.2) * A(0.1, 0, 0), if lite then 3 else 9, N(12, 30), 24, N(0.9, 1.6), 14)
			for k = 1, if lite then 2 else 5 do -- dust that hangs in the light
				Fx.throw(Fx.spot(cast, first.stands * CF(0, 1 + 1.3 * k, -3 - k)), "Spark", 3, { Color = Color3.fromHex("FFE2A6"), LightInfluence = 0, Speed = N(0.4, 1.6), SpreadAngle = Vector2.new(180, 180), Lifetime = N(1.6, 3.4), Size = Fx.swell(0.05, 0.16, 0.14, 0.3) })
			end
		end)
		if t >= 0 and t < 0.3 and (mine or (given.at - workspace.CurrentCamera.CFrame.Position).Magnitude < 26) then
			Fx.push(-3 * (1 - t / 0.3), 0)
		end
		if t > 0.8 and s < -SLOW and not lite then -- the draught
			local n = math.floor(t / 1.6)
			Fx.beat(cast, t, n * 1.6, `sheet{n}`, function()
				local first = pair.doors[1]
				local side = if n % 2 == 0 then 3.4 else -3.4
				papers(cast, CFrame.lookAt((first.stands * CF(side, 0.8, -7)).Position, first.stands * V(0, 3.4, 0)), 1, N(13, 16), 3, N(0.45, 0.5), 0)
			end)
		end
		for k = 0, 3 do
			Fx.beat(cast, s, -SLOW + 0.5 * k, `blinks{k}`, function()
				heard("SfBlink", given.at, 0.5, 45)
				heard("SfBlink", given.to, 0.35, 40)
			end)
		end
		for i, door in pair.doors do
			if not door.still then
				draw(door, i, t, dt, u, s, o, ends ~= nil and ends.flat)
				door.still = o > GONE - 0.1
			end
		end
		if not ends then
			return
		end
		Fx.beat(cast, o, 0.14, "shuts", function()
			heard("SfShut", given.at, 0.9, 75)
			heard("SfShut", given.to, 0.6, 60)
			for _, door in if calm then {} else pair.doors do
				puff(cast, door.stands * CF(0, 3, -1) * A(0.2, 0, 0), PAPER, if lite then 2 else 4, 13, 2)
			end
		end)
		Fx.beat(cast, o, 0.3, "locks", function()
			heard("SfLock", given.at, 0.8, 55)
			heard("SfLock", given.to, 0.6, 45)
		end)
		Fx.beat(cast, o, 1.02, "ting", function()
			heard("SfTing", given.at, 0.7, 50)
			heard("SfTing", given.to, 0.5, 45)
		end)
		Fx.beat(cast, o, 1.42, "falls", function()
			heard("SfFall", given.at, 0.8, 65)
			heard("SfFall", given.to, 0.6, 55)
			for _, door in if calm or ends.flat then {} else pair.doors do
				for k = -1, 1, 2 do
					puff(cast, door.stands * CF(3.2 * k, 0.5, 4.5) * A(0, -k * math.pi / 2, 0), door.tint, if lite then 2 else 5, 15, 2.6)
				end
			end
		end)
	end)
	pair = { cast = cast, name = name, begins = given.begins, stops = given.stops, part = given.part, doors = {}, over = nil }
	pairs_[name] = pair
	table.insert(cast.undo, function()
		if pairs_[name] == pair then
			pairs_[name] = nil
		end
	end)
	return pair
end

local function flat(way: any, other: Vector3): Vector3
	local level = (way or other) * FLAT
	return if level.Magnitude > 0.05 then level.Unit else other
end

function GearFxStaff.Cast(event: any)
	local at, to = event.at :: Vector3, event.to :: Vector3?
	if not to or Fx.far(at) and Fx.far(to) or pairs_[key(at)] then
		return
	end
	start(key(at), { at = at, face = flat(event.face, Vector3.zAxis), to = to, turn = flat(event.turn, Vector3.zAxis), pressed = event.from or event.when - BEGINS, begins = event.when, stops = event.stops or event.when + 10, by = event.by })
end

local finished: { [BasePart]: boolean } = setmetatable({}, { __mode = "k" }) :: any
function GearFxStaff.Watch(clock: number)
	local world = workspace:FindFirstChild("GearWorld")
	for name, pair in pairs_ do
		local part = pair.part
		if part and not part.Parent and not pair.over then
			pair.part = nil
			task.delay(0.4, function() -- the word that it is over may come a moment after the part is gone
				if pairs_[name] == pair and not pair.over then
					Fx.stop(name)
				end
			end)
		end
	end
	for _, part in if world then world:GetChildren() else {} do
		local till, to = part:GetAttribute("Until") :: number?, part:GetAttribute("To") :: Vector3?
		if part.Name == "Staff" and till and to and not finished[part :: BasePart] then
			local at = (part :: BasePart).CFrame
			local pair = pairs_[key(at.Position)]
			if pair then
				pair.part = part :: BasePart
			elseif till > clock and not (Fx.far(at.Position) and Fx.far(to)) then
				start(key(at.Position), { at = at.Position, face = flat(at.LookVector, Vector3.zAxis), to = to, turn = flat(part:GetAttribute("Turn"), Vector3.zAxis), pressed = part:GetAttribute("From") or clock, begins = part:GetAttribute("Begins") or clock, stops = till, by = part:GetAttribute("By") or 0, part = part :: BasePart })
			end
		end
	end
end

function GearFxStaff.Off(event: any)
	local pair = pairs_[key(event.at)]
	if not pair or pair.over then
		return
	end
	if pair.part then
		finished[pair.part] = true
	end
	local t = workspace:GetServerTimeNow() - pair.begins
	if t < 0 or #pair.doors == 0 then -- it never opened
		Fx.stop(pair.name)
		return
	end
	pair.over = { at = t, flat = event.flat == true }
	pair.cast.ends = t + GONE
end

function GearFxStaff.Through(event: any)
	local pair = pairs_[key(event.at)] or (if event.to then pairs_[key(event.to)] else nil)
	for _, door in if pair then pair.doors else {} do
		door.kick = 1
	end
	Doors.Pass(event, "SfGo", "SfOut")
end

return GearFxStaff
