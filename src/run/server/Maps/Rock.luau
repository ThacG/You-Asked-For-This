--!strict
-- Turns the rooms of a building into a cave. The plan stays what it is, with its flat walls, and the terrain grows over them: rock that
-- bulges out of the walls, a vault that is low at the sides and high in the middle, and a lake with a hole in the roof above it.
-- Rock keeps away from doors, from whatever stands or hangs somewhere, and from passages that are narrow already.
local Soils = require(script.Parent.Parent.Open.Soils)

local Rock = {}

local VOXEL = 4
local CELL = 40
local NARROW = 4.6 -- this much stays free on each side of the middle of a passage
Rock.Water = -0.5 -- its surface, a slab whose edge the shore hides
local LAKE = { wide = 25, deep = 1.8, shore = 8 } -- ankle deep, and the shore is flat
local HOLE = 7.5 -- half the width of the hole over the lake
-- In front of the capsule nothing grows: its whole front has to be seen, and nobody may have to look for the door. The capsule is 37 wide
-- and 25 high, and its opening in the building is one cell.
Rock.Front = { x = 0, z = 7, w = 52, d = 14, high = 27 }

type Rect = { x: number, z: number, w: number, d: number }
export type Clear = { x: number, y: number, z: number, r: number }
export type Cave = { roof: (number, number) -> number, side: (number, number) -> number, lake: { x: number, z: number, room: number }?, carve: (Rect, boolean) -> () }

local function gap(rect: Rect, x: number, z: number): number
	local dx, dz = math.max(math.abs(x - rect.x) - rect.w / 2, 0), math.max(math.abs(z - rect.z) - rect.d / 2, 0)
	return math.sqrt(dx * dx + dz * dz)
end

local function smooth(a: number, b: number, x: number): number
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

-- Which square of the floor. A number and no text: rounding -0.3 gives "-0", which is not "0", and that once filled half of the middle
-- column with rock, right in front of the capsule.
local function cell(x: number, z: number): number
	return math.round(x / CELL) * 1000 + math.floor(z / CELL)
end

local function join(a: number, b: number, soft: number): number -- the nearer of two surfaces, with a round corner between them
	local h = math.max(soft - math.abs(a - b), 0) / soft
	return math.min(a, b) - h * h * soft / 4
end

-- Where the lake lies: in the hall that has one.
function Rock.lake(plan: any): { x: number, z: number, room: number }?
	for _, thing in plan.things do
		if thing.kind == "LakeWater" and plan.rooms[thing.room].box.w >= 70 and plan.rooms[thing.room].box.d >= 70 then
			return { x = thing.x, z = thing.z, room = thing.room }
		end
	end
	return nil
end

-- high: how high the walls are. open: how high the openings are. clear: round spots that have to stay empty, such as signs.
function Rock.Build(threshold: CFrame, plan: any, high: number, open: { [string]: number }, clear: { Clear }): Cave
	Soils.Load("Cavern")
	local seed = plan.seed % 997 + 0.5
	local inside: { [number]: boolean } = {}
	local x1, x2, z2 = 0, 0, 0
	for _, room in plan.rooms do
		local box = room.box
		for cx = box.x - box.w / 2 + CELL / 2, box.x + box.w / 2, CELL do
			for cz = box.z - box.d / 2 + CELL / 2, box.z + box.d / 2, CELL do
				inside[cell(cx, cz)] = true
			end
		end
		x1, x2, z2 = math.min(x1, box.x - box.w / 2), math.max(x2, box.x + box.w / 2), math.max(z2, box.z + box.d / 2)
	end
	local walls: { Rect } = {}
	for _, rect in plan.walls do
		if rect.z >= 0 then
			table.insert(walls, rect)
		end
	end
	local lintels, doors = {}, {}
	for _, link in plan.links do
		if open[link.kind] then
			table.insert(lintels, { x = link.x, z = link.z, w = if link.along == "X" then link.width else 1, d = if link.along == "X" then 1 else link.width, from = open[link.kind], half = link.width / 2, alongX = link.along == "X" })
		end
		if link.kind == "Door" then
			table.insert(doors, link)
		end
	end
	local lake = Rock.lake(plan)

	local a, b = threshold * Vector3.new(-x2 - 6, 0, 0), threshold * Vector3.new(-x1 + 6, 0, z2 + 6)
	local region = Region3.new(Vector3.new(math.min(a.X, b.X), threshold.Y - 7, math.min(a.Z, b.Z)), Vector3.new(math.max(a.X, b.X), threshold.Y + high + 5, math.max(a.Z, b.Z))):ExpandToGrid(VOXEL)
	local size, from = region.Size / VOXEL, region.CFrame.Position - region.Size / 2
	local wide, tall, deep = math.round(size.X), math.round(size.Y), math.round(size.Z)
	local function at(i: number, k: number): (number, number)
		local spot = threshold:PointToObjectSpace(Vector3.new(from.X + (i - 0.5) * VOXEL, threshold.Y, from.Z + (k - 0.5) * VOXEL))
		return -spot.X, spot.Z
	end
	local function side(x: number, z: number): number -- to the nearest wall
		local best = 40
		for _, rect in walls do
			best = math.min(best, gap(rect, x, z))
		end
		return best
	end
	local function roof(x: number, z: number): number
		local usual = math.clamp(19 + 8 * smooth(3, 19, side(x, z)) + math.noise(x / 17, z / 17, seed) * 5, 18.5, high - 2.4)
		return usual + math.max(0, math.min(Rock.Front.high, high - 2.4) - usual) * (1 - smooth(0, 14, gap(Rock.Front, x, z)))
	end

	local free = table.create(wide)
	for i = 1, wide do
		local line = table.create(deep, 0)
		for k = 1, deep do
			line[k] = side(at(i, k))
		end
		free[i] = line
	end
	local solid, kind = table.create(wide), table.create(wide)
	local stone, flow, bed = Soils.List.CaveRock.slot, Soils.List.Flowstone.slot, Soils.List.Stream.slot
	for i = 1, wide do
		local columns, kinds = table.create(tall), table.create(tall)
		for j = 1, tall do
			columns[j], kinds[j] = table.create(deep, 0), table.create(deep, stone)
		end
		for k = 1, deep do
			local x, z = at(i, k)
			local within = inside[cell(x, z)]
			local near, room = free[i][k], 0
			for di = math.max(1, i - 3), math.min(wide, i + 3) do
				for dk = math.max(1, k - 3), math.min(deep, k + 3) do
					room = math.max(room, free[di][dk])
				end
			end
			-- How far the rock comes out of the wall: not at all beside a door and in front of the capsule.
			local most = math.min(6, room - NARROW)
			local bare = smooth(1, 13, gap(Rock.Front, x, z))
			for _, door in doors do
				bare = math.min(bare, smooth(4, 8.5, math.sqrt((x - door.x) ^ 2 + (z - door.z) ^ 2)))
			end
			local things: { { far: number, top: number } } = {}
			for _, thing in plan.things do
				local far = gap(thing, x, z)
				if far < 6 and thing.kind ~= "LakeWater" and thing.kind ~= "Pillar" then
					table.insert(things, { far = far, top = thing.h })
				end
			end
			local spots: { Clear } = {}
			for _, one in clear do
				if (one.x - x) ^ 2 + (one.z - z) ^ 2 < (one.r + 5) ^ 2 then
					table.insert(spots, one)
				end
			end
			local arches = {}
			for _, one in lintels do
				local far = gap(one, x, z)
				if far < 10 then
					table.insert(arches, { far = far, from = one.from - (if one.half > 6 then 3.5 * math.min(1, math.abs(if one.alongX then x - one.x else z - one.z) / one.half) ^ 3 else 0) })
				end
			end
			local top = roof(x, z)
			local ground = -99
			local under = if lake then math.sqrt((x - lake.x) ^ 2 + (z - lake.z) ^ 2) else math.huge
			if lake and gap(plan.rooms[lake.room].box, x, z) < 3 then
				local dry = 1
				for _, thing in plan.things do
					if thing.room == lake.room and thing.kind ~= "LakeWater" and thing.kind ~= "OldRowboat" and thing.kind ~= "LakeJetty" then
						dry = math.min(dry, smooth(1.5, 6, gap(thing, x, z)))
					end
				end
				local edge = LAKE.wide + math.noise(x / 15, z / 15, seed + 9) * 9
				ground = -0.1 - LAKE.deep * math.min(smooth(0, LAKE.shore, edge - under), smooth(2, 9, near), dry)
			end
			for j = 1, tall do
				local y = from.Y + (j - 0.5) * VOXEL - threshold.Y
				local out = -8
				if z < 0.5 and (y < 22 or math.abs(x) < 26) then
					out = 8
				elseif within or z < 0.5 then
					local lump = math.noise(x / 12, y / 10 + seed, z / 12)
					local swell = math.max(0, math.min(most, 2.7 + lump * 3.4 + 5 * smooth(6, 24, y))) * bare
					out = if swell > 2 then near - swell else 8 -- thinner rock would only be splinters
					for _, thing in things do
						if y < thing.top + 3 then
							out = math.max(out, 2 - thing.far)
						end
					end
					for _, arch in arches do
						local thick = math.min(3 + lump * 2, 6) * bare
						if thick > 2.2 then
							out = join(out, math.max(arch.far - thick, arch.from - y), 3)
						end
					end
					for _, one in spots do
						out = math.max(out, one.r - math.sqrt((one.x - x) ^ 2 + (one.y - y) ^ 2 + (one.z - z) ^ 2))
					end
					out = join(out, math.min(top + lump * 2, high - 2.6) - y, if swell > 2 then 7 else 1)
					if y > 12 then
						out = math.max(out, HOLE + lump * 2 - under)
					end
					if ground > -50 then
						out = math.min(out, y - ground)
					end
				end
				-- Measured in Studio: the surface lies where a voxel's middle has nothing left.
				columns[j][k] = math.clamp(-out / VOXEL, 0, 1)
				kinds[j][k] = if y < 1 and ground < -0.6 then bed elseif math.noise(x / 26, y / 40, z / 26 + seed) > 0.13 then flow else stone
			end
		end
		solid[i], kind[i] = columns, kinds
	end
	-- Splinters: a column of rock with nothing beside it.
	local function some(i: number, j: number, k: number): number
		return if solid[i] and (solid[i][j][k] or 0) > 0.12 then 1 else 0
	end
	for _ = 1, 2 do
		local thin: { { number } } = {}
		for i = 2, wide - 1 do
			for j = 1, tall do
				for k = 2, deep - 1 do
					if solid[i][j][k] > 0 and some(i - 1, j, k) + some(i + 1, j, k) + some(i, j, k - 1) + some(i, j, k + 1) < 2 then
						table.insert(thin, { i, j, k })
					end
				end
			end
		end
		for _, one in thin do
			solid[one[1]][one[2]][one[3]] = 0
		end
	end
	workspace.Terrain:WriteVoxelChannels(region, VOXEL, { SolidOccupancy = solid, SolidMaterialIndex = kind, })

	return {
		roof = roof, side = side, lake = lake,
		-- Takes the rock away where a wall or a piece of the roof is gone.
		carve = function(rect: Rect, above: boolean)
			local across = if above then 0 else 13
			local alongX = rect.w >= rect.d
			local low, up = if above then 11 else 0.6, high + 6
			workspace.Terrain:FillBlock(
				threshold * CFrame.new(-rect.x, (low + up) / 2, rect.z),
				Vector3.new(rect.w + (if alongX then 0 else across), up - low, rect.d + (if alongX then across else 0)),
				Enum.Material.Air
			)
		end,
	}
end

return Rock
