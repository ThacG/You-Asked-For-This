--!strict
-- Outdoors the capsule is seen from everywhere: a soft column of mint light over it, and a lamp on a mast that slowly breathes. It is made
-- here and not in the map, because parts of a map far away do not exist on a client.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Client = script.Parent.Parent
local Art = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Art"))
local Props = require(Client:WaitForChild("Props"))
local Settings = require(ReplicatedStorage.Common:WaitForChild("Settings"))
local Ui = require(Client:WaitForChild("Ui"))

local BeaconController = {}

local MINT, POLE = Color3.fromHex("4FD6A0"), Color3.fromHex("333B43")
local LOW, LAMP, HIGH = 22, 44, 280 -- studs over the capsule's floor: the roof, the lamp, and where the light ends
local BREATH = 4 -- seconds from bright to bright
local beam: Beam?, lamp: BasePart?, home: Instance?, map: Instance? = nil, nil, nil, nil

local function leave()
	if home then
		home:Destroy()
	end
	beam, lamp, home, map = nil, nil, nil, nil
end

local function light(new: Instance)
	local capsule: any = Workspace:FindFirstChild("Capsule")
	local floor = capsule and capsule:FindFirstChild("Room") and capsule.Room:FindFirstChild("Floor") :: BasePart?
	if not floor then
		return
	end
	leave()
	map = new
	local all = Instance.new("Folder")
	all.Name = "HomeLight"
	local mast = Props.plain(Vector3.new(0.5, LAMP - LOW, 0.5), POLE)
	mast.CFrame, mast.Parent = CFrame.new(floor.Position + Vector3.yAxis * (LAMP + LOW) / 2), all
	local bulb = Props.plain(Vector3.one * 3, MINT)
	bulb.Shape, bulb.Material = Enum.PartType.Ball, Enum.Material.Neon
	bulb.CFrame, bulb.Parent = CFrame.new(floor.Position + Vector3.yAxis * (LAMP + 1.5)), all
	local foot, top, ray = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Beam")
	foot.Position, top.Position = Vector3.yAxis * (LOW - LAMP), Vector3.yAxis * (HIGH - LAMP)
	foot.Parent, top.Parent = bulb, bulb
	ray.Attachment0, ray.Attachment1, ray.FaceCamera, ray.Segments, ray.Width0, ray.Width1 = foot, top, true, 1, 8, 15
	ray.Texture, ray.TextureMode, ray.TextureSpeed = Art.of("FxStreak.png"), Enum.TextureMode.Stretch, 0 -- its sides fade out
	ray.LightEmission, ray.LightInfluence, ray.Color, ray.Parent = 0.7, 0, ColorSequence.new(MINT), bulb
	all.Parent = Workspace
	beam, lamp, home = ray, bulb, all
end

local function glow()
	local ray, bulb = beam, lamp
	if not ray or not bulb then
		return
	end
	local me = Players.LocalPlayer
	local still = Ui.calm() or Settings.of(me, "NoFlash") == true
	local share = if still then 0.5 else 0.5 + 0.5 * math.cos(Workspace:GetServerTimeNow() % BREATH / BREATH * math.pi * 2)
	local fade = 0.66 - share * 0.16
	ray.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, fade), NumberSequenceKeypoint.new(0.6, fade + 0.1), NumberSequenceKeypoint.new(1, 1) })
	bulb.Color = MINT:Lerp(POLE, 0.45 - share * 0.45)
end

local function enter(new: Instance)
	if new.Name == "ContractMap" and new ~= map and new:GetAttribute("Open") == true then
		light(new)
	end
end

function BeaconController.Start()
	Workspace.ChildAdded:Connect(function(new)
		task.defer(enter, new) -- its attributes may come a moment later
	end)
	Workspace.ChildRemoved:Connect(function(old)
		if old == map then
			leave()
		end
	end)
	local now = Workspace:FindFirstChild("ContractMap")
	if now then
		enter(now)
	end
	local last = 0
	RunService.Heartbeat:Connect(function()
		if beam and os.clock() - last > 0.05 then -- slow enough that nobody sees the steps
			last = os.clock()
			glow()
		end
	end)
end

return BeaconController
