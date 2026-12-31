--!strict
-- Whoever is down watches the others until the doors shut, so that nobody has to stare at the floor (Thac, 1 January 2027). < NAME > at the
-- bottom of the screen: the arrows, A and D or the shoulder buttons go to the next one who is still up.
-- The arrow keys turn the camera, as everywhere in Roblox.
-- After assets/previews/Concept_Prompt_Slots_A.jpg, with the pieces of Hardware.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local CameraController = require(script.Parent:WaitForChild("CameraController"))
local Hardware = require(Client:WaitForChild("Hardware"))
local Kit = require(Client:WaitForChild("Kit"))
local Sfx = require(Client:WaitForChild("Sfx"))
local State = require(Client:WaitForChild("State"))
local Ui = require(Client:WaitForChild("Ui"))
local Watch = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Watch"))

local SpectateController = {}
local WIDE, HIGH = 440, 84
local AFTER = 1.4 -- seconds on the floor first, to see what happened
local ASK = 1 -- the server is asked again this often while somebody is too far away to exist here
local CLICK = "rbxasset://sounds/volume_slider.ogg" -- comes with Roblox

local me = Players.LocalPlayer
local gui: ScreenGui, bar: Frame, name: TextLabel, line: TextLabel, lamp: Hardware.Lamp
local arrows: { Hardware.Push } = {}
local context = Instance.new("InputContext")
local watched: number? -- the UserId, nil while nobody is watched
local shown: Model? -- whose body the camera follows right now
local downAt: number?
local askedAt = 0

local function living(character: Model?): Humanoid?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return if humanoid and humanoid.Health > 0 and (character :: Model):FindFirstChild("HumanoidRootPart") then humanoid else nil
end

local function body(id: number): Model?
	local player = Players:GetPlayerByUserId(id)
	if not player and RunService:IsStudio() then -- a stand-in, to try this alone
		return workspace:FindFirstChild(`Mate{id}`) :: Model?
	end
	return if player then player.Character else nil
end

local function release()
	context.Enabled, bar.Visible = false, false
	if watched then
		watched, GuiService.TouchControlsEnabled = nil, true
		State.ask("Watch")
	end
	if shown then
		shown, CameraController.Watched = nil, nil
		local humanoid = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
		local camera = workspace.CurrentCamera
		if humanoid then
			camera.CameraSubject = humanoid
		end
	end
	me:SetAttribute("Watching", nil)
end

local function pick(id: number)
	if watched ~= id then
		watched, askedAt = id, os.clock()
		GuiService.TouchControlsEnabled = false -- nobody walks now
		me:SetAttribute("Watching", id) -- only here, for the rest of the screen
		State.ask("Watch", id)
	end
end

local function step(by: number)
	local to = Watch.after(State.list("Crew") or {}, me.UserId, watched, by)
	if to and to ~= watched then
		Sfx.play(CLICK, 0.6, 1.2)
		pick(to)
	end
end

-- The camera behind them, looking where they look, or as far round as something stands in the way. From there on the mouse, the finger or
-- the stick turns it.
local AROUND = { 0, 35, -35, 70, -70, 110, -110, 150, -150, 180 }
local FAR = 10
local ray = RaycastParams.new()
ray.FilterType, ray.IgnoreWater, ray.RespectCanCollide = Enum.RaycastFilterType.Exclude, true, true
local function follow(character: Model, humanoid: Humanoid)
	shown, CameraController.Watched = character, character
	local camera, root = workspace.CurrentCamera, character:FindFirstChild("HumanoidRootPart") :: BasePart
	camera.CameraSubject = humanoid
	local at = root.Position + Vector3.yAxis * 2
	local _, yaw = root.CFrame:ToOrientation()
	ray.FilterDescendantsInstances = { character }
	local best, most = Vector3.zAxis, -1
	for _, turn in AROUND do
		local way = (CFrame.Angles(0, yaw + math.rad(turn), 0) * CFrame.Angles(-0.29, 0, 0)):VectorToWorldSpace(Vector3.zAxis)
		local hit = workspace:Spherecast(at, 0.4, way * FAR, ray)
		local free = if hit then hit.Distance else FAR
		if free > most + 0.5 then
			best, most = way, free
		end
		if not hit then
			break
		end
	end
	camera.CFrame = CFrame.lookAt(at + best * FAR, at)
end

local function draw()
	local crew = State.list("Crew") or {}
	local own = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
	local down = own ~= nil and own.Health <= 0 and State.get("Phase") == "Contract" and not me:GetAttribute("InCinematic")
	downAt = if down then downAt or os.clock() else nil
	local mate = if downAt and os.clock() - downAt >= AFTER then Watch.keep(crew, me.UserId, watched) else nil
	if not mate then
		release()
		return
	end
	pick(mate.id)
	local character = body(mate.id)
	local humanoid = living(character)
	if humanoid and character ~= shown then
		follow(character :: Model, humanoid)
	elseif not humanoid and os.clock() - askedAt > ASK then
		askedAt = os.clock()
		State.ask("Watch", mate.id)
	end
	bar.Visible, context.Enabled = true, not me:GetAttribute("SettingsOpen")
	name.Text = mate.name
	line.Text = if not humanoid then "LOOKING FOR THEM" elseif mate.aboard then "WATCHING · ABOARD" else "WATCHING · OUTSIDE"
	lamp.set(if mate.aboard then Kit.MINT else Kit.YELLOW, if mate.aboard then "Tick" else "Go")
	local many = Watch.count(crew, me.UserId) > 1
	local keys = UserInputService.PreferredInput
	for i, arrow in arrows do
		arrow.base.Visible = many
		local sign = arrow.face:FindFirstChild(if i == 1 then "Before" else "After") :: Frame
		sign.Position = UDim2.fromScale(0.5, if keys == Enum.PreferredInput.Touch then 0.5 else 0.38) -- no key below it
		arrow.label.Text = if keys == Enum.PreferredInput.KeyboardAndMouse then (if i == 1 then "A" else "D") elseif keys == Enum.PreferredInput.Gamepad then (if i == 1 then "LB" else "RB") else ""
	end
end

local function build()
	gui = Kit.gui("RunWatch", 6)
	bar = Ui.make("Frame", { Name = "Watch", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.fromOffset(WIDE, HIGH), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, bar)
	Hardware.steel(bar, 34, 8, WIDE - 68, HIGH - 16, 14)
	local paper = Hardware.paper(bar, 84, 14, WIDE - 168, HIGH - 28)
	paper.ZIndex = 2
	for _, x in { 8, WIDE - 176 } do
		Hardware.screw(paper, UDim2.fromOffset(x, 8), 7, x * 7, 5)
	end
	lamp = Hardware.lamp(paper, UDim2.new(0, 26, 0.5, 0), 28)
	name = Kit.text(paper, "", 48, 4, WIDE - 168 - 62, 30, 24, Hardware.INK)
	line = Kit.text(paper, "", 48, 33, WIDE - 168 - 62, 18, 15, Kit.SLATE, nil, Kit.BOLD)
	name.ZIndex, line.ZIndex = 4, 4
	name.TextScaled = true -- long names get smaller and are never cut off
	Ui.make("UITextSizeConstraint", { MaxTextSize = 24 }, name)
	for i, icon in { "Before", "After" } do
		local arrow = Hardware.round(bar, icon, icon, 72, function()
			step(if i == 1 then -1 else 1)
		end)
		arrow.base.Position, arrow.base.ZIndex = UDim2.fromOffset(if i == 1 then 38 else WIDE - 38, HIGH / 2), 3
		arrow.face:SetAttribute("Sfx", "") -- see step
		arrows[i] = arrow
	end
end

function SpectateController.Start()
	build()
	context.Name, context.Priority, context.Sink, context.Enabled = "Watch", 1500, true, false
	for by, keys in { [-1] = { Enum.KeyCode.A, Enum.KeyCode.ButtonL1, Enum.KeyCode.DPadLeft }, [1] = { Enum.KeyCode.D, Enum.KeyCode.ButtonR1, Enum.KeyCode.DPadRight } } do
		local action = Instance.new("InputAction")
		action.Name, action.Type = if by == 1 then "After" else "Before", Enum.InputActionType.Bool
		for _, key in keys do
			local binding = Instance.new("InputBinding")
			binding.KeyCode, binding.Parent = key, action
		end
		action.Pressed:Connect(function()
			step(by)
		end)
		action.Parent = context
	end
	context.Parent = gui
	State.on({ "Phase", "Crew" }, draw)
	while true do
		draw()
		task.wait(0.1)
	end
end

return SpectateController
