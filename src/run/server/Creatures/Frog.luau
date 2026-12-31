--!strict
-- The frog. It hops from spot to spot, puffs up its cheeks and shoots its tongue in a straight line. Whatever stands in the way first is
-- taken: furniture breaks, a person is spat out behind it. In water it is twice as fast. Hunter runs this, numbers in Kinds.Tongue.
local Brain = require(script.Parent.Brain)
local Grid = require(script.Parent.Grid)
local Kinds = require(script.Parent.Kinds)

local Frog = {}
local CAPSULE = { x = 0, z = 0 }

function Frog.think(mind: any, world: any)
	local now, rules, row = world.now, Kinds.Tongue, mind.kind
	Brain.sense(mind, world, { sight = row.sight, crouched = row.crouched, view = math.cos(math.rad(math.min(row.view, 179.9))), close = row.close })
	if mind.mode == "Windup" then
		return
	end
	local best: any, near = nil, math.huge
	for id, known in mind.known do
		local gap = Brain.away(mind, known)
		if now - known.at < 0.6 and gap < near and Brain.away(known, CAPSULE) > rules.door and not (world.taken and world.taken[id]) then
			best, near = known, gap
		end
	end
	Brain.become(mind, now, "Roam")
	if best and near <= row.attack.reach - 2 and now >= (mind.quiet or 0) then
		local dx, dz = (best.x - mind.x) / math.max(near, 0.1), (best.z - mind.z) / math.max(near, 0.1)
		mind.target, mind.dx, mind.dz, mind.yaw = best.id, dx, dz, math.atan2(dx, dz)
		mind.to = { x = mind.x + dx * row.attack.reach, z = mind.z + dz * row.attack.reach }
		Brain.stop(mind)
		Brain.become(mind, now, "Windup")
		Brain.say(mind, "Attack", 60, world)
	elseif best then
		mind.target = best.id
		if now >= mind.planAt or Brain.arrived(mind) then
			mind.planAt = now + 0.6
			Brain.follow(mind, Grid.path(world.floor, mind, best), row.run)
		end
	else
		mind.target = nil
		if Brain.arrived(mind) and #world.rooms > 0 then
			local spot = world.rooms[mind.random:NextInteger(1, #world.rooms)]
			if Brain.away(spot, CAPSULE) > rules.door then
				Brain.follow(mind, Grid.path(world.floor, mind, spot), row.roam)
			end
		end
	end
end

-- The tongue goes out, one stud at a time.
local function shoot(mind: any, world: any)
	local rules = Kinds.Tongue
	for far = 1, mind.kind.attack.reach do
		local x, z = mind.x + mind.dx * far, mind.z + mind.dz * far
		for _, person in world.people do
			if Brain.away(person, { x = x, z = z }) <= mind.kind.attack.jaw and Brain.away(person, CAPSULE) > rules.door and (person.high or 0) < 4 then
				table.insert(mind.events, { "Hit", person.id, mind.kind.attack.why } :: any)
				mind.to = { x = x, z = z }
				return
			end
		end
		if far > 2 and not Grid.open(world.floor, x, z) then
			table.insert(mind.events, { "Tongue", x, z, mind.dx, mind.dz } :: any) -- furniture breaks, a wall does not care
			mind.to = { x = x, z = z }
			return
		end
	end
end

function Frog.move(mind: any, world: any, dt: number)
	local rules, now = Kinds.Tongue, world.now
	if mind.mode == "Windup" then
		mind.speed, mind.high = 0, 0
		if now - mind.since >= mind.kind.attack.warn then
			shoot(mind, world)
			mind.quiet, mind.target = now + mind.kind.attack.rest, nil
			Brain.become(mind, now, "Roam")
		end
		return
	end
	-- A hop: in the air for the first part of every beat, sitting for the rest.
	local part = (now % rules.beat) / rules.beat
	if part < rules.air and not Brain.arrived(mind) then
		local wet = world.wet and world.wet(mind.x, mind.z)
		Brain.move(mind, dt * (if wet then rules.wet else 1))
		mind.high = math.sin(part / rules.air * math.pi) * rules.high
	else
		mind.speed, mind.high = 0, 0
	end
end

return Frog
