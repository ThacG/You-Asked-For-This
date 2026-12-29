--!strict
-- Draws room signs, consoles, the monitor and the two notices. Colour is always paired with a word or a shape.
local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Lobby = ReplicatedStorage:WaitForChild("Lobby")
local PartyText = require(Lobby:WaitForChild("PartyText"))
local RoomConfig = require(Lobby:WaitForChild("RoomConfig"))
local Ui = require(script.Parent.Parent:WaitForChild("Ui"))

local SignController = {}
local WORDS = { Open = "OPEN", Setup = "BEING BOOKED", Filling = "BOARDING", Sealing = "SEALING", Launching = "LAUNCH!" }
local ICONS = { Open = "+", Setup = "…", Filling = "▲", Sealing = "!", Launching = "★" }
local HINTS = { Open = "STEP ON\nTHE PAD", Setup = "FORM IN\nPROGRESS", Filling = "HOP ON\nBOARD", Sealing = "MIND\nTHE DOOR", Launching = "PLEASE\nHOLD ON" }
local HEAVY = Font.new("rbxasset://fonts/families/FredokaOne.json")
local PLAIN = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold)
local CREAM, DIM, YELLOW, INK = Color3.fromRGB(255, 246, 226), Color3.fromRGB(150, 176, 214), Color3.fromRGB(255, 202, 56), Color3.fromRGB(12, 22, 44)

type Props = { [string]: any }
local make = Ui.make

local function box(parent: Instance, x: number, y: number, w: number, h: number, color: Color3?, round: number?): Frame
	local item = make("Frame", { Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(w, h), BackgroundColor3 = color or INK, BackgroundTransparency = if color then 0 else 1 }, parent)
	if round then
		make("UICorner", { CornerRadius = UDim.new(round, 0) }, item)
	end
	return item
end

local function label(parent: Instance, text: string, x: number, y: number, w: number, h: number, color: Color3, props: Props?): TextLabel
	local item = make("TextLabel", { BackgroundTransparency = 1, Text = text, TextColor3 = color, TextScaled = true, FontFace = HEAVY, Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(w, h) }, parent)
	for key, value in props or {} do
		item[key] = value
	end
	return item
end

local function surface(part: BasePart, density: number, color: Color3): SurfaceGui
	local gui = make("SurfaceGui", { Face = Enum.NormalId.Back, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = density, LightInfluence = 0, Brightness = 1.15, MaxDistance = 260, ClipsDescendants = true }, part)
	box(gui, 0, 0, 1, 1, color)
	return gui
end

-- Faint moving scan band, so the screens feel switched on.
local function scan(gui: SurfaceGui, seconds: number)
	local band = box(gui, 0, -0.3, 1, 0.3, Color3.new(1, 1, 1))
	band.BackgroundTransparency = 0.94
	if not GuiService.ReducedMotionEnabled then
		TweenService:Create(band, TweenInfo.new(seconds, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Position = UDim2.fromScale(0, 1) }):Play()
	end
end

local function roomOf(item: Instance): number?
	for id in RoomConfig.Names do
		if CollectionService:HasTag(item, RoomConfig.tag(id)) then
			return id
		end
	end
	return nil
end

local function tintRoom(id: number, color: Color3)
	for _, item in CollectionService:GetTagged(RoomConfig.tag(id)) do
		local glow = item:FindFirstChild("Glow_state")
		if glow and glow:IsA("BasePart") then
			glow.Color = color
		end
	end
end

local function stateOf(id: number): Instance
	return ReplicatedStorage:WaitForChild("RoomState"):WaitForChild(RoomConfig.tag(id))
end

local function bindRoom(part: BasePart)
	local id = roomOf(part)
	if not id then
		return
	end
	local value = stateOf(id)
	local gui = surface(part, 36, INK)
	local bar = box(gui, 0, 0, 1, 0.25, YELLOW)
	local name = label(gui, RoomConfig.Names[id], 0.05, 0.035, 0.9, 0.18, INK)
	local count = label(gui, "0/4", 0.05, 0.27, 0.42, 0.34, CREAM, { TextXAlignment = Enum.TextXAlignment.Left })
	local host = label(gui, "", 0.05, 0.62, 0.9, 0.13, CREAM, { FontFace = PLAIN, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd })
	local pill = box(gui, 0.05, 0.77, 0.9, 0.18, YELLOW, 0.4)
	local word = label(pill, "OPEN", 0.05, 0.08, 0.9, 0.84, INK)
	local seats = {}
	for k = 0, RoomConfig.MaxPlayers - 1 do -- one small person per seat
		local seat = box(gui, 0.95 - (RoomConfig.MaxPlayers - k) * 0.12, 0.32, 0.1, 0.25)
		local head = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(0.42, 0.42), SizeConstraint = Enum.SizeConstraint.RelativeYY }, seat)
		make("UICorner", { CornerRadius = UDim.new(1, 0) }, head)
		local body = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromScale(0.78, 0.5) }, seat)
		make("UICorner", { CornerRadius = UDim.new(0.45, 0) }, body)
		table.insert(seats, { head, body })
	end
	scan(gui, 5 + id * 0.4)
	local function draw()
		local n, state = value:GetAttribute("Count") or 0, value:GetAttribute("State") or "Open"
		local color = (RoomConfig.StateColors :: any)[state]
		local max, hostName, ends = value:GetAttribute("Max") or RoomConfig.MaxPlayers, value:GetAttribute("HostName"), value:GetAttribute("EndsAt")
		count.Text, word.Text = `{n}/{max}`, `{(ICONS :: any)[state]}  {(WORDS :: any)[state]}`
		host.Text = if hostName then `{PartyText.Host}: {hostName}` else ""
		if state == "Filling" then
			local access = (PartyText.Access :: any)[value:GetAttribute("Access")].title
			word.Text = `{access}  •  {PartyText.clock(math.max(0, math.ceil((ends or 0) - workspace:GetServerTimeNow())))}`
		end
		bar.BackgroundColor3, pill.BackgroundColor3, name.TextColor3 = color, color, INK
		for k, seat in seats do
			for _, shape in seat do
				shape.Visible = k <= max
				shape.BackgroundColor3 = if k <= n then color else Color3.fromRGB(44, 62, 104)
			end
		end
		tintRoom(id, (RoomConfig.GlowColors :: any)[state])
	end
	task.spawn(function() -- the countdown
		while part.Parent do
			task.wait(0.25)
			if value:GetAttribute("State") == "Filling" then
				draw()
			end
		end
	end)
	value.AttributeChanged:Connect(draw)
	draw()
	-- Pieces that stream in later pick up the current colour too.
	CollectionService:GetInstanceAddedSignal(RoomConfig.tag(id)):Connect(function()
		task.defer(draw)
	end)
end

local function bindConsole(part: BasePart)
	local id = roomOf(part)
	if not id then
		return
	end
	local value = stateOf(id)
	local gui = surface(part, 50, INK)
	label(gui, RoomConfig.Names[id], 0.06, 0.07, 0.88, 0.2, CREAM)
	box(gui, 0.06, 0.31, 0.88, 0.025, DIM)
	local hint = label(gui, "", 0.06, 0.4, 0.88, 0.5, CREAM)
	local function draw()
		local state = value:GetAttribute("State") or "Open"
		hint.Text, hint.TextColor3 = (HINTS :: any)[state], (RoomConfig.StateColors :: any)[state]
	end
	value:GetAttributeChangedSignal("State"):Connect(draw)
	draw()
end

-- The monitor shows company pages until real scores exist. Nothing here pretends to be player data.
local function monitor(part: BasePart)
	local gui = surface(part, 16, Color3.fromRGB(16, 58, 168))
	local top = box(gui, 0, 0, 1, 0.13, Color3.fromRGB(10, 36, 112))
	local title = label(top, "", 0.04, 0.16, 0.7, 0.68, CREAM, { TextXAlignment = Enum.TextXAlignment.Left })
	local clock = label(top, "", 0.72, 0.2, 0.24, 0.6, YELLOW, { TextXAlignment = Enum.TextXAlignment.Right })
	local page = box(gui, 0.05, 0.17, 0.9, 0.7)
	local tick = box(gui, 0, 0.97, 0, 0.03, YELLOW)
	local foot = label(gui, "DOUBLEG DISPATCH DIVISION", 0.05, 0.89, 0.9, 0.055, Color3.fromRGB(150, 190, 255), { FontFace = PLAIN })
	scan(gui, 7)
	local function text(t: string, y: number, h: number, color: Color3?, props: Props?): TextLabel
		return label(page, t, 0, y, 1, h, color or CREAM, props)
	end
	local pages = {
		{ "TOP CREWS", function()
			for i = 1, 5 do
				local y = (i - 1) * 0.2
				label(page, tostring(i), 0, y + 0.02, 0.08, 0.14, YELLOW)
				box(page, 0.12, y + 0.05, 0.5, 0.08, Color3.fromRGB(44, 96, 214), 0.5)
				label(page, "nobody yet", 0.66, y + 0.03, 0.34, 0.12, Color3.fromRGB(170, 200, 255), { FontFace = PLAIN })
			end
		end },
		{ "SAFETY REPORT", function()
			text("0", 0, 0.62, YELLOW)
			text("DAYS SINCE THE LAST INCIDENT", 0.64, 0.14)
			text("(the counter is also broken)", 0.84, 0.1, Color3.fromRGB(170, 200, 255), { FontFace = PLAIN })
		end },
		{ "HOW TO WORK HERE", function()
			for i, line in { "1  Step on a green pad", "2  Get in the lunchbox", "3  Do the job", "4  Leave before the lunchbox does" } do
				text(line, (i - 1) * 0.24, 0.17, if i == 4 then YELLOW else CREAM, { TextXAlignment = Enum.TextXAlignment.Left })
			end
		end },
		{ "STAFF NOTICE", function()
			text("YOU HAVE NOT\nBEEN SHRUNK.", 0.02, 0.5)
			text("THE FURNITURE HAS\nBEEN PROMOTED.", 0.54, 0.4, YELLOW)
		end },
		{ "MOOD FORECAST", function()
			for i, v in { { "MON", 0.35 }, { "TUE", 0.5 }, { "WED", 0.42 }, { "THU", 0.66 }, { "FRI", 1 } } do
				local x = (i - 1) * 0.2 + 0.03
				box(page, x, 0.8 - (v[2] :: number) * 0.76, 0.14, (v[2] :: number) * 0.76, if i == 5 then YELLOW else Color3.fromRGB(92, 158, 255), 0.12)
				label(page, v[1] :: string, x, 0.84, 0.14, 0.13, CREAM)
			end
		end },
	}
	task.spawn(function()
		local i = 0
		while part.Parent do
			i = i % #pages + 1
			page:ClearAllChildren()
			title.Text = pages[i][1] :: string;
			(pages[i][2] :: () -> ())()
			tick.Size = UDim2.fromScale(0, 0.03)
			TweenService:Create(tick, TweenInfo.new(9, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(1, 0.03) }):Play()
			for _ = 1, 9 do
				clock.Text = os.date("%H:%M") :: string
				task.wait(1)
			end
		end
	end)
	foot.Name = "Footer"
end

local function notice(title: string, line: string, color: Color3): (BasePart) -> ()
	return function(part)
		local gui = surface(part, 36, INK)
		local bar = box(gui, 0, 0, 1, 0.32, color)
		label(bar, title, 0.05, 0.12, 0.9, 0.76, INK)
		label(gui, "OPENING SOON", 0.06, 0.38, 0.88, 0.3, CREAM)
		label(gui, line, 0.06, 0.74, 0.88, 0.16, DIM, { FontFace = PLAIN })
		scan(gui, 6)
	end
end

local function each(tag: string, fn: (BasePart) -> ())
	local function add(item: Instance)
		if item:IsA("BasePart") then
			task.spawn(fn, item)
		end
	end
	for _, item in CollectionService:GetTagged(tag) do
		add(item)
	end
	CollectionService:GetInstanceAddedSignal(tag):Connect(add)
end

function SignController.Start()
	each("RoomScreen", bindRoom)
	each("RoomConsole", bindConsole)
	each("CrewScreen", monitor)
	each("ShopScreen", notice("COMPANY SHOP", "please stop licking the window", Color3.fromRGB(255, 141, 185)))
	each("WorkScreen", notice("WORKSHOP", "the spanner is on its lunch break", YELLOW))
end

return SignController
