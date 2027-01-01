--!strict
return function(run: any, server: any, shop: any, maze: any)
	local T, G, D = require(server.Trouble), require(server.Creatures.Grid), require(server.DepthMap)
	local gates, sites = 0, 0
	for seed = 1, 600 do
		local s = T.new()
		assert(s.level == 0)
		for elapsed = 0, 240, 3 do
			local old = s.level
			if elapsed % seed == 0 then
				T.noise(s, elapsed, 140)
			end
			local n = T.step(s, elapsed, 240, elapsed >= 90, seed % 2 == 0, elapsed >= 190)
			assert(n >= old and n <= 4)
			if elapsed >= 190 then
				assert(n == 4)
			end
		end
		assert(T.step(T.new(), 230, 240, false, false, false) == 4)
		if seed > 32 then
			continue
		end
		local layout = if seed % 2 == 0 then shop else maze
		local plan = layout.plan(seed)
		local pool = D.new(layout, plan, {}, seed)
		local wall, floor = T.gate(layout, plan, pool.spots[1])
		if wall then
			gates += 1
			assert(wall.x ^ 2 + wall.z ^ 2 > layout.Safe ^ 2 and math.max(wall.w, wall.d) <= T.Widest and math.min(wall.w, wall.d) == 1)
			local reach = G.search(floor, { x = 0, z = 0 }, math.huge)
			for _, p in pool.spots do
				local id = G.nearest(floor, p.x, p.z)
				assert(id and reach.cost[id], `{seed} {p.x} {p.z}`)
				sites += 1
			end
		end
	end
	assert(gates > 10)
	local themed = 0
	for _, place in { "School", "Hospital", "Prison", "Mansion", "Station", "Forest", "Beach", "Museum", "Circus", "Castle", "Cavern" } do
		local layout = maze.of(place)
		local plan = layout.plan(91 + themed)
		local pool = D.new(layout, plan, {}, 91 + themed)
		local wall, floor = T.gate(layout, plan, pool.spots[1])
		local reach = G.search(floor or pool.floor, { x = 0, z = 0 }, math.huge)
		for _, p in pool.spots do
			local id = G.nearest(floor or pool.floor, p.x, p.z)
			assert(p.x ^ 2 + p.z ^ 2 > layout.Safe ^ 2 and id and reach.cost[id], place)
		end
		if wall then
			assert(wall.x ^ 2 + wall.z ^ 2 > layout.Safe ^ 2)
		end
		themed += 1
	end
	return `600 rounds. {gates} safe closures, {sites} return routes plus {themed} themed maps.`
end
