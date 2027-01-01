--!strict
-- Somebody who walks over the solid boxes of a model without a jump. The suites decks and solid share it.
local CELL, STEP, RADIUS, TALL = 0.5, 1.1, 0.95, 7

-- Is this point inside a box? Boxes tilt around X or around Z.
local function inside(solid: { number }, x: number, y: number, z: number): boolean
	local dx, dy, dz = x - solid[1], y - solid[2], z - solid[3]
	local a, b = math.rad(solid[7] or 0), math.rad(solid[8] or 0)
	dy, dz = dy * math.cos(a) + dz * math.sin(a), dz * math.cos(a) - dy * math.sin(a)
	dx, dy = dx * math.cos(b) + dy * math.sin(b), dy * math.cos(b) - dx * math.sin(b)
	return math.abs(dx) < solid[4] / 2 - 0.01 and math.abs(dy) < solid[5] / 2 - 0.01 and math.abs(dz) < solid[6] / 2 - 0.01
end
-- How high the top of a box is here, or nil beside it.
local function top(solid: { number }, x: number, z: number): number?
	local a, b = math.rad(solid[7] or 0), math.rad(solid[8] or 0)
	local half = solid[5] / 2
	if a ~= 0 then -- turned around X, the far end along Z goes down
		local s = (z - solid[3] - half * math.sin(a)) / math.cos(a)
		return if math.abs(s) <= solid[6] / 2 + 0.05 and math.abs(x - solid[1]) <= solid[4] / 2 then solid[2] - s * math.sin(a) + half * math.cos(a) else nil
	elseif b ~= 0 then
		local s = (x - solid[1] + half * math.sin(b)) / math.cos(b)
		return if math.abs(s) <= solid[4] / 2 + 0.05 and math.abs(z - solid[3]) <= solid[6] / 2 then solid[2] + s * math.sin(b) + half * math.cos(b) else nil
	end
	return if math.abs(x - solid[1]) <= solid[4] / 2 and math.abs(z - solid[3]) <= solid[6] / 2 then solid[2] + half else nil
end
-- Boxes whose surroundings do not reach this column are left out, so whole maps can be walked quickly.
local function close(solids: { { number } }, x: number, z: number): { { number } }
	local list = {}
	for _, solid in solids do
		local tall = if solid[7] or solid[8] then solid[5] / 2 else 0
		if math.abs(x - solid[1]) < solid[4] / 2 + tall + RADIUS + 0.1 and math.abs(z - solid[3]) < solid[6] / 2 + tall + RADIUS + 0.1 then
			table.insert(list, solid)
		end
	end
	return list
end
local function free(solids: { { number } }, x: number, y: number, z: number, tall: number): boolean
	for _, solid in solids do
		if not (solid[7] or solid[8]) and (solid[2] + solid[5] / 2 < y + 1.4 or solid[2] - solid[5] / 2 > y + tall) then
			continue
		end
		for _, off in { { 0, 0 }, { RADIUS, 0 }, { -RADIUS, 0 }, { 0, RADIUS }, { 0, -RADIUS } } do
			for up = 1.4, tall, 0.4 do
				if inside(solid, x + off[1], y + up, z + off[2]) then
					return false
				end
			end
		end
	end
	return true
end

type Node = { x: number, y: number, z: number }
-- Everywhere somebody can walk to from here, without a jump.
local function walk(solids: { { number } }, x: number, z: number, box: { number }, from: number?, tall: number?): { [string]: Node } -- from: how high it begins
	local found: { [string]: Node }, queue = {}, { { x = x, y = from or 0, z = z } } :: { Node }
	local cache: { [string]: { number } } = {}
	local function floors(px: number, pz: number): { number }
		local id = `{px},{pz}`
		if not cache[id] then
			local list, good, here = { 0 }, {}, close(solids, px, pz)
			for _, solid in here do
				local y = top(solid, px, pz)
				if y and y > 0 then
					table.insert(list, y)
				end
			end
			for _, y in list do
				if free(here, px, y, pz, tall or TALL) then
					table.insert(good, y)
				end
			end
			cache[id] = good
		end
		return cache[id]
	end
	local head = 1
	while head <= #queue do
		local at = queue[head]
		head += 1
		for _, way in { { CELL, 0 }, { -CELL, 0 }, { 0, CELL }, { 0, -CELL } } do
			local px, pz = at.x + way[1], at.z + way[2]
			if px < box[1] or px > box[2] or pz < box[3] or pz > box[4] then
				continue
			end
			for _, y in floors(px, pz) do
				local id = `{px},{pz},{math.round(y * 2)}`
				if math.abs(y - at.y) <= STEP and not found[id] then
					found[id] = { x = px, y = y, z = pz }
					table.insert(queue, found[id])
				end
			end
		end
	end
	return found
end
local function reaches(found: { [string]: Node }, x: number, y: number, z: number, near: number): boolean
	for _, node in found do
		if math.abs(node.y - y) < 0.7 and (node.x - x) ^ 2 + (node.z - z) ^ 2 < near * near then
			return true
		end
	end
	return false
end

return { inside = inside, top = top, close = close, free = free, walk = walk, reaches = reaches, CELL = CELL }
