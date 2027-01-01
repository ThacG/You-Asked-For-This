--!strict
-- The elephant. It follows the first person it saw carrying something, at a walk, for the rest of the contract. It does not go around
-- walls. Fed once, it is a friend: then it takes one heavy thing to the capsule on its back.
-- Hunter runs this, numbers in Kinds.Trunk. The caller supplies world.breach, which makes a doorway and says whether there is one now.
local Brain = require(script.Parent.Brain)
local Grid = require(script.Parent.Grid)
local Kinds = require(script.Parent.Kinds)
local Manners = require(script.Parent.Manners)

local Trunk = {}
local CAPSULE = { x = 0, z = 0 }

-- Something lies on its back. False when it does not want that from them.
function Trunk.load(mind: any, by: any, now: number): boolean
	if mind.friend ~= by or mind.haul or not mind.rides or Manners.resting(mind, now) then
		return false
	end
	mind.haul, mind.rides = { by = by }, false
	Brain.stop(mind)
	Brain.become(mind, now, "Haul")
	return true
end

function Trunk.think(mind: any, world: any)
	local now, rules, row = world.now, Kinds.Trunk, mind.kind
	Brain.sense(mind, world, { sight = row.sight, crouched = row.crouched, view = math.cos(math.rad(row.view)), close = row.close })
	if Manners.resting(mind, now) then
		mind.toward = nil
		return
	end
	if mind.haul then
		mind.toward = nil
		if Brain.away(mind, CAPSULE) <= rules.unload or Brain.arrived(mind) and now - mind.since > 3 and Brain.away(mind, CAPSULE) < rules.unload + 20 then
			table.insert(mind.events, { "Unload" })
			mind.haul = nil
			Brain.become(mind, now, "Roam")
		elseif Brain.arrived(mind) then
			Manners.go(mind, world, { x = 0, z = rules.unload - 2 }, row.run)
		end
		return
	end
	-- Food comes first. Whoever stands closest to it must have brought it.
	local bite, close = nil, rules.smells
	for _, lure in world.lures do
		local gap = Brain.away(mind, lure)
		if gap < close and Manners.out(lure, rules.unload) then
			bite, close = lure, gap
		end
	end
	if bite then
		mind.toward = nil
		if close <= rules.mouth then
			Brain.stop(mind)
			table.insert(mind.events, { "Ate", bite.id } :: any)
			local friend, near = nil, rules.thanks
			for _, one in world.people do
				local gap = Brain.away(mind, one)
				if gap < near then
					friend, near = one.id, gap
				end
			end
			if friend then
				mind.friend, mind.rides, mind.follows = friend, true, friend
				table.insert(mind.events, { "Friend", friend } :: any)
			end
			Brain.become(mind, now, "Eat")
			mind.fedUntil = now + rules.chews
		elseif now >= mind.planAt or Brain.arrived(mind) then
			mind.planAt = now + 0.5
			Brain.become(mind, now, "Roam")
			Manners.go(mind, world, bite, row.run)
		end
		return
	elseif mind.mode == "Eat" and now < (mind.fedUntil or 0) then
		return
	end
	if not mind.follows then
		for id, known in mind.known do
			if known.seen and known.holds and Manners.person(world, id) then
				mind.follows, mind.lostAt = id, nil
				table.insert(mind.events, { "Spot" })
				break
			end
		end
	end
	local one = mind.follows and Manners.person(world, mind.follows)
	if one then
		mind.lostAt = nil
		Brain.become(mind, now, "Follow")
		local near = Brain.away(mind, one) <= rules.gap or not Manners.out(one, rules.door)
		if not near and (now < (mind.detour or 0) or Grid.Storey(one.z) ~= Grid.Storey(mind.z)) then -- around the edge, or up the stairs like everybody else
			mind.toward = nil
			if now >= mind.planAt or Brain.arrived(mind) then
				mind.planAt = now + 1
				Manners.go(mind, world, one, row.run)
			end
			return
		end
		mind.toward = if near then nil else { x = one.x, z = one.z }
		Brain.stop(mind)
		mind.face = if near then math.atan2(one.x - mind.x, one.z - mind.z) else nil
		return
	end
	if mind.follows then -- aboard, down, or gone home. It waits a while, and then it is somebody else
		mind.lostAt = mind.lostAt or now
		mind.toward = nil
		if now - mind.lostAt < rules.waits then
			Brain.become(mind, now, "Follow")
			return
		end
		mind.follows, mind.lostAt = nil, nil
	end
	Brain.become(mind, now, "Roam")
	Manners.stroll(mind, world, row.roam, rules.door)
end

-- After somebody it walks in a straight line, and what stands there gets a doorway.
function Trunk.move(mind: any, world: any, dt: number)
	local to, rules = mind.toward, Kinds.Trunk
	if not to then
		Brain.move(mind, dt)
		return
	end
	local far = math.max(Brain.away(mind, to), 0.1)
	local dx, dz = (to.x - mind.x) / far, (to.z - mind.z) / far
	local gap = (math.atan2(dx, dz) - mind.yaw + math.pi) % (math.pi * 2) - math.pi
	mind.yaw += math.clamp(gap, -mind.twist * dt, mind.twist * dt)
	local pace = if math.abs(gap) > 0.8 or world.now < (mind.pushing or 0) then 0 else mind.kind.run
	mind.speed += math.clamp(pace - mind.speed, -40 * dt, mind.push * dt)
	local step = math.min(mind.speed * dt, math.max(far - rules.gap * 0.7, 0))
	local x, z = mind.x + dx * step, mind.z + dz * step
	if Grid.open(world.floor, x, z) or not Grid.open(world.floor, mind.x, mind.z) and Brain.away(mind, CAPSULE) > rules.door then
		mind.x, mind.z = x, z
		for _, one in world.people do -- it does not look where it walks
			if mind.speed > 4 and one.id ~= mind.friend and world.now >= (mind.bumped or 0) and Brain.away(mind, one) <= mind.kind.attack.jaw
				and (one.x - mind.x) * dx + (one.z - mind.z) * dz > 0 then
				mind.bumped = world.now + mind.kind.attack.rest
				table.insert(mind.events, { "Hit", one.id, mind.kind.attack.why } :: any)
			end
		end
	elseif world.now >= (mind.pushing or 0) then
		if mind.leaning then -- it has leaned against it long enough
			mind.leaning = nil
			if not world.breach or not world.breach(x + dx * rules.body, z + dz * rules.body) then
				mind.detour, mind.toward, mind.planAt = world.now + rules.detour, nil, 0 -- the edge of the map, or rock. So it goes around for once
			end
		else
			mind.leaning, mind.pushing, mind.speed = true, world.now + rules.leans, 0
			Brain.say(mind, "Attack", 60, world)
		end
	end
end

return Trunk
