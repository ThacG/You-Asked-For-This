--!strict
-- The streets of the city, from a plan of Town: asphalt with a kerb, pavements, the round square, zebra crossings, and the closed rows of
-- houses around it all, with tunnels the traffic comes out of. The ground below is lowered, so thin parts give every edge a clean line.
local CollectionService = game:GetService("CollectionService")

local Roads = require(game:GetService("ReplicatedStorage").Run.Roads)
local ShopDress = require(script.Parent.ShopDress)
local Town = require(script.Parent.Parent.Open.Town)

local Streets = {}

local ASPHALT, SLAB, STONE = Color3.fromHex("2A2D37"), Color3.fromHex("948B88"), Color3.fromHex("B3AAA0")
local WET = { Reflectance = 0.16 } -- it rains
local WHITE, YELLOW, INK, DEAD = Color3.fromHex("D9D4C8"), Color3.fromHex("D9A233"), Color3.fromHex("08080C"), Color3.fromHex("5A1512")
local ROAD, WALK, RING = Town.Road, Town.Walk, Town.Ring
local LOW = 4 -- how far the ground goes down below the streets
local LOOSE = { CanCollide = false, CanQuery = false, CastShadow = false }
local MOUTH, STOP = 7, 3 -- half a tunnel, and how far somebody gets into it

-- The ground between the houses. Lower wherever Streets.Build puts something over it.
function Streets.bed(town: Town.Town, x: number, z: number): number
	for i = 1, 2 do
		if math.abs(x - town.xs[i]) < 16 or math.abs(z - town.zs[i]) < 16 then
			return -LOW
		end
	end
	return if math.sqrt((x - town.x) ^ 2 + (z - town.z) ^ 2) < 31 then -LOW else 0
end

type Block = (parent: Instance, name: string, size: Vector3, at: CFrame, color: Color3, props: { [string]: any }?) -> Part

-- level: where the pavement is, in the space of threshold.
function Streets.Build(shell: Instance, threshold: CFrame, level: number, town: Town.Town, random: Random, block: Block)
	local function spot(x: number, y: number, z: number): CFrame
		return threshold * CFrame.new(-x, level + y, z)
	end
	-- top: how high its upper side is.
	local function flat(name: string, x: number, z: number, w: number, d: number, top: number, thick: number, color: Color3, material: Enum.Material, props: { [string]: any }?): Part
		local part = block(shell, name, Vector3.new(w, thick, d), spot(x, top - thick / 2, z), color, props)
		part.Material = material
		return part
	end
	local function disc(x: number, z: number, radius: number, top: number, thick: number, color: Color3, material: Enum.Material, props: { [string]: any }?): Part
		local part = block(shell, "Floor", Vector3.new(thick, radius * 2, radius * 2), spot(x, top - thick / 2, z) * CFrame.Angles(0, 0, math.pi / 2), color, props)
		part.Shape, part.Material = Enum.PartType.Cylinder, material
		return part
	end
	local street, stone = -Town.Kerb, Enum.Material.Pavement
	local x1, x2, z2 = town.roads[3].x0 + Roads.Tunnel, town.roads[3].x1 - Roads.Tunnel, town.roads[1].z1 - Roads.Tunnel

	-- Asphalt. The streets to the south lie on top, the others end at them.
	for _, x in town.xs do
		flat("Floor", x, z2 / 2, ROAD * 2, z2 + 40, street, 2, ASPHALT, Enum.Material.Asphalt, WET)
	end
	for _, z in town.zs do
		local from = x1 - 20
		for i = 1, 3 do
			local to = if i < 3 then town.xs[i] - ROAD else x2 + 20
			flat("Floor", (from + to) / 2, z, to - from, ROAD * 2, street, 2, ASPHALT, Enum.Material.Asphalt, WET)
			from = to + ROAD * 2
		end
	end
	disc(town.x, town.z, RING, street + 0.02, 2, ASPHALT, Enum.Material.Asphalt, WET)
	disc(town.x, town.z, Town.Island + 0.2, -0.03, 2, STONE, Enum.Material.Concrete)
	disc(town.x, town.z, Town.Island - 0.4, 0.05, 2, SLAB, stone)

	-- Pavements with kerbs, on both sides of a street and in pieces between the crossings.
	for index, road in town.roads do
		local down = road.dz ~= 0
		local middle, others = if down then road.x0 else road.z0, if down then town.zs else town.xs
		local mine, theirs = if down then town.x else town.z, if down then town.z else town.x
		local low, high = if down then -6 else x1 - 6, if down then z2 + 6 else x2 + 6
		local function lay(name: string, off: number, wide: number, from: number, to: number, top: number, color: Color3, material: Enum.Material, props: { [string]: any }?): Part
			local along = (from + to) / 2
			return flat(name, if down then middle + off else along, if down then along else middle + off, if down then wide else to - from, if down then to - from else wide, top, if name == "Floor" then 2 else 0.06, color, material, props)
		end
		local spans, from = {}, low
		for _, at in others do
			local gap = if middle == mine and at == theirs then 30 elseif down then ROAD else WALK
			table.insert(spans, { from, at - gap })
			from = at + gap
		end
		table.insert(spans, { from, high })
		for _, span in spans do
			for _, side in { -1, 1 } do
				lay("Floor", side * (ROAD + WALK + 0.6) / 2, WALK - ROAD + 0.6, span[1], span[2], 0.05, SLAB, stone)
				lay("Floor", side * (ROAD + 0.35), 0.8, span[1], span[2], 0.09, STONE, Enum.Material.Concrete)
				-- The line along the kerb is yellow, and red when something is on its way on this half, see TrafficController.
				local line = lay("RoadLine", side * (ROAD - 0.7), 0.35, span[1], span[2], street + 0.05, YELLOW, Enum.Material.SmoothPlastic, LOOSE)
				line:SetAttribute("Lane", index)
				-- From the first tunnel, higher x is on the right going south, and lower z going east.
				line:SetAttribute("Back", if down then side < 0 else side > 0)
				line:SetAttribute("Calm", YELLOW)
				CollectionService:AddTag(line, "TrafficMark")
			end
		end
		for along = low + 14, high - 14, 16 do -- the broken line in the middle
			local free = true
			for _, at in others do
				free = free and math.abs(along - at) > (if middle == mine and at == theirs then 42 else 24)
			end
			if free then
				lay("Dash", 0, 0.5, along - 2.6, along + 2.6, street + 0.05, WHITE, Enum.Material.SmoothPlastic, LOOSE)
			end
		end
		for _, at in others do -- zebra crossings at every arm
			for _, side in { -1, 1 } do
				local far = at + side * (if middle == mine and at == theirs then 34 else 16)
				for i = -2, 2 do
					lay("Zebra", i * 4.2, 2.1, far - 3, far + 3, street + 0.06, WHITE, Enum.Material.SmoothPlastic, LOOSE)
				end
			end
		end
	end

	-- Where the pavement follows the round road: narrow strips, and kerb stones over their ends.
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			for i = 1, 6 do
				local off = ROAD + (i - 0.5) * 1.5
				local from = math.sqrt(RING ^ 2 - off ^ 2)
				local long, wide = 30.2 - from, 1.52
				flat("Floor", town.x + sx * off, town.z + sz * (from + long / 2), wide, long, 0.05, 2, SLAB, stone)
				flat("Floor", town.x + sx * (from + long / 2), town.z + sz * off, long, wide, 0.05, 2, SLAB, stone)
			end
			flat("Floor", town.x + sx * 27, town.z + sz * 27, 14, 14, 0.05, 2, SLAB, stone)
			for i = 0, 5 do
				local angle = math.rad(23.2 + (i + 0.5) * 43.6 / 6)
				local at = spot(town.x + sx * math.sin(angle) * (RING + 0.35), 0.1 - 0.5, town.z + sz * math.cos(angle) * (RING + 0.35))
				local kerb = block(shell, "Floor", Vector3.new(3.75, 1, 0.9), at * CFrame.Angles(0, -sx * sz * angle, 0), STONE)
				kerb.Material = Enum.Material.Concrete
			end
		end
	end

	-- Lids that steam, and what the rain left behind.
	for _, x in town.xs do
		for _, z in town.zs do
			local round = x == town.x and z == town.z
			local lid = disc(x + (if round then 20 else 5.5), z + (if round then 0 else 4), 1.7, street + 0.06, 0.1, Color3.fromHex("23242A"), Enum.Material.DiamondPlate, LOOSE)
			lid.Name = "Manhole"
			lid:SetAttribute("Steam", true)
		end
	end
	for _ = 1, 16 do
		local road = town.roads[random:NextInteger(1, 4)]
		local x, z = Roads.at(road, random:NextInteger(0, 1) == 1, random:NextNumber(30, road.long - 30))
		local pool = disc(x, z, random:NextNumber(1.4, 3.4), street + 0.045, 0.05, Color3.fromHex("2A2C3A"), Enum.Material.Glass, LOOSE)
		pool.Name, pool.Reflectance, pool.Transparency = "Puddle", 0.35, 0.3
	end

	-- The rows of houses at the edge. Nobody gets further than a few steps into a tunnel.
	local wall = { Transparency = 1, CanQuery = false, CastShadow = false }
	for _, edge in town.edges do
		ShopDress.Put(shell, edge.kind, spot(edge.x, 0, edge.z) * CFrame.Angles(0, math.atan2(edge.outX, -edge.outZ), 0), Vector3.new(edge.scale, 1, 1))
		if not ShopDress.Has(edge.kind) then -- a narrow wall, or a stand-in while the models are missing
			local wide = (if string.find(edge.kind, "^TownEdge") then 60 else 36) * edge.scale
			for _, side in if edge.road then { -1, 1 } else { 0 } do
				local long, off = if side == 0 then wide else wide / 2 - MOUTH, side * (wide / 4 + MOUTH / 2)
				local size = Vector3.new(if edge.outX == 0 then long else 13, 36, if edge.outX == 0 then 13 else long)
				block(shell, "Row", size, spot(edge.x + math.abs(edge.outZ) * off, 18, edge.z + math.abs(edge.outX) * off), Color3.fromHex("8E5540")).Material = Enum.Material.Brick
			end
		end
		if edge.road then
			local lineX, lineZ = edge.x - edge.outX * 8.4, edge.z - edge.outZ * 8.4 -- the border itself
			local function across(name: string, off: number, out: number, long: number, high: number, thick: number, color: Color3, props: { [string]: any }): Part
				local flatX = edge.outX == 0
				return block(shell, name, Vector3.new(if flatX then long else thick, high, if flatX then thick else long), spot(lineX + edge.outX * out + math.abs(edge.outZ) * off, high / 2 - 0.6, lineZ + edge.outZ * out + math.abs(edge.outX) * off), color, props)
			end
			across("Dark", 0, Roads.Tunnel + 0.2, MOUTH * 2 + 0.6, 17, 0.4, INK, { CastShadow = false })
			across("Border", 0, STOP, MOUTH * 2 + 1, 60, 1, INK, wall)
			for _, side in { -1, 1 } do
				across("Border", side * (MOUTH + (WALK + 1 - MOUTH) / 2), 0, WALK + 1 - MOUTH, 60, 1, INK, wall)
				across("Border", side * (MOUTH + 0.5), STOP / 2, 1, 60, STOP + 1, INK, wall)
				-- A lamp on each side of the mouth, dark until a car comes.
				local lamp = across("RoadLine", side * (MOUTH + 1.1), -0.5, 0.9, 0.9, 0.5, DEAD, LOOSE)
				lamp.CFrame += Vector3.yAxis * 7.4
				lamp:SetAttribute("Lane", edge.road)
				lamp:SetAttribute("Back", edge.outX + edge.outZ > 0)
				lamp:SetAttribute("Calm", DEAD)
				CollectionService:AddTag(lamp, "TrafficMark")
			end
		end
	end
end

-- The red light of a traffic light belongs to both streets of its crossing.
function Streets.light(home: Instance, town: Town.Town, x: number, z: number)
	for _, item in home:GetDescendants() do
		if item:GetAttribute("Surface") == "Glow_red" then
			for i, road in town.roads do
				if math.abs(if road.dx == 0 then x - road.x0 else z - road.z0) < WALK then
					item:SetAttribute(if item:GetAttribute("Lane") then "Other" else "Lane", i)
				end
			end
			item:SetAttribute("Calm", DEAD);
			(item :: BasePart).Color = DEAD
			CollectionService:AddTag(item, "TrafficMark")
		end
	end
end

return Streets
