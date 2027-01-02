--!strict
-- Out of breath: you hear it before the bar is empty. Each breath comes faster and louder the less is left, one big gasp when nothing is left,
-- and a short one for every try to run before the legs are back. Colleagues who can no longer run are heard close by. The server decides who
-- may sprint, see GaitService. The bar itself is in HudController.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = script.Parent.Parent
local GaitController = require(script.Parent:WaitForChild("GaitController"))
local Sfx = require(Client:WaitForChild("Sfx"))
local State = require(Client:WaitForChild("State"))
local Breath = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Breath"))

local BreathController = {}

local SOUND, FAR = "OtPant", 32
local me = Players.LocalPlayer
local due: { [Player]: number } = {}

local function quiet(player: Player): boolean -- down, or an ability does the panting already
	local human = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	return human == nil or human.Health <= 0 or ((player:GetAttribute("PantUntil") or 0) :: number) > workspace:GetServerTimeNow()
end

local function gasp(volume: number, speed: number)
	Sfx.play(SOUND, volume, speed)
	due[me] = os.clock() + 0.7
end

function BreathController.Start()
	local refused = 0
	GaitController.Refused = function() -- SPRINT was pressed, and there is no breath for it
		if os.clock() > refused and not quiet(me) then
			refused = os.clock() + 0.6
			gasp(0.4, 1.12)
		end
	end
	me:GetAttributeChangedSignal("Spent"):Connect(function()
		if me:GetAttribute("Spent") and State.get("Phase") == "Contract" and not quiet(me) then
			gasp(0.6, 0.84)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		due[player] = nil
	end)
	while true do
		local now = os.clock()
		for _, player in if State.get("Phase") == "Contract" then Players:GetPlayers() else {} do
			local spent = player:GetAttribute("Spent") == true
			local wait_, volume = Breath.of((player:GetAttribute("Energy") or 1) :: number, spent)
			if not wait_ or now < (due[player] or 0) or quiet(player) then
				continue
			end
			local speed = 1 + math.random(-5, 5) / 100
			if player == me then
				due[player] = now + wait_
				Sfx.play(SOUND, volume, speed)
			elseif spent then
				due[player] = now + wait_
				local head = (player.Character :: Model):FindFirstChild("Head") :: BasePart?
				if head then
					Sfx.at(head.Position, SOUND, 0.3, FAR, speed * 1.05)
				end
			end
		end
		task.wait(0.05)
	end
end

return BreathController
