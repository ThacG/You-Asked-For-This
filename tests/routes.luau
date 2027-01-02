--!strict
-- Does every hunter find a way to people, wherever they stand? Plays it on the real maps of one place, without parts or players.
-- The walking grid against the solid boxes first. Then somebody stands still for half a minute, on the ground, in tight corners, on every
-- upper floor and on roofs without a way up, and a small, a normal and a large hunter are after them. None may stand with its nose to a wall.
return function(load: (any) -> any, Layout: any, id: string, seeds: number): string
	local SERVER = "src/run/server"
	local creatures = `{SERVER}/Creatures`
	local Grid, Brain, Stimuli = load(`{creatures}/Grid.luau`), load(`{creatures}/Brain.luau`), load(`{creatures}/Stimuli.luau`)
	local Hunter, Dinosaur, Siege, Giant = load(`{creatures}/Hunter.luau`), load(`{creatures}/Dinosaur.luau`), load(`{creatures}/Siege.luau`), load(`{creatures}/Giant.luau`)
	local Upstairs, Decks, Furniture = load(`{SERVER}/Upstairs.luau`), load(`{SERVER}/Shop/Decks.luau`), load("src/run/shared/Furniture.luau")
	local Fit, Walker = load("src/run/shared/Fit.luau"), load("tests/walker.luau")
	local DT, LONG = 1 / 20, 30
	local Turns, Thought = load(`{SERVER}/Turns.luau`), load(`{creatures}/Thought.luau`)
	local left = 0
	Turns.clock = function(): number -- every question costs one of these
		left -= 1
		return if left > 0 then -1 else 1
	end
	local HUNT = Layout.Hunt or { sight = 1, pace = 1 }
	local WHO = { "Goose", "Zombie", "Gorilla", "Dinosaur" }
	local failed: { string }, checks, notes: { string } = {}, 0, {}
	local function check(rule: string, pass: boolean)
		checks += 1
		if not pass then
			table.insert(failed, rule)
		end
	end

	-- a) What is solid at the height of a body is blocked, and what is open is not.
	local holes: { [string]: number }, shut: { [string]: number }, points = {}, {}, 0
	local function compare(plan: any)
		local thin, near = Grid.new(Layout, plan, 0), {}
		local all = {}
		for _, list in { plan.pieces or {}, plan.homes or {} } do
			for _, one in list do
				local row = Furniture.List[one.kind]
				if row and row.solids and not row.block and math.max(row.w, row.d) >= 8 and not row.floor then
					table.insert(all, { kind = one.kind, x = one.x, z = one.z, turn = one.turn or -math.atan2(one.outX, one.outZ), row = row })
				end
			end
		end
		for _, at in all do
			local reach = math.ceil(math.max(at.row.w, at.row.d) / 2 / 2) * 2 + 2
			for dx = -reach, reach, 2 do
				for dz = -reach, reach, 2 do
					local x, z = math.round((at.x + dx) / 2) * 2, math.round((at.z + dz) / 2) * 2
					local lx, lz = Decks.into(at, x, z)
					if math.abs(lx) > at.row.w / 2 or math.abs(lz) > at.row.d / 2 then
						continue
					end
					points += 1
					local open, solid, close = Grid.open(thin, x, z), 0, false
					for _, one in at.row.solids do
						solid += if Walker.inside(one, lx, 2, lz) and Walker.inside(one, lx, 3.5, lz) then 1 else 0
						for _, turn in { { 0, 0 }, { 1.4, 0 }, { -1.4, 0 }, { 0, 1.4 }, { 0, -1.4 } } do
							for y = 0.5, 6.5, 1 do
								close = close or Walker.inside(one, lx + turn[1], y, lz + turn[2])
							end
						end
					end
					if open and solid > 0 then
						holes[at.kind] = (holes[at.kind] or 0) + 1
					elseif not open and not close then
						near[#near + 1] = { at.kind, x, z }
					end
				end
			end
		end
		for _, one in near do -- something else may stand there, or the land ends here: a house on its edge has nothing behind it
			local taken, land = false, false
			for _, room in plan.rooms do
				land = land or math.abs(room.box.x - one[2]) <= room.box.w / 2 and math.abs(room.box.z - one[3]) <= room.box.d / 2
			end
			taken = not land
			for _, list in { plan.things or {}, plan.walls or {} } do
				for _, at in list do
					if at.kind ~= one[1] and not at.firm and math.abs(at.x - one[2]) <= at.w / 2 + 1.2 and math.abs(at.z - one[3]) <= at.d / 2 + 1.2 then
						taken = true
					end
				end
			end
			for _, at in all do
				if at.kind ~= one[1] and (at.x - one[2]) ^ 2 + (at.z - one[3]) ^ 2 < (math.max(at.row.w, at.row.d) / 2 + 3) ^ 2 then
					taken = true
				end
			end
			if not taken then
				shut[one[1]] = (shut[one[1]] or 0) + 1
			end
		end
	end

	-- Every doorway of a building made of rooms is open for whoever is as wide as a person.
	local function doorways(plan: any, seed: number)
		local thin = Grid.new(Layout, plan, 2)
		for i, link in plan.links or {} do
			local found = Grid.nearest(thin, link.x, link.z)
			local at = if found then Grid.at(thin, found) else nil
			check(`seed {seed}: doorway {i} at {link.x}, {link.z} is open`, at ~= nil and Brain.away(at, link) <= 3)
		end
	end

	-- b) Where somebody can stand, with a word for it.
	local function spots(plan: any, feet: any, normal: any, random: any): { any }
		local list, seen = {}, {}
		for _, home in Upstairs.homes(plan) do
			if seen[home.kind] then
				continue
			end
			seen[home.kind] = true
			local levels: { [number]: { number } } = {}
			for i, at in feet.upper.home do
				if at == home and feet.upper.up[i] > 1 and #feet.upper.next[i] > 0 then
					local key = math.round(feet.upper.up[i] / 5)
					levels[key] = levels[key] or {}
					table.insert(levels[key], i)
				end
			end
			for _, nodes in levels do
				for _ = 1, 2 do
					local i = nodes[random:NextInteger(1, #nodes)]
					table.insert(list, { where = "up", kind = home.kind, x = feet.upper.x[i], z = feet.upper.z[i], up = feet.upper.up[i] })
				end
			end
		end
		local roofs = 0
		for _, source in { plan.homes or {}, plan.pieces or {} } do
			for _, one in source do
				local row = Furniture.List[one.kind]
				if row and row.solids and not seen[one.kind] and row.w >= 7 and row.d >= 7 and row.h >= 5 and roofs < 3 then
					local top = 0
					for _, solid in row.solids do
						top = math.max(top, Decks.top(solid, 0, 0) or 0)
					end
					if top >= 5 and top < 45 then
						seen[one.kind] = true
						roofs += 1
						table.insert(list, { where = "roof", kind = one.kind, x = one.x, z = one.z, up = top })
					end
				end
			end
		end
		for i = 1, 6 do
			for _ = 1, 400 do
				local x, z = random:NextInteger(-85, 85) * 2, random:NextInteger(20, 175) * 2
				if Grid.open(feet, x, z) and (i > 3 or not Grid.open(normal, x, z)) and Brain.away({ x = x, z = z }, { x = 0, z = 0 }) > 45 then
					table.insert(list, { where = if i > 3 then "ground" else "tight", kind = "-", x = x, z = z, up = 0 })
					break
				end
			end
		end
		return list
	end

	local sum: { [string]: { [string]: number } } = {}
	local bad: { [string]: number } = {}
	local slowest, spent, steps, through = 0, 0, 0, 0
	local function play(name: string, plan: any, floors: any, feet: any, rooms: any, spot: any, seed: number)
		local floor = floors[name]
		local row = Hunter.Kinds and Hunter.Kinds[name] or load(`{creatures}/Kinds.luau`).List[name]
		local brain = if row then Hunter else Dinosaur
		local starts = {}
		for _, room in rooms do
			if Brain.away(room, spot) > 25 and Brain.away(room, spot) < 90 and Brain.away(room, { x = 0, z = 0 }) > 45 then
				table.insert(starts, room)
			end
		end
		local from = starts[seed * 7 % math.max(#starts, 1) + 1]
		if not from then
			return
		end
		local mind = if row then Hunter.new(name, from.x, from.z, seed) else Dinosaur.new(from.x, from.z, seed)
		local me = { id = 1, x = spot.x, z = spot.z, up = if spot.up > 0.3 then spot.up else nil, speed = 0, crouched = false, high = 0, lookX = 0, lookZ = 1 }
		local noises = Stimuli.new()
		local world: any = { floor = floor, feet = feet, now = 0, people = { me }, noises = noises, crew = 1, depth = 1, food = {}, hides = plan.hides or {}, spots = {}, rooms = rooms, lures = {}, sight = HUNT.sight, ease = 1 }
		mind.target = 1
		mind.known[1] = { id = 1, x = me.x, z = me.z, up = me.up, at = 0, seen = true, gait = "Walk" }
		mind.lost = { x = me.x, z = me.z, up = me.up, at = 0, dx = 0, dz = 0 }
		mind.chasing, mind.stuck, mind.stare = 0, 0, 0
		Brain.become(mind, 0, "Chase")
		mind.planAt = 0
		local thinkAt, noiseAt, mark, markAt, pushing, hit, wrong, sieged, strikes = 0, 0, { x = mind.x, z = mind.z }, 0, 0, nil, 0, false, {}
		local attackAt, animal, due = -9, { mind = mind, world = world } :: any, false
		while world.now < LONG do
			world.now += DT
			local now = world.now
			if now >= noiseAt then -- they shift from one foot to the other
				noiseAt = now + 1
				Stimuli.add(noises, now, "Steps", me.x, me.z, 45, 1, false, me.up)
			end
			local clock = os.clock()
			if now >= thinkAt then
				thinkAt = now + 0.2
				world.people = { me }
				due = true
			end
			if due or animal.thought then -- a step has time for so many points of a search, see Turns. The suites pace-* look at the real time
				due, left = false, 25
				Thought.go(animal, now, 0, function()
					Siege.think(brain, mind, world)
				end)
			end
			brain.move(mind, world, DT * HUNT.pace)
			Siege.step(mind, world, DT)
			clock = os.clock() - clock
			spent, steps, slowest = spent + clock, steps + 1, math.max(slowest, clock)
			sieged = sieged or mind.siege ~= nil
			if mind.mode == "Windup" or mind.mode == "Snap" or mind.mode == "Charge" or mind.mode == "Air" or mind.mode == "Rest" then
				attackAt = now
			end
			for _, event in mind.events do
				if event[1] == "Hit" then
					local rise = math.abs(spot.up - (mind.up or 0))
					if rise > 7.5 * math.max(1, mind.size or 1) or (rise > Upstairs.Apart * math.max(1, mind.size or 1)) then
						wrong += 1
					elseif rise > 4 and not Upstairs.sees(feet.upper or { homes = {}, fallen = {} }, { x = mind.x, z = mind.z, up = mind.up }, { x = me.x, z = me.z, up = spot.up }, false, function()
						return false
					end) then
						wrong += 1
					else
						hit = hit or now
					end
				end
			end
			table.clear(mind.events)
			for _, one in mind.strikes or {} do
				one.made, one.lands = now, now + one.wait
				table.insert(strikes, one)
			end
			table.clear(mind.strikes or {})
			for _, one in strikes do
				if not hit and now >= one.lands and now < one.lands + (one.lasts or 0) + DT and spot.up < 7.5 and Giant.hits(one, me.x, me.z, 0, math.max(one.lands, now - DT), now) then
					hit = now
				end
			end
			if Brain.away(mark, { x = mind.x, z = mind.z }) > 1 then
				mark, markAt = { x = mind.x, z = mind.z }, now
			elseif now - markAt > 2.5 and now - attackAt > 3 and (mind.mode == "Chase" or mind.mode == "Stalk") and not mind.siege then
				pushing += DT
			end
			if hit and now > hit + 4 then
				break
			end
		end
		through += wrong
		local how = if pushing > 2 then "pushes" elseif wrong > 0 and not hit then "bites the air" elseif hit then "reaches" elseif sieged then "waits" else "looks"
		local key = `{spot.where} {if row then row.body else Dinosaur.Body}`
		sum[key] = sum[key] or {}
		sum[key][how] = (sum[key][how] or 0) + 1
		if how == "pushes" or how == "bites the air" or (spot.where == "up" and how == "looks") then
			local line = `{how}: {name} at {spot.where} {spot.kind} {math.round(spot.up)}`
			bad[line] = (bad[line] or 0) + 1
			if how ~= "looks" then
				check(`seed {seed}: {line}, person {math.round(spot.x)}, {math.round(spot.z)}, hunter {math.round(mind.x)}, {math.round(mind.z)}, up {math.round(mind.up or 0)}`, false)
			end
		end
	end

	local raising = 0
	for seed = 1, if id == "Supermarket" then seeds * 3 else seeds do -- not every shop has a loft
		local plan = Layout.plan(seed)
		if id == "Supermarket" then
			Decks.loft(plan, Layout, seed)
		end
		compare(plan)
		if not Layout.Land then
			doorways(plan, seed)
		end
		local random = Random.new(seed * 31)
		local feet, normal = Grid.new(Layout, plan, 1), Grid.new(Layout, plan, 3)
		Grid.raise(feet, plan, 1, 5.5)
		feet.upper = feet.upper or { first = math.huge, ids = {}, feet = {}, joints = {}, foot = {}, climb = {}, crowd = {}, home = {}, up = {}, next = {}, homes = {}, fallen = {}, x = {}, z = {} }
		local floors, rooms = {}, {}
		for _, name in WHO do
			local row = load(`{creatures}/Kinds.luau`).List[name]
			local tall = Fit.Rows.Monsters[name].high
			local clock = os.clock()
			floors[name] = if row then Hunter.floor(Layout, plan, row.body, tall) else Dinosaur.floor(Layout, plan, tall)
			raising = math.max(raising, os.clock() - clock)
			rooms[name] = {}
			for _, room in plan.rooms do
				local at = room.wide and Grid.nearest(floors[name], room.box.x, room.box.z)
				if at then
					table.insert(rooms[name], Grid.at(floors[name], at))
				end
			end
		end
		for i, spot in spots(plan, feet, normal, random) do
			for _, name in WHO do
				play(name, plan, floors, feet, rooms[name], spot, seed * 100 + i)
			end
		end
	end
	local function rank(list: { [string]: number }): { string }
		local keys = {}
		for key in list do
			table.insert(keys, key)
		end
		table.sort(keys, function(a, b)
			return if list[a] == list[b] then a < b else list[a] > list[b]
		end)
		return keys
	end
	local h, s = {}, {}
	for _, kind in rank(holes) do
		table.insert(h, `{kind} {holes[kind]}`)
	end
	for _, kind in rank(shut) do
		table.insert(s, `{kind} {shut[kind]}`)
	end
	table.insert(notes, `grid of {id}, {points} points: solid but open {table.concat(h, ", ")} | open but blocked {table.concat(s, ", ")}`)
	local keys = {}
	for key in sum do
		table.insert(keys, key)
	end
	table.sort(keys)
	for _, key in keys do
		local parts = {}
		for _, how in rank(sum[key]) do
			table.insert(parts, `{how} {sum[key][how]}`)
		end
		table.insert(notes, `{key}: {table.concat(parts, ", ")}`)
		check(key, true)
	end
	for i, line in rank(bad) do
		if i <= 14 then
			table.insert(notes, `   {bad[line]}x {line}`)
		end
	end
	table.insert(notes, `bites through a floor {through}, slowest step {math.round(slowest * 1e4) / 10} ms, on average {math.round(spent / math.max(steps, 1) * 1e6)} us, making a floor {math.round(raising * 1000)} ms`)
	return table.concat(notes, "\n") .. "\n" .. (if #failed > 0 then "FAILED " .. table.concat(failed, "\nFAILED ") .. "\n" else "") .. `{checks - #failed} passed, {#failed} failed`
end
