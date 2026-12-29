--!strict
-- Writing the contract: your secret blanks with a dice for each, then the finished contract printed line by line.
-- Plain placeholder panels, like the rest of the HUD. The server checks every word again, see Desk.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Blanks = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Blanks"))
local Kit = require(Client:WaitForChild("Kit"))
local RunConfig = require(ReplicatedStorage.Run:WaitForChild("RunConfig"))
local RunText = require(ReplicatedStorage.Run:WaitForChild("RunText"))
local Sfx = require(Client:WaitForChild("Sfx"))
local State = require(Client:WaitForChild("State"))
local Ui = require(Client:WaitForChild("Ui"))

local WriteController = {}

local make, box, text, plate, button = Ui.make, Kit.box, Kit.text, Kit.plate, Kit.button
local RIGHT = Enum.TextXAlignment.Right
local CLICK = "rbxasset://sounds/volume_slider.ogg" -- comes with Roblox
local INK_RED = Color3.fromHex("A62222")
local HOME = UDim2.new(0.5, 0, 0, 86)
local random = Random.new()
local gui: ScreenGui
local handedIn = false -- for the form that is open now

-- The form ----------------------------------------------------------------------------------------------------
type Cell = { base: Frame, ask: TextLabel, field: TextBox, dice: TextButton, pips: { Frame }, blank: string? }
local form: Frame, back: Frame, hint: TextLabel, send: TextButton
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
		cell.field.Text = string.upper((Blanks.dice(cell.blank, random, cell.field.Text)))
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
	form = make("Frame", { Name = "Form", AnchorPoint = Vector2.new(0.5, 0), Position = HOME, Size = UDim2.fromOffset(640, 250), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, form)
	back = plate(form, 0, 0, 640, 250, Kit.PAPER)
	text(back, "FILL IN YOUR BLANKS", 18, 8, 330, 28, 24, Kit.CHARCOAL)
	hint = text(back, "", 340, 12, 282, 22, 15, Kit.SLATE, RIGHT, Kit.BOLD)
	for i = 1, #Blanks.Order do
		local base = box(back, 0, 0, 296, 78, Kit.PAPER)
		base.BackgroundTransparency = 1
		local field = make("TextBox", {
			Name = "Word", Position = UDim2.fromOffset(0, 24), Size = UDim2.fromOffset(228, 52), BackgroundColor3 = Kit.WHITE, TextColor3 = Kit.CHARCOAL, PlaceholderText = "one word", PlaceholderColor3 = Kit.SLATE:Lerp(Kit.WHITE, 0.35),
			Text = "", TextSize = 24, FontFace = Kit.HEAVY, ClearTextOnFocus = false, TextTruncate = Enum.TextTruncate.AtEnd,
		}, base)
		make("UICorner", { CornerRadius = UDim.new(0, 4) }, field)
		make("UIStroke", { Color = Kit.CHARCOAL, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, field)
		local cell: Cell
		local dice = button(base, "", 236, 24, 58, 58, Kit.YELLOW, Kit.CHARCOAL, 20, function()
			roll(cell)
		end);
		(dice.Parent :: Frame).Name = "Dice"
		local pips = {}
		for p = 1, 9 do
			pips[p] = box(dice, 13 + (p - 1) % 3 * 12, 10 + math.floor((p - 1) / 3) * 12, 8, 8, Kit.CHARCOAL, 4)
		end
		cell = { base = base, ask = text(base, "", 2, 0, 290, 22, 16, Kit.SLATE), field = field, dice = dice, pips = pips, blank = nil }
		face(cell, 5)
		cells[i] = cell
		-- One word: a space ends it. The rest of a sentence never even shows up.
		field:GetPropertyChangedSignal("Text"):Connect(function()
			local typed = field.Text
			local word = Blanks.clean(typed)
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
	send = button(back, "HAND IT IN", 170, 0, 300, 58, Kit.MINT, Kit.CHARCOAL, 24, hand)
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
			cell.blank, cell.base.Visible, cell.field.Text = blank, blank ~= nil, ""
			if blank then
				cell.ask.Text = Blanks.Say[blank].ask
				cell.base.Position = UDim2.fromOffset(if #list == 1 then 172 else 18 + (i - 1) % 2 * 308, 44 + math.floor((i - 1) / 2) * 86)
			end
		end
		local height = 44 + math.ceil(#list / 2) * 86 + 74
		form.Size, back.Size = UDim2.fromOffset(640, height), UDim2.fromOffset(640, height);
		(back:FindFirstChild("Face") :: Frame).Size = UDim2.fromOffset(640, height - 6);
		(send.Parent :: Frame).Position = UDim2.fromOffset(170, height - 74)
		if key and #list > 0 and UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
			GuiService.SelectedObject = cells[1].dice
		elseif not key and GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(form) then
			GuiService.SelectedObject = nil
		end
	end
	local done = handedIn or sent
	hint.Text = if #Players:GetPlayers() > 1 then "One word each. Keep it secret." else "One word each. The dice helps."
	Ui.show(form, HOME, #list > 0 and not done, Vector2.new(0, -14))
end

-- The finished contract ---------------------------------------------------------------------------------------
type Row = { base: Frame, lead: TextLabel, word: TextLabel, note: TextLabel, by: TextLabel, strike: Frame }
local paper: Frame, sheetBack: Frame, pay: TextLabel, skip: TextButton
local rows: { Row } = {}
local printed = 0

local function buildPaper()
	paper = make("Frame", { Name = "Paper", AnchorPoint = Vector2.new(0.5, 0), Position = HOME, Size = UDim2.fromOffset(640, 330), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, paper)
	sheetBack = plate(paper, 0, 0, 640, 330, Kit.PAPER)
	for i = 1, #Blanks.Order + 2 do
		local base = box(sheetBack, 18, 10 + (i - 1) * 46, 604, 44, Kit.PAPER)
		base.BackgroundTransparency = 1
		local row = {
			base = base, lead = text(base, "", 0, 1, 172, 28, 18, Kit.SLATE, RIGHT), word = text(base, "", 184, 0, 250, 28, 27, Kit.CHARCOAL),
			note = text(base, "", 184, 26, 420, 17, 14, INK_RED, nil, Kit.BOLD), by = text(base, "", 424, 5, 176, 20, 14, Kit.SLATE, RIGHT, Kit.BOLD), strike = box(base, 184, 14, 10, 3, INK_RED),
		}
		rows[i] = row
	end
	pay = text(sheetBack, "", 24, 0, 400, 40, 22, Kit.CHARCOAL)
	skip = button(sheetBack, "SKIP", 470, 0, 152, 50, Kit.YELLOW, Kit.CHARCOAL, 20, function()
		State.ask("Vote", "Skip")
	end)
end

local function writeRow(row: Row, line: any, index: number, seed: number)
	local twist = RunText.Twists[line.id]
	if line.blank == "Office" then
		row.lead.Text, row.word.Text, row.note.Text = "HEAD OFFICE ADDS:", twist.name, twist.tip
	else
		row.lead.Text, row.word.Text = Blanks.lead(line.blank, line.word), line.word
		if twist then
			row.note.Text = `{if line.swap then RunText.NoSuchProblem .. " " elseif line.near then "Close to: " else ""}{twist.name}. {twist.tip}`
		elseif line.swap then
			row.note.Text = string.format(RunText.Substitutes[(seed + index) % #RunText.Substitutes + 1], RunText.name(line.id):lower())
		elseif line.near then
			row.note.Text = string.format(RunText.Near[(seed + index) % #RunText.Near + 1], RunText.name(line.id):lower())
		else
			row.note.Text = ""
		end
		if line.fit and not line.swap and (not line.near or line.fit == "Swap") then -- it had to be made to fit
			row.note.Text = if twist then `{RunText.NoSuchPlace} {twist.name}. {twist.tip}` else string.format(RunText.Fits[line.fit], RunText.name(line.id):lower())
		end
	end
	row.note.TextColor3 = if line.swap or line.fit or line.blank == "Office" then INK_RED else Color3.fromHex("17694A")
	row.by.Text = if line.by then `by {line.by}` elseif line.blank == "Office" then "" else "by the dice"
	row.strike.Visible = line.swap == true or line.fit == "Swap"
	row.strike.Size = UDim2.fromOffset(row.word.TextBounds.X / math.max(0.1, (paper:FindFirstChildOfClass("UIScale") :: UIScale).Scale) + 4, 3)
end

local function drawPaper()
	local sheet = State.list("Sheet")
	local on = State.get("Phase") == "Reveal" and sheet ~= nil and sheet.lines ~= nil
	if on ~= paper.Visible then
		printed = 0
		if on then
			local top = 14 + #sheet.lines * 46
			paper.Size, sheetBack.Size = UDim2.fromOffset(640, top + 64), UDim2.fromOffset(640, top + 64);
			(sheetBack:FindFirstChild("Face") :: Frame).Size = UDim2.fromOffset(640, top + 58)
			pay.Position, (skip.Parent :: Frame).Position = UDim2.fromOffset(24, top + 8), UDim2.fromOffset(470, top + 2)
			pay.Text = `Pays {RunText.money(sheet.pay)}  ·  Depth {sheet.depth}`
			for i, row in rows do
				row.base.Visible = false
				if sheet.lines[i] then
					writeRow(row, sheet.lines[i], i, sheet.seed)
				end
			end
			if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
				GuiService.SelectedObject = skip
			end
		elseif GuiService.SelectedObject == skip then
			GuiService.SelectedObject = nil
		end
		Ui.show(paper, HOME, on, Vector2.new(0, -14))
	end
	if not on then
		return
	end
	local left = State.left() or 0
	local upTo = if State.get("Shown") then #sheet.lines else math.clamp(#sheet.lines - math.ceil((left - RunConfig.RevealRest) / RunConfig.RevealStep) + 1, 1, #sheet.lines)
	while printed < upTo do
		printed += 1
		rows[printed].base.Visible = true
		writeRow(rows[printed], sheet.lines[printed], printed, sheet.seed) -- again, now that its width is known
		Sfx.play(CLICK, if printed == upTo then 1 else 0.4, if sheet.lines[printed].blank == "Office" then 0.5 else 0.9)
	end
	-- Nothing left to skip once it is all there.
	local base = skip.Parent :: Frame
	if base.Visible and printed == #sheet.lines and GuiService.SelectedObject == skip then
		GuiService.SelectedObject = nil
	end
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
		local bottom = field.AbsolutePosition.Y + field.AbsoluteSize.Y + (HOME.Y.Offset - form.Position.Y.Offset)
		up = math.max(0, bottom + 10 - UserInputService.OnScreenKeyboardPosition.Y)
	end
	form.Position = HOME - UDim2.fromOffset(0, up)
end

function WriteController.Start()
	gui = Kit.gui("RunPaper", 6)
	buildForm()
	buildPaper()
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
