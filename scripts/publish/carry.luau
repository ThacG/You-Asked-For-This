-- Takes folders of finished pieces out of one saved place, so that another place can have them too. The lobby shows the items of the capsule run.
--   lune run scripts/publish/carry "<place.rbxlx>" "<out.rbxm>" LootPieces DepthPieces
local fs, process, roblox = require("@lune/fs"), require("@lune/process"), require("@lune/roblox")
local from, out = process.args[1], process.args[2]
local place = roblox.deserializePlace(fs.readFile(from))
local storage, found = place:GetService("ReplicatedStorage"), {}
for i = 3, #process.args do
	local folder = storage:FindFirstChild(process.args[i])
	if folder then
		table.insert(found, folder)
		print(folder.Name, #folder:GetDescendants())
	else
		print("MISSING", process.args[i])
	end
end
fs.writeFile(out, roblox.serializeModel(found))
