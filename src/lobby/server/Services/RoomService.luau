--!strict
-- Owns the five rooms: who stands on each deck, the party rules, player requests and the launch.
-- Every deck has invisible walls. Whoever touches them from outside joins and is put inside, whoever is not let in stays outside, and
-- the only way out is the LEAVE button (Thac, 1 January 2027).
-- Clients only see the attributes under ReplicatedStorage.RoomState. The rules themselves are in Party.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Chapters = require(game:GetService("ServerScriptService").Common.Chapters)
local Extras = require(game:GetService("ServerScriptService").Common.Extras)
local Invites = require(script.Parent.Parent.Invites)
local Party = require(script.Parent.Parent.Party)
local Perks = require(game:GetService("ServerScriptService").Common.Perks)
local ReturnService = require(script.Parent.ReturnService)
local RoomConfig = require(ReplicatedStorage.Lobby.RoomConfig)
local Settings = require(ReplicatedStorage.Common.Settings)
local TravelService = require(script.Parent.TravelService)

type Visit = { since: number, mustLeave: boolean, told: string?, settling: number? } -- settling: brought here just now, so their own computer may still be catching up
type Room = { id: number, deck: BasePart, capsule: PVInstance, value: Configuration, party: Party.Party, visits: { [Player]: Visit }, freeAt: number?, flying: boolean }

local RoomService = {}
local rooms: { Room } = {}
local folder: Folder
local request: RemoteEvent, notice: RemoteEvent, cards: RemoteEvent, shelf: RemoteEvent
local book = Invites.new()
local EDGE = 1 -- studs a member may lean over the edge before counting as outside
local WALL = 1 -- how thick the invisible walls are
local TOUCH = WALL + 1.6 -- the middle of a body that touches a wall from outside is this close to the deck
local SETTLE = 1 -- seconds until the computer of somebody who was moved has surely caught up

local function roomOfId(id: number): Room
	for _, room in rooms do
		if room.id == id then
			return room
		end
	end
	error(`there is no room {id}`)
end

local function find(id: number, tag: string): Instance?
	for _, item in CollectionService:GetTagged(RoomConfig.tag(id)) do
		if CollectionService:HasTag(item, tag) then
			return item
		end
	end
	return nil
end

local function alive(player: Player): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return if root and root:IsA("BasePart") and humanoid and humanoid.Health > 0 then root else nil
end

local function within(room: Room, player: Player, slack: number): boolean
	local root = alive(player)
	if not root then
		return false
	end
	local at, half = room.deck.CFrame:PointToObjectSpace(root.Position), room.deck.Size / 2
	return math.abs(at.X) <= half.X + slack and math.abs(at.Z) <= half.Z + slack and at.Y > 0 and at.Y < RoomConfig.DeckReach
end

local function onDeck(room: Room, player: Player): boolean
	return within(room, player, if Party.has(room.party, player) then EDGE else 0)
end

local function fence(deck: BasePart)
	local high, half = RoomConfig.DeckReach, deck.Size / 2
	for _, way in { Vector3.xAxis, -Vector3.xAxis, Vector3.zAxis, -Vector3.zAxis } do
		local wall = Instance.new("Part")
		wall.Name, wall.Anchored, wall.Transparency = "DeckWall", true, 1
		wall.CanQuery, wall.CanTouch, wall.CastShadow = false, false, false
		wall.Size = if way.X ~= 0 then Vector3.new(WALL, high, deck.Size.Z + WALL * 2) else Vector3.new(deck.Size.X + WALL * 2, high, WALL)
		wall.CFrame = deck.CFrame * CFrame.new(way * (half + Vector3.one * WALL / 2) + Vector3.yAxis * (half.Y + high / 2))
		wall.Parent = deck
	end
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
	value:SetAttribute("Mode", party.mode)
	value:SetAttribute("Daily", party.daily or nil)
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

-- Puts a player beside the deck, on the side away from the capsule. They must walk up to it again before they can join again.
local function stepOff(room: Room, player: Player)
	local now = workspace:GetServerTimeNow()
	room.visits[player] = { since = now, mustLeave = true, told = nil, settling = now + SETTLE }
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

-- Where this player may begin a chapter of the story, or nothing: see Chapters. wanted: what their screen asked for.
local function chapter(player: Player, wanted: any): { n: number, k: number }?
	if not Chapters.ready(RunService:IsStudio()) then
		return nil
	end
	return Chapters.start(Chapters.clean((Perks.profile(player) :: any).story), wanted)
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
	Extras.call("Lobby", "Launch", room.capsule, table.clone(room.party.members))
	task.spawn(function()
		local party = room.party -- whoever is the host now: with a new one it is a chapter that they have opened
		local story = if party.mode == "Story" then chapter(party.host, party.story) else nil
		TravelService.Send(table.clone(party.members), room.id, party.daily, if party.mode == "Story" and not story then "Endless" else party.mode, story)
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

-- Is somebody in a party right now? Then nothing else may send them away.
function RoomService.Busy(player: Player): boolean
	return roomOf(player) ~= nil
end

-- Is somebody in a crew, or on a deck or about to be taken onto one? Then nothing else may move them.
function RoomService.Holds(player: Player): boolean
	if roomOf(player) then
		return true
	end
	for _, room in rooms do
		if within(room, player, TOUCH) then
			return true
		end
	end
	return false
end

-- Invitations. The rules are in Invites, this part knows the rooms and moves people. To the guest go "Ask" with a card and "Close", to
-- the host goes "State" with what became of it.
local function say(host: Player, guest: Player, state: string, more: any?)
	if host.Parent then
		cards:FireClient(host, "State", guest.UserId, state, more)
	end
end

local function close(invite: Invites.Invite, now: number, how: string)
	if not Invites.close(book, invite, now, how) then
		return
	end
	local party, other = roomOfId(invite.room).party, false
	for _, card in book.open do -- the host has changed, and the new one asked as well
		other = other or (card.guest == invite.guest and card.party == invite.party and card.room == invite.room)
	end
	if how ~= "Joined" and not other and party.serial == invite.party then
		Party.uninvite(party, invite.guest)
	end
	if invite.guest.Parent then
		cards:FireClient(invite.guest, "Close", invite.id, how)
	end
	say(invite.host, invite.guest, if how == "Full" or how == "Aboard" then "Gone" else how, if how == "Declined" or how == "Expired" or how == "Gone" then now + book.rules.Rest else nil)
end

local function lookAtInvites(now: number)
	for _, due in Invites.due(book, now, function(invite)
		local party = roomOfId(invite.room).party
		if Party.has(party, invite.guest) then
			return "Joined" -- they simply walked in
		elseif party.serial ~= invite.party or party.phase ~= "Filling" then
			return "Gone"
		elseif roomOf(invite.guest) then
			return "Aboard"
		end
		return if #party.members >= party.max then "Full" else nil
	end) do
		close(due.invite, now, due.how)
	end
end

-- Yields while Roblox looks up a friendship, so everything is checked again afterwards.
local function invite(room: Room, host: Player, guest: Player)
	local party, serial = room.party, room.party.serial
	local wish = Settings.of(guest, "Invites")
	local friend: boolean? = nil
	if wish == "Friends" then
		local limit, known = os.clock() + 6, false
		repeat
			known, friend = askFriend(host, guest)
			if not known then
				task.wait(0.2)
			end
		until known or os.clock() > limit
	end
	local now = workspace:GetServerTimeNow()
	if not host.Parent or not guest.Parent then
		return
	elseif party.serial ~= serial or party.phase ~= "Filling" or party.host ~= host then
		say(host, guest, "Refused", "NotNow")
		return
	elseif #party.members >= party.max then
		say(host, guest, "Refused", "Full")
		return
	end
	local card, reason, rest = Invites.ask(book, now, host, guest, room.id, serial, Settings.of(guest, "Invites"), friend, roomOf(guest) ~= nil)
	if not card then
		cards:FireClient(host, "State", guest.UserId, "Refused", reason, rest)
		return
	end
	Party.invite(party, host, guest)
	say(host, guest, "Open", card.endsAt)
	cards:FireClient(guest, "Ask", {
		id = card.id, from = host.DisplayName, fromId = host.UserId, room = room.id, capsule = RoomConfig.Names[room.id], access = party.access, members = #party.members, max = party.max, endsAt = card.endsAt,
	})
end

-- Onto the free half of the deck, where the normal rule of standing on it holds. near: just through the wall they touched instead.
local function bring(room: Room, player: Player, near: boolean?): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not root or not humanoid or humanoid.Health <= 0 then
		return false
	end
	if humanoid.SeatPart then -- a seated player would drag the seat along
		humanoid.Sit = false
		for _, weld in humanoid.SeatPart:GetChildren() do
			if weld.Name == "SeatWeld" then
				weld:Destroy()
			end
		end
	end
	local deck, place = room.deck, #room.party.members -- everybody a little further round the middle
	if (root.Position - deck.Position).Magnitude > 300 then -- out of an office: start sending them the workshop at once
		task.spawn(pcall, player.RequestStreamAroundAsync, player, deck.Position, 5)
	end
	local reach = math.min(deck.Size.X, deck.Size.Z) * 0.28
	local at = deck.CFrame * Vector3.new(math.cos(place * 1.9) * reach, deck.Size.Y / 2 + 3.2, math.sin(place * 1.9) * reach)
	if near then
		local from, half = deck.CFrame:PointToObjectSpace(root.Position), deck.Size / 2
		local inside = Vector3.new(math.clamp(from.X, 1.6 - half.X, half.X - 1.6), math.max(from.Y, half.Y + 3), math.clamp(from.Z, 1.6 - half.Z, half.Z - 1.6))
		character:PivotTo(character:GetPivot() + (deck.CFrame * inside - root.Position))
		return onDeck(room, player)
	end
	local face = (room.capsule:GetPivot().Position - deck.Position) * Vector3.new(1, 0, 1)
	character:PivotTo(CFrame.lookAlong(at, if face.Magnitude > 0.1 then face.Unit else Vector3.zAxis))
	return onDeck(room, player)
end

local function answer(player: Player, id: any, yes: any)
	local now = workspace:GetServerTimeNow()
	local card = Invites.find(book, now, id, player)
	if not card or type(yes) ~= "boolean" then
		if type(id) == "number" then
			cards:FireClient(player, "Close", id, "Gone") -- a card that nobody took away
		end
		return
	elseif not yes then
		close(card, now, "Declined")
		return
	end
	lookAtInvites(now) -- full, left or started meanwhile?
	if not table.find(book.open, card) then
		return
	end
	local room = roomOfId(card.room)
	local root = player.Character and player.Character.PrimaryPart
	local before = root and root.CFrame
	if not bring(room, player) then
		cards:FireClient(player, "Sorry", id, "NoCharacter")
		return
	end
	local joined, reason = Party.enter(room.party, player, now, nil)
	if joined then
		for _, other in rooms do
			other.visits[player] = nil
		end
		room.visits[player] = { since = now, mustLeave = false, told = nil, settling = now + SETTLE }
		close(card, now, "Joined")
		publish(room)
	else -- cannot happen after the look above, but nobody may end up on a deck without a reason
		if before and player.Character then
			player.Character:PivotTo(before)
		end
		close(card, now, if reason == "Full" then "Full" else "Gone")
	end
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
		visit.told, visit.settling = nil, now + SETTLE
		bring(room, player, true)
	elseif reason ~= visit.told then -- say it once, and again only if the reason changes
		visit.told = reason
		tell(player, reason :: string, room)
	end
end

local function step(room: Room, now: number)
	local party = room.party
	for player, visit in table.clone(room.visits) do
		if not Party.has(party, player) and now >= (visit.settling or 0) and not within(room, player, TOUCH) then
			room.visits[player] = nil
		end
	end
	for _, player in if party.phase == "Launching" then {} else table.clone(party.members) do
		local visit = room.visits[player]
		if onDeck(room, player) or (visit and now < (visit.settling or 0) and alive(player)) then
			continue
		elseif alive(player) then -- thrown out by something: only the button lets you go
			room.visits[player] = { since = if visit then visit.since else now, mustLeave = false, told = nil, settling = now + SETTLE }
			bring(room, player)
		else
			room.visits[player] = nil
			Party.leave(party, player)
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
		if within(room, player, TOUCH) then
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
			local visit = room.visits[player]
			welcome(room, player, visit, now)
			if not Party.has(party, player) and onDeck(room, player) and now >= (visit.settling or 0) then
				stepOff(room, player) -- nobody is shut in without a seat
			end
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

local function onRequest(player: Player, action: any, max: any, access: any, daily: any, mode: any, wanted: any)
	if not allowed(player) then
		return
	end
	local room = roomOf(player)
	if action == "Daily" and not room then -- from the screen of the day: onto the first capsule nobody uses. Standing there makes them the host
		for _, free in rooms do
			if free.party.phase == "Open" and not free.flying and not free.freeAt and next(free.visits) == nil and bring(free, player) then
				return
			end
		end
		tell(player, "AllBusy", rooms[1])
		return
	end
	if not room then
		return
	end
	local party, now = room.party, workspace:GetServerTimeNow()
	if action == "Create" then
		local story = if mode == "Story" then chapter(player, wanted) else nil
		Party.create(party, player, max, access, now, daily, mode, RunService:IsStudio(), if story then story.n else nil)
	elseif action == "Invite" and type(max) == "number" then
		local guest = Players:GetPlayerByUserId(max)
		if not guest or guest == player then
			cards:FireClient(player, "State", max, "Gone")
		elseif party.phase ~= "Filling" or party.host ~= player then
			say(player, guest, "Refused", "NotNow")
		else
			invite(room, player, guest)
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
	request, notice, cards = Instance.new("RemoteEvent"), Instance.new("RemoteEvent"), Instance.new("RemoteEvent")
	request.Name, notice.Name, cards.Name = "Request", "Notice", "Invite"
	request.Parent, notice.Parent, cards.Parent = folder, folder, folder
	shelf = Instance.new("RemoteEvent") -- the chapters somebody has opened, only to them and only when they ask
	shelf.Name, shelf.Parent = "Chapters", folder
	folder:SetAttribute("Story", Chapters.ready(RunService:IsStudio()) or nil)
	for id in RoomConfig.Names do
		local deck, capsule = find(id, "BoardingDeck"), find(id, "Capsule")
		if deck and deck:IsA("BasePart") and capsule and capsule:IsA("PVInstance") then
			local value = Instance.new("Configuration")
			value.Name = RoomConfig.tag(id)
			value.Parent = folder
			local room: Room = { id = id, deck = deck, capsule = capsule, value = value, party = Party.new(RoomConfig), visits = {}, freeAt = nil, flying = false }
			fence(deck)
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
	shelf.OnServerEvent:Connect(function(player: Player)
		if Chapters.ready(RunService:IsStudio()) and allowed(player) then
			local progress = Chapters.clean((Perks.profile(player) :: any).story)
			shelf:FireClient(player, Chapters.shelf(progress), Chapters.newest(progress))
		end
	end)
	cards.OnServerEvent:Connect(function(player: Player, action: any, id: any, yes: any)
		if action == "Answer" and allowed(player) then
			answer(player, id, yes)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		recent[player] = nil
		for _, card in Invites.forget(book, player) do
			if card.guest == player then
				say(card.host, player, "Gone")
			else
				local room = roomOfId(card.room)
				if room.party.serial == card.party then
					Party.uninvite(room.party, card.guest)
				end
				cards:FireClient(card.guest, "Close", card.id, "Gone")
			end
		end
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
		lookAtInvites(now)
		task.wait(0.15)
	end
end

return RoomService
