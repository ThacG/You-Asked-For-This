--!strict
-- The dinosaur works in loss prevention. It creeps up on whoever is not looking, chases what it can see and searches where you were heading.
-- Fair play: every attack announces itself first and it never waits at the capsule. It only acts on what it noticed, with one
-- exception: the longer it meets nobody, the more its rounds lead towards the crew. After a chase it leaves them alone for a while.
local Brain = require(script.Parent.Brain)
local Grid = require(script.Parent.Grid)

local Dinosaur = {}

type Mind = Brain.Mind
type World = Brain.World
export type Nature = { keen: number, search: number, chase: number, charge: number, meat: number, listen: number, home: boolean? }

Dinosaur.Body = 6
Dinosaur.Senses = { sight = 95, crouched = 38, view = math.cos(math.rad(65)), close = 8 }
Dinosaur.Roam, Dinosaur.Creep, Dinosaur.Trot, Dinosaur.Rush = 9, 13, 14, 52
Dinosaur.Track = 18 -- on a fresh trail, a little faster than walking
Dinosaur.Reach = 10 -- it goes for a bite from this far
Dinosaur.Bite = 8.5 -- where the jaw really closes, from its middle to yours
Dinosaur.Stretch = 13 -- when a crate or a corner stops its body, the neck still gets this far
Dinosaur.Lunge = 27 -- it bites at a run, and this is faster than anyone sprints
Dinosaur.Wide = 6.5 -- the same while charging
Dinosaur.Notice = 0.4 -- it screams before it runs
Dinosaur.Pounce = 24 -- this close, creeping up ends and the chase begins
Dinosaur.Stare = 0.8 -- caught in the act it freezes for this long first
Dinosaur.Snap = 0.3 -- the jaw opens this long before it closes
Dinosaur.Windup = 0.7 -- the roar before a charge
Dinosaur.Aim = 0.55 -- until then it aims at where you are going. After that, turning back works.
Dinosaur.Steer = 0.35 -- how much it can still turn while charging, in radians a second
Dinosaur.Past = 16 -- a charge runs this far past its target, or into the wall
Dinosaur.Spent = 9 -- how far a charge still gets after breaking something big
Dinosaur.Sore = 1.5 -- breaking something big leaves it dazed, this many times as long as a wall does, and the next charge takes as much longer
Dinosaur.Trail = 6 -- seconds it can follow footsteps without seeing anyone
Dinosaur.Stun = 2.2 -- head first into a wall
Dinosaur.Skid = 0.5 -- after a miss
Dinosaur.Rest = 1.6 -- after a hit
Dinosaur.Door = 40 -- the ground around the capsule where it may not linger
Dinosaur.Natures = {
	Hungry = { keen = 1, search = 1, chase = 1, charge = 1, meat = 2, listen = 1 },
	Aggressive = { keen = 1, search = 1.4, chase = 1.6, charge = 0.65, meat = 0.6, listen = 0.6 },
	Curious = { keen = 1.35, search = 1.1, chase = 0.9, charge = 1, meat = 1, listen = 1 },
	Territorial = { keen = 1, search = 0.8, chase = 1.2, charge = 0.9, meat = 1, listen = 1, home = true },
	Cautious = { keen = 1.15, search = 1.2, chase = 0.8, charge = 1.3, meat = 1, listen = 2.2 },
} :: { [string]: Nature }
Dinosaur.Order = { "Hungry", "Aggressive", "Curious", "Territorial", "Cautious" }

function Dinosaur.legs(crew: number, depth: number, alarm: boolean?, rage: boolean?): number
	-- Sprinting and catching your breath averages 17.7, so running alone never shakes it off. Breaking its view does.
	return math.min(19.4 + (math.clamp(crew, 1, 4) - 1) * 0.3 + Brain.deep(depth) * 0.3 + (if alarm then 0.6 else 0) + (if rage then 1.1 else 0), if rage then 21 else 20.8)
end

-- 0 at the first depth. Every step down it rests less, forgets less and charges more often.
local function deep(world: World): number
	return Brain.deep(world.depth)
end

-- It walks and runs around the furniture, it works here after all. In a lunge small things are not in its way (rough), and a charge
-- only respects walls (hard). Maps without breakable things have neither.
local HOSTILE = { Snap = true, Windup = true, Charge = true } :: { [string]: boolean }
local function ground(mind: Mind, world: World): Grid.Floor
	return if world.rough and HOSTILE[mind.mode] then world.rough else world.floor
end

-- Its own floor: only what it can really reach from where it starts, so a staff room it cannot enter does not exist for it.
function Dinosaur.floor(Layout: any, plan: any, tall: number?): Grid.Floor
	local floor = Grid.new(Layout, plan, Dinosaur.Body)
	local found = Grid.search(floor, plan.hunter, math.huge)
	for id = 1, #floor.blocked do
		if not found.cost[id] then
			floor.blocked[id] = true
		end
	end
	if tall then -- it knows what a floor and a roof hide, but no stairs are wide enough
		Grid.raise(floor, plan, Dinosaur.Body, tall)
	end
	return floor
end

function Dinosaur.new(x: number, z: number, seed: number, nature: string?): Mind
	local mind = Brain.new(x, z, seed)
	mind.nature = nature or Dinosaur.Order[mind.random:NextInteger(1, #Dinosaur.Order)]
	mind.mode, mind.until_, mind.planAt, mind.chargeAt = "Roam", 0, 0, 0
	mind.den = { x = x, z = z }
	mind.visited, mind.bored = {}, {}
	mind.near, mind.stuck, mind.chasing, mind.stare, mind.vx, mind.vz = 0, 0, 0, 0, 0, 0
	mind.hunger = 0.25 -- 0 to 1: how much its rounds lead towards people
	mind.deaf = 0 -- it does not follow sounds near the capsule before this time
	mind.checks = {}
	mind.push, mind.twist = 45, 4.5 -- heavy: slow to start and slow to turn
	mind.size = 1 -- a smaller one has a shorter neck
	return mind
end

local CAPSULE = { x = 0, z = 0 }

local function go(mind: Mind, world: World, to: Grid.Point, pace: number)
	Brain.follow(mind, Grid.path(ground(mind, world), mind, to), pace)
end

local function face(mind: Mind, to: Grid.Point)
	mind.face = math.atan2(to.x - mind.x, to.z - mind.z)
end

local function ahead(mind: Mind, to: Grid.Point, cone: number): boolean
	local far = Brain.away(mind, to)
	return far < 0.5 or ((to.x - mind.x) * math.sin(mind.yaw) + (to.z - mind.z) * math.cos(mind.yaw)) / far > cone
end

-- Are they facing it? Nobody turns round for something they cannot see or hear.
local function watched(mind: Mind, world: World, id: any): boolean
	for _, person in world.people do
		if person.id == id and person.lookX then
			local far = Brain.away(mind, person)
			return far < 0.5 or ((mind.x - person.x) * person.lookX + (mind.z - person.z) * person.lookZ) / far > 0.6
		end
	end
	return true
end

-- It lost somebody a moment ago, or the chicken is gone: no more strolling.
local function eager(mind: Mind, world: World): number
	return if world.alarm or (mind.lost and world.now - mind.lost.at < 25) then Dinosaur.Track else Dinosaur.Trot
end

-- Off to a part of the shop it has not seen for a while, or towards whoever has been left alone for too long.
local function roam(mind: Mind, world: World, far: boolean?)
	local nature = Dinosaur.Natures[mind.nature]
	local prey: any, close = nil, math.huge
	for _, person in world.people do
		if Brain.away(person, mind) < close and Brain.away(person, CAPSULE) > Dinosaur.Door then
			prey, close = person, Brain.away(person, mind)
		end
	end
	local best, bestScore = nil, -math.huge
	for _, spot in world.rooms do
		local score = math.min(world.now - (mind.visited[spot] or -120), 120) + mind.random:NextNumber(0, 40) - Brain.away(mind, spot) * 0.15
		if Brain.away(spot, CAPSULE) < Dinosaur.Door + 25 then
			score -= 200
		end
		if far then
			score += Brain.away(spot, CAPSULE)
		elseif prey then
			score -= Brain.away(spot, prey) * mind.hunger * 1.4
		end
		if nature.home then
			score -= Brain.away(mind.den, spot) * 0.8
		end
		if score > bestScore then
			best, bestScore = spot, score
		end
	end
	if best then
		mind.visited[best] = world.now
		go(mind, world, best, if far then Dinosaur.Trot else Dinosaur.Roam + 4 * mind.hunger)
	end
end

local function leave(mind: Mind, world: World)
	Brain.become(mind, world.now, "Leave")
	local peace = math.max(1, 9 - 2 * deep(world)) * (if world.rage then 0.5 else 1) * (world.ease or 1)
	mind.deaf, mind.near, mind.until_ = world.now + peace, 0, world.now + peace
	mind.hunger = 0
	roam(mind, world, true)
	Brain.say(mind, "Grumble", 30, world)
end

local function search(mind: Mind, world: World, at: Grid.Point, seconds: number)
	Brain.become(mind, world.now, "Search")
	mind.until_ = world.now + seconds * Dinosaur.Natures[mind.nature].search
	mind.checks = { { x = at.x, z = at.z, up = at.up } }
	mind.hunger = math.max(mind.hunger, 0.35)
	local near = {}
	for _, list in { world.hides, world.spots } do -- hiding places first
		for _, spot in list do
			if Brain.away(spot, at) < 48 and Brain.away(spot, CAPSULE) > Dinosaur.Door and #near < 5 and mind.random:NextNumber() < 0.7 then
				table.insert(near, spot)
			end
		end
	end
	for _, spot in near do
		table.insert(mind.checks, { x = spot.x, z = spot.z })
	end
	Brain.stop(mind)
end

-- The best place to bite somebody from: close to them, on its own side and with nothing tall in between.
function Dinosaur.closest(world: World, from: Grid.Point, to: Grid.Point): Grid.Point
	local floor = world.floor
	if Grid.open(floor, to.x, to.z) then
		return to
	end
	local best, bestScore = nil, math.huge
	for dx = -Dinosaur.Stretch, Dinosaur.Stretch, floor.step do
		for dz = -Dinosaur.Stretch, Dinosaur.Stretch, floor.step do
			local at = { x = to.x + dx, z = to.z + dz }
			local score = math.sqrt(dx * dx + dz * dz) + Brain.away(at, from) * 0.4
			if score < bestScore and Grid.open(floor, at.x, at.z) and Grid.sees(floor, at, to) then
				best, bestScore = at, score
			end
		end
	end
	return best or to
end

-- Room to charge. The last steps do not count: people stand beside things, and running into those is its own problem.
function Dinosaur.lane(world: World, from: Grid.Point, to: Grid.Point): boolean
	local far = Brain.away(from, to)
	local part = math.max(0, far - Dinosaur.Wide) / math.max(far, 0.1)
	return Grid.sees(world.floor, from, to) and Grid.clear(world.hard or world.floor, from, { x = from.x + (to.x - from.x) * part, z = from.z + (to.z - from.z) * part })
end

-- Called about 5 times a second.
function Dinosaur.think(mind: Mind, world: World)
	local now, nature = world.now, Dinosaur.Natures[mind.nature]
	local pace = Dinosaur.legs(world.crew, world.depth or 1, world.alarm, world.rage)
	local noises = Brain.sense(mind, world, Dinosaur.Senses)
	local mode, since = mind.mode, now - mind.since

	-- What it is in the middle of comes first. Attacks run in every step, see move.
	if mode == "Windup" or mode == "Charge" or mode == "Snap" then
		return
	elseif mode == "Stunned" or mode == "Proud" or mode == "Miss" then
		if now < mind.until_ then
			return
		end
		mode = "Chase"
		Brain.become(mind, now, "Chase")
		mind.chasing = now
	elseif mode == "Eat" then
		if now < mind.until_ then
			return
		end
		table.insert(mind.events, { "Ate", mind.bait })
		mode = "Roam"
		Brain.become(mind, now, "Roam")
		Brain.stop(mind)
	end

	-- Who can it see right now? In a chase it also runs after the sound of running, for a few seconds. Corners alone do not save anyone.
	local target: Brain.Known? = nil
	local near = math.huge
	for id, known in mind.known do
		local fresh = now - known.at < 0.3 and now >= (mind.bored[id] or 0) and not (world.taken and world.taken[id])
		if fresh and known.seen and id == mind.target then
			mind.sightAt = now
		end
		local chased = mode == "Chase" and id == mind.target and known.gait == "Sprint" and now - (mind.sightAt or 0) < Dinosaur.Trail
		if fresh and (known.seen or chased) then
			local far = Brain.away(mind, known) * (if id == mind.target then 0.7 else 1) -- it does not swap for nothing
			if far < near then
				target, near = known, far
			end
		end
	end

	if not target then
		mind.hunger = math.min(1, mind.hunger + 0.2 / (if world.alarm then 20 else 45) * (1 + 0.4 * deep(world)) * (if world.rage then 1.6 else 1) / (world.ease or 1))
	end

	-- Never wait around at the capsule.
	if not target and Brain.away(mind, CAPSULE) < Dinosaur.Door then
		mind.near += 0.2
		if mind.near > 5 and mode ~= "Leave" then
			leave(mind, world)
			return
		end
	else
		mind.near = 0
	end

	-- Meat beats everything except a person it is already running after.
	local lure, lureFar = nil, 60 * nature.meat
	for _, item in world.lures do
		local far = Brain.away(mind, item)
		if far < lureFar and (far < 26 * nature.meat or Grid.sees(world.floor, mind, item)) then
			lure, lureFar = item, far
		end
	end
	if lure and (not target or nature.meat > 1 or lureFar < near) then
		local reach = Grid.nearest(world.floor, lure.x, lure.z)
		local stand = if reach then Grid.at(world.floor, reach) else nil
		if stand and Brain.away(stand, lure) < 9 then
			if Brain.away(mind, stand) < 2.5 then
				Brain.stop(mind)
				face(mind, lure)
				mind.bait, mind.until_ = lure.id, now + 8
				Brain.become(mind, now, "Eat")
				Brain.say(mind, "Munch", 30, world)
			elseif mode ~= "Lure" or Brain.arrived(mind) then
				go(mind, world, stand, Dinosaur.Trot)
				Brain.become(mind, now, "Lure")
			end
			return
		end
	end

	if target then
		local id = (target :: Brain.Known).id
		local gap = Brain.away(mind, target :: any)
		if mode ~= "Chase" and mode ~= "Notice" then
			local seen = watched(mind, world, id)
			if mode ~= "Stalk" then
				mind.target, mind.chasing, mind.stuck, mind.stare = id, now, 0, 0
			end
			mind.lost = { x = (target :: Brain.Known).x, z = (target :: Brain.Known).z, up = (target :: Brain.Known).up, at = now, dx = 0, dz = 0 }
			mind.stare += if seen then 0.2 else 0
			local sneaks = gap > Dinosaur.Pounce and (target :: Brain.Known).gait ~= "Sprint" and mind.stare < Dinosaur.Stare
			if sneaks and (mode ~= "Stalk" or since < 16) then
				Brain.become(mind, now, "Stalk")
				if seen then -- caught in the act: it stands still and looks back
					Brain.stop(mind)
					mind.speed = 0
					face(mind, target :: any)
				elseif now >= mind.planAt or Brain.arrived(mind) then
					mind.planAt = now + 0.5
					go(mind, world, target :: any, Dinosaur.Creep)
				end
				return
			end
			Brain.stop(mind)
			face(mind, target :: any)
			Brain.become(mind, now, "Notice")
			Brain.say(mind, "Spot", 60, world)
			return
		elseif mode == "Notice" then
			face(mind, target :: any)
			if since < Dinosaur.Notice then
				return
			end
			Brain.become(mind, now, "Chase")
			mind.chasing = now
		end
		mind.target = id
		do -- where they were, and which way they were going
			local x, z, old = (target :: Brain.Known).x, (target :: Brain.Known).z, mind.lost
			local gone = if old then now - old.at else 0
			local dx, dz = 0, 0
			if old and gone > 0.05 and gone < 1 and Grid.Storey(old.z) == Grid.Storey(z) then
				dx, dz = old.dx * 0.5 + (x - old.x) / gone * 0.5, old.dz * 0.5 + (z - old.z) / gone * 0.5
			end
			mind.lost = { x = x, z = z, up = (target :: Brain.Known).up, at = now, dx = dx, dz = dz }
		end
		local far = gap
		-- Standing on a crate or in a corner is no safe place: as close as it can get, it stretches its neck.
		local cornered = Brain.arrived(mind) and Brain.away(mind, Dinosaur.closest(world, mind, target :: any)) < 3
		if far <= (if cornered then Dinosaur.Stretch else Dinosaur.Reach * mind.size) and ahead(mind, target :: any, 0.2) and (target :: Brain.Known).seen then
			Brain.stop(mind)
			mind.hit, mind.held = nil, nil
			Brain.become(mind, now, "Snap")
			Brain.say(mind, "Snap", 50, world)
			return
		elseif far > 13 and far < 66 and now >= mind.chargeAt and now - mind.chasing > 0.6 and (target :: Brain.Known).seen and ahead(mind, target :: any, 0.8) and Dinosaur.lane(world, mind, target :: any) then
			Brain.stop(mind)
			mind.speed = 0
			face(mind, target :: any)
			Brain.become(mind, now, "Windup")
			Brain.say(mind, "Roar", 130, world)
			return
		end
		-- Out of reach, behind a staff door or a counter: it gets bored.
		mind.stuck += if Brain.arrived(mind) and far > Dinosaur.Stretch then 0.2 else -0.05
		mind.stuck = math.max(0, mind.stuck)
		local far0 = nature.home and Brain.away(mind, mind.den) > 150
		if mind.stuck > 3.5 or now - mind.chasing > 32 * nature.chase * (if world.rage then 1.3 else 1) / (world.ease or 1) or far0 then
			mind.bored[id] = now + math.max(2, 10 - 2 * deep(world)) * (world.ease or 1)
			leave(mind, world)
			return
		end
		if now >= mind.planAt or Brain.arrived(mind) then
			mind.planAt = now + 0.35
			go(mind, world, Dinosaur.closest(world, mind, target :: any), pace)
		end
		if Brain.arrived(mind) or #mind.way == 0 then
			face(mind, target :: any)
		end
		mind.want = pace
		return
	end

	if mode == "Chase" or mode == "Notice" or mode == "Stalk" then
		local lost = mind.lost or { x = mind.x, z = mind.z, at = 0, dx = 0, dz = 0 }
		if now - lost.at > 1.6 then
			if Brain.away(lost, CAPSULE) < 26 then -- into the capsule: nothing left to do here
				leave(mind, world)
			else
				-- It has seen which way they went, so it goes there and not to the empty corner.
				local id = Grid.nearest(world.floor, lost.x + lost.dx * 1.6, lost.z + lost.dz * 1.6)
				local guess = if id then Grid.at(world.floor, id) else lost
				search(mind, world, if Brain.away(guess, lost) < 45 then guess else lost, 20)
			end
		end
		return
	end

	-- A sound worth walking to. It goes to the sound, not to whoever made it.
	local sound: any, loudest = nil, 0
	if now >= mind.deaf or Brain.away(mind, CAPSULE) > Dinosaur.Door * 2 then
		for id, known in mind.known do
			if not known.seen and now - known.at < 0.3 and now >= (mind.bored[id] or 0) then
				local loud = if known.gait == "Sprint" then 48 else 26
				if loud > loudest then
					sound, loudest = known, loud
				end
			end
		end
		for _, noise in noises do
			local enough = if nature.keen > 1.3 then 50 else 80
			if (noise.loud >= enough or noise.kind == "Clatter") and noise.loud > loudest then
				sound, loudest = noise, noise.loud
			end
		end
	end
	if sound and mode ~= "Leave" then
		if Brain.away(sound, CAPSULE) < 30 then
			sound = nil -- whoever is at the capsule already made it
		else
			local new = mode ~= "Investigate"
			if new or now >= mind.planAt then
				mind.planAt = now + 0.8
				mind.sound = { x = sound.x, z = sound.z, up = sound.up }
				go(mind, world, mind.sound, eager(mind, world))
				if new then
					Brain.become(mind, now, "Investigate")
					Brain.say(mind, "Sniff", 34, world)
				end
			end
			return
		end
	end

	if mode == "Investigate" then
		if Brain.arrived(mind) then
			search(mind, world, mind.sound, 7)
		end
	elseif mode == "Search" then
		if now >= mind.until_ then
			Brain.become(mind, now, "Roam")
			Brain.stop(mind)
			mind.until_ = now + 1
		elseif Brain.arrived(mind) then
			if mind.pause and now < mind.pause then
				mind.face = mind.yaw + math.sin(now * 2.2) * 0.35 -- looks left and right
				return
			end
			local check = table.remove(mind.checks, 1)
			if check then
				go(mind, world, check, eager(mind, world))
			else
				mind.until_ = now
			end
			mind.pause = now + (if since < 1 then 0 else 1) + Brain.away(mind, check or mind) / Dinosaur.Track
		end
	elseif mode == "Leave" then
		if Brain.arrived(mind) or now >= mind.until_ then
			Brain.become(mind, now, "Roam")
			mind.until_ = now
		end
	elseif mode == "Listen" then
		mind.face = mind.yaw + math.sin(now * 1.6) * 0.3
		if now >= mind.until_ then
			Brain.become(mind, now, "Roam")
			roam(mind, world)
		end
	else
		Brain.become(mind, now, "Roam")
		if Brain.arrived(mind) then
			if now >= mind.until_ and since > 1 then
				Brain.become(mind, now, "Listen")
				mind.until_ = now + mind.random:NextNumber(1.5, 3) * nature.listen
			elseif mode ~= "Roam" or since <= 1 then
				roam(mind, world)
			end
		end
	end
end

-- Where somebody will be if they carry on like this.
local function lead(mind: Mind, person: any, seconds: number): Grid.Point
	return { x = person.x + mind.vx * seconds, z = person.z + mind.vz * seconds }
end

local function steer(mind: Mind, to: Grid.Point, most: number)
	local gap = (math.atan2(to.x - mind.x, to.z - mind.z) - mind.yaw + math.pi) % (math.pi * 2) - math.pi
	mind.yaw += math.clamp(gap, -most, most)
end

-- Straight ahead, through furniture but not through walls. False when something stops it.
local function advance(mind: Mind, world: World, pace: number, dt: number): boolean
	local x, z = mind.x + math.sin(mind.yaw) * pace * dt, mind.z + math.cos(mind.yaw) * pace * dt
	mind.speed = pace
	if not Grid.open(world.floor, x, z) and not (world.smash and world.smash(mind, x, z)) then
		return false
	end
	mind.x, mind.z = x, z
	return true
end

-- The same, but it slides along whatever is in the way.
local function lunge(mind: Mind, world: World, pace: number, dt: number): boolean
	if advance(mind, world, pace, dt) then
		return true
	end
	local x, z = mind.x + math.sin(mind.yaw) * pace * dt, mind.z + math.cos(mind.yaw) * pace * dt
	if Grid.open(ground(mind, world), x, mind.z) then
		mind.x = x
	elseif Grid.open(ground(mind, world), mind.x, z) then
		mind.z = z
	end
	return false
end

-- Attacks happen while both sides are running, so they are worked out in every step and not five times a second.
local function attack(mind: Mind, world: World, prey: any, dt: number)
	local now, nature = world.now, Dinosaur.Natures[mind.nature]
	local since = now - mind.since
	local sees = prey ~= nil and Grid.sees(world.floor, mind, prey)
	if mind.mode == "Snap" then
		if prey and sees then
			steer(mind, lead(mind, prey, 0.15), 7 * dt)
			if Brain.away(mind, prey) > 4.5 then -- not through them
				mind.held = not lunge(mind, world, Dinosaur.Lunge, dt) or mind.held
			end
		end
		if since >= Dinosaur.Snap then
			local jaw = if mind.held then Dinosaur.Stretch else Dinosaur.Bite * mind.size
			for _, person in world.people do
				if Brain.away(mind, person) <= jaw and ahead(mind, person, 0.3) and Grid.sees(world.floor, mind, person) then
					table.insert(mind.events, { "Hit", person.id, "Bite" })
					mind.hit = true
				end
			end
			mind.until_ = now + (if mind.hit then Dinosaur.Rest else 0.2)
			mind.speed *= if mind.hit then 0 else 0.6
			Brain.become(mind, now, if mind.hit then "Proud" else "Miss")
			mind.hit, mind.held = nil, nil
		end
	elseif mind.mode == "Windup" then
		if prey and sees and since < Dinosaur.Aim then
			local wait = Dinosaur.Windup - since + Brain.away(mind, prey) / Dinosaur.Rush
			local aim: any = lead(mind, prey, wait)
			if not Dinosaur.lane(world, mind, aim) then
				aim = prey -- they are about to turn a corner, so there is no point in running at the wall
			end
			steer(mind, aim, 9 * dt)
			mind.run = Brain.away(mind, aim) + Dinosaur.Past * (if mind.slick then 2 else 1)
		end
		if since >= Dinosaur.Windup then
			mind.hit, mind.speed = nil, 0
			local first = { x = mind.x + math.sin(mind.yaw) * 14, z = mind.z + math.cos(mind.yaw) * 14 }
			if Grid.clear(world.hard or world.floor, mind, first) then
				mind.force = nil
				Brain.become(mind, now, "Charge")
			else -- no room to run: it goes after them on foot
				mind.chargeAt = now + 1.5
				Brain.become(mind, now, "Chase")
				mind.chasing = now
			end
		end
	else
		local pace = math.min(Dinosaur.Rush, mind.speed + 260 * dt)
		if prey and sees and ahead(mind, prey, 0.5) then
			steer(mind, prey, Dinosaur.Steer * dt)
		end
		local free = advance(mind, world, pace, dt)
		mind.run = (mind.run or 60) - pace * dt
		if mind.force then -- whatever it broke took most of its speed, so cover is still worth something
			mind.run = math.min(mind.run, Dinosaur.Spent)
		end
		for _, person in world.people do
			if Brain.away(mind, person) <= Dinosaur.Wide * mind.size then
				mind.hit = true
				table.insert(mind.events, { "Hit", person.id, "Charge" })
			end
		end
		if mind.hit or not free or mind.run <= 0 or since > 2 then
			local crashed = (not free or mind.force ~= nil) and not mind.hit
			local wrecks = if mind.force then Dinosaur.Sore else 1 -- running through furniture hurts
			mind.speed = 0
			mind.chargeAt = now + 5.5 * wrecks * nature.charge * (1 - 0.12 * deep(world)) * (if world.rage then 0.65 else 1) * (world.ease or 1)
			mind.until_ = now + (if mind.hit then Dinosaur.Rest elseif crashed then Dinosaur.Stun * wrecks else Dinosaur.Skid * (if mind.slick then 2.4 else 1))
			Brain.become(mind, now, if mind.hit then "Proud" elseif crashed then "Stunned" else "Miss")
			Brain.say(mind, if crashed then "Crash" else "Snort", 70, world)
			mind.hit = nil
		end
	end
end

-- Called every step.
function Dinosaur.move(mind: Mind, world: World, dt: number)
	local prey: any = nil
	for _, person in world.people do
		if person.id == mind.target then
			prey = person
		end
	end
	if prey then -- which way they are really going, smoothed over a few steps
		local old = mind.track
		if old and old.id == prey.id and Grid.Storey(old.z) == Grid.Storey(prey.z) then
			mind.vx += (math.clamp((prey.x - old.x) / dt, -30, 30) - mind.vx) * 0.3
			mind.vz += (math.clamp((prey.z - old.z) / dt, -30, 30) - mind.vz) * 0.3
		else
			mind.vx, mind.vz = 0, 0
		end
		mind.track = { id = prey.id, x = prey.x, z = prey.z, up = prey.up }
	else
		mind.track, mind.vx, mind.vz = nil, 0, 0
	end
	if mind.mode == "Snap" or mind.mode == "Windup" or mind.mode == "Charge" then
		attack(mind, world, prey, dt)
	else
		Brain.move(mind, dt)
	end
end

return Dinosaur
