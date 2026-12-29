--!strict
-- Moves the threats on this screen. The server works out hits from the same path, so nothing has to be sent.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Threats = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Threats"))

local ThreatController = {}

function ThreatController.Start()
	RunService.PreRender:Connect(function()
		local map = workspace:FindFirstChild("ContractMap")
		local turn = map and map:GetAttribute("Turn")
		if not map or not turn then
			return
		end
		local now = workspace:GetServerTimeNow()
		for _, part in map:GetChildren() do
			if part.Name == "Threat" and part:IsA("BasePart") then
				local at = Threats.at(Threats.read(part), now)
				local lean = math.sin(now * 14) * 0.06 -- it rattles
				part.CFrame = turn * CFrame.new(-at.X, part.Size.Y / 2, at.Z) * CFrame.Angles(lean, 0, lean)
			end
		end
	end)
end

return ThreatController
