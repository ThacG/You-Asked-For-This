--!strict
-- The swimming pool: its rules, then what the server does on a real building with pretend players, twice in a row: water, things that float
-- home, slides, waves, the plug, the whistle, the sauna, the duck, wet feet, both finds, cheats, leavers, late joiners and the clean-up.
-- What its maps have to keep is in pool-maps, how it is built in pool-build, and both ends of the line in pool-client.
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
	local Pool = here.load("src/run/shared/Pool.luau")

	-- The rules -------------------------------------------------------------------------------------------------------
	check("full without a plug", Pool.level(nil) == 1 and Pool.level(0) == 1)
	check("empty after five seconds, until fifty", Pool.level(5) == 0 and Pool.level(49.9) == 0 and Pool.level(60) == 0.5 and Pool.level(70) == 1)
	check("the door is open while it is dry, and a little longer", not Pool.open(nil) and not Pool.open(4) and Pool.open(5) and Pool.open(56) and not Pool.open(58))
	check("when the door closes the water is not yet over anybody's head", -Pool.surface(Pool.level(Pool.Plug.dry + Pool.Plug.leave)) > Pool.Basin.deep - 5.3)
	check("the first wave after forty seconds", Pool.wave(39) == nil and Pool.wave(41) == "Bell" and Pool.wave(45) == "Run" and Pool.wave(53) == nil)
	check("then every seventy", select(3, Pool.wave(111)) == 2 and Pool.wave(109) == nil and Pool.wave(111) == "Bell" and Pool.wave(115) == "Run")
	check("no waves in an empty pool", Pool.now(45, 10) == nil and Pool.now(45, 69.5) == "Run" and Pool.now(45) == "Run")
	check("one in three slower", math.abs(Pool.Wade - 2 / 3) < 0.01)
	check("runners fly, walkers do not", Pool.Slide.run > 16 and Pool.Slide.run < 21)
	check("the duck stands still when nothing drifts", Pool.drifted(7, 5, false, 90) == 7 and Pool.drifted(7, 5, true, 15) == 7 + 10 * Pool.Duck.pace)

	-- The words -------------------------------------------------------------------------------------------------------
	local Blanks = require(run.Blanks)
	local found: { [string]: number } = {}
	for kind, rows in Blanks.Things do
		for _, row in rows do
			for _, word in row.words or {} do
				found[word] = (found[word] or 0) + (if kind == "Place" and row.id == "Pool" then 1 else 100)
			end
		end
	end
	for _, word in { "pool", "swimmingpool", "waterpark", "waterslide", "sauna" } do
		check(`{word} means the swimming pool and nothing else`, found[word] == 1)
	end

	-- The server's part -----------------------------------------------------------------------------------------------
	local Places, RunConfig = here.load("src/run/shared/Places.luau"), here.load("src/run/shared/RunConfig.luau")
	local Ledger = here.load(base .. "Ledger.luau")
	local DECK = 10 -- the capsule does not stand at height 0
	local told, all, noises, secrets = {} :: { any }, {} :: { any }, {} :: { any }, {} :: { string }
	local beasts, prey, stuck, dunked, moved = {} :: { any }, nil :: any, {} :: { [any]: number }, {} :: { [any]: any }, nil :: any
	local downs, catch = {} :: { any }, nil :: any
	local ledger = Ledger.new(RunConfig)
	local floor = {} :: { [number]: any }
	here.load(base .. "Body.luau")
	here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, DECK, 0), Origin = CF.new(0, DECK, -10), Contains = function(at)
		return at.Z < 0
	end })
	local function refloat(list: { any }, way: any)
		for _, one in list do
			local to, exact = way(one.at)
			if to then
				one.at = V.new(to.X, if exact then to.Y + one.rise else DECK + one.rise, to.Z)
				one.exact = exact
			end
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
		Lift = function(one, x, z, high)
			for _, beast in beasts do
				if beast.hunter == one then
					beast.x, beast.z, beast.over = x, z, high
				end
			end
			if one == prey then
				one.mind.x, one.mind.z = x, z
			end
		end,
		Dunk = function(one, x, z, seconds)
			dunked[one] = { x = x, z = z, seconds = seconds }
			for _, beast in beasts do
				if beast.hunter == one then
					beast.x, beast.z = x, z
				end
			end
		end,
		Move = function(x, z)
			moved = { x = x, z = z }
			prey.mind.x, prey.mind.z = x, z
			return true
		end,
		Drift = function(one, dx, dz)
			for _, beast in beasts do
				if beast.hunter == one then
					beast.x += dx
					beast.z += dz
				end
			end
		end,
		Stick = function(one, seconds)
			stuck[one] = math.max(stuck[one] or 0, seconds)
		end,
		Noise = function(kind, _, loud, by)
			table.insert(noises, { kind = kind, loud = loud, by = by })
		end,
	}
	here.stand(base .. "Services/CreatureService.luau", creatures)
	local smash: any = {}
	here.stand(base .. "Services/SmashService.luau", smash)
	here.stand(base .. "Tally.luau", { secret = function(_, id)
		table.insert(secrets, id)
	end })
	here.stand("src/run/shared/LootArt.luau", { ready = function()
		return true
	end })
	local remote = here.make("RemoteEvent", "Pool")
	here.stand(base .. "Services/StateService.luau", { Pool = remote, Tell = function(player, why, detail)
		table.insert(told, { who = player, why = why, detail = detail })
	end })
	local storage: any = {}
	local function high(id: number): number
		return if RunConfig.Loot[ledger.items[id].kind].heavy then 4 else 1
	end
	function storage.Lying()
		local list = {}
		for _, item in ledger.items do
			if item.place == "World" and floor[item.id] then
				table.insert(list, { id = item.id, position = floor[item.id], heavy = RunConfig.Loot[item.kind].heavy == true })
			end
		end
		return list
	end
	function storage.Ledger()
		return ledger
	end
	function storage.High(id)
		return high(id)
	end
	function storage.At(id)
		local item = ledger.items[id]
		return if item and item.place == "World" then floor[id] else nil
	end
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
	function storage.Lose(id, at, slot)
		local item = Ledger.drop(ledger, id, slot)
		floor[item.id] = at.Position
		return true
	end
	here.stand(base .. "Services/StorageService.luau", storage)
	local water = { fills = 0 }
	local ground = here.make("Terrain", "Terrain", here.workspace)
	;(ground :: any).FillBlock = function()
		water.fills += 1
	end
	local Rooms, Floor = here.load(base .. "Maps/Rooms.luau"), here.load(base .. "Floor.luau")
	local act = here.load(base .. "PoolActs.luau")({
		toMap = Floor.map,
		everybody = function(why, detail)
			table.insert(all, { why = why, detail = detail })
		end,
		refloat = function(way)
			if catch then
				refloat({ catch }, way)
			end
		end,
	}).Slides

	local id, clock = 0, 0
	local now: any
	local function spot(player: any, x: number, low: number, z: number) -- low: their feet over the deck, on the map of the ground floor
		player.Character:PivotTo(CF.new(-x, DECK + low + 3, z))
	end
	local function crew(x: number, z: number): any
		id += 1
		local player = here.join(id, `p{id}`, V.new(0, DECK + 3, 14))
		local root, humanoid = player.Character:FindFirstChild("HumanoidRootPart"), player.Character:FindFirstChildOfClass("Humanoid")
		root.Size, root.AssemblyLinearVelocity = V.new(2, 2, 1), V.zero
		humanoid.HipHeight, humanoid.JumpHeight = 2, 7.2
		spot(player, x, 0, z)
		return player
	end
	local function where(player: any): (number, number, number)
		local at = player.Character:FindFirstChild("HumanoidRootPart").Position
		return -at.X, at.Y - DECK - 3, at.Z
	end
	local function heard(why: string, who: any?): boolean
		for _, one in if who then told else all do
			if one.why == why and (not who or one.who == who) then
				return true
			end
		end
		return false
	end
	local function pass(seconds: number, each: ((number) -> ())?)
		for _ = 1, math.floor(seconds * 10 + 0.5) do
			here.run(0.1)
			clock = here.now
			now.now = clock
			if each then
				each(0.1)
			end
			for _ = 1, 3 do
				here.heartbeat:Fire(1 / 30)
			end
			act.step(now, clock)
		end
	end
	local function button(home: any, text: string): any
		for _, one in home:GetDescendants() do
			if one.ClassName == "ProximityPrompt" and one.ObjectText == text then
				return one
			end
		end
		return nil
	end

	local seeds = { 3, 8 }
	for round = 1, 2 do
		local function say(rule: string): string
			return `round {round}: {rule}`
		end
		told, all, noises, secrets, beasts, stuck, dunked, downs, prey, catch, moved = {}, {}, {}, {}, {}, {}, {}, {}, nil, nil, nil
		ledger.items, floor = {}, {}
		local map = Rooms.Build(CF.new(0, DECK, 0), seeds[round], { finds = { "PoolDiver", "LostKey" } }, "Pool")
		map.folder.Parent = here.workspace
		Floor.Deck = map.deck
		local plan, net = map.plan, map.plan.pool
		local state: any
		now = { row = Places.List.Pool, map = map, spots = {}, random = Random.new(round), reward = 1, now = clock, seed = seeds[round] }
		local gold = storage.Spawn("PoolTreasure", 300, CF.new(-20, DECK + 0.5, 30))
		act.load(now)
		state = now.pool
		now.opened = clock
		local b = net.basin
		local one, two = crew(0, 6), crew(3, 6)
		pass(0.5)
		local opened = state.opened

		-- What is there from the start
		local deep, pumped = 0, 0
		for item in state.pins do
			local at = floor[item]
			local x, z = -at.X, at.Z
			check(say("gifts at the bottom"), at.Y - DECK < -Pool.Basin.deep + 2)
			if Pool.within(net.pump, x, z, 0) then
				pumped += 1
			elseif Pool.within(b, x, z, 0) then
				deep += 1
			end
		end
		check(say("three in the basin, one behind the door"), deep == 3 and pumped == 1)
		check(say("the treasure sits on a ring in the middle"), math.abs(-floor[gold.id].X - b.x) < 3 and math.abs(floor[gold.id].Z - b.z) < 6 and state.ring and math.abs(state.ring.Position.Y - DECK) < 1)
		check(say("the pump room is shut"), map.pool.door.CanCollide ~= false and not map.pool.door:GetAttribute("Open"))
		check(say("nothing on dry ground"), one:GetAttribute("Wade") == nil and one:GetAttribute("Wet") == nil and one:GetAttribute("Hushed") == nil)

		-- Water
		local canal = net.canals[#net.canals]
		for _, each in net.canals do
			if each.long > canal.long and not Pool.within(b, each.x, each.z, 6) then
				canal = each
			end
		end
		spot(one, canal.x, -1.4, canal.z)
		pass(0.3)
		check(say("knee-deep is a third slower"), one:GetAttribute("Wade") == Pool.Wade)
		check(say("and hides the steps"), one:GetAttribute("Hushed") == 20)
		check(say("monsters wade too"), creatures.Drag(canal.x, canal.z) == Pool.Wade and creatures.Drag(0, 4) == 1 and creatures.Ground(canal.x, canal.z) == -1.4)
		local sideX, sideZ = canal.x + canal.dz * 7, canal.z + canal.dx * 7
		spot(one, sideX, 0, sideZ)
		pass(0.3)
		check(say("out of it"), one:GetAttribute("Wade") == nil and one:GetAttribute("Hushed") == nil and one:GetAttribute("Wet") ~= nil)
		pass(3, function(dt)
			sideX += canal.dx * 5 * dt
			sideZ += canal.dz * 5 * dt
			spot(one, sideX, 0, sideZ)
		end)
		local marks = 0
		for i = 1, 400 do
			marks += if state.marks:GetAttribute(tostring(i)) then 1 else 0
		end
		check(say(`wet feet leave prints, {marks}`), marks >= 2)
		local mind = { x = sideX - canal.dx * 12, z = sideZ - canal.dz * 12 }
		check(say("a hunter finds them"), creatures.Track(mind) ~= nil)
		pass(13)
		check(say("dry after twelve seconds, and the prints too"), one:GetAttribute("Wet") == nil and next(state.prints.slots) == nil and creatures.Track({ x = sideX, z = sideZ }) == nil)

		-- A heavy thing floats, and one alone pushes it all the way home.
		local heavy, light = nil :: string?, nil :: string?
		for kind, row in RunConfig.Loot do
			if row.heavy and not row.place then
				heavy = heavy or kind
			elseif not row.heavy and kind:sub(1, 4) ~= "Tool" then
				light = light or kind
			end
		end
		local crate = storage.Spawn(heavy, 200, CF.new(0, 0, 0))
		local first = canal
		storage.Return(crate.id, V.new(-(first.a.x + first.dx * 6), DECK - 0.1, first.a.z + first.dz * 6))
		pass(1)
		local low = floor[crate.id].Y - DECK - 2
		check(say(`it lies in the water, not on it and not under it: {math.round(low * 100) / 100}`), low > -1.5 and low < -0.9)
		local start, t = clock, 0
		while clock - start < 90 and not heard("PoolHome") do -- an honest push from behind, along the way the canals lead
			local at = floor[crate.id]
			local x, z = -at.X, at.Z
			local dx, dz = Pool.flow(net, x, z)
			spot(one, x - dx * 3.4, -1.4, z - dz * 3.4)
			pass(0.1)
			t += 1
			if t == 20 then
				check(say("no slower behind it than on land"), one:GetAttribute("Wade") == nil)
			end
		end
		check(say("pushed home"), heard("PoolHome"))
		check(say("it stands on the floor beside the canal, close to the door"), math.abs(floor[crate.id].Y - DECK - 1.9) < 0.2 and floor[crate.id].Z < 30 and Pool.depth(net, -floor[crate.id].X, floor[crate.id].Z) == 0)

		-- Too heavy to swim with
		spot(one, 0, 0, 6)
		pass(0.3)
		told = {}
		local held = Ledger.add(ledger, heavy, 100)
		Ledger.grab(ledger, held.id, two.UserId, 1)
		spot(two, b.x + 10, -3, b.z + 10)
		pass(0.3)
		check(say("nobody swims with a heavy thing"), heard("PoolFloats", two) and held.place == "World")
		pass(2)
		check(say("it floats"), floor[held.id].Y - DECK > -3)
		check(say("gifts stay below until somebody takes them"), next(state.pins) ~= nil and floor[next(state.pins)].Y - DECK < -12)

		-- Breath
		told = {}
		spot(two, b.x + 10, -13, b.z + 10)
		pass(24)
		check(say("25 seconds are fine"), not heard("PoolCough", two))
		pass(1.5)
		local _, feet = where(two)
		check(say("then up, coughing, and alive"), heard("PoolCough", two) and feet > -4 and two:GetAttribute("Cough") and two.Character:FindFirstChildOfClass("Humanoid").Health == 100)

		-- Waves: wait for the next ones
		told, noises = {}, {}
		local raft = storage.Spawn(light, 20, CF.new(0, 0, 0))
		storage.Return(raft.id, V.new(-(b.x + 5), DECK, b.z + 8))
		spot(two, b.x, -2.4, b.z + 16)
		while Pool.now(here.now + 1000 - opened) ~= "Bell" do
			pass(0.1)
		end
		pass(0.3)
		check(say("the bell is heard"), heard("PoolBell", two) and noises[1] and noises[1].kind == "Bell" and noises[1].loud == 90)
		local wader = { hunter = { mind = {} }, x = b.x, z = b.z - b.d / 2 + 6, body = 2 }
		beasts = { wader }
		while Pool.now(here.now + 1000 - opened) ~= "Run" do
			pass(0.1)
		end
		local from, wading = floor[raft.id].Z, { x = wader.x, z = wader.z }
		-- Two swims against it, one holds on to a ladder, as far as the server lets them.
		local hold = 1
		spot(one, state.holds[hold].x + net.ladders[1].dx * 2, -2.4, state.holds[hold].z + net.ladders[1].dz * 2)
		remote.OnServerEvent:Fire(one, "Hold", hold)
		check(say("held"), one:GetAttribute("HandHold") == hold)
		spot(two, b.x, -2.4, b.z - 12)
		local furthest = 0
		pass(6, function(dt)
			local x, _, z = where(two)
			local dx, dz = Pool.flow(net, x, z)
			furthest = math.max(furthest, z)
			spot(two, x - dx * 14 * dt, -2.4, math.min(b.z + 23, z - dz * 14 * dt)) -- nobody swims that fast up the stream
		end)
		check(say(`nobody swims up the waves, {math.round(furthest - b.z + 12)}`), furthest < b.z + 6)
		check(say("loose things go to the shallow end"), floor[raft.id].Z < from - 20)
		check(say("and so do monsters"), (wader.x - wading.x) ^ 2 + (wader.z - wading.z) ^ 2 > 16)
		pass(4)
		check(say("nobody holds on after it"), one:GetAttribute("HandHold") == nil)
		remote.OnServerEvent:Fire(one, "Hold", hold)
		check(say("nor before the next bell"), one:GetAttribute("HandHold") == nil)
		beasts = {}

		-- Slides ------------------------------------------------------------------------------------------------------
		for index, slide in net.slides do
			local m = slide.mouth
			local function ask(player: any, what: any, number: any, fast: any)
				remote.OnServerEvent:Fire(player, what, number, fast)
			end
			spot(one, 0, 0, 6)
			pass(0.5)
			here.mail = {}
			ask(one, "Slide", index)
			check(say("no slide from far away"), one:GetAttribute("Ride") == nil and #here.post(one, "Pool") == 1)
			pass(0.3)
			for _, nonsense in { "x", 0, 1.5, 99, 0 / 0, -1 } :: { any } do
				ask(one, "Slide", nonsense)
				pass(0.2)
			end
			check(say("nonsense is ignored"), one:GetAttribute("Ride") == nil)
			local top = map.place(V.new(m.x + m.dx, -0.1, m.z + m.dz)).Position
			local root = one.Character:FindFirstChild("HumanoidRootPart")
			for _, fast in { false, true } do
				pass(2)
				here.mail = {}
				one.Character:PivotTo(CF.new(top.X, top.Y + 3.1, top.Z))
				one:SetAttribute("Gait", if fast then "Sprint" else nil)
				pass(0.1)
				ask(one, "Slide", index, true) -- claims a run-up both times
				check(say("down it goes"), one:GetAttribute("Ride") == "Slide" and one:GetAttribute("Slide") == index and one:GetAttribute("SlideFast") == fast)
				local far = 0
				local whole = Pool.whole(slide, fast)
				local seconds = 0
				pass(whole / Pool.Slide.speed + 0.2, function(dt)
					far += Pool.Slide.speed * dt
					seconds += dt
					local x, z, y = Pool.at(slide, math.min(far, whole), fast)
					root.CFrame = CF.new(-x, DECK + y + 2.5, z)
				end)
				local x, _, z = where(one)
				local lx, lz = Pool.at(slide, whole, fast)
				check(say("an honest ride ends where it ends"), one:GetAttribute("Ride") == nil and (x - lx) ^ 2 + (z - lz) ^ 2 < 4 and #here.post(one, "Pool") == 0)
				check(say("it is quick"), seconds < 2.3)
			end
			one:SetAttribute("Gait", nil)
			-- A cheat gets on and walks off somewhere else.
			pass(2)
			one.Character:PivotTo(CF.new(top.X, top.Y + 3.1, top.Z))
			pass(0.1)
			ask(one, "Slide", index, false)
			pass(4, function()
				if one:GetAttribute("Ride") then
					spot(one, 0, 0, 120)
				end
			end)
			local x, y, z = where(one)
			local lx, lz = Pool.at(slide, Pool.whole(slide))
			check(say("nobody gets off on the way"), one:GetAttribute("Ride") == nil and (x - lx) ^ 2 + (z - lz) ^ 2 < 9 and y < 1)
			-- And somebody whose screen hangs comes down as well.
			pass(2)
			one.Character:PivotTo(CF.new(top.X, top.Y + 3.1, top.Z))
			pass(0.1)
			ask(one, "Slide", index, false)
			pass(5)
			x, y, z = where(one)
			check(say("nobody stays up there"), (x - lx) ^ 2 + (z - lz) ^ 2 < 9 and y < 1)

			-- Things, whoever is down, the thing to catch, hunters
			local parcel = storage.Spawn(light, 20, CF.new(0, 0, 0))
			storage.Return(parcel.id, top + V.new(0, 0, 0))
			downs = { { at = top + V.new(0, 0.65, 0), rise = 0.65 } }
			catch = { at = top + V.new(0, 1.3, 0), rise = 0 }
			local hunter = { hunter = { mind = {} }, x = m.x - m.dx, z = m.z - m.dz, body = 2, charging = true }
			beasts = { hunter }
			pass(3)
			local function landed(what: string, at: any, most: number)
				check(say(`{what} arrives at the foot of slide {index}`), (-at.X - lx) ^ 2 + (at.Z - lz) ^ 2 < 36 and at.Y - DECK < most)
			end
			landed("loot", floor[parcel.id], 1.5)
			landed("a downed mate", downs[1].at, 1.5)
			landed("the thing to catch", catch.at, 2)
			check(say("a hunter needs three seconds to get up"), dunked[hunter.hunter] and dunked[hunter.hunter].seconds == 3 and (dunked[hunter.hunter].x - lx) ^ 2 + (dunked[hunter.hunter].z - lz) ^ 2 < 36)
			beasts, downs, catch = {}, {}, nil
			check(say("no sled is left"), next(state.sleds) == nil and #state.lying == 0 and next(state.beasts) == nil and next(state.riders) == nil)
		end

		-- Whoever is down never lies under water, and floats
		downs = { { at = V.new(-b.x, DECK - 9, b.z + 5), rise = 0.65 } }
		pass(0.5)
		check(say("a downed mate floats"), downs[1].at.Y - DECK > -1 and downs[1].exact == true)
		downs = {}

		-- The whistle -------------------------------------------------------------------------------------------------
		told, all, noises, stuck = {}, {}, {}, {}
		for i, thing in plan.things do
			if thing.kind == "LifeguardChair" then
				local blow = button(map.homes[i], "Lifeguard's chair")
				check(say("a button on the chair"), blow ~= nil)
				spot(one, 0, 0, 6)
				blow.Triggered:Fire(one)
				check(say("not from far away"), not heard("PoolWhistle"))
				pass(1)
				spot(one, thing.x + 4, 0, thing.z)
				local swimmer = { hunter = { mind = {} }, x = b.x, z = b.z, body = 2 }
				local dry = { hunter = { mind = {} }, x = 0, z = 6, body = 2 }
				beasts = { swimmer, dry }
				blow.Triggered:Fire(one)
				check(say("everybody hears who it was"), heard("PoolWhistle") and all[#all].detail == "p" .. one.UserId and noises[#noises].loud == 130)
				check(say("hunters in the water stop, others do not"), stuck[swimmer.hunter] == 4 and stuck[dry.hunter] == nil)
				check(say("seated"), one.Character:FindFirstChildOfClass("Humanoid").SeatPart ~= nil)
				local drifts = map.pool.ducks:GetAttribute("Drifts")
				pass(0.3)
				check(say("the duck stops"), drifts == true and map.pool.ducks:GetAttribute("Drifts") == false)
				pass(5)
				check(say("and goes on"), map.pool.ducks:GetAttribute("Drifts") == true)
				all = {}
				spot(one, thing.x + 4, 0, thing.z)
				blow.Triggered:Fire(one)
				check(say("once every forty seconds"), not heard("PoolWhistle") and heard("PoolSoon", one))
				beasts = {}
				break
			end
		end

		-- Towel, sauna ------------------------------------------------------------------------------------------------
		spot(one, canal.x, -1.4, canal.z)
		pass(1)
		for i, thing in plan.things do
			if thing.kind == "TowelRail" and thing.z < 390 then
				spot(one, thing.x, 0, thing.z)
				button(map.homes[i], "Towel rail").Triggered:Fire(one)
				pass(0.3)
				check(say("a towel dries at once"), one:GetAttribute("Wet") == nil and heard("PoolDry", one))
				break
			end
		end
		for i, thing in plan.things do
			if thing.kind == "SaunaHut" then
				local up = thing.z > 390
				local hut = map.place(V.new(thing.x, -0.1, thing.z)) * CF.Angles(0, thing.turn or 0, 0)
				one.Character:PivotTo(hut * CF.new(0, 4.5, -4))
				pass(19)
				check(say("not done yet"), one:GetAttribute("Sauna") == nil)
				pass(1.5)
				check(say(`twenty seconds on the bench, upstairs {up}`), (one:GetAttribute("Sauna") or 0) > here.now + 1000 + 55 and heard("PoolWarm", one))
				button(map.homes[i], "Hot stones").Triggered:Fire(one)
				check(say("steam"), (state.home:GetAttribute("Steam") or 0) > here.now + 1014 and heard("PoolSteam", one))
				local here_, far = { x = thing.x, z = thing.z }, { id = one.UserId, x = thing.x + 18, z = thing.z }
				check(say("nobody sees further than fifteen studs in it, hunters neither"), creatures.Unseen(here_, far) and not creatures.Unseen(here_, { id = one.UserId, x = thing.x + 12, z = thing.z }) and not creatures.Unseen({ x = thing.x + 80, z = thing.z }, { id = one.UserId, x = thing.x + 110, z = thing.z }))
				pass(16)
				check(say("it clears"), not creatures.Unseen(here_, far))
				break
			end
		end

		-- The duck ----------------------------------------------------------------------------------------------------
		local three, four = crew(0, 6), crew(0, 6) -- two who come late
		local function beside(player: any, more: number)
			local x, z = Pool.duck(net, Pool.drifted(state.duck.far, state.duck.at, state.duck.drifts, here.now + 1000))
			spot(player, x + more, 1, z)
		end
		remote.OnServerEvent:Fire(three, "Duck")
		check(say("not from the door"), three:GetAttribute("Duck") == nil)
		pass(0.5)
		local squeaks = map.pool.ducks:GetAttribute("Squeak") or 0
		for _, player in { two, three, four, one } do
			beside(player, 4)
			remote.OnServerEvent:Fire(player, "Duck")
		end
		check(say("three, and no fourth"), two:GetAttribute("Duck") == 1 and three:GetAttribute("Duck") == 2 and four:GetAttribute("Duck") == 3 and one:GetAttribute("Duck") == nil)
		check(say("it squeaks"), map.pool.ducks:GetAttribute("Squeak") == squeaks + 1)
		check(say("from the water it is only a duck"), creatures.Unseen({ x = b.x, z = b.z }, { id = two.UserId, x = b.x + 5, z = b.z }) and not creatures.Unseen({ x = 0, z = 6 }, { id = two.UserId, x = 5, z = 6 }))
		pass(3, function()
			for _, player in { two, three, four } do
				beside(player, 0)
			end
		end)
		check(say("they ride along"), two:GetAttribute("Duck") == 1 and four:GetAttribute("Ride") == "Duck")
		remote.OnServerEvent:Fire(two, "Off")
		check(say("off again"), two:GetAttribute("Duck") == nil and two:GetAttribute("Ride") == nil and state.seats[1] == nil)
		here.quit(three)
		check(say("somebody left, the seat is free"), state.seats[2] == nil and state.who[three] == nil)
		pass(3, function()
			spot(four, 0, 0, 6)
		end)
		check(say("whoever is far away does not sit there"), four:GetAttribute("Duck") == nil)

		-- The plug ----------------------------------------------------------------------------------------------------
		told, all = {}, {}
		local pull = state.pull
		local function bottom(player: any, more: number)
			spot(player, net.plug.x + more, -Pool.Basin.deep, net.plug.z)
		end
		while Pool.now(here.now + 1000 - opened) do
			pass(1)
		end
		for _, player in { one, two, four } do
			spot(player, 0, 0, 6)
		end
		pull.PromptButtonHoldBegan:Fire(one)
		pass(1)
		check(say("nobody pulls from the door"), state.progress == 0 and state.home:GetAttribute("Pulls") == nil)
		bottom(one, 3)
		pull.PromptButtonHoldBegan:Fire(one)
		pass(4)
		check(say("half way after four seconds alone"), math.abs(state.progress - 0.5) < 0.05 and not state.out)
		pull.PromptButtonHoldEnded:Fire(one)
		pass(0.3)
		check(say("letting go starts again"), state.progress == 0)
		bottom(two, -3)
		pull.PromptButtonHoldBegan:Fire(one)
		pull.PromptButtonHoldBegan:Fire(two)
		pass(3.2)
		check(say("three seconds together"), state.out ~= nil and heard("PoolPlug") and pull.Enabled == false)
		local swimmer = { hunter = { mind = {} }, x = b.x, z = b.z + 5, body = 2 }
		beasts, stuck = { swimmer }, {}
		pass(6)
		check(say("dry, and the door stands open"), map.pool.level == 0 and map.pool.door:GetAttribute("Open") == true and map.pool.door.CanCollide == false)
		check(say("whoever swam lies there"), (stuck[swimmer.hunter] or 0) > 0)
		check(say("no wading without water"), one:GetAttribute("Wade") == nil and creatures.Drag(canal.x, canal.z) == 1)
		check(say("the heavy thing lies on the bottom now"), math.abs(floor[held.id].Y - DECK - 2 + Pool.depth(net, -floor[held.id].X, floor[held.id].Z)) < 0.3)
		check(say("the duck waits"), map.pool.ducks:GetAttribute("Drifts") == false)
		check(say("no wave in an empty pool"), one:GetAttribute("HandHold") == nil)
		-- One and a parcel stay in the pump room until it closes, two stands on the bottom.
		local stray = storage.Spawn(light, 20, CF.new(0, 0, 0))
		storage.Return(stray.id, V.new(-net.pump.x, DECK - Pool.Basin.deep, net.pump.z + 4))
		downs = { { at = V.new(-net.pump.x, DECK - Pool.Basin.deep + 0.65, net.pump.z), rise = 0.65 } }
		pass(43, function()
			spot(one, net.pump.x, -Pool.Basin.deep, net.pump.z)
		end)
		pass(1)
		check(say("the water is announced"), heard("PoolFill"))
		pass(7)
		local x, y, z = where(one)
		check(say("nobody is locked in"), map.pool.door.CanCollide == true and y > -0.5 and not Pool.within(net.pump, x, z, 2) and heard("PoolOut", one))
		check(say("and stands on dry ground"), Pool.depth(net, x, z) == 0)
		check(say("nor whoever is down, nor what lay there"), downs[1].at.Y - DECK > 0 and floor[stray.id].Y - DECK > 0)
		local waits = 0
		for item in state.pins do
			waits += if floor[item].Y - DECK < -12 then 1 else 0
		end
		check(say("the good thing waits for the next time"), waits == 4)
		downs = {}
		pass(15)
		check(say("full again"), map.pool.level == 1 and state.out == nil and state.home:GetAttribute("Plug") == nil and pull.Enabled == false)
		pass(46)
		check(say("the plug can be pulled again"), pull.Enabled == true)
		check(say("the real water went along"), water.fills > 20)
		beasts = {}

		-- A wall beside a canal breaks
		local sheets = #state.home:GetChildren()
		smash.Broke(canal.x + canal.dz * 12, canal.z + canal.dx * 12, false)
		check(say("a broken chair spills nothing"), #state.spills == 0)
		smash.Broke(canal.x + canal.dz * 12, canal.z + canal.dx * 12, true)
		check(say("a broken wall does"), #state.spills == 1 and #state.home:GetChildren() == sheets + 1)
		spot(one, canal.x + canal.dz * 12, 0, canal.z + canal.dx * 12)
		pass(0.3)
		check(say("ankle-deep"), one:GetAttribute("Wade") == Pool.Spill.pace and one:GetAttribute("Wet") ~= nil)

		-- Finds -------------------------------------------------------------------------------------------------------
		told, all = {}, {}
		local him = state.diver.part
		spot(two, -him.Position.X, -Pool.Basin.deep, him.Position.Z - 4)
		pass(5)
		check(say("somebody is down there"), table.find(secrets, "FindPoolDiver") and him:GetAttribute("Held") and not heard("PoolDiver"))
		pass(5.5)
		local text = map.folder:GetAttribute("Revealed")
		check(say("ten seconds beside him show the best thing under water"), heard("PoolDiver") and type(text) == "string" and string.find(text, "Goal"))
		pass(21)
		check(say("for twenty seconds"), map.folder:GetAttribute("Revealed") == nil)
		check(say("the key was seen or waits"), state.key ~= nil)
		local ring = state.key.part
		spot(two, -ring.Position.X + 2, -1, ring.Position.Z)
		pass(0.5)
		check(say("the key is found"), table.find(secrets, "FindLostKey"))
		local before = 0
		for _ in ledger.items do
			before += 1
		end
		button(ring, "LOST LOCKER KEY").Triggered:Fire(two)
		check(say("the key"), heard("PoolKey") and state.key == nil)
		pass(1)
		local open
		for i in plan.things do
			local b2 = button(map.homes[i], "Number 74")
			if b2 then
				open = { button = b2, home = map.homes[i], thing = plan.things[i] }
			end
		end
		check(say("one locker fits"), open ~= nil and open.thing.kind == "PoolLockers" and open.home:GetAttribute("Key") ~= nil)
		if open then
			open.button.Triggered:Fire(two)
			check(say("not from far away either"), not heard("PoolLocker"))
			local hook = open.button.Parent.WorldPosition
			two.Character:PivotTo(CF.new(hook.X, hook.Y, hook.Z))
			pass(1)
			open.button.Triggered:Fire(two)
			open.button.Triggered:Fire(two)
			open.home:SetAttribute("Broken", 1)
			local after = 0
			for _ in ledger.items do
				after += 1
			end
			check(say(`it is full, once: {after - before}`), heard("PoolLocker") and after == before + 2 and open.home:GetAttribute("Unlocked") == true)
		end

		-- The treasure taken from its ring
		Ledger.grab(ledger, gold.id, two.UserId, 2)
		pass(0.3)
		check(say("without it the ring is gone"), state.ring == nil)

		-- Somebody leaves on a slide, and the end
		local slide = net.slides[1]
		local top = map.place(V.new(slide.mouth.x, -0.1, slide.mouth.z)).Position
		four.Character:PivotTo(CF.new(top.X, top.Y + 3, top.Z))
		pass(1)
		remote.OnServerEvent:Fire(four, "Slide", 1)
		check(say("on the slide"), state.riders[four] ~= nil)
		here.quit(four)
		pass(0.3)
		check(say("nobody rides on without them"), next(state.riders) == nil)
		pass(2)
		one.Character:PivotTo(CF.new(top.X, top.Y + 3, top.Z))
		pass(0.2)
		remote.OnServerEvent:Fire(one, "Slide", 1)
		act.unload(now)
		for _, player in { one, two } do
			for _, name in { "Wade", "Hushed", "Wet", "Ride", "Slide", "SlideFast", "HandHold", "Duck", "Sauna", "Cough", "Steamed" } do
				check(say(`{name} is gone at the end`), player:GetAttribute(name) == nil)
			end
		end
		check(say("and every hook"), not creatures.Ground and not creatures.Drag and not creatures.Apart and not creatures.Track and not creatures.Unseen and not smash.Broke and now.pool == nil)
		remote.OnServerEvent:Fire(one, "Duck")
		here.heartbeat:Fire(1)
		act.step(now, clock + 1)
		check(say("nothing goes on"), one:GetAttribute("Duck") == nil)
		map.folder:Destroy()
		here.quit(one)
		here.quit(two)
	end
	check(table.concat(here.errors, "; "), #here.errors == 0)
	return if #failed == 0 then `PASS pool ({checks} checks)` else `{checks} checks, {#failed} failed. FAILED {table.concat(failed, "; ")}`
end
