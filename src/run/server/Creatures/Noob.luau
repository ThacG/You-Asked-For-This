--!strict
-- The new colleague. Helmet back to front, map upside down, first day. He follows whoever greeted him with a bow or gave him something,
-- presses every button and carries loot: one time in two even to the capsule. Point at a thing and he fetches it, or something like it.
-- He cannot hurt anybody. He is only loud. Hunter runs this, numbers in Kinds.Noob. Pure rules in map space.
local Brain = require(script.Parent.Brain)
local Kinds = require(script.Parent.Kinds)
local Manners = require(script.Parent.Manners)

local Noob = {}

local function prize(world: any, id: any): any
	for _, one in world.prizes or {} do
		if one.id == id then
			return one
		end
	end
	return nil
end

-- He likes whoever is nice to him.
function Noob.like(mind: any, id: any, now: number)
	if mind.target ~= id then
		mind.target = id
		table.insert(mind.events, { "Friend", id } :: any)
	end
	mind.lostAt = nil
	mind.nice = now
end

-- Somebody points at something for him. He nods, and sometimes he has even understood.
function Noob.point(mind: any, by: any, id: any, world: any): boolean
	local wanted = prize(world, id)
	if mind.target ~= by or mind.haul or not wanted or wanted.heavy or Manners.resting(mind, world.now) then
		return false
	end
	local other, near = wanted, math.huge
	if mind.random:NextNumber() < Kinds.Noob.wrong then
		for _, one in world.prizes do
			local gap = Brain.away(one, wanted)
			if one.id ~= id and not one.heavy and gap < near then
				other, near = one, gap
			end
		end
	end
	mind.errand = { id = other.id, to = by, right = other == wanted, at = world.now }
	mind.planAt = 0
	return true
end

local function done(mind: any, now: number)
	mind.haul, mind.errand = nil, nil
	mind.nextAt = now + Kinds.Noob.breaks
	Brain.stop(mind)
end

function Noob.lost(mind: any, now: number)
	done(mind, now)
end

function Noob.think(mind: any, world: any)
	local now, rules, row = world.now, Kinds.Noob, mind.kind
	Brain.sense(mind, world, { sight = row.sight, crouched = row.crouched, view = -1, close = row.close })
	for _, one in Manners.bows(mind, world) do
		if Brain.away(mind, one) <= rules.greets then
			Noob.like(mind, one.id, now)
		end
	end
	if Manners.resting(mind, now) then
		if mind.haul then
			table.insert(mind.events, { "PutDown" })
			done(mind, now)
		end
		return
	end
	mind.nextAt = mind.nextAt or now + 6
	local friend = mind.target and Manners.person(world, mind.target)
	if friend then
		mind.lostAt = nil
	elseif mind.target then
		mind.lostAt = mind.lostAt or now
		if now - mind.lostAt > rules.waits then
			mind.target, mind.lostAt = nil, nil
		end
	end
	if mind.haul then
		local to: any = mind.haul.to
		if mind.haul.by then
			to = Manners.person(world, mind.haul.by)
		end
		if not to or Brain.away(mind, to) <= rules.gives or now - mind.haul.at > rules.longest then
			table.insert(mind.events, { "PutDown", if mind.haul.by then mind.haul.by else nil, mind.haul.right } :: any)
			done(mind, now)
			return
		end
		Brain.become(mind, now, "Fetch")
		if now >= mind.planAt or Brain.arrived(mind) then
			mind.planAt = now + 0.7
			Manners.go(mind, world, to, row.run)
		end
		return
	end
	if not mind.errand and now >= mind.nextAt then -- an idea of his own
		mind.nextAt = now + rules.breaks
		local best, near = nil, rules.looks
		for _, one in world.prizes or {} do
			local gap = Brain.away(mind, one)
			if gap < near and not one.heavy and Manners.out(one, rules.door) and not (mind.had and mind.had[one.id]) then
				best, near = one, gap
			end
		end
		if best and mind.random:NextNumber() < 0.6 then
			local home = mind.random:NextNumber() < rules.home
			local spot = #world.rooms > 0 and world.rooms[mind.random:NextInteger(1, #world.rooms)] or best
			mind.errand = { id = best.id, at = now, home = home, spot = if home then { x = 0, z = rules.step } else spot }
			mind.planAt = 0
		else -- whatever can be pressed gets pressed
			table.insert(mind.events, { "Press" })
			Brain.say(mind, "Attack", rules.loud, world)
		end
	end
	local errand = mind.errand
	if errand then
		local thing = prize(world, errand.id)
		if not thing or now - errand.at > rules.longest then
			done(mind, now)
			return
		end
		Brain.become(mind, now, "Fetch")
		if Brain.away(mind, thing) <= rules.grabs then
			mind.had = mind.had or {}
			mind.had[thing.id] = true -- once each, so he does not carry one mug around forever
			mind.haul = { id = thing.id, by = errand.to, to = errand.spot, right = errand.right, at = now }
			mind.errand, mind.planAt = nil, 0
			table.insert(mind.events, { "PickUp", thing.id } :: any)
		elseif now >= mind.planAt or Brain.arrived(mind) then
			mind.planAt = now + 0.7
			Manners.go(mind, world, thing, row.run)
		end
		return
	end
	if friend and Manners.out(friend, rules.door) then
		Brain.become(mind, now, "Follow")
		if Brain.away(mind, friend) > rules.gap then
			if now >= mind.planAt or Brain.arrived(mind) then
				mind.planAt = now + 0.5
				Manners.go(mind, world, friend, math.min(row.run, math.max(row.roam, friend.speed + 1)))
			end
		else
			Brain.stop(mind)
			mind.face = math.atan2(friend.x - mind.x, friend.z - mind.z)
		end
		return
	end
	Brain.become(mind, now, "Roam")
	Manners.stroll(mind, world, row.roam, rules.door)
end

function Noob.move(mind: any, _: any, dt: number)
	Brain.move(mind, dt)
end

return Noob
