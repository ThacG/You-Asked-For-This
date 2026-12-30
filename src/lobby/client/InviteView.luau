--!strict
-- An invitation as an airmail card that hangs from the upper edge: who asks, for which capsule, yes, no, and a strip of tape that runs out.
-- It never takes more than a quarter of the height, so the middle of the screen stays free. After assets/previews/ui/Concept_Invite_B.png.
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local OfficeText = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("OfficeText"))
local Client = script.Parent
local Icons = require(Client:WaitForChild("Icons"))
local Kit = require(Client:WaitForChild("Kit"))
local Ui = require(Client:WaitForChild("Ui"))

local InviteView = {}
local make, CUT = Ui.make, Kit.CUT
local WIDE, HIGH = 452, 126

export type Card = { id: number, from: string, fromId: number, room: number, capsule: string, access: string, members: number, max: number, endsAt: number }
export type View = {
	card: Frame,
	ask: (Card, more: number) -> (), -- shows this one, more are waiting behind it
	left: (seconds: number, whole: number) -> (),
	tell: (string) -> (), -- only words, no buttons
	hide: () -> (),
	menu: (boolean) -> (), -- another screen has the pad, so X and Y answer
	beside: (number) -> (), -- pixels taken by the tags on the right
}

function InviteView.new(gui: ScreenGui, answer: (boolean) -> ()): View
	gui.ScreenInsets = Enum.ScreenInsets.None
	local card = make("Frame", { Name = "Invitation", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(WIDE, HIGH), BackgroundTransparency = 1, Visible = false }, gui)
	local scale = make("UIScale", {}, card)
	local taken, home = 0, UDim2.new()
	local function place()
		local room = gui.AbsoluteSize
		scale.Scale = math.max(0.5, math.min((room.X - 24) / WIDE, room.Y * 0.26 / HIGH, 1.25 * Ui.text()))
		local beside = room.X / 2 - WIDE * scale.Scale / 2 > math.max(taken, 150) + 12
		home = UDim2.new(0.5, 0, 0, if beside then 6 else 60) -- under the top bar where they would touch
		card.Position = home
	end
	Ui.sized(gui, place)

	for _, x in { 70, WIDE - 70 } do
		Kit.box(card, x, -30, 2, 36, CUT.Brown)
	end
	Kit.piece(card, "Scrap", 0, 0, WIDE, HIGH, Color3.fromHex("F7EBD3"), 0, 0, 5)
	local post = Kit.art(card, "Airmail", 4, HIGH - 13, WIDE - 8, 10)
	post.ScaleType, post.TileSize = Enum.ScaleType.Tile, UDim2.fromOffset(60, 10)
	Kit.art(card, "Stamp", 6, 6, 98, 104)
	local face = make("ImageLabel", { Name = "Face", Position = UDim2.fromOffset(17, 17), Size = UDim2.fromOffset(76, 82), BackgroundColor3 = CUT.Teal, ScaleType = Enum.ScaleType.Crop }, card)
	Kit.art(card, "Grip", -10, -8, 36, 45)
	local title = Kit.marker(card, "", 110, 5, 334, 28, 20)
	title.TextWrapped = false
	local line = Kit.text(card, "", 114, 33, 326, 20, 15, CUT.Ink, Enum.TextXAlignment.Center, Kit.PLAIN)
	local yes = Kit.press(card, OfficeText.Ask.yes, 112, 55, 176, 46, CUT.Leaf, CUT.Ink, 24, function()
		answer(true)
	end)
	Icons.sign(yes.face, "Tick", UDim2.new(1, -30, 0.5, 0), 26, CUT.Ink)
	yes.key.Name = "Join"
	yes.key.TextXAlignment = Enum.TextXAlignment.Center
	local no = Kit.press(card, OfficeText.Ask.no, 298, 55, 144, 46, CUT.Grey, CUT.Ink, 20, function()
		answer(false)
	end)
	no.key.Name = "NotNow"
	yes.key.Selectable, no.key.Selectable = false, false -- the pad answers directly and never pulls anybody out of what they do
	local tape = Kit.box(card, 112, 105, 330, 6, CUT.Orange, 3)
	local seconds = Kit.text(card, "", 70, 84, 32, 24, 16, CUT.White, Enum.TextXAlignment.Center, Kit.COMIC)
	make("UIStroke", { Color = CUT.Ink, Thickness = 2.5 }, seconds)

	-- Which button of a controller answers. Hidden frames switch the keys, because Kit.keys follows a panel.
	local menu = false
	local pads, free, busy = {}, make("Frame", { Name = "InvitePad", Size = UDim2.new(), Visible = false }, gui), make("Frame", { Name = "InviteMenuPad", Size = UDim2.new(), Visible = false }, gui)
	for i, press in { yes, no } do
		local pad = Kit.text(press.face, "", 8, 0, 20, 46, 17, CUT.White, Enum.TextXAlignment.Center)
		make("UIStroke", { Color = CUT.Ink, Thickness = 2 }, pad)
		pads[i] = pad
	end
	local asking = false
	local function listen()
		local on = card.Visible and asking
		free.Visible, busy.Visible = on and not menu, on and menu
		for i, pad in pads do
			pad.Visible = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
			pad.Text = if menu then (if i == 1 then "X" else "Y") else (if i == 1 then "►" else "◄")
		end
	end
	local function yesNo(a: Enum.KeyCode, b: Enum.KeyCode): { [Enum.KeyCode]: () -> () }
		return {
			[a] = function()
				answer(true)
			end,
			[b] = function()
				answer(false)
			end,
		}
	end
	Kit.keys(gui, free, yesNo(Enum.KeyCode.DPadRight, Enum.KeyCode.DPadLeft), 2200)
	Kit.keys(gui, busy, yesNo(Enum.KeyCode.ButtonX, Enum.KeyCode.ButtonY), 2200)
	card:GetPropertyChangedSignal("Visible"):Connect(listen)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(listen)
	local function buttons(on: boolean)
		asking = on
		yes.base.Visible, no.base.Visible, tape.Visible, seconds.Visible = on, on, on, on
		line.Size, line.TextWrapped = UDim2.fromOffset(326, if on then 20 else 60), not on
		listen()
	end

	return {
		card = card,
		ask = function(ask, more)
			face.Image = Ui.face(ask.fromId)
			title.Text = `{ask.from:upper()} NEEDS YOU`
			title.TextSize = if #ask.from > 12 then 16 else 20
			local seats = math.max(1, ask.max - ask.members)
			line.Text = (if seats == 1 then "Last seat" else `{seats} seats left`) .. ` on {ask.capsule}` .. (if more > 0 then `. {more} more ask.` else "")
			buttons(true)
			Ui.show(card, home, true, Vector2.new(0, -70))
		end,
		left = function(now, whole)
			tape.Size = UDim2.fromOffset(330 * math.clamp(now / whole, 0, 1), 6)
			tape.BackgroundColor3 = if now < 8 then CUT.Red else CUT.Orange
			seconds.Text = tostring(math.max(0, math.ceil(now)))
		end,
		tell = function(words)
			title.Text, title.TextSize, line.Text = "NEVER MIND", 20, words
			buttons(false)
			Ui.show(card, home, true, Vector2.new(0, -70))
		end,
		hide = function()
			card.Visible = false
		end,
		menu = function(on)
			menu = on
			listen()
		end,
		beside = function(pixels)
			taken = pixels
			place()
		end,
	}
end

-- To look at it without a server: InviteView.example(gui), or InviteView.example(gui, "Full") for the words after it is over.
function InviteView.example(gui: ScreenGui, closed: string?, name: string?): View
	local view = InviteView.new(gui, function() end)
	view.beside(320)
	if closed then
		view.tell((OfficeText.Closed[closed]:gsub("%%s", name or "Pickle")))
	else
		view.ask({ id = 1, from = name or "Pickle", fromId = 1, room = 2, capsule = "LATE AGAIN", access = "Private", members = 3, max = 4, endsAt = 0 }, 0)
		view.left(18, 30)
	end
	return view
end

return InviteView
