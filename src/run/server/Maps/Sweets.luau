--!strict
-- What only Candyland has on its land: the chocolate river, the two wafer bridges, the jellies and the caramel. Stand-in shapes until
-- their models exist. Everything here is for CandyActs to work and for CandyController to draw.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Furniture = require(ReplicatedStorage.Run.Furniture)
local ShopDress = require(script.Parent.ShopDress)

local CHOCOLATE, CARAMEL = Color3.fromHex("6B3A22"), Color3.fromHex("D89030")
local LOOSE = { CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false }

local Sweets = {}

function Sweets.build(parent: Instance, threshold: CFrame, feet: number, plan: any, place: (Vector3) -> CFrame, block: (...any) -> Part): any
	local made = { bridges = {} :: { Folder }, jellies = {} :: { Folder }, caramel = {} :: { BasePart } }
	local function folder(name: string): Folder
		local item = Instance.new("Folder")
		item.Name, item.Parent = name, parent
		return item
	end
	local function world(x: number, z: number): Vector3
		return (threshold * CFrame.new(-x, feet - 0.45, z)).Position
	end
	local river = folder("River")
	for i = 2, #plan.river do
		local a, b = plan.river[i - 1], plan.river[i]
		local from, to = world(a.x, a.z), world(b.x, b.z)
		local long = (to - from).Magnitude
		local flow = block(river, "Chocolate", Vector3.new(12, 0.3, long + 12), CFrame.lookAt((from + to) / 2, to), CHOCOLATE, LOOSE)
		flow.Reflectance = 0.08
		flow.CFrame *= CFrame.new(0, i % 2 * 0.012, 0) -- where two meet, one lies on the other
		flow:SetAttribute("Long", long)
		CollectionService:AddTag(flow, "CandyRiver")
	end
	for _, deck in plan.bridges do
		local home = folder("Bridge")
		local row = Furniture.List.WaferBridge
		local at = threshold * CFrame.new(-deck.x, feet - 0.25, deck.z)
		for i, solid in row.solids or {} do
			block(home, if i == 1 then "Deck" else "Rail", Vector3.new(solid[4], solid[5], solid[6]), at * CFrame.new(solid[1], solid[2], solid[3]), Color3.fromHex(row.color), { Transparency = if ShopDress.Has("WaferBridge") then 1 else 0 })
		end
		ShopDress.Put(home, "WaferBridge", at)
		CollectionService:AddTag(home, "CandyBridge")
		table.insert(made.bridges, home)
	end
	for _, one in plan.jellies do
		local home = folder("Jelly")
		local row = Furniture.List[one.kind]
		local at = place(Vector3.new(one.x, feet, one.z))
		if ShopDress.Has(one.kind) then
			ShopDress.Put(home, one.kind, at, nil, true)
		else
			-- A cube is one block. A hill is three round steps.
			for i = 1, if one.kind == "JellyHill" then 3 else 1 do
				local part
				if one.kind == "JellyHill" then
					local wide = row.w * ({ 1, 0.76, 0.46 })[i]
					part = block(home, "Jelly", Vector3.new(row.h / 3, wide, wide), at * CFrame.new(0, row.h / 3 * (i - 0.5), 0) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromHex(row.color), LOOSE)
					part.Shape = Enum.PartType.Cylinder
				else
					part = block(home, "Jelly", Vector3.new(row.w, row.h, row.d), at * CFrame.new(0, row.h / 2, 0), Color3.fromHex(row.color), LOOSE)
				end
				part.Transparency, part.Material = 0.3, Enum.Material.SmoothPlastic
			end
		end
		for _, part in home:GetDescendants() do
			if part:IsA("BasePart") then
				part.CanCollide, part.CanTouch, part.CanQuery = false, false, false -- you go into it, and out again upwards
			end
		end
		home:SetAttribute("At", at.Position)
		CollectionService:AddTag(home, "CandyJelly")
		table.insert(made.jellies, home)
	end
	local marsh = folder("Caramel")
	for _, one in plan.caramel do
		local part = block(marsh, "Caramel", Vector3.new(0.3, one.r * 2, one.r * 2), place(Vector3.new(one.x, feet + 0.22, one.z)) * CFrame.Angles(0, 0, math.pi / 2), CARAMEL, LOOSE)
		part.Shape, part.Reflectance = Enum.PartType.Cylinder, 0.1
		CollectionService:AddTag(part, "CandyCaramel")
		table.insert(made.caramel, part)
	end
	return made
end

return Sweets
