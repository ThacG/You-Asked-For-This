--!strict
-- The menu of the lobby, around the edges as players know it from other games: money and the large buttons on the left, rewards and friends on
-- the right, the own level at the bottom, and only two small tags at the top. Both lower corners stay free for thumbs.
-- Drawn in the paper of assets/previews/ui/Concept_Invite_B.png and Concept_Shop_A.png.
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Levels = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Levels")) :: any
local OfficeText = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("OfficeText"))
local Client = script.Parent
local Icons = require(Client:WaitForChild("Icons"))
local Kit = require(Client:WaitForChild("Kit"))
local Ui = require(Client:WaitForChild("Ui"))

local HudView = {}
local make, CUT = Ui.make, Kit.CUT
local CENTER = Enum.TextXAlignment.Center
local MIDDLE = UDim2.fromScale(0.5, 0.42)
local WORDS = OfficeText.Hud
local TOP, TOP_HIGH = 112, 52 -- the two tags
local LEFT, LEFT_HIGH = 180, 236
local RIGHT, RIGHT_HIGH = 88, 286
local BAR, BAR_HIGH = 380, 46

export type Level = { level: number, stars: number, rank: string, into: number, need: number, soon: { name: string, level: number }? } -- soon: the next thing the shop sells them
export type View = {
	money: (number) -> (), show: (on: boolean, party: boolean?) -> (), wide: () -> number,
	-- show, party: the strip of a waiting crew lies where the level is
	level: (Level) -> (), -- fills the bar at the bottom
	news: (name: string, on: boolean) -> (), -- the red dot on a button
	clock: (words: string?) -> (), -- the small strip under the time clock
	face: (picture: string) -> (), -- the photo on the profile button
}

type Tile = { key: TextButton, face: ImageLabel, base: Frame, pad: TextLabel?, dot: Frame }

-- A large square of coloured card with a picture on it and its name along the lower edge.
local function tile(parent: Instance, name: string, x: number, y: number, size: number, color: Color3, turn: number, act: () -> ()): Tile
	local press = Kit.press(parent, "", x, y, size, size, color, CUT.Ink, 15, act, nil, turn)
	press.key.Name = name
	local words = WORDS[name]
	local label = Kit.text(press.face, words, -8, size - 25, size + 16, 24, Kit.size(words, size + 10, 19), CUT.White, CENTER, Kit.COMIC)
	label.Name, label.ZIndex, label.TextTruncate = "Label", 3, Enum.TextTruncate.None
	make("UIStroke", { Color = CUT.Ink, Thickness = 2.5 }, label)
	local dot = Kit.box(press.base, size - 17, -7, 24, 24, CUT.Red, 12)
	if name ~= "Invite" then
		press.key:SetAttribute("Sfx", "") -- the screen that opens is heard instead
	end
	dot.Name, dot.Visible, dot.ZIndex = "New", false, 4
	make("UIStroke", { Color = CUT.White, Thickness = 2.5 }, dot)
	Kit.text(dot, "!", 0, 1, 24, 23, 19, CUT.White, CENTER, Kit.COMIC)
	return { key = press.key, face = press.face, base = press.base, dot = dot }
end

local function hint(parent: Instance, words: string, x: number, y: number): TextLabel
	local pad = Kit.text(parent, words, x, y, 28, 24, 15, CUT.White, CENTER)
	pad.Name, pad.ZIndex = "Pad", 5
	make("UIStroke", { Color = CUT.Ink, Thickness = 2 }, pad)
	return pad
end

-- A small ring binder, an envelope and a photo, put together from paper that is there already.
local function binder(parent: Instance)
	local all = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = MIDDLE, Size = UDim2.fromOffset(52, 56), BackgroundTransparency = 1, Rotation = -5 }, parent)
	Kit.piece(all, "Scrap", 2, 0, 48, 54, Color3.fromHex("A62B3C"), 0, 2, 3)
	Kit.piece(all, "Scrap", 14, 5, 34, 44, Color3.fromHex("F7EBD3"), 0, 0, 0)
	for _, y in { 8, 21, 34 } do
		Kit.art(all, "Ring", 1, y, 21, 12)
	end
	Icons.paper(all, "Monster", UDim2.fromOffset(32, 27), 31)
end
local function envelope(parent: Instance)
	local all = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = MIDDLE, Size = UDim2.fromOffset(58, 42), BackgroundTransparency = 1, Rotation = 4 }, parent)
	Kit.piece(all, "Scrap", 0, 0, 58, 42, Color3.fromHex("F7EBD3"), 0, 2, 3)
	for _, y in { 3, 33 } do
		local post = Kit.art(all, "Airmail", 5, y, 48, 6)
		post.ScaleType, post.TileSize = Enum.ScaleType.Tile, UDim2.fromOffset(36, 6)
	end
	local seal = Kit.box(all, 17, 9, 24, 24, CUT.Coral, 12)
	Icons.sign(seal, "More", UDim2.fromScale(0.5, 0.5), 14, CUT.White)
end
local function photo(parent: Instance): ImageLabel
	local all = Kit.piece(parent, "Scrap", 0, 0, 52, 56, CUT.White, 4, 0, 4)
	all.base.AnchorPoint, all.base.Position = Vector2.new(0.5, 0.5), MIDDLE
	local back = Kit.box(all.face, 5, 5, 42, 38, CUT.Teal)
	back.ClipsDescendants = true
	local face = make("ImageLabel", { Name = "Me", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromOffset(42, 42), BackgroundTransparency = 1 }, back)
	Kit.art(all.base, "Paperclip", 2, -9, 13, 21).Rotation = -12
	return face
end

function HudView.new(gui: ScreenGui, open: (string) -> ()): View
	gui.ScreenInsets = Enum.ScreenInsets.None
	local function call(name: string): () -> ()
		return function()
			open(name)
		end
	end
	local pads: { TextLabel } = {}

	-- The two tags at the top, beside Roblox's own buttons
	local top = make("Frame", { Name = "Tags", AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(TOP, TOP_HIGH), BackgroundTransparency = 1 }, gui)
	local topScale = make("UIScale", {}, top)
	for i, tag in { { "Boards", "Cup", CUT.Leaf, "►" }, { "Settings", "Gear", CUT.Lilac, "▼" } } :: { { any } } do
		local x = 8 + (i - 1) * 52
		Kit.box(top, x + 21, -30, 2, 42, CUT.Brown)
		local press = Kit.press(top, "", x, 5, 44, 44, tag[3], CUT.Ink, 15, call(tag[1]), nil, if i % 2 == 0 then 2 else -2)
		press.key.Name = tag[1]
		press.key:SetAttribute("Sfx", "")
		Icons.sign(press.face, tag[2], UDim2.fromScale(0.5, 0.5), 25, CUT.Ink, tag[3])
		table.insert(pads, hint(press.face, tag[4], 26, 28))
	end

	-- Everything along the other edges keeps clear of the camera in a phone
	local edge = make("ScreenGui", { Name = gui.Name .. "Edges", ResetOnSpawn = false, DisplayOrder = gui.DisplayOrder, ZIndexBehavior = gui.ZIndexBehavior, ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets, Enabled = gui.Enabled }, gui.Parent)
	gui:GetPropertyChangedSignal("Enabled"):Connect(function()
		edge.Enabled = gui.Enabled
	end)
	gui.Destroying:Once(function()
		edge:Destroy()
	end)
	local tiles: { [string]: Tile } = {}

	local left = make("Frame", { Name = "Left", AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(LEFT, LEFT_HIGH), BackgroundTransparency = 1 }, edge)
	local leftScale = make("UIScale", {}, left)
	local purse = Kit.press(left, "", 2, 0, 172, 44, CUT.White, CUT.Red, 25, call("Shop"), nil, -1)
	purse.key.Name = "Money"
	purse.key:SetAttribute("Sfx", "")
	Icons.paper(purse.base, "Coins", UDim2.fromOffset(20, 20), 46)
	purse.key.Position, purse.key.Size = UDim2.fromOffset(38, 0), UDim2.new(1, -42, 1, 0)
	for i, one in { { "Shop", CUT.Sun, -1.5 }, { "Stuff", CUT.Orange, 1 }, { "Index", CUT.Leaf, 1 }, { "File", CUT.Sky, -1 } } :: { { any } } do
		tiles[one[1]] = tile(left, one[1], (i - 1) % 2 * 90 + 2, 56 + (i - 1) // 2 * 92, 82, one[2], one[3], call(one[1]))
	end
	Icons.paper(tiles.Shop.face, "Bag", MIDDLE, 66)
	Icons.paper(tiles.Stuff.face, "Box", MIDDLE, 68)
	binder(tiles.Index.face)
	local me = photo(tiles.File.face)
	table.insert(pads, hint(tiles.Shop.face, "▲", 2, 2))
	table.insert(pads, hint(tiles.Stuff.face, "◄", 2, 2))

	local right = make("Frame", { Name = "Right", AnchorPoint = Vector2.new(1, 0.5), Size = UDim2.fromOffset(RIGHT, RIGHT_HIGH), BackgroundTransparency = 1 }, edge)
	local rightScale = make("UIScale", {}, right)
	for i, one in { { "Clock", CUT.Coral, 1.5, 0 }, { "Daily", CUT.Lilac, -1, 112 }, { "Invite", CUT.Leaf, 1, 204 } } :: { { any } } do
		tiles[one[1]] = tile(right, one[1], 2, one[4], 82, one[2], one[3], call(one[1]))
	end
	Icons.paper(tiles.Clock.face, "Clock", MIDDLE, 66)
	Icons.paper(tiles.Daily.face, "Contract", MIDDLE, 66)
	envelope(tiles.Invite.face)
	table.insert(pads, hint(tiles.Clock.face, "RB", 2, 2))
	table.insert(pads, hint(tiles.Daily.face, "LB", 2, 2))
	local strip = Kit.piece(right, "Scrap", 9, 85, 68, 23, CUT.White, -1, 0, 3)
	strip.base.Name, strip.base.Visible = "Next", false
	local soon = Kit.text(strip.face, "", 0, 0, 68, 23, 16, CUT.Ink, CENTER, Kit.COMIC)

	-- The own level
	local bar = make("Frame", { Name = "Level", AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(BAR, BAR_HIGH), BackgroundTransparency = 1, Visible = false }, edge)
	local barScale = make("UIScale", {}, bar)
	Kit.piece(bar, "Strip", 22, 5, BAR - 26, 36, Color3.fromHex("F7EBD3"), 0, 0, 4)
	local rank = Kit.text(bar, "", 58, 9, 118, 28, 18, CUT.Ink, Enum.TextXAlignment.Left, Kit.COMIC)
	local groove = Kit.box(bar, 180, 15, BAR - 204, 16, CUT.White, 8)
	make("UIStroke", { Color = CUT.Ink, Thickness = 2.5 }, groove)
	local fill = Kit.box(groove, 0, 0, 0, 16, CUT.Pine, 8)
	fill.Size = UDim2.fromScale(0, 1)
	local next_ = Kit.piece(bar, "Scrap", 176, -18, BAR - 196, 22, CUT.White, 0.5, 0, 3)
	local coming = Kit.text(next_.face, "", 4, 0, BAR - 204, 22, 14, CUT.Ink, CENTER, Kit.COMIC)
	next_.base.Name, next_.base.Visible = "Soon", false
	local stamp = Kit.box(bar, 2, 0, 46, 46, CUT.White, 23)
	make("UIStroke", { Color = CUT.Red, Thickness = 3.5 }, stamp)
	local number = Kit.text(stamp, "", 0, 1, 46, 46, 22, CUT.Red, CENTER, Kit.COMIC)
	number.Rotation = -8

	local on, crowded, playing = true, false, nil :: Tween?
	local function place()
		local inset = GuiService.TopbarInset
		local all, room = gui.AbsoluteSize, edge.AbsoluteSize
		local far = if inset.Width > 0 then inset.Max.X else all.X
		topScale.Scale = math.clamp(all.Y / 720, 1, 1.2) * math.min(Ui.text(), 1.15)
		top.Position = UDim2.fromOffset(far - 8, 0)
		-- Large screens show it at half height. On a phone there is only the strip between Roblox's own buttons and the thumbs.
		local small = room.Y < 520
		local size = math.clamp(room.Y / 760, 0.66, 1.35) * (if small then 1 else math.min(Ui.text(), 1.2))
		leftScale.Scale, rightScale.Scale, barScale.Scale = size, size, math.max(size, 0.72)
		local head = 62 -- what Roblox keeps at the top
		local y = if small then math.max(head + LEFT_HIGH * size / 2, room.Y * 0.4) else room.Y * 0.53
		local y2 = if small then math.max(head + RIGHT_HIGH * size / 2, room.Y * 0.4) else room.Y * 0.53
		left.Position, right.Position = UDim2.fromOffset(if small then 8 else 14, y), UDim2.new(1, if small then -8 else -14, 0, y2)
		bar.Position = UDim2.new(0.5, 0, 1, if small then -6 else -14)
	end
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(place)
	Ui.sized(gui, place)
	edge:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)

	local function hints()
		for _, pad in pads do
			pad.Visible = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
		end
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(hints)
	hints()
	local free = make("Frame", { Name = "TagKeys", BackgroundTransparency = 1, Size = UDim2.new() }, gui) -- the pad belongs to a menu while something is selected
	local function listen()
		free.Visible = on and GuiService.SelectedObject == nil
	end
	GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(listen)
	listen()
	Kit.keys(gui, free, {
		[Enum.KeyCode.DPadUp] = call("Shop"),
		[Enum.KeyCode.DPadLeft] = call("Stuff"),
		[Enum.KeyCode.DPadRight] = call("Boards"),
		[Enum.KeyCode.DPadDown] = call("Settings"),
		[Enum.KeyCode.ButtonR1] = call("Clock"),
		[Enum.KeyCode.ButtonL1] = call("Daily"),
	})

	-- A button with something new nods now and then, one at a time and never when things should hold still
	local nodding = task.spawn(function()
		local turn = 0
		while true do
			task.wait(4)
			local waiting = {}
			for _, name in { "Clock", "Index", "Daily", "Stuff" } do
				if tiles[name].dot.Visible then
					table.insert(waiting, tiles[name].base)
				end
			end
			if #waiting > 0 and on and not Ui.calm() then
				turn = turn % #waiting + 1
				local base = waiting[turn]
				local rest = base:GetAttribute("Rest") or base.Rotation
				base:SetAttribute("Rest", rest)
				TweenService:Create(base, TweenInfo.new(0.09, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 3, true), { Rotation = rest + 5 }):Play()
			end
		end
	end)
	gui.Destroying:Once(function()
		task.cancel(nodding)
	end)

	return {
		money = function(amount)
			purse.key.Text = Kit.money(amount)
			purse.key.TextSize = Kit.size(purse.key.Text, 126, 25)
		end,
		show = function(now, party)
			on, crowded = now, party == true
			top.Visible, left.Visible, right.Visible = now, now, now
			bar.Visible = now and not crowded and number.Text ~= ""
			listen()
		end,
		wide = function() -- how much of the upper edge is taken
			return TOP * topScale.Scale + 24
		end,
		level = function(now)
			number.Text = tostring(now.level)
			number.TextSize = if now.level >= 100 then 18 else 22
			local row = Levels.Ranks[1]
			for _, one in Levels.Ranks do
				row = if one.id == now.rank then one else row
			end
			rank.Text = row.name:upper()
			rank.TextSize = Kit.size(rank.Text, 118, 18)
			next_.base.Visible = now.soon ~= nil
			coming.Text = if now.soon then `{OfficeText.Kit.Level:format(now.soon.level)}: {now.soon.name:upper()}` else ""
			coming.TextSize = Kit.size(coming.Text, BAR - 212, 14)
			local goal = UDim2.fromScale(if now.need > 0 then math.clamp(now.into / now.need, 0.04, 1) else 1, 1)
			if playing then
				playing:Cancel()
			end
			if Ui.calm() or not RunService:IsRunning() then
				fill.Size = goal
			else
				local tween = TweenService:Create(fill, TweenInfo.new(0.7, Enum.EasingStyle.Quad), { Size = goal })
				playing = tween
				tween:Play()
			end
			bar.Visible = on and not crowded
		end,
		news = function(name, now)
			tiles[name].dot.Visible = now
		end,
		clock = function(words)
			strip.base.Visible = words ~= nil
			soon.Text = words or ""
			soon.TextSize = Kit.size(soon.Text, 62, 16)
			soon.TextColor3 = if words == WORDS.Ready then CUT.Pine else CUT.Ink
		end,
		face = function(picture)
			me.Image = picture
		end,
	}
end

function HudView.example(gui: ScreenGui): View
	local view = HudView.new(gui, function() end)
	view.money(12480)
	view.level({ level = 36, stars = 0, rank = "Employee", into = 1100, need = 1570, soon = { name = "Deep desk", level = 36 } })
	view.news("Clock", true)
	view.news("Index", true)
	view.clock("4:32")
	return view
end

return HudView
