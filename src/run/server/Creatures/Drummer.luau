--!strict
-- The nutcracker. He marches his round on the beat of his drum and only turns on a beat. Bow to him twice from the front and he salutes,
-- marches behind you for a while, and his jaw opens one lock. Run where he can see it, and he drums up everybody else.
-- Hunter runs this, numbers in Kinds.Drum. Pure rules in map space.
local Brain = require(script.Parent.Brain)
local Grid = require(script.Parent.Grid)
local Kinds = require(script.Parent.Kinds)
local Manners = require(script.Parent.Manners)

local Drummer = {}

-- Is this in front of him, as he stands now?
function Drummer.front(mind: any, at: Grid.Point, near: number): boolean
	local dx, dz = at.x - mind.x, at.z - mind.z
	local far = math.sqrt(dx * dx + dz * dz)
	return far <= near and (far < 0.1 or (dx * math.sin(mind.yaw) + dz * math.cos(mind.yaw)) / far >= Kinds.Drum.view)
end

-- He can open one lock for the person he marches behind.
function Drummer.cracks(mind: any, by: any, now: number): boolean
	return mind.mode == "Follow" and mind.target == by and not mind.cracked and now < mind.serves
end

local function salute(mind: any, world: any): boolean
	local rules, now = Kinds.Drum, world.now
	mind.bowed = mind.bowed or {}
	for _, one in Manners.bows(mind, world) do
		if Drummer.front(mind, one, rules.near) and Grid.sees(world.floor, mind, one) then
			local last = mind.bowed[one.id]
			if last and now - last <= rules.twice then
				mind.bowed, mind.target = {}, one.id
				return true
			end
			mind.bowed[one.id] = now
		end
	end
	return false
end

function Drummer.think(mind: any, world: any)
	local now, rules, row = world.now, Kinds.Drum, mind.kind
	Brain.sense(mind, world, { sight = row.sight, crouched = row.crouched, view = rules.view, close = 0 })
	local bowed = salute(mind, world)
	if Manners.resting(mind, now) then
		return
	elseif mind.mode == "Salute" then
		if now - mind.since >= rules.salutes then
			mind.serves, mind.cracked = now + rules.serves, false
			Brain.become(mind, now, "Follow")
		end
		return
	elseif mind.mode == "Follow" then
		local one = Manners.person(world, mind.target)
		if now >= mind.serves or not one and now - (mind.saw or now) > rules.waits then
			mind.target, mind.quiet = nil, now + rules.sulk
			table.insert(mind.events, { "Dismissed" })
			Brain.become(mind, now, "Roam")
		elseif one then
			mind.saw = now
			if Brain.away(mind, one) > rules.behind then
				if now >= mind.planAt or Brain.arrived(mind) then
					mind.planAt = now + 0.4
					Manners.go(mind, world, one, math.max(row.roam, math.min(20, one.speed + 2)))
				end
			else
				Brain.stop(mind)
				mind.face = math.atan2(one.x - mind.x, one.z - mind.z)
			end
		end
		return
	elseif bowed then
		Brain.stop(mind)
		mind.saw = now
		Brain.become(mind, now, "Salute")
		table.insert(mind.events, { "Salute", mind.target } :: any)
		return
	elseif mind.mode == "Alarm" then
		local one = Manners.person(world, mind.target)
		if not one or now - mind.since >= rules.angry or not Manners.out(one, rules.door) then
			mind.target, mind.quiet = nil, now + rules.sulk
			Brain.become(mind, now, "Roam")
		elseif now - mind.since < row.attack.warn then
			return
		elseif Brain.away(mind, one) <= row.attack.jaw then
			table.insert(mind.events, { "Hit", one.id, row.attack.why } :: any)
			mind.target, mind.quiet, mind.until_ = nil, now + rules.sulk, now + row.attack.rest
			Brain.stop(mind)
			Brain.become(mind, now, "Rest")
		elseif now >= mind.planAt or Brain.arrived(mind) then
			mind.planAt = now + 0.4
			Manners.go(mind, world, one, row.run)
		end
		return
	end
	for _, one in world.people do
		if now >= (mind.quiet or 0) and Brain.running(one, rules.running) and Manners.out(one, rules.door) and Drummer.front(mind, one, row.sight * (world.sight or 1)) and Grid.sees(world.floor, mind, one)
			and not (world.taken and world.taken[one.id]) then
			mind.target = one.id
			Brain.stop(mind)
			mind.face = math.atan2(one.x - mind.x, one.z - mind.z)
			Brain.become(mind, now, "Alarm")
			Brain.say(mind, "Attack", rules.alarm, world)
			return
		end
	end
	-- Somebody stands right in front of him and ducks: he stops, so that they can finish.
	local pause = false
	for id, at in mind.bowed do
		local one = Manners.person(world, id)
		pause = pause or one ~= nil and now - at <= rules.twice and Drummer.front(mind, one, rules.near)
	end
	Brain.become(mind, now, if pause then "Halt" else "Roam")
	if pause then
		mind.halted = mind.halted or { way = mind.way, step = mind.step }
		Brain.stop(mind)
	else
		if mind.halted then
			mind.way, mind.step, mind.halted = mind.halted.way, mind.halted.step, nil
		end
		Manners.stroll(mind, world, row.roam, rules.door)
	end
end

-- The body marches on, but it looks somewhere else only on a beat.
function Drummer.move(mind: any, world: any, dt: number)
	local looks = mind.yaw
	mind.turning = mind.turning or looks
	mind.yaw = mind.turning
	Brain.move(mind, dt)
	mind.turning = mind.yaw
	local beat = world.now // Kinds.Drum.beat
	if beat ~= mind.beat then
		mind.beat = beat
		looks = mind.turning
		if mind.speed > 1 and beat % 2 == 0 then
			table.insert(mind.events, { "Beat" })
		end
	end
	mind.yaw = looks
end

return Drummer
