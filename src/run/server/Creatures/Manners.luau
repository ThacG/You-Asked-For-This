--!strict
-- What the monsters with manners share: who is there, who just bowed to them, and how they stroll about. Pure rules in map space.
local Brain = require(script.Parent.Brain)
local Grid = require(script.Parent.Grid)

local Manners = {}
local CAPSULE = { x = 0, z = 0 }

function Manners.person(world: any, id: any): any
	for _, one in world.people do
		if one.id == id then
			return one
		end
	end
	return nil
end

-- Everybody who ducked since the last look. Somebody seen for the first time has to stand up first.
function Manners.bows(mind: any, world: any): { any }
	local list, was = {}, mind.ducked or {}
	local now: { [any]: boolean } = {}
	for _, one in world.people do
		now[one.id] = one.crouched == true
		if one.crouched and was[one.id] == false then
			table.insert(list, one)
		end
	end
	mind.ducked = now
	return list
end

function Manners.go(mind: any, world: any, to: any, pace: number)
	Brain.follow(mind, Grid.path(world.floor, mind, to), pace)
end

-- Is it far enough from the capsule for anything to happen there?
function Manners.out(at: any, door: number): boolean
	return at.z > 0 and Brain.away(at, CAPSULE) > door
end

-- On to some other room once it has arrived.
function Manners.stroll(mind: any, world: any, pace: number, door: number)
	if Brain.arrived(mind) and #world.rooms > 0 then
		local spot = world.rooms[mind.random:NextInteger(1, #world.rooms)]
		if Manners.out(spot, door) then
			Manners.go(mind, world, spot, pace)
		end
	end
end

-- The closest person out there, whom it can know about: seen or heard a moment ago, and free for the taking.
function Manners.closest(mind: any, world: any, door: number): (any, number)
	local best, near = nil, math.huge
	for id, known in mind.known do
		local one = Manners.person(world, id)
		if one and world.now - known.at < 1.5 and Manners.out(one, door) and not (world.taken and world.taken[id]) then
			local gap = Brain.away(mind, one)
			if gap < near then
				best, near = one, gap
			end
		end
	end
	return best, near
end

-- Somebody tripped it, netted it or blew a horn at it.
function Manners.resting(mind: any, now: number): boolean
	return mind.mode == "Rest" and now < (mind.until_ or 0)
end

return Manners
