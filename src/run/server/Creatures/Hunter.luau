--!strict
-- Plays every monster in Kinds. They all wander, notice, chase, attack and then leave people alone for a while. What makes each one
-- different is its row: some walk through walls, some only move while nobody looks, some wait in a present.
-- Fair play, for all of them: an attack is announced before it lands, nothing waits at the capsule, and they only act on what they noticed.
-- Pure rules in map space. Marked attacks go into mind.strikes, for the caller to take out, see StrikeService.
local Brain = require(script.Parent.Brain)
local Grid = require(script.Parent.Grid)
local Kinds = require(script.Parent.Kinds)
local Moves = require(script.Parent.Moves)
local Loaf = require(script.Parent.Loaf)
local Snow = require(script.Parent.Snow)
local Tease = require(script.Parent.Tease)
local Upstairs = require(script.Parent.Parent.Upstairs)
local OWN = { Ginger = require(script.Parent.Ginger), Gnome = require(script.Parent.Gnome), Whirl = require(script.Parent.Whirl),
	Octopus = require(script.Parent.Octopus), Frog = require(script.Parent.Frog), Granny = require(script.Parent.Granny),
	Croc = require(script.Parent.Croc), Santa = require(script.Parent.Santa), Rat = require(script.Parent.Rat), Baby = require(script.Parent.Baby),
	Trunk = require(script.Parent.Trunk), Troll = require(script.Parent.Troll), Crab = require(script.Parent.Crab), Bat = require(script.Parent.Bat),
	Drummer = require(script.Parent.Drummer), Noob = require(script.Parent.Noob) } :: { [string]: any }

local Hunter = {}

type Mind = Brain.Mind
type World = Brain.World
export type Strike = { kind: string, x: number, z: number, radius: number, wait: number, why: string, toX: number?, toZ: number?, lasts: number?, fromX: number?, fromZ: number?, thing: boolean?, gap: number?, half: number?, share: number? } -- share: of the usual damage, see Sizes. wait: seconds until it lands. lasts: how long it travels to its end. from: where it was thrown. thing: real furniture flies. gap, half: the way out of a ring

Hunter.Door = 34 -- it does not linger this close to the capsule
Hunter.Rounds = Hunter.Door + 20 -- and with nobody to chase it walks to nothing closer than this
Hunter.Stop = 15 -- and never comes closer than this
Hunter.Lose = 1.5 -- seconds without a sign of somebody until it only searches
Hunter.High = 2.4 -- standing on something this high is out of reach from below
Hunter.Gone = 0.7 -- a clown needs this long to disappear
Hunter.Glance = math.cos(math.rad(58)) -- how far to the side somebody still sees a statue
Hunter.Wake = 9 -- how close you can walk past a heap of bones
local CAPSULE = { x = 0, z = 0 }
local KEEPS = { Leap = true, Line = true } :: { [string]: boolean } -- attacks that do not need to be closer than this

local function kind(mind: Mind): Kinds.Kind
	return mind.kind
end
local function free(mind: Mind): boolean -- needs no path
	return mind.kind.walls or mind.kind.under or false
end

-- Up on some stairs, on an upper floor or in a small house there is no room to leap, charge or shoot, and a mark on the ground would be on the wrong floor.
-- So whoever is up there only reaches out, like a zombie does.
Hunter.Indoors = { way = "Swipe", reach = 4.6, warn = 0.7, jaw = 5, rest = 2.6, step = 4 }
local HANDS = { Swipe = true, Flurry = true } :: { [string]: boolean }
local function indoors(mind: Mind, world: World)
	local up, row = (mind.up or 0) > Upstairs.High or mind.up ~= nil and not Grid.open(world.floor, mind.x, mind.z), mind.kind
	if up and not mind.below and row.attack and not HANDS[row.attack.way] then
		local new, attack = table.clone(row), table.clone(Hunter.Indoors) :: any
		attack.why = row.attack.why
		new.attack, new.keeps = attack, nil
		mind.below, mind.kind = { row = row, here = new }, new
	elseif not up and mind.below then
		local below = mind.below
		if row == below.here then
			mind.kind = below.row
		else -- somebody made it angry up there
			local new = table.clone(row)
			new.attack, new.keeps = below.row.attack, below.row.keeps
			mind.kind = new
		end
		mind.below = nil
	end
end

local function deep(world: World): number
	return Brain.deep(world.depth)
end

-- How fast it runs after somebody. Deeper down and when it is angry a little faster.
function Hunter.pace(mind: Mind, world: World): number
	local more = 1 + 0.035 * deep(world) + (if world.rage then 0.14 else 0) + (if world.alarm then 0.03 else 0)
	return mind.kind.run * more * (if world.now < (mind.fed or 0) then Kinds.Fed.legs else 1) * (1 + 0.35 * ((mind.grown or 1) - 1))
end

function Hunter.new(name: string, x: number, z: number, seed: number): Mind
	local mind = Brain.new(x, z, seed)
	local row = Kinds.List[name]
	mind.kind, mind.nature, mind.name = row, "", name
	mind.mode, mind.until_, mind.planAt, mind.attackAt = "Roam", 0, 0, 0
	mind.visited, mind.bored, mind.strikes, mind.looked = {}, {}, {}, {}
	mind.near, mind.chasing, mind.vx, mind.vz, mind.seenAt, mind.shots = 0, 0, 0, 0, -99, 0
	mind.hunger = 0.3
	mind.push, mind.twist, mind.size = row.push or 60, row.twist or 6, 1
	mind.high = 0 -- how far above the floor it is, for whatever climbs and leaps
	if row.pops then
		mind.mode, mind.until_ = "Gone", 4
	elseif row.crows then
		mind.mode = "Perch"
	end
	mind.naughty, mind.upUntil = {}, 0
	mind.grown, mind.catches, mind.played, mind.moveAt = 1, {}, {}, 0
	return mind
end

-- Never change the shared row or speed up the rest of the pack.
function Hunter.anger(mind: Mind, warn: number, pace: number)
	if mind.angry then
		return
	end
	mind.angry = true
	if mind.kind then
		local row = table.clone(mind.kind)
		row.attack = table.clone(row.attack)
		row.attack.warn *= warn
		row.roam *= pace
		row.run *= pace
		mind.kind = row
	end
end

-- Its own floor: only what it can reach from where hunters start.
-- tall: how high it is. With that it also uses the stairs and roofs of single buildings, as far as it fits.
function Hunter.floor(Layout: any, plan: any, body: number, tall: number?): Grid.Floor
	local floor = Grid.new(Layout, plan, body)
	local found = Grid.search(floor, plan.hunter, math.huge)
	for id = 1, #floor.blocked do
		if not found.cost[id] then
			floor.blocked[id] = true
		end
	end
	if tall then
		Grid.raise(floor, plan, body, tall)
	end
	return floor
end

local function face(mind: Mind, to: Grid.Point)
	mind.face = math.atan2(to.x - mind.x, to.z - mind.z)
end

-- Never into the ground right in front of the capsule.
local function outside(to: Grid.Point): Grid.Point
	local far = Brain.away(to, CAPSULE)
	if far >= Hunter.Stop then
		return to
	end
	local grow = Hunter.Stop / math.max(far, 0.1)
	return { x = to.x * grow, z = math.max(to.z * grow, Hunter.Stop * 0.8) }
end

local function go(mind: Mind, world: World, to: Grid.Point, pace: number)
	if mind.kind.under and to.up then
		to = { x = to.x, z = to.z }
	end
	local path: { Grid.Point } = if free(mind) then { outside(to) } else Grid.path(world.floor, mind, outside(to)) or {}
	for i = 1, #path - 1 do -- a corner of the way may not lie at the door either
		local aside = outside(path[i])
		if aside ~= path[i] and not path[i].up and Grid.open(world.floor, aside.x, aside.z) then
			path[i] = aside
		end
	end
	local before: Grid.Point = mind
	for i = 1, #path do -- round the capsule, never past its door
		local next = path[i]
		local dx, dz = next.x - before.x, next.z - before.z
		local t = math.clamp(-(before.x * dx + before.z * dz) / math.max(dx * dx + dz * dz, 0.1), 0, 1)
		local middle = { x = before.x + dx * t, z = before.z + dz * t }
		local round = outside(middle)
		if t > 0 and t < 1 and round ~= middle and (free(mind) or Grid.open(world.floor, round.x, round.z)) then
			table.insert(path, i, round)
			break
		end
		before = next
	end
	Brain.follow(mind, path, pace)
end

local function roam(mind: Mind, world: World, far: boolean?)
	if mind.kind.loots and not far and world.prizes and mind.random:NextNumber() < 0.6 then -- finders keepers
		local prize: any, close = nil, 90
		for _, one in world.prizes do
			local gap = Brain.away(one, mind)
			if gap < close and Brain.away(one, CAPSULE) > Hunter.Door then
				prize, close = one, gap
			end
		end
		local id = prize and Grid.nearest(world.floor, prize.x, prize.z)
		if id then
			mind.prize = prize
			go(mind, world, Grid.at(world.floor, id), mind.kind.roam * 1.2)
			return
		end
	end
	local prey: any, close = nil, math.huge
	for _, person in world.people do
		local gap = Brain.away(person, mind)
		if gap < close and Brain.away(person, CAPSULE) > Hunter.Door then
			prey, close = person, gap
		end
	end
	local best, bestScore = nil, -math.huge
	for _, spot in world.rooms do
		local score = math.min(world.now - (mind.visited[spot] or -120), 120) + mind.random:NextNumber(0, 60) - Brain.away(mind, spot) * 0.15
		if Brain.away(spot, CAPSULE) < Hunter.Rounds then
			score -= 200
		end
		if far then
			score += Brain.away(spot, CAPSULE) * 0.5 + Brain.away(spot, prey or mind)
		elseif prey then
			score -= Brain.away(spot, prey) * mind.hunger * 1.4
		end
		if score > bestScore then
			best, bestScore = spot, score
		end
	end
	if best then
		mind.visited[best] = world.now
		go(mind, world, best, mind.kind.roam * (if far then 1.5 else 1 + 0.3 * mind.hunger))
	end
end

-- A doppelganger walks along behind somebody, like a colleague would, and gets a little closer all the time.
local function stroll(mind: Mind, world: World): boolean
	local whom: any, gap = nil, 95
	for _, person in world.people do
		local far = Brain.away(person, mind)
		if far < gap and Brain.away(person, CAPSULE) > Hunter.Door then
			whom, gap = person, far
		end
	end
	if not whom then
		mind.behind = nil
		return false
	elseif mind.behind ~= whom.id or world.now - (mind.strolledAt or 0) > 3 then -- somebody else, or it has just been after somebody
		mind.behind, mind.behindAt = whom.id, world.now
	end
	mind.strolledAt = world.now
	local keep = math.max(Kinds.Fake.near, Kinds.Fake.far - (world.now - mind.behindAt) * Kinds.Fake.creeps * (1 + 0.15 * deep(world)))
	if gap < keep + 3 and Grid.sees(world.floor, mind, whom) then -- close enough. It stands there and looks friendly
		Brain.stop(mind)
		face(mind, whom)
		if mind.random:NextNumber() < 0.12 then
			Brain.say(mind, "Idle", 26, world)
		end
		return true
	end
	local id = Grid.nearest(world.floor, whom.x + (mind.x - whom.x) / gap * keep, whom.z + (mind.z - whom.z) / gap * keep)
	local to = if id then Grid.at(world.floor, id) else nil
	if not to or Brain.away(to, CAPSULE) < Hunter.Door then
		return false
	end
	go(mind, world, to, mind.kind.roam * (if gap > 40 then 1.6 else 1.1))
	return true
end

local function leave(mind: Mind, world: World, short: number?)
	Brain.become(mind, world.now, "Leave")
	local peace = mind.kind.peace * (short or 1) * (1 - 0.12 * deep(world)) * (if world.rage then 0.6 else 1) * (world.ease or 1)
	mind.until_, mind.quiet, mind.near, mind.hunger, mind.target = world.now + peace, world.now + peace, 0, 0, nil
	Snow.reset(mind)
	roam(mind, world, true)
end

-- A clown is gone, and soon there is a present somewhere.
local function vanish(mind: Mind, world: World)
	Brain.become(mind, world.now, "Vanish")
	Brain.say(mind, "Giggle", 60, world)
	Brain.stop(mind)
	mind.until_, mind.target = world.now + Hunter.Gone, nil
end

local function wrapped(mind: Mind, world: World): boolean -- puts a present on the way of somebody who does not see it appear
	local person: any = nil
	for _, one in world.people do
		if Brain.away(one, CAPSULE) > 26 and (not person or mind.random:NextNumber() < 0.5) then
			person = one
		end
	end
	if not person then
		return false
	end
	local best, bestScore = nil, math.huge
	for _, list in { world.spots, world.rooms } do
		for _, spot in list do
			local far = Brain.away(spot, person)
			local id = if far > 18 and far < 75 and Brain.away(spot, CAPSULE) > Hunter.Door then Grid.nearest(world.floor, spot.x, spot.z) else nil
			if id then
				local at = Grid.at(world.floor, id)
				local seen = false
				for _, one in world.people do
					seen = seen or Brain.away(one, at) < 95 and Grid.sees(world.floor, one, at)
				end
				local score = math.abs(far - 26) + mind.random:NextNumber(0, 25) + (if seen then 60 else 0)
				if score < bestScore then
					best, bestScore = at, score
				end
			end
		end
	end
	if not best then
		return false
	end
	mind.x, mind.z, mind.speed = best.x, best.z, 0
	face(mind, person)
	mind.yaw = mind.face
	return true
end

-- Who has been running, or made a racket within earshot? A teacher remembers that for a little while.
local function tattle(mind: Mind, world: World, noises: any)
	local rules, now = Kinds.Strict, world.now
	for _, person in world.people do
		local known = mind.known[person.id]
		if known and now - known.at < 0.3 and Brain.running(person, rules.running) then -- seen or heard doing it
			mind.naughty[person.id] = now
		end
	end
	for _, noise in noises do
		if (noise.loud >= 50 or noise.kind == "Clatter") and type(noise.by) ~= "table" then -- what monsters do is not your fault
			local who: any, close = nil, rules.blame
			for _, person in world.people do
				local gap = Brain.away(person, noise)
				if gap < close then
					who, close = person, gap
				end
			end
			if who then
				mind.naughty[who.id] = now
				mind.known[who.id] = { id = who.id, x = who.x, z = who.z, up = who.up, at = now, seen = false, gait = "Sprint" }
			end
		end
	end
end

-- Whatever sends crows up: somebody running close by, and every loud thing that is not only a monster talking.
local function flush(mind: Mind, world: World, noises: any)
	local rules, loud = Kinds.Crows, false
	for _, person in world.people do
		loud = loud or (Brain.running(person, Kinds.Strict.running) and Brain.away(mind, person) <= rules.near * (person.quiet or 1))
	end
	for _, noise in noises do
		loud = loud or noise.kind == "Clatter" or noise.kind == "Squawk" or (noise.loud >= 50 and type(noise.by) ~= "table")
	end
	if loud then
		if world.now >= mind.upUntil then
			Brain.say(mind, "Caw", 40, world)
		end
		mind.upUntil = world.now + rules.lasts
	end
end

-- The crows are down, and it is a scarecrow again, wherever it stands. Never by the capsule: from there it walks away first.
local function perched(mind: Mind, world: World): boolean
	if not mind.kind.crows or world.now < mind.upUntil or Brain.away(mind, CAPSULE) < Hunter.Door then
		return false
	end
	if mind.mode ~= "Perch" then
		Brain.become(mind, world.now, "Perch")
		Brain.stop(mind)
		mind.speed, mind.want, mind.face, mind.locked, mind.target = 0, 0, nil, nil, nil
	end
	return true
end

-- Who is it aware of right now?
local function notice(mind: Mind, world: World): (any, number)
	local row, now = kind(mind), world.now
	local target: any, near = nil, math.huge
	for _, person in world.people do
		local known = mind.known[person.id]
		local gap = Brain.away(mind, person)
		local through = row.walls and gap < (if person.crouched then row.crouched else row.sight) * (world.sight or 1) -- walls do not stop its eyes either
		if through or (row.knows and mind.mode == "Chase" and mind.target == person.id) then
			known = { id = person.id, x = person.x, z = person.z, up = person.up, at = now, seen = true, gait = Brain.gait(person) }
			mind.known[person.id] = known
		end
		if not known or now - known.at > 0.45 or now < (mind.bored[person.id] or 0) or (world.taken and world.taken[person.id] and not row.horde) then
			continue
		end
		if row.strict and now - (mind.naughty[person.id] or -99) >= Kinds.Strict.grudge then -- walking nicely
			continue
		end
		if Brain.away(person, CAPSULE) < Hunter.Stop + 4 then -- nearly home, let them go
			continue
		end
		if row.fakes and mind.mode ~= "Chase" and mind.mode ~= "Notice" and gap > (row.fakes + 0.5 * deep(world)) * (if person.crouched then 0.6 else 1) then -- just another colleague
			continue
		end
		if row.calm and person.speed < Kinds.Still then -- a flower, probably
			continue
		end
		if row.under and (known.seen or ((person :: any).high or 0) > Hunter.High) then
			continue -- it has no eyes for the world above
		elseif not row.under and not known.seen and not row.strict and not row.crows and not (mind.mode == "Chase" and mind.target == person.id and known.gait == "Sprint") then
			continue
		end
		local score = gap * (if person.id == mind.target then 0.7 else 1) * (if person.it then Kinds.It.draw else 1)
		if score < near then
			target, near = known, score
		end
	end
	return target, if target then Brain.away(mind, target) else math.huge
end

-- A goose with something in its beak has one plan: to be where nobody else is, and to tell everybody about it.
local function getaway(mind: Mind, world: World)
	local now, beak = world.now, Kinds.Beak
	local since, near = now - mind.haul.at, math.huge
	for _, person in world.people do
		near = math.min(near, Brain.away(mind, person))
	end
	if since > beak.keeps or (since > beak.grace and near < beak.corner) then
		mind.haul = nil
		table.insert(mind.events, { "Drop" })
		leave(mind, world)
		return
	end
	if mind.mode ~= "Flee" then
		Brain.become(mind, now, "Flee")
		mind.target, mind.planAt, mind.honkAt = nil, 0, now + 0.4
	end
	if now >= mind.honkAt then
		mind.honkAt = now + beak.honks
		Brain.say(mind, "Honk", beak.loud, world)
	end
	if now < mind.planAt and not Brain.arrived(mind) then
		return
	end
	mind.planAt = now + 1.2
	local best, most = nil, -math.huge
	for _, spot in world.rooms do
		local far = Brain.away(mind, spot)
		if far > 10 and Brain.away(spot, CAPSULE) > Hunter.Door then
			local score = -far * 0.12
			for _, person in world.people do
				local gap = math.max(Brain.away(mind, person), 0.1)
				score += math.min(Brain.away(spot, person), 90)
				if gap < 45 then -- not past them
					score -= math.max(0, ((spot.x - mind.x) * (person.x - mind.x) + (spot.z - mind.z) * (person.z - mind.z)) / (far * gap)) * 80
				end
			end
			if score > most then
				best, most = spot, score
			end
		end
	end
	if best then
		go(mind, world, best, beak.pace)
	end
end

local function busy(mind: Mind, now: number): boolean
	local mode = mind.mode
	return mode == "Windup" or mode == "Air" or mode == "Smoke" or mode == "Pop" or mode == "Vanish" or ((mode == "Rest" or mode == "Won") and now < mind.until_)
end

-- Called about 5 times a second.
function Hunter.think(mind: Mind, world: World)
	local now, row = world.now, kind(mind)
	if row.lies then -- nothing to hunt, and nothing to hear
		Loaf.think(mind, world)
		return
	elseif row.own then
		OWN[row.own].think(mind, world)
		return
	elseif mind.mode == "Melted" then
		return
	end
	local noises = Brain.sense(mind, world, { sight = row.sight, crouched = row.crouched, view = math.cos(math.rad(math.min(row.view, 179.9))), close = row.close })
	if row.strict then
		tattle(mind, world, noises)
	elseif row.crows then
		flush(mind, world, noises)
		if perched(mind, world) then
			return
		elseif mind.mode == "Perch" then -- up they go
			Brain.become(mind, now, "Roam")
			mind.until_, mind.planAt = now, now
		end
	end
	if busy(mind, now) then
		return
	end
	indoors(mind, world)
	row = kind(mind)
	if row.toyed and Tease.think(mind, world, function(short: number?)
		leave(mind, world, short)
	end) then
		return
	end
	local mode = mind.mode
	if mind.haul then
		getaway(mind, world)
		return
	end
	if mind.full then -- somebody is in there. It wants to be alone now
		if mode ~= "Leave" or Brain.arrived(mind) then
			leave(mind, world)
		end
		return
	end

	if row.pops then -- its whole life: gone, a present, and a few seconds of running
		if mode == "Gone" then
			if now >= mind.until_ and wrapped(mind, world) then
				Brain.become(mind, now, "Box")
				mind.until_ = now + mind.random:NextNumber(7, 12)
			end
			return
		elseif mode == "Box" then
			local alone = true
			for _, person in world.people do
				local gap = Brain.away(mind, person)
				alone = alone and gap > 50
				if gap < 13 + 1.5 * deep(world) and Grid.sees(world.floor, mind, person) then
					mind.target = person.id
					face(mind, person)
					Brain.become(mind, now, "Pop")
					Brain.say(mind, "Spot", 90, world)
					return
				end
			end
			if now >= mind.until_ or (alone and now - mind.since > 3) then -- nobody wants its present, so it tries another place
				Brain.become(mind, now, "Gone")
				mind.until_ = now + 1.5
			end
			return
		end
	end
	if mode == "Pile" then
		for _, person in world.people do
			local gap = Brain.away(mind, person)
			if gap < (if person.crouched then Hunter.Wake * 0.4 else Hunter.Wake) and Grid.sees(world.floor, mind, person) and Brain.away(person, CAPSULE) > Hunter.Stop + 4 then
				mind.known[person.id] = { id = person.id, x = person.x, z = person.z, up = person.up, at = now, seen = true, gait = "Walk" }
				mind.target, mind.lost = person.id, { x = person.x, z = person.z, up = person.up, at = now, dx = 0, dz = 0 }
				face(mind, person)
				Brain.become(mind, now, "Notice")
				Brain.say(mind, "Spot", 60, world)
				return
			end
		end
		if now >= mind.until_ then
			Brain.become(mind, now, "Roam")
		end
		return
	end
	if row.eats and mode ~= "Leave" and now >= (mind.quiet or 0) then -- is that food? Everything is food
		local meal: any, close = nil, Kinds.Meal.near
		for _, lure in world.lures do
			local gap = Brain.away(lure, mind)
			if gap < close and Brain.away(lure, CAPSULE) > Hunter.Door then
				meal, close = lure, gap
			end
		end
		if meal and close < 6.5 then
			if mode ~= "Eat" or mind.meal ~= meal.id or not mind.fullAt then
				mind.meal, mind.fullAt = meal.id, now + Kinds.Meal.takes
				Brain.stop(mind)
				face(mind, meal)
				Brain.become(mind, now, "Eat")
				Brain.say(mind, "Munch", 30, world)
			elseif now >= mind.fullAt then
				mind.fullAt = nil
				table.insert(mind.events, { "Ate", meal.id } :: any)
				leave(mind, world, 0.5)
			end
			return
		elseif meal then
			local id = Grid.nearest(world.floor, meal.x, meal.z)
			local way = if id then Grid.path(world.floor, mind, Grid.at(world.floor, id)) else nil
			if way and #way > 0 and Brain.away(way[#way], meal) < 6 then
				if mode ~= "Eat" then
					Brain.become(mind, now, "Eat")
					Brain.say(mind, "Sniff", 40, world)
				end
				mind.fullAt = nil
				Brain.follow(mind, way, Hunter.pace(mind, world))
				return
			end
		end
	end
	if mode == "Rest" or mode == "Won" then
		if row.pops then
			vanish(mind, world)
			return
		elseif mode == "Won" and (not row.horde and not row.splits or (mind.up or 0) > Upstairs.High) then -- up there is no way round it, so one catch is enough
			leave(mind, world)
			return
		end
		mode = "Chase"
		Brain.become(mind, now, "Chase")
	end

	local target, gap = notice(mind, world)
	if now < (mind.quiet or 0) then
		target = nil
	end
	if not target then
		mind.hunger = math.min(1, mind.hunger + 0.2 / (if world.alarm then 18 else 40) * (1 + 0.4 * deep(world)) / (world.ease or 1))
		mind.looked = {}
	end

	if not target and Brain.away(mind, CAPSULE) < Hunter.Door then
		mind.near += 0.2
		if mind.near > 4 and mode ~= "Leave" then
			leave(mind, world, 0.6)
			return
		end
	else
		mind.near = 0
	end

	if target then
		local id = target.id
		if mode == "Track" then -- there you are
			Brain.become(mind, now, "Chase")
		elseif mode ~= "Chase" and mode ~= "Notice" then
			mind.target, mind.lost = id, { x = target.x, z = target.z, up = target.up, at = now, dx = 0, dz = 0 }
			if row.scans then -- it has to be sure first
				Brain.stop(mind)
				face(mind, target)
				if mode ~= "Scan" then
					Brain.become(mind, now, "Scan")
					Brain.say(mind, "Scan", 50, world)
				elseif now - mind.since >= row.scans * (1 - 0.12 * deep(world)) then
					Brain.become(mind, now, "Notice")
					Brain.say(mind, "Spot", 120, world)
				end
				return
			end
			Brain.stop(mind)
			face(mind, target)
			Brain.become(mind, now, "Notice")
			Brain.say(mind, "Spot", if row.howls then 220 elseif row.horde then 55 else 60, world) -- others of its kind come to see what is going on
			for _, person in if row.howls then world.people else {} do
				if Brain.away(mind, person) < 34 then
					table.insert(mind.events, { "Hit", person.id, "Howled" } :: any)
				end
			end
			return
		elseif mode == "Notice" then
			face(mind, target)
			if now - mind.since < row.notice then
				return
			end
			Brain.become(mind, now, "Chase")
			mind.chasing, mind.shots = now, 0
		end
		do -- where they are, and which way they are going
			local old = mind.lost
			local gone = if old then now - old.at else 0
			local dx, dz = 0, 0
			if old and gone > 0.05 and gone < 1 and Grid.Storey(old.z) == Grid.Storey(target.z) then -- going through to another storey is no leap
				dx, dz = old.dx * 0.5 + (target.x - old.x) / gone * 0.5, old.dz * 0.5 + (target.z - old.z) / gone * 0.5
			end
			mind.target, mind.lost = id, { x = target.x, z = target.z, up = target.up, at = now, dx = dx, dz = dz }
		end
		local attack = row.attack
		local clear = free(mind) or Grid.sees(world.floor, mind, target)
		if gap <= attack.reach and gap >= (attack.near or 0) and now >= mind.attackAt and clear then
			mind.hit = nil
			Brain.become(mind, now, "Windup")
			mind.locked, mind.aim, mind.sly, mind.thrown, mind.claws, mind.orb = nil, nil, nil, nil, nil, nil
			Brain.say(mind, "Attack", 50, world)
			if not attack.step then
				Brain.stop(mind)
			end
			return
		end
		if now - mind.chasing > row.patience * (if (mind.up or 0) > Upstairs.High then 0.7 else 1) * (if world.rage then 1.3 else 1) / (world.ease or 1) then
			mind.bored[id] = now + 8
			if row.pops then
				vanish(mind, world)
			else
				leave(mind, world)
			end
			return
		end
		if now >= mind.planAt or Brain.arrived(mind) then
			mind.planAt = now + 0.35
			local close = KEEPS[attack.way] or row.keeps ~= nil
			local fits = free(mind) or mind.up ~= nil or Grid.open(world.floor, mind.x, mind.z) -- it never waits halfway round a corner, half in the wall
			if close and fits and gap < (row.keeps or attack.near or 14) and clear then
				Brain.stop(mind) -- near enough, it waits for its next turn
			else
				go(mind, world, target, Hunter.pace(mind, world))
			end
		end
		if Brain.arrived(mind) then
			face(mind, target)
		end
		mind.want = Hunter.pace(mind, world)
		return
	end

	if mode == "Chase" or mode == "Notice" or mode == "Scan" then
		local lost = mind.lost or { x = mind.x, z = mind.z, at = 0, dx = 0, dz = 0 }
		if now - lost.at > Hunter.Lose and row.smells and mind.scent and #mind.scent > 0 and mode == "Chase" then
			Brain.become(mind, now, "Track")
			Brain.say(mind, "Sniff", 30, world)
		elseif now - lost.at > Hunter.Lose then
			if Brain.away(lost, CAPSULE) < 24 or row.calm then
				leave(mind, world, 0.7)
			else
				if Brain.away({ x = lost.x + lost.dx * 1.5, z = lost.z + lost.dz * 1.5 }, CAPSULE) < 24 then -- home, probably
					lost.dx, lost.dz = 0, 0
				end
				local id = Grid.nearest(world.floor, lost.x + lost.dx * 1.5, lost.z + lost.dz * 1.5, lost.up)
				local guess = if id and not free(mind) then Grid.at(world.floor, id) else { x = lost.x + lost.dx * 1.5, z = lost.z + lost.dz * 1.5 }
				Brain.become(mind, now, "Search")
				mind.until_, mind.checks = now + 9 + 2 * deep(world), 2
				go(mind, world, guess, mind.kind.roam * 1.6)
			end
		end
		return
	end

	if mode == "Track" then -- nose on the floor, one step after another
		local scent = mind.scent
		if now - mind.since > 14 or #scent == 0 then
			mind.until_, mind.checks = now + 7, 1
			Brain.become(mind, now, "Search")
		elseif Brain.arrived(mind) or now >= mind.planAt then
			mind.planAt = now + 1
			while #scent > 1 and Brain.away(scent[1], mind) < 7 do
				table.remove(scent, 1)
			end
			local to = table.remove(scent, 1)
			local id = Grid.nearest(world.floor, to.x, to.z, to.up)
			if Brain.away(to, CAPSULE) < Hunter.Door then
				table.clear(scent)
			elseif id then
				go(mind, world, Grid.at(world.floor, id), Hunter.pace(mind, world) * 0.86)
			end
		end
		return
	end

	-- Something made a noise. It goes to the noise, not to whoever made it.
	if now >= (mind.quiet or 0) and mode ~= "Leave" and not row.deaf then
		local sound: any, loudest = nil, 0
		for id, known in mind.known do
			if not known.seen and now - known.at < 0.3 and now >= (mind.bored[id] or 0) then
				local loud = if known.gait == "Sprint" then 48 else 26
				if loud > loudest then
					sound, loudest = known, loud
				end
			end
		end
		for _, noise in noises do
			if (noise.loud >= 50 or noise.kind == "Clatter") and noise.loud > loudest then
				sound, loudest = noise, noise.loud
			end
		end
		if sound and Brain.away(sound, CAPSULE) >= 26 then
			if mode ~= "Investigate" or now >= mind.planAt then
				mind.planAt = now + 0.8
				local same = mind.sound
				if mode ~= "Investigate" or Brain.arrived(mind) or not same or Brain.away(same, sound) > 3 then -- it is on its way there already
					mind.sound = { x = sound.x, z = sound.z, up = sound.up }
					go(mind, world, mind.sound, mind.kind.roam * 1.6)
				end
				if mode ~= "Investigate" then
					Brain.become(mind, now, "Investigate")
					Brain.say(mind, "Sniff", 30, world)
				end
			end
			return
		end
	end

	if mode == "Investigate" then
		if Brain.arrived(mind) then
			Brain.become(mind, now, "Search")
			mind.until_, mind.checks = now + 7, 1
		end
	elseif mode == "Search" then
		if now >= mind.until_ then
			Brain.become(mind, now, "Roam")
			Brain.stop(mind)
			mind.until_ = now
		elseif Brain.arrived(mind) then
			mind.face = mind.yaw + math.sin(now * 2) * 0.4
			if mind.checks > 0 and now - mind.since > 2 then -- and a look round the next corner
				mind.checks -= 1
				local turn, off = mind.random:NextNumber(0, 6.28), mind.random:NextNumber(10, 26)
				local id = Grid.nearest(world.floor, mind.x + math.sin(turn) * off, mind.z + math.cos(turn) * off, mind.up)
				if id then
					go(mind, world, Grid.at(world.floor, id), mind.kind.roam * 1.4)
				end
			end
		end
	elseif mode == "Leave" then
		if now >= mind.until_ then
			Brain.become(mind, now, "Roam")
			mind.until_ = now
		end
	else
		Brain.become(mind, now, "Roam")
		if row.fakes then
			if now >= mind.planAt then
				mind.planAt = now + 1
				mind.strolls = stroll(mind, world)
			end
			if mind.strolls then -- until the next look around. Wandering off in between would give it away
				return
			end
		end
		if Brain.arrived(mind) then
			if mind.prize then
				if Brain.away(mind.prize, mind) < 6 then
					table.insert(mind.events, { "Loot", mind.prize.id } :: any)
					Brain.say(mind, "Loot", 30, world)
				end
				mind.prize = nil
			end
			if row.naps and now - (mind.napAt or 0) > 14 and mind.random:NextNumber() < 0.45 and Brain.away(mind, CAPSULE) > Hunter.Door then
				mind.napAt, mind.until_ = now, now + mind.random:NextNumber(8, 14)
				Brain.become(mind, now, "Pile")
				Brain.say(mind, "Fall", 30, world)
				return
			end
			if not mind.pause then
				mind.pause = now + mind.random:NextNumber(0.6, 2.4)
				if mind.random:NextNumber() < 0.5 then
					Brain.say(mind, "Idle", 26, world)
				end
			elseif now >= mind.pause then
				mind.pause = nil
				roam(mind, world)
			end
		end
	end
end

local function steer(mind: Mind, to: Grid.Point, most: number)
	local gap = (math.atan2(to.x - mind.x, to.z - mind.z) - mind.yaw + math.pi) % (math.pi * 2) - math.pi
	mind.yaw += math.clamp(gap, -most, most)
end

local function creep(mind: Mind, world: World, pace: number, dt: number)
	local x, z = mind.x + math.sin(mind.yaw) * pace * dt, mind.z + math.cos(mind.yaw) * pace * dt
	if free(mind) then
		mind.x, mind.z = x, z
	elseif not Grid.tread(world.floor, mind, x, z) and not Grid.tread(world.floor, mind, x, mind.z) then
		Grid.tread(world.floor, mind, mind.x, z)
	end
	mind.speed = pace
end

local function safe(at: Grid.Point, radius: number): boolean -- see Giant.safe
	return Brain.away(at, CAPSULE) >= 14 + radius
end

-- The end of a shot: the first wall behind them.
local function muzzle(mind: Mind, world: World, to: Grid.Point, reach: number): Grid.Point
	local far = math.max(Brain.away(mind, to), 0.1)
	local dx, dz = (to.x - mind.x) / far, (to.z - mind.z) / far
	local stop = { x = mind.x + dx * 4, z = mind.z + dz * 4 }
	for t = 6, reach, 2 do
		local at = { x = mind.x + dx * t, z = mind.z + dz * t }
		if not Grid.sees(world.floor, mind, at) or not safe(at, 2) then
			break
		end
		stop = at
	end
	return stop
end

local function rest(mind: Mind, world: World, seconds: number)
	mind.until_ = world.now + seconds * (1 - 0.08 * deep(world)) * (if world.rage then 0.8 else 1)
	Brain.become(mind, world.now, if mind.hit then "Won" else "Rest")
	mind.speed = 0
	Brain.stop(mind)
end

local attacks: { [string]: (Mind, World, any, number) -> () } = {}

function attacks.Swipe(mind, world, prey, dt)
	local attack, since = mind.kind.attack, world.now - mind.since
	if prey then
		steer(mind, prey, 7 * dt)
		if Brain.away(mind, prey) > 3 then
			creep(mind, world, attack.step or 0, dt)
		end
	end
	if since >= attack.warn then
		for _, person in world.people do
			local gap = Brain.away(mind, person)
			local front = gap < 1.5 or ((person.x - mind.x) * math.sin(mind.yaw) + (person.z - mind.z) * math.cos(mind.yaw)) / gap > 0.25
			if gap <= attack.jaw and front and (free(mind) or Grid.sees(world.floor, mind, person)) then
				table.insert(mind.events, { "Hit", person.id, attack.why } :: any)
				mind.hit = true
			end
		end
		rest(mind, world, attack.rest)
	end
end

-- Leap and Burst: the spot is marked the moment it is chosen, and everything after that is only falling.
local function pounce(mind: Mind, world: World, prey: any)
	local attack = mind.kind.attack
	local under = attack.way == "Burst"
	local spot
	if prey then
		local wait = attack.warn + (if under then 0 else attack.air :: number)
		spot = { x = prey.x + mind.vx * wait * 0.85, z = prey.z + mind.vz * wait * 0.85 }
	else
		spot = { x = mind.x + math.sin(mind.yaw) * 8, z = mind.z + math.cos(mind.yaw) * 8 }
	end
	local far = Brain.away(mind, spot)
	local most = attack.reach + 5
	if far > most then
		spot = { x = mind.x + (spot.x - mind.x) / far * most, z = mind.z + (spot.z - mind.z) / far * most }
	end
	if not free(mind) then
		local id = Grid.nearest(world.floor, spot.x, spot.z)
		for back = 0.75, 0, -0.25 do -- somebody runs along the edge of the map, and there is no ground anywhere near that spot: leap less far
			if not id then
				spot = { x = mind.x + (spot.x - mind.x) * back, z = mind.z + (spot.z - mind.z) * back }
				id = Grid.nearest(world.floor, spot.x, spot.z)
			end
		end
		local at = if id then Grid.at(world.floor, id) else nil
		spot = if at and Brain.away(at, spot) > 3 then at else spot
		if not Grid.open(world.floor, spot.x, spot.z) and at then
			spot = at
		end
	end
	mind.from, mind.locked = { x = mind.x, z = mind.z }, spot
	if safe(spot, attack.jaw) then
		table.insert(mind.strikes, { kind = if under then "Burst" else "Pounce", x = spot.x, z = spot.z, radius = attack.jaw, wait = attack.warn + (if under then 0 else attack.air), why = attack.why })
	end
end

function attacks.Leap(mind, world, prey, _)
	local attack, since = mind.kind.attack, world.now - mind.since
	if mind.mode == "Windup" then
		if not mind.locked then
			pounce(mind, world, prey)
			face(mind, mind.locked)
		end
		steer(mind, mind.locked, 0.4)
		if since >= attack.warn then
			Brain.become(mind, world.now, "Air")
		end
		return
	end
	local part = math.clamp(since / attack.air, 0, 1)
	mind.x, mind.z = mind.from.x + (mind.locked.x - mind.from.x) * part, mind.from.z + (mind.locked.z - mind.from.z) * part
	mind.high = math.sin(part * math.pi) * (4 + Brain.away(mind.from, mind.locked) * 0.15)
	if part >= 1 then
		mind.high = 0
		mind.attackAt = world.now + attack.rest + 1.2
		Brain.say(mind, "Land", 55, world)
		if mind.kind.splits then
			table.insert(mind.events, { "Split" })
		end
		rest(mind, world, attack.rest)
	end
end

function attacks.Burst(mind, world, prey, dt)
	local attack, since = mind.kind.attack, world.now - mind.since
	if mind.mode == "Windup" then
		if not mind.locked then
			pounce(mind, world, prey)
		end
		local left = attack.warn - since
		if left > dt then -- it is right there when the floor breaks
			mind.x += (mind.locked.x - mind.x) * math.min(1, dt / left * 1.5)
			mind.z += (mind.locked.z - mind.z) * math.min(1, dt / left * 1.5)
		else
			mind.x, mind.z = mind.locked.x, mind.locked.z
			Brain.become(mind, world.now, "Air")
			Brain.say(mind, "Land", 90, world)
		end
		return
	end
	mind.high = math.sin(math.clamp(since / attack.air, 0, 1) * math.pi) * 7
	if since >= attack.air then
		mind.high, mind.attackAt = 0, world.now + attack.rest
		rest(mind, world, attack.rest * 0.4)
		if mind.random:NextNumber() < 0.5 then -- under again, and away
			leave(mind, world, 0.6)
		end
	end
end

function attacks.Line(mind, world, prey, dt)
	local attack, since = mind.kind.attack, world.now - mind.since
	if not mind.locked then
		local aim = if prey then { x = prey.x + mind.vx * attack.warn * 0.75, z = prey.z + mind.vz * attack.warn * 0.75 } else { x = mind.x + math.sin(mind.yaw) * 20, z = mind.z + math.cos(mind.yaw) * 20 }
		mind.locked = muzzle(mind, world, aim, attack.reach)
		table.insert(mind.strikes, { kind = "Zap", x = mind.x, z = mind.z, toX = mind.locked.x, toZ = mind.locked.z, radius = attack.jaw, wait = attack.warn, why = attack.why })
	end
	steer(mind, mind.locked, 9 * dt)
	if since >= attack.warn then
		mind.shots += 1
		if mind.shots >= (attack.shots or 1) then
			mind.shots, mind.attackAt = 0, world.now + attack.rest * 2.6
		else
			mind.attackAt = world.now + attack.rest * 0.5
		end
		rest(mind, world, attack.rest * 0.4)
	end
end

for way, play in Moves({ steer = steer, creep = creep, safe = safe, muzzle = muzzle, rest = rest }) do
	attacks[way] = play
end

-- One contact of a player-directed swipe or flurry. Use the same jaw and facing
-- tests, without letting the brain steer, pick a victim or take over the clock.
function Hunter.contact(mind: Mind, floor: Grid.Floor, point: Grid.Point, reach: number): boolean
	local swing: any = table.clone(mind)
	swing.events, swing.kind, swing.since, swing.claws, swing.hit = {}, table.clone(mind.kind), -1, 0, false
	local attack = table.clone(mind.kind.attack)
	attack.jaw, swing.kind.attack = reach, attack
	attacks[attack.way](swing, { floor = floor, people = { point }, depth = 1, now = 0 } :: any, nil, 0)
	return swing.hit == true
end

-- Is anybody looking at it? Then a statue is only a statue.
function Hunter.watched(mind: Mind, world: World): boolean
	for _, person in world.people do
		local gap = Brain.away(mind, person)
		if person.lookX and gap < 110 then
			local facing = gap < 1 or ((mind.x - person.x) * person.lookX + (mind.z - person.z) * (person.lookZ :: number)) / gap > Hunter.Glance
			if facing and not (person.unlit and gap > 22) and Grid.sees(world.floor, person, mind) then
				return true
			end
		end
	end
	return false
end

-- Called in every step.
function Hunter.move(mind: Mind, world: World, dt: number)
	local row = kind(mind)
	if row.own then
		OWN[row.own].move(mind, world, dt)
		return
	end
	local prey: any = nil
	for _, person in world.people do
		if person.id == mind.target then
			prey = person
		end
	end
	local old = mind.track
	if prey and old and old.id == prey.id and Grid.Storey(old.z) == Grid.Storey(prey.z) then -- which way they are really going
		mind.vx += (math.clamp((prey.x - old.x) / dt, -30, 30) - mind.vx) * 0.3
		mind.vz += (math.clamp((prey.z - old.z) / dt, -30, 30) - mind.vz) * 0.3
	else
		mind.vx, mind.vz = 0, 0
	end
	mind.track = if prey then { id = prey.id, x = prey.x, z = prey.z } else nil
	if row.smells and prey then -- sneaking leaves no trail
		local scent = mind.scent or {}
		mind.scent = scent
		local near = scent[#scent]
		if not prey.crouched and (not near or Brain.away(near, prey) > 5) then
			table.insert(scent, { x = prey.x, z = prey.z, up = prey.up })
			if #scent > 40 then
				table.remove(scent, 1)
			end
		end
		if mind.mode == "Chase" and Brain.away(mind, prey) < 20 then -- it does not need its nose for this
			mind.scent = {}
		end
	end

	if perched(mind, world) then -- also in the middle of an attack
		return
	elseif row.rolls and Snow.step(mind, world, dt) then
		return
	end

	if row.shy then
		mind.still = Hunter.watched(mind, world)
		if mind.still then
			mind.speed = 0
			mind.since += dt -- even an attack waits
			mind.until_ += dt
			mind.chasing += dt
			return
		end
	end
	local mode, since = mind.mode, world.now - mind.since
	if mode == "Windup" or mode == "Air" or mode == "Smoke" then
		attacks[row.attack.way](mind, world, prey, dt)
		return
	elseif mode == "Pop" then
		mind.high = math.sin(math.clamp(since / row.notice, 0, 1) * math.pi) * 5
		if prey then
			steer(mind, prey, 9 * dt)
		end
		if since >= row.notice then
			mind.high, mind.chasing, mind.planAt = 0, world.now, 0
			mind.lost = { x = mind.x, z = mind.z, at = world.now, dx = 0, dz = 0 }
			if prey then
				mind.known[prey.id] = { id = prey.id, x = prey.x, z = prey.z, up = prey.up, at = world.now, seen = true, gait = "Walk" }
			end
			Brain.become(mind, world.now, "Chase")
		end
		return
	elseif mode == "Vanish" then
		if world.now >= mind.until_ then
			Brain.become(mind, world.now, "Gone")
			mind.until_ = world.now + row.peace * (1 - 0.1 * deep(world)) * (if world.rage then 0.5 else 1) * (world.ease or 1)
		end
		return
	elseif mode == "Gone" or mode == "Box" or mode == "Pile" then
		return
	end
	if row.bursts and mode == "Chase" and (world.now - mind.chasing) % (row.bursts[1] + row.bursts[2]) > row.bursts[1] then
		mind.speed = 0 -- it listens for a moment
		return
	end
	Brain.move(mind, dt)
end

return Hunter
