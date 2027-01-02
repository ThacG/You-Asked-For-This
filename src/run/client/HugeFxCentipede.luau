--!strict
-- The giant centipede: dust under thirty-two feet, the prints of eight different shoes behind it, its breath when it has to rest, the star that
-- shows an open lace, a foot that taps, and the fall: one shell after the other, and everything it kept in its shoes flies out. The story and
-- its times are in vfx/HugeCentipede/BRIEF.md. HugeBodies/Centipede says where its shells are, the server decides everything else.
local Client = script.Parent
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GearFx = require(Client:WaitForChild("GearFx"))
local HugeArt = require(Client:WaitForChild("HugeArt"))
local HugeFx = require(Client:WaitForChild("HugeFx"))
local Huge = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Huge"))

local HugeFxCentipede = {}

local V, N, NEW, TURN, S, K = Vector3.new, NumberRange.new, CFrame.new, CFrame.Angles, NumberSequence.new, NumberSequenceKeypoint.new
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local span, soft, over = GearFx.span, GearFx.soft, GearFx.over
local hex = Color3.fromHex
local CREAM, MINT = hex("FFF3DC"), hex("8FF0C4")
local PIECES, LACES = Huge.Long.pieces, Huge.Long.need
local SOLE = 7 -- from the middle of a shell down to the ground
local BEAT = 9 -- how fast its legs swing, as in its body
local STRIP = 12 -- studs from one strip of prints to the next
local NAMES = { "Run", "Start", "Stop", "Rest", "Tied", "Tap", "Fall", "Knot", "Crash", "Lean" }

local function name(now: any, what: string): string
	return `HugeLong{now.part:GetAttribute("Index") or 0}{what}`
end
local function shell(now: any, i: number): CFrame
	return now.rig.joints["Seg" .. i].frame
end
-- Under a foot of this shell. Nothing while it climbs, because there is no ground below.
local function foot(now: any, i: number, side: number): Vector3?
	local frame = shell(now, i)
	return if frame.UpVector.Y > 0.8 then frame * (V(side * 5.6, -SOLE, 1) * now.scale) else nil
end
-- A few emitters that are used again and again, for what goes on for a long time.
type Pool = { spots: { Attachment }, items: { ParticleEmitter }, next: number }
local function pool(cast: GearFx.Cast, count: number, arts: { string }, props: { [string]: any }): Pool
	local all: Pool = { spots = {}, items = {}, next = 0 }
	for i = 1, count do
		all.spots[i] = GearFx.spot(cast, CFrame.identity)
		all.items[i] = GearFx.emitter(all.spots[i], arts[(i - 1) % #arts + 1], props)
	end
	return all
end
local function puff(all: Pool, at: CFrame, count: number?)
	if not GearFx.far(at.Position) then
		all.next = all.next % #all.spots + 1
		all.spots[all.next].WorldCFrame = at
		all.items[all.next]:Emit(count or 1)
	end
end
local function low(size: number, speed: number, soil: HugeFx.Soil): { [string]: any } -- a cloud that runs away over the ground
	return { EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(9, 3), Speed = N(speed * 0.6, speed), Drag = 3, Lifetime = N(0.75, 1.15), Rotation = N(-7, 7), RotSpeed = N(0), Size = S({ K(0, size * 0.6, size * 0.1), K(0.3, size, size * 0.2), K(1, size * 1.25, size * 0.2) }), Color = ColorSequence.new(soil.dust), LightInfluence = 0.5, ZOffset = 1.2 }
end

-- It runs -------------------------------------------------------------------------------------------------------------------------------------------------------

-- ends: nil for as long as it goes on.
local function run(now: any, fx: any)
	local calm, scale = GearFx.calm(), now.scale
	local cast: GearFx.Cast
	local soil, dust, crumbs
	local soilAt, laid, k = 0, nil :: number?, 0
	local prints = {} :: { { part: BasePart, picture: Decal, at: number } }
	local was = {} :: { number }
	local state = { ends = nil :: number? }
	fx.run = state
	cast = GearFx.start(name(now, "Run"), workspace:GetServerTimeNow(), 120, function(t)
		local own = now.own
		if not soil then
			soil = HugeFx.soil(shell(now, 1).Position - UP * SOLE * scale)
			dust, crumbs = pool(cast, 12, { "HugeDust", "HugeDustB" }, low(9 * scale, 9, soil)), pool(cast, 2, { "HugeClods" }, { EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(24, 24), Speed = N(13, 24), Acceleration = UP * -62, Lifetime = N(0.5, 0.8), Rotation = N(0, 360), RotSpeed = N(-260, 260), Size = S({ K(0, 1, 0.5), K(0.85, 1, 0.5), K(1, 0) }), Color = ColorSequence.new(soil.mid), LightInfluence = 0.75 })
		end
		local runs = not state.ends
		if runs and t > soilAt then -- it may run from grass onto a road
			soilAt = t + 1
			soil = HugeFx.soil(shell(now, 2).Position - UP * SOLE * scale)
			for _, item in dust.items do
				item.Color = ColorSequence.new(soil.dust)
			end
			for _, item in crumbs.items do
				item.Color = ColorSequence.new(soil.mid)
			end
		end
		-- A foot lands: every third, and for somebody who wants less, every sixth
		for i = 1, if runs then PIECES else 0 do
			for side = -1, 1, 2 do
				local id = i * 2 + (if side == 1 then 0 else 1)
				local step = math.floor((now.clock * BEAT - i * 0.9 + (if side == 1 then 0 else math.pi)) / (math.pi * 2))
				if was[id] and step > was[id] and (id + step) % (if calm then 6 else 3) == 0 then
					local at = foot(now, i, side)
					if at then
						k += 1
						local out = shell(now, i)
						puff(dust, CFrame.lookAlong(at + out.RightVector * side * 1.5 + UP * 2.2 * scale, out.RightVector * side + out.LookVector * 0.7 + UP * 0.1))
						if k % 5 == 0 then
							puff(crumbs, CFrame.lookAlong(at + UP, out.LookVector + UP * 0.9), 2)
						end
					end
				end
				was[id] = step
			end
		end
		-- Prints behind its tail
		local s, tail = own.s, now.rig.joints.Tail.frame
		if runs and s then
			if not laid or s - laid > STRIP * 3 or s < laid then
				laid = s
			elseif s - laid >= STRIP * scale and tail.UpVector.Y > 0.9 then
				laid = s
				local one = prints[1]
				if #prints < (if GearFx.few(10) < 7 then 6 else 9) then
					local part = GearFx.part(cast, "Prints", V(STRIP, 0.05, STRIP) * scale, Color3.new(1, 1, 1), Enum.Material.Fabric)
					part.Transparency = 1
					one = { part = part, picture = GearFx.picture(part, "HugeShoes", Enum.NormalId.Top, soil.dark), at = t }
				else
					table.remove(prints, 1)
				end
				table.insert(prints, one)
				local at, way = tail * (V(0, -SOLE, -2) * scale), (-tail.LookVector * FLAT).Unit
				local lies = HugeFx.lay(at, 4)
				one.at, one.picture.Color3 = t, soil.dark:Lerp(soil.mid, 0.25)
				one.part.CFrame = CFrame.fromMatrix(lies.Position, way:Cross(UP).Unit, UP)
			end
		end
		for _, one in prints do
			one.picture.Transparency = 0.12 + 0.88 * soft(span(t, one.at + 5, one.at + 6))
		end
		if state.ends and t > state.ends + 6 then
			task.defer(GearFx.stop, name(now, "Run"))
			state.ends = nil
		end
	end)
end

-- It shivers, and then all of it starts at once. goes: when.
local function start(now: any, goes: number)
	local scale = now.scale
	local cast: GearFx.Cast
	local soil, crumbs, dust
	cast = GearFx.start(name(now, "Start"), goes, 2, function(t)
		if not soil then
			soil = HugeFx.soil(shell(now, 1).Position - UP * SOLE * scale)
			crumbs = pool(cast, 4, { "HugeClods" }, { EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(26, 26), Speed = N(8, 20), Acceleration = UP * -62, Lifetime = N(0.5, 0.9), Rotation = N(0, 360), RotSpeed = N(-260, 260), Size = S({ K(0, 0.9, 0.5), K(0.85, 0.9, 0.5), K(1, 0) }), Color = ColorSequence.new(soil.mid), LightInfluence = 0.75 })
			dust = pool(cast, 6, { "HugeDust", "HugeDustB" }, low(8.5 * scale, 15, soil))
		end
		for k = 1, 5 do
			GearFx.beat(cast, t, -1.9 + k * 0.34, "Shiver" .. k, function()
				for i = k % 3 + 1, PIECES, 5 do
					local at = foot(now, i, if (i + k) % 2 == 0 then 1 else -1)
					if at then
						puff(crumbs, NEW(at + UP * 0.6) * TURN(math.pi / 2, 0, 0), GearFx.few(1 + k // 3))
					end
				end
			end)
		end
		for i = 1, 6 do
			GearFx.beat(cast, t, (i - 1) * 0.085, "Off" .. i, function()
				for side = -1, 1, 2 do
					local at, frame = foot(now, i, side), shell(now, i)
					if at then
						puff(dust, CFrame.lookAlong(at + UP * 1.8 * scale, frame.LookVector + frame.RightVector * side * 0.5))
						puff(crumbs, CFrame.lookAlong(at + UP, frame.LookVector + UP * 1.1), GearFx.few(2))
					end
				end
			end)
		end
	end)
end

-- It stops, and its shells run into each other.
local function stop(now: any, time: number)
	local scale = now.scale
	local cast: GearFx.Cast
	cast = GearFx.start(name(now, "Stop"), time, 2.4, function(t)
		local soil, head = HugeFx.soil(shell(now, 1).Position - UP * SOLE * scale), now.rig.joints.Head.frame
		GearFx.beat(cast, t, 0, "Brake", function()
			local way = -head.LookVector * FLAT
			for k = -2, 2 do -- a bow wave before its nose
				local turn = TURN(0, k * 0.5, 0) * way
				local size = 8.5 - math.abs(k) * 1.1
				if not GearFx.far(head.Position) then
					GearFx.throw(GearFx.spot(cast, CFrame.lookAlong(HugeFx.level(head.Position + turn * 9 * scale) + UP * size * 0.27, turn)), if k % 2 == 0 then "HugeDust" else "HugeDustB", 1, low(size * scale, 17, soil))
				end
			end
			HugeFx.crumbs(cast, soil, CFrame.lookAlong(HugeFx.level(head.Position + way * 8 * scale) + UP, UP, way) * TURN(-0.9, 0, 0), 6, 1, 26, 40, 1)
		end)
		for i = 1, PIECES, 2 do
			GearFx.beat(cast, t, 0.05 + i * 0.033, "Bump" .. i, function()
				local side = if i % 4 == 1 then 1 else -1
				local at = foot(now, i, side)
				if at and not GearFx.far(at) then
					GearFx.throw(GearFx.spot(cast, CFrame.lookAlong(at + UP * 1.5 * scale, shell(now, i).RightVector * side)), "HugeDust", 1, low(5.5 * scale, 9, soil))
				end
			end)
		end
	end)
end

-- It rests ------------------------------------------------------------------------------------------------------------------------------------------------------

local BREATH = 1.35
local function rest(now: any, fx: any)
	local calm, scale = GearFx.calm(), now.scale
	local cast: GearFx.Cast
	local breath, sweat
	local breathAt, sweatAt = 0.9, 1.5
	local winks = {} :: { HugeFx.Sign }
	local state = { ends = nil :: number? }
	fx.rest = state
	cast = GearFx.start(name(now, "Rest"), workspace:GetServerTimeNow(), 60, function(t)
		local head = now.rig.joints.Head.frame
		if not breath then
			breath = pool(cast, 2, { "HugeCloud" }, { EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(8, 8), Speed = N(8, 12), Drag = 2.2, Acceleration = UP * 1.6, Lifetime = N(1, 1.3), RotSpeed = N(-14, 14), Size = S({ K(0, 0.9 * scale), K(0.3, 6.2 * scale, 0.9), K(0.8, 6.6 * scale, 0.9), K(1, 0) }), Color = ColorSequence.new(CREAM), LightInfluence = 0.45, ZOffset = 2 })
			sweat = pool(cast, 2, { "HugeDrop" }, { EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(6, 6), Speed = N(12, 15), Acceleration = UP * -32, Lifetime = N(0.95, 1.15), Rotation = N(-10, 10), RotSpeed = N(0), LightInfluence = 0.3, ZOffset = 1.5, Size = S({ K(0, 0.6 * scale), K(0.15, 3 * scale), K(0.9, 2.9 * scale), K(1, 0) }) })
			for i = 1, LACES do
				winks[i] = HugeFx.sign(cast, "HugeWink")
			end
		end
		if not state.ends then
			if t >= breathAt then
				breathAt += BREATH * (if calm then 2 else 1)
				local mouth = head * (V(0, -2.6, 7.4) * scale)
				for side = -1, 1, 2 do
					puff(breath, CFrame.lookAlong(mouth, -head.LookVector + head.RightVector * side * 0.34 - UP * 0.12))
				end
			end
			if t >= sweatAt then
				sweatAt += BREATH * (if calm then 2 else 1) / 2
				local side = if math.floor(t / BREATH * 2) % 2 == 0 then 1 else -1
				puff(sweat, CFrame.lookAlong(head * (V(side * 4.4, 4.6, 3.4) * scale), head.RightVector * side * 0.6 + UP * 0.9))
			end
		end
		local camera = workspace.CurrentCamera
		for i, sign in winks do -- here, this one
			local joint = now.rig.joints["Lace" .. i].frame
			local size = 0
			if not state.ends and now.part:GetAttribute("Lace" .. i) and not now.part:GetAttribute("Tied" .. i) and joint.Position.Y > -200 then
				local beat = (t + i * 0.5) % 1.5
				size = (if calm then 0.85 else 0.72 + 0.5 * math.max(0, math.sin(math.pi * span(beat, 0, 0.32)))) * 4.4
				fx.open = fx.open or {}
				fx.open[i] = joint.Position
			end
			local toward = if camera then (camera.CFrame.Position - joint.Position).Unit else Vector3.zero
			HugeFx.show(sign, joint.Position + toward * 2.4 + V(0, 3.4, 0) * scale, size * scale, if calm then 0 else 8 * math.sin(t * 2.2 + i))
		end
		if state.ends and t > state.ends + 1.4 then
			task.defer(GearFx.stop, name(now, "Rest"))
			state.ends = nil
		end
	end)
end

local function tied(now: any, at: Vector3)
	local scale = now.scale
	local cast: GearFx.Cast
	local sign
	cast = GearFx.start(name(now, "Tied"), workspace:GetServerTimeNow(), 2.4, function(t)
		sign = sign or HugeFx.sign(cast, "HugeTied")
		local camera = workspace.CurrentCamera
		local front = at + (if camera then (camera.CFrame.Position - at).Unit * 2.5 else Vector3.zero)
		HugeFx.show(sign, front, if t < 0.42 then 10 * scale * (if GearFx.calm() then math.sin(math.pi * span(t, 0, 0.42)) else 0.5 + 0.5 * over(span(t, 0, 0.13), 2) - 0.9 * soft(span(t, 0.28, 0.42))) else 0, -6)
		GearFx.beat(cast, t, 0, "Petals", function()
			if not GearFx.far(at) then
				GearFx.throw(GearFx.spot(cast, NEW(at)), "HugePetal", 5, { EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(60, 60), Speed = N(8, 14), Drag = 1.8, Acceleration = UP * -9, Lifetime = N(1.2, 2), Rotation = N(0, 360), RotSpeed = N(-120, 120), Size = S({ K(0, 1.3, 0.2), K(0.85, 1.3, 0.2), K(1, 0) }), Color = ColorSequence.new(MINT, CREAM), LightInfluence = 0.3 })
			end
		end)
	end)
end

-- Tap, tap, TAP. The foot itself is moved here too, because only the ring knows which one it is.
local HOPS = { { -1.1, 0.5 }, { -0.55, 0.65 }, { 0, 1 } }
local function tap(now: any, fx: any, i: number, at: Vector3, lands: number, radius: number)
	local calm, scale = GearFx.calm(), now.scale
	local cast: GearFx.Cast
	local soil = HugeFx.soil(at)
	local left = (foot(now, i, 1) or at) - at
	local right = (foot(now, i, -1) or at) - at
	local side = if left.Magnitude < right.Magnitude then 1 else -1
	local sign
	cast = GearFx.start(name(now, "Tap"), lands, 2.2, function(t)
		local lift = 0
		for _, hop in HOPS do
			if t < hop[1] then -- up slowly, a moment in the air, down fast
				lift = hop[2] * (if t < hop[1] - 0.07 then over(span(t, hop[1] - 0.44, hop[1] - 0.2), 1) else 1 - span(t, hop[1] - 0.07, hop[1]))
				break
			end
		end
		fx.lift = { i = i, side = side, much = lift, until_ = lands + 0.3 }
		local low_ = HugeFx.level(at)
		for k = 1, 2 do
			GearFx.beat(cast, t, HOPS[k][1], "Tap" .. k, function()
				HugeFx.dust(cast, soil, low_, 2.6 * scale, 4, 2.6 * scale, 6)
			end)
		end
		sign = sign or HugeFx.sign(cast, "HugeHit")
		local camera = workspace.CurrentCamera
		local toward = if camera then ((camera.CFrame.Position - low_) * FLAT).Unit * 4 * scale else Vector3.zero
		HugeFx.show(sign, low_ + toward + UP * 2.2 * scale, if t >= 0 and t < 0.3 then radius * (if calm then 2.4 else 2 + 1.4 * soft(t / 0.3)) else 0, 4)
		GearFx.beat(cast, t, 0, "Tap", function()
			HugeFx.dust(cast, soil, low_, radius * 0.8, 9, 3.6 * scale, 12)
			HugeFx.crumbs(cast, soil, NEW(low_ + UP), 6, 0.9, 27, 50, 1)
		end)
	end)
end

-- The fall --------------------------------------------------------------------------------------------------------------------------------------------------------

-- Something it kept in its shoes: up, and then it sails down.
local function loot(cast: GearFx.Cast, at: Vector3, count: number, speed: number, scale: number)
	if not GearFx.far(at) then
		GearFx.throw(GearFx.spot(cast, NEW(at)), "HugeShoeBox", count, { EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(30, 30), Speed = N(speed * 0.72, speed), Drag = 0.9, Acceleration = UP * -33, Lifetime = N(2.3, 3), Rotation = N(-40, 40), RotSpeed = N(-130, 130), LightInfluence = 0.3, Size = S({ K(0, 1.5 * scale), K(0.1, 6.6 * scale, 0.9), K(0.9, 6.6 * scale, 0.9), K(1, 0) }) })
	end
end

local function fall(now: any, lands: number)
	local calm, scale = GearFx.calm(), now.scale
	local cast: GearFx.Cast
	local soil, star, plates, middle, clods
	cast = GearFx.start(name(now, "Fall"), lands, 4.4, function(t)
		soil = soil or HugeFx.soil(shell(now, 1).Position - UP * SOLE * scale)
		for k, when in { -1.6, -1, -0.45 } do -- the laces hold
			GearFx.beat(cast, t, when, "Tug" .. k, function()
				for i = k, PIECES, 4 do
					local at = foot(now, i, if i % 2 == 0 then 1 else -1)
					if at then
						HugeFx.crumbs(cast, soil, NEW(at + UP * 0.5), 1 + k, 0.9, 9 + k * 5, 60, 0.8)
					end
				end
			end)
		end
		if t < 0 then
			return
		end
		local head = now.rig.joints.Head.frame
		if not star then
			star = HugeFx.sign(cast, "HugeOuch")
			local at = HugeFx.level(head.Position)
			middle = NEW(at)
			plates = HugeFx.plates(cast, soil, 7, 7.5 * scale)
			clods = HugeFx.clods(cast, soil, 4, at + UP * 2, 6 * scale, 15, 27, 2)
		end
		HugeFx.bang(star, t, head.Position + UP * 3 * scale, 36 * scale, 8 * scale)
		HugeFx.open(plates, middle, function(one)
			return HugeFx.settle(t, one, 2, calm)
		end)
		HugeFx.fly(clods, t)
		GearFx.beat(cast, t, 0, "Nose", function()
			HugeFx.dust(cast, soil, middle.Position, 9 * scale, 11, 8 * scale, 17)
		end)
		for i = 1, PIECES, 2 do -- and one after the other
			GearFx.beat(cast, t, 0.05 + i * 0.03, "Domino" .. i, function()
				local frame = shell(now, i)
				for side = -1, 1, 2 do
					local way = (frame.RightVector * FLAT).Unit * side
					local at = HugeFx.level(frame.Position + way * 7 * scale)
					if (not calm or (i // 2 + (side + 1) // 2) % 2 == 0) and not GearFx.far(at) then
						local size = (11 + 4 * GearFx.roll(cast.seed, i + side)) * scale
						GearFx.throw(GearFx.spot(cast, CFrame.lookAlong(at + UP * size * 0.27, way)), if (i + side) % 4 < 2 then "HugeDust" else "HugeDustB", 1, low(size, 18, soil))
					end
				end
				if i % 4 == 1 then
					loot(cast, frame.Position + UP * 3, if i == 1 then 3 else 2, 44, scale)
				end
			end)
		end
	end)
end

-- It lies there and giggles.
local function knot(now: any, fx: any, late: boolean)
	local scale = now.scale
	local cast: GearFx.Cast
	local stars
	local state = { ends = nil :: number?, giggle = false }
	fx.knot = state
	cast = GearFx.start(name(now, "Knot"), workspace:GetServerTimeNow(), 60, function(t)
		if not stars and not late then
			stars = HugeFx.stars(cast, 4)
		end
		if stars then
			HugeFx.circle(stars, now.rig.joints.Head.frame.Position + UP * 9.5 * scale, 9.5 * scale, 5 * scale, t, function(i)
				return over(span(t, 0.5 + i * 0.1, 0.8 + i * 0.1), 2) * (1 - soft(span(t, 7.4 + i * 0.25, 7.7 + i * 0.25))) * (if state.ends then 1 - soft(span(t, state.ends, state.ends + 0.2)) else 1)
			end)
		end
		if state.giggle then
			state.giggle = false
			local which = math.random(PIECES)
			local frame = shell(now, which)
			loot(cast, frame.Position + UP * 4 * scale, 1, 30, scale)
			local soil = HugeFx.soil(frame.Position)
			HugeFx.dust(cast, soil, HugeFx.level(frame.Position), 7.5 * scale, 4, 3 * scale, 6)
		end
		if state.ends and t > state.ends + 2 then
			task.defer(GearFx.stop, name(now, "Knot"))
			state.ends = nil
		end
	end)
end

-- Every frame, after its shells have their places -----------------------------------------------------------------------------------------------------------------

local function over_(now: any, fx: any, key: string, what: string, time: number) -- what goes on for long comes to its end
	local state = fx[key]
	if state then
		local cast = GearFx.get(name(now, what))
		if cast then
			state.ends = time - cast.when
		end
		fx[key] = nil
	end
end

function HugeFxCentipede.step(now: any, time: number, mode: string)
	local own = now.own
	local fx = own.fx
	if not fx then
		fx = { zones = setmetatable({}, { __mode = "k" }), nextAt = 0, mode = "", tied = {}, giggle = 0 }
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
			local kind, lands, at, radius = zone:GetAttribute("Kind"), zone:GetAttribute("Lands") or 0, zone.Position, zone:GetAttribute("Radius") or 6
			if time > lands + 0.2 or not HugeFx.seen(at) then
				continue
			elseif kind == "Crash" then
				local state
				local cast: GearFx.Cast
				cast = GearFx.start(name(now, "Crash"), lands, 4, function(t)
					state = HugeFx.crash(cast, t, state, at, radius)
				end)
			elseif kind == "Lean" then
				local state
				local way = (TURN(0, math.atan2(now.part.CFrame.LookVector.X, now.part.CFrame.LookVector.Z), 0) * Vector3.zAxis) :: Vector3
				local cast: GearFx.Cast
				cast = GearFx.start(name(now, "Lean"), lands, 4, function(t)
					state = HugeFx.breach(cast, t, state, at, way, radius)
				end)
			elseif own.s and kind == "Tap" then
				tap(now, fx, math.clamp(zone:GetAttribute("Foot") or 1, 1, PIECES), at, lands, radius)
			elseif own.s and kind == "Flop" and fx.fell ~= lands then
				fx.fell = lands
				fall(now, lands)
			end
		end
	end
	if mode == "Away" or not own.s then
		over_(now, fx, "run", "Run", time)
		over_(now, fx, "rest", "Rest", time)
		over_(now, fx, "knot", "Knot", time)
		return
	end
	-- All of it is so long that its head can be far away while its tail is not
	local seen = HugeFx.seen(now.at) or HugeFx.seen(shell(now, 8).Position)
	local goes = now.part:GetAttribute("GoAt") or 0
	if mode == "Run" and time >= goes then
		if not fx.run and seen then
			run(now, fx)
		end
	else
		over_(now, fx, "run", "Run", time)
	end
	if mode == "Run" and was == "Rest" and goes > time + 0.3 and seen then
		start(now, goes)
	elseif mode == "Rest" and was == "Run" and seen then
		stop(now, time)
	end
	if mode == "Rest" then
		if not fx.rest and seen then
			rest(now, fx)
		end
	else
		over_(now, fx, "rest", "Rest", time)
	end
	if mode == "Knot" then
		if not fx.knot and seen then
			knot(now, fx, was ~= "Trip")
		elseif fx.knot and now.nextAt > fx.giggle + 4 and fx.giggle > 0 then
			fx.knot.giggle = true
		end
		fx.giggle = now.nextAt
	else
		fx.giggle = 0
		over_(now, fx, "knot", "Knot", time)
	end
	-- One lace more. The last one is never told, because then it falls
	for i = 1, LACES do
		local done, at = now.part:GetAttribute("Tied" .. i) == true, fx.open and fx.open[i]
		if at and not fx.tied[i] and (done or (mode == "Trip" and was == "Rest")) then
			tied(now, at)
			fx.open[i] = nil
		end
		fx.tied[i] = done
	end
	if mode ~= "Rest" then
		fx.open = nil
	end
	local lift = fx.lift
	if lift then
		if time > lift.until_ or mode ~= "Rest" then
			fx.lift = nil
		else
			HugeArt.hang(now.rig, `Shoe{if lift.side == 1 then "L" else "R"}{lift.i}`, TURN(-0.75 * lift.much, 0, lift.side * 0.1))
		end
	end
end

-- It leaves, and takes everything of it along.
function HugeFxCentipede.gone(now: any)
	for _, what in NAMES do
		GearFx.stop(name(now, what))
	end
	now.own.fx = nil
end

return HugeFxCentipede
