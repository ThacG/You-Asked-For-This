--!strict
-- How the loading screen looks: a random background, our icon, the title, a segmented bar, a hint line and Skip.
-- Everything except the background picture is real UI. Sizes are pixels of a 1672 x 941 design, scaled to the screen.
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Art = require(script.Parent:WaitForChild("Art"))
local Hints = require(script.Parent:WaitForChild("Hints")) :: { string }

local WIDE, TALL = 1672, 941
local ACROSS, DOWN = 4, 3 -- tiles of a background, see scripts/art/loading.py
local HINT_TIME, FADE = 5, 0.5
local NAVY, WHITE, YELLOW, LIME, RED = Color3.fromHex("0B0F2A"), Color3.new(1, 1, 1), Color3.fromHex("FFC21A"), Color3.fromHex("A8F000"), Color3.fromHex("E3182A")
local COMIC = Font.new("rbxasset://fonts/families/LuckiestGuy.json")
local PLAIN = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.ExtraBold)

local Screen = {}

export type Handle = { progress: (number) -> (), files: (number, number) -> (), full: () -> (), painted: () -> boolean, allowSkip: (() -> ()) -> (), close: ((() -> ())?) -> () }

local function make(class: string, props: { [string]: any }, parent: Instance): any
	local item = Instance.new(class) :: any
	if item:IsA("GuiObject") then
		item.BorderSizePixel = 0
	end
	for key, value in props do
		item[key] = value
	end
	item.Parent = parent
	return item
end

local function round(item: Instance, px: number)
	make("UICorner", { CornerRadius = UDim.new(0, px) }, item)
end

local function commas(n: number): string
	return (string.gsub(string.reverse((string.gsub(string.reverse(tostring(n)), "(%d%d%d)", "%1,"))), "^,", ""))
end

-- One word of the title: a white edge, a thick navy body that drops down to the left, and the letters on top.
local function word(parent: Instance, text: string, x: number, y: number, size: number, color: Color3)
	local function layer(dx: number, dy: number, ink: Color3, edge: number, z: number)
		local label = make("TextLabel", {
			AnchorPoint = Vector2.one / 2, Position = UDim2.fromOffset(x + dx, y + dy), Size = UDim2.fromOffset(600, size), BackgroundTransparency = 1,
			Text = text, TextSize = size, TextColor3 = ink, FontFace = COMIC, ZIndex = z,
		}, parent)
		if edge > 0 then
			make("UIStroke", { Color = ink, Thickness = edge, LineJoinMode = Enum.LineJoinMode.Round }, label)
		end
	end
	layer(-5, 9, WHITE, 25, 1)
	layer(-9, 14, NAVY, 15, 2)
	layer(-4, 6, NAVY, 15, 2)
	layer(0, 0, NAVY, 14, 3)
	layer(0, 0, color, 0, 4)
end

function Screen.show(): Handle
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local random = Random.new()
	local gui = make("ScreenGui", { Name = "Loading", DisplayOrder = 1000, ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.None, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, playerGui)
	-- Text and buttons keep clear of notches and rounded corners. The picture fills the whole screen.
	local safe = make("ScreenGui", { Name = "LoadingInfo", DisplayOrder = 1001, ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, playerGui)
	local closed = false
	task.spawn(function() -- Roblox may not know this wish yet in the first moments, so it is asked until it does
		while not closed and not pcall(StarterGui.SetCore, StarterGui, "TopbarEnabled", false) do
			task.wait(0.1)
		end
	end)
	-- The first person and shift lock hold the mouse in the middle, again in every frame. Skip needs it, so this runs after every camera.
	RunService:BindToRenderStep("LoadingPointer", Enum.RenderPriority.Last.Value, function()
		UserInputService.MouseBehavior, UserInputService.MouseIconEnabled = Enum.MouseBehavior.Default, true
	end)

	local back = make("Frame", { Name = "Backdrop", Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, Active = true, ClipsDescendants = true }, gui)
	make("UIGradient", { Rotation = 12, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, RED), ColorSequenceKeypoint.new(0.37, RED), ColorSequenceKeypoint.new(0.375, NAVY), ColorSequenceKeypoint.new(1, Color3.fromHex("2A3F77")) }) }, back)
	-- Roblox keeps at most 1024 pixels a side. So a 4K picture comes as twelve tiles, over a small copy that shows first and hides the seams.
	local art = Art.Backgrounds[random:NextInteger(1, #Art.Backgrounds)]
	local picture = make("ImageLabel", { Name = "Picture", BackgroundTransparency = 1, Image = art.small, ImageTransparency = 1 }, back)
	local tiles: { any } = {}
	for i, id in art.tiles do
		tiles[i] = make("ImageLabel", { Name = `Tile{i}`, BackgroundTransparency = 1, Image = id, ImageTransparency = 1, Position = UDim2.fromScale((i - 1) % ACROSS / ACROSS, (i - 1) // ACROSS / DOWN), Size = UDim2.fromScale(1 / ACROSS, 1 / DOWN) }, picture)
	end
	local shade = make("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0.24), BackgroundColor3 = NAVY }, back)
	make("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.6, 0.25), NumberSequenceKeypoint.new(1, 0.05) }) }, shade)

	local scales: { UIScale } = {}
	local function group(name: string, anchor: Vector2, at: UDim2, w: number, h: number): Frame
		local item = make("Frame", { Name = name, AnchorPoint = anchor, Position = at, Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1 }, safe)
		table.insert(scales, make("UIScale", {}, item))
		return item
	end

	local badge = group("Icon", Vector2.zero, UDim2.fromOffset(16, 14), 88, 88)
	round(make("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, Image = Art.Icon }, badge), 14)

	local title = group("Title", Vector2.new(0.5, 0.5), UDim2.new(), 540, 540)
	title.Rotation = -11
	word(title, "YOU", 275, 70, 142, WHITE)
	word(title, "ASKED", 270, 205, 176, YELLOW)
	word(title, "FOR", 275, 320, 112, WHITE)
	word(title, "THIS!", 280, 440, 184, YELLOW)

	local status = group("Status", Vector2.new(0, 1), UDim2.new(0, 28, 1, -122), 486, 92)
	local percent = make("TextLabel", { Name = "Percent", Position = UDim2.fromOffset(6, 0), Size = UDim2.fromOffset(470, 44), BackgroundTransparency = 1, Text = "Loading 0%", TextSize = 34, TextColor3 = WHITE, FontFace = PLAIN, TextXAlignment = Enum.TextXAlignment.Left }, status)
	make("UIStroke", { Color = NAVY, Thickness = 3 }, percent)
	local counter = make("TextLabel", { Name = "Files", Position = UDim2.fromOffset(6, 4), Size = UDim2.fromOffset(470, 40), BackgroundTransparency = 1, Text = "", TextSize = 25, TextColor3 = WHITE, FontFace = PLAIN, TextXAlignment = Enum.TextXAlignment.Right }, status)
	make("UIStroke", { Color = NAVY, Thickness = 3 }, counter)
	local bar = make("Frame", { Name = "Bar", Position = UDim2.fromOffset(4, 50), Size = UDim2.fromOffset(478, 34), BackgroundColor3 = Color3.fromHex("0A0D18") }, status)
	round(bar, 17)
	make("UIStroke", { Color = WHITE, Thickness = 4 }, bar)
	local cells: { Frame } = {}
	for i = 1, 10 do
		local cell = make("Frame", { Position = UDim2.fromOffset(6 + (i - 1) * 46.8, 5), Size = UDim2.fromOffset(44, 24), BackgroundColor3 = Color3.fromHex("262B3C"), ClipsDescendants = true }, bar)
		local fill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE }, cell)
		make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromHex("C8FF2E"), LIME) }, fill)
		if i == 1 or i == 10 then
			round(cell, 10)
			round(fill, 10)
		end
		cells[i] = fill
	end

	local skip = group("SkipArea", Vector2.one, UDim2.new(1, -20, 1, -24), 206, 76)
	round(make("Frame", { Position = UDim2.fromOffset(0, 7), Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new() }, skip), 20)
	local button = make("TextButton", { Name = "Skip", Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, Text = "Skip  »", TextSize = 36, TextColor3 = Color3.fromHex("16181F"), FontFace = PLAIN, AutoButtonColor = false, Active = false, Selectable = false }, skip)
	round(button, 20)
	make("UIStroke", { Color = Color3.fromHex("16181F"), Thickness = 4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, button)
	button.TextTransparency, button.BackgroundTransparency = 0.6, 0.35

	-- Two labels take turns, so one line fades out while the next fades in.
	local hints: { any } = {}
	for i = 1, 2 do
		local label = make("TextLabel", { Name = `Hint{i}`, AnchorPoint = Vector2.new(0.5, 1), BackgroundTransparency = 1, Text = "", TextColor3 = WHITE, FontFace = PLAIN, TextWrapped = true, TextTransparency = 1, TextYAlignment = Enum.TextYAlignment.Center }, safe)
		hints[i] = { label = label, stroke = make("UIStroke", { Color = NAVY, Thickness = 2.5, Transparency = 1 }, label) }
	end
	local order = table.clone(Hints)
	random:Shuffle(order)
	local turn = 0
	local function nextHint()
		turn += 1
		local fade = TweenInfo.new(FADE)
		for i, hint in hints do
			local on = i == turn % 2 + 1
			if on then
				hint.label.Text = order[(turn - 1) % #order + 1]
			end
			TweenService:Create(hint.label, fade, { TextTransparency = if on then 0 else 1 }):Play()
			TweenService:Create(hint.stroke, fade, { Transparency = if on then 0.2 else 1 }):Play()
		end
	end

	local function layout()
		local full, room = gui.AbsoluteSize, safe.AbsoluteSize
		if full.X < 1 or full.Y < 1 then
			return
		end
		-- Cover the screen. On narrow screens keep more of the left side, where the title goes.
		local cover = math.max(full.X / WIDE, full.Y / TALL)
		picture.Size = UDim2.fromOffset(WIDE * cover, TALL * cover)
		picture.Position = UDim2.fromOffset((full.X - WIDE * cover) * 0.2, (full.Y - TALL * cover) * 0.35)
		local size = math.min(full.X / 1250, full.Y / TALL)
		local small = math.clamp(size, 0.6, 1.6) -- buttons and text never shrink below a thumb
		for _, scale in scales do
			scale.Scale = small
		end
		title.UIScale.Scale = size
		local clear = 26 + 88 * small + 150 * size -- just right of the icon
		title.Position = UDim2.fromOffset(math.max(300 * size, clear, picture.Position.X.Offset + 296 * cover - (full.X - room.X) / 2), 338 * size)
		status.Position = UDim2.new(0, 28 * small, 1, -112 * small)
		for _, hint in hints do
			hint.label.Position = UDim2.new(0.5, 0, 1, -18 * small)
			hint.label.Size = UDim2.new(1, -2 * 250 * small, 0, 92 * small)
			hint.label.TextSize = math.max(15, 42 * small * math.min(1, room.X / (1500 * small)))
		end
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	safe:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	layout()
	nextHint()

	local function bring(labels: { any }) -- shows them together once all have arrived. Otherwise what is behind them stays.
		local ok = true
		ContentProvider:PreloadAsync(labels, function(_, state: Enum.AssetFetchStatus)
			ok = ok and state == Enum.AssetFetchStatus.Success
		end)
		if ok then
			for _, label in labels do
				TweenService:Create(label, TweenInfo.new(0.3), { ImageTransparency = 0 }):Play()
			end
		end
	end
	local painted = false
	task.spawn(function()
		bring({ picture })
		bring(tiles)
		painted = true
	end)

	local goal, shown, hintAt = 0, 0, os.clock() + HINT_TIME
	local steady = RunService.PreRender:Connect(function(dt)
		shown += (goal - shown) * math.min(1, dt * 9)
		if goal - shown < 0.004 then
			shown = goal
		end
		percent.Text = `Loading {math.floor(shown * 100)}%` -- rounded down, so it never says 100% too early
		for i, fill in cells do
			fill.Size = UDim2.fromScale(math.clamp(shown * 10 - i + 1, 0, 1), 1)
		end
		if os.clock() >= hintAt then
			hintAt = os.clock() + HINT_TIME
			nextHint()
		end
	end)

	return {
		-- Real progress only, from 0 to 1. The bar eases towards it and never runs backwards.
		progress = function(value)
			goal = math.max(goal, math.clamp(value, 0, 1))
		end,
		-- How many pictures, models and sounds have arrived.
		files = function(got, all)
			counter.Text = if all > 0 then `{commas(got)} / {commas(all)}` else ""
		end,
		-- True once the picture is there, or cannot be had.
		painted = function()
			return painted
		end,
		-- Everything is there. Comes back once the bar has reached its end, which takes a moment only.
		full = function()
			goal = 1
			local from = os.clock()
			while shown < 1 and os.clock() - from < 0.35 do
				RunService.PreRender:Wait()
			end
			shown = 1
			RunService.PreRender:Wait()
		end,
		allowSkip = function(act)
			button.Active, button.Selectable, button.AutoButtonColor = true, true, true
			TweenService:Create(button, TweenInfo.new(0.2), { TextTransparency = 0, BackgroundTransparency = 0 }):Play()
			if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
				GuiService.SelectedObject = button
			end
			button.Activated:Once(act)
		end,
		-- Fades to black, lets the next view start behind it, then clears.
		close = function(nextView)
			if closed then
				return
			end
			closed = true
			local veilGui = make("ScreenGui", { Name = "LoadingVeil", DisplayOrder = 1002, ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.None }, playerGui)
			local veil = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(), BackgroundTransparency = 1 }, veilGui)
			local dark = TweenService:Create(veil, TweenInfo.new(0.3), { BackgroundTransparency = 0 })
			dark:Play()
			dark.Completed:Wait()
			steady:Disconnect()
			RunService:UnbindFromRenderStep("LoadingPointer")
			if GuiService.SelectedObject == button then
				GuiService.SelectedObject = nil
			end
			gui:Destroy()
			safe:Destroy()
			pcall(StarterGui.SetCore, StarterGui, "TopbarEnabled", true)
			if nextView then
				task.spawn(nextView)
			end
			task.spawn(function()
				local clear = TweenService:Create(veil, TweenInfo.new(0.4), { BackgroundTransparency = 1 })
				clear:Play()
				clear.Completed:Wait()
				veilGui:Destroy()
			end)
		end,
	}
end

return Screen
