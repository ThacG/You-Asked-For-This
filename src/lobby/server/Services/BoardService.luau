--!strict
-- Hands the leaderboards to the lobby. The whole server shares one copy that is read every three minutes. The ten best also stand in
-- attributes, for the boards that hang on a wall.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local Boards = require(ServerScriptService.Common.Boards)
local Perks = require(ServerScriptService.Common.Perks)

local BoardService = {}
local SPENT = 15 -- seconds between two times the money of one player is written
local EVERY, AGAIN = 180, 45 -- seconds between two looks, and after one that failed
local FRIENDS, WHO = 120, 600 -- how long a list among friends and the friends themselves are remembered

type Memory = { ids: { number }?, idsAt: number, lists: { [string]: { rows: { any }, at: number } }, busy: boolean, asked: { number } }
local memory: { [Player]: Memory } = {}

local function of(player: Player): Memory
	local mine = memory[player]
	if not mine then
		mine = { ids = nil, idsAt = -math.huge, lists = {}, busy = false, asked = {} }
		memory[player] = mine
	end
	return mine
end

local function mine(player: Player, board: string): number
	local view = Perks.view(player)
	return Boards.scores(view, view.cash)[board] or 0
end

-- Copies the rows, because everybody sees themselves marked.
local function answer(player: Player, board: string, rows: { Boards.Row }, at: number): any
	local list = {}
	for index, row in rows do
		local copy = table.clone(row) :: any
		copy.you = row.id == player.UserId
		list[index] = copy
	end
	if #list == 0 then
		return { ok = false, reason = "Empty", rows = {}, at = at, me = mine(player, board) }
	end
	return { ok = true, rows = list, at = at, me = mine(player, board) }
end

local function friends(player: Player, board: string): any
	local own = of(player)
	local now = os.clock()
	local known = own.lists[board]
	if known and now - known.at < FRIENDS then
		return answer(player, board, known.rows, workspace:GetServerTimeNow() - (now - known.at))
	elseif own.busy then
		return { ok = false, reason = "Busy" }
	end
	own.busy = true
	local ok, rows = pcall(function()
		if not own.ids or now - own.idsAt > WHO then
			own.ids, own.idsAt = (player :: any):GetFriendsWhoPlayedAsync(), now
		end
		return Boards.friends(board, player.UserId, mine(player, board), own.ids :: { number })
	end)
	own.busy = false
	if ok and rows then
		own.lists[board] = { rows = rows, at = os.clock() }
		return answer(player, board, rows, workspace:GetServerTimeNow())
	elseif known then
		return answer(player, board, known.rows, workspace:GetServerTimeNow() - (now - known.at))
	end
	return { ok = false, reason = "Failed" }
end

local function onRequest(player: Player, board: any, circle: any): any
	if type(board) ~= "string" or not Boards.Stores[board] or not player.Parent then
		return { ok = false, reason = "Failed" }
	end
	local list, now = of(player).asked, os.clock()
	while list[1] and now - list[1] > 5 do
		table.remove(list, 1)
	end
	if #list >= 10 then
		return { ok = false, reason = "Busy" }
	end
	table.insert(list, now)
	if circle == "Friends" then
		return friends(player, board)
	end
	local rows, at = Boards.global(board)
	return if rows and at then answer(player, board, rows, at) else { ok = false, reason = "Failed" }
end

local function hang(board: string)
	local short = {}
	for index, row in Boards.global(board) or {} do
		if index > 10 then
			break
		end
		short[index] = { r = row.rank, i = row.id, n = row.name, s = row.score, item = row.item }
	end
	Perks.office():SetAttribute("Board" .. board, HttpService:JSONEncode(short))
end

-- Money changes while somebody shops and sells, so it is looked at now and then and once more when they go.
type Wallet = { cash: number, at: number, posted: { [string]: number }, busy: boolean }
local wallets: { [Player]: Wallet } = {}

local function write(player: Player, wallet: Wallet, profile: { [string]: any }, cash: number)
	wallet.busy, wallet.at = true, os.clock()
	for slot, score in Boards.post(player.UserId, profile, cash, wallet.posted) do
		wallet.posted[slot] = score
		for _, board in Boards.Names do
			if (board == slot or Boards.Posted[board] == slot) and player.Parent and Boards.global(board) then
				hang(board)
			end
		end
	end
	if (wallet.posted.Money or 0) == cash then
		wallet.cash = cash
	end
	wallet.busy = false
end

local function count()
	for player, wallet in table.clone(wallets) do
		local cash = Perks.purse(player)
		if cash and cash ~= wallet.cash and not wallet.busy and os.clock() - wallet.at >= SPENT then
			task.spawn(write, player, wallet, Perks.view(player), cash)
		end
	end
end

function BoardService.Init()
	local remote = Instance.new("RemoteFunction")
	remote.Name, remote.Parent = "Boards", Perks.office()
	remote.OnServerInvoke = onRequest
	Perks.Loaded = function(player, profile, cash) -- catches up on whatever a run could not write
		if player.Parent then
			local wallet: Wallet = { cash = -1, at = 0, posted = table.clone(profile.posted), busy = false }
			wallets[player] = wallet
			write(player, wallet, profile, cash)
		end
	end
end

function BoardService.Start()
	Players.PlayerRemoving:Connect(function(player)
		memory[player] = nil
		local wallet, stats = wallets[player], player:FindFirstChild("leaderstats")
		local cash = stats and stats:FindFirstChild("Cash") :: IntValue?
		wallets[player] = nil
		if wallet and cash and cash.Value ~= wallet.cash then
			write(player, wallet, {}, cash.Value)
		end
	end)
	task.spawn(function()
		while true do
			task.wait(3)
			count()
		end
	end)
	local due: { [string]: number } = {}
	while true do
		for _, board in Boards.Names do
			if os.clock() >= (due[board] or 0) then
				local ok, good = pcall(Boards.refresh, board, workspace:GetServerTimeNow())
				due[board] = os.clock() + (if ok and good then EVERY else AGAIN)
				if ok and good then
					hang(board)
				end
			end
			task.wait(1)
		end
	end
end

return BoardService
