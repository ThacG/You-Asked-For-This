--!strict
return function(run: any, server: any, shop: any, maze: any)
	local L, D, C, G = require(server.Lock), require(server.DepthMap), require(run.RunConfig), require(server.Creatures.Grid)
	local routes, longest = 0, 0
	for seed = 1, 1200 do
		assert(L.choose(seed, "Station", "Chicken", true) == "Bait")
		assert(L.choose(seed, "City", "Chicken", false, "Off") == nil)
		assert(table.find(L.Order, L.choose(seed, "School", "Duck", false)))
		if seed > 20 then
			continue
		end
		local layout = if seed % 2 == 1 then shop else maze
		local plan = layout.plan(seed)
		local sites = D.new(layout, plan, {}, seed)
		for _, kind in L.Order do
			local least = 0
			for crew = 1, 4 do
				sites.free, sites.used = table.clone(sites.spots), {}
				local s = L.new(kind, crew, sites)
				assert(s and not s.open and s.need >= least)
				least = s.need
				if crew == 1 then
					local seconds = L.measure(s, sites)
					assert(C.lockTime(plan.seconds, seconds) >= seconds * C.FairTime)
					longest = math.max(longest, seconds)
					routes += 1
				end
				for i, p in s.parts do
					assert(not s.open and p.x ^ 2 + p.z ^ 2 > layout.Safe ^ 2)
					assert(G.path(sites.floor, { x = 0, z = 0 }, p))
					assert(L.add(s, i, C.ScaleUnit) and not L.add(s, i, C.ScaleUnit))
				end
				if kind == "Bait" then
					assert(not s.open and L.lay(s))
				end
				assert(s.open and not L.add(s, 99, 10))
			end
		end
	end
	for _, target in { "Football", "Train", "ToyCar", "Star", "Unicorn", "NestEgg" } do
		assert(not L.fits(target), target)
	end
	assert(L.fits("Chicken") and L.fits("Duck") and L.fits("Balloon"))
	return `{routes} solo round trips. Longest {longest}s. Four crew sizes, 1200 rolls.`
end
