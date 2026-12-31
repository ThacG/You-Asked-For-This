--!strict
-- Turns a Shop Layout plan into a building: floors, walls, light, signs and what you bump into. ShopDress adds the models.
-- See docs/plans/SUPERMARKET_SLICE.md. For Studio only until the playtest passes.
local CollectionService = game:GetService("CollectionService")

local Layout = require(script.Parent.Parent.Shop.Layout)
local Secrets = require(script.Parent.Parent.Backrooms.Secrets)
local ShopDress = require(script.Parent.ShopDress)

local BigShop = {}

local HIGH = 16 -- walls
local ROOF = 23 -- the ceiling hangs above them, so light and shadow spill from room to room
local OPEN = { Wide = 12, Door = 8.5 } -- how high a person or a dinosaur can pass
local INK, PAPER = Color3.fromHex("202A3A"), Color3.fromHex("F6F1E4")
local WALLS = Color3.fromHex("7C8796")
local WOOD, STEEL, DARK = Color3.fromHex("B98A5A"), Color3.fromHex("8A93A0"), Color3.fromHex("3C4257")
local MINT = Color3.fromHex("4FD6A0")
local FONT = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold)

-- The colour of the light tells you where you are.
local WHITE = Color3.fromHex("DDEBFF")
local GLOW = { Freezers = Color3.fromHex("8FD8FF"), WalkIn = Color3.fromHex("8FD8FF"), Bakery = Color3.fromHex("FFB45E"), Butcher = Color3.fromHex("FFA79C"), Produce = Color3.fromHex("DDF6B8"), Warehouse = Color3.fromHex("FFD59A"), Dock = Color3.fromHex("FFD59A") } :: { [string]: Color3 }

-- Floors keep a hint of the department colour, but stay dark enough for the lamps to shape the room.
local WET = Color3.fromHex("10131A")
local function floor(color: string): Color3
	return Color3.fromHex(color):Lerp(Color3.fromHex("7C8696"), 0.72)
end

local function sign(on: BasePart, face: Enum.NormalId, words: string, color: Color3, far: number)
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Face, gui.PixelsPerStud, gui.SizingMode = "Sign", face, 20, Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.LightInfluence, gui.MaxDistance, gui.Brightness = 0, far, 1
	local label = Instance.new("TextLabel")
	label.Size, label.Position, label.BackgroundTransparency = UDim2.fromScale(0.92, 0.8), UDim2.fromScale(0.04, 0.1), 1
	label.Text, label.TextColor3, label.TextScaled, label.FontFace = words, color, true, FONT
	label.Parent, gui.Parent = gui, on
end

-- The solid core of every piece of furniture. The models around it cannot be touched, so this is what you bump into.
local CORES = {
	Shelf = DARK, Freezer = PAPER, Crate = WOOD, Till = Color3.fromHex("6B7A90"), Counter = WOOD, Oven = STEEL, Fridge = PAPER, Rack = Color3.fromHex("2F6FB5"),
	Pallet = WOOD, Locker = Color3.fromHex("5E8FA8"), Desk = WOOD, Trolleys = STEEL, Basket = Color3.fromHex("E5484D"), Display = Color3.fromHex("FFC95C"),
} :: { [string]: Color3 }

-- Painted surfaces from vfx/ShopSurfaces, one picture for so many studs. Where a floor is wet the picture is see-through.
local Art = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Art"))
local WIDE = { Tile = 16, Concrete = 24, Check = 16, Panel = 16, Roof = 24 } :: { [string]: number }
local FLOORS = { Warehouse = "Concrete", Dock = "Concrete", Corridor = "Concrete", Electrical = "Concrete", Security = "Concrete", Manager = "Concrete", Bakery = "Check", Butcher = "Check", Toilets = "Check", Break = "Check", WalkIn = "Check" } :: { [string]: string }

local function cover(on: BasePart, surface: string, color: Color3, faces: { Enum.NormalId })
	for _, face in faces do
		local art = Instance.new("Texture")
		art.Name, art.Texture, art.Face, art.Color3 = surface, Art.of(`ShopSurface{surface}.png`), face, color
		art.StudsPerTileU, art.StudsPerTileV, art.Parent = WIDE[surface], WIDE[surface], on
	end
end

-- One wall per department: steel, a painted band with its goods, tiles. Until those pictures are uploaded the live game keeps the bare steel.
local PAINTED = { Entrance = "Front", Checkouts = "Front", Aisles = "Front", Produce = "Produce", Freezers = "Cold", WalkIn = "Cold", Bakery = "Bakery", Butcher = "Meat", Warehouse = "Store", Dock = "Store" } :: { [string]: string }
local function paint(on: BasePart, room: Layout.Room?, face: Enum.NormalId)
	local file = room and `PlaceSurfaceShop{PAINTED[room.kind] or "Staff"}.png`
	if not file or not Art.known(file) then
		cover(on, "Panel", WALLS, { face })
		return
	end
	local art = Instance.new("Texture")
	art.Name, art.Texture, art.Face, art.StudsPerTileU, art.StudsPerTileV, art.Parent = "Paint", Art.of(file), face, 16, HIGH, on
end

local function title(room: Layout.Room): string -- a find brings its own name. The map on the wall does not know about it.
	return (room :: any).name or Layout.Kinds[room.kind].name
end

-- For every room the doorway that leads back towards the capsule.
local function wayOut(plan: Layout.Plan): { [number]: any }
	local exits: { [number]: any }, queue = {}, {}
	for _, room in plan.rooms do
		if room.kind == "Entrance" then
			table.insert(queue, room.id)
		end
	end
	local done: { [number]: boolean } = {}
	for _, id in queue do
		done[id] = true
	end
	while #queue > 0 do
		local id = table.remove(queue, 1) :: number
		for _, link in plan.links do
			local other = if link.a == id then link.b elseif link.b == id then link.a else nil
			if other and not done[other] then
				done[other], exits[other] = true, link
				table.insert(queue, other)
			end
		end
	end
	return exits
end

-- The plan of this shop on the wall opposite the capsule. Up is away from the capsule.
local function mapBoard(board: BasePart, plan: Layout.Plan)
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Face, gui.PixelsPerStud, gui.SizingMode, gui.LightInfluence, gui.MaxDistance = "Map", Enum.NormalId.Front, 40, Enum.SurfaceGuiSizingMode.PixelsPerStud, 0.1, 120
	local field = Instance.new("Frame")
	field.Size, field.Position, field.BackgroundTransparency = UDim2.fromScale(0.94, 0.94), UDim2.fromScale(0.03, 0.03), 1
	field.Parent = gui
	-- Only the squares this shop uses, centred, so the words stay readable.
	local left, right, top = Layout.Grid, 1, 1
	for _, room in plan.rooms do
		left, right, top = math.min(left, room.c), math.max(right, room.c + room.w), math.max(top, room.r + room.h)
	end
	local n = math.max(right - left, top - 1 + 0.6)
	local shift = (n - (right - left)) / 2 - left
	local function square(c: number, r: number, w: number, h: number, words: string, color: Color3, ink: Color3)
		local item = Instance.new("TextLabel")
		item.Position, item.Size = UDim2.new((c + shift) / n, 2, 1 - (r - 0.4 + h) / n, 2), UDim2.new(w / n, -4, h / n, -4)
		item.BackgroundColor3, item.BorderSizePixel, item.TextColor3 = color, 0, ink
		item.Text, item.TextScaled, item.TextWrapped, item.FontFace = words, true, true, FONT
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize, limit.Parent = 40, item
		item.Parent = field
	end
	for _, room in plan.rooms do
		local kind = Layout.Kinds[room.kind]
		square(room.c, room.r, room.w, room.h, kind.name, Color3.fromHex(kind.color), INK)
	end
	square(4.2, 0.4, 2.6, 0.6, "YOU ARE HERE", MINT, INK)
	gui.Parent = board
end

-- lamps: share of the usual lamps that still work. sealed: nobody may jump over the walls. slick: freshly mopped.
export type Options = { lamps: number?, sealed: boolean?, slick: boolean?, finds: { string }? }

function BigShop.Build(threshold: CFrame, seed: number, options: Options?): any
	local want: Options = options or {}
	local working = want.lamps or 1
	local plan: Layout.Plan = Secrets.add(Layout.plan(seed), Layout, want.finds, seed)
	local dressed = ShopDress.Load()
	local folder = Instance.new("Folder")
	folder.Name = "ContractMap"
	folder:SetAttribute("Seed", plan.seed)
	local function place(at: Vector3): CFrame
		return threshold * CFrame.new(-at.X, at.Y, at.Z)
	end
	-- One folder per room keeps the top level short, because clients look through it every frame.
	local function group(name: string): Folder
		local item = Instance.new("Folder")
		item.Name, item.Parent = name, folder
		return item
	end
	local function block(parent: Instance, name: string, size: Vector3, at: Vector3, color: Color3, props: { [string]: any }?): Part
		local part = Instance.new("Part")
		part.Name, part.Size, part.CFrame, part.Color = name, size, place(at), color
		part.Anchored, part.Material = true, Enum.Material.SmoothPlastic
		for key, value in props or {} :: { [string]: any } do
			(part :: any)[key] = value
		end
		part.Parent = parent
		return part
	end

	local shell = group("Shell")
	local places: { Folder } = {}
	for _, room in plan.rooms do
		local kind, box = Layout.Kinds[room.kind], room.box
		local home = group(room.kind)
		places[room.id] = home
		cover(block(home, "Floor", Vector3.new(box.w, 1, box.d), Vector3.new(box.x, -0.6, box.z), WET), FLOORS[room.kind] or "Tile", floor(kind.color), { Enum.NormalId.Top })
		if room.wide and room.kind ~= "Entrance" then -- a hanging sign, readable from both sides
			local board = block(home, "Sign", Vector3.new(16, 3, 0.5), Vector3.new(box.x, 13, box.z), INK, { CanCollide = false, CastShadow = false })
			sign(board, Enum.NormalId.Front, title(room), PAPER, 170)
			sign(board, Enum.NormalId.Back, title(room), PAPER, 170)
		end
	end
	local niche = Layout.Niche
	cover(block(shell, "Floor", Vector3.new(niche.w, 1, niche.d), Vector3.new(0, -0.6, -niche.d / 2), WET), "Tile", floor(Layout.Kinds.Entrance.color), { Enum.NormalId.Top })
	folder:SetAttribute("Dark", true) -- clients turn the day into night, see MoodController
	local roof = block(shell, "Roof", Vector3.new(Layout.Half * 2 + 2, 1, Layout.Half * 2 + 2), Vector3.new(0, ROOF + 0.5, Layout.Half), Color3.fromHex("23272F"))
	cover(roof, "Roof", Color3.fromHex("4A5260"), { Enum.NormalId.Bottom })
	block(shell, "Lid", Vector3.new(Layout.Half * 2 + 2, 1, niche.d + 2), Vector3.new(0, 40, -niche.d / 2), WALLS, { Transparency = 1, CanQuery = false, CastShadow = false })
	-- Lamps on wires, one for every 40 studs. Some still work.
	local lit = Random.new(seed + 11)
	for _, room in plan.rooms do
		local color = GLOW[room.kind] or WHITE
		for column = 0, room.w - 1 do
			for row = 0, room.h - 1 do
				local x, z = room.box.x - room.box.w / 2 + (column + 0.5) * Layout.Cell, room.box.z - room.box.d / 2 + (row + 0.5) * Layout.Cell
				local roll = lit:NextNumber()
				local state = if room.kind == "Entrance" then "Exit" elseif roll < 0.5 * working or (room.kind == "Checkouts" and column == 1) then "On" elseif roll < 0.68 * working then "Flicker" else "Dead"
				local lamp = block(places[room.id], "Lamp", Vector3.new(9, 0.5, 2.2), Vector3.new(x, 18.6, z), color, { Material = Enum.Material.Neon, CanCollide = false, CastShadow = false })
				local light = Instance.new("SurfaceLight")
				light.Face, light.Range, light.Angle, light.Brightness, light.Color, light.Shadows = Enum.NormalId.Bottom, 42, 160, if state == "Exit" then 1 else 1.5, lamp.Color, false
				light.Parent = lamp
				lamp:SetAttribute("State", state)
				CollectionService:AddTag(lamp, "ShopLamp")
				if dressed then
					ShopDress.Put(places[room.id], "LampCase", place(Vector3.new(x, 18.6, z)), nil, true)
				end
			end
		end
	end
	-- Mint over a doorway means this way out.
	local exits = wayOut(plan)
	for id, link in exits do
		local room = plan.rooms[id]
		local alongX = link.along == "X"
		local toRoom = if alongX then Vector3.new(0, 0, math.sign(room.box.z - link.z)) else Vector3.new(math.sign(room.box.x - link.x), 0, 0)
		local high, wide = if link.kind == "Door" then 11.6 else 16.6, if link.kind == "Wide" then 10.4 else 4.4
		local plate = block(places[id], "Exit", if alongX then Vector3.new(wide, 1.5, 0.3) else Vector3.new(0.3, 1.5, wide), Vector3.new(link.x, high, link.z) + toRoom * 1.2, INK, { Transparency = if dressed then 1 else 0, CanCollide = false, CanQuery = false, CastShadow = false })
		local glow = Instance.new("PointLight")
		glow.Range, glow.Brightness, glow.Color, glow.Shadows, glow.Parent = 22, 0.8, MINT, false, plate
		if link.kind == "Wide" or not dressed then
			for _, face in if alongX then { Enum.NormalId.Front, Enum.NormalId.Back } else { Enum.NormalId.Left, Enum.NormalId.Right } do
				sign(plate, face, "WAY OUT", MINT, 150)
			end
		end
	end
	if not dressed then -- mint means the way out. It stands high above every wall, but the modelled shop has a roof over it.
		block(shell, "Beacon", Vector3.new(3, 240, 3), Vector3.new(0, 140, -niche.d / 2), MINT, { Material = Enum.Material.Neon, Transparency = 0.35, CanCollide = false, CanQuery = false, CastShadow = false })
	end

	local function roomBy(x: number, z: number): Layout.Room?
		for _, room in plan.rooms do
			if math.abs(x - room.box.x) < room.box.w / 2 and math.abs(z - room.box.z) < room.box.d / 2 then
				return room
			end
		end
		return nil
	end
	for _, wall in plan.walls do -- cut where a new room begins on either side, so every side shows its own department
		local alongX = wall.w > wall.d
		local middle, long = if alongX then wall.x else wall.z, math.max(wall.w, wall.d)
		local low, high = middle - long / 2, middle + long / 2
		local function sides(at: number): (Layout.Room?, Layout.Room?)
			if alongX then
				return roomBy(at, wall.z - 3), roomBy(at, wall.z + 3)
			end
			return roomBy(wall.x - 3, at), roomBy(wall.x + 3, at)
		end
		local base, from = if alongX then -Layout.Half else 0, low
		while from < high - 0.01 do
			local first, second = sides(math.min(from + 3, high - 0.5))
			local to = base + (math.floor((from + 3 - base) / Layout.Cell) + 1) * Layout.Cell
			while to < high - 3 do
				local a, b = sides(to + 3)
				if a ~= first or b ~= second then
					break
				end
				to += Layout.Cell
			end
			to = if to < high - 3 then to else high
			local at = (from + to) / 2
			local part = block(shell, "Wall", if alongX then Vector3.new(to - from, HIGH, wall.d) else Vector3.new(wall.w, HIGH, to - from), if alongX then Vector3.new(at, HIGH / 2 - 0.1, wall.z) else Vector3.new(wall.x, HIGH / 2 - 0.1, at), WALLS)
			paint(part, first, if alongX then Enum.NormalId.Front else Enum.NormalId.Right) -- mirrored along X, as with the boards
			paint(part, second, if alongX then Enum.NormalId.Back else Enum.NormalId.Left)
			from = to
		end
	end
	for _, link in plan.links do
		if link.kind == "Open" then
			continue
		end
		local from, alongX = (OPEN :: any)[link.kind], link.along == "X"
		local high, wide, faces = HIGH - from, link.width - 1, if alongX then { Enum.NormalId.Front, Enum.NormalId.Back } else { Enum.NormalId.Left, Enum.NormalId.Right }
		local lintel = block(shell, "Lintel", if alongX then Vector3.new(wide, high, 1.2) else Vector3.new(1.2, high, wide), Vector3.new(link.x, from + high / 2 - 0.1, link.z), WALLS)
		local far, tall = if link.kind == "Wide" then 3.62 else 1.9, if link.kind == "Wide" then 2.4 else 1.3 -- the board sits on the shutter box, or on the door frame
		local plate = block(shell, "Name", if alongX then Vector3.new(if link.kind == "Wide" then wide - 2 else 5.4, tall, far) else Vector3.new(far, tall, if link.kind == "Wide" then wide - 2 else 5.4), Vector3.new(link.x, if link.kind == "Wide" then 14.2 else 10.2, link.z), INK, { CanCollide = false, CanQuery = false, CastShadow = false, Transparency = if dressed and link.kind == "Wide" then 1 else 0 })
		-- Each side names the room behind it. Links run from a to b along +X or +Z only when a comes first, so look at the boxes.
		local a, b = plan.rooms[link.a], plan.rooms[link.b]
		local aFirst = if alongX then a.box.z < b.box.z and link.z > a.box.z else a.box.x < b.box.x and link.x > a.box.x
		local near, ahead = if aFirst then a else b, if aFirst then b else a
		paint(lintel, near, faces[if alongX then 1 else 2])
		paint(lintel, ahead, faces[if alongX then 2 else 1])
		-- The map runs mirrored along X, so the side with the smaller X looks towards +X in the world.
		sign(plate, if alongX then Enum.NormalId.Front else Enum.NormalId.Right, title(ahead), PAPER, 110)
		sign(plate, if alongX then Enum.NormalId.Back else Enum.NormalId.Left, title(near), PAPER, 110)
	end

	if want.sealed then -- in low gravity people jump as high as the walls, so what is above them is closed too
		local function lid(w: number, d: number, x: number, z: number)
			local top = if z < 0 then 40 else ROOF
			block(shell, "Lid", Vector3.new(w, top - HIGH, d), Vector3.new(x, (top + HIGH) / 2, z), WALLS, { Transparency = 1, CanQuery = false, CastShadow = false })
		end
		for _, wall in plan.walls do
			lid(wall.w, wall.d, wall.x, wall.z)
		end
		for _, link in plan.links do
			if link.kind ~= "Open" then
				lid(if link.along == "X" then link.width else 1.2, if link.along == "X" then 1.2 else link.width, link.x, link.z)
			end
		end
	end
	if want.slick then -- the lamps shine in it, phones included
		for _, part in folder:GetDescendants() do
			if part:IsA("BasePart") and part.Name == "Floor" then
				part.Reflectance = 0.12
				for _, art in part:GetChildren() do
					if art:IsA("Texture") then
						art.Transparency = 0.45
					end
				end
			end
		end
	end

	local homes: { Folder } = {} -- everything that belongs to one piece of furniture, so it can be smashed, see SmashService
	for i, thing in plan.things do
		local home = Instance.new("Folder")
		home.Name, home.Parent, homes[i] = "Thing", places[thing.room], home
		block(home, thing.kind, Vector3.new(thing.w, thing.h, thing.d), Vector3.new(thing.x, thing.h / 2 - 0.1, thing.z), CORES[thing.kind], { Transparency = if dressed then 1 else 0, CastShadow = not dressed })
	end
	if dressed then
		ShopDress.Build({ plan = plan, places = places, homes = homes, shell = shell, threshold = threshold, random = Random.new(seed + 23), roof = ROOF, floor = -0.1 }, exits)
	end
	for _, spot in plan.food do -- for the chicken in phase 2, and a hint where it likes to be
		block(places[spot.room], "Food", Vector3.new(0.4, 3, 3), Vector3.new(spot.x, 0.1, spot.z), Color3.fromHex("F7D038"), { Shape = Enum.PartType.Cylinder, CanCollide = false, CastShadow = false, Transparency = if dressed then 1 else 0 }).CFrame *= CFrame.Angles(0, 0, math.pi / 2)
	end
	local board = block(shell, "MapBoard", Vector3.new(10.4, 11, 0.4), Vector3.new(20, 8.6, Layout.Cell - 0.8), INK)
	mapBoard(board, plan)

	local loot = {}
	for _, spot in plan.loot do
		table.insert(loot, Vector3.new(spot.x, 1.1, spot.z))
	end
	return {
		folder = folder, place = place, loot = loot, plan = plan, layout = Layout, homes = homes, roofs = { roof }, top = ROOF,
		objective = { Vector3.new(plan.chicken.x, 1.5, plan.chicken.z) },
		setback = { near = Vector3.new(0, 3, 8), far = Vector3.new(0, 3, 8) },
		seconds = plan.seconds, lootShare = 2.5, calm = true, -- no threats on rails in here
	}
end

return BigShop
