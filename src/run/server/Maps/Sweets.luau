--!strict
-- What only Candyland has on its land: the chocolate river, the two wafer bridges, the jellies and the caramel. Stand-in shapes until
-- their models exist. Everything here is for CandyActs to work and for CandyController to draw.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Candy = require(ReplicatedStorage.Run.Candy)
local Furniture = require(ReplicatedStorage.Run.Furniture)
local ShopDress = require(script.Parent.ShopDress)

local CHOCOLATE, CARAMEL = Color3.fromHex("6B3A22"), Color3.fromHex("D89030")
local LOOSE = { CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false }

local Sweets = {}

local TASTES = { "", "Green", "Yellow", "Purple" } -- of the jelly cubes, each a model of its own
local BANK = { "4A2413", "5E3018", "3A1C10", "F1DDBE" } -- dark, milk and white chocolate
local DROPS = { "E2527E", "F08A3C", "F2B632", "E2527E", "7CC04B" }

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
		local flow = block(river, "Chocolate", Vector3.new(12, 0.3, long), CFrame.lookAt((from + to) / 2, to), CHOCOLATE, LOOSE)
		flow.Material, flow.Color = Enum.Material.Plaster, Color3.fromHex("4E2611") -- the shine is painted, see PlaceSurfaceChocolate. A real one turns white in the low sun
		flow.CFrame *= CFrame.new(0, i % 2 * 0.012, 0) -- where two meet, one lies on the other
		flow:SetAttribute("Long", long)
		CollectionService:AddTag(flow, "CandyRiver")
		-- A round pool where it turns and where it ends, so no bend has a corner.
		for _, end_ in if i == #plan.river then { from, to } else { from } do
			local pool = block(river, "Chocolate", Vector3.new(0.3, 12, 12), CFrame.new(end_ - Vector3.yAxis * 0.02) * CFrame.Angles(0, 0, math.pi / 2), CHOCOLATE, LOOSE)
			pool.Shape, pool.Material, pool.Color = Enum.PartType.Cylinder, Enum.Material.Plaster, flow.Color
			CollectionService:AddTag(pool, "CandyRiver")
		end
		-- Both banks are a row of chocolates and gumdrops, half in the river. Nothing lies where it turns or under a bridge.
		for side = -1, 1, 2 do
			local along, n = 1.5, i * 3 + side
			while along < long - 1 do
				n += 1
				local wide = 2 + n * 7 % 5 * 0.45
				local spot = flow.CFrame * CFrame.new(side * (Candy.Half + 0.1 + n % 3 * 0.25), wide * 0.04, long / 2 - along)
				along += wide * 0.9
				local here = threshold:PointToObjectSpace(spot.Position)
				local clear = Candy.near(plan.river, -here.X, here.Z) > Candy.Half - 0.6
				for _, deck in plan.bridges do
					local off = (world(deck.x, deck.z) - spot.Position) * Vector3.new(1, 0, 1)
					clear = clear and off.Magnitude > 9 + wide / 2
				end
				if clear then
					local sweet = n % 4 == 0
					local lump = block(river, if sweet then "Gumdrop" else "Praline", Vector3.one * wide, spot, Color3.fromHex(if sweet then DROPS[n % #DROPS + 1] else BANK[n % #BANK + 1]), LOOSE)
					lump.Shape, lump.Reflectance = Enum.PartType.Ball, if sweet then 0 else 0.06
					lump.Material = if sweet then Enum.Material.Sand else Enum.Material.SmoothPlastic
				end
			end
		end
	end
	for _, deck in plan.bridges do
		local home = folder("Bridge")
		local row = Furniture.List.WaferBridge
		local at = threshold * CFrame.new(-deck.x, feet - 0.25, deck.z)
		for i, solid in row.solids or {} do
			block(home, if solid[4] > 4 then "Deck" else "Rail", Vector3.new(solid[4], solid[5], solid[6]), at * CFrame.new(solid[1], solid[2], solid[3]), Color3.fromHex(row.color), { Transparency = if ShopDress.Has("WaferBridge") then 1 else 0 })
		end
		ShopDress.Put(home, "WaferBridge", at)
		CollectionService:AddTag(home, "CandyBridge")
		table.insert(made.bridges, home)
	end
	for i, one in plan.jellies do
		local home = folder("Jelly")
		local row = Furniture.List[one.kind]
		local at = place(Vector3.new(one.x, feet, one.z))
		if ShopDress.Has(one.kind) then
			local kind = one.kind .. (if one.kind == "JellyCube" then TASTES[i % #TASTES + 1] else "")
			ShopDress.Put(home, if ShopDress.Has(kind) then kind else one.kind, at, nil, true)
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
	local drops = folder("Gumdrops") -- sugared, half in the grass, a few together along the river. They only look good
	for i, spot in plan.river do
		for k = 0, 5 do
			local n = i * 7 + k * 13
			local side = if k % 2 == 0 then -1 else 1
			local x, z = spot.x + side * (Candy.Half + 2.5 + n % 5 * 1.6), spot.z + (k - 2.5) * 4 + n % 3
			local wide, free = 2.2 + n % 4 * 0.7, Candy.near(plan.river, x, z) > Candy.Half + 1.5
			for _, deck in plan.bridges do
				free = free and Vector2.new(deck.x - x, deck.z - z).Magnitude > 13
			end
			if free then
				local lump = block(drops, "Gumdrop", Vector3.one * wide, place(Vector3.new(x, feet, z)) * CFrame.new(0, wide * 0.12, 0), Color3.fromHex(DROPS[n % #DROPS + 1]), LOOSE)
				lump.Shape, lump.Material = Enum.PartType.Ball, Enum.Material.Sand
			end
		end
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
