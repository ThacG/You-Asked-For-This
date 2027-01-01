--!strict
-- The party screens, version C that Thac chose (docs/ui/PARTY_CONCEPTS.md), with the real avatars of the crew as cut-out stickers.
-- The form is a letter to the boss with two questions and big keys below them: how many are going, who may join. Then a strip of paper with the crew, the list of people to invite and
-- small notes. After assets/previews/ui/Concept_Party_C2_Avatars.png.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Lobby = ReplicatedStorage:WaitForChild("Lobby")
local PartyText = require(Lobby:WaitForChild("PartyText"))
local RoomConfig = require(Lobby:WaitForChild("RoomConfig"))
local Client = script.Parent
local Avatars = require(Client:WaitForChild("Avatars"))
local Icons = require(Client:WaitForChild("Icons"))
local Kit = require(Client:WaitForChild("Kit"))
local Ui = require(Client:WaitForChild("Ui"))

local Modes = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Modes"))
local PartyView = {}
local make, CUT = Ui.make, Kit.CUT
local CENTER = Enum.TextXAlignment.Center
local MOST = RoomConfig.MaxPlayers
local PALE = Color3.fromHex("E9E1D2") -- a way in that is not chosen
local ACCESS = {
	{ id = "Public", name = "ANYONE", color = CUT.Leaf },
	{ id = "Friends", name = "FRIENDS", color = CUT.Sun },
	{ id = "Private", name = "INVITE ONLY", color = CUT.Lilac },
}
-- What the button beside a guest says, and whether it can be pressed.
local STATES = {
	Ask = { "INVITE", true, CUT.Leaf }, Open = { "THINKING", false }, Joined = { "ON THE WAY", false }, Declined = { "SAID NO", false }, Expired = { "ASK AGAIN", true, CUT.Sun }, Gone = { "ASK AGAIN", true, CUT.Sun }, Off = { "NO INVITES", false },
} :: { [string]: { any } }

-- One place in the crew: a sticker of a person, a paper doll for a free seat, or the outline of a seat that is not needed.
type Seat = { key: TextButton, set: (id: number?, kind: "Person" | "Free" | "None", words: string?, color: Color3?, level: number?) -> () }
local function seat(parent: Instance, k: number, x: number, y: number, w: number, h: number, press: () -> ()): Seat
	local key = make("TextButton", { Name = `Seat{k}`, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, SelectionImageObject = Kit.halo() }, parent)
	local size = UDim2.fromOffset(w, h - 20)
	local free = Kit.art(key, "CrewDoll", 0, 0, 0, 0)
	local none = Kit.art(key, "CrewDollOpen", 0, 0, 0, 0)
	free.Size, none.Size, free.ScaleType, none.ScaleType = size, size, Enum.ScaleType.Fit, Enum.ScaleType.Fit
	none.ImageTransparency, free.ImageColor3 = 0.25, CUT.Mustard
	local body = make("Frame", { Name = "Person", Size = size, BackgroundTransparency = 1 }, key)
	local tag = Kit.piece(key, "Scrap", 1, h - 22, w - 2, 22, CUT.White, if k % 2 == 0 then 2 else -2, 0, 2)
	local name = Kit.text(tag.face, "", 3, 0, w - 8, 22, 15, CUT.Ink, CENTER, Kit.COMIC)
	local badge = Kit.box(key, w - 25, 2, 28, 28, CUT.Sun, 14) -- how far they have come
	badge.ZIndex, badge.Visible = 4, false
	make("UIStroke", { Color = CUT.Ink, Thickness = 2 }, badge)
	local rank = Kit.text(badge, "", 0, 0, 28, 28, 15, CUT.Ink, CENTER, Kit.COMIC)
	rank.TextTruncate = Enum.TextTruncate.None
	key.Activated:Connect(press)
	local shown: number? = nil
	return {
		key = key,
		set = function(id, kind, words, color, level)
			badge.Visible, rank.Text = level ~= nil, tostring(level or "")
			if id ~= shown then
				shown = id
				body:ClearAllChildren()
				if id then
					Avatars.show(body, id, k)
				end
			end
			free.Visible, none.Visible = kind == "Free", kind == "None"
			tag.base.Visible = words ~= nil
			name.Text = (words or ""):upper()
			tag.face.ImageColor3 = color or CUT.White
		end,
	}
end

function PartyView.new(gui: ScreenGui, act: Ui.Actions): Ui.View
	-- The letter ------------------------------------------------------------------------------------------------
	local desk = Kit.desk(gui, "Form")
	local form = desk.panel
	Kit.piece(form, "Scrap", 84, 84, 634, 350, CUT.Mustard, 1, 0, 6)
	Kit.piece(form, "Scrap", 74, 92, 622, 350, CUT.Coral, -0.6, 0, 5)
	Kit.art(form, "CrewMonster", 500, 6, 172, 119)
	local sheet = Kit.art(form, "CrewPaper", 58, 96, 618, 348)
	sheet.BackgroundTransparency, sheet.BackgroundColor3 = if sheet.Image == "" then 0 else 1, Color3.fromHex("F4E6CB")
	Kit.scraps(form, PartyText.Title, 128, 40, 64)
	local bill = Kit.piece(form, "Scrap", 716, 22, 100, 78, CUT.White, 3, 0, 5)
	local due = Kit.text(bill.face, "Boss bins this in", 6, 6, 88, 32, 15, CUT.Ink, CENTER, Kit.PLAIN)
	due.TextWrapped, due.TextTruncate, due.LineHeight = true, Enum.TextTruncate.None, 0.9
	local formClock = Kit.text(bill.face, "", 0, 38, 100, 36, 34, CUT.Red, CENTER, Kit.COMIC)

	Kit.text(form, PartyText.CrewSize, 122, 140, 470, 30, 24, CUT.Ink, nil, Kit.HAND)
	local dolls = {}
	local most = MOST -- what the form says now
	for k = 1, MOST do
		dolls[k] = seat(form, k, 122 + (k - 1) * 74, 170, 70, 108, function()
			act.pickMax(k)
		end)
		dolls[k].key.Name = `Size{k}`
	end
	local less = Kit.press(form, "–", 428, 192, 58, 58, CUT.Sun, CUT.Ink, 40, function()
		act.pickMax(math.max(1, most - 1))
	end, nil, -1)
	local many = Kit.text(form, "", 488, 184, 70, 80, 72, CUT.Red, CENTER, Kit.COMIC)
	local more = Kit.press(form, "+", 560, 192, 58, 58, CUT.Sun, CUT.Ink, 40, function()
		act.pickMax(math.min(MOST, most + 1))
	end, nil, 1)
	less.key.Name, more.key.Name = "Less", "More"
	Kit.text(form, PartyText.WhoCanJoin, 122, 280, 300, 28, 24, CUT.Ink, nil, Kit.HAND)
	local rule = Kit.text(form, "", 330, 284, 290, 22, 15, CUT.Teal, Enum.TextXAlignment.Right, Kit.PLAIN)
	local ways: { [string]: { press: Kit.Press, tick: Kit.Piece } } = {}
	for i, way in ACCESS do
		local press = Kit.press(form, way.name, 122 + (i - 1) * 168, 312, 160, 48, way.color, CUT.Ink, 22, function()
			act.pickAccess(way.id)
		end)
		press.key.Name = way.id
		local tick = Kit.piece(press.base, "Scrap", 138, -10, 30, 30, CUT.Red, 6, 2, 2)
		Kit.text(tick.face, "✓", 0, 0, 30, 30, 22, CUT.White, CENTER, Kit.PLAIN)
		ways[way.id] = { press = press, tick = tick }
	end
	local back = Kit.press(form, PartyText.Back:upper(), 190, 384, 120, 50, CUT.Grey, CUT.Ink, 22, act.leave, nil, 1)
	back.key.Name = "Back"
	local create = Kit.press(form, "CREATE PARTY", 334, 378, 250, 60, CUT.Coral, CUT.White, 32, act.create, nil, -1.5)
	create.key.Name = "Create"
	Kit.art(form, "CrewClaw", -8, 206, 132, 105)
	local modeKey = Kit.press(form, "", 660, 292, 158, 98, CUT.Sun, CUT.Ink, 18, act.pickMode, nil, -2)
	modeKey.key.Name = "Mode"
	Kit.text(modeKey.face, PartyText.Mode .. "  >", 5, 4, 148, 20, 15, CUT.Teal, CENTER, Kit.BOLD)
	local modeName = Kit.text(modeKey.face, "", 4, 24, 150, 26, 19, CUT.Ink, CENTER, Kit.COMIC)
	local line = Kit.text(modeKey.face, "", 8, 51, 142, 42, 15, CUT.Ink, CENTER, Kit.PLAIN)
	line.TextWrapped, line.TextTruncate = true, Enum.TextTruncate.None
	-- A note stuck on the side: the contract of the day instead of an own one
	local today = Kit.press(form, "", 706, 150, 106, 118, CUT.Lilac, CUT.Ink, 15, act.pickDaily, nil, 3)
	today.key.Name = "Daily"
	Icons.paper(today.face, "Contract", UDim2.fromOffset(53, 42), 66)
	local todayWords = Kit.text(today.face, PartyText.Daily, 4, 74, 98, 40, 16, CUT.Ink, CENTER, Kit.COMIC)
	todayWords.TextWrapped, todayWords.TextTruncate = true, Enum.TextTruncate.None
	local todayTick = Kit.piece(today.base, "Scrap", 84, -10, 32, 32, CUT.Red, 6, 2, 2)
	Kit.text(todayTick.face, "✓", 0, 0, 32, 32, 24, CUT.White, CENTER, Kit.PLAIN)

	-- In the story the same note says which chapter. Only those they have opened take turns
	local part = Kit.press(form, "", 706, 150, 106, 118, CUT.Sun, CUT.Ink, 15, act.pickChapter, nil, 3)
	part.key.Name = "Chapter"
	local partNumber = Kit.text(part.face, "", 4, 8, 98, 22, 16, CUT.Teal, CENTER, Kit.BOLD)
	local partTitle = Kit.text(part.face, "", 6, 32, 94, 60, 18, CUT.Ink, CENTER, Kit.COMIC)
	partTitle.TextWrapped, partTitle.TextTruncate = true, Enum.TextTruncate.None
	local partState = Kit.text(part.face, "", 4, 94, 98, 20, 15, CUT.Red, CENTER, Kit.BOLD)

	-- The waiting crew ------------------------------------------------------------------------------------------
	local W, H = 640, 172
	local STRIP_HOME = UDim2.new(0.5, 0, 1, -8)
	local strip = make("Frame", { Name = "Party", AnchorPoint = Vector2.new(0.5, 1), Position = STRIP_HOME, Size = UDim2.fromOffset(W, H), BackgroundTransparency = 1, Visible = false }, gui)
	Ui.fit(gui, strip, W, H, 100, 8)
	Kit.piece(strip, "Scrap", 6, 44, W - 14, 122, CUT.Coral, 0.5, 0, 6)
	Kit.piece(strip, "Paper", 0, 38, W - 4, 126, Kit.WHITE, 0, 0, 3)
	local stub = Kit.piece(strip, "Scrap", 14, 26, 108, 128, CUT.Sun, -2, 3, 4)
	local stubTitle = Kit.text(stub.face, "", 4, 6, 100, 22, 17, CUT.Ink, CENTER, Kit.COMIC)
	local stubClock = Kit.text(stub.face, "", 0, 27, 108, 46, 40, CUT.Red, CENTER, Kit.COMIC)
	local chip = Kit.text(stub.face, "", 4, 76, 100, 20, 15, CUT.Ink, CENTER, Kit.PLAIN)
	local count = Kit.text(stub.face, "", 4, 96, 100, 24, 20, CUT.Ink, CENTER, Kit.COMIC)
	local capsule = Kit.marker(strip, "", 132, 20, 190, 26, 16)
	capsule.TextWrapped = false
	local inviting = false
	local latest: Ui.Model? = nil
	local drawInvites: (Ui.Model) -> ()
	local seats = {}
	for k = 1, MOST do
		seats[k] = seat(strip, k, 132 + (k - 1) * 88, 46, 84, 114, function()
			if latest and latest.isHost and k > #latest.members and k <= latest.max and latest.phase == "Filling" then
				inviting = not inviting
				drawInvites(latest)
			end
		end)
	end
	local start = Kit.press(strip, PartyText.Start, 492, 48, 130, 56, CUT.Coral, CUT.White, 21, act.start, nil, -1)
	local leave = Kit.press(strip, PartyText.Leave, 492, 110, 130, 46, CUT.Grey, CUT.Ink, 19, act.leave, nil, 1)
	start.key.Name, leave.key.Name = "Start", "Leave"
	local side = Kit.text(strip, "", 492, 48, 130, 58, 15, CUT.Ink, CENTER, Kit.PLAIN)
	side.TextWrapped, side.TextTruncate = true, Enum.TextTruncate.None

	-- People to invite ------------------------------------------------------------------------------------------
	local LIST_HOME = UDim2.fromScale(0.5, 0.45)
	local list = make("Frame", { Name = "Invite", AnchorPoint = Vector2.new(0.5, 0.5), Position = LIST_HOME, Size = UDim2.fromOffset(420, 318), BackgroundTransparency = 1, Visible = false }, gui)
	Ui.fit(gui, list, 440, 366, 0, 0, 0, 0.44)
	Kit.piece(list, "Scrap", 6, 20, 412, 296, CUT.Lilac, 0.8, 0, 6)
	Kit.piece(list, "Paper", 0, 14, 412, 296, Kit.WHITE, 0, 0, 3)
	Kit.scraps(list, PartyText.Invite.title, 22, -2, 42)
	local listClock = Kit.text(list, "", 246, 18, 100, 40, 30, CUT.Red, CENTER, Kit.COMIC)
	Kit.close(list, 350, 6, function()
		inviting = false
		if latest then
			drawInvites(latest)
		end
	end)
	local roll = make("ScrollingFrame", { Name = "People", Position = UDim2.fromOffset(16, 66), Size = UDim2.fromOffset(384, 232), BackgroundTransparency = 1, ScrollBarThickness = 9, ScrollBarImageColor3 = CUT.Ink, ScrollBarImageTransparency = 0.35, CanvasSize = UDim2.new(), Selectable = false, ScrollingDirection = Enum.ScrollingDirection.Y }, list)
	local nobody = Kit.text(list, PartyText.Invite.none, 40, 130, 332, 70, 21, CUT.Ink, CENTER, Kit.HAND)
	nobody.TextWrapped = true
	local rows: { [number]: { frame: Frame, press: Kit.Press } } = {}

	function drawInvites(model: Ui.Model)
		local open = inviting and model.kind == "party" and model.isHost and model.phase == "Filling" and #model.members < model.max
		inviting = open
		if open then
			local here = {}
			for order, guest in model.guests do
				here[guest.id] = true
				local row = rows[guest.id]
				if not row then
					local frame = make("Frame", { Name = "Guest", Size = UDim2.fromOffset(368, 58), BackgroundTransparency = 1 }, roll)
					local photo = make("ImageLabel", { Position = UDim2.fromOffset(6, 5), Size = UDim2.fromOffset(46, 46), BackgroundColor3 = CUT.Teal, Image = Ui.face(guest.id) }, frame)
					make("UIStroke", { Color = CUT.White, Thickness = 3 }, photo)
					Kit.text(frame, guest.name:upper(), 64, 0, 156, 56, 18, CUT.Ink, nil, Kit.COMIC)
					Kit.box(frame, 0, 56, 364, 2, Color3.fromHex("9DB8C0")).BackgroundTransparency = 0.35
					local press = Kit.press(frame, "", 226, 5, 132, 46, CUT.Leaf, CUT.Ink, 17, function()
						act.invite(guest.id)
					end)
					row = { frame = frame, press = press }
					rows[guest.id] = row
				end
				row.frame.Position = UDim2.fromOffset(2, (order - 1) * 60)
				local state = STATES[guest.state or "Ask"] or STATES.Ask
				row.press.set(state[2] and not (guest.again and guest.again > 0), if guest.again and guest.again > 0 then `{state[1]} {guest.again}` else state[1], state[3])
			end
			for id, row in rows do
				if not here[id] then
					row.frame:Destroy()
					rows[id] = nil
				end
			end
			roll.CanvasSize = UDim2.fromOffset(0, #model.guests * 60)
			nobody.Visible = #model.guests == 0
			listClock.Text = PartyText.clock(model.seconds)
		end
		Ui.show(list, LIST_HOME, open, Vector2.new(0, 30))
		Ui.show(strip, STRIP_HOME, model.kind == "party" and not (open and gui.AbsoluteSize.Y < 520), Vector2.new(0, 60)) -- a phone has no room for both
	end

	-- Notes -----------------------------------------------------------------------------------------------------
	local NOTE_HOME = UDim2.new(0.5, 0, 0, 62)
	local note = make("Frame", { Name = "Notice", AnchorPoint = Vector2.new(0.5, 0), Position = NOTE_HOME, Size = UDim2.fromOffset(460, 84), BackgroundTransparency = 1, Visible = false, ZIndex = 5 }, gui)
	Ui.fit(gui, note, 460, 84, 12, 6)
	Kit.piece(note, "Scrap", 0, 0, 460, 80, CUT.White, -0.5, 0, 5)
	local mark = Kit.piece(note, "Scrap", 10, 10, 56, 58, CUT.Red, -5, 0, 3)
	local markText = Kit.text(mark.face, "!", 0, 0, 56, 58, 44, CUT.White, CENTER, Kit.COMIC)
	local noteTitle = Kit.text(note, "", 80, 7, 366, 26, 21, CUT.Ink, nil, Kit.COMIC)
	local noteLine = Kit.text(note, "", 80, 33, 366, 40, 15, CUT.Ink, nil, Kit.PLAIN)
	noteLine.TextWrapped, noteLine.TextYAlignment = true, Enum.TextYAlignment.Top
	local noteId = 0

	local function drawForm(model: Ui.Model)
		formClock.Text = PartyText.clock(model.seconds)
		most = model.max
		for k, doll in dolls do
			local member = model.members[k]
			doll.set(if member then member.id else nil, if member then "Person" elseif k <= model.max then "Free" else "None", if member then member.name elseif k <= model.max then "SEAT " .. k else nil, if member then CUT.White else CUT.Sun)
		end
		many.Text = tostring(model.max)
		less.set(model.max > math.max(1, #model.members))
		more.set(model.max < MOST)
		for _, way in ACCESS do
			local on, key = way.id == model.access, ways[way.id]
			key.press.set(true, nil, if on then way.color else PALE)
			key.tick.base.Visible = on
		end
		rule.Text = (PartyText.Access :: any)[model.access].line
		local mode = Modes.find(model.mode, true) or Modes.Endless
		modeName.Text, line.Text = mode.name:upper(), mode.line
		local tale, chapter = mode.id == "Story", model.chapter
		local preview = tale and not chapter
		create.set(not preview and model.max >= mode.from, if preview then PartyText.Loading elseif model.max < mode.from then "NEEDS TWO" else "CREATE PARTY")
		today.set(true, nil, if model.daily then CUT.Lilac else PALE)
		todayTick.base.Visible = model.daily
		today.base.Visible, part.base.Visible = not tale, tale
		partNumber.Text = if chapter then PartyText.Chapter:format(chapter.n) else ""
		partTitle.Text = if chapter then chapter.title else PartyText.Loading
		partState.Text = if not chapter then "" elseif chapter.going then PartyText.Going elseif chapter.done then "✓" else ""
	end

	local function drawParty(model: Ui.Model)
		local words, moving = (PartyText.Phase :: any)[model.phase], model.phase ~= "Filling"
		if not words then
			return
		end
		capsule.Text = model.roomName
		stubTitle.Text, stubClock.Text = words.title, if moving then words.line else PartyText.clock(model.seconds)
		stubClock.TextSize = if moving then 27 else 40
		chip.Text = if model.daily then PartyText.DailyChip elseif model.mode == "Monster" then "MONSTER" elseif model.mode == "Quick" then "QUICK" elseif model.mode == "Story" then "STORY" else (PartyText.Access :: any)[model.access].title
		count.Text = `{#model.members} OF {model.max}`
		for k, place in seats do
			local member = model.members[k]
			local invite = member == nil and k <= model.max and model.isHost and not moving
			local words = if member then member.name elseif invite then PartyText.Invite.seat:upper() elseif k <= model.max then "FREE" else nil
			place.set(if member then member.id else nil, if member then "Person" elseif invite then "Free" else "None", words, if invite then CUT.Leaf elseif member and member.host then CUT.Sun else CUT.White, if member then member.level else nil)
			place.key.Visible = k <= model.max
			place.key.Selectable = invite
		end
		start.base.Visible, leave.base.Visible = model.isHost and not moving, not moving
		side.Visible = moving or not model.isHost
		side.Text = if moving then PartyText.HoldOn else PartyText.GuestHint
	end

	return {
		invite = function() -- opens the list, for the example
			inviting = true
		end,
		render = function(model)
			latest = model
			if model.kind == "form" then
				drawForm(model)
			elseif model.kind == "party" then
				drawParty(model)
			end
			desk.show(model.kind == "form")
			drawInvites(model)
		end,
		notice = function(title, line, tone)
			noteId += 1
			local id = noteId
			noteTitle.Text, noteLine.Text = title, line
			local refused = tone == "Refused"
			mark.face.ImageColor3, markText.Text = if refused then CUT.Red else CUT.Teal, if refused then "!" else "i"
			mark.face.BackgroundColor3 = mark.face.ImageColor3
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
				return create.key
			end
			return if start.base.Visible then start.key else leave.key
		end,
	}
end

-- To look at it without a server: PartyView.example(gui, "form"), "daily", "party", "guest", "moving", "invite" or "notice". people are real user IDs.
function PartyView.example(gui: ScreenGui, which: string?, people: { number }?): Ui.View
	local none = function() end
	local view = PartyView.new(gui, { pickMax = none, pickAccess = none, pickDaily = none, pickMode = none, pickChapter = none, create = none, start = none, leave = none, invite = none } :: any)
	local ids, names = people or { 1, 2, 3 }, { "Mint", "Pickle", "AVeryLongDisplayName", "Waffle" }
	local kind = which or "form"
	local members = {}
	for i = 1, if kind == "form" then 1 elseif kind == "moving" then 3 else 2 do
		members[i] = { id = ids[i] or i, name = names[i], host = i == 1, you = i == (if kind == "guest" then 2 else 1), level = i * 37 - 30 }
	end
	local guests = {}
	for i, state in { "", "Open", "Declined", "Expired", "Off" } do
		guests[i] = { id = i + 3, name = ({ "Biscuit", "Noodle", "Pebble", "AVeryLongDisplayName", "Muffin" })[i], state = if state == "" then nil else state, again = if state == "Declined" then 42 else nil }
	end
	if kind == "invite" then
		(view :: any).invite()
	end
	view.render({
		kind = if kind == "form" or kind == "daily" then "form" else "party", roomName = "STICKY SITUATION", phase = if kind == "moving" then "Sealing" else "Filling", isHost = kind ~= "guest",
		max = if kind == "form" or kind == "daily" then 3 else 4, access = "Friends", daily = kind == "daily", members = members, guests = guests, seconds = 24,
	})
	if kind == "notice" then
		local text = PartyText.Notices.Full
		view.notice(text.title, text.line, text.tone)
	end
	return view
end

return PartyView
