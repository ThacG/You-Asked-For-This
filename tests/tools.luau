--!strict
return function(run: any, server: any, shop: any, maze: any)
	local Access = require(server.DepthAccess)
	local s = Access.new()
	Access.begin(s, 1, "generator", 1, 0)
	assert(not Access.accept(s, 2, "generator", 1, 4, 4))
	assert(not Access.accept(s, 1, "other", 1, 4, 4))
	Access.begin(s, 1, "generator", 1, 5)
	assert(not Access.accept(s, 1, "generator", 1, 6, 4))
	Access.begin(s, 1, "generator", 1, 7)
	assert(not Access.accept(s, 1, "generator", 2, 11, 4))
	Access.begin(s, 1, "generator", 2, 12)
	Access.cancel(s, 1, "generator")
	assert(not Access.accept(s, 1, "generator", 2, 16, 4))
	Access.begin(s, 1, "generator", 2, 17)
	assert(Access.accept(s, 1, "generator", 2, 21, 4))
	assert(not Access.accept(s, 1, "card", 2, 21.1, 0))
	Access.remove(s, 1)
	assert(not s.holds[1] and not s.nextUse[1])
	assert(not Access.accept(Access.new(), 1, "generator", 2, 26, 4))
	local T, D, G = require(run.Tools), require(server.DepthMap), require(server.Creatures.Grid)
	local Ledger, C = require(server.Ledger), require(run.RunConfig)
	for name, row in T.List do
		local ledger = Ledger.new(C)
		local item = Ledger.add(ledger, "Tool" .. name, 0)
		assert(Ledger.grab(ledger, item.id, 91, 2) and item.owner == 91)
		assert(Ledger.at(ledger, "Hand", 91, 2) == item)
		assert(Ledger.drop(ledger, 91, 2) == item and Ledger.ruin(ledger, item.id))
		assert(not Ledger.at(ledger, "Hand", 91, 2) and Ledger.risk(ledger) == 0)
		local s = T.new(name)
		for i = 1, math.max(3, row.uses) do
			assert(T.use(s, i * 10) == (row.uses == 0 or i <= row.uses))
			assert(not T.use(s, i * 10 + 0.1))
		end
		assert(T.new(name).left == row.uses)
		assert(T.cabinets(83, name)[1] == name)
		assert(not T.aim(name, row.reach + 1, 1))
	end
	assert(not T.aim("Net", 30, 0.92) and T.aim("Net", 30, 0.995))
	for seed = 1, 500 do
		local t = T.cabinets(seed)
		assert(#t >= 2 and #t <= 3 and t[1] ~= t[2] and t[2] ~= t[3])
		if seed <= 16 then
			local layout = if seed % 2 == 0 then shop else maze
			local s = D.new(layout, layout.plan(seed), {}, seed)
			for _ in t do
				local p = D.take(s)
				assert(p.x ^ 2 + p.z ^ 2 > layout.Safe ^ 2 and G.path(s.floor, { x = 0, z = 0 }, p))
			end
		end
	end
	return "Six tools, 500 rolls, 16 connected cabinet layouts"
end
