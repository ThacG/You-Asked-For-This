--!strict
-- The run HUD: clock and goal, crew list, what you carry, the vote and the result. The contract itself is in WriteController.
-- Looks after assets/previews/Concept_HUD_A.jpg and Concept_Panels_A.jpg.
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

local make, box, text, plate, button = Ui.make, Kit.box, Kit.text, Kit.plate, Kit.button
local INK_RED = Color3.fromHex("A62222")
local CENTER, RIGHT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Right
local gui: ScreenGui

local function round_(item: GuiObject, px: number)
	make("UICorner", { CornerRadius = UDim.new(0, px) }, item)
end

local function group(name: string, w: number, h: number, anchor: Vector2, at: UDim2): Frame
	local item = make("Frame", { Name = name, AnchorPoint = anchor, Position = at, Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, item)
	return item
end

-- The largest size of a line that shrinks to fit. The limit is in screen pixels, so it has to grow with the group it is in.
local function limit(line: TextLabel, size: number)
	local most = make("UITextSizeConstraint", { MaxTextSize = size }, line)
	local home = line.Parent
	while home and home.Parent ~= gui do
		home = home.Parent
	end
	local scale = home and home:FindFirstChildOfClass("UIScale")
	if scale then
		local function grow()
			most.MaxTextSize = math.max(1, size * scale.Scale)
		end
		scale:GetPropertyChangedSignal("Scale"):Connect(grow)
		grow()
	end
end

-- Top: a time clock on two chains, with the goal clipped to it and your breath along its lower edge.
local strip: Frame, goal: TextLabel, detail: TextLabel, breath: Frame
local setClock: (string, Color3) -> ()

-- Flip cards, one for every sign.
local function buildClock(window: Frame, w: number, h: number)
	local cards = {}
	for i = 1, 5 do
		local card = box(window, 0, (h - 38) / 2, 25, 38, Hardware.STEEL_DARK, 4)
		make("UIStroke", { Color = Hardware.INK, Thickness = 1.5 }, card)
		make("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.68, 0.68, 0.68)), Rotation = 90 }, card)
		cards[i] = { card = card, label = text(card, "", 0, 0, 25, 38, 38, Kit.YELLOW, CENTER) }
		box(card, 0, 18, 25, 1, Hardware.INK).ZIndex = 3
	end
	local shown = ""
	setClock = function(words: string, color: Color3)
		if words ~= shown then
			shown = words
			local signs, wide = {}, 0
			for _, code in utf8.codes(words) do
				table.insert(signs, utf8.char(code))
				wide += if code == 58 then 11 else 27
			end
			local x = (w - wide) / 2
			for i, item in cards do
				local sign = signs[i]
				item.card.Visible, item.label.Text = sign ~= nil, sign or ""
				if sign then
					local step = if sign == ":" then 11 else 27
					item.card.BackgroundTransparency = if sign == ":" then 1 else 0
					item.card.Position, item.card.Size = UDim2.fromOffset(x + 1, (h - 38) / 2), UDim2.fromOffset(step - 2, 38)
					item.label.Size = UDim2.fromScale(1, 1)
					for _, part in item.card:GetChildren() do
						if part:IsA("Frame") then
							part.Visible = sign ~= ":"
							part.Size = UDim2.new(1, 0, 0, 1)
						elseif part:IsA("UIStroke") then
							part.Enabled = sign ~= ":"
						end
					end
					x += step
				end
			end
		end
		for _, item in cards do
			item.label.TextColor3 = color
		end
	end
end

local function buildStrip()
	strip = group("Strip", 480, 80, Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 8))
	strip:AddTag("HudBoard") -- tags of things in the world stay below it
	Hardware.chains(strip, 480, 44)
	local back = Hardware.steel(strip, 0, 0, 480, 80)
	buildClock(Hardware.window(back, 20, 8, 122, 50), 116, 44)
	local card = Hardware.paper(back, 152, 10, 310, 47)
	Hardware.clip(card, 286, 3, 30)
	goal = text(card, "", 10, 2, 262, 25, 21, Hardware.INK)
	detail = text(card, "", 10, 26, 294, 18, 15, Kit.SLATE, nil, Kit.BOLD)
	goal.ZIndex, detail.ZIndex = 4, 4
	goal.TextScaled = true -- some tasks and things have long names
	limit(goal, 21)
	local well = box(back, 24, 64, 432, 9, Hardware.INK, 5)
	breath = box(well, 1, 1, 430, 7, Kit.MINT, 4)
end

local function drawBreath()
	local me = Players.LocalPlayer
	local energy = me:GetAttribute("Energy") or 1
	breath.Visible = State.get("Phase") == "Contract" and energy > 0.01
	breath.Size = UDim2.fromOffset(math.floor(430 * energy), 7)
	breath.BackgroundColor3 = if me:GetAttribute("Spent") then Kit.RED elseif energy < 0.35 then Kit.YELLOW else Kit.MINT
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
		if not Settings.of(Players.LocalPlayer, "Hints") then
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

-- Left: a badge for everyone, with what they are doing or voting. The lamp says it by colour and sign.
local crewList: Frame
local rows: { { base: Frame, name: TextLabel, state: TextLabel, lamp: Hardware.Lamp } } = {}
local function buildCrew()
	crewList = group("Crew", 158, 174, Vector2.new(0, 0), UDim2.fromOffset(8, 12))
	for i = 1, RunConfig.MaxCrew do
		local base = Hardware.paper(crewList, 0, (i - 1) * 45, 158, 37)
		Hardware.clip(base, 79, 1, 24)
		box(base, 34, 6, 1.5, 25, Kit.SLATE:Lerp(Kit.IVORY, 0.5)).ZIndex = 4
		Hardware.screw(base, UDim2.new(1, -8, 0, 8), 6, 30)
		Hardware.screw(base, UDim2.new(1, -8, 1, -8), 6, 80)
		local name, state = text(base, "", 41, 1, 102, 19, 16, Hardware.INK), text(base, "", 41, 18, 102, 17, 15, Kit.SLATE, nil, Kit.BOLD)
		name.ZIndex, state.ZIndex = 4, 4
		rows[i] = { base = base, name = name, state = state, lamp = Hardware.lamp(base, UDim2.new(0, 18, 0.5, 0), 23) }
	end
end

local GREY = Hardware.STEEL_LIGHT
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

local function drawCrew(phase: string)
	local crew = State.list("Crew") or {}
	crewList.Visible = #crew > 0 and (phase ~= "Ended" or State.list("After") ~= nil) and phase ~= "Reveal" and phase ~= "Ballot" and phase ~= "Pick" and phase ~= "Break" and not HudController.ShelfOpen
	for i, row in rows do
		local mate = crew[i]
		row.base.Visible = mate ~= nil
		if mate then
			local word, color, sign = crewState(mate, phase)
			row.name.Text, row.state.Text = mate.name, word
			row.lamp.set(color, sign)
		end
	end
end

-- Bottom: the tool belt with four bays and what is in your hand above it. The crew leaves with the lever in the capsule.
-- After assets/previews/Concept_Prompt_Slots_A.jpg. Using the bay in use once more empties your hands.
type Slot = { bay: Hardware.Bay, frame: Frame, arrow: TextLabel }
local WIDE, BAY, STEP, TOP = 480, 66, 78, 122 -- of the whole group, one bay, bay to bay, and where the belt starts
local LEFT = (WIDE - STEP * RunConfig.HandSlots) / 2
local MOST = RunConfig.HandSlots + 1 -- with the extra pocket from the shop
local function pockets(): number
	return RunConfig.HandSlots + (Players.LocalPlayer:GetAttribute("PerkHands") or 0)
end
type Gear = { base: Frame, face: Frame, word: TextLabel, shown: string? }
local gear: { Gear } -- the two items and the ability, beside the loot
local hands: Frame, belt: Frame, slots: { Slot }, held: TextLabel, both: Frame, bothName: TextLabel, dropButton: TextButton, bothNote: TextLabel, spreadButton: TextButton, dropTouch: Hardware.Push, pointTouch: Hardware.Push, pointKey: TextButton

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

-- The metal belt the bays sit in: ivory rails, a worn plate, corner brackets and rivets.
local function buildBelt(count: number)
	local w, h = STEP * count + 14, 78
	belt = make("Frame", { Name = "Belt", Position = UDim2.fromOffset((WIDE - w) / 2, TOP), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1 }, hands)
	box(belt, -2, 2, w + 4, h + 3, Hardware.INK, 9)
	local rail = box(belt, 0, 0, w, h, Kit.IVORY:Lerp(Color3.fromHex("8C7A55"), 0.22), 7)
	make("UIStroke", { Color = Hardware.INK, Thickness = 2 }, rail)
	local plate_ = box(rail, 6, 6, w - 12, h - 12, Hardware.STEEL_DARK:Lerp(Hardware.STEEL, 0.45), 4)
	make("UIStroke", { Color = Hardware.INK, Thickness = 1.5 }, plate_)
	make("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.72, 0.72, 0.74)), Rotation = 90 }, plate_)
	for i, at in { { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } } do
		local bracket = box(belt, 0, 0, 20, 20, Hardware.STEEL, 5)
		bracket.AnchorPoint, bracket.Position = Vector2.new(at[1], at[2]), UDim2.new(at[1], at[1] * 8 - 4, at[2], at[2] * 8 - 4)
		make("UIStroke", { Color = Hardware.INK, Thickness = 1.5 }, bracket)
		Hardware.screw(bracket, UDim2.fromScale(0.5, 0.5), 9, i * 40, 1)
	end
end

local function buildBay(i: number): Slot
	local bay = Hardware.bay(hands, `Slot{i}`, BAY, function()
		toggle(i)
	end)
	local base = bay.base
	local frame = box(base, -4, -4, BAY + 8, BAY + 8, Kit.YELLOW, 11)
	frame.ZIndex = 0
	make("UIStroke", { Color = Hardware.INK, Thickness = 2 }, frame)
	local plate_ = box(base, BAY / 2 - 17, -11, 34, 17, Hardware.STEEL, 4)
	make("UIStroke", { Color = Hardware.INK, Thickness = 1.5 }, plate_)
	for _, x in { 5, 29 } do
		box(plate_, x - 1, 7, 3, 3, Hardware.INK, 2)
	end
	local number = text(plate_, tostring(i), 0, 0, 34, 17, 14, Kit.IVORY, CENTER)
	number.Name = "Number"
	Keys.follow(function()
		number.Text = Keys.name(`KeySlot{i}`)
		number.TextSize = if #number.Text > 3 then 9 else 14
	end)
	local arrow = text(base, "▼", 0, -30, BAY, 16, 17, Kit.YELLOW, CENTER)
	make("UIStroke", { Color = Hardware.INK, Thickness = 1.5 }, arrow)
	return { bay = bay, frame = frame, arrow = arrow }
end

-- What was chosen in the inventory. It has bays of its own, so it never costs room for loot.
local GEAR = 50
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
local function buildGear(i: number): Gear
	local skill = i > Shop.Fits.Items
	local base = box(hands, 0, TOP + 14, GEAR, GEAR, Hardware.STEEL, if skill then GEAR / 2 else 8)
	base.Name = gearName(i)
	make("UIStroke", { Color = Hardware.INK, Thickness = 2 }, base)
	local face = box(base, 4, 4, GEAR - 8, GEAR - 8, Color3.fromHex("1C2329"), if skill then GEAR / 2 - 4 else 5)
	make("UIStroke", { Color = Hardware.INK, Thickness = 1.5 }, face)
	local word = text(base, if skill then "ABILITY" else `ITEM {i}`, -10, -15, GEAR + 20, 13, 11, Kit.IVORY, CENTER)
	make("UIStroke", { Color = Hardware.INK, Thickness = 1.5 }, word)
	return { base = base, face = face, word = word, shown = nil }
end

local function drawGear()
	local me, count = Players.LocalPlayer, pockets()
	local many = if me:GetAttribute("Skill2") then #gear else #gear - 1 -- the second ability has a slot once it is there
	for i, one in gear do
		one.base.Visible = i <= many
		one.base.Position = UDim2.fromOffset((WIDE - STEP * count) / 2 - 20 - (many - i + 1) * (GEAR + 9) + 9, if UserInputService.PreferredInput == Enum.PreferredInput.Touch then TOP - 112 else TOP + 14) -- over the walking stick
		local id = me:GetAttribute(gearName(i))
		local used = id ~= nil and me:GetAttribute(GearRules.leftName(gearName(i))) == 0
		local key = if id then `{id}{used}` else nil
		if key ~= one.shown or one.shown == nil and #one.face:GetChildren() < 3 then
			one.shown = key
			for _, old in one.face:GetChildren() do
				if old:IsA("GuiObject") then
					old:Destroy()
				end
			end
			local item = Shop.get(id)
			if item then
				local picture = Icons.goods(one.face, item, UDim2.fromScale(0.5, 0.5), GEAR - 12)
				for _, part in picture:GetDescendants() do
					if used and part:IsA("ImageLabel") then
						part.ImageTransparency = 0.65
					end
				end
				if used then
					Hardware.icon(one.face, "Tick", UDim2.fromScale(0.5, 0.5), 24, Kit.MINT)
				end
			else -- a faint mark, so that an empty one does not look broken
				box(one.face, GEAR / 2 - 12, GEAR / 2 - 6, 16, 4, Color3.fromHex("3E4851"), 2)
			end
		end
	end
end

local function buildCarry()
	hands = group("Hands", WIDE, 208, Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -4))
	held = text(hands, "", 0, 68, WIDE, 22, 17, Kit.IVORY, CENTER)
	held.RichText = true
	make("UIStroke", { Color = Kit.CHARCOAL, Thickness = 2 }, held)
	buildBelt(RunConfig.HandSlots)
	slots = {}
	for i = 1, MOST do
		slots[i] = buildBay(i)
	end
	gear = {}
	for i = 1, Shop.Fits.Items + #Shop.Fits.Skills do
		gear[i] = buildGear(i)
	end
	-- Both arms full: one plate over all four bays.
	both = plate(hands, LEFT, TOP + 6, STEP * 4, BAY + 4, Kit.YELLOW)
	both.Name = "BothArms"
	bothName = text(both, "", 26, 6, 174, 28, 20, Kit.CHARCOAL)
	bothName.TextScaled = true
	make("UITextSizeConstraint", { MaxTextSize = 20 }, bothName)
	bothNote = text(both, "", 26, 33, 190, 20, 15, Kit.CHARCOAL, nil, Kit.BOLD)
	spreadButton = button(both, "OPEN", STEP * 4 - 174, 6, 68, 52, Kit.CHARCOAL, Kit.IVORY, 16, spread)
	dropButton = button(both, "DROP", STEP * 4 - 102, 6, 78, 52, Kit.CHARCOAL, Kit.IVORY, 16, drop)
	-- A phone has no key for it, so it gets a thumb button beside SPRINT.
	dropTouch = Hardware.round(gui, "Drop", "Drop", 76, drop)
	GaitController.Place(gui, dropTouch.base, "Drop")
	pointTouch = Hardware.round(gui, "Point", "Go", 76, point)
	GaitController.Place(gui, pointTouch.base, "Point")
	pointKey = button(gui, "POINT", 0, 0, 128, 44, Kit.CHARCOAL, Kit.IVORY, 16, point)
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
	hands.Position = UDim2.new(0.5, 0, 1, if phase == "Contract" then -4 else -4 - 163 * (hands:FindFirstChildOfClass("UIScale") or { Scale = 1 } :: any).Scale)
	local keys = UserInputService.PreferredInput
	both.Visible = burden ~= nil and phase == "Contract"
	local count = pockets()
	if belt.Size.X.Offset ~= STEP * count + 14 then
		belt:Destroy()
		buildBelt(count)
	end
	for i, slot in slots do
		local item = items[i]
		local on = i == slotNow and not both.Visible
		slot.bay.base.Visible = not both.Visible and i <= count
		slot.bay.base.Position = UDim2.fromOffset((WIDE - STEP * count) / 2 + (i - 1) * STEP + (STEP - BAY) / 2, TOP + 6 - (if on then 8 else 0))
		slot.bay.base.ZIndex = if on then 3 else 2
		slot.frame.Visible, slot.arrow.Visible = on, on and phase == "Contract"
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
	bothName.Size = UDim2.fromOffset(if opens then 110 else 184, 28) -- up to the first button
	bothNote.Size = UDim2.fromOffset(if opens then 112 else 190, 20)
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
	Hardware.icon(face, icon, UDim2.new(0, 38, 0.5, 0), 30, ink)
	text(face, if name == "Return" then "END RUN" else "GO DEEPER", 62, 0, 166, 55, 25, ink)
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
		Return = buildChoice(desk, 18, "Return", "House", Kit.MINT, Hardware.INK),
		Deeper = buildChoice(desk, 294, "Deeper", "Down", Kit.RED, Kit.WHITE),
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
		for side, item in { text(row, words, if i == 3 then 10 else 0, 0, 0, if i == 3 then 36 else 26, if i == 3 then 24 else 16, Hardware.INK), text(row, "", 0, 0, 0, if i == 3 then 36 else 26, if i == 3 then 27 else 19, Hardware.INK, RIGHT) } do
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
	toLobby = button(ending, RunText.After.Lobby, 26, 276, 176, 60, Kit.CHARCOAL, Kit.IVORY, 23, function()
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
	again.Text = if goesOn then goesOn elseif (State.get("Mode") == "Quick" or State.get("Mode") == "Monster") then "ANOTHER SHIFT" else RunText.After.Again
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
	local top = strip.AbsoluteSize.Y * 1.08 + 10
	CompassController.Step(top)
	top += CompassController.Takes()
	top += JobController.Hang(top + 2)
	return math.max(top + 3, strip.AbsoluteSize.Y + 24)
end

-- Under the strip: one short message at a time
local toast: Frame, toastSign: Frame?, toastTitle: TextLabel, toastLine: TextLabel
local toastTurn = 0
local function buildToast()
	toast = group("Toast", 420, 58, Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 98))
	toast:AddTag("HudBoard")
	local memo = Hardware.paper(toast, 0, 0, 420, 54, 24)
	local tape = box(memo, 178, -8, 64, 15, Kit.YELLOW)
	tape.Rotation, tape.ZIndex = -2, 6
	make("UIStroke", { Color = Hardware.INK, Thickness = 1.5 }, tape)
	toastTitle = text(memo, "", 62, 5, 350, 26, 20, Hardware.INK)
	toastLine = text(memo, "", 62, 30, 350, 20, 15, Kit.SLATE, nil, Kit.BOLD)
	toastLine.TextScaled = true -- long ones get smaller and are never cut off
	make("UITextSizeConstraint", { MaxTextSize = toastLine.TextSize, MinTextSize = 10 }, toastLine)
	toastTitle.ZIndex, toastLine.ZIndex = 4, 4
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
	toastSign = Hardware.sign(toast:FindFirstChild("Paper") :: Frame, UDim2.fromOffset(34, 27), 40, words[3])
	toast.Visible = false
	local at = below() + ClosingController.Takes()
	Ui.show(toast, UDim2.new(0.5, 0, 0, at), true, Vector2.new(0, -14))
	task.spawn(function()
		local ends = os.clock() + 3.2
		while toastTurn == turn and os.clock() < ends do
			task.wait(0.1)
			local now = below() + ClosingController.Takes()
			if toastTurn == turn and math.abs(now - at) > 1 then -- the strip above it has only just appeared
				at = now
				TweenService:Create(toast, TweenInfo.new(0.15), { Position = UDim2.new(0.5, 0, 0, at) }):Play()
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
	goal.Text, detail.Text = goalText(phase, State.list("Sheet"))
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
			goal.Text, detail.Text = goalText("Contract", State.list("Sheet"))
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
