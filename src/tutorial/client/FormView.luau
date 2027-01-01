--!strict
-- The form with one empty line. Everything else on it is already written.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Client = script.Parent
local Blanks = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Blanks")) :: any
local Kit = require(Client:WaitForChild("Kit")) :: any
local TutorialText = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("TutorialText"))
local Ui = require(Client:WaitForChild("Ui")) :: any

local FormView = {}
local make, CUT, WORDS = Ui.make, Kit.CUT, TutorialText.Form

export type View = { panel: Frame, show: (boolean) -> (), wait: (boolean) -> () }

function FormView.new(gui: ScreenGui, hand: (string) -> ()): View
	local home = UDim2.fromScale(0.5, 0.52)
	local panel = make("Frame", { Name = "Form", AnchorPoint = Vector2.new(0.5, 0.5), Position = home, Size = UDim2.fromOffset(560, 270), BackgroundTransparency = 1, Active = true, Visible = false }, gui)
	Kit.fit(gui, panel)
	Kit.piece(panel, "Scrap", 0, 8, 560, 262, CUT.Brown, -0.4, 0, 6)
	Kit.piece(panel, "Paper", 12, 18, 536, 242, CUT.White, 0.2, 0, 3)
	Kit.art(panel, "Clip", 232, -10, 96, 48)
	Kit.marker(panel, WORDS.Title, 28, 30, 170, 32, 21)
	local field: TextBox
	for i, line in WORDS.Lines do
		local y = 72 + (i - 1) * 35
		Kit.text(panel, line, 32, y, 190, 30, 18, CUT.Teal, nil, Kit.COMIC)
		if i == 1 then
			field = make("TextBox", {
				Name = "Word", Position = UDim2.fromOffset(222, y - 6), Size = UDim2.fromOffset(200, 38), BackgroundColor3 = CUT.Sun, TextColor3 = CUT.Ink, PlaceholderText = WORDS.Ask, PlaceholderColor3 = Color3.fromHex("8A7440"),
				Text = "", TextSize = 23, FontFace = Kit.HAND, ClearTextOnFocus = false, TextTruncate = Enum.TextTruncate.AtEnd, SelectionImageObject = Kit.halo(),
			}, panel)
			make("UICorner", { CornerRadius = UDim.new(0, 5) }, field)
			make("UIStroke", { Color = CUT.Ink, Thickness = 2.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, field)
			Kit.text(panel, WORDS.Yours, 222, 36, 300, 22, 15, CUT.Red, nil, Kit.COMIC)
		else
			Kit.text(panel, WORDS.Given[i - 1], 222, y, 310, 30, 22, CUT.Ink, nil, Kit.HAND)
		end
	end
	local random, busy = Random.new(), false
	local function send()
		if not busy then
			field:ReleaseFocus()
			hand(field.Text)
		end
	end
	-- For everybody who would rather not type, and for a controller
	local dice = Kit.press(panel, WORDS.Dice, 432, 64, 104, 42, CUT.Sky, CUT.Ink, 16, function()
		if not busy then
			field.Text = string.upper((Blanks.dice("Target", random, field.Text)))
		end
	end)
	local key = Kit.press(panel, WORDS.Hand, 170, 208, 220, 48, CUT.Leaf, CUT.Ink, 22, send)
	field:GetPropertyChangedSignal("Text"):Connect(function()
		if (utf8.len(field.Text) or 0) > 24 then -- the server takes the first word and cuts it, see Blanks
			field.Text = string.sub(field.Text, 1, (utf8.offset(field.Text, 25) or 25) - 1)
		end
	end)
	field.FocusLost:Connect(function(enter)
		if enter then
			send()
		end
	end)
	Ui.focus(panel, function()
		return dice.key
	end)
	return {
		panel = panel,
		show = function(on)
			if on and not panel.Visible then
				field.Text = ""
			elseif not on then
				field:ReleaseFocus()
			end
			Ui.show(panel, home, on, Vector2.new(0, 46))
		end,
		wait = function(on)
			busy = on
			key.set(not on, if on then WORDS.Wait else WORDS.Hand)
		end,
	}
end

return FormView
