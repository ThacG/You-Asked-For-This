--!strict
-- One loot item as one part, for the world, for hands and for the pictures in the slots. Whatever shines on it is welded to that part.
-- Modelled pieces are MeshParts in ReplicatedStorage.LootPieces, named after the kind: one called Body, and maybe some Glow ones beside it.
-- Without them it is a plain shape. This decides form and size. How a mutation looks is the clients' business, see MutationLook.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Mutations = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Mutations")) :: any
local Pieces = require(script.Parent:WaitForChild("DepthPieces")) :: any
local RunConfig = require(script.Parent:WaitForChild("RunConfig")) :: any
local Treasures = require(script.Parent:WaitForChild("Treasures")) :: any

local LootArt = {}

local OTHER = { ToolFlash = "ToolCamera" } :: { [string]: string } -- the evidence camera is the same camera as the one on the rack

local function models(kind: string): { BasePart }
	local list, name = {}, OTHER[kind] or kind
	local folder = ReplicatedStorage:FindFirstChild("LootPieces")
	for _, piece in if folder then folder:GetChildren() else {} do
		if piece.Name == name and piece:IsA("BasePart") then
			if piece:GetAttribute("Surface") == "Body" then
				table.insert(list, 1, piece)
			else
				table.insert(list, piece)
			end
		end
	end
	return list
end

-- Has it a finished model? What has none only turns up in Studio.
function LootArt.ready(kind: string): boolean
	local folder = ReplicatedStorage:FindFirstChild("LootPieces")
	return (folder ~= nil and folder:FindFirstChild(OTHER[kind] or kind) ~= nil) or Pieces.model(kind) ~= nil
end

-- Without mutations, in studs.
function LootArt.size(kind: string): Vector3
	local ready = models(kind)[1]
	return if ready then ready.Size else RunConfig.Loot[kind].size
end

-- longest: the longest side it may have here, for places with less room than the floor.
function LootArt.scale(kind: string, mutations: { string }?, longest: number?): number
	local size = LootArt.size(kind)
	local side = math.max(size.X, size.Y, size.Z)
	local scale = Mutations.scale(mutations, side)
	return if longest and scale > 1 then math.clamp(longest / side, 1, scale) else scale
end

-- Joins a part to the root where it is now. A Weld and no WeldConstraint, because those forget the distance while they are not in the world.
local function join(root: BasePart, part: BasePart)
	part.Anchored, part.Massless, part.CanCollide, part.CanTouch, part.CanQuery = false, true, false, false, false
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1, weld.C0 = root, part, root.CFrame:ToObjectSpace(part.CFrame)
	weld.Parent = part
end

-- Everything on this body and the body itself, this many times as large.
local function resize(body: BasePart, scale: number)
	for _, item in body:GetDescendants() do
		if item:IsA("WeldConstraint") or item:IsA("Weld") then
			item:Destroy()
		end
	end
	for _, item in body:GetDescendants() do
		if item:IsA("BasePart") then
			local at = body.CFrame:ToObjectSpace(item.CFrame)
			item.Size *= scale
			item.CFrame = body.CFrame * (at.Rotation + at.Position * scale)
			join(body, item)
		end
	end
	body.Size *= scale
end

function LootArt.make(kind: string, mutations: { string }?, longest: number?): BasePart
	local look, ready = RunConfig.Loot[kind], models(kind)
	local body: BasePart
	if #ready > 0 then
		body = ready[1]:Clone()
		local centre = ready[1]:GetAttribute("Centre")
		for i = 2, #ready do
			local extra = ready[i]:Clone()
			local at = ready[i]:GetAttribute("Centre")
			extra.Name = "Glow"
			extra.CFrame = body.CFrame * CFrame.new(if at and centre then at - centre else Vector3.zero)
			extra.Parent = body
			join(body, extra)
		end
	elseif Treasures.special(kind) then
		body = Pieces.make(kind, look.size, look.color)
	else
		body = Instance.new(if look.shape == "Wedge" then "WedgePart" else "Part") :: BasePart
		if body:IsA("Part") then
			body.Shape = (Enum.PartType :: any)[look.shape] or Enum.PartType.Block
		end
		body.Size, body.Color, body.Material = look.size, look.color, Enum.Material.SmoothPlastic
		body.TopSurface, body.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	end
	local scale = LootArt.scale(kind, mutations, longest)
	if scale ~= 1 or Treasures.special(kind) then
		resize(body, scale)
	end
	body.Name = kind
	body.Anchored, body.CanCollide, body.CanTouch, body.CanQuery, body.Massless = true, false, false, false, true
	return body
end

-- How tall the item is, to set it down on a floor.
function LootArt.height(kind: string, mutations: { string }?): number
	return LootArt.size(kind).Y * LootArt.scale(kind, mutations)
end

return LootArt
