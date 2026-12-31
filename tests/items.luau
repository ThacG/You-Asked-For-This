--!strict
-- Rarities, the six things of every place, and mutations that know nothing of each other.
return function(run: any, server: any, common: any)
	local Items, Mutations = require(common.shared.Items), require(common.shared.Mutations)
	local Blanks, Config, Ledger = require(run.Blanks), require(run.RunConfig), require(server.Ledger)
	local function near(a: number, b: number, share: number, what: string)
		assert(math.abs(a - b) <= b * share, `{what}: {a}, expected {b}`)
	end

	-- Rarities
	assert(#Items.Rarities == 6)
	local general = { 4, 4, 4, 3, 2, 2 }
	for rank, rarity in Items.Rarities do
		assert(rarity.rank == rank and #Items.ByRarity[rarity.id] >= general[rank], `too few general items: {rarity.id}`)
		assert(Items.contrast(Items.ink(rarity.color), Color3.fromHex("EFE6D2")) >= 4.5, `{rarity.id} on paper`)
		assert(Items.contrast(rarity.color, Color3.fromHex("14181C")) >= 4.5, `{rarity.id} on dark`)
		local before = Items.Rarities[rank - 1]
		assert(not before or rarity.least > before.most and rarity.weight < before.weight and rarity.own < before.own)
	end
	local names, kinds = {}, 0
	for kind, row in Items.Rows do
		local rarity = Items.rarity(kind)
		assert(not names[row.name], `two things are called {row.name}`)
		names[row.name] = true
		kinds += 1
		assert(Items.Special[kind] or row.value >= rarity.least and row.value <= rarity.most, `{kind} costs {row.value}`)
		local loot = Config.Loot[kind]
		assert(loot and loot.value == row.value and loot.name == row.name and loot.odds == Items.odds(kind), kind)
	end

	-- Every place somebody can type has one of each rarity. A new place fails here until it has its six.
	local places, asked = 0, { "Farm", "Graveyard" }
	for _, thing in Blanks.Things.Place do
		table.insert(asked, thing.id)
	end
	for _, place in asked do
		local own = Items.Own[place]
		assert(own, `{place} has no items of its own, see docs/plans/ITEMS.md`)
		for rank, rarity in Items.Rarities do
			assert(own[rank] and Items.Rows[own[rank]].rarity == rarity.id and Items.Home[own[rank]] == place, `{place} has nothing {rarity.id}`)
		end
		assert(#own == 6)
		places += 1
	end
	assert(places >= 16)

	-- What really lies there
	local random = Random.new(7)
	local function finds(place: string?, depth: number, arms: boolean, ready: any): { [string]: number }
		local count: { [string]: number } = { own = 0, Mythic = 0, Common = 0 }
		for i = 1, 40000 do
			local kind = Items.find(random, "Mug", place, depth, i + 100, arms, ready)
			assert(arms or not Items.Rows[kind].heavy, kind)
			assert(not Items.Home[kind] or Items.Home[kind] == place, kind)
			if Items.Home[kind] then
				count.own += 1
				local rarity = Items.Rows[kind].rarity
				count[rarity] = (count[rarity] or 0) + 1
			end
		end
		return count
	end
	local shallow, deep = finds("Beach", 1, true, nil), finds("Beach", 8, true, nil)
	near(shallow.own / 40000, Items.Finds.share, 0.06, "share of local finds")
	near(shallow.Common / shallow.own, 0.42, 0.08, "local Common")
	assert(shallow.Mythic > 20 and shallow.Mythic < 160 and deep.Common < shallow.Common, "depth makes them better")
	assert(finds("Beach", 5, false, nil).own > 0 and finds(nil, 1, true, nil).own == 0)
	assert(finds("Beach", 3, true, function(kind) return Items.General[kind] ~= nil end).own == 0, "nothing without a model")
	for seed = 1, 50 do -- one local thing in every contract, for certain
		assert(Items.Home[Items.find(Random.new(seed), "Mug", "Desert", 1, Items.Finds.sure, true, nil)] == "Desert")
	end

	-- Mutations: the table
	local ids, ranks = {}, {}
	for _, row in Mutations.List do
		assert(not ids[row.id] and row.times > 0 and row.times ~= 1 and row.chance > 0 and row.chance < 0.05 and row.joke ~= "" and Mutations.rank(row.id) > 0, row.id)
		assert(not row.tag or Mutations.Causes[row.tag], row.id)
		ids[row.id], ranks[row.rarity] = true, true
	end
	assert(#Mutations.List >= 24)
	for _, rarity in Items.Rarities do
		assert(ranks[rarity.id], `no mutation is {rarity.id}`)
	end
	-- Independent. Exactly: the chance of none is all the chances of not multiplied.
	near(Mutations.any(), 0.226, 0.03, "at least one")
	local never = 1
	for _, row in Mutations.List do
		never *= 1 - row.chance
	end
	near(Mutations.any(), 1 - never, 1e-9, "product")
	local rare = 1
	for _, row in Mutations.List do
		rare *= if Mutations.rank(row.id) >= 6 then 1 - row.chance else 1
	end
	assert(1 - rare > 0.0004 and 1 - rare < 0.0015, `Mythic {1 - rare}`)
	-- And in 200,000 rolls: a pair comes as often as both chances multiplied, whether one is boosted or not.
	local tags, rolls = Mutations.tags({ "Beach" }), 200000
	assert(tags.Water and Mutations.chance("Wet", tags) == math.min(Mutations.Most, 0.025 * Mutations.Boost) and Mutations.chance("Big", tags) == 0.04)
	local seen, both, wetGold, some = { Wet = 0, Big = 0, Golden = 0 } :: { [string]: number }, 0, 0, 0
	for _ = 1, rolls do
		local list = Mutations.roll(random, tags)
		some += if #list > 0 then 1 else 0
		for _, id in list do
			seen[id] = (seen[id] or 0) + 1
		end
		if table.find(list, "Wet") then
			both += if table.find(list, "Big") then 1 else 0
			wetGold += if table.find(list, "Golden") then 1 else 0
		end
	end
	near(some / rolls, Mutations.any(tags), 0.02, "at least one at the beach")
	near(seen.Wet / rolls, 0.125, 0.03, "Wet")
	near(seen.Big / rolls, 0.04, 0.06, "Big")
	near(both / rolls, 0.125 * 0.04, 0.12, "Wet and Big")
	near(wetGold / rolls, 0.125 * 0.012, 0.22, "Wet and Golden")
	assert(Mutations.chance("Big", nil, 5) > 0.04 and Mutations.chance("Big", nil, 500) == 0.04 * Mutations.Deeper.most)

	-- Worth, size, names
	local all = {}
	for _, row in Mutations.List do
		assert(Mutations.factor({ row.id }) == row.times and Mutations.value(100, { row.id }) == 100 * row.times)
		assert(row.times > 1 or Mutations.rank(row.id) <= 2, "a rare one is never bad")
		local more = table.clone(all)
		table.insert(more, row.id)
		near(Mutations.factor(more), math.min(Mutations.Cap, Mutations.factor(all) * row.times), 1e-9, row.id)
		all = more
	end
	assert(Mutations.factor(all) == Mutations.Cap and Mutations.value(10, nil) == 10 and Mutations.value(10, {}) == 10)
	near(Mutations.factor({ "Golden", "Huge" }), 9, 1e-9, "Golden and Huge")
	assert(Mutations.value(50, { "Rusty" }) == 25 and Mutations.value(25, { "Colossal", "Galaxy" }) == 5000 and Mutations.value(1, { "Rusty", "Overdue" }) == 1)
	local mean = 1
	for _, row in Mutations.List do
		mean *= 1 + row.chance * (row.times - 1)
	end
	assert(mean > 1.1 and mean < 1.6, `an average find is worth x{mean}`)
	for kind, row in Items.Rows do
		local side = math.max(row.size.X, row.size.Y, row.size.Z)
		assert(side * Mutations.scale(all, side) <= math.max(side, Mutations.Sizes.longest) + 1e-6, kind)
	end
	assert(Mutations.scale({ "Tiny" }) == 0.6 and #Mutations.slim({ "Huge", "Golden" }) == 1 and Mutations.skin({ "Golden", "Diamond" }) == "Diamond")
	assert(Mutations.title("Company mug", { "Huge", "Golden" }) == "HUGE GOLDEN Company mug" and Mutations.title("Company mug", nil) == "Company mug")
	assert(Mutations.title("Company mug", all):find(`+{#all - 3}`, 1, true))
	assert(Mutations.rich("A & B", "Mug", { "Huge" }, true):find("A &amp; B", 1, true))
	assert(Mutations.news("Mug", { "Diamond" }) and Mutations.news("BeachTreasure") and not Mutations.news("Mug", { "Big" }) and not Mutations.news("TrophyCat"))

	-- Saved and loaded, also what an older or a newer version of the game wrote
	assert(table.concat(Mutations.clean(" Golden,Huge,Nonsense,Huge"), ",") == "Huge,Golden" and #Mutations.clean(nil) == 0 and #Mutations.clean({ 4, {}, "?" } :: any) == 0)
	local ledger = Ledger.new(Config)
	local odd = Ledger.add(ledger, "Mug", Mutations.value(10, { "Huge", "Golden" }), { "Huge", "Golden" })
	local plain = Ledger.add(ledger, "Mug", 10)
	assert(plain.m == nil and odd.value == 90 and Ledger.grab(ledger, odd.id, 1, 1) and Ledger.grab(ledger, plain.id, 1, 2))
	local again = Ledger.load(Config, Ledger.save(ledger))
	assert(table.concat(again.items[1].m, ",") == "Huge,Golden" and again.items[2].m == nil and again.items[1].value == 90)
	local goods = Ledger.bank(again, { 1 }, 0)[1].goods
	assert(#goods == 2 and goods[1].v == 90 and goods[1].m[2] == "Golden" and goods[2].m == nil)
	local old = Ledger.load(Config, { { id = 1, kind = "Mug", value = 9, place = "Hand", owner = 1, slot = 1 } })
	assert(old.items[1].m == nil and Ledger.bank(old, { 1 }, 0)[1].goods[1].v == 9)
	return `{kinds} kinds, {places} places with one of each rarity, {#Mutations.List} mutations, {rolls} rolls`
end
