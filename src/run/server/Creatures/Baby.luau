--!strict
-- The baby. Ten studs tall, and asleep. Every loud noise takes a third of its sleep. Once that is gone it crawls to whoever was loudest
-- and hugs them, and its crying brings everything else. Ducking beside it in the rhythm of a lullaby puts it back to sleep.
-- Hunter runs this, numbers in Kinds.Baby. Pure rules in map space.
local Brain = require(script.Parent.Brain)
local Kinds = require(script.Parent.Kinds)
local Manners = require(script.Parent.Manners)

local Baby = {}

local function sleep(mind: any, now: number)
	mind.sleep, mind.song, mind.beats, mind.target = Kinds.Baby.sleep, 0, {}, nil
	Brain.stop(mind)
	Brain.become(mind, now, "Sleep")
end

-- The lullaby. Each of them keeps their own time, so two people are done twice as fast.
local function lull(mind: any, world: any): boolean
	local rules, now = Kinds.Baby, world.now
	for _, one in Manners.bows(mind, world) do
		if Brain.away(mind, one) <= rules.beside then
			local last = mind.beats[one.id]
			local gap = if last then now - last else math.huge
			if gap >= rules.beat[1] then
				mind.song = if gap <= rules.beat[2] or mind.song > 0 and now - mind.sangAt <= rules.beat[2] then mind.song + 1 else 1
				mind.beats[one.id], mind.sangAt = now, now
				table.insert(mind.events, { "Lullaby", mind.song } :: any)
			else -- far too hasty. That is no song
				mind.song, mind.beats[one.id] = math.max(0, mind.song - 1), now
			end
		end
	end
	if mind.song > 0 and now - mind.sangAt > rules.beat[2] then
		mind.song = 0
	end
	return mind.song >= rules.verses
end

local function louder(world: any, mind: any, noises: { any }): any?
	local best: any = nil
	for _, noise in noises do
		if noise.loud >= Kinds.Baby.loud and noise.by ~= mind and (not best or noise.loud > best.loud) then
			best = noise
		end
	end
	if not best then
		return nil
	end
	if Manners.person(world, best.by) then
		return best.by
	end
	local who, near = nil, math.huge -- whoever stands next to it must have been it
	for _, one in world.people do
		local gap = Brain.away(one, best)
		if gap < near then
			who, near = one.id, gap
		end
	end
	return who or "Nobody"
end

function Baby.think(mind: any, world: any)
	local now, rules, row = world.now, Kinds.Baby, mind.kind
	if not mind.sleep then
		mind.hugged, mind.wokeAt, mind.criedAt = {}, -99, -99
		sleep(mind, now)
	end
	local noises = Brain.sense(mind, world, { sight = row.sight, crouched = row.crouched, view = -1, close = row.close })
	local sang = lull(mind, world)
	if Manners.resting(mind, now) then
		return
	end
	local who = louder(world, mind, noises)
	if mind.mode == "Sleep" then
		if who and now - mind.wokeAt >= rules.again then
			mind.wokeAt, mind.sleep = now, mind.sleep - 1
			if mind.sleep > 0 then
				table.insert(mind.events, { "Stir" })
			else
				mind.target = who
				Brain.become(mind, now, "Cry")
				Brain.say(mind, "Attack", rules.cry, world)
			end
		end
		return
	elseif sang then
		sleep(mind, now)
		table.insert(mind.events, { "Asleep" })
		return
	elseif mind.mode == "Hug" then
		if now - mind.criedAt >= rules.cries then
			mind.criedAt = now
			Brain.say(mind, "Cry", rules.cry, world)
		end
		if now - mind.since >= rules.hugs or not Manners.person(world, mind.target) then
			mind.hugged[mind.target], mind.target = now, nil
			Brain.become(mind, now, "Sit")
		end
		return
	elseif mind.mode == "Cry" then -- it sits up first, so that everybody sees it coming
		if now - mind.since >= rules.warn then
			Brain.become(mind, now, "Crawl")
		end
		return
	end
	if who and who ~= "Nobody" then
		mind.target = who
	end
	if mind.song > 0 then -- it listens
		Brain.stop(mind)
		Brain.become(mind, now, "Sit")
		return
	end
	local function fine(id: any): boolean
		local one = Manners.person(world, id)
		return one ~= nil and Manners.out(one, rules.door) and now - (mind.hugged[id] or -99) >= rules.peace
	end
	if not fine(mind.target) then
		mind.target = nil
		local near = math.huge
		for id, known in mind.known do
			local gap = Brain.away(mind, known)
			if fine(id) and gap < near then
				mind.target, near = id, gap
			end
		end
	end
	local prey = mind.target and Manners.person(world, mind.target)
	if not prey then
		Brain.stop(mind)
		Brain.become(mind, now, "Sit")
		if now - mind.since >= rules.tired then -- nobody plays with it
			sleep(mind, now)
			table.insert(mind.events, { "Asleep" })
		end
		return
	end
	Brain.become(mind, now, "Crawl")
	if Brain.away(mind, prey) <= rules.reach then
		Brain.stop(mind)
		mind.face, mind.criedAt = math.atan2(prey.x - mind.x, prey.z - mind.z), now
		Brain.become(mind, now, "Hug")
		table.insert(mind.events, { "Hit", prey.id, row.attack.why } :: any)
		table.insert(mind.events, { "Hold", prey.id, rules.hugs } :: any)
		Brain.say(mind, "Cry", rules.cry, world)
	elseif now >= mind.planAt or Brain.arrived(mind) then
		mind.planAt = now + 0.5
		Manners.go(mind, world, prey, row.run)
	end
end

function Baby.move(mind: any, _: any, dt: number)
	Brain.move(mind, dt)
end

return Baby
