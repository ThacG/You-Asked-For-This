--!strict
-- Plain building blocks for UI in the lobby and in runs, in the colours of docs/art/UI_STYLE.md. The second half is the cut paper of the
-- office screens: party panel, shop, boards, settings and invitations.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Common = ReplicatedStorage:WaitForChild("Common")
local Art = require(Common:WaitForChild("Art"))
local Published = require(Common:WaitForChild("Published"))
local Keys = require(Common:WaitForChild("Client"):WaitForChild("Keys"))
local Ui = require(script.Parent:WaitForChild("Ui"))

local Kit = {}
local make = Ui.make
local hex = Color3.fromHex

Kit.IVORY, Kit.CHARCOAL, Kit.SLATE, Kit.WELL = hex("EFE6D2"), hex("20262D"), hex("4B565F"), hex("11161B")
Kit.MINT, Kit.YELLOW, Kit.RED, Kit.BLUE, Kit.PAPER = hex("65F5BE"), hex("FFCA38"), hex("C92F2F"), hex("398AFF"), hex("FFFAF0")
Kit.WHITE, Kit.INK = Color3.new(1, 1, 1), hex("14181C")
Kit.HEAVY = Font.new("rbxasset://fonts/families/FredokaOne.json")
Kit.BOLD = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold)
Kit.Signal = { good = Kit.MINT, warn = Kit.YELLOW, danger = Kit.RED, info = Kit.BLUE } :: { [string]: Color3 }

function Kit.box(parent: Instance, x: number, y: number, w: number, h: number, color: Color3, px: number?): Frame
	local item = make("Frame", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = color }, parent)
	if px then
		make("UICorner", { CornerRadius = UDim.new(0, px) }, item)
	end
	return item
end

function Kit.text(parent: Instance, words: string, x: number, y: number, w: number, h: number, size: number, color: Color3, align: Enum.TextXAlignment?, font: Font?): TextLabel
	return make("TextLabel", {
		Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Text = words, TextSize = size, TextColor3 = color,
		FontFace = font or Kit.HEAVY, TextXAlignment = align or Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
	}, parent)
end

local function rivets(parent: Instance, inset: number, size: number)
	for i, at in { { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } } do
		local head = make("Frame", { Name = "Rivet", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(at[1], inset - at[1] * inset * 2, at[2], inset - at[2] * inset * 2), Size = UDim2.fromOffset(size, size), BackgroundColor3 = hex("8B959D") }, parent)
		make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, head)
		make("UIStroke", { Color = Kit.INK, Thickness = 1 }, head)
		make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -2, 0, 1.5), Rotation = i * 40, BackgroundColor3 = Kit.INK }, head)
	end
end

-- A plate on a thick darker lip, with a dark outline and a screw in each corner. After assets/previews/Concept_Prompt_Slots_A.jpg.
function Kit.plate(parent: Instance, x: number, y: number, w: number, h: number, color: Color3): Frame
	local base = Kit.box(parent, x, y, w, h, color:Lerp(Color3.new(), 0.55), 10)
	local top = Kit.box(base, 0, 0, w, h - 6, color, 10)
	top.Name = "Face"
	make("UIStroke", { Color = Kit.INK, Thickness = 2.5 }, base)
	make("UIGradient", { Color = ColorSequence.new(Kit.WHITE, Color3.new(0.93, 0.93, 0.93)), Rotation = 90 }, top)
	if h >= 60 then
		rivets(top, 10, 8)
	end
	return base
end

function Kit.button(parent: Instance, words: string, x: number, y: number, w: number, h: number, color: Color3, ink: Color3, size: number, act: () -> ()): TextButton
	local base = Kit.box(parent, x, y, w, h, color:Lerp(Color3.new(), 0.5), 8)
	base.Name = if words == "" then "Button" else words
	local face = make("TextButton", { Name = "Face", Size = UDim2.new(1, 0, 1, -6), BackgroundColor3 = color, Text = words, TextSize = size, TextColor3 = ink, FontFace = Kit.HEAVY, AutoButtonColor = true, TextTruncate = Enum.TextTruncate.AtEnd }, base)
	make("UICorner", { CornerRadius = UDim.new(0, 8) }, face)
	make("UIStroke", { Color = Kit.INK, Thickness = 2 }, base)
	make("UIGradient", { Color = ColorSequence.new(Kit.WHITE, Color3.new(0.88, 0.88, 0.88)), Rotation = 90 }, face)
	if w >= 130 and h >= 48 then
		rivets(face, 9, 7)
	end
	local function up()
		face.Position = UDim2.new()
	end
	face.MouseButton1Down:Connect(function()
		face.Position = UDim2.fromOffset(0, 4)
	end)
	face.MouseButton1Up:Connect(up)
	face.MouseLeave:Connect(up)
	face.Activated:Connect(act)
	return face
end

-- One scale for every piece. 830 x 345 is the space a design may use, chosen so the smallest text stays at 12 px on the smallest phones.
function Kit.fit(gui: ScreenGui, item: GuiObject)
	Ui.fit(gui, item, 830, 345, 0, 0)
end

function Kit.gui(name: string, order: number): ScreenGui
	local me = game:GetService("Players").LocalPlayer :: Player
	local gui = make("ScreenGui", { Name = name, ResetOnSpawn = false, DisplayOrder = order, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, me:WaitForChild("PlayerGui"))
	local function update()
		gui.Enabled = not me:GetAttribute("InCinematic") and not gui:GetAttribute("Off")
	end
	me:GetAttributeChangedSignal("InCinematic"):Connect(update)
	update()
	return gui
end

-- For a display that is only there sometimes. Set Enabled by hand and the end of the next film switches it on again.
function Kit.show(gui: ScreenGui, on: boolean)
	gui:SetAttribute("Off", if on then nil else true)
	gui.Enabled = on and not (game:GetService("Players").LocalPlayer :: Player):GetAttribute("InCinematic")
end

-- Cut paper, after assets/previews/ui/Concept_*.png -----------------------------------------------------------------------------------
Kit.CUT = {
	Coral = hex("E2583E"), Sun = hex("FFD45C"), Leaf = hex("7CC9A4"), Lilac = hex("D9A7C7"), Sky = hex("8DB8DC"), Plum = hex("8E3E7C"), Orange = hex("F2914A"),
	Mustard = hex("E9A92C"), Teal = hex("17575B"), Grey = hex("C9D6CF"), Brown = hex("9A6238"), White = hex("FFFDF6"), Ink = hex("20262D"), Red = hex("C92F2F"), Pine = hex("17694A"),
}
local CUT = Kit.CUT
Kit.COMIC = Font.new("rbxasset://fonts/families/LuckiestGuy.json")
Kit.HAND = Font.new("rbxasset://fonts/families/PermanentMarker.json")
Kit.PLAIN = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)
local TYPED, LOUD = Font.new("rbxasset://fonts/families/SpecialElite.json"), Font.new("rbxasset://fonts/families/Bangers.json")
Kit.Wide, Kit.High = 830, 450 -- the space every office screen is drawn in. Nothing on them is written smaller than 15.

-- Shapes that keep their edges at any size: the part that stretches, and how large the edges are drawn.
local SLICES: { [string]: { center: Rect, scale: number } } = {
	Paper = { center = Rect.new(70, 70, 954, 630), scale = 0.55 },
	Scrap = { center = Rect.new(26, 26, 230, 230), scale = 0.32 },
	Tab = { center = Rect.new(30, 52, 344, 118), scale = 0.42 },
	Strip = { center = Rect.new(44, 24, 468, 72), scale = 0.4 },
	Box = { center = Rect.new(200, 90, 800, 560), scale = 0.62 },
}

-- A picture of scripts/art/lobby_parts.py. Until it is uploaded, players outside Studio see a plain shape in its colour, never a hole.
function Kit.art(parent: Instance, name: string, x: number, y: number, w: number, h: number, color: Color3?, fade: number?): ImageLabel
	local file = `Office{name}.png`
	local slice = SLICES[name]
	local there = RunService:IsStudio() or Published.Pictures[file] ~= nil
	local item = make("ImageLabel", {
		Name = name, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = if there or not slice then 1 else fade or 0,
		BackgroundColor3 = color or hex("F4E6CB"), ImageColor3 = color or Kit.WHITE, ImageTransparency = fade or 0,
	}, parent)
	if there then
		item.Image = Art.of(file)
	end
	if slice then
		item.ScaleType, item.SliceCenter, item.SliceScale = Enum.ScaleType.Slice, slice.center, slice.scale
	end
	return item
end

export type Piece = { base: Frame, face: ImageLabel }

-- A piece of coloured paper with its white cut edge, lying a little above what is behind it. edge and drop: how wide, how high.
function Kit.piece(parent: Instance, shape: string, x: number, y: number, w: number, h: number, color: Color3, turn: number?, edge: number?, drop: number?): Piece
	local base = make("Frame", { Name = shape, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Rotation = turn or 0 }, parent)
	local wide, high = edge or 3, drop or 4
	if high > 0 then
		local shadow = Kit.art(base, shape, high * 0.4 - wide, high - wide, 0, 0, CUT.Ink, 0.62)
		shadow.Name, shadow.Size = "Shadow", UDim2.new(1, wide * 2, 1, wide * 2)
	end
	if wide > 0 then
		local rim = Kit.art(base, shape, -wide, -wide, 0, 0, CUT.White)
		rim.Name, rim.Size = "Edge", UDim2.new(1, wide * 2, 1, wide * 2)
	end
	local face = Kit.art(base, shape, 0, 0, 0, 0, color)
	face.Name, face.Size = "Face", UDim2.fromScale(1, 1)
	return { base = base, face = face }
end

-- What a controller has selected gets a thick blue frame, on every colour of paper.
local halo: Frame?
function Kit.halo(): Frame
	local ring = halo or make("Frame", { Name = "Halo", Position = UDim2.fromOffset(-5, -5), Size = UDim2.new(1, 10, 1, 10), BackgroundTransparency = 1 })
	if not halo then
		make("UICorner", { CornerRadius = UDim.new(0, 8) }, ring)
		make("UIStroke", { Color = hex("1F6FE0"), Thickness = 4 }, ring)
		halo = ring
	end
	return ring
end

export type Press = { base: Frame, key: TextButton, face: ImageLabel, set: (on: boolean, words: string?, color: Color3?) -> () }

-- A paper button. It is pushed down onto its shadow. set greys it out, and changes its words and its colour.
function Kit.press(parent: Instance, words: string, x: number, y: number, w: number, h: number, color: Color3, ink: Color3, size: number, act: () -> (), shape: string?, turn: number?): Press
	local base = make("Frame", { Name = "Press", Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Rotation = turn or 0 }, parent)
	local kind = shape or "Scrap"
	local shadow = Kit.art(base, kind, -1, 3, w + 6, h + 5, CUT.Ink, 0.6)
	shadow.Name = "Shadow"
	local top = make("Frame", { Name = "Top", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, base)
	Kit.art(top, kind, -3, -3, w + 6, h + 6, CUT.White).Name = "Edge"
	local face = Kit.art(top, kind, 0, 0, w, h, color)
	face.Name = "Face"
	local key = make("TextButton", { Name = "Key", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, AutoButtonColor = false, Text = words, TextSize = size, TextColor3 = ink, FontFace = Kit.COMIC, TextWrapped = true, SelectionImageObject = Kit.halo() }, top)
	local on, plain = true, color
	local function show(down: boolean, near: boolean)
		top.Position = UDim2.fromOffset(if down then 2 else 0, if down then 4 else 0)
		local tint = if near and on then plain:Lerp(CUT.White, 0.28) else plain
		face.ImageColor3, face.BackgroundColor3 = tint, tint
	end
	key.MouseButton1Down:Connect(function()
		show(on, true)
	end)
	key.MouseButton1Up:Connect(function()
		show(false, true)
	end)
	key.MouseEnter:Connect(function()
		show(false, true)
	end)
	key.MouseLeave:Connect(function()
		show(false, false)
	end)
	key.Activated:Connect(function()
		if on then
			act()
		end
	end)
	return {
		base = base, key = key, face = face,
		set = function(now: boolean, text: string?, paint: Color3?)
			if on ~= now then
				key:SetAttribute("Off", if now then nil else os.clock()) -- since when it is greyed out, see ClickController
			end
			on, plain = now, if now then paint or color else CUT.Grey
			key.Text = text or key.Text
			key.TextTransparency, key.TextColor3 = if now then 0 else 0.4, if now then ink else CUT.Ink
			show(false, false)
		end,
	}
end

-- A title cut out of newspapers: every letter on its own scrap. h is the height of a scrap. Returns how wide it became.
local SCRAPS = {
	{ paper = CUT.Coral, ink = CUT.White, font = Kit.COMIC, turn = -6 }, { paper = CUT.White, ink = CUT.Ink, font = TYPED, turn = 4 }, { paper = CUT.Sun, ink = CUT.Ink, font = Kit.HAND, turn = -3 },
	{ paper = CUT.Leaf, ink = CUT.Ink, font = Kit.COMIC, turn = 5 }, { paper = CUT.Plum, ink = CUT.White, font = Kit.COMIC, turn = -4 }, { paper = CUT.White, ink = CUT.Ink, font = Kit.HAND, turn = 3 },
	{ paper = CUT.Ink, ink = CUT.Sun, font = LOUD, turn = -5 },
}
function Kit.scraps(parent: Instance, words: string, x: number, y: number, h: number): number
	local at = x
	for i = 1, #words do
		local letter = string.sub(words, i, i)
		if letter == " " then
			at += h * 0.28
			continue
		end
		local look = SCRAPS[(i - 1) % #SCRAPS + 1]
		local w = h * (if letter == "I" or letter == "!" then 0.52 elseif letter == "W" or letter == "M" then 0.92 else 0.76)
		local scrap = Kit.piece(parent, "Scrap", at, y + (i % 3) * h * 0.07, w, h, look.paper, look.turn, 0, 5)
		make("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, if look.font == TYPED then 0.54 else 0.52), Size = UDim2.fromScale(1.3, 1), BackgroundTransparency = 1, Text = letter, TextSize = h * (if look.font == Kit.HAND then 0.82 else 0.94), TextColor3 = look.ink, FontFace = look.font }, scrap.face)
		at += w + 1
	end
	return at - x
end

-- A stroke of marker with words on it, for the one thing that matters most in its part of the screen.
function Kit.marker(parent: Instance, words: string, x: number, y: number, w: number, h: number, size: number, color: Color3?): (TextLabel, ImageLabel)
	local stroke = Kit.art(parent, "Strip", x, y, w, h, color or CUT.Sun)
	stroke.Rotation = -1
	local label = Kit.text(stroke, words, 0, 0, 0, 0, size, CUT.Ink, Enum.TextXAlignment.Center, Kit.COMIC)
	label.Position, label.Size, label.TextWrapped = UDim2.fromOffset(12, 1), UDim2.new(1, -24, 1, 0), true
	return label, stroke
end

-- The circle a pen draws around the chosen answer.
function Kit.circle(parent: GuiObject): Frame
	local ring = make("Frame", { Name = "Chosen", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 6, 1, 4), Rotation = -3, BackgroundTransparency = 1 }, parent)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, ring)
	make("UIStroke", { Color = CUT.Ink, Thickness = 3 }, ring)
	return ring
end

export type Tabs = { set: (string) -> (), keys: { [string]: TextButton }, step: (number) -> () }

-- Paper tabs down the right side. The chosen one is pulled out. Each takes 58 of height, which is a thumb on the smallest phone.
function Kit.tabs(parent: Instance, x: number, y: number, list: { { id: string, name: string, color: Color3, gap: number? } }, pick: (string) -> ()): Tabs
	local keys: { [string]: TextButton }, pieces: { [string]: Piece } = {}, {}
	local chosen = ""
	local at = y
	local function fit(word: string, room: number, most: number): number -- one line, however long the word is. Counted here, since a limit on scaled text would not grow with the screen
		return math.min(most, room / (#word * 0.7))
	end
	for _, tab in list do
		at += tab.gap or 0
		local key = make("TextButton", { Name = tab.id, Position = UDim2.fromOffset(x, at), Size = UDim2.fromOffset(142, 58), BackgroundTransparency = 1, AutoButtonColor = false, Text = "", SelectionImageObject = Kit.halo() }, parent)
		key:SetAttribute("Sfx", "TabPull")
		local piece = Kit.piece(key, "Tab", 0, 3, 122, 50, tab.color, 0, 3, 4)
		local label = Kit.text(piece.face, tab.name, 0, 0, 0, 0, 19, CUT.Ink, Enum.TextXAlignment.Center, Kit.COMIC)
		label.Position, label.Size, label.TextWrapped, label.TextTruncate = UDim2.fromOffset(18, 1), UDim2.new(1, -22, 1, 0), false, Enum.TextTruncate.None
		label.Name, label.TextSize = "Word", fit(tab.name, 100, 19)
		key.Activated:Connect(function()
			pick(tab.id)
		end)
		keys[tab.id], pieces[tab.id] = key, piece
		at += 58
	end
	local function set(id: string)
		chosen = id
		for name, piece in pieces do
			local on = name == id
			piece.base.Size = UDim2.fromOffset(if on then 142 else 122, 50)
			piece.base.Rotation = if on then -2 else 0
			local label = piece.face:FindFirstChild("Word") :: TextLabel
			label.TextSize = if on then fit(label.Text, 120, 22) else fit(label.Text, 100, 19)
		end
	end
	return {
		set = set, keys = keys,
		step = function(by: number)
			for i, tab in list do
				if tab.id == chosen then
					pick(list[(i - 1 + by) % #list + 1].id)
					return
				end
			end
		end,
	}
end

-- One scale for a whole office screen. A phone gives it everything, larger screens keep some of the world around it.
function Kit.fill(gui: ScreenGui, panel: GuiObject)
	local scale = make("UIScale", {}, panel)
	Ui.sized(gui, function()
		local room = gui.AbsoluteSize
		local share = math.min(1, (1 - 0.16 * math.clamp((room.Y - 480) / 240, 0, 1)) * Ui.text())
		scale.Scale = math.clamp(math.min((room.X - 8) * share / Kit.Wide, (room.Y - 4) * share / Kit.High), 0.4, 2.4)
	end)
end

export type Desk = { panel: Frame, show: (boolean) -> () }

-- An office screen. Only the paper itself takes clicks: the world around it stays bright and nothing invisible lies over it (Thac, 1 January 2027).
function Kit.desk(gui: ScreenGui, name: string): Desk
	gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets -- a phone needs the height beside Roblox's own buttons
	local home = UDim2.fromScale(0.5, 0.5)
	local panel = make("Frame", { Name = name, AnchorPoint = Vector2.new(0.5, 0.5), Position = home, Size = UDim2.fromOffset(Kit.Wide, Kit.High), BackgroundTransparency = 1, Active = true, Visible = false }, gui)
	Kit.fill(gui, panel)
	return {
		panel = panel,
		show = function(on: boolean)
			Ui.show(panel, home, on, Vector2.new(0, 46))
		end,
	}
end

-- A strip of paper that says something for three seconds, green when it went well and red when not.
function Kit.note(parent: Instance, x: number, y: number, w: number): (words: string, good: boolean) -> ()
	local note = Kit.piece(parent, "Strip", x, y, w, 36, CUT.Red, -0.6, 0, 3)
	local label = Kit.text(note.face, "", 12, 0, w - 24, 36, 17, CUT.White, Enum.TextXAlignment.Center, Kit.PLAIN)
	note.base.Name, note.base.Visible, note.base.ZIndex = "Note", false, 8
	local said = 0
	return function(words, good)
		said += 1
		local mine = said
		label.Text, label.TextSize = words, Kit.size(words, w - 24, 17)
		if not good then
			script.Parent:SetAttribute("Refused", said + os.clock()) -- heard by ClickController
		end
		note.face.ImageColor3 = if good then CUT.Pine else CUT.Red
		note.face.BackgroundColor3, note.base.Visible = note.face.ImageColor3, true
		task.delay(3, function()
			if said == mine then
				note.base.Visible = false
			end
		end)
	end
end

-- The round button that closes a screen.
function Kit.close(parent: Instance, x: number, y: number, act: () -> ()): TextButton
	local key = make("TextButton", { Name = "Close", Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(58, 58), BackgroundTransparency = 1, AutoButtonColor = false, Text = "", SelectionImageObject = Kit.halo() }, parent)
	local shadow = Kit.box(key, 9, 11, 44, 44, CUT.Ink, 22)
	shadow.BackgroundTransparency = 0.6
	local face = Kit.box(key, 7, 7, 44, 44, CUT.White, 22)
	for _, turn in { 45, -45 } do
		local bar = Kit.box(face, 22, 22, 28, 7, CUT.Ink, 3)
		bar.AnchorPoint, bar.Rotation = Vector2.new(0.5, 0.5), turn
	end
	key:SetAttribute("Sfx", "") -- the screen makes its own noise when it is put away
	key.Activated:Connect(act)
	return key
end

-- Keys that only work while a panel is up. They swallow the press, so nothing else happens with it.
-- list: by key code, or by the setting of a key such as "KeyUse". priority: give a higher one to what has to win while it is open.
function Kit.keys(gui: ScreenGui, panel: GuiObject, list: { [any]: () -> () }, priority: number?)
	local context = Instance.new("InputContext")
	context.Name, context.Priority, context.Sink, context.Enabled = panel.Name .. "Keys", priority or 2100, true, panel.Visible
	for code, act in list do
		local action = Instance.new("InputAction")
		action.Name, action.Type = if type(code) == "string" then code else code.Name, Enum.InputActionType.Bool
		Keys.attach(action, code)
		action.Parent = context
		action.Pressed:Connect(act)
	end
	context.Parent = gui
	panel:GetPropertyChangedSignal("Visible"):Connect(function()
		context.Enabled = panel.Visible
	end)
end

-- One office screen at a time. The attribute OfficeScreen of the own player says which. Kit.open(nil) closes whatever is open.
function Kit.open(name: string?)
	Players.LocalPlayer:SetAttribute("OfficeScreen", name)
end
function Kit.follow(name: string, set: (boolean) -> ())
	local me = Players.LocalPlayer
	me:GetAttributeChangedSignal("OfficeScreen"):Connect(function()
		set(me:GetAttribute("OfficeScreen") == name)
	end)
end

-- The office screens about yourself. They share their tabs, so one leads to the other.
Kit.Own = { { id = "Stuff", name = "LOOT", color = CUT.Sun }, { id = "Items", name = "ITEMS", color = CUT.Orange }, { id = "Skills", name = "ABILITIES", color = CUT.Lilac }, { id = "Index", name = "INDEX", color = CUT.Leaf }, { id = "File", name = "PROFILE", color = CUT.Sky } }

-- A size at which these words fit into so many lines of this width. Counted here, since a limit on scaled text would not grow with the screen.
function Kit.size(words: string, room: number, most: number, lines: number?): number
	return math.clamp(room * (lines or 1) * (if (lines or 1) > 1 then 0.82 else 1) / (math.max(1, utf8.len(words) or #words) * 0.62), 11, most)
end

-- The dashed line around a coupon.
function Kit.coupon(parent: Instance, x: number, y: number, w: number, h: number)
	local function line(length: number, across: boolean, at: number)
		local count = math.floor(length / 19)
		local step = (length - 11) / count
		for i = 0, count do
			Kit.box(parent, if across then x + i * step else x + at, if across then y + at else y + i * step, if across then 11 else 2.5, if across then 2.5 else 11, CUT.Ink)
		end
	end
	line(w, true, 0)
	line(w, true, h - 2.5)
	line(h, false, 0)
	line(h, false, w - 2.5)
end

function Kit.money(amount: number): string
	local digits = tostring(math.floor(math.abs(amount)))
	local grouped = digits:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
	return `{if amount < 0 then "-" else ""}${grouped}`
end

return Kit
