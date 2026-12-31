--!strict
return function(run: any)
	local T, C = require(run.Treasures), require(run.RunConfig)
	local names, catches, n = {}, {}, 0
	for place, list in T.List do
		assert(#list == 6)
		local seen = {}
		for i, kind in list do
			local r = T.Rows[kind]
			assert(r.place == place and not names[r.name] and not seen[r.trait])
			assert(C.Loot[kind].odds == 0 and C.Loot[kind].value == r.value)
			assert((T.drop(kind, 20) < 20) == (r.trait == "Fragile"), kind)
			seen[r.trait] = true
			names[r.name] = true
			n += 1
			if r.trait == "Treasure" then
				assert(r.catch and not catches[r.catch], kind)
				catches[r.catch] = true
			end
		end
		for _, trait in T.Traits do
			assert(seen[trait], `{place} has nothing {trait}`)
		end
		for seed = 1, 150 do
			local rolls = T.roll(place, seed, 12)
			assert(#rolls == 5 and table.concat(rolls) == table.concat(T.roll(place, seed, 12)))
			for _, id in rolls do
				assert(T.Rows[id].place == place and T.Rows[id].trait ~= "Treasure")
			end
		end
	end
	assert(n == 138, tostring(n))
	local Pay = require(run.Parent.server.DepthPay)
	local Ledger = require(run.Parent.server.Ledger)
	for depth = 1, 3 do
		local rate = C.depth(depth).reward
		local base = math.round(C.ContractPay * C.TargetShare * rate)
		assert(base < C.ContractPay * rate * 0.75)
		local old = Ledger.new(C)
		local saved = Ledger.add(old, "Mug", 10)
		assert(Ledger.grab(old, saved.id, 1, 1))
		local past = { [saved.id] = true }
		local simple = Pay.settle(old.items, past, depth, 0, base)
		assert(simple.Jobs + simple.Loot + simple.Target == base)
		for i, id in { "TrophyDinosaur", "BeachTreasure", "Register" } do
			local item = Ledger.add(old, id, math.round(C.Loot[id].value * rate))
			assert(Ledger.grab(old, item.id, 1, i + 1))
		end
		local report = Pay.settle(old.items, past, depth, 13, base)
		local pay = Ledger.bank(old, { 1 }, report.Target + report.Jobs)[1]
		local actual = pay.own + pay.share - 10
		assert(saved.value == 10 and actual == report.Loot + report.Treasure + report.Trophies + report.Target + report.Jobs)
		assert(actual / base > 2.35 and actual / base < 2.65, tostring(actual / base))
	end
	return "138 items of their own, 23 unique catches, 3000 rolls"
end
