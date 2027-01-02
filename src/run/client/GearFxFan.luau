--!strict
-- The desk fan, see vfx/GearFan/BRIEF.md. All of it hangs on the unseen part in workspace.GearWorld, so that whoever comes later sees it blow
-- as well. Moment 0 is when the wind begins. What the wind does to a monster is a moment of its own, and who sails in it is only drawn here:
-- the server and GearController decide what moves.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Client = script.Parent
local Fx = require(Client:WaitForChild("GearFx"))
local Poses = require(Client:WaitForChild("Poses"))
local Rules = require(game:GetService("ReplicatedStorage"):WaitForChild("Run"):WaitForChild("GearRules"))

local GearFxFan = {}

local V, CF, A, S, K, N = Vector3.new, CFrame.new, CFrame.Angles, NumberSequence.new, NumberSequenceKeypoint.new, NumberRange.new
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local BRASS, ORANGE, CREAM = Color3.fromHex("B98A3A"), Color3.fromHex("F07A2A"), Color3.fromHex("FFF1D2")
local BEGINS = 0.6 -- seconds between the press and the wind, when the server does not say it
local LANDS, CLICKS = -0.3, -0.22
local HUB = V(0, 2.925, -0.45) -- of the fan: the middle of its blades, from its foot
local ENDS, FADES = 1.75, 3 -- seconds after the wind in which the fan goes, and its clean floor
local PLATES, CURLS = 4, 4
local PICTURE = V(27, 0, 28) -- the clean floor as it was painted, for a wind of 20 degrees
local span, soft, out, over, keys, roll = Fx.span, Fx.soft, Fx.out, Fx.over, Fx.keys, Fx.roll

GearFxFan.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow
GearFxFan.Hand = function(_: number): Vector3? -- set by GearShow
	return nil
end

type End = { way: string, at: number, side: Vector3 }
type Fan = { cast: Fx.Cast, at: Vector3, face: Vector3, begins: number, stops: number, over: End?, part: BasePart? }
local fans: { [string]: Fan } = {}

local function key(at: Vector3): string
	return `Fan {math.round(at.X)} {math.round(at.Y)} {math.round(at.Z)}`
end

-- People in the wind -------------------------------------------------------------------------------------------------------------------------

-- In the air: one hand on the hat, legs behind, and very pleased about it.
local SAIL = {
	Root = A(-0.9, 0, 0.12), Waist = A(0.15, 0.2, 0), Neck = A(0.6, -0.1, 0),
	LeftHip = A(-0.45, 0, -0.35), RightHip = A(0.55, 0, 0.35), LeftKnee = A(-0.5, 0, 0), RightKnee = A(-0.9, 0, 0),
	LeftShoulder = A(0.6, 0, -1.5), RightShoulder = A(2.7, 0, -0.35), LeftElbow = A(0.15, 0, 0), RightElbow = A(1.1, 0, 0),
	LeftAnkle = A(-0.4, 0, 0), RightAnkle = A(-0.4, 0, 0),
} :: Poses.Pose
-- On the ground: bent into the wind with an arm before the face. Turned round by how they stand to it.
local function against(front: number, side: number): Poses.Pose
	return {
		Root = A(-0.3 * front, 0, 0.3 * side), Waist = A(-0.12 * front, 0, 0), Neck = A(0.1, 0, 0),
		LeftHip = A(-0.3, 0, 0), RightHip = A(0.45, 0, 0), LeftKnee = A(-0.05, 0, 0), RightKnee = A(-0.45, 0, 0),
		LeftShoulder = A(-0.5, 0, -0.35), RightShoulder = A(1.9, 0, -0.5), LeftElbow = A(0.3, 0, 0), RightElbow = A(1.2, 0, 0),
		LeftAnkle = A(0.15, 0, 0), RightAnkle = A(0.1, 0, 0),
	} :: Poses.Pose
end

type Blown = { stands: number, sails: number, front: number, side: number }
local function people(cast: Fx.Cast, fan: Fan, long: number, wide: number): (number, number) -> number
	local list: { [Player]: Blown } = setmetatable({}, { __mode = "k" }) :: any
	local looked = 0
	local wants: { [Player]: { number } } = {}
	local link = RunService.Stepped:Connect(function()
		for player, one in list do
			local character = player.Character
			if character and character.Parent and not Fx.own(player) and not player:GetAttribute("Stuck") then
				if one.sails > 0.02 then
					Poses.apply(character, SAIL, one.sails)
				elseif one.stands > 0.02 then
					Poses.apply(character, against(one.front, one.side), one.stands)
				end
			end
		end
	end)
	table.insert(cast.undo, function()
		link:Disconnect()
	end)
	return function(t: number, dt: number): number -- how hard the own body sails
		local blows = t >= 0 and t < fan.stops - fan.begins and not fan.over
		if t - looked > 0.1 or t < looked then
			looked = t
			table.clear(wants)
			for _, player in Players:GetPlayers() do
				local body = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
				local share = if body and blows then Rules.blown(fan.at, fan.face, long, wide, body.Position - UP * 2) else 0
				if body and share > 0 then
					local down = Fx.ray(body.Position, UP * -4.6)
					local there = body.CFrame:VectorToObjectSpace(fan.face)
					wants[player] = { if down then 0 else 1, share, there.Z, there.X }
					list[player] = list[player] or { stands = 0, sails = 0, front = 1, side = 0 }
				end
			end
		end
		local mine = 0
		local glide = 1 - math.exp(-9 * dt)
		for player, one in list do
			local want = wants[player]
			local still = true
			if want then
				local body = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
				still = body ~= nil and (body.AssemblyLinearVelocity * FLAT).Magnitude < 4
				one.front, one.side = one.front + (want[3] - one.front) * glide, one.side + (want[4] - one.side) * glide
			end
			one.sails += ((if want and want[1] == 1 then math.min(1, 0.5 + want[2]) else 0) - one.sails) * glide
			one.stands += ((if want and want[1] == 0 and still then 0.35 + 0.55 * want[2] else 0) - one.stands) * glide
			if player == Players.LocalPlayer then
				mine = one.sails
			end
		end
		return mine
	end
end

-- The fan ------------------------------------------------------------------------------------------------------------------------------------

local function lying(at: Vector3, normal: Vector3, way: Vector3): CFrame
	local right = normal:Cross(-way)
	right = if right.Magnitude > 0.05 then right.Unit else Vector3.xAxis
	return CFrame.fromMatrix(at, right, normal)
end

local function bit(cast: Fx.Cast, name: string, size: Vector3, at: Vector3, color: Color3): Fx.Model
	return Fx.model(cast, name) or Fx.plain(cast, { { "Bit", size, at, color } }, size)
end
local function whole(cast: Fx.Cast): Fx.Model
	return Fx.model(cast, "GearFan") or Fx.plain(cast, {
		{ "Foot", V(2.2, 1, 2), V(0, 0.5, 0.3), CREAM },
		{ "Neck", V(0.5, 1.4, 0.5), V(0, 1.6, 0.5), CREAM },
		{ "Motor", V(1.2, 1.2, 1.2), V(0, 2.9, 0.5), CREAM },
	}, V(3.3, 4.35, 2.9))
end

type Breeze = { beam: Beam, from: Attachment, to: Attachment, side: number, high: number, long: number, phase: number }
type Strip = { part: BasePart, art: Texture, from: number, long: number }

local function start(name: string, given: { at: Vector3, face: Vector3, from: number, begins: number, stops: number, long: number, wide: number, by: number, part: BasePart? }): Fan
	local at, face, long = given.at, given.face, given.long
	local length = given.stops - given.begins
	local calm = Fx.calm()
	local lite = calm or Fx.few(10) < 7 -- a phone
	local pace = math.max(0.2, given.begins - given.from) / BEGINS
	local spread = math.tan(math.rad(given.wide))
	local stand = CFrame.lookAlong(at, face)
	local heard = GearFxFan.Sound
	local fan: Fan
	local cast: Fx.Cast
	local body: Fx.Model, blades: Fx.Model, burst: Fx.Model
	local blur: BasePart, blurs: { Decal } = nil :: any, {}
	local breezes: { Breeze }, curls: { Fx.Model }, strips: { Strip } = {}, {}, {}
	local leaves: ParticleEmitter?, pages: ParticleEmitter?, dust: ParticleEmitter?
	local hub: Attachment, mouth = nil :: any, at + UP * 3 -- the middle of the blades
	local blowing: (number, number) -> number
	local hand: Vector3? = nil
	local angle, fast = 0, 0
	local me = Players.LocalPlayer
	local mine = me ~= nil and given.by == me.UserId

	local function build()
		body = whole(cast)
		blades = Fx.model(cast, "GearFanBlades") or Fx.plain(cast, { { "Blade", V(2.1, 0.45, 0.1), V(0, 0, 0), ORANGE }, { "Blade", V(0.45, 2.1, 0.1), V(0, 0, 0), ORANGE } }, V(2.2, 2.2, 0.8))
		blur = Fx.part(cast, "Blur", V(2.75, 2.75, 0.05), Color3.new(1, 1, 1), Enum.Material.Fabric)
		blur.Transparency = 1
		blurs = { Fx.picture(blur, "FanBlur", Enum.NormalId.Front), Fx.picture(blur, "FanBlur", Enum.NormalId.Back) }
		hub = Fx.spot(cast, stand * CF(HUB))
		local ground = Fx.ground(at + face * 3)
		for i = 1, PLATES do
			local strip = Fx.part(cast, "Clean", V(1, 0.05, 1), Color3.new(1, 1, 1), Enum.Material.Fabric)
			strip.Transparency = 1
			local art = Instance.new("Texture")
			art.Name, art.Texture, art.Face, art.Transparency = "FanSweep", (Fx.picture(strip, "FanSweep", Enum.NormalId.Top) :: any).Texture, Enum.NormalId.Top, 1
			strip:ClearAllChildren()
			art.Parent = strip
			strips[i] = { part = strip, art = art, from = (i - 1) / PLATES * long, long = long / PLATES }
		end
		local count = if calm then 4 elseif lite then 5 else 8
		for i = 1, count do
			local a = (i - 0.5) / count
			local from, to = Fx.spot(cast, CF(at)), Fx.spot(cast, CF(at))
			local beam = Fx.beam(cast, "FanLine", from, to, {
				LightInfluence = 0.12, Segments = if lite then 12 else 20, TextureMode = Enum.TextureMode.Wrap, Transparency = S({ K(0, 0.35), K(0.12, 0), K(0.72, 0.12), K(1, 1) }),
				TextureLength = 13 + 6 * roll(i, 2), TextureSpeed = (if calm then 0.35 else 1.7) + 0.7 * roll(i, 3), Color = ColorSequence.new(CREAM),
			})
			beam.Enabled = false
			breezes[i] = { beam = beam, from = from, to = to, side = (({ 0.1, -0.75, 0.7, -0.35, 0.95, -0.95, 0.42, -0.08 })[i]), high = ({ 0.95, 0.5, 0.75, 0.12, 0.2, 0.85, 0.02, 0.4 })[i], long = ({ 1, 0.82, 0.9, 1, 0.74, 0.95, 0.8, 0.9 })[i], phase = a * 6.3 }
		end
		if not calm then
			burst = bit(cast, "GearFanBurst", V(4, 2, 18), V(0, 0, -11), CREAM)
			Fx.hide(burst)
			for i = 1, if lite then 2 else CURLS do
				curls[i] = bit(cast, "GearFanCurl", V(0.3, 0.4, 5), V(0, 0, 0), CREAM)
				Fx.hide(curls[i])
			end
		end
		if burst then -- wind is light itself: it may not get grey in front of a dark wall
			local home, glow = Instance.new("Model"), Instance.new("Highlight")
			home.Name, home.Parent = "Wind", cast.folder
			for _, model in { burst, table.unpack(curls) } do
				for _, piece in model.pieces do
					piece.part.Parent = home
				end
			end
			glow.FillColor, glow.FillTransparency, glow.OutlineColor, glow.OutlineTransparency = CREAM, 0.3, Color3.fromHex("6B5236"), 0.55
			glow.DepthMode, glow.Adornee, glow.Parent = Enum.HighlightDepthMode.Occluded, home, home
		end
		local quick = long / 1.25
		local flies = { LightInfluence = 0.55, EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(given.wide * 0.85, given.wide * 0.55), Speed = N(quick * 0.75, quick * 1.1), Lifetime = N(0.95, 1.35), Transparency = Fx.fade(0, 0.8) }
		local leaf = table.clone(flies) :: any
		leaf.Size, leaf.Acceleration, leaf.Rotation, leaf.RotSpeed = S({ K(0, 0.25), K(0.2, 0.85, 0.3), K(1, 0.75, 0.25) }), UP * 2.5, N(0, 360), N(-260, 260)
		leaves = Fx.emitter(hub, "FanLeaf", leaf)
		local page = table.clone(flies) :: any
		page.Size, page.Acceleration = S({ K(0, 0.4), K(0.25, 1.6, 0.4), K(1, 1.4, 0.3) }), UP * 4
		pages = Fx.emitter(hub, "PaperTurn", page)
		dust = Fx.emitter(Fx.spot(cast, lying(at + face * long * 0.32 + UP * 0.5, UP, face)), "PaperPuff", {
			Color = ground.color:Lerp(Color3.fromHex("D9C39A"), 0.6), EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(24, 5), Speed = N(quick * 0.5, quick * 0.8), Lifetime = N(0.5, 0.9), Size = Fx.swell(0.4, 1.3, 1.9, 0.3), Transparency = Fx.fade(0.45, 0.5),
		})
		;(leaves :: ParticleEmitter).Rate, (pages :: ParticleEmitter).Rate, (dust :: ParticleEmitter).Rate = Fx.few(13), Fx.few(5), Fx.few(9)
		blowing = people(cast, fan, long, given.wide)
	end

	local function draw(t: number, dt: number)
		if not body then
			build()
		end
		local done = fan.over
		local L = if done then done.at else length -- when the wind ends
		local s = t - L
		local p = t / (if t < 0 then pace else 1) -- the beats before the wind, at the pace of the server
		local blows = t >= 0 and s < 0
		local wind = if t < 0 then 0 elseif calm then soft(t / 0.3) * (1 - soft(s / 0.3)) else math.min(1, t / 0.05) * (1 - span(s, 0, 0.3))

		-- Its blades: one jerk, still, and then nobody can count them any more
		if p < 0 then
			angle = keys(p, { CLICKS, 0, CLICKS + 0.03, -0.15, -0.12, 0.85, -0.09, 0.78 })
			fast = 0
		else
			fast = if s < 0 then 34 * out(t / 0.15, 2) else keys(s, { 0, 34, 0.3, 15, 0.55, 5, 0.62, -3.5, 0.72, 2.4, 0.9, 0 })
			angle += fast * dt * (if calm then 0.25 else 1)
		end
		local smear = span(math.abs(fast), 9, 24)

		-- Where it stands, how it leans and how it is squeezed
		local place, scale, clear = stand, Vector3.one, 0
		local spin = CF()
		local loose: CFrame? = nil -- of the blades, when they are on their own
		if p < LANDS then -- it flies out of the hand, grows, and turns to where it will blow
			hand = hand or GearFxFan.Hand(given.by) or at - face * 6 + UP * 3
			local v = span(p, -BEGINS, LANDS)
			local spot = (hand :: Vector3):Lerp(at, v) + UP * 3.4 * 4 * v * (1 - v) * 0.6
			local size = 0.33 + 0.67 * soft(v)
			place, scale = CFrame.lookAlong(spot, face) * A(0.5 * (1 - v), if calm then 0 else (1 - out(v, 2)) * -4, 0), V(size, size * (1 + 0.16 * v), size)
		elseif not done then
			local tall = keys(p, { LANDS, 1.14, LANDS + 0.03, 0.66, LANDS + 0.08, 1.12, LANDS + 0.13, 0.96, LANDS + 0.17, 1 })
			local nod = keys(p, { CLICKS - 0.02, 0, CLICKS + 0.01, -0.06, CLICKS + 0.06, 0.02, -0.12, 0, -0.05, 0.15, 0, 0.17, 0.035, 0.42, 0.1, 0.30, 0.2, -0.10, 0.3, 0.04, 0.4, 0 }) -- it breathes in, leaning back, and the wind throws it back further
			local back = keys(p, { 0, 0, 0.04, 0.75, 0.13, 0.7, 0.3, 0.18, 0.45, 0.25 })
			local deep = keys(p, { -0.12, 1, -0.03, 0.9, 0, 0.88, 0.04, 1.18, 0.15, 1 })
			if calm then
				nod, back, deep = 0, 0, 1
			elseif blows and t > 0.4 then -- it works hard: a rattle, and now and then it hops back a little and creeps forward again
				nod += 0.022 * math.sin(t * 61) + 0.02 * math.sin(t * 5.1)
				back += 0.1 * math.abs(math.sin(t * 2.3)) ^ 6
			elseif s >= 0 then -- the wind is gone, and it sinks into itself with a sigh
				back = 0.25
				nod = keys(s, { 0, 0, 0.12, -0.16, 0.3, -0.04, 0.55, -0.07, 0.95, -0.3, 1.2, -0.27 })
				tall = keys(s, { 0, 1, 0.1, 1.05, 0.3, 1, 0.62, 0.99, 0.66, 1.03, 0.72, 1, 0.98, 0.86, 1.2, 0.9 })
			end
			local goes = if s < 0 then 1 elseif calm then 1 - span(s, 1.2, 1.5) else keys(s, { 1.35, 1, 1.45, 1.16, 1.62, 0 })
			place = stand * CF(0, 0, back) * A(nod, 0, if blows and not calm then 0.012 * math.sin(t * 47) else 0)
			scale = V((1 + (1 - tall) * 0.5) * goes, tall * goes, (1 + (1 - tall) * 0.5) * deep * goes)
			clear = if goes < 0.03 then 1 else 0
		elseif done.way == "Flat" then -- a sole came down on it. The blades get away upwards
			local pressed = if calm then 1 - out(s / 0.1) * 0.9 else keys(s, { 0, 1, 0.05, 0.05, 0.3, 0.05, 0.36, 0.13, 0.45, 0.08 })
			local broad = keys(s, { 0, 1, 0.05, 1.5, 0.12, 1.36, 0.2, 1.42 })
			scale = V(broad, pressed, broad) * (1 - soft(span(s, 2.1, 2.5)))
			local y = math.max(0.25, 1 + 17 * s - 9.5 * s * s)
			loose = CF(at + UP * y + face * 2.2 * math.min(s, 1.75) + stand.RightVector * 1.1 * math.sin(s * 5) * math.min(1, s)) * A(-math.pi / 2 + 0.22 * math.sin(s * 9) * (if y > 0.3 then 1 else 0), 0, 0)
			fast = 26 * (1 - span(s, 1.2, 2))
			smear = 0
		else -- kicked over: it tips over its edge, bounces once, and its own blades drag it round on the floor
			local way = done.side
			local axis = UP:Cross(way)
			axis = if axis.Magnitude > 0.1 then axis.Unit else stand.RightVector
			local tips = if calm then 1.48 * soft(s / 0.35) else keys(s, { 0, 0, 0.05, 0.35, 0.2, 0.95, 0.28, 1.56, 0.36, 1.3, 0.44, 1.54, 0.5, 1.45, 0.55, 1.5 })
			local pivot = at + way * 1.3
			local hops = if calm or s < 0.5 then 0 else math.abs(math.sin((s - 0.5) * 10.5)) * 0.55 * (1 - span(s, 0.5, 1.45))
			local round = if calm then 0 else -3.9 * out(span(s, 0.5, 1.5), 2)
			spin = CFrame.fromAxisAngle(axis, tips)
			place = CF(pivot + way * 2.6 * out(s / 0.45, 2) + UP * hops) * A(0, round, 0) * spin * CF(at - pivot) * stand.Rotation
			scale = Vector3.one * (if calm then 1 - span(s, 1.7, 2) else keys(s, { 1.85, 1, 1.95, 1.14, 2.1, 0 }))
			fast = keys(s, { 0, 34, 0.5, 24, 1.4, 7, 1.5, -2, 1.6, 0 })
			smear = span(math.abs(fast), 9, 24)
		end
		if scale.X < 0.03 then
			clear = 1
		end
		Fx.set(body, place, scale, clear)
		local middle = place * CF(HUB * scale)
		local turns = (loose or middle) * A(0, 0, angle)
		Fx.set(blades, turns, if loose then Vector3.one * (1 - soft(span(s, 2.1, 2.5))) else scale, if clear == 1 and not loose then 1 else 0.3 * smear)
		blur.Size, blur.CFrame = V(2.75 * scale.X, 2.75 * scale.Y, 0.05), middle * A(0, 0, -t * 5.3)
		for _, art in blurs do
			art.Transparency = if clear == 1 then 1 else 1 - 0.95 * smear
		end
		mouth = middle.Position + face * 0.8 * scale.Z
		hub.WorldCFrame = CFrame.lookAlong(mouth, face)

		-- The lines that shoot out of it
		if burst then
			if p < 0 or t > 0.5 or done then
				Fx.hide(burst)
			else
				local grows = out(t / 0.13, 2)
				Fx.set(burst, CFrame.lookAlong(mouth, face) * CF(0, 0, -(long / 26) * 26 * 0.55 * span(t, 0.1, 0.5) ^ 1.5), V(0.45 + 0.62 * grows, 0.45 + 0.62 * grows, long / 26 * grows), soft(span(t, 0.16, 0.48)))
			end
		end
		-- And the wind for as long as it blows
		-- Whoever is in the middle of it sees them thinner, or they would hang before the eyes
		local slim = wind * (if Rules.blown(at, face, long, given.wide, workspace.CurrentCamera.CFrame.Position - UP * 2) > 0 then 0.5 else 1)
		for i, one in breezes do
			local reach = long * one.long * (if calm then 1 else out(t / 0.28, 2))
			local shown = wind > 0.02 and reach > 1.5
			one.beam.Enabled = shown
			if shown then
				local sways = if calm then 0 else math.sin(t * 1.3 + one.phase) * 0.10
				local half = 1.4 + reach * spread * 0.92
				local goal = at + face * reach + stand.RightVector * half * (one.side + sways) + UP * (0.7 + one.high * (3.2 + reach * 0.24) + (if calm then 0 else 0.5 * math.sin(t * 1.9 + one.phase * 2)))
				local from = mouth + stand.RightVector * one.side * 0.95 + UP * (one.high - 0.45) * 1.7
				local way = goal - from
				-- It leaves straight on, and ends rising a little, each to its own side
				local leaves_ = (face + stand.RightVector * one.side * spread * 0.55 + UP * (one.high - 0.35) * 0.3).Unit
				local ends = (way.Unit + UP * (0.35 * math.sin(t * 1.1 + one.phase)) + stand.RightVector * 0.35 * math.cos(t * 0.9 + one.phase)).Unit
				one.from.WorldCFrame = CFrame.fromMatrix(from, leaves_, leaves_:Cross(UP).Unit)
				one.to.WorldCFrame = CFrame.fromMatrix(goal, ends, ends:Cross(UP).Unit)
				one.beam.CurveSize0, one.beam.CurveSize1 = way.Magnitude * 0.3, way.Magnitude * 0.34
				one.beam.Width0, one.beam.Width1 = (if calm then 0.5 else 0.8) * slim, (if calm then 1.5 else 3) * slim
			end
		end
		-- Where a line ends it rolls up, and lets go
		for i, curl in curls do
			local round = 1.25
			local u = (t - 0.22 - (i - 1) * round / #curls) / round
			local turn_ = math.floor(u)
			if u < 0 or (L - t) < 0.1 and u - turn_ < 0.1 or s > 0.25 then
				Fx.hide(curl)
			else
				local v = u - turn_
				local pick = roll(turn_ * 7 + i, cast.seed)
				local side = (pick * 2 - 1) * 0.9
				local far = long * (0.66 + 0.16 * roll(i, turn_ + 3) + 0.16 * v)
				local high = 0.9 + (3 + far * 0.2) * roll(turn_ + 2, i * 3)
				local way = (face + stand.RightVector * side * spread).Unit
				local size = (0.95 + 0.55 * pick) * (1 + 0.15 * v)
				local opens = over(span(v, 0, 0.3), 1.2)
				Fx.set(curl, CFrame.lookAlong(at + way * far + UP * high, way) * A(0.1, 0, (pick - 0.5) * 1.2), V(size * 1.9 * (1 - 0.9 * span(v, 0.7, 1)), size * opens, size * (0.3 + 0.7 * opens)), math.max(soft(span(v, 0.75, 1)), 1 - wind))
			end
		end

		-- The clean floor: a wave of dust goes ahead of it
		local front = if t < 0 then 0 elseif calm then long else long * out(t / 0.42, 1.8)
		local leftover = if calm then soft(t / 0.5) else 1
		for i, strip in strips do
			local shown = math.clamp(front - strip.from, 0, strip.long)
			if shown < 0.1 then
				strip.art.Transparency = 1
			else
				local broad = PICTURE.X * spread / math.tan(math.rad(20)) * long / PICTURE.Z
				strip.part.Size = V(broad, 0.05, shown)
				if not cast.done[`lies{i}`] then -- every piece lies on its own floor, so a slope and a step are both right
					cast.done[`lies{i}`] = true
					local there = at + face * (strip.from + strip.long / 2)
					local hit = Fx.ray(there + UP * 2.5, UP * -6)
					strip.part:SetAttribute("At", if hit then hit.Position else there)
					strip.part:SetAttribute("Normal", if hit then hit.Normal else UP)
				end
				local normal = strip.part:GetAttribute("Normal") :: Vector3
				strip.part.CFrame = lying(strip.part:GetAttribute("At") :: Vector3 + normal * (0.035 + 0.003 * i), normal, face) * CF(0, 0, strip.long / 2 - shown / 2) * A(0, math.pi, 0) -- on a top side the upper edge of a picture is at +Z
				strip.art.StudsPerTileU, strip.art.StudsPerTileV = broad, long
				strip.art.OffsetStudsV = long - strip.from - shown
				strip.art.Transparency = 1 - 0.9 * leftover * (1 - soft(span(s, 1, FADES - 0.1)))
			end
		end

		-- What flies along
		for _, one in { leaves, pages, dust } do
			if one then
				(one :: ParticleEmitter).Enabled = blows and t > 0.05 and s < -0.5
			end
		end
		local sails = blowing(t, dt)
		if sails > 0.02 then
			Fx.push(4.5 * sails, 0)
		end

		-- Once
		Fx.beat(cast, t, LANDS * pace, "lands", function()
			heard("DfThud", at, 0.55, 55)
			if not calm then
				for i = 0, 1 do
					Fx.throw(Fx.spot(cast, CF(at + UP * 0.25) * A(0, i * math.pi, 0)), "PaperPuff", 5, { Color = Color3.fromHex("D9C39A"), EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(80, 6), Speed = N(6, 11), Lifetime = N(0.3, 0.5), Size = Fx.swell(0.4, 1.3, 1.6, 0.2), Transparency = Fx.fade(0.2, 0.4) })
				end
			end
		end)
		Fx.beat(cast, t, CLICKS * pace, "click", function()
			heard("DfClick", at, 0.5, 40)
		end)
		Fx.beat(cast, t, -0.15 * pace, "breathes", function() -- it draws in what lies before it
			if not calm then
				Fx.throw(Fx.spot(cast, CFrame.lookAlong(mouth + face * 6 - UP * 1, -face + UP * 0.18)), "FanLeaf", 7, { LightInfluence = 0.55, EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(28, 20), Speed = N(28, 44), Lifetime = N(0.1, 0.16), Size = S({ K(0, 0.75, 0.2), K(1, 0.15) }), RotSpeed = N(-300, 300), Rotation = N(0, 360) })
			end
		end)
		Fx.beat(cast, t, 0, "gust", function()
			heard("DfGust", at, 0.9, 90)
			if not calm then
				local first, second = leaves :: ParticleEmitter, pages :: ParticleEmitter
				first:Emit(Fx.few(14))
				second:Emit(Fx.few(6))
			end
		end)
		for i = 1, 3 do -- the wave
			Fx.beat(cast, t, 0.06 * i, `wave{i}`, function()
				if not calm then
					local far = long * ({ 0.25, 0.55, 0.9 })[i]
					local spot = Fx.spot(cast, lying(at + face * far + UP * 0.5, UP, face))
					Fx.throw(spot, "PaperPuff", 4 + 2 * i, { Color = Color3.fromHex("D9C39A"), EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(78, 14), Speed = N(10, 15 + 5 * i), Lifetime = N(0.35, 0.7), Size = Fx.swell(0.6, 1.7 + 0.4 * i, 2.4, 0.4), Transparency = Fx.fade(0.15, 0.45) })
				end
			end)
		end
		if (mine or (mouth - workspace.CurrentCamera.CFrame.Position).Magnitude < 22) and t >= 0 and t < 0.35 then
			Fx.push(keys(t, { 0, -2.2, 0.05, 2.6, 0.35, 0 }), 0)
		end
		if blows and t > 0.3 then
			local beat = math.floor((t - 0.3) / 1.9)
			Fx.beat(cast, t, 0.3 + beat * 1.9, `blow{beat}`, function()
				if length - t > 0.9 then
					heard("DfBlow", at, 0.45, 60)
				end
			end)
		end
		if not done then
			Fx.beat(cast, t, L, "stop", function()
				heard("DfStop", at, 0.6, 55)
			end)
			Fx.beat(cast, t, L + 0.98, "sighs", function()
				if not calm then
					Fx.throw(hub, "PaperPuff", 3, { Color = CREAM, EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(14, 14), Speed = N(3, 6), Lifetime = N(0.4, 0.6), Size = Fx.swell(0.3, 1, 1.5, 0.2), Transparency = Fx.fade(0.1, 0.4) })
				end
			end)
			Fx.beat(cast, t, L + 1.5, "goes", function()
				Fx.throw(Fx.spot(cast, CF(at + UP * 2)), "PaperTurn", 9, { Speed = N(5, 12), SpreadAngle = Vector2.new(180, 180), Lifetime = N(0.5, 0.9), Acceleration = UP * -14, Size = S({ K(0, 1.1, 0.3), K(0.7, 0.9, 0.2), K(1, 0) }), LightInfluence = 0.5 })
			end)
		else
			Fx.beat(cast, t, L + (if done.way == "Flat" then 0 else 0.26), "crash", function()
				heard("DfCrash", at, 0.8, 70)
				if not calm then
					Fx.throw(Fx.spot(cast, CF(at + (if done.way == "Flat" then Vector3.zero else done.side * 3) + UP * 0.3)), "PaperPuff", 9, { Color = Color3.fromHex("D9C39A"), EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(85, 85), Speed = N(7, 15), Lifetime = N(0.35, 0.6), Size = Fx.swell(0.6, 1.8, 2.3, 0.3), Transparency = Fx.fade(0.1, 0.4) })
					Fx.throw(Fx.spot(cast, CF(at + UP)), "FanLeaf", 8, { Speed = N(10, 22), SpreadAngle = Vector2.new(60, 60), EmissionDirection = Enum.NormalId.Top, Lifetime = N(0.6, 1), Acceleration = UP * -40, Size = S({ K(0, 0.9, 0.2), K(1, 0.6) }), Rotation = N(0, 360), RotSpeed = N(-300, 300) })
				end
			end)
		end
	end

	cast = Fx.start(name, given.begins, length + FADES, draw)
	fan = { cast = cast, at = at, face = face, begins = given.begins, stops = given.stops, over = nil, part = given.part }
	fans[name] = fan
	table.insert(cast.undo, function()
		if fans[name] == fan then
			fans[name] = nil
		end
	end)
	return fan
end

function GearFxFan.Cast(event: any)
	local at = event.at :: Vector3
	if Fx.far(at) or fans[key(at)] then
		return
	end
	start(key(at), { at = at, face = event.face or Vector3.zAxis, from = event.from or event.when - BEGINS, begins = event.when, stops = event.stops, long = event.long or 24, wide = event.wide or 20, by = event.by })
end

local finished: { [BasePart]: boolean } = setmetatable({}, { __mode = "k" }) :: any
function GearFxFan.Watch(clock: number)
	local world = workspace:FindFirstChild("GearWorld")
	for name, fan in fans do
		local part = fan.part
		if part and not part.Parent and not fan.over and clock < fan.stops - 0.3 then
			task.delay(0.15, function() -- the word that it was kicked over may come a moment after the part is gone
				if fans[name] == fan and not fan.over then
					Fx.stop(name)
				end
			end)
		end
	end
	for _, part in if world then world:GetChildren() else {} do
		local till = part:GetAttribute("Until") :: number?
		if part.Name == "Fan" and till and till > clock and not finished[part :: BasePart] then
			local at = (part :: BasePart).CFrame
			local fan = fans[key(at.Position)]
			if fan then
				fan.part = part :: BasePart
			elseif not Fx.far(at.Position) then
				start(key(at.Position), { at = at.Position, face = at.LookVector, from = part:GetAttribute("From") or clock, begins = part:GetAttribute("Begins") or clock, stops = till, long = part:GetAttribute("Long") or 24, wide = part:GetAttribute("Wide") or 20, by = part:GetAttribute("By") or 0, part = part :: BasePart })
			end
		end
	end
end

local function breaks(event: any, way: string, side: Vector3)
	local fan = fans[key(event.at)]
	if fan and not fan.over then
		if fan.part then
			finished[fan.part] = true
		end
		local t = math.max(0, event.when - fan.begins)
		fan.over = { way = way, at = t, side = side }
		fan.cast.ends = t + FADES
	end
end
function GearFxFan.Over(event: any)
	local way = ((event.way or event.face or Vector3.zAxis) :: Vector3) * FLAT
	breaks(event, "Over", if way.Magnitude > 0.1 then way.Unit else Vector3.zAxis)
end
function GearFxFan.Flat(event: any)
	breaks(event, "Flat", event.face or Vector3.zAxis)
end
function GearFxFan.Off(event: any)
	Fx.stop(key(event.at))
end

-- A monster in the wind ------------------------------------------------------------------------------------------------------------------------

type Gust = { till: number, much: number, face: Vector3, lean: number, cast: Fx.Cast }
local gusts: { [Model]: Gust } = {}
function GearFxFan.Push(event: any)
	local body = event.body :: Model?
	local root = body and body.Parent and (body.PrimaryPart or body:FindFirstChildWhichIsA("BasePart")) :: BasePart?
	if not body or not root or Fx.far(event.at) then
		return
	end
	local calm = Fx.calm()
	local gust = gusts[body]
	local foot = root.Position - UP * (root.Size.Y / 2 - 0.3)
	if not gust then
		local new: Gust = { till = 0, much = 0, face = event.face, lean = 0, cast = nil :: any }
		new.cast = Fx.start(`Blown {Fx.id(body)}`, event.when, 1, function(t, dt)
			if not body.Parent then
				Fx.stop(new.cast.name)
				return
			end
			local blown = workspace:GetServerTimeNow() < new.till
			new.lean += ((if blown then new.much else 0) - new.lean) * (1 - math.exp(-(if blown then 8 else 13) * dt))
			if Fx.get(`Stuck {Fx.id(body)}`) then -- glue has it, and pulls harder
				return
			end
			local flutter = if calm then 0 else 0.05 * math.sin(t * 31) + 0.035 * math.sin(t * 19 + 1)
			local axis, side = UP:Cross(new.face), new.face
			Fx.Tugs[body] = CFrame.fromAxisAngle(axis.Unit, new.lean * (0.42 + flutter)) * CFrame.fromAxisAngle(side, new.lean * flutter * 0.9)
		end)
		gusts[body] = new
		gust = new
		table.insert(new.cast.undo, function()
			gusts[body] = nil
			Fx.Tugs[body] = nil
		end)
	end
	gust.till, gust.much, gust.face = event.when + 0.6, event.much, event.face
	gust.cast.ends = event.when - gust.cast.when + 1.1
	if not calm then -- its heels dig into the floor
		local wide = math.clamp(root.Size.X / 2, 0.6, 5)
		Fx.throw(Fx.spot(gust.cast, lying(foot + (event.face :: Vector3) * wide * 0.5, UP, event.face)), "PaperPuff", 3, { Color = Color3.fromHex("CDB68C"), EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(30, 12), Speed = N(7, 14), Lifetime = N(0.3, 0.55), Size = Fx.swell(0.3, 0.9 * wide ^ 0.5, 1.4 * wide ^ 0.5, 0.2), Transparency = Fx.fade(0.2, 0.4) })
	end
end

return GearFxFan
