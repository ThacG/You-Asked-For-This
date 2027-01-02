--!strict
-- The arctic: the rules of the cold and the ice, the lake of generated lands, and the server's part of it with pretend players.
return function(run: any, server: any, Field: any, theatre: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and not table.find(failed, rule) then
			table.insert(failed, rule)
		end
	end
	local function near(a: number, b: number): boolean
		return math.abs(a - b) < 0.6
	end
	local here = theatre(true)
	local base = "src/run/server/"
	local Cold = here.load("src/run/shared/Cold.luau")
	local V, CF = here.Vector3, here.CFrame

	-- The cold ------------------------------------------------------------------------------------------------
	local function lasts(state: any): number
		local warmth, t = Cold.Full, 0
		while warmth > 0 and t < 1000 do
			warmth, t = Cold.step(warmth, 0.1, state), t + 0.1
		end
		return t
	end
	check("seventy seconds in the open", near(lasts({}), 70))
	check("half that when wet", near(lasts({ wet = true }), 35))
	check("alone, running halves the loss", near(lasts({ running = true }), 140))
	check("two together lose nothing", lasts({ paired = true }) >= 999 and lasts({ paired = true, wet = true }) >= 999)
	check("cocoa stops the cold", lasts({ cocoa = true }) >= 999)
	local warmth, t = 0, 0
	while warmth < Cold.Full do
		warmth, t = Cold.step(warmth, 0.1, { warm = true, wet = true }), t + 0.1
	end
	check("six seconds at a warm place", near(t, 6))
	local pairs_ = Cold.pairs({ { x = 0, z = 0 }, { x = 7, z = 0 }, { x = 30, z = 0 }, { x = 38.5, z = 0 } })
	check("closer than eight studs", pairs_[1] and pairs_[2] and not pairs_[3] and not pairs_[4])
	check("alone is never a pair", not Cold.pairs({ { x = 0, z = 0 } })[1])
	check("the ice costs fifteen", Cold.cost(100) == 15 and Cold.cost(30) == 15)
	check("never the last fifteen", Cold.cost(20) == 5 and Cold.cost(15) == 0 and Cold.cost(3) == 0)

	-- The ice -------------------------------------------------------------------------------------------------
	local lake = Cold.lake(3)
	Cold.shelter(lake, -28, 112, 9, 9)
	local ice = Cold.ice(lake)
	local middle = assert(Cold.cell(lake, 5, 145))
	check("no web under the hut", not Cold.crack(ice, Cold.cell(lake, -28, 112), 0))
	check("a web first", Cold.crack(ice, middle, 0) and not Cold.hole(ice, 5, 145))
	check("no second web there", not Cold.crack(ice, middle, 0.5))
	local opened = Cold.tick(ice, 1)
	check("still whole after a second", #opened == 0)
	opened = Cold.tick(ice, 1.25)
	check("a hole after 1.2 seconds", opened[1] == middle and Cold.hole(ice, 5, 145) == middle)
	local _, closed = Cold.tick(ice, 40)
	check("open for a while", #closed == 0)
	_, closed = Cold.tick(ice, 47)
	check("frozen over after 45 seconds", closed[1] == middle and not Cold.hole(ice, 5, 145))
	local count = 0
	for index in lake.mask do
		count += if Cold.crack(ice, index, 100) then 1 else 0
	end
	check("never all of it", count == Cold.Holes)
	-- Even with every square cracked there is a way out of the water.
	for index in lake.mask do
		ice.cells[index] = { open = true, at = 100 }
	end
	local bx, bz = Cold.bank(ice, 0, 140)
	check("out onto the snow", not Cold.cell(lake, bx, bz))
	table.clear(ice.cells)
	ice.cells[middle] = { open = true, at = 0 }
	bx, bz = Cold.bank(ice, 5, 145)
	check("climbs out at the nearest edge", not Cold.hole(ice, bx, bz) and (bx - 5) ^ 2 + (bz - 145) ^ 2 < 100)
	check("the big ones break it with every step", Cold.breaks({ body = 5 }, 2, false) and Cold.breaks({ body = 3 }, 3, false))
	check("small ones only when they charge", not Cold.breaks({ body = 3 }, 1, false) and Cold.breaks({ body = 3 }, 1, true))
	check("ghosts, diggers and swarms never", not Cold.breaks({ walls = true, body = 3 }, 4, true) and not Cold.breaks({ under = true, body = 3 }, 4, true) and not Cold.breaks({ body = 2 }, 4, true))
	check("inside an igloo", Cold.inside("BigIgloo", 0, 0, 0, 0, 0) and Cold.inside("BigIgloo", 40, 60, math.pi / 2, 40, 60))
	check("not in front of it", not Cold.inside("BigIgloo", 0, 0, 0, 0, 12) and not Cold.inside("BigIgloo", 0, 0, math.pi / 2, 12, 0))
	check("turned with the building", Cold.inside("BigIgloo", 0, 0, math.pi / 2, -10, 0) and not Cold.inside("BigIgloo", 0, 0, math.pi / 2, 10, 0))

	-- The land ------------------------------------------------------------------------------------------------
	local field = Field.of("Arctic")
	local Gadgets = here.load(base .. "Backrooms/Gadgets.luau")
	local Places = here.load("src/run/shared/Places.luau")
	local Furniture = here.load("src/run/shared/Furniture.luau")
	local DepthMap = nil
	for seed = 1, 60 do
		local plan = field.plan(seed)
		local ground = plan.lake
		check("there is a lake", ground ~= nil)
		local count = { Brazier = 0, Cocoa = 0, Horn = 0 } :: { [string]: number }
		local gadgets = Gadgets.place("Arctic", plan, field, seed)
		for _, one in gadgets do
			count[one.kind] += 1
		end
		check("ten fire baskets", count.Brazier >= 10)
		check("one pot of cocoa and one horn", count.Cocoa == 1 and count.Horn == 1)
		for _, spot in { plan.chicken, plan.hunter } do
			check("nobody starts on thin ice", not Cold.cell(ground, spot.x, spot.z))
		end
		for _, list in { plan.hides, plan.food } do
			for _, spot in list do
				check("nothing waits on thin ice", not Cold.cell(ground, spot.x, spot.z))
			end
		end
		for _, thing in plan.things do
			check("only the hut and floes stand on the ice", thing.kind == "IceHut" or thing.kind == "IceFloe" or math.abs(thing.x) >= 60 + thing.w / 2 - 0.1 or math.abs(thing.z - 140) >= 60 + thing.d / 2 - 0.1)
		end
		for _, one in gadgets do
			check("no task or fire on the ice", not Cold.cell(ground, one.x, one.z))
		end
		-- The way home never leads over the ice alone: with every square of it gone, everybody still gets everywhere.
		local without = table.clone(plan)
		without.walls = table.clone(plan.walls)
		for index in ground.mask do
			local x, z = Cold.centre(ground, index)
			table.insert(without.walls, { x = x, z = z, w = Cold.Cell, d = Cold.Cell })
		end
		local whole, round = field.walk(plan, 2), field.walk(without, 2)
		local function at(x: number, z: number): number
			return math.round(z / 2) * 181 + math.round((x + 180) / 2) + 1
		end
		local lost, all = 0, 0
		for id in whole do
			local x, z = (id - 1) % 181 * 2 - 180, (id - 1) // 181 * 2
			if not Cold.cell(ground, x, z) then
				all += 1
				lost += if round[id] then 0 else 1
			end
		end
		check("a way round over snow", lost / all < 0.01)
		for _, home in plan.homes do
			check("home without the lake", round[at(home.x + home.outX * 20, home.z + home.outZ * 20)] ~= nil and round[at(home.x, home.z)] ~= nil)
		end
		for _, spot in { plan.chicken, plan.hunter } do
			local found = false -- right at the shore the squares taken away reach a step onto the snow
			for dx = -4, 4, 2 do
				for dz = -4, 4, 2 do
					found = found or round[at(spot.x + dx, spot.z + dz)] ~= nil
				end
			end
			check("the job without the lake", found)
		end
		for _, one in gadgets do
			check("every fire without the lake", round[at(one.x + one.outX * 3, one.z + one.outZ * 3)] ~= nil or round[at(one.x, one.z)] ~= nil)
		end
		local rooms = 0
		for _, piece in plan.pieces do
			if piece.kind == "PolarStation" or piece.kind == "ParcelCabin" then
				rooms += 1
				local out = if piece.kind == "PolarStation" then 0 else 6
				local x, z = piece.x - math.sin(piece.turn) * out, piece.z + math.cos(piece.turn) * out
				check(`{piece.kind} is walked into`, whole[at(x, z)] ~= nil and Cold.inside(piece.kind, piece.x, piece.z, -piece.turn, x, z))
			end
		end
		check("station and workshop", rooms == 2)
		for _, home in plan.homes do
			check("igloos are warm and walked into", whole[at(home.x, home.z)] ~= nil and Cold.inside("BigIgloo", home.x, home.z, math.atan2(home.outX, home.outZ), home.x, home.z))
		end
	end

	-- The server's part, with pretend players ----------------------------------------------------------------
	local told, pits, noises, iced = {}, {}, 0, {} :: { [any]: any }
	local beasts, loose = {} :: { any }, nil :: { x: number, z: number }?
	local capsule = false
	local broken = {} :: { [number]: boolean }
	local Body = here.load(base .. "Body.luau")
	here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Home = function()
		return capsule
	end })
	local dunked, moved = {}, 0
	here.stand(base .. "Services/CreatureService.luau", {
		Hunters = function()
			return beasts
		end,
		Loose = function()
			return if loose then loose.x else nil, if loose then loose.z else nil
		end,
		Move = function()
			moved += 1
		end,
		Dunk = function(hunter, x, z, seconds)
			table.insert(dunked, { hunter = hunter, x = x, z = z, seconds = seconds })
		end,
		Noise = function()
			noises += 1
		end,
		Reroute = function() end,
	})
	here.stand(base .. "Services/CurseService.luau", {
		Safe = function(player)
			return iced[player] ~= nil
		end,
		Freeze = function(player, seconds)
			iced[player] = seconds
			player:SetAttribute("Frozen", 1000 + here.now + seconds)
			return true
		end,
		Thaw = function(player)
			iced[player] = nil
			player:SetAttribute("Frozen", nil)
		end,
	})
	here.stand(base .. "Services/SmashService.luau", {
		Broken = function()
			return broken
		end,
		Stands = function()
			return true
		end,
		Pit = function(rect, open)
			pits[rect] = if open then true else nil
		end,
	})
	here.stand(base .. "Services/StateService.luau", { Tell = function(player, why)
		table.insert(told, { player = player, why = why })
	end })
	local lying, slid = {} :: { any }, {}
	here.stand(base .. "Services/StorageService.luau", {
		Lying = function()
			return lying
		end,
		Return = function(id, at)
			slid[id] = at
		end,
	})
	local plan = field.plan(5)
	local function place(at: any): any
		return CF.new(-at.X, at.Y, at.Z)
	end
	local folder = here.make("Folder", "ContractMap")
	folder:SetAttribute("FloorY", -0.1)
	local slabs = {}
	for index in plan.lake.mask do
		slabs[index] = here.make("Part", "IceSlab")
	end
	local spots = {}
	for _, one in Gadgets.place("Arctic", plan, field, 5) do
		local part = here.make("Part", "Gadget")
		part.Position = V.new(-one.x, 1, one.z)
		local prompt = here.make("ProximityPrompt", "Gadget")
		table.insert(spots, { part = part, at = one, prompt = prompt, readyAt = 0 })
	end
	local rests, hurt = {}, {}
	local acts = here.load(base .. "ArcticActs.luau")({
		toMap = function(position)
			return -position.X, position.Z
		end,
		everybody = function() end,
		rest = function(now, index, seconds)
			rests[index] = seconds
		end,
		hit = function(player, damage, why)
			table.insert(hurt, { player = player, damage = damage, why = why })
			player.Character:FindFirstChildOfClass("Humanoid").Health -= damage
			return true
		end,
	})
	local act = acts.Cold
	local now: any = { row = Places.List.Arctic, map = { plan = plan, folder = folder, place = place, ice = slabs }, spots = spots, random = Random.new(1), now = 0, opened = 0 }
	act.load(now)
	local lit = 0
	for _, spot in spots do
		lit += if spot.at.kind == "Brazier" and spot.part:GetAttribute("Burns") then 1 else 0
	end
	check("half of the baskets burn", lit == 5)
	local function position(player: any, x: number, z: number, y: number?)
		local root = player.Character:FindFirstChild("HumanoidRootPart")
		root.CFrame = CF.new(-x, y or 3, z)
	end
	local function crew(id: number, x: number, z: number): any
		local player = here.join(id, `p{id}`, V.new(-x, 3, z))
		local root = player.Character:FindFirstChild("HumanoidRootPart")
		root.Size, root.AssemblyLinearVelocity = V.new(2, 2, 1), V.zero
		player.Character:FindFirstChildOfClass("Humanoid").HipHeight = 2
		return player
	end
	local clock = 0
	local function pass(seconds: number)
		for _ = 1, math.floor(seconds * 10 + 0.5) do
			clock += 0.1
			here.now, now.now = clock, clock
			act.step(now, clock)
		end
	end
	-- Somewhere out in the cold, away from every fire: far from the start on the snow.
	local cold = { x = 40, z = 20 }
	local one = crew(1, cold.x, cold.z)
	pass(35)
	check("half gone after 35 seconds", math.abs(one:GetAttribute("Warmth") - 50) <= 2)
	one:SetAttribute("LootWarm", true)
	local lamp = one:GetAttribute("Warmth")
	pass(8)
	check("a northern light in the hand: a quarter of the cold", math.abs(lamp - one:GetAttribute("Warmth") - 8 / 70 * 100 / 4) <= 1.5)
	one:SetAttribute("LootWarm", nil)
	local two = crew(2, cold.x + 4, cold.z)
	local held = one:GetAttribute("Warmth")
	pass(20)
	check("two together stay as they are", one:GetAttribute("Warmth") == held and two:GetAttribute("Warmth") == 100)
	position(two, cold.x + 60, cold.z)
	capsule = true
	pass(7)
	check("the capsule fills it up", one:GetAttribute("Warmth") == 100)
	capsule = false
	pass(71)
	check("a block of ice at nothing", iced[one] == Cold.Iced and one:GetAttribute("Warmth") == Cold.Back)
	check("it costs fifteen", hurt[1] and hurt[1].damage == 15 and hurt[1].why == "IceCold")
	local prompt
	for _, item in one.Character:GetDescendants() do
		if item.ClassName == "ProximityPrompt" then
			prompt = item
		end
	end
	check("a colleague gets a prompt", prompt and prompt.HoldDuration == Cold.Thaw)
	if prompt then
		prompt.Triggered:Fire(one)
		check("not from the inside", iced[one] ~= nil)
		prompt.Triggered:Fire(two)
		check("not from far away", iced[one] ~= nil)
		position(two, cold.x + 4, cold.z)
		iced[two] = nil -- who was left out there froze too
		two:SetAttribute("Frozen", nil)
		prompt.Triggered:Fire(two)
		check("broken out by a colleague", iced[one] == nil)
	end
	position(two, -40, 30)
	-- Fires and cocoa
	local basket, cocoa, horn = nil, nil, nil
	for index, spot in spots do
		if spot.at.kind == "Brazier" and not spot.part:GetAttribute("Burns") then
			basket = index
		elseif spot.at.kind == "Cocoa" then
			cocoa = index
		elseif spot.at.kind == "Horn" then
			horn = index
		end
	end
	local thing = plan.things[spots[basket].at.thing]
	act.use(now, basket, one)
	check("lit for a minute", spots[basket].part:GetAttribute("Burns") and rests[basket] == Cold.Burns)
	position(one, thing.x + 6, thing.z)
	local before = one:GetAttribute("Warmth")
	pass(3)
	check("warm beside the fire", one:GetAttribute("Warmth") > before)
	folder:SetAttribute("Gust", 1)
	local burning = 0
	for _, spot in spots do
		burning += if spot.part:GetAttribute("Burns") then 1 else 0
	end
	pass(0.2)
	local after = 0
	for _, spot in spots do
		after += if spot.part:GetAttribute("Burns") then 1 else 0
	end
	check("a gust takes one fire", after == burning - 1)
	pass(200)
	check("fires burn down", spots[basket].part:GetAttribute("Burns") == nil)
	position(one, cold.x, cold.z)
	pass(1)
	iced[one] = nil
	one:SetAttribute("Frozen", nil)
	before = one:GetAttribute("Warmth")
	act.use(now, cocoa, one)
	pass(10)
	check("cocoa holds off the cold", one:GetAttribute("Warmth") == before)
	act.use(now, cocoa, one)
	check("one cup each", told[#told].why == "CocoaGone")
	-- The horn warms only while it is held, and it is loud.
	local cat = plan.pieces[plan.things[spots[horn].at.thing].piece]
	position(one, cat.x + 9, cat.z)
	spots[horn].part.Position = V.new(-(cat.x + 6), 1, cat.z)
	pass(45)
	iced[one] = nil
	one:SetAttribute("Frozen", nil)
	before = one:GetAttribute("Warmth")
	act.began(now, horn, one)
	pass(3)
	check("the horn keeps warm and wakes everybody", one:GetAttribute("Warmth") > before and noises >= 2 and folder:GetAttribute("Horn") ~= nil)
	act.ended(now, horn, one)
	check("let go and it is quiet", folder:GetAttribute("Horn") == nil)

	-- Running cracks the ice, and whoever stays falls in.
	iced[one] = nil
	one:SetAttribute("Frozen", nil)
	local lakeNow = plan.lake
	local index = assert(Cold.cell(lakeNow, 5, 145))
	position(one, 5, 140)
	one:SetAttribute("Gait", "Walk")
	pass(1)
	for step = 1, 10 do
		position(one, 5, 140 + step * 0.6 + step % 2 * 1.2) -- up to 18 a second, as uneven as the network makes it
		pass(0.1)
	end
	check("walking is safe", slabs[index]:GetAttribute("State") == nil)
	one:SetAttribute("Gait", "Sprint")
	position(one, 5, 141)
	pass(0.3)
	position(one, 5, 144)
	pass(0.1)
	check("running makes a white web", slabs[index]:GetAttribute("State") == "Web")
	lying = { { id = 7, position = V.new(-5, 1, 145) } }
	position(one, 5, 145, 3)
	pass(1.3)
	check("then a hole", slabs[index]:GetAttribute("State") == "Hole" and next(pits) ~= nil)
	check("what lay there slides to the edge", slid[7] ~= nil and not Cold.hole(Cold.ice(lakeNow), -slid[7].X, slid[7].Z))
	position(one, 5, 145, -2)
	beasts = { { x = 5, z = 145, body = 4, power = 3, charging = false, hunter = "big" } }
	loose = { x = 5, z = 145 }
	pass(1.3)
	local out = one.Character:FindFirstChild("HumanoidRootPart").Position
	check("climbed out, wet and cold", not (math.abs(-out.X - 5) < 5 and math.abs(out.Z - 145) < 5) and one:GetAttribute("Wet") == true and one:GetAttribute("Warmth") <= Cold.Bath)
	check("a hunter lies in the water for six seconds", dunked[1] and dunked[1].seconds == Cold.Dunk and dunked[1].hunter == "big")
	check("the thing to catch is put back", moved >= 1)
	beasts, loose = {}, nil
	pass(46)
	check("frozen over again", slabs[index]:GetAttribute("State") == nil and next(pits) == nil)
	act.unload(now)
	check("nothing stays behind", one:GetAttribute("Warmth") == nil and one:GetAttribute("Wet") == nil and two:GetAttribute("Warmth") == nil)
	check(table.concat(here.errors, "; "), #here.errors == 0)
	-- A second round starts from the beginning.
	now.cold = nil
	iced[one] = nil
	one:SetAttribute("Frozen", nil)
	position(one, cold.x, cold.z)
	act.load(now)
	pass(1)
	check("a new round starts warm", one:GetAttribute("Warmth") >= 98 and slabs[index]:GetAttribute("State") == nil)

	return `arctic: {checks - #failed} passed, {#failed} failed{if #failed > 0 then "\nFAILED: " .. table.concat(failed, " | ") else ""}`
end
