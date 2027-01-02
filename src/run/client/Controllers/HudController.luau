--!strict
-- The run HUD: clock and goal, crew list, what you carry, the vote and the result. The contract itself is in WriteController.
-- Looks after assets/previews/Concept_RunHUD_B.png, with the pieces of Sticker.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Keys = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Client"):WaitForChild("Keys"))
local GaitController = require(script.Parent:WaitForChild("GaitController"))
local Hardware = require(Client:WaitForChild("Hardware"))
local Icons = require(Client:WaitForChild("Icons"))
local Shop = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Shop"))
local Kit = require(Client:WaitForChild("Kit"))
local Layer = require(Client:WaitForChild("Layer"))
local Breath = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Breath"))
local Ballot = require(Client:WaitForChild("Ballot"))
local Mutations = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Mutations"))
local MoodController = require(script.Parent:WaitForChild("MoodController"))
local RunConfig = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunConfig"))
local Objectives = require(ReplicatedStorage.Run:WaitForChild("Objectives"))
local Excuse = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Excuse"))
local RunText = require(ReplicatedStorage.Run:WaitForChild("RunText"))
local Tricks = require(ReplicatedStorage.Run:WaitForChild("Tricks"))
local GearRules = require(ReplicatedStorage.Run:WaitForChild("GearRules"))
local State = require(Client:WaitForChild("State"))
local Sticker = require(Client:WaitForChild("Sticker"))
local Thumbs = require(Client:WaitForChild("Thumbs"))
local Ui = require(Client:WaitForChild("Ui"))

local DepthReport = require(script.Parent:WaitForChild("DepthReport"))
local JobController = require(script.Parent:WaitForChild("JobController"))
local Tools = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Tools"))
local ClosingController = require(script.Parent:WaitForChild("ClosingController"))
local CompassController = require(script.Parent:WaitForChild("CompassController"))
local ToolController = require(script.Parent:WaitForChild("ToolController"))
local Nerve = require(ReplicatedStorage.Run:WaitForChild("Nerve"))
local Settings = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Settings"))
local HudController = {}
HudController.ShelfOpen = false -- the shelf panel needs the same space as the dock

Kit.HEAVY = Kit.COMIC -- every headline of a run
local make, box, text, plate, button = Ui.make, Kit.box, Kit.text, Kit.plate, Kit.button
local INK_RED = Color3.fromHex("A62222")
local CENTER, RIGHT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Right
local gui: ScreenGui

local function round_(item: GuiObject, px: number)
	make("UICorner", { CornerRadius = UDim.new(0, px) }, item)
end

-- at: where it lies, or its name in Layout when every player may move it.
local function group(name: string, w: number, h: number, anchor: Vector2, at: UDim2 | string): Frame
	local item = make("Frame", { Name = name, AnchorPoint = anchor, Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Visible = false }, gui)
	if type(at) == "string" then
		Layer.add(gui, item, at)
	else
		item.Position = at
		Kit.fit(gui, item)
	end
	return item
end

-- The largest size of a line that shrinks to fit. The limit is in screen pixels, so it has to grow with the group it is in.
local function limit(line: TextLabel, size: number): (number) -> ()
	local most = make("UITextSizeConstraint", { MaxTextSize = size }, line)
	local home = line.Parent
	while home and home.Parent ~= gui do
		home = home.Parent
	end
	local scale = home and home:FindFirstChildOfClass("UIScale")
	local function grow()
		most.MaxTextSize = math.max(1, size * (if scale then scale.Scale else 1))
	end
	if scale then
		scale:GetPropertyChangedSignal("Scale"):Connect(grow)
	end
	grow()
	return function(new: number)
		size = new
		grow()
	end
end

-- A phone: thumbs at the bottom, and no room to spare. Everything that can wait is hidden there, see docs/art/UI_STYLE.md.
local function small(): boolean
	return Ui.phone(gui)
end

-- Top: a red punch clock that peeks in from above, the goal on the ticket it has just printed, nothing else.
local strip: Frame, goal: TextLabel, detail: TextLabel
local setClock: (string, Color3) -> ()
local layStrip: () -> ()
local FRESH = 7 -- seconds that a phone shows the line below the goal
local news = { title = "", till = 0 }

local function buildStrip()
	strip = group("Strip", 480, 70, Vector2.new(0.5, 0), "Clock")
	strip:AddTag("HudBoard") -- tags of things in the world stay below it
	local ticket = Sticker.art(strip, "Ticket", 0, 0, 1, 1, 1)
	local clock = Sticker.art(strip, "Clock", 0, 0, 1, 1, 3) -- its upper half is in the bar of Roblox
	local time_ = text(clock, "", 0, 0, 0, 0, 31, Kit.YELLOW, CENTER, Kit.COMIC)
	time_.AnchorPoint, time_.Position, time_.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.512, 0.655), UDim2.fromScale(0.54, 0.4)
	setClock = function(words: string, color: Color3)
		if time_.Text ~= words then
			time_.Text = words
		end
		time_.TextColor3 = color
	end
	goal = text(strip, "", 0, 0, 1, 1, 20, Sticker.NAVY, CENTER, Kit.COMIC)
	detail = text(strip, "", 0, 0, 1, 1, 13, Color3.fromHex("3A3F66"), CENTER, Kit.PLAIN)
	goal.ZIndex, detail.ZIndex = 4, 4
	goal.TextScaled, detail.TextScaled = true, true -- some tasks and things have long names
	local goalSize, detailSize = limit(goal, 20), limit(detail, 13)
	local shown = ""
	layStrip = function()
		local phone = small()
		local words = detail.Text ~= "" and (not phone or os.clock() < news.till or State.get("Phase") ~= "Contract")
		local key = `{phone} {words}`
		if key == shown then
			return
		end
		shown = key
		local k = if phone then 0.7 else 0.86
		local high = if phone then (if words then 62 else 48) else 62
		strip.Size = UDim2.fromOffset(480, high + 6)
		ticket.Position, ticket.Size = UDim2.fromOffset(240 - 188 * k, 0), UDim2.fromOffset(376 * k, high)
		clock.Position, clock.Size, time_.TextSize = UDim2.fromOffset(240 - 97 * k, -71 * k), UDim2.fromOffset(194 * k, 92.6 * k), 31 * k
		local from = 22 * k -- the clock covers as much
		goal.Position, goal.Size = UDim2.fromOffset(240 - 168 * k, from), UDim2.fromOffset(336 * k, if words then 20 else high - from - 8)
		detail.Visible, detail.Position, detail.Size = words, UDim2.fromOffset(240 - 168 * k, from + 20), UDim2.fromOffset(336 * k, 16)
		goalSize(if phone then 18 else 20)
		detailSize(13)
	end
end

-- New words for the strip. A phone shows the second line only for a while after the first one has changed.
local function say(title: string, line: string)
	local plain = title:gsub("%s+%d+/%d+.*", "") -- a new count is no new goal
	if plain ~= news.title then
		news.title, news.till = plain, os.clock() + FRESH
	end
	goal.Text, detail.Text = title, line
	layStrip()
end

-- What head office is up to right now. It goes before tips, and takes turns with the offer of a bonus.
local function surpriseText(turn: number): string?
	local now, bonus = State.list("Surprise"), State.list("Bonus")
	if now and now.step == "on" and RunText.Surprises[now.id] then
		return RunText.Surprises[now.id].line
	elseif bonus and turn % 2 == 0 then
		return if bonus.have >= bonus.need then "Extra loot is enough. Bring it home." else string.format(RunText.Surprises.Bonus.line, RunText.money(bonus.have), RunText.money(bonus.need))
	end
	return nil
end

-- How to leave, for whatever is in their hands. The mint button on the control desk is the only way.
-- The reader of the treasure map stands where the cross is.
local function onCross(): boolean
	local cross, root = Players.LocalPlayer:GetAttribute("Cross"), Players.LocalPlayer.Character and Players.LocalPlayer.Character.PrimaryPart
	return typeof(cross) == "Vector3" and root ~= nil and ((root.Position - cross) * Vector3.new(1, 0, 1)).Magnitude < 9
end

local function leaving(): string
	local input = UserInputService.PreferredInput
	return if input == Enum.PreferredInput.Touch then "Tap the green button when all are ready" elseif input == Enum.PreferredInput.Gamepad then `Press {Keys.name("PadUse")} at the green button when ready` else `Press {Keys.name("KeyUse")} at the green button when ready`
end

-- What to do for the task right now.
local function taskText(row: Objectives.Row, now: any): string
	if now.last then
		return row.last or row.line
	elseif now.mood == "Scared" then
		return "Too scared to work. Lure it away."
	elseif now.mood == "Alone" then
		return "It only works while you are close."
	end
	return if row.hint and Players.LocalPlayer:GetAttribute("TaskBag") then row.hint else row.line
end

-- What somebody brings home. Once it is dug up, the treasure map is a chest.
local function prize(kind: string): string
	return if kind == "TreasureMap" and State.get("Job") == "returning" then "Treasure chest" else RunText.name(kind)
end

local function goalText(phase: string, sheet: any): (string, string)
	if phase == "Contract" and sheet then
		local lock = State.list("Lock")
		if lock then
			return `{RunText.LockGoals[lock.kind]}  {lock.have}/{lock.need}`, RunText.Locks[lock.kind]
		end
		local free = if sheet.extra and (sheet.extra.free or sheet.extra.lasting) and not State.get("Soon") then sheet.extra else nil
		if free then -- nothing has to be done here
			return free.goal or "", if free.tips then free.tips[1 + math.floor(workspace:GetServerTimeNow() / 8) % #free.tips] else ""
		elseif State.get("Job") == "returning" then
			local me = State.me()
			local target, where = prize(sheet.spec.target):upper(), State.get("Target")
			local news = surpriseText(math.floor(workspace:GetServerTimeNow() / 8))
			local rolls = Tricks.List[sheet.spec.target] and Tricks.List[sheet.spec.target].trick == "Ball" -- nobody can carry it
			local follows = Tricks.List[sheet.spec.target] and Tricks.List[sheet.spec.target].trick == "Follow"
			local map = workspace:FindFirstChild("ContractMap")
			local body = map and map:FindFirstChild(sheet.spec.target)
			if where == "Floor" and body and body:GetAttribute("Hatched") then
				return "BRING THE CHICK HOME", if not body:GetAttribute("Led") then "It is waiting. Walk up to it." elseif news then news else "It follows you. It is worth more than the egg."
			elseif where == "Floor" and body and body:GetAttribute("Led") then -- it walks along by itself
				return `BRING THE {target} HOME`, if news then news else "It follows you. Do not run, and pick nothing up."
			elseif where == "Floor" and follows then
				return `BRING THE {target} HOME`, if news then news else "Whistle, and it follows you. Mind the corners."
			elseif where == "Floor" and sheet.spec.target == "Turtle" then
				return "THE TURTLE WALKS HOME", if news then news elseif body and body:GetAttribute("Mode") == "Hide" then "Head in. It needs a moment of peace." else "Keep noise and monsters away from it."
			elseif where == "Floor" and sheet.spec.target == "RobotDog" then
				return "BRING THE ROBOT DOG HOME", if body and body:GetAttribute("Mode") == "Tired" then "The key has run down. Wind it up." elseif news then news else "It follows you. Look at a thing and press POINT."
			elseif where == "Floor" and rolls then
				return `KICK THE {target} HOME`, if news then news else "All the way into the capsule. Kicks are loud."
			elseif where == "Floor" then
				return `PICK UP THE {target}`, `It is on the floor. No {prize(sheet.spec.target):lower()}, no pay.`
			elseif where == "Carried" then
				return `{target} TO THE CAPSULE`, if news then news elseif Players.LocalPlayer:GetAttribute("Carrying") == sheet.spec.target then (if sheet.spec.target == "Balloon" then "Jump high, fall slowly. One hit pops it." else "It is heavy, and everything can hear it.") else "Cover whoever carries it."
			elseif State.get("Soon") then
				return "DOORS CLOSING", if me and me.aboard then "You are aboard" else "Run to the capsule!"
			end
			return "BACK TO THE CAPSULE", if news then news elseif me and me.aboard then leaving() else "Grab more loot, or go inside"
		end
		if Players.LocalPlayer:GetAttribute("Carrying") == "TreasureMap" then -- not caught yet, but in somebody's hands
			return "FIND THE CROSS", if onCross() then "You stand on it. Fold it and dig." elseif Players.LocalPlayer:GetAttribute("MapOpen") then "Let a colleague lead you, or stand still." else "Open it to read it. Fold it to run."
		end
		local row, task = Objectives.row(sheet.task), State.list("Task")
		if task and task.stage == "Carry" and Tricks.List[sheet.spec.target] and Tricks.List[sheet.spec.target].trick == "Follow" then
			return `BRING THE {RunText.name(sheet.spec.target):upper()} HOME`, "The marker shows where. Whistle, and lead it."
		elseif task and task.stage == "Carry" and Tricks.List[sheet.spec.target] and Tricks.List[sheet.spec.target].trick == "Ball" then
			return `KICK THE {RunText.name(sheet.spec.target):upper()} HOME`, "The marker shows where. Walk into it."
		elseif task and task.stage == "Carry" then
			return `PICK UP THE {RunText.name(sheet.spec.target):upper()}`, "The marker shows where. Use both arms."
		end
		local turn = math.floor(workspace:GetServerTimeNow() / 8) -- today's problems and ordinary tips take turns
		local news = surpriseText(turn)
		local giant = sheet.monster ~= nil and sheet.monster.form == "Outside"
		local about = RunText.TargetTips[sheet.spec.target] or RunText.TargetTips.Chicken
		local danger = RunText.MonsterTips[if sheet.monster then sheet.monster.id else "Dinosaur"]
		local count = math.floor(turn / 2)
		local where = RunText.PlaceTips[sheet.spec.location] or about
		local tip = if count % 3 == 0 then where[1 + count // 3 % #where] elseif count % 3 == 1 then about[1 + count // 3 % #about] else danger[1 + count // 3 % #danger]
		local nerves = sheet.monster and Nerve.List[sheet.monster.id]
		if sheet.depthOn and nerves and not giant and count % 4 == 3 then
			tip = `Hunter: try {nerves.weak}. It laughs at {nerves.laughs}.`
		end
		local twist = if turn % 2 == 0 or not sheet.big then RunText.Twists[sheet.twists[1 + math.floor(turn / 2) % math.max(1, #sheet.twists)]] else nil
		local extra = sheet.extra
		if extra and extra.tips then
			return extra.goal or "", if news then news else extra.tips[1 + turn % #extra.tips]
		end
		local title = Objectives.title(sheet.task, RunText.name(sheet.spec.target):upper())
		if task and (turn % 2 == 0 or task.mood == "Scared" or Players.LocalPlayer:GetAttribute("TaskBag")) then -- the task comes first, everything else in between
			return `{title}  {task.have}/{task.need}{row.unit or ""}`, taskText(row, task)
		elseif task then
			title ..= `  {task.have}/{task.need}{row.unit or ""}`
			twist = if turn % 4 == 1 then RunText.Twists[sheet.twists[1 + turn // 4 % math.max(1, #sheet.twists)]] else nil
			tip = if count % 2 == 0 then where[1 + count // 2 % #where] else danger[1 + count // 2 % #danger] -- how to catch it does not help here
		end
		if not Settings.of(Players.LocalPlayer, "Hints") or Layer.hidden("Tips") then
			tip = "" -- warnings and problems stay
		end
		return title,
			if news then news elseif twist then `{twist.name}: {if giant and twist.giant then twist.giant else twist.short}` elseif sheet.big then tip else "At the far end. Grab loot too."
	elseif phase == "Travel" and sheet then
		return RunText.Phases.Travel, if State.get("EndsAt") then `Depth {State.get("Depth")} · {RunText.name(sheet.spec.location)}` else "Waiting for the rest of the crew"
	elseif phase == "Vote" then
		return RunText.Phases.Vote, "All of this is yours already, either way."
	elseif phase == "Write" then
		local me, writing = Players.LocalPlayer.UserId, State.list("Writing")
		if not writing or not writing.open then
			return RunText.Phases.Write, "Waiting for the rest of the crew"
		end
		local waiting = {}
		for _, mate in State.list("Crew") or {} do
			if mate.here and mate.id ~= me and not mate.wrote then
				table.insert(waiting, mate.name)
			end
		end
		return RunText.Phases.Write, if table.find(writing.sent, me) and #waiting > 0 then `Waiting for {table.concat(waiting, ", ")}` else `Depth {State.get("Depth")} · You get what you ask for`
	elseif phase == "Excuse" then
		return RunText.Phases.Excuse, Excuse.status(State.list("Excuse"), State.list("Crew") or {}, Players.LocalPlayer.UserId)
	elseif phase == "Reveal" then
		return RunText.Phases.Reveal, "No returns, no refunds"
	end
	return RunText.Phases[phase] or "", ""
end

-- Left: everybody's face on a lanyard, with what they are doing or voting. The lamp says it by colour and sign.
local crewList: Frame
type Row = { base: Frame, face: ImageLabel, ring: Frame, name: Sticker.Words, pill: Frame, state: TextLabel, lamp: Hardware.Lamp, shown: string?, id: number?, strap: Frame, till: number }
local rows: { Row } = {}
local HEAD, STRAPS = 36, { Sticker.TEAL, Sticker.ORANGE, Sticker.RED, Sticker.SKY }
local function buildCrew()
	crewList = group("Crew", 158, 188, Vector2.new(0, 0), "Crew")
	for i = 1, RunConfig.MaxCrew do
		local base = make("Frame", { Name = "Mate", Position = UDim2.fromOffset(0, (i - 1) * 49), Size = UDim2.fromOffset(158, 44), BackgroundTransparency = 1 }, crewList)
		local strap = box(base, 0, 0, 220, 7, STRAPS[i])
		strap.Name, strap.AnchorPoint, strap.Position, strap.Rotation, strap.ZIndex = "Strap", Vector2.new(0.5, 0.5), UDim2.fromOffset(-59, -65), 52, 1
		make("UIStroke", { Color = Sticker.NAVY, Thickness = 2 }, strap)
		local ring = Sticker.plate(base, 5, 6, HEAD, HEAD, Sticker.MINT, HEAD, 2.5, 2.5)
		local well = box(ring, 3, 3, HEAD - 6, HEAD - 6, Color3.fromHex("E8EEF7"), HEAD)
		local face = make("ImageLabel", { Name = "Face", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 2 }, well)
		round_(face, HEAD)
		local name = Sticker.words(base, "", 49, 2, 120, 21, 17, Kit.WHITE, nil, 2.5, 2)
		local pill = Sticker.plate(base, 50, 25, 60, 14, Sticker.MINT, 7, 2, 2)
		local state = text(pill, "", 0, 0, 0, 0, 12, Sticker.NAVY, CENTER, Kit.COMIC)
		state.Size, state.TextTruncate = UDim2.fromScale(1, 1), Enum.TextTruncate.None
		rows[i] = { base = base, face = face, ring = ring, name = name, pill = pill, state = state, lamp = Hardware.lamp(base, UDim2.fromOffset(HEAD + 3, 8), 16, 6), strap = strap, till = 0 }
	end
end

local GREY = Sticker.GREY
local PAINT: { [Color3]: Color3 } = { [Kit.MINT] = Sticker.MINT, [Kit.YELLOW] = Sticker.SUN, [Kit.RED] = Sticker.RED }
local function crewState(mate: any, phase: string): (string, Color3, string?)
	local after = if phase == "Ended" then State.list("After") else nil
	if after and mate.here then -- the run is over, and everybody sees who goes on
		local choice = after.picks[tostring(mate.id)]
		return if choice == "Again" then (if State.get("Mode") == "Story" then "GOES ON" elseif (State.get("Mode") == "Quick" or State.get("Mode") == "Monster") then "ANOTHER SHIFT" else "ANOTHER RUN") elseif choice == "Lobby" then "TO THE LOBBY" else "THINKING", if choice == "Again" then Kit.MINT elseif choice == "Lobby" then GREY else Kit.YELLOW, if choice == "Again" then "Tick" elseif choice == "Lobby" then "House" else nil
	elseif not mate.here then
		return "AWAY", GREY, nil
	elseif phase == "Contract" and (State.list("MonsterShift") or {}).owner == mate.id then
		return "MONSTER", Kit.RED, "Bang"
	elseif mate.down and mate.saved then
		return "SAVED", Kit.MINT, "Tick"
	elseif mate.down then
		return "DOWN", Kit.RED, "Bang"
	elseif phase == "Vote" then
		if mate.vote == nil then
			return "THINKING", Kit.YELLOW, nil
		end
		return if mate.vote == "Deeper" then "DEEPER" else "END RUN", if mate.vote == "Deeper" then Kit.RED else Kit.MINT, if mate.vote == "Deeper" then "Down" else "House"
	elseif phase == "Write" then
		return if mate.wrote then "DONE" else "WRITING", if mate.wrote then Kit.MINT else Kit.YELLOW, if mate.wrote then "Tick" else nil
	end
	return if mate.aboard then "ABOARD" else "OUTSIDE", if mate.aboard then Kit.MINT else Kit.YELLOW, if mate.aboard then "Tick" else "Go"
end

-- A phone shows the faces only, and the words for a few seconds after something has changed.
local function showNames(phase: string)
	local phone = small()
	for i, row in rows do
		local words = not phone or phase ~= "Contract" or os.clock() < row.till
		row.name.base.Visible, ((row.pill.Parent :: Instance) :: Frame).Visible, row.strap.Visible = words, words, not phone and not Layer.touched("Crew") -- it hangs from the corner
		row.base.Position = UDim2.fromOffset(0, (i - 1) * (if phone then 43 else 47))
	end
end

local function drawCrew(phase: string)
	local crew = State.list("Crew") or {}
	crewList.Visible = #crew > 1 and (phase ~= "Ended" or State.list("After") ~= nil) and phase ~= "Reveal" and phase ~= "Ballot" and phase ~= "Pick" and phase ~= "Break" and not HudController.ShelfOpen and not Layer.hidden("Crew")
	for i, row in rows do
		local mate = crew[i]
		row.base.Visible = mate ~= nil
		if mate then
			local word, color, sign = crewState(mate, phase)
			local key = `{mate.name} {word}`
			if key ~= row.shown then
				row.shown, row.till = key, os.clock() + 4
				row.name.set(mate.name)
				row.name.size(math.clamp(17 * 11 / math.max(11, #mate.name), 11, 17)) -- long names get smaller
				row.state.Text = word
				;(row.pill.Parent :: Frame).Size = UDim2.fromOffset(#word * 7.2 + 14, 14)
			end
			if mate.id ~= row.id then
				row.id, row.face.Image = mate.id, if mate.id > 0 then `rbxthumb://type=AvatarHeadShot&id={mate.id}&w=100&h=100` else ""
			end
			local paint = PAINT[color] or color
			row.ring.BackgroundColor3, row.pill.BackgroundColor3 = paint, paint
			row.state.TextColor3 = if color == Kit.RED then Kit.WHITE else Sticker.NAVY
			row.lamp.set(color, sign)
		end
	end
	showNames(phase)
end

-- Bottom: four plain pockets in the middle, items to their left and abilities to their right, on every device. Nothing around them.
-- The crew leaves with the lever in the capsule. Using the pocket in use once more empties your hands.
type Slot = { bay: Hardware.Bay }
local WIDE, BAY, STEP, TOP = 480, 48, 53, 46 -- of the whole group, one pocket, pocket to pocket, and where they start
local BOTH = 236 -- the plate for something in both arms
local MOST = RunConfig.HandSlots + 1 -- with the extra pocket from the shop
local function pockets(): number
	return RunConfig.HandSlots + (Players.LocalPlayer:GetAttribute("PerkHands") or 0)
end
type Gear = { base: Frame, face: Frame, shown: string? }
local gear: { Gear } -- the two items and the ability, beside the loot
local hands: Frame, slots: { Slot }, held: TextLabel, both: Frame, bothName: TextLabel, dropButton: TextButton, bothNote: TextLabel, spreadButton: TextButton, dropTouch: Hardware.Push, pointTouch: Hardware.Push, pointKey: TextButton

local function using(): number
	return Players.LocalPlayer:GetAttribute("Slot") or 0
end

-- 0 is none.
local function pick(slot: number)
	local me = Players.LocalPlayer
	if not me:GetAttribute("Carrying") then
		me:SetAttribute("Slot", slot) -- at once, the server follows
		State.ask("Slot", slot)
	end
end

local function toggle(slot: number)
	pick(if using() == slot then 0 else slot)
end

local function drop()
	State.ask("Drop", using())
end

local function spread()
	State.ask("Spread")
end

-- Somebody listens to them: a new colleague or a robot dog. It goes to whatever they look at.
local function point()
	State.ask("Point")
end

local function buildBay(i: number): Slot
	local bay = Hardware.bay(hands, `Slot{i}`, BAY, function()
		toggle(i)
	end, nil, true)
	local number = text(bay.base, "", BAY - 25, 1, 21, 15, 13, Kit.WHITE, RIGHT, Kit.COMIC)
	number.Name, number.ZIndex, number.TextTransparency = "Number", 8, 0.15
	make("UIStroke", { Color = Sticker.NAVY, Thickness = 2 }, number)
	Keys.follow(function()
		number.Text = Keys.name(`KeySlot{i}`)
		number.TextSize = if #number.Text > 2 then 9 else 13
	end)
	local function touch() -- a thumb needs no key
		number.Visible = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(touch)
	touch()
	return { bay = bay }
end

-- What was chosen in the inventory. It has bays of its own, so it never costs room for loot.
local GEAR, GAP = 46, 16 -- one of them, and how far they stay from the pockets
local function gearName(i: number): string -- as the server calls the slot
	return if i > Shop.Fits.Items then `Skill{i - Shop.Fits.Items}` else `Item{i}`
end
-- The slot itself, for GearController, which puts keys, uses and the waiting time on it.
function HudController.Gear(name: string): Frame?
	for i, one in gear or {} do
		if gearName(i) == name then
			return one.base
		end
	end
	return nil
end
-- A square pane for an item, a round one for an ability. Empty ones are not there at all.
local function buildGear(i: number): Gear
	local skill = i > Shop.Fits.Items
	local base = make("Frame", { Name = gearName(i), Position = UDim2.fromOffset(0, TOP + 1), Size = UDim2.fromOffset(GEAR, GEAR), BackgroundTransparency = 1 }, hands)
	local face = make("Frame", { Name = "Face", Size = UDim2.fromScale(1, 1) }, base)
	round_(face, if skill then GEAR / 2 else 11)
	Hardware.glass(face).Color = if skill then Sticker.LILAC:Lerp(Kit.WHITE, 0.45) else Sticker.EDGE
	return { base = base, face = face, shown = nil }
end

local function drawGear()
	local me, half = Players.LocalPlayer, if both.Visible then BOTH / 2 else STEP * pockets() / 2
	local items, place = 0, { 0, 0 }
	for i = 1, Shop.Fits.Items do
		items += if me:GetAttribute(gearName(i)) then 1 else 0
	end
	for i, one in gear do
		local id, side = me:GetAttribute(gearName(i)), if i > Shop.Fits.Items then 2 else 1
		one.base.Visible = id ~= nil
		local at = place[side]
		place[side] += if id then 1 else 0
		one.base.Position = UDim2.fromOffset(WIDE / 2 + (if side == 1 then -half - GAP + 6 - (items - at) * (GEAR + 6) else half + GAP + at * (GEAR + 6)), TOP + 1)
		local used = id ~= nil and me:GetAttribute(GearRules.leftName(gearName(i))) == 0
		local key = if id then `{id}{used}` else nil
		if key ~= one.shown then
			one.shown = key
			for _, old in one.face:GetChildren() do
				if old:IsA("GuiObject") then
					old:Destroy()
				end
			end
			local item = Shop.get(id)
			if item then
				local picture = Icons.goods(one.face, item, UDim2.fromScale(0.5, 0.5), GEAR - 6)
				for _, part in picture:GetDescendants() do
					if used and part:IsA("ImageLabel") then
						part.ImageTransparency = 0.65
					end
				end
				if used then
					Hardware.picture(one.face, "Good", UDim2.fromScale(0.5, 0.5), 24, Kit.MINT)
				end
			end
		end
	end
end

-- Your breath: a thin bar right above the pockets, where the eyes are while running. It is only there while it is not full, pulses when little
-- is left, and shakes when somebody wants to run without any. What it sounds like is in BreathController.
local WIND = 164
local breathBar: Frame, breath: Frame, breathShoe: ImageLabel
local function buildBreath()
	breathBar = make("Frame", { Name = "Breath", Position = UDim2.fromOffset((WIDE - WIND) / 2 + 10, TOP - 16), Size = UDim2.fromOffset(WIND, 7), BackgroundTransparency = 1, ZIndex = 4, Visible = false }, hands)
	local well = Sticker.plate(breathBar, 0, 0, WIND, 7, Sticker.NAVY, 4, 0, 2)
	breath = box(well, 0, 0, WIND, 7, Sticker.MINT, 4)
	breathShoe = Sticker.art(breathBar, "Shoe", -32, -8, 38, 20.7, 5)
end

local function drawBreath()
	local me = Players.LocalPlayer
	local energy, spent = me:GetAttribute("Energy") or 1, me:GetAttribute("Spent") == true
	breathBar.Visible = State.get("Phase") == "Contract" and energy < 0.995
	if not breathBar.Visible then
		return
	end
	local now = os.clock()
	local puffed = now - (me:GetAttribute("Puffed") or -9)
	local shake = if puffed < 0.35 and not Ui.calm() then math.sin(puffed * 55) * 5 * (1 - puffed / 0.35) else 0
	breathBar.Position = UDim2.fromOffset((WIDE - WIND) / 2 + 10 + shake, TOP - 16)
	breath.Visible = energy > 0.01
	breath.Size = UDim2.fromOffset(math.floor(WIND * energy), 7)
	local pulse = if (spent or energy < Breath.Low) and not Ui.calm() then 0.5 + 0.5 * math.sin(now * (if spent then 8 else 11)) else 0
	breath.BackgroundColor3 = (if spent then Sticker.RED elseif energy < Breath.Low then Sticker.SUN else Sticker.MINT):Lerp(Kit.WHITE, pulse * 0.45)
	breathShoe.Rotation = if spent then -14 else 0
end

local function buildCarry()
	hands = group("Hands", WIDE, TOP + BAY + 12, Vector2.new(0.5, 1), "Pockets")
	held = text(hands, "", 0, 2, WIDE, 20, 15, Kit.WHITE, CENTER, Kit.PLAIN)
	held.RichText = true
	make("UIStroke", { Color = Sticker.NAVY, Thickness = 2.5 }, held)
	slots = {}
	for i = 1, MOST do
		slots[i] = buildBay(i)
	end
	buildBreath()
	gear = {}
	for i = 1, Shop.Fits.Items + #Shop.Fits.Skills do
		gear[i] = buildGear(i)
	end
	-- Both arms full: one plate over all pockets.
	both = plate(hands, (WIDE - BOTH) / 2, TOP - 1, BOTH, BAY + 2, Kit.YELLOW)
	;(both :: any).ZIndex = 4
	both.Name = "BothArms"
	bothName = text(both, "", 12, 5, 150, 22, 17, Kit.CHARCOAL)
	bothName.TextScaled = true
	make("UITextSizeConstraint", { MaxTextSize = 17 }, bothName)
	bothNote = text(both, "", 12, 27, 150, 16, 12, Kit.CHARCOAL, nil, Kit.BOLD)
	spreadButton = button(both, "OPEN", BOTH - 128, 6, 54, 36, Sticker.NAVY, Kit.WHITE, 14, spread)
	dropButton = button(both, "DROP", BOTH - 68, 6, 60, 36, Sticker.NAVY, Kit.WHITE, 14, drop)
	-- A phone has no key for it, so it gets a thumb button beside SPRINT.
	dropTouch = Hardware.round(gui, "Drop", "Drop", Thumbs.SIZE, drop)
	GaitController.Place(gui, dropTouch.base, "Drop")
	pointTouch = Hardware.round(gui, "Point", "Go", Thumbs.SIZE, point)
	GaitController.Place(gui, pointTouch.base, "Point")
	pointKey = button(gui, "POINT", 0, 0, 128, 44, Sticker.NAVY, Kit.WHITE, 16, point)
	local base = pointKey.Parent :: Frame
	base.AnchorPoint, base.Position, base.Visible = Vector2.new(1, 1), UDim2.new(1, -24, 1, -24), false
end

local function drawCarry(phase: string)
	local player, me = Players.LocalPlayer, State.me()
	local slotNow, burden = using(), player:GetAttribute("Carrying")
	local items: { [number]: any } = {}
	local any = false
	for _, item in State.items("Hand") do
		items[item.slot] = item
		any = true
	end
	local watching = player:GetAttribute("Watching") ~= nil -- < NAME > lies there then, see SpectateController
	GaitController.Cover(HudController.ShelfOpen or watching)
	hands.Visible = not HudController.ShelfOpen and not watching and (phase == "Contract" or (any and phase == "Vote"))
	local keys = UserInputService.PreferredInput
	Layer.home("Pockets", if phase == "Contract" then nil else UDim2.new(0.5, 0, 1, -4 - 163 * Ui.hud(gui))) -- above the desk of the vote
	both.Visible = burden ~= nil and phase == "Contract"
	local count = pockets()
	for i, slot in slots do
		local item = items[i]
		local on = i == slotNow and not both.Visible
		slot.bay.base.Visible = not both.Visible and i <= count
		slot.bay.base.Position = UDim2.fromOffset((WIDE - STEP * count) / 2 + (i - 1) * STEP + (STEP - BAY) / 2, TOP - (if on then 4 else 0))
		slot.bay.base.ZIndex = if on then 4 else 3
		slot.bay.mark(on)
		local tool = if not item and i == player:GetAttribute("KitSlot") then player:GetAttribute("Kit") else nil -- borrowed for the task
		slot.bay.set(if item then item.kind elseif tool then "Tool" .. tool else nil, if item then item.value else nil, if item then ToolController.Caption(item) elseif tool then "TASK" else nil, if item then item.m else nil)
	end
	drawGear()
	local now = items[slotNow]
	local loose = now ~= nil and phase == "Contract" and not (me and me.aboard)
	local key = if keys == Enum.PreferredInput.KeyboardAndMouse then `   {Keys.name("KeyDrop")} drops it, {Keys.name("KeySlot" .. math.max(1, slotNow))} puts it away` elseif keys == Enum.PreferredInput.Gamepad then `   {Keys.sign("PadDrop")} drops it` else "   Tap it to put it away"
	local kit, out = ToolController.Kit() -- borrowed from the rack. It is in the hand when no pocket is in use
	local tool = if out and kit then Tools.List[kit] else nil
	held.Visible = (now ~= nil or tool ~= nil) and not both.Visible and phase == "Contract" and not player:GetAttribute("Zoom")
	held.Text = if now then Mutations.rich(RunConfig.Loot[now.kind].name, now.kind, now.m) .. (if loose then key else "") elseif tool then tool.name .. ": " .. string.lower(tool.tip or "") .. (if keys == Enum.PreferredInput.KeyboardAndMouse then `   {Keys.name("KeyDrop")} puts it down` else "") else ""
	bothName.Text = if burden then prize(burden) else ""
	local brolly = burden == "Umbrella" -- the two things with a key of their own
	local chart = burden == "TreasureMap" and player:GetAttribute("Light") ~= nil or player:GetAttribute("MapOpen") ~= nil
	local opens = brolly or chart
	;(spreadButton.Parent :: Frame).Visible = opens -- its frame too, or a dark box stays over the words
	bothName.Size = UDim2.fromOffset(if opens then 94 else 154, 22) -- up to the first button
	bothNote.Size = UDim2.fromOffset(if opens then 94 else 154, 16)
	bothNote.Text = if chart then (if onCross() then "Fold it and dig." elseif player:GetAttribute("MapOpen") then "Fold it to run." else "Open it to read.") elseif brolly then "Arms full." else "Arms full. No sprinting."
	spreadButton.Text = (if player:GetAttribute("MapOpen") then "FOLD" elseif player:GetAttribute("Glide") then "SHUT" else "OPEN") .. (if keys == Enum.PreferredInput.KeyboardAndMouse then ` {Keys.name("KeyOther")}` elseif keys == Enum.PreferredInput.Gamepad then ` {Keys.sign("PadOther")}` else "")
	dropButton.Text = if keys == Enum.PreferredInput.KeyboardAndMouse then `DROP {Keys.name("KeyDrop")}` elseif keys == Enum.PreferredInput.Gamepad then `DROP {Keys.sign("PadDrop")}` else "DROP"
	local points = player:GetAttribute("CanPoint") ~= nil and phase == "Contract" and not watching and not HudController.ShelfOpen
	pointTouch.base.Visible = points and keys == Enum.PreferredInput.Touch
	;(pointKey.Parent :: Frame).Visible = points and keys ~= Enum.PreferredInput.Touch
	pointKey.Text = if keys == Enum.PreferredInput.Gamepad then `POINT {Keys.sign("PadMain")}` else `POINT {Keys.name("KeyThird")}`
	dropTouch.base.Visible = (loose or tool ~= nil) and not watching and not HudController.ShelfOpen and not both.Visible and not player:GetAttribute("Zoom") and keys == Enum.PreferredInput.Touch
end

-- Bottom: the control desk with END RUN and GO DEEPER. A lamp over each button for everyone who chose it.
type Choice = { face: TextButton, lip: Frame, tick: Frame, rail: Frame, lamps: { Hardware.Lamp }, color: Color3 }
local voteDock: Frame, keep: TextLabel, risk: TextLabel, bonus: TextLabel, harder: { TextLabel }, choices: { [string]: Choice }

local function buildChoice(desk: Frame, x: number, name: string, icon: string, color: Color3, ink: Color3): Choice
	local lamps = {}
	local rail = box(desk, x + 129, 63, 96, 21, Hardware.INK, 7) -- one lamp for everybody who is here, see drawVote
	rail.AnchorPoint, rail.ZIndex = Vector2.new(0.5, 0), 3
	for i = 1, RunConfig.MaxCrew do
		lamps[i] = Hardware.lamp(rail, UDim2.fromOffset(12 + (i - 1) * 24, 10.5), 15)
	end
	local collar = box(desk, x, 76, 258, 76, Hardware.STEEL_LIGHT, 38)
	make("UIStroke", { Color = Hardware.INK, Thickness = 2.5 }, collar)
	if name == "Deeper" then
		Hardware.hazard(collar)
	end
	local lip = box(collar, 11, 13, 236, 56, color:Lerp(Hardware.INK, 0.55), 28)
	make("UIStroke", { Color = Hardware.INK, Thickness = 2 }, lip)
	local face = make("TextButton", { Name = name, Position = UDim2.fromOffset(11, 8), Size = UDim2.fromOffset(236, 55), BackgroundColor3 = color, Text = "", AutoButtonColor = true }, collar)
	make("UICorner", { CornerRadius = UDim.new(0, 28) }, face)
	make("UIGradient", { Color = ColorSequence.new(Kit.WHITE, Color3.new(0.84, 0.84, 0.84)), Rotation = 90 }, face)
	Hardware.picture(face, icon, UDim2.new(0, 38, 0.5, 0), 44, ink)
	local words = Sticker.words(face, if name == "Return" then "END RUN" else "GO DEEPER", 64, 2, 150, 55, 27, Kit.WHITE, nil, 2.5, 0)
	words.base.ZIndex = 2
	local tick = Hardware.lamp(face, UDim2.new(1, -28, 0.5, 0), 30) -- your own choice
	tick.set(Kit.IVORY, "Tick")
	face.Activated:Connect(function()
		State.ask("Vote", name)
	end)
	return { face = face, lip = lip, tick = tick.base, rail = rail, lamps = lamps, color = color }
end

local function buildVote()
	voteDock = group("Vote", 570, 164, Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -8))
	local desk = Hardware.steel(voteDock, 0, 0, 570, 160)
	local function window(x: number, w: number, words: string): TextLabel
		local well = Hardware.window(desk, x, 7, w, 53)
		text(well, words, 0, 0, w - 6, 18, 15, Kit.IVORY, CENTER)
		local money = text(well, "", 2, 17, w - 10, 28, 27, Kit.YELLOW, CENTER)
		money.TextScaled = true
		limit(money, 27)
		return money
	end
	-- What is yours whatever happens, the money and the things aboard, and what the next one pays.
	keep, risk, bonus = window(20, 98, "YOUR PAY"), window(124, 98, "YOUR LOOT"), window(228, 98, "NEXT PAY")
	keep.TextColor3, risk.TextColor3 = Kit.MINT, Kit.MINT
	local tag = Hardware.tag(desk, 332, 6, 214, 55, 12, 3, 2)
	Hardware.string(tag, 12)
	harder = {}
	for i = 1, 3 do
		harder[i] = text(tag, "", 28, i * 17 - 16, 182, 19, 15, INK_RED, nil, Kit.BOLD)
		harder[i].ZIndex = 5
	end
	choices = {
		Return = buildChoice(desk, 18, "Return", "House", Sticker.MINT, Hardware.INK),
		Deeper = buildChoice(desk, 294, "Deeper", if Sticker.known("Arrow") then "Arrow" else "Down", Kit.RED, Kit.WHITE),
	}
end

local function votes(choice: any): number
	local n = 0
	for _, mate in State.list("Crew") or {} do
		n += if mate.vote == choice then 1 else 0
	end
	return n
end

-- What each of the crew takes home when the next contract fails.
local function safeMoney(): number
	return RunConfig.failed((State.get("Depth") or 1) + 1, State.get("Pot") or 0, #(State.list("Crew") or {}))
end

local function drawVote(phase: string)
	voteDock.Visible = phase == "Vote" and not HudController.ShelfOpen
	if phase ~= "Vote" then
		return
	end
	local depth = State.get("Depth")
	local after = RunConfig.depth(depth + 1)
	keep.Text, risk.Text = RunText.money(safeMoney()), RunText.money(State.get("Risk") or 0)
	bonus.Text = `x{math.round(after.reward * 100) / 100}`
	for i, line in harder do
		line.Text = after.harder[i] or ""
	end
	local mine, here = (State.me() or {}).vote, 0
	for _, mate in State.list("Crew") or {} do
		here += if mate.here then 1 else 0
	end
	for choice, item in choices do
		local count = votes(choice)
		item.tick.Visible = mine == choice
		item.face.Position = UDim2.fromOffset(11, if mine == choice then 12 else 8) -- your own choice stays pressed in
		item.face.BackgroundColor3 = item.color
		item.lip.BackgroundColor3 = item.face.BackgroundColor3:Lerp(Hardware.INK, 0.55)
		item.rail.Visible = here > 1 -- alone there is nobody to wait for
		item.rail.Size = UDim2.fromOffset(here * 24, 21)
		for i, lamp in item.lamps do
			lamp.base.Visible = i <= here
			lamp.set(if i <= count then item.color else Hardware.STEEL_DARK, "Person")
		end
	end
end

-- Middle: a pay slip from the machine, with how it ended stamped on it
local another: TextButton, again: TextLabel, toLobby: TextButton, chosen: { Hardware.Lamp }
local ending: Frame, stamp: Frame, stampLine: UIStroke, endTitle: TextLabel, endLine: TextLabel, endPay: { TextLabel }, endNext: TextLabel
local function buildEnding()
	ending = group("Ending", 580, 342, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5))
	Hardware.steel(ending, 0, 18, 580, 190, 12)
	local machine = Hardware.steel(ending, 26, 0, 528, 62)
	for side = 0, 1 do
		for i = 0, 2 do
			box(machine, 24 + side * 452 + i * 10, 20, 5, 26, Hardware.INK, 3)
		end
	end
	local rail = box(machine, 62, 34, 404, 20, Kit.IVORY:Lerp(Hardware.INK, 0.15), 10)
	make("UIStroke", { Color = Hardware.INK, Thickness = 2 }, rail)
	box(rail, 8, 8, 388, 12, Hardware.INK, 5)
	local slip = Hardware.paper(ending, 70, 50, 440, 220, 26, true)
	slip.ZIndex = 3
	stamp = make("Frame", { Name = "Stamp", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(100, 62), Size = UDim2.fromOffset(142, 78), Rotation = -9, BackgroundTransparency = 1, ZIndex = 6 }, slip)
	round_(stamp, 8)
	stampLine = make("UIStroke", { Thickness = 5 }, stamp)
	endTitle = text(stamp, "", 8, 6, 126, 66, 30, Kit.CHARCOAL, CENTER)
	endTitle.TextWrapped, endTitle.TextScaled = true, true
	limit(endTitle, 36)
	endPay = {}
	for i, words in { "Goods to sell in the lobby", "Share of cargo and pay", "BANKED" } do
		local y = if i == 3 then 82 else i * 30 - 14
		local row = box(slip, 184, y, 234, if i == 3 then 36 else 26, if i == 3 then Kit.YELLOW else Kit.IVORY, if i == 3 then 6 else nil)
		row.ZIndex = 4
		if i == 3 then
			make("UIStroke", { Color = Hardware.INK, Thickness = 2 }, row)
		else -- a dotted leader from the words to the money
			for dot = 0, 37 do
				box(row, dot * 6 + 4, 19, 2, 2, Kit.SLATE)
			end
		end
		for side, item in { text(row, words, if i == 3 then 10 else 0, 0, 0, if i == 3 then 36 else 26, if i == 3 then 24 else 14, Hardware.INK, nil, if i == 3 then Kit.COMIC else Kit.PLAIN), text(row, "", 0, 0, 0, if i == 3 then 36 else 26, if i == 3 then 27 else 19, Hardware.INK, RIGHT) } do
			item.AutomaticSize, item.TextTruncate, item.ZIndex = Enum.AutomaticSize.X, Enum.TextTruncate.None, 2
			item.BackgroundColor3, item.BackgroundTransparency = Kit.IVORY, if i == 3 then 1 else 0
			if side == 2 then
				item.AnchorPoint, item.Position = Vector2.new(1, 0), UDim2.new(1, if i == 3 then -10 else 0, 0, 0)
				endPay[i] = item
			end
		end
	end
	endLine = text(slip, "", 24, 128, 392, 40, 16, Kit.SLATE, nil, Kit.BOLD)
	endLine.TextWrapped, endLine.TextYAlignment, endLine.ZIndex = true, Enum.TextYAlignment.Top, 4
	endNext = text(slip, "", 24, 180, 300, 24, 15, Kit.SLATE, nil, Kit.BOLD)
	endNext.ZIndex = 4
	-- Nobody is sent home: another run with whoever wants to, or the lobby.
	toLobby = button(ending, RunText.After.Lobby, 26, 276, 176, 60, Sticker.NAVY, Kit.WHITE, 23, function()
		State.ask("After", "Lobby")
	end)
	another = button(ending, RunText.After.Again, 214, 276, 340, 60, Kit.MINT, Hardware.INK, 27, function()
		State.ask("After", "Again")
	end)
	chosen = {}
	for i = 1, RunConfig.MaxCrew do -- one lamp for everybody who goes on
		chosen[i] = Hardware.lamp(another, UDim2.new(1, -18 - (i - 1) * 22, 0.5, 0), 17)
	end
	again = text(another, RunText.After.Again, 18, 0, 200, 60, 27, Hardware.INK, CENTER) -- beside the lamps and never under them
	another.Text = ""
	for i, wide in { 3, 1, 2, 4, 1, 1, 3, 2, 1, 4, 2, 1, 3, 1, 2, 3 } do -- a bar code that says nothing
		box(slip, 332 + i * 5, 180, wide, 24, Hardware.INK).ZIndex = 4
	end
end

local GREEN = Color3.fromHex("17694A")
local MonsterView = require(script.Parent.Parent:WaitForChild("MonsterView"))
local function drawEnding(phase: string)
	local result = State.list("Ending")
	ending.Visible = phase == "Ended" and result ~= nil and not Players.LocalPlayer:GetAttribute("AwardsOpen") and not Players.LocalPlayer:GetAttribute("MonsterAward")
	if not ending.Visible then
		return
	end
	local words = RunText.Endings[result.kind]
	local pay = result.pay[tostring(Players.LocalPlayer.UserId)] or { own = 0, share = 0, total = 0 }
	local color = if result.kind == "Returned" or result.kind == "Closed" then GREEN else INK_RED
	local short = select(2, words[1]:gsub(" ", "")) == 1 -- two words get a line each and fill the stamp
	endTitle.Text, endTitle.TextColor3, stampLine.Color = if short then (words[1]:gsub(" ", "\n")) else words[1], color, color
	local review = if result.kind == "Returned" then State.list("Review") else nil -- only of a last contract that was won
	endLine.Text = if review then `{review.stars} of 5 stars from {string.lower(review.by)}: "{review.own}"` else words[2]
	local shift = State.list("MonsterShift")
	if shift and shift.winner then
		endTitle.Text, endTitle.TextScaled = "MONSTER OF\nTHE MONTH", true
		local winner = Players:GetPlayerByUserId(shift.winner)
		endLine.Text = RunText.Shift.Wins:format(if winner then winner.DisplayName else RunText.Shift.Away)
	end
	if result.chapter then
		local wear = Players.LocalPlayer:GetAttribute("NewToWear") -- only the first time
		endTitle.TextScaled, endLine.Text = true, if result.chapter.won and type(wear) == "string" then RunText.Story.Wear:format(wear) elseif result.chapter.won then RunText.Story.DoneText else RunText.Story.OpenText
		endTitle.Text, endTitle.TextColor3, stampLine.Color = if result.chapter.won then RunText.Story.Done else RunText.Story.Open, GREEN, GREEN
	end
	if State.get("Mode") == "Training" and result.kind == "Returned" then
		endTitle.Text, endTitle.TextScaled, endLine.Text = "FIRST DAY\nDONE", true, if pay.total > 0 then "You got what you asked for. Real contracts pay more." else "You got what you asked for. Your first day is paid only once."
	end
	endPay[1].Text, endPay[2].Text, endPay[3].Text = RunText.money(pay.own), RunText.money(pay.share), RunText.money(pay.total)
	local choice = State.list("After")
	local mine = choice and choice.picks[tostring(Players.LocalPlayer.UserId)]
	local left = if choice then math.max(0, math.ceil(choice.endsAt - workspace:GetServerTimeNow())) else 0
	endNext.Text = if mine == "Lobby" then RunText.After.Flying elseif not choice then RunText.After.Next elseif mine and choice.here > 1 then RunText.After.Wait:format(left) elseif mine then RunText.After.Next else RunText.After.Ask:format(left)
	local open = choice ~= nil and mine ~= "Lobby"
	;(toLobby.Parent :: Frame).Visible, (another.Parent :: Frame).Visible = open, open
	local lamps = if choice and choice.here > 1 then choice.here * 22 + 10 else 0
	again.TextSize = if lamps > 0 and (result.chapter or State.get("Mode") == "Quick" or State.get("Mode") == "Monster") then 22 else 27
	local goesOn = if result.chapter then (if result.chapter.more then RunText.Story.Next elseif result.chapter.won then RunText.Story.Replay else RunText.Story.Retry) else nil
	again.Text = if goesOn then goesOn elseif State.get("Mode") == "Training" then "ONCE MORE" elseif (State.get("Mode") == "Quick" or State.get("Mode") == "Monster") then "ANOTHER SHIFT" else RunText.After.Again
	again.Size = UDim2.new(1, -36 - lamps, 1, 0)
	local going = 0
	for _, one in if choice then choice.picks else {} do
		going += if one == "Again" then 1 else 0
	end
	for i, lamp in chosen do
		lamp.base.Visible = choice ~= nil and choice.here > 1 and i <= choice.here
		lamp.set(if i <= going then Kit.YELLOW else Hardware.STEEL_DARK, "Person")
	end
end

-- Under the clock hang the compass, the trouble level, the plate of the closing doors and the toast. Each one moves down by what is above it.
local function below(): number
	local top, least = Layer.under()
	CompassController.Step(top)
	top += CompassController.Takes()
	top += JobController.Hang(top + 2)
	return math.max(top + 3, least)
end

-- Under the strip: one short message at a time
local toast: Frame, toastSign: Frame?, toastTitle: TextLabel, toastLine: TextLabel, toastSize: UIScale
local toastTurn = 0
local function buildToast()
	toast = group("Toast", 420, 58, Vector2.new(0.5, 0), "Messages")
	toast:AddTag("HudBoard")
	local memo = Hardware.paper(toast, 0, 0, 420, 54, 24)
	toastSize = make("UIScale", {}, memo)
	local tape = box(memo, 178, -8, 64, 15, Kit.YELLOW)
	tape.Rotation, tape.ZIndex = -2, 6
	make("UIStroke", { Color = Hardware.INK, Thickness = 1.5 }, tape)
	toastTitle = text(memo, "", 62, 6, 350, 26, 21, Sticker.NAVY, nil, Kit.COMIC)
	toastLine = text(memo, "", 62, 30, 350, 20, 14, Color3.fromHex("3A3F66"), nil, Kit.PLAIN)
	toastLine.TextScaled = true -- long ones get smaller and are never cut off
	make("UITextSizeConstraint", { MaxTextSize = toastLine.TextSize, MinTextSize = 10 }, toastLine)
	toastTitle.ZIndex, toastLine.ZIndex = 4, 4
end

-- Below everything that hangs under the clock, unless the player has given messages a place of their own.
local function toastHome(): UDim2
	return Layer.spot("Messages") or UDim2.new(Layer.across(toast), UDim.new(0, below() + ClosingController.Takes()))
end

-- One red pulse when something hurts. It fades within half a second and never repeats on its own.
local hurt: Frame
local function buildHurt()
	hurt = make("Frame", { Name = "Hurt", Position = UDim2.fromOffset(0, -120), Size = UDim2.new(1, 0, 1, 240), BackgroundColor3 = Kit.RED, BackgroundTransparency = 1, ZIndex = 0 }, gui)
end

-- What a task is about when the doors open, and what happens once it is done.
local function taskNews(reason: string, id: any): { string }?
	local row = Objectives.List[id]
	local sheet = State.list("Sheet")
	if not row or not sheet then
		return nil
	elseif reason == "TaskDone" then
		local trick = Tricks.List[sheet.spec.target]
		local kicked = trick ~= nil and trick.trick == "Ball" -- nobody can carry that one
		local follows = trick ~= nil and trick.trick == "Follow"
		return { row.title, if kicked then (row.body:gsub("Carry it[^.]*%.", "Kick it to the capsule.")) elseif follows then (row.body:gsub("Carry it[^.]*%.", "Whistle, and it follows you.")) else row.body, "good" }
	end
	return { Objectives.title(id, RunText.name(sheet.spec.target):upper()), row.line, "info" }
end

local function notify(reason: string, value: any)
	if
		reason == "Bite"
		or reason == "Charge"
		or reason == "Rubble"
		or reason == "Shelf"
		or reason == "Stomp"
		or reason == "Stamped"
		or reason == "Club"
		or reason == "Bitten"
		or reason == "Beam"
		or reason == "Burn"
		or reason == "Lava"
		or reason == "Meteor"
		or reason == "Moved"
		or reason == "Dragged"
	then
		hurt.BackgroundTransparency = 0.55
		TweenService:Create(hurt, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
	end
	local news = if reason == "Surprise" then RunText.Surprises[value] else nil
	local words = if reason == "Note" and type(value) == "table" then { value.title, value.line, value.sign or "info" } elseif news then { news.title, news.warn, if value == "Bonus" then "info" else "warn" } elseif reason == "TaskDone" or reason == "TaskStart" then taskNews(reason, value) else RunText.Notices[reason]
	if not words or State.get("Phase") == "Ended" then -- the pay slip says it all
		return
	end
	toastTurn += 1
	local turn = toastTurn
	toastTitle.Text, toastLine.Text = words[1], if words[2]:find("%%") and not news and reason ~= "Note" then words[2]:format(value) else words[2]
	if toastSign then
		toastSign:Destroy()
	end
	toastSize.Scale = if small() then 0.76 else 1 -- a small screen needs its middle
	toast.Size = UDim2.fromOffset(420 * toastSize.Scale, 58 * toastSize.Scale)
	toastSign = Hardware.sign(toast:FindFirstChild("Paper") :: Frame, UDim2.fromOffset(34, 27), 40, words[3])
	toast.Visible = false
	local at = toastHome()
	Ui.show(toast, at, true, Vector2.new(0, -14))
	task.spawn(function()
		local ends = os.clock() + 3.2
		while toastTurn == turn and os.clock() < ends do
			task.wait(0.1)
			local now = toastHome()
			if toastTurn == turn and (now.X ~= at.X or now.Y.Scale ~= at.Y.Scale or math.abs(now.Y.Offset - at.Y.Offset) > 1) then -- the strip above it has only just appeared
				at = now
				TweenService:Create(toast, TweenInfo.new(0.15), { Position = at }):Play()
			end
		end
		if toastTurn == turn then
			toast.Visible = false
		end
	end)
end

local focused: GuiObject?
local function focus(phase: string)
	local want: GuiObject? = nil
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and not HudController.ShelfOpen then
		want = if phase == "Vote" then choices.Return.face elseif phase == "Ended" and ending.Visible and (another.Parent :: Frame).Visible then another else nil
	end
	if want ~= focused then
		if want or GuiService.SelectedObject == focused then
			GuiService.SelectedObject = want
		end
		focused = want
	end
end

local function draw()
	local phase = State.get("Phase")
	if not phase then
		return
	end
	if phase == "Ended" then
		toast.Visible = false
	end
	local shift = State.list("MonsterShift")
	if shift then
		gui.Enabled = not (phase == "Contract" and shift.owner == Players.LocalPlayer.UserId)
			and not Players.LocalPlayer:GetAttribute("InCinematic")
	end
	strip.Visible = phase ~= "Pick" and phase ~= "Break" and phase ~= "Ended" and phase ~= "Reveal" and phase ~= "Ballot" -- the printed contract needs the room
	say(goalText(phase, State.list("Sheet")))
	drawCrew(phase)
	drawCarry(phase)
	drawVote(phase)
	drawEnding(phase)
	focus(phase)
end
HudController.Draw = draw

-- Every key can be changed in the settings, see Keys. G or down on the D-pad drops. 1 to 4 choose a slot, the same number again empties the hands. The shoulder buttons go through
-- the slots and empty hands. Touch uses the slots and buttons on screen.
local function bindHands()
	local context = Instance.new("InputContext")
	context.Name = "RunInput"
	local function bind(name: string, keys: { any }, act: () -> ())
		local action = Instance.new("InputAction")
		action.Name, action.Type = name, Enum.InputActionType.Bool
		for _, key in keys do
			Keys.attach(action, key)
		end
		action.Pressed:Connect(function()
			if not Players.LocalPlayer:GetAttribute("SettingsOpen") then -- the D-pad moves through the settings then
				act()
			end
		end)
		action.Parent = context
	end
	local function turn(by: number)
		pick((using() + by) % (pockets() + 1))
	end
	bind("Drop", { "KeyDrop", "PadDrop" }, function()
		if State.get("Phase") == "Contract" and not HudController.ShelfOpen and (Players.LocalPlayer:GetAttribute("Holding") or Players.LocalPlayer:GetAttribute("Carrying") or Players.LocalPlayer:GetAttribute("TaskBag")) then
			drop()
		end
	end)
	bind("Spread", { "KeyOther", "PadOther" }, function()
		if State.get("Phase") == "Contract" and not HudController.ShelfOpen and (Players.LocalPlayer:GetAttribute("Carrying") == "Umbrella" or Players.LocalPlayer:GetAttribute("Carrying") == "TreasureMap") then
			spread()
		end
	end)
	bind("Point", { "KeyThird", "PadMain" }, function()
		if State.get("Phase") == "Contract" and not HudController.ShelfOpen and Players.LocalPlayer:GetAttribute("CanPoint") and not (UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and (Players.LocalPlayer:GetAttribute("Snowball") or Players.LocalPlayer:GetAttribute("Call"))) then -- the same button says Mm-hm
			point()
		end
	end)
	for i = 1, 5 do
		bind(`Slot{i}`, { `KeySlot{i}` }, function()
			if i <= pockets() then
				toggle(i)
			end
		end)
	end
	bind("Torch", { "KeyTorch", "PadTorch" }, function()
		MoodController.Torch()
	end)
	bind("Before", { "PadBefore" }, function()
		turn(-1)
	end)
	bind("After", { "PadAfter" }, function()
		turn(1)
	end)
	context.Parent = gui
end

function HudController.Start()
	gui = Kit.gui("RunHud", 5)
	ToolController.Attach(gui)
	DepthReport.Attach(gui)
	JobController.Attach(gui)
	ClosingController.Attach(gui)
	CompassController.Attach(gui)
	buildHurt()
	buildStrip()
	buildCrew()
	buildCarry()
	buildVote()
	Ballot.start()
	if game:GetService("RunService"):IsStudio() then MonsterView.start() end
	buildEnding()
	buildToast()
	bindHands()
	Sticker.Start()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false) -- it listens to the same keys
	State.on({ "MonsterShift", "Phase", "EndsAt", "Job", "Target", "Soon", "Crew", "Items", "Risk", "Pot", "Depth", "Sheet", "Writing", "Excuse", "Ending", "After", "Surprise", "Bonus", "Lock", "Task" }, draw)
	Players.LocalPlayer:GetAttributeChangedSignal("AwardsOpen"):Connect(draw)
	Players.LocalPlayer:GetAttributeChangedSignal("MonsterAward"):Connect(draw)
	Players.LocalPlayer:GetAttributeChangedSignal("NewToWear"):Connect(draw)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(draw)
	for _, name in { "Carrying", "Slot", "Holding", "TaskBag", "PerkHands", "Watching", "Kit", "KitSlot", "Glide", "Zoom", "MapOpen", "CanPoint", "Light", "Item1", "Item2", "ItemLeft1", "ItemLeft2", "Skill1", "Skill2" } do
		Players.LocalPlayer:GetAttributeChangedSignal(name):Connect(draw)
	end
	Keys.follow(draw)
	Layer.follow(draw)
	State.Notice.OnClientEvent:Connect(notify)
	task.spawn(function() -- the first doors wait for this
		local me = Players.LocalPlayer
		while not me:GetAttribute("Loaded") do
			me:GetAttributeChangedSignal("Loaded"):Wait()
		end
		State.ask("Loaded")
	end)
	while true do
		if State.get("Phase") == "Contract" then -- the tips take turns
			say(goalText("Contract", State.list("Sheet")))
			showNames("Contract")
		end
		if State.get("Phase") == "Ended" and ending.Visible then
			drawEnding("Ended") -- the seconds to choose
		end
		local left = State.left()
		setClock(if left then RunText.clock(left) else "–", if left and left <= 10 then Kit.Signal.danger:Lerp(Kit.WHITE, 0.3) else Kit.YELLOW)
		drawBreath()
		ClosingController.Step(below())
		task.wait(0.1)
	end
end

return HudController
