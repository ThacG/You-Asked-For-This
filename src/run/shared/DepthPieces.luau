--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Pieces = {}

-- Which models of PartyPieces and FindPieces make up one thing. They stand on the floor in its middle. Several lists: one of them each time.
local ART = {
	TaskPinata = { { "PinataStand", "PinataLlama" } }, TaskPinataOpen = { { "PinataStand", "PinataOpen" } }, TaskEnd = { { "RainbowMachine", "RainbowLens" } },
	TaskSweet = { { "SweetBall" }, { "SweetTwist" }, { "SweetLolly" }, { "SweetJelly" }, { "SweetCoin" } }, HeatLamp = { { "HeatLampStand", "HeatLampCoil" } },
	TaskBox = { { "TaskBox" } }, TaskParcel = { { "TaskParcel" } }, TaskBench = { { "TaskBench" } }, TaskClock = { { "TaskClock" } },
} :: { [string]: { { string } } }

local function ready(names: { string }): { BasePart }?
	local list = {}
	for _, name in names do
		local before = #list
		for _, set in { "PartyPieces", "FindPieces" } do
			local folder = ReplicatedStorage:FindFirstChild(set)
			for _, part in if folder then folder:GetChildren() else {} do
				if part.Name == name and part:IsA("BasePart") then
					table.insert(list, part)
				end
			end
		end
		if #list == before then
			return nil -- all of it or the stand-in
		end
	end
	return list
end

function Pieces.has(name: string): boolean
	return ART[name] ~= nil and ready(ART[name][1]) ~= nil
end

-- One root for the floor, the inventory picture and the weld to a hand.
function Pieces.make(name: string, size: Vector3, color: Color3, turn: number?): BasePart -- turn: which of several looks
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
	local looks = ART[name]
	local art = if looks then ready(looks[(turn or 0) % #looks + 1]) else nil
	if art then
		root.Transparency = 1
		for _, model in art do
			local part = model:Clone()
			part.CFrame = root.CFrame * CFrame.new((model:GetAttribute("Centre") :: Vector3) - Vector3.yAxis * size.Y / 2)
			part.Parent = root
			join(part)
		end
	elseif template and (template:IsA("Model") or template:IsA("BasePart")) then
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
