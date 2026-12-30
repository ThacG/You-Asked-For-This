--!strict
-- The buyer: the sell screen, after assets/previews/Concept_Storage_A.png and Concept_Buyer_A.png, and the raccoon behind the counter.
-- Left the crate with everything you brought home, right the receipt that writes itself. Nothing is sold before the server says so.
local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Client = script.Parent.Parent
local Hardware = require(Client:WaitForChild("Hardware"))
local Kit = require(Client:WaitForChild("Kit"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Ui = require(Client:WaitForChild("Ui"))
local Mutations = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Mutations")) :: any
local PartyText = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("PartyText"))
local RunConfig = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunConfig"))
local RunText = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunText"))

type Kept = { i: number, k: string, v: number, m: { string }? }
local StallController = {}
local WORDS = PartyText.Buyer
local WIDE, HIGH = 800, 345
local COLUMNS, ROWS = 5, 3
local PAGE = COLUMNS * ROWS
local LINES = 6 -- on the receipt, the last one gathers the rest
local INK, FADED = Hardware.INK, Color3.fromHex("6B6455")

local remote: RemoteEvent
local panel: Frame, title: TextLabel, hint: TextLabel, pages: TextLabel, total: TextLabel, purse: TextLabel
local all: TextButton, sell: TextButton, turnBack: TextButton, turnOn: TextButton
local cells: { { bay: Hardware.Bay, lamp: Hardware.Lamp } } = {}
local rows: { { name: TextLabel, price: TextLabel } } = {}
local stash: { Kept } = {}
local picked: { [number]: boolean } = {}
local coins, page, waiting = 0, 1, false
local note, pointed = WORDS.hint, 0 -- what the paper at the bottom says, and the compartment somebody points at
local openedAt = Vector3.zero
local nod = -10 -- when the raccoon last bought something
local context = Instance.new("InputContext")

local function root(): BasePart?
	local character = Players.LocalPlayer.Character
	return if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
end

-- A kind from an older version of the game still has a price, but maybe no model any more.
local function kindOf(thing: Kept): string
	return if RunConfig.Loot[thing.k] then thing.k else "Parcel"
end

local function odd(thing: Kept): { string }
	return Mutations.clean(thing.m)
end

local function receipt(): (number, number)
	local sum, count = 0, 0
	local order: { string } = {}
	local groups: { [string]: { n: number, v: number, rich: string } } = {}
	for _, thing in stash do
		if picked[thing.i] then
			sum += thing.v
			count += 1
			local kind = kindOf(thing)
			local name = Mutations.title(RunConfig.Loot[kind].name, odd(thing))
			local group = groups[name]
			if not group then
				group = { n = 0, v = 0, rich = Mutations.rich(RunConfig.Loot[kind].name, kind, odd(thing), true) }
				groups[name] = group
				table.insert(order, name)
			end
			group.n += 1
			group.v += thing.v
		end
	end
	for i, row in rows do
		local name = order[i]
		row.name.Text, row.price.Text = "", ""
		if name and i == LINES and #order > LINES then
			local rest = 0
			for j = i, #order do
				rest += groups[order[j]].v
			end
			row.name.Text, row.price.Text = WORDS.more:format(#order - i + 1), RunText.money(rest)
		elseif name then
			local group = groups[name]
			row.name.Text, row.price.Text = if group.n > 1 then `{group.n}× {group.rich}` else group.rich, RunText.money(group.v)
		end
	end
	if count == 0 then
		rows[1].name.Text = if #stash == 0 then WORDS.empty else WORDS.pick
	end
	return sum, count
end

local function draw()
	local last = math.max(1, math.ceil(#stash / PAGE))
	page = math.clamp(page, 1, last)
	for i, cell in cells do
		local thing = stash[(page - 1) * PAGE + i]
		cell.bay.set(if thing then kindOf(thing) else nil, if thing then thing.v else nil, nil, if thing then odd(thing) else nil)
		local on = thing ~= nil and picked[thing.i] == true
		cell.bay.mark(on)
		cell.lamp.base.Visible = on
	end
	local over = stash[(page - 1) * PAGE + pointed]
	hint.Text = if pointed > 0 and over then Hardware.about(kindOf(over), odd(over)) else note
	local sum, count = receipt()
	title.Text = `{WORDS.crate}  {#stash}`
	pages.Text = `{page}/{last}`
	for _, button in { turnBack, turnOn } do
		(button.Parent :: Frame).Visible = last > 1
	end
	pages.Visible = last > 1
	total.Text, purse.Text = RunText.money(sum), WORDS.purse:format(RunText.money(coins))
	sell.Text = if waiting then WORDS.busy else WORDS.sell
	sell.TextTransparency = if count > 0 and not waiting then 0 else 0.55
	all.Text = if #stash > 0 and count == #stash then WORDS.none else WORDS.all
	all.TextTransparency = if #stash > 0 then 0 else 0.55
end

local function set(on: boolean)
	panel.Visible, context.Enabled = on, on
	ProximityPromptService.Enabled = not on -- no labels behind the screen
	if on then
		local body = root()
		openedAt = if body then body.Position else Vector3.zero
		table.clear(picked)
		page, waiting, pointed = 1, false, 0
		note = WORDS.hint
		draw()
	end
end

local function build(gui: ScreenGui)
	panel = Ui.make("Frame", { Name = "Buyer", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(WIDE, HIGH), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, panel)
	Hardware.steel(panel, 3, 8, WIDE - 6, HIGH - 20, 14)

	local crate, label = Hardware.crate(panel, "Stash", 22, 32, 476, 282, Kit.MINT)
	title = label
	for i = 1, PAGE do
		local bay = Hardware.bay(crate, `Thing{i}`, 80, function()
			local thing = stash[(page - 1) * PAGE + i]
			if thing and not waiting then
				picked[thing.i] = if picked[thing.i] then nil else true
				draw()
			end
		end, 64)
		bay.base.Position, bay.base.ZIndex = UDim2.fromOffset(22 + (i - 1) % COLUMNS * 88, 25 + (i - 1) // COLUMNS * 69), 3
		local lamp = Hardware.lamp(bay.base, UDim2.fromOffset(11, 11), 22, 8)
		lamp.set(Kit.YELLOW, "Tick")
		lamp.base.Visible = false
		cells[i] = { bay = bay, lamp = lamp }
		for event, on in { MouseEnter = true, MouseLeave = false, SelectionGained = true, SelectionLost = false } do
			(bay.face :: any)[event]:Connect(function()
				if on then
					pointed = i
				elseif pointed == i then
					pointed = 0
				end
				if panel.Visible then
					draw()
				end
			end)
		end
	end
	local function turn(words: string, x: number, step: number): TextButton
		local button = Kit.button(crate, words, x, 231, 54, 38, Kit.IVORY, INK, 24, function()
			page += step
			draw()
		end);
		(button.Parent :: Frame).ZIndex = 3
		return button
	end
	turnBack, turnOn = turn("‹", 22, -1), turn("›", 142, 1)
	pages = Kit.text(crate, "", 80, 231, 58, 32, 19, INK, Enum.TextXAlignment.Center)
	pages.ZIndex = 3
	all = Kit.button(crate, WORDS.all, 292, 231, 162, 38, Kit.YELLOW, INK, 18, function()
		local every = true
		for _, thing in stash do
			every = every and picked[thing.i] == true
		end
		table.clear(picked)
		for _, thing in stash do
			picked[thing.i] = if every then nil else true
		end
		draw()
	end);
	(all.Parent :: Frame).ZIndex = 3

	local paper = Hardware.paper(panel, 520, 26, 252, 226, 14)
	paper.ZIndex = 3
	Hardware.clip(panel, 646, 26, 70)
	local head = Kit.text(paper, WORDS.receipt, 16, 14, 220, 24, 20, INK, Enum.TextXAlignment.Center)
	local function rule(y: number)
		for i = 0, 17 do
			Kit.box(paper, 17 + i * 12.3, y, 7, 2, FADED).ZIndex = 5
		end
	end
	rule(43)
	for i = 1, LINES do
		local y = 51 + (i - 1) * 20
		local name = Kit.text(paper, "", 16, y, 164, 19, 14, INK, nil, Kit.BOLD)
		local price = Kit.text(paper, "", 180, y, 56, 19, 14, INK, Enum.TextXAlignment.Right, Kit.BOLD)
		name.ZIndex, price.ZIndex, name.RichText = 5, 5, true
		rows[i] = { name = name, price = price }
	end
	rule(177)
	local word = Kit.text(paper, WORDS.total, 16, 184, 90, 30, 22, INK)
	total = Kit.text(paper, "", 106, 184, 130, 30, 27, Color3.fromHex("17694A"), Enum.TextXAlignment.Right)
	for _, item in { head, word, total } do
		item.ZIndex = 5
	end
	sell = Kit.button(panel, WORDS.sell, 520, 262, 252, 52, Kit.MINT, INK, 27, function()
		local list = {}
		for _, thing in stash do
			if picked[thing.i] then
				table.insert(list, thing.i)
			end
		end
		if #list > 0 and not waiting then
			waiting = true
			draw()
			remote:FireServer("Sell", list)
			task.delay(12, function() -- never stay stuck when no answer comes
				if waiting then
					waiting = false
					draw()
				end
			end)
		end
	end);
	(sell.Parent :: Frame).ZIndex = 4

	local paperNote = Hardware.paper(panel, WIDE / 2 - 310, HIGH - 30, 620, 27)
	paperNote.ZIndex = 5
	for i, x in { 12, 608 } do
		Hardware.screw(paperNote, UDim2.fromOffset(x, 13), 8, i * 40, 5)
	end
	hint = Kit.text(paperNote, "", 22, 0, 450, 27, 15, INK, nil, Kit.BOLD)
	purse = Kit.text(paperNote, "", 472, 0, 126, 27, 15, Color3.fromHex("17694A"), Enum.TextXAlignment.Right)
	hint.ZIndex, purse.ZIndex, hint.RichText = 5, 5, true
	local close = Hardware.round(panel, "Close", "Cross", 58, function()
		set(false)
	end)
	close.base.Position, close.base.ZIndex, close.label.TextSize = UDim2.fromOffset(WIDE - 20, 24), 6, 12
	close.face.Selectable = true

	context.Name, context.Priority, context.Sink, context.Enabled = "Buyer", 2000, true, false
	local back, binding = Instance.new("InputAction"), Instance.new("InputBinding")
	back.Name, back.Type, binding.KeyCode = "Close", Enum.InputActionType.Bool, Enum.KeyCode.ButtonB
	binding.Parent, back.Parent, context.Parent = back, context, gui
	back.Pressed:Connect(function()
		set(false)
	end)
	Ui.focus(panel, function()
		return if #stash > 0 then cells[1].bay.face else close.face
	end)
end

-- The raccoon breathes, looks at whoever comes close and nods when it has bought something.
local function keeper()
	local parts: { [string]: { model: PVInstance, home: CFrame, pivot: CFrame } } = {}
	local PIVOTS = { BuyerBody = Vector3.zero, BuyerHead = Vector3.new(3.1, 6.2, 0.4), BuyerArm = Vector3.new(1.4, 5.6, 0.5) } :: { [string]: Vector3 }
	local function add(item: Instance)
		if item:IsA("Model") and PIVOTS[item.Name] then
			parts[item.Name] = { model = item, home = item:GetPivot(), pivot = CFrame.new(PIVOTS[item.Name] * item:GetScale()) }
		end
	end
	for _, item in CollectionService:GetTagged("BuyerKeeper") do
		add(item)
	end
	CollectionService:GetInstanceAddedSignal("BuyerKeeper"):Connect(add)
	local turn, tilt = 0, 0
	RunService.PreRender:Connect(function(dt)
		local head, camera = parts.BuyerHead, workspace.CurrentCamera
		if not head or not camera or (head.home.Position - camera.CFrame.Position).Magnitude > 150 then
			return
		end
		local still = GuiService.ReducedMotionEnabled
		local now = os.clock()
		local goalTurn, goalTilt = 0, 0
		local body = root()
		if body then
			local to = (head.home * head.pivot):PointToObjectSpace(body.Position + Vector3.yAxis * 1.5)
			if to.Magnitude < 45 and to.Z > 0 then
				goalTurn, goalTilt = math.clamp(math.atan2(to.X, to.Z), -0.75, 0.75), math.clamp(-math.atan2(to.Y, math.max(to.Z, 4)), -0.2, 0.3)
			end
		end
		local ease = 1 - math.exp(-5 * dt)
		turn += (goalTurn - turn) * ease
		tilt += (goalTilt - tilt) * ease
		local breath = if still then 0 else math.sin(now * 1.7)
		local since = now - nod
		local dip = if since < 0.9 and not still then math.sin(since / 0.9 * math.pi * 2) ^ 2 * 0.28 else 0
		local pose: { [string]: CFrame } = {
			BuyerBody = CFrame.new(0, breath * 0.03, 0),
			BuyerHead = CFrame.new(0, breath * 0.05, 0) * CFrame.Angles(tilt + dip, turn, breath * 0.012),
			BuyerArm = CFrame.new(0, breath * 0.04, 0) * CFrame.Angles(breath * 0.025 - dip * 0.6, 0, 0),
		}
		for name, part in parts do
			part.model:PivotTo(part.home * part.pivot * pose[name] * part.pivot:Inverse())
		end
	end)
end

function StallController.Start()
	remote = ReplicatedStorage:WaitForChild("Stall") :: RemoteEvent
	build(Kit.gui("BuyerUI", 7))
	remote.OnClientEvent:Connect(function(what: string, list: { Kept }?, money: number?, earned: number?, count: number?)
		if what == "Failed" then
			waiting = false
			note = WORDS.failed
			draw()
			return
		end
		stash, coins = list or {}, money or 0
		if what == "Open" then
			set(not panel.Visible)
		elseif what == "Sold" then
			waiting = false
			table.clear(picked)
			if earned and count and count > 0 then
				note = WORDS.sold:format(count, RunText.money(earned))
				nod = os.clock()
				Sfx.play("CoinJingle", 0.7)
			end
			draw()
		end
	end)
	Ui.freeMouse("BuyerPointer", function()
		return panel.Visible
	end)
	task.spawn(keeper)
	while true do
		local body = root()
		if panel.Visible and (not body or (body.Position - openedAt).Magnitude > 7) then
			set(false)
		end
		task.wait(0.25)
	end
end

return StallController
