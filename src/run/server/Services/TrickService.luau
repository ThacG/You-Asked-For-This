--!strict
-- What a target does that no other one does: burns your hands, blinds you, steals from you, breaks into three. The numbers are in
-- Tricks. Habits that are only a way of running are in Creatures/Pets. The looks are in TrickController.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local CreatureService = require(script.Parent.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local Giant = require(script.Parent.Parent.Creatures.Giant)
local Grid = require(script.Parent.Parent.Creatures.Grid)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local StateService = require(script.Parent.StateService)
local StorageService = require(script.Parent.StorageService)
local StrikeService = require(script.Parent.StrikeService)
local Tricks = require(ReplicatedStorage.Run.Tricks)

local TrickService = {}

-- Set by ContractService: who, how much health, the notice, and which way it throws them. True when it happened.
TrickService.Hit = nil :: ((Player, number, string, Vector3?) -> boolean)?
TrickService.Drop = nil :: ((Player) -> ())? -- lets go of it
TrickService.Throw = nil :: ((Player, Vector3) -> ())? -- lets go of it, and it lands over there

type Mess = { part: BasePart, kind: string, x: number, z: number, radius: number, over: number }
type Job = {
	row: Tricks.Trick, name: string, map: any, model: Model, worth: number, messes: { Mess }, random: Random, mode: string,
	at: { x: number, z: number }, readyAt: number, busy: { [Player]: number }, -- readyAt: when it can do it again. busy: who cannot grab it yet
	count: number, ran: number, held: { [Player]: number }, warned: boolean, loot: number?, last: number,
}
type Near = { player: Player, root: BasePart, x: number, z: number, far: number }
local job: Job?

local function toMap(position: Vector3): (number, number)
	local at = CapsuleService.Threshold:PointToObjectSpace(position)
	return -at.X, at.Z
end

local function world(now: Job, x: number, z: number): Vector3
	return now.map.place(Vector3.new(x, 0, z)).Position
end

local function outside(x: number, z: number): { Near }
	local list = {}
	for _, player in Players:GetPlayers() do
		local root = Body.root(player)
		if root and not CapsuleService.Contains(root.Position) then
			local px, pz = toMap(root.Position)
			table.insert(list, { player = player, root = root, x = px, z = pz, far = math.sqrt((px - x) ^ 2 + (pz - z) ^ 2) })
		end
	end
	return list
end

local function low(near: Near): boolean -- its feet touch the floor
	local humanoid = Body.humanoid(near.player)
	return near.root.Position.Y - Floor.at(near.root.Position) < (if humanoid then humanoid.HipHeight + near.root.Size.Y / 2 else 3) + 1.2
end

-- Something on the floor. Clients draw it, and never right in front of the doors.
local function mess(now: Job, kind: string, x: number, z: number, radius: number, lasts: number)
	if not Giant.safe(x, z, radius) then
		return
	end
	local part = Instance.new("Part")
	part.Name, part.Size, part.Transparency = "Mess", Vector3.new(radius * 2, 0.1, radius * 2), 1
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
	part.CFrame = CFrame.new(world(now, x, z))
	part:SetAttribute("Radius", radius)
	part:SetAttribute("Lasts", lasts)
	part:SetAttribute("Kind", kind) -- last, because clients wait for this one
	part.Parent = now.map.folder
	table.insert(now.messes, { part = part, kind = kind, x = x, z = z, radius = radius, over = workspace:GetServerTimeNow() + lasts })
end

function TrickService.Unload()
	for _, player in Players:GetPlayers() do
		player:SetAttribute("Pace", nil)
	end
	CreatureService.Peace, CreatureService.Greedy, CreatureService.Hush = 0, false, nil
	job = nil
end

function TrickService.Load(map: any, target: string, model: Model, seed: number, depth: number)
	TrickService.Unload()
	local row = Tricks.List[target]
	job = {
		row = row, name = target, map = map, model = model, worth = RunConfig.depth(depth).reward, messes = {}, random = Random.new(seed + 71), mode = "", at = { x = 0, z = 0 }, readyAt = 0, busy = {},
		count = 0, ran = 0, held = {}, warned = false, loot = nil, last = workspace:GetServerTimeNow(),
	}
	CreatureService.Greedy = row.trick == "Eats"
	CreatureService.Peace = if row.trick == "Calm" then row.near else 0
end

-- What it does while it is free. at: where it is. began: this is the first moment of a new mood.
local loose: { [string]: (Job, number, any, boolean) -> () } = {}
local carried: { [string]: (Job, number, Player, BasePart, number) -> () } = {} -- while somebody holds it. The last number: seconds since the last time
local always: { [string]: (Job, number, boolean) -> () } = {} -- whatever happens to it. True while somebody holds it.
local grab: { [string]: (Job, number, Player, BasePart) -> boolean } = {} -- the first catch. False when it gets away with it.

-- True each time it has run this far since the last time.
local function every(now: Job, look: any, far: number): boolean
	if look.mode == "Run" and math.sqrt((look.x - now.at.x) ^ 2 + (look.z - now.at.z) ^ 2) > far then
		now.at = { x = look.x, z = look.z }
		return true
	end
	return false
end

local function spawn(now: Job, kind: string, value: number, x: number, z: number)
	StorageService.Spawn(kind, math.floor(value * now.worth + 0.5), CFrame.new(world(now, x, z) + Vector3.yAxis * (StorageService.High(kind) / 2 - 0.05)) * CFrame.Angles(0, now.random:NextNumber(0, 6.28), 0))
end

function loose.Eggs(now, _, look, began) -- every fright costs it an egg
	if began and look.mode == "Startle" and now.count < now.row.most then
		now.count += 1
		spawn(now, "Egg", now.row.value, look.x, look.z)
	end
end

function loose.Cash(now, clock, look)
	if look.mode == "Run" and clock >= now.readyAt and now.count < now.row.most then
		now.readyAt, now.count = clock + now.row.every, now.count + 1
		spawn(now, "Cash", now.row.value, look.x, look.z)
	end
end

function always.Guard(now, clock)
	local x, z = toMap((now.model.PrimaryPart :: BasePart).Position)
	if clock < now.readyAt or z < 0 then
		return
	end
	for _, hunter in CreatureService.Hunters() do
		if math.sqrt((hunter.x - x) ^ 2 + (hunter.z - z) ^ 2) < now.row.near then
			now.readyAt = clock + now.row.every
			CreatureService.Say("Warn")
			return
		end
	end
end

function grab.Kick(now, _, player, root)
	local look = CreatureService.Look()
	local x, z = toMap(root.Position)
	if not look or not Tricks.behind(look.mind.yaw, x - look.x, z - look.z) then
		return true
	end
	local away = Vector3.new(root.Position.X, 0, root.Position.Z) - world(now, look.x, look.z) * Vector3.new(1, 0, 1)
	if TrickService.Hit then
		TrickService.Hit(player, now.row.hurts, "Kicked", if away.Magnitude > 0.1 then away.Unit else root.CFrame.LookVector)
	end
	CreatureService.Escape("Yell")
	return false
end

local function giveBack(now: Job, x: number, z: number)
	if now.loot then
		StorageService.Return(now.loot, world(now, x, z))
		now.loot = nil
		now.model:SetAttribute("Loot", nil)
	end
end

function loose.Steals(now, clock, look)
	if look.mode == "Tired" then
		giveBack(now, look.x, look.z)
	elseif not now.loot and clock >= now.readyAt then
		for _, near in outside(look.x, look.z) do
			if near.far < now.row.near and look.mode ~= "Tired" and not near.player:GetAttribute("Carrying") then
				local id, kind = StorageService.Steal(near.player)
				if id then
					now.loot, now.readyAt = id, clock + now.row.every
					now.model:SetAttribute("Loot", kind)
					CreatureService.Escape("Mine")
					StateService.Tell(near.player, "Stolen")
					return
				end
			end
		end
	end
end
function grab.Steals(now)
	local look = CreatureService.Look()
	giveBack(now, look.x, look.z)
	return true
end

local function elsewhere(now: Job, clock: number, loud: number)
	if clock < now.readyAt then
		return
	end
	now.readyAt = clock + now.row.every + now.random:NextNumber(0, 2)
	local x, z = toMap((now.model.PrimaryPart :: BasePart).Position)
	for _ = 1, 12 do
		local spot = now.map.loot[now.random:NextInteger(1, #now.map.loot)]
		local far = math.sqrt((spot.X - x) ^ 2 + (spot.Z - z) ^ 2)
		if far > 30 and far < 95 and Giant.safe(spot.X, spot.Z, 6) then
			mess(now, "Echo", spot.X, spot.Z, 1, 2)
			CreatureService.Noise("Squawk", world(now, spot.X, spot.Z), loud)
			return
		end
	end
end
function loose.Voice(now, clock, look)
	if look.mode ~= "Tired" then
		elsewhere(now, clock, 50)
	end
end
function carried.Voice(now, clock, _, root)
	if not CapsuleService.Contains(root.Position) then
		elsewhere(now, clock, 110) -- whatever hunts you goes there
	end
end

function loose.Ice(now, _, look)
	if every(now, look, now.row.every) then
		mess(now, "Ice", look.x, look.z, now.row.radius, now.row.lasts)
	end
end

function loose.Peels(now, _, look)
	if every(now, look, now.row.every) then
		mess(now, "Peel", look.x, look.z, now.row.radius, now.row.lasts)
	end
end

function loose.Spicy(now, clock, look)
	if every(now, look, now.row.every) then
		StrikeService.Add({ kind = "Lava", x = look.x, z = look.z, radius = now.row.radius, lands = clock + 0.4, lasts = now.row.lasts, hurts = now.row.hurts, why = "Spicy" })
	end
end

function loose.Melts(now, clock, look)
	if look.mode == "Run" then
		now.ran += clock - now.last
		CreatureService.Resize(Tricks.melted(now.row, now.ran))
	end
	if every(now, look, now.row.every) then
		mess(now, "Goo", look.x, look.z, now.row.radius, now.row.lasts)
	end
end

function carried.Hot(now, clock, player, _, dt)
	local heat = (now.held[player] or 0) + dt
	now.held[player] = heat
	now.model:SetAttribute("Heat", heat / now.row.holds)
	if heat > now.row.holds * 0.6 and not now.warned then
		now.warned = true
		CreatureService.Say("Hot")
	elseif heat >= now.row.holds then
		now.busy[player] = clock + now.row.rest
		if TrickService.Hit then
			TrickService.Hit(player, now.row.hurts, "TooHot")
		end
		if TrickService.Drop then
			TrickService.Drop(player)
		end
	end
end
function always.Hot(now, clock, inHand) -- hands cool down
	for player, heat in now.held do
		if player:GetAttribute("Carrying") == nil then
			now.held[player] = if heat > 0.05 then heat - (clock - now.last) * 2 else nil
		end
	end
	if not inHand and now.model:GetAttribute("Heat") then
		now.model:SetAttribute("Heat", nil)
		now.warned = false
	end
end

function carried.Flops(now, _, player, root, dt)
	now.ran += dt
	if now.ran > now.row.holds - 1.5 and not now.warned then
		now.warned = true
		CreatureService.Say("Flop")
	elseif now.ran >= now.row.holds then
		now.ran, now.warned = 0, false
		local way = root.CFrame.LookVector * Vector3.new(1, 0, 1)
		way = if way.Magnitude > 0.1 then way.Unit else Vector3.zAxis
		local rules = RaycastParams.new()
		rules.FilterDescendantsInstances, rules.FilterType, rules.RespectCanCollide = { player.Character :: Instance }, Enum.RaycastFilterType.Exclude, true
		local wall = workspace:Raycast(root.Position, way * 16, rules)
		StateService.Tell(player, "Flopped")
		if TrickService.Throw then
			TrickService.Throw(player, root.Position + way * math.max(1, if wall then wall.Distance - 2 else 14))
		end
	end
end

function grab.Layers(now, clock, player)
	if now.count >= now.row.layers then
		return true
	end
	now.count += 1
	now.busy[player] = clock + 1.2
	CreatureService.Resize(1 - now.count * 0.16)
	CreatureService.Escape("Layer")
	StateService.Tell(player, "Layer")
	return false
end

function always.Party(now, clock, _)
	if clock >= now.readyAt then
		now.readyAt = clock + 1
		local x, z = toMap((now.model.PrimaryPart :: BasePart).Position)
		for _, near in outside(x, z) do
			local humanoid = Body.humanoid(near.player)
			if near.far < now.row.near and humanoid and humanoid.Health > 0 and humanoid.Health < humanoid.MaxHealth then
				humanoid.Health += now.row.heals
				now.model:SetAttribute("Cheer", clock)
			end
		end
	end
end

function loose.Slices(now, _, look, began)
	if began and look.mode == "Run" and now.count == 0 then
		now.count = 1
		for _, fake in CreatureService.Fake(now.row.fakes) do
			local body = fake.PrimaryPart :: BasePart
			local prompt = Instance.new("ProximityPrompt")
			local real = (now.model.PrimaryPart :: BasePart):FindFirstChild("Catch") :: ProximityPrompt
			prompt.Name, prompt.ObjectText, prompt.ActionText = "Catch", real.ObjectText, real.ActionText -- nobody can tell
			prompt.MaxActivationDistance, prompt.HoldDuration, prompt.RequiresLineOfSight, prompt.Parent = 8, 0.35, false, body
			prompt.Triggered:Connect(function(player)
				if Body.near(player, body.Position, 11) and CreatureService.Crumble(function(model)
					return model == fake
				end) > 0 then
					StateService.Tell(player, "Fake")
				end
			end)
		end
	end
end
function grab.Slices()
	CreatureService.Crumble(function()
		return true
	end)
	return true
end

function carried.Rings(now, _, player)
	CreatureService.Hush = function()
		return player:GetAttribute("Gait") == "Sneak" and now.model:GetAttribute("Mode") == "Carried"
	end
end

local function flush(now: Job, clock: number, look: any)
	now.readyAt = clock + now.row.every
	now.model:SetAttribute("Flush", clock)
	CreatureService.Say("Flush")
	for _, near in outside(look.x, look.z) do
		if near.far < now.row.near + 1.5 then
			local away = (near.root.Position - world(now, look.x, look.z)) * Vector3.new(1, 0, 1)
			StateService.Tell(near.player, "Flushed", if away.Magnitude > 0.1 then away.Unit else near.root.CFrame.LookVector)
		end
	end
end
function loose.Flush(now, clock, look)
	for _, near in if clock >= now.readyAt then outside(look.x, look.z) else {} do
		if near.far < now.row.near then
			flush(now, clock, look)
			return
		end
	end
end
function grab.Flush(now, clock)
	if clock < now.readyAt then
		return true
	end
	flush(now, clock, CreatureService.Look())
	return false
end

function loose.Flash(now, clock, look)
	for _, near in if clock >= now.readyAt and look.mode ~= "Tired" then outside(look.x, look.z) else {} do
		if near.far < now.row.near and CreatureService.Sees(near) then
			now.readyAt = clock + now.row.every
			now.model:SetAttribute("Flash", clock)
			CreatureService.Escape("Flash")
			return
		end
	end
end

function loose.Vanishes(now, clock, look)
	if look.mode == "Tired" or look.mode == "Startle" then
		now.readyAt = math.max(now.readyAt, clock + 1)
	end
	if clock < now.readyAt then
		return
	end
	local people = outside(look.x, look.z)
	for _, near in people do
		local way = CapsuleService.Threshold:VectorToObjectSpace(near.root.CFrame.LookVector)
		local ahead = (-way.X * (look.x - near.x) + way.Z * (look.z - near.z)) / math.max(1, near.far)
		if near.far < 12 or (ahead > 0.2 and CreatureService.Sees(near)) then
			return -- somebody would see it
		end
	end
	local best, most = nil, -math.huge
	for _ = 1, 10 do
		local spot = now.map.loot[now.random:NextInteger(1, #now.map.loot)]
		local close = 60
		for _, near in people do
			close = math.min(close, math.sqrt((near.x - spot.X) ^ 2 + (near.z - spot.Z) ^ 2))
		end
		if close > most and math.sqrt((spot.X - look.x) ^ 2 + (spot.Z - look.z) ^ 2) > 25 then
			best, most = spot, close
		end
	end
	if best and CreatureService.Move(best.X, best.Z) then
		now.readyAt = clock + now.row.every
		mess(now, "Puff", look.x, look.z, 1, 1.5)
	end
end

local function pace(now: Job, inHand: Player?)
	local x, z = toMap((now.model.PrimaryPart :: BasePart).Position) -- some are good or bad company
	local row = now.row
	for _, player in Players:GetPlayers() do
		if not Body.root(player) then
			player:SetAttribute("Pace", nil)
		end
	end
	for _, near in outside(x, z) do
		local speed = 1
		if row.pace and near.far < (row.near or 0) then
			speed = if row.trick == "Calm" and inHand ~= near.player then 1 elseif row.held and inHand == near.player then row.held else row.pace
		end
		for _, one in now.messes do
			if one.kind == "Goo" and (near.x - one.x) ^ 2 + (near.z - one.z) ^ 2 < one.radius ^ 2 and low(near) then
				speed = math.min(speed, row.sticky)
			end
		end
		if (near.player:GetAttribute("Pace") or 1) ~= speed then
			near.player:SetAttribute("Pace", if speed == 1 then nil else speed)
		end
	end
end

local function slips(now: Job)
	for i = #now.messes, 1, -1 do
		local one = now.messes[i]
		if one.kind == "Peel" then
			local gone = CreatureService.Trip(one.x, one.z, one.radius + 0.8)
			for _, near in outside(one.x, one.z) do
				local rush = near.root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
				if near.far < one.radius and low(near) and rush.Magnitude > 10 then -- a sneak steps over it
					StateService.Tell(near.player, "Slipped", rush.Unit)
					CreatureService.Noise("Clatter", near.root.Position, 45)
					gone = true
					break
				end
			end
			if gone then
				one.part:Destroy()
				table.remove(now.messes, i)
			end
		end
	end
end

-- Somebody tries to catch it for the first time. False when it does not work out.
function TrickService.Grab(player: Player): boolean
	local now, clock = job, workspace:GetServerTimeNow()
	local root = Body.root(player)
	if not now or not root then
		return true
	elseif (now.busy[player] or 0) > clock then
		return false
	end
	local try = grab[now.row.trick]
	return not try or try(now, clock, player, root)
end

-- The same for picking it up again.
function TrickService.Lift(player: Player): boolean
	return not job or (job.busy[player] or 0) <= workspace:GetServerTimeNow()
end

-- Ten times a second. state is ContractService.Target().
function TrickService.Step(clock: number, state: string, carrier: Player?)
	local now = job
	if not now then
		return
	end
	local trick = now.row.trick
	local look = CreatureService.Look()
	for i = #now.messes, 1, -1 do
		if clock >= now.messes[i].over then
			now.messes[i].part:Destroy()
			table.remove(now.messes, i)
		end
	end
	if state == "Loose" and look then
		local began = look.mode ~= now.mode
		now.mode = look.mode
		if loose[trick] then
			loose[trick](now, clock, look, began)
		end
	elseif state == "Carried" and carrier and carried[trick] then
		local root = Body.root(carrier)
		if root then
			carried[trick](now, clock, carrier, root, clock - now.last)
		end
	end
	if always[trick] and state ~= "Aboard" then
		always[trick](now, clock, carrier ~= nil)
	end
	slips(now)
	pace(now, carrier)
	now.last = clock
end

function TrickService.Look(): any -- for tests
	return job
end

return TrickService
