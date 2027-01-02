--!strict
-- Runs the habits of loot, one step for all of them. What each kind does stands in shared/LootLife, and nothing about a single kind stands here.
-- The server decides everything: who may press, what it costs, whom it reaches. Screens only show it, see LootLifeController.
-- Uses count for a whole contract: putting a thing down or away does not bring them back.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local CreatureService = require(script.Parent.CreatureService)
local GaitService = require(script.Parent.GaitService)
local Ledger = require(script.Parent.Parent.Ledger)
local Lifting = require(ReplicatedStorage.Run.Lifting)
local LootLife = require(ReplicatedStorage.Run.LootLife)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local RunText = require(ReplicatedStorage.Run.RunText)
local StateService = require(script.Parent.StateService)
local Stop = require(script.Parent.Parent.LunchClock)
local StorageService = require(script.Parent.StorageService)
local Treasures = require(ReplicatedStorage.Run.Treasures)

local LootLifeService = {}

local TICK = 0.2
local FLAT = Vector3.new(1, 0, 1)
local FEET = 2.9 -- studs from the middle of a body to the floor, as in StorageService
local RED = Color3.fromHex("FF3B3B")
local HEARD = 140 -- studs to whoever is told of a sound

-- One thing in this contract. holder: whose hands it is in. owner: who had it last. left: uses. spent: uses so far.
type Life = {
	kind: string, base: number, left: number, spent: number, ready: number,
	holder: Player?, owner: Player?, since: number, beat: number, held: number, lost: number?, count: number, gained: number,
}
type Slick = { part: BasePart, x: number, z: number, radius: number, over: number }
type Later = { at: number, player: Player, where: Vector3, loud: number, stays: boolean?, sound: string }
type Hiding = { id: number, at: Vector3, till: number, walks: boolean? }

local lives: { [number]: Life } = {}
local slicks: { Slick } = {}
local later: { Later } = {}
local hiding: { [Player]: Hiding } = {}
local pressed: { [Player]: number } = {}
local map: any
local stepped = 0

local OWN = { "LootReady", "LootUses", "LootCost", "LootPace", "LootGlide", "LootWade", "LootAnchor", "LootHidden", "LootHush", "LootSoft", "LootWarm" }
local BUSY = { "LunchBy", "Swallowed", "Frozen", "Hidden", "Sheltered", "Flight", "Whirled", "Turtle", "Detention", "Pawed", "Bubble", "Watching", "Frog" }

local function set(player: Player, name: string, value: any)
	if player:GetAttribute(name) ~= value then
		player:SetAttribute(name, value)
	end
end

-- Everybody near hears and sees it. more: what only this act shows.
local function tell(at: Vector3, act: { [string]: any })
	act.at = at
	for _, player in Players:GetPlayers() do
		local root = Body.root(player)
		if root and (root.Position - at).Magnitude < HEARD then
			StateService.Tell(player, "LootAct", act)
		end
	end
end

local function noise(at: Vector3, loud: number?)
	if loud then
		CreatureService.Noise("Clatter", at, loud)
	end
end

local function outside(at: Vector3): boolean
	return not CapsuleService.Contains(at) and not Stop.inside(at)
end

local function grown(item: any): number
	return item.grown or 0
end

local function lifeOf(item: Ledger.Item, now: number): Life
	local life = lives[item.id]
	if not life or life.kind ~= item.kind then -- new here, or somebody turned it into something else
		local use = LootLife.Rows[item.kind].use
		local uses = if use then use.uses else 0
		if use and use.grows then
			uses = math.clamp(LootLife.Most - grown(item), 0, uses)
		end
		life = { kind = item.kind, base = item.value, left = uses, spent = 0, ready = 0, since = now, beat = 0, held = 0, count = 0, gained = 0 }
		lives[item.id] = life
	end
	return life
end

local function usable(use: LootLife.Use, life: Life): boolean
	return life.left > 0 or (use.uses == 0 and use.grows == nil)
end

-- It is worth more now, but only so often in its whole life.
local function grow(item: Ledger.Item, life: Life, share: number): boolean
	if grown(item) >= LootLife.Most then
		return false
	end
	(item :: any).grown = grown(item) + 1
	StorageService.Reprice(item, item.value + LootLife.more(life.base, share))
	return true
end

local function rays(): RaycastParams
	local params = RaycastParams.new()
	params.FilterType, params.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
	local people: { Instance } = {}
	for _, player in Players:GetPlayers() do
		table.insert(people, player.Character)
	end
	params.FilterDescendantsInstances = people
	return params
end

-- How far something gets in this direction, and where on the floor it then is. Nil: there is no floor for it.
local function reach(from: Vector3, way: Vector3, far: number): (number, Vector3?)
	local params = rays()
	local wall = workspace:Raycast(from, way * far, params)
	local long = if wall then math.max(0, wall.Distance - 1.5) else far
	for _, share in { 1, 0.6, 0.3 } do
		local spot = from + way * long * share
		local ground = workspace:Raycast(spot, Vector3.yAxis * -12, params)
		if ground and not CapsuleService.Contains(ground.Position + Vector3.yAxis * 2) then
			return long * share, ground.Position
		end
	end
	return 0, nil
end

local function hunters(at: Vector3, radius: number): { any }
	local x, z = CreatureService.Map(at)
	local list = {}
	for _, one in CreatureService.Hunters() do
		if (one.x - x) ^ 2 + (one.z - z) ^ 2 < radius ^ 2 then
			table.insert(list, one)
		end
	end
	return list
end

-- Is it so right now for whoever holds it? See LootLife.When.
local function so(when: string?, player: Player, root: BasePart): boolean
	if not when then
		return true
	end
	local speed, gait = (root.AssemblyLinearVelocity * FLAT).Magnitude, player:GetAttribute("Gait")
	if when == "Still" then
		return speed < 1
	elseif when == "Walks" then
		return speed > 4 and gait ~= "Sprint"
	elseif when == "Runs" then
		return speed > 4 and gait == "Sprint"
	elseif when == "Sneaks" then
		return speed > 2 and gait == "Sneak"
	elseif when == "Hunted" then
		return #hunters(root.Position, 30) > 0
	elseif when == "Together" then
		local others = false
		for _, mate in Players:GetPlayers() do
			if mate ~= player then
				others = true
				local other = Body.exposed(mate)
				if other and (other.Position - root.Position).Magnitude < 12 then
					return true
				end
			end
		end
		return not others and speed < 1
	elseif when == "Floats" then
		local human = Body.humanoid(player)
		return human ~= nil and human.FloorMaterial == Enum.Material.Air and human.Sit ~= true and not player:GetAttribute("Ride") and not player:GetAttribute("Vine")
	elseif when == "Wades" or when == "Stream" or when == "Belt" or when == "Vine" then
		return player:GetAttribute(if when == "Wades" then "Wade" else when) ~= nil
	elseif when == "Rides" then
		return player:GetAttribute("Ride") ~= nil
	elseif when == "Cold" then
		return (player:GetAttribute("Warmth") or 100) < 50
	elseif when == "Rush" then
		return (player:GetAttribute("Rush") or 0) > workspace:GetServerTimeNow()
	elseif when == "Hot" then
		local lava = map.folder:GetAttribute("LavaLevel")
		local over = if lava then root.Position.Y - FEET - CapsuleService.Threshold.Y - lava else 0
		return over > 0.2 and over < 8 and not player:GetAttribute("Wade") -- in it is too late
	elseif when == "Leans" then
		return map.folder:GetAttribute("Leaning") == true
	end
	return false
end

-- The first hunter on a straight way over the floor falls over.
local function bowl(player: Player, from: Vector3, to: Vector3): boolean
	local x, z = CreatureService.Map(from)
	local toX, toZ = CreatureService.Map(to)
	local dx, dz = toX - x, toZ - z
	local long = math.sqrt(dx * dx + dz * dz)
	if long < 1 then
		return false
	end
	dx, dz = dx / long, dz / long
	local first, near = nil :: any, math.huge
	for _, one in CreatureService.Hunters() do
		local along = (one.x - x) * dx + (one.z - z) * dz
		local aside = math.abs((one.x - x) * dz - (one.z - z) * dx)
		if along > 0 and along < long + 3 and aside < 3.5 and along < near then
			first, near = one, along
		end
	end
	return first ~= nil and CreatureService.Trip(first.x, first.z, 2, 2.4, nil, player)
end

local function slick(at: Vector3, radius: number, lasts: number, now: number)
	if not map or #slicks >= 12 then
		return
	end
	local part = Instance.new("Part")
	part.Name, part.Size, part.Transparency = "Mess", Vector3.new(radius * 2, 0.1, radius * 2), 1 -- TrickController draws it, SlipController lets people slide
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
	part.CFrame = CFrame.new(at + Vector3.yAxis * 0.05)
	part:SetAttribute("Radius", radius)
	part:SetAttribute("Lasts", lasts)
	part:SetAttribute("Kind", "Water") -- last, because clients wait for this one
	part.Parent = map.folder
	local x, z = CreatureService.Map(at)
	table.insert(slicks, { part = part, x = x, z = z, radius = radius, over = now + lasts })
end

-- Colleagues this near, and always whoever used it.
local function mates(player: Player, at: Vector3, radius: number?): { Player }
	local list = { player }
	for _, mate in if radius then Players:GetPlayers() else {} do
		local root = Body.exposed(mate)
		if mate ~= player and root and (root.Position - at).Magnitude < (radius :: number) and not Stop.inside(root.Position) then
			table.insert(list, mate)
		end
	end
	return list
end

local function hurt(player: Player): Humanoid?
	local human = Body.humanoid(player)
	return if human and human.Health > 0 and human.Health < human.MaxHealth then human else nil
end

-- The best thing that lies around near here, and its model.
local function best(at: Vector3, radius: number): (Vector3?, Instance?)
	local found, worth, where = nil :: Ledger.Item?, 0, nil :: Vector3?
	local ledger = StorageService.Ledger()
	for _, one in StorageService.Lying() do
		local item = Ledger.get(ledger, one.id)
		if item and item.value > worth and (one.position - at).Magnitude < radius and not StorageService.Weight(one.id) then
			found, worth, where = item, item.value, one.position
		end
	end
	return where, if found then StorageService.Body(found.id) else nil
end

-- Loose small things in plain sight. What a side job or a mythic catch is about stays where it is.
local function loose(at: Vector3, radius: number, count: number): { number }
	local list: { { id: number, far: number } } = {}
	local ledger, params = StorageService.Ledger(), rays()
	for _, one in StorageService.Lying() do
		local item, way = Ledger.get(ledger, one.id), one.position - at
		local row = item and Treasures.Rows[item.kind]
		if item and not one.heavy and LootLife.Rows[item.kind] and not (row and row.catch) and not StorageService.Weight(one.id) and way.Magnitude < radius and way.Magnitude > 6 and math.abs(way.Y) < 6 then
			local wall = workspace:Raycast(at, way, params)
			if not wall or wall.Distance > way.Magnitude - 2 then
				table.insert(list, { id = one.id, far = way.Magnitude })
			end
		end
	end
	table.sort(list, function(a, b)
		return a.far < b.far
	end)
	local ids = {}
	for i = 1, math.min(count, #list) do
		ids[i] = list[i].id
	end
	return ids
end

-- Does it all. Gives a sentence when it would be for nothing, and then it costs nothing.
local function act(player: Player, root: BasePart, item: Ledger.Item, life: Life, use: LootLife.Use, way: Vector3, now: number): string?
	local at = root.Position
	local near = mates(player, at, use.reach)
	local show: { [string]: any } = { sound = use.sound, show = use.show, way = way }

	-- First look whether it is any use
	if use.air and not player:GetAttribute("Air") then
		return "That is for under water."
	end
	local tired, sore = false, false
	for _, mate in near do
		tired = tired or (use.energy ~= nil and GaitService.Energy(mate) < 0.95)
		sore = sore or (use.heal ~= nil and hurt(mate) ~= nil)
	end
	if (use.energy and not tired) or (use.heal and not sore) then
		return if use.heal then "Nobody here is hurt. Keep it." else "Nobody here is out of breath. Keep it."
	end
	local long, spot = 0, nil :: Vector3?
	local most = use.far or use.bowl or (if use.slick then use.slick.far else nil)
	if most then
		long, spot = reach(at, way, most)
		if not spot then
			return "No room for that here."
		end
	end
	local ids = if use.reel then loose(at, use.reel.reach, use.reel.count) else {}
	if use.reel and #ids == 0 then
		return "Nothing loose in sight."
	end
	if use.home then
		local way = (CapsuleService.Threshold.Position - at) * FLAT
		local spots = {}
		for i = 1, 4 do
			if way.Magnitude > i * 8 then
				table.insert(spots, at + way.Unit * i * 8)
			end
		end
		if #spots == 0 then
			return "You are as good as home."
		end
		StateService.Tell(player, "LootAct", { at = at, spots = spots })
	end
	local hears = use.hears or if use.hunters then use.shows else nil
	if use.shows or hears then
		local where: Vector3?, body: Instance? = nil, nil
		if use.shows then
			where, body = best(at, use.shows)
		end
		local marks: { any } = { body }
		local spots: { Vector3 } = { where :: any }
		for _, one in if hears then hunters(at, hears) else {} do
			table.insert(marks, one.hunter.model)
			table.insert(spots, CreatureService.World(one.x, one.z) :: any)
		end
		if #spots == 0 then
			return if use.shows then "Nothing worth mentioning near here." else "Nothing hunts near here."
		end
		StateService.Tell(player, "LootAct", { at = at, marks = marks, spots = spots })
	end

	-- It is, so everything it does
	for _, mate in near do
		if use.energy then
			GaitService.Boost(mate, if mate == player then use.self or use.energy else use.energy)
		end
		local human = if use.heal then hurt(mate) else nil
		if human then
			human.Health = math.min(human.MaxHealth, human.Health + (use.heal :: number))
		end
	end
	if use.air then
		player:SetAttribute("LootAir", use.air) -- DeepActs adds it and takes this away
	end
	if use.lose then
		CreatureService.LoseSight(player)
	end
	if use.hide then
		hiding[player] = { id = item.id, at = at, till = now + use.hide, walks = use.walks }
		set(player, "LootHidden", true)
	end
	if use.lull then
		local x, z = CreatureService.Map(at + way * (use.lull.ahead or 0))
		CreatureService.Lull(x, z, use.lull.reach, use.lull.lasts)
	end
	for _, one in if use.stick then hunters(at, use.stick.reach) else {} do
		CreatureService.Stick(one.hunter, (use.stick :: any).lasts)
	end
	if use.push then
		local close: { [any]: boolean } = {}
		for _, one in hunters(at, use.push) do
			close[one.hunter] = true
		end
		for _, one in CreatureService.Subjects() do
			if close[one] then
				local where = CreatureService.World(one.mind.x, one.mind.z)
				local off = if where then (where - at) * FLAT else way
				CreatureService.Apply(one, player, "Horn", 1, if off.Magnitude > 0.1 then off.Unit else way)
			end
		end
	end
	if use.trip then
		local x, z = CreatureService.Map(at)
		CreatureService.Trip(x, z, use.trip, 2.4, nil, player)
	end
	if use.bowl and spot then
		show.hit = bowl(player, at, spot)
		show.to = spot
	end
	if use.slick and spot then
		slick(spot, use.slick.radius, use.slick.lasts, now)
	end
	for i, id in ids do
		local _, floor = reach(at, (way + Vector3.new(way.Z, 0, -way.X) * (i - 2) * 0.6).Unit, 4)
		if floor then
			StorageService.Return(id, floor)
		end
	end
	if use.grows then
		grow(item, life, use.grows)
	end
	local where = if use.ahead then at + way * use.ahead elseif use.lands and spot then spot else at
	show.from = if use.ahead then where else nil
	noise(where, use.loud)
	if use.later then
		table.insert(later, { at = now + use.later.after, player = player, where = at, loud = use.later.loud, stays = use.later.stays, sound = use.later.sound })
	end

	-- And what it costs
	life.spent += 1
	life.left = math.max(0, life.left - 1)
	life.ready = now + use.wait
	if use.gone and life.left == 0 then
		lives[item.id] = nil
		StorageService.Discard(item)
	else
		if use.cost > 0 then
			StorageService.Reprice(item, LootLife.after(use, item.value, life.base))
		end
		if use.far and spot then
			StorageService.Fling(player, CFrame.new(spot + Vector3.yAxis * FEET))
		end
	end
	tell(at, show)
	return nil
end

-- The button of whatever is in their hand. False: that is no loot with a button, so somebody else may answer.
function LootLifeService.Use(player: Player, id: any, yaw: any): boolean
	if type(id) ~= "number" or not map then
		return false
	end
	local item = StorageService.Held(player)
	local row = item and LootLife.Rows[item.kind]
	local use = row and row.use
	if not item or not use then
		return false
	end
	local now = workspace:GetServerTimeNow()
	local root = Body.exposed(player)
	if item.id ~= id or type(yaw) ~= "number" or yaw ~= yaw or math.abs(yaw) > math.pi + 0.01 or not root or Body.full(player) then
		return true
	elseif player:GetAttribute("Holding") ~= item.kind or StorageService.Weight(item.id) or not outside(root.Position) or now < (pressed[player] or 0) then
		return true
	end
	for _, name in BUSY do
		if player:GetAttribute(name) then
			return true
		end
	end
	pressed[player] = now + LootLife.Apart
	local life = lifeOf(item, now)
	if now < life.ready or not usable(use, life) then
		return true
	end
	local why = act(player, root, item, life, use, Vector3.new(math.sin(yaw), 0, math.cos(yaw)), now)
	if why then
		StateService.Tell(player, "Treasure", why)
	end
	LootLifeService.Show(player)
	return true
end

-- The light of the thing in somebody's hand. What shines anyway has one already, see StorageService.
local function shine(player: Player, item: Ledger.Item, range: number, red: boolean)
	local body = StorageService.Shown(player)
	if not body then
		return
	end
	local lamp = body:FindFirstChildOfClass("PointLight")
	if not lamp then
		lamp = Instance.new("PointLight")
		lamp.Name, lamp.Brightness, lamp.Shadows, lamp.Parent = "LootLamp", 1.4, false, body
	end
	local color = if red then RED else RunConfig.Loot[item.kind].color
	if lamp.Range ~= range or lamp.Color ~= color then
		lamp.Range, lamp.Color = range, color
	end
end

-- Whatever hunts and comes near stops in front of it, or falls over it, a few times in a contract.
local function stops(life: Life, row: LootLife.Row, at: Vector3, now: number)
	local block = row.guard or row.stumble
	if not block or now < life.beat or life.count >= block.most then
		return
	end
	local one = hunters(at, block.reach)[1]
	if not one then
		return
	end
	local worked = true
	if row.guard then
		CreatureService.Lull(one.x, one.z, 2, block.lasts)
	else
		worked = CreatureService.Trip(one.x, one.z, 2, block.lasts, nil, life.owner)
	end
	life.beat = now + block.again
	if worked then
		life.count += 1
		tell(at, { sound = "GateBonk", show = "Punch" })
	end
end

-- What a thing does while somebody has it in their hands out there.
local function carried(player: Player, root: BasePart, item: Ledger.Item, life: Life, row: LootLife.Row, now: number, dt: number)
	life.held += dt
	local at = root.Position
	if row.squeak and now >= life.beat and (root.AssemblyLinearVelocity * FLAT).Magnitude > 4 and player:GetAttribute("Gait") ~= "Sneak" then
		life.beat = now + row.squeak.every
		noise(at, row.squeak.loud)
		tell(at, { sound = row.squeak.sound, quiet = true })
	end
	if row.near and now >= life.beat and #hunters(at, row.near.reach) > 0 then
		life.beat = now + row.near.every
		tell(at, { sound = row.near.sound })
	end
	if row.ages and life.held >= row.ages.every then
		life.held = 0
		if grow(item, life, row.ages.share) then
			noise(at, row.ages.loud)
			tell(at, { show = "Smell" })
		end
	end
	if row.gains and so(row.gains.when, player, root) then
		life.gained += dt
		if life.gained >= row.gains.every then
			life.gained = 0
			if grow(item, life, row.gains.share) then
				tell(at, { sound = "CoinJingle", show = "Sparkle", quiet = true })
			end
		end
	end
	if row.breath and so(row.breath.when, player, root) then
		GaitService.Boost(player, row.breath.energy * dt)
	end
	for _, mate in if row.cheers then mates(player, at, row.cheers.reach) else {} do
		GaitService.Boost(mate, (row.cheers :: any).energy * dt)
	end
	if row.guard and row.guard.held then
		stops(life, row, at, now)
	end
	if row.opens and root.AssemblyLinearVelocity.Y < -0.8 * Lifting.Fall then
		if now >= life.beat then -- once for each fall
			tell(at, { sound = row.opens.sound, quiet = true })
		end
		life.beat = now + 1
	end
	if row.warm and now >= life.beat then
		life.beat = now + row.warm.every
		tell(at, { sound = row.warm.sound, quiet = true })
	end
	if row.warm then
		shine(player, item, math.floor(row.warm.most * math.min(1, life.held / row.warm.after) / 2) * 2, false)
	elseif row.tells then
		local near = #hunters(at, row.tells) > 0
		shine(player, item, if near then 18 else 12, near)
	elseif row.light then
		shine(player, item, if so(row.light.when, player, root) then row.light.range else 12, false)
	end
end

-- What it does where somebody has put it down.
local function lying(item: Ledger.Item, life: Life, row: LootLife.Row, at: Vector3, now: number, dt: number)
	if Stop.inside(at) then
		return
	end
	if row.rest then
		for _, player in Players:GetPlayers() do
			local root = Body.exposed(player)
			if root and (root.Position - at).Magnitude < row.rest.reach then
				GaitService.Boost(player, row.rest.energy * dt)
			end
		end
	end
	if not (row.guard and row.guard.held) then
		stops(life, row, at, now)
	end
	if row.decoy and now < life.since + row.decoy.lasts and now >= life.beat then
		life.beat = now + row.decoy.every
		noise(at, row.decoy.loud)
		tell(at, { sound = row.decoy.sound, show = "Sparkle" })
	end
	local follow = row.follows
	local owner = life.owner
	local root = if follow and owner and owner.Parent then Body.exposed(owner) else nil
	if follow and root and life.count < follow.most and outside(root.Position) then
		local far = (root.Position - at).Magnitude
		if far <= follow.far or far > 90 then
			life.lost = nil
		elseif not life.lost then
			life.lost = now
		elseif now - (life.lost :: number) >= follow.after then
			life.lost = nil
			local _, spot = reach(root.Position, -(root.CFrame.LookVector * FLAT).Unit, 4)
			if spot then
				life.count += 1
				StorageService.Return(item.id, spot)
				StorageService.Hop(item.id)
				tell(spot, { sound = follow.sound })
			end
		end
	end
end

-- What the screen and the legs of somebody need to know about the thing in their hand. Nothing in it: nothing is left of it.
function LootLifeService.Show(player: Player)
	local root = Body.exposed(player)
	local item = if map and root and outside(root.Position) and not Body.full(player) then StorageService.Held(player) else nil
	local row = item and LootLife.Rows[item.kind]
	if not item or not row or StorageService.Weight(item.id) or player:GetAttribute("Holding") ~= item.kind then
		for _, name in OWN do
			set(player, name, nil)
		end
		hiding[player] = nil
		return
	end
	local life, use = lifeOf(item, workspace:GetServerTimeNow()), row.use
	local on = use ~= nil and usable(use, life)
	set(player, "LootReady", if on then life.ready else nil)
	set(player, "LootUses", if on then life.left else nil)
	set(player, "LootCost", if on and use then item.value - (if use.gone and life.left <= 1 then 0 else LootLife.after(use, item.value, life.base)) else nil)
	local pace = (row.pace or 1) * (1 + (if use and use.lighter then use.lighter * life.spent else 0))
	set(player, "LootPace", if pace ~= 1 then pace else nil)
	set(player, "LootGlide", row.glides)
	set(player, "LootWade", row.wade)
	set(player, "LootAnchor", row.anchor)
	set(player, "LootHush", row.hush)
	set(player, "LootSoft", row.soft)
	set(player, "LootWarm", row.warms)
	if player:GetAttribute("LootHidden") and not hiding[player] then
		set(player, "LootHidden", nil)
	end
end

function LootLifeService.Step(now: number)
	if not map or now - stepped < TICK then
		return
	end
	local dt = math.min(1, now - stepped)
	stepped = now
	local ledger = StorageService.Ledger()
	for id, life in lives do -- sold, eaten or broken
		local item = Ledger.get(ledger, id)
		if not item or item.place == "Lost" or item.place == "Banked" then
			lives[id] = nil
		elseif life.holder and (item.place ~= "Hand" or item.owner ~= life.holder.UserId) then
			life.holder, life.since, life.held, life.beat, life.lost = nil, now, 0, 0, nil
			local row = LootLife.Rows[item.kind]
			if row and row.decoy and now < life.ready then
				life.since = -math.huge -- its fans have only just been here
			elseif row and row.decoy then
				life.ready = now + row.decoy.again
			end
		end
	end
	for _, player in Players:GetPlayers() do
		local root, item = Body.exposed(player), StorageService.Held(player)
		local row = item and LootLife.Rows[item.kind]
		if root and item and row and not StorageService.Weight(item.id) and player:GetAttribute("Holding") == item.kind then
			local life = lifeOf(item, now)
			if life.holder ~= player then
				life.holder, life.owner, life.held, life.count = player, player, 0, if row.guard or row.stumble then life.count else 0
			end
			if outside(root.Position) then
				carried(player, root, item, life, row, now, dt)
			end
		end
		local hides = hiding[player]
		if hides and (not root or not item or item.id ~= hides.id or now >= hides.till or (if hides.walks then so("Runs", player, root) else (root.Position - hides.at).Magnitude > 1.5)) then
			hiding[player] = nil
		end
		LootLifeService.Show(player)
	end
	for id, life in lives do
		local row = LootLife.Rows[life.kind]
		if life.owner and not life.holder and row then
			local item, at = Ledger.get(ledger, id), StorageService.At(id)
			if item and at then
				lying(item, life, row, at, now, dt)
			end
		end
	end
	for i = #slicks, 1, -1 do
		local one = slicks[i]
		if now >= one.over or CreatureService.Trip(one.x, one.z, one.radius, 2, "Slip") then -- one monster, and it is dry again
			one.part:Destroy()
			table.remove(slicks, i)
		end
	end
	for i = #later, 1, -1 do
		local one = later[i]
		if now >= one.at then
			table.remove(later, i)
			local root = Body.exposed(one.player)
			local at = if one.stays then one.where elseif root and one.player.Parent then root.Position else nil
			if at and outside(at) then
				noise(at, one.loud)
				tell(at, { sound = one.sound })
			end
		end
	end
end

-- Something was picked up for the first time.
local function found(player: Player, item: Ledger.Item, at: Vector3)
	if not map then
		return
	end
	local ledger = StorageService.Ledger()
	for id, life in lives do
		local rings = LootLife.Rows[life.kind].rings
		local other = if rings and id ~= item.id then Ledger.get(ledger, id) else nil
		local spot = if other then StorageService.Where(other) else nil
		if rings and other and spot and (spot - at).Magnitude < rings.reach and grow(other, life, rings.share) then
			noise(spot, rings.loud)
			tell(spot, { sound = rings.sound, show = "Sparkle" })
			StateService.Tell(player, "Treasure", `Cha-ching! The register is worth {RunText.money(other.value)} now.`)
		end
	end
end

function LootLifeService.Open(new: any)
	LootLifeService.Unload()
	map = new
	StorageService.Grabbed = found
end

-- They are down or gone. What they used stays used.
function LootLifeService.Drop(player: Player)
	hiding[player], pressed[player] = nil, nil
	for _, name in OWN do
		set(player, name, nil)
	end
	set(player, "LootAir", nil)
	for i = #later, 1, -1 do
		if later[i].player == player and not later[i].stays then
			table.remove(later, i)
		end
	end
end

function LootLifeService.Unload()
	map, stepped = nil, 0
	StorageService.Grabbed = nil
	for _, one in slicks do
		one.part:Destroy()
	end
	table.clear(slicks)
	table.clear(later)
	table.clear(lives)
	table.clear(pressed)
	for _, player in Players:GetPlayers() do
		LootLifeService.Drop(player)
	end
	table.clear(hiding)
end

return LootLifeService
