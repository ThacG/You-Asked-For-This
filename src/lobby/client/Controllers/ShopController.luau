--!strict
-- Keeps the profile the server sent, opens the shop, hangs up the tags at the top of the lobby and passes on every press. The server sells.
local CollectionService = game:GetService("CollectionService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Passes = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Passes"))
local OfficeText = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("OfficeText"))
local Client = script.Parent.Parent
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
	local function take(answer: any)
		if type(answer) == "table" and type(answer.view) == "table" then
			known = true
			view.draw(answer.view)
		end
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
	})
	Kit.follow("Shop", function(on)
		view.show(on)
		if on and not known then
			ask(nil, "Open")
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
