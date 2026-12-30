-- Runs the pure rule tests outside Studio, so two agents can test at the same time. Needs Lune: https://github.com/lune-org/lune
--   lune run scripts/luau/test                    every suite below, one after the other
--   lune run scripts/luau/test run shop           only these. Suites share nothing, so run them side by side.
-- Only for modules without parts or players. It gives them script, require, Random and task the way Studio does.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

-- Roblox's Random is PCG32. The same seed gives the same numbers here and in Studio.
local function multiply(high: number, low: number): (number, number) -- times 6364136223846793005, in 64 bits
	local bHigh, bLow = 0x5851F42D, 0x4C957F2D
	local a0, a1, b0, b1 = low % 65536, low // 65536, bLow % 65536, bLow // 65536
	local p0, p1, p2 = a0 * b0, a0 * b1 + a1 * b0, a1 * b1
	local sum = p0 + (p1 % 65536) * 65536
	local carry = sum // 2 ^ 32 + p1 // 65536 + p2
	local function low32(a: number, b: number): number
		return ((a % 65536) * b + ((a // 65536 * b) % 65536) * 65536) % 2 ^ 32
	end
	return (carry + low32(high, bLow) + low32(low, bHigh)) % 2 ^ 32, sum % 2 ^ 32
end
local Random = {}
Random.__index = Random
function Random.new(seed: number?)
	local self = setmetatable({ high = 0, low = 0 }, Random)
	local start = math.floor(seed or os.clock() * 1e6)
	self:Next()
	local low = self.low + start % 2 ^ 32
	self.high, self.low = (self.high + start // 2 ^ 32 + low // 2 ^ 32) % 2 ^ 32, low % 2 ^ 32
	self:Next()
	return self
end
function Random:Next(): number
	local high, low = self.high, self.low
	local h, l = multiply(high, low)
	l += 105
	self.high, self.low = (h + l // 2 ^ 32) % 2 ^ 32, l % 2 ^ 32
	local xHigh, xLow = bit32.bxor(bit32.rshift(high, 18), high), bit32.bxor(bit32.bor(bit32.rshift(low, 18), bit32.lshift(high, 14)), low)
	return bit32.rrotate(bit32.bor(bit32.rshift(xLow, 27), bit32.lshift(xHigh, 5)), bit32.rshift(high, 27))
end
function Random:NextInteger(from: number, to: number): number
	return from + self:Next() * (to - from + 1) // 2 ^ 32
end
function Random:NextNumber(from: number?, to: number?): number
	local low, high = self:Next(), self:Next()
	local roll = (high + low / 2 ^ 32) / 2 ^ 32
	return if from and to then from + (to - from) * roll else roll
end
function Random:Shuffle(list: { any })
	for i = #list, 2, -1 do
		local j = self:NextInteger(1, i)
		list[i], list[j] = list[j], list[i]
	end
end

-- A folder or a script, found on disk the way script.Parent finds it in Studio.
local known: { [string]: boolean } = {} -- read before anything runs, because an index may not wait for the disk
local function walk(path: string)
	known[path] = true
	if fs.isDir(path) then
		for _, name in fs.readDir(path) do
			walk(`{path}/{name}`)
		end
	end
end
walk("src")
walk("tests")
local nodes: { [string]: any } = {}
local function node(path: string): any
	if not nodes[path] then
		nodes[path] = setmetatable({ path = path }, {
			__index = function(_, name: string)
				if name == "Parent" then
					return node((string.gsub(path, "/[^/]+$", "")))
				end
				for _, tail in { "", ".luau", ".lua" } do
					local full = `{path}/{name}{tail}`
					if known[full] then
						return node(full)
					end
				end
				error(`{path} has no {name}`)
			end,
		})
	end
	return nodes[path]
end
local SHARED = { Run = "src/run/shared", Contracts = "src/shared", Common = "src/common/shared" }
local game = {
	GetService = function(_, name: string)
		return if name == "ReplicatedStorage" then setmetatable({}, {
			__index = function(_, key: string)
				return node(SHARED[key])
			end,
		}) else {}
	end,
}
local task = { wait = function() end } -- nothing to be polite to out here
local loaded: { [string]: any } = {}
local revision: string?
local function load(which: any): any
	local path = if type(which) == "string" then which else which.path
	if loaded[path] == nil then
		local source
		if revision then
			local result = process.exec("git", { "show", revision .. ":" .. path })
			assert(result.ok, result.stderr)
			source = result.stdout
		else
			source = fs.readFile(path)
		end
		loaded[path] = luau.load(luau.compile(source, { optimizationLevel = 2, debugLevel = 1 }), {
			debugName = path, codegenEnabled = true,
			environment = {
				script = node(path), require = load, Random = Random, task = task, game = game, workspace = {}, warn = print,
				Vector3 = roblox.Vector3, Vector2 = roblox.Vector2, Color3 = roblox.Color3, CFrame = roblox.CFrame, UDim2 = roblox.UDim2, UDim = roblox.UDim, Font = roblox.Font, Enum = roblox.Enum,
			},
		})()
	end
	return loaded[path]
end

local SERVER, RUN = "src/run/server", "src/run/shared"
local layout, creatures = `{SERVER}/Shop/Layout.luau`, node(`{SERVER}/Creatures`)
local maze = `{SERVER}/Backrooms/Maze.luau`
local SUITES: { [string]: () -> string } = {
	run = function()
		return load("tests/run.luau")({
			Run = load(`{SERVER}/Run.luau`), Ledger = load(`{SERVER}/Ledger.luau`), Desk = load(`{SERVER}/Desk.luau`), Surprises = load(`{SERVER}/Surprises.luau`), Words = load(`{SERVER}/Words.luau`), Problems = load("src/run/shared/Problems.luau"), RunText = load("src/run/shared/RunText.luau"), Tricks = load("src/run/shared/Tricks.luau"), Kinds = load(`{SERVER}/Creatures/Kinds.luau`),
			Contract = load("src/shared/Contract.lua"), RunConfig = load(`{RUN}/RunConfig.luau`), Blanks = load(`{RUN}/Blanks.luau`), Unfinished = load(`{RUN}/Unfinished.luau`), Fit = load(`{RUN}/Fit.luau`), Capsules = load("src/common/shared/Capsules.luau"),
		})
	end,
	shop = function()
		return load("tests/shop.luau")(load(layout), 60)
	end,
	tomb = function()
		return load("tests/tomb.luau")(load(`{RUN}/Tomb.luau`))
	end,
	maze = function()
		return load("tests/maze.luau")(load(maze))
	end,
	shifts = function()
		return load("tests/shifts.luau")(load(maze), load(`{SERVER}/Backrooms/Shifts.luau`), load(`{SERVER}/Smash.luau`), creatures)
	end,
	smash = function()
		return load("tests/smash.luau")(load(layout), load(maze), load(`{SERVER}/Smash.luau`), creatures)
	end,
	giant = function()
		return load("tests/giant.luau")(load(layout), load(maze), load(creatures.Giant))
	end,
	["shifts-floors"] = function()
		return load("tests/shifts.luau")(load(maze), load(`{SERVER}/Backrooms/Shifts.luau`), load(`{SERVER}/Smash.luau`), creatures, true)
	end,
	["maze-dinosaur"] = function()
		return load("tests/dinosaur.luau")(load(maze), creatures, nil, nil, "solo, careful")
	end,
}

local PLACES = { "School", "Hospital", "Prison", "Mansion", "Station", "Forest", "City", "Beach", "Museum", "Circus", "Castle" }
for _, id in PLACES do
	SUITES[`maze-{string.lower(id)}`] = function()
		return load("tests/maze.luau")(load(maze).of(id), 40, load(`{RUN}/Furniture.luau`).List)
	end
end

local field = `{SERVER}/Open/Field.luau`
local function originalDesert(): any
	local cache = loaded
	-- The last commit before the open beach and forest, with the pyramid. Pinned so the check survives the next commit.
	loaded, revision = {}, "6561f11"
	local before = load(field).of("Desert")
	loaded, revision = cache, nil
	return before
end

for id in load(`{SERVER}/Open/Lands.luau`).List do
	SUITES[`field-{string.lower(id)}`] = function()
		return load("tests/field.luau")(load(field), load(`{SERVER}/Open/Lands.luau`), load(`{RUN}/Furniture.luau`).List, id, 120,
			load(`{RUN}/Places.luau`), load(`{RUN}/RunConfig.luau`), load(`{SERVER}/Backrooms/Gadgets.luau`), if id == "Desert" then originalDesert() else nil)
	end
end

for part, ids in { [""] = { "School", "Hospital", "Museum" }, ["-b"] = { "Prison", "Mansion", "Station" }, ["-c"] = { "Forest", "City", "Beach" }, ["-d"] = { "Circus", "Castle", "Desert" } } :: { [string]: { string } } do
	SUITES[`places{part}`] = function() -- in parts, so that they can run side by side
		local function of(id: string): any
			return if load(`{SERVER}/Open/Lands.luau`).List[id] then load(field).of(id) else load(maze).of(id)
		end
		return load("tests/places.luau")(ids, of, load(`{SERVER}/Backrooms/Gadgets.luau`), load(`{RUN}/Places.luau`), load("src/shared/Contract.lua"), load(`{RUN}/RunText.luau`), load(`{RUN}/Fit.luau`), load(`{SERVER}/Smash.luau`), load(`{RUN}/Furniture.luau`))
	end
end

-- Hunters and targets on open ground, a few that move in different ways.
SUITES["desert-baseline"] = function()
	return load("tests/desert.luau")(originalDesert(), load(field).of("Desert"))
end

for id in load(`{SERVER}/Open/Lands.luau`).List do
	local land = load(field).of(id)
	local prefix = if id == "Desert" then "open-" else "open-" .. string.lower(id) .. "-"
	for _, name in { "Zombie", "Dragon", "Snake", "Bees", "Ninja", "Yeti" } do
		SUITES[`{prefix}hunter-{string.lower(name)}`] = function()
			return load("tests/hunters.luau")(land, creatures, load(`{SERVER}/Smash.luau`), name)
		end
	end
	SUITES[prefix .. "dinosaur"] = function()
		return load("tests/dinosaur.luau")(land, creatures, 120, nil, "solo, careful")
	end
	SUITES[prefix .. "cat"] = function()
		return load("tests/prey.luau")(land, creatures, 120, "Cat", "rules", load(`{SERVER}/Smash.luau`).Class)
	end
end

for _, part in { "rules", "solo, rushing", "solo, sneaking", "two, rushing", "four, rushing" } do
	local tail = string.gsub(part, ", ", "-")
	for _, name in { "Chicken", "Cat" } do
		for where, map in { [""] = layout, ["maze-"] = maze } do
			SUITES[`{where}{string.lower(name)}-{tail}`] = function()
				return load("tests/prey.luau")(load(map), creatures, nil, name, part, load(`{SERVER}/Smash.luau`).Class)
			end
		end
	end
end
for name in load(creatures.Pets) do -- fewer rounds each, because there are so many of them
	for where, map in { [""] = layout, ["maze-"] = maze } do
		SUITES[`{where}pet-{string.lower(name)}`] = function()
			return load("tests/prey.luau")(load(map), creatures, 8, name, "pet", load(`{SERVER}/Smash.luau`).Class)
		end
	end
end
for _, part in { "solo, careful", "two, careful", "four, careful", "brave", "rage", "solo, double", "two, double", "four, double" } do -- the longest suite, in parts
	SUITES[`dinosaur-{string.gsub(part, ", ", "-")}`] = function()
		return load("tests/dinosaur.luau")(load(layout), creatures, nil, nil, part, load(`{SERVER}/Smash.luau`))
	end
end

for _, name in { "Zombie", "Ghost", "Statue", "Clown", "Spider", "Shark", "Robot", "Slime", "Skeleton", "Vampire", "Alien", "Werewolf", "Mummy", "Witch", "Pirate", "Ninja", "Dragon", "Bear", "Gorilla", "Snake", "Bees", "Wizard", "Devil", "Yeti" } do
	for where, map in { [""] = layout, ["maze-"] = maze } do
		SUITES[`{where}hunter-{string.lower(name)}`] = function()
			return load("tests/hunters.luau")(load(map), creatures, load(`{SERVER}/Smash.luau`), name)
		end
	end
end

SUITES.ages = function()
	local texts = {}
	for path in known do
		if string.find(path, "^src/.*%.luau?$") and not string.find(path, "/Ages.luau", 1, true) then
			texts[path] = fs.readFile(path)
		end
	end
	return load("tests/ages.luau")(load(`{RUN}/Ages.luau`), load(`{RUN}/Blanks.luau`), load(`{SERVER}/Desk.luau`), texts)
end

for _, name in { "jobs", "lock", "nerve", "tools", "treasures", "trouble" } do
	SUITES[name] = function()
		return load(`tests/{name}.luau`)(node(RUN), node(SERVER), load(layout), load(maze))
	end
end

local wanted = process.args
if #wanted == 0 then
	wanted = {}
	for name in SUITES do
		table.insert(wanted, name)
	end
	table.sort(wanted)
end
if wanted[1] == "list" then
	for name in SUITES do
		print(name)
	end
	process.exit(0)
end
local broken = false
for _, name in wanted do
	local start = os.clock()
	local ok, result = pcall(SUITES[name])
	print(`== {name}, {math.round((os.clock() - start) * 10) / 10} s\n{result}`)
	broken = broken or not ok or string.find(result, "FAILED") ~= nil or string.find(result, "[1-9]%d* failed") ~= nil or (string.find(result, " broken rules") ~= nil and not string.find(result, " 0 broken rules"))
end
process.exit(if broken then 1 else 0)
