-- Prints every piece of furniture with its solid boxes as JSON, for scripts/quality/solid.py.
--   lune run scripts/luau/pieces
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local serde = require("@lune/serde")
local stdio = require("@lune/stdio")

local function load(name: string): any
	local folder = setmetatable({}, { __index = function(_, child: string): string
		return child
	end })
	local source = fs.readFile(`src/run/shared/{name}.luau`)
	return luau.load(luau.compile(source), { debugName = name, environment = { script = { Parent = folder }, require = load } })()
end

local list = {}
for kind, row in load("Furniture").List do
	list[kind] = { w = row.w, d = row.d, h = row.h, class = row.class, made = row.made, solids = row.solids or false, shown = row.shown or false, block = row.block or false, moving = row.moving or false }
end
stdio.write(serde.encode("json", list))
