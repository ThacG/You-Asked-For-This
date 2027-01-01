--!strict
-- The swimming pool: its water, slides, waves, plug, whistle, sauna, duck and wet feet. Shapes, numbers and rules in map space (X left to
-- right, Z away from the capsule), heights over the deck. No parts, no players. Backrooms/Canals and Backrooms/Slides lay it into a building,
-- Maps/PoolHall builds it, PoolActs runs it and PoolController draws it and moves the own body before the server has answered.
local Pool = {}

export type Point = { x: number, z: number }
export type Rect = { x: number, z: number, w: number, d: number }
-- A straight stretch of canal from a to b, which is the way to the capsule. rest: how far it still is from b.
export type Canal = { a: Point, b: Point, dx: number, dz: number, long: number, rest: number, x: number, z: number, w: number, d: number }
-- One piece of a slide. x, z, y: where the way down enters it. long: on the slide, flat: on the map.
export type Chute = { kind: "Straight" | "Curve", x: number, z: number, y: number, dx: number, dz: number, long: number, flat: number, drop: number, from: number }
export type Slide = {
	color: number, room: number, top: number, chutes: { Chute }, long: number, -- room: where it ends, top: where it begins
	mouth: { x: number, z: number, dx: number, dz: number }, foot: { x: number, z: number, dx: number, dz: number }, -- the mouth in the map space of its own storey
	solids: { Rect }, free: Rect, -- free: where people land
}
export type Net = {
	hall: number, basin: Rect, tower: number, exit: Point, canals: { Canal }, waves: number?, spread: Rect?, -- tower: the side it stands on. waves: the room with the machine, spread: its own water
	home: Point, dry: Point, pump: Rect, door: Point, plug: Point, ladders: { { x: number, z: number, dx: number, dz: number } }, -- home: where the last canal ends. dry: beside it on the floor
	duck: { Point }, duckLong: number, slides: { Slide },
}

-- Numbers ---------------------------------------------------------------------------------------------------------

Pool.Hall = { w = 3, h = 2, tall = 52 } -- cells, and how high it is. The tower is 46
Pool.Basin = { w = 70, d = 50, deep = 14, shelf = 10 } -- shelf: knee-deep on the side of the capsule, then it slopes down at 45 degrees
Pool.Canal = { wide = 8, deep = 1.4 }
Pool.Spread = 24 -- the water in front of the wave machine, a square
Pool.Top = 0.25 -- the surface lies this much under the deck
Pool.Wade = 2 / 3 -- of the usual pace in water up to the knee, monsters too
Pool.Quiet = 20 -- studs. Feet in water are not heard further away
Pool.Swim = 4 -- studs of water in which one swims
Pool.Breath = 25 -- seconds under water, then somebody comes up coughing. Nobody drowns
Pool.Cough = 3
Pool.Wet = { lasts = 12, towel = 7, rest = 6 } -- prints, how close a towel is, and the pause of a rail
Pool.Float = { reach = 6.5, keep = 4.5, pace = 16, side = 1.6, drift = 0.6 } -- who pushes, how far ahead it stays, how fast at most, the gap to the edge
Pool.Waves = { first = 40, every = 70, bell = 4, run = 8, push = 15, hunters = 11, loud = 90 }
Pool.Hold = { reach = 6, near = 7 } -- how close a ladder or column is, and how close to the water it has to be
Pool.Plug = { two = 3, one = 8, reach = 9, sink = 5, dry = 50, fill = 20, leave = 7, rest = 45, gifts = 3 } -- seconds. sink is part of dry. leave: the door to the pump room stays open so long while it fills
Pool.Whistle = { lasts = 4, again = 40, loud = 130, reach = 8 }
Pool.Sauna = { sits = 20, lasts = 60, pace = 1.2, reach = 9, steam = 15, sight = 15, again = 30, cloud = 26 } -- cloud: how far around the hut it hangs
Pool.Duck = { pace = 5, seats = 3, reach = 11, high = 6.2, long = 16, again = 0.6, loud = 45, sinks = 0.35 }
Pool.Slide = { speed = 45, top = 19, lip = 1.5, half = 3.5, fly = 20, glide = 4, land = 24, run = 17, up = 3, mouth = 5, hole = 13, again = 1.5, high = 7.5 } -- top: the floor upstairs. hole: how long the hole in it is. run: who is faster than this flies. up: seconds a hunter sits there. high: under more than this one walks through
Pool.Radius, Pool.Drop = 12.5, 3 -- the middle line of a curve, and how far it goes down
Pool.Piece = 16 -- a straight piece
Pool.Diver = { chance = 0.10, holds = 10, near = 9 }
Pool.Key = { chance = 0.08, near = 6 }
Pool.Spill = { reach = 16, wide = 18, pace = 0.85 } -- a canal runs over where a wall broke this close to it. Ankle-deep
Pool.Wash = 0.5 -- seconds between two looks at who is where
Pool.Pump = { w = 24, d = 20, high = 9 }

local DEEP, SHALLOW = Pool.Basin.deep, Pool.Canal.deep

-- Water -----------------------------------------------------------------------------------------------------------

local function within(box: Rect, x: number, z: number, more: number): boolean
	return math.abs(x - box.x) <= box.w / 2 + more and math.abs(z - box.z) <= box.d / 2 + more
end
Pool.within = within

function Pool.basin(box: Rect): Rect -- in the middle of its hall
	return { x = box.x, z = box.z, w = Pool.Basin.w, d = Pool.Basin.d }
end

-- How deep the bottom lies under the deck, 0 where there is none.
function Pool.depth(net: Net, x: number, z: number): number
	if within(net.basin, x, z, 0) then
		local out = z - (net.basin.z - net.basin.d / 2) - Pool.Basin.shelf
		return math.clamp(SHALLOW + out, SHALLOW, DEEP)
	end
	for _, one in net.canals do
		if within(one, x, z, 0) then
			return SHALLOW
		end
	end
	return if net.spread and within(net.spread, x, z, 0) then SHALLOW else 0
end

-- Is there water or a slide within so many studs? Nothing lies, stands or is set up there.
function Pool.near(net: Net, x: number, z: number, more: number): boolean
	if within(net.basin, x, z, more) or net.spread and within(net.spread, x, z, more) then
		return true
	end
	for _, one in net.canals do
		if within(one, x, z, more) then
			return true
		end
	end
	for _, slide in net.slides do
		if within(slide.free, x, z, more) then
			return true
		end
		for _, one in slide.solids do
			if within(one, x, z, more) then
				return true
			end
		end
		if math.abs(x - slide.mouth.x) < 12 + more and math.abs(z - slide.mouth.z) < 12 + more then
			return true
		end
	end
	return false
end

-- How full it is since the plug came out, 1 for full. Nothing: nobody has pulled it.
function Pool.level(since: number?): number
	local plug = Pool.Plug
	if not since or since < 0 then
		return 1
	elseif since < plug.sink then
		return 1 - since / plug.sink
	elseif since < plug.dry then
		return 0
	end
	return math.min(1, (since - plug.dry) / plug.fill)
end

-- The surface over the deck at that level. In a canal it is gone long before the basin is empty.
function Pool.surface(level: number): number
	return -Pool.Top - (DEEP - Pool.Top) * (1 - level)
end

-- How much water there is at a point.
function Pool.water(net: Net, x: number, z: number, level: number): number
	return math.max(0, Pool.depth(net, x, z) + Pool.surface(level))
end

-- The door to the pump room stands open from when the floor is dry until shortly after it starts to fill.
function Pool.open(since: number?): boolean
	return since ~= nil and since >= Pool.Plug.sink and since < Pool.Plug.dry + Pool.Plug.leave
end

-- How high over the deck somebody stands there, on the bottom of the basin, in a canal or in the pump room. y: where they are.
function Pool.ground(net: Net, x: number, z: number, y: number): number
	if y < -DEEP / 2 and within(net.pump, x, z, 1) then
		return -DEEP
	end
	return -Pool.depth(net, x, z)
end

-- Waves -----------------------------------------------------------------------------------------------------------

-- since: seconds since the doors opened. The answer is "Bell", "Run" or nothing, how long already, and the number of the wave.
function Pool.wave(since: number): (string?, number, number)
	local w = Pool.Waves
	local from = since - w.first
	if from < 0 then
		return nil, 0, 0
	end
	local round, into = math.floor(from / w.every) + 1, from % w.every
	if into < w.bell then
		return "Bell", into, round
	elseif into < w.bell + w.run then
		return "Run", into - w.bell, round
	end
	return nil, 0, round
end

-- The same, but there are no waves while the basin is empty or still filling. out: seconds since the plug came out.
function Pool.now(since: number, out: number?): (string?, number, number)
	local what, into, round = Pool.wave(since)
	if what and Pool.level(out) < 0.9 then
		return nil, 0, round
	end
	return what, into, round
end

-- Where somebody can hold on: every ladder, and every column that stands close to the water.
function Pool.holds(net: Net, things: { any }): { Point }
	local list: { Point } = {}
	for _, one in net.ladders do
		table.insert(list, { x = one.x, z = one.z })
	end
	for _, thing in things do
		if thing.kind == "TiledColumn" and thing.z < 390 then
			local wet = within(net.basin, thing.x, thing.z, Pool.Hold.near) or net.spread ~= nil and within(net.spread, thing.x, thing.z, Pool.Hold.near)
			for _, one in net.canals do
				wet = wet or within(one, thing.x, thing.z, Pool.Hold.near)
			end
			if wet then
				table.insert(list, { x = thing.x, z = thing.z })
			end
		end
	end
	return list
end

-- The nearest of them in reach.
function Pool.hold(holds: { Point }, x: number, z: number, reach: number): number?
	local best, near = nil :: number?, reach * reach
	for i, one in holds do
		local far = (one.x - x) ^ 2 + (one.z - z) ^ 2
		if far <= near then
			best, near = i, far
		end
	end
	return best
end

-- The way the waves run there: to the shallow end and on along the canals to the capsule. Towards the middle of a canal as well, so that
-- nothing hangs on its edge. Nothing on dry land.
function Pool.flow(net: Net, x: number, z: number): (number, number)
	local best, least = nil :: Canal?, math.huge
	for _, one in net.canals do
		if within(one, x, z, 0) then
			local ahead = (one.b.x - x) * one.dx + (one.b.z - z) * one.dz
			local left = if ahead > 0.01 then ahead + one.rest else one.rest + 20 -- past its end the next one takes over
			if left < least then
				best, least = one, left
			end
		end
	end
	local toX, toZ: number
	if best then
		local ahead = math.max(0, (best.b.x - x) * best.dx + (best.b.z - z) * best.dz)
		if ahead < 0.5 and best.rest < 0.5 then
			return 0, 0 -- home
		end
		local side = (best.b.x - x) * best.dz + (best.b.z - z) * best.dx -- how far off the middle line
		toX, toZ = best.dx * 6 + best.dz * side, best.dz * 6 + best.dx * side
	elseif within(net.basin, x, z, 0) then
		local shelf = net.basin.z - net.basin.d / 2 + Pool.Basin.shelf
		if z > shelf then
			toX, toZ = math.clamp((net.exit.x - x) / 20, -1, 1), -1
		else
			toX, toZ = net.exit.x - x, net.exit.z - z
		end
	elseif net.spread and within(net.spread, x, z, 0) then
		toX, toZ = net.canals[1].a.x - x, net.canals[1].a.z - z
		for _, one in net.canals do -- the canal that begins here
			if within(net.spread, one.a.x, one.a.z, 5) then
				toX, toZ = one.b.x - x, one.b.z - z
				break
			end
		end
	else
		return 0, 0
	end
	local long = math.sqrt(toX * toX + toZ * toZ)
	if long < 0.01 then
		return 0, 0
	end
	return toX / long, toZ / long
end

-- Floating --------------------------------------------------------------------------------------------------------

local function wet(net: Net, x: number, z: number, gap: number): boolean
	if within(net.basin, x, z, -gap) or net.spread and within(net.spread, x, z, -gap) then
		return true
	end
	for _, one in net.canals do
		if within(one, x, z, -gap) then
			return true
		end
	end
	return false
end

-- The same spot, or the nearest one that floats free of the edge. Nothing if it is not in the water at all.
function Pool.afloat(net: Net, x: number, z: number): (number?, number?)
	local gap = Pool.Float.side
	if wet(net, x, z, gap) then
		return x, z
	elseif not wet(net, x, z, 0) then
		return nil, nil
	end
	local bx, bz, least = nil :: number?, nil :: number?, math.huge
	local function try(box: Rect)
		if within(box, x, z, 0) then
			local nx, nz = math.clamp(x, box.x - box.w / 2 + gap, box.x + box.w / 2 - gap), math.clamp(z, box.z - box.d / 2 + gap, box.z + box.d / 2 - gap)
			local far = math.abs(nx - x) + math.abs(nz - z)
			if far < least then
				bx, bz, least = nx, nz, far
			end
		end
	end
	try(net.basin)
	if net.spread then
		try(net.spread)
	end
	for _, one in net.canals do
		try(one)
	end
	return bx, bz
end

-- Where something that floats is dt seconds later. people: who is in the water. running: the waves are. It never leaves the water by itself.
function Pool.step(net: Net, x: number, z: number, dt: number, people: { Point }, running: boolean): (number, number)
	local f = Pool.Float
	local goX, goZ = 0, 0
	if running then
		local dx, dz = Pool.flow(net, x, z)
		goX, goZ = dx * Pool.Waves.push * dt, dz * Pool.Waves.push * dt
	end
	for _, one in people do
		local dx, dz = x - one.x, z - one.z
		local far = math.sqrt(dx * dx + dz * dz)
		if far < f.keep then
			local by = math.min(f.keep - far, f.pace * dt)
			if far < 0.1 then
				dx, dz, far = 1, 0, 1
			end
			goX += dx / far * by
			goZ += dz / far * by
		end
	end
	local nx, nz = x + goX, z + goZ
	if wet(net, nx, nz, f.side) then
		return nx, nz
	elseif wet(net, nx, z, f.side) then
		return nx, z
	elseif wet(net, x, nz, f.side) then
		return x, nz
	end
	return x, z
end

-- How high over the deck the underside of something that floats is. Without water it lies on the bottom. sink: how deep it lies in the water.
function Pool.lies(net: Net, x: number, z: number, level: number, sink: number): number
	return math.max(-Pool.depth(net, x, z), Pool.surface(level) - sink)
end

function Pool.home(net: Net, x: number, z: number): boolean
	return (x - net.home.x) ^ 2 + (z - net.home.z) ^ 2 < 3.5 ^ 2
end

-- Slides ----------------------------------------------------------------------------------------------------------

-- Two straight pieces or three go down steeply, a curve only a little. Every shape ends level, 1.5 over the floor. The first piece is a
-- steep one, so that the slide is soon under the floor it starts on.
local function shape(...: string): { string }
	return { ... }
end
Pool.Shapes = { shape("Straight", "Curve", "Straight"), shape("Straight", "Straight", "Straight"), shape("Straight", "Straight", "Curve") }
Pool.Level = 8 -- the level piece at the end

-- The pieces of a slide whose mouth is there and looks along dx, dz.
function Pool.chutes(x: number, z: number, dx: number, dz: number, kinds: { string }): { Chute }
	local list: { Chute } = {}
	local straight = 0
	for _, kind in kinds do
		straight += if kind == "Straight" then 1 else 0
	end
	local s = Pool.Slide
	local drop = (s.top - s.lip - (#kinds - straight) * Pool.Drop) / straight
	local y, from = s.top, 0
	local function add(kind: any, long: number, down: number)
		local flat = if kind == "Straight" then math.sqrt(long * long - down * down) else long
		table.insert(list, { kind = kind, x = x, z = z, y = y, dx = dx, dz = dz, long = long, flat = flat, drop = down, from = from })
		if kind == "Straight" then
			x, z = x + dx * flat, z + dz * flat
		else
			local nx, nz = -dz, dx -- to the left in the world, where X runs the other way
			x, z = x + (dx + nx) * Pool.Radius, z + (dz + nz) * Pool.Radius
			dx, dz = nx, nz
		end
		y, from = y - down, from + long
	end
	for _, kind in kinds do
		if kind == "Straight" then
			add(kind, Pool.Piece, drop)
		else
			add(kind, Pool.Radius * math.pi / 2, Pool.Drop)
		end
	end
	add("Straight", Pool.Level, 0)
	return list
end

-- A point on a slide, so many studs from its mouth: x, z, height over the ground floor's deck, and the way it goes there.
-- Past the end somebody fast flies an arc, and everybody else drops off the edge.
function Pool.at(slide: Slide, far: number, fast: boolean?): (number, number, number, number, number)
	local chutes = slide.chutes
	local foot = slide.foot
	if far >= slide.long then
		local reach = if fast then Pool.Slide.fly else Pool.Slide.glide
		local out = math.min(far - slide.long, reach)
		local share = out / reach
		local hop = if fast then 1.6 * share * (1 - share) * 4 * 0.5 else 0
		return foot.x + foot.dx * out, foot.z + foot.dz * out, Pool.Slide.lip * (1 - share * share) + hop, foot.dx, foot.dz
	end
	far = math.max(0, far)
	local one = chutes[1]
	for _, chute in chutes do
		if far >= chute.from then
			one = chute
		end
	end
	local share = (far - one.from) / one.long
	if one.kind == "Straight" then
		return one.x + one.dx * one.flat * share, one.z + one.dz * one.flat * share, one.y - one.drop * share, one.dx, one.dz
	end
	local angle, r = share * math.pi / 2, Pool.Radius
	local nx, nz = -one.dz, one.dx
	local cos, sin = math.cos(angle), math.sin(angle)
	return one.x + nx * r * (1 - cos) + one.dx * r * sin, one.z + nz * r * (1 - cos) + one.dz * r * sin, one.y - one.drop * share, one.dx * cos + nx * sin, one.dz * cos + nz * sin
end

-- How far the whole ride is, and how long it takes.
function Pool.whole(slide: Slide, fast: boolean?): number
	return slide.long + (if fast then Pool.Slide.fly else Pool.Slide.glide)
end

-- What one piece covers on the map, and how high its underside hangs at its lowest.
function Pool.cover(one: Chute): (Rect, number)
	local low = one.y - one.drop - 1
	local half = Pool.Slide.half
	if one.kind == "Straight" then
		return { x = one.x + one.dx * one.flat / 2, z = one.z + one.dz * one.flat / 2, w = if one.dx ~= 0 then one.flat else half * 2, d = if one.dz ~= 0 then one.flat else half * 2 }, low
	end
	return { x = one.x + one.dx * 8 - one.dz * 4.5, z = one.z + one.dz * 8 + one.dx * 4.5, w = 16, d = 16 }, low
end

-- How far somebody upstairs has come past the edge of a mouth, and how far off its middle line they are.
function Pool.along(slide: Slide, x: number, z: number): (number, number)
	local m = slide.mouth
	return (x - m.x) * m.dx + (z - m.z) * m.dz, math.abs((x - m.x) * m.dz - (z - m.z) * m.dx)
end

-- How far a point of the ground floor's map is from where somebody on the slide could be, between these two places on it.
function Pool.off(slide: Slide, x: number, y: number, z: number, from: number, to: number, fast: boolean?): number
	local best = math.huge
	for far = math.max(0, from), math.max(0, to) + 2, 3 do
		local sx, sz, sy = Pool.at(slide, math.min(far, Pool.whole(slide, fast)), fast)
		best = math.min(best, (sx - x) ^ 2 + (sz - z) ^ 2 + (sy - y) ^ 2)
	end
	return math.sqrt(best)
end

-- The duck --------------------------------------------------------------------------------------------------------

-- How far it has drifted by now. It stands still without water, and while the whistle blows.
function Pool.drifted(far: number, at: number, drifts: boolean, clock: number): number
	return if drifts then far + math.max(0, clock - at) * Pool.Duck.pace else far
end

-- Back and forth along its way. far: studs it has drifted. The answer is where it is and the way it looks.
function Pool.duck(net: Net, far: number): (number, number, number, number)
	local points, long = net.duck, net.duckLong
	local into = far % (long * 2)
	local back = into > long
	local left = if back then long * 2 - into else into
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		local step = math.abs(b.x - a.x) + math.abs(b.z - a.z)
		if left <= step or i == #points - 1 then
			local share = if step > 0 then math.min(1, left / step) else 0
			local dx, dz = math.sign(b.x - a.x), math.sign(b.z - a.z)
			return a.x + (b.x - a.x) * share, a.z + (b.z - a.z) * share, if back then -dx else dx, if back then -dz else dz
		end
		left -= step
	end
	return points[1].x, points[1].z, 0, 1
end

-- Where the three sit on its back, in the space of the model: behind the head, which looks along +Z.
Pool.Seats = { Vector3.new(0, Pool.Duck.high, -2), Vector3.new(-3, Pool.Duck.high - 0.3, -5), Vector3.new(3, Pool.Duck.high - 0.3, -5) }

-- Where that seat is, over the deck, when the duck has drifted so far, and the way it looks.
function Pool.seat(net: Net, far: number, level: number, number: number): (number, number, number, number, number)
	local x, z, dx, dz = Pool.duck(net, far)
	local spot = Pool.Seats[number]
	-- The model looks along +Z and the map runs mirrored along X, so its left is our right.
	return x - spot.X * dz + spot.Z * dx, Pool.lies(net, x, z, level, Pool.Duck.sinks) + spot.Y, z + spot.X * dx + spot.Z * dz, dx, dz
end

-- Walking on the tower --------------------------------------------------------------------------------------------

-- How high a model with these boxes carries somebody at a point of its own space who is at height y. Steps up to 2 studs are climbed.
function Pool.top(solids: { { number } }, x: number, y: number, z: number): number?
	local best = nil :: number?
	for _, s in solids do
		local tilt = math.rad(s[8] or 0)
		local half = s[4] / 2 * math.cos(tilt)
		local dx, dz = x - s[1], z - s[3]
		if math.abs(dx) <= half + 0.01 and math.abs(dz) <= s[6] / 2 + 0.01 then
			local top = s[2] + s[5] / 2 / math.cos(tilt) + dx * math.tan(tilt)
			if top <= y + 2 and (not best or top > best) then
				best = top
			end
		end
	end
	return best
end

return Pool
