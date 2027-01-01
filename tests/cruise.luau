--!strict
-- The cruise ship: its rules and words, then what the server does on a real ship with pretend players, twice in a row: the swell with
-- everything that slides, the doors, the wheel, the horn, the chandelier, the leak, the domes, the swans, the safe, the little lift, the
-- portholes, both finds, cheats, leavers, late joiners and the clean-up. Its maps are in cruise-maps, how it is built in cruise-build.
return function(run: any, theatre: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and not table.find(failed, rule) then
			table.insert(failed, rule)
		end
	end
	local here = theatre(true)
	here.services.MaterialService, here.services.Debris = here.make("MaterialService"), here.make("Debris")
	local base = "src/run/server/"
	local V, CF = here.Vector3, here.CFrame
	local Cruise = here.load("src/run/shared/Cruise.luau")

	-- The rules -------------------------------------------------------------------------------------------------------
	check("the first swell after 45 seconds, with five of warning", Cruise.now(39) == nil and Cruise.now(41) == "Warn" and Cruise.now(45) == "Lean" and Cruise.now(51.9) == "Lean" and Cruise.now(52) == nil)
	check("warning and swell have the same number", select(3, Cruise.now(41)) == 1 and select(3, Cruise.now(46)) == 1 and select(3, Cruise.now(86)) == 2)
	check("the wheel counts for the next one that is still open", Cruise.aims(20) == 1 and Cruise.aims(41) == 2 and Cruise.aims(47) == 2 and Cruise.aims(60) == 2)
	local worst = 0
	for seed = 1, 60 do
		local same, last, both = 0, 0, {}
		for round = 1, 12 do
			local side = Cruise.side(seed, round)
			check("a side is left or right, and always the same one", math.abs(side) == 1 and side == Cruise.side(seed, round))
			same = if side == last then same + 1 else 1
			last, both[side] = side, true
			worst = math.max(worst, same)
		end
		check("both sides come", both[1] and both[-1])
	end
	check("never three times the same", worst == 2)
	check("the ship stands straight again", Cruise.lean(44.9) == 0 and Cruise.lean(48) == 1 and Cruise.lean(52) == 0)
	check("dry, ankle, knee, and never deeper", Cruise.water(170) == 0 and Cruise.water(200) == Cruise.Leak.low and math.abs(Cruise.water(400) - Cruise.Leak.deep) < 0.01 and math.abs(Cruise.water(5000) - Cruise.Leak.deep) < 0.01 and Cruise.Leak.deep < 3)
	check("pumped out for two minutes", Cruise.water(500, 5) == 0 and Cruise.water(500, 119) == 0 and Cruise.water(500, 133) > 2)
	local most = 0
	for t = 0, 200, 0.1 do
		most = math.max(most, math.abs(Cruise.swing(t, 1)))
		check("the chandelier never jumps", math.abs(Cruise.swing(t, 1) - Cruise.swing(t + 0.05, 1)) < 1.8)
	end
	check(`it reaches the gallery on both sides: {math.round(most)}`, most + Cruise.Light.ring >= 27 and most + Cruise.Light.ring + 2 < 40)
	local sum = 0
	for _, row in Cruise.Dishes do
		sum += row[2]
	end
	check("something is under every dome", sum == 100 and Cruise.dish(0) == "Fast" and Cruise.dish(0.999) == "Asleep")

	-- The words -------------------------------------------------------------------------------------------------------
	local Blanks = require(run.Blanks)
	for _, word in { "cruise ship", "cruise", "ship", "boat", "oceanliner", "ferry", "yacht", "titanic" } do
		local row = Blanks.match("Place", Blanks.clean(word))
		check(`{word} means the cruise ship`, row == "Cruise" or type(row) == "table" and row.id == "Cruise")
	end

	-- The server's part -----------------------------------------------------------------------------------------------
	local Places, RunConfig = here.load("src/run/shared/Places.luau"), here.load("src/run/shared/RunConfig.luau")
	local Ledger, Grid = here.load(base .. "Ledger.luau"), here.load(base .. "Creatures/Grid.luau")
	local DECK = 10 -- the capsule does not stand at height 0
	local told, all, noises, secrets, walls = {} :: { any }, {} :: { any }, {} :: { any }, {} :: { string }, {} :: { [any]: boolean }
	local beasts, prey, lulled, tripped = {} :: { any }, nil :: any, {} :: { any }, 0
	local downs, catch = {} :: { any }, nil :: any
	local ledger, floor = Ledger.new(RunConfig), {} :: { [number]: any }
	local now: any, clock, grid = nil, 0, nil :: any
	here.load(base .. "Body.luau")
	here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, DECK, 0), Origin = CF.new(0, DECK, -10), Contains = function(at)
		return at.Z < 0
	end })
	local function refloat(list: { any }, way: any)
		for _, one in list do
			local to = way(one.at)
			one.at = if to then to.Position else one.at
		end
	end
	here.stand(base .. "Services/CarryService.luau", { Refloat = function(way)
		refloat(downs, way)
	end })
	local creatures: any = {
		Hunters = function()
			return beasts
		end,
		Prey = function()
			return prey
		end,
		Look = function()
			return prey and { x = prey.mind.x, z = prey.mind.z }
		end,
		Drift = function(one, dx, dz)
			local mind = one.mind
			if Grid.open(grid, mind.x + dx, mind.z + dz) then
				mind.x, mind.z = mind.x + dx, mind.z + dz
				for _, beast in beasts do
					if beast.hunter == one then
						beast.x, beast.z = mind.x, mind.z
					end
				end
			end
		end,
		Noise = function(kind, _, loud)
			table.insert(noises, { kind = kind, loud = loud, carries = if now.ship and here.creatures.Louder then here.creatures.Louder(0, 0) else 1 })
		end,
		Lull = function(x, z)
			table.insert(lulled, { x = x, z = z })
		end,
		Trip = function()
			tripped += 1
			return true
		end,
		Reroute = function() end,
	}
	here.creatures = creatures
	here.stand(base .. "Services/CreatureService.luau", creatures)
	local smash: any = {
		Wall = function(rect, closed)
			walls[rect] = closed or nil
		end,
		Watch = function() end,
	}
	here.stand(base .. "Services/SmashService.luau", smash)
	here.stand(base .. "Tally.luau", { secret = function(_, id)
		table.insert(secrets, id)
	end })
	here.stand("src/run/shared/LootArt.luau", { ready = function()
		return true
	end })
	local remote = here.make("RemoteEvent", "Cruise")
	here.stand(base .. "Services/StateService.luau", { Cruise = remote, Tell = function(player, why, detail)
		table.insert(told, { who = player, why = why, detail = detail })
	end })
	local storage: any = {}
	local function high(id: number): number
		return if RunConfig.Loot[ledger.items[id].kind].heavy then 4 else 1
	end
	function storage.Lying()
		local list = {}
		for _, item in ledger.items do
			if item.place == "World" and floor[item.id] and floor[item.id].Y > -400 then
				table.insert(list, { id = item.id, position = floor[item.id], heavy = RunConfig.Loot[item.kind].heavy == true })
			end
		end
		return list
	end
	function storage.Ledger()
		return ledger
	end
	storage.High = high
	function storage.Return(id, at)
		floor[id] = at + V.new(0, high(id) / 2, 0)
	end
	storage.Float = storage.Return
	function storage.Spawn(kind, value, at)
		local item = Ledger.add(ledger, kind, value)
		floor[item.id] = at.Position
		return item
	end
	function storage.Held(player)
		return Ledger.at(ledger, "Hand", player.UserId, 1)
	end
	function storage.Steal(player)
		local item = Ledger.drop(ledger, player.UserId, 1)
		floor[item.id] = V.new(0, -500, 0)
		return item.id, item.kind
	end
	here.stand(base .. "Services/StorageService.luau", storage)
	here.make("Terrain", "Terrain", here.workspace)
	local Rooms, Floor = here.load(base .. "Maps/Rooms.luau"), here.load(base .. "Floor.luau")
	local act = here.load(base .. "CruiseActs.luau")({
		toMap = Floor.map,
		everybody = function(why, detail)
			table.insert(all, { why = why, detail = detail })
		end,
		refloat = function(way)
			if catch then
				refloat({ catch }, way)
			end
		end,
		gate = function(job, shift, closed)
			job.gates[shift] = closed or nil
			smash.Wall(job.map.plan.shifts[shift].wall, closed)
		end,
	}).Swell

	local heavy, light = nil :: string?, nil :: string?
	for kind, row in RunConfig.Loot do
		if row.heavy and not row.place then
			heavy = heavy or kind
		elseif not row.heavy and not row.place and kind:sub(1, 4) ~= "Tool" then
			light = light or kind
		end
	end
	local id = 0
	clock = here.workspace:GetServerTimeNow()
	local function stand(player: any, x: number, z: number, low: number?)
		player.Character:PivotTo(CF.new(now.map.place(V.new(x, (low or 0) + 2.9, z)).Position))
	end
	local function crew(x: number, z: number): any
		id += 1
		local player = here.join(id, `p{id}`, V.new(0, DECK + 3, 14))
		local root, humanoid = player.Character:FindFirstChild("HumanoidRootPart"), player.Character:FindFirstChildOfClass("Humanoid")
		root.Size, root.AssemblyLinearVelocity = V.new(2, 2, 1), V.zero
		humanoid.HipHeight = 2
		stand(player, x, z)
		return player
	end
	local function heard(why: string, who: any?): boolean
		for _, one in if who then told else all do
			if one.why == why and (not who or one.who == who) then
				return true
			end
		end
		return false
	end
	local function pass(seconds: number)
		for _ = 1, math.floor(seconds * 10 + 0.5) do
			here.run(0.1)
			clock = here.workspace:GetServerTimeNow()
			now.now = clock
			for _ = 1, 3 do
				here.heartbeat:Fire(1 / 30)
			end
			act.step(now, clock)
		end
	end
	local function buttons(home: any, text: string): { any }
		local list = {}
		for _, one in home:GetDescendants() do
			if one.ClassName == "ProximityPrompt" and one.ObjectText == text then
				table.insert(list, one)
			end
		end
		return list
	end

	local seeds = { 3, 8 }
	for round = 1, 2 do
		local function say(rule: string): string
			return `round {round}: {rule}`
		end
		told, all, noises, secrets, walls, beasts, lulled, downs, prey, catch, tripped = {}, {}, {}, {}, {}, {}, {}, {}, nil, nil, 0
		ledger.items, floor = {}, {}
		local seed = seeds[round]
		local map = Rooms.Build(CF.new(0, DECK, 0), seed, { finds = { "LastBand", "LateGuest" } }, "Cruise")
		map.folder.Parent = here.workspace
		Floor.Deck = map.deck
		local plan, net = map.plan, map.plan.ship
		now = { row = Places.List.Cruise, map = map, spots = {}, gates = {}, random = Random.new(round), reward = 1, now = clock, seed = seed, lasts = 900 }
		local gold = storage.Spawn("CruiseTreasure", 300, CF.new(-30, DECK + 0.4, 60))
		act.load(now)
		local state: any = now.ship
		grid = state.floor
		now.opened = clock
		local one, two = crew(0, 6), crew(3, 6)
		pass(0.2)
		local opened = state.opened
		local function till(t: number)
			pass(math.max(0, opened + t - clock))
		end
		check(say("a real ship"), net ~= nil and net.safe and net.wheel and #net.pumps == 2)
		check(say("the treasure is in the safe"), floor[gold.id].Y < -400 and state.gold == gold.id)

		-- Where there is room to slide, on every deck. side: to which one it goes.
		local function room(deckIndex: number, side: number, long: number): (number, number)
			local random = Random.new(seed + deckIndex)
			for _ = 1, 60000 do
				local x, z = random:NextInteger(-85, 85) * 2, random:NextInteger(10, 170) * 2 + deckIndex * Cruise.Deck
				local fine = true
				for far = -2, long, 2 do
					fine = fine and Grid.open(grid, x + side * far, z) and Cruise.free(net, x + side * far, z) and Grid.open(grid, x + side * far, z + 2) and Grid.open(grid, x + side * far, z - 2)
				end
				if fine then
					return x, z
				end
			end
			check(say(`room to slide on deck {deckIndex}`), false)
			return 0, 300
		end
		local side = state.home:GetAttribute("S1")
		check(say("screens know the first side"), side == Cruise.side(seed, 1))
		local things: { any } = {}
		for index = 0, 2 do
			local x, z = room(index, side, 26)
			local item = storage.Spawn(light, 10, CF.new(0, 0, 0))
			storage.Return(item.id, map.place(V.new(x, -0.1, z)).Position)
			table.insert(things, { id = item.id, x = x, z = z })
		end
		local hx, hz = room(0, side, 26)
		local big = storage.Spawn(heavy, 90, CF.new(0, 0, 0))
		storage.Return(big.id, map.place(V.new(hx, -0.1, hz)).Position)
		local near = storage.Spawn(light, 10, CF.new(0, 0, 0))
		storage.Return(near.id, map.place(V.new(4, -0.1, 12)).Position)
		local shelf = storage.Spawn(light, 10, CF.new(0, 0, 0))
		storage.Return(shelf.id, map.place(V.new(things[1].x, 4, things[1].z)).Position)
		local bx, bz = room(1, side, 26)
		local beast: any = { x = bx, z = bz, body = 4, power = 2, hunter = { mind = { x = bx, z = bz } } }
		table.insert(beasts, beast)
		local px, pz = room(2, side, 26)
		prey = { mind = { x = px, z = pz } }
		local dx, dz = room(0, side, 26)
		downs = { { at = map.place(V.new(dx, 1, dz)).Position } }
		catch = { at = map.place(V.new(dx, 1.4, dz)).Position }

		-- The warning, and the swell
		till(39)
		check(say("nothing moves yet"), not heard("CruiseSwell", one) and Floor.map(floor[things[1].id]) == things[1].x)
		till(41)
		check(say("a warning for everybody"), heard("CruiseSwell", one) and heard("CruiseSwell", two))
		till(45.1)
		local shut = 0
		for shift in now.gates do
			shut += 1
			check(say("only doors on the lower side"), plan.shifts[shift].wall.x * side > 0)
		end
		check(say(`some doors fall shut: {shut}`), shut >= 1)
		till(46)
		local first = math.abs(Floor.map(floor[things[1].id]) - things[1].x)
		local heavier = math.abs(Floor.map(floor[big.id]) - hx)
		check(say(`things slide at about fourteen: {math.round(first * 10) / 10}`), first > 9 and first < 16)
		check(say(`and heavy ones faster: {math.round(heavier * 10) / 10}`), heavier > first + 1)
		till(52.5)
		for index, thing in things do
			local x, z = Floor.map(floor[thing.id])
			check(say(`deck {index}: far to the lower side and still on it`), (x - thing.x) * side > 20 and math.abs(z - thing.z) < 0.1)
			check(say(`deck {index}: on the floor, not in a wall`), math.abs(floor[thing.id].Y - 0.5 - map.place(V.new(x, -0.1, z)).Position.Y) < 0.1 and Grid.open(grid, x, z) and Cruise.free(net, x, z))
		end
		check(say("nothing near the capsule"), math.abs(Floor.map(floor[near.id]) - 4) < 0.1)
		check(say("nor on a table"), math.abs(Floor.map(floor[shelf.id]) - things[1].x) < 0.1)
		check(say("hunters slide"), (beast.x - bx) * side > 20)
		check(say("the thing to catch too"), (prey.mind.x - px) * side > 20)
		check(say("whoever is down, and what was put down"), (Floor.map(downs[1].at) - dx) * side > 20 and (Floor.map(catch.at) - dx) * side > 20 and downs[1].at.Y == map.place(V.new(dx, 1, dz)).Position.Y)
		check(say("the doors open again"), next(now.gates) == nil)
		local lies = Floor.map(floor[big.id])
		pass(3)
		check(say("then all is still"), Floor.map(floor[big.id]) == lies)

		-- The safe went all the way if it was the right wave.
		local safe = net.safe
		local starts = -safe.mark * safe.run
		local function expect(at: number, way: number): number
			return if way * at > 0 then at else -at
		end
		local at = expect(starts, side)
		check(say("the safe is where the swell sent it"), state.at == at and state.rolls == nil)
		local solids = 0
		for rect in walls do
			solids += if rect.w == Cruise.Safe.w and rect.d == Cruise.Safe.d then 1 else 0
			check(say("and blocks only where it stands"), rect.w ~= Cruise.Safe.w or rect.x == safe.x + at)
		end
		check(say("once"), solids == 1)

		-- Steer it away from the mark, and then onto it.
		local wheel = buttons(map.folder, "The wheel")[1]
		wheel.Triggered:Fire(two)
		check(say("nobody steers from far away"), not heard("CruiseWheel"))
		local function steer(number: number, want: number)
			if state.home:GetAttribute(`S{number}`) ~= want then
				stand(one, net.wheel.x, net.wheel.z)
				pass(0.7)
				wheel.Triggered:Fire(one)
				check(say("the wheel turns the next swell"), heard("CruiseWheel") and state.home:GetAttribute(`S{number}`) == want)
			end
		end
		pass(0.2)
		check(say("screens know the next side early"), state.home:GetAttribute("S2") ~= nil)
		steer(2, -safe.mark)
		stand(one, 0, 6)
		till(98)
		local dial = buttons(map.folder, "The ship's safe")[1]
		local function reach(player: any)
			stand(player, safe.x + state.at, safe.z + Cruise.Safe.d / 2 + 2)
			pass(0.7)
		end
		reach(one)
		dial.Triggered:Fire(one)
		check(say("it stays shut away from the mark"), heard("CruiseSafeShut", one) and not state.open and state.at == -safe.mark * safe.run)
		steer(3, safe.mark)
		stand(one, 0, 6)
		till(142.6)
		check(say("the right wave brings it to the mark"), Cruise.opens(state.at, safe.mark, safe.run) and state.at == safe.mark * safe.run)
		dial.Triggered:Fire(two)
		check(say("not from far away"), not state.open)
		reach(one)
		dial.Triggered:Fire(one)
		check(say("click"), state.open and heard("CruiseSafeOpen") and floor[gold.id].Y > -20)
		local gx, gz = Floor.map(floor[gold.id])
		check(say("the treasure lies beside it"), Grid.open(grid, gx, gz) and math.abs(gz - safe.z) < 7)
		local value = #storage.Lying()
		dial.Triggered:Fire(one)
		check(say("only once"), #storage.Lying() == value)

		-- The horn
		local rope = buttons(map.folder, "The ship's horn")[1]
		stand(one, net.rope.x, net.rope.z)
		pass(0.7)
		table.clear(noises)
		rope.Triggered:Fire(one)
		pass(1)
		local loud = nil :: any
		for _, noise in noises do
			loud = if noise.kind == "Horn" then noise else loud
		end
		check(say("everybody hears the horn"), heard("CruiseHorn") and loud and loud.loud * loud.carries > 1000)
		check(say("and nothing else"), creatures.Louder(0, 0) == Cruise.Horn.other)
		pass(0.7)
		rope.Triggered:Fire(one)
		check(say("it needs a rest"), heard("CruiseHoarse", one))
		pass(10)
		check(say("ten seconds later all is normal"), creatures.Louder(0, 0) == 1)

		-- The chandelier
		stand(two, net.hall.x, net.hall.z)
		pass(0.3)
		remote.OnServerEvent:Fire(two, "Lamp")
		check(say("not from the ballroom floor"), two:GetAttribute("Lamp") == nil)
		local function dangle(player: any, number: number)
			local t = clock - opened
			local ax, az, up = Cruise.seat(Cruise.swing(t, state.home:GetAttribute(`S{math.max(1, t // 45)}`)), number)
			player.Character:PivotTo(CF.new(map.place(V.new(net.hall.x + ax, up, net.hall.z + az)).Position))
		end
		dangle(two, 2)
		pass(0.2)
		dangle(two, 2)
		remote.OnServerEvent:Fire(two, "Lamp")
		check(say("from the ring it holds"), two:GetAttribute("Lamp") == 2 and two:GetAttribute("Ride") == "Chandelier")
		check(say("nobody looks up"), creatures.Unseen(beast.hunter.mind, { id = two.UserId, x = 0, z = 0 }) == true and not creatures.Unseen(beast.hunter.mind, { id = one.UserId, x = 0, z = 0 }))
		for _ = 1, 20 do
			dangle(two, 2)
			pass(0.1)
		end
		check(say("as long as they stay"), two:GetAttribute("Lamp") == 2)
		stand(two, 0, 6)
		pass(3)
		check(say("whoever is long gone rides no more"), two:GetAttribute("Lamp") == nil and two:GetAttribute("Ride") == nil and next(state.seats) == nil)
		dangle(two, 1)
		pass(0.2)
		dangle(two, 1)
		remote.OnServerEvent:Fire(two, "Lamp")
		pass(0.2)
		map.ship.lights:SetAttribute("Falls", 1)
		pass(0.2)
		check(say("nobody rides what falls"), two:GetAttribute("Lamp") == nil)
		stand(two, 0, 6)

		-- The leak. Both pumps are idle before there is any water.
		local pumps = buttons(map.folder, "Pump")
		check(say("water after three minutes, and not before"), #pumps == 2 and (clock - opened >= 180 or (not pumps[1].Enabled and not heard("CruiseAnkle"))))
		till(200)
		check(say("then it says so"), heard("CruiseAnkle") and pumps[1].Enabled and pumps[2].Enabled)
		local wx, wz = room(net.lower, 1, 20)
		stand(one, wx, wz)
		pass(0.2)
		check(say("a third slower down there"), one:GetAttribute("Wade") == Cruise.Leak.pace and two:GetAttribute("Wade") == nil)
		check(say("hunters as well"), creatures.Drag(wx, wz) == Cruise.Leak.pace and creatures.Drag(0, 20) == 1)
		local crate = storage.Spawn(heavy, 50, CF.new(0, 0, 0))
		storage.Return(crate.id, map.place(V.new(wx + 4, -0.1, wz)).Position)
		one.Character:FindFirstChild("HumanoidRootPart").AssemblyLinearVelocity = V.new(-10, 0, 0) -- along X of the map
		pass(0.5)
		one.Character:FindFirstChild("HumanoidRootPart").AssemblyLinearVelocity = V.zero
		local cx = Floor.map(floor[crate.id])
		check(say(`one alone pushes what is heavy: {math.round(cx - wx - 4)}`), cx - wx - 4 > 0.5)
		local function pumped(index: number)
			stand(one, net.pumps[index].x, net.pumps[index].z)
			pass(0.7)
			pumps[index].Triggered:Fire(one)
		end
		pumps[1].Triggered:Fire(two)
		check(say("nobody pumps from afar"), not heard("CruisePumpOne"))
		pumped(1)
		check(say("one pump is half the work"), heard("CruisePumpOne") and not state.pumped and not pumps[1].Enabled)
		pumped(2)
		check(say("two are all of it"), heard("CruiseDry") and state.pumped ~= nil)
		pass(5)
		stand(one, wx, wz)
		pass(0.2)
		check(say("dry"), one:GetAttribute("Wade") == nil and creatures.Drag(wx, wz) == 1)
		pass(121)
		check(say("two minutes later both pumps wait again"), state.pumped == nil and pumps[1].Enabled and pumps[2].Enabled)

		-- The buffet, and the guest in 217
		local tray = state.tray
		check(say("one dome has the breakfast"), tray and map.ship.domes[tray]:GetAttribute("Dish") == "Tray")
		local function dome(player: any, index: number)
			local spot = net.domes[index]
			stand(player, spot.x, spot.z, 0)
			pass(0.7)
			state.prompts.Dome[index].Triggered:Fire(player)
		end
		local held = storage.Spawn(light, 5, CF.new(0, 20, 0))
		Ledger.grab(ledger, held.id, one.UserId, 1)
		dome(one, tray)
		check(say("the tray needs both hands"), heard("CruiseTray", one) and not one:GetAttribute("Tray"))

		-- The little lift sends what is in the hand to the other deck.
		local from = net.lift[1]
		stand(one, from.x, from.z)
		pass(0.7)
		local lifts = buttons(map.folder, "Dumb waiter")
		lifts[1].Triggered:Fire(one)
		check(say("ding"), heard("CruiseWaiter", one) and not storage.Held(one) and floor[held.id].Y < -400)
		for _ = 1, 60 do -- it may slide away as soon as it has arrived
			if floor[held.id].Y < -400 then
				pass(0.1)
			end
		end
		local lx, lz = Floor.map(floor[held.id])
		print(lx, lz, net.lift[2].x, net.lift[2].z, net.lift[2].turn, state.phase, floor[held.id].Y, from.x, from.z)
check(say("it arrives on the other deck"), (lx - net.lift[2].x) ^ 2 + (lz - net.lift[2].z) ^ 2 < 36)
		pass(8)
		lifts[1].Triggered:Fire(one)
		check(say("with empty hands nothing happens"), heard("CruiseWaiterEmpty", one))

		local door = buttons(map.ship.guest, "Cabin 217")[1]
		local function knock(player: any)
			stand(player, net.guest.x, net.guest.z)
			pass(0.7)
			door.Triggered:Fire(player)
		end
		knock(one)
		check(say("not without breakfast"), heard("CruiseNoTray", one))
		check(say("the guest is found"), table.find(secrets, "FindLateGuest") ~= nil)
		dome(one, tray)
		check(say("the tray is taken"), one:GetAttribute("Tray") == true and state.holder == one and not state.prompts.Dome[tray].Enabled)
		one:SetAttribute("Frozen", true)
		pass(0.2)
		one:SetAttribute("Frozen", nil)
		check(say("and goes back when it is dropped"), not one:GetAttribute("Tray") and heard("CruiseTrayGone", one) and state.prompts.Dome[tray].Enabled)
		dome(one, tray)
		local before = #storage.Lying()
		knock(one)
		check(say("he tips, generously"), heard("CruiseTip") and #storage.Lying() == before + 2 and not one:GetAttribute("Tray") and not door.Enabled)
		local seen: { [string]: boolean } = {}
		for i, model in map.ship.domes do
			if i ~= tray then
				dome(one, i)
				local dish = model:GetAttribute("Dish")
				seen[dish] = true
				check(say("every dome says what it was"), heard("CruiseDish" .. dish, one) and not state.prompts.Dome[i].Enabled)
				if dish == "Fast" then
					check(say("jelly makes fast"), one:GetAttribute("Buffet") > clock + 25)
				elseif dish == "Quiet" then
					pass(0.2)
					check(say("milk makes quiet"), one:GetAttribute("Hushed") == 10)
				end
			end
		end
		pass(31)
		check(say("for thirty seconds"), one:GetAttribute("Buffet") == nil and one:GetAttribute("Milk") == nil and one:GetAttribute("Hushed") == nil)

		-- Swans
		stand(one, net.swans[1].x, net.swans[1].z)
		pass(0.2)
		check(say("standing among swans is no cover"), not creatures.Overlooked(one))
		one:SetAttribute("Gait", "Sneak")
		pass(0.2)
		check(say("crouching is"), creatures.Overlooked(one) and heard("CruiseSwans", one) and not creatures.Overlooked(two))
		map.homes[net.swans[1].thing]:SetAttribute("Broken", 1)
		pass(0.2)
		check(say("as long as they stand"), #net.swans > 1 or not creatures.Overlooked(one))
		one:SetAttribute("Gait", nil)

		-- Portholes
		local hole = net.portholes[1]
		stand(two, hole.x, hole.z + (if hole.z > 300 then -4 else 4))
		smash.Broke(hole.x, hole.z, false)
		check(say("a porthole breaks"), map.ship.holes[1]:GetAttribute("Broken") ~= nil and heard("CruiseSpray", two))
		local before_ = tripped
		pass(2)
		check(say("hunters slip there, but not all the time"), tripped - before_ >= 1 and tripped - before_ <= #net.portholes)

		-- The band
		local play = buttons(map.ship.stage, "The empty chair")[1]
		stand(two, net.stage.x, net.stage.z)
		pass(0.7)
		check(say("the band is found"), table.find(secrets, "FindLastBand") ~= nil)
		play.PromptButtonHoldBegan:Fire(two)
		check(say("they play along"), map.ship.stage:GetAttribute("Plays") == two.UserId)
		play.PromptButtonHoldEnded:Fire(two)
		check(say("and stop too early"), heard("CruiseBandOff", two) and map.ship.stage:GetAttribute("Plays") == nil)
		local x0, z0 = room(0, 1, 6)
		beast.x, beast.z = x0, z0
		table.insert(beasts, { x = bx, z = bz, body = 4, power = 2, hunter = { mind = { x = bx, z = bz } } })
		play.Triggered:Fire(two)
		pass(2)
		local other = false
		for _, spot in lulled do
			other = other or spot.z > 380
		end
		check(say("hunters of that deck sway"), heard("CruiseEncore") and #lulled > 5 and not other)
		local count = #lulled
		pass(16)
		local later = #lulled
		pass(1)
		check(say("for fifteen seconds"), later > count and #lulled == later)

		-- A late joiner, a leaver with the tray or on the chandelier, and the end
		local three = crew(3, 9)
		pass(0.5)
		check(say("a late joiner is one of them"), three:GetAttribute("Wade") == nil and state.home:GetAttribute("Opened") == opened)
		map.ship.lights:SetAttribute("Falls", nil)
		dangle(three, 3)
		pass(0.2)
		dangle(three, 3)
		remote.OnServerEvent:Fire(three, "Lamp")
		check(say("they hang on"), three:GetAttribute("Lamp") == 3)
		here.quit(three)
		pass(0.2)
		check(say("their seat is free again"), next(state.seats) == nil)
		now.lasts = clock - opened + 20
		pass(45)
		check(say("no door falls shut at the very end"), next(now.gates) == nil)
		dangle(one, 1)
		pass(0.2)
		dangle(one, 1)
		remote.OnServerEvent:Fire(one, "Lamp")
		act.unload(now)
		for _, player in { one, two } do
			for _, name in { "Wade", "Hushed", "Ride", "Lamp", "Buffet", "Milk", "Tray", "Folded" } do
				check(say(`{name} is gone at the end`), player:GetAttribute(name) == nil)
			end
		end
		check(say("and every hook"), not creatures.Drag and not creatures.Louder and not creatures.Overlooked and not creatures.Unseen and not smash.Broke and not smash.Landed and now.ship == nil)
		remote.OnServerEvent:Fire(one, "Lamp")
		here.heartbeat:Fire(1)
		act.step(now, clock + 1)
		check(say("nothing goes on"), one:GetAttribute("Lamp") == nil)
		map.folder:Destroy()
		here.quit(one)
		here.quit(two)
	end
	check(table.concat(here.errors, "; "), #here.errors == 0)
	return if #failed == 0 then `PASS cruise ({checks} checks)` else `{checks} checks, {#failed} failed. FAILED {table.concat(failed, "; ")}`
end
