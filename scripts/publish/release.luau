-- Turns a private work place into the one that gets published. Run by the line that release.py prints, in Studio, in Edit.
-- The place must hold the newest code and pieces already. KIND is "Run" or "Lobby".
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
	for _, at in { { "ServerScriptService", "RunDrive" }, { "ServerScriptService", "Drive" }, { "ServerStorage", "LabInstall" }, { "ServerStorage", "LookBuild" }, { "ReplicatedStorage", "BossDeskSkin" } } do
		local old = game:GetService(at[1]):FindFirstChild(at[2])
		if old then
			old:Destroy()
			table.insert(log, "removed " .. at[2])
		end
	end
	local starter = game:GetService("StarterPlayer").StarterPlayerScripts
	if starter:FindFirstChild("BossDeskSkin") then
		starter.BossDeskSkin:Destroy()
	end

	if KIND == "Run" then -- the photo grounds, which only show once they are uploaded
		local store = game:GetService("MaterialService")
		for name, row in FILES.__grounds :: any do
			local old = store:FindFirstChild(name)
			if old then
				old:Destroy()
			end
			local new = Instance.new("MaterialVariant")
			new.Name, new.BaseMaterial, new.StudsPerTile, new.MaterialPattern = name, Enum.Material[row.base], row.studs, Enum.MaterialPattern.Organic
			new.ColorMap, new.NormalMap, new.RoughnessMap = url(row.diff), url(row.nor), url(row.rough)
			new:SetAttribute("Uploaded", true) -- game scripts may not read the pictures themselves
			new.Parent = store
			table.insert(log, "ground " .. name)
		end
	else -- real surfaces in place of the ones Studio made up from local pictures
		local looks, count = {}, 0
		for slot, maps in FILES.__skin :: any do
			local new = Instance.new("SurfaceAppearance")
			for map, file in maps do
				(new :: any)[map] = url(file)
			end
			looks[slot] = new
		end
		for _, part in game:GetDescendants() do
			if part:IsA("MeshPart") and looks[part.Name] then
				local old = part:FindFirstChildOfClass("SurfaceAppearance")
				if old then
					old:Destroy()
				end
				looks[part.Name]:Clone().Parent = part
				count += 1
			end
		end
		table.insert(log, count .. " surfaces")
	end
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
