--!strict
-- "Your crew is still out there." Shown while the server says there is a run to go back to.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Kit = require(Client:WaitForChild("Kit"))
local PartyText = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("PartyText"))
local Ui = require(Client:WaitForChild("Ui"))

local ReturnController = {}

function ReturnController.Start()
	local me = Players.LocalPlayer
	local request = ReplicatedStorage:WaitForChild("ReturnRequest") :: RemoteEvent
	local gui = Kit.gui("ReturnUI", 6)
	local card = Ui.make("Frame", { Name = "Card", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(500, 162), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, card)
	Kit.plate(card, 0, 0, 500, 162, Kit.IVORY)
	Kit.text(card, PartyText.Return.title, 20, 10, 460, 32, 26, Kit.CHARCOAL)
	local line = Kit.text(card, "", 20, 42, 460, 24, 16, Kit.SLATE, nil, Kit.BOLD)
	local rejoin: TextButton
	local function send(action: string)
		card.Visible = false
		request:FireServer(action)
	end
	rejoin = Kit.button(card, PartyText.Return.rejoin, 16, 76, 286, 66, Kit.MINT, Kit.CHARCOAL, 26, function()
		send("Rejoin")
	end)
	Kit.button(card, PartyText.Return.stay, 314, 76, 170, 66, Kit.YELLOW, Kit.CHARCOAL, 22, function()
		send("Stay")
	end)
	local function draw()
		local capsule = me:GetAttribute("RunWaiting")
		card.Visible = capsule ~= nil
		line.Text = PartyText.Return.line:gsub("%%s", tostring(capsule))
		if capsule and UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
			GuiService.SelectedObject = rejoin
		end
	end
	me:GetAttributeChangedSignal("RunWaiting"):Connect(draw)
	draw()
end

return ReturnController
