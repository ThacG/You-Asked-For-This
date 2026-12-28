local Run = game:GetService("RunService")
if not Run:IsStudio() or game.PlaceId ~= 0 then
	return
end
local lab = workspace:WaitForChild("DG_ImportTests", 10)
if not lab or lab:GetAttribute("Lab") ~= "DG_Elevator_Local" then
	return
end
local players = game:GetService("Players")
local tween = game:GetService("TweenService")
local player = players.LocalPlayer
local sequence = lab:WaitForChild("DGPress")
local anim = Instance.new("Animation")
anim.AnimationId = game:GetService("KeyframeSequenceProvider"):RegisterKeyframeSequence(sequence)
local effect = require(game.ReplicatedStorage.FlareVFX.DispatchAuthorised.Effect)
local panel = lab:WaitForChild("Panel")
local button = panel:WaitForChild("Floor_04")
local home = button.CFrame
local display = Instance.new("SurfaceGui")
display.Face = Enum.NormalId.Back
display.CanvasSize = Vector2.new(256, 118)
display.LightInfluence = 0
display.Enabled = false
display.Parent = panel.Indicator_04
local label = Instance.new("TextLabel")
label.Size = UDim2.fromScale(1, 1)
label.Text = "✓ 05"
label.Font = Enum.Font.GothamBold
label.TextScaled = true
label.TextColor3 = Color3.fromRGB(101, 245, 190)
label.BackgroundColor3 = Color3.fromRGB(6, 21, 40)
label.Parent = display

local track, group, cleanup
local function reset()
	if cleanup then
		cleanup()
		cleanup = nil
	end
	if group then
		group:Destroy()
		group = nil
	end
	if track then
		track:Stop(0.1)
		track:Destroy()
		track = nil
	end
	display.Enabled = false
	tween:Create(button, TweenInfo.new(0.12), { CFrame = home }):Play()
end

local function begin()
	reset()
	local start = lab:GetAttribute("Started")
	if not start then
		return
	end
	local actor = players:GetPlayerByUserId(lab:GetAttribute("Actor") or 0)
	local human = actor and actor.Character and actor.Character:FindFirstChildOfClass("Humanoid")
	local animator = human and human:FindFirstChildOfClass("Animator")
	if animator and human.RigType == Enum.HumanoidRigType.R15 then
		task.delay(math.max(0, start - workspace:GetServerTimeNow()), function()
			if lab:GetAttribute("Started") ~= start or not animator.Parent then
				return
			end
			track = animator:LoadAnimation(anim)
			track.Priority = Enum.AnimationPriority.Action
			track:GetMarkerReachedSignal("ButtonPress"):Once(function()
				lab:SetAttribute("LastVisualContact", workspace:GetServerTimeNow())
			end)
			track:Play(0.08)
		end)
	end
end
local function contact()
	local start = lab:GetAttribute("Started")
	if not start or not lab:GetAttribute("Pressed") then
		return
	end
	tween
		:Create(
			button,
			TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, true),
			{ CFrame = home * CFrame.new(0, 0, -0.024) }
		)
		:Play()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root or (root.Position - button.Position).Magnitude > 45 then
		return
	end
	group = Instance.new("Folder")
	group.Name = "DGSignal"
	group.Parent = lab
	local now = workspace:GetServerTimeNow()
	local onset = start + 19 / 30
	cleanup = effect({ folder = group, start = onset, reduced = player:GetAttribute("ReducedEffects") == true })
	task.delay(math.max(0, onset + 1.1 - now), function()
		if lab:GetAttribute("Started") ~= start then
			return
		end
		if cleanup then
			cleanup()
			cleanup = nil
		end
		if group then
			group:Destroy()
			group = nil
		end
	end)
end
lab:GetAttributeChangedSignal("Started"):Connect(begin)
lab:GetAttributeChangedSignal("Pressed"):Connect(contact)
lab:GetAttributeChangedSignal("Open"):Connect(function()
	display.Enabled = lab:GetAttribute("Open") == true
end)
script.Destroying:Connect(reset)
begin()
