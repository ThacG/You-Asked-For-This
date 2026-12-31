--!strict
-- Keeps the profile the server sent, opens the shop, hangs up the tags at the top of the lobby and passes on every press. The server sells.
local CollectionService = game:GetService("CollectionService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Passes = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Passes"))
local OfficeText = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("OfficeText"))
local Client = script.Parent.Parent
local GiftPage = require(Client:WaitForChild("GiftPage"))
local HudView = require(Client:WaitForChild("HudView"))
local Kit = require(Client:WaitForChild("Kit"))
local ShopView = require(Client:WaitForChild("ShopView"))
local Ui = require(Client:WaitForChild("Ui"))

local ShopController = {}
local me = Players.LocalPlayer

-- The price Roblox gives this player, asked once. 0 is a pass that is not for sale yet.
local function askPrices(view: ShopView.View)
	local list = {}
	for _, pass in Passes.List do
		if pass.number ~= 0 then
			local ok, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, pass.number, Enum.InfoType.GamePass)
			if ok and type(info) == "table" then
				list[pass.id] = if info.IsForSale == false then 0 else info.PriceInRobux
			end
		end
	end
	if next(list) then
		view.prices(list)
	end
end

-- Whether gifts can be bought right now, and for how much. Asked again when the passes are opened, so they appear without a new release.
local askedAt = -math.huge
local function askGifts(view: ShopView.View)
	if os.clock() - askedAt < 20 then
		return
	end
	askedAt = os.clock()
	for _, pass in Passes.List do
		task.spawn(function()
			local number = (pass :: any).gift or 0
			local ok, info = false, nil :: any
			if number ~= 0 then
				ok, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, number, Enum.InfoType.Product)
			end
			if ok and type(info) == "table" and info.IsForSale == true and type(info.PriceInRobux) == "number" then
				view.giftPrice(pass.id, info.PriceInRobux)
			elseif RunService:IsStudio() then
				view.giftPrice(pass.id, pass.robux) -- in Studio a purchase is only pretended
			elseif ok or number == 0 then
				view.giftPrice(pass.id, 0)
			end
		end)
	end
end

-- The cards about gifts, one after the other. They wait while an invitation, a letter or a film is on the screen. A gift stays until OK is
-- pressed, news about an own gift goes by itself.
local function startCards(): (kind: string, pass: string, name: any) -> ()
	local list: { { card: GiftPage.Card, stays: boolean } } = {}
	local view: GiftPage.CardView
	local shown, ends = false, 0
	local function done()
		if shown then
			shown = false
			table.remove(list, 1)
			view.hide()
		end
	end
	view = GiftPage.card(Kit.gui("GiftUI", 13), done)
	local function up(gui: string, name: string): boolean
		local screen = me.PlayerGui:FindFirstChild(gui)
		local card = screen and screen:FindFirstChild(name)
		return card ~= nil and (card :: Frame).Visible
	end
	local function blocked(): boolean
		return me:GetAttribute("PartyForm") == true or me:GetAttribute("InCinematic") == true or me.PlayerGui:FindFirstChild("Loading") ~= nil
			or up("ReturnUI", "Card") or up("InviteUI", "Invitation")
	end
	local function around()
		view.menu(me:GetAttribute("OfficeScreen") ~= nil)
		view.beside(me:GetAttribute("TagsWide") or 320)
	end
	me:GetAttributeChangedSignal("OfficeScreen"):Connect(around)
	me:GetAttributeChangedSignal("TagsWide"):Connect(around)
	around()
	Ui.freeMouse("GiftPointer", function()
		return shown
	end)
	local running = false
	return function(kind, pass, name)
		table.insert(list, { card = GiftPage.words(kind, pass, name), stays = kind == "Gift" })
		if running then
			return
		end
		running = true
		task.spawn(function()
			while list[1] do
				if blocked() then
					shown = false
					view.hide()
				elseif not shown then
					shown, ends = true, os.clock() + 7
					view.show(list[1].card)
				elseif not list[1].stays and os.clock() > ends then
					done()
				end
				task.wait(0.2)
			end
			running = false
		end)
	end
end

function ShopController.Start()
	local hud = HudView.new(Kit.gui("TagsUI", 3), Kit.open :: any)
	local function tags()
		local open = me:GetAttribute("OfficeScreen")
		hud.show(open == nil and not me:GetAttribute("PartyForm"))
		me:SetAttribute("TagsWide", hud.wide())
	end
	me:GetAttributeChangedSignal("PartyForm"):Connect(tags)
	me:GetAttributeChangedSignal("OfficeScreen"):Connect(function()
		ProximityPromptService.Enabled = me:GetAttribute("OfficeScreen") == nil -- nothing to press behind a screen
		tags()
	end)
	tags()
	task.spawn(function()
		local cash = me:WaitForChild("leaderstats"):WaitForChild("Cash") :: IntValue
		local function count()
			hud.money(cash.Value)
			tags()
		end
		cash.Changed:Connect(count)
		count()
	end)

	local office = ReplicatedStorage:WaitForChild("Office")
	local remote = office:WaitForChild("Shop") :: RemoteFunction
	local view: ShopView.View
	local busy, known = false, false
	local credits: { [string]: number } = {}
	local function take(answer: any)
		if type(answer) == "table" and type(answer.view) == "table" then
			known = true
			credits = if type(answer.view.credits) == "table" then answer.view.credits else {}
			view.draw(answer.view)
		end
	end
	local function why(answer: any): string
		return OfficeText.Reasons[if type(answer) == "table" then answer.reason else "Failed"] or OfficeText.Reasons.Failed
	end
	-- For the gift page: waits for its turn, then for the answer. nil when the server did not answer.
	local function call(...: any): any
		while busy do
			task.wait()
		end
		busy = true
		view.busy(true)
		local args = table.pack(...)
		local ok, answer = pcall(function()
			return remote:InvokeServer(table.unpack(args, 1, args.n))
		end)
		busy = false
		view.busy(false)
		take(if ok then answer else nil)
		return if ok and type(answer) == "table" then answer else nil
	end
	-- One request at a time. good: what is said when it worked.
	local function ask(good: string?, ...: any)
		if busy then
			return
		end
		busy = true
		view.busy(true)
		local args = table.pack(...)
		task.spawn(function()
			local ok, answer = pcall(function()
				return remote:InvokeServer(table.unpack(args, 1, args.n))
			end)
			busy = false
			view.busy(false)
			take(if ok then answer else nil)
			if ok and type(answer) == "table" and answer.ok then
				if good then
					view.say(good, true)
				end
			else
				local reason = if ok and type(answer) == "table" then answer.reason else "Failed"
				view.say(OfficeText.Reasons[reason] or OfficeText.Reasons.Failed, false)
			end
		end)
	end
	type Giving = { pass: Passes.Pass, to: GiftPage.Person }
	local giving: Giving?, late: Giving? = nil, nil -- what is being sent, and what is paid for and not there yet
	local function stage(mine: Giving, now: GiftPage.Stage?) -- only while the page still shows this gift
		if view.gift.pass() == mine.pass.id and view.gift.now() ~= nil then
			view.gift.stage(now)
		end
	end
	local function stop(mine: Giving, now: GiftPage.Stage?)
		if giving == mine then
			giving = nil
			stage(mine, now)
		end
	end
	local function listPeople(id: string)
		task.spawn(function()
			local answer = call("GiftList")
			if view.gift.pass() == id then
				local good = answer and answer.ok and type(answer.people) == "table"
				view.gift.people(if good then answer.people else nil, if good then nil else why(answer))
			end
		end)
	end
	local tell = startCards()
	view = ShopView.new(Kit.gui("ShopUI", 12), {
		buy = function(id, have)
			ask("Yours! No refunds, no receipts.", "Buy", id, have)
		end,
		wear = function(slot, id)
			ask(nil, "Wear", slot, id)
		end,
		bag = function(id, on)
			ask(nil, "Bag", id, on)
		end,
		pass = function(id)
			ask(nil, "Pass", id)
		end,
		close = function()
			Kit.open(nil)
		end,
		passes = function()
			askGifts(view)
		end,
		people = function(id)
			view.gift.people(nil, nil)
			listPeople(id)
		end,
		find = function(text)
			local id = view.gift.pass()
			view.gift.finding()
			task.spawn(function()
				local answer = call("GiftFind", text)
				if id and view.gift.pass() == id then
					local good = answer and answer.ok and type(answer.person) == "table"
					view.gift.found(if good then answer.person else nil, if good then nil else why(answer))
				end
			end)
		end,
		give = function(id, person)
			local pass = Passes.get(id)
			if not pass or giving then
				view.say(OfficeText.Reasons.Busy, false) -- another gift is still on its way through the register
				return
			end
			local mine = { pass = pass, to = person }
			giving = mine
			view.gift.stage("sending")
			task.spawn(function()
				local before = GiftPage.count(credits, id)
				local answer = call("Gift", pass.number, person.id)
				if giving ~= mine then
					return -- the news was faster
				elseif not answer or not answer.ok then
					stop(mine, nil)
					if answer and answer.reason == "GiftHas" then
						view.gift.has(person.id, id)
					end
					view.say(why(answer), false)
				elseif GiftPage.count(credits, id) < before then
					stop(mine, "way") -- the news that it has arrived is usually faster than this answer
					late = mine
				else
					stage(mine, "window")
					task.delay(120, stop, mine, nil) -- in case Roblox never says that its window closed
				end
			end)
		end,
	})
	-- Roblox's own window closed. This only changes the words, the server looks for itself.
	MarketplaceService.PromptProductPurchaseFinished:Connect(function(user, product, bought)
		local mine = giving
		if mine and user == me.UserId and (mine.pass :: any).gift == product then
			if bought then
				stop(mine, "way")
				late = mine
			else
				stop(mine, nil)
			end
		end
	end)
	local refresh = false
	local function crowd() -- somebody came or left while the list is open
		if view.gift.pass() and not refresh then
			refresh = true
			task.delay(1.5, function()
				refresh = false
				local id = view.gift.pass()
				if id then
					listPeople(id)
				end
			end)
		end
	end
	Players.PlayerAdded:Connect(crowd)
	Players.PlayerRemoving:Connect(crowd)
	Kit.follow("Shop", function(on)
		view.show(on)
		if on and not known then
			ask(nil, "Open")
		end
		if on then
			askGifts(view)
		end
	end)
	Ui.freeMouse("ShopPointer", function()
		return view.panel.Visible
	end);
	(office:WaitForChild("News") :: RemoteEvent).OnClientEvent:Connect(function(what: string, value: any)
		if what == "View" and type(value) == "table" then
			take({ view = value })
		elseif what == "Pass" then
			local pass = Passes.get(value)
			if pass then
				Kit.open("Shop")
				view.pick("Passes", pass.id)
				view.say("Thank you! The whole office heard it.", true)
			end
		elseif (what == "Gift" or what == "Gifted" or what == "GiftKept") and type(value) == "table" then
			local pass = Passes.byNumber(value.pass) or Passes.get(value.pass)
			if not pass then
				return
			end
			local mine: Giving? = nil
			for _, one in { giving or false, late or false } :: { any } do
				if what ~= "Gift" and not mine and one and one.pass == pass and (what == "GiftKept" or one.to.display == value.to) then
					mine = one
				end
			end
			-- Is the page still open that this gift was sent from? Then it says so itself, otherwise a card does.
			local here = mine ~= nil and view.panel.Visible and view.gift.pass() == pass.id and view.gift.now() ~= nil
			giving, late = if giving == mine then nil else giving, if late == mine then nil else late
			if here and mine then
				view.gift.has(mine.to.id, pass.id)
				view.gift.stage(if what == "Gifted" then "sent" else nil)
				if what == "GiftKept" then
					view.say(OfficeText.Gift.Kept, true)
				end
			else
				tell(what, pass.id, value.from or value.to)
			end
		end
	end)
	task.spawn(askPrices, view)

	-- The shop window on the plaza opens it as well.
	local function window(part: Instance)
		if part:IsA("BasePart") then
			local prompt = Instance.new("ProximityPrompt")
			prompt.ActionText, prompt.ObjectText, prompt.HoldDuration = "Go shopping", "Staff shop", 0
			prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 22, false
			prompt.Triggered:Connect(function()
				Kit.open("Shop")
			end)
			prompt.Parent = part
		end
	end
	CollectionService:GetInstanceAddedSignal("ShopScreen"):Connect(window)
	for _, part in CollectionService:GetTagged("ShopScreen") do
		window(part)
	end
end

return ShopController
