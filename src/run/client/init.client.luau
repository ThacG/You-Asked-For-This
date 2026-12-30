--!strict
local run = game:GetService("ReplicatedStorage"):WaitForChild("Run")
local Loader = require(run:WaitForChild("Loader")) :: any
if not game:GetService("RunService"):IsStudio() then -- places that have not passed the quality gate, see docs/QUALITY_GATE.md
	(require(run:WaitForChild("Blanks")) :: any).hold(require(run:WaitForChild("Unfinished")))
end
Loader.run(script:WaitForChild("Controllers"))
