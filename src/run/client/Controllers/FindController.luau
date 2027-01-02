--!strict
-- How the rare finds of a map look and sound: a light in front of them, a glint where something lies under the ground, and marks over
-- everything while a crystal ball or a radar works. FindService decides, Finds has the words. Nothing here changes the game.
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Client = script.Parent.Parent
local Finds = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Finds"))
local Fx = require(Client:WaitForChild("Fx"))
local Kit = require(Client:WaitForChild("Kit"))
local Props = require(Client:WaitForChild("Props"))
local RunText = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunText"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Ui = require(Client:WaitForChild("Ui"))
local Sticker = require(script.Parent.Parent:WaitForChild("Sticker"))

local FindController = {}

for id, line in Finds.Notices do -- the usual slip under the clock says them
	(RunText.Notices :: any)[id] = line
end

local GOLD, MINT, BLUE, RED = Color3.fromHex("FFCA38"), Color3.fromHex("4FD6A0"), Color3.fromHex("5CB4FF"), Color3.fromHex("FF5A4D")
local LIGHT = { Chest = GOLD, Feast = MINT, Way = MINT, Fortune = BLUE, Hush = BLUE, Lift = BLUE, Piano = BLUE } :: { [string]: Color3 }
local GLINT = { every = 3.4, far = 55 } -- seconds between two glints of something buried, and from how far they can be seen
local me = Players.LocalPlayer

-- What happens when it is used.
local function used(part: BasePart, act: string)
	local at = part.Position
	if act == "Chest" then
		Sfx.at(at, "ChestLoot", 0.8, 90)
		Fx.Sparkle(at)
	elseif act == "Dig" then
		Sfx.at(at, "SandDig", 0.7, 80)
		Sfx.at(at, "ChestLoot", 0.8, 90)
		Props.puffs(at, 4, 0.8)
		Fx.Sparkle(at + Vector3.yAxis)
	elseif act == "Feast" then
		Sfx.at(at, "SnackCrunch", 0.7, 60)
		Fx.Heal(at)
	elseif act == "Way" then
		Sfx.at(at, "PassageWhoosh", 0.6, 70)
		Fx.Step(at - Vector3.yAxis * 2, 0.4)
	else
		Sfx.at(at, "SurpriseChime", 0.6, 90, if act == "Hush" then 0.7 else 1)
		Fx.Sparkle(at)
	end
end

local function digging(part: BasePart)
	local prompt = part:WaitForChild("ProximityPrompt", 10) :: ProximityPrompt?
	if not prompt then
		return
	end
	local busy = 0
	prompt.PromptButtonHoldBegan:Connect(function()
		busy += 1
		local turn = busy
		while turn == busy and part.Parent and not part:GetAttribute("Gone") do
			Sfx.at(part.Position, "SandDig", 0.5, 50)
			Props.puffs(part.Position, 1, 0.5)
			task.wait(0.8)
		end
	end)
	prompt.PromptButtonHoldEnded:Connect(function()
		busy += 1
	end)
end

local function show(item: Instance)
	local part = item :: BasePart
	local row = Finds.Rows[part:GetAttribute("Find") :: any]
	if not row then
		return
	end
	part:GetAttributeChangedSignal("Did"):Connect(function()
		used(part, row.act)
	end)
	if row.act == "Dig" then
		task.spawn(digging, part)
		while part.Parent and not part:GetAttribute("Gone") do -- faint, and only for whoever looks closely
			if (workspace.CurrentCamera.CFrame.Position - part.Position).Magnitude < GLINT.far then
				Props.burst(part.Position, GOLD, if Ui.calm() then 1 else 2, 1)
			end
			task.wait(GLINT.every)
		end
		return
	end
	if row.act == "Whale" then -- it swims by, and nothing is here
		return
	end
	local lamp = Props.lamp(part, LIGHT[row.act] or MINT, 13, 0.9)
	local function light()
		lamp.Enabled = not part:GetAttribute("Gone") and not part:GetAttribute("Rest")
	end
	part:GetAttributeChangedSignal("Gone"):Connect(light)
	part:GetAttributeChangedSignal("Rest"):Connect(light)
	light()
end

-- The marks: a yellow diamond over the objective, a red circle with an exclamation mark over whatever hunts, a mint one with a dollar sign over the best find. Shape and sign tell them
-- apart without the colour.
type Mark = { part: Part, gui: BillboardGui, kind: string, goal: Vector3 }
local marks: { Mark } = {}

local function mark(kind: string, at: Vector3): Mark
	local part = Instance.new("Part")
	part.Name, part.Size, part.Transparency = "Reveal", Vector3.one * 0.2, 1
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
	part.Position = at
	local gui = Instance.new("BillboardGui")
	gui.Size, gui.AlwaysOnTop, gui.LightInfluence, gui.StudsOffset = UDim2.fromOffset(34, 34), true, 0, Vector3.new(0, 4, 0)
	local picture = if kind == "Goal" then "Arrow" elseif kind == "Best" then "Coin" else "Danger"
	if Sticker.known(picture) then
		Sticker.icon(gui, picture, UDim2.fromScale(0.5, 0.5), 34)
		gui.Parent, part.Parent = part, workspace
		return { part = part, gui = gui, kind = kind, goal = at }
	end
	local base = Ui.make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(22, 22), Rotation = if kind == "Goal" then 45 else 0, BackgroundColor3 = if kind == "Goal" then Kit.YELLOW elseif kind == "Best" then MINT else RED }, gui)
	Ui.make("UICorner", { CornerRadius = if kind == "Goal" then UDim.new(0, 4) else UDim.new(1, 0) }, base)
	Ui.make("UIStroke", { Color = Color3.fromHex("192438"), Thickness = 2.5 }, base)
	if kind ~= "Goal" then
		Ui.make("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = if kind == "Best" then "$" else "!", TextScaled = true, TextColor3 = if kind == "Best" then Color3.fromHex("192438") else Color3.new(1, 1, 1), FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold) }, base)
	end
	gui.Parent = part
	part.Parent = workspace
	return { part = part, gui = gui, kind = kind, goal = at }
end

FindController.Mark = mark -- for whoever else has something to show, see ZooController

local function clear()
	for _, one in marks do
		one.part:Destroy()
	end
	table.clear(marks)
end

local function reveal(map: Instance)
	local text = map:GetAttribute("Revealed")
	if type(text) ~= "string" then
		clear()
		return
	end
	local list = HttpService:JSONDecode(text)
	for i, one in list do
		local at = Vector3.new(one.x, one.y, one.z)
		if marks[i] and marks[i].kind == one.k then
			marks[i].goal = at
		else
			if marks[i] then
				marks[i].part:Destroy()
			end
			marks[i] = mark(one.k, at)
		end
	end
	for i = #marks, #list + 1, -1 do
		marks[i].part:Destroy()
		table.remove(marks, i)
	end
end

local function watch(map: Instance)
	if map.Name ~= "ContractMap" then
		return
	end
	map:GetAttributeChangedSignal("Revealed"):Connect(function()
		reveal(map)
	end)
	reveal(map)
end

function FindController.Start()
	workspace.ChildAdded:Connect(watch)
	workspace.ChildRemoved:Connect(function(map)
		if map.Name == "ContractMap" then
			clear()
		end
	end)
	local map = workspace:FindFirstChild("ContractMap")
	if map then
		watch(map)
	end
	CollectionService:GetInstanceAddedSignal("Find"):Connect(show)
	for _, part in CollectionService:GetTagged("Find") do
		task.spawn(show, part)
	end
	me:GetAttributeChangedSignal("Fed"):Connect(function()
		local root = me.Character and me.Character.PrimaryPart
		if root then
			Fx.Heal(root.Position)
		end
	end)
	RunService.PreRender:Connect(function(dt)
		for _, one in marks do -- the server says it twice a second, so they glide
			one.part.Position = one.part.Position:Lerp(one.goal, 1 - math.exp(-6 * dt))
		end
	end)
end

return FindController
