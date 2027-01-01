--!strict
local run = game:GetService("ReplicatedStorage"):WaitForChild("Run")
local Loader = require(run:WaitForChild("Loader")) :: any
if not game:GetService("RunService"):IsStudio() then -- places that have not passed the quality gate, see docs/QUALITY_GATE.md
	local unfinished = require(run:WaitForChild("Unfinished")) :: any
	;(require(run:WaitForChild("Blanks")) :: any).hold(unfinished)
	;(require(run:WaitForChild("Objectives")) :: any).hold(unfinished.Objective or {})
	;(require(run:WaitForChild("Fit")) :: any).hold(unfinished.Monster or {})
	;(require(game:GetService("ReplicatedStorage"):WaitForChild("Contracts"):WaitForChild("Contract")) :: any).hold(unfinished.Twist or {})
end
Loader.run(script.Services)
