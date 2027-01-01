--!strict
-- The haunted house: the smoke that says what mood it is in, the leaves and the ground it tears itself out of, a stomp under each foot, and its
-- skirts when it sits down. The story and its times are in vfx/HugeHouse/BRIEF.md. HugeController says what it does, the server decides
-- everything else.
local Client = script.Parent
local GearFx = require(Client:WaitForChild("GearFx"))
local Huge = require(game:GetService("ReplicatedStorage"):WaitForChild("Run"):WaitForChild("Huge"))
local HugeFx = require(Client:WaitForChild("HugeFx"))

local HugeFxHouse = {}

local V, N, NEW, TURN = Vector3.new, NumberRange.new, CFrame.new, CFrame.Angles
local UP = Vector3.yAxis
local span, soft, over, roll = GearFx.span, GearFx.soft, GearFx.over, GearFx.roll
local hex = Color3.fromHex
local LILAC, PLUM, PLUM2, CREAM = hex("EADDF4"), hex("9A4BC0"), hex("5D2A80"), hex("FFF3DC")
local RUST, AMBER = hex("E0592A"), hex("F4A62C")
local TOP = 9.6 -- from the joint of its chimney up to where the smoke comes out
local JOLTS = { 0.35, 0.85, 1.25 } -- seconds after it stirs, sooner each time

local function name(now: any, what: string): string
	return `HugeHouse{now.part:GetAttribute("Index") or 0}{what}`
end
local function mouth(now: any): CFrame
	return now.rig.joints.Chimney.frame * NEW(0, TOP * now.scale, 0)
end

-- Leaves ---------------------------------------------------------------------------------------------------------------------------------------------

-- Half of them rust and half amber. They fly fast, are stopped by the air, and come down in their own time.
local function leaves(cast: GearFx.Cast, at: CFrame, count: number, speed: number, wide: number, box: number, life: number)
	if GearFx.far(at.Position) then
		return
	end
	for i, color in { RUST, AMBER } do
		local many = math.ceil(count / 2)
		for k = 1, math.min(3, many) do -- from three places each, not from one
			local a, b = roll(cast.seed, count + i * 7 + k), roll(cast.seed, count + i * 9 + k + 50)
			GearFx.throw(GearFx.spot(cast, at * NEW((a - 0.5) * box, 0, (b - 0.5) * box)), "HugeLeaf", math.ceil(many / 3), {
				EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(wide, wide), Speed = N(speed * 0.45, speed), Drag = 2.2, Acceleration = UP * -11 + V(1.5, 0, 0.8), Lifetime = N(life * 0.6, life), RotSpeed = N(-130, 130),
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2.7, 0.7), NumberSequenceKeypoint.new(0.85, 2.7, 0.7), NumberSequenceKeypoint.new(1, 0) }), Color = ColorSequence.new(color), LightInfluence = 0.6,
			})
		end
	end
end

-- Smoke ------------------------------------------------------------------------------------------------------------------------------------------------

type Smoke = { cast: GearFx.Cast, spot: Attachment, at: number, which: number }
local function smoke(now: any): Smoke?
	local own = now.own.smoke :: Smoke?
	if own and not own.cast.gone then
		return own
	elseif not GearFx.on() then
		return nil
	end
	local cast = GearFx.start(name(now, "Smoke"), workspace:GetServerTimeNow(), 1e6, function() end)
	local new: Smoke = { cast = cast, spot = GearFx.spot(cast, CFrame.identity), at = 0, which = 0 }
	now.own.smoke = new
	return new
end
local CLOUDS = { -- one emitter for every kind of cloud
	Cosy = { "HugeCloud", { Lifetime = N(3.2, 4), Speed = N(6.5, 8), Drag = 0.45, Acceleration = V(1.6, 0.3, 0.6), SpreadAngle = Vector2.new(6, 6), Rotation = N(-25, 25), RotSpeed = N(-14, 14), Color = ColorSequence.new(LILAC), LightInfluence = 0.55 }, { 3.5, 10.5, 0 } },
	Angry = { "HugeCloud", { Lifetime = N(1, 1.35), Speed = N(30, 42), Drag = 3, SpreadAngle = Vector2.new(15, 15), Rotation = N(-40, 40), RotSpeed = N(-40, 40), Color = ColorSequence.new(PLUM, PLUM2), LightInfluence = 0.45 }, { 4, 12.5, 0 } },
	Snore = { "HugeCurl", { Lifetime = N(2.8, 3.4), Speed = N(5, 6), Drag = 0.4, Acceleration = V(0.9, 0.2, 0.3), SpreadAngle = Vector2.new(5, 5), Rotation = N(-14, 14), RotSpeed = N(8, 16), Color = ColorSequence.new(LILAC), LightInfluence = 0.55 }, { 2.6, 9.5, 0 } },
	Burp = { "HugeRing", { Lifetime = N(2, 2), Speed = N(7, 7), Drag = 1.1, Rotation = N(-4, 4), Color = ColorSequence.new(LILAC), LightInfluence = 0.5, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.8, 0), NumberSequenceKeypoint.new(1, 1) }) }, { 4.5, 13, 16 } },
} :: { [string]: { any } }
local function puff(now: any, kind: string, count: number, big: number)
	local own = smoke(now)
	if not own or not HugeFx.seen(own.spot.WorldCFrame.Position) then
		return
	end
	local item = own.spot:FindFirstChild(kind) :: ParticleEmitter?
	if not item then
		local row = CLOUDS[kind]
		local new = GearFx.emitter(own.spot, row[1], row[2])
		local size = row[3]
		local k = now.scale * big
		new.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, size[1] * k), NumberSequenceKeypoint.new(0.3, size[2] * k * 0.82, size[2] * k * 0.15), NumberSequenceKeypoint.new(0.72, size[2] * k, size[2] * k * 0.15), NumberSequenceKeypoint.new(1, size[3] * k) }) -- it does not fade, it gets small
		new.Name = kind
		item = new
	end
	(item :: ParticleEmitter):Emit(count)
end

-- Every frame. What leaves its chimney depends on its mood: soft clouds, nothing at all, or curls.
function HugeFxHouse.breathe(now: any, mode: string)
	if not HugeFx.seen(now.at) then
		return
	end
	local own = smoke(now)
	if not own then
		return
	end
	own.spot.WorldCFrame = NEW(mouth(now).Position) -- it rises straight, whichever way the house leans
	if now.clock < own.at then
		return
	end
	if mode == "Still" or mode == "Lean" then
		own.at, own.which = now.clock + 1.15 + 0.35 * roll(own.which, 3), own.which + 1
		puff(now, "Cosy", 1, 1)
	elseif mode == "Sleep" then
		own.at = now.clock + 2.24 -- as long as one of its breaths
		puff(now, "Snore", 1, 1)
	elseif mode == "Carry" then
		own.at = now.clock + 0.7
		puff(now, "Angry", 1, 0.9)
	end
end

-- It gets up --------------------------------------------------------------------------------------------------------------------------------------------------

-- Three jolts. since: when it began.
function HugeFxHouse.stir(now: any, since: number)
	if not GearFx.on() or not HugeFx.seen(now.at) then
		return
	end
	local at, scale, half = now.at, now.scale, Huge.House.half * now.scale
	local cast: GearFx.Cast
	local soil = HugeFx.soil(at + V(0, 0, half + 4))
	local hole, torn
	cast = GearFx.start(name(now, "Stir"), since, 2.1, function(t)
		if not hole then
			hole, torn = HugeFx.hole(cast, at)
		end
		local wide = half * 2
		for i, jolt in JOLTS do
			wide += half * 0.42 * (if GearFx.calm() then soft(span(t, jolt, jolt + 0.3)) else over(span(t, jolt, jolt + 0.1), 1.6))
			GearFx.beat(cast, t, jolt, "Jolt" .. i, function()
				local top = now.rig.joints.Body.frame
				for side = 1, 4 do -- dust from under the edge of the roof
					local turn = TURN(0, side * math.pi / 2 + 0.3 * i, 0)
					HugeFx.crumbs(cast, soil, top * turn * NEW(0, 14 * scale, 10.5 * scale), 2 + i, 0.8 * scale, 5, 170, 1.4)
				end
				leaves(cast, top * NEW(0, 11 * scale, 10 * scale), 4 + 2 * i, 13 + 3 * i, 75, 20 * scale, 2)
				HugeFx.dust(cast, soil, at, half * 1.06, 6 + i * 2, (2.6 + 0.8 * i) * scale, 6 + 2 * i, true)
			end)
		end
		hole.Size, torn.Transparency = V(wide, 0.05, wide), if t < JOLTS[1] then 1 else 0.15 + 0.85 * span(t, 1.9, 2.1)
	end)
end

local BLAST = { { 0.9, 13, 19, 14, 0, 0.42 }, { 2.3, 13, 22, 15, 0.03, 0.46 }, { -1.1, 13, 23, 15, 0.02, 0.44 }, { -2.4, 12, 17, 13, 0.05, 0.4 } }
local ROOTS = { { 5, 5, 0 }, { -5.5, 3.5, 0.08 }, { 4, -5.5, 0.14 }, { -4, -4.5, 0.05 } }

-- Out of the ground, roots and all. open: it has legs out here. Inside a building only its leaves and its smoke are seen.
function HugeFxHouse.rise(now: any, open: boolean)
	if not GearFx.on() or not HugeFx.seen(now.at) then
		return
	end
	GearFx.stop(name(now, "Stir"))
	local at, scale, calm = now.at, now.scale, GearFx.calm()
	local half, middle = Huge.House.half * scale, NEW(now.at) * TURN(0, now.yaw, 0)
	local cast: GearFx.Cast
	local soil = HugeFx.soil(at + V(0, 0, half + 4))
	local plates, waves, clods, pours, hole, torn
	local dropped = 0
	-- what the chimney held back
	local smokes = {}
	local plum: HugeFx.Soil = table.clone(soil)
	plum.dark, plum.mid, plum.light = PLUM2, PLUM, hex("C982E0")
	cast = GearFx.start(name(now, "Rise"), workspace:GetServerTimeNow(), 5.4, function(t)
		local frame, lifted = now.rig.joints.Body.frame, math.max(0, now.lift)
		if not plates then
			plates = if open then HugeFx.plates(cast, soil, 12, half * 1.02, true) else {}
			hole, torn = HugeFx.hole(cast, at)
			clods = if open then HugeFx.clods(cast, soil, 9, at + UP, half * 0.9, 15, 36 * scale, 2.6 * scale) else {}
			waves, pours = {}, {}
			for i = 1, if open then HugeFx.some(#BLAST) else 0 do
				local row = BLAST[i]
				waves[i] = HugeFx.jet(cast, soil, row[1], half * 1.35, row[2] * scale, row[3] * scale, row[4] * scale, row[5], row[6])
			end
			for i = 1, if open then HugeFx.some(#ROOTS) else 0 do
				pours[i] = HugeFx.pour(cast, soil, (if i % 2 == 0 then 7 else 9) * scale)
			end
			for i, row in { { 1.1, 15, 25, 15, 0, 0.85 }, { -2, 8, 15, 11, 0.05, 0.5 } } do
				smokes[i] = HugeFx.jet(cast, plum, row[1], 0, row[2] * scale, row[3] * scale, row[4] * scale, row[5], row[6])
			end
		end
		GearFx.beat(cast, t, 0, "Up", function()
			leaves(cast, frame * NEW(0, 5 * scale, 0), 26, 46, 88, 30 * scale, 3)
			puff(now, "Angry", HugeFx.some(5), 1.25)
			if open then
				HugeFx.dust(cast, soil, at, half * 1.25, 14, 7 * scale, 17, true)
				HugeFx.crumbs(cast, soil, NEW(at + UP * 2), 10, 1.2 * scale, 46, 62, 1.5)
			end
		end)
		if torn then
			local size = half * 3.5 * over(math.min(1, t / 0.14), 0.8)
			hole.Size, torn.Transparency = V(size, 0.05, size), if open then soft(span(t, 4.2, 5.2)) else 1
		end
		HugeFx.open(plates, middle, function(one)
			return 0.85 * HugeFx.settle(t, one, 2.9, calm)
		end)
		HugeFx.fly(clods, t)
		for _, wave in waves do
			HugeFx.spout(wave, middle, t)
		end
		local pipe = NEW(mouth(now).Position - UP * 0.5) * TURN(0, now.yaw, 0)
		for _, one in smokes do
			HugeFx.spout(one, pipe, t)
		end
		for i, pour in pours do -- it runs out from between its roots, and hangs on to it
			local row = ROOTS[i]
			local top = (frame * NEW(row[1] * scale, -1.5 * scale, row[2] * scale)).Position
			local share = span(t, 0.15 + row[3], 0.4 + row[3]) * (1 - span(t, 1.2 + row[3] * 3, 2 + row[3] * 3))
			HugeFx.run(pour, top, V(top.X, at.Y + 0.2, top.Z), if lifted > 2 then share else 0)
		end
		if open and t > 0.3 and t < 2.4 and t > dropped then
			dropped = t + 0.24
			local a = roll(cast.seed, math.floor(t * 20))
			HugeFx.crumbs(cast, soil, frame * NEW((a - 0.5) * 14 * scale, -2 * scale, (roll(cast.seed, math.floor(t * 20) + 9) - 0.5) * 14 * scale), 2, 1 * scale, 5, 180, 1.3)
		end
	end)
end

-- It walks ------------------------------------------------------------------------------------------------------------------------------------------------------

local KICK = { { 1, 8, 10, 9, 0, 0.2 }, { -1.3, 8, 9, 8.5, 0.02, 0.18 }, { 3, 7, 11, 9, 0.03, 0.22 } }
-- One foot is down.
function HugeFxHouse.step(now: any, corner: string, at: Vector3)
	if not GearFx.on() or not HugeFx.seen(at) then
		return
	end
	local scale, calm = now.scale, GearFx.calm()
	local cast: GearFx.Cast
	local soil = HugeFx.soil(at)
	local low = HugeFx.level(at)
	local middle = NEW(low) * TURN(0, now.yaw + 0.5, 0)
	local plates, cracks, waves
	cast = GearFx.start(name(now, "Step" .. corner), workspace:GetServerTimeNow(), 2.6, function(t)
		if not plates then
			plates, waves = HugeFx.plates(cast, soil, 4, 7 * scale), {}
			cracks = HugeFx.cracks(cast, soil, low, 6, 3 * scale, 15 * scale, 1.35 * scale)
			for i = 1, HugeFx.some(#KICK) do
				local row = KICK[i]
				waves[i] = HugeFx.jet(cast, soil, row[1], 3.4 * scale, row[2] * scale, row[3] * scale, row[4] * scale, row[5], row[6])
			end
			HugeFx.dust(cast, soil, low, 8 * scale, 12, 6.4 * scale, 19)
			leaves(cast, NEW(low + UP), 5, 19, 50, 8 * scale, 1.3)
			if not GearFx.far(low) then -- the lines of the blow, behind the foot, for a fifth of a second
				GearFx.throw(GearFx.spot(cast, NEW(low + UP * 4.2 * scale)), "HugeHit", 1, { Lifetime = N(0.24), Rotation = N(-6, 6), ZOffset = -4 * scale, Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 11 * scale), NumberSequenceKeypoint.new(0.3, 21 * scale), NumberSequenceKeypoint.new(1, 23 * scale) }), Color = ColorSequence.new(CREAM), LightInfluence = 0.2, Transparency = NumberSequence.new(if GearFx.flashes() then 0 else 0.45) })
			end
		end
		HugeFx.split(cracks, if calm then soft(t / 0.3) else span(t, 0, 0.12), soft(span(t, 1.8, 2.5)))
		HugeFx.open(plates, middle, function(one)
			return HugeFx.settle(t, one, 1.1, calm)
		end)
		for _, wave in waves do
			HugeFx.spout(wave, middle, t)
		end
	end)
	if now.clock > (now.done.Puff or 0) then -- two feet at a time, and one pair of clouds for both
		now.done.Puff = now.clock + 0.5
		puff(now, "Angry", 2, 1)
	end
end

-- It sits down ---------------------------------------------------------------------------------------------------------------------------------------------------

-- at: the middle of what it sits on. lands: when. small: it only leans against a wall.
function HugeFxHouse.sit(now: any, at: Vector3, lands: number, radius: number, small: boolean)
	if not GearFx.on() or not HugeFx.seen(at) then
		return
	end
	local scale = now.scale
	local cast: GearFx.Cast
	local soil = HugeFx.soil(at + V(0, 0, radius + 3))
	soil.dust = soil.dust:Lerp(CREAM, 0.45)
	local hole, torn
	local own = if small then nil else smoke(now)
	if own then
		own.at = now.clock + 4 -- it has to swallow first
	end
	cast = GearFx.start(name(now, "Sit"), lands, 4.4, function(t)
		if not hole then
			hole, torn = HugeFx.hole(cast, at)
		end
		GearFx.beat(cast, t, 0, "Down", function()
			-- the skirt: one row that runs out far and low, and a fat one that stays at its feet
			HugeFx.dust(cast, soil, at, radius * (if small then 1.05 else 1.3), if small then 8 else 22, (if small then 6 else 9.5) * scale, if small then 18 else 27, true)
			if not small then
				HugeFx.dust(cast, soil, at + UP * 0.5, radius * 1.22, 14, 9 * scale, 8, true)
			end
			leaves(cast, NEW(at + UP * 3), if small then 8 else 26, 44, 84, radius * 2.7, 3.2)
			HugeFx.crumbs(cast, soil, NEW(at + UP), 10, 0.9 * scale, 34, 80, 1)
		end)
		local size = radius * 3.9 * over(math.min(1, t / 0.12), 1)
		hole.Size, torn.Transparency = V(size, 0.05, size), soft(span(t, 2.6, 4))
		if not small then
			GearFx.beat(cast, t, 2, "Burp", function()
				puff(now, "Burp", 1, 1)
			end)
		end
	end)
end

function HugeFxHouse.gone(now: any)
	for _, what in { "Smoke", "Stir", "Rise", "Sit", "StepFR", "StepFL", "StepBR", "StepBL" } do
		GearFx.stop(name(now, what))
	end
	now.own.smoke = nil
end

return HugeFxHouse
