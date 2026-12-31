--!strict
-- A list one can scroll without an end. Only the rows that are seen exist, so a thousand things cost as much as twenty. The same thing keeps
-- its cell while it stays in sight, so what a controller has selected does not jump.
local RunService = game:GetService("RunService")
local Client = script.Parent
local Kit = require(Client:WaitForChild("Kit"))
local Ui = require(Client:WaitForChild("Ui"))

local Shelf = {}
local SPARE = 1 -- rows ready above and below what is seen, so that a controller always finds a next one
local PER_FRAME = 5 -- pictures built in one frame

-- bind: show this thing, or nothing. paint: build its picture, which costs more and may come a moment later.
export type Cell = { base: GuiObject, key: GuiButton?, bind: (thing: any, index: number) -> (), paint: ((thing: any) -> ())? }
export type View = { roll: ScrollingFrame, set: (list: { any }, top: boolean?) -> (), refresh: () -> (), cell: (index: number) -> Cell?, each: ((Cell) -> ()) -> () }

function Shelf.new(parent: Instance, x: number, y: number, w: number, h: number, columns: number, wide: number, high: number, make: (Instance) -> Cell): View
	local roll = Ui.make("ScrollingFrame", {
		Name = "Shelf", Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, ScrollBarThickness = 10, ScrollBarImageColor3 = Kit.CUT.Ink,
		ScrollBarImageTransparency = 0.35, CanvasSize = UDim2.new(), Selectable = false, ScrollingDirection = Enum.ScrollingDirection.Y,
	}, parent) :: ScrollingFrame
	local rows = math.ceil(h / high) + 1 + SPARE * 2
	local pool: { Cell }, shown: { number }, late: { [Cell]: any } = {}, {}, {}
	local list: { any } = {}
	local link: RBXScriptConnection?

	local function paint()
		local done = 0
		for cell, thing in late do
			late[cell] = nil
			if cell.paint then
				cell.paint(thing)
				done += 1
				if done >= PER_FRAME then
					break
				end
			end
		end
		if next(late) == nil and link then
			link:Disconnect()
			link = nil
		end
	end
	local function draw(all: boolean?)
		local scale = math.max(0.01, roll.AbsoluteSize.X / w) -- the canvas counts in pixels of the screen
		local first = math.max(0, math.floor(roll.CanvasPosition.Y / scale / high) - SPARE)
		for i = first * columns + 1, (first + rows) * columns do
			local slot = (i - 1) % (rows * columns) + 1
			local cell = pool[slot]
			local thing = list[i]
			if not cell and thing then
				cell = make(roll)
				pool[slot] = cell
			end
			if cell and (all or shown[slot] ~= i) then
				shown[slot] = i
				cell.base.Visible = thing ~= nil
				late[cell] = nil
				if thing then
					cell.base.Position = UDim2.fromOffset((i - 1) % columns * wide, (i - 1) // columns * high)
					cell.base.LayoutOrder = i
					cell.bind(thing, i)
					late[cell] = thing
					link = link or RunService.PreRender:Connect(paint)
				end
			end
		end
	end
	roll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		draw()
	end)
	roll:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		draw()
	end)
	roll.Destroying:Once(function()
		if link then
			link:Disconnect()
			link = nil
		end
	end)
	return {
		roll = roll,
		set = function(new, top)
			list = new
			roll.CanvasSize = UDim2.fromOffset(0, math.ceil(#new / columns) * high)
			if top then
				roll.CanvasPosition = Vector2.zero
			end
			draw(true)
		end,
		refresh = function() -- the same things, but something about them changed
			for slot, cell in pool do
				local thing = list[shown[slot] or 0]
				if thing then
					cell.bind(thing, shown[slot])
				end
			end
		end,
		cell = function(index)
			local slot = (index - 1) % (rows * columns) + 1
			return if shown[slot] == index then pool[slot] else nil
		end,
		each = function(act)
			for _, cell in pool do
				act(cell)
			end
		end,
	}
end

return Shelf
