--!strict
-- Builds the open places: real ground with hills and a sky above it, from a Field plan. Gives back the same map as Rooms does, so nothing
-- else has to know the difference. Two things can be trusted here as well: mint leads home, and a mint door frame keeps hunters out.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Candy = require(ReplicatedStorage.Run.Candy)
local Bowl = require(script.Parent.Bowl)
local Cold = require(ReplicatedStorage.Run.Cold)
local Decks = require(script.Parent.Parent.Shop.Decks)
local Fair = require(script.Parent.Parent.Open.Fair)
local Field = require(script.Parent.Parent.Open.Field)
local Floor = require(script.Parent.Parent.Floor)
local Furniture = require(ReplicatedStorage.Run.Furniture)
local Lands = require(script.Parent.Parent.Open.Lands)
local Gadgets = require(script.Parent.Parent.Backrooms.Gadgets)
local MapBoard = require(script.Parent.MapBoard)
local RunText = require(ReplicatedStorage.Run.RunText)
local Secrets = require(script.Parent.Parent.Backrooms.Secrets)
local ShopDress = require(script.Parent.ShopDress)
local SignBoard = require(script.Parent.SignBoard)
local Signs = require(script.Parent.Parent.Signs)
local Upstairs = require(script.Parent.Parent.Upstairs)
local Soils = require(script.Parent.Parent.Open.Soils)
local Streets = require(script.Parent.Streets)
local Tomb = require(script.Parent.Tomb)
local SweetsBuild = require(script.Parent.Sweets)
local Vines = require(script.Parent.Vines)
local Vale = require(script.Parent.Parent.Open.Vale)
local Funland = require(script.Parent.Parent.Open.Funland)
local Rides = require(ReplicatedStorage.Run.Rides)
local RidesBuild = require(script.Parent.RidesBuild)
local Park = require(script.Parent.Parent.Open.Park)
local ZooBuild = require(script.Parent.ZooBuild)
local Jungle = require(ReplicatedStorage.Run.Jungle)
local Town = require(script.Parent.Parent.Open.Town)
local TombPlan = require(ReplicatedStorage.Run.Tomb)
local Trades = require(ReplicatedStorage.Run.Trades)
local Volcano = require(ReplicatedStorage.Run.Volcano)
local Zoo = require(ReplicatedStorage.Run.Zoo)

local Outdoors = {}

local INK, MINT, FRAME = Color3.fromHex("2A2A22"), Color3.fromHex("4FD6A0"), Color3.fromHex("2F8F68") -- neon burns brighter than its colour
local POLE, BOARD, STREAM = Color3.fromHex("6E5238"), Color3.fromHex("3E2C1E"), Color3.fromHex("235D70")
local FONT = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold)
local FEET = -0.1 -- where things stand, a hair below zero, as in every building
local MARGIN = 72 -- how far the ground goes on behind the border
local DEEP = 12 -- and how thick it is
local STEPS = 36 -- the volcano steps far down
local VOXEL = 4
local PORCH = 13.5 -- the door of a safe building, from its middle
local DOOR = 8.6
local TIDY = 0.34 -- solid cores stay this far inside the walls of a model, deeper than its cracks and joints
local ROUND = 0.8 -- and this far from its corners, which are never sharp
local FILMS = { "MONDAY, PART 2", "THE LONG MEETING", "INBOX OF DOOM", "LUNCH: THE MOVIE", "STAPLER: ORIGINS" } -- what the cinema shows
local LOOSE = { CanCollide = false, CanQuery = false, CastShadow = false }
local HOLLOW = { BigIgloo = true, BaseDome = true, SeaDome = true } -- round, so their square boxes would show
local DECKS = { BaseDome = 17 } :: { [string]: number } -- round floors of metal, this far from the middle
local PORCHES = { GingerHouse = 19, BigIgloo = 15, CaravanRed = 8.1, CaravanGreen = 8.1, ResearchHut = 11.9, SeaDome = 19.2 } :: { [string]: number } -- safe buildings whose door is further out
local ICE, DARK = Color3.fromHex("8FC4DE"), Color3.fromHex("123450")
local SHELF = Color3.fromHex("E8F0F6")

local function ease(share: number): number
	local t = math.clamp(share, 0, 1)
	return t * t * (3 - 2 * t)
end

-- How far a point is away from the land. 0 on it.
local function beyond(plan: Field.Plan, x: number, z: number): number
	local best = math.sqrt(math.max(0, math.abs(x) - 20) ^ 2 + (if z > 0 then z else math.max(0, -z - 24)) ^ 2) -- the place of the capsule
	for _, room in plan.rooms do
		local box = room.box
		local dx, dz = math.max(0, math.abs(x - box.x) - box.w / 2), math.max(0, math.abs(z - box.z) - box.d / 2)
		best = math.min(best, math.sqrt(dx * dx + dz * dz))
	end
	return best
end

local function toLine(x: number, z: number, line: { number }): number
	local dx, dz = line[3] - line[1], line[4] - line[2]
	local t = math.clamp(((x - line[1]) * dx + (z - line[2]) * dz) / math.max(1, dx * dx + dz * dz), 0, 1)
	return math.sqrt((x - line[1] - dx * t) ^ 2 + (z - line[2] - dz * t) ^ 2)
end

-- The land rises behind its border, so dunes hide where the world ends.
local function rise(plan: Field.Plan, x: number, z: number, out: number): number
	if (plan.shore and x * plan.shore.side >= plan.shore.line - 20) or (plan.volcano and z > Volcano.Back) then
		return plan.height(x, z)
	end
	if plan.land.tide and z > plan.land.deep * 40 then -- the sea floor slopes down to a dark edge
		return plan.height(x, z) - ease((z - plan.land.deep * 40) / 40) * (DEEP - 3)
	end
	return plan.height(x, z) * (1 - ease(out / 30)) + ease((out - 1) / 46) * (17 + math.noise(x / 52, z / 52, plan.seed % 97) * 20)
end

-- The ground itself. Everybody walks on it, so it is made here and not on the clients.
local function earth(threshold: CFrame, plan: Field.Plan, id: string, tomb: CFrame?)
	Soils.Load(id)
	local soil = Soils.Land[id]
	local slots: { [string]: number } = {}
	for name, one in Soils.List do
		slots[name] = one.slot
	end
	local x1, x2, z2 = -20, 20, 0
	for _, room in plan.rooms do
		x1, x2, z2 = math.min(x1, room.box.x - room.box.w / 2), math.max(x2, room.box.x + room.box.w / 2), math.max(z2, room.box.z + room.box.d / 2)
	end
	local a, b = threshold * Vector3.new(-x2 - MARGIN, 0, -24 - MARGIN), threshold * Vector3.new(-x1 + MARGIN, 0, z2 + MARGIN)
	local low = Vector3.new(math.min(a.X, b.X), threshold.Y - (if plan.volcano or plan.vale then STEPS else DEEP), math.min(a.Z, b.Z))
	local high = Vector3.new(math.max(a.X, b.X), threshold.Y + 44, math.max(a.Z, b.Z))
	local region = Region3.new(low, high):ExpandToGrid(VOXEL)
	local size = region.Size / VOXEL
	local from = region.CFrame.Position - region.Size / 2
	local wide, tall, deep = math.round(size.X), math.round(size.Y), math.round(size.Z)

	local paths = {}
	for i, home in plan.homes do
		local before = if i % 2 == 1 or i == 1 then nil else plan.homes[i - 1]
		table.insert(paths, { if before then before.x + before.outX * 22 else 0, if before then before.z + before.outZ * 22 else 4, home.x + home.outX * 22, home.z + home.outZ * 22 })
	end
	if plan.town then
		paths = {}
	elseif plan.fair then
		paths = Fair.paths(plan.rooms, plan.homes)
	elseif plan.shore or plan.stream or plan.river or plan.vale then
		paths = Field.paths(plan)
	end
	local solid, kind = table.create(wide), table.create(wide)
	for i = 1, wide do
		local columns, kinds = table.create(tall), table.create(tall)
		for j = 1, tall do
			columns[j], kinds[j] = table.create(deep), table.create(deep)
		end
		for k = 1, deep do
			local at = threshold:PointToObjectSpace(Vector3.new(from.X + (i - 0.5) * VOXEL, threshold.Y, from.Z + (k - 0.5) * VOXEL))
			local x, z = -at.X, at.Z
			local out = beyond(plan, x, z)
			local top = threshold.Y + FEET + (if plan.town then Streets.bed(plan.town, x, z) else rise(plan, x, z, out)) - (if plan.vale then Jungle.ramp(plan.vale, x, z) else 0) -- the temple brings its own floor
			if tomb then
				local under = tomb:PointToObjectSpace(Vector3.new(from.X + (i - 0.5) * VOXEL, tomb.Y, from.Z + (k - 0.5) * VOXEL))
				if math.abs(under.X) < 6 and under.Z > 0 and under.Z < 41 then
					top = math.min(top, tomb.Y - 0.6) -- the floor in front of the pyramid's door lies on this
				end
			end
			local lake, sunk = plan.lake, false
			if lake and Cold.cell(lake, x - 2, z - 2) and Cold.cell(lake, x + 2, z - 2) and Cold.cell(lake, x - 2, z + 2) and Cold.cell(lake, x + 2, z + 2) then
				top -= 5 -- the water under the ice
				sunk = true
			end
			local name = soil.rest
			local wobble = math.noise(x / 17, z / 17, 3.5) * 5
			if out + wobble > 3 or (out == 0 and beyond(plan, x + 7, z) + beyond(plan, x - 7, z) + beyond(plan, x, z + 7) + beyond(plan, x, z - 7) > 5 + wobble) then
				name = soil.edge
			else
				for _, room in plan.rooms do
					local own = soil.zones[room.kind]
					if own and math.abs(x - room.box.x) < room.box.w / 2 - 5 + wobble and math.abs(z - room.box.z) < room.box.d / 2 - 5 + wobble then
						name = own
					end
				end
				local drift = if plan.stream or plan.shore then 1.5 else 9
				local px, pz = x + math.noise(z / 24, x / 40) * drift, z + math.noise(x / 24, z / 40, 5) * drift
				for _, line in paths do
					if toLine(px, pz, line) < 3.4 then
						name = soil.path
					end
				end
			end
			local beyondIt = Soils.Beyond(id, out)
			if name == "LakeBed" and not sunk then
				name = soil.rest
			end
			name = beyondIt or name
			for _, home in if soil.bare then plan.homes else {} do
				if math.max(math.abs(x - home.x), math.abs(z - home.z)) < 20 then
					name = soil.path
					top += if home.kind == "SeaDome" and math.max(math.abs(x - home.x), math.abs(z - home.z)) < 18.5 then -0.7 else 0.35 -- over the floor of the model, so the two do not cut through each other. The dome has boards to walk on
				end
			end
			if plan.shore and plan.shore.line - x * plan.shore.side < 23 + wobble then
				name = "WetSand"
			elseif plan.stream and Field.distance(plan.stream, x, z) <= Field.Bank + 1 then
				name = soil.water or "Stream"
			elseif plan.river and Candy.near(plan.river, x, z) <= Candy.Half + 1 then
				name = soil.water
			elseif plan.vale and Jungle.down(plan.vale, x, z) > 1 then -- bare rock, and mud below
				name = if Jungle.down(plan.vale, x, z) > Jungle.Deep - 1 then soil.water else soil.edge
			end
			if plan.zoo and out == 0 then
				name = Zoo.soil(plan.zoo, x, z, math.noise(x / 23, z / 23, 7.5)) or name
			end
			if Field.bare(x, z) and z > -34 and not (soil.hills and beyondIt) then
				name = soil.path
			end
			local slot = slots[name]
			for j = 1, tall do
				columns[j][k] = math.clamp((top - 2 - (from.Y + (j - 1) * VOXEL)) / VOXEL, 0, 1) -- measured: the surface is two studs above this
				kinds[j][k] = slot
			end
		end
		solid[i], kind[i] = columns, kinds
	end
	workspace.Terrain:WriteVoxelChannels(region, VOXEL, { SolidOccupancy = solid, SolidMaterialIndex = kind })
end

export type Options = { lamps: number?, sealed: boolean?, slick: boolean?, finds: { string }?, land: string? }

function Outdoors.Build(threshold: CFrame, seed: number, options: Options?, id: string): any
	local own = if options and options.land and Lands.List[options.land] then options.land else id -- a land of its own under the name of a known place
	local layout = Field.of(own)
	local plan: Field.Plan = Secrets.add(layout.plan(seed), layout, if options then options.finds else nil, seed)
	Decks.clear(plan)
	local land, height = plan.land, plan.height
	local random = Random.new(seed + 23)
	ShopDress.Load()
	local folder = Instance.new("Folder")
	folder.Name = "ContractMap"
	folder:SetAttribute("Seed", plan.seed)
	folder:SetAttribute("Place", id)
	folder:SetAttribute("Mood", id) -- clients set the light, see MoodController
	folder:SetAttribute("Open", true) -- no roof and no walls
	local function floor(x: number, z: number): number
		return if plan.crossings and Field.onDeck(plan.crossings, x, z) then 0.25 else height(x, z)
	end
	local function place(at: Vector3): CFrame
		return threshold * CFrame.new(-at.X, at.Y + (if at.Z > 0 then floor(at.X, at.Z) else 0), at.Z)
	end
	folder:SetAttribute("FloorY", threshold.Y + FEET)
	folder:SetAttribute("Middle", threshold * CFrame.new(0, 0, layout.Half))
	if plan.shore then
		folder:SetAttribute("Shore", Vector3.new(plan.shore.side * plan.shore.line, plan.shore.sand, plan.shore.fall))
		folder:SetAttribute("Coast", threshold * CFrame.new(0, FEET, land.deep * layout.Cell / 2))
		local length, profile = land.deep * layout.Cell, {}
		folder:SetAttribute("Length", length)
		-- One byte per four studs. Clients can follow the shore without terrain raycasts.
		for z = 5, length, 10 do
			for inland = 0, length - 4, 4 do
				local x = plan.shore.side * (plan.shore.line - inland)
				local y = rise(plan, x, z, beyond(plan, x, z))
				table.insert(profile, string.char(math.clamp(math.round(y * 15) + 78, 32, 126)))
			end
		end
		folder:SetAttribute("Profile", table.concat(profile))
	end
	-- The pyramid has a floor of its own at its door, and the tomb behind it stands far beside the map, see shared/Tomb.
	local tomb: CFrame?
	local below = threshold * CFrame.new(TombPlan.Aside, 0, 260)
	for _, one in plan.pieces do
		if one.kind == "Pyramid" then
			tomb = place(Vector3.new(one.x, FEET, one.z)) * CFrame.Angles(0, one.turn, 0)
		end
	end
	Floor.set(if tomb then function(x: number, z: number): number
		local at = threshold * Vector3.new(-x, 0, z)
		local deep = below:PointToObjectSpace(at)
		local far = TombPlan.floor(deep.X, deep.Z)
		if far then
			return far
		end
		local under = (tomb :: CFrame):PointToObjectSpace(at)
		local level = TombPlan.porch(under.X, under.Z)
		return if level then (tomb :: CFrame).Y - threshold.Y + level else floor(x, z)
	end else floor)
	folder.Destroying:Once(function()
		Floor.set(nil)
		workspace.Terrain:Clear()
	end)
	earth(threshold, plan, own, tomb)

	local function group(name: string): Folder
		local item = Instance.new("Folder")
		item.Name, item.Parent = name, folder
		return item
	end
	local function block(parent: Instance, name: string, size: Vector3, at: CFrame, color: Color3, props: { [string]: any }?): Part
		local part = Instance.new("Part")
		part.Name, part.Size, part.CFrame, part.Color = name, size, at, color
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
		places[room.id] = group(room.kind)
	end
	-- The solid boxes of a model, and the model over them. Returns the first box, which carries the name.
	local function piece(home: Instance, kind: string, at: CFrame, whole: boolean?, tall: number?): Part -- tall: how much taller than its model it is shown
		local row, ready = Furniture.List[kind], ShopDress.Has(kind)
		local color, first = Color3.fromHex(row.color), nil :: Part?
		for i, solid in row.solids or {} do
			local size = Vector3.new(solid[4], solid[5], solid[6])
			-- Walls of a building stay visible inside the walls of the model, because the camera only stops at what it can see.
			local wall = whole and i <= (row.shown or i) and solid[3] <= math.max(PORCH, PORCHES[kind] or 0) + 1 and not HOLLOW[kind] and Decks.shown(kind, solid)
			if wall and ready and plan.town then -- thin walls and a floor somebody stands on
				size -= Vector3.new(math.min(TIDY, size.X * 0.15), math.min(TIDY, size.Y * 0.15), math.min(TIDY, size.Z * 0.15)) * 2
			elseif wall and ready then
				local function less(wide: number): number -- a thin floor or roof has to stay thick enough to stand on
					return math.min(if wide > 4 then ROUND else TIDY, wide * 0.15)
				end
				size -= Vector3.new(less(size.X), less(size.Y), less(size.Z)) * 2
			end
			local spot = at * CFrame.new(solid[1], solid[2], solid[3]) * CFrame.Angles(math.rad(solid[7] or 0), 0, math.rad(solid[8] or 0))
			if row.floor and table.find(row.floor, i) then -- it stays when the rest breaks, or whoever is inside would fall. A plain copy a hair below it shows then
				block(shell, "Floor", size, spot, color, { Transparency = if ready then 1 else 0, CastShadow = false })
				if ready then
					block(shell, "Floor", size - Vector3.one * 0.3, spot, color, { Material = Enum.Material.Slate, CanCollide = false, CanQuery = false, CastShadow = false })
				end
				continue
			end
			local part = block(home, if not first then kind else "Solid", size, spot, color, { Transparency = if ready and not wall then 1 else 0, CastShadow = not ready })
			first = first or part
		end
		ShopDress.Put(home, kind, at, if tall then Vector3.new(1, tall, 1) else nil)
		if ready and DECKS[kind] then
			block(home, "Deck", Vector3.new(0.3, DECKS[kind] * 2, DECKS[kind] * 2), at * CFrame.new(0, -0.05, 0) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromHex("5C6270"), { Shape = Enum.PartType.Cylinder, Material = Enum.Material.DiamondPlate, CanCollide = false, CanQuery = false, CastShadow = false })
		end
		if row.h >= 4 then -- nothing walks on its stairs any more, see Upstairs
			local middle = threshold:PointToObjectSpace(at.Position)
			home:GetAttributeChangedSignal("Broken"):Once(function()
				Upstairs.fall(plan, -middle.X, middle.Z)
			end)
		end
		local upstairs = Decks.Rows[kind]
		for _, lamp in if upstairs then upstairs.lamps else {} do
			local bulb = block(home, "Bulb", Vector3.one, at * CFrame.new(lamp[1], lamp[2], lamp[3]), INK, { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false })
			local light = Instance.new("PointLight")
			light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = Color3.fromHex("FFC98A"), lamp[4], lamp[5], false, bulb
		end
		if upstairs or (row.shown and row.h > 10) then -- what lies on a roof comes down with it
			Decks.fall(home, at.Position, math.max(row.w, row.d) * 0.6)
		end
		for _, one in row.moving or {} do -- the hands of a clock and the water of a fountain, see OutdoorController
			local joint = at * CFrame.new(one[2], one[3], one[4]) * CFrame.Angles(0, math.rad(one[5]), 0)
			if plan.vale then -- the wings and the arm of the finds, see JungleController
				for _, part in ShopDress.Parts(home, one[1], joint) do
					part:SetAttribute("Joint", joint)
					CollectionService:AddTag(part, "JungleLimb")
				end
			else
				ShopDress.Put(home, one[1], joint, nil, true)
			end
		end
		return first :: Part
	end

	for _, one in plan.scenery or {} do
		ShopDress.Put(shell, one.kind, threshold * CFrame.new(-one.x, FEET + one.y, one.z) * CFrame.Angles(0, one.turn, 0))
	end
	if plan.stream then
		local stream, gone = plan.stream, 0
		for i = 2, #stream do
			local a, b = stream[i - 1], stream[i]
			local dx, dz = b.x - a.x, b.z - a.z
			local at = threshold * CFrame.new(-(a.x + b.x) / 2, FEET - 0.14, (a.z + b.z) / 2) * CFrame.Angles(0, math.atan2(dz, dx), 0)
			-- Wider than the bed, so the banks draw the edge of the water. Not clear, or every overlap would show.
			local wet = { CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Reflectance = 0.06 }
			local long, broad = math.sqrt(dx * dx + dz * dz), Field.Bank * 2 + 3
			local water = block(shell, "Water", Vector3.new(long, 0.2, broad), at, STREAM, wet)
			gone += long
			if plan.current then -- clients let it flow as fast as it carries, see OutdoorController
				water:SetAttribute("Along", gone)
				water:SetAttribute("Stream", plan.current.speed)
			else
				water:SetAttribute("Still", true)
			end
			if i > 2 then
				local bend = block(shell, "Water", Vector3.new(0.2, broad, broad), threshold * CFrame.new(-a.x, FEET - 0.15, a.z) * CFrame.Angles(0, 0, math.pi / 2), STREAM, wet)
				bend.Shape = Enum.PartType.Cylinder
			end
			for step = 0, long, 5 do -- stones and ferns along both banks, only to look at
				for _, side in { -1, 1 } do
					local out, along = side * random:NextNumber(Field.Bank - 0.4, Field.Bank + 3.4), (step + random:NextNumber(-2, 2)) / long
					local x, z = a.x + dx * along - dz / long * out, a.z + dz * along + dx / long * out
					local near = false
					for _, one in plan.crossings or {} do
						near = near or (math.abs(x - one.x) < 9 and math.abs(z - one.z) < 15)
					end
					if not near and random:NextNumber() < 0.72 and beyond(plan, x, z) < 1 then
						local stone = random:NextNumber() < 0.66
						ShopDress.Put(shell, if stone then "MossBoulder" else "FernPatch", threshold * CFrame.new(-x, FEET + height(x, z) - 0.25, z) * CFrame.Angles(0, random:NextNumber(0, 6.28), 0), Vector3.one * (if stone then random:NextNumber(0.13, 0.34) else random:NextNumber(0.5, 0.85)), true)
					end
				end
			end
		end
		for _, one in plan.crossings or {} do
			local at = threshold * CFrame.new(-one.x, FEET, one.z)
			local row = Furniture.List[one.kind]
			local deck = assert(row.solids)[1]
			-- Keep the top flush with both banks so the same floor works for hunters and people.
			local offset = deck[2] + deck[5] / 2
			ShopDress.Put(shell, one.kind, at * CFrame.new(0, -offset + 0.25, 0) * CFrame.Angles(0, one.turn, 0) * CFrame.new(-deck[1], 0, -deck[3]))
			block(shell, "Crossing", Vector3.new(one.w, 0.5, one.d), at, BOARD, { Transparency = if ShopDress.Has(one.kind) then 1 else 0 })
		end
	end

	if plan.town then
		Streets.Build(shell, threshold, FEET, plan.town, random, block)
	end
	if plan.volcano then
		Bowl.Build(shell, threshold, FEET, plan.volcano, block)
	end

	-- The walk plates of the moon. No print stays on them, see Open/Lunar.
	for _, plate in if plan.moon then plan.moon.plates else {} do
		local at = threshold * CFrame.new(-plate.x, FEET + math.max(0, plan.height(plate.x, plate.z)), plate.z)
		if ShopDress.Has("WalkPlate") then
			ShopDress.Put(shell, "WalkPlate", at, nil, true)
		else
			block(shell, "Plate", Vector3.new(plate.w - 0.4, 0.3, plate.d - 0.4), at * CFrame.new(0, 0.1, 0), Color3.fromHex("70747E"), { Material = Enum.Material.DiamondPlate, CanCollide = false, CanQuery = false })
		end
	end

	-- The chocolate river, its bridges, the jellies and the caramel. CandyActs works them, CandyController draws them.
	local sweets = if plan.river then SweetsBuild.build(group("Candy"), threshold, FEET, plan, place, block) else nil

	-- The gorge of the jungle with everything that crosses it, the vines, the platforms, the plants and the stone. JungleActs works them.
	local wild = if plan.vale then Vines.build(group("Jungle"), threshold, FEET, plan, place, block) else nil
	if wild then -- the bed of the stream rises towards the edge of the map, and the waterfall must not end on it
		workspace.Terrain:FillBlock(wild.foot, Vector3.new(13, 14.5, 12), Enum.Material.Air)
	end

	-- The track, the gates, the levers and everything that moves in the zoo. ZooActs works them.
	local cages = if plan.zoo then ZooBuild.build(group("Zoo"), threshold, FEET, plan, place, block) else nil

	-- The track, the flume, the cars, levers and queues of the theme park. RideActs works them.
	local funfair = if plan.rides then RidesBuild.build(group("Rides"), threshold, FEET, plan, block) else nil
	-- The ice of the lake, one slab for every square that can give way, and the dark water under it. ArcticActs opens and closes them.
	local ice: { [number]: BasePart } = {}
	local lake = plan.lake
	if lake then
		local slabs = group("Ice")
		block(shell, "Deep", Vector3.new(lake.n * lake.cell, 0.4, lake.n * lake.cell), threshold * CFrame.new(-(lake.x + lake.n * lake.cell / 2), FEET - 2.6, lake.z + lake.n * lake.cell / 2), DARK, { CanCollide = false, CanQuery = false, CastShadow = false, Reflectance = 0.1 })
		for index in lake.mask do
			local x, z = Cold.centre(lake, index)
			local slab = block(slabs, "IceSlab", Vector3.new(lake.cell, 1, lake.cell), threshold * CFrame.new(-x, FEET - 0.46, z), ICE, { Material = Enum.Material.Ice, CastShadow = false })
			slab:SetAttribute("Cell", index)
			CollectionService:AddTag(slab, "ArcticIce") -- clients draw the web and the hole, see FrostController
			ice[index] = slab
		end
		-- The ground sinks a little before it reaches the water, so a shelf of snow lies under the whole shore.
		for j = -1, lake.n do
			for i = -1, lake.n do
				local x, z = lake.x + (i + 0.5) * lake.cell, lake.z + (j + 0.5) * lake.cell
				local wet = false
				for step = 0, 8 do
					wet = wet or Cold.cell(lake, x + (step % 3 - 1) * lake.cell, z + (step // 3 - 1) * lake.cell) ~= nil
				end
				if wet and not Cold.cell(lake, x, z) then
					block(shell, "Shore", Vector3.new(lake.cell, 2.4, lake.cell), threshold * CFrame.new(-x, FEET - 1.32, z), SHELF, { Material = Enum.Material.Snow, CastShadow = false })
				end
			end
		end
	end

	-- The border. Rocks on some stretches of it, small things along the others, and the dunes behind them. Nobody gets past it.
	local corners: { [string]: { any } } = {}
	local seen: { { any } } = {}
	for i, edge in plan.border do
		if (plan.volcano and edge.outZ == 1) or (plan.shore and edge.x * plan.shore.side > plan.shore.line - 35) or (plan.vale and edge.outX ~= 0 and math.abs(edge.z - Jungle.Middle) < 34) or (plan.stream and Field.distance(plan.stream, edge.x, edge.z) < 34) or (land.walled and edge.z > Field.Ring) then
			continue
		end
		seen[#seen + 1] = { i, math.noise(edge.x / 75, edge.z / 75, plan.seed % 89 + 0.5) }
	end
	table.sort(seen, function(a, b)
		return a[2] > b[2]
	end)
	local rocky: { [number]: boolean } = {}
	-- The ring wall of a castle goes all around its yard, with a tower on every corner. Fir trees look over it.
	local function wall(kind: string, x: number, z: number, turn: number)
		local row = Furniture.List[kind]
		local at = threshold * CFrame.new(-x, FEET + math.min(0, height(x, z)) - 0.3, z) * CFrame.Angles(0, turn, 0)
		if ShopDress.Has(kind) then
			ShopDress.Put(shell, kind, at)
		else
			block(shell, kind, Vector3.new(row.w, row.h, row.d), at * CFrame.new(0, row.h / 2, 0), Color3.fromHex(row.color), LOOSE)
		end
	end
	for _, side in if land.walled then { -1, 1 } else {} do
		wall("CornerTower", side * (layout.Half + 2), land.deep * layout.Cell + 2, 0)
	end
	for i = 1, math.round(#seen * land.rocks) do
		rocky[seen[i][1]] = true
	end
	for i, edge in plan.border do
		if plan.town then
			local across, line = if edge.outX == 0 then edge.x else edge.z, if edge.outX == 0 then plan.town.xs else plan.town.zs
			if not table.find(line, across) then -- a tunnel has its own, see Streets
				block(shell, "Border", Vector3.new(if edge.outX == 0 then 41 else 1, 60, if edge.outX == 0 then 1 else 41), threshold * CFrame.new(-edge.x, 26, edge.z), INK, { Transparency = 1, CanQuery = false, CastShadow = false })
			end
			continue
		end
		local angle = math.atan2(edge.outX, edge.outZ) + math.pi -- its front looks at the land
		local lowest = math.huge
		for off = -18, 18, 6 do
			lowest = math.min(lowest, height(edge.x + math.abs(edge.outZ) * off, edge.z + math.abs(edge.outX) * off))
		end
		if plan.shore and edge.x * plan.shore.side > plan.shore.line - 35 then
			-- The invisible limit continues into the shallows.
		elseif plan.volcano and edge.outZ == 1 then
			-- The lake of lava lies open behind.
		elseif plan.stream and Field.distance(plan.stream, edge.x, edge.z) < 34 then
			-- Keep the source and the outlet clear.
		elseif plan.vale and edge.outX ~= 0 and math.abs(edge.z - Jungle.Middle) < 34 then
			-- The waterfall and the end of the gorge.
		elseif land.walled and edge.z > Field.Ring then
			wall("RingWall", edge.x + edge.outX * 4, edge.z + edge.outZ * 4, -angle)
			for _ = 1, 4 do
				local off, out = random:NextNumber(-19, 19), random:NextNumber(17, 46)
				local x, z = edge.x + edge.outX * out + math.abs(edge.outZ) * off, edge.z + edge.outZ * out + math.abs(edge.outX) * off
				ShopDress.Put(shell, land.foot[random:NextInteger(1, #land.foot)], threshold * CFrame.new(-x, FEET + rise(plan, x, z, beyond(plan, x, z)) - 0.6, z) * CFrame.Angles(0, random:NextNumber(0, 6.28), 0), Vector3.one * random:NextNumber(0.8, 1.2))
			end
		elseif rocky[i] then
			local at = threshold * CFrame.new(-(edge.x + edge.outX * land.reach / 2), FEET + lowest - 0.3, edge.z + edge.outZ * land.reach / 2) * CFrame.Angles(0, -angle, 0)
			local kind = if plan.stream and not land.walled and i == seen[1][1] then "CaveMouth" else land.edge[random:NextInteger(1, #land.edge)]
			ShopDress.Put(shell, kind, at, Vector3.new(1, random:NextNumber(0.65, 1.3), 1))
		elseif land.rows then
			for row = 1, land.rows do
				for j = 1, 5 do
					local off, out = (j - 3) * 8 + random:NextNumber(-3, 3), row * 10 + random:NextNumber(-2, 2)
					local x, z = edge.x + edge.outX * out + math.abs(edge.outZ) * off, edge.z + edge.outZ * out + math.abs(edge.outX) * off
					local far = beyond(plan, x, z)
					if far > 3 then
						local at = threshold * CFrame.new(-x, FEET + rise(plan, x, z, far) - 0.6, z)
						ShopDress.Put(shell, land.foot[random:NextInteger(1, #land.foot)], at * CFrame.Angles(0, random:NextNumber(0, 6.28), 0))
					end
				end
			end
		else
			for _ = 1, random:NextInteger(1, 3) do
				local off, out = random:NextNumber(-19, 19), random:NextNumber(3, 16)
				local x, z = edge.x + edge.outX * out + math.abs(edge.outZ) * off, edge.z + edge.outZ * out + math.abs(edge.outX) * off
				if beyond(plan, x, z) > 2.5 then
					ShopDress.Put(shell, land.foot[random:NextInteger(1, #land.foot)], threshold * CFrame.new(-x, FEET + rise(plan, x, z, beyond(plan, x, z)) - 0.5, z) * CFrame.Angles(0, random:NextNumber(0, 6.28), 0), Vector3.one * random:NextNumber(0.8, 1.25))
				end
			end
		end
		local tall, mid = 60, 26
		if plan.volcano or plan.vale then -- all the way down to the lowest terrace, or into the gorge
			tall, mid = 90, 11
		end
		block(shell, "Border", Vector3.new(if edge.outX == 0 then 41 else 1, tall, if edge.outX == 0 then 1 else 41), threshold * CFrame.new(-edge.x, mid, edge.z), INK, { Transparency = 1, CanQuery = false, CastShadow = false })
		for _, side in { -1, 1 } do
			local x, z = edge.x + math.abs(edge.outZ) * side * 20, edge.z + math.abs(edge.outX) * side * 20
			local key = `{x},{z}`
			corners[key] = corners[key] or { x = x, z = z, c = {}, rocky = false }
			corners[key].rocky = corners[key].rocky or rocky[i]
			corners[key].c[`{edge.c},{edge.r}`] = (corners[key].c[`{edge.c},{edge.r}`] or Vector3.zero) + Vector3.new(edge.outX, 0, edge.outZ)
		end
	end
	for _, corner in corners do
		for _, out in corner.c do
			if corner.rocky and out.X ~= 0 and out.Z ~= 0 then -- the two edges of one square leave a gap here
				local angle = math.atan2(out.X, out.Z) + math.pi
				local at = threshold * CFrame.new(-(corner.x + out.X * land.reach * 0.42), FEET + height(corner.x, corner.z) - 0.8, corner.z + out.Z * land.reach * 0.42) * CFrame.Angles(0, -angle, 0)
				ShopDress.Put(shell, land.edge[random:NextInteger(1, #land.edge)], at, Vector3.new(0.72, random:NextNumber(0.9, 1.12), 1))
			end
		end
	end
	local niche = layout.Niche
	for _, side in { -1, 1 } do
		block(shell, "Border", Vector3.new(1, 60, niche.d), threshold * CFrame.new(side * niche.w / 2, 26, -niche.d / 2), INK, { Transparency = 1, CanQuery = false, CastShadow = false })
	end
	block(shell, "Lid", Vector3.new(layout.Half * 2 + 2, 1, niche.d + 2), threshold * CFrame.new(0, 40, -niche.d / 2), INK, { Transparency = 1, CanQuery = false, CastShadow = false })

	-- Everything that belongs to one model sits in one folder, so it can be smashed, see SmashService.
	local homes: { Folder } = {}
	local room: Tomb.Site?
	local words, stones = table.clone(Trades.Epitaphs), 0
	Random.new(plan.seed + 91):Shuffle(words)
	-- Words on the front of a stone. They break with it, because they are in its folder.
	local function carve(home: Instance, at: CFrame, w: number, h: number, lines: { string }, color: Color3, back: Color3?, seen: number?)
		local board = block(home, "Words", Vector3.new(w, h, 0.08), at, back or INK, { Transparency = if back then 0 else 1, CanCollide = false, CanQuery = false, CastShadow = false })
		local gui = Instance.new("SurfaceGui")
		gui.Name, gui.Face, gui.PixelsPerStud, gui.SizingMode, gui.LightInfluence, gui.MaxDistance, gui.Parent = "Sign", Enum.NormalId.Back, 50, Enum.SurfaceGuiSizingMode.PixelsPerStud, if back then 0.2 else 0.6, seen or 48, board
		for i, line in lines do
			local label = Instance.new("TextLabel")
			label.Size, label.Position, label.BackgroundTransparency = UDim2.fromScale(0.92, 0.94 / #lines), UDim2.fromScale(0.04, 0.03 + (i - 1) * 0.94 / #lines), 1
			label.Text, label.TextColor3, label.TextScaled, label.TextWrapped, label.FontFace, label.Parent = line, color, true, true, FONT, gui
		end
	end
	for _, one in plan.pieces do
		local home = Instance.new(if own ~= id then "Model" else "Folder") :: any -- only a model can have a line around it, see EdgeController
		home.Name, home.Parent = "Thing", places[one.room]
		local base = if one.kind == "SlothTemple" then threshold * CFrame.new(-one.x, FEET, one.z) else place(Vector3.new(one.x, FEET, one.z)) -- it stands on the flat ground, and its floor is higher
		local core = piece(home, one.kind, base * CFrame.Angles(0, one.turn, 0), nil, if plan.rides then Rides.grows(plan.rides, one) else nil)
		if one.kind == "BulbLamp" and plan.rooms[one.room].kind == "Back" then
			core:SetAttribute("Dry", true) -- it stands on grass, see Wet
		end
		for _, index in one.things do
			homes[index] = home
		end
		local front = place(Vector3.new(one.x, FEET, one.z)) * CFrame.Angles(0, one.turn, 0)
		if Trades.Stones[one.kind] then
			local row = Furniture.List[one.kind]
			stones += 1
			carve(home, front * CFrame.new(0, row.h * 0.52, row.d / 2 + 0.06), row.w * (if one.kind == "GraveObelisk" then 0.54 elseif one.kind == "GraveBroken" then 0.5 else 0.74), row.h * 0.4, { words[(stones - 1) % #words + 1] }, INK)
		elseif one.kind == "OfferingStone" then
			carve(home, front * CFrame.new(0, 1.75, 2.02), 6.2, 2.5, Trades.Sign, MINT, INK)
		elseif one.kind == "Cinema" then
			carve(home, front * CFrame.new(0, 18.5, 14.7), 25, 6.6, { "NOW SHOWING", FILMS[plan.seed % #FILMS + 1] }, Color3.fromHex("8E1F1A"), Color3.fromHex("FFF1D0"), 220)
		elseif one.kind == "TrafficLight" and plan.town then
			Streets.light(home, plan.town, one.x, one.z)
		end
		if tomb and one.kind == "Pyramid" then
			room = Tomb.Build(home, tomb, below, plan.seed)
		end
		if one.kind == "PolarStation" then -- the warm room between its stilts says so, as every safe door does
			for _, side in { -1, 1 } do
				block(home, "Frame", Vector3.new(0.3, DOOR, 1.3), front * CFrame.new(side * 2.86, DOOR / 2, 12.2), FRAME, { Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, CastShadow = false })
			end
			block(home, "Frame", Vector3.new(6, 0.3, 1.3), front * CFrame.new(0, DOOR - 0.15, 12.2), FRAME, { Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, CastShadow = false })
		end
		local glow = Furniture.Glows[one.kind]
		if glow and one.kind ~= "CampfireRing" then
			local shine = Instance.new("PointLight")
			local lamp: Instance = core
			if one.kind == "Lighthouse" or one.kind == "HollowTree" then
				local hook = Instance.new("Attachment")
				hook.Parent = core
				local y = if one.kind == "Lighthouse" then Furniture.List[one.kind].h * 0.9 else 6
				hook.WorldPosition = place(Vector3.new(one.x, y, one.z)).Position
				lamp = hook
			elseif glow[4] then
				local hook = Instance.new("Attachment")
				hook.Parent = core
				hook.WorldPosition = (front * CFrame.new(0, glow[4], glow[5] or 0)).Position
				lamp = hook
			end
			shine.Color, shine.Range, shine.Brightness, shine.Shadows, shine.Parent = Color3.fromHex(glow[1]), glow[2], glow[3], false, lamp
		end
	end
	local clutter = group("Litter")
	for i, one in plan.litter do
		if land.kelp then -- young corals, two together and no two groups the same
			for n = 0, 1 do
				local around = one.turn + n * 2.4
				local off = if n == 0 then 0 else (1.9 + i % 3 * 0.4) * one.scale
				local kind = if (i + n) % 3 == 0 then "CoralTubes" else one.kind
				ShopDress.Put(clutter, kind, place(Vector3.new(one.x + math.cos(around) * off, FEET - 0.1, one.z + math.sin(around) * off)) * CFrame.Angles(0, around * 1.7, 0), Vector3.one * one.scale * (0.44 - n * 0.12), true)
			end
			continue
		end
		local chip = land.moon and one.kind == "Pebbles" -- nothing is brown up there: crumbs of its own rocks
		ShopDress.Put(clutter, if chip then "MoonRockB" else one.kind, place(Vector3.new(one.x, FEET - 0.05, one.z)) * CFrame.Angles(0, one.turn, 0), Vector3.one * one.scale * (if chip then 0.16 else 1), true)
	end

	-- Corn. Nobody bumps into it. What lies down is replaced by stubble and stays that way, see SmashService.Mow.
	local flatten: ((number) -> ())?
	if plan.corn then
		local rows, field = {} :: { Folder }, group("Corn")
		local function grow(index: number)
			local one, row = plan.corn.blocks[index], rows[index]
			local kind = if plan.land.kelp then "KelpBlock" elseif plan.corn.down[index] then "CornStubble" else "CornBlock"
			local at = place(Vector3.new(one.x, FEET - 0.35, one.z)) * CFrame.Angles(0, index % 4 * math.pi / 2, 0)
			if ShopDress.Has(kind) then
				ShopDress.Put(row, kind, at, nil, true)
				if kind == "CornBlock" then
					ShopDress.Put(row, "CornFar", at, nil, true) -- FarmController shows one of the two
				end
				for _, part in row:GetChildren() do
					if part:IsA("BasePart") then
						part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
					end
				end
			else
				local like = Furniture.List[kind]
				block(row, kind, Vector3.new(like.w, like.h, like.d), at * CFrame.new(0, like.h / 2, 0), Color3.fromHex(like.color), { CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false })
			end
		end
		for i, one in plan.corn.blocks do
			local row = Instance.new("Folder")
			row.Name = "Row"
			row:SetAttribute("At", place(Vector3.new(one.x, FEET, one.z)).Position)
			row:SetAttribute("Flat", plan.corn.down[i] == true)
			row:SetAttribute("Kelp", plan.land.kelp) -- swaying weed, never drawn as far corn
			row.Parent = field
			CollectionService:AddTag(row, "CornRow") -- clients shake it, see FarmController
			rows[i] = row
			grow(i)
		end
		flatten = function(index: number)
			if rows[index].Parent then
				rows[index]:ClearAllChildren()
				rows[index]:SetAttribute("Flat", true)
				grow(index)
			end
		end
	end

	-- Safe buildings: too narrow a door for anything that hunts, and a mint frame that says so.
	local glow = { Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, CastShadow = false }
	local shelters: { Folder } = {} -- in the order of the plan. The strongest can bring one down, see SmashService.
	for _, one in plan.homes do
		local home = Instance.new("Folder")
		home.Name, home.Parent = "Thing", places[one.room]
		table.insert(shelters, home)
		local at = place(Vector3.new(one.x, FEET, one.z)) * CFrame.Angles(0, -math.atan2(one.outX, one.outZ), 0)
		piece(home, one.kind, at, true)
		for _, own in Furniture.Inside[one.kind] or {} do
			local spot = at * CFrame.new(own[2], 0, own[3])
			local free = true
			for _, find in plan.loot do
				free = free and (place(Vector3.new(find.x, FEET, find.z)).Position - spot.Position).Magnitude > 5
			end
			if free then
				piece(home, own[1], spot * CFrame.Angles(0, math.rad(own[4]), 0))
			end
		end
		if ShopDress.Has(one.kind, "Glow_mint") then -- the model brings its own frame and lamps
			local sun = block(home, "Bulb", Vector3.one, at * CFrame.new(0, 10, 0), INK, { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false })
			local light = Instance.new("PointLight")
			light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = Color3.fromHex("FFC98A"), 34, 1.4, false, sun
			continue
		end
		local door = Town.Doors[one.kind]
		local own = door ~= nil or HOLLOW[one.kind] == true -- the houses of the town and the igloos have lamps of their own
		local slide, porch = if door then door.side else 0, if door then door.out else PORCHES[one.kind] or PORCH
		for _, side in { -1, 1 } do
			block(home, "Frame", Vector3.new(0.3, DOOR, 1.3), at * CFrame.new(slide + side * 2.86, DOOR / 2, porch), FRAME, glow)
			local bulb = block(home, "Bulb", Vector3.new(0.8, 0.8, 0.8), at * CFrame.new(side * 9, 9.4, -2), Color3.fromHex("FFD08A"), { Material = Enum.Material.Neon, Shape = Enum.PartType.Ball, Transparency = if own then 1 else 0, CanCollide = false, CanQuery = false, CastShadow = false })
			local light = Instance.new("PointLight")
			light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = Color3.fromHex("FFC98A"), 26, if HOLLOW[one.kind] then 0.4 elseif door then 0.7 else 1.3, false, bulb
		end
		block(home, "Frame", Vector3.new(6, 0.3, 1.3), at * CFrame.new(slide, DOOR - 0.15, porch), FRAME, glow)
	end

	-- Mint arrows, always the straight way home. And a light over the capsule that can be seen from everywhere.
	local foot = layout.walk(plan, layout.Body.Player)
	local posts: { Vector3 } = {}
	-- Never two side by side, and none on ice that can break under it.
	local function lonely(x: number, z: number): boolean
		for _, post in posts do
			if (post - Vector3.new(x, 0, z)).Magnitude < 28 then
				return false
			end
		end
		return not (plan.lake and Cold.cell(plan.lake, x, z)) and not (plan.river and Candy.near(plan.river, x, z) < Candy.Half + 5) and not (plan.volcano and (Volcano.stream(plan.volcano, x, z) or z > Volcano.Back - 10)) and not (plan.vale and (Jungle.off(plan.vale, x, z, 2) or not Vale.clear(plan.vale, { x = x, z = z, w = 3, d = 3 }, true))) and not (plan.zoo and not Park.clear(plan.zoo, { x = x, z = z, w = 3, d = 3 })) and not (plan.rides and not Funland.clear(plan.rides, { x = x, z = z, w = 3, d = 3 }))
	end
	-- Road signs at the crossings of a town, along the streets and not straight through the houses.
	for _, cross in Signs.crossings(plan, foot) do
		table.insert(posts, Vector3.new(cross.x, 0, cross.z))
		local way = threshold:VectorToWorldSpace(Vector3.new(-cross.toX, 0, cross.toZ))
		local at = place(Vector3.new(cross.x, FEET, cross.z))
		block(shell, "SignPost", Vector3.new(0.4, 10.2, 0.4), at * CFrame.new(0, 5.1, 0), POLE, { CanCollide = false, CanQuery = false, Material = Enum.Material.Metal })
		local board = block(shell, "Exit", if cross.toX == 0 then Vector3.new(0.3, 1.9, 8) else Vector3.new(8, 1.9, 0.3), at * CFrame.new(0, 9.6, 0), INK, { CanCollide = false, CanQuery = false })
		for _, face in if cross.toX == 0 then { "Left", "Right" } else { "Front", "Back" } do
			SignBoard.face(board, face :: any, way, "On", Signs.look(id), RunText.Capsule)
		end
	end
	for _, room in plan.rooms do
		for _ = 1, if room.wide and room.id > 1 then room.w * room.h else 0 do
			local x, z = room.box.x + random:NextNumber(-0.42, 0.42) * room.box.w, room.box.z + random:NextNumber(-0.42, 0.42) * room.box.d
			if (not plan.stream or Field.distance(plan.stream, x, z) > Field.Bank + 5) and not (plan.town and Town.road(plan.town, x, z)) and random:NextNumber() < 0.42 and foot[math.round(z / layout.Step) * layout.Side + math.round((x + layout.Half) / layout.Step) + 1] and lonely(x, z) then
				table.insert(posts, Vector3.new(x, 0, z))
				local at = place(Vector3.new(x, FEET, z)) * CFrame.Angles(0, -math.atan2(-x, -z) + math.pi / 2, random:NextNumber(-0.05, 0.05)) -- its right hand points home
				block(places[room.id], "SignPost", Vector3.new(0.45, 5.2, 0.45), at * CFrame.new(0, 2.35, 0), POLE, { CanCollide = false, CanQuery = false, Material = Enum.Material.Wood })
				local board = block(places[room.id], "Exit", Vector3.new(4.6, 1.4, 0.3), at * CFrame.new(1.2, 5.6, 0), BOARD, { CanCollide = false, CanQuery = false, Material = Enum.Material.WoodPlanks })
				local tip = block(places[room.id], "Exit", Vector3.new(0.92, 0.92, 0.28), at * CFrame.new(3.5, 5.6, 0) * CFrame.Angles(0, 0, math.pi / 4), MINT, glow)
				tip.Color = FRAME
				for face, words in { [Enum.NormalId.Front] = RunText.Capsule, [Enum.NormalId.Back] = RunText.Capsule } do
					local gui = Instance.new("SurfaceGui")
					gui.Name, gui.Face, gui.PixelsPerStud, gui.SizingMode = "Sign", face, 40, Enum.SurfaceGuiSizingMode.PixelsPerStud
					gui.LightInfluence, gui.MaxDistance, gui.Parent = 0, 140, board
					local label = Instance.new("TextLabel")
					label.Size, label.Position, label.BackgroundTransparency = UDim2.fromScale(0.86, 0.8), UDim2.fromScale(0.05, 0.1), 1
					label.Text, label.TextColor3, label.TextScaled, label.FontFace, label.Parent = words, MINT, true, FONT, gui
				end
			end
		end
	end
	-- The map of the land, on two posts beside the way out of the capsule.
	do
		local side = if plan.river and Candy.near(plan.river, 14, 16) < Candy.near(plan.river, -14, 16) then -1 else 1
		local at = place(Vector3.new(side * 14, FEET, 16)) * CFrame.Angles(0, side * 0.5, 0)
		for _, x in { -4.6, 4.6 } do
			block(shell, "MapPost", Vector3.new(0.5, 11, 0.5), at * CFrame.new(x, 5, 0.35), POLE, { Material = Enum.Material.Wood, CanQuery = false })
		end
		block(shell, "MapFrame", Vector3.new(10.4, 8.4, 0.3), at * CFrame.new(0, 6.7, 0.12), POLE, { Material = Enum.Material.WoodPlanks, CanQuery = false })
		local board = block(shell, "MapBoard", Vector3.new(9.8, 7.8, 0.3), at * CFrame.new(0, 6.7, -0.06), INK, { CanCollide = false, CanQuery = false })
		local areas: { MapBoard.Area } = {}
		for _, room in plan.rooms do
			local zone, ground = (land.zones :: any)[room.kind], room.kind == land.rest
			table.insert(areas, {
				x = room.box.x, z = room.box.z, w = room.box.w, d = room.box.d,
				name = if room.kind == "Home" then "SAFE" elseif ground or not zone then nil else zone.name,
				color = if room.kind == "Home" then MINT else MapBoard.tone(Color3.fromHex("C9B27A"), room.kind),
			})
		end
		MapBoard.draw(board, areas, { title = `{string.upper(if own ~= id then RunText.name(id) else id)} · VISITOR MAP` })
	end
	local beacon = block(shell, "Beacon", Vector3.new(150, 1.6, 1.6), threshold * CFrame.new(0, 88, -10) * CFrame.Angles(0, 0, math.pi / 2), FRAME, { Shape = Enum.PartType.Cylinder, Material = Enum.Material.Neon, Transparency = 0.45, CanCollide = false, CanQuery = false, CastShadow = false })
	beacon:SetAttribute("Home", true)

	for _, spot in plan.food do
		local at = Vector3.new(spot.x, FEET, spot.z)
		if ShopDress.Has("Feed") then
			ShopDress.Put(places[spot.room], "Feed", place(at) * CFrame.Angles(0, random:NextNumber(0, 6.28), 0))
		else
			block(places[spot.room], "Food", Vector3.new(3, 0.4, 3), place(at), Color3.fromHex("F7D038"), LOOSE)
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
		elseif cages then
			on = cages.gadget(one, i)
		elseif funfair then
			on = funfair.gadget(one)
		elseif one.kind == "Lever" then
			local at = place(Vector3.new(one.x, FEET + 4.6, one.z)) * face
			on = block(places[one.room], "Lever", Vector3.new(1.8, 3.4, 1.4), at * CFrame.new(0, 0, 0.7), MINT, { Transparency = if ShopDress.Has("CellLever") then 1 else 0, CanCollide = false, CanQuery = false })
			ShopDress.Put(on, "CellLever", at, nil, true)
		else -- a can of fuel. It has no model yet, so it is put together from three parts
			on = block(group("Can"), "Can", Vector3.new(1.5, 1.9, 0.8), place(Vector3.new(one.x, FEET + 0.95, one.z)) * CFrame.Angles(0, i * 2, 0), Color3.fromHex("F2B92C"), { CanCollide = false, CanTouch = false, CanQuery = false })
			for n, more in { { 0.8, 0.25, 0.3, 0, 1.2, "3A3A3A" }, { 0.35, 0.5, 0.35, -0.55, 1.1, "C0392B" } } do
				local bit = block(on, `Grip{n}`, Vector3.new(more[1], more[2], more[3]), on.CFrame * CFrame.new(more[4], more[5], 0), Color3.fromHex(more[6]), { CanCollide = false, CanTouch = false, CanQuery = false })
				local weld = Instance.new("WeldConstraint")
				weld.Part0, weld.Part1, weld.Parent = on, bit, bit
			end
		end
		on:SetAttribute("Gadget", one.kind) -- clients light it, see PlaceController
		CollectionService:AddTag(on, "PlaceGadget")
		local zone = land.zones[plan.rooms[one.room].kind] -- the houses are no zones
		gadgets[i] = { part = on, at = one, stand = place(Vector3.new(one.x, 0, one.z) + out * 3) * face, name = if zone then zone.name else "" }
	end

	-- The gate of a castle. What stops everybody is one block, the grille is for the eyes, and its spikes show under the arch while it is up.
	-- Clients let it drop and rise, see PlaceController.
	local function grille(home: Instance, at: CFrame)
		if ShopDress.Has("GateGrille") then
			ShopDress.Put(home, "GateGrille", at, nil, true)
		else
			for i = -4, 4 do
				block(home, "Bar", Vector3.new(0.5, 17, 0.5), at * CFrame.new(i * 1.8, 8.5, 0), Color3.fromHex("3C3A3A"), LOOSE)
			end
			for i = 1, 4 do
				block(home, "Bar", Vector3.new(16, 0.6, 0.6), at * CFrame.new(0, i * 3.8, 0), Color3.fromHex("3C3A3A"), LOOSE)
			end
		end
	end
	local gate: ((Instance, any) -> Instance)? = if cages then cages.gate else nil
	if land.walled then
		grille(group("GateRaised"), place(Vector3.new(0, FEET + 13.6, Field.Ring)))
		gate = function(parent: Instance, rect: any): Instance
			local home = Instance.new("Folder")
			home.Name = "Gate"
			local at = place(Vector3.new(rect.x, FEET, rect.z))
			block(home, "Stop", Vector3.new(rect.w, 17, rect.d), at * CFrame.new(0, 8.5, 0), INK, { Transparency = 1 })
			grille(home, at)
			for _, part in home:GetChildren() do
				if part.Name ~= "Stop" then
					part.Name = "Bar"
				end
			end
			CollectionService:AddTag(home, "PlaceGate")
			home.Parent = parent
			return home
		end
	end

	if land.lamp then -- at night a window is orange, by day the same glass is pale
		for _, item in folder:GetDescendants() do
			if item:GetAttribute("Surface") == "Glow_warm" then
				(item :: BasePart).Color = Color3.fromHex(land.lamp)
			end
		end
	end

	-- What lies lower is worth more.
	local worth = if plan.volcano then function(at: Vector3): number
		return Volcano.Worth[Volcano.terrace(at.Z)]
	end elseif land.walled or plan.town or plan.zoo then Decks.worth else nil

	local loot = {}
	for _, spot in plan.loot do
		table.insert(loot, Vector3.new(spot.x, 1.1, spot.z))
	end
	return {
		upper = if wild then wild.upper else Decks.upper(plan), deck = function(x: number, z: number, y: number): number?
			return (if wild then wild.deck(x, z, y) else Decks.level(plan, x, z, y)) or Decks.roof(plan, x, z, y)
		end,
		folder = folder, place = place, loot = loot, plan = plan, layout = layout, homes = homes, roofs = {}, top = 30, open = true,
		objective = { Vector3.new(plan.chicken.x, 1.5, plan.chicken.z) },
		setback = { near = Vector3.new(0, 3, 8), far = Vector3.new(0, 3, 8) },
		seconds = plan.seconds, lootShare = 2.5, calm = true, float = 12,
		id = id, gadgets = gadgets, rooms = places, tomb = room, shelters = shelters, flatten = flatten, gate = gate, ice = ice, candy = sweets, jungle = wild, zoo = cages, rides = funfair, worth = worth,
	}
end

return Outdoors
