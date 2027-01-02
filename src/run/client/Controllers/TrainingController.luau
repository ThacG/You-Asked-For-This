--!strict
-- SKIP, for as long as the training lasts. The second press within three seconds counts, so nobody leaves by accident. It sits at the left
-- edge, where the crew would be, works by touch and mouse, and has a key and a button of its own, because in first person there is no pointer.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Keys = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Client"):WaitForChild("Keys"))
local Hardware = require(Client:WaitForChild("Hardware"))
local Kit = require(Client:WaitForChild("Kit"))
local State = require(Client:WaitForChild("State"))
local Ui = require(Client:WaitForChild("Ui"))

local TrainingController = {}

local KEY, PAD = Enum.KeyCode.K, Enum.KeyCode.ButtonSelect -- nothing else in a run uses them, see Settings
local SURE, WAY = 3, 20 -- seconds until the question is forgotten, and until somebody who is still here may press again

function TrainingController.Start()
	local gui = Kit.gui("Training", 30)
	local base = Ui.make("Frame", { Name = "Skip", AnchorPoint = Vector2.new(0, 0), Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(104, 38), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, base)
	local sure, going = -math.huge, -math.huge
	local face: TextButton
	local function draw()
		local touch, pad = UserInputService.PreferredInput == Enum.PreferredInput.Touch, UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
		local now = os.clock()
		local key = if touch then "" elseif pad then "  " .. Keys.word(PAD) else "  " .. Keys.word(KEY)
		base.Visible = State.get("Mode") == "Training" and State.get("Phase") ~= nil and State.get("Phase") ~= "Ended"
		face.Text = if now - going < WAY then "ON THE WAY" elseif now - sure < SURE then "SURE?" .. key else "SKIP" .. key
	end
	local function press()
		local now = os.clock()
		if not base.Visible or now - going < WAY then
			return
		elseif now - sure < SURE then
			going, sure = now, -math.huge
			State.ask("SkipTraining")
			task.delay(WAY, draw)
		else
			sure = now
			task.delay(SURE, draw)
		end
		draw()
	end
	face = Ui.make("TextButton", { Name = "Face", Size = UDim2.fromScale(1, 1), Text = "SKIP", TextSize = 16, TextColor3 = Kit.WHITE, FontFace = Kit.COMIC, Selectable = false }, base)
	Ui.make("UICorner", { CornerRadius = UDim.new(0, 12) }, face)
	Hardware.glass(face) -- see-through like the other buttons of a run
	face.Activated:Connect(press)
	local context, action = Instance.new("InputContext"), Instance.new("InputAction")
	context.Name, action.Name, action.Type = "Training", "Skip", Enum.InputActionType.Bool
	Keys.attach(action, KEY)
	Keys.attach(action, PAD)
	action.Pressed:Connect(function()
		if not UserInputService:GetFocusedTextBox() then -- a K in a word is no wish to leave
			press()
		end
	end)
	action.Parent, context.Parent = context, gui
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(draw)
	State.on({ "Mode", "Phase" }, draw)
end

return TrainingController
