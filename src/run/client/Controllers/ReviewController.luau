--!strict
-- What the thing they brought home thinks of them, on a slip under the clock while the crew votes: stars, its words and the tip. It is made
-- of the same paper as the contract form, after assets/previews/Concept_Paper_A.jpg. The server writes it, see CareService.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local Client = script.Parent.Parent
local Hardware = require(Client:WaitForChild("Hardware"))
local Kit = require(Client:WaitForChild("Kit"))
local RunText = require(game:GetService("ReplicatedStorage"):WaitForChild("Run"):WaitForChild("RunText"))
local Sfx = require(Client:WaitForChild("Sfx"))
local State = require(Client:WaitForChild("State"))
local Ui = require(Client:WaitForChild("Ui"))

local ReviewController = {}

local WIDE, LOW, HIGH = 430, 74, 106 -- between the crew and the receipt, and over the vote. High where there is room for all of it at once
local PAGE = 5 -- seconds for each half on a very low screen
local GREEN, GOLD = Color3.fromHex("17694A"), Color3.fromHex("C98A12")
local gui: ScreenGui, slip: Frame, by: TextLabel, words: TextLabel, tip: TextLabel, count: TextLabel
local stars: { TextLabel } = {}

local function build()
	slip = Ui.make("Frame", { Name = "Review", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(WIDE, HIGH), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, slip)
	local paper = Hardware.paper(slip, 0, 0, WIDE, HIGH)
	paper.Size = UDim2.fromScale(1, 1)
	by = Kit.text(paper, "", 12, 4, 170, 24, 18, Hardware.INK)
	for i = 1, 5 do
		stars[i] = Kit.text(paper, "★", 184 + (i - 1) * 22, 3, 24, 26, 24, Kit.SLATE, Enum.TextXAlignment.Center)
		stars[i].ZIndex = 5
	end
	count = Kit.text(paper, "", 298, 5, 34, 22, 15, Kit.SLATE, nil, Kit.BOLD)
	tip = Kit.text(paper, "", 326, 5, 92, 22, 15, GREEN, Enum.TextXAlignment.Right, Kit.BOLD)
	words = Kit.text(paper, "", 12, 29, WIDE - 24, 40, 14, Kit.CHARCOAL, nil, Kit.BOLD)
	words.Size = UDim2.new(0, WIDE - 24, 0, HIGH - 33)
	CollectionService:AddTag(slip, "HudBoard") -- the tags of the buttons go under it
	words.TextWrapped, words.TextYAlignment = true, Enum.TextYAlignment.Top
	for _, label in { by, count, tip, words } do
		label.ZIndex = 5
	end
end

-- A message of the HUD lies in the same spot and goes first.
local function busy(): boolean
	local hud = (Players.LocalPlayer :: any).PlayerGui:FindFirstChild("RunHud")
	local toast = hud and hud:FindFirstChild("Toast")
	return toast ~= nil and toast.Visible == true
end

local since = 0
local function draw()
	local review = State.list("Review")
	local on = review ~= nil and State.get("Phase") == "Vote" and not busy()
	local scale = (slip:FindFirstChildOfClass("UIScale") :: UIScale).Scale
	if on then
		local high = gui.AbsoluteSize.Y / scale >= 382
		by.Text, count.Text, tip.Text = review.by, `{review.stars}/5`, if review.tip > 0 then `TIP {RunText.money(review.tip)}` else "NO TIP"
		tip.TextColor3 = if review.tip > 0 then GREEN else Kit.SLATE
		for i, one in stars do
			one.TextColor3 = if i <= review.stars then GOLD else Kit.IVORY:Lerp(Hardware.INK, 0.18)
		end
		if not slip.Visible and since == 0 then
			since = os.clock()
			Sfx.play("PageFlip1", 0.5) -- a stand-in
		end
		words.Text = if high then `{review.text} {review.own}` elseif (os.clock() - since) // PAGE % 2 == 0 then review.text else review.own
		slip.Size = UDim2.fromOffset(WIDE, if high then math.clamp(41 + math.ceil(words.TextBounds.Y / scale), 60, HIGH) else LOW) -- no empty paper below the words
	elseif State.get("Phase") ~= "Vote" then
		since = 0
	end
	Ui.show(slip, UDim2.new(0.5, 0, 0, 8 + 91 * scale), on, Vector2.new(0, -14))
end

function ReviewController.Start()
	gui = Kit.gui("RunReview", 4)
	build()
	State.on({ "Phase", "Review" }, draw)
	while true do
		if State.get("Phase") == "Vote" or slip.Visible then
			draw()
		end
		task.wait(0.2)
	end
end

return ReviewController
