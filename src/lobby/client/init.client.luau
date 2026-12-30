--!strict
local Loader = require(game:GetService("ReplicatedStorage"):WaitForChild("Lobby"):WaitForChild("Loader")) :: any
Loader.run(script:WaitForChild("Controllers"))
Loader.run(script:WaitForChild("Shared")) -- what the run has too, see lobby.project.json
