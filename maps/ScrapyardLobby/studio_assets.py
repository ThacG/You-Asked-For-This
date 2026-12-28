"""Write out/assets.luau and out/light.luau.

assets.luau builds ReplicatedStorage.DraftAssets from the staged local meshes. Run it in Studio Edit mode before the Draft import.
light.luau restores the sunset after the import, which writes its own Lighting values.
"""
import json, pathlib

HERE = pathlib.Path(__file__).parent
models = json.loads((HERE / "models.json").read_text()); tints = json.loads((HERE / "tints.json").read_text())
plain = {"Rib": "#66707C", "Mesa": "#7A4B52", "BulbString": "#15191D", "Truss": "#E8A93A", "Panel": "#8D7088"}
items = {}
for n, e in models.items(): items[n] = dict(mesh=n, atlas=e["atlas"], color=plain.get(n, "#FFFFFF"), centre=e["centre"], parts=e["parts"])
for n, (b, c) in tints.items(): items[n] = dict(items[b], color=c)
code = '''local BASE = "rbxasset://textures/doubleg_scrapyard/"
local AssetService, RS = game:GetService("AssetService"), game:GetService("ReplicatedStorage")
local data = game:GetService("HttpService"):JSONDecode([==[%s]==])
local folder = RS:FindFirstChild("DraftAssets") or Instance.new("Folder")
folder:ClearAllChildren(); folder.Name = "DraftAssets"
local count, tris = 0, 0
for name, item in data do
	local model = Instance.new("Model"); model.Name = name
	local origin = Vector3.new(table.unpack(item.centre))
	for part, info in item.parts do
		local mp = AssetService:CreateMeshPartAsync(Content.fromUri(BASE .. item.mesh .. "_" .. part .. ".mesh"), { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Automatic })
		mp.Name, mp.Anchored, mp.CanCollide, mp.CanTouch = part, true, false, false
		mp.Size = Vector3.new(table.unpack(info.size)); mp.CFrame = CFrame.new(Vector3.new(table.unpack(info.centre)) - origin)
		mp.Material, mp.Color = Enum.Material.SmoothPlastic, Color3.fromHex(item.color)
		if part == "Body" and item.atlas then mp.TextureID = BASE .. item.atlas .. ".png" end
		if part == "Rim" then mp.Material, mp.CastShadow = Enum.Material.Neon, false; mp.Color = Color3.fromHex(name == "BulbString" and "#FFD27A" or "#26BE60") end
		if part == "Glass" then mp.Material, mp.Transparency, mp.Color, mp.CastShadow = Enum.Material.Glass, 0.6, Color3.fromHex("#CFF1FF"), false end
		mp.Parent = model; count += 1
	end
	if name == "BulbString" then model.Rim.Name = "Bulbs" end -- not a room light, so signs must not recolour it
	model.WorldPivot = CFrame.identity; model.Parent = folder
end
folder.Parent = RS
return count .. " mesh parts"
''' % json.dumps(items)
light = '''local BASE = "rbxasset://textures/doubleg_scrapyard/"
local L = game:GetService("Lighting")
L.ClockTime, L.GeographicLatitude, L.Brightness, L.ExposureCompensation = 17.45, 12, 2.1, 0.1
L.Ambient, L.OutdoorAmbient, L.ColorShift_Top = Color3.fromRGB(104, 84, 112), Color3.fromRGB(146, 112, 136), Color3.fromRGB(255, 176, 110)
for _, old in L:GetChildren() do
	if old:IsA("Sky") then old:Destroy() end
end
local sky = Instance.new("Sky")
sky.Name, sky.CelestialBodiesShown, sky.StarCount = "Sunset", false, 0
for _, face in { "Bk", "Ft", "Lf", "Rt" } do (sky :: any)["Skybox" .. face] = BASE .. "SkySide.png" end
sky.SkyboxUp, sky.SkyboxDn, sky.Parent = BASE .. "SkyUp.png", BASE .. "SkyDown.png", L
local air = L:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere", L)
air.Density, air.Offset, air.Haze, air.Glare = 0.25, 0, 0, 0
air.Color, air.Decay = Color3.fromRGB(255, 150, 128), Color3.fromRGB(150, 70, 150)
return "sunset ready"
'''
(HERE / "out").mkdir(exist_ok=True); (HERE / "out" / "assets.luau").write_text(code, newline="\n"); print(len(items), "assets")
(HERE / "out" / "light.luau").write_text(light, newline="\n")
