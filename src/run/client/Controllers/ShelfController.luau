--!strict
-- The panel for one shelf: your own locker or the crew cargo. Tap an item to take it.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local HudController = require(script.Parent:WaitForChild("HudController"))
local Kit = require(Client:WaitForChild("Kit"))
local RunConfig = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunConfig"))
local RunText = require(ReplicatedStorage.Run:WaitForChild("RunText"))
local State = require(Client:WaitForChild("State"))
local Ui = require(Client:WaitForChild("Ui"))

local ShelfController = {}
local gui: ScreenGui, panel: Frame, back: Frame, title: TextLabel, hint: TextLabel
local cells: { { item: TextButton, name: TextLabel, value: TextLabel, swatch: Frame } } = {}
local open: string?
local openedAt = Vector3.zero

local function root(): BasePart?
	local character = Players.LocalPlayer.Character
	return if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
end

local function draw()
	panel.Visible = open ~= nil
	if not open then
		return
	end
	local size = if open == "Locker" then RunConfig.LockerSlots else RunConfig.CargoSlots
	local items = State.items(open)
	local height = 80 + math.ceil(size / 6) * 88
	panel.Size, back.Size = UDim2.fromOffset(570, height), UDim2.fromOffset(570, height);
	(back:FindFirstChild("Face") :: Frame).Size = UDim2.fromOffset(570, height - 6)
	title.Text = `{if open == "Locker" then "YOUR LOCKER" else "CREW CARGO"}  {#items}/{size}`
	hint.Text = `You carry {#State.items("Hand")} of {RunConfig.HandSlots}. ` .. (if #items == 0 then "Nothing in here yet." else "Tap something to take it.")
	for slot, cell in cells do
		(cell.item.Parent :: Frame).Visible = slot <= size
		local found: any = nil
		for _, item in items do
			found = if item.slot == slot then item else found
		end
		cell.item:SetAttribute("Item", if found then found.id else nil)
		cell.item.AutoButtonColor, cell.item.Selectable = found ~= nil, found ~= nil
		cell.item.BackgroundTransparency = if found then 0 else 0.5
		cell.swatch.Visible = found ~= nil
		cell.name.Text = if found then RunConfig.Loot[found.kind].name else ""
		cell.value.Text = if found then RunText.money(found.value) else ""
		if found then
			cell.swatch.BackgroundColor3 = RunConfig.Loot[found.kind].color
		end
	end
end

local function set(place: string?)
	open = place
	HudController.ShelfOpen = place ~= nil
	local body = root()
	openedAt = if body then body.Position else Vector3.zero
	draw()
	HudController.Draw()
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = if place then cells[1].item else nil
	end
end

function ShelfController.Start()
	gui = Kit.gui("RunShelf", 6)
	panel = Ui.make("Frame", { Name = "Shelf", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.fromOffset(570, 304), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, panel)
	back = Kit.plate(panel, 0, 0, 570, 304, Kit.IVORY)
	title = Kit.text(panel, "", 18, 8, 400, 34, 26, Kit.CHARCOAL)
	hint = Kit.text(panel, "", 18, 40, 420, 22, 15.5, Kit.SLATE, nil, Kit.BOLD)
	Kit.button(panel, "CLOSE", 452, 8, 106, 62, Kit.RED, Kit.WHITE, 19, function()
		set(nil)
	end)
	for slot = 1, RunConfig.CargoSlots do
		local x, y = (slot - 1) % 6, (slot - 1) // 6
		local item: TextButton
		item = Kit.button(panel, "", 14 + x * 91, 74 + y * 88, 87, 84, Kit.PAPER, Kit.CHARCOAL, 15, function()
			local id = item:GetAttribute("Item")
			if id then
				State.ask("Take", id)
			end
		end)
		;(item.Parent :: Frame).Name = `Slot{slot}`
		local name = Kit.text(item, "", 2, 28, 83, 32, 15, Kit.CHARCOAL, Enum.TextXAlignment.Center, Kit.HEAVY)
		name.TextWrapped = true
		local swatch = Kit.box(item, 32, 6, 22, 22, Kit.YELLOW, 6)
		Ui.make("UIStroke", { Color = Kit.SLATE, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, swatch)
		cells[slot] = { item = item, swatch = swatch, name = name, value = Kit.text(item, "", 2, 58, 83, 19, 17, Color3.fromHex("17694A"), Enum.TextXAlignment.Center) }
	end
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
