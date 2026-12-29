--!strict
-- Local preview only. Studio cannot draw rbxasset pictures in a SurfaceAppearance, so this builds the same surfaces from
-- editable images, once per session. After the textures are uploaded, plain SurfaceAppearances replace this file.
local AssetService, RunService = game:GetService("AssetService"), game:GetService("RunService")
local BASE = "rbxasset://textures/doubleg_bossdesk/"
local FILES = game:GetService("HttpService"):JSONDecode([[__FILES__]])
local MAPS = {
	Body = { ColorMap = "Palette", RoughnessMap = "PaletteRough", MetalnessMap = "PaletteMetal" },
	Wood = { ColorMap = "Wood", RoughnessMap = "WoodRough", NormalMap = "WoodNormal" },
	WoodDark = { ColorMap = "WoodDark", RoughnessMap = "WoodDarkRough", NormalMap = "WoodDarkNormal" },
	Cork = { ColorMap = "Cork", RoughnessMap = "CorkRough", NormalMap = "CorkNormal" },
	Desk = { ColorMap = "Desk", RoughnessMap = "DeskRough", NormalMap = "DeskNormal" },
}

return function(root: Instance): string
	if not RunService:IsStudio() then
		return "Studio only"
	end
	local looks: { [string]: SurfaceAppearance } = {}
	for slot, maps in MAPS do
		local content = {}
		for map, file in maps do
			content[map] = Content.fromObject(AssetService:CreateEditableImageAsync(Content.fromUri(`{BASE}{FILES[file]}`)))
		end
		looks[slot] = AssetService:CreateSurfaceAppearanceAsync(content)
	end
	local count = 0
	local function dress(part: Instance)
		if part:IsA("MeshPart") and looks[part.Name] then
			local old = part:FindFirstChildOfClass("SurfaceAppearance")
			if old then
				old:Destroy()
			end
			looks[part.Name]:Clone().Parent = part
			count += 1
		end
	end
	local pieces = game:GetService("ReplicatedStorage"):FindFirstChild("BossDeskPieces")
	for _, from in { root, pieces or root } do
		for _, part in from:GetDescendants() do
			dress(part)
		end
	end
	root.DescendantAdded:Connect(dress)
	return `{count} surfaces`
end
