--!strict
-- The sandworm. Nobody sees it, only the hill of earth that it pushes along, and that steers for footsteps. Running is heard from far
-- away, walking from nearer, and whoever stands still or sneaks is not there at all: it goes on to where they would be by now. Then the
-- ground trembles, a ring shows where it comes up and another one where it goes down, and everything in the first one is gone.
-- So: stand still, let the hill pass, or throw something and let it have that. Pure rules in map space, see HugeService.
-- Modes: Deep (nothing to see), Roam, Hunt, Rise (the ring is there), Arc (in the air).
local Common = require(script.Parent.Common)
local Huge = require(game:GetService("ReplicatedStorage").Run.Huge)

local Sandworm = {}

Sandworm.Pace, Sandworm.Chase = 10, 17.6 -- studs a second. Slower than somebody who runs, faster than somebody who walks
Sandworm.Turn, Sandworm.Sharp = 0.9, 1.6 -- how far it turns in a second, and after somebody
Sandworm.Rest = { 7, 12 } -- seconds it stays deep, and longer in a building
Sandworm.Keen = 1.6 -- seconds it goes on towards where somebody would be by now
Sandworm.Long = 14 -- it never follows one trail longer than this
Sandworm.Tour = 34 -- seconds of wandering before it goes deep again
Sandworm.Meal = { 25, 60 } -- seconds between two things it eats because it likes them
Sandworm.Hurts = { Erupt = 40, Dive = 25 }
Sandworm.Leap = { 42, 60 } -- how far its jump goes
Sandworm.Margin = 8

export type Mind = {
	x: number, z: number, yaw: number, mode: string, since: number, until_: number, strikes: { any }, random: any, field: Common.Field, been: { [number]: number },
	goal: Common.Point?, trail: any, to: Common.Point?, meal: Common.Meal?, mealAt: number, heardAt: number, still: number, flinchAt: number, fooled: number, mine: { Common.Point }, at: number, decoy: boolean, bursts: number,
}

function Sandworm.new(field: Common.Field, seed: number, wait: number): Mind
	local random = Random.new(seed * 7 + 3)
	local mind: Mind = {
		x = 0, z = field.far * 0.7, yaw = math.pi, mode = "Deep", since = 0, until_ = wait, strikes = {}, random = random, field = field, been = {},
		goal = nil, trail = nil, to = nil, meal = nil, mealAt = wait + random:NextNumber(Sandworm.Meal[1], Sandworm.Meal[2]), heardAt = 0, still = 0, flinchAt = 0, fooled = 0, mine = {}, at = 0, decoy = false, bursts = 0,
	}
	local start = Common.somewhere(field, {}, 0, random, { x = 0, z = 0 }, 60, 14)
	mind.x, mind.z = start.x, start.z
	return mind
end

local function become(mind: Mind, now: number, mode: string)
	mind.mode, mind.since = mode, now
end

-- May it come up or go down here? On the ground storey, out of the way of the capsule, and not through solid rock.
function Sandworm.soft(field: Common.Field, x: number, z: number, radius: number): boolean
	if not Common.clear(x, z, radius) or not Common.inside(field, x, z, if field.open then 6 else 3) or Common.firm(field, x, z, radius) then
		return false
	end
	for _, room in field.rooms do
		local box = room.box
		if math.abs(x - box.x) <= box.w / 2 and math.abs(z - box.z) <= box.d / 2 then
			return true
		end
	end
	return false
end

local function rest(mind: Mind, now: number, world: Common.World)
	become(mind, now, "Deep")
	mind.until_ = now + mind.random:NextNumber(Sandworm.Rest[1], Sandworm.Rest[2]) * (if mind.field.open then 1 else 1.5) * (if world.rage then 0.6 else 1)
	mind.trail, mind.goal, mind.meal, mind.to = nil, nil, nil, nil
end

-- The ring. The jump goes on the way it came, or wherever else there is room.
local function rise(mind: Mind, world: Common.World, x: number, z: number): boolean
	local field, now, worm = mind.field, world.now, Huge.Worm
	if not Sandworm.soft(field, x, z, worm.gulp) then
		return false
	end
	local to: Common.Point? = nil
	for try = 0, 23 do
		local turn = mind.yaw + math.ceil(try / 2) * math.rad(28) * (if try % 2 == 0 then 1 else -1)
		local off = mind.random:NextNumber(Sandworm.Leap[1], Sandworm.Leap[2]) * (if try > 13 then 0.65 else 1)
		local tx, tz = x + math.sin(turn) * off, z + math.cos(turn) * off
		if Sandworm.soft(field, tx, tz, worm.dive) then
			to = { x = tx, z = tz }
			break
		end
	end
	if not to then
		return false
	end
	local lands = now + worm.warn / Common.pace(world) ^ 0.5
	local house = mind.meal and mind.meal.house ~= nil
	mind.x, mind.z, mind.to, mind.until_ = x, z, to, lands
	mind.yaw = math.atan2(to.x - x, to.z - z)
	table.insert(mind.strikes, { kind = "Erupt", x = x, z = z, radius = worm.gulp, lands = lands, hurts = Sandworm.Hurts.Erupt, why = "Wormed", toX = to.x, toZ = to.z, house = house })
	table.insert(mind.strikes, { kind = "Dive", x = to.x, z = to.z, radius = worm.dive, lands = lands + worm.arc, hurts = Sandworm.Hurts.Dive, why = "Dived" })
	table.insert(mind.mine, 1, { x = x, z = z })
	table.insert(mind.mine, 1, to)
	mind.mine[5] = nil
	mind.mine[5] = nil
	mind.bursts += 1
	become(mind, now, "Rise")
	return true
end

-- What is in its ears right now.
local function listen(mind: Mind, world: Common.World)
	local now = world.now
	local spot, person = Common.hear(world, mind, mind.heardAt, mind.mine)
	local trail = mind.trail
	if spot then
		if not trail then
			trail = { since = now, ahead = mind.random:NextNumber(0.1, 1.9) }
		end
		trail.x, trail.z, trail.at = spot.x, spot.z, now
		trail.vx, trail.vz = if person then person.vx else 0, if person then person.vz else 0
		trail.decoy = person == nil
		mind.trail = trail
		if person == nil then
			mind.heardAt = now -- each noise counts once
		end
		if mind.mode == "Roam" then
			mind.meal, mind.goal = nil, nil
			become(mind, now, "Hunt")
		end
	end
end

function Sandworm.step(mind: Mind, world: Common.World)
	local now = world.now
	local dt = math.clamp(now - mind.at, 0, 0.25)
	mind.at = now
	local field, random = mind.field, mind.random
	if mind.mode == "Rise" then
		if now >= mind.until_ then
			become(mind, now, "Arc")
			mind.until_ = now + Huge.Worm.arc
		end
		return
	elseif mind.mode == "Arc" then
		if now >= mind.until_ then
			local to = mind.to :: Common.Point
			mind.x, mind.z = to.x, to.z
			mind.been[Common.cell(field, mind.x, mind.z)] = now
			rest(mind, now, world)
		end
		return
	elseif mind.mode == "Deep" then
		if now >= mind.until_ then
			mind.heardAt = now
			mind.until_ = now + Sandworm.Tour
			become(mind, now, "Roam")
		end
		return
	elseif now < mind.still then
		return
	end
	mind.been[Common.cell(field, mind.x, mind.z)] = now
	listen(mind, world)
	local clear = Common.Keep + Huge.Worm.gulp + 1
	local pace = Common.pace(world)
	local goal: Common.Point
	if mind.mode == "Hunt" then
		local trail = mind.trail
		local silent = now - trail.at
		local lead = math.min(silent, Sandworm.Keen) + trail.ahead
		goal = { x = trail.x + trail.vx * lead, z = trail.z + trail.vz * lead }
		if Common.far(mind, goal) < 5 then
			mind.decoy = trail.decoy or silent > 0.5
			if rise(mind, world, goal.x, goal.z) or rise(mind, world, mind.x, mind.z) then
				if mind.decoy and not Common.crowd(world, mind.x, mind.z, Huge.Worm.gulp) then -- nobody there: it has been had
					mind.fooled += 1
				end
				return
			end
			rest(mind, now, world)
			return
		elseif silent > Sandworm.Keen + 4 or now - trail.since > Sandworm.Long then
			mind.trail, mind.goal = nil, nil
			mind.heardAt, mind.until_ = now, math.max(mind.until_, now + 8)
			become(mind, now, "Roam")
			return
		end
	else
		if now >= mind.until_ then
			rest(mind, now, world)
			return
		end
		if not mind.meal and now >= mind.mealAt then
			mind.meal = Common.prize(field, world, random, mind, 90, 14, 30, field.open and mind.bursts % 3 == 2)
			mind.mealAt = now + random:NextNumber(Sandworm.Meal[1], Sandworm.Meal[2])
		end
		local meal = mind.meal
		if meal and Common.far(mind, meal) < 4 then
			local free = not Common.crowd(world, meal.x, meal.z, 26) -- somebody came along: it lets them have their house
			if free and rise(mind, world, meal.x, meal.z) then
				return
			end
			mind.meal = nil
		end
		local to = mind.meal or mind.goal
		if not to or Common.far(mind, to) < 8 then
			to = Common.somewhere(field, mind.been, now, random, mind, clear + 8, Sandworm.Margin + 4)
			mind.goal = to
		end
		goal = to :: Common.Point
	end
	local hunting = mind.mode == "Hunt"
	local want = math.atan2(goal.x - mind.x, goal.z - mind.z)
	local most = (if hunting then Sandworm.Sharp else Sandworm.Turn) * dt * (if Common.far(mind, goal) < 22 then 3 else 1)
	local yaw = mind.yaw + math.clamp(Common.wrap(want - mind.yaw), -most, most)
	mind.x, mind.z, mind.yaw = Common.go(field, mind, yaw, want, (if hunting then Sandworm.Chase else Sandworm.Pace) * pace * dt, clear, Sandworm.Margin)
end

-- Something heavy landed on the hill. It loses the trail and lies still for a moment.
Sandworm.Flinch = 6
function Sandworm.flinch(mind: Mind, now: number, x: number, z: number, radius: number, seconds: number): boolean
	if (mind.mode ~= "Roam" and mind.mode ~= "Hunt") or now < mind.flinchAt or Common.far(mind, { x = x, z = z }) > radius + 6 then
		return false
	end
	mind.flinchAt, mind.still = now + seconds + Sandworm.Flinch, now + seconds
	mind.trail, mind.meal, mind.goal, mind.heardAt = nil, nil, nil, now + seconds
	mind.until_ = math.max(mind.until_, now + seconds + 5)
	become(mind, now, "Roam")
	return true
end

return Sandworm
