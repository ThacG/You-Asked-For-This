--!strict
-- The tags that hang from the upper edge of the lobby: your money, the shop, your own things, the boards and the settings. They use the free part of Roblox's
-- own top bar, so they cover nothing. After assets/previews/ui/Concept_Invite_B.png.
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Client = script.Parent
local Icons = require(Client:WaitForChild("Icons"))
local Kit = require(Client:WaitForChild("Kit"))
local Ui = require(Client:WaitForChild("Ui"))

local HudView = {}
local make, CUT = Ui.make, Kit.CUT
local WIDE, HIGH = 346, 52

export type View = { money: (number) -> (), show: (boolean) -> (), wide: () -> number }

function HudView.new(gui: ScreenGui, open: (string) -> ()): View
	gui.ScreenInsets = Enum.ScreenInsets.None
	local row = make("Frame", { Name = "Tags", AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(WIDE, HIGH), BackgroundTransparency = 1 }, gui)
	local scale = make("UIScale", {}, row)
	local function string_(x: number)
		Kit.box(row, x, -30, 2, 42, CUT.Brown)
	end
	string_(14)
	string_(112)
	local purse = Kit.press(row, "", 0, 8, 126, 40, CUT.White, CUT.Red, 21, function()
		open("Shop")
	end, nil, -1)
	purse.key.Name = "Money"
	local signs = {}
	for i, tag in { { "Shop", "Bag", CUT.Sun, "▲" }, { "Stuff", "Box", CUT.Orange, "◄" }, { "Boards", "Cup", CUT.Leaf, "►" }, { "Settings", "Gear", CUT.Lilac, "▼" } } :: { { any } } do
		local x = 140 + (i - 1) * 52
		string_(x + 21)
		local press = Kit.press(row, "", x, 5, 44, 44, tag[3], CUT.Ink, 15, function()
			open(tag[1])
		end, nil, if i % 2 == 0 then 2 else -2)
		press.key.Name = tag[1]
		if tag[1] == "Stuff" then
			Icons.paper(press.face, "Box", UDim2.fromScale(0.5, 0.48), 36)
		else
			Icons.sign(press.face, tag[2], UDim2.fromScale(0.5, 0.5), 25, CUT.Ink, tag[3])
		end
		local pad = Kit.text(press.face, tag[4], 26, 28, 24, 24, 15, CUT.White, Enum.TextXAlignment.Center) -- the direction of the pad that opens it
		make("UIStroke", { Color = CUT.Ink, Thickness = 2 }, pad)
		table.insert(signs, pad)
	end
	local function place()
		local bar = GuiService.TopbarInset
		local room = gui.AbsoluteSize
		local right = if bar.Width > 0 then bar.Max.X else room.X
		local left = if bar.Width > 0 then bar.Min.X else 0
		scale.Scale = math.min(math.clamp(room.Y / 720, 1, 1.2) * math.min(Ui.text(), 1.15), math.max(0.8, (right - left - 12) / WIDE))
		row.Position = UDim2.fromOffset(right - 8, 0)
	end
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(place)
	Ui.sized(gui, place)
	local function hints()
		for _, pad in signs do
			pad.Visible = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
		end
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(hints)
	hints()
	local free = make("Frame", { Name = "TagKeys", BackgroundTransparency = 1, Size = UDim2.new() }, gui) -- the pad belongs to a menu while something is selected
	local function listen()
		free.Visible = row.Visible and GuiService.SelectedObject == nil
	end
	GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(listen)
	row:GetPropertyChangedSignal("Visible"):Connect(listen)
	listen()
	Kit.keys(gui, free, {
		[Enum.KeyCode.DPadUp] = function()
			open("Shop")
		end,
		[Enum.KeyCode.DPadLeft] = function()
			open("Stuff")
		end,
		[Enum.KeyCode.DPadRight] = function()
			open("Boards")
		end,
		[Enum.KeyCode.DPadDown] = function()
			open("Settings")
		end,
	})
	return {
		money = function(amount)
			purse.key.Text = Kit.money(amount)
			purse.key.TextSize = if amount >= 1e6 then 17 else 21
		end,
		show = function(on)
			row.Visible = on
		end,
		wide = function() -- how much of the upper edge is taken
			return WIDE * scale.Scale + 24
		end,
	}
end

function HudView.example(gui: ScreenGui): View
	local view = HudView.new(gui, function() end)
	view.money(1240)
	return view
end

return HudView
