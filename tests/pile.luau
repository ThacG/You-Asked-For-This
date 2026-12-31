--!strict
-- MY STUFF without a screen: order, search and what may be sold. Run it with: sh scripts/luau/test.sh pile
return function(Pile: any, Items: any, Mutations: any): string
	local list = {
		{ i = 1, k = "Mug", v = 10 }, { i = 2, k = "Mug", v = 30, m = { "Golden" } }, { i = 3, k = "Printer", v = 260, lock = true }, { i = 4, k = "Pizza", v = 16, s = 2 },
		{ i = 5, k = "Stapler", v = 7 }, { i = 6, k = "TrophyDinosaur", v = 90 }, { i = 7, k = "GoneForever", v = 3 },
	}
	local function ids(now: { any }): string
		local all = {}
		for _, one in now do
			table.insert(all, one.i)
		end
		return table.concat(all, " ")
	end
	local function eq(got: any, want: any)
		if got ~= want then
			error(`expected {want}, got {got}`, 2)
		end
	end
	eq(ids(Pile.sorted(list, "Price")), "3 6 2 4 1 5 7")
	eq(ids(Pile.sorted(list, "New")), "7 6 5 4 3 2 1")
	eq(ids(Pile.sorted(list, "Name")), "3 2 1 4 5 7 6") -- a printer that works, company mug, frozen pizza, loyal stapler, something old, trophy
	eq(ids(list), "1 2 3 4 5 6 7")
	eq(ids(Pile.search(list, "")), "1 2 3 4 5 6 7"); eq(ids(Pile.search(list, "  MUG ")), "1 2"); eq(ids(Pile.search(list, "golden mug")), "2")
	eq(ids(Pile.search(list, "mug golden")), "2"); eq(ids(Pile.search(list, "mythic")), "3"); eq(ids(Pile.search(list, "common")), "1 2 5"); eq(ids(Pile.search(list, "uncommon")), "4")
	eq(ids(Pile.search(list, "locked")), "3"); eq(ids(Pile.search(list, "[%q")), ""); eq(ids(Pile.search(list, "%%%")), "1 2 3 4 5 6 7")
	-- Nothing locked or shown is ever in a sale, whatever is picked.
	local picked = {}
	for _, one in list do
		picked[one.i] = true
	end
	local money, numbers = Pile.sum(list, picked)
	eq(money, 140); eq(table.concat(numbers, " "), "1 2 5 6 7")
	local dull = {}
	for _, one in list do
		if Pile.dull(one) then
			table.insert(dull, one)
		end
	end
	eq(ids(dull), "1 5 7")
	-- Every item can be found by its own name and its place.
	local count = 0
	for kind, row in Items.Rows do
		local one = { i = 1, k = kind, v = row.value }
		eq(#Pile.search({ one }, row.name), 1)
		eq(#Pile.search({ one }, Items.Home[kind] or "general"), 1)
		count += 1
	end
	-- 5,000 things stay quick.
	local many, random = {}, 7
	for i = 1, 5000 do
		random = random * 16807 % 2147483647
		many[i] = { i = i, k = if i % 2 == 0 then "Mug" else "Pizza", v = random % 400, m = if i % 9 == 0 then { "Golden" } else nil }
	end
	local before = os.clock()
	for _, order in Pile.Orders do
		local sorted = Pile.sorted(Pile.search(many, "golden"), order)
		eq(#sorted, 555)
	end
	local took = os.clock() - before
	assert(took < 1, `sorting took {took}`)
	return `PASS order, search and sale of {count} kinds`
end
