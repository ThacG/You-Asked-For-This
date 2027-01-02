--!strict
-- Somebody with a body of their own, drawn where the server says they stand. The server only moves a part with the tag "Figure", a few times a
-- second, and every device walks the body there. Attributes of the part: Scale, Shade (a colour for all of it), Mood (a pose of BossBody), Talks, Looks (at whoever is nearest).
-- Models inside the part: "Plain" stands in for the body where its pieces are missing, and "Carries" goes along at its attribute At. Every part of
-- "Carries" says with its attribute Seat where it belongs in there, because a part may arrive long after the others have moved.
-- With the attribute Grip it goes along with the right fist of a body that has one, that far from it.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BossBody = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Client"):WaitForChild("BossBody")) :: any
local Steps = require(script.Parent.Parent:WaitForChild("Steps")) :: any
local Ui = require(script.Parent.Parent:WaitForChild("Ui")) :: any

local FigureController = {}
local LOOKS = 60 -- studs

type Figure = { part: BasePart, body: any, track: any, at: CFrame, hold: CFrame?, mood: string? }
local figures: { [Instance]: Figure } = {}

local function add(part: Instance)
	if part:IsA("BasePart") and not figures[part] then
		local home = Instance.new("Folder")
		home.Name, home.Parent = "Body", part
		figures[part] = { part = part, body = BossBody.new(home, part:GetAttribute("Scale") or 1, part:GetAttribute("Shade")), track = Steps.new((part :: BasePart).CFrame, os.clock()), at = part.CFrame, hold = nil, mood = nil }
	end
end

local function remove(part: Instance)
	local figure = figures[part]
	figures[part] = nil
	if figure and figure.body then
		figure.body.destroy()
	end
end

local function face(from: Vector3): Vector3?
	local best, near = nil :: Vector3?, LOOKS
	for _, player in Players:GetPlayers() do
		local head = player.Character and player.Character:FindFirstChild("Head") :: BasePart?
		local away = if head then (head.Position - from).Magnitude else math.huge
		if head and away < near then
			best, near = head.Position, away
		end
	end
	return best
end

function FigureController.Start()
	CollectionService:GetInstanceAddedSignal("Figure"):Connect(add)
	CollectionService:GetInstanceRemovedSignal("Figure"):Connect(remove)
	for _, part in CollectionService:GetTagged("Figure") do
		add(part)
	end
	RunService.PreRender:Connect(function(dt)
		for part, figure in figures do
			local goal = Steps.follow(figure.track, figure.part.CFrame, os.clock())
			local share = if (goal.Position - figure.at.Position).Magnitude > 30 then 1 else 1 - math.exp(-6 * dt) -- further than any step: there at once
			figure.at = figure.at:Lerp(goal, share)
			if figure.body then
				local mood = (part:GetAttribute("Mood") or "Rest") :: string
				if mood ~= figure.mood then
					figure.mood = mood
					figure.body.feel(mood)
				end
				figure.body.talk(part:GetAttribute("Talks") == true)
				figure.body.look(if part:GetAttribute("Looks") then face(figure.at.Position) else nil)
				figure.body.step(figure.at, dt, Ui.calm())
			end
			for _, item in part:GetChildren() do
				if item:IsA("Model") and item.Name == "Plain" then
					for _, piece in item:GetChildren() do
						if piece:IsA("BasePart") then
							piece.LocalTransparencyModifier = if figure.body then 1 else 0
						end
					end
				elseif item:IsA("Model") and item.Name == "Carries" then
					local at = item:GetAttribute("At")
					if typeof(at) == "CFrame" then
						figure.hold = (figure.hold or at):Lerp(at, 1 - math.exp(-5 * dt))
						local grip, fist = item:GetAttribute("Grip"), if figure.body then figure.body.hand() else nil
						if typeof(grip) == "CFrame" and fist then
							figure.hold = figure.at:ToObjectSpace(fist * grip)
						end
						for _, piece in item:GetChildren() do
							if piece:IsA("BasePart") then
								piece.CFrame = figure.at * (figure.hold :: CFrame) * ((piece:GetAttribute("Seat") or CFrame.identity) :: CFrame)
							end
						end
					end
				end
			end
		end
	end)
end

return FigureController
