--!strict
-- What the seven monsters do to people and their things on the pretend server: toll, load, hugs, pointing, leaving, and a second round.
return function(theatre: any, Layout: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass then
			table.insert(failed, rule)
		end
	end
	local base = "src/run/server/"
	local here = theatre(true)
	local V, CF = here.Vector3, here.CFrame
	local told = {} :: { string }
	local held, pockets, lying, hits = {} :: { [any]: any }, {} :: { [any]: any }, {} :: { any }, {} :: { any }
	here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Contains = function(at)
		return at.Z < 0
	end })
	here.stand(base .. "Floor.luau", { at = function()
		return 0
	end, map = function(at)
		return -at.X, at.Z
	end })
	here.stand(base .. "Services/SmashService.luau", { Near = function()
		return {}
	end, Knock = function() end, Breach = function() end })
	here.stand(base .. "Services/StateService.luau", { Tell = function(player, why)
		table.insert(told, `{player.Name} {why}`)
	end })
	local function find(id: number): (any, number?)
		for i, one in lying do
			if one.id == id then
				return one, i
			end
		end
		return nil, nil
	end
	here.stand(base .. "Services/StorageService.luau", { Held = function(player)
		return held[player]
	end, Steal = function(player)
		local one = held[player]
		held[player] = nil
		return one and one.id
	end, Pockets = function(id, fits)
		local list = {}
		for player, one in pockets do
			if player.UserId == id and fits(one) then
				table.insert(list, { slot = 1 })
			end
		end
		return list
	end, Pick = function(player)
		local one = pockets[player]
		pockets[player] = nil
		return one and one.id
	end, Return = function(id, at)
		local one = find(id)
		if one then
			one.position = at
		else
			table.insert(lying, { id = id, position = at })
		end
	end, Lying = function()
		return lying
	end, At = function(id)
		local one = find(id)
		return one and one.position
	end, Float = function(id, at)
		local one = find(id)
		if one then
			one.position = at
		end
	end, Weight = function()
		return false
	end, Spawn = function() end })

	local Visitors = here.load(base .. "Services/VisitorService.luau")
	local Brain = here.load(base .. "Creatures/Brain.luau")
	local Kinds = here.load(base .. "Creatures/Kinds.luau")
	local Grid = here.load(base .. "Creatures/Grid.luau")
	local Loot = here.load("src/run/shared/RunConfig.luau").Loot
	Visitors.Hit = function(player, why)
		table.insert(hits, `{player.Name} {why}`)
	end
	local heavy, light
	local Trades = here.load("src/run/shared/Trades.luau")
	local kinds = {}
	for kind in Loot do
		table.insert(kinds, kind)
	end
	table.sort(kinds)
	for _, kind in kinds do
		local no = Trades.refuses(kind)
		heavy = heavy or (Loot[kind].heavy and no ~= "TradeNo" and kind) or nil
		light = light or (not Loot[kind].heavy and no == nil and kind) or nil
	end
	check("there is something heavy and something light", heavy and light)

	local plan = Layout.plan(3)
	local floor = Grid.new(Layout, plan, 1)
	local spot = plan.loot[4]
	local crew: { any } = {}
	local function stands(player: any, x: number, z: number)
		player.Character.PrimaryPart.CFrame = CF.new(-x, 3, z)
	end
	local scene: any, animal: any
	local function bring(name: string, crowd: number): any
		table.clear(told)
		table.clear(held)
		table.clear(pockets)
		table.clear(lying)
		table.clear(hits)
		for i, player in crew do
			stands(player, if i <= crowd then spot.x + i else 0, if i <= crowd then spot.z else -5)
		end
		local rooms = {}
		for _, room in plan.rooms do
			table.insert(rooms, { x = room.box.x, z = room.box.z })
		end
		local mind: any = { kind = Kinds.List[name] }
		mind.x, mind.z, mind.yaw, mind.events, mind.known, mind.mode, mind.since, mind.planAt, mind.speed, mind.path = spot.x, spot.z, 0, {}, {}, "Wait", 0, 0, 0, {}
		mind.random = { NextNumber = function()
			return 0.99
		end }
		local model = here.make("Model", name, here.workspace)
		model.PrimaryPart = here.make("Part", "Root", model)
		model.PrimaryPart.Position = V.new(-spot.x, 3, spot.z)
		animal = { name = name, mind = mind, model = model, scale = 1, world = { floor = floor, rooms = rooms, people = {}, depth = 1, now = 10, lures = {} } }
		scene = { open = true, now = 10, hunters = { animal }, map = { plan = plan, place = function(at)
			return CF.new(-at.X, at.Y, at.Z)
		end } }
		Visitors.Bring(scene, animal, false)
		return mind
	end
	local function heard(what: string): boolean
		return table.find(told, what) ~= nil
	end
	local function press(player: any)
		Visitors.Step(scene, animal, false)
		animal.offer.Triggered:Fire(player)
	end
	local function item(id: number, kind: string): any
		return { id = id, kind = kind }
	end

	for count, names in { { "Ann" }, { "Ben", "Cyd", "Dee" } } do -- alone, then all four
		for _, name in names do
			table.insert(crew, here.join(#crew + 1, name, V.new(0, 3, -5)))
			crew[#crew].Character.PrimaryPart.Size = V.new(2, 2, 1)
		end
		local ann, crowd = crew[1], #crew

		-- The troll
		for round = 1, 2 do
			local mind = bring("Troll", crowd)
			mind.post = { x = mind.x, z = mind.z }
			press(ann)
			check("empty hands pay nothing", heard("Ann TollEmpty") and not mind.paid)
			held[ann] = item(1, light)
			scene.open = false
			press(ann)
			check("nobody pays when the contract is over", held[ann] ~= nil)
			scene.open = true
			stands(ann, 0, -5)
			press(ann)
			check("nobody pays from the capsule", held[ann] ~= nil)
			stands(ann, spot.x + 60, spot.z)
			press(ann)
			check("nobody pays from far away", held[ann] ~= nil)
			stands(ann, spot.x + 1, spot.z)
			press(ann)
			check("one thing opens the way for everybody", held[ann] == nil and heard("Ann TollPaid") and heard(`{crew[crowd].Name} TollPaid`) and #lying == 0)
			pockets[ann] = item(2, light)
			press(ann)
			check("he takes nothing while the way is free", pockets[ann] ~= nil)
			scene.now, mind.owed = 10 + Kinds.Toll.passes + 1, 2
			press(ann)
			check("after a shove he wants two, also out of a pocket", pockets[ann] == nil and heard("Ann TollMore"))
			Visitors.Event(scene, animal, { "Shove", ann.UserId, spot.x + 9, spot.z })
			check("a shove reaches the one he means", #hits == 1 and string.find(hits[1], "Ann "))
			Visitors.Empty(scene, animal)
			check(`round {round}: everything he took lies on the floor again`, #lying == 2 and animal.till == nil)
			Visitors.Empty(scene, animal)
			check("but only once", #lying == 2)
			Visitors.Unload()
		end

		-- The elephant
		for _ = 1, 2 do
			local mind = bring("Elephant", crowd)
			Visitors.Step(scene, animal, false)
			check("no load on a stranger", not animal.offer.Enabled)
			mind.friend, mind.rides = ann.UserId, true
			held[ann] = item(5, light)
			press(ann)
			check("only heavy things", heard("Ann ElephantHeavy") and held[ann] ~= nil)
			if crowd > 1 then
				held[crew[2]] = item(6, heavy)
				press(crew[2])
				check("only its friend", heard("Ben ElephantStranger") and held[crew[2]] ~= nil)
			end
			held[ann] = item(7, heavy)
			press(ann)
			check("its friend loads it", held[ann] == nil and animal.cargo == 7 and mind.haul)
			mind.x += 10
			Visitors.Step(scene, animal, false)
			check("whoever takes the load back has it back", animal.cargo == nil and mind.haul == nil)
			animal.cargo, mind.haul = 7, { by = ann.UserId }
			local one = find(7)
			one.position = V.new(-mind.x, 5, mind.z)
			Visitors.Step(scene, animal, false)
			check("the load rides on top", (find(7)).position.Y > 5)
			Visitors.Event(scene, animal, { "Unload" })
			check("and is put down", animal.cargo == nil and (find(7)).position.Y < 1 and heard("Ann ElephantUnloaded"))
			Visitors.Unload()
		end

		-- The new colleague
		for _ = 1, 2 do
			local mind = bring("Noob", crowd)
			table.insert(lying, { id = 9, position = V.new(-spot.x, 0, spot.z + 15) })
			check("nobody to point for yet", not Visitors.Point(scene, ann, 0, 1))
			press(ann)
			Visitors.Event(scene, animal, table.remove(mind.events))
			check("hello makes a friend", ann:GetAttribute("CanPoint") == "Noob" and heard("Ann NoobFriend"))
			check("he goes for what they look at", Visitors.Point(scene, ann, 0, 1) and mind.errand and mind.errand.id == 9 and heard("Ann PointedAt"))
			mind.errand = nil
			check("not twice at once", Visitors.Point(scene, ann, 0, 1) and mind.errand == nil)
			scene.now += Kinds.Point.rest + 1
			check("nothing that way", Visitors.Point(scene, ann, 0, -1) and mind.errand == nil and heard("Ann PointedNowhere"))
			if crowd > 1 then
				check("nobody else may send him", not Visitors.Point(scene, crew[2], 0, 1))
				Visitors.Event(scene, animal, { "Friend", 2 })
				check("one friend at a time", ann:GetAttribute("CanPoint") == nil and crew[2]:GetAttribute("CanPoint") == "Noob")
			end
			Visitors.Event(scene, animal, { "PickUp", 9 })
			mind.haul = { id = 9 }
			lying[1].position = V.new(-mind.x, 0, mind.z)
			Visitors.Step(scene, animal, true)
			check("knocked over he drops it", animal.cargo == nil and #lying == 1)
			Visitors.Unload()
			for _, player in crew do
				check("the whistle is gone afterwards", player:GetAttribute("CanPoint") == nil)
			end
			check("and nobody can be sent any more", not Visitors.Point(scene, ann, 0, 1) and not Visitors.Point(nil, ann, 0, 1))
		end

		-- The baby
		for _ = 1, 2 do
			local mind = bring("Baby", crowd)
			mind.mode = "Hug"
			Visitors.Event(scene, animal, { "Hold", ann.UserId, 4 })
			Visitors.Step(scene, animal, false)
			check("a hug holds on", (ann:GetAttribute("Hugged") or 0) > 0)
			Visitors.Step(scene, animal, true)
			check("and lets go when the baby cannot hold", ann:GetAttribute("Hugged") == nil)
			Visitors.Event(scene, animal, { "Hold", ann.UserId, 4 })
			Visitors.Unload()
			check("and when the contract is over", ann:GetAttribute("Hugged") == nil)
			ann.Character.Humanoid.Health = 0
			animal.hugged = nil
			Visitors.Event(scene, animal, { "Hold", ann.UserId, 4 })
			check("nobody is hugged who is down", ann:GetAttribute("Hugged") == nil)
			ann.Character.Humanoid.Health = 100
		end

		-- The crab, the nutcracker and the bat
		local mind = bring("GiantCrab", crowd)
		pockets[ann] = item(11, light)
		Visitors.Event(scene, animal, { "Snip", ann.UserId })
		check("a snip opens one pocket, and nothing is lost", pockets[ann] == nil and #lying == 1 and heard("Ann PocketOpen"))
		Visitors.Event(scene, animal, { "Snip", ann.UserId })
		check("an empty pocket stays empty", #lying == 1)
		mind = bring("Nutcracker", crowd)
		mind.mode, mind.target, mind.serves = "Follow", ann.UserId, 99
		local nuts = 0
		Visitors.Crack = function()
			nuts += 1
			return nuts > 1
		end
		press(ann)
		check("nothing here to crack", heard("Ann NothingToCrack") and not mind.cracked)
		if crowd > 1 then
			press(crew[2])
			check("he only serves one", heard("Ben NotYourGuard") and nuts == 1)
		end
		press(ann)
		check("then a lock", mind.cracked and heard("Ann NutCracked"))
		Visitors.Step(scene, animal, false)
		check("only one nut", not animal.offer.Enabled)
		mind = bring("Bat", crowd)
		mind.ping = 9
		Visitors.Step(scene, animal, false)
		check("everybody sees the ring", animal.model:GetAttribute("Ring"))
		mind.ping = nil
		Visitors.Step(scene, animal, false)
		check("and its end", animal.model:GetAttribute("Ring") == nil)
	end

	-- Somebody leaves in the middle
	local ann = crew[1]
	local mind = bring("Noob", 4)
	press(ann)
	Visitors.Event(scene, animal, table.remove(mind.events))
	mind = bring("Troll", 4)
	here.quit(ann)
	Visitors.Forget(ann)
	check("whoever left points at nothing", not Visitors.Point(scene, ann, 0, 1))
	check("what happens to them does nothing", pcall(function()
		for _, event in { { "Hold", 1, 4 }, { "Shove", 1, 0, 0 }, { "Snip", 1 }, { "Found", 1 }, { "Salute", 1 }, { "Friend", 1 } } do
			Visitors.Event(scene, animal, event)
		end
	end) and #hits == 0)

	for _, rule in failed do
		print(`failed: {rule}`)
	end
	return `{checks - #failed} passed, {#failed} failed`
end
