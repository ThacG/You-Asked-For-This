-- Compiles every script the way Studio does. Finds mistakes selene lets through. lune run scripts/luau/compile [more folders]
local fs, luau, process = require("@lune/fs"), require("@lune/luau"), require("@lune/process")
local bad, count = 0, 0
local function walk(folder: string)
	for _, name in fs.readDir(folder) do
		local at = `{folder}/{name}`
		if fs.isDir(at) then
			walk(at)
		elseif name:match("%.luau?$") then
			count += 1
			local ok, why = pcall(luau.compile, fs.readFile(at))
			if not ok then
				bad += 1
				print(at, why)
			end
		end
	end
end
walk("src")
for _, more in process.args do
	walk(more)
end
print(`{count} scripts compiled, {bad} broken`)
process.exit(if bad > 0 then 1 else 0)
