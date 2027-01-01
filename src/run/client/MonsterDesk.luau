--!strict
-- The screens of a Monster shift: three personnel files to pick from, the sign and the two buttons of whoever is the monster, and the
-- plaque with the points. After assets/previews/Concept_MonsterShift_A.png. MonsterView says what to show, nothing is decided here.
local Input = game:GetService("UserInputService")
local Players = game:GetService("Players")
local Replicated = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Shared = Replicated:WaitForChild("Run")
local RunText = require(Shared:WaitForChild("RunText"))
local Shift = require(Shared:WaitForChild("MonsterShift"))
local Hardware = require(script.Parent:WaitForChild("Hardware"))
local Icons = require(script.Parent:WaitForChild("Icons"))
local Kit = require(script.Parent:WaitForChild("Kit"))
local State = require(script.Parent:WaitForChild("State"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local Desk = {}
local make = Ui.make
local TEXT = RunText.Shift
local CENTER, RIGHT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Right
local GOLD, WOOD = Color3.fromHex("E2A93B"), Color3.fromHex("5A3322")
local TAPE = Color3.fromHex("F4D26A")
local SWING = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local FAR = 120 -- studs that fit on the bar
local AWARD = 7 -- seconds the plaque stays up at the very end
local me = Players.LocalPlayer

-- One to three, for the dots on a file. From the same numbers the monster really has.
function Desk.traits(kind: string): { number }
	local move = Shift.Moves[kind]
	return {
		if move.pace > 20 then 3 elseif move.pace > 15 then 2 else 1,
		if move.reach > 8 then 3 elseif move.reach > 5.5 then 2 else 1,
		if move.rest < 1.8 then 3 elseif move.rest < 2.2 then 2 else 1,
	}
end

-- The crew with their points, the best first. Whoever has left keeps the points.
function Desk.rows(s: any, crew: { any }): { { id: number, name: string, points: number } }
	local rows, named = {}, {}
	for _, mate in crew do
		named[tostring(mate.id)] = mate.name
	end
	for id, points in s.scores do
		table.insert(rows, { id = tonumber(id) :: number, name = named[id] or TEXT.Away, points = points })
	end
	table.sort(rows, function(a, b)
		return if a.points == b.points then a.id < b.id else a.points > b.points
	end)
	return rows
end

local function put(item: GuiObject, x: number, y: number, w: number, h: number)
	item.Position, item.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
end

local function round(item: GuiObject, px: number)
	make("UICorner", { CornerRadius = UDim.new(0, px) }, item)
end

local function line(item: GuiObject, color: Color3, wide: number)
	make("UIStroke", { Color = color, Thickness = wide, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, item)
end

-- White letters with a dark edge, for steel.
local function loud(label: TextLabel): TextLabel
	make("UIStroke", { Color = Hardware.INK, Thickness = 2.5 }, label)
	return label
end

local function group(gui: ScreenGui, name: string): Frame
	return make("Frame", { Name = name, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Visible = false }, gui)
end

-- A steel sign with words and a clock that gets a new size from put.
type Sign = { base: Frame, words: TextLabel, time: TextLabel, lay: (number, number, number, number) -> () }
local function signOf(parent: Instance, size: number): Sign
	local base = make("Frame", { Name = "Sign", BackgroundTransparency = 1, ZIndex = 5 }, parent)
	local item = { base = base }  :: any
	item.lay = function(x: number, y: number, w: number, h: number)
		put(base, x, y, w, h)
		base:ClearAllChildren()
		Hardware.chains(base, w, 54)
		local steel = Hardware.steel(base, 0, 0, w, h, 10)
		item.words = loud(Kit.text(steel, "", 24, 0, w - 136, h, size, Kit.WHITE))
		item.time = Kit.text(Hardware.window(steel, w - 106, h / 2 - 19, 82, 38), "", 0, 0, 76, 32, 26, Kit.YELLOW, CENTER)
	end
	return item
end

-- Three files ---------------------------------------------------------------------------------------------------------------------------
type File = { paper: Frame, torn: { GuiObject }, edge: Frame, tick: Frame, key: TextButton, name: TextLabel, rows: { Frame }, tag: Frame, move: TextLabel, icon: Frame?, head: GuiObject?, hook: Frame, kind: string?, home: UDim2 }

local function fileOf(panel: Frame, i: number): File
	local paper = Hardware.paper(panel, 0, 0, 214, 296, 12)
	local face = paper:FindFirstChild("Face") :: Frame
	local torn = {}
	for _, item in paper:GetChildren() do
		if item ~= face and item:IsA("GuiObject") and item.Rotation == 45 then
			table.insert(torn, item)
		end
	end
	local edge = make("Frame", { Name = "Edge", Position = UDim2.fromOffset(-11, -11), Size = UDim2.new(1, 22, 1, 24), BackgroundColor3 = Kit.MINT, ZIndex = 0, Visible = false }, paper)
	round(edge, 14)
	line(edge, Hardware.INK, 3)
	local hook = make("Frame", { Name = "Hook", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(20, 40), BackgroundColor3 = Hardware.STEEL_LIGHT, ZIndex = 1 }, paper)
	round(hook, 5)
	line(hook, Hardware.INK, 2)
	local rows = {}
	for row, words in TEXT.Traits do
		local base = make("Frame", { Name = words, BackgroundTransparency = 1 }, face)
		Kit.text(base, words, 0, 0, 100, 24, 17, Kit.INK)
		for dot = 1, 3 do
			local pip = make("Frame", { Name = "Dot" .. dot, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, (dot - 3) * 20, 0.5, 0), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = Kit.INK }, base)
			round(pip, 7)
			line(pip, Kit.INK, 2)
		end
		make("Frame", { Name = "Rule", Position = UDim2.new(0, 0, 1, 1), Size = UDim2.new(1, 0, 0, 1.5), BackgroundColor3 = Kit.SLATE, BackgroundTransparency = 0.6 }, base)
		rows[row] = base
	end
	local tag = make("Frame", { Name = "Move", Rotation = 1.5 - i, BackgroundColor3 = Kit.YELLOW }, face)
	round(tag, 3)
	line(tag, Kit.INK, 2)
	local tape = make("Frame", { Name = "Tape", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(20, 10), Size = UDim2.fromOffset(62, 17), Rotation = -32, BackgroundColor3 = TAPE, BackgroundTransparency = 0.12, ZIndex = 4 }, paper)
	tape.Name = "Tape"
	local tick = Hardware.lamp(paper, UDim2.new(1, -4, 0, 4), 50, 9)
	tick.set(Kit.MINT, "Tick")
	tick.base.Visible = false
	local key = make("TextButton", { Name = "Pick" .. i, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 10, SelectionImageObject = Kit.halo() }, paper)
	key.Activated:Connect(function()
		State.ask("Vote", i)
	end)
	return {
		paper = paper, torn = torn, edge = edge, tick = tick.base, key = key, hook = hook, rows = rows, tag = tag, home = UDim2.new(),
		name = Kit.text(face, "", 0, 0, 10, 10, 30, Kit.INK, CENTER), move = Kit.text(tag, "", 46, 0, 10, 10, 22, Kit.INK),
	}
end

local function fill(file: File, kind: string)
	if file.kind == kind then
		return
	end
	file.kind = kind
	local word = RunText.name(kind):upper()
	file.name.Text, file.name.TextSize = word, Kit.size(word, file.name.Size.X.Offset - 4, 30)
	for row, count in Desk.traits(kind) do
		for dot = 1, 3 do
			(file.rows[row]:FindFirstChild("Dot" .. dot) :: Frame).BackgroundTransparency = if dot <= count then 0 else 1
		end
	end
	for _, old in { file.icon :: any, file.head :: any } do
		old:Destroy()
	end
	local move = Shift.Moves[kind].move
	file.move.Text = TEXT.Moves[move]
	file.icon = Hardware.icon(file.tag, move, UDim2.new(0, 25, 0.5, 0), 25, Kit.INK)
	file.head = Icons.being(file.paper, kind, UDim2.fromOffset(0, 0), 10)
	if file.head then
		(file.head :: GuiObject).ZIndex = 6
	end
end

-- The plaque ---------------------------------------------------------------------------------------------------------------------------
type Row = { base: Frame, photo: ImageLabel, name: TextLabel, points: TextLabel, seat: Frame }
type Plaque = { base: Frame, title: TextLabel, photo: ImageLabel, name: TextLabel, points: TextLabel, sticker: GuiObject?, kind: string? }

local function plaqueOf(panel: Frame): Plaque
	local base = make("Frame", { Name = "Plaque", Size = UDim2.fromOffset(330, 384), Rotation = -1.6, BackgroundTransparency = 1 }, panel)
	for side = -1, 1, 2 do -- the string it hangs on
		local string_ = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(165 + side * 42, 6), Size = UDim2.fromOffset(96, 4), Rotation = side * 24, BackgroundColor3 = Hardware.STRING }, base)
		line(string_, Hardware.INK, 1.5)
	end
	Hardware.screw(base, UDim2.fromOffset(165, -13), 15, 30, 3)
	local wood = Kit.box(base, 10, 26, 310, 354, WOOD, 14)
	line(wood, Hardware.INK, 4)
	make("UIGradient", { Color = ColorSequence.new(Kit.WHITE, Color3.new(0.7, 0.7, 0.7)), Rotation = 90 }, wood)
	local inner = make("Frame", { Position = UDim2.fromOffset(9, 9), Size = UDim2.new(1, -18, 1, -18), BackgroundTransparency = 1 }, wood)
	round(inner, 9)
	line(inner, GOLD, 2.5)
	for side = -1, 1, 2 do -- laurel
		for leaf = 0, 5 do
			local bit = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(165 + side * (126 - math.abs(leaf - 2.5) * 3.5), 238 - leaf * 21), Size = UDim2.fromOffset(11, 25), Rotation = side * (if leaf % 2 == 0 then 38 else -14), BackgroundColor3 = GOLD, ZIndex = 2 }, base)
			round(bit, 12)
			line(bit, Hardware.INK, 1.5)
		end
	end
	local photo = Kit.box(base, 77, 86, 176, 168, Kit.PAPER, 3)
	photo.Rotation, photo.ZIndex = 3, 3
	line(photo, Hardware.INK, 2.5)
	local picture = make("ImageLabel", { Name = "Face", Position = UDim2.fromOffset(9, 9), Size = UDim2.new(1, -18, 1, -18), BackgroundColor3 = Kit.BLUE:Lerp(Hardware.INK, 0.45), ScaleType = Enum.ScaleType.Crop }, photo)
	local head = Kit.box(base, -2, 34, 334, 54, GOLD, 8)
	head.Rotation, head.ZIndex = -2, 4
	line(head, Hardware.INK, 3)
	make("UIGradient", { Color = ColorSequence.new(Kit.WHITE, Color3.new(0.84, 0.84, 0.84)), Rotation = 90 }, head)
	for side = 0, 1 do
		Hardware.screw(head, UDim2.new(side, 14 - side * 28, 0.5, 0), 10, 40 + side * 60, 5)
	end
	local title = Kit.text(head, "", 26, 0, 282, 54, 24, Hardware.INK, CENTER)
	title.TextTruncate = Enum.TextTruncate.None
	local plate = Kit.box(base, 52, 262, 226, 40, GOLD, 6)
	plate.ZIndex = 4
	line(plate, Hardware.INK, 2.5)
	local name = Kit.text(plate, "", 10, 0, 206, 40, 26, Hardware.INK, CENTER)
	local well = Kit.box(base, 40, 310, 250, 54, Kit.WELL, 8)
	well.ZIndex = 4
	line(well, GOLD, 3)
	local points = Kit.text(well, "", 0, 0, 250, 54, 36, Kit.YELLOW, CENTER)
	points.RichText = true
	return { base = base, title = title, photo = picture, name = name, points = points }
end

-- Paper snips for the winner. They fall once and are gone.
local function cheer(gui: ScreenGui)
	if Ui.calm() then
		return
	end
	local random = Random.new()
	for i = 1, 36 do
		local snip = make("Frame", { Name = "Snip", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(random:NextNumber(0.05, 0.95), -0.05), Size = UDim2.fromOffset(random:NextInteger(8, 14), random:NextInteger(5, 9)), Rotation = random:NextInteger(0, 180), BackgroundColor3 = ({ Kit.MINT, Kit.YELLOW, Kit.RED, Kit.BLUE, Kit.PAPER })[i % 5 + 1], ZIndex = 20 }, gui)
		local fall = TweenService:Create(snip, TweenInfo.new(random:NextNumber(1.6, 3), Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, random:NextNumber(0, 0.7)), { Position = snip.Position + UDim2.fromScale(random:NextNumber(-0.08, 0.08), 1.15), Rotation = snip.Rotation + random:NextInteger(-540, 540) })
		fall.Completed:Once(function()
			snip:Destroy()
		end)
		fall:Play()
	end
end

-- The two buttons of the monster --------------------------------------------------------------------------------------------------------
type Button = { push: any, size: number, icon: string, sweep: Frame, halves: { UIGradient }, badge: TextLabel, key: TextLabel, color: Color3 }

local function buttonOf(parent: Frame, name: string, icon: string, size: number, x: number, y: number, color: Color3, act: () -> ()): Button
	local push = Hardware.round(parent, name, icon, size, act)
	push.base.Position = UDim2.fromOffset(x, y)
	push.tint(color)
	local sweep = make("Frame", { Name = "Sweep", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 8, Visible = false }, push.face)
	local halves = {}
	for side = 0, 1 do -- the right half first, then the left one
		local window = make("Frame", { Position = UDim2.fromScale(if side == 0 then 0.5 else 0, 0), Size = UDim2.fromScale(0.5, 1), BackgroundTransparency = 1, ClipsDescendants = true }, sweep)
		local disc = make("Frame", { Position = UDim2.fromScale(if side == 0 then -1 else 0, 0), Size = UDim2.fromScale(2, 1), BackgroundColor3 = Hardware.INK }, window)
		make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, disc)
		halves[side + 1] = make("UIGradient", { Rotation = side * 180, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.499, 1), NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(1, 0.35) }) }, disc)
	end
	local badge = Kit.text(push.base, "", 0, 0, 36, 36, 22, Kit.WHITE, CENTER)
	badge.Name, badge.AnchorPoint, badge.Position, badge.ZIndex, badge.BackgroundTransparency, badge.BackgroundColor3 = "Wait", Vector2.new(0.5, 0.5), UDim2.fromScale(0.87, 0.13), 9, 0, Hardware.INK
	round(badge, 18)
	line(badge, Hardware.STEEL_LIGHT, 2.5)
	local key = Kit.text(push.base, "", 0, 0, 46, 26, 17, Hardware.INK, CENTER)
	key.Name, key.AnchorPoint, key.Position, key.ZIndex, key.BackgroundTransparency, key.BackgroundColor3 = "Key", Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 1, -3), 9, 0, Kit.IVORY
	round(key, 6)
	line(key, Hardware.INK, 2)
	return { push = push, size = size, icon = icon, sweep = sweep, halves = halves, badge = badge, key = key, color = color }
end

local function show(button: Button, icon: string, words: string, left: number, all: number, hint: string)
	if button.icon ~= icon then
		local old = button.push.face:FindFirstChild(button.icon)
		if old then
			old:Destroy()
		end
		button.icon = icon
		Hardware.icon(button.push.face, icon, UDim2.fromScale(0.5, 0.38), button.size * 0.36, Hardware.INK)
	end
	button.push.label.Text, button.push.label.TextSize = words, Kit.size(words, button.size * 0.62, 17)
	local gone = math.clamp(1 - left / math.max(all, 0.1), 0, 1)
	button.sweep.Visible, button.badge.Visible = left > 0.05, left > 0.95
	button.badge.Text = tostring(math.ceil(left))
	button.halves[1].Rotation, button.halves[2].Rotation = math.clamp(gone * 360, 0, 180), math.clamp(gone * 360, 180, 360)
	button.key.Visible, button.key.Text = hint ~= "", hint
end

export type Screens = { draw: (any, string?, boolean, boolean, number, number?) -> (), open: () -> boolean, stick: (Vector2?, Vector2) -> () }

function Desk.new(gui: ScreenGui, press: (string) -> ()): Screens
	local tall: boolean? = nil
	-- Picking
	local picker = group(gui, "Picker")
	local pickerScale = make("UIScale", {}, picker)
	local pickSign = signOf(picker, 32)
	local rail = Kit.box(picker, 20, 88, 760, 13, Hardware.STEEL_LIGHT, 6)
	line(rail, Hardware.INK, 2.5)
	make("UIGradient", { Color = ColorSequence.new(Kit.WHITE, Color3.new(0.55, 0.55, 0.55)), Rotation = 90 }, rail)
	local files: { File } = {}
	for i = 1, 3 do
		files[i] = fileOf(picker, i)
	end
	local tip = make("Frame", { Name = "Tip", BackgroundColor3 = Kit.YELLOW, Rotation = -0.5, ZIndex = 9 }, picker)
	round(tip, 3)
	line(tip, Hardware.INK, 2)
	local tipLine = Kit.text(tip, "", 0, 0, 10, 10, 17, Hardware.INK, CENTER)
	tipLine.Size = UDim2.fromScale(1, 1)
	-- The points
	local board = group(gui, "Points")
	local boardScale = make("UIScale", {}, board)
	local plaque = plaqueOf(board)
	local boardSign = signOf(board, 24)
	local list = Hardware.paper(board, 0, 0, 424, 304)
	local rows: { Row } = {}
	for i = 1, 4 do
		local base = make("Frame", { Name = "Row" .. i, BackgroundTransparency = 1, ZIndex = 4 }, list)
		local photo = make("ImageLabel", { Name = "Face", Position = UDim2.fromOffset(0, 8), Size = UDim2.fromOffset(50, 50), BackgroundColor3 = Kit.BLUE:Lerp(Hardware.INK, 0.45) }, base)
		round(photo, 25)
		line(photo, Hardware.INK, 2)
		local chip = Kit.box(base, 276, 14, 110, 38, Kit.WELL, 7)
		local points = Kit.text(chip, "", 0, 0, 100, 38, 23, Kit.YELLOW, RIGHT)
		points.RichText = true
		if i < 4 then
			make("Frame", { Name = "Rule", Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = Kit.SLATE, BackgroundTransparency = 0.6 }, base)
		end
		rows[i] = { base = base, photo = photo, name = Kit.text(base, "", 62, 8, 160, 50, 23, Kit.INK), points = points, seat = make("Frame", { Name = "Was", Position = UDim2.fromOffset(226, 10), Size = UDim2.fromOffset(46, 46), BackgroundTransparency = 1 }, base) }
	end
	-- Being it
	local top = make("Frame", { Name = "Hunt", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(500, 104), BackgroundTransparency = 1, Visible = false }, gui)
	top:AddTag("HudBoard")
	local topScale = make("UIScale", {}, top)
	local clock = Kit.text(Hardware.window(Hardware.steel(top, 2, 2, 124, 54, 10, true), 9, 8, 106, 38), "", 0, 0, 100, 32, 28, Kit.YELLOW, CENTER)
	local job = Hardware.paper(top, 140, 6, 220, 42)
	local jobLine = Kit.text(job, "", 8, 0, 204, 42, 19, Hardware.INK, CENTER)
	jobLine.ZIndex, jobLine.TextWrapped, jobLine.TextTruncate = 4, true, Enum.TextTruncate.None
	for side = 0, 1 do
		local tape = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(side, side), Size = UDim2.fromOffset(38, 13), Rotation = -32, BackgroundColor3 = TAPE, BackgroundTransparency = 0.1, ZIndex = 5 }, job)
		tape.Name = "Tape"
	end
	local score = Kit.text(Hardware.window(Hardware.steel(top, 374, 2, 124, 54, 10, true), 9, 8, 106, 38), "", 0, 0, 100, 32, 24, Kit.YELLOW, CENTER)
	score.RichText = true
	local bar = Hardware.steel(top, 2, 68, 496, 30, 9, true)
	local exit = Kit.box(bar, 6, 4, 30, 22, Kit.MINT, 4)
	line(exit, Hardware.INK, 2)
	Hardware.icon(exit, "House", UDim2.fromScale(0.5, 0.48), 16, Hardware.INK)
	local track = Kit.box(bar, 44, 8, 442, 14, Kit.MINT, 5)
	line(track, Hardware.INK, 2)
	local red = make("Frame", { Name = "Keep", Size = UDim2.fromScale(Shift.Door / FAR, 1) }, track)
	round(red, 5)
	red.BackgroundColor3, red.ClipsDescendants = Kit.RED, true
	for i = 0, 6 do
		make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, i * 18 + 4, 0.5, 0), Size = UDim2.fromOffset(6, 30), Rotation = 30, BackgroundColor3 = Hardware.INK }, red)
	end
	local mark = make("Frame", { Name = "You", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(44, 44), BackgroundTransparency = 1, ZIndex = 6 }, track)
	local marked: string? = nil
	local thumbs = make("Frame", { Name = "Thumbs", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -16), Size = UDim2.fromOffset(244, 132), BackgroundTransparency = 1, Visible = false }, gui)
	local thumbScale = make("UIScale", {}, thumbs)
	local hit = buttonOf(thumbs, "Attack", "Claw", 124, 180, 66, Kit.RED:Lerp(Color3.fromHex("FF5A4A"), 0.6), function()
		press("Attack")
	end)
	local special = buttonOf(thumbs, "Special", "Honk", 98, 56, 78, Kit.YELLOW, function()
		press("Special")
	end)

	-- Where the thumb steers, faint until it is used
	local ring = make("Frame", { Name = "Stick", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(118, 118), BackgroundColor3 = Hardware.INK, BackgroundTransparency = 0.6, Visible = false }, gui)
	round(ring, 59)
	local ringLine = make("UIStroke", { Color = Kit.IVORY, Thickness = 3, Transparency = 0.5 }, ring)
	local knob = make("Frame", { Name = "Knob", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(52, 52), BackgroundColor3 = Kit.IVORY }, ring)
	round(knob, 26)
	line(knob, Hardware.INK, 2.5)

	local picked: number? = nil
	local function stand(instant: boolean?)
		for i, file in files do
			local mine = picked == i
			file.edge.Visible, file.tick.Visible = mine, mine
			file.paper.ZIndex = if mine then 3 else 2
			local at = file.home + UDim2.fromOffset(0, if mine and not tall then 10 else 0)
			if instant or Ui.calm() then
				file.paper.Position = at
			else
				TweenService:Create(file.paper, SWING, { Position = at }):Play()
			end
		end
	end

	local function heads()
		for _, file in files do
			if file.head then
				put(file.head, if tall then 76 else 107, if tall then 66 else 62, if tall then 138 else 156, if tall then 138 else 156)
			end
		end
	end

	local function layout()
		local size = gui.AbsoluteSize
		tall = size.Y > size.X
		local w, h = if tall then 440 else 800, if tall then 660 else 452
		picker.Size = UDim2.fromOffset(w, h)
		pickerScale.Scale = math.min(1.5, (size.X - 12) / w, (size.Y - 10) / h)
		pickSign.lay(if tall then 8 else 130, 10, if tall then 424 else 540, 58)
		rail.Visible = not tall
		for i, file in files do
			local wide, high = if tall then 408 else 214, if tall then 150 else 290
			file.home = if tall then UDim2.fromOffset(16, 92 + (i - 1) * 176) else UDim2.fromOffset(33 + (i - 1) * 260, 108)
			file.paper.Size = UDim2.fromOffset(wide, high)
			for _, tooth in file.torn do
				tooth.Size = UDim2.fromOffset(wide / 12 * 0.7, wide / 12 * 0.7)
			end
			file.hook.Visible, file.hook.Position = not tall, UDim2.fromOffset(107, -30)
			put(file.name, if tall then 152 else 6, if tall then 4 else 138, if tall then 246 else 202, 34)
			for row, base in file.rows do
				put(base, if tall then 160 else 20, (if tall then 12 else 148) + row * 25, if tall then 230 else 174, 24)
			end
			put(file.tag, if tall then 160 else 16, if tall then 112 else 252, if tall then 230 else 182, 34)
			put(file.move, 46, 0, 130, 34)
		end
		heads()
		put(tip, if tall then 16 else 140, if tall then 622 else 420, if tall then 408 else 520, 30)
		stand(true)
		-- the points
		local bw, bh = if tall then 440 else 800, if tall then 780 else 424
		board.Size = UDim2.fromOffset(bw, bh)
		boardScale.Scale = math.min(1.5, (size.X - 12) / bw, (size.Y - 24) / bh)
		plaque.base.Position = UDim2.fromOffset(if tall then 55 else 16, if tall then 16 else 28)
		boardSign.lay(if tall then 8 else 368, if tall then 418 else 22, 424, 56)
		put(list, if tall then 12 else 372, if tall then 492 else 100, 416, 284)
		for i, row in rows do
			put(row.base, 15, 8 + (i - 1) * 67, 386, 67)
		end
		-- and the two boards of the monster
		topScale.Scale = math.clamp(math.min(size.X / 700, size.Y / 420), 0.66, 1.15)
		thumbScale.Scale = math.clamp(math.min(size.X / 760, size.Y / 400), 0.8, 1.2)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	layout()

	local was: { [string]: string } = {} -- which monster everybody has been
	local ended: number? = nil
	local filled = ""
	local function drawBoard(s: any, final: boolean, left: number?)
		boardSign.words.Text = TEXT.Round:format(s.turn, s.count) .. "  ·  " .. (if s.won then TEXT.Home else TEXT.Late)
		boardSign.time.Text = if left then tostring(left) else ""
		;((boardSign.time.Parent :: GuiObject).Parent :: GuiObject).Visible = left ~= nil and not final
		local crew = State.list("Crew") or {}
		local key = `{s.turn} {final} {#crew}`
		for id, points in s.scores do
			key ..= ` {id}={points}`
		end
		if key == filled then
			return
		end
		filled = key
		local order = Desk.rows(s, crew)
		for i, row in rows do
			local one = order[i]
			row.base.Visible = one ~= nil
			row.seat:ClearAllChildren()
			if one then
				row.photo.Image, row.name.Text, row.name.TextSize = Ui.face(one.id), one.name, Kit.size(one.name, 158, 23)
				row.points.Text = TEXT.Points:format(one.points)
				if was[tostring(one.id)] then
					Icons.being(row.seat, was[tostring(one.id)], UDim2.fromScale(0.5, 0.5), 52)
				end
			end
		end
		local best = order[1]
		if best then
			plaque.title.Text = if final then TEXT.Title else TEXT.Leads
			plaque.title.TextSize = Kit.size(plaque.title.Text, 282, 27)
			plaque.photo.Image, plaque.name.Text, plaque.name.TextSize = (Ui.face(best.id):gsub("=100", "=180")), best.name, Kit.size(best.name, 206, 26)
			plaque.points.Text = TEXT.Points:format(best.points)
			if plaque.sticker then
				(plaque.sticker :: GuiObject):Destroy()
				plaque.sticker = nil
			end
			if was[tostring(best.id)] then -- a sticker of what they were, crooked on the corner of the photo
				plaque.sticker = Icons.being(plaque.base, was[tostring(best.id)], UDim2.fromOffset(244, 112), 104)
				if plaque.sticker then
					(plaque.sticker :: GuiObject).ZIndex, (plaque.sticker :: GuiObject).Rotation = 6, 14
				end
			end
		end
	end

	Ui.focus(picker, function()
		return if files[1].key.Selectable then files[1].key else nil
	end)
	return {
		stick = function(at: Vector2?, push: Vector2)
			ring.Visible = top.Visible and Input.PreferredInput == Enum.PreferredInput.Touch
			ring.Position = if at then UDim2.fromOffset(at.X, at.Y) else UDim2.new(0, 96, 1, -92)
			ringLine.Transparency, knob.BackgroundTransparency = if at then 0.1 else 0.5, if at then 0 else 0.35
			local far = if push.Magnitude > 1 then push.Unit else push
			knob.Position = UDim2.new(0.5, far.X * 38, 0.5, far.Y * 38)
		end,
		open = function()
			return picker.Visible or board.Visible
		end,
		draw = function(s: any, phase: string?, mine: boolean, driving: boolean, now: number, left: number?)
			if phase ~= "Ended" then
				ended = nil
			elseif s and s.winner and not ended and not me:GetAttribute("AwardsOpen") then
				ended = now
				cheer(gui)
			end
			local award = phase == "Ended" and s ~= nil and ended ~= nil and now - (ended :: number) < AWARD and not me:GetAttribute("AwardsOpen")
			if (me:GetAttribute("MonsterAward") == true) ~= award then
				me:SetAttribute("MonsterAward", if award then true else nil) -- the pay slip waits
			end
			picker.Visible = s ~= nil and phase == "Pick"
			board.Visible = s ~= nil and (phase == "Break" or award)
			top.Visible, thumbs.Visible = driving, driving
			if not s then
				return
			end
			if s.kind and s.owner then
				was[tostring(s.owner)] = s.kind
			end
			if picker.Visible then
				local who = Players:GetPlayerByUserId(s.owner)
				pickSign.words.Text = if mine then TEXT.Pick else TEXT.Other:format(if who then who.DisplayName else TEXT.Away)
				pickSign.words.TextSize = Kit.size(pickSign.words.Text, pickSign.words.Size.X.Offset, 32)
				pickSign.time.Text = if left then tostring(left) else RunText.Ballot.Wait
				tipLine.Text = if mine then TEXT.TipMine else TEXT.Tip
				tipLine.TextSize = Kit.size(tipLine.Text, tip.Size.X.Offset * 1.12, 17)
				local new = false
				for i, file in files do
					new = new or file.kind ~= s.cards[i]
					fill(file, s.cards[i])
					file.key.Active, file.key.Selectable = mine, mine
				end
				if new then
					heads()
				end
				if picked ~= s.pick then
					picked = s.pick
					stand(new)
				end
			elseif board.Visible then
				drawBoard(s, award, left)
			end
			if not driving then
				return
			end
			if marked ~= s.kind then
				marked = s.kind
				mark:ClearAllChildren()
				Icons.being(mark, s.kind, UDim2.fromScale(0.5, 0.5), 50)
			end
			local seconds = left or 0
			clock.Text = string.format("%d:%02d", seconds // 60, seconds % 60)
			score.Text = TEXT.Points:format(s.scores[tostring(me.UserId)] or 0)
			local waiting = math.ceil(s.opened + Shift.HeadStart - now)
			local words = if waiting > 0 then TEXT.Start:format(waiting) elseif s.near then TEXT.Back:format(math.max(0, math.ceil(s.near + Shift.Grace - now))) else TEXT.Job
			jobLine.Text, jobLine.TextColor3 = words, if s.near and waiting <= 0 then Color3.fromHex("B3261E") else Hardware.INK
			jobLine.TextSize = Kit.size(words, 204, 20, 2)
			mark.Position = mark.Position:Lerp(UDim2.fromScale(math.clamp((s.door or FAR) / FAR, 0, 1), 0.5), 0.15)
			local pad, touch = Input.PreferredInput == Enum.PreferredInput.Gamepad, Input.PreferredInput == Enum.PreferredInput.Touch
			local move = Shift.Moves[s.kind]
			local hold = math.max(0, s.opened + Shift.HeadStart - now)
			show(hit, "Claw", TEXT.Attack, math.max(hold, s.attack - now), if hold > 0 then Shift.HeadStart else move.rest, if touch then "" elseif pad then "RT" else "LMB")
			show(special, move.move, TEXT.Moves[move.move], math.max(hold, s.special - now), if hold > 0 then Shift.HeadStart else move.wait, if touch then "" elseif pad then "LT" else "Q")
		end,
	}
end

return Desk
