--!strict
-- What loot does, see shared/LootLife: every kind once with the real pockets and the real legs, what it costs, two people, cheating
-- calls, putting away, and the next contract. Monsters are pretended and write down what was done to them.
return function(LootLife: any, Items: any, Treasures: any, heard: (string) -> boolean, theatre: any): string
	local log, failed, passed = {}, 0, 0
	local function test(name: string, run: () -> ())
		local ok, err = pcall(run)
		if ok then
			passed += 1
		else
			failed += 1
			table.insert(log, `FAILED {name}: {err}`)
		end
	end

	-- The table ---------------------------------------------------------------------------------------------------
	test("every kind has a habit, except those that stay plain and the mythic ones, which have their catch", function()
		local want = {}
		for kind in Items.General do
			want[kind] = true
		end
		for kind, row in Treasures.Rows do
			if not row.catch and not LootLife.Plain[kind] then
				want[kind] = true
			end
		end
		for kind in want do
			assert(LootLife.Rows[kind], `{kind} does nothing`)
		end
		for kind in LootLife.Rows do
			assert(want[kind], `{kind} is no such thing`)
		end
	end)
	test("words fit, sounds exist, and a use is told by its button and everything else by its prompt", function()
		local lines = {}
		for kind, row in LootLife.Rows do
			assert(#row.line <= 42 and not lines[row.line], `{kind}: {row.line}`)
			lines[row.line] = true
			assert((row.use ~= nil) ~= (row.hint ~= nil), `{kind} says it twice, or not at all`)
			assert(not row.hint or #row.hint <= 32, `{kind}: {row.hint}`)
			for _, part in row do
				if type(part) == "table" then
					for _, one in { part, part.later } do
						assert(one.sound == nil or heard(one.sound), `{kind}: there is no {one.sound}`)
					end
				end
			end
			assert(not row.use or #row.use.word <= 8, `{kind}: {row.use and row.use.word}`)
		end
	end)
	test("no use takes everything by surprise, and nothing can be used for gain without end", function()
		for kind, row in LootLife.Rows do
			local use = row.use
			if use then
				local value = Items.Rows[kind].value
				assert(use.gone or LootLife.after(use, value, value) >= value / 2 - 1, `{kind} loses too much at once`)
				assert(not use.gone or value <= 10, `{kind} is too dear to be gone`)
				assert(use.uses > 0 or use.cost == 0 and use.wait >= 15, `{kind} never ends`)
				assert(LootLife.after(use, 1, 1) >= 1)
				assert(not (use.trip or use.bowl or use.push or use.slick or use.lull) or use.uses > 0 and use.uses <= 5, `{kind} wears monsters out for nothing`)
			end
		end
	end)

	-- The server --------------------------------------------------------------------------------------------------
	local here = theatre(false)
	local V, CF = here.Vector3, here.CFrame
	local base = "src/run/server/"
	local S = base .. "Services/"
	local inside, beasts, calls, told = {} :: { [any]: boolean }, {} :: { any }, {} :: { any }, {} :: { any }
	local wall: number? = nil
	here.stand(base .. "Floor.luau", { map = function(at)
		return -at.X, at.Z
	end, at = function()
		return 0
	end })
	here.stand(S .. "CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Contains = function(at)
		return at.Z < 0
	end, Parts = function()
		return {}
	end })
	here.stand(S .. "DepthWorld.luau", {})
	here.stand(S .. "StateService.luau", { Set = function() end, SetTable = function() end, Tell = function(player, reason, detail)
		table.insert(told, { player = player, reason = reason, detail = detail })
	end })
	here.stand(S .. "ProblemService.luau", { Legs = function()
		return 1
	end })
	here.stand("src/run/shared/LootArt.luau", { make = function(kind)
		local part = here.make("Part", kind)
		part.Size, part.Anchored = V.new(1, 1, 1), true
		return part
	end, height = function()
		return 1
	end, size = function()
		return V.new(1, 1, 1)
	end, scale = function()
		return 1
	end, ready = function()
		return true
	end })
	local function near(x: number, z: number, radius: number): { any }
		local list = {}
		for _, one in beasts do
			if (one.x - x) ^ 2 + (one.z - z) ^ 2 < radius ^ 2 then
				table.insert(list, one)
			end
		end
		return list
	end
	local function note(name: string): (...any) -> any
		return function(...)
			table.insert(calls, { name = name, args = { ... } })
			return nil
		end
	end
	here.stand(S .. "CreatureService.luau", {
		Stick = note("Stick"), Map = function(at)
			return -at.X, at.Z
		end,
		World = function(x, z)
			return V.new(-x, 0, z)
		end,
		Hunters = function()
			local list = {}
			for _, one in beasts do
				table.insert(list, { x = one.x, z = one.z, hunter = one })
			end
			return list
		end,
		Subjects = function()
			return beasts
		end,
		Noise = note("Noise"), Lull = note("Lull"), LoseSight = note("LoseSight"), Apply = note("Apply"),
		Trip = function(x, z, radius)
			table.insert(calls, { name = "Trip", args = { x, z, radius } })
			return #near(x, z, radius) > 0
		end,
	})
	here.ray = function(from: any, way: any)
		if way.Y < -1 then
			return if from.Y >= 0 and from.Y + way.Y <= 0 then { Position = V.new(from.X, 0, from.Z), Distance = from.Y } else nil
		end
		return if wall and way.Magnitude > wall then { Position = from + way.Unit * wall, Distance = wall } else nil
	end
	local Storage, Gait, Life = here.load(S .. "StorageService.luau"), here.load(S .. "GaitService.luau"), here.load(S .. "LootLifeService.luau")
	Storage.Depth(nil)
	local map = { folder = here.make("Folder", "ContractMap", here.workspace) }
	local function beast(x: number, z: number): any
		local one = { mind = { x = x, z = z }, x = x, z = z, model = here.make("Model", "Beast", here.workspace) }
		table.insert(beasts, one)
		return one
	end
	local function clock(): number
		return here.workspace:GetServerTimeNow()
	end
	local function go(seconds: number)
		for _ = 1, math.ceil(seconds / 0.25) do
			here.now += 0.25
			Life.Step(clock())
		end
	end
	local function made(name: string): { any }
		local list = {}
		for _, call in calls do
			if call.name == name then
				table.insert(list, call)
			end
		end
		return list
	end
	local function said(player: any, reason: string): any
		for i = #told, 1, -1 do
			if told[i].player == player and told[i].reason == reason then
				return told[i].detail
			end
		end
		return nil
	end
	local number = 0
	local crew: { any } = {}
	local function join(x: number): any
		number += 1
		local player = here.join(number, `Worker{number}`, V.new(x, 3, 50))
		player.Character.PrimaryPart.AssemblyLinearVelocity = V.new(0, 0, 0)
		player.Character.PrimaryPart.Size = V.new(2, 2, 1)
		player.Character:FindFirstChildOfClass("Humanoid").Sit = false
		player:SetAttribute("Slot", 1)
		table.insert(crew, player)
		return player
	end
	local function put(player: any, at: any)
		player.Character:PivotTo(CF.new(at))
	end
	-- Everything new: one person in the open with this thing in hand.
	local function begin(kind: string?, value: number?): (any, any)
		for _, player in crew do
			here.quit(player)
		end
		for _, one in Storage.Ledger().items do
			Storage.Eat(one.id)
		end
		table.clear(crew)
		table.clear(beasts)
		table.clear(calls)
		table.clear(told)
		wall = nil
		Life.Open(map)
		local player = join(0)
		local item: any = nil
		if kind then
			item = Storage.Spawn(kind, value or 100, CF.new(0, 0.5, 50), nil, true)
			item.m, item.value = nil, value or 100
			assert(Storage.Grab(player, item.id), `{kind} cannot be picked up`)
			assert(Storage.Held(player) == item, `{kind} is not in the hand`)
		end
		go(0.5)
		return player, item
	end
	local function tire(player: any)
		Gait.Boost(player, -1)
	end
	local function use(player: any, item: any): boolean
		go(0.5)
		return Life.Use(player, item.id, 0) -- along Z, away from the capsule
	end

	for kind, row in LootLife.Rows do
		test(`{kind}: the button, its price and its end`, function()
			local player, item = begin(kind, 100)
			local act = row.use
			if not act then
				assert(player:GetAttribute("LootReady") == nil, "a button for nothing")
				assert(not Life.Use(player, item.id, 0), "it answers all the same")
				return
			end
			assert(player:GetAttribute("LootReady") and player:GetAttribute("LootUses") == act.uses, "no button")
			local human = player.Character:FindFirstChildOfClass("Humanoid")
			local value, id = 100, item.id
			local times = if act.uses == 0 then 2 else act.uses
			for i = 1, times do
				tire(player)
				human.Health = 10
				if act.air then
					player:SetAttribute("Air", 20)
				end
				if act.hears then
					beast(0, 65)
				end
				if act.shows or act.reel then
					Storage.Spawn("Mug", 10, CF.new(0, 0.5, 62), nil, true)
				end
				go(act.wait)
				tire(player)
				table.clear(calls)
				local cost = player:GetAttribute("LootCost")
				assert(use(player, item), "no answer")
				if act.gone then
					assert(not Storage.Ledger().items[id] or Storage.Held(player) == nil, "still there")
					assert(cost == value, `the label said {cost}`)
					assert(player:GetAttribute("LootReady") == nil, "a button without a thing")
					return
				end
				local want = if act.grows then value + LootLife.more(100, act.grows) else LootLife.after(act, value, 100)
				assert(item.value == want, `{item.value} instead of {want} after use {i}: {said(player, "Treasure")}`)
				assert(act.grows or cost == value - want, `the label said {cost}, not {value - want}`)
				value = want
				if act.far then
					assert(item.place == "World" and Storage.At(id).Z > 49.9 + act.far * 0.9, "it did not fly")
					put(player, Storage.At(id) + V.new(0, 2.5, 0))
					assert(Storage.Grab(player, id), "gone for good")
					put(player, V.new(0, 3, 50))
				end
				if act.loud then
					assert(#made("Noise") > 0, "nobody hears it")
				end
			end
			go(act.wait + 0.5)
			if act.uses > 0 then
				assert(player:GetAttribute("LootReady") == nil, "the button stays")
				tire(player)
				use(player, item)
				assert(item.value == value, "used once too often")
			end
			assert(item.value >= 20, "nothing is left of it")
		end)
	end

	test("a press that would do nothing costs nothing and says why", function()
		for _, kind in { "Mug", "Cake", "Suggestions", "CastleHeavy", "UnderwaterHeavy" } do
			local player, item = begin(kind)
			use(player, item)
			assert(item.value == 100 and player:GetAttribute("LootUses") == LootLife.Rows[kind].use.uses and type(said(player, "Treasure")) == "string", kind)
		end
		local player, item = begin("Pineapple")
		wall = 1 -- nose against a wall: it rolls nowhere, but it is not lost
		use(player, item)
		assert(item.value == 100 or Storage.At(item.id).Z >= 50, "in the wall")
	end)
	test("cheating calls: another thing, not a number, too fast, from the capsule, from the belly of something", function()
		local player, item = begin("Mug")
		local other = join(3)
		go(0.5)
		tire(player)
		tire(other)
		for _, bad in { { item.id + 1, 0 }, { item.id, 0 / 0 }, { item.id, 99 }, { item.id, "0" }, { item.id, math.huge } } do
			Life.Use(player, bad[1], bad[2])
		end
		assert(not Life.Use(player, "Kit", 0) and not Life.Use(player, nil, nil) and not Life.Use(player, {}, 0), "it takes what belongs to the tools")
		assert(not Life.Use(other, item.id, 0), "somebody else's pocket")
		assert(item.value == 100, "a bad call worked")
		put(player, V.new(0, 3, -10))
		Life.Use(player, item.id, 0)
		put(player, V.new(0, 3, 50))
		for _, name in { "Swallowed", "Frozen", "LunchBy", "AwayTill", "Promoted" } do
			player:SetAttribute(name, 1)
			Life.Use(player, item.id, 0)
			player:SetAttribute(name, nil)
		end
		assert(item.value == 100, "used where nobody can")
		Life.Use(player, item.id, 0)
		Life.Use(player, item.id, 0)
		here.now += 1
		Life.Use(player, item.id, 0)
		assert(item.value == 75, `three presses in a second cost {100 - item.value}`)
	end)
	test("sharing reaches the colleague beside you, not the one far off, and poster and cake never hurt", function()
		local player, item = begin("Pizza")
		local friend, far = join(5), join(40)
		go(0.5)
		for _, one in crew do
			tire(one)
		end
		use(player, item)
		assert(Gait.Energy(player) == 0.4 and Gait.Energy(friend) == 0.4 and Gait.Energy(far) == 0, "not shared")
		player, item = begin("Cake")
		friend = join(5)
		go(0.5)
		local human = friend.Character:FindFirstChildOfClass("Humanoid")
		human.Health = 95
		use(player, item)
		assert(human.Health == 100 and item.value == 80, "no cake for a friend")
	end)
	test("hands it over: the uses go with it, and two owners do not get two times three sips", function()
		local player, item = begin("Mug")
		local friend = join(2)
		tire(player)
		use(player, item)
		Storage.Drop(player, 1)
		assert(Storage.Grab(friend, item.id))
		go(3)
		assert(friend:GetAttribute("LootUses") == 2 and player:GetAttribute("LootUses") == nil, "three again")
	end)
	test("down, gone or put away: nothing stays behind", function()
		for _, kind in { "PrisonHeavy", "Parachute", "BeachHeavy", "CruiseHeavy", "Plant", "HotelGlow", "MoonGlow", "ArcticGlow", "CircusRoll" } do
			local player, item = begin(kind)
			if kind == "Plant" then
				use(player, item)
				assert(player:GetAttribute("LootHidden"), "not hidden")
			end
			local function clean()
				for _, name in { "LootPace", "LootGlide", "LootWade", "LootAnchor", "LootHidden", "LootReady", "LootUses", "LootCost", "LootHush", "LootSoft", "LootWarm" } do
					assert(player:GetAttribute(name) == nil, `{kind}: {name} stays`)
				end
			end
			Storage.Drop(player, 1)
			go(0.25)
			clean()
			put(player, V.new(0, 3, 52))
			assert(Storage.Grab(player, item.id))
			go(0.25)
			put(player, V.new(0, 3, -10)) -- home
			go(0.25)
			clean()
			put(player, V.new(0, 3, 50))
			go(0.25)
			Life.Drop(player)
			clean()
			Life.Unload()
			clean()
		end
	end)
	test("the next contract starts again, also in the middle of everything", function()
		local player, item = begin("Beans")
		tire(player)
		use(player, item)
		Life.Open(map)
		table.clear(calls)
		go(10)
		assert(#made("Noise") == 0, "a burp from the last contract")
		player, item = begin("DesertHeavy")
		use(player, item)
		assert(map.folder:FindFirstChild("Mess"), "no puddle")
		Life.Unload()
		assert(not map.folder:FindFirstChild("Mess"), "the puddle stays")
		assert(not Life.Use(player, item.id, 0), "used without a contract")
		Life.Open(map)
		go(0.5)
		assert(player:GetAttribute("LootUses") == 3, "no new uses")
	end)
	test("the plant hides you until you move", function()
		local player, item = begin("Plant")
		use(player, item)
		assert(player:GetAttribute("LootHidden") and #made("LoseSight") == 1)
		go(3)
		assert(player:GetAttribute("LootHidden"), "too short")
		put(player, V.new(3, 3, 50))
		go(0.25)
		assert(not player:GetAttribute("LootHidden"), "a plant that walks")
	end)
	test("a pineapple fells the first one in its way, and only that one", function()
		local player, item = begin("Pineapple")
		beast(0, 60)
		beast(0, 66)
		beast(20, 60)
		use(player, item)
		local trips = made("Trip")
		assert(#trips == 1 and trips[1].args[2] == 60, `{#trips} fell`)
		assert(player:GetAttribute("LootReady") == nil and item.place == "World")
	end)
	test("a puddle catches one monster and is dry again, or dries by itself", function()
		local player, item = begin("WetSign")
		use(player, item)
		assert(map.folder:FindFirstChild("Mess"))
		beast(0, 54)
		go(0.5)
		assert(not map.folder:FindFirstChild("Mess"), "it catches them for ever")
		table.clear(beasts)
		player, item = begin("DesertHeavy")
		use(player, item)
		go(16)
		assert(not map.folder:FindFirstChild("Mess"), "it never dries")
	end)
	test("the school desk calms whoever is near, the spare airlock blows only those near away", function()
		local player, item = begin("StationHeavy")
		beast(0, 60)
		beast(0, 90)
		use(player, item)
		local blown = made("Apply")
		assert(#blown == 1 and blown[1].args[3] == "Horn" and blown[1].args[5].Z > 0.9, `{#blown} blown away`)
		player, item = begin("SchoolHeavy")
		use(player, item)
		assert(#made("Lull") == 1 and made("Lull")[1].args[3] == 16)
	end)
	test("the answer to all comes where you are then, the copy where you were", function()
		for kind, moved in { ReplyAll = true, BackroomsHeavy = false } do
			local player, item = begin(kind)
			use(player, item)
			table.clear(calls)
			put(player, V.new(30, 3, 80))
			go(7)
			local late = made("Noise")
			assert(#late == 1 and (late[1].args[2].Z == 80) == moved, kind)
		end
	end)
	test("the winch brings three small loose things and nothing heavy, fixed or far", function()
		local player, item = begin("CastleHeavy")
		local ids = {}
		for i = 1, 4 do
			ids[i] = Storage.Spawn("Mug", 10, CF.new(i * 2 - 5, 0.5, 65 + i), nil, true).id
		end
		local anvil = Storage.Spawn("Register", 10, CF.new(0, 0.5, 60), nil, true).id
		use(player, item)
		local came = 0
		for _, id in ids do
			came += if (Storage.At(id) - V.new(0, 0, 50)).Magnitude < 6 then 1 else 0
		end
		assert(came == 3 and Storage.At(anvil).Z == 60, `{came} came`)
	end)
	test("the X-ray marks the best thing and the monsters, only for whoever asked", function()
		local player, item = begin("HospitalHeavy")
		local friend = join(4)
		Storage.Spawn("Mug", 10, CF.new(0, 0.5, 60), nil, true)
		local best = Storage.Spawn("Briefcase", 60, CF.new(0, 0.5, 70), nil, true)
		best.value = 500
		beast(10, 70)
		use(player, item)
		local found = 0
		for _, one in told do
			if one.reason == "LootAct" and one.detail.spots then
				found += 1
				assert(one.player == player and #one.detail.spots == 2 and one.detail.marks[1]:GetAttribute("Item") == best.id)
			end
		end
		assert(found == 1 and friend)
	end)
	test("cheese ripens ten times in its life and not once more, in no contract", function()
		local player, item = begin("Cheese")
		go(200)
		assert(item.value == 150 and item.grown == 10, `{item.value}`)
		Life.Open(map)
		go(60)
		assert(item.value == 150, "it ripens for ever")
		player, item = begin("Cheese")
		put(player, V.new(0, 3, -10))
		go(60)
		assert(item.value == 100, "it ripens in the capsule")
	end)
	-- What the place has to do for it. Nothing happens without it.
	local human, body = nil :: any, nil :: any
	local function moves(speed: number, gait: string): (any) -> ()
		return function(player)
			body.AssemblyLinearVelocity = V.new(speed, 0, 0)
			player:SetAttribute("Gait", gait)
		end
	end
	local function has(name: string, value: any): (any) -> ()
		return function(player)
			player:SetAttribute(name, value)
		end
	end
	local makes: { [string]: (any) -> () } = {
		Hunted = function()
			beast(0, 65)
		end,
		Together = function()
			join(5)
		end,
		Still = moves(0, "Walk"), Walks = moves(12, "Walk"), Runs = moves(20, "Sprint"), Sneaks = moves(7, "Sneak"),
		Floats = function()
			human.FloorMaterial = here.Enum.Material.Air
		end,
		Wades = has("Wade", 0.6), Stream = has("Stream", V.new(1, 0, 0)), Belt = has("Belt", true), Rides = has("Ride", "Train"), Vine = has("Vine", 2), Cold = has("Warmth", 30),
		Rush = function(player)
			player:SetAttribute("Rush", clock() + 1000)
		end,
		Hot = function()
			map.folder:SetAttribute("LavaLevel", -4)
		end,
		Leans = function()
			map.folder:SetAttribute("Leaning", true)
		end,
	}
	local seen: { [string]: boolean } = {}
	for kind, row in LootLife.Rows do
		if row.gains then
			test(`{kind}: {row.gains.when} makes it dearer, ten times at most, and nothing else does`, function()
				local gains = row.gains
				seen[gains.when] = true
				local player, item = begin(kind)
				local function calm()
					human, body = player.Character:FindFirstChildOfClass("Humanoid"), player.Character.PrimaryPart
					human.FloorMaterial = here.Enum.Material.Wood
					map.folder:SetAttribute("LavaLevel", nil)
					map.folder:SetAttribute("Leaning", nil)
				end
				calm()
				if gains.when == "Still" or gains.when == "Together" then
					moves(12, "Walk")(player)
				end
				go(gains.every * 2.5)
				assert(item.value == 100, `{item.value} without it`)
				makes[gains.when](player)
				go(gains.every + 1)
				assert(item.value > 100, "nothing")
				go(gains.every * 14 + 5)
				assert(item.value == 100 + 10 * LootLife.more(100, gains.share) and item.grown == 10, `{item.value}`)
				assert(item.value <= 200, "too much")
				Life.Open(map)
				go(gains.every * 3)
				assert(item.value == 100 + 10 * LootLife.more(100, gains.share), "for ever")
				calm()
			end)
		end
	end
	test("everything a place can do for a thing is done for one", function()
		for when in makes do
			assert(seen[when], `{when} makes nothing dearer`)
		end
	end)
	test("alone, the sandcastle is content when you stand still. In a crew it wants a colleague", function()
		local player, item = begin("BeachFragile")
		go(11)
		assert(item.value == 105 and player)
		player, item = begin("BeachFragile")
		join(60)
		go(30)
		assert(item.value == 100, "too far away")
	end)
	test("lava: on the ground over it, and neither in it nor far up", function()
		local player, item = begin("VolcanoGlow")
		for _, level in { 1, -12 } do
			map.folder:SetAttribute("LavaLevel", level)
			go(12)
			assert(item.value == 100, `lava at {level}`)
		end
		map.folder:SetAttribute("LavaLevel", -4)
		player:SetAttribute("Wade", 0.6)
		go(12)
		assert(item.value == 100, "in the lava")
		map.folder:SetAttribute("LavaLevel", nil)
	end)
	test("flame, fish and thermometer turn red for a monster, and back", function()
		for kind, row in LootLife.Rows do
			if row.tells then
				local player = begin(kind)
				go(0.5)
				local lamp = Storage.Shown(player):FindFirstChildOfClass("PointLight")
				local calm = lamp.Color
				beast(0, 50 + row.tells - 5)
				go(0.5)
				assert(lamp.Color ~= calm, `{kind} sees nothing`)
				table.clear(beasts)
				go(0.5)
				assert(lamp.Color == calm and #made("Noise") == 0, `{kind} stays red`)
			end
		end
	end)
	test("the pool lamp shines far in water only", function()
		local player = begin("PoolGlow")
		local lamp = Storage.Shown(player):FindFirstChildOfClass("PointLight")
		assert(lamp.Range == 12)
		player:SetAttribute("Wade", 0.6)
		go(0.5)
		assert(lamp.Range == 40)
	end)
	test("a disguise may walk and not run, a statue may do neither", function()
		local player, item = begin("MansionFragile")
		use(player, item)
		body = player.Character.PrimaryPart
		put(player, V.new(6, 3, 50))
		go(1)
		assert(player:GetAttribute("LootHidden"), "a disguise that falls off")
		moves(20, "Sprint")(player)
		go(0.5)
		assert(not player:GetAttribute("LootHidden"), "nobody runs in a moustache")
		player, item = begin("MuseumFragile")
		use(player, item)
		put(player, V.new(6, 3, 50))
		go(0.5)
		assert(not player:GetAttribute("LootHidden"), "a statue that walks")
	end)
	test("the way home goes home, and nobody else sees it", function()
		local player, item = begin("BackroomsGlow")
		local friend = join(3)
		use(player, item)
		local spots = nil
		for _, one in told do
			if one.reason == "LootAct" and one.detail.spots then
				assert(one.player == player and not spots and friend)
				spots = one.detail.spots
			end
		end
		assert(#spots == 4 and spots[4].Z < spots[1].Z and spots[4].Z > 0, "the wrong way")
	end)
	test("tape and carousel hold whoever is near, and the curse works in the hand, four times", function()
		local player, item = begin("BackroomsRoll")
		beast(0, 56)
		beast(0, 90)
		use(player, item)
		assert(#made("Stick") == 1 and made("Stick")[1].args[2] == 3)
		player, item = begin("MuseumGlow")
		beast(0, 54)
		go(120)
		assert(#made("Lull") == 4, `{#made("Lull")}`)
		player, item = begin("MuseumGlow")
		Storage.Drop(player, 1)
		beast(0, 50)
		go(30)
		assert(#made("Lull") == 0, "on the floor as well")
	end)
	test("the sun only dazzles those in front of you", function()
		local player, item = begin("DesertGlow")
		use(player, item)
		local call = made("Lull")[1]
		assert(call.args[2] == 62 and call.args[3] == 12)
	end)
	test("a cone cracks where it lands", function()
		local player, item = begin("ForestRoll")
		use(player, item)
		assert(made("Noise")[1].args[2].Z > 70)
	end)
	test("knees and crystal give breath back, the pillow only to whoever stands", function()
		local player = begin("HospitalRoll")
		tire(player)
		go(5)
		assert(Gait.Energy(player) > 0.25)
		player = begin("CavernFragile")
		local friend = join(5)
		tire(player)
		tire(friend)
		go(5)
		assert(Gait.Energy(friend) > 0.3 and Gait.Energy(player) > 0.3)
		player = begin("AirportRoll")
		player.Character.PrimaryPart.AssemblyLinearVelocity = V.new(12, 0, 0)
		tire(player)
		go(5)
		assert(Gait.Energy(player) == 0, "naps while walking")
		player.Character.PrimaryPart.AssemblyLinearVelocity = V.new(0, 0, 0)
		go(5)
		assert(Gait.Energy(player) > 0.5)
	end)
	test("the clown wheel is a little faster and honks for it", function()
		local player = begin("CircusRoll")
		Gait.Ask(player, "Walk")
		assert(math.abs(player.Character:FindFirstChildOfClass("Humanoid").WalkSpeed - 17.6) < 0.01)
		player.Character.PrimaryPart.AssemblyLinearVelocity = V.new(12, 0, 0)
		go(7)
		assert(#made("Noise") >= 2)
	end)
	test("the locker: nothing works in there, no uses come back, and the ripening waits", function()
		local player, item = begin("Mug")
		tire(player)
		use(player, item)
		item.place, item.slot = "Locker", 1 -- as Ledger.move does it
		Storage.Publish()
		go(5)
		assert(player:GetAttribute("LootReady") == nil and item.value == 75, "the button stays")
		tire(player)
		assert(not Life.Use(player, item.id, 0) and item.value == 75, "used through the door")
		item.place, item.slot = "Hand", 1
		Storage.Publish()
		go(3)
		assert(player:GetAttribute("LootUses") == 2, `{player:GetAttribute("LootUses")} uses`)
		player, item = begin("Cheese")
		item.place, item.slot = "Locker", 1
		Storage.Publish()
		go(60)
		assert(item.value == 100, "it ripens in the locker")
	end)
	test("the printer runs out of paper for good", function()
		local player, item = begin("Printer")
		for _ = 1, 15 do
			go(3)
			use(player, item)
		end
		assert(item.value == 130, `{item.value}`)
		Life.Open(map)
		go(1)
		assert(player:GetAttribute("LootReady") == nil, "new paper")
	end)
	test("the register counts first finds beside it, each only once", function()
		local player, item = begin("Register")
		local friend = join(3)
		local find = Storage.Spawn("Mug", 10, CF.new(3, 0.5, 50), nil, true)
		assert(Storage.Grab(friend, find.id))
		assert(item.value == 104, `{item.value}`)
		assert(said(player, "LootAct").sound == "LtTill", "no cha-ching")
		friend:SetAttribute("Slot", friend:GetAttribute("Slot"))
		Storage.Drop(friend, friend:GetAttribute("Slot"))
		assert(Storage.Grab(friend, find.id))
		assert(item.value == 104, "twice for the same")
		put(friend, V.new(40, 3, 50))
		local far = Storage.Spawn("Mug", 10, CF.new(40, 0.5, 50), nil, true)
		assert(Storage.Grab(friend, far.id))
		assert(item.value == 104 and player, "it counts through the whole map")
	end)
	test("the stapler comes after whoever left it, three times, and never aboard", function()
		local player, item = begin("Stapler")
		local function hops(): number
			local all = 0
			for _, one in told do
				all += if one.reason == "LootAct" and one.detail.sound == "LtHop" then 1 else 0
			end
			return all
		end
		Storage.Drop(player, 1)
		put(player, V.new(0, 3, -10))
		go(20)
		assert((Storage.At(item.id) - V.new(0, 0, 50)).Magnitude < 3, "it is aboard")
		for i = 1, 4 do
			put(player, V.new(0, 3, 50 + i * 25))
			go(8)
			local gap = math.abs(Storage.At(item.id).Z - (50 + i * 25))
			assert((gap < 6) == (i < 4), `{gap} studs away, time {i}`)
		end
		assert(hops() == 3, `{hops()} hops are heard`)
	end)
	test("put down, the sign and the angel stop monsters, the doorstop fells them, all a few times only", function()
		for kind, name in { Parking = "Lull", GraveyardHeavy = "Lull", JungleHeavy = "Trip" } do
			local player, item = begin(kind)
			beast(0, 52)
			go(5)
			assert(#made(name) == 0, `{kind} works in the hands`)
			Storage.Drop(player, 1)
			go(200)
			local row = LootLife.Rows[kind].guard or LootLife.Rows[kind].stumble
			assert(#made(name) == row.most, `{kind}: {#made(name)} times`)
			assert(Storage.Grab(player, item.id))
			go(1)
			Storage.Drop(player, 1)
			go(60)
			assert(#made(name) == row.most, `{kind}: again after it was picked up`)
		end
		local _, item = begin(nil)
		Storage.Spawn("Parking", 10, CF.new(0, 0.5, 60), nil, true)
		beast(0, 60)
		go(5)
		assert(#made("Lull") == 0 and not item, "it works before anybody found it")
	end)
	test("the trunk calls for twenty seconds and then needs a rest", function()
		local player, item = begin("HotelHeavy")
		Storage.Drop(player, 1)
		go(60)
		local first = #made("Noise")
		assert(first >= 5 and first <= 7, `{first} calls`)
		Storage.Grab(player, item.id)
		go(0.5)
		Storage.Drop(player, 1)
		go(20)
		assert(#made("Noise") >= first and made("Noise")[1].args[3] > 0)
	end)
	test("the stump gives breath back beside it, for everybody", function()
		local player = begin("ForestHeavy")
		local friend = join(4)
		Storage.Drop(player, 1)
		tire(player)
		tire(friend)
		go(5)
		assert(Gait.Energy(player) > 0.4 and Gait.Energy(friend) > 0.4, `{Gait.Energy(player)}`)
	end)
	test("the briefcase and the trolley are heard when you walk, and not when you sneak or stand", function()
		for _, kind in { "Briefcase", "PrisonHeavy" } do
			local player = begin(kind)
			go(6)
			assert(#made("Noise") == 0, `{kind} squeaks by itself`)
			player.Character.PrimaryPart.AssemblyLinearVelocity = V.new(12, 0, 0)
			go(6)
			assert(#made("Noise") >= 2, `{kind} is silent`)
			table.clear(calls)
			player:SetAttribute("Gait", "Sneak")
			go(6)
			assert(#made("Noise") == 0, `{kind} does not care`)
		end
	end)
	test("meat and bust say when something hunts nearby, and only to ears", function()
		for _, kind in { "Meat", "MansionHeavy" } do
			local player = begin(kind)
			go(7)
			assert(said(player, "LootAct") == nil, `{kind} sees ghosts`)
			beast(0, 80)
			go(7)
			assert(said(player, "LootAct") and #made("Noise") == 0, kind)
		end
	end)
	test("the lamp shines further the longer it is held", function()
		local player = begin("LavaLamp")
		go(40)
		local lamp = Storage.Shown(player):FindFirstChild("LootLamp")
		assert(lamp and lamp.Range == 26, `{lamp and lamp.Range}`)
		local bubbles = 0
		for _, one in told do
			if one.reason == "LootAct" and one.detail.sound == "LtLava" then
				bubbles += 1
				assert(one.detail.quiet, "it bubbles louder than it should")
			end
		end
		assert(bubbles >= 5 and bubbles <= 7, `{bubbles} bubbles in 40 seconds`)
	end)
	test("the parachute opens once for each fall, and not for a hop", function()
		local player = begin("Parachute")
		local root = player.Character.PrimaryPart
		local function opened(): number
			local all = 0
			for _, one in told do
				all += if one.reason == "LootAct" and one.detail.sound == "LtChute" then 1 else 0
			end
			return all
		end
		root.AssemblyLinearVelocity = V.new(0, -8, 0)
		go(1)
		assert(opened() == 0, "it opens on a step")
		for i = 1, 2 do
			root.AssemblyLinearVelocity = V.new(0, -12, 0)
			go(4)
			assert(opened() == i, `{opened()} times in fall {i}`)
			root.AssemblyLinearVelocity = V.new(0, 0, 0)
			go(2)
		end
	end)
	test("legs: the trolley rolls at a walk, the trunk gets lighter, waves give up", function()
		local player, item = begin("PrisonHeavy")
		Gait.Ask(player, "Walk")
		local human = player.Character:FindFirstChildOfClass("Humanoid")
		assert(math.abs(human.WalkSpeed - 15.96) < 0.05, `{human.WalkSpeed}`)
		player, item = begin("AirportHeavy")
		human = player.Character:FindFirstChildOfClass("Humanoid")
		Gait.Ask(player, "Walk")
		assert(human.WalkSpeed == 12)
		use(player, item)
		Gait.Ask(player, "Walk")
		assert(human.WalkSpeed > 13 and human.WalkSpeed <= 16, `{human.WalkSpeed}`)
		player, item = begin("BeachHeavy")
		human = player.Character:FindFirstChildOfClass("Humanoid")
		player:SetAttribute("Wade", 0.5)
		Gait.Ask(player, "Walk")
		assert(human.WalkSpeed == 12, `{human.WalkSpeed}`)
		Storage.Drop(player, 1)
		go(0.5)
		Gait.Ask(player, "Walk")
		assert(human.WalkSpeed == 8, `{human.WalkSpeed}`)
	end)
	test("the label on the floor says the new price at once", function()
		local player, item = begin("Mug")
		tire(player)
		use(player, item)
		Storage.Drop(player, 1)
		local prompt = Storage.Body(item.id):FindFirstChildOfClass("ProximityPrompt")
		assert(string.find(prompt.ObjectText, "$75", 1, true), prompt.ObjectText)
		Storage.Reprice(item, 60)
		assert(string.find(prompt.ObjectText, "$60", 1, true) and prompt.Parent, prompt.ObjectText)
	end)
	test("somebody leaves with it in hand, and the step goes on", function()
		local player, item = begin("Beans")
		tire(player)
		use(player, item)
		Life.Drop(player)
		here.quit(player)
		go(10)
		player = begin("Meat")
		here.quit(player)
		beast(0, 52)
		go(5)
		assert(#here.errors == 0, here.errors[1])
	end)

	table.insert(log, `{passed} checks, {failed} failed`)
	return table.concat(log, "\n")
end
