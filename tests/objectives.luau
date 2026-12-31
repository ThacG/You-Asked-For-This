--!strict
-- Head office's tasks: every one with every thing, in every place, with one to four people who walk to where the markers point.
-- A monster chases whoever is close, people go down and leave, and the clock is the real one.
return function(run: any, server: any, shop: any, maze: any): string
	local Objectives, Rules, DepthMap, Grid = require(run.Objectives), require(server.Objectives.Rules), require(server.DepthMap), require(server.Creatures.Grid)
	local Toughness, Tools = require(run.Toughness), require(run.Tools)
	local Config, Contract, Desk, Blanks, Fit = require(run.RunConfig), require(server.Parent.Parent.shared.Contract), require(server.Desk), require(run.Blanks), require(run.Fit)
	local Field, Lands, RunText = require(server.Open.Field), require(server.Open.Lands), require(run.RunText)
	local failed: { string } = {}
	local function check(ok: any, what: string)
		if not ok then
			table.insert(failed, what)
		end
	end
	local function away(a: any, b: any): number
		return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
	end

	-- The words ------------------------------------------------------------------------------------------------
	for _, id in Objectives.Order do
		local row = Objectives.List[id]
		check(row, `{id} has no row`)
		for _, line in { row.line, row.hint or "", row.last or "" } do
			check(#line <= 38, `{id}: "{line}" is too long for the clock`)
		end
		check(#row.title <= 24 and #row.body <= 50, `{id}: the note is too long`)
		check(not row.bag or row.room, `{id} has no room in its bag`)
		check(row.ends == "Home" or row.ends == "Carry", `{id} never ends`)
		for crew = 1, 4 do
			local before = 0
			for depth = 1, 60 do
				local need = Objectives.need(id, crew, depth)
				check(need >= before and need <= row.need[4] and need >= 1, `{id} needs {need} at depth {depth}`)
				before = need
			end
		end
		for _, thing in Contract.targets do
			check(#Objectives.title(id, string.upper(RunText.name(thing))) <= 30, `{id} {thing} is too long`)
		end
	end
	local count = 0
	for _ in Objectives.List do
		count += 1
	end
	check(count == #Objectives.Order and count >= 9, "not every task has its turn")

	-- Never twice in a row, and every one has its turn -----------------------------------------------------------
	local first = {}
	for start = 1, 400 do
		local last, turn = "", {}
		for depth = 1, 45 do
			local id = Objectives.pick(start + depth, depth)
			check(id == Objectives.pick(start + depth, depth), "the seed does not decide")
			check(id ~= last, `{id} twice in a row, seed {start}, depth {depth}`)
			last = id
			turn[id] = true
			if depth == 1 then
				first[id] = (first[id] or 0) + 1
			elseif depth == #Objectives.Order then
				for _, one in Objectives.Order do
					check(turn[one], `{one} never came, seed {start}`)
				end
			end
		end
	end
	for _, id in Objectives.Order do
		check((first[id] or 0) > 10, `{id} hardly ever comes first`)
	end

	-- The contract ---------------------------------------------------------------------------------------------
	local desk = Desk.new(Contract, Config, Blanks, Fit)
	for seed = 1, 400 do
		local depth = 1 + seed % 45
		local sheet = desk.compose(seed, depth, 1 + seed % 4, {})
		check(sheet.task == Objectives.pick(seed, depth) and sheet.lines[1].task == sheet.task, "the paper names another task")
		local row = Config.depth(depth)
		local plain = Contract.sheet(Config, seed, depth, 1, { target = sheet.spec.target, location = sheet.spec.location, twist = sheet.twists[1] })
		local bonus = Contract.sheet(Config, seed, depth, 1, { target = sheet.spec.target, location = sheet.spec.location, twist = sheet.twists[1], pay = 1.2 })
		check(bonus.pay > plain.pay, "a harder task does not pay more")
		check(#sheet.company <= row.company, "too much company")
		check(#sheet.lines == 4 + #sheet.twists - 1 + #sheet.company and #sheet.lines <= 4 + Config.MostTwists + Config.MostCompany, `{#sheet.lines} lines on the paper`)
		check(Contract.begin(sheet.spec, 0, sheet.seconds).phase == "search", "no round")
	end

	-- Playing them ---------------------------------------------------------------------------------------------
	local DT = 0.2
	local MOODS = { "Wander", "Eat", "Watch", "Run" }
	local played, slowest, least, hits = 0, 0, math.huge, 0
	local worst = ""

	-- trouble: 1 to 4 people, a monster, and from two people on one goes down and one leaves for good.
	-- Every wild round is played with the tools of the task, all others with bare hands, because nobody has to have one.
	local function play(place: string, sites: any, home: any, mapSeconds: number, id: string, crew: number, depth: number, seed: number, wild: boolean, tough: any?)
		local where = `{id} in {place}, crew {crew}, depth {depth}, seed {seed}`
		local route = Rules.measure(id, sites, home, crew, depth, seed, tough)
		if tough and Objectives.List[id].bag then
			route /= tough.carry
		end
		local slow = if tough then 0.85 else 1 -- puddles, bells to sneak over and dryers to wait for
		local seconds = math.max(math.floor(mapSeconds * Config.depth(depth).time), Rules.clock(route, Config.FairTime))
		local s = Rules.new(id, sites, home, crew, depth, seed, tough)
		local floor, random = sites.floor, Random.new(seed + crew)
		for _, post in s.posts do
			check(if post.home then post.z < 0 else sites.reach.cost[Grid.nearest(floor, post.x, post.z)], `{where}: a {post.kind} out of reach`)
		end
		local people = {}
		for i = 1, crew do
			people[i] = { id = i, x = i * 2, z = 2, speed = 0, aboard = true, path = {}, goal = nil, holding = 0, rest = 0, down = false }
		end
		for i = 1, if wild and Tools.For[id] then math.min(crew, Tools.many(Tools.For[id], crew)) else 0 do
			s.kit[i] = Tools.For[id]
		end
		local hunter = { x = home.x, z = home.z, path = {}, planAt = 0, rest = 12 }
		local thing = { x = s.home.x, z = s.home.z, mode = "Wander", next = 9 }
		local world = { now = 0, hunters = {} :: { any }, sees = function(a, b)
			return Grid.sees(floor, a, b)
		end }
		local now, carrier, delivered = 0, nil :: any, false
		local function go(one: any, to: any, pace: number)
			if one.toX ~= to.x or one.toZ ~= to.z or not one.path[1] then
				one.toX, one.toZ, one.path = to.x, to.z, Grid.path(floor, one, to) or {}
			end
			local left = pace * DT
			one.speed = 0
			while left > 0 and one.path[1] do
				local next = one.path[1]
				local gap = away(one, next)
				one.speed = pace
				if gap <= left then
					one.x, one.z = next.x, next.z
					table.remove(one.path, 1)
					left -= gap
				else
					one.x += (next.x - one.x) * left / gap
					one.z += (next.z - one.z) * left / gap
					left = 0
				end
			end
		end
		local function fall(one: any)
			Rules.drop(s, one.id, one.x, one.z)
			if carrier == one then
				carrier, s.spot = nil, { x = one.x, z = one.z }
			end
			one.path, one.goal, one.toX = {}, nil, nil
		end
		while now < seconds do
			now += DT
			world.now = now
			if wild and crew > 1 and now > 25 and not people[1].fell then -- goes down for good, whatever they carry
				people[1].fell, people[1].down = true, true
				fall(people[1])
			end
			if wild and crew > 2 and now > 40 and people[crew].id ~= 1 and not people[crew].down then -- leaves the game
				people[crew].down = true
				fall(people[crew])
			end
			-- A monster that walks up to the closest person, bites and rests, or to where something is loud.
			world.hunters = {}
			if wild then
				table.insert(world.hunters, hunter)
				hunter.rest -= DT
				if hunter.rest <= 0 then
					local prey, near = nil, 46
					for _, one in people do
						if not one.down and not one.aboard and away(one, hunter) < near then
							prey, near = one, away(one, hunter)
						end
					end
					if prey and near < 4 then
						hits += 1
						hunter.rest, hunter.path = 9, {}
						hunter.away = sites.spots[random:NextInteger(1, #sites.spots)]
					elseif prey and now >= hunter.planAt then
						hunter.planAt = now + 1
						hunter.toX = nil
						go(hunter, prey, 11)
					elseif prey then
						go(hunter, { x = hunter.toX or prey.x, z = hunter.toZ or prey.z }, 11)
					end
				elseif hunter.away then
					go(hunter, hunter.away, 11)
				end
			end
			if now >= thing.next then -- wanders around by itself
				thing.next = now + 9
				thing.mode = MOODS[random:NextInteger(1, #MOODS)]
				local near = {}
				for _, spot in sites.spots do
					if away(spot, thing) < 45 then
						table.insert(near, spot)
					end
				end
				if s.row.live and #near > 0 then
					local spot = near[random:NextInteger(1, #near)]
					thing.x, thing.z = spot.x, spot.z
				end
			end
			local crowd = {}
			for _, one in people do
				if not one.down then
					table.insert(crowd, one)
				end
			end
			Rules.step(s, DT, now, crowd, world.hunters, thing)
			for _, event in s.out do
				check(event.kind == "Noise" or event.kind == "Tell" or event.kind == "Say", `{where}: a strange event`)
			end
			table.clear(s.out)
			local taken = {}
			for _, one in crowd do
				one.aboard = one.z < 3 and math.abs(one.x) < 8
				one.rest -= DT
				if one.rest > 0 then
					one.speed = 0
					continue
				end
				if s.stage ~= "Work" then
					if s.stage == "Home" then
						go(one, { x = 0, z = 0 }, 16)
					elseif carrier == nil then
						go(one, s.spot, 16)
						if away(one, s.spot) < 5 then
							carrier = one
						end
					else
						go(one, { x = 0, z = 0 }, (if carrier == one then 12 * (tough and tough.carry or 1) else 16) * slow)
						delivered = delivered or (carrier == one and one.aboard)
					end
					continue
				end
				if id == "Photo" then
					go(one, thing, if away(one, thing) < 26 then 8 else 16)
					Rules.photo(s, one.id, one, thing, world)
					continue
				end
				local goal, near = nil, math.huge
				for _, spot in Rules.goals(s, one.id) do
					local far = away(spot, one) + (if spot.label == "Home" and Rules.holds(s, one.id) < Rules.room(s, one.id) then 25 else 0) + (if spot.post and taken[spot.post] then 500 else 0)
					if far < near then
						goal, near = spot, far
					end
				end
				if not goal then -- somebody else has it
					one.speed = 0
					one.holding = 0
					continue
				end
				if goal.post then
					taken[goal.post] = true
				end
				goal = if goal.z < 0 then { x = 0, z = 0, post = goal.post, label = goal.label } else goal -- in the capsule, which has no map
				local far = away(one, goal)
				if far > (if id == "Guard" then 10 else 3) then
					one.holding = 0
					go(one, goal, (if s.row.big and Rules.holds(s, one.id) > 0 then 12 * (tough and tough.carry or 1) elseif id == "Collect" and far < 18 then 8 else 16) * slow)
				elseif goal.post then
					one.speed = 0
					one.holding += DT
					if one.holding >= Rules.hold(s, one.id, s.posts[goal.post]) then
						one.holding = 0
						Rules.use(s, one.id, goal.post, world)
					end
				else
					one.speed = 0
				end
			end
			local aboard = true
			for _, one in crowd do
				aboard = aboard and one.aboard
			end
			if (s.stage == "Home" or delivered) and aboard then
				break
			end
		end
		played += 1
		check(s.stage ~= "Work", `{where}: not done after {math.floor(now)} s, {s.have} of {s.need}`)
		check(s.stage ~= "Carry" or delivered, `{where}: never carried home in {math.floor(now)} s`)
		check(now < seconds, `{where}: out of time, {seconds} s`)
		if seconds - now < least then
			least, worst = seconds - now, where
		end
		slowest = math.max(slowest, seconds)
		for _, bag in s.bag do
			check(false, `{where}: somebody still carries {#bag}`)
		end
	end

	local layouts = { Supermarket = shop, Backrooms = maze }
	for _, place in Contract.places do
		if not layouts[place] then
			layouts[place] = if Lands.List[place] then Field.of(place) else maze.of(place)
		end
	end
	local things = Contract.targets
	local number = 0
	for _, place in Contract.places do
		local layout = layouts[place]
		for round = 1, 2 do
			local seed = 40 + round * 7 + number
			local plan = layout.plan(seed)
			local sites = DepthMap.new(layout, plan, {}, seed)
			local spot = DepthMap.home(sites, plan)
			local home = DepthMap.near(sites, spot.x, spot.z)
			check(#sites.spots >= 10, `{place} has only {#sites.spots} spots`)
			for _, id in Objectives.Order do
				if id ~= "Catch" then
					number += 1
					play(place, sites, home, plan.seconds, id, 1 + number % 4, if round == 1 then 1 else 2 + number % 14, seed, round == 2)
					play(place, sites, home, plan.seconds, id, 1, if round == 1 then 1 else 6, seed, false)
					if round == 1 then -- the hardest thing there could be, alone, at every depth from 1 to 5
						play(place, sites, home, plan.seconds, id, 1, 1 + number % 5, seed + 3, number % 2 == 0, Toughness.at(10))
					end
				end
			end
		end
	end

	-- One by one -----------------------------------------------------------------------------------------------
	local plan = shop.plan(5)
	local sites = DepthMap.new(shop, plan, {}, 5)
	local home = DepthMap.near(sites, plan.chicken.x, plan.chicken.z)
	local blind = { now = 0, hunters = {} :: { any }, sees = function()
		return true
	end }
	local function fresh(id: string, crew: number?): any
		return Rules.new(id, sites, home, crew or 1, 1, 5)
	end
	-- The same seed builds the same task, also after another one was half done.
	for _, id in Objectives.Order do
		local a = fresh(id)
		if a.posts[1] then
			Rules.use(a, 1, 1, blind)
		end
		local b, c = fresh(id), fresh(id)
		check(b.have == 0 and next(b.bag) == nil and b.stage == "Work" and #b.posts == #c.posts, `{id} does not start again`)
		for i, post in b.posts do
			check(post.x == c.posts[i].x and post.z == c.posts[i].z and post.by == nil and not post.done, `{id}: post {i} remembers`)
		end
	end
	-- The pinata: hit until it breaks, then every sweet counts
	for crew = 1, 4 do
		local party = fresh("Pinata", crew)
		local hits = party.need
		blind.now = 10
		for i = 1, hits - 1 do
			check(Rules.use(party, 1 + i % crew, 1, blind), "a hit does not count")
		end
		check(#party.posts == 1 and party.stage == "Work" and party.have == hits - 1, "it broke early")
		Rules.use(party, 1, 1, blind)
		check(#party.posts == 1 + party.sweets and party.have == 0 and party.need == party.sweets, `no sweets for {crew}`)
		check(not Rules.use(party, 1, 1, blind), "a broken pinata is hit again")
		local at = party.posts[2]
		local me = { { id = 1, x = at.x, z = at.z, speed = 8, aboard = false } }
		Rules.step(party, 0.1, 10.2, me, {})
		check(party.have == 0, "picked up while it still rolls")
		for i = 2, #party.posts do
			local post = party.posts[i]
			check(sites.reach.cost[Grid.nearest(sites.floor, post.x, post.z)], "a sweet out of reach")
			check(post.done or party.stage == "Work", "done before the last sweet")
			Rules.step(party, 0.1, 12 + i, { { id = 1, x = post.x, z = post.z, speed = 8, aboard = false } }, {})
		end
		check(party.stage == "Home" and party.have == party.need, `sweets left over for {crew}`)
	end
	-- The rainbow: both ends at once, also alone
	for crew = 1, 2 do
		local bow = fresh("Rainbow", crew)
		local a, b = bow.posts[1], bow.posts[2]
		check(away(a, b) > 30, "the two ends are side by side")
		blind.now = 100
		check(Rules.use(bow, 1, 1, blind) and bow.stage == "Work" and a.lit, "the first end does not light")
		local soon = if crew == 1 then away(a, b) / 14 else 3
		Rules.step(bow, 0.1, 100 + soon, {}, {})
		check(a.lit, `alone or not ({crew}), it went out too soon`)
		blind.now = 100 + soon
		check(Rules.use(bow, crew, 2, blind) and bow.stage == "Home", `no rainbow for {crew}`)
		local late = fresh("Rainbow", crew)
		blind.now = 100
		Rules.use(late, 1, 1, blind)
		Rules.step(late, 0.1, 400, {}, {})
		check(not late.posts[1].lit, "it stays lit for ever")
		blind.now = 400
		Rules.use(late, 1, 2, blind)
		check(late.stage == "Work", "one end was enough")
		local stood = fresh("Rainbow", 2)
		local e = stood.posts[1]
		blind.now = 100
		Rules.use(stood, 1, 1, blind)
		local two = { { id = 1, x = e.x, z = e.z, speed = 0, aboard = false }, { id = 2, x = 0, z = 0, speed = 0, aboard = true } }
		for t = 1, 40 do
			Rules.step(stood, 1, 100 + t, two, {})
		end
		check(e.lit, "it goes out under somebody's feet")
		blind.now = 0
	end
	local swap = fresh("Swap")
	check(not Rules.use(swap, 1, 2, blind), "swapped with empty hands")
	check(Rules.use(swap, 1, 1, blind) and not Rules.use(swap, 2, 1, blind), "two people hold one copy")
	blind.hunters = { { x = home.x + 5, z = home.z } }
	check(not Rules.use(swap, 1, 2, blind) and swap.stage == "Work", "swapped while it looked")
	blind.hunters = {}
	check(Rules.use(swap, 1, 2, blind) and swap.stage == "Carry", "no swap")
	table.clear(swap.out)
	Rules.step(swap, 0.1, 11, {}, {})
	check(swap.out[1] and swap.out[1].loud == 140, "nobody noticed")
	-- What waits in the capsule comes back there when nobody looks after it
	for _, id in { "Swap", "Deliver" } do
		local left = fresh(id)
		local post = left.posts[1]
		check(post.z < 0 and post.home, `{id}: it does not wait in the capsule`)
		Rules.use(left, 1, 1, blind)
		check(Rules.drop(left, 1, home.x, home.z) and post.z > 2, `{id}: dropped into nowhere`)
		local me = { { id = 1, x = post.x + 10, z = post.z, speed = 0, aboard = false } }
		for t = 0, 60 do
			Rules.step(left, 0.5, 100 + t, me, {})
		end
		check(post.z > 2, `{id}: it left although somebody stands beside it`)
		me[1].x, me[1].z = 500, 500
		for t = 61, 79 do
			Rules.step(left, 0.5, 100 + t, me, {})
		end
		check(post.z > 2, `{id}: it left too soon`)
		Rules.step(left, 0.5, 181, me, {})
		check(post.z < 0 and post.on, `{id}: it is lost`)
		Rules.use(left, 1, 1, blind)
		Rules.drop(left, 1, 2, -5)
		check(post.z < 0, `{id}: put down aboard and thrown out`)
	end
	-- The tools: a little easier for whoever has one, never needed
	local fed = fresh("Feed")
	fed.kit.A = "Lunchbox"
	for i = 2, 4 do
		check(Rules.use(fed, "A", i, blind), "the lunchbox does not hold three")
	end
	check(Rules.room(fed, "B") == 2, "somebody else has the lunchbox")
	local many = fresh("Collect", 4)
	many.kit.A = "Basket"
	for i = 1, 4 do
		check(Rules.use(many, "A", i, blind), "the basket does not hold four")
	end
	check(not Rules.use(many, "A", 5, blind), "the basket has no bottom")
	local built = fresh("Assemble")
	local bench = built.posts[1]
	built.kit.A = "Wrench"
	check(Rules.hold(built, "A", bench) == bench.hold, "the wrench puts boxes down")
	bench.needs, bench.hold = nil, 3
	check(math.abs(Rules.hold(built, "A", bench) - 1.8) < 0.01 and Rules.hold(built, "B", bench) == 3, "the wrench does not help")
	local rung = fresh("Wake")
	rung.kit.A = "Key"
	check(Rules.hold(rung, "A", rung.posts[1]) == rung.posts[1].hold / 2, "the key does not wind")
	local calm = fresh("Deliver")
	Rules.use(calm, "A", 1, blind)
	local bearer = { { id = "A", x = home.x, z = home.z, speed = 8, aboard = false } }
	calm.quiet.A = true
	table.clear(calm.out)
	Rules.step(calm, 0.1, 50, bearer, {})
	check(#calm.out == 0, "it hums under its cover")
	calm.quiet.A = nil
	Rules.step(calm, 0.1, 60, bearer, {})
	check(#calm.out == 1 and calm.out[1].loud == Rules.Hum, "it does not hum")
	local party = fresh("Pinata")
	party.kit.A = "Stick"
	Rules.use(party, "A", 1, blind)
	check(party.have == 2, "the stick bonks once")
	for _ = 1, party.need do
		Rules.use(party, "A", 1, blind)
	end
	check(#party.posts == 1 + party.sweets, "the stick does not break it")
	local glass = fresh("Rainbow", 2)
	glass.kit.A, blind.now = "Prism", 100
	Rules.use(glass, "A", 1, blind)
	Rules.step(glass, 0.1, 100 + Rules.Together + 2, {}, {})
	check(glass.posts[1].lit ~= nil, "the prism does not glow on")
	Rules.step(glass, 0.1, 100 + Rules.Together * Rules.Prism + 0.1, {}, {})
	check(glass.posts[1].lit == nil, "the prism glows for ever")
	blind.now = 0
	local dog = fresh("Escort")
	check(not Rules.whistle(dog, "A", { x = home.x + 300, z = home.z }, 1), "it hears a whistle from anywhere")
	check(Rules.whistle(dog, "A", { x = home.x, z = home.z + 45 }, 1) and dog.walker.leader == "A", "it does not come")
	Rules.step(dog, 0.2, 1.2, { { id = "A", x = home.x, z = home.z + 45, speed = 0, aboard = false } }, {})
	check(dog.walker.mode == "Follow", "it forgets the whistle at once")
	dog.walker.mode = "Panic"
	check(not Rules.whistle(dog, "A", home, 3), "a whistle stops panic")
	local seek = fresh("Find")
	local truth = seek.posts[seek.real]
	check(Rules.signal(seek, truth) == 1 and Rules.signal(seek, { x = truth.x + 40, z = truth.z }) < 0.7 and Rules.signal(seek, { x = truth.x + 200, z = truth.z }) == 0, "the detector lies")
	for _, id in Objectives.Order do
		check(id == "Swap" or Tools.List[Tools.For[id]], `{id} has no tool`)
	end
	local guard = fresh("Guard")
	Rules.step(guard, 5, 1, {}, {})
	check(guard.have == 0 and guard.mood == "Alone", "it works alone")
	local near = { { id = 1, x = home.x, z = home.z, speed = 0, aboard = false } }
	Rules.step(guard, 5, 2, near, { { x = home.x + 3, z = home.z } })
	check(guard.have == 0 and guard.mood == "Scared", "it works next to a monster")
	Rules.step(guard, 5, 3, near, {})
	check(guard.have == 5, "it does not work")
	local photo = fresh("Photo")
	local function snap(mode: string, x: number, at: number): boolean
		blind.now = at
		return Rules.photo(photo, 1, { id = 1, x = x, z = home.z, speed = 0, aboard = false }, { x = x, z = home.z, mode = mode }, blind)
	end
	check(not snap("Run", 0, 10) and snap("Eat", 0, 20) and not snap("Eat", 0, 30), "a bad picture counts")
	check(photo.shot == "SamePose", "the picture does not say what is wrong")
	check(snap("Watch", 0, 40) and not snap("Loaf", 0, 40.5) and snap("Eat", 40, 50) and photo.stage == "Home", "good pictures do not count")
	local copies = fresh("Collect", 4)
	for i = 1, 3 do
		check(Rules.use(copies, "A", i, blind), "a small one cannot be taken")
	end
	check(not Rules.use(copies, "A", 4, blind), "four fit into three hands")
	check(Rules.drop(copies, "A", 10, 40) and copies.posts[1].on and Rules.holds(copies, "A") == 0, "they are lost")
	check(not Rules.drop(copies, "A", 10, 40), "dropped twice")
	local where = { x = copies.posts[1].x, z = copies.posts[1].z }
	Rules.step(copies, 0.1, 100, { { id = "A", x = where.x + 3, z = where.z, speed = 8, aboard = false } }, {})
	check(copies.posts[1].x == where.x and copies.posts[1].z == where.z, "it hops away from somebody who sneaks")
	Rules.step(copies, 0.1, 101, { { id = "A", x = where.x + 3, z = where.z, speed = 16, aboard = false } }, {})
	check(copies.posts[1].hops == 1, "it does not hear anybody")
	local walk = fresh("Escort")
	Rules.use(walk, "A", 1, blind)
	Rules.step(walk, 0.2, 1, {}, {})
	check(walk.walker.mode == "Wait" and walk.posts[1].on, "it follows somebody who left")
	Rules.use(walk, "B", 1, blind)
	Rules.step(walk, 0.2, 20, { { id = "B", x = home.x, z = home.z, speed = 0, aboard = false } }, { { x = home.x + 4, z = home.z } })
	check(walk.walker.mode == "Panic", "it is not afraid")
	local find = fresh("Find")
	local wrong = find.real % #find.posts + 1
	check(Rules.use(find, 1, wrong, blind) and find.stage == "Work" and not Rules.use(find, 1, wrong, blind), "a fake counts twice")
	check(Rules.use(find, 1, find.real, blind) and find.stage == "Carry", "the real one is not real")

	table.sort(failed)
	local shown = table.concat(failed, "\n", 1, math.min(#failed, 25))
	local all = table.clone(Objectives.Order)
	Objectives.hold({ "Pinata", "Rainbow" })
	check(#Objectives.Order == #all - 2 and not table.find(Objectives.Order, "Pinata"), "a task that is not ready is held back")
	table.clear(Objectives.Order)
	table.move(all, 1, #all, 1, Objectives.Order)
	return `{#Objectives.Order} tasks, {#things} things, {#Contract.places} places. {played} rounds played, longest clock {slowest} s, {hits} bites, least time left {math.floor(least)} s ({worst}).\n{if #failed == 0 then "0 failed" else `{#failed} FAILED\n{shown}`}`
end
