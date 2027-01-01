--!strict
-- The jungle: swinging, bridges, the stone, plants, platforms and the gorge, first as rules and then as the server plays them with pretend
-- players, twice in a row. The map itself is checked in tests/jungle-map.luau.
return function(run: any, server: any, Field: any, theatre: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and not table.find(failed, rule) then
			table.insert(failed, rule)
		end
	end
	local here = theatre(true)
	local base = "src/run/server/"
	local Jungle = here.load("src/run/shared/Jungle.luau")
	local land = Field.of("Jungle")

	-- The swing -----------------------------------------------------------------------------------------------------
	-- Somebody runs at a vine, takes it and lets go at the best moment. push: what they hold. Gives back how far it carried them from there.
	local function best(vine: any, push: number, rate: number, floor: number, reach: number, speed: number): (number, number, number)
		local top, at, quickest = -math.huge, 0, 0
		local s = Jungle.grab(vine, vine.x, vine.z - reach, 0, speed, 0, 1)
		for i = 1, math.floor(rate * 12) do
			Jungle.swing(s, push, 1 / rate)
			local _, _, z = Jungle.at(vine, s)
			quickest = math.max(quickest, math.abs(s.w) * Jungle.Hang)
			if s.w > 0 and s.a > 0 then
				local far = z - vine.z + reach + Jungle.carry(vine, s, floor)
				if far > top then
					top, at = far, i / rate
				end
			end
		end
		return top, at, quickest
	end
	local vine = { x = 0, z = 0, y = Jungle.Tied }
	local plain, _, quick = best(vine, 0, 60, 0, 6, 16)
	local wide, _, fast = best(vine, 1, 60, 0, 6, 16)
	check(`a good swing goes about 45 studs, {math.round(plain)}`, plain > 38 and plain < 52)
	check(`a perfect one about 60, {math.round(wide)}`, wide > 54 and wide < 70)
	check(`and the server believes both, {math.round(math.max(quick, fast))} studs a second`, math.max(quick, fast) < Jungle.Fast - 8 and wide + Jungle.Hang < Jungle.Far + 15)
	for _, rate in { 20, 30, 144 } do
		local other = best(vine, 1, rate, 0, 6, 16)
		check(`a slow phone flies as far as a fast computer, {rate} frames: {math.round(other)}`, math.abs(other - wide) < 2.5)
	end
	local slow = best(vine, 0, 60, 0, 2, 0)
	check("it swings by itself, also for whoever hardly ran", slow > 35)
	local small = Jungle.grab(vine, 0, -6, 0, 16, 0, 1)
	for _ = 1, 600 do
		Jungle.swing(small, -1, 1 / 60)
	end
	local out = 0
	for _ = 1, 300 do
		Jungle.swing(small, -1, 1 / 60)
		out = math.max(out, math.abs(small.a))
	end
	check("holding back makes it small", out < Jungle.Small + 0.1)
	check("it never goes over the top", best(vine, 1, 60, 0, 9, 45) < 78)
	check("the vine in front is taken, not the one behind", Jungle.pick({ { x = 0, z = -5, y = 27 }, { x = 0, z = 6, y = 27 } }, 0, 5, 0, 0, 1) == 2)
	check("and none that is taken", Jungle.pick({ { x = 0, z = 6, y = 27 } }, 0, 5, 0, 0, 1, function()
		return false
	end) == nil)

	-- Over the gorge, on ten lands, from both sides, at a normal run of 16 studs a second.
	for seed = 1, 10 do
		local plan = land.plan(seed)
		local v = plan.vale
		for _, one in v.vines do
			if one.line then
				local way = if one.z < Jungle.Middle then 1 else -1
				local edge = Jungle.Middle - way * Jungle.Half
				-- Off the edge at a jump: it has to come within reach before they fall past it.
				local caught, t = false, 0
				local x, y, z, vy = one.x, 3.5, edge, 53
				while t < 1.5 and not caught do
					t += 1 / 60
					vy -= 196.2 / 60
					y += vy / 60
					z += way * 16 / 60
					caught = Jungle.near(one, x, y, z)
				end
				check(`seed {seed}: the vine can be reached with a jump off the edge`, caught)
				local s = Jungle.grab(one, x, z, 0, way * 16, 0, way)
				local crossed, dry = false, true
				for _ = 1, 600 do
					Jungle.swing(s, 1, 1 / 60)
					local _, hy, hz = Jungle.at(one, s)
					dry = dry and hy - 5.5 > -Jungle.Deep + Jungle.Water
					if s.w > 0 then
						crossed = crossed or (hz + way * Jungle.carry(one, s, 0) - (Jungle.Middle + way * (Jungle.Half + 2))) * way > 0
					end
				end
				check(`seed {seed}: the swing really crosses the gorge`, crossed and dry)
				local still, neutral = Jungle.grab(one, x, z, 0, way * 16, 0, way), false
				for _ = 1, 600 do
					Jungle.swing(still, 0, 1 / 60)
					local _, _, hz = Jungle.at(one, still)
					neutral = neutral or (still.w > 0 and (hz + way * Jungle.carry(one, still, 0) - (Jungle.Middle + way * (Jungle.Half + 1))) * way > 0)
				end
				check(`seed {seed}: also without holding forward`, neutral)
			end
		end
	end

	-- Bridges, platforms, the stone as rules ------------------------------------------------------------------------
	local span, lost = Jungle.span(), 0
	for i = 1, 8 do
		Jungle.tread(span, "a", true, 144, false)
		lost += Jungle.tread(span, "a", true, 176, false)
		check("it holds as long as somebody is on it", not Jungle.tears(span))
		Jungle.tread(span, "a", false, 180, false)
		check("eight crossings, eight planks", Jungle.tears(span) == (i == 8) and lost == i)
	end
	span = Jungle.span()
	Jungle.tread(span, "a", true, 144, true)
	check("a heavy load costs three", Jungle.tread(span, "a", true, 176, true) == 3 and span.planks == 5)
	local lift, creaks, downs = Jungle.lift(), nil, nil
	for i = 1, 800 do
		local phase = Jungle.carryOn(lift, i <= 500, 0.1)
		creaks = creaks or (if phase == "Creak" then i / 10 else nil)
		downs = downs or (if phase == "Down" then i / 10 else nil)
	end
	check("a platform creaks after 35 seconds and is down after 47", creaks and math.abs(creaks - 35) < 0.3 and math.abs((downs or 0) - 47) < 0.4)
	check("it waits until everybody is off, and comes up again", lift.phase == "Rise" or lift.phase == "Up")
	check("twenty five, and never the last ten", Jungle.costs(100) == 25 and Jungle.costs(30) == 20 and Jungle.costs(8) == 0)

	-- The words ---------------------------------------------------------------------------------------------------
	local Blanks = require(run.Blanks)
	local found = {}
	for _, row in Blanks.Things.Place do
		for _, word in row.words or {} do
			found[word] = (found[word] or 0) + (if row.id == "Jungle" then 1 else 100)
		end
	end
	for _, word in { "jungle", "rainforest", "temple", "safari", "swamp" } do
		check(`{word} means the jungle and nothing else`, found[word] == 1)
	end

	-- The server's part, with pretend players -------------------------------------------------------------------------
	local Places, RunConfig = here.load("src/run/shared/Places.luau"), here.load("src/run/shared/RunConfig.luau")
	local Ledger = here.load(base .. "Ledger.luau")
	local V, CF = here.Vector3, here.CFrame
	local told, hurt, trips, pits, noises, moved, crushed, all = {} :: { any }, {} :: { number }, {} :: { any }, 0, {} :: { any }, nil :: any, 0, {} :: { string }
	local beasts, carried, dunked, stuck, loose, refloat = {} :: { any }, {} :: any, {} :: any, {} :: any, nil :: any, {} :: { any }
	local ledger = Ledger.new(RunConfig)
	local floor, broken = {} :: { [number]: any }, {} :: { [number]: boolean }
	local plan = land.plan(7)
	local v = plan.vale
	here.load(base .. "Body.luau")
	here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Contains = function(at)
		return at.Z < 0
	end })
	here.stand(base .. "Services/CarryService.luau", { Refloat = function(way)
		for _, one in refloat do
			local to = way(one.at)
			if to then
				one.at = to.Position
			end
		end
	end })
	local creatures: any = {
		Hunters = function()
			return beasts
		end,
		Trip = function(x, z, _, seconds, why)
			for _, beast in beasts do
				if (beast.x - x) ^ 2 + (beast.z - z) ^ 2 < 36 then
					table.insert(trips, { seconds = seconds, why = why })
				end
			end
			return true
		end,
		Carry = function(hunter, x, z)
			carried[hunter] = { x = x, z = z }
		end,
		Dunk = function(hunter, x, z)
			dunked[hunter] = { x = x, z = z }
			for _, beast in beasts do
				if beast.hunter == hunter then
					beast.x, beast.z = x, z
				end
			end
		end,
		Stick = function(hunter, seconds)
			stuck[hunter] = seconds
		end,
		Loose = function()
			return loose and loose.x, loose and loose.z
		end,
		Move = function(x, z)
			moved = { x = x, z = z }
			loose = nil
		end,
		Noise = function(kind, _, loud, by)
			table.insert(noises, { kind = kind, loud = loud, by = by })
		end,
		Reroute = function() end,
	}
	here.stand(base .. "Services/CreatureService.luau", creatures)
	here.stand(base .. "Services/SmashService.luau", {
		Pit = function()
			pits += 1
		end,
		Crush = function(_, _, _, mighty)
			crushed = mighty
		end,
		Broken = function()
			return broken
		end,
	})
	local remote = here.make("RemoteEvent", "Vine")
	here.stand(base .. "Services/StateService.luau", { Vine = remote, Tell = function(player, why)
		table.insert(told, { who = player, why = why })
	end })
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
	function storage.High()
		return 1
	end
	function storage.Return(id, at)
		floor[id] = at + V.new(0, 0.5, 0)
	end
	storage.Float = storage.Return
	function storage.Spawn(kind, value, at)
		local item = Ledger.add(ledger, kind, value)
		floor[item.id] = at.Position
		return item
	end
	function storage.Weight()
		return false
	end
	function storage.Held(player)
		return Ledger.at(ledger, "Hand", player.UserId, 1)
	end
	function storage.Steal(player)
		local item = Ledger.drop(ledger, player.UserId, 1)
		floor[item.id] = V.new(0, -500, 0)
		return item.id, item.kind
	end
	function storage.Pocket(player, item, how)
		return how(ledger, item.id, player.UserId, 1)
	end
	function storage.Become(item, kind, value)
		item.kind, item.value = kind, value
	end
	here.stand(base .. "Services/StorageService.luau", storage)
	here.stand(base .. "Maps/ShopDress.luau", { Has = function()
		return false
	end, Put = function() end })
	local function level(x: number, z: number): number -- the same as in Outdoors
		return if Field.onDeck(plan.crossings, x, z) then 0.25 else plan.height(x, z)
	end
	local function place(at: any): any
		return CF.new(-at.X, at.Y + level(at.X, at.Z), at.Z)
	end
	local function block(parent: any, name: string, size: any, cf: any, color: any, more: any): any
		local part = here.make("Part", name, parent)
		part.Size, part.CFrame, part.Color, part.CanCollide, part.Transparency = size, cf, color, true, 0
		for key, value in more or {} do
			part[key] = value
		end
		return part
	end
	local Vines = here.load(base .. "Maps/Vines.luau")
	local bird: any = nil -- the thing to catch, once somebody has put it down
	local acts = here.load(base .. "JungleActs.luau")({
		toMap = function(position)
			return -position.X, position.Z
		end,
		everybody = function(why)
			table.insert(all, why)
		end,
		hit = function(player, damage)
			table.insert(hurt, damage)
			player.Character:FindFirstChildOfClass("Humanoid").Health -= damage
			return true
		end,
		refloat = function(way)
			local to = bird and way(bird)
			if to then
				bird = to.Position
			end
		end,
	})
	local act = acts.Vines
	local id = 0
	local function spot(player: any, x: number, z: number, low: number?) -- low: how high their feet are over the floor of the capsule, otherwise on the ground
		player.Character:PivotTo(CF.new(-x, (low or level(x, z)) + 3, z))
	end
	local function crew(x: number, z: number): any
		id += 1
		local player = here.join(id, `p{id}`, V.new(0, 3, 14))
		local root = player.Character:FindFirstChild("HumanoidRootPart")
		root.Size, root.AssemblyLinearVelocity = V.new(2, 2, 1), V.zero
		local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
		humanoid.HipHeight, humanoid.JumpHeight = 2, 7.2
		spot(player, x, z)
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
	local clock = 0
	local now: any
	local function pass(seconds: number, each: ((number) -> ())?)
		for _ = 1, math.floor(seconds * 10 + 0.5) do
			clock += 0.1
			here.now, now.now = clock, clock
			if each then
				each(0.1)
			end
			for _ = 1, 3 do
				here.heartbeat:Fire(1 / 30)
			end
			act.step(now, clock)
		end
	end

	for round = 1, 2 do
		local function say(rule: string): string
			return `round {round}: {rule}`
		end
		told, all, hurt, trips, noises, beasts, pits = {}, {}, {}, {}, {}, {}, 0
		ledger.items, floor, broken = {}, {}, {}
		local folder = here.make("Folder", "ContractMap")
		local made = Vines.build(folder, CF.new(0, 0, 0), -0.1, plan, place, block)
		for i, nest in made.nests do -- the pretend models have no middle of their own
			nest.home = CF.new(0, 0, 0)
			nest.body.CFrame = nest.home
			check(say("a nest"), nest.body:HasTag("JungleNest") and i <= 2)
		end
		check(say("every vine has its hook"), #made.vines == #v.vines and #made.bridges == 2 and #made.plants == 9 and #made.flocks == 12)
		local treasure = storage.Spawn("JungleTreasure", 375, CF.new(-20, 0.5, 60))
		now = { row = Places.List.Jungle, map = { plan = plan, folder = folder, place = place, jungle = made }, spots = {}, random = Random.new(round), reward = 2, now = clock }
		act.load(now)
		local state = now.jungle
		check(say("the gorge is a pit, except for what crosses it"), pits == #Jungle.gulf(v))
		check(say("something good lies on the plate"), state.idol and Jungle.offered(v, -floor[state.idol].X, floor[state.idol].Z) and RunConfig.Loot[ledger.items[state.idol].kind].value * 2 <= ledger.items[state.idol].value + 1)
		now.opened = clock
		local one, two = crew(0, 20), crew(4, 20)
		pass(0.3)
		check(say("nothing happens on dry ground"), one:GetAttribute("Wade") == nil and #told == 0)
		check(say("the golden sloth sleeps in a plant"), floor[treasure.id].Y < -400)

		-- Vines ---------------------------------------------------------------------------------------------------
		local index
		for i, each in v.vines do
			if not each.line and not each.deck then
				index = index or i
			end
		end
		local rope = v.vines[index]
		local function ask(player: any, what: any, number: any)
			remote.OnServerEvent:Fire(player, what, number)
		end
		ask(one, "Grab", index)
		check(say("no vine from far away"), one:GetAttribute("Vine") == nil)
		pass(0.3)
		for _, nonsense in { "x", 0, 1.5, 999, 0 / 0 } :: { any } do
			ask(one, "Grab", nonsense)
			pass(0.3)
		end
		check(say("nonsense is ignored"), one:GetAttribute("Vine") == nil)
		spot(one, rope.x, rope.z - 6)
		spot(two, rope.x + 3, rope.z - 6)
		one:SetAttribute("Carrying", true)
		ask(one, "Grab", index)
		check(say("not with full arms"), one:GetAttribute("Vine") == nil and heard("VineFull", one))
		one:SetAttribute("Carrying", nil)
		pass(0.3)
		ask(one, "Grab", index)
		ask(two, "Grab", index)
		check(say("one vine, one person"), one:GetAttribute("Vine") == index and two:GetAttribute("Vine") == nil and made.vines[index]:GetAttribute("Rider") == one.UserId)
		-- An honest swing, as their client does it. Two stands below with something in their hand.
		local gift = Ledger.add(ledger, "JungleGlow", 48)
		Ledger.grab(ledger, gift.id, two.UserId, 1)
		spot(two, rope.x + 1, rope.z)
		beasts = { { hunter = "ape", x = rope.x, z = rope.z + 4, body = 3 } }
		local s = Jungle.grab(rope, rope.x, rope.z - 6, 0, 16, 0, 1)
		local function ride(dt: number)
			Jungle.swing(s, 1, dt)
			local hx, hy, hz = Jungle.at(rope, s)
			one.Character:PivotTo(CF.new(-hx, hy - 1.5, hz))
		end
		pass(3, ride)
		check(say("an honest swing is believed"), one:GetAttribute("Vine") == index and not heard("VineBack"))
		check(say("a hunter in the way falls over for four seconds"), #trips > 0 and trips[1].seconds == Jungle.Stun and trips[1].why == "Vine")
		check(say("a teammate's thing goes along"), gift.owner == one.UserId and gift.place == "Hand" and heard("VineGot", one) and heard("VineTook", two))
		beasts = {}
		while not (s.w > 0 and s.a > 0.6) do
			pass(0.1, ride)
		end
		local hx, _, hz = Jungle.at(rope, s)
		ask(one, "Drop")
		check(say("free again"), one:GetAttribute("Vine") == nil and made.vines[index]:GetAttribute("Rider") == nil)
		pass(0.5, function()
			spot(one, hx, hz + 25, 9)
		end)
		spot(one, hx, hz + 40)
		pass(0.3)
		local root = one.Character:FindFirstChild("HumanoidRootPart")
		check(say("an honest landing counts"), not heard("VineBack") and math.abs(root.Position.Z - hz - 40) < 1 and next(state.flyers) == nil)
		-- Cheats: letting go and being somewhere else, or never hanging on the rope.
		spot(one, rope.x, rope.z - 6)
		ask(one, "Grab", index)
		pass(0.2)
		ask(one, "Drop")
		spot(one, rope.x, rope.z + 120)
		pass(0.5)
		check(say("a landing too far away is taken back"), heard("VineBack", one) and math.abs(root.Position.Z - rope.z + 6) < 2)
		told = {}
		ask(one, "Grab", index)
		pass(2, function()
			spot(one, rope.x + 60, rope.z, 30)
		end)
		check(say("whoever leaves the rope is put back"), heard("VineBack", one) and one:GetAttribute("Vine") == nil)
		told = {}
		pass(0.3)
		spot(one, rope.x, rope.z)
		ask(one, "Grab", index)
		check(say("and may try again"), one:GetAttribute("Vine") == index)
		pass(Jungle.Longest + 0.5)
		check(say("arms get tired"), one:GetAttribute("Vine") == nil and heard("VineTired", one))
		-- Somebody leaves while hanging.
		local gone = crew(rope.x, rope.z)
		pass(0.3)
		ask(gone, "Grab", index)
		check(say("the vine is taken again"), gone:GetAttribute("Vine") == index)
		here.quit(gone)
		pass(0.3)
		check(say("whoever leaves gives the vine back"), made.vines[index]:GetAttribute("Rider") == nil and next(state.riders) == nil and next(state.flyers) == nil)
		-- The tree breaks.
		spot(one, rope.x, rope.z)
		ask(one, "Grab", index)
		for i, thing in plan.things do
			if thing.piece == rope.tree then
				broken[i] = true
			end
		end
		pass(0.3)
		check(say("a tree that breaks takes its vines along"), one:GetAttribute("Vine") == nil and made.vines[index]:GetAttribute("Gone") == true)
		ask(one, "Grab", index)
		check(say("nobody takes that one again"), one:GetAttribute("Vine") == nil)
		-- A tree on the bank falls across the gorge.
		for _, each in v.vines do
			if each.line then
				for i, thing in plan.things do
					if thing.piece == each.tree and #state.logs == 0 then
						broken[i] = true
					end
				end
				pass(0.2)
			end
		end
		check(say("a tree on the bank is a way across"), #state.logs == 1)

		-- Bridges ---------------------------------------------------------------------------------------------------
		local first, second = state.decks[1], state.decks[2]
		spot(two, 0, 20)
		pass(0.5)
		for i = 1, 8 do
			spot(one, first.x, 146)
			pass(0.1)
			spot(one, first.x, 174)
			pass(0.1)
			if i == 6 then
				check(say("two planks left, and it says so"), made.bridges[1].folder:GetAttribute("Planks") == 2 and heard("BridgeWorn", one))
			end
			check(say("it still carries"), made.bridges[1].deck.CanCollide == true and math.abs(level(first.x, 160)) < 0.3)
			spot(one, first.x, 186)
			pass(0.1)
		end
		check(say("after eight crossings it hangs down"), made.bridges[1].folder:GetAttribute("Torn") == true and made.bridges[1].deck.CanCollide == false and heard("BridgeTorn"))
		check(say("as two ladders"), #made.bridges[1].hanging == 4 and made.bridges[1].hanging[1].CanCollide == true)
		check(say("and the gorge is open there"), level(first.x, 160) < -19 and pits == #Jungle.gulf(v) + 1)
		beasts = { { hunter = "troll", x = second.x, z = 150, body = 5 } }
		pass(0.2)
		check(say("a big one tears the other at once"), made.bridges[2].folder:GetAttribute("Torn") == true and carried.troll ~= nil)
		dunked.troll = nil
		pass(11)
		check(say("it sits in the gorge"), dunked.troll == nil)
		pass(1.3)
		check(say("and climbs out after twelve seconds, on the side it wanted"), dunked.troll and dunked.troll.z > Jungle.Middle + Jungle.Half)
		beasts = {}
		loose = { x = second.x, z = 160 }
		pass(0.2)
		check(say("the thing to catch never stays down there"), moved and Jungle.down(v, moved.x, moved.z) < 0.1)

		-- The gorge ---------------------------------------------------------------------------------------------------
		local wetX = v.ladders[2].x + 12
		spot(one, wetX, 160, -Jungle.Deep)
		pass(0.2)
		check(say("the stream slows"), one:GetAttribute("Wade") == 0.75)
		check(say("nobody up there catches somebody down there"), creatures.Apart(root, wetX, 140, 1) == true and creatures.Apart(root, wetX, 160, 1) == false)
		refloat = { { at = V.new(-wetX, -19, 160) } }
		pass(0.2)
		check(say("whoever is down gets washed to the bank"), refloat[1].at.Y > -1)
		refloat = {}
		local current = one:GetAttribute("Current")
		check(say("the water pulls towards the pool"), current ~= nil and -current.X * (v.pool - wetX) > 0 and current.Magnitude <= Jungle.Tow + 0.2 and current.Magnitude > 3)
		spot(one, wetX, 160 - Jungle.Half + Jungle.Lip + 2, -Jungle.Deep)
		pass(0.2)
		local slack = one:GetAttribute("Current")
		check(say("less at the ladders"), slack == nil or slack.Magnitude < current.Magnitude * 0.6)
		spot(one, v.pool, 156, -Jungle.Deep)
		pass(0.2)
		check(say("and not at all where the way out is"), one:GetAttribute("Current") == nil)
		spot(one, wetX, 160, 0.25)
		pass(0.2)
		check(say("nor high above it"), one:GetAttribute("Current") == nil)
		spot(one, wetX, 160, -Jungle.Deep)
		bird = V.new(-wetX, -18, 160)
		pass(1)
		check(say("the put down target floats"), math.abs(-bird.X - wetX) > 5 and bird.Y < -15)
		pass(45)
		check(say("and comes ashore at the slope"), math.abs(-bird.X - v.pool) < 10 and bird.Z < 149)
		bird = nil
		beasts = { { hunter = "imp", x = wetX, z = 160, body = 2 } }
		carried.imp, dunked.imp = nil, nil
		pass(4)
		check(say("a small monster drifts while it looks for a way out"), carried.imp and math.abs(carried.imp.x - wetX) > math.min(25, math.abs(v.pool - wetX) - 3))
		beasts = {}
		local boat = storage.Spawn("JungleHeavy", 93, CF.new(-v.side * 170, -10, 158))
		pass(1)
		check(say("heavy loot floats, too"), math.abs(floor[boat.id].Y + Jungle.Deep - Jungle.Water) < 1)
		pass(40)
		check(say("and lies beside the pool after forty seconds"), state.afloat[boat.id] == nil and math.abs(-floor[boat.id].X - v.pool) < 10 and floor[boat.id].Z < 149 and math.abs(floor[boat.id].Y - level(-floor[boat.id].X, floor[boat.id].Z)) < 1)
		local air = storage.Spawn("JungleRoll", 12, CF.new(0, 12, 60))
		pass(0.2)
		check(say("what is let go in the air comes down"), math.abs(floor[air.id].Y - level(0, 60)) < 1)

		-- Plants ------------------------------------------------------------------------------------------------------
		told, all = {}, {}
		local sleeping, awake
		for i in v.plants do
			if state.plants[i].gold then
				sleeping = i
			else
				awake = awake or i
			end
		end
		check(say("one plant sleeps"), sleeping and made.plants[sleeping]:GetAttribute("State") == "Sleep" and made.plants[sleeping]:GetAttribute("Gold") == true)
		local p = v.plants[awake]
		spot(one, v.plants[sleeping].x, v.plants[sleeping].z)
		pass(0.3)
		check(say("a sleeping one does not snap"), one:GetAttribute("Pinned") == nil)
		spot(one, p.x + 1, p.z)
		pass(0.2)
		local legs = one.Character:FindFirstChildOfClass("Humanoid")
		check(say("the plant holds"), one:GetAttribute("Pinned") ~= nil and legs.JumpHeight == 0 and made.plants[awake]:GetAttribute("State") == "Hold")
		local prompt = root:FindFirstChild("Tickle"):FindFirstChild("Tickle")
		prompt.Triggered:Fire(one)
		prompt.Triggered:Fire(two)
		check(say("not by oneself, and not from far"), one:GetAttribute("Pinned") ~= nil)
		spot(two, p.x + 6, p.z)
		prompt.Triggered:Fire(two)
		check(say("a friend frees at once"), one:GetAttribute("Pinned") == nil and legs.JumpHeight == 7.2 and legs.Health == 100)
		spot(two, 0, 20)
		pass(Jungle.Yawn + 0.2)
		check(say("it snaps again after a yawn"), made.plants[awake]:GetAttribute("State") == "Hold")
		pass(Jungle.Held + 0.2)
		check(say("and lets go by itself after six seconds"), one:GetAttribute("Pinned") == nil and made.plants[awake]:GetAttribute("State") == "Yawn")
		spot(one, 0, 20)
		pass(4)
		local meal = storage.Spawn("JungleGlow", 48, CF.new(-p.x - 5, level(p.x, p.z) + 0.5, p.z))
		local parcel = storage.Spawn("Parcel", 0, CF.new(-p.x - 4, level(p.x, p.z) + 0.5, p.z))
		pass(0.2)
		check(say("it eats what is thrown to it, but nothing a task needs"), floor[meal.id].Y < -400 and floor[parcel.id].Y > -400 and heard("PlantFed"))
		parcel.place = "Van"
		spot(one, p.x, p.z)
		pass(1)
		check(say("with its mouth full it snaps at nobody"), one:GetAttribute("Pinned") == nil)
		spot(one, 0, 20)
		pass(Jungle.Chews)
		check(say("polished, and worth a quarter more"), floor[meal.id].Y > -5 and meal.value == 60 and heard("PlantDone"))
		pass(30)
		check(say("only once"), meal.value == 60 and floor[meal.id].Y > -5)
		beasts = { { hunter = "cat", x = p.x, z = p.z, body = 2 } }
		pass(0.2)
		check(say("it holds a hunter for nine seconds"), stuck.cat == Jungle.Hunter)
		stuck.cat = nil
		pass(12)
		check(say("and then leaves it alone for a while"), stuck.cat == nil)
		beasts = {}
		local g = v.plants[sleeping]
		local snack = storage.Spawn("JungleRoll", 12, CF.new(-g.x - 4, level(g.x, g.z) + 0.5, g.z))
		pass(0.2)
		check(say("something else to chew on, and the treasure comes out"), floor[treasure.id].Y > -5 and floor[snack.id].Y < -400 and heard("PlantWoke") and made.plants[sleeping]:GetAttribute("Gold") == nil)

		-- Parrots -----------------------------------------------------------------------------------------------------
		noises = {}
		local flock = v.flocks[1]
		spot(one, flock.x + 5, flock.z)
		root.AssemblyLinearVelocity = V.new(0, 0, 16)
		one:SetAttribute("Gait", "Sneak")
		pass(0.3)
		local quiet = #noises
		one:SetAttribute("Gait", "Walk")
		pass(0.3)
		local loud = noises[#noises]
		check(say("sneaking passes, running does not"), quiet == 0 and loud and loud.loud == 130 and loud.by == one.UserId and made.flocks[1]:GetAttribute("Flown") ~= nil)
		local count = #noises
		pass(2)
		check(say("gone is gone for a while"), #noises == count)
		root.AssemblyLinearVelocity = V.zero
		spot(one, 0, 20)
		beasts = { { hunter = "owl", x = v.flocks[2].x, z = v.flocks[2].z, body = 3 } }
		count = #noises
		pass(0.2)
		check(say("they give a hunter away, and it does not hear itself"), made.flocks[2]:GetAttribute("Flown") ~= nil and #noises == count)
		beasts = {}

		-- Platforms ---------------------------------------------------------------------------------------------------
		local which = if state.fallen[1] then 2 else 1
		local nest = v.nests[which]
		local high = nest.y + Jungle.Up
		local bag = storage.Spawn("JungleGlow", 48, CF.new(-nest.decks[1].x, high + 0.5, nest.decks[1].z))
		spot(one, nest.decks[1].x, nest.decks[1].z, high)
		told = {}
		pass(34)
		check(say("safe for a while"), made.nests[which].low == 0 and floor[bag.id].Y > nest.y + 15 and made.deck(nest.decks[1].x, nest.decks[1].z, high) == high)
		pass(2)
		check(say("then it creaks"), heard("PerchCreak", one))
		spot(two, nest.decks[2].x, nest.decks[2].z)
		pass(13, function()
			if made.nests[which].low > 0 then
				spot(one, nest.decks[1].x, nest.decks[1].z, made.deck(nest.decks[1].x, nest.decks[1].z, 99))
			end
		end)
		local low = made.nests[which].body:GetAttribute("Phase")
		check(say("and comes down with everything on it"), low == "Down" and math.abs(floor[bag.id].Y - nest.y - 1.7) < 0.8)
		check(say("nobody is buried underneath"), two.Character:FindFirstChild("HumanoidRootPart").Position.Y > nest.y + 3.5)
		spot(one, 0, 20)
		spot(two, 4, 20)
		pass(Jungle.Rest + Jungle.Rise + 2)
		check(say("empty, it goes up again"), made.nests[which].low == 0)

		-- The stone ---------------------------------------------------------------------------------------------------
		told, all, hurt, trips = {}, {}, {}, {}
		local prize = ledger.items[state.idol]
		local class = RunConfig.Loot[prize.kind].heavy == true
		spot(one, v.temple.x + 8, v.temple.z - 4)
		if round == 1 then -- a fair swap first
			local stand = floor[prize.id]
			local wrong = storage.Spawn(if class then "JungleGlow" else "JungleHeavy", 20, CF.new(stand.X, stand.Y, stand.Z))
			local right = storage.Spawn(if class then "JungleHeavy" else "JungleGlow", 20, CF.new(stand.X, stand.Y, stand.Z))
			pass(0.3)
			Ledger.grab(ledger, prize.id, one.UserId, 2)
			pass(5)
			check(say("something of the same weight, and nothing happens"), state.rolls == nil and heard("StoneFair") and made.stone:GetAttribute("Starts") == nil)
			right.place = "Van"
			pass(0.3)
			check(say("until somebody takes that, too. Another weight does not help"), state.rolls ~= nil and wrong.place == "World")
		else
			Ledger.grab(ledger, prize.id, one.UserId, 2)
			pass(0.2)
			check(say("whoever just takes it hears a rumble"), state.rolls ~= nil and heard("StoneSoon", one))
		end
		local starts = made.stone:GetAttribute("Starts") - (1000 + clock)
		check(say("two seconds of warning"), starts > 1.5 and starts <= 2)
		legs.Health = 30
		spot(one, v.lane, v.temple.z + 6) -- on the ramp
		spot(two, v.temple.x + 9.6, v.temple.z + 2.9)
		beasts = { { hunter = "bull", x = v.lane, z = v.temple.z - 50, body = 3 } }
		pass(1.4)
		check(say("nobody is hit before"), #hurt == 0)
		pass(7)
		check(say("it costs 25 at most and never the last ten"), #hurt == 1 and hurt[1] == 20 and legs.Health == 10 and one:GetAttribute("Rolled") ~= nil)
		check(say("the niche is safe"), two.Character:FindFirstChildOfClass("Humanoid").Health == 100)
		check(say("a hunter lies flat for eight seconds"), #trips == 1 and trips[1].seconds == Jungle.Flat)
		check(say("it breaks what is in its way"), crushed == Jungle.Breaks)
		check(say("and rests in the gorge, once and for all"), state.rests and made.stone.CanCollide == true and made.stone.Position.Z < Jungle.Middle + Jungle.Half and made.stone.Position.Y < -10)
		legs.Health = 100
		beasts = {}

		Ledger.drop(ledger, one.UserId, 2)

		-- A late joiner, and the end ------------------------------------------------------------------------------------
		local late = crew(0, 24)
		pass(0.3)
		check(say("a late joiner is fine"), #here.errors == 0)
		spot(late, v.plants[awake].x, v.plants[awake].z)
		pass(0.2)
		local other
		for i, each in v.vines do
			if not state.gone[each.tree] and not each.deck then
				other = i
			end
		end
		spot(one, v.vines[other].x, v.vines[other].z, math.max(0, Jungle.hand(v.vines[other]) - 5))
		pass(0.3)
		ask(one, "Grab", other)
		check(say("still swinging at the end"), one:GetAttribute("Vine") == other and late:GetAttribute("Pinned") ~= nil)
		act.unload(now)
		check(say("nothing stays behind"), now.jungle == nil and one:GetAttribute("Vine") == nil and one:GetAttribute("Rolled") == nil and late:GetAttribute("Pinned") == nil and late.Character:FindFirstChildOfClass("Humanoid").JumpHeight == 7.2 and creatures.Apart == nil)
		check(say("what was chewed on is back"), floor[snack.id].Y > -400)
		ask(one, "Grab", other)
		here.heartbeat:Fire(1 / 30)
		check(say("and nobody listens any more"), one:GetAttribute("Vine") == nil)
		for _, player in { one, two, late } do
			here.quit(player)
		end
	end
	check(table.concat(here.errors, "; "), #here.errors == 0)
	return if #failed == 0 then `PASS jungle ({checks} checks)` else `{checks} checks, {#failed} failed. FAILED {table.concat(failed, "; ")}`
end
