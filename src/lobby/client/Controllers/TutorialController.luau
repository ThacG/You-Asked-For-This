--!strict
-- The boss asks new players once whether he shall show them around, and the row in the settings starts the tour again. See TutorialService.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = script.Parent.Parent
local BossTalk = require(Client:WaitForChild("BossTalk"))
local Kit = require(Client:WaitForChild("Kit"))
local Text = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("TutorialText"))

local TutorialController = {}
local me = Players.LocalPlayer

local function idle(): boolean
	return not (me:GetAttribute("InCinematic") or me:GetAttribute("PartyForm") or me:GetAttribute("OfficeScreen") or me:GetAttribute("Party") or me:GetAttribute("RunWaiting") or me.PlayerGui:FindFirstChild("Loading"))
end

function TutorialController.Start()
	local remote = ReplicatedStorage:WaitForChild("Tour") :: RemoteEvent
	local talk: BossTalk.Talk? = nil
	local function boss(): BossTalk.Talk
		local new = talk or BossTalk.new({ name = "BossTour", order = 14 })
		talk = new
		return new
	end
	local function start()
		remote:FireServer("Go")
	end
	remote.OnClientEvent:Connect(function(what: string)
		boss().note(Text.Lobby[what] or "", what == "Going")
	end)
	me:GetAttributeChangedSignal("TutorialAsk"):Connect(start) -- set by SettingsView

	local waiting = false
	local function offer()
		if waiting or not me:GetAttribute("TutorialOffer") then
			return
		end
		waiting = true
		me:SetAttribute("MemoDue", true) -- the time clock waits for its turn
		task.wait(2)
		while not idle() do
			task.wait(0.5)
		end
		me:SetAttribute("MemoDue", nil)
		waiting = false
		local words = me:GetAttribute("TutorialOffer")
		if type(words) ~= "string" then
			return
		end
		Kit.open("Tour")
		boss().ask({ text = words, mood = Text.Offer.mood, yes = Text.Offer.yes, no = Text.Offer.no }, function(yes)
			if me:GetAttribute("OfficeScreen") == "Tour" then
				Kit.open(nil)
			end
			if yes then
				start()
			else
				remote:FireServer("Later")
			end
		end)
	end
	me:GetAttributeChangedSignal("OfficeScreen"):Connect(function()
		if talk and me:GetAttribute("OfficeScreen") ~= "Tour" then -- another screen took its place. The question comes back next time
			talk.ask(nil)
		end
	end)
	me:GetAttributeChangedSignal("TutorialOffer"):Connect(offer)
	offer()
end

return TutorialController
