--!strict
-- The airport's own building parts: the high baggage hall, the belts with their carousel and the curtains in the walls, and the glass front
-- with the last plane behind it. Rooms calls this. The tower in the hall is a piece of the plan. What the belts do is AirportActs'.
-- Names of the models this looks for: BeltStraight, BeltCorner, CarouselRing, BeltHatch and OldAirliner. While they are missing, plain
-- blocks of the same sizes stand there. What people stand on is always the same blocks, seen or not, because they have the speed.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Airport = require(ReplicatedStorage.Run.Airport)
local Belts = require(ReplicatedStorage.Run.Belts)
local ShopDress = require(script.Parent.ShopDress)

local BaggageHall = {}

local RUBBER, STEEL, RED, STRIP = Color3.fromHex("2B2D30"), Color3.fromHex("8C98A6"), Color3.fromHex("E2574C"), Color3.fromHex("3B3F45")
local NIGHT, GLASS = Color3.fromHex("10182A"), Color3.fromHex("8FB4CC")
local LOOSE = { CanCollide = false, CanQuery = false, CastShadow = false }
local TOP = Belts.High - 0.1 -- the floor lies at -0.1

-- The walls above the ordinary ones, a ceiling, and eight lamps.
function BaggageHall.Build(home: Instance, box: any, low: number, tools: any, colors: { edge: Color3, trim: Color3, glow: Color3, ceiling: Color3 }): any
	local block, paper, tall = tools.block, tools.paper, Airport.Tall
	local middle = Vector3.new(box.x, 0, box.z)
	for _, face in { Vector3.new(0, 0, 1), Vector3.new(0, 0, -1), Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0) } do
		local side = Vector3.new(math.abs(face.Z), 0, math.abs(face.X))
		local thick = Vector3.new(math.abs(face.X), 0, math.abs(face.Z))
		local out = middle - face * 40
		local wall = block(home, "Wall", side * 80 + thick + Vector3.yAxis * (tall - low), out + Vector3.yAxis * ((tall + low) / 2 - 0.1), colors.edge, { CastShadow = false })
		paper(wall, side.X > 0.5, tall - low)
		block(home, "Ledge", side * 80 + Vector3.yAxis * 0.9 + thick * 2.2, out + face * 1.1 + Vector3.yAxis * (low - 0.5), colors.trim, { CastShadow = false })
		for _, u in { -24, 24 } do
			local lamp = block(home, "Lamp", side * 6 + thick * 0.6 + Vector3.yAxis * 0.8, out + face * 1.2 + side * u + Vector3.yAxis * 26, colors.glow, { Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, CastShadow = false })
			local light = Instance.new("PointLight")
			light.Name, light.Range, light.Brightness, light.Color, light.Shadows, light.Parent = "SurfaceLight", 48, 1.1, colors.glow, false, lamp
			lamp:SetAttribute("State", "On")
			CollectionService:AddTag(lamp, "ShopLamp")
		end
	end
	local ceiling = block(home, "Ceiling", Vector3.new(box.w, 1, box.d), Vector3.new(box.x, tall + 0.4, box.z), colors.ceiling, { CastShadow = false })
	return { bays = {}, ceiling = ceiling, loot = {} }
end

export type Rubber = { part: BasePart, belt: number, way: Vector3 } -- way: in the world, 1 long

-- The belts. high: how high a wall is, to close it over a curtain.
function BaggageHall.Belts(folder: Instance, net: Belts.Net, high: number, tools: any, colors: { edge: Color3 }): { rubber: { Rubber } }
	local place, block, paper = tools.place, tools.block, tools.paper
	local home = Instance.new("Folder")
	home.Name, home.Parent = "Belts", folder
	local rubber: { Rubber } = {}
	local has = { Straight = ShopDress.Has("BeltStraight"), Corner = ShopDress.Has("BeltCorner"), Ring = ShopDress.Has("CarouselRing"), Hatch = ShopDress.Has("BeltHatch") }

	-- A block that lies along dx, dz and carries that way. lift: pieces that overlap lie a hair apart, so they do not flicker.
	local function slab(belt: number, x: number, z: number, dx: number, dz: number, long: number, wide: number, seen: boolean, lift: number)
		local origin = place(Vector3.new(x, 0, z)).Position
		local way = place(Vector3.new(x + dx, 0, z + dz)).Position - origin
		local part = Instance.new("Part")
		part.Name, part.Size, part.Color, part.Material = "Rubber", Vector3.new(wide, Belts.High, long), RUBBER, Enum.Material.SmoothPlastic
		part.Anchored, part.Transparency, part.CastShadow = true, if seen then 0 else 1, seen
		part.CFrame = CFrame.lookAlong(place(Vector3.new(x, TOP - Belts.High / 2 + lift, z)).Position, way)
		part:SetAttribute("Belt", belt)
		part:SetAttribute("Way", way)
		part.AssemblyLinearVelocity = way * Belts.Speed
		CollectionService:AddTag(part, "AirportRubber") -- clients let its picture run, and give it the same speed
		part.Parent = home
		table.insert(rubber, { part = part, belt = belt, way = way })
		for _, side in if seen then { -1, 1 } else {} do
			local rail = Instance.new("Part")
			rail.Name, rail.Size, rail.Color, rail.Material = "Rail", Vector3.new(0.35, 0.3, long), STEEL, Enum.Material.Metal
			rail.Anchored, rail.CanCollide, rail.CanQuery, rail.CanTouch, rail.CastShadow = true, false, false, false, false
			rail.CFrame = part.CFrame * CFrame.new(side * (wide / 2 - 0.17), Belts.High / 2, 0)
			rail.Parent = home
		end
	end
	local function turnOf(dx: number, dz: number): CFrame -- a model's front looks along +Z, the map runs mirrored along X
		return CFrame.Angles(0, math.atan2(-dx, dz), 0)
	end

	for _, piece in net.pieces do
		if piece.kind == "Straight" then
			local long = if piece.dx ~= 0 then piece.w else piece.d
			slab(piece.belt, piece.x, piece.z, piece.dx, piece.dz, long, Belts.Wide, not has.Straight, 0)
			if has.Straight then
				ShopDress.Put(home, "BeltStraight", place(Vector3.new(piece.x, -0.1, piece.z)) * turnOf(piece.dx, piece.dz), Vector3.new(1, 1, long / 12), true)
			end
		else
			local px, pz, spin = piece.px :: number, piece.pz :: number, piece.spin :: number
			local from = math.atan2(piece.z - piece.dz * Belts.Turn - pz, piece.x - piece.dx * Belts.Turn - px)
			local count = 6
			for i = 1, count do
				local angle = from + spin * (i - 0.5) / count * math.pi / 2
				local long = 2 * (Belts.Turn + Belts.Wide / 2) * math.tan(math.pi / 4 / count)
				slab(piece.belt, px + math.cos(angle) * Belts.Turn, pz + math.sin(angle) * Belts.Turn, -math.sin(angle) * spin, math.cos(angle) * spin, long, Belts.Wide, not has.Corner, -0.02 - i % 2 * 0.02)
			end
			if has.Corner then
				ShopDress.Put(home, "BeltCorner", place(Vector3.new(piece.x, -0.1, piece.z)) * turnOf(piece.dx, piece.dz), Vector3.new(spin, 1, 1), true)
			end
		end
	end
	local ring, count = Belts.Ring, 28
	for i = 1, count do -- it lies a little over the ends of the belts
		local angle = i / count * math.pi * 2
		slab(0, net.x + math.cos(angle) * ring.mid, net.z + math.sin(angle) * ring.mid, -math.sin(angle), math.cos(angle), 2 * ring.out * math.tan(math.pi / count), ring.out - ring.inner, not has.Ring, 0.03 + i % 2 * 0.02)
	end
	if has.Ring then
		ShopDress.Put(home, "CarouselRing", place(Vector3.new(net.x, -0.1, net.z)), nil, true)
	end

	-- The holes: the wall goes on above them, and strips of rubber hang in them. Everybody walks through a strip.
	for _, hole in net.holes do
		local alongX = hole.along == "X"
		local function size(long: number, tall: number, deep: number): Vector3
			return if alongX then Vector3.new(long, tall, deep) else Vector3.new(deep, tall, long)
		end
		local function at(along: number, y: number, out: number): Vector3
			return Vector3.new(hole.x + (if alongX then along else out), y, hole.z + (if alongX then out else along))
		end
		paper(block(home, "Lintel", size(Belts.Hole.wide, high - Belts.Hole.high, 1), at(0, (high + Belts.Hole.high) / 2 - 0.1, 0), colors.edge), alongX)
		if has.Hatch then
			ShopDress.Put(home, "BeltHatch", place(at(0, -0.1, 0)) * turnOf(if alongX then 0 else 1, if alongX then 1 else 0), nil, true)
		else
			for _, side in { -1, 1 } do
				block(home, "Hatch", size(1.6, Airport.Hatch.high, Airport.Hatch.deep), at(side * 4.9, Airport.Hatch.high / 2 - 0.1, 0), STEEL, LOOSE)
			end
			block(home, "Hatch", size(Airport.Hatch.wide, 1.2, Airport.Hatch.deep), at(0, Belts.Hole.high + 0.4, 0), STEEL, LOOSE)
		end
		for i = 1, 8 do
			local strip = block(home, "Strip", size(0.96, Belts.Hole.high - Belts.High - 0.15, 0.2), at(i - 4.5, (Belts.Hole.high + Belts.High) / 2 - 0.05, if i % 2 == 0 then 0.1 else -0.1), STRIP, { CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
			strip:SetAttribute("Out", place(at(0, 0, 1)).Position - place(at(0, 0, 0)).Position)
			CollectionService:AddTag(strip, "AirportStrip")
		end
		for _, out in { -1, 1 } do
			local lamp = block(home, "Warning", Vector3.new(1, 1, 1), at(0, Belts.Hole.high + 1.7, out * 1.2), RED, { CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Shape = Enum.PartType.Ball })
			CollectionService:AddTag(lamp, "AirportWarning")
		end
	end
	return { rubber = rubber }
end

-- How much higher than the floor the rubber lies at a point of the ground storey.
function BaggageHall.Height(net: Belts.Net): (number, number) -> number
	return function(x: number, z: number): number
		return if z > 0 and Belts.on(net, x, z) then Belts.High else 0
	end
end

-- The glass front. wall: the piece of the outer wall it replaces. side: which end of the map lies behind it.
function BaggageHall.Window(shell: Instance, wall: any, side: number, high: number, tools: any, colors: { edge: Color3, trim: Color3 })
	local block, paper, place = tools.block, tools.paper, tools.place
	local from, to = Airport.Pane.from, Airport.Pane.to
	paper(block(shell, "Wall", Vector3.new(1, from, wall.d), Vector3.new(wall.x, from / 2 - 0.1, wall.z), colors.edge), false, from)
	paper(block(shell, "Wall", Vector3.new(1, high - to, wall.d), Vector3.new(wall.x, (high + to) / 2 - 0.1, wall.z), colors.edge), false, high - to)
	local pane = block(shell, "Pane", Vector3.new(0.3, to - from, wall.d), Vector3.new(wall.x, (from + to) / 2 - 0.1, wall.z), GLASS, { Transparency = 0.82, Reflectance = 0.06, CastShadow = false })
	pane:SetAttribute("Out", place(Vector3.new(wall.x + side, 0, wall.z)).Position - place(Vector3.new(wall.x, 0, wall.z)).Position)
	CollectionService:AddTag(pane, "AirportPane") -- clients let the rain run down
	local count = math.max(2, math.round(wall.d / 9))
	for i = 0, count do
		block(shell, "Mullion", Vector3.new(0.7, to - from, 0.5), Vector3.new(wall.x, (from + to) / 2 - 0.1, wall.z - wall.d / 2 + 0.25 + (wall.d - 0.5) * i / count), colors.trim, LOOSE)
	end

	-- Outside: wet concrete, a dark sky and the plane that never left. Nobody gets there.
	local out = Instance.new("Folder")
	out.Name, out.Parent = "Apron", shell
	local x = wall.x + side * Airport.Plane.far
	block(out, "Concrete", Vector3.new(104, 1, 130), Vector3.new(wall.x + side * 52.6, -2, wall.z), Color3.fromHex("3A3F47"), { CanQuery = false, Reflectance = 0.06, CastShadow = false })
	for _, one in { { 104.6, 0, 1, 130 }, { 52, 65, 104, 1 }, { 52, -65, 104, 1 } } do
		block(out, "Night", Vector3.new(one[3], 62, one[4]), Vector3.new(wall.x + side * one[1], 29, wall.z + one[2]), NIGHT, LOOSE)
	end
	block(out, "Night", Vector3.new(104, 1, 130), Vector3.new(wall.x + side * 52.6, 60, wall.z), NIGHT, LOOSE)
	local stand = place(Vector3.new(x, -1.6, wall.z)) * CFrame.Angles(0, side * (math.pi / 2 - Airport.Plane.turn), 0)
	if ShopDress.Has("OldAirliner") then
		ShopDress.Put(out, "OldAirliner", stand, nil, true)
	else
		for _, solid in require(ReplicatedStorage.Run.AirportPieces).OldAirliner.solids do
			local part = block(out, "Plane", Vector3.new(solid[4], solid[5], solid[6]), Vector3.new(x, 0, wall.z), Color3.fromHex("D8DCDD"), LOOSE)
			part.CFrame = stand * CFrame.new(solid[1], solid[2], solid[3])
		end
	end
	for _, z in { -40, 40 } do -- two lamps on masts, so that the plane is seen
		local lamp = block(out, "Floodlight", Vector3.new(3, 1.4, 3), Vector3.new(wall.x + side * 20, 24, wall.z + z), Color3.fromHex("FFE8C4"), { Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, CastShadow = false })
		local light = Instance.new("PointLight")
		light.Range, light.Brightness, light.Color, light.Shadows, light.Parent = 60, 1.6, Color3.fromHex("FFE8C4"), false, lamp
	end
	for i = -5, 5 do -- small blue lights along the taxiway
		block(out, "Taxiway", Vector3.new(0.7, 0.7, 0.7), Vector3.new(wall.x + side * 84, -1.2, wall.z + i * 11), Color3.fromHex("5CB4FF"), { Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, CastShadow = false })
	end
end

-- One doorway with its row of three arches, side by side. link: the opening. Gives back the folder they are in.
function BaggageHall.Arches(folder: Instance, link: any, index: number, tools: any): Folder
	local place, block = tools.place, tools.block
	local home = Instance.new("Folder")
	home.Name = "Arch"
	home:SetAttribute("Arch", index)
	home:SetAttribute("At", place(Vector3.new(link.x, 6, link.z)).Position)
	local alongX, modelled = link.along == "X", ShopDress.Has("MetalArch")
	home:SetAttribute("Axis", (place(Vector3.new(if alongX then 1 else 0, 0, if alongX then 0 else 1)).Position - place(Vector3.zero).Position).Unit)
	local shape = Airport.Arch
	local step = link.width / 3
	for i = -1, 1 do
		local function at(along: number, y: number): Vector3
			return Vector3.new(link.x + (if alongX then i * step + along else 0), y, link.z + (if alongX then 0 else i * step + along))
		end
		local function size(long: number, tall: number, deep: number): Vector3
			return if alongX then Vector3.new(long, tall, deep) else Vector3.new(deep, tall, long)
		end
		local post = (step - shape.way) / 2
		for _, side in { -1, 1 } do
			block(home, "Post", size(post, shape.high - 1.6, shape.deep), at(side * (step - post) / 2, (shape.high - 1.6) / 2 - 0.1, 0), STEEL, { Transparency = if modelled then 1 else 0, CastShadow = not modelled })
		end
		block(home, "Top", size(step, 1.6, shape.deep), at(0, shape.high - 0.9), STEEL, { Transparency = if modelled then 1 else 0, CanCollide = false, CastShadow = not modelled })
		if modelled then
			ShopDress.Put(home, "MetalArch", place(at(0, -0.1)) * CFrame.Angles(0, if alongX then 0 else math.pi / 2, 0), Vector3.new(step / shape.wide, 1, 1), true)
		end
		for _, out in { -1, 1 } do
			local y = shape.high - 0.9
			local spot = at(0, y) + (if alongX then Vector3.new(0, 0, out) else Vector3.new(out, 0, 0)) * (shape.deep / 2 + 0.1)
			block(home, "ArchLamp", size(3, 0.7, 0.2), spot, Color3.fromHex("3A8C6E"), { Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, CastShadow = false })
		end
	end
	CollectionService:AddTag(home, "AirportArch")
	home.Parent = folder
	return home
end

return BaggageHall
