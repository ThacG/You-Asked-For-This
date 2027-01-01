--!strict
-- The haunted house. It sits there like any other shelter, with the door open and a light on. Only its shutters blink now and then.
-- Whoever stays inside, or hangs about on the doormat, makes it get up: first it shakes, and there is time to run out, then it walks off
-- on four legs with everybody in it, rattles them, and throws them and whatever lay in there out somewhere else. What it steps on is
-- flat. Three knocks make it sit down and fall asleep, and a house that sleeps can be emptied. In a building it leans against an outer
-- wall from outside, breaks a hole into it, and its door is in the hole. Pure rules in map space, see HugeService.
-- Modes: Still, Stir, Walk, Sit, Sleep. In a building also Away, Lean and Carry.
local Common = require(script.Parent.Common)
local Huge = require(game:GetService("ReplicatedStorage").Run.Huge)

local HauntedHouse = {}

HauntedHouse.Inside, HauntedHouse.Linger = 7, 5 -- seconds in there, and on the doormat, until it has had enough
HauntedHouse.Mat = 4.5 -- this close to the doormat counts
HauntedHouse.Grace = 4 -- seconds after it sat down in which it pretends
HauntedHouse.Bored = { 24, 38 } -- seconds until it goes for a walk on its own
HauntedHouse.Ride = 7 -- most steps with somebody inside
HauntedHouse.Hurts = { Tread = 30, Sit = 30, Lean = 30 }
HauntedHouse.Far = 62 -- its middle stays this far from the capsule
HauntedHouse.Late = 30 -- with fewer seconds left than this nobody is taken along
HauntedHouse.Throw = { 18, 42 } -- how far from it they come down
HauntedHouse.Away, HauntedHouse.Visit = { 9, 15 }, 24 -- in a building: seconds between two visits, and how long it waits for somebody
HauntedHouse.Carry = 4
local MOST = 34 -- steps until it takes the nearest spot it finds

export type Mind = {
	x: number, z: number, yaw: number, mode: string, since: number, until_: number, strikes: { any }, tosses: { { id: any, x: number, z: number } }, boards: { any }, random: any, field: Common.Field, been: { [number]: number },
	spots: { Common.Point }, goal: Common.Point?, riders: { [any]: boolean }, dwell: { [any]: number }, beats: number, nextAt: number, foot: number, boredAt: number, knocks: number, knockAt: number, drowsy: boolean,
	side: Common.Side?, last: number, stuck: number, at: number, flinchAt: number, slept: number, still: number, legs: { { x: number, z: number } },
}

-- Every place where there is room for a whole house, on ground that is level enough, with a way round it.
function HauntedHouse.spots(field: Common.Field, avoid: { Common.Point }?): { Common.Point }
	local half, plan = Huge.House.half, field.plan
	for _, strict in { { 2, 8 }, { 3.5, 7 }, { 6, 5 }, { 99, 4 } } do
		local list = {}
		for x = field.left + 16, field.right - 16, 8 do
			for z = 16, field.far - 16, 8 do
				if math.sqrt(x * x + z * z) < HauntedHouse.Far + 4 or Common.firm(field, x, z, half + 3) then
					continue
				end
				local free, low, high = 0, math.huge, -math.huge
				for i = 0, 7 do
					local sx, sz = x + math.sin(i * math.pi / 4) * (half + 4), z + math.cos(i * math.pi / 4) * (half + 4)
					free += if Common.stand(field, sx, sz) then 1 else 0
					local level = if plan.height then plan.height(x + math.sin(i * math.pi / 4) * half, z + math.cos(i * math.pi / 4) * half) else 0
					low, high = math.min(low, level), math.max(high, level)
				end
				local ok = free >= strict[2] and high - low <= strict[1]
				for _, home in plan.homes or {} do
					ok = ok and Common.far(home, { x = x, z = z }) > 26
				end
				for _, one in avoid or {} do
					ok = ok and Common.far(one, { x = x, z = z }) > 22
				end
				if ok then
					table.insert(list, { x = x, z = z })
				end
			end
		end
		if #list >= 6 then
			return list
		end
	end
	return {}
end

local function become(mind: Mind, now: number, mode: string)
	mind.mode, mind.since = mode, now
end

-- The doormat, and the way out of the door.
function HauntedHouse.door(mind: Mind): Common.Point
	local off = if mind.side then -2 else Huge.House.half + Huge.House.mat
	if mind.side then -- in the hole in the wall
		return { x = mind.side.x + mind.side.outX * off, z = mind.side.z + mind.side.outZ * off }
	end
	return { x = mind.x + math.sin(mind.yaw) * off, z = mind.z + math.cos(mind.yaw) * off }
end

function HauntedHouse.within(mind: Mind, x: number, z: number): boolean
	local side = mind.side
	if side then -- the strip between the wall and the end of the world
		local out, along = (x - side.x) * side.outX + (z - side.z) * side.outZ, math.abs((x - side.x) * side.outZ + (z - side.z) * side.outX)
		return out > 0.6 and out < 10 and along < 6
	end
	local dx, dz = x - mind.x, z - mind.z
	local front, across = dx * math.sin(mind.yaw) + dz * math.cos(mind.yaw), dx * math.cos(mind.yaw) - dz * math.sin(mind.yaw)
	return math.abs(front) < Huge.House.room and math.abs(across) < Huge.House.room
end

-- The door looks to where there is room to walk in, and at somebody if it can.
local function face(mind: Mind, world: Common.World?)
	local best, bestScore = mind.yaw, -math.huge
	for i = 0, 7 do
		local yaw, score = i * math.pi / 4, mind.random:NextNumber()
		for off = Huge.House.half + 2, Huge.House.half + 12, 3 do
			score += if Common.stand(mind.field, mind.x + math.sin(yaw) * off, mind.z + math.cos(yaw) * off) then 2 else -2
		end
		for _, person in if world then world.people else {} do
			score += if Common.far(person, mind) < 90 and math.abs(Common.wrap(math.atan2(person.x - mind.x, person.z - mind.z) - yaw)) < 0.6 then 0.5 else 0
		end
		if score > bestScore then
			best, bestScore = yaw, score
		end
	end
	mind.yaw = best
end

local function feet(mind: Mind)
	for i, way in { { 1, 1 }, { -1, -1 }, { 1, -1 }, { -1, 1 } } do -- two and two, across
		mind.legs[i] = HauntedHouse.leg(mind, mind.x, mind.z, mind.yaw, way)
	end
end

function HauntedHouse.leg(_: Mind, x: number, z: number, yaw: number, way: { number }): Common.Point
	local side = Huge.House.side
	local across, front = way[1] * side, way[2] * side
	return { x = x + math.cos(yaw) * across + math.sin(yaw) * front, z = z - math.sin(yaw) * across + math.cos(yaw) * front }
end

function HauntedHouse.new(field: Common.Field, seed: number, wait: number, avoid: { Common.Point }?): Mind
	local random = Random.new(seed * 11 + 5)
	local spots = if field.open then HauntedHouse.spots(field, avoid) else {}
	local mind: Mind = {
		x = 0, z = field.far * 0.6, yaw = 0, mode = if field.open then "Still" else "Away", since = 0, until_ = wait, strikes = {}, tosses = {}, boards = {}, random = random, field = field, been = {},
		spots = spots, goal = nil, riders = {}, dwell = {}, beats = 0, nextAt = 0, foot = 1, boredAt = wait + random:NextNumber(HauntedHouse.Bored[1], HauntedHouse.Bored[2]), knocks = 0, knockAt = 0, drowsy = false,
		side = nil, last = 0, stuck = 0, at = 0, flinchAt = 0, slept = 0, still = 0, legs = {},
	}
	if #spots > 0 then
		local at = spots[random:NextInteger(1, #spots)]
		mind.x, mind.z = at.x, at.z
		face(mind)
	end
	feet(mind)
	return mind
end

local function toss(mind: Mind)
	local avoid = {}
	if mind.goal then
		table.insert(avoid, mind.goal)
	end
	for id in mind.riders do
		local from = if mind.side then { x = mind.side.x - mind.side.outX * 24, z = mind.side.z - mind.side.outZ * 24 } else mind :: any
		local to = Common.landing(mind.field, mind.random, from, HauntedHouse.Throw[1], HauntedHouse.Throw[2] + (if mind.side then 30 else 0), avoid, 20) or Common.anywhere(mind.field, from, HauntedHouse.Throw[1])
		if to then
			table.insert(avoid, to)
			table.insert(mind.tosses, { id = id, x = to.x, z = to.z })
		else
			table.insert(mind.tosses, { id = id, x = 0, z = 30 }) -- never, but nobody stays in there
		end
	end
	mind.riders = {}
end

-- Where to next: to somebody, or to a part of the map it has not seen for a while. ride: not too far with somebody inside.
local function where(mind: Mind, world: Common.World, ride: boolean): Common.Point?
	local best, bestScore = nil :: Common.Point?, -math.huge
	local nosy = mind.random:NextNumber() < 0.45
	for _, spot in mind.spots do
		local gap = Common.far(spot, mind)
		if gap < 30 or Common.crowd(world, spot.x, spot.z, 14, mind.riders) then
			continue
		end
		local score = mind.random:NextNumber(0, 60) + math.min(world.now - (mind.been[Common.cell(mind.field, spot.x, spot.z)] or -300), 300)
		if ride then
			score -= math.max(0, gap - 75) * 8
		else
			score -= gap * 0.3
		end
		for _, person in if nosy and not ride then world.people else {} do
			local near = Common.far(person, spot)
			score += if not person.safe and near > 22 and near < 60 then 250 else 0
		end
		if score > bestScore then
			best, bestScore = spot, score
		end
	end
	return best
end

local function still(mind: Mind, now: number)
	become(mind, now, "Still")
	mind.dwell, mind.knocks, mind.drowsy, mind.goal = {}, 0, false, nil
	mind.boredAt = now + mind.random:NextNumber(HauntedHouse.Bored[1], HauntedHouse.Bored[2])
end

local function sleep(mind: Mind, now: number)
	become(mind, now, "Sleep")
	mind.until_ = now + Huge.House.sleep
	mind.slept += 1
	mind.knocks, mind.drowsy, mind.dwell = 0, false, {}
end

local function away(mind: Mind, now: number)
	become(mind, now, "Away")
	mind.until_ = now + mind.random:NextNumber(HauntedHouse.Away[1], HauntedHouse.Away[2])
	mind.side, mind.dwell, mind.knocks, mind.drowsy = nil, {}, 0, false
end

-- Somebody knocks at the door, from outside or inside. Who may do that is for HugeService to say. Gives how many knocks are left.
function HauntedHouse.knock(mind: Mind, now: number): number?
	if mind.mode ~= "Still" and mind.mode ~= "Stir" and mind.mode ~= "Walk" and mind.mode ~= "Carry" or mind.drowsy then
		return nil
	end
	mind.knocks = if now - mind.knockAt > Huge.House.window then 1 else mind.knocks + 1
	mind.knockAt = now
	if mind.knocks >= Huge.House.knocks then
		if mind.mode == "Walk" or mind.mode == "Carry" then -- it sets everybody down and then itself
			mind.drowsy = true
			toss(mind)
		else
			sleep(mind, now)
		end
		return 0
	end
	return Huge.House.knocks - mind.knocks
end

-- One step of its walk. Two feet across from each other come down, and not on anybody if there is another way.
local function stride(mind: Mind, world: Common.World)
	local now, row, goal = world.now, Huge.House, mind.goal :: Common.Point
	local gap = Common.far(mind, goal)
	local long = math.min(row.pace, gap)
	local want = math.atan2(goal.x - mind.x, goal.z - mind.z)
	for try = 0, 12 do
		local way = want + math.ceil(try / 2) * math.rad(25) * (if try % 2 == 0 then 1 else -1)
		local x, z = mind.x + math.sin(way) * long, mind.z + math.cos(way) * long
		local ok = (math.sqrt(x * x + z * z) >= HauntedHouse.Far) and Common.inside(mind.field, x, z, 12)
		local put = {}
		for _, pair in if mind.foot > 0 then { { 1, 1 }, { -1, -1 } } else { { 1, -1 }, { -1, 1 } } do
			local foot = HauntedHouse.leg(mind, x, z, way, pair)
			ok = ok and (mind.stuck >= 5 or not Common.crowd(world, foot.x, foot.z, row.foot + 5, mind.riders))
			table.insert(put, foot)
		end
		if ok then
			mind.x, mind.z = x, z
			mind.yaw += math.clamp(Common.wrap(way - mind.yaw), -0.9, 0.9)
			for i, foot in put do
				mind.legs[if mind.foot > 0 then i else i + 2] = foot
				table.insert(mind.strikes, { kind = "Tread", x = foot.x, z = foot.z, radius = row.foot, lands = now + row.tread, hurts = HauntedHouse.Hurts.Tread, why = "Trodden", foot = if mind.foot > 0 then i else i + 2 })
			end
			mind.foot, mind.stuck = -mind.foot, 0
			mind.beats += 1
			mind.nextAt = now + row.beat / Common.pace(world)
			return
		end
	end
	mind.stuck += 1 -- people all around it, or the capsule is in the way
	mind.nextAt = now + 0.5
	if mind.stuck > 10 then
		mind.goal = where(mind, world, next(mind.riders) ~= nil) or goal
	end
end

function HauntedHouse.step(mind: Mind, world: Common.World)
	local now, row, random = world.now, Huge.House, mind.random
	local dt = math.clamp(now - mind.at, 0, 0.25)
	mind.at = now
	local open, mode = mind.field.open, mind.mode
	local late = world.left ~= nil and world.left < HauntedHouse.Late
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
	if late and next(mind.riders) then
		toss(mind)
	end
	if mode == "Still" then
		mind.been[Common.cell(mind.field, mind.x, mind.z)] = now
		local door, stirs, close = HauntedHouse.door(mind), false, false
		for _, person in world.people do
			local long = mind.dwell[person.id] or 0
			local gap = Common.far(person, door)
			if person.safe then
				long = 0
			elseif HauntedHouse.within(mind, person.x, person.z) then
				long += dt / HauntedHouse.Inside
			elseif gap < HauntedHouse.Mat then
				long += dt / HauntedHouse.Linger
			else
				long = math.max(0, long - dt / 4)
			end
			mind.dwell[person.id] = long
			stirs = stirs or long >= 1
			close = close or Common.far(person, mind) < row.half + 8
		end
		if stirs and not late and now - mind.since > HauntedHouse.Grace then
			become(mind, now, "Stir")
			mind.until_ = now + row.stir
		elseif open and now >= mind.boredAt and not close then
			become(mind, now, "Stir")
			mind.until_ = now + row.stir
		elseif not open and now - mind.since > HauntedHouse.Visit and not close then
			away(mind, now)
		end
	elseif mode == "Stir" then
		if now < mind.until_ then
			return
		end
		mind.riders, mind.dwell = {}, {}
		for _, person in world.people do
			if not late and not person.safe and HauntedHouse.within(mind, person.x, person.z) then
				mind.riders[person.id] = true
				table.insert(mind.boards, person.id)
			end
		end
		local ride = next(mind.riders) ~= nil
		if not open then
			if ride then
				become(mind, now, "Carry")
				mind.until_ = now + HauntedHouse.Carry
			else
				away(mind, now)
			end
			return
		end
		mind.goal = where(mind, world, ride)
		if not mind.goal then
			toss(mind)
			still(mind, now)
			return
		end
		mind.beats, mind.nextAt, mind.stuck = 0, now + 0.6, 0
		become(mind, now, "Walk")
	elseif mode == "Carry" then
		if now >= mind.until_ or mind.drowsy then
			local drowsy = mind.drowsy
			toss(mind)
			if drowsy then
				sleep(mind, now)
			else
				away(mind, now)
			end
		end
	elseif mode == "Walk" then
		if now < mind.nextAt then
			return
		end
		local goal = mind.goal :: Common.Point
		if (mind.beats >= MOST or mind.drowsy) and not mind.side then -- to the nearest spot, whatever it wanted
			local near = Common.far(mind, goal)
			for _, spot in mind.spots do
				if Common.far(spot, mind) < near then
					goal, near = spot, Common.far(spot, mind)
				end
			end
			mind.goal = goal
		end
		if next(mind.riders) and mind.beats >= HauntedHouse.Ride then
			toss(mind)
		end
		if Common.far(mind, goal) < 1 or mind.beats > MOST * 2 then
			toss(mind)
			mind.x, mind.z = goal.x, goal.z
			face(mind, world)
			feet(mind)
			table.insert(mind.strikes, { kind = "Sit", x = goal.x, z = goal.z, radius = row.bottom, lands = now + row.sit, hurts = HauntedHouse.Hurts.Sit, why = "SatOn" })
			become(mind, now, "Sit")
			mind.until_ = now + row.sit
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
			if open then
				still(mind, now)
			else
				away(mind, now)
			end
		end
	elseif mode == "Away" then
		if now < mind.until_ or #mind.field.sides == 0 or #world.people == 0 then
			return
		end
		local best, bestScore = 1, math.huge
		for i, side in mind.field.sides do
			local score = random:NextNumber(0, 70) + (if i == mind.last then 200 else 0)
			for _, person in world.people do
				score += if person.safe then 0 else Common.far(side, person) / #world.people
			end
			if score < bestScore then
				best, bestScore = i, score
			end
		end
		local side = mind.field.sides[best]
		mind.side, mind.last = side, best
		mind.x, mind.z = side.x + side.outX * (row.half + 1), side.z + side.outZ * (row.half + 1)
		mind.yaw = math.atan2(-side.outX, -side.outZ)
		feet(mind)
		table.insert(mind.strikes, { kind = "Lean", x = side.x, z = side.z, radius = 8, lands = now + 2, hurts = HauntedHouse.Hurts.Lean, why = "SatOn" })
		become(mind, now, "Lean")
		mind.until_ = now + 2
	elseif mode == "Lean" and now >= mind.until_ then
		still(mind, now)
	end
end

-- Something heavy hit its feet. It drops whom it carries, or forgets that it wanted to get up.
HauntedHouse.Flinch = 6
function HauntedHouse.flinch(mind: Mind, now: number, x: number, z: number, radius: number, seconds: number): boolean
	if (mind.mode ~= "Walk" and mind.mode ~= "Stir") or now < mind.flinchAt or Common.far(mind, { x = x, z = z }) > radius + Huge.House.half + 2 then
		return false
	end
	mind.flinchAt = now + seconds + HauntedHouse.Flinch
	if mind.mode == "Walk" then
		toss(mind)
		mind.nextAt = math.max(mind.nextAt, now + seconds)
	else
		still(mind, now)
	end
	return true
end

return HauntedHouse
