--!strict
-- The last page: a diploma on the left, what there is to do in the lobby on the right, and the first pay.
local Client = script.Parent
local Icons = require(Client:WaitForChild("Icons")) :: any
local Kit = require(Client:WaitForChild("Kit")) :: any
local TutorialText = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("TutorialText"))
local Ui = require(Client:WaitForChild("Ui")) :: any

local DiplomaView = {}
local CUT, WORDS = Kit.CUT, TutorialText.Diploma
local CENTER = Enum.TextXAlignment.Center

export type View = { panel: Frame, show: (boolean) -> (), draw: ({ [string]: any }?) -> (), going: (boolean) -> (), say: (string, boolean) -> () }

-- name: whose diploma it is. go: to the lobby.
function DiplomaView.new(gui: ScreenGui, name: string, go: () -> ()): View
	local desk = Kit.desk(gui, "Diploma")
	local panel = desk.panel
	-- The diploma
	Kit.piece(panel, "Scrap", 14, 22, 372, 412, CUT.Mustard, -1, 0, 7)
	Kit.piece(panel, "Paper", 28, 36, 344, 384, CUT.White, -0.6, 0, 3)
	Kit.scraps(panel, WORDS.Title, 50, 52, 30)
	Kit.text(panel, WORDS.Name, 40, 110, 320, 24, 17, CUT.Teal, CENTER, Kit.PLAIN)
	local who = Kit.text(panel, name, 44, 136, 312, 44, 34, CUT.Ink, CENTER, Kit.HAND)
	who.TextSize = Kit.size(name, 312, 34)
	Kit.box(panel, 60, 182, 280, 3, CUT.Ink)
	local line = Kit.text(panel, WORDS.Line, 50, 190, 300, 46, 17, CUT.Teal, CENTER, Kit.PLAIN)
	line.TextWrapped = true
	Icons.boss(panel, "Happy", UDim2.fromOffset(140, 320), 170)
	Icons.award(panel, "First", UDim2.fromOffset(288, 318), 118)

	-- What comes next
	Kit.piece(panel, "Paper", 402, 16, 412, 300, CUT.White, 0.3, 3, 5)
	Kit.marker(panel, WORDS.Next, 420, 26, 190, 32, 21)
	for i, row in WORDS.Rows do
		local y = 64 + (i - 1) * 49
		Icons.paper(panel, row[1], UDim2.fromOffset(446, y + 23), 46)
		local text = Kit.text(panel, row[2], 478, y, 322, 46, 17, CUT.Ink, nil, Kit.PLAIN)
		text.TextWrapped, text.TextSize = true, Kit.size(row[2], 322, 17, 2)
	end

	-- The pay
	local pay = Kit.piece(panel, "Scrap", 402, 326, 412, 42, CUT.Sun, -0.5, 2, 4)
	local money = Kit.text(pay.face, "", 10, 0, 392, 42, 22, CUT.Ink, CENTER, Kit.COMIC)
	pay.base.Visible = false
	local key = Kit.press(panel, WORDS.Go, 470, 378, 276, 56, CUT.Leaf, CUT.Ink, 26, go)
	local note = Kit.note(panel, 210, 404, 420)
	Ui.focus(panel, function()
		return key.key
	end)
	return {
		panel = panel, show = desk.show,
		draw = function(reward) -- nil until the server has written it down
			pay.base.Visible = reward ~= nil
			if reward then
				local words = if reward.money then `{string.format(WORDS.Reward, Kit.money(reward.money))}   {string.format(WORDS.Xp, reward.xp or 0)}` elseif reward.late then WORDS.Late else WORDS.Again
				money.Text, money.TextSize = words, Kit.size(words, 392, 22)
			end
		end,
		going = function(on)
			key.set(not on, if on then WORDS.Going else WORDS.Go)
		end,
		say = note,
	}
end

return DiplomaView
