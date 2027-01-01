--!strict
-- The sky whale. It swims through the air over the whole map, and it is hungry for anything with a roof on it. Where the swirl turns on
-- the ground it breathes in, and whatever is there goes up: furniture, whole houses, and people. Tiles that stick to its belly come
-- loose over whoever is under it, and now and then it blows out of its back what it has eaten.
-- Inside is a room with everything it ate, armchairs and a lamp. Nobody is eaten, they are guests, and after a while it lets them down.
-- The way to beat it is in there: a pepper mill. Three turns of it, and it has to sneeze. Everything and everybody comes out at once, and
-- it floats about with the hiccups until it feels better.
-- In a building it lifts the roof off and puts its mouth to the hole. Pure rules in map space, see HugeHands.SkyWhale.
-- Modes: Swim, Suck, Sneeze (it is about to), Dizzy. In a building also Away and Peek.
local Common = require(script.Parent.Common)
local Huge = require(game:GetService("ReplicatedStorage").Run.Huge)

local SkyWhale = {}
local RULES = Huge.Whale

SkyWhale.Far = 62 -- its middle stays this far from the capsule
SkyWhale.Speed = 10.5
SkyWhale.Hurts = { Inhale = 10, Crumb = 26, Spout = 34 }
SkyWhale.Sucks = { 7, 11 } -- seconds between two breaths
SkyWhale.Reach = 46 -- how far from its middle it can put its mouth
SkyWhale.Inhale = { thing = 8, person = 10.5, house = 14 } -- how wide the swirl is
SkyWhale.Crumb = { every = { 3.5, 5.5 }, warn = 1.8, radius = 5, reach = 34 }
SkyWhale.Spouts = { 19, 27 }
SkyWhale.Most = 8 -- so many things fit in there
SkyWhale.Late = 25 -- with fewer seconds left than this nobody is taken in
SkyWhale.Away, SkyWhale.Visit = { 7, 12 }, 44

export type Mind = {
	x: number, z: number, yaw: number, mode: string, since: number, until_: number, strikes: { any }, tosses: { any }, takes: { any }, random: any, field: Common.Field, been: { [number]: number },
	riders: { [any]: number }, belly: { string }, goal: Common.Point?, goalAt: number, company: boolean, suckAt: number, crumbAt: number, spoutAt: number, meal: any, mouth: Common.Point?, turns: number, turnAt: number, sneezes: number, at: number, flinchAt: number, hole: Common.Point?, leaveAt: number,
}

-- Fields that are times, for HugeService.Open.
SkyWhale.Clocks = { "goalAt", "suckAt", "crumbAt", "spoutAt" }

function SkyWhale.new(field: Common.Field, seed: number, wait: number): Mind
	local random = Random.new(seed * 29 + 11)
	return {
		x = random:NextNumber(field.left + 30, field.right - 30), z = random:NextNumber(math.max(SkyWhale.Far + 20, field.far * 0.5), field.far - 24), yaw = random:NextNumber(0, 6), mode = if field.open then "Swim" else "Away", since = 0, until_ = wait,
		strikes = {}, tosses = {}, takes = {}, random = random, field = field, been = {}, riders = {}, belly = { "Chair" }, goal = nil, goalAt = 0, company = false,
		suckAt = wait + 3, crumbAt = wait + 5, spoutAt = wait + 22, meal = nil, mouth = nil, turns = 0, turnAt = 0, sneezes = 0, at = 0, flinchAt = 0, hole = nil, leaveAt = 0,
	}
end

-- It comes in the middle of a contract: not over somebody's head.
function SkyWhale.apart(mind: Mind, crew: { Common.Point })
	local field, list = mind.field, {}
	for x = field.left + 26, field.right - 26, 16 do
		for z = 26, field.far - 22, 16 do
			if field.open and x * x + z * z > (SkyWhale.Far + 4) ^ 2 then
				table.insert(list, { x = x, z = z })
			end
		end
	end
	local spot = Common.lonely(list, crew)
	if spot then
		mind.x, mind.z = spot.x, spot.z
	end
end

local function become(mind: Mind, now: number, mode: string)
	mind.mode, mind.since = mode, now
end

local function later(mind: Mind, now: number, span: { number }): number
	return now + mind.random:NextNumber(span[1], span[2])
end

-- Somebody comes out again, and stands under it somewhere.
local function out(mind: Mind, id: any, avoid: { Common.Point })
	if not mind.riders[id] then
		return
	end
	mind.riders[id] = nil
	local to = Common.landing(mind.field, mind.random, mind, 5, 30, avoid, 12) or Common.anywhere(mind.field, mind, 3) or { x = 0, z = 30 }
	table.insert(avoid, to)
	table.insert(mind.tosses, { id = id, x = to.x, z = to.z })
end

local function all(mind: Mind, avoid: { Common.Point }?)
	local taken = avoid or {}
	for id in table.clone(mind.riders) do
		out(mind, id, taken)
	end
end

-- Somebody in the swirl goes up. Whether there is room for them. left: seconds until the doors shut.
function SkyWhale.board(mind: Mind, now: number, id: any, left: number?): boolean
	local count = 0
	for _ in mind.riders do
		count += 1
	end
	if mind.riders[id] or count >= RULES.seats or (mind.mode ~= "Suck" and mind.mode ~= "Swim") or (left and left < SkyWhale.Late) then
		return false
	end
	mind.riders[id] = now
	return true
end

-- Whoever has seen enough.
function SkyWhale.off(mind: Mind, id: any)
	out(mind, id, {})
end

-- One turn of the pepper mill. Gives how many more it takes.
function SkyWhale.grind(mind: Mind, now: number, id: any): number?
	local since = mind.riders[id]
	if not since or now < since + RULES.rise or mind.mode == "Sneeze" or mind.mode == "Dizzy" or now < mind.turnAt + 0.3 then
		return nil
	end
	mind.turns = if now - mind.turnAt > RULES.window then 1 else mind.turns + 1
	mind.turnAt = now
	if mind.turns >= RULES.turns then
		mind.turns, mind.meal, mind.mouth = 0, nil, nil
		become(mind, now, "Sneeze")
		mind.until_ = now + RULES.sneeze
		return 0
	end
	return RULES.turns - mind.turns
end

-- The nearest one who is no safer than anybody else.
local function nearest(mind: Mind, world: Common.World, at: Common.Point, reach: number): Common.Person?
	local best, near = nil :: Common.Person?, reach
	for _, person in world.people do
		local gap = Common.far(person, at)
		if not person.safe and person.z < 380 and gap < near and math.sqrt(person.x ^ 2 + person.z ^ 2) >= Common.Near then
			best, near = person, gap
		end
	end
	return best
end

-- What it blows out comes down in rings: one at whoever is near, the others anywhere. Gives where.
local function spout(mind: Mind, world: Common.World, count: number, aimed: boolean): { Common.Point }
	local list = {}
	for i = 1, math.min(count, #mind.belly) do
		local what = table.remove(mind.belly, 1) :: string
		local radius = if what == "House" then 9.5 else 6.5
		local person = if aimed and i <= 2 then world.people[(i - 1) % math.max(1, #world.people) + 1] else nil
		local spot: Common.Point? = nil
		if person and not person.safe and Common.far(person, mind) < 70 then
			spot = { x = person.x + person.vx * 1.5, z = person.z + person.vz * 1.5 }
		else
			spot = Common.landing(mind.field, mind.random, mind, 12, 48, list, 14)
		end
		if spot and Common.inside(mind.field, spot.x, spot.z, 2) and Common.clear(spot.x, spot.z, radius) then
			table.insert(list, spot)
			table.insert(mind.strikes, { kind = "Spout", x = spot.x, z = spot.z, radius = radius, lands = world.now + 2.3 + #list * 0.25, hurts = SkyWhale.Hurts.Spout, why = "WhaleSpout", fromX = mind.x, fromZ = mind.z, foot = 0, holds = what })
		end
	end
	return list
end

local function swim(mind: Mind, world: Common.World, dt: number)
	local now = world.now
	local goal = mind.goal
	if not goal or now >= mind.goalAt or Common.far(goal, mind) < 8 then
		mind.company = mind.random:NextNumber() < 0.65
		local friend = if mind.company then nearest(mind, world, mind, 400) else nil -- more often than not towards somebody
		goal = if friend then { x = friend.x, z = friend.z } else Common.somewhere(mind.field, mind.been, now, mind.random, mind, SkyWhale.Far + 4, 24)
		mind.goal, mind.goalAt = goal, now + 20
	end
	local to = goal :: Common.Point
	local want = math.atan2(to.x - mind.x, to.z - mind.z)
	local yaw = mind.yaw + math.clamp(Common.wrap(want - mind.yaw), -0.9 * dt, 0.9 * dt)
	local x, z, way = Common.go(mind.field, mind, yaw, want, SkyWhale.Speed * Common.pace(world) * dt, SkyWhale.Far, 18)
	if x == mind.x and z == mind.z then
		mind.goalAt = 0
	end
	mind.x, mind.z = x, z
	mind.yaw += math.clamp(Common.wrap(way - mind.yaw), -1.6 * dt, 1.6 * dt) -- a long body does not jump round
	mind.been[Common.cell(mind.field, x, z)] = now
end

-- It opens its mouth over somebody, or over something with a roof.
local function suck(mind: Mind, world: Common.World)
	local now, random, late = world.now, mind.random, world.left ~= nil and world.left < SkyWhale.Late
	local reach = if mind.hole then 17 else SkyWhale.Reach
	local person = if late then nil else nearest(mind, world, mind, if mind.hole then 40 else reach)
	local meal = if #mind.belly < SkyWhale.Most then Common.prize(mind.field, world, random, mind, reach, 16, 13, mind.field.open) else nil
	if person and meal and random:NextNumber() < 0.35 then
		person = nil
	end
	local x, z, radius
	if person then
		local lead = random:NextNumber(0.3, RULES.suck) -- sometimes it guesses right where somebody will be
		x, z, radius, meal = person.x + person.vx * lead, person.z + person.vz * lead, SkyWhale.Inhale.person, nil
		local gap = Common.far({ x = x, z = z }, mind)
		if gap > reach then
			x, z = mind.x + (x - mind.x) / gap * reach, mind.z + (z - mind.z) / gap * reach
		end
	elseif meal then
		x, z, radius = meal.x, meal.z, if meal.house then SkyWhale.Inhale.house else SkyWhale.Inhale.thing
	end
	if not x or not Common.clear(x, z, radius) or not Common.inside(mind.field, x, z, 1) then
		mind.suckAt = now + 2
		return
	end
	become(mind, now, "Suck")
	mind.until_ = now + RULES.suck
	mind.meal, mind.mouth = meal, { x = x, z = z }
	mind.suckAt = later(mind, now + RULES.suck, SkyWhale.Sucks)
	table.insert(mind.strikes, { kind = "Inhale", x = x, z = z, radius = radius, lands = now + RULES.suck, lasts = 0, hurts = SkyWhale.Hurts.Inhale, why = "Inhaled" })
end

local function crumb(mind: Mind, world: Common.World)
	local now, rules = world.now, SkyWhale.Crumb
	mind.crumbAt = now + mind.random:NextNumber(rules.every[1], rules.every[2]) / Common.pace(world)
	local person = nearest(mind, world, mind, rules.reach)
	if not person then
		return
	end
	local lead = mind.random:NextNumber(0.5, rules.warn)
	local x, z = person.x + person.vx * lead, person.z + person.vz * lead
	if Common.clear(x, z, rules.radius) and Common.inside(mind.field, x, z, 1) then
		table.insert(mind.strikes, { kind = "Crumb", x = x, z = z, radius = rules.radius, lands = now + rules.warn, hurts = SkyWhale.Hurts.Crumb, why = "WhaleCrumb" })
	end
end

local function away(mind: Mind, now: number)
	all(mind)
	become(mind, now, "Away")
	mind.until_ = later(mind, now, SkyWhale.Away)
	mind.hole, mind.meal, mind.mouth = nil, nil, nil
end

-- Over which head to lift the roof off.
local function above(mind: Mind, world: Common.World): Common.Point?
	local person = nearest(mind, world, mind, 400)
	local from: Common.Point = person or { x = (mind.field.left + mind.field.right) / 2, z = mind.field.far * 0.6 }
	for try = 1, 6 do
		local spot = Common.landing(mind.field, mind.random, from, if person then 4 else 0, 14 + try * 6)
		if spot and math.sqrt(spot.x ^ 2 + spot.z ^ 2) >= Common.Near + 14 then
			return spot
		end
	end
	return nil
end

function SkyWhale.step(mind: Mind, world: Common.World)
	local now, mode, open = world.now, mind.mode, mind.field.open
	local dt = math.clamp(now - mind.at, 0, 0.25)
	mind.at = now
	for id in table.clone(mind.riders) do -- somebody left the game
		local here = false
		for _, person in world.people do
			here = here or person.id == id
		end
		if not here then
			mind.riders[id] = nil
		end
	end
	if world.left and world.left < SkyWhale.Late - 8 then
		all(mind)
	end
	if mode == "Away" then
		if now < mind.until_ or #world.people == 0 then
			return
		end
		local spot = above(mind, world)
		if not spot then
			mind.until_ = now + 5
			return
		end
		mind.x, mind.z, mind.hole = spot.x, spot.z, spot
		table.insert(mind.strikes, { kind = "Peek", x = spot.x, z = spot.z, radius = 14, lands = now + 2.4, hurts = 0, why = "", lasts = SkyWhale.Visit - 2.4 })
		become(mind, now, "Peek")
		mind.until_, mind.leaveAt = now + 2.4, now + SkyWhale.Visit
		return
	elseif mode == "Peek" then
		if now >= mind.until_ then
			become(mind, now, "Swim")
			mind.suckAt, mind.crumbAt, mind.spoutAt = now + 2, now + 1, now + 15
		end
		return
	elseif mode == "Sneeze" then
		if now >= mind.until_ then
			mind.sneezes += 1
			all(mind, spout(mind, world, SkyWhale.Most, false)) -- everything, and nobody where something comes down
			table.clear(mind.belly)
			become(mind, now, "Dizzy")
			mind.until_ = now + RULES.dizzy
		end
		return
	elseif mode == "Dizzy" then
		if now >= mind.until_ then
			if open then
				become(mind, now, "Swim")
				mind.suckAt, mind.crumbAt, mind.spoutAt = now + 4, now + 6, later(mind, now, SkyWhale.Spouts)
			else
				away(mind, now)
			end
		end
		return
	end
	for id, since in table.clone(mind.riders) do
		if now >= since + RULES.stay then
			out(mind, id, {})
		end
	end
	if mode == "Suck" then
		if now >= mind.until_ then
			local meal = mind.meal
			if meal then
				table.insert(mind.takes, meal)
				table.insert(mind.belly, if meal.house then "House" else "Thing")
			end
			mind.meal, mind.mouth = nil, nil
			become(mind, now, "Swim")
		end
		return
	end
	if now < mind.until_ and mind.sneezes == 0 and mind.since == 0 and open then
		return -- it is not here yet
	end
	if open then
		swim(mind, world, dt)
	elseif now >= mind.leaveAt and next(mind.riders) == nil then
		away(mind, now)
		return
	end
	if now >= mind.spoutAt then
		mind.spoutAt = later(mind, now, SkyWhale.Spouts)
		spout(mind, world, 4, true)
	elseif now >= mind.suckAt then
		suck(mind, world)
	elseif now >= mind.crumbAt then
		crumb(mind, world)
	end
end

-- Something heavy flew up against its belly. It has to burp, and the next breath takes longer.
SkyWhale.Flinch = 7
function SkyWhale.flinch(mind: Mind, now: number, x: number, z: number, radius: number, seconds: number): boolean
	if mind.mode ~= "Swim" or now < mind.flinchAt or Common.far(mind, { x = x, z = z }) > radius + 16 then
		return false
	end
	mind.flinchAt = now + seconds + SkyWhale.Flinch
	mind.suckAt, mind.crumbAt = math.max(mind.suckAt, now + seconds + 4), math.max(mind.crumbAt, now + seconds + 3)
	all(mind)
	return true
end

return SkyWhale
