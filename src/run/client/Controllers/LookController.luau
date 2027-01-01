--!strict
-- Tells the server where this camera points, but only while something hunts that stops when it is looked at, or
-- that can be dazzled with a torch. All it can do is stop it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local CreatureArt = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("CreatureArt"))
local State = require(script.Parent.Parent:WaitForChild("State"))

local LookController = {}

local EVERY = 0.2 -- seconds, and at once after a quick turn
local QUICK = math.rad(12)

function LookController.Start()
	local remote = ReplicatedStorage:WaitForChild("RunState"):WaitForChild("Look") :: UnreliableRemoteEvent
	local sentAt, sent = 0, 0
	RunService.Heartbeat:Connect(function()
		local sheet = State.list("Sheet")
		local monster = if State.get("Phase") == "Contract" and sheet then sheet.monster else nil
		local art = if monster then CreatureArt.Kinds[monster.id] else nil
		if not (art and art.shy) and not (monster and monster.id == "Cyclops") then
			return
		end
		local look = workspace.CurrentCamera.CFrame.LookVector
		local yaw, now = math.atan2(look.X, look.Z), os.clock()
		local turned = math.abs((yaw - sent + math.pi) % (math.pi * 2) - math.pi)
		if now - sentAt >= EVERY or (turned > QUICK and now - sentAt >= 0.05) then
			sentAt, sent = now, yaw
			remote:FireServer(yaw)
		end
	end)
end

return LookController
