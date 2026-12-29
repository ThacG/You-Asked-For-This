--!strict
-- How monsters that Hunter plays move. pose: what a mood looks like, in numbers that CreatureController eases. turns: what those numbers
-- do to the joints. Everything on two legs shares Person, and style in CrowdArt makes a zombie shuffle and a clown bounce.
-- An animal here has mode, since, clock, phase, say, art, still and seed.
local Rigs = {}

export type Pose = { [string]: number } -- radians and studs. tall: squash and stretch, 1 is normal
export type Rig = { pose: (any, number) -> Pose, turns: (any, Pose) -> ({ [string]: CFrame }, { [string]: boolean }?) } -- the second result: joints nobody sees now

local sin, cos, clamp, abs = math.sin, math.cos, math.clamp, math.abs
local turn = CFrame.Angles
local FIGURE = { Body = true, Head = true, Jaw = true, ArmL = true, ArmR = true, ForeL = true, ForeR = true, LegL = true, LegR = true, ShinL = true, ShinR = true }
local BOX = { Box = true, Lid = true }

-- 0 to 1 while a swing comes down, and 0 again a moment later.
local function hit(s: number, warn: number): number
	return clamp((s - warn + 0.16) / 0.16, 0, 1) * (1 - clamp((s - warn - 0.2) / 0.4, 0, 1))
end

local Person = {}
function Person.pose(animal: any, speed: number): Pose
	local mode, t, s, style = animal.mode, animal.clock + animal.seed, animal.clock - animal.since, animal.art.style
	local step = animal.phase
	local talk = math.max(0, 1 - (animal.clock - animal.say) / 0.7)
	local pose: Pose = {
		lift = sin(t * 1.8) * 0.02, low = 0.04, lean = style.hunch, roll = sin(t * 0.9) * 0.03, twist = 0, head = -style.hunch * 0.6, look = sin(t * 0.6) * 0.25, tilt = sin(t * 0.8) * style.loll,
		jaw = 0.05 + talk * (0.35 + 0.15 * sin(t * 24)), armL = sin(t * 1.3) * 0.05, armR = -sin(t * 1.3) * 0.05, wideL = 0.12, wideR = 0.12, foreL = -0.15, foreR = -0.15, stride = 0, limp = 0,
	}
	if speed > 0.8 then
		pose.stride = clamp(style.stride * (0.55 + speed / 22), 0, 1)
		pose.lift = abs(cos(step)) * (0.05 + speed * 0.006) * (1 + (style.bounce or 0) * 2)
		pose.roll, pose.twist, pose.limp = sin(step) * (0.05 + style.loll * 0.25), sin(step) * 0.12, style.limp
		pose.armL, pose.armR = sin(step) * pose.stride * 0.8, -sin(step) * pose.stride * 0.8
		pose.look *= 0.4
	end
	local reach = style.arms
	if mode == "Search" or mode == "Investigate" then
		pose.look, pose.lean, pose.head = sin(t * 2.1) * 0.7, style.hunch + 0.1, pose.head + 0.05
	elseif mode == "Notice" or mode == "Pop" then
		local up = sin(math.min(s / 0.3, 1) * math.pi * 0.5)
		pose.lean, pose.head, pose.look, pose.tilt, pose.jaw = -0.18 * up, -0.12, 0, 0, 0.55
		pose.armL, pose.armR, pose.wideL, pose.wideR = -1.9 * up, -1.9 * up, 0.55, 0.55
	elseif mode == "Chase" then
		pose.lean, pose.head, pose.look = style.hunch + clamp(speed / 60, 0, 0.35), -0.2, 0
		pose.jaw = math.max(pose.jaw, 0.18 + (style.grin or 0) + 0.1 * sin(step * 2))
		pose.armL, pose.armR = reach + sin(step) * 0.16 * (1 + (style.bounce or 0) * 3), reach * 0.92 - sin(step) * 0.16 * (1 + (style.bounce or 0) * 3)
		pose.foreL, pose.foreR = style.bend, style.bend * 1.4
	elseif mode == "Windup" then
		local back, down = clamp(s / (style.warn * 0.7), 0, 1), hit(s, style.warn)
		pose.lean, pose.head, pose.jaw = style.hunch - 0.25 * back + 0.75 * down, -0.15, 0.5
		pose.armL, pose.armR = -2.5 * back + 1.5 * down, -2.7 * back + 1.6 * down
		pose.wideL, pose.wideR, pose.foreL, pose.foreR, pose.twist = 0.3 * back, 0.3 * back, -0.6 * back, -0.6 * back, 0
	elseif mode == "Rest" then
		pose.lean, pose.low, pose.head, pose.jaw = style.hunch + 0.4 + sin(t * 6) * 0.03, 0.3, 0.15 + sin(t * 6) * 0.04, 0.25
		pose.armL, pose.armR = -0.35, -0.3
	elseif mode == "Won" then
		pose.lean, pose.head, pose.jaw, pose.lift = -0.15, -0.3, 0.2 + math.max(0, sin(t * 13)) * 0.35, abs(sin(t * 6.5)) * 0.18
		pose.armL, pose.armR, pose.wideL, pose.wideR, pose.foreL, pose.foreR = -0.5, -0.5, 0.35, 0.35, -1.5, -1.5
	end
	if animal.art.shy then -- it only ever changes while nobody sees it, see CreatureController
		local pick, near = animal.freeze % 4, animal.near < 22
		pose.stride, pose.low, pose.roll, pose.lift = 0, 0.03, 0, 0
		animal.phase = if near or pick ~= 0 then 1.1 + pick else 0
		if mode == "Roam" and not near then
			pose.armL, pose.armR, pose.foreL, pose.foreR, pose.look, pose.tilt, pose.jaw = 0, 0, -0.2, -0.2, 0, 0, 0
			if pick == 1 then -- "This way."
				pose.armL, pose.foreL = -1.5, -0.05
			end
		elseif mode == "Windup" or mode == "Rest" or mode == "Won" then
			pose.lean, pose.head, pose.jaw, pose.armL, pose.armR, pose.wideL, pose.wideR, pose.foreL, pose.foreR = 0.4, -0.35, 0.85, -2.2, -2.4, 0.25, 0.25, -0.5, -0.4
		elseif near then -- both hands, and a face it does not have on the plinth
			pose.stride, pose.lean, pose.head, pose.jaw, pose.armL, pose.armR, pose.foreL, pose.foreR, pose.look, pose.tilt = 0.6, 0.3, -0.25, 0.75, -1.5 - pick * 0.1, -1.35 + pick * 0.12, -0.2, -0.3, 0, 0
		else
			pose.stride, pose.lean, pose.head, pose.jaw, pose.look, pose.tilt = 0.7, 0.15, -0.12, 0, 0, 0
			pose.armL, pose.armR, pose.foreL, pose.foreR = if pick == 2 then -1.5 else -0.6, if pick == 3 then -1.6 else 0.4, -0.3, -0.5
		end
	end
	return pose
end

function Person.turns(animal: any, pose: Pose): ({ [string]: CFrame }, { [string]: boolean }?)
	local step = sin(animal.phase)
	local swing, lead = step * pose.stride, cos(animal.phase) * math.min(1, pose.stride * 2)
	local fold = math.acos(clamp(1 - pose.low / 2.2, 0, 1)) -- knees that give way
	local up = pose.lift - pose.low
	local hop = math.max(0, pose.lift - 0.12)
	local function leg(side: number): (CFrame, CFrame)
		local limp = if side < 0 then 1 - pose.limp else 1 -- one foot drags
		return CFrame.new(0, up - math.max(0, pose.lift - hop) * 0.6, 0) * turn(-swing * side * limp - fold, 0, 0), turn(math.max(0, lead * side) * 0.95 * limp + fold * 2, 0, 0)
	end
	local legL, shinL = leg(1)
	local legR, shinR = leg(-1)
	local bend: { [string]: CFrame } = {
		Body = CFrame.new(0, up, 0) * turn(pose.lean, pose.twist, pose.roll),
		Head = turn(pose.head - pose.lean * 0.5, pose.look - pose.twist, pose.tilt),
		Jaw = turn(pose.jaw, 0, 0),
		ArmL = turn(pose.armL - pose.lean * 0.7, 0, pose.wideL),
		ArmR = turn(pose.armR - pose.lean * 0.7, 0, -pose.wideR),
		ForeL = turn(pose.foreL, 0, 0),
		ForeR = turn(pose.foreR, 0, 0),
		LegL = legL, LegR = legR, ShinL = shinL, ShinR = shinR,
	}
	if not animal.art.boxed then
		return bend, nil
	end
	local mode, s, t = animal.mode, animal.clock - animal.since, animal.clock
	if mode == "Box" then -- it cannot keep perfectly still in there
		local shake = math.max(0, sin(t * 1.1 + animal.seed) - 0.82) * 5.5
		bend.Box = turn(0, 0, sin(t * 34) * 0.035 * shake)
		bend.Lid = bend.Box * CFrame.new(0, abs(sin(t * 17)) * 0.16 * shake, 0)
		return bend, FIGURE
	elseif mode == "Pop" then
		bend.Lid = CFrame.new(0, s * 15 - s * s * 16, -s * 7) * turn(-s * 9, 0, s * 3)
		return bend, nil
	end
	return bend, if mode == "Gone" or (mode == "Vanish" and s > 0.12) then { Body = true, Head = true, Jaw = true, ArmL = true, ArmR = true, ForeL = true, ForeR = true, LegL = true, LegR = true, ShinL = true, ShinR = true, Box = true, Lid = true } else BOX
end

local Ghost = {}
function Ghost.pose(animal: any, speed: number): Pose
	local mode, t, s = animal.mode, animal.clock + animal.seed, animal.clock - animal.since
	local pose: Pose = { lift = 0.35 + sin(t * 1.6) * 0.28, lean = clamp(speed / 40, 0, 0.4), roll = sin(t * 1.1) * 0.06, trail = clamp(speed / 22, 0, 0.7) + sin(t * 2.3) * 0.08, sway = sin(t * 1.7) * 0.14, armL = -0.2 + sin(t * 1.4) * 0.15, armR = -0.35 + sin(t * 1.4 + 1) * 0.1, wide = 0.1, tall = 1, fade = 0.32 }
	if mode == "Notice" then
		pose.tall, pose.armL, pose.armR, pose.wide, pose.lean, pose.fade = 1.14, -1.9, -1.9, 0.6, -0.2, 0
	elseif mode == "Chase" then
		pose.armL, pose.armR, pose.lean, pose.fade = -1.35 + sin(t * 5) * 0.15, -1.2 - sin(t * 5) * 0.15, 0.32, 0.05
	elseif mode == "Windup" then
		local down = hit(s, 0.7)
		pose.tall, pose.armL, pose.armR, pose.wide, pose.lean, pose.fade = 1.2 - down * 0.2, -2.4 + down * 1.6, -2.4 + down * 1.6, 0.5 - down * 0.4, -0.25 + down * 0.8, 0
	elseif mode == "Rest" or mode == "Won" then
		pose.lift, pose.roll, pose.fade = 0.9 + sin(t * 4) * 0.2, sin(t * 4) * 0.16, 0.45
	elseif mode == "Leave" then
		pose.fade = 0.62
	end
	return pose
end
function Ghost.turns(_: any, pose: Pose): { [string]: CFrame }
	return {
		Body = CFrame.new(0, pose.lift, 0) * turn(pose.lean, 0, pose.roll),
		Hem = turn(pose.trail, pose.sway * 0.6, pose.sway),
		ArmL = turn(pose.armL, 0, pose.wide), ArmR = turn(pose.armR, 0, -pose.wide),
	}
end

local Spider = {}
function Spider.pose(animal: any, speed: number): Pose
	local mode, t, s = animal.mode, animal.clock + animal.seed, animal.clock - animal.since
	local pose: Pose = { lift = sin(t * 2) * 0.05, lean = 0, roll = 0, jaw = sin(t * 3) * 0.08, back = sin(t * 1.7) * 0.05, stride = 0, raise = 0, spread = 0, tuck = 0 }
	if speed > 1 then
		pose.stride, pose.lift, pose.roll = clamp(0.25 + speed / 60, 0, 0.55), abs(sin(animal.phase * 2)) * 0.12, sin(animal.phase) * 0.03
	end
	if mode == "Notice" then
		pose.lean, pose.raise, pose.jaw, pose.lift = -0.42, 0.9, 0.5 + sin(t * 30) * 0.15, 0.2
	elseif mode == "Chase" then
		pose.jaw, pose.lean = 0.25 + sin(t * 20) * 0.12, 0.06
	elseif mode == "Windup" then -- it sinks into its knees, all sixteen of them
		pose.lift, pose.lean, pose.back, pose.jaw, pose.tuck = -1.0, -0.14, 0.25 + sin(t * 30) * 0.05, 0.55, 0.32
	elseif mode == "Air" then
		pose.lean, pose.spread, pose.raise, pose.jaw = 0.12, 0.5, 0.55, 0.7
	elseif mode == "Rest" or mode == "Won" then
		pose.lift, pose.tuck, pose.jaw = -0.75 + sin(t * 5) * 0.08, 0.22, if mode == "Won" then abs(sin(t * 10)) * 0.4 else 0.1
	end
	return pose
end
function Spider.turns(animal: any, pose: Pose): { [string]: CFrame }
	local bend: { [string]: CFrame } = {
		Body = CFrame.new(0, pose.lift, 0) * turn(pose.lean, 0, pose.roll),
		Jaw = turn(-pose.jaw * 0.5, 0, 0),
		Back = turn(pose.back - pose.lean * 0.4, 0, 0),
	}
	for i = 1, 4 do
		for side, x in { L = 1, R = -1 } do
			local beat = animal.phase + (if (i % 2 == 0) == (x > 0) then math.pi else 0) -- four feet are always on the floor
			local up = math.max(0, cos(beat)) * 0.32 * math.min(1, pose.stride * 3) + pose.spread + pose.tuck + (if i == 1 then pose.raise else 0)
			-- The feet stay where they are when the body sinks or leans.
			bend[`Leg{side}{i}`] = turn(-pose.lean, 0, -pose.roll) * turn(0, -sin(beat) * pose.stride * x, 0) * turn(0, 0, up * x)
		end
	end
	return bend
end

local Shark = {}
function Shark.pose(animal: any, speed: number): Pose
	local mode, t, s = animal.mode, animal.clock + animal.seed, animal.clock - animal.since
	-- Everything but the fin and the hat stays under the floor.
	local pose: Pose = { lift = -4.15 + sin(t * 1.5) * 0.12, pitch = 0, roll = sin(t * 1.2) * 0.05, jaw = 0.1, hat = 0.55 + sin(t * 2.4) * 0.08, sweep = 0.22 + clamp(speed / 50, 0, 0.35), fins = 0 }
	if mode == "Chase" then
		pose.lift, pose.roll = -3.8, sin(animal.phase) * 0.1
	elseif mode == "Windup" then -- gone. That is the bad news.
		pose.lift, pose.pitch, pose.jaw = -9, -0.9, 0.8
	elseif mode == "Air" then
		local top = clamp(s / 0.9, 0, 1)
		pose.lift, pose.pitch, pose.fins, pose.hat = -2.2, -1.45 + top ^ 2 * 2.4, 0.5, 0.1 + sin(top * math.pi) * 1.6
		pose.jaw = if s < 0.32 then 0.95 else 0.05
	end
	return pose
end
function Shark.turns(animal: any, pose: Pose): { [string]: CFrame }
	local beat = if animal.mode == "Air" then animal.clock * 14 else animal.phase + animal.clock * 1.5
	return {
		Body = CFrame.new(0, pose.lift, 0) * turn(pose.pitch, sin(beat) * -0.05, pose.roll),
		Jaw = turn(pose.jaw, 0, 0),
		Hat = CFrame.new(0, pose.hat, 0),
		Tail = turn(0, sin(beat) * pose.sweep, 0),
		TailTip = turn(0, sin(beat - 0.7) * pose.sweep * 1.7, 0),
		FinL = turn(0, 0, pose.fins), FinR = turn(0, 0, -pose.fins),
	}
end

local Robot = {}
function Robot.pose(animal: any, speed: number): Pose
	local mode, t, s = animal.mode, animal.clock + animal.seed, animal.clock - animal.since
	local pose: Pose = { lean = clamp(speed / 90, 0, 0.16), roll = 0, look = sin(t * 0.9) * 0.14, nod = 0.04, lift = 0, gun = 0.35 + sin(t * 1.3) * 0.05, stamp = 0.2 + sin(t * 1.3 + 2) * 0.05, kick = 0 }
	if speed > 1 then
		pose.roll, pose.lift = sin(animal.phase * 3) * 0.02, abs(sin(animal.phase * 3)) * 0.05
	end
	if mode == "Scan" then
		pose.look, pose.nod, pose.lean, pose.lift = sin(s * 9) * 0.05, 0.05, 0.14, 0.12
	elseif mode == "Notice" then
		pose.look, pose.nod, pose.lift, pose.gun, pose.stamp = 0, -0.12, 0.35, -0.3, -1.8
	elseif mode == "Chase" then
		pose.look, pose.gun, pose.stamp = 0, 0, -0.9 + sin(t * 7) * 0.2
	elseif mode == "Windup" then
		pose.look, pose.gun, pose.lean, pose.nod = 0, -0.02 + sin(t * 40) * 0.008, 0.06, 0.02
	elseif mode == "Rest" or mode == "Won" then
		pose.kick, pose.look, pose.gun = math.max(0, 1 - s / 0.25), 0, -0.25 * math.max(0, 1 - s / 0.4)
		if mode == "Won" then -- DENIED. DENIED.
			pose.stamp = -1.2 + abs(sin(t * 8)) * 1.3
		end
	elseif mode == "Search" or mode == "Investigate" then
		pose.look = sin(t * 2.4) * 0.3
	end
	return pose
end
function Robot.turns(_: any, pose: Pose): { [string]: CFrame }
	return {
		Body = CFrame.new(0, pose.lift, -pose.kick * 0.3) * turn(pose.lean - pose.kick * 0.2, 0, pose.roll),
		Head = turn(pose.nod - pose.lean, pose.look, 0),
		ArmL = CFrame.new(0, 0, -pose.kick * 0.5) * turn(pose.gun - pose.lean, 0, 0),
		ArmR = turn(pose.stamp, 0, 0),
	}
end

local Slime = {}
function Slime.pose(animal: any, speed: number): Pose
	local mode, t, s = animal.mode, animal.clock + animal.seed, animal.clock - animal.since
	local pose: Pose = { tall = 1 + sin(t * 2.2) * 0.03, lift = 0, lean = 0, look = sin(t * 0.7) * 0.2, stir = 0.12 }
	if speed > 0.8 then -- it goes in lumps
		local push = sin(animal.phase * 2)
		pose.tall, pose.lean, pose.look = 1 + push * 0.13, 0.05 + push * 0.05, pose.look * 0.4
	end
	if mode == "Notice" then
		pose.tall, pose.look = 1.22 - 0.12 * abs(sin(t * 16)), 0
	elseif mode == "Windup" then
		pose.tall, pose.look, pose.stir = 0.58 + sin(t * 34) * 0.02, 0, 0.3
	elseif mode == "Air" then
		pose.tall, pose.look, pose.stir = 1.3, 0, 0.8
	elseif mode == "Rest" or mode == "Won" then
		pose.tall, pose.stir = 1 - math.exp(-s * 3) * cos(s * 13) * 0.45, 0.5
	end
	return pose
end
function Slime.turns(animal: any, pose: Pose): { [string]: CFrame }
	local t = animal.clock + animal.seed
	return {
		Body = CFrame.new(0, pose.lift, 0) * turn(pose.lean, 0, 0),
		Face = CFrame.new(0, sin(t * 2.2 - 0.6) * 0.06, 0) * turn(0, 0, sin(t * 1.3) * 0.05),
		Bits = CFrame.new(0, sin(t * 1.1) * 0.15, 0) * turn(sin(t * 0.8) * pose.stir, 0, cos(t * 0.9) * pose.stir),
	}
end

Rigs.All = { Person = Person, Ghost = Ghost, Spider = Spider, Shark = Shark, Robot = Robot, Slime = Slime } :: { [string]: Rig }

return Rigs
