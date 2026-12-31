--!strict
-- Makes the problems of a contract happen: puddles of lava, meteors, swapped places, the whistle and tiny people. What they are and when
-- they come is in Problems. Wind, fog, water and mirrored controls only touch the own screen or character, see ProblemController.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AilmentService = require(script.Parent.AilmentService)
local Bonds = require(game:GetService("ReplicatedStorage").Run.Bonds)
local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local CreatureService = require(script.Parent.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local Problems = require(ReplicatedStorage.Run.Problems)
local SmashService = require(script.Parent.SmashService)
local StateService = require(script.Parent.StateService)
local StrikeService = require(script.Parent.StrikeService)

local ProblemService = {}

ProblemService.Hit = nil :: ((Player, number, string) -> ())? -- set by ContractService: who, how much health, and the notice

type Job = { map: any, twists: { string }, seed: number, spots: { Vector3 }, random: Random, openAt: number?, done: { [string]: number }, caught: { [Player]: boolean }, tag: Bonds.Tag?, pact: Bonds.Pact?, loose: { [number]: boolean }, ties: { [Player]: Bonds.Tie } }
local job: Job?

-- Sheltered: in the tomb of the desert, far away from everything that happens on the map.
local function outside(): { { player: Player, root: BasePart } }
	local list = {}
	for _, player in Players:GetPlayers() do
		local root = Body.root(player)
		if root and not CapsuleService.Contains(root.Position) and not player:GetAttribute("Sheltered") then
			table.insert(list, { player = player, root = root })
		end
	end
	return list
end

local function toMap(position: Vector3): (number, number)
	local at = CapsuleService.Threshold:PointToObjectSpace(position)
	return -at.X, at.Z
end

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
	AilmentService.Unload()
	if job then
		for _, player in Players:GetPlayers() do
			resize(player, 1)
			for _, name in { "Ribbon", "RibbonAt", "It" } do
				player:SetAttribute(name, nil)
			end
		end
	end
	job = nil
end

-- spots: free places on the floor, in map space.
function ProblemService.Load(map: any, sheet: any, spots: { Vector3 })
	ProblemService.Unload()
	job = { map = map, twists = sheet.twists, seed = sheet.seed, spots = spots, random = Random.new(sheet.seed + 59), openAt = nil, done = {}, caught = {}, tag = nil, pact = nil, loose = {}, ties = {} }
	for _, id in sheet.twists do
		if Problems.Kinds[id] then
			map.folder:SetAttribute(id, true)
		end
	end
	map.folder:SetAttribute("Seed", sheet.seed)
	AilmentService.Load(map, sheet.twists, sheet.seed, spots)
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

-- How fast everybody walks today.
function ProblemService.Legs(player: Player?): number
	return if job and job.openAt then Problems.factor(job.twists, "legs") * AilmentService.Legs(player) else 1
end

local acts: { [string]: (Job, number, number, boolean) -> () } = {} -- job, clock, which wave, and is this its first moment

local function puddle(now: Job, clock: number, x: number, z: number)
	local lava = Problems.Lava
	StrikeService.Add({ kind = "Lava", x = x, z = z, radius = now.random:NextNumber(lava.least, lava.most), lands = clock + lava.warn, lasts = lava.lasts, hurts = lava.hurts, why = "Lava" })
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
		local pace = (one.root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
		if pace > Problems.Move and not now.caught[one.player] and not (Body.humanoid(one.player) :: Humanoid).Sit then
			now.caught[one.player] = true
			CreatureService.Noise("Clatter", one.root.Position, Problems.Shout)
			if ProblemService.Hit then
				ProblemService.Hit(one.player, Problems.Caught, "Moved")
			end
		end
	end
end

-- A free place far away from whatever hunts, from the capsule and from here.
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

function acts.Swap(now, _, _, first)
	if not first then
		return
	end
	local list, places = {}, {}
	for _, one in outside() do
		if not CapsuleService.Home(one.root.Position) and not one.player:GetAttribute("Passage") then -- nobody is taken from the capsule or its door
			table.insert(list, one)
		end
	end
	for i, one in list do
		places[i] = (one.player.Character :: Model):GetPivot()
	end
	local order = Problems.swap(#list)
	for i, one in list do
		local to = places[order[i]]
		if #list == 1 then
			local spot = elsewhere(now, one.root.Position)
			to = if spot then CFrame.new(spot.X, one.root.Position.Y + Floor.at(spot) - Floor.at(one.root.Position), spot.Z) * one.root.CFrame.Rotation else to
		end
		Body.unseat(one.player.Character :: Model)
		;(one.player.Character :: Model):PivotTo(to)
		one.root.AssemblyLinearVelocity = Vector3.zero
		StateService.Tell(one.player, "Swapped")
	end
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
		local root, humanoid = Body.root(player), Body.humanoid(player)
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
		if not humanoid or humanoid.Health <= 0 or not Body.root(player) then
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

function ProblemService.Step(clock: number)
	local now = job
	if not now or not now.openAt then
		return
	end
	AilmentService.Step(clock, now.openAt, outside)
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
