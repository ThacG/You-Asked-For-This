--!strict
-- The panel for one shelf: your own locker or the crew cargo. Tap an item to take it.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = script.Parent.Parent
local HudController = require(script.Parent:WaitForChild("HudController"))
local Hardware = require(Client:WaitForChild("Hardware"))
local Kit = require(Client:WaitForChild("Kit"))
local RunConfig = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunConfig"))
local RunText = require(ReplicatedStorage.Run:WaitForChild("RunText"))
local State = require(Client:WaitForChild("State"))
local Ui = require(Client:WaitForChild("Ui"))

local ShelfController = {}
local gui: ScreenGui, panel: Frame, drawer: Frame, title: TextLabel, hint: TextLabel
local cells: { Hardware.Bay } = {}
local ids: { [number]: number? } = {}
local WIDE, ROW = 600, 98
local open: string?
local openedAt = Vector3.zero
local context = Instance.new("InputContext")

local function root(): BasePart?
	local character = Players.LocalPlayer.Character
	return if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
end

local function draw()
	if not open then
		panel.Visible = false
		return
	end
	local size = if open == "Locker" then RunConfig.LockerSlots else RunConfig.CargoSlots
	local items = State.items(open)
	local each = if size <= 4 then size else 6 -- in one row
	local height = 118 + math.ceil(size / each) * ROW
	panel.Size = UDim2.fromOffset(WIDE, height)
	drawer.BackgroundColor3 = if open == "Locker" then Kit.MINT:Lerp(Hardware.INK, 0.12) else Kit.YELLOW:Lerp(Hardware.INK, 0.06)
	title.Text = `{if open == "Locker" then "YOUR LOCKER" else "CREW CARGO"}  {#items}/{size}`
	hint.Text = `You carry {#State.items("Hand")} of {RunConfig.HandSlots}. ` .. (if #items == 0 then "Nothing in here yet." else "Tap something to take it.")
	for slot, cell in cells do
		cell.base.Visible = slot <= size
		local found: any = nil
		for _, item in items do
			found = if item.slot == slot then item else found
		end
		ids[slot] = if found then found.id else nil
		cell.face.Selectable = found ~= nil
		cell.set(if found then found.kind else nil, if found then found.value else nil)
		local gap = (WIDE - 60) / each
		cell.base.Position = UDim2.fromOffset(30 + ((slot - 1) % each + 0.5) * gap - 39, 58 + (slot - 1) // each * ROW)
	end
	panel.Visible = true
end

local function set(place: string?)
	open = place
	HudController.ShelfOpen, context.Enabled = place ~= nil, place ~= nil
	local body = root()
	openedAt = if body then body.Position else Vector3.zero
	draw()
	HudController.Draw()
end

function ShelfController.Start()
	gui = Kit.gui("RunShelf", 6)
	panel = Ui.make("Frame", { Name = "Shelf", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.fromOffset(WIDE, 304), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, panel)
	-- A steel frame with the open drawer in it, a label plate and a handle. After assets/previews/Concept_Panels_A.jpg.
	local frame = Ui.make("Frame", { Position = UDim2.fromOffset(0, 14), Size = UDim2.new(1, 0, 1, -14), BackgroundColor3 = Hardware.STEEL_DARK:Lerp(Hardware.STEEL, 0.55) }, panel)
	Ui.make("UICorner", { CornerRadius = UDim.new(0, 12) }, frame)
	Ui.make("UIStroke", { Color = Hardware.INK, Thickness = 3 }, frame)
	drawer = Ui.make("Frame", { Name = "Drawer", Position = UDim2.fromOffset(14, 22), Size = UDim2.new(1, -28, 1, -36), BackgroundColor3 = Kit.MINT }, frame)
	Ui.make("UICorner", { CornerRadius = UDim.new(0, 8) }, drawer)
	Ui.make("UIStroke", { Color = Hardware.INK, Thickness = 2.5 }, drawer)
	Ui.make("UIGradient", { Color = ColorSequence.new(Color3.new(0.72, 0.72, 0.72), Color3.new(1, 1, 1)), Rotation = 90 }, drawer)
	local label = Hardware.paper(panel, WIDE / 2 - 150, 0, 300, 38)
	label.ZIndex = 3
	for i, x in { 11, 289 } do
		Hardware.screw(label, UDim2.fromOffset(x, 19), 8, i * 40)
	end
	title = Kit.text(label, "", 20, 0, 260, 38, 24, Hardware.INK, Enum.TextXAlignment.Center)
	title.ZIndex = 4
	local note = Hardware.paper(panel, WIDE / 2 - 190, 0, 380, 28)
	note.ZIndex, note.Position = 3, UDim2.new(0.5, -190, 1, -50)
	hint = Kit.text(note, "", 8, 0, 364, 28, 15.5, Kit.SLATE, Enum.TextXAlignment.Center, Kit.BOLD)
	hint.ZIndex = 4
	local close = Hardware.round(panel, "Close", "Cross", 62, function()
		set(nil)
	end)
	close.base.Position, close.base.ZIndex, close.label.TextSize = UDim2.fromOffset(WIDE - 26, 26), 4, 13
	close.face.Selectable = true
	-- On a controller B closes the drawer, and does not sneak while it is open.
	context.Name, context.Priority, context.Sink, context.Enabled = "Shelf", 2000, true, false
	local back, binding = Instance.new("InputAction"), Instance.new("InputBinding")
	back.Name, back.Type, binding.KeyCode = "Close", Enum.InputActionType.Bool, Enum.KeyCode.ButtonB
	binding.Parent, back.Parent, context.Parent = back, context, gui
	back.Pressed:Connect(function()
		set(nil)
	end)
	for slot = 1, RunConfig.CargoSlots do
		cells[slot] = Hardware.bay(panel, `Slot{slot}`, 78, function()
			if ids[slot] then
				State.ask("Take", ids[slot])
			end
		end)
		cells[slot].base.ZIndex = 3
	end
	Ui.focus(panel, function()
		for _, cell in cells do
			if cell.base.Visible and cell.face.Selectable then
				return cell.face
			end
		end
		return close.face
	end)
	State.Notice.OnClientEvent:Connect(function(reason, place)
		if reason == "OpenShelf" then
			set(if open == place then nil else place)
		end
	end)
	State.on({ "Items" }, function()
		draw()
	end)
	State.on({ "Phase" }, function()
		if open and State.get("Phase") == "Ended" then
			set(nil)
		end
	end)
	while true do
		local body = root()
		if open and (not body or (body.Position - openedAt).Magnitude > 5) then
			set(nil)
		end
		task.wait(0.25)
	end
end

return ShelfController
