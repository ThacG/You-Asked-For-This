--!strict
-- The sky whale: smoke out of its chimney, the funnel of wind under its mouth and what turns in it, tiles that come off its belly, pepper, the sneeze
-- with everything it ever took, and bubbles when it has the hiccups. The story and its times are in vfx/HugeWhale/BRIEF.md. HugeBodies/SkyWhale
-- says where its mouth is, the server decides everything else. Somebody may sit in it or be on the way up: nothing of this may be in their way.
local Client = script.Parent
local Players = game:GetService("Players")
local GearFx = require(Client:WaitForChild("GearFx"))
local HugeFx = require(Client:WaitForChild("HugeFx"))

local HugeFxWhale = {}

local V, N, NEW, TURN, S, K = Vector3.new, NumberRange.new, CFrame.new, CFrame.Angles, NumberSequence.new, NumberSequenceKeypoint.new
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local span, soft, over = GearFx.span, GearFx.soft, GearFx.over
local pool, puff = HugeFx.pool, HugeFx.puff
local hex = Color3.fromHex
local CREAM, SKY, WHITE, SOOT, PEPPER, HONEY, WOOD, TILE = hex("FFF6E4"), hex("B5DAF4"), hex("F4EEF8"), hex("6E6878"), hex("3A3038"), hex("FFD25A"), hex("B98A58"), hex("C4503C")
local AHH, HICCUP = 2, 3.2 -- seconds, as in the rules and in its body
local CLOSE = 9 -- nothing big comes closer to any eyes
local SPOUTS = 6
local NAMES = { "Smoke", "Suck", "Crumb", "Sneeze", "Hic", "Mill", "Peek" }

local function name(now: any, what: string): string
	return `HugeWhale{now.part:GetAttribute("Index") or 0}{what}`
end
local function mouth(now: any): Vector3
	return now.rig.joints.Jaw.frame * (V(0, 1, 15) * now.scale)
end
local function chimney(now: any): Vector3
	return now.rig.joints.Chimney.frame * (V(0, 5, 0) * now.scale)
end
-- Are these the eyes of somebody in there, or on the way?
local function inside(now: any): boolean
	local me = Players.LocalPlayer
	return me ~= nil and me:GetAttribute("Swallowed") == "SkyWhale" and me:GetAttribute("HugeBy") == now.part:GetAttribute("Index")
end
local function near(at: Vector3, reach: number): boolean
	local camera = workspace.CurrentCamera
	return camera ~= nil and (camera.CFrame.Position - at).Magnitude < reach
end
local function cloud(size: number, color: Color3, speed: number, life: number): { [string]: any }
	return { EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(18, 18), Speed = N(speed * 0.7, speed), Drag = 1.8, Acceleration = UP * 1.4, Lifetime = N(life * 0.8, life), RotSpeed = N(-12, 12), Size = GearFx.swell(size * 0.35, size, 0, size * 0.12), Color = ColorSequence.new(color), LightInfluence = 0.45 }
end
local function planks(soil: HugeFx.Soil): HugeFx.Soil
	local wood = table.clone(soil)
	wood.top, wood.mid, wood.dark, wood.dust, wood.material, wood.loose, wood.pictures = WOOD, WOOD, hex("8A5F3C"), hex("E3C9A4"), Enum.Material.WoodPlanks, Enum.Material.WoodPlanks, {}
	return wood
end

-- It smokes, all is well --------------------------------------------------------------------------------------------------------------------------------------------

local function smoke(now: any, fx: any)
	local calm, scale = GearFx.calm(), now.scale
	local cast: GearFx.Cast
	local puffs
	local nextAt, k = 0, 0
	cast = GearFx.start(name(now, "Smoke"), workspace:GetServerTimeNow(), 1200, function(t)
		puffs = puffs or pool(cast, 3, { "HugeCloud" }, { EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(7, 7), Speed = N(11, 13), Drag = 0.35, Acceleration = V(2.2, 0.2, 0.5), Lifetime = N(2.8, 3.5), RotSpeed = N(-9, 9), Size = S({ K(0, 3 * scale), K(0.3, 8.5 * scale, 1), K(0.75, 11.5 * scale, 1.4), K(1, 0) }), Color = ColorSequence.new(WHITE), LightInfluence = 0.4 })
		if fx.smokes and t >= nextAt then -- two and a pause, like somebody with a pipe
			k += 1
			nextAt = t + (if k % 3 == 0 then 1.5 else 0.55) * (if calm then 2 else 1)
			puff(puffs, NEW(chimney(now)))
		end
	end)
end

-- It breathes in -----------------------------------------------------------------------------------------------------------------------------------------------------

-- How high on the funnel each swoosh is, where it begins, how long it is in radians, and how far it climbs.
local BANDS = { { 0.04, 0.4, 2.1, 0.13 }, { 0.17, 3.4, 2.4, 0.13 }, { 0.3, 1.2, 2.3, 0.14 }, { 0.42, 4.6, 2.5, 0.13 }, { 0.55, 2.3, 2.4, 0.13 }, { 0.67, 5.6, 2.5, 0.12 }, { 0.8, 3.1, 2.4, 0.1 } }
local function suck(now: any, at: Vector3, lands: number, radius: number)
	local calm, scale = GearFx.calm(), now.scale
	local cast: GearFx.Cast
	local soil, low = HugeFx.soil(at + V(0, 0, radius)), HugeFx.level(at)
	local bands, lumps, leaves, dust
	local leafAt, dustAt, turn = -2.4, -2.45, 0
	cast = GearFx.start(name(now, "Suck"), lands, 1.9, function(t, dt)
		if not bands then
			bands, lumps = {}, {}
			for i, row in BANDS do
				if not calm or i % 2 == 0 then
					local a, b = GearFx.spot(cast, CFrame.identity), GearFx.spot(cast, CFrame.identity)
					table.insert(bands, { row = row, i = i, a = a, b = b, beam = GearFx.beam(cast, "HugeWind", a, b, { Segments = 14, LightInfluence = 0.25, Color = ColorSequence.new(if i % 3 == 2 then SKY else CREAM), Enabled = false }) })
				end
			end
			local wood = planks(soil)
			for i = 1, HugeFx.some(if radius > 9 then 9 else 6) do -- turf from below, and what was there goes up when it slurps
				local late = i > 4
				local size = (if late then 3.6 else 2.4) * (0.7 + 0.6 * GearFx.roll(cast.seed, i))
				local of = if late then wood else soil
				lumps[i] = { late = late, size = size, part = GearFx.part(cast, if late then "Plank" else "Clod", if late then V(size * 0.5, 0.5, size * 1.7) else V(size, size * 0.5, size * 0.8), if late then of.top elseif i % 2 == 0 then of.top else of.dark, if late or i % 2 == 0 then of.material else of.loose), turn = i * 2.4, begins = if late then 0.02 + 0.05 * (i - 4) else -1.7 + 0.42 * i }
			end
			leaves = pool(cast, 3, { "HugeLeaf" }, { EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(10, 10), Speed = N(20, 26), Drag = 0.3, Acceleration = UP * 9, Lifetime = N(0.9, 1.3), Size = S({ K(0, 1.1), K(0.7, 1.6), K(1, 0) }), Color = ColorSequence.new(if soil.top.G > soil.top.R then soil.top:Lerp(hex("A7C957"), 0.5) else soil.mid), LightInfluence = 0.5 })
			dust = pool(cast, 4, { "HugeDust", "HugeDustB" }, { EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(5, 2), Speed = N(9, 13), Drag = 1, Lifetime = N(0.7, 1), Rotation = N(-7, 7), RotSpeed = N(0), Size = GearFx.swell(3.4, 5, 3), Color = ColorSequence.new(soil.dust), LightInfluence = 0.5, ZOffset = 1.2 })
		end
		local goes = soft(span(t, 0, 0.3)) -- pulled up from below
		local top, mine = mouth(now), inside(now)
		turn += dt * (if calm then 0.6 else 2.6 + 3.4 * span(t, -2, 0) + 6 * goes)
		local lean = (top - low) * FLAT
		local function on(h: number, a: number): Vector3 -- it stands on the ring and bends over to its mouth
			local far = (3 + 12 * h ^ 1.2) * scale * (1 - 0.72 * goes * h)
			return V(low.X, low.Y + (top.Y - low.Y) * h, low.Z) + lean * h * h + V(math.sin(a), 0, math.cos(a)) * far
		end
		for _, one in bands do
			local row, beam = one.row, one.beam
			local grow = (if calm then soft(span(t, -1.9, -1.3)) else over(span(t, -1.95 + one.i * 0.17, -1.6 + one.i * 0.17), 1)) * (1 - span(t, 0.2 + one.i * 0.012, 0.32 + one.i * 0.012))
			local h = row[1] + (1.02 - row[1]) * goes
			local long = row[3] * math.max(0.05, grow) * (1 - 0.4 * goes)
			local a0, a1 = row[2] + turn, row[2] + turn + long
			local a, b = on(h + row[4] * (1 - goes), a1), on(h, a0)
			local middle = on(h + row[4] / 2, (a0 + a1) / 2)
			beam.Enabled = grow > 0.05 and not mine and not near(middle, CLOSE) and not near(a, CLOSE) and not near(b, CLOSE)
			if beam.Enabled then
				local first, last = (on(h, a0 + 0.06) - b).Unit, (a - on(h + row[4] * (1 - goes), a1 - 0.06)).Unit
				one.a.WorldCFrame, one.b.WorldCFrame = CFrame.fromMatrix(b, first, first:Cross(UP).Unit), CFrame.fromMatrix(a, last, last:Cross(UP).Unit)
				local arm = 4 / 3 * math.tan(long / 4) * (3 + 12 * h ^ 1.2) * scale * (1 - 0.72 * goes * h)
				beam.CurveSize0, beam.CurveSize1 = arm, arm
				local wide = (6.5 + 7 * h) * scale * math.min(1, grow) * (1 - 0.5 * goes)
				beam.Width0, beam.Width1 = wide, wide
			end
		end
		for i, one in lumps do
			local age = t - one.begins
			local share = if one.late then span(t, one.begins, one.begins + 0.5) else if t < 0 then (age / 1.5) % 1 else math.min(1, (math.max(0, -one.begins) / 1.5) % 1 + t / 0.3)
			local shows = age > 0 and share < 0.98 and share > 0
			local spot = on(share, one.turn + turn * 1.1 + share * 5)
			one.part.Transparency = if shows and not (mine and near(spot, CLOSE)) then 0 else 1
			one.part.CFrame = NEW(if shows then spot else low) * TURN(t * 3 + i, t * 4 + i, 0)
		end
		if t < -0.1 then
			if t >= leafAt then
				leafAt = t + (if calm then 0.3 else 0.13)
				local a = math.random() * 6.28
				local out = V(math.sin(a), 0, math.cos(a))
				puff(leaves, CFrame.lookAlong(low + out * radius * 0.9 + UP * 1.5, (V(out.Z, 0.35, -out.X) - out * 0.55).Unit))
			end
			if t >= dustAt then
				dustAt = t + (if calm then 0.5 else 0.24)
				local a = math.random() * 6.28
				local out = V(math.sin(a), 0, math.cos(a))
				puff(dust, CFrame.lookAlong(HugeFx.level(low + out * radius) + UP * 1.3, (V(out.Z, 0, -out.X) * 0.8 - out).Unit))
			end
		end
		GearFx.beat(cast, t, 0, "Slurp", function()
			HugeFx.dust(cast, soil, low, radius * 0.55, 10, radius * 0.34, 8)
			HugeFx.crumbs(cast, soil, NEW(low + UP), 8, 1, 44, 22, 1)
		end)
		GearFx.beat(cast, t, 0.5, "Mmh", function()
			if not GearFx.far(top) and not mine then
				GearFx.throw(GearFx.spot(cast, CFrame.lookAlong(top + UP * 3, -now.rig.joints.Head.frame.LookVector)), "HugeCloud", 3, cloud(6 * scale, CREAM, 10, 1.1))
			end
		end)
	end)
end

-- Its belly is too full ------------------------------------------------------------------------------------------------------------------------------------------------

local DROPS = { { -1.6, 0.6, -1, 1 }, { 1.9, -0.8, -0.88, 0.8 }, { 0.3, 2.1, -0.8, 1.1 }, { -0.4, -2, -0.94, 0.9 } } -- x, z, when it lets go, how big
local function crumb(now: any, at: Vector3, lands: number, radius: number)
	local calm, scale = GearFx.calm(), now.scale
	local cast: GearFx.Cast
	local soil, low = HugeFx.soil(at + V(0, 0, radius)), HugeFx.level(at)
	local tiles, broken
	cast = GearFx.start(name(now, "Crumb"), lands, 3.6, function(t)
		if not tiles then
			tiles = {}
			for i, row in DROPS do
				local part = GearFx.part(cast, "Tile", (if i == 4 then V(1.6, 0.5, 6) else V(3.4, 0.7, 2.7)) * row[4], if i == 4 then WOOD else TILE:Lerp(hex("8E3428"), (i - 1) * 0.3), if i == 4 then Enum.Material.WoodPlanks else Enum.Material.SmoothPlastic)
				part.CastShadow = true
				tiles[i] = part
			end
		end
		local high = math.max(12, now.at.Y + 41 * scale - low.Y)
		for i, part in tiles do
			local row = DROPS[i]
			local p = span(t, row[3], -0.02 + i * 0.015)
			part.Transparency = if p > 0 and p < 1 then 0 else 1
			part.CFrame = NEW(low + V(row[1], 0.4 + high * (1 - p * p), row[2])) * TURN(p * (4 + i), i, p * 3 * (if i % 2 == 0 then 1 else -1))
		end
		GearFx.beat(cast, t, -1, "Off", function() -- a little plaster comes along
			HugeFx.crumbs(cast, planks(soil), NEW(low + UP * high), 5, 0.9, 7, 80, 1.1)
		end)
		if t >= 0 and not broken then
			local clay = table.clone(soil)
			clay.top, clay.mid, clay.dark, clay.material, clay.loose, clay.pictures = TILE, TILE, hex("8E3428"), Enum.Material.SmoothPlastic, Enum.Material.SmoothPlastic, {}
			broken = HugeFx.clods(cast, clay, 7, low + UP * 1.5, 1, 12, 20, 1.9)
			GearFx.beat(cast, t, 0, "Crash", function()
				HugeFx.dust(cast, soil, low, radius * 0.8, 8, radius * 0.6, 11)
				HugeFx.crumbs(cast, clay, NEW(low + UP), 7, 0.9, 26, 55, 1)
			end)
		end
		if broken then
			HugeFx.fly(broken, t)
		end
	end)
end

-- Pepper ------------------------------------------------------------------------------------------------------------------------------------------------------------------

local function mill(now: any)
	local at, scale = now.rig.joints.MillTop.frame.Position, now.scale
	if at.Y < -400 or GearFx.far(at) then
		return
	end
	local cast: GearFx.Cast
	cast = GearFx.start(name(now, "Mill"), workspace:GetServerTimeNow(), 1.8, function(t)
		for k, when in { 0.05, 0.25, 0.45 } do
			GearFx.beat(cast, t, when, "Grind" .. k, function()
				GearFx.throw(GearFx.spot(cast, NEW(now.rig.joints.MillTop.frame * (UP * 1.6 * scale))), "HugeClods", 5, { EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(70, 70), Speed = N(5, 10), Drag = 2, Acceleration = UP * -6, Lifetime = N(0.9, 1.4), Rotation = N(0, 360), RotSpeed = N(-90, 90), Size = S({ K(0, 0.6 * scale, 0.2), K(0.8, 0.6 * scale, 0.2), K(1, 0) }), Color = ColorSequence.new(PEPPER), LightInfluence = 0.5 })
			end)
		end
		GearFx.beat(cast, t, 0.5, "Puff", function()
			GearFx.throw(GearFx.spot(cast, CFrame.lookAlong(now.rig.joints.MillTop.frame * (UP * 1.6 * scale), UP, Vector3.xAxis)), "HugeCloud", 2, cloud(1.5 * scale, hex("C9C2C4"), 4, 0.9))
		end)
	end)
end

-- Ahh, aaahhh, ACHOO ------------------------------------------------------------------------------------------------------------------------------------------------------

local GASPS = { { -1.9, 0.5 }, { -1.15, 0.42 }, { -0.6, 0.34 } } -- when, and how long one takes
local function sneeze(now: any, lands: number)
	local calm, hard, scale = GearFx.calm(), GearFx.flashes(), now.scale
	local cast: GearFx.Cast
	local winds, root, tip, cone, front, lines
	local straight = false
	cast = GearFx.start(name(now, "Sneeze"), lands, 3.4, function(t)
		local at, mine = mouth(now), inside(now)
		local way = (-now.rig.joints.Body.frame.LookVector * FLAT).Unit
		if not winds then
			winds = {}
			for i = 1, if calm then 0 else 3 do
				local a, b = GearFx.spot(cast, CFrame.identity), GearFx.spot(cast, CFrame.identity)
				winds[i] = { a = a, b = b, beam = GearFx.beam(cast, "HugeWind", a, b, { Width0 = 5 * scale, Width1 = 5 * scale, Segments = 8, LightInfluence = 0.25, Color = ColorSequence.new(if i == 2 then SKY else CREAM), Enabled = false }) }
			end
		end
		-- Three gasps, each faster than the one before
		local goes = 0
		for k, row in GASPS do
			if t >= row[1] and t < row[1] + row[2] then
				goes = (t - row[1]) / row[2]
			end
			GearFx.beat(cast, t, row[1], "Gasp" .. k, function()
				if not GearFx.far(at) and not mine then
					GearFx.throw(GearFx.spot(cast, CFrame.lookAlong(at + way * 16 * scale, -way)), "HugeClods", 2 + k, { EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(22, 22), Speed = N(28, 40), Lifetime = N(0.4, 0.55), Rotation = N(0, 360), RotSpeed = N(-200, 200), Size = S({ K(0, 1.1 * scale, 0.3), K(0.7, 0.9 * scale, 0.3), K(1, 0) }), Color = ColorSequence.new(PEPPER), LightInfluence = 0.5 })
				end
			end)
		end
		for i, one in winds do
			one.beam.Enabled = goes > 0.02 and not mine and not near(at, CLOSE * 2)
			if one.beam.Enabled then
				local side = way:Cross(UP)
				local off = (side * (i - 2) * 13 + UP * (if i == 2 then 10 else -5)) * scale
				local head, back = soft(goes * 1.35), soft(math.max(0, goes * 1.35 - 0.35))
				local function on(p: number): Vector3
					return at + (way * 34 * scale + off) * (1 - p) ^ 1.4 + off * 0.3 * math.sin(p * math.pi)
				end
				local a, b = on(back), on(head)
				if (a - b).Magnitude > 1 then
					local first, last = (on(back + 0.03) - a).Unit, (b - on(head - 0.03)).Unit
					one.a.WorldCFrame, one.b.WorldCFrame = CFrame.fromMatrix(a, first, side), CFrame.fromMatrix(b, last, side)
					one.beam.CurveSize0, one.beam.CurveSize1 = (a - b).Magnitude * 0.33, (a - b).Magnitude * 0.33
				else
					one.beam.Enabled = false
				end
			end
		end
		if t < 0 then
			return
		end
		local out = (way - UP * 0.42).Unit
		if not cone then
			local camera = workspace.CurrentCamera
			straight = camera ~= nil and math.abs((camera.CFrame.Position - at).Unit:Dot(out)) > 0.84
			root, tip = GearFx.spot(cast, CFrame.identity), GearFx.spot(cast, CFrame.identity)
			cone = GearFx.beam(cast, "HugeAchoo", root, tip, { Segments = 10, LightInfluence = 0.2, Enabled = false })
			front, lines = HugeFx.sign(cast, "HugePoof"), HugeFx.sign(cast, "HugeHit")
			lines.image.ImageColor3 = HONEY
		end
		-- The cone, or a round cloud for whoever looks straight into it
		local long = 50 * scale * (if calm then soft(span(t, 0, 0.5)) else over(span(t, 0, 0.15), 1.2)) + 7 * t
		local leaves = math.max(0, t - 0.42) * 34 * scale
		local gone = soft(span(t, 0.62, 0.98))
		local from, to = at + out * leaves, at + out * (leaves + long)
		local shows = t < 0.98 and long > 1 and not mine and not near((from + to) / 2, 26 * scale)
		cone.Enabled = shows and not straight
		if cone.Enabled then
			local side = out:Cross(UP).Unit
			root.WorldCFrame, tip.WorldCFrame = CFrame.fromMatrix(from, out, side), CFrame.fromMatrix(to, out, side)
			cone.Width0, cone.Width1 = long * 0.78, long * 0.78
			cone.Transparency = S(gone)
		end
		HugeFx.show(front, at + out * 12 * scale, if shows and straight then long * 0.85 else 0, t * 20)
		front.image.ImageTransparency = gone
		local camera = workspace.CurrentCamera
		local toward = if camera then (camera.CFrame.Position - at).Unit else UP -- in front of its jaw, whoever looks
		HugeFx.show(lines, at + toward * 12 * scale, if hard and t < 0.34 and not mine then (44 + 46 * soft(t / 0.34)) * scale else 0, 8)
		GearFx.beat(cast, t, 0, "Achoo", function()
			if not GearFx.far(chimney(now)) then -- and the chimney pops
				GearFx.throw(GearFx.spot(cast, CFrame.lookAlong(chimney(now), UP, Vector3.xAxis)), "HugeCloud", 5, cloud(14 * scale, SOOT, 38, 1.7))
				GearFx.throw(GearFx.spot(cast, NEW(chimney(now))), "HugeRing", 1, { EmissionDirection = Enum.NormalId.Top, Orientation = Enum.ParticleOrientation.VelocityPerpendicular, Speed = N(19), Drag = 0.9, Lifetime = N(1.7), LightInfluence = 0.4, Color = ColorSequence.new(WHITE), Size = S({ K(0, 7 * scale), K(0.4, 17 * scale), K(0.85, 21 * scale), K(1, 0) }) })
			end
		end)
		for k, when in { 0.4, 0.55, 0.7 } do -- what is left of it rolls on
			GearFx.beat(cast, t, when, "Roll" .. k, function()
				if not GearFx.far(at) and not mine then
					GearFx.throw(GearFx.spot(cast, CFrame.lookAlong(at + out * (16 + k * 11) * scale, out)), "HugeCloud", 3, cloud((11 + k * 3) * scale, CREAM, 30, 1.7))
				end
			end)
		end
		GearFx.beat(cast, t, 0.25, "Grass", function()
			local hit = GearFx.ray(at, out * 120)
			if hit then
				local soil = HugeFx.soil(hit.Position)
				HugeFx.dust(cast, soil, hit.Position, 11 * scale, 12, 8 * scale, 19)
				HugeFx.crumbs(cast, soil, NEW(hit.Position + UP), 8, 1, 30, 65, 1.2)
			end
		end)
	end)
end

-- One thing leaves through the chimney.
local function spout(now: any, fx: any, zone: Instance, at: Vector3, lands: number, radius: number)
	local calm, scale = GearFx.calm(), now.scale
	local cast: GearFx.Cast
	local state: HugeFx.Crash?
	local front, tail, streak
	local been = {} :: { { at: Vector3, t: number } }
	fx.spouts = fx.spouts % SPOUTS + 1
	cast = GearFx.start(name(now, "Spout" .. fx.spouts), lands, 4, function(t)
		if not streak then
			front, tail = GearFx.spot(cast, CFrame.identity), GearFx.spot(cast, CFrame.identity)
			streak = GearFx.beam(cast, "HugeStreak", front, tail, { Width0 = radius * 0.8, Width1 = radius * 0.35, Segments = 8, LightInfluence = 0.3, Color = ColorSequence.new(CREAM), Enabled = false })
			if t < -1 and not GearFx.far(chimney(now)) then
				GearFx.throw(GearFx.spot(cast, CFrame.lookAlong(chimney(now), UP, Vector3.xAxis)), "HugeCloud", 3, cloud(8 * scale, WHITE, 18, 1.2))
			end
		end
		local lump = now.own.falls and now.own.falls[zone]
		if t < 0 and lump then
			local here = lump.part.Position
			table.insert(been, { at = here, t = t })
			while #been > 2 and t - been[1].t > 0.2 do
				table.remove(been, 1)
			end
			local way = here - been[1].at
			streak.Enabled = way.Magnitude > 4 and not calm and not near(here, CLOSE)
			if streak.Enabled then
				local side = way:Cross(UP)
				side = if side.Magnitude > 0.1 then side.Unit else Vector3.xAxis
				front.WorldCFrame, tail.WorldCFrame = CFrame.fromMatrix(here, way.Unit, side), CFrame.fromMatrix(been[1].at, way.Unit, side)
			end
		else
			streak.Enabled = false
		end
		state = HugeFx.crash(cast, t, state, at, radius)
	end)
end

-- Hic ----------------------------------------------------------------------------------------------------------------------------------------------------------------------

local BUBBLES = { { 0, 15, 2.4, 0 }, { 0.22, 9, 1.9, 12 }, { 0.42, 5.5, 1.45, -10 } } -- when, how big, how long, how far to the side
local function hiccup(now: any)
	local calm, scale = GearFx.calm(), now.scale
	local from = chimney(now)
	local cast: GearFx.Cast
	local signs
	cast = GearFx.start(name(now, "Hic"), workspace:GetServerTimeNow(), 3.1, function(t)
		if not signs then
			signs = {}
			for i = 1, if calm then 2 else 3 do
				signs[i] = HugeFx.sign(cast, "HugeHic")
			end
		end
		for i, sign in signs do
			local row = BUBBLES[i]
			local age = t - row[1]
			local at = from + V(row[4] + math.sin(age * 2.4 + i) * 1.2 + age * 2, 3 + 17 * (1 - math.exp(-age * 2.2)) + age * 4, age * 0.8) * scale
			local size = row[2] * scale * over(span(age, 0, 0.5), 1.3) * (0.8 + 0.2 * span(age, 0.3, row[3]))
			local shows = age > 0 and age < row[3]
			HugeFx.show(sign, at, if shows then size else 0, math.sin(age * 9) * 5 * (1 - span(age, 0, 0.8)))
			GearFx.beat(cast, t, row[1] + row[3], "Pop" .. i, function()
				if not GearFx.far(at) then
					GearFx.throw(GearFx.spot(cast, NEW(at)), "HugeBurst", 1, { Lifetime = N(0.3), Rotation = N(0, 360), RotSpeed = N(0), LightInfluence = 0.2, Color = ColorSequence.new(hex("B9CBF6")), Size = S({ K(0, size * 0.9), K(0.4, size * 1.5), K(0.8, size * 1.6), K(1, 0) }) })
				end
			end)
		end
	end)
end

-- It looks into a building.
local function peek(now: any, at: Vector3, lands: number, radius: number)
	local cast: GearFx.Cast
	local soil, low = HugeFx.soil(at), HugeFx.level(at)
	local hit = GearFx.ray(low + UP * 3, UP * 70)
	local high = if hit then hit.Position.Y - low.Y - 1 else 24
	cast = GearFx.start(name(now, "Peek"), lands, 2.4, function(t)
		for k, when in { -2, -1.3, -0.7, -0.2 } do
			GearFx.beat(cast, t, when, "Trickle" .. k, function()
				for i = 1, 1 + k do
					local turn = i / (1 + k) * 6.28 + k
					HugeFx.crumbs(cast, soil, NEW(low + V(math.sin(turn) * radius * 0.85, high, math.cos(turn) * radius * 0.85)), 2, 1, 5, 80, 1.3)
				end
			end)
		end
		GearFx.beat(cast, t, 0, "Dust", function()
			HugeFx.dust(cast, soil, low, radius * 0.9, 9, 4.6, 8)
		end)
	end)
end

-- Every frame, after its body has its place -----------------------------------------------------------------------------------------------------------------------------------

function HugeFxWhale.step(now: any, time: number, mode: string)
	local fx = now.own.fx
	if not fx then
		fx = { zones = setmetatable({}, { __mode = "k" }), nextAt = 0, mode = "", spouts = 0, smokes = false, knock = now.part:GetAttribute("Knock") or 0, hic = math.huge }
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
			if time > lands + 0.2 or not HugeFx.seen(at) then
				continue
			elseif kind == "Spout" then
				spout(now, fx, zone, at, lands, radius)
			elseif kind == "Peek" then
				peek(now, at, lands, radius)
			elseif mode ~= "Away" and kind == "Inhale" then
				suck(now, at, lands, radius)
			elseif mode ~= "Away" and kind == "Crumb" then
				crumb(now, at, lands, radius)
			end
		end
	end
	local pulls = GearFx.get(name(now, "Suck"))
	if pulls and mode ~= "Suck" and time < pulls.when - 0.15 then -- something else came up, such as pepper
		GearFx.stop(name(now, "Suck"))
	end
	if mode == "Away" then
		for _, what in { "Smoke", "Suck", "Sneeze", "Hic" } do
			GearFx.stop(name(now, what))
		end
		return
	end
	if not HugeFx.seen(now.at + UP * 40) then
		return
	end
	fx.smokes = (mode == "Swim" or mode == "Suck") and not inside(now)
	if fx.smokes and not GearFx.get(name(now, "Smoke")) then
		smoke(now, fx)
	end
	if mode == "Sneeze" and was ~= "Sneeze" and was ~= "" then
		sneeze(now, time + AHH)
	elseif mode == "Dizzy" and was == "Sneeze" then -- now, on the word of the server
		local cast = GearFx.get(name(now, "Sneeze"))
		if cast and math.abs(time - cast.when) < 0.5 then
			cast.when = time
		end
	end
	local beat = now.clock % HICCUP -- its body hops with the same clock
	if mode == "Dizzy" and beat < fx.hic and fx.hic < math.huge and now.clock - (now.own.burst or -9) > 1.5 and not inside(now) then
		hiccup(now)
	end
	fx.hic = if mode == "Dizzy" then beat else math.huge
	local knock = now.part:GetAttribute("Knock") or 0
	if knock > fx.knock then
		fx.knock = knock
		mill(now)
	end
end

-- It leaves, and takes everything of it along.
function HugeFxWhale.gone(now: any)
	for _, what in NAMES do
		GearFx.stop(name(now, what))
	end
	for i = 1, SPOUTS do
		GearFx.stop(name(now, "Spout" .. i))
	end
	now.own.fx = nil
end

return HugeFxWhale
