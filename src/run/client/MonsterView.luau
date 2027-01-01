--!strict
-- Being the monster: camera, movement, what you hear through walls and whom you cannot see. What is on the screen is in MonsterDesk.
local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Replicated = game:GetService("ReplicatedStorage")
local Shift = require(Replicated:WaitForChild("Run"):WaitForChild("MonsterShift"))
local State = require(script.Parent.State)
local Kit = require(script.Parent.Kit)
local MonsterDesk = require(script.Parent.MonsterDesk)
local Ui = require(script.Parent.Ui)
local Sfx = require(script.Parent.Sfx)
local me = Players.LocalPlayer
local View = {}
local remote: RemoteEvent
local driving = false
local predicted: CFrame?
local yaw, pitch, sent, swing = 0, 0.2, 0, 0
local left, right = Vector2.zero, Vector2.zero
local finger: InputObject?
local start = Vector2.zero
local pending: string?
local hidden: { [Instance]: any } = {}
local rings: { BillboardGui } = {}

local function ring(at: Vector3)
	if not driving then return end
	local gui = Instance.new("BillboardGui")
	gui.Size, gui.AlwaysOnTop = UDim2.fromOffset(14, 14), true
	local anchor = Instance.new("Attachment")
	anchor.Parent = workspace.Terrain
	anchor.WorldPosition = at
	gui.Adornee = anchor
	gui.Destroying:Once(function() anchor:Destroy() end)
	gui.Parent = me.PlayerGui
	local circle = Ui.make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, gui)
	Ui.make("UICorner", { CornerRadius = UDim.new(1, 0) }, circle)
	local edge = Ui.make("UIStroke", { Thickness = 3, Color = Kit.YELLOW }, circle)
	local tween = game:GetService("TweenService")
	tween:Create(gui, TweenInfo.new(0.9), { Size = UDim2.fromOffset(88, 88) }):Play()
	tween:Create(edge, TweenInfo.new(0.9), { Transparency = 1 }):Play()
	table.insert(rings, gui)
	if #rings > 12 then table.remove(rings, 1):Destroy() end
	task.delay(1, function()
		local i = table.find(rings, gui)
		if i then table.remove(rings, i) end
		gui:Destroy()
	end)
end

-- Character replication is public. This affects presentation only.
local function conceal(at: Vector3?)
	local keep = {}
	for _, player in if at then Players:GetPlayers() else {} do
		local model = player.Character
		local root = model and model:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not root or player == me or (root.Position - (at :: Vector3)).Magnitude <= 13 then continue end
		if player:GetAttribute("Gait") ~= "Sneak" and (root.AssemblyLinearVelocity * Vector3.new(1,0,1)).Magnitude > 0.8 then continue end
		for _, item in (model :: Model):GetDescendants() do
			local prop = if item:IsA("BasePart") or item:IsA("Decal") then "LocalTransparencyModifier"
				elseif item:IsA("BillboardGui") or item:IsA("Highlight") or item:IsA("Light") or item:IsA("ParticleEmitter") then "Enabled"
				elseif item:IsA("Humanoid") then "DisplayDistanceType" else nil
			if not prop then continue end
			keep[item] = true
			hidden[item] = hidden[item] or { prop, (item :: any)[prop] }
			;(item :: any)[prop] = if prop == "Enabled" then false elseif prop == "DisplayDistanceType" then Enum.HumanoidDisplayDistanceType.None else 1
		end
	end
	for item, old in hidden do
		if not keep[item] then
			if item.Parent then (item :: any)[old[1]] = old[2] end
			hidden[item] = nil
		end
	end
end

local function press(action: string)
	if not driving or me:GetAttribute("SettingsOpen") or Ui.wantsMouse("CapsulePointer") then return end
	local s = State.list("MonsterShift")
	local now = workspace:GetServerTimeNow()
	if not s or not s.opened or now < s.opened + Shift.HeadStart or now < (if action == "Attack" then s.attack else s.special) then return end
	pending = action
	if action == "Attack" then swing = now + 0.35 end
end

local function inputs()
	Input.InputBegan:Connect(function(key, used)
		if used or not driving then return end
		if key.UserInputType == Enum.UserInputType.MouseButton1 or key.KeyCode == Enum.KeyCode.ButtonR2 then press("Attack")
		elseif key.KeyCode == Enum.KeyCode.Q or key.KeyCode == Enum.KeyCode.ButtonL2 then press("Special")
		elseif key.UserInputType == Enum.UserInputType.Touch and key.Position.X < workspace.CurrentCamera.ViewportSize.X * 0.45 then
			finger, start = key, Vector2.new(key.Position.X, key.Position.Y)
		end
	end)
	Input.InputEnded:Connect(function(key)
		if key == finger then finger, left = nil, Vector2.zero end
	end)
	Input.InputChanged:Connect(function(key, used)
		if not driving then return end
		if key == finger then left = (Vector2.new(key.Position.X, key.Position.Y) - start) / 55
		elseif key.KeyCode == Enum.KeyCode.Thumbstick1 then left = Vector2.new(key.Position.X, -key.Position.Y)
		elseif key.KeyCode == Enum.KeyCode.Thumbstick2 then right = Vector2.new(key.Position.X, -key.Position.Y)
		elseif not used and (key.UserInputType == Enum.UserInputType.MouseMovement or key.UserInputType == Enum.UserInputType.Touch) then
			yaw -= key.Delta.X * 0.006
			pitch = math.clamp(pitch + key.Delta.Y * 0.005, -0.25, 1)
		end
	end)
end

local function key(code: Enum.KeyCode): number
	return if Input:IsKeyDown(code) then 1 else 0
end

local function pilot(s: any, body: BasePart, dt: number, now: number)
	local camera = workspace.CurrentCamera
	local free = Ui.wantsMouse("CapsulePointer") or me:GetAttribute("SettingsOpen")
	if Input.PreferredInput == Enum.PreferredInput.KeyboardAndMouse and not free then Input.MouseBehavior = Enum.MouseBehavior.LockCenter end
	camera.CameraType = Enum.CameraType.Scriptable
	yaw -= right.X * dt * 3
	pitch = math.clamp(pitch + right.Y * dt * 2, -0.25, 1)
	local stick = left + Vector2.new(key(Enum.KeyCode.D)-key(Enum.KeyCode.A), key(Enum.KeyCode.S)-key(Enum.KeyCode.W))
	if stick.Magnitude > 1 then stick = stick.Unit end
	if free or stick.Magnitude < 0.13 or now < s.opened + Shift.HeadStart then stick = Vector2.zero end
	local heading = CFrame.Angles(0, yaw, 0)
	local dir = heading:VectorToWorldSpace(Vector3.new(stick.X, 0, stick.Y))
	if now >= s.opened + Shift.HeadStart and now - sent >= (if pending then 0.035 else 1/15) then
		remote:FireServer(s.turn, -dir.X, dir.Z, pending or "Move")
		sent, pending = now, nil
	end
	if now < (s.active or 0) and (s.kind == "Dinosaur" or s.kind == "Zombie") then
		dir = body.CFrame.LookVector
	end
	local speed = Shift.speed(s, now)
	local prior = predicted or body.CFrame
	local params = RaycastParams.new()
	params.RespectCanCollide = true
	local delta = dir * speed * math.min(dt, 0.05)
	local at = prior.Position + delta
	if (at - body.Position).Magnitude > 8 or workspace:Raycast(body.Position, at - body.Position, params) then at = body.Position end
	at = at:Lerp(body.Position, 1 - math.exp(-9 * dt))
	predicted = CFrame.lookAlong(at, if dir.Magnitude > 0 then dir else body.CFrame.LookVector)
	local focus = at + Vector3.yAxis * (if s.kind == "Dinosaur" then 4 else 2)
	local offset = (heading * CFrame.Angles(-pitch, 0, 0)).ZVector * (if s.kind == "Dinosaur" then 18 else 12)
	local wall = workspace:Spherecast(focus, 0.5, offset, params)
	camera.CFrame = CFrame.lookAt(focus + offset.Unit * (if wall then math.max(0.1, wall.Distance - 0.25) else offset.Magnitude), focus)
	camera.Focus = CFrame.new(focus)
end

function View.pose(model: Model, goal: CFrame, mode: string): (CFrame, string, boolean)
	if not driving or not predicted or model:GetAttribute("Driver") ~= me.UserId then return goal, mode, false end
	if workspace:GetServerTimeNow() < swing then mode = if model.Name == "Dinosaur" then "Snap" else "Windup" end
	return predicted, mode, true
end

function View.start()
	remote = Replicated:WaitForChild("RunState"):WaitForChild("Hunt") :: RemoteEvent
	remote.OnClientEvent:Connect(ring)
	inputs()
	local desk = MonsterDesk.new(Kit.gui("MonsterShift", 8), press)
	Ui.freeMouse("MonsterPick", desk.open)
	local heard: string? = nil
	State.on({ "Phase", "MonsterShift" }, function() -- a new round: you are the monster, or everybody else swaps jobs
		local s = State.list("MonsterShift")
		local round = if s and State.get("Phase") == "Pick" then `{s.turn} {s.owner}` else nil
		if round and round ~= heard then
			Sfx.play(if s.owner == me.UserId then "MsPick" else "MsSwap", 0.7)
		end
		heard = round
	end)
	local down: { [number]: boolean } = {}
	State.on({ "Crew", "Phase" }, function() -- somebody is back on their feet, louder when it is you
		local playing = State.list("MonsterShift") ~= nil and State.get("Phase") == "Contract"
		for _, mate in State.list("Crew") or {} do
			if playing and mate.here and down[mate.id] and not mate.down then
				Sfx.play("MsSaved", if mate.id == me.UserId then 0.8 else 0.35)
			end
			down[mate.id] = playing and mate.here and mate.down == true
		end
	end)
	local check = 0
	RunService:BindToRenderStep("MonsterPilot", Enum.RenderPriority.Camera.Value + 4, function(dt)
		local s, phase = State.list("MonsterShift"), State.get("Phase")
		if not s and not driving and not desk.open() then return end
		local now = workspace:GetServerTimeNow()
		local mine = s and s.owner == me.UserId
		local active = mine and phase == "Contract" and s.opened ~= nil
		if active and not driving then yaw, pitch, sent, swing = 0, 0.2, 0, 0 end
		if driving and not active then
			workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
			Input.MouseBehavior = Enum.MouseBehavior.Default
			predicted, pending, finger, left, right = nil, nil, nil, Vector2.zero, Vector2.zero
			conceal(nil)
			for _, one in rings do one:Destroy() end
			table.clear(rings)
		end
		driving = active == true
		local ends = State.get("EndsAt")
		desk.draw(s, phase, mine == true, driving, now, if ends then math.max(0, math.ceil(ends - now)) else nil)
		desk.stick(if finger then start else nil, if finger then left else Vector2.zero)
		if not driving then return end
		local map = workspace:FindFirstChild("ContractMap")
		local model = map and map:FindFirstChild(s.kind) :: Model?
		local body = model and model.PrimaryPart
		if not body or not s.kind then return end
		pilot(s, body, dt, now)
		if now >= check then conceal(body.Position) check = now + 0.1 end
	end)
end

return View
