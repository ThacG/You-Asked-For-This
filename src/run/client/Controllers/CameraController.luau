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
local HudController = require(script.Parent:WaitForChild("HudController"))
local Kit = require(Client:WaitForChild("Kit"))
local RunConfig = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunConfig"))
local State = require(Client:WaitForChild("State"))
local Ui = require(Client:WaitForChild("Ui"))

local CameraController = {}
local VIEW = RunConfig.View
local ANSWER = { Write = true, Reveal = true, Vote = true, Ended = true } :: { [string]: boolean } -- phases with something to press on the screen

-- Whose eyes. Changes a few times per run, so it is only looked at a few times per second.
local own = false
local pointer: TextButton, dot: Frame
local turn: (Model, BasePart) -> ()
local function choose()
	local player = Players.LocalPlayer
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	local film = player:GetAttribute("InCinematic") == true
	local now = humanoid ~= nil and humanoid.Health > 0 and not film and not player:GetAttribute("Swallowed")
	if now ~= own then
		own = now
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
	local asked = HudController.ShelfOpen or ANSWER[State.get("Phase") or ""] == true
	pointer.Visible = asked or film -- a visible modal button frees the mouse
	local mouse = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	UserInputService.MouseIconEnabled = not (own and mouse and not pointer.Visible) or GuiService.MenuIsOpen
	dot.Visible = own and not pointer.Visible and State.get("Phase") == "Contract"
end

local function buildPointer()
	local gui = Kit.gui("RunEyes", 1)
	pointer = Ui.make("TextButton", { Name = "Pointer", Size = UDim2.fromOffset(1, 1), Position = UDim2.fromOffset(-20, -20), BackgroundTransparency = 1, Text = "", Modal = true, Selectable = false, Visible = false }, gui)
	dot = Ui.make("Frame", { Name = "Dot", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(5, 5), BackgroundColor3 = Kit.IVORY, BackgroundTransparency = 0.25, Visible = false }, gui)
	Ui.make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, dot)
	Ui.make("UIStroke", { Color = Kit.INK, Thickness = 1, Transparency = 0.4 }, dot)
end

-- Roblox hides the whole body in the first person. The arms come back while they hold something, and what they hold with them.
local ARMS = { RightUpperArm = 1, RightLowerArm = 1, RightHand = 1, ["Right Arm"] = 1, LeftUpperArm = 2, LeftLowerArm = 2, LeftHand = 2, ["Left Arm"] = 2 } :: { [string]: number }
local step = 0
local wide = VIEW.Field
local function eyes(dt: number)
	local player, camera = Players.LocalPlayer, workspace.CurrentCamera
	local character = player.Character
	if not own or not character or camera.CameraType == Enum.CameraType.Scriptable then
		return
	end
	local holds = if player:GetAttribute("Carrying") then 2 elseif player:GetAttribute("Holding") then 1 else 0
	for _, part in character:GetChildren() do
		if part:IsA("BasePart") then
			local arm = ARMS[part.Name]
			if (arm and arm <= holds) or RunConfig.Loot[part.Name] then
				part.LocalTransparencyModifier = 0
			elseif arm then
				part.LocalTransparencyModifier = 1
			end
		end
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character.PrimaryPart
	local speed = if humanoid and root and humanoid.FloorMaterial ~= Enum.Material.Air and not humanoid.Sit then (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude else 0
	local calm = GuiService.ReducedMotionEnabled
	local aim = VIEW.Field + (if speed > RunConfig.Speed.Walk + 1 and not calm then VIEW.Rush else 0)
	wide += (aim - wide) * (1 - math.exp(-7 * dt))
	camera.FieldOfView = wide
	if speed > 1 and not calm then
		step += dt * (4 + speed * 0.42)
		local size = VIEW.Bob * math.min(speed / RunConfig.Speed.Walk, 1.3)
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
	local character = Players.LocalPlayer.Character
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
local faded = false
local ray = RaycastParams.new()
ray.FilterType, ray.IgnoreWater = Enum.RaycastFilterType.Include, true

local function fade(character: Model, clear: number)
	if clear == 0 and not faded then
		return
	end
	faded = clear > 0
	for _, part in character:QueryDescendants("BasePart") do
		(part :: BasePart).LocalTransparencyModifier = clear
	end
end

local function clearView(dt: number)
	local character, camera = Players.LocalPlayer.Character, workspace.CurrentCamera
	local head = character and character:FindFirstChild("Head") :: BasePart?
	local map = workspace:FindFirstChild("ContractMap")
	if not character or not head or not map or Players.LocalPlayer:GetAttribute("InCinematic") then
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
	buildPointer()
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
	player:GetAttributeChangedSignal("InCinematic"):Connect(function()
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if not player:GetAttribute("InCinematic") and humanoid and humanoid.SeatPart then
			turn(player.Character :: Model, humanoid.SeatPart)
		end
	end)
end

return CameraController
