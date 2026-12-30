--!strict
-- Seats stand against the walls, so a camera behind a seated player would end up inside their head.
-- Sitting down turns the camera toward the screens on the back wall, which leaves it the whole room.
-- Aboard, the camera also stays inside the room: glass, pipes and rails do not stop it by themselves.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local CameraController = {}

local function turn(character: Model, seat: BasePart)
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
	local look = floor.CFrame:VectorToWorldSpace(Vector3.new(side * 0.85, -0.35, -1))
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local start = os.clock()
	repeat -- Roblox turns the camera behind a new character a few frames later, so hold it briefly
		workspace.CurrentCamera.CFrame = CFrame.lookAt(head.Position - look * 9, head.Position)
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
	RunService:BindToRenderStep("CapsuleCamera", Enum.RenderPriority.Camera.Value + 1, function(dt)
		stayInside()
		clearView(dt)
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
