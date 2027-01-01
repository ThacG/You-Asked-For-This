--!strict
-- The hydra: one round body, five heads, and none of them agrees with the others. The body shuffles through the whole map on its belly,
-- towards whatever it hears, and every head pecks for itself. That is the way to beat it: when two heads want the same thing at the same
-- moment, somebody who stands still a little too long, two friends side by side, or something that makes a noise, they bump into each
-- other, quarrel, and tie their necks in a knot. Two knots at once, or a third quarrel, and all of it sulks.
-- What it takes apart it takes apart in pairs: two heads pull at a house until it rips, and each throws its half away.
-- In a building it lies outside and puts its heads through the wall. Pure rules in map space, see HugeHands.Hydra.
-- Modes: Roam, Quarrel (the body waits until they are done shouting), Sulk. In a building also Away, Lean and Visit.
local Common = require(script.Parent.Common)
local Huge = require(game:GetService("ReplicatedStorage").Run.Huge)

local Hydra = {}

-- rest: seconds between two pecks. lead: how far ahead of somebody it aims, in seconds, and less than 0 is where they have been.
-- noise: how much it cares for something that rattles. sleeps: only when it is loud does it lift its head at all.
type Head = { name: string, rest: number, lead: number, noise: number, sleeps: boolean? }
Hydra.Heads = {
	{ name = "Red", rest = 3.4, lead = 0.45, noise = 1 }, -- angry
	{ name = "Orange", rest = 4.2, lead = 0.25, noise = 2 }, -- greedy
	{ name = "Yellow", rest = 6.5, lead = 0.8, noise = 0.6 }, -- much too cool to hurry
	{ name = "Blue", rest = 4.5, lead = 0.1, noise = 1, sleeps = true },
	{ name = "Purple", rest = 4, lead = -0.5, noise = 1 }, -- afraid, and pecks where nobody is any more
} :: { Head }

Hydra.Far = 66 -- its body stays this far from the capsule
Hydra.Reach = Huge.Heads.reach
Hydra.Hurts = { Peck = 28, Belly = 30, Tear = 34, Scrap = 26, Lean = 30 }
Hydra.Peck = { radius = 5.5, warn = 1.9, apart = 1, pause = 7, same = 4.5 } -- apart: seconds between two heads. pause: after two of them. same: so close to each other and they want the same thing
Hydra.Most = 2 -- so many heads come down at once, and one more from depth 4
Hydra.Walk = { beat = 1.9, pace = 9, radius = 11, warn = 1.7 }
Hydra.Tears = { 26, 42 } -- seconds until the next thing is taken apart
Hydra.Shout = 5 -- seconds for one quarrel
Hydra.Up = 11 -- seconds the sleepy one stays awake
Hydra.Close = 34 -- it does not shuffle closer to what it is after than this
Hydra.Away, Hydra.Visit = { 8, 13 }, 30

type State = { rest: number, knot: number, with: number?, upTill: number, down: number, at: Common.Point?, lands: number }
type Clash = { a: number, b: number, at: number }
export type Mind = {
	x: number, z: number, yaw: number, mode: string, since: number, until_: number, strikes: { any }, random: any, field: Common.Field, been: { [number]: number },
	takes: { any }, heads: { State }, clash: Clash?, goal: Common.Point?, goalAt: number, nextAt: number, peckAt: number, tearAt: number, tear: any, quarrels: number, sulks: number, total: number,
	side: Common.Side?, last: number, at: number, heardAt: number, flinchAt: number, stuck: number, deeds: { any },
}

-- Fields that are times, for HugeService.Open.
Hydra.Clocks = { "goalAt", "nextAt", "peckAt", "tearAt" }

function Hydra.new(field: Common.Field, seed: number, wait: number): Mind
	local random = Random.new(seed * 17 + 11)
	local heads = {}
	for i in Hydra.Heads do
		heads[i] = { rest = 0, knot = 0, with = nil, upTill = 0, down = 0, at = nil, lands = 0 }
	end
	local mind: Mind = {
		x = (field.left + field.right) / 2, z = field.far * 0.75, yaw = math.pi, mode = if field.open then "Roam" else "Away", since = 0, until_ = wait, strikes = {}, random = random, field = field, been = {},
		takes = {}, heads = heads, clash = nil, goal = nil, goalAt = 0, nextAt = wait, peckAt = wait, tearAt = wait + random:NextNumber(Hydra.Tears[1], Hydra.Tears[2]), tear = nil, quarrels = 0, sulks = 0, total = 0,
		side = nil, last = 0, at = 0, heardAt = 0, flinchAt = 0, stuck = 0, deeds = {},
	}
	if field.open then
		for _ = 1, 40 do -- in the far half, on ground and not in rock
			local x, z = random:NextNumber(field.left + 24, field.right - 24), random:NextNumber(field.far * 0.55, field.far - 24)
			if not Common.firm(field, x, z, 8) and x * x + z * z > (Hydra.Far + 20) ^ 2 then
				mind.x, mind.z = x, z
				break
			end
		end
	end
	return mind
end

-- It comes in the middle of a contract: not where somebody stands.
function Hydra.apart(mind: Mind, crew: { Common.Point })
	local field, list = mind.field, {}
	if field.open then
		for x = field.left + 26, field.right - 26, 16 do
			for z = 26, field.far - 26, 16 do
				if x * x + z * z > (Hydra.Far + 4) ^ 2 and not Common.firm(field, x, z, 8) then
					table.insert(list, { x = x, z = z })
				end
			end
		end
		local spot = Common.lonely(list, crew)
		if spot then
			mind.x, mind.z = spot.x, spot.z
		end
	end
end

local function become(mind: Mind, now: number, mode: string)
	mind.mode, mind.since = mode, now
end

-- Where its necks come from: its body, or the hole in the wall.
function Hydra.from(mind: Mind): Common.Point
	return mind.side or mind
end

local function strike(mind: Mind, one: any)
	table.insert(mind.strikes, one)
	table.insert(mind.deeds, { x = one.x, z = one.z, from = if one.kind == "Peck" then one.lands - 0.1 else 0, till = one.lands + 3.2 }) -- so that it does not run after its own noise
end

-- Can this head do anything at all?
local function free(mind: Mind, i: number, now: number): boolean
	local head, row = mind.heads[i], Hydra.Heads[i]
	return now >= head.knot and now >= head.rest and now >= head.down and not (row.sleeps and now >= head.upTill)
end

local function fits(mind: Mind, x: number, z: number, radius: number): boolean
	local from = Hydra.from(mind)
	return Common.clear(x, z, radius) and Common.inside(mind.field, x, z, 2) and Common.far(from, { x = x, z = z }) <= Hydra.Reach + 4
end

-- What this head would like best right now.
local function want(mind: Mind, world: Common.World, i: number): Common.Point?
	local row, from = Hydra.Heads[i], Hydra.from(mind)
	local best, bestScore = nil :: Common.Point?, -math.huge
	for _, person in world.people do
		local x, z = person.x + person.vx * row.lead, person.z + person.vz * row.lead
		if person.safe or person.z >= 380 or not fits(mind, x, z, Hydra.Peck.radius) then
			continue
		end
		local score = 60 - Common.far(from, person) * 0.5
		for other, head in mind.heads do -- rather somebody nobody else has yet. When there is nobody else, too bad
			if other ~= i and head.at and world.now < head.lands and Common.far(head.at, { x = x, z = z }) < 14 then
				score -= 25
			end
		end
		if score > bestScore then
			best, bestScore = { x = x, z = z }, score
		end
	end
	for _, noise in world.noises or {} do
		local own = false
		for _, deed in mind.deeds do
			own = own or (world.now >= deed.from and Common.far(deed, noise) < 10)
		end
		local score = 50 * row.noise - Common.far(from, noise) * 0.3
		if not own and noise.z < 380 and world.now - noise.at < 2.5 and score > bestScore and fits(mind, noise.x, noise.z, Hydra.Peck.radius) then
			best, bestScore = { x = noise.x, z = noise.z }, score
		end
	end
	return best
end

local function peck(mind: Mind, world: Common.World)
	local now, rules = world.now, Hydra.Peck
	local busy = 0
	for _, head in mind.heads do
		busy += if now < head.lands then 1 else 0
	end
	if mind.clash or busy >= Hydra.Most + (if world.depth >= 4 then 1 else 0) then
		return
	end
	local first = mind.random:NextInteger(0, #mind.heads - 1)
	for off = 0, #mind.heads - 1 do
		local i = (first + off) % #mind.heads + 1
		if not free(mind, i, now) then
			continue
		end
		local spot = want(mind, world, i)
		if not spot then
			continue
		end
		local pace = Common.pace(world)
		local head, lands = mind.heads[i], now + rules.warn / pace ^ 0.5
		for other, one in mind.heads do
			if other ~= i and one.at and now < one.lands and Common.far(one.at, spot) < rules.same then
				lands = math.max(now + 1.25, one.lands + 0.2) -- the two of them arrive together
				mind.clash = { a = other, b = i, at = lands }
				break
			end
		end
		head.at, head.lands, head.down = spot, lands, lands + 0.6
		head.rest = lands + Hydra.Heads[i].rest / pace
		mind.peckAt = now + (if busy > 0 then rules.pause else rules.apart) / pace
		strike(mind, { kind = "Peck", x = spot.x, z = spot.z, radius = rules.radius, lands = lands, hurts = Hydra.Hurts.Peck, why = "HydraPecked", foot = i })
		return
	end
	mind.peckAt = now + 0.3
end

local function sulk(mind: Mind, now: number)
	become(mind, now, "Sulk")
	mind.until_ = now + Huge.Heads.sulk
	mind.sulks += 1
	mind.quarrels, mind.tear = 0, nil
end

-- The two of them arrived at the same place.
local function quarrel(mind: Mind, now: number, a: number, b: number)
	local one, two = mind.heads[a], mind.heads[b]
	one.knot, two.knot, one.with, two.with = now + Huge.Heads.knot, now + Huge.Heads.knot, b, a
	mind.quarrels += 1
	mind.total += 1
	mind.clash = nil
	local knots = 0
	for _, head in mind.heads do
		knots += if now < head.knot then 1 else 0
	end
	if knots >= 4 or mind.quarrels >= Huge.Heads.need then
		sulk(mind, now)
		return
	end
	if mind.field.open then
		become(mind, now, "Quarrel")
		mind.until_ = now + Hydra.Shout
	else
		mind.until_ = math.max(mind.until_, now + 14) -- it stays for the rest of it
	end
	mind.peckAt = math.max(mind.peckAt, now + Hydra.Shout * 0.6) -- the others watch
end

-- Two of them get hold of the same piece of furniture, or of a whole house. This time they are supposed to.
local function tear(mind: Mind, world: Common.World): boolean
	local now, pair = world.now, {}
	for i in mind.heads do
		if free(mind, i, now) and #pair < 2 then
			table.insert(pair, i)
		end
	end
	if #pair < 2 or mind.clash then
		return false
	end
	local meal = Common.prize(mind.field, world, mind.random, Hydra.from(mind), Hydra.Reach - 4, 16, 16, mind.field.open)
	if not meal then
		return false
	end
	local lands, radius = now + 2.4, if meal.house then 15 else 8
	strike(mind, { kind = "Tear", x = meal.x, z = meal.z, radius = radius, lands = lands, hurts = Hydra.Hurts.Tear, why = "HydraTorn", foot = pair[1] })
	mind.tear = { meal = meal, at = lands, a = pair[1], b = pair[2] }
	for _, i in pair do
		local head = mind.heads[i]
		head.at, head.lands, head.down, head.rest = { x = meal.x, z = meal.z }, lands, lands + 1.6, lands + 3
	end
	return true
end

-- It rips, and each of them throws its half over its shoulder.
local function rip(mind: Mind, now: number)
	local torn = mind.tear
	mind.tear = nil
	table.insert(mind.takes, torn.meal)
	local from = Hydra.from(mind)
	local way = math.atan2(torn.meal.x - from.x, torn.meal.z - from.z)
	for _, side in { 1, -1 } do
		for _ = 1, 8 do
			local turn, off = way + side * mind.random:NextNumber(1, 2), mind.random:NextNumber(20, 34)
			local x, z = torn.meal.x + math.sin(turn) * off, torn.meal.z + math.cos(turn) * off
			if Common.clear(x, z, 7) and Common.inside(mind.field, x, z, 5) and not Common.firm(mind.field, x, z, 3) then
				strike(mind, { kind = "Scrap", x = x, z = z, radius = 6, lands = now + 1.9, hurts = Hydra.Hurts.Scrap, why = "HydraTorn", fromX = torn.meal.x, fromZ = torn.meal.z, foot = if side == 1 then torn.a else torn.b, holds = if torn.meal.house then "House" else "Thing" })
				break
			end
		end
	end
end

-- A bit further on its belly.
local function shuffle(mind: Mind, world: Common.World)
	local now, walk, random = world.now, Hydra.Walk, mind.random
	local goal = mind.goal
	local heard = Common.hear(world, mind, mind.heardAt, mind.deeds)
	if heard then
		mind.heardAt = now
		mind.goal, mind.goalAt = heard, now + 9
		goal = heard
	end
	if not goal or now >= mind.goalAt or Common.far(mind, goal) < Hydra.Close then
		if goal and now < mind.goalAt then -- close enough. Its necks are long
			mind.nextAt = now + 0.5
			return
		end
		goal = Common.somewhere(mind.field, mind.been, now, random, mind, Hydra.Far + 4, 24)
		mind.goal, mind.goalAt = goal, now + 30
	end
	local to = goal :: Common.Point
	local x, z, way = Common.go(mind.field, mind, mind.yaw, math.atan2(to.x - mind.x, to.z - mind.z), walk.pace, Hydra.Far, 18)
	local moved = Common.far(mind, { x = x, z = z })
	mind.nextAt = now + walk.beat / Common.pace(world)
	if moved < 1 then
		mind.goalAt = 0
		return
	end
	local was = mind.yaw
	mind.x, mind.z, mind.yaw = x, z, was + math.clamp(Common.wrap(way - was), -0.7, 0.7)
	mind.been[Common.cell(mind.field, x, z)] = now
	strike(mind, { kind = "Belly", x = x, z = z, radius = walk.radius, lands = now + walk.warn, hurts = Hydra.Hurts.Belly, why = "HydraBelly" })
end

local function away(mind: Mind, now: number)
	become(mind, now, "Away")
	mind.until_ = now + mind.random:NextNumber(Hydra.Away[1], Hydra.Away[2])
	mind.side, mind.tear, mind.clash = nil, nil, nil
end

function Hydra.step(mind: Mind, world: Common.World)
	local now, open = world.now, mind.field.open
	mind.at = now
	for i = #mind.deeds, 1, -1 do
		if now > mind.deeds[i].till then
			table.remove(mind.deeds, i)
		end
	end
	for i, head in mind.heads do
		if head.with and now >= head.knot then
			head.with = nil
		end
		if Hydra.Heads[i].sleeps then -- somebody is loud
			local spot = Common.hear(world, Hydra.from(mind), now - 0.3, mind.deeds)
			if spot and Common.far(spot, Hydra.from(mind)) < 70 then
				head.upTill = now + Hydra.Up
			end
		end
	end
	local mode = mind.mode
	if mode == "Sulk" then
		if now >= mind.until_ then
			for _, head in mind.heads do
				head.knot, head.with, head.rest = 0, nil, now + 3
			end
			mind.peckAt, mind.nextAt, mind.tearAt = now + 3, now + 2, now + Hydra.Tears[1]
			if open then
				become(mind, now, "Roam")
			else
				away(mind, now)
			end
		end
		return
	elseif mode == "Away" then
		if now < mind.until_ or #world.people == 0 then
			return
		end
		local best = Common.side(mind.field, world, mind.random, mind.last)
		if not best then
			mind.until_ = now + 20
			return
		end
		local side = mind.field.sides[best]
		mind.side, mind.last = side, best
		mind.x, mind.z = side.x + side.outX * 18, side.z + side.outZ * 18
		mind.yaw = math.atan2(-side.outX, -side.outZ)
		strike(mind, { kind = "Lean", x = side.x, z = side.z, radius = 8, lands = now + 2.2, hurts = Hydra.Hurts.Lean, why = "HydraBelly" })
		become(mind, now, "Lean")
		mind.until_ = now + 2.2
		return
	elseif mode == "Lean" then
		if now >= mind.until_ then
			become(mind, now, "Visit")
			mind.until_, mind.peckAt = now + Hydra.Visit, now + 0.6
		end
		return
	end
	if mode == "Roam" and now < mind.until_ then
		return -- it is not here yet
	end
	local clash = mind.clash
	if clash and now >= clash.at then
		quarrel(mind, now, clash.a, clash.b)
		if mind.mode == "Sulk" then
			return
		end
	end
	local torn = mind.tear
	if torn and now >= torn.at then
		rip(mind, now)
	end
	if mind.mode == "Quarrel" then
		if now >= mind.until_ then
			become(mind, now, "Roam")
			mind.nextAt = now + 0.5
		end
	elseif mind.mode == "Roam" then
		if now >= mind.nextAt and not mind.tear then
			shuffle(mind, world)
		end
	elseif mind.mode == "Visit" and now >= mind.until_ and not mind.clash and not mind.tear then
		away(mind, now)
		return
	end
	if now >= mind.tearAt then
		mind.tearAt = now + (if tear(mind, world) then mind.random:NextNumber(Hydra.Tears[1], Hydra.Tears[2]) else 4)
	elseif now >= mind.peckAt then
		peck(mind, world)
	end
end

-- Something heavy hit its belly. All of them pull their heads in for a moment.
Hydra.Flinch = 7
function Hydra.flinch(mind: Mind, now: number, x: number, z: number, radius: number, seconds: number): boolean
	if (mind.mode ~= "Roam" and mind.mode ~= "Visit") or now < mind.flinchAt or now < mind.peckAt - 8 then
		return false
	end
	if Common.far(Hydra.from(mind), { x = x, z = z }) > radius + 13 then
		return false
	end
	mind.flinchAt = now + seconds + Hydra.Flinch
	mind.peckAt, mind.nextAt = math.max(mind.peckAt, now + seconds + 1), math.max(mind.nextAt, now + seconds)
	return true
end

return Hydra
