--!strict
-- Music, room tone, the coffee and the launches. Launch sounds follow the same clock as the launch effect.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Lobby = ReplicatedStorage:WaitForChild("Lobby")
local RoomConfig = require(Lobby:WaitForChild("RoomConfig"))
local Art = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Art"))
local SoundIds = require(Lobby:WaitForChild("SoundIds"))
local Obey = require(script.Parent.Parent:WaitForChild("Obey"))
local Settings = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Settings"))

local SoundController = {}
local LEAD, IGNITION, LAND = 0.2, 2.7, 10.5 -- the same times as vfx/CapsuleLaunch

local function wire(from: Instance, to: Instance)
	local item = Instance.new("Wire")
	item.SourceInstance, item.TargetInstance = from, to
	item.Parent = from -- goes away together with a finished player
end

-- setting: the slider it listens to. Loops follow it while they play, a short sound keeps what it started with.
local function player(id: string, volume: number, parent: Instance, looping: boolean, setting: string?): AudioPlayer
	local item = Instance.new("AudioPlayer")
	local slider = setting or "Effects"
	local function level()
		item.Volume = volume * Settings.of(Players.LocalPlayer, slider) / 100
	end
	item.Looping = looping
	if looping then
		Obey.follow({ slider }, level)
	else
		level()
	end
	Art.hear(item, id, SoundIds.Folder)
	item.Parent = parent
	return item
end

local function emitter(part: BasePart, position: Vector3, reach: number): AudioEmitter
	local at = Instance.new("Attachment")
	at.Parent = part
	at.WorldPosition = position
	local item = Instance.new("AudioEmitter")
	item:SetDistanceAttenuation({ [0] = 1, [reach * 0.25] = 0.7, [reach] = 0 })
	item.Parent = at
	return item
end

local function play(id: string, volume: number, target: AudioEmitter, speed: number?)
	local item = player(id, volume, target, false)
	item.PlaybackSpeed = speed or 1
	wire(item, target)
	item.Ended:Once(function()
		item:Destroy()
	end)
	item:Play()
end

local function find(id: number, tag: string): Instance?
	for _, item in CollectionService:GetTagged(RoomConfig.tag(id)) do
		if CollectionService:HasTag(item, tag) then
			return item
		end
	end
	return nil
end

local function bindRoom(value: Instance)
	local id = tonumber(value.Name:match("%d+")) :: number
	local capsule, deck = find(id, "Capsule"), find(id, "BoardingDeck")
	if not (capsule and capsule:IsA("PVInstance") and deck and deck:IsA("BasePart")) then
		return
	end
	local pad = emitter(deck, deck.Position, 70)
	local pod = emitter(deck, capsule:GetPivot().Position + Vector3.yAxis * 8, 260)
	local last = value:GetAttribute("Count") or 0
	value:GetAttributeChangedSignal("Count"):Connect(function()
		local n = value:GetAttribute("Count") or 0
		if n > last then
			play(SoundIds.PadStep, 0.6, pad, 0.94 + 0.05 * n) -- a step up the scale for every person who joins
		end
		last = n
	end)
	value:GetAttributeChangedSignal("State"):Connect(function()
		if value:GetAttribute("State") ~= "Launching" then
			return
		end
		play(SoundIds.Acts[id], 0.9, pod)
		task.delay(LEAD + IGNITION - 0.05, play, SoundIds.Blast, 0.9, pod)
		task.delay(LEAD + LAND, play, SoundIds.PadStep, 0.8, pod, 0.5)
	end)
end

function SoundController.Start()
	local out = Instance.new("AudioDeviceOutput")
	out.Name, out.Parent = "LobbyOutput", SoundService
	for _, v in { { SoundIds.Music, 0.32, "Music" }, { SoundIds.Room, 0.22, "Effects" } } :: { { any } } do
		local item = player(v[1], v[2], out, true, v[3])
		wire(item, out)
		item:Play()
	end
	local function brew(item: Instance)
		if item:IsA("Model") then
			local part = item:FindFirstChildWhichIsA("BasePart")
			if part then
				local target = emitter(part, item:GetPivot() * Vector3.new(-9, 2, 15), 60)
				local pour = player(SoundIds.Waterfall, 0.55, target, true)
				wire(pour, target)
				pour:Play()
			end
		end
	end
	for _, item in CollectionService:GetTagged("LifeBrew") do
		brew(item)
	end
	CollectionService:GetInstanceAddedSignal("LifeBrew"):Connect(brew)
	local states = ReplicatedStorage:WaitForChild("RoomState")
	for _, value in states:GetChildren() do
		if value:IsA("Configuration") then -- the folder also holds the party requests
			task.spawn(bindRoom, value)
		end
	end
end

return SoundController
