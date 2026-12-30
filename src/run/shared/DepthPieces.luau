--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Pieces = {}

-- One root for the floor, the inventory picture and the weld to a hand.
function Pieces.make(name: string, size: Vector3, color: Color3): BasePart
	local folder = ReplicatedStorage:FindFirstChild("DepthPieces")
	local template = folder and folder:FindFirstChild(name)
	local root = Instance.new("Part")
	root.Name, root.Size, root.Color, root.Anchored = name, size, color, true
	root.CanTouch, root.CanQuery, root.CanCollide, root.Massless = false, false, false, true
	local function join(part: BasePart)
		part.Anchored, part.Massless, part.CanCollide, part.CanTouch, part.CanQuery = false, true, false, false, false
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1, weld.Parent = root, part, part
	end
	if template and (template:IsA("Model") or template:IsA("BasePart")) then
		local copy = (template :: any):Clone()
		copy:PivotTo(root.CFrame)
		copy.Parent, root.Transparency = root, 1
		for _, part in root:GetDescendants() do
			if part:IsA("BasePart") then
				join(part)
			end
		end
	else
		for i, offset in { -0.39, 0.34, 0.06 } do
			local part = Instance.new("Part")
			part.Name = if i == 3 then "Badge" else "Trim"
			part.Size, part.Position =
				if i == 3 then size * Vector3.new(0.45, 0.22, 1.05) else size * Vector3.new(1.04, 0.12, 1.04), Vector3.yAxis * size.Y * offset
			part.Color, part.Material, part.Parent = Color3.fromHex(if i == 3 then "EFE6D2" else "20262D"), Enum.Material.Metal, root
			join(part)
		end
	end
	return root
end
return Pieces
