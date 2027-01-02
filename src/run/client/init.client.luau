--!strict
local run = game:GetService("ReplicatedStorage"):WaitForChild("Run")
local Loader = require(run:WaitForChild("Loader")) :: any
if not game:GetService("RunService"):IsStudio() then -- places that have not passed the quality gate, see docs/QUALITY_GATE.md
	local unfinished = require(run:WaitForChild("Unfinished")) :: any
	;(require(run:WaitForChild("Blanks")) :: any).hold(unfinished)
	;(require(run:WaitForChild("Objectives")) :: any).hold(unfinished.Objective or {})
end
(require(script:WaitForChild("Sticker")) :: any).paint()
Loader.run(script:WaitForChild("Controllers"))
