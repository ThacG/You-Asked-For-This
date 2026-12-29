--!strict
-- Flies players from a run back to the lobby. LobbyPlace is filled in once both places are published.
local ServerScriptService = game:GetService("ServerScriptService")

local Flight = require(ServerScriptService.Common.Flight)

local TravelService = {}

TravelService.LobbyPlace = 0
TravelService.IsStub = TravelService.LobbyPlace == 0

-- Returns false when there is nowhere to go.
function TravelService.ToLobby(players: { Player }): boolean
	if TravelService.IsStub then
		print(`[TravelService] STAND-IN: {#players} player(s) would fly back to the lobby now`)
		return false
	end
	Flight.send(TravelService.LobbyPlace, players)
	return true
end

return TravelService
