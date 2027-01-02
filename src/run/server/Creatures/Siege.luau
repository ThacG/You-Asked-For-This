--!strict
-- What a hunter does about somebody it cannot get to: on a roof without a way up, behind a door that is too narrow, on a platform in the
-- trees, or upstairs while two others are up there already. It never stands with its nose against the wall. It waits a few steps away from
-- the door or the stairs they have to come out of, walks round the building, loses interest after a while and comes back some other time.
-- And the one guard against getting stuck, for everything that hunts: two seconds without getting anywhere, and it looks for another way.
-- Runs before and after the brain of every hunter, whatever it is. Pure rules in map space.
local Brain = require(script.Parent.Brain)
local Grid = require(script.Parent.Grid)
local Turns = require(script.Parent.Parent.Turns)
local Upstairs = require(script.Parent.Parent.Upstairs)

local Siege = {}

export type State = { id: any, since: number, ends: number, x: number, z: number, up: number?, exit: Grid.Point?, planAt: number, sign: number, rounds: boolean, moveAt: number }

Siege.Stand = { 8, 15 } -- it stands this far from the way out, so that somebody quick gets past
Siege.Gone = 12 -- seconds until somebody it gave up on is of interest again
Siege.Stuck = 2 -- seconds without progress
Siege.Shun = 6 -- and for so long it takes no way past the same spot
Siege.Climb = 15 -- so many seconds longer at most it looks for somebody while it is still on its way up or down to where they were
Siege.Reach = 150 -- how far the way out may be from where they are, on foot
local WANTS = { Chase = true, Stalk = true, Track = true, Notice = true, Roam = true, Search = true, Investigate = true } :: { [string]: boolean } -- in between, not in the middle of an attack
local AFTER = { Chase = true, Stalk = true, Track = true } :: { [string]: boolean }
-- Animals walk round and round a building. The others mostly wait.
local PROWLS = { Dinosaur = true, Werewolf = true, Bear = true, Gorilla = true, Tiger = true, Dragon = true, Yeti = true, Goose = true, Spider = true, Snake = true, Bees = true, Crocodile = true, Frog = true, Bat = true } :: { [string]: boolean }

local function away(a: any, b: any): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

local function size(mind: any): number
	return math.max(1, mind.size or 1)
end

local function holds(mind: any, layer: any, now: number): boolean -- one that was sent away or beaten up there no longer counts
	local at = layer.crowd[mind]
	return at ~= nil and now - at < 1 and now >= at
end

local function full(mind: any, layer: any, now: number): boolean
	local others = 0
	for other in layer.crowd do
		others += if other ~= mind and holds(other, layer, now) then 1 else 0
	end
	return others >= Upstairs.Crowd and not holds(mind, layer, now)
end

-- Can it ever lay a hand on somebody there? Cheap: everything its floor holds can be walked to, see Hunter.floor.
function Siege.reaches(mind: any, world: any, person: any): boolean
	local floor, row = world.floor, mind.kind
	if row and (row.walls or row.under) then
		return true
	end
	local attack = row and row.attack
	local up = person.up or 0
	if attack and attack.way ~= "Swipe" and attack.reach >= 14 and Brain.away(mind, person) <= attack.reach and Grid.sees(floor, mind, person) then
		return true -- it does not have to go there
	end
	local layer = floor.upper
	local id = Grid.nearest(floor, person.x, person.z, person.up)
	if not id then
		return false
	end
	local at = Grid.at(floor, id)
	if math.abs(up - (at.up or 0)) > Upstairs.Apart * size(mind) then
		return false
	elseif (at.up or 0) > Upstairs.High and layer and full(mind, layer, world.now) then
		return false
	end
	local arm = if attack and attack.reach < 14 then math.max(4, attack.reach) else 8 * size(mind)
	return away(at, person) <= arm and Grid.sees(floor, at, person)
end

-- Where somebody has to come out to meet it: the first spot on their way that it can stand on.
function Siege.exit(world: any, person: any): Grid.Point?
	local floor, feet = world.floor, world.feet
	local upper = floor.upper
	local home = upper and (person.up or 0) > Upstairs.High and Upstairs.at(upper, person.x, person.z)
	local known = if home then upper.exits[home] else nil
	if known and Grid.open(floor, known.x, known.z) then
		return known
	end
	if feet then
		local found = Grid.search(feet, person, Siege.Reach, nil, nil, function(x: number, z: number, up: number?): boolean
			return (up or 0) < 2 and Grid.open(floor, x, z)
		end)
		local last = found.reached[#found.reached]
		local at = if last then Grid.at(feet, last) else nil
		if at and (at.up or 0) < 2 and Grid.open(floor, at.x, at.z) then
			local exit = { x = at.x, z = at.z }
			if home and upper then
				upper.exits[home] = exit
			end
			return exit
		end
	end
	local best, near = nil, math.huge -- no way out on foot, so the closest spot there is
	for ring = 0, 40, 4 do
		for angle = 0, 6.2, math.pi / 8 do
			local at = { x = person.x + math.sin(angle) * ring, z = person.z + math.cos(angle) * ring }
			if ring < near and Grid.open(floor, at.x, at.z) then
				best, near = at, ring
			end
		end
	end
	return best
end

-- A few steps back from there, in the open and with a view of it.
local function stand(mind: any, floor: Grid.Floor, exit: Grid.Point): Grid.Point
	local found = Grid.search(floor, exit, Siege.Stand[2] + (if mind.big then 4 else 0))
	local best, score = exit, -math.huge
	for i = 1, #found.reached, 3 do
		Turns.pause()
		local id = found.reached[i]
		local at = Grid.at(floor, id)
		local far = away(at, exit)
		if far >= Siege.Stand[1] and not at.up and Brain.away(at, { x = 0, z = 0 }) > 34 then
			local room = 0
			for _, way in { { 4, 0 }, { -4, 0 }, { 0, 4 }, { 0, -4 } } do
				room += if Grid.open(floor, at.x + way[1], at.z + way[2]) then 1 else 0
			end
			local good = room * 4 - away(at, mind) * 0.3 + (if Grid.sees(floor, at, exit) then 10 else 0)
			if good > score then
				best, score = at, good
			end
		end
	end
	return best
end

local function finish(mind: any, world: any, peace: number)
	local one = mind.siege
	mind.siege = nil
	mind.gone = mind.gone or {}
	mind.gone[one.id] = world.now + peace
	mind.known[one.id] = nil
	mind.target = nil
	mind.planAt = world.now
end

-- Off somewhere else for a while.
local function bored(mind: any, world: any)
	local one = mind.siege
	finish(mind, world, Siege.Gone * (world.ease or 1))
	local best, most = nil, -math.huge
	for _, spot in world.rooms do
		local far = away(spot, one)
		local score = math.min(far, 90) - math.max(0, far - 140) - away(spot, mind) * 0.2 + mind.random:NextNumber(0, 30) - (if Brain.away(spot, { x = 0, z = 0 }) < 55 then 200 else 0)
		if score > most then
			best, most = spot, score
		end
	end
	Brain.become(mind, world.now, if mind.kind and mind.kind.own then "Roam" else "Leave")
	mind.until_ = world.now + 8 * (world.ease or 1)
	Brain.follow(mind, if best then Grid.path(world.floor, mind, best) else nil, if mind.kind then mind.kind.roam * 1.4 else 12)
	Brain.say(mind, if mind.kind then "Idle" else "Grumble", 30, world)
end

local function person(world: any, id: any): any
	for _, one in world.people do
		if one.id == id then
			return one
		end
	end
	return nil
end

-- One thought of somebody who waits. False when there is nothing to wait for any more.
local function wait_(brain: any, mind: any, world: any): boolean
	local one, now, row = mind.siege :: State, world.now, mind.kind
	if row then
		Brain.sense(mind, world, { sight = row.sight, crouched = row.crouched, view = math.cos(math.rad(math.min(row.view, 179.9))), close = row.close })
	else
		Brain.sense(mind, world, brain.Senses)
	end
	local whom = person(world, one.id)
	if not whom or Brain.away(whom, { x = 0, z = 0 }) < 24 or mind.haul or mind.full then
		finish(mind, world, 0)
		return false
	elseif now >= (one :: any).lookAt then
		(one :: any).lookAt = now + 0.35
		if now >= (one :: any).cut and Siege.reaches(mind, world, whom) then -- they came down, or there is room upstairs now
			mind.siege, mind.planAt = nil, now
			return false
		end
		for id, known in mind.known do -- somebody easier
			local other = if id ~= one.id and known.seen and now - known.at < 0.4 and not (world.taken and world.taken[id]) then person(world, id) else nil
			if other and Brain.away(other, mind) < 60 and Brain.away(other, { x = 0, z = 0 }) > 30 and Siege.reaches(mind, world, other) then
				finish(mind, world, 5)
				return false
			end
		end
	end
	if now >= one.ends then
		bored(mind, world)
		return true
	end
	if away(one, whom) > 6 or math.abs((one.up or 0) - (whom.up or 0)) > 5 then
		one.x, one.z, one.up, one.exit, one.moveAt = whom.x, whom.z, whom.up, nil, now
	end
	local pace = if row then (row.roam + row.run) / 2 else 13
	if not one.exit and now >= one.planAt then
		one.planAt = now + 2
		one.exit = Siege.exit(world, whom)
		if one.exit then
			Brain.follow(mind, Grid.path(world.floor, mind, stand(mind, world.floor, one.exit :: Grid.Point)), pace)
		else
			one.ends = math.min(one.ends, now + 2)
		end
		return true
	end
	if not Brain.arrived(mind) then
		one.moveAt = now + 2.5 + mind.random:NextNumber(0, 2)
		return true
	end
	local exit = one.exit or one
	mind.face = math.atan2(exit.x - mind.x, exit.z - mind.z) + math.sin(now * 1.4) * 0.35
	local turn = now - one.since > (one.ends - one.since) * (if one.rounds then 0.15 else 0.55)
	if turn and now >= one.moveAt and now >= one.planAt then -- round the building, a quarter at a time
		one.planAt = now + 1
		one.moveAt = now + 1.5
		local home = world.floor.upper and Upstairs.at(world.floor.upper, one.x, one.z)
		local middle = home or one
		local far = math.clamp(away(mind, middle), 8, 60)
		local angle = math.atan2(mind.x - middle.x, mind.z - middle.z)
		for _, part in { 1.4, 1, 0.6 } do
			local to = { x = middle.x + math.sin(angle + one.sign * part) * far, z = middle.z + math.cos(angle + one.sign * part) * far }
			local id = Grid.nearest(world.floor, to.x, to.z)
			local at = if id then Grid.at(world.floor, id) else nil
			if at and away(at, to) < 12 and Brain.away(at, { x = 0, z = 0 }) > 40 then
				Brain.follow(mind, Grid.path(world.floor, mind, at), if row then row.roam * 1.3 else 11)
				if mind.random:NextNumber() < 0.4 then
					Brain.say(mind, if row then "Idle" else "Sniff", 26, world)
				end
				return true
			end
		end
		one.sign = -one.sign
	end
	return true
end

-- cut: the way there is only closed for now, so it asks again after a few seconds
local function begin(mind: any, world: any, whom: any, cut: number?)
	local now, row = world.now, mind.kind
	local lasts = math.clamp((if row then row.patience else 24) * 0.55, 8, 15) / math.max(1, world.ease or 1) * (if world.rage then 1.3 else 1)
	local prowls = PROWLS[mind.name or "Dinosaur"] == true
	mind.siege = { id = whom.id, since = now, ends = now + lasts, x = whom.x, z = whom.z, up = whom.up, planAt = now, moveAt = now + 3, sign = if mind.random:NextNumber() < 0.5 then 1 else -1, rounds = prowls, lookAt = now + 0.3, cut = cut or 0 }
	Brain.stop(mind)
	if not (row and row.own) then
		Brain.become(mind, now, "Search")
		mind.until_, mind.target, mind.checks = now + lasts + 2, whom.id, if row then 0 else {}
	end
	Brain.say(mind, if row then "Idle" else "Sniff", 30, world)
end
Siege.begin = begin

-- In place of the brain's own think, called about 5 times a second.
function Siege.think(brain: any, mind: any, world: any)
	local now = world.now
	if not world.feet then
		brain.think(mind, world)
		return
	end
	if mind.siege then
		if not WANTS[mind.mode] then -- something happened to it
			mind.siege = nil
		elseif wait_(brain, mind, world) then
			return
		end
	end
	local gone = mind.gone
	if gone and next(gone) then -- it has given up on them, and does not see them as long as they stay where they are
		local left = {}
		for _, one in world.people do
			if now < (gone[one.id] or 0) and not Siege.reaches(mind, world, one) then
				mind.known[one.id] = nil
			else
				gone[one.id] = nil
				table.insert(left, one)
			end
		end
		world.people = left
	end
	brain.think(mind, world)
	now = world.now -- it may have taken several steps, see Turns
	local layer, last = world.floor.upper, mind.way[#mind.way]
	if layer and last and (last.up or 0) > Upstairs.High and (mind.up or 0) <= Upstairs.High then -- on its way up, after somebody or only after a sound
		if not full(mind, layer, now) then
			layer.crowd[mind] = now
		else
			local whom, near = nil :: any, 14
			for _, one in world.people do
				local far = Brain.away(one, last)
				if far < near then
					whom, near = one, far
				end
			end
			if whom then
				begin(mind, world, whom)
			else
				Brain.stop(mind)
			end
			return
		end
	end
	if mind.mode == "Investigate" and now >= (mind.askAt or 0) then -- steps over its head, and no way up
		local id, near = nil, 45
		for other, known in mind.known do
			local far = away(known, mind)
			if now - known.at < 0.5 and far < near then
				id, near = other, far
			end
		end
		local whom = person(world, id)
		if whom then
			mind.askAt = now + 0.35
			if Brain.away(whom, { x = 0, z = 0 }) > 26 and not Siege.reaches(mind, world, whom) then
				begin(mind, world, whom)
				return
			end
		end
	end
	local id = mind.target
	if id ~= nil and WANTS[mind.mode] and (AFTER[mind.mode] or mind.kind and mind.kind.own) and now >= (mind.askAt or 0) then
		mind.askAt = now + 0.35
		local whom = person(world, id)
		local known = mind.known[id]
		if whom and known and now - known.at < 1 and not mind.haul and not mind.full and not mind.meal and Brain.away(whom, { x = 0, z = 0 }) > 24 and Brain.away(mind, whom) < 110 then
			if not Siege.reaches(mind, world, whom) then
				begin(mind, world, whom)
			end
		end
	end
end

-- Can its hands get at somebody? Not through a floor, and not much further up or down than it is tall.
function Siege.touches(floor: Grid.Floor, mine: Grid.Point, theirs: Grid.Point, scale: number?): boolean
	local low, high = mine.up or 0, theirs.up or 0
	local rise = math.abs(high - low)
	if rise > (if low > Upstairs.High then Upstairs.Apart else 7.5) * math.max(1, scale or 1) then
		return false
	end
	return math.max(low, high) <= Upstairs.High or rise <= 2 or Grid.sees(floor, mine, theirs)
end

-- It stands on the stairs and floors that are there. When they are gone, because the building broke or something carried it away, it drops.
function Siege.settle(mind: any, world: any, dt: number)
	local layer = world.floor.upper
	if mind.up then
		local held = layer and (Upstairs.near(layer, mind.x, mind.z, mind.up, 2, 3) or mind.up < Upstairs.Low and Upstairs.at(layer, mind.x, mind.z, Upstairs.Feet + 3))
		if not held and not (mind.kind and (mind.kind.walls or mind.kind.under)) then
			mind.up -= 45 * dt
			mind.siege = nil
			Brain.stop(mind)
			if mind.up <= 0 then
				mind.up = nil
				local id = if Grid.open(world.floor, mind.x, mind.z) then nil else Grid.nearest(world.floor, mind.x, mind.z)
				if id then
					local at = Grid.at(world.floor, id)
					mind.x, mind.z = at.x, at.z
				end
			end
		end
	end
	if layer then
		local last = mind.way[#mind.way]
		local climbs = last ~= nil and (last.up or 0) > Upstairs.High and not Brain.arrived(mind)
		if (mind.up or 0) > Upstairs.High or climbs and not full(mind, layer, world.now) then -- its place is kept until it is there, however seldom it thinks
			layer.crowd[mind] = world.now
		elseif climbs then -- it set out before its thought was finished
			Brain.stop(mind)
		end
	end
end

-- After every step: who is upstairs, who fell with the building, and who is going nowhere. still: it is not supposed to move right now.
function Siege.step(mind: any, world: any, dt: number, still: boolean?)
	local now = world.now
	Siege.settle(mind, world, dt)
	if mind.shun and now >= mind.shun.till then
		mind.shun = nil
	end
	local to = mind.way[#mind.way]
	if mind.mode ~= "Search" or mind.siege then
		mind.climbed = nil
	elseif to and not Brain.arrived(mind) and mind.until_ and math.abs((to.up or 0) - (mind.up or 0)) > 1 and (mind.climbed or 0) < Siege.Climb then -- its time begins when it is there
		mind.climbed = (mind.climbed or 0) + dt
		mind.until_ += dt
	end
	local mark = mind.mark
	local wants = not still and not mind.still and WANTS[mind.mode] and (not Brain.arrived(mind) or mind.mode == "Chase")
	if not wants or not mark or away(mark, mind) > 1.2 or math.abs((mind.up or 0) - mark.up) > 1 then
		mind.mark = { x = mind.x, z = mind.z, up = mind.up or 0, at = now }
		return
	elseif now - mark.at < Siege.Stuck then
		return
	end
	mark.at = now
	local goal = mind.way[mind.step]
	if goal then -- something holds it here
		local far = math.max(away(goal, mind), 0.1)
		local ahead = math.min(far, 4)
		mind.shun = { x = mind.x + (goal.x - mind.x) / far * ahead, z = mind.z + (goal.z - mind.z) / far * ahead, near = 7, till = now + Siege.Shun }
		mind.stucks = (mind.stucks or 0) + 1
		Brain.stop(mind)
		mind.planAt = now
	elseif world.feet and mind.target ~= nil and not mind.siege then -- it is as close as it gets, and that is not close enough
		local whom = person(world, mind.target)
		local attack = mind.kind and mind.kind.attack
		local arm = if attack then attack.reach else 10 * size(mind)
		if whom and not (Brain.away(mind, whom) <= arm and (mind.kind and mind.kind.walls or Grid.sees(world.floor, mind, whom))) then
			begin(mind, world, whom, now + 4)
		end
	end
end

return Siege
