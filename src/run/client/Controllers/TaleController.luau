--!strict
-- The podium, the flags, the cross in the ground and the open map in front of your face. What they do is decided in TaleService.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Client = script.Parent.Parent
local Fx = require(Client:WaitForChild("Fx"))
local Kit = require(Client:WaitForChild("Kit")) :: any
local RunConfig = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunConfig"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Ui = require(Client:WaitForChild("Ui"))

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
	return board, words
end

-- Everything is a child of the server's part, so it goes when that goes.
local looks: { [string]: (BasePart) -> () } = {}

function looks.Podium(mark)
	local at = CFrame.new(mark.Position)
	for i, step in { { 0, 1.1 }, { -2.2, 0.75 }, { 2.2, 0.5 } } do -- three folders, and the middle one is the highest
		piece(mark, Vector3.new(2.2, step[2], 2.4), at * CFrame.new(step[1], step[2] / 2, 0), ({ YELLOW, Color3.fromHex("B9C2CC"), Color3.fromHex("C68A4E") })[i])
	end
	piece(mark, Vector3.new(0.35, 0.9, 0.9), at * CFrame.new(2.2, 0.75, 0) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromHex("D5DCE2"), Enum.PartType.Cylinder)
	piece(mark, Vector3.new(0.3, 0.3, 0.3), at * CFrame.new(2.2, 1.05, 0), INK, Enum.PartType.Ball)
end

function looks.Flag(mark)
	local at = CFrame.new(mark.Position)
	piece(mark, Vector3.new(0.5, 2.4, 2.4), at * CFrame.new(0, 0.25, 0) * CFrame.Angles(0, 0, math.pi / 2), INK, Enum.PartType.Cylinder)
	piece(mark, Vector3.new(0.3, 7, 0.3), at * CFrame.new(0, 3.5, 0), Color3.fromHex("F1ECE0"))
	local cloth = piece(mark, Vector3.new(2.8, 1.8, 0.15), at * CFrame.new(1.5, 6, 0), YELLOW)
	local board, words = sign(mark, 9)
	flags[mark] = { cloth = cloth, words = words, sign = board }
	local number = mark:GetAttribute("Number")
	local function update()
		local state = mark:GetAttribute("State")
		cloth.Color = if state == "Done" then MINT else YELLOW
		cloth.Material = if state == "Lit" then Enum.Material.Neon else Enum.Material.SmoothPlastic
		cloth.Transparency = if state == "Wait" then 0.35 else 0
		words.Text = if state == "Done" then `{number} DONE` else tostring(number)
		words.BackgroundColor3 = if state == "Lit" then YELLOW elseif state == "Done" then MINT else PAPER
		board.Size = if state == "Lit" then UDim2.fromScale(10, 3) else UDim2.fromScale(5, 1.6)
		board.MaxDistance = if state == "Lit" then 400 else RunConfig.LabelReach.Speech
		board.AlwaysOnTop = state == "Lit" -- so that nobody runs the wrong way
		if state == "Done" then
			Sfx.at(mark.Position + Vector3.yAxis * 5, "DoubleTag", 0.8, 120)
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

local function lie(mark: BasePart)
	local kind = mark:GetAttribute("Kind")
	if type(kind) == "string" and looks[kind] then
		looks[kind](mark)
	end
end

-- The map ------------------------------------------------------------------------------------------------------------------------------
local screen: ScreenGui?, sheet: Frame?, cross: TextLabel?, note: TextLabel?
local dots: { [Player]: Frame } = {}

local function flat(folder: Instance, at: Vector3): (number, number)
	local turn = folder:GetAttribute("Turn") :: CFrame?
	local spot = (turn or CFrame.identity):PointToObjectSpace(at)
	return -spot.X, spot.Z
end

local function build()
	local gui = Kit.gui("TreasureMap", 4) -- under the buttons, over the world
	gui.IgnoreGuiInset = true
	local cover = Ui.make("Frame", { Name = "Cover", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromHex("3A2C1E") }, gui)
	local paper = Ui.make("Frame", { Name = "Paper", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.46), Size = UDim2.fromScale(0.84, 0.84), BackgroundColor3 = PAPER, ClipsDescendants = true }, cover)
	Ui.make("UIAspectRatioConstraint", { AspectRatio = 1 }, paper)
	Ui.make("UICorner", { CornerRadius = UDim.new(0.03, 0) }, paper)
	Ui.make("UIStroke", { Color = INK, Thickness = 3 }, paper)
	local plan = Ui.make("Frame", { Name = "Plan", Position = UDim2.fromScale(0.05, 0.05), Size = UDim2.fromScale(0.9, 0.8), BackgroundTransparency = 1 }, paper)
	cross = Ui.make("TextLabel", { Name = "Cross", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromScale(0.11, 0.11), BackgroundTransparency = 1, Text = "X", TextScaled = true, FontFace = FONT, TextColor3 = RED, ZIndex = 8 }, plan)
	Ui.make("UIStroke", { Color = PAPER, Thickness = 2 }, cross)
	note = Ui.make("TextLabel", { Name = "Note", Position = UDim2.fromScale(0.05, 0.87), Size = UDim2.fromScale(0.9, 0.09), BackgroundTransparency = 1, TextScaled = true, FontFace = FONT, TextColor3 = INK, Text = "" }, paper)
	screen, sheet = gui, plan
end

local function dot(plan: Frame, who: Player): Frame
	local me = who == Players.LocalPlayer
	local spot = Ui.make("Frame", { Name = who.Name, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromScale(0.06, 0.06), SizeConstraint = Enum.SizeConstraint.RelativeXX, BackgroundColor3 = if me then MINT else YELLOW, ZIndex = 6 }, plan)
	Ui.make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, spot)
	Ui.make("UIStroke", { Color = INK, Thickness = 2 }, spot)
	Ui.make("TextLabel", { Name = "Way", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "▲", TextScaled = true, FontFace = FONT, TextColor3 = INK, ZIndex = 7 }, spot)
	Ui.make("TextLabel", { Name = "Who", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromScale(4, 0.9), BackgroundTransparency = 1, Text = if me then "YOU" else who.DisplayName, TextScaled = true, FontFace = FONT, TextColor3 = INK, ZIndex = 7 }, spot)
	return spot
end

local drawn: Instance?
local left, wide, far = -60, 120, 120 -- of the plan, in studs

-- The rooms, faintly, so that up and left mean something.
local function rooms(plan: Frame, folder: Instance)
	drawn = folder
	for _, old in plan:GetChildren() do
		if old.Name == "Room" then
			old:Destroy()
		end
	end
	local list = {}
	local right = 40
	left, far = -40, 80
	for x, z, w, d in tostring(folder:GetAttribute("Plan") or ""):gmatch("([^,;]+),([^,;]+),([^,;]+),([^,;]+)") do
		local room = { x = tonumber(x) or 0, z = tonumber(z) or 0, w = tonumber(w) or 0, d = tonumber(d) or 0 }
		table.insert(list, room)
		left, right, far = math.min(left, room.x - room.w / 2), math.max(right, room.x + room.w / 2), math.max(far, room.z + room.d / 2)
	end
	far += 20 -- the strip with the capsule
	wide = math.max(right - left, far)
	left = (left + right) / 2 - wide / 2
	for _, room in list do
		local box = Ui.make("Frame", { Name = "Room", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale((room.x - left) / wide, 1 - (room.z + 20) / wide), Size = UDim2.new(room.w / wide, -3, room.d / wide, -3), BackgroundColor3 = Color3.fromHex("CDB27A"), BackgroundTransparency = 0.45 }, plan)
		Ui.make("UIStroke", { Color = Color3.fromHex("8C6B3E"), Thickness = 1.5 }, box)
	end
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
	if gui.Enabled ~= open then
		gui.Enabled = open
		Sfx.play("ContractStamp", 0.4, if open then 1.5 else 1.2)
	end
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
	words.Text = if at then "X marks the spot. Dig there." else "Stand still to see the cross."
	if at then
		local x, z = flat(folder, at)
		mark.Position = UDim2.fromScale((x - left) / wide, 1 - (z + 20) / wide)
		local rise = if root then at.Y - root.Position.Y else 0
		if rise > 8 then
			words.Text = "The cross is on a floor above you."
		elseif rise < -12 then
			words.Text = "The cross is on a floor below you."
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
			local x, z = flat(folder, body.Position)
			spot.Position = UDim2.fromScale(math.clamp((x - left) / wide, 0, 1), math.clamp(1 - (z + 20) / wide, 0, 1))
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
			Sfx.at(head.Position, "Win", 0.7, 90)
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
