--!strict
-- Looks after players whose last run is unfinished business: pays what a finished or crashed run still owes them,
-- or offers the way back into one that is still going.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Bank = require(ServerScriptService.Common.Bank)
local Ending = require(ServerScriptService.Common.Ending)
local Capsules = require(ReplicatedStorage.Common.Capsules)
local Records = require(ServerScriptService.Common.Records)
local TravelService = require(script.Parent.TravelService)

local ReturnService = {}
local waiting: { [Player]: string } = {} -- the run each player may return to
local servers: { [Player]: string? } = {} -- where that run is played
local busy: { [Player]: boolean } = {}
local AGAIN = 20 -- seconds between two looks at a run that somebody may go back to

ReturnService.Paid = nil :: ((Player) -> ())? -- money or goods arrived late

local function tell(player: Player, reason: string, words: string?)
	local state = ReplicatedStorage:WaitForChild("RoomState")
	;(state:WaitForChild("Notice") :: RemoteEvent):FireClient(player, reason, 0, words)
end

local function offer(player: Player, runId: string?, capsule: string?)
	waiting[player] = runId
	player:SetAttribute("RunWaiting", capsule) -- the client shows the question while this is set
end

-- What happened to this player's last run? Safe to call at any time and as often as you like.
function ReturnService.Check(player: Player)
	local ok, problem = pcall(function()
		local runId = Bank.read(player.UserId).run
		if not runId then
			local open = waiting[player] ~= nil
			offer(player)
			if open and ReturnService.Paid then
				ReturnService.Paid(player) -- the run ended while they thought about it and paid them itself
			end
			return
		end
		local verdict, record = Records.settle(runId, workspace:GetServerTimeNow())
		if verdict == "play" and record then
			local capsule = Capsules.get(record.run.capsule)
			servers[player] = record.server
			offer(player, runId, if capsule then capsule.name else "")
			return
		end
		offer(player)
		local owed, goods = Records.owed(record, player.UserId)
		if Ending.settle(player.UserId, runId, owed, goods, Ending.summary(record, owed, goods, player.UserId), true) then
			if owed > 0 then
				tell(player, "PaidLate", tostring(owed))
			end
			if ReturnService.Paid then
				ReturnService.Paid(player)
			end
		end
	end)
	if not ok then
		warn("[ReturnService] could not look up the last run:", problem)
	end
end

local function onRequest(player: Player, action: any)
	local runId = waiting[player]
	if busy[player] or not runId then
		return
	elseif action == "Stay" then
		return -- the card gets small. The seat stays theirs until the run ends, and it still pays them then.
	elseif action == "Rejoin" then
		busy[player] = true
		ReturnService.Check(player) -- the others may have left since the card came up, and an empty run is over
		if waiting[player] ~= runId then
			tell(player, "RunOver")
			busy[player] = nil
			return
		end
		offer(player)
		if not TravelService.Rejoin(player, runId, servers[player]) and player.Parent then
			tell(player, "TripFailed")
			ReturnService.Check(player) -- ask again, or pay if the run ended meanwhile
		end
		busy[player] = nil
	end
end

function ReturnService.Init()
	local request = Instance.new("RemoteEvent")
	request.Name, request.Parent = "ReturnRequest", ReplicatedStorage
	request.OnServerEvent:Connect(onRequest)
end

function ReturnService.Start()
	Players.PlayerRemoving:Connect(function(player)
		waiting[player], busy[player], servers[player] = nil, nil, nil
	end)
	Players.PlayerAdded:Connect(ReturnService.Check)
	for _, player in Players:GetPlayers() do
		task.spawn(ReturnService.Check, player)
	end
	task.spawn(function() -- a run can end while somebody still thinks about it
		while true do
			task.wait(AGAIN)
			for player in table.clone(waiting) do
				if not busy[player] then
					ReturnService.Check(player)
				end
			end
		end
	end)
end

return ReturnService
