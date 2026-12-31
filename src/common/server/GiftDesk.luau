--!strict
-- Giving a game pass to somebody else, here or anywhere. Roblox sells a pass only to the player who presses the button, so a gift is a
-- developer product, and the receiver's profile remembers it. Profile has the single steps, this is their order:
--   before paying: who is it, do they have it, is it on sale, keep it for this giver, write down who it is for, open Roblox's window
--   after paying: receipt -> order (claim) -> the receiver takes it or has it already (receive) -> sent, or a credit for the giver (close)
-- After paying every step may stop and be repeated on any server. Roblox hears "granted" only when all of them are saved, and an open order
-- is picked up again every minute and whenever the giver arrives. So a paid gift reaches somebody once, or stays with the giver as a credit.
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local MessagingService = game:GetService("MessagingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserService = game:GetService("UserService")

local PassDesk = require(script.Parent.PassDesk)
local Passes = require(ReplicatedStorage.Common.Passes)
local Profile = require(script.Parent.Profile)
local Shop = require(ReplicatedStorage.Common.Shop)
local Vault = require(script.Parent.Vault)

local GiftDesk = {}

export type Person = { id: number, name: string, display: string, has: { [string]: boolean }? }
type Window = { pass: string, product: number, to: number, till: number }

local TOPIC = "Gifts"
local WINDOW = 180 -- seconds one gift of a giver keeps the next one waiting, if Roblox never says how it ended
local SALE = 50 -- seconds the answer to "is it on sale" is remembered
local STRANGER = "A colleague" -- when Roblox does not tell the name

GiftDesk.Tries = { 0, 5, 20, 60 } -- how long to wait before each try at a receipt. Roblox brings it again only when the giver comes back.
GiftDesk.Every = 60
GiftDesk.Reads = { 0, 5, 20 } -- the same for reading a profile after a message about a gift
GiftDesk.Again = 300 -- seconds until the profile of somebody who is here is read again, in case a message got lost

local windows: { [number]: Window } = {} -- by giver, while Roblox's window is open or its receipt is on the way
local due: { [number]: boolean } = {} -- givers with an order that could not be finished
local readAt: { [Player]: number } = {}
local sales: { [number]: { on: boolean, at: number } } = {}
local lobby = true
local changed: (Player, Shop.Profile) -> () = function() end
local news: (Player, string, any) -> () = function() end

-- Who is who, and what is there ----------------------------------------------------------------------------------------------------------

-- Names always come from Roblox, never from what somebody typed. Returns nobody and why.
local function who(userId: number): (Person?, string?)
	local player = Players:GetPlayerByUserId(userId)
	if player then
		return { id = userId, name = player.Name, display = player.DisplayName }, nil
	elseif userId < 1 then
		return nil, "GiftNobody"
	end
	local ok, list = pcall(UserService.GetUserInfosByUserIdsAsync, UserService, { userId })
	for _, info in if ok then list :: { any } else {} do
		if info.Id == userId then
			return { id = userId, name = info.Username, display = info.DisplayName }, nil
		end
	end
	return nil, if ok then "GiftNobody" else "GiftAsk"
end

local function display(userId: number?): string
	local person = if userId then who(userId) else nil
	return if person then person.display else STRANGER
end

-- Whether they have it from Roblox, or nil when Roblox does not answer. Somebody who is here is known better, also right after buying.
local function owns(userId: number, number: number): boolean?
	local player, pass = Players:GetPlayerByUserId(userId), Passes.byNumber(number)
	if player and pass and PassDesk.owned(player)[pass.id] then
		return true
	end
	local ok, answer = pcall(PassDesk.ask, userId, number)
	if ok and type(answer) == "boolean" then
		return answer
	end
	return if Vault.IsStandIn then false else nil -- test players in Studio have made-up numbers that Roblox does not know
end

-- Whether Roblox sells this gift right now, or nil when it does not answer.
local function onSale(product: number): boolean?
	local known = sales[product]
	if product == 0 then
		return false
	elseif known and os.clock() - known.at < SALE then
		return known.on
	end
	local ok, info = pcall(MarketplaceService.GetProductInfoAsync, MarketplaceService, product, Enum.InfoType.Product)
	if not ok or type(info) ~= "table" then
		return nil
	end
	sales[product] = { on = info.IsForSale == true, at = os.clock() }
	return sales[product].on
end

-- Everybody else in this server.
function GiftDesk.people(player: Player): { Person }
	local list = {}
	for _, mate in Players:GetPlayers() do
		if mate ~= player then
			local has, passes = {}, PassDesk.owned(mate)
			for _, pass in Passes.List do
				if passes[pass.id] then
					has[Passes.key(pass)] = true
				end
			end
			table.insert(list, { id = mate.UserId, name = mate.Name, display = mate.DisplayName, has = has })
		end
	end
	return list
end

-- text: a user ID, or a username with or without @. Returns why not, or nil and the person.
function GiftDesk.find(player: Player, text: any): (string?, Person?)
	local word = if type(text) == "string" and #text <= 40 then string.match(text, "^%s*(.-)%s*$") :: string else ""
	local id: number?
	if string.match(word, "^%d+$") then
		id = if #word <= 15 then tonumber(word) else nil
		if not id or id < 1 then
			return "GiftName", nil
		end
	else
		local name = string.gsub(word, "^@", "")
		if #name < 3 or #name > 20 or not string.match(name, "^[%w_]+$") then
			return "GiftName", nil
		end
		for _, mate in Players:GetPlayers() do
			if string.lower(mate.Name) == string.lower(name) then
				id = mate.UserId
			end
		end
		if not id then
			local ok, answer = pcall(Players.GetUserIdFromNameAsync, Players, name)
			if not ok then
				return if string.find(tostring(answer), "Unknown user", 1, true) then "GiftNobody" else "GiftAsk", nil
			end
			id = answer
		end
	end
	if id == player.UserId then
		return "GiftSelf", nil
	end
	local person, reason = who(id :: number)
	if not person then
		return reason, nil
	end
	local ok, profile = pcall(Profile.read, person.id)
	if not ok then
		return "GiftAsk", nil
	end
	local has = {}
	for _, pass in Passes.List do
		local key = Passes.key(pass)
		local answer: boolean? = profile.gifts[key] ~= nil
		if not answer and pass.number ~= 0 then
			answer = owns(person.id, pass.number)
		end
		if answer == nil then
			return "GiftAsk", nil
		elseif answer then
			has[key] = true
		end
	end
	person.has = has
	return nil, person
end

-- After paying ---------------------------------------------------------------------------------------------------------------------------

local function show(userId: number, profile: Shop.Profile, what: string?, value: any)
	local player = Players:GetPlayerByUserId(userId)
	if player then
		changed(player, profile)
		if what then
			news(player, what, value)
		end
	end
end

-- The card about a new gift. It waits for the lobby, the pass itself counts at once.
local function unwrap(player: Player)
	if lobby and player.Parent then
		local list, profile = Profile.unwrap(player.UserId, HttpService:GenerateGUID(false))
		changed(player, profile)
		for _, gift in list do
			news(player, "Gift", { pass = tonumber(gift.pass), from = display(gift.from) })
		end
	end
end

local function reach(userId: number, profile: Shop.Profile)
	local player = Players:GetPlayerByUserId(userId)
	if player then
		changed(player, profile)
		unwrap(player)
	else -- perhaps in another server. If this gets lost, they see it when they arrive somewhere.
		pcall(MessagingService.PublishAsync, MessagingService, TOPIC, userId)
	end
end

-- Finishes an open order. Returns false when it has to be tried again. May run twice at the same time, also on two servers.
local function deliver(giver: number, ticket: string, order: Shop.Order): boolean
	local to, number = order.to :: number, tonumber(order.pass) :: number
	local taken, theirs = Profile.receive(to, ticket, order.pass, giver, owns(to, number))
	if taken == nil then
		return false
	elseif taken then
		task.spawn(reach, to, theirs)
	end
	local new, mine = Profile.close(giver, ticket, taken)
	if new then
		task.spawn(function()
			if taken then
				show(giver, mine, "Gifted", { pass = number, to = display(to) })
			else
				show(giver, mine, "GiftKept", { pass = number })
			end
		end)
	end
	return true
end

-- One paid receipt from start to end. Returns true when everything is saved.
local function settle(giver: number, ticket: string, pass: Passes.Pass): boolean
	local order, new, mine = Profile.claim(giver, ticket, Passes.key(pass))
	local window = windows[giver]
	if new and window and window.pass == Passes.key(pass) then
		windows[giver] = nil
	end
	if order.state == "open" then
		return deliver(giver, ticket, order)
	elseif new then
		show(giver, mine, "GiftKept", { pass = pass.number })
	end
	return true
end

local function stubborn(giver: number, ticket: string, pass: Passes.Pass): boolean
	for _, seconds in GiftDesk.Tries do
		if seconds > 0 then
			task.wait(seconds)
		end
		local ok, done = pcall(settle, giver, ticket, pass)
		if ok and done then
			return true
		end
		warn("[GiftDesk] a paid gift could not be finished yet:", if ok then "Roblox did not say who has what" else done)
	end
	due[giver] = true
	return false
end

-- Roblox calls this for every paid developer product, perhaps twice, perhaps on two servers, perhaps much later.
function GiftDesk.receipt(info: { [string]: any }): Enum.ProductPurchaseDecision
	local pass = Passes.byGift(info.ProductId)
	if not pass then
		warn("[GiftDesk] a receipt for an unknown product:", info.ProductId)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local done = stubborn(info.PlayerId, tostring(info.PurchaseId), pass)
	return if done then Enum.ProductPurchaseDecision.PurchaseGranted else Enum.ProductPurchaseDecision.NotProcessedYet
end

-- Goes on with everything of this giver that is still open.
local function resume(giver: number, profile: Shop.Profile)
	due[giver] = nil
	for ticket, order in profile.orders do
		if order.state == "open" then
			local ok, done = pcall(deliver, giver, ticket, order)
			if not ok or not done then
				due[giver] = true
			end
		end
	end
end

-- Somebody has arrived and this is their profile.
function GiftDesk.greet(player: Player, profile: Shop.Profile)
	resume(player.UserId, profile)
	for _, gift in profile.gifts do
		if not gift.seen then
			unwrap(player)
			return
		end
	end
end

-- Another server says that somebody has got a gift, and they are here.
local function heard(player: Player)
	for _, seconds in GiftDesk.Reads do
		if seconds > 0 then
			task.wait(seconds)
		end
		if not player.Parent then
			return
		end
		local ok, profile = pcall(Profile.look, player.UserId)
		if ok then
			changed(player, profile)
			unwrap(player)
			return
		end
	end
end

-- Reads a profile again and only does something when it holds a gift that is not known here, or a card nobody has seen.
local function reread(player: Player)
	local ok, profile = pcall(Profile.read, player.UserId)
	if not ok or not player.Parent then
		return
	end
	local owned, unseen = PassDesk.owned(player), false
	for id in Shop.gifted(profile) do
		if not owned[id] then
			changed(player, profile)
			break
		end
	end
	for _, gift in profile.gifts do
		unseen = unseen or not gift.seen
	end
	if unseen then
		unwrap(player)
	end
end

-- Before paying --------------------------------------------------------------------------------------------------------------------------

-- Nothing was bought: the wish and the hold are not needed any more. If this gets lost, both run out by themselves.
local function cancel(giver: number, window: Window)
	pcall(Profile.unwish, giver, window.pass, window.to)
	pcall(Profile.release, window.to, window.pass, giver)
	if windows[giver] == window then
		windows[giver] = nil
	end
end

-- Roblox's window closed. A player's device can send this, so it never gives anything. Whoever pays after a made-up "no" gets a credit.
function GiftDesk.finished(giver: number, product: number, bought: boolean)
	local window = windows[giver]
	if window and window.product == product then
		window.till = os.clock() + WINDOW -- until the receipt is here, or everything is put away
		if not bought then
			cancel(giver, window)
		end
	end
end

-- Sends a credit if there is one, else opens Roblox's window. Returns why not, or nil.
function GiftDesk.give(player: Player, number: any, userId: any): string?
	local giver, pass = player.UserId, Passes.byNumber(number)
	if not pass then
		return "NoSuchItem"
	elseif type(userId) ~= "number" or userId % 1 ~= 0 or math.abs(userId) > 2 ^ 53 then -- also what is not a number at all, or endless
		return "GiftNobody"
	elseif userId == giver then
		return "GiftSelf"
	elseif windows[giver] and os.clock() < windows[giver].till then
		return "Busy"
	end
	local key = Passes.key(pass)
	local now = Profile.look(giver)
	for _, order in now.orders do
		if order.state == "open" and order.pass == key and order.to == userId then
			return "Busy" -- paid already and on its way to the same person
		end
	end
	local credit = (now.credits[key] or 0) > 0
	if not credit and not Vault.IsStandIn then
		local sale = onSale(pass.gift)
		if not sale then
			return if sale == nil then "GiftAsk" else "GiftShut"
		end
	end
	local person, problem = who(userId)
	if not person then
		return problem
	end
	local has = owns(userId, pass.number)
	if has ~= false then
		return if has then "GiftHas" else "GiftAsk"
	end
	local reason = Profile.hold(userId, key, giver)
	if reason then
		return reason
	end

	if credit then
		local ticket = "credit:" .. HttpService:GenerateGUID(false)
		local ok, good, mine = pcall(Profile.spend, giver, ticket, key, userId)
		if not ok then
			warn("[GiftDesk] a credit may or may not have been sent:", good)
			due[giver] = true -- if it was saved, it arrives by itself
			return "GiftMaybe"
		elseif not good then
			pcall(Profile.release, userId, key, giver)
			return "Changed"
		end
		show(giver, mine)
		local fine, done = pcall(deliver, giver, ticket, mine.orders[ticket])
		if not fine or not done then
			due[giver] = true -- it is on its way and cannot get lost
		end
		return nil
	end

	local window: Window = { pass = key, product = pass.gift, to = userId, till = os.clock() + WINDOW }
	windows[giver] = window
	local ok, failure = pcall(Profile.wish, giver, key, userId)
	if ok and failure then
		cancel(giver, window)
		return failure
	elseif ok and player.Parent then
		if Vault.IsStandIn then
			warn(`[GiftDesk] STAND-IN: the gift {pass.name} counts as paid, no Robux were spent`)
			task.spawn(stubborn, giver, "studio:" .. HttpService:GenerateGUID(false), pass)
			return nil
		end
		ok, failure = pcall(MarketplaceService.PromptProductPurchase, MarketplaceService, player, pass.gift)
		if ok then
			return nil
		end
	end
	if not ok then
		warn("[GiftDesk] the window could not be opened:", failure)
	end
	cancel(giver, window)
	return "Failed"
end

-- Once per server. onChange: a profile has changed. tell: news for a client.
function GiftDesk.start(place: string, onChange: (Player, Shop.Profile) -> (), tell: (Player, string, any) -> ())
	lobby, changed, news = place == "Lobby", onChange, tell
	MarketplaceService.ProcessReceipt = GiftDesk.receipt
	MarketplaceService.PromptProductPurchaseFinished:Connect(GiftDesk.finished)
	Players.PlayerRemoving:Connect(function(player)
		windows[player.UserId] = nil -- the wish stays, because they may have paid a moment ago
		readAt[player] = nil
	end)
	task.spawn(function()
		for try = 1, 5 do
			local ok = pcall(MessagingService.SubscribeAsync, MessagingService, TOPIC, function(message: any)
				local player = if type(message.Data) == "number" then Players:GetPlayerByUserId(message.Data) else nil
				if player then
					heard(player)
				end
			end)
			if ok then
				return
			end
			task.wait(try * 10)
		end
	end)
	task.spawn(function()
		while true do
			task.wait(GiftDesk.Every)
			for giver in table.clone(due) do
				local ok, profile = pcall(Profile.look, giver)
				if ok then
					show(giver, profile)
					resume(giver, profile)
				end
			end
			for _, player in Players:GetPlayers() do
				local last = readAt[player]
				if not last or os.clock() - last >= GiftDesk.Again then
					readAt[player] = os.clock()
					if last then -- the first time they have only just arrived
						task.spawn(reread, player)
					end
				end
			end
		end
	end)
end

return GiftDesk
