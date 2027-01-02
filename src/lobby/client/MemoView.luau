--!strict
-- WHILE YOU WERE OUT: the pink memo that waits after a run. On the left the way up, on the right everything that is new. Pointing at a
-- picture says what it is. Drawn in the paper of assets/previews/ui/Concept_Shop_A.png.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Common = ReplicatedStorage:WaitForChild("Common")
local Awards = require(Common:WaitForChild("Awards")) :: any
local Index = require(Common:WaitForChild("Index")) :: any
local Levels = require(Common:WaitForChild("Levels"))
local Shop = require(Common:WaitForChild("Shop"))
local OfficeText = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("OfficeText"))
local Client = script.Parent
local Icons = require(Client:WaitForChild("Icons"))
local IndexView = require(Client:WaitForChild("IndexView"))
local Kit = require(Client:WaitForChild("Kit"))
local Ui = require(Client:WaitForChild("Ui"))

local MemoView = {}
local make, CUT, hex = Ui.make, Kit.CUT, Color3.fromHex
local CENTER, LEFT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Left
local WORDS = OfficeText.Memo
local ACROSS, DOWN, SIDE = 5, 3, 72

export type News = { xp: number, money: number, entries: { string }, items: { string }, awards: { string }, quests: { string }?, daily: { streak: number, money: number, xp: number }? } -- xp: what they had before
export type State = { name: string, xp: number, news: News, note: string? } -- note: written at the foot by hand. RichText
export type View = { panel: Frame, show: (boolean) -> (), draw: (State) -> () }
type Thing = { words: string, draw: (Instance) -> () }

local MIDDLE = UDim2.fromScale(0.5, 0.5)

local function plain(number: number): string -- 1,340
	return string.sub(Kit.money(number), 2)
end

-- Everything new in the order in which it matters: the contract of the day, awards, presents, then the index, rare things first.
local function sort(news: News): { Thing }
	local list: { Thing } = {}
	local daily = news.daily
	if daily then
		table.insert(list, { words = WORDS.Daily:format(daily.streak), draw = function(parent)
			Icons.paper(parent, "Calendar", MIDDLE, 56)
		end })
	end
	local times: { [string]: number } = {}
	for _, id in news.awards do
		times[id] = (times[id] or 0) + 1
	end
	for _, row in Awards.List do
		local count = times[row.id]
		if count then
			table.insert(list, { words = if count > 1 then `{row.name} x{count}` else `{row.name}: {row.line}`, draw = function(parent)
				Icons.award(parent, row.id, MIDDLE, 60)
			end })
		end
	end
	for _, id in news.items do
		local item = Shop.get(id)
		if item then
			table.insert(list, { words = `{item.name}: {item.text}`, draw = function(parent)
				Icons.goods(parent, item, MIDDLE, 54)
			end })
		end
	end
	for _, id in news.quests or {} do -- what it opened waits in the shop
		local item = Shop.get(id)
		if item then
			table.insert(list, { words = WORDS.Quest:format(item.name), draw = function(parent)
				Icons.goods(parent, item, MIDDLE, 54)
			end })
		end
	end
	local entries = {}
	for _, id in news.entries do
		if Index.Rows[id] then
			table.insert(entries, Index.Rows[id])
		end
	end
	table.sort(entries, function(a, b)
		return if a.rank ~= b.rank then a.rank > b.rank else a.name < b.name
	end)
	for _, entry in entries do
		table.insert(list, { words = WORDS.Entry:format(entry.name), draw = function(parent)
			IndexView.picture(parent, entry, MIDDLE, 58)
		end })
	end
	return list
end

function MemoView.new(gui: ScreenGui, act: { close: () -> (), sound: (string) -> () }): View
	local desk = Kit.desk(gui, "Memo")
	local panel = desk.panel
	Kit.art(panel, "CrewMonster", 640, -4, 112, 77)

	-- The memo
	local PINK = hex("FFC2D0")
	Kit.piece(panel, "Paper", 14, 78, 330, 364, PINK, -0.8, 0, 6)
	Kit.scraps(panel, WORDS.Title, 30, 12, 40)
	Kit.art(panel, "Pin", 168, 64, 24, 30)
	Kit.text(panel, WORDS.To, 36, 100, 60, 34, 17, CUT.Ink, LEFT, Kit.COMIC)
	local name = Kit.text(panel, "", 84, 96, 240, 38, 28, CUT.Ink, LEFT, Kit.HAND)
	Kit.box(panel, 84, 132, 236, 2, CUT.Ink).BackgroundTransparency = 0.5
	local up = Kit.marker(panel, "", 150, 156, 176, 38, 25, CUT.Sun)
	local from = Kit.text(panel, "", 150, 200, 176, 24, 17, CUT.Ink, CENTER, Kit.PLAIN)
	local stamp = Kit.box(panel, 34, 148, 104, 104, CUT.White, 52)
	stamp.Rotation = -10
	make("UIStroke", { Color = CUT.Red, Thickness = 5 }, stamp)
	local level = Kit.text(stamp, "", 0, 14, 104, 50, 46, CUT.Red, CENTER, Kit.COMIC)
	Kit.text(stamp, WORDS.Level, 0, 64, 104, 22, 16, CUT.Red, CENTER, Kit.COMIC)
	local plate = Kit.piece(panel, "Scrap", 158, 228, 160, 32, hex("EADFC6"), 0.6, 0, 3)
	local rank = Kit.text(plate.face, "", 4, 0, 152, 32, 18, CUT.Ink, CENTER, Kit.COMIC)
	local xpWords = Kit.text(panel, "", 38, 272, 284, 22, 17, CUT.Pine, CENTER, Kit.COMIC)
	local groove = Kit.box(panel, 42, 298, 276, 20, CUT.White, 10)
	make("UIStroke", { Color = CUT.Ink, Thickness = 3 }, groove)
	local fill = Kit.box(groove, 0, 0, 0, 20, CUT.Pine, 10)
	local coins = Icons.paper(panel, "Coins", UDim2.fromOffset(76, 378), 74)
	local money = Kit.text(panel, "", 122, 350, 204, 56, 38, CUT.Pine, LEFT, Kit.COMIC)

	local hand = Kit.text(panel, "", 34, 408, 292, 26, 20, CUT.Ink, CENTER, Kit.HAND)
	hand.RichText = true

	-- What is new
	Kit.piece(panel, "Paper", 358, 78, 402, 284, Kit.WHITE, 0.3, 0, 5)
	local head = Kit.marker(panel, "", 376, 86, 220, 34, 22, CUT.Leaf)
	local grid = make("Frame", { Name = "Grid", Position = UDim2.fromOffset(374, 124), Size = UDim2.fromOffset(ACROSS * (SIDE + 3), DOWN * (SIDE + 2)), BackgroundTransparency = 1 }, panel)
	local slip = Kit.piece(panel, "Scrap", 364, 372, 228, 66, CUT.White, 0.8, 0, 4)
	local foot = Kit.text(slip.face, "", 8, 2, 212, 60, 17, CUT.Ink, CENTER, Kit.PLAIN)
	foot.TextWrapped, foot.TextTruncate = true, Enum.TextTruncate.None
	local nothing = Kit.text(panel, WORDS.Nothing, 380, 180, 356, 80, 24, CUT.Ink, CENTER, Kit.HAND)
	nothing.TextWrapped = true
	local fine = Kit.press(panel, WORDS.Fine, 600, 374, 160, 62, CUT.Coral, CUT.White, 32, act.close, nil, -1)
	fine.key.Name = "Fine"
	fine.key:SetAttribute("Sfx", "")
	Kit.keys(gui, panel, { [Enum.KeyCode.ButtonB] = act.close })
	if Players.LocalPlayer then
		Ui.focus(panel, function()
			return fine.key
		end)
	end

	local function pop(item: GuiObject, wait_: number, sound: string?)
		local scale = item:FindFirstChildWhichIsA("UIScale") or make("UIScale", {}, item)
		if Ui.calm() then
			scale.Scale = 1
			return
		end
		scale.Scale = 0
		task.delay(wait_, function()
			if item.Parent and panel.Visible then
				if sound then
					act.sound(sound)
				end
				TweenService:Create(scale, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
			else
				scale.Scale = 1
			end
		end)
	end
	return {
		panel = panel, show = desk.show,
		draw = function(state)
			local news = state.news
			local before, now = Levels.state(news.xp), Levels.state(state.xp)
			local steps = (now.level + now.stars) - (before.level + before.stars)
			local higher = now.rank > before.rank
			name.Text, name.TextSize = state.name, Kit.size(state.name, 236, 28)
			hand.Text = state.note or ""
			level.Text = tostring(now.level)
			up.Text = if higher then WORDS.Promoted elseif steps > 0 then WORDS.Up elseif state.xp > news.xp then `+{plain(state.xp - news.xp)} XP` else ""
			up.TextSize = Kit.size(up.Text, 160, 25)
			from.Text = if steps > 0 then WORDS.From:format(before.level) else ""
			rank.Text = Levels.Ranks[now.rank].name:upper()
			rank.TextSize = Kit.size(rank.Text, 146, 18)
			xpWords.Text = `{plain(now.into)} / {plain(now.need)} XP`
			fill.Size = UDim2.fromScale(0, 1)
			local share = UDim2.fromScale(math.clamp(now.into / math.max(1, now.need), 0.04, 1), 1)
			if Ui.calm() then
				fill.Size = share
			else
				TweenService:Create(fill, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.4), { Size = share }):Play()
			end
			money.Text = `+{Kit.money(news.money)}`
			money.TextSize = Kit.size(money.Text, 200, 38)
			money.Visible, coins.Visible = news.money > 0, news.money > 0
			pop(stamp, 0.35, if higher then "RankUp" elseif steps > 0 then "LevelUp" else "RewardPop")

			grid:ClearAllChildren()
			local list = sort(news)
			nothing.Visible, foot.Text, foot.TextSize = #list == 0, if #list == 0 then "" elseif UserInputService.PreferredInput == Enum.PreferredInput.Touch then WORDS.Tap else WORDS.Point, 16
			slip.base.Visible = #list > 0
			head.Text = WORDS.New:format(#list)
			head.TextSize = Kit.size(head.Text, 200, 22)
			local room = ACROSS * DOWN
			for i = 1, math.min(#list, room) do
				local rest = if i == room and #list > room then #list - room + 1 else 0
				local thing = list[i]
				local key = make("TextButton", {
					Name = `New{i}`, Position = UDim2.fromOffset((i - 1) % ACROSS * (SIDE + 3) + SIDE / 2, (i - 1) // ACROSS * (SIDE + 2) + SIDE / 2), AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(SIDE, SIDE),
					BackgroundTransparency = 1, AutoButtonColor = false, Text = "", SelectionImageObject = Kit.halo(),
				}, grid)
				local card = Kit.piece(key, "Scrap", 2, 2, SIDE - 6, SIDE - 6, if rest > 0 then CUT.Sun else hex("FBF5E8"), if i % 2 == 0 then 1.5 else -1.5, 2, 3)
				if rest > 0 then
					Kit.text(card.face, `+{rest}`, 0, 0, SIDE - 6, SIDE - 6, 24, CUT.Ink, CENTER, Kit.COMIC)
				else
					thing.draw(card.face)
				end
				local function tell()
					foot.Text = if rest > 0 then WORDS.More else thing.words
					foot.TextSize = Kit.size(foot.Text, 204, 16, 3)
				end
				key.MouseEnter:Connect(tell)
				key.SelectionGained:Connect(tell)
				key.Activated:Connect(tell)
				pop(key, 0.6 + i * 0.09, "RewardPop")
			end
		end,
	}
end

function MemoView.example(gui: ScreenGui): View
	local view = MemoView.new(gui, { close = function() end, sound = function() end })
	view.show(true)
	view.draw({
		name = "Pickle", xp = 6400,
		news = { xp = 2100, money = 1340, awards = { "Runner", "Rescuer", "Runner" }, items = { "GlowTrainee", "PosterDuck" }, entries = { "BZombie", "BDragon", "CDuck", "OPhoto", "PSlippery", "MGolden", "BNinja", "CTaco", "BGhost", "CPiano", "PLava", "CCat" }, daily = { streak = 3, money = 90, xp = 60 } },
	})
	return view
end

return MemoView
