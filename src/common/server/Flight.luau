--!strict
-- Sends a group to another place in one teleport, then tries again for whoever is still here.
-- Nothing about the run travels with them: the other server finds the saved run by its own server ID.
local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")

local Flight = {}

Flight.Tries = 5
Flight.Patience = 15 -- seconds a player may take to leave after a teleport was accepted

-- The only line that talks to Roblox. Tests put a pretend version here.
function Flight.launch(placeId: number, players: { Player }, options: TeleportOptions)
	TeleportService:TeleportAsync(placeId, players, options)
end

-- With a server ID, everyone lands in the private server of that ID. Returns the players who never left.
function Flight.send(placeId: number, players: { Player }, serverId: string?): { Player }
	local refused: { [Player]: boolean } = {}
	local watch = TeleportService.TeleportInitFailed:Connect(function(player, result, message)
		refused[player] = true
		warn("[Flight] teleport refused:", result.Name, message)
	end)
	local left: { Player } = players
	for try = 1, Flight.Tries do
		local options = Instance.new("TeleportOptions")
		if serverId then
			options.ReservedServerId = serverId
		end
		table.clear(refused)
		local ok, problem = pcall(Flight.launch, placeId, left, options)
		if not ok then
			warn("[Flight] try", try, "failed:", problem)
		end
		local limit = os.clock() + (if ok then Flight.Patience else 0)
		repeat
			local waiting = false
			local here = {}
			for _, player in left do
				if player.Parent == Players then
					table.insert(here, player)
					waiting = waiting or not refused[player]
				end
			end
			left = here
			task.wait(0.2)
		until not waiting or os.clock() > limit
		if #left == 0 then
			break
		elseif try < Flight.Tries then
			task.wait(try)
		end
	end
	watch:Disconnect()
	return left
end

return Flight
