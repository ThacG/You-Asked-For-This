--!strict
-- Giving a game pass to somebody. The left page of the catalogue asks who it is for, the right page shows the pass, who gets it and one key.
-- It belongs to ShopView and follows the same picture, assets/previews/ui/Concept_Shop_A.png. The second half is the card that hangs from
-- the upper edge when a gift arrives, in the style of the invitation. It only draws and reports presses, the server decides everything.
-- Nothing here is written smaller than 20, which is 16 real pixels on a phone.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Passes = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Passes"))
local OfficeText = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("OfficeText"))
local Client = script.Parent
local Icons = require(Client:WaitForChild("Icons"))
local Kit = require(Client:WaitForChild("Kit"))
local Ui = require(Client:WaitForChild("Ui"))

local GiftPage = {}
local make, CUT, WORDS = Ui.make, Kit.CUT, OfficeText.Gift
local LEFT, CENTER = Enum.TextXAlignment.Left, Enum.TextXAlignment.Center
local ROBUX = utf8.char(0xE002)
local ROW = 62

export type Person = { id: number, name: string, display: string, has: { [string]: boolean } }
-- nil: choosing. sending: the server was asked. window: Roblox's own window is open. way: paid, not there yet. sent: done.
export type Stage = "sending" | "window" | "way" | "sent"
export type Act = {
	find: (text: string) -> (), -- never empty
	send: (pass: string, person: Person) -> (),
	again: () -> (), -- the list of people did not come
	back: () -> (),
}
export type View = {
	open: (pass: string) -> (), close: () -> (),
	pass: () -> string?, -- the pass that is being given while the page is open
	first: () -> GuiObject, -- what a controller starts on
	typing: () -> TextBox,
	people: (list: { Person }?, reason: string?) -> (), -- neither: still loading
	finding: () -> (),
	found: (person: Person?, words: string?) -> (),
	price: (pass: string, robux: number) -> (), -- 0 is not for sale
	credits: ({ [string]: number }) -> (),
	stage: (Stage?) -> (), now: () -> Stage?,
	has: (person: number, pass: string) -> (), -- this one turned out to have it
	choose: (id: number?) -> (), chosen: () -> Person?,
	say: (words: string, good: boolean) -> (),
}

-- The number that server and client use for a pass, as text.
local function key(pass: Passes.Pass): string
	return tostring(pass.number)
end

-- How many of this pass are paid for and still wait for somebody.
function GiftPage.count(credits: { [string]: number }?, id: string): number
	local pass = Passes.get(id)
	return if credits and pass then credits[key(pass)] or 0 else 0
end

local function selected(item: Instance): boolean
	local now = GuiService.SelectedObject
	return now ~= nil and (now == item or now:IsDescendantOf(item))
end

-- One line, however long the name is: a little smaller, and cut off with dots when that is not enough.
local function fit(words: string, room: number, most: number): number
	return math.clamp(room / (math.max(1, utf8.len(words) or #words) * 0.58), 20, most)
end

-- Faces come from Roblox one at a time and are kept. Until then the first letter stands there.
local faces: { [number]: string } = {}
local function photo(parent: Instance, x: number, y: number, size: number): (Frame, (Person?) -> ())
	local frame = Kit.box(parent, x, y, size, size, CUT.Teal)
	frame.Name = "Photo"
	make("UIStroke", { Color = CUT.White, Thickness = 3 }, frame)
	local letter = Kit.text(frame, "?", 0, 0, size, size, size * 0.6, CUT.White, CENTER, Kit.COMIC)
	local image = make("ImageLabel", { Name = "Face", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, frame)
	local wanted: number? = nil
	local function show(id: number, url: string)
		if wanted == id then
			image.Image, letter.Visible = url, false
		end
	end
	return frame, function(person)
		local id = if person then person.id else nil
		if id == wanted then
			return
		end
		wanted, image.Image, letter.Visible = id, "", true
		letter.Text = if person then string.upper(string.match(person.display, "^" .. utf8.charpattern) or "?") else "?"
		if not id then
			return
		elseif faces[id] then
			show(id, faces[id])
			return
		end
		task.spawn(function()
			local ok, url = pcall(function()
				return (Players:GetUserThumbnailAsync(id, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100))
			end)
			if ok and type(url) == "string" and url ~= "" then
				faces[id] = url
				show(id, url)
			end
		end)
	end
end

type Row = { key: TextButton, set: (person: Person, y: number, on: boolean, has: boolean, locked: boolean) -> () }

function GiftPage.new(panel: Frame, act: Act): View
	-- The left page: who. Both pages are plain frames, only the box, the keys and the people on them take a click.
	local left = make("Frame", { Name = "GiftWho", Position = UDim2.fromOffset(32, 86), Size = UDim2.fromOffset(414, 344), BackgroundTransparency = 1, Visible = false }, panel)
	local back = Kit.press(left, "", 4, 4, 56, 56, CUT.Sky, CUT.Ink, 20, function()
		act.back()
	end, nil, -2)
	back.key.Name = "GiftBack"
	Icons.sign(back.face, "Back", UDim2.fromScale(0.5, 0.5), 32, CUT.Ink)
	Kit.marker(left, WORDS.Title, 72, 8, 336, 46, 29)
	local well = Kit.box(left, 4, 70, 280, 56, CUT.White, 6)
	make("UIStroke", { Color = CUT.Ink, Thickness = 2.5 }, well)
	local box = make("TextBox", {
		Name = "GiftName", Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -20, 1, 0), BackgroundTransparency = 1, Text = "", PlaceholderText = WORDS.Box, PlaceholderColor3 = Color3.fromHex("5D6A70"),
		TextColor3 = CUT.Ink, TextSize = 21, FontFace = Kit.PLAIN, TextXAlignment = LEFT, ClearTextOnFocus = false, TextTruncate = Enum.TextTruncate.AtEnd, SelectionImageObject = Kit.halo(),
	}, well)
	local roll = make("ScrollingFrame", { Name = "People", Position = UDim2.fromOffset(0, 136), Size = UDim2.fromOffset(414, 206), BackgroundTransparency = 1, ScrollBarThickness = 9, ScrollBarImageColor3 = CUT.Ink, ScrollBarImageTransparency = 0.35, CanvasSize = UDim2.new(), Selectable = false, ScrollingDirection = Enum.ScrollingDirection.Y }, left)
	-- What the search says when there is nobody to show.
	local answer = Kit.box(roll, 4, 3, 392, 58, CUT.White, 7)
	answer.Name = "Answer"
	local answerText = Kit.text(answer, "", 12, 0, 368, 58, 20, CUT.Ink, CENTER, Kit.PLAIN)
	answerText.TextWrapped, answerText.TextTruncate = true, Enum.TextTruncate.None
	local here = Kit.text(roll, WORDS.Here, 8, 0, 380, 28, 20, CUT.Pine, LEFT, Kit.COMIC)
	local quiet = Kit.text(roll, "", 20, 0, 360, 84, 23, CUT.Ink, CENTER, Kit.HAND)
	quiet.TextWrapped, quiet.TextTruncate = true, Enum.TextTruncate.None
	local again = Kit.press(roll, WORDS.Again, 112, 0, 176, 56, CUT.Sun, CUT.Ink, 22, function()
		act.again()
	end)
	again.key.Name = "GiftAgain"

	-- The right page: this pass, for this person, for this price.
	local right = make("Frame", { Name = "GiftSend", Position = UDim2.fromOffset(464, 86), Size = UDim2.fromOffset(218, 344), BackgroundTransparency = 1, Visible = false }, panel)
	local title = Kit.marker(right, "", -4, 2, 226, 50, 21)
	local picture = make("Frame", { Name = "Pass", Position = UDim2.fromOffset(0, 56), Size = UDim2.fromOffset(94, 88), BackgroundTransparency = 1 }, right)
	local arrow = Icons.sign(right, "Back", UDim2.fromOffset(114, 100), 28, CUT.Ink)
	arrow.Rotation = 180
	local portrait, look = photo(right, 138, 64, 72)
	portrait.Rotation = 2
	local done = Kit.box(right, 182, 114, 38, 38, CUT.Pine, 19)
	done.Name = "Sent"
	make("UIStroke", { Color = CUT.White, Thickness = 3 }, done)
	Icons.sign(done, "Tick", UDim2.fromScale(0.5, 0.5), 24, CUT.White)
	local name = Kit.text(right, "", 0, 150, 218, 26, 23, CUT.Ink, CENTER, Kit.COMIC)
	local handle = Kit.text(right, "", 0, 175, 218, 24, 20, CUT.Ink, CENTER, Kit.PLAIN)
	local line = Kit.text(right, "", 0, 201, 218, 48, 20, CUT.Pine, CENTER, Kit.PLAIN)
	line.TextWrapped, line.TextTruncate = true, Enum.TextTruncate.None

	local passId: string? = nil
	local people: { Person }? = nil
	local listReason: string? = nil
	local result: Person? = nil
	local noResult: string? = nil
	local searching = false
	local tapped = false -- somebody was picked from the list since the last search began. That choice stays.
	local chosen: Person? = nil
	local stage: Stage? = nil
	local prices: { [string]: number }, credits: { [string]: number } = {}, {}
	local rows: { [number]: Row } = {}
	local draw: () -> ()

	local function locked(): boolean -- somebody is being sent something right now
		return stage == "sending" or stage == "window"
	end
	local function open(): boolean -- the search that is running would still change who it is for
		return searching and not tapped
	end
	local function search()
		local text = string.match(box.Text, "^%s*(.-)%s*$") or ""
		if searching or locked() then
			return
		elseif text == "" then
			result, noResult = nil, OfficeText.Reasons.GiftName or WORDS.Box
			draw()
			return
		end
		act.find(text)
	end
	local find = Kit.press(left, WORDS.Find, 296, 70, 112, 56, CUT.Leaf, CUT.Ink, 25, search, nil, 1)
	find.key.Name = "GiftFind"
	box.FocusLost:Connect(function(enter)
		if enter then
			search()
		end
	end)
	box:GetPropertyChangedSignal("Text"):Connect(function()
		if #box.Text > 24 then
			box.Text = string.sub(box.Text, 1, 24)
		end
	end)

	local send = Kit.press(right, "", 9, 265, 200, 60, CUT.Coral, CUT.White, 27, function()
		if stage == "sent" or stage == "way" then
			chosen, stage = nil, nil
			draw()
			if selected(right) then
				GuiService.SelectedObject = box
			end
		elseif stage == nil and chosen and passId and not open() then
			act.send(passId, chosen)
		end
	end, nil, -1)
	send.key.Name = "GiftGive"

	-- A refusal, or good news. It grows upwards from the key, as far as its words need.
	local note = Kit.piece(right, "Scrap", -8, 200, 234, 50, CUT.Red, -1, 0, 3)
	note.base.Name = "GiftNote"
	local noteText = Kit.text(note.face, "", 0, 0, 0, 0, 20, CUT.White, CENTER, Kit.PLAIN)
	noteText.Position, noteText.Size, noteText.TextWrapped, noteText.TextTruncate = UDim2.fromOffset(9, 3), UDim2.new(1, -18, 1, -6), true, Enum.TextTruncate.None
	note.base.Visible = false
	local said = 0
	local function hush()
		said += 1
		note.base.Visible = false
	end

	local function hasIt(person: Person, id: string): boolean
		local pass = Passes.get(id)
		return pass ~= nil and person.has[key(pass)] == true
	end

	local function newRow(id: number): Row
		local button = make("TextButton", { Name = `Person{id}`, Size = UDim2.fromOffset(392, ROW - 6), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, SelectionImageObject = Kit.halo() }, roll)
		Kit.box(button, 2, 3, 392, ROW - 6, CUT.Ink, 7).BackgroundTransparency = 0.76
		local edge = Kit.box(button, 0, 0, 392, ROW - 6, CUT.White, 7)
		Kit.box(edge, 4, 4, 384, ROW - 14, Color3.fromHex("FBF3E2"), 5)
		local _, face = photo(button, 8, 7, 42)
		local display = Kit.text(button, "", 62, 7, 276, 25, 21, CUT.Ink, LEFT, Kit.COMIC)
		local user = Kit.text(button, "", 62, 29, 276, 24, 20, CUT.Ink, LEFT, Kit.PLAIN)
		local tick = Icons.sign(button, "Tick", UDim2.fromOffset(364, 28), 32, CUT.Pine)
		local hasText, hasStrip = Kit.marker(button, WORDS.Has, 286, 13, 100, 30, 20, CUT.Leaf)
		hasText.Position, hasText.Size, hasText.TextWrapped = UDim2.new(), UDim2.fromScale(1, 1), false
		local mine: Person? = nil
		local free = false
		button.Activated:Connect(function()
			if free and mine then
				hush()
				chosen, stage, tapped = mine, nil, true
				draw()
				if selected(button) then
					GuiService.SelectedObject = send.key
				end
			end
		end)
		return {
			key = button,
			set = function(person, y, on, has, shut)
				mine, free = person, not has and not shut
				button.Position, button.Selectable = UDim2.fromOffset(4, y), not has
				face(person)
				local room = if has then 218 else 276
				display.Text, user.Text = person.display:upper(), "@" .. person.name
				display.TextSize = fit(display.Text, room, 21)
				display.Size, user.Size = UDim2.fromOffset(room, 25), UDim2.fromOffset(room, 24)
				display.TextTransparency, user.TextTransparency = if has then 0.35 else 0, if has then 0.35 else 0
				edge.BackgroundColor3 = if on then CUT.Mustard else CUT.White
				tick.Visible, hasStrip.Visible = on, has
			end,
		}
	end

	local function drawPeople(id: string)
		local y = 3
		local used: { [number]: boolean } = {}
		local function place(person: Person)
			local row = rows[person.id] or newRow(person.id)
			rows[person.id], used[person.id] = row, true
			row.set(person, y, chosen ~= nil and chosen.id == person.id, hasIt(person, id), locked())
			y += ROW
		end
		local words = if searching then WORDS.Finding else noResult
		answer.Visible, here.Visible = words ~= nil, false
		if words then
			local high = math.max(56, math.ceil(#words / 29) * 23 + 12)
			answerText.Text, answer.Size, answerText.Size = words, UDim2.fromOffset(392, high), UDim2.fromOffset(368, high)
			answer.BackgroundColor3 = if searching then CUT.Sun else CUT.Red
			answerText.TextColor3 = if searching then CUT.Ink else CUT.White
			y += high + 6
		elseif result then
			place(result)
		end
		local others: { Person } = {}
		for _, person in people or {} do
			if not used[person.id] then
				table.insert(others, person)
			end
		end
		table.sort(others, function(a, b)
			local one, two = hasIt(a, id), hasIt(b, id)
			if one ~= two then
				return two -- who has it already goes to the end
			end
			local first, second = a.display:lower(), b.display:lower()
			return if first == second then a.id < b.id else first < second
		end)
		if #others > 0 and y > 3 then
			here.Visible, here.Position = true, UDim2.fromOffset(8, y)
			y += 30
		end
		for _, person in others do
			place(person)
		end
		quiet.Text = if not people then listReason or WORDS.Loading elseif #people == 0 and not result then WORDS.Alone else ""
		quiet.Visible = quiet.Text ~= ""
		if quiet.Visible then
			quiet.Position = UDim2.fromOffset(20, y + 6)
			y += 92
		end
		again.base.Visible = people == nil and listReason ~= nil
		if again.base.Visible then
			again.base.Position = UDim2.fromOffset(112, y + 4)
			y += 68
		end
		for person, row in rows do
			if not used[person] then
				if selected(row.key) then
					GuiService.SelectedObject = box
				end
				row.key:Destroy()
				rows[person] = nil
			end
		end
		roll.CanvasSize = UDim2.fromOffset(0, y + 4)
	end

	function draw()
		local id = passId
		local pass = if id then Passes.get(id) else nil
		if not id or not pass then
			return
		end
		if chosen and stage == nil and hasIt(chosen, id) then
			chosen = nil
		end
		drawPeople(id)
		find.set(not searching and not locked())
		title.Text = pass.name:upper()
		look(chosen)
		name.Text = if chosen then chosen.display:upper() else WORDS.Nobody
		name.TextSize = fit(name.Text, 218, 23)
		handle.Text = if stage == "sent" then WORDS.Sent elseif chosen then "@" .. chosen.name else ""
		done.Visible = stage == "sent"
		local price = prices[id]
		local on, words, color, says, size = chosen ~= nil, WORDS.Give, CUT.Coral, if chosen then WORDS.Ready else WORDS.Pick, 27
		if stage == "sending" then
			on, words, says, size = false, WORDS.Sending, WORDS.SendingLine, 23
		elseif stage == "window" then
			on, words, says, size = false, WORDS.Window, WORDS.WindowLine, 23
		elseif stage then
			on, words, color, says, size = true, WORDS.Another, CUT.Pine, if stage == "sent" then WORDS.SentLine else WORDS.WayLine, 23
		elseif GiftPage.count(credits, id) > 0 then
			words, color = WORDS.Send, CUT.Pine
			says = if chosen then WORDS.Paid else WORDS.Pick
		elseif price == 0 then
			on, words, says, size = false, OfficeText.Soon, OfficeText.Reasons.GiftShut or OfficeText.Reasons.Soon, 23
		elseif price then
			words = `{WORDS.Give} {ROBUX}{price}`
		end
		if stage == nil and open() then
			on, says = false, WORDS.Finding
		end
		if not chosen and not noResult and result and hasIt(result, id) then
			says = WORDS.Already
		end
		send.set(on, words, color)
		send.key.TextSize, line.Text = size, says
	end

	return {
		open = function(id)
			passId, people, listReason, result, noResult, searching, tapped, chosen, stage = id, nil, nil, nil, nil, false, false, nil, nil
			box.Text = ""
			hush()
			picture:ClearAllChildren()
			Icons.pass(picture, id, UDim2.fromScale(0.5, 0.5), 92)
			roll.CanvasPosition = Vector2.zero
			left.Visible, right.Visible = true, true
			draw()
		end,
		close = function()
			box:ReleaseFocus()
			passId, chosen, stage, left.Visible, right.Visible = nil, nil, nil, false, false
		end,
		pass = function()
			return passId
		end,
		first = function()
			return box
		end,
		typing = function()
			return box
		end,
		people = function(list, reason)
			people, listReason = list or (if reason then people else nil), reason -- a list that is there stays when a new one does not come
			draw()
		end,
		finding = function()
			searching, tapped, result, noResult = true, false, nil, nil
			hush()
			roll.CanvasPosition = Vector2.zero
			draw()
		end,
		found = function(person, words)
			searching, result, noResult = false, person, words
			if person and passId and not tapped and not locked() and not hasIt(person, passId) then
				chosen, stage = person, nil
			end
			draw()
		end,
		price = function(id, robux)
			prices[id] = robux
			draw()
		end,
		credits = function(list)
			credits = list
			draw()
		end,
		stage = function(now)
			stage = now
			hush()
			draw()
		end,
		now = function()
			return stage
		end,
		has = function(person, id)
			local pass = Passes.get(id)
			local list = table.clone(people or {})
			if result then
				table.insert(list, result)
			end
			for _, one in list do
				if pass and one.id == person then
					one.has[key(pass)] = true
				end
			end
			draw()
		end,
		choose = function(id)
			chosen = nil
			for _, person in people or {} do
				if person.id == id then
					chosen = person
				end
			end
			draw()
		end,
		chosen = function()
			return chosen
		end,
		say = function(words, good)
			hush()
			local mine = said
			local high = math.clamp(math.ceil(#words / 16) * 22 + 14, 48, 196)
			note.base.Position, note.base.Size = UDim2.fromOffset(-8, 254 - high), UDim2.fromOffset(234, high)
			noteText.Text, noteText.TextColor3 = words, if good then CUT.Ink else CUT.White
			note.face.ImageColor3 = if good then CUT.Leaf else CUT.Red
			note.face.BackgroundColor3 = note.face.ImageColor3
			note.base.Visible = words ~= ""
			task.delay(9, function()
				if said == mine then
					note.base.Visible = false
				end
			end)
		end,
	}
end

-- The card ------------------------------------------------------------------------------------------------------------------------------
export type Card = { pass: string, over: string, name: string, under: string }
export type CardView = { card: Frame, show: (Card) -> (), hide: () -> (), menu: (boolean) -> (), beside: (number) -> () }
local WIDE, HIGH = 452, 126

function GiftPage.card(gui: ScreenGui, ok: () -> ()): CardView
	gui.ScreenInsets = Enum.ScreenInsets.None
	local card = make("Frame", { Name = "GiftCard", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(WIDE, HIGH), BackgroundTransparency = 1, Visible = false }, gui)
	local scale = make("UIScale", {}, card)
	local taken, home = 0, UDim2.new()
	local function place()
		local room = gui.AbsoluteSize
		scale.Scale = math.max(0.5, math.min((room.X - 24) / WIDE, room.Y * 0.28 / HIGH, 1.25 * Ui.text()))
		local beside = room.X / 2 - WIDE * scale.Scale / 2 > math.max(taken, 150) + 12
		home = UDim2.new(0.5, 0, 0, if beside then 6 else 60) -- under the top bar where they would touch
		card.Position = home
	end
	Ui.sized(gui, place)
	for _, x in { 70, WIDE - 70 } do
		Kit.box(card, x, -30, 2, 36, CUT.Brown)
	end
	Kit.piece(card, "Scrap", 0, 0, WIDE, HIGH, Color3.fromHex("F7EBD3"), 0, 0, 5)
	local post = Kit.art(card, "Airmail", 4, HIGH - 13, WIDE - 8, 10)
	post.ScaleType, post.TileSize = Enum.ScaleType.Tile, UDim2.fromOffset(60, 10)
	Kit.art(card, "Stamp", 6, 6, 98, 104)
	local stamp = Kit.box(card, 17, 17, 76, 82, CUT.Teal)
	local picture = make("Frame", { Name = "Pass", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, stamp)
	Kit.art(card, "Grip", -10, -8, 36, 45)
	local title = Kit.marker(card, "", 110, 5, 334, 31, 23)
	title.TextWrapped = false
	local over = Kit.text(card, "", 114, 38, 212, 23, 20, CUT.Ink, LEFT, Kit.PLAIN)
	local name = Kit.text(card, "", 114, 61, 212, 26, 22, CUT.Red, LEFT, Kit.COMIC)
	local under = Kit.text(card, "", 114, 86, 212, 23, 20, CUT.Pine, LEFT, Kit.PLAIN)
	local yes = Kit.press(card, WORDS.Ok, 332, 48, 108, 56, CUT.Leaf, CUT.Ink, 27, ok)
	yes.key.Name, yes.key.Selectable = "GiftOk", false -- as on an invitation: the pad answers directly and pulls nobody out of what they do
	local pad = Kit.text(yes.face, "", 6, 0, 22, 56, 19, CUT.White, CENTER)
	make("UIStroke", { Color = CUT.Ink, Thickness = 2 }, pad)

	local menu = false
	local free, busy = make("Frame", { Name = "GiftPad", Size = UDim2.new(), Visible = false }, gui), make("Frame", { Name = "GiftMenuPad", Size = UDim2.new(), Visible = false }, gui)
	local function listen()
		free.Visible, busy.Visible = card.Visible and not menu, card.Visible and menu
		pad.Visible = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
		pad.Text = if menu then "X" else "►"
	end
	Kit.keys(gui, free, { [Enum.KeyCode.DPadRight] = ok }, 2200)
	Kit.keys(gui, busy, { [Enum.KeyCode.ButtonX] = ok }, 2200)
	card:GetPropertyChangedSignal("Visible"):Connect(listen)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(listen)
	listen()

	return {
		card = card,
		show = function(what)
			local pass = Passes.get(what.pass)
			picture:ClearAllChildren()
			Icons.pass(picture, what.pass, UDim2.fromScale(0.5, 0.5), 84)
			title.Text = if pass then pass.name:upper() else ""
			title.TextSize = fit(title.Text, 310, 23)
			over.Text, name.Text, under.Text = what.over, what.name:upper(), what.under
			name.TextSize = fit(name.Text, 212, 22)
			Ui.show(card, home, true, Vector2.new(0, -70))
		end,
		hide = function()
			card.Visible = false
		end,
		menu = function(on)
			menu = on
			listen()
		end,
		beside = function(pixels)
			taken = pixels
			place()
		end,
	}
end

-- The three cards there are, for the pass and the name of the other player.
function GiftPage.words(kind: string, pass: string, name: any): Card
	local who = if type(name) == "string" and name ~= "" then name else WORDS.Somebody
	if kind == "Gift" then
		return { pass = pass, over = WORDS.CardFrom, name = who, under = WORDS.CardYours }
	elseif kind == "Gifted" then
		return { pass = pass, over = WORDS.CardSent, name = who, under = WORDS.CardSentLine }
	end
	return { pass = pass, over = WORDS.CardKept, name = WORDS.CardKeptName, under = WORDS.CardKeptLine }
end

-- To look at the card without a server: GiftPage.exampleCard(gui), also with "Gifted" or "GiftKept" and another name.
function GiftPage.exampleCard(gui: ScreenGui, kind: string?, name: string?): CardView
	local view: CardView
	view = GiftPage.card(gui, function()
		view.hide()
	end)
	view.beside(320)
	view.show(GiftPage.words(kind or "Gift", "CrewCoffee", name or "Pickle"))
	return view
end

return GiftPage
