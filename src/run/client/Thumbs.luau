--!strict
-- Where the thumb buttons go on a touch screen, in the run and in the tutorial. Everybody may move them and change their size, see ThumbView.
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Common = game:GetService("ReplicatedStorage"):WaitForChild("Common")
local Layout = require(Common:WaitForChild("Layout"))
local Settings = require(Common:WaitForChild("Settings"))
local Ui = require(script.Parent:WaitForChild("Ui")) :: any

local Thumbs = {}
Thumbs.SIZE = 56 -- of every button, before its scale
-- The name of the button, which is also its setting with "Spot" before it, and its picture.
Thumbs.List = { { "Sprint", "Shoe" }, { "Sneak", "Sneak" }, { "Drop", "Drop" }, { "Torch", "Torch" }, { "Point", "Go" }, { "Use", "Use" } }

-- Roblox's own jump button: how far its middle is from the right and the bottom edge, and half its width.
function Thumbs.jump(gui: ScreenGui, found: ((GuiObject) -> ())?): (number, number, number)
	local view = gui.AbsoluteSize
	local wide = math.min(view.X, view.Y) > 500
	local x, y, half = if wide then 110 else 60, if wide then 150 else 55, if wide then 60 else 35 -- the same sums as in Roblox's TouchJump
	local screens = gui.Parent
	local touch = screens and screens:FindFirstChild("TouchGui")
	local jump = touch and touch:FindFirstChild("JumpButton", true) :: GuiObject?
	if jump and found then
		found(jump)
	end
	if jump and jump.AbsoluteSize.X > 0 and jump.AbsolutePosition.X < view.X then
		local corner, middle = gui.AbsolutePosition + view, jump.AbsolutePosition + jump.AbsoluteSize / 2
		x, y, half = corner.X - middle.X, corner.Y - middle.Y, jump.AbsoluteSize.X / 2
	end
	return x, y, half
end

-- What Layout has to know about this screen, for the other parts of it. All of them lie in screens that measure the same.
function Thumbs.screen(gui: ScreenGui): Layout.Env
	local me, bar = Players.LocalPlayer, (GuiService :: any).TopbarInset :: Rect?
	local left = gui.AbsolutePosition.X
	return {
		w = gui.AbsoluteSize.X, h = gui.AbsoluteSize.Y, base = Ui.hud(gui), touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch, phone = Ui.phone(gui),
		compass = ((me:GetAttribute("PerkCompass") or 0) :: number) > 0 and Settings.of(me, "Compass") == true,
		bar = if bar and bar.Width > 0 then { from = bar.Min.X - left, to = bar.Max.X - left } else nil,
	}
end
-- The setting that holds it: one for touch screens, one for everything else.
function Thumbs.setting(): string
	return if UserInputService.PreferredInput == Enum.PreferredInput.Touch then "ScreenTouch" else "ScreenKeys"
end

-- Where a button goes: its middle on the screen and its scale. saved: what its setting says. Usually the buttons lie around the jump button,
-- so nothing hides behind anything. SPRINT above it, TORCH above that, SNEAK to its left, DROP over SNEAK, POINT over DROP and USE,
-- which works the tool in the hand, to the left of DROP. grow: how much larger all of them are in these usual places.
function Thumbs.where(gui: ScreenGui, name: string, saved: any, found: ((GuiObject) -> ())?, grow: number?): (Vector2, number)
	local view = gui.AbsoluteSize
	local scale = Ui.hud(gui) * (grow or 1) -- like the rest of the HUD
	local own = Settings.spot(saved)
	if own then
		scale *= own.size / 100
		local half = Thumbs.SIZE * scale / 2 + 4
		return Vector2.new(math.clamp(own.x / 1000 * view.X, half, math.max(half, view.X - half)), math.clamp(own.y / 1000 * view.Y, half, math.max(half, view.Y - half))), scale
	end
	local x, y, half = Thumbs.jump(gui, found)
	local size = Thumbs.SIZE * scale
	local side = half + 8 + size / 2
	local across = if name == "Sprint" or name == "Torch" then 0 elseif name == "Use" then side + size + 8 else side
	local up = if name == "Sneak" then size * 0.24 elseif name == "Torch" or name == "Point" then side + size + 8 else side
	return Vector2.new(view.X - x - across, view.Y - y - up), scale
end

function Thumbs.place(gui: ScreenGui, item: GuiObject, name: string)
	local me = Players.LocalPlayer
	local scale = Ui.make("UIScale", {}, item)
	item.AnchorPoint = Vector2.new(0.5, 0.5)
	local followed: GuiObject? = nil
	local update: () -> ()
	local function follow(jump: GuiObject) -- it moves after the screen has turned or changed its size
		if jump ~= followed then
			followed = jump
			jump:GetPropertyChangedSignal("AbsolutePosition"):Connect(update)
		end
	end
	function update()
		local at, size = Thumbs.where(gui, name, me:GetAttribute("SetSpot" .. name), follow)
		scale.Scale = size
		item.Position = if me:GetAttribute("MovingThumbs") then UDim2.fromScale(-9, 0) else UDim2.fromOffset(at.X, at.Y) -- ThumbView shows its own
	end
	Ui.sized(gui, update)
	item:GetPropertyChangedSignal("Visible"):Connect(update)
	for _, attribute in { "SetSpot" .. name, "MovingThumbs" } do
		me:GetAttributeChangedSignal(attribute):Connect(update)
	end
	local screens = gui.Parent :: Instance
	screens.ChildAdded:Connect(function(child) -- the jump button comes with every new character
		if child.Name == "TouchGui" then
			task.delay(0.5, update)
		end
	end)
end

return Thumbs
