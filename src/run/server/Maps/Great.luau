--!strict
-- The great hall of the museum: twice as high as the rooms around it, with a roof of glass, a whale on ropes, a gallery of paintings along
-- the walls and stairs up to a landing. The plan puts the stairs, the dinosaur and the pillars into it, see "great" in Themes. Here come
-- the walls above, the roof, the whale and the light.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Art = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Art"))
local ShopDress = require(script.Parent.ShopDress)

local Great = {}

local TALL = 34 -- where the glass begins
local BAY, ARCH = 20, 16 -- one bay of the roof
local WHALE = 26.4 -- how high its belly hangs
Great.Landing = 12
local PAINTINGS = { "Lighthouse", "Lake", "Manager", "Landing", "Still", "Admiral" }
local CANVAS = { PaintingLarge = { Vector3.new(7.2, 5.2, 0.04), 3.5, "Wide" }, PaintingSmall = { Vector3.new(3.2, 4.2, 0.04), 3, "Tall" } } :: { [string]: { any } }
local MOON = Color3.fromHex("A9C2FF")

export type Bay = { home: Folder, kind: string, x: number, z: number, w: number, d: number, high: number }
export type Whale = { home: Folder, x: number, z: number, high: number, reach: number, lever: BasePart, stand: CFrame }
export type Hall = { bays: { Bay }, whale: Whale, loot: { Vector3 }, height: (number, number) -> number }

-- Our own paintings in the gilded frames. Any frame may hold any of them.
function Great.Paint(parent: Instance, kind: string, at: CFrame, random: Random)
	ShopDress.Put(parent, kind, at, nil, true)
	local canvas = CANVAS[kind]
	if canvas then
		local part = Instance.new("Part")
		part.Name, part.Size, part.CFrame = "Canvas", canvas[1], at * CFrame.new(0, canvas[2], 0.07)
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
		part.Material, part.Color = Enum.Material.SmoothPlastic, Color3.fromHex("D8CDB4")
		local art = Instance.new("Decal")
		art.Texture, art.Face, art.Parent = Art.of(`PlaceSurfacePainting{PAINTINGS[random:NextInteger(1, #PAINTINGS)]}{canvas[3]}.png`), Enum.NormalId.Back, part
		part.Parent = parent
	end
end

-- box: the hall in map space. back: which wall the stairs lean on. low: how high the ordinary walls are.
-- tools: place, block and paper from Rooms.
function Great.Build(home: Instance, box: any, back: number, low: number, tools: any, random: Random, colors: { edge: Color3, trim: Color3, glow: Color3 }): Hall
	local place, block, paper = tools.place, tools.block, tools.paper
	local way = ({ [0] = Vector3.new(0, 0, 1), Vector3.new(1, 0, 0), Vector3.new(0, 0, -1), Vector3.new(-1, 0, 0) } :: { [number]: Vector3 })[back]
	local across = Vector3.new(way.Z, 0, way.X)
	local middle = Vector3.new(box.x, 0, box.z)
	-- u along the back wall, v from the middle towards the front
	local function at(u: number, y: number, v: number): Vector3
		return middle + across * u + way * v + Vector3.yAxis * y
	end
	local function look(face: Vector3): CFrame -- the map runs mirrored along X
		return CFrame.Angles(0, math.atan2(-face.X, face.Z), 0)
	end
	local LOOSE = { CanCollide = false, CanQuery = false, CastShadow = false }

	-- The second storey, and the round ends of the roof
	for _, face in { way, -way, across, -across } do
		local side = Vector3.new(math.abs(face.Z), 0, math.abs(face.X))
		local out = middle - face * 40
		local ends = math.abs(face:Dot(way)) > 0.5
		local long = side * 80 + Vector3.new(math.abs(face.X), 0, math.abs(face.Z))
		local wall = block(home, "Wall", long + Vector3.yAxis * (TALL - low), out + Vector3.yAxis * ((TALL + low) / 2 - 0.1), colors.edge, { CastShadow = false })
		paper(wall, side.X > 0.5, TALL - low)
		if ends then -- night behind the round window of the roof
			block(home, "Wall", long + Vector3.yAxis * ARCH, out + Vector3.yAxis * (TALL + ARCH / 2 - 0.1), Color3.fromHex("16263F"), { CastShadow = false })
			block(home, "Ledge", side * 80 + Vector3.yAxis * 1.2 + Vector3.new(math.abs(face.X), 0, math.abs(face.Z)) * 1.8, out + face * 0.9 + Vector3.yAxis * TALL, colors.trim, { CastShadow = false })
			for i = -4, 4 do
				local up = math.sqrt(math.max(0, 1 - (i / 4.6) ^ 2)) * ARCH
				block(home, "Ledge", side * 0.7 + Vector3.yAxis * up + Vector3.new(math.abs(face.X), 0, math.abs(face.Z)) * 0.7, out + face * 0.7 + across * i * 8.6 + Vector3.yAxis * (TALL + up / 2), Color3.fromHex("2A313B"), { CastShadow = false })
			end
		end
		block(home, "Ledge", side * 80 + Vector3.yAxis * 0.9 + Vector3.new(math.abs(face.X), 0, math.abs(face.Z)) * 2.6, out + face * 1.3 + Vector3.yAxis * (low - 0.5), colors.trim, { CastShadow = false })
		local right = if face == way or face == -way then across else way
		for i = -3.5, 3.5 do
			ShopDress.Put(home, "GalleryRail", place(out + face * 2.1 + right * i * 10 + Vector3.yAxis * (low - 0.05)) * look(face), nil, true)
		end
		for _, u in { -36.4, 0, 36.4 } do
			ShopDress.Put(home, "MarbleColumn", place(out + face * 0.6 + right * u + Vector3.yAxis * (low - 0.05)) * look(face), Vector3.new(0.9, 1, 0.9), true)
		end
		for _, one in { { "PaintingSmall", -27 }, { "PaintingLarge", -17 }, { "PaintingSmall", -7.5 }, { "PaintingSmall", 7.5 }, { "PaintingLarge", 17 }, { "PaintingSmall", 27 } } do
			Great.Paint(home, one[1] :: string, place(out + face * 0.75 + right * (one[2] :: number) + Vector3.yAxis * (low + 5.6)) * look(face), random)
		end
		local light = block(home, "Wash", Vector3.one, out + face * 6 + Vector3.yAxis * (low + 9), colors.glow, { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false })
		local glow = Instance.new("PointLight")
		glow.Color, glow.Range, glow.Brightness, glow.Shadows, glow.Parent = colors.glow, 34, 0.7, false, light
	end

	-- A lamp on every pillar. It is one of the building's lamps, so it flickers and dies with the others.
	for _, su in { -1, 1 } do
		for _, sv in { -1, 1 } do
			local face = across * -su
			local spot = at(su * (35.6 - 4.5), 9.4, sv * 35.6)
			ShopDress.Put(home, "BrassWallLamp", place(spot) * look(face), nil, true)
			local lamp = block(home, "Lamp", Vector3.new(0.9, 1.3, 0.9), spot + Vector3.yAxis * 1.5, colors.glow, { Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, CastShadow = false })
			local light = Instance.new("PointLight")
			light.Name, light.Range, light.Brightness, light.Color, light.Shadows, light.Parent = "SurfaceLight", 44, 1.3, colors.glow, false, lamp
			lamp:SetAttribute("State", if su * sv > 0 or random:NextNumber() < 0.6 then "On" else "Flicker")
			CollectionService:AddTag(lamp, "ShopLamp")
		end
	end

	-- Glass, night and moon. Every bay breaks on its own.
	local bays: { Bay } = {}
	for i = -1.5, 1.5 do
		local spot = at(0, TALL - 0.1, i * BAY)
		local one = Instance.new("Folder")
		one.Name, one.Parent = "Thing", home
		ShopDress.Put(one, "HallRoof", place(spot) * look(way), nil, true)
		local wide = Vector3.new(math.abs(across.X), 0, math.abs(across.Z)) * 80 + Vector3.new(math.abs(way.X), 0, math.abs(way.Z)) * BAY
		block(one, "HallRoof", wide + Vector3.yAxis * 1, spot + Vector3.yAxis * (ARCH + 0.4), colors.edge, { Transparency = 1, CanQuery = false, CastShadow = false })
		table.insert(bays, { home = one, kind = "HallRoof", x = spot.X, z = spot.Z, w = wide.X, d = wide.Z, high = TALL })
	end

	-- Moonlight on the bones
	local moon = block(home, "Moon", Vector3.one, at(-14, TALL + ARCH - 3, -6), MOON, { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false })
	local spot = Instance.new("SpotLight")
	spot.Face, spot.Angle, spot.Range, spot.Brightness, spot.Color, spot.Shadows, spot.Parent = Enum.NormalId.Bottom, 76, 60, 3.2, MOON, true, moon
	for i = 1, 3 do -- shafts, lying askew
		local ends = {}
		for j, off in { Vector3.new(-16 + i * 3, TALL + 10, -8 + i * 3), Vector3.new(-6 + i * 7, 0.2, 2 + i * 4) } do
			local hook = Instance.new("Attachment")
			hook.Parent = moon
			hook.WorldPosition = place(at(off.X, off.Y, off.Z)).Position
			ends[j] = hook
		end
		local shaft = Instance.new("Beam")
		shaft.Attachment0, shaft.Attachment1, shaft.Width0, shaft.Width1, shaft.FaceCamera = ends[1], ends[2], 4, 10, true
		shaft.Color, shaft.LightEmission, shaft.LightInfluence, shaft.Transparency = ColorSequence.new(MOON), 1, 0, NumberSequence.new(0.88, 1)
		shaft.Parent = moon
	end

	-- What fills the hollow under the landing, so nobody can hide from everything in there
	for _, one in { { 17.6, 1.5 }, { 10.6, 1.35 } } do
		ShopDress.Put(home, "GemCluster", place(at(0, -0.1, one[1] - 40)) * look(way), Vector3.new(one[2], one[2], one[2]))
	end
	local deep = Vector3.new(math.abs(across.X), 0, math.abs(across.Z)) * 10.6 + Vector3.new(math.abs(way.X), 0, math.abs(way.Z)) * 14
	local gems = block(home, "Gems", deep + Vector3.yAxis * 9, at(0, 4.4, 15 - 40), MOON, { Transparency = 1, CastShadow = false })
	local shine = Instance.new("PointLight")
	shine.Color, shine.Range, shine.Brightness, shine.Shadows, shine.Parent = Color3.fromHex("A56BFF"), 22, 1.4, false, gems

	-- The whale. Its head looks along the hall, over the stairs.
	local fish = Instance.new("Folder")
	fish.Name, fish.Parent = "Thing", home
	local hang = at(0, WHALE, 2)
	ShopDress.Put(fish, "HangingWhale", place(hang) * look(way))
	CollectionService:AddTag(fish, "HangingWhale")
	local ropes = Instance.new("Folder")
	ropes.Name, ropes.Parent = "Ropes", home
	ShopDress.Put(ropes, "Ropes", place(hang + Vector3.yAxis * 10.15 + way * 0.5) * look(way), Vector3.new(1, 1.35, 1), true)
	local crank = at(0, Great.Landing + 4.6, -39.4)
	local lever = block(home, "WhaleLever", Vector3.new(1.8, 3.4, 1.4), crank + way * 0.7, colors.trim, { Transparency = if ShopDress.Has("CellLever") then 1 else 0, CanCollide = false, CanQuery = false })
	ShopDress.Put(lever, "CellLever", place(crank + way * 0.05) * look(way), nil, true)

	-- How high the floor is, for whatever is dropped on the stairs. Eight studs of landing, then twelve steps.
	local function height(x: number, z: number): number
		local off = Vector3.new(x, 0, z) - middle
		local u, v = math.abs(off:Dot(across)), off:Dot(way) + 40
		if v < 0 or v > 26.7 or u > 22 then
			return 0
		elseif v < 8.6 then
			return if u < 16.6 then Great.Landing else 0
		end
		return if u > 5.4 then math.clamp(math.ceil((26.7 - v) / 1.5), 1, 12) else 0
	end
	return {
		bays = bays, height = height, loot = { at(-10, Great.Landing + 1.1, -34), at(10, Great.Landing + 1.1, -34) },
		whale = { home = fish, x = hang.X, z = hang.Z, high = WHALE, reach = 17, lever = lever, stand = place(at(0, 0, -34)) },
	}
end

return Great
