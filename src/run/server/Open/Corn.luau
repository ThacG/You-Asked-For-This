--!strict
-- Corn: blocks people walk through and nobody looks through. Pure rules in map space. Whoever stands in it, or behind it, is not seen
-- from further away than Near, and sees no further either. See Creatures/Grid for the rule and SmashService for what flattens it.
-- One field belongs to one plan and is shared by everybody who asks, so corn that lies down is down for all of them.
local Corn = {}

export type Block = { x: number, z: number, room: number, flat: boolean? } -- flat: from the start, as in a crop circle
export type Rect = { x: number, z: number, w: number, d: number }
export type Corn = { blocks: { Block }, down: { [number]: boolean }, at: (number, number) -> number? }

Corn.Size = 10
Corn.High = 9
Corn.Near = 12 -- closer than this, everybody sees everybody
Corn.Most = 200
local HALF_BLOCK = Corn.Size / 2
local SLOT = 5 -- the lookup is this fine

local function slot(x: number, z: number): number
	return math.floor(z / SLOT) * 1000 + math.floor(x / SLOT)
end

function Corn.new(blocks: { Block }): Corn
	local near: { [number]: { number } }, down = {}, {}
	for i, block in blocks do
		if block.flat then
			down[i] = true
		end
		for x = block.x - HALF_BLOCK, block.x + HALF_BLOCK, SLOT do
			for z = block.z - HALF_BLOCK, block.z + HALF_BLOCK, SLOT do
				local id = slot(x, z)
				near[id] = near[id] or {}
				table.insert(near[id], i)
			end
		end
	end
	return {
		blocks = blocks, down = down,
		at = function(x: number, z: number): number? -- the standing block here
			local list = near[slot(x, z)]
			for _, i in list or {} do
				if not down[i] and math.abs(blocks[i].x - x) <= HALF_BLOCK and math.abs(blocks[i].z - z) <= HALF_BLOCK then
					return i
				end
			end
			return nil
		end,
	}
end

-- Is there corn between two points that far apart? The ends count, so this holds both ways.
function Corn.hides(corn: Corn, ax: number, az: number, bx: number, bz: number): boolean
	local dx, dz = bx - ax, bz - az
	local far = math.sqrt(dx * dx + dz * dz)
	if far <= Corn.Near then
		return false
	end
	local steps = math.ceil(far)
	for i = 0, steps do
		if corn.at(ax + dx * i / steps, az + dz * i / steps) then
			return true
		end
	end
	return false
end

-- Lays down whatever this circle touches. The numbers of the blocks that fell just now.
function Corn.mow(corn: Corn, x: number, z: number, radius: number): { number }
	local fell = {}
	for i, block in corn.blocks do
		if not corn.down[i] then
			local dx, dz = math.max(0, math.abs(block.x - x) - HALF_BLOCK), math.max(0, math.abs(block.z - z) - HALF_BLOCK)
			if dx * dx + dz * dz <= radius * radius then
				corn.down[i] = true
				table.insert(fell, i)
			end
		end
	end
	return fell
end

local function meets(block: Block, box: Rect, gap: number): boolean
	return math.abs(block.x - box.x) < HALF_BLOCK + box.w / 2 + gap and math.abs(block.z - box.z) < HALF_BLOCK + box.d / 2 + gap
end

-- The same field without the blocks that something new needs the ground of.
function Corn.without(corn: Corn, boxes: { Rect }, gap: number): Corn
	local list = {}
	for _, block in corn.blocks do
		local clear = true
		for _, box in boxes do
			clear = clear and not meets(block, box, gap)
		end
		if clear then
			table.insert(list, block)
		end
	end
	return Corn.new(list)
end

-- The same field with a round clearing that somebody has pressed into it.
function Corn.circle(corn: Corn, x: number, z: number, radius: number): Corn
	local list = {}
	for _, block in corn.blocks do
		local copy = table.clone(block)
		copy.flat = block.flat or (block.x - x) ^ 2 + (block.z - z) ^ 2 < radius * radius or nil
		table.insert(list, copy)
	end
	return Corn.new(list)
end

-- A maze of corn on a board of 8 by 8 spots. true: corn. Every way in it leads to every other one, and a few of them in circles.
function Corn.maze(random: Random): { { boolean } }
	local grid = {}
	for c = 1, 8 do
		grid[c] = table.create(8, true)
	end
	local seen, stack = { [0] = true }, { 0 }
	grid[1][1] = false
	while #stack > 0 do
		local at = stack[#stack]
		local c, r, ways = at % 4, at // 4, {}
		for _, way in { { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 } } do
			local x, z = c + way[1], r + way[2]
			if x >= 0 and x < 4 and z >= 0 and z < 4 and not seen[z * 4 + x] then
				table.insert(ways, way)
			end
		end
		if #ways == 0 then
			table.remove(stack)
			continue
		end
		local way = ways[random:NextInteger(1, #ways)]
		local x, z = c + way[1], r + way[2]
		grid[c * 2 + 1 + way[1]][r * 2 + 1 + way[2]], grid[x * 2 + 1][z * 2 + 1] = false, false
		seen[z * 4 + x] = true
		table.insert(stack, z * 4 + x)
	end
	for _ = 1, 2 do -- a second way round, so that nobody is caught in a dead end for good
		local c, r = random:NextInteger(0, 2), random:NextInteger(0, 3)
		if random:NextInteger(0, 1) == 1 then
			grid[c * 2 + 2][r * 2 + 1] = false
		else
			grid[r * 2 + 1][c * 2 + 2] = false
		end
	end
	grid[8][random:NextInteger(0, 3) * 2 + 1], grid[random:NextInteger(0, 3) * 2 + 1][8] = false, false -- two ways out through the thick sides
	return grid
end

-- No more than this many of the kelp.
function Corn.cut(list: { Block }, most: number)
	while #list > most do
		table.remove(list)
	end
end

-- Fills the zones that grow it. rooms: with kind and box. closed: where none may stand, as rectangles, things: what stands there already.
function Corn.lay(random: Random, rooms: { any }, things: { any }, closed: { Rect }): Corn
	local list: { Block } = {}
	local function add(x: number, z: number, room: number)
		local block = { x = x, z = z, room = room }
		for _, box in things do
			if meets(block, box, 0.6) then
				return
			end
		end
		for _, box in closed do
			if meets(block, box, 0) then
				return
			end
		end
		if #list < Corn.Most then
			table.insert(list, block)
		end
	end
	for _, room in rooms do -- the mazes first, they need all of theirs
		if room.kind == "Maze" then
			local grid, flipX, flipZ = Corn.maze(random), random:NextInteger(0, 1) == 1, random:NextInteger(0, 1) == 1
			for c = 1, 8 do
				for r = 1, 8 do
					if grid[c][r] then
						local u, v = (c - 4.5) * Corn.Size, (r - 4.5) * Corn.Size
						add(room.box.x + (if flipX then -u else u), room.box.z + (if flipZ then -v else v), room.id)
					end
				end
			end
		end
	end
	for _, room in rooms do
		if room.kind == "Corn" then
			for _, x in { -10, 10 } do -- rows that run away from the capsule, with a lane between them
				for _, z in { -13.3, 0, 13.3 } do
					add(room.box.x + x, room.box.z + z, room.id)
				end
			end
		end
	end
	for _, room in rooms do -- a kelp forest: six to a square, with lanes between them
		if room.kind == "Kelp" then
			for sx = -(room.w - 1) / 2, (room.w - 1) / 2 do
				for sz = -(room.h - 1) / 2, (room.h - 1) / 2 do
					for _, x in { -10, 10 } do
						for _, z in { -13.3, 0, 13.3 } do
							add(room.box.x + sx * 40 + x, room.box.z + sz * 40 + z, room.id)
						end
					end
				end
			end
		end
	end
	Corn.cut(list, 120)
	return Corn.new(list)
end

return Corn
