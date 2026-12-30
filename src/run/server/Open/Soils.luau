--!strict
-- What the ground of every open place is made of. Each soil is a material slot of the terrain: a base material, the photo material that
-- replaces it when it is in MaterialService (see scripts/materials/grounds.py) and a colour. Slots 2 to 22 stay free for anything made by hand.
local MaterialService = game:GetService("MaterialService")

local Soils = {}

export type Soil = { slot: number, base: Enum.Material, variant: string, color: string }
Soils.List = {
	Dune = { slot = 23, base = Enum.Material.Sand, variant = "Dune", color = "E3B878" },
	RedSand = { slot = 24, base = Enum.Material.Ground, variant = "RedSand", color = "C98352" },
	Track = { slot = 25, base = Enum.Material.Mud, variant = "Track", color = "B98F62" },
	Paving = { slot = 26, base = Enum.Material.Sandstone, variant = "Paving", color = "CDA873" },
	Clay = { slot = 27, base = Enum.Material.Salt, variant = "Clay", color = "DDB283" },
} :: { [string]: Soil }

-- Which soil lies where. rest: everywhere else. zones: by the kind of room. path: the worn way from the capsule to the safe buildings.
-- edge: along the border.
Soils.Land = {
	Desert = { rest = "Dune", zones = { Canyon = "RedSand", Ruins = "Paving", Market = "Track", Bones = "Clay", Cacti = "Clay" }, path = "Track", edge = "RedSand" },
} :: { [string]: { rest: string, zones: { [string]: string }, path: string, edge: string } }

function Soils.Load(land: string)
	local want = Soils.Land[land]
	local names = { want.rest, want.path, want.edge }
	for _, name in want.zones do
		table.insert(names, name)
	end
	for _, name in names do
		local soil = Soils.List[name]
		local ready = MaterialService:FindFirstChild(soil.variant) :: MaterialVariant?
		local real = ready ~= nil and ready.BaseMaterial == soil.base
		workspace.Terrain:SetMaterialSlot(soil.slot, soil.base, if real then soil.variant else "", if real then Color3.new(1, 1, 1) else Color3.fromHex(soil.color))
	end
end

return Soils
