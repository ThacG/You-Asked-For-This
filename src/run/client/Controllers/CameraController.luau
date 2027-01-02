--!strict
-- A run is seen through your own eyes (Thac, 30 December 2026). You see your arms and what they hold, never your own head from inside.
-- Only somebody who is down or inside a snake looks from outside, because there is nothing to see from in there.
-- The mouse turns the head. While something on the screen wants an answer it is a pointer again, and the right button looks around.
-- Sitting down turns the view toward the screens on the back wall. From outside, aboard, the camera also stays inside the room.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local HandsController = require(script.Parent:WaitForChild("HandsController"))
local HudController = require(script.Parent:WaitForChild("HudController"))
local Kit = require(Client:WaitForChild("Kit"))
local RunConfig = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunConfig"))
local State = require(Client:WaitForChild("State"))
local Ui = require(Client:WaitForChild("Ui"))
local Settings = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Settings"))

local CameraController = {}
CameraController.Watched = nil :: Model? -- the teammate somebody who is down looks at, set by SpectateController
local VIEW = RunConfig.View

-- Is there something to press on the screen? The form only counts once everybody is here and until your own words are handed in, so
-- waiting for the others leaves the mouse alone (Thac, 31 December 2026).
local function answers(): boolean
	local phase = State.get("Phase")
	if phase == "Write" then
		local writing, id = State.list("Writing") :: any, Players.LocalPlayer.UserId
		if not writing or not writing.open or table.find(writing.sent or {}, id) then
			return false
		end
		for _, owner in writing.asks or {} do
			if owner == id then
				return true
			end
		end
		return false
	end
	if phase == "Excuse" then
		local excuse, id = State.list("Excuse") :: any, Players.LocalPlayer.UserId
		for half, owner in if excuse and excuse.stage == "Write" then excuse.asks else {} do
			if owner == id and not (excuse.sent and excuse.sent[half]) then
				return true
			end
		end
		return false
	end
	return phase == "Reveal" or phase == "Vote" or phase == "Ended" -- after a run everybody chooses between another one and the lobby
end

-- Whose eyes. Changes a few times per run, so it is only looked at a few times per second.
local own = false
local pointing = false -- the mouse is a pointer right now
local dot: Frame
local turn: (Model, BasePart) -> ()
local function choose()
	local player = Players.LocalPlayer
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	local film = player:GetAttribute("InCinematic") == true
	local now = humanoid ~= nil and humanoid.Health > 0 and not film and not player:GetAttribute("GearFilm") and not player:GetAttribute("Swallowed")
	if now ~= own then
		own = now
		HandsController.Eyes(now)
		if now then
			player.CameraMode = Enum.CameraMode.LockFirstPerson
			if humanoid and humanoid.SeatPart then -- Roblox looks somewhere else after a film and after a new start
				task.spawn(turn, player.Character :: Model, humanoid.SeatPart)
			end
		else
			player.CameraMode = Enum.CameraMode.Classic
			player.CameraMinZoomDistance = 9 -- Roblox stays in the first person otherwise
			task.delay(0.3, function()
				player.CameraMinZoomDistance = 0.5
			end)
		end
	end
	pointing = HudController.ShelfOpen or player:GetAttribute("SettingsOpen") == true or film or answers() or Ui.wantsMouse("CapsulePointer") or (humanoid ~= nil and humanoid.Health <= 0) -- the film has a button to skip it
	local mouse = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	UserInputService.MouseIconEnabled = not (own and mouse and not pointing) or GuiService.MenuIsOpen
	dot.Visible = own and not pointing and State.get("Phase") == "Contract" and Settings.of(player, "Dot")
end

local function buildDot()
	local gui = Kit.gui("RunEyes", 1)
	dot = Ui.make("Frame", { Name = "Dot", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(5, 5), BackgroundColor3 = Kit.IVORY, BackgroundTransparency = 0.25, Visible = false }, gui)
	Ui.make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, dot)
	Ui.make("UIStroke", { Color = Kit.INK, Thickness = 1, Transparency = 0.4 }, dot)
end

-- Steps and speed. The arms and what they hold are drawn by HandsController.
local step = 0
local wide = VIEW.Field
local near = 1 -- how far the lens of a raised camera brings things closer, see PhotoController
local function eyes(dt: number)
	local player, camera = Players.LocalPlayer, workspace.CurrentCamera
	local character = player.Character
	if not own or not character or camera.CameraType == Enum.CameraType.Scriptable then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character.PrimaryPart
	local speed = if humanoid and root and humanoid.FloorMaterial ~= Enum.Material.Air and not humanoid.Sit then (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude else 0
	local calm = Ui.calm()
	-- The right stick a little faster or slower than Roblox turns it by itself.
	local extra = Settings.of(player, "Pad") / 100 - 1
	if extra ~= 0 and not pointing then
		for _, key in UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1) do
			if key.KeyCode == Enum.KeyCode.Thumbstick2 and key.Position.Magnitude > 0.2 then
				local by = key.Position * extra * 2.4 * dt
				local pitch, yaw = camera.CFrame:ToOrientation()
				camera.CFrame = CFrame.new(camera.CFrame.Position) * CFrame.fromOrientation(math.clamp(pitch + by.Y, -1.4, 1.4), yaw - by.X, 0)
			end
		end
	end
	local aim = Settings.of(player, "Field") + (if speed > RunConfig.Speed.Walk + 1 and not calm then VIEW.Rush else 0)
	wide += (aim - wide) * (1 - math.exp(-7 * dt))
	near += ((player:GetAttribute("Zoom") or 1) :: number - near) * (if calm then 1 else 1 - math.exp(-14 * dt))
	camera.FieldOfView = wide / near
	if speed > 1 and not calm and Settings.of(player, "Bob") then
		step += dt * (4 + speed * 0.42)
		local size = VIEW.Bob * math.min(speed / RunConfig.Speed.Walk, 1.3) * (1 + 0.5 * ((player:GetAttribute("Promoted") or 1) - 1))
		camera.CFrame *= CFrame.new(math.sin(step) * size * 0.6, -math.abs(math.cos(step)) * size, 0)
	end
end

function turn(character: Model, seat: BasePart)
	if Players.LocalPlayer:GetAttribute("InCinematic") then
		return
	end
	local capsule = workspace:FindFirstChild("Capsule")
	local floor = capsule and capsule:FindFirstChild("Room") and capsule.Room:FindFirstChild("Floor") :: BasePart?
	local head = character:FindFirstChild("Head") :: BasePart?
	if not floor or not head or not seat:IsDescendantOf(capsule :: Instance) then
		return
	end
	local side = math.sign(floor.CFrame:PointToObjectSpace(seat.Position).X)
	local look = floor.CFrame:VectorToWorldSpace(Vector3.new(side * 0.85, -0.35, -1)) -- from outside, past yourself
	local along = floor.CFrame * Vector3.new(-side * 2, floor.Size.Y / 2 + 4.2, 0.5) - head.Position -- from the seat itself, across the middle of the room
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local start = os.clock()
	repeat -- Roblox turns the camera behind a new character a few frames later, so hold it briefly
		workspace.CurrentCamera.CFrame = if own then CFrame.lookAlong(head.Position, along) else CFrame.lookAt(head.Position - look * 9, head.Position)
		task.wait()
	until os.clock() - start > 0.4 or not humanoid or humanoid.SeatPart ~= seat
end

local LOW, HIGH = Vector3.new(-9.9, 0.7, -6), Vector3.new(9.9, 9.4, 6.4)

local function stayInside()
	local character = CameraController.Watched or Players.LocalPlayer.Character
	local head = character and character:FindFirstChild("Head") :: BasePart?
	local capsule = workspace:FindFirstChild("Capsule")
	local floor = capsule and capsule:FindFirstChild("Room") and capsule.Room:FindFirstChild("Floor") :: BasePart?
	if not head or not floor or Players.LocalPlayer:GetAttribute("InCinematic") then
		return
	end
	local home, camera = floor.CFrame * CFrame.new(0, floor.Size.Y / 2, 0), workspace.CurrentCamera
	local from, to = home:PointToObjectSpace(head.Position), home:PointToObjectSpace(camera.CFrame.Position)
	if from.X < LOW.X or from.X > HIGH.X or from.Z < LOW.Z or from.Z > HIGH.Z or from.Y < 0 or from.Y > HIGH.Y then
		return
	end
	local way, share = to - from, 1
	local through = to.Z > HIGH.Z and (capsule :: Instance):GetAttribute("Open") and math.abs(to.X) < 4.6 and to.Y < 8.6 -- out of the open door
	for _, axis in { "X", "Y", "Z" } do
		local step, start = (way :: any)[axis], (from :: any)[axis]
		if step < 0 then
			share = math.min(share, ((LOW :: any)[axis] - start) / step)
		elseif step > 0 and not (axis == "Z" and through) then
			share = math.min(share, ((HIGH :: any)[axis] - start) / step)
		end
	end
	if share < 1 then
		camera.CFrame += home:VectorToWorldSpace(way * (math.max(share, 0) - 1))
	end
end

-- Furniture is a plain see-through block with a model drawn over it, and Roblox's camera looks through whatever is see-through.
-- So this looks for such a block between the head and the camera and stays in front of it. In at once, out again slowly.
local THIN = 0.35 -- how thick the look is, so that the edge of a locker counts too
local pulled = 0 -- how far the camera is moved in right now
local faded: Model? = nil -- whose body is see-through because the camera is so close
local ray = RaycastParams.new()
ray.FilterType, ray.IgnoreWater = Enum.RaycastFilterType.Include, true

local function fade(character: Model, clear: number)
	if faded and faded ~= character then -- the camera has gone on to somebody else
		for _, part in faded:QueryDescendants("BasePart") do
			(part :: BasePart).LocalTransparencyModifier = 0
		end
		faded = nil
	end
	if clear == 0 and not faded then
		return
	end
	faded = if clear > 0 then character else nil
	for _, part in character:QueryDescendants("BasePart") do
		(part :: BasePart).LocalTransparencyModifier = clear
	end
end

local function clearView(dt: number)
	local character, camera = CameraController.Watched or Players.LocalPlayer.Character, workspace.CurrentCamera
	local head = character and character:FindFirstChild("Head") :: BasePart?
	local map = workspace:FindFirstChild("ContractMap")
	if not character or not head or not map or Players.LocalPlayer:GetAttribute("InCinematic") or Players.LocalPlayer:GetAttribute("GearFilm") then
		pulled = 0
		return
	end
	local from, to = head.Position, camera.CFrame.Position
	local way = to - from
	local far = way.Magnitude
	if far < 1 or far > 30 then
		return
	end
	local want, skip = 0, from
	ray.FilterDescendantsInstances = { map }
	for _ = 1, 4 do -- opaque walls are the job of Roblox's own camera, so look on behind them
		local hit = workspace:Spherecast(skip, THIN, to - skip, ray)
		if not hit then
			break
		elseif hit.Instance.CanCollide and hit.Instance.Transparency >= 0.25 then
			want = far - math.max((skip - from).Magnitude + hit.Distance - 0.2, 0.6)
			break
		end
		skip += way.Unit * (hit.Distance + 1)
		if (skip - from).Magnitude >= far then
			break
		end
	end
	pulled = if want > pulled then want else want + (pulled - want) * math.exp(-6 * dt)
	if pulled > 0.02 then
		camera.CFrame -= way.Unit * math.min(pulled, far - 0.6)
	end
	local left = far - pulled
	fade(character, if pulled > 0.02 and left < 4 then math.clamp((4 - left) / 2, 0, 1) else 0)
end

local function watch(character: Model)
	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	humanoid.Seated:Connect(function(active, seat)
		if active and seat then
			turn(character, seat)
		end
	end)
	if humanoid.SeatPart then
		turn(character, humanoid.SeatPart)
	end
end

function CameraController.Start()
	local player = Players.LocalPlayer
	buildDot()
	Ui.freeMouse("CapsulePointer", function()
		return pointing
	end)
	RunService:BindToRenderStep("CapsuleCamera", Enum.RenderPriority.Camera.Value + 1, function(dt)
		if own then
			eyes(dt)
		else
			stayInside()
			clearView(dt)
		end
	end)
	task.spawn(function()
		while true do
			choose()
			task.wait(0.1)
		end
	end)
	player.CharacterAdded:Connect(watch)
	if player.Character then
		watch(player.Character)
	end
	player:GetAttributeChangedSignal("GearFilm"):Connect(choose) -- the short film of an ability, see GearFxLunch
	player:GetAttributeChangedSignal("InCinematic"):Connect(function()
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if not player:GetAttribute("InCinematic") and humanoid and humanoid.SeatPart then
			turn(player.Character :: Model, humanoid.SeatPart)
		end
	end)
end

return CameraController
