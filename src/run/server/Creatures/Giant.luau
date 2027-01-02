--!strict
-- Something far too big for the building, so it walks through it. It waits outside, wades in over the walls, goes after what it hears
-- and leaves again. Its head is above the roof: it hears running and walking, and only sees people under a hole it made itself.
-- Fair play: every attack is announced with the spot where it lands, sneaking and standing still really hide you, nothing lands near the
-- capsule, and between two visits there is peace. The kaiju is the measure of it, and every other monster that is too big moves like it, in
-- its own size. Under the open sky it does not vanish between two visits. It wanders over the whole map, slowly, and the next visit begins
-- wherever it is then, see amble. Pure rules in map space. GiantService makes the attacks real.
local Giant = {}

export type Person = { id: any, x: number, z: number, vx: number, vz: number, loud: number, open: boolean } -- loud: how far they are heard. open: no roof over them
export type World = {
	now: number, people: { Person }, depth: number, rage: boolean?,
	others: { { x: number, z: number, [any]: any } }?, -- where the other giants are
	blocked: ((x: number, z: number, radius: number) -> (boolean, boolean?))?, -- does something stand here that a foot would flatten, and is it a house?
}
export type Strike = {
	kind: string, x: number, z: number, radius: number, lands: number, hurts: number, why: string,
	foot: number?, -- Step: 1 is its right foot, -1 the left
	swing: number?, -- Step: seconds the foot is in the air, when it is not in a hurry
	mid: number?, half: number?, inner: number?, way: number?, -- Sweep: the tail passes from one side of mid to the other
	gap: number?, -- Cage: which way is out, and half says how wide
	w: number?, d: number?, -- Blaze: the furniture that burns
	toX: number?, toZ: number?, -- Beam: where it ends
	lasts: number?,
	hush: boolean?, -- its own body is heard there, so the landing is quiet
}
type Point = { x: number, z: number }
export type Mind = {
	x: number, z: number, yaw: number, foot: number, feet: { [number]: Point }, mode: string, since: number, until_: number, nextAt: number,
	paces: number, tricks: number, last: string?, visits: number, strikes: { Strike }, random: any, known: any, goal: Point?, look: any, bounds: any, shape: Shape, [string]: any,
}

-- What depends on how tall it is. The numbers below are for the kaiju.
export type Shape = { high: number, size: number, stride: number, side: number, foot: number, cadence: number, notice: number, berth: number, away: number, jaw: number, hurt: number, tricks: { string }, open: boolean }

Giant.Stride, Giant.Side, Giant.Foot = 22, 9, 9 -- how far one step goes, how far each foot is from its middle, and how wide it lands
Giant.Turn = math.rad(65) -- most it turns in one step
Giant.Clear, Giant.Berth = 14, 42 -- nothing lands this close to the capsule door, and its body stays this far away
Giant.Cadence, Giant.Notice = 1, 1.4 -- seconds between two steps, and how long before it lands a step can be seen
Giant.Tail = { warn = 1.65, lasts = 0.75, inner = 15, outer = 43, half = math.rad(72), hop = 9 } -- between its feet the tail passes over you. hop: only low gravity gets anybody over it
Giant.Beam = { warn = 1.35, pace = 27, long = 58, radius = 4.5, burn = 7 }
Giant.Peek = { warn = 1.3, grace = 0.9, lasts = 4.4, away = 26, near = 30, still = 3, bite = 0.8, jaw = 8 } -- still: slower than this, and it does not see you
Giant.Rubble = 1.7
Giant.Rest = 15 -- seconds of peace between two visits
Giant.Long = 45 -- it never stays longer than this
Giant.Hurts = { Step = 45, Sweep = 35, Bite = 50, Beam = 30, Burn = 10, Rubble = 25 }

-- How it walks between two visits. Slower and shorter steps, announced for longer. It never comes down where somebody is, and it only
-- flattens something every few seconds, so that the map is still one at the end.
Giant.Calm = {
	cadence = 1.7, notice = 1.9, swing = 1.25, stride = 0.8, turn = math.rad(38), hurts = 0.5,
	pause = { 2, 4 }, -- seconds it stands and looks when it has got somewhere
	wreck = 8, -- seconds between two things it steps on
	room = 6, -- studs around a foot that are free of people when it chooses the spot
	keep = 26, -- no foot closer to the capsule door than this, as in Smash.Keep
	edge = 10, -- its middle stays this far inside the map
	beats = 16, -- steps it gives one goal
	nosy = 0.35, -- how often it goes to see who made that noise
	rest = 2, -- peace is longer than in a building, because nobody has to wait for it to walk in and out
}

local function far(a: { x: number, z: number, [any]: any }, b: { x: number, z: number, [any]: any }): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end
local CAPSULE = { x = 0, z = 0 }
Giant.High = 54

-- Tall ones take longer and slower steps, short ones quicker and smaller ones, so nobody can simply walk away from either.
function Giant.shape(high: number, kind: string?, open: boolean?): Shape
	local size = high / Giant.High
	local slow = size ^ 0.6
	return {
		high = high, size = size, stride = Giant.Stride * slow, side = Giant.Side * size, foot = math.clamp(Giant.Foot * size ^ 0.6, 6.5, 13), cadence = Giant.Cadence * slow,
		notice = math.clamp(Giant.Notice * size ^ 0.25, 1.3, 1.7), berth = Giant.Berth + math.max(0, size - 1) * 18, away = Giant.Peek.away * size, jaw = Giant.Peek.jaw * math.clamp(size, 0.7, 1.3),
		hurt = math.clamp(size ^ 0.35, 0.7, 1.1), open = open == true,
		-- Only the kaiju breathes fire, and only a dinosaur of its size has a tail like it.
		tricks = if (kind or "Kaiju") == "Kaiju" then Giant.Tricks elseif kind == "Dinosaur" and size >= 0.75 and size <= 1.4 then { "Sweep", "Peek", "Roar" } else { "Pound", "Peek", "Roar" },
	}
end

function Giant.safe(x: number, z: number, radius: number): boolean -- far enough from the door
	return math.sqrt(x * x + z * z) >= Giant.Clear + radius
end

-- How much quicker it is: 1 at the first depth.
local function pace(world: World): number
	return (1 + 0.07 * math.clamp(world.depth - 1, 0, 4)) * (if world.rage then 1.18 else 1)
end

function Giant.new(plan: any, seed: number, wait: number, shape: Shape?): Mind
	local bounds = { left = math.huge, right = -math.huge, far = 0 }
	for _, room in plan.rooms do
		bounds.left, bounds.right = math.min(bounds.left, room.box.x - room.box.w / 2), math.max(bounds.right, room.box.x + room.box.w / 2)
		bounds.far = math.max(bounds.far, room.box.z + room.box.d / 2)
	end
	local mind: Mind = {
		x = 0, z = bounds.far + 60, yaw = math.pi, foot = 1, feet = {}, mode = "Away", since = 0, until_ = wait, nextAt = 0,
		paces = 0, tricks = 0, last = nil, visits = 0, strikes = {}, random = Random.new(seed), known = nil, goal = nil, look = nil, bounds = bounds, shape = shape or Giant.shape(Giant.High),
	}
	mind.been, mind.beats, mind.wreckAt, mind.stuck = {}, 0, 0, 0
	if mind.shape.open then -- it is there from the start
		for _, foot in { -1, 1 } do
			mind.feet[foot] = { x = -mind.shape.side * foot, z = mind.z }
		end
	end
	return mind
end

local function become(mind: Mind, now: number, mode: string)
	mind.mode, mind.since = mode, now
end

-- Is something there that would be flat afterwards, and is it a wall? broken: what already is. light: kinds that only fly aside and count for nothing.
function Giant.crowded(plan: any, broken: { [number]: boolean }, light: (string) -> boolean, x: number, z: number, radius: number): (boolean, boolean)
	for _, wall in plan.walls or {} do
		if math.abs(wall.x - x) < wall.w / 2 + radius and math.abs(wall.z - z) < wall.d / 2 + radius then
			return true, true
		end
	end
	for i, thing in plan.things or {} do
		if not broken[i] and math.abs(thing.x - x) < thing.w / 2 + radius and math.abs(thing.z - z) < thing.d / 2 + radius and not light(thing.kind) then
			return true, false
		end
	end
	return false, false
end

local function strike(mind: Mind, one: Strike)
	if one.kind == "Peek" or Giant.safe(one.x, one.z, one.radius) then
		table.insert(mind.strikes, one)
	end
end

local function wrap(angle: number): number
	return (angle + math.pi) % (math.pi * 2) - math.pi
end

-- Whom it notices right now, or where it last did. Whoever it is already after keeps its attention.
local function sense(mind: Mind, world: World)
	local best, near = nil, math.huge
	for _, person in world.people do
		local gap = far(mind, person)
		local moving = math.sqrt(person.vx ^ 2 + person.vz ^ 2) > Giant.Peek.still
		if gap < person.loud or (person.open and moving and gap < 80) then
			local score = gap * (if mind.known and mind.known.id == person.id then 0.6 else 1)
			if score < near then
				best, near = person, score
			end
		end
	end
	if best then
		mind.known = { id = best.id, x = best.x, z = best.z, vx = best.vx, vz = best.vz, at = world.now }
		mind.goal = nil
	elseif mind.known and world.now - mind.known.at > 0.45 then -- quiet now: it only knows where that was
		mind.known.vx, mind.known.vz = 0, 0
		if world.now - mind.known.at > 7 or far(mind, mind.known) < 12 then
			mind.known = nil
		end
	end
end

-- Without a sound it searches near somebody, but not exactly there.
local function guess(mind: Mind, world: World): Point
	local goal = mind.goal
	if not goal or far(mind, goal) < 16 then
		local person = if #world.people > 0 then world.people[mind.random:NextInteger(1, #world.people)] else nil
		local turn, off = mind.random:NextNumber(0, math.pi * 2), mind.random:NextNumber(18, 42)
		local bounds = mind.bounds
		goal = {
			x = math.clamp((if person then person.x else (bounds.left + bounds.right) / 2) + math.sin(turn) * off, bounds.left + 12, bounds.right - 12),
			z = math.clamp((if person then person.z else bounds.far / 2) + math.cos(turn) * off, 12, bounds.far - 12),
		}
		mind.goal = goal
	end
	return goal :: Point
end

local function ahead(known: any, seconds: number): Point
	return { x = known.x + known.vx * seconds, z = known.z + known.vz * seconds }
end

-- One step towards something. exact: the foot should come down right on it, if it gets that far.
local function stride(mind: Mind, world: World, to: Point, exact: boolean)
	local now, shape = world.now, mind.shape
	local warn = shape.notice / pace(world) ^ 0.6
	mind.foot = -mind.foot
	local want = math.atan2(to.x - mind.x, to.z - mind.z)
	local base = mind.yaw + math.clamp(wrap(want - mind.yaw), -Giant.Turn, Giant.Turn)
	for try = 0, 14 do -- straight on, or around the capsule
		local yaw = base + math.ceil(try / 2) * math.rad(24) * (if try % 2 == 0 then 1 else -1)
		local rightX, rightZ = math.cos(yaw) * shape.side * mind.foot, -math.sin(yaw) * shape.side * mind.foot
		local x, z = mind.x + math.sin(yaw) * shape.stride, mind.z + math.cos(yaw) * shape.stride
		if exact and try == 0 then
			local goX, goZ = to.x - rightX - mind.x, to.z - rightZ - mind.z
			local long = math.sqrt(goX * goX + goZ * goZ)
			if long <= shape.stride * 1.2 then
				x, z = mind.x + goX, mind.z + goZ
			end
		end
		if far({ x = x, z = z }, CAPSULE) >= shape.berth and Giant.safe(x + rightX, z + rightZ, shape.foot + 1) then
			mind.x, mind.z, mind.yaw = x, z, yaw
			mind.feet[mind.foot] = { x = x + rightX, z = z + rightZ }
			-- The roof comes down with it, mostly on the side people run to.
			local known = mind.known
			for _ = 1, if known then 2 else 1 do
				local turn = mind.random:NextNumber(-1.3, 1.3) + (if known and known.vx ^ 2 + known.vz ^ 2 > 9 then math.atan2(known.vx, known.vz) else mind.random:NextNumber(0, 6.28))
				local off = mind.random:NextNumber(4, 10) + shape.foot
				strike(mind, { kind = "Rubble", x = x + rightX + math.sin(turn) * off, z = z + rightZ + math.cos(turn) * off, radius = 4.5, lands = now + warn + mind.random:NextNumber(0.1, 0.5), hurts = Giant.Hurts.Rubble, why = "Rubble" })
			end
			strike(mind, { kind = "Step", x = x + rightX, z = z + rightZ, radius = shape.foot, lands = now + warn, hurts = math.round(Giant.Hurts.Step * shape.hurt), why = "Stomp", foot = mind.foot })
			break
		end
	end
	mind.nextAt = now + shape.cadence / pace(world)
	mind.landed = now + warn
end

local CELLS = 3 -- the map in three by three parts, to remember where it has been
local function cell(mind: Mind, x: number, z: number): number
	local b = mind.bounds
	local column = math.clamp(math.floor((x - b.left) / (b.right - b.left) * CELLS), 0, CELLS - 1)
	return math.clamp(math.floor(z / b.far * CELLS), 0, CELLS - 1) * CELLS + column + 1
end

-- Whom it can hear from here. Nobody who sneaks or stands still.
local function heard(mind: Mind, world: World): Person?
	local best, near = nil :: Person?, math.huge
	for _, person in world.people do
		local gap = far(mind, person)
		if gap < person.loud and gap < near then
			best, near = person, gap
		end
	end
	return best
end

-- Where to next: to a noise now and then, but not on top of it, and otherwise to a part of the map it has not seen for the longest time.
local function somewhere(mind: Mind, world: World): Point
	local b, random, calm = mind.bounds, mind.random, Giant.Calm
	local clear = mind.shape.berth + 12
	local function fit(x: number, z: number): Point
		x, z = math.clamp(x, b.left + calm.edge + 4, b.right - calm.edge - 4), math.clamp(z, calm.edge + 4, b.far - calm.edge - 4)
		local gap = math.sqrt(x * x + z * z)
		if gap < clear then
			x, z = if gap < 1 then 0 else x / gap * clear, if gap < 1 then clear else z / gap * clear
		end
		return { x = x, z = z }
	end
	local person = heard(mind, world)
	if person and random:NextNumber() < calm.nosy then
		local away = math.atan2(mind.x - person.x, mind.z - person.z)
		local off = 34 + mind.shape.foot
		return fit(person.x + math.sin(away) * off, person.z + math.cos(away) * off)
	end
	local here, best, bestScore = cell(mind, mind.x, mind.z), 1, -math.huge
	for i = 1, CELLS * CELLS do
		local score = math.min(world.now - (mind.been[i] or -400), 400) + random:NextNumber(0, 40)
		if i ~= here and score > bestScore then
			best, bestScore = i, score
		end
	end
	local column, row = (best - 1) % CELLS, (best - 1) // CELLS
	return fit(b.left + (b.right - b.left) * (column + random:NextNumber(0.2, 0.8)) / CELLS, b.far * (row + random:NextNumber(0.2, 0.8)) / CELLS)
end

-- One beat of its walk between two visits, under the open sky.
local function amble(mind: Mind, world: World)
	local now, shape, calm, b = world.now, mind.shape, Giant.Calm, mind.bounds
	if now < mind.nextAt then
		return
	end
	mind.been[cell(mind, mind.x, mind.z)] = now
	local function stop(seconds: number)
		mind.walk, mind.beats = nil, 0
		local person = heard(mind, world)
		local want = if person then math.atan2(person.x - mind.x, person.z - mind.z) else mind.yaw + mind.random:NextNumber(-0.6, 0.6)
		mind.yaw += math.clamp(wrap(want - mind.yaw), -calm.turn, calm.turn)
		mind.nextAt = now + seconds
	end
	local goal: Point = mind.walk or somewhere(mind, world)
	for _ = 1, if mind.walk then 0 else 5 do -- somewhere else, and not where it stands already
		if far(mind, goal) < shape.stride * 2 then
			goal = somewhere(mind, world)
		end
	end
	mind.walk = goal
	if far(mind, goal) < shape.stride or mind.beats >= calm.beats then
		stop(mind.random:NextNumber(calm.pause[1], calm.pause[2]))
		return
	end
	local function beyond(x: number, z: number): number -- how far outside the map
		return math.max(0, b.left + calm.edge - x, x - b.right + calm.edge, calm.edge - z, z - b.far + calm.edge)
	end
	local foot = -mind.foot
	local base = mind.yaw + math.clamp(wrap(math.atan2(goal.x - mind.x, goal.z - mind.z) - mind.yaw), -calm.turn, calm.turn)
	local function try(turns: number, wreck: boolean): boolean
		for i = 0, turns do
			local yaw = base + math.ceil(i / 2) * math.rad(22) * (if i % 2 == 0 then 1 else -1)
			for _, share in { 1, 0.75, 1.25, 0.5 } do
				local long = shape.stride * calm.stride * share
				local x, z = mind.x + math.sin(yaw) * long, mind.z + math.cos(yaw) * long
				local fx, fz = x + math.cos(yaw) * shape.side * foot, z - math.sin(yaw) * shape.side * foot
				local ok = far({ x = x, z = z }, CAPSULE) >= shape.berth + 1 and math.sqrt(fx * fx + fz * fz) >= calm.keep + shape.foot + 1
				local out = beyond(x, z)
				ok = ok and (out == 0 or out < beyond(mind.x, mind.z) - 1)
				for _, other in if ok then world.others or {} else {} do
					local gap = far({ x = x, z = z }, other)
					ok = ok and (gap > shape.side * 4 + 14 or gap > far(mind, other))
				end
				for _, person in if ok then world.people else {} do
					ok = ok and far({ x = fx, z = fz }, person) > shape.foot + calm.room
				end
				if ok and world.blocked then -- no house, unless it is stuck between them: somebody may have run inside
					local stands, house = world.blocked(fx, fz, shape.foot)
					ok = not stands or (wreck and (not house or mind.stuck >= 2))
				end
				if ok then
					mind.x, mind.z, mind.yaw, mind.foot = x, z, yaw, foot
					mind.feet[foot] = { x = fx, z = fz }
					strike(mind, { kind = "Step", x = fx, z = fz, radius = shape.foot, lands = now + calm.notice, hurts = math.round(Giant.Hurts.Step * shape.hurt * calm.hurts), why = "Stomp", foot = foot, swing = calm.swing })
					mind.landed = now + calm.notice
					mind.nextAt = now + calm.cadence * shape.cadence / Giant.Cadence
					mind.beats += 1
					mind.stuck = 0
					return true
				end
			end
		end
		return false
	end
	if try(6, false) then
		return
	elseif now >= mind.wreckAt and try(6, true) then -- no way around it
		mind.wreckAt = now + calm.wreck
	elseif not try(15, mind.stuck >= 2) then -- it looks for another way
		mind.stuck += 1
		stop(1)
	end
end

-- The specials. Each one says how long it takes. nil: not from here.
local tricks: { [string]: (Mind, World, any, boolean?) -> number? } = {}

function tricks.Sweep(mind, world, known)
	local to = ahead(known, 0.7)
	local gap = far(mind, to)
	if gap < Giant.Tail.inner + 2 or gap > Giant.Tail.outer - 4 then
		return nil
	end
	local warn = Giant.Tail.warn / pace(world) ^ 0.5
	strike(mind, {
		kind = "Sweep", x = mind.x, z = mind.z, radius = 0, lands = world.now + warn, hurts = Giant.Hurts.Sweep, why = "Club",
		mid = math.atan2(to.x - mind.x, to.z - mind.z), half = Giant.Tail.half, inner = Giant.Tail.inner, way = if mind.random:NextNumber() < 0.5 then 1 else -1, lasts = Giant.Tail.lasts,
	})
	return warn + Giant.Tail.lasts + 0.7
end

function tricks.Beam(mind, world, known, again)
	local gap = far(mind, known)
	if gap < 18 or gap > 90 or mind.visits < 2 and world.depth < 2 then
		return nil
	end
	local beam = Giant.Beam
	local warn = beam.warn / pace(world) ^ 0.5
	local to = ahead(known, warn + 0.5)
	local turn = math.atan2(to.x - mind.x, to.z - mind.z)
	for _, off in if again then { 1.57, 1.1, -1.1 } else { mind.random:NextNumber(-0.5, 0.5), 0.9, -0.9, 1.57 } do -- from its feet through them and on, or across
		local dx, dz = math.sin(turn + off), math.cos(turn + off)
		local from, stop = -beam.long * 0.4, beam.long * 0.6
		local ok = true
		for t = from, stop, 4 do
			ok = ok and Giant.safe(to.x + dx * t, to.z + dz * t, beam.radius + 2)
		end
		if ok then
			table.insert(mind.strikes, {
				kind = "Beam", x = to.x + dx * from, z = to.z + dz * from, toX = to.x + dx * stop, toZ = to.z + dz * stop, radius = beam.radius,
				lands = world.now + warn, hurts = Giant.Hurts.Beam, why = "Beam", lasts = beam.long / beam.pace,
			})
			mind.again = if again then nil elseif world.depth >= 2 or world.rage or mind.visits >= 3 then world.now + 0.8 else nil -- and once more, across
			return warn + beam.long / beam.pace + (if mind.again then 1.4 else 0.6)
		end
	end
	return nil
end

function tricks.Peek(mind, world, known)
	local peek = Giant.Peek
	local turn = if known then math.atan2(known.x - mind.x, known.z - mind.z) else mind.yaw
	local x, z = mind.x + math.sin(turn) * mind.shape.away, mind.z + math.cos(turn) * mind.shape.away
	if not Giant.safe(x, z, 16) or x < mind.bounds.left or x > mind.bounds.right or z < 8 or z > mind.bounds.far or (known and far(known, { x = x, z = z }) > peek.near) then
		return nil
	end
	mind.yaw = turn
	local arrives = world.now + peek.warn
	strike(mind, { kind = "Peek", x = x, z = z, radius = 12, lands = arrives, hurts = 0, why = "", lasts = peek.lasts })
	mind.look = { x = x, z = z, from = arrives + peek.grace, stop = arrives + peek.lasts, bites = if world.depth >= 3 or world.rage then 2 else 1, moved = {} }
	return peek.warn + peek.lasts + 0.6
end

-- For those with hands: one fist after the other, on the way somebody is going. Turning round helps, and so does standing still.
function tricks.Pound(mind, world, known)
	local size = mind.shape.size
	local gap = far(mind, known)
	if gap > 26 + 26 * size then
		return nil
	end
	local warn = 1.3 / pace(world) ^ 0.5
	mind.yaw = math.atan2(known.x - mind.x, known.z - mind.z)
	for i = 0, 2 do
		local to = ahead(known, (warn + i * 0.7) * mind.random:NextNumber(0.75, 1.05))
		strike(mind, { kind = "Bite", x = to.x, z = to.z, radius = mind.shape.jaw, lands = world.now + warn + i * 0.7, hurts = math.round(Giant.Hurts.Step * mind.shape.hurt), why = "Stomp" })
	end
	return warn + 2.2
end

function tricks.Roar(mind, world, _)
	for _, person in world.people do
		if far(mind, person) < 95 then
			local side = mind.random:NextNumber(0, math.pi * 2)
			for i = 0, 2 do
				local at = if i == 0 then ahead(person, 0.6) else { x = person.x + math.sin(side + i * 2.4) * mind.random:NextNumber(9, 17), z = person.z + math.cos(side + i * 2.4) * mind.random:NextNumber(9, 17) }
				strike(mind, { kind = "Rubble", x = at.x, z = at.z, radius = 5, lands = world.now + 0.5 + Giant.Rubble + i * 0.35, hurts = Giant.Hurts.Rubble, why = "Rubble" })
			end
		end
	end
	return 2.6
end
Giant.Tricks = { "Sweep", "Peek", "Beam", "Roar" }

-- While its head is inside: whoever moves gets bitten.
local function watch(mind: Mind, world: World)
	local look = mind.look
	if not look or world.now < look.from then
		return
	elseif world.now > look.stop - Giant.Peek.bite or look.bites <= 0 then
		mind.look = nil
		return
	end
	for _, person in world.people do
		local moving = math.sqrt(person.vx ^ 2 + person.vz ^ 2) > Giant.Peek.still
		look.moved[person.id] = if moving and far(person, look) < Giant.Peek.near then (look.moved[person.id] or 0) + 1 else 0
		if look.moved[person.id] >= 3 then -- not for a single twitch
			local to = ahead(person, 0.45)
			strike(mind, { kind = "Bite", x = to.x, z = to.z, radius = mind.shape.jaw, lands = world.now + Giant.Peek.bite, hurts = math.round(Giant.Hurts.Bite * mind.shape.hurt), why = "Bitten" })
			look.bites -= 1
			look.from, look.moved = world.now + Giant.Peek.bite + 0.7, {}
			return
		end
	end
end

-- Where it comes in: from a side that is a few steps away from somebody, never past the capsule and never the same side twice in a row.
local function enter(mind: Mind, world: World)
	local bounds, best, bestScore = mind.bounds, nil :: Point?, math.huge
	local person = if #world.people > 0 then world.people[mind.random:NextInteger(1, #world.people)] else { x = 0, z = bounds.far / 2 }
	local last, came = mind.side, nil :: number?
	for _ = 1, if mind.shape.open then 0 else 12 do
		local side, along = if last then (last - 1 + mind.random:NextInteger(1, 2)) % 3 + 1 else mind.random:NextInteger(1, 3), mind.random:NextNumber(0.25, 0.95)
		local at = if side == 1 then { x = bounds.left - 24, z = bounds.far * along } elseif side == 2 then { x = bounds.right + 24, z = bounds.far * along } else { x = bounds.left + (bounds.right - bounds.left) * along, z = bounds.far + 24 }
		local score = math.abs(far(at, person) - 95) + mind.random:NextNumber(0, 25)
		if score < bestScore then
			best, bestScore, came = at, score, side
		end
	end
	mind.side = came
	local at = best or { x = mind.x, z = mind.z } -- under the open sky everybody sees where it is
	mind.x, mind.z, mind.yaw = at.x, at.z, math.atan2(person.x - at.x, person.z - at.z)
	mind.visits += 1
	mind.tricks, mind.paces, mind.last = math.min(1 + mind.visits, 1 + math.min(world.depth, 3)) + (if world.rage then 1 else 0), 3, nil
	mind.known, mind.goal, mind.look, mind.again, mind.walk = nil, nil, nil, nil, nil
	for _, foot in if mind.shape.open then {} else { -1, 1 } do
		mind.feet[foot] = { x = at.x + math.cos(mind.yaw) * mind.shape.side * foot, z = at.z - math.sin(mind.yaw) * mind.shape.side * foot }
	end
	mind.gone = world.now + Giant.Long + math.max(0, far(at, person) - 95) / 20
	mind.nextAt = world.now
	become(mind, world.now, "March")
end

local function outside(mind: Mind): boolean
	return mind.x < mind.bounds.left - 14 or mind.x > mind.bounds.right + 14 or mind.z > mind.bounds.far + 14
end

-- From now on there is peace for a while.
local function rest(mind: Mind, world: World)
	become(mind, world.now, "Away")
	mind.until_ = world.now + (Giant.Rest - 2 * math.clamp(world.depth - 1, 0, 3)) * (if world.rage then 0.65 else 1) * mind.random:NextNumber(0.8, 1.2) * (if mind.shape.open then Giant.Calm.rest else 1)
end

local function leave(mind: Mind, world: World)
	local now, bounds = world.now, mind.bounds
	if mind.shape.open then -- it stays, and goes for a walk as soon as both feet are down
		mind.goal, mind.known, mind.look, mind.walk, mind.beats = nil, nil, nil, nil, 0
		mind.nextAt = math.max(now, mind.landed or 0) + 1
		rest(mind, world)
		return
	end
	local ways = { { x = bounds.left - 40, z = math.max(mind.z, 40) }, { x = bounds.right + 40, z = math.max(mind.z, 40) }, { x = mind.x, z = bounds.far + 40 } }
	table.sort(ways, function(a, b)
		return far(a, mind) < far(b, mind)
	end)
	mind.goal, mind.known, mind.look = ways[1], nil, nil
	become(mind, now, "Leave")
end

-- Call about 10 times a second. What it does next is in mind.strikes, for the caller to take out.
-- Something hit its feet. It loses its step for a moment, never an attack that has already been announced. Not again for a while.
Giant.Flinch = 6
function Giant.flinch(mind: Mind, now: number, x: number, z: number, radius: number, seconds: number): boolean
	if (mind.mode == "Away" and not mind.shape.open) or now < (mind.flinchAt or 0) then
		return false
	end
	local near = far(mind, { x = x, z = z }) <= radius + mind.shape.side
	for _, foot in mind.feet do
		near = near or far(foot, { x = x, z = z }) <= radius + mind.shape.foot
	end
	if near then
		mind.flinchAt = now + seconds + Giant.Flinch
		mind.still = if mind.mode == "Trick" then 0 else now + seconds
	end
	return near
end

function Giant.step(mind: Mind, world: World)
	local now = world.now
	if now < (mind.still or 0) then
		return
	end
	if mind.mode == "Away" then
		if now >= mind.until_ and #world.people > 0 and now >= (mind.landed or 0) then
			enter(mind, world)
		elseif mind.shape.open then
			amble(mind, world)
		end
		return
	end
	if mind.mode ~= "Leave" then
		sense(mind, world)
	end
	if mind.mode == "Trick" then
		watch(mind, world)
		if mind.again and now >= mind.again and mind.known then
			tricks.Beam(mind, world, mind.known, true)
			mind.again = nil
		end
		if now < mind.until_ then
			return
		end
		mind.look = nil
		if mind.tricks <= 0 or now > mind.gone or #world.people == 0 then
			leave(mind, world)
			return
		end
		become(mind, now, "March")
		mind.paces = mind.random:NextInteger(2, 4)
		mind.nextAt = now
	end
	if now < mind.nextAt then
		return
	elseif mind.mode == "Leave" then
		if outside(mind) then
			rest(mind, world)
			return
		end
		stride(mind, world, mind.goal :: Point, false)
		return
	end

	local known = mind.known
	if mind.paces <= 0 and not outside(mind) then
		if now < (mind.landed or 0) + 0.15 then -- both feet on the ground first
			return
		end
		local order = table.clone(mind.shape.tricks)
		mind.random:Shuffle(order)
		for _, id in order do
			local takes = if id ~= mind.last and (known or id == "Peek") then tricks[id](mind, world, known) else nil
			if takes then
				mind.last, mind.trick = id, id
				mind.tricks -= 1
				become(mind, now, "Trick")
				mind.until_ = now + takes
				return
			end
		end
		if known and far(mind, known) < mind.shape.stride and mind.gone >= now then -- they are right under it: on past them, to where it can turn round
			local goal = { x = mind.x + math.sin(mind.yaw) * 60, z = mind.z + math.cos(mind.yaw) * 60 }
			stride(mind, world, goal, false)
			return
		end
	end
	if now > mind.gone or #world.people == 0 then
		leave(mind, world)
		return
	end
	mind.paces -= 1
	if known then
		stride(mind, world, ahead(known, mind.shape.notice * mind.random:NextNumber(0.6, 1)), true)
	else
		stride(mind, world, guess(mind, world), false)
	end
end

-- How wide a closing ring still is, and how big a snowball has become. t: 0 to 1.
function Giant.ring(radius: number, t: number): number
	return radius + (1 - radius) * math.clamp(t, 0, 1)
end
function Giant.snow(radius: number, t: number): number
	return 1.5 + (radius - 1.5) * math.clamp(t, 0, 1)
end

-- Is this spot hit by a strike right now? before: the last time somebody asked. high: how far their feet are off the ground.
function Giant.hits(one: Strike, x: number, z: number, high: number, before: number, now: number): boolean
	if not Giant.safe(x, z, 0) then
		return false
	elseif one.kind == "Sweep" then
		local dx, dz = x - one.x, z - one.z
		local gap = math.sqrt(dx * dx + dz * dz)
		if gap < (one.inner :: number) or gap > Giant.Tail.outer or high > Giant.Tail.hop then
			return false
		end
		local half, way = one.half :: number, one.way :: number
		local at = wrap(math.atan2(dx, dz) - (one.mid :: number)) * way -- from -half to half as it passes
		local function swept(t: number): number
			return -half + 2 * half * math.clamp((t - one.lands) / (one.lasts :: number), 0, 1)
		end
		return at >= swept(before) - 0.06 and at <= swept(now) + 0.06 and math.abs(at) <= half
	elseif one.kind == "Ring" then -- a wave that runs outwards, and passes under everybody in the air
		local gap = math.sqrt((x - one.x) ^ 2 + (z - one.z) ^ 2)
		local function front(t: number): number
			return one.radius * math.clamp((t - one.lands) / (one.lasts :: number), 0, 1)
		end
		return high < 1.6 and gap <= front(now) + 0.8 and gap >= front(before) - 0.8
	elseif one.kind == "Cage" then -- and one that closes
		local gap = math.sqrt((x - one.x) ^ 2 + (z - one.z) ^ 2)
		local function front(t: number): number
			return Giant.ring(one.radius, (t - one.lands) / (one.lasts :: number))
		end
		return gap <= front(before) + 1 and gap >= front(now) - 1 and math.abs(wrap(math.atan2(x - one.x, z - one.z) - (one.gap :: number))) > (one.half :: number)
	elseif one.kind == "Snowball" then
		local t = math.clamp((now - one.lands) / (one.lasts :: number), 0, 1)
		local px, pz = one.x + ((one.toX :: number) - one.x) * t, one.z + ((one.toZ :: number) - one.z) * t
		local size = Giant.snow(one.radius, t)
		return (x - px) ^ 2 + (z - pz) ^ 2 <= size ^ 2 and high < size * 2
	elseif one.kind == "Zap" or one.kind == "Wrap" or one.kind == "Gulp" then -- the whole line at once
		local dx, dz = (one.toX :: number) - one.x, (one.toZ :: number) - one.z
		local t = math.clamp(((x - one.x) * dx + (z - one.z) * dz) / math.max(dx * dx + dz * dz, 0.1), 0, 1)
		return (x - one.x - dx * t) ^ 2 + (z - one.z - dz * t) ^ 2 <= one.radius ^ 2
	elseif one.kind == "Blaze" and one.w and one.d then -- burning furniture, a little wider than it is
		return math.abs(x - one.x) <= one.w / 2 + one.radius and math.abs(z - one.z) <= one.d / 2 + one.radius and high < 9
	elseif one.kind == "Lava" and high > 1.1 then -- jumped, or standing on something
		return false
	elseif one.kind == "Burst" and high > 2.4 then -- from up there it cannot reach you
		return false
	elseif one.kind == "Star" and high > 5 then
		return false
	elseif one.kind == "Beam" or one.kind == "Bone" or one.kind == "Bats" or one.kind == "Star" or one.kind == "Breath" or one.kind == "Roll" then
		local t = math.clamp((now - one.lands) / (one.lasts :: number), 0, 1)
		local px, pz = one.x + ((one.toX :: number) - one.x) * t, one.z + ((one.toZ :: number) - one.z) * t
		return (x - px) ^ 2 + (z - pz) ^ 2 <= one.radius ^ 2
	end
	return (x - one.x) ^ 2 + (z - one.z) ^ 2 <= one.radius ^ 2 and high < 14
end

return Giant
