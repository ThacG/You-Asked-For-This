--!strict
-- The hydra: the dent where a beak lands, the star when two of its heads bump, what they shout at each other, the steam from their noses, the
-- bubble of the sleepy one that bursts, the tug of war over a house, and the small clouds that hang over five offended heads. The story and its
-- times are in vfx/HugeHydra/BRIEF.md. HugeBodies/Hydra says where its heads are, the server decides everything else.
local Client = script.Parent
local GearFx = require(Client:WaitForChild("GearFx"))
local HugeFx = require(Client:WaitForChild("HugeFx"))

local HugeFxHydra = {}

local V, N, NEW, TURN, S, K = Vector3.new, NumberRange.new, CFrame.new, CFrame.Angles, NumberSequence.new, NumberSequenceKeypoint.new
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local span, soft, over = GearFx.span, GearFx.soft, GearFx.over
local hex = Color3.fromHex
local CREAM, LILAC, TEAL, TEAL2 = hex("FFF3DC"), hex("B9B0D6"), hex("5DBBAC"), hex("3B857B")
local CRESTS = { { hex("E8503C"), hex("C23A2A") }, { hex("F79A3A"), hex("D9742A") }, { hex("FFD84E"), hex("E0A82E") }, { hex("5E92E0"), hex("3F68B8") }, { hex("A274D6"), hex("7A4CAE") } }
local SAME = 4.5 -- two heads that land so close to each other bump, as the rules count it
local RIP = 1.2 -- seconds they pull before it tears
local NAMES = { "Bonk", "Quarrel", "Pop", "Belly", "Tear", "ScrapA", "ScrapB", "Lean", "Sulk", "Huff" }

local function name(now: any, what: string): string
	return `HugeHydra{now.part:GetAttribute("Index") or 0}{what}`
end
local function head(now: any, i: number): CFrame
	return now.rig.joints["Head" .. i].frame
end
local function nose(now: any, i: number): Vector3
	return head(now, i) * (V(0, 2.1, 8.8) * now.scale)
end

-- Feathers of a crest, in its own colour, or its teal scales. They fly fast, the air stops them, and they sail down.
local function flakes(cast: GearFx.Cast, at: Vector3, count: number, pair: { Color3 }, speed: number, size: number)
	if not GearFx.far(at) then
		GearFx.throw(GearFx.spot(cast, NEW(at)), "HugePetal", count, {
			EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(62, 62), Speed = N(speed * 0.45, speed), Drag = 2.1, Acceleration = UP * -10 + V(1, 0, 0.6), Lifetime = N(1.5, 2.4), Rotation = N(0, 360), RotSpeed = N(-120, 120),
			Size = S({ K(0, size, size * 0.25), K(0.86, size, size * 0.25), K(1, 0) }), Color = ColorSequence.new(pair[1], pair[2]), LightInfluence = 0.5,
		})
	end
end
local function puff(cast: GearFx.Cast, at: Vector3, way: Vector3, count: number, size: number, color: Color3, speed: number, life: number)
	if not GearFx.far(at) then
		GearFx.throw(GearFx.spot(cast, CFrame.lookAlong(at, way)), "HugeCloud", count, { EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(16, 16), Speed = N(speed * 0.7, speed), Drag = 2.4, Acceleration = UP * 1.5, Lifetime = N(life * 0.8, life), RotSpeed = N(-14, 14), Size = GearFx.swell(size * 0.4, size, 0), Color = ColorSequence.new(color), LightInfluence = 0.5 })
	end
end

-- A beak lands ------------------------------------------------------------------------------------------------------------------------------------------

-- quiet: another head lands in the same place, and the star of the bump tells it.
local function peck(now: any, i: number, at: Vector3, lands: number, quiet: () -> boolean)
	local calm, scale = GearFx.calm(), now.scale
	local cast: GearFx.Cast
	local soil, low = HugeFx.soil(at + V(0, 0, 8)), HugeFx.level(at)
	local middle = NEW(low)
	local plates, front, tail, streak
	local been = {} :: { { at: Vector3, t: number } }
	cast = GearFx.start(name(now, "Peck" .. i), lands, 3.4, function(t)
		local here = head(now, i) * (V(0, 1.5, 2) * scale)
		if t > -0.5 and t < 0.05 and not calm then -- a torn streak behind it while it comes down
			table.insert(been, { at = here, t = t })
			while #been > 2 and t - been[1].t > 0.13 do
				table.remove(been, 1)
			end
			if not streak then
				front, tail = GearFx.spot(cast, CFrame.identity), GearFx.spot(cast, CFrame.identity)
				streak = GearFx.beam(cast, "HugeStreak", front, tail, { Width0 = 6 * scale, Width1 = 3 * scale, Segments = 8, LightInfluence = 0.3, Color = ColorSequence.new(CREAM), Enabled = false })
			end
			local way = here - been[1].at
			streak.Enabled = way.Magnitude > 4
			if way.Magnitude > 4 then
				local side = way:Cross(UP)
				side = if side.Magnitude > 0.1 then side.Unit else Vector3.xAxis
				front.WorldCFrame, tail.WorldCFrame = CFrame.fromMatrix(here, way.Unit, side), CFrame.fromMatrix(been[1].at - way * 0.4, way.Unit, side)
			end
		elseif streak then
			streak.Enabled = false
		end
		if t >= 0 and not plates then
			plates = if quiet() then {} else HugeFx.plates(cast, soil, 4, 2.9 * scale)
			for _, one in plates do -- round its cheeks, not under them
				one.far *= 1.7
			end
		end
		GearFx.beat(cast, t, 0, "Peck", function()
			if not quiet() then
				HugeFx.dust(cast, soil, low, 4.6 * scale, 8, 3.2 * scale, 10)
				HugeFx.crumbs(cast, soil, NEW(low + UP), 6, 0.8, 27, 55, 1)
				flakes(cast, head(now, i) * (V(0, 7, -2) * scale), 2, CRESTS[i], 17, 2)
			end
		end)
		if plates then
			HugeFx.open(plates, middle, function(one)
				return HugeFx.settle(t, one, 1.4, calm)
			end)
		end
		GearFx.beat(cast, t, 0.72, "Crumbs", function() -- it has a mouth full of ground
			HugeFx.crumbs(cast, soil, NEW(head(now, i) * (V(0, -1.5, 8) * scale)), 4, 0.8, 6, 70, 0.9)
		end)
	end)
end

-- Two of them wanted the same ---------------------------------------------------------------------------------------------------------------------------

local function bonk(now: any, a: number, b: number, at: Vector3, lands: number)
	local calm, hard, scale = GearFx.calm(), GearFx.flashes(), now.scale
	local cast: GearFx.Cast
	local soil, low = HugeFx.soil(at + V(0, 0, 9)), HugeFx.level(at)
	local sign, plates, clods
	cast = GearFx.start(name(now, "Bonk"), lands, 3.6, function(t)
		if t < 0 then
			return
		end
		local middle = (head(now, a).Position + head(now, b).Position) / 2
		if not sign then
			sign = HugeFx.sign(cast, "HugeOuch")
			sign.image.ImageTransparency = if hard then 0 else 0.35
			plates = HugeFx.plates(cast, soil, 6, 4 * scale)
			for _, one in plates do
				one.far *= 1.8
			end
			clods = HugeFx.clods(cast, soil, 3, low + UP, 4, 13, 26, 1.3)
		end
		-- The star stands behind both of them, and is bigger than both of them
		local camera = workspace.CurrentCamera
		local back = if camera then (middle - camera.CFrame.Position) * FLAT else Vector3.zero
		back = if back.Magnitude > 1 then back.Unit * 7 * scale else Vector3.zero
		local size = if hard then 33 * (if t < 0.13 then over(t / 0.13, 2.2) elseif t < 0.36 then 1 - 0.05 * math.sin(t * 50) else 1 - soft(span(t, 0.36, 0.54)) ^ 2) else 28 * math.sin(math.pi * span(t, 0, 0.9))
		HugeFx.show(sign, middle + UP * 5 * scale + back, if t < (if hard then 0.54 else 0.9) then size * scale else 0, if hard then (if t < 0.07 then -9 elseif t < 0.2 then 6 else -2) else 0)
		GearFx.beat(cast, t, 0, "Bonk", function()
			HugeFx.dust(cast, soil, low, 9 * scale, 11, 4 * scale, 13)
			HugeFx.crumbs(cast, soil, NEW(low + UP), 7, 0.9, 30, 55, 1.1)
			flakes(cast, head(now, a) * (V(0, 6, -1) * scale), 4, CRESTS[a], 30, 2.3 * scale)
			flakes(cast, head(now, b) * (V(0, 6, -1) * scale), 4, CRESTS[b], 30, 2.3 * scale)
			flakes(cast, middle + UP * 4, 5, { TEAL, TEAL2 }, 34, 1.5 * scale)
		end)
		HugeFx.open(plates, NEW(low), function(one)
			return HugeFx.settle(t, one, 1.8, calm)
		end)
		HugeFx.fly(clods, t)
	end)
end

-- They shout at each other. ends: nil for as long as it goes on, then how many seconds it took.
local SNORT = 0.68
local function quarrel(now: any, fx: any, since: number, pair: { number })
	local calm, scale = GearFx.calm(), now.scale
	local cast: GearFx.Cast
	local signs, snorts
	local nextAt, turn = 0.95, 0
	local state = { ends = nil :: number? }
	fx.quarrel = state
	cast = GearFx.start(name(now, "Quarrel"), since, 9, function(t)
		if not signs then
			signs, snorts = {}, {}
			for n, i in pair do
				signs[n] = HugeFx.sign(cast, "HugeScrawl", 2)
				for _, side in { 1, -1 } do
					local spot = GearFx.spot(cast, CFrame.identity)
					table.insert(snorts, { i = i, side = side, n = n, spot = spot, item = GearFx.emitter(spot, "HugeSnort", {
						EmissionDirection = Enum.NormalId.Front, Orientation = Enum.ParticleOrientation.VelocityParallel, Speed = N(21, 25), Drag = 3.4, Lifetime = N(0.6, 0.72), Rotation = N(0), RotSpeed = N(0), LightInfluence = 0.25, ZOffset = 3 * scale,
						Size = S({ K(0, 1.2 * scale), K(0.25, 6 * scale, 0.6), K(0.75, 6.8 * scale, 0.6), K(1, 0) }), Squash = S(0),
					}) })
				end
			end
		end
		local gone = if state.ends then soft(span(t, state.ends, state.ends + 0.2)) else 0
		for n, i in pair do
			local grow = (if calm then soft(span(t, 0.7, 1.1)) else over(span(t, 0.7 + n * 0.16, 0.95 + n * 0.16), 2)) * (1 - gone)
			local beat = math.floor(t / (if calm then 0.9 else 0.34)) + n
			local hop = if calm then 0 else math.abs(math.sin(t * 9 + n * 1.6)) * 0.9
			HugeFx.show(signs[n], head(now, i).Position + V(0, 14.5 + hop, 0) * scale + (if n == 1 then 1 else -1) * now.fan * 4.5 * scale, 12.5 * scale * grow, (beat % 3 - 1) * 9, beat)
		end
		if t >= nextAt and gone == 0 then -- one, then the other
			nextAt, turn = t + SNORT * (if calm then 2 else 1), turn % #pair + 1
			for _, one in snorts do
				if one.n == turn and not GearFx.far(now.at) then
					local frame = head(now, one.i)
					local way = frame.RightVector * one.side * 0.95 + UP * 0.5 - frame.LookVector * 0.35
					one.spot.WorldCFrame = CFrame.lookAlong(frame * (V(one.side * 1.6, 2.1, 8.4) * scale), way)
					one.item:Emit(1)
				end
			end
		end
		if state.ends and t > state.ends + 1 then
			task.defer(GearFx.stop, name(now, "Quarrel"))
			state.ends = nil
			fx.quarrel = nil
		end
	end)
end

-- The sleepy one is awake ---------------------------------------------------------------------------------------------------------------------------------

local function pop(now: any, at: Vector3)
	if GearFx.far(at) then
		return
	end
	local scale = now.scale
	local cast: GearFx.Cast
	cast = GearFx.start(name(now, "Pop"), workspace:GetServerTimeNow(), 1.6, function(t)
		GearFx.beat(cast, t, 0, "Pop", function()
			local spot = GearFx.spot(cast, NEW(at))
			GearFx.throw(spot, "HugeBurst", 1, { Lifetime = N(0.3), Rotation = N(0, 360), RotSpeed = N(0), ZOffset = 2, LightInfluence = 0.2, Size = S({ K(0, 3.4 * scale), K(0.35, 9 * scale), K(0.8, 10 * scale), K(1, 0) }) })
			GearFx.throw(spot, "HugeDrop", 4, { EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(58, 58), Speed = N(9, 16), Acceleration = UP * -42, Lifetime = N(0.9, 1.3), Rotation = N(-12, 12), LightInfluence = 0.3, Size = S({ K(0, 0.7 * scale), K(0.15, 1.5 * scale), K(0.9, 1.4 * scale), K(1, 0) }) })
		end)
	end)
end

-- Its belly --------------------------------------------------------------------------------------------------------------------------------------------------

local function belly(now: any, at: Vector3, lands: number)
	local scale, soil, low = now.scale, HugeFx.soil(at + V(0, 0, 14)), HugeFx.level(at)
	local cast: GearFx.Cast
	local waves
	cast = GearFx.start(name(now, "Belly"), lands, 1.7, function(t)
		local middle = NEW(HugeFx.level(now.at)) * TURN(0, now.yaw, 0)
		if not waves and t > -0.85 then -- it pushes the ground in front of itself like a bow
			waves = {}
			local camera = workspace.CurrentCamera
			local eyes = if camera then middle:PointToObjectSpace(camera.CFrame.Position) * FLAT else Vector3.zero
			for i, side in { 1, -1 } do
				local turn = side * 0.8
				if eyes.Magnitude > 1 and eyes.Unit:Dot(V(math.sin(turn), 0, math.cos(turn))) > 0.7 then -- a wave that comes straight at these eyes is only a stripe
					turn = side * 1.55
				end
				waves[i] = HugeFx.jet(cast, soil, turn, 13.5 * scale, 5.5 * scale, (8.5 - i) * scale, 11 * scale, -0.6 + i * 0.08, 0.55)
			end
		end
		for _, wave in waves or {} do
			HugeFx.spout(wave, middle, t)
		end
		GearFx.beat(cast, t, -0.3, "Slide", function()
			HugeFx.crumbs(cast, soil, middle * NEW(0, 1, 12 * scale), 7, 1, 26, 55, 1)
		end)
		GearFx.beat(cast, t, 0, "Flop", function()
			HugeFx.dust(cast, soil, low, 13.5 * scale, 11, 5 * scale, 10)
		end)
	end)
end

-- They take a house apart -----------------------------------------------------------------------------------------------------------------------------------

local function tear(now: any, at: Vector3, lands: number, radius: number)
	local calm, hard = GearFx.calm(), GearFx.flashes()
	local cast: GearFx.Cast
	local soil, low = HugeFx.soil(at + V(0, 0, radius + 5)), HugeFx.level(at)
	local wood = table.clone(soil)
	wood.top, wood.mid, wood.dark, wood.dust, wood.material, wood.loose, wood.pictures = hex("B98A58"), hex("B98A58"), hex("8A5F3C"), hex("E3C9A4"), Enum.Material.WoodPlanks, Enum.Material.WoodPlanks, {}
	local high, cracks, clods = radius * 0.75, nil :: any, nil :: any
	local side = TURN(0, now.yaw, 0).RightVector
	cast = GearFx.start(name(now, "Tear"), lands, 4.4, function(t)
		GearFx.beat(cast, t, 0, "Bite", function()
			for _, way in { side, -side } do
				HugeFx.crumbs(cast, wood, NEW(low + way * radius * 0.45 + UP * high), 5, 1, 24, 55, 1.1)
			end
			HugeFx.dust(cast, soil, low, radius * 0.9, 8, radius * 0.26, 8)
		end)
		if t >= 0 and not cracks then
			cracks = HugeFx.cracks(cast, soil, low, 5, radius * 0.55, radius * 1.25, 1.1)
		end
		local run = 0
		for i, when in { 0.3, 0.65, 0.95 } do -- once to you, once to me
			run += (if calm then soft(span(t, when, when + 0.3)) else over(span(t, when, when + 0.12), 1)) / 3
			GearFx.beat(cast, t, when, "Tug" .. i, function()
				HugeFx.crumbs(cast, wood, NEW(low + (if i % 2 == 0 then side else -side) * radius * 0.4 + UP * high), 4, 0.9, 18, 70, 1)
				HugeFx.dust(cast, soil, low, radius * 0.95, 4, radius * 0.2, 5)
			end)
		end
		if cracks then
			HugeFx.split(cracks, run, soft(span(t, 3, 4)))
		end
		if t >= RIP and not clods then
			clods = HugeFx.clods(cast, wood, 7, low + UP * high * 0.7, radius * 0.3, 17, 30, radius * 0.2)
		end
		GearFx.beat(cast, t, RIP, "Rip", function() -- and it gives
			HugeFx.dust(cast, wood, low, radius * 0.85, 14, radius * 0.5, 17)
			HugeFx.crumbs(cast, wood, NEW(low + UP * high * 0.6), 12, 1.1, 44, 60, 1.5)
			if not GearFx.far(low) then
				GearFx.throw(GearFx.spot(cast, NEW(low + UP * high)), "HugeHit", 1, { Lifetime = N(0.28), Rotation = N(-5, 5), ZOffset = -radius * 0.5, Size = S({ K(0, radius * 1.2), K(0.3, radius * 2.5), K(1, radius * 2.7) }), Color = ColorSequence.new(CREAM), LightInfluence = 0.2, Transparency = S(if hard then 0 else 0.45) })
			end
		end)
		if clods then
			HugeFx.fly(clods, t - RIP)
		end
	end)
end

local function scrap(now: any, which: string, at: Vector3, lands: number, radius: number)
	local cast: GearFx.Cast
	local state: HugeFx.Crash?
	cast = GearFx.start(name(now, which), lands, 3.8, function(t)
		state = HugeFx.crash(cast, t, state, at, radius)
	end)
end

-- It lies down against the wall of a building, and the wall comes in. way: into the room.
local function lean(now: any, at: Vector3, lands: number, radius: number)
	local cast: GearFx.Cast
	local soil, low = HugeFx.soil(at), HugeFx.level(at)
	local way = (TURN(0, now.yaw, 0) * Vector3.zAxis) :: Vector3
	local clods
	cast = GearFx.start(name(now, "Lean"), lands, 4, function(t)
		for i, when in { -1.5, -0.8 } do
			GearFx.beat(cast, t, when, "Push" .. i, function()
				HugeFx.crumbs(cast, soil, NEW(low - way * radius * 0.6 + UP * 11), 3 + i, 0.8, 9, 60, 1)
			end)
		end
		if t < 0 then
			return
		end
		if not clods then
			clods = HugeFx.clods(cast, soil, 7, low - way * radius * 0.6 + UP * 5, 3, 9, 19, 2.3, way * 14)
		end
		GearFx.beat(cast, t, 0, "Through", function()
			HugeFx.dust(cast, soil, low, radius * 0.8, 10, 4.4, 12)
			HugeFx.crumbs(cast, soil, CFrame.lookAlong(low - way * radius * 0.5 + UP * 6, UP, way) * TURN(-0.8, 0, 0), 9, 1, 30, 40, 1.3)
		end)
		HugeFx.fly(clods, t)
	end)
end

-- All five are offended -----------------------------------------------------------------------------------------------------------------------------------------

local WET = { 1, 3, 5 } -- over every second head, or it is a wall of clouds
local function sulk(now: any, fx: any, since: number)
	local calm, scale = GearFx.calm(), now.scale
	local cast: GearFx.Cast
	local clouds, sigh
	local sighAt, who = 1.5, 0
	local state = { ends = nil :: number? }
	fx.sulk = state
	cast = GearFx.start(name(now, "Sulk"), since, 90, function(t)
		for i = 1, 5 do -- one chin after the other
			GearFx.beat(cast, t, 0.5 + i * 0.13, "Chin" .. i, function()
				local at = head(now, i) * (V(0, 0, 3) * scale)
				local soil = HugeFx.soil(at + V(0, 2, 0))
				HugeFx.dust(cast, soil, at, 4 * scale, 4, 2.8 * scale, 7)
			end)
		end
		if not clouds then
			clouds = {}
			for k, i in WET do
				local spot = GearFx.spot(cast, CFrame.identity)
				clouds[k] = { i = i, sign = HugeFx.sign(cast, "HugeRain"), spot = spot, dropAt = 2.3 + k * 0.5, item = GearFx.emitter(spot, "HugeDrop", { -- falls onto its crest
					Speed = N(0, 1), EmissionDirection = Enum.NormalId.Bottom, Acceleration = UP * -34, Lifetime = N(0.72), Rotation = N(0), RotSpeed = N(0), LightInfluence = 0.3, ZOffset = 3 * scale, Size = S({ K(0, 0.5 * scale), K(0.25, 2.3 * scale), K(0.92, 2.3 * scale), K(1, 0) }),
				}) }
			end
		end
		local gone = if state.ends then span(t, state.ends, state.ends + 0.22) else 0
		for k, one in clouds do
			local grow = (if calm then soft(span(t, 1.5, 2.2)) else over(span(t, 1.3 + k * 0.42, 1.62 + k * 0.42), 1.5)) * (1 - soft(gone))
			local at = head(now, one.i).Position + V(math.sin(t * 0.7 + k * 2) * 0.7, 17.5 + math.sin(t * 1.3 + k) * 0.35, 0) * scale
			HugeFx.show(one.sign, at, 12 * scale * grow, math.sin(t * 0.9 + k) * 3)
			if t >= one.dropAt and not state.ends then
				one.dropAt = t + (if calm then 0.8 else 0.3) * (0.8 + 0.4 * GearFx.roll(cast.seed, math.floor(t * 7) + k))
				if not GearFx.far(at) then
					one.spot.WorldCFrame = NEW(at + V((GearFx.roll(cast.seed, math.floor(t * 9) + k * 3) - 0.5) * 7, -2.6, 0) * scale)
					one.item:Emit(1)
				end
			end
			if state.ends then
				GearFx.beat(cast, t, state.ends, "Shake" .. k, function()
					puff(cast, at, UP, 2, 3.4 * scale, LILAC, 7, 0.8)
				end)
			end
		end
		if t > sighAt and not state.ends then -- and one of them sighs, so that everybody hears it
			sighAt, who = t + 3.2, who % 5 + 1
			local at = nose(now, who)
			if not GearFx.far(at) then
				sigh = sigh or GearFx.spot(cast, CFrame.identity)
				local frame = head(now, who)
				sigh.WorldCFrame = CFrame.lookAlong(at - UP * scale, (-frame.LookVector * FLAT + UP * 0.25).Unit)
				local item = sigh:FindFirstChildOfClass("ParticleEmitter") or GearFx.emitter(sigh, "HugeCloud", { EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(9, 9), Speed = N(5, 7), Drag = 1.6, Acceleration = UP * 0.8, Lifetime = N(1.3, 1.7), RotSpeed = N(-12, 12), Size = GearFx.swell(1.1 * scale, 3.2 * scale, 0), Color = ColorSequence.new(hex("D8E6DC")), LightInfluence = 0.55 })
				item:Emit(2)
			end
		end
		if state.ends and t > state.ends + 1.4 then
			task.defer(GearFx.stop, name(now, "Sulk"))
			fx.sulk = nil
		end
	end)
end

-- Every frame, after its heads have their places ----------------------------------------------------------------------------------------------------------------

function HugeFxHydra.step(now: any, time: number, mode: string)
	local own = now.own
	local fx = own.fx
	if not fx then
		fx = { zones = setmetatable({}, { __mode = "k" }), pecks = {}, nextAt = 0, mode = "", scraps = 0 }
		own.fx = fx
	end
	now.fan = (TURN(0, now.yaw, 0) * Vector3.xAxis) :: Vector3 -- to its left, for what stands beside its heads
	local was = fx.mode
	fx.mode = mode
	if not GearFx.on() then
		return
	end
	local seen = HugeFx.seen(now.at)
	-- What it is about to do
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
			elseif kind == "Peck" then
				local i = math.clamp(zone:GetAttribute("Foot") or 1, 1, 5)
				local mine = { i = i, at = at, lands = lands, bumps = false }
				for n = #fx.pecks, 1, -1 do
					local other = fx.pecks[n]
					if time > other.lands + 1 then
						table.remove(fx.pecks, n)
					elseif other.i ~= i and not other.bumps and (other.at - at).Magnitude < SAME and math.abs(other.lands - lands) < 0.6 then
						mine.bumps, other.bumps = true, true
						bonk(now, other.i, i, (other.at + at) / 2, math.max(lands, other.lands))
					end
				end
				table.insert(fx.pecks, mine)
				peck(now, i, at, lands, function()
					return mine.bumps
				end)
			elseif kind == "Belly" then
				belly(now, at, lands)
			elseif kind == "Tear" then
				tear(now, at, lands, radius)
			elseif kind == "Scrap" then
				fx.scraps += 1
				scrap(now, if fx.scraps % 2 == 1 then "ScrapA" else "ScrapB", at, lands, radius)
			elseif kind == "Lean" then
				lean(now, at, lands, radius)
			end
		end
	end
	if mode == "Away" then
		fx.bubble = nil
		return
	end
	-- The bubble was there a moment ago
	local bubble = now.rig.joints.Bubble.frame.Position
	if bubble.Y > -200 then
		fx.bubble = bubble
	elseif fx.bubble then
		pop(now, fx.bubble)
		fx.bubble = nil
	end
	-- What mood it is in
	if mode == "Quarrel" then
		if seen and not fx.quarrel then
			local pair = {}
			for i = 1, 5 do
				local other = now.part:GetAttribute("Knot" .. i)
				if other and #pair < 2 then
					pair = { math.min(i, other), math.max(i, other) }
				end
			end
			for _, one in fx.pecks do -- the two that bumped just now, if it has two knots
				local other = one.bumps and now.part:GetAttribute("Knot" .. one.i)
				if other then
					pair = { math.min(one.i, other), math.max(one.i, other) }
				end
			end
			if #pair == 2 then
				quarrel(now, fx, if was == "Quarrel" or was == "" then time - 0.7 else time, pair)
			end
		end
	elseif fx.quarrel and not fx.quarrel.ends then
		local cast = GearFx.get(name(now, "Quarrel"))
		if cast then
			fx.quarrel.ends = time - cast.when
		else
			fx.quarrel = nil
		end
	end
	if mode == "Sulk" then
		if seen and (not fx.sulk or fx.sulk.ends) then
			sulk(now, fx, if was == "Sulk" or was == "" then time - 1.3 else time)
		end
	elseif fx.sulk and not fx.sulk.ends then
		local cast = GearFx.get(name(now, "Sulk"))
		if cast then
			fx.sulk.ends = time - cast.when
			for i = 1, 5 do -- it shakes it off
				flakes(cast, head(now, i) * (V(0, 6, 0) * now.scale), 1, CRESTS[i], 16, 1.8)
			end
		else
			fx.sulk = nil
		end
	end
end

-- It leaves, and takes everything of it along.
function HugeFxHydra.gone(now: any)
	for _, what in NAMES do
		GearFx.stop(name(now, what))
	end
	for i = 1, 5 do
		GearFx.stop(name(now, "Peck" .. i))
	end
	now.own.fx = nil
end

return HugeFxHydra
