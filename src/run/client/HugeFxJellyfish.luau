--!strict
-- The jellyfish of the sky: its lamp flickers in a beat that gets faster, rings of light run over its petticoats, a spark gets ready on every
-- ribbon, runs down and stands up as a blunt crown where it arrives. Or all of it runs down the chain into the ground, and the light goes
-- out with smoke rings and a few last embers. The story and its times are in vfx/HugeJellyfish/BRIEF.md. HugeBodies/Jellyfish says where its
-- ribbons are, the server decides everything else. Nothing here is white, and somebody may hang on a ribbon, so nothing big comes close to eyes.
local Client = script.Parent
local GearFx = require(Client:WaitForChild("GearFx"))
local HugeFx = require(Client:WaitForChild("HugeFx"))

local HugeFxJellyfish = {}

local V, N, NEW, TURN, S, K = Vector3.new, NumberRange.new, CFrame.new, CFrame.Angles, NumberSequence.new, NumberSequenceKeypoint.new
local UP = Vector3.yAxis
local span, soft = GearFx.span, GearFx.soft
local hex = Color3.fromHex
local LILAC, HONEY, SMOKE = hex("C9B2E6"), hex("FFCF4A"), hex("D9CBB8")
local WHITE = ColorSequence.new(Color3.new(1, 1, 1))
-- When the lamp is out before the spark lands: from, to. Never more than three times in a second.
local DARK = { { -2.3, -2.14 }, { -1.72, -1.56 }, { -1.22, -1.07 }, { -0.8, -0.66 }, { -0.42, -0.28 } }
local RUN, CORD = 0.8, 1.05 -- seconds a spark needs down a ribbon, and down the chain
local SITS = 0.15 -- where it waits, just below the fringe
local NAMES = { "Spark", "Dim", "On", "CargoA", "CargoB", "Peek" }

local function name(now: any, what: string): string
	return `HugeJelly{now.part:GetAttribute("Index") or 0}{what}`
end

-- Embers of its lamp. pop: a few that jump up, or they float down for a long time.
local function embers(cast: GearFx.Cast, at: Vector3, count: number, size: number, pop: boolean)
	if GearFx.far(at) then
		return
	end
	GearFx.throw(GearFx.spot(cast, NEW(at)), "HugePollen", count, if pop
		then { SpreadAngle = Vector2.new(75, 75), Speed = N(6, 13), Drag = 2.6, Acceleration = UP * -3, Lifetime = N(0.8, 1.3), RotSpeed = N(0), LightInfluence = 0.1, Size = S({ K(0, size * 0.3), K(0.15, size, size * 0.3), K(0.7, size * 0.9, size * 0.3), K(1, 0) }) }
		else { EmissionDirection = Enum.NormalId.Bottom, SpreadAngle = Vector2.new(50, 50), Speed = N(5, 10), Drag = 0.5, Acceleration = UP * -2 + V(0.4, 0, 0.2), Lifetime = N(6.5, 9.5), RotSpeed = N(0), LightInfluence = 0.1, Size = S({ K(0, 0), K(0.06, size, size * 0.4), K(0.8, size, size * 0.4), K(1, 0) }) })
end

-- A flat ring of light that runs outwards under its petticoats.
local function halo(cast: GearFx.Cast, bell: CFrame, scale: number, tilt: number, long: number)
	local at = bell * NEW(0, -8.5 * scale, 0) * TURN(0.1 * tilt, 0, 0.08)
	if HugeFx.seen(at.Position) then
		GearFx.throw(GearFx.spot(cast, at), "HugeHalo", 1, {
			EmissionDirection = Enum.NormalId.Top, Orientation = Enum.ParticleOrientation.VelocityPerpendicular, Speed = N(0.5), Lifetime = N(long), Rotation = N(0, 360), RotSpeed = N(40), LightInfluence = 0, ZOffset = 0,
			Size = S({ K(0, 9 * scale), K(0.3, 23 * scale), K(0.7, 31 * scale), K(1, 34 * scale) }), Transparency = S({ K(0, if GearFx.flashes() then 0 else 0.3), K(0.65, if GearFx.flashes() then 0 else 0.3), K(1, 1) }),
		})
	end
end

-- Is its lamp on? The body asks, so that lamp, light and rings keep the same beat. Without flashes it just stays on.
function HugeFxJellyfish.lit(now: any, time: number): boolean
	local fx = now.own.fx
	local t = if fx and fx.lands then time - fx.lands else 1
	if t < 0 and GearFx.flashes() then
		for _, row in DARK do
			if t >= row[1] and t < row[2] then
				return false
			end
		end
	end
	return true
end

-- The spark -------------------------------------------------------------------------------------------------------------------------------------------------



-- One crooked bolt along a line. p: where its front is, 0 is on top.
local function bolt(one: any, on: (number) -> Vector3, p: number, long: number, wide: number)
	local camera = workspace.CurrentCamera
	local q, full = math.max(0, p - long), (on(0) - on(1)).Magnitude
	local a, b, c = on(p), on((p + q) / 2), on(q)
	local close = camera and (camera.CFrame.Position - a).Magnitude < 8
	one.beam.Enabled = (a - c).Magnitude > 1.5 and not close
	if not one.beam.Enabled then
		return
	end
	local toward = if camera then (camera.CFrame.Position - b).Unit * 1.6 else Vector3.zero -- in front of its ribbon
	local first, last = (if (a - b).Magnitude > 0.05 then a - b else a - c).Unit, (if (b - c).Magnitude > 0.05 then b - c else a - c).Unit
	local side = first:Cross(Vector3.zAxis)
	side = if side.Magnitude > 0.05 then side.Unit else Vector3.xAxis
	one.front.WorldCFrame = CFrame.fromMatrix(a + toward, -first, side)
	one.back.WorldCFrame = CFrame.fromMatrix(c + toward, -last, side)
	local reach = (a - c).Magnitude * 0.33
	one.beam.CurveSize0, one.beam.CurveSize1 = reach, reach
	local share = math.clamp((a - c).Magnitude / math.max(1, long * full), 0.3, 1)
	one.beam.Width0, one.beam.Width1 = wide * share, wide * share
end

local function spark(now: any, fx: any, lands: number)
	local calm, hard, scale = GearFx.calm(), GearFx.flashes(), now.scale
	local cast: GearFx.Cast
	local feet = {} :: { any }
	fx.feet, fx.lands = feet, lands
	cast = GearFx.start(name(now, "Spark"), lands, 4.2, function(t)
		local own, bell = now.own, now.rig.joints.Bell.frame
		for i, row in DARK do -- one each time the lamp comes back
			if not calm or i % 2 == 1 then
				GearFx.beat(cast, t, row[2], "Halo" .. i, function()
					halo(cast, bell, scale, i % 3 - 1, if calm then 0.9 else 0.55)
				end)
			end
		end
		for n, one in feet do
			local foot, cord = one.foot, one.foot == 0 and one.radius > 8
			local on = if foot > 0 then own.threads and own.threads[foot] and own.threads[foot].on elseif cord then own.on else nil
			if foot == 0 and not cord and own.cord then -- the one in the middle jumps off the ball of the chain
				local from, to = own.cord, one.low
				on = function(p: number): Vector3
					return from:Lerp(to, p)
				end
			end
			if not one.front then
				one.front, one.back = GearFx.spot(cast, CFrame.identity), GearFx.spot(cast, CFrame.identity)
				one.beam = GearFx.beam(cast, "HugeBolt", one.front, one.back, { Segments = 10, LightInfluence = 0, Color = WHITE, Enabled = false })
				one.glint = HugeFx.sign(cast, "HugeGlint")
			end
			if t < 0 and on then
				local takes = if cord then CORD elseif foot == 0 then 0.3 else RUN
				-- It sits at the top and gets fatter with every flicker
				local grows = 0
				for i, row in DARK do
					grows += soft(span(t, row[2], row[2] + 0.12)) / #DARK
				end
				local p = span(t, -takes, -0.01) ^ 1.5
				local size = (if cord then 7 else 4.6) * (0.35 + 0.65 * grows) * (if calm then 1 else 1 + 0.12 * math.sin(t * 17 + n * 2))
				local sits = on(SITS)
				local camera = workspace.CurrentCamera
				local near = camera and (camera.CFrame.Position - sits).Magnitude < 9
				HugeFx.show(one.glint, sits + (if camera then (camera.CFrame.Position - sits).Unit * 2.2 else Vector3.zero), if p < 0.05 and grows > 0.02 and not near then size * scale else 0, if calm then 0 else math.sin(t * 5 + n) * 14)
				if p > 0 then
					bolt(one, on, SITS + (1 - SITS) * p, if cord then 0.42 elseif foot == 0 then 0.95 else 0.34, (if cord then 10 else 6.4) * scale)
				else
					one.beam.Enabled = false
				end
			else
				one.beam.Enabled = false
				HugeFx.show(one.glint, one.low, 0)
			end
			if t >= 0 then
				if not one.scorch then
					local part = GearFx.part(cast, "Scorch", V(one.radius * 2.1, 0.05, one.radius * 2.1), HONEY)
					part.Transparency, part.CFrame = 1, HugeFx.lay(one.low, one.radius * 0.6) * TURN(0, GearFx.roll(cast.seed, n) * 6.28, 0)
					one.scorch = GearFx.picture(part, "HugeScorch", Enum.NormalId.Top)
					if cord then
						one.plates = HugeFx.plates(cast, one.soil, 7, 5)
					end
					if cord or not GearFx.far(one.low) then
						one.clods = HugeFx.clods(cast, one.soil, if cord then 7 else 2, one.low + UP, 1.5, if cord then 16 else 9, if cord then 32 else 23, if cord then 2.4 else 1.3)
					end
				end
				one.scorch.Transparency = soft(span(t, 2.2 + n * 0.12, 3.2 + n * 0.12))
				if one.plates then
					HugeFx.open(one.plates, NEW(one.low), function(plate)
						return HugeFx.settle(t, plate, 2, calm)
					end)
				end
				HugeFx.fly(one.clods or {}, t)
			end
			GearFx.beat(cast, t, 0, "Crown" .. n, function()
				local size = one.radius * (if cord then 1.9 else 2)
				if not GearFx.far(one.low) then -- blunt, flat and there at once. Softer for whoever wants no flashes
					GearFx.throw(GearFx.spot(cast, NEW(one.low + UP * size * 0.38)), "HugeCrown", 1, { Lifetime = N(if hard then 0.46 else 0.75), RotSpeed = N(0), LightInfluence = 0, ZOffset = 1, Size = S(size), Transparency = S(if hard then 0 else 0.35) })
				end
				HugeFx.dust(cast, one.soil, one.low, one.radius * 0.8, if cord then 13 else 5, if cord then 4.6 else 2.5, if cord then 14 else 9)
				HugeFx.crumbs(cast, one.soil, NEW(one.low + UP * 0.5), if cord then 10 else 3, 0.8, if cord then 36 else 22, 50, 1.1)
			end)
			if cord or n % 2 == 1 then
				GearFx.beat(cast, t, 0.5 + n * 0.07, "Curl" .. n, function() -- it still smokes a bit
					if not GearFx.far(one.low) then
						GearFx.throw(GearFx.spot(cast, NEW(one.low + UP)), "HugeCurl", 1, { EmissionDirection = Enum.NormalId.Top, Speed = N(3, 4), Drag = 0.4, Lifetime = N(1.8, 2.2), Rotation = N(-10, 10), RotSpeed = N(5, 10), LightInfluence = 0.5, Color = ColorSequence.new(SMOKE), Size = S({ K(0, 0.8), K(0.4, if cord then 5.5 else 3), K(0.8, if cord then 6 else 3.4), K(1, 0) }) })
					end
				end)
			end
		end
	end)
end

-- The light is out -------------------------------------------------------------------------------------------------------------------------------------------

local function dim(now: any, since: number)
	local scale = now.scale
	local cast: GearFx.Cast
	local again = 7
	local function top(): Vector3
		return now.rig.joints.Bell.frame * (V(0, 16, 0) * scale)
	end
	local function rim(cast_: GearFx.Cast, count: number, first: number)
		for i = 1, count do -- out of its petticoats, and from all sides
			local turn = (i + first) * 2.4
			embers(cast_, now.rig.joints.Bell.frame * (V(math.sin(turn) * (5 + i * 7 % 11), -9, math.cos(turn) * (5 + i * 7 % 11)) * scale), 2, 2.1, false)
		end
	end
	cast = GearFx.start(name(now, "Dim"), since, 60, function(t)
		for i, when in { 0.25, 0.85, 1.5 } do -- puff, puff, puff
			GearFx.beat(cast, t, when, "Ring" .. i, function()
				if HugeFx.seen(top()) then
					local size = (13 - i * 2) * scale
					GearFx.throw(GearFx.spot(cast, NEW(top())), "HugeRing", 1, { EmissionDirection = Enum.NormalId.Top, Speed = N(18 - i * 4), Drag = 0.55, Acceleration = V(1.2, 0.5, 0), Lifetime = N(3.4), Rotation = N(-6, 6), RotSpeed = N(-5, 5), LightInfluence = 0.4, Color = ColorSequence.new(LILAC), Size = S({ K(0, size * 0.3), K(0.25, size), K(0.85, size * 1.35), K(1, 0) }) })
				end
			end)
		end
		GearFx.beat(cast, t, 0.15, "Embers", function()
			rim(cast, 10, 0)
		end)
		if t > again then
			again = t + 6
			rim(cast, 2, math.floor(t))
		end
	end)
end

-- And it is on again: one ring, and a handful of embers that jump.
local function bright(now: any, since: number)
	local cast: GearFx.Cast
	cast = GearFx.start(name(now, "On"), since, 1.6, function(t)
		local bell = now.rig.joints.Bell.frame
		GearFx.beat(cast, t, 0, "Halo", function()
			halo(cast, bell, now.scale, 1, 1)
		end)
		GearFx.beat(cast, t, 0.1, "Pop", function()
			embers(cast, bell * (V(0, -9, 0) * now.scale), 8, 1.7, true)
		end)
	end)
end

-- What it picks up and lets go -------------------------------------------------------------------------------------------------------------------------------

local function hoist(now: any, foot: number, at: Vector3, lands: number, radius: number)
	local cast: GearFx.Cast
	local soil, low = HugeFx.soil(at + V(0, 0, radius + 3)), HugeFx.level(at)
	cast = GearFx.start(name(now, "Hoist" .. foot), lands, 3, function(t)
		for i, when in { -1.3, -0.8, -0.35 } do -- it pulls, and it does not come yet
			GearFx.beat(cast, t, when, "Pull" .. i, function()
				HugeFx.dust(cast, soil, low, radius * 0.7, 2 + i, radius * 0.22, 4)
				HugeFx.crumbs(cast, soil, NEW(low + UP), 2 + i, 0.8, 11, 75, 0.8)
			end)
		end
		GearFx.beat(cast, t, 0, "Up", function()
			HugeFx.dust(cast, soil, low, radius * 0.75, 10, radius * 0.38, 9)
			HugeFx.crumbs(cast, soil, NEW(low + UP * 2), 8, 0.9, 27, 60, 1.2)
		end)
		for i, when in { 0.35, 0.7, 1.15, 1.7 } do -- the ground falls off it on its way up
			GearFx.beat(cast, t, when, "Fall" .. i, function()
				local thread = now.own.threads and now.own.threads[foot]
				if thread then
					HugeFx.crumbs(cast, soil, NEW(thread.at - UP * radius * 0.7), 5 - i, 0.9, 4, 80, 1.3)
				end
			end)
		end
	end)
end

local function cargo(now: any, which: string, at: Vector3, lands: number, radius: number)
	local cast: GearFx.Cast
	local state: HugeFx.Crash?
	cast = GearFx.start(name(now, which), lands, 3.8, function(t)
		state = HugeFx.crash(cast, t, state, at, radius)
	end)
end

-- In a building: the roof goes, and bits of it come down first.
local function peek(now: any, at: Vector3, lands: number, radius: number)
	local cast: GearFx.Cast
	local soil, low = HugeFx.soil(at), HugeFx.level(at)
	cast = GearFx.start(name(now, "Peek"), lands, 2, function(t)
		for i, when in { -1.8, -1.2, -0.7, -0.3, 0 } do
			GearFx.beat(cast, t, when, "Roof" .. i, function()
				local turn = i * 2.4
				HugeFx.crumbs(cast, soil, NEW(low + V(math.sin(turn) * radius * 0.45, 13, math.cos(turn) * radius * 0.45)), 2 + i, 0.9, 5, 80, 1.3)
			end)
		end
	end)
end

-- Every frame, after its ribbons have their places -------------------------------------------------------------------------------------------------------------

function HugeFxJellyfish.step(now: any, time: number, mode: string)
	local own = now.own
	local fx = own.fx
	if not fx then
		fx = { zones = setmetatable({}, { __mode = "k" }), nextAt = 0, mode = "", drops = 0, rode = {} }
		own.fx = fx
	end
	local was = fx.mode
	fx.mode = mode
	if not GearFx.on() then
		return
	end
	local map, index = now.part.Parent, now.part:GetAttribute("Index")
	if time >= fx.nextAt and map then
		fx.nextAt = time + 0.05
		for _, zone in map:GetChildren() do
			if zone.Name ~= "Zone" or zone:GetAttribute("Giant") ~= index or fx.zones[zone] then
				continue
			end
			fx.zones[zone] = true
			local kind, lands, at, radius, foot = zone:GetAttribute("Kind"), zone:GetAttribute("Lands") or 0, zone.Position, zone:GetAttribute("Radius") or 6, zone:GetAttribute("Foot") or 0
			if time > lands + 0.2 or not HugeFx.seen(at) then
				continue
			elseif kind == "Shock" then
				if not fx.lands or math.abs(fx.lands - lands) > 0.3 or not GearFx.get(name(now, "Spark")) then
					spark(now, fx, lands)
				end
				table.insert(fx.feet, { foot = foot, at = at, radius = radius, low = HugeFx.level(at), soil = HugeFx.soil(at + V(radius * 0.5, 0, radius * 0.5)) })
			elseif kind == "Hoist" then
				hoist(now, foot, at, lands, radius)
			elseif kind == "Cargo" then
				fx.drops += 1
				cargo(now, if fx.drops % 2 == 1 then "CargoA" else "CargoB", at, lands, radius)
			elseif kind == "Peek" then
				peek(now, at, lands, radius)
			end
		end
	end
	if mode == "Dim" and was ~= "Dim" then
		dim(now, if was == "" then time - 5 else time)
	elseif was == "Dim" and mode ~= "Dim" then
		GearFx.stop(name(now, "Dim"))
		if mode ~= "Away" and HugeFx.seen(now.at + UP * 40) then
			bright(now, time)
		end
	end
	for i, one in own.threads or {} do -- up you go
		if one.rode and not fx.rode[i] and one.high < 12 then
			local cast: GearFx.Cast
			cast = GearFx.start(name(now, "Lift" .. i), time, 1.5, function(t)
				GearFx.beat(cast, t, 0, "Lift", function()
					embers(cast, one.at, 6, 1.1, true)
				end)
			end)
		end
		fx.rode[i] = one.rode
	end
end

-- It leaves, and takes everything of it along.
function HugeFxJellyfish.gone(now: any)
	for _, what in NAMES do
		GearFx.stop(name(now, what))
	end
	for i = 0, 6 do
		GearFx.stop(name(now, "Hoist" .. i))
		GearFx.stop(name(now, "Lift" .. i))
	end
	now.own.fx = nil
end

return HugeFxJellyfish
