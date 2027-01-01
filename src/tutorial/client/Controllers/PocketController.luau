--!strict
-- The pockets at the bottom of the screen and the drop key, with the keys of a run. Only the first pocket ever holds something here.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Keys = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Client"):WaitForChild("Keys"))
local Hardware = require(Client:WaitForChild("Hardware")) :: any
local Kit = require(Client:WaitForChild("Kit")) :: any
local RunConfig = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunConfig")) :: any
local Thumbs = require(Client:WaitForChild("Thumbs")) :: any
local Ui = require(Client:WaitForChild("Ui")) :: any
local Wire = require(Client:WaitForChild("Wire"))

local PocketController = {}
local covered = false
local draw: () -> () = function() end
local SIZE, GAP = 62, 8

function PocketController.Cover(on: boolean)
	covered = on
	draw()
end

function PocketController.Start()
	local gui = Kit.gui("LessonPockets", 5)
	local count = RunConfig.HandSlots
	local wide = count * (SIZE + GAP) + GAP + 12
	local bar = Ui.make("Frame", { Name = "Pockets", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.fromOffset(wide, SIZE + 24), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, bar)
	Hardware.steel(bar, 0, 0, wide, SIZE + 20, 10, true)
	local function slot()
		local view = Wire.view
		if view and bar.Visible then
			Wire.ask("Slot", 1)
		end
	end
	local bays = {}
	for i = 1, count do
		local bay = Hardware.bay(bar, `Pocket{i}`, SIZE, function()
			if i == 1 then
				slot()
			end
		end)
		bay.base.Position = UDim2.fromOffset(6 + GAP + (i - 1) * (SIZE + GAP), 7)
		bays[i] = bay
	end
	local function drop()
		if bar.Visible then
			Wire.ask("Drop")
		end
	end
	local thumb = Hardware.round(gui, "Drop", "Drop", 76, drop)
	thumb.base.Visible = false
	Thumbs.place(gui, thumb.base, "Drop")

	local context = Instance.new("InputContext")
	context.Name = "Pockets"
	for name, entry in { Slot = { act = slot, keys = { "KeySlot1", Enum.KeyCode.ButtonR1, Enum.KeyCode.ButtonL1 } }, Drop = { act = drop, keys = { "KeyDrop", Enum.KeyCode.DPadDown } } } :: { [string]: any } do
		local action = Instance.new("InputAction")
		action.Name, action.Type = name, Enum.InputActionType.Bool
		for _, key in entry.keys do
			Keys.attach(action, key)
		end
		action.Pressed:Connect(entry.act)
		action.Parent = context
	end
	context.Parent = gui

	draw = function()
		local view = Wire.view
		local there = view ~= nil and not view.over and view.room >= 3
		bar.Visible = there and not covered
		thumb.base.Visible = bar.Visible and (view :: any).mug == "Hand" and UserInputService.PreferredInput == Enum.PreferredInput.Touch
		if view then
			local mine = view.mug == "Hand" or view.mug == "Pocket"
			bays[1].set(if mine then "Mug" else nil, nil, if mine then Kit.money(10) else nil)
			bays[1].mark(view.mug == "Hand")
		end
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(draw)
	Wire.follow(draw)
end

return PocketController
