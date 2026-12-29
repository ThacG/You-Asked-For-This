--!strict
-- Plain building blocks for UI in the lobby and in runs, in the colours of docs/art/UI_STYLE.md. The final HUD look is not chosen yet.
local Ui = require(script.Parent:WaitForChild("Ui"))

local Kit = {}
local make = Ui.make
local hex = Color3.fromHex

Kit.IVORY, Kit.CHARCOAL, Kit.SLATE, Kit.WELL = hex("EFE6D2"), hex("20262D"), hex("4B565F"), hex("11161B")
Kit.MINT, Kit.YELLOW, Kit.RED, Kit.BLUE, Kit.PAPER = hex("65F5BE"), hex("FFCA38"), hex("C92F2F"), hex("398AFF"), hex("FFFAF0")
Kit.WHITE = Color3.new(1, 1, 1)
Kit.HEAVY = Font.new("rbxasset://fonts/families/FredokaOne.json")
Kit.BOLD = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold)
Kit.Signal = { good = Kit.MINT, warn = Kit.YELLOW, danger = Kit.RED, info = Kit.BLUE } :: { [string]: Color3 }

function Kit.box(parent: Instance, x: number, y: number, w: number, h: number, color: Color3, px: number?): Frame
	local item = make("Frame", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = color }, parent)
	if px then
		make("UICorner", { CornerRadius = UDim.new(0, px) }, item)
	end
	return item
end

function Kit.text(parent: Instance, words: string, x: number, y: number, w: number, h: number, size: number, color: Color3, align: Enum.TextXAlignment?, font: Font?): TextLabel
	return make("TextLabel", {
		Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Text = words, TextSize = size, TextColor3 = color,
		FontFace = font or Kit.HEAVY, TextXAlignment = align or Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
	}, parent)
end

-- A plate on a thick darker lip.
function Kit.plate(parent: Instance, x: number, y: number, w: number, h: number, color: Color3): Frame
	local base = Kit.box(parent, x, y, w, h, color:Lerp(Color3.new(), 0.55), 10)
	local top = Kit.box(base, 0, 0, w, h - 6, color, 10)
	top.Name = "Face"
	return base
end

function Kit.button(parent: Instance, words: string, x: number, y: number, w: number, h: number, color: Color3, ink: Color3, size: number, act: () -> ()): TextButton
	local base = Kit.box(parent, x, y, w, h, color:Lerp(Color3.new(), 0.5), 8)
	base.Name = if words == "" then "Button" else words
	local face = make("TextButton", { Name = "Face", Size = UDim2.new(1, 0, 1, -6), BackgroundColor3 = color, Text = words, TextSize = size, TextColor3 = ink, FontFace = Kit.HEAVY, AutoButtonColor = true, TextTruncate = Enum.TextTruncate.AtEnd }, base)
	make("UICorner", { CornerRadius = UDim.new(0, 8) }, face)
	local function up()
		face.Position = UDim2.new()
	end
	face.MouseButton1Down:Connect(function()
		face.Position = UDim2.fromOffset(0, 4)
	end)
	face.MouseButton1Up:Connect(up)
	face.MouseLeave:Connect(up)
	face.Activated:Connect(act)
	return face
end

-- One scale for every piece. 830 x 345 is the space a design may use, chosen so the smallest text stays at 12 px on the smallest phones.
function Kit.fit(gui: ScreenGui, item: GuiObject)
	Ui.fit(gui, item, 830, 345, 0, 0)
end

function Kit.gui(name: string, order: number): ScreenGui
	local me = game:GetService("Players").LocalPlayer :: Player
	local gui = make("ScreenGui", { Name = name, ResetOnSpawn = false, DisplayOrder = order, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, me:WaitForChild("PlayerGui"))
	local function update()
		gui.Enabled = not me:GetAttribute("InCinematic")
	end
	me:GetAttributeChangedSignal("InCinematic"):Connect(update)
	update()
	return gui
end

return Kit
