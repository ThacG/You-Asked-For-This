--!strict
-- The chicken: what it is like and what it does. It wants food and peace, and it cannot run for long.
local Brain = require(script.Parent.Brain)
local Grid = require(script.Parent.Grid)

local Chicken = {}

type Mind = Brain.Mind
type World = Brain.World
export type Nature = { fear: number, food: number, run: number, loud: number, visit: boolean?, dash: boolean?, hide: number }

Chicken.Body = 2
Chicken.Senses = { sight = 62, crouched = 34, view = math.cos(math.rad(125)), close = 3 } -- it cannot see behind itself
Chicken.Walk, Chicken.Trot = 6, 10
Chicken.Fear = { Sprint = 44, Walk = 27, Sneak = 8, Still = 9 } -- how close someone may come, in studs
Chicken.Startle = 0.25 -- it jumps before it runs
Chicken.Natures = {
	Timid = { fear = 1.35, food = 0.8, run = 1.04, loud = 0.8, hide = 0.95 },
	Greedy = { fear = 0.9, food = 1.7, run = 1, loud = 1, hide = 0.6 },
	Chaotic = { fear = 1, food = 1, run = 1.05, loud = 1.5, dash = true, hide = 0.35 },
	Curious = { fear = 0.75, food = 1, run = 1, loud = 1, visit = true, hide = 0.6 },
	Lazy = { fear = 0.6, food = 1.2, run = 0.92, loud = 0.7, hide = 0.8 },
} :: { [string]: Nature }
Chicken.Order = { "Timid", "Greedy", "Chaotic", "Curious", "Lazy" }

-- A crew of one gets a slower chicken that tires sooner.
function Chicken.legs(crew: number): { run: number, stamina: number, rest: number }
	local more = math.clamp(crew, 1, 4) - 1
	return { run = 22 + more * 0.4, stamina = 8 + more, rest = 3 - more * 0.3 }
end

function Chicken.new(x: number, z: number, seed: number, nature: string?): Mind
	local mind = Brain.new(x, z, seed)
	mind.nature = nature or Chicken.Order[mind.random:NextInteger(1, #Chicken.Order)]
	mind.stamina, mind.rests, mind.full = 1, 0, 0 -- stamina is a share of the most it can run
	mind.nerves = {} -- how long each person has been standing around in view
	mind.ate = {}
	mind.cluckAt, mind.planAt, mind.until_ = 3, 0, 0
	return mind
end

-- The closest person who is too close, by what the chicken knows. The second result is the closest one it is merely wary of.
local function worries(mind: Mind, world: World, nature: Nature): (Brain.Known?, Brain.Known?, number)
	local scare, scareBy, wary, waryFar = nil, 0, nil, math.huge
	for id, known in mind.known do
		if world.now - known.at > 1 then
			continue
		end
		local far = Brain.away(mind, known)
		local limit = Chicken.Fear[known.gait] * nature.fear * (if mind.mode == "Eat" and Brain.arrived(mind) then 0.65 else 1) + (mind.nerves[id] or 0) * 1.6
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
local function flee(mind: Mind, world: World, pace: number)
	local near = dangers(mind, world)
	local found = Grid.search(world.floor, mind, 130, nil, near)
	local best, bestScore = nil, -math.huge
	for i = 1, #found.reached, 11 do
		local id = found.reached[i]
		local at = Grid.at(world.floor, id)
		local closest, hidden = 90, true
		for _, danger in near do
			closest = math.min(closest, Brain.away(at, danger))
			hidden = hidden and not Grid.sees(world.floor, at, danger)
		end
		local score = closest + (if hidden then 26 else 0) + found.cost[id] * 0.12 + mind.random:NextNumber(0, 22)
		if score > bestScore then
			best, bestScore = id, score
		end
	end
	mind.planAt, mind.fledAt = world.now + (if Chicken.Natures[mind.nature].dash then 1 else 1.6), world.now
	Brain.follow(mind, if best then Grid.way(world.floor, found, best, mind, near) else nil, pace)
end

local function go(mind: Mind, world: World, to: Grid.Point, pace: number)
	Brain.follow(mind, Grid.path(world.floor, mind, to), pace)
end

local function closest(mind: Mind, list: { any }, most: number, fine: (any) -> boolean): any
	local best, near = nil, most
	for _, item in list do
		local far = Brain.away(mind, item)
		if far < near and fine(item) then
			best, near = item, far
		end
	end
	return best
end

local function cluck(mind: Mind, world: World, nature: Nature)
	if world.now < mind.cluckAt then
		return
	elseif mind.mode == "Run" then
		mind.cluckAt = world.now + 2.6
		Brain.say(mind, "Squawk", 90, world)
	elseif mind.mode == "Hide" then
		mind.cluckAt = world.now + 6 -- it cannot keep quiet for ever
		Brain.say(mind, "Peep", 34, world)
	elseif mind.mode ~= "Tired" and mind.mode ~= "Startle" then
		mind.cluckAt = world.now + mind.random:NextNumber(5, 9) / nature.loud
		Brain.say(mind, "Cluck", 55 * nature.loud, world)
	end
end

-- Called about 5 times a second.
function Chicken.think(mind: Mind, world: World)
	local now, nature, legs = world.now, Chicken.Natures[mind.nature], Chicken.legs(world.crew)
	local loud = Brain.sense(mind, world, Chicken.Senses)
	local scare, wary, waryFar = worries(mind, world, nature)
	for id, known in mind.known do -- being stared at gets on its nerves
		local fresh = known.seen and now - known.at < 0.5 and Brain.away(mind, known) < 34
		mind.nerves[id] = math.clamp((mind.nerves[id] or 0) + (if fresh then (if known.gait == "Still" then 0.06 else 0.2) else -0.1), 0, 12)
	end
	for _, noise in loud do -- a roar or an alarm counts as somebody standing there
		if noise.loud >= 60 then
			mind.known[noise.kind] = { id = noise.kind, x = noise.x, z = noise.z, at = now, seen = false, gait = "Sprint" }
			scare = scare or mind.known[noise.kind]
		end
	end

	if mind.mode == "Tired" then
		if now >= mind.until_ then
			mind.stamina = 0.6
			Brain.become(mind, now, "Wander")
		else
			return
		end
	elseif mind.stamina <= 0 then
		mind.until_ = now + legs.rest + mind.rests -- every rest is longer than the last, so not giving up pays
		mind.rests += 1
		Brain.stop(mind)
		Brain.become(mind, now, "Tired")
		Brain.say(mind, "Pant", 40, world)
		return
	elseif mind.mode == "Startle" then
		if now - mind.since >= Chicken.Startle then
			Brain.become(mind, now, "Run")
			flee(mind, world, legs.run * nature.run)
		end
		return
	elseif mind.mode == "Run" then
		local sensed = 0
		for _, known in mind.known do
			if Brain.away(mind, known) < (if known.seen then 55 else 34) then -- steps far behind it do not count
				sensed = math.max(sensed, known.at)
			end
		end
		if now - sensed > 1.2 then
			mind.until_ = now + mind.random:NextNumber(8, 12)
			Brain.become(mind, now, if mind.random:NextNumber() < nature.hide then "Hide" else "Wander")
			mind.spot = nil
			Brain.stop(mind)
			mind.cluckAt = now + 5
		elseif (Brain.arrived(mind) and now - mind.fledAt > 0.5) or (now >= mind.planAt and scare) then
			flee(mind, world, legs.run * nature.run)
		end
		cluck(mind, world, nature)
		return
	elseif scare then
		if mind.mode == "Hide" then -- already nervous, so no pause
			Brain.become(mind, now, "Run")
			flee(mind, world, legs.run * nature.run)
		else
			Brain.stop(mind)
			mind.face = math.atan2(scare.x - mind.x, scare.z - mind.z)
			Brain.become(mind, now, "Startle")
			Brain.say(mind, "Startle", 60, world)
		end
		mind.cluckAt = now + 0.8
		return
	end

	-- Nothing is wrong right now: score what it could do.
	local lure = closest(mind, world.lures, 48, function(item)
		return Brain.away(mind, item) < 16 or Grid.sees(world.floor, mind, item)
	end)
	local meal = closest(mind, world.food, 130, function(item)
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

	local changed = best ~= mind.mode
	Brain.become(mind, now, best)
	if best == "Wander" then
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
			go(mind, world, to, if dash then Chicken.Trot * 1.5 else Chicken.Walk)
			mind.until_ = now + mind.random:NextNumber(4, 9)
		end
	elseif best == "Hide" then
		if not mind.spot then
			mind.spot = closest(mind, world.hides, 55, function(item)
				for _, known in mind.known do
					if Grid.sees(world.floor, item, known) then
						return false
					end
				end
				return true
			end) or { x = mind.x, z = mind.z }
			go(mind, world, mind.spot, Chicken.Trot)
		end
	elseif best == "Watch" then
		Brain.stop(mind);
		(mind :: any).face = math.atan2((wary :: any).x - mind.x, (wary :: any).z - mind.z)
	elseif best == "Visit" then
		if changed or now >= mind.planAt then
			go(mind, world, wary :: any, Chicken.Walk)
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
			go(mind, world, lure, Chicken.Trot)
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
			go(mind, world, meal, Chicken.Walk)
		elseif Brain.arrived(mind) and mind.until_ == math.huge then
			mind.until_ = now + mind.random:NextNumber(7, 12)
			mind.ate[mind.meal] = now + 12
			mind.full = now + 12
		end
	end
	if mind.mode ~= "Eat" then
		mind.bait = nil
	end
	cluck(mind, world, nature)
end

-- Called every step, with the time since the last one.
function Chicken.move(mind: Mind, world: World, dt: number)
	local legs = Chicken.legs(world.crew)
	if mind.mode == "Run" then
		mind.stamina -= dt / legs.stamina
	elseif mind.mode ~= "Tired" then
		mind.stamina = math.min(1, mind.stamina + dt / 14)
	end
	Brain.move(mind, dt)
end

return Chicken
