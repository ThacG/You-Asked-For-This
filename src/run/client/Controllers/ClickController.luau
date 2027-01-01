--!strict
-- A sound for everything one can press, point at, type into or scroll, in the lobby and in runs. It finds the buttons by itself, so a new
-- screen needs no extra work. A button that wants something else than a tap says so with the attribute Sfx: a name out of SETS or of the
-- sound list, or "" for silence, because its screen makes its own noise. The attribute Off says since when a button is greyed out.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Published = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Published")) :: any
local Sfx = require(script.Parent.Parent:WaitForChild("Sfx")) :: any

local ClickController = {}
local me = Players.LocalPlayer

-- How many versions there are of each and how loud it is. Files are called UiTap1, UiTap2 and so on, or just the name if there is one.
local SETS: { [string]: { number } } = {
	UiHover = { 3, 0.16 }, UiTap = { 4, 0.5 }, UiNo = { 1, 0.45 }, UiOpen = { 1, 0.45 }, UiClose = { 1, 0.45 },
	BoxOpen = { 1, 0.5 }, BoxClose = { 1, 0.5 }, BinderOpen = { 1, 0.5 }, BinderClose = { 1, 0.5 }, FileOpen = { 1, 0.5 }, FileClose = { 1, 0.5 }, CatalogOpen = { 1, 0.5 }, ClipboardOpen = { 1, 0.5 },
	PageFlip = { 4, 0.55 }, TabPull = { 3, 0.5 }, PadlockShut = { 1, 0.55 }, PadlockOpen = { 1, 0.55 }, PinIn = { 1, 0.55 }, PinOut = { 1, 0.55 }, PencilTick = { 3, 0.4 }, SelectAll = { 1, 0.5 },
	SwitchOn = { 1, 0.5 }, SwitchOff = { 1, 0.5 }, SliderTick = { 1, 0.22 }, TypeKey = { 5, 0.3 }, TypeBack = { 1, 0.3 }, ScrollPaper = { 3, 0.2 },
	CardOut = { 1, 0.5 }, DailyStamp = { 1, 0.7 }, StreakReward = { 1, 0.55 }, AwardReveal = { 1, 0.5 }, PurchaseDone = { 1, 0.6 }, InviteKnock = { 1, 0.6 },
	CardPunch = { 1, 0.8 }, ParcelReady = { 1, 0.55 }, ParcelOpen = { 1, 0.75 }, RewardPop = { 3, 0.5 }, ErrorRip = { 1, 0.5 },
}
-- What each office screen sounds like when it opens and when it is put away.
local SCREENS: { [string]: { string } } = {
	Stuff = { "BoxOpen", "BoxClose" }, Sell = { "BoxOpen", "BoxClose" }, Index = { "BinderOpen", "BinderClose" }, File = { "FileOpen", "FileClose" }, Shop = { "CatalogOpen", "UiClose" },
	Boards = { "ClipboardOpen", "UiClose" }, Clock = { "CardOut", "UiClose" }, Daily = { "ClipboardOpen", "UiClose" }, Settings = { "UiOpen", "UiClose" }, Memo = { "PageFlip", "UiClose" },
}
local FAMILY = { Stuff = true, Index = true, File = true } -- from one to the other one only pulls a tab

local last: { [string]: number } = {} -- which version came last, so that none comes twice in a row
local ready: { [string]: AudioPlayer } = {} -- kept, so that a press is heard at once

local function say(name: string, rest: number?)
	if name == "" then
		return
	end
	local now = os.clock()
	if now - (last[`{name}At`] or 0) < (rest or 0.04) then
		return
	end
	last[`{name}At`] = now
	local set = SETS[name]
	local count = if set then set[1] else 1
	local file = name
	if count > 1 then
		local pick = math.random(1, count)
		pick = if pick == last[name] then pick % count + 1 else pick
		for _ = 1, count do -- a version that is not uploaded is passed over, if another one is
			if Published.Sounds[name .. pick] ~= nil then
				break
			end
			pick = pick % count + 1
		end
		last[name] = pick
		file = name .. pick
	end
	if not RunService:IsStudio() and Published.Sounds[file] == nil then
		return -- not uploaded yet
	end
	local player = ready[file]
	if not player or not player.Parent then
		player = Sfx.make(file, if set then set[2] else 0.6)
		ready[file] = player
	end
	player.PlaybackSpeed = 0.97 + math.random() * 0.06
	player:Stop()
	player.TimePosition = 0
	player:Play()
end
ClickController.Say = say

local pressed = "" -- what the last press sounded like, so that a screen that opens with it does not talk over it
local function button(item: GuiButton)
	local function grey(): boolean -- a press that greys the button out itself still counts as a press
		local since = item:GetAttribute("Off")
		return type(since) == "number" and os.clock() - since > 0.1
	end
	local function near()
		if not grey() and item.AbsoluteSize.X < 700 then
			say("UiHover", 0.05)
		end
	end
	item.MouseEnter:Connect(function()
		if UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
			near()
		end
	end)
	item.SelectionGained:Connect(near)
	item.Activated:Connect(function()
		local own = item:GetAttribute("Sfx")
		pressed = if grey() then "UiNo" elseif type(own) == "string" then own else "UiTap"
		say(pressed)
	end)
end

local function field(item: TextBox)
	local before = 0
	item.Focused:Connect(function()
		before = #item.Text
		say("UiTap")
	end)
	item:GetPropertyChangedSignal("Text"):Connect(function()
		if item:IsFocused() and #item.Text ~= before then
			say(if #item.Text > before then "TypeKey" else "TypeBack", 0.03)
			before = #item.Text
		end
	end)
end

local moved = -1 -- when the player last scrolled with a hand, so that a list that jumps by itself is silent
local function roll(item: ScrollingFrame)
	local from = item.CanvasPosition
	item:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		if (item.CanvasPosition - from).Magnitude > 70 then
			from = item.CanvasPosition
			if os.clock() - moved < 0.35 and item:GetAttribute("Sfx") ~= "" then
				say("ScrollPaper", 0.13)
			end
		end
	end)
end

local function look(item: Instance)
	if item:IsA("GuiButton") then
		button(item)
	elseif item:IsA("TextBox") then
		field(item)
	elseif item:IsA("ScrollingFrame") then
		roll(item)
	end
end

function ClickController.Start()
	local all = me:WaitForChild("PlayerGui")
	all.DescendantAdded:Connect(look)
	for _, item in all:GetDescendants() do
		look(item)
	end
	UserInputService.InputChanged:Connect(function(input)
		local kind = input.UserInputType
		if kind == Enum.UserInputType.MouseWheel or kind == Enum.UserInputType.Touch or (kind == Enum.UserInputType.MouseMovement and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)) or input.KeyCode == Enum.KeyCode.Thumbstick2 then
			moved = os.clock()
		end
	end)
	local open: string? = me:GetAttribute("OfficeScreen")
	me:GetAttributeChangedSignal("OfficeScreen"):Connect(function()
		local now: string? = me:GetAttribute("OfficeScreen")
		if now and open and FAMILY[now] and FAMILY[open] then
			if pressed ~= "TabPull" then
				say("TabPull", 0.1)
			end
		elseif now then
			say((SCREENS[now] or SCREENS.Settings)[1])
		elseif open then
			say((SCREENS[open] or SCREENS.Settings)[2])
		end
		open, pressed = now, ""
	end)
	me:GetAttributeChangedSignal("PartyForm"):Connect(function()
		say(if me:GetAttribute("PartyForm") then "ClipboardOpen" else "UiClose")
	end)
	local client = script.Parent.Parent
	client:GetAttributeChangedSignal("Refused"):Connect(function()
		say("ErrorRip", 0.2)
	end)
	client:GetAttributeChangedSignal("Slid"):Connect(function()
		say("SliderTick", 0.05)
	end)
end

return ClickController
