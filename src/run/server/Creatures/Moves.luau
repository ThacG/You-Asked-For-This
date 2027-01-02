--!strict
-- The attacks that only one monster has. Hunter owns the common ones and hands over its tools. Everything here follows the same rules:
-- the place is marked the moment it is chosen, it never changes afterwards, and nothing lands at the capsule.
-- A strike with lasts travels from its start to its end, see Giant.hits.
local Brain = require(script.Parent.Brain)
local Grid = require(script.Parent.Grid)
local Kinds = require(script.Parent.Kinds)
local Tease = require(script.Parent.Tease)

type Mind = Brain.Mind
type World = Brain.World
type Play = (Mind, World, any, number) -> ()

return function(tools: any): { [string]: Play }
	local steer, creep, safe, muzzle, rest = tools.steer, tools.creep, tools.safe, tools.muzzle, tools.rest
	local moves: { [string]: Play } = {}

	local function ahead(mind: Mind, prey: any, seconds: number): Grid.Point -- where they will be
		if not prey then
			return { x = mind.x + math.sin(mind.yaw) * 12, z = mind.z + math.cos(mind.yaw) * 12 }
		end
		return { x = prey.x + mind.vx * seconds, z = prey.z + mind.vz * seconds }
	end
	local function face(mind: Mind, to: Grid.Point)
		mind.face = math.atan2(to.x - mind.x, to.z - mind.z)
	end
	local function strike(mind: Mind, one: any)
		table.insert(mind.strikes, one)
	end
	local function zone(mind: Mind, kind: string, at: Grid.Point, wait: number)
		local attack = mind.kind.attack
		if safe(at, attack.jaw) then
			strike(mind, { kind = kind, x = at.x, z = at.z, radius = attack.jaw, wait = wait, why = attack.why, fromX = mind.x, fromZ = mind.z })
		end
	end
	local function done(mind: Mind, world: World)
		mind.attackAt = world.now + mind.kind.attack.rest
		rest(mind, world, mind.kind.attack.rest * 0.4)
	end

	-- Skeleton: its spare arm flies out, and then it flies back.
	function moves.Boomerang(mind, world, prey, dt)
		local attack, since = mind.kind.attack, world.now - mind.since
		if not mind.locked then
			mind.locked = muzzle(mind, world, ahead(mind, prey, attack.warn), attack.reach + 8)
			local time = Brain.away(mind, mind.locked) / 34
			strike(mind, { kind = "Bone", x = mind.x, z = mind.z, toX = mind.locked.x, toZ = mind.locked.z, radius = attack.jaw, wait = attack.warn, lasts = time, why = attack.why })
			strike(mind, { kind = "Bone", x = mind.locked.x, z = mind.locked.z, toX = mind.x, toZ = mind.z, radius = attack.jaw, wait = attack.warn + time + 0.3, lasts = time, why = attack.why })
			mind.back = attack.warn + time * 2 + 0.3
		end
		steer(mind, mind.locked, 9 * dt)
		if since >= mind.back then -- and it catches it
			done(mind, world)
		end
	end

	-- Vampire: a cloud of bats along a lane, over everything that is not taller than they fly. It is itself again at the other end.
	function moves.Dash(mind, world, prey, dt)
		local attack, since = mind.kind.attack, world.now - mind.since
		if mind.mode == "Windup" then
			if not mind.locked then
				local to = muzzle(mind, world, ahead(mind, prey, attack.warn), attack.reach + 12)
				local id = Grid.nearest(world.floor, to.x, to.z)
				mind.locked, mind.from = if id and not Grid.open(world.floor, to.x, to.z) then Grid.at(world.floor, id) else to, { x = mind.x, z = mind.z }
				mind.time = math.max(0.3, Brain.away(mind, mind.locked) / 36)
				strike(mind, { kind = "Bats", x = mind.x, z = mind.z, toX = mind.locked.x, toZ = mind.locked.z, radius = attack.jaw, wait = attack.warn, lasts = mind.time, why = attack.why })
			end
			steer(mind, mind.locked, 9 * dt)
			if since >= attack.warn then
				Brain.become(mind, world.now, "Air")
				Brain.say(mind, "Land", 40, world)
			end
			return
		end
		local part = math.clamp(since / mind.time, 0, 1)
		mind.x, mind.z = mind.from.x + (mind.locked.x - mind.from.x) * part, mind.from.z + (mind.locked.z - mind.from.z) * part
		if part >= 1 then
			done(mind, world)
		end
	end

	-- Alien: the light of its saucer follows you. When it stops, get out of it.
	function moves.Abduct(mind, world, prey, dt)
		local attack, since = mind.kind.attack, world.now - mind.since
		if not mind.aim then
			mind.aim = { x = mind.x + (ahead(mind, prey, 0).x - mind.x) * 0.4, z = mind.z + (ahead(mind, prey, 0).z - mind.z) * 0.4 }
		end
		local aim = mind.aim
		if not mind.locked then
			if prey then
				local far = Brain.away(aim, prey)
				local step = math.min(far, (20 + Brain.deep(world.depth)) * dt)
				if far > 0.05 then
					local x, z = aim.x + (prey.x - aim.x) / far * step, aim.z + (prey.z - aim.z) / far * step
					if safe({ x = x, z = z }, attack.jaw) then
						aim.x, aim.z = x, z
					end
				end
			end
			steer(mind, aim, 9 * dt)
			if since >= attack.warn - 0.75 then
				mind.locked = { x = aim.x, z = aim.z }
				zone(mind, "Abduct", mind.locked, 0.75)
			end
		elseif since >= attack.warn + 0.5 then
			mind.aim = nil
			done(mind, world)
		end
	end

	-- Werewolf: three claws in a row, each a step further.
	function moves.Flurry(mind, world, prey, dt)
		local attack, since = mind.kind.attack, world.now - mind.since
		if prey then
			steer(mind, prey, 5 * dt)
			if Brain.away(mind, prey) > 2.5 then
				creep(mind, world, attack.step or 0, dt)
			end
		end
		mind.claws = mind.claws or 0
		if since >= attack.warn + mind.claws * 0.42 then
			mind.claws += 1
			for _, person in world.people do
				local gap = Brain.away(mind, person)
				local front = gap < 1.5 or ((person.x - mind.x) * math.sin(mind.yaw) + (person.z - mind.z) * math.cos(mind.yaw)) / gap > 0.45
				if gap <= attack.jaw and front and Grid.sees(world.floor, mind, person) then
					table.insert(mind.events, { "Hit", person.id, attack.why } :: any)
					mind.hit = true
				end
			end
			if mind.claws >= 3 then
				mind.claws = 0
				rest(mind, world, attack.rest)
			end
		end
	end

	-- Mummy: a bandage shoots out in a line. Whoever it catches is pulled over.
	function moves.Lasso(mind, world, prey, dt)
		local attack, since = mind.kind.attack, world.now - mind.since
		if not mind.locked then
			mind.locked = muzzle(mind, world, ahead(mind, prey, attack.warn * 0.7), attack.reach + 4)
			strike(mind, { kind = "Wrap", x = mind.x, z = mind.z, toX = mind.locked.x, toZ = mind.locked.z, radius = attack.jaw, wait = attack.warn, why = attack.why })
		end
		steer(mind, mind.locked, 9 * dt)
		if since >= attack.warn + 0.4 then
			done(mind, world)
		end
	end

	-- Witch: one flask where you are, one where you are going.
	function moves.Brew(mind, world, prey, dt)
		local attack, since = mind.kind.attack, world.now - mind.since
		if not mind.locked then
			local now, soon = ahead(mind, prey, 0), ahead(mind, prey, attack.warn + 0.35)
			mind.locked = soon
			zone(mind, "Brew", now, attack.warn)
			if Brain.away(now, soon) > 4 and Grid.sees(world.floor, now, soon) then
				zone(mind, "Brew", soon, attack.warn + 0.35)
			end
		end
		steer(mind, mind.locked, 9 * dt)
		if since >= attack.warn then
			done(mind, world)
		end
	end

	-- Pirate: three cannonballs that walk towards you and past you.
	function moves.Volley(mind, world, prey, dt)
		local attack, since = mind.kind.attack, world.now - mind.since
		if not mind.locked then
			local at = ahead(mind, prey, attack.warn * 0.5)
			local far = math.max(Brain.away(mind, at), 1)
			local dx, dz = (at.x - mind.x) / far, (at.z - mind.z) / far
			mind.locked = at
			for i = -1, 1 do
				if far + i * 11 > 6 then -- with just enough room in between for somebody who keeps calm
					zone(mind, "Ball", { x = at.x + dx * i * 11, z = at.z + dz * i * 11 }, attack.warn + (i + 1) * 0.4)
				end
			end
		end
		steer(mind, mind.locked, 9 * dt)
		if since >= attack.warn + 0.8 then
			done(mind, world)
		end
	end

	-- Ninja: a fan of stars from far away, and next time smoke. Then it stands behind you.
	function moves.Sly(mind, world, prey, dt)
		local attack, since = mind.kind.attack, world.now - mind.since
		if mind.mode == "Smoke" then
			if since >= attack.warn then
				mind.x, mind.z = mind.locked.x, mind.locked.z
				if prey then
					mind.yaw = math.atan2(prey.x - mind.x, prey.z - mind.z)
				end
				mind.sly = nil
				Brain.say(mind, "Land", 45, world)
				mind.attackAt = world.now + attack.rest * 1.6
				rest(mind, world, attack.rest)
			end
			return
		end
		if mind.sly == nil then
			mind.turns = (mind.turns or 0) + 1
			local at = ahead(mind, prey, attack.warn * 0.8)
			local id = Grid.nearest(world.floor, at.x, at.z)
			local spot = if id then Grid.at(world.floor, id) else nil
			mind.sly = mind.turns % 2 == 0 and spot ~= nil and safe(spot, attack.jaw)
			mind.locked = if mind.sly then spot else at
		end
		steer(mind, mind.locked, 12 * dt)
		if mind.sly then
			if since >= 0.3 then -- a little pellet on the floor, and it is gone
				zone(mind, "Ambush", mind.locked, attack.warn)
				Brain.become(mind, world.now, "Smoke")
			end
		elseif not mind.thrown then
			mind.thrown = true
			local far = Brain.away(mind, mind.locked)
			local way = math.atan2(mind.locked.x - mind.x, mind.locked.z - mind.z)
			for i = -1, 1 do
				local turn = way + i * 0.24
				local to = muzzle(mind, world, { x = mind.x + math.sin(turn) * far, z = mind.z + math.cos(turn) * far }, attack.reach + 10)
				strike(mind, { kind = "Star", x = mind.x, z = mind.z, toX = to.x, toZ = to.z, radius = 1.5, wait = 0.65, lasts = math.max(0.1, Brain.away(mind, to) / 46), why = "Starred" })
			end
		elseif since >= 0.9 then
			mind.thrown, mind.sly = nil, nil
			done(mind, world)
		end
	end

	-- Dragon: a lane of fire that sets furniture alight, and that spreads. See CurseService.
	function moves.Breath(mind, world, prey, dt)
		local attack, since = mind.kind.attack, world.now - mind.since
		if not mind.locked then
			mind.locked = muzzle(mind, world, ahead(mind, prey, attack.warn * 0.6), attack.reach + 4)
			mind.time = Brain.away(mind, mind.locked) / 44
			strike(mind, { kind = "Breath", x = mind.x, z = mind.z, toX = mind.locked.x, toZ = mind.locked.z, radius = attack.jaw, wait = attack.warn, lasts = mind.time, why = attack.why })
		end
		steer(mind, mind.locked, 5 * dt)
		if since >= attack.warn + mind.time + 0.25 then
			done(mind, world)
		end
	end

	-- Bear: both paws on the floor, and a wave runs outwards. Jump over it, or be far away.
	function moves.Quake(mind, world, prey, dt)
		local attack, since = mind.kind.attack, world.now - mind.since
		if not mind.thrown then
			mind.thrown = true
			if safe(mind, attack.jaw) then
				strike(mind, { kind = "Ring", x = mind.x, z = mind.z, radius = attack.jaw, wait = attack.warn, lasts = attack.jaw / 24, why = attack.why })
			end
		end
		if prey and since < attack.warn * 0.6 then
			steer(mind, prey, 4 * dt)
		end
		if since >= attack.warn + 0.3 then
			done(mind, world)
		end
	end

	-- Gorilla: the nearest piece of furniture, whatever it is. It is gone from where it stood, and it breaks where it lands.
	function moves.Hurl(mind, world, prey, dt)
		local attack, since = mind.kind.attack, world.now - mind.since
		if not mind.locked then
			local at = ahead(mind, prey, attack.warn * 0.7)
			mind.locked = at
			if safe(at, attack.jaw) then
				local from = if world.grab then world.grab(mind, at, attack.warn) else nil
				local start = from or mind
				strike(mind, { kind = "Hurl", x = at.x, z = at.z, radius = attack.jaw, wait = attack.warn + attack.air, why = attack.why, fromX = start.x, fromZ = start.z, thing = from ~= nil })
			end
		end
		steer(mind, mind.locked, 8 * dt)
		if since >= attack.warn + 0.3 then
			done(mind, world)
		end
	end

	-- Snake: its head shoots forward, mouth first. See CurseService for the inside.
	function moves.Gulp(mind, world, prey, dt)
		local attack, since = mind.kind.attack, world.now - mind.since
		if not mind.locked then
			mind.locked = muzzle(mind, world, ahead(mind, prey, attack.warn * 0.75), attack.reach + 2)
			strike(mind, { kind = "Gulp", x = mind.x, z = mind.z, toX = mind.locked.x, toZ = mind.locked.z, radius = attack.jaw, wait = attack.warn, why = attack.why })
		end
		steer(mind, mind.locked, 10 * dt)
		if since >= attack.warn + 0.35 then
			done(mind, world)
		end
	end

	-- Doppelganger: it jumps to where you are going, and its reflection to where you came from. Only a step to the side helps.
	function moves.Mirror(mind, world, prey, _)
		local attack, since = mind.kind.attack, world.now - mind.since
		local air = attack.air :: number
		if mind.mode == "Windup" then
			if not mind.locked then
				local on, dx, dz = ahead(mind, prey, 0), mind.vx, mind.vz
				local pace = math.sqrt(dx * dx + dz * dz)
				if not prey or pace < 4 then -- whoever stands still is between the two of them
					dx, dz = on.x - mind.x, on.z - mind.z
					pace = math.max(0.1, math.sqrt(dx * dx + dz * dz))
				end
				local wide = attack.jaw * 0.8 + math.min(pace, 22) * (attack.warn + air) * 0.25
				local function spot(way: number): Grid.Point
					local to = { x = on.x + dx / pace * wide * way, z = on.z + dz / pace * wide * way }
					local id = if Grid.open(world.floor, to.x, to.z) then nil else Grid.nearest(world.floor, to.x, to.z)
					return if id then Grid.at(world.floor, id) else to
				end
				mind.from, mind.locked = { x = mind.x, z = mind.z }, spot(1)
				zone(mind, "Pounce", mind.locked, attack.warn + air)
				zone(mind, "Pounce", spot(-1), attack.warn + air)
				face(mind, mind.locked)
			end
			steer(mind, mind.locked, 0.4)
			if since >= attack.warn then
				Brain.become(mind, world.now, "Air")
			end
			return
		end
		local part = math.clamp(since / air, 0, 1)
		mind.x, mind.z = mind.from.x + (mind.locked.x - mind.from.x) * part, mind.from.z + (mind.locked.z - mind.from.z) * part
		mind.high = math.sin(part * math.pi) * 5
		if part >= 1 then
			mind.high = 0
			Brain.say(mind, "Land", 45, world)
			done(mind, world)
		end
	end

	-- Bees: all of them at once, and only at what moves.
	function moves.Swarm(mind, world, prey, dt)
		local attack, since = mind.kind.attack, world.now - mind.since
		if prey then
			steer(mind, prey, 12 * dt)
			if prey.speed >= Kinds.Still and Brain.away(mind, prey) > 1.5 then
				creep(mind, world, attack.step or 0, dt)
			end
		end
		if since >= attack.warn then
			for _, person in world.people do
				if person.speed >= Kinds.Still and Brain.away(mind, person) <= attack.jaw and Grid.sees(world.floor, mind, person) then
					table.insert(mind.events, { "Hit", person.id, attack.why } :: any)
				end
			end
			done(mind, world)
		end
	end

	-- Wizard: one slow ball that turns after you. Furniture stops it, and so does he.
	function moves.Orb(mind, world, prey, dt)
		local attack, since, orb = mind.kind.attack, world.now - mind.since, Kinds.Orb
		if not mind.orb then
			if prey then
				steer(mind, prey, 7 * dt)
			end
			if since >= attack.warn then
				mind.orb = { x = mind.x + math.sin(mind.yaw) * 3, z = mind.z + math.cos(mind.yaw) * 3, yaw = mind.yaw, at = world.now }
			end
			return
		end
		local ball = mind.orb
		steer(mind, ball, 6 * dt)
		if prey then
			local gap = (math.atan2(prey.x - ball.x, prey.z - ball.z) - ball.yaw + math.pi) % (math.pi * 2) - math.pi
			ball.yaw += math.clamp(gap, -orb.turn * dt, orb.turn * dt)
		end
		local pace = orb.pace + orb.deeper * Brain.deep(world.depth)
		ball.x += math.sin(ball.yaw) * pace * dt
		ball.z += math.cos(ball.yaw) * pace * dt
		local age, over = world.now - ball.at, false
		if age > 1.4 and Brain.away(ball, mind) < 3.2 then -- careful with that
			Brain.say(mind, "Own", 50, world)
			mind.orb, mind.hit = nil, nil
			mind.attackAt = world.now + orb.daze + 1
			rest(mind, world, orb.daze)
			return
		end
		for _, person in world.people do
			if Brain.away(ball, person) <= attack.jaw then
				table.insert(mind.events, { "Hit", person.id, attack.why } :: any)
				over = true
			end
		end
		if over or not prey or age > orb.lasts or not safe(ball, 1) or not Grid.open(world.floor, ball.x, ball.z) then
			mind.orb = nil
			done(mind, world)
		end
	end

	-- Devil: a ring of fire around you that closes, with one way out.
	function moves.Cage(mind, world, prey, dt)
		local attack, since, cage = mind.kind.attack, world.now - mind.since, Kinds.Cage
		if not mind.locked then
			local at = ahead(mind, prey, 0.25)
			if not Grid.open(world.floor, at.x, at.z) then
				at = ahead(mind, prey, 0)
			end
			local ways = {}
			for i = 0, 15 do -- the way out has to lead somewhere
				local turn = i * math.pi / 8
				local out = { x = at.x + math.sin(turn) * (attack.jaw + cage.room), z = at.z + math.cos(turn) * (attack.jaw + cage.room) }
				if Grid.clear(world.floor, at, out) and Brain.away(out, mind) > 8 then
					table.insert(ways, turn)
				end
			end
			mind.locked = at
			if #ways > 0 and safe(at, attack.jaw) then
				strike(mind, { kind = "Cage", x = at.x, z = at.z, radius = attack.jaw, wait = attack.warn, lasts = cage.closes, gap = ways[mind.random:NextInteger(1, #ways)], half = cage.half, why = attack.why })
			else -- no way out would be no fun
				mind.attackAt = world.now + 1.5
				rest(mind, world, 0.1)
				return
			end
		end
		steer(mind, mind.locked, 8 * dt)
		if since >= attack.warn + cage.closes then
			done(mind, world)
		end
	end

	-- Brainrot: on every beat its huge shoes come down where you are at that moment. Whoever keeps moving is always one beat ahead.
	function moves.Chorus(mind, world, prey, dt)
		local attack, since, song = mind.kind.attack, world.now - mind.since, Kinds.Chorus
		local beats = math.min(song.most, 3 + math.floor(math.max(0, world.depth - 1) / 2))
		mind.stomps = if mind.locked then mind.stomps else 0
		if prey then
			steer(mind, prey, 5 * dt)
		end
		mind.locked = mind.locked or { x = mind.x, z = mind.z }
		if mind.stomps < beats and since >= mind.stomps * song.beat then
			mind.stomps += 1
			zone(mind, "Pounce", ahead(mind, prey, 0), song.falls)
			Brain.say(mind, "Beat", 30, world)
		elseif mind.stomps >= beats and since >= math.max(attack.warn, (beats - 1) * song.beat + song.falls) then
			done(mind, world)
		end
	end

	-- Yeti: a snowball that gets bigger the further it rolls. Whoever it catches is a snowman for a while.
	function moves.Snowball(mind, world, prey, dt)
		local attack, since = mind.kind.attack, world.now - mind.since
		if not mind.locked then
			mind.locked = muzzle(mind, world, ahead(mind, prey, attack.warn + 0.3), attack.reach + 6)
			strike(mind, { kind = "Snowball", x = mind.x, z = mind.z, toX = mind.locked.x, toZ = mind.locked.z, radius = attack.jaw, wait = attack.warn, lasts = Brain.away(mind, mind.locked) / 24, why = attack.why })
		end
		steer(mind, mind.locked, 7 * dt)
		if since >= attack.warn + 0.4 then
			done(mind, world)
		end
	end

	-- Snowman: it winds up into a ball and tumbles over whoever is in front of it. Bigger snow reaches further, and it bursts small.
	function moves.Tumble(mind, world, prey, dt)
		local attack, since = mind.kind.attack, world.now - mind.since
		if prey then
			steer(mind, prey, 6 * dt)
			if Brain.away(mind, prey) > 3 then
				creep(mind, world, attack.step or 0, dt)
			end
		end
		if since >= attack.warn then
			for _, person in world.people do
				if Brain.away(mind, person) <= attack.jaw * (mind.grown or 1) and Grid.sees(world.floor, mind, person) then
					table.insert(mind.events, { "Hit", person.id, attack.why } :: any)
					mind.hit, mind.grown = true, 1
					mind.bored[person.id] = world.now + 6
				end
			end
			done(mind, world)
		end
	end

	-- The big capybara never gets this far. It lies down again if something ever asks it to.
	function moves.Nap(mind, world, _, _)
		done(mind, world)
	end

	-- Tiger: it crouches, wiggles, and one paw comes down on the one it was after. Then the game starts, see Tease.
	function moves.Paw(mind, world, prey, dt)
		local attack, since = mind.kind.attack, world.now - mind.since
		if prey then
			steer(mind, prey, 8 * dt)
			if Brain.away(mind, prey) > 3 then
				creep(mind, world, attack.step or 0, dt)
			end
		end
		if since >= attack.warn then
			for _, person in world.people do
				if not mind.hit and person.id == mind.target and Brain.away(mind, person) <= attack.jaw and Grid.sees(world.floor, mind, person) then
					table.insert(mind.events, { "Hit", person.id, attack.why } :: any)
					mind.hit = true
					Tease.catch(mind, person.id, world.now)
				end
			end
			done(mind, world)
		end
	end

	-- Teacher: a blow on the whistle, a finger, and only the one she was after goes to detention. Nobody is touched.
	function moves.Detention(mind, world, prey, dt)
		local attack, since = mind.kind.attack, world.now - mind.since
		if prey then
			steer(mind, prey, 7 * dt)
			if Brain.away(mind, prey) > 3 then
				creep(mind, world, attack.step or 0, dt)
			end
		end
		if since >= attack.warn then
			for _, person in world.people do
				if person.id == mind.target and Brain.away(mind, person) <= attack.jaw and Grid.sees(world.floor, mind, person) then
					table.insert(mind.events, { "Hit", person.id, attack.why } :: any)
					mind.hit, mind.naughty[person.id] = true, nil
					mind.bored[person.id] = world.now + 8
				end
			end
			done(mind, world)
		end
	end

	-- Scarecrow: both arms flap, and whoever is within them gets a faceful of straw.
	function moves.Flap(mind, world, prey, dt)
		local attack, since = mind.kind.attack, world.now - mind.since
		if prey then
			steer(mind, prey, 6 * dt)
			if Brain.away(mind, prey) > 3 then
				creep(mind, world, attack.step or 0, dt)
			end
		end
		if since >= attack.warn then
			for _, person in world.people do
				if Brain.away(mind, person) <= attack.jaw and Grid.sees(world.floor, mind, person) then
					table.insert(mind.events, { "Hit", person.id, attack.why } :: any)
					mind.hit = true
					mind.bored[person.id] = world.now + 6
				end
			end
			done(mind, world)
		end
	end

	return moves
end
