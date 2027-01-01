--!strict
-- Shows once, when somebody comes back, what the last runs and presents brought. The server remembers what was not shown yet, see fresh in
-- src/common/server/Profile.luau, and forgets it when the memo is put away.
local Players = game:GetService("Players")

local Client = script.Parent.Parent
local Career = require(Client:WaitForChild("Career"))
local Click = require(Client:WaitForChild("Shared"):WaitForChild("ClickController"))
local Kit = require(Client:WaitForChild("Kit"))
local MemoView = require(Client:WaitForChild("MemoView"))
local Ui = require(Client:WaitForChild("Ui"))

local MemoController = {}
local me = Players.LocalPlayer

local function idle(): boolean
	return not (me:GetAttribute("InCinematic") or me:GetAttribute("PartyForm") or me:GetAttribute("OfficeScreen") or me:GetAttribute("Party") or me.PlayerGui:FindFirstChild("Loading"))
end

function MemoController.Start()
	local view: MemoView.View
	view = MemoView.new(Kit.gui("MemoUI", 12), {
		close = function()
			Kit.open(nil)
		end,
		sound = function(name)
			Click.Say(name, 0.08)
		end,
	})
	local waiting, shown = false, 0 -- shown: the newest news they have seen
	Career.follow(function(career)
		local fresh = career.fresh
		if waiting or type(fresh) ~= "table" or (fresh.rev or 0) <= shown then
			return
		end
		waiting = true
		me:SetAttribute("MemoDue", true) -- the time clock waits for its turn
		task.wait(2)
		while not idle() do
			task.wait(0.5)
		end
		waiting = false
		local now = Career.now()
		local news = now.fresh
		if type(news) ~= "table" then
			me:SetAttribute("MemoDue", nil)
			return
		end
		shown = news.rev or 0
		if #news.entries > 0 then
			me:SetAttribute("IndexNew", true)
		end
		Kit.open("Memo")
		view.draw({ name = me.DisplayName, xp = now.xp, news = news, note = me:GetAttribute("MemoNote") :: string? })
		me:SetAttribute("MemoDue", nil)
		Career.call("Seen", shown)
	end)
	Kit.follow("Memo", view.show)
	Ui.freeMouse("MemoPointer", function()
		return view.panel.Visible
	end)
end

return MemoController
