--!strict
-- Builds the detailed lobby in the private lab place from locally staged meshes. Written into Studio by dress.py.
local AssetService, CollectionService, HttpService = game:GetService("AssetService"), game:GetService("CollectionService"), game:GetService("HttpService")
local BASE = "rbxasset://textures/doubleg_bossdesk/"
local data = HttpService:JSONDecode([==[__DATA__]==])
local GLOW = { -- neon draws brighter and stronger than its colour, so these are paler and deeper than they look
	state = Color3.fromRGB(58, 146, 106), mint = Color3.fromRGB(58, 142, 106), warm = Color3.fromRGB(176, 112, 84), cyan = Color3.fromRGB(62, 122, 154),
	red = Color3.fromRGB(176, 56, 50), pink = Color3.fromRGB(172, 82, 124), violet = Color3.fromRGB(92, 74, 172), yellow = Color3.fromRGB(180, 130, 66),
}
local SURFACE = { Body = "Palette", Wood = "Wood", WoodDark = "WoodDark", Cork = "Cork", Desk = "Desk" }
local NO_SHADOW = { Desk = true, Mat = true, WindowWall = true, Ceiling = true, StringLights = true, Contract = true }

local function skin(part: BasePart, slot: string, model: string, sheet: string?)
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
	part.CastShadow = not NO_SHADOW[model]
	if slot:sub(1, 5) == "Glow_" then
		part.Material, part.Color, part.CastShadow = Enum.Material.Neon, GLOW[slot:sub(6)], false
	elseif slot == "Glass" then
		part.Material, part.Color, part.Transparency, part.CastShadow, part.Reflectance = Enum.Material.SmoothPlastic, Color3.fromRGB(186, 222, 255), 0.8, false, 0
	elseif sheet then -- a baked model has a picture of its own. The name keeps Skin away from it.
		part.Name, part.Material, (part :: any).TextureID = "Baked", Enum.Material.SmoothPlastic, `{BASE}{data.files[sheet]}`
	else
		part.Material, (part :: any).TextureID = Enum.Material.SmoothPlastic, `{BASE}{data.files[SURFACE[slot]]}` -- Skin adds the full surface
	end
end

return function()
	local t0 = os.clock()
	for _, name in { "BossDesk", "Draft_BossDeskLobby", "ReviewLabels" } do
		local old = workspace:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end
	local root = Instance.new("Folder")
	root.Name = "BossDesk"
	local art, solids = Instance.new("Folder"), Instance.new("Folder")
	art.Name, solids.Name = "Art", "Collision"

	local prefabs: { [string]: Model } = {}
	local waiting, failed = 0, {}
	for name, parts in data.models do
		waiting += 1
		task.spawn(function()
			local model = Instance.new("Model")
			model.Name = name
			for slot, v in parts do
				local ok, part = pcall(function()
					return AssetService:CreateMeshPartAsync(Content.fromUri(`{BASE}{v[7]}`), { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Automatic })
				end)
				if ok then
					part.Name, part.Size, part.CFrame = slot, Vector3.new(v[4], v[5], v[6]), CFrame.new(v[1], v[2], v[3])
					skin(part, slot, name, v[8])
					part.Parent = model
				else
					table.insert(failed, `{name}_{slot}: {part}`)
				end
			end
			model.WorldPivot = CFrame.identity
			prefabs[name] = model
			waiting -= 1
		end)
	end
	while waiting > 0 do
		task.wait()
	end

	for i, p in data.place do
		local model = prefabs[p[1]]:Clone()
		local at = Vector3.new(p[2], p[3], p[4])
		local cf = CFrame.new(at) * CFrame.Angles(0, math.rad(p[5]), 0)
		if p[9] then
			cf = CFrame.lookAt(at, Vector3.new(p[9][1], p[9][2], p[9][3]))
			if p[10] then -- string lights run along X
				cf *= CFrame.Angles(0, math.rad(90), 0)
			end
		end
		if p[6] ~= 1 then
			model:ScaleTo(p[6])
		end
		model:PivotTo(cf)
		model.Name = p[8]
		for _, tag in p[7] do
			CollectionService:AddTag(model, tag)
		end
		model.Parent = art
		if i % 40 == 0 then
			task.wait()
		end
	end

	local function solid(size: Vector3, cf: CFrame, name: string, shape: string?): Part
		local part = Instance.new("Part")
		part.Name, part.Size, part.CFrame, part.Anchored, part.Transparency = name, size, cf, true, 1
		part.CastShadow, part.CanTouch = false, false
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		if shape == "Cylinder" then
			part.Shape = Enum.PartType.Cylinder
		elseif shape == "Ball" then
			part.Shape = Enum.PartType.Ball
		end
		part.Parent = solids
		return part
	end
	for _, s in data.solid do
		local cf = CFrame.new(s[4], s[5], s[6]) * CFrame.fromOrientation(math.rad(s[7]), math.rad(s[8]), math.rad(s[9]))
		local part = solid(Vector3.new(s[1], s[2], s[3]), cf, s[11], s[10])
		for _, tag in s[12] do
			if tag ~= "Capsule" then -- the detailed model carries this tag, so launches move the art
				CollectionService:AddTag(part, tag)
			end
		end
	end
	for i, s in data.small do
		solid(Vector3.new(s[1], s[2], s[3]), CFrame.new(s[4], s[5], s[6]) * CFrame.Angles(0, math.rad(s[7]), 0), "Small" .. i)
	end
	for _, s in data.screens do -- thin invisible parts that carry the live screens
		local owner = art:FindFirstChild(s[2]) :: Model
		local scale = owner:GetScale()
		local part = Instance.new("Part")
		part.Name, part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow, part.Transparency = s[1], true, false, false, false, false, 1
		part.Size = Vector3.new(s[6] * scale, s[7] * scale, 0.05)
		part.CFrame = owner:GetPivot() * CFrame.new(s[3] * scale, s[4] * scale, s[5] * scale) * CFrame.Angles(math.rad(-s[8]), 0, 0)
		for _, tag in s[9] do
			CollectionService:AddTag(part, tag)
		end
		part.Parent = owner
	end
	art.Parent, solids.Parent = root, root
	root.Parent = workspace
	local lit = require((script :: any).Light)(root)
	-- Play mode starts without the editable images, so a Studio-only client script makes them again.
	local storage, starter = game:GetService("ReplicatedStorage"), game:GetService("StarterPlayer").StarterPlayerScripts
	local pieces = storage:FindFirstChild("BossDeskPieces")
	if pieces then
		pieces:Destroy()
	end
	pieces = Instance.new("Folder")
	pieces.Name = "BossDeskPieces"
	for _, name in data.fx do
		prefabs[name].Parent = pieces
	end
	pieces.Parent = storage
	for _, old in { storage:FindFirstChild("BossDeskSkin"), starter:FindFirstChild("BossDeskSkin") } do
		old:Destroy()
	end
	local shared = (script :: any).Skin:Clone()
	shared.Name, shared.Parent = "BossDeskSkin", storage
	local runner = Instance.new("LocalScript")
	runner.Name = "BossDeskSkin"
	runner.Source = 'require(game:GetService("ReplicatedStorage"):WaitForChild("BossDeskSkin"))(workspace:WaitForChild("BossDesk"))'
	runner.Parent = starter
	local dressed = require((script :: any).Skin)(root)
	-- What crews bring home, for the shelf at the buyer.
	local oldLoot = storage:FindFirstChild("LootPieces")
	if oldLoot then
		oldLoot:Destroy()
	end
	local loot = Instance.new("Folder")
	loot.Name = "LootPieces"
	for name, v in data.loot do
		local part = AssetService:CreateMeshPartAsync(Content.fromUri(`rbxasset://textures/doubleg_run/{v[4]}`), { CollisionFidelity = Enum.CollisionFidelity.Box })
		part.Name, part.Size, part.Material, part.Color, part.TextureID = name, Vector3.new(v[1], v[2], v[3]), Enum.Material.SmoothPlastic, Color3.new(1, 1, 1), "rbxasset://textures/doubleg_run/CreaturePalette.png"
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.Parent = true, false, false, false, loot
	end
	loot.Parent = storage
	-- The room code and the staged effects.
	local homes: { [string]: Instance } = { ReplicatedFirst = game:GetService("ReplicatedFirst"), ReplicatedStorage = storage, ServerScriptService = game:GetService("ServerScriptService"), StarterPlayerScripts = starter }
	for _, folder in (script :: any).Code:GetChildren() do
		local home = homes[folder.Name]
		for _, new in folder:GetChildren() do
			local old = home:FindFirstChild(new.Name)
			if old then
				old:Destroy()
			end
			new:Clone().Parent = home
		end
	end
	local effects = {}
	for _, effect in (script :: any).Effects:GetChildren() do
		local ok, problem = pcall(function()
			return require(effect)()
		end)
		table.insert(effects, `{effect.Name} {if ok then "installed" else problem}`)
	end
	return `{lit}, {dressed}, {#data.place} models, {#root:GetDescendants()} instances, {#failed} failed {table.concat(failed, "; "):sub(1, 400)}, {table.concat(effects, ", ")} in {math.round((os.clock() - t0) * 10) / 10}s`
end
