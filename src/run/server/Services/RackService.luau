--!strict
-- The tools of the task: a rack in the capsule, and what the tool does in somebody's hand. Who has which one is decided in Rack, what
-- each is good for in shared/Tools and Objectives/Rules. The player attribute Kit says what somebody borrowed. StorageService shows it in
-- their hand while its pocket is in use, otherwise it hangs from their belt. It takes up one pocket, is never sold, and is gone with the
-- contract. The six tools against trouble are in ToolService, which passes on what comes from here.
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local CreatureService = require(script.Parent.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local LootArt = require(ReplicatedStorage.Run.LootArt)
local ObjectiveService = require(script.Parent.ObjectiveService)
local Photos = require(ReplicatedStorage.Run.Photos)
local Pieces = require(ReplicatedStorage.Run.DepthPieces)
local Rack = require(script.Parent.Parent.Rack)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local StateService = require(script.Parent.StateService)
local StorageService = require(script.Parent.StorageService)
local Tally = require(script.Parent.Parent.Tally)
local Tools = require(ReplicatedStorage.Run.Tools)
local World = require(script.Parent.DepthWorld)

local RackService = {}

local REACH = 11 -- a little more than the prompts, to forgive lag
local STAND, SIZE = CFrame.new(-6, 0, -6.5), Vector3.new(3.4, 2.2, 0.8) -- under the contract board, clear of the seat beside it
local FRAME = CFrame.new(-10.85, 8.4, 0.1) * CFrame.Angles(0, -math.pi / 2, 0) -- on the wall over the second seat, facing the room
local FULL = { live = true, open = true, deadline = math.huge }

local rack: Rack.Rack = { name = nil, units = {} }
local bodies: { [number]: BasePart } = {} -- on the rack and on the floor
local belts: { [Player]: BasePart } = {}
local covers: { [Player]: BasePart } = {}
local last: { [Player]: CFrame } = {}
local stand: BasePart?
local best = -1 -- the score of the picture that hangs in the capsule
local pictures, used, before = 0, 0, 0

local function hook(number: number): CFrame
	local size, spot = LootArt.size("Tool" .. (rack.name or "Camera")), CapsuleService.Origin * STAND * CFrame.new((number - 1.5) * 1.7, 0, 0)
	if size.Z > 2 then -- long ones lean against the front, or they would stick in the wall
		return spot * CFrame.new(0, size.Z / 2, SIZE.Z / 2 + size.Y / 2 + 0.1) * CFrame.Angles(math.pi / 2, 0, 0)
	end
	return spot * CFrame.new(0, SIZE.Y + size.Y / 2, 0)
end

local function mine(player: Player): Rack.Unit?
	return Rack.of(rack, player)
end

local function show(unit: Rack.Unit)
	local old = bodies[unit.id]
	if old then
		old:Destroy()
		bodies[unit.id] = nil
	end
	if not rack.name or (unit.place ~= "Rack" and unit.place ~= "Floor") then
		return
	end
	local body = LootArt.make("Tool" .. rack.name)
	body:PivotTo(if unit.place == "Rack" then hook(unit.id) else unit.at)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText, prompt.ActionText = Tools.List[rack.name].name, "Take"
	prompt.MaxActivationDistance, prompt.HoldDuration, prompt.RequiresLineOfSight = 8, 0, false
	prompt.Triggered:Connect(function(player)
		if bodies[unit.id] == body then
			RackService.Take(player, unit.id)
		end
	end)
	prompt.Parent = body
	body.Parent = if unit.place == "Rack" then CapsuleService.Parts().model else workspace:FindFirstChild("ContractMap") or workspace
	bodies[unit.id] = body
end

-- Is one of the six tools out of their pocket in their hand?
local function armed(player: Player): boolean
	local item = StorageService.Held(player)
	return item ~= nil and item.kind:sub(1, 4) == "Tool"
end

local function strip(list: { [Player]: BasePart }, player: Player)
	if list[player] then
		list[player]:Destroy()
		list[player] = nil
	end
end

-- Everything a player shows of what they borrowed.
local function wear(player: Player)
	local unit = mine(player)
	local name = if unit then rack.name else nil
	if player:GetAttribute("Kit") ~= name then
		player:SetAttribute("Kit", name)
		StorageService.Refresh(player)
	end
	if not armed(player) then -- a tool out of a cabinet is in the hand, so the button shows that one, see ToolService
		player:SetAttribute("ToolReady", if unit then unit.tool.ready else nil)
		player:SetAttribute("ToolUses", if unit then math.ceil(unit.tool.left) else nil)
	end
	player:SetAttribute("ToolOn", if unit and unit.on then true else nil)
	ObjectiveService.Gear(player.UserId, name, unit ~= nil and unit.on)
	local root = Body.root(player)
	local belt = belts[player]
	if belt and (not name or not root or belt.Parent ~= player.Character or player:GetAttribute("Holding") == "Tool" .. name) then
		strip(belts, player)
	elseif not belt and name and root and player:GetAttribute("Holding") ~= "Tool" .. name then
		local body = LootArt.make("Tool" .. name)
		local weld = Instance.new("Weld")
		body.Name = "Belt"
		weld.Part0, weld.Part1, weld.C0 = root, body, CFrame.new(1.15, -0.9, 0.3) * CFrame.Angles(math.rad(-80), 0, 0)
		weld.Parent = body
		body.Anchored, body.Parent = false, player.Character
		belts[player] = body
	end
end

-- The cover lies over the parcel while it is on.
local function drape(player: Player)
	local unit = mine(player)
	local parcel = if unit and unit.on then ObjectiveService.Parcel(player) else nil
	local cover = covers[player]
	if cover and (not parcel or cover.Parent ~= parcel) then
		strip(covers, player)
	elseif parcel and not cover then
		local body = Pieces.make("ToolCoverOn", parcel.Size + Vector3.one * 0.25, Color3.fromHex(Tools.List.Cover.color :: string))
		local weld = Instance.new("Weld")
		body.CFrame = parcel.CFrame
		weld.Part0, weld.Part1, weld.Parent = parcel, body, body
		body.Anchored, body.Parent = false, parcel
		covers[player] = body
	end
end

-- They let go of it. Aboard it is back on the rack at once.
local function let(player: Player, at: CFrame?)
	local unit = Rack.leave(rack, player, at ~= nil and CapsuleService.Contains(at.Position), workspace:GetServerTimeNow(), at and CFrame.new(at.Position + Vector3.yAxis * (LootArt.height("Tool" .. (rack.name or "Camera")) / 2 - 2.9)) * at.Rotation)
	if unit then
		strip(belts, player)
		strip(covers, player)
		show(unit)
		if player.Parent == Players then
			StorageService.Release(player)
			wear(player)
		end
	end
end

function RackService.Unload()
	for _, body in bodies do
		body:Destroy()
	end
	table.clear(bodies)
	for _, list in { belts, covers } do
		for player in list do
			strip(list, player)
		end
	end
	table.clear(last)
	if stand then
		stand:Destroy()
		stand = nil
	end
	rack = { name = nil, units = {} }
	for _, player in Players:GetPlayers() do
		if player:GetAttribute("Kit") then
			player:SetAttribute("Kit", nil)
			StorageService.Release(player)
			for _, name in { "ToolReady", "ToolUses", "ToolOn", "Signal" } do
				player:SetAttribute(name, nil)
			end
		end
	end
end

-- While the capsule is on its way.
function RackService.Load(task: string)
	RackService.Unload()
	best, before = -1, 0
	if World.dev("Rack") == "Off" then
		return
	end
	rack = Rack.new(task, math.clamp(#Players:GetPlayers(), 1, RunConfig.MaxCrew))
	if not rack.name then
		return
	end
	local shelf = Pieces.make("ToolRack", SIZE, Color3.fromHex("5B6472"))
	shelf:PivotTo(CapsuleService.Origin * STAND * CFrame.new(0, SIZE.Y / 2, 0))
	shelf.Parent = CapsuleService.Parts().model
	stand = shelf
	for _, unit in rack.units do
		show(unit)
	end
end

function RackService.Take(player: Player, id: number)
	local phase, body = World.Phase(), bodies[id]
	if (phase ~= "Travel" and phase ~= "Contract") or not World.Member(player) or not body or not Body.near(player, body.Position, REACH) then
		return
	end
	if not mine(player) and not StorageService.Reserve(player) then
		StateService.Tell(player, "HandsFull")
		return
	end
	local ok, why = Rack.take(rack, id, player)
	if ok then
		show(rack.units[id])
		wear(player)
	elseif why then
		StateService.Tell(player, why)
	end
end

-- Only what is really in the hand. False when that is something else.
function RackService.PutDown(player: Player): boolean
	local root = Body.root(player)
	if not root or not mine(player) or player:GetAttribute("Holding") ~= "Tool" .. (rack.name or "") then
		return false
	end
	let(player, root.CFrame * CFrame.new(0, 0, -1.5))
	return true
end

-- Everybody hears it, see ToolController.
local function heard(player: Player, name: string)
	used += 1
	player:SetAttribute("ToolUsed", `{name} {used}`)
	Tally.add(player, "Tool")
end

-- A net that hangs over somebody for so long, from the top of them down. Also for the one out of a cabinet, see ToolService.
-- high: where its middle is, seen from the middle of the body.
function RackService.Drape(body: BasePart, wide: number, tall: number, high: number, seconds: number)
	local cast, weld = Pieces.make("ToolNetCast", Vector3.new(wide, tall, wide), Color3.fromHex("65F5BE")), Instance.new("Weld")
	cast.CFrame, cast.Anchored = body.CFrame * CFrame.new(0, high, 0), false
	weld.Part0, weld.Part1, weld.C0, weld.Parent = body, cast, CFrame.new(0, high, 0), cast
	cast.Parent = body
	Debris:AddItem(cast, seconds)
end

local function net(player: Player, root: BasePart, aim: Vector3): boolean
	local row, look = Tools.List.Net, CreatureService.Look()
	local x, z = Floor.map(root.Position)
	if not look or ObjectiveService.Id() ~= "Catch" then
		return false
	end
	local range = math.sqrt((look.x - x) ^ 2 + (look.z - z) ^ 2)
	local at = CapsuleService.Threshold:PointToWorldSpace(Vector3.new(-look.x, 0, look.z)) - CapsuleService.Threshold:PointToWorldSpace(Vector3.new(-x, 0, z))
	if not Tools.aim("Net", range, if range > 0.1 then (at * Vector3.new(1, 0, 1)).Unit:Dot(aim) else 1) or not CreatureService.Sees({ x = x, z = z }) then
		return false
	end
	local model = CreatureService.Slow(row.hold)
	local body = model and model.PrimaryPart
	if not body then
		return false
	end
	RackService.Drape(body, 4, 1, 1.4, row.hold)
	return true
end

-- One monster in front of them runs off, whoever is nearest.
local function horn(player: Player, root: BasePart, aim: Vector3): boolean
	local close, near = nil, math.huge
	for _, one in CreatureService.Subjects() do
		local at = one.model:GetPivot().Position
		local way = (at - root.Position) * Vector3.new(1, 0, 1)
		local range = way.Magnitude
		if one.model:GetAttribute("Hunter") and math.abs(at.Y - root.Position.Y) < 10 and range < near and Tools.aim("Horn", range, if range > 0.1 then way.Unit:Dot(aim) else 1) then
			close, near = one, range
		end
	end
	CreatureService.Noise("Clatter", root.Position, Tools.HornNoise)
	if close then
		CreatureService.Apply(close, player, "Horn", Tools.List.Horn.hold, aim)
	end
	return close ~= nil
end

-- The request came through ToolService. yaw: where they look. field: how much the lens takes in, only for the camera.
function RackService.Use(player: Player, yaw: any, field: any)
	local unit, root = mine(player), Body.root(player)
	local name = rack.name
	if not unit or not name or not root or not World.ready(FULL, player) or type(yaw) ~= "number" or not (math.abs(yaw) <= math.pi) or not Tools.active(name) then
		return
	end
	local inHand = player:GetAttribute("Holding") == "Tool" .. name
	if not inHand and not (name == "Cover" and player:GetAttribute("Carrying")) then
		return
	end
	local now, aim = workspace:GetServerTimeNow(), Vector3.new(math.sin(yaw), 0, math.cos(yaw))
	if name == "Cover" then -- on and off again, it only counts the seconds it is on
		if now < unit.tool.ready or not (unit.on or (unit.tool.left > 0 and ObjectiveService.Parcel(player))) then
			return
		end
		unit.on, unit.tool.ready = not unit.on, now + Tools.List.Cover.wait
		drape(player)
	elseif CapsuleService.Contains(root.Position) and name ~= "Camera" or not Tools.use(unit.tool, now) then
		return
	elseif name == "Camera" then
		ObjectiveService.Shoot(player, aim, Photos.field(field))
	elseif name == "Whistle" then
		ObjectiveService.Whistle(player)
	elseif name == "Net" then
		StateService.Tell(player, if net(player, root, aim) then "Netted" else "NetMissed")
	elseif name == "Horn" and not horn(player, root, aim) then
		StateService.Tell(player, "HornMissed")
	end
	heard(player, name)
	wear(player)
end

-- Ten times a second while a contract is open.
function RackService.Step(now: number)
	if not rack.name then
		return
	end
	local dt = if before > 0 then math.clamp(now - before, 0, 0.5) else 0
	before = now
	if Rack.grow(rack, math.clamp(#Players:GetPlayers(), 1, RunConfig.MaxCrew)) then -- a third one came late
		show(rack.units[#rack.units])
	end
	for _, unit in rack.units do
		local player = unit.by :: Player?
		if not player then
			continue
		end
		local root = Body.root(player)
		if not root or player.Parent ~= Players or not World.Member(player) then -- down, or gone from the game
			let(player, last[player])
			continue
		end
		last[player] = root.CFrame
		if Rack.run(unit, dt) then
			StateService.Tell(player, "CoverWorn")
		elseif unit.on and not ObjectiveService.Parcel(player) then
			unit.on = false
		end
		drape(player)
		wear(player)
		local signal = if rack.name == "Detector" and player:GetAttribute("Holding") == "ToolDetector" then ObjectiveService.Signal(player) else nil
		if player:GetAttribute("Signal") ~= signal then
			player:SetAttribute("Signal", signal)
		end
	end
	for _, unit in Rack.step(rack, now) do
		show(unit)
	end
end

-- The best picture of a contract hangs over the second seat, until a later contract brings a new one. Every client draws it itself.
local function hang(shot: ObjectiveService.Shot)
	if shot.score <= best then
		return
	end
	best = shot.score
	pictures += 1
	local model = CapsuleService.Parts().model
	local frame = model:FindFirstChild("PhotoFrame") :: BasePart?
	if not frame then
		local folder = ReplicatedStorage:FindFirstChild("DepthPieces")
		local size = Vector3.new(3.4, 2.6, 0.2)
		local new = if folder and folder:FindFirstChild("PhotoFrame") then Pieces.make("PhotoFrame", size, Color3.fromHex("20262D")) else Instance.new("Part")
		new.Name, new.Size, new.Color, new.Anchored = "PhotoFrame", size, Color3.fromHex("20262D"), true
		new.CanCollide, new.CanTouch, new.CanQuery = false, false, false
		new:PivotTo(CapsuleService.Origin * FRAME)
		new.Parent = model
		frame = new
	end
	local board = frame :: BasePart
	for key, value in { Eye = shot.eye, At = shot.at, Kind = shot.kind, Scale = shot.scale, Field = shot.field, By = shot.by.UserId, Name = shot.by.DisplayName, Score = shot.score, Snap = shot.n } :: { [string]: any } do
		board:SetAttribute(key, value)
	end
	board:SetAttribute("Shot", pictures) -- last, because clients wait for this one
end

function RackService.Start()
	ObjectiveService.Pictured = hang
	Players.PlayerRemoving:Connect(function(player)
		if mine(player) then
			let(player, last[player])
		end
		belts[player], covers[player], last[player] = nil, nil, nil
	end)
end

function RackService.Look(): Rack.Rack -- for tests
	return rack
end

return RackService
