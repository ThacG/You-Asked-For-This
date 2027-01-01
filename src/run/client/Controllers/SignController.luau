--!strict
-- Signs that somebody wears around their neck, see StoryService.sign. Everybody else sees the sign itself. Its wearer would only see the back
-- of it, across the lower part of the screen, so for them it is hidden and a small label in a corner says the same all the time.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local Client = script.Parent.Parent
local Hardware = require(Client:WaitForChild("Hardware"))
local Kit = require(Client:WaitForChild("Kit")) :: any
local Ui = require(Client:WaitForChild("Ui")) :: any

local SignController = {}

local WIDE, HIGH = 168, 54
local me = Players.LocalPlayer
local label: { gui: ScreenGui, board: Frame, word: TextLabel, stripe: Frame, rest: UDim2 }?

-- Its words may arrive later than the sign.
local function hide(part: Instance)
	if not part:IsA("BasePart") or part:GetAttribute("Wearer") ~= me.UserId then
		return
	end
	local function off(item: Instance)
		if item:IsA("SurfaceGui") then
			item.Enabled = false
		end
	end
	part.LocalTransparencyModifier = 1
	part.ChildAdded:Connect(off)
	for _, item in part:GetChildren() do
		off(item)
	end
end

local function build(): any
	local gui = Kit.gui("RunSign", 3)
	local rest = UDim2.new(1, -12, 0, 66) -- on the right, under the gear. Letters lie on the left
	local board = Ui.make("Frame", { Name = "Sign", AnchorPoint = Vector2.new(1, 0), Position = rest, Size = UDim2.fromOffset(WIDE, HIGH), BackgroundTransparency = 1 }, gui)
	Kit.fit(gui, board)
	local paper = Hardware.paper(board, 0, 0, WIDE, HIGH)
	local stripe = Kit.box(paper, 0, 0, 12, HIGH, Kit.IVORY, 3)
	stripe.ZIndex = 4
	local head = Kit.text(paper, "YOU ARE", 22, 5, WIDE - 34, 15, 13, Kit.SLATE, nil, Kit.BOLD)
	local word = Kit.text(paper, "", 22, 18, WIDE - 34, 32, 28, Kit.CHARCOAL)
	head.ZIndex, word.ZIndex = 5, 5
	Hardware.screw(paper, UDim2.new(1, -10, 0, 10), 8, 35, 5)
	return { gui = gui, board = board, word = word, stripe = stripe, rest = rest }
end

local function show()
	local text = me:GetAttribute("SignText")
	if type(text) ~= "string" or text == "" then
		if label then
			Kit.show(label.gui, false)
			label.word.Text = ""
		end
		return
	end
	local now = label or build()
	label = now
	local color = me:GetAttribute("SignColor")
	now.stripe.BackgroundColor3 = if typeof(color) == "Color3" then color else Kit.YELLOW
	Kit.show(now.gui, true)
	if now.word.Text ~= text then
		now.word.Text, now.word.TextSize = text, Kit.size(text, WIDE - 34, 28)
		now.board.Visible = false
		Ui.show(now.board, now.rest, true, Vector2.new(24, 0))
	end
end

function SignController.Start()
	CollectionService:GetInstanceAddedSignal("WornSign"):Connect(hide)
	for _, part in CollectionService:GetTagged("WornSign") do
		hide(part)
	end
	me:GetAttributeChangedSignal("SignText"):Connect(show)
	me:GetAttributeChangedSignal("SignColor"):Connect(show)
	show()
end

return SignController
