--!strict
-- Moving the thumb buttons of a touch screen: drag one where it should go, make it smaller or larger, done. Opened from the settings, in the
-- lobby and in a run. It shows its own copies, the real ones step aside meanwhile (attribute MovingThumbs, see Thumbs).
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Settings = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Settings"))
local Client = script.Parent
local Hardware = require(Client:WaitForChild("Hardware")) :: any
local Kit = require(Client:WaitForChild("Kit"))
local Thumbs = require(Client:WaitForChild("Thumbs"))
local Ui = require(Client:WaitForChild("Ui"))

local ThumbView = {}
local make, CUT = Ui.make, Kit.CUT
local GAP = 3 -- pixels between two buttons at least

export type Data = { read: (id: string) -> any, change: (id: string, value: any) -> (), close: () -> () }

-- Returns what takes it away again.
function ThumbView.open(gui: ScreenGui, data: Data): () -> ()
	local me = Players.LocalPlayer
	local links: { RBXScriptConnection } = {}
	-- The world stays visible and quiet: this field takes every touch beside the buttons.
	local field = make("TextButton", { Name = "ThumbField", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Selectable = false, Modal = true }, gui)
	gui.ClipToDeviceSafeArea = false -- the shade also lies beside the notch
	make("Frame", { Name = "Shade", Position = UDim2.fromOffset(-300, -300), Size = UDim2.new(1, 600, 1, 600), BackgroundColor3 = CUT.Ink, BackgroundTransparency = 0.45 }, field)
	field:SetAttribute("Sfx", "")
	local jump = make("Frame", { Name = "Jump", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = CUT.White, BackgroundTransparency = 0.75 }, field)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, jump)
	make("UIStroke", { Color = CUT.White, Thickness = 2.5 }, jump)
	local word = Kit.text(jump, "JUMP", 0, 0, 0, 0, 15, CUT.White, Enum.TextXAlignment.Center, Kit.COMIC)
	word.Size = UDim2.fromScale(1, 1)

	-- The pockets lie at the bottom during a contract. In the lobby there are none, so their place is marked.
	local belt = make("Frame", { Name = "Pockets", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.fromOffset(330, 90), BackgroundColor3 = CUT.White, BackgroundTransparency = 0.85 }, field)
	Ui.fit(gui, belt, 830, 345, 0, 0)
	make("UICorner", { CornerRadius = UDim.new(0, 12) }, belt)
	make("UIStroke", { Color = CUT.White, Thickness = 2.5 }, belt)
	local pockets = Kit.text(belt, "POCKETS", 0, 0, 0, 0, 15, CUT.White, Enum.TextXAlignment.Center, Kit.COMIC)
	pockets.Size = UDim2.fromScale(1, 1)

	local WIDE, HIGH = 424, 112
	local sheet = make("Frame", { Name = "Sheet", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.fromOffset(WIDE, HIGH), BackgroundTransparency = 1, ZIndex = 5 }, field)
	Ui.fit(gui, sheet, 830, 345, 0, 0)
	Kit.piece(sheet, "Paper", 0, 0, WIDE, HIGH, Kit.WHITE, 0, 0, 5)
	local hint = Kit.text(sheet, "", 16, 8, WIDE - 32, 36, 16, Kit.SLATE, Enum.TextXAlignment.Center, Kit.PLAIN)
	hint.TextWrapped, hint.TextTruncate = true, Enum.TextTruncate.None

	local buttons: { [string]: any } = {}
	local chosen = Thumbs.List[1][1]
	local draw: () -> ()
	local function box(name: string, saved: any): (Vector2, number) -- middle and half its width
		local at, scale = Thumbs.where(gui, name, saved)
		return at, Thumbs.SIZE * scale / 2
	end
	-- What lies in the way of this button there, if anything.
	local function blocked(name: string, saved: string): string?
		local at, half = box(name, saved)
		local x, y, round = Thumbs.jump(gui)
		if (at - (gui.AbsoluteSize - Vector2.new(x, y))).Magnitude < half + round + GAP then
			return "JUMP"
		end
		for other in buttons do
			if other ~= name then
				local there, wide = box(other, data.read("Spot" .. other))
				if (at - there).Magnitude < half + wide + GAP then
					return other:upper()
				end
			end
		end
		for what, item in { ["this paper"] = sheet, ["the pockets"] = belt } do
			local corner = item.AbsolutePosition - gui.AbsolutePosition
			local near = Vector2.new(math.clamp(at.X, corner.X, corner.X + item.AbsoluteSize.X), math.clamp(at.Y, corner.Y, corner.Y + item.AbsoluteSize.Y))
			if (at - near).Magnitude < half then
				return what
			end
		end
		return nil
	end
	local function value(at: Vector2, size: number): string
		local view = gui.AbsoluteSize
		return Settings.clean("SpotSprint", `{math.clamp(math.round(at.X / view.X * 1000), 0, 1000)},{math.clamp(math.round(at.Y / view.Y * 1000), 0, 1000)},{size}`)
	end
	local function size(name: string): number
		local own = Settings.spot(data.read("Spot" .. name))
		return if own then own.size else 100
	end
	local function put(name: string, new: string)
		local wall = blocked(name, new)
		if wall then
			hint.Text = `{name:upper()} would cover {wall}. Please leave some room.`
		else
			data.change("Spot" .. name, new)
			hint.Text = `{name:upper()}: {size(name)}%. Drag it, or press - and +.`
		end
		draw()
	end
	local function grow(by: number)
		local at = box(chosen, data.read("Spot" .. chosen))
		local new = math.clamp(size(chosen) + by, Settings.Least, Settings.Most)
		put(chosen, value(at, new))
	end

	for _, entry in Thumbs.List do
		local name = entry[1]
		local button = Hardware.round(field, name, entry[2], Thumbs.SIZE, function() end)
		button.base.ZIndex = 2
		button.scale = make("UIScale", {}, button.base)
		buttons[name] = button
		button.face.InputBegan:Connect(function(input: InputObject)
			local touch = input.UserInputType == Enum.UserInputType.Touch
			if not touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
				return
			end
			chosen = name
			hint.Text = `{name:upper()}: {size(name)}%. Drag it, or press - and +.`
			draw()
			local start, from = Vector2.new(input.Position.X, input.Position.Y), box(name, data.read("Spot" .. name))
			local now = from
			local moved: RBXScriptConnection, ended: RBXScriptConnection
			moved = UserInputService.InputChanged:Connect(function(new)
				if new == input or (not touch and new.UserInputType == Enum.UserInputType.MouseMovement) then
					now = from + Vector2.new(new.Position.X, new.Position.Y) - start
					local saved = value(now, size(name))
					local at = Thumbs.where(gui, name, saved)
					button.base.Position = UDim2.fromOffset(at.X, at.Y)
					button.tint(if blocked(name, saved) then CUT.Coral else CUT.Sun)
				end
			end)
			ended = UserInputService.InputEnded:Connect(function(new)
				if new == input or (not touch and new.UserInputType == Enum.UserInputType.MouseButton1) then
					moved:Disconnect()
					ended:Disconnect()
					if (now - from).Magnitude > 6 and field.Parent then -- less is only a tap
						put(name, value(now, size(name)))
					else
						draw()
					end
				end
			end)
			table.insert(links, moved)
			table.insert(links, ended)
		end)
	end
	function draw()
		for name, button in buttons do
			local at, scale = Thumbs.where(gui, name, data.read("Spot" .. name))
			button.scale.Scale, button.base.Position = scale, UDim2.fromOffset(at.X, at.Y)
			button.tint(if name == chosen then CUT.Sun else Kit.IVORY)
		end
		local x, y, round = Thumbs.jump(gui)
		jump.Position, jump.Size = UDim2.new(1, -x, 1, -y), UDim2.fromOffset(round * 2, round * 2)
	end

	Kit.press(sheet, "-", 18, 52, 62, 44, CUT.Sky, CUT.Ink, 46, function()
		grow(-10)
	end).key.Name = "Smaller"
	Kit.press(sheet, "+", 90, 52, 62, 44, CUT.Sky, CUT.Ink, 38, function()
		grow(10)
	end).key.Name = "Larger"
	Kit.press(sheet, "AS BEFORE", 164, 52, 118, 44, CUT.Grey, CUT.Ink, 17, function()
		for name in buttons do
			if data.read("Spot" .. name) ~= "" then
				data.change("Spot" .. name, "")
			end
		end
		hint.Text = "Back where the factory put them."
		draw()
	end).key.Name = "Reset"
	Kit.press(sheet, "DONE", 294, 50, 112, 48, CUT.Coral, CUT.White, 26, data.close).key.Name = "Done"

	hint.Text = "Drag a button where your thumb wants it."
	if me then
		me:SetAttribute("MovingThumbs", true)
	end
	table.insert(links, gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(draw))
	draw()
	return function()
		for _, link in links do
			link:Disconnect()
		end
		field:Destroy()
		if me then
			me:SetAttribute("MovingThumbs", nil)
		end
	end
end

return ThumbView
