--!strict
-- The boss talks: a strip of paper at the bottom of the screen with his face, letter by letter and with a mumble for every few of them. With
-- it come the small hint at the top, the checklist, the SKIP button, a card with a question, and the arrow over whatever matters right now.
-- It knows nothing about the lesson. When each letter comes is in Common.Typing, every word in Common.TutorialText.
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent
local Common = game:GetService("ReplicatedStorage"):WaitForChild("Common")
local Keys = require(Common:WaitForChild("Client"):WaitForChild("Keys"))
local Published = require(Common:WaitForChild("Published")) :: any
local TutorialText = require(Common:WaitForChild("TutorialText"))
local Typing = require(Common:WaitForChild("Typing"))
local Icons = require(Client:WaitForChild("Icons")) :: any
local Kit = require(Client:WaitForChild("Kit")) :: any
local Sfx = require(Client:WaitForChild("Sfx")) :: any
local Ui = require(Client:WaitForChild("Ui")) :: any

local BossTalk = {}
local make, CUT = Ui.make, Kit.CUT

export type Line = { text: string, mood: string?, sound: string? }
export type Card = { text: string, mood: string?, yes: string, no: string }
export type Options = {
	name: string?, order: number?,
	fill: ((string) -> string)?, -- puts the keys of this device into a line, see TutorialText.fill
	talking: ((boolean) -> ())?, -- he begins, and he is done
	feel: ((string, boolean) -> ())?, -- his face right now, and whether he is saying something. For his body, see BossBody
	line: ((number) -> ())?, -- this line begins
}
export type Talk = {
	say: (lines: { Line }, done: (() -> ())?) -> (), -- cuts off what he was saying
	hush: () -> (),
	busy: () -> boolean,
	hint: (string?, string?) -> (), -- one line that stays, and his face with it. nil takes it away
	tasks: (string?, { { text: string, done: boolean } }?) -> (),
	point: ((() -> Vector3?)?) -> (), -- what the arrow follows
	skip: ((() -> ())?) -> (),
	note: (string, boolean) -> (),
	ask: (Card?, ((boolean) -> ())?) -> (), -- nil puts the card away without an answer
	refresh: () -> (), -- after another device has been picked up
	destroy: () -> (),
}

BossTalk.Rest = 7 -- seconds a finished line stays before he goes on by himself
local WIDE, HIGH, ROOM = 660, 126, 478 -- the strip, and the room for words on it
local LARGE, ROWS = 23, 3
local GREET: { [string]: number } = { BossHappy = 0.55, BossAngry = 0.55, BossSurprised = 0.55, PhoneRing = 0.5, PhonePick = 0.5, PhoneHang = 0.5 }

-- Sounds. Players are kept, because a mumble comes eleven times a second. One that was not uploaded yet is silent.
local voices: { [string]: AudioPlayer } = {}
local heard: { [string]: number } = {}
local function voice(file: string, volume: number, pitch: number, rest: number?)
	if (not RunService:IsStudio() and Published.Sounds[file] == nil) or os.clock() - (heard[file] or 0) < (rest or 0) then
		return
	end
	heard[file] = os.clock()
	pcall(function()
		local player = voices[file]
		if not player or not player.Parent then
			player = Sfx.make(file, volume)
			voices[file] = player
		end
		player.PlaybackSpeed = pitch
		player:Stop()
		player.TimePosition = 0
		player:Play()
	end)
end

local function longest(list: { string }): string
	local most = ""
	for _, text in list do
		most = if #text > #most then text else most
	end
	return most
end

function BossTalk.new(options: Options?): Talk
	local set: Options = options or {}
	local gui = Kit.gui(set.name or "BossTalk", set.order or 30)
	local over = Kit.gui((set.name or "BossTalk") .. "Arrow", (set.order or 30) - 1)
	over.ScreenInsets = Enum.ScreenInsets.None
	local links: { RBXScriptConnection } = {}
	local function fill(text: string): string
		return if set.fill then set.fill(text) else text
	end

	-- The strip ----------------------------------------------------------------------------------------------------------------------
	local home = UDim2.new(0.5, 0, 1, -12)
	local strip = make("Frame", { Name = "Strip", AnchorPoint = Vector2.new(0.5, 1), Position = home, Size = UDim2.fromOffset(WIDE, HIGH), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, strip)
	local moving = make("Frame", { Name = "Moving", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, strip)
	Kit.piece(moving, "Paper", 40, 6, WIDE - 40, HIGH - 6, CUT.White, 0, 3, 5)
	local disc = make("Frame", { Name = "Disc", Position = UDim2.fromOffset(-4, -14), Size = UDim2.fromOffset(136, 136), BackgroundColor3 = CUT.Sun }, moving)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, disc)
	make("UIStroke", { Color = CUT.White, Thickness = 4 }, disc)
	local face = Icons.boss(disc, "Calm", UDim2.fromScale(0.5, 0.47), 140)
	local sign = Kit.piece(moving, "Scrap", 142, -10, 112, 28, CUT.Plum, -2, 2, 3)
	Kit.text(sign.face, TutorialText.Talk.Name, 0, 0, 112, 28, 17, CUT.White, Enum.TextXAlignment.Center, Kit.COMIC)
	local words = Kit.text(moving, "", 146, 25, ROOM, 92, LARGE, CUT.Ink, nil, Kit.PLAIN)
	words.TextWrapped, words.TextTruncate, words.TextYAlignment, words.Name = true, Enum.TextTruncate.None, Enum.TextYAlignment.Top, "Words"
	local go = make("Frame", { Name = "Go", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -12), Size = UDim2.fromOffset(44, 26), BackgroundColor3 = CUT.Ink, Visible = false }, moving)
	make("UICorner", { CornerRadius = UDim.new(0, 7) }, go)
	local key = Kit.text(go, "", 0, 0, 24, 26, 16, CUT.White, Enum.TextXAlignment.Center, Kit.COMIC)
	Icons.sign(go, "Back", UDim2.new(1, -12, 0.5, 0), 13, CUT.Sun).Rotation = 180
	local tap = make("TextButton", { Name = "Next", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Selectable = false, ZIndex = 9 }, strip)
	tap:SetAttribute("Sfx", "")

	local lines: { Line }, at = {}, 0
	local done: (() -> ())? = nil
	local plan: Typing.Plan? = nil
	local mood = Typing.mood(nil)
	local felt, spoke = "", false
	local function feel(name: string, speaking: boolean)
		if set.feel and (name ~= felt or speaking ~= spoke) then
			felt, spoke = name, speaking
			set.feel(name, speaking)
		end
	end
	local time, index, finished, rest = 0, 0, false, 0
	local card: Frame

	-- The hint -----------------------------------------------------------------------------------------------------------------------
	local top = make("Frame", { Name = "Hint", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 30, 0, 8), Size = UDim2.fromOffset(430, 56), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, top)
	Kit.piece(top, "Scrap", 22, 4, 408, 48, CUT.White, 0, 2, 4)
	local small = make("Frame", { Name = "Disc", Size = UDim2.fromOffset(56, 56), BackgroundColor3 = CUT.Sun }, top)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, small)
	make("UIStroke", { Color = CUT.White, Thickness = 3 }, small)
	local smallFace = Icons.boss(small, "Calm", UDim2.fromScale(0.5, 0.47), 58)
	local hintWords = Kit.text(top, "", 66, 6, 352, 44, 18, CUT.Ink, nil, Kit.PLAIN)
	hintWords.TextWrapped, hintWords.TextTruncate = true, Enum.TextTruncate.None
	local hinted: string? = nil
	local function drawHint()
		top.Visible = hinted ~= nil and not strip.Visible and not card.Visible
		if hinted then
			local text = Typing.final(fill(hinted))
			hintWords.Text, hintWords.TextSize = text, Kit.size(text, 352, 19, 2)
		end
	end

	-- The list -----------------------------------------------------------------------------------------------------------------------
	local list = make("Frame", { Name = "Tasks", Position = UDim2.fromOffset(10, 8), Size = UDim2.fromOffset(226, 60), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, list)
	local page = make("Frame", { Name = "Page", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, list)

	local leave: (() -> ())? = nil
	local skip = make("Frame", { Name = "Skip", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 8), Size = UDim2.fromOffset(98, 46), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, skip)
	Kit.press(skip, TutorialText.Talk.Skip, 0, 0, 98, 46, CUT.Grey, CUT.Ink, 20, function()
		if leave then
			leave()
		end
	end)
	Kit.keys(gui, skip, { [Enum.KeyCode.ButtonY] = function()
		if leave and not card.Visible then
			leave()
		end
	end }, 1900)

	local noteHome = make("Frame", { Name = "Notes", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 30, 0, 72), Size = UDim2.fromOffset(420, 40), BackgroundTransparency = 1 }, gui)
	Kit.fit(gui, noteHome)
	local note = Kit.note(noteHome, 0, 0, 420)

	-- The card -----------------------------------------------------------------------------------------------------------------------
	local middle = UDim2.fromScale(0.5, 0.48)
	card = make("Frame", { Name = "Card", AnchorPoint = Vector2.new(0.5, 0.5), Position = middle, Size = UDim2.fromOffset(500, 232), BackgroundTransparency = 1, Active = true, Visible = false, ZIndex = 5 }, gui)
	Kit.fit(gui, card)
	Kit.piece(card, "Paper", 0, 0, 500, 232, CUT.White, 0, 3, 6)
	local big = Icons.boss(card, "Happy", UDim2.fromOffset(86, 92), 150)
	local question = Kit.text(card, "", 172, 24, 304, 122, 24, CUT.Ink, nil, Kit.PLAIN)
	question.TextWrapped, question.TextTruncate = true, Enum.TextTruncate.None
	local answer: ((boolean) -> ())? = nil
	local function answered(yes: boolean)
		local act = answer
		answer = nil
		Ui.show(card, middle, false, Vector2.zero)
		if act then
			act(yes)
		end
	end
	local yes = Kit.press(card, "", 24, 160, 262, 54, CUT.Leaf, CUT.Ink, 23, function()
		answered(true)
	end)
	local no = Kit.press(card, "", 300, 160, 176, 54, CUT.Grey, CUT.Ink, 23, function()
		answered(false)
	end)
	Kit.keys(gui, card, { [Enum.KeyCode.ButtonB] = function()
		answered(false)
	end }, 2300)
	Ui.focus(card, function()
		return yes.key
	end)
	local pointer = `{gui.Name}Pointer`
	Ui.freeMouse(pointer, function()
		return card.Visible
	end)

	-- Talking ------------------------------------------------------------------------------------------------------------------------
	local function label()
		local with = UserInputService.PreferredInput
		key.Text = if with == Enum.PreferredInput.Touch then "" elseif with == Enum.PreferredInput.Gamepad then TutorialText.key("ButtonA", UserInputService:GetStringForKeyCode(Enum.KeyCode.ButtonA)) else Keys.name("KeyUse")
		key.TextSize = if #key.Text > 1 then 9 else 16
	end
	local function complete()
		local now = plan :: Typing.Plan
		finished, rest = true, 0
		words.Text, words.MaxVisibleGraphemes, go.Visible = now.final, -1, true
		moving.Position = UDim2.new()
		Icons.face(face, mood.face)
		feel(mood.face, false)
	end
	local function stop(act: boolean)
		local after = done
		local was = plan ~= nil
		lines, at, plan, done = {}, 0, nil, nil
		Ui.show(strip, home, false, Vector2.zero)
		feel("Calm", false)
		drawHint()
		if was and set.talking then
			set.talking(false)
		end
		if act and after then
			after()
		end
	end
	local function start(number: number)
		local line = lines[number]
		if not line then
			stop(true)
			return
		end
		at, time, index, finished = number, 0, 0, false
		mood = Typing.mood(line.mood)
		local now = Typing.plan(fill(line.text), line.mood)
		plan = now
		local most = longest(now.states)
		words.TextSize = Kit.size(most, ROOM, LARGE, ROWS) -- for the longest it will ever be, so nothing jumps
		words.Text, words.MaxVisibleGraphemes, go.Visible = now.states[1], 0, false
		Icons.face(face, mood.face)
		if set.line then
			task.spawn(set.line, number)
		end
		local cry = line.sound or mood.cry
		if cry then
			voice(cry, GREET[cry] or 0.5, 1)
		end
	end
	local function onward() -- the first press finishes the line, the second one goes on
		if not plan or card.Visible then
			return
		elseif not finished then
			complete()
		else
			voice("BossPage", 0.45, 1)
			start(at + 1)
		end
	end
	tap.Activated:Connect(onward)
	Kit.keys(gui, strip, { ["KeyUse"] = onward, [Enum.KeyCode.Return] = onward, [Enum.KeyCode.ButtonA] = onward })

	local function speak(dt: number)
		local now = plan
		if not now then
			return
		end
		if card.Visible then -- he waits for the answer
			strip.Visible = false
			return
		elseif not strip.Visible then
			strip.Visible = true
			drawHint()
		end
		if finished then
			rest += dt
			if rest > BossTalk.Rest then
				start(at + 1)
			end
			return
		end
		time += dt
		local beat = Typing.beat(now, time)
		local calm = Ui.calm()
		for i = index + 1, beat do
			local one = now.beats[i]
			if one.mumble and i > beat - 4 then -- after a hitch only the newest is heard
				voice(`BossMumble{one.mumble}`, 0.42, mood.pitch * (0.96 + (i * 7 % 9) / 100))
			elseif one.erase then
				voice("TypeBack", 0.3, 1.1, 0.05)
			end
		end
		index = beat
		local current = now.beats[beat]
		if current then
			if words.Text ~= now.states[current.state] then
				words.Text = now.states[current.state]
			end
			words.MaxVisibleGraphemes = current.letters
			local typing = not current.wait and not current.erase and time - current.at < 0.1
			feel(mood.face, typing)
			Icons.face(face, if typing and math.floor(time * (if calm then 3 else 8)) % 2 == 0 then "Talk" else mood.face)
			local shake = if calm then 0 elseif current.erase then 1.5 elseif mood.face == "Angry" then 2 else 0
			moving.Position = UDim2.fromOffset(math.sin(time * 61) * shake, math.cos(time * 47) * shake)
		end
		if time >= now.long then
			complete()
		end
	end

	-- The arrow ----------------------------------------------------------------------------------------------------------------------
	local arrow = make("Frame", { Name = "Arrow", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(52, 52), BackgroundColor3 = CUT.Sun, Visible = false }, over)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, arrow)
	make("UIStroke", { Color = CUT.Ink, Thickness = 3 }, arrow)
	Kit.fit(over, arrow)
	local needle = Icons.sign(arrow, "Back", UDim2.fromScale(0.5, 0.5), 28, CUT.Ink)
	local target: (() -> Vector3?)? = nil
	local function aim()
		local camera = workspace.CurrentCamera
		local spot = if target and not card.Visible then target() else nil
		arrow.Visible = spot ~= nil and camera ~= nil
		if not spot or not camera then
			return
		end
		local seen = camera:WorldToViewportPoint(spot)
		local size = camera.ViewportSize
		local center = size / 2
		local point = Vector2.new(seen.X, seen.Y)
		local edge = Vector2.new(70, 80)
		if seen.Z > 0 and point.X > edge.X and point.X < size.X - edge.X and point.Y > edge.Y and point.Y < size.Y - 40 then
			local bob = if Ui.calm() then 0 else math.sin(os.clock() * 5) * 6
			arrow.Position = UDim2.fromOffset(point.X, math.max(point.Y - 62 + bob, edge.Y))
			needle.Rotation = 270
			return
		end
		local way = point - center
		if seen.Z <= 0 then -- behind the camera everything is the other way round
			way = Vector2.new(-way.X, math.abs(way.Y))
		end
		way = if way.Magnitude < 1 then Vector2.yAxis else way
		local room = center - edge
		local share = math.min(room.X / math.max(1e-3, math.abs(way.X)), room.Y / math.max(1e-3, math.abs(way.Y)))
		local stand = center + way * share
		arrow.Position = UDim2.fromOffset(stand.X, stand.Y)
		needle.Rotation = math.deg(math.atan2(way.Y, way.X)) + 180
	end

	table.insert(links, RunService.PreRender:Connect(function(dt)
		speak(dt)
		aim()
	end))
	table.insert(links, UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(label))
	table.insert(links, card:GetPropertyChangedSignal("Visible"):Connect(drawHint))
	label()

	return {
		say = function(new, after)
			if plan then
				stop(false)
			end
			if #new == 0 then
				if after then
					after()
				end
				return
			end
			lines, done = new, after
			if set.talking then
				set.talking(true)
			end
			start(1)
			if not card.Visible then
				Ui.show(strip, home, true, Vector2.new(0, 60))
			end
			drawHint()
		end,
		hush = function()
			if plan then
				stop(false)
			end
		end,
		busy = function()
			return plan ~= nil
		end,
		hint = function(text, how)
			hinted = text
			Icons.face(smallFace, Typing.mood(how).face)
			drawHint()
		end,
		tasks = function(title, rows)
			page:ClearAllChildren()
			list.Visible = title ~= nil and rows ~= nil
			if not title or not rows then
				return
			end
			local high = 42 + #rows * 25
			list.Size = UDim2.fromOffset(226, high)
			Kit.piece(page, "Scrap", 0, 0, 226, high, CUT.White, 0, 2, 4)
			Kit.marker(page, title, 8, 6, 210, 27, 17)
			for i, row in rows do
				local y = 13 + i * 25
				local box = make("Frame", { Name = "Box", Position = UDim2.fromOffset(13, y), Size = UDim2.fromOffset(17, 17), BackgroundColor3 = if row.done then CUT.Leaf else CUT.White }, page)
				make("UIStroke", { Color = CUT.Ink, Thickness = 2 }, box)
				if row.done then
					Icons.sign(box, "Tick", UDim2.fromScale(0.5, 0.42), 19, CUT.Ink)
				end
				local text = Kit.text(page, row.text, 39, y - 3, 180, 23, Kit.size(row.text, 180, 15), CUT.Ink, nil, Kit.PLAIN)
				text.TextTransparency = if row.done then 0.4 else 0
			end
		end,
		point = function(new)
			target = new
		end,
		skip = function(act)
			leave, skip.Visible = act, act ~= nil
		end,
		note = function(text, good)
			note(text, good)
		end,
		ask = function(new, act)
			answer = act
			if new then
				local text = Typing.final(fill(new.text))
				question.Text, question.TextSize = text, Kit.size(text, 304, 25, 4)
				Icons.face(big, Typing.mood(new.mood).face)
				yes.key.Text, no.key.Text = new.yes, new.no
				yes.key.TextSize, no.key.TextSize = Kit.size(new.yes, 250, 23), Kit.size(new.no, 164, 23)
				local cry = Typing.mood(new.mood).cry
				if cry then
					voice(cry, 0.5, 1)
				end
			end
			Ui.show(card, middle, new ~= nil, Vector2.new(0, 40))
		end,
		refresh = function()
			drawHint()
			local line = lines[at]
			if plan and line then
				plan = Typing.plan(fill(line.text), line.mood)
				complete()
			end
		end,
		destroy = function()
			for _, link in links do
				link:Disconnect()
			end
			RunService:UnbindFromRenderStep(pointer)
			gui:Destroy()
			over:Destroy()
		end,
	}
end

-- To look at it in Studio, from the command line of a client while the game runs.
function BossTalk.example(): Talk
	local talk = BossTalk.new({ name = "BossTalkExample" })
	talk.hint("This is a hint.", "Happy")
	talk.say({
		{ text = "Hello! This is how I talk.", mood = "Happy" },
		{ text = "I like ~~tea~~ coffee, and a lot of it.", mood = "Calm" },
		{ text = "WHO TOOK MY MUG?", mood = "Angry" },
		{ text = "Oh. It is right here.", mood = "Surprised" },
	})
	return talk
end

return BossTalk
