--!strict
-- Builds the back office from a Maze plan: one endless colour, low ceilings, humming lamps and hardly any furniture. Getting lost is
-- the point, so rooms have no names. Two things can be trusted: mint signs lead home, and a mint door frame keeps the hunter out.
-- For Studio only until the playtest passes.
local CollectionService = game:GetService("CollectionService")

local Maze = require(script.Parent.Parent.Backrooms.Maze)
local ShopDress = require(script.Parent.ShopDress)

local Backrooms = {}

local HIGH = 12 -- the ceiling
local OPEN = { Wide = 10.5, Door = 8.5 }
local DOCK = 26 -- walls around the capsule
local SIGNS = 0.75 -- share of the ways out that have a sign
-- The pictures darken what they cover, so bare edges get their own colour.
local WALL, EDGE, TRIM, CARPET, CEILING = Color3.fromHex("CBC688"), Color3.fromHex("9D9865"), Color3.fromHex("6B6742"), Color3.fromHex("958B5E"), Color3.fromHex("A8A47C")
local INK, PAPER, MINT, GLOW = Color3.fromHex("2A2A22"), Color3.fromHex("F3EBC8"), Color3.fromHex("4FD6A0"), Color3.fromHex("F3F0B4")
local FRAME = Color3.fromHex("2F8F68") -- neon burns brighter than its colour
local FONT = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold)
local GONE = Color3.fromHex("17170F") -- a lamp nobody replaced
local HALF_TURN = math.pi
local SPOTS = { { 12, 10 }, { 28, 10 }, { 12, 30 }, { 28, 30 } } -- on the lines of the ceiling tiles

-- What stands on every thing's place, and the plain colour while the models are missing.
type Look = { color: string, models: { string } }
local LOOKS = {
	Pillar = { color = "AFA768", models = {} }, HalfWall = { color = "AFA768", models = {} }, Desk = { color = "8C7A58", models = { "OfficeDesk", "OfficeDeskBare", "OfficeDesk" } }, Chair = { color = "5C5A50", models = { "OfficeChair" } },
	Plant = { color = "7E8650", models = { "OfficePlant" } }, Cabinet = { color = "9A9478", models = { "FilingCabinet" } }, CabinetRow = { color = "9A9478", models = { "FilingRow" } },
	Cubicle = { color = "A39A6C", models = { "CubicleWall" } }, Table = { color = "7D6748", models = { "MeetingTable" } }, Counter = { color = "A8A08A", models = { "OfficeCounter" } },
	Cooler = { color = "C9D2C4", models = { "WaterCooler" } }, Copier = { color = "B5AF98", models = { "Copier" } }, Boxes = { color = "A98C5C", models = { "FileBoxes" } }, ServerRack = { color = "4A4C48", models = { "OfficeRack" } },
} :: { [string]: Look }
local HANGING = { "WallClock", "WallPhone", "WallNotice", "WallSocket", "WallSocket", "WallVent", "WallNotice" }
local AT = { WallClock = 8.4, WallPhone = 5, WallNotice = 5.6, WallSocket = 1.5, WallVent = 10 } :: { [string]: number }

local ART = "rbxasset://textures/doubleg_run/OfficeSurface"
local WIDE = { Paper = 12, Carpet = 40, Tiles = 16 } :: { [string]: number }
local function cover(on: BasePart, surface: string, color: Color3, faces: { Enum.NormalId })
	for _, face in faces do
		local art = Instance.new("Texture")
		art.Name, art.Texture, art.Face, art.Color3 = surface, `{ART}{surface}.png`, face, color
		art.StudsPerTileU, art.StudsPerTileV, art.Parent = WIDE[surface], WIDE[surface], on
		if surface ~= "Tiles" then -- nobody should see the same stain in every room
			art.OffsetStudsU, art.OffsetStudsV = on.Position.X * 0.7 + on.Position.Z * 0.3, if surface == "Carpet" then on.Position.Z * 0.6 else 0
		end
	end
end

local function sign(on: BasePart, face: Enum.NormalId, words: string, color: Color3)
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Face, gui.PixelsPerStud, gui.SizingMode = "Sign", face, 40, Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.LightInfluence, gui.MaxDistance, gui.Parent = 0, 110, on
	local label = Instance.new("TextLabel")
	label.Size, label.Position, label.BackgroundTransparency = UDim2.fromScale(0.9, 0.8), UDim2.fromScale(0.05, 0.1), 1
	label.Text, label.TextColor3, label.TextScaled, label.FontFace, label.Parent = words, color, true, FONT, gui
end

-- The plan of the building on the wall opposite the capsule. Head office considers it complete.
local function mapBoard(board: BasePart, random: Random)
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Face, gui.PixelsPerStud, gui.SizingMode, gui.LightInfluence, gui.MaxDistance = "Map", Enum.NormalId.Front, 40, Enum.SurfaceGuiSizingMode.PixelsPerStud, 0.2, 90
	local function text(words: string, x: number, y: number, w: number, h: number, color: Color3, back: Color3?)
		local label = Instance.new("TextLabel")
		label.Position, label.Size, label.BorderSizePixel = UDim2.fromScale(x, y), UDim2.fromScale(w, h), 0
		label.BackgroundColor3, label.BackgroundTransparency = back or PAPER, if back then 0 else 1
		label.Text, label.TextColor3, label.TextScaled, label.FontFace, label.Parent = words, color, true, FONT, gui
	end
	text("FLOOR PLAN", 0.05, 0.03, 0.9, 0.12, PAPER)
	for c = 0, 5 do
		for r = 0, 4 do
			text("", 0.05 + c * 0.152, 0.18 + r * 0.152, 0.14, 0.14, INK, WALL:Lerp(INK, random:NextNumber(0, 0.12)))
		end
	end
	for _, at in { { 0, 3 }, { 2, 1 }, { 4, 4 }, { 4, 0 } } do
		text("YOU ARE HERE", 0.05 + at[1] * 0.152, 0.2 + at[2] * 0.152, 0.29, 0.1, INK, MINT)
	end
	gui.Parent = board
end

-- For every room the doorway that leads back towards the capsule, by the doorways that never move.
local function wayOut(plan: Maze.Plan): { [number]: any }
	local moves: { [number]: boolean } = {}
	for _, shift in plan.shifts do
		moves[shift.link] = true
	end
	local exits: { [number]: any }, queue, done = {}, { 1 }, { [1] = true }
	local head = 1
	while head <= #queue do
		local id = queue[head]
		head += 1
		for i, link in plan.links do
			local other = if link.a == id then link.b elseif link.b == id then link.a else nil
			-- Nobody is sent through a staff room, because its other door may be hard to find.
			if other and not moves[i] and not done[other] and plan.rooms[id].wide then
				done[other], exits[other] = true, link
				table.insert(queue, other)
			end
		end
	end
	return exits
end

export type Options = { lamps: number?, sealed: boolean?, slick: boolean? }

function Backrooms.Build(threshold: CFrame, seed: number, options: Options?): any
	local want: Options = options or {}
	local working = want.lamps or 1
	local plan = Maze.plan(seed)
	local random, lit = Random.new(seed + 23), Random.new(seed + 11)
	ShopDress.Load()
	local folder = Instance.new("Folder")
	folder.Name = "ContractMap"
	folder:SetAttribute("Seed", plan.seed)
	folder:SetAttribute("Mood", "Office") -- clients set the light, see MoodController
	local function place(at: Vector3): CFrame
		return threshold * CFrame.new(-at.X, at.Y, at.Z)
	end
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
	local LOOSE = { CanCollide = false, CanQuery = false, CastShadow = false }
	local function flat(alongX: boolean, long: number, high: number, deep: number): Vector3
		return if alongX then Vector3.new(long, high, deep) else Vector3.new(deep, high, long)
	end

	local shell = group("Shell")
	local places: { Folder }, roofs: { Part } = {}, {}
	for _, room in plan.rooms do
		local box = room.box
		local home = group(room.kind)
		places[room.id] = home
		cover(block(home, "Floor", Vector3.new(box.w, 1, box.d), Vector3.new(box.x, -0.6, box.z), TRIM, { Material = Enum.Material.Fabric }), "Carpet", CARPET, { Enum.NormalId.Top })
		local ceiling = block(home, "Ceiling", Vector3.new(box.w, 1, box.d), Vector3.new(box.x, HIGH + 0.4, box.z), CEILING, { CastShadow = false })
		cover(ceiling, "Tiles", CEILING, { Enum.NormalId.Bottom })
		table.insert(roofs, ceiling)
		-- Every 40 studs have four lamps in the ceiling, and at most one of them still works. A chair always gets it.
		for column = 0, room.w - 1 do
			for row = 0, room.h - 1 do
				local left, top = box.x - box.w / 2 + column * Maze.Cell, box.z - box.d / 2 + row * Maze.Cell
				local roll, pick, best = lit:NextNumber(), lit:NextInteger(1, #SPOTS), math.huge
				local state = if room.kind == "Entrance" then "Exit" elseif roll < 0.66 * working then "On" elseif roll < 0.8 * working then "Flicker" else "Dead"
				for _, thing in plan.things do
					if thing.kind == "Chair" and room.kind == "Waiting" and thing.room == room.id and thing.x // Maze.Cell == left // Maze.Cell and thing.z // Maze.Cell == top // Maze.Cell and working > 0 then
						for i, spot in SPOTS do
							local gap = (left + spot[1] - thing.x) ^ 2 + (top + spot[2] - thing.z) ^ 2
							if gap < best then
								pick, best, state = i, gap, "On"
							end
						end
					end
				end
				local lamp: Part
				for i, spot in SPOTS do
					local at = Vector3.new(left + spot[1], HIGH - 0.12, top + spot[2])
					local panel = block(home, if i == pick then "Lamp" else "DeadLamp", Vector3.new(8, 0.2, 4), at, if i == pick then GLOW else GONE, { Material = if i == pick then Enum.Material.Neon else Enum.Material.SmoothPlastic, CanCollide = false, CanQuery = false, CastShadow = false })
					if i == pick then
						lamp = panel
					end
				end
				local light = Instance.new("SurfaceLight")
				light.Face, light.Range, light.Angle, light.Brightness, light.Color, light.Shadows, light.Parent = Enum.NormalId.Bottom, 36, 140, 1.5, GLOW, false, lamp
				lamp:SetAttribute("State", state)
				CollectionService:AddTag(lamp, "ShopLamp")
			end
		end
	end

	-- Walls with a skirting board. Loose walls inside the rooms are the same, so nobody can tell them apart.
	local function wall(parent: Instance, rect: Maze.Rect, tall: number?): Part
		local high = tall or HIGH
		local alongX = rect.w >= rect.d
		local part = block(parent, "Wall", Vector3.new(rect.w, high, rect.d), Vector3.new(rect.x, high / 2 - 0.1, rect.z), EDGE)
		cover(part, "Paper", WALL, if alongX then { Enum.NormalId.Front, Enum.NormalId.Back } else { Enum.NormalId.Left, Enum.NormalId.Right })
		block(part, "Skirting", Vector3.new(rect.w + 0.24, 0.9, rect.d + 0.24), Vector3.new(rect.x, 0.35, rect.z), TRIM, LOOSE)
		return part
	end
	for _, rect in plan.walls do
		wall(shell, rect, if rect.z < 0 then DOCK else HIGH)
	end
	local niche = Maze.Niche
	cover(block(shell, "Floor", Vector3.new(niche.w, 1, niche.d), Vector3.new(0, -0.6, -niche.d / 2), TRIM, { Material = Enum.Material.Fabric }), "Carpet", CARPET, { Enum.NormalId.Top })
	cover(block(shell, "Lintel", Vector3.new(niche.w, DOCK - HIGH, 1), Vector3.new(0, (DOCK + HIGH) / 2 - 0.1, 0), WALL), "Paper", WALL, { Enum.NormalId.Front, Enum.NormalId.Back })
	block(shell, "Lid", Vector3.new(Maze.Half * 2 + 2, 1, niche.d + 2), Vector3.new(0, 40, -niche.d / 2), WALL, { Transparency = 1, CanQuery = false, CastShadow = false })

	for _, link in plan.links do
		local from, alongX = (OPEN :: any)[link.kind], link.along == "X"
		cover(block(shell, "Lintel", flat(alongX, link.width, HIGH - from, 1), Vector3.new(link.x, (from + HIGH) / 2 - 0.1, link.z), EDGE), "Paper", WALL, if alongX then { Enum.NormalId.Front, Enum.NormalId.Back } else { Enum.NormalId.Left, Enum.NormalId.Right })
		if link.kind == "Door" then -- too narrow for anything that hunts
			local glow = { Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, CastShadow = false }
			for _, side in { -1, 1 } do
				local off = side * (link.width / 2 - 0.12)
				block(shell, "Frame", flat(alongX, 0.24, from, 1.3), Vector3.new(link.x + (if alongX then off else 0), from / 2 - 0.1, link.z + (if alongX then 0 else off)), FRAME, glow)
			end
			block(shell, "Frame", flat(alongX, link.width, 0.24, 1.3), Vector3.new(link.x, from - 0.22, link.z), FRAME, glow)
		end
	end

	-- Mint over a doorway means this way out, as everywhere. Some signs have been taken down.
	for id, link in wayOut(plan) do
		local room = plan.rooms[id]
		if room.wide and random:NextNumber() > SIGNS then
			continue
		end
		local alongX, from = link.along == "X", (OPEN :: any)[link.kind]
		local toRoom = if alongX then Vector3.new(0, 0, math.sign(room.box.z - link.z)) else Vector3.new(math.sign(room.box.x - link.x), 0, 0)
		local plate = block(places[id], "Exit", flat(alongX, 5, 1.3, 0.3), Vector3.new(link.x, from + (HIGH - from) / 2 - 0.1, link.z) + toRoom * 0.75, INK, LOOSE)
		for _, face in if alongX then { Enum.NormalId.Front, Enum.NormalId.Back } else { Enum.NormalId.Left, Enum.NormalId.Right } do
			sign(plate, face, "WAY OUT", MINT)
		end
	end

	-- Furniture. Everything that belongs to one piece sits in one folder, so it can be smashed, see SmashService.
	local homes: { Folder } = {}
	for i, thing in plan.things do
		local home, look = Instance.new("Folder"), LOOKS[thing.kind]
		home.Name, home.Parent, homes[i] = "Thing", places[thing.room], home
		local model = if #look.models > 0 then look.models[random:NextInteger(1, #look.models)] else nil
		local ready = model ~= nil and ShopDress.Has(model)
		local core = block(home, thing.kind, Vector3.new(thing.w, if thing.kind == "Pillar" then HIGH else thing.h, thing.d), Vector3.new(thing.x, (if thing.kind == "Pillar" then HIGH else thing.h) / 2 - 0.1, thing.z), Color3.fromHex(look.color), { Transparency = if ready then 1 else 0, CastShadow = not ready })
		if thing.kind == "Pillar" or thing.kind == "HalfWall" then
			cover(core, "Paper", WALL, { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right })
			block(core, "Skirting", Vector3.new(thing.w + 0.24, 0.9, thing.d + 0.24), Vector3.new(thing.x, 0.35, thing.z), TRIM, LOOSE)
		elseif ready then
			local room, across = plan.rooms[thing.room], thing.d > thing.w
			local toMiddle = if across then thing.x - room.box.x else room.box.z - thing.z -- the map runs mirrored along X
			local turn = (if across then math.pi / 2 else 0) + (if toMiddle < 0 then HALF_TURN else 0)
			if thing.w == thing.d then
				turn = random:NextInteger(0, 3) * math.pi / 2 + (if thing.kind == "Chair" then random:NextNumber(-0.4, 0.4) else 0)
			end
			ShopDress.Put(home, if thing.kind == "Chair" and room.kind == "Waiting" then "WaitingChair" else model :: string, place(Vector3.new(thing.x, -0.1, thing.z)) * CFrame.Angles(0, turn, 0))
		end
	end
	for _, spot in plan.food do
		local at = Vector3.new(spot.x, -0.1, spot.z)
		if ShopDress.Has("Feed") then
			ShopDress.Put(places[spot.room], "Feed", place(at) * CFrame.Angles(0, random:NextNumber(0, 6.28), 0))
		else
			block(places[spot.room], "Food", Vector3.new(3, 0.4, 3), at, Color3.fromHex("F7D038"), LOOSE)
		end
	end

	-- Water that nobody mopped up. Only a stain, nobody slips on it.
	for _, room in plan.rooms do
		if room.wide and room.id > 1 and random:NextNumber() < 0.4 then
			local x, z = room.box.x + random:NextInteger(-9, 9), room.box.z + random:NextInteger(-9, 9)
			local clear = true
			for _, list in { plan.things, plan.walls } :: { { any } } do
				for _, item in list do
					clear = clear and (math.abs(item.x - x) > item.w / 2 + 7 or math.abs(item.z - z) > item.d / 2 + 7)
				end
			end
			if clear then
				local wide = random:NextInteger(12, 18)
				local pool = block(places[room.id], "Puddle", Vector3.new(wide, 0.05, wide * 0.8), Vector3.new(x, -0.08, z), INK, { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false })
				local art = Instance.new("Decal")
				art.Texture, art.Face, art.Color3, art.Parent = `{ART}Puddle.png`, Enum.NormalId.Top, WALL, pool
				if random:NextNumber() < 0.5 then
					ShopDress.Put(places[room.id], "WetSpotSign", place(Vector3.new(x + 5, -0.1, z + 5)) * CFrame.Angles(0, random:NextNumber(0, 6.28), 0), nil, true)
				end
			end
		end
	end

	-- A few things on long walls.
	for _, rect in plan.walls do
		if rect.z > 1 and math.max(rect.w, rect.d) >= 20 and random:NextNumber() < 0.22 then
			local alongX, side = rect.w > rect.d, if random:NextInteger(0, 1) == 1 then 1 else -1
			local name = HANGING[random:NextInteger(1, #HANGING)]
			local off = random:NextNumber(-0.3, 0.3) * math.max(rect.w, rect.d)
			local into = if alongX then Vector3.new(0, 0, side) else Vector3.new(side, 0, 0)
			local at = Vector3.new(rect.x + (if alongX then off else 0), AT[name], rect.z + (if alongX then 0 else off)) + into * 0.51
			ShopDress.Put(shell, name, place(at) * CFrame.Angles(0, math.atan2(-into.X, into.Z), 0), nil, true)
		end
	end
	mapBoard(block(shell, "MapBoard", Vector3.new(10.4, 9, 0.3), Vector3.new(20, 6.2, Maze.Cell - 0.75), INK), random)

	if want.slick then
		for _, part in folder:GetDescendants() do
			if part:IsA("BasePart") and part.Name == "Floor" then
				part.Reflectance = 0.14
				for _, art in part:GetChildren() do
					if art:IsA("Texture") then
						art.Transparency = 0.4
					end
				end
			end
		end
	end

	local loot = {}
	for _, spot in plan.loot do
		table.insert(loot, Vector3.new(spot.x, 1.1, spot.z))
	end
	return {
		folder = folder, place = place, loot = loot, plan = plan, layout = Maze, homes = homes, wall = wall, roofs = roofs, top = HIGH,
		objective = { Vector3.new(plan.chicken.x, 1.5, plan.chicken.z) },
		setback = { near = Vector3.new(0, 3, 8), far = Vector3.new(0, 3, 8) },
		seconds = plan.seconds, lootShare = 2.5, calm = true, float = HIGH - 3,
	}
end

return Backrooms
