--!strict
-- Every prompt in a run as a company tag with a keycap, after assets/previews/Concept_Prompt_Slots_A.jpg.
-- It only draws. The engine still decides which prompt shows and when it counts, and the server checks what it does.
-- The tags are on the screen and not in the world, so they stay sharp, never leave the screen and never lie on top of each other.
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
local Ui = require(Client:WaitForChild("Ui")) :: any

local Common = game:GetService("ReplicatedStorage"):WaitForChild("Common")
local Items = require(Common:WaitForChild("Items")) :: any
local Mutations = require(Common:WaitForChild("Mutations")) :: any
local Keys = require(Common:WaitForChild("Client"):WaitForChild("Keys"))
local RunConfig = require(game:GetService("ReplicatedStorage"):WaitForChild("Run"):WaitForChild("RunConfig"))

local PromptController = {}

local HIGH, KEY, LEFT = 60, 42, 84 -- height of the tag, size of the key, where the words start
local ACTION, OBJECT = 21, 14.5
local GAP = 8 -- between tags of one thing

type Card = { frame: Frame, scale: UIScale, wide: number, key: Hardware.Keycap, look: () -> (), stop: () -> () }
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
	Ui.make("UICorner", { CornerRadius = UDim.new(0, 6) }, face)
	Ui.make("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.72, 0.72, 0.72)), Rotation = 90 }, face)
	local with = UserInputService.PreferredInput
	local picture = if with == Enum.PreferredInput.Touch then "rbxasset://textures/ui/Controls/TouchTapIcon.png"
		elseif with == Enum.PreferredInput.Gamepad then UserInputService:GetImageForKeyCode(prompt.GamepadKeyCode)
		else ""
	if picture ~= "" then
		Ui.make("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(26, 28), BackgroundTransparency = 1, Image = picture, ImageColor3 = Kit.IVORY, ScaleType = Enum.ScaleType.Fit, ZIndex = 9 }, face)
		return
	end
	local letter = Keys.word(prompt.KeyboardKeyCode)
	Ui.make("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = letter:upper(), TextSize = if #letter > 5 then 10 elseif #letter > 2 then 13 elseif #letter > 1 then 18 else 25, TextColor3 = Kit.IVORY, FontFace = Kit.HEAVY, ZIndex = 9, AutoLocalize = false }, face)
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
	return Mutations.rich(look.name, kind, list, true) .. rest, Items.rarity(kind)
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

local function build(prompt: ProximityPrompt)
	local frame = Ui.make("Frame", { Name = "Prompt", AnchorPoint = Vector2.new(0.5, 1), BackgroundTransparency = 1, Visible = false }, gui)
	local scale = Ui.make("UIScale", {}, frame)
	local tag = Hardware.tag(frame, 0, 0, 0, HIGH, 15, 5, 2)
	tag.Size = UDim2.fromScale(1, 1)
	Hardware.string(tag, 15)
	Hardware.screw(tag, UDim2.new(1, -9, 0, 9), 8, 35)
	Hardware.screw(tag, UDim2.new(1, -9, 1, -9), 8, -50)
	local key = Hardware.keycap(tag, 29, 9, KEY, 5)
	local action = Kit.text(tag, "", LEFT, 8, 0, 26, ACTION, Kit.CHARCOAL)
	local object = Kit.text(tag, "", LEFT, 33, 0, 18, OBJECT, Kit.SLATE, nil, Kit.BOLD)
	action.ZIndex, object.ZIndex = 5, 5
	local pips = Ui.make("Frame", { Name = "Rarity", BackgroundTransparency = 1, ZIndex = 5 }, tag)

	local card: Card
	local stopped, turn = false, 0
	local function look()
		label(key.face, prompt)
		local first, second = prompt.ActionText:upper(), prompt.ObjectText
		turn += 1
		local mine = turn
		local rich, rarity = colours(prompt)
		local start = wide(first, Kit.HEAVY, ACTION)
		local room = math.max(start + (if rarity then 14 + rarity.rank * 11 else 0), wide(second, Kit.BOLD, OBJECT), 60) -- waits the first time
		if stopped or mine ~= turn then
			return
		end
		object.RichText = rich ~= nil
		action.Text, object.Text = first, rich or second
		pips:ClearAllChildren()
		if rarity then
			Hardware.pips(pips, LEFT + start + 11, 21, rarity.rank, Items.ink(rarity.color), 7)
		end
		action.Size, object.Size = UDim2.fromOffset(room + 6, 26), UDim2.fromOffset(room + 6, 18)
		action.Position = UDim2.fromOffset(LEFT, if second == "" then 17 else 8)
		card.wide = LEFT + room + 26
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

	local button = Ui.make("TextButton", { Name = "Press", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Selectable = false, ZIndex = 12, Visible = prompt.ClickablePrompt }, tag)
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
		end),
		prompt.TriggerEnded:Connect(function()
			key.press(false)
		end),
	}
	for _, name in { "ActionText", "ObjectText", "KeyboardKeyCode", "GamepadKeyCode" } do
		table.insert(links, prompt:GetPropertyChangedSignal(name):Connect(look))
	end
	card = {
		frame = frame, scale = scale, wide = 0, key = key, look = look,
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
				card.key.base.Position = UDim2.fromOffset(29, 1) -- the key drops into its place
				TweenService:Create(card.key.base, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(29, 9) }):Play()
			end
		end
	end
	for _, row in list do
		row.x = math.clamp(row.point.X, math.min(row.half + 28, room.X / 2), math.max(room.X - row.half - 10, room.X / 2))
		row.y = math.clamp(row.point.Y, room.Y * 0.32, room.Y * 0.74)
	end
	table.sort(list, function(a, b)
		return a.y > b.y
	end)
	for i, one in list do
		for j = 1, i - 1 do
			local other = list[j]
			if math.abs(one.x - other.x) < one.half + other.half + 6 and one.y > other.y - (HIGH + 14) * big then
				one.y = other.y - (HIGH + 14) * big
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
			if j < i and math.abs(row.x - other.x) < row.half + other.half + 6 and row.y < other.y + (HIGH + 14) * big then
				row.y = other.y + (HIGH + 14) * big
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
