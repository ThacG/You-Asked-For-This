--!strict
-- Plays every monster of Kinds against careless and against clever people, without parts or players.
-- size: one of Sizes.Order, with few rounds, for the monsters in group only.
-- maps: a generator with plan(), the supermarket and the back office. only: just this monster, so they can be tested side by side.
local LUCK = { Pirate = true, Alien = true, Brainrot = true, Ghost = true } :: { [string]: boolean }

return function(Layout: any, creatures: any, Smash: any, only: string?, part: string?, size: string?, group: { string }?, count: number?): string
	local Brain, Grid, Stimuli = require(creatures.Brain) :: any, require(creatures.Grid) :: any, require(creatures.Stimuli) :: any
	local Giant = require(creatures.Giant) :: any
	local Hunter, Kinds = require(creatures.Hunter) :: any, require(creatures.Kinds) :: any
	local Sizes = require(creatures.Sizes) :: any
	local scale = if size == "Small" then 0.7 elseif size == "Big" then 1.45 else 1
	local rows: { [string]: any } = {}
	for name, row in Kinds.List do
		rows[name] = if scale == 1 then row else Sizes.row(row, scale)
	end
	local function born(name: string, x: number, z: number, seed: number): any
		local mind = Hunter.new(name, x, z, seed)
		if scale ~= 1 then
			mind.kind, mind.push, mind.twist, mind.size = rows[name], mind.push * scale ^ -0.3, mind.twist * scale ^ -0.4, scale
		end
		return mind
	end
	local failed: { string }, checks, notes = {}, 0, {}
	local function check(rule: string, pass: boolean)
		checks += 1
		if not pass then
			table.insert(failed, rule)
		end
	end
	local DT = 1 / 20
	local HUNT = Layout.Hunt or { sight = 1, pace = 1 } -- see Lands
	local BREAKS = { Light = true, Firm = true, Tall = true }
	local walls: { [any]: any } = {}

	local plans: { [number]: any } = {}
	local function shop(seed: number, name: string): any
		local plan = plans[seed] or Layout.plan(seed)
		plans[seed] = plan
		local row = rows[name]
		local floor = Hunter.floor(Layout, if row.climbs then Smash.without(plan, BREAKS) else plan, row.body)
		local legs = walls[plan] or Grid.new(Layout, plan, 2)
		walls[plan] = legs
		local rooms, spots = {}, {}
		for _, room in plan.rooms do
			local id = room.wide and Grid.nearest(floor, room.box.x, room.box.z)
			if id then
				table.insert(rooms, Grid.at(floor, id))
			end
		end
		for _, list in { plan.loot, plan.food, plan.hides } do
			for _, spot in list do
				table.insert(spots, spot)
			end
		end
		local steps = {} -- the same, for somebody who has to walk round the furniture
		for i, room in rooms do
			local id = Grid.nearest(legs, room.x, room.z)
			steps[i] = if id then Grid.at(legs, id) else room
		end
		return { plan = plan, floor = floor, legs = legs, rooms = rooms, steps = steps, spots = spots }
	end

	-- One bot for two minutes. How it reacts is in clever.
	local function play(name: string, seed: number, clever: boolean, depth: number, crew: number?): any
		local row, place = rows[name], shop(seed, name)
		local plan, legs = place.plan, place.legs
		local random = Random.new(seed * 7 + (if clever then 1 else 0))
		local noises = Stimuli.new()
		local me = { id = 1, x = place.steps[2].x, z = place.steps[2].z, speed = 0, crouched = false, lookX = 0, lookZ = 1, high = 0 }
		local world = { floor = place.floor, now = 0, people = { me }, noises = noises, crew = crew or 1, depth = depth, food = plan.food, hides = plan.hides, spots = place.spots, rooms = place.rooms, lures = {}, sight = HUNT.sight }
		local minds = {}
		local count = if row.count then Sizes.count(row.count(crew or 1, depth), size) else 1
		for i = 1, count do
			local at = place.rooms[(seed + i * 3) % #place.rooms + 1]
			for try = 1, 20 do
				if Brain.away(at, { x = 0, z = 0 }) > 60 and Brain.away(at, me) > 50 then
					break
				end
				at = place.rooms[(seed + i * 3 + try) % #place.rooms + 1]
			end
			table.insert(minds, born(name, at.x, at.z, seed + i * 31))
		end
		local result = { hits = 0, attacks = 0, early = math.huge, close = 0, stuck = 0, first = nil :: number?, moved = 0, capsule = math.huge, slowest = 0, freed = 0, wedged = 0, where = "", bodies = 0 }
		local strikes, safeAt, energy, thinkAt = {}, 0, 1, 0
		local pastUntil = 0 -- who gets hit in a dead end runs past it, instead of staying in the corner
		local way, step = {}, 1
		local retreat, nextTurn = {}, 0
		local warned: { [any]: number } = {}
		local function hit(why: string)
			if world.now >= safeAt then -- after a hit there is a second and a half of mercy
				safeAt = world.now + 1.5
				result.hits += 1
				pastUntil = world.now + 3
			end
		end
		while world.now < 120 do
			world.now += DT
			local now = world.now
			-- The bot
			local pace, goal: any = 16, nil
			local near, gap = nil :: any, math.huge
			for _, mind in minds do
				local far = Brain.away(mind, me)
				if far < gap and mind.mode ~= "Gone" then
					near, gap = mind, far
				end
			end
			me.crouched = false
			me.high = 0
			if clever and world.now < pastUntil then
				pace = if energy > 0.1 then 21 else 16
			elseif clever and near then
				local danger: any, exit: any = nil, nil
				for _, mind in minds do -- a ball that follows
					if mind.orb and Brain.away(mind.orb, me) < 9 then
						danger = mind.orb
					end
				end
				for _, one in strikes do
					local x, z, far = one.x, one.z, 0
					if one.kind == "Ring" then -- jump, but not always at the right moment
						local gap = Brain.away(one, me) - one.radius * (now - one.lands) / one.lasts
						one.luck = one.luck or random:NextNumber()
						me.high = if now >= one.lands and gap < 4 and one.luck < 0.75 then 3 else me.high
						continue
					elseif one.kind == "Cage" then
						if now > one.made + 0.25 and Brain.away(one, me) < one.radius + 2 then
							exit = { x = one.x + math.sin(one.gap) * (one.radius + 3), z = one.z + math.cos(one.gap) * (one.radius + 3) }
						end
						continue
					end
					if one.toX then
						local dx, dz = one.toX - one.x, one.toZ - one.z
						local t = math.clamp(((me.x - one.x) * dx + (me.z - one.z) * dz) / math.max(dx * dx + dz * dz, 0.1), 0, 1)
						x, z = one.x + dx * t, one.z + dz * t
					end
					far = math.sqrt((me.x - x) ^ 2 + (me.z - z) ^ 2)
					if far < one.radius + 1.5 and now > one.made + 0.25 and now < one.lands + (one.lasts or 0) then -- a quarter of a second to react
						danger = { x = x, z = z }
					end
				end
				if exit then
					pace, goal = if energy > 0.1 then 21 else 16, nil
				elseif danger then
					pace, goal = if energy > 0.1 then 21 else 16, danger
				elseif row.shy and gap < 100 then
					me.lookX, me.lookZ = (near.x - me.x) / gap, (near.z - me.z) / gap
				elseif row.under and gap < 45 or row.calm and gap < 24 then
					pace = 0
				elseif gap < (if row.attack.step then 24 else 13) and near.mode ~= "Box" then
					pace, goal = if energy > 0.1 and gap < 17 then 21 else 16, near
				end
				if Layout.Hunt and row.horde and goal == near then
					-- On open ground the nearest zombie changes often. Pick a way past the whole group
					-- and follow it for a moment, instead of reversing into the next pair of arms.
					if now >= nextTurn or #retreat == 0 then
						nextTurn = now + 0.8
						local dangers = {}
						for _, mind in minds do
							table.insert(dangers, { x = mind.x, z = mind.z, near = 12 })
						end
						local search = Grid.search(legs, me, 26, nil, dangers)
						local target, best = nil, -math.huge
						for _, id in search.reached do
							local at = Grid.at(legs, id)
							local space = math.huge
							for _, mind in minds do
								space = math.min(space, Brain.away(at, mind))
							end
							local score = space - 0.15 * search.cost[id]
							if score > best then
								best, target = score, id
							end
						end
						retreat = if target then Grid.way(legs, search, target, me, dangers) else {}
					end
					while retreat[1] and Brain.away(me, retreat[1]) < 1 do
						table.remove(retreat, 1)
					end
					goal = retreat[1]
				elseif goal then -- away from it, wherever there is room
					local best, bestScore = nil, -math.huge
					for i = 0, 11 do
						local turn = i * math.pi / 6
						local x, z = me.x + math.sin(turn) * 5, me.z + math.cos(turn) * 5
						if Grid.clear(legs, me, { x = x, z = z }) then
							local score = Brain.away({ x = x, z = z }, goal) + (if way[step] then -0.15 * Brain.away({ x = x, z = z }, way[step]) else 0)
							for t = 8, 20, 4 do
								score += if Grid.open(legs, me.x + math.sin(turn) * t, me.z + math.cos(turn) * t) then 0.7 else 0
							end
							if score > bestScore then
								best, bestScore = { x = x, z = z }, score
							end
						end
					end
					goal = best
				end
				goal = exit or goal
			end
			if not goal then
				if not way[step] then
					way, step = Grid.path(legs, me, place.steps[random:NextInteger(1, #place.steps)]) or {}, 1
				end
				goal = way[step]
				if goal and Brain.away(me, goal) < 1 then
					step += 1
				end
			else
				way = {}
			end
			energy = math.clamp(energy + (if pace == 21 then -DT / 4 else DT / 8), 0, 1)
			if goal and pace > 0 then
				local far = math.max(Brain.away(me, goal), 0.01)
				local go = math.min(pace * DT, far)
				local dx, dz = (goal.x - me.x) / far, (goal.z - me.z) / far
				if Grid.open(legs, me.x + dx * go, me.z + dz * go) then
					me.x += dx * go
					me.z += dz * go
				end
				if not (clever and row.shy and gap < 100) then
					me.lookX, me.lookZ = dx, dz
				end
			end
			me.speed = pace
			-- The monsters
			if now >= thinkAt then
				thinkAt = now + 0.2
				Brain.footsteps(world)
				for i, mind in minds do
					local clock = os.clock()
					Hunter.think(mind, world)
					result.slowest = math.max(result.slowest, os.clock() - clock)
				end
			end
			for i, mind in minds do
				local x, z, mode = mind.x, mind.z, mind.mode
				local still = row.shy and Hunter.watched(mind, world)
				Hunter.move(mind, world, DT * HUNT.pace)
				if mode == "Windup" and not mind.counted then
					mind.counted, warned[mind] = true, now
					result.attacks += 1
				elseif mind.mode ~= "Windup" and mind.mode ~= "Air" and mind.mode ~= "Smoke" then
					mind.counted = nil
				end
				if still and (mind.x ~= x or mind.z ~= z) then
					result.moved += 1
				end
				-- Somebody can stand closer to a stone than a monster may walk, and it leans in to grab them. That is no wall it is stuck in.
				-- Between gravestones it also cuts corners while it chases, which the limit below leaves room for
				if not (row.walls or row.under) and mind.mode ~= "Air" and mind.mode ~= "Windup" and not still and not Grid.open(place.floor, mind.x, mind.z) then
					result.stuck += 1
					mind.wedged = (mind.wedged or 0) + DT
					if mind.wedged > result.wedged then
						result.wedged, result.where = mind.wedged, `seed {seed}, {math.round(now)} s, {mind.mode} at {math.round(mind.x * 10) / 10}, {math.round(mind.z * 10) / 10}`
					end
				else
					mind.wedged = 0
				end
				if mind.mode ~= "Gone" then
					result.capsule = math.min(result.capsule, Brain.away(mind, { x = 0, z = 0 }))
				end
				for _, event in mind.events do
					if event[1] == "Hit" and event[3] ~= "Howled" then
						result.early = math.min(result.early, now - (warned[mind] or now))
						hit(event[3])
					elseif event[1] == "Split" and #minds < row.splits then
						local other = born(name, mind.x, mind.z, seed + #minds * 77)
						table.insert(minds, other)
					elseif event[1] == "Spot" then
						result.first = result.first or now
					end
				end
				table.clear(mind.events)
				for _, one in mind.strikes do
					one.made, one.lands = now, now + one.wait
					result.early = math.min(result.early, one.wait)
					check(`{name}: nothing lands at the capsule`, Brain.away(one, { x = 0, z = 0 }) >= 14)
					table.insert(strikes, one)
				end
				table.clear(mind.strikes)
			end
			for i = #strikes, 1, -1 do
				local one = strikes[i]
				if now >= one.lands then
					if now >= one.lands + (one.lasts or 0) then
						table.remove(strikes, i)
					end
					if Giant.hits(one, me.x, me.z, me.high, math.max(one.lands, now - DT), now) then
						hit(one.why)
					end
				end
			end
		end
		result.bodies = #minds
		return result
	end

	for name in Kinds.List do
		-- The teacher and the scarecrow leave quiet people alone, which these two bots mostly are, the big capybara never attacks and the
		-- tiger plays. They are tried in monsters4 and wave3, the gingerbread man, gnome and tornado in wave4
		if (only and only ~= name) or (group and not table.find(group, name)) or Kinds.List[name].strict or Kinds.List[name].crows or Kinds.List[name].lies or Kinds.List[name].toyed or Kinds.List[name].own then
			continue
		end
		local sum = {}
		-- Open ground takes long, so it runs in two parts side by side. Both need the careless rounds to compare with
		local ways = if size then { "careless", "clever" } elseif part == "endless" then { "careless", "endless" } elseif part then { "careless", "clever", "deep" } else { "careless", "clever", "deep", "endless" }
		for _, how in ways do
			local hits, attacks, first, met, capsule, stuck, moved, early, slowest = 0, 0, 0, 0, math.huge, 0, 0, math.huge, 0
			local wedged, bodies, where = 0, 0, ""
			-- These hit by luck, clever or not. Ten rounds say nothing about them: another way round a corner was enough to fail
		local rounds = if size then (if LUCK[name] then 40 else count or 8) elseif Layout.Hunt then 120 elseif LUCK[name] then 40 else 10 -- open maps differ more from each other
			for seed = 1, rounds do
				local one = play(name, seed, how == "clever", if how == "deep" then 3 elseif how == "endless" then 25 else 1)
				hits, attacks, stuck, moved = hits + one.hits, attacks + one.attacks, stuck + one.stuck, moved + one.moved
				capsule, early, slowest = math.min(capsule, one.capsule), math.min(early, one.early), math.max(slowest, one.slowest)
				if one.wedged > wedged then
					wedged, where = one.wedged, one.where
				end
				bodies += one.bodies
				if one.first then
					first, met = first + one.first, met + 1
				end
			end
			sum[how] = hits / rounds
			table.insert(notes, `{name} {how}: {math.round(hits / rounds * 10) / 10} hits, {math.round(attacks / rounds * 10) / 10} attacks, met after {if met > 0 then math.round(first / met) else "-"} s in {met} of {rounds}, slowest {math.round(slowest * 1000)} ms`)
			-- A corner it cuts for a moment is fine, and several bodies cut more corners. What counts is that nobody stays in there
			check(`{name} {how}: never stuck in a wall, {stuck} of {bodies} bodies, {math.round(wedged * 10) / 10} s at most, {where}`, stuck < bodies * 12 and wedged < 3)
			check(`{name} {how}: stays away from the capsule, {math.round(capsule)}`, capsule >= (if Layout.Hunt then 10 else 11))
			check(`{name} {how}: is always announced, {early}`, early >= 0.35)
			check(`{name}: still while somebody looks, {moved}`, moved == 0)
		end
		local why = Kinds.List[name].attack.why
		local each = Kinds.Hurts[why][1] + (if why == "Swallowed" then Kinds.Belly.squeeze * Kinds.Belly.lasts else 0) -- a snake squeezes on
		local health = sum.careless * each * Sizes.hurt(scale)
		check(`{name} is a danger, {health} health in two minutes`, health >= (if size then 12 elseif Layout.Hunt then (if Layout.Land.id == "Farm" then 12 else 18) else 25) and health <= 300) -- open ground has a way out on every side, and corn hides people from what shoots
		if sum.clever and sum.deep then
			check(`{name} can be beaten, {sum.clever} hits instead of {sum.careless}`, sum.clever <= sum.careless * 0.6)
			check(`{name} is worse further down, {sum.deep} against {sum.careless}`, sum.deep >= sum.careless * 0.6)
		end
		if size then
			check(`{name} {size} can be beaten, {sum.clever} hits instead of {sum.careless}`, sum.clever <= math.max(sum.careless * 0.75, 0.7))
		end
		if sum.endless then
			check(`{name} never stops hunting, however deep, {sum.endless} against {sum.careless}`, sum.endless >= sum.careless * 0.6 and sum.endless <= math.max(12, sum.careless * 4))
		end
	end
	return table.concat(notes, "\n") .. "\n" .. (if #failed > 0 then "FAILED " .. table.concat(failed, "\nFAILED ") .. "\n" else "") .. `{checks - #failed} passed, {#failed} failed`
end
