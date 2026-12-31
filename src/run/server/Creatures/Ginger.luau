--!strict
-- The gingerbread man. He sees somebody, stops, draws a line on the ground and then runs along it faster than anybody until something
-- stops him. He cannot turn, so a step to the side is always enough. A wall or big furniture breaks him into crumbs, which crawl together
-- again. Water makes him soft and slow. Hunter runs this, the numbers are in Kinds.Ginger. Pure rules in map space.
local Brain = require(script.Parent.Brain)
local Grid = require(script.Parent.Grid)
local Kinds = require(script.Parent.Kinds)

local Ginger = {}
local CAPSULE = { x = 0, z = 0 }

-- Where a run from here ends, this way: at the first thing that stops him, at the ground in front of the capsule, or far away.
function Ginger.line(floor: Grid.Floor, from: Grid.Point, dx: number, dz: number): (Grid.Point, number)
	local rules = Kinds.Ginger
	local far = 0
	while far < rules.longest do
		local x, z = from.x + dx * (far + 1), from.z + dz * (far + 1)
		if not Grid.open(floor, x, z) or math.sqrt(x * x + z * z) < rules.stop then
			break
		end
		far += 1
	end
	return { x = from.x + dx * far, z = from.z + dz * far }, far
end

local function crumble(mind: any, world: any)
	mind.speed, mind.to = 0, nil
	mind.until_ = world.now + Kinds.Ginger.crumbs
	Brain.stop(mind)
	Brain.become(mind, world.now, "Crumbs")
	Brain.say(mind, "Crumble", 80, world)
end

local function wander(mind: any, world: any)
	if not Brain.arrived(mind) or #world.rooms == 0 then
		return
	end
	local spot = world.rooms[mind.random:NextInteger(1, #world.rooms)]
	if Brain.away(spot, CAPSULE) > Kinds.Ginger.door then
		Brain.follow(mind, Grid.path(world.floor, mind, spot), mind.kind.roam)
	end
end

function Ginger.think(mind: any, world: any)
	local now, rules, row = world.now, Kinds.Ginger, mind.kind
	local mode = mind.mode
	Brain.sense(mind, world, { sight = row.sight, crouched = row.crouched, view = math.cos(math.rad(math.min(row.view, 179.9))), close = row.close })
	if mode == "Windup" or mode == "Charge" then
		return
	elseif mode == "Crumbs" then
		if now < mind.until_ then
			return
		end
		mind.quiet = now + row.peace
		Brain.say(mind, "Whole", 40, world)
		Brain.become(mind, now, "Roam")
	elseif mode == "Rest" then -- something tripped him
		if now < mind.until_ then
			return
		end
		mind.quiet = now + row.peace
		Brain.become(mind, now, "Roam")
	end
	if now >= (mind.quiet or 0) then
		local best: any, near = nil, rules.far
		for id, known in mind.known do
			local gap = Brain.away(mind, known)
			if known.seen and now - known.at < 0.45 and gap < near and gap > rules.near and Brain.away(known, CAPSULE) > rules.stop + 4 and not (world.taken and world.taken[id]) then
				best, near = known, gap
			end
		end
		if best then
			local dx, dz = (best.x - mind.x) / near, (best.z - mind.z) / near
			local to, far = Ginger.line(world.floor, mind, dx, dz)
			if far >= near then -- only along a line that gets there
				mind.target, mind.to, mind.dx, mind.dz = best.id, to, dx, dz
				mind.yaw = math.atan2(dx, dz)
				Brain.stop(mind)
				Brain.become(mind, now, "Windup")
				Brain.say(mind, "Attack", 60, world)
				return
			end
		end
	end
	Brain.become(mind, now, "Roam")
	wander(mind, world)
end

function Ginger.move(mind: any, world: any, dt: number)
	local rules, now = Kinds.Ginger, world.now
	if mind.mode == "Windup" then
		mind.speed = 0
		if now - mind.since >= rules.warn then
			mind.hits, mind.ran = {}, 0
			Brain.become(mind, now, "Charge")
		end
		return
	elseif mind.mode ~= "Charge" then
		Brain.move(mind, dt)
		return
	end
	local pace = rules.speed * (if world.wet and world.wet(mind.x, mind.z) then rules.wet else 1)
	local left = pace * dt
	mind.speed = pace
	while left > 0 do
		local step = math.min(left, 1)
		left -= step
		local x, z = mind.x + mind.dx * step, mind.z + mind.dz * step
		if not Grid.open(world.floor, x, z) or math.sqrt(x * x + z * z) < rules.stop or mind.ran >= rules.longest then
			crumble(mind, world)
			return
		end
		mind.x, mind.z, mind.ran = x, z, mind.ran + step
		for _, person in world.people do
			if not mind.hits[person.id] and Brain.away(mind, person) <= mind.kind.attack.jaw and (person.high or 0) < 4 then
				mind.hits[person.id] = true
				table.insert(mind.events, { "Hit", person.id, mind.kind.attack.why } :: any)
			end
		end
	end
end

return Ginger
