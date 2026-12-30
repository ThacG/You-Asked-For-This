--!strict
-- The counter of the office shop. Every wish is checked here and saved before anybody hears "yes". The rules are in Shop, the saving is in
-- Profile, and Perks turns the result into what the game can see. Robux go through PassDesk and Roblox's own window.
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local PassDesk = require(ServerScriptService.Common.PassDesk)
local Perks = require(ServerScriptService.Common.Perks)
local Profile = require(ServerScriptService.Common.Profile)

local ShopService = {}
local busy: { [Player]: boolean } = {}
local asked: { [Player]: { number } } = {}

-- At most 10 wishes in 5 seconds.
local function allowed(player: Player): boolean
	local list, now = asked[player] or {}, os.clock()
	asked[player] = list
	while list[1] and now - list[1] > 5 do
		table.remove(list, 1)
	end
	if #list >= 10 then
		return false
	end
	table.insert(list, now)
	return true
end

local WISHES: { [string]: (Player, any, any) -> string? } = {
	Buy = function(player, id, have)
		local reason, profile, coins = Profile.buy(player.UserId, id, have, Perks.ticket())
		Perks.update(player, profile, coins)
		return reason
	end,
	Wear = function(player, slot, id)
		local reason, profile = Profile.equip(player.UserId, slot, id, PassDesk.owned(player))
		Perks.update(player, profile)
		return reason
	end,
	Bag = function(player, id, on)
		local reason, profile = Profile.bag(player.UserId, id, on)
		Perks.update(player, profile)
		return reason
	end,
	Pass = function(player, id)
		return PassDesk.prompt(player, id)
	end,
}

local function onRequest(player: Player, action: any, first: any, second: any): any
	local wish = if type(action) == "string" then WISHES[action] else nil
	if action == "Open" then
		return { ok = true, view = Perks.view(player) }
	elseif not wish then
		return { ok = false, reason = "NoSuchItem", view = Perks.view(player) }
	elseif busy[player] or not allowed(player) then
		return { ok = false, reason = "Busy", view = Perks.view(player) }
	end
	busy[player] = true
	local ok, reason = pcall(wish, player, first, second)
	busy[player] = nil
	if not player.Parent then
		asked[player] = nil
	end
	if not ok then
		warn("[ShopService]", action, "failed:", reason)
		reason = "Failed"
	end
	return { ok = reason == nil, reason = reason, view = Perks.view(player) }
end

function ShopService.Init()
	local remote = Instance.new("RemoteFunction")
	remote.Name, remote.Parent = "Shop", Perks.office()
	remote.OnServerInvoke = onRequest
end

function ShopService.Start()
	Players.PlayerRemoving:Connect(function(player)
		asked[player] = nil
	end)
	Perks.start("Lobby")
end

return ShopService
