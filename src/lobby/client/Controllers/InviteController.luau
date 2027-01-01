--!strict
-- Invitations to a capsule, one card at a time in the order they came. They wait while a letter about the own crew or a film is on the screen.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local OfficeText = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("OfficeText"))
local Client = script.Parent.Parent
local Click = require(Client:WaitForChild("Shared"):WaitForChild("ClickController"))
local InviteView = require(Client:WaitForChild("InviteView"))
local Kit = require(Client:WaitForChild("Kit"))
local Ui = require(Client:WaitForChild("Ui"))

local InviteController = {}
local WHOLE, WORDS = 30, 3 -- seconds a card is open, and how long the words after it stay

function InviteController.Start()
	local me = Players.LocalPlayer
	local remote = ReplicatedStorage:WaitForChild("RoomState"):WaitForChild("Invite") :: RemoteEvent
	local cards: { InviteView.Card } = {}
	local answered: { [number]: number } = {} -- when they pressed, so that one press counts once
	local shown, telling = 0, 0
	local view: InviteView.View
	view = InviteView.new(Kit.gui("InviteUI", 14), function(yes)
		local card = cards[1]
		if card and shown == card.id and os.clock() - (answered[card.id] or 0) > 2 then
			answered[card.id] = os.clock()
			remote:FireServer("Answer", card.id, yes)
			if not yes then
				table.remove(cards, 1)
				shown = 0
				view.hide()
			end
		end
	end)

	local function blocked(): boolean
		local letter = me.PlayerGui:FindFirstChild("ReturnUI")
		local card = letter and letter:FindFirstChild("Card")
		return me:GetAttribute("PartyForm") == true or (card ~= nil and (card :: Frame).Visible)
	end
	local function draw()
		local now = workspace:GetServerTimeNow()
		while cards[1] and cards[1].endsAt < now - 2 do -- the server says so too, this is for a lost message
			table.remove(cards, 1)
		end
		local card = cards[1]
		if os.clock() < telling then
			return
		elseif not card or blocked() then
			shown = 0
			view.hide()
			return
		end
		if shown ~= card.id then
			shown = card.id
			view.ask(card, #cards - 1)
			Click.Say("InviteKnock", 1.5)
		end
		view.left(card.endsAt - now, WHOLE)
	end
	local function tell(words: string)
		if words ~= "" and not blocked() then
			telling = os.clock() + WORDS
			shown = 0
			view.tell(words)
		end
	end

	remote.OnClientEvent:Connect(function(what: string, value: any, reason: any)
		if what == "Ask" and type(value) == "table" then
			table.insert(cards, value)
		elseif what == "Close" then
			for i, card in cards do
				if card.id == value then
					table.remove(cards, i)
					if shown == value then
						shown = 0
						view.hide()
						tell(((OfficeText.Closed[reason] or ""):gsub("%%s", function()
							return card.from
						end)))
					end
					break
				end
			end
			answered[value] = nil
		elseif what == "Sorry" then
			answered[value] = nil
			tell(OfficeText.Closed[reason] or OfficeText.Closed.NoCharacter)
		end
		draw()
	end)
	local function around()
		view.menu(me:GetAttribute("OfficeScreen") ~= nil)
		view.beside(me:GetAttribute("TagsWide") or 320)
	end
	me:GetAttributeChangedSignal("OfficeScreen"):Connect(around)
	me:GetAttributeChangedSignal("TagsWide"):Connect(around)
	around()
	Ui.freeMouse("InvitePointer", function()
		return view.card.Visible and shown ~= 0
	end)
	while true do
		task.wait(0.2)
		if #cards > 0 or shown ~= 0 or view.card.Visible then
			draw()
		end
	end
end

return InviteController
