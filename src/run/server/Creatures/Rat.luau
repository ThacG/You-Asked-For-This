--!strict
-- One of twelve rats. It carries loot that lies on the ground to the one nest of the crowd, piece by piece. Loud steps, loud noises and,
-- in the dark, a torch scatter it, and it drops what it had. It never takes the thing of the contract and never anything out of hands.
-- Hunter runs this, numbers in Kinds.Rats. The caller supplies world.prizes, world.nest and world.claims, and moves the thing. Pure rules.
local Brain = require(script.Parent.Brain)
local Grid = require(script.Parent.Grid)
local Kinds = require(script.Parent.Kinds)

local Rat = {}
local CAPSULE = { x = 0, z = 0 }

local function free(mind: any, world: any)
	for id, who in world.claims do
		if who == mind then
			world.claims[id] = nil
		end
	end
	mind.haul, mind.want_ = nil, nil
end

local function go(mind: any, world: any, to: any, pace: number)
	Brain.follow(mind, Grid.path(world.floor, mind, to), pace)
end

local function scare(mind: any, world: any, noises: { any }): any?
	local rules = Kinds.Rats
	for _, noise in noises do
		if noise.loud >= rules.loud and Brain.away(mind, noise) <= rules.scatter then
			return noise
		end
	end
	for _, person in world.people do
		local gap = Brain.away(mind, person)
		if gap <= rules.scatter and (Brain.running(person, rules.running) or world.dark and not person.unlit and gap > 0.1
			and ((mind.x - person.x) * (person.lookX or 0) + (mind.z - person.z) * (person.lookZ or 0)) / gap > 0.8) then
			return person
		end
	end
	return nil
end

function Rat.think(mind: any, world: any)
	local now, rules, row = world.now, Kinds.Rats, mind.kind
	local noises = Brain.sense(mind, world, { sight = row.sight, crouched = row.crouched, view = -1, close = row.close })
	if mind.mode == "Rest" and now < (mind.until_ or 0) then
		free(mind, world)
		return
	elseif mind.mode == "Flee" and now < mind.until_ then
		return
	end
	local from = scare(mind, world, noises)
	if from then
		free(mind, world)
		local dx, dz = mind.x - from.x, mind.z - from.z
		local far = math.max(math.sqrt(dx * dx + dz * dz), 0.1)
		local id = Grid.nearest(world.floor, mind.x + dx / far * rules.flees, mind.z + dz / far * rules.flees)
		mind.until_ = now + rules.hides
		Brain.become(mind, now, "Flee")
		if id then
			go(mind, world, Grid.at(world.floor, id), row.run)
		end
		return
	end
	local nest = world.nest
	if mind.haul then
		if Brain.away(mind, nest) <= rules.stash then
			table.insert(mind.events, { "Stash", mind.haul.id } :: any)
			free(mind, world)
		elseif Brain.arrived(mind) then
			go(mind, world, nest, row.roam)
		end
		return
	end
	Brain.become(mind, now, "Roam")
	local best: any, near = nil, math.huge
	mind.skip = mind.skip or {}
	for _, prize in world.prizes or {} do
		local gap = Brain.away(mind, prize)
		if gap < near and not prize.heavy and (world.claims[prize.id] == nil or world.claims[prize.id] == mind) and now >= (mind.skip[prize.id] or 0)
			and prize.z > 0 and Brain.away(prize, CAPSULE) > rules.door and Brain.away(prize, nest) > rules.pile then
			best, near = prize, gap
		end
	end
	if best then
		if near <= rules.grabs then
			world.claims[best.id] = mind
			mind.haul, mind.want_ = { id = best.id }, nil
			go(mind, world, nest, row.roam)
		elseif mind.want_ ~= best.id then
			free(mind, world)
			world.claims[best.id], mind.want_ = mind, best.id
			go(mind, world, best, row.run)
		elseif Brain.arrived(mind) then -- it cannot get there, so it leaves that one for a while
			free(mind, world)
			mind.skip[best.id] = now + 20
		end
		return
	end
	if Brain.arrived(mind) and #world.spots > 0 then
		local spot = world.spots[mind.random:NextInteger(1, #world.spots)]
		if Brain.away(spot, CAPSULE) > rules.door then
			go(mind, world, spot, row.roam)
		end
	end
end

function Rat.move(mind: any, _: any, dt: number)
	Brain.move(mind, dt)
end

-- What was carried is not there any more.
function Rat.lost(mind: any, world: any)
	free(mind, world)
	Brain.stop(mind)
end

return Rat
