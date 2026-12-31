--!strict
-- Small pictures for the office screens. Plain signs are put together from Frames, so they need no upload. Goods and gamepasses are drawn,
-- as cells of two sheets that scripts/art/lobby_parts.py writes.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Common = ReplicatedStorage:WaitForChild("Common")
local Shop = require(Common:WaitForChild("Shop"))
local Kit = require(script.Parent:WaitForChild("Kit"))
local Ui = require(script.Parent:WaitForChild("Ui"))

local Icons = {}
local make = Ui.make
local HOLE = -1

-- x and y of the middle, width and height as shares of the size, turn, and how round the ends are. A seventh number makes a ring that
-- thick, or a HOLE that shows the colour behind the sign.
local SIGNS: { [string]: { { number } } } = {
	Bag = { { 0.5, 0.64, 0.8, 0.64, 0, 0.12 }, { 0.5, 0.3, 0.38, 0.44, 0, 0.5, 0.09 } },
	Cup = { { 0.5, 0.27, 0.84, 0.32, 0, 0.5, 0.09 }, { 0.5, 0.22, 0.56, 0.36, 0, 0.1 }, { 0.5, 0.38, 0.56, 0.44, 0, 0.5 }, { 0.5, 0.68, 0.15, 0.3, 0, 0 }, { 0.5, 0.87, 0.56, 0.16, 0, 0.3 } },
	Gear = { { 0.5, 0.5, 1, 0.24, 0, 0.2 }, { 0.5, 0.5, 1, 0.24, 45, 0.2 }, { 0.5, 0.5, 1, 0.24, 90, 0.2 }, { 0.5, 0.5, 1, 0.24, 135, 0.2 }, { 0.5, 0.5, 0.74, 0.74, 0, 0.5 }, { 0.5, 0.5, 0.32, 0.32, 0, 0.5, HOLE } },
	Tick = { { 0.3, 0.64, 0.4, 0.17, 45, 0.5 }, { 0.62, 0.5, 0.72, 0.17, -50, 0.5 } },
	Cross = { { 0.5, 0.5, 1, 0.2, 45, 0.4 }, { 0.5, 0.5, 1, 0.2, -45, 0.4 } },
	Lock = { { 0.5, 0.34, 0.5, 0.56, 0, 0.5, 0.12 }, { 0.5, 0.68, 0.8, 0.56, 0, 0.16 }, { 0.5, 0.66, 0.14, 0.24, 0, 0.5, HOLE } },
	More = { { 0.5, 0.5, 0.9, 0.2, 0, 0.4 }, { 0.5, 0.5, 0.2, 0.9, 0, 0.4 } },
	-- Box, lid, the ribbon down the middle, and the two loops of the bow.
	Gift = { { 0.5, 0.73, 0.8, 0.5, 0, 0.1 }, { 0.5, 0.42, 0.98, 0.21, 0, 0.2 }, { 0.5, 0.65, 0.13, 0.66, 0, 0, HOLE }, { 0.5, 0.55, 0.8, 0.05, 0, 0, HOLE }, { 0.32, 0.18, 0.28, 0.17, 24, 0.5, 0.09 }, { 0.68, 0.18, 0.28, 0.17, -24, 0.5, 0.09 } },
	Back = { { 0.56, 0.5, 0.84, 0.19, 0, 0.4 }, { 0.3, 0.33, 0.56, 0.19, -45, 0.4 }, { 0.3, 0.67, 0.56, 0.19, 45, 0.4 } }, -- turned by 180 it points forward
}

function Icons.sign(parent: Instance, name: string, at: UDim2, size: number, color: Color3, hole: Color3?): Frame
	local all = make("Frame", { Name = name, AnchorPoint = Vector2.new(0.5, 0.5), Position = at, Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1 }, parent)
	for _, bar in SIGNS[name] do
		local ring = bar[7]
		local bit = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(bar[1], bar[2]), Size = UDim2.fromScale(bar[3], bar[4]), Rotation = bar[5], BackgroundColor3 = if ring == HOLE then hole or Kit.CUT.White else color }, all)
		if bar[6] > 0 then
			make("UICorner", { CornerRadius = UDim.new(bar[6], 0) }, bit)
		end
		if ring and ring > 0 then
			bit.BackgroundTransparency = 1
			make("UIStroke", { Color = color, Thickness = math.max(1.5, size * ring), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, bit)
		end
	end
	return all
end

-- The cells of OfficeGoods.png from left to right, six in a row of 170 pixels each.
local GOODS = {
	"Trainers", "Soles", "Headlamp", "AlarmClock", "Gloves", "Manners",
	"Pocket", "Compass", "EnergyBar", "Batteries", "Biscuit", "WakeCall",
	"Doughnuts", "SpareTool", "Glow", "BobbleBoss", "BobbleDuck", "LavaLamp",
	"DeskPlant", "PosterDuck", "PosterCalm", "CuckooClock", "MugBoss", "MugDuck",
}
local PASSES = { "CrewCoffee", "NightShift", "FirstAid", "PackedLunch", "GoldBadge", "Monster" } -- OfficePasses.png, three in a row of 340

local function cell(parent: Instance, sheet: string, list: { string }, id: string, columns: number, wide: number, at: UDim2, size: number): ImageLabel
	local i = (table.find(list, id) or 1) - 1
	local item = Kit.art(parent, sheet, 0, 0, size, size)
	item.AnchorPoint, item.Position = Vector2.new(0.5, 0.5), at
	item.ImageRectOffset, item.ImageRectSize = Vector2.new(i % columns * wide, i // columns * wide), Vector2.new(wide, wide)
	return item
end

function Icons.pass(parent: Instance, id: string, at: UDim2, size: number): ImageLabel
	return cell(parent, "Passes", PASSES, id, 3, 340, at, size)
end

local RAINBOW = { "FF6A5C", "FFB04A", "FFE27A", "65F5BE", "5FC8FF", "B08CFF" }

function Icons.colors(item: Shop.Item): ColorSequence
	if item.color == "Rainbow" then
		local keys = {}
		for i, hex in RAINBOW do
			table.insert(keys, ColorSequenceKeypoint.new((i - 1) / (#RAINBOW - 1), Color3.fromHex(hex)))
		end
		return ColorSequence.new(keys)
	end
	local first = Color3.fromHex(item.color or "FFFFFF")
	return ColorSequence.new(first, if item.color2 then Color3.fromHex(item.color2) else first)
end

-- One thing of the shop, whatever it is: a drawn picture, a lamp in its colour, a trail as three brush strokes, or a title as a name badge.
function Icons.goods(parent: Instance, item: Shop.Item, at: UDim2, size: number): Frame
	local all = make("Frame", { Name = item.id, AnchorPoint = Vector2.new(0.5, 0.5), Position = at, Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1 }, parent)
	local middle = UDim2.fromScale(0.5, 0.5)
	if item.slot == "Glow" or item.slot == "Torch" then
		local halo = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = middle, Size = UDim2.fromScale(0.96, 0.96), BackgroundColor3 = Color3.new(1, 1, 1) }, all)
		make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, halo)
		make("UIGradient", { Color = Icons.colors(item) }, halo)
		cell(all, "Goods", GOODS, if item.slot == "Glow" then "Glow" else "Headlamp", 6, 170, middle, size * 0.78)
	elseif item.slot == "Trail" then
		for i, stroke in { { 0.52, 0.28, 0.8 }, { 0.48, 0.52, 0.94 }, { 0.54, 0.76, 0.7 } } do
			local brush = Kit.art(all, "Strip", 0, 0, 1, 1)
			brush.AnchorPoint, brush.Position, brush.Size, brush.Rotation = Vector2.new(0.5, 0.5), UDim2.fromScale(stroke[1], stroke[2]), UDim2.fromScale(stroke[3], 0.2), -8 + i * 2
			make("UIGradient", { Color = Icons.colors(item) }, brush)
		end
	elseif item.slot == "Title" then
		local badge = Kit.piece(all, "Scrap", 0, size * 0.24, size, size * 0.52, Kit.CUT.Ink, -3, 2, 3)
		make("TextLabel", { Position = UDim2.fromScale(0.05, 0.08), Size = UDim2.fromScale(0.9, 0.84), BackgroundTransparency = 1, Text = item.words or item.name, TextColor3 = Color3.fromHex(item.color or "FFFFFF"), FontFace = Kit.HEAVY, TextScaled = true, TextWrapped = true }, badge.face)
	else
		cell(all, "Goods", GOODS, item.id, 6, 170, middle, size)
	end
	return all
end

return Icons
