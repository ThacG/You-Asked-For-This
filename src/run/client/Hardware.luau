--!strict
-- Company hardware for the screen: paper tags, screws, rivets and keycaps, after assets/previews/Concept_Prompt_Slots_A.jpg.
-- Plain Frames, so nothing has to be uploaded. The slots and the prompts share these pieces.
local Client = script.Parent
local Kit = require(Client:WaitForChild("Kit")) :: any
local Ui = require(Client:WaitForChild("Ui")) :: any

local Hardware = {}
local make = Ui.make

Hardware.INK = Color3.fromHex("14181C") -- outlines
Hardware.STEEL, Hardware.STEEL_LIGHT, Hardware.STEEL_DARK = Color3.fromHex("5A6570"), Color3.fromHex("8B959D"), Color3.fromHex("333B43")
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
		sheet(tag, Kit.IVORY:Lerp(Color3.fromHex("7A6238"), 0.5), cut, 0, lip, 2)
	end
	sheet(tag, Hardware.INK, cut, line, 0, if lip > 0 then 1 else 2)
	sheet(tag, Kit.IVORY, cut, 0, 0, 3)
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

function Hardware.screw(parent: Instance, at: UDim2, size: number, turn: number, order: number?): Frame
	local head = make("Frame", { Name = "Screw", AnchorPoint = Vector2.new(0.5, 0.5), Position = at, Size = UDim2.fromOffset(size, size), BackgroundColor3 = Hardware.STEEL_LIGHT, ZIndex = order or 4 }, parent)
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

return Hardware
