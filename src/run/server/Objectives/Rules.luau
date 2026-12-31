--!strict
-- What the crew has to do with the thing it wrote. Pure rules in map space, one state for each contract, without parts or players.
-- Everything that can be done is a post: somewhere to go, and something to hold E for. Things that are carried are posts too, and wait
-- where somebody dropped them. A person is { id, x, z, speed, aboard }. Whoever is down or gone is simply not in the list.
local Grid = require(script.Parent.Parent.Creatures.Grid)
local DepthMap = require(script.Parent.Parent.DepthMap)
local Objectives = require(game:GetService("ReplicatedStorage").Run.Objectives)
local Tools = require(game:GetService("ReplicatedStorage").Run.Tools)

local Rules = {}

export type Point = { x: number, z: number }
export type Person = { id: any, x: number, z: number, speed: number, aboard: boolean }
export type Post = {
	id: number, kind: string, x: number, z: number, hold: number,
	on: boolean, -- it can be used, unless needs says you have to bring something
	lit: number?, holder: any?, -- an end of a rainbow: until when it is lit, and who lit it
	needs: string?, by: any?, done: boolean, hops: number, hopAt: number,
	home: Point?, left: number?, -- waits in the capsule and goes back there: since when nobody was near it
}
export type Event = { kind: string, x: number?, z: number?, loud: number?, who: any?, reason: string?, detail: any? } -- Noise, Tell or Say
export type World = { now: number, hunters: { Point }, sees: (Point, Point) -> boolean }
export type Walker = { x: number, z: number, yaw: number, speed: number, mode: string, leader: any?, path: { Point }, planAt: number, since: number, until_: number, calm: number, called: number? }
export type State = {
	id: string, row: Objectives.Row, crew: number, depth: number, have: number, need: number, stage: string, -- Work, then Carry or Home
	posts: { Post }, bag: { [any]: { Post } }, out: { Event }, sites: any, random: Random, home: Point, spot: Point,
	time: number, mood: string, humAt: number, alarmAt: number?, real: number, poses: { { mode: string, x: number, z: number } }, nextAt: number, seen: Point, seenAt: number, walker: Walker?,
	hits: number, sweets: number, rollAt: number, alone: boolean, far: number, -- the pinata and the rainbow
	kit: { [any]: string }, quiet: { [any]: boolean }, -- who has which tool of the rack, and whose parcel lies under its cover
	shot: string?, -- what became of the last picture: Good, NoView, Blurred or SamePose
}

Rules.Lens = 22 -- how close a camera has to be
Rules.Apart = 16 -- the same pose counts again this far from the last time
Rules.Close = 14 -- how close somebody has to stay to something that works
Rules.Shy = 11 -- a monster this close stops the work
Rules.Lost = 36 -- it does not follow anybody further away than this
Rules.Fear = 15 -- a monster this close sends it running
Rules.Watch = 24 -- a monster this close may not see the swap
Rules.Startle = 12 -- small ones hop away from anybody this close who is louder than sneaking
Rules.Sneak = 10
Rules.Walk, Rules.Flee = 12.5, 14 -- how fast it follows, and how fast it panics
Rules.Smell, Rules.Hum = 50, 55 -- how far a snack and a parcel give you away
Rules.Reach = 4.5 -- walking this close picks a sweet up
Rules.Roll = 1.2 -- seconds until the sweets of a broken pinata lie still
Rules.Stand = 6.5 -- this close keeps an end of the rainbow lit
Rules.Together = 6 -- seconds an end stays lit for a crew
Rules.Aboard = -11 -- where things wait in the capsule, behind the threshold in map space
Rules.Near = 40 -- what belongs into the capsule stays where it lies as long as somebody is this close
Rules.Prism = 1.5 -- so much longer an end stays lit for the prism
Rules.Spare = 9 -- alone it stays lit as long as the way to the other end takes, and this much more
local SCARED = { Run = true, Startle = true, Carried = true } :: { [string]: boolean }

local function away(a: Point, b: Point): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

-- The closest point to this that somebody can walk to from the capsule.
local function land(sites: any, x: number, z: number): Point
	local id = Grid.nearest(sites.floor, x, z)
	if id and sites.reach.cost[id] then
		return Grid.at(sites.floor, id)
	end
	local best, near = sites.spots[1], math.huge
	for _, spot in sites.spots do
		local gap = (spot.x - x) ^ 2 + (spot.z - z) ^ 2
		if gap < near then
			best, near = spot, gap
		end
	end
	return { x = best.x, z = best.z }
end

local function add(s: State, kind: string, at: Point, hold: number, needs: string?): Post
	local post: Post = { id = #s.posts + 1, kind = kind, x = at.x, z = at.z, hold = hold, on = true, needs = needs, by = nil, done = false, hops = 0, hopAt = 0 }
	table.insert(s.posts, post)
	return post
end

local function noise(s: State, at: Point, loud: number)
	table.insert(s.out, { kind = "Noise", x = at.x, z = at.z, loud = loud })
end

local function tell(s: State, reason: string, who: any?, detail: any?)
	table.insert(s.out, { kind = "Tell", reason = reason, who = who, detail = detail })
end

local function finish(s: State, at: Point)
	s.stage, s.spot = s.row.ends, { x = at.x, z = at.z }
	for _, post in s.posts do
		post.on = false
	end
	table.clear(s.bag)
	tell(s, "TaskDone", nil, s.id)
end

-- How far it is to walk from one place to another.
local function walk(s: State, a: Point, b: Point): number
	local goal = Grid.nearest(s.sites.floor, b.x, b.z)
	return if goal then Grid.search(s.sites.floor, a, math.huge, b).cost[goal] or away(a, b) else away(a, b)
end

-- Two ends of a rainbow, well apart, but not so far that one person could never run it.
local function ends(s: State)
	local spots = s.sites.spots
	local best, a, b = -math.huge, spots[1], spots[#spots]
	for _ = 1, 40 do
		local one, two = spots[s.random:NextInteger(1, #spots)], spots[s.random:NextInteger(1, #spots)]
		local score = -math.abs(away(one, two) - 70)
		if score > best then
			best, a, b = score, one, two
		end
	end
	for i, at in { a, b } do
		local post = s.posts[i]
		post.x, post.z, post.lit, post.holder = at.x, at.z, nil, nil
	end
	s.far = walk(s, a, b)
end

local function lasts(s: State, who: any): number
	return (if s.alone then s.far / Rules.Walk + Rules.Spare else Rules.Together) * (if s.kit[who] == "Prism" then Rules.Prism else 1)
end

-- Both at once: there it is.
local function shine(s: State, now: number): boolean
	local a, b = s.posts[1], s.posts[2]
	if not (a.lit and b.lit and a.lit > now - 0.01 and b.lit > now - 0.01) then
		return false
	end
	s.have += 1
	noise(s, a, 60)
	noise(s, b, 60)
	if s.have >= s.need then
		a.done, b.done = true, true
		finish(s, s.home)
	else
		ends(s)
		tell(s, "TaskStep", nil, `{s.have}/{s.need}`)
	end
	return true
end

-- The pinata is open. Its sweets roll everywhere, and all of them count.
local function burst(s: State, pinata: Post, now: number)
	pinata.on, pinata.done = false, true
	s.have, s.need, s.rollAt = 0, s.sweets, now + Rules.Roll
	noise(s, pinata, 100)
	local near = {}
	for _, spot in s.sites.spots do
		local gap = away(spot, pinata)
		if gap > 6 and gap < 36 then
			table.insert(near, spot)
		end
	end
	for i = 1, s.sweets do
		local at = if #near > 0 then table.remove(near, s.random:NextInteger(1, #near)) :: any else land(s.sites, pinata.x + math.sin(i * 2.4) * (7 + i), pinata.z + math.cos(i * 2.4) * (7 + i))
		add(s, "Sweet", at, 0)
	end
	tell(s, "PinataBroke")
end

local function sweet(s: State, post: Post)
	post.on, post.done = false, true
	s.have += 1
	if s.have >= s.need then
		finish(s, s.home)
	end
end

-- sites: from DepthMap.new for this map. home: where the thing starts.
-- tough: how hard the thing makes it, see shared/Toughness.
function Rules.new(id: string, sites: any, home: Point, crew: number, depth: number, seed: number, tough: any?): State
	local row = Objectives.row(id)
	sites.reach = sites.reach or Grid.search(sites.floor, { x = 0, z = 0 }, math.huge)
	sites.free, sites.used = table.clone(sites.spots), {}
	local at = land(sites, home.x, home.z)
	if at.x ^ 2 + at.z ^ 2 < (sites.safe + 4) ^ 2 then
		at = DepthMap.near(sites, home.x, home.z)
	end
	for i = #sites.free, 1, -1 do -- nothing else stands where the thing is
		if #sites.free > 12 and away(sites.free[i], at) < 8 then
			table.remove(sites.free, i)
		end
	end
	local need = Objectives.need(id, crew, depth, tough and tough.more)
	if tough and (tough.far or tough.near) then -- a hard thing is kept further from the capsule, an easy one close
		local order = table.clone(sites.free)
		table.sort(order, function(a, b)
			return if a.walk ~= b.walk then a.walk < b.walk else a.x * 1000 + a.z < b.x * 1000 + b.z
		end)
		local drop = math.min(#order - need * 2 - 8, #order * 2 // 5)
		for i = 1, drop do
			local spot = order[if tough.far then i else #order + 1 - i]
			table.remove(sites.free, table.find(sites.free, spot) :: number)
		end
	end
	local s: State = {
		id = id, row = row, crew = crew, depth = depth, have = 0, need = need, stage = "Work",
		posts = {}, bag = {}, out = {}, sites = sites, random = Random.new(seed * 17 + depth), home = { x = at.x, z = at.z }, spot = { x = at.x, z = at.z },
		time = 0, mood = "", humAt = 0, alarmAt = nil, real = 0, poses = {}, nextAt = 0, seen = { x = at.x, z = at.z }, seenAt = 0, walker = nil,
		hits = 0, sweets = 0, rollAt = 0, alone = crew < 2, far = 0,
		kit = {}, quiet = {}, shot = nil,
	}
	local function free(): Point
		return DepthMap.take(sites) or sites.spots[s.random:NextInteger(1, #sites.spots)]
	end
	local function aboard(kind: string, number: number) -- in the capsule, one behind the other on the right side
		local at = { x = -4.4, z = Rules.Aboard + (number - 1) * 2.6 }
		add(s, kind, at, 0.5).home = at
	end
	local function scatter(kind: string, hold: number)
		for _ = 1, s.need do
			add(s, kind, free(), hold)
		end
	end
	if id == "Feed" then
		add(s, "Mouth", s.home, 0.6, "Snack")
		scatter("Snack", 0.3)
	elseif id == "Collect" then
		scatter("Copy", 0.3)
	elseif id == "Assemble" then
		local best, close = 1, math.huge -- not far from the capsule, because everything has to come here
		for i, spot in sites.free do
			if spot.walk < close then
				best, close = i, spot.walk
			end
		end
		add(s, "Bench", table.remove(sites.free, best) :: any, 0.8, "Box")
		scatter("Box", 0.5)
	elseif id == "Deliver" then
		for i = 1, s.need do
			aboard("Parcel", i)
			add(s, "Desk", if i == 1 then s.home else free(), 1.5, "Parcel")
		end
	elseif id == "Guard" then
		add(s, "Post", s.home, 0).on = false
	elseif id == "Wake" then
		scatter("Clock", 1.5 + 0.5 * (tough and tough.more or 0))
	elseif id == "Swap" then
		aboard("Stand", 1)
		add(s, "Swap", s.home, 1.5, "Copy")
	elseif id == "Find" then
		scatter("Look", 1)
		s.real = s.random:NextInteger(1, s.need)
	elseif id == "Pinata" then
		add(s, "Pinata", s.home, 0.35)
		s.sweets = 5 + crew + math.min(4, (depth - 1) // 3)
	elseif id == "Rainbow" then
		add(s, "End", s.home, 0.6)
		add(s, "End", s.home, 0.6)
		ends(s)
	elseif id == "Escort" then
		add(s, "Walker", s.home, 0.4)
		s.walker = { x = s.home.x, z = s.home.z, yaw = 0, speed = 0, mode = "Wait", leader = nil, path = {}, planAt = 0, since = 0, until_ = 0, calm = 0 }
	end
	return s
end

function Rules.holds(s: State, who: any): number
	return if s.bag[who] then #s.bag[who] else 0
end

-- How many things for the task fit into somebody's arms.
function Rules.room(s: State, who: any): number
	local tool = s.kit[who] and Tools.row(s.kit[who], true)
	return (s.row.room or 1) + (if tool and tool.room and not s.row.big then tool.room else 0)
end

-- How long somebody has to hold E there.
function Rules.hold(s: State, who: any, post: Post): number
	local tool = s.kit[who] and Tools.row(s.kit[who], true)
	return post.hold * (if tool and tool.quick and tool.on == post.kind and not post.needs then tool.quick else 1)
end

-- What somebody can do at a post right now. Nil: nothing.
function Rules.can(s: State, who: any, post: Post): boolean
	if s.stage ~= "Work" or not post or not post.on or post.done or post.by ~= nil then
		return false
	end
	local count = Rules.holds(s, who)
	if post.kind == "Sweet" or post.kind == "End" then
		return true
	elseif post.needs then
		return count > 0
	elseif s.row.bag and post.kind ~= "Bench" then
		return count < Rules.room(s, who)
	end
	return count == 0
end

-- Somebody held E at a post for long enough. False when nothing came of it.
function Rules.use(s: State, who: any, number: number, world: World): boolean
	local post = s.posts[number]
	if not Rules.can(s, who, post) then
		return false
	end
	local kind = post.kind
	if kind == "Snack" or kind == "Copy" or kind == "Box" or kind == "Parcel" or kind == "Stand" then
		post.on, post.by = false, who
		s.bag[who] = s.bag[who] or {}
		table.insert(s.bag[who], post)
		if kind == "Copy" then
			noise(s, post, 30)
		end
		return true
	elseif kind == "Swap" then
		for _, hunter in world.hunters do
			if away(hunter, post) < math.min(34, Rules.Watch + s.depth) and world.sees(hunter, post) then
				tell(s, "Watched", who)
				return false
			end
		end
		s.bag[who][1].done, s.bag[who][1].by = true, nil
		s.have, s.alarmAt = 1, world.now + 10
		finish(s, post)
		return true
	elseif post.needs then -- a mouth, a bench or a desk takes what you bring
		local bag = s.bag[who]
		local count = if kind == "Desk" then 1 else #bag
		for _ = 1, count do
			local item = table.remove(bag) :: Post
			item.done, item.by = true, nil
		end
		if #bag == 0 then
			s.bag[who] = nil
		end
		s.have += count
		if kind == "Bench" then
			noise(s, post, 45)
			if s.have >= s.need then
				post.needs, post.hold = nil, 3
			end
		elseif kind == "Desk" then
			post.on, post.done = false, true
		end
		if s.have >= s.need and kind ~= "Bench" then
			finish(s, post)
		else
			tell(s, "TaskStep", nil, `{s.have}/{s.need}`)
		end
		return true
	elseif kind == "Bench" then
		noise(s, post, 110)
		finish(s, post)
		return true
	elseif kind == "Clock" then
		post.on, post.done = false, true
		s.have += 1
		noise(s, post, 95)
		if s.have >= s.need then
			finish(s, s.home)
		else
			tell(s, "TaskStep", nil, `{s.have}/{s.need}`)
		end
		return true
	elseif kind == "Look" then
		local real = s.posts[s.real]
		if number == s.real then
			s.have = s.need
			finish(s, real)
			return true
		end
		post.on, post.done = false, true
		s.have += 1
		noise(s, post, 75)
		tell(s, "Cardboard", nil, math.max(1, math.round(away(post, real) / 3)))
		return true
	elseif kind == "Pinata" then
		s.hits = math.min(s.need, s.hits + (if s.kit[who] == "Stick" then 2 else 1))
		s.have = s.hits
		if s.hits >= s.need then
			burst(s, post, world.now)
		else
			noise(s, post, 55)
		end
		return true
	elseif kind == "Sweet" then
		if world.now < s.rollAt - 0.01 and world.now > 0 then
			return false
		end
		sweet(s, post)
		return true
	elseif kind == "End" then
		post.lit, post.holder = world.now + lasts(s, who), who
		shine(s, world.now)
		return true
	elseif kind == "Walker" and s.walker then
		local walker = s.walker
		walker.mode, walker.leader, walker.since, walker.planAt, walker.path = "Follow", who, world.now, 0, {}
		post.on = false
		table.insert(s.out, { kind = "Say", reason = "Visit" })
		return true
	end
	return false
end

-- A picture of the living thing. mode: its mood, from its brain. Tells the photographer what was wrong with a bad one.
function Rules.photo(s: State, who: any, from: Person, thing: { x: number, z: number, mode: string }, world: World): boolean
	if s.id ~= "Photo" or s.stage ~= "Work" or world.now < s.nextAt or from.aboard or away(from, thing) > Rules.Lens then
		return false
	end
	s.nextAt, s.shot = world.now + 1.5, "Good"
	if not world.sees(from, thing) then
		s.shot = "NoView"
		tell(s, "NoView", who)
		return false
	end
	noise(s, from, 40) -- the flash
	if SCARED[thing.mode] then
		s.shot = "Blurred"
		tell(s, "Blurred", who)
		return false
	end
	for _, pose in s.poses do
		if pose.mode == thing.mode and away(pose, thing) < Rules.Apart then
			s.shot = "SamePose"
			tell(s, "SamePose", who)
			return false
		end
	end
	table.insert(s.poses, { mode = thing.mode, x = thing.x, z = thing.z })
	s.have += 1
	if s.have >= s.need then
		finish(s, thing)
	else
		tell(s, "TaskStep", nil, `{s.have}/{s.need}`)
	end
	return true
end

-- Puts everything somebody carries for the task down at this place. True when there was anything.
function Rules.drop(s: State, who: any, x: number, z: number): boolean
	local bag = s.bag[who]
	if not bag then
		return false
	end
	s.bag[who] = nil
	for i, post in bag do
		local at = if post.home and z < 2 then post.home else land(s.sites, x + (i - 1) * 3, math.max(z, 2))
		post.on, post.by, post.x, post.z, post.left = true, nil, at.x, at.z, nil
	end
	return true
end

-- What the capsule keeps is there again once it was left lying for a while.
local function returns(s: State, now: number, people: { Person })
	for _, post in s.posts do
		local home = post.home
		if not home or post.by ~= nil or post.done or post.z < 0 then
			continue
		end
		local close = post.left == nil
		for _, person in people do
			close = close or away(person, post) < Rules.Near
		end
		if close then
			post.left = now
		elseif now - (post.left :: number) >= Tools.Back then
			post.x, post.z, post.left = home.x, home.z, nil
			tell(s, "CopyBack")
		end
	end
end

-- The whistle: it comes back to whoever blows it. True when it heard and comes.
function Rules.whistle(s: State, who: any, from: Point, now: number): boolean
	local walker = s.walker
	if not walker or s.stage ~= "Work" then
		return false
	end
	noise(s, from, Tools.WhistleNoise)
	local gap = away(from, walker)
	if gap > Tools.List.Whistle.reach or walker.mode == "Panic" then
		tell(s, if walker.mode == "Panic" then "WhistlePanic" else "WhistleFar", who)
		return false
	end
	walker.mode, walker.leader, walker.since, walker.planAt, walker.path = "Follow", who, now, 0, {}
	walker.called = now + gap / Rules.Walk * 1.6 + 3 -- time to catch up with whoever is further away than it usually follows
	s.posts[1].on = false
	table.insert(s.out, { kind = "Say", reason = "Visit" })
	return true
end

-- The detector: how near the real one is, 0 to 1.
function Rules.signal(s: State, from: Point): number
	local real = s.posts[s.real]
	return if s.id == "Find" and s.stage == "Work" and real then Tools.signal(away(from, real)) else 0
end

local function hop(s: State, post: Post, from: Person, now: number)
	local best, score = nil, math.huge
	for i, spot in s.sites.free do
		local gap = away(spot, post)
		local value = math.abs(gap - 26) + (if away(spot, from) < 14 then 60 else 0)
		if value < score then
			best, score = i, value
		end
	end
	post.hops, post.hopAt = post.hops + 1, now + 4
	if best and score < 60 then
		local spot = table.remove(s.sites.free, best) :: any
		table.insert(s.sites.free, { x = post.x, z = post.z, room = spot.room, walk = spot.walk })
		noise(s, post, 35)
		post.x, post.z = spot.x, spot.z
		tell(s, "HoppedOff", from.id)
	end
end

local function walk(walker: Walker, pace: number, dt: number)
	local left = pace * dt
	walker.speed = 0
	while left > 0 and walker.path[1] do
		local to = walker.path[1]
		local dx, dz = Grid.between(walker, to)
		if dx * dx + dz * dz > 0.0025 then
			walker.yaw, walker.speed = math.atan2(dx, dz), pace
		end
		left = Grid.step(walker, to, left)
		if left > 0 then
			table.remove(walker.path, 1)
		end
	end
end

local function escort(s: State, walker: Walker, dt: number, now: number, people: { Person }, hunters: { Point })
	local post, leader = s.posts[1], nil :: Person?
	for _, person in people do
		if person.id == walker.leader then
			leader = person
		end
	end
	local function wait(reason: string?)
		walker.mode, walker.path, walker.speed, post.on = "Wait", {}, 0, true
		if reason then
			tell(s, reason, nil)
		end
		walker.leader = nil
	end
	if walker.mode == "Panic" then
		walk(walker, Rules.Flee, dt)
		if now >= walker.until_ or not walker.path[1] then
			walker.calm = now + 12
			wait("ItHides")
		end
	elseif walker.mode == "Follow" then
		local dx, dz = 0, 0
		if leader then
			dx, dz = Grid.between(walker, leader) -- at the other end of the stairs is close
		end
		if not leader or (math.sqrt(dx * dx + dz * dz) > Rules.Lost and now >= (walker.called or 0)) then
			wait("ItLostYou")
		elseif away(walker, { x = 0, z = 0 }) < 6 then
			walker.speed, s.have = 0, 1
			finish(s, walker)
		else
			local scare: Point? = nil
			for _, hunter in hunters do
				if away(hunter, walker) < Rules.Fear and now >= walker.calm then
					scare = hunter
				end
			end
			if scare then
				local best, score = nil, -math.huge
				for _, spot in s.sites.spots do
					local gap = away(spot, walker)
					local value = away(spot, scare) - math.abs(gap - 30)
					if value > score then
						best, score = spot, value
					end
				end
				walker.mode, walker.until_, walker.path = "Panic", now + 2.6, if best then Grid.path(s.sites.floor, walker, best) or {} else {}
				noise(s, walker, 80)
				table.insert(s.out, { kind = "Say", reason = "Gasp" })
			elseif now - walker.since > math.max(16, 32 - s.depth * 1.5) and away(walker, { x = 0, z = 0 }) > 34 then
				wait("ItWandered")
			else
				local goal = if leader.aboard then { x = 0, z = 0 } else leader
				if now >= walker.planAt then
					walker.planAt = now + 0.5
					walker.path = if away(goal, walker) > 6 or leader.aboard then Grid.path(s.sites.floor, walker, goal) or {} else {}
				end
				walk(walker, Rules.Walk, dt)
			end
		end
	end
	post.x, post.z = walker.x, walker.z
end

-- Several times a second. thing: where it really is, for tasks in which it walks around by itself.
function Rules.step(s: State, dt: number, now: number, people: { Person }, hunters: { Point }, thing: Point?)
	if s.alarmAt and now >= s.alarmAt then
		s.alarmAt = nil
		noise(s, s.home, 140)
		tell(s, "TheyNoticed")
	end
	if s.stage ~= "Work" then
		return
	end
	if s.id == "Swap" or s.id == "Deliver" then
		returns(s, now, people)
	end
	if s.id == "Pinata" and s.hits >= 1 and now >= s.rollAt then
		for _, post in s.posts do
			if s.stage == "Work" and post.kind == "Sweet" and not post.done then
				for _, person in people do
					if not person.aboard and away(person, post) < Rules.Reach then
						sweet(s, post)
						break
					end
				end
			end
		end
	elseif s.id == "Rainbow" then
		s.alone = #people < 2
		for _, post in s.posts do
			if post.lit and post.lit <= now then
				post.lit, post.holder = nil, nil
			end
			for _, person in if post.lit then people else {} do
				if away(person, post) < Rules.Stand then -- it stays lit while somebody stands there
					post.lit = now + lasts(s, person.id)
					break
				end
			end
		end
		shine(s, now)
	elseif s.id == "Photo" and thing and now >= s.seenAt then
		s.seen, s.seenAt = { x = thing.x, z = thing.z }, now + 8
	elseif s.id == "Escort" and s.walker then
		escort(s, s.walker, dt, now, people, hunters)
	elseif s.id == "Guard" then
		local close, danger, far = false, false, true
		for _, person in people do
			close = close or (not person.aboard and away(person, s.home) < Rules.Close)
		end
		for _, hunter in hunters do
			local gap = away(hunter, s.home)
			danger, far = danger or gap < Rules.Shy, far and gap > 30
		end
		s.mood = if danger then "Scared" elseif close then "Work" else "Alone"
		if s.mood == "Work" then
			s.time += dt
			s.have = math.min(s.need, math.floor(s.time))
			if far and now >= s.humAt then
				s.humAt = now + 11
				noise(s, s.home, 80)
			end
			if s.time >= s.need then
				finish(s, s.home)
			end
		end
	elseif s.id == "Collect" then
		for _, person in people do
			local bag = s.bag[person.id]
			if person.aboard and bag then
				for _, post in bag do
					post.done, post.by = true, nil
				end
				s.bag[person.id] = nil
				s.have += #bag
				if s.have >= s.need then
					finish(s, { x = 0, z = 0 })
					return
				end
				tell(s, "TaskStep", nil, `{s.have}/{s.need}`)
			elseif person.speed > Rules.Sneak and not person.aboard then
				for _, post in s.posts do
					if post.on and post.hops < 2 and now >= post.hopAt and away(person, post) < Rules.Startle then
						hop(s, post, person, now)
					end
				end
			end
		end
	elseif s.id == "Feed" or s.id == "Deliver" then
		if now >= s.humAt then
			s.humAt = now + 8
			for _, person in people do
				if s.bag[person.id] and not person.aboard and not s.quiet[person.id] then
					noise(s, person, if s.id == "Feed" then Rules.Smell else Rules.Hum)
				end
			end
			if s.id == "Feed" and s.random:NextNumber() < 0.5 then
				table.insert(s.out, { kind = "Say", reason = "Idle" })
			end
		end
	end
end

-- Where somebody should go next: what the markers show. label: a key of Objectives.Labels. post: what to use there.
function Rules.goals(s: State, who: any): { { x: number, z: number, label: string, post: number? } }
	local list = {}
	if s.stage ~= "Work" then
		return list
	elseif s.id == "Photo" then
		return { { x = s.seen.x, z = s.seen.z, label = "Model", post = nil } }
	elseif s.id == "Guard" then
		return { { x = s.home.x, z = s.home.z, label = "Post", post = nil } }
	end
	for _, post in s.posts do
		if Rules.can(s, who, post) and (post.kind ~= "End" or not post.lit or (not s.alone and post.holder == who)) then
			table.insert(list, { x = post.x, z = post.z, label = if post.kind == "Swap" then "Look" else post.kind, post = post.id })
		end
	end
	if (s.id == "Collect" and Rules.holds(s, who) > 0) or (s.walker and s.walker.mode == "Follow" and s.walker.leader == who) then
		table.insert(list, { x = 0, z = 0, label = "Home", post = nil })
	end
	return list
end

-- The shortest clock that is fair for a way of this many seconds.
function Rules.clock(route: number, fair: number): number
	return math.ceil(route * fair) + 20
end

-- How many seconds one person needs for all of it at a walk, there and back, when nothing goes wrong.
function Rules.measure(id: string, sites: any, home: Point, crew: number, depth: number, seed: number, tough: any?): number
	local s = Rules.new(id, sites, home, crew, depth, seed, tough)
	local floor, me = sites.floor, "Solo"
	local function gap(a: Point, b: Point): number
		a, b = if a.z < 0 then { x = 0, z = 0 } else a, if b.z < 0 then { x = 0, z = 0 } else b -- the capsule is behind the threshold
		local goal = Grid.nearest(floor, b.x, b.z)
		return if goal then Grid.search(floor, a, math.huge, b).cost[goal] or 0 else 0
	end
	local at: Point = { x = 0, z = 0 }
	local out = gap(at, s.home)
	if id == "Catch" then
		return 0 -- the map's own clock is made for this
	elseif id == "Photo" then
		return math.ceil(2 * out / 16 + s.need * 18) -- it changes its pose every nine seconds, and one in four is a blur
	elseif id == "Escort" then
		local slow = out / Rules.Walk
		return math.ceil(out / 16 + slow * 1.15 + (slow // math.max(16, 32 - depth * 1.5) + 2) * 5)
	elseif id == "Guard" then
		return math.ceil(2 * out / 16 + s.need * 1.4)
	elseif id == "Rainbow" then -- to one end, across to the other, home, and one failed try
		local a, b = s.posts[1], s.posts[2]
		return math.ceil((gap(at, a) + 3 * s.far + gap(b, at)) / 14 * s.need + 25)
	end
	local seconds = 0
	local world: World = { now = 0, hunters = {}, sees = function()
		return false
	end }
	for _ = 1, 90 do
		if s.stage ~= "Work" then
			break
		end
		local goal, near = nil, math.huge
		for _, one in Rules.goals(s, me) do
			local far = away(one, at)
			if one.label == "Home" and Rules.holds(s, me) < math.min(s.row.room or 1, s.need - s.have) then
				far += 1000 -- only with full arms
			end
			if far < near then
				goal, near = one, far
			end
		end
		if not goal then
			break
		end
		seconds += gap(at, goal) / (if s.row.big and Rules.holds(s, me) > 0 then 12 else 16)
		at = { x = goal.x, z = goal.z }
		if goal.post then
			seconds += s.posts[goal.post].hold + (if id == "Collect" then 1.5 else 0.5)
			for _, post in s.posts do -- in the worst case the real one is the last
				if id == "Find" and goal.post == s.real and post.on and post.id ~= s.real then
					s.real = post.id
				end
			end
			Rules.use(s, me, goal.post, world)
		else
			Rules.step(s, 0, 0, { { id = me, x = 0, z = -4, speed = 0, aboard = true } }, {})
		end
	end
	return math.ceil(seconds + gap(at, { x = 0, z = 0 }) / (if s.stage == "Carry" then 12 else 16))
end

return Rules
