--!strict
-- HOME or DEEPER, the two cards at the end of every job.
local Client = script.Parent
local Icons = require(Client:WaitForChild("Icons")) :: any
local Kit = require(Client:WaitForChild("Kit")) :: any
local TutorialText = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("TutorialText"))
local Ui = require(Client:WaitForChild("Ui")) :: any

local ChoiceView = {}
local make, CUT, WORDS = Ui.make, Kit.CUT, TutorialText.Choice
local CENTER = Enum.TextXAlignment.Center

export type View = { panel: Frame, show: (boolean) -> () }

function ChoiceView.new(gui: ScreenGui, pick: (string) -> ()): View
	local home = UDim2.fromScale(0.5, 0.54)
	local panel = make("Frame", { Name = "Choice", AnchorPoint = Vector2.new(0.5, 0.5), Position = home, Size = UDim2.fromOffset(560, 262), BackgroundTransparency = 1, Active = true, Visible = false }, gui)
	Kit.fit(gui, panel)
	Kit.marker(panel, WORDS.Title, 180, 0, 200, 34, 22)
	local first: TextButton
	for i, side in { { "Home", "Steps", CUT.Leaf, WORDS.Home, WORDS.HomeLines }, { "Deeper", "Mountain", CUT.Coral, WORDS.Deeper, WORDS.DeeperLines } } :: { { any } } do
		local x = (i - 1) * 284
		Kit.piece(panel, "Paper", x, 42, 276, 214, CUT.White, if i == 1 then -0.5 else 0.5, 3, 6)
		Icons.paper(panel, side[2], UDim2.fromOffset(x + 138, 92), 76)
		local lines = Kit.text(panel, side[5], x + 16, 132, 244, 52, 17, CUT.Ink, CENTER, Kit.PLAIN)
		lines.TextWrapped = true
		local key = Kit.press(panel, side[4], x + 38, 194, 200, 50, side[3], CUT.Ink, 25, function()
			pick(side[1])
		end)
		first = first or key.key
	end
	Ui.focus(panel, function()
		return first
	end)
	return {
		panel = panel,
		show = function(on)
			Ui.show(panel, home, on, Vector2.new(0, 46))
		end,
	}
end

return ChoiceView
