--!strict
-- The walking volcano. A mountain with two legs, a cabin on its shoulder and a very upset stomach. Wherever it puts a foot, a lake of
-- lava stays behind for a while. It burps at whoever is near, and after half a minute it cannot hold it any longer: it stops, holds its
-- belly, and throws up all over the place. After that it has to sit down, and then it does nothing to anybody.
-- It looks at whoever is nearest. That is the way to beat it: run round and round it. It stops and turns after you, its eyes begin to
-- spin, and after one whole round it is so dizzy that it falls over and sleeps. That is easiest while it sits.
-- In a building it looks in through an outer wall with one foot inside, and running to and fro before its nose does the same.
-- Pure rules in map space, see HugeHands.WalkingVolcano. Modes: Walk, Heave, Sit, Daze (it falls over), Nap. In a building also Away,
-- Lean (it comes through the wall) and Look.
local Common = require(script.Parent.Common)
local Huge = require(game:GetService("ReplicatedStorage").Run.Huge)

local WalkingVolcano = {}
local RULES = Huge.Peak

WalkingVolcano.Far = 62 -- its middle stays this far from the capsule
WalkingVolcano.Hurts = { Squash = 32, Lava = 12, Spew = 24, Sit = 34, Lean = 30 }
WalkingVolcano.Full = { 20, 28 } -- seconds until it has to throw up
WalkingVolcano.Lake = { step = 7.5, spew = 6, lasts = 12 }
WalkingVolcano.Burps = { 4.5, 7 }
WalkingVolcano.Burp = 52 -- how far it burps
WalkingVolcano.Spew = { count = 6, warn = 1.9, gap = 0.3, least = 17, most = 54 }
WalkingVolcano.See = 50 -- whom it looks at
WalkingVolcano.Tired = 26 -- seconds after which it has had enough of somebody who runs round it
WalkingVolcano.Away, WalkingVolcano.Visit = { 8, 13 }, 17
local FULL = math.pi * 2
local STANDS = 15 -- how far outside of the wall it stands

export type Mind = {
	x: number, z: number, yaw: number, mode: string, since: number, until_: number, strikes: { any }, random: any, field: Common.Field, been: { [number]: number },
	goal: Common.Point?, goalAt: number, legs: { Common.Point }, foot: number, nextAt: number, fullAt: number, burpAt: number, stuck: number, steps: number,
	eye: any, bearing: number?, turned: number, spinAt: number, rest: number, naps: number, side: Common.Side?, last: number, at: number, flinchAt: number,
}

-- Fields that are times, for HugeService.Open.
WalkingVolcano.Clocks = { "goalAt", "nextAt", "fullAt", "burpAt" }

function WalkingVolcano.leg(x: number, z: number, yaw: number, across: number): Common.Point
	return { x = x + math.cos(yaw) * across * RULES.side, z = z - math.sin(yaw) * across * RULES.side }
end

local function feet(mind: Mind)
	for i, across in { 1, -1 } do
		mind.legs[i] = WalkingVolcano.leg(mind.x, mind.z, mind.yaw, across)
	end
end

function WalkingVolcano.new(field: Common.Field, seed: number, wait: number): Mind
	local random = Random.new(seed * 31 + 5)
	local mind: Mind = {
		x = random:NextNumber(field.left + 30, field.right - 30), z = random:NextNumber(math.max(WalkingVolcano.Far + 20, field.far * 0.5), field.far - 24), yaw = math.pi, mode = if field.open then "Walk" else "Away", since = 0, until_ = wait,
		strikes = {}, random = random, field = field, been = {}, goal = nil, goalAt = 0, legs = {}, foot = 1, nextAt = wait, fullAt = wait + random:NextNumber(WalkingVolcano.Full[1], WalkingVolcano.Full[2]), burpAt = wait + 5, stuck = 0, steps = 0,
		eye = nil, bearing = nil, turned = 0, spinAt = 0, rest = 0, naps = 0, side = nil, last = 0, at = 0, flinchAt = 0,
	}
	feet(mind)
	return mind
end

-- It comes in the middle of a contract: not on somebody.
function WalkingVolcano.apart(mind: Mind, crew: { Common.Point })
	local field, list = mind.field, {}
	for x = field.left + 26, field.right - 26, 16 do
		for z = 26, field.far - 22, 16 do
			if field.open and x * x + z * z > (WalkingVolcano.Far + 4) ^ 2 then
				table.insert(list, { x = x, z = z })
			end
		end
	end
	local spot = Common.lonely(list, crew)
	if spot then
		mind.x, mind.z = spot.x, spot.z
		feet(mind)
	end
end

local function become(mind: Mind, now: number, mode: string)
	mind.mode, mind.since = mode, now
end

local function later(mind: Mind, now: number, span: { number }): number
	return now + mind.random:NextNumber(span[1], span[2])
end

-- Lava stays where something hot landed.
local function lake(mind: Mind, x: number, z: number, radius: number, lands: number)
	table.insert(mind.strikes, { kind = "Lava", x = x, z = z, radius = radius, lands = lands, lasts = WalkingVolcano.Lake.lasts, hurts = WalkingVolcano.Hurts.Lava, why = "LavaLake" })
end

-- One mouthful, over there.
local function spew(mind: Mind, x: number, z: number, lands: number): boolean
	local radius = WalkingVolcano.Lake.spew
	if not Common.inside(mind.field, x, z, 2) or not Common.clear(x, z, radius) or (not mind.field.open and not Common.stand(mind.field, x, z)) then
		return false
	end
	table.insert(mind.strikes, { kind = "Spew", x = x, z = z, radius = radius, lands = lands, hurts = WalkingVolcano.Hurts.Spew, why = "Spewed", fromX = mind.x, fromZ = mind.z })
	lake(mind, x, z, radius, lands + 0.1)
	return true
end

-- Where its belly is for whoever is in there with its foot.
local function front(mind: Mind): Common.Point
	local side = mind.side
	return if side then { x = side.x - side.outX * 10, z = side.z - side.outZ * 10 } else mind
end
WalkingVolcano.front = front

local function nearest(mind: Mind, world: Common.World, reach: number): Common.Person?
	local best, near = nil :: Common.Person?, reach
	for _, person in world.people do
		local gap = Common.far(person, mind)
		if not person.safe and person.z < 380 and gap < near and math.sqrt(person.x ^ 2 + person.z ^ 2) >= 30 then
			best, near = person, gap
		end
	end
	return best
end

-- It looks after somebody who runs round it. Gives whether it has had too much of that.
local function spin(mind: Mind, world: Common.World, dt: number): boolean
	local now, who = world.now, nil :: Common.Person?
	for _, person in world.people do -- the same one, as long as they are near
		if person.id == mind.eye and not person.safe and Common.far(person, mind) < WalkingVolcano.See + 4 then
			who = person
		end
	end
	if not who or now < mind.rest then
		who = if now < mind.rest then nil else nearest(mind, world, WalkingVolcano.See)
		mind.eye, mind.bearing = if who then who.id else nil, nil
	end
	local ease = math.exp(-dt / 7)
	if not who then
		mind.turned *= ease
		return false
	end
	local bearing = math.atan2(who.x - mind.x, who.z - mind.z)
	local by = if mind.bearing then Common.wrap(bearing - mind.bearing) else 0
	mind.bearing = bearing
	if math.abs(by) < 0.15 * dt then -- they stand still, and its head clears
		mind.turned *= ease
	elseif mind.field.open then
		mind.turned += by
	else -- nobody can run round it there
		mind.turned += math.abs(by)
	end
	local share = math.abs(mind.turned) / FULL
	if share < 0.2 then
		mind.spinAt = now
	elseif now - mind.spinAt > WalkingVolcano.Tired then -- it looks somewhere else for a while
		mind.turned, mind.rest, mind.eye = 0, now + 9, nil
	end
	return share >= (if mind.field.open then RULES.rounds else RULES.fro)
end

function WalkingVolcano.share(mind: Mind): number -- how dizzy it is, 0 to 1
	return math.clamp(math.abs(mind.turned) / FULL / (if mind.field.open then RULES.rounds else RULES.fro), 0, 1)
end

local function daze(mind: Mind, now: number)
	become(mind, now, "Daze")
	mind.until_ = now + RULES.daze
	mind.turned, mind.eye, mind.bearing = 0, nil, nil
	local at = front(mind)
	if Common.clear(at.x, at.z, if mind.side then 8 else RULES.bottom) then
		table.insert(mind.strikes, { kind = "Sit", x = at.x, z = at.z, radius = if mind.side then 8 else RULES.bottom, lands = now + RULES.daze, hurts = WalkingVolcano.Hurts.Sit, why = "PeakSat", hush = true })
	end
end

local function sit(mind: Mind, now: number)
	become(mind, now, "Sit")
	mind.until_ = now + RULES.sit + RULES.rest
	if not mind.side then
		table.insert(mind.strikes, { kind = "Sit", x = mind.x, z = mind.z, radius = RULES.bottom, lands = now + RULES.sit, hurts = WalkingVolcano.Hurts.Sit, why = "PeakSat" })
	end
end

-- All of it at once: one at everybody who is near, the others anywhere around it.
local function vomit(mind: Mind, world: Common.World)
	local now, rules = world.now, WalkingVolcano.Spew
	local list, at = {}, front(mind)
	for _, person in world.people do
		if not person.safe and person.z < 380 and Common.far(person, at) < rules.most + 12 and #list < 4 then
			local lead = mind.random:NextNumber(0.4, rules.warn)
			table.insert(list, { x = person.x + person.vx * lead, z = person.z + person.vz * lead })
		end
	end
	for _ = 1, 40 do
		if #list >= rules.count then
			break
		end
		local spot = Common.landing(mind.field, mind.random, at, if mind.side then 4 else rules.least, if mind.side then 40 else rules.most, list, 13)
		if spot then
			table.insert(list, spot)
		end
	end
	for i, spot in list do
		spew(mind, spot.x, spot.z, now + rules.warn + (i - 1) * rules.gap)
	end
end

local function burp(mind: Mind, world: Common.World, reach: number)
	local now = world.now
	mind.burpAt = later(mind, now, WalkingVolcano.Burps)
	local person = nearest(mind, world, reach)
	if person then
		local lead = mind.random:NextNumber(0.3, WalkingVolcano.Spew.warn)
		spew(mind, person.x + person.vx * lead, person.z + person.vz * lead, now + WalkingVolcano.Spew.warn)
	end
end

local function goal(mind: Mind, world: Common.World): Common.Point
	local now, old = world.now, mind.goal
	if old and now < mind.goalAt and Common.far(old, mind) > 14 then
		return old
	end
	local heard = Common.hear(world, mind, now - 2)
	local new = if heard and mind.random:NextNumber() < 0.5 then heard else Common.somewhere(mind.field, mind.been, now, mind.random, mind, WalkingVolcano.Far + 4, 24)
	mind.goal, mind.goalAt = new, now + 16
	return new
end

local function stride(mind: Mind, world: Common.World)
	local now, to = world.now, goal(mind, world)
	local want = math.atan2(to.x - mind.x, to.z - mind.z)
	for try = 0, 12 do
		local way = want + math.ceil(try / 2) * math.rad(25) * (if try % 2 == 0 then 1 else -1)
		local x, z = mind.x + math.sin(way) * RULES.pace, mind.z + math.cos(way) * RULES.pace
		local foot = WalkingVolcano.leg(x, z, way, mind.foot)
		if math.sqrt(x * x + z * z) >= WalkingVolcano.Far and Common.inside(mind.field, x, z, 16) and (mind.stuck >= 5 or not Common.crowd(world, foot.x, foot.z, RULES.foot + 3)) then
			mind.x, mind.z = x, z
			mind.yaw += math.clamp(Common.wrap(way - mind.yaw), -0.8, 0.8)
			local which, lands = if mind.foot > 0 then 1 else 2, now + RULES.tread
			mind.legs[which] = foot
			table.insert(mind.strikes, { kind = "Squash", x = foot.x, z = foot.z, radius = RULES.foot, lands = lands, hurts = WalkingVolcano.Hurts.Squash, why = "PeakStep", foot = which })
			lake(mind, foot.x, foot.z, WalkingVolcano.Lake.step, lands + 0.1)
			mind.foot, mind.stuck = -mind.foot, 0
			mind.steps += 1
			mind.nextAt = now + RULES.beat / Common.pace(world)
			mind.been[Common.cell(mind.field, x, z)] = now
			return
		end
	end
	mind.stuck += 1
	mind.nextAt = now + 0.5
	mind.goalAt = 0
end

local function away(mind: Mind, now: number)
	become(mind, now, "Away")
	mind.until_ = later(mind, now, WalkingVolcano.Away)
	mind.side, mind.turned, mind.eye, mind.bearing = nil, 0, nil, nil
end

function WalkingVolcano.step(mind: Mind, world: Common.World)
	local now, mode, open = world.now, mind.mode, mind.field.open
	local dt = math.clamp(now - mind.at, 0, 0.25)
	mind.at = now
	if mode == "Away" then
		if now < mind.until_ or #world.people == 0 then
			return
		end
		local i = Common.side(mind.field, world, mind.random, mind.last)
		if not i then
			mind.until_ = now + 5
			return
		end
		local side = mind.field.sides[i]
		mind.last, mind.side = i, side
		mind.x, mind.z, mind.yaw = side.x + side.outX * STANDS, side.z + side.outZ * STANDS, math.atan2(-side.outX, -side.outZ)
		feet(mind)
		table.insert(mind.strikes, { kind = "Lean", x = side.x, z = side.z, radius = 8, lands = now + 2.2, hurts = WalkingVolcano.Hurts.Lean, why = "PeakStep" })
		become(mind, now, "Lean")
		mind.until_ = now + 2.2
		return
	elseif mode == "Lean" then
		if now >= mind.until_ then
			become(mind, now, "Look")
			mind.fullAt, mind.burpAt, mind.nextAt, mind.turned, mind.rest = now + WalkingVolcano.Visit, now + 1, now + 2, 0, 0
		end
		return
	elseif mode == "Heave" then
		if now >= mind.until_ then
			vomit(mind, world)
			sit(mind, now)
		end
		return
	elseif mode == "Daze" then
		if now >= mind.until_ then
			become(mind, now, "Nap")
			mind.until_ = now + RULES.nap
			mind.naps += 1
		end
		return
	elseif mode == "Sit" or mode == "Nap" then
		if mode == "Sit" and spin(mind, world, dt) then -- the best moment for it: it sits there and looks after them
			daze(mind, now)
		elseif now >= mind.until_ then
			if open then
				become(mind, now, "Walk")
				mind.nextAt, mind.fullAt, mind.burpAt = now + 1, later(mind, now, WalkingVolcano.Full), now + 5
			else
				away(mind, now)
			end
		end
		return
	end
	if open and now < mind.until_ and mind.steps == 0 then
		return -- it is not here yet
	end
	if spin(mind, world, dt) then
		daze(mind, now)
		return
	end
	local share = WalkingVolcano.share(mind)
	if share > 0.2 and open then -- it turns on the spot after them
		local want = mind.bearing or mind.yaw
		mind.yaw += math.clamp(Common.wrap(want - mind.yaw), -2.4 * dt, 2.4 * dt)
		mind.nextAt, mind.burpAt = math.max(mind.nextAt, now + 0.6), math.max(mind.burpAt, now + 1.5)
		mind.fullAt = math.max(mind.fullAt, now + 2)
		return
	elseif now >= mind.fullAt then
		become(mind, now, "Heave")
		mind.until_ = now + RULES.heave
		return
	end
	if open then
		if now >= mind.nextAt then
			stride(mind, world)
		end
		if now >= mind.burpAt then
			burp(mind, world, WalkingVolcano.Burp)
		end
		return
	end
	-- In a building: one foot is in there, and it shifts it about.
	if now >= mind.nextAt then
		mind.nextAt = now + 5.5 / Common.pace(world)
		local side = mind.side :: Common.Side
		local off, deep = mind.random:NextNumber(-7, 7), mind.random:NextNumber(5, 11)
		local x, z = side.x - side.outX * deep + side.outZ * off, side.z - side.outZ * deep + side.outX * off
		if Common.clear(x, z, WalkingVolcano.Lake.step) then
			mind.foot = -mind.foot
			table.insert(mind.strikes, { kind = "Squash", x = x, z = z, radius = RULES.foot, lands = now + RULES.tread, hurts = WalkingVolcano.Hurts.Squash, why = "PeakStep", foot = if mind.foot > 0 then 1 else 2 })
			lake(mind, x, z, WalkingVolcano.Lake.step, now + RULES.tread + 0.1)
		end
	end
	if now >= mind.burpAt and share < 0.5 then
		burp(mind, world, 74)
	end
end

-- Something heavy hit its belly. It has to swallow, and that gives everybody a moment.
WalkingVolcano.Flinch = 7
function WalkingVolcano.flinch(mind: Mind, now: number, x: number, z: number, radius: number, seconds: number): boolean
	if (mind.mode ~= "Walk" and mind.mode ~= "Look") or now < mind.flinchAt or Common.far(front(mind), { x = x, z = z }) > radius + 15 then
		return false
	end
	mind.flinchAt = now + seconds + WalkingVolcano.Flinch
	mind.nextAt, mind.burpAt = math.max(mind.nextAt, now + seconds), math.max(mind.burpAt, now + seconds + 3)
	mind.fullAt = math.max(mind.fullAt, now + seconds + 3)
	return true
end

return WalkingVolcano
