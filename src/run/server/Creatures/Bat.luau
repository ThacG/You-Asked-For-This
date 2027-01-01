--!strict
-- The bat. It hangs from the ceiling and squeaks every four seconds, and a ring runs over the floor and through the walls. Whoever moves
-- when the ring comes past has been found. Whoever stands still sounds like furniture, also when it comes to look.
-- Hunter runs this, numbers in Kinds.Bat. Pure rules in map space.
local Brain = require(script.Parent.Brain)
local Grid = require(script.Parent.Grid)
local Kinds = require(script.Parent.Kinds)
local Manners = require(script.Parent.Manners)

local Bat = {}

local function rise(mind: any, now: number)
	mind.ping, mind.to, mind.target = nil, nil, nil
	mind.pingAt = now + Kinds.Bat.every
	Brain.become(mind, now, "Hang")
end

function Bat.think(mind: any, world: any)
	local now, rules, row = world.now, Kinds.Bat, mind.kind
	if Manners.resting(mind, now) then
		mind.ping = nil
		return
	elseif mind.mode == "Rest" or mind.mode == "Won" or not mind.pingAt then
		rise(mind, now)
		mind.pingAt = now + 1.5
	end
	if mind.mode == "Notice" then
		if now - mind.since >= row.attack.warn then
			Brain.become(mind, now, "Chase")
			Manners.go(mind, world, mind.to, row.run)
		end
		return
	elseif mind.mode == "Chase" then
		if Brain.away(mind, mind.to) <= 2 or Brain.arrived(mind) then
			for _, one in world.people do
				if Brain.away(mind, one) <= row.attack.jaw then
					if one.speed > rules.still then
						table.insert(mind.events, { "Hit", one.id, row.attack.why } :: any)
					else
						table.insert(mind.events, { "Furniture", one.id } :: any)
					end
				end
			end
			mind.until_ = now + row.attack.rest
			Brain.stop(mind)
			Brain.become(mind, now, "Rest")
		end
		return
	elseif mind.mode == "Roam" then
		if Brain.arrived(mind) then
			rise(mind, now)
			mind.pingAt = now + 1.5
		end
		return
	end
	Brain.become(mind, now, "Hang")
	if not mind.ping and now >= mind.pingAt then
		mind.ping, mind.passed = now, {}
		mind.pings = (mind.pings or 0) + 1
		Brain.say(mind, "Ping", 30, world)
	end
	local ping = mind.ping
	if ping then
		local ring = (now - ping) * rules.pace
		for _, one in world.people do
			local gap = Brain.away(mind, one)
			if not mind.passed[one.id] and gap <= ring and Grid.Storey(one.z) == Grid.Storey(mind.z) then
				mind.passed[one.id] = true
				if one.speed > rules.still and gap <= rules.ring * (world.sight or 1) and Manners.out(one, rules.door) then
					mind.to, mind.target, mind.ping = { x = one.x, z = one.z }, one.id, nil
					Brain.become(mind, now, "Notice")
					Brain.say(mind, "Attack", 60, world)
					table.insert(mind.events, { "Found", one.id } :: any)
					return
				end
			end
		end
		if ring > rules.ring then
			mind.ping, mind.pingAt = nil, ping + rules.every
			if mind.pings >= rules.moves then -- nobody here, so it tries another ceiling
				mind.pings = 0
				Brain.become(mind, now, "Roam")
				Manners.stroll(mind, world, row.roam, rules.door)
			end
		end
	end
end

function Bat.move(mind: any, _: any, dt: number)
	local up = if mind.mode == "Hang" or mind.mode == "Notice" then Kinds.Bat.ceiling elseif mind.mode == "Roam" then Kinds.Bat.ceiling - 3 elseif mind.mode == "Rest" then 0 else 2
	mind.high += math.clamp(up - mind.high, -14 * dt, 9 * dt)
	Brain.move(mind, dt)
end

return Bat
