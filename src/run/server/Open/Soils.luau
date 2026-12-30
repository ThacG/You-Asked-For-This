--!strict
-- What the ground of every open place is made of. Each soil is a material slot of the terrain: a base material, the photo material that
-- replaces it once its picture is uploaded (see scripts/materials/grounds.py), and until then plain and color. tint warms the photo in the low sun. Slots 2 to 22 stay free for anything made by hand.
local MaterialService = game:GetService("MaterialService")

local Soils = {}

export type Soil = { slot: number, base: Enum.Material, variant: string, plain: Enum.Material, color: string, tint: string }
Soils.List = {
	Dune = { slot = 23, base = Enum.Material.Sand, variant = "Dune", plain = Enum.Material.Sand, color = "DDA56A", tint = "FFE8BE" },
	RedSand = { slot = 24, base = Enum.Material.Ground, variant = "RedSand", plain = Enum.Material.Ground, color = "D4874E", tint = "FFE6CC" },
	Track = { slot = 25, base = Enum.Material.Mud, variant = "Track", plain = Enum.Material.Sand, color = "B9804E", tint = "FFE8C2" },
	Paving = { slot = 26, base = Enum.Material.Sandstone, variant = "Paving", plain = Enum.Material.Cobblestone, color = "D2AC7C", tint = "FFEED2" },
	Clay = { slot = 27, base = Enum.Material.Salt, variant = "Clay", plain = Enum.Material.Sand, color = "CF9A6C", tint = "FFEACA" },
} :: { [string]: Soil }

-- Which soil lies where. rest: everywhere else. zones: by the kind of room. path: the worn way from the capsule to the safe buildings.
-- edge: along the border.
Soils.Land = {
	Desert = { rest = "Dune", zones = { Canyon = "RedSand", Ruins = "Paving", Market = "Paving", Oasis = "Clay", Bones = "Clay", Cacti = "Clay" }, path = "Track", edge = "RedSand" },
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
		-- Studio cannot show local pictures on the ground, so the photo material only counts once its picture is uploaded. Scripts may not
		-- read which picture a material has, so scripts/publish/release.luau marks the uploaded ones.
		local real = ready ~= nil and ready.BaseMaterial == soil.base and ready:GetAttribute("Uploaded") == true
		workspace.Terrain:SetMaterialSlot(soil.slot, if real then soil.base else soil.plain, if real then soil.variant else "", Color3.fromHex(if real then soil.tint else soil.color))
	end
	-- The colours of the slots only show once the terrain has looked at its colours again.
	workspace.Terrain:SetMaterialColor(Enum.Material.Asphalt, workspace.Terrain:GetMaterialColor(Enum.Material.Asphalt))
end

return Soils
