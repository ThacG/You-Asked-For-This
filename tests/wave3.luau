--!strict
-- The monster snowman, the big capybara and the tiger: what each one does that no other one does. The rules run on real maps without parts.
return function(Layout: any, creatures: any, Blanks: any?): string
	local Hunter, Kinds = require(creatures.Hunter) :: any, require(creatures.Kinds) :: any
	local Brain, Grid, Stimuli = require(creatures.Brain) :: any, require(creatures.Grid) :: any, require(creatures.Stimuli) :: any
	local Loaf = require(creatures.Loaf) :: any
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and #failed < 30 then
			table.insert(failed, rule)
		end
	end
	local DT, CAPSULE = 1 / 20, { x = 0, z = 0 }

	local function stage(name: string, seed: number): any
		local plan = Layout.plan(seed)
		local floor = Hunter.floor(Layout, plan, Kinds.List[name].body)
		local rooms = {}
		for _, room in plan.rooms do
			local id = room.wide and Grid.nearest(floor, room.box.x, room.box.z)
			local at = if id then Grid.at(floor, id) else nil
			if at and Brain.away(at, CAPSULE) > 50 then
				table.insert(rooms, at)
			end
		end
		local start = rooms[seed % #rooms + 1]
		local mind = Hunter.new(name, start.x, start.z, seed)
		local world = { floor = floor, now = 0, people = {} :: { any }, noises = Stimuli.new(), crew = 1, depth = 1, food = {}, hides = {}, spots = rooms, rooms = rooms, lures = {} :: { any }, heat = {} :: { any }, goals = {} :: { any } }
		return { mind = mind, world = world, floor = floor, rooms = rooms, hits = {} :: { any }, events = {} :: { string }, frames = 0 }
	end
	local function beside(s: any, far: number, id: number?): any
		for i = 0, 15 do
			local turn = s.mind.yaw + i * math.pi / 8
			local at = { x = s.mind.x + math.sin(turn) * far, z = s.mind.z + math.cos(turn) * far }
			if Grid.open(s.floor, at.x, at.z) and Grid.sees(s.floor, s.mind, at) then
				local person = { id = id or 1, x = at.x, z = at.z, speed = 12, crouched = false, high = 0 } :: any
				table.insert(s.world.people, person)
				return person
			end
		end
		return nil
	end
	local function play(s: any, seconds: number, each: (() -> ())?)
		for _ = 1, math.round(seconds / DT) do
			s.frames += 1
			s.world.now += DT
			if each then
				each()
			end
			if s.frames % 4 == 0 then
				Brain.footsteps(s.world)
				Hunter.think(s.mind, s.world)
			end
			Hunter.move(s.mind, s.world, DT)
			for _, event in s.mind.events do
				table.insert(s.events, event[1])
				if event[1] == "Hit" then
					table.insert(s.hits, { at = s.world.now, id = event[2], why = event[3] })
				end
			end
			table.clear(s.mind.events)
		end
	end
	local function chasing(name: string, seed: number): (any, any)
		for i = seed, seed + 40 do
			local s = stage(name, i)
			local person = beside(s, 22)
			if person then
				return s, person
			end
		end
		error("no room")
	end

	-- Snowman --------------------------------------------------------------------------------------------------
	for seed = 1, 5 do
		local s, person = chasing("Snowman", seed * 50)
		person.x, person.z = s.mind.x, s.mind.z + 0 -- placed below
		s.world.people = {}
		person = beside(s, 24)
		local flee = function() -- runs away from it, so that it keeps rolling
			local dx, dz = person.x - s.mind.x, person.z - s.mind.z
			local far = math.max(math.sqrt(dx * dx + dz * dz), 0.1)
			local x, z = person.x + dx / far * 14 * DT, person.z + dz / far * 14 * DT
			if far < 30 and Grid.open(s.floor, x, z) then
				person.x, person.z = x, z
			end
			person.speed = 16
		end
		local biggest = 1
		play(s, 8, function()
			flee()
			biggest = math.max(biggest, s.mind.grown)
		end)
		check(`snowman {seed}: it grows while it rolls, {biggest}`, biggest > 1.05 and biggest <= Kinds.Snow.most)
		-- Looked at, it stands there
		person.lookX, person.lookZ = (s.mind.x - person.x), (s.mind.z - person.z)
		local far = math.max(math.sqrt(person.lookX ^ 2 + person.lookZ ^ 2), 0.1)
		person.lookX, person.lookZ, person.speed = person.lookX / far, person.lookZ / far, 0
		if Hunter.watched(s.mind, s.world) then
			local x, z, hits = s.mind.x, s.mind.z, #s.hits
			play(s, 3)
			check(`snowman {seed}: harmless and still while looked at`, s.mind.x == x and s.mind.z == z and #s.hits == hits)
			-- and under a warm lamp it melts, looked at or not
			s.world.heat = { { x = s.mind.x, z = s.mind.z, wide = 9 } }
			play(s, 8)
			check(`snowman {seed}: it melts in the warm, {s.mind.mode}`, s.mind.mode == "Melted")
			check(`snowman {seed}: and says so`, table.find(s.events, "Melt"))
			person.lookX, person.lookZ = nil, nil
			s.world.heat = {}
			play(s, Kinds.Snow.gone + 1)
			check(`snowman {seed}: back again, small`, s.mind.mode ~= "Melted" and s.mind.grown <= 1.2)
		end
	end
	do
		local s = chasing("Snowman", 3)
		play(s, 20)
		check("snowman: it catches whoever just stands there with their back to it", #s.hits > 0 and s.hits[1].why == "Snowballed")
	end

	for seed = 1, 6 do -- a lamp is a shelter, whatever size it has grown to
		local s, person = chasing("Snowman", seed * 31)
		s.world.heat = { { x = person.x, z = person.z, wide = Kinds.Snow.warm } }
		s.mind.grown = Kinds.Snow.most
		play(s, 20)
		check(`snowman {seed}: nobody under a lamp is hit`, #s.hits == 0)
	end

	-- Big capybara ---------------------------------------------------------------------------------------------
	local lay = 0
	for seed = 1, 8 do
		local s = stage("Loafer", seed)
		local person = beside(s, 26) or { id = 1, x = 0, z = 14, speed = 0, crouched = false }
		if #s.world.people == 0 then
			table.insert(s.world.people, person)
		end
		person.x, person.z = 0, 14
		local goal = s.rooms[(seed * 3) % #s.rooms + 1]
		s.world.goals = { goal }
		play(s, 60)
		check(`capybara {seed}: never hurts`, #s.hits == 0)
		check(`capybara {seed}: lies down`, s.mind.mode == "Lie" or s.mind.mode == "Wander")
		check(`capybara {seed}: never by the capsule`, Brain.away(s.mind, CAPSULE) >= Kinds.Loaf.home - 4)
		local way = Grid.path(s.floor, person, goal)
		if s.mind.mode == "Lie" and way then
			local near, from = math.huge, person
			for _, to in way do
				for t = 0, 1, 0.1 do
					near = math.min(near, Brain.away(s.mind, { x = from.x + (to.x - from.x) * t, z = from.z + (to.z - from.z) * t }))
				end
				from = to
			end
			if near < 8 then
				lay += 1
			end
		end
		-- Food makes it move
		if s.mind.mode == "Lie" then
			local x, z = s.mind.x, s.mind.z
			local food = s.rooms[(seed * 3 + 2) % #s.rooms + 1]
			if Brain.away(food, s.mind) > 15 and Brain.away(food, s.mind) < Kinds.Loaf.smells then
				s.world.lures = { { id = 7, x = food.x, z = food.z } }
				play(s, 4)
				check(`capybara {seed}: food makes it get up`, Brain.away(s.mind, { x = x, z = z }) > 5)
				play(s, 20)
				check(`capybara {seed}: and it eats it`, table.find(s.events, "Ate"))
			end
		end
	end
	check(`capybara lies on the way, {lay} of 8`, lay >= 4)
	do -- others calm down beside it
		local a, b = stage("Loafer", 2), stage("Zombie", 2)
		a.mind.mode = "Lie"
		b.mind.x, b.mind.z, b.mind.mode, b.mind.target = a.mind.x + 6, a.mind.z, "Chase", 1
		check("a zombie beside it is in reach of the calm", Loaf.calms(a.mind, b.mind))
		Loaf.calm(b.mind, 10)
		check("and calms down", b.mind.mode == "Roam" and b.mind.target == nil and b.mind.quiet > 10)
		b.mind.x = a.mind.x + Kinds.Loaf.calm + 2
		check("but not from across the room", not Loaf.calms(a.mind, b.mind))
	end

	-- Tiger ----------------------------------------------------------------------------------------------------
	for seed = 1, 4 do
		local s, person = chasing("Tiger", seed * 70)
		local catches, puts, was, from = 0, 0, nil, 0
		play(s, 75, function()
			local paw = s.mind.paw
			if paw and paw.phase == "Carry" then
				person.x, person.z = s.mind.x, s.mind.z -- in its mouth
				if was ~= paw then
					catches, was, from = catches + 1, paw, Brain.away(s.mind, CAPSULE)
					check(`tiger {seed}: never carries you home`, Brain.away(s.mind, CAPSULE) >= 14)
				end
			elseif paw and paw.phase == "Head" and was == paw then
				was = nil
				local now = Brain.away(s.mind, CAPSULE)
				check(`tiger {seed}: puts you down no closer to home, {math.floor(from)} to {math.floor(now)}`, now >= from - 3)
			end
		end)
		for _, event in s.events do
			puts += if event == "PutDown" then 1 else 0
		end
		check(`tiger {seed}: it catches again and again, {catches}`, catches >= 2)
		check(`tiger {seed}: and puts down again each time, {puts} of {catches}`, puts >= catches - 1)
		check(`tiger {seed}: after three it is bored, {catches}`, catches <= Kinds.Toy.catches * 2)
		check(`tiger {seed}: a catch is a paw`, #s.hits > 0 and s.hits[1].why == "Pawed")
	end
	do -- something shiny
		local s, person = chasing("Tiger", 5)
		play(s, 30, function()
			if s.mind.paw and s.mind.paw.phase == "Carry" then
				person.x, person.z = s.mind.x, s.mind.z
				if #s.world.lures == 0 and s.mind.mode == "Carry" then
					s.world.lures = { { id = 9, x = s.mind.x, z = s.mind.z } }
				end
			end
		end)
		check("tiger: something shiny, and you are free", table.find(s.events, "PutDown") and s.mind.paw == nil)
		check("tiger: it plays with that, then leaves it", s.mind.played[9] == true)
	end

	-- The words
	if Blanks then
		for id, list in {
			Snowman = { "snowman", "frosty", "Snowmen" },
			Loafer = { "capybara", "sloth", "lazy", "guinea pig" },
			Tiger = { "tiger", "lion", "cat", "giant cat", "cat monster", "big cat" },
		} do
			for _, typed in list do
				local found = Blanks.match("Monster", (Blanks.sized(Blanks.clean(typed, "Monster"))))
				check(`{typed} is {id}, not {found}`, found == id)
			end
		end
	end

	return (if #failed > 0 then "FAILED " .. table.concat(failed, "\nFAILED ") .. "\n" else "") .. `{checks - #failed} passed, {#failed} failed`
end
