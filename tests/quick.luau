--!strict
return function(Quick, Desk, Contract, Config, Blanks, Fit, Held, Lands, Places, Field)
	local desk = Desk.new(Contract, Config, Blanks, Fit)
	-- The layout depends on place and seed alone. Keep only its measurements for the other three crew sizes.
	local clocks, routes = {}, {}
	local plan = Field.plan
	Field.plan = function(seed, land)
		local key = `{land.id}/{seed}`
		if not routes[key] then
			local map = plan(seed, land)
			routes[key] = { seconds = map.seconds, farthest = map.farthest }
		end
		return routes[key]
	end
	for crew = 1, 4 do
		for seed = 1, 200 do
			local seen, last = {}, 0
			local trio = Quick.roll(desk.compose, seed, crew)
			assert(#trio == 3)
			for depth, sheet in trio do
				local place = sheet.spec.location
				local land = Lands.List[place]
				assert(not seen[place] and land.wide <= 8 and land.deep <= 8 and Places.Floors[place] == 1)
				assert(sheet.hard > last and sheet.hard <= 10 and sheet.depth == depth and sheet.pay > 0)
				local route = routes[`{place}/{sheet.seed}`]
				assert(route.farthest > 0 and route.seconds <= 360)
				assert(sheet.seconds == math.min(360, Places.time(place, route.seconds) + 60))
				assert(sheet.seconds >= 300 and sheet.seconds <= 360 and sheet.seconds == sheet.quickTime)
				assert(not table.find(Held.Objective, sheet.task))
				for _, line in sheet.lines do
					local kind = if line.blank == "Office" then "Twist" else line.blank
					assert(not line.fit and not table.find(Held[kind], line.id))
				end
				local others = {}
				for _, id in sheet.twists do
					assert(Fit.problem(place, id, others))
					table.insert(others, id)
				end
				assert(Fit.target(place, sheet.spec.target).id == sheet.spec.target)
				assert(Fit.monster(place, sheet.monster.id).id == sheet.monster.id)
				seen[place], last = true, sheet.hard
				local range = clocks[place] or { 360, 0 }
				clocks[place] = { math.min(range[1], sheet.seconds), math.max(range[2], sheet.seconds) }
			end
		end
	end
	Field.plan = plan
	for place, range in clocks do print(place, range[1], range[2]) end
	return "800 trios, 2400 finished contracts"
end
