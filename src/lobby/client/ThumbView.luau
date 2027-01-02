--!strict
-- MOVE THE SCREEN: everybody puts the parts of the run screen where they want them, larger or smaller, more see-through, or away. Opened from
-- the settings, in the lobby and in a run, with a thumb, a mouse or a controller. A touch screen has its thumb buttons in here, too, and a
-- layout of its own. It shows copies, the real parts step aside meanwhile (attribute MovingThumbs, see Layer and Thumbs). The rules of what
-- may lie where are in Layout.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Common = game:GetService("ReplicatedStorage"):WaitForChild("Common")
local Keys = require(Common:WaitForChild("Client"):WaitForChild("Keys"))
local Layout = require(Common:WaitForChild("Layout"))
local Settings = require(Common:WaitForChild("Settings"))
local Client = script.Parent
local Hardware = require(Client:WaitForChild("Hardware")) :: any
local Kit = require(Client:WaitForChild("Kit"))
local Sticker = require(Client:WaitForChild("Sticker")) :: any
local Thumbs = require(Client:WaitForChild("Thumbs"))
local Ui = require(Client:WaitForChild("Ui"))

local ThumbView = {}
local make, CUT = Ui.make, Kit.CUT
local CENTER = Enum.TextXAlignment.Center
local WIDE, HIGH = 546, 148 -- of the paper
local GAP = 3 -- pixels between two thumb buttons at least
local PACE = 420 -- pixels a second with the stick pushed all the way
local OFF = 0.72 -- how faint a hidden part is drawn
local ARROWS: { [string]: string } = { DPadLeft = "◀", DPadDown = "▼", DPadRight = "▶", DPadUp = "▲" } -- their names are too long for the corner of a button

export type Data = { read: (id: string) -> any, change: (id: string, value: any) -> (), close: () -> () }
-- Everything that can be changed, before it is saved. spots: the thumb buttons.
type Draft = { plan: Layout.Plan, spots: { [string]: string } }
type Ghost = { base: Frame, scale: UIScale, group: CanvasGroup, hit: TextButton, line: UIStroke }

-- What the parts look like. Everything is measured from the anchor of the part, as in Layout.reach.
local DRAW: { [string]: (Frame, Layout.Env) -> () } = {
	Clock = function(on, env)
		local k = Layout.ticket(env.phone)
		Sticker.art(on, "Ticket", -188 * k, 0, 376 * k, 62, 1)
		Sticker.art(on, "Clock", -97 * k, -71 * k, 194 * k, 92.6 * k, 3)
		Kit.text(on, "1:30", -60 * k, -28 * k, 124 * k, 36 * k, 31 * k, Kit.YELLOW, CENTER, Kit.COMIC).ZIndex = 4
		Kit.text(on, "YOUR GOAL", -168 * k, 22 * k, 336 * k, 20, 18, Sticker.NAVY, CENTER, Kit.COMIC).ZIndex = 4
	end,
	Messages = function(on)
		Hardware.paper(on, -210, 0, 420, 54, 24)
		Kit.text(on, "MESSAGES", -200, 6, 400, 26, 21, Sticker.NAVY, CENTER, Kit.COMIC).ZIndex = 4
		Kit.text(on, "What is going on, in one line.", -200, 30, 400, 20, 14, Kit.SLATE, CENTER, Kit.PLAIN).ZIndex = 4
	end,
	Crew = function(on, env)
		for i, color in { Sticker.MINT, Sticker.SUN, Sticker.MINT, Sticker.MINT } do
			local y = (i - 1) * (if env.phone then 43 else 47)
			Hardware.picture(Sticker.plate(on, 5, y + 6, 36, 36, color, 36, 2.5, 2.5), "Person", UDim2.fromScale(0.5, 0.5), 26, Sticker.NAVY)
			Sticker.words(on, if i == 1 then "YOU" else "MATE", 49, y + 8, 100, 24, 17, Kit.WHITE, nil, 2.5, 2)
		end
	end,
	Pockets = function(on)
		local function pane(x: number, y: number, size: number, round: number, words: string)
			local item = make("Frame", { Name = "Pane", Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(size, size) }, on)
			make("UICorner", { CornerRadius = UDim.new(0, round) }, item)
			Hardware.glass(item)
			Kit.text(item, words, 0, 0, size, size, 17, Kit.WHITE, CENTER, Kit.COMIC)
		end
		for i = 1, 4 do
			pane((i - 3) * 53 + 2.5, -60, 48, 11, tostring(i))
		end
		for i = 1, 2 do
			pane(-116 - i * 52 + 6, -59, 46, 11, "")
			pane(122 + (i - 1) * 52, -59, 46, 23, "")
		end
		local bar = Sticker.plate(on, -72, -76, 164, 7, Sticker.NAVY, 4, 0, 2)
		Kit.box(bar, 0, 0, 120, 7, Sticker.MINT, 4)
		Sticker.art(on, "Shoe", -104, -84, 38, 20.7, 5)
	end,
	Settings = function(on)
		Hardware.picture(Sticker.plate(on, -41, 3, 38, 38, Color3.fromHex("C9B6F2"), 11, 3, 2.5), "Gear", UDim2.fromScale(0.5, 0.5), 32, CUT.Ink)
	end,
	TorchKey = function(on)
		local button = Hardware.round(on, "Torch", "Torch", 46, function() end)
		button.base.Position, button.face.Active, button.face.Interactable = UDim2.fromOffset(-23, -23), false, false
	end,
}

-- Returns what takes it away again.
function ThumbView.open(gui: ScreenGui, data: Data): () -> ()
	local me = Players.LocalPlayer
	local links: { RBXScriptConnection } = {}
	local open = true
	-- The world stays visible and quiet: this field takes every touch beside the parts.
	local field = make("TextButton", { Name = "ThumbField", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Selectable = false, Modal = true }, gui)
	gui.ClipToDeviceSafeArea = false -- the shade also lies beside the notch
	make("Frame", { Name = "Shade", Position = UDim2.fromOffset(-300, -300), Size = UDim2.new(1, 600, 1, 600), BackgroundColor3 = CUT.Ink, BackgroundTransparency = 0.45 }, field)
	field:SetAttribute("Sfx", "")
	local jump = make("Frame", { Name = "Jump", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = CUT.White, BackgroundTransparency = 0.75 }, field)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, jump)
	make("UIStroke", { Color = CUT.White, Thickness = 2.5 }, jump)
	local word = Kit.text(jump, "JUMP", 0, 0, 0, 0, 15, CUT.White, CENTER, Kit.COMIC)
	word.Size = UDim2.fromScale(1, 1)

	local sheet = make("Frame", { Name = "Sheet", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(WIDE, HIGH), BackgroundTransparency = 1, Active = true, ZIndex = 5 }, field)
	Ui.fit(gui, sheet, 830, 345, 0, 0)
	Kit.piece(sheet, "Paper", 0, 0, WIDE, HIGH, Kit.WHITE, 0, 0, 5)
	local hint = Kit.text(sheet, "", 16, 7, WIDE - 32, 26, 16, Kit.SLATE, CENTER, Kit.PLAIN)
	local function say(words: string)
		hint.Text, hint.TextSize = words, Kit.size(words, WIDE - 32, 16)
	end

	-- What there is, and what was there before.
	local env = Thumbs.screen(gui)
	local function saved(): Draft
		local spots = {}
		for _, entry in Thumbs.List do
			spots[entry[1]] = data.read("Spot" .. entry[1])
		end
		return { plan = Layout.read(data.read(Thumbs.setting())), spots = spots }
	end
	local first = { now = saved(), tips = data.read("Hints"), setting = Thumbs.setting() }
	local live: Draft? = nil -- while something is being moved
	local function commit(draft: Draft)
		local text = Layout.write(draft.plan)
		if data.read(Thumbs.setting()) ~= text then
			data.change(Thumbs.setting(), text)
		end
		for name, spot in draft.spots do
			if data.read("Spot" .. name) ~= spot then
				data.change("Spot" .. name, spot)
			end
		end
	end

	-- Thumb buttons ----------------------------------------------------------------------------------------------------------------------
	local thumbs: { [string]: string } = {} -- their names, by what stands on the paper
	for _, entry in Thumbs.List do
		thumbs[entry[1]] = entry[1]:upper()
	end
	local function value(at: Vector2, size: number): string
		local view = gui.AbsoluteSize
		return Settings.clean("SpotSprint", `{math.clamp(math.round(at.X / view.X * 1000), 0, 1000)},{math.clamp(math.round(at.Y / view.Y * 1000), 0, 1000)},{math.round(size)}`)
	end
	local function round(spot: string): number
		local own = Settings.spot(spot)
		return if own then own.size else 100
	end
	-- Thumb buttons and the jump button, as Layout wants them.
	local function others(spots: { [string]: string }): { Layout.Item }
		local list: { Layout.Item } = {}
		if env.touch then
			for name in thumbs do
				local at, scale = Thumbs.where(gui, name, spots[name])
				table.insert(list, { name = thumbs[name], x = at.X, y = at.Y, r = Thumbs.SIZE * scale / 2 + GAP / 2 })
			end
			local x, y, half = Thumbs.jump(gui)
			table.insert(list, { name = "JUMP", x = env.w - x, y = env.h - y, r = half + GAP / 2 })
		end
		return list
	end
	local function items(draft: Draft): { Layout.Item }
		local list = Layout.items(draft.plan, env)
		local more = others(draft.spots)
		return table.move(more, 1, #more, #list + 1, list)
	end

	-- What is wrong with it, if anything.
	local chosen = "Clock"
	local function title(name: string): string
		return thumbs[name] or Layout.Parts[name].name
	end
	local function wrong(draft: Draft): string?
		local a, b = Layout.clash(items(draft), items(saved()))
		if a and b then
			if b == title(chosen) then
				a, b = b, a
			end
			return if a == "MIDDLE" or b == "MIDDLE" then `{if a == "MIDDLE" then b else a} would cover the middle, where you look.` else `{a} would cover {b}. Please leave some room.`
		elseif not Layout.room(draft.plan, env) then
			return "The clock needs room for messages. Higher or lower, please."
		end
		return nil
	end

	-- The copies -------------------------------------------------------------------------------------------------------------------------
	local ghosts: { [string]: Ghost }, buttons: { [string]: any } = {}, {}
	local all: { string } = {} -- everything that can be chosen, in the order of the arrows
	local draw: (boolean?) -> ()
	local keep: (Draft) -> boolean
	local choose: (string) -> ()
	local function corner(name: string, draft: Draft): Vector2 -- the upper left corner of a part, the middle of a thumb button
		if thumbs[name] then
			return (Thumbs.where(gui, name, draft.spots[name]))
		end
		local at = Layout.spot(name, draft.plan, env)
		return Vector2.new(at.x, at.y)
	end
	local function moved(name: string, to: Vector2): Draft
		local now = saved()
		if thumbs[name] then
			now.spots[name] = value(to, round(now.spots[name]))
		else
			now.plan = Layout.drag(name, now.plan, env, to.X, to.Y)
		end
		return now
	end
	local function usual(): string
		if Layout.Parts[chosen] and Layout.Parts[chosen].still then
			return "Advice under your goal. It goes where the clock goes."
		end
		return if env.touch then "Drag it where you want it." elseif UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then "Move it with the left stick." else "Drag it. The mouse wheel changes its size."
	end
	local stop: (() -> ())? = nil -- lets go of what is being dragged
	local function grip(name: string, input: InputObject)
		local touch = input.UserInputType == Enum.UserInputType.Touch
		if stop or (not touch and input.UserInputType ~= Enum.UserInputType.MouseButton1) then
			return
		end
		choose(name)
		if Layout.Parts[name] and Layout.Parts[name].still then
			return
		end
		local start, from = Vector2.new(input.Position.X, input.Position.Y), corner(name, saved())
		local far = 0
		local move: RBXScriptConnection, ended: RBXScriptConnection
		stop = function()
			move:Disconnect()
			ended:Disconnect()
			stop, live = nil, nil
		end
		move = UserInputService.InputChanged:Connect(function(new)
			if new == input or (not touch and new.UserInputType == Enum.UserInputType.MouseMovement) then
				local way = Vector2.new(new.Position.X, new.Position.Y) - start
				far = math.max(far, way.Magnitude)
				if far > 6 then -- less is only a tap
					live = moved(name, from + way)
					draw()
				end
			end
		end)
		ended = UserInputService.InputEnded:Connect(function(new)
			if (new == input or (not touch and new.UserInputType == Enum.UserInputType.MouseButton1)) and stop then
				local draft = live
				stop()
				if draft then
					keep(draft)
				end
				draw(true)
			end
		end)
	end

	local function build() -- again when the device changes
		for _, ghost in ghosts do
			ghost.base:Destroy()
		end
		for _, button in buttons do
			button.base:Destroy()
		end
		table.clear(ghosts)
		table.clear(buttons)
		table.clear(all)
		for _, part in Layout.List do
			if not Layout.there(part.id, env) then
				continue
			end
			local id = part.id
			table.insert(all, id)
			local l, t, r, b = Layout.reach(id, env)
			if part.still then -- the line under the goal
				local k = Layout.ticket(env.phone)
				l, t, r, b = -168 * k, 22 * k + 20, 168 * k, 22 * k + 37
			end
			local base = make("Frame", { Name = id, Size = UDim2.fromOffset(r - l, b - t), BackgroundTransparency = 1, ZIndex = if part.still then 3 else 2 }, field)
			local group = make("CanvasGroup", { Name = "Look", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, base)
			local inside = make("Frame", { Name = "Anchor", Position = UDim2.fromOffset(-l, -t), BackgroundTransparency = 1 }, group)
			if DRAW[id] then
				DRAW[id](inside, env)
			else
				local line = Kit.text(group, "Advice from head office", 0, 0, r - l, b - t, 13, Color3.fromHex("3A3F66"), CENTER, Kit.PLAIN)
				line.ZIndex = 4
			end
			local hit = make("TextButton", { Name = "Hit", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Selectable = false, ZIndex = 8 }, base)
			hit:SetAttribute("Sfx", "")
			make("UICorner", { CornerRadius = UDim.new(0, if part.still then 5 else 10) }, hit)
			local line = make("UIStroke", { Color = CUT.White, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, hit)
			hit.InputBegan:Connect(function(input)
				grip(id, input)
			end)
			ghosts[id] = { base = base, scale = make("UIScale", {}, base), group = group, hit = hit, line = line }
		end
		for _, entry in if env.touch then Thumbs.List else {} do
			local name = entry[1]
			table.insert(all, name)
			local button = Hardware.round(field, name, entry[2], Thumbs.SIZE, function() end)
			button.base.ZIndex = 2
			button.scale = make("UIScale", {}, button.base)
			buttons[name] = button
			button.face.InputBegan:Connect(function(input: InputObject)
				grip(name, input)
			end)
		end
		jump.Visible = env.touch
		if not table.find(all, chosen) then
			chosen = all[1]
		end
	end

	-- The paper lies where it covers the least, and never on what is being changed if that can be helped.
	local function settle(draft: Draft)
		local size = Vector2.new(WIDE, HIGH) * Ui.hud(gui)
		local best, least = nil :: Vector2?, math.huge
		for _, y in { 0.5, 0.36, 0.64, 0.2, 0.8 } do
			for _, x in { 0.5, 0.3, 0.7 } do
				local at = Vector2.new(math.clamp(env.w * x - size.X / 2, 4, math.max(4, env.w - size.X - 4)), math.clamp(env.h * y - size.Y / 2, 4, math.max(4, env.h - size.Y - 4)))
				local cost = math.abs(x - 0.5) + math.abs(y - 0.5) -- the middle, when nothing speaks against it
				for _, item in items(draft) do
					if item.name ~= "MIDDLE" and item.name ~= "COMPASS" then
						local r = item.r or 0
						local w, h = item.w or r * 2, item.h or r * 2
						local over = math.max(0, math.min(at.X + size.X, item.x - r + w) - math.max(at.X, item.x - r)) * math.max(0, math.min(at.Y + size.Y, item.y - r + h) - math.max(at.Y, item.y - r))
						cost += over * (if item.name == title(chosen) then 20 else 1)
					end
				end
				if cost < least then
					best, least = at, cost
				end
			end
		end
		if best then
			sheet.Position = UDim2.fromOffset(best.X + size.X / 2, best.Y + size.Y / 2)
		end
	end

	-- The paper: first what is chosen, below it everything at once -----------------------------------------------------------------------
	local presses: { [string]: Kit.Press } = {}
	local signs: { [string]: TextLabel } = {}
	local function press(name: string, words: string, x: number, y: number, w: number, color: Color3, ink: Color3, size: number, pad: string, act: () -> ())
		local item = Kit.press(sheet, words, x, y, w, 46, color, ink, size, act)
		item.key.Name, item.key.Selectable = name, false -- a controller has a button for each of them
		local sign = Kit.text(item.key, "", 0, 0, 0, 0, 12, ink, Enum.TextXAlignment.Right, Kit.PLAIN)
		sign.Name, sign.AnchorPoint, sign.Position, sign.Size = "Pad", Vector2.new(1, 1), UDim2.new(1, -5, 1, -2), UDim2.fromOffset(40, 14)
		presses[name], signs[pad] = item, sign
	end
	local label = Kit.text(sheet, "", 66, 36, 128, 46, 18, CUT.Ink, CENTER, Kit.COMIC)
	label.Name, label.TextWrapped = "Chosen", true

	local function off(name: string, plan: Layout.Plan): boolean
		return Layout.own(plan, name).off or (name == "Tips" and data.read("Hints") == false)
	end
	function draw(still: boolean?)
		local draft = live or saved()
		local bad = live ~= nil and wrong(draft) ~= nil
		for id, ghost in ghosts do
			local own, hidden = Layout.own(draft.plan, id), off(id, draft.plan)
			local at = Layout.spot(if id == "Tips" then "Clock" else id, draft.plan, env)
			if id == "Tips" then
				local k = Layout.ticket(env.phone)
				at.x, at.y = at.ax - 168 * k * at.scale, at.ay + (22 * k + 20) * at.scale
			end
			ghost.base.Position, ghost.scale.Scale = UDim2.fromOffset(at.x, at.y), at.scale
			ghost.group.GroupTransparency = if hidden then OFF else own.see / 100
			ghost.line.Color = if id ~= chosen then CUT.White elseif bad then CUT.Coral else CUT.Sun
			ghost.line.Thickness, ghost.line.Transparency = if id == chosen then 4 else 1.5, if id == chosen then 0 elseif id == "Tips" then 1 else 0.6
		end
		for name, button in buttons do
			local at, scale = Thumbs.where(gui, name, draft.spots[name])
			button.scale.Scale, button.base.Position = scale, UDim2.fromOffset(at.X, at.Y)
			button.tint(if name ~= chosen then Kit.IVORY elseif bad then CUT.Coral else CUT.Sun)
		end
		local x, y, half = Thumbs.jump(gui)
		jump.Position, jump.Size = UDim2.new(1, -x, 1, -y), UDim2.fromOffset(half * 2, half * 2)

		local part = Layout.Parts[chosen]
		local own, hidden = Layout.own(draft.plan, chosen), part ~= nil and off(chosen, draft.plan)
		local size = if part then own.size else round(draft.spots[chosen])
		local fixed = part ~= nil and part.still == true
		label.Text = if hidden then `{title(chosen)}\nHIDDEN` elseif fixed then title(chosen) else `{title(chosen)}\n{size}%`
		presses.Smaller.set(not fixed and size > (if part then Layout.Least else Settings.Least))
		presses.Larger.set(not fixed and size < (if part then Layout.Most else Settings.Most))
		presses.Fade.set(part ~= nil and not fixed, if own.see > 0 and part and not fixed then `SEE-THROUGH {own.see}%` else "SEE-THROUGH")
		presses.Hide.set(part ~= nil and part.hides == true, if hidden then "SHOW" else "HIDE")
		local pad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
		for code, sign in signs do
			sign.Visible = pad
			sign.Text = if pad then ARROWS[code] or Keys.word((Enum.KeyCode :: any)[code]) else ""
		end
		sheet.Visible = live == nil -- so that every place can be reached
		if still then
			settle(draft)
		end
	end

	function choose(name: string)
		chosen = name
		say(usual())
		draw(true)
	end
	-- Saves it, unless something would lie over something else.
	function keep(draft: Draft): boolean
		local why = wrong(draft)
		if why then
			say(why)
			return false
		end
		commit(draft)
		say(usual())
		return true
	end
	local function step(by: number)
		choose(all[(table.find(all, chosen) :: number - 1 + by) % #all + 1])
	end
	local function grow(by: number)
		local part = Layout.Parts[chosen]
		if live or (part and part.still) then
			return
		end
		local now = saved()
		if part then
			now.plan = Layout.with(now.plan, chosen, { size = math.clamp(Layout.own(now.plan, chosen).size + by, Layout.Least, Layout.Most) })
		else
			now.spots[chosen] = value(corner(chosen, now), math.clamp(round(now.spots[chosen]) + by, Settings.Least, Settings.Most))
		end
		keep(now)
		draw(true)
	end
	local function fade()
		local part = Layout.Parts[chosen]
		if live or not part or part.still then
			return
		end
		local now = saved()
		local see = Layout.own(now.plan, chosen).see + Layout.Fade
		now.plan = Layout.with(now.plan, chosen, { see = if see > Layout.Faint then 0 else see })
		keep(now)
		draw(true)
	end
	local function hide()
		local part = Layout.Parts[chosen]
		if live or not part or not part.hides then
			return
		end
		local now = saved()
		local hidden = off(chosen, now.plan)
		now.plan = Layout.with(now.plan, chosen, { off = not hidden })
		if keep(now) and hidden and chosen == "Tips" and data.read("Hints") == false then
			data.change("Hints", true) -- the same thing in the settings
		end
		draw(true)
	end
	local function ready(name: string, words: string)
		if live then
			return
		end
		local spots = {}
		for thumb in thumbs do
			spots[thumb] = if env.touch then "" else data.read("Spot" .. thumb)
		end
		if name == "Large" and env.touch then -- around the jump button, as large as there is room
			local plain = { plan = {}, spots = spots }
			for size = 125, 105, -5 do
				local try = {}
				for thumb in thumbs do
					try[thumb] = value((Thumbs.where(gui, thumb, "", nil, size / 100)), size)
				end
				if not Layout.clash(items({ plan = {}, spots = try }), items(plain)) then
					spots = try
					break
				end
			end
		end
		commit({ plan = Layout.ready(name, env, others(spots)), spots = spots })
		say(words)
		draw(true)
	end
	local function back()
		if live then
			return
		end
		commit(first.now)
		if data.read("Hints") ~= first.tips then
			data.change("Hints", first.tips)
		end
		say("Back to how it was when you came in.")
		draw(true)
	end
	local function small()
		ready("Small", "Everything a bit smaller, and no tips.")
	end
	local function standard()
		ready("Standard", "Back where the factory put them.")
	end
	local function large()
		ready("Large", "Everything as large as there is room.")
	end

	press("Before", "<", 14, 36, 48, CUT.Grey, CUT.Ink, 28, "ButtonL1", function()
		step(-1)
	end)
	press("Next", ">", 198, 36, 48, CUT.Grey, CUT.Ink, 28, "ButtonR1", function()
		step(1)
	end)
	press("Smaller", "-", 260, 36, 50, CUT.Sky, CUT.Ink, 42, "ButtonL2", function()
		grow(-10)
	end)
	press("Larger", "+", 316, 36, 50, CUT.Sky, CUT.Ink, 34, "ButtonR2", function()
		grow(10)
	end)
	press("Fade", "SEE-THROUGH", 374, 36, 90, CUT.Lilac, CUT.Ink, 12.5, "ButtonX", fade)
	press("Hide", "HIDE", 470, 36, 62, CUT.Lilac, CUT.Ink, 17, "ButtonY", hide)
	press("Standard", "STANDARD", 14, 90, 106, CUT.Sun, CUT.Ink, 17, "DPadLeft", standard)
	press("Small", "SMALL", 126, 90, 80, CUT.Sun, CUT.Ink, 17, "DPadDown", small)
	press("Large", "LARGE", 212, 90, 80, CUT.Sun, CUT.Ink, 17, "DPadRight", large)
	press("Reset", "AS BEFORE", 306, 90, 108, CUT.Grey, CUT.Ink, 17, "DPadUp", back)
	press("Done", "DONE", 424, 90, 108, CUT.Coral, CUT.White, 26, "ButtonB", data.close)

	-- A controller: every button of the paper has one of its own. The stick and the triggers are read as long as they are held.
	local function nothing() end
	Kit.keys(gui, field, {
		[Enum.KeyCode.ButtonL1] = function()
			step(-1)
		end,
		[Enum.KeyCode.ButtonR1] = function()
			step(1)
		end,
		[Enum.KeyCode.ButtonL2] = nothing, [Enum.KeyCode.ButtonR2] = nothing, [Enum.KeyCode.ButtonA] = nothing,
		[Enum.KeyCode.ButtonX] = fade, [Enum.KeyCode.ButtonY] = hide, [Enum.KeyCode.ButtonB] = data.close,
		[Enum.KeyCode.DPadLeft] = standard, [Enum.KeyCode.DPadDown] = small, [Enum.KeyCode.DPadRight] = large, [Enum.KeyCode.DPadUp] = back,
	}, 2200)
	local controls: any = nil -- nobody walks with the stick meanwhile
	local function walk(on: boolean)
		if on == (controls == nil) then
			return
		elseif on then
			controls:Enable()
			controls = nil
			return
		end
		pcall(function()
			local module = (me :: any).PlayerScripts.PlayerModule
			local found = (require :: any)(module):GetControls()
			found:Disable()
			controls = found
		end)
	end
	local carried: Vector2?, pressed = nil, 0
	local function read(passed: number)
		local stick, smaller, larger = Vector2.zero, 0, 0
		for _, state in UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1) do
			if state.KeyCode == Enum.KeyCode.Thumbstick1 then
				stick = Vector2.new(state.Position.X, -state.Position.Y)
			elseif state.KeyCode == Enum.KeyCode.ButtonL2 then
				smaller = state.Position.Z
			elseif state.KeyCode == Enum.KeyCode.ButtonR2 then
				larger = state.Position.Z
			end
		end
		local part = Layout.Parts[chosen]
		if stick.Magnitude > 0.2 and not stop and not (part and part.still) then
			local to = (carried or corner(chosen, saved())) + stick * PACE * env.base * passed
			carried = Vector2.new(math.clamp(to.X, -40, env.w), math.clamp(to.Y, -120, env.h))
			live = moved(chosen, carried :: Vector2)
			draw()
		elseif carried then -- let go
			local draft = live
			carried, live = nil, nil
			if draft then
				keep(draft)
			end
			draw(true)
		elseif math.max(smaller, larger) > 0.4 then
			if os.clock() - pressed > 0.14 then
				pressed = os.clock()
				grow(if larger > smaller then 5 else -5)
			end
		end
	end
	task.spawn(function()
		while open do
			local passed = task.wait()
			if not open then
				break
			end
			local pad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
			walk(not pad)
			if pad then
				read(math.min(passed, 0.1))
			end
		end
	end)
	table.insert(links, UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseWheel and input.Position.Z ~= 0 then
			grow(if input.Position.Z > 0 then 5 else -5)
		end
	end))

	local function renew()
		if stop then
			stop()
		end
		live, carried = nil, nil
		local before = env
		env = Thumbs.screen(gui)
		if env.touch ~= before.touch or env.phone ~= before.phone then
			build()
		end
		if first.setting ~= Thumbs.setting() then -- another device has a layout of its own
			first = { now = saved(), tips = first.tips, setting = Thumbs.setting() }
		end
		say(usual())
		draw(true)
	end
	for _, signal in { gui:GetPropertyChangedSignal("AbsoluteSize"), UserInputService:GetPropertyChangedSignal("PreferredInput"), GuiService:GetPropertyChangedSignal("TopbarInset") } do
		table.insert(links, signal:Connect(renew))
	end
	if me then
		me:SetAttribute("MovingThumbs", true)
	end
	build()
	choose(chosen)
	return function()
		open = false
		if stop then
			stop()
		end
		walk(true)
		for _, link in links do
			link:Disconnect()
		end
		local context = gui:FindFirstChild("ThumbFieldKeys")
		if context then
			context:Destroy()
		end
		field:Destroy()
		if me then
			me:SetAttribute("MovingThumbs", nil)
		end
	end
end

return ThumbView
