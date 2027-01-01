--!strict
-- The swimming pool's own building parts: floors with canals in them, the high hall with the deep basin and the pump room under its deck,
-- the slides through the ceiling, and what moves on the pieces of the plan. Rooms calls this, PoolActs runs the water, and clients draw
-- it, see PoolController. Until the models are there, plain blocks of the same sizes stand in. What people walk on is always the same blocks.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Art = require(ReplicatedStorage.Common.Art)
local BaggageHall = require(script.Parent.BaggageHall)
local OpenPieces = require(ReplicatedStorage.Run.OpenPieces) :: any
local Pool = require(ReplicatedStorage.Run.Pool)
local ShopDress = require(script.Parent.ShopDress)
local Smash = require(script.Parent.Parent.Smash)

local PoolHall = { Brass = Color3.fromHex("8A6A38") }

type Rect = Pool.Rect
type Slab = { rect: Rect, from: number, to: number } -- a piece of a wall, and from where to where it goes up

local TILE, DEEP, DARK, STEEL = Color3.fromHex("7FC7C0"), Color3.fromHex("4FA9A6"), Color3.fromHex("2C6F70"), Color3.fromHex("9AA0A2")
local WATER, MINT = Color3.fromHex("3E9C92"), Color3.fromHex("4FD6A0")
local ARCH = { wide = 13.333, back = 0.9, corner = 1.6 } -- one bay, from its origin to the wall, and how far it stays from a corner
local COLORS = { Color3.fromHex("E8B930"), Color3.fromHex("E07060"), Color3.fromHex("6FC0A4") } -- the three slides, each another one
PoolHall.Slab = 2 -- how thick a floor with water in it is, so that nobody sees under it
local LOOSE = { CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }
local UNSEEN = { Transparency = 1, CastShadow = false }

local function turnOf(dx: number, dz: number): CFrame -- a model's front looks along +Z, the map runs mirrored along X
	return CFrame.Angles(0, math.atan2(-dx, dz), 0)
end
PoolHall.turn = turnOf

-- Holes -----------------------------------------------------------------------------------------------------------

-- What is left of a rectangle without these others.
function PoolHall.without(rect: Rect, holes: { Rect }): { Rect }
	local left = { rect }
	for _, hole in holes do
		local next: { Rect } = {}
		for _, one in left do
			for _, piece in Smash.carve(one, hole) :: any do
				table.insert(next, piece)
			end
		end
		left = next
	end
	return left
end

-- The water that lies in the floor of the ground storey, as rectangles that may overlap.
function PoolHall.waters(net: Pool.Net): { Rect }
	local list: { Rect } = { net.basin }
	if net.spread then
		table.insert(list, net.spread)
	end
	for _, one in net.canals do
		table.insert(list, one)
	end
	return list
end

-- Where a slide goes through the floor of the storey it starts on (up) or through the ceiling under it.
function PoolHall.holes(net: Pool.Net, up: boolean): { Rect }
	local list: { Rect } = {}
	for _, slide in net.slides do
		local m, long = slide.mouth, if up then Pool.Slide.hole else Pool.Slide.hole + 2.5
		local wide = Pool.Slide.half * 2
		table.insert(list, { x = m.x + m.dx * long / 2, z = m.z + m.dz * long / 2 - (if up then 0 else 400), w = if m.dx ~= 0 then long else wide, d = if m.dz ~= 0 then long else wide })
	end
	return list
end

-- A piece of wall that a slide goes through, high over everybody's head, in the pieces that stay.
function PoolHall.around(net: Pool.Net, rect: Rect, from: number, to: number): { Slab }
	local alongX = rect.w >= rect.d
	local left: { Rect } = { { x = if alongX then rect.x else rect.z, z = (from + to) / 2, w = math.max(rect.w, rect.d), d = to - from } } -- along, and up
	for _, slide in net.slides do
		for _, one in slide.chutes do
			local box, low = Pool.cover(one)
			if low > Pool.Slide.high - 0.01 and math.abs(box.x - rect.x) < (box.w + rect.w) / 2 and math.abs(box.z - rect.z) < (box.d + rect.d) / 2 then
				local top = one.y + 5.5
				local hole = { x = if alongX then box.x else box.z, z = (low + top) / 2, w = if alongX then box.w else box.d, d = top - low }
				local next: { Rect } = {}
				for _, piece in left do
					table.move(PoolHall.without(piece, { hole }), 1, 9, #next + 1, next)
				end
				left = next
			end
		end
	end
	local list: { Slab } = {}
	for _, one in left do
		local piece = if alongX then { x = one.x, z = rect.z, w = one.w, d = rect.d } else { x = rect.x, z = one.x, w = rect.w, d = one.w }
		table.insert(list, { rect = piece, from = one.z - one.d / 2, to = one.z + one.d / 2 })
	end
	return list
end

-- The hall --------------------------------------------------------------------------------------------------------

-- The walls above the ordinary ones, a ceiling, and the lamps that hang from it.
-- High up, a row of arches runs round the hall, with a round lamp on every pillar. Nobody gets there, so it is only for the eye.
local function gallery(home: Instance, box: any, low: number, place: (Vector3) -> CFrame, glow: Color3)
	for _, face in { Vector3.new(0, 0, 1), Vector3.new(0, 0, -1), Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0) } do
		local long, far = (if face.X == 0 then box.w else box.d) - 2 * ARCH.corner, if face.X == 0 then box.d / 2 else box.w / 2
		local count = math.round(long / ARCH.wide)
		local wide = long / count
		local along = Vector3.new(math.abs(face.Z), 0, math.abs(face.X))
		for i = 1, count do
			local spot = Vector3.new(box.x, low, box.z) - face * (far - 0.5 - ARCH.back) + along * ((i - 0.5) * wide - long / 2)
			local from, to = place(spot), place(spot - face)
			for _, part in ShopDress.Parts(home, "PoolArch", CFrame.lookAt(from.Position, to.Position), Vector3.new(wide / ARCH.wide, 1, 1)) do
				part.CastShadow = false
				if part:GetAttribute("Surface") == "Glow_warm" then
					part.Color = glow
					local light = Instance.new("PointLight")
					light.Range, light.Brightness, light.Color, light.Shadows, light.Parent = 20, 0.8, glow, false, part
					part:SetAttribute("State", "On")
					CollectionService:AddTag(part, "ShopLamp")
				end
			end
		end
	end
end

function PoolHall.Build(home: Instance, box: any, low: number, tools: any, colors: { edge: Color3, trim: Color3, glow: Color3, ceiling: Color3 }): any
	local block, paper, tall = tools.block, tools.paper, Pool.Hall.tall
	local middle = Vector3.new(box.x, 0, box.z)
	for _, face in { Vector3.new(0, 0, 1), Vector3.new(0, 0, -1), Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0) } do
		local long, far = if face.X == 0 then box.w else box.d, if face.X == 0 then box.d / 2 else box.w / 2
		local side = Vector3.new(math.abs(face.Z), 0, math.abs(face.X))
		local thick = Vector3.new(math.abs(face.X), 0, math.abs(face.Z))
		local out = middle - face * far
		local wall = block(home, "Wall", side * long + thick + Vector3.yAxis * (tall - low), out + Vector3.yAxis * ((tall + low) / 2 - 0.1), colors.edge, { CastShadow = false })
		paper(wall, side.X > 0.5, tall - low)
		block(home, "Ledge", side * long + Vector3.yAxis * 0.9 + thick * 2.2, out + face * 1.1 + Vector3.yAxis * (low - 0.5), colors.trim, { CastShadow = false })
	end
	for _, x in { -46, -16, 16, 46 } do
		for _, z in { -29, 29 } do
			local at = Vector3.new(box.x + x, 21, box.z + z)
			local lamp = block(home, "Lamp", Vector3.one * 2.8, at, colors.glow, { Shape = Enum.PartType.Ball, Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, CastShadow = false })
			BaggageHall.Shade(home, at + Vector3.yAxis * 0.9, tall - 0.1, block, PoolHall.Brass)
			local light = Instance.new("SurfaceLight")
			light.Face, light.Angle, light.Range, light.Brightness, light.Color, light.Shadows, light.Parent = Enum.NormalId.Bottom, 130, 44, 1.8, colors.glow, false, lamp
			lamp:SetAttribute("State", "On")
			CollectionService:AddTag(lamp, "ShopLamp")
		end
	end
	if ShopDress.Has("PoolArch") then
		gallery(home, box, low, tools.place, colors.glow)
	end
	local ceiling = block(home, "Ceiling", Vector3.new(box.w, 1, box.d), Vector3.new(box.x, tall + 0.4, box.z), colors.ceiling, { CastShadow = false })
	return { bays = {}, ceiling = ceiling, loot = {}, box = box }
end

-- Water in the basin, real water that one swims in. from, to: heights over the deck. Nothing: it is let out.
function PoolHall.fill(place: (Vector3) -> CFrame, basin: Rect, from: number, to: number, water: boolean)
	local ground = workspace:FindFirstChildOfClass("Terrain") :: Terrain?
	if ground and to - from > 0.01 then
		ground:FillBlock(place(Vector3.new(basin.x, (from + to) / 2, basin.z)), Vector3.new(basin.w, to - from, basin.d), if water then Enum.Material.Water else Enum.Material.Air)
	end
end

export type Water = {
	home: Folder, door: BasePart, plates: { BasePart }, ducks: Folder, steam: BasePart?, chairs: { CFrame }, top: Folder?,
	level: number, set: (number) -> (), height: (number, number) -> number, deck: (number, number, number) -> number?,
}

-- Everything that holds water: canals, basin and pump room, the slides, and the duck. homes: the folders of the pieces of the plan.
function PoolHall.Water(folder: Instance, plan: any, homes: { Folder }, tools: any, colors: { edge: Color3, trim: Color3, glow: Color3 }): Water
	local place, block, ground = tools.place, tools.block, tools.ground
	local net: Pool.Net = plan.pool
	local home = Instance.new("Folder")
	home.Name, home.Parent = "Pool", folder
	local tiles = { Material = Enum.Material.CeramicTiles }
	local basin, depth, canal = net.basin, Pool.Basin.deep, Pool.Canal.deep
	local x1, x2, z1, z2 = basin.x - basin.w / 2, basin.x + basin.w / 2, basin.z - basin.d / 2, basin.z + basin.d / 2
	local plates: { BasePart } = {}

	-- Canals: a bed, and a plate of water over it. Where two of them cross, only one of them has the piece.
	local done: { Rect } = { basin }
	local beds: { Rect } = net.canals :: any
	if net.spread then
		beds = table.clone(beds)
		table.insert(beds, 1, net.spread)
	end
	for _, one in beds do
		for _, rect in PoolHall.without(one, done) do
			block(home, "Floor", Vector3.new(rect.w, 1, rect.d), Vector3.new(rect.x, -canal - 0.6, rect.z), TILE, tiles)
			local plate = block(home, "Water", Vector3.new(rect.w, 0.2, rect.d), Vector3.new(rect.x, -Pool.Top - 0.2, rect.z), WATER, { Transparency = 0.45, Reflectance = 0.08, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
			table.insert(plates, plate)
			CollectionService:AddTag(plate, "PoolWater") -- clients let it sink and rise, and give it its waves
		end
		table.insert(done, one)
	end

	-- The basin: knee-deep in front, a slope, and deep behind it.
	local shelf, run = Pool.Basin.shelf, depth - canal
	block(home, "Floor", Vector3.new(basin.w, 1, shelf), Vector3.new(basin.x, -canal - 0.6, z1 + shelf / 2), TILE, tiles)
	local slope = block(home, "Floor", Vector3.new(basin.w, 1, run * math.sqrt(2) + 0.8), Vector3.new(basin.x, -canal - 0.1 - run / 2, z1 + shelf + run / 2), TILE, tiles)
	slope.CFrame *= CFrame.Angles(math.pi / 4, 0, 0) * CFrame.new(0, -0.5, 0)
	block(home, "Floor", Vector3.new(basin.w, 1, basin.d - shelf - run + 1), Vector3.new(basin.x, -depth - 0.6, (z1 + shelf + run + z2 - 1) / 2), DEEP, tiles)
	local under = -PoolHall.Slab - 0.1 -- the floors around it reach down to here
	local function side(x: number, z: number, w: number, d: number, from: number, to: number, color: Color3?)
		block(home, "Side", Vector3.new(w, to - from, d), Vector3.new(x, (from + to) / 2, z), color or TILE, tiles)
	end
	side(x1 - 0.5, basin.z, 1, basin.d + 2, -depth - 1, under)
	side(x2 + 0.5, basin.z, 1, basin.d + 2, -depth - 1, under)
	side(basin.x, z1 - 0.5, basin.w, 1, -canal - 1.5, under)
	local way, high = 8, 9 -- the opening to the pump room
	side((x1 + basin.x - way / 2) / 2, z2 + 0.5, basin.w / 2 - way / 2, 1, -depth - 1, under)
	side((x2 + basin.x + way / 2) / 2, z2 + 0.5, basin.w / 2 - way / 2, 1, -depth - 1, under)
	side(basin.x, z2 + 0.5, way, 1, -depth + high, under)
	for _, one in { { basin.x, z1 - 0.6, basin.w + 2.4, 1.2 }, { basin.x, z2 + 0.6, basin.w + 2.4, 1.2 }, { x1 - 0.6, basin.z, 1.2, basin.d }, { x2 + 0.6, basin.z, 1.2, basin.d } } do
		for _, rect in PoolHall.without({ x = one[1], z = one[2], w = one[3], d = one[4] }, net.canals :: any) do -- a row of dark tiles, so that everybody sees the edge
			block(home, "Edge", Vector3.new(rect.w, 0.1, rect.d), Vector3.new(rect.x, -0.07, rect.z), DARK, { CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.CeramicTiles })
		end
	end
	for _, one in { { x1 + 0.1, 8, -1 }, { x1 + 0.1, 20, -1 }, { x2 - 0.1, 8, 1 }, { x2 - 0.1, 20, 1 } } do -- lamps under water
		local lamp = block(home, "Lamp", Vector3.new(0.3, 1.8, 1.8), Vector3.new(one[1], -6, basin.z + one[2]), Color3.fromHex("C9FFF2"), { Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
		local light = Instance.new("PointLight")
		light.Range, light.Brightness, light.Color, light.Shadows, light.Parent = 34, 1, Color3.fromHex("BCEFD8"), false, lamp
	end

	-- The pump room, and its door. It sinks into the floor.
	local pump = net.pump
	local px, pz, ph = pump.x, pump.z, Pool.Pump.high
	block(home, "Floor", Vector3.new(pump.w, 1, pump.d + 1), Vector3.new(px, -depth - 0.6, pz - 0.5), STEEL, { Material = Enum.Material.DiamondPlate })
	block(home, "Roof", Vector3.new(pump.w + 2, 1, pump.d + 1), Vector3.new(px, -depth + ph + 0.4, pz + 0.5), colors.edge)
	for _, one in { { px - pump.w / 2 - 0.5, pz, 1, pump.d + 1 }, { px + pump.w / 2 + 0.5, pz, 1, pump.d + 1 }, { px, pz + pump.d / 2 + 0.5, pump.w + 2, 1 } } do
		side(one[1], one[2], one[3], one[4], -depth - 1, -depth + ph, colors.edge)
	end
	for _, one in { { -8.5, 3.2 }, { 8.5, 3.2 } } do -- two kettles, and the pipe between them
		local tank = block(home, "Tank", Vector3.new(6, 5, 5), Vector3.new(px + one[1], -depth + 2.9, pz + pump.d / 2 - one[2]), colors.trim, { Shape = Enum.PartType.Cylinder, Material = Enum.Material.Metal })
		tank.CFrame *= CFrame.Angles(0, 0, math.pi / 2)
	end
	block(home, "Pipe", Vector3.new(14, 1.2, 1.2), Vector3.new(px, -depth + 5.4, pz + pump.d / 2 - 3.2), STEEL, { Shape = Enum.PartType.Cylinder, Material = Enum.Material.Metal, CanCollide = false })
	local bulb = block(home, "Lamp", Vector3.new(1.4, 0.6, 1.4), Vector3.new(px, -depth + ph - 0.5, pz), colors.glow, { Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, CastShadow = false })
	local shine = Instance.new("PointLight")
	shine.Range, shine.Brightness, shine.Color, shine.Shadows, shine.Parent = 24, 1.2, colors.glow, false, bulb
	local door = block(home, "PumpDoor", Vector3.new(way, high, 0.8), Vector3.new(net.door.x, -depth + high / 2 - 0.1, net.door.z + 0.5), colors.trim, { Material = Enum.Material.Metal })
	door:SetAttribute("Lift", -high - 0.2) -- down into the floor: over it the deck is too thin to hide it
	CollectionService:AddTag(door, "PoolDoor")
	block(home, "DoorLamp", Vector3.new(1.4, 0.6, 0.3), Vector3.new(net.door.x, -depth + high + 1, net.door.z - 0.1), MINT, { Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, CastShadow = false })

	-- The plug with its chain.
	local plugAt = place(Vector3.new(net.plug.x, -depth - 0.1, net.plug.z))
	local plug = block(home, "BathPlug", Vector3.new(2, 9, 9), Vector3.new(net.plug.x, -depth + 0.9, net.plug.z), Color3.fromHex("3A3634"), if ShopDress.Has("BathPlug") then UNSEEN else { Shape = Enum.PartType.Cylinder })
	plug.Shape = Enum.PartType.Cylinder
	plug.CFrame *= CFrame.Angles(0, 0, math.pi / 2)
	ShopDress.Put(home, "BathPlug", plugAt, nil, true)
	local chain = Instance.new("Folder")
	chain.Name = "PoolChain"
	if ShopDress.Has("PlugChain") then
		ShopDress.Put(chain, "PlugChain", plugAt * CFrame.new(0, 2, 0), nil, true)
	else
		block(chain, "Chain", Vector3.new(0.6, 0.6, 7), Vector3.new(net.plug.x, -depth + 2.2, net.plug.z + 3.5), Color3.fromHex("9A7B45"), LOOSE)
	end
	chain:SetAttribute("At", plugAt * CFrame.new(0, 2, 0))
	chain.Parent = home
	CollectionService:AddTag(chain, "PoolChain")

	-- Ladders out of the deep: what one sees, and a truss to climb on.
	for _, one in net.ladders do
		local at = place(Vector3.new(one.x + one.dx * 1.1, 0, one.z + one.dz * 1.1)) * turnOf(one.dx, one.dz)
		local truss = Instance.new("TrussPart")
		truss.Name, truss.Size, truss.Anchored, truss.CFrame = "Ladder", Vector3.new(2, 16, 2), true, at * CFrame.new(0, -6, 0)
		truss.Transparency, truss.CastShadow, truss.Parent = if ShopDress.Has("PoolLadder") then 1 else 0, false, home
		ShopDress.Put(home, "PoolLadder", at * CFrame.new(0, -depth, -0.4), Vector3.new(1, 2, 1), true)
	end

	-- The slides. The way down lies 1 over the foot of a piece, between two sides.
	for index, slide in net.slides do
		local lane = Instance.new("Folder")
		lane.Name, lane.Parent = "Slide", home
		lane:SetAttribute("Slide", index)
		local color = COLORS[slide.color] or COLORS[1]
		local function put(name: string, at: CFrame, scale: Vector3)
			local ready = ShopDress.Has(name)
			for i, solid in OpenPieces[name].solids do
				local part = block(lane, name, Vector3.new(solid[4], solid[5], solid[6]) * scale, Vector3.zero, color, { Transparency = if ready then 1 else 0, CastShadow = not ready })
				part.CFrame = at * CFrame.new(Vector3.new(solid[1], solid[2], solid[3]) * scale)
			end
			for _, part in if ready then ShopDress.Parts(lane, name, at, scale) else {} do
				if part:GetAttribute("Surface") == "Slide" then -- the one surface that takes the colour
					(part :: MeshPart).TextureID = Art.of(`Pool{name}{slide.color}.png`)
				end
			end
		end
		for _, one in slide.chutes do
			if one.kind == "Straight" then
				local middle = place(Vector3.new(one.x + one.dx * one.flat / 2, one.y - one.drop / 2, one.z + one.dz * one.flat / 2))
				put("SlideStraight", middle * turnOf(one.dx, one.dz) * CFrame.Angles(math.asin(one.drop / one.long), 0, 0) * CFrame.new(0, -1, 0), Vector3.new(1, 1, one.long / Pool.Piece))
			else
				local nx, nz = -one.dz, one.dx
				put("SlideCurve", place(Vector3.new(one.x + one.dx * 8 + nx * 4.5, one.y - one.drop - 1, one.z + one.dz * 8 + nz * 4.5)) * turnOf(nx, nz), Vector3.one)
			end
			local _, low = Pool.cover(one)
			if low < Pool.Slide.high and one.y > 5 then -- a post where nobody can walk anyway
				local at = place(Vector3.new(one.x, -0.1, one.z))
				if ShopDress.Has("SlidePost") then
					ShopDress.Put(lane, "SlidePost", at, Vector3.new(1, (one.y - 1) / 12, 1), true)
				else
					block(lane, "SlidePost", Vector3.new(1.4, one.y - 1, 1.4), Vector3.new(one.x, (one.y - 1) / 2 - 0.1, one.z), STEEL, LOOSE)
				end
			end
		end
		-- Upstairs: a rail on both sides of the hole, and an arrow in front of it.
		local m, hole = slide.mouth, Pool.Slide.hole
		local ax, az = math.abs(m.dx), math.abs(m.dz)
		for _, off in { -3.65, 3.65 } do
			block(lane, "Rail", Vector3.new(ax * hole + az * 0.3, 3.6, az * hole + ax * 0.3), Vector3.new(m.x + m.dx * hole / 2 + az * off, 1.7, m.z + m.dz * hole / 2 + ax * off), color, { CastShadow = false })
		end
		block(lane, "Rail", Vector3.new(ax * 0.5 + az * 7.6, 3.6, az * 0.5 + ax * 7.6), Vector3.new(m.x + m.dx * (hole + 0.25), 1.7, m.z + m.dz * (hole + 0.25)), color, { CastShadow = false })
		local mat = block(lane, "Mouth", Vector3.new(4, 0.12, 6), Vector3.new(m.x - m.dx * 2.4, -0.05, m.z - m.dz * 2.4), color:Lerp(Color3.new(0, 0, 0), 0.12), { Material = Enum.Material.Rubber, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
		mat.CFrame *= turnOf(m.dx, m.dz) * CFrame.Angles(0, math.pi / 2, 0) -- writing on top reads towards its side
		tools.sign(mat, Enum.NormalId.Top, "▲  SLIDE  ▲", Color3.fromHex("F4E9D0"))
	end

	-- What moves on the pieces of the plan, each in a folder that clients turn, swing or open.
	local stand: { [string]: { CFrame } } = {}
	local top = nil :: Folder?
	local topAt: { [string]: number }? = nil
	local function moving(on: Instance, tag: string, name: string, at: CFrame, size: Vector3, color: Color3): Folder
		local item = Instance.new("Folder")
		item.Name = tag
		item:SetAttribute("At", at)
		if ShopDress.Has(name) then
			ShopDress.Put(item, name, at, nil, true)
		else
			local part = block(item, name, size, Vector3.zero, color, LOOSE)
			part.CFrame = at * CFrame.new(if tag == "PoolLeaf" then Vector3.new(size.X / 2, size.Y / 2, 0) elseif tag == "PoolBell" then Vector3.new(0, -size.Y / 2, 0) else Vector3.zero)
		end
		item.Parent = on
		CollectionService:AddTag(item, tag)
		return item
	end
	for i, thing in plan.things do
		local at = place(Vector3.new(thing.x, -0.1, thing.z)) * CFrame.Angles(0, thing.turn or 0, 0)
		stand[thing.kind] = stand[thing.kind] or {}
		table.insert(stand[thing.kind], at)
		if thing.kind == "WaveMachine" then
			moving(homes[i], "PoolWheel", "WaveWheel", at * CFrame.new(8.9, 6.4, 0), Vector3.new(1.6, 9, 9), Color3.fromHex("C4504A"))
			moving(homes[i], "PoolBell", "WaveBell", at * CFrame.new(-7.6, 12.6, 1.8), Vector3.new(2.4, 3.4, 2.4), Color3.fromHex("C4504A"))
		elseif thing.kind == "PoolLockers" then
			moving(homes[i], "PoolLeaf", "LockerLeaf", at * CFrame.new(2.5, 0.7, 1.5), Vector3.new(2.3, 7.6, 0.4), Color3.fromHex("E07060"))
		elseif thing.kind == "SaunaHut" then
			for _, solid in if ShopDress.Has("SaunaStove") then { OpenPieces.SaunaStove.solids[1] } else OpenPieces.SaunaStove.solids do
				local part = block(homes[i], "SaunaStove", Vector3.new(solid[4], solid[5], solid[6]), Vector3.zero, Color3.fromHex("5E4A42"), if ShopDress.Has("SaunaStove") then UNSEEN else nil)
				part.CFrame = at * CFrame.new(-5.6, 0, 4.4) * CFrame.new(solid[1], solid[2], solid[3])
			end
			ShopDress.Put(homes[i], "SaunaStove", at * CFrame.new(-5.6, 0, 4.4))
			local glow = block(homes[i], "Coals", Vector3.new(2.4, 0.3, 2.4), Vector3.zero, Color3.fromHex("FF8A3C"), { Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
			glow.CFrame = at * CFrame.new(-6.2, 4.1, 4.4)
			local light = Instance.new("PointLight")
			light.Range, light.Brightness, light.Color, light.Shadows, light.Parent = 16, 1, Color3.fromHex("FFA860"), false, glow
		elseif thing.kind == "DivingTower" then -- the highest board is a piece of its own, and the only one that comes off
			local item = Instance.new("Folder")
			item.Name, item.Parent = "Thing", folder
			local head = at * CFrame.new(0, 36, 0)
			for _, solid in OpenPieces.TowerTop.solids do
				local part = block(item, "TowerTop", Vector3.new(solid[4], solid[5], solid[6]), Vector3.zero, Color3.fromHex("8FB8A0"), if ShopDress.Has("TowerTop") then UNSEEN else nil)
				part.CFrame = head * CFrame.new(solid[1], solid[2], solid[3])
			end
			ShopDress.Put(item, "TowerTop", head)
			top = item
			topAt = { x = thing.x, z = thing.z, turn = thing.turn or 0 } :: any
		end
	end

	-- The duck. Nobody bumps into it, and clients let it swim.
	local ducks = Instance.new("Folder")
	ducks.Name = "PoolDuck"
	local dx, dz, fx, fz = Pool.duck(net, 0)
	local float = place(Vector3.new(dx, -Pool.Top - 0.6, dz)) * turnOf(fx, fz)
	ducks:SetAttribute("At", float)
	if ShopDress.Has("RubberDuck") then
		ShopDress.Put(ducks, "RubberDuck", float)
	else
		for _, one in { { 0, 3, -1, 12, 6, 13 }, { 0, 9, 3.4, 7, 7, 7 }, { 0, 8.4, 7.6, 3.4, 1.4, 2.6 } } do
			local part = block(ducks, "RubberDuck", Vector3.new(one[4], one[5], one[6]), Vector3.zero, if one[6] < 3 then Color3.fromHex("E8703A") else Color3.fromHex("F2C02E"), LOOSE)
			part.CFrame = float * CFrame.new(one[1], one[2], one[3])
		end
	end
	ducks.Parent = home
	CollectionService:AddTag(ducks, "PoolDuck")

	local water: Water
	water = {
		home = home, door = door, plates = plates, ducks = ducks, chairs = stand.LifeguardChair or {}, top = top, level = 1,
		set = function(level: number) -- the real water goes along. What is a plate sinks on every screen by itself.
			local from, to = Pool.surface(water.level), Pool.surface(level)
			water.level = level
			if to < from then
				PoolHall.fill(place, basin, to, from + 1, false)
			elseif to > from then
				PoolHall.fill(place, basin, -depth - 0.1, to, true)
			end
		end,
		-- How much higher than the deck the ground is. Where there is enough water, things and swimmers are near its surface.
		height = function(x: number, z: number): number
			local deep = Pool.depth(net, x, z)
			if deep <= Pool.Swim then
				return -deep
			end
			return math.max(-deep, Pool.surface(water.level) - 2.5)
		end,
		-- The floors over and under that one: the tower with its boards, and the pump room.
		deck = function(x: number, z: number, y: number): number?
			if z > 390 then
				return nil
			elseif y < -depth / 2 and Pool.within(pump, x, z, 0.5) then
				return -depth
			elseif y < -Pool.Swim and Pool.within(basin, x, z, 0) then -- somebody who dives or stands at the bottom
				return -Pool.depth(net, x, z)
			end
			local t = topAt
			if t and y > 1 and math.abs(x - t.x) < 16 and math.abs(z - t.z) < 16 then
				local rx, rz = -(x - t.x), z - t.z -- the map runs mirrored along X
				local cos, sin = math.cos(t.turn), math.sin(t.turn)
				local lx, lz = rx * cos - rz * sin, rx * sin + rz * cos
				local found = Pool.top(OpenPieces.DivingTower.solids, lx, y, lz)
				local head = if top and not top:GetAttribute("Broken") then Pool.top(OpenPieces.TowerTop.solids, lx, y - 36, lz) else nil
				if head and (not found or head + 36 > found) then
					found = head + 36
				end
				return if found and found > 1 then found else nil
			end
			return nil
		end,
	}
	PoolHall.fill(place, basin, -depth - 0.1, Pool.surface(1), true)
	folder.Destroying:Once(function()
		PoolHall.fill(place, { x = basin.x, z = basin.z, w = basin.w + 8, d = basin.d + 8 }, -depth - 4, 4, false)
	end)
	return water
end

return PoolHall
