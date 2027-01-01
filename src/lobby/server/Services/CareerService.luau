--!strict
-- Answers everything the screens want to know about the way up: levels, the index, the stash, profiles and the contract of the day. It
-- only gives out what the asking player may see, and checks whatever it is asked to change. Rules: Levels, Index and Daily. Saving:
-- Profile and Bank. The answers are described in docs/plans/PROGRESSION.md.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Bank = require(ServerScriptService.Common.Bank)
local Boards = require(ServerScriptService.Common.Boards)
local Career = require(ServerScriptService.Common.Career)
local Daily = require(ReplicatedStorage.Common.Daily)
local Extras = require(ServerScriptService.Common.Extras)
local Index = require(ReplicatedStorage.Common.Index)
local PassDesk = require(ServerScriptService.Common.PassDesk)
local Perks = require(ServerScriptService.Common.Perks)
local Profile = require(ServerScriptService.Common.Profile)
local Rows = require(ReplicatedStorage.Common.Rows)
local Strange = require(script.Parent.Parent.Strange)
local TimeCard = require(ReplicatedStorage.Common.TimeCard)
local Watcher = require(ServerScriptService.Common.Watcher)

local CareerService = {}

local FRESH = 120 -- seconds the profile of somebody who is not here is remembered
type Memory = { asked: { [string]: { number } }, busy: boolean, account: Bank.Account? } -- account: the stash while it is read page by page
local memory: { [Player]: Memory } = {}
local away: { [number]: { view: any, at: number } } = {}

local LIMITS = { All = { 12, 5 }, Change = { 8, 4 }, Stash = { 90, 30 }, Away = { 8, 60 } } :: { [string]: { number } } -- how many in how many seconds
local GROUP = { Punch = "Change", Parcel = "Change", Lock = "Change", Show = "Change", Seen = "Change", Stash = "Stash" } :: { [string]: string }

local function of(player: Player): Memory
	local mine = memory[player]
	if not mine then
		mine = { asked = {}, busy = false, account = nil }
		memory[player] = mine
	end
	return mine
end

local function allowed(player: Player, what: string): boolean
	local asked, limit, now = of(player).asked, LIMITS[what], os.clock()
	local list = asked[what] or {}
	asked[what] = list
	while list[1] and now - list[1] > limit[2] do
		table.remove(list, 1)
	end
	if #list >= limit[1] then
		return false
	end
	table.insert(list, now)
	return true
end

local function isWhole(value: any): boolean
	return type(value) == "number" and value == value and value % 1 == 0 and math.abs(value) < 2 ^ 53
end

-- A list of numbers from outside, or nil. Also used by the buyer, see StallService.
function CareerService.Numbers(list: any): { number }?
	if type(list) ~= "table" or #list == 0 or #list > Bank.Batch then
		return nil
	end
	local good = {}
	for index = 1, #list do
		if not isWhole(list[index]) then
			return nil
		end
		good[index] = list[index]
	end
	return good
end

local function onBoard(userId: number): string?
	for _, board in Boards.Names do
		for _, row in Boards.global(board) or {} do
			if row.id == userId then
				return row.name
			end
		end
	end
	return nil
end

local function friends(player: Player, userId: number): boolean
	local ok, yes = pcall(function()
		return player:IsFriendsWithAsync(userId)
	end)
	return ok and yes
end

local function take(player: Player, what: number?): (string?, { [string]: any }?)
	local reward, why, instead = Perks.take(player, what)
	if not reward then
		return why or "Failed", { clock = Perks.clock(player) }
	end
	Perks.tell(player)
	return nil, { reward = reward, instead = if instead > 0 then instead else nil, clock = Perks.clock(player) }
end

-- Each returns why not, or nil, and what belongs in the answer. All of them may yield.
local ACTIONS: { [string]: (Player, any, any) -> (string?, { [string]: any }?) } = {
	Mine = function(player)
		return nil, { career = Perks.career(player) }
	end,
	Clock = function(player)
		return nil, Perks.clock(player)
	end,
	Punch = function(player)
		return take(player, nil)
	end,
	Parcel = function(player, number)
		if not isWhole(number) or not TimeCard.Parcels[number] then
			return "Failed"
		end
		return take(player, number)
	end,
	Seen = function(player, rev)
		if not isWhole(rev) then
			return "Failed"
		end
		Perks.update(player, Profile.seen(player.UserId, rev))
		return nil, { career = Perks.career(player) }
	end,
	Page = function(player, id)
		if Index.page(id) and not Index.known(Perks.book(player), Perks.profile(player).stats.places, id) then
			return "NoPage" -- a place they have not been to
		end
		local page = Index.view(Perks.book(player), id)
		if not page and type(id) == "string" and #id <= 20 then -- a loose leaf: its rows come along, only those this player has
			page = if id == Index.Strange.id then Strange.page(Perks.book(player)) else Extras.call("Lobby", "Page", player, id)
		end
		return if page then nil else "NoPage", { page = page }
	end,
	Leaves = function(player) -- which loose leaves are in their binder, see Extras
		local leaves = table.clone(Extras.call("Lobby", "Leaves", player) or {})
		local strange = Strange.leaf(Perks.book(player))
		if strange then
			table.insert(leaves, 1, strange)
		end
		return nil, { leaves = leaves }
	end,
	Stash = function(player, from)
		local mine = of(player)
		if from ~= nil and not isWhole(from) then
			return "Failed"
		end
		local account = if from and mine.account then mine.account else Bank.read(player.UserId) -- all pages of one look belong together
		local items, next = Bank.page(account, from)
		mine.account = if next then account else nil
		local value = 0
		for _, thing in if from then {} else account.stash do
			value += thing.v
		end
		return nil, { items = items, next = next, total = #account.stash, value = if from then nil else value }
	end,
	Lock = function(player, list, on)
		local numbers = CareerService.Numbers(list)
		if not numbers or type(on) ~= "boolean" then
			return "Failed"
		end
		of(player).account = nil
		Bank.lock(player.UserId, numbers, on)
		return nil
	end,
	Show = function(player, number, stand)
		local stands = Perks.career(player).stands
		if not isWhole(number) then
			return "Failed"
		elseif stand ~= false and (not isWhole(stand) or stand < 1 or stand > stands) then
			return "NoStand"
		end
		of(player).account = nil
		local why, account = Bank.show(player.UserId, number, if stand then stand else nil)
		Perks.stash(player, account)
		return why
	end,
	Profile = function(player, userId)
		if not isWhole(userId) then
			return "Gone"
		end
		local other = Players:GetPlayerByUserId(userId)
		if other then
			local profile = Perks.profile(other)
			if not other:GetAttribute("ProfileReady") then
				return "Busy"
			elseif other ~= player and not Career.may(profile, function()
				return friends(player, userId)
			end) then
				return "Private"
			end
			local shown = Bank.shown(Bank.read(userId), Career.view(profile).stands)
			return nil, { profile = Career.public(userId, other.DisplayName, profile, Perks.coins(other), shown, PassDesk.owned(other)) }
		end
		local known, name = away[userId], onBoard(userId)
		if not name then
			return "Gone"
		elseif not known or os.clock() - known.at > FRESH then
			if not allowed(player, "Away") then
				return "Busy"
			end
			local profile, account = Profile.read(userId), Bank.read(userId)
			known = { at = os.clock(), view = { profile = profile, public = Career.public(userId, name, profile, account.coins, Bank.shown(account, Career.view(profile).stands), {}) } }
			away[userId] = known
			for _, thing in known.view.public.shown do
				Rows.show({ thing.k })
			end
		end
		if not Career.may(known.view.profile, function()
			return friends(player, userId)
		end) then
			return "Private"
		end
		return nil, { profile = known.view.public }
	end,
	Daily = function(player)
		local now = Boards.time()
		local day, state = Daily.day(now), Daily.clean(Perks.profile(player).daily)
		local today = state.bestDay == day
		return nil, {
			day = day, left = Daily.left(now), sheet = Daily.sheet(day), streak = Daily.standing(state, day),
			next = Daily.reward(Daily.streak(state, if state.day >= day then day + 1 else day)), done = state.day >= day, best = if today then state.best else 0, tries = if today then state.tries else 0,
		}
	end,
}

local function onRequest(player: Player, action: any, first: any, second: any): any
	local act = if type(action) == "string" then ACTIONS[action] else nil
	if not act or not player.Parent then
		return { ok = false, reason = "Failed" }
	end
	local mine = of(player)
	local group = GROUP[action] or "All"
	local alone = group ~= "All" -- whatever reads or changes the store, one after the other
	if (alone and mine.busy) or not allowed(player, group) then
		return { ok = false, reason = "Busy" }
	end
	if action ~= "Mine" and action ~= "Clock" and action ~= "Daily" then -- a screen may ask for these by itself
		Perks.press(player)
	end
	mine.busy = mine.busy or alone
	local ok, reason, more = pcall(act, player, first, second)
	if alone then
		mine.busy = false
	end
	if not player.Parent then
		memory[player] = nil
	end
	if not ok then
		warn("[CareerService]", action, "failed:", reason)
		return { ok = false, reason = "Failed" }
	end
	local answer: { [string]: any } = { ok = reason == nil, reason = reason }
	for key, value in more or {} do
		answer[key] = value
	end
	return answer
end

function CareerService.Init()
	local remote = Instance.new("RemoteFunction")
	remote.Name, remote.Parent = "Career", Perks.office()
	remote.OnServerInvoke = onRequest
end

function CareerService.Start()
	Players.PlayerRemoving:Connect(function(player)
		memory[player] = nil
	end)
	Players.PlayerAdded:Connect(function(player)
		Watcher.join(player, "Joined")
	end)
	for _, player in Players:GetPlayers() do
		Watcher.join(player, "Joined")
	end
	while true do -- nobody who left the boards long ago has to stay in memory
		task.wait(FRESH)
		for id, known in table.clone(away) do
			if os.clock() - known.at > FRESH then
				away[id] = nil
			end
		end
	end
end

return CareerService
