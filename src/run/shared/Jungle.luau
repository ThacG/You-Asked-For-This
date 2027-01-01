--!strict
-- The rules of the jungle: the gorge and what floats in it, swinging on vines, the rope bridges, the stone of the temple, the plants that
-- snap, the parrots and the platforms. Pure, so tests/jungle.luau can play them. Everything is in map space: z grows away from the
-- capsule, heights count from the floor of the capsule.
local Jungle = {}

export type Point = { x: number, z: number }
export type Rect = { x: number, z: number, w: number, d: number }
-- x, z, y: where it is tied to the branch. hand: how high somebody hangs on it. high: it starts at a platform. tree: number of the piece that carries it
export type Vine = { x: number, z: number, y: number, high: boolean?, line: boolean?, tree: number?, deck: number? }
export type Bridge = { kind: string, x: number, z: number, turn: number, w: number, d: number, gone: boolean? }
export type Nest = { x: number, z: number, y: number, decks: { Point }, trees: { number } } -- y: the ground under it
export type Vale = {
	side: number, -- 1 or -1: the end the water falls in from
	lane: number, temple: Point, -- where the stone rolls, and the middle of the temple
	ladders: { { x: number, z: number, way: number } }, -- way: 1 on the bank of the capsule, -1 on the other one
	crossings: { Bridge }, line: number, -- line: where the vines over the gorge hang
	pool: number, vines: { Vine }, nests: { Nest }, plants: { Point }, flocks: { Point }, doors: { Rect }, trees: { any },
}

-- The gorge ------------------------------------------------------------------------------------------------------

Jungle.Middle, Jungle.Half, Jungle.Deep = 160, 17, 20 -- z of its middle, half its width, and how deep it is
Jungle.Cliff = 3.5 -- studs over which the sides come down
Jungle.Water = 1.8 -- how deep the stream is
Jungle.Flow = 9 -- studs a second
Jungle.Tow = 6 -- and what it does to somebody who stands in it, less at the sides, where the ladders are
Jungle.Pool = { w = 24, from = 123, to = 149 } -- a slope beside the pool, where everybody can walk out
Jungle.Edge = 186 -- how far to the sides the water runs
Jungle.Lip = 5 -- the plate at the top of a ladder

function Jungle.within(rect: Rect, x: number, z: number, more: number?): boolean
	local edge = more or 0
	return math.abs(x - rect.x) <= rect.w / 2 + edge and math.abs(z - rect.z) <= rect.d / 2 + edge
end

-- How much lower than the banks the ground is here. 0 outside the gorge.
function Jungle.down(v: Vale, x: number, z: number): number
	local inside = Jungle.Half - math.abs(z - Jungle.Middle)
	if math.abs(x - v.pool) <= Jungle.Pool.w / 2 and z < Jungle.Middle then
		return math.clamp((z - Jungle.Pool.from) / (Jungle.Pool.to - Jungle.Pool.from), 0, 1) * Jungle.Deep
	end
	return math.clamp(inside / Jungle.Cliff, 0, 1) * Jungle.Deep
end

-- The gorge and the slope to its pool as boxes nobody paths through, with room for what crosses it.
function Jungle.gulf(v: Vale): { Rect }
	local list, from = {}, -200
	local over = table.clone(v.crossings)
	table.sort(over, function(a, b)
		return a.x < b.x
	end)
	local function piece(to: number)
		if to > from then
			table.insert(list, { x = (from + to) / 2, z = Jungle.Middle, w = to - from, d = Jungle.Half * 2 })
		end
	end
	for _, one in over do
		piece(one.x - one.w / 2)
		from = one.x + one.w / 2
	end
	piece(200)
	local p = Jungle.Pool
	table.insert(list, { x = v.pool, z = (p.from + Jungle.Middle - Jungle.Half) / 2, w = p.w + 2, d = Jungle.Middle - Jungle.Half - p.from })
	return list
end

-- Is somebody down there, and not on a bridge? up: their feet over the floor of the capsule
function Jungle.fallen(v: Vale, x: number, z: number, up: number): boolean
	return up < -6 and Jungle.down(v, x, z) > 6
end

-- Where something that fell in is after so many seconds, and if it has arrived.
function Jungle.float(v: Vale, x: number, z: number, seconds: number): (number, number, boolean)
	local far = math.abs(v.pool - x)
	local gone = math.min(far, Jungle.Flow * seconds)
	local share = if far > 0 then gone / far else 1
	local rest = Jungle.Middle - 7 -- beside the slope, at the edge of the pool
	return x + (if v.pool >= x then gone else -gone), z + (rest - z) * math.min(1, share * 1.5), gone >= far
end

-- Vines ----------------------------------------------------------------------------------------------------------
-- A swing is a pendulum in one upright plane. It keeps itself going: the plain swing widens to Jungle.Plain, holding forward widens it to
-- Jungle.Wide, holding back makes it small. Whoever lets go flies on with all the speed they had.

Jungle.Rope = 24 -- studs from the branch to its end
Jungle.Hang = 22 -- and to the hands
Jungle.Tied = 27 -- how high over the ground it is tied. Over a platform: Jungle.Up + 26
Jungle.Pull, Jungle.Drop = 75, 52 -- what pulls while swinging, and while flying
Jungle.Plain, Jungle.Wide, Jungle.Small = math.rad(49), math.rad(64), math.rad(18)
Jungle.Pump, Jungle.Push = 1.1, 1.8 -- how quickly it widens, by itself and with a push
Jungle.Hop = 10 -- what the jump adds when letting go
Jungle.Reach, Jungle.Height = 9, 8 -- how close to the vine somebody has to be, sideways and up or down
Jungle.Gait = 8 -- the slowest anybody starts
Jungle.Flight = 4 -- seconds at most

export type Swing = { a: number, w: number, dx: number, dz: number } -- a: the angle from straight down, w: how fast it changes, dx and dz: the way it swings

function Jungle.hand(vine: Vine): number
	return vine.y - Jungle.Hang
end

-- Can somebody here take this vine? y: the middle of their body
function Jungle.near(vine: Vine, x: number, y: number, z: number, more: number?): boolean
	local reach = Jungle.Reach + (more or 0)
	return (x - vine.x) ^ 2 + (z - vine.z) ^ 2 <= reach * reach and math.abs(y - Jungle.hand(vine)) <= Jungle.Height + (more or 0) / 2
end

-- The best vine within reach: the one most in the direction somebody moves or looks.
function Jungle.pick(vines: { Vine }, x: number, y: number, z: number, dx: number, dz: number, free: ((number) -> boolean)?): number?
	local best, mark = nil :: number?, math.huge
	for i, vine in vines do
		if Jungle.near(vine, x, y, z) and (not free or free(i)) then
			local ox, oz = vine.x - x, vine.z - z
			local score = math.sqrt(ox * ox + oz * oz) - (ox * dx + oz * dz) * 0.5
			if score < mark then
				best, mark = i, score
			end
		end
	end
	return best
end

-- Somebody takes it, coming with vx, vz. lookX, lookZ count when they hardly move.
function Jungle.grab(vine: Vine, x: number, z: number, vx: number, vz: number, lookX: number, lookZ: number): Swing
	local speed = math.sqrt(vx * vx + vz * vz)
	local dx, dz = vx, vz
	if speed < 3 then
		dx, dz = lookX, lookZ
	end
	local size = math.sqrt(dx * dx + dz * dz)
	if size < 0.01 then
		dx, dz, size = 0, 1, 1
	end
	dx, dz = dx / size, dz / size
	local behind = (x - vine.x) * dx + (z - vine.z) * dz
	return { a = math.asin(math.clamp(behind / Jungle.Hang, -0.75, 0.75)), w = math.clamp(speed, Jungle.Gait, 45) / Jungle.Hang, dx = dx, dz = dz }
end

-- push: 1 forward, -1 back, 0 nothing.
function Jungle.swing(s: Swing, push: number, dt: number)
	local pull = Jungle.Pull / Jungle.Hang
	local most = if push > 0.3 then Jungle.Wide elseif push < -0.3 then Jungle.Small else Jungle.Plain
	local left = math.min(dt, 0.1)
	while left > 0 do -- small steps, so that a slow phone swings exactly like a fast computer
		local step = math.min(left, 1 / 120)
		left -= step
		local goal, now = pull * (1 - math.cos(most)), s.w * s.w / 2 + pull * (1 - math.cos(s.a))
		s.w -= pull * math.sin(s.a) * step
		if now < goal then
			s.w += (if s.w >= 0 then 1 else -1) * (if push > 0.3 then Jungle.Push else Jungle.Pump) * math.cos(s.a) * step
		else
			s.w *= 1 - (if push < -0.3 then 1.6 else 0.8) * step
		end
		s.a += s.w * step
	end
end

-- Where the hands are, and how fast they go: x, y, z and the speed along each.
function Jungle.at(vine: Vine, s: Swing): (number, number, number, number, number, number)
	local sin, cos = math.sin(s.a), math.cos(s.a)
	local out, fast = Jungle.Hang * sin, Jungle.Hang * s.w
	return vine.x + s.dx * out, vine.y - Jungle.Hang * cos, vine.z + s.dz * out, s.dx * fast * cos, fast * sin, s.dz * fast * cos
end

-- How far a jump from here carries, from where the hands are to where the feet come down. floor: how high the ground is there
function Jungle.carry(vine: Vine, s: Swing, floor: number?): number
	local _, y, _, vx, vy, vz = Jungle.at(vine, s)
	vy += Jungle.Hop
	local high = math.max(0, y - 3 - (floor or 0))
	return math.sqrt(vx * vx + vz * vz) * (vy + math.sqrt(vy * vy + 2 * Jungle.Drop * high)) / Jungle.Drop
end

-- What the server believes. It knows the rope, so it needs no more than the place somebody says they are.
Jungle.Slack = 5 -- studs the body may be away from where the rope lets it, for a slow line
Jungle.Settle = 0.7 -- seconds until they have to hang on it
Jungle.Fast = 62 -- studs a second on a vine, more than any swing gives
Jungle.Longest = 25 -- seconds on one vine, then the arms give up
Jungle.Far, Jungle.FarHigh = 78, 100 -- studs from letting go to landing, from the ground and from a platform
Jungle.Often = 0.2 -- seconds between two messages of one player
Jungle.Knock, Jungle.Stun = 12, 4 -- how fast somebody has to swing into a hunter, and for how many seconds it lies down

-- Is a body here hanging on this vine?
function Jungle.holds(vine: Vine, x: number, y: number, z: number): boolean
	local far = math.sqrt((x - vine.x) ^ 2 + (z - vine.z) ^ 2 + (y - vine.y) ^ 2)
	return far <= Jungle.Hang + Jungle.Slack and far >= Jungle.Hang * 0.45 and y < vine.y
end

-- May somebody who let go at a have come down at b?
function Jungle.lands(vine: Vine, ax: number, az: number, bx: number, bz: number): boolean
	local far = if vine.high then Jungle.FarHigh else Jungle.Far
	return (ax - bx) ^ 2 + (az - bz) ^ 2 <= far * far
end

-- Rope bridges ---------------------------------------------------------------------------------------------------

Jungle.Planks = 8
Jungle.Bark = 13.2 -- where somebody walks on the fallen trunk, over its foot
Jungle.Tread = 0.72 -- how high the planks are over the foot of a part of the bridge
Jungle.Heavy = 3 -- what a heavy load costs
Jungle.Brute = 4 -- a body this big tears it at once
Jungle.Climb = 12 -- seconds until a hunter that fell in is out again

export type Span = { planks: number, sides: { [any]: number }, torn: boolean }

function Jungle.span(): Span
	return { planks = Jungle.Planks, sides = {}, torn = false }
end

-- Somebody is at z, on the bridge or not. Gives back how many planks broke: a crossing counts in the middle.
function Jungle.tread(span: Span, who: any, on: boolean, z: number, heavy: boolean): number
	if not on or span.torn then
		span.sides[who] = nil
		return 0
	end
	local side = if z >= Jungle.Middle then 1 else -1
	local before = span.sides[who]
	span.sides[who] = side
	if not before or before == side then
		return 0
	end
	local lost = math.min(span.planks, if heavy then Jungle.Heavy else 1)
	span.planks -= lost
	return lost
end

-- It gives way once the last plank is gone and nobody is left on it.
function Jungle.tears(span: Span): boolean
	return not span.torn and span.planks <= 0 and next(span.sides) == nil
end

-- The stone of the temple ----------------------------------------------------------------------------------------

Jungle.Stone = 6 -- its radius
Jungle.Warn = 2 -- seconds of rumbling and dust
Jungle.Gain, Jungle.Top = 11, 30 -- how it gets faster, and how fast at most
Jungle.Hurts, Jungle.Spares = 25, 10 -- what it costs, and the health it never takes
Jungle.Flat = 8 -- seconds a hunter lies under it
Jungle.Breaks = 3 -- how strong it is, see Smash
-- The numbers of its model, see scripts/blender/jungle/solids.py. Counted from its middle, towards the mouth. Steps lead up to the hall with
-- a bay on both sides, behind it a ramp climbs between the niches to the place of the stone.
Jungle.Front, Jungle.Seat = 32, 20.2 -- how far the steps are in front of the middle of the temple, and the stone behind it
Jungle.Steps = { from = 32, to = 23, w = 7.5 }
Jungle.Hall = { from = 23, to = 2, w = 15, up = 4, mouth = 14.2 } -- mouth: from here on it is as wide as w
Jungle.Ramp = { from = 2, to = -14, w = 7.3, up = 10.4 }
Jungle.Back = -26.4 -- the wall behind the stone
Jungle.Niches = { { from = -0.4, to = -5.4, up = 5.96 }, { from = -8, to = -13, up = 9 } } -- on both sides of the ramp
Jungle.Niche = 12 -- how far they reach from the middle
Jungle.Stand = { x = 11.2, z = -8 } -- the stand of the idol, in a bay of the hall and out of the way of the stone
Jungle.End = 167 -- where it comes to rest, on the far side of the stream

-- How high the floor of the temple is over the ground. It is the floor of the model, the ground below stays flat.
function Jungle.ramp(v: Vale, x: number, z: number): number
	local out, side = v.temple.z - z, math.abs(x - v.temple.x) -- out: studs towards the mouth
	local steps, hall, ramp = Jungle.Steps, Jungle.Hall, Jungle.Ramp
	if out >= steps.from or out < Jungle.Back then
		return 0
	elseif out > steps.to then
		return if side <= steps.w then hall.up * (steps.from - out) / (steps.from - steps.to) else 0
	elseif out >= hall.to then
		return if side <= hall.w then hall.up else 0
	elseif side <= ramp.w then
		return hall.up + (ramp.up - hall.up) * math.min(1, (ramp.from - out) / (ramp.from - ramp.to))
	end
	for _, one in if side <= Jungle.Niche then Jungle.Niches else {} do
		if out <= one.from and out >= one.to then
			return one.up
		end
	end
	return 0
end

-- How high the middle of the stone is when it lies here, so that it rolls over every edge without sinking in.
function Jungle.lies(v: Vale, z: number): number
	local high = 0
	for i = -12, 12 do
		local off = i / 12 * Jungle.Stone
		high = math.max(high, Jungle.ramp(v, v.temple.x, z + off) + math.sqrt(Jungle.Stone ^ 2 - off * off))
	end
	return high
end

-- Where the stone is so many seconds after it broke loose: x, height of its middle, z, how far it has turned, and if it lies still.
function Jungle.roll(v: Vale, seconds: number): (number, number, number, number, boolean)
	local t = math.max(0, seconds)
	local quick = Jungle.Top / Jungle.Gain
	local gone = if t < quick then Jungle.Gain * t * t / 2 else Jungle.Gain * quick * quick / 2 + Jungle.Top * (t - quick)
	local start = v.temple.z + Jungle.Seat
	local lip = Jungle.Middle + Jungle.Half
	local z = start - gone
	if z > lip then
		return v.lane, Jungle.lies(v, z), z, gone / Jungle.Stone, false
	end
	-- Over the edge: it falls in a curve and comes to rest in the stream.
	local late = (lip - z) / Jungle.Top
	local y = Jungle.Stone - 196.2 * late * late / 2
	local last = Jungle.Stone - Jungle.Deep
	local still = z <= Jungle.End and y <= last
	return v.lane, math.max(y, last), math.max(z, Jungle.End), (start - math.max(z, Jungle.End)) / Jungle.Stone, still
end

-- Does it hit whoever is here? up: their feet over the floor of the capsule
function Jungle.hit(v: Vale, seconds: number, x: number, z: number, up: number, body: number): boolean
	local sx, sy, sz, _, still = Jungle.roll(v, seconds)
	return not still and math.abs(up + 2 - sy) < Jungle.Stone + 2 and (x - sx) ^ 2 + (z - sz) ^ 2 < (Jungle.Stone + body * 0.6) ^ 2
end

function Jungle.costs(health: number): number
	return math.max(0, math.min(Jungle.Hurts, health - Jungle.Spares))
end

-- Is this close enough to the stand to lie on its plate?
function Jungle.offered(v: Vale, x: number, z: number): boolean
	return (x - v.temple.x - Jungle.Stand.x) ^ 2 + (z - v.temple.z - Jungle.Stand.z) ^ 2 <= 6 ^ 2
end

-- Is somebody in the temple, close enough to know its plate?
function Jungle.inside(v: Vale, x: number, z: number): boolean
	return math.abs(x - v.temple.x) <= Jungle.Hall.w and z > v.temple.z - Jungle.Front and z < v.temple.z - Jungle.Back
end

-- Snapping plants ------------------------------------------------------------------------------------------------

Jungle.Plants, Jungle.Mouth = 9, 3.4 -- how many, and how far from its middle it snaps
Jungle.Throw = 6 -- how close something has to come down for it to eat it. Nobody has to step into it for that
Jungle.Held, Jungle.Hunter = 6, 9 -- seconds it holds a person, and a hunter
Jungle.Chews, Jungle.Shine = 20, 1.25 -- seconds it polishes, and what that is worth
Jungle.Yawn = 3 -- seconds until it snaps again
Jungle.Full = 25 -- seconds it leaves a hunter alone that it has just let go

Jungle.Hinge = { y = 4.9, z = -3.1 } -- where both jaws turn, from the foot of the plant. They are modelled shut
Jungle.Open = math.rad(-52) -- how the upper one waits

-- Parrots --------------------------------------------------------------------------------------------------------

Jungle.Flocks, Jungle.Flutter, Jungle.Loud = 12, 14, 130 -- how many, how close somebody runs past, and how far it is heard
Jungle.Runs = 10 -- faster than sneaking
Jungle.Away = 25 -- seconds until they sit again

-- Platforms ------------------------------------------------------------------------------------------------------

Jungle.Up, Jungle.Deck, Jungle.Apart = 18, 18, 34 -- how high they are, how wide, and from one trunk to the other
Jungle.Path = 6 -- how wide the bridge between the two is
Jungle.Rung = Jungle.Deck / 2 + 1 -- how far from the trunk the ladder stands, on the side away from the bridge
Jungle.Board = 1.9 -- how high the boards of its model are over its foot
Jungle.Last, Jungle.Creak, Jungle.Sink, Jungle.Rest, Jungle.Rise = 40, 5, 7, 20, 7 -- seconds it holds, the last of them with a creak, how long it goes down, stays there and comes up

export type Lift = { used: number, phase: string, since: number, low: number } -- low: 0 up in the tree, 1 on the ground

function Jungle.lift(): Lift
	return { used = 0, phase = "Up", since = 0, low = 0 }
end

-- on: is somebody up there? Gives back the new phase, if there is one.
function Jungle.carryOn(l: Lift, on: boolean, dt: number): string?
	local before = l.phase
	l.since += dt
	if l.phase == "Up" or l.phase == "Creak" then
		l.used = if on then l.used + dt else math.max(0, l.used - dt * 2)
		l.phase = if l.used >= Jungle.Last then "Sink" elseif l.used >= Jungle.Last - Jungle.Creak then "Creak" else "Up"
	elseif l.phase == "Sink" then
		l.low = math.min(1, l.since / Jungle.Sink)
		l.phase = if l.low >= 1 then "Down" else "Sink"
	elseif l.phase == "Down" then
		l.phase = if l.since >= Jungle.Rest and not on then "Rise" else "Down" -- it waits for everybody to step off
	else
		l.low = math.max(0, 1 - l.since / Jungle.Rise)
		if l.low <= 0 then
			l.phase, l.used = "Up", 0
		end
	end
	if l.phase ~= before then
		l.since = 0
		return l.phase
	end
	return nil
end

-- How high over the ground the floor of a platform is.
function Jungle.level(low: number): number
	local t = low * low * (3 - 2 * low)
	return Jungle.Up - (Jungle.Up - 1.2) * t
end

-- The floor of a nest as boxes: two platforms and the bridge between them.
function Jungle.floors(nest: Nest): { Rect }
	local a, b = nest.decks[1], nest.decks[2]
	return { { x = a.x, z = a.z, w = Jungle.Deck, d = Jungle.Deck }, { x = b.x, z = b.z, w = Jungle.Deck, d = Jungle.Deck }, { x = (a.x + b.x) / 2, z = a.z, w = Jungle.Apart - Jungle.Deck + 1, d = Jungle.Path } }
end

function Jungle.aboard(nest: Nest, x: number, z: number): boolean
	for _, rect in Jungle.floors(nest) do
		if Jungle.within(rect, x, z) then
			return true
		end
	end
	return false
end

-- Nothing anybody needs lies here: in the gorge, in front of the stone, in a plant, in the temple, or where somebody gets off a bridge.
-- loose: for what only lies about, which may be near a landing.
function Jungle.off(v: Vale, x: number, z: number, more: number?): boolean
	local edge = more or 0
	if math.abs(z - Jungle.Middle) < Jungle.Half + 3 + edge or (math.abs(x - v.pool) < Jungle.Pool.w / 2 + 3 + edge and math.abs(z - Jungle.Middle) < Jungle.Middle - Jungle.Pool.from + 3 + edge) then
		return true
	end
	if math.abs(x - v.lane) < Jungle.Stone + 5 + edge and z > Jungle.Middle then
		return true
	end
	if math.abs(x - v.temple.x) < 40 + edge and math.abs(z - v.temple.z) < Jungle.Front + 2 + edge then
		return true
	end
	for _, one in v.plants do
		if (one.x - x) ^ 2 + (one.z - z) ^ 2 < (7 + edge) ^ 2 then
			return true
		end
	end
	return false
end

return Jungle
