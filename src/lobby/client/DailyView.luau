--!strict
-- CONTRACT OF THE DAY: today's sheet on the left, one's own days in a row, reward and best result on the right. What it is worth and what is
-- on it comes from src/common/shared/Daily.luau. Drawn in the paper of assets/previews/ui/Concept_Shop_A.png.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunText = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunText")) :: any
local OfficeText = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("OfficeText"))
local Client = script.Parent
local ClockView = require(Client:WaitForChild("ClockView"))
local Icons = require(Client:WaitForChild("Icons"))
local Kit = require(Client:WaitForChild("Kit"))
local Ui = require(Client:WaitForChild("Ui"))

local DailyView = {}
local make, CUT, hex = Ui.make, Kit.CUT, Color3.fromHex
local CENTER, LEFT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Left
local WORDS = OfficeText.Daily

export type Sheet = { place: string, monster: string, task: string, target: string, twist: string }
export type State = { left: number, sheet: Sheet, streak: number, next: ClockView.Reward, done: boolean, best: number, tries: number }
export type View = { panel: Frame, show: (boolean) -> (), draw: (State?) -> (), busy: (boolean) -> (), say: (string, boolean) -> (), tick: (left: number) -> () }

local ROWS = { { "Place", "Map", CUT.Sun }, { "Monster", "Monster", CUT.Lilac }, { "Task", "Contract", CUT.Leaf }, { "Twist", "Flame", CUT.Orange } } :: { { any } }

function DailyView.new(gui: ScreenGui, act: { close: () -> (), play: () -> () }): View
	local desk = Kit.desk(gui, "Daily")
	local panel = desk.panel
	Kit.art(panel, "CrewMonster", 640, 0, 112, 77)
	Kit.piece(panel, "Scrap", 14, 78, 446, 364, CUT.Brown, -0.4, 0, 7)
	Kit.piece(panel, "Paper", 26, 90, 422, 342, Kit.WHITE, 0.2, 0, 3)
	Kit.art(panel, "Clip", 188, 60, 96, 48)
	Kit.scraps(panel, WORDS.Title, 32, 10, 40)
	Kit.close(panel, 768, 4, act.close)
	local lines: { TextLabel }, pictures: { ImageLabel } = {}, {}
	local drawn: { ImageLabel } = {} -- who it is today, over the plain pictures
	for i, row in ROWS do
		local y = 116 + (i - 1) * 70
		local tile = Kit.piece(panel, "Scrap", 44, y, 58, 58, row[3], if i % 2 == 0 then 2 else -2, 3, 4)
		pictures[i] = Icons.paper(tile.face, row[2], UDim2.fromScale(0.5, 0.5), 50)
		Kit.text(panel, (WORDS.Rows :: any)[row[1]], 118, y + 2, 200, 20, 16, CUT.Teal, LEFT, Kit.COMIC)
		local line = Kit.text(panel, "", 118, y + 20, 312, 36, 29, CUT.Ink, LEFT, Kit.HAND)
		Kit.box(panel, 118, y + 57, 306, 2, hex("9DB8C0")).BackgroundTransparency = 0.35
		lines[i] = line
	end
	local everybody = Kit.text(panel, WORDS.Everybody, 44, 397, 388, 24, 15, CUT.Ink, CENTER, Kit.PLAIN)
	everybody.TextSize = Kit.size(WORDS.Everybody, 388, 15)

	-- One's own side
	Kit.piece(panel, "Paper", 476, 82, 284, 276, Kit.WHITE, -0.3, 0, 5)
	local left = Kit.marker(panel, "", 490, 94, 256, 34, 19, CUT.Lilac)
	Kit.text(panel, WORDS.Streak, 490, 134, 256, 20, 16, CUT.Teal, CENTER, Kit.COMIC)
	local dots: { { ring: Frame, tick: Frame } } = {}
	for i = 1, 7 do
		local ring = Kit.box(panel, 494 + (i - 1) * 36, 158, 30, 30, CUT.White, 15)
		make("UIStroke", { Color = CUT.Ink, Thickness = 2.5 }, ring)
		local tick = Icons.sign(ring, "Tick", UDim2.fromScale(0.5, 0.5), 20, CUT.White)
		dots[i] = { ring = ring, tick = tick }
	end
	local head = Kit.text(panel, "", 490, 200, 256, 20, 16, CUT.Teal, CENTER, Kit.COMIC)
	local coin = Icons.paper(panel, "Coins", UDim2.fromOffset(520, 244), 52)
	local reward = Kit.text(panel, "", 552, 220, 192, 48, 21, CUT.Pine, LEFT, Kit.COMIC)
	reward.TextWrapped, reward.TextTruncate = true, Enum.TextTruncate.None
	Kit.box(panel, 494, 276, 248, 2, hex("9DB8C0")).BackgroundTransparency = 0.35
	Kit.text(panel, WORDS.Best, 494, 284, 170, 24, 15, CUT.Ink, LEFT, Kit.PLAIN)
	local best = Kit.text(panel, "", 640, 283, 102, 26, 21, CUT.Red, Enum.TextXAlignment.Right, Kit.COMIC)
	Kit.text(panel, WORDS.Tries, 494, 314, 170, 24, 15, CUT.Ink, LEFT, Kit.PLAIN)
	local tries = Kit.text(panel, "", 640, 313, 102, 26, 21, CUT.Red, Enum.TextXAlignment.Right, Kit.COMIC)
	local play = Kit.press(panel, WORDS.Play, 490, 372, 256, 64, CUT.Coral, CUT.White, 34, act.play, nil, -1)
	play.key.Name = "Play"
	play.key:SetAttribute("Sfx", "ContractStamp")
	local say = Kit.note(panel, 176, 404, 470)

	Kit.keys(gui, panel, { [Enum.KeyCode.ButtonB] = act.close })
	if Players.LocalPlayer then
		Ui.focus(panel, function()
			return play.key
		end)
	end

	local function tick(seconds: number)
		left.Text = WORDS.Left:format(ClockView.span(seconds))
		left.TextSize = Kit.size(left.Text, 226, 19)
	end
	return {
		panel = panel, show = desk.show, say = say, tick = tick,
		busy = function(on)
			play.set(not on)
		end,
		draw = function(state)
			play.set(state ~= nil)
			if not state then
				for _, line in lines do
					line.Text = "..."
				end
				return
			end
			local sheet = state.sheet
			local task_ = RunText.name(sheet.task)
			local twist = RunText.Twists[sheet.twist]
			local problem = if twist then twist.name else sheet.twist
			for i, words in { RunText.name(sheet.place), RunText.name(sheet.monster), `{task_}: {RunText.name(sheet.target)}`, problem:sub(1, 1):upper() .. problem:sub(2):lower() } do
				lines[i].Text, lines[i].TextSize = words, Kit.size(words, 312, 29)
			end
			for _, old in drawn do
				old:Destroy()
			end
			table.clear(drawn)
			for i, id in { [2] = sheet.monster, [3] = sheet.target } do
				local being = Icons.being(pictures[i].Parent :: Instance, id, UDim2.fromScale(0.5, 0.5), 56)
				pictures[i].Visible = being == nil
				if being then
					table.insert(drawn, being)
				end
			end
			for i, dot in dots do
				local on = i <= state.streak
				dot.ring.BackgroundColor3, dot.tick.Visible = if on then CUT.Pine else CUT.White, on
			end
			head.Text = if state.done then WORDS.Done else WORDS.Reward
			reward.Text = ClockView.words(state.next)
			reward.TextSize = Kit.size(reward.Text, 186, 21, 2)
			coin.ImageTransparency = if state.done then 0.5 else 0
			reward.TextTransparency = if state.done then 0.4 else 0
			best.Text, tries.Text = if state.best > 0 then tostring(state.best) else "-", tostring(state.tries)
			tick(state.left)
		end,
	}
end

function DailyView.example(gui: ScreenGui): View
	local view = DailyView.new(gui, { close = function() end, play = function() end })
	view.show(true)
	view.draw({
		left = 18200, sheet = { place = "Castle", monster = "Zombie", task = "Photograph", target = "Penguin", twist = "Slippery" }, streak = 3, next = { money = 130, xp = 80, supplies = { EnergyBar = 1 } },
		done = false, best = 1840, tries = 2,
	})
	return view
end

return DailyView
