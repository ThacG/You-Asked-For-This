--!strict
-- What every creature shares: see and hear, remember, pick the best option and stay with it for a moment, walk.
-- A creature only ever acts on what is in its memory, never on where players really are. Pure rules in map space.
local Grid = require(script.Parent.Grid)
local Upstairs = require(script.Parent.Parent.Upstairs)
local Stimuli = require(script.Parent.Stimuli)

local Brain = {}

export type Person = { id: any, x: number, z: number, speed: number, crouched: boolean, unlit: boolean?, sprints: boolean?, quiet: number?, wetBoots: boolean?, big: number?, it: boolean?, laced: boolean?, high: number?, lookX: number?, lookZ: number?, holds: boolean?, load: number?, hush: number?, up: number? } -- up: how high the stairs or the floor are that they stand on, see Upstairs. hush: feet in water are heard no further than this, unless they run. speed is measured, not claimed. big: a huge head shows further, unless they duck. unlit: no torch, in the dark. quiet: how far their steps carry, 1 or less
export type Known = { id: any, x: number, z: number, at: number, seen: boolean, gait: string, look: number?, holds: boolean?, up: number? } -- the last thing noticed about someone. look: 1 when they look straight at it, -1 with their back to it
export type World = {
	floor: Grid.Floor, now: number, people: { Person }, noises: Stimuli.List, crew: number,
	food: { Grid.Point }, hides: { Grid.Point }, spots: { Grid.Point },
	lures: { { id: any, x: number, z: number } }, -- food that players put down
	prizes: { { id: any, x: number, z: number } }?, -- loot that lies about, for whoever collects it
	toys: { { index: number, x: number, z: number } }?, -- small things that a paw can push over
	rooms: { Grid.Point }, depth: number?, alarm: boolean?, -- alarm: the target is gone from its place
	rage: boolean?, taken: { [any]: boolean }?, -- taken: people another hunter is already after
	rough: Grid.Floor?, hard: Grid.Floor?, -- the floor without small things, and with nothing but walls
	smash: ((Mind, number, number) -> boolean)?, -- it runs into something here: can it go on?
	grab: ((Mind, Grid.Point, number) -> Grid.Point?)?, -- picks up furniture nearby and throws it there after so many seconds. Where it stood
	sight: number?, -- how far everybody sees today, as a share: fog, or very small people
	ease: number?, -- two hunters give a small crew longer breaks, see Brain.ease
}
export type Senses = { sight: number, crouched: number, view: number, close: number } -- view: cosine of half the field of view
export type Mind = {
	x: number, z: number, yaw: number, speed: number, want: number, face: number?, way: { Grid.Point }, step: number,
	mode: string, since: number, heard: number, known: { [any]: Known }, random: any, events: { { string } },
	[string]: any,
}

-- How much worse everything is down there: 0 at the first depth, one more for each of the next four, then ever slower and never past 6.
-- Everything that hunts is tuned for this range, so no depth can make a rest shorter than nothing.
function Brain.deep(depth: number?): number
	local down = math.max((depth or 1) - 1, 0)
	return if down <= 4 then down else 6 - 2 * math.exp(-(down - 4) / 5)
end

Brain.Forget = 20 -- seconds
Brain.It = 1.4 -- the problem Tag: whoever is "it" is noticed from this much further, see Kinds.It
Brain.Unlit = 0.42 -- in a blackout they see this much less far when your torch is off
Brain.Loud = { Sprint = 48, Walk = 26 } -- how far footsteps carry

function Brain.new(x: number, z: number, seed: number): Mind
	local random = Random.new(seed)
	return {
		x = x, z = z, yaw = random:NextNumber(0, 6.28), speed = 0, want = 0, way = {}, step = 1,
		mode = "Wander", since = 0, heard = 0, known = {}, random = random, events = {},
	}
end

function Brain.gait(person: Person): string
	return if person.speed < 1.5 then "Still" elseif person.speed < 11 then "Sneak" elseif person.speed < 19 then "Walk" else "Sprint"
end

-- Running, for whoever minds that. A walk that something made fast is still a walk, so where the server knows which gait was asked for,
-- that decides. always: a speed that is running whatever anybody claims.
function Brain.running(person: Person, always: number): boolean
	if person.sprints == nil then
		return Brain.gait(person) == "Sprint"
	end
	return person.sprints and person.speed >= 12 or person.speed >= always
end

-- Footsteps of everyone, for the shared list of noises. Call a few times a second.
function Brain.footsteps(world: World)
	for _, person in world.people do
		local gait = Brain.gait(person)
		-- Wading cuts walking speed below the normal sneaking threshold.
		if person.wetBoots and gait == "Sneak" and not person.crouched then
			gait = "Walk"
		end
		local loud = Brain.Loud[gait]
		if loud then
			Stimuli.add(world.noises, world.now, "Steps", person.x, person.z, if loud == Brain.Loud.Sprint then loud * (person.quiet or 1) else math.min(person.hush or math.huge, loud * (person.quiet or 1)), person.id, loud == Brain.Loud.Sprint, person.up, person.wetBoots)
		end
	end
end

function Brain.away(a: { x: number, z: number, [any]: any }, b: { x: number, z: number, [any]: any }): number
	local up, other = a.up, b.up
	if up or other then -- somebody a floor higher is out of reach, however close they are on the ground plan
		local rise = math.abs((up or 0) - (other or 0))
		if rise > Upstairs.Apart * math.max(1, a.size or 1, b.size or 1) then
			return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2 + (rise * 2) ^ 2)
		end
	end
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

-- Looks and listens once. Returns new noises that are not footsteps, such as a roar.
function Brain.sense(mind: Mind, world: World, senses: Senses): { Stimuli.Noise }
	for id, known in mind.known do
		if world.now - known.at > Brain.Forget then
			mind.known[id] = nil
		end
	end
	local heard, last = Stimuli.heard(world.noises, mind.x, mind.z, mind.heard)
	mind.heard = last
	local others = {}
	for _, noise in heard do
		if noise.kind == "Steps" then
			local gone = mind.gone -- it gave up on them, see Siege
			if gone and world.now < (gone[noise.by] or 0) then
				continue
			end
			mind.known[noise.by] = { id = noise.by, x = noise.x, z = noise.z, up = noise.up, at = world.now, seen = false, gait = if noise.sprint then "Sprint" else "Walk" }
		elseif noise.by ~= mind then
			table.insert(others, noise)
		end
	end
	local lookX, lookZ = math.sin(mind.yaw), math.cos(mind.yaw)
	for _, person in world.people do
		-- On another storey somebody is as far away as they would be in one building, and only seen through the stairs.
		local apart = Grid.Storey(person.z) - Grid.Storey(mind.z)
		local dx, dz = person.x - mind.x, person.z - mind.z - apart * 400
		local far = if apart == 0 then Brain.away(mind, person) else math.sqrt(dx * dx + dz * dz)
		-- Something that is after you and this close does not lose you because you duck or it turns its head.
		local hot = mind.mode == "Chase" and mind.target == person.id and far < 14
		local ducked = person.crouched and not hot
		local reach = (if ducked then senses.crouched else senses.sight * (person.big or 1)) * (world.sight or 1) * (if person.it then Brain.It else 1)
		if far > (if person.unlit and not hot then reach * Brain.Unlit else reach) then
			continue
		end
		local inView = hot or far < 0.1 or (dx * lookX + dz * lookZ) / far >= senses.view
		if (inView and Grid.sees(world.floor, mind, person, ducked)) or (apart == 0 and far <= senses.close and not Grid.hidden(world.floor, mind, person)) then
			mind.known[person.id] = { id = person.id, x = person.x, z = person.z, up = person.up, at = world.now, seen = true, gait = Brain.gait(person), holds = person.holds, look = if person.lookX and person.lookZ then -(dx * person.lookX + dz * person.lookZ) / math.max(far, 0.1) else nil }
		end
	end
	return others
end

-- How much more peace each of several hunters leaves a crew of this size.
function Brain.ease(crew: number, hunters: number): number
	return if hunters < 2 then 1 else math.max(1, 3 - 0.7 * (crew - 1))
end

-- Hunters do not gang up on one person. Whoever is after somebody keeps them, and between two the first in the list does.
function Brain.taken(hunters: { any }, index: number, busy: { [string]: boolean }): { [any]: boolean }
	local list, mine = {}, hunters[index].mind
	for i, other in hunters do
		local mind = other.mind
		if i ~= index and busy[mind.mode] and mind.target and (i < index or not busy[mine.mode] or mine.target ~= mind.target) then
			list[mind.target] = true
		end
	end
	return list
end

function Brain.become(mind: Mind, now: number, mode: string)
	if mind.mode ~= mode then
		mind.mode, mind.since = mode, now
	end
end

function Brain.say(mind: Mind, kind: string, loud: number, world: World)
	table.insert(mind.events, { kind })
	Stimuli.add(world.noises, world.now, kind, mind.x, mind.z, loud, mind)
end

function Brain.stop(mind: Mind)
	mind.way, mind.step = {}, 1
end

function Brain.follow(mind: Mind, way: { Grid.Point }?, speed: number)
	mind.way, mind.step, mind.want, mind.face = way or {}, 1, speed, nil
end

function Brain.arrived(mind: Mind): boolean
	return mind.step > #mind.way
end

local function turn(from: number, to: number, most: number): number
	local gap = (to - from + math.pi) % (math.pi * 2) - math.pi
	return from + math.clamp(gap, -most, most)
end

-- Walks along the way. The corners are only cut where a body fits, so a creature can never get stuck on anything.
function Brain.move(mind: Mind, dt: number)
	local goal = mind.way[mind.step]
	local pace = if goal then mind.want else 0
	mind.speed += math.clamp(pace - mind.speed, -90 * dt, (mind.push or 110) * dt)
	local left = mind.speed * dt
	while goal and left > 0 do
		local apart = Grid.Storey(goal.z) - Grid.Storey(mind.z)
		local dx, dz = goal.x - mind.x, goal.z - mind.z - apart * 400
		local far = math.sqrt(dx * dx + dz * dz)
		local up, rise = mind.up or 0, (goal.up or 0) - (mind.up or 0)
		if math.abs(rise) > far * 0.25 and math.abs(rise) > 0.3 then -- up or down some stairs, a little slower
			left = math.min(left, mind.speed * dt * Upstairs.Pace)
		end
		if apart ~= 0 and far - 8 <= left then -- through the opening at the end of the stairs: from here on it is the next storey
			local step = math.max(far - 8, 0)
			mind.x += dx / math.max(far, 0.01) * step
			mind.z += dz / math.max(far, 0.01) * step + apart * 400
			left -= step
			continue
		end
		if far > 0.05 then
			mind.yaw = turn(mind.yaw, math.atan2(dx, dz), (mind.twist or 12) * dt)
		end
		if far <= left then
			mind.x, mind.z, mind.up = goal.x, goal.z, goal.up
			left -= far
			mind.step += 1
			goal = mind.way[mind.step]
		else
			mind.x += dx / far * left
			mind.z += dz / far * left
			if rise ~= 0 then
				up += rise * left / far
				mind.up = if up > 0.02 or goal.up then up else nil
			end
			left = 0
		end
	end
	if not goal and mind.face then
		mind.yaw = turn(mind.yaw, mind.face, (mind.twist or 7) * dt)
	end
end

return Brain
