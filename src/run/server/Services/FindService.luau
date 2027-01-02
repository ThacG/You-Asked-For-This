--!strict
-- What the rare finds of a map do. Finds has the rows, Secrets put them into the plan, FindController shows them. Everything is decided
-- here: who is close enough, how often it works, what comes out. In Studio the Workspace attribute DevFind forces one.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Access = require(script.Parent.Parent.DepthAccess)
local Body = require(script.Parent.Parent.Body)
local Candy = require(game:GetService("ReplicatedStorage").Run.Candy)
local CapsuleService = require(script.Parent.CapsuleService)
local Floor = require(script.Parent.Parent.Floor)
local CompassService = require(script.Parent.CompassService)
local CreatureService = require(script.Parent.CreatureService)
local Deep = require(ReplicatedStorage.Run.Deep)
local Finds = require(ReplicatedStorage.Run.Finds)
local Furniture = require(ReplicatedStorage.Run.Furniture)
local Jokes = require(ReplicatedStorage.Common.Jokes)
local LootArt = require(ReplicatedStorage.Run.LootArt)
local Moon = require(ReplicatedStorage.Run.Moon)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local ShopDress = require(script.Parent.Parent.Maps.ShopDress)
local StateService = require(script.Parent.StateService)
local StorageService = require(script.Parent.StorageService)
local Volcano = require(ReplicatedStorage.Run.Volcano)
local World = require(script.Parent.DepthWorld)
local Zoo = require(ReplicatedStorage.Run.Zoo)
local Tally = require(script.Parent.Parent.Tally)

Finds.Ready = function(kind: string): boolean
	return ShopDress.Load() and ShopDress.Has(kind)
end

local FindService = {}

FindService.Whistle = nil :: (() -> ())? -- set by ZooActs: shuts every gate
FindService.Thirteen = nil :: (() -> ())? -- set by RideActs: hangs car thirteen on the train
FindService.Target = nil :: (() -> Vector3?)? -- set by ContractService: where the objective is

type Shy = { body: Model, x: number, z: number, way: number, trust: { [any]: number }, last: number?, open: (number, number) -> boolean }
type Golf = { ball: BasePart, open: (number, number) -> boolean, from: { x: number, z: number }?, to: { x: number, z: number }?, since: number?, by: Player? }
type Item = {
	row: Finds.Find, act: { [string]: any }, at: any, part: BasePart, prompt: ProximityPrompt?, home: Instance?, stand: CFrame,
	used: number, readyAt: number, met: boolean, shy: Shy?, golf: Golf?, gone: boolean, had: { [number]: boolean }, warm: number?, cake: Candy.Cake?, candles: { BasePart }?, lifted: { [Player]: number }?, player: Player?, playing: number?, passes: number?, passAt: number?, still: { [Player]: { at: Vector3, since: number } }?, talks: { by: Player, since: number, line: number }?,
}
type Scene = { map: any, ctx: any, reward: number, random: Random, items: { Item }, lookAt: number, seeUntil: number, bestUntil: number?, hushUntil: number, hush: number }
local scene: Scene?

local BEAT = 0.5 -- seconds between two looks around

local function everybody(reason: string)
	Tally.secret(Players:GetPlayers(), reason)
	for _, player in Players:GetPlayers() do
		StateService.Tell(player, reason)
	end
end

local function close(item: Item)
	item.gone = true
	if item.prompt then
		item.prompt.Enabled = false
	end
	item.part:SetAttribute("Gone", true)
	for _, candle in item.candles or {} do
		local prompt = candle:FindFirstChildOfClass("ProximityPrompt")
		if prompt then
			prompt.Enabled = false
		end
	end
end

local function did(item: Item) -- clients show it once for every count
	item.part:SetAttribute("Did", (item.part:GetAttribute("Did") or 0) + 1)
end

local acts: { [string]: (Scene, Item, Player?) -> () } = {}

function acts.Chest(now, item, player)
	if item.used > 0 then
		return
	end
	item.used = 1
	did(item)
	close(item)
	local kinds = Finds.gifts(item.row, now.random, if RunService:IsStudio() then nil else LootArt.ready)
	for i, kind in kinds do
		local x = item.at.x + item.at.outX * 3 + item.at.outZ * (i - (#kinds + 1) / 2) * 1.9
		local z = item.at.z + item.at.outZ * 3 + item.at.outX * (i - (#kinds + 1) / 2) * 1.9
		local at = now.map.place(Vector3.new(x, LootArt.height(kind) / 2 - 0.05, z)) * CFrame.Angles(0, now.random:NextNumber(0, 6.28), 0)
		StorageService.Spawn(kind, math.floor(RunConfig.Loot[kind].value * now.reward + 0.5), at)
	end
	if player then
		StateService.Tell(player, "FindOpened")
	end
end

function acts.Dig(now, item, player)
	if item.used == 0 then
		ShopDress.Put(now.map.folder, "TreasureChestOpen", now.map.place(Vector3.new(item.at.x, -0.6, item.at.z)), nil, true) -- half out of the ground
		CreatureService.Noise("Clatter", item.part.Position, 50)
		acts.Chest(now, item, player)
	end
end

function acts.Feast(_, item, player)
	local ate = false
	for _, mate in Players:GetPlayers() do
		local humanoid = Body.humanoid(mate)
		if humanoid and not item.had[mate.UserId] and humanoid.Health < humanoid.MaxHealth and Body.near(mate, item.part.Position, item.act.reach) then
			item.had[mate.UserId], ate = true, true
			humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + item.act.heal)
			mate:SetAttribute("Fed", (mate:GetAttribute("Fed") or 0) + 1)
			StateService.Tell(mate, "FindFed")
			Tally.add(mate, "Eat")
		end
	end
	if ate then
		did(item)
	elseif player then
		StateService.Tell(player, "FindFull")
	end
end

-- Eight candles around the cake, each with a prompt of its own. All of them out within the time, and it opens.
local function relit(item: Item)
	for _, candle in item.candles :: { BasePart } do
		candle:SetAttribute("Out", nil)
		local prompt = candle:FindFirstChildOfClass("ProximityPrompt")
		if prompt then
			prompt.Enabled = true
		end
	end
end

function acts.Candle(now, item, player)
	local cake = item.cake :: Candy.Cake
	if item.gone or not player then
		return
	end
	local root, which, near = Body.root(player), nil :: number?, math.huge
	for i, candle in item.candles :: { BasePart } do -- the one they stand at
		local far = if root then (root.Position - candle.Position).Magnitude else math.huge
		if far < near and not cake.out[i] then
			which, near = i, far
		end
	end
	if not which or near > 12 then
		return
	end
	if Candy.relight(cake, workspace:GetServerTimeNow()) then
		relit(item)
	end
	local first = cake.since == nil
	local done = Candy.blow(cake, which, workspace:GetServerTimeNow())
	local candle = (item.candles :: { BasePart })[which]
	candle:SetAttribute("Out", true)
	local prompt = candle:FindFirstChildOfClass("ProximityPrompt")
	if prompt then
		prompt.Enabled = false
	end
	if done then
		item.part:SetAttribute("Open", true)
		StateService.Tell(player, "CakeOpen")
		acts.Chest(now, item)
	elseif first then
		StateService.Tell(player, "CakeLit")
	end
end

local function candles(now: Scene, item: Item)
	local row = Furniture.List[item.row.main :: string]
	item.cake, item.candles = Candy.cake(), {}
	for i = 1, Candy.Candles do
		local candle = Instance.new("Part")
		candle.Name, candle.Size, candle.Color = "Candle", Vector3.new(0.8, 2.4, 0.8), Color3.fromHex("FFF3D0")
		candle.Anchored, candle.CanCollide, candle.CanTouch, candle.CanQuery = true, false, false, false
		local cx, cz = item.at.x - item.at.outX * row.w / 2, item.at.z - item.at.outZ * row.d / 2 -- the middle of the cake
		local px, pz = Candy.candle(cx, cz, row.w, i)
		candle.CFrame = now.map.place(Vector3.new(px, 3, pz))
		CollectionService:AddTag(candle, "CandyCandle") -- clients give it its flame
		candle.Parent = now.map.folder
		local prompt = World.prompt(now.ctx, candle, "Candle", "Blow", 0.3, function(player)
			if scene == now then
				acts.Candle(now, item, player)
			end
		end)
		prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 9, false
		table.insert(item.candles :: { BasePart }, candle)
	end
end

-- Whoever stands in the lemonade goes up. Their client throws them, and lets them glide.
local function spring(item: Item, clock: number)
	local lifted = item.lifted or {}
	item.lifted = lifted
	for _, player in Players:GetPlayers() do
		local root = Body.root(player)
		if root and clock >= (lifted[player] or 0) and Vector3.new(root.Position.X - item.part.Position.X, 0, root.Position.Z - item.part.Position.Z).Magnitude <= Candy.Spring.reach and math.abs(root.Position.Y - item.part.Position.Y) < 8 then
			lifted[player] = clock + Candy.Spring.rest
			player:SetAttribute("Geyser", clock)
			did(item)
		end
	end
end

-- With the objective, a teammate or a bag of the task nobody fits through, so it never replaces the way home.
-- One terrace up, or two where the lava has the next one already.
local function uphill(now: Scene, x: number, z: number): (number?, number?)
	local land, level = now.map.plan.volcano, now.map.folder:GetAttribute("LavaLevel") or Volcano.Low
	local ux, uz = Volcano.up(land, x, z)
	while ux and uz and Volcano.floor(Volcano.terrace(uz)) <= level do
		ux, uz = Volcano.up(land, ux, uz)
	end
	return ux, uz
end

-- The head sneezes: whatever is loose in front of it flies uphill, and so does whoever stands there.
function acts.Sneeze(now, item, player)
	if item.used > 0 then
		return
	end
	local function blown(position: Vector3): (number?, number?)
		local x, z = Floor.map(position)
		local dx, dz = x - item.at.x, z - item.at.z
		local along = dx * item.at.outX + dz * item.at.outZ
		local aside = math.abs(dx * item.at.outZ - dz * item.at.outX)
		if along < -2 or along > item.act.reach or aside > 4 + along * 0.6 then
			return nil, nil
		end
		return uphill(now, x, z)
	end
	for _, lying in StorageService.Lying() do
		local x, z = blown(lying.position)
		if x and z then
			StorageService.Return(lying.id, now.map.place(Vector3.new(x, -0.1, z)).Position)
		end
	end
	for _, other in Players:GetPlayers() do
		local character, root, humanoid = other.Character, Body.root(other), Body.humanoid(other)
		local x, z = nil :: number?, nil :: number?
		if character and root and humanoid and humanoid.Health > 0 then
			x, z = blown(root.Position)
		end
		if x and z then
			Body.unseat(character :: Model)
			local at = now.map.place(Vector3.new(x, -0.1, z));
			(character :: Model):PivotTo(at * CFrame.new(0, (humanoid :: Humanoid).HipHeight + (root :: BasePart).Size.Y / 2 + 0.3, 0))
		end
	end
	for _, beast in CreatureService.Hunters() do
		local x, z = blown(now.map.place(Vector3.new(beast.x, 0, beast.z)).Position)
		if x and z and not beast.walls and not beast.under and (beast.body or 3) < Volcano.Big then
			CreatureService.Dunk(beast.hunter, x, z, 2)
		end
	end
	acts.Chest(now, item) -- out comes a treasure
	everybody("FindSneeze")
end

-- The clam of the deep: a hand in time gets the pearl, a late one is held for a moment. DeepActs holds them.
function acts.Clam(now, item, player)
	if not player then
		return
	end
	local clock = workspace:GetServerTimeNow()
	local what = Deep.clam(clock)
	if what == "Pearl" then
		acts.Chest(now, item, player)
	elseif what == "Caught" then
		item.readyAt = clock + Deep.ClamHeld
		player:SetAttribute("Clammed", clock + Deep.ClamHeld)
		did(item)
		StateService.Tell(player, "FindClamHeld")
	else
		item.readyAt = clock + 1
		StateService.Tell(player, "FindClamShut")
	end
end

-- The whale: it passes once. DeepActs fills the air and moves what lies under its shadow.
function acts.Whale(now, item)
	now.map.folder:SetAttribute("SongX", item.at.x)
	now.map.folder:SetAttribute("SongZ", item.at.z)
	now.map.folder:SetAttribute("SongAt", now.map.place(Vector3.new(item.at.x, 0, item.at.z)).Position) -- where screens draw it
	now.map.folder:SetAttribute("Song", workspace:GetServerTimeNow())
	close(item)
	everybody("Find" .. item.row.id)
end

-- The nest: a warm egg and a ring of twigs around it.
local function nest(now: Scene, at: any)
	local spot = now.map.place(Vector3.new(at.x, -0.1, at.z))
	for i = 1, 10 do
		local turn = i / 10 * math.pi * 2
		local twig = Instance.new("Part")
		twig.Name, twig.Size, twig.Color, twig.Material = "Twig", Vector3.new(1.6, 0.6, 0.5), Color3.fromHex("6E5238"), Enum.Material.Wood
		twig.Anchored, twig.CanCollide, twig.CanTouch, twig.CanQuery = true, false, false, false
		twig.CFrame = spot * CFrame.new(math.cos(turn) * 1.7, 0.3, math.sin(turn) * 1.7) * CFrame.Angles(0, -turn + math.pi / 2, 0)
		twig.Parent = now.map.folder
	end
	local look = RunConfig.Loot.WarmEgg
	StorageService.Spawn("WarmEgg", math.floor(look.value * now.reward + 0.5), spot * CFrame.new(0, look.size.Y / 2, 0))
end

-- The moon ------------------------------------------------------------------------------------------------------

-- On the land, clear of everything that stands there and not by the capsule.
local function openOn(plan: any): (number, number) -> boolean
	return function(x: number, z: number): boolean
		return x * x + z * z > 30 ^ 2 and Moon.within(plan.boxes, x, z, -4) and not Moon.within(plan.things, x, z, 1.5) and not Moon.within(plan.walls, x, z, 1.5)
	end
end

local function ground(now: Scene, x: number, z: number, up: number): CFrame
	return now.map.place(Vector3.new(x, up - 0.1, z))
end

-- A small green somebody with a big head. The model replaces it once it is there.
local function alien(now: Scene, item: Item)
	local body = Instance.new("Model")
	body.Name = "ShyAlien"
	local function ball(name: string, size: Vector3, at: CFrame, color: string): Part
		local part = Instance.new("Part")
		part.Name, part.Shape, part.Size, part.CFrame, part.Color, part.Material = name, Enum.PartType.Ball, size, at, Color3.fromHex(color), Enum.Material.SmoothPlastic
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.Parent = true, false, false, false, body
		return part
	end
	local middle = ball("Middle", Vector3.one * 1.6, CFrame.new(0, 0.8, 0), "7ED37A")
	body.PrimaryPart = middle
	if ShopDress.Has("ShyAlien") then
		middle.Transparency = 1
		ShopDress.Put(body, "ShyAlien", CFrame.new(), nil, true)
	else
		ball("Head", Vector3.one * 2.2, CFrame.new(0, 2.3, 0), "8FE08A")
		for _, side in { -0.45, 0.45 } do
			ball("Eye", Vector3.one * 0.7, CFrame.new(side, 2.5, -0.85), "1C1C28")
		end
	end
	for _, part in body:GetDescendants() do -- it trots off in steps
		if part:IsA("BasePart") then
			part:AddTag("Glide")
		end
	end
	body.Parent = now.map.folder
	local plan = now.map.plan
	local boxes = {}
	for _, room in plan.rooms do
		table.insert(boxes, room.box)
	end
	local open = openOn({ boxes = boxes, things = plan.things, walls = plan.walls })
	-- It starts behind a stone, away from the capsule.
	local x, z = item.at.x, item.at.z
	local stones = {}
	for _, thing in plan.things do
		if string.sub(thing.kind, 1, 8) == "MoonRock" and thing.x ^ 2 + thing.z ^ 2 > 90 ^ 2 and open(thing.x, thing.z + thing.d / 2 + 2) then
			table.insert(stones, thing)
		end
	end
	if #stones > 0 then
		local stone = stones[now.random:NextInteger(1, #stones)]
		x, z = stone.x, stone.z + stone.d / 2 + 2
	end
	item.shy = { body = body, x = x, z = z, way = math.pi, trust = {}, open = open }
	body:PivotTo(ground(now, x, z, 0.8))
end

local function watchers(): { Moon.Watcher }
	local list = {}
	for _, player in Players:GetPlayers() do
		local root, humanoid = Body.root(player), Body.humanoid(player)
		if root and humanoid and humanoid.Health > 0 and not CapsuleService.Contains(root.Position) then
			local x, z = Floor.map(root.Position)
			local look = CapsuleService.Threshold:VectorToObjectSpace(root.CFrame.LookVector)
			local long = math.max(0.01, math.sqrt(look.X ^ 2 + look.Z ^ 2))
			table.insert(list, { id = player.UserId, x = x, z = z, lookX = -look.X / long, lookZ = look.Z / long })
		end
	end
	return list
end

local function peek(now: Scene, item: Item, clock: number)
	local shy = item.shy :: Shy
	local dt = math.clamp(clock - (shy.last or clock), 0, 0.2)
	shy.last = clock
	local list = watchers()
	local seen = Moon.watched(shy.x, shy.z, list)
	if seen then
		local away = math.atan2(shy.x - seen.x, shy.z - seen.z)
		for _, turn in { 0, 0.7, -0.7, 1.4, -1.4, 2.2, -2.2 } do
			local x, z = shy.x + math.sin(away + turn) * Moon.Alien.run * dt, shy.z + math.cos(away + turn) * Moon.Alien.run * dt
			if shy.open(x, z) then
				shy.x, shy.z, shy.way = x, z, away + turn
				break
			end
		end
	end
	local friend = Moon.trust(shy.trust, shy.x, shy.z, list, dt)
	shy.body:PivotTo(ground(now, shy.x, shy.z, 0.8 + (if seen then math.abs(math.sin(clock * 8)) else 0)) * CFrame.Angles(0, -shy.way, 0))
	item.part.CFrame = ground(now, shy.x, shy.z, 1.5)
	if friend then
		local player = Players:GetPlayerByUserId(friend)
		local way = Vector3.new(0, 0, 1)
		for _, one in list do
			if one.id == friend then
				way = Vector3.new(one.x - shy.x, 0, one.z - shy.z).Unit
			end
		end
		item.at.x, item.at.z, item.at.outX, item.at.outZ = shy.x, shy.z, way.X, way.Z -- the present lands between them
		acts.Chest(now, item, player)
		shy.body:Destroy()
		item.shy = nil
	end
end

local function golfball(now: Scene, item: Item)
	local ball = Instance.new("Part")
	ball.Name, ball.Shape, ball.Size, ball.Color, ball.Material = "GoldenBall", Enum.PartType.Ball, Vector3.one * 1.1, Color3.fromHex("FFCA38"), Enum.Material.Neon
	ball.Anchored, ball.CanCollide, ball.CanTouch, ball.CanQuery = true, false, false, false
	ball.CFrame = ground(now, item.at.x, item.at.z, 0.6)
	ball.Parent = now.map.folder
	local plan = now.map.plan
	local boxes = {}
	for _, room in plan.rooms do
		table.insert(boxes, room.box)
	end
	item.golf = { ball = ball, open = openOn({ boxes = boxes, things = plan.things, walls = plan.walls }) }
	item.part.CFrame = ball.CFrame
end

function acts.Golf(now, item, player)
	local golf = item.golf
	local root = player and Body.root(player)
	if not golf or golf.since or not root then
		return
	end
	local atX, atZ = Floor.map(root.Position)
	local x, z = Moon.hit(item.at.x, item.at.z, atX, atZ, golf.open)
	golf.from, golf.to, golf.since, golf.by = { x = item.at.x, z = item.at.z }, { x = x, z = z }, workspace:GetServerTimeNow(), player
	did(item)
	if item.prompt then
		item.prompt.Enabled = false
	end
end

local function fly(now: Scene, item: Item)
	local golf = item.golf :: Golf
	if not golf.since then
		return
	end
	local from, to = golf.from :: any, golf.to :: any
	local share = math.clamp((workspace:GetServerTimeNow() - golf.since) / Moon.Ball.seconds, 0, 1)
	local x, z = from.x + (to.x - from.x) * share, from.z + (to.z - from.z) * share
	golf.ball.CFrame = ground(now, x, z, 0.6 + math.sin(share * math.pi) * Moon.Ball.high)
	item.part.CFrame = golf.ball.CFrame
	if share < 1 then
		return
	end
	golf.since, item.at.x, item.at.z = nil, to.x, to.z
	local flag = now.map.plan.moon and now.map.plan.moon.flag
	if flag and (to.x - flag.x) ^ 2 + (to.z - flag.z) ^ 2 <= Moon.Ball.hole ^ 2 then
		item.at.outX, item.at.outZ = 0, -1
		golf.ball:Destroy()
		item.golf = nil
		acts.Chest(now, item, golf.by)
		everybody("FindHoleInOne")
	elseif item.prompt and not item.gone then
		item.prompt.Enabled = true
	end
end

local function laden(player: Player): boolean
	return player:GetAttribute("Carrying") ~= nil or (player:GetAttribute("TaskBag") or 0) > 0
end

function acts.Way(now, item, player)
	if not player then
		return
	elseif item.had[player.UserId] then
		StateService.Tell(player, "FindWayUsed")
		return
	elseif laden(player) then
		StateService.Tell(player, "ArmsFull")
		return
	end
	item.had[player.UserId] = true
	local side = ({ 0, 3.5, -3.5, 7 })[item.used % 4 + 1]
	item.used += 1
	did(item)
	player:SetAttribute("Dip", workspace:GetServerTimeNow()) -- their screen goes dark for a moment, see PlaceController
	task.delay(0.28, function()
		local character = player.Character
		if scene ~= now or not character or not World.ready(now.ctx, player) or laden(player) then
			item.had[player.UserId] = nil -- it did not happen
			return
		end
		Body.unseat(character)
		character:PivotTo(now.map.place(Vector3.new(side, 3, 8)))
		StateService.Tell(player, "FindWay")
	end)
end

local function pause(item: Item, clock: number)
	item.used += 1
	did(item)
	if item.used >= item.act.uses then
		close(item)
	else
		item.readyAt = clock + item.act.rest
		if item.prompt then
			item.prompt.Enabled = false
		end
		item.part:SetAttribute("Rest", item.readyAt)
	end
end

function acts.Fortune(now, item)
	local clock = workspace:GetServerTimeNow()
	now.seeUntil = clock + item.act.lasts
	pause(item, clock)
	everybody("FindSeen")
end

-- The parrot repeats something and then tells on the most valuable thing that lies about.
function acts.Listen(now, item)
	local clock = workspace:GetServerTimeNow()
	local said = {}
	for _, lying in StorageService.Lying() do
		local thing = StorageService.Ledger().items[lying.id]
		if thing and Jokes[thing.kind] then
			table.insert(said, Jokes[thing.kind])
		end
	end
	table.sort(said)
	item.part:SetAttribute("Says", if #said > 0 then said[now.random:NextInteger(1, #said)] else "Overtime! Overtime!")
	now.bestUntil = clock + item.act.lasts
	pause(item, clock)
	everybody("FindParrot")
end

-- Whoever stands still beside the sloth for long enough gets what it holds.
local function linger(now: Scene, item: Item, clock: number)
	local still = item.still or {}
	item.still = still
	local longest = 0
	for _, player in Players:GetPlayers() do
		local root, humanoid = Body.root(player), Body.humanoid(player)
		local here = if root and humanoid and humanoid.Health > 0 and (root.Position - item.part.Position).Magnitude <= item.act.reach then root.Position else nil
		local one = still[player]
		if not here then
			still[player] = nil
		elseif not one or (one.at - here).Magnitude > 1.5 then
			still[player] = { at = here, since = clock }
		else
			longest = math.max(longest, clock - one.since)
			if clock - one.since >= item.act.wait then
				local x, z = Floor.map(here)
				local way = Vector3.new(x - item.at.x, 0, z - item.at.z)
				way = if way.Magnitude > 0.1 then way.Unit else Vector3.new(0, 0, 1)
				item.at.outX, item.at.outZ = way.X, way.Z
				acts.Chest(now, item, player)
				StateService.Tell(player, "FindSloth")
				return
			end
		end
	end
	for player in still do
		if not player.Parent then
			still[player] = nil
		end
	end
	item.part:SetAttribute("Waited", math.floor(longest / item.act.wait * 20) / 20)
end

function acts.Whistle(_, item)
	if item.used > 0 or not FindService.Whistle then
		return
	end
	item.used = 1
	did(item)
	close(item)
	FindService.Whistle()
	everybody("ZooWhistled")
end

-- The recorded voice explains whoever pressed the button to the crew. What it says is what the server has seen of them.
function acts.Habitat(_, item, player)
	if player and not item.talks then
		item.talks = { by = player, since = workspace:GetServerTimeNow(), line = 0 }
		if item.prompt then
			item.prompt.Enabled = false
		end
		item.readyAt = math.huge
		StateService.Tell(player, "ZooHabitat")
	end
end

local function habits(now: Scene, item: Item, clock: number)
	local talks = item.talks :: any
	local player: Player = talks.by
	local root = if player.Parent then Body.root(player) else nil
	if not root or (root.Position - item.part.Position).Magnitude > item.act.reach then -- it only speaks about somebody who is there
		item.talks, item.readyAt = nil, clock + 2
		item.part:SetAttribute("Says", nil)
		return
	end
	local lines = #Zoo.Habits
	local line = math.floor((clock - talks.since) / item.act.wait * lines) + 1
	if line > lines then
		item.talks = nil
		item.part:SetAttribute("Says", nil)
		acts.Chest(now, item, player)
		StateService.Tell(player, "FindEmptyEnclosureEnd")
	elseif line ~= talks.line then
		talks.line = line
		item.part:SetAttribute("Says", string.format(Zoo.Habits[line], Zoo.habit(line, #StorageService.Pockets(player.UserId, function()
			return true
		end), player:GetAttribute("Gait") == "Sneak")))
	end
end

-- How tall somebody is. The smallest of the crew is the child that is missed.
local function tall(player: Player): number
	local character, humanoid = player.Character, Body.humanoid(player)
	local high = humanoid and humanoid:FindFirstChild("BodyHeightScale")
	return (if character then character:GetScale() else 1) * (if high and high:IsA("NumberValue") then high.Value else 1)
end

function acts.Lost(now, item, player)
	if item.used > 0 or not player then
		return
	end
	local smallest: Player = player
	for _, mate in Players:GetPlayers() do
		if Body.root(mate) and tall(mate) < tall(smallest) - 0.01 then -- of two who are as tall, whoever asks first
			smallest = mate
		end
	end
	if smallest ~= player then
		item.readyAt = workspace:GetServerTimeNow() + 1
		StateService.Tell(player, "ParkLostNot", smallest.DisplayName)
	else
		acts.Chest(now, item, player)
	end
end

-- The thirteenth car stands in the wrong place. Two people push twice as well as one.
function acts.Shove(_, item, player)
	if not player or item.gone then
		return
	end
	local helps = 0
	for _, mate in Players:GetPlayers() do
		helps += if Body.near(mate, item.part.Position, item.act.near) then 1 else 0
	end
	item.used += if helps > 1 then 2 else 1
	did(item)
	CreatureService.Noise("Clatter", item.part.Position, 50, player.UserId)
	if item.used < item.act.needs then
		StateService.Tell(player, "ParkPush")
		return
	end
	close(item)
	for _, part in if item.home then item.home:GetDescendants() else {} do -- it rolls onto the track
		if part:IsA("BasePart") then
			part.Transparency, part.CanCollide, part.CanQuery, part.CastShadow = 1, false, false, false
		end
	end
	if FindService.Thirteen then
		FindService.Thirteen()
	end
	everybody("ParkThirteen")
end

function acts.Hush(now, item)
	local clock = workspace:GetServerTimeNow()
	now.hushUntil, now.hush = clock + item.act.lasts, item.act.sight
	pause(item, clock)
	everybody("FindHush")
end

-- Somebody plays the good piano. Hunters who can hear it stop and sway, for as long as the player stays at the keys.
function acts.Piano(now, item, player)
	if item.used > 0 or not player then
		return
	end
	item.used, item.player = 1, player
	item.playing = workspace:GetServerTimeNow() + item.act.lasts
	did(item)
	item.part:SetAttribute("Playing", item.playing)
	if item.prompt then
		item.prompt.Enabled = false
	end
	CreatureService.Lull(item.at.x, item.at.z, item.act.reach, BEAT + 0.6)
	everybody("PianoOn")
end

local function play(item: Item)
	local root = item.player and item.player.Parent and Body.root(item.player)
	if not root or workspace:GetServerTimeNow() >= (item.playing :: number) or (root.Position - item.part.Position).Magnitude > item.act.near + 2 then
		item.playing = nil
		item.part:SetAttribute("Playing", nil)
		close(item)
		return
	end
	CreatureService.Lull(item.at.x, item.at.z, item.act.reach, BEAT + 0.6)
end

-- The ice has melted: what the mammoth carried, and it walks off. Clients move the parts called Mammoth.
function acts.Thaw(now, item)
	if item.used > 0 then
		return
	end
	item.part:SetAttribute("Thawed", workspace:GetServerTimeNow())
	for _, part in if item.home then item.home:GetDescendants() else {} do
		if part:IsA("BasePart") and part.Name ~= "Mammoth" then
			part.Transparency, part.CanCollide, part.CanQuery, part.CastShadow = 1, false, false, false
		end
	end
	acts.Chest(now, item)
	everybody("MammothThawed")
end

-- Whether a lit fire basket burns close enough.
local function thawing(item: Item): boolean
	local clock = workspace:GetServerTimeNow()
	for _, part in CollectionService:GetTagged("PlaceGadget") do
		if part:IsA("BasePart") and (part:GetAttribute("Burns") or 0) > clock and (part.Position - item.part.Position).Magnitude <= item.act.fire then
			return true
		end
	end
	return false
end

-- Where everything is, for as long as it lasts. Sent, because far away models do not exist on every client.
local function reveal(now: Scene, best: boolean?)
	local list = {}
	local function add(at: Vector3, kind: string)
		table.insert(list, { x = math.round(at.X), y = math.round(at.Y), z = math.round(at.Z), k = kind })
	end
	if best then -- only the one thing that is worth most
		local top, where = 0, nil :: Vector3?
		for _, lying in StorageService.Lying() do
			local thing = StorageService.Ledger().items[lying.id]
			if thing and thing.value > top and lying.position.Y > -300 then
				top, where = thing.value, lying.position
			end
		end
		if where then
			add(where, "Goal")
		end
		now.map.folder:SetAttribute("Revealed", HttpService:JSONEncode(list))
		return
	end
	local target = if FindService.Target then FindService.Target() else nil
	if target then
		add(target, "Goal")
		CompassService.Reveal(target)
	end
	for _, beast in CreatureService.Hunters() do
		add(now.map.place(Vector3.new(beast.x, 5, beast.z)).Position, "Hunter")
	end
	now.map.folder:SetAttribute("Revealed", HttpService:JSONEncode(list))
end

function FindService.Unload()
	local now = scene
	scene = nil
	if now then
		now.ctx.live = false
		if now.hushUntil > 0 then
			CreatureService.Haze(1)
		end
		for _, item in now.items do
			item.part:Destroy()
		end
	end
end

-- What this contract has. ContractService hands it to the builder of the map.
function FindService.Roll(sheet: any): { string }
	return Finds.roll(sheet.spec.location, sheet.depth, sheet.seed, World.dev("Find"))
end

-- After CreatureService. The map was built from a plan with the finds in it.
function FindService.Load(map: any, sheet: any)
	FindService.Unload()
	local plan = map.plan
	if not plan or not plan.finds then
		return
	end
	local now: Scene = {
		map = map, reward = RunConfig.depth(sheet.depth).reward, random = Random.new(sheet.seed + 1301), items = {}, lookAt = 0, seeUntil = 0, hushUntil = 0, hush = 1,
		ctx = { map = map, sheet = sheet, live = true, open = false, deadline = math.huge, access = Access.new() },
	}
	for _, at in plan.finds do
		local row = Finds.Rows[at.id]
		local act = Finds.Acts[row.act]
		local part = Instance.new("Part")
		part.Name, part.Size, part.Transparency = "Find", Vector3.new(1, 1, 1), 1
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
		part.CFrame = map.place(Vector3.new(at.x + at.outX * 0.6, if at.thing then 3 else 0.4, at.z + at.outZ * 0.6))
		part:SetAttribute("Find", at.id)
		local item: Item
		local prompt = if act.action then World.prompt(now.ctx, part, row.name, act.action, act.hold, function(player)
			if scene == now and not item.gone and workspace:GetServerTimeNow() >= item.readyAt then
				acts[row.act](now, item, player)
			end
		end) else nil
		if prompt and row.act == "Dig" then
			prompt.ObjectText, prompt.MaxActivationDistance = "Something shiny", 6
		elseif prompt and row.act == "Piano" then
			prompt.MaxActivationDistance = act.near + 1 -- the piano is a big thing
		end
		item = {
			row = row, act = act, at = at, part = part, prompt = prompt, home = if at.thing then map.homes[at.thing] else nil,
			stand = map.place(Vector3.new(at.x + at.outX * 3, 0, at.z + at.outZ * 3)), used = 0, readyAt = 0, met = false, gone = false, had = {},
		}
		CollectionService:AddTag(part, "Find")
		part.Parent = map.folder
		table.insert(now.items, item)
		if row.act == "Cake" then
			candles(now, item)
		end
		if row.act == "Nest" then
			nest(now, at)
		elseif row.act == "Shy" then
			alien(now, item)
		elseif row.act == "Golf" then
			golfball(now, item)
		end
		if row.act == "Whale" then -- it is told about when it comes, not when somebody walks over the spot
			item.met, item.passes = true, now.random:NextNumber(40, 100)
		end
	end
	scene = now
end

-- More time on the clock.
function FindService.Extend(seconds: number)
	if scene and scene.ctx.open then
		scene.ctx.deadline += seconds
	end
end

function FindService.Open(deadline: number)
	if scene then
		scene.ctx.open, scene.ctx.deadline = true, deadline
	end
end

function FindService.Step(clock: number)
	local now = scene
	if now and now.ctx.open then
		for _, item in now.items do
			if item.row.act == "Geyser" then -- often, or somebody runs across it unnoticed
				spring(item, clock)
			elseif item.shy and not item.gone then
				peek(now, item, clock)
			elseif item.golf then
				fly(now, item)
			elseif item.cake and not item.gone and Candy.relight(item.cake, clock) then
				relit(item)
				everybody("CakeRelit")
			end
		end
	end
	if not now or not now.ctx.open or clock < now.lookAt then
		return
	end
	now.lookAt = clock + BEAT
	for _, item in now.items do
		if item.passes and not item.gone then
			item.passAt = item.passAt or clock + item.passes
			if clock >= item.passAt then
				acts.Whale(now, item)
			end
		end
		if item.row.act == "Linger" and not item.gone then
			linger(now, item, clock)
		end
		if item.talks and not item.gone then
			habits(now, item, clock)
		end
		if item.playing and not item.gone then
			play(item)
		end
		if not item.gone and item.home and item.home:GetAttribute("Broken") then -- something ran through it
			if item.row.act == "Chest" then
				acts.Chest(now, item) -- and everything rolls out
			else
				close(item)
			end
		end
		if not item.gone and item.row.act == "Thaw" and thawing(item) then
			item.warm = (item.warm or 0) + BEAT
			item.part:SetAttribute("Thawing", item.warm / item.act.lasts)
			if item.warm >= item.act.lasts then
				acts.Thaw(now, item)
			end
		end
		if item.row.act == "Aurora" then
			for _, player in Players:GetPlayers() do
				local root = Body.root(player)
				if root and not player:GetAttribute("Warmed") and Vector3.new(root.Position.X - item.part.Position.X, 0, root.Position.Z - item.part.Position.Z).Magnitude <= item.act.reach then
					player:SetAttribute("Warmed", true)
					StateService.Tell(player, "AuroraWarm")
				end
			end
		end
		if not item.gone and item.prompt and not item.prompt.Enabled and clock >= item.readyAt then
			item.prompt.Enabled = true
			item.part:SetAttribute("Rest", nil)
		end
		if not item.met and not item.gone then
			for _, player in Players:GetPlayers() do
				local root = Body.root(player)
				if root and not CapsuleService.Contains(root.Position) and (root.Position - item.part.Position).Magnitude <= item.act.near then
					item.met = true
					item.part:SetAttribute("Met", true)
					everybody("Find" .. item.row.id)
					break
				end
			end
		end
	end
	if now.seeUntil > 0 then
		if clock < now.seeUntil then
			reveal(now)
		else
			now.seeUntil = 0
			now.map.folder:SetAttribute("Revealed", nil)
		end
	end
	if now.bestUntil and now.seeUntil == 0 then
		if clock < now.bestUntil then
			reveal(now, true)
		else
			now.bestUntil = nil
			now.map.folder:SetAttribute("Revealed", nil)
		end
	end
	if now.hushUntil > 0 then
		local on = clock < now.hushUntil
		CreatureService.Haze(if on then now.hush else 1)
		if not on then
			now.hushUntil = 0
		end
	end
end

function FindService.Look(): any -- for tests
	return scene
end

return FindService
