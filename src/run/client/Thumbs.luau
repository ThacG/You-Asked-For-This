--!strict
-- Where the thumb buttons go on a touch screen. The run and the tutorial share it.
local Kit = require(script.Parent:WaitForChild("Kit")) :: any

local Thumbs = {}

-- Where the thumb buttons go: around Roblox's own jump button, so nothing hides behind anything. SPRINT above it, TORCH above that,
-- SNEAK to its left, DROP over SNEAK and POINT over DROP.
function Thumbs.place(gui: ScreenGui, item: GuiObject, spot: string)
	Kit.fit(gui, item)
	local scale = item:FindFirstChildOfClass("UIScale") :: UIScale
	item.AnchorPoint = Vector2.new(0.5, 0.5)
	local followed: GuiObject? = nil
	local function update()
		local view = gui.AbsoluteSize
		local wide = math.min(view.X, view.Y) > 500
		local x, y, half = if wide then 110 else 60, if wide then 150 else 55, if wide then 60 else 35 -- the same sums as in Roblox's TouchJump
		local touch = (gui.Parent :: Instance):FindFirstChild("TouchGui")
		local jump = touch and touch:FindFirstChild("JumpButton", true) :: GuiObject?
		if jump and jump ~= followed then -- it moves after the screen has turned or changed its size
			followed = jump
			jump:GetPropertyChangedSignal("AbsolutePosition"):Connect(update)
		end
		if jump and jump.AbsoluteSize.X > 0 and jump.AbsolutePosition.X < view.X then
			local corner, middle = gui.AbsolutePosition + view, jump.AbsolutePosition + jump.AbsoluteSize / 2
			x, y, half = corner.X - middle.X, corner.Y - middle.Y, jump.AbsoluteSize.X / 2
		end
		local size = item.Size.X.Offset * scale.Scale
		local side, up = half + 9 + size / 2, half + 9 + size / 2
		item.Position = if spot == "Sprint" then UDim2.new(1, -x, 1, -y - up)
			elseif spot == "Torch" then UDim2.new(1, -x, 1, -y - up - size - 8)
			elseif spot == "Point" then UDim2.new(1, -x - side, 1, -y - up - size - 8)
			elseif spot == "Sneak" then UDim2.new(1, -x - side, 1, -y)
			else UDim2.new(1, -x - side, 1, -y - up)
	end
	scale:GetPropertyChangedSignal("Scale"):Connect(update)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
	item:GetPropertyChangedSignal("Visible"):Connect(update)
	local screens = gui.Parent :: Instance
	screens.ChildAdded:Connect(function(child) -- the jump button comes with every new character
		if child.Name == "TouchGui" then
			task.delay(0.5, update)
		end
	end)
	update()
end

return Thumbs
