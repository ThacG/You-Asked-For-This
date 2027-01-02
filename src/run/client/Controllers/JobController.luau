--!strict
local Http = game:GetService("HttpService")
local Input = game:GetService("UserInputService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Jobs = require(game:GetService("ReplicatedStorage").Run:WaitForChild("Jobs"))
local Keys = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Client"):WaitForChild("Keys"))
local Kit = require(script.Parent.Parent:WaitForChild("Kit"))
local Layer = require(script.Parent.Parent:WaitForChild("Layer"))
local State = require(script.Parent.Parent:WaitForChild("State"))
local Sfx = require(script.Parent.Parent:WaitForChild("Sfx"))
local Controller = {}
local folded = false
local Run = game:GetService("ReplicatedStorage"):WaitForChild("Run")
local RunConfig = require(Run:WaitForChild("RunConfig"))
local RunText = require(Run:WaitForChild("RunText"))
local Hardware = require(script.Parent.Parent:WaitForChild("Hardware"))
local Steps = require(script.Parent.Parent:WaitForChild("Steps")) :: any
local Ui = require(script.Parent.Parent:WaitForChild("Ui"))
local Sticker = require(script.Parent.Parent:WaitForChild("Sticker"))
local WIDE, ROW = 196, 24 -- of the small print at the side

local bars: { BillboardGui } = {}

-- The name of a monster and five bolts for its nerves, once it has lost some.
local BOLTS = 5
local function meter(model: Model)
	local root = model.PrimaryPart or model:FindFirstChild("Body")
	if not root or not root:IsA("BasePart") then
		return
	end
	local bar = Instance.new("BillboardGui")
	local bubble = root:FindFirstChild("Bubble") -- what it says hangs over its head, and this right below
	local high = if bubble and bubble:IsA("BillboardGui") then math.max(3.5, bubble.StudsOffset.Y - 1.3) else 3.5
	bar.Name, bar.Size, bar.MaxDistance, bar.StudsOffset = "Nerve", UDim2.fromOffset(200, 52), 60, Vector3.yAxis * high
	bar.LightInfluence = 0
	local name = RunText.name(model:GetAttribute("Creature") or model.Name):upper()
	local words = Sticker.words(bar, name, 0, 0, 200, 26, 21, Sticker.RED, Enum.TextXAlignment.Center)
	words.base.Rotation = -2
	if bubble and bubble:IsA("BillboardGui") then -- while it talks there is only room for the bolts
		local function room()
			words.base.Visible = not bubble.Enabled
		end
		bubble:GetPropertyChangedSignal("Enabled"):Connect(room)
		room()
	end
	local bolts = {}
	for i = 1, BOLTS do
		bolts[i] = { full = Sticker.icon(bar, "Bolt", UDim2.fromOffset(100 + (i - (BOLTS + 1) / 2) * 23, 38), 27), gone = Sticker.icon(bar, "Empty", UDim2.fromOffset(100 + (i - (BOLTS + 1) / 2) * 23, 38), 27) }
	end
	local function refresh()
		local left, total = model:GetAttribute("Nerve"), model:GetAttribute("MaxNerve")
		local down = model:GetAttribute("DownUntil")
		bar.Enabled = total ~= nil and left ~= nil and (left < total or model:GetAttribute("Exposed") == true or down ~= nil)
		if not bar.Enabled then
			return
		end
		words.set(if down then "OFF DUTY" elseif model:GetAttribute("Exposed") then "WIDE OPEN  ×2" else name, if down then Sticker.MINT elseif model:GetAttribute("Exposed") then Sticker.SUN else Sticker.RED)
		local lit = math.ceil(math.clamp(left / math.max(total, 1), 0, 1) * BOLTS - 0.01)
		for i, bolt in bolts do
			bolt.full.Visible, bolt.gone.Visible = i <= lit, i > lit
		end
	end
	for _, key in { "Nerve", "MaxNerve", "Exposed", "DownUntil" } do
		model:GetAttributeChangedSignal(key):Connect(refresh)
	end
	refresh()
	bar.Parent = root
	for i = #bars, 1, -1 do
		if not bars[i].Parent then
			table.remove(bars, i)
		end
	end
	table.insert(bars, bar)
end

-- The server moves the lost intern in steps and in one piece. On the screen it walks: smooth, with a waddle, and it trembles when it panics.
local function walk(part: BasePart)
	local body = Instance.new("Model")
	body.Name, body.Parent = "Walker", workspace
	local stale = false
	-- Its pieces may arrive one after another, and a copy of the first few would be somebody nobody can see. So every new piece means a new copy.
	local function copy()
		stale = false
		if not part:IsDescendantOf(workspace) then
			return
		end
		local root = part:Clone()
		for _, item in root:GetDescendants() do
			if item:IsA("BasePart") then
				item.Anchored, item.CanCollide, item.CanQuery, item.CanTouch = true, false, false, false
				item.LocalTransparencyModifier = 0
			elseif item:IsA("WeldConstraint") or item:IsA("ProximityPrompt") or item:IsA("LayerCollector") then
				item:Destroy()
			end
		end
		root.Name, root.Anchored, root.CanCollide, root.CanQuery, root.CanTouch, root.LocalTransparencyModifier = "Walker", true, false, false, false, 0
		root:SetAttribute("DepthLabel", nil)
		for _, tag in root:GetTags() do
			root:RemoveTag(tag)
		end
		local old = body.PrimaryPart
		root.Parent = body
		body.PrimaryPart = root
		if old then
			old:Destroy()
		end
	end
	copy()
	local function hide(item: Instance)
		if item:IsA("BasePart") then
			item.LocalTransparencyModifier = 1
		end
	end
	hide(part)
	for _, item in part:GetDescendants() do
		hide(item)
	end
	part.DescendantAdded:Connect(function(item)
		hide(item)
		if item:IsA("BasePart") and not stale then
			stale = true
			task.delay(0.1, copy)
		end
	end)
	local at, step, pace = part.CFrame, 0, 0
	local track = Steps.new(part.CFrame, os.clock())
	local link: RBXScriptConnection
	link = RunService.PreRender:Connect(function(dt)
		if not part:IsDescendantOf(workspace) then
			link:Disconnect()
			body:Destroy()
			return
		end
		local goal = Steps.follow(track, part.CFrame, os.clock()) :: CFrame
		local before = at.Position
		at = if (goal.Position - before).Magnitude > 20 then goal else at:Lerp(goal, 1 - math.exp(-7 * dt))
		local speed = (at.Position - before).Magnitude / math.max(dt, 0.001)
		pace += (math.clamp(speed / Jobs.Walk, 0, 1.2) - pace) * (1 - math.exp(-8 * dt))
		step += dt * 11 * pace
		local scared = part:GetAttribute("DepthLabel") == "HELP!"
		local calm = Ui.calm()
		local shake = if scared and not calm then math.sin(os.clock() * 46) * 0.05 else 0
		local sway = if calm then 0 else math.sin(step) * 0.11 * pace
		local hop = if calm then 0 else math.abs(math.cos(step)) * 0.22 * pace
		local foot = CFrame.new(0, -part.Size.Y / 2, 0) -- leans over from the feet
		body:PivotTo(at * foot * CFrame.new(shake, hop, 0) * CFrame.Angles(-0.05 * pace, math.sin(step) * 0.08 * pace, sway) * foot:Inverse())
	end)
end

-- Does the marker of the task point at this thing already? Then its own sign only shows close by, where the marker is gone.
local function pointed(at: Vector3): boolean
	local text = Players.LocalPlayer:GetAttribute("TaskGoals")
	for _, goal in if type(text) == "string" then Http:JSONDecode(text) else {} do
		if (Vector3.new(goal.x, goal.y, goal.z) - at).Magnitude < 7 then
			return true
		end
	end
	return false
end

local function mark(part: Instance)
	if part:IsA("Model") and part:GetAttribute("Hunter") then
		meter(part)
		return
	end
	if not part:IsA("BasePart") or not part:GetAttribute("DepthLabel") then
		return
	end
	local tag, line = Sticker.sign(part, "WorkTag", part.Size.Y / 2 + 1.6, RunConfig.LabelReach.Work, "", Sticker.SUN, 17)
	local pinging = false
	local function reach()
		tag.AlwaysOnTop, tag.MaxDistance = pinging, if pinging then 2000 elseif pointed(part.Position) then 9 else RunConfig.LabelReach.Work
	end
	local link = Players.LocalPlayer:GetAttributeChangedSignal("TaskGoals"):Connect(reach)
	tag.Destroying:Connect(function()
		link:Disconnect()
	end)
	local function update()
		local title = part:GetAttribute("DepthLabel")
		tag.Enabled = title ~= nil
		line.set(title or "")
	end
	update()
	reach()
	part:GetAttributeChangedSignal("DepthLabel"):Connect(update)
	local function ping() -- for a moment it can be seen from everywhere, through walls too
		local left = ((part:GetAttribute("Ping") or 0) :: number) - workspace:GetServerTimeNow()
		if left > 0 then
			pinging = true
			reach()
			task.delay(left, function()
				if ((part:GetAttribute("Ping") or 0) :: number) <= workspace:GetServerTimeNow() then
					pinging = false
					reach()
				end
			end)
		end
	end
	part:GetAttributeChangedSignal("Ping"):Connect(ping)
	ping()
	if part.Name == "Intern" then
		task.defer(walk, part) -- once all of it is here
	elseif part.Name == "Decoy" then
		part:GetAttributeChangedSignal("Squeak"):Connect(function()
			Sfx.at(part.Position, "DuckQuack", 0.7, 125)
		end)
	end
end

-- As large as the rest of the HUD on this screen, and as far down. Tags of things in the world stay clear of it, see PromptController.
-- A film shows no numbers over heads.
if Players.LocalPlayer then
	Players.LocalPlayer:GetAttributeChangedSignal("GearFilm"):Connect(function()
		for _, bar in bars do
			bar.MaxDistance = if Players.LocalPlayer:GetAttribute("GearFilm") then 0.1 else 60
		end
	end)
end

function Controller.Board(gui: ScreenGui, name: string, across: UDim, down: number): Frame
	local item = Ui.make("Frame", { Name = name, AnchorPoint = Vector2.new(across.Scale, 0), Position = UDim2.new(across, UDim.new()), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, item)
	local scale = item:FindFirstChildOfClass("UIScale") :: UIScale
	local function place()
		item.Position = UDim2.new(across, UDim.new(0, down * scale.Scale))
	end
	scale:GetPropertyChangedSignal("Scale"):Connect(place)
	place()
	item:AddTag("HudBoard")
	return item
end

-- A little plate below the clock with one lamp for every trouble there is. Those that have struck are red.
local function alarms(holder: Frame, count: number): { any }
	local wide = 86 + count * 24
	holder.Size = UDim2.fromOffset(wide, 26)
	local plate = Hardware.pane(holder, 0, 0, wide, 26, 13)
	Kit.text(plate, "TROUBLE", 12, 0, 66, 26, 14, Kit.IVORY).ZIndex = 4
	local lamps = {}
	for i = 1, count do
		lamps[i] = Hardware.lamp(plate, UDim2.new(0, 72 + i * 24 - 10, 0.5, 0), 18)
	end
	return lamps
end

local alarm: Frame? = nil

-- Hangs the trouble level at this height, in pixels, and says how many it takes.
function Controller.Hang(top: number): number
	if not alarm or not alarm.Visible then
		return 0
	end
	alarm.Position = UDim2.new(Layer.across(alarm), UDim.new(0, top))
	return alarm.AbsoluteSize.Y * 1.3
end

-- The trouble level below the clock and the small print at the side. The lock and the hints are in the HUD.
function Controller.Attach(gui: ScreenGui)
	local most, lamps = 0, {} :: { any }
	local strip = Controller.Board(gui, "Trouble", UDim.new(0.5, 0), 98)
	strip.ZIndex = 0
	alarm = strip
	State.on({ "Trouble", "TroubleMost", "Phase" }, function()
		local n = State.get("Trouble")
		local count = if n ~= nil and State.get("Phase") == "Contract" then State.get("TroubleMost") or n else 0
		if count ~= most then
			most = count
			for _, old in strip:GetChildren() do
				if old:IsA("GuiObject") then
					old:Destroy()
				end
			end
			strip.Visible = count > 0
			lamps = if count > 0 then alarms(strip, count) else {}
		end
		for i, lamp in if most > 0 then lamps else {} do
			if i <= n then
				lamp.set(Kit.RED, "Bang")
			else
				lamp.set(Hardware.STEEL_LIGHT)
			end
		end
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
	local panel = Controller.Board(gui, "WorkOrder", UDim.new(1, -12), 72) -- below the gear
	local function toggle()
		folded = not folded
		Controller.Draw()
	end
	local push = Ui.make("TextButton", { Name = "SmallPrint", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 8 }, panel)
	push.Activated:Connect(toggle)
	local sheet: Frame? = nil
	function Controller.Draw()
		local phase, jobs = State.get("Phase"), State.list("SmallPrint")
		panel.Visible = jobs ~= nil and #jobs > 0 and (phase == "Travel" or phase == "Contract")
		if sheet then
			sheet:Destroy()
			sheet = nil
		end
		if not panel.Visible then
			return
		end
		local high = if folded then 30 else 34 + ROW * #jobs
		panel.Size = UDim2.fromOffset(WIDE, high)
		sheet = Ui.make("Frame", { Name = "Sheet", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, panel)
		local paper = Hardware.paper(sheet :: Frame, 0, 0, WIDE, high, 12)
		Hardware.clip(sheet :: Frame, WIDE * 0.68, 6, 36) -- beside the heading
		local done = 0
		for i, job in jobs do
			local good = not job.failed and job.have == job.need
			done += if good then 1 else 0
			if folded then
				continue
			end
			local y = 28 + (i - 1) * ROW
			local tick = Kit.box(paper, 11, y + 4, 15, 15, Hardware.INK, 5)
			tick.ZIndex = 4
			local inner = Kit.box(tick, 1.5, 1.5, 12, 12, if good then Kit.MINT elseif job.failed then Kit.RED else Kit.WHITE, 4)
			inner.ZIndex = 5
			if good or job.failed then
				Hardware.icon(inner, if good then "Tick" else "Cross", UDim2.fromScale(0.5, 0.5), 10, if good then Hardware.INK else Kit.WHITE)
			end
			local counts = job.need > 1 and not good and not job.failed
			local line = Kit.text(paper, Jobs.List[job.id].title, 33, y, WIDE - (if counts then 74 else 41), ROW, 14, if good or job.failed then Kit.SLATE else Hardware.INK, nil, Kit.BOLD)
			line.ZIndex = 5
			if counts then
				Kit.text(paper, `{job.have}/{job.need}`, WIDE - 42, y, 32, ROW, 14, Hardware.INK, Enum.TextXAlignment.Right, Kit.BOLD).ZIndex = 5
			end
		end
		Kit.text(paper, "SMALL PRINT", 12, 9, 110, 18, 15, Hardware.INK).ZIndex = 5
		Kit.text(paper, if folded then `{done}/{#jobs} +` else `{done}/{#jobs}`, WIDE - 62, 9, 52, 18, 13, Kit.SLATE, Enum.TextXAlignment.Right, Kit.BOLD).ZIndex = 5
	end
	State.on({ "SmallPrint", "Phase" }, Controller.Draw)
	Input.InputBegan:Connect(function(key, used)
		if not used and panel.Visible and (key.KeyCode == Keys.code("PadSide") or key.KeyCode == Keys.code("KeyPrint")) and not game:GetService("Players").LocalPlayer:GetAttribute("SettingsOpen") then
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
