--!strict
-- One loot item as a single part, for the world, for hands and for the pictures in the slots.
-- Modelled pieces are MeshParts in ReplicatedStorage.LootPieces, named after the kind. Without them it is a plain shape.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RunConfig = require(script.Parent:WaitForChild("RunConfig")) :: any

local LootArt = {}

function LootArt.make(kind: string): BasePart
	local look = RunConfig.Loot[kind]
	local folder = ReplicatedStorage:FindFirstChild("LootPieces")
	local ready = folder and folder:FindFirstChild(kind)
	local body: BasePart
	if ready then
		body = ready:Clone() :: BasePart
	else
		body = Instance.new(if look.shape == "Wedge" then "WedgePart" else "Part") :: BasePart
		if body:IsA("Part") then
			body.Shape = (Enum.PartType :: any)[look.shape] or Enum.PartType.Block
		end
		body.Size, body.Color, body.Material = look.size, look.color, Enum.Material.SmoothPlastic
		body.TopSurface, body.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	end
	body.Name = kind
	body.Anchored, body.CanCollide, body.CanTouch, body.CanQuery, body.Massless = true, false, false, false, true
	return body
end

-- How tall the item is, to set it down on a floor.
function LootArt.height(kind: string): number
	local folder = ReplicatedStorage:FindFirstChild("LootPieces")
	local ready = folder and folder:FindFirstChild(kind) :: BasePart?
	return if ready then ready.Size.Y else RunConfig.Loot[kind].size.Y
end

return LootArt
