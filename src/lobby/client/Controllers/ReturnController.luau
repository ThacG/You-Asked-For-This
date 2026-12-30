--!strict
-- "Your crew is still out there." A letter from the company while the server says there is a run to go back to. Whoever stays keeps a small
-- button at the edge of the screen until that run ends, because their seat stays theirs. After assets/previews/Concept_Paper_A.jpg.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = script.Parent.Parent
local Hardware = require(Client:WaitForChild("Hardware"))
local Kit = require(Client:WaitForChild("Kit"))
local PartyText = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("PartyText"))
local Ui = require(Client:WaitForChild("Ui"))

local ReturnController = {}
local WIDE, HIGH = 520, 176

function ReturnController.Start()
	local me = Players.LocalPlayer
	local request = ReplicatedStorage:WaitForChild("ReturnRequest") :: RemoteEvent
	local gui = Kit.gui("ReturnUI", 6)
	local small = false

	local card = Ui.make("Frame", { Name = "Card", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 22), Size = UDim2.fromOffset(WIDE, HIGH), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, card)
	Hardware.paper(card, 0, 0, WIDE, HIGH, nil, true)
	Hardware.clip(card, WIDE / 2, 2, 74)
	local title = Kit.text(card, PartyText.Return.title, 28, 18, WIDE - 56, 32, 27, Hardware.INK, Enum.TextXAlignment.Center)
	local line = Kit.text(card, "", 28, 51, WIDE - 56, 24, 16, Kit.SLATE, Enum.TextXAlignment.Center, Kit.BOLD)
	title.ZIndex, line.ZIndex = 5, 5

	local badge = Ui.make("Frame", { Name = "Badge", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(150, 78), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, badge)
	Hardware.steel(badge, 3, 3, 144, 68, 10)
	Hardware.lamp(badge, UDim2.fromOffset(18, 15), 14, 5).set(Kit.MINT)
	Kit.text(badge, PartyText.Return.small, 30, 6, 112, 18, 13, Kit.IVORY).ZIndex = 5

	local function draw()
		local capsule = me:GetAttribute("RunWaiting")
		if capsule == nil then
			small = false -- the next run asks in full again
		end
		card.Visible, badge.Visible = capsule ~= nil and not small, capsule ~= nil and small
		line.Text = PartyText.Return.line:gsub("%%s", function()
			return tostring(capsule)
		end)
	end
	local function rejoin()
		card.Visible, badge.Visible = false, false
		request:FireServer("Rejoin")
	end
	local go = Kit.button(card, PartyText.Return.rejoin, 28, 90, 292, 66, Kit.MINT, Hardware.INK, 28, rejoin)
	local stay = Kit.button(card, PartyText.Return.stay, 334, 90, 158, 66, Kit.YELLOW, Hardware.INK, 22, function()
		small = true
		request:FireServer("Stay")
		draw()
	end)
	local again = Kit.button(badge, PartyText.Return.rejoin, 11, 26, 128, 38, Kit.MINT, Hardware.INK, 20, rejoin)
	for _, face in { go, stay, again } do
		(face.Parent :: Frame).ZIndex = 5
	end
	Ui.focus(card, function()
		return go
	end)
	Ui.freeMouse("ReturnPointer", function()
		return card.Visible
	end)
	me:GetAttributeChangedSignal("RunWaiting"):Connect(draw)
	draw()
end

return ReturnController
