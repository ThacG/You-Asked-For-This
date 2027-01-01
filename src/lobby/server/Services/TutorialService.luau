--!strict
-- The way to the tutorial, a place of its own. New players are asked once whether the boss shall show them around, and the settings can
-- start the tour at any time. Without such a place nothing of it is ever shown. Attributes on the player: TutorialOpen, there is a tour, and
-- TutorialOffer, what the boss says on the card while the question is open.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Atlas = require(ServerScriptService.Common.Atlas)
local Flight = require(ServerScriptService.Common.Flight)
local Lesson = require(ServerScriptService.Common.Lesson)
local Perks = require(ServerScriptService.Common.Perks)
local Talk = require(ServerScriptService.Common.Talk)
local TutorialText = require(ReplicatedStorage.Common.TutorialText)
local RoomService = require(script.Parent.RoomService)

local TutorialService = {}
local remote: RemoteEvent
local place: number? = nil
local asked: { [Player]: number } = {} -- when they last pressed something
local flying: { [Player]: boolean } = {}

local function tell(player: Player, what: string)
	if player.Parent then
		remote:FireClient(player, what)
	end
end

local function answered(player: Player)
	if player:GetAttribute("TutorialOffer") then
		player:SetAttribute("TutorialOffer", nil)
		local ok, problem = pcall(Lesson.offer, player.UserId)
		if not ok then
			warn("[TutorialService] the answer could not be written down:", problem) -- then they are asked again another day
		end
	end
end

local function go(player: Player)
	if flying[player] then
		return
	elseif RoomService.Busy(player) then
		tell(player, "Busy")
		return
	end
	flying[player] = true
	tell(player, "Going")
	answered(player)
	if place then
		Perks.flush({ player }) -- the tutorial reads their settings
		pcall(Flight.send, place, { player })
	end
	flying[player] = nil
	tell(player, "Trip") -- only reached by somebody who is still here
end

local function meet(player: Player)
	while player.Parent and not player:GetAttribute("ProfileReady") do
		task.wait(0.5)
	end
	if player.Parent and player:GetAttribute("TutorialOpen") == nil then
		player:SetAttribute("TutorialOpen", true)
		if not Perks.profile(player).tutorial.offered then
			player:SetAttribute("TutorialOffer", TutorialText.line("Offer", Talk.of({ "Offer" })))
		end
	end
end

function TutorialService.Init()
	remote = Instance.new("RemoteEvent")
	remote.Name, remote.Parent = "Tour", ReplicatedStorage
	remote.OnServerEvent:Connect(function(player: Player, what: any)
		local now = os.clock()
		if player:GetAttribute("TutorialOpen") == nil or now - (asked[player] or -9) < 0.5 then
			return
		end
		asked[player] = now
		if what == "Go" then
			go(player)
		elseif what == "Later" then
			answered(player)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		asked[player], flying[player] = nil, nil
	end)
end

function TutorialService.Start()
	for try = 1, 6 do
		place = Atlas.find(Atlas.Tutorial)
		if place or game.GameId == 0 then
			break
		end
		task.wait(try * 5)
	end
	if not place and not (RunService:IsStudio() and workspace:GetAttribute("DevTour")) then -- DevTour: to look at the card in Studio
		return
	end
	Players.PlayerAdded:Connect(meet)
	for _, player in Players:GetPlayers() do
		task.spawn(meet, player)
	end
end

return TutorialService
