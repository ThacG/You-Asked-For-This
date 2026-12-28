--!strict
-- Owns the five rooms: who stands on each deck and whether a capsule may launch.
-- Host choice, player limits, friends-only rooms and the teleport are not built yet.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local RoomConfig = require(ReplicatedStorage.Lobby.RoomConfig)

type Room = { id: number, deck: BasePart, capsule: PVInstance, value: Configuration, state: RoomConfig.RoomState }

local RoomService = {}
local rooms: { Room } = {}

local function find(id: number, tag: string): Instance?
	for _, item in CollectionService:GetTagged(RoomConfig.tag(id)) do
		if CollectionService:HasTag(item, tag) then
			return item
		end
	end
	return nil
end

local function setState(room: Room, state: RoomConfig.RoomState)
	room.state = state
	room.value:SetAttribute("State", state)
end

local function riders(room: Room): { Player }
	local found = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if root and root:IsA("BasePart") and humanoid and humanoid.Health > 0 then
			local at = room.deck.CFrame:PointToObjectSpace(root.Position)
			local half = room.deck.Size / 2
			if math.abs(at.X) <= half.X and math.abs(at.Z) <= half.Z and at.Y > 0 and at.Y < RoomConfig.DeckReach then
				table.insert(found, player)
			end
		end
	end
	return found
end

local function launch(room: Room, player: Player)
	if room.state ~= "Filling" or not table.find(riders(room), player) then
		return
	end
	setState(room, "Sealing")
	task.wait(RoomConfig.SealTime)
	if #riders(room) == 0 then -- everyone stepped off while the door was closing
		setState(room, "Open")
		return
	end
	setState(room, "Launching")
	local effects = ReplicatedStorage:FindFirstChild("FlareVFX")
	local runtime = effects and effects:FindFirstChild("Runtime")
	if runtime then
		local ok, problem = pcall(function()
			(require :: any)(runtime).cast("PodLaunch", nil, room.capsule:GetPivot().Position, { casterCFrame = room.capsule:GetPivot() })
		end)
		if not ok then
			warn("[RoomService] launch effect failed:", problem)
		end
	end
	task.wait(RoomConfig.LaunchTime)
	setState(room, "Open")
end

local function addPrompt(room: Room)
	local post = Instance.new("Attachment")
	post.Name = "LaunchPoint"
	local console = find(room.id, "Console")
	post.Position = if console and console:IsA("PVInstance") then room.deck.CFrame:PointToObjectSpace(console:GetPivot().Position) else Vector3.new(0, 4, 0)
	post.Parent = room.deck
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText, prompt.ObjectText = "Test launch", RoomConfig.Names[room.id]
	prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 0.4, 18, false -- reaches the far corner of the deck
	prompt.Enabled = false
	prompt.Parent = post
	room.value:GetAttributeChangedSignal("State"):Connect(function()
		prompt.Enabled = room.state == "Filling"
	end)
	prompt.Triggered:Connect(function(player)
		launch(room, player)
	end)
end

function RoomService.Init()
	local folder = Instance.new("Folder")
	folder.Name = "RoomState"
	for id in RoomConfig.Names do
		local deck, capsule = find(id, "BoardingDeck"), find(id, "Capsule")
		if deck and deck:IsA("BasePart") and capsule and capsule:IsA("PVInstance") then
			local value = Instance.new("Configuration")
			value.Name = RoomConfig.tag(id)
			value.Parent = folder
			local room: Room = { id = id, deck = deck, capsule = capsule, value = value, state = "Open" }
			setState(room, "Open")
			value:SetAttribute("Count", 0)
			table.insert(rooms, room)
			if RunService:IsStudio() then
				addPrompt(room)
			end
		else
			warn("[RoomService] room", id, "is missing its deck or capsule")
		end
	end
	folder.Parent = ReplicatedStorage
end

function RoomService.Start()
	while true do
		for _, room in rooms do
			local count = math.min(#riders(room), RoomConfig.MaxPlayers)
			room.value:SetAttribute("Count", count)
			if room.state == "Open" and count > 0 then
				setState(room, "Filling")
			elseif room.state == "Filling" and count == 0 then
				setState(room, "Open")
			end
		end
		task.wait(0.25)
	end
end

return RoomService
