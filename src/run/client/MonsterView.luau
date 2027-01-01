--!strict
-- Same printed roster as Quick shift, assets/previews/Concept_Paper_A.jpg.
local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Replicated = game:GetService("ReplicatedStorage")
local Shift = require(Replicated:WaitForChild("Run"):WaitForChild("MonsterShift"))
local State = require(script.Parent.State)
local Kit = require(script.Parent.Kit)
local Ui = require(script.Parent.Ui)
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

local function name(id: number): string
	local p = Players:GetPlayerByUserId(id)
	return if p then p.DisplayName else "Seat " .. tostring(id)
end

function View.result(s: any): string
	local rows = {}
	for _, mate in State.list("Crew") or {} do
		table.insert(rows, mate.name .. " " .. tostring(s.scores[tostring(mate.id)] or 0))
	end
	return table.concat(rows, "   /   ")
end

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
	local gui = Kit.gui("MonsterShift", 8)
	local center = Enum.TextXAlignment.Center
	local desk = Kit.box(gui, 0, 0, 510, 310, Kit.CHARCOAL, 14)
	desk.AnchorPoint, desk.Position, desk.Visible = Vector2.one / 2, UDim2.fromScale(0.5, 0.5), false
	local scale = Ui.make("UIScale", {}, desk)
	local title = Kit.text(desk, "", 10, 5, 490, 42, 24, Kit.YELLOW, center)
	Kit.box(desk, 8, 44, 494, 16, Kit.INK, 6)
	Kit.box(desk, 15, 53, 486, 246, Kit.SLATE, 4)
	local paper = Kit.box(desk, 12, 50, 486, 246, Kit.IVORY, 5)
	local clip = Kit.box(paper, 182, -7, 122, 13, Kit.YELLOW, 5)
	Ui.make("UIStroke", { Color = Kit.INK, Thickness = 2 }, clip)
	local note = Kit.text(paper, "", 14, 12, 458, 220, 22, Kit.INK, center)
	note.TextWrapped = true
	local cards = {}
	for i = 1, 3 do
		cards[i] = Kit.button(paper, "", 13, 12 + (i-1)*76, 460, 70, Kit.YELLOW, Kit.INK, 20, function() State.ask("Vote", i) end)
	end
	Ui.freeMouse("MonsterPick", function() return desk.Visible end)
	Ui.focus(desk, function() return if note.Visible then nil else cards[1] end)
	local hud = Kit.box(gui, 0, 0, 440, 73, Kit.CHARCOAL, 12)
	hud.AnchorPoint, hud.Position, hud.Visible = Vector2.new(0.5,0), UDim2.new(0.5,0,0,5), false
	local size = Ui.make("UIScale", {}, hud)
	local clock = Kit.text(hud, "", 6, 3, 428, 34, 22, Kit.IVORY, center)
	local limit = Kit.text(hud, "", 6, 37, 428, 30, 18, Kit.YELLOW, center)
	local buttons = Kit.box(gui, 0, 0, 292, 78, Kit.CHARCOAL, 12)
	buttons.AnchorPoint, buttons.Position, buttons.Visible = Vector2.one, UDim2.new(1,-10,1,-14), false
	local buttonScale = Ui.make("UIScale", {}, buttons)
	local hit = Kit.button(buttons, "ATTACK", 6, 6, 130, 66, Kit.YELLOW, Kit.INK, 17, function() press("Attack") end)
	local special = Kit.button(buttons, "", 143, 6, 143, 66, Kit.MINT, Kit.INK, 17, function() press("Special") end)
	local check = 0
	RunService:BindToRenderStep("MonsterPilot", Enum.RenderPriority.Camera.Value + 4, function(dt)
		local s, phase = State.list("MonsterShift"), State.get("Phase")
		if not s and not driving and not desk.Visible then return end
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
		hud.Visible, buttons.Visible = driving, driving
		local screen = gui.AbsoluteSize
		scale.Scale = math.min(1.5, (screen.X-16)/510, (screen.Y-16)/310)
		size.Scale, buttonScale.Scale = math.min(1.2, screen.X/456), math.clamp(screen.X/640, 0.72, 1.2)
		note.Visible = not (phase == "Pick" and mine)
		desk.Visible = s ~= nil and (phase == "Pick" or phase == "Break")
		if not s then return end
		local seconds = math.max(0, math.ceil((State.get("EndsAt") or now) - now))
		if desk.Visible then
			title.Text = if phase == "Pick" then `ROUND {s.turn} / {s.count}    •    {if mine then "PICK YOUR MONSTER" else "MONSTER SHIFT"}    {seconds}s` else `ROUND {s.turn}    •    {if s.won then "CREW HOME" else "TIME UP"}`
			note.Text = if phase == "Pick" then name(s.owner) .. " is choosing.\n\nGet the duck home and leave.\nYou have a 20 second head start." else View.result(s) .. "\n\nNext round in " .. seconds
			for i, face in cards do
				face.Parent.Visible = not note.Visible
				local kind = s.cards[i]
				face.BackgroundColor3 = if i == s.pick then Kit.MINT else Kit.YELLOW
				face.Text = (if i == s.pick then "✓  " else "") .. kind:upper() .. "    /    " .. Shift.Moves[kind].move .. "   " .. Shift.Moves[kind].wait .. "s"
			end
		end
		if not driving then return end
		local map = workspace:FindFirstChild("ContractMap")
		local model = map and map:FindFirstChild(s.kind) :: Model?
		local body = model and model.PrimaryPart
		if not body or not s.kind then return end
		pilot(s, body, dt, now)
		if now >= check then conceal(body.Position) check = now + 0.1 end
		local waitFor = math.ceil(s.opened + Shift.HeadStart - now)
		clock.Text = string.format("%s    %d:%02d    %d PTS", s.kind:upper(), seconds // 60, seconds % 60, s.scores[tostring(me.UserId)])
		limit.Text = if waitFor > 0 then `Crew head start   {waitFor}s` elseif s.near then `BACK UP    {math.max(0,math.ceil(s.near + 5 - now))}s    /    Stay 30 studs away` else `Door   {s.door or "—"} studs    /    30 stud limit`
		local function label(word: string, ready: number, mouse: string, pad: string): string
			local hint = if Input.PreferredInput == Enum.PreferredInput.Gamepad then pad elseif Input.PreferredInput == Enum.PreferredInput.Touch then "" else mouse
			return word:upper() .. " " .. (if ready > now then tostring(math.ceil(ready-now)) .. "s" else hint)
		end
		hit.Text = label("Attack", s.attack, "LMB", "RT")
		special.Text = label(Shift.Moves[s.kind].move, s.special, "Q", "LT")
	end)
end

return View
