--!strict
-- The sticky note, see vfx/GearNote/BRIEF.md. The notes themselves hang on the unseen parts in GearWorld, so whoever comes later sees them
-- too. The jump has two parts, as in the swap shift: the leaves fold up round somebody when they press, and the rest only begins when the
-- server says that it has happened. Only looks.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Client = script.Parent
local Common = game:GetService("ReplicatedStorage"):WaitForChild("Common")
local Art = require(Common:WaitForChild("Art"))
local Fx = require(Client:WaitForChild("GearFx"))
local Poses = require(Client:WaitForChild("Poses"))
local Swap = require(Client:WaitForChild("GearFxSwap"))

local GearFxNote = {}

local V, CF, A, S, K, N = Vector3.new, CFrame.new, CFrame.Angles, NumberSequence.new, NumberSequenceKeypoint.new, NumberRange.new
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local YELLOW, PALE, LAMP = Color3.fromHex("FFD21F"), Color3.fromHex("FFF4D0"), Color3.fromHex("FFC936")
local FLIES = 0.16 -- seconds from the hand to the wall
local WAITS = 0.7 -- seconds after the moment in which the word of the server may still come
local ARRIVES = 0.14 -- the streak is there
local LEAVES = 6
local LONG, TALL = 8, 5.4 -- of a piece of the streak and of a leaf, as modelled
local span, soft, out, keys, roll = Fx.span, Fx.soft, Fx.out, Fx.keys, Fx.roll

GearFxNote.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow
GearFxNote.Hand = function(_: number): Vector3? return nil end

local function scraps(cast: Fx.Cast, at: CFrame, count: number, speed: NumberRange, wide: number, size: number)
	Fx.throw(Fx.spot(cast, at), "NoteScrap", count, { LightInfluence = 0.4, EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(wide, wide), Speed = speed, Lifetime = N(0.6, 1.3), Acceleration = UP * -18, Drag = 2.4,
		Size = S({ K(0, size, size * 0.4), K(0.8, size * 0.9, size * 0.35), K(1, 0) }), Squash = S({ K(0, 0), K(0.25, 1.2), K(0.5, -0.4), K(0.75, 1.3), K(1, 0) }), Rotation = N(0, 360), RotSpeed = N(-300, 300) })
end

-- The notes that hang somewhere ---------------------------------------------------------------------------------------------------------------

local bulges: { [number]: number } = {} -- somebody has just come out of this one, and when

local function hung(mark: BasePart): CFrame
	local off = mark:GetAttribute("Off") :: CFrame?
	if off then
		local who = mark:GetAttribute("Who") :: number?
		if who then
			local player = Players:GetPlayerByUserId(who)
			local root = player and player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			return if root then root.CFrame * off else mark.CFrame
		end
		local link = mark:FindFirstChild("Body") :: ObjectValue?
		local body = link and link.Value
		if body and body.Parent and body:IsA("PVInstance") then
			return body:GetPivot() * (if body:IsA("BasePart") then body:GetPivot():ToObjectSpace(body.CFrame) else CFrame.identity) * off
		end
	end
	return mark.CFrame
end

-- For whoever hung it up: where it is, also through walls.
local function sign(cast: Fx.Cast, name: string): (BillboardGui, ImageLabel, TextLabel)
	local gui, image, far = Instance.new("BillboardGui"), Instance.new("ImageLabel"), Instance.new("TextLabel")
	gui.Name, gui.AlwaysOnTop, gui.Size, gui.LightInfluence, gui.MaxDistance = "NoteSign", true, UDim2.fromOffset(40, 56), 0, 400
	image.BackgroundTransparency, image.Image, image.Size, image.Parent = 1, Art.of("FxNoteMark.png"), UDim2.fromOffset(40, 40), gui
	far.BackgroundTransparency, far.Position, far.Size, far.TextColor3, far.TextSize, far.Text = 1, UDim2.fromOffset(-10, 38), UDim2.fromOffset(60, 18), YELLOW, 15, name
	far.FontFace, far.Parent = Font.new("rbxasset://fonts/families/LuckiestGuy.json"), gui
	local stroke = Instance.new("UIStroke")
	stroke.Thickness, stroke.Color, stroke.Parent = 2, Fx.INK, far
	gui.Adornee, gui.Parent = Fx.spot(cast, CF(0, 0, 0)), cast.folder
	return gui, image, far
end

local function hang(mark: BasePart)
	local id, by, from = mark:GetAttribute("Id") :: number, mark:GetAttribute("By") :: number?, mark:GetAttribute("From") :: number
	local size, me = mark:GetAttribute("Size") :: number? or 0.8, Players.LocalPlayer
	local start = (if by then GearFxNote.Hand(by) else nil) or mark.Position
	local sheet: Fx.Model?, at, shown, gone = nil, mark.CFrame, true, nil :: number?
	local gui: BillboardGui?, image: ImageLabel?, far: TextLabel? = nil, nil, nil
	local turn = roll(id, 3) * 0.24 - 0.12 -- never quite straight
	local cast: Fx.Cast
	cast = Fx.start(`Note {id}`, from, math.huge, function(t)
		local calm = Fx.calm()
		local model = sheet
		if not model then
			model = Fx.model(cast, "GearNote") or Fx.plain(cast, { { "Note", V(3, 3, 0.06), V(0, -1.5, 0), YELLOW } }, V(3, 3, 0.06))
			sheet = model
			if me and by == me.UserId then
				gui, image, far = sign(cast, "")
			end
		end
		if gone == nil then
			if not mark.Parent then
				gone = t
				GearFxNote.Sound("NoPeel", at.Position, 0.45, 35)
			else
				at = hung(mark)
			end
		end
		local camera = workspace.CurrentCamera
		local away = if camera then (camera.CFrame.Position - at.Position).Magnitude else 0
		if gui and image and far then
			local spot = gui.Adornee :: Attachment
			spot.WorldPosition = at.Position
			gui.Enabled = gone == nil and away > 9
			image.ImageTransparency, far.TextTransparency = if away > 120 then 0.55 else 0.1, if away > 120 then 0.5 else 0
			far.Text = `{math.floor(away + 0.5)}`
		end
		local visible = away < 130 and mark:GetAttribute("Pocket") == nil
		if not visible then
			if shown then
				Fx.hide(model)
			end
			shown = false
			return
		end
		shown = true
		if gone then -- it peels off, sails down and turns over on the way
			local s = t - gone
			if s > 1.2 then
				Fx.stop(cast.name)
				return
			end
			local sway = if calm then 0 else math.sin(s * 7) * 0.7 * math.min(1, s * 3)
			local down = at.Position + at.LookVector * (0.5 * out(s / 0.3) + 0.4 * s) - UP * (if calm then 0 else 3.4 * s * s / (0.55 + s * 0.75)) + at.RightVector * sway
			local clear = if calm then s / 1.2 else 0
			Fx.set(model, CF(down) * at.Rotation * A(-s * 2.1, sway * 0.6, sway * 0.5 + turn) * CF(0, 1.5 * size, 0), Vector3.one * size * (1 - soft(span(s, 0.95, 1.2)) * (if calm then 0 else 1)), clear)
			return
		end
		local lands = if calm then 1 else span(t, 0, FLIES)
		if lands < 1 then -- it spins over from the hand
			local p = start:Lerp(at.Position, lands) + UP * 1.2 * math.sin(lands * math.pi)
			Fx.set(model, CF(p) * at.Rotation * A(0, 0, (1 - lands) * 7) * A((1 - lands) * 1.2, 0, 0) * CF(0, 1.5 * size * 0.6, 0), Vector3.one * size * (0.5 + 0.5 * lands), 0)
			return
		end
		Fx.beat(cast, t, FLIES, "slap", function()
			GearFxNote.Sound("NoSlap", at.Position, 0.7, 50)
			if not calm then
				scraps(cast, at, 3, N(5, 11), 70, 0.45)
				Fx.throw(Fx.spot(cast, at), "PaperPuff", 3, { Color = Color3.fromHex("F2DFA0"), EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(88, 88), Speed = N(4, 8), Lifetime = N(0.25, 0.4), Size = Fx.swell(0.3, 0.9, 1.1, 0.2), Transparency = Fx.fade(0.2, 0.3) })
			end
		end)
		local s = t - FLIES
		-- Pressed flat by the slap, and then the free end comes up again and trembles in a draught that nobody else feels
		local wide = if calm then 1 else keys(s, { 0, 1.32, 0.06, 0.94, 0.13, 1.04, 0.2, 1 })
		local lift = if calm then 0.05 else keys(s, { 0, -0.25, 0.12, 0.3, 0.3, 0.02 }) + 0.05 + 0.045 * math.sin(t * 2.1 + id) + 0.16 * math.max(0, math.sin(t * 0.7 + id * 2)) ^ 6 * (1 + 0.5 * math.sin(t * 19))
		local swell = bulges[id]
		if swell then
			local b = workspace:GetServerTimeNow() - swell
			if b > 1.2 then
				bulges[id] = nil
			elseif not calm then
				wide *= keys(b, { 0, 1, 0.1, 2, 0.16, 2.3, 0.3, 1.9, 0.42, 0.9, 0.5, 1.06, 0.58, 1 })
				lift += keys(b, { 0, 0, 0.1, 0.7, 0.3, 1.1, 0.5, -0.1, 0.62, 0.25, 0.8, 0 })
			end
		end
		local scale = size * wide
		Fx.set(model, at * A(0, 0, turn) * CF(0, 1.5 * scale, 0) * A(lift, 0, 0), Vector3.one * scale, 0)
	end)
end

function GearFxNote.Watch(_: number)
	local home = workspace:FindFirstChild("GearWorld")
	for _, item in if home then home:GetChildren() else {} do
		if item.Name == "Note" and item:GetAttribute("Id") and not Fx.get(`Note {item:GetAttribute("Id")}`) and Fx.on() then
			hang(item :: BasePart)
		end
	end
end

-- Six leaves that stand round a body ---------------------------------------------------------------------------------------------------------

type Bud = { leaves: { Fx.Model }, face: number }
local function bud(cast: Fx.Cast, seed: number): Bud
	local list = {}
	local lit = Swap.Lit(cast, Color3.fromHex("FFC91A"), 0.42)
	for i = 1, LEAVES do
		list[i] = Fx.model(cast, "GearNoteLeaf") or Fx.plain(cast, { { "Leaf", V(2.2, TALL, 0.06), V(0, TALL / 2, 0), YELLOW } }, V(2.2, TALL, 0.06))
		Fx.hide(list[i])
		lit(list[i])
	end
	return { leaves = list, face = seed }
end
-- lean: 0 upright and closed, 1.57 flat on the floor, for each of them. wide, high: of the whole.
local function fold(one: Bud, foot: Vector3, wide: number, high: number, lean: (number) -> number, clear: number)
	for i, leaf in one.leaves do
		local turn = one.face + i * math.pi * 2 / LEAVES
		local size = (if i % 2 == 0 then 0.9 else 1.04) * high
		if size < 0.03 or wide < 0.02 or clear >= 1 then
			Fx.hide(leaf)
		else
			Fx.set(leaf, CF(foot) * A(0, turn, 0) * CF(0, 0.12, -1.35 * wide - (i % 2) * 0.12) * A(-lean(i), 0, 0), V(0.93 * math.min(1.15, 0.25 + 0.75 * wide), size, 1), clear)
		end
	end
end

type Wait = { cast: Fx.Cast }
local waits: { [number]: Wait } = {}
local function release(by: number)
	local one = waits[by]
	if one then
		Fx.stop(one.cast.name)
	end
end

function GearFxNote.Cast(event: any)
	release(event.by)
	local who = Swap.Find(event.by, nil)
	if not who or Fx.far(event.at) then
		return
	end
	local calm, heard = Fx.calm(), GearFxNote.Sound
	local begins = math.min(-0.2, (event.from or event.when - 0.4) - event.when)
	local pace = -begins / 0.4
	local me = Players.LocalPlayer
	local closes: Bud?
	local lamp: PointLight?
	local cast: Fx.Cast
	cast = Fx.start(`Folds {event.by}`, event.when, WAITS, function(t)
		local part = Swap.Root(who)
		if not part then
			return
		end
		local p = t / pace
		local foot = part.Position - UP * who.high * 0.56
		if not calm then
			closes = closes or bud(cast, event.when % 6)
			local glow = lamp or Fx.light(cast, LAMP, 16)
			if not lamp then
				lamp, glow.Parent = glow, Fx.spot(cast, CF(foot))
			end
			(glow.Parent :: Attachment).WorldPosition = foot + UP * 2.4
			glow.Brightness, glow.Enabled = keys(p, { -0.4, 0, -0.12, 1.1, -0.08, 2.2, 0, 1.2, 0.1, 0.8 }) * (if Fx.flashes() then 1 else 0.6), true
			-- They shoot out of the floor lying open, one after the other, and slam shut round whoever stands there
			fold(closes :: Bud, foot, who.wide / 3.9, keys(p, { -0.4, 0.05, -0.27, 1.06, -0.2, 1 }), function(i)
				local late = (i % 3) * 0.03
				return keys(p, { -0.4, 1.24, -0.3 + late, 1.1, -0.12 + late, 0.02, -0.08 + late, 0.16, -0.03, 0.05 })
			end, 0)
		end
		local share = if calm then soft(span(p, -0.3, 0)) * 0.85 else keys(p, { -0.3, 0, -0.1, 0.5, -0.02, 1 })
		Swap.Ink(cast, who, if share > 0 then YELLOW else nil, share, share)
		Fx.beat(cast, t, begins, "fold", function()
			heard("NoFold", event.at, 0.7, 55)
			if not calm then
				scraps(cast, CFrame.lookAlong(foot + UP * 0.4, UP), 4, N(8, 16), 70, 0.5)
			end
		end)
		if me and event.by == me.UserId then
			Fx.push(keys(p, { -0.4, 0, -0.06, -6, 0.3, -6, 0.5, 0 }), 0)
		end
	end)
	local one = { cast = cast }
	waits[event.by] = one
	table.insert(cast.undo, function()
		if waits[event.by] == one then
			waits[event.by] = nil
		end
		Swap.Ink(cast, who, nil, 0, 0)
	end)
end

function GearFxNote.Off(event: any)
	release(event.by)
end

-- It happens -------------------------------------------------------------------------------------------------------------------------------

-- What? Down on one knee, one hand on the floor and the other thrown back.
local LANDS = {
	Root = CF(0, -1.25, 0) * A(-0.42, 0, 0), Waist = A(-0.35, 0.15, 0), Neck = A(0.45, 0, 0), LeftHip = A(1.75, 0, -0.12), RightHip = A(0.35, 0, 0.12), LeftKnee = A(-1.75, 0, 0), RightKnee = A(-1.85, 0, 0),
	LeftShoulder = A(-0.9, 0, -0.75), RightShoulder = A(1.25, 0, 0.12), LeftElbow = A(0.35, 0, 0), RightElbow = A(0.05, 0, 0), LeftAnkle = A(0.35, 0, 0), RightAnkle = A(-0.5, 0, 0),
} :: Poses.Pose

function GearFxNote.Jump(event: any)
	local from, to, note = event.at :: Vector3, event.to :: Vector3, (event.note or event.to) :: Vector3
	release(event.by)
	local when = math.max(event.when, workspace:GetServerTimeNow() - 0.05)
	if event.id then
		bulges[event.id] = when
	end
	local who = Swap.Find(event.by, nil)
	if not who or (Fx.far(from) and Fx.far(to)) then
		return
	end
	local calm, heard = Fx.calm(), GearFxNote.Sound
	local lite = Fx.few(10) < 7
	local player = who.player :: Player
	local me = Players.LocalPlayer
	local mine = me ~= nil and player == me
	local seen = mine and Fx.own(me)
	local chest = from + UP * who.high * 0.55
	local far = (note - chest).Magnitude
	local line = (note - chest) * FLAT
	local way = if line.Magnitude > 0.5 then line.Unit else Vector3.zAxis
	local side = way:Cross(UP)
	local lift = math.clamp(far * 0.12, 1, 7)
	local b = chest:Lerp(note, 0.3) + UP * lift + side * math.clamp(far * 0.1, 0.5, 4)
	local c = chest:Lerp(note, 0.72) + UP * lift * 0.3 - side * math.clamp(far * 0.06, 0.3, 2.5)
	local function along(u: number): Vector3
		local q = 1 - u
		return chest * q ^ 3 + b * 3 * q * q * u + c * 3 * q * u * u + note * u ^ 3
	end
	local pieces: { Fx.Model } = {}
	local beams: { { beam: Beam, a: Attachment, b: Attachment } } = {}
	local opens: Bud?, closes: Bud?
	local top: Fx.Model?, legs: Fx.Model?
	local ring: BasePart?, print_: Decal?
	local lamps: { PointLight } = {}
	local pulls: ((number) -> ())? = nil
	local there = false
	local built = false
	local cast: Fx.Cast

	local function build()
		built = true
		if mine and seen then
			pulls = Swap.Wipe(cast, "FxNoteWipe.png", YELLOW)
		end
		top = Fx.model(cast, "GearNoteTop") or Fx.plain(cast, { { "Top", V(4, 3.2, 0.08), V(0, 1.6, 0), PALE } }, V(4, 3.2, 0.08))
		legs = Fx.model(cast, "GearNoteLegs") or Fx.plain(cast, { { "Legs", V(2, 2, 0.08), V(0, -1, 0), PALE } }, V(2, 2, 0.08))
		local pale = Swap.Lit(cast, PALE, 0.26)
		pale(top :: Fx.Model)
		pale(legs :: Fx.Model)
		if calm then
			return
		end
		closes, opens = bud(cast, when % 6), bud(cast, when % 5)
		local bright = Swap.Lit(cast, YELLOW, 0.3)
		for i = 1, math.clamp(math.ceil(far / 16), 1, if lite then 3 else 6) do
			pieces[i] = Fx.model(cast, "GearNoteStreak") or Fx.plain(cast, { { "Strip", V(0.3, 2, LONG), V(0, -1, -LONG / 2), YELLOW } }, V(0.3, 2, LONG))
			Fx.hide(pieces[i])
			bright(pieces[i])
		end
		for i = 1, if lite then 1 else 2 do
			local a_, b_ = Fx.spot(cast, CF(chest)), Fx.spot(cast, CF(chest))
			local beam = Fx.beam(cast, "NoteStrip", a_, b_, { LightInfluence = 0.15, Segments = 16, Width0 = 2.6, Width1 = 3.4 })
			beam.Enabled = false
			beams[i] = { beam = beam, a = a_, b = b_ }
		end
		local art: Decal
		local plate = Fx.part(cast, "Ring", V(who.wide + 5, 0.05, who.wide + 5), Color3.new(1, 1, 1), Enum.Material.Fabric)
		plate.Transparency = 1
		art = Fx.picture(plate, "SwapDent", Enum.NormalId.Top)
		local hit = Fx.ray(to + UP * 2, UP * -5)
		plate.CFrame = CFrame.lookAlong((if hit then hit.Position else to) + UP * 0.05, way)
		ring, print_ = plate, art
		for i, at in { chest, to + UP * 3 } do
			lamps[i] = Fx.light(cast, LAMP, math.clamp(far * 0.6, 16, 30))
			lamps[i].Parent = Fx.spot(cast, CF(at))
		end
	end

	cast = Fx.start(`Jumped {event.by}`, when, 2, function(t)
		if not built then
			build()
		end
		if pulls then
			pulls(t)
		end
		-- The body: gone, there again in one colour, and then itself
		local part = Swap.Root(who)
		if not there and part and t >= (if calm then 0.05 else ARRIVES + 0.05) and ((part.Position - to) * FLAT).Magnitude < math.max(6, far * 0.3) or (not there and t > 0.6) then
			there = true
		end
		Swap.Veil(who, not there and not Fx.own(player))
		if there then
			local share = if calm then 0 else 1 - soft(span(t, 0.26, 0.6))
			Swap.Ink(cast, who, if share > 0.01 then YELLOW else nil, share, math.min(1, share * 1.5))
		end

		-- What stays behind: a figure of paper. It stands for a moment as if nothing had happened, and then its knees give way
		local figure, feet = top :: Fx.Model, legs :: Fx.Model
		local eye = workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position or from + way * -10
		local look = (eye - from) * FLAT
		look = if look.Magnitude > 0.5 then look.Unit else -way
		local goes = if calm then 1 else 1 - soft(span(t, 1.7, 1.92))
		local clear = if calm then keys(t, { 0, 0.3, 0.7, 1 }) elseif goes < 0.03 or t < 0.02 then 1 else 0
		if clear >= 1 or (seen and (eye - from).Magnitude < 4) then
			Fx.hide(figure)
			Fx.hide(feet)
		else
			local size = who.high / 5.5 * (if calm then 1 else keys(t, { 0, 1.15, 0.06, 0.95, 0.12, 1 }))
			local flutter = if calm or t > 0.55 then 0 else 0.07 * math.sin(t * 34) * math.exp(-t * 3)
			local knees = if calm then 0 else keys(t, { 0.42, 0, 0.5, -0.12, 0.7, 1.36, 0.76, 1.2, 0.84, 1.3, 1.02, 0.5, 1.12, 0.04 }) -- how far the legs lie
			local bow = if calm then 0 else keys(t, { 0.44, 0, 0.6, 0.34, 0.74, 0.5, 0.84, 0.16, 1, 0 }) -- the upper half nods
			-- It sits there for a blink, tips over to the side like cardboard and slaps down flat
			local roll_ = if calm then 0 else keys(t, { 0.84, 0, 1.04, 1.5, 1.1, 1.36, 1.16, 1.5 })
			local flat = if calm then 0 else keys(t, { 1.02, 0, 1.18, 1.5, 1.23, 1.38, 1.28, 1.5 })
			local up = 2 * size * math.cos(knees) * math.cos(roll_) + 1.1 * size * math.sin(roll_) * math.cos(flat) + 0.06
			local stands = CFrame.lookAlong(from + UP * 0.08, look)
			local waist = stands * CF(0, up, 0.9 * size * math.sin(math.max(0, knees)) * math.cos(roll_)) * A(flat, 0, 0) * A(0, 0, roll_)
			Fx.set(feet, waist * A(knees, 0, flutter), V(size, size, 1) * goes, clear)
			Fx.set(figure, waist * A(-bow, 0, flutter * 1.5), V(size, size, 1) * goes, clear)
		end
		Fx.beat(cast, t, 1.02, "falls", function()
			heard("NoFall", from, 0.5, 45)
			if not calm then
				Fx.throw(Fx.spot(cast, CF(from + UP * 0.3)), "PaperPuff", 4, { Color = Color3.fromHex("E8DCC0"), EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(180, 8), Speed = N(4, 8), Lifetime = N(0.3, 0.45), Size = Fx.swell(0.3, 0.9, 1.2, 0.2), Transparency = Fx.fade(0.25, 0.4) })
			end
		end)
		Fx.beat(cast, t, 0, "rip", function()
			heard("NoRip", from, 0.9, 80)
			if not calm then
				for k = 0, 4 do
					scraps(cast, CFrame.lookAlong(along(0.06 + 0.2 * k), (along(0.1 + 0.2 * k) - along(0.06 + 0.2 * k)).Unit), 4, N(8, 30), 60, 0.75)
				end
			end
		end)
		if calm then
			return
		end
		-- The leaves are squeezed flat round nothing
		fold(closes :: Bud, from, who.wide / 3.9 * keys(t, { 0, 1, 0.09, 0.03 }), keys(t, { 0, 1, 0.05, 1.12, 0.1, 0.4 }), function()
			return 0.04
		end, if t > 0.1 then 1 else 0)
		-- The torn streak: it goes to and fro, its end lets go late
		local head, tail = out(t / ARRIVES, 1.5), soft(span(t, 0.12, 0.36))
		local shown = t < 0.36 and head - tail > 0.02
		for k, piece in pieces do
			local n = #pieces
			local a_, b_ = along(tail + (head - tail) * (k - 1) / n), along(tail + (head - tail) * k / n)
			local long = (b_ - a_).Magnitude
			if not shown or long < 0.1 then
				Fx.hide(piece)
			else
				local fat = (if k % 2 == 0 then 1.15 else 0.95) * (1 - 0.3 * tail)
				Fx.set(piece, CFrame.lookAt(a_, b_) * A(0, 0, (k % 2) * math.pi + 0.5 * math.sin(t * 21 + k * 2)), V(fat, fat, long * 1.1 / LONG), 0)
			end
		end
		for k, strip in beams do
			strip.beam.Enabled = shown
			if shown then
				local u0, u1 = math.max(0, tail - 0.07 * k), math.min(1, head + 0.02)
				local off = UP * (if k == 1 then 0.5 else -0.6)
				local a_, b_ = along(u0), along(u1)
				local goA, goB = along(math.min(1, u0 + 0.02)) - along(math.max(0, u0 - 0.02)), along(math.min(1, u1 + 0.02)) - along(math.max(0, u1 - 0.02))
				strip.a.WorldCFrame, strip.b.WorldCFrame = CFrame.lookAlong(a_ + off, goA.Unit) * A(0, math.pi / 2, 0), CFrame.lookAlong(b_ - off * 0.5, goB.Unit) * A(0, math.pi / 2, 0)
				strip.beam.CurveSize0, strip.beam.CurveSize1 = (b_ - a_).Magnitude / 3, (b_ - a_).Magnitude / 3
			end
		end
		-- And out of the note: shut, and open with a bang like a flower that lies down on the floor
		fold(opens :: Bud, to, who.wide / 3.9 * keys(t, { ARRIVES - 0.06, 0.3, 0.17, 1.1, 0.3, 1 }), keys(t, { ARRIVES - 0.06, 0.2, 0.17, 1.12, 0.27, 1, 0.9, 1, 1.12, 0 }), function(i)
			local late = ((i * 2) % 5) * 0.022
			return keys(t, { 0.19 + late, 0, 0.23 + late, -0.06, 0.37 + late, 1.3, 0.45 + late, 1.02, 0.53 + late, 1.24, 0.6 + late, 1.18 })
		end, if t < ARRIVES - 0.07 or t > 1.12 then 1 else 0)
		local plate, art = ring :: BasePart, print_ :: Decal
		art.Transparency = if t < ARRIVES + 0.04 then 1 else 1 - span(t, ARRIVES + 0.04, 0.26) * (1 - soft(span(t, 0.55, 1)))
		plate.Size = V(1, 0, 1) * (who.wide + 5) * (0.5 + 0.5 * out(span(t, ARRIVES + 0.04, 0.4))) + UP * 0.05
		Fx.beat(cast, t, ARRIVES + 0.03, "lands", function()
			heard("NoLand", to, 0.8, 60)
			scraps(cast, CFrame.lookAlong(to + UP * 2.4, UP), 8, N(10, 24), 75, 0.85)
			for k = 0, 3 do
				Fx.throw(Fx.spot(cast, CF(to + UP * 0.35) * A(0, k * math.pi / 2, 0)), "PaperPuff", 2, { Color = Color3.fromHex("EBD9AE"), EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(44, 8), Speed = N(9, 15), Lifetime = N(0.35, 0.55), Size = Fx.swell(0.6, 1.7, 2.1, 0.3), Transparency = Fx.fade(0.1, 0.4) })
			end
		end)
		Fx.knock(lamps[1], t, { 0, 3, 0.06, 1.6, 0.14, 0.5, 0.24, 0 })
		if seen then -- the leaves are right before the eyes, and a strong lamp would bleach them
			Fx.knock(lamps[2], t, { 0.1, 0.2, 0.24, 0.35, 0.36, 0.8, 0.5, 0.4, 0.62, 0 })
		else
			Fx.knock(lamps[2], t, { 0.1, 1.5, ARRIVES + 0.03, 4, 0.24, 2, 0.36, 1, 0.5, 0.4, 0.62, 0 })
		end
		if mine then
			Fx.push(keys(t, { 0, -6, 0.12, 6, 0.24, 2.5, 0.5, 0 }), 0)
		end
	end)
	table.insert(cast.undo, function()
		Swap.Veil(who, false)
		Swap.Ink(cast, who, nil, 0, 0)
	end)
	if not calm then
		local link = RunService.Stepped:Connect(function()
			local character = player.Character
			if character and character.Parent and there and not Fx.own(player) then
				local share = keys(workspace:GetServerTimeNow() - when, { 0, 1, 0.5, 1, 0.78, 0 })
				if share > 0.02 then
					Poses.apply(character, LANDS, share)
				end
			end
		end)
		table.insert(cast.undo, function()
			link:Disconnect()
		end)
	end
end

return GearFxNote
