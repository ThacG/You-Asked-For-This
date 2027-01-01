--!strict
-- The airport's rules (belts, lever, board, arches, luggage), then its builder and the server's part of it on the pretend server: two
-- rounds, somebody who leaves, somebody who comes late. What its maps have to keep is in airport-maps.
return function(maze: any, Storeys: any, theatre: any): string
	local checks, failed = 0, {} :: { [string]: number }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass then
			failed[rule] = (failed[rule] or 0) + 1
		end
	end
	local here = theatre(true)
	local base = "src/run/server/"
	local Belts, Airport = here.load("src/run/shared/Belts.luau"), here.load("src/run/shared/Airport.luau")
	local function yes(): boolean
		return true
	end
	local function never(): number
		return 1
	end

	-- A small belt by hand: along x, round a corner, onto a carousel far away.
	local pieces = Belts.pieces(1, { { x = -60, z = 20 }, { x = 0, z = 20 }, { x = 0, z = 60 } }, function()
		return 2
	end)
	check("straight, corner, straight", #pieces == 3 and pieces[2].kind == "Corner" and pieces[2].spin == 1)
	check("the corner has the size of its model", pieces[2].w == 12 and pieces[2].d == 12 and pieces[2].px == -8 and pieces[2].pz == 28)
	local net: any = { hall = 3, x = 0, z = 200, pieces = pieces, holes = {}, belts = {}, out = { dx = 1, dz = 0, side = 7 }, landing = { x = 90, z = 200 } }
	for _, aside in { -3.8, 0, 3.8 } do
		local ride = { x = -59, z = 20 + aside }
		local time, on, last = 0, true, { x = -59, z = 20 + aside }
		while on and time < 30 do
			on = Belts.step(net, ride, 0.05, 1, yes, never)
			check("no jumps on a belt", (ride.x - last.x) ^ 2 + (ride.z - last.z) ^ 2 <= (Belts.Speed * 0.05 + 0.01) ^ 2)
			last = { x = ride.x, z = ride.z }
			time += 0.05
		end
		check("to the end of the belt", ride.z >= 60 and ride.z < 61 and math.abs(ride.x) < 3.9)
		check("at 14 studs a second", math.abs(time - (52 + 8 * math.pi / 2 + 32) / 14) < 0.8)
	end
	local back = { x = 0, z = 59 }
	for _ = 1, 400 do
		if not Belts.step(net, back, 0.05, -1, yes, never) then
			break
		end
	end
	check("the other way round it comes out where it began", back.x <= -60 and back.x > -61 and math.abs(back.z - 20) < 0.5)
	local still = { x = -30, z = 20 }
	check("a belt that stands still carries nothing", Belts.step(net, still, 1, 1, function()
		return false
	end, never) and still.x == -30)
	check("beside a belt nothing moves", not Belts.step(net, { x = -30, z = 25 }, 0.1, 1, yes, never))
	check("near", Belts.near(net, -30, 25, 2) and not Belts.near(net, -30, 25, 0.5) and Belts.near(net, 0, 200, 0) and Belts.near(net, 90, 203, 0))

	-- One in three leaves the carousel, each time it comes by.
	local random, left, laps = Random.new(4), 0, 0
	for _ = 1, 600 do
		local ride, asked = { x = -Belts.Ring.mid, z = 200 } :: any, 0
		for _ = 1, 400 do
			if not Belts.step(net, ride, 0.05, 1, yes, function()
				asked += 1
				return if asked == 1 then random:NextNumber() else 1
			end) then
				break
			elseif asked == 1 and not Belts.onRing(net, ride.x, ride.z) then
				break
			elseif asked > 1 then
				break
			end
		end
		laps += 1
		left += if asked == 1 then 1 else 0
	end
	check(`one in three goes to the check-in, {left} of {laps}`, math.abs(left / laps - 1 / 3) < 0.06)

	-- The lever.
	local lever = Belts.lever()
	check("ready", Belts.pull(lever) and not Belts.pull(lever) and Belts.back(lever) == 1)
	check("two seconds of bell", Belts.tick(lever, 1.9) == nil and Belts.tick(lever, 0.2) == "Back" and Belts.back(lever) == -1)
	check("thirty seconds", Belts.tick(lever, 29.8) == nil and Belts.tick(lever, 0.2) == "Rest" and Belts.back(lever) == 1)
	check("twenty seconds of rest", not Belts.pull(lever) and Belts.tick(lever, 19.8) == nil and Belts.tick(lever, 0.2) == "Ready" and Belts.pull(lever))

	-- The board.
	local board = Belts.board(4, random)
	local seen = { [board.shown] = true }
	board.found[board.shown] = true
	for _ = 1, 3 do
		check("not before a minute", not Belts.flap(board, 59, random))
		local before = board.shown
		check("then another gate", Belts.flap(board, 1, random) and board.shown ~= before and not seen[board.shown])
		seen[board.shown], board.found[board.shown] = true, true
	end
	check("when all are found it goes on", Belts.flap(board, 60, random))
	check("open from inside", Belts.open(board, board.shown) and not Belts.open(board, board.shown % 4 + 1) and not Belts.open(board, board.shown % 4 + 1, 12) and Belts.open(board, board.shown % 4 + 1, 9))
	local good = 0
	for _ = 1, 4000 do
		good += if Belts.rank(random) == 4 then 1 else 0
	end
	check("one in four is epic", math.abs(good / 4000 - 0.25) < 0.03)

	-- The arches.
	local arch = { x = 0, z = 100, along = "X", width = 26 }
	check("more than one thing rings", not Belts.rings(1) and Belts.rings(2) and not Belts.rings(0))
	check("through it", Belts.passed(arch, 5, 99, 5, 101) and Belts.passed(arch, 5, 101, 5, 99))
	check("past it", not Belts.passed(arch, 20, 99, 20, 101) and not Belts.passed(arch, 5, 97, 5, 99) and not Belts.passed(arch, 5, 50, 5, 150))

	-- The builder and the server, with pretend players ------------------------------------------------------------------
	local V, CF = here.Vector3, here.CFrame
	local Ledger = here.load(base .. "Ledger.luau")
	local modelled, put = false, {} :: { any }
	here.stand(base .. "Maps/ShopDress.luau", {
		Has = function()
			return modelled
		end,
		Put = function(_, name, at, scale)
			table.insert(put, { name = name, at = at, scale = scale })
			return {}
		end,
		Parts = function(parent, name, at, scale)
			table.insert(put, { name = name, at = at, scale = scale })
			local one = here.make("Part", name, parent)
			one.CFrame, one.Size = at, V.new(1, 1, 1)
			one:SetAttribute("Surface", "Glow_red")
			return { one }
		end,
	})
	local function place(at: any): any
		return CF.new(-at.X, at.Y, at.Z)
	end
	local tools = {
		place = place, paper = function() end,
		block = function(parent: any, name: string, size: any, at: any): any
			local one = here.make("Part", name, parent)
			one.Size, one.CFrame, one.CanCollide = size, place(at), true
			return one
		end,
	}
	local Hall = here.load(base .. "Maps/BaggageHall.luau")
	local told, noises, spawned, drifts, walls, routes, secrets = {} :: { string }, {} :: { any }, {} :: { any }, 0, {} :: { [any]: boolean }, 0, {} :: { string }
	local beasts, prey, caught, lying = {} :: { any }, nil :: any, false, nil :: any
	local downs = {} :: { any }
	local loot = {} :: any
	local RunConfig = here.load("src/run/shared/RunConfig.luau")
	local ledger = Ledger.load({ HandSlots = 4, Loot = RunConfig.Loot }, {})
	local floor: { [number]: any } = {}
	here.load(base .. "Body.luau")
	here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Contains = function(at)
		return at.Z < 0
	end })
	local Creatures: any = {
		Hunters = function()
			local list = {}
			for _, beast in beasts do
				table.insert(list, { x = beast.mind.x, z = beast.mind.z, body = beast.body, hunter = beast })
			end
			return list
		end,
		Prey = function()
			return if caught then nil else prey
		end,
		Loose = function()
			return if not caught and prey then prey.mind.x else nil
		end,
		Drift = function(animal, dx, dz)
			drifts += 1
			if not animal.stuck then
				animal.mind.x += dx
				animal.mind.z += dz
			end
		end,
		Noise = function(kind, at, loud)
			table.insert(noises, { kind = kind, at = at, loud = loud })
		end,
		Reroute = function()
			routes += 1
		end,
	}
	here.stand(base .. "Services/CreatureService.luau", Creatures)
	here.stand(base .. "Services/CarryService.luau", { Refloat = function(how)
		for _, one in downs do
			local to = how(one.at)
			one.at = if to then to.Position else one.at
		end
	end })
	local goal = nil :: any
	here.stand(base .. "Services/FindService.luau", { Target = function()
		return goal
	end })
	here.stand(base .. "Services/SmashService.luau", { Wall = function(rect, shut)
		walls[rect] = shut
	end })
	here.stand(base .. "Services/StateService.luau", { Tell = function(_, why)
		table.insert(told, why)
	end })
	here.stand(base .. "Tally.luau", { secret = function(_, id)
		table.insert(secrets, id)
	end })
	here.stand(base .. "Services/StorageService.luau", {
		Ledger = function()
			return ledger
		end,
		Lying = function()
			local list = {}
			for _, item in ledger.items do
				if item.place == "World" and floor[item.id] then
					table.insert(list, { id = item.id, position = floor[item.id], heavy = RunConfig.Loot[item.kind].heavy == true })
				end
			end
			return list
		end,
		At = function(id)
			return floor[id]
		end,
		Spawn = function(kind, value, at)
			table.insert(spawned, { kind = kind, value = value, at = at.Position })
			local item = Ledger.add(ledger, kind, value)
			floor[item.id] = at.Position
		end,
		Float = function(id, at)
			floor[id] = at
		end,
		Return = function(id, at)
			floor[id] = at
		end,
		Pockets = function(id)
			return Ledger.carried(ledger, id)
		end,
	})
	local function toMap(at: any): (number, number)
		return -at.X, at.Z
	end
	local function kindOf(want: (any) -> boolean): string
		local names = {}
		for name, row in RunConfig.Loot do
			if want(row) and not string.find(name, "^Tool") and string.sub(name, 1, 7) ~= "Airport" then
				table.insert(names, name)
			end
		end
		table.sort(names)
		return names[1]
	end
	local HEAVY = kindOf(function(row)
		return row.heavy == true
	end)
	local PLAIN = kindOf(function(row)
		return not row.heavy and not row.food
	end)
	local SNACK = kindOf(function(row)
		return row.food and not row.heavy
	end)

	local acts = here.load(base .. "AirportActs.luau")({
		toMap = toMap,
		everybody = function(why)
			table.insert(told, why)
		end,
		refloat = function(how)
			if lying then
				local to = how(lying)
				lying = if to then to.Position else lying
			end
		end,
	})
	local act = acts.Belts
	local function heard(why: string): number
		local count = 0
		for _, one in told do
			count += if one == why then 1 else 0
		end
		return count
	end
	local clock = 0
	local now: any
	local function pass(seconds: number, until_: (() -> boolean)?)
		for _ = 1, math.floor(seconds * 10 + 0.5) do
			if until_ and until_() then
				return
			end
			clock += 0.1
			here.now, now.now = clock, clock
			act.step(now, clock)
			for _ = 1, 3 do
				here.heartbeat:Fire(1 / 30)
			end
		end
	end
	local function crew(id: number, x: number, z: number): any
		local player = here.join(id, `p{id}`, V.new(-x, 3, z))
		player.Character:FindFirstChild("HumanoidRootPart").Size = V.new(2, 2, 1)
		return player
	end
	local function move(player: any, x: number, z: number)
		player.Character:PivotTo(CF.new(-x, 3, z))
	end

	local secure = 0
	for round = 1, 3 do -- the last one is flat and has the models
		modelled = round == 3
		put = {}
		local plan = maze.plan(20 + round)
		plan = if round == 3 then plan else Storeys.add(plan, maze, "Airport", 20 + round)
		local folder = here.make("Folder", "ContractMap")
		local homes = {}
		for i, thing in plan.things do
			homes[i] = here.make("Folder", thing.kind, folder)
		end
		if round == 3 then
			local home = here.make("Folder", "Hall", folder)
			Hall.Build(home, plan.rooms[plan.belts.hall].box, 17, tools, {})
			local lamps = 0
			for _, part in home:GetChildren() do
				lamps += if part.Name == "Lamp" and part:FindFirstChildOfClass("SurfaceLight") then 1 else 0
			end
			check("four pools of light round the tower", lamps == 4)
		end
		local belts = Hall.Belts(folder, plan.belts, 18, tools, { edge = nil })
		local theNet = plan.belts
		now = { map = { plan = plan, folder = folder, place = place, layout = maze, homes = homes, belts = belts, finds = { "RingingCase", "SleepyPilot" }, arches = function(link, i)
			return Hall.Arches(folder, link, i, tools)
		end }, random = Random.new(round), seed = 20 + round, reward = 2, now = clock }
		told, noises, spawned, secrets, beasts, downs, prey, caught, lying, goal = {}, {}, {}, {}, {}, {}, nil, false, nil, nil
		ledger = Ledger.load({ HandSlots = 4, Loot = RunConfig.Loot }, {})
		floor = {}

		-- What people stand on pulls the way the rules say, everywhere.
		for _, one in belts.rubber do
			local x, z = toMap(one.part.Position)
			local dx, dz, belt = Belts.way(theNet, x, z, 1)
			check("the rubber pulls where the rules pull", dx and dz and (belt ~= one.belt or (-dx * one.way.X + dz * one.way.Z) > 0.97))
			check("people stand as high as things lie", math.abs(one.part.Position.Y + one.part.Size.Y / 2 - (Belts.High - 0.1)) < 0.09)
		end
		if modelled then
			local corners, straights = 0, 0
			for _, one in put do
				if one.name == "BeltCorner" or one.name == "BeltStraight" then
					check("models are never turned inside out", not one.scale or (one.scale.X > 0 and one.scale.Z > 0))
				end
				local flow = nil
				for _, part in folder:GetDescendants() do
					if part.Name == one.name and part:GetAttribute("Flow") and (part.Position - one.at.Position).Magnitude < 0.01 then
						flow = part:GetAttribute("Flow")
					end
				end
				if one.name == "BeltCornerRubber" then -- its picture grows from the right end (6, 0, -2) to the front end (-2, 0, 6)
					corners += 1
					for _, stop in { { V.new(5.5, 0, -2), V.new(-1, 0, 0) }, { V.new(-2, 0, 5.5), V.new(0, 0, 1) } } do
						local at, way = one.at * stop[1], one.at:VectorToWorldSpace(stop[2])
						local dx, dz = Belts.way(theNet, -at.X, at.Z, 1)
						check("the corner model lies on the corner and its picture runs with it", dx and dz and (-dx * way.X + dz * way.Z) * (flow or 0) > 0.95)
					end
				elseif one.name == "BeltStraightRubber" then
					straights += 1
					local way = one.at:VectorToWorldSpace(V.new(0, 0, 1))
					local dx, dz, belt = Belts.way(theNet, -one.at.X, one.at.Z, 1)
					check("the straight model looks where the belt runs", belt == 0 or (dx and dz and (-dx * way.X + dz * way.Z) * (flow or 0) > 0.95))
				end
			end
			check("there are both", corners > 0 and straights > 10)
		end

		act.load(now)
		local mark = folder:FindFirstChild("Airport")
		check("the folder for the screens", mark ~= nil and mark:HasTag("Airport") and mark:GetAttribute("Back") == 1 and mark:GetAttribute("Lever") == "Ready")
		local gates, leaves = Airport.gates(plan), {} :: { any }
		for _, part in mark:GetChildren() do
			if part.Name == "GateLeaf" and part:HasTag("AirportGate") then
				table.insert(leaves, part)
			end
		end
		check("four leaves, all shut", #leaves == 4 and not leaves[1]:GetAttribute("Open"))
		for _, gate in gates do
			check("hunters cannot plan through a gate", walls[gate.rect] == true)
		end
		check("things lie higher on a belt", Creatures.Ground(theNet.x, theNet.z + Belts.Ring.mid) == Belts.High and Creatures.Ground(0, 10) == 0)

		-- The arches that stand in security ring like those in the doorways.
		local stand = 0
		for i, thing in plan.things do
			if thing.kind == "MetalArch" then
				stand += 1
				check("an arch in security is one of them", homes[i]:HasTag("AirportArch") and math.abs(homes[i]:GetAttribute("Axis").Magnitude - 1) < 0.01 and homes[i]:GetAttribute("At") ~= nil)
			end
		end
		secure += stand

		-- Luggage that only rides along on the screens.
		local traffic = Airport.traffic(Airport.lines(theNet), 12, Random.new(round))
		local gone, close = 0, 0
		for step = 1, 3000 do
			local back = if step > 1500 then -1 else 1
			Airport.ride(traffic, 0.05, back, function()
				return true
			end)
			for i, load in traffic.rides do
				gone += if load.gone then 1 else 0
				check("it stays on the rubber", load.gone or Belts.near(theNet, load.x, load.z, 1))
				for j = i + 1, 12 do
					local other = traffic.rides[j]
					close += if not load.gone and not other.gone and (load.x - other.x) ^ 2 + (load.z - other.z) ^ 2 < 2 ^ 2 then 1 else 0
				end
			end
		end
		check("some of it arrives", gone > 0)
		check("hardly ever one in the other", close < 3000 * 12 * 0.05, `{close}`)
		check("the screens get the lines", mark:FindFirstChild("Net") ~= nil and mark:GetAttribute("Base") ~= nil)

		-- Before the doors open nothing moves.
		local anvil = Ledger.add(ledger, PLAIN, 10)
		local first = theNet.belts[1].path[1]
		local second = theNet.belts[1].path[2]
		local sx, sz = math.sign(second.x - first.x), math.sign(second.z - first.z)
		floor[anvil.id] = V.new(-(first.x + sx * 2), 1, first.z + sz * 2)
		local start = floor[anvil.id]
		for _ = 1, 10 do
			here.heartbeat:Fire(1 / 30)
		end
		check("not before the capsule is open", floor[anvil.id] == start)
		now.opened = clock
		local one = crew(round * 10, 0, 20)
		pass(0.5)
		check("then it rides", (floor[anvil.id] - start).Magnitude > 4)
		check("on top of the rubber", math.abs(floor[anvil.id].Y - (Belts.High - 0.1)) < 0.01)
		check("one gate is open", mark:GetAttribute("Shown") ~= nil)
		local landed = false
		pass(400, function()
			local x, z = toMap(floor[anvil.id])
			landed = (x - theNet.landing.x) ^ 2 + (z - theNet.landing.z) ^ 2 < 64
			return landed
		end)
		check("sooner or later loot arrives at the check-in", landed)
		pass(0.5)
		local rest = floor[anvil.id]
		pass(1)
		check("and lies there", floor[anvil.id] == rest and rest.Y < 0)
		anvil.place, anvil.owner, anvil.slot = "Hand", one.UserId, 1

		-- Gates: the one on the board is open, others open for whoever is inside, and never on anybody in the doorway.
		local shown = nil :: any
		for i, gate in gates do
			if gate.mark == mark:GetAttribute("Shown") then
				shown = i
			end
		end
		check("only the one on the board", leaves[shown]:GetAttribute("Open") and not leaves[shown].CanCollide and walls[gates[shown].rect] == false)
		local other = shown % 4 + 1
		check("the others are shut", not leaves[other]:GetAttribute("Open") and leaves[other].CanCollide)
		check("one good thing behind it", #spawned >= 1)
		move(one, gates[other].box.x + gates[other].inX * 10, gates[other].box.z + gates[other].inZ * 10)
		pass(0.2)
		check("far from the door it stays shut", not leaves[other]:GetAttribute("Open"))
		check("whoever gets in finds it", heard("GateFound") >= 1)
		move(one, gates[other].rect.x + gates[other].inX * 7, gates[other].rect.z + gates[other].inZ * 7)
		pass(0.2)
		check("from inside it opens", leaves[other]:GetAttribute("Open") and walls[gates[other].rect] == false)
		move(one, gates[other].rect.x, gates[other].rect.z)
		pass(0.2)
		check("never shut on anybody", leaves[other]:GetAttribute("Open"))
		move(one, gates[other].rect.x - gates[other].inX * 7, gates[other].rect.z - gates[other].inZ * 7)
		pass(0.2)
		check("from outside it does not", not leaves[other]:GetAttribute("Open"))
		goal = V.new(-gates[other].box.x, 2, gates[other].box.z)
		pass(0.2)
		check("the target is never shut in", leaves[other]:GetAttribute("Open"))
		goal = nil
		table.insert(beasts, { mind = { x = gates[other].box.x, z = gates[other].box.z }, body = 2 })
		pass(0.2)
		check("nor is a hunter", leaves[other]:GetAttribute("Open"))
		beasts = {}
		pass(0.2)
		local gifts = #spawned
		local flaps = mark:GetAttribute("Flaps") or 0
		pass(61)
		check("after a minute it rattles", mark:GetAttribute("Flaps") > flaps)
		check("each gate gives once", #spawned <= 4 and #spawned >= gifts)

		-- The lever: only from close by, only once, and then everything goes back.
		local arm = mark:FindFirstChild("BeltLever")
		local pull = nil :: any
		for _, item in arm:GetDescendants() do
			pull = if item.ClassName == "ProximityPrompt" then item else pull
		end
		move(one, 0, 20)
		pull.Triggered:Fire(one)
		check("not from far away", mark:GetAttribute("Lever") == "Ready")
		local at = pull.Parent.WorldPosition
		one.Character:PivotTo(CF.new(at + V.new(0, 0, 2)))
		one:SetAttribute("Frozen", true)
		pull.Triggered:Fire(one)
		check("nor with no hands free", mark:GetAttribute("Lever") == "Ready")
		one:SetAttribute("Frozen", nil)
		pull.Triggered:Fire(one)
		check("the bell first", mark:GetAttribute("Lever") == "Warn" and heard("BeltsTurn") == 1)
		pass(1)
		pull.Triggered:Fire(one)
		check("not twice", heard("BeltsWait") == 1)
		pass(1.5)
		check("then the other way", mark:GetAttribute("Back") == -1 and belts.rubber[1].part.AssemblyLinearVelocity:Dot(belts.rubber[1].way) < -13.9)
		pass(31)
		check("and back again", mark:GetAttribute("Back") == 1 and heard("BeltsBack") == 1 and belts.rubber[1].part.AssemblyLinearVelocity:Dot(belts.rubber[1].way) > 13.9)

		-- Something heavy across a curtain.
		local hole = theNet.holes[1]
		local heavy = Ledger.add(ledger, HEAVY, 90)
		floor[heavy.id] = V.new(-hole.x, 1, hole.z)
		pass(0.2)
		check("it jams", mark:GetAttribute("Jam") == tostring(hole.belt) and heard("BeltJam") == 1)
		local stuck = floor[heavy.id]
		pass(4)
		check("and waits", (floor[heavy.id] - stuck).Magnitude < 0.6)
		pass(3)
		check("for six seconds", mark:GetAttribute("Jam") == nil and (floor[heavy.id] - stuck).Magnitude > 3)
		heavy.place = "Lost"

		-- Hunters and the thing to catch.
		local rx, rz = theNet.x, theNet.z + Belts.Ring.mid
		prey = { mind = { x = rx, z = rz } }
		local small, big, stubborn = { mind = { x = rx, z = rz }, body = 2 }, { mind = { x = rx, z = rz }, body = 12 }, { mind = { x = rx, z = rz }, body = 6, stuck = true }
		beasts = { small, big, stubborn }
		pass(0.5)
		check("prey rides", (prey.mind.x - rx) ^ 2 + (prey.mind.z - rz) ^ 2 > 16)
		check("a hunter too", (small.mind.x - rx) ^ 2 + (small.mind.z - rz) ^ 2 > 16)
		check("a giant steps over it", big.mind.x == rx and big.mind.z == rz)
		beasts = { stubborn }
		prey = nil
		pass(1)
		local before = drifts
		pass(1)
		check("one that is pushed against a wall gets free", drifts == before)
		beasts = {}
		lying, caught = V.new(-rx, 2, rz), true
		downs = { { at = V.new(-rx - 1, 2, rz) } }
		pass(0.5)
		check("what was caught and put down rides", (lying - V.new(-rx, 2, rz)).Magnitude > 4)
		check("a teammate who is down too", (downs[1].at - V.new(-rx - 1, 2, rz)).Magnitude > 4)
		lying, downs = nil, {}
		pass(0.2)

		-- Arches.
		local link = Belts.arches(plan, 20 + round)[1]
		local home = nil :: any
		for _, item in folder:GetChildren() do
			home = if item.Name == "Arch" and item:GetAttribute("Arch") == 1 then item else home
		end
		local wx, wz = if link.along == "X" then 0 else 1, if link.along == "X" then 1 else 0
		local function through(who: any)
			move(who, link.x - wx, link.z - wz)
			pass(0.1)
			move(who, link.x + wx, link.z + wz)
			pass(0.1)
		end
		noises = {}
		through(one)
		check("one thing does not ring", home:GetAttribute("Rang") == nil and #noises == 0)
		local extra = Ledger.add(ledger, PLAIN, 5)
		extra.place, extra.owner, extra.slot = "Hand", one.UserId, 2
		through(one)
		check("two do, for 130 studs", home:GetAttribute("Rang") == 1 and #noises == 1 and noises[1].loud == 130 and heard("ArchRings") == 1)
		through(one)
		check("not at once again", home:GetAttribute("Rang") == 1)
		pass(4)
		local creeper = { mind = { x = link.x - wx, z = link.z - wz }, body = 2 }
		beasts = { creeper }
		pass(0.1)
		creeper.mind.x, creeper.mind.z = link.x + wx, link.z + wz
		pass(0.1)
		check("a hunter rings, and no other hunter minds", home:GetAttribute("Rang") == 2 and home:GetAttribute("By") == "Hunter" and #noises == 1)
		creeper.body = 6
		creeper.mind.x, creeper.mind.z = link.x - wx, link.z - wz
		pass(0.1)
		check("a big one knocks it over", home:GetAttribute("Down") == true and heard("ArchDown") == 1)
		beasts = {}
		pass(5)
		through(one)
		check("then it is silent", home:GetAttribute("Rang") == 2)
		extra.place = "Lost"

		-- Checked luggage looks for a belt.
		local bag = Ledger.add(ledger, "AirportTreasure", 200)
		local spot = nil :: any
		for _, one_ in plan.loot do
			if one_.z < 380 and one_.room > 1 and not Belts.near(theNet, one_.x, one_.z, 4) then
				spot = one_
			end
		end
		floor[bag.id] = V.new(-spot.x, 1, spot.z)
		pass(1)
		check("left alone it lies still", floor[bag.id] == V.new(-spot.x, 1, spot.z))
		bag.place, bag.owner, bag.slot = "Hand", one.UserId, 3
		pass(0.2)
		bag.place, bag.owner, bag.slot = "World", nil, nil
		local onBelt = false
		pass(200, function()
			local x, z = toMap(floor[bag.id])
			onBelt = Belts.on(theNet, x, z)
			return onBelt
		end)
		check("put down it rolls to a belt", onBelt)
		bag.place, bag.owner, bag.slot = "Hand", one.UserId, 3
		pass(0.2)
		bag.place, bag.owner, bag.slot = "World", nil, nil
		floor[bag.id] = V.new(0, 1, -5)
		pass(1)
		check("in the capsule it behaves", floor[bag.id] == V.new(0, 1, -5))
		bag.place = "Lost"

		-- The suitcase and the pilot.
		local case, count = mark:FindFirstChild("RingingCase"), #spawned
		local was = case.Position
		pass(0.5)
		check("the suitcase goes round", (case.Position - was).Magnitude > 4)
		one.Character:PivotTo(CF.new(case.Position + V.new(0, 0, 3)))
		pass(0.6)
		check("somebody notices it", heard("FindRingingCase") == 1 and table.find(secrets, "FindRingingCase"))
		one.Character:PivotTo(CF.new(case.Position + V.new(0, 0, 3)))
		pass(0.7)
		one.Character:PivotTo(CF.new(case.Position + V.new(0, 0, 3)))
		local stop = nil :: any
		for _, item in case:GetDescendants() do
			stop = if item.ClassName == "ProximityPrompt" then item else stop
		end
		stop.Triggered:Fire(one)
		check("opened, it was an alarm clock, and there is something in it", case:GetAttribute("Stopped") and heard("CaseRings") == 1 and #spawned == count + 1)
		stop.Triggered:Fire(one)
		check("only once", #spawned == count + 1)
		local pilot = mark:FindFirstChild("Pilot")
		if pilot then
			one.Character:PivotTo(CF.new(pilot.Position + V.new(0, 0, 3)))
			pass(1)
			check("the pilot is found", heard("FindSleepyPilot") == 1 and not pilot:GetAttribute("Awake"))
			local snack = Ledger.add(ledger, SNACK, 3)
			floor[snack.id] = pilot.Position
			pass(0.6)
			check("food wakes him, and he knows where the best thing is", pilot:GetAttribute("Awake") and heard("PilotUp") == 1 and folder:GetAttribute("Revealed") ~= nil)
			pass(21)
			check("for twenty seconds", not pilot:GetAttribute("Awake") and folder:GetAttribute("Revealed") == nil)
			snack.place = "Lost"
		end

		-- People come late and leave in the middle.
		local late = crew(round * 10 + 1, rx, rz)
		pass(0.2)
		check("somebody on a belt is marked as carried", late:GetAttribute("Belt") == true)
		here.quit(one)
		pass(0.5)
		late.Character:FindFirstChildOfClass("Humanoid").Health = 0
		pass(0.2)
		check("not once they are down", late:GetAttribute("Belt") == nil)
		late.Character:FindFirstChildOfClass("Humanoid").Health = 100
		pass(0.2)
		pull.Triggered:Fire(one)
		check("somebody who left pulls nothing", mark:GetAttribute("Lever") == "Ready")

		-- The end.
		local stray = Ledger.add(ledger, PLAIN, 1)
		floor[stray.id] = V.new(-rx, 1, rz)
		act.unload(now)
		local lies = floor[stray.id]
		for _ = 1, 20 do
			here.heartbeat:Fire(1 / 30)
		end
		check("after the contract nothing moves", floor[stray.id] == lies and Creatures.Ground == nil and late:GetAttribute("Belt") == nil)
		late.Character:PivotTo(CF.new(at + V.new(0, 0, 2)))
		pull.Triggered:Fire(late)
		check("and the lever is dead", mark:GetAttribute("Lever") == "Ready")
		act.unload(now)
		here.quit(late)
	end
	check("arches stand in security", secure >= 2)
	check(`no errors: {here.errors[1] or ""}`, #here.errors == 0)

	local list = {}
	for rule, count in failed do
		table.insert(list, `{count} x {rule}`)
	end
	table.sort(list)
	return `airport: {checks} checks, ` .. (if #list == 0 then "all pass" else `FAILED\n{table.concat(list, "\n")}`)
end
