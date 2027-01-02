--!strict
-- What a run takes from the lobby's office: the settings with their gear button, its key (P unless it was changed) and D-pad right, everything that obeys them,
-- and the colour of the cabin lamps bought in the shop.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Hardware = require(Client:WaitForChild("Hardware"))
local Keys = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Client"):WaitForChild("Keys"))
local Kit = require(Client:WaitForChild("Kit"))
local Layer = require(Client:WaitForChild("Layer"))
local Obey = require(Client:WaitForChild("Obey"))
local SettingsView = require(Client:WaitForChild("SettingsView"))
local Sticker = require(Client:WaitForChild("Sticker"))
local Ui = require(Client:WaitForChild("Ui"))
local Shop = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Shop"))

local OfficeController = {}

-- The lamps in the capsule wear the colour somebody of the crew bought.
local function glow()
	local office = ReplicatedStorage:FindFirstChild("Office")
	local item = office and Shop.get(office:GetAttribute("CabinGlow"))
	local room = workspace:FindFirstChild("Capsule") and (workspace :: any).Capsule:FindFirstChild("Room")
	if not item or not item.color or not room then
		return
	end
	local color = if item.color == "Rainbow" then Color3.fromHSV(os.clock() / 12 % 1, 0.45, 1) else Color3.fromHex(item.color)
	if item.color2 then -- two that take turns, slowly
		color = color:Lerp(Color3.fromHex(item.color2), if Ui.calm() then 0 else 0.5 - math.cos(os.clock() / 2) / 2)
	end
	for _, lamp in room:GetChildren() do
		local light = lamp.Name == "Lamp" and lamp:FindFirstChildOfClass("SurfaceLight")
		if light then
			light.Color, (lamp :: BasePart).Color = color, color
		end
	end
end

function OfficeController.Start()
	local me = Players.LocalPlayer
	Obey.start("Run")
	local handle = SettingsView.attach("Run", function(on)
		me:SetAttribute("SettingsOpen", on or nil) -- the camera leaves the mouse alone meanwhile
	end)

	local gui = Kit.gui("RunOffice", 6)
	local holder = Ui.make("Frame", { Name = "Gear", AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(44, 44), BackgroundTransparency = 1 }, gui)
	Layer.add(gui, holder, "Settings")
	local plate = Sticker.plate(holder, 3, 3, 38, 38, Color3.fromHex("C9B6F2"), 11, 3, 2.5)
	Hardware.picture(plate, "Gear", UDim2.fromScale(0.5, 0.5), 32, Kit.CUT.Ink)
	local key = Ui.make("TextButton", { Name = "Settings", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 8, Selectable = false }, holder)
	key.Activated:Connect(handle.toggle)

	-- The mouse belongs to the eyes in here, so the button says which key opens it. O would zoom Roblox's own camera.
	local tag = Sticker.key(holder, "P", 13, 40, 18)
	local cap = (tag.Parent :: GuiObject).Parent :: GuiObject
	local function input()
		local kind = UserInputService.PreferredInput
		cap.Visible, tag.Text = kind ~= Enum.PreferredInput.Touch, if kind == Enum.PreferredInput.Gamepad then Keys.sign("PadMain") else Keys.name("KeySettings")
		local wide = if #tag.Text > 2 then 44 else 18
		cap.Size, cap.Position, tag.TextSize = UDim2.fromOffset(wide, 18), UDim2.fromOffset(22 - wide / 2, 40), if #tag.Text > 5 then 10 else 15
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(input)
	Keys.follow(input)

	local context = Instance.new("InputContext")
	context.Name = "RunOffice"
	for key, act in {
		["KeySettings"] = handle.toggle,
		["PadMain"] = function() -- only opens: inside, the same button pushes a slider. B closes.
			if not GuiService.SelectedObject then -- on another screen it moves between the buttons
				handle.set(true)
			end
		end,
	} do
		local action = Instance.new("InputAction")
		action.Name, action.Type = key, Enum.InputActionType.Bool
		Keys.attach(action, key)
		action.Pressed:Connect(act)
		action.Parent = context
	end
	context.Parent = gui

	while true do
		glow()
		task.wait(0.2)
	end
end

return OfficeController
