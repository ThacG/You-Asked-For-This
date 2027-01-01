--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Pieces = {}

-- Which models of PartyPieces and FindPieces make up one thing. They stand on the floor in its middle. Several lists: one of them each time.
local ART = {
	TaskPinata = { { "PinataStand", "PinataLlama" } }, TaskPinataOpen = { { "PinataStand", "PinataOpen" } }, TaskEnd = { { "RainbowMachine", "RainbowLens" } },
	TaskSweet = { { "SweetBall" }, { "SweetTwist" }, { "SweetLolly" }, { "SweetJelly" }, { "SweetCoin" } }, HeatLamp = { { "HeatLampStand", "HeatLampCoil" } },
	TaskBox = { { "TaskBox" } }, TaskParcel = { { "TaskParcel" } }, TaskBench = { { "TaskBench" } }, TaskClock = { { "TaskClock" } },
} :: { [string]: { { string } } }

-- Models that are kept under another name.
local OTHER = { ToolJam = "ToolNet" } :: { [string]: string }
-- How large these were modelled, because the game asks for other sizes: the net as large as whoever it caught, the shutter as wide as its door, the machine smaller in the capsule, the desk for parcels larger.
-- Everything else is asked for in exactly the size of its model, see scripts/blender/depth/table.py and tests/depth.luau.
Pieces.Built = { ToolNetCast = Vector3.new(4, 0.5, 4), Shutter = Vector3.new(12, 10, 1), Vending = Vector3.new(3, 5, 2), ParcelDesk = Vector3.new(1.6, 1.6, 1.6) } :: { [string]: Vector3 }
-- The colours of the lamps on a model. Its parts are called Glow_red and so on.
Pieces.Lamps = { red = "B8281E", yellow = "E0A030", mint = "3A8C6E" } :: { [string]: string }
local PLAIN = { red = "FF4949", yellow = "FFCA38", mint = "65F5BE" } :: { [string]: string }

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

-- The finished model of something, if it is there.
function Pieces.model(name: string): Instance?
	local folder = ReplicatedStorage:FindFirstChild("DepthPieces")
	local found = folder and folder:FindFirstChild(OTHER[name] or name)
	return if found and (found:IsA("Model") or found:IsA("BasePart")) then found else nil
end

-- One lamp of a model is on and its others are dark. Without a model the whole stand-in has that colour.
function Pieces.light(root: BasePart, on: string)
	root.Color = Color3.fromHex(PLAIN[on])
	for _, part in root:GetDescendants() do
		local name = part.Name:match("^Glow_(%a+)$")
		if name and Pieces.Lamps[name] and part:IsA("BasePart") then
			local color = Color3.fromHex(Pieces.Lamps[name])
			part.Material = if name == on then Enum.Material.Neon else Enum.Material.SmoothPlastic
			part.Color = if name == on then color else color:Lerp(Color3.new(0, 0, 0), 0.72)
		end
	end
end

-- Puts a copy of the model where the root is, stretched to its size and turned when the root is long the other way. Only the root collides.
local function dress(root: BasePart, template: any, built: Vector3, join: (BasePart) -> ())
	local size, frame = root.Size, root.CFrame
	if (size.Z > size.X) ~= (built.Z > built.X) and built.X ~= built.Z and size.X ~= size.Z then
		size, frame = Vector3.new(size.Z, size.Y, size.X), frame * CFrame.Angles(0, math.pi / 2, 0)
	end
	local factor, pivot, copy = size / built, template:GetPivot(), template:Clone()
	local parts = copy:GetDescendants()
	table.insert(parts, copy)
	for _, part in parts do
		if part:IsA("BasePart") then
			local at = pivot:ToObjectSpace(part.CFrame)
			part.Size *= factor
			part.CFrame = frame * CFrame.new(at.Position * factor) * at.Rotation
			join(part)
		end
	end
	copy.Parent, root.Transparency = root, 1
end

-- One root for the floor, the inventory picture and the weld to a hand.
function Pieces.make(name: string, size: Vector3, color: Color3, turn: number?): BasePart -- turn: which of several looks
	local template = Pieces.model(name)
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
	elseif template then
		dress(root, template, Pieces.Built[name] or size, join)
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
