--!strict
-- Leads through the lesson on the screen: what the boss says, the hint, the list, the arrow, and the three papers. The server decides when a
-- task is done. Nobody has to listen to the end: whoever is quicker hears the next lines at once.
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Steps = require(ReplicatedStorage:WaitForChild("Tutorial"):WaitForChild("Steps"))
local Settings = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Settings")) :: any
local Text = require(ReplicatedStorage.Common:WaitForChild("TutorialText"))
local Keys = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Client"):WaitForChild("Keys"))
local BossTalk = require(Client:WaitForChild("BossTalk"))
local Kit = require(Client:WaitForChild("Kit")) :: any
local Ui = require(Client:WaitForChild("Ui")) :: any
local Wire = require(Client:WaitForChild("Wire"))
local ChoiceView = require(Client:WaitForChild("ChoiceView"))
local DiplomaView = require(Client:WaitForChild("DiplomaView"))
local FormView = require(Client:WaitForChild("FormView"))
local BossController = require(script.Parent:WaitForChild("BossController"))
local LegsController = require(script.Parent:WaitForChild("LegsController"))
local PocketController = require(script.Parent:WaitForChild("PocketController"))
local SceneController = require(script.Parent:WaitForChild("SceneController"))

local LessonController = {}
local me = Players.LocalPlayer

-- Keys the way this device calls them: on a PlayStation controller A is a cross.
local function fill(line: string): string
	local with = UserInputService.PreferredInput
	local device: Text.Device = if with == Enum.PreferredInput.Touch then "Touch" elseif with == Enum.PreferredInput.Gamepad then "Gamepad" else "Keyboard"
	local once = { Sprint = Settings.of(me, "Sprint") == "Toggle", Sneak = Settings.of(me, "Sneak") == "Toggle" }
	return Text.fill(line, device, once, function(code)
		local ok, name = pcall(function()
			return if device == "Keyboard" then Keys.told(code) else UserInputService:GetStringForKeyCode((Enum.KeyCode :: any)[code])
		end)
		return if ok then name else ""
	end)
end

local function line(key: string, of: Text.Line?, word: string?): BossTalk.Line
	return { text = Text.line(key, Wire.lines, word), mood = of and of.mood, sound = of and of.sound }
end

-- What he says before this task. Their word comes first in the toy room.
local function speech(view: Wire.View): { BossTalk.Line }
	local list: { BossTalk.Line } = {}
	if view.over then
		return { line("Bye", Text.Diploma.Bye) }
	elseif not view.task then
		return list
	end
	if view.task == "Sneak" and view.about and Text.Word[view.about] then
		table.insert(list, line(`Word.{view.about}`, Text.Word[view.about], view.word))
	end
	for i, one in Text.Tasks[view.task].say or {} do
		table.insert(list, line(`{view.task}.{i}`, one, view.word or "CHICKEN"))
	end
	return list
end

function LessonController.Start()
	local gui = Kit.gui("LessonUI", 10)
	local form: FormView.View, choice: ChoiceView.View, diploma: DiplomaView.View
	local talk: BossTalk.Talk
	local talking, leaving, asked = false, false, 0
	local tags = 0 -- how many tags to press are on the screen

	local function cover() -- one thing at a time: no tags and no thumb buttons under a paper
		local paper = talking or form.panel.Visible or choice.panel.Visible or diploma.panel.Visible
		ProximityPromptService.Enabled = not paper
		LegsController.Cover(paper)
		PocketController.Cover(paper)
	end
	local function leave()
		if not leaving then
			leaving = true
			diploma.going(true)
			talk.note(Text.Diploma.Going, true)
			Wire.ask("Leave")
		end
	end
	form = FormView.new(gui, function(word)
		asked += 1
		local mine = asked
		form.wait(true)
		Wire.ask("Write", string.sub(word, 1, 100))
		task.delay(8, function() -- a lost answer must not lock the form
			if asked == mine then
				form.wait(false)
			end
		end)
	end)
	choice = ChoiceView.new(gui, function(what)
		Wire.ask("Choose", what)
	end)
	diploma = DiplomaView.new(gui, me.DisplayName, leave)
	talk = BossTalk.new({
		name = "BossTalk", order = 30, fill = fill,
		talking = function(on)
			talking = on
			cover()
			if not on then
				BossController.Back()
			end
		end,
		feel = BossController.Feel,
		line = function(number)
			if number == 4 then -- hello is said, now it is their turn
				BossController.Back()
			end
		end,
	})
	for _, view in { form, choice, diploma } :: { any } do
		view.panel:GetPropertyChangedSignal("Visible"):Connect(cover)
	end
	Ui.freeMouse("LessonPointer", function()
		return form.panel.Visible or choice.panel.Visible or diploma.panel.Visible
	end)

	-- The clock of the capsule
	local wall = Kit.gui("LessonClock", 9) -- its own, because the papers move the other one up beside the buttons of Roblox
	local clock = Ui.make("Frame", { Name = "Clock", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 62), Size = UDim2.fromOffset(150, 64), BackgroundTransparency = 1, Visible = false }, wall)
	Kit.fit(wall, clock)
	Kit.piece(clock, "Scrap", 0, 0, 150, 64, Kit.CUT.Sky, 1, 2, 4)
	Kit.text(clock, Text.Clock, 6, 4, 138, 20, 15, Kit.CUT.Ink, Enum.TextXAlignment.Center, Kit.COMIC)
	local left = Kit.text(clock, "", 6, 22, 138, 38, 32, Kit.CUT.Ink, Enum.TextXAlignment.Center, Kit.COMIC)

	local function hint(view: Wire.View)
		local id = Steps.hint(Wire.state(view))
		if view.over or not id then
			talk.hint(nil)
			return
		end
		talk.hint(if Text.First[id] then Text.line(`First.{id}`, Wire.lines) else Text.line(`{id}.hint`, Wire.lines), "Calm")
	end
	local function papers(view: Wire.View?) -- what belongs on the screen once he has said what he had to say
		local quiet = view ~= nil and not talking
		form.show(quiet and (view :: any).task == "Write")
		choice.show(quiet and (view :: any).task == "Choose")
		diploma.show(quiet and (view :: any).over)
	end
	local function speak(lines: { BossTalk.Line })
		papers(nil)
		talk.say(lines, function()
			papers(Wire.view)
		end)
	end

	local shown: string? = nil -- the last task he has spoken about
	local function draw(view: Wire.View, before: Wire.View?)
		local id = if view.over then "Over" else view.task or ""
		local room = Steps.Rooms[view.room]
		local at = if view.task then table.find(room.tasks, view.task) or 1 else #room.tasks + 1
		local rows = {}
		for i, name in room.tasks do
			rows[i] = { text = Text.Tasks[name].list, done = view.over or i < at }
		end
		talk.tasks(if view.over then nil else Text.Rooms[room.id], rows)
		hint(view)
		diploma.draw(view.reward)
		local target = Steps.target(Wire.state(view))
		talk.point(if target then function()
			return if talking or tags > 0 then nil else SceneController.spot(target)
		end else nil)
		clock.Visible = view.ends ~= nil and not view.over
		if id ~= shown then
			if shown then
				SceneController.Sound(if view.over then "Win" elseif before and before.task == "Bell" then "CallBell" elseif before and before.task == "Write" then "ContractStamp" elseif before and before.task == "Counter" then "CoinJingle" else "PencilTick1", nil, 0.5)
			end
			shown = id
			asked += 1
			form.wait(false)
			local lines = speech(view)
			if #lines > 0 then
				speak(lines)
			else
				talk.hush() -- they were quicker than he was
				papers(view)
			end
		elseif before and view.extra > before.extra then
			local number = math.min(view.extra, #Text.More)
			speak({ line(`More.{number}`, Text.More[number]) })
		end
		if view.over then
			talk.skip(nil)
		end
	end

	-- Nothing is said under the loading screen.
	local from = os.clock()
	while not me:GetAttribute("Loaded") and (me.PlayerGui:FindFirstChild("Loading") or os.clock() - from < 4) do
		task.wait(0.1)
	end
	Wire.ask("Seen")
	talk.skip(function()
		talk.ask({ text = Text.line("Skip", Wire.lines), mood = Text.Skip.mood, yes = Text.Skip.yes, no = Text.Skip.no }, function(yes)
			if yes then
				leave()
			end
		end)
	end)
	ProximityPromptService.PromptShown:Connect(function()
		tags += 1
	end)
	ProximityPromptService.PromptHidden:Connect(function()
		tags = math.max(0, tags - 1)
	end)
	while not Wire.view do
		task.wait()
	end
	if (Wire.view :: Wire.View).task == "Walk" then
		BossController.Film()
	end
	Wire.follow(draw)
	Wire.hear(function(what, value)
		local view = Wire.view
		if what == "Notice" then
			talk.note(Text.Notices[value] or "", false)
		elseif what == "Empty" then
			asked += 1
			form.wait(false)
			talk.note(Text.Notices.Empty, false)
		elseif what == "Bump" then
			talk.note(Text.line(`Bump.{value}`, Wire.lines), true)
		elseif what == "Deeper" and view then
			speak({ line("Deeper", Text.Deeper) })
		elseif what == "Stay" then
			leaving = false
			diploma.going(false)
			talk.note(Text.Notices[value] or "", false)
		end
	end)
	local function again()
		if Wire.view then
			hint(Wire.view)
		end
		talk.refresh()
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(again)
	for _, name in { "SetSprint", "SetSneak" } do
		me:GetAttributeChangedSignal(name):Connect(again)
	end
	while true do
		local view = Wire.view
		if view and view.ends then
			local seconds = math.max(0, math.ceil(view.ends - workspace:GetServerTimeNow()))
			left.Text = string.format("%d:%02d", seconds // 60, seconds % 60)
		end
		task.wait(0.2)
	end
end

function LessonController.Init()
	Wire.start()
end

return LessonController
