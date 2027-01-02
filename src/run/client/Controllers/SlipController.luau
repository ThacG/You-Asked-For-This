--!strict
-- Slippery floors and the ice of a penguin: you keep going where you were going. Only your own character, and never faster than you could walk.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Capsules = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Capsules"))
local RunConfig = require(game:GetService("ReplicatedStorage"):WaitForChild("Run"):WaitForChild("RunConfig"))

local TrickController = require(script.Parent:WaitForChild("TrickController"))

local SlipController = {}

local FLAT = Vector3.new(1, 0, 1)
local drift = Vector3.zero -- direction and share of the walking speed
local sliding = false

local function inCapsule(at: Vector3): boolean
	local capsule = workspace:FindFirstChild("Capsule")
	local room = capsule and capsule:FindFirstChild("Room")
	local floor = room and room:FindFirstChild("Floor") :: BasePart?
	if not floor then
		return false
	end
	local spot = floor.CFrame:PointToObjectSpace(at)
	return math.abs(spot.X) < Capsules.Room.Size.X / 2 and math.abs(spot.Z) < Capsules.Room.Size.Z / 2
end

local function slide(dt: number)
	local map = workspace:FindFirstChild("ContractMap")
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not map or not humanoid or not root or humanoid.Health <= 0 or humanoid.Sit or not (map:GetAttribute("Slippery") or (Players.LocalPlayer:GetAttribute("Splashed") or 0) > workspace:GetServerTimeNow() or TrickController.On("Ice", root.Position)) or inCapsule(root.Position) then
		drift, sliding = Vector3.zero, false
		return
	elseif not sliding then -- you arrive with the speed you had
		sliding = true
		drift = root.AssemblyLinearVelocity * FLAT / math.max(1, humanoid.WalkSpeed)
		drift = if drift.Magnitude > 1 then drift.Unit else drift
	end
	local want = humanoid.MoveDirection * FLAT -- what the controls asked for a moment ago
	local rate = if want.Magnitude > 0.1 then RunConfig.Slip.Grip else RunConfig.Slip.Glide
	drift += (want - drift) * (1 - math.exp(-rate * dt))
	local real = root.AssemblyLinearVelocity * FLAT / math.max(1, humanoid.WalkSpeed)
	if real.Magnitude < drift.Magnitude - 0.35 then -- a wall stopped you
		drift = drift:Lerp(real, 1 - math.exp(-8 * dt))
	end
	if drift.Magnitude < 0.04 and want.Magnitude < 0.1 then
		drift = Vector3.zero
	end
	humanoid:Move(drift, false)
end

function SlipController.Start()
	RunService:BindToRenderStep("Slip", Enum.RenderPriority.Input.Value + 5, slide)
end

return SlipController
