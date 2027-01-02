--!strict
-- The counter of the office shop. Every wish is checked here and saved before anybody hears "yes". The rules are in Shop, the saving is in
-- Profile, and Perks turns the result into what the game can see. Robux go through PassDesk, GiftDesk
-- and Roblox's own window.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GiftDesk = require(ServerScriptService.Common.GiftDesk)
local Index = require(ReplicatedStorage.Common.Index)
local PassDesk = require(ServerScriptService.Common.PassDesk)
local Perks = require(ServerScriptService.Common.Perks)
local Profile = require(ServerScriptService.Common.Profile)
local Watcher = require(ServerScriptService.Common.Watcher)

local ShopService = {}
local busy: { [Player]: boolean } = {}
local asked: { [Player]: { [string]: { number } } } = {}

local LIMITS: { [string]: { number } } = { All = { 10, 5 }, GiftFind = { 6, 60 }, Gift = { 10, 60 } } -- how many wishes in how many seconds

local function allowed(player: Player, what: string): boolean
	local limit, lists = LIMITS[what], asked[player] or {}
	if not limit then
		return true
	end
	asked[player] = lists
	local list, now = lists[what] or {}, os.clock()
	lists[what] = list
	while list[1] and now - list[1] > limit[2] do
		table.remove(list, 1)
	end
	if #list >= limit[1] then
		return false
	end
	table.insert(list, now)
	return true
end

-- Each returns why not, or nil, and what else belongs in the answer.
local WISHES: { [string]: (Player, any, any) -> (string?, { [string]: any }?) } = {
	Buy = function(player, id, have)
		local before = Perks.profile(player).spent
		local reason, profile, coins = Profile.buy(player.UserId, id, have, Perks.ticket())
		Perks.update(player, profile, coins)
		if not reason then
			Watcher.money(player, -(profile.spent - before), Perks.view(player).cash, "Shop", if type(id) == "string" then id else "Other")
			if Index.gear(id) then -- its card in the index opened, and that may have brought a level
				Perks.tell(player)
			end
		end
		return reason
	end,
	Wear = function(player, slot, id)
		local reason, profile = Profile.equip(player.UserId, slot, id, PassDesk.owned(player))
		Perks.update(player, profile)
		return reason
	end,
	Item = function(player, slot, id)
		local reason, profile = Profile.item(player.UserId, slot, id)
		Perks.update(player, profile)
		return reason
	end,
	Skill = function(player, slot, id)
		local reason, profile = Profile.skill(player.UserId, slot, id)
		Perks.update(player, profile)
		return reason
	end,
	Pass = function(player, id)
		Perks.update(player, Profile.look(player.UserId)) -- a gift may have come without a word. No answer, no window.
		return PassDesk.prompt(player, id)
	end,
	GiftList = function(player)
		return nil, { people = GiftDesk.people(player) }
	end,
	GiftFind = function(player, text)
		local reason, person = GiftDesk.find(player, text)
		return reason, { person = person }
	end,
	Gift = function(player, number, userId)
		return GiftDesk.give(player, number, userId)
	end,
}

local function onRequest(player: Player, action: any, first: any, second: any): any
	local wish = if type(action) == "string" then WISHES[action] else nil
	if action == "Open" then
		return { ok = true, view = Perks.view(player) }
	elseif not wish then
		return { ok = false, reason = "NoSuchItem", view = Perks.view(player) }
	elseif busy[player] or not allowed(player, "All") or not allowed(player, action) then
		return { ok = false, reason = "Busy", view = Perks.view(player) }
	end
	busy[player] = true
	local ok, reason, more = pcall(wish, player, first, second)
	busy[player] = nil
	if not player.Parent then
		asked[player] = nil
	end
	if not ok then
		warn("[ShopService]", action, "failed:", reason)
		reason, more = "Failed", nil
	end
	local answer: { [string]: any } = { ok = reason == nil, reason = reason, view = Perks.view(player) }
	for key, value in more or {} do
		answer[key] = value
	end
	return answer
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
