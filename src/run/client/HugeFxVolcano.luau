--!strict
-- The walking volcano with a bad stomach: what it treads down, globs of lava with a tail and the crown where they land, steam over the lakes, a
-- crater that hiccups and then cannot hold it, the thump when it sits, stars when it is dizzy, and smoke snails while it sleeps. The story
-- and its times are in vfx/HugeVolcano/BRIEF.md. HugeBodies/WalkingVolcano says where its crater is, the server decides everything else.
local Client = script.Parent
local GearFx = require(Client:WaitForChild("GearFx"))
local HugeArt = require(Client:WaitForChild("HugeArt"))
local HugeFx = require(Client:WaitForChild("HugeFx"))

local HugeFxVolcano = {}

local V, N, NEW, TURN, S, K = Vector3.new, NumberRange.new, CFrame.new, CFrame.Angles, NumberSequence.new, NumberSequenceKeypoint.new
local UP = Vector3.yAxis
local span, soft, over = GearFx.span, GearFx.soft, GearFx.over
local pool, puff = HugeFx.pool, HugeFx.puff
local hex = Color3.fromHex
local HOT, HONEY, LILAC, PALE, WHITE = hex("FF7D1A"), hex("FFB43A"), hex("B9B0D6"), hex("D8D2DE"), ColorSequence.new(Color3.new(1, 1, 1))
local SMOKE = { hex("B9B2C2"), hex("7C7488") } -- the first hiccup and the last one
local FLIES = 1.5 -- seconds a glob is in the air, as in its body
local GLOBS = 8
local NAMES = { "Heave", "Lakes", "Sit", "Dizzy", "Nap", "Lean", "Step1", "Step2" }

local function name(now: any, what: string): string
	return `HugePeak{now.part:GetAttribute("Index") or 0}{what}`
end
local function crater(now: any): Vector3
	return now.rig.joints.Crater.frame * (V(0, 2, 0) * now.scale)
end
-- Drops of lava that jump and fall.
local function embers(cast: GearFx.Cast, at: CFrame, count: number, speed: number, wide: number, size: number)
	if not GearFx.far(at.Position) then
		GearFx.throw(GearFx.spot(cast, at), "HugeEmber", count, { EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(wide, wide), Speed = N(speed * 0.5, speed), Acceleration = UP * -46, Lifetime = N(0.6, 1.1), Rotation = N(-20, 20), RotSpeed = N(-60, 60), LightInfluence = 0, Size = S({ K(0, size, size * 0.4), K(0.75, size * 0.8, size * 0.3), K(1, 0) }) })
	end
end

-- It puts a foot down -----------------------------------------------------------------------------------------------------------------------------------------

local function tread(now: any, foot: number, at: Vector3, lands: number, radius: number)
	local calm, scale = GearFx.calm(), now.scale
	local cast: GearFx.Cast
	local soil, low, plates
	cast = GearFx.start(name(now, "Step" .. foot), lands, 3.2, function(t)
		if t < 0 then
			return
		end
		if not plates then
			soil, low = HugeFx.soil(at + V(0, 0, radius + 3)), HugeFx.level(at)
			plates = HugeFx.plates(cast, soil, 5, 4.6 * scale)
			for _, one in plates do -- beside the sole, not under it
				one.far *= 1.7
			end
		end
		HugeFx.open(plates, NEW(low), function(one)
			return HugeFx.settle(t, one, 1, calm)
		end)
		GearFx.beat(cast, t, 0, "Step", function()
			HugeFx.dust(cast, soil, low, radius * 1.05, 11, radius * 0.85, 13)
			HugeFx.crumbs(cast, soil, NEW(low + UP), 7, 1, 30, 55, 1.1)
			if not calm then
				embers(cast, NEW(now.rig.joints[if foot == 1 then "ShinL" else "ShinR"].frame.Position), 4, 24, 60, 1.5 * scale)
			end
		end)
	end)
end

-- One mouthful --------------------------------------------------------------------------------------------------------------------------------------------------

local function spew(now: any, fx: any, zone: Instance, at: Vector3, lands: number, radius: number)
	local calm, scale = GearFx.calm(), now.scale
	local cast: GearFx.Cast
	local sign, front, tail, streak, drops
	local been, dropAt = {} :: { { at: Vector3, t: number } }, -FLIES + 0.25
	fx.glob = fx.glob % GLOBS + 1
	cast = GearFx.start(name(now, "Glob" .. fx.glob), lands, 2, function(t)
		if t < -FLIES then
			return
		end
		if not sign then
			sign = HugeFx.sign(cast, "HugeGlob")
			front, tail = GearFx.spot(cast, CFrame.identity), GearFx.spot(cast, CFrame.identity)
			streak = GearFx.beam(cast, "HugeStreak", front, tail, { Width0 = 7 * scale, Width1 = 3 * scale, Segments = 8, LightInfluence = 0, Color = ColorSequence.new(HOT, HONEY), Enabled = false })
			drops = pool(cast, 1, { "HugeEmber" }, { SpreadAngle = Vector2.new(180, 180), Speed = N(1, 3), Acceleration = UP * -40, Lifetime = N(0.6, 0.8), Rotation = N(-10, 10), RotSpeed = N(0), LightInfluence = 0, Size = S({ K(0, 1.9 * scale), K(0.8, 1.5 * scale), K(1, 0) }) })
		end
		GearFx.beat(cast, t, -FLIES, "Burp", function()
			local mouth = now.rig.joints.Mouth.frame
			if not GearFx.far(mouth.Position) then
				GearFx.throw(GearFx.spot(cast, CFrame.lookAlong(mouth.Position, -mouth.LookVector)), "HugeCloud", 2, { EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(24, 24), Speed = N(9, 14), Drag = 2.4, Acceleration = UP * 3, Lifetime = N(0.9, 1.2), RotSpeed = N(-14, 14), Size = GearFx.swell(2 * scale, 6 * scale, 0), Color = ColorSequence.new(SMOKE[1]), LightInfluence = 0.5 })
			end
		end)
		local ball = now.own.blobs and now.own.blobs[zone]
		local here = ball and ball.part.Position
		if t < 0 and here then
			local camera = workspace.CurrentCamera
			local toward = if camera then camera.CFrame.Position - here else Vector3.zero
			local near = toward.Magnitude < 9
			HugeFx.show(sign, here + (if near then Vector3.zero else toward.Unit * 2.8), if near then 0 else (8.6 + 0.5 * math.sin(t * 16)) * scale, t * (if calm then 40 else 190))
			table.insert(been, { at = here, t = t })
			while #been > 2 and t - been[1].t > 0.24 do
				table.remove(been, 1)
			end
			local way = here - been[1].at
			streak.Enabled = way.Magnitude > 3 and not calm and not near
			if streak.Enabled then
				local side = way:Cross(UP)
				side = if side.Magnitude > 0.1 then side.Unit else Vector3.xAxis
				front.WorldCFrame, tail.WorldCFrame = CFrame.fromMatrix(here, way.Unit, side), CFrame.fromMatrix(been[1].at, way.Unit, side)
			end
			if t >= dropAt and not calm then
				dropAt = t + 0.3
				puff(drops, NEW(been[1].at))
			end
		else
			HugeFx.show(sign, at, 0)
			streak.Enabled = false
		end
		GearFx.beat(cast, t, 0, "Splat", function()
			local low, size = HugeFx.level(at), radius * 3 * scale
			if not GearFx.far(low) then
				GearFx.throw(GearFx.spot(cast, NEW(low + UP * size * 0.46)), "HugeSplash", 1, { Lifetime = N(if calm then 0.9 else 0.62), RotSpeed = N(0), LightInfluence = 0, ZOffset = 2, Size = S({ K(0, size * 0.8), K(0.2, size), K(1, size * 1.05) }) })
			end
			embers(cast, NEW(low + UP * 2), 6, 30, 50, 1.9 * scale)
		end)
	end)
end

-- Steam over what lies there, as long as it does.
local function lakes(now: any, fx: any)
	local calm = GearFx.calm()
	local cast: GearFx.Cast
	local steam, last
	local nextAt = 0
	cast = GearFx.start(name(now, "Lakes"), workspace:GetServerTimeNow(), 600, function(t)
		if not steam then
			steam = pool(cast, 6, { "HugeCurl" }, { EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(6, 6), Speed = N(4, 5.5), Drag = 0.4, Lifetime = N(1.9, 2.4), Rotation = N(-12, 12), RotSpeed = N(6, 12), LightInfluence = 0.5, ZOffset = 1, Color = ColorSequence.new(PALE), Size = S({ K(0, 1), K(0.35, 7.5, 1), K(0.8, 8.2, 1), K(1, 0) }) })
			last = pool(cast, 3, { "HugeCloud" }, { EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(40, 40), Speed = N(4, 8), Drag = 1.6, Lifetime = N(1.1, 1.6), RotSpeed = N(-14, 14), LightInfluence = 0.5, Color = ColorSequence.new(PALE), Size = GearFx.swell(1.4, 5, 0) })
		end
		if t < nextAt then
			return
		end
		nextAt = t + 0.1
		local time = cast.when + t
		for n = #fx.lakes, 1, -1 do
			local lake = fx.lakes[n]
			if time >= lake.over then -- cold
				if time < lake.over + 0.5 then
					puff(last, NEW(lake.at + UP * 1.5), GearFx.few(3))
				end
				table.remove(fx.lakes, n)
			elseif time >= lake.steamAt then
				lake.k += 1
				lake.steamAt = time + (if calm then 3 else 1.5) * (0.85 + 0.3 * GearFx.roll(lake.lands % 97, lake.k))
				local turn, far = GearFx.roll(lake.lands % 89, lake.k + 20) * 6.28, lake.radius * 0.55
				puff(steam, NEW(lake.at + V(math.sin(turn) * far, 1.6, math.cos(turn) * far)))
			end
		end
		if #fx.lakes == 0 and not fx.dry then
			fx.dry = t + 3
		elseif #fx.lakes > 0 then
			fx.dry = nil
		elseif fx.dry and t > fx.dry then
			fx.dry = nil
			task.defer(GearFx.stop, name(now, "Lakes"))
		end
	end)
end

-- It cannot hold it ----------------------------------------------------------------------------------------------------------------------------------------------

local HICCUPS = { -2.55, -1.9, -1.35, -0.92, -0.58, -0.32 }
HugeFxVolcano.Hiccups = HICCUPS -- its body makes the sound to each
-- turn from the right of these eyes, how far out, how high, how wide, when, how long, how slantwise. They fan out, or all of it looks like a mushroom
local TONGUES = { { 0.15, 40, 17, 16, 0, 1.3, 1.5 }, { 2.95, 30, 27, 17, 0.06, 1.1, 0.9 }, { 1.2, 13, 38, 17, 0.14, 1.2, 0.3 }, { 3.3, 42, 13, 14, 0.2, 1.2, 1.9 }, { -0.1, 24, 31, 15, 0.27, 1.1, 0.6 } }
-- Three clouds fly apart with open sky between them, never one cap on a stalk: to the right of these eyes, how high, how wide, when, which picture
local CLOUDS = { { -37, 15, 35, 0.06, 1 }, { -13, 41, 27, 0.2, 0 }, { 36, 25, 43, 0.12, 3 } }
local function heave(now: any, lands: number)
	local calm, hard, scale = GearFx.calm(), GearFx.flashes(), now.scale
	local cast: GearFx.Cast
	local soil, tongues, clouds, stones, light, glow
	cast = GearFx.start(name(now, "Heave"), lands, 5, function(t)
		soil = soil or HugeFx.soil(now.at + V(0, 0, 16))
		for k, when in HICCUPS do
			GearFx.beat(cast, t, when, "Hic" .. k, function()
				local at, big = crater(now), (7 + k * 1.9) * scale
				if not GearFx.far(at) then
					GearFx.throw(GearFx.spot(cast, NEW(at)), "HugeCloud", if k > 3 then 3 else 2, { EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(26, 26), Speed = N(8 + k * 2, 13 + k * 3), Drag = 2.2, Acceleration = UP * 2, Lifetime = N(0.7, 1), RotSpeed = N(-16, 16), Size = GearFx.swell(big * 0.4, big, 0, big * 0.15), Color = ColorSequence.new(SMOKE[1]:Lerp(SMOKE[2], k / 6)), LightInfluence = 0.5 })
				end
				if not calm then
					embers(cast, NEW(at), 1 + k // 2, 20 + k * 3, 34, 1.8 * scale)
				end
				HugeFx.crumbs(cast, soil, NEW(HugeFx.level(now.at) + V(if k % 2 == 0 then 9 else -9, 1, 4) * scale), 1 + k // 2, 0.9, 14 + k * 3, 60, 0.9)
			end)
		end
		if t < 0 then
			return
		end
		local at = crater(now)
		if not tongues then
			tongues = {}
			local camera = workspace.CurrentCamera
			local right = if camera then camera.CFrame.RightVector else Vector3.xAxis
			for i, row in TONGUES do
				if not calm or i < 4 then
					local one = HugeFx.jet(cast, soil, math.atan2(right.X, right.Z) + row[1], 2.5 * scale, row[2] * scale, row[3] * scale, row[4] * scale, row[5], row[6])
					one.art, one.fan, one.beam.LightInfluence, one.beam.Color = "HugeLava", row[7], 0, WHITE
					tongues[i] = one
				end
			end
			clouds = {}
			for i = 1, #CLOUDS do
				clouds[i] = HugeFx.sign(cast, "HugeCloud", 2)
				clouds[i].image.ImageColor3, clouds[i].gui.LightInfluence = SMOKE[1]:Lerp(hex("FFD9B8"), 0.35 - i * 0.08), 0.1 -- lit from below
			end
			local rock: HugeFx.Soil = { top = hex("FF8A2A"), material = Enum.Material.Neon, pictures = {}, light = hex("7A625A"), mid = hex("6B5148"), dark = hex("3F302F"), dust = PALE, loose = Enum.Material.Slate }
			stones = HugeFx.clods(cast, rock, if calm then 4 else 7, at, 3 * scale, 26 * scale, 30, 4 * scale)
			glow = GearFx.spot(cast, NEW(at + UP * 8))
			light = GearFx.light(cast, hex("FF9A4A"), 58)
			light.Parent = glow
		end
		for _, one in tongues do
			if calm then -- they rise softly
				one.high = math.min(one.high, 28 * scale)
			end
			HugeFx.spout(one, NEW(at), t)
		end
		HugeFx.fly(stones, t)
		glow.WorldCFrame = NEW(at + UP * 8)
		light.Brightness = (if hard then 5 else 1.7) * soft(span(t, 0, if hard then 0.12 else 0.5)) * (1 - soft(span(t, 0.8, 1.9)))
		-- The clouds stand behind the tongues, and the wind takes them along
		local camera = workspace.CurrentCamera
		local back = if camera then (at - camera.CFrame.Position) * V(1, 0, 1) else Vector3.zero
		local right = if camera then camera.CFrame.RightVector else Vector3.xAxis
		local heads = {}
		for i, row in CLOUDS do
			local grow = (if calm then soft(span(t, 0.1, 0.8)) else over(span(t, row[4], row[4] + 0.28), 1.5)) * (1 - soft(span(t, 1.95, 2.2)))
			local flies = 0.35 + 0.65 * (1 - (1 - span(t, row[4], row[4] + 0.9)) ^ 3) -- out of the crater, fast at first
			heads[i] = at + (UP * (row[2] * flies + 4 * span(t, 0.6, 2.2)) + right * (row[1] * flies + 7 * span(t, 0, 2.2))) * scale + (if back.Magnitude > 1 then back.Unit * 7 else Vector3.zero)
			HugeFx.show(clouds[i], heads[i], row[3] * 1.25 * (1 + 0.04 * math.sin(t * 3 + i * 2)) * scale * grow, if calm then 0 else 4 * math.sin(t * 1.9 + i), row[5])
		end
		GearFx.beat(cast, t, 0, "Out", function()
			embers(cast, NEW(at), 9, 52, 40, 2.6 * scale)
			HugeFx.dust(cast, soil, HugeFx.level(now.at), 17 * scale, 10, 6 * scale, 12)
		end)
		GearFx.beat(cast, t, 0.5, "More", function()
			embers(cast, NEW(at), 6, 44, 36, 2.2 * scale)
		end)
		GearFx.beat(cast, t, 2, "Gone", function() -- it breaks up and drifts off
			for i, head in heads do
				if not GearFx.far(head) then
					GearFx.throw(GearFx.spot(cast, NEW(head)), "HugeCloud", if i == 3 then 2 else 1, { Speed = N(3, 6), Drag = 0.6, Acceleration = V(1.2, 1.4, 0.4), Lifetime = N(1.7, 2.4), RotSpeed = N(-10, 10), Size = S({ K(0, 22 * scale, 4), K(0.5, 20 * scale, 4), K(1, 0) }), Color = ColorSequence.new(SMOKE[1]), LightInfluence = 0.15 })
				end
			end
		end)
		GearFx.beat(cast, t, 2.9, "Ahh", function() -- much better
			if not GearFx.far(at) then
				GearFx.throw(GearFx.spot(cast, NEW(at + UP)), "HugeRing", 1, { EmissionDirection = Enum.NormalId.Top, Orientation = Enum.ParticleOrientation.VelocityPerpendicular, Speed = N(7), Drag = 0.7, Lifetime = N(1.9), LightInfluence = 0.4, Color = ColorSequence.new(PALE), Size = S({ K(0, 5 * scale), K(0.4, 11 * scale), K(0.85, 14 * scale), K(1, 0) }) })
			end
		end)
	end)
end

-- Its weight -----------------------------------------------------------------------------------------------------------------------------------------------------

-- falls: it is dizzy and lands on its back, which is more than sitting down.
local function sit(now: any, at: Vector3, lands: number, radius: number, falls: boolean)
	local calm, scale = GearFx.calm(), now.scale
	local cast: GearFx.Cast
	local soil, low, plates, cracks, clods, star
	cast = GearFx.start(name(now, "Sit"), lands, 5, function(t)
		if t < 0 then
			return
		end
		if not plates then
			soil, low = HugeFx.soil(at + V(0, 0, radius + 6)), HugeFx.level(at)
			plates = HugeFx.plates(cast, soil, if falls then 8 else 6, radius * 0.72)
			for _, one in plates do
				one.far *= 1.55
			end
			cracks = HugeFx.cracks(cast, soil, low, if falls then 7 else 5, radius * 0.95, radius * (if falls then 2.3 else 1.75), 1.5)
			clods = if falls then HugeFx.clods(cast, soil, 6, low + UP * 2, radius, 18, 32, 3) else {}
			star = if falls then HugeFx.sign(cast, "HugeOuch") else nil
		end
		HugeFx.open(plates, NEW(low), function(one)
			return HugeFx.settle(t, one, 2.4, calm)
		end)
		HugeFx.split(cracks, soft(t / 0.2), soft(span(t, 3.2, 4.4)))
		HugeFx.fly(clods, t)
		if star then
			HugeFx.bang(star, t, now.at + UP * 30 * scale, 78 * scale, 16 * scale)
		end
		GearFx.beat(cast, t, 0, "Down", function()
			HugeFx.dust(cast, soil, low, radius * 1.2, if falls then 18 else 14, radius * 0.62, if falls then 24 else 17)
			HugeFx.crumbs(cast, soil, NEW(low + UP), 9, 1.2, 40, 60, 1.3)
		end)
		if falls then
			GearFx.beat(cast, t, 0.3, "Wave", function() -- and once more, wider
				HugeFx.dust(cast, soil, low, radius * 1.9, 14, radius * 0.45, 16)
			end)
		end
	end)
end

-- The stars. share: 0 to 1, how dizzy it is.
local function dizzy(now: any, fx: any)
	local scale = now.scale
	local cast: GearFx.Cast
	local stars, dust
	local grown, dustAt = { 0, 0, 0 }, 0
	cast = GearFx.start(name(now, "Dizzy"), workspace:GetServerTimeNow(), 600, function(t, dt)
		if not stars then
			stars = HugeFx.stars(cast, 3)
			dust = pool(cast, 4, { "HugeDust", "HugeDustB" }, { EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(6, 2), Speed = N(6, 11), Drag = 3, Lifetime = N(0.9, 1.3), Rotation = N(-7, 7), RotSpeed = N(0), Size = GearFx.swell(4 * scale, 7 * scale, 8 * scale), Color = ColorSequence.new(HugeFx.soil(now.at + V(0, 0, 16)).dust), LightInfluence = 0.5, ZOffset = 1.2 })
		end
		local share, alive = fx.share, false
		for i = 1, 3 do
			local want = if share > 0.1 + i * 0.22 then 1 else 0
			grown[i] += math.clamp(want - grown[i], -dt * 3, dt * 4)
			alive = alive or grown[i] > 0 or want > 0
		end
		HugeFx.circle(stars, crater(now) + UP * (1.5 + 9 * now.lean) * scale, 19 * scale, 13 * scale, t * (0.7 + 0.6 * share), function(i)
			return over(grown[i], 1.6)
		end)
		if fx.turns and t >= dustAt then -- its feet turn on the spot
			dustAt = t + 0.34
			local turn = math.random() * 6.28
			local way = V(math.sin(turn), 0, math.cos(turn))
			puff(dust, CFrame.lookAlong(HugeFx.level(now.at + way * 14 * scale) + UP * 2, way))
		end
		if not alive and share < 0.1 then
			fx.dizzy = false
			task.defer(GearFx.stop, name(now, "Dizzy"))
		end
	end)
end

local function snore(now: any)
	local at, scale = crater(now) + UP * 5 * now.scale, now.scale
	if GearFx.far(at) then
		return
	end
	local cast: GearFx.Cast
	cast = GearFx.start(name(now, "Nap"), workspace:GetServerTimeNow(), 4.6, function(t)
		for k, when in { 0.15, 0.95 } do -- a big one and a little one after it
			GearFx.beat(cast, t, when, "Snore" .. k, function()
				local size = (if k == 1 then 21 else 10) * scale
				GearFx.throw(GearFx.spot(cast, NEW(at)), "HugeCurl", 1, { EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(5, 5), Speed = N(7, 8), Drag = 0.5, Acceleration = V(0.9, 0.3, 0.3), Lifetime = N(3, 3.4), Rotation = N(-14, 14), RotSpeed = N(8, 16), LightInfluence = 0.5, ZOffset = 2, Color = ColorSequence.new(LILAC), Size = S({ K(0, size * 0.2), K(0.35, size), K(0.8, size * 1.05), K(1, 0) }) })
			end)
		end
	end)
end

-- Every frame, after its body has its place ------------------------------------------------------------------------------------------------------------------------

function HugeFxVolcano.step(now: any, time: number, mode: string)
	local fx = now.own.fx
	if not fx then
		fx = { zones = setmetatable({}, { __mode = "k" }), lakes = {}, glob = 0, nextAt = 0, mode = "", share = 0, snoreAt = 0, napAt = 0, dizzy = false }
		now.own.fx = fx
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
			local kind, lands, at, radius = zone:GetAttribute("Kind"), zone:GetAttribute("Lands") or 0, zone.Position, zone:GetAttribute("Radius") or 6
			if kind == "Lava" then -- it lies there for so long that somebody who comes late still sees it
				local over_ = lands + (zone:GetAttribute("Lasts") or 0)
				if time < over_ then
					table.insert(fx.lakes, { at = HugeFx.level(at), lands = lands, over = over_, radius = radius, steamAt = math.max(time, lands + 0.7), k = 0 })
					if not GearFx.get(name(now, "Lakes")) then
						lakes(now, fx)
					end
				end
			elseif time > lands + 0.2 or not HugeFx.seen(at) then
				continue
			elseif kind == "Squash" then
				tread(now, zone:GetAttribute("Foot") or 1, at, lands, radius)
			elseif kind == "Spew" then
				spew(now, fx, zone, at, lands, radius)
			elseif kind == "Sit" then
				sit(now, at, lands, radius, mode == "Daze" or mode == "Nap")
			elseif kind == "Lean" then
				local way = (TURN(0, math.atan2(now.part.CFrame.LookVector.X, now.part.CFrame.LookVector.Z), 0) * Vector3.zAxis) :: Vector3
				local state
				local cast: GearFx.Cast
				cast = GearFx.start(name(now, "Lean"), lands, 4, function(t)
					state = HugeFx.breach(cast, t, state, at, way, radius)
				end)
			end
		end
	end
	if mode == "Away" then
		for _, what in { "Heave", "Dizzy", "Nap" } do
			GearFx.stop(name(now, what))
		end
		fx.dizzy, fx.share, fx.snoreAt = false, 0, 0
		return
	end
	if not HugeFx.seen(now.at) then
		return
	end
	if mode == "Heave" and was ~= "Heave" and was ~= "" then
		heave(now, time + 2.6)
	elseif was == "Heave" and mode ~= "Heave" and mode ~= "Sit" then -- it was led round it in time, and swallows
		GearFx.stop(name(now, "Heave"))
	elseif was == "Heave" and mode == "Sit" then -- now, on the word of the server
		local cast = GearFx.get(name(now, "Heave"))
		if cast and math.abs(time - cast.when) < 0.5 then
			cast.when = time
		end
	end
	if mode == "Nap" and was ~= "Nap" then
		fx.napAt = if was == "" then time - 9 else time
	end
	fx.share = if mode == "Daze" or (mode == "Nap" and time < fx.napAt + 5) then 1 elseif mode == "Nap" then 0 else now.part:GetAttribute("Turned") or 0
	fx.turns = mode == "Daze" or (mode == "Walk" and fx.share > 0.2)
	if fx.share > 0.3 and not fx.dizzy then
		fx.dizzy = true
		dizzy(now, fx)
	end
	-- The puffs, the big cloud and the snails are its smoke then
	local spits = GearFx.get(name(now, "Heave"))
	if mode == "Nap" or mode == "Heave" or (mode == "Sit" and spits and time - spits.when < 3.2) then
		HugeArt.hide(now.rig, "Smoke")
	end
	if mode == "Nap" then
		if now.nextAt > fx.snoreAt + 1 and (fx.snoreAt > 0 or was == "Nap") then
			snore(now)
		end
		fx.snoreAt = now.nextAt
	else
		fx.snoreAt = 0
	end
end

-- It leaves, and takes everything of it along.
function HugeFxVolcano.gone(now: any)
	for _, what in NAMES do
		GearFx.stop(name(now, what))
	end
	for i = 1, GLOBS do
		GearFx.stop(name(now, "Glob" .. i))
	end
	now.own.fx = nil
end

return HugeFxVolcano
