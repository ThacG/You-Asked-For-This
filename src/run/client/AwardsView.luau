--!strict
-- STAFF AWARDS: photos of the crew on a line in the capsule, each with what it was good at, and how far the own level came. After
-- assets/previews/ui/Concept_Awards_A.png.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Common = ReplicatedStorage:WaitForChild("Common")
local Awards = require(Common:WaitForChild("Awards")) :: any
local Levels = require(Common:WaitForChild("Levels"))
local RunText = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunText"))
local Client = script.Parent
local Icons = require(Client:WaitForChild("Icons"))
local Kit = require(Client:WaitForChild("Kit"))
local Ui = require(Client:WaitForChild("Ui"))

local AwardsView = {}
local make, CUT, hex = Ui.make, Kit.CUT, Color3.fromHex
local CENTER = Enum.TextXAlignment.Center
local WORDS = RunText.Awards
local WIDE, HIGH, MOST = 184, 258, 4
local PAINT = { CUT.Sun, hex("F2A0B4"), CUT.Sky, CUT.Leaf }
local TURN = { -1.6, 1.1, -0.7, 1.7 }

export type Row = { user: number, name: string, award: string }
export type View = { panel: Frame, show: (boolean) -> (), draw: (rows: { Row }, before: number, now: number) -> () } -- before, now: experience

-- Who hangs on the line: the first award of everybody, then the others while there is room.
function AwardsView.pick(crew: { { id: number, name: string } }, given: { [string]: { string } }): { Row }
	local rows: { Row } = {}
	for round = 1, 3 do
		for _, mate in crew do
			local id = (given[tostring(mate.id)] or {})[round]
			if id and Awards.Rows[id] and #rows < MOST then
				table.insert(rows, { user = mate.id, name = mate.name, award = id })
			end
		end
	end
	return rows
end

function AwardsView.new(gui: ScreenGui, act: { close: () -> (), sound: (string) -> () }): View
	local desk = Kit.desk(gui, "Awards")
	local panel = desk.panel
	local middle = Kit.Wide / 2
	-- The line, a little slack in the middle, with a knob at each end
	for i = 0, 7 do
		local share = (i + 0.5) / 8
		local piece = Kit.box(panel, 10 + i * (Kit.Wide - 20) / 8 + (Kit.Wide - 20) / 16, 88 + math.sin(share * math.pi) * 8, (Kit.Wide - 20) / 8 + 4, 6, hex("D9B77E"), 3)
		piece.AnchorPoint, piece.Rotation = Vector2.new(0.5, 0.5), math.cos(share * math.pi) * 1.8
		make("UIStroke", { Color = hex("6B4A24"), Thickness = 1.5 }, piece)
	end
	for _, x in { 10, Kit.Wide - 10 } do
		local knob = Kit.box(panel, x, 88, 20, 20, CUT.Grey, 10)
		knob.AnchorPoint = Vector2.new(0.5, 0.5)
		make("UIStroke", { Color = CUT.Ink, Thickness = 2.5 }, knob)
	end
	local title = make("Frame", { Name = "Title", Position = UDim2.fromOffset(middle - 212, 14), Size = UDim2.new(), BackgroundTransparency = 1 }, panel)
	Kit.scraps(title, WORDS.Title, 0, 0, 50)
	local line = make("Frame", { Name = "Line", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, panel)

	-- The level
	Kit.piece(panel, "Paper", 90, 366, 470, 80, Kit.WHITE, 0.3, 0, 5)
	local stamp = Kit.box(panel, 104, 358, 86, 86, CUT.White, 43)
	stamp.Rotation = -8
	make("UIStroke", { Color = CUT.Red, Thickness = 5 }, stamp)
	Kit.text(stamp, WORDS.Level, 0, 12, 86, 18, 15, CUT.Red, CENTER, Kit.COMIC)
	local level = Kit.text(stamp, "", 0, 28, 86, 44, 38, CUT.Red, CENTER, Kit.COMIC)
	local rank = Kit.text(panel, "", 206, 374, 240, 24, 18, CUT.Ink, nil, Kit.COMIC)
	local groove = Kit.box(panel, 206, 404, 246, 22, CUT.White, 11)
	make("UIStroke", { Color = CUT.Ink, Thickness = 3 }, groove)
	local fill = Kit.box(groove, 0, 0, 0, 22, CUT.Pine, 11)
	local gain = Kit.text(panel, "", 460, 396, 92, 36, 24, CUT.Pine, CENTER, Kit.COMIC)
	local fine = Kit.press(panel, WORDS.Fine, 582, 374, 160, 62, CUT.Leaf, CUT.Ink, 34, act.close, nil, -1)
	fine.key.Name = "Fine"
	fine.key:SetAttribute("Sfx", "")
	Kit.keys(gui, panel, { [Enum.KeyCode.ButtonB] = act.close })
	if Players.LocalPlayer then
		Ui.focus(panel, function()
			return fine.key
		end)
	end

	local drawn = 0
	local function drop(card: GuiObject, wait_: number, home: UDim2) -- swings in from above, one after the other
		if Ui.calm() then
			return
		end
		local mine, rest = drawn, card.Rotation
		card.Visible = false
		task.delay(wait_, function()
			if mine ~= drawn or not card.Parent then
				return
			end
			card.Position, card.Rotation, card.Visible = home - UDim2.fromOffset(0, 60), rest + 9, true
			act.sound("RewardPop")
			TweenService:Create(card, TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = home, Rotation = rest }):Play()
		end)
	end
	return {
		panel = panel, show = desk.show,
		draw = function(rows, before, now)
			drawn += 1
			line:ClearAllChildren()
			if #rows > 0 then
				act.sound("AwardReveal")
			end
			local step = math.min(206, (Kit.Wide - 8) / math.max(1, #rows))
			for i, row in rows do
				local award = Awards.Rows[row.award]
				local home = UDim2.fromOffset(middle + (i - (#rows + 1) / 2) * step, 84)
				local card = make("Frame", { Name = `Award{i}`, AnchorPoint = Vector2.new(0.5, 0), Position = home, Size = UDim2.fromOffset(WIDE, HIGH), BackgroundTransparency = 1, Rotation = TURN[i] }, line)
				Kit.piece(card, "Paper", 0, 0, WIDE, HIGH, Kit.WHITE, 0, 0, 5)
				local photo = Kit.box(card, 36, 16, 112, 104, CUT.White, 3)
				make("UIStroke", { Color = CUT.Ink, Transparency = 0.8, Thickness = 1.5 }, photo)
				local back = Kit.box(photo, 6, 6, 100, 82, hex("3A2C4F"), 2)
				make("ImageLabel", { Position = UDim2.fromOffset(9, 0), Size = UDim2.fromOffset(82, 82), BackgroundTransparency = 1, Image = if row.user > 0 then `rbxthumb://type=AvatarHeadShot&id={row.user}&w=150&h=150` else "" }, back)
				local peg = Kit.art(card, "Peg", WIDE / 2 - 9, -14, 19, 42)
				peg.ZIndex = 4
				Icons.award(card, row.award, UDim2.fromOffset(148, 106), 74).ZIndex = 3
				local name = Kit.marker(card, "", 14, 108, 106, 26, 16, CUT.Leaf)
				name.Text = row.name
				name.TextSize = Kit.size(row.name, 96, 17)
				local paint = Kit.art(card, "Strip", 12, 140, WIDE - 24, 56, PAINT[(i - 1) % #PAINT + 1])
				paint.Rotation = -1
				local head = Kit.text(card, award.name:upper(), 16, 140, WIDE - 32, 56, Kit.size(award.name, WIDE - 36, 21, 2), CUT.Ink, CENTER, Kit.COMIC)
				head.TextWrapped, head.TextTruncate, head.ZIndex = true, Enum.TextTruncate.None, 3
				local joke = Kit.text(card, award.line, 14, 200, WIDE - 28, 46, Kit.size(award.line, WIDE - 30, 15, 3), CUT.Ink, CENTER, Kit.PLAIN)
				joke.TextWrapped, joke.TextTruncate, joke.ZIndex = true, Enum.TextTruncate.None, 3
				drop(card, 0.25 + (i - 1) * 0.55, home)
			end

			local old, new = Levels.state(before), Levels.state(now)
			local up = new.level + new.stars > old.level + old.stars
			local promoted = new.rank > old.rank
			local function after()
				level.Text = tostring(new.level)
				rank.Text = if promoted then WORDS.Promoted:format(Levels.Ranks[new.rank].name:upper()) elseif up then WORDS.Up else Levels.Ranks[new.rank].name:upper()
				rank.TextSize = Kit.size(rank.Text, 236, 19)
				rank.TextColor3 = if up then CUT.Red else CUT.Ink
			end
			level.Text, rank.Text, rank.TextColor3 = tostring(old.level), Levels.Ranks[old.rank].name:upper(), CUT.Ink
			gain.Text = if now > before then `+{string.sub(Kit.money(now - before), 2)} XP` else ""
			gain.TextSize = Kit.size(gain.Text, 88, 22)
			local function share(state: any): UDim2
				return UDim2.fromScale(math.clamp(state.into / math.max(1, state.need), 0.05, 1), 1)
			end
			if Ui.calm() then
				after()
				fill.Size = share(new)
				return
			end
			local mine = drawn
			fill.Size = share(old)
			task.delay(0.6 + #rows * 0.55, function()
				if mine ~= drawn then
					return
				end
				local first = TweenService:Create(fill, TweenInfo.new(if up then 0.5 else 0.9, Enum.EasingStyle.Quad), { Size = if up then UDim2.fromScale(1, 1) else share(new) })
				first:Play()
				first.Completed:Wait()
				if mine ~= drawn then
					return
				end
				after()
				if up then
					act.sound(if promoted then "RankUp" else "LevelUp")
					fill.Size = UDim2.fromScale(0.05, 1)
					TweenService:Create(fill, TweenInfo.new(0.6, Enum.EasingStyle.Quad), { Size = share(new) }):Play()
					local scale = stamp:FindFirstChildWhichIsA("UIScale") or make("UIScale", {}, stamp)
					scale.Scale = 1.5
					TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
				end
			end)
		end,
	}
end

function AwardsView.example(gui: ScreenGui): View
	local view = AwardsView.new(gui, { close = function() end, sound = function() end })
	view.show(true)
	local crew = { { id = 1, name = "Pickle" }, { id = 156, name = "Waffle" }, { id = 261, name = "Mint" }, { id = 2, name = "Biscuit" } }
	view.draw(AwardsView.pick(crew, { ["1"] = { "Snacker" }, ["156"] = { "Butter" }, ["261"] = { "Sprinter" }, ["2"] = { "Breaker" } }), 2350, 2690)
	return view
end

return AwardsView
