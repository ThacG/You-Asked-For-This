--!strict
-- Starts every module in a folder: all Init functions first, then all Start functions.
-- Init may only prepare its own state. Start may use other modules.
local Loader = {}

type Module = { Init: (() -> ())?, Start: (() -> ())? }

function Loader.run(folder: Instance)
	local modules: { { name: string, module: Module } } = {}
	for _, child in folder:GetChildren() do
		if child:IsA("ModuleScript") then
			table.insert(modules, { name = child.Name, module = (require :: any)(child) })
		end
	end
	table.sort(modules, function(a, b)
		return a.name < b.name
	end)
	for _, entry in modules do
		if entry.module.Init then
			entry.module.Init()
		end
	end
	for _, entry in modules do
		if entry.module.Start then
			task.spawn(entry.module.Start)
		end
	end
end

return Loader
