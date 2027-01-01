--!strict
-- The lobby's side of Common.Extras: lets them start, and tells them who comes and goes. Without them it does nothing.
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local Extras = require(ServerScriptService.Common.Extras)
local Notes = require(ServerScriptService.Common.Notes)

local ExtraService = {}
local STEP = 0.5 -- seconds

function ExtraService.Init()
	Notes.start()
end

function ExtraService.Start()
	if not Extras.has("Lobby") then
		return
	end
	Extras.call("Lobby", "Start")
	Players.PlayerAdded:Connect(function(player)
		Extras.call("Lobby", "Arrive", player)
	end)
	Players.PlayerRemoving:Connect(function(player)
		Extras.call("Lobby", "Depart", player)
	end)
	for _, player in Players:GetPlayers() do
		Extras.call("Lobby", "Arrive", player)
	end
	while true do
		Extras.call("Lobby", "Step", workspace:GetServerTimeNow())
		task.wait(STEP)
	end
end

return ExtraService
