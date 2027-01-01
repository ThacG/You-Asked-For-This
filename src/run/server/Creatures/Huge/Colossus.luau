--!strict
-- The stone colossus. It sits there as a hill with a little camp on top, and a rope ladder hangs down its back. Nobody has to know that it
-- is one. Now and then, and always when somebody sits down up there, it gets up and looks for a nicer spot. It does not chase anybody: it
-- walks straight through whatever stands in between, and with every other step a rock rolls off its shoulder and down a lane, towards
-- whoever is in front of it. Nothing ever rolls behind it, and its back is the safest place of all: with guests up there it walks gently.
-- So: get behind it, climb up, and scratch it behind the ear until it falls asleep. In a building it sits outside, puts its hand through
-- the wall, palm up, and lifts whoever steps on it. Pure rules in map space, see HugeHands.Colossus.
-- Modes: Still, Wake, Walk, Sit, Sleep. In a building also Away, Reach, Hand (the palm lies there) and Lift (somebody is up).
local Common = require(script.Parent.Common)
local Huge = require(game:GetService("ReplicatedStorage").Run.Huge)

local Colossus = {}

Colossus.Far = 64 -- its middle stays this far from the capsule
Colossus.Bored = { 22, 36 } -- seconds it can sit still
Colossus.Notice = 3.5 -- seconds until it feels a guest
Colossus.Ride = 10 -- most steps with guests
Colossus.Late = 25 -- with fewer seconds left than this nobody gets up there
Colossus.Hurts = { Stomp = 36, Roll = 32, Sit = 36, Lean = 30 }
Colossus.See, Colossus.Front = 95, math.rad(75) -- whom its rocks roll towards: this far, and this much to each side of the way it walks
Colossus.Away, Colossus.Visit, Colossus.Up = { 9, 15 }, 26, 14 -- in a building: between two visits, how long the hand lies there, and how long somebody is up
Colossus.Drum = 6.5 -- seconds between two rocks through the hole
Colossus.Set = { 17, 34 } -- how far from it they are put down
local MOST = 26 -- steps until it takes the nearest spot

export type Mind = {
	x: number, z: number, yaw: number, mode: string, since: number, until_: number, strikes: { any }, tosses: { any }, boards: { any }, random: any, field: Common.Field, been: { [number]: number },
	spots: { Common.Point }, goal: Common.Point?, riders: { [any]: boolean }, steps: number, nextAt: number, foot: number, boredAt: number, scratches: number, scratchAt: number, drowsy: boolean,
	side: Common.Side?, last: number, stuck: number, at: number, flinchAt: number, slept: number, legs: { Common.Point }, rollAt: number,
}

local function feet(mind: Mind)
	for i, across in { 1, -1 } do
		mind.legs[i] = Colossus.leg(mind.x, mind.z, mind.yaw, across)
	end
end

function Colossus.leg(x: number, z: number, yaw: number, across: number): Common.Point
	return { x = x + math.cos(yaw) * across * Huge.Stone.side, z = z - math.sin(yaw) * across * Huge.Stone.side }
end

-- Its back is turned to where there is room to get at the ladder.
local function turn(mind: Mind)
	local best, bestScore = mind.yaw, -math.huge
	for i = 0, 7 do
		local yaw, score = i * math.pi / 4, mind.random:NextNumber()
		for off = Huge.Stone.half + 1, Huge.Stone.half + 13, 3 do
			score += if Common.stand(mind.field, mind.x - math.sin(yaw) * off, mind.z - math.cos(yaw) * off) then 2 else -2
		end
		if score > bestScore then
			best, bestScore = yaw, score
		end
	end
	mind.yaw = best
	feet(mind)
end

function Colossus.new(field: Common.Field, seed: number, wait: number, avoid: { Common.Point }?): Mind
	local random = Random.new(seed * 13 + 9)
	local spots = if field.open then Common.spots(field, Huge.Stone.half, Colossus.Far + 4, avoid) else {}
	local mind: Mind = {
		x = 0, z = field.far * 0.6, yaw = 0, mode = if field.open then "Still" else "Away", since = 0, until_ = wait, strikes = {}, tosses = {}, boards = {}, random = random, field = field, been = {},
		spots = spots, goal = nil, riders = {}, steps = 0, nextAt = 0, foot = 1, boredAt = wait + random:NextNumber(Colossus.Bored[1], Colossus.Bored[2]), scratches = 0, scratchAt = 0, drowsy = false,
		side = nil, last = 0, stuck = 0, at = 0, flinchAt = 0, slept = 0, legs = {}, rollAt = 0,
	}
	if #spots > 0 then
		local at = spots[random:NextInteger(1, #spots)]
		mind.x, mind.z = at.x, at.z
	end
	turn(mind)
	return mind
end

-- It comes in the middle of a contract: not where somebody stands.
function Colossus.apart(mind: Mind, crew: { Common.Point })
	local spot = Common.lonely(mind.spots, crew)
	if spot then
		mind.x, mind.z = spot.x, spot.z
		turn(mind)
	end
end

local function become(mind: Mind, now: number, mode: string)
	mind.mode, mind.since = mode, now
end

-- The foot of the ladder, or the palm in the hole.
function Colossus.ladder(mind: Mind): Common.Point
	local side = mind.side
	if side then
		return { x = side.x - side.outX * 5, z = side.z - side.outZ * 5 }
	end
	local off = Huge.Stone.half + 1.5
	return { x = mind.x - math.sin(mind.yaw) * off, z = mind.z - math.cos(mind.yaw) * off }
end

-- Somebody wants to get up there. Whether there is a place for them.
function Colossus.climb(mind: Mind, id: any, left: number?): boolean
	local mode, count = mind.mode, 0
	for _ in mind.riders do
		count += 1
	end
	if mind.riders[id] or count >= Huge.Stone.seats or (left and left < Colossus.Late) or not (mode == "Still" or mode == "Walk" or mode == "Sleep" or mode == "Hand" or mode == "Lift") then
		return false
	end
	mind.riders[id] = true
	table.insert(mind.boards, id)
	return true
end

-- Down again, on their own wish or because it sits down.
function Colossus.off(mind: Mind, id: any, avoid: { Common.Point }?)
	if not mind.riders[id] then
		return
	end
	mind.riders[id] = nil
	local side = mind.side
	local from: Common.Point = if side then { x = side.x - side.outX * 20, z = side.z - side.outZ * 20 } else mind
	local to = Common.landing(mind.field, mind.random, from, if side then 0 else Colossus.Set[1], if side then 26 else Colossus.Set[2], avoid, 8)
		or Common.anywhere(mind.field, from, if side then 0 else Colossus.Set[1]) or { x = 0, z = 30 }
	if avoid then
		table.insert(avoid, to)
	end
	table.insert(mind.tosses, { id = id, x = to.x, z = to.z })
end

local function down(mind: Mind)
	local avoid = {}
	for id in table.clone(mind.riders) do
		Colossus.off(mind, id, avoid)
	end
end

local function still(mind: Mind, now: number)
	become(mind, now, "Still")
	mind.drowsy, mind.goal = false, nil
	mind.boredAt = now + mind.random:NextNumber(Colossus.Bored[1], Colossus.Bored[2])
end

local function sleep(mind: Mind, now: number)
	become(mind, now, "Sleep")
	mind.until_ = now + Huge.Stone.sleep
	mind.slept += 1
	mind.scratches, mind.drowsy = 0, false
end

local function away(mind: Mind, now: number)
	become(mind, now, "Away")
	mind.until_ = now + mind.random:NextNumber(Colossus.Away[1], Colossus.Away[2])
	mind.side, mind.drowsy, mind.scratches = nil, false, 0
end

-- Somebody up there scratches it behind the ear. Gives how many more it takes.
function Colossus.scratch(mind: Mind, now: number): number?
	if next(mind.riders) == nil or mind.drowsy or mind.mode == "Sleep" or mind.mode == "Sit" then
		return nil
	end
	mind.scratches = if now - mind.scratchAt > Huge.Stone.window then 1 else mind.scratches + 1
	mind.scratchAt = now
	local left = Huge.Stone.scratches - mind.scratches
	if left <= 0 then
		if mind.mode == "Walk" then
			mind.drowsy = true -- it sits down at the next good spot, and is asleep then
		else
			sleep(mind, now)
		end
		return 0
	end
	return left
end

-- Where to next. With guests not too far.
local function where(mind: Mind, world: Common.World): Common.Point?
	local best, bestScore, ride = nil :: Common.Point?, -math.huge, next(mind.riders) ~= nil
	for _, spot in mind.spots do
		local gap = Common.far(spot, mind)
		if gap < 34 or Common.crowd(world, spot.x, spot.z, Huge.Stone.bottom + 3, mind.riders) then
			continue
		end
		local score = mind.random:NextNumber(0, 60) + math.min(world.now - (mind.been[Common.cell(mind.field, spot.x, spot.z)] or -300), 300) - (if ride then math.max(0, gap - 90) * 8 else gap * 0.3)
		if score > bestScore then
			best, bestScore = spot, score
		end
	end
	return best
end

-- A rock that comes loose. It rolls straight on from here.
local function roll(mind: Mind, world: Common.World, x: number, z: number, way: number): boolean
	local stone, now = Huge.Stone, world.now
	local from = { x = x + math.sin(way) * 8, z = z + math.cos(way) * 8 }
	if not Common.clear(from.x, from.z, stone.rock) then
		return false
	end
	local long = 0
	for off = 4, stone.lane, 4 do -- as far as there is ground, and never towards the capsule
		local px, pz = from.x + math.sin(way) * off, from.z + math.cos(way) * off
		if not Common.inside(mind.field, px, pz, 4) or not Common.clear(px, pz, stone.rock + 1) or Common.firm(mind.field, px, pz, 2) then
			break
		end
		long = off
	end
	if long < 12 then
		return false
	end
	local lands = now + stone.warn / Common.pace(world) ^ 0.5
	table.insert(mind.strikes, {
		kind = "Roll", x = from.x, z = from.z, radius = stone.rock, lands = lands, lasts = long / stone.speed, hurts = Colossus.Hurts.Roll, why = "Rolled",
		toX = from.x + math.sin(way) * long, toZ = from.z + math.cos(way) * long,
	})
	return true
end

-- The nearest one in front of it, or nobody.
local function ahead(mind: Mind, world: Common.World, x: number, z: number, yaw: number, reach: number): Common.Person?
	local best, near = nil :: Common.Person?, reach
	for _, person in world.people do
		local gap = Common.far(person, { x = x, z = z })
		if not person.safe and person.z < 380 and gap < near and math.abs(Common.wrap(math.atan2(person.x - x, person.z - z) - yaw)) < Colossus.Front then
			best, near = person, gap
		end
	end
	return best
end

local function stride(mind: Mind, world: Common.World)
	local now, stone, goal = world.now, Huge.Stone, mind.goal :: Common.Point
	local long = math.min(stone.pace, Common.far(mind, goal))
	local want = math.atan2(goal.x - mind.x, goal.z - mind.z)
	for try = 0, 12 do
		local way = want + math.ceil(try / 2) * math.rad(25) * (if try % 2 == 0 then 1 else -1)
		local x, z = mind.x + math.sin(way) * long, mind.z + math.cos(way) * long
		local foot = Colossus.leg(x, z, way, mind.foot)
		if math.sqrt(x * x + z * z) >= Colossus.Far and Common.inside(mind.field, x, z, 14) and (mind.stuck >= 5 or not Common.crowd(world, foot.x, foot.z, stone.foot + 5, mind.riders)) then
			mind.x, mind.z = x, z
			mind.yaw += math.clamp(Common.wrap(way - mind.yaw), -0.8, 0.8)
			local which = if mind.foot > 0 then 1 else 2
			mind.legs[which] = foot
			table.insert(mind.strikes, { kind = "Stomp", x = foot.x, z = foot.z, radius = stone.foot, lands = now + stone.tread, hurts = Colossus.Hurts.Stomp, why = "HillStep", foot = which })
			mind.foot, mind.stuck = -mind.foot, 0
			mind.steps += 1
			mind.nextAt = now + stone.beat / Common.pace(world)
			if mind.steps % 2 == 0 and next(mind.riders) == nil then -- with guests it walks as if it carried eggs
				local prey = ahead(mind, world, x, z, way, Colossus.See)
				roll(mind, world, x, z, if prey then math.atan2(prey.x + prey.vx * 0.5 - x, prey.z + prey.vz * 0.5 - z) else way + mind.random:NextNumber(-0.7, 0.7))
			end
			return
		end
	end
	mind.stuck += 1 -- people all around it, or the capsule is in the way
	mind.nextAt = now + 0.5
	if mind.stuck > 10 then
		mind.goal = where(mind, world) or goal
	end
end

function Colossus.step(mind: Mind, world: Common.World)
	local now, stone, random = world.now, Huge.Stone, mind.random
	mind.at = now
	local open, mode = mind.field.open, mind.mode
	if open and #mind.spots == 0 then
		return -- nowhere to sit: it stays away
	end
	for id in mind.riders do -- somebody left the game
		local here = false
		for _, person in world.people do
			here = here or person.id == id
		end
		if not here then
			mind.riders[id] = nil
		end
	end
	local late, ride = world.left ~= nil and world.left < Colossus.Late - 8, next(mind.riders) ~= nil
	if late and ride then
		down(mind)
		ride = false
	end
	if mode == "Still" then
		mind.been[Common.cell(mind.field, mind.x, mind.z)] = now
		if ride then -- it feels something up there
			mind.boredAt = math.min(mind.boredAt, now + Colossus.Notice)
		end
		if now >= mind.boredAt then
			local foot = Colossus.ladder(mind)
			if not ride and Common.crowd(world, foot.x, foot.z, 9) then -- somebody is about to come up. It can wait
				mind.boredAt = now + 1
				if now - mind.since < Colossus.Bored[2] + 12 then
					return
				end
			end
			become(mind, now, "Wake")
			mind.until_ = now + stone.wake
		end
	elseif mode == "Wake" then
		if now < mind.until_ then
			return
		end
		mind.goal = where(mind, world)
		if not mind.goal then
			down(mind)
			still(mind, now)
			return
		end
		mind.steps, mind.nextAt, mind.stuck = 0, now + 0.5, 0
		become(mind, now, "Walk")
	elseif mode == "Walk" then
		if now < mind.nextAt then
			return
		end
		local goal = mind.goal :: Common.Point
		if mind.steps >= MOST or mind.drowsy or (ride and mind.steps >= Colossus.Ride) then -- to the nearest spot, whatever it wanted
			local near = Common.far(mind, goal)
			for _, spot in mind.spots do
				if Common.far(spot, mind) < near and not Common.crowd(world, spot.x, spot.z, stone.bottom, mind.riders) then
					goal, near = spot, Common.far(spot, mind)
				end
			end
			mind.goal = goal
		end
		if Common.far(mind, goal) < 1 or mind.steps > MOST * 2 then
			down(mind)
			mind.x, mind.z = goal.x, goal.z
			turn(mind)
			table.insert(mind.strikes, { kind = "Sit", x = goal.x, z = goal.z, radius = stone.bottom, lands = now + stone.sit, hurts = Colossus.Hurts.Sit, why = "HillSat" })
			become(mind, now, "Sit")
			mind.until_ = now + stone.sit
			return
		end
		stride(mind, world)
	elseif mode == "Sit" then
		if now >= mind.until_ then
			if mind.drowsy then
				sleep(mind, now)
			else
				still(mind, now)
			end
		end
	elseif mode == "Sleep" then
		if now >= mind.until_ then
			down(mind)
			if open then
				still(mind, now)
			else
				away(mind, now)
			end
		end
	elseif mode == "Away" then
		if now < mind.until_ or #world.people == 0 then
			return
		end
		local best = Common.side(mind.field, world, random, mind.last)
		if not best then
			mind.until_ = now + 20
			return
		end
		local side = mind.field.sides[best]
		mind.side, mind.last = side, best
		mind.x, mind.z = side.x + side.outX * (stone.half + 6), side.z + side.outZ * (stone.half + 6)
		mind.yaw = math.atan2(-side.outX, -side.outZ)
		feet(mind)
		table.insert(mind.strikes, { kind = "Lean", x = side.x, z = side.z, radius = 8, lands = now + 2.2, hurts = Colossus.Hurts.Lean, why = "HillSat" })
		become(mind, now, "Reach")
		mind.until_, mind.rollAt = now + 2.2, now + 2.2 + Colossus.Drum * 0.5
	elseif mode == "Reach" then
		if now >= mind.until_ then
			become(mind, now, "Hand")
			mind.until_ = now + Colossus.Visit
		end
	elseif mode == "Hand" then
		local side = mind.side :: Common.Side
		if ride then
			become(mind, now, "Lift")
			mind.until_ = now + Colossus.Up
		elseif now >= mind.until_ and not Common.crowd(world, side.x - side.outX * 5, side.z - side.outZ * 5, 8) or now >= mind.until_ + 12 then
			away(mind, now)
		elseif now >= mind.rollAt then -- it gets bored and lets a rock roll in
			mind.rollAt = now + Colossus.Drum / Common.pace(world)
			local prey = ahead(mind, world, side.x, side.z, mind.yaw, 60)
			if prey then
				roll(mind, world, side.x - side.outX * 2, side.z - side.outZ * 2, math.atan2(prey.x + prey.vx * 0.4 - side.x, prey.z + prey.vz * 0.4 - side.z))
			end
		end
	elseif mode == "Lift" then
		if not ride or now >= mind.until_ then
			down(mind)
			away(mind, now)
		end
	end
end

-- Something heavy hit its foot. It stumbles, and is more careful for a while. Nobody falls off.
Colossus.Flinch = 7
function Colossus.flinch(mind: Mind, now: number, x: number, z: number, radius: number, seconds: number): boolean
	if (mind.mode ~= "Walk" and mind.mode ~= "Wake" and mind.mode ~= "Hand") or now < mind.flinchAt then
		return false
	end
	local at: Common.Point = if mind.side then Colossus.ladder(mind) else mind
	if Common.far(at, { x = x, z = z }) > radius + Huge.Stone.side + Huge.Stone.foot then
		return false
	end
	mind.flinchAt = now + seconds + Colossus.Flinch
	if mind.mode == "Walk" then
		mind.nextAt = math.max(mind.nextAt, now + seconds)
	elseif mind.mode == "Hand" then
		mind.rollAt = math.max(mind.rollAt, now + seconds + Colossus.Drum)
	else -- it sits down again at once
		still(mind, now)
	end
	return true
end

return Colossus
