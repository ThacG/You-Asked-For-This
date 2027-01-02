--!strict
-- Ctrl+Z, see vfx/GearUndo/BRIEF.md. As in the swap shift there are two parts: two keys and the way that lights up when somebody presses,
-- and the way back, which only begins when the server says that it has happened. Only looks.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Client = script.Parent
local Fx = require(Client:WaitForChild("GearFx"))
local Poses = require(Client:WaitForChild("Poses"))
local Swap = require(Client:WaitForChild("GearFxSwap"))

local GearFxUndo = {}

local V, CF, A, N = Vector3.new, CFrame.new, CFrame.Angles, NumberRange.new
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local BLUE, MINT, LAMP = Color3.fromHex("5FA9FF"), Color3.fromHex("5FE0BD"), Color3.fromHex("4C9BFF")
local WAITS = 0.7 -- seconds after the moment in which the word of the server may still come
local RACES = 0.4 -- seconds for the whole way back
local LIES = { "GearUndoRunA", "GearUndoRunB", "GearUndoFall" }
local span, soft, out, over, keys, roll = Fx.span, Fx.soft, Fx.out, Fx.over, Fx.keys, Fx.roll

GearFxUndo.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow

-- Turned to whoever looks. way: where the one in the picture runs to, so that it also runs there on the screen.
local function facing(at: Vector3, way: Vector3?): CFrame
	local camera = workspace.CurrentCamera
	local look = if camera then (at - camera.CFrame.Position) * FLAT else Vector3.zAxis
	local stands = CFrame.lookAlong(at, if look.Magnitude > 0.2 then look.Unit else Vector3.zAxis)
	return if way and way:Dot(stands.RightVector) < 0 then stands * A(0, math.pi, 0) else stands
end

-- A bright line round everything that is given to it, also in the dark.
local function shine(cast: Fx.Cast, color: Color3, share: number): (Fx.Model) -> ()
	local home, glow = Instance.new("Model"), Instance.new("Highlight")
	home.Name, home.Parent = "Shine", cast.folder
	glow.FillColor, glow.FillTransparency, glow.OutlineColor, glow.OutlineTransparency, glow.DepthMode, glow.Adornee, glow.Parent = color, 1 - share, Color3.fromHex("A8DCFF"), 0, Enum.HighlightDepthMode.Occluded, home, home
	return function(model)
		for _, one in model.pieces do
			one.part.Parent = home
		end
	end
end

-- The way that is undone ------------------------------------------------------------------------------------------------------------------------

type Trail = { points: { Vector3 }, copies: { { model: Fx.Model, at: Vector3, way: Vector3 } }, lights: { { beam: Beam, a: Attachment, b: Attachment } } }
-- path: the places of whoever ran, the newest first. from, to: the feet before and after.
local function trail(cast: Fx.Cast, path: { CFrame }, from: Vector3, to: Vector3, high: number): Trail
	local calm = Fx.calm()
	local points, copies, lights = { from }, {}, {}
	local bright = shine(cast, BLUE, 0.22)
	for _, at in path do
		table.insert(points, at.Position - UP * high * 0.54)
	end
	table.insert(points, to)
	local most = if calm then 3 elseif Fx.few(10) < 7 then 5 else 8
	local gap = math.max(1, math.ceil(#path / most))
	for i = 1, #path, gap do
		local before = points[i + 2] or to
		local way = (points[i + 1] - before) * FLAT
		local name = if i == #path and i > 1 then "GearUndoStand" elseif #copies == 2 then LIES[3] else LIES[#copies % 2 + 1]
		local model = Fx.model(cast, name) or Fx.plain(cast, { { "Copy", V(2.4, 5, 0.15), V(0, 2.5, 0), BLUE } }, V(2.4, 5, 0.15))
		Fx.hide(model)
		bright(model)
		table.insert(copies, { model = model, at = points[i + 1], way = if way.Magnitude > 0.1 then way.Unit else path[i].LookVector })
	end
	if not calm then
		for i = 1, math.min(#points - 1, 9) do
			local a, b = points[i], points[i + 1]
			local go = (b - a)
			if go.Magnitude > 0.5 then
				local flat = CFrame.lookAlong(Vector3.zero, go.Unit) * A(0, math.pi / 2, 0) * A(-math.pi / 2, 0, 0)
				local a_, b_ = Fx.spot(cast, CF(a + UP * 0.12) * flat), Fx.spot(cast, CF(b + UP * 0.12) * flat)
				local beam = Fx.beam(cast, "UndoPath", a_, b_, { LightInfluence = 0, LightEmission = 0.85, Brightness = 2.6, Segments = 1, Width0 = 3, Width1 = 3, FaceCamera = false, TextureMode = Enum.TextureMode.Static, TextureLength = 5, TextureSpeed = -2.6, CurveSize0 = 0, CurveSize1 = 0 })
				beam.Enabled = false
				table.insert(lights, { beam = beam, a = a_, b = b_ })
			end
		end
	end
	return { points = points, copies = copies, lights = lights }
end

-- Where it is after a share of the way. 0: the undone place, 1: back.
local function along(points: { Vector3 }, u: number): Vector3
	local at = math.clamp(u, 0, 1) * (#points - 1) + 1
	local i = math.min(math.floor(at), #points - 1)
	return points[i]:Lerp(points[i + 1], at - i)
end

-- What lies about beside the way: it rises, hangs still, and afterwards flies back to where it was.
type Bit = { model: Fx.Model, home: Vector3, lifts: Vector3, turn: number }
local function litter(cast: Fx.Cast, points: { Vector3 }, seed: number): { Bit }
	local list = {}
	for i = 1, Fx.few(6) do
		local model = Fx.model(cast, if i % 2 == 0 then "GearPaperSheet" else "GearUndoBoard") or Fx.plain(cast, { { "Bit", V(1.6, 0.1, 0.8), V(0, 0, 0), Color3.fromHex("DCEBFD") } }, V(1.6, 0.1, 0.8))
		Fx.hide(model)
		local a = roll(seed, i) * 6.28
		local home = along(points, 0.1 + 0.8 * i / 7) + V(math.cos(a), 0, math.sin(a)) * (2.4 + 1.6 * roll(seed, i + 9))
		table.insert(list, { model = model, home = home, lifts = V(math.sin(a) * 1.2, 2 + 3.4 * roll(seed, i + 20), math.cos(a) * 1.2), turn = roll(seed, i + 30) * 6 })
	end
	return list
end

-- Two keys under the fingers ---------------------------------------------------------------------------------------------------------------------

local PRESSES = {
	Waist = A(-0.12, 0, 0), Neck = A(-0.3, 0, 0), LeftShoulder = A(1.15, 0, 0.12), RightShoulder = A(1.15, 0, -0.12), LeftElbow = A(0.25, 0, 0), RightElbow = A(0.25, 0, 0), LeftWrist = A(-0.3, 0, 0), RightWrist = A(-0.3, 0, 0),
} :: Poses.Pose
-- Blown back into place, arms and one leg still in the air
local LANDS = {
	Root = CF(0, -0.35, 0) * A(0.12, 0, 0), Waist = A(-0.3, 0, 0), Neck = A(0.25, 0, 0), LeftHip = A(0.75, 0, -0.1), RightHip = A(-0.15, 0, 0.15), LeftKnee = A(-0.75, 0, 0), RightKnee = A(-0.65, 0, 0),
	LeftShoulder = A(0.9, 0, -1.1), RightShoulder = A(0.9, 0, 1.1), LeftElbow = A(0.4, 0, 0), RightElbow = A(0.4, 0, 0),
} :: Poses.Pose

local function caps(cast: Fx.Cast): ((number, boolean, BasePart) -> ())
	local list: { Fx.Model } = {}
	local bright = shine(cast, BLUE, 0.1)
	for i, name in { "GearUndoKeyA", "GearUndoKeyB" } do
		list[i] = Fx.model(cast, name) or Fx.plain(cast, { { "Key", V(4.6, 1.7, 4.6), V(0, 0.85, 0), Color3.fromHex("F5EFE1") } }, V(4.6, 1.7, 4.6))
		Fx.hide(list[i])
		bright(list[i])
	end
	return function(t, own, root)
		local camera = workspace.CurrentCamera
		for i, key in list do
			local side = if i == 1 then -1 else 1
			local late = if i == 1 then 0 else 0.07
			local size = keys(t, { -0.6 + late, 0.02, -0.5 + late, 1.15, -0.45 + late, 1, 0, 1, 0.05, 1.25, 0.12, 0 })
			local down = keys(t, { -0.42 + late, 0, -0.37 + late, 1, -0.31 + late, 0.85, 0, 0.85, 0.05, 0 })
			if size < 0.03 then
				Fx.hide(key)
			elseif own and camera then
				Fx.set(key, camera.CFrame * CF(side * 0.5, -1.02 - 0.1 * down, -2.1) * A(0.95, 0, side * -0.06) * CF(0, -0.07 * down, 0), V(1, 1 - 0.35 * down, 1) * 0.2 * size, 0)
			else
				Fx.set(key, root.CFrame * CF(side * 0.72, -0.15 - 0.22 * down, -2.15) * A(0.35, 0, side * -0.1), V(1, 1 - 0.35 * down, 1) * 0.29 * size, 0)
			end
		end
	end
end

local waits: { [number]: Fx.Cast } = {}
local function release(by: number)
	local one = waits[by]
	if one then
		Fx.stop(one.name)
	end
end

local function high(who: any): number
	return who.high or 5.5
end

function GearFxUndo.Cast(event: any)
	release(event.by)
	local who = Swap.Find(event.by, nil)
	if not who or not event.to or Fx.far(event.at) then
		return
	end
	local calm, heard = Fx.calm(), GearFxUndo.Sound
	local begins = math.min(-0.2, (event.from or event.when - 0.6) - event.when)
	local pace = -begins / 0.6
	local player = who.player :: Player
	local press: ((number, boolean, BasePart) -> ())?
	local way: Trail?
	local bits: { Bit } = {}
	local lamp: PointLight?
	local share = 0
	local cast: Fx.Cast
	cast = Fx.start(`Undoes {event.by}`, event.when, WAITS, function(t)
		local part = Swap.Root(who)
		if not part then
			return
		end
		local p = math.min(t / pace, 0)
		if not way then
			way = trail(cast, event.path or {}, event.at, event.to, high(who))
			press = caps(cast)
			bits = if calm then {} else litter(cast, (way :: Trail).points, event.when)
			lamp = Fx.light(cast, LAMP, 13)
			;(lamp :: PointLight).Parent = Fx.spot(cast, CF(event.at))
		end
		local own = Fx.own(player)
		if t < 0.1 and press then
			press(t / pace, own, part)
		end
		for i = 0, 1 do
			Fx.beat(cast, p, -0.4 + 0.07 * i, `key {i}`, function()
				heard("CzKeys", part.Position, 0.6, 35)
				if not calm and not own then
					Fx.throw(Fx.spot(cast, part.CFrame * CF(i * 1.4 - 0.7, -0.4, -2.1)), "PaperPuff", 2, { Color = Color3.fromHex("BFE0FF"), EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(85, 85), Speed = N(3, 6), Lifetime = N(0.2, 0.3), Size = Fx.swell(0.2, 0.6, 0.8, 0.2), Transparency = Fx.fade(0.2, 0.2) })
				end
			end)
		end
		Fx.beat(cast, p, -0.34, "trail", function()
			heard("CzTrail", event.at, 0.6, 60)
		end)
		local glow = lamp :: PointLight
		;(glow.Parent :: Attachment).WorldPosition = part.Position + part.CFrame.LookVector * 2
		glow.Brightness = keys(p, { -0.42, 0, -0.36, 2.2, -0.25, 1, 0, 1.4 }) * (if Fx.flashes() then 1 else 0.6) * (if own then 0.4 else 1)
		glow.Enabled = glow.Brightness > 0.02
		-- The way lights up from the newest step to the oldest, and a copy flips up at each place like in a pop-up book
		local this = way :: Trail
		for i, one in this.lights do
			local u = soft(span(p, -0.36 + 0.2 * i / #this.lights, -0.28 + 0.2 * i / #this.lights))
			one.beam.Enabled = u > 0
			one.beam.Width0, one.beam.Width1 = 3 * u, 3 * u
		end
		for i, one in this.copies do
			local at = -0.34 + 0.2 * (i - 1) / math.max(1, #this.copies - 1)
			local u = span(p, at, at + 0.09)
			if u <= 0 or (own and (one.at - event.at).Magnitude < 3.5) then
				Fx.hide(one.model)
			elseif calm then
				Fx.set(one.model, facing(one.at, one.way), Vector3.one * 0.92, 0.5)
			else
				local hop = keys(p, { -0.11, 0, -0.085, 0.4, -0.06, 0 }) -- all of them at once: caught
				Fx.set(one.model, facing(one.at + UP * hop, one.way) * A(-1.5 * (1 - over(u, 2)), 0, 0), Vector3.one * 0.92, 0)
			end
		end
		for i, bit in bits do
			local u = soft(span(p, -0.45, -0.1))
			Fx.set(bit.model, CF(bit.home + bit.lifts * u + UP * 0.2) * A(bit.turn * u, bit.turn, bit.turn * 0.7 * u), Vector3.one * (if i % 2 == 0 then 0.9 else 0.5) * math.min(1, u * 4), if u <= 0 then 1 else 0)
		end
		share = soft(span(p, -0.6, -0.46))
		if player == Players.LocalPlayer then
			Fx.push(keys(p, { -0.6, 0, -0.42, -1.5, -0.36, 1, -0.3, -2, 0, -7 }), 0)
		end
	end)
	waits[event.by] = cast
	if not calm then
		local link = RunService.Stepped:Connect(function()
			local character = player.Character
			if character and character.Parent and share > 0.02 and not Fx.own(player) then
				Poses.apply(character, PRESSES, share)
			end
		end)
		table.insert(cast.undo, function()
			link:Disconnect()
		end)
	end
	table.insert(cast.undo, function()
		if waits[event.by] == cast then
			waits[event.by] = nil
		end
	end)
end

function GearFxUndo.Off(event: any)
	release(event.by)
end

-- The world takes it back ------------------------------------------------------------------------------------------------------------------------

function GearFxUndo.Undo(event: any)
	local from, to = event.at :: Vector3, event.to :: Vector3
	release(event.by)
	local who = Swap.Find(event.by, nil)
	if not who or not to or (Fx.far(from) and Fx.far(to)) then
		return
	end
	local when = math.max(event.when, workspace:GetServerTimeNow() - 0.05)
	local calm, heard = Fx.calm(), GearFxUndo.Sound
	local player = who.player :: Player
	local mine = player == Players.LocalPlayer
	local seen = mine and Fx.own(player)
	local way: Trail
	local bits: { Bit } = {}
	local press: ((number, boolean, BasePart) -> ())?
	local dots: Fx.Model, ball: Fx.Model
	local ring: BasePart, sign: Decal
	local lamp: PointLight
	local pulls: ((number) -> ())? = nil
	local hops = CFrame.Angles(0, when % 6, 0).LookVector
	local there, built, back = false, false, 0
	local cast: Fx.Cast
	cast = Fx.start(`Undone {event.by}`, when, 2.1, function(t)
		if not built then
			built = true
			way = trail(cast, event.path or {}, from, to, high(who))
			bits = if calm then {} else litter(cast, way.points, when)
			press = caps(cast)
			dots = Fx.model(cast, "GearUndoDots") or Fx.plain(cast, { { "Dots", V(3.4, 5.6, 0.1), V(0, 2.8, 0), BLUE } }, V(3.4, 5.6, 0.1))
			ball = Fx.model(cast, "GearUndoBall") or Fx.plain(cast, { { "Ball", V(1.4, 1.4, 1.4), V(0, 0.7, 0), Color3.fromHex("DCEBFD"), Enum.PartType.Ball } }, V(1.4, 1.4, 1.4))
			Fx.hide(dots)
			Fx.hide(ball)
			shine(cast, Color3.fromHex("8FD2FF"), 0.8)(dots)
			ring = Fx.part(cast, "Ring", V(8, 0.05, 8), Color3.new(1, 1, 1))
			ring.Transparency, sign = 1, Fx.picture(ring, "UndoRing", Enum.NormalId.Top)
			sign.Transparency = 1
			lamp = Fx.light(cast, LAMP, 20)
			lamp.Parent = Fx.spot(cast, CF(from))
			if seen then
				pulls = Swap.Wipe(cast, "FxUndoWipe.png", BLUE)
			end
		end
		local part = Swap.Root(who)
		local races = if calm then 0.05 else RACES
		local u = if calm then 1 else soft(span(t, 0, races))
		back = u
		if press and part and t < 0.15 then
			press(t, Fx.own(player), part)
		end
		if pulls and (calm or t >= races - 0.06) then
			pulls(if calm then t else t - (races - 0.06))
		end
		Fx.beat(cast, t, 0, "snap", function()
			heard("CzSnap", from, 0.85, 75)
		end)

		-- Whoever it is: gone, and there again in mint
		if not there and t >= races - 0.03 and part and (((part.Position - to) * FLAT).Magnitude < 8 or t > 0.7) then
			there = true
		end
		Swap.Veil(who, not there and not Fx.own(player))
		if there then
			local left = 1 - soft(span(t, races + 0.12, races + 0.5))
			Swap.Ink(cast, who, if left > 0.01 then MINT else nil, left * 0.9, left)
		end

		-- The copies fold into each other like a hand of cards, from the newest to the oldest, and close round the body
		local head = along(way.points, u)
		local held = 0
		for i, one in way.copies do
			local reached = u * (#way.copies + 1) >= i
			if calm then
				local clear = 0.5 + 0.5 * span(t, 0, 0.25)
				Fx.set(one.model, facing(one.at, one.way), Vector3.one * 0.92, clear)
			elseif seen then -- through the own eyes they are passed one by one, left and right in turn, and fall over
				local late = t - (i - 1) / (#way.copies + 1) * races
				local down = soft(span(late, 0.04, 0.2))
				Fx.set(one.model, facing(one.at, one.way) * CF(if i % 2 == 0 then 2.1 else -2.1, 0, 0) * A(-1.5 * down, 0, 0), Vector3.one * 0.92, if down >= 1 then 1 else 0)
			elseif not reached then
				Fx.set(one.model, facing(one.at, one.way) * A(0, 0, 0.03 * math.sin(t * 70 + i)), Vector3.one * 0.92, 0)
			else
				held += 1
				local close = soft(span(t, races - 0.02, races + 0.1))
				local fan = (held - (#way.copies + 1) / 2) * 0.24 * (1 - close)
				local wide = (1 - close) * 0.96 + 0.04
				Fx.set(one.model, facing(head + UP * 0.1, one.way) * CF(0, 0, 0.09 * held) * A(0, 0, fan), V(wide, 1 + 0.12 * close, 1) * 0.96, if close >= 1 then 1 else 0)
			end
		end
		for i, one in way.lights do -- and the light goes out behind them
			local gone = span(u * #way.lights, i - 1, i)
			one.beam.Enabled = gone < 1
			one.beam.Width0, one.beam.Width1 = 3 * (1 - gone), 3 * (if gone > 0 then 1 else 1.15)
		end
		for i, bit in bits do
			local late = 0.05 + 0.03 * i
			local fall = span(t, late, late + 0.2) ^ 2
			local size = (if i % 2 == 0 then 0.9 else 0.5) * (1 - soft(span(t, late + 0.26, late + 0.36)))
			if size < 0.03 then
				Fx.hide(bit.model)
			else
				Fx.set(bit.model, CF(bit.home + bit.lifts * (1 - fall) + UP * 0.2) * A(bit.turn * (1 - fall), bit.turn, bit.turn * 0.7 * (1 - fall)), Vector3.one * size, 0)
			end
		end

		-- Back. The sign on the floor turns against the clock, and the light is green for a heartbeat
		Fx.beat(cast, t, races, "in", function()
			heard("CzIn", to, 0.8, 60)
			if (event.heals or 0) > 0 or (event.found or 0) > 0 then
				heard("CzMint", to, 0.6, 35)
			end
			local hit = Fx.ray(to + UP * 2, UP * -5)
			ring.CFrame = CF((if hit then hit.Position else to) + UP * 0.06)
			if not calm then
				for k = 0, 3 do
					Fx.throw(Fx.spot(cast, CF(to + UP * 0.35) * A(0, k * math.pi / 2 + 0.4, 0)), "PaperPuff", 2, { Color = Color3.fromHex("CDEFF0"), EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(44, 8), Speed = N(9, 15), Lifetime = N(0.35, 0.55), Size = Fx.swell(0.5, 1.5, 1.9, 0.3), Transparency = Fx.fade(0.15, 0.4) })
				end
			end
		end)
		local after = t - races
		local beats = 1 + 0.09 * keys(after, { 0.18, 0, 0.24, 1, 0.34, 0, 0.42, 0.7, 0.55, 0 })
		local size = if calm then 7 else 7.4 * beats * (1.35 - 0.35 * out(span(after, 0, 0.2)))
		ring.Size = V(size, 0.05, size)
		if after > 0 and not calm then
			ring.CFrame = CF(ring.Position) * A(0, 2.6 * out(span(after, 0, 0.9)), 0)
		end
		sign.Transparency = if after < 0 then 1 else 1 - soft(span(after, 0, 0.06)) * (1 - soft(span(after, 0.6, 1)))
		local lit = lamp.Parent :: Attachment
		lit.WorldPosition = head + UP * 3
		lamp.Color = if after < 0 then LAMP else MINT
		Fx.knock(lamp, t, { 0, 3.4, races - 0.05, 2, races + 0.04, if seen then 1 else 3, races + 0.24, 0.6, races + 0.34, 1.4, races + 0.8, 0 })

		-- What is left of the mistake: a dotted line round nothing. It crumples itself and hops to a bin that is not there
		local eye = workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position or from
		if calm or t < 0.02 or t > 0.86 or ((eye - from) * FLAT).Magnitude < 2 then
			Fx.hide(dots)
		else
			local crush = soft(span(t, 0.62, 0.84))
			local shake = 0.1 * span(t, 0.5, 0.62) * math.sin(t * 60)
			Fx.set(dots, facing(from + UP * (0.05 + 0.9 * crush)) * A(0, 0, shake + crush * 1.1), V(1 - 0.72 * crush, 1 - 0.8 * crush, 1 + 3 * crush) * 0.96 * (1 + 0.06 * math.sin(t * 23)), if crush >= 1 then 1 else 0)
		end
		Fx.beat(cast, t, 0.64, "crumple", function()
			if not calm then
				heard("CzCrumple", from, 0.6, 45)
			end
		end)
		local grown = over(span(t, 0.7, 0.88), 1.6)
		if calm or t < 0.7 or t > 2.05 then
			Fx.hide(ball)
		else
			local s = t - 0.95
			local p = from + UP * 0.05
			local high_, flat = 0, 1
			for i, one in { { 0, 0.3, 1.5 }, { 0.3, 0.56, 1 }, { 0.56, 0.72, 0.35 } } do
				local v = span(s, one[1], one[2])
				p += hops * (1.9 - 0.45 * i) * v
				if v > 0 and v < 1 then
					high_ = one[3] * 4 * v * (1 - v)
					flat = 1 + 0.18 * math.cos(v * 6.28)
				end
			end
			if s < 0 then
				flat = 1 - 0.25 * math.sin(span(s, -0.16, 0) * math.pi)
				high_ = 1.1 * (1 - span(t, 0.78, 0.9)) -- it drops from where the hands were
			end
			local fades = 1 - soft(span(t, 1.88, 2.04))
			Fx.set(ball, CFrame.lookAlong(p + UP * high_, hops) * CF(0, 0.72 * flat, 0) * A(-math.max(0, s) * 7 * (if s < 0.72 then 1 else 0.72 / s), 0, 0) * CF(0, -0.72, 0), V(1, flat, 1) * math.max(0.02, grown) * fades, 0)
		end
		if mine then
			Fx.push(if calm then 0 else keys(t, { 0, 12, races - 0.04, 9, races + 0.06, -4, races + 0.2, 1.5, races + 0.4, 0 }), 0)
		end
	end)
	if seen and not calm then -- the own eyes race back along the way, and look where they looked
		local name = `Undone {event.by}`
		RunService:BindToRenderStep(name, Enum.RenderPriority.Camera.Value + 2, function()
			local camera, part = workspace.CurrentCamera, Swap.Root(who)
			local t = workspace:GetServerTimeNow() - when
			if camera and part and built and t < RACES and camera.CameraType ~= Enum.CameraType.Scriptable then
				local eyes = camera.CFrame.Position - part.Position + UP * high(who) * 0.54
				camera.CFrame = camera.CFrame.Rotation + along(way.points, back) + (if eyes.Magnitude < 8 then eyes else UP * 4.5)
			end
		end)
		table.insert(cast.undo, function()
			RunService:UnbindFromRenderStep(name)
		end)
	end
	table.insert(cast.undo, function()
		Swap.Veil(who, false)
		Swap.Ink(cast, who, nil, 0, 0)
	end)
	if not calm then
		local link = RunService.Stepped:Connect(function()
			local character = player.Character
			if character and character.Parent and there and not Fx.own(player) then
				local share = keys(workspace:GetServerTimeNow() - when, { 0, 1, RACES + 0.22, 1, RACES + 0.5, 0 })
				if share > 0.01 then
					Poses.apply(character, LANDS, share)
				end
			end
		end)
		table.insert(cast.undo, function()
			link:Disconnect()
		end)
	end
end

return GearFxUndo
