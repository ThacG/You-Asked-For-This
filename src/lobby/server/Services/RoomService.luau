--!strict
-- Owns the five rooms: who stands on each deck, the party rules, player requests and the launch.
-- Clients only see the attributes under ReplicatedStorage.RoomState. The rules themselves are in Party.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Party = require(script.Parent.Parent.Party)
local ReturnService = require(script.Parent.ReturnService)
local RoomConfig = require(ReplicatedStorage.Lobby.RoomConfig)
local TravelService = require(script.Parent.TravelService)

type Visit = { since: number, mustLeave: boolean, told: string? }
type Room = { id: number, deck: BasePart, capsule: PVInstance, value: Configuration, party: Party.Party, visits: { [Player]: Visit }, freeAt: number?, flying: boolean }

local RoomService = {}
local rooms: { Room } = {}
local folder: Folder
local request: RemoteEvent, notice: RemoteEvent
local EDGE = 1 -- studs a member may lean over the edge before counting as gone

local function find(id: number, tag: string): Instance?
	for _, item in CollectionService:GetTagged(RoomConfig.tag(id)) do
		if CollectionService:HasTag(item, tag) then
			return item
		end
	end
	return nil
end

local function onDeck(room: Room, player: Player): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not (root and root:IsA("BasePart") and humanoid and humanoid.Health > 0) then
		return false
	end
	local at = room.deck.CFrame:PointToObjectSpace(root.Position)
	local slack = if Party.has(room.party, player) then EDGE else 0
	local half = room.deck.Size / 2
	return math.abs(at.X) <= half.X + slack and math.abs(at.Z) <= half.Z + slack and at.Y > 0 and at.Y < RoomConfig.DeckReach
end

-- Friend answers. Roblox needs a moment to reply, so a missing answer means "ask again on the next pass".
type Answer = { friend: boolean?, untilTime: number }
local answers: { [string]: Answer | "asking" } = {}

local function askFriend(host: Player, guest: Player): (boolean, boolean?)
	local key = `{host.UserId}/{guest.UserId}`
	local known = answers[key]
	if known == "asking" then
		return false, nil
	elseif known and os.clock() < (known :: Answer).untilTime then
		return true, (known :: Answer).friend
	end
	answers[key] = "asking"
	task.spawn(function()
		local ok, friend = true, false
		if RunService:IsStudio() and guest.UserId <= 0 then -- simulated players have no friend list
			friend = folder:GetAttribute("DevEveryoneIsAFriend") == true
		else
			ok, friend = pcall(host.IsFriendsWithAsync, host, guest.UserId)
		end
		answers[key] = { friend = if ok then friend else nil, untilTime = os.clock() + (if ok then 30 else 5) }
	end)
	return false, nil
end

local function publish(room: Room)
	local party, value = room.party, room.value
	local ids = {}
	for _, player in party.members do
		table.insert(ids, tostring(player.UserId))
	end
	local host = party.host :: Player?
	value:SetAttribute("Max", party.max)
	value:SetAttribute("Access", party.access)
	value:SetAttribute("HostId", if host then host.UserId else nil)
	value:SetAttribute("HostName", if host then host.DisplayName else nil)
	value:SetAttribute("Members", table.concat(ids, ","))
	value:SetAttribute("EndsAt", party.endsAt)
	value:SetAttribute("Count", #party.members)
	value:SetAttribute("State", party.phase)
end

local function tell(player: Player, reason: string, room: Room)
	local host = room.party.host :: Player?
	notice:FireClient(player, reason, room.id, if host then host.DisplayName else nil)
end

-- Puts a player beside the deck, on the side away from the capsule. They must step off before joining again.
local function stepOff(room: Room, player: Player)
	local visit = room.visits[player]
	if visit then
		visit.mustLeave = true
	end
	local character = player.Character
	if not character or not onDeck(room, player) then
		return
	end
	local out = (room.deck.Position - room.capsule:GetPivot().Position) * Vector3.new(1, 0, 1)
	local at = room.deck.Position + out.Unit * (room.deck.Size.Z / 2 + 4)
	local params = RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { character }
	params.RespectCanCollide = true
	local ground = workspace:Raycast(at + Vector3.yAxis * 12, -Vector3.yAxis * 24, params)
	local floor = if ground then ground.Position else at
	character:PivotTo(CFrame.lookAlong(floor + Vector3.yAxis * 3.2, -out.Unit))
end

local function launch(room: Room)
	room.freeAt = workspace:GetServerTimeNow() + RoomConfig.LaunchTime
	local effects = ReplicatedStorage:FindFirstChild("FlareVFX")
	local runtime = effects and effects:FindFirstChild("Runtime")
	if runtime then
		local ok, problem = pcall(function()
			(require :: any)(runtime).cast("CapsuleLaunch", nil, room.capsule:GetPivot().Position, { casterCFrame = room.capsule:GetPivot() })
		end)
		if not ok then
			warn("[RoomService] launch effect failed:", problem)
		end
	end
	room.flying = true
	task.spawn(function()
		TravelService.Send(table.clone(room.party.members), room.id)
		room.flying = false
	end)
end

-- Whoever is still standing here did not get away. Tell them why, and offer the way back to a crew that did.
local function finish(room: Room)
	room.freeAt = nil
	local crew = room.party.members
	Party.reset(room.party)
	for _, player in crew do
		tell(player, if TravelService.IsStub then "TripMissing" else "TripFailed", room)
		task.spawn(ReturnService.Check, player)
		stepOff(room, player)
	end
end

local function roomOf(player: Player): Room?
	for _, room in rooms do
		if Party.has(room.party, player) then
			return room
		end
	end
	return nil
end

local function welcome(room: Room, player: Player, visit: Visit, now: number)
	if visit.mustLeave or roomOf(player) then
		return
	end
	local party = room.party
	local friend: boolean? = nil
	if party.phase == "Filling" and party.access == "Friends" and #party.members < party.max and not party.invited[player] then
		local known, answer = askFriend(party.host, player)
		if not known then
			return
		end
		friend = answer
	end
	local joined, reason = Party.enter(party, player, now, friend)
	if joined then
		visit.told = nil
	elseif reason ~= visit.told then -- say it once, and again only if the reason changes
		visit.told = reason
		tell(player, reason :: string, room)
	end
end

local function step(room: Room, now: number)
	local party = room.party
	for player in room.visits do
		if not onDeck(room, player) then
			room.visits[player] = nil
			if party.phase ~= "Launching" then
				Party.leave(party, player)
			end
		end
	end
	local host = party.host
	local event = Party.tick(party, now)
	if event == "expired" then
		tell(host, "Expired", room)
		stepOff(room, host)
	elseif event == "launch" then
		launch(room)
	elseif room.freeAt and now >= room.freeAt and not room.flying then
		finish(room)
	end
	local queue = {}
	for _, player in Players:GetPlayers() do
		if onDeck(room, player) then
			room.visits[player] = room.visits[player] or { since = now, mustLeave = false, told = nil }
			table.insert(queue, player)
		end
	end
	table.sort(queue, function(a, b) -- first on the deck, first served
		local x, y = room.visits[a].since, room.visits[b].since
		return if x == y then a.UserId < b.UserId else x < y
	end)
	for _, player in queue do
		if not Party.has(party, player) then
			welcome(room, player, room.visits[player], now)
		end
	end
	publish(room)
end

-- Requests: at most 6 in any 2 seconds. Anything else, or anything malformed, is ignored.
local recent: { [Player]: { number } } = {}

local function allowed(player: Player): boolean
	local list, now = recent[player] or {}, os.clock()
	recent[player] = list
	while list[1] and now - list[1] > 2 do
		table.remove(list, 1)
	end
	if #list >= 6 then
		return false
	end
	table.insert(list, now)
	return true
end

local function onRequest(player: Player, action: any, max: any, access: any)
	if not allowed(player) then
		return
	end
	local room = roomOf(player)
	if not room then
		return
	end
	local party, now = room.party, workspace:GetServerTimeNow()
	if action == "Create" then
		Party.create(party, player, max, access, now)
	elseif action == "Invite" and type(max) == "number" then
		local guest = Players:GetPlayerByUserId(max)
		if guest and not roomOf(guest) and Party.invite(party, player, guest) then
			tell(guest, "Invited", room)
		end
	elseif action == "Start" then
		Party.startNow(party, player, now)
	elseif action == "Leave" and (party.phase == "Setup" or party.phase == "Filling") then
		stepOff(room, player) -- first, while the deck still counts them as a member
		Party.leave(party, player)
	end
	publish(room)
end

function RoomService.Init()
	folder = Instance.new("Folder")
	folder.Name = "RoomState"
	request, notice = Instance.new("RemoteEvent"), Instance.new("RemoteEvent")
	request.Name, notice.Name = "Request", "Notice"
	request.Parent, notice.Parent = folder, folder
	for id in RoomConfig.Names do
		local deck, capsule = find(id, "BoardingDeck"), find(id, "Capsule")
		if deck and deck:IsA("BasePart") and capsule and capsule:IsA("PVInstance") then
			local value = Instance.new("Configuration")
			value.Name = RoomConfig.tag(id)
			value.Parent = folder
			local room: Room = { id = id, deck = deck, capsule = capsule, value = value, party = Party.new(RoomConfig), visits = {}, freeAt = nil, flying = false }
			publish(room)
			table.insert(rooms, room)
		else
			warn("[RoomService] room", id, "is missing its deck or capsule")
		end
	end
	folder.Parent = ReplicatedStorage
end

function RoomService.Start()
	request.OnServerEvent:Connect(onRequest)
	Players.PlayerRemoving:Connect(function(player)
		recent[player] = nil
		for _, room in rooms do
			room.visits[player] = nil
			room.party.invited[player] = nil
			if Party.leave(room.party, player) then
				publish(room)
			end
		end
		for key in answers do
			if key:find(tostring(player.UserId), 1, true) then
				answers[key] = nil
			end
		end
	end)
	while true do
		local now = workspace:GetServerTimeNow()
		for _, room in rooms do
			step(room, now)
		end
		task.wait(0.15)
	end
end

return RoomService
