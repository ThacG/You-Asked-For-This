--!strict
-- How monsters that Hunter plays move. pose: what a mood looks like, in numbers that CreatureController eases. turns: what those numbers
-- do to the joints. Everything on two legs shares Person, and style in CrowdArt makes a zombie shuffle and a clown bounce.
-- An animal here has mode, since, clock, phase, say, art, still and seed.
local BeastRigs = require(script.Parent:WaitForChild("BeastRigs"))

local moods = require(script.Parent:WaitForChild("Moods"))

local Rigs = {}

export type Pose = { [string]: number } -- radians and studs. tall: squash and stretch, 1 is normal
export type Rig = { pose: (any, number) -> Pose, turns: (any, Pose) -> ({ [string]: CFrame }, { [string]: boolean }?) } -- the second result: joints nobody sees now

local sin, cos, clamp, abs = math.sin, math.cos, math.clamp, math.abs
local turn = CFrame.Angles
local FIGURE = { Body = true, Head = true, Jaw = true, ArmL = true, ArmR = true, ForeL = true, ForeR = true, LegL = true, LegR = true, ShinL = true, ShinR = true }
local BOX = { Box = true, Lid = true }
local SPARE = { ForeR = true }

-- 0 to 1 while a swing comes down, and 0 again a moment later.
local function hit(s: number, warn: number): number
	return clamp((s - warn + 0.16) / 0.16, 0, 1) * (1 - clamp((s - warn - 0.2) / 0.4, 0, 1))
end

-- What the arms do before an attack that is thrown, cast or commanded. s: seconds since it began.
local casts: { [string]: (Pose, any, number, number) -> () } = {}
function casts.Throw(pose, style, s)
	local back, down = clamp(s / (style.warn * 0.7), 0, 1), clamp((s - style.warn + 0.12) / 0.12, 0, 1)
	pose.lean, pose.twist, pose.head = style.hunch - 0.2 * back + 0.5 * down, -0.55 * back + 1.0 * down, -0.1
	pose.armR, pose.foreR, pose.wideR = -2.7 * back + 1.9 * down, -1.1 * back + 0.9 * down, 0.35 * back
	pose.armL, pose.foreL, pose.jaw = -1.2 * back + 0.9 * down, -0.2, 0.35
end
function casts.Cape(pose, _, s) -- one last bow, and the cape opens
	local open = clamp(s / 0.45, 0, 1)
	pose.lean, pose.head, pose.jaw, pose.lift = 0.3 * sin(open * math.pi), -0.1, 0.7 * open, 0.5 * clamp(s - 0.4, 0, 1)
	pose.armL, pose.armR, pose.wideL, pose.wideR, pose.foreL, pose.foreR = -0.6 * open, -0.6 * open, 1.5 * open, 1.5 * open, -0.3, -0.3
end
function casts.Point(pose, _, s, t) -- up there!
	pose.lean, pose.head, pose.look, pose.jaw, pose.lift = -0.12, -0.42, 0, 0.2 + 0.2 * abs(sin(t * 9)), abs(sin(t * 7)) * 0.14
	pose.armR, pose.foreR, pose.wideR, pose.armL, pose.foreL, pose.wideL = -2.85 + sin(t * 12) * 0.08, 0, 0.12, -0.5, -1.5, 0.3
end
function casts.Claws(pose, style, s) -- left, right, left
	local turnNo = clamp(math.floor((s - style.warn + 0.24) / 0.42), 0, 2)
	local part = clamp((s - style.warn + 0.24 - turnNo * 0.42) / 0.3, 0, 1)
	local up, slash = -2.5, -2.5 + 3 * part * part
	pose.lean, pose.head, pose.jaw = style.hunch + 0.12 + 0.25 * part, -0.25, 0.75
	pose.armL, pose.armR = if turnNo % 2 == 0 then slash else up, if turnNo % 2 == 1 then slash else up
	pose.wideL, pose.wideR, pose.foreL, pose.foreR = 0.4, 0.4, -0.5, -0.5
	pose.twist = (if turnNo % 2 == 0 then -1 else 1) * (0.5 * part - 0.2)
end
function casts.Chorus(pose, _, s) -- one shoe up, one shoe down, on every beat
	local beat, part = math.floor(s / 0.6), s % 0.6 / 0.6
	local side, up = if beat % 2 == 0 then 1 else -1, sin(math.min(1, part * 1.25) * math.pi)
	pose.stride, pose.lift, pose.low, pose.roll = 0.9 * up, 0.5 * up, 0.04 + 0.25 * (1 - up), side * 0.2 * up
	pose.lean, pose.head, pose.tilt, pose.jaw = -0.12, -0.2 + 0.25 * up, -side * 0.3 * up, 0.25 + 0.45 * up
	pose.armL, pose.armR, pose.wideL, pose.wideR = -0.4 - side * 0.9 * up, -0.4 + side * 0.9 * up, 0.8, 0.8
end
function casts.Pull(pose, style, s)
	local out, pull = clamp((s - style.warn + 0.15) / 0.15, 0, 1), clamp((s - style.warn - 0.1) / 0.25, 0, 1)
	pose.lean, pose.head, pose.jaw = 0.1 + 0.25 * out - 0.6 * pull, -0.1, 0.4
	pose.armR, pose.foreR = -1.1 - 0.5 * out + 0.9 * pull, -1.2 + 1.2 * out - 1.7 * pull
	pose.armL, pose.foreL, pose.twist = -0.9 - 0.4 * pull, -1 - 0.5 * pull, -0.3 + 0.6 * out - 0.8 * pull
end
function casts.Command(pose, style, s) -- fire!
	local up, down = clamp(s / (style.warn * 0.5), 0, 1), clamp((s - style.warn + 0.1) / 0.12, 0, 1)
	pose.lean, pose.head, pose.jaw = -0.14 * up + 0.3 * down, -0.12, 0.2 + 0.5 * down
	pose.armR, pose.foreR, pose.wideR = -2.9 * up + 1.4 * down, -0.1, 0.12
	pose.armL, pose.foreL, pose.wideL = -0.2, -1.3, 0.5 -- the other hand on his hip
end

function casts.Slam(pose, style, s) -- up on its hind legs, and down
	local up, down = clamp(s / (style.warn * 0.65), 0, 1), clamp((s - style.warn + 0.1) / 0.1, 0, 1)
	pose.lean, pose.head, pose.jaw = -0.28 * up + 1.35 * down, -0.2 - 0.3 * down, 0.8
	pose.armL, pose.armR, pose.foreL, pose.foreR = -2.7 * up + 1.6 * down, -2.7 * up + 1.6 * down, -0.4 * up + 0.3 * down, -0.4 * up + 0.3 * down
	pose.wideL, pose.wideR, pose.lift, pose.low = 0.35, 0.35, 0.35 * up * (1 - down), 0.04 + 0.75 * down
end
function casts.Heave(pose, style, s, t) -- bend down, lift it over the head, throw
	local down, up, out = clamp(s / 0.25, 0, 1), clamp((s - 0.3) / 0.45, 0, 1), clamp((s - style.warn + 0.05) / 0.16, 0, 1)
	pose.lean, pose.head, pose.jaw = 0.8 * down - 1.05 * up + 1.0 * out, -0.2, 0.3 + 0.4 * up
	pose.armL, pose.armR = -1.1 * down - 1.8 * up + 2.0 * out, -1.1 * down - 1.8 * up + 2.0 * out
	pose.foreL, pose.foreR, pose.wideL, pose.wideR, pose.low = -0.3, -0.3, 0.25, 0.25, 0.04 + 0.5 * down * (1 - up)
	pose.roll = (up - out) * sin(t * 24) * 0.04 -- it is heavy
end
function casts.Conjure(pose, style, s, t) -- the staff draws a circle, then it steers the ball
	local up, out = clamp(s / 0.3, 0, 1), clamp((s - style.warn + 0.1) / 0.12, 0, 1)
	local round = t * 11 * (1 - out)
	pose.lean, pose.head, pose.jaw, pose.look = -0.1 + 0.2 * out, -0.1, 0.25 + 0.25 * abs(sin(t * 9)) * (1 - out), 0
	pose.armR, pose.foreR, pose.wideR = (-1.9 + sin(round) * 0.35) * up + 0.45 * out, -0.25, (0.2 + cos(round) * 0.35) * (1 - out) + out * sin(t * 3) * 0.2
	pose.armL, pose.foreL, pose.wideL = -1.5 * up + sin(t * 7) * 0.12, -0.5, 0.5
end
function casts.Summon(pose, style, s, t) -- both hands up, and slowly together
	local up, close = clamp(s / (style.warn * 0.8), 0, 1), clamp((s - style.warn) / 2.2, 0, 1)
	pose.lean, pose.head, pose.jaw, pose.look, pose.lift = -0.16 * up, -0.2, 0.3 + 0.3 * abs(sin(t * 8)), 0, 0.1 * up
	pose.armL, pose.armR = -1.5 * up + sin(t * 13) * 0.04, -1.5 * up - sin(t * 13) * 0.04
	pose.wideL, pose.wideR, pose.foreL, pose.foreR = 1.1 * up * (1 - close * 0.9), 1.1 * up * (1 - close * 0.9), -0.3 - 0.9 * close, -0.3 - 0.9 * close
end
function casts.Roll(pose, style, s, t) -- scrape some snow together, then push
	local out = clamp((s - style.warn + 0.12) / 0.14, 0, 1)
	local scoop = sin(t * 14) * (1 - out)
	pose.lean, pose.head, pose.jaw, pose.low = 0.95 - 0.35 * out, -0.55, 0.35 + 0.3 * out, 0.04 + 0.55 * (1 - out)
	pose.armL, pose.armR, pose.foreL, pose.foreR = -0.9 + scoop * 0.35 - 0.75 * out, -0.9 - scoop * 0.35 - 0.75 * out, -0.4 + 0.3 * out, -0.4 + 0.3 * out
	pose.wideL, pose.wideR = 0.25, 0.25
end

-- A heap of bones: where each joint lies on the floor, and which way it points.
local flat = turn(math.pi / 2, 0, 0)
local HEAP = {
	Body = CFrame.new(0, 0.8, -0.4) * turn(0, 0.25, 0) * flat, Head = CFrame.new(0.3, 0.05, 1.7) * turn(0, 0.45, 0) * turn(0, 0, 0.16),
	ArmL = CFrame.new(1.5, 0.3, 0.5) * turn(0, 0.6, 0) * flat, ArmR = CFrame.new(-1.4, 0.3, -0.4) * turn(0, -0.9, 0) * flat, ForeL = CFrame.new(1.2, 0.35, 1.9) * turn(0, 2, 0) * flat, ForeR = CFrame.new(-1.5, 0.35, 1.2) * turn(0, -2.2, 0) * flat,
	LegL = CFrame.new(0.9, 0.35, -1) * turn(0, 0.5, 0) * flat, LegR = CFrame.new(-0.8, 0.35, -1.1) * turn(0, -0.3, 0) * flat, ShinL = CFrame.new(2, 0.4, -0.5) * turn(0, 1.3, 0) * flat, ShinR = CFrame.new(-2, 0.4, -0.7) * turn(0, -1.6, 0) * flat,
} :: { [string]: CFrame }
local heaps: { [any]: { [string]: CFrame } } = {}
local function heap(art: any): { [string]: CFrame } -- the same, as turns of the joints
	local bends, placed = heaps[art], {}
	if not bends then
		bends = {}
		heaps[art] = bends
		for _, name in art.order do
			local info = art.joints[name]
			local under = (if info.parent then placed[info.parent] else CFrame.identity) * CFrame.new(info.at)
			bends[name] = if HEAP[name] then under:Inverse() * HEAP[name] else CFrame.identity
			placed[name] = under * bends[name] * CFrame.new(-info.at)
		end
	end
	return bends
end

local Person = {}
function Person.pose(animal: any, speed: number): Pose
	local mode, t, s, style = animal.mode, animal.clock + animal.seed, animal.clock - animal.since, animal.art.style
	local step = animal.phase
	local talk = math.max(0, 1 - (animal.clock - animal.say) / 0.7)
	local pose: Pose = {
		lift = sin(t * 1.8) * 0.02, low = 0.04, lean = style.hunch, roll = sin(t * 0.9) * 0.03, twist = 0, head = -style.hunch * 0.6, look = sin(t * 0.6) * 0.25, tilt = sin(t * 0.8) * style.loll,
		jaw = 0.05 + talk * (0.35 + 0.15 * sin(t * 24)), armL = sin(t * 1.3) * 0.05, armR = -sin(t * 1.3) * 0.05, wideL = 0.12, wideR = 0.12, foreL = -0.15, foreR = -0.15, stride = 0, limp = 0, pile = 0,
	}
	pose.low += style.low or 0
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
		if style.howl then -- to the moon, wherever that is in here
			pose.lean, pose.head, pose.jaw = -0.3 * up, -0.85 * up + sin(t * 26) * 0.02, 0.75
			pose.armL, pose.armR, pose.wideL, pose.wideR, pose.foreL, pose.foreR = 0.35 * up, 0.35 * up, 0.6, 0.6, -0.9, -0.9
		elseif style.drum then -- on its own chest
			local beat = sin(t * 22)
			pose.lean, pose.head, pose.armL, pose.armR, pose.wideL, pose.wideR = -0.15 * up, -0.3, -0.9 - beat * 0.3, -0.9 + beat * 0.3, 0.1, 0.1
			pose.foreL, pose.foreR = -1.9 + beat * 0.25, -1.9 - beat * 0.25
		elseif animal.art.heap then
			pose.pile = clamp(1 - s / 0.55, 0, 1)
		end
	elseif mode == "Chase" then
		pose.lean, pose.head, pose.look = style.hunch + clamp(speed / 60, 0, 0.35), -0.2, 0
		pose.jaw = math.max(pose.jaw, 0.18 + (style.grin or 0) + 0.1 * sin(step * 2))
		pose.armL, pose.armR = reach + sin(step) * 0.16 * (1 + (style.bounce or 0) * 3), reach * 0.92 - sin(step) * 0.16 * (1 + (style.bounce or 0) * 3)
		pose.foreL, pose.foreR = style.bend, style.bend * 1.4
	elseif mode == "Eat" then -- sitting down for it, both hands at the mouth
		local bite = abs(sin(t * 5.5))
		pose.lean, pose.low, pose.head, pose.look, pose.jaw = 0.25, 0.85, 0.25 + bite * 0.12, 0, bite * 0.5
		pose.armL, pose.armR, pose.foreL, pose.foreR, pose.wideL, pose.wideR = -0.75 - bite * 0.12, -0.75 - bite * 0.12, -1.75, -1.75, -0.15, -0.15
	elseif mode == "Pile" then
		pose.pile = clamp(s / 0.25, 0, 1)
	elseif mode == "Windup" and style.cast then
		casts[style.cast](pose, style, s, t)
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
	if animal.art.mood then
		moods(pose, animal, s, t)
	end
	if style.quad and speed > 6 and (mode == "Chase" or mode == "Track") then -- on all fours it is faster
		pose.lean, pose.low, pose.head, pose.look = 1.12, 0.35, if mode == "Track" then -0.35 + sin(t * 11) * 0.05 else -0.75, if mode == "Track" then sin(t * 3) * 0.4 else 0
		pose.lift, pose.twist, pose.wideL, pose.wideR = abs(sin(step)) * 0.4, 0, 0.05, 0.05
		pose.armL, pose.armR, pose.foreL, pose.foreR = -0.3 - sin(step) * 0.75, -0.3 + sin(step) * 0.75, -0.2, -0.2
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
	if animal.model and animal.model:GetAttribute("Sits") then -- on a chair: the hips come down, the thighs lie flat
		local down = CFrame.new(0, -1, 0)
		bend.Body, bend.LegL, bend.LegR = down * turn(0.06, 0, pose.roll), down * turn(-1.5, 0, 0), down * turn(-1.5, 0, 0)
		bend.ShinL, bend.ShinR = turn(1.5, 0, 0), turn(1.42, 0, 0)
		bend.ArmL, bend.ArmR, bend.ForeL, bend.ForeR = turn(-0.45, 0, 0), turn(-0.5, 0, 0), turn(-0.9, 0, 0), turn(-0.8, 0, 0)
	end
	if pose.pile > 0.005 then
		for name, down in heap(animal.art) do
			bend[name] = (bend[name] or CFrame.identity):Lerp(down, pose.pile)
		end
	end
	if not animal.art.boxed then
		local cast, since = animal.art.style.cast, animal.clock - animal.since
		if animal.mode == "Smoke" or (animal.mode == "Air" and cast == "Cape") then -- see CurseController
			return bend, FIGURE
		elseif animal.art.heap and animal.mode == "Windup" and since > animal.art.style.warn then -- its arm is on its way
			return bend, SPARE
		end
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

Rigs.All = { Person = Person, Ghost = Ghost, Spider = Spider, Shark = Shark, Robot = Robot, Slime = Slime, Dragon = BeastRigs.All.Dragon, Snake = BeastRigs.All.Snake, Bees = BeastRigs.All.Bees, Goose = BeastRigs.All.Goose } :: { [string]: Rig }

return Rigs
