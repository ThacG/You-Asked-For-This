--!strict
-- The red pen on the screen: its glint in the distance, the contract unfolded in the hand of whoever writes, and the corrected contract that
-- everybody sees. Paper and clip as on the contract form, after assets/previews/Concept_Paper_A.jpg. The server decides, see PenService.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Advice = require(Client:WaitForChild("Advice"))
local Blanks = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Blanks"))
local Difficulty = require(ReplicatedStorage.Run:WaitForChild("Difficulty"))
local Hardware = require(Client:WaitForChild("Hardware"))
local Kit = require(Client:WaitForChild("Kit"))
local Pen = require(ReplicatedStorage.Run:WaitForChild("Pen"))
local RunText = require(ReplicatedStorage.Run:WaitForChild("RunText"))
local Sfx = require(Client:WaitForChild("Sfx"))
local State = require(Client:WaitForChild("State"))
local Ui = require(Client:WaitForChild("Ui"))

local PenController = {}

local make, box, text, button = Ui.make, Kit.box, Kit.text, Kit.button
local RIGHT, CENTER = Enum.TextXAlignment.Right, Enum.TextXAlignment.Center
local CLICK = "rbxasset://sounds/volume_slider.ogg" -- comes with Roblox
local INK_RED = Color3.fromHex("A62222")
local GLINT = Color3.fromHex("FF3B30")
-- Stand-ins until the pen has sounds of its own.
local SOUNDS = { Open = "PageFlip1", Cross = "ErrorRip", Word = "ContractStamp" }
local LINE, WORD = 42, 168 -- the height of one line, and where its word begins
local ROOM = 190 -- how wide an old word may get before it ends in dots

local gui: ScreenGui
local form: Frame, slip: Frame
-- Below the clock, whose size follows the screen.
local function home(): UDim2
	return UDim2.new(0.5, 0, 0, 8 + 91 * (form:FindFirstChildOfClass("UIScale") :: UIScale).Scale)
end

-- One sheet on a dark board with a clip, w x h.
local function sheetOf(name: string, w: number, h: number): (Frame, Frame)
	local base = make("Frame", { Name = name, AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, base)
	local under = make("Frame", { Position = UDim2.fromOffset(5, 6), Size = UDim2.new(1, -8, 1, -8), Rotation = 0.6, BackgroundColor3 = Kit.IVORY:Lerp(Hardware.INK, 0.14) }, base)
	make("UIStroke", { Color = Hardware.INK, Thickness = 1.5 }, under)
	local back = Hardware.paper(base, 4, 4, w - 8, h - 8)
	Hardware.clip(back, (w - 8) / 2, 4, 92, Kit.RED)
	return base, back
end

type Row = { base: Frame, lead: TextLabel, word: TextLabel, strike: Frame }
local function rowOf(parent: Frame, y: number): Row
	local base = box(parent, 12, y, 620, LINE, Kit.PAPER)
	base.BackgroundTransparency, base.ZIndex = 1, 4
	local row = { base = base, lead = text(base, "", 0, 0, WORD - 10, LINE, 17, Kit.SLATE, RIGHT), word = text(base, "", WORD, 0, 300, LINE, 25, Hardware.INK), strike = box(base, WORD - 4, LINE / 2, 10, 4, INK_RED, 2) }
	row.strike.Visible, row.strike.ZIndex = false, 3
	return row
end

-- How wide a printed word is, in the measure of the design.
local function wide(label: TextLabel, panel: Frame): number
	return math.min(label.TextBounds.X / math.max(0.1, (panel:FindFirstChildOfClass("UIScale") :: UIScale).Scale), label.Size.X.Offset)
end

-- The red line through a word. It is drawn from left to right, or simply there with reduced motion.
local function cross(row: Row, panel: Frame)
	local full = UDim2.fromOffset(wide(row.word, panel) + 10, 4)
	row.strike.Visible, row.strike.Rotation = true, -1.5
	if Ui.calm() then
		row.strike.Size = full
	else
		row.strike.Size = UDim2.fromOffset(2, 4)
		TweenService:Create(row.strike, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = full }):Play()
	end
end

local function lineOf(blank: string): any
	local sheet = State.list("Sheet")
	for _, line in sheet and sheet.lines or {} do
		if line.blank == blank then
			return line
		end
	end
	return nil
end

-- What a line says: its first words and its word. An old contract word may have been written with a size.
local function says(line: any): (string, string)
	local word = line.word
	if not word or word == "" then
		word = RunText.name(line.id):upper()
	end
	if line.size and line.size ~= "Usual" and line.fit ~= "Swap" then
		return Blanks.lead(line.blank, line.size), string.upper(`{line.size} {word}`)
	end
	return Blanks.lead(line.blank, word), word
end

-- The contract in the hand -------------------------------------------------------------------------------------
type Choice = Row & { blank: string, press: TextButton, ring: UIStroke }
local choices: { Choice } = {}
local field: TextBox, timer: TextLabel, hint: TextLabel, send: TextButton, away: TextButton
local chosen: Choice?
local waiting = 0 -- until then the word is being read

local function say(words: string, red: boolean?)
	hint.Text, hint.TextColor3 = words, if red then INK_RED else Kit.SLATE
end

local function pick(choice: Choice?)
	chosen = choice
	for _, other in choices do
		other.strike.Visible = false
		other.word.Size = UDim2.fromOffset(if other == choice then ROOM else 440, LINE)
		other.ring.Transparency = if other == choice then 0 else 0.75
	end
	field.Visible = choice ~= nil;
	(send.Parent :: Frame).Visible = choice ~= nil
	if choice then
		cross(choice, form)
		field.Text, field.Position = "", UDim2.fromOffset(12 + WORD + ROOM + 12, choice.base.Position.Y.Offset + 1)
		say("Write one word. The pen writes only once.")
		Sfx.play(SOUNDS.Cross, 0.5, 1.2)
	end
end

local function write()
	if not chosen or os.clock() < waiting then
		return
	end
	field:ReleaseFocus()
	if Blanks.clean(field.Text, chosen.blank) == "" then
		say("One word is enough.", true)
		return
	end
	waiting = os.clock() + 3
	say("Head office is reading it ...")
	State.ask("Pen", "Write", chosen.blank, field.Text)
	Sfx.play(CLICK, 1, 0.7)
end

local function putAway()
	field:ReleaseFocus()
	State.ask("Pen", "Close")
end

local function buildForm()
	local back: Frame
	form, back = sheetOf("PenForm", 660, 272)
	text(back, "CHANGE ONE LINE", 16, 6, 250, 28, 23, INK_RED).ZIndex = 4
	timer = text(back, "", 540, 4, 92, 32, 27, Hardware.INK, RIGHT)
	timer.ZIndex = 4
	for i, blank in Pen.Lines do
		local row = rowOf(back, 38 + (i - 1) * LINE)
		local press = make("TextButton", { Name = blank, Size = UDim2.new(1, 0, 1, -4), Position = UDim2.fromOffset(0, 2), BackgroundTransparency = 1, Text = "", ZIndex = 5 }, row.base)
		make("UICorner", { CornerRadius = UDim.new(0, 6) }, press)
		local ring = make("UIStroke", { Color = INK_RED, Thickness = 2, Transparency = 0.75, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, press)
		local choice: Choice = { base = row.base, lead = row.lead, word = row.word, strike = row.strike, blank = blank, press = press, ring = ring }
		choices[i] = choice
		press.Activated:Connect(function()
			if os.clock() < waiting then
				return
			elseif blank == "Place" then -- the one line nobody can change. Head office says so itself
				State.ask("Pen", "Write", blank, "")
			else
				pick(choice)
				if UserInputService.PreferredInput ~= Enum.PreferredInput.Gamepad then
					field:CaptureFocus()
				end
			end
		end)
	end
	field = make("TextBox", {
		Name = "Word", Size = UDim2.fromOffset(238, LINE - 2), BackgroundColor3 = Kit.WHITE, TextColor3 = INK_RED, PlaceholderText = "one word", PlaceholderColor3 = Kit.SLATE:Lerp(Kit.WHITE, 0.35),
		Text = "", TextSize = 24, FontFace = Kit.HAND, ClearTextOnFocus = false, TextTruncate = Enum.TextTruncate.AtEnd, Visible = false, ZIndex = 8,
	}, back)
	make("UICorner", { CornerRadius = UDim.new(0, 4) }, field)
	make("UIStroke", { Color = INK_RED, Thickness = 2.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, field)
	field:GetPropertyChangedSignal("Text"):Connect(function()
		local typed = field.Text
		local word = Blanks.clean(typed, if chosen then chosen.blank else nil)
		if word ~= typed then
			field.Text = word
		end
	end)
	field.FocusLost:Connect(function(enter)
		if enter then
			write()
		end
	end)
	hint = text(back, "", 16, 214, 300, 40, 16, Kit.SLATE, nil, Kit.BOLD)
	hint.ZIndex, hint.TextWrapped = 4, true
	send = button(back, "WRITE IT", 330, 210, 150, 46, Kit.MINT, Hardware.INK, 21, write)
	away = button(back, "PUT AWAY", 490, 210, 142, 46, Kit.IVORY, Hardware.INK, 19, putAway);
	(send.Parent :: Frame).ZIndex, (away.Parent :: Frame).ZIndex = 4, 4
	send:SetAttribute("Sfx", "") -- see write
end

local function printForm()
	for _, choice in choices do
		local line = lineOf(choice.blank)
		choice.lead.Text, choice.word.Text = "", ""
		if line then
			choice.lead.Text, choice.word.Text = says(line)
		end
	end
end

local function deadline(): number
	return (Players.LocalPlayer:GetAttribute("PenUntil") :: number?) or 0
end

local function drawForm()
	local on = deadline() > 0 and State.get("Phase") == "Contract"
	if on and not form.Visible then
		waiting = 0
		printForm()
		pick(nil)
		say("Pick the line you want to cross out.")
		Sfx.play(SOUNDS.Open, 0.7)
	elseif not on and form.Visible then
		field:ReleaseFocus()
	end
	Ui.show(form, home(), on, Vector2.new(0, -14))
	if on then
		local left = math.max(0, math.ceil(deadline() - workspace:GetServerTimeNow()))
		timer.Text, timer.TextColor3 = `0:{string.format("%02d", left)}`, if left <= 5 then INK_RED else Hardware.INK
	end
end

-- The corrected contract, for everybody ------------------------------------------------------------------------
type Printed = Row & { new: TextLabel, size: UIScale, by: TextLabel }
local printed: { Printed } = {}
local pay: TextLabel, hard: TextLabel, stamp: TextLabel
local rings: { Frame } = {}
local seen: string? -- the last correction that was shown
local paid: number? -- what the contract paid before it
local showing = 0 -- counts the corrections, so that an older one does not put away a newer one

local function buildSlip()
	local back: Frame
	slip, back = sheetOf("PenSlip", 660, 256)
	text(back, "CORRECTED CONTRACT", 16, 6, 260, 28, 21, Hardware.INK).ZIndex = 4
	for i in Pen.Lines do
		local row = rowOf(back, 36 + (i - 1) * LINE)
		local new = text(row.base, "", WORD, 0, 250, LINE, 27, INK_RED, nil, Kit.HAND)
		new.ZIndex = 5
		local by = text(row.base, "", 480, 0, 140, LINE, 15, Kit.SLATE, RIGHT, Kit.BOLD)
		printed[i] = { base = row.base, lead = row.lead, word = row.word, strike = row.strike, new = new, size = make("UIScale", {}, new), by = by }
	end
	pay = text(back, "", 16, 208, 400, 34, 24, Hardware.INK)
	hard = text(back, "", 420, 208, 212, 34, 19, Hardware.INK, RIGHT)
	pay.ZIndex, hard.ZIndex = 4, 4
	stamp = text(back, "", 300, 120, 330, 64, 26, INK_RED, CENTER)
	stamp.Rotation, stamp.ZIndex, stamp.TextWrapped, stamp.TextTruncate = -7, 9, true, Enum.TextTruncate.None
end

-- Does this word go badly with another one of the contract? Then it is this correction that brought them together.
local function advised(sheet: any): boolean
	return sheet.pair ~= nil and sheet.pair.at ~= nil and sheet.pair.at >= sheet.pen.at
end
local function shows(sheet: any): number
	return Pen.Shown + (if advised(sheet) then Pen.Longer else 0)
end

local function correct(sheet: any)
	showing += 1
	for _, ring in rings do
		ring:Destroy()
	end
	table.clear(rings)
	stamp.Text = ""
	local mine = showing
	local changed: Printed?
	local lines = 0
	for i, row in printed do
		local line = lineOf(Pen.Lines[i])
		-- Only what matters now, since it hangs in front of everybody in the middle of the work
		local counts = line ~= nil and (line.blank == sheet.pen.blank or (advised(sheet) and table.find(sheet.pair.blanks, line.blank) ~= nil))
		row.base.Visible, row.strike.Visible, row.new.Visible, row.by.Text = counts, false, false, ""
		if counts then
			row.base.Position = UDim2.fromOffset(12, 36 + lines * LINE)
			lines += 1
		end
		if line then
			local lead, word = says(line)
			row.lead.Text, row.word.Text, row.word.Size = lead, word, UDim2.fromOffset(440, LINE)
			if line.blank == sheet.pen.blank then
				row.word.Text, row.word.Size, row.new.Text = line.old or "", UDim2.fromOffset(ROOM, LINE), word
				row.by.Text = if line.by then `by {line.by}` else ""
				changed = row
			end
		end
	end
	local high = 88 + lines * LINE
	slip.Size, (pay.Parent :: Frame).Size = UDim2.fromOffset(660, high), UDim2.fromOffset(652, high - 8)
	pay.Position, hard.Position = UDim2.fromOffset(16, high - 48), UDim2.fromOffset(420, high - 48)
	stamp.Position = UDim2.fromOffset(300, high - 96)
	local was = paid
	pay.Text = `PAYS {RunText.money(sheet.pay)}{if was and was ~= sheet.pay then ` (WAS {RunText.money(was)})` else ""}`
	hard.Text = `{Difficulty.word(sheet.hard or 1)} {sheet.hard or 1}/10`
	Ui.show(slip, home(), true, Vector2.new(0, -14))
	Sfx.play(SOUNDS.Open, 0.7)
	local row = changed
	if not row then
		return
	end
	task.delay(0.35, function()
		if showing ~= mine or not slip.Visible then
			return
		end
		cross(row, slip)
		Sfx.play(SOUNDS.Cross, 0.7, 1.2)
		task.wait(0.45)
		if showing ~= mine or not slip.Visible then
			return
		end
		row.new.Position = UDim2.fromOffset(WORD + wide(row.word, slip) + 16, 0)
		row.new.Visible, row.size.Scale = true, 1
		if not Ui.calm() then
			row.size.Scale = 1.5
			TweenService:Create(row.size, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 1 }):Play()
		end
		Sfx.play(SOUNDS.Word, 0.8)
		if not advised(sheet) then
			return
		end
		task.wait(1)
		if showing ~= mine or not slip.Visible then
			return
		end
		for i, one in printed do
			if table.find(sheet.pair.blanks, Pen.Lines[i]) then
				local label = if one.new.Visible then one.new else one.word
				table.insert(rings, Advice.ring(one.base, label.Position.X.Offset, 6, wide(label, slip), LINE - 12))
			end
		end
		Sfx.play(CLICK, 0.8, 0.7)
		task.wait(0.8)
		if showing == mine and slip.Visible then
			stamp.Text = RunText.Advice
			Sfx.play(SOUNDS.Word, 1, 0.8)
		end
	end)
end

local function drawSlip()
	local sheet = if State.get("Phase") == "Contract" then State.list("Sheet") else nil
	local pen = sheet and sheet.pen
	local key = if pen then `{State.get("RunId")}/{State.get("Depth")}/{pen.n}` else nil
	local now = workspace:GetServerTimeNow()
	if key and key ~= seen and now < pen.at + shows(sheet) then
		if form.Visible then -- somebody else was faster. The paper in this hand says it, and a second one would cover it
			printForm()
			pick(nil)
			say(`{pen.by or "Somebody"} has just changed a line.`, true)
			Sfx.play(SOUNDS.Word, 0.8)
		else
			correct(sheet)
		end
	end
	seen = key
	paid = if sheet then sheet.pay else nil
	if slip.Visible and (not pen or form.Visible or now >= pen.at + shows(sheet)) then
		Ui.show(slip, home(), false, Vector2.zero)
	end
end

-- The glint ------------------------------------------------------------------------------------------------------
-- A red light beside the pen and a small star over it. Walls hide both. With reduced motion it glows and does not blink.
type Glint = { lamp: PointLight, star: BillboardGui, rays: { Frame } }
local glints: { [Instance]: Glint } = {}

local function glint(body: Instance)
	local part = if body:IsA("Model") then body.PrimaryPart or body:FindFirstChildWhichIsA("BasePart", true) else body
	if glints[body] or not part or not part:IsA("BasePart") then
		return
	end
	local lamp = make("PointLight", { Name = "PenLamp", Color = GLINT, Range = 12, Brightness = 2, Shadows = false }, part)
	local star = make("BillboardGui", { Name = "PenStar", Size = UDim2.fromScale(3.4, 3.4), StudsOffsetWorldSpace = Vector3.new(0, 0.9, 0), LightInfluence = 0, MaxDistance = 260 }, part)
	local rays = {}
	for i = 1, 4 do -- two long rays and two short ones
		local long = i <= 2
		local ray = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(if long then 1 else 0.5, if long then 0.07 else 0.05), Rotation = ({ 0, 90, 45, 135 })[i], BackgroundColor3 = GLINT, BorderSizePixel = 0 }, star)
		make("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }) }, ray)
		rays[i] = ray
	end
	glints[body] = { lamp = lamp, star = star, rays = rays }
end

local function twinkle(now: number)
	for body, one in glints do
		if not body.Parent then
			glints[body] = nil
			continue
		end
		local beat = if Ui.calm() then 0.5 else math.max(0, math.sin(now * 2.6)) ^ 6
		one.lamp.Brightness = 1.2 + 2.6 * beat
		for _, ray in one.rays do
			ray.BackgroundTransparency = 0.75 - 0.75 * beat
		end
	end
end

-- A keyboard on the screen covers the lower half, so the paper moves up until the word can be seen.
local function dodgeKeyboard()
	if not form.Visible then
		return
	end
	local up = 0
	if UserInputService.OnScreenKeyboardVisible and UserInputService:GetFocusedTextBox() == field then
		local bottom = field.AbsolutePosition.Y + field.AbsoluteSize.Y + (home().Y.Offset - form.Position.Y.Offset)
		up = math.max(0, bottom + 10 - UserInputService.OnScreenKeyboardPosition.Y)
	end
	form.Position = home() - UDim2.fromOffset(0, up)
end

local function draw()
	drawForm()
	drawSlip()
end

function PenController.Start()
	gui = Kit.gui("RunPen", 7)
	buildForm()
	buildSlip()
	Ui.freeMouse("PenPointer", function()
		return form.Visible
	end)
	Ui.focus(form, function()
		return if chosen then field else choices[1].press
	end)
	State.on({ "Phase", "Sheet" }, draw)
	Players.LocalPlayer:GetAttributeChangedSignal("PenUntil"):Connect(draw)
	State.Notice.OnClientEvent:Connect(function(reason: string)
		local words = if string.sub(tostring(reason), 1, 3) == "Pen" then RunText.Notices[reason] else nil
		if words and form.Visible then -- a refused word leaves the paper open
			waiting = 0
			say(words[1], true)
		end
	end)
	Kit.keys(gui, form, { [Enum.KeyCode.ButtonB] = putAway }, 2400)
	UserInputService:GetPropertyChangedSignal("OnScreenKeyboardVisible"):Connect(dodgeKeyboard)
	UserInputService:GetPropertyChangedSignal("OnScreenKeyboardPosition"):Connect(dodgeKeyboard)
	UserInputService.TextBoxFocused:Connect(dodgeKeyboard)
	CollectionService:GetInstanceAddedSignal("RedPen"):Connect(glint)
	for _, body in CollectionService:GetTagged("RedPen") do
		glint(body)
	end
	local nextDraw = 0
	while true do
		local now = os.clock()
		if next(glints) then
			twinkle(now)
		end
		if now >= nextDraw then
			nextDraw = now + 0.1
			draw()
		end
		task.wait(if next(glints) then 0.03 else 0.1)
	end
end

return PenController
