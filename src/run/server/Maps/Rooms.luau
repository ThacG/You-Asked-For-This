--!strict
-- Builds every place that is made of rooms, from a Maze plan and a row in Styles: the back office, the school, the hospital, the prison,
-- the mansion and the space station. Two things can be trusted everywhere: mint signs lead home, and a mint door frame keeps hunters out.
-- For Studio only until the playtest passes.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Airport = require(ReplicatedStorage.Run.Airport)
local BaggageHall = require(script.Parent.BaggageHall)
local Floor = require(script.Parent.Parent.Floor)
local Furniture = require(ReplicatedStorage.Run.Furniture)
local Gadgets = require(script.Parent.Parent.Backrooms.Gadgets)
local Great = require(script.Parent.Great)
local HallBuild = require(script.Parent.Halls)
local Halls = require(ReplicatedStorage.Run.Halls)
local Lobby = require(script.Parent.Lobby)
local Lands = require(script.Parent.Parent.Open.Lands)
local Maze = require(script.Parent.Parent.Backrooms.Maze)
local RunService = game:GetService("RunService")
local Outdoors = require(script.Parent.Outdoors)
local Rock = require(script.Parent.Rock)
local MapBoard = require(script.Parent.MapBoard)
local Pool = require(ReplicatedStorage.Run.Pool)
local PoolHall = require(script.Parent.PoolHall)
local Secrets = require(script.Parent.Parent.Backrooms.Secrets)
local Shine = require(script.Parent.Shine)
local ShipHall = require(script.Parent.ShipHall)
local ShopDress = require(script.Parent.ShopDress)
local SignBoard = require(script.Parent.SignBoard)
local Signs = require(script.Parent.Parent.Signs)
local Storeys = require(script.Parent.Parent.Storeys)
local Styles = require(script.Parent.Styles)
local Themes = require(script.Parent.Parent.Backrooms.Themes)

local Rooms = {}

local DOCK = 26 -- walls around the capsule
local FLOAT = 24 -- the lowest ceiling when a whole contract has low gravity: people jump 15 studs, see RunConfig.LowGravityJump
local INK, PAPER, MINT = Color3.fromHex("2A2A22"), Color3.fromHex("F3EBC8"), Color3.fromHex("4FD6A0")
local FLIGHTS = { Cavern = "Mine", Cruise = "Hotel", Airport = "Station", Pool = "Hospital" } :: { [string]: string } -- whose stairs a place uses, where it has none of its own
local FRAME = Color3.fromHex("2F8F68") -- neon burns brighter than its colour
local FONT = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold)
local GONE = Color3.fromHex("17170F") -- a lamp nobody replaced
local HALF_TURN = math.pi
local SPOTS = { { 12, 10 }, { 28, 10 }, { 12, 30 }, { 28, 30 } } -- on the lines of the ceiling tiles

-- What stands on every thing's place in the offices, and the plain colour while the models are missing. Elsewhere the model is called
-- like the thing.
type Look = { color: string, models: { string } }
local LOOKS = {
	Pillar = { color = "AFA768", models = {} }, HalfWall = { color = "AFA768", models = {} }, Desk = { color = "8C7A58", models = { "OfficeDesk", "OfficeDeskBare", "OfficeDesk" } }, Chair = { color = "5C5A50", models = { "OfficeChair" } },
	Plant = { color = "7E8650", models = { "OfficePlant" } }, Cabinet = { color = "9A9478", models = { "FilingCabinet" } }, CabinetRow = { color = "9A9478", models = { "FilingRow" } },
	Cubicle = { color = "A39A6C", models = { "CubicleWall" } }, Table = { color = "7D6748", models = { "MeetingTable" } }, Counter = { color = "A8A08A", models = { "OfficeCounter" } },
	Cooler = { color = "C9D2C4", models = { "WaterCooler" } }, Copier = { color = "B5AF98", models = { "Copier" } }, Boxes = { color = "A98C5C", models = { "FileBoxes" } }, ServerRack = { color = "4A4C48", models = { "OfficeRack" } },
} :: { [string]: Look }
local Art = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Art"))
-- tall: how high the part is when it is a wall. The picture is lined up with the floor.
local function cover(on: BasePart, surface: Styles.Surface, high: number, faces: { Enum.NormalId }, tall: number?, wobble: boolean?)
	if surface.older and not Art.known(`{surface.art}.png`) then -- the new picture is not uploaded yet
		high = if high == surface.high then surface.older.wide else high
		surface = surface.older
	end
	for _, face in faces do
		local art = Instance.new("Texture")
		art.Name, art.Texture, art.Face, art.Color3 = "Surface", Art.of(`{surface.art}.png`), face, if string.find(surface.art, "^PlaceSurface") then Color3.new(1, 1, 1) else Color3.fromHex(surface.color) -- those are painted in full colour
		art.StudsPerTileU, art.StudsPerTileV, art.Parent = surface.wide, high, on
		if wobble then
			art.OffsetStudsU, art.OffsetStudsV = on.Position.X * 0.7 + on.Position.Z * 0.3, if tall then 0 else on.Position.Z * 0.6
		elseif tall and tall > high then
			art.OffsetStudsV = high - tall % high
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

-- The plan of the ground floor on the wall opposite the capsule, and below it what the other floors have.
local function mapBoard(board: BasePart, plan: Maze.Plan, theme: any, title: string, back: Color3)
	local areas: { MapBoard.Area }, stairs, floors = {}, {}, {} :: { [number]: { string } }
	for _, room in plan.rooms do
		local name, storey = (room :: any).name or (if theme then theme.rooms else Maze.Kinds)[room.kind].name, Storeys.of(room.box.z)
		if room.kind == "Stairs" then
			continue
		elseif storey == 0 then
			table.insert(areas, { x = room.box.x, z = room.box.z, w = room.box.w, d = room.box.d, name = name, color = MapBoard.tone(back, room.kind) })
		else
			floors[storey] = floors[storey] or {}
			if #floors[storey] < 5 and not table.find(floors[storey], name) then
				table.insert(floors[storey], name)
			end
		end
	end
	local levels, foot = (plan :: any).storeys or { 0 }, {}
	for storey, names in floors do
		local level = levels[storey + 1] or storey
		table.insert(foot, `{if level < 0 then "BELOW" else `FLOOR {level + 1}`}: {table.concat(names, ", ")}`)
	end
	for _, stair in plan.stairs or {} do
		if stair.from == 0 then
			table.insert(stairs, { x = stair.x, z = stair.z, up = (levels[stair.to + 1] or 1) >= 0 })
		end
	end
	MapBoard.draw(board, areas, { title = title, stairs = stairs, foot = foot })
end

export type Options = { lamps: number?, sealed: boolean?, slick: boolean?, finds: { string }?, flat: boolean? } -- flat: only the ground floor, for something that is too big for a ceiling

function Rooms.Build(threshold: CFrame, seed: number, options: Options?, id: string): any
	if Lands.List[id] then -- no rooms at all
		return Outdoors.Build(threshold, seed, options, id)
	end
	local want: Options = options or {}
	local working = want.lamps or 1
	local style, theme = Styles.List[id], Themes.List[id]
	-- Where people float, the rooms go on above the lamps. A second row of the wall's picture starts behind a beam.
	local LAMPS, OPEN, GLOW = style.high, style.open, Color3.fromHex(style.glow)
	local BULB = Color3.fromHex(style.bulb or style.glow)
	local ROOF = math.max(LAMPS, style.space or 0, if want.sealed then FLOAT else 0)
	local HIGH = if style.tops then LAMPS else ROOF
	local DOCK = math.max(DOCK, ROOF + 6)
	local WALL, EDGE, TRIM = Color3.fromHex(style.wall.color), Color3.fromHex(style.edge), Color3.fromHex(style.trim)
	local DEAD = if style.off then Color3.fromHex(style.off) else GONE
	local FLOOR, CEILING = Color3.fromHex(style.floor.color), Color3.fromHex(style.ceiling.color)
	local UP = style.wall.high or LAMPS
	ShopDress.Load()
	-- Outside Studio a tall hall whose models are not all there stays the old room.
	local plain = Halls.List[id] ~= nil and not RunService:IsStudio() and not Halls.ready(id, ShopDress.Has)
	local layout: any = if theme then Maze.of(id, plain) else Maze
	theme = if plain then layout.Theme else theme
	local plan: Maze.Plan = Secrets.add(Storeys.add(layout.plan(seed), layout, id, seed, want.flat), layout, want.finds, seed)
	local random, lit = Random.new(seed + 23), Random.new(seed + 11)
	local folder = Instance.new("Folder")
	folder.Name = "ContractMap"
	folder:SetAttribute("Seed", plan.seed)
	folder:SetAttribute("Place", id)
	folder:SetAttribute("Mood", style.mood) -- clients set the light, see MoodController
	-- Every storey lies further along Z in map space, see Storeys. Here it goes above or below the others.
	local levels: { number } = (plan :: any).storeys or { 0 }
	local UPPER = math.max(LAMPS, if want.sealed then FLOAT else 0) -- the walls of the other storeys
	local base: { number } = { 0 }
	local deep, peak = 0, 0 -- the lowest floor so far, and the highest
	for i = 2, #levels do
		if levels[i] < 0 then
			deep -= UPPER + (if style.rock then 8 else 2)
			base[i] = deep
		else
			peak += (if peak == 0 then ROOF else UPPER) + 2
			base[i] = peak
		end
	end
	local ship = (plan :: any).ship -- the cruise ship: the ballroom through all its decks, and an open deck on top
	local function sky(z: number): boolean
		return ship ~= nil and ship.upper ~= nil and Storeys.of(z) == ship.upper
	end
	local function high(z: number): number
		return if Storeys.of(z) == 0 then HIGH else UPPER
	end
	local stairs: { Storeys.Stair } = (plan :: any).stairs or {}
	local cells: { { [string]: boolean } } = {} -- where each storey has rooms
	for _, room in plan.rooms do
		local k = Storeys.of(room.box.z) + 1
		cells[k] = cells[k] or {}
		for c = room.c, if room.kind == "Stairs" then 0 else room.c + room.w - 1 do
			for r = room.r, room.r + room.h - 1 do
				cells[k][`{c},{r - (k - 1) * 10}`] = true
			end
		end
	end
	local function covered(storey: number, x: number, z: number): boolean -- does that storey, 1 for the ground, have a room at this point of the ground plan
		for _, off in { { 0.6, 0.6 }, { -0.6, 0.6 }, { 0.6, -0.6 }, { -0.6, -0.6 } } do
			if cells[storey] and cells[storey][`{math.floor((x + off[1] + Maze.Half) / Maze.Cell) + 1},{math.floor((z + off[2]) / Maze.Cell) + 1}`] then
				return true
			end
		end
		return false
	end
	local function well(storey: number, x: number, z: number): boolean -- is there a stairwell that begins on that storey
		for _, stair in stairs do
			local halfX, halfZ = if stair.dx ~= 0 then 20 else Storeys.Wide / 2 + 0.5, if stair.dx ~= 0 then Storeys.Wide / 2 + 0.5 else 20
			if stair.from == storey - 1 and math.abs(x - stair.x) <= halfX and math.abs(z + stair.from * Storeys.Shift - stair.z) <= halfZ then
				return true
			end
		end
		return false
	end
	local function rise(x: number, z: number): number -- how high the ground is there, over the floor of the storey the point is on
		for _, stair in stairs do
			local share = if Storeys.of(z) == stair.from then Storeys.rise(stair, x, z) else nil
			if share then
				return share * (base[stair.to + 1] - base[stair.from + 1])
			end
		end
		return 0
	end
	local function place(at: Vector3): CFrame
		local k = Storeys.of(at.Z)
		return threshold * CFrame.new(-at.X, at.Y + base[k + 1], at.Z - k * Storeys.Shift)
	end
	folder:SetAttribute("FloorY", place(Vector3.new(0, -0.1, 0)).Y) -- for whatever clients put on the ground
	folder:SetAttribute("Bases", if #levels > 1 then table.concat(base, " ") else nil) -- how high the storeys are, for water on every floor
	folder:SetAttribute("Middle", place(Vector3.new(0, 0, Maze.Half)))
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

	local function skin(part: BasePart): any -- the surfaces of the deck this is on. The ballroom looks the same all the way up
		local at = threshold:PointToObjectSpace(part.Position)
		if ship and at.Y < -1.5 then
			return style.below or style
		elseif ship and at.Y > ROOF + 0.5 and (math.abs(-at.X - ship.hall.x) > ship.hall.w / 2 + 1 or math.abs(at.Z - ship.hall.z) > ship.hall.d / 2 + 1) then
			return style.above or style
		end
		return style
	end
	local function lid(part: BasePart)
		local low = ship and style.below and threshold:PointToObjectSpace(part.Position).Y < 0
		local ceiling = low and (style.below :: any).ceiling or style.ceiling
		if low then
			part.Color = Color3.fromHex(ceiling.color)
		end
		cover(part, ceiling, ceiling.high or ceiling.wide, { Enum.NormalId.Bottom })
	end
	local function paper(part: BasePart, alongX: boolean, tall: number?)
		if style.matt then -- plaster and paper do not shine, so lamps leave no white spots on the walls
			part.Material = Enum.Material.Plaster
		end
		cover(part, skin(part).wall, UP, if style.rock then { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right, Enum.NormalId.Bottom } elseif alongX then { Enum.NormalId.Front, Enum.NormalId.Back } else { Enum.NormalId.Left, Enum.NormalId.Right }, tall or HIGH, style.wobble)
		local out = threshold:VectorToWorldSpace(if alongX then Vector3.zAxis else Vector3.xAxis)
		local at = threshold:PointToObjectSpace(part.Position)
		if ship and ship.upper and style.above and at.Y > ROOF + 0.5 then -- seen from the open deck the ballroom is a white deckhouse, not a room turned inside out
			local off = if alongX then at.Z - ship.hall.z else -at.X - ship.hall.x
			if math.abs(math.abs(off) - (if alongX then ship.hall.d else ship.hall.w) / 2) < 1.5 then
				local away = out * (if alongX then math.sign(off) else -math.sign(off))
				for _, face in if alongX then { Enum.NormalId.Front, Enum.NormalId.Back } else { Enum.NormalId.Left, Enum.NormalId.Right } do
					if part.CFrame:VectorToWorldSpace(Vector3.fromNormalId(face)):Dot(away) > 0.5 then
						for _, art in part:GetChildren() do
							if art:IsA("Texture") and art.Face == face then
								art:Destroy()
							end
						end
						cover(part, (style.above :: any).wall, (style.above :: any).wall.high, { face }, tall or HIGH)
					end
				end
			end
		end
	end
	local lake = if style.rock then Rock.lake(plan) else nil
	local clear: { Rock.Clear } = {} -- where a cave has to leave the wall bare
	local function keep(at: Vector3, r: number)
		table.insert(clear, { x = at.X, y = at.Y, z = at.Z, r = r })
	end
	local function ground(part: BasePart)
		local floor = skin(part).floor
		cover(part, floor, floor.high or floor.wide, { Enum.NormalId.Top }, nil, style.wobble)
	end

	local shell = group("Shell")
	local places: { Folder }, roofs: { Part } = {}, {}
	local roofAt: { [Part]: any } = {} -- where in map space such a ceiling lies, because its height alone could mean the next storey
	-- Which storey lies highest over this point of the map. The same point when there is only the roof, nothing deep in the ground.
	local function over(x: number, z: number): number?
		local k = Storeys.of(z)
		local plain, best = z - k * Storeys.Shift, k + 1
		if base[best] < 0 then
			return nil
		end
		for i in levels do
			if base[i] > base[best] and covered(i, x, plain) then
				best = i
			end
		end
		return plain + (best - 1) * Storeys.Shift
	end
	local hall: any = nil -- the museum, the hotel and the places in shared/Halls have one
	local pool = (plan :: any).pool -- the water of the swimming pool, which lies in the floors, and its slides, which go through the ceilings
	local wells = if pool then { floor = PoolHall.waters(pool), up = PoolHall.holes(pool, true), roof = PoolHall.holes(pool, false) } else nil
	-- Puts a floor or a ceiling together from the pieces that are left beside these holes. The picture goes on from one to the next.
	local function around(box: Maze.Rect, holes: { any }, make: (Maze.Rect) -> Part)
		for _, rect in PoolHall.without(box, holes) do
			local part = make(rect)
			for _, art in part:GetChildren() do
				if art:IsA("Texture") then
					art.OffsetStudsU = (rect.x - rect.w / 2) - (box.x - box.w / 2)
					art.OffsetStudsV = (rect.z - rect.d / 2) - (box.z - box.d / 2)
				end
			end
		end
	end
	for _, room in plan.rooms do
		local box = room.box
		local home = group(room.kind)
		places[room.id] = home
		if room.kind == "Stairs" then
			continue
		end
		local tall = high(box.z)
		local ROOF, HIGH = if Storeys.of(box.z) == 0 then ROOF else UPPER, tall
		-- Lights go through floors, so they stay short where somebody walks underneath.
		local under = false
		for k in levels do
			local x, z = box.x, box.z - Storeys.of(box.z) * Storeys.Shift
			under = under or (base[k] < base[Storeys.of(box.z) + 1] and covered(k, x, z))
		end
		local REACH = if under then LAMPS * 1.35 else LAMPS * 3
		if wells then
			around(box, if Storeys.of(box.z) == 0 then wells.floor else wells.up, function(rect)
				local part = block(home, "Floor", Vector3.new(rect.w, if Storeys.of(box.z) == 0 then PoolHall.Slab else 1, rect.d), Vector3.new(rect.x, -0.1 - (if Storeys.of(box.z) == 0 then PoolHall.Slab else 1) / 2, rect.z), FLOOR)
				ground(part)
				return part
			end)
		elseif ship and (room.kind == "Hall" or room.kind == "Gallery") then
			around(box, if room.kind == "Hall" then ShipHall.hatch(ship, 0) else ShipHall.void(ship, ship.upper), function(rect)
				local part = block(home, "Floor", Vector3.new(rect.w, 1, rect.d), Vector3.new(rect.x, -0.6, rect.z), FLOOR)
				ground(part)
				return part
			end)
		elseif not lake or lake.room ~= room.id then -- the bed of a lake is terrain
			ground(block(home, "Floor", Vector3.new(box.w, 1, box.d), Vector3.new(box.x, -0.6, box.z), if style.soft then TRIM else FLOOR, { Material = if style.soft then Enum.Material.Fabric else Enum.Material.SmoothPlastic }))
		end
		local back = (room :: any).great :: number?
		if ship and room.kind == "Gallery" then
			continue -- its ceiling is the one of the ballroom
		elseif back and ship then
			hall = ShipHall.Build(home, ship, HIGH, { place = place, block = block, paper = paper }, { edge = EDGE, trim = TRIM, glow = GLOW, ceiling = CEILING, bulb = BULB })
			cover(hall.ceiling, style.ceiling, style.ceiling.high or style.ceiling.wide, { Enum.NormalId.Bottom })
			table.insert(roofs, hall.ceiling)
			if ship.upper then
				roofAt[hall.ceiling] = { x = box.x, z = box.z + ship.upper * Storeys.Shift, w = box.w, d = box.d }
			end
			continue
		elseif back and id == "Hotel" then
			local lobby = Lobby.Build(home, box, back, HIGH, { place = place, block = block, paper = paper }, { edge = EDGE, trim = TRIM, glow = GLOW, ceiling = CEILING })
			cover(lobby.ceiling, style.ceiling, style.ceiling.high or style.ceiling.wide, { Enum.NormalId.Bottom })
			table.insert(roofs, lobby.ceiling)
			hall = lobby
			continue
		elseif back and (plan :: any).belts then
			hall = BaggageHall.Build(home, box, HIGH, { place = place, block = block, paper = paper }, { edge = EDGE, trim = TRIM, glow = GLOW, ceiling = CEILING })
			cover(hall.ceiling, style.ceiling, style.ceiling.high or style.ceiling.wide, { Enum.NormalId.Bottom })
			table.insert(roofs, hall.ceiling)
			continue
		elseif back and pool then
			hall = PoolHall.Build(home, box, HIGH, { place = place, block = block, paper = paper }, { edge = EDGE, trim = TRIM, glow = GLOW, ceiling = CEILING })
			cover(hall.ceiling, style.ceiling, style.ceiling.high or style.ceiling.wide, { Enum.NormalId.Bottom })
			table.insert(roofs, hall.ceiling)
			continue
		elseif back and Halls.List[id] then
			hall = HallBuild.Build(home, box, back, HIGH, { place = place, block = block, paper = paper, ground = ground }, { edge = EDGE, trim = TRIM, glow = GLOW, ceiling = CEILING }, id)
			if hall.ceiling then
				cover(hall.ceiling, style.ceiling, style.ceiling.high or style.ceiling.wide, { Enum.NormalId.Bottom })
				table.insert(roofs, hall.ceiling)
			end
			continue
		elseif back then
			hall = Great.Build(home, box, back, HIGH, { place = place, block = block, paper = paper }, Random.new(seed + 31), { edge = EDGE, trim = TRIM, glow = GLOW })
			continue
		end
		if wells then
			around(box, if Storeys.of(box.z) == 0 then wells.roof else {}, function(rect)
				local part = block(home, "Ceiling", Vector3.new(rect.w, 1, rect.d), Vector3.new(rect.x, ROOF + 0.4, rect.z), CEILING, { CastShadow = false })
				lid(part)
				table.insert(roofs, part)
				roofAt[part] = rect
				return part
			end)
		end
		local open = sky(box.z)
		if ship and room.kind == "Hold" then
			around(box, ShipHall.hatch(ship, ship.lower), function(rect)
				local part = block(home, "Ceiling", Vector3.new(rect.w, 1, rect.d), Vector3.new(rect.x, ROOF + 0.4, rect.z), CEILING, { CastShadow = false })
				lid(part)
				return part
			end)
		end
		local ceiling = if wells or (ship and room.kind == "Hold") then nil else block(home, "Ceiling", Vector3.new(box.w, 1, box.d), Vector3.new(box.x, ROOF + 0.4, box.z), CEILING, { CastShadow = false })
		if not ceiling then
			-- done, in pieces
		elseif style.tops or open then -- nobody sees it, but nobody jumps over the trees
			ceiling.Transparency, ceiling.CanQuery = 1, false
		else
			lid(ceiling)
			if base[Storeys.of(box.z) + 1] >= 0 then -- on every storey. Where a floor lies on top it stays whole, see over.
				table.insert(roofs, ceiling)
				roofAt[ceiling] = { x = box.x, z = box.z, w = box.w, d = box.d }
			end
		end
		local rug = if style.rugs and not (ship and Storeys.of(box.z) ~= 0) then style.rugs[room.kind] else nil
		if rug then
			local wide, deep = box.w - 7, box.d - 7
			block(home, "RugEdge", Vector3.new(wide + 0.7, 0.06, deep + 0.7), Vector3.new(box.x, -0.08, box.z), Color3.fromHex("A9803F"), { Material = Enum.Material.Metal, CanCollide = false, CanQuery = false, CastShadow = false })
			local mat = block(home, "Rug", Vector3.new(wide, 0.1, deep), Vector3.new(box.x, -0.07, box.z), Color3.fromHex(rug.color), { Material = Enum.Material.Fabric, CanCollide = false, CanQuery = false, CastShadow = false })
			if Art.known(`{rug.art}.png`) then
				cover(mat, rug, rug.high or rug.wide, { Enum.NormalId.Top })
			end
		end
		-- Every 40 studs have four lamps in the ceiling, and at most one of them still works. A chair always gets it.
		for column = 0, room.w - 1 do
			for row = 0, room.h - 1 do
				local left, top = box.x - box.w / 2 + column * Maze.Cell, box.z - box.d / 2 + row * Maze.Cell
				local roll, pick, best = lit:NextNumber(), lit:NextInteger(1, #SPOTS), math.huge
				local state = if room.kind == "Entrance" then "Exit" elseif roll < (if style.rugs and style.rugs[room.kind] then 1 elseif style.hung then 0.86 else 0.66) * working then "On" elseif roll < (if style.hung then 0.95 else 0.8) * working then "Flicker" else "Dead"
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
					if (style.rock or style.brass or style.hung) and i ~= pick then -- one lantern on a rope, and no dead ones
						continue
					end
					local at = Vector3.new(left + spot[1], (if style.tops then LAMPS - 1.8 else LAMPS - 0.02 - (style.hung or 0)) - style.lamp.Y / 2, top + spot[2])
					if open then
						at = Vector3.new(at.X, 12, at.Z)
						ShipHall.String(home, block, left, at.Z, column == 0, column == room.w - 1)
					elseif style.hung then
						BaggageHall.Shade(home, at + Vector3.yAxis * (if style.round then 0.5 else 0), ROOF - 0.1, block, if style.round then PoolHall.Brass else TRIM)
					end
					if style.tops and i % 2 == 1 then
						block(home, "Wire", Vector3.new(Maze.Cell, 0.12, 0.12), Vector3.new(left + Maze.Cell / 2, HIGH - 1.75, top + spot[2]), GONE, LOOSE)
					end
					local faint = i ~= pick and style.panels ~= nil and state ~= "Dead" and lit:NextNumber() < style.panels * working
					local panel = block(home, if i == pick then "Lamp" else "DeadLamp", style.lamp, at, if i == pick or faint then BULB else DEAD, { Material = if i == pick or faint then Enum.Material.Neon else Enum.Material.SmoothPlastic, CanCollide = false, CanQuery = false, CastShadow = false, Shape = if style.round then Enum.PartType.Ball else nil })
					if style.brass then
						block(home, "LampCap", style.lamp + Vector3.new(0.9, 0, 0.9), at + Vector3.yAxis * 0.12, TRIM, { Material = Enum.Material.Metal, CanCollide = false, CanQuery = false, CastShadow = false })
					end
					if HIGH > LAMPS and i == pick and not style.hung then
						block(home, "Rod", Vector3.new(0.18, HIGH - LAMPS, 0.18), Vector3.new(at.X, (HIGH + LAMPS) / 2, at.Z), GONE, LOOSE)
					end
					if faint then -- glows, but hardly lights the floor
						local light = Instance.new("SurfaceLight")
						light.Face, light.Range, light.Angle, light.Brightness, light.Color, light.Shadows, light.Parent = Enum.NormalId.Bottom, math.min(REACH, LAMPS * 2), 130, 0.7, GLOW, false, panel
						panel:SetAttribute("Off", if style.off then DEAD else nil)
						panel:SetAttribute("State", if lit:NextNumber() < 0.2 then "Flicker" else "On")
						CollectionService:AddTag(panel, "ShopLamp")
					end
					if i == pick then
						lamp = panel
					end
				end
				if style.rock then -- a lantern lights the vault too
					for _, y in { -0.95, 0.95 } do
						block(home, "LampCap", Vector3.new(1.8, 0.3, 1.8), Vector3.new(left + SPOTS[pick][1], LAMPS - 0.02 - style.lamp.Y / 2 + y, top + SPOTS[pick][2]), GONE, LOOSE)
					end
					local light = Instance.new("PointLight")
					light.Range, light.Brightness, light.Color, light.Shadows, light.Parent = 36, 0.95, Color3.fromHex("FFC387"), false, lamp
				else
					local light = Instance.new("SurfaceLight")
					light.Face, light.Range, light.Angle, light.Brightness, light.Color, light.Shadows, light.Parent = Enum.NormalId.Bottom, REACH, 140, if under then 2.2 else 1.5, GLOW, false, lamp
					if style.hung then
						light.Range, light.Angle, light.Brightness = math.min(REACH, 37), 125, 2.8
					end
				end
				lamp:SetAttribute("State", state)
				lamp:SetAttribute("Off", if style.off then DEAD else nil)
				CollectionService:AddTag(lamp, "ShopLamp")
			end
		end
	end

	-- Walls with a skirting board. Loose walls inside the rooms are the same, so nobody can tell them apart.
	local function wall(parent: Instance, rect: Maze.Rect, tall: number?): Part
		local high = tall or HIGH
		local HIGH, ROOF = if rect.z > 390 then UPPER else HIGH, if rect.z > 390 then UPPER else ROOF
		local alongX = rect.w >= rect.d
		local part = block(parent, "Wall", Vector3.new(rect.w, high, rect.d), Vector3.new(rect.x, high / 2 - 0.1, rect.z), EDGE)
		paper(part, alongX, high)
		if style.rock then
			return part
		end
		block(part, "Skirting", Vector3.new(rect.w + 0.24, 0.9, rect.d + 0.24), Vector3.new(rect.x, 0.35, rect.z), TRIM, LOOSE)
		if HIGH > LAMPS then
			block(part, "Beam", Vector3.new(rect.w + 0.4, 0.8, rect.d + 0.4), Vector3.new(rect.x, LAMPS, rect.z), TRIM, LOOSE)
		elseif ROOF > high then -- under the open sky nobody lands on top of a wall
			block(part, "Air", Vector3.new(rect.w, ROOF - high, rect.d), Vector3.new(rect.x, (ROOF + high) / 2, rect.z), EDGE, { Transparency = 1, CanQuery = false, CastShadow = false })
		end
		return part
	end
	local net = (plan :: any).belts -- the airport has them, and one piece of its outer wall is glass
	local window = if net then Airport.window(plan, Maze.Half) else nil
	-- A wall or the piece over an opening, where a slide may go through it.
	local function slid(name: string, rect: Maze.Rect, from: number, to: number)
		for _, one in PoolHall.around(pool, rect, from, to) do
			local part = block(shell, name, Vector3.new(one.rect.w, one.to - one.from, one.rect.d), Vector3.new(one.rect.x, (one.from + one.to) / 2 - 0.1, one.rect.z), EDGE)
			paper(part, rect.w >= rect.d, one.to - one.from)
			if one.from == 0 then
				block(part, "Skirting", Vector3.new(one.rect.w + 0.24, 0.9, one.rect.d + 0.24), Vector3.new(one.rect.x, 0.35, one.rect.z), TRIM, LOOSE)
			end
		end
	end
	local function inside(x: number, z: number): any -- the room at this point of the map
		for _, room in if ship then plan.rooms else {} do
			if math.abs(x - room.box.x) < room.box.w / 2 and math.abs(z - room.box.z) < room.box.d / 2 and room.kind ~= "Stairs" then
				return room
			end
		end
		return nil
	end
	for _, rect in plan.walls do
		if sky(rect.z) and not (rect :: any).well then
			wall(shell, rect, ShipHall.wall(rect, inside, UPPER))
		elseif pool and not (rect :: any).well and rect.z > 1 and rect.z < 390 then
			slid("Wall", rect, 0, HIGH)
		elseif window and rect == window.wall then
			BaggageHall.Window(shell, rect, window.side, high(rect.z), { place = place, block = block, paper = paper }, { edge = EDGE, trim = TRIM })
		elseif not (rect :: any).well then
			wall(shell, rect, if rect.z < 0 then DOCK else high(rect.z))
		end
	end
	local tops: { any } = {} -- what stands on the walls where there is no roof. Each is a Thing of its own, so it can be knocked off.
	for _, rect in if style.tops then plan.walls else {} do
		local long, alongX = math.max(rect.w, rect.d), rect.w >= rect.d
		local count = math.max(1, math.round(long / 14))
		for i = 1, count do
			local off = (i - 0.5) * long / count - long / 2
			local at = Vector3.new(rect.x + (if alongX then off else 0), (if rect.z < 0 then DOCK else HIGH) - 1.4, rect.z + (if alongX then 0 else off))
			local kinds = style.tops :: { string }
			local kind, home = kinds[random:NextInteger(1, #kinds)], Instance.new("Folder")
			home.Name, home.Parent = "Thing", shell
			ShopDress.Put(home, kind, place(at) * CFrame.Angles(0, (if alongX then 0 else math.pi / 2) + random:NextInteger(0, 1) * math.pi, 0), Vector3.new(long / count / 14, random:NextNumber(0.8, 1.15), 1), true)
			table.insert(tops, { home = home, kind = kind, x = at.X, y = at.Y, z = at.Z, long = long / count, alongX = alongX })
		end
	end
	local niche = Maze.Niche
	ground(block(shell, "Floor", Vector3.new(niche.w, 1, niche.d), Vector3.new(0, -0.6, -niche.d / 2), if style.soft then TRIM else FLOOR, { Material = if style.soft then Enum.Material.Fabric else Enum.Material.SmoothPlastic }))
	paper(block(shell, "Lintel", Vector3.new(niche.w, DOCK - HIGH, 1), Vector3.new(0, (DOCK + HIGH) / 2 - 0.1, 0), WALL), true)
	block(shell, "Lid", Vector3.new(Maze.Half * 2 + 2, 1, niche.d + 2), Vector3.new(0, 40, -niche.d / 2), WALL, { Transparency = 1, CanQuery = false, CastShadow = false })

	for _, link in plan.links do
		local from, alongX, HIGH = (OPEN :: any)[link.kind], link.along == "X", high(link.z)
		if pool and link.z < 390 then
			slid("Lintel", { x = link.x, z = link.z, w = if alongX then link.width else 1, d = if alongX then 1 else link.width }, from, HIGH)
		elseif sky(link.z) and plan.rooms[link.a].kind ~= "Gallery" and plan.rooms[link.b].kind ~= "Gallery" and plan.rooms[link.a].kind ~= "Stairs" then -- under the open sky
			local to = math.max(from + 0.5, ShipHall.Bulkhead)
			paper(block(shell, "Lintel", flat(alongX, link.width, to - from, 1), Vector3.new(link.x, (from + to) / 2 - 0.1, link.z), EDGE), alongX)
			block(shell, "Air", flat(alongX, link.width, HIGH - to, 1), Vector3.new(link.x, (HIGH + to) / 2, link.z), EDGE, { Transparency = 1, CanQuery = false, CastShadow = false })
		else
			paper(block(shell, "Lintel", flat(alongX, link.width, HIGH - from, 1), Vector3.new(link.x, (from + HIGH) / 2 - 0.1, link.z), EDGE), alongX)
		end
		if HIGH > LAMPS and not style.rock then
			block(shell, "Beam", flat(alongX, link.width, 0.8, 1.4), Vector3.new(link.x, LAMPS, link.z), TRIM, LOOSE)
		end
		if ship and link.kind == "Wide" and ShopDress.Has("ShipDoorPost") and ShopDress.Has("ShipDoorBeam") then -- the riveted cream frame of the ship
			for _, side in { -1, 1 } do -- its model has the opening along +X, and the map runs mirrored along X
				local spot = Vector3.new(link.x, -0.1, link.z) + (if alongX then Vector3.xAxis else Vector3.zAxis) * side * link.width / 2
				local turn = if alongX then (if side > 0 then 0 else math.pi) else side * math.pi / 2
				ShopDress.Put(shell, "ShipDoorPost", place(spot) * CFrame.Angles(0, turn, 0), Vector3.new(1, from / 13, 1), true)
			end
			ShopDress.Put(shell, "ShipDoorBeam", place(Vector3.new(link.x, from - 0.1, link.z)) * CFrame.Angles(0, if alongX then 0 else math.pi / 2, 0), Vector3.new(link.width / 26, 1, 1), true)
		elseif style.stone and link.kind == "Wide" then -- posts, a cornice and a keystone round every wide opening
			local tone = Color3.fromHex(style.stone)
			for _, side in { -1, 1 } do
				local off = side * (link.width / 2 - 0.35)
				local spot = Vector3.new(link.x + (if alongX then off else 0), 0, link.z + (if alongX then 0 else off))
				block(shell, "Post", flat(alongX, 0.9, from, 1.7), spot + Vector3.yAxis * (from / 2 - 0.1), tone, LOOSE)
				block(shell, "Post", flat(alongX, 1.3, 0.7, 2.1), spot + Vector3.yAxis * 0.25, TRIM, LOOSE)
				block(shell, "Post", flat(alongX, 1.3, 0.6, 2.1), spot + Vector3.yAxis * (from - 1), TRIM, LOOSE)
			end
			block(shell, "Post", flat(alongX, link.width + 0.6, 0.8, 1.9), Vector3.new(link.x, from + 0.1, link.z), tone, LOOSE)
			block(shell, "Post", flat(alongX, 1.6, 1.5, 2.2), Vector3.new(link.x, from + 0.25, link.z), TRIM, LOOSE)
		end
		local shut = false -- the frame of a guest room is a model, see HotelActs
		for _, lock in if ShopDress.Has("GuestDoor") then (plan :: any).locks or {} else {} do
			shut = shut or (lock.x == link.x and lock.z == link.z)
		end
		if link.kind == "Door" and not shut then -- too narrow for anything that hunts
			local glow = { Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, CastShadow = false }
			for _, side in { -1, 1 } do
				local off = side * (link.width / 2 - 0.12)
				block(shell, "Frame", flat(alongX, 0.24, from, 1.3), Vector3.new(link.x + (if alongX then off else 0), from / 2 - 0.1, link.z + (if alongX then 0 else off)), FRAME, glow)
			end
			block(shell, "Frame", flat(alongX, link.width, 0.24, 1.3), Vector3.new(link.x, from - 0.22, link.z), FRAME, glow)
		end
	end

	-- The stairwells: two tall walls, a ceiling over the upper end, a ramp to walk on and a flight of stairs over it.
	for _, stair in stairs do
		local home, room = places[stair.room], plan.rooms[stair.room]
		local from, to = base[stair.from + 1], base[stair.to + 1]
		local z0, alongX = stair.z - stair.from * Storeys.Shift, stair.dx == 0
		local highFrom, highTo = high(room.box.z), if stair.to == 0 then HIGH else UPPER
		local low, top = math.min(from, to), math.max(from + highFrom, to + highTo)
		local WIDE = Storeys.Wide
		-- along: from the middle towards the end, aside: to one side
		local function put(name: string, wide: number, tall: number, long: number, aside: number, y: number, along: number, color: Color3, props: { [string]: any }?): Part
			local part = Instance.new("Part")
			part.Name, part.Anchored, part.Material, part.Color = name, true, Enum.Material.SmoothPlastic, color
			part.Size = if alongX then Vector3.new(wide, tall, long) else Vector3.new(long, tall, wide)
			part.CFrame = threshold * CFrame.new(-(stair.x + stair.dx * along + stair.dz * aside), y, z0 + stair.dz * along + stair.dx * aside)
			for key, value in props or {} :: { [string]: any } do
				(part :: any)[key] = value
			end
			part.Parent = home
			return part
		end
		for _, side in { -1, 1 } do
			local part = put("Wall", 1, top - low, 39, side * (WIDE + 1) / 2, (top + low) / 2 - 0.1, 0, EDGE)
			paper(part, not alongX, top - low)
			if not style.rock then -- a line that climbs with the steps
				local long = math.sqrt(32 ^ 2 + (to - from) ^ 2)
				local rail = put("Rail", 0.3, 0.9, long, side * (WIDE / 2 - 0.1), (from + to) / 2 + 3.4, 0, TRIM, LOOSE)
				rail.CFrame *= if alongX then CFrame.Angles(-math.atan2(to - from, 32) * stair.dz, 0, 0) else CFrame.Angles(0, 0, -math.atan2(to - from, 32) * stair.dx)
			end
		end
		-- Both ends are walls already where a storey has its room there. What is left over them is closed here.
		local function fill(along: number, gaps: { { number } })
			table.sort(gaps, function(a, b)
				return a[1] < b[1]
			end)
			local at = low
			table.insert(gaps, { top, top })
			for _, gap in gaps do
				if gap[1] - at > 0.3 then
					paper(put("Wall", WIDE, gap[1] - at, 1, 0, (gap[1] + at) / 2 - 0.1, along, EDGE), alongX, gap[1] - at)
				end
				at = math.max(at, gap[2])
			end
		end
		fill(-20, { { from, from + highFrom } })
		fill(20, if stair.solid then { { to, to + highTo } } else { { to, to + highTo }, { from, from + highFrom } })
		cover(put("Ceiling", WIDE + 2, 1, 40, 0, top + 0.4, 0, CEILING, { CastShadow = false }), style.ceiling, style.ceiling.high or style.ceiling.wide, { Enum.NormalId.Bottom })
		for _, one in { { -18, from }, { 18, to } } do
			ground(put("Floor", WIDE, 1, 4, 0, one[2] - 0.6, one[1], FLOOR))
		end
		local flight = `Flight{FLIGHTS[id] or id}`
		local ready = ShopDress.Has(flight)
		local ramp = put("Ramp", WIDE, 1, math.sqrt(32 ^ 2 + (to - from) ^ 2) + 0.6, 0, (from + to) / 2, 0, if ready then EDGE else TRIM, { Transparency = if ready then 1 else 0, CastShadow = not ready })
		ramp.CFrame *= if alongX then CFrame.Angles(-math.atan2(to - from, 32) * stair.dz, 0, 0) else CFrame.Angles(0, 0, -math.atan2(to - from, 32) * stair.dx)
		ramp.CFrame *= CFrame.new(0, -0.5 + (if ready then 0.3 else 0), 0)
		if ready then -- its lowest step looks along +Z
			local way = if to > from then -1 else 1
			ShopDress.Put(home, flight, threshold * CFrame.new(-stair.x, low - 0.1, z0) * CFrame.Angles(0, math.atan2(-stair.dx * way, stair.dz * way), 0), Vector3.new(1, math.abs(to - from) / 18, 1))
		end
		for _, one in { { -8, from + math.max(0, to - from) * 0.25 + LAMPS * 0.8 }, { 12, to + math.max(0, from - to) * 0.2 + LAMPS * 0.8 } } do
			local lamp = put("Lamp", 1.2, 0.5, 4, 0, math.min(one[2], top - 0.4), one[1], BULB, { Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, CastShadow = false })
			put("Rod", 0.18, top - lamp.Position.Y + threshold.Y, 0.18, 0, (top + lamp.Position.Y - threshold.Y) / 2, one[1], GONE, LOOSE)
			local light = Instance.new("PointLight")
			light.Range, light.Brightness, light.Color, light.Shadows, light.Parent = 24, 1.1, GLOW, false, lamp
			lamp:SetAttribute("State", "On")
			lamp:SetAttribute("Off", if style.off then DEAD else nil)
			CollectionService:AddTag(lamp, "ShopLamp")
		end
		local plate = put("Exit", 7, 1.5, 0.3, 0, if style.rock then from + 8.6 else from + math.min(OPEN.Wide + 1.1, high(stair.z) - 0.95), if style.rock then -18.4 else -20.8, TRIM, LOOSE) -- rock grows over whatever hangs in front of it
		for _, face in if alongX then { Enum.NormalId.Front, Enum.NormalId.Back } else { Enum.NormalId.Left, Enum.NormalId.Right } do
			sign(plate, face, if to > from then "UPSTAIRS" else "DOWNSTAIRS", PAPER)
		end
	end

	-- Mint means this way out, as everywhere: over the doorway, and beside it where there is a choice. The name of the next room hangs on
	-- the other side, see below.
	local function named(link: any): number
		local side = if (link.x + link.z) % 80 == 0 then 1 else -1
		return if net then math.sign(Airport.beside(net, link, (link.width / 2 + 3.4) * side)) else side
	end
	local signs = Signs.list(plan, { open = OPEN :: any, high = high, stone = style.stone ~= nil }, if style.names and theme then named else nil)
	for _, mark in signs do
		SignBoard.hang(mark, Signs.look(id), places[mark.room], block, function(way: Vector3): Vector3
			return threshold:VectorToWorldSpace(Vector3.new(-way.X, 0, way.Z))
		end, if mark.kind == "Door" then style.exit else nil)
		keep(Vector3.new(mark.x - mark.toX * 2, mark.y, mark.z - mark.toZ * 2), 4.5)
	end

	-- Beside an opening stands what is behind it. Passages have no name.
	if style.names and theme then
		for _, link in plan.links do
			local alongX = link.along == "X"
			if net and (plan.rooms[link.a].kind == "Gate" or plan.rooms[link.b].kind == "Gate") then
				continue -- a gate has its picture instead
			end
			for from, to in { [link.a] = link.b, [link.b] = link.a } do
				local here, there = plan.rooms[from], plan.rooms[to]
				if there.kind ~= "Corridor" and there.kind ~= "Stairs" and here.kind ~= "Stairs" and to ~= 1 then
					local out = if alongX then Vector3.new(0, 0, math.sign(here.box.z - link.z)) else Vector3.new(math.sign(here.box.x - link.x), 0, 0)
					if out.Magnitude < 0.5 then -- a long room: ask on which side of the wall it lies
						continue
					end
					local side = (link.width / 2 + 3.4) * (if (link.x + link.z) % 80 == 0 then 1 else -1)
					local axis, y = if alongX then Vector3.xAxis else Vector3.zAxis, 8.6
					if net then
						side = Airport.beside(net, link, side)
						y = if side == 0 then (OPEN :: any)[link.kind] + 2.3 else y -- over the sign of the way out
					end
					local plate = block(places[from], "Exit", flat(alongX, 5.4, 1.2, 0.2), Vector3.new(link.x, y, link.z) + axis * side + out * 0.62, TRIM, LOOSE)
					keep(Vector3.new(link.x, y, link.z) + axis * side + out * 3, 4.8)
					local face = if alongX then (if out.Z > 0 then Enum.NormalId.Back else Enum.NormalId.Front) else (if out.X > 0 then Enum.NormalId.Left else Enum.NormalId.Right)
					sign(plate, face, (there :: any).name or theme.rooms[there.kind].name, PAPER)
				end
			end
		end
	end

	-- A find has its name beside every way in, also where the other rooms have none.
	for _, one in (plan :: any).finds or {} do
		for _, link in if one.thing and not (style.names and theme) then plan.links else {} do
			if link.a ~= one.room and link.b ~= one.room then
				continue
			end
			local alongX, box = link.along == "X", plan.rooms[one.room].box
			local out = if alongX then Vector3.new(0, 0, if link.z > box.z then 1 else -1) else Vector3.new(if link.x > box.x then 1 else -1, 0, 0)
			local plate = block(places[if link.a == one.room then link.b else link.a], "Exit", flat(alongX, 5.4, 1.2, 0.2), Vector3.new(link.x, 8.6, link.z) + (if alongX then Vector3.xAxis else Vector3.zAxis) * (link.width / 2 + 3.4) + out * 0.62, TRIM, LOOSE)
			sign(plate, if alongX then (if out.Z > 0 then Enum.NormalId.Back else Enum.NormalId.Front) else (if out.X > 0 then Enum.NormalId.Left else Enum.NormalId.Right), (plan.rooms[one.room] :: any).name, PAPER)
		end
	end

	-- Furniture. Everything that belongs to one piece sits in one folder, so it can be smashed, see SmashService.
	local homes: { Folder } = {}
	for i, thing in plan.things do
		local home, look = Instance.new("Folder"), if thing.kind ~= "Pillar" and (theme or string.sub(thing.kind, 1, 4) == "Find") then { color = Furniture.List[thing.kind].color, models = { thing.kind } } else LOOKS[thing.kind]
		home.Name, home.Parent, homes[i] = "Thing", places[thing.room], home
		local model = if #look.models > 0 then look.models[random:NextInteger(1, #look.models)] else nil
		local ready = model ~= nil and ShopDress.Has(model)
		local row = if theme then Furniture.List[thing.kind] else nil
		if thing.kind == "PoolBasin" or (row and row.built) then
			continue -- only a place in the plan, see PoolHall and ShipHall
		end
		if thing.kind == "PictureWall" and theme then -- a piece of wall with a painting on both sides
			local wide = thing.w > thing.d
			local board = block(home, thing.kind, Vector3.new(if wide then 14 else 1.4, 11, if wide then 1.4 else 14), Vector3.new(thing.x, 5.4, thing.z), EDGE)
			paper(board, wide, 11)
			block(home, "Skirting", board.Size * Vector3.new(1, 0, 1) + Vector3.new(0.24, 0.9, 0.24), Vector3.new(thing.x, 0.35, thing.z), TRIM, LOOSE)
			block(home, "Skirting", board.Size * Vector3.new(1, 0, 1) + Vector3.new(0.3, 0.5, 0.3), Vector3.new(thing.x, 11, thing.z), TRIM, LOOSE)
			for _, side in { -1, 1 } do
				local out = if wide then Vector3.new(0, 0, side) else Vector3.new(side, 0, 0)
				Great.Paint(home, "PaintingLarge", place(Vector3.new(thing.x, 2.6, thing.z) + out) * CFrame.Angles(0, math.atan2(-out.X, out.Z), 0), random)
			end
			continue
		elseif row and row.solids and #row.solids > 0 and thing.turn and (ready or (theme :: any).standIn or row.stand) then -- several boxes, so that people can climb it or walk under it
			local at = place(Vector3.new(thing.x, -0.1, thing.z)) * CFrame.Angles(0, thing.turn, 0)
			local first: Part? = nil
			for i, solid in row.solids do
				local box = block(home, if i == 1 then thing.kind else "Solid", Vector3.new(solid[4], solid[5], solid[6]), Vector3.zero, if ready then EDGE else Color3.fromHex(row.color), { Transparency = if ready then 1 else 0, CastShadow = not ready })
				box.CFrame = at * CFrame.new(solid[1], solid[2], solid[3]) * CFrame.Angles(math.rad(solid[7] or 0), 0, math.rad(solid[8] or 0))
				first = first or box
			end
			if row.stand and not ready and first then
				HallBuild.Label(first, thing.kind)
			end
			ShopDress.Put(home, thing.kind, at)
			local glow = Furniture.Glows[thing.kind]
			if glow and first then
				local shine = Instance.new("PointLight")
				shine.Color, shine.Range, shine.Brightness, shine.Shadows, shine.Parent = Color3.fromHex(glow[1]), glow[2], glow[3], false, first
			end
			continue
		end
		local core = block(home, thing.kind, Vector3.new(thing.w, if thing.kind == "Pillar" then HIGH else thing.h, thing.d), Vector3.new(thing.x, (if thing.kind == "Pillar" then HIGH else thing.h) / 2 - 0.1, thing.z), if thing.kind == "Pillar" then EDGE else Color3.fromHex(look.color), { Transparency = if ready then 1 else 0, CastShadow = not ready })
		local glow = if theme then Furniture.Glows[thing.kind] else nil
		if glow then
			local shine = Instance.new("PointLight")
			shine.Color, shine.Range, shine.Brightness, shine.Shadows, shine.Parent = Color3.fromHex(glow[1]), glow[2], glow[3], false, core
		end
		if thing.kind == "Pillar" or thing.kind == "HalfWall" then
			paper(core, true, core.Size.Y)
			paper(core, false, core.Size.Y)
			block(core, "Skirting", Vector3.new(thing.w + 0.24, 0.9, thing.d + 0.24), Vector3.new(thing.x, 0.35, thing.z), TRIM, LOOSE)
		elseif ready and not (lake and thing.kind == "LakeWater" and thing.room == lake.room) then
			local room, across = plan.rooms[thing.room], thing.d > thing.w
			local toMiddle = if across then thing.x - room.box.x else room.box.z - thing.z -- the map runs mirrored along X
			local turn = (if across then math.pi / 2 else 0) + (if toMiddle < 0 then HALF_TURN else 0)
			if thing.turn then
				turn = thing.turn
			elseif thing.w == thing.d then
				turn = random:NextInteger(0, 3) * math.pi / 2 + (if thing.kind == "Chair" then random:NextNumber(-0.4, 0.4) else 0)
			end
			ShopDress.Put(home, if thing.kind == "Chair" and room.kind == "Waiting" then "WaitingChair" else model :: string, place(Vector3.new(thing.x, -0.1, thing.z)) * CFrame.Angles(0, turn, 0))
		end
	end
	if hall and hall.dress then
		hall.dress(homes, plan)
	end
	local function shut(room: number): boolean -- behind a locked door, where nothing hunts, loot and feed are not wanted
		return (plan.rooms[room] :: any).locked == true
	end
	for i, spot in plan.food do
		if shut(spot.room) then
			continue
		end
		local at, feed = Vector3.new(spot.x, -0.1, spot.z), "Feed"
		if ship and Storeys.of(spot.z) ~= ship.lower and ShopDress.Has("ShipPartyLitter") and ShopDress.Has("ShipDeckLitter") then -- a sack of corn belongs in the hold. Elsewhere there was a party
			feed = if i % 2 == 0 then "ShipDeckLitter" else "ShipPartyLitter"
		end
		if ShopDress.Has(feed) then
			ShopDress.Put(places[spot.room], feed, place(at) * CFrame.Angles(0, random:NextNumber(0, 6.28), 0))
		else
			block(places[spot.room], "Food", Vector3.new(3, 0.4, 3), at, Color3.fromHex("F7D038"), LOOSE)
		end
	end

	local belts = if net then BaggageHall.Belts(folder, net, HIGH, { place = place, block = block, paper = paper }, { edge = EDGE }) else nil
	if net and hall then
		hall.height = BaggageHall.Height(net)
	end

	local fitted = if ship then ShipHall.Fit(folder, plan, homes, hall, { place = place, block = block }, { edge = EDGE, trim = TRIM, glow = GLOW, ceiling = CEILING, bulb = BULB }) else nil
	local bath = if pool then PoolHall.Water(folder, plan, homes, { place = place, block = block, ground = ground, sign = sign }, { edge = EDGE, trim = TRIM, glow = GLOW }) else nil
	if bath and hall then
		hall.height = bath.height
		if bath.top then -- the highest board of the tower comes off when a wall or the roof beside it does
			for _, thing in plan.things do
				if thing.kind == "DivingTower" then
					table.insert(tops, { home = bath.top, kind = "TowerTop", x = thing.x, y = 36, z = thing.z, long = 10, alongX = true })
				end
			end
		end
	end

	-- Water that nobody mopped up. Only a stain, nobody slips on it.
	for _, room in plan.rooms do
		if room.wide and room.id > 1 and room.kind ~= "Stairs" and random:NextNumber() < (style.puddles or 0) then
			local x, z = room.box.x + random:NextInteger(-9, 9), room.box.z + random:NextInteger(-9, 9)
			local clear = not (pool and Pool.near(pool, x, z, 9))
			for _, list in { plan.things, plan.walls } :: { { any } } do
				for _, item in list do
					clear = clear and (math.abs(item.x - x) > item.w / 2 + 7 or math.abs(item.z - z) > item.d / 2 + 7)
				end
			end
			if clear then
				local wide = random:NextInteger(12, 18)
				local pool = block(places[room.id], "Puddle", Vector3.new(wide, 0.05, wide * 0.8), Vector3.new(x, -0.08, z), INK, { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false })
				local art = Instance.new("Decal")
				art.Texture, art.Face, art.Color3, art.Parent = Art.of("OfficeSurfacePuddle.png"), Enum.NormalId.Top, WALL, pool
				if random:NextNumber() < 0.5 then
					ShopDress.Put(places[room.id], "WetSpotSign", place(Vector3.new(x + 5, -0.1, z + 5)) * CFrame.Angles(0, random:NextNumber(0, 6.28), 0), nil, true)
				end
			end
		end
	end

	local gate = nil :: ((Instance, Maze.Rect) -> Instance)?
	if theme and theme.levers then
		-- Bars that come down in an opening. What stops everybody is one block, the bars are for the eyes. Clients let them drop.
		gate = function(parent: Instance, rect: Maze.Rect): Instance
			local alongX, long, from = rect.w >= rect.d, math.max(rect.w, rect.d), if math.max(rect.w, rect.d) > 10 then OPEN.Wide else OPEN.Door
			local home = Instance.new("Folder")
			home.Name = "Gate"
			block(home, "Stop", flat(alongX, long, from, 1), Vector3.new(rect.x, from / 2 - 0.1, rect.z), TRIM, { Transparency = 1 })
			local function bar(at: number, wide: number, high: number, y: number, color: Color3)
				block(home, "Bar", flat(alongX, wide, high, if high > 2 then 0.45 else 0.6), Vector3.new(rect.x + (if alongX then at else 0), y, rect.z + (if alongX then 0 else at)), color, { CanCollide = false, CanQuery = false, Material = Enum.Material.Metal })
			end
			local count = math.max(2, math.floor(long / 1.9))
			for i = 1, count do
				bar(-long / 2 + (i - 0.5) * long / count, 0.45, from, from / 2 - 0.1, EDGE:Lerp(INK, 0.45))
			end
			for _, y in { 0.5, from * 0.5, from - 0.6 } do
				bar(0, long, 0.8, y, TRIM)
			end
			CollectionService:AddTag(home, "PlaceGate")
			home.Parent = parent
			return home
		end
	elseif ship then
		gate = function(parent: Instance, rect: Maze.Rect): Instance
			return ShipHall.Gate(parent, rect, if math.max(rect.w, rect.d) > 10 then OPEN.Wide else OPEN.Door, block)
		end
	end

	-- What only this place has. PlaceService makes it work.
	local gadgets: { any } = {}
	for i, one in Gadgets.place(id, plan, layout, plan.seed) do
		local out = Vector3.new(one.outX, 0, one.outZ)
		local face = CFrame.Angles(0, math.atan2(-one.outX, one.outZ), 0)
		local on: BasePart
		if one.thing then
			on = homes[one.thing]:FindFirstChild(plan.things[one.thing].kind) :: BasePart
		else
			local size, model, y = Vector3.new(1.8, 3.4, 1.4), "CellLever", 4.4
			if one.kind == "Call" then
				size, model = Vector3.new(1.6, 2.2, 0.6), "CallButton"
			elseif one.kind == "Painting" then
				size, model, y = Vector3.new(5, 8, 0.5), "SecretPainting", 4.6
			elseif one.kind == "Fuse" then
				size, model, y = Vector3.new(2.4, 3.4, 0.9), "FuseBox", 4.6
			end
			local ready = ShopDress.Has(model)
			on = block(places[one.room], one.kind, size, Vector3.new(one.x, y, one.z) + out * size.Z / 2, if one.kind == "Painting" then TRIM else MINT, { Transparency = if ready then 1 else 0, CanCollide = false, CanQuery = false })
			on.CFrame = CFrame.new(on.Position) * threshold.Rotation * face
			if ready then
				ShopDress.Put(on, model, place(Vector3.new(one.x, y, one.z) + out * 0.02) * face, nil, true)
			end
		end
		on:SetAttribute("Gadget", one.kind) -- clients light it, see PlaceController
		CollectionService:AddTag(on, "PlaceGadget")
		keep(Vector3.new(one.x, 4, one.z) + out * 2, 5)
		gadgets[i] = { part = on, at = one, stand = place(Vector3.new(one.x, 0, one.z) + out * 3) * face, name = if theme then theme.rooms[plan.rooms[one.room].kind].name else "" }
	end

	-- A few things on long walls.
	for _, rect in plan.walls do
		if rect.z > 1 and not (rect :: any).well and not (window and rect == window.wall) and math.max(rect.w, rect.d) >= 20 and random:NextNumber() < (style.full or if theme then 0.4 else 0.22) then
			local alongX, side = rect.w > rect.d, if random:NextInteger(0, 1) == 1 then 1 else -1
			local name = style.hang[random:NextInteger(1, #style.hang)]
			if sky(rect.z) then -- the open deck: nothing hangs over a low wall, and nobody hangs pictures in the rain
				if ShipHall.wall(rect, inside, UPPER) < ShipHall.Bulkhead then
					continue
				end
				name = if string.find(name, "^Painting") or name == "WallClock" then "LifeRing" else name
			elseif ship and Storeys.of(rect.z) ~= 0 and string.find(name, "^Painting") then
				name = "BrassWallLamp"
			end
			local off = random:NextNumber(-0.3, 0.3) * math.max(rect.w, rect.d)
			local into = if alongX then Vector3.new(0, 0, side) else Vector3.new(side, 0, 0)
			local at = Vector3.new(rect.x + (if alongX then off else 0), style.at[name], rect.z + (if alongX then 0 else off)) + into * 0.51
			local free = ShopDress.Has(name)
			for _, one in gadgets do
				free = free and (one.at.thing ~= nil or math.abs(one.at.x - at.X) + math.abs(one.at.z - at.Z) > 6)
			end
			for _, thing in if theme then plan.things else {} do -- not behind a cupboard
				free = free and not (thing.h > style.at[name] - 1.5 and math.abs(thing.x - at.X) < thing.w / 2 + 1.5 and math.abs(thing.z - at.Z) < thing.d / 2 + 1.5)
			end
			if not free then
				continue
			end
			local face = place(at) * CFrame.Angles(0, math.atan2(-into.X, into.Z), 0)
			if string.find(name, "^Painting") then
				Great.Paint(shell, name, face * CFrame.new(0, 0, 0.25), random)
			elseif name == "BrassWallLamp" then
				ShopDress.Put(shell, name, face * CFrame.new(0, 0, 1.45), nil, true)
				local bulb = block(shell, "Bulb", Vector3.one * 0.9, at + into * 2.2 + Vector3.yAxis * 0.45, BULB, { Shape = Enum.PartType.Ball, Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, CastShadow = false })
				local light = Instance.new("PointLight")
				light.Range, light.Brightness, light.Color, light.Shadows, light.Parent = 22, 0.8, GLOW, false, bulb
			elseif name == "FabricLamp" then
				ShopDress.Put(shell, name, face * CFrame.new(0, 0, 1.28), nil, true)
				local bulb = block(shell, "Bulb", Vector3.one * 0.4, at + into * 1.3 + Vector3.yAxis * 2, GLOW, { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false })
				local light = Instance.new("PointLight")
				light.Range, light.Brightness, light.Color, light.Shadows, light.Parent = 24, 0.9, GLOW, false, bulb
			else
				ShopDress.Put(shell, name, face, nil, true)
			end
			keep(at + into * 2.4, 5)
		end
	end
	mapBoard(block(shell, "MapBoard", Vector3.new(11.6, 9.4, 0.3), Vector3.new(if net and net.landing.x > 0 then -20 else 20, 6.2, Maze.Cell - 0.75), INK), plan, theme, style.map, WALL)

	local cave: Rock.Cave?
	if style.rock then
		keep(Vector3.new(20, 6.2, Maze.Cell - 3), 8)
		local cavern = table.clone(plan) :: any -- the rock is only around the caves, a mine below them has walls
		for _, name in { "rooms", "walls", "links", "things" } do
			cavern[name] = {}
			for i, one in (plan :: any)[name] do
				local z = if name == "rooms" then one.box.z else one.z
				if z < 390 and not one.well then
					cavern[name][if name == "rooms" then i else #cavern[name] + 1] = one
				end
			end
		end
		local made = Rock.Build(threshold, cavern, HIGH, OPEN :: any, clear)
		for _, stair in stairs do -- the way down goes through it
			local deep = base[stair.to + 1]
			workspace.Terrain:FillBlock(threshold * CFrame.new(-stair.x, (deep + HIGH) / 2, stair.z), Vector3.new(if stair.dx == 0 then 20 else 40, HIGH - deep + 2, if stair.dx == 0 then 40 else 20), Enum.Material.Air)
		end
		cave = made
		folder.Destroying:Once(function()
			workspace.Terrain:Clear()
		end)
		-- Dripstones, the ones of the floor turned over. They hang where the vault is high enough.
		for _, room in cavern.rooms do
			for x = if room.kind == "Stairs" then math.huge else room.box.x - room.box.w / 2 + 5, room.box.x + room.box.w / 2, 10 do
				for z = room.box.z - room.box.d / 2 + 5, room.box.z + room.box.d / 2, 10 do
					local px, pz = x + random:NextNumber(-3.5, 3.5), z + random:NextNumber(-3.5, 3.5)
					local top, long = made.roof(px, pz), random:NextNumber(0.7, 1.25)
					if random:NextNumber() < 0.5 and top - long * 10 > 10 and made.side(px, pz) > 6 and px * px + pz * pz > 900 and not (lake and (px - lake.x) ^ 2 + (pz - lake.z) ^ 2 < 200) then
						ShopDress.Put(places[room.id], if random:NextNumber() < 0.6 then "StalagmiteTall" else "StalagmiteGroup", place(Vector3.new(px, top + 1.6, pz)) * CFrame.Angles(math.pi, random:NextNumber(0, 6.28), 0), Vector3.new(1.1, long, 1.1), true)
					end
				end
			end
		end
		if lake then -- daylight falls through a hole in the roof
			local home, day = places[lake.room], Color3.fromHex("7C9C86")
			local sky = block(home, "Sky", Vector3.new(0.4, 19, 19), Vector3.new(lake.x, HIGH - 0.4, lake.z), day, { Material = Enum.Material.Neon, Shape = Enum.PartType.Cylinder, CanCollide = false, CanQuery = false, CastShadow = false })
			local water = block(home, "Water", Vector3.new(76, 0.2, 76), Vector3.new(lake.x, Rock.Water - 0.1, lake.z), Color3.fromHex("137C7E"), { Transparency = 0.25, Reflectance = 0.08, CanCollide = false, CanQuery = false, CastShadow = false })
			for i, wide in { 23, 37 } do -- clients let them drift apart, see SightsController
				local art = Instance.new("Texture")
				art.Name, art.Texture, art.Face, art.StudsPerTileU, art.StudsPerTileV = "Waves", Art.of("PlaceSurfaceTideWater.png"), Enum.NormalId.Top, wide, wide
				art.Transparency, art.ZIndex, art.Parent = if i == 1 then 0.6 else 0.74, i, water
			end
			sky.CFrame *= CFrame.Angles(0, 0, math.pi / 2)
			local spot = block(home, "Sun", Vector3.new(1, 1, 1), Vector3.new(lake.x, HIGH - 2, lake.z), day, { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false })
			local sun = Instance.new("SpotLight")
			sun.Face, sun.Angle, sun.Range, sun.Brightness, sun.Color, sun.Shadows, sun.Parent = Enum.NormalId.Bottom, 74, 56, 5, Color3.fromHex("FFF0CC"), true, spot
			for i = 1, 3 do -- shafts of light, lying a little askew
				local ends = {}
				for j, off in { Vector3.new((i - 2) * 4, HIGH - 1, 0), Vector3.new((i - 2) * 7 + 5, 0, (i - 2) * 3 + 3) } do
					local hook = Instance.new("Attachment")
					hook.Parent = spot
					hook.WorldPosition = place(Vector3.new(lake.x + off.X, off.Y, lake.z + off.Z)).Position
					ends[j] = hook
				end
				local shaft = Instance.new("Beam")
				shaft.Attachment0, shaft.Attachment1, shaft.Width0, shaft.Width1, shaft.FaceCamera = ends[1], ends[2], 4, 9, true
				shaft.Color, shaft.LightEmission, shaft.LightInfluence, shaft.Transparency = ColorSequence.new(Color3.fromHex("FFF0CC")), 1, 0, NumberSequence.new(0.86, 1)
				shaft.Parent = spot
			end
		end
	end

	if want.slick then
		Shine.set(folder, true, 0.14, 0.4)
	end

	local loot = {}
	for _, spot in plan.loot do
		if not shut(spot.room) then
			table.insert(loot, Vector3.new(spot.x, 1.1, spot.z))
		end
	end
	if hall then
		table.move(hall.loot, 1, #hall.loot, #loot + 1, loot)
	end
	Floor.set(if hall or #levels > 1 then function(x: number, z: number): number
		local k = Storeys.of(z)
		return base[k + 1] + rise(x, z) + (if ship then ShipHall.height(ship, x, z) elseif k == 0 and hall and hall.height then hall.height(x, z) else 0)
	end else nil, if #levels > 1 then function(x: number, z: number, y: number): number
		local best = nil :: number?
		local air = ship and ship.upper and ShipHall.air(ship, x, z) -- inside the gallery there is no floor, only the stairs of the ballroom
		for k = 1, #levels do -- the highest floor that is not over somebody's head
			if y >= base[k] - 0.5 and not (air and k == ship.upper + 1) and (k == 1 or covered(k, x, z) or well(k, x, z)) and (not best or base[k] > base[best]) then
				best = k
			end
		end
		return ((best or 1) - 1) * Storeys.Shift
	end else nil, if #levels > 1 then function(z: number): number
		return base[Storeys.of(z) + 1]
	end else nil)
	if hall or #levels > 1 then
		folder.Destroying:Once(function()
			Floor.set(nil)
		end)
	end
	return {
		shine = { 0.14, 0.4 },
		-- For whoever stands or lies there, so on stairs it follows the steps.
		folder = folder, place = if #stairs == 0 then place else function(at: Vector3): CFrame
			return place(at + Vector3.yAxis * rise(at.X, at.Z))
		end, loot = loot, plan = plan, layout = layout, homes = homes, roofs = roofs, roofAt = roofAt, over = if #levels > 1 then over else nil, high = high, tops = tops, open = style.tops ~= nil, top = HIGH,
		objective = { Vector3.new(plan.chicken.x, 1.5, plan.chicken.z) },
		setback = { near = Vector3.new(0, 3, 8), far = Vector3.new(0, 3, 8) },
		carve = if cave then cave.carve else nil,
		seconds = plan.seconds, lootShare = 2.5, calm = true, float = HIGH - 3,
		wall = if theme then nil else wall, -- only the offices move their walls
		bays = if hall then hall.bays else nil, whale = if hall then hall.whale else nil,
		id = id, gadgets = gadgets, gate = gate, rooms = places, hall = if hall and hall.row then hall else nil, finds = want.finds,
		pool = bath, deck = if bath then bath.deck else nil,
		ship = fitted, sky = if ship then sky else nil,
		belts = belts, arches = if net then function(link: any, index: number): Folder
			return BaggageHall.Arches(folder, link, index, { place = place, block = block })
		end else nil,
	}
end

return Rooms
