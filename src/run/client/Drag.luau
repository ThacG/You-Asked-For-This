--!strict
-- Dragging things from one compartment to another with a mouse or a finger. A press that hardly moves stays a tap for the button itself.
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent
local Hardware = require(Client:WaitForChild("Hardware")) :: any
local Ui = require(Client:WaitForChild("Ui")) :: any

local Drag = {}

export type Cell = { bay: any, place: string, slot: number }

local START = 9 -- pixels before a press becomes a drag

-- The locker and the cargo lie in the same place on the screen, and only one of them is there to see.
local function seen(object: GuiObject): boolean
	local at: Instance? = object
	while at and at:IsA("GuiObject") do
		if not at.Visible then
			return false
		end
		at = at.Parent
	end
	return true
end

-- can: whether something lies in that cell to pull out. drop: from the first cell onto the second one.
-- Returns whether a drag is going on, so that its release does not count as a tap, and a way to let go at once.
function Drag.watch(gui: ScreenGui, cells: { Cell }, can: (Cell) -> boolean, drop: (Cell, Cell) -> ()): (() -> boolean, () -> ())
	local held: { cell: Cell, input: InputObject, at: Vector3 }? = nil
	local ghost: any = nil
	local over: Cell? = nil

	local function under(at: Vector3): Cell?
		for _, cell in cells do
			local base = cell.bay.base :: GuiObject
			local from, size = base.AbsolutePosition, base.AbsoluteSize
			if at.X >= from.X and at.Y >= from.Y and at.X <= from.X + size.X and at.Y <= from.Y + size.Y and seen(base) then
				return cell
			end
		end
		return nil
	end
	local function mark(cell: Cell?)
		if over ~= cell then
			if over then
				over.bay.mark(false)
			end
			if cell then
				cell.bay.mark(true)
			end
			over = cell
		end
	end
	local function stop()
		mark(nil)
		if held and ghost then
			held.cell.bay.lift(false)
			ghost:Destroy()
		end
		held = nil
		task.defer(function() -- the button hears of the release in the same moment
			ghost = nil
		end)
	end
	local function follow(at: Vector3)
		local now = held :: any
		if not ghost then
			if (at - now.at).Magnitude < START then
				return
			end
			local size = now.cell.bay.view.AbsoluteSize
			ghost = now.cell.bay.view:Clone()
			ghost.Name, ghost.AnchorPoint, ghost.Size, ghost.ZIndex = "Dragged", Vector2.new(0.5, 0.5), UDim2.fromOffset(size.X * 1.35, size.Y * 1.35), 60
			ghost.Parent = gui
			now.cell.bay.lift(true)
		end
		ghost.Position = UDim2.fromOffset(at.X, at.Y)
		local cell = under(at)
		mark(if cell ~= now.cell then cell else nil)
	end

	for _, cell in cells do
		(cell.bay.face :: GuiObject).InputBegan:Connect(function(input)
			if not held and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and can(cell) then
				held = { cell = cell, input = input, at = input.Position }
			end
		end)
	end
	UserInputService.InputChanged:Connect(function(input)
		if held and (input == held.input or (input.UserInputType == Enum.UserInputType.MouseMovement and held.input.UserInputType == Enum.UserInputType.MouseButton1)) then
			follow(input.Position)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if held and (input == held.input or (input.UserInputType == Enum.UserInputType.MouseButton1 and held.input.UserInputType == input.UserInputType)) then
			local from, to = held.cell, if ghost then under(input.Position) else nil
			stop()
			if to and to ~= from then
				drop(from, to)
			end
		end
	end)
	return function()
		return ghost ~= nil
	end, stop
end

-- A little hop when something new lies in a compartment.
function Drag.hop(item: GuiObject)
	if Ui.calm() then
		return
	end
	local scale = item:FindFirstChildOfClass("UIScale") or Ui.make("UIScale", {}, item)
	scale.Scale = 0.82
	game:GetService("TweenService"):Create(scale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

return Drag
