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
	end
	assert(n == 156, tostring(n))
	local Pay = require(run.Parent.server.DepthPay)
	local Ledger = require(run.Parent.server.Ledger)
	for depth = 1, 3 do -- the receipt tells, and changes no price
		local rate = C.depth(depth).reward
		local full = math.round(C.ContractPay * rate)
		local old = Ledger.new(C)
		local saved = Ledger.add(old, "Mug", 10)
		assert(Ledger.grab(old, saved.id, 1, 1))
		local past = { [saved.id] = true }
		local sum = {}
		for i, id in { "TrophyDinosaur", "BeachTreasure", "Register" } do
			local item = Ledger.add(old, id, math.round(C.Loot[id].value * rate))
			assert(Ledger.grab(old, item.id, 1, i + 1))
			sum[i] = item.value
		end
		Ledger.add(old, "Mug", 50) -- still lies out there
		local report = Pay.receipt(old.items, past, 13, full, full)
		assert(report.Target == full and report.Trophies == sum[1] and report.Treasure == sum[2] and report.Loot == sum[3])
		assert(saved.value == 10 and old.items[2].value == sum[1])
		assert(report.Jobs > full * 0.4 and report.Jobs < full * 0.5, "three jobs and the bonus are worth less than half a contract")
		assert(Pay.receipt(old.items, past, 0, full, full).Jobs == 0)
	end
	return "150 items of their own, 25 unique catches"
end
