--!strict
-- The cyclops. One eye, and it sees far, but only in a cone. What it sees gets furniture thrown at it, announced by the shadow on the
-- ground. A torch held into the eye for a moment or the flash of a camera dazzles it: it holds its hands over its eye and throws at
-- whatever it hears, so make your noise somewhere else. Its legs are those of every giant, see Giant.amble, and never come down on
-- anybody. In a building it stands outside, takes off a piece of the roof and looks in. Pure rules in map space, see HugeService.
-- Modes: Walk, Pick (bends down for something), Aim (throws it), Rest (bored), Blind. In a building also Away and Lean.
local Common = require(script.Parent.Common)
local Giant = require(script.Parent.Parent.Giant)
local Huge = require(game:GetService("ReplicatedStorage").Run.Huge)

local Cyclops = {}

Cyclops.Sure = 1.1 -- seconds somebody has to be in its eye before it is sure
Cyclops.Glare = 1.5 -- seconds of torch until it has had enough
Cyclops.Shine, Cyclops.Snap = 80, 60 -- how far a torch and a camera reach
Cyclops.Bout = 3 -- so many throws, then it gets bored
Cyclops.Rest = 8
Cyclops.Grope = 2.4 -- seconds between two throws while it sees nothing
Cyclops.Hurts = { Boulder = 38 }
Cyclops.Wide = { Thing = 7.5, Rock = 7.5, House = 9 } :: { [string]: number }
Cyclops.Houses = 45 -- seconds between two houses
Cyclops.Visit, Cyclops.Away = 14, { 12, 16 } -- seconds it looks into a building, and until the next time
local EYE, ROOMY = 44, 30

export type Mind = {
	x: number, z: number, yaw: number, gaze: number, mode: string, since: number, until_: number, strikes: { any }, takes: { Common.Meal }, random: any, field: Common.Field, legs: any, side: Common.Side?, last: number,
	seen: { [any]: number }, target: any, seenAt: number, holds: string?, bout: number, glare: number, wary: number, dazzled: number, houseAt: number, throwAt: number, thrown: { Common.Point }, heardAt: number, flinchAt: number, at: number, leave: number, hole: Common.Point?,
}

function Cyclops.new(field: Common.Field, seed: number, wait: number, high: number): Mind
	local legs = Giant.new({ rooms = field.rooms }, seed, math.huge, Giant.shape(high, "Cyclops", true))
	local mind: Mind = {
		x = legs.x, z = legs.z, yaw = legs.yaw, gaze = legs.yaw, mode = if field.open then "Walk" else "Away", since = 0, until_ = wait, strikes = {}, takes = {}, random = Random.new(seed * 5 + 1), field = field, legs = legs, side = nil, last = 0,
		seen = {}, target = nil, seenAt = 0, holds = nil, bout = 0, glare = 0, wary = 0, dazzled = 0, houseAt = wait + 20, throwAt = 0, thrown = {}, heardAt = 0, flinchAt = 0, at = 0, leave = 0, hole = nil,
	}
	return mind
end

local function become(mind: Mind, now: number, mode: string)
	mind.mode, mind.since = mode, now
end

-- Where its eye is on the map.
function Cyclops.eye(mind: Mind): Common.Point
	return { x = mind.x + math.sin(mind.gaze) * Huge.Eye.out, z = mind.z + math.cos(mind.gaze) * Huge.Eye.out }
end

-- Does something stand between its eye, high up, and somebody down here?
local function shaded(mind: Mind, world: Common.World, person: Common.Person): boolean
	local gap = Common.far(mind, person)
	local dx, dz = (mind.x - person.x) / math.max(gap, 0.1), (mind.z - person.z) / math.max(gap, 0.1)
	local broken, stands = world.broken or {}, world.stands
	for i, home in mind.field.plan.homes or {} do -- in a house, or close to its far wall
		if (not stands or stands(i)) and Common.far(home, person) < 9 then
			return true
		end
	end
	for i, thing in mind.field.plan.things or {} do
		if (thing.h or 0) >= 6 and not broken[i] and math.abs(thing.x - person.x) < 40 and math.abs(thing.z - person.z) < 40 then
			for off = 1, math.min(28, gap - 4), 3 do
				if thing.h > EYE * off / gap + 3 and math.abs(person.x + dx * off - thing.x) < thing.w / 2 and math.abs(person.z + dz * off - thing.z) < thing.d / 2 then
					return true
				end
			end
		end
	end
	return false
end

function Cyclops.sees(mind: Mind, world: Common.World, person: Common.Person): boolean
	if person.safe or person.covered then
		return false
	end
	local gap = Common.far(mind, person)
	if gap > (if mind.field.open then Huge.Eye.far else Huge.Eye.lean) or person.z >= 380 then
		return false
	elseif gap > 10 and math.abs(Common.wrap(math.atan2(person.x - mind.x, person.z - mind.z) - mind.gaze)) > Huge.Eye.half then
		return false
	elseif not mind.field.open and not (person.open and mind.hole and Common.far(mind.hole, person) < ROOMY) then -- only through the hole it made
		return false
	end
	return not shaded(mind, world, person)
end

-- Out goes the light. Nothing for it to do but to listen.
local function blind(mind: Mind, now: number)
	become(mind, now, "Blind")
	mind.until_, mind.throwAt, mind.heardAt = now + Huge.Eye.blind, now + 1.2, now
	mind.leave = math.max(mind.leave, mind.until_ + 1)
	mind.glare, mind.target, mind.bout, mind.seen = 0, nil, 0, {}
	mind.dazzled += 1
end

local function dazzles(mind: Mind, now: number, x: number, z: number, reach: number): boolean
	if mind.mode == "Blind" or mind.mode == "Away" or now < mind.wary then
		return false
	end
	local eye = Cyclops.eye(mind)
	return Common.far(eye, { x = x, z = z }) < reach and math.abs(Common.wrap(math.atan2(x - mind.x, z - mind.z) - mind.gaze)) < math.rad(75)
end

-- A camera goes off here. Whether it was looking.
function Cyclops.flash(mind: Mind, now: number, x: number, z: number): boolean
	if dazzles(mind, now, x, z, Cyclops.Snap) then
		blind(mind, now)
		return true
	end
	return false
end

-- Torches in its eye. Two are quicker than one.
local function torches(mind: Mind, world: Common.World, dt: number): boolean
	local eye, count = Cyclops.eye(mind), 0
	for _, person in world.people do
		if person.lamp and person.face and not person.safe and dazzles(mind, world.now, person.x, person.z, Cyclops.Shine)
			and math.abs(Common.wrap(math.atan2(eye.x - person.x, eye.z - person.z) - person.face)) < math.rad(16) then
			count += 1
		end
	end
	mind.glare = if count > 0 then mind.glare + dt * (1 + (count - 1) * 0.6) else math.max(0, mind.glare - dt * 0.7)
	if mind.glare >= Cyclops.Glare then
		blind(mind, world.now)
		return true
	end
	return false
end

-- Takes something in its hand. There is always a rock in the ground.
local function pick(mind: Mind, world: Common.World)
	local now = world.now
	local house = mind.field.open and now >= mind.houseAt
	local meal = Common.prize(mind.field, world, mind.random, if mind.field.open then mind else mind.hole or mind, 36, 12, 16, house)
	if meal and meal.house then
		mind.houseAt = now + Cyclops.Houses
	end
	mind.holds = if not meal then "Rock" elseif meal.house then "House" else "Thing"
	if meal then
		table.insert(mind.takes, meal)
	end
	become(mind, now, "Pick")
	mind.until_ = now + Huge.Eye.pick
end

local function throw(mind: Mind, world: Common.World, x: number, z: number): boolean
	local what = mind.holds or "Rock"
	local radius = Cyclops.Wide[what]
	if not Common.clear(x, z, radius) then
		return false
	end
	local now = world.now
	table.insert(mind.strikes, {
		kind = "Boulder", x = x, z = z, radius = radius, lands = now + Huge.Eye.warn / Common.pace(world) ^ 0.5, hurts = Cyclops.Hurts.Boulder, why = "Bouldered",
		fromX = mind.x, fromZ = mind.z, holds = what,
	})
	table.insert(mind.thrown, 1, { x = x, z = z })
	mind.thrown[6] = nil
	mind.holds = nil
	return true
end

local function calm(mind: Mind, now: number)
	mind.target, mind.bout, mind.seen = nil, 0, {}
	become(mind, now, if mind.field.open then "Walk" else "Lean")
end

-- Where the legs go between two things it has seen, as every giant walks in the open.
local function walk(mind: Mind, world: Common.World, blocked: any)
	local legs = mind.legs
	Giant.step(legs, { now = world.now, people = world.people :: any, depth = world.depth, rage = world.rage, blocked = blocked })
	mind.x, mind.z, mind.yaw = legs.x, legs.z, legs.yaw
	for _, one in legs.strikes do
		table.insert(mind.strikes, one)
	end
	table.clear(legs.strikes)
end

local function look(mind: Mind, world: Common.World, dt: number, can: boolean)
	local best, most = nil, 0
	for _, person in world.people do
		local sees = Cyclops.sees(mind, world, person)
		local still = person.vx ^ 2 + person.vz ^ 2 < 9
		local rate = (if person.sneaks then 0.5 elseif still then 0.6 else 1) * Common.pace(world)
		local sure = math.clamp((mind.seen[person.id] or 0) + (if sees then dt * rate else -dt * 0.5), 0, Cyclops.Sure + 0.4)
		mind.seen[person.id] = sure
		if sees and sure >= Cyclops.Sure and sure > most and can then
			best, most = person, sure
		end
	end
	if best and not (mind.target and mind.target.id ~= best.id and world.now - mind.seenAt < 0.5) then
		mind.target, mind.seenAt = { id = best.id, x = best.x, z = best.z, vx = best.vx, vz = best.vz }, world.now
	elseif mind.target then
		for _, person in world.people do
			if person.id == mind.target.id and Cyclops.sees(mind, world, person) then
				mind.target, mind.seenAt = { id = person.id, x = person.x, z = person.z, vx = person.vx, vz = person.vz }, world.now
			end
		end
	end
end

local function turn(mind: Mind, want: number, most: number)
	mind.gaze += math.clamp(Common.wrap(want - mind.gaze), -most, most)
end

-- It comes to another side of the building than last time, near somebody if it can, and opens the roof there.
local function lean(mind: Mind, world: Common.World): boolean
	local best, bestScore = nil :: number?, math.huge
	for i, side in mind.field.sides do
		local score = mind.random:NextNumber(0, 60) + (if i == mind.last then 200 else 0)
		for _, person in world.people do
			score += if person.safe then 0 else Common.far(side, person) / #world.people
		end
		if score < bestScore then
			best, bestScore = i, score
		end
	end
	local side = if best then mind.field.sides[best] else nil
	if not side or not best then
		return false
	end
	mind.side, mind.last = side, best
	mind.x, mind.z = side.x + side.outX * 16, side.z + side.outZ * 16
	mind.yaw = math.atan2(-side.outX, -side.outZ)
	mind.gaze = mind.yaw
	mind.hole = { x = side.x - side.outX * 15, z = side.z - side.outZ * 15 }
	mind.leave = world.now + Cyclops.Visit
	become(mind, world.now, "Lean")
	table.insert(mind.strikes, { kind = "Peek", x = mind.hole.x, z = mind.hole.z, radius = 12, lands = world.now + 1.6, hurts = 0, why = "", lasts = Cyclops.Visit - 1.6 })
	return true
end

-- blocked: as for Giant, what its feet would flatten.
function Cyclops.step(mind: Mind, world: Common.World, blocked: any?)
	local now = world.now
	local dt = math.clamp(now - mind.at, 0, 0.25)
	mind.at = now
	local open = mind.field.open
	local function away()
		mind.holds, mind.hole, mind.target, mind.bout, mind.seen, mind.glare = nil, nil, nil, 0, {}, 0
		become(mind, now, "Away")
		mind.until_ = now + mind.random:NextNumber(Cyclops.Away[1], Cyclops.Away[2]) * (if world.rage then 0.6 else 1)
	end
	if mind.mode == "Away" then
		if now >= mind.until_ and #world.people > 0 and not lean(mind, world) then
			mind.until_ = now + 20
		end
		return
	elseif not open and now >= mind.leave and mind.mode ~= "Pick" then
		away()
		return
	elseif now < (mind.legs.still or 0) then
		return
	end
	if mind.mode == "Blind" then
		if now >= mind.until_ then
			mind.wary = now + Huge.Eye.wary
			calm(mind, now)
			return
		end
		if now >= mind.throwAt then
			local deaf = table.clone(mind.thrown)
			table.insert(deaf, { x = mind.x, z = mind.z }) -- nor to its own feet
			local spot = Common.hear(world, mind, mind.heardAt, deaf)
			mind.heardAt = now
			if spot then
				if not mind.holds then
					mind.holds = "Rock"
				end
				turn(mind, math.atan2(spot.x - mind.x, spot.z - mind.z), 9)
				throw(mind, world, spot.x, spot.z) -- exactly where the noise was, which is fair to whoever made it and went on
				mind.throwAt = now + Cyclops.Grope
			end
		end
		return
	elseif torches(mind, world, dt) then
		return
	end
	local ready = now >= mind.until_ or mind.mode == "Pick" or mind.mode == "Aim" -- the first seconds, and while it is bored
	look(mind, world, dt, ready)
	local target = mind.target
	if target then
		turn(mind, math.atan2(target.x - mind.x, target.z - mind.z), dt * 1.8)
	else
		turn(mind, mind.yaw + math.sin(now * 0.55) * (if open then 0.8 else 0.55), dt * 0.9)
	end
	if mind.mode == "Pick" then
		if now >= mind.until_ then
			become(mind, now, "Aim")
		end
	elseif mind.mode == "Aim" then
		if target and now - mind.seenAt <= 3 then
			local ahead = mind.random:NextNumber(0.3, 1) * (if now - mind.seenAt > 0.4 then 0 else 1)
			local thrown = throw(mind, world, target.x + target.vx * ahead, target.z + target.vz * ahead)
			mind.bout += 1
			if mind.bout >= Cyclops.Bout or not thrown then
				mind.holds = nil
				calm(mind, now)
				mind.until_ = now + Cyclops.Rest / Common.pace(world)
				become(mind, now, "Rest")
			else
				pick(mind, world)
			end
		elseif now - mind.since > 2 then -- nobody there any more: it drops it
			mind.holds = nil
			calm(mind, now)
			mind.until_ = now + 2
		end
	elseif target and ready and now - mind.seenAt < 0.5 and now >= (mind.legs.landed or 0) then
		mind.seen[target.id] = Cyclops.Sure
		pick(mind, world)
	else
		if mind.mode == "Rest" and ready then
			calm(mind, now)
		end
		if target and now - mind.seenAt > 3 then
			mind.target = nil
		end
		if open then
			walk(mind, world, blocked)
		end
	end
end

-- Something heavy came down on its foot. What is in its hand falls out of it.
function Cyclops.flinch(mind: Mind, now: number, x: number, z: number, radius: number, seconds: number): boolean
	if mind.mode == "Away" then
		return false
	end
	local legs = mind.legs
	if not mind.field.open then -- it stands out there, only its hands are in here
		if now < mind.flinchAt or not mind.hole or Common.far(mind.hole, { x = x, z = z }) > radius + 12 then
			return false
		end
		mind.flinchAt, legs.still = now + seconds + Giant.Flinch, now + seconds
	elseif not Giant.flinch(legs, now, x, z, radius, seconds) then
		return false
	end
	if mind.mode == "Pick" or mind.mode == "Aim" then
		mind.holds = nil
		calm(mind, now)
		mind.until_ = now + seconds + 2
	end
	return true
end

return Cyclops
