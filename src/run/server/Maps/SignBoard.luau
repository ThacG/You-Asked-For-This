--!strict
-- Draws the signs of the way back: somebody running, an arrow, and on the plate over a door the word of the place. Where they hang and
-- which way they point is decided in Signs. They light themselves, so they can be read in a blackout.
local Signs = require(script.Parent.Parent.Signs)

local SignBoard = {}

local FONT = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold)
local PIXELS = 40 -- for a stud
-- Bars in a square: x and y of the middle, width and height, turn. Somebody running to the right, and an arrow to the right.
local RUNNER = {
	{ 0.64, 0.13, 0.2, 0.2, 0 }, { 0.5, 0.4, 0.18, 0.42, 20 }, { 0.7, 0.4, 0.3, 0.09, 22 }, { 0.3, 0.36, 0.3, 0.09, -32 },
	{ 0.58, 0.66, 0.32, 0.12, 28 }, { 0.71, 0.84, 0.1, 0.28, 4 }, { 0.38, 0.72, 0.12, 0.34, 30 }, { 0.18, 0.88, 0.28, 0.1, 8 },
}
local ARROW = { { 0.46, 0.5, 0.8, 0.17, 0 }, { 0.7, 0.33, 0.48, 0.17, 45 }, { 0.7, 0.67, 0.48, 0.17, -45 } }
local NORMAL = { Front = Enum.NormalId.Front, Back = Enum.NormalId.Back, Left = Enum.NormalId.Left, Right = Enum.NormalId.Right }

local function picture(parent: Instance, bars: { { number } }, at: UDim2, size: number, turn: number, mirror: boolean, color: Color3)
	local all = Instance.new("Frame")
	all.AnchorPoint, all.Position, all.Size, all.BackgroundTransparency, all.Rotation = Vector2.new(0.5, 0.5), at, UDim2.fromOffset(size, size), 1, turn
	for _, bar in bars do
		local bit = Instance.new("Frame")
		bit.AnchorPoint, bit.Position, bit.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(if mirror then 1 - bar[1] else bar[1], bar[2]), UDim2.fromScale(bar[3], bar[4])
		bit.Rotation, bit.BackgroundColor3, bit.BorderSizePixel = if mirror then -bar[5] else bar[5], color, 0
		if bar[3] == bar[4] then -- only the head is round. There are a hundred signs in a hotel, so every piece counts
			local round = Instance.new("UICorner")
			round.CornerRadius, round.Parent = UDim.new(0.5, 0), bit
		end
		bit.Parent = all
	end
	all.Parent = parent
end

-- on: the board. face: who reads it stands on that side. way: where the way goes on, in the world and flat. arrow: see Signs.Mark.
function SignBoard.face(on: BasePart, face: "Front" | "Back" | "Left" | "Right", way: Vector3, arrow: string, look: Signs.Look, words: string?)
	local out = on.CFrame:VectorToWorldSpace(Vector3.fromNormalId(NORMAL[face]))
	local side = Signs.side(out.X, out.Z, way.X, way.Z)
	local wide, high = (if face == "Front" or face == "Back" then on.Size.X else on.Size.Z) * PIXELS, on.Size.Y * PIXELS
	local ink, left = Color3.fromHex(look.ink), side < 0
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Face, gui.PixelsPerStud, gui.SizingMode, gui.LightInfluence, gui.MaxDistance = "Sign", NORMAL[face], PIXELS, Enum.SurfaceGuiSizingMode.PixelsPerStud, 0, 140
	if not look.wood then
		local light = Instance.new("Frame")
		light.Name, light.Position, light.Size, light.BackgroundColor3, light.BorderSizePixel = "Light", UDim2.fromOffset(4, 4), UDim2.new(1, -8, 1, -8), Color3.fromHex(look.back), 0
		light.Parent = gui
	end
	local size = high * 0.78
	local first, last = UDim2.new(0, size * 0.62 + 4, 0.5, 0), UDim2.new(1, -size * 0.62 - 4, 0.5, 0)
	picture(gui, RUNNER, if left then last else first, size, 0, left, ink)
	-- Straight on points up, as on real signs, and stairs point up or down to the side.
	local turn = if arrow == "Up" then -45 elseif arrow == "Down" then 45 elseif side == 0 then -90 else 0
	picture(gui, ARROW, if left then first else last, size * 0.9, if left then -turn else turn, left, ink)
	if words and wide > size * 3.4 then
		local label = Instance.new("TextLabel")
		label.AnchorPoint, label.Position, label.Size, label.BackgroundTransparency = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.new(1, -size * 2.5 - 16, 0.62, 0), 1
		label.Text, label.TextColor3, label.TextScaled, label.FontFace, label.Parent = words, ink, true, FONT, gui
	end
	gui.Parent = on
end

-- Makes the board of a mark. block: puts a part into the map, by map coordinates, see Rooms. way: turns a direction of the map into one
-- of the world.
function SignBoard.hang(mark: Signs.Mark, look: Signs.Look, home: Instance, block: (Instance, string, Vector3, Vector3, Color3, { [string]: any }?) -> BasePart, way: (Vector3) -> Vector3, words: string?): BasePart
	local board = block(home, "Exit", Vector3.new(mark.w, mark.h, mark.d), Vector3.new(mark.x, mark.y, mark.z), if look.wood then Color3.fromHex(look.back) else Color3.fromHex("202A26"), {
		CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = if look.wood then Enum.Material.WoodPlanks else Enum.Material.SmoothPlastic,
	})
	local to = way(Vector3.new(mark.toX, 0, mark.toZ))
	for name, normal in NORMAL do
		local out = board.CFrame:VectorToWorldSpace(Vector3.fromNormalId(normal))
		local toward = out:Dot(to)
		-- A plate over a door is read from inside the room, a blade from both sides.
		if if mark.kind == "Door" then toward < -0.5 else math.abs(toward) < 0.5 then
			SignBoard.face(board, name :: any, to, mark.arrow, look, words)
		end
	end
	return board
end

return SignBoard
