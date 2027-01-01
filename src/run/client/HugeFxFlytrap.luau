--!strict
-- The hungry plant: the seam that runs over the floor before a vine comes up, the slabs it lifts, the whip, the bite and its burp, the cracks
-- round a house it squeezes, and the pollen that says what mood it is in. The story and its times are in vfx/HugePlant/BRIEF.md.
-- HugeBodies/Flytrap says what it does, the server decides everything else. A vine that lies still costs nothing here.
local Client = script.Parent
local GearFx = require(Client:WaitForChild("GearFx"))
local HugeFx = require(Client:WaitForChild("HugeFx"))

local HugeFxFlytrap = {}

local V, N, NEW, TURN, S, K = Vector3.new, NumberRange.new, CFrame.new, CFrame.Angles, NumberSequence.new, NumberSequenceKeypoint.new
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local span, soft, out, over, roll = GearFx.span, GearFx.soft, GearFx.out, GearFx.over, GearFx.roll
local hex = Color3.fromHex
local LEAF, LEAF2, VIOLET, VIOLET2, CREAM, NECTAR, LILAC = hex("9CCB45"), hex("6E9E34"), hex("C77BE8"), hex("9A4FC4"), hex("FFF3DC"), hex("F7B93A"), hex("CDB7E6")

local function name(now: any, what: string): string
	return `HugePlant{now.part:GetAttribute("Index") or 0}{what}`
end
local function near(at: Vector3): boolean
	return GearFx.on() and not GearFx.far(at)
end

-- Its own leaves, or petals of its flowers. They fly fast, the air stops them, and they sail down.
local function flakes(cast: GearFx.Cast, at: CFrame, count: number, petals: boolean, speed: number, wide: number, life: number, size: number)
	if not GearFx.far(at.Position) then
		GearFx.throw(GearFx.spot(cast, at), "HugePetal", count, {
			EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(wide, wide), Speed = N(speed * 0.4, speed), Drag = 2.1, Acceleration = UP * -9 + V(1.2, 0, 0.7), Lifetime = N(life * 0.65, life), Rotation = N(0, 360), RotSpeed = N(-110, 110),
			Size = S({ K(0, size, size * 0.3), K(0.86, size, size * 0.3), K(1, 0) }), Color = if petals then ColorSequence.new(VIOLET, VIOLET2) else ColorSequence.new(LEAF, LEAF2), LightInfluence = 0.55,
		})
	end
end
-- slow: it hangs in the air like snow, which means that the plant sleeps. Or a pop, when a flower opens its eyes.
local function pollen(spot: Attachment, count: number, slow: boolean, size: number)
	local item = spot:FindFirstChild("HugePollen") :: ParticleEmitter? or GearFx.emitter(spot, "HugePollen", if slow
		then { SpreadAngle = Vector2.new(70, 70), Speed = N(3, 9), Drag = 1.1, Acceleration = UP * -0.55 + V(0.25, 0, 0.1), Lifetime = N(5.5, 8), RotSpeed = N(0), LightInfluence = 0.15, Size = S({ K(0, 0), K(0.08, size, size * 0.4), K(0.85, size, size * 0.4), K(1, 0) }) }
		else { SpreadAngle = Vector2.new(75, 75), Speed = N(6, 13), Drag = 2.6, Acceleration = UP * -3, Lifetime = N(0.8, 1.3), RotSpeed = N(0), LightInfluence = 0.15, Size = S({ K(0, size * 0.3), K(0.15, size, size * 0.35), K(0.7, size * 0.9, size * 0.3), K(1, 0) }) })
	item:Emit(GearFx.few(count))
end

-- A vine comes up --------------------------------------------------------------------------------------------------------------------------------------

local RUN = 1.3 -- seconds the seam needs to get there

-- lands: the moment of the break. The piece lies there 1.5 s later.
function HugeFxFlytrap.sprout(now: any, id: number, from: Vector3, to: Vector3, lands: number)
	if not near(to) or workspace:GetServerTimeNow() > lands + 1 then
		return
	end
	local calm, scale = GearFx.calm(), now.scale
	local cast: GearFx.Cast
	local soil, low = HugeFx.soil(to + V(0, 0, 3)), HugeFx.level(to)
	local way = (to - from) * FLAT
	local long = way.Magnitude
	way = if long > 1 then way.Unit else Vector3.zAxis
	local side = UP:Cross(way)
	local middle = CFrame.fromMatrix(low, side, UP)
	local seam, back, plates, waves, clods
	local hopped = -9
	cast = GearFx.start(name(now, "Sprout" .. id), lands, 4, function(t)
		if not seam then
			seam, back = {}, {}
			local pieces = math.clamp(math.ceil(long / 3.4), 3, 7)
			local last = HugeFx.level(from)
			for i = 1, pieces do -- bends left and right, and never the same way
				local off = if i == pieces then 0 else (if i % 2 == 0 then 1 else -1) * (0.7 + 1.1 * roll(cast.seed, i + 7))
				local here = HugeFx.level(from + way * (long * i / pieces) + side * off)
				table.insert(seam, { part = GearFx.part(cast, "Crack", Vector3.one * 0.1, soil.dark:Lerp(hex("1E120E"), 0.72)), from = last, to = here, begins = (i - 1) / pieces, share = 1 / pieces })
				last = here
			end
		end
		local run = if t < 0 then math.clamp((t + RUN + 0.15) / RUN, 0, 1) ^ 0.85 else 1
		local clear = soft(span(t, 2.4, 3.3))
		for _, one in seam do
			local share = math.clamp((run - one.begins) / one.share, 0, 1)
			local part, reach = one.part, (one.to - one.from) * share
			if share > 0.03 and clear < 1 then
				part.Size, part.Transparency = V(0.5 + 0.5 * share, 0.3, reach.Magnitude + 0.4), clear
				part.CFrame = CFrame.lookAt(one.from + reach / 2 - UP * 0.03, one.from + reach)
			else
				part.Transparency = 1
			end
		end
		if t < -0.1 and t > hopped and run > 0.03 then -- what lies on it hops as it passes underneath
			hopped = t + 0.22
			HugeFx.crumbs(cast, soil, NEW(HugeFx.level(from:Lerp(to, run)) + UP * 0.4), 2, 0.7, 13, 45, 0.7)
		end
		if t < 0 then
			return
		end
		if not plates then
			plates = HugeFx.plates(cast, soil, 6, 3.1 * scale)
			waves = {}
			for i, row in { { 2.3, 6, 8, 5.4, 0, 0.3 }, { -1.9, 5, 6.5, 4.8, 0.04, 0.26 } } do -- thrown out behind its tip
				waves[i] = HugeFx.jet(cast, soil, row[1], 2.2 * scale, row[2], row[3], row[4], row[5], row[6])
			end
			clods = HugeFx.clods(cast, soil, 4, low + UP, 2, 11, 24, 1.1)
			for i = 1, HugeFx.some(if calm then 3 else 5) do -- its back pushes the floor up left and right, one after the other
				local hand, share = if i % 2 == 0 then 1 else -1, 1 - (i - 0.3) / 5.4
				local a = roll(cast.seed, i + 20)
				local size = V(2.6 + 1.4 * a, 1.1 + 0.5 * a, 2 + 0.8 * roll(cast.seed, i + 30))
				local part = GearFx.part(cast, "Lift", size, soil.top, soil.material, "WedgePart")
				part.CastShadow = true
				local at = HugeFx.level(from + way * long * share + side * hand * 1.7)
				table.insert(back, { part = part, size = size, at = CFrame.fromMatrix(at, way * hand, UP) * TURN(0, (a - 0.5) * 0.7, 0), late = 0.12 + i * 0.17 })
			end
		end
		GearFx.beat(cast, t, 0, "Up", function()
			HugeFx.dust(cast, soil, low, 4.4 * scale, 6, 3.6, 9)
			HugeFx.crumbs(cast, soil, NEW(low + UP), 7, 0.8, 32, 40, 1.1)
			flakes(cast, NEW(low + UP * 2), 5, false, 30, 40, 1.9, 1.9)
		end)
		HugeFx.open(plates, middle, function(one)
			return 0.9 * HugeFx.settle(t, one, 2.1, calm)
		end)
		for _, wave in waves do
			HugeFx.spout(wave, middle, t)
		end
		HugeFx.fly(clods, t)
		for i, one in back do
			local age = t - one.late
			local high = if calm then soft(age / 0.3) else over(span(age, 0, 0.2), 1.6)
			high -= soft(span(age, 0.9, 1.7)) * 1.5
			one.part.CFrame = one.at * NEW(0, one.size.Y * (high * 0.9 - 0.56), 0)
			GearFx.beat(cast, age, 0, "Lift" .. i, function()
				if i % 2 == 1 then
					HugeFx.crumbs(cast, soil, NEW(one.at.Position + UP), 2, 0.7, 16, 50, 0.8)
				end
			end)
		end
	end)
end

-- It comes through the wall of a building. way: into the room.
function HugeFxFlytrap.wall(now: any, at: Vector3, way: Vector3, lands: number)
	if not GearFx.on() or not HugeFx.seen(at) or workspace:GetServerTimeNow() > lands + 1 then
		return
	end
	local cast: GearFx.Cast
	local soil = HugeFx.soil(at + way * 4)
	local clods
	cast = GearFx.start(name(now, "Wall"), lands, 4.5, function(t)
		for i, when in { -1.5, -0.9, -0.4 } do -- it knocks
			GearFx.beat(cast, t, when, "Knock" .. i, function()
				HugeFx.crumbs(cast, soil, CFrame.lookAlong(at + way * 1.5 + UP * 7, UP, way), 3 + i, 0.8, 10, 50, 1)
			end)
		end
		if t < 0 then
			return
		end
		if not clods then
			clods = HugeFx.clods(cast, soil, 7, at + way * 2 + UP * 4, 2.5, 9, 20, 2.2, way * 15)
			HugeFx.dust(cast, soil, at + way * 4, 5, 8, 5, 12)
			flakes(cast, CFrame.lookAlong(at + way * 2 + UP * 6, UP, way) * TURN(-0.9, 0, 0), 7, false, 36, 35, 2.2, 2)
		end
		HugeFx.fly(clods, t)
	end)
end

-- It lets go of the ground and goes back in.
function HugeFxFlytrap.wilt(now: any, id: number, tip: Vector3)
	if not near(tip) then
		return
	end
	local cast: GearFx.Cast
	local soil = HugeFx.soil(tip + V(0, 0, 3))
	cast = GearFx.start(name(now, "Wilt" .. id), workspace:GetServerTimeNow(), 2.2, function(t)
		GearFx.beat(cast, t, 0, "Wilt", function()
			flakes(cast, NEW(tip + UP * 2), 2, false, 7, 70, 1.8, 1.7)
			HugeFx.dust(cast, soil, tip, 1.5, 2, 2.4, 4)
		end)
	end)
end

-- Its flowers ------------------------------------------------------------------------------------------------------------------------------------------

-- One opens its eyes, or somebody closed it with their own hands. That is meant to be quiet.
function HugeFxFlytrap.flower(now: any, id: number, at: Vector3, awake: boolean)
	if not near(at) then
		return
	end
	local cast: GearFx.Cast
	cast = GearFx.start(name(now, "Flower" .. id), workspace:GetServerTimeNow(), 2.4, function(t)
		GearFx.beat(cast, t, 0, "Flower", function()
			if awake then
				pollen(GearFx.spot(cast, NEW(at)), 8, false, 1.5)
			else
				flakes(cast, NEW(at + UP), 2, true, 12, 75, 2, 1.7)
			end
		end)
	end)
end

-- The whip. where: the place of its tip at any time of the server, which HugeBodies knows.
function HugeFxFlytrap.whip(now: any, id: number, at: Vector3, lands: number, where: (number) -> Vector3)
	if not near(at) then
		return
	end
	local calm = GearFx.calm()
	local cast: GearFx.Cast
	local soil, low = HugeFx.soil(at + V(0, 0, 3)), HugeFx.level(at)
	local head, tail, streak
	cast = GearFx.start(name(now, "Whip" .. id), lands, 2.6, function(t)
		for i, when in { -1.05, -0.7 } do -- it trembles as it takes aim
			GearFx.beat(cast, t, when, "Aim" .. i, function()
				flakes(cast, NEW(where(lands + when) + UP), 1, false, 4, 80, 1.5, 1.7)
			end)
		end
		if not calm and t > -0.5 and t < 0.1 then
			if not streak then
				head, tail = GearFx.spot(cast, CFrame.identity), GearFx.spot(cast, CFrame.identity)
				streak = GearFx.beam(cast, "HugeStreak", head, tail, { Width0 = 6.5, Width1 = 3.5, Segments = 10, LightInfluence = 0.3, Color = ColorSequence.new(CREAM) })
			end
			local a, c = where(lands + math.min(t, 0)), where(lands + t - 0.17)
			local b = where(lands + t - 0.085)
			local long = (a - c).Magnitude
			streak.Enabled = long > 2
			if long > 2 then
				local first, last = (if (b - a).Magnitude > 0.05 then b - a else c - a).Unit, (if (c - b).Magnitude > 0.05 then c - b else c - a).Unit
				local flat = first:Cross(last)
				flat = if flat.Magnitude > 0.01 then flat.Unit else if math.abs(first.Y) > 0.9 then Vector3.xAxis else first:Cross(UP).Unit
				head.WorldCFrame, tail.WorldCFrame = CFrame.fromMatrix(a, first, flat:Cross(first)), CFrame.fromMatrix(c, last, flat:Cross(last))
				streak.CurveSize0, streak.CurveSize1 = long * 0.33, long * 0.33
			end
		elseif streak then
			streak.Enabled = false
		end
		GearFx.beat(cast, t, 0, "Slap", function()
			HugeFx.dust(cast, soil, low, 3.4, 7, 3.4, 10)
			HugeFx.crumbs(cast, soil, NEW(low + UP * 0.5), 5, 0.7, 24, 65, 0.9)
			flakes(cast, NEW(low + UP * 2), 4, false, 22, 60, 1.8, 1.8)
		end)
	end)
end

-- Its head -----------------------------------------------------------------------------------------------------------------------------------------------

HugeFxFlytrap.Burp = 0.62 -- seconds after the bite

function HugeFxFlytrap.snap(now: any, at: Vector3, lands: number)
	if not GearFx.on() or not HugeFx.seen(at) then
		return
	end
	local calm, scale = GearFx.calm(), now.scale
	local cast: GearFx.Cast
	local soil, low = HugeFx.soil(at + V(0, 0, 9)), HugeFx.level(at)
	local middle = NEW(low) * TURN(0, now.yaw, 0)
	local plates, cracks
	local function lip(): CFrame
		return now.rig.joints.Head.frame * NEW(0, -0.6 * scale, 14.5 * scale)
	end
	cast = GearFx.start(name(now, "Snap"), lands, 4, function(t)
		for i, when in { -1.5, -1.15 } do -- its mouth waters
			GearFx.beat(cast, t, when, "Drop" .. i, function()
				local from = lip()
				if not GearFx.far(from.Position) then
					GearFx.throw(GearFx.spot(cast, NEW(from.Position + from.RightVector * (i * 2 - 3) * 1.6 * scale)), "GlueDrops", 2, {
						Acceleration = UP * -62, Speed = N(0, 1), Lifetime = N(0.85), Rotation = N(0), Size = S({ K(0, 0.6 * scale), K(0.2, 2 * scale), K(0.92, 1.9 * scale), K(1, 0) }), Color = ColorSequence.new(NECTAR), LightInfluence = 0.5,
					})
				end
			end)
		end
		if t < 0 then
			return
		end
		if not plates then
			plates = HugeFx.plates(cast, soil, 6, 4.8 * scale)
			for _, one in plates do -- small ones, in a wide ring round its lips
				one.far *= 1.95
			end
			cracks = HugeFx.cracks(cast, soil, low, 5, 4 * scale, 12 * scale, 0.9 * scale)
		end
		GearFx.beat(cast, t, 0, "Clap", function()
			HugeFx.dust(cast, soil, low, 11 * scale, 12, 5.4 * scale, 15)
			HugeFx.crumbs(cast, soil, NEW(low + UP), 8, 0.9 * scale, 30, 60, 1.1)
			flakes(cast, NEW(low + UP * 9 * scale), 5, false, 24, 65, 2, 2)
			if not GearFx.far(low) then
				GearFx.throw(GearFx.spot(cast, NEW(low + UP * 9 * scale)), "HugeHit", 1, { Lifetime = N(0.26), Rotation = N(-6, 6), ZOffset = -7 * scale, Size = S({ K(0, 15 * scale), K(0.3, 31 * scale), K(1, 34 * scale) }), Color = ColorSequence.new(CREAM), LightInfluence = 0.2, Transparency = S(if GearFx.flashes() then 0 else 0.45) })
			end
		end)
		HugeFx.split(cracks, if calm then soft(t / 0.3) else span(t, 0, 0.12), soft(span(t, 2, 2.9)))
		HugeFx.open(plates, middle, function(one)
			return HugeFx.settle(t, one, 1.9, calm)
		end)
		GearFx.beat(cast, t, HugeFxFlytrap.Burp, "Burp", function() -- and it is a little sorry
			local from = lip()
			flakes(cast, CFrame.lookAlong(from.Position + UP * scale, from.RightVector, (UP * 0.9 - from.LookVector * FLAT).Unit), 9, true, 26, 30, 2.6, 2.6 * scale)
			if not GearFx.far(from.Position) then
				GearFx.throw(GearFx.spot(cast, CFrame.lookAlong(from.Position, -from.LookVector)), "HugeCloud", 1, { EmissionDirection = Enum.NormalId.Front, Speed = N(10), Drag = 2, Acceleration = UP * 2, Lifetime = N(1.5), RotSpeed = N(12), Size = GearFx.swell(2 * scale, 5.2 * scale, 0), Color = ColorSequence.new(LILAC), LightInfluence = 0.55 })
			end
		end)
	end)
end

-- It squeezes a house ---------------------------------------------------------------------------------------------------------------------------------------

local JERKS = { -2.5, -1.6, -0.7 }
function HugeFxFlytrap.squeeze(now: any, at: Vector3, lands: number, radius: number)
	if not GearFx.on() or not HugeFx.seen(at) then
		return
	end
	local calm = GearFx.calm()
	local cast: GearFx.Cast
	local soil, low = HugeFx.soil(at + V(0, 0, radius + 4)), HugeFx.level(at)
	local cracks
	cast = GearFx.start(name(now, "Squeeze"), lands, 4, function(t)
		if not cracks then
			cracks = HugeFx.cracks(cast, soil, low, 7, radius * 1.9, radius * 0.75, 1.5, 0.4) -- from outside, towards the house
		end
		local run = 0
		for i, when in JERKS do
			run += (if calm then soft(span(t, when, when + 0.5)) else over(span(t, when, when + 0.16), 0.8)) / #JERKS
			GearFx.beat(cast, t, when, "Jerk" .. i, function()
				HugeFx.dust(cast, soil, low, radius * 0.95, 5 + i, 3 + i * 0.6, 5)
				HugeFx.crumbs(cast, soil, NEW(low + UP * 9), 3 + i, 0.9, 14, 80, 1.1)
			end)
		end
		HugeFx.split(cracks, run, soft(span(t, 2.4, 3.6)))
		GearFx.beat(cast, t, 0, "Crunch", function()
			HugeFx.dust(cast, soil, low, radius * 1.05, 14, 8.5, 20)
			HugeFx.crumbs(cast, soil, NEW(low + UP * 3), 12, 1.1, 42, 60, 1.5)
			for i = 1, 3 do
				flakes(cast, NEW(low + V(math.sin(i * 2.1), 0.3, math.cos(i * 2.1)) * radius * 0.7), 4, false, 34, 45, 2.6, 2.3)
			end
		end)
	end)
end

-- It sleeps ------------------------------------------------------------------------------------------------------------------------------------------------------

local MOST = 12 -- flowers whose pollen one sees at a time, the nearest ones
local AGAIN = 4.5
-- Every frame while it sleeps. flowers: their places. breath: its mouth gave a sigh just now.
function HugeFxFlytrap.sleep(now: any, flowers: { Vector3 }, breath: boolean)
	local camera = workspace.CurrentCamera
	local own = now.own.sleep
	if not own or own.cast.gone then
		if not GearFx.on() then
			return
		end
		own = { cast = GearFx.start(name(now, "Sleep"), workspace:GetServerTimeNow(), 1e6, function() end), spots = {}, at = 0, first = true }
		now.own.sleep = own
	end
	if now.clock >= own.at and camera then
		own.at = now.clock + AGAIN
		local eyes, list = camera.CFrame.Position, {}
		for _, at in flowers do
			if not GearFx.far(at) then
				table.insert(list, at)
			end
		end
		table.sort(list, function(a, b)
			return (a - eyes).Magnitude < (b - eyes).Magnitude
		end)
		for i = 1, math.min(MOST, #list) do
			local spot = own.spots[i] or GearFx.spot(own.cast, CFrame.identity)
			own.spots[i], spot.WorldCFrame = spot, NEW(list[i] + UP * 2)
			pollen(spot, if own.first then 7 elseif i <= 7 then 3 else 1, true, 1.25)
		end
		if not GearFx.far(now.at) then
			local spot = own.pot or GearFx.spot(own.cast, CFrame.identity)
			own.pot, spot.WorldCFrame = spot, NEW(now.at + UP * 13 * now.scale)
			pollen(spot, if own.first then 12 else 5, true, 1.6)
		end
		own.first = false
	end
	if breath then
		local head = now.rig.joints.Head.frame
		local spot = own.breath or GearFx.spot(own.cast, CFrame.identity)
		own.breath, spot.WorldCFrame = spot, CFrame.lookAlong((head * NEW(0, 2 * now.scale, 15.5 * now.scale)).Position, (-head.LookVector * FLAT + UP * 0.9).Unit)
		if not GearFx.far(spot.WorldCFrame.Position) then
			local curl = spot:FindFirstChildOfClass("ParticleEmitter") or GearFx.emitter(spot, "HugeCurl", {
				EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(5, 5), Speed = N(4, 5), Drag = 0.5, Acceleration = UP * 0.7, Lifetime = N(3, 3.4), Rotation = N(-12, 12), RotSpeed = N(6, 12), LightInfluence = 0.55,
				Size = S({ K(0, 1.5 * now.scale), K(0.4, 5.5 * now.scale), K(0.8, 6.5 * now.scale), K(1, 0) }), Color = ColorSequence.new(hex("DDEBB0")),
			})
			curl:Emit(1)
		end
	end
end
-- It is hungry again. What floats in the air comes down on its own.
function HugeFxFlytrap.awake(now: any)
	local own = now.own.sleep
	if own then
		now.own.sleep = nil
		local cast = own.cast
		task.delay(8, function()
			if not cast.gone and not now.own.sleep then
				GearFx.stop(name(now, "Sleep"))
			end
		end)
	end
end

-- The plant leaves, and takes everything of it along.
function HugeFxFlytrap.gone(now: any, vines: { number })
	for _, what in { "Wall", "Snap", "Squeeze", "Sleep" } do
		GearFx.stop(name(now, what))
	end
	for _, id in vines do
		for _, what in { "Sprout", "Wilt", "Flower", "Whip" } do
			GearFx.stop(name(now, what .. id))
		end
	end
	now.own.sleep = nil
end

return HugeFxFlytrap
