--!strict
local Client = script
local Loader = require(game:GetService("ReplicatedStorage"):WaitForChild("Tutorial"):WaitForChild("Loader")) :: any
local Obey = require(Client:WaitForChild("Obey")) :: any
Obey.start("Lobby") -- brightness, mouse, bloom and shadows, the way the lobby does it
Loader.run(Client:WaitForChild("Controllers"))
Loader.run(Client:WaitForChild("Shared")) -- what the lobby and the run have too, see tutorial.project.json
