--!strict
-- The run HUD: clock and goal, crew list, what you carry, the vote, the next contracts and the result.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Kit = require(Client:WaitForChild("Kit"))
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

local function goalText(phase: string, sheet: any): (string, string)
	if phase == "Contract" and sheet then
		if State.get("Job") == "returning" then
			local me = State.me()
			local target, where = sheet.spec.target:upper(), State.get("Target")
			if where == "Floor" then
				return `PICK UP THE {target}`, "It is on the floor. No bird, no pay."
			elseif where == "Carried" then
				return `{target} TO THE CAPSULE`, if Players.LocalPlayer:GetAttribute("Carrying") == sheet.spec.target then "It is heavy, and everything can hear it." else "Cover whoever carries it."
			elseif State.get("Soon") then
				return "DOORS CLOSING", if me and me.aboard then "You are aboard" else "Run to the capsule!"
			end
			return "BACK TO THE CAPSULE", if me and me.aboard then "Press LEAVE when everyone is ready" else "Grab more loot, or go inside"
		end
		local twist = sheet.twists[1] and RunText.Twists[sheet.twists[1]]
		return `{sheet.spec.objective:upper()} THE {sheet.spec.target:upper()}`, if twist then twist.tip elseif sheet.big then RunText.Tips[1 + math.floor(workspace:GetServerTimeNow() / 9) % #RunText.Tips] else "At the far end. Grab loot too."
	elseif phase == "Travel" and sheet then
		return RunText.Phases.Travel, if State.get("EndsAt") then `Depth {State.get("Depth")} · {sheet.spec.location}` else "Waiting for the rest of the crew"
	elseif phase == "Vote" then
		return RunText.Phases.Vote, "Put your loot away and vote"
	elseif phase == "Offer" then
		return `DEPTH {State.get("Depth")}`, "Pick the next contract"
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
	elseif phase == "Offer" then
		return if mate.vote then `PICKED {mate.vote}` else "THINKING", if mate.vote then Kit.MINT else Kit.YELLOW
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

-- Bottom: four slots for what you carry, what is in your hand above them, and LEAVE once the job is done
type Slot = { base: Frame, face: TextButton, view: ViewportFrame, value: TextLabel, kind: string? }
local SIDE, STEP = 64, 70
local hands: Frame, slots: { Slot }, held: TextLabel, both: Frame, bothName: TextLabel, dropButton: TextButton, leaveBox: Frame

local function pick(slot: number)
	local me = Players.LocalPlayer
	if not me:GetAttribute("Carrying") then
		me:SetAttribute("Slot", slot) -- at once, the server follows
		State.ask("Slot", slot)
	end
end

local function drop()
	State.ask("Drop", Players.LocalPlayer:GetAttribute("Slot") or 1)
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

local function buildCarry()
	hands = group("Hands", 400, 178, Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -8))
	held = text(hands, "", 0, 80, 400, 22, 17, Kit.IVORY, CENTER)
	make("UIStroke", { Color = Kit.CHARCOAL, Thickness = 2 }, held)
	slots = {}
	for i = 1, RunConfig.HandSlots do
		local face = button(hands, "", 60 + (i - 1) * STEP, 108, SIDE, SIDE + 6, Kit.CHARCOAL, Kit.IVORY, 15, function()
			local player = Players.LocalPlayer
			if UserInputService.PreferredInput == Enum.PreferredInput.Touch and player:GetAttribute("Slot") == i and player:GetAttribute("Holding") and State.get("Phase") == "Contract" then
				drop() -- a second tap on what you hold
			else
				pick(i)
			end
		end)
		local base = face.Parent :: Frame
		base.Name = `Slot{i}`
		make("UIStroke", { Color = Kit.YELLOW, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Enabled = false }, face)
		local view = make("ViewportFrame", { Size = UDim2.new(1, -8, 1, -20), Position = UDim2.fromOffset(4, 4), BackgroundTransparency = 1, Ambient = Color3.fromHex("C8C8C8"), LightColor = Kit.WHITE, LightDirection = Vector3.new(-1, -1.4, -0.8) }, face)
		text(face, tostring(i), 5, 2, 20, 16, 14, Kit.SLATE:Lerp(Kit.WHITE, 0.45)).Name = "Number"
		slots[i] = { base = base, face = face, view = view, value = text(face, "", 0, SIDE - 19, SIDE - 5, 16, 14, Kit.MINT, RIGHT), kind = nil }
	end
	-- Both arms full: one plate over all four slots.
	both = plate(hands, 60, 108, STEP * 4 - 6, SIDE + 6, Kit.YELLOW)
	both.Name = "BothArms"
	bothName = text(both, "", 14, 6, 174, 28, 20, Kit.CHARCOAL)
	text(both, "Both arms full. No sprinting.", 14, 34, 182, 20, 12, Kit.CHARCOAL, nil, Kit.BOLD)
	dropButton = button(both, "DROP", 196, 6, 72, 52, Kit.CHARCOAL, Kit.IVORY, 16, drop)
	leaveBox = box(hands, 80, 0, 240, 74, Kit.MINT)
	leaveBox.Name, leaveBox.BackgroundTransparency = "Leave", 1
	button(leaveBox, "LEAVE", 0, 0, 240, 74, Kit.MINT, Kit.CHARCOAL, 30, function()
		State.ask("Leave")
	end)
end

local function drawCarry(phase: string)
	local player, me = Players.LocalPlayer, State.me()
	local using, burden = player:GetAttribute("Slot") or 1, player:GetAttribute("Carrying")
	local items: { [number]: any } = {}
	local any = false
	for _, item in State.items("Hand") do
		items[item.slot] = item
		any = true
	end
	hands.Visible = not HudController.ShelfOpen and (phase == "Contract" or (any and (phase == "Vote" or phase == "Offer")))
	hands.Position = UDim2.new(0.5, 0, 1, if phase == "Contract" then -8 else -8 - 198 * (hands:FindFirstChildOfClass("UIScale") or { Scale = 1 } :: any).Scale)
	local keys = UserInputService.PreferredInput
	both.Visible = burden ~= nil and phase == "Contract"
	for i, slot in slots do
		local item = items[i]
		local on = i == using and not both.Visible
		slot.base.Visible = not both.Visible
		slot.base.Position = UDim2.fromOffset(60 + (i - 1) * STEP, if on then 102 else 108)
		slot.face.BackgroundTransparency = if on or item then 0.1 else 0.45;
		(slot.face:FindFirstChildOfClass("UIStroke") :: UIStroke).Enabled = on;
		(slot.face:FindFirstChild("Number") :: TextLabel).Visible = keys == Enum.PreferredInput.KeyboardAndMouse
		slot.value.Text = if item then RunText.money(item.value) else ""
		picture(slot, if item then item.kind else nil)
	end
	local now = items[using]
	local key = if keys == Enum.PreferredInput.KeyboardAndMouse then "   G drops it" elseif keys == Enum.PreferredInput.Gamepad then "   ▼ drops it" else "   Tap again to drop"
	held.Visible = now ~= nil and not both.Visible
	held.Text = if now then RunConfig.Loot[now.kind].name .. (if phase == "Contract" and not (me and me.aboard) then key else "") else ""
	bothName.Text = burden or ""
	dropButton.Text = if keys == Enum.PreferredInput.KeyboardAndMouse then "DROP G" elseif keys == Enum.PreferredInput.Gamepad then "DROP ▼" else "DROP"
	leaveBox.Position = UDim2.fromOffset(80, if held.Visible or both.Visible then 0 else 24)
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

-- Bottom: three contracts to pick from
type Card = { item: TextButton, title: TextLabel, pay: TextLabel, lines: { TextLabel }, mark: TextLabel }
local offerDock: Frame
local cards: { Card } = {}
local function buildOffers()
	offerDock = group("Offers", 570, 192, Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -8))
	for i = 1, 3 do
		local item = button(offerDock, "", (i - 1) * 192, 0, 186, 192, Kit.IVORY, Kit.CHARCOAL, 20, function()
			State.ask("Vote", i)
		end)
		;(item.Parent :: Frame).Name = `Offer{i}`
		local card = { item = item, title = text(item, "", 12, 8, 164, 26, 17, Kit.CHARCOAL), pay = text(item, "", 12, 34, 164, 34, 30, Kit.CHARCOAL), lines = {}, mark = text(item, "", 12, 156, 164, 24, 17, Color3.fromHex("17694A")) }
		for k = 1, 4 do
			card.lines[k] = text(item, "", 12, 52 + k * 20, 168, 20, 15, if k == 4 then Kit.RED else Kit.SLATE, nil, Kit.BOLD)
		end
		cards[i] = card
	end
end

local function threatWords(count: number): string
	return if count == 0 then "No threats" elseif count == 1 then "1 threat" else `{count} threats`
end

local function drawOffers(phase: string)
	offerDock.Visible = phase == "Offer" and not HudController.ShelfOpen
	if phase ~= "Offer" then
		return
	end
	local offers = State.list("Offers") or {}
	local mine = (State.me() or {}).vote
	for i, card in cards do
		local sheet = offers[i];
		(card.item.Parent :: Frame).Visible = sheet ~= nil
		if sheet then
			local count = votes(i)
			card.title.Text = `{sheet.spec.objective:upper()} THE {sheet.spec.target:upper()}`
			card.pay.Text = RunText.money(sheet.pay)
			card.lines[1].Text = `{sheet.spec.location} · {RunText.clock(sheet.seconds)}`
			card.lines[2].Text = threatWords(sheet.threats)
			card.lines[3].Text = `{sheet.loot} things to grab`
			card.lines[4].Text = if sheet.twists[1] then RunText.Twists[sheet.twists[1]].name elseif sheet.spec.modifier == "Overtime" then "OVERTIME" else ""
			card.mark.Text = `{if mine == i then "✓ YOUR PICK" else ""}{if count > 0 then `  {count}` else ""}`
		end
	end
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
	hurt = make("Frame", { Name = "Hurt", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Kit.RED, BackgroundTransparency = 1, ZIndex = 0 }, gui)
end

local function notify(reason: string, value: any)
	if reason == "Bite" or reason == "Charge" then
		hurt.BackgroundTransparency = 0.55
		TweenService:Create(hurt, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
	end
	local words = RunText.Notices[reason]
	if not words then
		return
	end
	toastTurn += 1
	local turn = toastTurn
	toastTitle.Text, toastLine.Text, toastFace.BackgroundColor3 = words[1], if words[2]:find("%%") then words[2]:format(value) else words[2], Kit.Signal[words[3]]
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
		want = if phase == "Vote" then voteButtons.Return elseif phase == "Offer" then cards[1].item else nil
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
	drawOffers(phase)
	drawEnding(phase)
	focus(phase)
end
HudController.Draw = draw

-- G or down on the D-pad drops. 1 to 4 or the shoulder buttons choose a slot. Touch uses the slots and buttons on screen.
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
		pick(((Players.LocalPlayer:GetAttribute("Slot") or 1) - 1 + by) % RunConfig.HandSlots + 1)
	end
	bind("Drop", { Enum.KeyCode.G, Enum.KeyCode.DPadDown }, function()
		if State.get("Phase") == "Contract" and (Players.LocalPlayer:GetAttribute("Holding") or Players.LocalPlayer:GetAttribute("Carrying")) then
			drop()
		end
	end)
	for i, key in { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four } do
		bind(`Slot{i}`, { key }, function()
			pick(i)
		end)
	end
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
	buildOffers()
	buildEnding()
	buildToast()
	bindHands()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false) -- it listens to the same keys
	State.on({ "Phase", "EndsAt", "Job", "Target", "Soon", "Crew", "Items", "Risk", "Pot", "Depth", "Sheet", "Offers", "Ending" }, draw)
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
