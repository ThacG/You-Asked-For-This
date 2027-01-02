--!strict
-- The theme park: where everything of a ride is, how high its track runs, where its cars are after so many seconds, and what a queue, a prize
-- stall and a pair of bumper cars do. Pure, so that server and screens reckon the same way and tests/themepark.luau can ride along.
-- Open/Funland decides what stands where, RideActs works it, RideController draws it. Map space as everywhere, see Vehicles.
-- In the space of a ride u runs along its front and v out of it, towards whoever waits. Its middle is 0, 0.
local Zoo = require(script.Parent.Zoo)

local Rides = {}

export type Ride = { kind: string, x: number, z: number, outX: number, outZ: number, queue: { number }?, bear: { number }?, lever: { number } } -- queue, bear and lever: u and v
export type Stall = { kind: string, x: number, z: number, outX: number, outZ: number, prize: string }
export type Track = { ring: Zoo.Ring, first: number, long: number } -- first: how far along the ring the home station is. long: once round
export type Flume = { x: number, side: number } -- side: -1 or 1, the edge of the land it runs along
export type Plan = {
	middle: number, side: number, rides: { Ride }, stalls: { Stall }, vault: Stall, track: Track, flume: Flume, posts: { { x: number, z: number, t: number, high: number } },
	doors: { any }, -- where nothing else may stand
	puddles: { { x: number, z: number, turn: number, size: number } }?, -- only looks
}

Rides.Kinds = { "Coaster", "Wheel", "Bumpers", "Flume", "Cups", "Ghost" }
Rides.Names = { Coaster = "ROLLERCOASTER", Wheel = "BIG WHEEL", Bumpers = "BUMPER CARS", Flume = "LOG FLUME", Cups = "TEACUPS", Ghost = "GHOST TRAIN" } :: { [string]: string }
Rides.Levers = { Coaster = { 12, 17 }, Wheel = { 12, 11 }, Bumpers = { 13, 26 }, Flume = { 9, 9 }, Cups = { 12, 20 }, Ghost = { 13, 33 } } :: { [string]: { number } } -- u and v of each one
Rides.Lasts = 40 -- seconds a lever gives
Rides.Power = 2 -- so many run at once
Rides.Music = 100 -- how far hunters hear it
Rides.Often = 4 -- seconds between two times they do
Rides.Platform = 4 -- how far the middle of a station stands in front of its track
Rides.Small = 5 -- studs. Who is smaller may not ride
Rides.Sulk = 6 -- seconds a small hunter stands there, offended

-- Places --------------------------------------------------------------------------------------------------------

type At = { x: number, z: number, outX: number, outZ: number }

function Rides.spot(at: At, u: number, v: number): (number, number)
	return at.x - u * at.outZ + v * at.outX, at.z + u * at.outX + v * at.outZ
end

function Rides.locally(at: At, x: number, z: number): (number, number)
	local dx, dz = x - at.x, z - at.z
	return dz * at.outX - dx * at.outZ, dx * at.outX + dz * at.outZ
end

function Rides.turn(at: At): number -- for Field.boxes, and for a model that looks out of it
	return math.atan2(at.outX, at.outZ)
end

function Rides.find(plan: Plan, kind: string): Ride
	for _, ride in plan.rides do
		if ride.kind == kind then
			return ride
		end
	end
	error(`no {kind} in this park`)
end

-- A way with a speed of its own ------------------------------------------------------------------------------------

export type Run = { times: { number }, long: number } -- when it is so many studs along, one number for each stud

local function soft(p: number): number
	p = math.clamp(p, 0, 1)
	return p * p * (3 - 2 * p)
end

-- How high a way is, from points { how far, how high }.
function Rides.high(points: { { number } }, t: number): number
	for i = 2, #points do
		local a, b = points[i - 1], points[i]
		if t <= b[1] then
			return a[2] + (b[2] - a[2]) * soft((t - a[1]) / math.max(b[1] - a[1], 1e-3))
		end
	end
	return points[#points][2]
end

-- pace: how fast it would like to be there. In the end it all takes exactly so many seconds.
local function run(long: number, seconds: number, pace: (number) -> number): Run
	local times, sum = { 0 }, 0
	local steps = math.ceil(long)
	for i = 1, steps do
		local t = (i - 0.5) / steps * long
		local ends = math.min(1, 0.25 + t / 18, 0.25 + (long - t) / 24) -- it starts and stops softly
		sum += long / steps / (pace(t) * ends)
		times[i + 1] = sum
	end
	for i in times do
		times[i] *= seconds / sum
	end
	return { times = times, long = long }
end

-- How far it is after so many seconds, and how fast.
function Rides.gone(way: Run, seconds: number): (number, number)
	local times = way.times
	local step = way.long / (#times - 1)
	if seconds <= 0 then
		return 0, 0
	elseif seconds >= times[#times] then
		return way.long, 0
	end
	local low, high = 1, #times
	while high - low > 1 do
		local half = (low + high) // 2
		if times[half] <= seconds then
			low = half
		else
			high = half
		end
	end
	local took = times[high] - times[low]
	return (low - 1 + (seconds - times[low]) / took) * step, step / took
end

-- The rollercoaster --------------------------------------------------------------------------------------------------
-- Two stations on opposite sides of one loop, so both halves are equally long. Every half has hills of its own.

Rides.Coaster = { wait = 5, leg = 15, cars = 3, apart = 12, seats = 2, reach = 15, wide = 5, half = 138, near = 182, far = 302, round = 22, flash = { reach = 34, stun = 4 } }
Rides.Hills = {
	{ { 0, 2.5 }, { 14, 2.5 }, { 56, 26 }, { 80, 28 }, { 114, 15 }, { 150, 23 }, { 186, 14.5 }, { 226, 21 }, { 262, 14.5 }, { 298, 18 }, { 328, 15.5 }, { 367, 2.5 }, { 999, 2.5 } },
	{ { 0, 2.5 }, { 14, 2.5 }, { 70, 34 }, { 90, 36 }, { 130, 15 }, { 174, 27 }, { 214, 15 }, { 250, 21 }, { 290, 15 }, { 326, 16.5 }, { 367, 2.5 }, { 999, 2.5 } },
}
Rides.Drop = { 104, 120 } -- where the camera of each half takes its picture
Rides.Arch = { 128, 146 } -- and where the low arch with HEADS DOWN hangs over the track

local legs: { [number]: Run } = {}
function Rides.leg(half: number): Run -- the same in every park, because the loop always has the same size
	if not legs[half] then
		local long = Rides.round() / 2
		local top = if half == 1 then 28 else 36
		legs[half] = run(long, Rides.Coaster.leg, function(t)
			local high = Rides.high(Rides.Hills[half], t)
			return if t < (if half == 1 then 66 else 80) then 15 else math.sqrt(15 ^ 2 + 62 * math.max(0, top - high))
		end)
	end
	return legs[half]
end

function Rides.ring(middle: number, way: number): Zoo.Ring
	local row = Rides.Coaster
	return { x = middle, half = row.half, near = row.near, far = row.far, round = row.round, way = way }
end

function Rides.round(): number
	return Zoo.length(Rides.ring(0, 1))
end

-- A point of the track, t studs from the home station: where, how high, and which way it goes.
function Rides.track(track: Track, t: number): (number, number, number, number, number)
	t %= track.long
	local x, z, dx, dz = Zoo.along(track.ring, track.first + t)
	local half = track.long / 2
	return x, Rides.rail(t, half), z, dx, dz
end

function Rides.rail(t: number, half: number): number
	t %= half * 2
	return if t < half then Rides.high(Rides.Hills[1], t) else Rides.high(Rides.Hills[2], t - half)
end

-- A straight piece of a way from one end to the other: where its middle is, and how long it has to be. In a bend or over a hill it lies
-- halfway between the line of its ends and the way itself, so that neighbours meet and wheels stay on it.
function Rides.laid(base: CFrame, way: (number) -> (number, number, number, number, number), from: number, to: number): (CFrame, number)
	local x0, y0, z0, ax, az = way(from)
	local x1, y1, z1, bx, bz = way(to)
	local x, y, z, dx, dz = way((from + to) / 2)
	local flat = math.sqrt((x1 - x0) ^ 2 + (z1 - z0) ^ 2)
	local turned = math.acos(math.clamp(ax * bx + az * bz, -1, 1)) -- the outer side of a bend is longer
	return Rides.frame(base, (x + (x0 + x1) / 2) / 2, (y + (y0 + y1) / 2) / 2, (z + (z0 + z1) / 2) / 2, dx, dz, (y1 - y0) / flat), math.sqrt(flat ^ 2 + (y1 - y0) ^ 2) + turned * 3.2
end

-- What carries the track at one post: how many frames stand on it, and how much taller or lower than their models all of it has to be, so that
-- it ends just inside the track. Nothing is cut, and nothing looks out between the rails.
Rides.Carry = { post = 14, frame = 8, into = 2.7 } -- into: how far under the top of the rails it ends
function Rides.carry(high: number): (number, number)
	local row = Rides.Carry
	local want = high - row.into
	local count, best = 0, math.huge
	for frames = 0, 4 do
		local off = math.abs(math.log(want / (row.post + frames * row.frame)))
		if off < best then
			count, best = frames, off
		end
	end
	return count, want / (row.post + count * row.frame)
end

-- The pieces of the track, from so many studs to so many. Where it bends up or down they are half as long, or a gap opens between their beams.
Rides.Bend = 0.18 -- how far one piece may turn from the next, in radians
function Rides.pieces(long: number): { { number } }
	local list, count = {}, math.ceil(long / 6)
	local step = long / count
	local function slope(t: number): number
		return math.atan((Rides.rail(t + 0.5, long / 2) - Rides.rail(t - 0.5, long / 2)))
	end
	for i = 0, count - 1 do
		local from, to = i * step, (i + 1) * step
		if math.abs(slope(to) - slope(from)) > Rides.Bend then
			table.insert(list, { from, from + step / 2 })
			table.insert(list, { from + step / 2, to })
		else
			table.insert(list, { from, to })
		end
	end
	return list
end

-- The timber between neighbouring posts, one frame on either side of the track: beams that lie level, crosses between them and an upright in
-- the middle. Nobody walks into any of it. post: the number of the one it starts at, the next one holds its other end.
Rides.Timber = { low = 10, level = 6.4, thick = 0.8, under = 3.9, apart = 25, wide = 1.5 } -- under: how far below the top of the rails its middle ends. wide: from the middle of the track
export type Timber = { post: number, other: number, from: { number }, to: { number }, spans: { number } } -- spans: how far along the track its ends are
function Rides.timbers(track: Track, posts: { { x: number, z: number, t: number, high: number } }): { Timber }
	local row, list = Rides.Timber, {}
	for i, a in posts do
		local other = i % #posts + 1
		local b = posts[other]
		local far = (b.t - a.t) % track.long
		if far > row.apart or far < 4 then
			continue
		end
		-- The line between both tops must not come up through a track that sags in between.
		local low = 0
		for share = 0.1, 0.9, 0.1 do
			low = math.max(low, a.high + (b.high - a.high) * share - Rides.rail(a.t + far * share, track.long / 2))
		end
		local topA, topB = a.high - row.under - low, b.high - row.under - low
		local long = math.sqrt((b.x - a.x) ^ 2 + (b.z - a.z) ^ 2)
		local sideX, sideZ = (b.z - a.z) / long, (a.x - b.x) / long
		-- share: 0 at this post, 1 at the next one. off: how far beside the middle of the track
		local function beam(shareA: number, ya: number, shareB: number, yb: number, off: number)
			table.insert(list, {
				post = i, other = other, spans = { a.t + far * shareA, a.t + far * shareB },
				from = { a.x + (b.x - a.x) * shareA + sideX * off, ya, a.z + (b.z - a.z) * shareA + sideZ * off },
				to = { a.x + (b.x - a.x) * shareB + sideX * off, yb, a.z + (b.z - a.z) * shareB + sideZ * off },
			})
		end
		for _, side in { -1, 1 } do
			local y, done = row.low, false
			while not done and y <= math.min(topA, topB) do
				beam(0, y, 1, y, side * row.wide)
				local nextA, nextB = math.min(y + row.level, topA), math.min(y + row.level, topB)
				if math.min(topA, topB) - (y + row.level) < 2.5 then -- no row of its own for so little
					nextA, nextB, done = topA, topB, true
				end
				if math.min(nextA, nextB) - y > 2 then
					beam(0, y, 1, nextB, side * (row.wide + 0.3))
					beam(0, nextA, 1, y, side * (row.wide - 0.3))
				elseif math.max(nextA, nextB) - y > 3 then -- one post is hardly higher than this: a single brace up to the other one
					beam(0, if nextA > nextB then nextA else y, 1, if nextA > nextB then y else nextB, side * (row.wide + 0.3))
				end
				y += row.level
			end
			local top = Rides.rail(a.t + far / 2, track.long / 2) - 2.8 -- right into the beams of the track
			if top - row.low > 3 and far - long < 0.5 then -- not in a bend, where it would stand beside the track
				beam(0.5, row.low, 0.5, top, side * (row.wide + 0.7))
			end
		end
	end
	return list
end

-- How much taller than its model a piece of the plan stands: posts end at the track, and the rocks reach the trough they carry.
function Rides.grows(plan: Plan, one: { kind: string, x: number, z: number }): number?
	if one.kind == "CoasterPost" then
		for _, post in plan.posts do
			if math.abs(post.x - one.x) + math.abs(post.z - one.z) < 1 then
				local _, tall = Rides.carry(post.high)
				return tall
			end
		end
	elseif one.kind == "FlumeRock" then
		return (Rides.high(Rides.Slope, Rides.Flume.from - one.z) - 0.8) / 14.2
	end
	return nil
end

-- Where its middle car is, so many seconds after the lever. home: 0 or 1, the station it waits at. legs: how many halves it still rides.
-- Gives studs from the home station, the speed, the half it is on, and nothing more once it has arrived for good.
function Rides.coaster(since: number, home: number, count: number, half: number): (number, number, number?)
	local row = Rides.Coaster
	local round = row.wait + row.leg
	local number = math.max(0, since // round)
	if number >= count then
		return ((home + count) % 2) * half, 0, nil
	end
	local from = (home + number) % 2
	local far, speed = Rides.gone(Rides.leg(from + 1), since - number * round - row.wait)
	return from * half + far, speed, from + 1
end

-- How many halves are left to ride if the power is gone now: the one it is on.
function Rides.brake(since: number): number
	local round = Rides.Coaster.wait + Rides.Coaster.leg
	return math.floor(since / round) + (if since % round > Rides.Coaster.wait then 1 else 0)
end

-- The frame of a way that climbs: models look along +Z.
function Rides.frame(base: CFrame, x: number, y: number, z: number, dx: number, dz: number, rise: number): CFrame
	return base * CFrame.new(-x, y, z) * CFrame.Angles(0, -math.atan2(dx, dz), 0) * CFrame.Angles(-math.atan(rise), 0, 0)
end

function Rides.rails(base: CFrame, track: Track, t: number): CFrame
	local x, y, z, dx, dz = Rides.track(track, t)
	local _, ahead = Rides.track(track, t + 1.5)
	local _, back = Rides.track(track, t - 1.5)
	return Rides.frame(base, x, y, z, dx, dz, (ahead - back) / 3)
end

function Rides.car(base: CFrame, track: Track, t: number, car: number): CFrame -- 1 is the first one
	return Rides.rails(base, track, t + (2 - car) * Rides.Coaster.apart) * CFrame.new(0, 1, 0)
end

-- Where the eyes of a rider are, seen from where they would be: over the bow of the log, inside the cabin, over the rim of the cup.
-- In every other seat they lean forward as in the capsule.
Rides.Eyes = { Flume = Vector3.new(0, 1.1, 0), Wheel = Vector3.new(0, 0.3, -0.4), Cups = Vector3.new(0, 1, 0) } :: { [string]: Vector3 }
local BACK = CFrame.Angles(0, math.pi, 0) -- seats look the other way
function Rides.carSeat(base: CFrame, track: Track, t: number, seat: number): CFrame
	return Rides.car(base, track, t, (seat + 1) // 2) * CFrame.new(if seat % 2 == 1 then -1.4 else 1.4, 1.46, -0.6) * BACK -- its top is the cushion of the model, as in every other seat
end

-- The big wheel -----------------------------------------------------------------------------------------------------------

Rides.Wheel = { cabins = 8, seats = 2, radius = 23, hub = 29.5, hangs = 5.6, turn = 40, hold = 20, top = 0.72, reach = 13, every = 0.5 }

-- How far round it is. 0 is the bottom for the first cabin. from: where it began, held: seconds it has stood still since.
function Rides.angle(from: number, since: number, held: number): number
	return from + math.max(0, since - held) / Rides.Wheel.turn * 2 * math.pi
end

function Rides.cabin(angle: number, cabin: number): number -- the angle of one cabin from the bottom, 0 to 2 pi
	return (angle + (cabin - 1) * 2 * math.pi / Rides.Wheel.cabins) % (2 * math.pi)
end

-- In the space of the ride: along the front, and how high its floor is.
function Rides.sways(around: number): (number, number)
	local row = Rides.Wheel
	return math.sin(around) * row.radius, row.hub - math.cos(around) * row.radius - row.hangs
end

function Rides.cabinAt(base: CFrame, ride: At, around: number): CFrame
	local u, y = Rides.sways(around)
	local x, z = Rides.spot(ride, u, 0)
	return base * CFrame.new(-x, y, z) * CFrame.Angles(0, -Rides.turn(ride), 0)
end

function Rides.cabinSeat(base: CFrame, ride: At, angle: number, seat: number): CFrame
	return Rides.cabinAt(base, ride, Rides.cabin(angle, (seat + 1) // 2)) * CFrame.new(if seat % 2 == 1 then -1.3 else 1.3, 1.5, -0.6) * BACK -- towards the capsule
end

-- Who hangs lowest, and how far from the bottom that is.
function Rides.lowest(angle: number): (number, number)
	local best, off = 1, math.huge
	for cabin = 1, Rides.Wheel.cabins do
		local around = Rides.cabin(angle, cabin)
		local far = math.min(around, 2 * math.pi - around)
		if far < off then
			best, off = cabin, far
		end
	end
	return best, off
end

-- The log flume --------------------------------------------------------------------------------------------------------------

Rides.Flume = { wait = 6, long = 204, from = 276, edge = 155, down = 22, unload = 6, back = 12, seats = 4, goods = 4, reach = 16, dock = 15, pool = 76, splash = { wide = 20, lasts = 10 } }
Rides.Slope = { { 0, 3 }, { 24, 3 }, { 84, 16 }, { 152, 18 }, { 158, 18 }, { 184, 3 }, { 999, 3 } }

local water: Run? = nil
function Rides.stream(): Run
	local new = water or run(Rides.Flume.long, Rides.Flume.down, function(t)
		return if t < 84 then 8 elseif t < 158 then 11 elseif t < 186 then 26 else 14
	end)
	water = new
	return new
end

-- How far the log is, how fast, and whether it can be seen: on its way back it dives under the pool and comes up at the dock.
function Rides.log(since: number): (number, number, boolean)
	local row = Rides.Flume
	if since < row.down then
		local far, speed = Rides.gone(Rides.stream(), since)
		return far, speed, true
	elseif since < row.down + row.unload then
		return row.long, 0, true
	elseif since < row.down + row.unload + row.back then
		return 0, 0, false
	end
	return 0, 0, true
end

function Rides.logAt(base: CFrame, flume: Flume, far: number): CFrame
	local function high(t: number): number
		return Rides.high(Rides.Slope, t)
	end
	return Rides.frame(base, flume.x, high(far) + 0.6, Rides.Flume.from - far, 0, -1, (high(far + 2) - high(far - 2)) / 4)
end

Rides.House = { at = 146, low = 17 } -- the house over its top: how many studs from the dock, and how high its floor is in the model
Rides.Fall = { 158, 184 } -- where the water falls

-- The trough under it, from so many studs to so many: shorter pieces where it bends over the top and at the bottom of the slide.
function Rides.trough(): { { number } }
	local list, from = {}, 0
	while from < Rides.Flume.long - 0.01 do
		local to = math.min(from + 12, Rides.Flume.long)
		local off = Rides.high(Rides.Slope, (from + to) / 2) - (Rides.high(Rides.Slope, from) + Rides.high(Rides.Slope, to)) / 2
		if math.abs(off) > 0.5 then
			to = math.min(from + 6, Rides.Flume.long)
		end
		table.insert(list, { from, to })
		from = to
	end
	return list
end

function Rides.bed(flume: Flume): (number) -> (number, number, number, number, number) -- for Rides.laid
	return function(far: number)
		return flume.x, Rides.high(Rides.Slope, far) + 0.6, Rides.Flume.from - far, 0, -1
	end
end

function Rides.logSeat(base: CFrame, flume: Flume, far: number, seat: number): CFrame
	return Rides.logAt(base, flume, far) * CFrame.new(if seat % 2 == 1 then -1.3 else 1.3, 1.46, if seat <= 2 then 2.6 else -0.9) * BACK
end

-- The ghost train -----------------------------------------------------------------------------------------------------------------

Rides.Ghost = { wait = 5, cars = 2, seats = 2, round = 20, front = 20, reach = 12, ghosts = 5, pops = 9, gift = 6, wide = 17, deep = 24 }
local tunnel: Zoo.Ring = { x = 0, half = 9.5, near = -29, far = 15.5, round = 7, tight = 4, way = 1 } -- in the space of the ride, v counted the other way: once in, round the end and out again

function Rides.tunnel(): number
	return Zoo.length(tunnel)
end

-- t: studs from the middle of the front, where people get on. Gives u, v and the way it goes there.
function Rides.haunt(t: number): (number, number, number, number)
	local u, back, du, dv = Zoo.along(tunnel, t)
	return u, -back, du, -dv
end

function Rides.ghostCar(since: number, car: number): number -- soft at the ends of every round
	local round, long = Rides.Ghost.round, Rides.tunnel()
	return math.max(0, since) / round * long - (car - 1) * 11
end

function Rides.ghostAt(base: CFrame, ride: At, t: number): CFrame
	local u, v, du, dv = Rides.haunt(t)
	local x, z = Rides.spot(ride, u, v)
	local ax, az = Rides.spot(ride, u + du, v + dv)
	return base * CFrame.new(-x, 0.3, z) * CFrame.Angles(0, -math.atan2(ax - x, az - z), 0)
end

function Rides.ghostSeat(base: CFrame, ride: At, since: number, seat: number): CFrame
	return Rides.ghostAt(base, ride, Rides.ghostCar(since, (seat + 1) // 2)) * CFrame.new(if seat % 2 == 1 then -1.3 else 1.3, 1.95, -0.9) * BACK
end

-- The cardboard ones stand along the walls, and look at the track.
function Rides.spook(number: number): (number, number, number) -- u, v, and the u it looks to
	local places = { { -16.5, 6 }, { -16.5, -8 }, { 0, -21 }, { 16.5, -8 }, { 16.5, 6 } }
	local one = places[number]
	return one[1], one[2], if one[1] == 0 then 0 else -math.sign(one[1])
end

function Rides.inside(ride: At, x: number, z: number): boolean -- in the dark
	local u, v = Rides.locally(ride, x, z)
	return math.abs(u) < 18 and v > -26 and v < 15
end

-- Bumper cars ------------------------------------------------------------------------------------------------------------------------

Rides.Bumpers = { cars = 6, wide = 25.5, deep = 18.5, body = 3.6, hit = 9, bounce = 0.55, flies = 20, again = 2.5, stun = 2, reach = 10, far = 30 }
export type Bumper = { x: number, z: number, yaw: number, speed: number, wheel: number, stop: number, sideX: number, sideZ: number } -- in map space. sideX, sideZ: studs a second it is knocked along

function Rides.parked(hall: At, number: number): Bumper
	local u, v = -17.5 + (number - 1) % 3 * 17.5, if number <= 3 then 9 else -9
	local x, z = Rides.spot(hall, u, v)
	return { x = x, z = z, yaw = Rides.turn(hall) + (if number <= 3 then math.pi else 0), speed = 0, wheel = 0, stop = 0, sideX = 0, sideZ = 0 }
end

-- Kept on the metal floor. Gives whether it has run into the edge.
function Rides.kerb(hall: At, one: Bumper): boolean
	local row = Rides.Bumpers
	local u, v = Rides.locally(hall, one.x, one.z)
	local cu, cv = math.clamp(u, -row.wide + row.body, row.wide - row.body), math.clamp(v, -row.deep + row.body, row.deep - row.body)
	if cu == u and cv == v then
		return false
	end
	one.x, one.z = Rides.spot(hall, cu, cv)
	return true
end

-- All cars at once, after each of them has driven. Gives which two have met, and how hard.
function Rides.crash(list: { Bumper }): { { a: number, b: number, hard: number } }
	local row, met = Rides.Bumpers, {}
	for a = 1, #list do
		for b = a + 1, #list do
			local one, other = list[a], list[b]
			local dx, dz = other.x - one.x, other.z - one.z
			local far = math.sqrt(dx * dx + dz * dz)
			if far < row.body * 2 then
				if far < 1e-3 then
					dx, dz, far = 1, 0, 1
				end
				dx, dz = dx / far, dz / far
				local push = (row.body * 2 - math.min(far, row.body * 2)) / 2
				one.x, one.z, other.x, other.z = one.x - dx * push, one.z - dz * push, other.x + dx * push, other.z + dz * push
				local function along(car: Bumper): number
					return (math.sin(car.yaw) * car.speed + car.sideX) * dx + (math.cos(car.yaw) * car.speed + car.sideZ) * dz
				end
				local hard = along(one) - along(other)
				if hard > 1 then
					local knock = hard * (0.5 + row.bounce / 2)
					one.sideX, one.sideZ, other.sideX, other.sideZ = one.sideX - dx * knock, one.sideZ - dz * knock, other.sideX + dx * knock, other.sideZ + dz * knock
					table.insert(met, { a = a, b = b, hard = hard })
				end
			end
		end
	end
	return met
end

function Rides.slide(one: Bumper, dt: number) -- what a knock leaves, and how it dies away
	one.x += one.sideX * dt
	one.z += one.sideZ * dt
	local left = math.exp(-3.2 * dt)
	one.sideX, one.sideZ = one.sideX * left, one.sideZ * left
end

-- The teacups -------------------------------------------------------------------------------------------------------------------------

Rides.Cups = { wide = 17, curl = 8, rest = 20, dizzy = 3, around = 6, pace = 9, spin = 1.1, seats = 4 }

function Rides.curl(since: number, x: number, z: number): (number, number) -- where somebody who walks in curls wants to be next
	local a = since * Rides.Cups.pace / Rides.Cups.around
	return x + math.sin(a) * Rides.Cups.around * (1 - since / Rides.Cups.curl * 0.5), z + (math.cos(a) - 1) * Rides.Cups.around * 0.6
end

function Rides.cup(number: number): (number, number)
	return if number % 2 == 1 then -9 else 9, if number <= 2 then 9 else -9
end

function Rides.cupSeat(base: CFrame, ride: At, number: number, turned: number): CFrame -- on the bench behind its little wheel
	local u, v = Rides.cup(number)
	local x, z = Rides.spot(ride, u, v)
	return base * CFrame.new(-x, 1.58, z) * CFrame.Angles(0, -Rides.turn(ride) + turned, 0) * CFrame.new(0, 0, 0.6)
end

-- The queue ------------------------------------------------------------------------------------------------------------------------------
-- 16 wide and 14 deep. Three ribbons across, each with its opening at the other end, and one on either side.

Rides.Queue = { half = 8, deep = 14, pace = 4.6, rest = 20, duck = 2.4, tear = 9, giant = 9 }
Rides.Ribbons = { { -3.5, 14, 8, 14 }, { -8, 9.3, 3.5, 9.3 }, { -3.5, 4.7, 8, 4.7 }, { -8, 0, 3.5, 0 }, { -8, 0, -8, 14 }, { 8, 0, 8, 14 } } -- from u, v to u, v
Rides.Zigzag = { { -5.8, 16 }, { -5.8, 11.6 }, { 5.8, 11.6 }, { 5.8, 7 }, { -5.8, 7 }, { -5.8, 2.3 }, { 5.8, 2.3 }, { 5.8, -2 } } -- how somebody polite walks

-- Where they are after so many seconds in the queue, in the space of the queue. Nothing: through.
function Rides.waits(seconds: number): (number?, number?)
	local left = seconds * Rides.Queue.pace
	for i = 2, #Rides.Zigzag do
		local a, b = Rides.Zigzag[i - 1], Rides.Zigzag[i]
		local far = math.abs(b[1] - a[1]) + math.abs(b[2] - a[2])
		if left <= far then
			return a[1] + (b[1] - a[1]) * left / far, a[2] + (b[2] - a[2]) * left / far
		end
		left -= far
	end
	return nil, nil
end

function Rides.queued(u: number, v: number, edge: number): boolean
	return math.abs(u) < Rides.Queue.half + edge and v > -edge and v < Rides.Queue.deep + edge
end

-- Did this step go through a ribbon?
function Rides.crosses(u0: number, v0: number, u1: number, v1: number): boolean
	local function side(ax: number, ay: number, bx: number, by: number, px: number, py: number): number
		return (bx - ax) * (py - ay) - (by - ay) * (px - ax)
	end
	for _, one in Rides.Ribbons do
		if side(one[1], one[2], one[3], one[4], u0, v0) * side(one[1], one[2], one[3], one[4], u1, v1) < 0 and side(u0, v0, u1, v1, one[1], one[2]) * side(u0, v0, u1, v1, one[3], one[4]) < 0 then
			return true
		end
	end
	return false
end

-- Prize stalls ------------------------------------------------------------------------------------------------------------------------------

Rides.Stall = { balls = 3, need = 2, every = 2.6, swing = 5, good = 1.7, late = 0.2, rest = 25, most = 2, reach = 9, soon = 0.7 } -- late: how long ago the eye may have seen it
Rides.Snack = { lasts = 20, pace = 1.2 }
Rides.Balloon = { high = 24, lasts = 90 }
Rides.Bear = { near = 20, lasts = 7, lures = 45 }

function Rides.tins(clock: number, number: number): number -- how far along the counter they are
	return math.sin((clock + number * 0.7) / Rides.Stall.every * 2 * math.pi) * Rides.Stall.swing
end

function Rides.hits(clock: number, number: number): boolean -- was the pyramid in the middle when the ball left?
	for back = 0, Rides.Stall.late, 0.05 do
		if math.abs(Rides.tins(clock - back, number)) < Rides.Stall.good then
			return true
		end
	end
	return false
end

-- The bell of the main prize. Everybody within three seconds, or one alone while the light is at the top.
Rides.Bell = { within = 3, every = 1.6, good = 0.16, late = 0.2, reach = 13 }
function Rides.light(clock: number): number -- 0 below, 1 at the top
	return 0.5 - 0.5 * math.cos(clock / Rides.Bell.every * 2 * math.pi)
end
function Rides.rings(clock: number): boolean
	for back = 0, Rides.Bell.late, 0.04 do
		if Rides.light(clock - back) > 1 - Rides.Bell.good then
			return true
		end
	end
	return false
end

-- Finds ------------------------------------------------------------------------------------------------------------------------------------------

Rides.Thirteen = { two = 2, one = 5, reach = 10 } -- seconds two people push it, and one alone

-- What the map tells the screens --------------------------------------------------------------------------------------------------------------------

function Rides.tell(plan: Plan): { [string]: any }
	local list: { [string]: any } = { Middle = plan.middle, Side = plan.side, FlumeX = plan.flume.x, TrackX = plan.track.ring.x, TrackWay = plan.track.ring.way, TrackFirst = plan.track.first }
	for _, ride in plan.rides do
		list[ride.kind .. "At"], list[ride.kind .. "Out"] = Vector3.new(ride.x, 0, ride.z), Vector3.new(ride.outX, 0, ride.outZ)
		if ride.queue then
			list[ride.kind .. "Queue"] = Vector3.new(ride.queue[1], 0, ride.queue[2])
		end
	end
	for i, stall in plan.stalls do
		list[`Stall{i}At`], list[`Stall{i}Out`], list[`Stall{i}Prize`] = Vector3.new(stall.x, 0, stall.z), Vector3.new(stall.outX, 0, stall.outZ), stall.prize
	end
	list.VaultAt, list.VaultOut = Vector3.new(plan.vault.x, 0, plan.vault.z), Vector3.new(plan.vault.outX, 0, plan.vault.outZ)
	return list
end

function Rides.hear(get: (string) -> any): Plan? -- nothing while it has not all arrived
	local function at(name: string): any
		local where, out = get(name .. "At"), get(name .. "Out")
		return if typeof(where) == "Vector3" and typeof(out) == "Vector3" then { kind = name, x = where.X, z = where.Z, outX = out.X, outZ = out.Z, lever = Rides.Levers[name] } else nil
	end
	for _, name in { "Middle", "Side", "FlumeX", "TrackX", "TrackWay", "TrackFirst" } do
		if type(get(name)) ~= "number" then
			return nil
		end
	end
	local rides, stalls, vault = {}, {}, at("Vault")
	for _, kind in Rides.Kinds do
		local ride, queue = at(kind), get(kind .. "Queue")
		if not ride then
			return nil
		end
		ride.queue = if typeof(queue) == "Vector3" then { queue.X, queue.Z } else nil
		table.insert(rides, ride)
	end
	for i = 1, 3 do
		local stall = at(`Stall{i}`)
		if not stall then
			return nil
		end
		stall.prize = get(`Stall{i}Prize`) or "Snack"
		stalls[i] = stall
	end
	if not vault then
		return nil
	end
	return {
		middle = get("Middle"), side = get("Side"), rides = rides, stalls = stalls, vault = vault, posts = {}, doors = {},
		track = { ring = Rides.ring(get("TrackX"), get("TrackWay")), first = get("TrackFirst"), long = Rides.round() }, flume = { x = get("FlumeX"), side = get("Side") },
	} :: any
end

-- Nothing that somebody needs may lie here: under a train, in the log, on a floor that turns or that cars drive on, or in a queue.
function Rides.off(plan: Plan, x: number, z: number, more: number?): boolean
	local edge = more or 0
	for _, ride in plan.rides do
		local u, v = Rides.locally(ride, x, z)
		local queue = ride.queue
		if queue and Rides.queued(u - queue[1], v - queue[2], edge) then
			return true
		elseif ride.kind == "Cups" and u * u + v * v < (Rides.Cups.wide + edge) ^ 2 then
			return true
		elseif ride.kind == "Bumpers" and math.abs(u) < 28 + edge and math.abs(v) < 22 + edge then
			return true
		elseif ride.kind == "Ghost" and math.abs(u) < 20 + edge and math.abs(v) < 30 + edge then
			return true
		elseif ride.kind == "Wheel" and math.abs(u) < 7 + edge and math.abs(v) < 8 + edge then
			return true
		end
	end
	local _, far = Zoo.nearest(plan.track.ring, x, z)
	return far < Rides.Coaster.wide + edge or math.abs(x - plan.flume.x) < 6 + edge
end

-- The nearest ground where somebody who gets off can stand and walk away. open: can people walk there?
function Rides.near(plan: Plan, open: (number, number) -> boolean, x: number, z: number): (number, number)
	for far = 0, 70, 2 do
		for i = 0, math.max(0, far * 3 - 1) do
			local turn = i / math.max(1, far * 3) * 2 * math.pi
			local px, pz = x + math.sin(turn) * far, z + math.cos(turn) * far
			if open(px, pz) and not Rides.off(plan, px, pz, 1.5) then
				return px, pz
			end
		end
	end
	return 0, 30 -- in front of the gate, which is always free
end

return Rides
