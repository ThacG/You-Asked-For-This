--!strict
-- The signs on the way back to the capsule: from every place where somebody can stand, following them ends at the capsule, and each one
-- hangs on a wall, high enough, and never in a doorway.
return function(Signs: any, layout: any, Storeys: any?, Secrets: any, Styles: any?, id: string, seeds: number): string
	local failed: { [string]: number }, checks = {}, 0
	local function check(rule: string, pass: boolean)
		checks += 1
		if not pass then
			failed[rule] = (failed[rule] or 0) + 1
		end
	end
	local STEP, SIDE, HALF = layout.Step, layout.Side, layout.Half
	local style = if Styles then Styles.List[id] else nil
	local open = if style then style.open else { Wide = 12, Door = 8.5, Open = 16 }
	local high = if style then style.high else 23
	local heights = { open = open, high = function()
		return high
	end, stone = style and style.stone ~= nil }
	local taken = if style and style.names then function(link: any): number
		return if (link.x + link.z) % 80 == 0 then 1 else -1
	end else nil
	local doors, blades, choices, spots, astray = 0, 0, 0, 0, 0
	for seed = 1, seeds do
		local plan = layout.plan(seed)
		if Storeys then
			plan = Storeys.add(plan, layout, id, seed)
		end
		plan = Secrets.add(plan, layout, nil, seed)
		local marks, again = Signs.list(plan, heights, taken), Signs.list(plan, heights, taken)
		check("the same again", #marks == #again and #marks > 0 and marks[#marks].x == again[#again].x)
		local ways = Signs.ways(plan)
		local shuts: { [any]: boolean } = {}
		for _, shift in plan.shifts or {} do
			shuts[plan.links[shift.link]] = true
		end
		local plate: { [number]: boolean }, blade: { [number]: boolean } = {}, {}
		for _, mark in marks do
			check("at most one of a kind in a room", not (if mark.kind == "Door" then plate else blade)[mark.room]);
			(if mark.kind == "Door" then plate else blade)[mark.room] = true
			local room, link = plan.rooms[mark.room], ways[mark.room]
			check("no sign at a door that can shut", not shuts[link])
			check("it points at the opening", if link.along == "X" then mark.toX == 0 and math.abs(mark.toZ) == 1 and math.abs(mark.z + mark.toZ * 2 - link.z) < 3 else mark.toZ == 0 and math.abs(mark.toX) == 1 and math.abs(mark.x + mark.toX * 2 - link.x) < 3)
			check("nobody hits it", mark.y - mark.h / 2 >= 8.2)
			check("under the ceiling", mark.y + mark.h / 2 <= high)
			if mark.kind == "Door" then
				doors += 1
				check("over the opening, not in it", mark.open or mark.y - mark.h / 2 >= open[link.kind] - 0.5) -- it hangs in front of the wall, and some ceilings are low
			else
				blades += 1
				-- It starts at a wall, and no opening lies behind it.
				local x, z = mark.x + mark.toX * 2, mark.z + mark.toZ * 2
				local wall = false
				for _, one in plan.walls do
					wall = wall or (math.abs(one.x - x) <= one.w / 2 + 0.1 and math.abs(one.z - z) <= one.d / 2 + 0.1)
					check("not in a wall", math.abs(one.x - mark.x) >= (one.w + mark.w) / 2 or math.abs(one.z - mark.z) >= (one.d + mark.d) / 2)
				end
				check("on a wall", wall)
				for _, other in plan.links do
					local along = if other.along == "X" then math.abs(x - other.x) else math.abs(z - other.z)
					local off = if other.along == "X" then math.abs(z - other.z) else math.abs(x - other.x)
					check("not in a doorway", off > 1 or along > other.width / 2 + 0.5)
				end
				for _, thing in plan.things do
					check("not inside something tall", thing.h <= mark.y - mark.h / 2 or math.abs(thing.x - mark.x) >= (thing.w + mark.w) / 2 or math.abs(thing.z - mark.z) >= (thing.d + mark.d) / 2)
				end
				check("inside its room", math.abs(mark.x - room.box.x) < room.box.w / 2 and math.abs(mark.z - room.box.z) < room.box.d / 2)
			end
		end
		-- From room to room, and never in a circle.
		local sides: { [number]: number } = {}
		for _, link in plan.links do
			if not shuts[link] then
				sides[link.a], sides[link.b] = (sides[link.a] or 0) + 1, (sides[link.b] or 0) + 1
			end
		end
		for _, room in plan.rooms do
			if room.id ~= 1 then
				check("every room has a sign", plate[room.id] == true)
				local at, n = room.id, 0
				while at ~= 1 and ways[at] and n <= #plan.rooms do
					at, n = if ways[at].a == at then ways[at].b else ways[at].a, n + 1
				end
				check("the signs end at the capsule", at == 1)
				if room.wide and room.kind ~= "Stairs" and (sides[room.id] or 0) >= 3 then
					choices += 1
				end
			end
		end
		-- On foot: from every free spot of a room one reaches the opening the sign shows.
		local foot, blocked = layout.walk(plan, 2), layout.blocked(plan, 2)
		local function index(x: number, z: number): number
			return math.round(z / STEP) * SIDE + math.round((x + HALF) / STEP) + 1
		end
		for id, link in ways do
			local box = plan.rooms[id].box
			local x1, x2, z1, z2 = box.x - box.w / 2, box.x + box.w / 2, box.z - box.d / 2, box.z + box.d / 2
			local queue, seen, head = {}, {}, 1
			if plan.rooms[id].kind == "Stairs" then
				continue -- there is only one way to go
			end
			for off = -link.width / 2, link.width / 2, 1 do
				local at = index(link.x + (if link.along == "X" then off else 0), link.z + (if link.along == "X" then 0 else off))
				if not blocked[at] and not seen[at] then
					seen[at] = true
					table.insert(queue, at)
				end
			end
			while head <= #queue do
				local at = queue[head]
				head += 1
				for _, to in { at - SIDE, at + SIDE, at - 1, at + 1 } do
					local x, z = ((to - 1) % SIDE) * STEP - HALF, (to - 1) // SIDE * STEP
					if not seen[to] and blocked[to] == false and x >= x1 and x <= x2 and z >= z1 and z <= z2 then
						seen[to] = true
						table.insert(queue, to)
					end
				end
			end
			for z = z1 + 2, z2 - 2, STEP do
				for x = x1 + 2, x2 - 2, STEP do
					local at = index(x, z)
					if foot[at] and not blocked[at] then
						spots += 1
						astray += if seen[at] then 0 else 1
					end
				end
			end
		end
	end
	check("a sign from everywhere", astray / spots < 0.02)
	check("a second sign at most junctions", blades >= choices * 0.6)
	local broken = {}
	for rule, n in failed do
		table.insert(broken, `{rule} ({n})`)
	end
	return `{id}: {seeds} seeds, {doors} signs over doors, {blades} beside them for {choices} junctions, {astray} of {spots} spots without a straight way, {checks} checks, {#broken} failed {table.concat(broken, ", ")}`
end
