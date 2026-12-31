--!strict
-- The tall halls of the prison, school, station, hospital and mansion, as Great and Lobby build theirs. The plan puts the stairs, the gallery and
-- the big pieces into the hall (see shared/Halls); here come the walls above, the roof, the lamps, what hangs on the walls, and what is
-- added to the gallery and the thing that falls. HallActs runs their rules. Where a model is missing, a labelled part of the planned
-- size stands in, and the model replaces it by name.
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Halls = require(ReplicatedStorage.Run.Halls)
local ShopDress = require(script.Parent.ShopDress)

local Build = {}

local ORANGE, STEEL, BRASS = Color3.fromHex("E8782E"), Color3.fromHex("5C6670"), Color3.fromHex("B68A47")
local MINT, RED, WOOD = Color3.fromHex("77E6B6"), Color3.fromHex("B9343A"), Color3.fromHex("A8693A")
local DAY = { Prison = Color3.fromHex("FFD9A0"), School = Color3.fromHex("FFF1D0"), Station = Color3.fromHex("A9C2FF"), Hospital = Color3.fromHex("F4FFF8"), Mansion = Color3.fromHex("C9D8FF") } :: { [string]: Color3 }
local CANDLE = Color3.fromHex("FFB55C")
local LOOSE = { CanCollide = false, CanQuery = false, CastShadow = false }

-- What a stand-in says, so nobody takes it for the finished thing.
function Build.Label(on: BasePart, words: string)
	if not RunService:IsStudio() then -- live, a plain block such as a step or a gallery bay is finished as it is
		return
	end
	local gui = Instance.new("BillboardGui")
	gui.Name, gui.Size, gui.MaxDistance, gui.LightInfluence = "StandIn", UDim2.fromOffset(120, 22), 60, 0
	local label = Instance.new("TextLabel")
	label.Size, label.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	label.Text, label.TextColor3, label.TextStrokeTransparency, label.TextScaled, label.Parent = words, Color3.new(1, 1, 1), 0.4, true, gui
	gui.Parent = on
end

function Build.Build(home: Instance, box: any, back: number, low: number, tools: any, colors: { edge: Color3, trim: Color3, glow: Color3, ceiling: Color3 }, id: string): any
	local place, block, paper = tools.place, tools.block, tools.paper
	local row = Halls.List[id]
	local TALL, GALLERY, DEEP = Halls.Tall, Halls.Gallery, Halls.Deep
	local day = DAY[id]
	local function at(u: number, y: number, v: number): Vector3
		local x, z = Halls.point(box, back, u, v)
		return Vector3.new(x, y, z)
	end
	local x0, z0 = Halls.point(box, back, 0, 0)
	local x1, z1 = Halls.point(box, back, 0, 10)
	local x2, z2 = Halls.point(box, back, 10, 0)
	local way = Vector3.new(x1 - x0, 0, z1 - z0).Unit -- from the back wall to the front
	local along = Vector3.new(x2 - x0, 0, z2 - z0).Unit
	local function look(face: Vector3): CFrame -- the map runs mirrored along X
		return CFrame.Angles(0, math.atan2(-face.X, face.Z), 0)
	end
	local function size(wide: number, high: number, deep: number, face: Vector3): Vector3 -- wide runs along the wall that face looks away from
		return if math.abs(face.X) > 0.5 then Vector3.new(deep, high, wide) else Vector3.new(wide, high, deep)
	end
	local function loose(parent: Instance, name: string, dims: Vector3, spot: Vector3, color: Color3): BasePart
		return block(parent, name, dims, spot, color, LOOSE)
	end
	-- A model on the floor point foot, looking along face, or a stand-in of the same size.
	local function thing(parent: Instance, name: string, dims: Vector3, foot: Vector3, face: Vector3, color: Color3, solid: boolean?): BasePart?
		if ShopDress.Has(name) then
			ShopDress.Put(parent, name, place(foot) * look(face), nil, not solid)
			return nil
		end
		local part = block(parent, name, size(dims.X, dims.Y, dims.Z, face), foot + Vector3.yAxis * dims.Y / 2, color, { CanCollide = solid == true, CanQuery = solid == true, CastShadow = false })
		Build.Label(part, name)
		return part
	end
	-- A cell front, and its door, which is a model of its own on the same foot.
	local function cell(parent: Instance, foot: Vector3, face: Vector3)
		thing(parent, "CellFront", Vector3.new(13, 12, 2), foot, face, ORANGE)
		if ShopDress.Has("Door") then
			ShopDress.Put(parent, "Door", place(foot) * look(face), nil, true)
		end
	end
	-- wall: the way a wall looks that this lamp hangs on. In the mansion it is a candle holder.
	local function lamp(spot: Vector3, shine: number, range: number, wall: Vector3?)
		if wall and id ~= "Mansion" then -- a plate on the wall, a frame and the light in it
			loose(home, "LampPlate", size(2.6, 3.2, 0.4, wall), spot - wall * 0.7, colors.trim)
			loose(home, "LampCap", size(2.2, 0.4, 1.4, wall), spot + Vector3.yAxis * 1.1 - wall * 0.1, colors.trim)
			loose(home, "LampCap", size(2.2, 0.4, 1.4, wall), spot - Vector3.yAxis * 1.1 - wall * 0.1, colors.trim)
		end
		local bulb = block(home, "Lamp", if wall and id ~= "Mansion" then size(1.6, 1.8, 0.9, wall) else Vector3.new(1.2, 1.6, 1.2), spot, colors.glow, { Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, CastShadow = false })
		local light = Instance.new("PointLight")
		light.Name, light.Range, light.Brightness, light.Color, light.Shadows, light.Parent = "SurfaceLight", range, shine * (if id == "Hospital" then 0.65 elseif id == "School" then 0.65 else 1), day, false, bulb
		bulb:SetAttribute("State", "On")
		CollectionService:AddTag(bulb, "ShopLamp")
		if id == "Mansion" and ShopDress.Has("WallCandle") then
			bulb.Transparency = 1 -- candles and the windows give the light there
		end
		if wall and id == "Mansion" and ShopDress.Has("WallCandle") then
			ShopDress.Put(home, "WallCandle", place(spot - wall * 0.9 - Vector3.yAxis) * look(wall), Vector3.one * 1.8, true)
		end
	end

	for i, face in { way, -way, along, -along } do
		local out = at(0, 0, 40) - face * 40
		local wall = block(home, "Wall", size(80, TALL - low, 1, face), out + Vector3.yAxis * ((TALL + low) / 2 - 0.1), colors.edge, { CastShadow = false })
		paper(wall, math.abs(face.Z) > 0.5, TALL - low)
		if id == "Station" and face == way then -- nothing hangs in front of the glass, and the planet throws its own light
			local shine = Instance.new("PointLight")
			shine.Color, shine.Range, shine.Brightness, shine.Shadows = Color3.fromHex("FF9FA8"), 50, 1.2, false
			local glow = loose(home, "PlanetLight", Vector3.one, at(-20, 28, 9), day)
			glow.Transparency = 1
			shine.Parent = glow
			continue
		end
		block(home, "Ledge", size(80, 0.9, 2, face), out + face + Vector3.yAxis * (low - 0.4), colors.trim, LOOSE)
		local right = if i <= 2 then along else way
		for _, u in { -26, 26 } do
			lamp(out + face * 1.4 + right * u + Vector3.yAxis * 24, 1.1, 46, face)
			lamp(out + face * 1.4 + right * u * 0.6 + Vector3.yAxis * 38, 0.7, 40, if id == "Mansion" then nil else face)
		end
	end

	if id ~= "Hospital" and id ~= "Mansion" then
		lamp(at(0, TALL - 1, 40), 0.9, 60)
	end

	-- What the mansion's rule lights and puts out, and the eyes of its portraits. See HallActs.
	local candles: { any }, eyes: { BasePart } = {}, {}
	local function candle(parent: Instance, spot: Vector3, range: number)
		local flame = loose(parent, "Candle", Vector3.new(0.5, 0.9, 0.5), spot, CANDLE)
		flame.Material = Enum.Material.Neon
		local light = Instance.new("PointLight")
		light.Range, light.Brightness, light.Color, light.Shadows, light.Parent = range, 1.1, CANDLE, false, flame
		table.insert(candles, { part = flame, light = light })
	end

	-- The roof. The hospital has a dome of glass in four quarters, each of which breaks on its own.
	local bays: { any } = {}
	local ceiling: BasePart? = nil
	if id == "Hospital" then
		for _, su in { -20, 20 } do
			for _, sv in { 20, 60 } do
				local one = Instance.new("Folder")
				one.Name, one.Parent = "Thing", home
				local spot = at(su, TALL, sv)
				if ShopDress.Has("GlassDome") then -- one quarter, turned so that the four make a round dome
					local quarter = if sv == 20 then (if su < 0 then 0 else 1) else (if su > 0 then 2 else 3)
					ShopDress.Put(one, "GlassDome", place(spot) * look(way) * CFrame.Angles(0, quarter * math.pi / 2, 0), nil, true)
				else
					thing(one, "GlassDome", Vector3.new(40, 16, 40), spot, way, Color3.fromHex("CFEFF7"))
				end
				for _, part in one:GetChildren() do
					if part:IsA("BasePart") and part.Name == "GlassDome" and part:FindFirstChild("StandIn") then
						part.Transparency, part.Material = 0.82, Enum.Material.Glass
					end
				end
				block(one, "HallRoof", Vector3.new(40, 1, 40), spot + Vector3.yAxis * 16.5, colors.edge, { Transparency = 1, CanQuery = false, CastShadow = false })
				table.insert(bays, { home = one, kind = "GlassDome", x = spot.X, z = spot.Z, w = 40, d = 40, high = TALL })
			end
		end
		-- the red rescue helicopter on the roof, seen from below
		local copter = Instance.new("Folder")
		copter.Name, copter.Parent = "Thing", home
		if not ShopDress.Has("RescueHelicopter") then
			loose(copter, "Rotor", size(34, 0.4, 2, way), at(0, TALL + 33, 40), STEEL)
		end
		thing(copter, "RescueHelicopter", Vector3.new(22, 14, 40), at(0, TALL + 18, 40), way, RED)
		if ShopDress.Has("RescueHelicopter") and ShopDress.Has("Rotor") then -- the rotor is a model of its own
			ShopDress.Put(copter, "Rotor", place(at(0, TALL + 18, 40)) * look(way), nil, true)
		end
	else
		ceiling = block(home, "Ceiling", Vector3.new(box.w, 1, box.d), Vector3.new(box.x, TALL + 0.4, box.z), colors.ceiling, { CastShadow = false })
	end

	if id == "Prison" then
		-- the second and third floor of the cell block, and high barred windows with the morning behind them
		for _, y in { GALLERY, GALLERY * 2 } do
			for _, u in { -32.5, -19.5, -6.5, 6.5, 19.5, 32.5 } do
				cell(home, at(u, y, 1.6), way)
			end
			block(home, "Ledge", size(80, 0.6, 4, way), at(0, y, 2.5), colors.trim, LOOSE)
		end
		for _, side in { -1, 1 } do
			for _, v in { 20, 40, 60 } do
				local spot = at(side * 39.2, 27, v)
				thing(home, "BarWindow", Vector3.new(14, 12, 2), spot, along * -side, STEEL)
				loose(home, "Dawn", size(12, 10, 0.2, along * side), spot + Vector3.yAxis * 6 + along * side * 0.2, day).Material = Enum.Material.Neon
			end
			thing(home, "HornLamp", Vector3.new(3, 4, 3), at(side * 38.4, 20, 72), along * -side, RED)
		end
	elseif id == "School" then
		thing(home, "ScoreBoard", Vector3.new(12, 7, 2), at(0, 20, 79), -way, Color3.fromHex("2F6B4A"))
		-- a wooden court with its lines instead of the tiles of the corridors
		local function lay(name: string, wide: number, deep: number, u: number, v: number, lift: number, color: string): BasePart
			local part = loose(home, name, size(wide, 0.06, deep, way), at(u, lift, v), Color3.fromHex(color))
			part.Material = if name == "Court" then Enum.Material.WoodPlanks else Enum.Material.SmoothPlastic
			return part
		end
		local function disc(across: number, lift: number, color: string)
			local part = lay("CourtLine", 1, 1, 0, 50, lift, color) :: Part
			part.Shape, part.Size = Enum.PartType.Cylinder, Vector3.new(0.06, across, across)
			part.CFrame = CFrame.new(part.Position) * CFrame.Angles(0, 0, math.pi / 2)
		end
		lay("Court", 77, 57, 0, 50, 0.03, "D08A48").Reflectance = 0.04
		for _, side in { -1, 1 } do
			lay("CourtLine", 0.5, 48, side * 30, 50, 0.06, "F4EBD8")
			lay("CourtLine", 60, 0.5, 0, 50 + side * 24, 0.06, "F4EBD8")
			lay("CourtKey", 13, 14, side * 23.5, 50, 0.05, "2B3A72")
			lay("CourtLine", 0.5, 14, side * 17, 50, 0.065, "F4EBD8")
		end
		disc(15, 0.055, "F4EBD8")
		disc(14, 0.065, "D08A48")
		lay("CourtLine", 0.5, 48, 0, 50, 0.08, "F4EBD8")
		for _, side in { -1, 1 } do
			for _, v in { 24, 56 } do
				-- the sky of a late afternoon, two rows of three panes in a frame
				local spot, inside = at(side * 39.3, 28, v), along * -side
				for i, sky in { "E9C99A", "A9C6D6", "7FA8CC" } do
					local pane = loose(home, "Window", size(14, 10 / 3 + 0.05, 0.3, along), spot + Vector3.yAxis * (i - 2) * 10 / 3, Color3.fromHex(sky))
					pane.Material, pane.Reflectance = Enum.Material.SmoothPlastic, 0.05
				end
				for _, u in { -7, -7 / 3, 7 / 3, 7 } do
					loose(home, "WindowFrame", size(0.6, 11, 0.8, along), spot + way * u + inside * 0.3, colors.trim)
				end
				for _, y in { -5.2, 0, 5.2 } do
					loose(home, "WindowFrame", size(14.6, 0.6, 0.7, along), spot + Vector3.yAxis * y + inside * 0.3, colors.trim)
				end
				loose(home, "WindowSill", size(15.6, 0.6, 1.8, along), spot - Vector3.yAxis * 5.7 + inside * 0.7, colors.trim)
			end
		end
	elseif id == "Station" then
		-- one wall all of glass, a ringed planet and passing rocks behind it
		for _, u in { -30, -10, 10, 30 } do
			local foot = at(u, 4, 0.8)
			if ShopDress.Has("PlanetWindow") then
				ShopDress.Put(home, "PlanetWindow", place(foot) * look(way), nil, true)
			else
				local night = loose(home, "PlanetWindow", size(20, 40, 0.4, way), foot + Vector3.yAxis * 20, Color3.fromHex("0E1530"))
				Build.Label(night, "PlanetWindow")
				loose(home, "Frame", size(0.8, 40, 1, way), foot + along * 10 + Vector3.yAxis * 20, STEEL)
			end
		end
		if ShopDress.Has("RingPlanet") then -- nearly flat: they stand in the wall, between the panes and the frames
			ShopDress.Put(home, "RingPlanet", place(at(-20, 28, 0.85)) * look(way), nil, true)
			ShopDress.Put(home, "SpaceRocks", place(at(20, 30, 0.85)) * look(way), nil, true)
		else
			local planet = loose(home, "Planet", Vector3.one * 14, at(-12, 28, 2.4), Color3.fromHex("D89A5B"))
			planet.Shape, planet.Material = Enum.PartType.Ball, Enum.Material.Neon
			loose(home, "Ring", size(24, 0.5, 0.5, way), at(-12, 28, 2.8), Color3.fromHex("F3EBC8")).Material = Enum.Material.Neon
			for _, spot in { { 14, 36 }, { 22, 30 }, { 30, 38 } } do
				loose(home, "Rock", Vector3.one * 2.2, at(spot[1], spot[2], 2), STEEL).Material = Enum.Material.Slate
			end
		end
		for _, side in { -1, 1 } do
			for _, v in { 30, 56 } do
				thing(home, "PipeRun", Vector3.new(10, 5, 4), at(side * 37.5, 20, v), along * -side, STEEL)
			end
		end
	elseif id == "Mansion" then
		-- moonlight through tall windows, warm candles, and light in every corner
		for _, side in { -1, 1 } do
			for _, v in { 30, 60 } do
				thing(home, "MoonWindow", Vector3.new(12, 22, 2), at(side * 39, 16, v), along * -side, day)
				lamp(at(side * 36, 22, v), 0.9, 44)
			end
			thing(home, "MoonWindow", Vector3.new(12, 22, 2), at(side * 21, 16, 79), -way, day)
			thing(home, "MirrorFrame", Vector3.new(7, 11, 1), at(side * 22, 16, 1), way, BRASS)
			for _, v in { 6, 74 } do
				lamp(at(side * 37, 9, v), 0.8, 40)
			end
			for _, spot in { { 38.8, 16, 26 }, { 38.8, 10, 70 }, { 28, 10, 79 }, { 33, 18, 1.4 } } do
				candle(home, at(side * spot[1], spot[2], spot[3]), 30)
				if ShopDress.Has("WallCandle") then
					local wall = if spot[1] > 38 then along * -side elseif spot[3] > 70 then -way else way
					ShopDress.Put(home, "WallCandle", place(at(side * spot[1], spot[2] - 1.4, spot[3]) - wall * 0.7) * look(wall), Vector3.one * 1.3, true)
				end
			end
			-- the rail of the gallery, open where the stair arrives
			for _, piece in { { 18.65, 23.3 } } do
				local u = side * piece[1]
				if ShopDress.Has("OldRail") then
					ShopDress.Put(home, "OldRail", place(at(u, GALLERY, DEEP + 0.5)) * look(way), Vector3.new(piece[2] / 10, 1, 1), true)
				else
					loose(home, "Rail", size(piece[2], 0.4, 0.4, way), at(u, GALLERY + 3.6, DEEP + 0.5), colors.trim)
				end
			end
		end
		-- the arched beams of the old roof, between the windows and the portraits, and the round rug under the chandelier
		for _, v in { 12.5, 38, 51, 71 } do
			if ShopDress.Has("OldRib") then
				ShopDress.Put(home, "OldRib", place(at(0, low + 0.2, v)) * look(way), nil, true)
			end
		end
		if ShopDress.Has("GrandRug") then
			ShopDress.Put(home, "GrandRug", place(at(0, -0.1, 49)) * look(way), nil, true)
		end
		-- six portraits, u, y, v and which way they look. Their eyes follow the loot while the candles are lit.
		for i, spot in { { -39.3, 17, 19, 1 }, { 39.3, 17, 19, -1 }, { -39.3, 18, 44, 1 }, { 39.3, 18, 44, -1 }, { -33, 14, 79.3, 0 }, { 33, 14, 79.3, 0 } } do
			local face = if spot[4] == 0 then -way else along * spot[4]
			local foot = at(spot[1], spot[2], spot[3])
			local frame = Instance.new("Folder")
			frame.Name, frame.Parent = "Portrait" .. i, home
			thing(frame, "EyePortrait", Vector3.new(7, 9, 1), foot, face, WOOD)
			if ShopDress.Has("Eyes") then
				ShopDress.Put(frame, "Eyes", place(foot) * look(face), nil, true)
			elseif not ShopDress.Has("EyePortrait") then
				local right = Vector3.new(face.Z, 0, -face.X)
				for _, k in { -1, 1 } do
					local one = loose(frame, "Eyes", Vector3.one * 0.8, foot + face * 0.8 + right * k * 1.1 + Vector3.yAxis * 5.6, Color3.fromHex("FFD76A"))
					one.Shape = Enum.PartType.Ball
					one.CFrame = CFrame.lookAlong(one.Position, face) -- they slide sideways, whichever wall this is
				end
			end
			for _, one in frame:GetChildren() do
				if one:IsA("BasePart") and one.Name == "Eyes" then
					CollectionService:AddTag(one, "PortraitEyes")
					table.insert(eyes, one)
				end
			end
		end
	else
		for _, side in { -1, 1 } do
			for _, v in { 28, 56 } do
				thing(home, "WardDoor", Vector3.new(12, 12, 2), at(side * 39, GALLERY, v), along * -side, Color3.fromHex("DDE6E6"))
				block(home, "Ledge", size(14, 0.8, 4, along), at(side * 38, GALLERY - 0.4, v), WOOD, LOOSE)
			end
		end
	end

	-- What falls. A folder of its own, the way the museum's whale is one: SmashService drops it and SightsController shows it.
	local fall = row.fall
	local heap = Instance.new("Folder")
	heap.Name, heap.Parent = "Thing", home
	local hang = at(fall.u, fall.high, fall.v)
	if id == "Prison" then -- the lamp: the part of the tower of that name moves in here once the tower stands
		if not ShopDress.Has("GuardTower") then
			local light = loose(heap, "Lamp", Vector3.new(5, 4, 5), hang + Vector3.yAxis * 2, Color3.fromHex("FFE9A8"))
			light.Material = Enum.Material.Neon
			Build.Label(light, "Lamp")
		end
	elseif id == "School" then
		thing(heap, "PaperDino", Vector3.new(18, 16, 10), hang, way, Color3.fromHex("6BAF5C"))
	elseif id == "Station" then
		thing(heap, "HangingSatellite", Vector3.new(24, 10, 14), hang, way, Color3.fromHex("C9D2DC"))
		loose(home, "Cable", Vector3.new(0.3, TALL - fall.high - 10, 0.3), at(fall.u, (TALL + fall.high + 10) / 2, fall.v), STEEL)
	elseif id == "Mansion" then -- the chandelier, its candles fall with it
		thing(heap, "GrandChandelier", Vector3.new(20, 14, 20), hang, way, BRASS)
		for i = 0, 7 do
			local turn = i * math.pi / 4
			candle(heap, hang + Vector3.new(math.cos(turn) * 10.4, 9, math.sin(turn) * 10.4), if i % 4 == 0 then 56 else 24)
		end
		loose(home, "Cable", Vector3.new(0.4, TALL - fall.high - 14, 0.4), at(fall.u, (TALL + fall.high + 14) / 2, fall.v), BRASS)
	else
		thing(heap, "HeartModel", Vector3.new(14, 17, 11), hang, way, Color3.fromHex("E05A5A"))
		loose(home, "Cable", Vector3.new(0.3, TALL + 13.5 - fall.high - 17, 0.3), at(fall.u, (TALL + 13.5 + fall.high + 17) / 2, fall.v), BRASS) -- up to the eye of the dome
		heap:SetAttribute("Bounce", true)
	end
	CollectionService:AddTag(heap, "HangingWhale")
	local high = if fall.lever[2] <= Halls.Front then GALLERY else 0
	local lever = block(home, "FallLever", Vector3.new(1.2, 3, 1.2), at(fall.lever[1], high + 1.5, fall.lever[2]), MINT, { CanCollide = false, CanQuery = false, CastShadow = false })
	if ShopDress.Has("TowerLever") then -- the same red lever on a post in every hall
		lever.Transparency = 1
		ShopDress.Put(lever, "TowerLever", place(at(fall.lever[1], high, fall.lever[2])) * look(way), Vector3.one * 0.7, true)
	end

	local out: any = {
		candles = candles, eyes = eyes,
		id = id, row = row, bays = bays, ceiling = ceiling, back = back, box = box, at = at, way = way, along = along,
		loot = { at(-9, GALLERY + 1.1, 4), at(9, GALLERY + 1.1, 4) },
		has = ShopDress.Has,
		put = function(parent: Instance, name: string, u: number, y: number, v: number)
			ShopDress.Put(parent, name, place(at(u, y, v)) * look(way), nil, true)
		end,
		height = function(x: number, z: number): number
			local u, v = Halls.from(box, back, x, z)
			return Halls.height(u, v, id)
		end,
		whale = {
			home = heap, x = hang.X, z = hang.Z, high = fall.drop, reach = fall.reach, lever = lever, stand = place(at(fall.lever[1], high, fall.lever[2])),
			kind = fall.kind, crush = fall.crush, w = fall.w, d = fall.d, bounce = fall.bounce, hall = { x = box.x, z = box.z, w = box.w, d = box.d },
		},
	}

	-- Once the pieces of the plan stand: what belongs to them goes into their folders, so that it breaks with them.
	function out.dress(homes: { Folder }, plan: any)
		for i, piece in plan.things do
			local mine = homes[i]
			if not mine or mine.Parent ~= home then
				continue
			end
			out.room = piece.room
			if piece.kind == "TubeStation" then
				out.tube = mine:FindFirstChild(piece.kind)
			end
			local spot = Vector3.new(piece.x, 0, piece.z)
			local main = mine:FindFirstChild(piece.kind) :: BasePart?
			local bay = piece.kind == "CellInside" or piece.kind == "HallBay" or piece.kind == "SchoolBay"
			if main and main.Transparency < 1 and bay then
				main.Color = colors.edge
				paper(main, math.abs(way.Z) > 0.5, GALLERY)
				tools.ground(main)
			end
			if bay then
				local wide = if piece.kind == "SchoolBay" then 17 else 13
				local rail = if id == "Station" then "DeckRail" elseif id == "Hospital" then "GlassRail" else "CatwalkRail"
				if id == "Mansion" then
					continue -- its rail is built above, around the stairs
				elseif id == "Prison" then
					cell(mine, spot + way * (DEEP / 2 - 0.4), way)
				end
				-- it ends where the stair arrives
				local u = Halls.from(box, back, piece.x, piece.z)
				local open = Halls.StairAt - Halls.Wide / 2
				local near, far = math.abs(u) - wide / 2, math.min(math.abs(u) + wide / 2, open)
				if far - near < 1 then
					continue
				end
				wide = far - near
				local edge = at(math.sign(u) * (near + far) / 2, 0, DEEP)
				if ShopDress.Has(rail) then
					ShopDress.Put(mine, rail, place(edge + Vector3.yAxis * GALLERY) * look(way), Vector3.new(wide / 10, 1, 1), true)
				else
					loose(mine, "Rail", size(wide, 0.4, 0.4, way), edge + Vector3.yAxis * (GALLERY + 3.6), colors.trim)
					for _, k in { -1, 0, 1 } do
						loose(mine, "Rail", Vector3.new(0.4, 3.6, 0.4), edge + along * k * (wide / 2 - 0.3) + Vector3.yAxis * (GALLERY + 1.8), colors.trim)
					end
				end
			elseif piece.kind == "CandleStand" then
				local light = mine:FindFirstChildWhichIsA("PointLight", true)
				if light then
					table.insert(candles, { light = light })
				end
			elseif piece.kind == "GrandStair" then
				-- the clock on one wing of the landing and, across from it, the bell pull, which HallActs makes: both go when the stair goes
				out.stair = mine
				thing(mine, "TallClock", Vector3.new(7, 20, 4), at(-row.bell[1], Halls.Grand.landing, row.bell[2]), way, WOOD)
			elseif piece.kind == "GuardTower" then
				out.tower = mine
				local light = mine:FindFirstChild("Lamp", true)
				if light then
					light.Parent = heap
				end
				if ShopDress.Has("GuardTower") and ShopDress.Has("Lamp") then -- on the tower's own foot, and it falls on its own
					ShopDress.Put(heap, "Lamp", place(Vector3.new(piece.x, -0.1, piece.z)) * CFrame.Angles(0, piece.turn or 0, 0), nil, true)
				end
			end
		end
	end
	return out
end

return Build
