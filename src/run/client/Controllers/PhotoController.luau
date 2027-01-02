--!strict
-- The instant camera of the photo task: the viewfinder, the card that comes out of it, and the best picture on the wall of the capsule.
-- The card shows a real screenshot of what was in view. Those only exist on the computer that took them, so what others see, and what
-- anybody sees when the screenshot fails, is the same moment built again from what stood there: the model in its pose and what was around.
-- Whether a picture counts is decided by the server, see ObjectiveService. This file only draws.
local CaptureService = game:GetService("CaptureService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Run = ReplicatedStorage:WaitForChild("Run")
local CreatureArt = require(Run:WaitForChild("CreatureArt"))
local Hardware = require(Client:WaitForChild("Hardware"))
local Kit = require(Client:WaitForChild("Kit"))
local Photos = require(Run:WaitForChild("Photos"))
local RunText = require(Run:WaitForChild("RunText"))
local Sfx = require(Client:WaitForChild("Sfx"))
local State = require(Client:WaitForChild("State"))
local Ui = require(Client:WaitForChild("Ui"))

local PhotoController = {}

type Print = { at: number, image: string?, eye: CFrame, look: Vector3, field: number, label: ImageLabel?, holder: Frame?, n: number? }

local AROUND, FAR = 130, 60 -- how many parts of the place stand in a rebuilt picture, and from how far away
local WAIT = 1.2 -- seconds for a screenshot, then the picture is built instead
local SHOWN = 4 -- seconds a card stays
local me = Players.LocalPlayer
local gui: ScreenGui, finder: Frame, ring: Frame, line: UIStroke, hint: TextLabel, lens: TextLabel, card: Frame
local step = 1
local taken: Print? -- the last picture this player took
local hidden: { ScreenGui } = {}
local turn = 0

function PhotoController.Raised(): boolean
	return finder ~= nil and finder.Visible
end

-- Off, Far or Ready, and nothing when there is no model near enough to be drawn.
local function view(): string?
	local sheet, map, camera = State.list("Sheet"), workspace:FindFirstChild("ContractMap"), workspace.CurrentCamera
	for _, item in if sheet and map then map:GetChildren() else {} do
		if item.Name == sheet.spec.target and item:IsA("Model") and item:GetAttribute("Creature") and not item:GetAttribute("Fake") and item.PrimaryPart then
			local way = item.PrimaryPart.Position - camera.CFrame.Position
			local flat, look = way * Vector3.new(1, 0, 1), camera.CFrame.LookVector * Vector3.new(1, 0, 1)
			if flat.Magnitude < 0.1 or look.Magnitude < 0.01 then
				return "Off"
			end
			return Photos.view(flat.Magnitude, math.deg(math.acos(math.clamp(flat.Unit:Dot(look.Unit), -1, 1))), camera.FieldOfView)
		end
	end
	return nil
end

function PhotoController.Lower()
	finder.Visible = false
	me:SetAttribute("Zoom", nil) -- CameraController reads it
end

function PhotoController.Toggle()
	if finder.Visible then
		PhotoController.Lower()
	else
		step = 1
		finder.Visible = true
		me:SetAttribute("Zoom", Photos.Zoom[1])
	end
end

-- by: one step in or out. Without it goes around.
function PhotoController.Zoom(by: number?)
	if finder.Visible then
		step = if by then math.clamp(step + by, 1, #Photos.Zoom) else step % #Photos.Zoom + 1
		me:SetAttribute("Zoom", Photos.Zoom[step])
	end
end

-- Everything on the screen is gone for the blink in which the picture is taken.
local function blink(on: boolean)
	if on then
		for _, item in me.PlayerGui:GetChildren() do
			if item:IsA("ScreenGui") and item.Enabled and item.Name ~= "TouchGui" then -- without that one a thumb would lose the stick
				item.Enabled = false
				table.insert(hidden, item)
			end
		end
	else
		for _, item in hidden do
			item.Enabled = true
		end
		table.clear(hidden)
	end
end

local function capture(print_: Print)
	turn += 1
	local now = turn
	blink(true)
	local function done()
		if turn == now then
			turn += 1
			blink(false)
		end
	end
	task.delay(0.35, done) -- also when no picture ever comes
	task.spawn(function()
		RunService.PreRender:Wait()
		RunService.PreRender:Wait()
		local ok = pcall(function()
			CaptureService:CaptureScreenshot(function(id: string)
				print_.image = id
				if print_.label then
					print_.label.Image = id
				end
				done()
			end)
		end)
		if not ok then
			done()
		end
	end)
end

-- Presses the button of the camera. Gives what the lens takes in, for the server.
function PhotoController.Shutter(): number
	local camera = workspace.CurrentCamera
	local new: Print = { at = os.clock(), image = nil, eye = camera.CFrame, look = camera.CFrame.Position + camera.CFrame.LookVector * 12, field = camera.FieldOfView, label = nil, holder = nil, n = nil }
	taken = new
	capture(new)
	return new.field
end

local function bare(part: BasePart): BasePart
	local copy = part:Clone()
	for _, child in copy:GetChildren() do
		if not (child:IsA("SurfaceAppearance") or child:IsA("SpecialMesh") or child:IsA("Decal") or child:IsA("Texture")) then
			child:Destroy()
		end
	end
	copy.Anchored, copy.LocalTransparencyModifier = true, 0
	return copy
end

-- What stood there, copied out of the world in the moment the picture was taken.
local function rebuild(holder: Frame | SurfaceGui, eye: CFrame, at: Vector3, field: number, kind: string, scale: number): ViewportFrame
	local frame = Ui.make("ViewportFrame", { Name = "Scene", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromHex("A9C4CF"), Ambient = Color3.fromHex("B9B4A8"), LightColor = Color3.fromHex("FFF6E2"), LightDirection = Vector3.new(-0.4, -1, -0.6) }, holder)
	local camera = Instance.new("Camera")
	camera.CFrame, camera.FieldOfView, camera.Parent = eye, field, frame
	frame.CurrentCamera = camera
	local art, some = workspace:FindFirstChild("CreatureArt"), false
	for _, part in if art then art:GetChildren() else {} do
		if part:IsA("BasePart") and part.Name ~= "Feather" and part.LocalTransparencyModifier < 0.5 and (part.Position - at).Magnitude < 5 + 5 * scale then
			bare(part).Parent, some = frame, true
		end
	end
	if not some and CreatureArt.Kinds[kind] then -- too far away to be drawn here, so it stands there like in its passport
		local feet = CFrame.new(at - Vector3.yAxis * 1.5) * CFrame.Angles(0, select(2, eye:ToOrientation()), 0)
		local placed = CreatureArt.solve(kind, {})
		for _, joint in CreatureArt.Kinds[kind].order do
			for _, item in CreatureArt.pieces(kind, joint) do
				item.part.Size *= scale
				local spot = placed[joint] * item.at
				item.part.CFrame = feet * (spot.Rotation + spot.Position * scale)
				item.part.Anchored, item.part.Parent = true, frame
			end
		end
	end
	local map, near = workspace:FindFirstChild("ContractMap"), {}
	for _, part in if map then map:QueryDescendants("BasePart") else {} do
		local body = part :: BasePart
		local spot = eye:PointToObjectSpace(body.Position)
		local wide = body.Size.Magnitude / 2
		if body.Transparency < 0.9 and spot.Magnitude - wide < FAR and spot.Z - wide < 0 and math.max(math.abs(spot.X), math.abs(spot.Y)) - wide < -math.min(spot.Z, -2) * 1.4 then
			table.insert(near, { part = body, far = spot.Magnitude - wide })
		end
	end
	table.sort(near, function(a, b)
		return a.far < b.far
	end)
	for i = 1, math.min(#near, if UserInputService.PreferredInput == Enum.PreferredInput.Touch then AROUND // 2 else AROUND) do
		bare(near[i].part).Parent = frame
	end
	return frame
end

local function empty() -- the scale of the card stays
	local old = card:FindFirstChild("Paper")
	if old then
		old:Destroy()
	end
end

-- The card slides out with whatever was really on it, also when that is a wall.
local function develop(detail: any)
	local now = taken
	if not now or os.clock() - now.at > 2 or now.n then -- taken with E, without looking through the finder
		PhotoController.Shutter()
		now = taken
	end
	local new = now :: Print
	new.n = detail.n
	empty()
	local paper = Hardware.paper(card, 0, 0, 190, 196)
	local well = Kit.box(paper, 10, 10, 170, 120, Hardware.INK, 4)
	well.ZIndex = 4
	well.ClipsDescendants = true
	local label = Ui.make("ImageLabel", { Name = "Picture", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop, Image = new.image or "", ZIndex = 2 }, well)
	new.label, new.holder = label, well
	local words = RunText.Photos[detail.v] or RunText.Photos.Good
	local good = detail.v == "Good"
	Kit.text(paper, words[1], 10, 134, 170, 26, 21, if good then Color3.fromHex("17694A") else Color3.fromHex("A32018"), Enum.TextXAlignment.Center).ZIndex = 4
	local small = Kit.text(paper, words[2], 10, 158, 170, 32, 14, Kit.SLATE, Enum.TextXAlignment.Center, Kit.BOLD)
	small.TextWrapped, small.ZIndex = true, 4
	Sfx.play("PhotoPrint", 0.5)
	card.Visible = false
	Ui.show(card, UDim2.new(0, 14, 0.52, 0), true, Vector2.new(-60, 0))
	task.delay(WAIT, function()
		if not new.image and label.Parent then
			rebuild(well, new.eye, new.look, new.field, detail.kind, 1)
		end
	end)
	task.delay(SHOWN, function()
		if label.Parent then -- no newer card came
			card.Visible = false
			empty()
		end
	end)
end

-- The frame on the wall. The one who took the picture sees the real one.
local function hang(frame: BasePart)
	local eye, at, kind = frame:GetAttribute("Eye") :: any, frame:GetAttribute("At") :: any, frame:GetAttribute("Kind") :: any
	if typeof(eye) ~= "CFrame" or typeof(at) ~= "Vector3" or type(kind) ~= "string" then
		return
	end
	local name = `Photo{frame:GetAttribute("Shot")}`
	for _, old in me.PlayerGui:GetChildren() do
		if old:IsA("SurfaceGui") and old.Name:match("^Photo%d") then
			old:Destroy()
		end
	end
	local board = Ui.make("SurfaceGui", { Name = name, Adornee = frame, Face = Enum.NormalId.Front, PixelsPerStud = 90, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, LightInfluence = 0.2, MaxDistance = 70, ResetOnSpawn = false }, me.PlayerGui)
	local paper = Ui.make("Frame", { Position = UDim2.fromScale(0.04, 0.05), Size = UDim2.fromScale(0.92, 0.9), BackgroundColor3 = Kit.PAPER }, board)
	local well = Ui.make("Frame", { Position = UDim2.fromScale(0.04, 0.05), Size = UDim2.fromScale(0.92, 0.74), BackgroundColor3 = Hardware.INK, ClipsDescendants = true }, paper)
	Ui.make("TextLabel", {
		Position = UDim2.fromScale(0.04, 0.81), Size = UDim2.fromScale(0.92, 0.17), BackgroundTransparency = 1, TextScaled = true, FontFace = Kit.HAND, TextColor3 = Hardware.INK,
		Text = `{RunText.name(kind)}, by {frame:GetAttribute("Name") or "a colleague"}`,
	}, paper)
	rebuild(well, eye, at, (frame:GetAttribute("Field") or 70) :: number, kind, (frame:GetAttribute("Scale") or 1) :: number)
	if frame:GetAttribute("By") == me.UserId then
		task.spawn(function() -- the notice with its number may come later than this
			local stop = os.clock() + 2.5
			while os.clock() < stop and board.Parent do
				local mine = taken
				if mine and mine.image and mine.n == frame:GetAttribute("Snap") then
					well:ClearAllChildren()
					Ui.make("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop, Image = mine.image }, well)
					return
				end
				task.wait(0.1)
			end
		end)
	end
end

local function build()
	gui = Kit.gui("RunCamera", 4)
	finder = Ui.make("Frame", { Name = "Finder", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, gui)
	for i, at in { { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } } do -- the four corners of the picture
		local corner = Ui.make("Frame", { Name = `Corner{i}`, AnchorPoint = Vector2.new(at[1], at[2]), Position = UDim2.fromScale(0.14 + at[1] * 0.72, 0.16 + at[2] * 0.62), Size = UDim2.fromOffset(44, 44), BackgroundTransparency = 1 }, finder)
		for _, size in { UDim2.new(1, 0, 0, 4), UDim2.new(0, 4, 1, 0) } do
			local bar = Ui.make("Frame", { AnchorPoint = Vector2.new(at[1], at[2]), Position = UDim2.fromScale(at[1], at[2]), Size = size, BackgroundColor3 = Kit.IVORY }, corner)
			Ui.make("UIStroke", { Color = Hardware.INK, Thickness = 1 }, bar)
		end
	end
	ring = Ui.make("Frame", { Name = "Focus", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(92, 70), BackgroundTransparency = 1 }, finder)
	Ui.make("UICorner", { CornerRadius = UDim.new(0, 6) }, ring)
	line = Ui.make("UIStroke", { Color = Kit.YELLOW, Thickness = 3 }, ring)
	hint = Kit.text(finder, "", 0, 0, 260, 28, 20, Kit.IVORY, Enum.TextXAlignment.Center)
	hint.AnchorPoint, hint.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0.5, 44)
	Ui.make("UIStroke", { Color = Hardware.INK, Thickness = 2 }, hint)
	lens = Kit.text(finder, "", 0, 0, 80, 26, 18, Kit.IVORY, Enum.TextXAlignment.Right)
	lens.AnchorPoint, lens.Position = Vector2.new(1, 1), UDim2.new(0.86, -10, 0.78, -10)
	Ui.make("UIStroke", { Color = Hardware.INK, Thickness = 2 }, lens)
	card = Ui.make("Frame", { Name = "Card", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.52, 0), Size = UDim2.fromOffset(190, 196), Rotation = -4, BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, card)
end

local STATES = { Ready = "READY", Far = "GO CLOSER", Off = "NOT IN THE PICTURE" } :: { [string]: string }

function PhotoController.Start()
	build()
	State.Notice.OnClientEvent:Connect(function(reason: string, detail: any)
		if reason == "Snap" and type(detail) == "table" then
			develop(detail)
		end
	end)
	local function board(item: Instance)
		if item.Name == "PhotoFrame" and item:IsA("BasePart") then
			item:GetAttributeChangedSignal("Shot"):Connect(function()
				hang(item)
			end)
			if item:GetAttribute("Shot") then
				hang(item)
			end
		end
	end
	local function capsule(model: Instance)
		if model.Name == "Capsule" and model:IsA("Model") then
			model.ChildAdded:Connect(board)
			for _, item in model:GetChildren() do
				board(item)
			end
		end
	end
	workspace.ChildAdded:Connect(capsule)
	for _, item in workspace:GetChildren() do
		capsule(item)
	end
	while true do
		if finder.Visible then
			if me:GetAttribute("Holding") ~= "ToolCamera" or State.get("Phase") ~= "Contract" or me:GetAttribute("SettingsOpen") or me:GetAttribute("InCinematic") then
				PhotoController.Lower()
			else
				local now = view() or "Off"
				line.Color = if now == "Ready" then Kit.MINT else Kit.YELLOW
				line.Thickness = if now == "Ready" then 5 else 3
				hint.Text, lens.Text = STATES[now], `x{Photos.Zoom[step]}`
			end
		end
		task.wait(0.1)
	end
end

return PhotoController
