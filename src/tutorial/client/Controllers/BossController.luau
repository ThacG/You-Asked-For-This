--!strict
-- The boss on the edge of his box, as in assets/previews/Concept_Tutorial_A.png. He walks along with whoever takes the lesson, looks down at them
-- and talks there too. Once, at the very beginning, a short film: the whole box on his desk, then him, then down to the player. Any key ends it.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Course = require(ReplicatedStorage:WaitForChild("Tutorial"):WaitForChild("Course"))
local BossBody = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Client"):WaitForChild("BossBody"))
local Ui = require(Client:WaitForChild("Ui")) :: any
local Wire = require(Client:WaitForChild("Wire"))

local BossController = {}
local me = Players.LocalPlayer
local V = Vector3.new

local SIZE = 1.5
local STOPS = { 15, 70, 119, 186, 222, 262 } -- where he stands in each room, clear of the banner and the lanterns
local WALK = 15 -- studs a second
local body: BossBody.Body? = nil
local origin: Vector3? = nil
local x, way = STOPS[1], 0
local rig: CFrame? = nil -- while the film runs, where its camera is
local filming = false

local function spot(): Vector3
	return (origin :: Vector3) + V(x, Course.High.Back, Course.Ledge.Z)
end

-- What BossTalk tells: the face of this line, and whether letters are coming right now.
function BossController.Feel(face: string, speaking: boolean)
	local him = body
	if him then
		him.feel(face)
		him.talk(speaking)
	end
end

local function glide(from: CFrame, to: CFrame, seconds: number, over: () -> boolean)
	local start = os.clock()
	while not over() do
		local share = math.min(1, (os.clock() - start) / seconds)
		rig = from:Lerp(to, TweenService:GetValue(share, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut))
		if share >= 1 then
			return
		end
		RunService.PreRender:Wait()
	end
end

-- Shows the whole box and ends in front of him. Yields. Call back() when he has said hello.
function BossController.Film()
	local camera = workspace.CurrentCamera
	local base = origin
	if not base or not body or not camera or Ui.calm() then
		return
	end
	local pressed = false
	local link = UserInputService.InputBegan:Connect(function(input)
		local kind = input.UserInputType
		pressed = pressed or kind == Enum.UserInputType.Keyboard or kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.Gamepad1
	end)
	local function over(): boolean
		return pressed
	end
	filming = true
	body.feel("Wave")
	camera.CameraType = Enum.CameraType.Scriptable
	local middle = base + V(Course.Long / 2, 6, 0)
	local view = camera.ViewportSize
	local wide = math.clamp(view.X / math.max(1, view.Y), 1, 2.4)
	local far = 330 / wide -- so that the whole box fits on every screen
	local near = CFrame.lookAt(spot() + V(5, 11, 25), spot() + V(1, 8, 0))
	glide(CFrame.lookAt(middle + V(26, far * 0.36, far), middle), CFrame.lookAt(middle + V(-20, far * 0.28, far * 0.86), middle), 2.6, over)
	glide(rig or near, near, 1.7, over)
	rig = near
	link:Disconnect()
end

function BossController.Back()
	if not filming then
		return
	end
	filming = false
	task.spawn(function() -- he goes on talking meanwhile
		local camera = workspace.CurrentCamera
		local from = camera.CFrame
		rig = nil
		local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			local goal = CFrame.lookAt(root.Position + V(-11, 5.5, 3), root.Position + V(0, 1.5, 0))
			local start = os.clock()
			while os.clock() - start < 0.9 do
				camera.CFrame = from:Lerp(goal, TweenService:GetValue((os.clock() - start) / 0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut))
				RunService.PreRender:Wait()
			end
			camera.CFrame = goal
		end
		camera.CameraType = Enum.CameraType.Custom
	end)
end

function BossController.Start()
	Wire.follow(function(view)
		if not origin then
			origin = view.origin
			x = STOPS[view.room]
			body = BossBody.new(workspace, SIZE)
		end
	end)
	RunService.PreRender:Connect(function(dt)
		local view, him, base = Wire.view, body, origin
		if rig then
			workspace.CurrentCamera.CFrame = rig
		end
		if not view or not him or not base then
			return
		end
		local goal = STOPS[view.room]
		local step = math.clamp(goal - x, -WALK * dt, WALK * dt)
		x += step
		local aim = if math.abs(goal - x) > 0.3 then math.sign(goal - x) * math.pi / 2 else 0 -- along the edge, or to the front
		way += (aim - way) * (1 - math.exp(-8 * dt))
		local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		him.look(if filming then workspace.CurrentCamera.CFrame.Position elseif root and root:IsA("BasePart") and aim == 0 then root.Position else nil)
		him.step(CFrame.new(spot()) * CFrame.Angles(0, way, 0), dt, Ui.calm())
	end)
end

return BossController
