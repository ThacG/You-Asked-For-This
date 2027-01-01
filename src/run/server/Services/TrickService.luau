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
local Candles = require(ReplicatedStorage.Run.Candles)
local Fit = require(ReplicatedStorage.Run.Fit)
local Problems = require(ReplicatedStorage.Run.Problems)
local Furniture = require(ReplicatedStorage.Run.Furniture)
local Pulling = require(ReplicatedStorage.Run.Pulling)
local Smash = require(script.Parent.Parent.Smash)
local SmashService = require(script.Parent.SmashService)
local Treasures = require(ReplicatedStorage.Run.Treasures)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local CollectionService = game:GetService("CollectionService")
local StateService = require(script.Parent.StateService)
local StorageService = require(script.Parent.StorageService)
local StrikeService = require(script.Parent.StrikeService)
local Tricks = require(ReplicatedStorage.Run.Tricks)
local Toys = require(script.Parent.Parent.Toys)

local TrickService = {}

-- Set by ContractService: who, how much health, the notice, and which way it throws them. True when it happened.
TrickService.Hit = nil :: ((Player, number, string, Vector3?) -> boolean)?
TrickService.Drop = nil :: ((Player) -> ())? -- lets go of it
TrickService.Throw = nil :: ((Player, Vector3) -> ())? -- lets go of it, and it lands over there
TrickService.Hatch = nil :: ((Player) -> ())? -- the egg in these arms becomes a chick
TrickService.Relay = nil :: (() -> ())? -- the egg is scrambled, a new one waits far away
TrickService.Light = nil :: ((Player, boolean) -> ())? -- the lucky block makes somebody light, and heavy again
TrickService.Fall = nil :: ((Grid.Point) -> ())? -- the star comes down somewhere else

type Mess = { part: BasePart, kind: string, x: number, z: number, radius: number, over: number }
type Job = {
	owned: boolean?, row: Tricks.Trick, name: string, map: any, model: Model, worth: number, messes: { Mess }, random: Random, mode: string,
	at: { x: number, z: number }, readyAt: number, busy: { [Player]: number }, -- readyAt: when it can do it again. busy: who cannot grab it yet
	count: number, ran: number, held: { [Player]: number }, warned: boolean, loot: number?, last: number,
	floor: Grid.Floor?, pulled: { [number]: { part: BasePart } }, creeping: { [Instance]: boolean }, -- the magnet
	carrier: Player?, candle: Candles.Candle?, was: Vector3?, wheels: { x: number, z: number, dx: number, dz: number, over: number }?, heldBefore: boolean, -- the pumpkin and the piano
	potato: Toys.Potato?, egg: Toys.Egg?, lucky: { time: number, bag: { string }, opened: boolean, started: boolean }?, brolly: Toys.Brolly?, stuck: boolean, draught: number, star: Toys.Star?, beam: { part: BasePart, over: number }?, crown: Toys.Crown?, lit: { [Player]: number }, wants: number, bonus: number, teddy: Toys.Teddy?, fall: number?, rush: number, shieldAt: { [Player]: number },
}
type Near = { player: Player, root: BasePart, x: number, z: number, far: number }
local job: Job?
local giveBack: (Job, number, number) -> ()
local letBe: (Job) -> ()

local toMap = Floor.map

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

local function creep(now: Job, home: Instance, way: Vector3?)
	if way then
		now.creeping[home] = true
		home:SetAttribute("Creep", way)
		CollectionService:AddTag(home, "Creeping") -- clients shuffle it, see TrickController
	elseif now.creeping[home] then
		now.creeping[home] = nil
		CollectionService:RemoveTag(home, "Creeping")
		home:SetAttribute("Creep", nil)
	end
end

-- Some tricks work whatever the task is, because they are about holding it and not about catching it.
function TrickService.Anytime(target: string): boolean
	local row = Tricks.List[target]
	return row ~= nil and (row.trick == "Pulls" or row.trick == "Candle" or row.trick == "Notes"
		or row.trick == "Heat" or row.trick == "Shell" or row.trick == "Comfort"
		or row.trick == "Lucky" or row.trick == "Brolly" or row.trick == "Reign")
end

function TrickService.Unload()
	if job then
		for home in job.creeping do
			creep(job, home, nil)
		end
	end
	for _, player in Players:GetPlayers() do
		player:SetAttribute("Pace", nil)
		player:SetAttribute("Glide", nil)
		player:SetAttribute("King", nil)
		if job and job.lit[player] and TrickService.Light then
			TrickService.Light(player, false)
		end
	end
	CreatureService.Peace, CreatureService.Greedy, CreatureService.Hush, CreatureService.Glow = 0, false, nil, nil
	job = nil
end

-- The red pen: this thing is something else from now on. What it had goes back, and what it left behind is gone.
function TrickService.Clear()
	local now = job
	if now then
		local x, z = toMap(now.model:GetPivot().Position)
		giveBack(now, x, z)
		letBe(now)
		for _, one in now.messes do
			one.part:Destroy()
		end
		if now.beam then
			now.beam.part:Destroy()
		end
	end
	TrickService.Unload()
end

-- An umbrella is slim until it is open. Clients draw the width from Build.
local function spread(model: Model, open_: boolean)
	model:SetAttribute("Open", open_)
	model:SetAttribute("Build", if open_ then 1 else 0.35)
end

function TrickService.Load(map: any, target: string, model: Model, seed: number, depth: number)
	TrickService.Unload()
	local row = Tricks.List[target]
	job = {
		row = row, name = target, map = map, model = model, worth = RunConfig.depth(depth).reward, messes = {}, random = Random.new(seed + 71), mode = "", at = { x = 0, z = 0 }, readyAt = 0, busy = {},
		heldBefore = false, stuck = false, draught = 0, lit = {}, wants = 0, bonus = 0, count = 0, ran = 0, held = {}, warned = false, loot = nil, last = workspace:GetServerTimeNow(), pulled = {}, creeping = {}, rush = 0, shieldAt = {},
	}
	CreatureService.Greedy = row.trick == "Eats"
	CreatureService.Peace = if row.trick == "Calm" then row.near else 0
	if row.trick == "Brolly" then
		spread(model, false) -- its button is on the HUD, because a prompt only works while you look at it
	end
end

-- Only whoever holds the umbrella opens and closes it.
function TrickService.Toggle(player: Player): boolean
	local now = job
	if not now or now.row.trick ~= "Brolly" or now.carrier ~= player then
		return false
	end
	local state = now.brolly or Toys.brolly()
	now.brolly = state
	if not Toys.toggle(state :: Toys.Brolly, workspace:GetServerTimeNow()) then
		return false
	end
	spread(now.model, (state :: Toys.Brolly).open)
	return true
end

-- An open umbrella stops what falls from above.
function TrickService.Shades(player: Player, why: string): boolean
	local now = job
	return now ~= nil and now.carrier == player and now.brolly ~= nil and now.brolly.open and (why == "Meteor" or why == "Rubble" or why == "Shelf" or why == "Delivery")
end

-- Nil-safe: may this head or these hands take it now?
local function others(player: Player): number -- a teammate who is down cannot take a turn
	local count = 0
	for _, other in Players:GetPlayers() do
		local humanoid = if other ~= player then Body.humanoid(other) else nil
		count += if humanoid and humanoid.Health > 0 then 1 else 0
	end
	return count
end

function TrickService.Allowed(player: Player): boolean
	local now = job
	if not now then
		return true
	elseif now.star and now.star.out then
		return false
	end
	return not now.crown or Toys.crowns(now.crown, player, others(player), workspace:GetServerTimeNow())
end

-- What to say to whoever may not lift it again yet.
function TrickService.Why(player: Player): string
	return if job and job.crown and not TrickService.Allowed(player) then (if others(player) == 0 then "CrownRest" else "CrownTurn") else "StillHot"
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
	StorageService.Spawn(kind, math.floor(value * now.worth + 0.5), CFrame.new(world(now, x, z) + Vector3.yAxis * (StorageService.Tall(kind) / 2 - 0.05)) * CFrame.Angles(0, now.random:NextNumber(0, 6.28), 0))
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

function giveBack(now: Job, x: number, z: number)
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

-- The magnet. Loot on the floor comes closer, and light metal furniture rattles. See Pulling for what counts.
local function lying(now: Job, id: number): BasePart?
	for _, part in now.map.folder:GetChildren() do
		if part:IsA("BasePart") and part:GetAttribute("Item") == id then
			return part
		end
	end
	return nil
end

-- Where it has slid to is where it lies from now on.
local function rest(now: Job, id: number)
	local part = (now.pulled :: { [number]: any })[id].part
	now.pulled[id] = nil
	if part.Parent then
		StorageService.Return(id, part.Position - Vector3.yAxis * part.Size.Y / 2)
	end
end

function letBe(now: Job)
	for id in now.pulled do
		rest(now, id)
	end
	for home in now.creeping do
		creep(now, home, nil)
	end
end

function carried.Pulls(now, clock, _, root, dt)
	if CapsuleService.Contains(root.Position) then
		letBe(now)
		return
	end
	dt = math.clamp(dt, 0, 0.3)
	local hx, hz = toMap(root.Position)
	local floor = now.floor
	if not floor and now.map.plan and now.map.layout then
		floor = Grid.new(now.map.layout, now.map.plan, 0.5)
		SmashService.Watch(floor, 0.5)
		now.floor = floor
	end
	local moving = false
	for _, one in StorageService.Lying() do
		local item = StorageService.Ledger().items[one.id]
		if not item or not Pulling.metal(item.kind) or Treasures.special(item.kind) or StorageService.Weight(one.id) then
			continue
		end
		local held = now.pulled[one.id]
		local part = if held then held.part else lying(now, one.id)
		if not part or not part.Parent then
			now.pulled[one.id] = nil
			continue
		end
		local x, z = toMap(part.Position)
		local nx, nz = Pulling.slide(x, z, hx, hz, dt)
		if nx and nz and floor and Grid.open(floor, nx, nz) and Grid.sees(floor, { x = x, z = z }, { x = hx, z = hz }) then
			local to = part.Position + (world(now, nx, nz) - world(now, x, z)) * Vector3.new(1, 0, 1)
			local rise = Floor.at(to) - Floor.at(part.Position) -- hills
			part.CFrame = part.CFrame.Rotation + to + Vector3.yAxis * rise
			StorageService.Moved(one.id, part.CFrame) -- it can be picked up on the way
			now.pulled[one.id] = held or { part = part }
			moving = true
		elseif held then
			rest(now, one.id)
		end
	end

	local broken = SmashService.Broken() or {}
	local wanted: { [Instance]: Vector3 | false } = {} -- one model can be several boxes, and one of them near somebody holds all
	for i, thing in if now.map.plan then now.map.plan.things else {} do
		local home = now.map.homes and now.map.homes[i]
		local row = Furniture.List[thing.kind]
		if not home or not Pulling.furniture(thing.kind, Smash.Class[thing.kind], row and row.made) then
			continue
		end
		local far = math.sqrt((thing.x - hx) ^ 2 + (thing.z - hz) ^ 2)
		local near = far > Pulling.Reach or broken[i] == true
		for _, someone in if near then {} else outside(thing.x, thing.z) do
			near = near or someone.far < Pulling.Clear
		end
		if near then
			wanted[home] = false
		elseif wanted[home] == nil then
			wanted[home] = (world(now, hx, hz) - world(now, thing.x, thing.z)).Unit * Pulling.Creep
		end
	end
	for home, way in wanted do
		creep(now, home, way or nil)
		moving = moving or way ~= false
	end
	if moving and clock >= now.readyAt then
		now.readyAt = clock + Pulling.Every
		CreatureService.Noise("Clatter", root.Position, Pulling.Loud)
	end
end
function always.Pulls(now, _, inHand)
	if not inHand then
		letBe(now)
	end
end

-- How far it moved since the last time, across the floor, and where it is.
local function moved(now: Job): (number, Vector3)
	local at = (now.model.PrimaryPart :: BasePart).Position
	local was = now.was or at
	now.was = at
	return ((at - was) * Vector3.new(1, 0, 1)).Magnitude, at
end

-- The pumpkin. Its light is a safe circle for as long as the candle burns.
local function warmed(now: Job, x: number, z: number, at: Vector3): boolean
	for _, ward in CreatureService.Wards do
		if (ward.x - x) ^ 2 + (ward.z - z) ^ 2 < ward.wide ^ 2 then
			return true
		end
	end
	local lamps = now.map.folder:FindFirstChild("HeatLamps")
	for _, lamp in if lamps then lamps:GetChildren() else {} do
		if lamp.Name == "HeatLamp" and ((lamp :: BasePart).Position - at).Magnitude < 12 then
			return true
		end
	end
	return false
end

function always.Candle(now, clock)
	local dt = math.clamp(clock - now.last, 0, 0.3)
	local far, at = moved(now)
	local candle = now.candle or Candles.new()
	now.candle = candle
	local mine = candle :: Candles.Candle
	local speed = if dt > 0 then far / dt else 0
	local holder = now.carrier
	local x, z = toMap(at)
	local rules = Candles.Pumpkin
	local blown = speed > rules.run or (holder ~= nil and holder:GetAttribute("Hurry") == true and speed > rules.holds)
	Candles.pumpkin(mine, dt, { blown = blown, still = speed < rules.holds, warm = warmed(now, x, z, at) })
	now.model:SetAttribute("Lit", mine.lit)
	CreatureService.Glow = if mine.lit and z >= 0 then { x = x, z = z, wide = now.row.wide } else nil
end

-- The piano. A note with every step, softly with two of the crew beside it, and it rolls away downhill when it is put down.
local function sheetOf(now: Job): Grid.Floor?
	if not now.floor and now.map.plan and now.map.layout then
		now.floor = Grid.new(now.map.layout, now.map.plan, 1)
		SmashService.Watch(now.floor :: Grid.Floor, 1)
	end
	return now.floor
end

local function stopRolling(now: Job)
	if now.wheels then
		now.wheels = nil
		CreatureService.Unconfine()
	end
end

local function ground(now: Job): (number, number) -> number
	return function(x: number, z: number): number
		return Floor.at(world(now, x, z))
	end
end

function always.Notes(now, clock, inHand)
	local dt = math.clamp(clock - now.last, 0, 0.3)
	local far, at = moved(now)
	local x, z = toMap(at)
	now.ran += far
	if now.ran >= now.row.step then
		now.ran = 0
		local near = 0
		for _, player in Players:GetPlayers() do
			local root = Body.root(player)
			if root and (root.Position - at).Magnitude < now.row.soft then
				near += 1
			end
		end
		now.count += 1
		now.model:SetAttribute("Soft", near >= 2)
		now.model:SetAttribute("Note", now.count)
		CreatureService.Noise("Clatter", at, if near >= 2 then now.row.quiet else now.row.loud)
	end
	if inHand then
		now.heldBefore = true
		stopRolling(now)
		return
	end
	if now.heldBefore then -- just put down
		now.heldBefore = false
		local dx, dz = Tricks.downhill(ground(now), x, z)
		if dx and dz then
			now.wheels = { x = x, z = z, dx = dx, dz = dz, over = clock + now.row.most }
			CreatureService.Confine()
		end
	end
	local wheels = now.wheels
	if not wheels then
		return
	end
	local dx, dz = Tricks.downhill(ground(now), wheels.x, wheels.z)
	local floor = sheetOf(now)
	local nx, nz = wheels.x + (dx or 0) * now.row.roll * dt, wheels.z + (dz or 0) * now.row.roll * dt
	if not dx or clock >= wheels.over or nz < 0 or (floor and not Grid.open(floor, nx, nz)) then
		stopRolling(now)
		return
	end
	now.model:PivotTo(now.model:GetPivot() + (world(now, nx, nz) - world(now, wheels.x, wheels.z))) -- it is confined, so nothing else does
	wheels.x, wheels.z = nx, nz
	local look = CreatureService.Look()
	if look then
		look.mind.x, look.mind.z = nx, nz
	end
end

local function wet(now: Job, x: number, z: number): boolean
	local wading = now.map.plan and now.map.plan.wading
	return now.map.folder:GetAttribute("Flood") == true or wading ~= nil and wading(x, z)
end

-- The hot potato. Seven seconds in one pair of hands, and then it has to cool.
function always.Heat(now, clock)
	local dt = math.clamp(clock - now.last, 0, 0.3)
	local state = now.potato or Toys.potato()
	now.potato = state
	local holder = now.carrier
	local at = (now.model.PrimaryPart :: BasePart).Position
	local x, z = toMap(at)
	local mine = state :: Toys.Potato
	if Toys.heat(mine, dt, holder, { wet = wet(now, x, z), warm = warmed(now, x, z, at) }) == "Drop" and holder then
		if TrickService.Drop then
			TrickService.Drop(holder)
		end
		StateService.Tell(holder, "HotPotato")
		CreatureService.Noise("Clatter", at, 90)
	end
	now.model:SetAttribute("Heat", mine.held / now.row.holds)
	now.model:SetAttribute("Cooling", holder == nil and mine.cool > 0)
end

local function knock(now: Job, player: Player)
	local result = now.egg and Toys.knock(now.egg :: Toys.Egg)
	if not result then
		return
	end
	now.model:SetAttribute("Cracks", (now.egg :: Toys.Egg).cracks)
	CreatureService.Noise("Clatter", (now.model.PrimaryPart :: BasePart).Position, 40)
	StateService.Tell(player, if result == "Scrambled" then "Scrambled" else "Cracked")
	if result == "Scrambled" then
		if TrickService.Drop then
			TrickService.Drop(player)
		end
		if TrickService.Relay then
			TrickService.Relay()
		end
	end
end

-- The egg: walls at a run, and jumping down, crack it.
function always.Shell(now, clock)
	local dt = math.clamp(clock - now.last, 0, 0.3)
	local egg = now.egg or Toys.egg()
	now.egg = egg
	local holder = now.carrier
	local root = holder and Body.root(holder)
	if Toys.nurse(egg :: Toys.Egg, dt, holder ~= nil) == "Hatched" and holder then
		now.model:SetAttribute("Hatched", true)
		StateService.Tell(holder, "Hatched")
		if TrickService.Hatch then
			TrickService.Hatch(holder)
		end
		return
	end
	if not holder or not root or (egg :: Toys.Egg).hatched then
		now.fall, now.rush = nil, 0
		return
	end
	local row = now.row
	local velocity = root.AssemblyLinearVelocity
	local flat = velocity * Vector3.new(1, 0, 1)
	local height = root.Position.Y - Floor.at(root.Position)
	if math.abs(velocity.Y) > 2 then
		now.fall = math.max(now.fall or height, height)
	else
		if now.fall and now.fall - height >= row.drop then
			knock(now, holder)
		end
		now.fall = nil
	end
	-- Both arms are full, so a sprint is no faster than a walk: what counts is that they meant to run.
	local bumps = row.bumps * RunConfig.Speed.Carry * ((holder:GetAttribute("PerkCarry") or 1) :: number)
	if now.rush > bumps and flat.Magnitude < bumps / 2 then -- stopped dead: was it something in the way?
		local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
		local rules = RaycastParams.new()
		rules.FilterDescendantsInstances, rules.FilterType = { holder.Character :: Instance, now.model }, Enum.RaycastFilterType.Exclude
		rules.RespectCanCollide = true
		if look.Magnitude > 0.1 and workspace:Raycast(root.Position, look.Unit * 3, rules) then
			knock(now, holder)
		end
	end
	now.rush = if holder:GetAttribute("Hurry") then flat.Magnitude else 0
end

-- The teddy cries in the dark when nobody holds it.
function always.Comfort(now, clock)
	local teddy = now.teddy or Toys.teddy()
	now.teddy = teddy
	if Toys.cry(teddy :: Toys.Teddy, math.clamp(clock - now.last, 0, 0.3), now.carrier ~= nil) then
		now.model:SetAttribute("Cries", (now.model:GetAttribute("Cries") or 0) + 1)
		CreatureService.Noise("Clatter", (now.model.PrimaryPart :: BasePart).Position, now.row.loud)
	end
end

local function mine(now: Job, player: Player?, why: string)
	for _, one in if player then { player } else Players:GetPlayers() do
		StateService.Tell(one, why)
	end
end

-- Each one gives back whom it happened to. Nothing means everybody noticed it.
local lucky: { [string]: (Job, number, Player?, Vector3) -> { Player }? } = {}
function lucky.Sweets(now, _, _, at)
	local x, z = toMap(at)
	local felt = {}
	for _, near in outside(x, z) do
		local humanoid = Body.humanoid(near.player)
		if humanoid and humanoid.Health > 0 and near.far <= now.row.reach then
			humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + now.row.heals)
			table.insert(felt, near.player)
		end
	end
	return felt
end
function lucky.Light(now, clock, _, at)
	local x, z = toMap(at)
	local felt = {}
	for _, near in outside(x, z) do
		if near.far <= now.row.reach * 2 and TrickService.Light then
			now.lit[near.player] = clock + now.row.light
			TrickService.Light(near.player, true)
			table.insert(felt, near.player)
		end
	end
	return felt
end
function lucky.Door(now, _, _, at)
	local x, z = toMap(at)
	local turn = now.random:NextNumber(0, math.pi * 2)
	local wx, wz = x + math.sin(turn) * now.row.gap, z + math.cos(turn) * now.row.gap
	if Giant.safe(wx, wz, now.row.breach) then
		SmashService.Breach(wx, wz, now.row.breach)
	end
	return nil
end
function lucky.Hop(_, _, holder, _)
	if holder and TrickService.Drop then
		TrickService.Drop(holder)
	end
	return { holder :: Player }
end
function lucky.Call(now, _, _, at)
	CreatureService.Noise("Clatter", at, now.row.loud)
	return nil
end
function lucky.Glue(now, clock, holder, _)
	if holder then
		holder:SetAttribute("SlowUntil", clock + now.row.slow)
	end
	return { holder :: Player }
end

-- The lucky block answers once it has been picked up for the first time, in arms or on the floor.
function always.Lucky(now, clock)
	local state = now.lucky or { time = 0, bag = {}, opened = false, started = false }
	now.lucky = state
	local mine_ = state :: any
	local holder = now.carrier
	mine_.started = mine_.started or holder ~= nil
	if not mine_.started then
		return
	end
	mine_.time += math.clamp(clock - now.last, 0, 0.3)
	if mine_.time < now.row.every then
		return
	end
	mine_.time = 0
	if #mine_.bag == 0 then
		mine_.bag = Toys.bag(now.random)
	end
	local effect = table.remove(mine_.bag) :: string
	now.model:SetAttribute("Lucky", effect)
	for _, one in lucky[effect](now, clock, holder, (now.model.PrimaryPart :: BasePart).Position) or Players:GetPlayers() do
		StateService.Tell(one, "Lucky" .. effect)
	end
end

-- At the capsule it opens. Only ever a little on top of the pay, never anything taken away.
local function open(now: Job)
	local state = now.lucky
	if state and not state.opened then
		state.opened = true
		now.bonus = ({ 0.05, 0.1, 0.15 })[now.random:NextInteger(1, 3)]
		mine(now, nil, "LuckyOpen")
	end
end

-- The umbrella catches the wind: in a doorway it sticks, and every so often a draught takes it.
function always.Brolly(now, clock)
	local state = now.brolly or Toys.brolly()
	now.brolly = state
	local holder = now.carrier
	if not holder then
		(state :: Toys.Brolly).open = false
		spread(now.model, false)
	end
	local open_ = holder ~= nil and (state :: Toys.Brolly).open
	for _, player in Players:GetPlayers() do
		player:SetAttribute("Glide", if open_ and player == holder then true else nil)
	end
	local was = now.stuck
	now.stuck = false
	local root = holder and Body.root(holder)
	if not open_ or not holder or not root then
		now.draught = 0
		return
	end
	local floor = sheetOf(now)
	local rules = Fit.Rows.Places[now.map.id]
	if floor and rules and not rules.has.Sky then
		local x, z = toMap(root.Position)
		now.stuck = Problems.doorway(function(ax: number, az: number): boolean
			return Grid.open(floor :: Grid.Floor, ax, az)
		end, x, z)
		if now.stuck and not was then
			StateService.Tell(holder, "Stuck")
		end
	end
	now.draught += math.clamp(clock - now.last, 0, 0.3)
	if now.draught >= now.row.draught and not now.stuck then
		now.draught = 0
		local turn = now.random:NextNumber(0, math.pi * 2)
		StateService.Tell(holder, "Draught", Vector3.new(math.sin(turn), 0, math.cos(turn)))
	end
end

local function shows(now: Job, seen: boolean)
	now.model:SetAttribute("Dim", if seen then nil else true) -- the server only has an unseen body, clients draw the star
	local prompt = (now.model.PrimaryPart :: BasePart):FindFirstChild("Catch") :: ProximityPrompt?
	if prompt then
		prompt.Enabled = seen
	end
end

-- A new star comes down far from where the last one was.
local function fall(now: Job)
	local x, z = toMap((now.model.PrimaryPart :: BasePart).Position)
	local pool = {}
	for _, spot in now.map.plan.loot do
		if Giant.safe(spot.x, spot.z, 4) and (spot.x - x) ^ 2 + (spot.z - z) ^ 2 >= now.row.far ^ 2 then
			table.insert(pool, spot)
		end
	end
	local spot = if #pool > 0 then pool[now.random:NextInteger(1, #pool)] else { x = x, z = z }
	if TrickService.Fall then
		TrickService.Fall(spot)
	end
	shows(now, true)
	local at = world(now, spot.x, spot.z)
	local beam = Instance.new("Part")
	beam.Name, beam.Size, beam.CFrame = "Starfall", Vector3.new(1.2, 120, 1.2), CFrame.new(at + Vector3.yAxis * 60)
	beam.Anchored, beam.CanCollide, beam.CanTouch, beam.CanQuery = true, false, false, false
	beam.Material, beam.Color, beam.Transparency = Enum.Material.Neon, Color3.fromHex("FFE9A0"), 0.45
	beam.Parent = now.map.folder
	if now.beam then
		now.beam.part:Destroy()
	end
	now.beam = { part = beam, over = workspace:GetServerTimeNow() + 4 }
	now.model:SetAttribute("Falls", (now.model:GetAttribute("Falls") or 0) + 1)
end

function always.Falls(now, clock)
	if not now.star then
		now.star = Toys.star()
		CreatureService.Confine() -- it does not run, it falls
		local lamp = Instance.new("PointLight")
		lamp.Name, lamp.Range, lamp.Brightness, lamp.Color = "Shine", now.row.light, 1.6, Color3.fromHex("FFE9A0")
		lamp.Parent = now.model.PrimaryPart
	end
	if now.owned then -- it stays where the task needs it, and it goes on glowing
		return
	end
	local state = now.star :: Toys.Star
	local held = now.carrier ~= nil
	if held then
		state.out = false
	end
	local what = Toys.shine(state, math.clamp(clock - now.last, 0, 0.3), held)
	if what == "Out" then
		shows(now, false)
		mine(now, nil, "StarOut")
	elseif what == "Fall" then
		fall(now)
		mine(now, nil, "StarFell")
	end
	local lamp = (now.model.PrimaryPart :: BasePart):FindFirstChild("Shine") :: PointLight?
	if lamp then
		lamp.Enabled = not state.out
		lamp.Range = if held then now.row.light else 14
	end
end

-- The crown: small ones bow, big ones want it, and after a while it falls off.
function always.Reign(now, clock)
	local state = now.crown or Toys.crown()
	now.crown = state
	local holder = now.carrier
	local what = Toys.reign(state :: Toys.Crown, math.clamp(clock - now.last, 0, 0.3), holder, clock)
	for _, player in Players:GetPlayers() do
		player:SetAttribute("King", if player == holder and what ~= "Fall" then true else nil)
	end
	if what == "Fall" and holder then
		if TrickService.Drop then
			TrickService.Drop(holder)
		end
		StateService.Tell(holder, if others(holder) == 0 then "CrownSlip" else "CrownFell")
		return
	end
	local root = holder and Body.root(holder)
	if not holder or not root then
		return
	end
	local x, z = toMap(root.Position)
	CreatureService.Bow(x, z, now.row.bow, now.row.bows, now.row.again)
	if clock >= now.wants then
		now.wants = clock + 2
		CreatureService.Want(holder.UserId, x, z, now.row.wants)
	end
end

-- A monster got them. With the teddy in their arms the teddy falls instead.
function TrickService.Shield(player: Player): boolean
	local now, clock = job, workspace:GetServerTimeNow()
	if not now or now.row.trick ~= "Comfort" or now.carrier ~= player or clock < (now.shieldAt[player] or 0) then
		return false
	end
	now.shieldAt[player], now.carrier = clock + now.row.shield, nil
	if TrickService.Drop then
		TrickService.Drop(player)
	end
	return true
end

-- Whoever carries the egg and is hit, cracks it.
function TrickService.Struck(player: Player)
	local now = job
	if now and now.row.trick == "Shell" and now.carrier == player then
		knock(now, player)
	end
end

-- A monster's attack is about to hurt. True when the teddy takes it, and otherwise the egg cracks.
function TrickService.Braces(player: Player): boolean
	if TrickService.Shield(player) then
		return true
	end
	TrickService.Struck(player)
	return false
end

-- One spot of the unicorn's rainbow.
function TrickService.Trail(x: number, z: number)
	if job then
		mess(job, "Rainbow", x, z, 2, job.row.lasts)
	end
end

-- A chick is worth more than an egg.
function TrickService.Bonus(): number
	return if not job then 0 elseif job.egg and job.egg.hatched then job.row.chick else job.bonus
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
		local speed = if row.drive and inHand == near.player then row.drive else 1
		if now.stuck and inHand == near.player then
			speed = row.stuck
		elseif row.pace and near.far < (row.near or 0) then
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
	if not TrickService.Allowed(player) then
		return false
	end
	local try = grab[now.row.trick]
	return not try or try(now, clock, player, root)
end

-- The same for picking it up again.
function TrickService.Lift(player: Player): boolean
	return TrickService.Allowed(player) and (not job or (job.busy[player] or 0) <= workspace:GetServerTimeNow() and (not job.potato or job.potato.cool <= 0))
end

-- Ten times a second. state is ContractService.Target().
function TrickService.Step(clock: number, state: string, carrier: Player?, owned: boolean?) -- owned: the task moves it, see ObjectiveService.Owns
	local now = job
	if not now then
		return
	end
	now.owned = owned == true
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
	now.carrier = carrier
	for player, over in now.lit do
		if clock >= over or not player.Parent then
			now.lit[player] = nil
			if TrickService.Light and player.Parent then
				TrickService.Light(player, false)
			end
		end
	end
	if now.beam and clock >= now.beam.over then
		now.beam.part:Destroy()
		now.beam = nil
	end
	if state == "Aboard" then
		open(now)
		CreatureService.Glow = nil
		now.stuck = false
		for _, player in Players:GetPlayers() do
			player:SetAttribute("Glide", nil)
			player:SetAttribute("King", nil)
		end
		stopRolling(now)
	end
	if always[trick] and (state ~= "Aboard" or trick == "Pulls") then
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
