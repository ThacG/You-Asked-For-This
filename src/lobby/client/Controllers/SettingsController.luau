--!strict
-- Opens the settings and starts everything that obeys them.
local Client = script.Parent.Parent
local Kit = require(Client:WaitForChild("Kit"))
local Obey = require(Client:WaitForChild("Obey"))
local SettingsView = require(Client:WaitForChild("SettingsView"))

local SettingsController = {}

function SettingsController.Start()
	Obey.start("Lobby")
	Obey.pace()
	local handle
	handle = SettingsView.attach("Lobby", function(on)
		if not on and game:GetService("Players").LocalPlayer:GetAttribute("OfficeScreen") == "Settings" then
			Kit.open(nil)
		end
	end)
	Kit.follow("Settings", handle.set)
end

return SettingsController
