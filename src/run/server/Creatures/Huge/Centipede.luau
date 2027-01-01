--!strict
-- The giant centipede. It is a hundred studs long, wears a different shoe on every foot, and is always late. Its head runs on ahead and
-- everything behind it follows exactly the same way, over furniture, up a wall, across a roof and down again. So its body is a wall that
-- moves: wherever the red rings light up, all of it comes through, and it takes eight seconds until the last shoe is past.
-- Now and then it stops to catch its breath, and rather in a circle around somebody. Then it is a real wall, its feet tap, and three
-- of its shoes have loose laces. That is the way to beat it: tie three of them, in one rest or in several. It wants to run on, trips over
-- itself and lies there in a knot, and what it had in its shoes falls out. A house it runs over a second time comes down.
-- In a building it comes in through one outer wall, rests somewhere in the middle and leaves through another one.
-- Pure rules in map space, see HugeHands.Centipede. Modes: Away, Run, Rest, Trip, Knot.
local Common = require(script.Parent.Common)
local Huge = require(game:GetService("ReplicatedStorage").Run.Huge)

local Centipede = {}
local LONG = Huge.Long

Centipede.Far = 50 -- no part of it comes closer to the capsule than this
Centipede.Speed, Centipede.Fastest = 14, 18 -- of its head, in studs a second
Centipede.Warn = 1.9 -- seconds a ring is there before its head is
Centipede.Radius = 6.5
Centipede.Hurts = { March = 20, Tap = 22, Flop = 30, Lean = 30, Crash = 34 }
Centipede.Runs = { 13, 20 } -- seconds between two rests
Centipede.Rest = 14
Centipede.Wiggle = 1.9 -- seconds of warning before all of it moves on
Centipede.Tap = { every = 2.7, warn = 1.7, radius = 5 }
Centipede.Coil = 20 -- how far from somebody it lies around them
Centipede.Shoe = 7 -- how far from its middle a lace is
Centipede.Wall = 9 -- it climbs what is higher than this, and tramples the rest
Centipede.Away = { 7, 12 }
local STEP, OUT, MARGIN = 6, 150, 16

export type Spot = { x: number, z: number, h: number, s: number } -- h: how high it runs there. s: how far along its way
type Stop = { x: number, z: number, rest: boolean? }
export type Lace = { seg: number, side: number, tied: boolean }
export type Mind = {
	x: number, z: number, yaw: number, mode: string, since: number, until_: number, strikes: { any }, takes: { any }, random: any, field: Common.Field, been: { [number]: number },
	trail: { Spot }, s: number, goAt: number, speed: number, way: number, queue: { Stop }, halt: boolean, goal: Common.Point?, goalAt: number, restAt: number, live: { any }, laces: { Lace }, ties: number, trips: number,
	tapAt: number, tapped: number, over: { [number]: number }, falls: { any }, at: number, flinchAt: number, last: number, laid: number, leaves: boolean,
}

-- Fields that are times, for HugeService.Open.
Centipede.Clocks = { "restAt", "goalAt" }

local function behind(seg: number): number -- how far this piece is behind its nose
	return LONG.first + (seg - 1) * LONG.gap
end
Centipede.Length = behind(LONG.pieces) + LONG.gap

-- Where on its way something is that far along, and which way it looks there.
function Centipede.on(mind: Mind, s: number): (number, number, number, number)
	local trail = mind.trail
	for i = #trail, 2, -1 do
		local a, b = trail[i - 1], trail[i]
		if s >= a.s or i == 2 then
			local t = if b.s > a.s then math.clamp((s - a.s) / (b.s - a.s), 0, 1) else 1
			local from, to = a, b
			for j = i, 2, -1 do -- straight up a wall it looks the way it came
				from, to = trail[j - 1], trail[j]
				if from.x ~= to.x or from.z ~= to.z then
					break
				end
			end
			return a.x + (b.x - a.x) * t, a.z + (b.z - a.z) * t, a.h + (b.h - a.h) * t, math.atan2(to.x - from.x, to.z - from.z)
		end
	end
	local only = trail[1]
	return only.x, only.z, only.h, mind.way
end

function Centipede.piece(mind: Mind, seg: number): (number, number, number, number)
	return Centipede.on(mind, mind.s - behind(seg))
end

-- Beside which spot somebody kneels to tie this one.
function Centipede.shoe(mind: Mind, seg: number, side: number): Common.Point
	local x, z, _, yaw = Centipede.piece(mind, seg)
	return { x = x + math.cos(yaw) * side * Centipede.Shoe, z = z - math.sin(yaw) * side * Centipede.Shoe }
end

-- Where it comes over the edge of the map: outside, and the first spot inside.
local function edges(field: Common.Field): { { from: Common.Point, to: Common.Point, x: number, z: number } }
	local list = {}
	local function add(x: number, z: number, outX: number, outZ: number)
		local to = { x = x - outX * 24, z = z - outZ * 24 }
		if math.sqrt(to.x ^ 2 + to.z ^ 2) > Centipede.Far + 20 then
			table.insert(list, { from = { x = x + outX * OUT, z = z + outZ * OUT }, to = to, x = to.x, z = to.z })
		end
	end
	for z = 50, field.far - 40, 30 do
		add(field.left, z, -1, 0)
		add(field.right, z, 1, 0)
	end
	for x = field.left + 40, field.right - 40, 30 do
		add(x, field.far, 0, 1)
	end
	return list
end

local function enter(mind: Mind, edge: any)
	local from, to = edge.from, edge.to
	mind.trail = { { x = from.x, z = from.z, h = 0, s = 0 } }
	mind.queue = { { x = to.x, z = to.z } }
	mind.x, mind.z, mind.s = from.x, from.z, 0
	mind.way = math.atan2(to.x - from.x, to.z - from.z)
	mind.yaw = mind.way
end

function Centipede.new(field: Common.Field, seed: number, wait: number): Mind
	local random = Random.new(seed * 23 + 7)
	local mind: Mind = {
		x = 0, z = field.far + 60, yaw = 0, mode = "Away", since = 0, until_ = wait, strikes = {}, takes = {}, random = random, field = field, been = {},
		trail = { { x = 0, z = field.far + 60, h = 0, s = 0 } }, s = 0, goAt = 0, speed = Centipede.Speed, way = math.pi, queue = {}, halt = false, goal = nil, goalAt = 0, restAt = 0, live = {}, laces = {}, ties = 0, trips = 0,
		tapAt = 0, tapped = 0, over = {}, falls = {}, at = 0, flinchAt = 0, last = 0, laid = 0, leaves = false,
	}
	if field.open then
		local list = edges(field)
		enter(mind, list[random:NextInteger(1, #list)])
	end
	return mind
end

-- It comes in the middle of a contract: not where somebody stands.
function Centipede.apart(mind: Mind, crew: { Common.Point })
	local edge: any = if mind.field.open then Common.lonely(edges(mind.field) :: any, crew) else nil
	if edge then
		enter(mind, edge)
	end
end

local function become(mind: Mind, now: number, mode: string)
	mind.mode, mind.since = mode, now
end

-- How high it has to get here: a house, a big rock, or itself. Everything lower is trampled.
local function top(mind: Mind, world: Common.World, x: number, z: number): (number, number?)
	local field, high, home = mind.field, 0, nil :: number?
	if not field.open or not Common.inside(field, x, z, 0) then
		return 0, nil
	end
	local broken = world.broken or {}
	for i, thing in field.plan.things or {} do
		if thing.h >= Centipede.Wall and math.max(thing.w, thing.d) >= 9 and not broken[i] and math.abs(x - thing.x) < thing.w / 2 + 3 and math.abs(z - thing.z) < thing.d / 2 + 3 then
			high = math.max(high, math.min(thing.h, LONG.climb))
		end
	end
	for i, one in field.plan.homes or {} do
		if Common.far(one, { x = x, z = z }) < LONG.home and (not world.stands or world.stands(i)) then
			home, high = i, math.max(high, LONG.roof)
		end
	end
	for _, spot in mind.trail do -- it climbs over its own tail without noticing
		if spot.h < 2 and mind.trail[#mind.trail].s - spot.s > 30 and Common.far(spot, { x = x, z = z }) < 6 then
			high = math.max(high, LONG.high)
		end
	end
	return high, home
end

local function within(field: Common.Field, x: number, z: number): boolean -- on the land, or in a room of the building
	if field.open then
		return Common.inside(field, x, z, 0)
	end
	for _, room in field.rooms do
		local box = room.box
		if math.abs(x - box.x) <= box.w / 2 and math.abs(z - box.z) <= box.d / 2 then
			return true
		end
	end
	return false
end

-- A ring that is there for as long as some of it passes.
local function march(mind: Mind, now: number, spot: Spot, lands: number)
	if spot.h >= Centipede.Wall - 1 or (not mind.field.open and spot.s < OUT - 2) or not within(mind.field, spot.x, spot.z) or not Common.clear(spot.x, spot.z, Centipede.Radius) then
		return
	end
	local strike = {
		kind = "March", x = spot.x, z = spot.z, radius = Centipede.Radius, lands = lands, lasts = math.max(0.5, math.max(now, mind.goAt) + (spot.s + Centipede.Length - mind.s) / mind.speed - lands),
		hurts = Centipede.Hurts.March, why = "Marched", power = if mind.field.open then 3 else 4, gone = false,
	}
	table.insert(mind.strikes, strike)
	table.insert(mind.live, strike)
end

local function lay(mind: Mind, x: number, z: number, h: number): Spot
	local from = mind.trail[#mind.trail]
	local spot = { x = x, z = z, h = h, s = from.s + math.sqrt((x - from.x) ^ 2 + (z - from.z) ^ 2 + (h - from.h) ^ 2) }
	table.insert(mind.trail, spot)
	mind.laid += 1
	return spot
end

-- The next six studs of its way.
local function extend(mind: Mind, world: Common.World, x: number, z: number)
	local now, from = world.now, mind.trail[#mind.trail]
	local h, home = top(mind, world, x, z)
	if h > from.h + 1 then
		lay(mind, from.x, from.z, h) -- up the wall first
	elseif h < from.h - 1 then
		lay(mind, x, z, from.h)
	end
	local spot = lay(mind, x, z, h)
	local lands = math.max(now, mind.goAt) + (spot.s - mind.s) / mind.speed
	march(mind, now, spot, lands)
	if home and world.stands and mind.last ~= home then -- once it holds, twice is too much
		mind.over[home] = (mind.over[home] or 0) + 1
		local at, up = mind.field.plan.homes[home], 0
		for i in mind.field.plan.homes do
			up += if world.stands(i) then 1 else 0
		end
		if mind.over[home] >= 2 and up > 1 and Common.clear(at.x, at.z, 20) and not Common.crowd(world, at.x, at.z, 16) and #mind.falls == 0 then
			table.insert(mind.falls, { at = lands + 1, meal = { x = at.x, z = at.z, house = home, kind = at.kind or "House" } })
			table.insert(mind.strikes, { kind = "Crash", x = at.x, z = at.z, radius = 14, lands = lands + 1, hurts = Centipede.Hurts.Crash, why = "MarchHouse" })
		end
	end
	mind.last = home or 0
end

-- The house is gone, and whatever lay on its roof comes down with it, in one piece.
local function sink(mind: Mind, home: Common.Point)
	local first, on = 1, false
	for i, spot in mind.trail do
		if spot.h < 1 then
			first, on = i + 1, false
		elseif on or Common.far(spot, home) < LONG.home then
			on = true
			for j = first, i do
				mind.trail[j].h = 0
			end
		end
	end
end

-- A circle around somebody, if there is room for it.
local function coil(mind: Mind, world: Common.World): boolean
	local front, best, near = mind.trail[#mind.trail], nil :: Common.Person?, 60
	for _, person in world.people do
		local gap = Common.far(person, front)
		if not person.safe and person.z < 380 and gap < near and gap > Centipede.Coil then
			best, near = person, gap
		end
	end
	if not best then
		return false
	end
	local start = math.atan2(front.x - best.x, front.z - best.z)
	local turn = if Common.wrap(mind.way - start - math.pi) > 0 then -1 else 1
	local list: { Stop } = {}
	for i = 0, 12 do
		local way = start + turn * i * math.rad(24)
		local x, z = best.x + math.sin(way) * Centipede.Coil, best.z + math.cos(way) * Centipede.Coil
		if not Common.inside(mind.field, x, z, 8) or math.sqrt(x * x + z * z) < Centipede.Far then
			if i < 5 then
				return false
			end
			break
		end
		table.insert(list, { x = x, z = z })
	end
	list[#list].rest = true
	mind.queue = list
	return true
end

-- Where to next: after somebody it hears, over a house, or to a part of the map where it has not been.
local function wander(mind: Mind, world: Common.World): Common.Point
	local front, now = mind.trail[#mind.trail], world.now
	local goal = mind.goal
	if not goal or now >= mind.goalAt or Common.far(goal, front) < 12 then
		local homes, heard = mind.field.plan.homes or {}, Common.hear(world, front, now - 2)
		local roll = mind.random:NextNumber()
		if heard and roll < 0.55 then
			goal = heard
		elseif #homes > 0 and roll > 0.75 then
			local home = homes[mind.random:NextInteger(1, #homes)]
			goal = { x = home.x, z = home.z }
		else
			goal = Common.somewhere(mind.field, mind.been, now, mind.random, front, Centipede.Far + 6, MARGIN + 6)
		end
		mind.goal, mind.goalAt = goal, now + 11
	end
	return goal :: Common.Point
end

-- It would rather rest in company, and runs a bit further for it.
local function seek(mind: Mind, world: Common.World): boolean
	local front, best, near = mind.trail[#mind.trail], nil :: Common.Person?, 240
	for _, person in world.people do
		if not person.safe and person.z < 380 and Common.far(person, front) < near and math.sqrt(person.x ^ 2 + person.z ^ 2) > Centipede.Far then
			best, near = person, Common.far(person, front)
		end
	end
	if not best or near < 55 then
		return false
	end
	local goal = { x = best.x, z = best.z }
	mind.goal, mind.goalAt = goal, world.now + 3
	return true
end

local function plan(mind: Mind, world: Common.World)
	local ahead = mind.speed * Centipede.Warn + STEP
	while not mind.halt and mind.trail[#mind.trail].s < mind.s + ahead do
		local front, stop = mind.trail[#mind.trail], mind.queue[1]
		if stop then
			local gap = Common.far(front, stop)
			if gap <= STEP then
				extend(mind, world, stop.x, stop.z)
				table.remove(mind.queue, 1)
				mind.halt = stop.rest == true or (mind.leaves and #mind.queue == 0)
			else
				extend(mind, world, front.x + (stop.x - front.x) / gap * STEP, front.z + (stop.z - front.z) / gap * STEP)
			end
			mind.way = math.atan2(stop.x - front.x, stop.z - front.z)
		elseif world.now >= mind.restAt and not (world.now < mind.restAt + 12 and seek(mind, world)) then
			if coil(mind, world) then
				mind.restAt = math.huge
			elseif front.h < 1 then
				mind.halt = true
			else -- not on a roof
				mind.restAt = world.now + 0.5
			end
		else
			local goal = wander(mind, world)
			local want = math.atan2(goal.x - front.x, goal.z - front.z)
			local yaw = mind.way + math.clamp(Common.wrap(want - mind.way), -0.42, 0.42)
			local x, z, way = Common.go(mind.field, front, yaw, yaw, STEP, Centipede.Far, MARGIN)
			if x == front.x and z == front.z then
				mind.halt = true
				return
			end
			mind.way = way
			extend(mind, world, x, z)
		end
	end
end

-- All of it stops where it is, and three shoes are open.
local function rest(mind: Mind, world: Common.World)
	local now, list = world.now, {}
	become(mind, now, "Rest")
	mind.until_, mind.tapAt, mind.tapped = now + Centipede.Rest, now + 1.5, 0
	for _, strike in mind.live do
		strike.gone = true
	end
	table.clear(mind.live)
	for seg = 1, LONG.pieces do
		local _, _, h = Centipede.piece(mind, seg)
		for _, side in if h < 2 then { 1, -1 } else {} do
			local at = Centipede.shoe(mind, seg, side)
			if Common.inside(mind.field, at.x, at.z, 2) and Common.stand(mind.field, at.x, at.z) then
				local near = 90
				for _, person in world.people do
					near = math.min(near, if person.safe then 90 else Common.far(person, at))
				end
				table.insert(list, { seg = seg, side = side, near = near + mind.random:NextNumber(0, 6) })
			end
		end
	end
	table.sort(list, function(a, b)
		return a.near < b.near
	end)
	mind.laces = {}
	for _, one in list do -- where somebody can get at them, and not side by side
		local ok = #mind.laces < LONG.need
		for _, other in mind.laces do
			ok = ok and math.abs(other.seg - one.seg) >= 2
		end
		if ok then
			table.insert(mind.laces, { seg = one.seg, side = one.side, tied = false })
		end
	end
end

-- Up again: wherever it lies, all of it moves at once.
local function onward(mind: Mind, world: Common.World)
	local now = world.now
	become(mind, now, "Run")
	mind.laces, mind.halt, mind.goal = {}, false, nil
	mind.goAt = now + Centipede.Wiggle
	mind.restAt = mind.goAt + mind.random:NextNumber(Centipede.Runs[1], Centipede.Runs[2])
	local before = -math.huge
	for _, spot in mind.trail do
		if spot.s > mind.s - Centipede.Length and spot.s - before >= STEP - 0.5 then
			before = spot.s
			march(mind, now, spot, mind.goAt)
		end
	end
end

local function trip(mind: Mind, now: number)
	become(mind, now, "Trip")
	mind.until_ = now + LONG.trip
	mind.trips += 1
	mind.ties, mind.laces = 0, {}
	for seg = 1, LONG.pieces, 1 do
		local x, z, h = Centipede.piece(mind, seg)
		if h < Centipede.Wall - 1 and seg % 2 == 1 and within(mind.field, x, z) and Common.clear(x, z, 8.5) then
			table.insert(mind.strikes, { kind = "Flop", x = x, z = z, radius = 8.5, lands = now + LONG.trip, hurts = Centipede.Hurts.Flop, why = "MarchFlop", foot = seg })
		end
	end
end

-- Somebody ties this one to its neighbour. Gives how many more it takes.
function Centipede.tie(mind: Mind, now: number, which: number): number?
	local lace = mind.laces[which]
	if mind.mode ~= "Rest" or not lace or lace.tied then
		return nil
	end
	lace.tied = true
	mind.ties += 1
	local left = LONG.need - mind.ties
	if left <= 0 then
		trip(mind, now)
		return 0
	end
	mind.until_ = math.max(mind.until_, now + 3) -- it has not noticed yet
	return left
end

-- It grows restless. Rather beside somebody.
local function tap(mind: Mind, world: Common.World)
	local now, rules = world.now, Centipede.Tap
	mind.tapAt = now + rules.every / Common.pace(world)
	local best, bestScore, at = 0, math.huge, nil :: Common.Point?
	for seg = 1, LONG.pieces do
		local _, _, h = Centipede.piece(mind, seg)
		for _, side in if h < 2 and seg ~= mind.tapped then { 1, -1 } else {} do
			local spot, score = Centipede.shoe(mind, seg, side), 40 + mind.random:NextNumber(0, 6)
			for _, person in world.people do
				score = math.min(score, if person.safe then 50 else Common.far(person, spot) + mind.random:NextNumber(0, 6))
			end
			if score < bestScore and Common.clear(spot.x, spot.z, rules.radius) and Common.inside(mind.field, spot.x, spot.z, 0) then
				best, bestScore, at = seg, score, spot
			end
		end
	end
	if at then
		mind.tapped = best
		table.insert(mind.strikes, { kind = "Tap", x = at.x, z = at.z, radius = rules.radius, lands = now + rules.warn, hurts = Centipede.Hurts.Tap, why = "Tapped", foot = best })
	end
end

-- Through a building: in here, past somebody, and out over there. Nothing when every way leads past the capsule.
local function through(mind: Mind, world: Common.World): boolean
	local field, random = mind.field, mind.random
	local first = Common.side(field, world, random, mind.last)
	if not first then
		return false
	end
	local a = field.sides[first]
	local function clear(p: Common.Point, q: Common.Point): boolean
		for t = 0, 1, 0.05 do
			if math.sqrt((p.x + (q.x - p.x) * t) ^ 2 + (p.z + (q.z - p.z) * t) ^ 2) < Centipede.Far then
				return false
			end
		end
		return true
	end
	local aim: Common.Point = { x = (field.left + field.right) / 2, z = field.far * 0.6 }
	local near = math.huge
	for _, person in world.people do
		if not person.safe and person.z < 380 and Common.far(person, a) < near and math.sqrt(person.x ^ 2 + person.z ^ 2) > Centipede.Far then
			aim, near = { x = person.x, z = person.z }, Common.far(person, a)
		end
	end
	local best, bestScore, middle = nil :: Common.Side?, -math.huge, nil :: Common.Point?
	for try = 1, 20 do
		if try > 10 and not best then -- not that way, so anywhere
			aim = Common.somewhere(field, mind.been, world.now, random, a, Centipede.Far + 6, 10)
		end
		local i = random:NextInteger(1, #field.sides)
		local b = field.sides[i]
		local via = Common.landing(field, random, aim, 0, 20) or aim
		local p, q = { x = a.x - a.outX * 8, z = a.z - a.outZ * 8 }, { x = b.x - b.outX * 8, z = b.z - b.outZ * 8 }
		local score = Common.far(a, b) + random:NextNumber(0, 60)
		if i ~= first and score > bestScore and Common.far(a, b) > 40 and clear(a, p) and clear(p, via) and clear(via, q) then
			best, bestScore, middle = b, score, via
		end
	end
	if not best or not middle then
		return false
	end
	mind.last = first
	enter(mind, { from = { x = a.x + a.outX * OUT, z = a.z + a.outZ * OUT }, to = { x = a.x - a.outX * 8, z = a.z - a.outZ * 8 } })
	local q = { x = best.x - best.outX * 8, z = best.z - best.outZ * 8 }
	local gap = math.max(1, Common.far(middle, q))
	local on = math.min(30, gap * 0.5) -- a bit past them, so that they have its side and not its nose
	table.insert(mind.queue, { x = middle.x, z = middle.z })
	table.insert(mind.queue, { x = middle.x + (q.x - middle.x) / gap * on, z = middle.z + (q.z - middle.z) / gap * on, rest = true })
	table.insert(mind.queue, q)
	table.insert(mind.queue, { x = best.x + best.outX * OUT, z = best.z + best.outZ * OUT })
	mind.leaves = true
	table.insert(mind.strikes, { kind = "Lean", x = a.x, z = a.z, radius = 8, lands = world.now + 2.2, hurts = Centipede.Hurts.Lean, why = "Marched" })
	return true
end

function Centipede.step(mind: Mind, world: Common.World)
	local now, mode = world.now, mind.mode
	local dt = math.clamp(now - mind.at, 0, 0.25)
	mind.at = now
	for i = #mind.falls, 1, -1 do
		local fall = mind.falls[i]
		if now >= fall.at then
			table.remove(mind.falls, i)
			table.insert(mind.takes, fall.meal)
			sink(mind, fall.meal)
			mind.laid += 1
		end
	end
	if mode == "Away" then
		if now < mind.until_ then
			return
		elseif mind.field.open then
			become(mind, now, "Run")
			mind.s, mind.goAt = OUT - 36, now
			mind.restAt = now + 9 + mind.random:NextNumber(Centipede.Runs[1], Centipede.Runs[2])
			-- what lies outside the map is there already
			local from, to = mind.trail[1], mind.queue[1]
			local gap = Common.far(from, to)
			lay(mind, from.x + (to.x - from.x) / gap * mind.s, from.z + (to.z - from.z) / gap * mind.s, 0)
		elseif #world.people == 0 or not through(mind, world) then
			mind.until_ = now + 5
		else
			become(mind, now, "Run")
			mind.speed = math.min(Centipede.Fastest, Centipede.Speed * Common.pace(world))
			mind.s, mind.goAt, mind.restAt = OUT - mind.speed * 2.3, now, math.huge
			local from, to = mind.trail[1], mind.queue[1]
			local gap = Common.far(from, to)
			lay(mind, from.x + (to.x - from.x) / gap * mind.s, from.z + (to.z - from.z) / gap * mind.s, 0)
		end
		return
	elseif mode == "Run" then
		mind.speed = math.min(Centipede.Fastest, Centipede.Speed * Common.pace(world))
		if now >= mind.goAt then
			mind.s += mind.speed * dt
		end
		plan(mind, world)
		local front = mind.trail[#mind.trail]
		if mind.halt and mind.s >= front.s then
			mind.s = front.s
			if mind.leaves and #mind.queue == 0 then -- out on the other side
				become(mind, now, "Away")
				mind.until_ = now + mind.random:NextNumber(Centipede.Away[1], Centipede.Away[2])
				mind.leaves, mind.halt = false, false
				table.clear(mind.live)
				return
			end
			rest(mind, world)
		end
		while #mind.trail > 2 and mind.trail[2].s < mind.s - Centipede.Length - 20 do
			table.remove(mind.trail, 1)
			mind.laid += 1
		end
		for i = #mind.live, 1, -1 do
			if now > mind.live[i].lands + mind.live[i].lasts then
				table.remove(mind.live, i)
			end
		end
	elseif mode == "Rest" then
		if now >= mind.until_ then
			onward(mind, world)
		elseif now >= mind.tapAt and now < mind.until_ - Centipede.Tap.warn then
			tap(mind, world)
		end
	elseif mode == "Trip" then
		if now >= mind.until_ then
			become(mind, now, "Knot")
			mind.until_ = now + LONG.knot
		end
	elseif mode == "Knot" then
		if now >= mind.until_ then
			onward(mind, world)
		end
	end
	local x, z, _, yaw = Centipede.on(mind, mind.s)
	mind.x, mind.z, mind.yaw = x, z, yaw
	if Common.inside(mind.field, x, z, 0) then
		mind.been[Common.cell(mind.field, x, z)] = now
	end
end

-- Something heavy came down on one of its feet. It has to sit down for that, or it holds its toes instead of tapping.
Centipede.Flinch = 7
function Centipede.flinch(mind: Mind, now: number, x: number, z: number, radius: number, seconds: number): boolean
	if (mind.mode ~= "Run" and mind.mode ~= "Rest") or now < mind.flinchAt then
		return false
	end
	for seg = 1, LONG.pieces do
		local px, pz, h = Centipede.piece(mind, seg)
		if h < 9 and Common.far({ x = px, z = pz }, { x = x, z = z }) < radius + 7 then
			mind.flinchAt = now + seconds + Centipede.Flinch
			if mind.mode == "Rest" then
				mind.tapAt = math.max(mind.tapAt, now + seconds + 2)
				mind.until_ = math.max(mind.until_, now + seconds + 3)
			elseif mind.field.open then
				mind.restAt = math.min(mind.restAt, now)
			end
			return true
		end
	end
	return false
end

return Centipede
