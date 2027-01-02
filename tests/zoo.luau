--!strict
-- The zoo: first the rules by themselves, then the server plays them with pretend players, twice in a row: gates that hold hunters, buckets
-- and every favour, the train, hiding, the lookout, the treasure and everybody who leaves in the middle. The map is checked in
-- tests/zoo-map.luau, what clients draw in tests/zoo-client.luau.
return function(run: any, _: any, Field: any, theatre: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and not table.find(failed, rule) then
			table.insert(failed, rule)
		end
	end
	local here = theatre(true)
	local base = "src/run/server/"
	local Zoo = here.load("src/run/shared/Zoo.luau")
	local land = Field.of("Zoo")
	local V, CF = here.Vector3, here.CFrame

	-- The rules ------------------------------------------------------------------------------------------------------
	for seed = 1, 6 do
		local park = land.plan(seed).zoo
		local ring, long = park.track, Zoo.length(park.track)
		for _, yard in park.yards do
			for _, lawn in { -1, 1 } do
				check("every enclosure has ground of its own", Zoo.soil(park, yard.x, yard.z, lawn) == (Zoo.Soils[yard.kind] or "TownSquare"))
			end
			local x, z = Zoo.spot(yard, 0, -12)
			check("in front of it there is paving", Zoo.soil(park, x, z, 0) == "Paving")
			for n = 1, Zoo.Planted[yard.kind] or 0 do
				check("plants stand inside the walls", Zoo.inside(yard, Zoo.spot(yard, Zoo.Green[n][2], Zoo.Green[n][3])))
			end
		end
		check("outside the track there is grass", Zoo.soil(park, ring.x + ring.half + 12, 150, 0) == nil and Zoo.soil(park, 0, 10, 0) == nil)
		local last, fastest, jump = 0, 0, 0
		for t = 0, Zoo.Round * 2, 0.1 do
			local gone, speed = Zoo.gone(ring, t)
			fastest, jump = math.max(fastest, speed), math.max(jump, math.abs(gone - last - speed * 0.1))
			check("the train never goes back", gone >= last - 0.001)
			last = gone
		end
		check("once round in 80 seconds, and it stops where it started", math.abs((Zoo.gone(ring, Zoo.Round)) - long) < 0.5 and select(2, Zoo.gone(ring, Zoo.Round + 1)) == 0)
		check(`it runs without jumps, {math.round(jump * 100) / 100}`, jump < 0.2 and fastest > 14 and fastest < 24)
		local whistled, held = {}, 0
		for t = 0, Zoo.Round, 0.1 do
			local nose, speed = Zoo.nose(park, t)
			local at = Zoo.whistles(park, nose, speed)
			if at then
				whistled[at] = whistled[at] or t
			end
			if Zoo.bend(ring, nose) > long then
				held += 1
			end
		end
		local all = 0
		for i, one in park.crossings do
			if whistled[i] then
				all += 1
				local nose, speed = Zoo.nose(park, whistled[i])
				check("about three seconds before it gets there", math.abs(((one.s - nose) % long) / speed - 3) < 0.7)
			end
		end
		check("it whistles at the crossings", all >= #park.crossings - 1 and all > 0)
		check("it always lets go somewhere", held == 0)
		for _, yard in park.yards do
			for _, at in { { 5, 12 }, { -17, 40 } } do
				local x, z = Zoo.spot(yard, at[1], at[2])
				local u, v = Zoo.locally(yard, x, z)
				check("there and back again", math.abs(u - at[1]) < 0.01 and math.abs(v - at[2]) < 0.01 and Zoo.inside(yard, x, z))
			end
		end
	end
	local before = { Zoo.head(0) }
	for share = 0, 1, 0.02 do
		local now = { Zoo.head(share) }
		check("the head moves without a jump", math.abs(now[1] - before[1]) + math.abs(now[2] - before[2]) + math.abs(now[3] - before[3]) < 3)
		before = now
	end
	before = { Zoo.head(1) }
	check("and ends at the lookout", before[3] >= Zoo.Tower.high and Zoo.rises(20) == nil and Zoo.rises(4) == 1 and Zoo.rises(0) == 0)
	check("the sign never says anything unkind", not string.find(Zoo.habit(2, 3, true) .. Zoo.habit(3, 0, false), "%%"))

	-- The words --------------------------------------------------------------------------------------------------------
	local Blanks = require(run.Blanks)
	local found = {}
	for _, row in Blanks.Things.Place do
		for _, word in row.words or {} do
			found[word] = (found[word] or "") .. row.id
		end
	end
	for _, word in { "zoo", "wildlifepark", "pettingzoo", "aviary" } do
		check(`{word} means the zoo and nothing else, not {found[word]}`, found[word] == "Zoo")
	end
	check("a safari stays in the jungle", found.safari == "Jungle")

	-- The server's part ------------------------------------------------------------------------------------------------
	local Places, RunConfig = here.load("src/run/shared/Places.luau"), here.load("src/run/shared/RunConfig.luau")
	local RunText = here.load("src/run/shared/RunText.luau")
	local Ledger = here.load(base .. "Ledger.luau")
	local told, all = {} :: { any }, {} :: { string }
	local noises, beasts, angry, rerouted = {} :: { any }, {} :: { any }, 0, 0
	local carried, dunked, stuck = {} :: any, {} :: any, {} :: any
	local ledger = Ledger.new(RunConfig)
	local floor, broken = {} :: { [number]: any }, {} :: { [number]: boolean }
	local pass: (number, ((number) -> ())?) -> ()
	here.load(base .. "Body.luau")
	here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Contains = function(at)
		return at.Z < 0
	end })
	local creatures: any = {
		Wards = {},
		Hunters = function()
			return beasts
		end,
		Carry = function(hunter, x, z)
			carried[hunter] = { x = x, z = z }
			for _, beast in beasts do
				if beast.hunter == hunter then
					beast.x, beast.z = x, z
				end
			end
		end,
		Dunk = function(hunter, x, z, seconds)
			dunked[hunter] = { x = x, z = z, seconds = seconds }
			for _, beast in beasts do
				if beast.hunter == hunter then
					beast.x, beast.z = x, z
				end
			end
		end,
		Stick = function(hunter, seconds)
			stuck[hunter] = seconds
		end,
		Noise = function(kind, at, loud, by)
			table.insert(noises, { kind = kind, x = -at.X, z = at.Z, loud = loud, by = by })
		end,
		Heard = function(x, z, near, loud, after)
			for i = after + 1, #noises do
				if noises[i].loud >= loud and (noises[i].x - x) ^ 2 + (noises[i].z - z) ^ 2 < near ^ 2 then
					return true, #noises
				end
			end
			return false, #noises
		end,
		Reroute = function()
			rerouted += 1
		end,
	}
	here.stand(base .. "Services/CreatureService.luau", creatures)
	here.stand(base .. "Creatures/Hunter.luau", { anger = function()
		angry += 1
	end })
	local finds: any = { Target = function()
		return V.new(1, 2, 3)
	end }
	here.stand(base .. "Services/FindService.luau", finds)
	here.stand(base .. "Services/SmashService.luau", { Broken = function()
		return broken
	end })
	local views = {} :: { any }
	here.stand(base .. "Services/StateService.luau", {
		Zoo = { FireClient = function(_, player, what, hunters, target)
			table.insert(views, { to = player, what = what, hunters = hunters, target = target })
		end },
		Tell = function(player, why)
			check(`there is a text for {why}`, RunText[why] ~= nil or RunText.Notices and RunText.Notices[why] ~= nil)
			table.insert(told, { who = player, why = why })
		end,
	})
	local storage: any = {}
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
	function storage.Return(id, at)
		floor[id] = at
	end
	function storage.Spawn(kind, value, at)
		local item = Ledger.add(ledger, kind, value)
		floor[item.id] = at.Position
		return item
	end
	function storage.Held(player)
		return Ledger.at(ledger, "Hand", player.UserId, 1)
	end
	function storage.Pockets(userId, ok)
		local list = {}
		for slot = 1, Ledger.hands(ledger, userId) do
			local item = Ledger.at(ledger, "Hand", userId, slot)
			if item and ok(item) then
				table.insert(list, item)
			end
		end
		return list
	end
	function storage.Pick(player, slot)
		local item = Ledger.drop(ledger, player.UserId, slot)
		if item then
			floor[item.id] = V.new(0, -500, 0)
			return item.id, item.kind
		end
		return nil
	end
	here.stand(base .. "Services/StorageService.luau", storage)
	local troughs: { [string]: any } = {} -- the only models that are there, and where each was put
	here.stand(base .. "Maps/ShopDress.luau", { Has = function(name: string)
		return string.find(name, "Trough") ~= nil
	end, Put = function(_, name: string, at: any)
		troughs[name] = troughs[name] or {}
		table.insert(troughs[name], at)
	end })
	local plan = land.plan(7)
	local park = plan.zoo
	local function place(at: any): any
		return CF.new(-at.X, at.Y + plan.height(at.X, at.Z), at.Z)
	end
	local function block(parent: any, name: string, size: any, cf: any, color: any, more: any): any
		local part = here.make("Part", name, parent)
		part.Size, part.CFrame, part.Color, part.CanCollide, part.Transparency = size, cf, color, true, 0
		for key, value in more or {} do
			part[key] = value
		end
		return part
	end
	local ZooBuild = here.load(base .. "Maps/ZooBuild.luau")
	local Gadgets = here.load(base .. "Backrooms/Gadgets.luau")
	local now: any
	-- The gates as PlaceService works them.
	local function gate(job: any, shift: number, closed: boolean)
		if closed then
			job.gates[shift] = job.map.gate(job.map.folder, plan.shifts[shift].wall)
		elseif job.gates[shift] then
			job.gates[shift]:Destroy()
			job.gates[shift] = nil
		end
	end
	local function tell(why: string)
		table.insert(all, why)
		check(`there is a text for {why}`, RunText[why] ~= nil or RunText.Notices and RunText.Notices[why] ~= nil)
	end
	local act = here.load(base .. "ZooActs.luau")({
		toMap = function(position)
			return -position.X, position.Z
		end,
		everybody = tell,
		gate = gate,
		rest = function(job, index, seconds)
			job.spots[index].readyAt = job.now + seconds
		end,
		pull = function(job, shift, _)
			if job.gates[shift] then
				gate(job, shift, false)
				return true
			end
			local rect = plan.shifts[shift].wall
			for _, player in here.players:GetPlayers() do
				local at = player.Character:FindFirstChild("HumanoidRootPart").Position
				if math.abs(-at.X - rect.x) < rect.w / 2 + 1.6 and math.abs(at.Z - rect.z) < rect.d / 2 + 1.6 then
					return false
				end
			end
			gate(job, shift, true)
			return true
		end,
	}).Cages
	local function root(player: any): any
		return player.Character:FindFirstChild("HumanoidRootPart")
	end
	local function legs(player: any): any
		return player.Character:FindFirstChildOfClass("Humanoid")
	end
	local function put(player: any, x: number, z: number, low: number?) -- low: how high their feet are
		if legs(player).SeatPart then -- as in Roblox, whoever is moved has left the seat
			legs(player).SeatPart = nil
		end
		player.Character:PivotTo(CF.new(-x, (low or 0) + 3, z))
	end
	local function where(player: any): (number, number)
		local at = root(player).Position
		return -at.X, at.Z
	end
	local id = 0
	local function crew(x: number, z: number): any
		id += 1
		local player = here.join(id, `p{id}`, V.new(0, 3, 14))
		root(player).Size, root(player).AssemblyLinearVelocity = V.new(2, 2, 1), V.zero
		legs(player).HipHeight, legs(player).JumpHeight = 2, 7.2
		put(player, x, z)
		return player
	end
	local function heard(why: string, who: any?): boolean
		for _, one in told do
			if one.why == why and (not who or one.who == who) then
				return true
			end
		end
		return who == nil and table.find(all, why) ~= nil
	end
	local function forget()
		told, all = {}, {}
	end
	local clock = 0
	function pass(seconds: number, each: ((number) -> ())?)
		for _ = 1, math.floor(seconds * 10 + 0.5) do
			clock += 0.1
			here.now, now.now = clock, clock
			if each then
				each(0.1)
			end
			for _ = 1, 3 do
				here.heartbeat:Fire(1 / 30)
				for _, player in here.players:GetPlayers() do -- the weld of a seat takes its rider along
					local seat = legs(player).SeatPart
					if seat then
						root(player).CFrame = seat.CFrame * CF.new(0, 1.5, 0)
					end
				end
			end
			act.step(now, clock)
		end
	end
	local function yardOf(kind: string): (any, number)
		for i, yard in park.yards do
			if yard.kind == kind then
				return yard, i
			end
		end
		error(kind)
	end
	local function spotOf(number: number, kind: string, nth: number?): number
		local seen = 0
		for i, spot in now.spots do
			if spot.at.yard == number and spot.at.kind == kind then
				seen += 1
				if seen == (nth or 1) then
					return i
				end
			end
		end
		error(`{kind} at {number}`)
	end
	local function use(player: any, index: number) -- as PlaceService lets them
		local spot = now.spots[index]
		if now.now >= spot.readyAt then
			act.use(now, index, player)
		end
	end
	local function goto_(player: any, index: number)
		local at = now.spots[index].stand.Position
		put(player, -at.X, at.Z)
	end

	for round = 1, 2 do
		local function say(rule: string): string
			return `round {round}: {rule}`
		end
		forget()
		ledger.items, floor, broken, noises, beasts, views, angry = {}, {}, {}, {}, {}, {}, 0
		table.clear(carried)
		table.clear(dunked)
		table.clear(stuck)
		table.clear(troughs)
		local folder = here.make("Folder", "ContractMap")
		local made = ZooBuild.build(here.make("Folder", "Zoo", folder), CF.new(0, 0, 0), -0.1, plan, place, block)
		local spots = {}
		for i, one in Gadgets.place("Zoo", plan, land, 7) do
			spots[i] = { at = one, part = made.gadget(one, i), stand = CF.new(-one.x - one.outX * 3, 0, one.z + one.outZ * 3), prompt = here.make("ProximityPrompt", "Gadget"), readyAt = 0 }
		end
		local fed = 0
		for _, one in spots do
			if one.at.kind == "ZooFeeder" then
				fed += 1
				local trough = (troughs.ZooTrough or {})[fed]
				check("a trough stands at every feeding place, its back to the wall", trough and (trough.Position - V.new(-one.at.x, trough.Position.Y, one.at.z)).Magnitude < 0.3 and trough.LookVector:Dot(V.new(one.at.outX, 0, -one.at.outZ)) > 0.99)
			end
		end
		local heaps = 0
		for food, count in { Fruit = 3, Fish = 3, Leaves = 1 } do
			heaps += #(troughs["Trough" .. food] or {})
			check("and holds what they like", #(troughs["Trough" .. food] or {}) == count, food)
		end
		check("one heap in each", fed > 0 and heaps % fed == 0)
		local treasure = if round == 1 then storage.Spawn("ZooTreasure", 375, CF.new(-20, 0.5, 60)) else nil
		now = { row = Places.List.Zoo, map = { plan = plan, folder = folder, place = place, zoo = made, layout = land, gate = made.gate }, spots = spots, gates = {}, random = Random.new(round), reward = 2, now = clock }
		act.load(now)
		local state = now.zoo
		local function shut(number: number): boolean
			return now.gates[park.yards[number].shift] ~= nil
		end
		local closed = 0
		for i, yard in park.yards do
			if yard.shift and shut(i) then
				closed += 1
				check(say("a note says which gates are shut"), made.yards[i]:GetAttribute("Closed") == true)
				check(say("nobody is locked in with the thing to catch or a hunter"), i == park.vault or not (Zoo.inside(yard, plan.chicken.x, plan.chicken.z) or Zoo.inside(yard, plan.hunter.x, plan.hunter.z)))
			end
		end
		check(say("the treasure and three more are shut in the beginning"), closed == Zoo.Shut + 1 and shut(park.vault))
		pass(0.5)
		check(say("nothing moves before the gates of the capsule open"), made.seats[1]:GetAttribute("Seat") == 1 and next(state.riders) == nil)
		now.opened = clock
		local one, two = crew(0, 20), crew(4, 20)
		pass(0.5)
		check(say("nothing happens to whoever just stands there"), #told == 0 and one:GetAttribute("Wade") == nil and one:GetAttribute("Unseen") == nil)
		local vault = park.yards[park.vault]
		local px, pz = Zoo.spot(vault, Zoo.Plinth[1], Zoo.Plinth[2])
		if treasure then
			check(say("the golden giraffe waits behind the gate"), math.abs(-floor[treasure.id].X - px) < 0.1 and math.abs(floor[treasure.id].Z - pz) < 0.1)
		else
			local lies = storage.Lying()
			check(say("without a treasure something good lies there"), #lies == 1 and math.abs(-lies[1].position.X - px) < 0.1)
		end

		-- Gates ---------------------------------------------------------------------------------------------------------
		local lionYard, lion = yardOf("Lion")
		local lever = spotOf(lion, "ZooLever")
		if shut(lion) then
			use(one, lever)
			pass(Zoo.Moves + 0.3)
			check(say("a lever opens a gate"), not shut(lion) and made.yards[lion]:GetAttribute("Closed") == false)
			pass(8)
		end
		forget()
		noises = {}
		state.heard = 0
		local gx, gz = Zoo.spot(lionYard, lionYard.off * lionYard.side, 20)
		local wolf: any = { hunter = { mind = {} }, x = gx, z = gz, body = 3, power = 2, charging = false }
		beasts = { wolf }
		use(one, lever)
		check(say("everybody hears it, and it takes two seconds"), #noises == 1 and noises[1].loud == 90 and not shut(lion) and made.yards[lion]:GetAttribute("Moves") ~= nil)
		use(one, lever)
		check(say("pulling twice changes nothing"), #noises == 1)
		pass(Zoo.Moves + 0.2)
		check(say("the hunter is caged"), shut(lion) and heard("ZooCaged") and stuck[wolf.hunter] ~= nil and made.yards[lion]:GetAttribute("Shakes") == true)
		check(say("the clang of a lever does not wake the lion"), not state.roared)
		pass(Zoo.Caged - 1.5)
		check(say("for 25 seconds"), shut(lion) and angry == 0)
		pass(2)
		check(say("then it breaks out, a little angrier"), not shut(lion) and angry == 1 and made.yards[lion]:GetAttribute("Shakes") == nil)
		pass(8)
		forget()
		use(one, lever)
		pass(Zoo.Moves + 0.2)
		check(say("it knows that cage"), heard("ZooAgain") and shut(lion))
		pass(Zoo.Again + 0.4)
		check(say("and is out in no time"), not shut(lion) and angry == 1)
		beasts = {}
		pass(8)
		local doorX, doorZ = Zoo.spot(lionYard, lionYard.off * lionYard.side, 1)
		put(two, doorX, doorZ)
		use(one, lever)
		pass(Zoo.Moves + 1)
		check(say("a gate waits for whoever stands in it"), not shut(lion))
		pass(Zoo.Waits)
		check(say("and gives up, nobody gets squeezed"), not shut(lion) and next(state.moving) == nil and made.yards[lion]:GetAttribute("Moves") == nil)
		put(two, 4, 20)
		pass(8)
		-- Something strong does not care.
		local pondYard, pond = yardOf("Flamingos")
		forget()
		if not shut(pond) then
			use(one, spotOf(pond, "ZooLever"))
			pass(Zoo.Moves + 0.3)
		end
		local rect = plan.shifts[pondYard.shift].wall
		local troll: any = { hunter = { mind = {} }, x = rect.x + pondYard.outX * 5, z = rect.z + pondYard.outZ * 5, body = 3, power = 3, charging = false }
		beasts = { troll }
		pass(0.5)
		check(say("a strong one that only walks by leaves it alone"), shut(pond))
		troll.charging = true
		pass(0.3)
		check(say("but a charge goes right through"), not shut(pond) and heard("ZooTorn") and made.yards[pond]:GetAttribute("Torn") == true and state.torn[pond])
		pass(9)
		use(one, spotOf(pond, "ZooLever"))
		pass(Zoo.Moves + 0.3)
		check(say("that gate is gone for good"), not shut(pond))
		check(say("and its animals go for a walk"), state.strolls[pond] ~= nil and made.yards[pond]:GetAttribute("StrollAt") ~= nil)
		beasts = {}
		local sx, sz = Zoo.strolls(park.march, state.strolls[pond].from, here.workspace:GetServerTimeNow() + 0.1 - state.strolls[pond].starts, 1)
		put(one, sx, sz)
		pass(0.1)
		check(say("who pushes past them is slower"), one:GetAttribute("Wade") == Zoo.Stroll.slow and creatures.Drag(sx, sz) == Zoo.Stroll.slow)
		state.strolls[pond], state.torn[pond] = nil, nil -- the rest of this round needs them at home
		local spray = park.sprinklers[1]
		put(one, spray.x, spray.z)
		local slow, fast = false, false
		pass(Zoo.Sprinkler.every, function()
			slow, fast = slow or one:GetAttribute("Wade") == Zoo.Sprinkler.slow, fast or one:GetAttribute("Wade") == nil
		end)
		check(say("sprinklers come and go"), slow and fast)
		put(one, 0, 20)

		-- Buckets --------------------------------------------------------------------------------------------------------
		forget()
		local function bin(food: string): number
			for i, spot in now.spots do
				if spot.at.kind == "ZooBin" and spot.at.food == food then
					return i
				end
			end
			error(food)
		end
		local pen, penguins = yardOf("Penguins")
		use(one, spotOf(penguins, "ZooFeeder"))
		check(say("without a bucket nobody is interested"), heard("ZooHungry", one))
		local thing = Ledger.add(ledger, "Mug", 10)
		Ledger.grab(ledger, thing.id, one.UserId, 1)
		use(one, bin("Leaves"))
		check(say("both hands have to be free"), heard("ZooHands", one) and one:GetAttribute("Bucket") == nil)
		Ledger.drop(ledger, one.UserId, 1)
		thing.place = "Van"
		use(one, bin("Leaves"))
		check(say("a bucket in both hands"), one:GetAttribute("Bucket") == "Leaves" and one.Character:FindFirstChild("Bucket") ~= nil and one.Character:FindFirstChild("Bucket").Anchored == false)
		use(one, spotOf(penguins, "ZooFeeder"))
		check(say("penguins do not eat leaves"), heard("ZooWrong", one) and one:GetAttribute("Bucket") == "Leaves" and state.march == nil)
		use(one, bin("Fish"))
		local buckets = 0
		for _, piece in one.Character:GetChildren() do
			buckets += if piece.Name == "Bucket" then 1 else 0
		end
		check(say("another bucket instead of the first"), one:GetAttribute("Bucket") == "Fish" and buckets == 1)
		local function feed(player: any, kind: string)
			local _, number = yardOf(kind)
			use(player, bin(Zoo.Likes[kind]))
			use(player, spotOf(number, "ZooFeeder"))
		end
		use(one, spotOf(penguins, "ZooFeeder"))
		check(say("the march begins, and the bucket is gone"), heard("ZooPenguins") and state.march ~= nil and one:GetAttribute("Bucket") == nil and one.Character:FindFirstChild("Bucket") == nil)
		pass(0.2)
		check(say("twelve of them, and no hunter goes close"), #creatures.Wards == Zoo.March.count and creatures.Wards[1].wide == Zoo.March.wide)
		use(one, bin("Fish"))
		use(one, spotOf(penguins, "ZooFeeder"))
		check(say("once is enough for now, and the bucket stays"), heard("ZooFull", one) and one:GetAttribute("Bucket") == "Fish")
		local parcel = Ledger.add(ledger, "Mug", 10)
		Ledger.grab(ledger, parcel.id, one.UserId, 1)
		pass(0.1)
		check(say("picking something up puts the bucket down"), one:GetAttribute("Bucket") == nil and heard("ZooPutDown", one))
		Ledger.drop(ledger, one.UserId, 1)
		parcel.place = "Van"
		local other = { x = 1, z = 2, wide = 3 }
		table.insert(creatures.Wards, other)
		pass(Zoo.March.lasts + 1)
		check(say("they go home, and wards of others stay"), #creatures.Wards == 1 and creatures.Wards[1] == other and made.folder:GetAttribute("MarchAt") == nil)
		table.clear(creatures.Wards)

		-- The hippo.
		local hippoYard, hippo = yardOf("Hippo")
		forget()
		local before = #storage.Lying()
		check(say("its mouth is shut"), made.mouth.CanCollide == true)
		feed(one, "Hippo")
		pass(0.1)
		local lies = storage.Lying()
		check(say("it opens, and something good lies inside"), made.mouth.CanCollide == false and made.yards[hippo]:GetAttribute("Open") == true and #lies - before >= Zoo.Gifts[1] and #lies - before <= Zoo.Gifts[2])
		local mx, mz = Zoo.spot(hippoYard, 0, Zoo.Mouth.v)
		put(one, mx, mz)
		pass(Zoo.Lasts + 0.5)
		local _, out = Zoo.locally(hippoYard, where(one))
		check(say("it closes again, and nobody is inside"), made.mouth.CanCollide == true and heard("ZooSpat", one) and out < Zoo.Mouth.v - Zoo.Mouth.deep / 2)
		for _, item in storage.Lying() do
			local u, v = Zoo.locally(hippoYard, -item.position.X, item.position.Z)
			check(say("nor anything worth having"), not (math.abs(u) < Zoo.Mouth.wide / 2 and math.abs(v - Zoo.Mouth.v) < Zoo.Mouth.deep / 2))
		end
		before = #storage.Lying()
		feed(one, "Hippo")
		pass(0.1)
		check(say("a second bucket opens it, but nothing new is in there"), made.mouth.CanCollide == false and #storage.Lying() == before)
		put(one, 0, 20)

		-- Meerkats.
		local sandYard, sand = yardOf("Meerkats")
		beasts = { { hunter = { mind = {} }, x = sandYard.x, z = sandYard.z + 60, body = 3, power = 2 } }
		pass(0.1)
		check(say("hungry ones point at nothing"), made.yards[sand]:GetAttribute("Points") == nil)
		feed(one, "Meerkats")
		pass(0.1)
		local way = made.yards[sand]:GetAttribute("Points")
		check(say("fed ones point at the nearest hunter, and do not say how far"), way and way.Z > 0.99 and math.abs(way.Magnitude - 1) < 0.01)
		beasts = {}
		pass(0.1)
		check(say("nothing there, nothing to point at"), made.yards[sand]:GetAttribute("Points") == nil)

		-- Flamingos and chameleons.
		forget()
		local fx, fz = Zoo.spot(pondYard, Zoo.Pond.u, Zoo.Pond.v)
		put(one, fx, fz)
		pass(2)
		check(say("nobody hides among hungry flamingos"), one:GetAttribute("Unseen") == nil and not creatures.Overlooked(one))
		feed(two, "Flamingos")
		pass(Zoo.Still.Flamingos + 0.3)
		check(say("among fed ones you are one of them"), one:GetAttribute("Unseen") == "Flamingo" and creatures.Overlooked(one) and heard("ZooHidesFlamingo", one) and not creatures.Overlooked(two))
		root(one).AssemblyLinearVelocity = V.new(8, 0, 0)
		pass(0.1)
		check(say("until you take a step"), one:GetAttribute("Unseen") == nil and not creatures.Overlooked(one))
		root(one).AssemblyLinearVelocity = V.zero
		local dark = yardOf("Reptiles")
		put(one, Zoo.spot(dark, 0, 39))
		pass(Zoo.Still.Reptiles + 0.3)
		check(say("the chameleon shows how it is done"), one:GetAttribute("Unseen") == "Chameleon")
		put(one, 0, 20)

		-- The lion.
		forget()
		local lx, lz = Zoo.spot(lionYard, Zoo.Stands.Lion[2][2], Zoo.Stands.Lion[2][3])
		creatures.Noise("Clatter", V.new(-lx, 3, lz), 90)
		creatures.Noise("Clatter", V.new(-lx - 200, 3, lz), 200)
		pass(0.2)
		check(say("it sleeps through small things and far ones"), not heard("ZooRoar"))
		if round == 1 then
			creatures.Noise("Clatter", V.new(-lx - 10, 3, lz), 130)
			pass(0.1)
			check(say("something loud beside it, and it roars"), heard("ZooRoar") and #creatures.Wards == 1 and creatures.Wards[1].wide == Zoo.Roar.reach)
			pass(Zoo.Roar.lasts + 0.2)
			creatures.Noise("Clatter", V.new(-lx - 10, 3, lz), 130)
			pass(0.1)
			check(say("for eight seconds, and once only"), #creatures.Wards == 0)
		else
			feed(one, "Lion")
			creatures.Noise("Clatter", V.new(-lx - 10, 3, lz), 130)
			pass(0.2)
			check(say("a full lion sleeps through everything"), not heard("ZooRoar"))
		end

		-- Monkeys.
		forget()
		local apeYard, apes = yardOf("Monkeys")
		local purse, task = Ledger.add(ledger, "Mug", 30), Ledger.add(ledger, "Mug", 0)
		purse.kind = "ZooHat"
		for kind, row in RunConfig.Loot do
			if string.sub(kind, 1, 3) == "Zoo" and not row.heavy and kind ~= "ZooTreasure" then
				purse.kind = kind
			end
		end
		Ledger.grab(ledger, task.id, one.UserId, 1)
		Ledger.grab(ledger, purse.id, one.UserId, 2)
		put(one, Zoo.spot(apeYard, Zoo.Tyre.u + 4, Zoo.Tyre.v))
		pass(0.1)
		check(say("they take something, and never what a task needs"), heard("ZooStole", one) and purse.place == "World" and task.place == "Hand")
		check(say("it hangs on the tyre, where somebody can reach it"), floor[purse.id].Y > 0 and floor[purse.id].Y < 6)
		Ledger.grab(ledger, purse.id, one.UserId, 2)
		pass(1)
		check(say("they look at it for a while first"), purse.place == "Hand")
		put(one, 0, 20)
		pass(Zoo.Monkey.rest)
		Ledger.drop(ledger, one.UserId, 1)
		Ledger.drop(ledger, one.UserId, 2)
		purse.place, task.place = "Van", "Van"
		before = #storage.Lying()
		for i = 1, 3 do
			feed(one, "Monkeys")
			pass(Zoo.Lasts + 0.5)
			check(say("fed, they bring something, twice at most"), #storage.Lying() == before + math.min(i, Zoo.Monkey.most))
		end

		-- The lookout ----------------------------------------------------------------------------------------------------
		forget()
		views = {}
		local tallYard, tall = yardOf("Giraffes")
		local hx, hz = Zoo.spot(tallYard, Zoo.Head.from[1], Zoo.Head.from[2])
		put(one, hx, hz)
		pass(2)
		check(say("a hungry giraffe lifts nobody"), state.rise == nil)
		feed(two, "Giraffes")
		put(one, hx, hz)
		beasts = { { hunter = { mind = {} }, x = 10, z = 200, body = 3, power = 2 } }
		pass(Zoo.Lift.wait + 0.3)
		check(say("fed, it takes whoever stands on its head"), state.rise ~= nil and one:GetAttribute("Ride") == "Giraffe" and made.yards[tall]:GetAttribute("Rise") ~= nil)
		pass(Zoo.Lift.up + 0.5)
		check(say("up to the lookout"), one:GetAttribute("Ride") == nil and root(one).Position.Y > Zoo.Tower.high + 1 and heard("ZooView", one))
		pass(1)
		local mine, theirs = 0, 0
		for _, view in views do
			mine += if view.to == one then 1 else 0
			theirs += if view.to == two then 1 else 0
		end
		check(say("only whoever is up there sees everything"), mine >= 2 and mine <= 4 and theirs == 0 and views[1].hunters[1].Z == 200 and views[1].target ~= nil)
		pass(Zoo.View.lasts)
		views = {}
		pass(5)
		check(say("for ten seconds"), #views == 0)
		pass(Zoo.Lick - Zoo.View.lasts - 5)
		check(say("and a giraffe takes them down again"), heard("ZooLicked", one) and root(one).Position.Y < 5)
		beasts = {}
		put(one, 0, 20)

		-- The aviary -------------------------------------------------------------------------------------------------------
		forget()
		noises = {}
		state.heard = 0
		put(one, park.aviary.x + 8, park.aviary.z)
		root(one).AssemblyLinearVelocity = V.new(16, 0, 0)
		one:SetAttribute("Gait", "Sneak")
		pass(0.3)
		check(say("it echoes in there, and whoever sneaks wakes nobody"), #noises == 0 and creatures.Louder(park.aviary.x, park.aviary.z) == 2 and creatures.Louder(0, 20) == 1)
		one:SetAttribute("Gait", "Walk")
		pass(0.3)
		check(say("whoever runs makes the parrots fly up"), #noises == 1 and noises[1].loud * 2 == Zoo.Aviary.loud and made.folder:GetAttribute("Flown") ~= nil)
		check(say("and nobody finds anybody among the feathers"), creatures.Overlooked(one) and one:GetAttribute("Unseen") == "Parrots")
		pass(Zoo.Aviary.hide + 0.2)
		check(say("for a moment"), not creatures.Overlooked(one) and #noises == 1)
		root(one).AssemblyLinearVelocity = V.zero
		put(one, 0, 20)

		-- The train ----------------------------------------------------------------------------------------------------------
		forget()
		local function wait_(speedy: boolean) -- until it stands at the entrance, or runs
			for _ = 1, Zoo.Round * 10 do
				local _, speed = Zoo.nose(park, here.workspace:GetServerTimeNow() - state.starts)
				if (speed > 10) == speedy and (speedy or speed == 0) then
					return
				end
				pass(0.1)
			end
		end
		local function hop(player: any, wagon: number)
			made.train[wagon + 1]:FindFirstChild("Hop").Triggered:Fire(player)
		end
		local function beside(player: any, wagon: number)
			local at = made.train[wagon + 1].Position
			put(player, -at.X + 5, at.Z + 5)
		end
		wait_(true)
		wait_(false)
		pass(0.3)
		hop(one, 1)
		check(say("nobody gets on from far away"), one:GetAttribute("Ride") == nil)
		beside(one, 1)
		one:SetAttribute("Carrying", true)
		hop(one, 1)
		check(say("the heavy one goes into the last wagon"), one:GetAttribute("Ride") == nil and heard("ZooHeavy", one))
		beside(one, 3)
		hop(one, 3)
		check(say("where it fits"), one:GetAttribute("Ride") == "Train" and legs(one).SeatPart == made.seats[5])
		one:SetAttribute("Carrying", nil)
		beside(two, 3)
		hop(two, 3)
		local three = crew(0, 20)
		beside(three, 3)
		hop(three, 3)
		check(say("two in a wagon, and the third waits"), two:GetAttribute("Ride") == "Train" and three:GetAttribute("Ride") == nil and heard("ZooSeats", three))
		beside(three, 2)
		hop(three, 2)
		check(say("or takes another one"), three:GetAttribute("Ride") == "Train")
		here.quit(three)
		pass(0.2)
		check(say("whoever leaves the game leaves the seat"), state.riders[3] == nil and state.riders[4] == nil)
		pass(Zoo.Halt + 15)
		check(say("it takes them along"), legs(one).SeatPart == made.seats[5] and (root(one).Position - made.seats[5].Position).Magnitude < 4 and select(2, Zoo.nearest(park.track, where(one))) < 4)
		local function free(player: any): boolean
			local x, z = where(player)
			return math.abs(select(2, Zoo.nearest(park.track, x, z))) >= Zoo.Clear and land.walk(plan, 2)[math.round(z / land.Step) * land.Side + math.round((x + land.Half) / land.Step) + 1] ~= nil
		end
		legs(one).SeatPart = nil -- jump
		pass(0.1)
		check(say("jumping off puts you beside the track"), one:GetAttribute("Ride") == nil and free(one) and root(one).Position.Y < 5)
		two:SetAttribute("Frozen", true)
		pass(0.1)
		check(say("something else may take a rider, and the seat is free"), next(state.riders) == nil and two:GetAttribute("Ride") == nil)
		two:SetAttribute("Frozen", nil)
		put(two, 4, 20)
		-- On the nose.
		wait_(true)
		local nose, speed = Zoo.nose(park, here.workspace:GetServerTimeNow() - state.starts)
		put(one, Zoo.along(park.track, nose + speed * 0.5 + 1))
		local health = legs(one).Health
		pass(1)
		check(say("whoever stands on the track rides on the nose"), one:GetAttribute("Ride") == "Nose" and heard("ZooNose", one) and legs(one).Health == health)
		pass(25)
		check(say("until the next bend, and lands safely"), one:GetAttribute("Ride") == nil and free(one) and legs(one).Health == health)
		put(one, 0, 20)
		wait_(false)
		wait_(true)
		nose, speed = Zoo.nose(park, here.workspace:GetServerTimeNow() - state.starts)
		local bx, bz = Zoo.along(park.track, nose + speed * 0.5 + 3)
		local cat: any, giant: any = { hunter = { mind = {} }, x = bx, z = bz, body = 3, power = 2 }, { hunter = { mind = {} }, x = bx, z = bz, body = 12, power = 6 }
		beasts = { cat, giant }
		pass(1)
		check(say("a hunter in the way is taken along, a giant is not"), carried[cat.hunter] ~= nil and carried[giant.hunter] == nil and made.folder:GetAttribute("Bumps") == 1)
		pass(25)
		check(say("and lies beside the track after the bend"), dunked[cat.hunter] and next(state.pushed) == nil and select(2, Zoo.nearest(park.track, cat.x, cat.z)) >= Zoo.Clear)
		beasts = {}
		noises = {}
		state.heard = 0
		pass(Zoo.Round)
		local whistles = 0
		for _, noise in noises do
			whistles += if noise.loud == Places.List.Zoo.whistle then 1 else 0
		end
		check(say(`it whistles once at a crossing, {whistles}`), whistles >= #park.crossings - 1 and whistles <= #park.crossings + 1)

		-- The treasure -------------------------------------------------------------------------------------------------------
		forget()
		local left, right = spotOf(park.vault, "ZooTwin", 1), spotOf(park.vault, "ZooTwin", 2)
		goto_(one, left)
		act.began(now, left, one)
		pass(3)
		check(say("one pair of hands is not enough"), shut(park.vault) and now.spots[left].part:GetAttribute("Down") == true and heard("ZooTwins", one))
		goto_(one, right) -- lets go of the first
		act.began(now, right, one)
		pass(2)
		check(say("and nobody is in two places"), shut(park.vault))
		act.ended(now, right, one)
		if round == 1 then
			goto_(one, left)
			goto_(two, right)
			act.began(now, left, one)
			act.began(now, right, two)
			pass(0.5)
			check(say("a second is a second"), shut(park.vault))
			act.ended(now, right, two)
			pass(1)
			check(say("letting go counts"), shut(park.vault))
			act.began(now, right, two)
			pass(Zoo.Holds + 0.3)
			check(say("two people open it"), not shut(park.vault) and heard("ZooGold"))
		else
			use(one, bin("Fruit"))
			goto_(one, left)
			act.began(now, left, one)
			pass(0.1)
			check(say("a full bucket holds the lever"), heard("ZooHung", one) and one:GetAttribute("Bucket") == nil and state.hung[left] ~= nil)
			put(two, 0, 20)
			goto_(one, right)
			act.began(now, right, one)
			pass(Zoo.Holds + 0.3)
			check(say("so one person can do it, too"), not shut(park.vault) and heard("ZooGold"))
		end
		pass(5)
		check(say("and it never shuts again"), not shut(park.vault) and next(state.holding) == nil)
		-- The whistle of the keeper.
		finds.Whistle()
		pass(Zoo.Moves + 0.5)
		local every = not shut(park.vault)
		for i, yard in park.yards do
			every = every and (not yard.shift or i == park.vault or shut(i))
		end
		check(say("one blow shuts every other gate"), every)

		-- A late joiner, and the end in the middle of everything ------------------------------------------------------------
		local late = crew(0, 24)
		wait_(true)
		wait_(false)
		beside(one, 1)
		hop(one, 1)
		use(two, bin("Leaves"))
		use(two, spotOf(tall, "ZooFeeder"))
		put(two, hx, hz)
		pass(Zoo.Lift.wait + 0.5)
		use(late, bin("Fish"))
		pass(0.1)
		check(say("a late joiner is fine"), late:GetAttribute("Bucket") == "Fish" and one:GetAttribute("Ride") == "Train" and two:GetAttribute("Ride") == "Giraffe")
		act.unload(now)
		for _, player in { one, two, late } do
			for _, name in { "Ride", "Wade", "Bucket", "Unseen" } do
				check(say(`nothing stays behind: {name}`), player:GetAttribute(name) == nil)
			end
			check(say("everybody stands on the ground"), legs(player).SeatPart == nil and root(player).Position.Y < 6 and player.Character:FindFirstChild("Bucket") == nil)
		end
		check(say("and every hook is gone"), now.zoo == nil and creatures.Overlooked == nil and creatures.Louder == nil and creatures.Drag == nil and finds.Whistle == nil and #creatures.Wards == 0)
		hop(one, 1)
		here.heartbeat:Fire(1 / 30)
		act.step(now, clock)
		check(say("nobody listens any more"), one:GetAttribute("Ride") == nil)
		for _, player in { one, two, late } do
			here.quit(player)
		end
	end
	check(table.concat(here.errors, "; "), #here.errors == 0)
	return if #failed == 0 then `PASS zoo ({checks} checks)` else `{checks} checks, {#failed} failed. FAILED {table.concat(failed, "; ")}`
end
