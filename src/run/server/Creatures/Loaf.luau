--!strict
-- The big capybara does nothing. It lies down where the crew has to go, and only food makes it get up for longer. Pure rules in map space.
-- world.goals: where somebody has to get to, such as the thing to catch, a marker of the task or the way home.
local Brain = require(script.Parent.Brain)
local Grid = require(script.Parent.Grid)
local Kinds = require(script.Parent.Kinds)

local Loaf = {}

local CAPSULE = { x = 0, z = 0 }

-- A spot on somebody's way to where they have to go, a little before the end of it. Never by the capsule.
function Loaf.spot(mind: any, world: any): Grid.Point?
	local rules = Kinds.Loaf
	local goals = world.goals or {}
	if #goals == 0 or #world.people == 0 then
		return nil
	end
	local person = world.people[mind.random:NextInteger(1, #world.people)]
	local goal = goals[mind.random:NextInteger(1, #goals)]
	local way = Grid.path(world.floor, person, goal)
	if not way or #way == 0 then
		return nil
	end
	local left, at = rules.short, { x = goal.x, z = goal.z }
	for i = #way, 1, -1 do
		local from = if i > 1 then way[i - 1] else person
		local gap = Brain.away(at, from)
		if gap >= left then
			at = { x = at.x + (from.x - at.x) / gap * left, z = at.z + (from.z - at.z) / gap * left }
			break
		end
		left -= gap
		at = { x = from.x, z = from.z }
	end
	local id = Grid.nearest(world.floor, at.x, at.z)
	local spot = if id then Grid.at(world.floor, id) else nil
	return if spot and Brain.away(spot, CAPSULE) >= rules.home then spot else nil
end

function Loaf.think(mind: any, world: any)
	local rules, now = Kinds.Loaf, world.now
	local meal: any, close = nil, rules.smells
	for _, lure in world.lures do
		local gap = Brain.away(lure, mind)
		if gap < close and Brain.away(lure, CAPSULE) >= rules.home then
			meal, close = lure, gap
		end
	end
	if meal then
		if close < 6.5 then
			if mind.meal ~= meal.id or not mind.fullAt then
				mind.meal, mind.fullAt = meal.id, now + rules.takes
				Brain.stop(mind)
				Brain.become(mind, now, "Eat")
				Brain.say(mind, "Munch", 30, world)
			elseif now >= mind.fullAt then
				mind.fullAt = nil
				table.insert(mind.events, { "Ate", meal.id } :: any)
				mind.moveAt = now + rules.full -- it stays where the food was for a good while
				Brain.become(mind, now, "Lie")
			end
			return
		end
		local id = Grid.nearest(world.floor, meal.x, meal.z)
		local way = if id then Grid.path(world.floor, mind, Grid.at(world.floor, id)) else nil
		if way and #way > 0 and Brain.away(way[#way], meal) < 6 then
			mind.fullAt = nil
			if mind.mode ~= "Wander" then
				Brain.become(mind, now, "Wander")
				Brain.say(mind, "Sniff", 30, world)
			end
			Brain.follow(mind, way, rules.walk)
			return
		end
	end
	if mind.mode == "Lie" then
		if now < mind.moveAt then
			return
		end
		for _, person in world.people do
			if Brain.away(person, mind) < rules.watched then
				return -- it does not get up for people
			end
		end
		local spot = Loaf.spot(mind, world)
		if not spot or Brain.away(spot, mind) < 8 then
			mind.moveAt = now + 4
			return
		end
		mind.moveAt = now + rules.stays
		Brain.follow(mind, Grid.path(world.floor, mind, spot) or {}, rules.walk)
		Brain.become(mind, now, "Wander")
	elseif mind.mode ~= "Wander" or Brain.arrived(mind) then
		if mind.mode ~= "Wander" then -- it has only just arrived, or had a meal
			local spot = Loaf.spot(mind, world)
			if spot and Brain.away(spot, mind) >= 8 then
				mind.moveAt = now + rules.stays
				Brain.follow(mind, Grid.path(world.floor, mind, spot) or {}, rules.walk)
				Brain.become(mind, now, "Wander")
				return
			end
			mind.moveAt = now + 6
		end
		Brain.stop(mind)
		Brain.become(mind, now, "Lie")
		Brain.say(mind, "Idle", 26, world)
	end
end

-- Is this hunter beside one that lies there?
function Loaf.calms(loaf: any, other: any): boolean
	return loaf.mode == "Lie" and Brain.away(loaf, other) < Kinds.Loaf.calm
end

-- Beside it, nothing is worth getting excited about.
function Loaf.calm(other: any, now: number)
	other.quiet = math.max(other.quiet or 0, now + 1.5)
	if other.mode ~= "Roam" and other.mode ~= "Leave" and other.mode ~= "Lie" then
		other.target, other.locked, other.speed = nil, nil, 0
		table.clear(other.known)
		Brain.stop(other)
		Brain.become(other, now, "Roam")
		other.until_, other.planAt = now, now
	end
end

return Loaf
