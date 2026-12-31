--!strict
-- The octopus. It sits in a room and reaches far, around corners too. It wants what somebody carries, never the somebody. Every thing it
-- holds takes an arm away, so with all of them full it only watches. A loud noise beside it makes it drop everything and move house.
-- Hunter runs this, the numbers are in Kinds.Octopus. Pure rules in map space.
local Brain = require(script.Parent.Brain)
local Grid = require(script.Parent.Grid)
local Kinds = require(script.Parent.Kinds)

local Octopus = {}
local CAPSULE = { x = 0, z = 0 }

-- Another room to sit in: far from here and from the capsule.
local function move(mind: any, world: any)
	local best, most = nil, -math.huge
	for _, spot in world.rooms do
		local score = math.min(Brain.away(spot, mind), 80) + mind.random:NextNumber(0, 30)
		if score > most and Brain.away(spot, CAPSULE) > Kinds.Octopus.door then
			best, most = spot, score
		end
	end
	if best then
		Brain.follow(mind, Grid.path(world.floor, mind, best), mind.kind.run)
		Brain.become(mind, world.now, "Move")
	end
end

function Octopus.think(mind: any, world: any)
	local now, rules, row = world.now, Kinds.Octopus, mind.kind
	local noises = Brain.sense(mind, world, { sight = row.sight, crouched = row.crouched, view = -1, close = row.close })
	mind.arms = mind.arms or 0
	mind.robbed = mind.robbed or {}
	for _, noise in noises do
		if noise.loud >= rules.loud and Brain.away(mind, noise) <= rules.startle and (mind.arms > 0 or mind.mode == "Windup") then
			table.insert(mind.events, { "DropAll" } :: any)
			Brain.say(mind, "Startle", 50, world)
			mind.arms, mind.target, mind.quiet = 0, nil, now + rules.sulk
			move(mind, world)
			return
		end
	end
	if mind.mode == "Windup" or mind.mode == "Move" and not Brain.arrived(mind) then
		return
	end
	Brain.become(mind, now, "Roam") -- it sits
	Brain.stop(mind)
	if mind.arms >= rules.arms or now < (mind.quiet or 0) then
		return
	end
	local prey: any, near = nil, row.attack.reach
	for _, person in world.people do
		local gap = Brain.away(mind, person)
		if person.holds and gap <= near and now >= (mind.robbed[person.id] or 0) and Brain.away(person, CAPSULE) > rules.door then
			prey, near = person, gap
		end
	end
	if prey then
		mind.target, mind.yaw = prey.id, math.atan2(prey.x - mind.x, prey.z - mind.z)
		Brain.become(mind, now, "Windup")
		Brain.say(mind, "Attack", 50, world)
	end
end

function Octopus.move(mind: any, world: any, dt: number)
	local rules, now = Kinds.Octopus, world.now
	if mind.mode ~= "Windup" then
		Brain.move(mind, dt)
		return
	end
	mind.speed = 0
	if now - mind.since < mind.kind.attack.warn then
		return
	end
	for _, person in world.people do
		if person.id == mind.target and person.holds and Brain.away(mind, person) <= mind.kind.attack.reach + 2 and Brain.away(person, CAPSULE) > rules.door then
			mind.robbed[person.id] = now + rules.again
			table.insert(mind.events, { "Steal", person.id } :: any) -- whoever carries this out counts the arm, see Octopus.holds
		end
	end
	mind.target, mind.quiet = nil, now + rules.rest
	Brain.become(mind, now, "Roam")
end

-- One arm is busy now.
function Octopus.holds(mind: any)
	mind.arms = math.min(Kinds.Octopus.arms, (mind.arms or 0) + 1)
end

return Octopus
