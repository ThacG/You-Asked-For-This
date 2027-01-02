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
				if name == "WaitForChild" then
					return function(self: any, child: string)
						return self[child]
					end
				elseif name == "Parent" then
					return node((string.gsub(path, "/[^/]+$", "")))
				end
				for _, tail in { "", ".luau", ".lua" } do
					local full = `{path}/{name}{tail}`
					if known[full] then
						return node(full)
					end
				end
				if path == "src/run/client" then -- both places share their screens' building blocks
					return node(`src/lobby/client/{name}.luau`)
				end
				if path == "src/lobby/client" and known[`src/run/client/{name}.luau`] then
					return node(`src/run/client/{name}.luau`)
				end
				if path == "src/common/shared" and name == "Client" then -- it hangs below Common in both places
					return node("src/common/client")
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
				return if key == "WaitForChild" then function(_, child: string)
					return node(SHARED[child])
				end else node(SHARED[key])
			end,
		}) else {}
	end,
}
local task = { wait = function() end } -- nothing to be polite to out here
local loaded: { [string]: any } = {}
local revision: string?
local stage: { [string]: any }? -- a pretend Roblox for the lobby suites, see theatre below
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
			local change = stage and stage.changes and stage.changes[path]
			source = if change then change(source) else source
		end
		local home, scene = loaded, stage
		local function need(other: any): any -- also later, in the middle of a play, it finds what belongs to this theatre
			local before, beforeStage = loaded, stage
			loaded, stage = home, scene
			local result = load(other)
			loaded, stage = before, beforeStage
			return result
		end
		local environment: { [string]: any } = {
			script = node(path), require = need, Random = Random, task = task, game = game, workspace = {}, warn = print,
			Vector3 = roblox.Vector3, Vector2 = roblox.Vector2, Color3 = roblox.Color3, CFrame = roblox.CFrame, UDim2 = roblox.UDim2, UDim = roblox.UDim, Font = roblox.Font, ColorSequence = roblox.ColorSequence, NumberSequence = roblox.NumberSequence, NumberRange = roblox.NumberRange, Enum = roblox.Enum, Region3 = roblox.Region3,
		}
		for key, value in stage or {} do
			environment[key] = value
		end
		loaded[path] = luau.load(luau.compile(source, { optimizationLevel = 2, debugLevel = 1 }), { debugName = path, codegenEnabled = true, environment = environment })()
	end
	return loaded[path]
end

local SERVER, RUN = "src/run/server", "src/run/shared"
local layout, creatures = `{SERVER}/Shop/Layout.luau`, node(`{SERVER}/Creatures`)
local maze = `{SERVER}/Backrooms/Maze.luau`
local SUITES: { [string]: () -> string } = {
	run = function()
		return load("tests/run.luau")({
			Encore = load(`{SERVER}/Encore.luau`), Run = load(`{SERVER}/Run.luau`), Ledger = load(`{SERVER}/Ledger.luau`), Desk = load(`{SERVER}/Desk.luau`), Surprises = load(`{SERVER}/Surprises.luau`), Words = load(`{SERVER}/Words.luau`), Problems = load("src/run/shared/Problems.luau"), RunText = load("src/run/shared/RunText.luau"), Tricks = load("src/run/shared/Tricks.luau"), Kinds = load(`{SERVER}/Creatures/Kinds.luau`),
			Contract = load("src/shared/Contract.lua"), RunConfig = load(`{RUN}/RunConfig.luau`), Blanks = load(`{RUN}/Blanks.luau`), Unfinished = load(`{RUN}/Unfinished.luau`), Fit = load(`{RUN}/Fit.luau`), Capsules = load("src/common/shared/Capsules.luau"),
		})
	end,
	targets3 = function()
		return load("tests/targets3.luau")({
			Items = load("src/common/shared/Items.luau"),
			Lifting = load(`{RUN}/Lifting.luau`), Rolling = load(`{SERVER}/Rolling.luau`), Row = load(`{RUN}/Rolling.luau`), Pulling = load(`{RUN}/Pulling.luau`),
			Tricks = load(`{RUN}/Tricks.luau`), Pets = load(`{SERVER}/Creatures/Pets.luau`), Layout = load(layout), Grid = load(`{SERVER}/Creatures/Grid.luau`),
		})
	end,
	pile = function()
		return load("tests/pile.luau")(load("src/lobby/shared/Pile.luau"), load("src/common/shared/Items.luau"), load("src/common/shared/Mutations.luau"))
	end,
	shop = function()
		return load("tests/shop.luau")(load(layout), 60)
	end,
	great = function()
		return load("tests/great.luau")(load(maze).of("Museum"), load(`{RUN}/Furniture.luau`), 40)
	end,
	traps = function()
		local Lands = load(`{SERVER}/Open/Lands.luau`)
		return load("tests/traps.luau")(node(RUN), node(SERVER), function(place: string): any
			return if Lands.List[place] then load(`{SERVER}/Open/Field.luau`).of(place) else load(maze).of(place)
		end)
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
		return load("tests/smash.luau")(load(layout), load(maze), load(`{SERVER}/Smash.luau`), creatures, load(`{SERVER}/Open/Field.luau`))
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

local PLACES = { "School", "Hospital", "Prison", "Mansion", "Station", "Forest", "Beach", "Museum", "Circus", "Castle", "Cavern", "Hotel", "Airport", "Pool", "Cruise" }
for _, id in PLACES do
	SUITES[`maze-{string.lower(id)}`] = function()
		return load("tests/maze.luau")(load(maze).of(id), 40, load(`{RUN}/Furniture.luau`).List)
	end
end

SUITES.decks = function()
	return load("tests/decks.luau")(load(`{SERVER}/Shop/Decks.luau`), load(`{RUN}/Furniture.luau`), load(`{SERVER}/Open/Field.luau`), load(layout), load("tests/walker.luau"))
end
for _, id in { "Supermarket", "Backrooms", "School", "Hospital", "Prison", "Mansion", "Station", "Hotel", "Museum", "Cavern", "Airport", "Pool", "Beach", "Forest", "Desert", "Graveyard", "Farm", "Castle", "City", "ThemePark", "Circus", "Arctic", "Candyland", "Underwater", "Volcano", "Moon", "Jungle", "Zoo" } do -- does every hunter find a way to people upstairs, on roofs and in corners
	SUITES[`routes-{string.lower(id)}`] = function()
		local map = if id == "Supermarket" then load(layout) elseif load(`{SERVER}/Open/Lands.luau`).List[id] then load(`{SERVER}/Open/Field.luau`).of(id) else load(maze).of(id)
		return load("tests/routes.luau")(load, map, id, 2)
	end
end
SUITES.upstairs = function() -- hunters on stairs, upper floors and roofs: down again, broken houses, how many come up, and who cannot get there
	return load("tests/upstairs.luau")(load)
end
SUITES.ahead = function() -- the houses of a place are looked over before the map is built, a little at a time
	return load("tests/ahead.luau")(load, maze)
end
SUITES.solid = function()
	return load("tests/solid.luau")(load(`{SERVER}/Shop/Decks.luau`), load(`{RUN}/Furniture.luau`), load(`{SERVER}/Open/Field.luau`), load(`{SERVER}/Open/Lands.luau`), load("tests/walker.luau"))
end
for _, id in { "School", "Hospital", "Prison", "Mansion", "Station", "Hotel", "Museum", "Cavern", "Airport", "Pool", "Cruise" } do -- every building with more than one storey
	SUITES[`storeys-{string.lower(id)}`] = function()
		return load("tests/storeys.luau")(load(`{SERVER}/Storeys.luau`), load(maze), load(`{SERVER}/Backrooms/Secrets.luau`), load(creatures.Grid), load(creatures.Brain), load(creatures.Stimuli), load(`{RUN}/Places.luau`), id, 12, load(`{SERVER}/Toys.luau`), load(`{SERVER}/Train.luau`), load(`{SERVER}/Rolling.luau`))
	end
end

local field = `{SERVER}/Open/Field.luau`
local function originalDesert(at: string?): any
	local cache = loaded
	-- The last commit before the open beach and forest, with the pyramid. Pinned so the check survives the next commit.
	loaded, revision = {}, at or "6561f11"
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

for part, ids in { [""] = { "School", "Hospital", "Museum" }, ["-b"] = { "Prison", "Mansion", "Station" }, ["-c"] = { "Forest", "City", "Beach" }, ["-d"] = { "Circus", "Castle", "Desert" }, ["-e"] = { "Cavern", "Graveyard", "Farm", "Arctic", "Hotel", "Candyland" }, ["-f"] = { "Airport" }, ["-g"] = { "Pool" }, ["-h"] = { "Cruise" } } :: { [string]: { string } } do
	SUITES[`places{part}`] = function() -- in parts, so that they can run side by side
		local function of(id: string): any
			return if load(`{SERVER}/Open/Lands.luau`).List[id] then load(field).of(id) else load(maze).of(id)
		end
		return load("tests/places.luau")(ids, of, load(`{SERVER}/Backrooms/Gadgets.luau`), load(`{RUN}/Places.luau`), load("src/shared/Contract.lua"), load(`{RUN}/RunText.luau`), load(`{RUN}/Fit.luau`), load(`{SERVER}/Smash.luau`), load(`{RUN}/Furniture.luau`))
	end
end

-- Every place has music: its own song, or one it borrows.
SUITES.songs = function()
	local config, marks = load(`{RUN}/RunConfig.luau`), require("@lune/serde").decode("json", fs.readFile("assets/quality/Sounds.json"))
	local silent = {}
	for place in config.SoloTime do
		local song = marks[config.BorrowedSong[place] or place]
		if not song or song.kind ~= "music" then
			table.insert(silent, place)
		end
	end
	return if #silent == 0 then "PASS every place has music" else `FAILED no music for {table.concat(silent, ", ")}`
end

-- Hunters and targets on open ground, a few that move in different ways.
SUITES["desert-baseline"] = function()
	-- Since 2 January 2027 the ground covered by what leans is right, which moved a few things in every desert. Pinned after that.
	return load("tests/desert.luau")(originalDesert("d91e7939"), load(field).of("Desert"))
end

for id in load(`{SERVER}/Open/Lands.luau`).List do
	local land = load(field).of(id)
	local prefix = if id == "Desert" then "open-" else "open-" .. string.lower(id) .. "-"
	for _, name in { "Zombie", "Dragon", "Snake", "Bees", "Ninja", "Yeti", "Goose", "Octopus", "Frog", "Grandma", "Crocodile", "Santa", "Rat", "Baby", "Elephant", "Troll", "GiantCrab", "Bat", "Nutcracker", "Noob" } do
		for tail, part in { [""] = "usual", ["-endless"] = "endless" } do
			SUITES[`{prefix}hunter-{string.lower(name)}{tail}`] = function()
				return load("tests/hunters.luau")(land, creatures, load(`{SERVER}/Smash.luau`), name, part)
			end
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

for _, name in { "Zombie", "Ghost", "Statue", "Clown", "Spider", "Shark", "Robot", "Slime", "Skeleton", "Vampire", "Alien", "Werewolf", "Mummy", "Witch", "Pirate", "Ninja", "Dragon", "Bear", "Gorilla", "Snake", "Bees", "Wizard", "Devil", "Yeti", "Doppelganger", "Brainrot", "Goose", "Snowman", "Octopus", "Frog", "Grandma", "Crocodile", "Santa", "Rat", "Baby", "Elephant", "Troll", "GiantCrab", "Bat", "Nutcracker", "Noob" } do
	for where, map in { [""] = layout, ["maze-"] = maze } do
		SUITES[`{where}hunter-{string.lower(name)}`] = function()
			return load("tests/hunters.luau")(load(map), creatures, load(`{SERVER}/Smash.luau`), name)
		end
	end
end

-- Every size of every monster: the rules alone, then a few rounds each, in parts side by side.
for _, part in { "", "small a", "small b", "small c", "small d", "big a", "big b", "big c", "big d" } do
	SUITES[if part == "" then "sizes" else `sizes-{string.gsub(part, " ", "-")}`] = function()
		local maps = { shop = load(layout), maze = load(maze), Desert = load(field).of("Desert") }
		return load("tests/sizes.luau")(maps, creatures, load(`{SERVER}/Smash.luau`), load(`{RUN}/Fit.luau`), load("tests/hunters.luau"), if part == "" then nil else part)
	end
end
SUITES["giant-sizes"] = function()
	return load("tests/giant.luau")(load(layout), load(maze), load(creatures.Giant), "sizes")
end
for suite, part in { ["huge-sandworm"] = "Sandworm", ["huge-cyclops"] = "Cyclops", ["huge-house"] = "HauntedHouse", ["huge-colossus"] = "Colossus", ["huge-plant"] = "Flytrap", ["huge-hydra"] = "Hydra", ["huge-jellyfish"] = "Jellyfish", ["huge-centipede"] = "Centipede", ["huge-whale"] = "SkyWhale", ["huge-volcano"] = "WalkingVolcano" } :: { [string]: string } do -- those that are huge by nature
	SUITES[suite] = function()
		return load("tests/huge.luau")(part, load, { layout = layout, maze = maze, field = field, server = SERVER, run = RUN, more = if fs.isFile(`tests/{suite}.luau`) then load(`tests/{suite}.luau`) else nil })
	end
end
SUITES["giant-roams"] = function() -- its walk over every open map
	return load("tests/giant.luau")(load(layout), load(maze), load(creatures.Giant), "roams")
end

SUITES.hotel = function()
	return load("tests/hotel.luau")(load("src/run/shared/Lift.luau"), load("src/run/shared/Guests.luau"), load(`{RUN}/Hotel.luau`), load(maze).of("Hotel"), load(`{RUN}/Furniture.luau`).List, load(`{SERVER}/Creatures/Grid.luau`))
end
SUITES.goose = function()
	return load("tests/goose.luau")(load(layout), creatures)
end

for suite, part in { monsters4 = "rules", ["monsters4-sizes"] = "sizes" } :: { [string]: string } do -- the teacher and the scarecrow
	SUITES[suite] = function()
		return load("tests/monsters4.luau")(part, load(maze), creatures, nil, load(`{RUN}/Blanks.luau`))
	end
end
for suite, id in { ["monsters4-open"] = "Desert", ["monsters4-shop"] = "" } :: { [string]: string } do
	SUITES[suite] = function()
		return load("tests/monsters4.luau")("map", if id == "" then load(layout) else load(field).of(id), creatures)
	end
end

SUITES.wave3 = function() -- the monster snowman, the big capybara and the tiger
	return load("tests/wave3.luau")(load(layout), creatures, load(`{RUN}/Blanks.luau`))
end

SUITES.wave4 = function() -- the gingerbread man, gnome, tornado, pumpkin, piano, train, bubbles and birthday
	return load("tests/wave4.luau")("rules", load(maze), creatures, {
		Candles = load(`{RUN}/Candles.luau`), Problems = load(`{RUN}/Problems.luau`), Tricks = load(`{RUN}/Tricks.luau`), Train = load(`{SERVER}/Train.luau`),
		Blanks = load(`{RUN}/Blanks.luau`), RunText = load(`{RUN}/RunText.luau`),
	})
end

SUITES.wave5 = function() -- the octopus, frog and grandma, the potato, egg, unicorn, teddy and car, earthquake, gold and dance
	local places = {} :: { [string]: any }
	for _, id in PLACES do
		places[id] = load(maze).of(id)
	end
	for id in load(`{SERVER}/Open/Lands.luau`).List do
		places[id] = load(field).of(id)
	end
	places.Shop = load(layout)
	return load("tests/wave5.luau")(load(maze), creatures, {
		Toys = load(`{SERVER}/Toys.luau`), Tricks = load(`{RUN}/Tricks.luau`), Problems = load(`{RUN}/Problems.luau`),
		Blanks = load(`{RUN}/Blanks.luau`), RunText = load(`{RUN}/RunText.luau`), Contract = load("src/shared/Contract.lua"), Fit = load(`{RUN}/Fit.luau`),
		Places = places, Rolling = load(`{RUN}/Rolling.luau`),
	})
end

SUITES.shy = function() -- monsters leave a safe circle by foot, in the halls of the mansion and the school
	return load("tests/shy.luau")(load(maze), load(`{RUN}/Halls.luau`), load(creatures.Grid), load(`{SERVER}/Creatures/Shy.luau`))
end
SUITES.wave6 = function() -- the crocodile, Santa and the rats, and the four things and three problems
	return load("tests/wave6.luau")(load(maze), creatures, {
		Blanks = load(`{RUN}/Blanks.luau`), RunText = load(`{RUN}/RunText.luau`), Fit = load(`{RUN}/Fit.luau`), Contract = load("src/shared/Contract.lua"),
		Toys = load(`{SERVER}/Toys.luau`), Tricks = load(`{RUN}/Tricks.luau`), Problems = load(`{RUN}/Problems.luau`),
	})
end

for _, group in { "monsters", "targets", "problems" } do -- the baby to the noob, the trophy to the robot dog, the snow to the meeting
	SUITES[`wave7-{group}`] = function()
		return load(`tests/wave7-{group}.luau`)(load(maze), creatures, {
			Blanks = load(`{RUN}/Blanks.luau`), RunText = load(`{RUN}/RunText.luau`), Fit = load(`{RUN}/Fit.luau`), Contract = load("src/shared/Contract.lua"),
			Toys = load(`{SERVER}/Toys.luau`), Tricks = load(`{RUN}/Tricks.luau`), Problems = load(`{RUN}/Problems.luau`),
			Tales = load(`{SERVER}/Tales.luau`), Bothers = load(`{RUN}/Bothers.luau`), Quiz = load(`{RUN}/Quiz.luau`), Unfinished = load(`{RUN}/Unfinished.luau`),
		})
	end
end

SUITES.bonds = function() -- the friendship ribbon and tag
	return load("tests/bonds.luau")(load(`{RUN}/Bonds.luau`), load(`{RUN}/Problems.luau`), load("src/shared/Contract.lua"), load(`{RUN}/Fit.luau`), load(`{RUN}/Blanks.luau`), load(`{RUN}/RunText.luau`))
end

for suite, id in { ["wave3-maze"] = "", ["wave3-open"] = "Desert" } :: { [string]: string } do
	SUITES[suite] = function()
		return load("tests/wave3.luau")(if id == "" then load(maze) else load(field).of(id), creatures, nil)
	end
end

SUITES.ages = function()
	local texts = {}
	for path in known do
		if (string.find(path, "^src/") or string.find(path, "/src/", 1, true)) and string.find(path, "%.luau?$") and not string.find(path, "/Ages.luau", 1, true) then
			texts[path] = fs.readFile(path)
		end
	end
	return load("tests/ages.luau")(load(`{RUN}/Ages.luau`), load(`{RUN}/Blanks.luau`), load(`{SERVER}/Desk.luau`), texts)
end

SUITES["heads-hiccups-sticky"] = function()
	return load("tests/heads-hiccups-sticky.luau")({
		Ailments = load(`{RUN}/Ailments.luau`), Fit = load(`{RUN}/Fit.luau`), Blanks = load(`{RUN}/Blanks.luau`), Problems = load(`{RUN}/Problems.luau`), RunText = load(`{RUN}/RunText.luau`), Contract = load("src/shared/Contract.lua"),
	})
end

SUITES.finds = function()
	return load("tests/finds.luau")(node(RUN), node(SERVER), load(layout), load(maze))
end
for _, place in { "Supermarket", "Backrooms", "Hospital", "Prison", "Mansion", "Station", "Museum", "Circus", "Castle", "Forest", "Beach", "Desert", "Cavern", "Graveyard", "Farm", "Arctic", "Hotel", "Candyland", "Underwater", "Airport", "Pool", "Cruise" } do -- the plans with everything rare in them
	SUITES[`finds-{string.lower(place)}`] = function()
		return load("tests/finds.luau")(node(RUN), node(SERVER), load(layout), load(maze), { place })
	end
end

SUITES["finds-volcano"] = function()
	return load("tests/finds.luau")(node(RUN), node(SERVER), load(layout), load(maze), { "Volcano" })
end
SUITES["places-underwater"] = function()
	return load("tests/places.luau")({ "Underwater" }, load(field).of, load(`{SERVER}/Backrooms/Gadgets.luau`), load(`{RUN}/Places.luau`), load("src/shared/Contract.lua"), load(`{RUN}/RunText.luau`), load(`{RUN}/Fit.luau`), load(`{SERVER}/Smash.luau`), load(`{RUN}/Furniture.luau`))
end
SUITES["places-volcano"] = function()
	return load("tests/places.luau")({ "Volcano" }, load(field).of, load(`{SERVER}/Backrooms/Gadgets.luau`), load(`{RUN}/Places.luau`), load("src/shared/Contract.lua"), load(`{RUN}/RunText.luau`), load(`{RUN}/Fit.luau`), load(`{SERVER}/Smash.luau`), load(`{RUN}/Furniture.luau`))
end

SUITES["finds-moon"] = function()
	return load("tests/finds.luau")(node(RUN), node(SERVER), load(layout), load(maze), { "Moon" })
end
SUITES["places-moon"] = function()
	return load("tests/places.luau")({ "Moon" }, load(field).of, load(`{SERVER}/Backrooms/Gadgets.luau`), load(`{RUN}/Places.luau`), load("src/shared/Contract.lua"), load(`{RUN}/RunText.luau`), load(`{RUN}/Fit.luau`), load(`{SERVER}/Smash.luau`), load(`{RUN}/Furniture.luau`))
end

SUITES["finds-jungle"] = function()
	return load("tests/finds.luau")(node(RUN), node(SERVER), load(layout), load(maze), { "Jungle" })
end
SUITES["places-jungle"] = function()
	return load("tests/places.luau")({ "Jungle" }, load(field).of, load(`{SERVER}/Backrooms/Gadgets.luau`), load(`{RUN}/Places.luau`), load("src/shared/Contract.lua"), load(`{RUN}/RunText.luau`), load(`{RUN}/Fit.luau`), load(`{SERVER}/Smash.luau`), load(`{RUN}/Furniture.luau`))
end
SUITES["finds-zoo"] = function()
	return load("tests/finds.luau")(node(RUN), node(SERVER), load(layout), load(maze), { "Zoo" })
end
SUITES["places-zoo"] = function()
	return load("tests/places.luau")({ "Zoo" }, load(field).of, load(`{SERVER}/Backrooms/Gadgets.luau`), load(`{RUN}/Places.luau`), load("src/shared/Contract.lua"), load(`{RUN}/RunText.luau`), load(`{RUN}/Fit.luau`), load(`{SERVER}/Smash.luau`), load(`{RUN}/Furniture.luau`))
end
SUITES["finds-themepark"] = function()
	return load("tests/finds.luau")(node(RUN), node(SERVER), load(layout), load(maze), { "ThemePark" })
end
SUITES["places-themepark"] = function()
	return load("tests/places.luau")({ "ThemePark" }, load(field).of, load(`{SERVER}/Backrooms/Gadgets.luau`), load(`{RUN}/Places.luau`), load("src/shared/Contract.lua"), load(`{RUN}/RunText.luau`), load(`{RUN}/Fit.luau`), load(`{SERVER}/Smash.luau`), load(`{RUN}/Furniture.luau`))
end

for _, name in { "ceiling", "jobs", "lock", "nerve", "tools", "treasures", "trouble" } do
	SUITES[name] = function()
		return load(`tests/{name}.luau`)(node(RUN), node(SERVER), load(layout), load(maze))
	end
end

-- A pretend Roblox server for scripts with players, remotes and data stores. Its time is pretend too, so a minute of waiting costs nothing.
-- studio = true gives the stand-ins of Vault. false gives data stores that copy everything, as the real ones do, and can be told to fail.
local serde = require("@lune/serde")
local START = os.time()
-- Enums that are newer than lune. Their items are only ever compared.
local newer: { [string]: any } = {}
local ENUM = setmetatable({}, { __index = function(_, name: string): any
	local ok, known_ = pcall(function()
		return (roblox.Enum :: any)[name]
	end)
	if ok then
		return known_
	end
	newer[name] = newer[name] or setmetatable({}, { __index = function(all: any, item: string): any
		rawset(all, item, { Name = item })
		return rawget(all, item)
	end })
	return newer[name]
end })

local function theatre(studio: boolean): any
	local here: any = { now = 0, errors = {}, mail = {}, stores = {}, sorted = {}, asked = 0, warned = {}, budget = 100 }

	-- Time
	local queue: { any } = {}
	local function go(thread: thread, ...: any)
		local ok, problem = coroutine.resume(thread, ...)
		if not ok then
			table.insert(here.errors, tostring(problem))
		end
	end
	local clock = {}
	function clock.spawn(what: any, ...: any): thread
		local thread = if type(what) == "thread" then what else coroutine.create(what)
		go(thread, ...)
		return thread
	end
	function clock.delay(seconds: number, what: any, ...: any)
		table.insert(queue, { at = here.now + seconds, thread = if type(what) == "thread" then what else coroutine.create(what), args = table.pack(...) })
	end
	function clock.defer(what: any, ...: any)
		clock.delay(0, what, ...)
	end
	function clock.wait(seconds: number?): number
		local from = here.now
		clock.delay(math.max(seconds or 0, 1 / 60), coroutine.running())
		coroutine.yield()
		return here.now - from
	end
	function here.run(seconds: number) -- lets this many seconds go by
		local stop = here.now + seconds
		while true do
			local first
			for index, entry in queue do
				if entry.at <= stop and (not first or entry.at < queue[first].at) then
					first = index
				end
			end
			if not first then
				break
			end
			local entry = table.remove(queue, first)
			here.now = math.max(here.now, entry.at)
			go(entry.thread, table.unpack(entry.args, 1, entry.args.n))
		end
		here.now = stop
	end
	function here.play(what: () -> ...any, most: number?): ...any -- runs something that waits, and gives back what it returns
		local result
		clock.spawn(function()
			result = table.pack(pcall(what))
		end)
		local limit = here.now + (most or 120)
		while not result and here.now < limit do
			here.run(0.05)
		end
		assert(result, `it never came back {table.concat(here.errors, "\n")}`)
		if not result[1] then
			error(result[2], 0)
		end
		return table.unpack(result, 2, result.n)
	end

	-- Things
	local function signal(): any
		local links: { any } = {}
		local item = {}
		function item:Connect(act: any)
			local link = { on = true }
			function link:Disconnect()
				link.on = false
			end
			table.insert(links, { act = act, link = link })
			return link
		end
		function item:Once(act: any)
			local link: any
			link = item:Connect(function(...)
				link:Disconnect()
				act(...)
			end)
			return link
		end
		function item:Fire(...: any)
			for _, entry in table.clone(links) do
				if entry.link.on then
					clock.spawn(entry.act, ...)
				end
			end
		end
		return item
	end
	local KINDS = { Part = { "BasePart", "PVInstance" }, Seat = { "BasePart", "PVInstance" }, TrussPart = { "BasePart", "PVInstance" }, Model = { "PVInstance" }, PointLight = { "Light" }, SurfaceLight = { "Light" } } :: { [string]: { string } }
	local EVENTS = { "Changed$", "^Touched$", "^Died$", "^On", "Added$", "Removing$", "Finished$", "Failed$", "^Triggered$", "HoldBegan$", "HoldEnded$", "^Destroying$", "^Pressed$", "^Released$", "^MouseButton1", "^MouseEnter$", "^MouseLeave$", "^SelectionGained$", "^Activated$", "^Input%u%l+ed$", "^InputBegan$", "FocusReleased$", "^FocusLost$", "^TextBoxFocused$" }
	local methods, meta = {}, {}
	local function raw(item: any): any
		return rawget(item, "_")
	end
	function meta.__index(item: any, name: string): any
		local own = raw(item)
		if methods[name] then
			return methods[name]
		elseif own.values[name] ~= nil then
			return own.values[name]
		elseif own.signals[name] then
			return own.signals[name]
		end
		for _, child in own.children do
			if child.Name == name then
				return child
			end
		end
		for _, ending in EVENTS do
			if string.find(name, ending) and name ~= "OnServerInvoke" then
				own.signals[name] = signal()
				return own.signals[name]
			end
		end
		return nil
	end
	function meta.__newindex(item: any, name: string, value: any)
		local own = raw(item)
		local before = own.values[name]
		if name == "Parent" and before then
			table.remove(raw(before).children, table.find(raw(before).children, item) :: number)
		end
		own.values[name] = value
		if name == "CFrame" then
			own.values.Position = value.Position
		end
		if name == "Parent" and value and raw(value) then -- the script of a module is no thing in here
			table.insert(raw(value).children, item)
		elseif name == "Health" and before and before ~= value then
			item.HealthChanged:Fire(value)
		end
	end
	local function make(class: string, name: string?, parent: any?): any
		local item: any = setmetatable({ _ = { values = { ClassName = class, Name = name or class }, children = {}, attributes = {}, signals = {}, watch = {}, tags = {} } }, meta)
		if class == "Part" or class == "Seat" then -- as in Roblox, a new one lies in the middle of everything
			raw(item).values.CFrame, raw(item).values.Position = roblox.CFrame.new(), roblox.Vector3.zero
		elseif class == "ProximityPrompt" then
			raw(item).values.Enabled = true
		elseif class == "ScreenGui" then
			raw(item).values.AbsoluteSize, raw(item).values.AbsolutePosition = roblox.Vector2.new(1280, 720), roblox.Vector2.zero
		elseif class == "ScrollingFrame" then -- at its top, before anything was measured
			raw(item).values.CanvasPosition, raw(item).values.AbsoluteCanvasSize, raw(item).values.AbsoluteWindowSize = roblox.Vector2.zero, roblox.Vector2.zero, roblox.Vector2.zero
		elseif class == "TextLabel" then -- two lines, whatever it says
			raw(item).values.TextBounds = roblox.Vector2.new(200, 32)
		end
		item.Parent = parent
		return item
	end
	function methods:GetAttribute(name: string): any
		return raw(self).attributes[name]
	end
	function methods:GetAttributes(): { [string]: any }
		return table.clone(raw(self).attributes)
	end
	function methods:SetAttribute(name: string, value: any)
		assert(value == nil or type(value) == "string" or type(value) == "number" or type(value) == "boolean" or type(value) == "userdata", `attribute {name} cannot hold a {type(value)}`)
		if raw(self).attributes[name] ~= value then
			raw(self).attributes[name] = value
			if raw(self).watch[name] then
				raw(self).watch[name]:Fire()
			end
			if raw(self).signals.AttributeChanged then
				raw(self).signals.AttributeChanged:Fire(name)
			end
		end
	end
	function methods:GetAttributeChangedSignal(name: string): any
		raw(self).watch[name] = raw(self).watch[name] or signal()
		return raw(self).watch[name]
	end
	function methods:GetPropertyChangedSignal(name: string): any -- only ever fired by a test: part:GetPropertyChangedSignal(name):Fire()
		return self:GetAttributeChangedSignal("." .. name)
	end
	local function child(item: any, key: string, value: string): any
		for _, one in raw(item).children do
			if one[key] == value then
				return one
			end
		end
		return nil
	end
	function methods:FindFirstChild(name: string): any
		return child(self, "Name", name)
	end
	function methods:WaitForChild(name: string): any
		return child(self, "Name", name) or raw(self).values[name]
	end
	function methods:FindFirstChildOfClass(class: string): any
		return child(self, "ClassName", class)
	end
	function methods:FindFirstChildWhichIsA(class: string, deep: boolean?): any
		for _, one in if deep then self:GetDescendants() else raw(self).children do
			if one:IsA(class) then
				return one
			end
		end
		return nil
	end
	function methods:GetChildren(): { any }
		return table.clone(raw(self).children)
	end
	function methods:IsA(class: string): boolean
		return self.ClassName == class or table.find(KINDS[self.ClassName] or {}, class) ~= nil
	end
	function methods:Destroy()
		if raw(self).signals.Destroying then
			raw(self).signals.Destroying:Fire()
		end
		self.Parent = nil
		if raw(self).sitter then -- the weld of a seat
			raw(self).sitter.SeatPart = nil
		end
	end
	function methods:Sit(humanoid: any)
		local weld = make("Weld", "SeatWeld", self)
		raw(weld).sitter, humanoid.SeatPart = humanoid, self
		local root = humanoid.Parent:FindFirstChild("HumanoidRootPart")
		root.CFrame = self.CFrame
	end
	function methods:Clone(): any
		local copy = make(self.ClassName, self.Name)
		for name, value in raw(self).values do
			if name ~= "Parent" then
				raw(copy).values[name] = value
			end
		end
		for name, value in raw(self).attributes do
			raw(copy).attributes[name] = value
		end
		for _, one in raw(self).children do
			one:Clone().Parent = copy
		end
		return copy
	end
	function methods:ClearAllChildren()
		for _, one in table.clone(raw(self).children) do
			one:Destroy()
		end
	end
	function methods:GetDescendants(): { any }
		local list = {}
		for _, one in raw(self).children do
			table.insert(list, one)
			table.move(one:GetDescendants(), 1, #one:GetDescendants(), #list + 1, list)
		end
		return list
	end
	function methods:IsDescendantOf(other: any): boolean
		local above = self.Parent
		while above and above ~= other do
			above = above.Parent
		end
		return above ~= nil
	end
	function methods:GetState(): any -- of a humanoid: always on its feet. Of a key: whether a test holds it down
		if self.ClassName == "InputAction" then
			return raw(self).values.Held == true
		end
		return roblox.Enum.HumanoidStateType.Running
	end
	function methods:AddTag(tag: string)
		raw(self).tags[tag] = true
	end
	function methods:RemoveTag(tag: string)
		raw(self).tags[tag] = nil
	end
	function methods:HasTag(tag: string): boolean
		return raw(self).tags[tag] == true
	end
	function methods:FireClient(player: any, ...: any)
		assert(player.Parent, "a remote was fired at somebody who has left")
		table.insert(here.mail, { to = player, from = self.Name, ... })
	end
	function methods:GetPivot(): any
		local root = self:FindFirstChild("HumanoidRootPart")
		return (root or self).CFrame or (self.PrimaryPart and self.PrimaryPart.CFrame)
	end
	function methods:ChangeState() end -- of a Humanoid, which has no states in here
	function methods:Emit() end -- of particles, which are not there
	function methods:SetDistanceAttenuation() end -- of a sound in the room
	function methods:Play() end
	function methods:GetScale(): number
		return raw(self).scale or 1
	end
	function methods:ScaleTo(size: number)
		raw(self).scale = size
	end
	function methods:PivotTo(at: any)
		local root = self:FindFirstChild("HumanoidRootPart") or self
		root.CFrame, root.Position = at, at.Position
		local main = self.PrimaryPart
		if main and main ~= root then
			main.CFrame = at
		end
	end

	-- Data stores. Every value is copied through text. here.fail(what, store, key) may raise an error before anything happens,
	-- here.after(store, key) one after the value was written.
	local function copy(value: any): any
		return if value == nil then nil else serde.decode("json", serde.encode("json", value))
	end
	local function store(name: string, ordered: boolean): any
		local item = {}
		local data = setmetatable({}, { -- always the newest table, so that a test may put its own there at any time
			__index = function(_, key: string)
				return here.stores[name] and here.stores[name][key]
			end,
			__newindex = function(_, key: string, value: any)
				here.stores[name] = here.stores[name] or {}
				here.stores[name][key] = value
			end,
		})
		local function before(what: string, key: string?)
			clock.wait(0.02)
			if here.fail then
				here.fail(what, name, key)
			end
		end
		function item:GetAsync(key: string): any
			before("Get", key)
			return copy(data[key])
		end
		function item:UpdateAsync(key: string, how: any): any
			before("Update", key)
			local new = how(copy(data[key]))
			if new == nil then
				return nil
			end
			assert(not ordered or (type(new) == "number" and new % 1 == 0), "ordered stores hold whole numbers")
			data[key] = copy(new)
			if here.after then
				here.after(name, key)
			end
			return copy(new)
		end
		function item:GetSortedAsync(_: boolean, count: number, least: number?, most: number?): any
			before("Sorted")
			here.sorted[name] = (here.sorted[name] or 0) + 1
			local list = {}
			for key, value in here.stores[name] or {} do
				if value >= (least or value) and value <= (most or value) then
					table.insert(list, { key = key, value = value })
				end
			end
			table.sort(list, function(a, b)
				return a.value > b.value
			end)
			return {
				GetCurrentPage = function()
					return table.move(list, 1, math.min(count, #list), 1, {})
				end,
			}
		end
		function item:BatchGetAsync(keys: { string }): any
			assert(#keys <= 100, "too many keys")
			before("Batch")
			local found = {}
			for _, key in keys do
				found[key] = if data[key] then { value = data[key] } else nil
			end
			return found
		end
		return item
	end

	-- Services
	local players, replicated, world = make("Players"), make("ReplicatedStorage"), make("Workspace")
	world.Gravity = 196.2
	function methods:GetPlayers(): { any }
		return players:GetChildren()
	end
	function methods:GetPlayerByUserId(id: number): any
		assert(type(id) == "number", "Unable to cast string to User") -- as strict as the real one
		return child(players, "UserId", id :: any)
	end
	function methods:GetPlayerFromCharacter(character: any): any
		for _, player in players:GetChildren() do
			if character and player.Character == character then
				return player
			end
		end
		return nil
	end
	function methods:GetServerTimeNow(): number
		return 1000 + here.now
	end
	function methods:Raycast(from: any, way: any): any -- here.ray: what a test wants to be hit
		return if here.ray then here.ray(from, way) else nil
	end
	function methods:GetPartBoundsInBox(at: any, size: any): { any } -- here.box: the parts a test puts there
		return if here.box then here.box(at, size) else {}
	end
	function methods:IsFriendsWithAsync(id: number): boolean -- here.friends: a list by ID, here.down.Friends: Roblox does not answer
		clock.wait(0.3)
		here.asked += 1
		assert(not here.down.Friends, "pretend outage")
		return here.friends[id] == true
	end
	function methods:GetFriendsWhoPlayedAsync(): { number }
		here.asked += 1
		assert(not here.down.Friends, "pretend outage")
		return here.played
	end
	function methods:UserOwnsGamePassAsync(user: number, number: number): boolean -- here.passes: "user/number" -> true
		assert(not here.down.Passes, "pretend outage")
		return here.passes[`{user}/{number}`] == true
	end
	function methods:PromptGamePassPurchase(player: any, number: number)
		here.prompted = number
	end
	function methods:PromptProductPurchase(player: any, product: number)
		assert(not here.down.Prompt, "pretend outage")
		here.offered = product
	end
	function methods:GetProductInfoAsync(product: number): any -- here.shut: product -> true when it is off sale
		clock.wait(0.05)
		assert(not here.down.Sale, "pretend outage")
		return { IsForSale = not here.shut[product] }
	end
	function methods:GetUserIdFromNameAsync(name: string): number -- here.accounts: name in small letters -> ID
		clock.wait(0.05)
		here.asked += 1
		assert(not here.down.Names, "HTTP 429 (Too Many Requests)")
		return here.accounts[string.lower(name)] or error("Players:GetUserIdFromNameAsync() failed: Unknown user")
	end
	function methods:CaptureFocus() end
	function methods:ReleaseFocus() end
	function methods:GetFocusedTextBox(): any
		return nil
	end
	function methods:GenerateTextAsync(ask: any): any -- here.think: what the AI answers. It may wait with here.wait
		return { GeneratedText = here.think(ask.UserPrompt) }
	end
	here.wait = clock.wait
	here.scripts = { Common = node("src/common/server"), FindFirstChild = function(all: any, name: string)
		return rawget(all, name)
	end }
	here.shut, here.accounts, here.nobody = {}, {}, {}
	here.bus = {} -- who listens to which topic. Servers that share it hear each other. here.down.Mail: messages get lost
	here.down, here.friends, here.played, here.passes = {}, {}, {}, {}
	local tagged: { any }, tickets = {}, 0
	for name, path in { Common = "src/common/shared", Lobby = "src/lobby/shared", Run = "src/run/shared" } do
		raw(replicated).values[name] = node(path)
	end
	here.events = {} -- what the analytics were told: the method and its arguments
	local services: { [string]: any } = {
		AnalyticsService = setmetatable({}, {
			__index = function(_, method: string)
				return function(_, ...: any)
					assert(not here.down.Analytics, "pretend outage")
					table.insert(here.events, { method, ... })
				end
			end,
		}),
		Players = players, ServerStorage = make("ServerStorage"), ReplicatedStorage = replicated, ServerScriptService = here.scripts, MarketplaceService = make("MarketplaceService"), TeleportService = make("TeleportService"), AssetService = make("AssetService"), GuiService = make("GuiService"), UserInputService = make("UserInputService"), ProximityPromptService = make("ProximityPromptService"),
		PhysicsService = (function()
			local names, pairs_ = { "Default" }, {} :: { [string]: boolean }
			return {
				Pairs = pairs_, -- which two collide, as "A B" in the order of the letters. nil: they do
				IsCollisionGroupRegistered = function(_, name)
					return table.find(names, name) ~= nil
				end,
				RegisterCollisionGroup = function(_, name)
					table.insert(names, name)
				end,
				GetRegisteredCollisionGroups = function()
					local list = {}
					for _, name in names do
						table.insert(list, { name = name })
					end
					return list
				end,
				CollisionGroupSetCollidable = function(_, a, b, on)
					assert(table.find(names, a) and table.find(names, b), "no such group")
					pairs_[if a < b then `{a} {b}` else `{b} {a}`] = on
				end,
			}
		end)(),
		RunService = {
			Heartbeat = signal(), PreSimulation = signal(), Stepped = signal(), PreRender = signal(), -- the last three for scripts of a client
			Bound = {}, -- what runs at a place of its own in a frame, by name: where it stands, what it does, and the link that fires it with PreRender
			BindToRenderStep = function(self: any, name: string, at: any, act: any)
				self.Bound[name] = { at = at, act = act, link = self.PreRender:Connect(act) }
			end,
			UnbindFromRenderStep = function(self: any, name: string)
				if self.Bound[name] then
					self.Bound[name].link:Disconnect()
					self.Bound[name] = nil
				end
			end,
			IsStudio = function()
				return studio
			end,
		},
		HttpService = {
			GenerateGUID = function()
				tickets += 1
				return `ticket-{tickets}`
			end,
			JSONEncode = function(_, value)
				return serde.encode("json", value)
			end,
			JSONDecode = function(_, text)
				return serde.decode("json", text)
			end,
		},
		DataStoreService = {
			GetDataStore = function(_, name)
				return store(name, false)
			end,
			GetOrderedDataStore = function(_, name)
				return store(name, true)
			end,
			GetRequestBudgetForRequestType = function()
				return here.budget
			end,
		},
		CollectionService = {
			GetTagged = function(_, tag)
				local list = {}
				for _, item in tagged do
					if item:HasTag(tag) then
						table.insert(list, item)
					end
				end
				return list
			end,
			GetInstanceAddedSignal = function()
				return signal()
			end,
			GetInstanceRemovedSignal = function()
				return signal()
			end,
			HasTag = function(_, item, tag)
				return item:HasTag(tag)
			end,
			AddTag = function(_, item, tag)
				item:AddTag(tag)
			end,
			RemoveTag = function(_, item, tag)
				raw(item).tags[tag] = nil
			end,
		},
		MessagingService = {
			SubscribeAsync = function(_, topic, act)
				table.insert(here.bus, { topic = topic, hear = function(data)
					clock.spawn(act, { Data = data })
				end })
			end,
			PublishAsync = function(_, topic, data)
				assert(not here.down.Mail, "pretend outage")
				for _, listener in here.bus do
					if listener.topic == topic then
						listener.hear(data)
					end
				end
			end,
		},
		TweenService = { -- nothing moves in here
			Create = function()
				return { Play = function() end, Cancel = function() end, Destroy = function() end }
			end,
		},
		UserService = {
			GetUserInfosByUserIdsAsync = function(_, ids) -- here.nobody: ID -> true when there is no such account
				here.asked += 1
				assert(not here.down.Names, "pretend outage")
				local list = {}
				for _, id in ids do
					if id > 0 and not here.nobody[id] then
						table.insert(list, { Id = id, Username = `User_{id}`, DisplayName = `Player {id}` })
					end
				end
				return list
			end,
		},
	}
	function here.tag(item: any, ...: string)
		for _, tag in { ... } do
			item:AddTag(tag)
		end
		table.insert(tagged, item)
	end
	function here.join(id: number, name: string, at: any?): any -- somebody arrives, with a character at this spot
		local player, character = make("Player", name), make("Model", name)
		local root, humanoid = make("Part", "HumanoidRootPart", character), make("Humanoid", "Humanoid", character)
		player.UserId, player.DisplayName, player.Character = id, name, character
		character.PrimaryPart = root
		character:PivotTo(roblox.CFrame.new(at or roblox.Vector3.new(500, 3, 500)))
		humanoid.MaxHealth, humanoid.Health = 100, 100
		player.Parent = players
		players.PlayerAdded:Fire(player)
		return player
	end
	function here.quit(player: any)
		players.PlayerRemoving:Fire(player)
		player.Parent = nil
	end
	function here.post(player: any, from: string): { any } -- what this remote has sent to somebody since the last look
		local list, rest = {}, {}
		for _, letter in here.mail do
			table.insert(if letter.to == player and letter.from == from then list else rest, letter)
		end
		here.mail = rest
		return list
	end
	here.make, here.players, here.replicated, here.workspace, here.market = make, players, replicated, world, services.MarketplaceService
	here.size = function(value: any): number -- letters it takes in a store
		return #serde.encode("json", value)
	end
	here.heartbeat, here.services, here.signal = services.RunService.Heartbeat, services, signal
	here.Vector3, here.CFrame, here.Enum = roblox.Vector3, roblox.CFrame, ENUM

	local env = {
		Enum = ENUM, workspace = world, task = clock, Instance = { new = make }, TweenInfo = { new = function() end }, Rect = roblox.Rect, NumberSequenceKeypoint = roblox.NumberSequenceKeypoint, ColorSequence = roblox.ColorSequence, ColorSequenceKeypoint = roblox.ColorSequenceKeypoint, NumberSequence = roblox.NumberSequence,
		game = {
			BindToClose = function(_, act)
				here.close = act
			end,
			GetService = function(_, name)
				return assert(services[name], name)
			end,
		},
		os = {
			clock = function()
				return here.now
			end,
			time = function() -- goes on with the pretend time
				return START + math.floor(here.now)
			end,
		},
		warn = function(...)
			local said = {}
			for i, one in { ... } do
				said[i] = tostring(one)
			end
			table.insert(here.warned, table.concat(said, " "))
		end,
		RaycastParams = {
			new = function()
				return {}
			end,
		},
	}
	here.time = env.os.time
	function here.begin(what: () -> ()) -- starts something that never ends, such as the loop of a controller
		clock.spawn(what)
	end
	local own: { [string]: any } = {}
	function here.stand(path: string, value: any) -- a stand-in for a module, for everything that is loaded after this
		own[path] = value
	end
	function here.change(path: string, how: (string) -> string) -- a file that is a bit different in this theatre only
		env.changes = env.changes or {}
		env.changes[path] = how
	end
	function here.load(path: string, old: string?): any -- a module that lives in this theatre only. Not inside play, because reading a file waits in its own way. old: as it was in this commit, one theatre for each.
		local before, beforeStage = loaded, stage
		loaded, stage, revision = own, env, old
		local ok, result = pcall(load, path)
		loaded, stage, revision = before, beforeStage, nil
		assert(ok, if ok then nil else tostring(result))
		return result
	end
	return here
end

-- New suites appear here as soon as their file exists, so nobody has to wait for anybody.
local function later(name: string, how: (any) -> string)
	if known[`tests/{name}.luau`] then
		SUITES[name] = function()
			return how(load(`tests/{name}.luau`))
		end
	end
end
later("trapservice", function(test) -- the server side of the company traps on the pretend server
	return test(theatre, load(`{RUN}/Traps.luau`))
end)
later("quick", function(test)
	return test(load(`{SERVER}/Quick.luau`), load(`{SERVER}/Desk.luau`), load("src/shared/Contract.lua"),
		load(`{RUN}/RunConfig.luau`), load(`{RUN}/Blanks.luau`), load(`{RUN}/Fit.luau`), load(`{RUN}/Unfinished.luau`),
		load(`{SERVER}/Open/Lands.luau`), load(`{RUN}/Places.luau`), load(field))
end)
later("monster", function(test)
	return test(load(`{RUN}/MonsterShift.luau`), load(`{SERVER}/Run.luau`), load(`{SERVER}/Desk.luau`),
		load("src/shared/Contract.lua"), load(`{RUN}/RunConfig.luau`), load(`{RUN}/Blanks.luau`), load(`{RUN}/Fit.luau`),
		load("src/lobby/server/Party.luau"))
end)
later("monster-driver", function(test)
	return test(theatre)
end)
later("monster-maps", function(test)
	return test(load(`{RUN}/MonsterShift.luau`), load(layout), load(field).of("Beach"),
		load(`{SERVER}/Creatures/Grid.luau`), load(`{SERVER}/Creatures/Kinds.luau`))
end)
later("modes", function(test)
	return test(load("src/common/shared/Modes.luau"), load("src/lobby/server/Party.luau"),
		load(`{SERVER}/Run.luau`), load(`{RUN}/RunConfig.luau`), load(`{SERVER}/Encore.luau`))
end)
if known["tests/story.luau"] then -- the mode Story with harmless chapters
	for _, part in { "rules", "solo", "crew" } do
		SUITES[`story-{part}`] = function()
			return load("tests/story.luau")(theatre, node("src/shared"), part, load(`{SERVER}/Run.luau`), load(`{RUN}/RunConfig.luau`), load(`{SERVER}/Story.luau`))
		end
	end
end
later("party", function(test)
	return test(load("src/lobby/server/Party.luau"))
end)
later("invites", function(test)
	return test(load("src/lobby/server/Invites.luau"), load("src/lobby/server/Party.luau"), theatre)
end)
later("shopkeeper", function(test)
	return test(theatre, load("src/common/shared/Shop.luau"), load("src/common/shared/Settings.luau"), load("src/common/shared/Passes.luau"), load("src/lobby/shared/OfficeText.luau"))
end)
later("layout", function(test) -- where everybody has put the parts of their screen: saving, edges, overlap and the ready layouts
	return test(load("src/common/shared/Layout.luau"), load("src/common/shared/Settings.luau"))
end)
later("layout-client", function(test) -- the editor with mouse, controller and thumb, and the run that obeys it, on the pretend client
	return test(theatre)
end)
later("gear", function(test) -- active items and abilities: catalogue, buying, what comes along, old profiles, and the rules of using them
	return test(theatre, load("src/common/shared/Shop.luau"), load("src/common/shared/Gear.luau"), load("src/common/shared/Ladder.luau"), load(`{RUN}/GearRules.luau`), load(`{SERVER}/Creatures/Giant.luau`))
end)
later("quests", function(test) -- what opens the strong ones: the list, the shop, counting in a run, and saving it once
	return test(theatre, load("src/common/shared/Shop.luau"), load("src/common/shared/Gear.luau"), load("src/common/shared/Quests.luau"), load("src/common/shared/Ladder.luau"), load(`{SERVER}/Tally.luau`))
end)
SUITES["gear-finds"] = function() -- the single copies that lie on the maps: how often, who may take one, one use, coming back, a lost server
	return load("tests/gear-finds.luau")(theatre, node("src/shared"), load("tests/pen-service.luau"))
end
later("looks", function(test) -- what the shop sells to look good, by level, and footprints and confetti on the pretend client
	return test(theatre, load("src/common/shared/Shop.luau"), load("src/common/shared/Ladder.luau"), load("src/common/shared/Levels.luau"), load("src/common/shared/Flair.luau"))
end)
later("decor", function(test) -- the decorations of the capsule and the mugs: how they move, and the display on the pretend client
	return test(theatre, load("src/common/shared/Shop.luau"), load("src/common/shared/Decor.luau"), serde.decode("json", fs.readFile("scripts/blender/decor/decor.json")))
end)
later("gear-client", function(test) -- keys, aim, slots and every named moment on the pretend client, and the pages of inventory and shop
	return test(theatre, load("src/common/shared/Shop.luau"))
end)
later("huge-service", function(test) -- the sandworm, the cyclops and the haunted house on the pretend server
	return test(theatre)
end)
SUITES["huge-draw"] = function() -- how each of them is drawn, over the same server
	return load("tests/huge-service.luau")(theatre, load("tests/huge-draw.luau"))
end
SUITES["huge-hands"] = function() -- and whoever came after them
	return load("tests/huge-service.luau")(theatre, load("tests/huge-hands.luau"))
end
for i = 1, 3 do -- shared out, because every pair is played to its end
	SUITES[if i == 1 then "meets" else `meets-{i}`] = function()
		return load("tests/meets.luau")(theatre, node("src/shared"), load("tests/pen-service.luau"), i, 3)
	end
end
later("lunch", function(test)
	return test(load(`{RUN}/LunchRules.luau`), theatre, node("src/shared"))
end)
later("gearrules2", function(test)
	return load("tests/gearservice.luau")(theatre, load("src/common/shared/Gear.luau"), test)
end)
later("gearcases", function(test) -- two things at once, leaving and ending in the middle, and everything at random
	return load("tests/gearservice.luau")(theatre, load("src/common/shared/Gear.luau"), function(t)
		t.grid, t.theatre = load(`{SERVER}/Creatures/Grid.luau`), theatre
		return test(t)
	end)
end)
later("gearservice", function(test) -- the same on the pretend server: requests, monsters, colleagues, giants, loot and the next contract
	return test(theatre, load("src/common/shared/Gear.luau"))
end)
later("items", function(test)
	return test(node(RUN), node(SERVER), node("src/common"))
end)
later("career", function(test) -- the same on the pretend server: saving, counting, outages and old servers
	return test(theatre, node(RUN), node(SERVER), node("src/common"), load("src/lobby/server/Party.luau"), load("src/lobby/shared/RoomConfig.luau"))
end)
later("breath", function(test) -- what being out of breath sounds like
	return test(load("src/run/shared/Breath.luau"))
end)
later("bosstalk", function(test) -- how the boss types and what keys are called
	return test(theatre, node("src/common"))
end)
later("training", function(test) -- one real contract with a few hints, in place of a tutorial: the rules, and whole ones on the pretend server
	local files = {}
	for _, name in { "run.project.json", "tutorial.project.json", "scripts/publish/run.project.json", "scripts/publish/tutorial.project.json" } do
		files[name] = serde.decode("json", fs.readFile(name))
	end
	return test(theatre, node("src/shared"), load("src/common/shared/Modes.luau"), files)
end)
later("offices", function(test) -- who gets which office, likes and lifts, then the service on the pretend server
	return test(theatre, load("src/lobby/shared/Offices.luau"), load("src/common/shared/Likes.luau"), load("src/common/shared/Shop.luau"), load("src/common/shared/Levels.luau"))
end)
later("timecard", function(test) -- the time clock: its rules, then on the pretend server
	return test(theatre, node(RUN), node(SERVER), node("src/common"))
end)
later("progression", function(test) -- levels, index, numbers, awards and the contract of the day
	return test(node(RUN), node("src/common"))
end)
later("reel", function(test) -- short films as data, with made-up ones
	return test(theatre)
end)
later("excuse", function(test) -- the excuse after a failed contract: the rules, and the service with an AI that answers, waits or talks nonsense
	return test(theatre, node(RUN), node(SERVER))
end)
for _, part in { "rules", "monsters", "problems", "targets" } do -- the red pen on the pretend server, with the real contract and real maps
	SUITES[`pen-{part}`] = function()
		return load("tests/pen-service.luau")(theatre, node("src/shared"), part)
	end
end
later("pen", function(test) -- the red pen: which words fit, what they pay, and when it may write
	return test(theatre)
end)
later("pairs", function(test) -- two words that change each other, with a made-up module in the place of the real one
	return test(theatre, node("src/shared"))
end)
later("upstairs-server", function(test) -- the real CreatureService with people upstairs
	return test(theatre, node("src/shared"))
end)
for _, id in { "City", "Castle" } do -- no step of the server may take long, whatever 13 hunters look for
	SUITES[`pace-{string.lower(id)}`] = function()
		return load("tests/pace.luau")(theatre, node("src/shared"), id)
	end
end
later("pairs-client", function(test)
	return test(theatre)
end)
later("pen-client", function(test)
	return test(theatre)
end)
later("notice-client", function(test)
	return test(theatre)
end)
later("excuse-client", function(test)
	return test(theatre)
end)
later("reviews", function(test) -- what the target thinks of the crew: wishes, stars, lines, and the service on the pretend server
	return test(theatre, node(RUN), node(SERVER), node("src/common"))
end)
later("reviews-client", function(test)
	return test(theatre)
end)
later("extras", function(test) -- optional modules: with pretend ones, and without any
	return test(theatre, node(RUN), node(SERVER), node("src/common"))
end)
-- The optional modules themselves bring their own suites, when they lie on this computer. EXTRAS is another folder with src and tests in it.
for _, place in { process.env.EXTRAS or "assets/.local/Lore", "../../../assets/.local/Lore" } do
	if fs.isDir(`{place}/src`) and fs.isDir(`{place}/tests`) then
		walk(`{place}/src`)
		walk(`{place}/tests`)
		for _, file in fs.readDir(`{place}/tests`) do
			local name = string.match(file, "^([%w%-]+)%.luau$")
			if name then
				SUITES[`extras-{name}`] = function()
					return load(`{place}/tests/{file}`)(theatre, node(`{place}/src`), node(RUN), node(SERVER), node("src/common"))
				end
			end
		end
		break
	end
end
SUITES.travel = function() -- with pretend time, so the waiting between two teleports costs nothing
	local here = theatre(true)
	local modules = {}
	for _, name in { "Bank", "Records", "Flight" } do
		modules[name] = here.load(`src/common/server/{name}.luau`)
	end
	local test = here.load("tests/travel.luau")
	return here.play(function()
		return test(modules)
	end, 600)
end
SUITES["wave4-server"] = function() -- laces and the tornado, with pretend time
	return load("tests/wave4.luau")("server", load(maze), creatures, {}, theatre)
end
SUITES.halls = function() -- the five tall halls, and the mansion's rule on the pretend server
	return load("tests/halls.luau")(load(maze), load(`{RUN}/Halls.luau`), load(`{RUN}/Furniture.luau`), load(`{SERVER}/Backrooms/Gadgets.luau`), 40, theatre)
end
SUITES["wave7-tales"] = function() -- the trophy to the robot dog on the pretend server
	return load("tests/wave7-tales.luau")(theatre, load(maze))
end
SUITES["wave7-visitors"] = function() -- what the seven monsters do to people and their things on the pretend server
	return load("tests/wave7-visitors.luau")(theatre, load(maze))
end
SUITES["wave7-bothers"] = function() -- snow, loudspeaker, quiz and meeting on the pretend server
	return load("tests/wave7-bothers.luau")(theatre, load(maze))
end
SUITES["wave6-server"] = function() -- the lucky block, umbrella and crown and the three problems, with pretend time
	return load("tests/wave6-server.luau")(theatre)
end
SUITES["wave5-server"] = function() -- the things in somebody's arms and the three problems, with pretend time
	return load("tests/wave5-server.luau")(theatre)
end
SUITES["monsters4-server"] = function() -- detention, with pretend time
	return load("tests/monsters4.luau")("server", load(maze), creatures, theatre)
end
later("arctic", function(test)
	return test(node(RUN), node(SERVER), load(field), theatre)
end)
later("candyland", function(test)
	return test(node(RUN), node(SERVER), load(field), theatre)
end)
for part, seeds in { ["-a"] = { 1, 50 }, ["-b"] = { 51, 100 }, ["-c"] = { 101, 150 }, ["-d"] = { 151, 200 } } :: { [string]: { number } } do -- what every airport has to keep, 200 of them in four parts
	SUITES[`airport{part}`] = function()
		return load("tests/airport-maps.luau")({
			maze = load(maze).of("Airport"), Storeys = load(`{SERVER}/Storeys.luau`), Grid = load(`{SERVER}/Creatures/Grid.luau`), DepthMap = load(`{SERVER}/DepthMap.luau`),
			Belts = load(`{RUN}/Belts.luau`), Airport = load(`{RUN}/Airport.luau`), Furniture = load(`{RUN}/Furniture.luau`),
		}, seeds[1], seeds[2])
	end
end
later("airport", function(test)
	return test(load(maze).of("Airport"), load(`{SERVER}/Storeys.luau`), theatre)
end)
SUITES.vehicles = function()
	return load("tests/vehicles.luau")(node(RUN))
end
later("vehicles-client", function(test) -- the screen of a driver and of an onlooker
	return test(theatre)
end)
later("moon", function(test)
	return test(node(RUN), node(SERVER), load(field), theatre)
end)
later("jungle", function(test)
	return test(node(RUN), node(SERVER), load(field), theatre)
end)
later("jungle-models", function(test)
	return test(load(field), theatre)
end)
later("jungle-client", function(test)
	return test(node(RUN), theatre)
end)
for part = 1, 4 do -- 240 seeds in all
	SUITES[`jungle-map{part}`] = function()
		return load("tests/jungle-map.luau")(node(RUN), node(SERVER), load(field), part * 60 - 59, part * 60)
	end
end
for part = 1, 5 do -- 250 pools in all
	SUITES[`pool-maps{part}`] = function()
		return load("tests/pool-maps.luau")({
			maze = load(maze).of("Pool"), Storeys = load(`{SERVER}/Storeys.luau`), Grid = load(`{SERVER}/Creatures/Grid.luau`), DepthMap = load(`{SERVER}/DepthMap.luau`),
			TrapPlan = load(`{SERVER}/TrapPlan.luau`), Pool = load(`{RUN}/Pool.luau`), Furniture = load(`{RUN}/Furniture.luau`), Smash = load(`{SERVER}/Smash.luau`),
		}, part * 50 - 49, part * 50)
	end
end
later("pool", function(test)
	return test(node(RUN), theatre)
end)
later("pool-client", function(test)
	return test(theatre)
end)
later("pool-build", function(test)
	return test(load(maze).of("Pool"), theatre)
end)
later("cruise", function(test)
	return test(node(RUN), theatre)
end)
later("cruise-client", function(test)
	return test(theatre)
end)
later("cruise-build", function(test)
	return test(load(maze).of("Cruise"), theatre)
end)
for part = 1, 5 do -- 60 ships in all
	SUITES[`cruise-maps{part}`] = function()
		return load("tests/cruise-maps.luau")(node(RUN), node(SERVER), part * 12 - 11, part * 12)
	end
end
later("zoo", function(test)
	return test(node(RUN), node(SERVER), load(field), theatre)
end)
later("zoo-client", function(test)
	return test(node(RUN), load(field), theatre)
end)
for part = 1, 4 do -- 240 seeds in all
	SUITES[`zoo-map{part}`] = function()
		return load("tests/zoo-map.luau")(node(RUN), node(SERVER), load(field), part * 60 - 59, part * 60)
	end
end
later("themepark", function(test)
	return test(node(RUN), load(field), theatre)
end)
later("themepark-finds", function(test)
	return test(theatre)
end)
later("themepark-client", function(test)
	return test(node(RUN), load(field), theatre)
end)
for part = 1, 4 do -- 240 seeds in all
	SUITES[`themepark-map{part}`] = function()
		return load("tests/themepark-map.luau")(node(RUN), node(SERVER), load(field), part * 60 - 59, part * 60)
	end
end
later("volcano", function(test)
	return test(node(RUN), node(SERVER), load(field), theatre)
end)
later("underwater", function(test)
	return test(node(RUN), node(SERVER), load(field), theatre)
end)
later("city", function(test)
	return test(node(RUN), node(SERVER), load(field))
end)
later("farm", function(test)
	return test(node(RUN), node(SERVER), load(field), theatre)
end)
later("flop", function(test) -- whoever trips lies down, and gets up again
	return test(load("src/run/client/Flop.luau"))
end)
later("glide-parts", function(test) -- what the server moves a little at a time: doors, sinking platforms
	return test(theatre)
end)
later("carried", function(test) -- whoever is carried, and the camera that follows them
	return test(theatre, load(`{RUN}/Trip.luau`))
end)
later("loot-life", function(test) -- what every kind of loot does, on the pretend server
	local published = load("src/common/shared/Published.luau")
	local art = fs.readFile("src/common/shared/Art.luau")
	return test(load(`{RUN}/LootLife.luau`), load("src/common/shared/Items.luau"), load(`{RUN}/Treasures.luau`), function(name: string): boolean -- uploaded, or it has a stand-in that is
		return published.Sounds[name] ~= nil or published.Sounds[string.match(art, `[%s]{name} = "([^"]+)"`) or ""] ~= nil
	end, theatre)
end)
later("loot-beasts", function(test) -- the same against a real monster with its real brain
	return test(theatre, node("src/shared"))
end)
later("loot-button", function(test) -- its button with a mouse, a thumb and a controller
	return test(theatre)
end)
later("glide", function(test) -- loot that the server moves: drops, throws, the river
	return test(load(`{RUN}/Glide.luau`), theatre, function(pretend: any): any -- the client's side, in a world of its own
		local environment = table.clone(pretend)
		environment.CFrame, environment.Vector3 = roblox.CFrame, roblox.Vector3
		environment.typeof = function(value: any): string
			return typeof(value)
		end
		local code = luau.compile(fs.readFile("src/run/client/Motion.luau"), { optimizationLevel = 1, debugLevel = 1 })
		return luau.load(code, { debugName = "Motion", environment = environment })()
	end)
end)
later("rivers", function(test) -- which places have water that runs, and what it carries where
	return test(node(RUN), node(SERVER), load(field), theatre)
end)
later("trades", function(test)
	return test(node(RUN), theatre, node("src/common/shared").Items)
end)
later("listens", function(test)
	return test(load(maze), theatre)
end)
later("homeward", function(test) -- who may be moved by a problem or a monster, and somebody alone with SWAP on their way home
	local Lands = load(`{SERVER}/Open/Lands.luau`)
	return test(load(`{SERVER}/Homeward.luau`), load(`{SERVER}/Creatures/Grid.luau`), load(`{RUN}/Problems.luau`), load(`{RUN}/RunConfig.luau`), load(`{RUN}/Places.luau`), function(place: string): any
		return if place == "Supermarket" then load(layout) elseif Lands.List[place] then load(`{SERVER}/Open/Field.luau`).of(place) else load(maze).of(place)
	end, { "School", "Supermarket", "Backrooms", "Hospital", "Mansion", "Station", "Museum", "Hotel", "Forest", "City", "Castle", "Beach", "Farm", "Desert", "Cavern", "Arctic", "Airport", "Pool", "Cruise" }, theatre)
end)
later("storm-face", function(test) -- the face of the tornado, as the real script of a client draws it
	return test(theatre)
end)
later("storm", function(test) -- the tornado: its rules on real maps, and what it does on the pretend server
	local Lands = load(`{SERVER}/Open/Lands.luau`)
	return test({
		Whirl = load(`{SERVER}/Creatures/Whirl.luau`), Whirling = load(`{RUN}/Whirling.luau`), Kinds = load(`{SERVER}/Creatures/Kinds.luau`), Grid = load(`{SERVER}/Creatures/Grid.luau`),
		Brain = load(`{SERVER}/Creatures/Brain.luau`), Homeward = load(`{SERVER}/Homeward.luau`), Smash = load(`{SERVER}/Smash.luau`), Fit = load(`{RUN}/Fit.luau`), RunConfig = load(`{RUN}/RunConfig.luau`),
	}, function(place: string): any
		return if Lands.List[place] then load(`{SERVER}/Open/Field.luau`).of(place) else load(maze).of(place)
	end, theatre)
end)
later("depth", function(test) -- side jobs, tools against trouble, locks and trouble on the real maps of every place, with four pretend players
	local Lands = load(`{SERVER}/Open/Lands.luau`)
	return test({
		theatre = theatre, Unfinished = load(`{RUN}/Unfinished.luau`), node = node, rows = fs.readFile("scripts/blender/depth/table.py"), Places = load(`{RUN}/Places.luau`), Workload = load(`{RUN}/Workload.luau`), Nerve = load(`{RUN}/Nerve.luau`),
		Tools = load(`{RUN}/Tools.luau`), RunConfig = load(`{RUN}/RunConfig.luau`), Fit = load(`{RUN}/Fit.luau`), Grid = load(`{SERVER}/Creatures/Grid.luau`), Desk = load(`{SERVER}/Desk.luau`),
		layout = function(place: string): any
			return if place == "Supermarket" then load(layout) elseif Lands.List[place] then load(`{SERVER}/Open/Field.luau`).of(place) else load(maze).of(place)
		end,
	})
end)
later("difficulty", function(test)
	return test(node(RUN), node(SERVER))
end)
-- The way back: the strip on top, what the crew knows about the task, and the signs of every building.
later("compass", function(test)
	return test(load(`{RUN}/Compass.luau`), load(`{SERVER}/Seeking.luau`), load(`{SERVER}/Pings.luau`))
end)
later("compass-service", function(test)
	return test(theatre)
end)
later("sign-client", function(test) -- the sign somebody wears, on their own screen
	return test(theatre)
end)
later("compass-client", function(test)
	return test(theatre)
end)
for _, id in { "Supermarket", "Backrooms", "School", "Hospital", "Prison", "Mansion", "Station", "Museum", "Hotel", "Airport", "Pool", "Cruise", "Cavern" } do
	SUITES[`signs-{string.lower(id)}`] = function()
		local shop = id == "Supermarket"
		return load("tests/signs.luau")(load(`{SERVER}/Signs.luau`), if shop then load(layout) else load(maze).of(id), if shop then nil else load(`{SERVER}/Storeys.luau`), load(`{SERVER}/Backrooms/Secrets.luau`), if shop then nil else load(`{SERVER}/Maps/Styles.luau`), id, 30)
	end
end
for _, id in { "Supermarket", "Backrooms", "Mansion", "Hospital", "Airport", "Cruise", "Cavern", "City" } do
	SUITES[`signs-built-{string.lower(id)}`] = function()
		return load("tests/signs-built.luau")(theatre, id, if id == "City" then load(`{SERVER}/Open/Field.luau`).of(id) else nil)
	end
end
later("watch", function(test) -- whom somebody who is down may watch, and that a broken rule never stops the clock
	stage = { task = {
		spawn = function(act: any, ...: any): thread
			local thread = if type(act) == "thread" then act else coroutine.create(act)
			coroutine.resume(thread, ...)
			return thread
		end,
	} }
	local guard = load(`{SERVER}/Guard.luau`)
	stage = nil
	return test(load(`{RUN}/Watch.luau`), guard)
end)
later("objectives", function(test)
	return test(node(RUN), node(SERVER), load(layout), load(maze))
end)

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
