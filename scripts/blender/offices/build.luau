--!strict
-- Builds the hall with the sixteen offices from locally staged meshes. Written into Studio by scripts/blender/offices/stage.py.
-- Every mesh is made once and copied, so that Roblox can draw equal ones together.
local AssetService, Http = game:GetService("AssetService"), game:GetService("HttpService")
local BASE = "rbxasset://textures/doubleg_run/"
local data = Http:JSONDecode([==[__DATA__]==])
local GLOW = { warm = "FFD79A", yellow = "FFE2A0", mint = "3A8C6E" } -- neon burns brighter than its colour
local TILE = { felt = "OfficeFelt", wall = "OfficeWallPlum", floor = "OfficeFloorOak" }
local BLOCK = { planks = { "OfficePlanks", 16, "C98249" }, wood = { "OfficeWood", 24, "7E4648" }, cover = { "OfficeCover", 10, "7557B8" } } :: { [string]: { any } }
local FORWARD = { ExitDoor = 0.45 } -- its glow stands clear of the wall, whose picture would show through it
local STOPS = { Plinth = true, PlinthHigh = true, OfficeDesk = true, LiftCar = true, EndDoorLeaf = true } -- everything else has a simple block, or none
local SHADOW = { OfficeDesk = true, OfficeChair = true, PencilLamp = true, FoldStairs = true, ArchiveBox = true, ArchiveBoxB = true }

return function(): string
	local old = workspace:FindFirstChild("OfficeHall")
	if old then
		old:Destroy()
	end
	local home = CFrame.new(data.at[1], data.at[2], data.at[3])
	local root = Instance.new("Folder")
	root.Name = "OfficeHall"
	local function folder(name: string, parent: Instance): Folder
		local new = Instance.new("Folder")
		new.Name, new.Parent = name, parent
		return new
	end
	local groups: { [string]: Folder } = { Hall = folder("Hall", root), EndRoom = folder("EndRoom", root) }
	for i = 1, 16 do
		groups["Office" .. i] = folder("Office" .. i, root)
	end
	local solids, meshes = folder("Collision", root), 0

	local made: { [string]: { { part: MeshPart, centre: Vector3, slot: string } } } = {}
	local waiting, failed = 0, {}
	for name, parts in data.models do
		made[name] = {}
		for _, v in parts do
			waiting += 1
			task.spawn(function()
				local ok, part = pcall(function()
					return AssetService:CreateMeshPartAsync(Content.fromUri(BASE .. v.file), { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Automatic })
				end)
				if ok then
					part.Size, part.Anchored, part.Material = Vector3.new(v.size[1], v.size[2], v.size[3]), true, Enum.Material.SmoothPlastic
					part.CanCollide, part.CanTouch, part.CanQuery = STOPS[name] == true, false, STOPS[name] == true
					part.CastShadow = SHADOW[name] == true
					local glow = string.match(v.slot, "^Glow_(.+)")
					local tile = string.match(v.slot, "^Tile_(.+)")
					if glow then
						part.Material, part.Color = Enum.Material.Neon, Color3.fromHex(GLOW[glow] or GLOW.warm)
					else
						part.Color, part.TextureID = Color3.new(1, 1, 1), BASE .. (if tile then TILE[tile] .. ".png" else v.sheet)
					end
					table.insert(made[name], { part = part, centre = Vector3.new(v.centre[1], v.centre[2], v.centre[3] + (if glow then FORWARD[name] or 0 else 0)), slot = v.slot })
				else
					table.insert(failed, v.file .. ": " .. tostring(part))
				end
				waiting -= 1
			end)
		end
	end
	while waiting > 0 do
		task.wait()
	end

	-- Puts a model somewhere. Its main part gets the name, others the name and what they are, such as TrimGlow.
	local function put(model: string, name: string, cf: CFrame, scale: number, parent: Instance): MeshPart?
		local main: MeshPart? = nil
		for _, v in made[model] do
			local part = v.part:Clone()
			local first = v.slot == "Body" or #made[model] == 1
			part.Name = if first then name elseif string.sub(v.slot, 1, 4) == "Glow" then name .. "Glow" else name .. "Tile"
			part.Size *= scale
			part.CFrame = cf * CFrame.new(v.centre * scale)
			part.Parent = parent
			meshes += 1
			if first then
				main = part
			end
		end
		return main
	end
	local function spot(v: { number }): CFrame
		return home * CFrame.new(v[1], v[2], v[3]) * CFrame.Angles(0, math.rad(v[4] or 0), 0)
	end
	local AROUND = CFrame.Angles(0, math.pi, 0) -- our models look along +Z, a character along -Z
	local function mark(name: string, size: Vector3, cf: CFrame, parent: Instance): Part -- a place for the code, nobody sees or touches it
		local part = Instance.new("Part")
		part.Name, part.Size, part.CFrame, part.Transparency = name, size, cf, 1
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
		part.Parent = parent
		return part
	end
	local function attach(part: BasePart, name: string, cf: CFrame)
		local new = Instance.new("Attachment")
		new.Name = name
		new.Parent = part
		new.CFrame = part.CFrame:ToObjectSpace(cf)
	end

	for i, p in data.place do
		local cf = home * CFrame.new(p.at[1], p.at[2], p.at[3]) * CFrame.Angles(0, math.rad(p.yaw), 0)
		local part = put(p.m, p.name, cf, p.scale, groups[p.group])
		if part then
			local stand = string.match(p.name, "^Stand(%d+)$")
			if stand then
				local up = if p.m == "Shelf" then 0 elseif p.m == "Plinth" then 1.9 else 2.9
				part:SetAttribute("Number", tonumber(stand))
				attach(part, "Item", cf * CFrame.new(0, up, 0))
				attach(part, "Sign", cf * CFrame.new(0, if p.m == "Shelf" then -0.22 else up * 0.5 - 0.12, 1.86))
			elseif p.name == "Plate" then
				attach(part, "Text", cf * CFrame.new(0, 0, 0.36))
			elseif p.name == "LikeSpot" then
				attach(part, "Prompt", cf * CFrame.new(0, 3.6, 0))
			elseif p.name == "Chair" then
				attach(part, "Sit", cf * CFrame.new(0, 2.1, 0))
			elseif p.name == "EndDoorLeaf" then
				part.PivotOffset = part.CFrame:ToObjectSpace(cf) -- PivotTo turns it around its hinges
			end
		end
		if i % 120 == 0 then
			task.wait()
		end
	end

	for name, a in data.anchors do
		if string.sub(name, 1, 6) == "Office" then
			local office = groups[name]
			mark("Door", Vector3.new(19, 10.8, 1), spot(a.Door), office)
			mark("Spawn", Vector3.new(4, 0.2, 4), spot(a.Spawn) * AROUND, office)
			mark("Inside", Vector3.new(4, 0.2, 4), spot(a.Inside) * AROUND, office)
			for k, v in { Number = tonumber(string.sub(name, 7)), Floor = a.floor, Side = if a.side < 0 then "Left" else "Right" } :: { [string]: any } do
				office:SetAttribute(k, v)
			end
			local wall, floor = office:FindFirstChild("Wall") :: MeshPart, office:FindFirstChild("Floor") :: MeshPart
			wall.TextureID, floor.TextureID = BASE .. a.wall .. ".png", BASE .. a.paint .. ".png"
			local vacant = put("VacantNote", "Vacant", spot(a.Spawn) * CFrame.Angles(0, math.pi, 0) * CFrame.new(-3.2, 5.2, -28.2), 1, office)
			if vacant then
				vacant.Transparency = 1 -- the code shows it while the office belongs to nobody
			end
		elseif name == "Hall" then
			mark("Arrive", Vector3.new(16, 0.2, 8), spot(a.Arrive) * AROUND, groups.Hall)
			mark("Exit", Vector3.new(9, 10, 1.5), spot(a.Exit), groups.Hall)
			mark("EndSign", Vector3.new(4, 0.9, 0.05), spot(a.EndSign) * AROUND, groups.Hall)
			mark("EndGlow", Vector3.new(5, 0.2, 0.2), spot(a.EndGlow) * AROUND, groups.Hall)
			mark("EndSpot", Vector3.new(4, 0.2, 4), spot(a.EndSpot) * AROUND, groups.Hall)
		else
			local lift = folder(name, root)
			for k, v in a do
				mark(k, Vector3.new(2, 0.2, 2), spot(v), lift)
			end
			local car = groups.Hall:FindFirstChild(if name == "LiftL" then "LiftCarL" else "LiftCarR")
			if car then
				car.Name, car.Parent = "Car", lift
			end
		end
	end

	for _, s in data.solid do
		local part = Instance.new("Part")
		part.Name, part.Anchored, part.CanTouch = s.name, true, false
		part.Size = Vector3.new(s.size[1], s.size[2], s.size[3])
		part.CFrame = home * CFrame.new(s.at[1], s.at[2], s.at[3]) * CFrame.Angles(0, 0, math.rad(s.tilt))
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		local look = if s.look then BLOCK[s.look] else nil
		if look then
			part.Material, part.Color = Enum.Material.SmoothPlastic, Color3.fromHex(look[3])
			local size = part.Size
			local faces = s.faces or if size.Y <= size.X and size.Y <= size.Z then { "Top", "Bottom" } elseif size.X <= size.Z then { "Left", "Right" } else { "Front", "Back" }
			for _, face in faces do
				local paint = Instance.new("Texture")
				paint.Texture, paint.Face = BASE .. look[1] .. ".png", (Enum.NormalId :: any)[face]
				paint.StudsPerTileU, paint.StudsPerTileV = look[2], look[2]
				paint.Parent = part
			end
		else
			part.Transparency, part.CastShadow, part.CanQuery = 1, false, false
		end
		part.Parent = solids
	end

	for _, s in data.sheet do -- the wooden floors
		local part = made.RoomFloor[1].part:Clone()
		part.Name, part.TextureID = "Planks", BASE .. BLOCK.planks[1] .. ".png"
		part.Size = Vector3.new(s.size[1], part.Size.Y, s.size[2])
		part.CFrame = home * CFrame.new(s.at[1], s.at[2], s.at[3])
		part.Parent = groups.Hall
		meshes += 1
	end

	for _, v in data.lights do
		local bulb = mark(v.name, Vector3.new(0.4, 0.4, 0.4), home * CFrame.new(v.at[1], v.at[2], v.at[3]), groups[v.group])
		local light: any = Instance.new(if v.spot then "SpotLight" else "PointLight")
		light.Color, light.Range, light.Brightness, light.Shadows = Color3.fromRGB(v.colour[1], v.colour[2], v.colour[3]), v.range, v.bright, v.shadows == true
		if v.spot then
			light.Angle, light.Face = v.spot, Enum.NormalId.Bottom
		end
		light.Parent = bulb
	end
	root.Parent = workspace
	return string.format("%d mesh parts, %d instances%s", meshes, #root:GetDescendants(), if #failed > 0 then ", MISSING: " .. table.concat(failed, ", ") else "")
end
