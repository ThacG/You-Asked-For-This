--!strict
-- The keys of the keyboard and the buttons of a controller, as each player has set them (Settings, section Keys). Everything that listens to a key or names one asks here:
-- Keys.attach(action, "KeyDrop") for an InputAction, Keys.name("KeyDrop") for its label, Keys.follow(update) when a label has to change.
-- Walking, jumping and looking belong to Roblox. The thumb buttons of a touch screen are in Thumbs.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local Common = ReplicatedStorage:WaitForChild("Common")
local Settings = require(Common:WaitForChild("Settings"))
local TutorialText = require(Common:WaitForChild("TutorialText"))

local Keys = {}
local NONE = Enum.KeyCode.Unknown
-- Ctrl sneaks, too, as long as nobody has touched the sneak key and nothing else wants Ctrl.
Keys.Spare = "KeySneak+"
-- Servers make prompts with the keys everybody starts with. Each of those stands for one setting.
local PROMPTS = { E = "KeyUse", F = "KeyOther", R = "KeyThird" } :: { [string]: string }
local PAD_PROMPTS = { ButtonX = "PadUse", ButtonY = "PadOther", ButtonB = "PadSneak" } :: { [string]: string }

local asking = false -- a new key is being chosen, so no key may do anything else
local bound: { [InputBinding]: string | Enum.KeyCode } = {}
local prompts: { [ProximityPrompt]: { own: Enum.KeyCode, given: Enum.KeyCode, ownPad: Enum.KeyCode, givenPad: Enum.KeyCode } } = {}
local followers: { () -> () } = {}

local function saved(id: string): string
	local me = Players.LocalPlayer
	return if me then Settings.of(me, id) else (Settings.get(id) :: any).default
end

-- The key of a setting right now.
function Keys.code(id: string): Enum.KeyCode
	if id == Keys.Spare then
		if saved("KeySneak") ~= (Settings.get("KeySneak") :: any).default or Settings.holder(saved, "LeftControl") then
			return NONE
		end
		return Enum.KeyCode.LeftControl
	end
	return (Enum.KeyCode :: any)[saved(id)]
end

-- What stands on a key. Letters as on this keyboard, so the key right of Tab is an A in France.
function Keys.word(code: Enum.KeyCode): string
	if code == NONE then
		return ""
	elseif Settings.Digits[code.Name] then
		return Settings.Digits[code.Name]
	end
	local told = UserInputService:GetStringForKeyCode(code)
	if Settings.Buttons[code.Name] then
		return TutorialText.key(code.Name, told) -- a PlayStation calls X a square
	end
	return TutorialText.key(code.Name, if #code.Name > 1 and #told > 2 then nil else told)
end
-- The same as one or two signs, for the small labels beside a picture.
local SIGNS = { DPadUp = "▲", DPadDown = "▼", DPadLeft = "◀", DPadRight = "▶", ButtonSquare = "□", ButtonTriangle = "△", ButtonCircle = "○", ButtonLS = "LS", ButtonRS = "RS", ButtonL3 = "L3", ButtonR3 = "R3" } :: { [string]: string }
function Keys.sign(id: string): string
	local code = Keys.code(id)
	return SIGNS[UserInputService:GetStringForKeyCode(code)] or SIGNS[code.Name] or Keys.word(code)
end
function Keys.name(id: string): string
	return Keys.word(Keys.code(id))
end

-- For the lines of the boss, which name the keys everybody starts with, such as %LeftShift.
function Keys.told(code: string): string
	for _, setting in Settings.List do
		if (setting.kind == "Key" or setting.kind == "Pad") and setting.default == code then
			local now = Keys.code(setting.id)
			if setting.kind == "Pad" then
				local told = UserInputService:GetStringForKeyCode(now)
				return if string.find(told, "^Button") then told else now.Name
			end
			local word = Keys.word(now)
			return if #word <= 2 then word else now.Name
		end
	end
	return UserInputService:GetStringForKeyCode((Enum.KeyCode :: any)[code])
end

local function adopt(prompt: ProximityPrompt)
	local mine = prompts[prompt]
	local id = PROMPTS[mine.own.Name]
	mine.given = if asking then NONE elseif id then Keys.code(id) else mine.own
	prompt.KeyboardKeyCode = mine.given
	local button = PAD_PROMPTS[mine.ownPad.Name]
	mine.givenPad = if asking then NONE elseif button then Keys.code(button) else mine.ownPad
	prompt.GamepadKeyCode = mine.givenPad
end

local function renew()
	for binding, id in bound do
		binding.KeyCode = if asking then NONE elseif type(id) == "string" then Keys.code(id) else id
	end
	for prompt in prompts do
		adopt(prompt)
	end
	for _, update in followers do
		task.spawn(update)
	end
end

-- Gives an action a key: a setting, whose key may change at any time, or a fixed one.
function Keys.attach(action: InputAction, key: string | Enum.KeyCode)
	local binding = Instance.new("InputBinding")
	bound[binding] = key
	binding.Destroying:Once(function()
		bound[binding] = nil
	end)
	binding.KeyCode = if asking then NONE elseif type(key) == "string" then Keys.code(key) else key
	binding.Parent = action
end

-- Runs update now and whenever a key has changed.
function Keys.follow(update: () -> ())
	table.insert(followers, update)
	update()
end

-- All prompts of this place use the chosen keys, only for this player. Start it once.
function Keys.prompts()
	local function take(item: Instance)
		if not item:IsA("ProximityPrompt") or prompts[item] then
			return
		end
		prompts[item] = { own = item.KeyboardKeyCode, given = item.KeyboardKeyCode, ownPad = item.GamepadKeyCode, givenPad = item.GamepadKeyCode }
		item:GetPropertyChangedSignal("KeyboardKeyCode"):Connect(function()
			local mine = prompts[item]
			if mine and item.KeyboardKeyCode ~= mine.given then -- whoever owns the prompt has changed it
				mine.own = item.KeyboardKeyCode
				adopt(item)
			end
		end)
		item:GetPropertyChangedSignal("GamepadKeyCode"):Connect(function()
			local mine = prompts[item]
			if mine and item.GamepadKeyCode ~= mine.givenPad then
				mine.ownPad = item.GamepadKeyCode
				adopt(item)
			end
		end)
		item.Destroying:Once(function()
			prompts[item] = nil
		end)
		adopt(item)
	end
	workspace.DescendantAdded:Connect(take)
	for _, item in workspace:GetDescendants() do
		take(item)
	end
end

local stop: (() -> ())? = nil
-- Waits for the next key, or the next button of a controller when kind is "Pad". done gets its name, or nil and why: "Taken" for a key of
-- Roblox, "Nothing" when they changed their mind. Until it is let go again no key and no button does anything else.
function Keys.ask(kind: string, done: (name: string?, why: string?) -> ())
	Keys.cancel()
	local pad, began = kind == "Pad", os.clock()
	local choices = if pad then Settings.Buttons else Settings.Keys
	asking = true
	GuiService.GuiNavigationEnabled = false -- the D-pad would move on to another row
	renew()
	local link: RBXScriptConnection?
	local over = false
	local function finish(name: string?, why: string?, held: InputObject?)
		if over then
			return
		end
		over, stop = true, nil
		if link then
			link:Disconnect()
		end
		done(name, why)
		task.spawn(function()
			local ends = os.clock() + 1.5
			while held and os.clock() < ends and (if pad then UserInputService:IsGamepadButtonDown(held.UserInputType, held.KeyCode) else UserInputService:IsKeyDown(held.KeyCode)) do
				task.wait()
			end
			task.wait(0.05)
			if not stop then -- otherwise the next question has begun
				asking = false
				GuiService.GuiNavigationEnabled = true
				renew()
			end
		end)
	end
	stop = function()
		finish(nil, "Nothing")
	end
	link = UserInputService.InputBegan:Connect(function(input)
		local name, from = input.KeyCode.Name, input.UserInputType
		local controller = string.find(from.Name, "^Gamepad") ~= nil
		if controller and (os.clock() - began < 0.15 or string.find(name, "^Thumbstick")) then
			return -- still the press that asked, or a thumb resting on a stick
		elseif if pad then controller else from == Enum.UserInputType.Keyboard then
			if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonStart then
				finish(nil, "Nothing", input)
			elseif choices[name] then
				finish(name, nil, input)
			else
				finish(nil, "Taken", input)
			end
		elseif input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Focus then
			finish(nil, "Nothing")
		end
	end)
	task.delay(8, function()
		finish(nil, "Nothing")
	end)
end
function Keys.cancel()
	if stop then
		stop()
	end
end

if Players.LocalPlayer then
	Players.LocalPlayer.AttributeChanged:Connect(function(name)
		if string.sub(name, 1, 6) == "SetKey" or string.sub(name, 1, 6) == "SetPad" then
			renew()
		end
	end)
end

return Keys
