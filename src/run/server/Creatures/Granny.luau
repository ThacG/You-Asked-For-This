--!strict
-- Grandma. She only wants some company. She shuffles after somebody and asks for an arm. Walked to a seat she sits down and knits. Ignored
-- three times, or run past, and her handbag sends you flying. Hunter runs this, numbers in Kinds.Granny. Pure rules in map space.
local Brain = require(script.Parent.Brain)
local Grid = require(script.Parent.Grid)
local Kinds = require(script.Parent.Kinds)

local Granny = {}
local CAPSULE = { x = 0, z = 0 }

local function person(world: any, id: any): any
	for _, one in world.people do
		if one.id == id then
			return one
		end
	end
	return nil
end

local function ignored(mind: any, world: any, id: any)
	local rules, now = Kinds.Granny, world.now
	mind.ignored[id] = (mind.ignored[id] or 0) + 1
	mind.target, mind.quiet = nil, now + rules.sulk
	Brain.stop(mind)
	if mind.ignored[id] >= rules.patience then
		mind.ignored[id] = 0
		table.insert(mind.events, { "Hit", id, mind.kind.attack.why } :: any)
		Brain.say(mind, "Attack", 50, world)
	else
		Brain.say(mind, "Tut", 30, world)
	end
	Brain.become(mind, now, "Roam")
end

function Granny.asking(mind: any): boolean
	return mind.mode == "Ask"
end

-- Somebody gives her their arm. True when she takes it.
function Granny.take(mind: any, id: any, now: number): boolean
	if not Granny.asking(mind) or now < (mind.full or 0) then
		return false
	end
	mind.target, mind.walked, mind.last = id, 0, nil
	Brain.become(mind, now, "Arm")
	return true
end

function Granny.think(mind: any, world: any)
	local now, rules, row = world.now, Kinds.Granny, mind.kind
	mind.ignored = mind.ignored or {}
	Brain.sense(mind, world, { sight = row.sight, crouched = row.crouched, view = -1, close = row.close })
	local mode = mind.mode
	if mode == "Knit" then
		if now >= mind.until_ then
			mind.quiet = now + rules.sulk
			Brain.become(mind, now, "Roam")
		end
		return
	elseif mode == "Arm" then
		local helper = person(world, mind.target)
		if not helper or Brain.away(mind, helper) > rules.lost then
			ignored(mind, world, mind.target)
			return
		end
		if mind.last then
			mind.walked += Brain.away(helper, mind.last)
		end
		mind.last = { x = helper.x, z = helper.z }
		local seated = mind.walked >= rules.stool -- far enough, and she unfolds her own stool
		for _, seat in world.seats or {} do
			seated = seated or mind.walked > 4 and Brain.away(helper, seat) <= rules.seat
		end
		if seated then
			Brain.stop(mind)
			mind.until_, mind.full = now + rules.knits, now + rules.knits + rules.sulk
			Brain.become(mind, now, "Knit")
			table.insert(mind.events, { "Seated", mind.target } :: any)
			mind.ignored[mind.target] = 0
			mind.target = nil
		elseif now >= mind.planAt then
			mind.planAt = now + 0.4
			Brain.follow(mind, Grid.path(world.floor, mind, helper), rules.arm)
		end
		return
	end
	local prey: any = mind.target and person(world, mind.target)
	if mode == "Ask" then
		if not prey then
			Brain.become(mind, now, "Roam")
		elseif Brain.away(mind, prey) > rules.far or prey.speed > rules.running or now - mind.since > rules.asks then
			ignored(mind, world, prey.id)
		else
			mind.face = math.atan2(prey.x - mind.x, prey.z - mind.z)
		end
		return
	end
	prey = nil
	local near = math.huge
	for id, known in mind.known do
		local one, gap = person(world, id), Brain.away(mind, known)
		if one and now - known.at < 1.5 and gap < near and Brain.away(one, CAPSULE) > rules.door and not (world.taken and world.taken[id]) then
			prey, near = one, gap
		end
	end
	if prey and now >= (mind.quiet or 0) and now >= (mind.full or 0) then
		mind.target = prey.id
		if near <= rules.asking and Grid.sees(world.floor, mind, prey) then
			Brain.stop(mind)
			Brain.become(mind, now, "Ask")
			Brain.say(mind, "Ask", 30, world)
		elseif now >= mind.planAt or Brain.arrived(mind) then
			mind.planAt = now + 0.6
			Brain.become(mind, now, "Follow")
			Brain.follow(mind, Grid.path(world.floor, mind, prey), row.run)
		end
		return
	end
	mind.target = nil
	Brain.become(mind, now, "Roam")
	if Brain.arrived(mind) and #world.rooms > 0 then
		local spot = world.rooms[mind.random:NextInteger(1, #world.rooms)]
		if Brain.away(spot, CAPSULE) > rules.door then
			Brain.follow(mind, Grid.path(world.floor, mind, spot), row.roam)
		end
	end
end

function Granny.move(mind: any, _: any, dt: number)
	Brain.move(mind, dt)
end

return Granny
