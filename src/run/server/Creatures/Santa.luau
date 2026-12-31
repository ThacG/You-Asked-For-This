--!strict
-- Santa keeps a list. He walks up to whoever carries the most, looks into their bags and takes one thing into his sack. Whoever has
-- nothing gets a present. Hunter runs this, numbers in Kinds.Santa. What is taken and given is the caller's business. Pure rules.
local Brain = require(script.Parent.Brain)
local Grid = require(script.Parent.Grid)
local Kinds = require(script.Parent.Kinds)

local Santa = {}
local CAPSULE = { x = 0, z = 0 }

local function most(world: any): number
	local all = 0
	for _, person in world.people do
		all = math.max(all, person.load or 0)
	end
	return all
end

-- "Take": the one who carries the most. "Gift": empty hands, once. Nil: just in between.
function Santa.judge(load: number, highest: number, gifted: boolean): string?
	if load > 0 and load >= highest then
		return "Take"
	elseif load == 0 and not gifted then
		return "Gift"
	end
	return nil
end

function Santa.think(mind: any, world: any)
	local now, rules, row = world.now, Kinds.Santa, mind.kind
	mind.judged, mind.gifted = mind.judged or {}, mind.gifted or {}
	Brain.sense(mind, world, { sight = row.sight, crouched = row.crouched, view = -1, close = row.close })
	if mind.mode == "Windup" or mind.mode == "Rest" and now < (mind.until_ or 0) then
		return
	end
	local highest = most(world)
	local prey: any, best = nil, -math.huge
	for _, person in world.people do
		local known = mind.known[person.id]
		if not known or now - known.at > 1.5 or now < (mind.judged[person.id] or 0) or Brain.away(person, CAPSULE) <= rules.door or world.taken and world.taken[person.id] then
			continue
		end
		local what = Santa.judge(person.load or 0, highest, mind.gifted[person.id] == true)
		local score = (if what == "Take" then 1000 elseif what == "Gift" then 0 else -math.huge) - Brain.away(mind, person)
		if score > best then
			prey, best = person, score
		end
	end
	if prey then
		mind.target = prey.id
		if Brain.away(mind, prey) <= row.attack.reach and Grid.sees(world.floor, mind, prey) then
			mind.yaw = math.atan2(prey.x - mind.x, prey.z - mind.z)
			Brain.stop(mind)
			Brain.become(mind, now, "Windup")
			Brain.say(mind, "Attack", 50, world)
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

function Santa.move(mind: any, world: any, dt: number)
	local now, rules, row = world.now, Kinds.Santa, mind.kind
	if mind.mode ~= "Windup" then
		Brain.move(mind, dt)
		return
	end
	mind.speed = 0
	if now - mind.since < row.attack.warn then
		return
	end
	for _, person in world.people do
		if person.id == mind.target and Brain.away(mind, person) <= row.attack.reach + 2 and Brain.away(person, CAPSULE) > rules.door then
			local what = Santa.judge(person.load or 0, most(world), mind.gifted[person.id] == true)
			if what then
				mind.gifted[person.id] = mind.gifted[person.id] or what == "Gift"
				table.insert(mind.events, { what, person.id } :: any)
			end
			mind.judged[person.id] = now + rules.again
		end
	end
	mind.target = nil
	Brain.become(mind, now, "Roam")
	Brain.stop(mind)
end

return Santa
