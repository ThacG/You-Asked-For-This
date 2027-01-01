--!strict
-- MY ITEMS and ABILITIES, the two pages of the inventory that the office shop fills. What is mine comes from the same view as the shop's.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local OfficeText = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("OfficeText"))
local Client = script.Parent.Parent
local BagView = require(Client:WaitForChild("BagView"))
local Kit = require(Client:WaitForChild("Kit"))
local Ui = require(Client:WaitForChild("Ui"))

local BagController = {}

function BagController.Start()
	local office = ReplicatedStorage:WaitForChild("Office")
	local remote = office:WaitForChild("Shop") :: RemoteFunction
	local views: { BagView.View } = {}
	local busy, known = false, false
	local function take(view: any)
		if type(view) == "table" and type(view.kit) == "table" then
			known = true
			for _, one in views do
				one.draw(view)
			end
		end
	end
	local function ask(...: any)
		if busy then
			return
		end
		busy = true
		for _, one in views do
			one.busy(true)
		end
		local args = table.pack(...)
		task.spawn(function()
			local ok, answer = pcall(function()
				return remote:InvokeServer(table.unpack(args, 1, args.n))
			end)
			busy = false
			for _, one in views do
				one.busy(false)
			end
			if ok and type(answer) == "table" then
				take(answer.view)
			end
			if not ok or type(answer) ~= "table" or not answer.ok then
				local reason = if ok and type(answer) == "table" then answer.reason else "Failed"
				for _, one in views do
					if one.panel.Visible then
						one.say(OfficeText.Reasons[reason] or OfficeText.Reasons.Failed, false)
					end
				end
			end
		end)
	end
	for _, page in { "Items", "Skills" } do
		local view = BagView.new(Kit.gui(page .. "UI", 12), page, {
			tab = Kit.open :: any,
			close = function()
				Kit.open(nil)
			end,
			shop = function()
				Kit.open("Shop")
			end,
			item = function(slot, id)
				ask("Item", slot, id)
			end,
			skill = function(slot, id)
				ask("Skill", slot, id)
			end,
			wear = function(slot, id)
				ask("Wear", slot, id)
			end,
		})
		table.insert(views, view)
		Kit.follow(page, function(on)
			view.show(on)
			if on and not known then
				ask("Open")
			end
		end)
	end
	Players.LocalPlayer:GetAttributeChangedSignal("Level"):Connect(function()
		views[2].draw(nil)
	end);
	(office:WaitForChild("News") :: RemoteEvent).OnClientEvent:Connect(function(what: string, value: any)
		if what == "View" then
			take(value)
		end
	end)
	Ui.freeMouse("BagPointer", function()
		return views[1].panel.Visible or views[2].panel.Visible
	end)
end

return BagController
