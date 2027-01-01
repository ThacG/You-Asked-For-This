--!strict
-- The excuse after a failed contract: the same clipboard as the contract form, with two halves, then the sheet on the boss's desk and his
-- stamps one after the other. It follows assets/previews/Concept_Paper_A.jpg, like the contract form. The server decides, see ExcuseService.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Excuse = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Excuse"))
local Hardware = require(Client:WaitForChild("Hardware"))
local Kit = require(Client:WaitForChild("Kit"))
local RunConfig = require(ReplicatedStorage.Run:WaitForChild("RunConfig"))
local Sfx = require(Client:WaitForChild("Sfx"))
local State = require(Client:WaitForChild("State"))
local Ui = require(Client:WaitForChild("Ui"))

local ExcuseController = {}

local make, box, text, button = Ui.make, Kit.box, Kit.text, Kit.button
local LEFT, RIGHT, CENTER = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right, Enum.TextXAlignment.Center
local CLICK = "rbxasset://sounds/volume_slider.ogg" -- comes with Roblox
local RED, GREEN = Color3.fromHex("A62222"), Color3.fromHex("17694A")
local LEADS = { Left = Excuse.Lead, Right = Excuse.Middle } :: { [string]: string }
-- Stand-ins until the boss has sounds of his own.
local SOUNDS = { Hit = "DailyStamp", Miss = "CardPunch", Yes = "StreakReward", No = "ErrorRip" }

local gui: ScreenGui
local form: Frame
-- Below the clock, whose size follows the screen.
local function home(): UDim2
	return UDim2.new(0.5, 0, 0, 8 + 91 * (form:FindFirstChildOfClass("UIScale") :: UIScale).Scale)
end

local function mateName(id: any): string
	for _, mate in State.list("Crew") or {} do
		if mate.id == id then
			return string.upper(mate.name)
		end
	end
	return "A COLLEAGUE"
end

-- Clipboard with one sheet of paper on it, as on the contract form.
local function board(name: string, w: number, h: number): (Frame, Frame)
	local form = make("Frame", { Name = name, AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, form)
	local plate = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Hardware.STEEL_DARK:Lerp(Hardware.STEEL, 0.4) }, form)
	make("UICorner", { CornerRadius = UDim.new(0, 12) }, plate)
	make("UIStroke", { Color = Hardware.INK, Thickness = 3 }, plate)
	for i, at in { { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } } do
		local corner = make("Frame", { AnchorPoint = Vector2.new(at[1], at[2]), Position = UDim2.new(at[1], at[1] * 6 - 3, at[2], at[2] * 6 - 3), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = Hardware.STEEL }, plate)
		make("UICorner", { CornerRadius = UDim.new(0, 7) }, corner)
		make("UIStroke", { Color = Hardware.INK, Thickness = 2 }, corner)
		Hardware.screw(corner, UDim2.fromScale(0.5, 0.5), 11, i * 40, 1)
	end
	local under = make("Frame", { Position = UDim2.fromOffset(15, 11), Size = UDim2.new(1, -28, 1, -20), Rotation = 0.6, BackgroundColor3 = Kit.IVORY:Lerp(Hardware.INK, 0.14) }, form)
	make("UIStroke", { Color = Hardware.INK, Thickness = 1.5 }, under)
	local back = Hardware.paper(form, 14, 9, w - 28, h - 18)
	Hardware.clip(back, (w - 28) / 2, 4, 92, Kit.YELLOW)
	return form, back
end

-- The form ----------------------------------------------------------------------------------------------------
type Cell = { half: Excuse.Half, field: TextBox, rim: UIStroke, mine: boolean }
local hint: TextLabel, send: TextButton
local cells: { Cell } = {}
local handedIn = false

local function hand(late: boolean?)
	if handedIn or not form.Visible then
		return
	end
	local words, any = {}, false
	for _, cell in cells do
		if cell.mine then
			local said = Excuse.clean(cell.field.Text)
			words[cell.half], any = said, any or said ~= ""
			if not late and not Excuse.allowed(said) then
				hint.Text, hint.TextColor3 = "Please use other words.", RED
				cell.field:CaptureFocus()
				return
			end
		end
	end
	if not late and not any then -- an empty form gets no stamps at all, so ask first
		hint.Text, hint.TextColor3 = "The boss needs at least a word.", RED
		return
	end
	handedIn = true
	for _, cell in cells do
		cell.field:ReleaseFocus()
	end
	State.ask("Excuse", words)
	Sfx.play(CLICK, 1, 0.7)
end

local function buildForm()
	local back: Frame
	form, back = board("ExcuseForm", 660, 248)
	text(back, "EXPLAIN YOURSELF", 16, 6, 250, 28, 23, Hardware.INK).ZIndex = 4
	hint = text(back, "", 370, 9, 246, 22, 15, Kit.SLATE, RIGHT, Kit.BOLD)
	hint.ZIndex = 4
	for i, half in Excuse.Halves do
		local y = 38 + (i - 1) * 52
		text(back, LEADS[half], 10, y, 218, 44, 18, Hardware.INK, RIGHT).ZIndex = 4
		local field = make("TextBox", {
			Name = half, Position = UDim2.fromOffset(238, y), Size = UDim2.fromOffset(378, 44), BackgroundColor3 = Kit.WHITE, TextColor3 = Kit.CHARCOAL, PlaceholderColor3 = Kit.SLATE:Lerp(Kit.WHITE, 0.2),
			Text = "", TextSize = 22, FontFace = Kit.HEAVY, ClearTextOnFocus = false, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 4,
		}, back)
		make("UICorner", { CornerRadius = UDim.new(0, 4) }, field)
		local rim = make("UIStroke", { Color = Hardware.INK, Thickness = 2.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, field)
		local cell: Cell = { half = half, field = field, rim = rim, mine = false }
		cells[i] = cell
		field:GetPropertyChangedSignal("Text"):Connect(function()
			local typed = field.Text
			local kept = Excuse.typing(typed)
			if cell.mine and kept ~= typed then
				field.Text = kept
			end
		end)
		field.FocusLost:Connect(function(enter)
			if not enter then
				return
			end
			for _, other in cells do -- to the other half when it is still empty, else it is handed in
				if other ~= cell and other.mine and other.field.Text == "" then
					other.field:CaptureFocus()
					return
				end
			end
			hand()
		end)
	end
	text(back, "Four of his five stamps and the run goes on: both blanks, it fits, it is new, funny, very funny.", 8, 142, 616, 20, 14, Kit.SLATE, CENTER, Kit.BOLD).ZIndex = 4
	send = button(back, "HAND IT IN", 176, 168, 280, 50, Kit.MINT, Hardware.INK, 24, function()
		hand()
	end);
	(send.Parent :: Frame).ZIndex = 4
	send:SetAttribute("Sfx", "") -- see hand
end

local shownFor: string?
local function drawForm(excuse: any)
	local me = Players.LocalPlayer.UserId
	local open = excuse ~= nil and excuse.stage == "Write"
	local mine, key = false, if open then tostring(State.get("RunId")) else nil
	if open then
		for _, half in Excuse.Halves do
			local own = excuse.asks[half] == me and not (excuse.sent and excuse.sent[half])
			mine, key = mine or own, `{key}/{own}`
		end
	end
	if key ~= shownFor then
		local first = shownFor == nil or key == nil
		shownFor, handedIn = key, false
		for _, cell in cells do
			local was = cell.mine
			cell.mine = open and excuse.asks[cell.half] == me and not (excuse.sent and excuse.sent[cell.half])
			if first or cell.mine ~= was then -- whoever takes over a half keeps what they have typed in the other one
				cell.field.Text = ""
			end
			cell.field.TextEditable, cell.field.Selectable, cell.field.Active = cell.mine, cell.mine, cell.mine
			cell.field.BackgroundTransparency, cell.rim.Transparency = if cell.mine then 0 else 0.6, if cell.mine then 0 else 0.5
			cell.field.PlaceholderText = if cell.mine then "up to three words" elseif open then `{mateName(excuse.asks[cell.half])} WRITES THIS` else ""
		end
		local alone = open and excuse.asks.Left == excuse.asks.Right
		hint.Text, hint.TextColor3 = if alone then "The sillier, the better." else "Keep your half a secret.", Kit.SLATE
	end
	Ui.show(form, home(), mine and not handedIn, Vector2.new(0, -14))
end

-- The sheet and his stamps ------------------------------------------------------------------------------------
type Spot = { ring: Frame, ink: Frame, scale: UIScale, edge: UIStroke, label: TextLabel, icon: Frame? }
local paper: Frame, title: TextLabel, line: TextLabel, big: Frame, bigText: TextLabel, bigEdge: UIStroke, bigScale: UIScale
local said: { [string]: TextLabel } = {}
local spots: { Spot } = {}
local fallen = 0 -- stamps that are on the sheet. One more is the answer

local function buildPaper()
	local back: Frame
	paper, back = board("ExcuseSheet", 680, 254)
	title = text(back, "", 16, 6, 260, 28, 21, Hardware.INK)
	title.ZIndex = 4
	for i, half in Excuse.Halves do
		local y = 36 + (i - 1) * 31
		text(back, LEADS[half], 6, y, 216, 30, 17, Kit.SLATE, RIGHT).ZIndex = 4
		said[half] = text(back, "", 232, y, 410, 30, 24, Hardware.INK, LEFT)
		said[half].ZIndex = 4
	end
	for i in Excuse.Stamps do
		local x = 12 + (i - 1) * 126
		local ring = make("Frame", { Name = "Place", Position = UDim2.fromOffset(x + 36, 104), Size = UDim2.fromOffset(52, 52), BackgroundTransparency = 1, ZIndex = 4 }, back)
		make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, ring)
		make("UIStroke", { Color = Kit.SLATE:Lerp(Kit.IVORY, 0.55), Thickness = 1.5 }, ring) -- where a stamp belongs
		local ink = make("Frame", { Name = "Stamp", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(50, 50), Rotation = ({ -9, 6, -4, 11, -7 })[i], BackgroundTransparency = 0.82, Visible = false, ZIndex = 5 }, ring)
		make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, ink)
		local label = text(back, "", x - 1, 158, 126, 20, 14, Kit.SLATE, CENTER, Kit.BOLD)
		label.ZIndex = 4
		spots[i] = { ring = ring, ink = ink, scale = make("UIScale", {}, ink), edge = make("UIStroke", { Thickness = 3.5 }, ink), label = label }
	end
	line = text(back, "", 12, 190, 430, 36, 16, Hardware.INK, LEFT, Kit.BOLD)
	line.ZIndex, line.TextWrapped = 4, true
	big = make("Frame", { Name = "Answer", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(546, 207), Size = UDim2.fromOffset(176, 40), Rotation = -4, BackgroundColor3 = Kit.IVORY, Visible = false, ZIndex = 6 }, back)
	make("UICorner", { CornerRadius = UDim.new(0, 6) }, big)
	bigEdge, bigScale = make("UIStroke", { Thickness = 4 }, big), make("UIScale", {}, big)
	bigText = text(big, "", 0, 0, 176, 40, 25, GREEN, CENTER)
	bigText.ZIndex = 7
end

-- It comes down on the paper. With reduced motion it is simply there.
local function slam(item: Frame, scale: UIScale)
	item.Visible, scale.Scale = true, 1
	if not Ui.calm() then
		scale.Scale = 2
		TweenService:Create(scale, TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 1 }):Play()
	end
end

local function drawPaper(excuse: any)
	local on = excuse ~= nil and (excuse.stage == "Read" or excuse.stage == "Stamps")
	if on and not paper.Visible then
		fallen = 0
		big.Visible, line.Text, title.Text = false, "", "THE BOSS IS READING"
		for i, spot in spots do
			spot.ink.Visible, spot.label.Text, spot.label.TextColor3 = false, Excuse.Stamps[i].name, Kit.SLATE
		end
	end
	Ui.show(paper, home(), on, Vector2.new(0, -14))
	if not on then
		return
	end
	local judged = excuse.stage == "Stamps"
	for _, half in Excuse.Halves do
		local words = if judged then excuse[string.lower(half)] or "" else "..."
		said[half].Text = if words == "" then "(nothing)" else string.upper(words)
	end
	local upTo = if judged then math.floor((workspace:GetServerTimeNow() - excuse.at) / RunConfig.ExcuseStep) else 0
	while fallen < math.min(upTo, #spots + 1) do
		fallen += 1
		local quiet = upTo - fallen > 1 -- somebody who came late sees them all at once, without the noise
		local spot, stamp = spots[fallen], excuse.stamps[fallen]
		if spot and stamp then
			local color = if stamp.got then GREEN else RED
			if spot.icon then
				spot.icon:Destroy()
			end
			spot.icon = Hardware.icon(spot.ink, if stamp.got then "Tick" else "Cross", UDim2.fromScale(0.5, 0.5), 28, color)
			spot.ink.BackgroundColor3, spot.edge.Color, spot.label.Text, spot.label.TextColor3 = color, color, stamp.why, color
			slam(spot.ink, spot.scale)
			if not quiet then
				Sfx.play(if stamp.got then SOUNDS.Hit else SOUNDS.Miss, 0.7, if stamp.got then 1 else 0.8)
			end
		elseif fallen == #spots + 1 then
			local color = if excuse.accepted then GREEN else RED
			title.Text, line.Text = "HIS ANSWER", excuse.line or ""
			bigText.Text, bigText.TextColor3, bigEdge.Color = if excuse.accepted then "ACCEPTED" else "REFUSED", color, color
			slam(big, bigScale)
			if not quiet then
				Sfx.play(if excuse.accepted then SOUNDS.Yes else SOUNDS.No, 0.7)
			end
		end
	end
end

local function draw()
	local excuse = if State.get("Phase") == "Excuse" then State.list("Excuse") else nil
	drawForm(excuse)
	drawPaper(excuse)
end

-- A keyboard on the screen covers the lower half, so the form moves up until the half being typed in can be seen.
local function dodgeKeyboard()
	local up, field = 0, UserInputService:GetFocusedTextBox()
	if UserInputService.OnScreenKeyboardVisible and field and field:IsDescendantOf(form) then
		local bottom = field.AbsolutePosition.Y + field.AbsoluteSize.Y + (home().Y.Offset - form.Position.Y.Offset)
		up = math.max(0, bottom + 10 - UserInputService.OnScreenKeyboardPosition.Y)
	end
	form.Position = home() - UDim2.fromOffset(0, up)
end

function ExcuseController.Start()
	gui = Kit.gui("RunExcuse", 6)
	buildForm()
	buildPaper()
	Ui.focus(form, function()
		for _, cell in cells do
			if cell.mine then
				return cell.field
			end
		end
		return send
	end)
	State.on({ "Phase", "Excuse" }, draw)
	UserInputService:GetPropertyChangedSignal("OnScreenKeyboardVisible"):Connect(dodgeKeyboard)
	UserInputService:GetPropertyChangedSignal("OnScreenKeyboardPosition"):Connect(dodgeKeyboard)
	UserInputService.TextBoxFocused:Connect(dodgeKeyboard)
	while true do
		if State.get("Phase") == "Excuse" then
			if form.Visible and (State.left() or 99) < 0.3 then
				hand(true) -- whatever stands there now
			end
			draw()
		end
		task.wait(0.1)
	end
end

return ExcuseController
