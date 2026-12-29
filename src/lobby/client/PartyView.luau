--!strict
-- The party panel as a chunky mint machine: a comic banner on top, a crew dial, three access switches and a big orange button.
-- Follows the "CREW UP!" reference chosen by Thac. Only the chicken and the banner texture are pictures; the rest is Roblox UI.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")

local Lobby = ReplicatedStorage:WaitForChild("Lobby")
local PartyText = require(Lobby:WaitForChild("PartyText"))
local RoomConfig = require(Lobby:WaitForChild("RoomConfig"))
local Ui = require(script.Parent:WaitForChild("Ui"))

local ART = { -- without them the banner is plain magenta
	Chicken = "rbxassetid://123051471375488",
	Banner = "rbxassetid://82592468425905",
}
local make = Ui.make
local hex = Color3.fromHex
local INK, WHITE = hex("14201F"), Color3.new(1, 1, 1)
local MINT, MINT_DARK, CREAM, CREAM_LIP, KEY = hex("86CDA9"), hex("4E8F72"), hex("F1E8D9"), hex("CFC2AC"), hex("FBF6EC")
local GREEN, LCD, LCD_TEXT = hex("0F4B40"), hex("0B2A25"), hex("B9F5D8")
local LIME, LIME_LIP, ORANGE, ORANGE_LIP, COAL, COAL_LIP = hex("B8F000"), hex("7FA800"), hex("FF5A1F"), hex("C22B05"), hex("41414B"), hex("26262E")
local MAGENTA, RED = hex("F5123F"), hex("F22B3A")
local COMIC = Font.new("rbxasset://fonts/families/LuckiestGuy.json")
local PLAIN = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.ExtraBold)
local DIGITS = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Bold)
local CENTER, LEFT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Left

local function round(item: Instance, px: number)
	make("UICorner", { CornerRadius = UDim.new(0, px) }, item)
end

local function edge(item: Instance, color: Color3, thick: number)
	make("UIStroke", { Color = color, Thickness = thick, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, item)
end

local function box(parent: Instance, x: number, y: number, w: number, h: number, color: Color3, px: number?): Frame
	local item = make("Frame", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = color }, parent)
	if px then
		round(item, px)
	end
	return item
end

local function text(parent: Instance, words: string, x: number, y: number, w: number, h: number, size: number, color: Color3, align: Enum.TextXAlignment?, font: Font?): TextLabel
	return make("TextLabel", {
		Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Text = words, TextSize = size, TextColor3 = color,
		FontFace = font or PLAIN, TextXAlignment = align or LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
	}, parent)
end

-- White comic letters on a thick dark edge with a drop below.
local function comic(parent: Instance, words: string, x: number, y: number, w: number, h: number, size: number, thick: number): { TextLabel }
	local shadow = text(parent, words, x - thick * 0.4, y + thick, w, h, size, INK, CENTER, COMIC)
	make("UIStroke", { Color = INK, Thickness = thick }, shadow)
	local front = text(parent, words, x, y, w, h, size, WHITE, CENTER, COMIC)
	make("UIStroke", { Color = INK, Thickness = thick }, front)
	return { shadow, front }
end

-- A key on a thick lip that sinks when pressed.
local function key(parent: Instance, x: number, y: number, w: number, h: number, face: Color3, lip: Color3, px: number, act: () -> ()): (TextButton, Frame)
	local base = make("TextButton", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = lip, Text = "", AutoButtonColor = false, Selectable = false }, parent)
	round(base, px)
	edge(base, INK, 3)
	base.Activated:Connect(act) -- the lip counts as part of the key
	local top = make("TextButton", { Name = "Key", Size = UDim2.new(1, 0, 1, -8), BackgroundColor3 = face, Text = "", AutoButtonColor = true }, base)
	round(top, px)
	local function sink(down: boolean)
		TweenService:Create(top, TweenInfo.new(0.07), { Position = UDim2.fromOffset(0, if down then 5 else 0) }):Play()
	end
	top.MouseButton1Down:Connect(function()
		sink(true)
	end)
	top.MouseButton1Up:Connect(function()
		sink(false)
	end)
	top.MouseLeave:Connect(function()
		sink(false)
	end)
	top.Activated:Connect(act)
	return top, base
end

local function person(parent: Instance, x: number, y: number, size: number, color: Color3)
	round(box(parent, x + size * 0.27, y, size * 0.46, size * 0.46, color), 99)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, box(parent, x + size * 0.08, y + size * 0.52, size * 0.84, size * 0.46, color))
end

local icons = {
	Public = function(parent: Instance)
		local function oval(w: number)
			local item = box(parent, 22 - w / 2, 0, w, 44, INK, 99)
			item.BackgroundTransparency = 1
			edge(item, INK, 3.5)
		end
		oval(44)
		oval(18)
		for _, y in { 11, 20, 29 } do
			local inset = if y == 20 then 0 else 4
			box(parent, inset, y, 44 - inset * 2, 3.5, INK)
		end
	end,
	Friends = function(parent: Instance)
		person(parent, -6, 2, 34, INK)
		person(parent, 18, 2, 34, INK)
	end,
	Private = function(parent: Instance)
		local ring = box(parent, 10, 0, 24, 34, INK, 12)
		ring.BackgroundTransparency = 1
		edge(ring, INK, 5)
		box(parent, 3, 18, 38, 28, INK, 6)
		round(box(parent, 18.5, 26, 7, 11, LIME), 4)
	end,
} :: { [string]: (Instance) -> () }

local function tick(parent: Instance, x: number, y: number): Frame
	local item = box(parent, x, y, 40, 40, INK)
	item.BackgroundTransparency = 1
	for _, v in { { 12, 24, 17, 45 }, { 24, 19, 32, -52 } } do
		local line = box(item, v[1], v[2], v[3], 7, INK, 3)
		line.AnchorPoint, line.Rotation = Vector2.one / 2, v[4]
	end
	return item
end

-- The machine body: dark outline, mint shell with a lighter top edge, and the shadow it stands on.
local function shell(parent: Instance, x: number, y: number, w: number, h: number, px: number, thick: number): Frame
	round(box(parent, x + 4, y + 10, w - 8, h, INK), px)
	local body = box(parent, x, y, w, h, MINT, px)
	edge(body, INK, thick)
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, WHITE), ColorSequenceKeypoint.new(0.85, WHITE:Lerp(MINT, 0.25)), ColorSequenceKeypoint.new(1, MINT_DARK:Lerp(WHITE, 0.5)) }) }, body)
	return body
end

local function banner(parent: Instance, x: number, y: number, w: number, h: number, px: number): ImageLabel
	local item = make("ImageLabel", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = MAGENTA, Image = ART.Banner, ScaleType = Enum.ScaleType.Crop }, parent)
	round(item, px)
	edge(item, INK, 3)
	return item
end

local function clockFace(parent: Instance, x: number, y: number, w: number, h: number, size: number): TextLabel
	local rim = box(parent, x, y, w, h, MINT, 16)
	edge(rim, INK, 3)
	local glass = box(rim, 7, 7, w - 14, h - 14, LCD, 10)
	edge(glass, INK, 2)
	local d = h * 0.4
	local dial = box(glass, 14, (h - 14 - d) / 2, d, d, LCD, 99)
	edge(dial, LCD_TEXT, 3.5)
	box(dial, d / 2 - 1.5, d * 0.2, 3.5, d * 0.36, LCD_TEXT)
	box(dial, d / 2 - 1.5, d * 0.5, d * 0.28, 3.5, LCD_TEXT)
	return text(glass, "", 20 + d, 0, w - 40 - d, h - 14, size, LCD_TEXT, CENTER, DIGITS)
end

local PartyView = {}

function PartyView.new(gui: ScreenGui, act: Ui.Actions): Ui.View
	-- The form ------------------------------------------------------------------------------------------------
	local W, H = 1080, 700
	local RISE = 40 -- a phone needs the room beside the top bar for thumb-sized keys
	local FORM_HOME = UDim2.new(0.5, 0, 0.5, -RISE / 2)
	local form = make("Frame", { Name = "Form", AnchorPoint = Vector2.one / 2, Position = FORM_HOME, Size = UDim2.fromOffset(W, H), BackgroundTransparency = 1, Visible = false }, gui)
	Ui.fit(gui, form, W + 40, H, 0, 4, RISE)
	for _, x in { 60, W - 150 } do
		round(box(form, x, 660, 90, 34, INK), 10)
		round(box(form, x + 4, 656, 82, 32, MINT_DARK), 8)
	end
	shell(form, 0, 42, W, 628, 44, 4)
	banner(form, 16, 56, W - 32, 150, 30)
	for i, v in { { 330, 80, 190, 6 }, { 300, 98, 120, 4 }, { 700, 186, 210, 5 }, { 640, 172, 120, 4 } } do -- speed lines
		local line = box(form, v[1], v[2], v[3], v[4], WHITE, 3)
		line.Rotation, line.BackgroundTransparency = -9, if i % 2 == 0 then 0.35 else 0.1
	end
	local titleBox = make("Frame", { Position = UDim2.fromOffset(300, 74), Size = UDim2.fromOffset(440, 120), BackgroundTransparency = 1, Rotation = -4 }, form)
	comic(titleBox, PartyText.Title, 0, 8, 440, 112, 104, 9)
	for i, v in { { 742, 108, 34, -62 }, { 762, 134, 40, -18 }, { 752, 164, 32, 20 } } do -- shout marks
		local mark = box(form, v[1], v[2], v[3], if i == 2 then 15 else 13, hex("FFD21F"), 3)
		mark.Rotation = v[4]
		edge(mark, INK, 3)
	end
	local formClock = clockFace(form, 806, 80, 236, 92, 50)
	make("ImageLabel", { Name = "Chicken", Position = UDim2.fromOffset(-46, -26), Size = UDim2.fromOffset(294, 233), BackgroundTransparency = 1, Image = ART.Chicken, ZIndex = 5 }, form)

	local desk = box(form, 40, 222, W - 80, 334, CREAM, 26)
	edge(desk, INK, 3)
	for _, x in { 18, W - 82 } do -- speaker grilles
		local grille = box(form, x, 204, 64, 58, KEY, 12)
		grille.ZIndex = 4
		edge(grille, INK, 3)
		for i = 0, 3 do
			round(box(grille, 14, 13 + i * 10, 36, 4, INK), 2)
		end
	end
	local function heading(words: string, x: number, w: number)
		text(desk, words, x, 10, w, 42, 30, GREEN, CENTER)
	end
	heading(PartyText.CrewSize, 60, 380)
	heading(PartyText.WhoCanJoin, 540, 420)
	box(desk, 498, 24, 3, 290, INK)

	-- The dial: a number at each stop, and a pointer that turns to the chosen one.
	local MID, RADIUS = Vector2.new(250, 190), 100
	local dial = box(desk, MID.X - 134, MID.Y - 134, 268, 268, CREAM_LIP, 134)
	edge(dial, INK, 3)
	local plate = box(dial, 8, 4, 252, 252, KEY, 126)
	edge(plate, CREAM_LIP, 3)
	local stops: { { angle: number, label: TextButton } } = {}
	local most = RoomConfig.MaxPlayers
	for n = 1, most do
		local angle = -135 + (n - 1) * 270 / math.max(1, most - 1)
		local way = Vector2.new(math.sin(math.rad(angle)), -math.cos(math.rad(angle)))
		local label = make("TextButton", { Name = `Size{n}`, AnchorPoint = Vector2.one / 2, Position = UDim2.fromOffset(134 + way.X * RADIUS, 130 + way.Y * RADIUS), Size = UDim2.fromOffset(84, 84), BackgroundTransparency = 1, Text = tostring(n), TextSize = 44, TextColor3 = INK, FontFace = PLAIN }, dial)
		label.Activated:Connect(function()
			act.pickMax(n)
		end)
		stops[n] = { angle = angle, label = label }
		if n < most then -- a scratch between two stops
			local half = math.rad(angle + 135 / math.max(1, most - 1))
			local scratch = make("Frame", { AnchorPoint = Vector2.one / 2, Position = UDim2.fromOffset(134 + math.sin(half) * 104, 130 - math.cos(half) * 104), Size = UDim2.fromOffset(4, 28), Rotation = math.deg(half), BackgroundColor3 = CREAM_LIP }, dial)
			round(scratch, 2)
		end
	end
	local pointer = make("Frame", { AnchorPoint = Vector2.one / 2, Position = UDim2.fromOffset(134, 130), Size = UDim2.fromOffset(130, 130), BackgroundTransparency = 1 }, dial)
	local tip = make("Frame", { AnchorPoint = Vector2.one / 2, Position = UDim2.fromOffset(65, 2), Size = UDim2.fromOffset(38, 38), Rotation = 45, BackgroundColor3 = RED }, pointer)
	round(tip, 4)
	edge(tip, INK, 3)
	local hub = box(dial, 134 - 56, 130 - 56, 112, 112, GREEN, 56)
	edge(hub, INK, 4)
	local chosen = text(hub, "", 0, 0, 112, 110, 84, WHITE, CENTER)
	local turned = 0
	local minus = key(desk, 14, 142, 86, 96, KEY, CREAM_LIP, 16, function()
		act.pickMax(math.max(1, (tonumber(chosen.Text) or 1) - 1))
	end)
	local plus = key(desk, 400, 142, 86, 96, KEY, CREAM_LIP, 16, function()
		act.pickMax(math.min(most, (tonumber(chosen.Text) or 1) + 1))
	end)
	minus.Name, plus.Name = "Fewer", "More"
	for _, button in { minus, plus } do
		round(box(button, 24, 40, 38, 8, INK), 3)
	end
	round(box(plus, 39, 25, 8, 38, INK), 3)

	local switches = {}
	for i, name in { "Public", "Friends", "Private" } do
		local words = (PartyText.Access :: any)[name]
		local top, base = key(desk, 522, 54 + (i - 1) * 92, 458, 86, KEY, CREAM_LIP, 20, function()
			act.pickAccess(name)
		end)
		base.Name = name
		icons[name](make("Frame", { Position = UDim2.fromOffset(30, 17), Size = UDim2.fromOffset(44, 44), BackgroundTransparency = 1 }, top))
		text(top, words.title:sub(1, 1) .. words.title:sub(2):lower(), 100, 7, 290, 40, 33, INK)
		text(top, words.line, 100, 43, 290, 28, 24, GREEN)
		local lamp = box(top, 402, 24, 30, 30, CREAM_LIP, 15)
		edge(lamp, hex("8C8676"), 3)
		switches[name] = { top = top, base = base, lamp = lamp, mark = tick(top, 396, 18) }
	end

	local back = key(form, 40, 570, 262, 88, COAL, COAL_LIP, 24, act.leave)
	back.Name = "Back"
	text(back, "«  " .. PartyText.Back, 0, 0, 262, 78, 38, WHITE, CENTER)
	local create = key(form, 322, 570, W - 362, 88, ORANGE, ORANGE_LIP, 24, act.create)
	create.Name = "Create"
	comic(create, PartyText.Create, 0, 4, W - 362, 78, 56, 6)

	-- The waiting party --------------------------------------------------------------------------------------
	local STRIP_HOME = UDim2.new(0.5, 0, 1, -10)
	local strip = make("Frame", { Name = "Party", AnchorPoint = Vector2.new(0.5, 1), Position = STRIP_HOME, Size = UDim2.fromOffset(620, 164), BackgroundTransparency = 1, Visible = false }, gui)
	Ui.fit(gui, strip, 620, 164, 108, 8)
	shell(strip, 0, 0, 620, 156, 22, 3)
	local stub = banner(strip, 8, 8, 128, 140, 16)
	local stubTitle = comic(stub, "", 0, 8, 128, 24, 19, 3)
	local stubGlass = box(stub, 10, 36, 108, 50, LCD, 10)
	edge(stubGlass, INK, 2.5)
	local stubClock = text(stubGlass, "", 0, 0, 108, 50, 36, LCD_TEXT, CENTER, DIGITS)
	local chip = box(stub, 8, 93, 112, 21, WHITE, 6)
	local chipText = text(chip, "", 0, 0, 112, 21, 14.5, INK, CENTER)
	local count = text(stub, "", 0, 116, 128, 22, 18, WHITE, CENTER)
	local bench = box(strip, 144, 8, 338, 140, CREAM, 14)
	edge(bench, INK, 2.5)
	local roomName = text(bench, "", 12, 1, 314, 24, 17, GREEN)
	local inviting = false
	local latest: Ui.Model? = nil
	local drawInvites: (Ui.Model) -> ()
	local seats = {}
	for k = 1, most do
		local seat = make("TextButton", { Name = `Seat{k}`, Position = UDim2.fromOffset(8 + (k - 1) * 81.5, 37), Size = UDim2.fromOffset(77, 98), BackgroundColor3 = KEY, Text = "", AutoButtonColor = false }, bench)
		round(seat, 10)
		edge(seat, INK, 2)
		local plusSign = make("Frame", { Position = UDim2.fromOffset(20, 16), Size = UDim2.fromOffset(38, 38), BackgroundTransparency = 1 }, seat)
		round(box(plusSign, 15, 3, 8, 32, GREEN), 3)
		round(box(plusSign, 3, 15, 32, 8, GREEN), 3)
		local blank = make("Frame", { Position = UDim2.fromOffset(20, 16), Size = UDim2.fromOffset(38, 38), BackgroundTransparency = 1 }, seat)
		person(blank, 0, 0, 38, CREAM_LIP)
		local face = make("ImageLabel", { Position = UDim2.fromOffset(12, 10), Size = UDim2.fromOffset(53, 53), BackgroundTransparency = 1 }, seat)
		local tag = box(seat, 10, -8, 57, 19, LIME, 6)
		edge(tag, INK, 2)
		local tagText = text(tag, "", 0, 0, 57, 19, 14, INK, CENTER)
		local name = text(seat, "", 2, 64, 73, 32, 14.5, INK, CENTER)
		seat.Activated:Connect(function()
			if latest and latest.isHost and k > #latest.members and latest.phase == "Filling" then
				inviting = true
				drawInvites(latest)
			end
		end)
		seats[k] = { seat = seat, plus = plusSign, blank = blank, face = face, tag = tag, tagText = tagText, name = name }
	end
	local start = key(strip, 490, 8, 122, 74, ORANGE, ORANGE_LIP, 14, act.start)
	start.Name = "Start"
	comic(start, PartyText.Start, 0, 2, 122, 64, 20, 3)
	local leave = key(strip, 490, 90, 122, 58, COAL, COAL_LIP, 14, act.leave)
	leave.Name = "Leave"
	text(leave, PartyText.Leave, 0, 0, 122, 50, 20, WHITE, CENTER)
	local side = text(strip, "", 492, 10, 118, 70, 15, GREEN, CENTER)
	side.TextWrapped = true

	-- The invite list ----------------------------------------------------------------------------------------
	local LIST_HOME = UDim2.fromScale(0.5, 0.36)
	local list = make("Frame", { Name = "Invite", AnchorPoint = Vector2.one / 2, Position = LIST_HOME, Size = UDim2.fromOffset(400, 330), BackgroundTransparency = 1, Visible = false }, gui)
	Ui.fit(gui, list, 440, 345, 0, 0)
	shell(list, 0, 0, 400, 320, 24, 3)
	banner(list, 8, 8, 324, 48, 14)
	comic(list, PartyText.Invite.title, 8, 12, 324, 44, 30, 4)
	local shut = key(list, 340, 8, 52, 50, COAL, COAL_LIP, 12, function()
		inviting = false
		list.Visible = false
	end)
	shut.Name = "Close"
	for _, turn in { 45, -45 } do
		local bar = box(shut, 26, 21, 26, 6, WHITE, 3)
		bar.AnchorPoint, bar.Rotation = Vector2.one / 2, turn
	end
	local tray = box(list, 10, 66, 380, 244, CREAM, 14)
	edge(tray, INK, 2.5)
	local roll = make("ScrollingFrame", { Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -12, 1, -16), BackgroundTransparency = 1, ScrollBarThickness = 8, ScrollBarImageColor3 = GREEN, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, tray)
	make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, roll)
	make("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingLeft = UDim.new(0, 3), PaddingBottom = UDim.new(0, 4) }, roll)
	local nobody = text(tray, PartyText.Invite.none, 20, 90, 340, 60, 18, GREEN, CENTER)
	nobody.TextWrapped = true
	local rows: { [number]: { frame: Frame, button: TextButton, label: TextLabel, base: Frame } } = {}

	function drawInvites(model: Ui.Model)
		local open = inviting and model.kind == "party" and model.isHost and model.phase == "Filling" and #model.members < model.max
		if not open then
			inviting = false
		end
		if open then
			local here = {}
			for order, guest in model.guests do
				here[guest.id] = true
				local row = rows[guest.id]
				if not row then
					local frame = make("Frame", { Name = "Guest", Size = UDim2.new(1, -16, 0, 56), BackgroundColor3 = KEY }, roll)
					round(frame, 12)
					edge(frame, INK, 2)
					make("ImageLabel", { Position = UDim2.fromOffset(6, 5), Size = UDim2.fromOffset(46, 46), BackgroundTransparency = 1, Image = Ui.face(guest.id) }, frame)
					text(frame, guest.name, 60, 0, 164, 56, 19, INK)
					local button, base = key(frame, 230, 4, 116, 48, LIME, LIME_LIP, 10, function()
						act.invite(guest.id)
					end)
					row = { frame = frame, button = button, label = text(button, "", 0, 0, 116, 40, 17, INK, CENTER), base = base }
					rows[guest.id] = row
				end
				row.frame.LayoutOrder = order
				row.label.Text = if guest.invited then PartyText.Invite.sent else PartyText.Invite.send
				row.button.BackgroundColor3 = if guest.invited then CREAM_LIP else LIME
				row.base.BackgroundColor3 = if guest.invited then hex("A79C88") else LIME_LIP
				row.button.Active = not guest.invited
			end
			for id, row in rows do
				if not here[id] then
					row.frame:Destroy()
					rows[id] = nil
				end
			end
			nobody.Visible = #model.guests == 0
		end
		Ui.show(list, LIST_HOME, open, Vector2.new(0, 30))
	end

	-- The notice ---------------------------------------------------------------------------------------------
	local NOTE_HOME = UDim2.new(0.5, 0, 0, 10)
	local note = make("Frame", { Name = "Notice", AnchorPoint = Vector2.new(0.5, 0), Position = NOTE_HOME, Size = UDim2.fromOffset(460, 92), BackgroundTransparency = 1, Visible = false }, gui)
	Ui.fit(gui, note, 460, 92, 12, 6)
	shell(note, 0, 0, 460, 84, 18, 3)
	local band = box(note, 8, 8, 68, 68, MAGENTA, 12)
	edge(band, INK, 2.5)
	local bandText = comic(band, "!", 0, 5, 68, 66, 52, 4)
	local paper = box(note, 84, 8, 368, 68, CREAM, 12)
	edge(paper, INK, 2.5)
	local noteTitle = text(paper, "", 12, 5, 346, 26, 21, INK)
	local noteLine = text(paper, "", 12, 30, 346, 34, 14.5, GREEN)
	noteLine.TextWrapped, noteLine.TextYAlignment = true, Enum.TextYAlignment.Top
	local noteId = 0

	local function drawForm(model: Ui.Model)
		formClock.Text = PartyText.clock(model.seconds)
		chosen.Text = tostring(model.max)
		local goal = stops[model.max].angle
		if goal ~= turned then
			turned = goal
			if GuiService.ReducedMotionEnabled then
				pointer.Rotation = goal
			else
				TweenService:Create(pointer, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Rotation = goal }):Play()
			end
		end
		for name, switch in switches do
			local on = name == model.access
			switch.top.BackgroundColor3 = if on then LIME else KEY
			switch.base.BackgroundColor3 = if on then LIME_LIP else CREAM_LIP
			switch.lamp.Visible, switch.mark.Visible = not on, on
		end
	end

	local function drawParty(model: Ui.Model)
		local words, moving = (PartyText.Phase :: any)[model.phase], model.phase ~= "Filling"
		if not words then
			return
		end
		roomName.Text = model.roomName
		for _, label in stubTitle do
			label.Text = words.title
		end
		stubClock.Text = if moving then words.line else PartyText.clock(model.seconds)
		stubClock.TextSize = if moving then 24 else 36
		chipText.Text = (PartyText.Access :: any)[model.access].title
		count.Text = `{#model.members}/{model.max}`
		for k, v in seats do
			local member = model.members[k]
			local invite = member == nil and model.isHost and not moving
			v.seat.Visible = k <= model.max
			v.seat.BackgroundTransparency = if member or invite then 0 else 0.5
			v.seat.AutoButtonColor, v.seat.Selectable = invite, invite
			v.name.Text = if member then member.name elseif invite then PartyText.Invite.seat else PartyText.EmptySeat
			v.name.TextColor3 = if member then INK else GREEN
			v.name.TextWrapped = member == nil -- a long name is shortened, never broken in half
			v.face.Image = if member then Ui.face(member.id) else ""
			v.plus.Visible, v.blank.Visible = invite, not invite and v.face.Image == ""
			v.tag.Visible = member ~= nil and (member.host or member.you)
			v.tagText.Text = if member and member.host then PartyText.Host else PartyText.You
			v.tag.BackgroundColor3 = if member and member.host then hex("FFD21F") else LIME
		end;
		(start.Parent :: Frame).Visible = model.isHost and not moving;
		(leave.Parent :: Frame).Visible = not moving
		side.Visible = moving or not model.isHost
		side.Text = if moving then PartyText.HoldOn else PartyText.GuestHint
	end

	return {
		render = function(model)
			latest = model
			if model.kind == "form" then
				drawForm(model)
			elseif model.kind == "party" then
				drawParty(model)
			end
			Ui.show(form, FORM_HOME, model.kind == "form", Vector2.new(0, 40))
			Ui.show(strip, STRIP_HOME, model.kind == "party", Vector2.new(0, 60))
			drawInvites(model)
		end,
		notice = function(title, line, tone)
			noteId += 1
			local id = noteId
			noteTitle.Text, noteLine.Text = title, line
			band.BackgroundColor3 = if tone == "Refused" then MAGENTA else hex("2F8FE8")
			for _, label in bandText do
				label.Text = if tone == "Refused" then "!" else "i"
			end
			note.Visible = false
			Ui.show(note, NOTE_HOME, true, Vector2.new(0, -40))
			task.delay(5, function()
				if id == noteId then
					note.Visible = false
				end
			end)
		end,
		focus = function()
			if form.Visible then
				return create
			end
			return if (start.Parent :: Frame).Visible then start else leave
		end,
	}
end

return PartyView
