--!strict
-- Optional modules in ServerScriptService.Extras, one for every kind of place: "Run" and "Lobby". The game calls a hook by its name and goes
-- on as usual when there is no such module, no such function, or an error in it. Nothing in the game may depend on an answer.
local ServerScriptService = game:GetService("ServerScriptService")

local Extras = {}

local modules: { [string]: any } = {} -- false when there is none
local warned: { [string]: boolean } = {}

local function grumble(what: string, problem: any)
	if not warned[what] then -- once is enough, some of these run ten times a second
		warned[what] = true
		warn(`[Extras] {what}:`, problem)
	end
end

local function find(name: string): any
	local known = modules[name]
	if known ~= nil then
		return known
	end
	local folder = ServerScriptService:FindFirstChild("Extras")
	local module = folder and folder:FindFirstChild(name)
	if not module then
		modules[name] = false
		return false
	end
	local ok, result = pcall(require :: any, module)
	if not ok or type(result) ~= "table" then
		grumble(name, result)
	end
	modules[name] = if ok and type(result) == "table" then result else false
	return modules[name]
end

-- Puts something in the place of a module, or nothing at all. Only for tests.
function Extras.use(name: string, module: any)
	modules[name] = module or false
	table.clear(warned)
end

function Extras.has(name: string): boolean
	return find(name) ~= false
end

-- Calls one hook. Nil when nobody answers.
function Extras.call(name: string, hook: string, ...: any): any
	local module = find(name)
	local act = module and module[hook]
	if type(act) ~= "function" then
		return nil
	end
	local ok, result = pcall(act, ...)
	if not ok then
		grumble(`{name}.{hook}`, result)
		return nil
	end
	return result
end

-- What one player typed, before anybody else sees it: their words without those a hook keeps to itself. Those are never guessed or counted.
-- form: typed (cleaned words by blank), refused (blanks that did not pass), left (seconds on the clock), asks, run
function Extras.read(player: any, words: { [string]: any }, form: any): { [string]: any }
	local held = Extras.call("Run", "Read", player, words, form)
	if type(held) ~= "table" then
		return words
	end
	local others = {}
	for blank, word in words do
		if not held[blank] then
			others[blank] = word
		end
	end
	return others
end

-- A sheet of theirs in place of ours. Only one that can be played.
function Extras.swap(sheet: any, run: any): any
	local other = Extras.call("Run", "Swap", sheet, run)
	if type(other) == "table" and type(other.spec) == "table" and type(other.pay) == "number" and type(other.seed) == "number" and type(other.seconds) == "number" and type(other.lines) == "table" then
		return other
	end
	return sheet
end

return Extras
