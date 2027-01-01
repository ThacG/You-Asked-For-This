--!strict
-- The red circle that head office draws around a word of a contract. Hand-drawn: two thin ovals that do not quite meet.
local TweenService = game:GetService("TweenService")

local Client = script.Parent
local Ui = require(Client:WaitForChild("Ui"))

local Advice = {}
local INK_RED = Color3.fromHex("A62222")

-- x, y: the upper left corner of the word on its parent, wide and high: its size. All in the measure of the design.
function Advice.ring(parent: Instance, x: number, y: number, wide: number, high: number): Frame
	local home = Ui.make("Frame", { Name = "AdviceRing", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x + wide / 2, y + high / 2), Size = UDim2.fromOffset(wide + 26, high + 8), BackgroundTransparency = 1, ZIndex = 8 }, parent)
	for i, turn in { -2.5, 1.5 } do
		local oval = Ui.make("Frame", { Name = "Oval", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, (i - 1) * 3, 0.5, (i - 1) * 2), Size = UDim2.fromScale(1, 1), Rotation = turn, BackgroundTransparency = 1, ZIndex = 8 }, home)
		Ui.make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, oval)
		Ui.make("UIStroke", { Color = INK_RED, Thickness = if i == 1 then 3 else 2, Transparency = if i == 1 then 0 else 0.35 }, oval)
	end
	if not Ui.calm() then
		local scale = Ui.make("UIScale", { Scale = 1.35 }, home)
		TweenService:Create(scale, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end
	return home
end

return Advice
