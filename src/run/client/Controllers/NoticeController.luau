--!strict
-- The form of the notice of termination: who has to go? The kinds of monster that are on duty stand on it as buttons, and a name can be typed
-- as well. Paper and clip as on the contract form, after assets/previews/Concept_Paper_A.jpg, in the violet ink of the letter. The server
-- decides, see Gears/Termination. What happens then draws GearFxNotice.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Hardware = require(Client:WaitForChild("Hardware"))
local Kit = require(Client:WaitForChild("Kit"))
local Notice = require(Client:WaitForChild("GearFxNotice"))
local RunText = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunText"))
local Sfx = require(Client:WaitForChild("Sfx"))
local State = require(Client:WaitForChild("State"))
local Ui = require(Client:WaitForChild("Ui"))

local NoticeController = {}

local make, text, button = Ui.make, Kit.text, Kit.button
local CLICK = "rbxasset://sounds/volume_slider.ogg" -- comes with Roblox
local VIOLET, RED = Color3.fromHex("4B17B8"), Color3.fromHex("A62222")
local MOST, LONGEST = 6, 64 -- names as buttons, and letters the server reads

local gui: ScreenGui, form: Frame
local field: TextBox, hint: TextLabel, timer: TextLabel, send: TextButton, away: TextButton
type Choice = { press: TextButton, ring: UIStroke, kind: string? }
local choices: { Choice } = {}
local kinds: { string } = {}
local stops, waiting = 0, 0

local function home(): UDim2
	return UDim2.new(0.5, 0, 0, 8 + 91 * (form:FindFirstChildOfClass("UIScale") :: UIScale).Scale)
end
local function key(name: string): string
	return (string.lower(name):gsub("[%s%-']", ""))
end
local function say(words: string, red: boolean?)
	hint.Text, hint.TextColor3 = words, if red then RED else Kit.SLATE
end

-- The kind somebody means: by the name on the paper or by the one the game uses.
local function meant(typed: string): string?
	for _, kind in kinds do
		if key(typed) == key(kind) or key(typed) == key(RunText.name(kind)) then
			return kind
		end
	end
	return nil
end
local function mark()
	local kind = meant(field.Text)
	for _, one in choices do
		one.ring.Transparency = if one.kind and one.kind == kind then 0 else 0.75
		one.ring.Thickness = if one.kind and one.kind == kind then 3.5 else 2
	end
end

local function slot(): string?
	for _, name in { "Item1", "Item2" } do
		if Players.LocalPlayer:GetAttribute(name) == "Termination" then
			return name
		end
	end
	return nil
end
local function close()
	stops = 0
	field:ReleaseFocus()
	Ui.show(form, home(), false, Vector2.new(0, -14))
end
local function sign()
	local from = slot()
	if os.clock() < waiting or not from or stops == 0 then
		return
	end
	field:ReleaseFocus()
	local typed = field.Text:sub(1, LONGEST)
	if key(typed) == "" then
		say("Write a name, or pick one.", true)
		return
	end
	waiting = os.clock() + 0.6
	say("Filing it ...")
	State.ask("Termination", from, meant(typed) or typed)
	Sfx.play(CLICK, 1, 0.7)
end

local function build()
	form = make("Frame", { Name = "NoticeForm", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(620, 300), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, form)
	local plate = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromHex("231F38") }, form)
	make("UICorner", { CornerRadius = UDim.new(0, 12) }, plate)
	make("UIStroke", { Color = Hardware.INK, Thickness = 3 }, plate)
	for i, copy in { "B9E4DC", "F3BFC6", "F5DC8A" } do -- the carbon copies
		make("Frame", { Position = UDim2.fromOffset(24 - i * 2, 12), Size = UDim2.new(1, -32 - i * 2, 1, -20), Rotation = 1.3 - i * 0.35, BackgroundColor3 = Color3.fromHex(copy), BorderSizePixel = 0 }, form)
	end
	local back = Hardware.paper(form, 14, 9, 592, 282)
	Hardware.clip(back, 296, 4, 92, Kit.SLATE)
	text(back, "NOTICE OF TERMINATION", 16, 8, 270, 28, 22, VIOLET).ZIndex = 4
	timer = text(back, "", 480, 4, 92, 32, 27, Hardware.INK, Enum.TextXAlignment.Right)
	timer.ZIndex = 4
	text(back, "Who has to go?", 16, 38, 300, 24, 18, Kit.SLATE, nil, Kit.BOLD).ZIndex = 4
	for i = 1, MOST do
		local press = make("TextButton", {
			Name = `Kind{i}`, Position = UDim2.fromOffset(16 + ((i - 1) % 3) * 188, 66 + math.floor((i - 1) / 3) * 52), Size = UDim2.fromOffset(180, 46), BackgroundColor3 = Kit.WHITE,
			TextColor3 = Hardware.INK, TextSize = 19, FontFace = Kit.HEAVY, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 5,
		}, back)
		make("UICorner", { CornerRadius = UDim.new(0, 6) }, press)
		local ring = make("UIStroke", { Color = VIOLET, Thickness = 2, Transparency = 0.75, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, press)
		local one: Choice = { press = press, ring = ring, kind = nil }
		choices[i] = one
		press.Activated:Connect(function()
			if one.kind then
				field.Text = RunText.name(one.kind)
				say("Once in a run. Nobody is hurt.")
				Sfx.play(CLICK, 1.1, 0.6)
			end
		end)
	end
	field = make("TextBox", {
		Name = "Name", Position = UDim2.fromOffset(16, 174), Size = UDim2.fromOffset(556, 46), BackgroundColor3 = Kit.WHITE, TextColor3 = VIOLET, PlaceholderText = "or write the name here", PlaceholderColor3 = Kit.SLATE:Lerp(Kit.WHITE, 0.3),
		Text = "", TextSize = 25, FontFace = Kit.HAND, ClearTextOnFocus = false, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 5,
	}, back)
	make("UICorner", { CornerRadius = UDim.new(0, 4) }, field)
	make("UIStroke", { Color = VIOLET, Thickness = 2.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, field)
	field:GetPropertyChangedSignal("Text"):Connect(function()
		if #field.Text > LONGEST then
			field.Text = field.Text:sub(1, LONGEST)
		end
		mark()
	end)
	field.FocusLost:Connect(function(enter)
		if enter then
			sign()
		end
	end)
	hint = text(back, "", 16, 228, 250, 44, 16, Kit.SLATE, nil, Kit.BOLD)
	hint.ZIndex, hint.TextWrapped = 4, true
	send = button(back, "SIGN IT", 276, 228, 150, 46, Color3.fromHex("B9A2FF"), Hardware.INK, 21, sign)
	away = button(back, "PUT AWAY", 434, 228, 138, 46, Kit.IVORY, Hardware.INK, 19, close);
	(send.Parent :: Frame).ZIndex, (away.Parent :: Frame).ZIndex = 4, 4
	send:SetAttribute("Sfx", "") -- see sign
end

local function open(event: any)
	kinds, stops, waiting = event.kinds or {}, event.stops or 0, 0
	field.Text = ""
	for i, one in choices do
		one.kind = kinds[i]
		one.press.Visible = one.kind ~= nil
		one.press.Text = if one.kind then RunText.name(one.kind) else ""
	end
	if #kinds == 1 then -- there is nobody else
		field.Text = RunText.name(kinds[1])
	end
	mark()
	if #kinds == 0 then
		say("Nobody here can be let go.", true)
	else
		say("The nearest one of that name.")
	end
	Ui.show(form, home(), true, Vector2.new(0, -14))
	Sfx.play("PenOpen", 0.7)
end

function NoticeController.Start()
	gui = Kit.gui("RunNotice", 7)
	build()
	Ui.freeMouse("NoticePointer", function()
		return form.Visible
	end)
	Ui.focus(form, function()
		return if choices[1].kind then choices[1].press else away
	end)
	Kit.keys(gui, form, { [Enum.KeyCode.ButtonB] = close }, 2400)
	Notice.Form, Notice.Done = open, close
	State.Notice.OnClientEvent:Connect(function(reason: any)
		local words = if string.sub(tostring(reason), 1, 4) == "Gear" then RunText.Notices[reason] else nil
		if words and form.Visible then -- a name nobody has leaves the paper open
			say(words[2], true)
		end
	end)
	while true do
		if form.Visible then
			local left = stops - workspace:GetServerTimeNow()
			if left <= 0 or State.get("Phase") ~= "Contract" or not slot() then
				close()
			else
				timer.Text, timer.TextColor3 = `0:{string.format("%02d", math.ceil(left))}`, if left <= 5 then RED else Hardware.INK
				-- A keyboard on the screen covers the lower half, so the paper moves up until the name can be seen
				local up = 0
				if UserInputService.OnScreenKeyboardVisible and UserInputService:GetFocusedTextBox() == field then
					local bottom = field.AbsolutePosition.Y + field.AbsoluteSize.Y + (home().Y.Offset - form.Position.Y.Offset)
					up = math.max(0, bottom + 10 - UserInputService.OnScreenKeyboardPosition.Y)
				end
				form.Position = home() - UDim2.fromOffset(0, up)
			end
		end
		task.wait(0.1)
	end
end

return NoticeController
