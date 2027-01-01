--!strict
-- The storage screen: your pockets on the left, your own locker or the crew cargo on the right. After assets/previews/Concept_Storage_A.png.
-- A tap sends something to the other side, a drag puts it into the slot you choose. Two things in the way of each other change places.
-- Nothing moves here before the server says so.
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = script.Parent.Parent
local HudController = require(script.Parent:WaitForChild("HudController"))
local Drag = require(Client:WaitForChild("Drag"))
local Hardware = require(Client:WaitForChild("Hardware"))
local Kit = require(Client:WaitForChild("Kit"))
local RunConfig = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunConfig"))
local State = require(Client:WaitForChild("State"))
local ToolController = require(script.Parent:WaitForChild("ToolController"))
local Ui = require(Client:WaitForChild("Ui"))

local ShelfController = {}
local WIDE, HIGH = 800, 345
local SHELVES = {
	Locker = { title = "YOUR LOCKER", color = Kit.MINT, size = RunConfig.LockerSlots, rows = 4 },
	Cargo = { title = "CREW CARGO", color = Kit.YELLOW, size = RunConfig.CargoSlots, rows = 3 },
} :: { [string]: { title: string, color: Color3, size: number, rows: number } }

local gui: ScreenGui, panel: Frame, hint: TextLabel, storeAll: TextButton
local crates: { [string]: { all: Frame, title: TextLabel } } = {}
local cells: { Drag.Cell } = {}
local held: { [Drag.Cell]: any } = {} -- the item in each compartment
local open: string?
local pointed: Drag.Cell? -- the compartment under the mouse, or the one a controller stands on
local openedAt = Vector3.zero
local moving: { id: number, place: string, slot: number, till: number }? -- just dropped, shown in its new place until the server has answered
local dragging: () -> boolean, letGo: () -> ()
local context = Instance.new("InputContext")

local function root(): BasePart?
	local character = Players.LocalPlayer.Character
	return if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
end

-- Four pockets in a square, or five smaller ones when the extra pocket was bought.
local function pockets()
	local extra = (Players.LocalPlayer:GetAttribute("PerkHands") or 0) > 0
	for _, cell in cells do
		if cell.place == "Hand" then
			local i, base = cell.slot - 1, cell.bay.base
			local scale = base:FindFirstChildOfClass("UIScale") or Ui.make("UIScale", {}, base)
			scale.Scale = if extra then 0.69 else 1
			base.Position = if extra then UDim2.fromOffset(12 + i % 3 * 78, 27 + i // 3 * 66) else UDim2.fromOffset(17 + i % 2 * 112, 27 + i // 2 * 92)
			base.Visible = extra or cell.slot <= RunConfig.HandSlots
		end
	end
end

local function draw()
	panel.Visible = open ~= nil
	if not open then
		return
	end
	local found: { [string]: any } = {}
	local dropped = if moving and os.clock() < moving.till then moving else nil
	for _, place in { "Hand", open } do
		for _, item in State.items(place) do
			local key = `{place}{item.slot}`
			found[key] = item
			if dropped and item.id == dropped.id then
				dropped = { from = key, to = `{dropped.place}{dropped.slot}` } :: any
			end
		end
	end
	local swap = dropped :: any
	if swap and swap.from then
		found[swap.from], found[swap.to] = found[swap.to], found[swap.from]
	end
	for _, cell in cells do
		if cell.place == "Hand" or cell.place == open then
			local item = found[`{cell.place}{cell.slot}`]
			local before = held[cell]
			held[cell] = item
			local me = Players.LocalPlayer
			local tool = if not item and cell.place == "Hand" and cell.slot == me:GetAttribute("KitSlot") then me:GetAttribute("Kit") else nil
			cell.bay.set(if item then item.kind elseif tool then "Tool" .. tool else nil, if item then item.value else nil, if item then ToolController.Caption(item) elseif tool then "TASK" else nil, if item then item.m else nil)
			if item and (not before or before.id ~= item.id) then
				Drag.hop(cell.bay.view)
			end
		end
	end
	for place, crate in crates do
		crate.all.Visible = place == "Hand" or place == open
	end
	local shelf, count, carried = SHELVES[open], #State.items(open), #State.items("Hand")
	crates.Hand.title.Text = `POCKETS  {carried + (if Players.LocalPlayer:GetAttribute("KitSlot") then 1 else 0)}/{RunConfig.HandSlots + (Players.LocalPlayer:GetAttribute("PerkHands") or 0)}`
	pockets()
	crates[open].title.Text = `{shelf.title}  {count}/{shelf.size}`
	local over = pointed and held[pointed]
	hint.Text = if over then Hardware.about(over.kind, over.m) elseif carried + count == 0 then "Nothing to put away yet. Bring something back!" elseif open == "Cargo" then "The crew shares what the cargo is worth." else "Tap to move. Drag to choose a slot."
	storeAll.TextTransparency = if carried > 0 then 0 else 0.55
end

local function set(place: string?)
	if open ~= place then
		letGo()
		table.clear(held)
		pointed = nil
	end
	open = place
	HudController.ShelfOpen, context.Enabled = place ~= nil, place ~= nil
	ProximityPromptService.Enabled = place == nil -- no labels behind the screen
	local body = root()
	openedAt = if body then body.Position else Vector3.zero
	draw()
	HudController.Draw()
end

local function crate(place: string, name: string, x: number, w: number, color: Color3, columns: number, rows: number, count: number, bayW: number, bayH: number, pitchX: number, pitchY: number)
	local all, title = Hardware.crate(panel, name, x, 32, w, 282, color)
	crates[place] = { all = all, title = title }
	local left = (w - (columns - 1) * pitchX - bayW) / 2
	for slot = 1, count do
		local cell: Drag.Cell
		local bay = Hardware.bay(all, `{place}{slot}`, bayW, function()
			local item = held[cell]
			if item and open and not dragging() then
				State.ask("Move", item.id, if place == "Hand" then open else "Hand")
			end
		end, bayH)
		cell = { bay = bay, place = place, slot = slot }
		bay.base.Position = UDim2.fromOffset(left + (slot - 1) % columns * pitchX, 27 + (slot - 1) // columns * pitchY)
		bay.base.ZIndex = 3
		local function point(on: boolean)
			if on then
				pointed = cell
			elseif pointed == cell then
				pointed = nil
			end
			if open then
				draw()
			end
		end
		for event, on in { MouseEnter = true, MouseLeave = false, SelectionGained = true, SelectionLost = false } do
			(bay.face :: any)[event]:Connect(function()
				point(on)
			end)
		end
		table.insert(cells, cell)
	end
end

function ShelfController.Start()
	gui = Kit.gui("RunShelf", 6)
	panel = Ui.make("Frame", { Name = "Shelf", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(WIDE, HIGH), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, panel)
	Hardware.steel(panel, 3, 8, WIDE - 6, HIGH - 20, 14)
	crate("Hand", "Pockets", 22, 250, Kit.IVORY, 2, 2, RunConfig.HandSlots + 1, 104, 84, 112, 92)
	crate("Locker", "Locker", 344, 434, SHELVES.Locker.color, 4, 4, SHELVES.Locker.size, 94, 57, 101, 61.5)
	crate("Cargo", "Cargo", 344, 434, SHELVES.Cargo.color, 4, 3, SHELVES.Cargo.size, 94, 76, 101, 82)
	storeAll = Kit.button(crates.Hand.all, "STORE ALL", 20, 214, 210, 52, Kit.YELLOW, Hardware.INK, 24, function()
		if open then
			State.ask("StoreAll", open)
		end
	end)
	;(storeAll.Parent :: Frame).ZIndex = 3

	-- The plate with both arrows between the crates
	local plate = Hardware.steel(panel, 279, 112, 58, 116, 9)
	plate.ZIndex = 2
	local badge = Ui.make("Frame", { Name = "Swap", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(308, 170), Size = UDim2.fromOffset(64, 64), BackgroundColor3 = Hardware.STEEL_DARK, ZIndex = 4 }, panel)
	Ui.make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, badge)
	Ui.make("UIStroke", { Color = Hardware.INK, Thickness = 3 }, badge)
	Hardware.icon(badge, "Go", UDim2.fromScale(0.5, 0.33), 30, Kit.YELLOW)
	Hardware.icon(badge, "Go", UDim2.fromScale(0.5, 0.67), 30, Kit.YELLOW).Rotation = 180

	local note = Hardware.paper(panel, WIDE / 2 - 270, HIGH - 30, 540, 27)
	note.ZIndex = 5
	for i, x in { 12, 528 } do
		Hardware.screw(note, UDim2.fromOffset(x, 13), 8, i * 40, 5)
	end
	hint = Kit.text(note, "", 22, 0, 496, 27, 16, Hardware.INK, Enum.TextXAlignment.Center, Kit.BOLD)
	hint.ZIndex, hint.RichText = 5, true
	local close = Hardware.round(panel, "Close", "Cross", 58, function()
		set(nil)
	end)
	close.base.Position, close.base.ZIndex, close.label.TextSize = UDim2.fromOffset(WIDE - 20, 24), 6, 12
	close.face.Selectable = true

	dragging, letGo = Drag.watch(gui, cells, function(cell)
		return held[cell] ~= nil
	end, function(from, to)
		local item = held[from]
		if item and open then
			local mine = { id = item.id, place = to.place, slot = to.slot, till = os.clock() + 0.7 }
			moving = mine
			State.ask("Move", item.id, to.place, to.slot)
			draw()
			task.delay(0.75, function() -- refused, so it goes back
				if moving == mine then
					moving = nil
					draw()
				end
			end)
		end
	end)

	-- On a controller B closes the screen, and does not sneak while it is open.
	context.Name, context.Priority, context.Sink, context.Enabled = "Shelf", 2000, true, false
	local back, binding = Instance.new("InputAction"), Instance.new("InputBinding")
	back.Name, back.Type, binding.KeyCode = "Close", Enum.InputActionType.Bool, Enum.KeyCode.ButtonB
	binding.Parent, back.Parent, context.Parent = back, context, gui
	back.Pressed:Connect(function()
		set(nil)
	end)
	Ui.focus(panel, function()
		for _, cell in cells do
			if held[cell] and (cell.place == "Hand" or cell.place == open) then
				return cell.bay.face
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
		moving = nil
		draw()
	end)
	State.on({ "Phase" }, function()
		local phase = State.get("Phase")
		if open and (phase == "Ended" or phase == "Write" or phase == "Reveal" or phase == "Excuse") then -- something else needs the whole screen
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
