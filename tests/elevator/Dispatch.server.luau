-- Private, unpublished test place only.
local Run = game:GetService("RunService")
if not Run:IsStudio() or game.PlaceId ~= 0 then
	return
end
local lab = workspace:FindFirstChild("DG_ImportTests")
if not lab or lab:GetAttribute("Lab") ~= "DG_Elevator_Local" then
	return
end

local Tween = game:GetService("TweenService")
local parts = lab.Draft_DGDispatch.Pieces
local mount = parts.Mount
local prompt = Instance.new("ProximityPrompt")
prompt.Name = "Dispatch"
prompt.ActionText = "Press 4"
prompt.ObjectText = "Lift test"
prompt.MaxActivationDistance = 4
prompt.RequiresLineOfSight = false
prompt.Parent = mount
local doors = { [parts.LDoor] = parts.LDoor.CFrame, [parts.RDoor] = parts.RDoor.CFrame }
local function slide(open)
	for door, home in doors do
		local shift = door == parts.LDoor and -5 or 5
		Tween:Create(
			door,
			TweenInfo.new(0.48, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
			{ CFrame = home + Vector3.new(open and shift or 0, 0, 0) }
		):Play()
	end
end

local function valid(player, character)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local human = character and character:FindFirstChildOfClass("Humanoid")
	return player.Parent == game.Players
		and player.Character == character
		and human
		and human.Health > 0
		and root
		and root.Position.Z > mount.Position.Z
		and (root.Position - mount.Position).Magnitude <= prompt.MaxActivationDistance
end

local busy = false
local function request(player)
	local character = player.Character
	if busy or not prompt.Enabled or not valid(player, character) then
		return false
	end
	-- Fixed, clear demo stance calibrated on the lab R15. Preserve avatar height.
	local stance = CFrame.new(mount.Position.X - 0.3, character:GetPivot().Position.Y, mount.Position.Z + 2.07)
	character:PivotTo(stance)
	busy = true
	prompt.Enabled = false
	lab:SetAttribute("Actor", player.UserId)
	lab:SetAttribute("Started", workspace:GetServerTimeNow() + 0.12)
	task.spawn(function()
		local ok, err = pcall(function()
			local start = lab:GetAttribute("Started")
			while workspace:GetServerTimeNow() < start + 3 do
				if
					not valid(player, character)
					or (character:GetPivot().Position - stance.Position).Magnitude > 1.2
				then
					return
				end
				local elapsed = workspace:GetServerTimeNow() - start
				if elapsed >= 19 / 30 and not lab:GetAttribute("Pressed") then
					lab:SetAttribute("Pressed", true)
				end
				if elapsed >= 19 / 30 + 0.4 and not lab:GetAttribute("Open") then
					lab:SetAttribute("Open", true)
					slide(true)
				end
				task.wait(0.03)
			end
		end)
		lab:SetAttribute("Started", nil)
		lab:SetAttribute("Pressed", nil)
		lab:SetAttribute("Open", nil)
		lab:SetAttribute("Actor", nil)
		slide(false)
		if not ok then
			warn(err)
		end
		task.wait(math.clamp(script:GetAttribute("Cooldown") or 1, 0.55, 20))
		busy = false
		prompt.Enabled = true
	end)
	return true
end
prompt.Triggered:Connect(request)
-- Server-only test entry, sharing the prompt's validation and lock.
local test = Instance.new("BindableFunction")
test.Name = "LabRequest"
test.OnInvoke = request
test.Parent = script
