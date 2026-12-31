--!strict
-- The gnome. Knee high and silent, it comes up from behind and ties somebody's shoelaces together. It does no harm. Whoever looks
-- straight at it makes it giggle and run. Hunter runs this, the numbers are in Kinds.Gnome. Pure rules in map space.
local Brain = require(script.Parent.Brain)
local Grid = require(script.Parent.Grid)
local Kinds = require(script.Parent.Kinds)

local Gnome = {}
local CAPSULE = { x = 0, z = 0 }

-- Is this person looking straight at it?
function Gnome.seen(mind: any, person: any, floor: Grid.Floor): boolean
	local rules = Kinds.Gnome
	local gap = math.max(Brain.away(mind, person), 0.1)
	if not person.lookX or gap > rules.seen or person.unlit and gap > 22 then
		return false
	end
	return ((mind.x - person.x) * person.lookX + (mind.z - person.z) * person.lookZ) / gap > rules.look and Grid.sees(floor, person, mind)
end

-- Is it behind them?
function Gnome.behind(mind: any, person: any): boolean
	local gap = math.max(Brain.away(mind, person), 0.1)
	return not person.lookX or ((mind.x - person.x) * person.lookX + (mind.z - person.z) * person.lookZ) / gap < 0
end

local function away(mind: any, world: any, from: any)
	local best, most = nil, -math.huge
	for _, spot in world.rooms do
		local score = math.min(Brain.away(spot, from), 90) - Brain.away(spot, mind) * 0.4 + mind.random:NextNumber(0, 15)
		if score > most and Brain.away(spot, CAPSULE) > Kinds.Gnome.door then
			best, most = spot, score
		end
	end
	if best then
		Brain.follow(mind, Grid.path(world.floor, mind, best), mind.kind.run)
	end
end

function Gnome.think(mind: any, world: any)
	local now, rules, row = world.now, Kinds.Gnome, mind.kind
	Brain.sense(mind, world, { sight = row.sight, crouched = row.crouched, view = -1, close = row.close })
	local mode = mind.mode
	if (mode == "Rest" or mode == "Flee" or mode == "Leave") and now < mind.until_ then
		return
	end
	for _, person in world.people do
		if Gnome.seen(mind, person, world.floor) then
			mind.until_, mind.quiet, mind.target = now + rules.flee, now + rules.flee, nil
			Brain.become(mind, now, "Flee")
			Brain.say(mind, "Giggle", 30, world)
			away(mind, world, person)
			return
		end
	end
	if mode == "Windup" then
		return
	end
	local prey: any, near = nil, math.huge
	for _, person in world.people do
		local known = mind.known[person.id]
		local gap = Brain.away(mind, person)
		if known and now - known.at < 1.5 and not person.laced and gap < near and Brain.away(person, CAPSULE) > rules.door then
			prey, near = person, gap
		end
	end
	if prey and now >= (mind.quiet or 0) then
		mind.target = prey.id
		if near <= rules.reach and Gnome.behind(mind, prey) and Grid.sees(world.floor, mind, prey) then
			Brain.stop(mind)
			mind.face = math.atan2(prey.x - mind.x, prey.z - mind.z)
			Brain.become(mind, now, "Windup")
			Brain.say(mind, "Rustle", 22, world)
		elseif now >= mind.planAt or Brain.arrived(mind) then
			mind.planAt = now + 0.4
			local goal = { x = prey.x - (prey.lookX or 0) * rules.behind, z = prey.z - (prey.lookZ or 0) * rules.behind }
			if not Grid.open(world.floor, goal.x, goal.z) then
				goal = { x = prey.x, z = prey.z }
			end
			Brain.become(mind, now, "Creep")
			Brain.follow(mind, Grid.path(world.floor, mind, goal), rules.creep)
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

function Gnome.move(mind: any, world: any, dt: number)
	local rules, now = Kinds.Gnome, world.now
	if mind.mode ~= "Windup" then
		Brain.move(mind, dt)
		return
	end
	mind.speed = 0
	if now - mind.since < rules.tie then
		return
	end
	for _, person in world.people do
		if person.id == mind.target and Brain.away(mind, person) <= rules.reach + 1 and not person.laced and Brain.away(person, CAPSULE) > rules.door then
			table.insert(mind.events, { "Hit", person.id, mind.kind.attack.why } :: any)
		end
	end
	mind.until_, mind.quiet, mind.target = now + rules.flee, now + mind.kind.peace, nil
	Brain.become(mind, now, "Leave")
	Brain.say(mind, "Giggle", 30, world)
	away(mind, world, mind)
end

return Gnome
