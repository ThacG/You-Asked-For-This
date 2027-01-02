--!strict
-- What some monsters do to people for more than a moment: the inside of a snake, a block of ice. And the wizard's ball, which follows
-- somebody around. The rules are in CurseService and Moves, this only shows them and passes on your kicks.
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Art = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Art"))
local Hardware = require(Client:WaitForChild("Hardware"))
local Poses = require(Client:WaitForChild("Poses"))
local Kit = require(Client:WaitForChild("Kit")) :: any
local Props = require(Client:WaitForChild("Props"))
local Sfx = require(Client:WaitForChild("Sfx"))
local State = require(Client:WaitForChild("State"))
local Steps = require(Client:WaitForChild("Steps")) :: any
local Sticker = require(script.Parent.Parent:WaitForChild("Sticker"))

local BeastController = {}

type Orb = { ball: Part, shell: Part, at: Vector3, track: any, hum: number }
type Eaten = { parts: { BasePart }, sparks: { ParticleEmitter }, model: Model, sign: BillboardGui? }
local wizards: { [Model]: Orb | boolean } = {}
local iced: { [Player]: { BasePart } } = {}
local eaten: { [Player]: Eaten } = {}

local MAGIC, ICE = Color3.fromHex("9A5CFF"), Color3.fromHex("9FDCFF")
local NEED = 7 -- the same as Kinds.Belly.wriggles
local EVERY = 0.27 -- the server listens to eight requests in two seconds
local kicked = 0

local function orbs(now: number, dt: number)
	for model, one in wizards do
		local aim = model:GetAttribute("Orb") :: Vector3?
		if aim and one == true and model.Parent then
			local ball, shell = Props.plain(Vector3.one * 2, MAGIC, Enum.PartType.Ball), Props.plain(Vector3.one * 3.4, Color3.fromHex("7FE6FF"), Enum.PartType.Ball)
			ball.Material, shell.Material, shell.Transparency = Enum.Material.Neon, Enum.Material.ForceField, 0.2
			Props.lamp(ball, MAGIC, 24, 4)
			local trail = Instance.new("ParticleEmitter")
			trail.Texture, trail.Rate, trail.Lifetime, trail.Speed = Art.of("FxSpark.png"), 26, NumberRange.new(0.4, 0.9), NumberRange.new(0.5, 2)
			trail.SpreadAngle, trail.Size, trail.LightEmission, trail.LightInfluence = Vector2.new(180, 180), NumberSequence.new(0.9, 0), 1, 0
			trail.Color, trail.Parent = ColorSequence.new(Color3.fromHex("C9A8FF"), Color3.fromHex("7FE6FF")), ball
			local new: Orb = { ball = ball, shell = shell, at = aim, track = Steps.new(CFrame.new(aim), os.clock()), hum = 0 }
			wizards[model], one = new, new
			Sfx.at(aim + Vector3.yAxis * 3, "WizardCast", 0.9, 120, nil, "Creatures")
		end
		if type(one) == "table" then
			if aim and model.Parent then
				one.at = one.at:Lerp(Steps.follow(one.track, CFrame.new(aim), os.clock()).Position, 1 - math.exp(-18 * dt))
				local at = one.at + Vector3.yAxis * (2.7 + math.sin(now * 6) * 0.2)
				local size = 1 + math.sin(now * 19) * 0.08
				one.ball.Size, one.ball.CFrame = Vector3.one * 2 * size, CFrame.new(at)
				one.shell.CFrame = CFrame.new(at) * CFrame.Angles(now * 3, now * 4, 0)
				if now > one.hum then
					one.hum = now + 0.9
					Sfx.at(at, "OrbHum", 0.55, 60, 1.05, "Creatures")
				end
			else
				local at = one.ball.Position
				Props.burst(at - Vector3.yAxis, MAGIC, 14, 4)
				Sfx.at(at, "OrbPop", 0.9, 110, nil, "Creatures")
				one.ball:Destroy()
				one.shell:Destroy()
				wizards[model] = true
			end
		end
		if not model.Parent then
			wizards[model] = nil
		end
	end
end

local function freeze(player: Player)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local mine = iced[player]
	if player:GetAttribute("Frozen") and root then
		if not mine then
			mine = {}
			for i = 1, 5 do -- one big block and four that stick out of it
				local part = Props.plain(if i == 1 then Vector3.new(4.6, 6.2, 4) else Vector3.new(2.2, 3.4 - i * 0.3, 2.2), ICE)
				part.Material, part.Transparency = Enum.Material.Ice, if i == 1 then 0.45 else 0.3
				table.insert(mine, part)
			end
			Props.lamp(mine[1], ICE, 12, 1)
			iced[player] = mine
			Sfx.at(root.Position, "IceFreeze", 1, 90, nil, "Creatures")
			Props.burst(root.Position - Vector3.yAxis * 2, ICE, 10, 3)
		end
		local left = (player:GetAttribute("Frozen") :: number) - workspace:GetServerTimeNow()
		local shake = if left < 0.8 then math.sin(os.clock() * 60) * 0.06 else 0 -- it is about to break
		for i, part in mine do
			local turn = i * 1.57
			part.CFrame = root.CFrame * (if i == 1 then CFrame.new(shake, 0, 0) else CFrame.new(math.sin(turn) * 1.9 + shake, -1.9 + i * 0.12, math.cos(turn) * 1.6) * CFrame.Angles(math.cos(turn) * 0.3, turn * 0.7, -math.sin(turn) * 0.3))
		end
	elseif mine then
		iced[player] = nil
		local at = mine[1].Position
		for _, part in mine do
			part:Destroy()
		end
		Sfx.at(at, "IceBreak", 1, 90, nil, "Creatures")
		Props.burst(at - Vector3.yAxis * 1.5, ICE, 16, 5)
	end
end

local function hint(): ScreenGui -- how to get out again
	local gui, label = Kit.gui("Wriggle", 3), Instance.new("TextLabel")
	local pad = Kit.box(gui, 0, 0, 230, 60, Kit.CHARCOAL)
	pad.BackgroundTransparency, pad.AnchorPoint, pad.Position = 1, Vector2.new(0.5, 1), UDim2.fromScale(0.5, 0.79)
	local pane = Hardware.pane(pad, 4, 4, 222, 52, 26)
	label.Name, label.Position, label.Size, label.BackgroundTransparency, label.TextColor3, label.ZIndex = "Words", UDim2.fromOffset(12, 0), UDim2.new(1, -24, 1, 0), 1, Kit.WHITE, 5
	label.FontFace, label.TextSize, label.Parent = Kit.COMIC, 26, pane
	Sticker.loud(label)
	Kit.fit(gui, pad)
	return gui
end

local function follow(what: Instance)
	local camera = workspace.CurrentCamera
	camera.CameraSubject = what :: any
end

local function swallow(player: Player)
	local name, mine = player:GetAttribute("Swallowed") :: string?, eaten[player]
	local character = player.Character
	local me = player == Players.LocalPlayer
	if name and not mine and character then
		local map = workspace:FindFirstChild("ContractMap")
		local snake = map and map:FindFirstChild(name)
		if not snake or not snake:IsA("Model") then
			return
		end
		mine = { parts = {}, sparks = {}, model = snake, sign = if me then hint() else nil }
		eaten[player] = mine
		for _, part in character:GetDescendants() do
			if part:IsA("BasePart") then
				table.insert(mine.parts, part)
			elseif part:IsA("ParticleEmitter") and part.Enabled then -- some hats sparkle
				part.Enabled = false
				part:Clear()
				table.insert(mine.sparks, part)
			end
		end
		local body = snake:FindFirstChild("Body") :: BasePart?
		if body then
			Sfx.at(body.Position, "SnakeGulp", 1, 110, nil, "Creatures")
			if me then
				follow(body)
			end
		end
	end
	if not mine then
		return
	end
	if name then
		for _, part in mine.parts do
			part.LocalTransparencyModifier = 1
		end
		if mine.sign then
			local label = mine.sign:FindFirstChild("Words", true) :: TextLabel
			label.Text = `JUMP!  {player:GetAttribute("Wriggles") or 0} / {NEED}`
			label.TextSize = if os.clock() - kicked < 0.12 then 28 else 24
		end
	else
		eaten[player] = nil
		for _, part in mine.parts do
			part.LocalTransparencyModifier = 0
		end
		for _, spark in mine.sparks do
			spark.Enabled = true
		end
		if mine.sign then
			mine.sign:Destroy()
		end
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if root then
			Props.burst(root.Position - Vector3.yAxis * 2, Color3.fromHex("8BE07A"), 12, 4)
			Sfx.at(root.Position, "SlimeSplat", 0.9, 100, nil, "Creatures")
		end
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if me and humanoid then
			follow(humanoid)
		end
	end
end

-- Detention: a chalk circle on the floor, how long it still takes, and somebody who has to sit in it.
type Sent = { parts: { BasePart }, sign: BillboardGui, words: TextLabel }
local sat: { [Player]: Sent } = {}
local hushed = false -- this screen has its prompts off
local SIT: Poses.Pose = {
	Root = CFrame.new(0, -1.7, 0), Waist = CFrame.Angles(-0.12, 0, 0), Neck = CFrame.Angles(-0.2, 0, 0),
	LeftHip = CFrame.Angles(1.55, 0, -0.35), RightHip = CFrame.Angles(1.55, 0, 0.35), LeftKnee = CFrame.Angles(-0.25, 0, 0), RightKnee = CFrame.Angles(-0.25, 0, 0),
	LeftShoulder = CFrame.Angles(0.55, 0, -0.1), RightShoulder = CFrame.Angles(0.55, 0, 0.1), LeftElbow = CFrame.Angles(0.5, 0, 0), RightElbow = CFrame.Angles(0.5, 0, 0),
	LeftAnkle = CFrame.identity, RightAnkle = CFrame.identity,
}

local function let(player: Player)
	local mine = sat[player]
	if mine then
		sat[player] = nil
		for _, part in mine.parts do
			part:Destroy()
		end
		mine.sign:Destroy()
	end
	if player == Players.LocalPlayer and hushed then
		hushed, ProximityPromptService.Enabled = false, true
	end
end

local function chalk(player: Player)
	local at = player:GetAttribute("DetentionAt") :: Vector3?
	local over = player:GetAttribute("Detention") :: number?
	if not at or not over then
		let(player)
		return
	end
	local mine = sat[player]
	if not mine then
		local parts = {}
		for i = 1, 20 do -- the ring, in short strokes
			local turn = i * math.pi / 10
			local part = Props.plain(Vector3.new(1.1, 0.08, 0.28), Color3.fromHex("F4F1E8"))
			part.CFrame = CFrame.new(at + Vector3.new(math.sin(turn) * 3.6, 0.06, math.cos(turn) * 3.6)) * CFrame.Angles(0, turn, 0)
			table.insert(parts, part)
		end
		local hold = Props.plain(Vector3.one * 0.2, Color3.new())
		hold.Transparency, hold.CFrame = 1, CFrame.new(at + Vector3.yAxis * 6)
		table.insert(parts, hold)
		local sign = Instance.new("BillboardGui")
		sign.Size, sign.AlwaysOnTop, sign.MaxDistance, sign.LightInfluence = UDim2.fromOffset(150, 30), true, 220, 0
		local words = Instance.new("TextLabel")
		words.Size, words.BackgroundColor3, words.TextColor3, words.FontFace, words.TextSize = UDim2.fromScale(1, 1), Kit.CHARCOAL, Color3.fromHex("FFC933"), Kit.BOLD, 18
		Sticker.plain(words, Sticker.SUN)
		words.Parent, sign.Parent = sign, hold
		local new: Sent = { parts = parts, sign = sign, words = words }
		sat[player], mine = new, new
	end
	(mine :: Sent).words.Text = `DETENTION {math.max(0, math.ceil(over - workspace:GetServerTimeNow()))}`
	if player == Players.LocalPlayer and not hushed and ProximityPromptService.Enabled then
		hushed, ProximityPromptService.Enabled = true, false -- no climbing onto things from in here
	end
end

-- In the paw of a tiger, see CurseService. The server puts them there ten times a second. Every screen does it in every frame, or whoever
-- looks out of those eyes sees everything jerk.
local function dangle()
	for _, player in Players:GetPlayers() do
		local name = player:GetAttribute("Pawed")
		local map = if name then workspace:FindFirstChild("ContractMap") else nil
		local root = if map and player.Character then player.Character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
		if not map or not root or not root.Anchored or player:GetAttribute("LunchBy") then
			continue
		end
		local best: BasePart?, near = nil, 20
		for _, model in map:GetChildren() do -- two of them may have the same name
			local body = if model.Name == name and model:GetAttribute("Creature") then model:FindFirstChild("Body") :: BasePart? else nil
			local away = if body then (body.Position - root.Position).Magnitude else math.huge
			if away < near then
				best, near = body, away
			end
		end
		if best then
			root.CFrame = best.CFrame * CFrame.new(0, 1, -3.5)
		end
	end
end

function BeastController.Start()
	local function look(item: Instance)
		if item:IsA("Model") and item:GetAttribute("Creature") == "Wizard" then
			wizards[item] = true
		end
	end
	local function map(folder: Instance)
		if folder.Name == "ContractMap" then
			for _, item in folder:GetChildren() do
				look(item)
			end
			folder.ChildAdded:Connect(look)
		end
	end
	workspace.ChildAdded:Connect(map)
	for _, item in workspace:GetChildren() do
		map(item)
	end
	-- Every jump is a kick. It works with a key, a button on the screen and a controller.
	UserInputService.JumpRequest:Connect(function()
		if Players.LocalPlayer:GetAttribute("Swallowed") and os.clock() - kicked > EVERY then
			kicked = os.clock()
			State.ask("Wriggle")
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		for _, part in iced[player] or {} do
			part:Destroy()
		end
		iced[player], eaten[player] = nil, nil
		let(player)
	end)
	RunService.Stepped:Connect(function()
		for player in sat do
			if player.Character then
				Poses.apply(player.Character, SIT, 1)
			end
		end
	end)
	RunService:BindToRenderStep("InPaws", Enum.RenderPriority.Camera.Value - 5, dangle) -- after the tiger has moved, see GlideController, and before the camera
	RunService.PreRender:Connect(function(dt)
		local now = workspace:GetServerTimeNow()
		orbs(now, dt)
		for _, player in Players:GetPlayers() do
			freeze(player)
			swallow(player)
			chalk(player)
		end
	end)
end

return BeastController
