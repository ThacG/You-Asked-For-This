--!strict
-- The swap shift, see vfx/GearSwap/BRIEF.md. Two parts: everybody sees at once who is about to be moved, and the rest only begins when the
-- server says that it has happened. So nobody is torn to pieces who stays where they are. Moment 0 of the first part is when it should
-- happen, moment 0 of the second when the word arrives.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Client = script.Parent
local Common = game:GetService("ReplicatedStorage"):WaitForChild("Common")
local Art = require(Common:WaitForChild("Art"))
local Fx = require(Client:WaitForChild("GearFx"))
local Poses = require(Client:WaitForChild("Poses"))

local GearFxSwap = {}

local V, CF, A, S, K, N = Vector3.new, CFrame.new, CFrame.Angles, NumberSequence.new, NumberSequenceKeypoint.new, NumberRange.new
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local INK, CREAM, VIOLET, BLACK = Color3.fromHex("1E1A26"), Color3.fromHex("FFF1D4"), Color3.fromHex("9048EC"), Color3.fromHex("2E2938")
local WAITS = 0.7 -- seconds after the moment in which the word of the server may still come
local LEAVES, ARRIVES = 0.1, 0.3 -- the rope of paper: when its end lets go of the old place, and when that end has arrived
local HEAD = 0.13 -- and its tip
local POPS = 0.13 -- seconds after the swap in which both stand there again
local LONG = 6 -- of one piece of rope as it was modelled
local PIECES = 3
local span, soft, out, over, keys, roll = Fx.span, Fx.soft, Fx.out, Fx.over, Fx.keys, Fx.roll

GearFxSwap.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow

-- One of the two: a player or a monster
type One = { player: Player?, body: Model?, wide: number, high: number, mark: Highlight?, hidden: { Instance } }

local function root(one: One): BasePart?
	if one.player then
		return one.player.Character and one.player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	end
	local body = one.body
	return if body and body.Parent then (body.PrimaryPart or body:FindFirstChildWhichIsA("BasePart")) :: BasePart? else nil
end

local function find(id: number?, body: Model?): One?
	local player = if id then Players:GetPlayerByUserId(id) else nil
	if not player and not body then
		return nil
	end
	local one: One = { player = player, body = if player then nil else body, wide = 3.6, high = 5.3, mark = nil, hidden = {} }
	local part = root(one)
	if not part then
		return nil
	end
	if player then
		local human = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		local hip = human and human.HipHeight or 0
		local large = if hip > 0.5 then math.clamp((hip + part.Size.Y / 2) / 3, 0.7, 2) else 1
		one.wide, one.high = 3.9 * large, 5.3 * large
	else
		local scale = (one.body :: Model):GetAttribute("Scale") :: number? or 1
		one.wide, one.high = math.clamp(math.max(part.Size.X, part.Size.Z) * 1.1, 2.4, 14) * math.max(1, scale * 0.8), math.clamp(part.Size.Y, 2, 20) * math.max(1, scale * 0.6)
	end
	return one
end

-- As a cut-out of one colour with a torn pale edge. share: how much of the colour. nil takes it away again.
local function ink(cast: Fx.Cast, one: One, color: Color3?, share: number, line: number)
	if one.body then -- CreatureController draws it, and knows its pieces
		Fx.Shown[one.body] = if color then { fill = color, share = share, line = line, hide = false } else nil
		return
	end
	local player = one.player :: Player
	if not color or Fx.own(player) or not player.Character then
		if one.mark then
			one.mark.Enabled = false
		end
		return
	end
	local mark = one.mark
	if not mark then
		local new = Instance.new("Highlight")
		new.DepthMode, new.OutlineColor, new.Parent = Enum.HighlightDepthMode.Occluded, CREAM, cast.folder
		mark, one.mark = new, new
	end
	local glow = mark :: Highlight
	glow.Adornee, glow.Enabled, glow.FillColor, glow.FillTransparency, glow.OutlineTransparency = player.Character, true, color, 1 - share, 1 - line
end

-- Neither here nor there
local function veil(one: One, on: boolean)
	if one.body then
		if on then
			Fx.Shown[one.body] = { fill = INK, share = 0, line = 0, hide = true }
		elseif Fx.Shown[one.body] and (Fx.Shown[one.body] :: any).hide then
			Fx.Shown[one.body] = nil
		end
		return
	end
	local character = (one.player :: Player).Character
	if on and character then
		if #one.hidden == 0 then
			for _, item in character:GetDescendants() do
				if item:IsA("BasePart") or item:IsA("Decal") then
					table.insert(one.hidden, item)
				end
			end
		end
		for _, item in one.hidden do
			(item :: any).LocalTransparencyModifier = 1
		end
	elseif not on and #one.hidden > 0 then
		for _, item in one.hidden do
			(item :: any).LocalTransparencyModifier = 0
		end
		table.clear(one.hidden)
	end
end

local function plate(cast: Fx.Cast, art: string, face: Enum.NormalId): (BasePart, Decal)
	local part = Fx.part(cast, art, V(1, 1, 1) * 0.05, Color3.new(1, 1, 1), Enum.Material.Fabric)
	part.Transparency = 1
	return part, Fx.picture(part, art, face)
end

-- Paper that keeps its colour where no lamp reaches
local function lit(cast: Fx.Cast, color: Color3, share: number): (Fx.Model) -> ()
	local home, glow = Instance.new("Model"), Instance.new("Highlight")
	home.Name, home.Parent = "Lit", cast.folder
	glow.FillColor, glow.FillTransparency, glow.OutlineTransparency, glow.DepthMode, glow.Adornee, glow.Parent = color, 1 - share, 1, Enum.HighlightDepthMode.Occluded, home, home
	return function(model)
		for _, piece in model.pieces do
			piece.part.Parent = home
		end
	end
end

local function toward(at: Vector3): CFrame -- upright, its front to the camera
	local eye = workspace.CurrentCamera.CFrame.Position
	local way = (eye - at) * FLAT
	return CFrame.lookAlong(at, if way.Magnitude > 0.1 then way.Unit else Vector3.zAxis)
end

local function punched(cast: Fx.Cast, at: CFrame, count: number, speed: NumberRange, wide: number, size: number)
	Fx.throw(Fx.spot(cast, at), "SwapPunch", count, { LightInfluence = 0.35, EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(wide, wide), Speed = speed, Lifetime = N(0.55, 1.15), Acceleration = UP * -26, Drag = 2.2,
		Size = S({ K(0, size, size * 0.4), K(0.75, size * 0.9, size * 0.35), K(1, 0) }), Rotation = N(0, 360), RotSpeed = N(-420, 420) })
end

-- Before it happens ------------------------------------------------------------------------------------------------------------------------

type Wait = { cast: Fx.Cast, ones: { One } }
local waits: { [number]: Wait } = {}

local function release(by: number)
	local wait_ = waits[by]
	if wait_ then
		Fx.stop(wait_.cast.name)
	end
end

function GearFxSwap.Cast(event: any)
	local from, to = event.at :: Vector3, (event.to or event.at) :: Vector3
	release(event.by)
	if Fx.far(from) and Fx.far(to) then
		return
	end
	local ones = {} :: { One }
	local first, second = find(event.by, nil), find(event.who, event.body)
	if not first or not second then
		return
	end
	ones = { first, second }
	local calm, heard = Fx.calm(), GearFxSwap.Sound
	local begins = math.min(-0.2, (event.from or event.when - 0.45) - event.when)
	local pace = -begins / 0.45
	local corners: { { beam: Beam, low: Attachment, high: Attachment } } = {}
	local cast: Fx.Cast
	cast = Fx.start(`Swap {event.by}`, event.when, WAITS, function(t)
		local p = t / pace
		if #corners == 0 then
			for i = 1, 2 do
				-- A beam from below to above turns to everybody by itself and can be read in a dark hall
				local low, high = Fx.spot(cast, CF(from)), Fx.spot(cast, CF(from))
				local beam = Fx.beam(cast, "SwapMarks", low, high, { LightInfluence = 0.15, Segments = 1 })
				beam.Enabled, beam.CurveSize0, beam.CurveSize1 = false, 0, 0
				corners[i] = { beam = beam, low = low, high = high }
			end
		end
		for i, one in ones do
			local part = root(one)
			local mark = corners[i]
			if not part then
				mark.beam.Enabled = false
				continue
			end
			local foot = part.Position - UP * (if one.player then one.high * 0.56 else part.Size.Y / 2)
			-- Four corners snap round it, one after the other, and close in
			local late = 0.05 * (i - 1)
			local comes = span(p, -0.45 + late, -0.33 + late)
			local size = if calm then 1 else keys(p, { -0.45 + late, 2.1, -0.36 + late, 0.94, -0.31 + late, 1.04, -0.27, 1, -0.1, 1, -0.03, 0.9 })
			local middle = foot + UP * one.high * 0.52
			local high, wide = (one.high + 1.5) * size, (one.wide + 1.9) * size
			mark.beam.Enabled = comes > 0 and not Fx.own(one.player)
			mark.beam.Transparency, mark.beam.Width0, mark.beam.Width1, mark.beam.ZOffset = S(1 - comes), wide, wide, one.wide * 0.5
			mark.low.WorldCFrame, mark.high.WorldCFrame = CF(middle - UP * high / 2) * A(0, 0, math.pi / 2), CF(middle + UP * high / 2) * A(0, 0, math.pi / 2)
			-- Ink rises in it in three steps, as if it was printed, and then it is a cut-out that does not move
			local dark = if calm then soft(span(p, -0.3, -0.05)) * 0.8 else (if p < -0.30 then 0 elseif p < -0.24 then 0.35 elseif p < -0.18 then 0.7 else 1)
			ink(cast, one, if dark > 0 then INK else nil, dark, if dark > 0 then 1 else 0)
		end
		Fx.beat(cast, t, begins, "flick", function()
			heard("SwFlick", from, 0.6, 45)
		end)
		Fx.beat(cast, t, -0.3 * pace, "ink", function()
			heard("SwInk", from, 0.5, 45)
			heard("SwInk", to, 0.5, 45)
		end)
		local me = Players.LocalPlayer
		if me and (event.by == me.UserId or event.who == me.UserId) then
			Fx.push(keys(p, { -0.3, 0, -0.06, -5, 0.2, -5, 0.5, 0 }), 0) -- the view holds its breath, too
		end
	end)
	local wait_ = { cast = cast, ones = ones }
	waits[event.by] = wait_
	table.insert(cast.undo, function()
		if waits[event.by] == wait_ then
			waits[event.by] = nil
		end
		for _, one in ones do
			ink(cast, one, nil, 0, 0)
		end
	end)
end

function GearFxSwap.Off(event: any)
	release(event.by)
end

-- It happens --------------------------------------------------------------------------------------------------------------------------------

-- What? Where? Arms up, one foot off the floor.
local STARTLED = {
	Root = CF(0, 0.15, 0) * A(0.12, 0, 0), Waist = A(0.18, 0, 0), Neck = A(0.15, 0, 0), LeftHip = A(0.25, 0, -0.25), RightHip = A(0.7, 0, 0.2), LeftKnee = A(-0.3, 0, 0), RightKnee = A(-1, 0, 0),
	LeftShoulder = A(2.5, 0, -0.7), RightShoulder = A(2.3, 0, 0.8), LeftElbow = A(0.5, 0, 0), RightElbow = A(0.7, 0, 0), LeftAnkle = A(-0.2, 0, 0), RightAnkle = A(-0.3, 0, 0),
} :: Poses.Pose

-- The sheet that is pulled through the own view while it jumps
local function wipe(cast: Fx.Cast, art: string?, color: Color3?): ((number) -> ())?
	local me = Players.LocalPlayer
	local home = me and me:FindFirstChild("PlayerGui")
	if not home then
		return nil
	end
	local calm = Fx.calm()
	local gui, image = Instance.new("ScreenGui"), Instance.new("ImageLabel")
	gui.Name, gui.IgnoreGuiInset, gui.DisplayOrder, gui.ResetOnSpawn = "GearSwap", true, 2, false
	image.AnchorPoint, image.BackgroundTransparency, image.BackgroundColor3, image.ImageTransparency = Vector2.new(0.5, 0.5), 1, color or INK, 1
	if calm then
		image.Position, image.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1.1, 1.1)
	else
		image.Image, image.Size, image.Rotation = Art.of(art or "FxSwapWipe.png"), UDim2.fromScale(2.1, 1.5), -7
		image.Position = UDim2.fromScale(-1, 0.5)
	end
	image.Parent, gui.Parent = gui, home
	table.insert(cast.undo, function()
		gui:Destroy()
	end)
	return function(u: number)
		if calm then
			image.BackgroundTransparency = keys(u, { 0, 0.25, 0.1, 0.25, 0.32, 1 })
		else -- already across the whole view in the first frame, or it would see the jump
			image.ImageTransparency = if u < 0.26 then 0 else 1
			image.Position = UDim2.fromScale(0.5 + keys(u, { 0, -0.12, 0.07, 0.1, 0.24, 1.75 }), 0.5)
		end
	end
end

GearFxSwap.Wipe = wipe -- the revolving doors take it too, and the sticky note all of these
GearFxSwap.Find, GearFxSwap.Root, GearFxSwap.Ink, GearFxSwap.Veil, GearFxSwap.Lit = find, root, ink, veil, lit

type Rope = { from: Vector3, to: Vector3, over: Vector3, back: Vector3, pieces: { Fx.Model }, strips: { { beam: Beam, a: Attachment, b: Attachment, turn: number } }, fat: number, spins: number }

-- The way of a rope: a curve through four points, and how it runs there.
local function along(rope: Rope, t: number): (Vector3, Vector3)
	local a, b, c, d = rope.from, rope.over, rope.back, rope.to
	local q = 1 - t
	return a * q ^ 3 + b * 3 * q * q * t + c * 3 * q * t * t + d * t ^ 3, (b - a) * 3 * q * q + (c - b) * 6 * q * t + (d - c) * 3 * t * t
end

function GearFxSwap.Swap(event: any)
	local from, to = event.at :: Vector3, (event.to or event.at) :: Vector3
	release(event.by)
	if Fx.far(from) and Fx.far(to) then
		return
	end
	local first, second = find(event.by, nil), find(event.who, event.body)
	if not first or not second then
		return
	end
	local calm, heard = Fx.calm(), GearFxSwap.Sound
	local lite = Fx.few(10) < (if calm then 4 else 7)
	local me = Players.LocalPlayer
	local mine = me ~= nil and (event.by == me.UserId or event.who == me.UserId)
	local seen = mine and Fx.own(me)
	local line = (to - from) * FLAT
	local way = if line.Magnitude > 0.5 then line.Unit else Vector3.zAxis
	local side = way:Cross(UP)
	local far = (to - from).Magnitude
	-- Who goes where, and what they leave behind: { who, from, to }
	local ends = { { one = first, old = from, new = to, out = -way }, { one = second, old = to, new = from, out = way } }
	local ropes: { Rope } = {}
	local cuts: { { model: Fx.Model, scale: Vector3 } } = {}
	local dents: { { part: BasePart, art: Decal } } = {}
	local lamps: { PointLight } = {}
	local pulls: ((number) -> ())? = nil
	local arrived: { number? } = {}
	local cast: Fx.Cast
	local when = math.max(event.when, workspace:GetServerTimeNow() - 0.05) -- the word may have been on its way for a while

	local function build()
		local pale = lit(cast, CREAM, 0.18)
		for i, one in ends do
			local who = one.one
			local cut = Fx.model(cast, if who.player then "GearSwapFigure" else "GearSwapRag") or Fx.plain(cast, { { "Cut", V(4, 5, 0.1), V(0, 2.5, 0), CREAM } }, V(4, 5, 0.1))
			local own = if who.player then V(4.1, 5.35, 0.12) else V(4.1, 4.1, 0.12)
			cuts[i] = { model = cut, scale = V(who.wide / own.X * 1.1, who.high / own.Y * 1.06, 1) }
			Fx.hide(cut)
			pale(cut)
			local there = if i == 1 then ends[2].one else ends[1].one -- who lands at the place that this one has left
			local part, art = plate(cast, if there.player then "SwapDent" else "SwapPaws", Enum.NormalId.Top)
			local hit = Fx.ray(one.old + UP * 2, UP * -5)
			local normal = if hit then hit.Normal else UP
			local right = normal:Cross(-one.out) -- the toes, at +Z on a top side, point to the other place
			part.Size = V(1, 0, 1) * (there.wide + 4.5) + UP * 0.05
			part.CFrame = CFrame.fromMatrix((if hit then hit.Position else one.old) + normal * 0.05, if right.Magnitude > 0.1 then right.Unit else Vector3.xAxis, normal)
			dents[i] = { part = part, art = art }
			if not calm then
				lamps[i] = Fx.light(cast, Color3.fromHex("B98CFF"), math.clamp(far * 0.9, 16, 32))
				lamps[i].Parent = Fx.spot(cast, CF(one.old + UP * 3))
				-- Each rises first and comes in low, so the two cross in the middle, one in front of the other
				local lift = math.clamp(far * 0.24, 2, 9)
				local bow = side * (if i == 1 then 1 else -1) * math.clamp(far * 0.12, 0.8, 4)
				local chest, next_ = one.old + UP * (who.high * 0.5 + 1), one.new + UP * math.max(1.3, there.high * 0.5 - 1)
				local rope: Rope = { from = chest, to = next_, over = chest:Lerp(next_, 0.3) + UP * lift * 2 + bow, back = chest:Lerp(next_, 0.72) - UP * math.min(lift * 0.35, 1.5) + bow, pieces = {}, strips = {}, fat = math.clamp(who.wide / 4.6, 0.66, 1.8), spins = if i == 1 then 1 else -1 }
				for k = 1, if lite then 2 else PIECES do
					local twist = Fx.model(cast, "GearSwapTwist") or Fx.plain(cast, { { "Rope", V(1.5, 1.5, LONG), V(0, -0.75, -LONG / 2), if i == 1 then VIOLET else BLACK } }, V(1.5, 1.5, LONG))
					rope.pieces[k] = twist
					Fx.hide(twist)
				end
				for k = 1, if lite then 1 else 3 do
					local a, b = Fx.spot(cast, CF(chest)), Fx.spot(cast, CF(chest))
					local beam = Fx.beam(cast, if i == 1 then "SwapStrip" else "SwapStripDark", a, b, { LightInfluence = 0.25, Segments = 12 })
					beam.Enabled = false
					rope.strips[k] = { beam = beam, a = a, b = b, turn = k * 2.1 + i }
				end
				local glows = lit(cast, if i == 1 then Color3.fromHex("A04CFF") else Color3.fromHex("3A3148"), if i == 1 then 0.42 else 0.25)
				for _, piece in rope.pieces do
					glows(piece)
				end
				ropes[i] = rope
			end
		end
		if mine and seen then
			pulls = wipe(cast)
		end
	end

	cast = Fx.start(`Swapped {event.by}`, when, 2, function(t)
		if #cuts == 0 then
			build()
		end
		if pulls then
			pulls(t)
		end
		for i, one in ends do
			local who, part = one.one, root(one.one)
			-- Gone, until it stands at the other place
			if not arrived[i] and part and t >= (if calm then 0.05 else POPS) and ((part.Position - one.new) * FLAT).Magnitude < math.max(7, far * 0.3) or (not arrived[i] and t > 0.6) then
				arrived[i] = t
			end
			local there = arrived[i]
			local hides = not there and not (who.player and Fx.own(who.player))
			veil(who, hides)
			if there then
				local s = t - there
				-- In one colour first, with a pale edge, and then itself again
				local share = if calm then 0 else (if s < 0.07 then 1 else 1 - soft(span(s, 0.07, 0.38)))
				ink(cast, who, if share > 0.01 then VIOLET else nil, share, math.min(1, share * 1.6))
				if who.body then
					local hop = if calm then 0 else keys(s, { 0, 2.4, 0.07, 2.9, 0.2, 0, 0.27, 0.5, 0.34, 0 })
					local shakes = if calm then 0 else 0.22 * math.sin(s * 24) * math.exp(-s * 4)
					Fx.Tugs[who.body] = if s > 1 then nil else CF(UP * hop) * CFrame.fromAxisAngle(way, shakes)
				end
			end

			-- What is left of it: the edge it was torn out of, a step behind whoever stands there now. It trembles, folds over and is gone
			local cut = cuts[i]
			local size = if calm then 1 else keys(t, { 0, 1.3, 0.05, 0.94, 0.1, 1.03, 0.15, 1 })
			-- Nobody has one standing in front of their face for long
			local s = if seen and ((i == 1) == (event.by ~= (me :: Player).UserId)) then t * 1.8 else t
			local falls = if calm then 0 else keys(s, { 0.42, 0, 0.52, -0.1, 0.8, 1.35, 0.86, 1.57, 0.92, 1.44, 0.98, 1.54 })
			local goes = if calm then 1 else 1 - soft(span(s, 1.2, 1.36))
			local flutter = if calm or s > 0.8 then 0 else 0.09 * math.sin(t * 38) * math.exp(-t * 4)
			local stands = one.old + one.out * (0.9 + 0.45 * who.wide) + UP * 0.06
			local turned = toward(stands)
			local clear = if calm then keys(t, { 0, 0.3, 0.6, 1 }) elseif goes < 0.03 then 1 else 0
			if clear >= 1 then
				Fx.hide(cut.model)
			else
				Fx.set(cut.model, CFrame.lookAlong(stands, turned.LookVector) * A(falls, 0, flutter), V(cut.scale.X * size * goes, cut.scale.Y * size * (if goes < 1 then goes else 1), 1), clear)
			end

			-- Dust that is pushed away under whoever lands here
			local dent = dents[i]
			local wide = (dent.part.Size.X + 0) -- it stays as wide as it was made, and only its picture comes and goes
			local lands = span(t, POPS, POPS + 0.1)
			dent.art.Transparency = if lands <= 0 then 1 else 1 - lands * (1 - soft(span(t, 1.1, 1.9)))
			Fx.beat(cast, t, POPS, `pop{i}`, function()
				heard("SwPop", one.old, 0.7, 60)
				if not calm then
					punched(cast, CFrame.lookAlong(one.old + UP * 2.6, UP), 6, N(9, 22), 75, 0.85)
					for k = 0, 3 do
						Fx.throw(Fx.spot(cast, CF(one.old + UP * 0.35) * A(0, k * math.pi / 2, 0)), "PaperPuff", 2, { Color = Color3.fromHex("DCC49A"), EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(44, 8), Speed = N(wide * 1.2, wide * 1.9), Lifetime = N(0.3, 0.5), Size = Fx.swell(0.5, 1.5, 1.9, 0.3), Transparency = Fx.fade(0.1, 0.4) })
					end
				end
			end)
			Fx.beat(cast, t, 0.84 + 0.05 * i, `folds{i}`, function()
				heard("SwClick", one.old, 0.4, 35)
				if not calm then
					Fx.throw(Fx.spot(cast, CFrame.lookAlong(stands + UP * 0.3, one.out)), "PaperPuff", 3, { Color = Color3.fromHex("DCC49A"), EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(85, 8), Speed = N(4, 8), Lifetime = N(0.3, 0.45), Size = Fx.swell(0.3, 0.9, 1.2, 0.2), Transparency = Fx.fade(0.25, 0.4) })
				end
			end)
			if lamps[i] then
				Fx.knock(lamps[i], t, { 0, 2.6, 0.05, 1.9, POPS, 3.4, POPS + 0.05, 1.5, POPS + 0.14, 0.6, POPS + 0.25, 0 })
			end
		end

		-- The two ropes of torn paper
		local head, tail = out(t / HEAD, 1.6), soft(span(t, LEAVES, ARRIVES))
		for _, rope in ropes do
			local shown = t < ARRIVES and head - tail > 0.02
			for k, piece in rope.pieces do
				if not shown then
					Fx.hide(piece)
					continue
				end
				local n = #rope.pieces
				local a = along(rope, tail + (head - tail) * (k - 1) / n)
				local b = along(rope, tail + (head - tail) * k / n)
				local long = (b - a).Magnitude
				if long < 0.1 then
					Fx.hide(piece)
				else
					local fat = rope.fat * (if n > 2 and k == 2 then 1.12 else 0.92) * (1 - 0.35 * tail)
					local turned = CFrame.lookAt(a, b) * A(0, 0, (t * 17 + k * 1.9) * rope.spins)
					Fx.set(piece, turned * CF(0, 0, long * 0.1), V(fat, fat, long * 1.2 / LONG), 0)
				end
			end
			for k, strip in rope.strips do
				-- Each a little ahead or behind, and round the rope
				local u0, u1 = math.max(0, tail - 0.05 * k), math.min(1, head + 0.03 * k)
				strip.beam.Enabled = shown
				if shown then
					local a, goA = along(rope, u0)
					local b, goB = along(rope, u1)
					local turn = strip.turn + t * 15 * rope.spins
					local function beside(go: Vector3, angle: number): Vector3
						local x = go.Unit:Cross(UP)
						x = if x.Magnitude > 0.05 then x.Unit else side
						return (x * math.cos(angle) + x:Cross(go.Unit) * math.sin(angle)) * 1.15 * rope.fat
					end
					local offA, offB = beside(goA, turn), beside(goB, turn + 2.4)
					strip.a.WorldCFrame = CFrame.fromMatrix(a + offA, goA.Unit, offA.Unit)
					strip.b.WorldCFrame = CFrame.fromMatrix(b + offB, goB.Unit, offB.Unit)
					strip.beam.CurveSize0, strip.beam.CurveSize1 = goA.Magnitude * (u1 - u0) / 3, goB.Magnitude * (u1 - u0) / 3
					strip.beam.Width0, strip.beam.Width1 = 1.1 * rope.fat, 1.5 * rope.fat
				end
			end
		end
		Fx.beat(cast, t, 0, "tears", function()
			heard("SwTear", from, 0.9, 80)
			heard("SwTear", to, 0.7, 80)
			if not calm then
				for _, rope in ropes do
					for k = 0, 3 do
						local at, go = along(rope, 0.1 + 0.25 * k)
						punched(cast, CFrame.lookAlong(at, go.Unit), 4, N(10, 34), 55, 0.8)
					end
				end
			end
		end)
		if mine then
			Fx.push(keys(t, { 0, -5, 0.1, 6, 0.2, 2.5, 0.45, 0 }), 0)
		end
	end)
	table.insert(cast.undo, function()
		for _, one in ends do
			veil(one.one, false)
			ink(cast, one.one, nil, 0, 0)
			if one.one.body then
				Fx.Tugs[one.one.body] = nil
			end
		end
	end)
	if not calm then
		local link = RunService.Stepped:Connect(function()
			for i, one in ends do
				local player, there = one.one.player, arrived[i]
				local character = player and player.Character
				if player and character and character.Parent and there and not Fx.own(player) then
					local share = keys(workspace:GetServerTimeNow() - when - there, { 0, 1, 0.14, 1, 0.42, 0 })
					if share > 0.02 then
						Poses.apply(character, STARTLED, share)
					end
				end
			end
		end)
		table.insert(cast.undo, function()
			link:Disconnect()
		end)
	end
end

return GearFxSwap
