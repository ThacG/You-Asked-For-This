--!strict
-- The crocodile is a log. It floats in water or lies on a dry floor and never moves while everybody stays six studs away. Somebody who
-- comes closer (further off for a big one, whose snout reaches further) is snapped at, then it is quick for three seconds, and on land it has to lie down afterwards. Jumping over it is safe.
-- Hunter runs this, numbers in Kinds.Croc. Pure rules in map space.
local Brain = require(script.Parent.Brain)
local Grid = require(script.Parent.Grid)
local Kinds = require(script.Parent.Kinds)

local Croc = {}
local CAPSULE = { x = 0, z = 0 }

local function wet(world: any, spot: any): boolean
	return world.wet ~= nil and world.wet(spot.x, spot.z) == true
end

-- Once, before anything else: into the water if there is any.
local function settle(mind: any, world: any)
	mind.placed = true
	local pool = {}
	for _, spot in world.spots do
		if wet(world, spot) and Brain.away(spot, CAPSULE) > Kinds.Croc.door and Grid.open(world.floor, spot.x, spot.z) then
			table.insert(pool, spot)
		end
	end
	if #pool > 0 and not wet(world, mind) then
		local spot = pool[mind.random:NextInteger(1, #pool)]
		mind.x, mind.z = spot.x, spot.z
	end
	Brain.stop(mind)
	Brain.become(mind, world.now, "Lie")
end

local function reachable(mind: any, person: any): boolean
	return (person.high or 0) < Kinds.Croc.over and Brain.away(person, CAPSULE) > Kinds.Croc.door and Grid.sees(mind.floorNow, mind, person)
end

function Croc.think(mind: any, world: any)
	local now, rules, row = world.now, Kinds.Croc, mind.kind
	mind.floorNow = world.floor
	if not mind.placed then
		settle(mind, world)
	end
	local mode = mind.mode
	if mode == "Windup" or mode == "Rest" and now < (mind.until_ or 0) then
		return
	end
	if mode == "Tired" then
		if now < mind.until_ then
			return
		end
		Brain.become(mind, now, "Lie")
	elseif mode == "Dash" and now >= (mind.dashUntil or 0) then
		Brain.stop(mind)
		if wet(world, mind) then
			Brain.become(mind, now, "Lie")
		else
			mind.until_ = now + rules.lies
			Brain.become(mind, now, "Tired")
		end
		return
	elseif mode ~= "Dash" and mode ~= "Lie" then
		Brain.become(mind, now, "Lie")
	end
	local prey: any, near = nil, math.huge
	for _, person in world.people do
		local gap = Brain.away(mind, person)
		if gap < near and reachable(mind, person) and not (world.taken and world.taken[person.id]) then
			prey, near = person, gap
		end
	end
	local snaps = prey ~= nil and now >= (mind.quiet or 0) and near < (if mind.mode == "Dash" then row.attack.reach else rules.near * (mind.size or 1))
	if snaps then
		mind.target, mind.yaw = prey.id, math.atan2(prey.x - mind.x, prey.z - mind.z)
		Brain.stop(mind)
		Brain.become(mind, now, "Windup")
		Brain.say(mind, "Attack", 50, world)
	elseif mind.mode == "Dash" and prey and near < rules.chases and now >= mind.planAt then
		mind.planAt = now + 0.4
		Brain.follow(mind, Grid.path(world.floor, mind, prey), row.run)
	end
end

function Croc.move(mind: any, world: any, dt: number)
	local now, rules, row = world.now, Kinds.Croc, mind.kind
	if mind.mode == "Dash" then
		Brain.move(mind, dt)
		return
	end
	mind.speed = 0
	if mind.mode ~= "Windup" or now - mind.since < row.attack.warn then
		return
	end
	for _, person in world.people do
		if person.id == mind.target and Brain.away(mind, person) <= row.attack.jaw and (person.high or 0) < rules.over and Brain.away(person, CAPSULE) > rules.door then
			table.insert(mind.events, { "Hit", person.id, row.attack.why } :: any)
		end
	end
	mind.quiet = now + row.attack.rest
	-- The three seconds start with the first snap, and a second one does not buy more.
	if now >= (mind.dashUntil or 0) then
		mind.dashUntil = now + rules.quick
	end
	Brain.become(mind, now, "Dash")
end

return Croc
