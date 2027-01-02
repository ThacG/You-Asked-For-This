--!strict
-- Makes the problems of a contract happen: puddles of lava, meteors, swapped places, the whistle and tiny people. What they are and when
-- they come is in Problems. MeetService handles local water, snow cover and what remains after the lava.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AilmentService = require(script.Parent.AilmentService)
local BotherService = require(script.Parent.BotherService)
local Bonds = require(game:GetService("ReplicatedStorage").Run.Bonds)
local Candles = require(game:GetService("ReplicatedStorage").Run.Candles)
local Grid = require(script.Parent.Parent.Creatures.Grid)
local Homeward = require(script.Parent.Parent.Homeward)
local StorageService = require(script.Parent.StorageService)
local Ledger = require(script.Parent.Parent.Ledger)
local SmashService = require(script.Parent.SmashService)
local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local CreatureService = require(script.Parent.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local Problems = require(ReplicatedStorage.Run.Problems)
local StateService = require(script.Parent.StateService)
local StrikeService = require(script.Parent.StrikeService)

local Meet = require(script.Parent.MeetService)
local Meets = require(ReplicatedStorage.Run.Meets)
local ProblemService = {}

ProblemService.Extend = nil :: ((number) -> ())? -- set by ContractService: so many seconds more on the clock
BotherService.Extend = function(seconds)
	if ProblemService.Extend then
		ProblemService.Extend(seconds)
	end
end
ProblemService.Press = BotherService.Press -- the button for a snowball or a call
ProblemService.Hit = nil :: ((Player, number, string) -> ())? -- set by ContractService: who, how much health, and the notice

-- A bubble, in map space. Somebody or something may be in it.
type Bubble = { part: BasePart, x: number, z: number, dx: number, dz: number, over: number, high: number, player: Player?, loot: number?, floor: number }
type Job = { bubbles: { Bubble }, horns: { Vector3 }?, popped: { [any]: number }, floor: Grid.Floor?, candles: { [Player]: Candles.Candle }, at: number?, waxAt: number?, sneezeAt: number?, twists: { string }, seed: number, spots: { Vector3 }, random: Random, openAt: number?, done: { [string]: number }, caught: { [Player]: boolean }, tag: Bonds.Tag?, pact: Bonds.Pact?, loose: { [number]: boolean }, ties: { [Player]: Bonds.Tie } }
local job: Job?

-- The shaking: when somebody is down, and since when they may fall again. Gold: the things each of them turned, and who has used up the statue.
local fallen: { [Player]: number } = {}
local gilded: { [Player]: { [number]: boolean } } = {}
local statues: { [Player]: boolean } = {}
local sheet: any -- the map as a grid, for the doorways
local home: { [number]: number }? -- how far it is on foot to the capsule, for the swap of a single player
-- Lag: where everybody and everything was. Sneeze: how long until each one's next. Red: who was honked at in this red.
local past: { [any]: { any } } = {}
local noses: { [Player]: { left: number, tickled: boolean } } = {}
local honked: { [Player]: number } = {}
local sneezed = 0

-- Sheltered: in the tomb of the desert, far away from everything that happens on the map.
local function outside(): { { player: Player, root: BasePart } }
	local list = {}
	for _, player in Players:GetPlayers() do
		local root = Body.exposed(player)
		if root and not CapsuleService.Contains(root.Position) and not player:GetAttribute("Sheltered") then
			table.insert(list, { player = player, root = root })
		end
	end
	return list
end

local CARRIED = { "Current", "Surf", "Belt" }
local STUCK = { "Swallowed", "Frozen", "Flight", "Detention", "Pawed", "Whirled", "Bubble", "Hidden", "Sheltered", "Pillowed", "Ride" }
local function loose(player: Player): (Model?, BasePart?)
	local root, humanoid = Body.exposed(player), Body.humanoid(player)
	if not root or not humanoid or humanoid.Health <= 0 or humanoid.Sit == true or root.Anchored then
		return nil, nil
	end
	for _, name in STUCK do
		if player:GetAttribute(name) then
			return nil, nil
		end
	end
	return player.Character, root
end

-- How fast somebody walks on their own account. Currents, surfboards, bubbles and whatever carries them do not count.
local function strides(one: { player: Player, root: BasePart }): number
	if not loose(one.player) then
		return 0
	end
	for _, name in CARRIED do
		if one.player:GetAttribute(name) then
			return 0
		end
	end
	return (one.root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
end

local toMap = Floor.map

local function resize(player: Player, size: number)
	local character = player.Character
	if character and math.abs(character:GetScale() - size) > 0.01 then
		if player:GetAttribute("Ride") then
			Body.unseat(character)
		end
		local root = character.PrimaryPart
		local feet = if root then root.Position.Y - root.Size.Y / 2 else 0
		character:ScaleTo(size)
		if root then -- grown people do not start inside the floor
			character:PivotTo(character:GetPivot() + Vector3.yAxis * math.max(0, feet - (root.Position.Y - root.Size.Y / 2) + (size - 0.5)))
		end
	end
end

function ProblemService.Unload()
	Meet.unload()
	AilmentService.Unload()
	BotherService.Unload()
	if job then
		for _, player in Players:GetPlayers() do
			resize(player, 1)
			for _, name in { "Ribbon", "RibbonAt", "It", "Bubble", "BubbleHigh", "BubbleWay", "Candle", "Wax", "Fallen", "Golden", "Dancing", "Spotlit" } do
				player:SetAttribute(name, nil)
			end
		end
		for _, bubble in job.bubbles do
			bubble.part:Destroy()
		end
	end
	table.clear(ProblemService.Ease)
	table.clear(fallen)
	table.clear(gilded)
	table.clear(statues)
	for _, player in Players:GetPlayers() do
		player:SetAttribute("Tickle", nil)
	end
	table.clear(past)
	table.clear(noses)
	table.clear(honked)
	sneezed = 0
	job, sheet, home = nil, nil, nil
end

-- spots: free places on the floor, in map space.
function ProblemService.Load(map: any, sheet: any, spots: { Vector3 })
	ProblemService.Unload()
	job = { bubbles = {}, popped = {}, candles = {}, map = map, twists = sheet.twists, seed = sheet.seed, spots = spots, random = Random.new(sheet.seed + 59), openAt = nil, done = {}, caught = {}, tag = nil, pact = nil, loose = {}, ties = {} }
	Meet.load(map, sheet, spots)
	for _, id in sheet.twists do
		if Problems.Kinds[id] and not (id == "Flood" and map.folder:GetAttribute("MeetFlood")) then
			map.folder:SetAttribute(id, true)
		end
	end
	map.folder:SetAttribute("Seed", sheet.seed)
	AilmentService.Load(map, sheet.twists, sheet.seed, spots)
	BotherService.Load(map, sheet.twists, sheet.seed, spots)
end

function ProblemService.Open(now: number)
	if job then
		job.openAt = now
		job.map.folder:SetAttribute("OpenAt", now)
	end
end

-- Whoever arrives, or gets a new body, has the size of today.
function ProblemService.Prepare(player: Player)
	if job and job.openAt then
		resize(player, Problems.factor(job.twists, "size"))
	end
end

-- share: of the size of today. 1 makes them normal again.
function ProblemService.Resize(player: Player, share: number)
	resize(player, (if job and job.openAt then Problems.factor(job.twists, "size") else 1) * share)
end

ProblemService.Ease = {} :: { [Player]: number } -- who gets along better than the others with what goes on, and by how much. See PairService
-- How fast everybody walks today.
function ProblemService.Legs(player: Player?): number
	if not job or not job.openAt then
		return 1
	end
	local share = Problems.factor(job.twists, "legs", job.map.id) * AilmentService.Legs(player)
	if player then
		share *= ((player:GetAttribute("MeetPace") or 1) :: number) * ((player:GetAttribute("SnowPace") or 1) :: number) * (ProblemService.Ease[player] or 1)
		if (fallen[player] or 0) > workspace:GetServerTimeNow() then
			share *= Problems.Shake.slow
		end
		share *= math.max(Problems.Golden.least, 1 - Problems.Golden.slower * ((player:GetAttribute("Golden") or 0) :: number))
	end
	return share
end

local acts: { [string]: (Job, number, number, boolean) -> () } = {} -- job, clock, which wave, and is this its first moment

local function puddle(now: Job, clock: number, x: number, z: number)
	local lava = Problems.Lava
	local row = Meets.get("Lava", now.map.id)
	StrikeService.Add({ kind = "Lava", x = x, z = z, radius = now.random:NextNumber(lava.least, lava.most), lands = clock + lava.warn, lasts = if row and row.lasts then row.lasts else lava.lasts, cool = if row then Meet.cool else nil, hurts = lava.hurts, why = "Lava" })
end

function acts.Lava(now, clock, _, first)
	for _, one in if first then outside() else {} do
		local x, z = toMap(one.root.Position + one.root.AssemblyLinearVelocity * Vector3.new(1.3, 0, 1.3))
		puddle(now, clock, x, z)
		local turn, far = now.random:NextNumber(0, 6.28), now.random:NextNumber(11, 24)
		puddle(now, clock, x + math.sin(turn) * far, z + math.cos(turn) * far)
	end
end

function acts.Meteors(now, clock, _, first)
	local meteor = Problems.Meteor
	for i, one in if first then outside() else {} do
		local x, z = toMap(one.root.Position + one.root.AssemblyLinearVelocity * Vector3.new(1.1, 0, 1.1))
		local turn, far = now.random:NextNumber(0, 6.28), now.random:NextNumber(15, 34)
		for n, at in { { x, z }, { x + math.sin(turn) * far, z + math.cos(turn) * far } } do
			StrikeService.Add({ kind = "Meteor", x = at[1], z = at[2], radius = meteor.radius, lands = clock + meteor.warn + (i + n - 2) * 0.35, hurts = meteor.hurts, why = "Meteor" })
		end
	end
end

function acts.Freeze(now, _, _, first)
	if first then
		table.clear(now.caught)
	end
	for _, one in outside() do
		if not one.player:GetAttribute("LunchBy") and strides(one) > Problems.Move and not now.caught[one.player] then
			now.caught[one.player] = true
			CreatureService.Noise("Clatter", one.root.Position, Problems.Shout)
			if ProblemService.Hit then
				ProblemService.Hit(one.player, Problems.Caught, "Moved")
			end
		end
	end
end

-- A free place far away from whatever hunts, from the capsule and from here. Ask Homeward.moves before anybody is put there.
local function elsewhere(now: Job, from: Vector3): Vector3?
	local best, most = nil, -math.huge
	local hunters = CreatureService.Hunters()
	for _ = 1, math.min(30, #now.spots) do
		local spot = now.spots[now.random:NextInteger(1, #now.spots)]
		local near = math.huge
		for _, hunter in hunters do
			near = math.min(near, math.sqrt((hunter.x - spot.X) ^ 2 + (hunter.z - spot.Z) ^ 2))
		end
		local at = now.map.place(spot).Position
		local score = math.min(near, 70) + math.min(60, (at - from).Magnitude) + math.min(40, Vector3.new(spot.X, 0, spot.Z).Magnitude) + now.random:NextNumber(0, 20)
		if score > most then
			best, most = at, score
		end
	end
	return best
end

function ProblemService.Elsewhere(from: Vector3): Vector3?
	return if job then elsewhere(job, from) else nil
end

-- A gust takes whatever is light with it.
function acts.Wind(now, _, index, first)
	if now.map then
		now.map.folder:SetAttribute("Gust", index) -- the arctic loses a fire to it
	end
	local look = if first then SmashService.Look() else nil
	if not look then
		return
	end
	local turn = Problems.gust(now.seed, index)
	local way = CapsuleService.Threshold:VectorToObjectSpace(Vector3.new(math.sin(turn), 0, math.cos(turn)))
	local crowd = outside()
	local left = 6
	for i, thing in look.state.plan.things do
		if left > 0 and not look.state.broken[i] and SmashService.Light(thing.kind) then
			for _, one in crowd do
				local x, z = toMap(one.root.Position)
				if (thing.x - x) ^ 2 + (thing.z - z) ^ 2 < 45 ^ 2 then
					SmashService.Knock(i, -way.X, way.Z)
					left -= 1
					break
				end
			end
		end
	end
end

-- Who is up and about, in the capsule or not.
local function standing(): { { player: Player, root: BasePart } }
	local list = {}
	for _, player in Players:GetPlayers() do
		local root, humanoid = Body.exposed(player), Body.humanoid(player)
		if root and humanoid and humanoid.Health > 0 then
			table.insert(list, { player = player, root = root })
		end
	end
	return list
end

-- What goes on all the time, without waves.
local steady: { [string]: (Job, number) -> () } = {}

-- Nobody is pulled out of the capsule, and nobody is tied to somebody who is in it.
function steady.Friendship(now, clock)
	local crowd, roots = standing(), {}
	for _, one in crowd do
		if not CapsuleService.Contains(one.root.Position) and not one.player:GetAttribute("Sheltered") then
			roots[one.player.UserId] = one.root
		end
	end
	local pact = now.pact
	if not pact then
		local ids = {}
		for _, player in Players:GetPlayers() do
			table.insert(ids, player.UserId)
		end
		pact = Bonds.pact(ids)
		now.pact = pact
	end
	local with, alone = (pact :: Bonds.Pact).with, (pact :: Bonds.Pact).alone
	for _, player in Players:GetPlayers() do -- who is down has no ribbon
		local humanoid = Body.humanoid(player)
		if not humanoid or humanoid.Health <= 0 or not Body.exposed(player) then
			player:SetAttribute("Ribbon", nil)
			player:SetAttribute("RibbonAt", nil)
			now.ties[player] = nil
		end
	end
	for _, one in crowd do
		local player, partner = one.player, with[one.player.UserId]
		local other = if partner then roots[partner] else nil
		local free = roots[player.UserId] ~= nil
		local tied: number? = nil
		if free and partner and other then
			local pair = math.min(player.UserId, partner)
			now.loose[pair] = not Bonds.holds(now.loose[pair] == true, ((other.Position - one.root.Position) * Vector3.new(1, 0, 1)).Magnitude)
			tied = if now.loose[pair] then nil else partner
		end
		local at: Vector3? = nil
		if player.UserId == alone then
			local holds = player:GetAttribute("Carrying") or player:GetAttribute("Holding")
			local tie = Bonds.tie(now.ties[player], if holds then one.root.Position else nil, clock)
			now.ties[player] = tie :: Bonds.Tie
			at = if free and tie and not tie.held then Vector3.new(tie.x, tie.y, tie.z) else nil
		else
			now.ties[player] = nil
		end
		if (tied or at) and not player:GetAttribute("Ribbon") and not player:GetAttribute("RibbonAt") then
			StateService.Tell(player, "Ribbon")
		end
		player:SetAttribute("Ribbon", tied)
		player:SetAttribute("RibbonAt", at)
	end
end

function steady.Tag(now, clock)
	local crowd, places = standing(), {}
	for _, one in crowd do
		local at = one.root.Position
		if not CapsuleService.Contains(at) and not one.player:GetAttribute("Sheltered") then
			table.insert(places, { id = one.player.UserId, x = at.X, y = at.Y, z = at.Z })
		end
	end
	local tag = now.tag or Bonds.tag(clock)
	now.tag = tag
	local before = tag.it
	if not Bonds.step(tag, clock, places, function(count)
		return now.random:NextInteger(1, count)
	end) then
		return
	end
	for _, player in Players:GetPlayers() do
		local it = player.UserId == tag.it
		player:SetAttribute("It", if it then true else nil)
		if it then
			StateService.Tell(player, "YouAreIt")
		elseif player.UserId == before then
			StateService.Tell(player, "NotIt")
		end
	end
end

-- Over the head of whoever stands there, up to 20 studs.
local function headroom(player: Player, root: BasePart): number
	local rules = RaycastParams.new()
	rules.FilterDescendantsInstances, rules.FilterType, rules.RespectCanCollide = { player.Character :: Instance }, Enum.RaycastFilterType.Exclude, true
	local hit = workspace:Raycast(root.Position, Vector3.yAxis * 20, rules)
	return if hit then hit.Distance else 20
end

local function inMap(now: Job, x: number, z: number): boolean
	return x * x + z * z >= Problems.Bubble.home ^ 2 and (now.floor == nil or Grid.open(now.floor, x, z))
end

-- Out of the bubble, whatever is in it.
local function burst(now: Job, index: number, clock: number)
	local bubble = table.remove(now.bubbles, index) :: Bubble
	local player = bubble.player
	if player then
		now.popped[player] = clock + Problems.Bubble.rest
		for _, name in { "Bubble", "BubbleHigh", "BubbleWay" } do
			player:SetAttribute(name, nil)
		end
	elseif bubble.loot then
		now.popped[bubble.loot] = clock + Problems.Bubble.rest
		for _, lying in StorageService.Lying() do
			if lying.id == bubble.loot then -- still in there, so down it comes
				local at = now.map.place(Vector3.new(bubble.x, 0, bubble.z)).Position
				StorageService.Return(bubble.loot, Vector3.new(at.X, bubble.floor, at.Z))
			end
		end
	end
	bubble.part:Destroy()
end

-- A jump pops the bubble. The client asks, and only its own.
function ProblemService.Pop(player: Player)
	local now = job
	for i, bubble in if now then now.bubbles else {} do
		if bubble.player == player then
			burst(now :: Job, i, workspace:GetServerTimeNow())
			return
		end
	end
end

local function blow(now: Job, clock: number)
	local rules = Problems.Bubble
	if #now.bubbles >= rules.most or #now.spots == 0 then
		return
	end
	local horns = now.horns
	if not horns then -- three old music boxes blow most of them, so that people see where they come from
		local found: { Vector3 }, words = {}, {}
		for i = 1, #now.spots do
			local spot = now.spots[(i * 7 + now.seed) % #now.spots + 1]
			if #found < 3 and not table.find(found, spot) and inMap(now, spot.X, spot.Z) then
				local at = now.map.place(Vector3.new(spot.X, 0, spot.Z)).Position
				table.insert(found, spot)
				table.insert(words, string.format("%.1f,%.1f,%.1f", at.X, Floor.at(at + Vector3.yAxis * 3), at.Z))
			end
		end
		horns, now.horns = found, found
		now.map.folder:SetAttribute("BubbleHorns", table.concat(words, ";"))
	end
	local from = if #horns > 0 and now.random:NextNumber() < 0.6 then horns else now.spots
	local spot = from[now.random:NextInteger(1, #from)]
	if not inMap(now, spot.X, spot.Z) then
		return
	end
	local turn = Problems.gust(now.seed, now.random:NextInteger(1, 1000))
	local part = Instance.new("Part")
	part.Name, part.Shape, part.Size = "Bubble", Enum.PartType.Ball, Vector3.one * 6
	part.Color, part.Material, part.Transparency = Color3.fromHex("BFE9FF"), Enum.Material.Glass, 0.65
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
	local ground = now.map.place(Vector3.new(spot.X, 0, spot.Z)).Position
	local floor = Floor.at(ground + Vector3.yAxis * 3)
	part.Position = Vector3.new(ground.X, floor + 3, ground.Z)
	part:AddTag("Glide")
	part.Parent = now.map.folder
	table.insert(now.bubbles, { part = part, x = spot.X, z = spot.Z, dx = math.sin(turn), dz = math.cos(turn), over = clock + rules.lives, high = 0, floor = floor })
end

-- Is there somebody or something to take in?
local function catch(now: Job, bubble: Bubble, clock: number)
	local rules = Problems.Bubble
	local function close(x: number, z: number): boolean
		return (x - bubble.x) ^ 2 + (z - bubble.z) ^ 2 < rules.reach ^ 2
	end
	for _, one in standing() do
		local player, root = one.player, one.root
		local x, z = toMap(root.Position)
		local humanoid = Body.humanoid(player) :: Humanoid
		if not close(x, z) or math.abs(root.Position.Y - bubble.floor - 3) > 4 or clock < (now.popped[player] or 0) or humanoid.SeatPart
			or CapsuleService.Home(root.Position) or root:FindFirstChild("Carried") or player:GetAttribute("Carrying") or root.Anchored then
			continue
		end
		local high = Problems.rise(headroom(player, root))
		if high then
			bubble.player, bubble.over, bubble.high = player, clock + rules.lifts, high
			bubble.part:SetAttribute("Around", player.UserId) -- screens keep it round them, see GlideController
			local way = now.map.place(Vector3.new(bubble.x + bubble.dx, 0, bubble.z + bubble.dz)).Position - now.map.place(Vector3.new(bubble.x, 0, bubble.z)).Position
			player:SetAttribute("BubbleHigh", root.Position.Y + high)
			player:SetAttribute("BubbleWay", way * rules.drift)
			player:SetAttribute("Bubble", bubble.over)
			return
		end
	end
	for _, lying in StorageService.Lying() do
		local x, z = toMap(lying.position)
		if close(x, z) and clock >= (now.popped[lying.id] or 0) then
			bubble.loot, bubble.over, bubble.high = lying.id, clock + rules.lifts, 8
			return
		end
	end
	for _, one in CreatureService.Hunters() do
		if close(one.x, one.z) and not one.walls and not one.under and clock >= (now.popped[one.hunter] or 0) and one.hunter.mind.kind and one.hunter.mind.kind.own ~= "Whirl" then
			now.popped[one.hunter] = clock + rules.lifts + rules.rest
			CreatureService.Float(one.hunter, rules.lifts, 8)
			bubble.over = clock + 0.4 -- it goes along without the picture
			return
		end
	end
end

function steady.Bubbles(now, clock)
	local rules = Problems.Bubble
	local dt = math.clamp(clock - (now.at or clock), 0, 0.3)
	now.at = clock
	if not now.floor and now.map.plan and now.map.layout then
		now.floor = Grid.new(now.map.layout, now.map.plan, 1)
	end
	blow(now, clock)
	for i = #now.bubbles, 1, -1 do
		local bubble = now.bubbles[i]
		local player = bubble.player
		if player then
			local root, humanoid = Body.exposed(player), Body.humanoid(player)
			if not root or not humanoid or humanoid.Health <= 0 or root.Anchored or clock >= bubble.over then
				burst(now, i, clock)
				continue
			end
			local x, z = toMap(root.Position)
			if not inMap(now, x, z) then -- never over the edge, and never to the capsule
				burst(now, i, clock)
				continue
			end
			bubble.x, bubble.z = x, z
			bubble.part.Position = root.Position
		elseif clock >= bubble.over then
			burst(now, i, clock)
		else
			local x, z = bubble.x + bubble.dx * rules.drift * dt, bubble.z + bubble.dz * rules.drift * dt
			if inMap(now, x, z) then
				bubble.x, bubble.z = x, z
			else
				bubble.dx, bubble.dz = -bubble.dx, -bubble.dz
			end
			local at = now.map.place(Vector3.new(bubble.x, 0, bubble.z)).Position
			if bubble.loot then
				local there = false
				for _, lying in StorageService.Lying() do
					there = there or lying.id == bubble.loot
				end
				if not there then -- somebody picked it out of the air
					bubble.loot = nil
					burst(now, i, clock)
					continue
				end
				local high = bubble.high * math.clamp((bubble.over - clock) * 2, 0, 1) * math.clamp((rules.lifts - (bubble.over - clock)) / 1.2, 0, 1)
				StorageService.Float(bubble.loot, Vector3.new(at.X, bubble.floor + high, at.Z))
				bubble.part.Position = Vector3.new(at.X, bubble.floor + high + 1, at.Z)
			else
				bubble.floor = Floor.at(Vector3.new(at.X, bubble.floor + 4, at.Z))
				bubble.part.Position = Vector3.new(at.X, bubble.floor + 3, at.Z)
				catch(now, bubble, clock)
			end
		end
	end
end

-- Beside a fire or a warm lamp.
local function warm(now: Job, position: Vector3): boolean
	local x, z = toMap(position)
	if CreatureService.Warm(x, z) then
		return true
	end
	local lamps = now.map.folder:FindFirstChild("HeatLamps")
	for _, lamp in if lamps then lamps:GetChildren() else {} do
		if lamp.Name == "HeatLamp" and ((lamp :: BasePart).Position - position).Magnitude < 12 then
			return true
		end
	end
	return false
end

function steady.Birthday(now, clock)
	local crowd = standing()
	local dt = math.clamp(clock - (now.waxAt or clock), 0, 0.5)
	now.waxAt = clock
	local seen: { [Player]: boolean } = {}
	for _, one in crowd do
		local player, root = one.player, one.root
		seen[player] = true
		local candle = now.candles[player]
		if not candle then
			candle = Candles.new()
			now.candles[player] = candle
			player:SetAttribute("Candle", true)
		end
		local mine = candle :: Candles.Candle
		if not CapsuleService.Contains(root.Position) then -- it does not burn down in the capsule
			local friend = false
			for _, other in crowd do
				friend = friend or other.player ~= player and (other.root.Position - root.Position).Magnitude <= Candles.Birthday.friend
			end
			local still = (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude < Candles.Birthday.holds
			local what = Candles.birthday(mine, dt, { friend = friend, still = still, warm = warm(now, root.Position) })
			if what == "Out" then
				player:SetAttribute("Candle", false)
				for _, other in Players:GetPlayers() do
					StateService.Tell(other, "HappyBirthday", player.DisplayName)
				end
				if not player:GetAttribute("Sheltered") then
					CreatureService.Noise("Song", root.Position, Candles.Birthday.song)
				end
			elseif what == "Lit" then
				player:SetAttribute("Candle", true)
			end
		end
		player:SetAttribute("Wax", math.ceil(mine.left))
	end
	for player in now.candles do
		if not seen[player] then
			now.candles[player] = nil
			player:SetAttribute("Candle", nil)
			player:SetAttribute("Wax", nil)
		end
	end
end

local function grid(now: Job): Grid.Floor?
	if not sheet and now.map.plan and now.map.layout then
		sheet = Grid.new(now.map.layout, now.map.plan, 1)
		SmashService.Watch(sheet, 1)
	end
	return sheet
end

-- May this player suddenly stand somewhere else? See Homeward.
local function movable(player: Player, root: BasePart): boolean
	local x, z = toMap(root.Position)
	return Homeward.moves(Homeward.of(player, root, x, z))
end

-- Whoever may be moved trades places with the others. The last one left only gets a short hop, never away from the capsule.
function acts.Swap(now, _, _, first)
	if not first then
		return
	end
	local list, places = {}, {}
	for _, one in outside() do
		local character = loose(one.player)
		if character and movable(one.player, one.root) and not one.player:GetAttribute("Passage") then
			table.insert(list, one)
			table.insert(places, character:GetPivot())
		end
	end
	local order = Problems.swap(#list)
	for i, one in list do
		local to = places[order[i]]
		if #list == 1 then
			local floor = grid(now)
			local x, z = toMap(one.root.Position)
			home = home or floor and Homeward.map(floor)
			local spot = if floor and home and not Floor.up(one.root.Position) then Homeward.hop(floor, home, { x = x, z = z }, now.random, CreatureService.Hunters()) else nil
			if not spot then
				return
			end
			local at = now.map.place(Vector3.new(spot.x, 0, spot.z)).Position
			local up = Floor.at(at + Vector3.yAxis * 3) - Floor.at(one.root.Position)
			to = CFrame.new(at.X, one.root.Position.Y + up + 0.2, at.Z) * one.root.CFrame.Rotation
		end
		Body.unseat(one.player.Character :: Model)
		;(one.player.Character :: Model):PivotTo(to)
		one.root.AssemblyLinearVelocity = Vector3.zero
		StateService.Tell(one.player, "Swapped")
	end
end

local function stays(now: Job, player: Player, root: BasePart): boolean -- in a doorway, or crouched
	if player:GetAttribute("Gait") == "Sneak" then
		return true
	end
	local floor = grid(now)
	local x, z = toMap(root.Position)
	return floor ~= nil and Problems.doorway(function(ax: number, az: number): boolean
		return Grid.open(floor :: Grid.Floor, ax, az)
	end, x, z)
end

-- Loose things slide, one tall thing topples over and, the first time, a wall cracks open.
local function havoc(now: Job, index: number)
	local rules, floor = Problems.Shake, grid(now)
	for _, lying in StorageService.Lying() do
		local turn = now.random:NextNumber(0, math.pi * 2)
		local to = lying.position + Vector3.new(math.cos(turn), 0, math.sin(turn)) * rules.slide
		local x, z = toMap(to)
		if floor and Grid.open(floor, x, z) and math.sqrt(x * x + z * z) > rules.home then
			StorageService.Return(lying.id, Vector3.new(to.X, Floor.at(to), to.Z))
		end
	end
	local crew = outside()
	if #crew == 0 then
		return
	end
	local one = crew[now.random:NextInteger(1, #crew)]
	local x, z = toMap(one.root.Position)
	local tallest: any = nil
	for _, thing in SmashService.Near(x, z, rules.topples) do
		if not tallest or thing.h > tallest.h then
			tallest = thing
		end
	end
	if tallest then
		SmashService.Knock(tallest.index, tallest.x, tallest.z + 1)
	end
	if index == 0 and #now.spots > 0 then
		local wx, wz = toMap(now.spots[now.random:NextInteger(1, #now.spots)])
		if math.sqrt(wx * wx + wz * wz) > rules.home then
			SmashService.Breach(wx, wz, 14)
		end
	end
end

function acts.Earthquake(now, clock, index, first)
	if first then
		havoc(now, index)
	end
	for _, one in outside() do
		local player = one.player
		if clock >= (fallen[player] or 0) + Problems.Shake.up and not stays(now, player, one.root) then
			fallen[player] = clock + Problems.Shake.falls
			player:SetAttribute("Fallen", clock + Problems.Shake.falls)
			Body.unseat(player.Character :: Model)
			StateService.Tell(player, "Shaken")
		end
	end
end

function steady.Gold(now, _)
	for _, player in Players:GetPlayers() do
		local mine = gilded[player] or {}
		gilded[player] = mine
		local held = StorageService.Held(player)
		local root = Body.exposed(player)
		-- Only the first time it is picked up out there. What has been in somebody's hands aboard never turns, and tools do not either.
		if held and root and held.kind:sub(1, 4) ~= "Tool" and not (held :: any).golden then
			(held :: any).golden = true
			if not CapsuleService.Contains(root.Position) and not StorageService.Old(held.id) then
				StorageService.Gild(held, math.floor(held.value * Problems.Golden.more + 0.5))
				mine[held.id] = true
				StorageService.Refresh(player)
				StateService.Tell(player, "Golden")
			end
		end
		local count = 0
		for id in mine do
			local item = Ledger.get(StorageService.Ledger(), id)
			if item and item.owner == player.UserId then
				count += 1
			end
		end
		if (player:GetAttribute("Golden") or 0) ~= count then
			player:SetAttribute("Golden", count)
		end
	end
end

-- A monster touches somebody while everything turns to gold. True once for each of them.
function ProblemService.Golden(player: Player): boolean
	if not job or not job.openAt or not table.find(job.twists, "Gold") or statues[player] then
		return false
	end
	statues[player] = true
	StateService.Tell(player, "Statued")
	return true
end

-- The song: everybody dances and nobody hunts. Whoever stands still in the last second gets the spotlight.
function acts.Dance(now, clock, index, first)
	local wave = Problems.wave("Dance", now.seed, clock - (now.openAt :: number))
	if first then
		CreatureService.Pin(wave.left)
		for _, one in outside() do
			one.player:SetAttribute("Dancing", clock + wave.left)
			one.player:SetAttribute("Spotlit", nil)
		end
	end
	if wave.left > Problems.Song.still then
		return
	end
	for _, one in outside() do
		if not one.player:GetAttribute("Spotlit") and (one.root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude < Problems.Song.holds then
			one.player:SetAttribute("Spotlit", clock + 3)
			StateService.Tell(one.player, "Spotlit")
			CreatureService.Noise("Song", one.root.Position, Problems.Song.loud)
		end
	end
end

-- Whoever is held, carried, sitting or hidden stays where they are.
function steady.Lag(_, clock)
	for _, player in Players:GetPlayers() do
		local character, root = loose(player)
		local list = past[player] or {}
		past[player] = list
		if character and root and not CapsuleService.Contains(root.Position) then
			Problems.remember(list, clock, { character = character, at = character:GetPivot() })
		else
			table.clear(list) -- nobody is taken back to before this
		end
	end
	for _, one in CreatureService.Hunters() do
		local mind = one.hunter.mind
		local list = past[mind] or {}
		past[mind] = list
		Problems.remember(list, clock, { x = mind.x, z = mind.z })
	end
end

-- Everybody, monsters too, stands where they were. Nothing on the floor changes. Whoever is close to the capsule or has their arms full
-- keeps the way they have made.
function acts.Lag(now, clock, _, first)
	if not first then
		return
	end
	local floor, back = grid(now), clock - Problems.Lag.back
	for _, player in Players:GetPlayers() do
		local character, root = loose(player)
		local was = past[player] and Problems.recall(past[player], back)
		if character and root and was and was.character == character and movable(player, root) and not CapsuleService.Contains(root.Position) and not CapsuleService.Contains(was.at.Position) then
			local x, z = toMap(was.at.Position)
			if not floor or Grid.open(floor, x, z) then
				character:PivotTo(was.at)
				root.AssemblyLinearVelocity = Vector3.zero
				StateService.Tell(player, "Lagged")
			end
		end
	end
	for _, one in CreatureService.Hunters() do
		local mind = one.hunter.mind
		local was = past[mind] and Problems.recall(past[mind], back)
		local world = one.hunter.world
		if was and mind.mode ~= "Air" and mind.mode ~= "Gone" and mind.mode ~= "Vanish" and (not world or Grid.open(world.floor, was.x, was.z)) then
			mind.x, mind.z, mind.way, mind.step = was.x, was.z, {}, 1
		end
	end
	table.clear(past)
end

-- Red: monsters stop, and whoever moves is honked at and slips, once in each red.
function acts.TrafficLight(now, clock, index, first)
	local wave = Problems.wave("TrafficLight", now.seed, clock - (now.openAt :: number))
	if first then
		CreatureService.Pin(wave.left)
		table.clear(honked)
	end
	if ((Problems.Kinds.TrafficLight.wave :: any).lasts :: number) - wave.left < Problems.Red.grace then
		return
	end
	for _, one in outside() do
		local velocity = one.root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
		if honked[one.player] ~= index and strides(one) > Problems.Move then
			honked[one.player] = index
			CreatureService.Noise("Song", one.root.Position, Problems.Red.honk)
			StateService.Tell(one.player, "Slipped", velocity.Unit)
			StateService.Tell(one.player, "RedHonk")
		end
	end
end

local function dusty(now: Job, x: number, z: number): boolean
	for _, thing in (now.map.plan and now.map.plan.things) or {} do
		local near = (thing.x - x) ^ 2 + (thing.z - z) ^ 2 < Problems.Sneeze.near ^ 2
		for _, word in Problems.Dusty do
			if near and string.find(thing.kind, word) then
				return true
			end
		end
	end
	return false
end

-- Loose things in front fly, small monsters tumble, colleagues are blown back and so is the sneezer.
local function sneeze(now: Job, player: Player, root: BasePart)
	local rules = Problems.Sneeze
	local x, z = toMap(root.Position)
	local look = CapsuleService.Threshold:VectorToObjectSpace(root.CFrame.LookVector * Vector3.new(1, 0, 1))
	if look.Magnitude < 0.1 then
		return
	end
	local dx, dz = -look.Unit.X, look.Unit.Z
	local way = (root.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit
	local floor = grid(now)
	for _, lying in StorageService.Lying() do
		local lx, lz = toMap(lying.position)
		if not lying.heavy and not CapsuleService.Contains(lying.position) and Problems.ahead(x, z, dx, dz, lx, lz) then
			local to = lying.position + way * rules.fling
			local tx, tz = toMap(to)
			if (not floor or Grid.open(floor, tx, tz)) and tx * tx + tz * tz > rules.home ^ 2 and not CapsuleService.Contains(to) then
				StorageService.Return(lying.id, Vector3.new(to.X, Floor.at(to), to.Z))
			end
		end
	end
	CreatureService.Tumble(function(px: number, pz: number): boolean
		return Problems.ahead(x, z, dx, dz, px, pz)
	end, rules.tumble)
	for _, one in outside() do
		local ox, oz = toMap(one.root.Position)
		if one.player ~= player and Problems.ahead(x, z, dx, dz, ox, oz) then
			StateService.Tell(one.player, "Blown", way)
		end
	end
	CreatureService.Noise("Clatter", root.Position, 60)
	StateService.Tell(player, "Sneezed", -way)
end

function steady.Sneeze(now, clock)
	local rules = Problems.Sneeze
	local dt = math.clamp(clock - (now.sneezeAt or clock), 0, 0.3)
	now.sneezeAt = clock
	for _, one in outside() do
		local player, root = one.player, one.root
		local nose = noses[player]
		if not nose then
			nose = { left = rules.first + sneezed * rules.gap, tickled = false }
			noses[player], sneezed = nose, sneezed + 1
		end
		local x, z = toMap(root.Position)
		nose.left -= dt * (if dusty(now, x, z) then rules.fast else 1)
		if nose.left <= rules.tickle and not nose.tickled then
			nose.tickled = true
			player:SetAttribute("Tickle", true)
			StateService.Tell(player, "Tickle")
		end
		if nose.left <= 0 then
			nose.left, nose.tickled = now.random:NextNumber(rules.least, rules.most), false
			player:SetAttribute("Tickle", nil)
			if loose(player) then
				sneeze(now, player, root)
			end
		end
	end
	for player in noses do
		if not player.Parent then
			noses[player] = nil
		end
	end
end

-- What a problem writes on the map for the screens besides its own name.
local WRITTEN = { "Gust", "BubbleHorns", "SnowDeep", "Trod", "Ball", "Announced", "Question", "QuizRight", "QuizOver" }

-- The red pen: everything that goes on stops at once, and nothing of it stays behind. Load and Open start what is left again.
function ProblemService.Clear()
	local now = job
	if not now then
		return
	end
	local folder = now.map.folder
	for i = #now.bubbles, 1, -1 do
		burst(now, i, workspace:GetServerTimeNow())
	end
	ProblemService.Unload()
	for _, id in now.twists do
		if Problems.Kinds[id] then
			folder:SetAttribute(id, nil)
		end
	end
	for _, name in WRITTEN do
		folder:SetAttribute(name, nil)
	end
	for _, part in folder:GetChildren() do
		if part.Name == "Horn" then
			part:Destroy()
		end
	end
end

function ProblemService.Step(clock: number)
	local now = job
	if not now or not now.openAt then
		return
	end
	Meet.step(clock, clock - now.openAt, outside)
	AilmentService.Step(clock, now.openAt, outside)
	BotherService.Step(clock, now.openAt, outside)
	for _, id in now.twists do
		if steady[id] then
			steady[id](now, clock)
		end
		if acts[id] then
			local since = clock - now.openAt
			local wave = Problems.wave(id, now.seed, since)
			local lasts = ((Problems.Kinds[id].wave :: any).lasts) :: number
			if wave.step == "On" and (id ~= "Freeze" or lasts - wave.left > Problems.Grace) then
				local first = now.done[id] ~= wave.index
				now.done[id] = wave.index
				acts[id](now, clock, wave.index, first)
			end
		end
	end
end

return ProblemService
