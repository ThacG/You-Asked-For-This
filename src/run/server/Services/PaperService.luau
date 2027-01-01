--!strict
-- What a player wrote on one of our forms, until it is a word that everybody may see. The contract form and the red pen share this way, so
-- a word gets on both what it gets on one: our own list, Roblox's text filter, the optional modules, and only then the closest word.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")

local Blanks = require(ReplicatedStorage.Run.Blanks)
local Desk = require(script.Parent.Parent.Desk)
local ExcuseService = require(script.Parent.ExcuseService)
local Extras = require(game:GetService("ServerScriptService").Common.Extras)
local GuessService = require(script.Parent.GuessService)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local StateService = require(script.Parent.StateService)

local PaperService = {}

local reading: { [Player]: boolean } = {} -- their form is at the filter
local filteredAt: { [number]: number } = ExcuseService.FilteredAt -- when each player last sent a word of their own

local function clock(): number
	return workspace:GetServerTimeNow()
end

function PaperService.Busy(player: Player): boolean
	return reading[player] == true
end

-- Seconds until the filter takes another word from them. Words of our own need no filter.
function PaperService.Pause(player: Player): number
	return math.max(0, (filteredAt[player.UserId] or -math.huge) + RunConfig.WriteAgain - clock())
end

-- asks: whose blank is which. left: seconds on the clock. no: the notice for a word that nobody may see.
-- Gives what may be printed by blank, the same without what the optional modules keep to themselves, and how many were refused.
function PaperService.Read(player: Player, asks: { [string]: any }, raw: any, left: number, run: any, no: string): ({ [string]: Desk.Word }, { [string]: any }, number)
	local id = player.UserId
	local words, new, refused = Desk.read(Blanks, asks, id, raw)
	local spoiled: { [string]: boolean } = {} -- blanks with something in them that nobody may see
	local typed: { [string]: string } = {} -- what stands in the others, as they spelled it
	if refused > 0 then
		StateService.Tell(player, no)
	end
	if #new > 0 then
		local passed: { string } = {}
		local pause = PaperService.Pause(player)
		if pause > 0 and pause < left - 1 then -- right after an excuse: their form lies there until the filter takes it
			reading[player] = true
			task.wait(pause)
			reading[player] = nil
		end
		if clock() - (filteredAt[id] or -math.huge) >= RunConfig.WriteAgain then
			filteredAt[id], reading[player] = clock(), true
			local list = {}
			for _, item in new do
				table.insert(list, item.word)
			end
			local ok, text = pcall(function()
				return TextService:FilterStringAsync(table.concat(list, " "), id):GetNonChatStringForBroadcastAsync()
			end)
			reading[player] = nil
			passed = if ok then string.split(text, " ") else {}
		end
		for i, item in new do
			local word = passed[i]
			if #passed == #new and not string.find(word, "#", 1, true) and Blanks.clean(word) == word and word ~= "" then
				words[item.blank] = { word = word }
			else
				refused += 1
				StateService.Tell(player, no)
			end
		end
	end
	for blank, owner in if type(raw) == "table" then asks else {} do
		local word = if owner == id then Blanks.clean(raw[blank], blank) else ""
		if word ~= "" then
			typed[blank], spoiled[blank] = if words[blank] then word else nil, if words[blank] then nil else true
		end
	end
	local others = Extras.read(player, words, { typed = typed, refused = spoiled, left = left, asks = asks, run = run })
	if #new > 0 then
		reading[player] = true
		GuessService.Near(others, RunConfig.GuessTime)
		reading[player] = nil
	end
	for _, word in words do
		word.by = player.DisplayName
	end
	return words, others, refused
end

return PaperService
