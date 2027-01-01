--!strict
-- Two words that change each other when they stand on the same contract. Which ones, and what then happens, only the optional module "Pairs"
-- knows, see Extras. Without it nothing ever comes of it. In here is what the game does around it: one pair a contract at most, the two
-- words that get a red circle, and when it begins and ends. Nobody hears from us that there is such a thing before it happens.
-- What the module may have, all of it optional:
--   Count: how many there are. Find(words): { number, blanks = the two that belong together }, or nil. words: the ids by blank,
--     Task, and Form of the monster. Every one was printed.
--   Task(words): what has to be done with the thing for these words to become a pair, if it matters.
--   Begin(number, world), Step(now, crew), End(number, blank): world has map, sheet, bird and late (the red pen wrote
--     it). blank: the line that is being crossed out. Nil when the contract is over, and then everything goes by itself.
--   Drive(animal, now, dt): true when it moved this one itself. Spare(player, why): true when this does not hurt them.
--   Refuse(player): true when they cannot take the thing now. Bonus(): a share of the pay, more or less.
--   Card(number): name, line, icon and picture for the index, see Strange in the lobby.
local ServerScriptService = game:GetService("ServerScriptService")

local CreatureService = require(script.Parent.CreatureService)
local Extras = require(ServerScriptService.Common.Extras)
local RunText = require(game:GetService("ReplicatedStorage").Run.RunText)

local PairService = {}

local MODULE = "Pairs"
local found: number? = nil -- of this contract, also once its words are gone
local on: { number: number, world: any, blanks: { string } }? = nil -- what goes on right now
local waiting: any = nil -- a pair of the red pen: it begins once both are there

-- The words of a sheet that were printed as what they are, by blank. Whoever sees two circles has to know why.
local function read(sheet: any): { [string]: string }
	local words = { Task = sheet.task or "Catch", Form = sheet.monster and sheet.monster.form }
	for _, line in sheet.lines or {} do
		if (line.blank == "Target" or line.blank == "Place" or line.blank == "Monster" or line.blank == "Twist") and not line.swap and line.fit ~= "Swap" then
			words[line.blank] = line.id
		end
	end
	return words
end

local function find(sheet: any): (number?, { string }?)
	if not Extras.has(MODULE) or sheet.daily or sheet.extra or sheet.quickTime or sheet.bare then
		return nil, nil
	end
	local answer = Extras.call(MODULE, "Find", read(sheet))
	if type(answer) == "table" and type(answer.number) == "number" and type(answer.blanks) == "table" and #answer.blanks == 2 then
		return answer.number, answer.blanks
	end
	return nil, nil
end

local function mark(sheet: any, blanks: { string }?, at: number?)
	sheet.pair = if blanks then { blanks = blanks, at = at } else nil
	sheet.stamp = if blanks then RunText.Advice elseif sheet.stamp == RunText.Advice then nil else sheet.stamp
end

-- Some pairs only work when the thing has to be caught. again(task): the same contract with another task. Before anything else is done to it.
function PairService.Task(sheet: any, daily: any, again: (task: string) -> any): any
	local task = if daily then nil else Extras.call(MODULE, "Task", read(sheet))
	return if type(task) == "string" and task ~= (sheet.task or "Catch") then again(task) else sheet
end

-- A finished contract that nobody has seen yet.
function PairService.Meet(sheet: any, daily: any): any
	local number, blanks = nil :: number?, nil :: { string }?
	if not daily then
		number, blanks = find(sheet)
	end
	if number then
		mark(sheet, blanks)
	end
	return sheet
end

local function finish(blank: string?)
	local was = on
	on, waiting = nil, nil
	if was then
		CreatureService.Drive = nil
		Extras.call(MODULE, "End", was.number, blank)
	end
end

local function begin(number: number, blanks: { string }, world: any)
	found = found or number
	on = { number = number, world = world, blanks = blanks }
	CreatureService.Drive = function(animal, now, dt)
		return Extras.call(MODULE, "Drive", animal, now, dt) == true
	end
	Extras.call(MODULE, "Begin", number, world)
end

-- Everything stands, and the doors are still shut.
function PairService.Load(map: any, sheet: any, bird: any)
	PairService.Unload()
	local number, blanks = find(sheet)
	if number and blanks and sheet.pair then
		begin(number, blanks, { map = map, sheet = sheet, bird = bird, late = false })
	elseif sheet.pair then -- the place had to be laid out without it, or it was saved by another version
		mark(sheet, nil)
	end
end

function PairService.Unload()
	finish()
	found = nil
end

-- The red pen is about to change this line. What is going on ends first, so that nothing of it is in the way.
function PairService.Crossed(blank: string)
	if (on and table.find(on.blanks, blank)) or (waiting and table.find(waiting.blanks, blank)) then
		finish(blank)
	end
end

-- It has written another word. map, bird: as they are now. ready: is everything there that was written?
function PairService.Rewritten(sheet: any, map: any, bird: any, now: number, ready: () -> boolean)
	if on or waiting then -- another line, which has nothing to do with it
		(on and on.world or waiting).bird = bird
		return
	end
	local number, blanks = find(sheet)
	mark(sheet, nil)
	if number and blanks and (found == nil or found == number) then
		found = number
		mark(sheet, blanks, now)
		waiting = { number = number, blanks = blanks, map = map, sheet = sheet, bird = bird, ready = ready }
	end
end

function PairService.Step(now: number, crew: { Player })
	local next = waiting
	if next and next.ready() then
		waiting = nil
		begin(next.number, next.blanks, { map = next.map, sheet = next.sheet, bird = next.bird, late = true })
	end
	if on then
		Extras.call(MODULE, "Step", now, crew)
	end
end

-- The pair of this contract, for the index. Nil most of the time.
function PairService.Found(): number?
	return found
end

function PairService.Spares(player: Player, why: string): boolean
	return on ~= nil and Extras.call(MODULE, "Spare", player, why) == true
end

function PairService.Refuses(player: Player): boolean
	return on ~= nil and Extras.call(MODULE, "Refuse", player) == true
end

function PairService.Bonus(): number
	local share = if on then Extras.call(MODULE, "Bonus") else nil
	return if type(share) == "number" and share == share then math.clamp(share, -0.6, 0.3) else 0
end

return PairService
