--!strict
local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local Run = game:GetService("ReplicatedStorage"):WaitForChild("Run")
local Tools = require(Run:WaitForChild("Tools"))
local State = require(script.Parent.Parent:WaitForChild("State"))
local Kit = require(script.Parent.Parent:WaitForChild("Kit"))
local Sfx = require(script.Parent.Parent:WaitForChild("Sfx"))
local Fx = require(script.Parent.Parent:WaitForChild("Fx"))
local Controller = {}
local Config = require(Run:WaitForChild("RunConfig"))
local Pieces = require(Run:WaitForChild("DepthPieces"))
local Treasures = require(Run:WaitForChild("Treasures"))

-- Optional slot hooks for the new dock. Nil leaves the usual loot picture in charge.
function Controller.Picture(kind: string): BasePart?
	if not Treasures.Rows[kind] and kind:sub(1, 4) ~= "Tool" and kind:sub(1, 6) ~= "Trophy" then
		return nil
	end
	local row = Config.Loot[kind]
	return Pieces.make(kind, row.size, row.color)
end

function Controller.Caption(item: any): string?
	if item.kind:sub(1, 4) == "Tool" then
		return item.kind:sub(5)
	end
	return if item.points then `{item.value} pt` else nil
end
local me = Players.LocalPlayer
local use: TextButton
local aim: TextLabel

local function held(): any
	if State.get("Phase") ~= "Contract" or not me:GetAttribute("ToolReady") or me:GetAttribute("Carrying") then
		return nil
	end
	for _, item in State.items("Hand") do
		if item.slot == (me:GetAttribute("Slot") or 1) and item.kind == me:GetAttribute("Holding") and item.kind:sub(1, 4) == "Tool" then
			return item
		end
	end
	return nil
end

local function fire()
	local item, camera = held(), workspace.CurrentCamera
	if item and camera then
		local look = camera.CFrame.LookVector
		State.ask("UseTool", item.id, math.atan2(look.X, look.Z))
	end
end

function Controller.Draw()
	local item = held()
	local row = item and Tools.List[item.kind:sub(5)]
	local left = math.ceil((me:GetAttribute("ToolReady") or 0) - workspace:GetServerTimeNow())
	local uses = me:GetAttribute("ToolUses") or 0
	local pad = Input.PreferredInput == Enum.PreferredInput.Gamepad
	local base = use.Parent :: Frame
	base.Visible = row ~= nil
	aim.Visible = row ~= nil and row.source == "Net"
	if row then
		use.Text = if left > 0 then `Wait {left}s` else (if pad then "RT " else "USE ") .. (if uses > 0 then `×{uses}` else "FLASH")
	end
end

function Controller.Start(gui: ScreenGui, standalone: boolean?)
	use = Kit.button(gui, "USE", 0, 0, 116, 52, Kit.YELLOW, Kit.CHARCOAL, 17, fire)
	local base = use.Parent :: Frame
	base.AnchorPoint, base.Position = Vector2.new(1, 0.5), UDim2.new(1, -12, 0.55, 0)
	aim = Kit.text(gui, "+\nAIM NET", 0, 0, 92, 48, 18, Kit.IVORY, Enum.TextXAlignment.Center)
	aim.AnchorPoint, aim.Position = Vector2.new(0.5, 0.25), UDim2.fromScale(0.5, 0.5)
	local stroke = Instance.new("UIStroke")
	stroke.Color, stroke.Thickness, stroke.Parent = Kit.CHARCOAL, 2, aim
	Controller.Draw()
	if standalone then
		task.spawn(function()
			while gui.Parent do
				Controller.Draw()
				task.wait(0.1)
			end
		end)
	end
	Input.InputBegan:Connect(function(input, processed)
		if not processed and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2) then
			fire()
		end
	end)
	me:GetAttributeChangedSignal("ToolReady"):Connect(function()
		local item = held()
		local root = me.Character and me.Character.PrimaryPart
		if root and item and (me:GetAttribute("ToolReady") or 0) > workspace:GetServerTimeNow() then
			local loud = item.kind == "ToolCrackers"
			if loud or item.kind == "ToolCamera" then
				Fx.Sparkle(root.Position + root.CFrame.LookVector * 3)
			end
			Sfx.at(root.Position, if loud then "SmashCans" else "ProblemSwap", 0.55, 60)
		end
	end)
end
return Controller
