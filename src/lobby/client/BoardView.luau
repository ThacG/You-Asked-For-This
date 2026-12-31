--!strict
-- The leaderboards. new draws the cork board with photos that opens on the screen, after assets/previews/ui/Concept_Boards_B.png. world draws
-- the large computer screen in the lobby, which turns its own pages and tells staff how to work here in between.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local OfficeText = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("OfficeText"))
local Client = script.Parent
local Avatars = require(Client:WaitForChild("Avatars"))
local Kit = require(Client:WaitForChild("Kit"))
local Ui = require(Client:WaitForChild("Ui"))

local BoardView = {}
local make, CUT, hex = Ui.make, Kit.CUT, Color3.fromHex
local CENTER, LEFT, RIGHT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Left, Enum.TextXAlignment.Right

export type Row = { rank: number, id: number, name: string, score: number, you: boolean }
export type Act = { pick: (board: string, circle: string) -> (), close: () -> () }
export type View = { panel: Frame, show: (boolean) -> (), set: (board: string, circle: string) -> (), draw: (rows: { Row }, me: number) -> (), say: (string) -> () }

local TABS = { { id = "Depth", name = "DEPTH", color = CUT.Sun }, { id = "Money", name = "MONEY", color = CUT.Leaf }, { id = "Contracts", name = "CONTRACTS", color = CUT.Lilac }, { id = "Find", name = "BEST FIND", color = CUT.Sky } }

local function points(board: string, score: number): string
	if board ~= "Money" and board ~= "Find" then
		return tostring(score)
	end
	return if score >= 1e6 then string.format("$%.1fM", score / 1e6) elseif score >= 1e5 then `${score // 1000}K` else Kit.money(score)
end

function BoardView.new(gui: ScreenGui, act: Act): View
	local desk = Kit.desk(gui, "Boards")
	local panel = desk.panel
	local board, circle = "Depth", "Global"

	local peeker = Kit.art(panel, "Peeker", 668, 268, 136, 188) -- mirrored, so the side where the picture ends is behind the board
	peeker.ImageRectOffset, peeker.ImageRectSize = Vector2.new(242, 0), Vector2.new(-242, 335)
	local tabs = Kit.tabs(panel, 680, 84, TABS, function(id)
		act.pick(id, circle)
	end)
	Kit.piece(panel, "Scrap", 14, 34, 680, 408, CUT.Brown, 0, 0, 7)
	local cork = Kit.art(panel, "Cork", 30, 50, 648, 376)
	cork.BackgroundTransparency, cork.BackgroundColor3 = 0, hex("C98A4B") -- without the picture it is still a board
	Kit.piece(panel, "Paper", 122, 48, 430, 44, Kit.WHITE, -0.5, 0, 3)
	Kit.scraps(panel, "TOP STAFF", 140, 8, 56)
	Kit.close(panel, 620, 40, act.close)

	-- The first three as photos, the first one largest and in the middle.
	local photos = {}
	for i, spot in { { 170, 106, 150, 176, "Gold", -1 }, { 38, 140, 128, 142, "Silver", -4 }, { 324, 146, 124, 138, "Bronze", 4 } } :: { { any } } do
		local x, y, w, h = spot[1], spot[2], spot[3], spot[4]
		local all = make("Frame", { Name = spot[5], Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h + 58), BackgroundTransparency = 1, Rotation = spot[6] }, panel)
		Kit.box(all, 2, 5, w, h, CUT.Ink, 3).BackgroundTransparency = 0.6
		local card = Kit.box(all, 0, 0, w, h, CUT.White, 3)
		local view = Kit.box(card, 8, 8, w - 16, h - 24, CUT.Teal)
		local face = make("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop }, view)
		Kit.art(all, "Pin", w / 2 - 13, -12, 26, 26)
		local ribbon = Kit.art(all, spot[5], -8, h - 56, 46, 61)
		Kit.text(ribbon, tostring(i), 0, 4, 46, 34, 22, CUT.Ink, CENTER, Kit.COMIC)
		local tag = Kit.piece(all, "Scrap", 12, h - 8, w - 16, 28, CUT.White, 1, 0, 3)
		local name = Kit.text(tag.face, "", 5, 0, w - 26, 28, 16, CUT.Ink, CENTER, Kit.COMIC)
		local sum = Kit.piece(all, "Scrap", 24, h + 18, w - 40, 26, CUT.Sun, -1, 0, 3)
		local score = Kit.text(sum.face, "", 0, 0, w - 40, 26, 18, CUT.Ink, CENTER, Kit.COMIC)
		photos[i] = { all = all, face = face, name = name, score = score }
	end

	-- Everybody else, and always a line for yourself.
	local sheet = Kit.piece(panel, "Paper", 456, 104, 214, 272, Kit.WHITE, 0.4, 0, 5)
	local roll = make("ScrollingFrame", { Name = "Rows", Position = UDim2.fromOffset(464, 114), Size = UDim2.fromOffset(202, 208), BackgroundTransparency = 1, ScrollBarThickness = 7, ScrollBarImageColor3 = CUT.Ink, ScrollBarImageTransparency = 0.35, CanvasSize = UDim2.new(), Selectable = false }, panel)
	local function line(parent: Instance, y: number, rank: string, name: string, score: string): Frame
		local row = make("Frame", { Position = UDim2.fromOffset(0, y), Size = UDim2.fromOffset(194, 32), BackgroundTransparency = 1 }, parent)
		Kit.text(row, rank, 2, 0, 30, 32, 16, CUT.Ink, CENTER, Kit.COMIC)
		Kit.text(row, name:upper(), 38, 0, 92, 32, 16, CUT.Ink, LEFT, Kit.COMIC)
		Kit.text(row, score, 128, 0, 62, 32, 16, CUT.Ink, RIGHT, Kit.COMIC)
		return row
	end
	local own = Kit.piece(panel, "Strip", 460, 326, 206, 38, CUT.Sun, 0, 0, 3)
	Kit.art(panel, "Photo", 604, 370, 78, 80).Rotation = 6

	local chips = {}
	for i, id in { "Global", "Friends" } do
		local press = Kit.press(panel, (OfficeText.Circles :: any)[id], if i == 1 then 48 else 232, 372, if i == 1 then 172 else 142, 50, CUT.White, CUT.Ink, 21, function()
			act.pick(board, id)
		end, nil, if i == 1 then -1 else 1)
		press.key.Name = id
		chips[id] = { press = press, ring = Kit.circle(press.key) }
	end
	local note = Kit.piece(panel, "Scrap", 180, 180, 330, 96, CUT.White, -2, 0, 5)
	local noteText = Kit.text(note.face, "", 14, 0, 302, 96, 22, CUT.Ink, CENTER, Kit.HAND)
	noteText.TextWrapped, noteText.TextTruncate = true, Enum.TextTruncate.None

	local function draw(rows: { Row }, me: number)
		note.base.Visible, sheet.base.Visible, own.base.Visible = false, true, true
		roll:ClearAllChildren()
		own.face:ClearAllChildren()
		roll.CanvasPosition = Vector2.zero
		for i, photo in photos do
			local row = rows[i]
			photo.all.Visible = row ~= nil
			if row then
				photo.face.Image, photo.name.Text, photo.score.Text = Avatars.photo(row.id), row.name:upper(), points(board, row.score)
			end
		end
		local place = "-"
		for i, row in rows do
			if row.you then
				place = tostring(row.rank)
			end
			if i > 3 then
				local base = line(roll, (i - 4) * 32, tostring(row.rank), row.name, points(board, row.score))
				Kit.box(base, 0, 30, 192, 1.5, hex("9DB8C0"))
				if row.you then
					base.BackgroundTransparency, base.BackgroundColor3 = 0.4, CUT.Sun
				end
			end
		end
		roll.CanvasSize = UDim2.fromOffset(0, math.max(0, #rows - 3) * 32)
		line(own.face, 3, place, "YOU", points(board, me)).Position = UDim2.fromOffset(4, 3)
	end

	local function set(newBoard: string, newCircle: string)
		board, circle = newBoard, newCircle
		tabs.set(board)
		for id, chip in chips do
			chip.ring.Visible = id == circle
			chip.press.set(true, nil, if id == circle then CUT.Sun else CUT.White)
		end
	end
	Kit.keys(gui, panel, {
		[Enum.KeyCode.ButtonB] = act.close,
		[Enum.KeyCode.ButtonL1] = function()
			tabs.step(-1)
		end,
		[Enum.KeyCode.ButtonR1] = function()
			tabs.step(1)
		end,
	})
	set(board, circle)
	if Players.LocalPlayer then
		Ui.focus(panel, function()
			return tabs.keys[board]
		end)
	end
	return {
		panel = panel, show = desk.show, set = set, draw = draw,
		say = function(words) -- instead of a list
			draw({}, 0)
			sheet.base.Visible, own.base.Visible = false, false
			noteText.Text, note.base.Visible = words, true
		end,
	}
end

-- The screen in the world ---------------------------------------------------------------------------------------------------------------
local CREAM, YELLOW, DEEP, PALE = hex("FFF6E2"), hex("FFCA38"), hex("0A2470"), hex("AAC8FF")

-- density: pixels per stud. read gives the text of an attribute such as BoardDepth, or nil.
function BoardView.world(part: BasePart, read: (board: string) -> string?, density: number?)
	local gui = make("SurfaceGui", { Name = "Boards", Face = Enum.NormalId.Back, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = density or 16, LightInfluence = 0, Brightness = 1.15, MaxDistance = 260, ClipsDescendants = true }, part)
	local back = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = hex("103AA8") }, gui)
	local function box(parent: Instance, x: number, y: number, w: number, h: number, color: Color3, round: number?): Frame
		local item = make("Frame", { Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(w, h), BackgroundColor3 = color }, parent)
		if round then
			make("UICorner", { CornerRadius = UDim.new(round, 0) }, item)
		end
		return item
	end
	local function label(parent: Instance, words: string, x: number, y: number, w: number, h: number, color: Color3, align: Enum.TextXAlignment?): TextLabel
		return make("TextLabel", { Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(w, h), BackgroundTransparency = 1, Text = words, TextColor3 = color, TextScaled = true, FontFace = Kit.HEAVY, TextXAlignment = align or CENTER }, parent)
	end
	local top = box(back, 0, 0, 1, 0.13, DEEP)
	local title = label(top, "", 0.04, 0.16, 0.7, 0.68, CREAM, LEFT)
	local clock = label(top, "", 0.72, 0.2, 0.24, 0.6, YELLOW, RIGHT)
	local page = box(back, 0.05, 0.16, 0.9, 0.72, DEEP)
	page.BackgroundTransparency = 1
	local tick = box(back, 0, 0.97, 0, 0.03, YELLOW)
	label(back, "DOUBLEG DISPATCH DIVISION", 0.05, 0.9, 0.9, 0.05, hex("96BEFF"))

	local function list(board: string)
		return function(): boolean
			local ok, rows = pcall(HttpService.JSONDecode, HttpService, read(board) or "[]")
			if not ok or type(rows) ~= "table" or #rows == 0 then
				return false
			end
			for i = 1, math.min(#rows, 3) do -- photos, the first one largest
				local row, w = rows[i], if i == 1 then 0.36 else 0.27
				local x = if i == 1 then 0.32 elseif i == 2 then 0.02 else 0.71
				local card = box(page, x, if i == 1 then 0 else 0.07, w, if i == 1 then 0.52 else 0.45, CREAM, 0.04)
				local face = box(card, 0.05, 0.06, 0.9, 0.66, hex("17575B"))
				make("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = Avatars.photo(tonumber(row.i) or 0), ScaleType = Enum.ScaleType.Fit }, face)
				label(card, tostring(row.n), 0.05, 0.745, 0.62, 0.21, hex("0C162C"), LEFT)
				label(card, points(board, tonumber(row.s) or 0), 0.68, 0.745, 0.27, 0.21, hex("C92F2F"), RIGHT)
				local badge = box(card, -0.04, -0.05, 0.2, 0.2, if i == 1 then YELLOW elseif i == 2 then hex("D9DCE0") else hex("E08A52"), 0.5)
				make("UIAspectRatioConstraint", { AspectRatio = 1 }, badge)
				label(badge, tostring(i), 0.15, 0.1, 0.7, 0.8, hex("0C162C"))
			end
			for i = 4, math.min(#rows, 9) do -- two columns of three
				local row, column = rows[i], (i - 4) // 3
				local base = box(page, column * 0.51, 0.58 + (i - 4) % 3 * 0.145, 0.49, 0.125, hex("2C60D6"), 0.2)
				label(base, tostring(i), 0.02, 0.12, 0.1, 0.76, YELLOW)
				label(base, tostring(row.n), 0.15, 0.14, 0.55, 0.72, CREAM, LEFT)
				label(base, points(board, tonumber(row.s) or 0), 0.7, 0.14, 0.27, 0.72, CREAM, RIGHT)
			end
			return true
		end
	end
	local pages: { { any } } = {
		{ OfficeText.Boards.Depth, list("Depth") },
		{ "HOW TO WORK HERE", function(): boolean
			for i, words in { "1  Step on a green pad", "2  Get in the lunchbox", "3  Do the job", "4  Leave before the lunchbox does" } do
				label(page, words, 0, (i - 1) * 0.24, 1, 0.17, if i == 4 then YELLOW else CREAM, LEFT)
			end
			return true
		end },
		{ OfficeText.Boards.Money, list("Money") },
		{ "SAFETY REPORT", function(): boolean
			label(page, "0", 0, 0, 1, 0.62, YELLOW)
			label(page, "DAYS SINCE THE LAST INCIDENT", 0, 0.64, 1, 0.14, CREAM)
			label(page, "(the counter is also broken)", 0, 0.84, 1, 0.1, PALE)
			return true
		end },
		{ OfficeText.Boards.Contracts, list("Contracts") },
		{ OfficeText.Boards.Find, list("Find") },
		{ "STAFF NOTICE", function(): boolean
			label(page, "YOU HAVE NOT\nBEEN SHRUNK.", 0, 0.02, 1, 0.5, CREAM)
			label(page, "THE FURNITURE HAS\nBEEN PROMOTED.", 0, 0.54, 1, 0.4, YELLOW)
			return true
		end },
	}
	local function turn(i: number): boolean
		page:ClearAllChildren()
		title.Text = pages[i][1]
		return pages[i][2]()
	end
	if not Players.LocalPlayer then -- only looked at
		turn(1)
		return
	end
	task.spawn(function()
		local i = 0
		while part.Parent do
			i = i % #pages + 1
			if turn(i) then -- a list nobody is on yet is skipped
				tick.Size = UDim2.fromScale(0, 0.03)
				TweenService:Create(tick, TweenInfo.new(10, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(1, 0.03) }):Play()
				for _ = 1, 10 do
					clock.Text = os.date("%H:%M") :: string
					task.wait(1)
				end
			end
		end
	end)
end

local NAMES = { "Pickle", "Mint", "Waffle", "Biscuit", "Noodle", "Pebble", "Turnip", "Muffin", "Sprout", "AVeryLongDisplayName", "Crumb", "Button" }

-- To look at it without a server: BoardView.example(gui, "Money", "Friends"), or with a third word such as "Failed" or "Empty".
function BoardView.example(gui: ScreenGui, board: string?, circle: string?, problem: string?): View
	local view = BoardView.new(gui, { pick = function() end, close = function() end })
	view.set(board or "Depth", circle or "Global")
	if problem then
		view.say(OfficeText.Reasons[problem] or problem)
	else
		local rows = {}
		for i, name in NAMES do
			rows[i] = { rank = i, id = i, name = name, score = (if board == "Money" then 9100 elseif board == "Find" then 235 else 1) * (16 - i), you = false }
		end
		view.draw(rows, if board == "Money" then 3120 elseif board == "Find" then 410 else 3)
	end
	view.show(true)
	return view
end

-- The same for the screen in the world: BoardView.exampleWorld(part) with any part of about 37 x 26 studs.
function BoardView.exampleWorld(part: BasePart)
	local rows = {}
	for i = 1, 10 do
		rows[i] = { r = i, i = i, n = NAMES[i], s = 16 - i }
	end
	BoardView.world(part, function()
		return HttpService:JSONEncode(rows)
	end)
end

return BoardView
