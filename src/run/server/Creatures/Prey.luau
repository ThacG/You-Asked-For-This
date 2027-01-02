--!strict
-- What everything that can be caught has in common: it is wary, it runs, it tires, it hides, it cannot resist food.
-- A kind such as Chicken or Cat brings its numbers, its voice and whatever else it likes to do. Pure rules in map space.
local Brain = require(script.Parent.Brain)
local Grid = require(script.Parent.Grid)
local Turns = require(script.Parent.Parent.Turns)

local Prey = {}

type Mind = Brain.Mind
type World = Brain.World
export type Nature = { fear: number, food: number, run: number, loud: number, visit: boolean?, dash: boolean?, hide: number, [string]: any }
export type Call = { kind: string, loud: number, wait: number?, least: number?, most: number? } -- wait: seconds between two of them
export type Around = { nature: Nature, wary: Brain.Known?, waryFar: number } -- what it knows at this moment
export type Kind = {
	Body: number, Senses: Brain.Senses, Walk: number, Trot: number, Startle: number,
	Fear: { [string]: number }, -- how close someone may come, in studs
	Natures: { [string]: Nature }, Order: { string },
	Says: { Calm: Call, Run: Call, Hide: Call, Tired: Call, Startle: Call, [string]: Call }, -- a mood without a call of its own uses Calm
	legs: (number) -> { run: number, stamina: number, rest: number }, -- by the size of the crew
	nerve: ((Brain.Known) -> number)?, -- how much a person bothers it, 1 is normal
	calm: { [string]: number }?, -- moods in which it lets people come closer
	wants: ((Mind, World, (string, number) -> (), Around) -> ())?, -- more things it may do: call with a name and a score
	acts: { [string]: (Mind, World, boolean, Around) -> () }?, -- how it does them. The boolean: it has only just begun.
	[string]: any,
}

function Prey.new(kind: Kind, x: number, z: number, seed: number, nature: string?): Mind
	local mind = Brain.new(x, z, seed)
	mind.nature = nature or kind.Order[mind.random:NextInteger(1, #kind.Order)]
	mind.stamina, mind.rests, mind.full = 1, 0, 0 -- stamina is a share of the most it can run
	mind.nerves = {} -- how long each person has been standing around in view
	mind.ate = {}
	mind.cluckAt, mind.planAt, mind.until_ = 3, 0, 0
	return mind
end

-- The closest person who is too close, by what it knows. The second result is the closest one it is merely wary of.
local function worries(kind: Kind, mind: Mind, world: World, nature: Nature): (Brain.Known?, Brain.Known?, number)
	local scare, scareBy, wary, waryFar = nil, 0, nil, math.huge
	for id, known in mind.known do
		if world.now - known.at > 1 then
			continue
		end
		local far = Brain.away(mind, known)
		local limit = (kind.Fear[known.gait] * nature.fear * (if mind.mode == "Eat" and Brain.arrived(mind) then 0.65 elseif kind.calm then kind.calm[mind.mode] or 1 else 1) + (mind.nerves[id] or 0) * 1.6)
			* (if kind.nerve then kind.nerve(known) else 1) * (mind.tough or 1) -- a hard one sees you from further, see Toughness
		if limit - far > scareBy then
			scare, scareBy = known, limit - far
		end
		if far < math.max(limit * 1.8, 30) and far < waryFar and known.seen then
			wary, waryFar = known, far
		end
	end
	return scare, wary, waryFar
end

local function dangers(mind: Mind, world: World): { Grid.Danger }
	local list = {}
	for _, known in mind.known do
		if world.now - known.at < 4 then
			table.insert(list, { x = known.x, z = known.z, near = 24 })
		end
	end
	return list
end

-- Somewhere far from everyone it knows about and out of their sight, without running into their arms.
local function flee(kind: Kind, mind: Mind, world: World, pace: number)
	pace *= mind.tough or 1
	local near = dangers(mind, world)
	local floor = world.hop or world.floor -- a rabbit runs right over the furniture, but it comes down again before it stops
	if kind.rolls then
		return kind.rolls(mind, world, near, pace)
	end
	local away, close = nil :: Grid.Point?, math.huge -- straight away from the nearest one, for as long as it has to look for somewhere better
	for _, danger in near do
		local far = Brain.away(mind, danger)
		if far < close then
			close = far
			away = { x = mind.x + (mind.x - danger.x) / math.max(far, 0.1) * 30, z = mind.z + (mind.z - danger.z) / math.max(far, 0.1) * 30 }
		end
	end
	Turns.aim(away)
	local found = Grid.search(floor, mind, 130, nil, near)
	local best, bestScore = nil, -math.huge
	for i = 1, #found.reached, 11 do
		Turns.pause()
		local id = found.reached[i]
		if world.floor.blocked[id] then
			continue
		end
		local at = Grid.at(floor, id)
		local closest, hidden = 90, true
		for _, danger in near do
			closest = math.min(closest, Brain.away(at, danger))
		end
		local score = closest + 26 + found.cost[id] * 0.12 + mind.random:NextNumber(0, 22)
		for _, danger in if score > bestScore then near else {} do -- looking is the slow part, so only where it can still matter
			hidden = hidden and not Grid.sees(world.floor, at, danger)
		end
		score -= if hidden then 0 else 26
		if score > bestScore then
			best, bestScore = id, score
		end
	end
	Turns.aim(nil)
	mind.planAt, mind.fledAt = world.now + (if kind.Natures[mind.nature].dash then 1 else 1.6), world.now
	Brain.follow(mind, if best then Grid.way(floor, found, best, mind, near) else nil, pace)
end

function Prey.go(mind: Mind, world: World, to: Grid.Point, pace: number)
	Brain.follow(mind, Grid.path(world.floor, mind, to), pace)
end

function Prey.closest(mind: Mind, list: { any }, most: number, fine: (any) -> boolean): any
	local best, near = nil, most
	for _, item in list do
		local far = Brain.away(mind, item)
		if far < near and fine(item) then
			best, near = item, far
		end
	end
	return best
end

local function call(kind: Kind, mind: Mind, world: World, nature: Nature)
	if world.now < mind.cluckAt then
		return
	end
	local mode = mind.mode
	if mode ~= "Tired" and mode ~= "Startle" then
		local say: Call = (kind.Says :: any)[mode] or kind.Says.Calm
		local loud = if say.wait then 1 else nature.loud
		mind.cluckAt = world.now + (say.wait or mind.random:NextNumber(say.least :: number, say.most :: number)) / loud -- it cannot keep quiet for ever, not even in hiding
		Brain.say(mind, say.kind, say.loud * loud, world)
	end
end

-- Called about 5 times a second.
function Prey.think(kind: Kind, mind: Mind, world: World)
	local now, nature, legs = world.now, kind.Natures[mind.nature], kind.legs(world.crew)
	local loud = Brain.sense(mind, world, kind.Senses)
	local scare, wary, waryFar = worries(kind, mind, world, nature)
	for id, known in mind.known do -- being stared at gets on its nerves
		local fresh = known.seen and now - known.at < 0.5 and Brain.away(mind, known) < 34 and (known.look or 1) > 0
		mind.nerves[id] = math.clamp((mind.nerves[id] or 0) + (if fresh then (if known.gait == "Still" then 0.06 else 0.2) else -0.1), 0, 12)
	end
	for _, noise in loud do -- a roar or an alarm counts as somebody standing there
		if noise.loud >= 60 then
			mind.known[noise.kind] = { id = noise.kind, x = noise.x, z = noise.z, at = now, seen = false, gait = "Sprint" }
			scare = scare or mind.known[noise.kind]
		end
	end

	local up = world.hop ~= nil and mind.mode == "Run" and not Grid.open(world.floor, mind.x, mind.z) -- on top of something
	if mind.mode == "Tired" then
		if now >= mind.until_ then
			mind.stamina = 0.6
			Brain.become(mind, now, "Wander")
		else
			return
		end
	elseif mind.stamina <= 0 and not up then
		mind.until_ = now + legs.rest + mind.rests -- every rest is longer than the last, so not giving up pays
		mind.rests += 1
		Brain.stop(mind)
		Brain.become(mind, now, "Tired")
		Brain.say(mind, kind.Says.Tired.kind, kind.Says.Tired.loud, world)
		return
	elseif mind.mode == "Startle" then
		if now - mind.since >= kind.Startle then
			Brain.become(mind, now, "Run")
			flee(kind, mind, world, legs.run * nature.run)
		end
		return
	elseif mind.mode == "Run" then
		local sensed = 0
		for _, known in mind.known do
			if Brain.away(mind, known) < (if known.seen then 55 else 34) then -- steps far behind it do not count
				sensed = math.max(sensed, known.at)
			end
		end
		if now - sensed > 1.2 and not up then
			mind.until_ = now + mind.random:NextNumber(8, 12)
			Brain.become(mind, now, if mind.random:NextNumber() < nature.hide then "Hide" else "Wander")
			mind.spot = nil
			Brain.stop(mind)
			mind.cluckAt = now + 5
		elseif (Brain.arrived(mind) and now - mind.fledAt > 0.5) or (now >= mind.planAt and scare) then
			flee(kind, mind, world, legs.run * nature.run)
		end
		call(kind, mind, world, nature)
		return
	elseif scare then
		if mind.mode == "Hide" then -- already nervous, so no pause
			Brain.become(mind, now, "Run")
			flee(kind, mind, world, legs.run * nature.run)
		else
			Brain.stop(mind)
			mind.face = math.atan2(scare.x - mind.x, scare.z - mind.z)
			Brain.become(mind, now, "Startle")
			Brain.say(mind, kind.Says.Startle.kind, kind.Says.Startle.loud, world)
		end
		mind.cluckAt = now + 0.8
		return
	end

	-- Nothing is wrong right now: score what it could do.
	local lure = Prey.closest(mind, world.lures, 48, function(item)
		return Brain.away(mind, item) < 16 or Grid.sees(world.floor, mind, item)
	end)
	local meal = Prey.closest(mind, world.food, 130, function(item)
		return now - (mind.ate[item] or -99) > 45
	end)
	local best, bestScore = "Wander", 20
	local function option(name: string, score: number)
		if mind.mode == name then
			score += 8
		end
		if score > bestScore then
			best, bestScore = name, score
		end
	end
	if mind.mode == "Wander" then
		bestScore += 8
	end
	if mind.mode == "Hide" and now < mind.until_ then
		option("Hide", 60)
	end
	if wary then
		option("Watch", 50)
		if nature.visit and waryFar > 13 and wary.gait ~= "Sprint" then
			option("Visit", 58)
		end
	end
	if mind.bait then
		option("Eat", 70)
	elseif lure then
		option("Lure", 62 * nature.food)
	end
	if meal then
		option("Eat", math.min(10 + (now - mind.full) * 0.8, 44) * nature.food)
	end
	if mind.mode == "Eat" and mind.meal and now < mind.until_ then
		option("Eat", 46) -- it does not walk away from half a meal
	end

	local around: Around = { nature = nature, wary = wary, waryFar = waryFar }
	if kind.wants then
		kind.wants(mind, world, option, around)
	end

	local changed = best ~= mind.mode
	Brain.become(mind, now, best)
	if kind.acts and kind.acts[best] then
		kind.acts[best](mind, world, changed, around)
	elseif best == "Wander" then
		if changed or (Brain.arrived(mind) and now >= mind.until_) then
			local to = world.spots[mind.random:NextInteger(1, #world.spots)]
			for _ = 1, 6 do
				local far = Brain.away(mind, to)
				if far > 25 and far < 95 then
					break
				end
				to = world.spots[mind.random:NextInteger(1, #world.spots)]
			end
			local dash = nature.dash and mind.random:NextNumber() < 0.35
			Prey.go(mind, world, to, if dash then kind.Trot * 1.5 else kind.Walk)
			mind.until_ = now + mind.random:NextNumber(4, 9)
		end
	elseif best == "Hide" then
		if not mind.spot then
			mind.spot = Prey.closest(mind, world.hides, 55, function(item)
				for _, known in mind.known do
					if Grid.sees(world.floor, item, known) then
						return false
					end
				end
				return true
			end) or { x = mind.x, z = mind.z }
			Prey.go(mind, world, mind.spot, kind.Trot)
		end
	elseif best == "Watch" then
		Brain.stop(mind);
		(mind :: any).face = math.atan2((wary :: any).x - mind.x, (wary :: any).z - mind.z)
	elseif best == "Visit" then
		if changed or now >= mind.planAt then
			Prey.go(mind, world, wary :: any, kind.Walk)
			mind.planAt = now + 1
		end
	elseif best == "Lure" then
		if Brain.away(mind, lure) < 2.6 then
			Brain.stop(mind)
			mind.face = math.atan2(lure.x - mind.x, lure.z - mind.z)
			mind.meal, mind.until_, mind.full = nil, now + 7, now
			mind.bait = lure.id
			Brain.become(mind, now, "Eat")
		elseif changed or Brain.arrived(mind) then
			Prey.go(mind, world, lure, kind.Trot)
		end
	elseif best == "Eat" then
		if mind.bait then
			local there = false
			for _, item in world.lures do
				there = there or item.id == mind.bait
			end
			if not there or now >= mind.until_ then
				if there then
					table.insert(mind.events, { "Ate", mind.bait })
				end
				mind.bait, mind.until_ = nil, 0
			end
		elseif changed or (mind.meal ~= meal and now >= mind.until_) then
			mind.meal, mind.until_ = meal, math.huge
			Prey.go(mind, world, meal, kind.Walk)
		elseif Brain.arrived(mind) and mind.until_ == math.huge then
			mind.until_ = now + mind.random:NextNumber(7, 12)
			mind.ate[mind.meal] = now + 12
			mind.full = now + 12
		end
	end
	if mind.mode ~= "Eat" then
		mind.bait = nil
	end
	call(kind, mind, world, nature)
end

-- Called every step, with the time since the last one.
function Prey.move(kind: Kind, mind: Mind, world: World, dt: number)
	local legs = kind.legs(world.crew)
	if mind.mode == "Run" then
		mind.stamina -= dt / (legs.stamina * (mind.tough or 1))
	elseif mind.mode ~= "Tired" then
		mind.stamina = math.min(1, mind.stamina + dt / 14)
	end
	Brain.move(mind, dt)
end

return Prey
