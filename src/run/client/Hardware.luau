--!strict
-- The pieces all run screens share: plates, paper, lamps, slots and buttons. Since 2 January 2027 they are stickers like the HUD, after
-- assets/previews/Concept_RunHUD_B.png, and no longer grey steel with screws. The names come from that time.
local Client = script.Parent
local Kit = require(Client:WaitForChild("Kit")) :: any
local Common = game:GetService("ReplicatedStorage"):WaitForChild("Common")
local Items = require(Common:WaitForChild("Items")) :: any
local MutationLook = require(Common:WaitForChild("Client"):WaitForChild("MutationLook")) :: any
local Mutations = require(Common:WaitForChild("Mutations")) :: any
local Run = game:GetService("ReplicatedStorage"):WaitForChild("Run")
local LootArt = require(Run:WaitForChild("LootArt")) :: any
local RunConfig = require(Run:WaitForChild("RunConfig")) :: any
local RunText = require(Run:WaitForChild("RunText")) :: any
local Sticker = require(Client:WaitForChild("Sticker"))
local Ui = require(Client:WaitForChild("Ui")) :: any

local Hardware = {}
local make = Ui.make

Hardware.INK = Sticker.NAVY -- outlines
Hardware.STEEL, Hardware.STEEL_LIGHT, Hardware.STEEL_DARK = Color3.fromHex("5566B4"), Color3.fromHex("AEB9E6"), Color3.fromHex("232C63")
local PAPER = Sticker.CREAM
Hardware.STRING = Color3.fromHex("A58B62")

local function round(item: GuiObject, px: number)
	make("UICorner", { CornerRadius = UDim.new(0, px) }, item)
end

-- One layer of a tag: a rounded plate with both left corners cut off. It follows the size of its parent. grow makes it larger on every side, for outlines.
local function sheet(parent: Instance, color: Color3, cut: number, grow: number, down: number, order: number)
	local function piece(at: UDim2, size: UDim2): Frame
		return make("Frame", { Position = at, Size = size, BackgroundColor3 = color, ZIndex = order }, parent)
	end
	round(piece(UDim2.new(0, cut, 0, down - grow), UDim2.new(1, grow - cut, 1, grow * 2)), 6)
	piece(UDim2.new(0, cut, 0, down - grow), UDim2.new(0.5, -cut, 1, grow * 2))
	piece(UDim2.new(0, -grow, 0, cut + down - grow * 0.41), UDim2.new(0, cut + grow, 1, grow * 0.82 - cut * 2))
	for _, y in { UDim.new(0, cut + down), UDim.new(1, down - cut) } do
		local corner = piece(UDim2.new(UDim.new(0, cut), y), UDim2.fromOffset(cut * math.sqrt(2) + grow * 2, cut * math.sqrt(2) + grow * 2))
		corner.AnchorPoint, corner.Rotation = Vector2.new(0.5, 0.5), 45
	end
end

-- A paper tag. lip is how thick it looks. What goes on it needs a ZIndex of 4 or more.
function Hardware.tag(parent: Instance, x: number, y: number, w: number, h: number, cut: number, lip: number, line: number): Frame
	local tag = make("Frame", { Name = "Tag", Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1 }, parent)
	if lip > 0 then
		sheet(tag, Hardware.INK, cut, line, lip, 1)
		sheet(tag, PAPER:Lerp(Color3.fromHex("C98A4A"), 0.5), cut, 0, lip, 2)
	end
	sheet(tag, Hardware.INK, cut, line, 0, if lip > 0 then 1 else 2)
	sheet(tag, PAPER, cut, 0, 0, 3)
	local hole = make("Frame", { Name = "Hole", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, cut * 0.95, 0.5, 0), Size = UDim2.fromOffset(cut * 0.75, cut * 0.75), BackgroundColor3 = Hardware.INK, ZIndex = 4 }, tag)
	round(hole, 20)
	return tag
end

-- Two loose ends of string through the hole of a tag.
function Hardware.string(tag: Frame, cut: number)
	for _, end_ in { { long = 22, turn = -24, y = 6 }, { long = 19, turn = -52, y = 9 }, { long = 14, turn = 8, y = 0 } } do
		local bit = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, cut - end_.long * 0.5, 0.5, end_.y), Size = UDim2.fromOffset(end_.long, 3), Rotation = end_.turn, BackgroundColor3 = Hardware.STRING, ZIndex = 5 }, tag)
		round(bit, 2)
		make("UIStroke", { Color = Hardware.INK, Thickness = 1, Transparency = 0.35 }, bit)
	end
end

-- No longer seen. Old screens still ask for them.
function Hardware.screw(parent: Instance, at: UDim2, size: number, turn: number, order: number?): Frame
	local head = make("Frame", { Name = "Screw", Visible = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = at, Size = UDim2.fromOffset(size, size), BackgroundColor3 = Hardware.STEEL_LIGHT, ZIndex = order or 4 }, parent)
	round(head, size)
	make("UIStroke", { Color = Hardware.INK, Thickness = 1 }, head)
	make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -2, 0, 1.5), Rotation = turn, BackgroundColor3 = Hardware.INK, ZIndex = order or 4 }, head)
	return head
end

-- An open hand, stencilled on the back of an empty slot. One colour without transparency, so its pieces do not show.
function Hardware.hand(parent: Instance, at: UDim2, size: number, color: Color3): Frame
	local hand = make("Frame", { Name = "Hand", AnchorPoint = Vector2.new(0.5, 0.5), Position = at, Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1 }, parent)
	local function part(x: number, y: number, w: number, h: number, turn: number, px: number)
		local bit = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(w, h), Rotation = turn, BackgroundColor3 = color }, hand)
		round(bit, px)
	end
	part(0.56, 0.98, 0.5, 0.46, 0, 6) -- the palm, four fingers and the thumb
	for i, finger in { { 0.35, 0.44 }, { 0.49, 0.54 }, { 0.63, 0.5 }, { 0.76, 0.38 } } do
		part(finger[1], 0.64, 0.115, finger[2], (i - 2.5) * 3, 4)
	end
	part(0.24, 0.8, 0.13, 0.36, -38, 4)
	return hand
end

export type Keycap = { base: Frame, press: (boolean) -> (), fill: (number) -> (), face: Frame }

-- A square key that stands out. fill draws a ring around it, clockwise from the top, from 0 to 1.
function Hardware.keycap(parent: Instance, x: number, y: number, size: number, order: number): Keycap
	local base = make("Frame", { Name = "Key", Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, ZIndex = order }, parent)
	local track = make("Frame", { Name = "Track", Position = UDim2.fromOffset(-5, -5), Size = UDim2.new(1, 10, 1, 10), BackgroundColor3 = Hardware.STEEL, ZIndex = order, Visible = false }, base)
	round(track, 12)
	make("UIStroke", { Color = Hardware.INK, Thickness = 1.5 }, track)
	local halves = {}
	for side = 0, 1 do -- the right half first, then the left one
		local window = make("Frame", { Position = UDim2.fromScale(if side == 0 then 0.5 else 0, 0), Size = UDim2.fromScale(0.5, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = order + 1 }, track)
		local ring = make("Frame", { Position = UDim2.fromScale(if side == 0 then -1 else 0, 0), Size = UDim2.fromScale(2, 1), BackgroundColor3 = Kit.YELLOW, ZIndex = order + 1 }, window)
		round(ring, 12)
		halves[side] = make("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.499, 0), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(1, 1) }), Rotation = side * 180 }, ring)
	end
	local body = make("Frame", { Name = "Body", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Hardware.STEEL_DARK, ZIndex = order + 2 }, base)
	round(body, 8)
	make("UIStroke", { Color = Hardware.INK, Thickness = 2 }, body)
	make("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.55, 0.55, 0.55)), Rotation = 90 }, body)
	local face = make("Frame", { Name = "Face", Position = UDim2.fromOffset(4, 2), Size = UDim2.new(1, -8, 1, -10), BackgroundColor3 = Hardware.STEEL, ZIndex = order + 3 }, base)
	round(face, 6)
	make("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.72, 0.72, 0.72)), Rotation = 90 }, face)
	local function fill(share: number)
		track.Visible = share > 0
		halves[0].Rotation = math.clamp(share * 360, 0, 180)
		halves[1].Rotation = math.clamp(share * 360, 180, 360)
	end
	return {
		base = base, face = face, fill = fill,
		press = function(down: boolean)
			face.Position = UDim2.fromOffset(4, if down then 5 else 2)
		end,
	}
end

-- Small pictures from round bars: x and y of the middle, width and height as shares of the size, turn, and how round the ends are.
local ICONS = {
	Tick = { { 0.3, 0.64, 0.38, 0.17, 45, 0.5 }, { 0.62, 0.5, 0.68, 0.17, -50, 0.5 } },
	Go = { { 0.4, 0.5, 0.62, 0.17, 0, 0.5 }, { 0.68, 0.36, 0.44, 0.17, 45, 0.5 }, { 0.68, 0.64, 0.44, 0.17, -45, 0.5 } },
	Down = { { 0.5, 0.36, 0.22, 0.62, 0, 0.2 }, { 0.33, 0.62, 0.52, 0.2, 45, 0.3 }, { 0.67, 0.62, 0.52, 0.2, -45, 0.3 } },
	Drop = { { 0.5, 0.26, 0.2, 0.44, 0, 0.2 }, { 0.37, 0.44, 0.38, 0.18, 45, 0.3 }, { 0.63, 0.44, 0.38, 0.18, -45, 0.3 }, { 0.5, 0.88, 0.96, 0.16, 0, 0.3 }, { 0.09, 0.76, 0.14, 0.32, 0, 0.3 }, { 0.91, 0.76, 0.14, 0.32, 0, 0.3 } },
	Bang = { { 0.5, 0.36, 0.22, 0.6, 0, 0.4 }, { 0.5, 0.85, 0.24, 0.24, 0, 0.5 } },
	Info = { { 0.5, 0.64, 0.22, 0.6, 0, 0.4 }, { 0.5, 0.16, 0.24, 0.24, 0, 0.5 } },
	Before = { { 0.46, 0.33, 0.62, 0.21, -45, 0.4 }, { 0.46, 0.67, 0.62, 0.21, 45, 0.4 } },
	After = { { 0.54, 0.33, 0.62, 0.21, 45, 0.4 }, { 0.54, 0.67, 0.62, 0.21, -45, 0.4 } },
	Cross = { { 0.5, 0.5, 0.95, 0.2, 45, 0.5 }, { 0.5, 0.5, 0.95, 0.2, -45, 0.5 } },
	House = { { 0.5, 0.45, 0.62, 0.62, 45, 0.08 }, { 0.5, 0.72, 0.6, 0.46, 0, 0.06 }, { 0.78, 0.24, 0.13, 0.32, 0, 0 } },
	Person = { { 0.5, 0.3, 0.42, 0.42, 0, 0.5 }, { 0.5, 0.78, 0.78, 0.4, 0, 0.45 } },
	Shoe = { { 0.62, 0.8, 0.76, 0.13, 0, 0.5 }, { 0.8, 0.65, 0.38, 0.27, 0, 0.5 }, { 0.58, 0.56, 0.48, 0.28, 24, 0.3 }, { 0.38, 0.52, 0.28, 0.5, 0, 0.2 }, { 0.1, 0.36, 0.2, 0.08, 0, 0.5 }, { 0.04, 0.54, 0.24, 0.08, 0, 0.5 }, { 0.09, 0.72, 0.18, 0.08, 0, 0.5 } },
	Sneak = { { 0.72, 0.15, 0.27, 0.27, 0, 0.5 }, { 0.46, 0.4, 0.54, 0.25, -36, 0.5 }, { 0.46, 0.63, 0.44, 0.18, 22, 0.5 }, { 0.58, 0.81, 0.32, 0.16, 105, 0.5 }, { 0.62, 0.95, 0.26, 0.1, 0, 0.5 }, { 0.2, 0.73, 0.42, 0.16, -58, 0.5 }, { 0.08, 0.92, 0.22, 0.1, 0, 0.5 }, { 0.76, 0.5, 0.36, 0.13, 48, 0.5 } },
	Torch = { { 0.28, 0.66, 0.54, 0.22, -24, 0.25 }, { 0.58, 0.52, 0.26, 0.42, -24, 0.15 }, { 0.82, 0.18, 0.22, 0.08, -50, 0.5 }, { 0.93, 0.4, 0.22, 0.08, -20, 0.5 }, { 0.92, 0.64, 0.2, 0.08, 10, 0.5 } },
	-- What a monster does in a Monster shift
	Lens = { { 0.4, 0.4, 0.66, 0.66, 0, 0.5 }, { 0.78, 0.78, 0.5, 0.18, 45, 0.5 } },
	Use = { { 0.5, 0.74, 0.62, 0.46, 0, 0.3 }, { 0.3, 0.42, 0.17, 0.7, 0, 0.5 }, { 0.49, 0.53, 0.16, 0.3, 0, 0.5 }, { 0.67, 0.56, 0.16, 0.3, 0, 0.5 }, { 0.06, 0.2, 0.2, 0.08, 30, 0.5 }, { 0.3, 0.02, 0.08, 0.14, 0, 0.5 }, { 0.54, 0.2, 0.2, 0.08, -30, 0.5 } },
	Claw = { { 0.22, 0.52, 0.15, 0.8, 24, 0.5 }, { 0.5, 0.5, 0.17, 1, 24, 0.5 }, { 0.78, 0.48, 0.15, 0.8, 24, 0.5 } },
	Honk = { { 0.15, 0.5, 0.24, 0.3, 0, 0.3 }, { 0.38, 0.5, 0.26, 0.24, 0, 0 }, { 0.53, 0.5, 0.12, 0.38, 0, 0 }, { 0.64, 0.5, 0.12, 0.56, 0, 0 }, { 0.75, 0.5, 0.12, 0.74, 0, 0 }, { 0.88, 0.5, 0.16, 0.96, 0, 0.4 }, { 0.34, 0.74, 0.13, 0.36, -14, 0.3 } },
	Charge = { { 0.64, 0.5, 0.5, 0.2, 0, 0.3 }, { 0.78, 0.35, 0.44, 0.2, 45, 0.4 }, { 0.78, 0.65, 0.44, 0.2, -45, 0.4 }, { 0.2, 0.28, 0.34, 0.1, 0, 0.5 }, { 0.14, 0.5, 0.24, 0.1, 0, 0.5 }, { 0.2, 0.72, 0.34, 0.1, 0, 0.5 } },
	Vanish = { { 0.5, 0.06, 0.24, 0.1, 0, 0.5 }, { 0.23, 0.17, 0.22, 0.1, -45, 0.5 }, { 0.77, 0.17, 0.22, 0.1, 45, 0.5 }, { 0.12, 0.44, 0.1, 0.22, 0, 0.5 }, { 0.88, 0.44, 0.1, 0.22, 0, 0.5 }, { 0.12, 0.76, 0.1, 0.22, 0, 0.5 }, { 0.88, 0.76, 0.1, 0.22, 0, 0.5 }, { 0.3, 0.92, 0.2, 0.1, -30, 0.5 }, { 0.5, 0.92, 0.2, 0.1, 30, 0.5 }, { 0.7, 0.92, 0.2, 0.1, -30, 0.5 }, { 0.36, 0.42, 0.15, 0.2, 0, 0.5 }, { 0.64, 0.42, 0.15, 0.2, 0, 0.5 } },
	Howl = { { 0.08, 0.5, 0.12, 0.26, 0, 0.5 }, { 0.29, 0.5, 0.12, 0.56, 0, 0.5 }, { 0.5, 0.5, 0.12, 1, 0, 0.5 }, { 0.71, 0.5, 0.12, 0.56, 0, 0.5 }, { 0.92, 0.5, 0.12, 0.26, 0, 0.5 } },
	Lunge = { { 0.5, 0.7, 0.56, 0.5, 0, 0.3 }, { 0.22, 0.34, 0.15, 0.46, -16, 0.5 }, { 0.41, 0.24, 0.15, 0.5, -5, 0.5 }, { 0.6, 0.24, 0.15, 0.5, 5, 0.5 }, { 0.79, 0.34, 0.15, 0.46, 16, 0.5 } },
} :: { [string]: { { number } } }

function Hardware.icon(parent: Instance, name: string, at: UDim2, size: number, color: Color3): Frame
	local all = make("Frame", { Name = name, AnchorPoint = Vector2.new(0.5, 0.5), Position = at, Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, ZIndex = 5 }, parent)
	for _, bar in ICONS[name] do
		local bit = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(bar[1], bar[2]), Size = UDim2.fromScale(bar[3], bar[4]), Rotation = bar[5], BackgroundColor3 = color }, all)
		if bar[6] > 0 then
			make("UICorner", { CornerRadius = UDim.new(bar[6], 0) }, bit)
		end
	end
	return all
end

local function shade(item: GuiObject, top: number, low: number)
	make("UIGradient", { Color = ColorSequence.new(Color3.new(top, top, top), Color3.new(low, low, low)), Rotation = 90 }, item)
end

-- A plate in blue enamel with a navy outline and a cream edge.
function Hardware.steel(parent: Instance, x: number, y: number, w: number, h: number, px: number?, _bare: boolean?): Frame
	local r = (px or 10) + 2
	Kit.box(parent, x - 5, y - 5, w + 10, h + 11, Sticker.EDGE, r + 5).Name = "Edge"
	Kit.box(parent, x - 2.5, y - 2.5, w + 5, h + 6, Hardware.INK, r + 2.5).Name = "Line"
	local body = Kit.box(parent, x, y, w, h, Color3.fromHex("3B4AA0"), r)
	shade(body, 1, 0.86)
	if h > 40 then
		Kit.box(body, r, 3, math.min(54, w * 0.2), 4, Kit.WHITE, 2).BackgroundTransparency = 0.45
	end
	return body
end

-- A dark window sunk into the steel, for numbers.
function Hardware.window(parent: Instance, x: number, y: number, w: number, h: number): Frame
	local rim = Kit.box(parent, x, y, w, h, Hardware.STEEL_LIGHT, 9)
	shade(rim, 0.5, 0.9)
	return Kit.box(rim, 2.5, 2.5, w - 5, h - 5, Hardware.INK, 7)
end

-- A sheet of company paper. torn is how many teeth the lower edge has. holes punches both sides.
function Hardware.paper(parent: Instance, x: number, y: number, w: number, h: number, torn: number?, holes: boolean?): Frame
	local all = make("Frame", { Name = "Paper", Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1 }, parent)
	if not torn then
		round(make("Frame", { Name = "Edge", Position = UDim2.fromOffset(-4.5, -4.5), Size = UDim2.new(1, 9, 1, 10), BackgroundColor3 = Sticker.EDGE, ZIndex = 0 }, all), 10)
	end
	round(make("Frame", { Name = "Line", Position = UDim2.fromOffset(-2.5, -2.5), Size = UDim2.new(1, 5, 1, if torn then 2 else 5.5), BackgroundColor3 = Hardware.INK }, all), 8)
	if torn then
		for layer, color in { Hardware.INK, PAPER } do
			for i = 1, torn do
				make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new((i - 0.5) / torn, 0, 1, if layer == 1 then 1 else -2), Size = UDim2.fromOffset(w / torn * 0.7, w / torn * 0.7), Rotation = 45, BackgroundColor3 = color, ZIndex = layer }, all)
			end
		end
	end
	local face = make("Frame", { Name = "Face", Size = UDim2.fromScale(1, 1), BackgroundColor3 = PAPER, ZIndex = 3 }, all)
	round(face, if torn then 4 else 6)
	if not torn then
		shade(face, 1, 0.95)
	end
	if holes then
		for i = 1, math.floor(h / 24) do
			for side = 0, 1 do
				local hole = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(side, 9 - side * 18, 0, i * 24 - 10), Size = UDim2.fromOffset(7, 7), BackgroundColor3 = Hardware.INK, ZIndex = 4 }, all)
				round(hole, 4)
			end
		end
	end
	return all
end

-- The metal clip that holds a paper. x is its middle, y the upper edge of the paper.
function Hardware.clip(parent: Instance, x: number, y: number, w: number, color: Color3?): Frame
	local all = make("Frame", { Name = "Clip", Position = UDim2.fromOffset(x - w / 2, y - w * 0.36), Size = UDim2.fromOffset(w, w * 0.52), BackgroundTransparency = 1, ZIndex = 6 }, parent)
	for i, piece in { { 0.28, 0, 0.44, 0.7 }, { 0, 0.5, 1, 0.5 } } do
		local part = make("Frame", { Position = UDim2.fromScale(piece[1], piece[2]), Size = UDim2.fromScale(piece[3], piece[4]), BackgroundColor3 = color or Sticker.ORANGE, ZIndex = i }, all)
		round(part, 4)
		shade(part, 1, 0.76)
		make("UIStroke", { Color = Hardware.INK, Thickness = 1.5 }, part)
	end
	round(make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.26), Size = UDim2.fromOffset(w * 0.15, w * 0.15), BackgroundColor3 = Hardware.INK, ZIndex = 3 }, all), 20)
	return all
end

-- Two straps that hold a sign from above the screen.
function Hardware.chains(parent: Instance, w: number, inset: number)
	for _, x in { inset, w - inset } do
		local strap = make("Frame", { Name = "Strap", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromOffset(x, 4), Size = UDim2.fromOffset(9, 90), BackgroundColor3 = Sticker.RED, ZIndex = 0 }, parent)
		make("UIStroke", { Color = Hardware.INK, Thickness = 2 }, strap)
	end
end

export type Lamp = { base: Frame, set: (Color3, string?) -> () }

-- A signal lamp. Its icon says the same as its colour.
function Hardware.lamp(parent: Instance, at: UDim2, size: number, order: number?): Lamp
	local base = make("Frame", { Name = "Lamp", AnchorPoint = Vector2.new(0.5, 0.5), Position = at, Size = UDim2.fromOffset(size, size), BackgroundColor3 = Hardware.STEEL_LIGHT, ZIndex = order or 4 }, parent)
	round(base, size)
	make("UIStroke", { Color = Hardware.INK, Thickness = 1.5 }, base)
	shade(base, 1, 0.8)
	local color: Color3, name: string?, icon: Frame? = Hardware.STEEL_LIGHT, nil, nil
	return {
		base = base,
		set = function(newColor: Color3, newName: string?)
			if newColor == color and newName == name then
				return
			end
			color, name = newColor, newName
			base.BackgroundColor3 = newColor
			if icon then
				icon:Destroy()
				icon = nil
			end
			if newName then
				icon = Hardware.icon(base, newName, UDim2.fromScale(0.5, 0.5), size * 0.56, if newColor == Kit.RED then Kit.WHITE else Hardware.INK)
			end
		end,
	}
end

export type Push = { base: Frame, face: TextButton, label: TextLabel, set: (boolean) -> (), tint: (Color3) -> () }

-- What each thumb button is painted in while it is off.

-- The picture of this name, or the simple one from bars as long as there is none.
function Hardware.picture(parent: Instance, name: string, at: UDim2, size: number, color: Color3): GuiObject
	return if Sticker.known(name) then Sticker.icon(parent, name, at, size) else Hardware.icon(parent, name, at, size * 0.7, color)
end

-- See-through, like Roblox's own jump button, so that the buttons and pockets do not cover the game.
local GLASS = 0.5
function Hardware.glass(item: GuiObject): UIStroke
	item.BackgroundColor3, item.BackgroundTransparency = Hardware.INK, GLASS
	return make("UIStroke", { Color = Sticker.EDGE, Thickness = 2, Transparency = 0.45, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, item)
end

-- A round button for thumbs. set puts a yellow ring around it.
function Hardware.round(parent: Instance, name: string, icon: string, size: number, act: () -> ()): Push
	local base = make("Frame", { Name = name, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1 }, parent)
	local face = make("TextButton", { Name = "Face", Size = UDim2.fromScale(1, 1), Text = "", AutoButtonColor = true, Selectable = false, ZIndex = 3 }, base)
	round(face, size)
	local line = Hardware.glass(face)
	local picture = Hardware.picture(face, if icon == "Go" then "Point" else icon, UDim2.fromScale(0.5, 0.45), size * 0.62, Kit.WHITE)
	local label = Kit.text(face, name:upper(), 0, 0, size, 16, math.clamp(size * 0.2, 11, 15), Kit.WHITE, Enum.TextXAlignment.Center, Kit.COMIC)
	label.AnchorPoint, label.Position, label.Size, label.ZIndex = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 1, -5), UDim2.new(1, 30, 0, 16), 7
	label.TextTruncate = Enum.TextTruncate.None
	make("UIStroke", { Color = Hardware.INK, Thickness = 2.5 }, label)
	local on, plain = false, nil :: Color3?
	local function draw()
		face.BackgroundColor3 = plain or Hardware.INK
		face.BackgroundTransparency = if plain then 0.35 else GLASS
		line.Color, line.Thickness, line.Transparency = if on then Kit.YELLOW else Sticker.EDGE, if on then 3.5 else 2, if on then 0 else 0.45
		picture.Position = UDim2.fromScale(0.5, 0.45)
	end
	face.MouseButton1Down:Connect(function()
		picture.Position = UDim2.new(0.5, 0, 0.45, 2)
	end)
	for _, signal in { face.MouseButton1Up, face.MouseLeave } do
		(signal :: RBXScriptSignal):Connect(draw)
	end
	face.Activated:Connect(act)
	draw()
	return {
		base = base, face = face, label = label,
		set = function(new: boolean)
			on = new
			draw()
		end,
		tint = function(color: Color3)
			plain = color
			draw()
		end,
	}
end

-- Yellow and black stripes for the edge of something dangerous.
function Hardware.hazard(item: GuiObject, turn: number?)
	local keys = {}
	for i = 0, 8 do
		local color = if i % 2 == 0 then Kit.YELLOW else Hardware.INK
		table.insert(keys, ColorSequenceKeypoint.new(i / 9, color))
		table.insert(keys, ColorSequenceKeypoint.new(if i == 8 then 1 else (i + 1) / 9 - 0.002, color))
	end
	item.BackgroundColor3 = Kit.WHITE
	make("UIGradient", { Color = ColorSequence.new(keys), Rotation = turn or 20 }, item)
end

-- A warning triangle with rounded corners, or a round sign, depending on what the message is.
function Hardware.sign(parent: Instance, at: UDim2, size: number, kind: string): Frame
	local all = make("Frame", { Name = "Sign", AnchorPoint = Vector2.new(0.5, 0.5), Position = at, Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, ZIndex = 5 }, parent)
	local name = if kind == "good" then "Good" elseif kind == "info" then "Info" elseif kind == "danger" then "Danger" else "Warn"
	if Sticker.known(name) then
		Sticker.icon(all, name, UDim2.fromScale(0.5, 0.5), size * 1.05)
		return all
	end
	if kind == "good" or kind == "info" then
		Hardware.lamp(all, UDim2.fromScale(0.5, 0.5), size * 0.86).set(Kit.Signal[kind], if kind == "good" then "Tick" else "Info")
		return all
	end
	for layer, spec in { { Hardware.INK, 1 }, { Kit.Signal[kind], 0.72 } } :: { { any } } do
		for i = 0, 19 do -- a stack of bars that gets wider towards the bottom
			local share = (i + 1.6) / 21
			round(make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.58 + (i / 19 - 0.58) * 0.84 * spec[2]), Size = UDim2.new(share * spec[2], 0, 0.05 * spec[2], 1), BackgroundColor3 = spec[1], ZIndex = layer }, all), 2)
		end
	end
	Hardware.icon(all, "Bang", UDim2.fromScale(0.5, 0.6), size * 0.42, if kind == "danger" then Kit.WHITE else Hardware.INK)
	return all
end

export type Bay = { base: Frame, face: TextButton, view: ViewportFrame, set: (string?, number?, string?, { string }?) -> (), mark: (boolean) -> (), lift: (boolean) -> () }

-- One small diamond for every step of rarity, so nobody has to tell the colours apart. x: the left edge, or the right one with right.
function Hardware.pips(parent: Instance, x: number, y: number, rank: number, color: Color3, size: number, right: boolean?, order: number?)
	for i = 1, rank do
		local pip = make("Frame", {
			Name = "Pip", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(size, size), Rotation = 45, BackgroundColor3 = color, ZIndex = order or 6,
			Position = if right then UDim2.new(1, -x - (rank - i + 0.5) * size * 1.6, 0, y) else UDim2.fromOffset(x + (i - 0.5) * size * 1.6, y),
		}, parent)
		make("UIStroke", { Color = Hardware.INK, Thickness = 1 }, pip)
	end
end

-- One line about an item for a paper note: its name in colours, its rarity, and a joke where there is room for one.
function Hardware.about(kind: string, mutations: { string }?): string
	local look, rarity = RunConfig.Loot[kind], Items.rarity(kind)
	local words = Mutations.rich(look.name, kind, mutations, true)
	if rarity then
		words ..= ` · {rarity.id}`
	end
	local odd = mutations and mutations[#mutations]
	local joke = odd and Mutations.Rows[odd].joke
	if joke and #Mutations.title(look.name, mutations) + #joke < 58 then
		words ..= ` · {joke}`
	end
	return words
end

-- A deep dark compartment: the item itself, turned a little, its price tag, or an open hand when it is empty.
-- high: for a compartment that is wider than it is high. Its price tag hangs in the corner. mark shows it as the place to drop something, lift
-- leaves it empty while its item is being dragged.
local WELL_TOP, WELL_LOW = Color3.fromHex("0A4B44"), Color3.fromHex("12806E") -- teal, like the inside of the lunch box
function Hardware.bay(parent: Instance, name: string, size: number, act: () -> (), high: number?, glass: boolean?): Bay
	local tall = high or size
	local base = make("Frame", { Name = name, Size = UDim2.fromOffset(size, tall), BackgroundTransparency = 1 }, parent)
	local rim = Kit.box(base, 0, 0, size, tall, Color3.fromHex("3FD9B4"), 11)
	local edge = make("UIStroke", { Color = Hardware.INK, Thickness = 1.5 }, rim)
	shade(rim, 0.7, 1) -- light on the lower edge, so it looks sunk in
	local face = make("TextButton", { Name = "Face", Position = UDim2.fromOffset(4, 4), Size = UDim2.fromOffset(size - 8, tall - 8), BackgroundColor3 = Kit.WHITE, Text = "", AutoButtonColor = false }, base)
	round(face, 8)
	local ground = make("UIGradient", { Color = ColorSequence.new(WELL_TOP, WELL_LOW), Rotation = 90 }, face)
	local hand = Hardware.hand(face, UDim2.fromScale(0.5, 0.52), math.min(size, tall) * 0.5, Color3.fromHex("3E9C88"))
	local rest = { edge.Color, edge.Thickness, edge.Transparency } :: { any }
	local low = WELL_LOW
	if glass then -- a pocket during a contract: nothing but a pane with a thin line around it
		edge:Destroy()
		edge = Hardware.glass(rim)
		rest = { edge.Color, edge.Thickness, edge.Transparency }
		rim.BackgroundTransparency, face.BackgroundTransparency, face.Position, face.Size = 1, GLASS, UDim2.fromOffset(0, 0), UDim2.fromScale(1, 1)
		;(face:FindFirstChildOfClass("UICorner") :: UICorner).CornerRadius = UDim.new(0, 11)
		low = Hardware.INK
		ground.Color = ColorSequence.new(low)
		hand:ClearAllChildren() -- an empty pocket is simply empty
	end
	local view = make("ViewportFrame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -4, 1, -12), BackgroundTransparency = 1, Ambient = Color3.fromHex("C8C8C8"), LightColor = Kit.WHITE, LightDirection = Vector3.new(-1, -1.4, -0.8) }, face)
	local marks = make("Frame", { Name = "Marks", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 6 }, face)
	local tag = if glass then make("Frame", { Name = "Price", Position = UDim2.fromOffset(size - 43, tall - 16), Size = UDim2.fromOffset(46, 18), BackgroundTransparency = 1 }, base) else Hardware.tag(base, size - 45, tall - 17, 46, 18, 6, 0, 1.5)
	tag.Rotation, tag.ZIndex = -6, 7
	local price = Kit.text(tag, "", 9, 0, 35, 18, 14, Color3.fromHex("17694A"), Enum.TextXAlignment.Center)
	price.ZIndex, price.TextTruncate = 5, Enum.TextTruncate.None
	if glass then
		price.TextColor3, price.FontFace = Sticker.MINT, Kit.COMIC
		make("UIStroke", { Color = Hardware.INK, Thickness = 2 }, price)
	end
	tag.Visible = false
	face.Activated:Connect(act)
	local shown: string? = nil
	local lifted = false -- its item is being dragged, and stays out of here however often the screen is drawn meanwhile
	local function fill()
		local there = shown ~= nil and not lifted
		view.Visible, tag.Visible, hand.Visible, marks.Visible = there, there, not there, there
	end
	return {
		base = base, face = face, view = view,
		mark = function(on: boolean)
			edge.Color, edge.Thickness, edge.Transparency = if on then Kit.YELLOW else rest[1], if on then 4 else rest[2], if on then 0 else rest[3]
		end,
		lift = function(on: boolean)
			lifted = on
			fill()
		end,
		set = function(kind: string?, value: number?, caption: string?, mutations: { string }?)
			price.Text = caption or (if value then RunText.money(value) else "")
			price.TextSize = if #price.Text > 6 then 10 else 14
			local odd = mutations or {}
			local key = if kind then `{kind} {table.concat(odd, ",")}` else nil
			if key == shown then
				return
			end
			shown = key
			fill()
			view:ClearAllChildren()
			marks:ClearAllChildren()
			local rarity = if kind then Items.rarity(kind) else nil
			ground.Color = ColorSequence.new(if glass then low else WELL_TOP, low:Lerp(if rarity then rarity.color else low, if glass then 0.6 else 0.34))
			if rarity then
				Hardware.pips(marks, 3, 7, rarity.rank, rarity.color, if glass then 4 else 5, not glass)
			end
			for i, id in odd do -- a dot in the colour of each mutation, under the lamp
				if i <= 3 then
					local dot = make("Frame", { Name = "Mutation", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(7, 15 + i * 10), Size = UDim2.fromOffset(7, 7), BackgroundColor3 = Mutations.Rows[id].color, ZIndex = 6 }, marks)
					round(dot, 4)
					make("UIStroke", { Color = Hardware.INK, Thickness = 1 }, dot)
				end
			end
			if kind then
				local item = LootArt.make(kind, mutations)
				local large = math.clamp(LootArt.scale(kind, mutations), 0.65, 1.2) -- you see that it is huge, and still all of it
				local far = item.Size.Magnitude * (if high then 1.45 else 1.75) / large
				MutationLook.paint(item, mutations)
				item:PivotTo(CFrame.Angles(0, math.rad(35), 0) * MutationLook.pose(mutations))
				item.Parent = view
				local camera = Instance.new("Camera")
				camera.FieldOfView = 30
				camera.CFrame = CFrame.lookAt(Vector3.new(0, 0.45, 1) * far, Vector3.zero)
				camera.Parent, view.CurrentCamera = view, camera
			end
		end,
	}
end

-- An open crate with steel corners, worn edges, a label plate and a handle. After assets/previews/Concept_Storage_A.png. Returns the crate and its label.
function Hardware.crate(parent: Instance, name: string, x: number, y: number, w: number, h: number, color: Color3): (Frame, TextLabel)
	local all = make("Frame", { Name = name, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1 }, parent)
	local wall = Kit.box(all, 0, 0, w, h, color, 10)
	make("UIStroke", { Color = Hardware.INK, Thickness = 3 }, wall)
	shade(wall, 1, 0.8)
	local worn = Color3.fromHex("6E7378")
	for i, chip in { { 0.24, 0, 26, 4 }, { 0.68, 0, 15, 3 }, { 0, 0.34, 4, 22 }, { 1, 0.62, 4, 30 }, { 0.78, 1, 34, 4 }, { 0.16, 1, 18, 3 }, { 1, 0.24, 3, 14 }, { 0, 0.7, 3, 16 } } do -- where the paint came off
		local mark = make("Frame", { AnchorPoint = Vector2.new(chip[1], chip[2]), Position = UDim2.fromScale(chip[1], chip[2]), Size = UDim2.fromOffset(chip[3], chip[4]), BackgroundColor3 = if i % 3 == 0 then worn:Lerp(color, 0.35) else worn }, wall)
		round(mark, 2)
	end
	local inside = Kit.box(all, 11, 11, w - 22, h - 22, color:Lerp(Hardware.INK, 0.17), 7)
	make("UIStroke", { Color = color:Lerp(Hardware.INK, 0.5), Thickness = 2 }, inside)
	for i, corner in { { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } } do
		local plate = make("Frame", { AnchorPoint = Vector2.new(corner[1], corner[2]), Position = UDim2.new(corner[1], if corner[1] == 0 then -3 else 3, corner[2], if corner[2] == 0 then -3 else 3), Size = UDim2.fromOffset(25, 25), BackgroundColor3 = Hardware.STEEL }, all)
		round(plate, 7)
		shade(plate, 1, 0.72)
		make("UIStroke", { Color = Hardware.INK, Thickness = 2 }, plate)
		Hardware.screw(plate, UDim2.fromScale(0.5, 0.5), 10, i * 40, 2)
	end
	local wide = math.min(w - 44, 250)
	local sign = Hardware.paper(all, w / 2 - wide / 2, -15, wide, 34)
	sign.ZIndex = 4
	for i, at in { 10, wide - 10 } do
		Hardware.screw(sign, UDim2.fromOffset(at, 17), 8, i * 50, 5)
	end
	local label = Kit.text(sign, "", 16, 0, wide - 32, 34, if wide < 230 then 20 else 22, Hardware.INK, Enum.TextXAlignment.Center)
	label.ZIndex = 5
	return all, label
end

return Hardware
