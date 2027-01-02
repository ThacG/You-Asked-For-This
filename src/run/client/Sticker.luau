--!strict
-- The look of everything on the screen during a run: die-cut stickers with a cream edge and a thick navy outline, after
-- assets/previews/Concept_RunHUD_B.png and Concept_RunTags_A.png. Artwork comes from scripts/art/hud_parts.py, words and states are native.
local Client = script.Parent
local Common = game:GetService("ReplicatedStorage"):WaitForChild("Common")
local Art = require(Common:WaitForChild("Art"))
local Kit = require(Client:WaitForChild("Kit")) :: any
local Ui = require(Client:WaitForChild("Ui")) :: any

local Sticker = {}
local make = Ui.make
local hex = Color3.fromHex

Sticker.NAVY, Sticker.CREAM, Sticker.EDGE = Kit.NAVY, hex("FFF3DC"), Kit.EDGE
Sticker.RED, Sticker.SUN, Sticker.MINT, Sticker.ORANGE = hex("FF3B47"), hex("FFD21F"), hex("3EDC97"), hex("FF9A1F")
Sticker.PINK, Sticker.LILAC, Sticker.SKY, Sticker.TEAL, Sticker.GREY = hex("FF7FB0"), hex("9B6BFF"), hex("4DA8FF"), hex("12806E"), hex("B9C0D4")
local NAVY, EDGE = Sticker.NAVY, Sticker.EDGE

-- The colours and letters of a run, for everything that is made with Kit. Called before any screen is built. The lobby keeps its own.
function Sticker.paint()
	Kit.INK, Kit.CHARCOAL, Kit.WELL, Kit.SLATE, Kit.IVORY = NAVY, NAVY, NAVY, hex("3A3F66"), Sticker.CREAM
	Kit.HEAVY, Kit.BOLD = Kit.COMIC, Kit.PLAIN
end

local function round(item: GuiObject, px: number)
	make("UICorner", { CornerRadius = UDim.new(0, px) }, item)
end

-- A drawn piece, see PIECES in hud_parts.py.
function Sticker.art(parent: Instance, name: string, x: number, y: number, w: number, h: number, order: number?): ImageLabel
	return make("ImageLabel", { Name = name, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Image = Art.of(`OfficeHud{name}.png`), ZIndex = order or 1 }, parent)
end

-- The lunch box keeps its corners at any width.
function Sticker.box(parent: Instance, x: number, y: number, w: number, h: number): ImageLabel
	local item = Sticker.art(parent, "Box", x, y, w, h)
	item.ScaleType, item.SliceCenter, item.SliceScale = Enum.ScaleType.Slice, Rect.new(150, 90, 850, 120), 0.42
	return item
end

-- Icons stand in cells of 146, seven in a row.
local CELLS = {
	"Shoe", "Sneak", "Torch", "Drop", "Point", "Use", "Bag", "Lens", "Claw", "Honk", "Charge", "Vanish", "Howl", "Lunge",
	"House", "Gear", "Heart", "Bolt", "Empty", "Arrow", "Coin", "Heard", "Danger", "Warn", "Good", "Info", "Whistle", "Map",
}
local cell: { [string]: Vector2 } = {}
for i, name in CELLS do
	cell[name] = Vector2.new((i - 1) % 7, (i - 1) // 7) * 146
end
function Sticker.known(name: string): boolean
	return cell[name] ~= nil and Art.known("OfficeHudIcons.png")
end
function Sticker.icon(parent: Instance, name: string, at: UDim2, size: number, order: number?): ImageLabel
	return make("ImageLabel", {
		Name = name, AnchorPoint = Vector2.new(0.5, 0.5), Position = at, Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, ZIndex = order or 5,
		Image = Art.of("OfficeHudIcons.png"), ImageRectOffset = cell[name], ImageRectSize = Vector2.one * 146,
	}, parent)
end

-- A plate with its two edges. Returns the frame in the middle, which takes what lies on it. px: how round.
function Sticker.plate(parent: Instance, x: number, y: number, w: number, h: number, color: Color3, px: number, edge: number?, line: number?): Frame
	local wide, ink = edge or 2.5, line or 2.5
	local all = make("Frame", { Name = "Sticker", Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1 }, parent)
	for _, layer in { { grow = wide + ink, color = EDGE }, { grow = ink, color = NAVY } } do
		if layer.grow > 0 then
			round(make("Frame", { Name = "Edge", Position = UDim2.fromOffset(-layer.grow, -layer.grow), Size = UDim2.new(1, layer.grow * 2, 1, layer.grow * 2), BackgroundColor3 = layer.color }, all), px + layer.grow)
		end
	end
	local face = make("Frame", { Name = "Face", Size = UDim2.fromScale(1, 1), BackgroundColor3 = color }, all)
	round(face, px)
	return face
end

export type Words = { base: Frame, front: TextLabel, set: (words: string, color: Color3?) -> (), size: (number) -> () }

-- Chunky words with a navy outline and a cream edge, readable on everything without a box behind them.
function Sticker.words(parent: Instance, words: string, x: number, y: number, w: number, h: number, size: number, color: Color3, align: Enum.TextXAlignment?, ink: number?, edge: number?): Words
	local base = make("Frame", { Name = "Words", Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1 }, parent)
	local dark, pale = ink or 2.5, edge or 2
	local labels: { TextLabel } = {}
	local function layer(paint: Color3, line: Color3, wide: number)
		local label = Kit.text(base, words, 0, 0, 0, 0, size, paint, align, Kit.COMIC)
		label.Size, label.ZIndex, label.TextTruncate = UDim2.fromScale(1, 1), #labels + 1, Enum.TextTruncate.None
		make("UIStroke", { Color = line, Thickness = wide, LineJoinMode = Enum.LineJoinMode.Round }, label)
		table.insert(labels, label)
	end
	if pale > 0 then
		layer(EDGE, EDGE, dark + pale)
	end
	layer(color, NAVY, dark)
	local front = labels[#labels]
	return {
		base = base, front = front,
		set = function(new: string, paint: Color3?)
			for _, label in labels do
				if label.Text ~= new then
					label.Text = new
				end
			end
			front.TextColor3 = paint or front.TextColor3
		end,
		size = function(px: number)
			for _, label in labels do
				label.TextSize = px
			end
		end,
	}
end

-- A navy outline around words that have no box behind them.
function Sticker.loud(label: TextLabel, wide: number?): TextLabel
	make("UIStroke", { Color = NAVY, Thickness = wide or 2.5, LineJoinMode = Enum.LineJoinMode.Round }, label)
	return label
end

-- A small key cap in cream, with the letter of a key.
function Sticker.key(parent: Instance, words: string, x: number, y: number, size: number): TextLabel
	local cap = Sticker.plate(parent, x, y, size, size, Sticker.CREAM, 4, 1.5, 2)
	local label = Kit.text(cap, words, 0, 0, 0, 0, size * 0.9, NAVY, Enum.TextXAlignment.Center, Kit.COMIC)
	label.Size, label.TextTruncate = UDim2.fromScale(1, 1), Enum.TextTruncate.None
	return label
end

-- In the world --------------------------------------------------------------------------------------------------------------------------

-- A sign over something: words, and with arrow a yellow one that points at it. high: studs over the middle of the part.
function Sticker.sign(on: Instance, name: string, high: number, reach: number, words: string, color: Color3, size: number?, through: boolean?): (BillboardGui, Words)
	local px = (size or 20) * Ui.text()
	local gui = make("BillboardGui", { Name = name, Size = UDim2.fromOffset(240, px * 1.7), StudsOffsetWorldSpace = Vector3.yAxis * high, LightInfluence = 0, MaxDistance = reach, AlwaysOnTop = through == true })
	local line = Sticker.words(gui, words, 0, 0, 0, 0, px, color, Enum.TextXAlignment.Center)
	line.base.Size, line.base.Rotation = UDim2.fromScale(1, 1), -2
	gui.Parent = on
	return gui, line
end

-- Gives a label in the world chunky letters with a navy outline instead of a box.
function Sticker.plain(label: TextLabel, color: Color3)
	label.BackgroundTransparency, label.TextColor3, label.FontFace, label.TextStrokeTransparency = 1, color, Kit.COMIC, 1
	Sticker.loud(label)
end

-- Turns a plain label into a speech bubble: paper with a navy line around it and a point at the bottom. It may fill its whole board.
function Sticker.bubble(label: TextLabel, color: Color3?)
	if label:GetAttribute("Bubble") then
		return
	end
	label:SetAttribute("Bubble", true)
	local paper = color or Sticker.CREAM
	label.BackgroundColor3, label.BackgroundTransparency, label.TextColor3, label.FontFace = paper, 0, NAVY, Kit.PLAIN
	label.AnchorPoint, label.Position, label.Size = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0.06), UDim2.fromScale(0.96, 0.78)
	for _, old in label:GetChildren() do
		if old:IsA("UICorner") or old:IsA("UIStroke") then
			old:Destroy()
		end
	end
	make("UICorner", { CornerRadius = UDim.new(0.34, 0) }, label)
	make("UIStroke", { Color = NAVY, Thickness = 2.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, label)
	if not label:FindFirstChildOfClass("UIPadding") then
		make("UIPadding", { PaddingLeft = UDim.new(0.05, 0), PaddingRight = UDim.new(0.05, 0), PaddingTop = UDim.new(0.1, 0), PaddingBottom = UDim.new(0.1, 0) }, label)
	end
	local holder = label.Parent
	local function tail(size: number, drop: number, paint: Color3, order: number)
		make("TextLabel", { Name = "Tail", Text = "▼", TextScaled = true, BackgroundTransparency = 1, TextColor3 = paint, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, drop), Size = UDim2.fromScale(0.3, size), ZIndex = order }, holder)
	end
	label.ZIndex = 2
	tail(0.3, 0.73, NAVY, 1)
	tail(0.24, 0.71, paper, 3)
end

-- Signs and bubbles that the server hangs on things.
function Sticker.Start()
	local Tags = game:GetService("CollectionService")
	local function follow(tag: string, act: (TextLabel) -> ())
		local function dress(board: Instance)
			local label = board:FindFirstChildOfClass("TextLabel") or board:WaitForChild("Words", 10)
			if label and label:IsA("TextLabel") then
				act(label)
			end
		end
		Tags:GetInstanceAddedSignal(tag):Connect(dress)
		for _, board in Tags:GetTagged(tag) do
			task.spawn(dress, board)
		end
	end
	follow("Speech", function(label)
		Sticker.bubble(label)
	end)
	follow("Signpost", function(label)
		Sticker.plain(label, Sticker.SUN)
	end)
end

return Sticker
