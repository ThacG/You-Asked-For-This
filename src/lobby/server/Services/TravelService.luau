--!strict
-- Flies a crew from its pad into a private run server. The run place is found by its name, see Atlas.
-- Before anyone leaves, the run is written down under a new ID. The run server gets the same ID from Roblox and looks it up.
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Atlas = require(ServerScriptService.Common.Atlas)
local Bank = require(ServerScriptService.Common.Bank)
local Capsules = require(ReplicatedStorage.Common.Capsules)
local Daily = require(ReplicatedStorage.Common.Daily)
local Flight = require(ServerScriptService.Common.Flight)
local Perks = require(ServerScriptService.Common.Perks)
local Records = require(ServerScriptService.Common.Records)

local TravelService = {}

TravelService.RunPlace = 0
TravelService.IsStub = true -- until the run place is found

-- story: the chapter and its checkpoint, for that mode.
-- Returns the players who are still here afterwards. daily: for the contract of the day, whose date is taken here and never from a client.
function TravelService.Send(players: { Player }, roomId: number, daily: boolean?, mode: string?, story: any?): { Player }
	if TravelService.IsStub then
		print(`[TravelService] STAND-IN: {#players} player(s) from room {roomId} would leave for the job now`)
		return players
	elseif #players == 0 then
		return players
	end
	local runId = HttpService:GenerateGUID(false)
	local crew = {}
	for seat, player in players do
		crew[seat] = player.UserId
	end
	local ok, problem = pcall(Records.open, runId, Capsules.List[roomId].id, crew, math.random(1, 99999), workspace:GetServerTimeNow(), if daily then Daily.day(workspace:GetServerTimeNow()) else nil, nil, mode, story)
	if not ok then
		warn("[TravelService] the run could not be written down:", problem)
		return players
	end
	for _, id in crew do
		task.spawn(pcall, Bank.enlist, id, runId)
	end
	Perks.flush(players) -- the run reads their settings when they arrive
	local left = Flight.send(TravelService.RunPlace, players, runId)
	if #left == #players then
		pcall(Records.cancel, runId)
	end
	return left
end

-- Back into a run that is still going. server: where it is played, when that is not the server with its own ID.
function TravelService.Rejoin(player: Player, runId: string, server: string?): boolean
	return not TravelService.IsStub and #Flight.send(TravelService.RunPlace, { player }, if server and server ~= "" then server else runId) == 0
end

function TravelService.Start()
	task.spawn(function()
		for try = 1, 6 do
			local id = Atlas.find(Atlas.Run)
			if id then
				TravelService.RunPlace, TravelService.IsStub = id, false
				return
			elseif game.GameId == 0 then
				return
			end
			task.wait(try * 5)
		end
		warn(`[TravelService] there is no place called "{Atlas.Run}" in this experience`)
	end)
end

return TravelService
