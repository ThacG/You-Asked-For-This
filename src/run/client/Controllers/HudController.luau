--!strict
-- The run HUD: clock and goal, crew list, what you carry, the vote and the result. The contract itself is in WriteController.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Hardware = require(Client:WaitForChild("Hardware"))
local Kit = require(Client:WaitForChild("Kit"))
local MoodController = require(script.Parent:WaitForChild("MoodController"))
local LootArt = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("LootArt"))
local RunConfig = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunConfig"))
local RunText = require(ReplicatedStorage.Run:WaitForChild("RunText"))
local State = require(Client:WaitForChild("State"))
local Ui = require(Client:WaitForChild("Ui"))

local HudController = {}
HudController.ShelfOpen = false -- the shelf panel needs the same space as the dock

local make, box, text, plate, button = Ui.make, Kit.box, Kit.text, Kit.plate, Kit.button
local CENTER, RIGHT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Right
local gui: ScreenGui

local function group(name: string, w: number, h: number, anchor: Vector2, at: UDim2): Frame
	local item = make("Frame", { Name = name, AnchorPoint = anchor, Position = at, Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, item)
	return item
end

-- Top: seconds left, what to do, what to watch out for
local strip: Frame, clock: TextLabel, goal: TextLabel, detail: TextLabel
local function buildStrip()
	strip = group("Strip", 420, 66, Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 4))
	plate(strip, 0, 0, 420, 66, Kit.CHARCOAL)
	local well = box(strip, 8, 8, 86, 44, Kit.WELL, 6)
	clock = text(well, "", 0, 0, 86, 44, 30, Kit.YELLOW, CENTER)
	goal = text(strip, "", 104, 7, 310, 26, 22, Kit.IVORY)
	detail = text(strip, "", 104, 34, 310, 20, 15.5, Kit.MINT, nil, Kit.BOLD)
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

local function goalText(phase: string, sheet: any): (string, string)
	if phase == "Contract" and sheet then
		if State.get("Job") == "returning" then
			local me = State.me()
			local target, where = RunText.name(sheet.spec.target):upper(), State.get("Target")
			local news = surpriseText(math.floor(workspace:GetServerTimeNow() / 8))
			if where == "Floor" then
				return `PICK UP THE {target}`, `It is on the floor. No {RunText.name(sheet.spec.target):lower()}, no pay.`
			elseif where == "Carried" then
				return `{target} TO THE CAPSULE`, if news then news elseif Players.LocalPlayer:GetAttribute("Carrying") == sheet.spec.target then "It is heavy, and everything can hear it." else "Cover whoever carries it."
			elseif State.get("Soon") then
				return "DOORS CLOSING", if me and me.aboard then "You are aboard" else "Run to the capsule!"
			end
			return "BACK TO THE CAPSULE", if news then news elseif me and me.aboard then "Press LEAVE when everyone is ready" else "Grab more loot, or go inside"
		end
		local turn = math.floor(workspace:GetServerTimeNow() / 8) -- today's problems and ordinary tips take turns
		local news = surpriseText(turn)
		local giant = sheet.monster ~= nil and sheet.monster.form == "Outside"
		local about = RunText.TargetTips[sheet.spec.target] or RunText.TargetTips.Chicken
		local danger = RunText.MonsterTips[if sheet.monster then sheet.monster.id else "Dinosaur"]
		local count = math.floor(turn / 2)
		local where = RunText.PlaceTips[sheet.spec.location] or about
		local tip = if count % 3 == 0 then where[1 + count // 3 % #where] elseif count % 3 == 1 then about[1 + count // 3 % #about] else danger[1 + count // 3 % #danger]
		local twist = if turn % 2 == 0 or not sheet.big then RunText.Twists[sheet.twists[1 + math.floor(turn / 2) % math.max(1, #sheet.twists)]] else nil
		return `{sheet.spec.objective:upper()} THE {RunText.name(sheet.spec.target):upper()}`, if news then news elseif twist then `{twist.name}: {if giant and twist.giant then twist.giant else twist.short}` elseif sheet.big then tip else "At the far end. Grab loot too."
	elseif phase == "Travel" and sheet then
		return RunText.Phases.Travel, if State.get("EndsAt") then `Depth {State.get("Depth")} · {RunText.name(sheet.spec.location)}` else "Waiting for the rest of the crew"
	elseif phase == "Vote" then
		return RunText.Phases.Vote, "Put your loot away and vote"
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
	elseif phase == "Reveal" then
		return RunText.Phases.Reveal, "No returns, no refunds"
	end
	return RunText.Phases[phase] or "", ""
end

-- Left: who is here, and what they are doing or voting
local crewList: Frame
local rows: { { base: Frame, name: TextLabel, state: TextLabel, dot: Frame } } = {}
local function buildCrew()
	crewList = group("Crew", 190, 124, Vector2.new(0, 0), UDim2.fromOffset(8, 4))
	for i = 1, RunConfig.MaxCrew do
		local base = box(crewList, 0, (i - 1) * 31, 190, 28, Kit.CHARCOAL, 6)
		base.BackgroundTransparency = 0.12
		rows[i] = { base = base, dot = box(base, 7, 9, 10, 10, Kit.MINT, 5), name = text(base, "", 23, 0, 78, 28, 15.5, Kit.IVORY), state = text(base, "", 98, 0, 86, 28, 15, Kit.MINT, RIGHT, Kit.BOLD) }
	end
end

local function crewState(mate: any, phase: string): (string, Color3)
	if not mate.here then
		return "AWAY", Kit.SLATE:Lerp(Kit.WHITE, 0.4)
	elseif mate.down and mate.saved then
		return "SAVED", Kit.MINT
	elseif mate.down then
		return "DOWN", Kit.Signal.danger:Lerp(Kit.WHITE, 0.35)
	elseif phase == "Vote" then
		if mate.vote == nil then
			return "THINKING", Kit.YELLOW
		end
		return if mate.vote == "Deeper" then "DEEPER" else "RETURN", if mate.vote == "Deeper" then Kit.RED:Lerp(Kit.WHITE, 0.35) else Kit.MINT
	elseif phase == "Write" then
		return if mate.wrote then "DONE" else "WRITING", if mate.wrote then Kit.MINT else Kit.YELLOW
	end
	return if mate.aboard then "ABOARD" else "OUTSIDE", if mate.aboard then Kit.MINT else Kit.YELLOW
end

local function drawCrew(phase: string)
	local crew = State.list("Crew") or {}
	crewList.Visible = #crew > 0 and phase ~= "Ended" and not HudController.ShelfOpen
	for i, row in rows do
		local mate = crew[i]
		row.base.Visible = mate ~= nil
		if mate then
			local word, color = crewState(mate, phase)
			row.name.Text, row.state.Text, row.state.TextColor3, row.dot.BackgroundColor3 = mate.name, word, color, color
		end
	end
end

-- Bottom: the tool belt with four bays, what is in your hand above it, and LEAVE once the job is done.
-- After assets/previews/Concept_Prompt_Slots_A.jpg. Using the bay in use once more empties your hands.
type Slot = { base: Frame, face: TextButton, frame: Frame, arrow: TextLabel, view: ViewportFrame, tag: Frame, value: TextLabel, hand: Frame, kind: string? }
local WIDE, BAY, STEP, TOP = 480, 66, 78, 122 -- of the whole group, one bay, bay to bay, and where the belt starts
local LEFT = (WIDE - STEP * RunConfig.HandSlots) / 2
local hands: Frame, belt: Frame, slots: { Slot }, held: TextLabel, both: Frame, bothName: TextLabel, dropButton: TextButton, dropTouch: Frame, leaveBox: Frame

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

-- The item itself, turned a little, as the picture in its slot.
local function picture(slot: Slot, kind: string?)
	if slot.kind == kind then
		return
	end
	slot.kind = kind
	slot.view:ClearAllChildren()
	if kind then
		local item = LootArt.make(kind)
		item.CFrame, item.Parent = CFrame.Angles(0, math.rad(35), 0), slot.view
		local camera = Instance.new("Camera")
		camera.FieldOfView = 30
		camera.CFrame = CFrame.lookAt(Vector3.new(0, 0.45, 1) * item.Size.Magnitude * 1.75, Vector3.zero)
		camera.Parent, slot.view.CurrentCamera = slot.view, camera
	end
end

-- The metal belt the bays sit in: ivory rails, a worn plate, corner brackets and rivets.
local function buildBelt()
	local w, h = STEP * RunConfig.HandSlots + 14, 78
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
	local base = make("Frame", { Name = `Slot{i}`, Size = UDim2.fromOffset(BAY, BAY), BackgroundTransparency = 1 }, hands)
	local frame = box(base, -4, -4, BAY + 8, BAY + 8, Kit.YELLOW, 11)
	make("UIStroke", { Color = Hardware.INK, Thickness = 2 }, frame)
	local rim = box(base, 0, 0, BAY, BAY, Hardware.STEEL, 8)
	make("UIStroke", { Color = Hardware.INK, Thickness = 1.5 }, rim)
	make("UIGradient", { Color = ColorSequence.new(Color3.new(0.62, 0.62, 0.64), Color3.new(1, 1, 1)), Rotation = 90 }, rim) -- light on the lower edge, so it looks sunk in
	local face = make("TextButton", { Name = "Face", Position = UDim2.fromOffset(4, 4), Size = UDim2.fromOffset(BAY - 8, BAY - 8), BackgroundColor3 = Kit.WHITE, Text = "", AutoButtonColor = false }, base)
	make("UICorner", { CornerRadius = UDim.new(0, 5) }, face)
	make("UIStroke", { Color = Hardware.INK, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, face)
	make("UIGradient", { Color = ColorSequence.new(Color3.fromHex("12161A"), Color3.fromHex("2C343B")), Rotation = 90 }, face)
	local hand = Hardware.hand(face, UDim2.fromScale(0.5, 0.52), 34, Color3.fromHex("3E4851"))
	local view = make("ViewportFrame", { Position = UDim2.fromOffset(2, 6), Size = UDim2.new(1, -4, 1, -12), BackgroundTransparency = 1, Ambient = Color3.fromHex("C8C8C8"), LightColor = Kit.WHITE, LightDirection = Vector3.new(-1, -1.4, -0.8) }, face)
	local plate_ = box(base, BAY / 2 - 17, -11, 34, 17, Hardware.STEEL, 4)
	make("UIStroke", { Color = Hardware.INK, Thickness = 1.5 }, plate_)
	for _, x in { 5, 29 } do
		box(plate_, x - 1, 7, 3, 3, Hardware.INK, 2)
	end
	text(plate_, tostring(i), 0, 0, 34, 17, 14, Kit.IVORY, CENTER).Name = "Number"
	local tag = Hardware.tag(base, BAY / 2 - 22, BAY - 9, 46, 18, 6, 0, 1.5)
	local value = text(tag, "", 9, 0, 35, 18, 14, Color3.fromHex("17694A"), CENTER)
	value.ZIndex, value.TextTruncate = 5, Enum.TextTruncate.None
	local arrow = text(base, "▼", 0, -30, BAY, 16, 17, Kit.YELLOW, CENTER)
	make("UIStroke", { Color = Hardware.INK, Thickness = 1.5 }, arrow)
	face.Activated:Connect(function()
		toggle(i)
	end)
	return { base = base, face = face, frame = frame, arrow = arrow, view = view, tag = tag, value = value, hand = hand, kind = nil }
end

local function buildCarry()
	hands = group("Hands", WIDE, 208, Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -4))
	held = text(hands, "", 0, 68, WIDE, 22, 17, Kit.IVORY, CENTER)
	make("UIStroke", { Color = Kit.CHARCOAL, Thickness = 2 }, held)
	buildBelt()
	slots = {}
	for i = 1, RunConfig.HandSlots do
		slots[i] = buildBay(i)
	end
	-- Both arms full: one plate over all four bays.
	both = plate(hands, LEFT, TOP + 6, STEP * 4, BAY + 4, Kit.YELLOW)
	both.Name = "BothArms"
	make("UIStroke", { Color = Hardware.INK, Thickness = 2 }, both)
	bothName = text(both, "", 16, 6, 196, 28, 20, Kit.CHARCOAL)
	text(both, "Both arms full. No sprinting.", 16, 34, 200, 20, 12, Kit.CHARCOAL, nil, Kit.BOLD)
	dropButton = button(both, "DROP", STEP * 4 - 88, 6, 78, 52, Kit.CHARCOAL, Kit.IVORY, 16, drop)
	-- A phone has no key for it.
	local throw = button(hands, "DROP", LEFT + STEP * 4 + 14, TOP + 12, 60, 56, Kit.CHARCOAL, Kit.IVORY, 16, drop)
	throw.Selectable = false
	dropTouch = throw.Parent :: Frame
	dropTouch.Name = "DropTouch"
	leaveBox = box(hands, (WIDE - 240) / 2, 0, 240, 66, Kit.MINT)
	leaveBox.Name, leaveBox.BackgroundTransparency = "Leave", 1
	button(leaveBox, "LEAVE", 0, 0, 240, 66, Kit.MINT, Kit.CHARCOAL, 30, function()
		State.ask("Leave")
	end)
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
	hands.Visible = not HudController.ShelfOpen and (phase == "Contract" or (any and phase == "Vote"))
	hands.Position = UDim2.new(0.5, 0, 1, if phase == "Contract" then -4 else -4 - 198 * (hands:FindFirstChildOfClass("UIScale") or { Scale = 1 } :: any).Scale)
	local keys = UserInputService.PreferredInput
	both.Visible = burden ~= nil and phase == "Contract"
	for i, slot in slots do
		local item = items[i]
		local on = i == slotNow and not both.Visible
		slot.base.Visible = not both.Visible
		slot.base.Position = UDim2.fromOffset(LEFT + (i - 1) * STEP + (STEP - BAY) / 2, TOP + 6 - (if on then 8 else 0))
		slot.base.ZIndex = if on then 3 else 2
		slot.frame.Visible, slot.arrow.Visible = on, on
		slot.hand.Visible, slot.tag.Visible = item == nil, item ~= nil
		slot.value.Text = if item then RunText.money(item.value) else ""
		picture(slot, if item then item.kind else nil)
	end
	local now = items[slotNow]
	local loose = now ~= nil and phase == "Contract" and not (me and me.aboard)
	local key = if keys == Enum.PreferredInput.KeyboardAndMouse then `   G drops it, {slotNow} puts it away` elseif keys == Enum.PreferredInput.Gamepad then "   ▼ drops it" else "   Tap it to put it away"
	held.Visible = now ~= nil and not both.Visible
	held.Text = if now then RunConfig.Loot[now.kind].name .. (if loose then key else "") else ""
	bothName.Text = burden or ""
	dropButton.Text = if keys == Enum.PreferredInput.KeyboardAndMouse then "DROP G" elseif keys == Enum.PreferredInput.Gamepad then "DROP ▼" else "DROP"
	dropTouch.Visible = loose and not both.Visible and keys == Enum.PreferredInput.Touch
	leaveBox.Position = UDim2.fromOffset((WIDE - 240) / 2, if held.Visible or both.Visible then 0 else 22)
	leaveBox.Visible = phase == "Contract" and State.get("Target") == "Aboard" and me ~= nil and me.aboard and not State.get("Soon")
end

-- Bottom: RETURN or GO DEEPER
local voteDock: Frame, risk: TextLabel, bonus: TextLabel, harder: { TextLabel }, voteButtons: { [string]: TextButton }
local function buildVote()
	voteDock = group("Vote", 570, 192, Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -8))
	plate(voteDock, 0, 0, 570, 192, Kit.IVORY)
	text(voteDock, "LOOT AT RISK", 18, 10, 150, 20, 15.5, Kit.SLATE)
	risk = text(voteDock, "", 18, 28, 150, 38, 34, Kit.CHARCOAL)
	text(voteDock, "DEEPER PAYS", 172, 10, 130, 20, 15.5, Kit.SLATE)
	bonus = text(voteDock, "", 172, 28, 120, 38, 34, Kit.CHARCOAL)
	text(voteDock, "BUT", 308, 10, 60, 20, 15.5, Kit.SLATE)
	harder = {}
	for i = 1, 3 do
		harder[i] = text(voteDock, "", 308, 10 + i * 19 - 1, 250, 20, 15.5, Kit.RED, nil, Kit.BOLD)
	end
	voteButtons = {
		Return = button(voteDock, "RETURN", 14, 100, 267, 74, Kit.MINT, Kit.CHARCOAL, 26, function()
			State.ask("Vote", "Return")
		end),
		Deeper = button(voteDock, "GO DEEPER", 289, 100, 267, 74, Kit.RED, Kit.WHITE, 26, function()
			State.ask("Vote", "Deeper")
		end),
	}
end

local function votes(choice: any): number
	local n = 0
	for _, mate in State.list("Crew") or {} do
		n += if mate.vote == choice then 1 else 0
	end
	return n
end

local function drawVote(phase: string)
	voteDock.Visible = phase == "Vote" and not HudController.ShelfOpen
	if phase ~= "Vote" then
		return
	end
	local depth = State.get("Depth")
	local open = depth < RunConfig.DepthLimit
	local after = RunConfig.depth(depth + 1)
	risk.Text = RunText.money((State.get("Risk") or 0) + (State.get("Pot") or 0))
	bonus.Text = if open then `x{after.reward}` else "–"
	for i, line in harder do
		line.Text = if open then after.harder[i] or "" elseif i == 1 then "Nobody has built" elseif i == 2 then `depth {depth + 1} yet` else ""
	end
	local mine = (State.me() or {}).vote
	for choice, item in voteButtons do
		local count = votes(choice)
		local name = if choice == "Return" then "RETURN" else "GO DEEPER"
		item.Text = `{if mine == choice then "✓ " else ""}{name}{if count > 0 then `  {count}` else ""}`
	end
	voteButtons.Deeper.Active, voteButtons.Deeper.AutoButtonColor = open, open
	voteButtons.Deeper.BackgroundTransparency = if open then 0 else 0.6
end

-- Middle: how it ended and what you got
local ending: Frame, endTitle: TextLabel, endLine: TextLabel, endPay: { TextLabel }, endNext: TextLabel
local function buildEnding()
	ending = group("Ending", 500, 284, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5))
	plate(ending, 0, 0, 500, 284, Kit.IVORY)
	endTitle = text(ending, "", 24, 14, 452, 34, 30, Kit.CHARCOAL)
	endLine = text(ending, "", 24, 50, 452, 44, 16, Kit.SLATE, nil, Kit.BOLD)
	endLine.TextWrapped, endLine.TextYAlignment = true, Enum.TextYAlignment.Top
	endPay = {}
	for i = 1, 3 do
		text(ending, ({ "Your locker and pockets", "Your share of cargo and pay", "BANKED" })[i], 24, 82 + i * 34, 320, 30, if i == 3 then 24 else 18, Kit.CHARCOAL)
		endPay[i] = text(ending, "", 344, 82 + i * 34, 132, 30, if i == 3 then 28 else 20, Kit.CHARCOAL, RIGHT)
	end
	endNext = text(ending, "", 24, 238, 452, 24, 16, Kit.SLATE, nil, Kit.BOLD)
end

local function drawEnding(phase: string)
	local result = State.list("Ending")
	ending.Visible = phase == "Ended" and result ~= nil
	if not ending.Visible then
		return
	end
	local words = RunText.Endings[result.kind]
	local pay = result.pay[tostring(Players.LocalPlayer.UserId)] or { own = 0, share = 0, total = 0 }
	endTitle.Text, endLine.Text = words[1], words[2]
	endPay[1].Text, endPay[2].Text, endPay[3].Text = RunText.money(pay.own), RunText.money(pay.share), RunText.money(pay.total)
	endNext.Text = if State.get("Practice") then "Practice run. A new one starts in a moment." else "Flying back to the lobby."
end

-- Under the strip: one short message at a time
local toast: Frame, toastFace: Frame, toastTitle: TextLabel, toastLine: TextLabel
local toastTurn = 0
local function buildToast()
	toast = group("Toast", 420, 62, Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 78))
	plate(toast, 0, 0, 420, 62, Kit.PAPER)
	toastFace = box(toast, 8, 8, 8, 40, Kit.YELLOW, 4)
	toastTitle = text(toast, "", 26, 4, 386, 26, 20, Kit.CHARCOAL)
	toastLine = text(toast, "", 26, 29, 386, 20, 15, Kit.SLATE, nil, Kit.BOLD)
end

-- One red pulse when something hurts. It fades within half a second and never repeats on its own.
local hurt: Frame
local function buildHurt()
	hurt = make("Frame", { Name = "Hurt", Position = UDim2.fromOffset(0, -120), Size = UDim2.new(1, 0, 1, 240), BackgroundColor3 = Kit.RED, BackgroundTransparency = 1, ZIndex = 0 }, gui)
end

local function notify(reason: string, value: any)
	if reason == "Bite" or reason == "Charge" or reason == "Rubble" or reason == "Shelf" or reason == "Stomp" or reason == "Club" or reason == "Bitten" or reason == "Beam" or reason == "Burn" or reason == "Lava" or reason == "Meteor" or reason == "Moved" or reason == "Dragged" then
		hurt.BackgroundTransparency = 0.55
		TweenService:Create(hurt, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
	end
	local news = if reason == "Surprise" then RunText.Surprises[value] else nil
	local words = if news then { news.title, news.warn, if value == "Bonus" then "info" else "warn" } else RunText.Notices[reason]
	if not words then
		return
	end
	toastTurn += 1
	local turn = toastTurn
	toastTitle.Text, toastLine.Text, toastFace.BackgroundColor3 = words[1], if words[2]:find("%%") and not news then words[2]:format(value) else words[2], Kit.Signal[words[3]]
	toast.Visible = false
	Ui.show(toast, UDim2.new(0.5, 0, 0, strip.AbsoluteSize.Y + 10), true, Vector2.new(0, -14))
	task.delay(3.2, function()
		if toastTurn == turn then
			toast.Visible = false
		end
	end)
end

local focused: GuiObject?
local function focus(phase: string)
	local want: GuiObject? = nil
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and not HudController.ShelfOpen then
		want = if phase == "Vote" then voteButtons.Return else nil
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
	strip.Visible = phase ~= "Ended"
	goal.Text, detail.Text = goalText(phase, State.list("Sheet"))
	drawCrew(phase)
	drawCarry(phase)
	drawVote(phase)
	drawEnding(phase)
	focus(phase)
end
HudController.Draw = draw

-- G or down on the D-pad drops. 1 to 4 choose a slot, the same number again empties the hands. The shoulder buttons go through
-- the slots and empty hands. Touch uses the slots and buttons on screen.
local function bindHands()
	local context = Instance.new("InputContext")
	context.Name = "RunInput"
	local function bind(name: string, keys: { Enum.KeyCode }, act: () -> ())
		local action = Instance.new("InputAction")
		action.Name, action.Type = name, Enum.InputActionType.Bool
		for _, key in keys do
			local binding = Instance.new("InputBinding")
			binding.KeyCode, binding.Parent = key, action
		end
		action.Pressed:Connect(act)
		action.Parent = context
	end
	local function turn(by: number)
		pick((using() + by) % (RunConfig.HandSlots + 1))
	end
	bind("Drop", { Enum.KeyCode.G, Enum.KeyCode.DPadDown }, function()
		if State.get("Phase") == "Contract" and (Players.LocalPlayer:GetAttribute("Holding") or Players.LocalPlayer:GetAttribute("Carrying")) then
			drop()
		end
	end)
	for i, key in { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four } do
		bind(`Slot{i}`, { key }, function()
			toggle(i)
		end)
	end
	bind("Torch", { Enum.KeyCode.T, Enum.KeyCode.DPadUp }, function()
		MoodController.Torch()
	end)
	bind("Before", { Enum.KeyCode.ButtonL1 }, function()
		turn(-1)
	end)
	bind("After", { Enum.KeyCode.ButtonR1 }, function()
		turn(1)
	end)
	context.Parent = gui
end

function HudController.Start()
	gui = Kit.gui("RunHud", 5)
	buildHurt()
	buildStrip()
	buildCrew()
	buildCarry()
	buildVote()
	buildEnding()
	buildToast()
	bindHands()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false) -- it listens to the same keys
	State.on({ "Phase", "EndsAt", "Job", "Target", "Soon", "Crew", "Items", "Risk", "Pot", "Depth", "Sheet", "Writing", "Ending", "Surprise", "Bonus" }, draw)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(draw)
	for _, name in { "Carrying", "Slot", "Holding" } do
		Players.LocalPlayer:GetAttributeChangedSignal(name):Connect(draw)
	end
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
		local left = State.left()
		clock.Text = if left then RunText.clock(left) else "–"
		clock.TextColor3 = if left and left <= 10 then Kit.Signal.danger:Lerp(Kit.WHITE, 0.3) else Kit.YELLOW
		task.wait(0.1)
	end
end

return HudController
