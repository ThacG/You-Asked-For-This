--!strict
-- Writing the contract: your secret blanks with a dice for each, then the finished contract printed line by line.
-- A clipboard and a printer, after assets/previews/Concept_Paper_A.jpg. The server checks every word again, see Desk.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Advice = require(Client:WaitForChild("Advice"))
local Blanks = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Blanks"))
local Hardware = require(Client:WaitForChild("Hardware"))
local Kit = require(Client:WaitForChild("Kit"))
local Difficulty = require(ReplicatedStorage.Run:WaitForChild("Difficulty"))
local Objectives = require(ReplicatedStorage.Run:WaitForChild("Objectives"))
local RunConfig = require(ReplicatedStorage.Run:WaitForChild("RunConfig"))
local RunText = require(ReplicatedStorage.Run:WaitForChild("RunText"))
local Sfx = require(Client:WaitForChild("Sfx"))
local State = require(Client:WaitForChild("State"))
local Training = require(ReplicatedStorage.Run:WaitForChild("Training"))
local Ui = require(Client:WaitForChild("Ui"))

local WriteController = {}

local make, box, text, button = Ui.make, Kit.box, Kit.text, Kit.button
local RIGHT = Enum.TextXAlignment.Right
local CLICK = "rbxasset://sounds/volume_slider.ogg" -- comes with Roblox
local INK_RED = Color3.fromHex("A62222")
local gui: ScreenGui
-- Below the clock, whose size follows the screen.
local function home(): UDim2
	return UDim2.new(0.5, 0, 0, 8 + 91 * (gui:FindFirstChildWhichIsA("UIScale", true) :: UIScale).Scale)
end
local random = Random.new()
local handedIn = false -- for the form that is open now

-- The form ----------------------------------------------------------------------------------------------------
type Cell = { base: Frame, ask: TextLabel, field: TextBox, dice: TextButton, pips: { Frame }, blank: string? }
local form: Frame, board: Frame, back: Frame, hint: TextLabel, send: TextButton
local cells: { Cell } = {}
local PIPS = { { 5 }, { 1, 9 }, { 1, 5, 9 }, { 1, 3, 7, 9 }, { 1, 3, 5, 7, 9 }, { 1, 3, 4, 6, 7, 9 } } -- places on a 3 x 3 grid
local focusNext: (Cell) -> ()

local function face(cell: Cell, number: number)
	for i, pip in cell.pips do
		pip.Visible = table.find(PIPS[number], i) ~= nil
	end
end

local function roll(cell: Cell)
	if cell.blank and not handedIn then
		cell.field:ReleaseFocus()
		cell.field.Text = string.upper(if State.get("Mode") == "Training" then Training.dice(cell.blank, Blanks.Things[cell.blank], random, cell.field.Text) else (Blanks.dice(cell.blank, random, cell.field.Text)))
		face(cell, random:NextInteger(1, 6))
		Sfx.play(CLICK, 0.7, 1.5)
	end
end

local function hand()
	if handedIn or State.get("Phase") ~= "Write" then
		return
	end
	handedIn = true
	local words = {}
	for _, cell in cells do
		if cell.blank then
			cell.field:ReleaseFocus()
			words[cell.blank] = cell.field.Text
		end
	end
	State.ask("Write", words)
	Sfx.play(CLICK, 1, 0.7)
end

local function buildForm()
	form = make("Frame", { Name = "Form", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(660, 268), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, form)
	board = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Hardware.STEEL_DARK:Lerp(Hardware.STEEL, 0.4) }, form)
	make("UICorner", { CornerRadius = UDim.new(0, 12) }, board)
	make("UIStroke", { Color = Hardware.INK, Thickness = 3 }, board)
	for i, at in { { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } } do
		local corner = make("Frame", { AnchorPoint = Vector2.new(at[1], at[2]), Position = UDim2.new(at[1], at[1] * 6 - 3, at[2], at[2] * 6 - 3), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = Hardware.STEEL }, board)
		make("UICorner", { CornerRadius = UDim.new(0, 7) }, corner)
		make("UIStroke", { Color = Hardware.INK, Thickness = 2 }, corner)
		Hardware.screw(corner, UDim2.fromScale(0.5, 0.5), 11, i * 40, 1)
	end
	local under = make("Frame", { Position = UDim2.fromOffset(15, 11), Size = UDim2.new(1, -28, 1, -20), Rotation = 0.6, BackgroundColor3 = Kit.IVORY:Lerp(Hardware.INK, 0.14) }, form) -- the sheets below
	make("UIStroke", { Color = Hardware.INK, Thickness = 1.5 }, under)
	back = Hardware.paper(form, 14, 9, 632, 250)
	back.Size = UDim2.new(1, -28, 1, -18)
	Hardware.clip(back, 316, 4, 92, Kit.YELLOW)
	text(back, "FILL IN YOUR BLANKS", 16, 6, 250, 28, 23, Hardware.INK).ZIndex = 4
	hint = text(back, "", 370, 9, 246, 22, 15, Kit.SLATE, RIGHT, Kit.BOLD)
	hint.ZIndex = 4
	for i = 1, #Blanks.Order do
		local base = box(back, 0, 0, 296, 74, Kit.PAPER)
		base.BackgroundTransparency, base.ZIndex = 1, 4
		local field = make("TextBox", {
			Name = "Word", Position = UDim2.fromOffset(0, 20), Size = UDim2.fromOffset(228, 44), BackgroundColor3 = Kit.WHITE, TextColor3 = Kit.CHARCOAL, PlaceholderText = "one word", PlaceholderColor3 = Kit.SLATE:Lerp(Kit.WHITE, 0.35),
			Text = "", TextSize = 24, FontFace = Kit.HEAVY, ClearTextOnFocus = false, TextTruncate = Enum.TextTruncate.AtEnd,
		}, base)
		make("UICorner", { CornerRadius = UDim.new(0, 4) }, field)
		make("UIStroke", { Color = Hardware.INK, Thickness = 2.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, field)
		local cell: Cell
		local dice = button(base, "", 240, 18, 50, 50, Kit.YELLOW, Kit.CHARCOAL, 20, function()
			roll(cell)
		end);
		(dice.Parent :: Frame).Name = "Dice"
		dice:SetAttribute("Sfx", "") -- it rattles by itself, see roll
		local pips = {}
		for p = 1, 9 do
			pips[p] = box(dice, 9 + (p - 1) % 3 * 12, 6 + math.floor((p - 1) / 3) * 12, 8, 8, Hardware.INK, 4)
		end
		cell = { base = base, ask = text(base, "", 2, 0, 290, 20, 16, Kit.SLATE), field = field, dice = dice, pips = pips, blank = nil }
		face(cell, 5)
		cells[i] = cell
		-- One word: a space ends it, except after the size of a monster. The rest of a sentence never even shows up.
		field:GetPropertyChangedSignal("Text"):Connect(function()
			local typed = field.Text
			local word = Blanks.clean(typed, cell.blank)
			if word ~= typed then
				field.Text = word
			end
		end)
		field.FocusLost:Connect(function(enter)
			if enter then
				focusNext(cell)
			end
		end)
	end
	send = button(back, "HAND IT IN", 176, 0, 280, 50, Kit.MINT, Hardware.INK, 24, hand);
	(send.Parent :: Frame).ZIndex = 4
	send:SetAttribute("Sfx", "") -- see hand
end

-- Enter goes to the next empty blank, or hands the form in.
function focusNext(from: Cell)
	for _, cell in cells do
		if cell ~= from and cell.blank and cell.field.Text == "" then
			cell.field:CaptureFocus()
			return
		end
	end
	hand()
end

local function mine(writing: any): { string }
	local list = {}
	for _, blank in Blanks.Order do
		if writing.asks[blank] == Players.LocalPlayer.UserId then
			table.insert(list, blank)
		end
	end
	return list
end

local shownFor: string?
local function drawForm()
	local writing = State.get("Phase") == "Write" and State.list("Writing") or nil
	local list = if writing and writing.open then mine(writing) else {}
	local sent = writing ~= nil and table.find(writing.sent, Players.LocalPlayer.UserId) ~= nil
	local key = if writing and writing.open then `{State.get("RunId")}/{State.get("Depth")}/{table.concat(list, "+")}` else nil
	if key ~= shownFor then -- a new contract, a new form
		shownFor, handedIn = key, false
		for i, cell in cells do
			local blank = list[i]
			cell.blank, cell.base.Visible, cell.field.Text = blank, blank ~= nil, if blank and State.get("Mode") == "Training" then Training.Suggest[blank] else "" -- on the first day something stands there already
			if blank then
				cell.ask.Text = Blanks.Say[blank].ask
				cell.base.Position = UDim2.fromOffset(if #list == 1 then 168 else 16 + (i - 1) % 2 * 306, 34 + math.floor((i - 1) / 2) * 70)
			end
		end
		local height = 34 + math.ceil(#list / 2) * 70 + 58
		form.Size = UDim2.fromOffset(660, height + 16);
		(send.Parent :: Frame).Position = UDim2.fromOffset(176, height - 57)
	end
	local done = handedIn or sent
	hint.Text = if #Players:GetPlayers() > 1 then "One word each. Keep it secret." else "One word each. The dice helps."
	Ui.show(form, home(), #list > 0 and not done, Vector2.new(0, -14))
	game:GetService("ProximityPromptService").Enabled = not form.Visible and State.get("Phase") ~= "Excuse" -- nothing to press behind the form, this one or the excuse
end

-- The finished contract ---------------------------------------------------------------------------------------
type Row = { base: Frame, lead: TextLabel, word: TextLabel, note: TextLabel, by: TextLabel, strike: Frame, stamp: Frame, hard: TextLabel }
local paper: Frame, slip: Frame, foot: Frame, pay: TextLabel, depthText: TextLabel, hardText: TextLabel, skip: TextButton
local LINE = 39 -- the height of one printed line
local SMALL = 21 -- and of two short ones side by side
local ROOM = 2 -- this many extra lines from head office are printed in full. More of them share their lines, so that the paper still fits a phone
local MOST = #Blanks.Order + RunConfig.MostTwists + RunConfig.MostCompany
local extraNote: TextLabel
local rows: { Row } = {}
local printed = 0
local rings: { Frame } = {} -- around two words that do not belong together

local function buildPaper()
	paper = make("Frame", { Name = "Paper", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(680, 340), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, paper)
	local machine = Hardware.steel(paper, 0, 0, 680, 50, 12)
	local rail = box(machine, 34, 22, 612, 20, Kit.IVORY:Lerp(Hardware.INK, 0.15), 10)
	make("UIStroke", { Color = Hardware.INK, Thickness = 2 }, rail)
	box(rail, 8, 8, 596, 12, Hardware.INK, 5)
	slip = Hardware.paper(paper, 46, 38, 588, 10, 34, false)
	slip.ZIndex, slip.ClipsDescendants = 3, false
	for i = 1, MOST do
		local base = box(slip, 14, 8 + (i - 1) * LINE, 560, LINE - 2, Kit.PAPER)
		base.BackgroundTransparency, base.ZIndex = 1, 4
		local row = {
			base = base, lead = text(base, "", 0, 1, 146, 24, 16, Kit.SLATE, RIGHT), word = text(base, "", 156, 0, 220, 26, 25, Hardware.INK),
			note = text(base, "", 156, 22, 404, 17, 14, INK_RED, nil, Kit.BOLD), by = text(base, "", 438, 4, 122, 18, 14, Kit.SLATE, RIGHT, Kit.BOLD), strike = box(base, 156, 12, 10, 3, INK_RED),
			hard = text(base, "", 0, 22, 146, 17, 14, Kit.SLATE, RIGHT, Kit.BOLD),
			stamp = make("Frame", { Name = "Danger", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(300, 13), Size = UDim2.fromOffset(21, 21), Rotation = 12, BackgroundTransparency = 1, Visible = false }, base),
		}
		rows[i] = row
	end
	for _, row in rows do
		make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, row.stamp)
		make("UIStroke", { Color = INK_RED, Thickness = 2.5 }, row.stamp)
		Hardware.icon(row.stamp, "Bang", UDim2.fromScale(0.5, 0.5), 13, INK_RED)
	end
	foot = box(slip, 14, 0, 560, 56, Kit.IVORY)
	foot.BackgroundTransparency, foot.ZIndex = 1, 4
	for dash = 0, 46 do -- cut here
		box(foot, dash * 12, 2, 7, 2, Kit.SLATE)
	end
	pay = text(foot, "", 6, 11, 170, 36, 25, Hardware.INK)
	extraNote = text(slip, "", 120, 60, 348, 64, 27, INK_RED, Enum.TextXAlignment.Center) -- stamped across the slip, only when a contract brings one
	extraNote.Rotation, extraNote.ZIndex, extraNote.TextWrapped, extraNote.TextTruncate = -7, 9, true, Enum.TextTruncate.None
	local depthBox = box(foot, 180, 12, 112, 34, Kit.YELLOW, 6)
	make("UIStroke", { Color = Hardware.INK, Thickness = 2 }, depthBox)
	depthText = text(depthBox, "", 0, 0, 112, 34, 21, Hardware.INK, Enum.TextXAlignment.Center)
	local hardBox = box(foot, 300, 12, 114, 34, Kit.PAPER, 6)
	make("UIStroke", { Color = Hardware.INK, Thickness = 2 }, hardBox)
	hardText = text(hardBox, "", 0, 0, 114, 34, 19, Hardware.INK, Enum.TextXAlignment.Center)
	skip = button(foot, "SKIP", 422, 7, 138, 45, Kit.YELLOW, Hardware.INK, 20, function()
		State.ask("Vote", "Skip")
	end)
end

-- Where line i stands: x, y, whether it is a short one, and where the paper ends below it.
local function spot(lines: { any }, i: number): (number, number, boolean, number)
	local own = #Blanks.Order
	if i <= own or #lines - own <= ROOM then
		return 14, 8 + (i - 1) * LINE, false, 10 + i * LINE
	end
	local at = 0
	for n = own + 1, i do
		if lines[n].clash and at % 2 == 1 then at += 1 end
		if n < i then at += if lines[n].clash then 2 else 1 end
	end
	local y = 8 + own * LINE + at // 2 * SMALL
	return 14 + at % 2 * 282, y, true, y + SMALL + 2
end

-- The same row prints a line in full or a short one, because every contract uses it again.
local function shape(row: Row, x: number, y: number, short: boolean)
	row.base.Position, row.base.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(if short then 278 else 560, if short then SMALL else LINE - 2)
	row.lead.Size, row.lead.TextSize = UDim2.fromOffset(if short then 92 else 146, if short then SMALL else 24), if short then 13 else 16
	row.word.Position, row.word.Size, row.word.TextSize = UDim2.fromOffset(if short then 100 else 156, 0), UDim2.fromOffset(if short then 146 else 220, if short then SMALL else 26), if short then 17 else 25
	row.word.TextColor3 = if short then INK_RED else Hardware.INK
	row.note.TextScaled, row.note.TextWrapped, row.note.TextTruncate = false, false, Enum.TextTruncate.AtEnd
	row.word.TextScaled = false
	row.note.Position, row.note.Size = UDim2.fromOffset(156, 22), UDim2.fromOffset(404, 17)
	row.note.Visible, row.by.Visible = not short, not short
	row.hard.Position, row.hard.Size = UDim2.fromOffset(if short then 248 else 0, if short then 0 else 22), UDim2.fromOffset(if short then 28 else 146, if short then SMALL else 17)
end

local function writeRow(row: Row, line: any, index: number, seed: number, short: boolean)
	if line.lead then -- it brings its own words, all of them
		row.lead.Text, row.word.Text, row.note.Text, row.by.Text, row.hard.Text = line.lead, line.word or "", line.note or "", "", ""
		row.lead.Size = UDim2.fromOffset(146, 24)
		row.note.TextColor3 = Kit.SLATE
		row.strike.Visible, row.stamp.Visible = line.swap == true, false -- crossed out by hand, and the note says what it is now
		row.strike.Size = UDim2.fromOffset(row.word.TextBounds.X / math.max(0.1, (paper:FindFirstChildOfClass("UIScale") :: UIScale).Scale) + 4, 3)
		return
	end
	local twist = RunText.Twists[line.id]
	local task = if line.task then Objectives.row(line.task) else nil
	if line.blank == "Office" then
		row.lead.Text, row.word.Text, row.note.Text = if short then "PROBLEM:" else "HEAD OFFICE ADDS:", twist.name, twist.tip
	elseif line.blank == "Company" then
		local name = RunText.name(line.id):upper()
		row.lead.Text, row.word.Text = if short then "MONSTER:" else Blanks.lead("Monster", name, "AND ALSO", true), name
		row.note.Text = "It heard there was work."
	else
		row.lead.Text, row.word.Text = if task then Blanks.lead(line.blank, line.word, task.lead, task.some) else Blanks.lead(line.blank, line.word), line.word
		if line.size and line.size ~= "Usual" and line.fit ~= "Swap" then
			row.lead.Text, row.word.Text = Blanks.lead(line.blank, line.size), string.upper(`{line.size} {line.word}`)
		end
		if twist then
			row.note.Text = `{if line.swap then RunText.NoSuchProblem .. " " elseif line.near then "Close to: " else ""}{twist.name}. {twist.tip}`
		elseif line.swap then
			row.note.Text = RunText.with(RunText.Substitutes[(seed + index) % #RunText.Substitutes + 1], line.id)
		elseif line.near then
			row.note.Text = RunText.with(RunText.Near[(seed + index) % #RunText.Near + 1], line.id)
		else
			row.note.Text = if task then task.line else ""
		end
		if line.fit and not line.swap and (not line.near or line.fit == "Swap") then -- it had to be made to fit
			row.note.Text = if twist then `{RunText.NoSuchPlace} {twist.name}. {twist.tip}` else RunText.with(RunText.Fits[line.fit], line.id)
		end
	end
	if line.say then -- a word of head office about this one word
		row.note.Text = line.say
	end
	if line.clash and twist then
		row.note.Visible, row.note.TextScaled, row.note.TextWrapped = true, true, true
		row.note.TextTruncate = Enum.TextTruncate.None
		row.note.Text = (if line.swap or line.near then twist.name .. ". " else "") .. RunText.problem(line.id, line.clash)
		if short then
			row.base.Size = UDim2.fromOffset(560, SMALL)
			row.lead.Text, row.word.Text, row.word.TextScaled = "", twist.name, true
			row.word.Position, row.word.Size = UDim2.fromOffset(0, 0), UDim2.fromOffset(128, SMALL)
			row.note.Position, row.note.Size = UDim2.fromOffset(132, 0), UDim2.fromOffset(394, SMALL)
			row.hard.Position = UDim2.fromOffset(530, 0)
		else
			row.note.Position, row.note.Size = UDim2.fromOffset(156, 20), UDim2.fromOffset(404, LINE - 21)
		end
	end
	local office = line.blank == "Office" or line.blank == "Company"
	row.note.TextColor3 = if line.swap or line.fit or line.say or office then INK_RED else Color3.fromHex("17694A")
	local of = line.hard or 1 -- how hard this word is, as a number and as a word, so that nothing depends on the colour
	row.hard.Text = if short then `{of}` else `{Difficulty.word(of)} {of}/10`
	row.hard.TextColor3 = if of < 6.5 then Kit.SLATE else INK_RED
	row.by.Text = if line.by then `by {line.by}` elseif office then "" else "by the dice"
	row.strike.Visible = line.swap == true or line.fit == "Swap"
	local wide = row.word.TextBounds.X / math.max(0.1, (paper:FindFirstChildOfClass("UIScale") :: UIScale).Scale)
	row.strike.Size = UDim2.fromOffset(wide + 4, 3)
	row.stamp.Visible = line.blank == "Monster" or (line.blank == "Company" and not short)
	row.stamp.Position = UDim2.fromOffset(156 + math.min(wide, 200) + 10, 11)
end

local function drawPaper()
	local sheet = State.list("Sheet")
	local on = State.get("Phase") == "Reveal" and sheet ~= nil and sheet.lines ~= nil
	if on ~= paper.Visible then
		printed = 0
		for _, ring in rings do
			ring:Destroy()
		end
		table.clear(rings)
		if on then
			slip.Size = UDim2.fromOffset(588, 10)
			foot.Position = UDim2.fromOffset(14, (select(4, spot(sheet.lines, #sheet.lines))))
			pay.Text, depthText.Text = `PAYS {RunText.money(sheet.pay)}`, `DEPTH {sheet.depth}`
			hardText.Text = if sheet.extra then "-" else `{Difficulty.word(sheet.hard or 1)} {sheet.hard or 1}`
			extraNote.Text = ""
			foot.Visible = false
			for i, row in rows do
				row.base.Visible = false
				if sheet.lines[i] then
					local x, y, short = spot(sheet.lines, i)
					shape(row, x, y, short)
					writeRow(row, sheet.lines[i], i, sheet.seed, short)
				end
			end
		end
		Ui.show(paper, UDim2.new(0.5, 0, 0, 8), on, Vector2.new(0, -14))
	end
	if not on then
		return
	end
	local left = State.left() or 0
	local upTo = if State.get("Shown") then #sheet.lines else math.clamp(#sheet.lines - math.ceil((left - RunConfig.RevealRest) / RunConfig.RevealStep) + 1, 1, #sheet.lines)
	while printed < upTo do
		printed += 1
		rows[printed].base.Visible = true
		foot.Visible = true -- the slip comes out line by line, with its lower edge ahead of the words
		local _, _, short, below = spot(sheet.lines, printed)
		foot.Position = UDim2.fromOffset(14, below)
		local size = UDim2.fromOffset(588, below + 56)
		if Ui.calm() then
			slip.Size = size
		else
			game:GetService("TweenService"):Create(slip, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = size }):Play()
		end
		writeRow(rows[printed], sheet.lines[printed], printed, sheet.seed, short) -- again, now that its width is known
		Sfx.play(CLICK, if printed == upTo then 1 else 0.4, if sheet.lines[printed].blank == "Office" then 0.5 else 0.9)
	end
	if sheet.pair and printed == #sheet.lines and #rings == 0 and left <= RunConfig.RevealRest - (if State.get("Shown") then 0 else 0.45) then -- first the two words, then what head office thinks of it
		for i, line in sheet.lines do
			if i <= #Blanks.Order and table.find(sheet.pair.blanks, line.blank) then
				local wide = math.min(220, rows[i].word.TextBounds.X / math.max(0.1, (paper:FindFirstChildOfClass("UIScale") :: UIScale).Scale))
				table.insert(rings, Advice.ring(rows[i].base, rows[i].word.Position.X.Offset, 0, wide, 26))
			end
		end
		Sfx.play(CLICK, 0.8, 0.7)
	end
	if sheet.stamp and printed == #sheet.lines and extraNote.Text == "" and left <= RunConfig.RevealRest - (if State.get("Shown") then 0 else 0.9) then -- a word of its own, after a moment of silence
		extraNote.Text = sheet.stamp
		extraNote.Visible = true
		Sfx.play(CLICK, 1, 0.5)
	end
	-- Nothing left to skip once it is all there.
	local base = skip.Parent :: Frame
	base.Visible = printed < #sheet.lines
	local skips, here = 0, 0
	for _, mate in State.list("Crew") or {} do
		here += if mate.here then 1 else 0
		skips += if mate.vote == "Skip" then 1 else 0
	end
	skip.Text = if here > 1 then `SKIP {skips}/{math.floor(here / 2) + 1}` else "SKIP"
end

-- A keyboard on the screen covers the lower half, so the form moves up until the blank being typed in can be seen.
local function dodgeKeyboard()
	local up = 0
	local field = UserInputService:GetFocusedTextBox()
	if UserInputService.OnScreenKeyboardVisible and field and field:IsDescendantOf(form) then
		local bottom = field.AbsolutePosition.Y + field.AbsoluteSize.Y + (home().Y.Offset - form.Position.Y.Offset)
		up = math.max(0, bottom + 10 - UserInputService.OnScreenKeyboardPosition.Y)
	end
	form.Position = home() - UDim2.fromOffset(0, up)
end

function WriteController.Start()
	gui = Kit.gui("RunPaper", 6)
	buildForm()
	buildPaper()
	Ui.focus(form, function()
		return cells[1].dice
	end)
	Ui.focus(skip.Parent :: Frame, function()
		return if paper.Visible then skip else nil
	end)
	State.on({ "Phase", "Writing", "Depth", "Sheet", "Crew" }, function()
		drawForm()
		drawPaper()
	end)
	UserInputService:GetPropertyChangedSignal("OnScreenKeyboardVisible"):Connect(dodgeKeyboard)
	UserInputService:GetPropertyChangedSignal("OnScreenKeyboardPosition"):Connect(dodgeKeyboard)
	UserInputService.TextBoxFocused:Connect(dodgeKeyboard)
	while true do
		local phase = State.get("Phase")
		if phase == "Write" and form.Visible and (State.left() or 99) < 0.3 then
			hand() -- whatever stands there now
			drawForm()
		elseif phase == "Reveal" then
			drawPaper()
		end
		task.wait(0.1)
	end
end

return WriteController
