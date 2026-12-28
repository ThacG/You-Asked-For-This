--!strict
-- Draws room signs, consoles and the two large boards. Colour is always paired with a word.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RoomConfig = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("RoomConfig"))

local SignController = {}
local WORDS = { Open = "OPEN", Filling = "BOARDING", Sealing = "SEALING", Launching = "LAUNCH!" }
local HINTS = { Open = "STEP ON\nTHE DECK", Filling = "READY WHEN\nYOU ARE", Sealing = "MIND\nTHE DOOR", Launching = "PLEASE\nHOLD ON" }
local FONT = Font.new("rbxasset://fonts/families/FredokaOne.json")
local CREAM = Color3.fromRGB(255, 246, 226)

local function label(parent: Instance, text: string, x: number, y: number, w: number, h: number, color: Color3): TextLabel
	local item = Instance.new("TextLabel")
	item.BackgroundTransparency, item.Text, item.TextColor3, item.TextScaled, item.FontFace = 1, text, color, true, FONT
	item.Position, item.Size = UDim2.fromScale(x, y), UDim2.fromScale(w, h)
	item.Parent = parent
	return item
end

local function surface(part: BasePart, face: Enum.NormalId, density: number?): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Face, gui.SizingMode, gui.PixelsPerStud, gui.LightInfluence, gui.Brightness = face, Enum.SurfaceGuiSizingMode.PixelsPerStud, density or 40, 0, 1.3
	gui.MaxDistance = 260
	gui.Parent = part
	return gui
end

local function roomOf(item: Instance): number?
	for id in RoomConfig.Names do
		if CollectionService:HasTag(item, RoomConfig.tag(id)) then
			return id
		end
	end
	return nil
end

local function tintRims(id: number, color: Color3)
	for _, item in CollectionService:GetTagged(RoomConfig.tag(id)) do
		local rim = item:FindFirstChild("Rim", true)
		if rim and rim:IsA("BasePart") then
			rim.Color = color
		end
	end
end

local function bindRoom(part: BasePart)
	local id = roomOf(part)
	if not id then
		return
	end
	local value = ReplicatedStorage:WaitForChild("RoomState"):WaitForChild(RoomConfig.tag(id))
	local gui = surface(part, Enum.NormalId.Back)
	label(gui, RoomConfig.Names[id], 0.05, 0.05, 0.9, 0.2, CREAM)
	local count = label(gui, "0/6", 0.05, 0.27, 0.56, 0.44, CREAM)
	local word = label(gui, "OPEN", 0.05, 0.72, 0.56, 0.22, CREAM)
	local seats = {}
	for k = 0, RoomConfig.MaxPlayers - 1 do
		local seat = Instance.new("Frame")
		seat.BorderSizePixel = 0
		seat.Position, seat.Size = UDim2.fromScale(0.68 + (k % 2) * 0.13, 0.3 + (k // 2) * 0.22), UDim2.fromScale(0.09, 0.17)
		Instance.new("UICorner", seat).CornerRadius = UDim.new(0.35, 0)
		seat.Parent = gui
		table.insert(seats, seat)
	end
	local function draw()
		local n, state = value:GetAttribute("Count") or 0, value:GetAttribute("State") or "Open"
		local color = (RoomConfig.StateColors :: any)[state]
		count.Text, word.Text, word.TextColor3 = `{n}/{RoomConfig.MaxPlayers}`, WORDS[state], color
		for k, seat in seats do
			seat.BackgroundColor3 = if k <= n then color else Color3.fromRGB(58, 78, 132)
		end
		tintRims(id, (RoomConfig.RimColors :: any)[state])
	end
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
	local value = ReplicatedStorage:WaitForChild("RoomState"):WaitForChild(RoomConfig.tag(id))
	local gui = surface(part, Enum.NormalId.Back)
	label(gui, RoomConfig.Names[id], 0.06, 0.08, 0.88, 0.26, CREAM)
	local hint = label(gui, "", 0.06, 0.42, 0.88, 0.46, CREAM)
	local function draw()
		local state = value:GetAttribute("State") or "Open"
		hint.Text, hint.TextColor3 = HINTS[state], (RoomConfig.StateColors :: any)[state]
	end
	value:GetAttributeChangedSignal("State"):Connect(draw)
	draw()
end

local function company(part: BasePart)
	local gui = surface(part, Enum.NormalId.Back, 12) -- scaled text stops at 100 px, so a big board needs fewer
	label(gui, "YOU ASKED FOR THIS!", 0.03, 0.08, 0.94, 0.6, Color3.fromRGB(255, 202, 56))
	label(gui, "DISPATCH DIVISION. WE CHECKED MOST OF THE ROCKETS.", 0.1, 0.7, 0.8, 0.2, CREAM)
end

local function crews(part: BasePart)
	local gui = surface(part, Enum.NormalId.Back)
	label(gui, "TOP CREWS", 0.05, 0.05, 0.9, 0.2, Color3.fromRGB(255, 202, 56))
	label(gui, "NOBODY HAS COME BACK YET", 0.08, 0.36, 0.84, 0.24, CREAM)
	label(gui, "Records open soon-ish", 0.15, 0.68, 0.7, 0.14, Color3.fromRGB(150, 190, 255))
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
	each("CompanySign", company)
	each("CrewScreen", crews)
end

return SignController
