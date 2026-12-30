--!strict
return function(run: any, server: any, shop: any, maze: any)
	local P, J, D, G = require(server.SmallPrint), require(run.Jobs), require(server.DepthMap), require(server.Creatures.Grid)
	local previous, seen = nil, {}
	local objects = 0
	for seed = 1, 1500 do
		local c = {
			camera = seed % 3 > 0,
			monster = if seed % 4 == 0 then nil else "Bear",
			place = if seed % 5 == 0 then "Forest" else "School",
			grid = seed % 7 > 0,
			crew = seed % 4 + 1,
			seconds = if seed % 9 == 0 then 75 else 240,
			slippery = seed % 8 == 0,
		}
		local s = P.plan(seed, c, previous)
		assert(#s.list == 3 and previous ~= s.key)
		previous = s.key
		assert(P.plan(seed, c, previous).key ~= previous)
		local paid = J.Bonus
		for i, row in s.list do
			assert(P.fits(row.id, c) and s.byId[row.id] == row and row.have == 0)
			seen[row.id] = true
			for _ = 1, row.need do
				assert(P.add(s, row.id))
			end
			assert(not P.add(s, row.id))
			paid += row.pay
		end
		assert(P.finish(s, true, true, 61) == paid)
		if seed <= 24 then
			local layout = if seed % 2 == 0 then shop else maze
			local sites = D.new(layout, layout.plan(seed), {}, seed)
			for i = 1, 18 do
				local p = D.take(sites, i == 1)
				assert(p and p.x ^ 2 + p.z ^ 2 > layout.Safe ^ 2 and G.path(sites.floor, { x = 0, z = 0 }, p))
				objects += 1
			end
		end
	end
	for _, id in J.Order do
		assert(seen[id], id)
	end
	for seed = 1, 120 do
		local c = { crew = 4, place = "School", seconds = 240, sites = 2 }
		local limited = P.plan(seed, c, previous)
		assert(#limited.list == 3 and limited.key ~= previous)
		previous = limited.key
		for _, row in limited.list do
			assert(row.id == "Early" or row.id == "Clean" or row.id == "Fragile" or row.id == "Delivery")
		end
	end
	local forced = P.plan(81, { crew = 2, place = "Station", monster = "Zombie", camera = true, seconds = 240 }, nil, "Evidence,Safe,Inventory")
	assert(forced.key == "Evidence,Inventory,Safe")
	local s = P.plan(1, { crew = 1, seconds = 240 }, nil, "Clean,Early,Fragile")
	P.add(s, "Clean", true)
	P.add(s, "Fragile", true)
	assert(P.finish(s, true, false, 90) == 0)
	return `1500 contracts, ten jobs, {objects} connected sites`
end
