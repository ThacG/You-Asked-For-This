--!strict
-- What the course looks like. It only exists on the client of the player it belongs to. A model called like the piece in
-- ReplicatedStorage.CoursePieces is used as soon as there is one, until then the plain shapes of Pieces. Two ways are understood: a Model
-- whose pivot is the middle of its underside, or MeshParts named after the piece with the attribute Centre, as in LootPieces.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Tutorial")
local Course = require(Shared:WaitForChild("Course"))
local Pieces = require(Shared:WaitForChild("Pieces"))
local Evening = require(script.Parent:WaitForChild("Evening"))

-- Glowing parts come out far stronger and yellower than they are painted. These look like warm paper lamps and thin violet light.
local CALM = { e8943c = Color3.fromHex("9A7248"), ee9a4a = Color3.fromHex("9A7248"), ["6a45e0"] = Color3.fromHex("5C4A84") }
local MATT = { "^Floor[A-Z]", "^Wall[A-Z]", "^Divider", "^Box", "^Door" } -- painted cardboard: no shine of the sun on it
local SHINY = { WallClock = true, WallLamp = true }

local Dress = {}

local function still(part: BasePart, shadow: boolean)
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, shadow
end

local function dim(model: Model, lamps: boolean?)
	if lamps == false then
		for _, light in model:GetDescendants() do
			if light:IsA("Light") then
				light.Enabled = false
			end
		end
	end
end

-- Parts that move by themselves keep their name: Key, Wheel, Jaw, Dome, Light.
function Dress.make(piece: string, parent: Instance, lamps: boolean?): Model
	local folder = ReplicatedStorage:FindFirstChild("CoursePieces")
	local ready = folder and folder:FindFirstChild(piece)
	if ready and ready:IsA("Model") then
		local model = ready:Clone()
		for _, part in model:GetDescendants() do
			if part:IsA("BasePart") then
				still(part, part.CastShadow)
			end
		end
		dim(model, lamps)
		model.Parent = parent
		return model
	end
	local model = Instance.new("Model")
	model.Name = piece
	model.WorldPivot = CFrame.identity
	if folder and ready then
		for _, source in folder:GetChildren() do
			if source.Name == piece and source:IsA("BasePart") then
				local part = source:Clone()
				still(part, source.CastShadow)
				if part.Material == Enum.Material.Neon then
					part.Color = CALM[string.lower(part.Color:ToHex())] or part.Color
				elseif not SHINY[piece] then
					for _, start in MATT do
						if string.find(piece, start) then
							part.Material = Enum.Material.Cardboard
						end
					end
				end
				part.Name = (source:GetAttribute("Joint") or "Body") :: string
				part.CFrame = CFrame.new((source:GetAttribute("Centre") or Vector3.zero) :: Vector3) * source.CFrame.Rotation
				part.Parent = model
			end
		end
		dim(model, lamps)
	else
		for _, bit in Pieces[piece] or {} do
			local part = Instance.new(if bit.shape == "Wedge" then "WedgePart" else "Part") :: BasePart
			if part:IsA("Part") and bit.shape and bit.shape ~= "Wedge" then
				part.Shape = (Enum.PartType :: any)[bit.shape]
			end
			part.Name, part.Size, part.Color = bit.name or "Body", bit.size, Color3.fromHex(bit.color)
			part.Material = (Enum.Material :: any)[bit.material or "SmoothPlastic"]
			part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
			local turn = bit.turn or Vector3.zero
			part.CFrame = CFrame.new(bit.at) * CFrame.Angles(math.rad(turn.X), math.rad(turn.Y), math.rad(turn.Z))
			still(part, bit.size.Y > 0.3 and not bit.light)
			part.Parent = model
			if bit.light and lamps ~= false then
				local light = Instance.new("PointLight")
				light.Range, light.Brightness, light.Color, light.Shadows, light.Parent = math.min(60, bit.light), 0.8, part.Color, false, part
			end
		end
	end
	model.Parent = parent
	return model
end

-- So that the camera can turn it to glass, see Stage.
local function clear(model: Model)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.CanQuery = true
		end
	end
end

-- Everything that stands still, from the painted floor to the lamp on the desk.
function Dress.course(origin: Vector3, parent: Instance, lamps: boolean): Folder
	local all = Instance.new("Folder")
	all.Name = "CourseLooks"
	for _, thing in Course.Things do
		local model = Dress.make(thing.piece, all, lamps)
		if thing.solid or thing.glass then
			clear(model)
		end
		if thing.piece == "PaintedRing" then
			model:ScaleTo(thing.size.X / 20)
		end
		model:PivotTo(CFrame.new(origin + Course.place(thing.room, thing.at)) * CFrame.Angles(0, math.rad(thing.turn or 0), 0))
	end
	for _, item in Course.Scenery do
		local model = Dress.make(item.piece, all, lamps)
		if item.glass then
			clear(model)
		end
		model:PivotTo(CFrame.new(origin + item.at))
	end
	local desk = Instance.new("Part")
	local size = Course.Desk.size
	desk.Name, desk.Size, desk.Color, desk.Material = "Desk", Vector3.new(size.Z, size.Y, size.X), Color3.fromHex("5A3B2A"), Enum.Material.Wood
	desk.CFrame = CFrame.new(origin + Course.Desk.at) * CFrame.Angles(0, math.pi / 2, 0) -- turned, so that the grain runs along it
	local wood = Evening.picture("WoodDark")
	if wood ~= "" then
		local grain = Instance.new("Texture")
		grain.Texture, grain.Face, grain.StudsPerTileU, grain.StudsPerTileV, grain.Parent = wood, Enum.NormalId.Top, 90, 90, desk
		desk.Color, desk.Material = Color3.fromHex("8A6A5A"), Enum.Material.SmoothPlastic
	end
	still(desk, false)
	desk.Parent = all
	all.Parent = parent
	return all
end

return Dress
