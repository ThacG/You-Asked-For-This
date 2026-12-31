--!strict
-- The hotel's lobby: a high room with the brass lift in the middle of its back wall, the curved stairs round it (a piece of the plan),
-- and the chandelier over the floor. Rooms calls this for the great room. The lift's gate, dial and buttons are HotelActs'.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Art = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Art"))
local Furniture = require(ReplicatedStorage.Run.Furniture)
local Hotel = require(ReplicatedStorage.Run.Hotel)
local ShopDress = require(script.Parent.ShopDress)

local Lobby = {}

local TALL = 30    -- the brass lift and its dial are 26 high
local CRYSTAL = 15 -- where the foot of the chandelier hangs
local DESK = 5.95    -- the top of the reception
local ROPE = Color3.fromHex("E8E0CE")

-- The boxes of a piece, shown while there is no model. See Furniture for their layout.
function Lobby.Stand(home: Instance, kind: string, at: CFrame): BasePart?
	local row, ready = Furniture.List[kind], ShopDress.Has(kind)
	local first: BasePart? = nil
	for i, solid in row.solids or {} do
		local part = Instance.new("Part")
		part.Name, part.Size, part.CFrame = if i == 1 then kind else "Solid", Vector3.new(solid[4], solid[5], solid[6]), at * CFrame.new(solid[1], solid[2], solid[3])
		part.Color, part.Material, part.Anchored = Color3.fromHex(row.color), Enum.Material.SmoothPlastic, true
		part.Transparency, part.CastShadow, part.Parent = if ready then 1 else 0, not ready, home
		first = first or part
	end
	ShopDress.Put(home, kind, at)
	return first
end

-- box: the hall in map space. back: which wall the stairs lean on. low: how high the ordinary walls are. tools: place, block and paper.
function Lobby.Build(home: Instance, box: any, back: number, low: number, tools: any, colors: { edge: Color3, trim: Color3, glow: Color3, ceiling: Color3 }): any
	local place, block, paper = tools.place, tools.block, tools.paper
	local way = ({ [0] = Vector3.new(0, 0, 1), Vector3.new(1, 0, 0), Vector3.new(0, 0, -1), Vector3.new(-1, 0, 0) } :: { [number]: Vector3 })[back]
	local across = Vector3.new(way.Z, 0, way.X)
	local middle = Vector3.new(box.x, 0, box.z)
	local function at(u: number, y: number, v: number): Vector3 -- u along the back wall, v from the middle towards the front
		return middle + across * u + way * v + Vector3.yAxis * y
	end
	local turn = CFrame.Angles(0, math.atan2(-way.X, way.Z), 0) -- the map runs mirrored along X
	local LOOSE = { CanCollide = false, CanQuery = false, CastShadow = false }

	for _, face in { way, -way, across, -across } do
		local side = Vector3.new(math.abs(face.Z), 0, math.abs(face.X))
		local thick = Vector3.new(math.abs(face.X), 0, math.abs(face.Z))
		local out = middle - face * 40
		local wall = block(home, "Wall", side * 80 + thick + Vector3.yAxis * (TALL - low), out + Vector3.yAxis * ((TALL + low) / 2 - 0.1), colors.edge, { CastShadow = false })
		paper(wall, side.X > 0.5, TALL - low)
		local dressed = ShopDress.Has("GalleryRail") and ShopDress.Has("GuestLeaf")
		local behind = face == way -- the real gallery runs along this wall, so nothing hangs over its floor
		local deep = if not dressed then 2.2 elseif behind then 0.8 else 4.2
		block(home, "Ledge", side * 80 + Vector3.yAxis * 0.9 + thick * deep, out + face * deep / 2 + Vector3.yAxis * (low - 0.5), colors.trim, { CastShadow = false })
		if dressed then -- a floor upstairs that nobody reaches: a balustrade, and doors that stay shut
			local along, look = if face == way or face == -way then across else way, CFrame.Angles(0, math.atan2(-face.X, face.Z), 0)
			for i = -2.5, if behind then -3 else 2.5 do
				ShopDress.Put(home, "GalleryRail", place(out + face * 3.5 + along * i * 12.2 + Vector3.yAxis * (low - 0.05)) * look, Vector3.new(12.2 / 13, 1, 1), true)
			end
			for i = -1, 1 do
				local foot = out + face * 0.6 + along * i * 13 + Vector3.yAxis * (if behind then Hotel.Gallery else low - 0.05)
				ShopDress.Put(home, "GuestDoor", place(foot) * look, nil, true)
				ShopDress.Put(home, "GuestLeaf", place(foot + Vector3.yAxis * 4.5) * look, nil, true)
			end
			for _, u in { -35, 35 } do -- beside the openings, they carry the floor
				Lobby.Stand(home, "HallColumn", place(out + face * 1.5 + along * u - Vector3.yAxis * 0.1) * look)
			end
		end
		for _, u in { -26, 26 } do
			local spot = out + face * 1.2 + (if face == way or face == -way then across else way) * u + Vector3.yAxis * 20
			local fabric = ShopDress.Has("FabricLamp")
			if fabric then
				ShopDress.Put(home, "FabricLamp", place(spot + face * 0.6 + Vector3.yAxis * 1.4) * CFrame.Angles(0, math.atan2(-face.X, face.Z), 0), Vector3.one * 1.4, true)
			end
			local lamp = block(home, "Lamp", Vector3.new(1.2, 1.8, 1.2), if fabric then spot + face * 4 + Vector3.yAxis * 3 else spot, colors.glow, { Material = Enum.Material.Neon, Transparency = if fabric then 1 else 0, CanCollide = false, CanQuery = false, CastShadow = false })
			local light = Instance.new("PointLight")
			light.Name, light.Range, light.Brightness, light.Color, light.Shadows, light.Parent = "SurfaceLight", 46, if fabric then 0.6 else 1.2, colors.glow, false, lamp
			lamp:SetAttribute("State", "On")
			CollectionService:AddTag(lamp, "ShopLamp")
		end
	end
	local ceiling = block(home, "Ceiling", Vector3.new(box.w, 1, box.d), Vector3.new(box.x, TALL + 0.4, box.z), colors.ceiling, { CastShadow = false })

	-- The brass lift. Its folder is left alone when walls break.
	local lift = Instance.new("Folder")
	lift.Name, lift.Parent = "Lift", home
	local centre = at(0, 0, Hotel.Forward + 13.65 - 40)
	Lobby.Stand(lift, "BrassLift", place(Vector3.new(centre.X, -0.1, centre.Z)) * turn)

	local cabin = block(lift, "CabinLamp", Vector3.one * 0.6, at(0, 9.6, Hotel.Forward + 13.65 - 40), colors.glow, { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false })
	local warm = Instance.new("PointLight")
	warm.Range, warm.Brightness, warm.Color, warm.Shadows, warm.Parent = 15, 1.1, colors.glow, false, cabin

	-- A red runner from the lift to the front.
	local function carpet(wide: number, long: number, spot: Vector3, thick: number) -- one picture across, repeated along its length
		local mat = block(home, "Carpet", Vector3.new(wide, thick, long), spot, Color3.fromHex("74212A"), { Material = Enum.Material.Fabric, CanCollide = false, CanQuery = false, CastShadow = false })
		mat.CFrame = place(spot) * turn
		local art = Instance.new("Texture")
		art.Texture, art.Face, art.StudsPerTileU, art.StudsPerTileV, art.Parent = Art.of("PlaceSurfaceHotelRug.png"), Enum.NormalId.Top, wide, wide, mat
	end
	carpet(12, 48, at(0, -0.06, 11.8), 0.08)
	for _, side in { -1, 1 } do -- where people sit and where the piano stands
		carpet(16, 20, at(side * 26, -0.07, 27), 0.07)
	end
	carpet(14, 14, at(27, -0.07, 6), 0.07)
	if ShopDress.Has("FlowerVase") then
		for _, v in { -3.5, 13.5 } do
			ShopDress.Put(home, "FlowerVase", place(at(-28.5, DESK, v)), nil, true)
		end
	end

	-- The chandelier, and the rope that holds it, tied to the rail of the gallery.
	local crystal = Instance.new("Folder")
	crystal.Name, crystal.Parent = "Thing", home
	local hang = at(0, CRYSTAL, 12)
	if ShopDress.Has("Chandelier") then
		ShopDress.Put(crystal, "Chandelier", place(hang) * turn)
	else
		local brass = Color3.fromHex(Furniture.List.Chandelier.color)
		for i = 0, 7 do
			local round = CFrame.Angles(0, i * math.pi / 4, 0):VectorToWorldSpace(Vector3.xAxis)
			local arm = block(crystal, "Chandelier", Vector3.new(8, 0.5, 0.5), hang + round * 4 + Vector3.yAxis * 6, brass, LOOSE)
			arm.CFrame = place(hang + round * 4 + Vector3.yAxis * 6) * CFrame.Angles(0, i * math.pi / 4, 0)
			block(crystal, "Chandelier", Vector3.new(1, 3, 1), hang + round * 8 + Vector3.yAxis * 4.5, Color3.fromHex("CFEFF7"), { Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, CastShadow = false })
		end
		block(crystal, "Chandelier", Vector3.new(1.4, 10, 1.4), hang + Vector3.yAxis * 8, brass, LOOSE)
		block(crystal, "Chandelier", Vector3.new(3, 3, 3), hang + Vector3.yAxis * 2, Color3.fromHex("CFEFF7"), LOOSE)
	end
	local light = Instance.new("PointLight")
	light.Range, light.Brightness, light.Color, light.Shadows = 44, 0.7, colors.glow, false
	light.Parent = crystal:FindFirstChildWhichIsA("BasePart", true)
	CollectionService:AddTag(crystal, "HangingWhale") -- clients let it drop the way the museum's whale does, see SightsController

	local rope = Instance.new("Folder")
	rope.Name, rope.Parent = "Thing", home
	rope:AddTag("HotelRope")
	block(rope, "Rope", Vector3.new(0.3, TALL - CRYSTAL - 13, 0.3), at(0, (TALL + CRYSTAL + 13) / 2, 12), ROPE, LOOSE)
	local tie = at(10, Hotel.Gallery, 4 - 40)
	block(rope, "Rope", Vector3.new(0.25, TALL - Hotel.Gallery, 0.25), tie + Vector3.yAxis * (TALL - Hotel.Gallery) / 2, ROPE, LOOSE)
	local lever = block(home, "RopeKnot", Vector3.new(1.4, 1.4, 1.4), tie + Vector3.yAxis * 3, ROPE, { CanCollide = false, CanQuery = false })
	if ShopDress.Has("ChandelierRope") then
		lever.Transparency = 1
		ShopDress.Put(rope, "ChandelierRope", place(tie + Vector3.yAxis * 4) * turn)
	end

	return {
		bays = {}, ceiling = ceiling,
		loot = { at(-20, 1.1, 30), at(22, 1.1, 8), at(0, 1.1, -36.5) + Vector3.zero },
		height = function(x: number, z: number): number
			local off = Vector3.new(x, 0, z) - middle
			local u, v = math.abs(off:Dot(across)), off:Dot(way) + 40
			if v > 26.65 or v < 0.65 or u > 30 then
				return 0
			elseif v < 8.65 then
				return Hotel.Gallery -- the landings and the gallery behind the lift
			end
			local j = math.clamp(math.floor((26.65 - v) / 1.5), 0, 11)
			local offset = u - 17 - 5 * math.sin(math.pi * j / 11)
			return if math.abs(offset) < 5 then j + 1 else 0
		end,
		whale = {
			home = crystal, x = hang.X, z = hang.Z, high = CRYSTAL, reach = 10, lever = lever, stand = place(tie),
			kind = "Chandelier", w = 18, d = 18, hall = { x = box.x, z = box.z, w = box.w, d = box.d },
		},
	}
end

return Lobby
