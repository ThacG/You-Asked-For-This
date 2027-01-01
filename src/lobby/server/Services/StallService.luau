--!strict
-- The buyer on the plaza. What somebody brought home from a run waits in their stash (see Bank) until they sell it here.
-- The client only says which numbers it wants to sell. The server knows what they are and what they are worth.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Bank = require(ServerScriptService.Common.Bank)
local Extras = require(ServerScriptService.Common.Extras)
local Perks = require(ServerScriptService.Common.Perks)
local CareerService = require(script.Parent.CareerService)
local Index = require(ReplicatedStorage.Common.Index)
local ReturnService = require(script.Parent.ReturnService)
local Watcher = require(ServerScriptService.Common.Watcher)

local StallService = {}
local REACH = 14 -- studs from the mat at which the prompt shows
local FAR = 24 -- a sale from further away than this is refused
local REST = 0.4 -- seconds between two requests

local remote: RemoteEvent
local mat: Attachment? = nil
local busy: { [Player]: boolean } = {}
local last: { [Player]: number } = {}

local function near(player: Player): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return mat ~= nil and root ~= nil and root:IsA("BasePart") and (root.Position - mat.WorldPosition).Magnitude <= FAR
end

-- Returns what they can spend. The coins of an account are everything they ever earned.
local function show(player: Player, account: Bank.Account): number
	if player.Parent then
		Perks.stash(player, account)
		Perks.update(player, nil, account.coins)
		Perks.tell(player)
	end
	return Perks.view(player).cash
end

-- Reading and selling wait for the data store, so there is one at a time for every player.
local function once(player: Player, action: () -> ())
	if busy[player] or os.clock() - (last[player] or 0) < REST then
		return
	end
	busy[player], last[player] = true, os.clock()
	local ok, problem = pcall(action)
	busy[player] = nil
	if not ok then
		warn("[StallService]", problem)
		if player.Parent then
			remote:FireClient(player, "Failed")
		end
	end
	if not player.Parent then
		last[player] = nil
	end
end

-- The things that came last, in their old order. The whole stash comes page by page, see CareerService.
local NEWEST = 60
local function newest(account: Bank.Account): { Bank.Kept }
	return table.move(account.stash, math.max(1, #account.stash - NEWEST + 1), #account.stash, 1, {})
end

local function open(player: Player)
	once(player, function()
		local account = Bank.read(player.UserId)
		remote:FireClient(player, "Open", newest(account), show(player, account), nil, nil, #account.stash)
	end)
end

local function onRequest(player: Player, action: any, list: any)
	local numbers = if action == "Sell" then CareerService.Numbers(list) else nil
	if numbers and near(player) then
		once(player, function()
			local factor = (player:GetAttribute("PerkHaggle") or 1) * (1 + Index.bonus(Perks.book(player)).sell) -- good manners, and full pages of the index
			local earned, count, account, sold = Bank.sell(player.UserId, numbers, factor)
			remote:FireClient(player, "Sold", newest(account), show(player, account), earned, count, #account.stash)
			if count > 0 then
				Extras.call("Lobby", "Sold", player, sold)
				Watcher.join(player, "FirstSale")
				Watcher.money(player, earned, Perks.view(player).cash, "Shop", "Buyer")
			end
		end)
	end
end

-- Money and goods, freshly read. note: tell them what is waiting at the stand.
function StallService.Refresh(player: Player, note: boolean?)
	local account = Perks.refresh(player)
	if account and player.Parent then
		Perks.stash(player, account)
		if note and #account.stash > 0 then
			(ReplicatedStorage:WaitForChild("RoomState"):WaitForChild("Notice") :: RemoteEvent):FireClient(player, "Goods", 0, tostring(#account.stash))
		end
	end
end

local function setUp(stand: Instance)
	if mat or not stand:IsA("Model") then
		return
	end
	local at = Instance.new("Attachment")
	at.Name, at.Parent = "BuyerMat", workspace.Terrain
	at.WorldPosition = (stand:GetPivot() * CFrame.new(Vector3.new(0, 4.5, 11) * stand:GetScale())).Position
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText, prompt.ObjectText = "Sell", "The buyer"
	prompt.MaxActivationDistance, prompt.RequiresLineOfSight, prompt.HoldDuration = REACH, false, 0
	prompt.KeyboardKeyCode, prompt.GamepadKeyCode = Enum.KeyCode.E, Enum.KeyCode.ButtonX
	prompt.Triggered:Connect(open)
	prompt.Parent = at
	mat = at
end

function StallService.Init()
	remote = Instance.new("RemoteEvent")
	remote.Name, remote.Parent = "Stall", ReplicatedStorage
	remote.OnServerEvent:Connect(onRequest)
end

function StallService.Start()
	CollectionService:GetInstanceAddedSignal("BuyerStand"):Connect(setUp)
	for _, stand in CollectionService:GetTagged("BuyerStand") do
		setUp(stand)
	end
	ReturnService.Paid = function(player: Player)
		StallService.Refresh(player, true)
	end
	Players.PlayerRemoving:Connect(function(player)
		last[player] = nil
	end)
	local function welcome(player: Player)
		StallService.Refresh(player, true)
	end
	Players.PlayerAdded:Connect(welcome)
	for _, player in Players:GetPlayers() do
		task.spawn(welcome, player)
	end
end

return StallService
