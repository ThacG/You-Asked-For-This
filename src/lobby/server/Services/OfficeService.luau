--!strict
-- The hall with the sixteen offices, far from the plaza in the same place. It hands the offices out, dresses them in what their owner
-- bought, takes people there and back, and looks after lifts, chairs and likes. The rules are in Offices and Likes.
-- What others see: the attributes Owner and Likes on workspace.OfficeHall.Office<n>, Level, Rank and Shown on the player, and To and Since
-- on the lifts. Without the model in the place nothing of this exists.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Art = require(ReplicatedStorage.Common.Art)
local Clock = require(ServerScriptService.Common.Clock)
local Extras = require(ServerScriptService.Common.Extras)
local Likes = require(ReplicatedStorage.Common.Likes)
local OfficeText = require(ReplicatedStorage.Lobby.OfficeText)
local Offices = require(ReplicatedStorage.Lobby.Offices)
local Perks = require(ServerScriptService.Common.Perks)
local Profile = require(ServerScriptService.Common.Profile)
local RoomService = require(script.Parent.RoomService)

local OfficeService = {}
local WORDS = OfficeText.Hall
local REACH, SLACK = 9, 6 -- studs at which a prompt shows, and how much further away the server still believes it
local STREAM = 5 -- seconds the far end may take to arrive

type Piece = { part: any, clear: number, solid: boolean }
type Room = {
	n: number, folder: any, stands: { [number]: { Piece } }, vacant: { any }, lights: { any },
	own: { [any]: { texture: string?, color: any, material: any } }, -- what the walls and the rest came with
	links: { RBXScriptConnection },
}
type Lift = { folder: any, car: any, low: any, high: any, home: any, up: boolean, since: number, keys: { { key: any, top: boolean, call: boolean } } }

local hall: any = nil
local plan = Offices.new()
local rooms: { Room } = {}
local lifts: { Lift } = {}
local door: any = nil -- the sign in the drawer
local asked: { [Player]: { number } } = {}
local moving: { [Player]: boolean } = {}
local liking: { [Player]: boolean } = {}

local function allowed(player: Player): boolean -- at most 6 requests in 4 seconds, whatever they are
	local list, now = asked[player] or {}, os.clock()
	asked[player] = list
	while list[1] and now - list[1] > 4 do
		table.remove(list, 1)
	end
	if #list >= 6 then
		return false
	end
	table.insert(list, now)
	return true
end

local function body(player: Player): (any, any, any) -- character, root and humanoid of somebody who stands on their feet
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if character and root and root:IsA("BasePart") and humanoid and humanoid.Health > 0 then
		return character, root, humanoid
	end
	return nil, nil, nil
end

local function near(player: Player, at: Vector3, reach: number): boolean
	local _, root = body(player)
	return root ~= nil and (root.Position - at).Magnitude <= reach + SLACK
end

local function tell(player: Player, what: string, more: any?)
	if player.Parent then
		(Perks.office():FindFirstChild("News") :: RemoteEvent):FireClient(player, "Hall", what, more)
	end
end

-- Moving people -------------------------------------------------------------------------------------------------------------------------
local function stuck(player: Player): string?
	local _, _, humanoid = body(player)
	if not humanoid then
		return "NoCharacter"
	elseif RoomService.Holds(player) then
		return "Aboard"
	elseif humanoid.SeatPart then -- a seated player would drag the seat along
		return "Seated"
	end
	return nil
end

-- spot: where the feet go and where they look. Several people who arrive together stand beside each other.
local function bring(player: Player, spot: CFrame): string?
	local why = stuck(player)
	if why then
		return why
	elseif moving[player] then
		return "Busy"
	end
	moving[player] = true
	pcall(function() -- the far end is not on their device yet
		player:RequestStreamAroundAsync(spot.Position, STREAM)
	end)
	moving[player] = nil
	why = stuck(player) -- a lot can happen while one waits
	if not player.Parent or why then
		return why or "Gone"
	end
	local character, root, humanoid = body(player)
	local up = (if type(humanoid.HipHeight) == "number" then humanoid.HipHeight else 2) + (if root.Size then root.Size.Y / 2 else 1) + 0.1
	local side = (player.UserId % 3 - 1) * 1.4
	character:PivotTo(spot * CFrame.new(side, up, 0))
	root.AssemblyLinearVelocity = Vector3.zero
	return nil
end

-- In front of the door in the drawer, with the back to it.
local function plaza(character: any): CFrame?
	if door then
		for _, x in { 6, -6, 0 } do
			local at = door.CFrame * Vector3.new(x, 0, 3)
			local params = RaycastParams.new()
			params.FilterType, params.FilterDescendantsInstances, params.RespectCanCollide = Enum.RaycastFilterType.Exclude, { character }, true
			local ground = workspace:Raycast(at + Vector3.yAxis * 2, -Vector3.yAxis * 30, params)
			if ground then
				local out = -door.CFrame.LookVector * Vector3.new(1, 0, 1)
				return CFrame.lookAlong(ground.Position, if out.Magnitude > 0.1 then out.Unit else Vector3.zAxis)
			end
		end
	end
	for _, item in workspace:GetDescendants() do
		if item:IsA("SpawnLocation") then
			return item.CFrame * CFrame.new(0, item.Size.Y / 2, 0)
		end
	end
	return nil
end

local function into(player: Player, n: number, mark: string): string?
	local spot = rooms[n].folder:FindFirstChild(mark)
	return if spot then bring(player, spot.CFrame) else "Closed"
end

-- Each returns why not, or nil.
local ACTIONS: { [string]: (Player, any) -> string? } = {
	Home = function(player)
		local n = Offices.of(plan, player.UserId)
		return if n then into(player, n, "Inside") else "NoOffice"
	end,
	Visit = function(player, userId)
		if type(userId) ~= "number" then
			return "Gone"
		end
		local n = Offices.of(plan, userId)
		if not n then
			return if Players:GetPlayerByUserId(userId) then "NoneThere" else "Gone"
		end
		return into(player, n, if userId == player.UserId then "Inside" else "Spawn")
	end,
	Leave = function(player)
		local _, root = body(player)
		if root and not Offices.inside(root.Position) then
			return nil -- on the plaza already
		end
		local spot = plaza(player.Character)
		return if spot then bring(player, spot) else "Failed"
	end,
}

local function onRequest(player: Player, action: any, more: any): any
	local act = if type(action) == "string" then ACTIONS[action] else nil
	if not act or not player.Parent then
		return { ok = false, reason = "Failed" }
	elseif not allowed(player) then
		return { ok = false, reason = "Busy" }
	end
	local ok, why = pcall(act, player, more)
	if not ok then
		warn("[OfficeService]", action, "failed:", why)
		moving[player] = nil
	end
	if not player.Parent then
		asked[player], moving[player] = nil, nil
	end
	return { ok = ok and why == nil, reason = if ok then why else "Failed" }
end

-- Dressing ------------------------------------------------------------------------------------------------------------------------------
local function parts(folder: any, name: string): { any }
	local list = {}
	for _, item in folder:GetChildren() do
		if item:IsA("BasePart") and (item.Name == name or item.Name == name .. "Glow" or item.Name == name .. "Tile") then
			table.insert(list, item)
		end
	end
	return list
end

local function paint(room: Room, part: any, item: any)
	if not part then
		return
	end
	local own = room.own[part]
	if not own then
		own = { texture = part.TextureID, color = part.Color, material = part.Material }
		room.own[part] = own
	end
	if not item then
		part.TextureID, part.Color, part.Material = own.texture, own.color, own.material
	elseif item.picture and Art.known(item.picture) then
		part.TextureID, part.Color, part.Material = Art.of(item.picture), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic
	else
		part.TextureID, part.Color, part.Material = "", Color3.fromHex(item.color), (Enum.Material :: any)[item.material or "SmoothPlastic"]
	end
end

local function dress(room: Room)
	local id = plan.owner[room.n]
	local owner = if id then Players:GetPlayerByUserId(id) else nil
	local function chosen(slot: string): any
		return if owner then Offices.look(slot, owner:GetAttribute("Equip" .. slot)) else nil
	end
	paint(room, room.folder:FindFirstChild("Wall"), chosen("OfficeWall"))
	paint(room, room.folder:FindFirstChild("Floor"), chosen("OfficeFloor"))
	paint(room, room.folder:FindFirstChild("Desk"), chosen("OfficeDesk"))
	local lamp = chosen("OfficeLamp")
	for _, light in room.lights do
		local own = room.own[light]
		light.Color = if lamp then Color3.fromHex(lamp.color) else own.color
		light.Enabled = owner ~= nil
	end
	for _, glow in parts(room.folder, "DeskLamp") do
		if glow.Name == "DeskLampGlow" then
			room.own[glow] = room.own[glow] or { texture = nil, color = glow.Color, material = glow.Material }
			glow.Color = if lamp then Color3.fromHex(lamp.color) else room.own[glow].color
			glow.Material = if owner then Enum.Material.Neon else Enum.Material.SmoothPlastic
		end
	end
	local stands = if owner then Offices.stands(owner:GetAttribute("Level")) else 0
	for n, pieces in room.stands do
		for _, piece in pieces do
			piece.part.Transparency = if n <= stands then piece.clear else 1
			piece.part.CanCollide = n <= stands and piece.solid
			piece.part.CanQuery = piece.part.CanCollide
		end
	end
	for _, note in room.vacant do
		note.Transparency = if owner then 1 else 0
	end
	Extras.call("Lobby", "Room", room.folder, owner)
end

local function count(room: Room)
	local id = plan.owner[room.n]
	local owner = if id then Players:GetPlayerByUserId(id) else nil
	room.folder:SetAttribute("Likes", if owner then Likes.clean(Perks.profile(owner).likes).n else nil)
end

local function settle(n: number) -- after the office got an owner or lost one
	local room = rooms[n]
	for _, link in room.links do
		link:Disconnect()
	end
	table.clear(room.links)
	local id = plan.owner[n]
	local owner = if id then Players:GetPlayerByUserId(id) else nil
	room.folder:SetAttribute("Owner", if owner then id else nil)
	dress(room)
	count(room)
	if owner then
		for _, name in { "Level", "EquipOfficeWall", "EquipOfficeFloor", "EquipOfficeDesk", "EquipOfficeLamp" } do
			table.insert(room.links, owner:GetAttributeChangedSignal(name):Connect(function()
				dress(room)
			end))
		end
		table.insert(room.links, owner:GetAttributeChangedSignal("ProfileReady"):Connect(function()
			dress(room)
			count(room)
		end))
	end
end

local function arrive(player: Player)
	local n = Offices.join(plan, player.UserId)
	if n then
		settle(n)
	end
end

local function depart(player: Player)
	asked[player], moving[player], liking[player] = nil, nil, nil
	local n, next_ = Offices.leave(plan, player.UserId)
	if n then
		settle(n)
		local heir = if next_ then Players:GetPlayerByUserId(next_) else nil
		if heir then
			tell(heir, "Moved", n)
		end
	end
end

-- Prompts -------------------------------------------------------------------------------------------------------------------------------
local function prompt(parent: any, name: string, act: string, object: string, reach: number?): any
	local new = Instance.new("ProximityPrompt") :: any
	new.Name, new.ActionText, new.ObjectText = name, act, object
	new.KeyboardKeyCode, new.GamepadKeyCode = Enum.KeyCode.E, Enum.KeyCode.ButtonX
	new.MaxActivationDistance, new.HoldDuration, new.RequiresLineOfSight = reach or REACH, 0, false
	new.Parent = parent
	return new
end

local function attachment(part: any, name: string, offset: CFrame): any
	local new = Instance.new("Attachment") :: any
	new.Name, new.CFrame, new.Parent = name, offset, part
	return new
end

local function like(player: Player, room: Room, at: Vector3)
	local owner = plan.owner[room.n]
	if not owner or liking[player] or not near(player, at, REACH) then
		return
	elseif not allowed(player) then
		tell(player, "Busy")
		return
	end
	liking[player] = true
	local ok, why, profile = pcall(Profile.like, owner, player.UserId, Clock.day())
	liking[player] = nil
	local host = Players:GetPlayerByUserId(owner)
	if not ok then
		warn("[OfficeService] a like was lost:", why)
		tell(player, "Failed")
	elseif why then
		tell(player, why)
	else
		if host then
			Perks.update(host, profile)
			tell(host, "Got", player.DisplayName)
			tell(player, "Thanks", host.DisplayName)
		end
		if plan.owner[room.n] == owner then
			count(room)
		end
	end
end

local function chair(room: Room)
	local stool = room.folder:FindFirstChild("Chair")
	local at = stool and stool:FindFirstChild("Sit")
	if not at then
		return
	end
	local seat = Instance.new("Seat") :: any
	seat.Name, seat.Size, seat.Transparency = "ChairSeat", Vector3.new(2, 0.4, 2), 1
	seat.Anchored, seat.CanCollide, seat.CanTouch, seat.CanQuery = true, false, false, false -- without a touch nobody sits down by accident
	seat.CFrame = stool.CFrame * at.CFrame * CFrame.Angles(0, math.pi, 0) * CFrame.new(0, -0.2, 0) -- a model looks along +Z, somebody who sits along -Z
	seat.Parent = room.folder
	local sit = prompt(attachment(seat, "Press", CFrame.new(0, 1.2, 0)), "Sit", WORDS.Sit, WORDS.SitAt, 6)
	sit.Triggered:Connect(function(player: Player)
		local _, _, humanoid = body(player)
		if not humanoid or humanoid.SeatPart or moving[player] or not near(player, seat.Position, 6) or not allowed(player) then
			return
		elseif seat.Occupant then
			tell(player, "Taken")
			return
		end
		seat:Sit(humanoid)
	end)
	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		sit.Enabled = seat.Occupant == nil
	end)
end

-- Lifts ---------------------------------------------------------------------------------------------------------------------------------
-- The server says where the car goes and since when, every device moves its own. So nobody is carried by somebody else's connection.
-- A bell works while the car is on the other floor, the button in the car while it stands on this one.
local function keys(lift: Lift)
	local rest = workspace:GetServerTimeNow() - lift.since >= Offices.Ride
	for _, one in lift.keys do
		one.key.Enabled = rest and one.call == (lift.up ~= one.top)
	end
end

local function ride(lift: Lift, up: boolean)
	local now = workspace:GetServerTimeNow()
	if lift.up == up or now - lift.since < Offices.Ride + 0.1 then
		return
	end
	lift.up, lift.since = up, now
	lift.folder:SetAttribute("Up", up)
	lift.folder:SetAttribute("Since", now)
	keys(lift)
	task.delay(Offices.Ride + 0.05, function()
		lift.car.CFrame = lift.home + Vector3.yAxis * (if up then lift.high.Position.Y - lift.low.Position.Y else 0)
		keys(lift)
	end)
end

local function startLift(folder: any)
	local car, low, high = folder:FindFirstChild("Car"), folder:FindFirstChild("Low"), folder:FindFirstChild("High")
	if not car or not low or not high then
		return
	end
	local lift: Lift = { folder = folder, car = car, low = low, high = high, home = car.CFrame, up = false, since = -100, keys = {} }
	table.insert(lifts, lift)
	folder:SetAttribute("Up", false)
	folder:SetAttribute("Since", 0)
	folder:SetAttribute("Home", car.CFrame)
	folder:SetAttribute("Rise", high.Position.Y - low.Position.Y)
	for _, top in { false, true } do
		local mark, bell = if top then high else low, folder:FindFirstChild(if top then "BellHigh" else "BellLow")
		if bell then
			local call = prompt(attachment(bell, "Call", CFrame.new(0, 3.4, 0)), "Call", WORDS.Call, WORDS.Lift, 7)
			table.insert(lift.keys, { key = call, top = top, call = true })
			call.Triggered:Connect(function(player: Player)
				if near(player, bell.Position + Vector3.yAxis * 3, 7) and allowed(player) then
					ride(lift, top)
				end
			end)
		end
		local go = prompt(attachment(mark, "Go", CFrame.new(0, 3.2, 0)), "Go", if top then WORDS.Down else WORDS.Up, WORDS.Lift, 4.5)
		table.insert(lift.keys, { key = go, top = top, call = false })
		go.Triggered:Connect(function(player: Player)
			if lift.up == top and near(player, mark.Position + Vector3.yAxis * 3, 4.5) and allowed(player) then
				ride(lift, not top)
			end
		end)
	end
	keys(lift)
end

local function startRoom(n: number, folder: any)
	local room: Room = { n = n, folder = folder, stands = {}, vacant = parts(folder, "Vacant"), lights = {}, own = {}, links = {} }
	for s = 1, Offices.Stands do
		local pieces = {}
		for _, part in parts(folder, "Stand" .. s) do
			table.insert(pieces, { part = part, clear = part.Transparency or 0, solid = part.CanCollide == true })
		end
		room.stands[s] = pieces
	end
	local bulb = folder:FindFirstChild("RoomLight")
	for _, light in if bulb then bulb:GetChildren() else {} do
		if light:IsA("PointLight") or light:IsA("SpotLight") then
			room.own[light] = { texture = nil, color = light.Color, material = nil }
			table.insert(room.lights, light)
		end
	end
	rooms[n] = room
	local stamp = folder:FindFirstChild("LikeSpot")
	local spot = stamp and stamp:FindFirstChild("Prompt")
	if spot then
		prompt(spot, "Like", WORDS.Like, WORDS.Number:format(n)).Triggered:Connect(function(player: Player)
			like(player, room, (stamp.CFrame * spot.CFrame).Position)
		end)
	end
	chair(room)
	dress(room)
end

function OfficeService.Init()
	hall = workspace:FindFirstChild("OfficeHall")
	if not hall then
		return
	end
	for n = 1, Offices.Count do
		local folder = hall:FindFirstChild("Office" .. n)
		if not folder then
			warn("[OfficeService] office", n, "is missing, so all of them stay shut")
			hall, rooms = nil, {}
			return
		end
		startRoom(n, folder)
	end
	for _, name in { "LiftL", "LiftR" } do
		local folder = hall:FindFirstChild(name)
		if folder then
			startLift(folder)
		end
	end
	-- Both doors only start the request on the device of whoever presses, see OfficeHallController.
	door = CollectionService:GetTagged("WorkScreen")[1]
	if door then
		prompt(attachment(door, "Enter", CFrame.new(0, -1, 2)), "OfficeEnter", WORDS.Enter, WORDS.EnterAt, 11)
	end
	local out = hall:FindFirstChild("Hall") and hall.Hall:FindFirstChild("Exit")
	if out then
		prompt(attachment(out, "Leave", CFrame.new(0, -0.5, 1.5)), "OfficeExit", WORDS.Exit, WORDS.ExitAt, 11)
	end
	local office = Perks.office()
	local remote = Instance.new("RemoteFunction")
	remote.Name = "Hall"
	remote.OnServerInvoke = onRequest
	remote.Parent = office
	office:SetAttribute("Hall", true)
end

function OfficeService.Start()
	if not hall then
		return
	end
	Players.PlayerAdded:Connect(arrive)
	Players.PlayerRemoving:Connect(depart)
	for _, player in Players:GetPlayers() do
		arrive(player)
	end
end

return OfficeService
