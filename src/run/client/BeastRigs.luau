--!strict
-- How the dragon, the snake, the bees and the goose move. The same kind of thing as in Rigs, for bodies that share nothing with anybody.
local BeastRigs = {}

type Pose = { [string]: number }

local sin, cos, clamp, abs = math.sin, math.cos, math.clamp, math.abs
local turn = CFrame.Angles

-- Dragon ------------------------------------------------------------------------------------------------------

local Dragon = {}
function Dragon.pose(animal: any, speed: number): Pose
	local mode, t, s = animal.mode, animal.clock + animal.seed, animal.clock - animal.since
	local step = animal.phase
	local talk = math.max(0, 1 - (animal.clock - animal.say) / 0.7)
	-- fold: 1 is a wing along the body. up: how high it stands. lids of anger are modelled.
	local pose: Pose = { lift = sin(t * 1.5) * 0.05, lean = 0, roll = 0, neck = sin(t * 0.9) * 0.08, head = 0, look = sin(t * 0.55) * 0.4, tilt = 0, jaw = 0.05 + talk * (0.4 + 0.15 * sin(t * 22)), tail = sin(t * 0.8) * 0.06, sway = sin(t * 1.1) * 0.25, fold = 1, up = 0.35, flap = 0, stride = 0 }
	if speed > 0.8 then
		pose.stride = clamp(0.28 + speed / 40, 0, 0.62)
		pose.lift, pose.roll, pose.neck = abs(sin(step)) * 0.14, sin(step) * 0.05, sin(step * 2) * 0.05
		pose.look *= 0.5
	end
	if mode == "Search" or mode == "Investigate" then
		pose.look, pose.neck, pose.head = sin(t * 1.7) * 0.8, 0.35, 0.15
	elseif mode == "Notice" then -- as big as it can be
		local up = sin(math.min(s / 0.4, 1) * math.pi / 2)
		pose.lean, pose.neck, pose.head, pose.jaw, pose.fold, pose.up, pose.flap, pose.look = -0.3 * up, -0.15, 0.1, 0.75, 1 - up, 0.35 - 0.3 * up, 0.18, 0
	elseif mode == "Chase" then
		pose.neck, pose.head, pose.jaw, pose.fold, pose.up, pose.flap, pose.look = 0.42, -0.3, math.max(pose.jaw, 0.2 + 0.08 * sin(step * 2)), 0.45, 0.2, 0.25, 0
	elseif mode == "Windup" then
		local warn = animal.art.style.warn
		local breath, out = clamp(s / (warn * 0.8), 0, 1), clamp((s - warn + 0.1) / 0.14, 0, 1)
		pose.lean, pose.neck, pose.head, pose.look = -0.2 * breath + 0.26 * out, -0.4 * breath + 0.9 * out, 0.3 * breath - 0.35 * out, 0
		pose.jaw, pose.fold, pose.up, pose.lift = 0.12 + 0.85 * out + out * sin(t * 40) * 0.04, 1 - breath, 0.35 - 0.2 * breath, 0.12 * breath
		pose.tilt = out * sin(t * 31) * 0.03
	elseif mode == "Rest" then -- a cough
		pose.neck, pose.head, pose.jaw, pose.lift, pose.tail = 0.5 + sin(t * 7) * 0.05, 0.2 + sin(t * 7) * 0.09, 0.25, -0.12, -0.12
	elseif mode == "Won" then
		pose.neck, pose.head, pose.jaw, pose.fold, pose.up, pose.flap = -0.2, -0.3, 0.3 + math.max(0, sin(t * 12)) * 0.4, 0.2, 0.15, 0.3
	end
	return pose
end

function Dragon.turns(animal: any, pose: Pose): { [string]: CFrame }
	local step, beat = animal.phase, sin(animal.clock * 9) * pose.flap
	local function leg(side: number, front: boolean): CFrame
		local at = step + (if (side > 0) == front then 0 else math.pi) -- opposite feet together
		local free = if front then pose.lean * 0.8 else 0 -- when it rears up the front feet hang
		return CFrame.new(0, math.max(0, cos(at)) * pose.stride * 0.7, 0) * turn(-sin(at) * pose.stride - free - pose.lean, 0, 0)
	end
	local function wing(side: number): (CFrame, CFrame)
		return turn(0, side * pose.fold * 1.15, side * (pose.up + beat - pose.fold * 0.1)), turn(0, side * pose.fold * 0.5, side * (beat * 0.7 - pose.fold * 1.5))
	end
	local wingL, tipL = wing(1)
	local wingR, tipR = wing(-1)
	local rear = -math.min(0, pose.lean) * 1.6
	return {
		Body = CFrame.new(0, pose.lift + rear * 0.5, 0) * turn(pose.lean, 0, pose.roll),
		Neck = turn(pose.neck, pose.look * 0.5, 0), Head = turn(pose.head - pose.lean * 0.5, pose.look * 0.5, pose.tilt), Jaw = turn(pose.jaw, 0, 0),
		WingL = wingL, WingR = wingR, TipL = tipL, TipR = tipR,
		Tail = turn(pose.tail - pose.lean * 0.6, pose.sway, 0), TailTip = turn(pose.tail, sin(animal.clock * 1.1 + animal.seed - 0.9) * 0.4 - sin(step) * pose.stride * 0.4, 0),
		LegFL = leg(1, true), LegFR = leg(-1, true), LegBL = leg(1, false), LegBR = leg(-1, false),
	}
end

-- Snake -------------------------------------------------------------------------------------------------------

local COILS, EACH, FIRST = 10, 1.42, 1.15 -- how many pieces its body has, how far apart, and where the first one begins
local REACH = 9 -- how far it slides forward when it strikes
type Track = { way: { Vector3 }, kicks: number, kickAt: number }
local tracks: { [any]: Track } = setmetatable({}, { __mode = "k" }) :: any

local Snake = {}
function Snake.pose(animal: any, speed: number): Pose
	local mode, t, s = animal.mode, animal.clock + animal.seed, animal.clock - animal.since
	local talk = math.max(0, 1 - (animal.clock - animal.say) / 0.7)
	local pose: Pose = { lean = 0.05 + sin(t * 1.2) * 0.05, roll = sin(t * 1.4) * 0.12, head = 0, look = sin(t * 0.8) * 0.3, jaw = 0.04 + talk * 0.4, reach = 0, wave = if speed > 1 then 0.75 else 0.35, sink = 0 }
	if mode == "Notice" then
		pose.lean, pose.head, pose.jaw, pose.look, pose.roll, pose.sink = -0.28, 0.2, 0.7, 0, sin(t * 24) * 0.03, -0.35
	elseif mode == "Chase" then
		pose.lean, pose.head, pose.look, pose.jaw, pose.roll = 0.55, -0.4, 0, 0.15, sin(animal.phase) * 0.1
	elseif mode == "Windup" then
		local warn = animal.art.style.warn
		local back, out = clamp(s / (warn * 0.8), 0, 1), clamp((s - warn + 0.12) / 0.12, 0, 1)
		pose.lean, pose.head, pose.look, pose.roll = -0.5 * back + 1.65 * out, 0.4 * back - 1.1 * out, 0, sin(t * 30) * 0.02
		pose.jaw, pose.reach, pose.wave = 0.5 * back + 0.75 * out, -1.5 * back + (REACH + 1.5) * out, 0.75 - 0.4 * out
	elseif mode == "Rest" then
		pose.lean, pose.head, pose.jaw, pose.sink = 0.35, 0.1, 0.05, 0.4
	elseif mode == "Won" then -- it licks its lips
		pose.lean, pose.head, pose.jaw = -0.1, -0.25 + sin(t * 9) * 0.1, 0.1 + math.max(0, sin(t * 9)) * 0.3
	elseif mode == "Search" or mode == "Investigate" then
		pose.look, pose.lean = sin(t * 1.9) * 0.8, -0.08
	end
	return pose
end

function Snake.turns(animal: any, pose: Pose): ({ [string]: CFrame }, { [string]: boolean }?)
	local feet = animal.at * CFrame.new(0, -animal.body.Size.Y / 2, 0) * turn(0, math.pi, 0)
	local scale = animal.model:GetAttribute("Scale") or 1
	local here, front = feet.Position, feet.LookVector * -1
	local track = tracks[animal]
	if not track or (track.way[1] - here).Magnitude > 20 then
		track = { way = {}, kicks = 0, kickAt = -9 }
		for i = 0, 40 do
			table.insert(track.way, here - front * i * 0.5)
		end
		tracks[animal] = track
	end
	local way = track.way
	if (way[1] - here).Magnitude > 0.4 then -- its body goes where its head went
		table.insert(way, 1, here)
		if #way > 60 then
			table.remove(way)
		end
	end
	-- A spot on it, this far behind the neck.
	local start = here + front * pose.reach
	local function along(far: number): Vector3
		local from = start
		for i = 0, #way do
			local to = if i == 0 then here else way[i]
			local long = (to - from).Magnitude
			if long >= far then
				return from:Lerp(to, far / math.max(long, 1e-3))
			end
			far -= long
			from = to
		end
		return from - front * far
	end
	local function piece(far: number, i: number): CFrame
		local a, b = along(math.max(0, (far - 0.5) * scale)), along((far + 0.5) * scale)
		local gone = a - b
		local ahead = if gone.Magnitude > 0.05 then gone.Unit else front
		local side = ahead:Cross(Vector3.yAxis)
		local wave = sin(animal.phase * 1.6 - i * 0.85 + animal.clock * 0.7) * pose.wave * math.min(1, i / 3)
		local at = CFrame.lookAlong(a:Lerp(b, 0.5) + side * wave, -ahead)
		at *= turn(0, cos(animal.phase * 1.6 - i * 0.85 + animal.clock * 0.7) * pose.wave * 0.4, 0)
		local near = feet:ToObjectSpace(at)
		return near.Rotation + near.Position / scale
	end
	local bend: { [string]: CFrame } = {
		Neck = CFrame.new(0, -0.1 * pose.sink, pose.reach / scale) * turn(pose.lean, 0, pose.roll),
		Head = turn(pose.head - pose.lean * 0.8, pose.look, -pose.roll), Jaw = turn(pose.jaw, 0, 0),
	}
	for i = 1, COILS do
		bend[`Coil{i}`] = piece(FIRST + (i - 0.5) * EACH, i)
	end
	local full = animal.model:GetAttribute("Full") == true
	local kicks = animal.model:GetAttribute("Kick") or 0
	if kicks ~= track.kicks then
		track.kicks, track.kickAt = kicks, animal.clock
	end
	local kick = math.max(0, 1 - (animal.clock - track.kickAt) / 0.35)
	bend.Bulge = piece(FIRST + 2.4 * EACH, 3) * CFrame.new(sin(kicks * 2.4) * kick * 0.5, kick * 0.6 + sin(animal.clock * 5) * 0.05, 0)
	return bend, if full then nil else { Bulge = true }
end

-- Bees --------------------------------------------------------------------------------------------------------

local MANY = 14 -- the queen is the first
type Hive = { at: { Vector3 }, clock: number }
local hives: { [any]: Hive } = setmetatable({}, { __mode = "k" }) :: any

-- Pictures in the air, seen from the front.
local SIGNS = {
	Wow = { { 0, 2.4 }, { 0, 3.7 }, { -0.35, 4.6 }, { 0.35, 4.6 }, { -0.4, 5.4 }, { 0.4, 5.4 }, { -0.5, 6.2 }, { 0.5, 6.2 }, { -0.55, 7 }, { 0.55, 7 }, { 0, 7.6 }, { 0, 5 }, { 0, 5.9 }, { 0, 6.8 } },
	What = { { 0, 2.4 }, { 0, 3.7 }, { 0.05, 4.4 }, { 0.5, 5 }, { 1, 5.6 }, { 1.25, 6.3 }, { 1, 7 }, { 0.4, 7.5 }, { -0.35, 7.6 }, { -1, 7.2 }, { -1.35, 6.5 }, { 0.02, 4.05 }, { 0.75, 5.3 }, { 0.75, 7.3 } },
	Smile = { { -0.9, 6.4 }, { 0.9, 6.4 }, { -0.9, 7 }, { 0.9, 7 }, { -1.7, 5 }, { 1.7, 5 }, { -1.4, 4.4 }, { 1.4, 4.4 }, { -1, 3.95 }, { 1, 3.95 }, { -0.5, 3.65 }, { 0.5, 3.65 }, { 0, 3.55 }, { 0, 5.4 } },
	Arrow = { { 0, 3.6, 2.4 }, { 0.6, 3.7, 1.6 }, { -0.6, 3.7, 1.6 }, { 1.2, 3.8, 0.8 }, { -1.2, 3.8, 0.8 }, { 1.8, 3.9, 0 }, { -1.8, 3.9, 0 }, { 0, 3.6, 1.2 }, { 0, 3.6, 0.2 }, { 0, 3.6, -0.8 }, { 0, 3.6, -1.8 }, { 0, 4.2, 0.6 }, { 0, 4.2, -0.4 }, { 0, 4.2, -1.4 } },
} :: { [string]: { { number } } }

local Bees = {}
function Bees.pose(animal: any, _: number): Pose
	return { calm = if animal.mode == "Rest" then 1 else 0 }
end

function Bees.turns(animal: any, _: Pose): { [string]: CFrame }
	local mode, t, s = animal.mode, animal.clock + animal.seed, animal.clock - animal.since
	local hive = hives[animal]
	if not hive then
		hive = { at = table.create(MANY, Vector3.new(0, 4, 0)), clock = animal.clock }
		hives[animal] = hive
	end
	local dt = clamp(animal.clock - hive.clock, 0, 0.1)
	hive.clock = animal.clock
	local sign = if mode == "Notice" then SIGNS.Wow elseif mode == "Search" or mode == "Investigate" then SIGNS.What elseif mode == "Won" then SIGNS.Smile elseif mode == "Chase" then SIGNS.Arrow else nil
	local punch = if mode == "Windup" then clamp((s - animal.art.style.warn + 0.16) / 0.16, 0, 1) else 0
	local bend = {}
	local angry = if mode == "Notice" or mode == "Chase" or mode == "Windup" then 1 else 0
	for i = 1, MANY do
		local round, high = i * 2.4, (i - 0.5) / MANY * 2 - 1 -- evenly over a ball
		local flat = math.sqrt(1 - high * high)
		local ball = Vector3.new(sin(round + t * 1.6) * flat, high, cos(round + t * 1.6) * flat)
		local goal: Vector3
		if sign then
			local spot = sign[i]
			goal = Vector3.new(spot[1], spot[2], spot[3] or 0)
		elseif mode == "Windup" then -- a fist, first drawn back, then not
			goal = Vector3.new(0, 4 - punch * 0.8, -1.8 + punch * 5.6) + ball * 1.05
		elseif mode == "Rest" then
			goal = Vector3.new(0, 2.6, 0) + ball * Vector3.new(2.2, 0.7, 2.2)
		else
			goal = Vector3.new(0, 4.2 + sin(t * 1.2) * 0.3, 0) + ball * Vector3.new(2, 1.5, 2)
		end
		local jitter = Vector3.new(sin(t * 13 + i * 7), sin(t * 17 + i * 3), sin(t * 11 + i * 5)) * (0.12 + 0.05 * angry)
		local before = hive.at[i]
		local now = before:Lerp(goal, 1 - math.exp(-(if punch > 0 then 22 elseif sign then 7 + i % 4 else 4) * dt))
		hive.at[i] = now
		local move = now - before
		local yaw = if not sign and mode ~= "Windup" and move.Magnitude > 0.01 then math.atan2(move.X, move.Z) else 0
		bend[if i == 1 then "Queen" else `Bee{i}`] = CFrame.new(now + jitter) * turn(0.15 * sin(t * 9 + i) + punch * 0.3, yaw + 0.2 * sin(t * 5 + i), 0.25 * sin(t * 38 + i * 2))
	end
	return bend
end

-- Goose -------------------------------------------------------------------------------------------------------
-- The neck does the talking: tall when it is offended, long and flat when it comes for you.

local Goose = {}
function Goose.pose(animal: any, speed: number): Pose
	local mode, t, s = animal.mode, animal.clock + animal.seed, animal.clock - animal.since
	local step, talk = animal.phase, math.max(0, 1 - (animal.clock - animal.say) / 0.5)
	local pose: Pose = { lift = sin(t * 1.7) * 0.03, lean = 0, roll = 0, low = 0.05 * sin(t * 1.1), high = 0, head = 0, look = sin(t * 0.7) * 0.45, tilt = 0, beak = talk * 0.55, wings = 0, flap = 0, stride = 0 }
	if speed > 0.8 then -- it waddles
		pose.stride, pose.lift, pose.roll = clamp(0.3 + speed / 32, 0, 0.85), abs(sin(step)) * 0.12, sin(step) * 0.1
		pose.high, pose.look = -0.12 + sin(step * 2) * 0.14, pose.look * 0.4
	end
	if mode == "Search" or mode == "Investigate" then
		pose.low, pose.high, pose.head, pose.look = 0.55, 0.3, -0.5, sin(t * 1.9) * 0.7
	elseif mode == "Notice" then -- as tall and as wide as it gets
		local up = sin(math.min(s / 0.35, 1) * math.pi / 2)
		pose.lean, pose.low, pose.high, pose.head, pose.wings, pose.flap, pose.beak, pose.look = -0.14 * up, -0.12, -0.05, 0.1, up, 0.12, 0.6, 0
	elseif mode == "Chase" then
		pose.lean, pose.low, pose.high, pose.head, pose.wings, pose.flap, pose.beak, pose.look = 0.16, 0.85, 0.35, -1.15, 0.45, 0.2, math.max(pose.beak, 0.3), 0
	elseif mode == "Windup" then
		local warn = animal.art.style.warn
		local back, out = clamp(s / (warn * 0.7), 0, 1), clamp((s - warn + 0.12) / 0.12, 0, 1)
		pose.lean, pose.low, pose.high, pose.head = 0.05 - 0.15 * back + 0.35 * out, -0.35 * back + 1.5 * out, 0.75 * back - 0.45 * out, -0.35 * back - 0.6 * out
		pose.wings, pose.beak, pose.look = 0.5 + 0.4 * back, 0.7 * back * (1 - out), 0
	elseif mode == "Flee" then -- proud of itself
		pose.lean, pose.low, pose.high, pose.head, pose.wings, pose.flap, pose.beak = -0.06, -0.18, 0.1 + sin(step * 2) * 0.1, -0.1, 0.75, 0.4, 0.18 + talk * 0.4
		pose.look = 0
	elseif mode == "Won" or mode == "Rest" then
		pose.low, pose.high, pose.head, pose.wings, pose.beak, pose.tilt = -0.1, 0.05, -0.15 + sin(t * 9) * 0.1, 0.3, 0.25 + abs(sin(t * 9)) * 0.25, sin(t * 4) * 0.12
	elseif mode == "Stunned" then
		pose.low, pose.high, pose.head, pose.roll, pose.beak = 0.7 + sin(t * 3) * 0.1, 0.5, 0.3, sin(t * 3) * 0.08, 0.3
	end
	return pose
end

function Goose.turns(animal: any, pose: Pose): { [string]: CFrame }
	local step, beat = animal.phase, sin(animal.clock * 26) * pose.flap
	local function leg(side: number): (CFrame, CFrame)
		local at = step + (if side > 0 then 0 else math.pi)
		local swing, up = -sin(at) * pose.stride, math.max(0, cos(at)) * pose.stride
		return CFrame.new(0, up * 0.55, 0) * turn(swing, 0, 0), turn(-swing + up * 0.6, 0, 0) -- the foot stays flat, and hangs while it is in the air
	end
	local legL, footL = leg(1)
	local legR, footR = leg(-1)
	local open = pose.wings * 1.15 + beat
	return {
		Body = CFrame.new(0, pose.lift, 0) * turn(pose.lean, 0, pose.roll),
		NeckA = turn(pose.low - pose.lean, pose.look * 0.3, -pose.roll), NeckB = turn(pose.high, pose.look * 0.3, 0), Head = turn(pose.head, pose.look * 0.5, pose.tilt), Beak = turn(pose.beak, 0, 0),
		WingL = turn(0, -pose.wings * 0.5, open), WingR = turn(0, pose.wings * 0.5, -open), LegL = legL, LegR = legR, FootL = footL, FootR = footR,
	}
end

BeastRigs.All = { Dragon = Dragon, Snake = Snake, Bees = Bees, Goose = Goose } :: { [string]: any }

return BeastRigs
