--!strict
-- Flies players from a run back to the lobby. The lobby is whichever place of ours they came from.
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local Atlas = require(ServerScriptService.Common.Atlas)
local Flight = require(ServerScriptService.Common.Flight)
local Perks = require(ServerScriptService.Common.Perks)

local TravelService = {}

TravelService.LobbyPlace = 0
TravelService.IsStub = true -- until somebody arrives from a lobby

function TravelService.Start()
	local function met(player: Player)
		local from = player:GetJoinData()
		if TravelService.IsStub and from.SourceGameId == game.GameId and (from.SourcePlaceId or 0) ~= 0 and from.SourcePlaceId ~= game.PlaceId and from.SourcePlaceId ~= Atlas.find(Atlas.Tutorial) then
			TravelService.LobbyPlace, TravelService.IsStub = from.SourcePlaceId :: number, false
		end
	end
	Players.PlayerAdded:Connect(met)
	for _, player in Players:GetPlayers() do
		task.spawn(met, player)
	end
end

-- Returns false when there is nowhere to go.
function TravelService.ToLobby(players: { Player }): boolean
	if TravelService.IsStub then
		local id = Atlas.lobby()
		if id then
			TravelService.LobbyPlace, TravelService.IsStub = id, false
		end
	end
	if TravelService.IsStub then
		print(`[TravelService] STAND-IN: {#players} player(s) would fly back to the lobby now`)
		return false
	end
	Perks.flush(players) -- a setting changed just now must be there in the lobby
	Flight.send(TravelService.LobbyPlace, players)
	return true
end

return TravelService
