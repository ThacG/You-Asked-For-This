-- Turns a private work place into the one that gets published. Run by the line that release.py prints, in Studio, in Edit.
-- The place must hold the newest code and pieces already. KIND is "Run", "Lobby" or "Tutorial".
local KIND, FILES = "__KIND__", game:GetService("HttpService"):JSONDecode([==[__DATA__]==])
return function()
	local log = {}
	local function url(file: string): string
		return "rbxassetid://" .. assert(FILES[file], file .. " is not uploaded")
	end
	-- Nothing that belongs to testing goes along.
	for name in workspace:GetAttributes() do
		if string.sub(name, 1, 3) == "Dev" or name == "BigShop" then
			workspace:SetAttribute(name, nil)
		end
	end
	for _, at in { { "ServerScriptService", "RunDrive" }, { "ServerScriptService", "Drive" }, { "ServerScriptService", "LabHelp" }, { "ServerStorage", "LabInstall" }, { "ServerStorage", "LookBuild" }, { "ReplicatedStorage", "BossDeskSkin" } } do
		local old = game:GetService(at[1]):FindFirstChild(at[2])
		if old then
			old:Destroy()
			table.insert(log, "removed " .. at[2])
		end
	end
	-- The optional modules, always exactly those that lie on this computer now.
	local scripts, modules = game:GetService("ServerScriptService"), 0
	local before = scripts:FindFirstChild("Extras")
	if before then
		before:Destroy()
	end
	if next(FILES.__extras) and (KIND ~= "Tutorial" or before) then -- the tutorial only has them when its pack did
		local folder = Instance.new("Folder")
		folder.Name, folder.Parent = "Extras", scripts
		for name, source in FILES.__extras do
			local module = Instance.new("ModuleScript")
			module.Name, (module :: any).Source, module.Parent = name, source, folder
			modules += 1
		end
	end
	table.insert(log, modules .. " optional modules")
	local starter = game:GetService("StarterPlayer").StarterPlayerScripts
	for _, name in { "BossDeskSkin", "AutoTask" } do -- AutoTask holds prompts by itself, for tests
		local old = starter:FindFirstChild(name)
		if old then
			old:Destroy()
			table.insert(log, "removed " .. name)
		end
	end

	-- Roblox merges the maps of a SurfaceAppearance or a MaterialVariant into a texture pack. For our uploaded pictures it did not find these
	-- packs (30 December 2026), and everything that used one was grey. So a published place only has plain colour pictures, and the
	-- grounds fall back to the materials of Roblox, see Soils.luau.
	local count = 0
	for _, item in game:GetDescendants() do
		if item:IsA("MaterialVariant") then
			item:Destroy()
			count += 1
		elseif item:IsA("SurfaceAppearance") and item.Parent and item.Parent:IsA("MeshPart") then
			local part, file = item.Parent :: any, if KIND == "Lobby" then (FILES.__skin :: any)[item.Parent.Name] else nil
			if file then
				part.TextureID = url(file.ColorMap)
			end
			item:Destroy()
			count += 1
		end
	end
	table.insert(log, count .. " merged surfaces taken off")
	-- Pictures that scripts name themselves.
	for _, item in game:GetDescendants() do
		if item:IsA("LuaSourceContainer") then
			local ok, source = pcall(function()
				return (item :: any).Source
			end)
			if ok and string.find(source, "rbxasset://textures/flare/", 1, true) then
				local new = string.gsub(source, "rbxasset://textures/(flare/[%w_/%.]+)", function(file)
					return url(file)
				end);
				(item :: any).Source = new
				table.insert(log, "script " .. item.Name)
			end
		end
	end
	return table.concat(log, ", ")
end
