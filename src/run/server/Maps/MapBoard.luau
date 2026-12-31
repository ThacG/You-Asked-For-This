--!strict
-- The map beside the capsule, in every place: a true plan with the name of every room or part of the land. Up is away from the capsule.
-- What is hidden (see Backrooms/Secrets) is never on it, and neither is the thing of the contract.
local MapBoard = {}

export type Area = { x: number, z: number, w: number, d: number, name: string?, color: Color3 } -- in map space. No name: only ground
type Look = { title: string, stairs: { { x: number, z: number, up: boolean } }?, foot: { string }? } -- foot: lines about the other floors

local INK, PAPER, MINT, YELLOW = Color3.fromHex("202A3A"), Color3.fromHex("F6F1E4"), Color3.fromHex("4FD6A0"), Color3.fromHex("FFC93A")
local FONT = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold)
local TITLE, LINE, DOOR = 0.1, 0.06, 22 -- shares of the height, and how deep the strip of the capsule is

-- Every kind of room gets a tone of its own, so neighbours can be told apart.
function MapBoard.tone(base: Color3, kind: string): Color3
	local sum = 0
	for i = 1, #kind do
		sum = (sum * 31 + string.byte(kind, i)) % 997
	end
	local hue, full, bright = base:ToHSV()
	return Color3.fromHSV((hue + (sum % 7 - 3) * 0.035) % 1, math.clamp(full * 0.7 + 0.08, 0.12, 0.45), math.clamp(bright, 0.62, 0.8) + sum % 5 * 0.045)
end

function MapBoard.draw(board: BasePart, areas: { Area }, look: Look)
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Face, gui.PixelsPerStud, gui.SizingMode, gui.LightInfluence, gui.MaxDistance = "Map", Enum.NormalId.Front, 60, Enum.SurfaceGuiSizingMode.PixelsPerStud, 0.1, 120
	local foot = look.foot or {}
	local wide, high = board.Size.X * 0.95, board.Size.Y * (0.94 - TITLE - #foot * LINE) -- studs for the plan itself
	local left, right, far = -20, 20, 40
	for _, one in areas do
		left, right, far = math.min(left, one.x - one.w / 2), math.max(right, one.x + one.w / 2), math.max(far, one.z + one.d / 2)
	end
	local scale = math.min(wide / (right - left), high / (far + DOOR))
	local middle, low = (left + right) / 2, board.Size.Y * (0.03 + #foot * LINE) + (high - (far + DOOR) * scale) / 2
	local function label(words: string, x: number, y: number, w: number, h: number, ink: Color3, back: Color3?, most: number): TextLabel -- middle and size in shares of the board
		local item = Instance.new("TextLabel")
		item.AnchorPoint, item.Position, item.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(x, y), UDim2.new(w, if back then -4 else 0, h, if back then -4 else 0)
		item.BackgroundTransparency, item.BorderSizePixel = if back then 0 else 1, 0
		item.BackgroundColor3 = back or INK
		item.Text, item.TextColor3, item.TextScaled, item.TextWrapped, item.FontFace = words, ink, true, true, FONT
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize, limit.Parent = most, item
		item.Parent = gui
		return item
	end
	local function at(x: number, z: number): (number, number)
		return 0.5 + (x - middle) * scale / board.Size.X, 1 - (low + (z + DOOR) * scale) / board.Size.Y
	end
	label(look.title, 0.5, 0.02 + TITLE / 2, 0.92, TITLE * 0.8, PAPER, nil, 60)
	for _, one in areas do
		local x, y = at(one.x, one.z)
		label(one.name or "", x, y, one.w * scale / board.Size.X, one.d * scale / board.Size.Y, INK, one.color, 34)
	end
	for _, one in look.stairs or {} do
		local x, y = at(one.x, one.z)
		label(if one.up then "▲" else "▼", x, y, 22 * scale / board.Size.X, 22 * scale / board.Size.Y, INK, YELLOW, 40).ZIndex = 2
	end
	local x, y = at(0, -DOOR / 2)
	label("YOU ARE HERE", x, y, math.min(0.6, 110 * scale / board.Size.X), DOOR * scale / board.Size.Y, INK, MINT, 34)
	for i, line in foot do
		label(line, 0.5, 1 - 0.015 - (#foot - i + 0.5) * LINE, 0.95, LINE * 0.86, PAPER, nil, 30)
	end
	gui.Parent = board
end

return MapBoard
