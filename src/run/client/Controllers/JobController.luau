--!strict
local Input = game:GetService("UserInputService")
local Jobs = require(game:GetService("ReplicatedStorage").Run:WaitForChild("Jobs"))
local Kit = require(script.Parent.Parent:WaitForChild("Kit"))
local State = require(script.Parent.Parent:WaitForChild("State"))
local Sfx = require(script.Parent.Parent:WaitForChild("Sfx"))
local Controller = {}
local folded = false
local Run = game:GetService("ReplicatedStorage"):WaitForChild("Run")
local RunConfig = require(Run:WaitForChild("RunConfig"))

local function meter(model: Model)
	local root = model.PrimaryPart or model:FindFirstChild("Body")
	if not root or not root:IsA("BasePart") then
		return
	end
	local bar = Instance.new("BillboardGui")
	bar.Name, bar.Size, bar.MaxDistance, bar.StudsOffset = "Nerve", UDim2.fromOffset(148, 22), 48, Vector3.yAxis * 3.5
	local words = Instance.new("TextLabel")
	words.Size, words.TextSize, words.Font = UDim2.fromScale(1, 1), 13, Enum.Font.GothamBold
	words.BackgroundColor3, words.TextColor3, words.Parent = Kit.CHARCOAL, Kit.YELLOW, bar
	local function refresh()
		local left, total = model:GetAttribute("Nerve"), model:GetAttribute("MaxNerve")
		local down = model:GetAttribute("DownUntil")
		bar.Enabled = total ~= nil and left ~= nil and (left < total or model:GetAttribute("Exposed") == true or down ~= nil)
		if not bar.Enabled then
			return
		end
		words.Text = if down then "▼ OFF DUTY" elseif model:GetAttribute("Exposed") then `×2 NERVE {left}` else `NERVE {left}/{math.ceil(total)}`
	end
	for _, key in { "Nerve", "MaxNerve", "Exposed", "DownUntil" } do
		model:GetAttributeChangedSignal(key):Connect(refresh)
	end
	refresh()
	bar.Parent = root
end

local function mark(part: Instance)
	if part:IsA("Model") and part:GetAttribute("Hunter") then
		meter(part)
		return
	end
	if not part:IsA("BasePart") or not part:GetAttribute("DepthLabel") then
		return
	end
	local tag = Instance.new("BillboardGui")
	tag.Name, tag.Size, tag.StudsOffset, tag.LightInfluence, tag.MaxDistance = "WorkTag", UDim2.fromOffset(135, 24), Vector3.yAxis * (part.Size.Y / 2 + 1.4), 0, RunConfig.LabelReach.Work
	local label = Instance.new("TextLabel")
	label.Size, label.Font, label.TextSize = UDim2.fromScale(1, 1), Enum.Font.GothamBold, 13
	label.BackgroundColor3, label.TextColor3, label.Parent = Kit.CHARCOAL, Kit.YELLOW, tag
	local function update()
		local title = part:GetAttribute("DepthLabel")
		tag.Enabled = title ~= nil
		label.Text = "◆ " .. (title or "")
	end
	update()
	part:GetAttributeChangedSignal("DepthLabel"):Connect(update)
	if part.Name == "Decoy" then
		part:GetAttributeChangedSignal("Squeak"):Connect(function()
			Sfx.at(part.Position, "DuckQuack", 0.7, 125)
		end)
	end
	tag.Parent = part
end

-- The trouble level below the clock and the small print at the side. The lock and the hints are in the HUD.
function Controller.Attach(gui: ScreenGui)
	local info = Kit.text(gui, "", 0, 0, 200, 26, 15, Kit.YELLOW, Enum.TextXAlignment.Center, Kit.BOLD)
	info.AnchorPoint, info.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 94)
	info.BackgroundColor3, info.BackgroundTransparency = Kit.CHARCOAL, 0
	info.Visible = false
	State.on({ "Trouble", "TroubleMost", "Phase" }, function()
		local n = State.get("Trouble")
		info.Visible = n ~= nil and State.get("Phase") == "Contract"
		if not info.Visible then
			return
		end
		info.Text = `{string.rep("▲", n)} TROUBLE {n} / {State.get("TroubleMost") or n}`
	end)
	State.Notice.OnClientEvent:Connect(function(reason)
		local at = workspace.CurrentCamera
		if not at then
			return
		end
		if reason == "Reinforcements" or reason == "Trophy" or reason == "Treasure" or reason == "Unlocked" then
			Sfx.at(at.CFrame.Position, "SurpriseChime", 0.65, 35, if reason == "Reinforcements" then 0.75 else 1)
		elseif reason == "WrongCode" or reason == "ToolCaught" or reason == "InternPanic" then
			Sfx.at(at.CFrame.Position, "ProblemSwap", 0.55, 35, 0.8)
		end
	end)
	local panel = Instance.new("Frame")
	panel.Name, panel.AnchorPoint, panel.Position, panel.BackgroundTransparency, panel.Parent = "WorkOrder", Vector2.new(1, 0), UDim2.new(1, -8, 0, 6), 1, gui
	local lines = {}
	local function toggle()
		folded = not folded
		Controller.Draw()
	end
	local title = Kit.button(panel, "SMALL PRINT", 0, 0, 202, 48, Kit.YELLOW, Kit.CHARCOAL, 16, toggle)
	local paper = Kit.plate(panel, 0, 50, 202, 93, Kit.IVORY)
	for i = 1, Jobs.Most do
		lines[i] = Kit.text(paper, "", 18, 4 + (i - 1) * 28, 172, 24, 13, Kit.CHARCOAL, nil, Kit.BOLD)
	end
	function Controller.Draw()
		local phase, jobs = State.get("Phase"), State.list("SmallPrint")
		panel.Visible = jobs ~= nil and (phase == "Travel" or phase == "Contract")
		if not panel.Visible then
			return
		end
		local high = 9 + 28 * #jobs -- as many lines as there are jobs
		panel.Size = UDim2.fromOffset(202, if folded then 48 else 50 + high)
		paper.Size = UDim2.fromOffset(202, high)
		panel.Position = UDim2.new(1, -8, 0, if gui.AbsoluteSize.X < 860 then 74 else 6)
		paper.Visible = not folded
		title.Text = if folded then "+ SMALL PRINT" else "− SMALL PRINT"
		for i, line in lines do
			line.Visible = i <= #jobs
		end
		for i, r in jobs do
			local status = if r.failed then "X" elseif r.have == r.need then "✓" else `{r.have}/{r.need}`
			lines[i].Text = `{status}  {Jobs.List[r.id].title}`
		end
	end
	State.on({ "SmallPrint", "Phase" }, Controller.Draw)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(Controller.Draw)
	Input.InputBegan:Connect(function(key, used)
		if not used and panel.Visible and (key.KeyCode == Enum.KeyCode.DPadLeft or key.KeyCode == Enum.KeyCode.J) then
			toggle()
		end
	end)
	local function watch(map: Instance)
		if map.Name ~= "ContractMap" then
			return
		end
		map.ChildAdded:Connect(mark)
		for _, part in map:GetChildren() do
			mark(part)
		end
	end
	workspace.ChildAdded:Connect(watch)
	local map = workspace:FindFirstChild("ContractMap")
	if map then
		watch(map)
	end
end
return Controller
