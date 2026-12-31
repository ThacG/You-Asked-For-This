--!strict
-- Feeds the menu around the edges: money, level, what is new and the countdown of the time clock. It steps aside for every screen.
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")

local OfficeText = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("OfficeText"))
local Client = script.Parent.Parent
local Career = require(Client:WaitForChild("Career"))
local ClockView = require(Client:WaitForChild("ClockView"))
local HudView = require(Client:WaitForChild("HudView"))
local Kit = require(Client:WaitForChild("Kit"))
local Click = require(Client:WaitForChild("Shared"):WaitForChild("ClickController"))

local HudController = {}
local me = Players.LocalPlayer

-- Roblox's own window for calling friends into the game. It checks by itself whether this player may invite anybody.
local function invite()
	task.spawn(function()
		local ok, may = pcall(SocialService.CanSendGameInviteAsync, SocialService, me)
		if ok and may then
			pcall(SocialService.PromptGameInvite, SocialService, me)
		end
	end)
end

function HudController.Start()
	local hud = HudView.new(Kit.gui("TagsUI", 3), function(name)
		if name == "Invite" then
			invite()
		else
			Kit.open(name)
		end
	end)
	local function around()
		local open = me:GetAttribute("OfficeScreen")
		ProximityPromptService.Enabled = open == nil -- nothing to press behind a screen
		hud.show(open == nil and not me:GetAttribute("PartyForm"), me:GetAttribute("Party") == "party")
		me:SetAttribute("TagsWide", hud.wide())
	end
	for _, name in { "OfficeScreen", "PartyForm", "Party" } do
		me:GetAttributeChangedSignal(name):Connect(around)
	end
	around()
	hud.face(`rbxthumb://type=AvatarHeadShot&id={me.UserId}&w=150&h=150`)

	task.spawn(function()
		local cash = me:WaitForChild("leaderstats"):WaitForChild("Cash") :: IntValue
		local function count()
			hud.money(cash.Value)
		end
		cash.Changed:Connect(count)
		count()
	end)
	Career.follow(function(career)
		hud.level(career)
	end)
	local function index()
		if me:GetAttribute("OfficeScreen") == "Index" then
			me:SetAttribute("IndexNew", nil) -- set by the memo
		end
		hud.news("Index", me:GetAttribute("IndexNew") == true)
	end
	me:GetAttributeChangedSignal("IndexNew"):Connect(index)
	me:GetAttributeChangedSignal("OfficeScreen"):Connect(index)
	local function daily()
		hud.news("Daily", me:GetAttribute("DailyDone") == false)
	end
	me:GetAttributeChangedSignal("DailyDone"):Connect(daily)
	daily()
	local had = 0
	while true do
		local ready, next_ = me:GetAttribute("ClockReady"), me:GetAttribute("ClockNext")
		local parcels = if type(ready) == "number" then ready else 0
		if parcels > had and me:GetAttribute("OfficeScreen") == nil and not me:GetAttribute("InCinematic") then
			Click.Say("ParcelReady")
		end
		had = parcels
		hud.news("Clock", parcels > 0 or me:GetAttribute("ClockPunch") == true)
		local wait_ = if type(next_) == "number" then next_ - workspace:GetServerTimeNow() else 0
		hud.clock(if parcels > 0 then OfficeText.Hud.Ready elseif wait_ > 0 then ClockView.span(wait_) else nil)
		task.wait(1)
	end
end

return HudController
