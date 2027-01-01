--!strict
-- What a model shows and what carries people. The meshes themselves are compared by scripts/quality/solid.py, this suite knows only the
-- boxes: that they are sound, that stairs lead up without a gap, and that what was added closes no door and hides no loot.
return function(Decks: any, Furniture: any, Field: any, Lands: any, Walker: any): string
	local failed: { [string]: number }, checks = {}, 0
	local function check(rule: string, pass: boolean)
		checks += 1
		if not pass then
			failed[rule] = (failed[rule] or 0) + 1
		end
	end
	local function own(row: any): { { number } } -- the boxes of the model itself
		return table.move(row.solids, 1, row.shown or #row.solids, 1, {})
	end

	for kind, row in Furniture.List do
		for i, solid in row.solids or {} do
			check(`{kind}: box {i} has a size`, #solid >= 6 and solid[4] > 0 and solid[5] > 0 and solid[6] > 0)
		end
		if row.shown then
			check(`{kind}: not too many boxes`, #row.solids - row.shown <= 40 and row.shown <= #row.solids)
		end
	end

	-- The top of a box that leans, against the walker: a hair below it is inside, a hair above is not.
	for _, solid in { { 1, 5, 2, 8, 1, 6, 30, 0 }, { 0, 5, 0, 8, 1, 6, 0, -44 }, { 0, 5, 0, 9, 1, 9, 25, 20 }, { 2, 3, 1, 4, 6, 4 } } do
		local seen = 0
		for x = -4.63, 5 do
			for z = -4.63, 5 do
				local y = Decks.top(solid, x, z)
				if y then
					seen += 1
					check("the top of a box", Walker.inside(solid, x, y - 0.06, z) and not Walker.inside(solid, x, y + 0.06, z))
				end
			end
		end
		check("a box has a top", seen > 10)
	end

	-- Stairs: where somebody begins on foot, and where they have to get to. The height comes last where it is not the ground.
	local UP = {
		RangerTower = { { -12, -1.8 }, { 5.2, 11, 0 }, { -5.2, 19, 0 }, { -8.2, 28.4, 8 }, { 8, 28.4, 8 }, { 8, 28.4, -8 }, { -8.2, 28.4, -5 } }, -- all the way round the cabin
		PolarStation = { { 30, 21.8 }, { 3.2, 23.1, 21.6 }, { -20, 23.1, 17.5 }, { 20, 23.1, 16 } },
		LifeguardStation = { { 18, -20.6 }, { -3, 13.7, -20.4 }, { 8.6, 13.7, 15.5 }, { 8.6, 21.9, 4.2 }, { -5.2, 21.9, 4.2 }, { -5.6, 21.9, -11 } }, -- from the sand onto its roof, then onto the deck
		ResearchHut = { { 21.5, 20.1 }, { 6.4, 13.6, 20.1 }, { 6.4, 13.6, 16 }, { -16.4, 13.6, 0 }, { 16.4, 13.6, 0 }, { 0, 13.6, -15 } },
		StiltHut = { { 3.2, 14 }, { 3.2, 3.9, 5.5 }, { -4, 3.9, 4.5 } },
		StiltHutB = { { 3.2, 14 }, { 3.2, 3.9, 5.5 }, { -4, 3.9, 4.5 } },
		StiltHutC = { { 3.2, 14 }, { 3.2, 3.9, 5.5 }, { -4, 3.9, 4.5 } },
		StiltHutD = { { 3.2, 14 }, { 3.2, 3.9, 5.5 }, { -4, 3.9, 4.5 } },
	} :: { [string]: { { number } } }
	for kind, way in UP do
		local row = Furniture.List[kind]
		local reach = math.max(row.w, row.d) / 2 + 8
		local found = Walker.walk(row.solids, way[1][1], way[1][2], { -reach, reach, -reach, reach }, way[1][3], 5.5)
		for i = 2, #way do
			check(`{kind}: its stairs lead to {way[i][1]}, {way[i][2]}, {way[i][3]}`, Walker.reaches(found, way[i][1], way[i][2], way[i][3], 1.6))
		end
	end

	-- Whoever could walk into a house still can, and gets everywhere in it.
	for id, land in Lands.List do
		for _, kind in land.houses do
			local row = Furniture.List[kind]
			local box = { -row.w / 2 - 6, row.w / 2 + 6, -row.d / 2 - 6, row.d / 2 + 10 }
			local function ground(solids: { { number } }): { [string]: any }
				local list = {}
				for id, node in Walker.walk(solids, 0, math.floor(row.d / 2) + 8, box, 0, 6.5) do
					if node.y < 2 and math.abs(node.x) < row.w / 2 - 3 and node.z > -row.d / 2 + 3 and node.z < row.d / 2 - 3 then
						list[id] = node
					end
				end
				return list
			end
			local before, now, all, lost = ground(own(row)), ground(row.solids), 0, 0
			local left = {}
			for _, node in now do
				left[`{node.x},{node.z}`] = true
			end
			for _, node in before do
				all += 1
				lost += if left[`{node.x},{node.z}`] then 0 else 1
			end
			check(`{kind}: {lost} of {all} places inside are closed`, all > 40 and lost < all * 0.45)
		end
		-- What lies in a house lies in none of the boxes that were added. Three maps of each.
		if #land.houses > 0 then
			for seed = 1, 3 do
				local plan = Field.of(id).plan(seed)
				Decks.clear(plan)
				for _, at in Decks.houses(plan) do
					local row = Furniture.List[at.kind]
					for name, spots in { loot = plan.loot, food = plan.food, hides = plan.hides } do
						for _, spot in spots do
							local x, z = Decks.into(at, spot.x, spot.z)
							for i = (row.shown or #row.solids) + 1, #row.solids do
								check(`{at.kind}: {name} lies in box {i}`, not Walker.inside(row.solids[i], x, 1.5, z))
							end
						end
					end
				end
			end
		end
	end

	local list = {}
	for rule, count in failed do
		table.insert(list, `{rule} ({count})`)
	end
	table.sort(list)
	assert(#list == 0, "\n" .. table.concat(list, "\n"))
	return `{checks} checks`
end
