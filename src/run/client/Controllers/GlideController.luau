--!strict
-- What the server moves a little at a time glides on your screen: the doors of the capsule, platforms that sink, monsters, moving walls of the story.
-- The server writes 10 to 30 positions a second, and a part jumps from one to the next. Here every part with the tag "Glide" is drawn between
-- the last positions that arrived, a moment late, see Steps. Both ends stay exactly what the server said. Tag a part with "Glide" and it is smooth.
-- A part with the tag "Trip" has a way that is known from its first moment, so it is drawn exactly where it is right now, see Trip.
-- With the attribute Around, a UserId, a part is where that person is: a soap bubble with somebody in it.
-- What follows a rule of its own, such as a ride, does not belong here: its controller places it itself before the camera moves.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Steps = require(script.Parent.Parent:WaitForChild("Steps")) :: any
local Trip = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Trip")) :: any

type One = { track: any, shown: CFrame }

local GlideController = {}
local all: { [BasePart]: One } = {}
local trips: { [BasePart]: boolean } = {}

-- It is no longer moved from here. What the server said last counts, not how far the picture had got.
local function let(part: BasePart, one: One)
	local words = one.track.words
	local last = words[#words]
	if last and part.CFrame == one.shown and (part.Anchored or part.AssemblyRootPart == part) then
		part.CFrame = last.cframe
	end
	Steps.forget(one.track, part.CFrame)
	one.shown = part.CFrame
end

local function glide(part: BasePart, one: One, now: number)
	if not part.Anchored then -- in somebody's arms, or on its own feet
		if #one.track.words > 0 then
			let(part, one)
		end
		one.shown = part.CFrame
		return
	end
	local around = part:GetAttribute("Around")
	local who = if type(around) == "number" then Players:GetPlayerByUserId(around) else nil
	local root = who and who.Character and who.Character.PrimaryPart
	if root then
		Steps.forget(one.track, root.CFrame)
		part.CFrame = part.CFrame.Rotation + root.Position
		one.shown = part.CFrame
		return
	end
	local said = part.CFrame
	if said ~= one.shown then -- not from here, so the server has spoken
		Steps.hear(one.track, said, one.shown, now)
	end
	local at = Steps.at(one.track, now)
	if at and said ~= at then
		part.CFrame = at
	end
	one.shown = part.CFrame
end

local function step()
	local now, clock = os.clock(), workspace:GetServerTimeNow()
	for part, one in all do
		if not trips[part] then
			glide(part, one, now)
		end
	end
	for part in trips do
		local who = if part.Name == "HumanoidRootPart" then Players:GetPlayerFromCharacter(part.Parent :: any) else nil
		if part.Anchored and not (who and who:GetAttribute("LunchBy")) then -- time stands still for somebody in a lunch break
			local at = Trip.of(part, clock)
			if at and part.CFrame ~= at then
				part.CFrame = at
			end
		end
		local one = all[part]
		if one then
			Steps.forget(one.track, part.CFrame)
			one.shown = part.CFrame
		end
	end
end

local function tagged(tag: string, come: (BasePart) -> (), go: (BasePart) -> ())
	CollectionService:GetInstanceAddedSignal(tag):Connect(function(item)
		if item:IsA("BasePart") then
			come(item)
		end
	end)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(go :: any)
	for _, item in CollectionService:GetTagged(tag) do
		if item:IsA("BasePart") then
			come(item)
		end
	end
end

function GlideController.Start()
	tagged("Glide", function(part)
		all[part] = all[part] or { track = Steps.new(part.CFrame, os.clock()), shown = part.CFrame }
	end, function(part)
		local one = all[part]
		all[part] = nil
		if one and part:IsDescendantOf(workspace) then
			let(part, one)
		end
	end)
	tagged(Trip.Tag, function(part)
		trips[part] = true
	end, function(part)
		trips[part] = nil
	end)
	RunService:BindToRenderStep("Glide", Enum.RenderPriority.Camera.Value - 6, step) -- before whoever rides on it, and before the camera
	RunService.Stepped:Connect(step) -- and before physics, so that nobody stands on a place it has already left
end

return GlideController
