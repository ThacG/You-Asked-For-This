--!strict
-- Flies a crew from its pad into a private run server. RunPlace is filled in once that place exists.
-- Before anyone leaves, the run is written down under a new ID. The run server gets the same ID from Roblox and looks it up.
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Bank = require(ServerScriptService.Common.Bank)
local Capsules = require(ReplicatedStorage.Common.Capsules)
local Flight = require(ServerScriptService.Common.Flight)
local Records = require(ServerScriptService.Common.Records)

local TravelService = {}

TravelService.RunPlace = 0
TravelService.IsStub = TravelService.RunPlace == 0

-- Returns the players who are still here afterwards.
function TravelService.Send(players: { Player }, roomId: number): { Player }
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
	local ok, problem = pcall(Records.open, runId, Capsules.List[roomId].id, crew, math.random(1, 99999), workspace:GetServerTimeNow())
	if not ok then
		warn("[TravelService] the run could not be written down:", problem)
		return players
	end
	for _, id in crew do
		task.spawn(pcall, Bank.enlist, id, runId)
	end
	local left = Flight.send(TravelService.RunPlace, players, runId)
	if #left == #players then
		pcall(Records.cancel, runId)
	end
	return left
end

-- Back into a run that is still going.
function TravelService.Rejoin(player: Player, runId: string): boolean
	return not TravelService.IsStub and #Flight.send(TravelService.RunPlace, { player }, runId) == 0
end

return TravelService
