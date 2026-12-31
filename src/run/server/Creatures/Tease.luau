--!strict
-- The tiger plays with you. It carries you off, puts you down, gives you a head start and catches you again. After a few goes it is bored,
-- and something shiny on the floor is better than anybody. Pure rules in map space. mind.paw: what it has in its mouth, or has just let go.
local Brain = require(script.Parent.Brain)
local Grid = require(script.Parent.Grid)
local Kinds = require(script.Parent.Kinds)

local Tease = {}

export type Paw = { id: any, phase: string, until_: number } -- phase: Carry, then Head (start)

local CAPSULE = { x = 0, z = 0 }

-- A paw has landed.
function Tease.catch(mind: any, id: any, now: number)
	mind.paw = { id = id, phase = "Carry", until_ = now + Kinds.Toy.carries } :: Paw
	mind.catches[id] = (mind.catches[id] or 0) + 1
end

local function putDown(mind: any)
	table.insert(mind.events, { "PutDown" })
end

-- The way to where it carries you: not far, and never closer to home than here, also not on the way, because it may put you down before
-- it gets there. Nil: it puts you down on the spot.
local function corner(mind: any, world: any): { Grid.Point }?
	local spots, here = {}, Brain.away(mind, CAPSULE)
	for _, spot in world.rooms do
		local far, home = Brain.away(spot, mind), Brain.away(spot, CAPSULE)
		if far > 8 and home > math.max(Kinds.Toy.home, here) then
			table.insert(spots, { at = spot, score = -math.abs(far - 30) + mind.random:NextNumber(0, 20) + 0.2 * home })
		end
	end
	table.sort(spots, function(a, b)
		return a.score > b.score
	end)
	for i = 1, math.min(#spots, 6) do
		local way = Grid.path(world.floor, mind, spots[i].at)
		local fine = way ~= nil and #way > 0
		for _, step in way or {} do
			fine = fine and Brain.away(step, CAPSULE) >= here - 2
		end
		if fine then
			return way
		end
	end
	return nil
end

-- The first thing on the floor that glitters and that it has not tired of.
function Tease.shiny(mind: any, world: any): any
	local found: any, close = nil, Kinds.Toy.shiny
	for _, lure in world.lures do
		local gap = Brain.away(lure, mind)
		if gap < close and not mind.played[lure.id] and Brain.away(lure, CAPSULE) >= Kinds.Toy.home then
			found, close = lure, gap
		end
	end
	return found
end

-- True when the game is what it does now, and the hunting waits. leave: how it goes to rest, from Hunter.
function Tease.think(mind: any, world: any, leave: (number?) -> ()): boolean
	local rules, now = Kinds.Toy, world.now
	if mind.mode == "Toy" then
		local still = false
		for _, lure in world.lures do
			still = still or lure.id == mind.toy
		end
		if still and now < mind.until_ then
			return true
		end
		mind.played[mind.toy] = true
		leave(0.5)
		return true
	end
	if mind.mode == "Windup" then
		return false
	end
	local shiny = Tease.shiny(mind, world)
	if shiny then
		if mind.paw then
			if mind.paw.phase == "Carry" then
				putDown(mind)
			end
			mind.paw = nil
		end
		if Brain.away(shiny, mind) < 5 then
			mind.toy, mind.until_, mind.target = shiny.id, now + rules.plays, nil
			Brain.stop(mind)
			Brain.become(mind, now, "Toy")
			Brain.say(mind, "Purr", 40, world)
			return true
		end
		local id = Grid.nearest(world.floor, shiny.x, shiny.z)
		local way = if id then Grid.path(world.floor, mind, Grid.at(world.floor, id)) else nil
		if way and #way > 0 and Brain.away(way[#way], shiny) < 6 then
			mind.target = nil
			Brain.become(mind, now, "Investigate")
			Brain.follow(mind, way, mind.kind.run)
			return true
		end
	end
	local paw: Paw? = mind.paw
	if not paw then
		return false
	end
	if paw.phase == "Carry" then
		if mind.mode ~= "Carry" then
			if mind.mode == "Rest" or mind.mode == "Won" then
				if now < mind.until_ then
					return true
				end
			end
			Brain.become(mind, now, "Carry")
			Brain.follow(mind, corner(mind, world), rules.pace)
		elseif now >= paw.until_ or Brain.arrived(mind) and now - mind.since > 1.5 then
			putDown(mind)
			paw.phase, paw.until_ = "Head", now + rules.head
			Brain.stop(mind)
			Brain.become(mind, now, "Head")
			Brain.say(mind, "Purr", 40, world)
		end
		return true
	end
	if now < paw.until_ then
		return true -- off you go
	end
	mind.paw = nil
	if (mind.catches[paw.id] or 0) >= rules.catches then
		mind.bored[paw.id], mind.catches[paw.id] = now + rules.bored, 0
		leave()
		return true
	end
	mind.attackAt, mind.planAt, mind.chasing = now, now, now
	Brain.become(mind, now, "Roam")
	return false
end

return Tease
