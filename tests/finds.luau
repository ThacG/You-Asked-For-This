--!strict
-- What only some maps have. Without a part: the dice, what lies in the chests, and with a part, the plans of some places with every find
-- in them, one at a time and all together.
return function(run: any, server: any, shop: any, maze: any, part: { string }?): string
	local Finds, Furniture, Items, Ages, Places = require(run.Finds), require(run.Furniture), require(run.Parent.Parent.common.shared.Items), require(run.Ages), require(run.Places)
	local Secrets, Field, Lands, Gadgets, Smash = require(server.Backrooms.Secrets), require(server.Open.Field), require(server.Open.Lands), require(server.Backrooms.Gadgets), require(server.Smash)
	local failed: { [string]: number }, checks, notes = {}, 0, {}
	local function check(ok: any, what: string)
		checks += 1
		if not ok then
			failed[what] = (failed[what] or 0) + 1
		end
	end
	local function result(): string
		local bad = {}
		for what, count in failed do
			table.insert(bad, `{what} x{count}`)
		end
		table.sort(bad)
		return `{checks} checks, {#bad} failed\n{table.concat(notes, "\n")}{if #bad > 0 then "\nFAILED: " .. table.concat(bad, " | ") else ""}`
	end

	if not part then
		local count: { [string]: number }, names = {}, {}
		for _, row in Finds.List do
			count[row.place] = (count[row.place] or 0) + 1
			check(not names[row.name] and Finds.Rows[row.id] == row, `{row.id} is there twice`)
			names[row.name] = true
			check(Finds.Acts[row.act], `{row.id} does nothing`)
			check(row.chance == 1 or (row.chance >= 0.01 and row.chance <= 0.25), `{row.id} has an odd chance`)
			check(Finds.chance(row, 1) == row.chance and Finds.chance(row, 999) == row.most and row.most <= math.max(0.4, row.chance), `{row.id} grows too much`)
			check(row.built or row.act == "Dig" or row.act == "Lift" or row.act == "Aurora" or row.act == "Geyser" or row.act == "Nest" or row.act == "Whale" or row.act == "Shy" or row.act == "Golf" or row.act == "Listen" or row.act == "Linger" or row.main, `{row.id} has no piece`)
			check(row.act ~= "Hush" or Places.List[row.place].only ~= "Dig", `{row.id}: a storm already changes what hunters see`)
			local open = Lands.List[row.place] ~= nil
			for _, kind in { row.main or "Pillar", table.unpack(row.set or {}) } do
				check(Furniture.List[kind] or Finds.Sizes[kind], `{row.id}: no piece called {kind}`)
				check(Smash.Class[kind], `{row.id}: nothing breaks {kind}`)
				check(not open or not Furniture.List[kind].square, `{row.id}: {kind} is a building`)
			end
			if row.rank then
				for seed = 1, 60 do
					local list = Finds.gifts(row, Random.new(seed))
					check(#list == row.gifts, `{row.id} has {#list} gifts`)
					local best = 0
					for _, kind in list do
						best = math.max(best, Items.rank(kind))
						check(not Items.Rows[kind].heavy and Items.rank(kind) >= row.rank - 1 and Items.rank(kind) <= row.rank, `{row.id} holds {kind}`)
					end
					check(best == row.rank, `{row.id} holds nothing good`)
					check(table.concat(list) == table.concat(Finds.gifts(row, Random.new(seed))), "other gifts from the same seed")
				end
				check(#Finds.gifts(row, Random.new(1), function(kind)
					return Items.rank(kind) == 1
				end) == row.gifts, `{row.id}: without models nothing is in it`)
			end
		end
		for id, kind in Finds.Art do
			check(Finds.Rows[id] and Finds.Rows[id].main, `there is no find called {id}`)
			check(Furniture.List[kind] and Smash.Class[kind], `no piece called {kind}`)
		end
		for place, number in count do
			check(number <= 3, `{place} has too many`)
		end
		for id, line in Finds.Notices do
			check(#line[1] <= 22 and #line[2] <= 46, `{id} is too long`)
			for word in string.gmatch(line[1] .. " " .. line[2], "%a+") do
				check(Ages.fits(word), `{id} says {word}`)
			end
		end
		-- The dice: as often as the row says, and nobody disturbs anybody.
		local SEEDS = 20000
		for _, depth in { 1, 6 } do
			local seen, both = {}, 0
			for seed = 1, SEEDS do
				for _, place in { "Desert", "Mansion", "Beach", "Station", "Graveyard", "Castle", "Supermarket", "Backrooms", "Hospital", "Prison", "Forest", "Museum", "Circus", "Hotel", "Cavern", "Farm", "Arctic", "Candyland", "Volcano", "Underwater", "Moon", "Airport", "Jungle", "Pool", "Zoo", "Cruise", "ThemePark" } do
					local list = Finds.roll(place, depth, seed)
					for _, id in list do
						seen[id] = (seen[id] or 0) + 1
					end
					both += if place == "Mansion" and #list == 2 then 1 else 0
					if seed % 500 == 0 then
						check(table.concat(list, ",") == table.concat(Finds.roll(place, depth, seed), ","), "the same seed says something else")
					end
				end
			end
			for _, row in Finds.List do
				local chance = Finds.chance(row, depth)
				local off = math.abs((seen[row.id] or 0) / SEEDS - chance)
				check(off <= 4 * math.sqrt(chance * (1 - chance) / SEEDS), `{row.id} came {(seen[row.id] or 0) / SEEDS} times instead of {chance} at depth {depth}`)
				if depth == 1 then
					table.insert(notes, string.format("%-12s %-13s %5.1f%%  %s", row.place, row.id, (seen[row.id] or 0) / SEEDS * 100, row.act))
				end
			end
			local want = Finds.chance(Finds.Rows.SecretVault, depth) * Finds.chance(Finds.Rows.TeaLeaves, depth)
			check(math.abs(both / SEEDS - want) <= 4 * math.sqrt(want / SEEDS), "two finds do not roll on their own")
		end
		check(#Finds.roll("Nowhere", 1, 1) == 0 and #Finds.roll("City", 1, 1) == 0 and #Finds.roll("School", 50, 1) == 0, "finds where there are none")
		check(Finds.roll("Beach", 1, 3, "PirateChest")[1] == "PirateChest" and not table.find(Finds.roll("Beach", 1, 3, "SecretVault"), "SecretVault"), "a forced find")
		return result()
	end

	-- The plans --------------------------------------------------------------------------------------------------
	local function show(value: any, deep: number?): string
		if type(value) ~= "table" then
			return if type(value) == "function" then "f" else tostring(value)
		elseif (deep or 0) > 6 then
			return "..."
		end
		local keys, list = {}, {}
		for key in value do
			table.insert(keys, key)
		end
		table.sort(keys, function(a, b)
			return tostring(a) < tostring(b)
		end)
		for _, key in keys do
			table.insert(list, `{tostring(key)}={show(value[key], (deep or 0) + 1)}`)
		end
		return `\{{table.concat(list, ",")}}`
	end
	local function shape(plan: any): string
		local copy = table.clone(plan)
		copy.land = nil
		return show(copy)
	end
	for _, place in part do
		local layout = if Lands.List[place] then Field.of(place) elseif place == "Supermarket" then shop elseif place == "Backrooms" then maze else maze.of(place)
		local wishes = {}
		for _, row in Finds.List do
			if row.place == place and not row.built then
				table.insert(wishes, { row.id })
			end
		end
		if #wishes > 1 then
			table.insert(wishes, { wishes[1][1], wishes[2][1] })
		end
		if place == "Mansion" then -- buried things and chests of places that come later, in a building
			table.insert(wishes, { "CavernHoard", "FirstPayslip" })
		elseif place == "Forest" then -- and outdoors
			table.insert(wishes, { "CavernHoard", "UnderTheOak" })
		end
		local missing = {}
		for seed = 1, 40 do
			Finds.Ready = function() -- half of the maps with the models of the finds, half with what stands in for them
				return seed % 2 == 0
			end
			local plain = layout.plan(seed)
			local before = shape(plain)
			local tight = table.clone(plain)
			tight.walls = table.clone(plain.walls)
			for _, shift in plain.shifts or {} do
				table.insert(tight.walls, shift.wall)
			end
			local plainBig, plainFoot = layout.walk(tight, 6), layout.walk(tight, 2)
			check(shape(Secrets.add(plain, layout, {}, seed)) == before and shape(Secrets.add(plain, layout, nil, seed)) == before, `{place}: not the same without a find`)
			check(shape(Secrets.add(plain, layout, { "Pyramid", "Nonsense" }, seed)) == before, `{place}: changed by something that is built elsewhere`)
			for _, wish in wishes do
				local plan = layout.plan(seed)
				check(shape(plan) == before, `{place}: a find changed the next plan`)
				local spotsBefore = #plan.loot
				Secrets.add(plan, layout, wish, seed)
				local what = `{place} {table.concat(wish, "+")}`
				if #(plan.finds or {}) < #wish then
					missing[what] = (missing[what] or 0) + 1
				end
				if seed % 13 == 0 then
					check(shape(Secrets.add(layout.plan(seed), layout, wish, seed)) == shape(plan), `{what}: the same seed gives another map`)
				end
				-- Everybody still gets everywhere, also when every moving wall is shut.
				local worst = table.clone(plan)
				worst.walls = table.clone(plan.walls)
				for _, shift in plan.shifts or {} do
					table.insert(worst.walls, shift.wall)
				end
				local foot, big = layout.walk(worst, 2), layout.walk(worst, 6)
				local function at(x: number, z: number): number
					return math.round(z / layout.Step) * layout.Side + math.round((x + layout.Half) / layout.Step) + 1
				end
				for id, solid in layout.blocked(worst, 2) do
					local vault = plan.zoo and plan.zoo.yards[plan.zoo.vault] -- the one place that is meant to be shut: it takes two levers
					if not solid and not foot[id] and not (vault and math.abs((id - 1) % layout.Side * layout.Step - layout.Half - vault.x) < 24 and math.abs((id - 1) // layout.Side * layout.Step - vault.z) < 24) then
						check(false, `{what}: a pocket without a way out`)
						break
					end
				end
				for _, list in { plan.loot, plan.food, plan.hides, { plan.chicken, plan.hunter } } do
					for _, spot in list do
						check(foot[at(spot.x, spot.z)], `{what}: a spot out of reach`)
					end
				end
				check(big[at(plan.hunter.x, plan.hunter.z)], `{what}: the hunter is locked in`)
				local usual = plainBig
				for i, link in plan.links do
					local id = at(link.x, link.z)
					check(foot[id] or not plainFoot[id], `{what}: a door is blocked`)
					check(big[id] or not usual[id] or plan.pieces, `{what}: a hunter cannot pass any more`)
				end
				local reach, wasReach = 0, 0
				for _ in big do
					reach += 1
				end
				for _ in usual do
					wasReach += 1
				end
				check(reach >= wasReach * 0.96, `{what}: much less room for hunters`)
				check(#plan.loot >= spotsBefore * 0.8, `{what}: too little room for loot`)
				check(not plan.pieces or Field.covered(plan) >= 0.8, `{what}: too open`)
				for i, one in plan.finds or {} do
					local row = Finds.Rows[one.id]
					check(foot[at(one.x + one.outX * 3, one.z + one.outZ * 3)], `{what}: out of reach`)
					check(one.x ^ 2 + one.z ^ 2 >= 75 ^ 2, `{what}: too close to the capsule`)
					local box = plan.rooms[one.room].box
					check(math.abs(one.x - box.x) <= box.w / 2 and math.abs(one.z - box.z) <= box.d / 2, `{what}: in another room`)
					if row.act == "Lift" then
						local stands, lies = 0, 0
						for b, block in plan.corn.blocks do
							local gap = (block.x - one.x) ^ 2 + (block.z - one.z) ^ 2
							lies += if plan.corn.down[b] and gap < 15 ^ 2 then 1 else 0
							stands += if not plan.corn.down[b] and gap < 15 ^ 2 then 1 else 0
						end
						check(one.thing == nil and foot[at(one.x, one.z)] and lies >= 4 and stands == 0, `{what}: no circle`)
					elseif row.act == "Dig" or row.act == "Aurora" or row.act == "Geyser" or row.act == "Nest" or row.act == "Whale" or row.act == "Shy" or row.act == "Golf" or row.act == "Listen" or row.act == "Linger" then
						check(one.thing == nil and foot[at(one.x, one.z)], `{what}: something stands on it`)
					else
						local thing = plan.things[one.thing]
						check(thing and thing.kind == Finds.main(row) and thing.room == one.room and plan.rooms[one.room].name == row.name, `{what}: not the right piece`)
						check(thing and math.abs(one.x - thing.x) <= thing.w / 2 + 0.1 and math.abs(one.z - thing.z) <= thing.d / 2 + 0.1, `{what}: not at its front`)
						if row.act == "Thaw" then
							local near = false
							for _, basket in plan.things do
								near = near or (basket.kind == "SnowBrazier" and Gadgets.lights(plan, layout, basket) and (basket.x - one.x) ^ 2 + (basket.z - one.z) ^ 2 <= (Finds.Acts.Thaw.fire - 1.6) ^ 2)
							end
							check(near, `{what}: no fire basket close enough to melt the ice`)
						end
						for j = i + 1, #plan.finds do
							check(plan.finds[j].room ~= one.room, `{what}: two in one room`)
						end
					end
				end
				for i, thing in plan.things do
					if thing.piece then
						local piece = plan.pieces[thing.piece]
						check(piece and piece.kind == thing.kind and table.find(piece.things, i), `{what}: the pieces are mixed up`)
					end
				end
				if Places.List[place].only ~= "Shifts" and Places.List[place].only ~= "Offers" then
					local list, own = Gadgets.place(place, plan, layout, plan.seed), Places.List[place]
					check(#list >= (own.least or (own.count or 2) - 2), `{what}: only {#list} of what the place is about`)
				end
			end
		end
		for what, count in missing do
			table.insert(notes, `{what}: no room in {count} of 40`)
			check(count <= 1, `{what} did not fit {count} times`)
		end
		table.insert(notes, `{place}: {#wishes} kinds of maps, 40 seeds each`)
	end
	return result()
end
