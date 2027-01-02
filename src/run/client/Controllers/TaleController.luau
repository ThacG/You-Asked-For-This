--!strict
-- The podium, the flags, the cross in the ground and the open map in front of your face. What they do is decided in TaleService.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Client = script.Parent.Parent
local Fx = require(Client:WaitForChild("Fx"))
local Kit = require(Client:WaitForChild("Kit")) :: any
local Props = require(Client:WaitForChild("Props"))
local RunConfig = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunConfig"))
local Sfx = require(Client:WaitForChild("Sfx"))
local State = require(Client:WaitForChild("State"))
local Ui = require(Client:WaitForChild("Ui"))
local Sticker = require(script.Parent.Parent:WaitForChild("Sticker"))

local TaleController = {}

local INK, PAPER, YELLOW, MINT, RED = Color3.fromHex("202A3A"), Color3.fromHex("E9D5A4"), Color3.fromHex("FFC93A"), Color3.fromHex("4FD6A0"), Color3.fromHex("E03A30")
local FONT = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold)
local flags: { [BasePart]: { cloth: BasePart, words: TextLabel, sign: BillboardGui } } = {}

local function piece(on: Instance, size: Vector3, at: CFrame, color: Color3, shape: Enum.PartType?): Part
	local part = Instance.new("Part")
	part.Name, part.Size, part.CFrame, part.Color, part.Material = "TaleArt", size, at, color, Enum.Material.SmoothPlastic
	part.Shape = shape or Enum.PartType.Block
	part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
	part.Parent = on
	return part
end

local function sign(on: BasePart, high: number): (BillboardGui, TextLabel)
	local board, words, round = Instance.new("BillboardGui"), Instance.new("TextLabel"), Instance.new("UICorner")
	board.Size, board.StudsOffsetWorldSpace, board.LightInfluence, board.MaxDistance, board.Adornee = UDim2.fromScale(7, 2), Vector3.yAxis * high, 0, RunConfig.LabelReach.Speech, on
	words.Size, words.TextScaled, words.FontFace, words.BackgroundColor3, words.TextColor3 = UDim2.fromScale(1, 1), true, FONT, PAPER, INK
	round.CornerRadius, round.Parent = UDim.new(0.25, 0), words
	words.Parent, board.Parent = board, on
	Sticker.bubble(words)
	return board, words
end

-- Everything is a child of the server's part, so it goes when that goes.
local looks: { [string]: (BasePart) -> () } = {}

function looks.Podium(mark)
	local at = CFrame.new(mark.Position)
	if Props.stand(mark, "WinnerPodium", at) then
		Props.stand(mark, "RaceBell", at * CFrame.new(2.2, 1.2, 0)) -- on the third place
		return
	end
	for i, step in { { 0, 1.1 }, { -2.2, 0.75 }, { 2.2, 0.5 } } do -- three folders, and the middle one is the highest
		piece(mark, Vector3.new(2.2, step[2], 2.4), at * CFrame.new(step[1], step[2] / 2, 0), ({ YELLOW, Color3.fromHex("B9C2CC"), Color3.fromHex("C68A4E") })[i])
	end
	piece(mark, Vector3.new(0.35, 0.9, 0.9), at * CFrame.new(2.2, 0.75, 0) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromHex("D5DCE2"), Enum.PartType.Cylinder)
	piece(mark, Vector3.new(0.3, 0.3, 0.3), at * CFrame.new(2.2, 1.05, 0), INK, Enum.PartType.Ball)
end

function looks.Flag(mark)
	local at = CFrame.new(mark.Position)
	local made = if Props.stand(mark, "RaceFlagPole", at) then Props.stand(mark, "RaceFlagCloth", at) else nil
	if not made then
		piece(mark, Vector3.new(0.5, 2.4, 2.4), at * CFrame.new(0, 0.25, 0) * CFrame.Angles(0, 0, math.pi / 2), INK, Enum.PartType.Cylinder)
		piece(mark, Vector3.new(0.3, 7, 0.3), at * CFrame.new(0, 3.5, 0), Color3.fromHex("F1ECE0"))
	end
	local cloth = if made then made[1] else piece(mark, Vector3.new(2.8, 1.8, 0.15), at * CFrame.new(1.5, 6, 0), YELLOW)
	local glow = Instance.new("Highlight") -- a cloth with a picture on it cannot change its colour
	glow.Adornee, glow.DepthMode, glow.OutlineTransparency, glow.FillTransparency, glow.Enabled, glow.Parent = cloth, Enum.HighlightDepthMode.Occluded, 1, 0.35, false, mark
	local board, words = sign(mark, 9)
	flags[mark] = { cloth = cloth, words = words, sign = board }
	local number = mark:GetAttribute("Number")
	local function update()
		local state = mark:GetAttribute("State")
		cloth.Color = if state == "Done" then MINT else YELLOW
		if made then
			glow.Enabled, glow.FillColor = state == "Lit" or state == "Done", if state == "Done" then MINT else Color3.fromHex("FFE58A")
		else
			cloth.Material = if state == "Lit" then Enum.Material.Neon else Enum.Material.SmoothPlastic
		end
		cloth.Transparency = if state == "Wait" then 0.35 else 0
		words.Text = if state == "Done" then `{number} DONE` else tostring(number)
		words.BackgroundColor3 = if state == "Lit" then YELLOW elseif state == "Done" then MINT else PAPER
		board.Size = if state == "Lit" then UDim2.fromScale(10, 3) else UDim2.fromScale(5, 1.6)
		board.MaxDistance = if state == "Lit" then 400 else RunConfig.LabelReach.Speech
		board.AlwaysOnTop = state == "Lit" -- so that nobody runs the wrong way
		if state == "Done" then
			Sfx.at(mark.Position + Vector3.yAxis * 5, "FlagSnap", 1, 120)
		elseif state == "Lit" then
			Sfx.at(mark.Position + Vector3.yAxis * 5, if number == 1 then "TeacherWhistle" else "LiftBell", 0.8, 160)
		end
	end
	mark:GetAttributeChangedSignal("State"):Connect(update)
	update()
end

function looks.Cross(mark) -- turned earth and nothing more: where it is, only the map says
	piece(mark, Vector3.new(0.12, 3, 3), CFrame.new(mark.Position + Vector3.yAxis * 0.04) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromHex("6B4A30"), Enum.PartType.Cylinder).Transparency = 0.35
end

function looks.Mound(mark) -- what is left where the chest was
	if not Props.stand(mark, "TreasureMound", CFrame.new(mark.Position)) then
		looks.Cross(mark)
	end
end

local function lie(mark: BasePart)
	local kind = mark:GetAttribute("Kind")
	if type(kind) == "string" and looks[kind] then
		looks[kind](mark)
	end
end

-- The map, after assets/previews/Concept_TreasureMap_A.png. The sheet is a picture, everything that moves or has to be read is drawn here.
-- Whoever reads it sees only a blur behind it, so a colleague has to lead.
local BROWN, WARM = Color3.fromHex("5B3416"), Color3.fromHex("2E2013")
local screen: ScreenGui?, paper: GuiObject?, sheet: Frame?, shape: UIAspectRatioConstraint?, cross: TextLabel?, note: TextLabel?, hour: TextLabel?
local blur: BlurEffect?
local dots: { [Player]: Frame } = {}

local function flat(folder: Instance, at: Vector3): (number, number)
	local turn = folder:GetAttribute("Turn") :: CFrame?
	local spot = (turn or CFrame.identity):PointToObjectSpace(at)
	return -spot.X, spot.Z
end

local function ink(parent: Instance, name: string, text: string, size: UDim2, color: Color3?): TextLabel
	return Ui.make("TextLabel", { Name = name, AnchorPoint = Vector2.new(0.5, 0.5), Size = size, BackgroundTransparency = 1, Text = text, TextScaled = true, FontFace = Kit.HAND, TextColor3 = color or BROWN, ZIndex = 7 }, parent)
end

-- Between the clock and the plate with FOLD and DROP. On a phone there is no room for that, so there the sheet lies over the clock and
-- carries the time itself.
local function fit()
	local gui, page, time = screen, paper, hour
	if not gui or not page or not time then
		return
	end
	local room = gui.AbsoluteSize
	local scale = math.max(0.4, math.min(room.X / 830, room.Y / 345, math.clamp(room.Y / 660, 1, 1.5) * Ui.text())) -- as in Kit.fit
	local top, foot = 64 + 94 * scale, 100 * scale
	local short = room.Y - top - foot < 250
	if short then
		top = 10
	end
	local high = math.min(room.Y - top - foot, room.X * 0.8 / 1.75)
	page.Size = UDim2.fromOffset(high * 1.75, high)
	page.Position = UDim2.new(0.5, 0, 0, top + (room.Y - top - foot - high) / 2)
	time.Visible = short
	gui.DisplayOrder = if short then 7 else 4
end

local function build()
	local gui = Kit.gui("TreasureMap", 4) -- under the buttons, over the world
	gui.IgnoreGuiInset = true
	local cover = Kit.gui("TreasureMapCover", 2)
	cover.IgnoreGuiInset = true
	Ui.make("Frame", { Name = "Cover", Size = UDim2.fromScale(1, 1), BackgroundColor3 = WARM, BackgroundTransparency = 0.14 }, cover)
	gui:GetPropertyChangedSignal("Enabled"):Connect(function()
		Kit.show(cover, gui.Enabled)
	end)
	local page = Kit.art(gui, "Map", 0, 0, 100, 57, Color3.fromHex("FFF3DC"))
	page.AnchorPoint = Vector2.new(0.5, 0)
	if page.Image == "" then -- not uploaded yet
		page.BackgroundTransparency, page.BackgroundColor3 = 0, PAPER
	end
	local field = Ui.make("Frame", { Name = "Field", Position = UDim2.fromScale(0.2, 0.07), Size = UDim2.fromScale(0.62, 0.72), BackgroundTransparency = 1 }, page)
	local plan = Ui.make("Frame", { Name = "Plan", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, field)
	shape = Ui.make("UIAspectRatioConstraint", { AspectRatio = 1 }, plan)
	local mark = ink(page, "Cross", "X", UDim2.fromScale(0.09, 0.19), RED)
	mark.Parent, mark.SizeConstraint, mark.Size, mark.ZIndex = plan, Enum.SizeConstraint.RelativeYY, UDim2.fromScale(0.2, 0.2), 8
	local words = ink(page, "Note", "", UDim2.fromScale(0.62, 0.1))
	words.Position, words.Rotation = UDim2.fromScale(0.5, 0.87), -1
	local time = ink(page, "Time", "", UDim2.fromScale(0.14, 0.13), RED)
	time.Position = UDim2.fromScale(0.895, 0.47)
	screen, paper, sheet, cross, note, hour = gui, page, plan, mark, words, time
	local soft = Instance.new("BlurEffect")
	soft.Name, soft.Size, soft.Enabled, soft.Parent = "MapBlur", 40, false, Lighting
	blur = soft
	Ui.sized(gui, fit)
end

local function dot(plan: Frame, who: Player): Frame
	local me = who == Players.LocalPlayer
	local spot = Ui.make("Frame", { Name = who.Name, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromScale(0.085, 0.085), SizeConstraint = Enum.SizeConstraint.RelativeYY, BackgroundColor3 = if me then MINT else YELLOW, ZIndex = 9 }, plan)
	Ui.make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, spot)
	Ui.make("UIStroke", { Color = BROWN, Thickness = 2 }, spot)
	local way = ink(spot, "Way", "▲", UDim2.fromScale(0.7, 0.7), if me then Color3.new(1, 1, 1) else BROWN)
	way.Position, way.ZIndex, way.FontFace = UDim2.fromScale(0.5, 0.5), 10, FONT
	local name = ink(spot, "Who", if me then "YOU" else who.DisplayName, UDim2.fromScale(4.4, 1))
	name.Position, name.ZIndex = UDim2.fromScale(0.5, 1.5), 9
	Ui.make("UIStroke", { Color = PAPER, Thickness = 2 }, name)
	return spot
end

local drawn: Instance?
local left, wide, deep = -60, 120, 120 -- of the plan, in studs
local STRIP = 24 -- in front of the first room, where the capsule stands

local function spotOf(x: number, z: number): UDim2
	return UDim2.fromScale(math.clamp((x - left) / wide, 0, 1), math.clamp(1 - (z + STRIP) / deep, 0, 1))
end

-- The rooms, in ink, so that up and left mean something.
local function rooms(plan: Frame, folder: Instance)
	drawn = folder
	for _, old in plan:GetChildren() do
		if old.Name == "Room" then
			old:Destroy()
		end
	end
	local list = {}
	local right, far = 40, 80
	left = -40
	for x, z, w, d in tostring(folder:GetAttribute("Plan") or ""):gmatch("([^,;]+),([^,;]+),([^,;]+),([^,;]+)") do
		local room = { x = tonumber(x) or 0, z = tonumber(z) or 0, w = tonumber(w) or 0, d = tonumber(d) or 0 }
		table.insert(list, room)
		left, right, far = math.min(left, room.x - room.w / 2), math.max(right, room.x + room.w / 2), math.max(far, room.z + room.d / 2)
	end
	wide, deep = right - left, far + STRIP;
	(shape :: UIAspectRatioConstraint).AspectRatio = wide / deep
	for i, room in list do
		local box = Ui.make("Frame", { Name = "Room", AnchorPoint = Vector2.new(0.5, 0.5), Position = spotOf(room.x, room.z), Size = UDim2.new(room.w / wide, -5, room.d / deep, -5), BackgroundColor3 = BROWN, BackgroundTransparency = 0.93, Rotation = (i * 37 % 5 - 2) * 0.35, ZIndex = 3 }, plan)
		Ui.make("UICorner", { CornerRadius = UDim.new(0, 2) }, box)
		Ui.make("UIStroke", { Color = BROWN, Thickness = 2 }, box)
	end
	local home = Ui.make("Frame", { Name = "Room", AnchorPoint = Vector2.new(0.5, 0.5), Position = spotOf(0, -12), Size = UDim2.fromScale(0.2, 0.085), SizeConstraint = Enum.SizeConstraint.RelativeYY, BackgroundColor3 = MINT, BackgroundTransparency = 0.35, ZIndex = 4 }, plan)
	Ui.make("UICorner", { CornerRadius = UDim.new(0.35, 0) }, home)
	Ui.make("UIStroke", { Color = BROWN, Thickness = 2 }, home)
	ink(home, "Home", "HOME", UDim2.fromScale(0.9, 0.86)).Position = UDim2.fromScale(0.5, 0.5)
end

local function draw()
	local me = Players.LocalPlayer
	local folder = workspace:FindFirstChild("ContractMap")
	local open = me:GetAttribute("MapOpen") == true and folder ~= nil
	if open and not screen then
		build()
	end
	local gui, plan = screen, sheet
	if not gui or not plan then
		return
	end
	if (gui:GetAttribute("Off") ~= true) ~= open or drawn == nil and open then
		Sfx.play("MapUnfold", 0.5, if open then 1 else 1.25)
		fit()
	end
	Kit.show(gui, open);
	(blur :: BlurEffect).Enabled = gui.Enabled
	if not open or not folder then
		return
	end
	if drawn ~= folder then
		rooms(plan, folder)
	end
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local at = me:GetAttribute("Cross") :: Vector3?
	local mark, words = cross :: TextLabel, note :: TextLabel
	mark.Visible = at ~= nil
	words.Text = if at then "X MARKS THE SPOT. DIG THERE." else "STAND STILL TO SEE THE CROSS."
	local ends = State.get("EndsAt")
	local rest = if type(ends) == "number" then math.max(0, math.ceil(ends - workspace:GetServerTimeNow())) else 0;
	(hour :: TextLabel).Text = string.format("%d:%02d", rest // 60, rest % 60)
	if at then
		mark.Position = spotOf(flat(folder, at))
		local rise = if root then at.Y - root.Position.Y else 0
		if rise > 8 then
			words.Text = "THE CROSS IS ON A FLOOR ABOVE YOU."
		elseif rise < -12 then
			words.Text = "THE CROSS IS ON A FLOOR BELOW YOU."
		end
	end
	for _, who in Players:GetPlayers() do
		local body = who.Character and who.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local spot = dots[who]
		if body and not spot then
			spot = dot(plan, who)
			dots[who] = spot
		end
		if spot then
			spot.Visible = body ~= nil
		end
		if spot and body then
			spot.Position = spotOf(flat(folder, body.Position))
			local look = (folder:GetAttribute("Turn") :: CFrame? or CFrame.identity):VectorToObjectSpace(body.CFrame.LookVector);
			(spot:FindFirstChild("Way") :: TextLabel).Rotation = math.deg(math.atan2(-look.X, look.Z))
		end
	end
end

-- The winner's spotlight.
local function shine()
	local clock = workspace:GetServerTimeNow()
	for _, who in Players:GetPlayers() do
		local head = who.Character and who.Character:FindFirstChild("Head") :: BasePart?
		local old = head and head:FindFirstChild("WinnerLight")
		local on = ((who:GetAttribute("Winner") or 0) :: number) > clock
		if head and on and not old then
			local light = Instance.new("SpotLight")
			light.Name, light.Face, light.Range, light.Angle, light.Brightness, light.Color, light.Parent = "WinnerLight", Enum.NormalId.Top, 14, 70, 3, YELLOW, head
			local board = sign(head, 3)
			board.Name, board.Size = "WinnerSign", UDim2.fromScale(5, 1.3);
			(board:FindFirstChildOfClass("TextLabel") :: TextLabel).Text = "WINNER"
			Fx.Step(head.Position, 1)
			Sfx.at(head.Position, "WinnerFanfare", 0.8, 90)
		elseif head and old and not on then
			old:Destroy()
			local board = head:FindFirstChild("WinnerSign")
			if board then
				board:Destroy()
			end
		end
	end
end

function TaleController.Start()
	local function look(item: Instance)
		if item.Name == "Tale" and item:IsA("BasePart") then
			task.spawn(lie, item)
		end
	end
	local function map(folder: Instance)
		if folder.Name == "ContractMap" then
			for _, item in folder:GetChildren() do
				look(item)
			end
			folder.ChildAdded:Connect(look)
			folder.ChildRemoved:Connect(function(item)
				flags[item :: BasePart] = nil
			end)
		end
	end
	workspace.ChildAdded:Connect(map)
	workspace.ChildRemoved:Connect(function(folder)
		if folder.Name == "ContractMap" then
			table.clear(flags)
			drawn = nil
		end
	end)
	for _, item in workspace:GetChildren() do
		map(item)
	end
	Players.PlayerRemoving:Connect(function(who)
		if dots[who] then
			dots[who]:Destroy()
			dots[who] = nil
		end
	end)
	local since = 0
	RunService.Heartbeat:Connect(function(dt)
		since += dt
		if since < 0.1 then
			return
		end
		since = 0
		draw()
		shine()
		local clock = workspace:GetServerTimeNow()
		for mark, flag in flags do -- the seconds that are left, in numbers
			local ends = mark:GetAttribute("Until") :: number?
			if ends and mark:GetAttribute("State") == "Lit" then
				flag.words.Text = `{mark:GetAttribute("Number")} RUN {math.max(0, math.ceil(ends - clock))}`
			end
		end
	end)
end

return TaleController
