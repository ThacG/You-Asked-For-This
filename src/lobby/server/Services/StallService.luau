--!strict
-- The buyer on the plaza. What somebody brought home from a run waits in their stash (see Bank) until they sell it here.
-- The client only says which numbers it wants to sell. The server knows what they are and what they are worth.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Bank = require(ServerScriptService.Common.Bank)
local ReturnService = require(script.Parent.ReturnService)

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

local function show(player: Player, account: Bank.Account)
	if player.Parent then
		local stats = player:FindFirstChild("leaderstats") or Instance.new("Folder")
		local cash = stats:FindFirstChild("Cash") or Instance.new("IntValue")
		stats.Name, cash.Name = "leaderstats", "Cash";
		(cash :: IntValue).Value = account.coins
		cash.Parent, stats.Parent = stats, player
		player:SetAttribute("Stash", #account.stash)
	end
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

local function open(player: Player)
	once(player, function()
		local account = Bank.read(player.UserId)
		show(player, account)
		remote:FireClient(player, "Open", account.stash, account.coins)
	end)
end

-- A short list of whole numbers, or nothing.
local function clean(list: any): { number }?
	if type(list) ~= "table" then
		return nil
	end
	local good = {}
	for i = 1, Bank.Shelf + 1 do
		local number = list[i]
		if number == nil then
			break
		elseif i > Bank.Shelf or type(number) ~= "number" or number ~= number or number % 1 ~= 0 then
			return nil
		end
		table.insert(good, number)
	end
	return if #good > 0 then good else nil
end

local function onRequest(player: Player, action: any, list: any)
	local numbers = if action == "Sell" then clean(list) else nil
	if numbers and near(player) then
		once(player, function()
			local earned, count, account = Bank.sell(player.UserId, numbers)
			show(player, account)
			remote:FireClient(player, "Sold", account.stash, account.coins, earned, count)
		end)
	end
end

-- Money and goods, freshly read. note: tell them what is waiting at the stand.
function StallService.Refresh(player: Player, note: boolean?)
	local ok, account = pcall(Bank.read, player.UserId)
	if ok and player.Parent then
		show(player, account)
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
