--!strict
-- The stone colossus: what trickles off it when it gets up, the birds that leave first, the shine of its eyes, the dent under each foot, the
-- boulders with their furrows, a long breath when it sits down, and what it does for somebody who scratches it. Calm and heavy, never loud.
-- The story and its times are in vfx/HugeColossus/BRIEF.md. HugeBodies/Colossus says what it does, the server decides everything else.
local Client = script.Parent
local GearFx = require(Client:WaitForChild("GearFx"))
local Huge = require(game:GetService("ReplicatedStorage"):WaitForChild("Run"):WaitForChild("Huge"))
local HugeFx = require(Client:WaitForChild("HugeFx"))

local HugeFxColossus = {}

local V, N, NEW, TURN, S, K = Vector3.new, NumberRange.new, CFrame.new, CFrame.Angles, NumberSequence.new, NumberSequenceKeypoint.new
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local span, soft, out, over, roll = GearFx.span, GearFx.soft, GearFx.out, GearFx.over, GearFx.roll
local hex = Color3.fromHex
local MOSS, MOSS2, MINT, BIRD, SNORE = hex("8FA83C"), hex("6F8A30"), hex("8DF5CF"), hex("85727E"), hex("DDE8B4")
local WHITE, PINK = hex("FFFFFF"), hex("FF9DBE")

local CREAM = hex("FFF3DC")
local function name(now: any, what: string): string
	return `HugeColossus{now.part:GetAttribute("Index") or 0}{what}`
end

-- The ground here, with a softer and lighter dust than where something bursts.
local function ground(at: Vector3): HugeFx.Soil
	local soil = HugeFx.soil(at)
	soil.dust = soil.dust:Lerp(CREAM, 0.5)
	return soil
end

-- Scraps of moss that float down.
local function moss(cast: GearFx.Cast, at: CFrame, count: number, size: number, speed: number, wide: number, life: number)
	if not GearFx.far(at.Position) then
		GearFx.throw(GearFx.spot(cast, at), "HugeMoss", count, {
			EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(wide, wide), Speed = N(speed * 0.4, speed), Drag = 1.1, Acceleration = UP * -17, Lifetime = N(life * 0.7, life), Rotation = N(-25, 25), RotSpeed = N(-40, 40),
			Size = S({ K(0, size, size * 0.45), K(0.88, size, size * 0.45), K(1, 0) }), Color = ColorSequence.new(MOSS, MOSS2), LightInfluence = 0.75,
		})
	end
end

-- It wakes ------------------------------------------------------------------------------------------------------------------------------------------

local TRICKLES = { -- from which joint, where on it, how far out it lands, when, how wide
	{ "ArmL", V(6.6, 1.5, 2), V(2.5, 0, 1), 0.3, 10 }, { "Head", V(-3, -5, 6.5), V(0, 0, 3), 0.75, 8 }, { "ArmR", V(-6.6, 1, 2), V(-2.5, 0, 1), 0.5, 11 }, { "Body", V(9, 11, 10.5), V(1, 0, 4), 1.05, 8 },
}
local TREES = { V(-9, 24, -7), V(9, 23, -7), V(-9, 21, -8) } -- where its birds sit

function HugeFxColossus.wake(now: any)
	if not GearFx.on() or not HugeFx.seen(now.at) then
		return
	end
	local at, scale = HugeFx.level(now.at), now.scale
	local cast: GearFx.Cast
	local soil = ground(at + V(0, 0, Huge.Stone.half * scale + 5))
	local pours, hole, torn
	local pattered = {} :: { number }
	cast = GearFx.start(name(now, "Wake"), workspace:GetServerTimeNow(), 6.5, function(t)
		local joints = now.rig.joints
		if not pours then
			pours = {}
			for i = 1, HugeFx.some(#TRICKLES) do
				pours[i], pattered[i] = HugeFx.pour(cast, soil, TRICKLES[i][5] * scale), 0
			end
			hole, torn = HugeFx.hole(cast, at)
		end
		GearFx.beat(cast, t, 0, "Birds", function()
			local camera = workspace.CurrentCamera
			local count = if GearFx.calm() then 3 else 6
			for i = 1, count do
				local a, b = roll(cast.seed, i), roll(cast.seed, i + 12)
				local turn = (i + a * 0.5) / count * math.pi * 2
				local way = V(math.sin(turn), 0.75 + 0.5 * b, math.cos(turn)).Unit
				local from = joints.Body.frame * (TREES[(i - 1) % #TREES + 1] * scale)
				local right = camera ~= nil and camera.CFrame.RightVector:Dot(way) > 0
				GearFx.throw(GearFx.spot(cast, CFrame.lookAlong(from, way)), if right then "HugeBird" else "HugeBirdL", 1, {
					EmissionDirection = Enum.NormalId.Front, Speed = N(17 + 9 * b), Drag = 0.25, Acceleration = UP * 2, Lifetime = N(2.8 + 0.8 * a), Rotation = N(if right then -14 else 14), RotSpeed = N(0),
					Size = S({ K(0, 0), K(0.06, 6.2 * scale), K(0.8, 5.6 * scale), K(1, 0) }), Color = ColorSequence.new(BIRD), LightInfluence = 0.7,
				})
			end
		end)
		for i, pour in pours do
			local row = TRICKLES[i]
			local late = row[4]
			local top = (joints[row[1]].frame * NEW(row[2] * scale)).Position
			local floor = at.Y + 0.2
			local falls = out(span(t, late, late + 0.55), 2)
			local foot = V(top.X, 0, top.Z) + joints.Body.frame:VectorToWorldSpace(row[3] * scale) * FLAT
			local share = span(t, late, late + 0.2) * (1 - span(t, late + 1.3, late + 2.6))
			HugeFx.run(pour, top, top:Lerp(V(foot.X, floor, foot.Z), falls), if top.Y - floor > 3 then share else 0)
			if share > 0.2 and falls > 0.9 and t > pattered[i] then
				pattered[i] = t + 0.3
				HugeFx.crumbs(cast, soil, NEW(foot.X, floor + 0.5, foot.Z), 2, 1 * scale, 15, 50, 0.7)
			end
			GearFx.beat(cast, t, late, "Moss" .. i, function()
				moss(cast, NEW(top + UP), 2, 2.9 * scale, 4, 60, 2.4)
			end)
			GearFx.beat(cast, t, late + 0.8, "Patter" .. i, function()
				HugeFx.dust(cast, soil, V(foot.X, floor, foot.Z), 1.5 * scale, 3, 3 * scale, 4)
			end)
		end
		-- where it sat all those years
		local size = Huge.Stone.half * 2.5 * scale
		hole.Size, torn.Transparency = V(size, 0.05, size), if t < 2.4 then 1 else math.max(1 - soft(span(t, 2.4, 3.2)), soft(span(t, 5, 6.3)))
	end)
end

-- Its eyes --------------------------------------------------------------------------------------------------------------------------------------------

local EYES = { V(3.1, 3.3, 6.1), V(-3.1, 3.3, 6.1) } -- from the joint of its head
type Eyes = { cast: GearFx.Cast, beams: { { beam: Beam, a: Attachment, b: Attachment } }, light: PointLight, spot: Attachment }

-- Every frame: they shine as far as its lids are open.
function HugeFxColossus.eyes(now: any)
	local own = now.own.eyes :: Eyes?
	local open = math.clamp(1 - now.shut, 0, 1)
	if open < 0.02 and now.look > 0.45 or not HugeFx.seen(now.at) then
		if own then
			GearFx.stop(name(now, "Eyes"))
			now.own.eyes = nil
		end
		return
	end
	if not own or own.cast.gone then
		if not GearFx.on() then
			return
		end
		local cast = GearFx.start(name(now, "Eyes"), workspace:GetServerTimeNow(), 1e6, function() end)
		local beams = {}
		for i = 1, 2 do
			local a, b = GearFx.spot(cast, CFrame.identity), GearFx.spot(cast, CFrame.identity)
			beams[i] = { a = a, b = b, beam = GearFx.beam(cast, "HugeShine", a, b, { Segments = 1, LightInfluence = 0, LightEmission = 0.35, Color = ColorSequence.new(MINT), ZOffset = 0.5 }) }
		end
		local spot, light = GearFx.spot(cast, CFrame.identity), GearFx.light(cast, MINT, 26 * now.scale)
		light.Parent = spot
		own = { cast = cast, beams = beams, light = light, spot = spot }
		now.own.eyes = own
	end
	local eyes = own :: Eyes
	local head, camera = now.rig.joints.Head.frame, workspace.CurrentCamera
	local size = 5.6 * now.scale * (0.35 + 0.65 * open) * (1 + 0.04 * math.sin(now.clock * 2.1))
	local facing = camera and head.LookVector:Dot((camera.CFrame.Position - head.Position).Unit) < -0.1 -- a model looks along +Z, and nobody sees them from behind
	for i, one in eyes.beams do
		local at = (head * NEW(EYES[i] * now.scale)).Position
		one.a.WorldCFrame, one.b.WorldCFrame = NEW(at + UP * size / 2), NEW(at - UP * size / 2)
		one.beam.Width0, one.beam.Width1, one.beam.Enabled = size, size, facing and open > 0.05
		one.beam.Transparency = S(1 - 0.85 * open)
	end
	eyes.spot.WorldCFrame = head * NEW(0, 2.5 * now.scale, 9 * now.scale)
	eyes.light.Brightness, eyes.light.Enabled = 0.55 * open, open > 0.05
end

-- It walks --------------------------------------------------------------------------------------------------------------------------------------------

-- One foot is down. which: 1 or 2.
function HugeFxColossus.step(now: any, which: number, at: Vector3)
	if not GearFx.on() or not HugeFx.seen(at) then
		return
	end
	local scale, calm, wide = now.scale, GearFx.calm(), Huge.Stone.foot * now.scale
	local cast: GearFx.Cast
	local soil, low = ground(at), HugeFx.level(at)
	local middle = NEW(low) * TURN(0, now.yaw, 0)
	local collar, clods, dent
	cast = GearFx.start(name(now, "Step" .. which), workspace:GetServerTimeNow(), 4.2, function(t)
		if not collar then
			collar = HugeFx.plates(cast, soil, 8, wide * 1.02)
			for _, one in collar do -- low and thick: it swells, it does not burst
				one.lean *= 0.55
			end
			clods = HugeFx.clods(cast, soil, 5, low + UP, wide * 1.05, 9, 25 * scale, 2 * scale)
			local plate, picture = HugeFx.hole(cast, low)
			dent = { plate = plate, picture = picture }
			HugeFx.dust(cast, soil, low, wide * 1.25, 14, 8 * scale, 17)
			HugeFx.crumbs(cast, soil, NEW(low + UP), 7, 0.9 * scale, 24, 75, 1)
			moss(cast, now.rig.joints.Body.frame * NEW(0, 9 * scale, 12 * scale), 2, 2.5 * scale, 3, 80, 3)
		end
		local size = wide * 2.9 * (if calm then 1 else over(math.min(1, t / 0.18), 0.7))
		dent.plate.Size, dent.picture.Transparency = V(size, 0.05, size), soft(span(t, 3, 4.1))
		HugeFx.open(collar, middle, function(one)
			local rise = if calm then soft(t / 0.35) else over(span(t, one.late * 0.05, 0.18 + one.late * 0.05), 1)
			return 0.68 * rise - soft(span(t, 2.3 + one.back * 0.7, 3.5 + one.back * 0.6)) * 1.6
		end)
		HugeFx.fly(clods, t)
	end)
end

-- Its boulders ----------------------------------------------------------------------------------------------------------------------------------------------

local function ready(what: string): BasePart?
	local set = game:GetService("ReplicatedStorage"):FindFirstChild("CreaturePieces")
	local found = set and set:FindFirstChild(what)
	return if found and found:IsA("BasePart") then found else nil
end
-- The boulder itself, so wide. It is part of the danger and no effect, so it is there with any settings. Nothing when its model is not loaded.
function HugeFxColossus.boulder(wide: number): BasePart?
	local model = ready("CyclopsRock")
	if not model then
		return nil
	end
	local part = model:Clone() :: BasePart
	part.Size = model.Size * (wide / ((model.Size.X + model.Size.Y + model.Size.Z) / 3))
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, true
	return part
end

-- From the moment it comes loose. path: points on the ground along its way, evenly. Gives the name of the cast.
local count = 0
function HugeFxColossus.roll(now: any, path: { Vector3 }, lands: number, lasts: number, radius: number): string
	count += 1
	local id = name(now, `Roll{count}`)
	if not GearFx.on() or not (HugeFx.seen(path[1]) or HugeFx.seen(path[#path])) then
		return id
	end
	local calm = GearFx.calm()
	local cast: GearFx.Cast
	local soil = ground(path[1])
	local trail, bits
	local first, last = path[1], path[#path]
	local way = ((last - first) * FLAT).Unit
	local side = UP:Cross(way)
	local puffed = 0
	cast = GearFx.start(id, lands, lasts + 3.6, function(t)
		GearFx.beat(cast, t, -1.5, "Loose", function()
			moss(cast, now.rig.joints.Body.frame * NEW(0, 15 * now.scale, 6 * now.scale), 3, 2.6 * now.scale, 6, 60, 2.6)
		end)
		if t < 0 then
			return
		end
		if not trail then
			trail = {}
			for i = 1, #path - 1 do -- earth that was turned over, and what was pushed aside, left and right in turn
				local a, b = roll(cast.seed, i), roll(cast.seed, i + 40)
				local from, to = path[i], path[i + 1]
				local long = (to - from).Magnitude
				local deep = GearFx.part(cast, "Furrow", V(radius * (0.95 + 0.25 * a), 0.1, long * 1.12), soil.dark:Lerp(hex("2A1A12"), 0.34 + 0.16 * (i % 2)), soil.loose)
				deep.CFrame = CFrame.lookAt((from + to) / 2 + UP * (0.06 + 0.01 * (i % 2)) + side * (b - 0.5) * 0.5, to + UP * 0.06 + side * (b - 0.5) * 0.5)
				local hand = if i % 2 == 0 then 1 else -1
				local heap = GearFx.part(cast, "Heap", V(long * (0.45 + 0.35 * a), radius * (0.24 + 0.16 * b), radius * 0.55), if i % 3 == 0 then soil.top else soil.mid, if i % 3 == 0 then soil.material else soil.loose, "WedgePart")
				heap.CastShadow = true
				table.insert(trail, { deep = deep, heap = heap, size = heap.Size, at = CFrame.lookAlong((from + to) / 2 + side * hand * radius * 0.72, side * hand) * TURN(0, (a - 0.5) * 0.5, 0), from = (i - 1) / (#path - 1) })
			end
			HugeFx.dust(cast, soil, first, radius * 0.9, 7, 5, 11)
			HugeFx.crumbs(cast, soil, NEW(first + UP), 6, 1, 26, 60, 1)
		end
		local done = math.clamp(t / lasts, 0, 1)
		local sinks = soft(span(t, lasts + 1.8, lasts + 3.4))
		for _, one in trail do
			local there = done > one.from + 0.5 / #trail
			local rise = if there then out(span(t, (one.from + 0.5 / #trail) * lasts, (one.from + 0.5 / #trail) * lasts + 0.15), 2) else 0
			one.deep.Transparency, one.heap.Transparency = if there then sinks else 1, if there and sinks < 1 then 0 else 1
			one.heap.CFrame = one.at * NEW(0, one.size.Y * (rise * 0.95 - 0.5 - sinks * 1.1), 0)
		end
		if done < 1 and t > puffed then -- it throws some of it up whenever it touches the ground
			puffed = t + 0.24
			local spot = first:Lerp(last, done)
			spot = HugeFx.level(spot)
			HugeFx.crumbs(cast, soil, CFrame.lookAlong(spot + UP * 0.6, way), 3, 0.9, 24, 55, 0.9)
			if not calm then
				HugeFx.dust(cast, soil, spot - way * radius * 0.6, radius * 0.5, 2, 3.4, 5)
			end
		end
		if t >= lasts then
			if not bits then -- three pieces with a light side
				bits = {}
				for i, row in { { "BitA", 1.25 }, { "BitB", 1.3 }, { "BitC", 1.35 }, { "BitC", 0.8 } } do
					local model = ready("CyclopsRock" .. row[1] :: string)
					local part = if model then model:Clone() :: BasePart else GearFx.part(cast, "Bit", V(4, 3, 3.4) * (if i == 4 then 0.5 else 1), hex("A09DA0"), Enum.Material.SmoothPlastic, if i % 2 == 0 then "WedgePart" else "CornerWedgePart")
					if model then
						part.Size *= (row[2] :: number) * radius / 4.5
						part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow, part.Parent = true, false, false, false, true, cast.folder
					end
					local hand = ({ -1, 1, 0.15, -0.5 })[i]
					local move = side * hand * 9 + way * ({ 5, 4, 10, 13 })[i] + UP * ({ 11, 13, 18, 20 })[i]
					table.insert(bits, HugeFx.clod(cast, part, last + side * hand * radius * 0.4 + UP * radius * 0.6, move, HugeFx.level(last + move * FLAT * 0.6).Y, 1.3, i))
				end
				HugeFx.dust(cast, soil, last, radius * 0.9, 7, 5.4, 9)
				HugeFx.crumbs(cast, soil, NEW(last + UP), 8, 1, 30, 65, 1)
				moss(cast, NEW(last + UP * 3), 2, 2.4, 14, 60, 1.6)
			end
			HugeFx.fly(bits, t - lasts)
		end
	end)
	return id
end

-- It sits down ----------------------------------------------------------------------------------------------------------------------------------------

-- lands: when its weight is on the ground. small: only a hand, or a knee against a wall.
function HugeFxColossus.sit(now: any, at: Vector3, lands: number, radius: number, small: boolean)
	if not GearFx.on() or not HugeFx.seen(at) then
		return
	end
	local scale = now.scale
	local cast: GearFx.Cast
	local soil, low = ground(at + V(0, 0, radius + 3)), HugeFx.level(at)
	cast = GearFx.start(name(now, "Sit"), lands, 5, function(t)
		GearFx.beat(cast, t, 0, "Breath", function()
			HugeFx.dust(cast, soil, low, radius * 1.1, if small then 8 else 18, (if small then 5 else 9) * scale, if small then 12 else 24)
			HugeFx.crumbs(cast, soil, NEW(low + UP), 8, 0.9 * scale, 26, 80, 1)
			local top = now.rig.joints.Body.frame
			for i = 1, if small then 1 else 4 do -- everything that was up in the air comes down after it
				moss(cast, top * TURN(0, i * 1.57 + 0.5, 0) * NEW(0, 18 * scale, 13 * scale), if small then 2 else 4, 2.7 * scale, 15, 55, 4)
			end
		end)
		if not small then
			GearFx.beat(cast, t, 0.55, "Second", function() -- it lets the rest of it out
				HugeFx.dust(cast, soil, low, radius * 1.3, 10, 7 * scale, 12)
			end)
		end
	end)
end

-- It likes you -------------------------------------------------------------------------------------------------------------------------------------------

local FLOWERS = { -- on the grass of the camp: in front of the bench, and at both of its ends. From the joint of its body, and how big
	{ V(-3.4, 16, -5.8), 2.1 }, { V(3.6, 16, -6.3), 1.9 }, { V(8, 16, -1.2), 2.5 }, { V(-7.7, 16, -1.4), 2.3 }, { V(0.3, 16, -7.8), 2.2 }, { V(9.6, 16, 1.4), 2 }, { V(-1.9, 16, -9.1), 1.6 }, { V(2.2, 16, -9), 1.8 }, { V(-7.4, 16, 4.6), 2.4 },
}
local LASTS = 40

-- Somebody scratched it. Three more flowers.
function HugeFxColossus.scratch(now: any)
	if not GearFx.on() or not HugeFx.seen(now.at) then
		return
	end
	local own = now.own
	if own.garden and not own.garden.cast.gone then
		own.garden.more()
		return
	end
	local cast: GearFx.Cast
	local flowers = {} :: { { part: BasePart, picture: Decal, at: CFrame, size: number, born: number } }
	local scale = now.scale
	local wilts: number?
	cast = GearFx.start(name(now, "Garden"), workspace:GetServerTimeNow(), 1e6, function(t)
		if #flowers > 0 and not wilts and (t > flowers[#flowers].born + LASTS or now.mode == "Wake" or now.mode == "Away") then
			wilts = t
		end
		local body, calm = now.rig.joints.Body.frame, GearFx.calm()
		for i, one in flowers do
			local age = t - one.born
			local open = (if calm then soft(age / 0.35) else over(span(age, 0, 0.35), 1.8)) * (if wilts then 1 - soft(span(t, wilts + i * 0.05, wilts + i * 0.05 + 0.5)) else 1)
			local size = math.max(0.05, one.size * open)
			one.part.Size, one.picture.Transparency = V(size, 0.05, size), if open < 0.03 then 1 else 0
			one.part.CFrame = body * one.at * TURN(0.03 * math.sin(now.clock * 1.3 + i), 0, 0)
		end
		if wilts and t > wilts + 1.2 then
			GearFx.stop(name(now, "Garden"))
		end
	end)
	own.garden = {
		cast = cast,
		more = function()
			local t = workspace:GetServerTimeNow() - cast.when
			if wilts then
				return
			end
			for i = 1, 3 do
				local which = #flowers + 1
				local row = FLOWERS[which]
				if not row then
					return
				end
				local part = GearFx.part(cast, "Flower", V(0.1, 0.05, 0.1), WHITE)
				part.Transparency = 1
				local place = (row[1] :: Vector3) * scale
				local toward = math.atan2(-place.X, -1.6 * scale - place.Z) -- its face leans towards whoever sits on the bench
				table.insert(flowers, { part = part, picture = GearFx.picture(part, "HugeFlower", Enum.NormalId.Top, if which % 2 == 0 then PINK else WHITE), at = NEW(place + UP * 0.55 * scale) * TURN(0, toward, 0) * TURN(0.6, roll(cast.seed, which) * 6, 0), size = (row[2] :: number) * scale, born = t + (i - 1) * 0.12 })
			end
		end,
	}
	own.garden.more()
end

-- It sleeps --------------------------------------------------------------------------------------------------------------------------------------------------

local FLIES = { V(-5, 19, -3), V(6, 20, 3), V(0, 22, 8), V(-11, 17, 6), V(12, 17, -3) } -- over the camp, and never in front of a face on the bench
-- Every frame while it sleeps.
function HugeFxColossus.sleep(now: any)
	if not HugeFx.seen(now.at) then
		return
	end
	local own = now.own.sleep
	if not own or own.cast.gone then
		if not GearFx.on() then
			return
		end
		local cast = GearFx.start(name(now, "Sleep"), workspace:GetServerTimeNow(), 1e6, function() end)
		own = { cast = cast, flies = {}, beard = GearFx.spot(cast, CFrame.identity), breathAt = now.clock + 1.2, flyAt = 0, which = 0 }
		now.own.sleep = own
	end
	if now.clock >= own.flyAt then
		own.flyAt, own.which = now.clock + 0.55, own.which + 1
		local i = (own.which - 1) % #FLIES + 1
		local place = now.rig.joints.Body.frame * (FLIES[i] * now.scale)
		if not GearFx.far(place) then
			local spot = own.flies[i]
			if not spot then
				spot = GearFx.spot(own.cast, NEW(place))
				own.flies[i] = spot
				GearFx.emitter(spot, "HugeFly", {
					SpreadAngle = Vector2.new(180, 180), Speed = N(1, 3.2), Drag = 0.2, Acceleration = UP * 0.25, Lifetime = N(4.5, 6), Rotation = N(-20, 20), RotSpeed = N(-12, 12), LightInfluence = 0, LightEmission = 0.35,
					Size = S({ K(0, 0), K(0.1, 1.5, 0.3), K(0.9, 1.5, 0.3), K(1, 0) }), Transparency = S({ K(0, 0), K(0.28, 0), K(0.36, 0.65), K(0.44, 0), K(0.68, 0), K(0.76, 0.65), K(0.84, 0), K(1, 0) }), -- it blinks slowly
				})
			end
			if not GearFx.calm() or own.which % 2 == 0 then
				(spot:FindFirstChildOfClass("ParticleEmitter") :: ParticleEmitter):Emit(1)
			end
		end
	end
	if now.clock >= own.breathAt then -- out of its beard, as slowly as it breathes
		own.breathAt = now.clock + 2 * math.pi
		own.beard.WorldCFrame = CFrame.lookAlong((now.rig.joints.Head.frame * NEW(-1.2 * now.scale, -1.5 * now.scale, 9.5 * now.scale)).Position, now.rig.joints.Body.frame:VectorToWorldSpace(V(-0.5, 0.3, 1).Unit))
		local cloud = own.beard:FindFirstChildOfClass("ParticleEmitter") or GearFx.emitter(own.beard, "HugeCloud", {
			EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(4, 4), Speed = N(4, 5), Drag = 0.5, Acceleration = UP * 0.8, Lifetime = N(3.2, 3.6), Rotation = N(-15, 15), RotSpeed = N(-9, 9), LightInfluence = 0.6,
			Size = S({ K(0, 1 * now.scale), K(0.35, 5 * now.scale), K(0.75, 6 * now.scale), K(1, 0) }), Color = ColorSequence.new(SNORE),
		})
		if not GearFx.far(own.beard.WorldCFrame.Position) then
			cloud:Emit(1)
		end
	end
end
-- It stirs, and they go out on their own.
function HugeFxColossus.awake(now: any)
	local own = now.own.sleep
	if own then
		now.own.sleep = nil
		local id, cast = name(now, "Sleep"), own.cast
		task.delay(6, function()
			if not cast.gone and not now.own.sleep then
				GearFx.stop(id)
			end
		end)
	end
end

function HugeFxColossus.gone(now: any)
	for _, what in { "Wake", "Eyes", "Step1", "Step2", "Sit", "Garden", "Sleep" } do
		GearFx.stop(name(now, what))
	end
	now.own.eyes, now.own.garden, now.own.sleep = nil, nil, nil
end

return HugeFxColossus
