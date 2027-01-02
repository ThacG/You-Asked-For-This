--!strict
-- Stopped time: everything inside a ball turns steel blue, and nothing outside it does. No screen effect could do that, so the things themselves
-- change for a moment: a sheet of the maps gives way to its blue second picture (scripts/art/still.py), plain parts, signs and lamps get a blue
-- of the same brightness, the ground gets blue soils, cell by cell, and on wide floors and walls lies a disc (scripts/art/stilldisc.py) where the
-- ball cuts them. Only looks, only on this screen. Whoever moves by itself is left out, those are cut out by GearFx.Shown.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Art = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Art"))
local Stills = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Stills"))

local Still = {}

local CELL = 4 -- of the ground
local WIDE = 26 -- from here on a part is cut by the ball instead of turning as a whole
local SLACK = 12 -- studs further, because the middle may still move before it begins
local BUDGET = 0.0025 -- seconds of looking for things in one frame
local LAMP = Color3.fromRGB(150, 205, 255)
local RAMP = { { 0, Color3.fromRGB(8, 15, 32) }, { 0.35, Color3.fromRGB(36, 60, 94) }, { 0.7, Color3.fromRGB(96, 132, 170) }, { 1, Color3.fromRGB(204, 226, 244) } } :: { { any } } -- as in still.py

local X, Y, Z = Vector3.xAxis, Vector3.yAxis, Vector3.zAxis
-- Which way a picture on each side runs: out of the part, to its right, down
local SIDES = {
	{ Enum.NormalId.Front, -Z, -X, -Y }, { Enum.NormalId.Back, Z, X, -Y }, { Enum.NormalId.Right, X, -Z, -Y },
	{ Enum.NormalId.Left, -X, Z, -Y }, { Enum.NormalId.Top, Y, -X, -Z }, { Enum.NormalId.Bottom, -Y, X, -Z },
} :: { { any } }

type One = { part: BasePart, far: number, on: () -> (), off: () -> () }
type Cut = { part: BasePart, side: { any }, art: Texture? }
type Cell = { far: number, at: Vector3, x: number, y: number, z: number, was: number }
export type Field = { at: Vector3, reach: number, things: { One }, cuts: { Cut }, cells: { Cell }, region: Region3?, blue: { [number]: number }, done: number, ground: number, radius: number, over: boolean }

-- The blue of the same brightness.
function Still.blue(color: Color3): Color3
	local shade = math.clamp((color.R * 0.299 + color.G * 0.587 + color.B * 0.114 - 0.45) * 1.18 + 0.47, 0, 1)
	for i = 2, #RAMP do
		if shade <= RAMP[i][1] then
			return RAMP[i - 1][2]:Lerp(RAMP[i][2], (shade - RAMP[i - 1][1]) / (RAMP[i][1] - RAMP[i - 1][1]))
		end
	end
	return RAMP[#RAMP][2]
end

-- The blue second picture of a sheet, nil if it has none.
function Still.of(picture: string): string?
	local name = string.match(picture, "doubleg_run/Sheet%-(.+%.png)$") or string.match(picture, "doubleg_run/(CreaturePalette%d+%.png)$")
	if name then
		local who = string.match(name, "^%a+")
		return if RunService:IsStudio() and who ~= "Gear" then `rbxasset://textures/doubleg_run/Still-{name}` else nil
	end
	local id = Stills[tonumber(string.match(picture, "(%d+)$")) or 0]
	return if id then `rbxassetid://{id}` else nil
end

local function swap(list: { One }, part: BasePart, item: any, property: string, new: any)
	local was = item[property]
	if was == new then
		return
	end
	table.insert(list, {
		part = part, far = 0,
		on = function()
			was = item[property]
			item[property] = new
			new = item[property] -- a colour comes back rounded
		end,
		off = function()
			if item[property] == new then -- or somebody else changed it in the meantime
				item[property] = was
			end
		end,
	})
end

-- Does it belong to somebody or something that moves by itself, or to an effect?
local function alive(part: Instance): boolean
	local on = part.Parent
	while on and on ~= workspace do
		if on:IsA("Camera") or on.Name == "GearWorld" or on.Name == "GearEffects" or on:GetAttribute("Creature") ~= nil or (on:IsA("Model") and on:FindFirstChildOfClass("Humanoid") ~= nil) then
			return true
		end
		on = on.Parent
	end
	return false
end

local function away(part: BasePart, at: Vector3): number
	local half, to = part.Size / 2, part.CFrame:PointToObjectSpace(at)
	return (to - Vector3.new(math.clamp(to.X, -half.X, half.X), math.clamp(to.Y, -half.Y, half.Y), math.clamp(to.Z, -half.Z, half.Z))).Magnitude
end
-- From where on the whole of it turns: not as soon as a corner is inside.
local function turns(part: BasePart, at: Vector3): number
	return away(part, at) + 0.35 * math.min(math.max(part.Size.X, part.Size.Y, part.Size.Z), 14)
end

local function signs(list: { One }, part: BasePart)
	for _, item in part:GetDescendants() do
		if item:IsA("GuiObject") then
			swap(list, part, item, "BackgroundColor3", Still.blue(item.BackgroundColor3))
			if item:IsA("TextLabel") then
				swap(list, part, item, "TextColor3", Still.blue(item.TextColor3))
			elseif item:IsA("ImageLabel") then
				swap(list, part, item, "ImageColor3", Still.blue(item.ImageColor3))
			end
		elseif item:IsA("UIStroke") then
			swap(list, part, item, "Color", Still.blue(item.Color))
		elseif item:IsA("Light") or item:IsA("SurfaceAppearance") then
			swap(list, part, item, "Color", LAMP)
		elseif item:IsA("Decal") then -- Textures too
			swap(list, part, item, "Color3", Still.blue(item.Color3):Lerp(LAMP, 0.5))
		end
	end
end

local function ground(field: Field)
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if not terrain then
		return
	end
	local span = Vector3.one * (field.reach + SLACK)
	local region = Region3.new(field.at - span, field.at + span):ExpandToGrid(CELL)
	local read = terrain:ReadVoxelChannels(region, CELL, { "SolidMaterialIndex", "SolidOccupancy" })
	local low = region.CFrame.Position - region.Size / 2
	local free = 63
	for x, sheet in read.SolidMaterialIndex do
		for y, row in sheet do
			for z, slot in row do
				if slot >= 2 and read.SolidOccupancy[x][y][z] > 0 then
					local middle = low + (Vector3.new(x, y, z) - Vector3.one / 2) * CELL
					local far = (middle - field.at).Magnitude
					if far <= span.X then
						if not field.blue[slot] then
							local base, _, color = terrain:GetMaterialSlot(slot)
							while free >= 2 and terrain:GetMaterialSlot(free) do
								free -= 1
							end
							if not base or free < 2 then
								return
							end
							local own = terrain:GetAttribute("Soil" .. slot)
							local blue = Still.blue(if typeof(own) == "Color3" then own else color)
							terrain:SetMaterialSlot(free, base, "", Color3.new(blue.R * 0.74, blue.G * 0.72, blue.B * 0.7)) -- the ground shows its colour stronger than a picture does
							field.blue[slot] = free
						end
						table.insert(field.cells, { far = far, at = middle, x = x, y = y, z = z, was = slot })
					end
				end
			end
		end
	end
	if next(field.blue) then
		field.region = region
		terrain:SetMaterialColor(Enum.Material.Asphalt, terrain:GetMaterialColor(Enum.Material.Asphalt)) -- see Soils
	end
end

-- Looks for everything inside the ball, a little in every frame. skip: what belongs to the effect itself.
function Still.field(at: Vector3, reach: number, skip: Instance?): Field
	local field: Field = { at = at, reach = reach, things = {}, cuts = {}, cells = {}, region = nil, blue = {}, done = 0, ground = 0, radius = 0, over = false }
	task.spawn(function()
		local things, since, pictures = {}, os.clock(), {}
		for _, part in workspace:GetDescendants() do
			if os.clock() - since > BUDGET then
				task.wait()
				since = os.clock()
			end
			if field.over then
				return
			end
			if not part:IsA("BasePart") or part:IsA("Terrain") or part.Transparency == 1 or (skip and part:IsDescendantOf(skip)) then
				continue
			end
			local far, long = away(part, at), math.max(part.Size.X, part.Size.Y, part.Size.Z)
			if far > reach + SLACK or alive(part) then
				continue
			end
			if long > WIDE and part:IsA("Part") and part.Shape == Enum.PartType.Block then
				for _, side in SIDES do
					table.insert(field.cuts, { part = part, side = side, art = nil })
				end
				continue
			end
			local picture = if part:IsA("MeshPart") then part.TextureID else ""
			if picture == "" then
				swap(things, part, part, "Color", Still.blue(part.Color))
			else
				local new = Still.of(picture)
				if not new then
					continue
				end
				pictures[new] = true
				swap(things, part, part, "TextureID", new)
			end
			signs(things, part)
		end
		field.things = things
		Still.centre(field, field.at)
		Still.load(pictures)
	end)
	local ok, why = pcall(ground, field)
	if not ok then
		warn("The ground keeps its colours: " .. tostring(why))
	end
	return field
end

-- It happens here. Only before it grows.
function Still.centre(field: Field, at: Vector3)
	if field.done > 0 then
		return
	end
	field.at = at
	for _, one in field.things do
		one.far = turns(one.part, at)
	end
	table.sort(field.things, function(a: One, b: One)
		return a.far < b.far
	end)
	for _, cell in field.cells do
		cell.far = (cell.at - at).Magnitude
	end
end

-- Gets pictures before they are needed.
function Still.load(pictures: { [string]: boolean })
	local list = {}
	for picture in pictures do
		local decal = Instance.new("Decal")
		decal.Texture = picture
		table.insert(list, decal)
	end
	if #list > 0 then
		task.spawn(function()
			pcall(function()
				game:GetService("ContentProvider"):PreloadAsync(list)
			end)
		end)
	end
end

-- Lays the disc where the ball cuts one side of a wide part.
local function cut(one: Cut, at: Vector3, radius: number)
	local part, side = one.part, one.side
	local out, right, down = side[2] :: Vector3, side[3] :: Vector3, side[4] :: Vector3
	local half = part.Size / 2
	local to = part.CFrame:PointToObjectSpace(at)
	local off = to:Dot(out) - half:Dot(out:Abs())
	local wide, high = part.Size:Dot(right:Abs()), part.Size:Dot(down:Abs())
	local u, v = to:Dot(right) + wide / 2, to:Dot(down) + high / 2 -- from the corner where the picture begins
	local r = math.sqrt(math.max(0, radius * radius - off * off))
	local near = (Vector2.new(u, v) - Vector2.new(math.clamp(u, 0, wide), math.clamp(v, 0, high))).Magnitude
	local need = math.max(u, wide - u, v, high - v) + r -- the picture begins again after its own width
	local times = if need <= 6 * r then 6 elseif need <= 16 * r then 16 else 0
	if r < 0.6 or near >= r or times == 0 or off < 0 then -- a side that looks away from the middle is not seen from in there
		if one.art then
			one.art.Transparency = 1
		end
		return
	end
	local art = one.art
	if not art then
		art = Instance.new("Texture")
		art.Name, art.Face, art.Color3, art.ZIndex, art.Parent = "Still", side[1], Color3.fromRGB(78, 112, 150), 9, part
		one.art = art
	end
	local tile = times * r
	art.Texture = Art.of(if times == 6 then "FxStillNear.png" else "FxStillFar.png")
	art.StudsPerTileU, art.StudsPerTileV, art.OffsetStudsU, art.OffsetStudsV, art.Transparency = tile, tile, tile / 2 - u, tile / 2 - v, 0
end

local function soil(field: Field, radius: number)
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if not terrain or not field.region then
		return
	end
	local read = terrain:ReadVoxelChannels(field.region, CELL, { "SolidMaterialIndex", "SolidOccupancy", "LiquidOccupancy" })
	local index, changed = read.SolidMaterialIndex, false
	for _, cell in field.cells do
		local blue = field.blue[cell.was]
		local now = index[cell.x][cell.y][cell.z]
		local want = if cell.far <= radius then blue else cell.was
		if now ~= want and (now == cell.was or now == blue) then -- not if the ground itself has changed meanwhile
			index[cell.x][cell.y][cell.z] = want
			changed = true
		end
	end
	if changed then
		terrain:WriteVoxelChannels(field.region, CELL, { SolidMaterialIndex = index, SolidOccupancy = read.SolidOccupancy, LiquidOccupancy = read.LiquidOccupancy })
	end
end

-- Somebody who moves by itself, piece by piece. on: false gives its own colours back.
local dressed: { [BasePart]: { picture: string, color: Color3 } } = setmetatable({}, { __mode = "k" }) :: any
function Still.dress(part: BasePart, on: boolean)
	local was = dressed[part]
	if on and not was then
		local picture = if part:IsA("MeshPart") then part.TextureID else ""
		local new = Still.of(picture)
		dressed[part] = { picture = picture, color = part.Color }
		if new and part:IsA("MeshPart") then
			part.TextureID = new
		elseif picture == "" then
			part.Color = Still.blue(part.Color)
		end
	elseif was and not on then
		dressed[part] = nil
		part.Color = was.color
		if part:IsA("MeshPart") then
			part.TextureID = was.picture
		end
	end
end

-- Blue up to here, and everything further out as it was. Grows and shrinks.
function Still.to(field: Field, radius: number)
	radius = math.clamp(radius, 0, field.reach)
	while field.done < #field.things and field.things[field.done + 1].far <= radius do
		field.done += 1
		pcall(field.things[field.done].on) -- it may have been broken in the meantime
	end
	while field.done > 0 and field.things[field.done].far > radius do
		pcall(field.things[field.done].off)
		field.done -= 1
	end
	if radius == field.radius then
		return
	end
	field.radius = radius
	for _, one in field.cuts do
		if one.part.Parent then
			cut(one, field.at, radius)
		end
	end
	if math.abs(radius - field.ground) >= 7 or radius == 0 or radius == field.reach then -- the cells are four wide
		field.ground = radius
		pcall(soil, field, radius)
	end
end

function Still.free(field: Field)
	if field.over then
		return
	end
	Still.to(field, 0)
	field.over = true
	for _, one in field.cuts do
		if one.art then
			one.art:Destroy()
		end
	end
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	for _, slot in field.blue do
		if terrain then
			terrain:ResetMaterialSlot(slot)
		end
	end
	table.clear(field.blue)
end

return Still
