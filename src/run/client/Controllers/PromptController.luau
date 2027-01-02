--!strict
-- Every prompt in a run is a glass lens that points at its thing, with the words on a streak of dark glass that fades away. No box anywhere
-- (Thac, 2 January 2027). Holding lights the ticks around the lens one by one. After assets/previews/Concept_Prompt_Lens_A.png.
-- It only draws. The engine still decides which prompt shows and when it counts, and the server checks what it does.
-- The prompts are on the screen and not in the world, so they stay sharp, never leave the screen and never lie on top of each other.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Hardware = require(Client:WaitForChild("Hardware"))
local Kit = require(Client:WaitForChild("Kit")) :: any
local Sticker = require(Client:WaitForChild("Sticker")) :: any
local Ui = require(Client:WaitForChild("Ui")) :: any

local Common = game:GetService("ReplicatedStorage"):WaitForChild("Common")
local Items = require(Common:WaitForChild("Items")) :: any
local Mutations = require(Common:WaitForChild("Mutations")) :: any
local Keys = require(Common:WaitForChild("Client"):WaitForChild("Keys"))
local RunConfig = require(game:GetService("ReplicatedStorage"):WaitForChild("Run"):WaitForChild("RunConfig"))

local PromptController = {}

local HIGH, LENS, MID, LEFT = 76, 44, Vector2.new(36, 35), 77 -- height of a prompt, the glass and its middle, where the words start
local TICKS, AWAY, TICK = 11, 31, Vector2.new(5, 9) -- like on a clock. The tail stands where the twelfth would be
local ACTION, OBJECT = 24, 14.5
local TURN = -3 -- the words lean like a label somebody stuck on
local GAP = 8 -- between prompts of one thing
-- What stands out has a colour of its own: the way home and what the contract is about. Loot has the colour of its rarity.
local TONES = { Return = Sticker.MINT, Catch = Sticker.SUN, Task = Sticker.SUN } :: { [string]: Color3 }

type Key = { base: Frame, face: Frame, pop: UIScale, paint: (Color3) -> (), fill: (number) -> (), press: (boolean) -> () }
type Card = { frame: Frame, scale: UIScale, streak: Frame, wide: number, key: Key, look: () -> (), stop: () -> () }
local gui: ScreenGui
local cards: { [ProximityPrompt]: Card } = {}

local function size(): number -- like the rest of the HUD: never too small for a thumb, larger on large screens
	local room = gui.AbsoluteSize
	return math.max(0.75, math.min(room.X / 830, room.Y / 345, math.clamp(room.Y / 660, 1, 1.5)))
end

local function wide(words: string, font: Font, px: number): number
	local ask = Instance.new("GetTextBoundsParams")
	ask.Text, ask.Font, ask.Size, ask.Width = words, font, px, 1000
	local ok, bounds = pcall(TextService.GetTextBoundsAsync, TextService, ask)
	return if ok then bounds.X else #words * px * 0.6
end

-- Letter, controller button or finger, whatever this player uses right now.
local function label(face: Frame, prompt: ProximityPrompt)
	face:ClearAllChildren()
	local with = UserInputService.PreferredInput
	if with == Enum.PreferredInput.Touch and Sticker.known("Use") then
		Sticker.icon(face, "Use", UDim2.fromScale(0.5, 0.5), 38, 9)
		return
	end
	local picture = if with == Enum.PreferredInput.Touch then "rbxasset://textures/ui/Controls/TouchTapIcon.png"
		elseif with == Enum.PreferredInput.Gamepad then UserInputService:GetImageForKeyCode(prompt.GamepadKeyCode)
		else ""
	if picture ~= "" then
		Ui.make("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(30, 30), BackgroundTransparency = 1, Image = picture, ImageColor3 = Kit.WHITE, ScaleType = Enum.ScaleType.Fit, ZIndex = 9 }, face)
		return
	end
	local letter = Keys.word(prompt.KeyboardKeyCode)
	Sticker.words(face, letter:upper(), 0, 0, LENS, LENS, if #letter > 5 then 9 elseif #letter > 2 then 13 elseif #letter > 1 then 18 else 28, Kit.WHITE, Enum.TextXAlignment.Center, 3, 0)
end

-- Loot has its name in the colour of its rarity. Everything else stays as it is written.
local function colours(prompt: ProximityPrompt): (string?, any)
	local on = prompt.Parent
	local kind = on and on:GetAttribute("Kind")
	local look = if type(kind) == "string" then RunConfig.Loot[kind] else nil
	if not on or not look then
		return nil, nil
	end
	local list = Mutations.clean(on:GetAttribute("Mutations"))
	local plain = Mutations.title(look.name, list)
	if prompt.ObjectText:sub(1, #plain) ~= plain then
		return nil, nil
	end
	local rest = prompt.ObjectText:sub(#plain + 1):gsub("[&<>]", { ["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;" })
	return Mutations.rich(look.name, kind, list) .. rest, Items.rarity(kind)
end

local function anchor(prompt: ProximityPrompt): Vector3?
	local on = prompt.Parent
	if not on or not on:IsDescendantOf(workspace) then
		return nil
	elseif on:IsA("Attachment") then
		return on.WorldPosition
	elseif on:IsA("Model") then
		local at, box = on:GetBoundingBox()
		return at.Position + Vector3.yAxis * math.min(box.Y / 2 + 0.4, 2.5)
	elseif on:IsA("BasePart") then -- above small things, so the tag does not hide them. In the middle of large ones.
		return on.Position + Vector3.yAxis * (if on.Size.Y < 4.5 then math.min(on.ExtentsSize.Y / 2 + 0.4, 2.5) else 0)
	end
	return nil
end

local function circle(parent: Instance, name: string, wide: number, color: Color3, clear: number, order: number): Frame
	local item = Ui.make("Frame", { Name = name, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(wide, wide), BackgroundColor3 = color, BackgroundTransparency = clear, ZIndex = order }, parent)
	Ui.make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, item)
	return item
end

local function see(...: number): NumberSequence -- pairs of a place and how much shows through there
	local points, list = {}, { ... }
	for i = 1, #list, 2 do
		table.insert(points, NumberSequenceKeypoint.new(list[i], list[i + 1]))
	end
	return NumberSequence.new(points)
end

-- Where tick i stands: the first one is left of the tail, then clockwise. away: from the middle of the lens.
local function spot(i: number, away: number): (UDim2, number)
	local turn = 180 + i * 30
	return UDim2.new(0.5, math.sin(math.rad(turn)) * away, 0.5, -math.cos(math.rad(turn)) * away), turn
end

local function tick(parent: Instance, i: number, away: number, color: Color3): Frame
	local at, turn = spot(i, away)
	local item = Ui.make("Frame", { Name = "Tick", AnchorPoint = Vector2.new(0.5, 0.5), Position = at, Size = UDim2.fromOffset(TICK.X, TICK.Y), Rotation = turn, BackgroundColor3 = color, ZIndex = 6 }, parent)
	Ui.make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, item)
	Ui.make("UIStroke", { Color = Sticker.NAVY, Thickness = 1.5 }, item)
	return item
end

-- The lens with its tail. Its ticks light up one after the other while it is held.
local function lens(parent: Instance): Key
	local base = Ui.make("Frame", { Name = "Key", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(MID.X, MID.Y), Size = UDim2.fromOffset(LENS, LENS), BackgroundTransparency = 1, ZIndex = 5 }, parent)
	local pop = Ui.make("UIScale", {}, base)
	for i, layer in { { 19, Sticker.NAVY }, { 14, Sticker.CREAM } } do -- a square on its corner. Only its lower half shows, so nothing of it is seen through the glass
		local tail = Ui.make("Frame", { Name = "Tail", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1, if i == 1 then 3 else 3.5), Size = UDim2.fromOffset(layer[1], layer[1]), Rotation = 45, BackgroundColor3 = layer[2], ZIndex = 5 + i }, base)
		Ui.make("UICorner", { CornerRadius = UDim.new(0, 2) }, tail)
		Ui.make("UIGradient", { Transparency = see(0, 1, 0.499, 1, 0.5, 0, 1, 0), Rotation = 45 }, tail)
	end
	local glass = circle(base, "Glass", LENS, Sticker.NAVY, 0.62, 5)
	Ui.make("UIStroke", { Color = Sticker.NAVY, Thickness = 5 }, glass)
	Ui.make("UIStroke", { Color = Sticker.CREAM, Thickness = 3 }, circle(base, "Rim", LENS, Sticker.CREAM, 1, 8))
	local shine = Ui.make("UIStroke", { Color = Kit.WHITE, Thickness = 3 }, circle(base, "Shine", LENS - 12, Kit.WHITE, 1, 8))
	Ui.make("UIGradient", { Transparency = see(0, 0.05, 0.16, 0.1, 0.26, 1, 1, 1), Rotation = 45 }, shine)
	local face = Ui.make("Frame", { Name = "Face", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 9 }, base)
	local ticks: { Frame } = {}
	for i = 1, TICKS do
		ticks[i] = tick(base, i, AWAY, Sticker.CREAM)
	end
	local tone, lit = Sticker.CREAM, 0
	local function paint()
		for i, item in ticks do
			local on = i <= lit
			item.BackgroundColor3 = if on then Sticker.SUN elseif lit > 0 then Sticker.GREY else tone
			item.Size = UDim2.fromOffset(TICK.X + (if on then 1.5 else 0), TICK.Y + (if on then 4 else 0))
			item.Position = spot(i, AWAY + (if on then 2 else 0))
		end
	end
	return {
		base = base, face = face, pop = pop,
		paint = function(color: Color3)
			tone = color
			paint()
		end,
		fill = function(share: number)
			local now = math.floor(share * TICKS + 0.5)
			if now ~= lit then
				lit = now
				paint()
			end
		end,
		press = function(down: boolean)
			pop.Scale = if down then 0.92 else 1
		end,
	}
end

-- Done: the ticks fly off and a check stands there for a moment.
local function burst(card: Card)
	local all = Ui.make("Frame", { Name = "Done", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(card.key.base.AbsolutePosition.X + card.key.base.AbsoluteSize.X / 2 - gui.AbsolutePosition.X, card.key.base.AbsolutePosition.Y + card.key.base.AbsoluteSize.Y / 2 - gui.AbsolutePosition.Y), Size = UDim2.fromOffset(LENS, LENS), BackgroundTransparency = 1, ZIndex = 20 }, gui)
	local scale = Ui.make("UIScale", { Scale = card.scale.Scale }, all)
	local quick = TweenInfo.new(0.34, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	local still = Ui.calm()
	for i = 1, if still then 0 else TICKS + 1 do
		local item = tick(all, i, AWAY, Sticker.MINT)
		local long = i % 2 == 0
		TweenService:Create(item, quick, { Position = spot(i, if long then 50 else 43), Size = UDim2.fromOffset(if long then 6 else 4, if long then 17 else 10) }):Play()
		task.delay(0.24, function()
			TweenService:Create(item, TweenInfo.new(0.14), { Size = UDim2.fromOffset(0, 0) }):Play()
		end)
	end
	for _, line in Hardware.icon(all, "Tick", UDim2.fromScale(0.5, 0.5), 38, Sticker.NAVY):GetChildren() do
		Ui.make("UIStroke", { Color = Sticker.NAVY, Thickness = 3 }, line)
	end
	Hardware.icon(all, "Tick", UDim2.fromScale(0.5, 0.5), 38, Sticker.MINT).ZIndex = 21
	if not still then
		scale.Scale *= 0.7
		TweenService:Create(scale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = card.scale.Scale }):Play()
	end
	card.key.face.Visible = false
	task.delay(0.42, function()
		all:Destroy()
		card.key.face.Visible = true
	end)
end

local function build(prompt: ProximityPrompt)
	local frame = Ui.make("Frame", { Name = "Prompt", AnchorPoint = Vector2.new(0.5, 1), BackgroundTransparency = 1, Visible = false }, gui)
	local scale = Ui.make("UIScale", {}, frame)
	local streak = Ui.make("Frame", { Name = "Streak", Position = UDim2.fromOffset(MID.X, MID.Y - 23), Rotation = TURN, BackgroundColor3 = Sticker.NAVY }, frame)
	Ui.make("UIGradient", { Transparency = see(0, 0.9, 0.12, 0.42, 0.55, 0.5, 1, 1) }, streak)
	for _, low in { 0, 1 } do
		local line = Ui.make("Frame", { Name = "Line", Position = UDim2.fromScale(0, low), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Sticker.CREAM }, streak)
		Ui.make("UIGradient", { Transparency = see(0, 1, 0.15, 1, 0.3, 0.55, 1, 1) }, line)
	end
	local key = lens(frame)
	local from = LEFT - MID.X
	local action = Sticker.words(streak, "", from, 17, 0, 28, ACTION, Kit.WHITE, nil, 3, 0)
	local object = Kit.text(streak, "", from, 2, 0, 18, OBJECT, Sticker.CREAM, nil, Kit.PLAIN)
	Ui.make("UIStroke", { Color = Sticker.NAVY, Thickness = 2, LineJoinMode = Enum.LineJoinMode.Round }, object)
	action.base.ZIndex, object.ZIndex = 5, 6
	local pips = Ui.make("Frame", { Name = "Rarity", BackgroundTransparency = 1, ZIndex = 6 }, streak)

	local card: Card
	local stopped, turn = false, 0
	local function look()
		label(key.face, prompt)
		local first, second = prompt.ActionText:upper(), prompt.ObjectText
		turn += 1
		local mine = turn
		local rich, rarity = colours(prompt)
		local start = wide(second, Kit.PLAIN, OBJECT)
		local room = math.max(start + (if rarity then 14 + rarity.rank * 11 else 0), wide(first, Kit.COMIC, ACTION), 50) -- waits the first time
		if stopped or mine ~= turn then
			return
		end
		object.RichText = rich ~= nil
		action.set(first)
		object.Text = rich or second
		key.paint(if rarity then rarity.color else TONES[prompt.Name] or Sticker.CREAM)
		pips:ClearAllChildren()
		if rarity then
			Hardware.pips(pips, from + start + 9, 11, rarity.rank, rarity.color, 7)
		end
		action.base.Size, object.Size = UDim2.fromOffset(room + 6, 28), UDim2.fromOffset(room + 6, 18)
		action.base.Position = UDim2.fromOffset(from, if second == "" then 9 else 17)
		streak.Size = UDim2.fromOffset(from + room + 44, 46) -- the last part has faded away
		card.wide = LEFT + room + 12
		frame.Size = UDim2.fromOffset(card.wide, HIGH)
	end

	local progress = Instance.new("NumberValue")
	progress.Changed:Connect(key.fill)
	local filling: Tween?
	local function run(to: number, seconds: number)
		if filling then
			filling:Cancel()
		end
		filling = TweenService:Create(progress, TweenInfo.new(seconds, Enum.EasingStyle.Linear), { Value = to });
		(filling :: Tween):Play()
	end

	local button = Ui.make("TextButton", { Name = "Press", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Selectable = false, ZIndex = 12, Visible = prompt.ClickablePrompt }, frame)
	local held = false
	local function release()
		if held then
			held = false
			key.press(false)
			prompt:InputHoldEnd()
		end
	end
	local function pointer(input: InputObject): boolean
		return input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1
	end
	button.InputBegan:Connect(function(input)
		if pointer(input) and input.UserInputState == Enum.UserInputState.Begin then
			held = true
			key.press(true)
			prompt:InputHoldBegin()
		end
	end)
	button.InputEnded:Connect(function(input)
		if pointer(input) then
			release()
		end
	end)

	local links = {
		prompt.PromptButtonHoldBegan:Connect(function()
			key.press(true)
			run(1, prompt.HoldDuration)
		end),
		prompt.PromptButtonHoldEnded:Connect(function()
			key.press(false)
			run(0, 0.12)
		end),
		prompt.Triggered:Connect(function()
			key.press(true)
			burst(card)
		end),
		prompt.TriggerEnded:Connect(function()
			key.press(false)
		end),
	}
	for _, name in { "ActionText", "ObjectText", "KeyboardKeyCode", "GamepadKeyCode" } do
		table.insert(links, prompt:GetPropertyChangedSignal(name):Connect(look))
	end
	card = {
		frame = frame, scale = scale, streak = streak, wide = 0, key = key, look = look,
		stop = function()
			stopped = true
			release()
			for _, link in links do
				link:Disconnect()
			end
			if filling then
				filling:Cancel()
			end
			progress:Destroy()
			frame:Destroy()
		end,
	}
	cards[prompt] = card
	look()
end

local function hide(prompt: ProximityPrompt)
	local card = cards[prompt]
	if card then
		cards[prompt] = nil
		card.stop()
	end
end

-- Follows the things in the world. Several tags of one thing stand side by side, such as the numbers of a safe. Tags that would overlap
-- move up, the ones lower on the screen stay. Then whatever would be behind a board of the HUD moves down, below it. Such boards have the
-- tag HudBoard.
local function floor(row: any, high: number): number
	return Ui.below(gui, row.x, row.half, row.y, high)
end

local function place()
	local camera = workspace.CurrentCamera
	if not next(cards) or not camera then
		return
	end
	local big, room = size(), gui.AbsoluteSize
	local list, rows = {} :: { any }, {} :: { [Instance]: any }
	for prompt, card in cards do
		local at, on = anchor(prompt), prompt.Parent
		local point, seen = Vector3.zero, false
		if at then
			point, seen = camera:WorldToViewportPoint(at)
		end
		local fresh = not card.frame.Visible
		card.frame.Visible = seen and card.wide > 0
		if card.frame.Visible and on then
			card.scale.Scale = big
			local row = rows[on]
			if row and row.half * 2 + card.wide * big < room.X - 50 then
				row.half += (card.wide * big + GAP) / 2
				table.insert(row.tags, { card = card, order = prompt.UIOffset.Y })
			else
				row = { tags = { { card = card, order = prompt.UIOffset.Y } }, half = card.wide * big / 2, point = point } :: any
				rows[on] = row
				table.insert(list, row)
			end
			if fresh and not Ui.calm() then
				card.key.pop.Scale = 0.55 -- the lens pops up and the streak shoots out from behind it
				TweenService:Create(card.key.pop, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
				local rest = card.streak.Position
				card.streak.Position = rest - UDim2.fromOffset(26, 0)
				TweenService:Create(card.streak, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = rest }):Play()
			end
		end
	end
	for _, row in list do
		local tip = if #row.tags == 1 then row.half - MID.X * big else 0 -- the tail of a single one points at its thing
		row.x = math.clamp(row.point.X + tip, math.min(row.half + 28, room.X / 2), math.max(room.X - row.half - 10, room.X / 2))
		row.y = math.clamp(row.point.Y, room.Y * 0.32, room.Y * 0.74)
	end
	table.sort(list, function(a, b)
		return a.y > b.y
	end)
	for i, one in list do
		for j = 1, i - 1 do
			local other = list[j]
			if math.abs(one.x - other.x) < one.half + other.half + 6 and one.y > other.y - (HIGH + 4) * big then
				one.y = other.y - (HIGH + 4) * big
			end
		end
	end
	table.sort(list, function(a, b)
		return a.y < b.y
	end)
	for i, row in list do
		for j = 1, i do -- twice over, because a board can be right below another one
			row.y = floor(row, HIGH * big)
			local other = list[j]
			if j < i and math.abs(row.x - other.x) < row.half + other.half + 6 and row.y < other.y + (HIGH + 4) * big then
				row.y = other.y + (HIGH + 4) * big
			end
		end
		row.y = floor(row, HIGH * big)
		table.sort(row.tags, function(a, b)
			return a.order < b.order
		end)
		local x = row.x - row.half
		for _, one in row.tags do
			local across = one.card.wide * big
			one.card.frame.Position = UDim2.fromOffset(x + across / 2, row.y)
			x += across + GAP
		end
	end
end

-- Loot has an outline, but only close by, so that people have to look for it.
local function outlines()
	while true do
		local eye = workspace.CurrentCamera.CFrame.Position
		for _, glow in CollectionService:GetTagged("LootGlow") do
			local body = glow.Parent
			if glow:IsA("Highlight") and body and body:IsA("BasePart") then
				local reach = if body:GetAttribute("Offer") then RunConfig.LabelReach.Offer else RunConfig.LabelReach.Loot
				glow.Enabled = (body.Position - eye).Magnitude < reach
			end
		end
		task.wait(0.25)
	end
end

-- Prompts that are only there for whoever has something, such as full arms, or for whoever does not. The server checks it once more.
local function needs()
	local me = Players.LocalPlayer
	local function look(item: Instance)
		local name = item:GetAttribute("Needs")
		if item:IsA("ProximityPrompt") and type(name) == "string" then
			local has, value = me:GetAttribute((string.gsub(name, "^-", ""))), item:GetAttribute("NeedsValue")
			local fits = if string.sub(name, 1, 1) == "-" then has == nil else has ~= nil and (value == nil or has == value)
			item.Enabled = fits and item:GetAttribute("On") ~= false
		end
	end
	local function add(item: Instance)
		look(item)
		for _, signal in { item:GetAttributeChangedSignal("On"), (item :: any):GetPropertyChangedSignal("Enabled") } do -- On is what the server says, in whatever order the two arrive
			signal:Connect(function()
				look(item)
			end)
		end
	end
	CollectionService:GetInstanceAddedSignal("NeedsPrompt"):Connect(add)
	me.AttributeChanged:Connect(function(name)
		for _, item in CollectionService:GetTagged("NeedsPrompt") do
			local needs = item:GetAttribute("Needs")
			if needs == name or needs == `-{name}` then
				look(item)
			end
		end
	end)
	for _, item in CollectionService:GetTagged("NeedsPrompt") do
		add(item)
	end
end

function PromptController.Start()
	task.spawn(outlines)
	needs()
	gui = Kit.gui("RunPrompts", 4) -- over the slits of a locker, under the rest of the HUD
	gui.IgnoreGuiInset = true
	local function ours(item: Instance)
		if item:IsA("ProximityPrompt") then
			item.Style = Enum.ProximityPromptStyle.Custom
		end
	end
	workspace.DescendantAdded:Connect(ours)
	for _, item in workspace:GetDescendants() do
		ours(item)
	end
	Keys.prompts()
	ProximityPromptService.PromptShown:Connect(function(prompt)
		hide(prompt)
		build(prompt)
	end)
	ProximityPromptService.PromptHidden:Connect(hide)
	workspace.DescendantRemoving:Connect(function(item)
		if item:IsA("ProximityPrompt") then
			hide(item)
		end
	end)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		for _, card in cards do
			card.look()
		end
	end)
	RunService.PreRender:Connect(place)
end

return PromptController
