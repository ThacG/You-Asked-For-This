--!strict
-- Everything that is huge by nature, such as the sandworm, the cyclops and the haunted house on legs. What each one does is decided in
-- Creatures/Huge, in map space. This makes it real: who is where, who can be heard, the torches, what breaks, whoever is swallowed or
-- carried off, the knocking, and the loot. GiantService hands over to it, so a contract starts, steps and ends it like every giant.
-- The sandworm, the cyclops and the house are made real right here. Whoever came after them has hands of their own in HugeHands, one
-- module each, and this file calls them, see Hand.
-- Clients draw everything from the part called Huge and the zones of StrikeService, see HugeController.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Huge = require(ReplicatedStorage.Run.Huge)
local Nerve = require(ReplicatedStorage.Run.Nerve)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)

local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local Common = require(script.Parent.Parent.Creatures.Huge.Common)
local CreatureService = require(script.Parent.CreatureService)
local CurseService = require(script.Parent.CurseService)
local Cyclops = require(script.Parent.Parent.Creatures.Huge.Cyclops)
local Fit = require(ReplicatedStorage.Run.Fit)
local Floor = require(script.Parent.Parent.Floor)
local GearRules = require(ReplicatedStorage.Run.GearRules)
local Giant = require(script.Parent.Parent.Creatures.Giant)
local Grid = require(script.Parent.Parent.Creatures.Grid)
local HauntedHouse = require(script.Parent.Parent.Creatures.Huge.HauntedHouse)
local Homeward = require(script.Parent.Parent.Homeward)
local Sandworm = require(script.Parent.Parent.Creatures.Huge.Sandworm)
local Smash = require(script.Parent.Parent.Smash)
local SmashService = require(script.Parent.SmashService)
local StateService = require(script.Parent.StateService)
local StorageService = require(script.Parent.StorageService)
local StormService = require(script.Parent.StormService)
local StrikeService = require(script.Parent.StrikeService)

local HugeService = {}
HugeService.Target = nil :: (() -> Vector3?)? -- set by ContractService: where the thing to catch is

local KINDS = { Sandworm = Sandworm, Cyclops = Cyclops, HauntedHouse = HauntedHouse } :: { [string]: any }
-- What a hand can do. All of it is optional but first. host is the table at the end of this file's helpers.
type Hand = {
	rules: any, -- its module in Creatures/Huge
	first: number, -- seconds until it starts
	more: ((map: any, monster: any) -> any)?, -- the fourth thing its rules are made with
	start: ((now: any, beast: any, host: any) -> ())?, -- prompts and whatever else it needs on the map
	show: ((now: any, beast: any, changed: boolean, host: any) -> ())?, -- ten times a second, after its rules. changed: it is up to something else
	hold: ((now: any, player: Player, hold: any, clock: number, host: any) -> ())?, -- somebody it has, ten times a second or so
	grab: ((now: any, player: Player, why: string, host: any) -> ())?, -- a strike of it hit somebody, see GRABS in CurseService
	wriggle: ((now: any, player: Player, hold: any, host: any) -> ())?, -- they jumped
	stop: ((now: any, beast: any, host: any) -> ())?,
	took: string?, out: string?, -- what somebody reads when it takes them, and when they are back
	most: number?, -- seconds after which it lets go whatever happens
	from: ((now: any, beast: any, player: Player) -> Vector3)?, -- where they fly off
}
local HANDS = { Centipede = require(script.Parent.Parent.HugeHands.Centipede), Colossus = require(script.Parent.Parent.HugeHands.Colossus), Flytrap = require(script.Parent.Parent.HugeHands.Flytrap), Hydra = require(script.Parent.Parent.HugeHands.Hydra), Jellyfish = require(script.Parent.Parent.HugeHands.Jellyfish), SkyWhale = require(script.Parent.Parent.HugeHands.SkyWhale), WalkingVolcano = require(script.Parent.Parent.HugeHands.WalkingVolcano) } :: { [string]: any }
for name, hand in HANDS do
	KINDS[name] = hand.rules
end
local THINK = 0.1
local LOUD = { Sprint = 150, Walk = 85 } -- how far somebody is heard, as for every giant
local CRYING = 120
local FIRST, APART = { Sandworm = 14, Cyclops = 12, HauntedHouse = 4 } :: { [string]: number }, 11
local STAND = 0.15 -- the new place has to reach their own screen before they are let go, or they would snap back
local HEARD = 3 -- seconds a noise is remembered
local RATTLE = 3 -- what one step costs somebody inside, and it never takes the last of it
local WARNED = 25 -- seconds between two warnings of the same kind for somebody
local GOODS = 2 -- so much lies in a house that sleeps, once
local BUSY = { "Sheltered", "Passage", "Flight", "Bubble", "Swallowed", "Frozen", "Detention", "Pawed", "Turtle", "Pillowed", "Ride", "Whirled", "Vine", "Slide" }

type Beast = { mind: any, part: BasePart, shown: string, index: number, solid: Model?, prompt: ProximityPrompt?, rewarded: boolean, emptied: boolean, goods: { number }, rattled: number, own: any }
type Hold = { id: any, what: string, beast: Beast, root: BasePart, back: CFrame, to: CFrame?, flyAt: number?, over: number?, placed: number, landed: boolean, since: number }
type Scene = { map: any, sheet: any, id: string, kind: any, field: Common.Field, beasts: { Beast }, at: number, before: { [Player]: any }, noises: { Common.Noise }, last: number, warned: { [Player]: { [string]: number } } }
local scene: Scene?
local holds: { [Player]: Hold } = {}
local knocked: { [Player]: number } = {}

local function way(yaw: number): Vector3 -- a turn in map space, in the world
	return CapsuleService.Threshold:VectorToWorldSpace(Vector3.new(-math.sin(yaw), 0, math.cos(yaw)))
end

local function ground(now: Scene, x: number, z: number): Vector3
	return now.map.place(Vector3.new(x, 0, z)).Position
end

local function closing(): number?
	local state = ReplicatedStorage:FindFirstChild("RunState")
	return if state then state:GetAttribute("EndsAt") :: number? else nil
end

local function warn(now: Scene, player: Player, what: string)
	local clock = workspace:GetServerTimeNow()
	local mine = now.warned[player] or {}
	now.warned[player] = mine
	if clock >= (mine[what] or 0) then
		mine[what] = clock + WARNED
		StateService.Tell(player, what)
	end
end

local function around(now: Scene, x: number, z: number, reach: number, what: string)
	for player, old in now.before do
		if player.Parent and (old.x - x) ^ 2 + (old.z - z) ^ 2 < reach ^ 2 then
			warn(now, player, what)
		end
	end
end

-- Held -------------------------------------------------------------------------------------------------------------

function HugeService.Holds(player: Player): boolean
	return holds[player] ~= nil
end

local function free(player: Player, hold: Hold)
	holds[player] = nil
	for _, name in { "HugeOut", "HugeFrom", "HugeTo", "HugeBy", "HugeVine", "Swallowed" } do
		player:SetAttribute(name, nil)
	end
	local root = hold.root
	if root.Parent then
		root.Anchored = false
		root.AssemblyLinearVelocity = Vector3.zero
	end
end

-- At once, because the contract is over or the doors shut: they stand where they would have come down, or where they were taken.
function HugeService.Settle(player: Player)
	local hold = holds[player]
	if hold then
		if hold.root.Parent and player.Character and not hold.landed then
			(player.Character :: Model):PivotTo(hold.to or hold.back)
		end
		free(player, hold)
	end
end

local function take(now: Scene, player: Player, beast: Beast): Hold?
	local root, humanoid = Body.exposed(player), Body.humanoid(player)
	if not root or not humanoid or humanoid.Health <= 0 or holds[player] or root.Anchored or StormService.Flying(player) or CapsuleService.Contains(root.Position) then
		return nil
	end
	if CurseService.Drop then -- nobody is carried off with the thing to catch or a colleague. It stays where they stood
		CurseService.Drop(player)
	end
	local held = StorageService.Held(player)
	if held and RunConfig.Loot[held.kind] and RunConfig.Loot[held.kind].heavy then
		StorageService.Lose(player.UserId, root.CFrame, held.slot)
	end
	Body.unseat(player.Character :: Model)
	local hold: Hold = { id = player.UserId, what = now.id, beast = beast, root = root, back = root.CFrame, to = nil, flyAt = nil, over = nil, placed = 0, landed = false, since = workspace:GetServerTimeNow() }
	holds[player] = hold
	root.AssemblyLinearVelocity = Vector3.zero
	root.Anchored = true
	player:SetAttribute("HugeBy", beast.index)
	player:SetAttribute("Swallowed", now.id) -- last, because screens and everybody else wait for this one
	return hold
end

-- They fly out of it and come down here.
local function let(now: Scene, player: Player, hold: Hold, from: Vector3, x: number, z: number, at: number)
	local humanoid = Body.humanoid(player)
	local spot = ground(now, x, z)
	local to = CFrame.new(spot.X, Floor.at(spot + Vector3.yAxis * 3) + (if humanoid then humanoid.HipHeight + hold.root.Size.Y / 2 else 3), spot.Z) * hold.back.Rotation
	hold.to, hold.flyAt, hold.over = to, at, at + Huge.Fly
	player:SetAttribute("HugeFrom", from)
	player:SetAttribute("HugeTo", to)
	player:SetAttribute("HugeOut", at) -- last
end

-- It came up right under somebody, see CurseService.Struck.
function HugeService.Swallow(player: Player, why: string?)
	local now = scene
	local root = Body.exposed(player)
	local hand = if now then HANDS[now.id] else nil
	if now and hand and hand.grab and why then
		hand.grab(now, player, why, HugeService.Host)
		return
	end
	if not now or now.id ~= "Sandworm" or not root then
		return
	end
	local x, z = Floor.map(root.Position)
	local best, near = nil :: Beast?, 30
	for _, beast in now.beasts do
		local gap = Common.far(beast.mind, { x = x, z = z })
		if beast.mind.to and gap < near then
			best, near = beast, gap
		end
	end
	local clock, ends = workspace:GetServerTimeNow(), closing()
	local spot = if best then Common.landing(now.field, best.mind.random, { x = x, z = z }, 50, 110) or Common.anywhere(now.field, { x = x, z = z }, 25) else nil
	if not best or not spot or (ends and ends - clock < 15) then -- no time for a detour
		return
	end
	local hold = take(now, player, best)
	if hold then
		local mind = best.mind
		local from = Huge.arc(ground(now, mind.x, mind.z), ground(now, mind.to.x, mind.to.z), Huge.Worm.inside / Huge.Worm.arc)
		let(now, player, hold, from, spot.x, spot.z, clock + Huge.Worm.inside)
	end
end

-- The house or the belly moves, and whoever is in there with it. On their own screen it is smooth, see HugeController.
local function keep(now: Scene, clock: number)
	for player, hold in table.clone(holds) do
		local root, humanoid = Body.exposed(player), Body.humanoid(player)
		if not player.Parent or root ~= hold.root or not humanoid or humanoid.Health <= 0 then
			free(player, hold)
		elseif not hold.flyAt and clock - hold.since > (if HANDS[hold.what] then HANDS[hold.what].most or 30 else 30) then -- never, but nobody stays in there
			HugeService.Settle(player)
		elseif hold.landed then
			if clock >= (hold.over :: number) + STAND then
				free(player, hold)
				StateService.Tell(player, if HANDS[hold.what] then HANDS[hold.what].out or "HouseOut" elseif hold.what == "Sandworm" then "WormOut" else "HouseOut")
			end
		elseif hold.over and clock >= hold.over then
			hold.landed = true;
			(player.Character :: Model):PivotTo(hold.to :: CFrame)
		elseif HANDS[hold.what] then
			local hand = HANDS[hold.what]
			if hand.hold and not hold.flyAt then
				hand.hold(now, player, hold, clock, HugeService.Host)
			end
		elseif hold.what == "HauntedHouse" and not hold.flyAt and clock >= hold.placed then
			hold.placed = clock + 0.4; -- so that the door can be knocked at from inside
			(player.Character :: Model):PivotTo(hold.beast.part.CFrame * CFrame.new(0, (if hold.beast.mind.mode == "Walk" then Huge.House.legs else 1) + 3.5, 0))
		end
	end
end

-- The house ---------------------------------------------------------------------------------------------------------

-- What can be bumped into while it sits. Every screen draws the real one over it.
local function build(now: Scene, beast: Beast)
	local mind, half, door = beast.mind, Huge.House.half, Huge.House.door
	local model = Instance.new("Model")
	model.Name = "HugeHouse"
	local at = CFrame.lookAlong(ground(now, mind.x, mind.z), way(mind.yaw))
	local function solid(w: number, h: number, d: number, x: number, y: number, z: number)
		local part = Instance.new("Part")
		part.Name, part.Size, part.CFrame = "Shelter", Vector3.new(w, h, d), at * CFrame.new(x, y, z)
		part.Anchored, part.Transparency, part.CanTouch, part.CastShadow = true, 1, false, false
		part.Parent = model
	end
	local side = half - door
	solid(half * 2, 0.6, half * 2, 0, 0.1, 0)
	solid(door * 2, 0.35, 2.4, 0, 0, -half - 1.2) -- the step
	solid(half * 2, 1, half * 2, 0, 11.5, 0)
	solid(half * 2, 11, 0.8, 0, 5.8, half)
	solid(0.8, 11, half * 2, -half, 5.8, 0)
	solid(0.8, 11, half * 2, half, 5.8, 0)
	solid(side, 11, 0.8, -(door + side / 2), 5.8, -half)
	solid(side, 11, 0.8, door + side / 2, 5.8, -half)
	solid(door * 2, 3, 0.8, 0, 9.8, -half)
	model.Parent = now.map.folder
	beast.solid = model
end

local function clear(beast: Beast)
	if beast.solid then
		beast.solid:Destroy()
		beast.solid = nil
	end
end

local function inside(now: Scene, beast: Beast): { number } -- what lies in there
	local list = {}
	for _, item in StorageService.Lying() do
		local x, z = Floor.map(item.position)
		if beast.mind.field.open and HauntedHouse.within(beast.mind, x, z) and math.abs(item.position.Y - ground(now, x, z).Y) < 8 then
			table.insert(list, item.id)
		end
	end
	return list
end

local function spill(now: Scene, beast: Beast)
	for _, id in beast.goods do
		local mind = beast.mind
		local spot = Common.landing(now.field, mind.random, mind, 14, 30) or Common.anywhere(now.field, mind, 12)
		if spot then
			local at = ground(now, spot.x, spot.z)
			StorageService.Return(id, Vector3.new(at.X, Floor.at(at + Vector3.yAxis * 3), at.Z))
		end
	end
	beast.goods = {}
end

local function reward(now: Scene, beast: Beast, text: string)
	around(now, beast.mind.x, beast.mind.z, 140, text)
	local loot = RunConfig.Loot["Trophy" .. now.id]
	if beast.rewarded or not loot then
		return
	end
	beast.rewarded = true
	local spot = Common.landing(now.field, beast.mind.random, beast.mind, 13, 28) or Common.anywhere(now.field, beast.mind, 12)
	if spot then
		StorageService.Spawn("Trophy" .. now.id, math.max(1, math.round(loot.value * RunConfig.TrophyShare * RunConfig.depth(now.sheet.depth).reward)), now.map.place(Vector3.new(spot.x, 0.8, spot.z)))
		for _, player in Players:GetPlayers() do
			StateService.Tell(player, "Trophy", (Nerve.List :: any)[now.id].trophy.name)
		end
	end
end

-- It sleeps: whoever knocked may see what it has in the cupboard.
local function treat(now: Scene, beast: Beast)
	if beast.emptied then
		return
	end
	beast.emptied = true
	local kinds, mind = StorageService.Kinds(), beast.mind
	for i = 1, if #kinds > 0 then GOODS else 0 do
		local kind = kinds[mind.random:NextInteger(1, #kinds)]
		local row = RunConfig.Loot[kind]
		if row then
			local x, z = mind.x + (i * 2 - 3) * 3, mind.z
			if mind.side then
				x, z = mind.side.x - mind.side.outX * 4 + mind.side.outZ * (i * 2 - 3) * 3, mind.side.z - mind.side.outZ * 4 + mind.side.outX * (i * 2 - 3) * 3
			end
			StorageService.Spawn(kind, math.floor(row.value * RunConfig.depth(now.sheet.depth).reward * 1.5 + 0.5), now.map.place(Vector3.new(x, 1.2, z)))
		end
	end
end

local function knock(now: Scene, beast: Beast, player: Player)
	local root, humanoid, clock = Body.exposed(player), Body.humanoid(player), workspace:GetServerTimeNow()
	local hold, mind = holds[player], beast.mind
	if scene ~= now or not root or not humanoid or humanoid.Health <= 0 or clock < (knocked[player] or 0) then
		return
	elseif hold then
		if hold.beast ~= beast or hold.flyAt then
			return
		end
	else
		for _, name in BUSY do
			if player:GetAttribute(name) then
				return
			end
		end
		local x, z = Floor.map(root.Position)
		if Common.far(HauntedHouse.door(mind), { x = x, z = z }) > 13 then
			return
		end
	end
	knocked[player] = clock + 0.3
	local left = HauntedHouse.knock(mind, clock)
	if left then
		beast.part:SetAttribute("Knock", clock) -- for the sound
		if left > 0 then
			StateService.Tell(player, "HouseKnock", left)
		end
	end
end

-- For the hands ----------------------------------------------------------------------------------------------------

-- May this player use something of it from here? reach: from this spot, in map space. Nothing when they are held, hurt or too quick.
local function near(player: Player, x: number, z: number, reach: number): boolean
	local root, humanoid, clock = Body.exposed(player), Body.humanoid(player), workspace:GetServerTimeNow()
	if not root or not humanoid or humanoid.Health <= 0 or clock < (knocked[player] or 0) or holds[player] then
		return false
	end
	for _, name in BUSY do
		if player:GetAttribute(name) then
			return false
		end
	end
	local at = {} :: any
	at.x, at.z = Floor.map(root.Position)
	if Common.far(at, { x = x, z = z }) > reach then
		return false
	end
	knocked[player] = clock + 0.3
	return true
end

-- A button on the map. key: another one than E, when there are two in one place.
local function button(parent: Instance, at: Vector3, action: string, object: string, hold: number, act: (Player) -> (), other: boolean?): ProximityPrompt
	local prompt, bell = Instance.new("ProximityPrompt"), Instance.new("Attachment")
	prompt.Name, prompt.ActionText, prompt.ObjectText = action, action, object
	prompt.MaxActivationDistance, prompt.HoldDuration, prompt.RequiresLineOfSight, prompt.Enabled = 12, hold, false, false
	if other then
		prompt.KeyboardKeyCode, prompt.GamepadKeyCode, prompt.UIOffset = Enum.KeyCode.F, Enum.KeyCode.ButtonY, Vector2.new(0, 72)
	end
	bell.Name, bell.Position, bell.Parent = "Bell", at, parent
	prompt.Parent = bell
	prompt.Triggered:Connect(act)
	return prompt
end

-- Loot for whoever outwitted it, on free spots around it. Once.
local function gifts(now: Scene, beast: Beast, count: number, at: Common.Point, least: number, most: number)
	if beast.emptied then
		return
	end
	beast.emptied = true
	local kinds, random, avoid = StorageService.Kinds(), beast.mind.random, {}
	for _ = 1, if #kinds > 0 then count else 0 do
		local kind = kinds[random:NextInteger(1, #kinds)]
		local row = RunConfig.Loot[kind]
		local spot = Common.landing(now.field, random, at, least, most, avoid, 5) or Common.anywhere(now.field, at, least)
		if row and spot then
			table.insert(avoid, spot)
			StorageService.Spawn(kind, math.floor(row.value * RunConfig.depth(now.sheet.depth).reward * 1.5 + 0.5), now.map.place(Vector3.new(spot.x, 1.2, spot.z)))
		end
	end
end

local function current(now: any, beast: any): boolean -- a prompt may outlive its contract for a moment
	return scene == now and table.find((now :: Scene).beasts, beast) ~= nil
end
local function of(player: Player): Hold?
	return holds[player]
end
local function hurt(player: Player, hurts: number) -- never the last of it
	if StormService.Hurt then
		StormService.Hurt(player, hurts)
	end
end
local function target(): Vector3? -- where the thing to catch is, for whoever sees everything
	return if HugeService.Target then HugeService.Target() else nil
end
HugeService.Host = { hurt = hurt, target = target, way = way, ground = ground, around = around, warn = warn, take = take, let = let, reward = reward, gifts = gifts, near = near, button = button, current = current, of = of, holds = holds }

-- Coming and going ----------------------------------------------------------------------------------------------------

function HugeService.Unload()
	for player in table.clone(holds) do
		HugeService.Settle(player)
	end
	table.clear(holds)
	table.clear(knocked)
	local now = scene
	scene = nil
	for _, beast in if now then now.beasts else {} do
		local hand = HANDS[(now :: Scene).id]
		if hand and hand.stop then
			hand.stop(now, beast, HugeService.Host)
		end
		clear(beast)
		beast.part:Destroy()
	end
end

-- The red pen crossed it out. The map stays, so whatever it carried around goes back to the floor first.
function HugeService.Leave()
	local now = scene
	for _, beast in if now then now.beasts else {} do
		spill(now :: Scene, beast)
	end
	HugeService.Unload()
end

-- Whether this monster is one of them.
function HugeService.Load(map: any, sheet: any): boolean
	HugeService.Unload()
	local monster = sheet.monster
	local kind = if monster then KINDS[monster.id] else nil
	if not kind or not map.plan or not map.layout then
		return false
	end
	local floor = Grid.new(map.layout, map.plan, 1) -- where a person can stand
	SmashService.Watch(floor, 1)
	local field = Common.field(map.plan, floor, map.open == true, Homeward.map(floor))
	local high = Fit.Rows.Monsters[monster.id].high * (monster.scale or 1)
	local now: Scene = { map = map, sheet = sheet, id = monster.id, kind = kind, field = field, beasts = {}, at = math.huge, before = {}, noises = {}, last = math.huge, warned = {} }
	local hand = HANDS[monster.id]
	local crew = {} -- whoever is out there already, because the red pen wrote it
	for _, player in Players:GetPlayers() do
		local root = Body.exposed(player)
		if root and not CapsuleService.Contains(root.Position) then
			local x, z = Floor.map(root.Position)
			table.insert(crew, { x = x, z = z })
		end
	end
	for i = 1, if table.find(sheet.twists or {}, "Double") then 2 else 1 do
		local wait = (if hand then hand.first else FIRST[monster.id]) + (i - 1) * APART
		local more: any = if monster.id == "Cyclops" then high elseif monster.id == "HauntedHouse" and map.plan.chicken then { map.plan.chicken } else nil
		if hand and hand.more then
			more = hand.more(map, monster)
		end
		local mind = kind.new(field, sheet.seed + i * 53, wait, more)
		if kind.apart and (#crew > 0 or #now.beasts > 0) then -- and not in the other one
			local all = table.clone(crew)
			for _, other in now.beasts do
				table.insert(all, { x = other.mind.x, z = other.mind.z })
			end
			kind.apart(mind, all)
		end
		if i > 1 and mind.legs and mind.legs.feet then -- not in the other one
			mind.legs.x += 56
			for _, foot in mind.legs.feet do
				foot.x += 56
			end
		end
		local part = Instance.new("Part")
		part.Name, part.Size, part.Transparency = "Huge", Vector3.one, 1
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
		part:SetAttribute("Index", i)
		part:SetAttribute("Creature", monster.id)
		part:SetAttribute("High", high)
		part:SetAttribute("Scale", monster.scale or 1)
		part:SetAttribute("Open", field.open)
		part:AddTag("Glide")
		local beast: Beast = { mind = mind, part = part, shown = "", index = i, solid = nil, prompt = nil, rewarded = false, emptied = false, goods = {}, rattled = 0, own = {} }
		if monster.id == "HauntedHouse" then
			local prompt = Instance.new("ProximityPrompt")
			prompt.Name, prompt.ActionText, prompt.ObjectText = "Knock", "Knock", "Front door"
			prompt.MaxActivationDistance, prompt.HoldDuration, prompt.RequiresLineOfSight = 12, 0, false
			local bell = Instance.new("Attachment")
			bell.Name, bell.Position, bell.Parent = "Bell", Vector3.new(0, 5, -Huge.House.half - 0.5), part
			prompt.Parent, prompt.Enabled = bell, false
			prompt.Triggered:Connect(function(player: Player)
				knock(now, beast, player)
			end)
			beast.prompt = prompt
		end
		if hand and hand.start then
			hand.start(now, beast, HugeService.Host)
		end
		table.insert(now.beasts, beast)
	end
	scene = now
	return true
end

function HugeService.Open(clock: number)
	local now = scene
	if now then
		now.at, now.last = clock, CreatureService.Noises(math.huge, clock, now.noises)
		for _, beast in now.beasts do
			beast.mind.until_ += clock
			for _, name in { "since", "mealAt", "houseAt", "boredAt", "heardAt", table.unpack(now.kind.Clocks or {}) } do -- their clocks start now
				if beast.mind[name] then
					beast.mind[name] += clock
				end
			end
		end
	end
end

-- Everybody, with what they can be heard and seen by. Somebody who is out of reach is still there, so that nothing comes down on them.
local function people(now: Scene, clock: number): ({ Common.Person }, boolean)
	local list = {}
	local twists = now.sheet.twists or {}
	local echo = if table.find(twists, "Echoes") then RunConfig.Echo else 1
	local folder = now.map.folder
	local dark = folder:GetAttribute("Dark") == true or folder:GetAttribute("PowerCut") == true or folder:GetAttribute("Blackout") == true
	for player in now.before do
		if not player.Parent then
			now.before[player], now.warned[player] = nil, nil
		end
	end
	for _, player in Players:GetPlayers() do
		local root, humanoid = Body.exposed(player), Body.humanoid(player)
		if not root or not humanoid or humanoid.Health <= 0 or CapsuleService.Contains(root.Position) then
			now.before[player] = nil
			continue
		end
		local x, z = Floor.map(root.Position)
		local old = now.before[player]
		local vx, vz = 0, 0
		if old and clock > old.at then
			local gone = clock - old.at
			vx, vz = old.vx * 0.4 + math.clamp((x - old.x) / gone, -30, 30) * 0.6, old.vz * 0.4 + math.clamp((z - old.z) / gone, -30, 30) * 0.6
		end
		local safe = holds[player] ~= nil
		for _, name in BUSY do
			safe = safe or player:GetAttribute(name) ~= nil
		end
		if safe then
			vx, vz = 0, 0
		end
		now.before[player] = { x = x, z = z, vx = vx, vz = vz, at = clock }
		local pace = math.sqrt(vx * vx + vz * vz)
		local sneaks = player:GetAttribute("Gait") == "Sneak"
		local loud = if sneaks then 0 elseif pace > 18 then LOUD.Sprint elseif pace > 10 then LOUD.Walk else 0
		if player:GetAttribute("Carrying") == now.sheet.spec.target and pace > 3 then -- it cries in their arms
			loud = math.max(loud, CRYING)
		end
		local off = player:GetAttribute("TorchOff")
		local lookX, lookZ = CreatureService.Facing(player)
		table.insert(list, {
			id = player.UserId, x = x, z = z, vx = vx, vz = vz, loud = if safe then 0 else loud * echo, safe = safe, sneaks = sneaks,
			open = SmashService.Open(x, z) and not GearRules.papered(player, workspace:GetServerTimeNow()), covered = SmashService.Covered(x, z) or player:GetAttribute("Hidden") ~= nil,
			lamp = off == false or (off == nil and dark), face = math.atan2(lookX, lookZ),
		})
	end
	return list, dark
end

local function light(kind: string): boolean
	return Smash.Class[kind] == "Light"
end

local function show(now: Scene, beast: Beast)
	local mind, part = beast.mind, beast.part
	part.CFrame = CFrame.lookAlong(ground(now, mind.x, mind.z), way(mind.yaw))
	if now.id == "Cyclops" then
		part:SetAttribute("Look", way(mind.gaze))
		part:SetAttribute("Holds", mind.holds)
		for which, name in { [1] = "FootR", [-1] = "FootL" } do
			local at = mind.legs.feet[which]
			if not now.field.open then -- it only stands there
				at = { x = mind.x + math.cos(mind.yaw) * 9 * which, z = mind.z - math.sin(mind.yaw) * 9 * which }
			end
			if at then
				part:SetAttribute(name, ground(now, at.x, at.z))
			end
		end
	elseif now.id == "HauntedHouse" then
		for i, leg in mind.legs do
			part:SetAttribute("Leg" .. i, ground(now, leg.x, leg.z))
		end
		if beast.prompt then
			beast.prompt.Enabled = mind.mode == "Still" or mind.mode == "Stir" or mind.mode == "Walk" or mind.mode == "Carry"
		end
	end
	local changed = beast.shown ~= mind.mode
	if changed then
		local mode = mind.mode
		beast.shown = mode
		part:SetAttribute("To", if mind.to then ground(now, mind.to.x, mind.to.z) else nil)
		part:SetAttribute("Until", mind.until_)
		part:SetAttribute("Since", mind.since)
		part:SetAttribute("Mode", mode)
		if now.id == "Sandworm" and mode == "Hunt" then
			around(now, mind.x, mind.z, 120, "WormComes")
		elseif now.id == "Cyclops" and mode == "Blind" then
			around(now, mind.x, mind.z, 140, "Dazzled")
			if mind.dazzled >= 2 then
				reward(now, beast, "Dazzled")
			end
		elseif now.id == "HauntedHouse" then
			if mode == "Stir" then
				around(now, mind.x, mind.z, 24, "HouseUp")
			elseif mode == "Sleep" then
				treat(now, beast)
				reward(now, beast, "HouseSleeps")
			end
			if now.field.open and (mode == "Still" or mode == "Sleep") and not beast.solid then
				build(now, beast)
			elseif mode == "Walk" or mode == "Sit" or mode == "Away" then
				clear(beast)
			end
		end
	end
	if now.id == "Sandworm" and mind.fooled >= 3 then
		reward(now, beast, "WormFooled")
	end
	local hand = HANDS[now.id]
	if hand and hand.show then
		hand.show(now, beast, changed, HugeService.Host)
	end
	if not part.Parent then
		part.Parent = now.map.folder
	end
end

local Lunch = require(game:GetService("ReplicatedStorage").Run.LunchRules)
function HugeService.Lunch(at: Vector3, reach: number, list: { any })
	if not scene then return end
	for _, beast in scene.beasts do
		local mind = beast.mind
		if (scene.map.place(Vector3.new(mind.x, 0, mind.z)).Position - at).Magnitude <= reach then
			(beast :: any).lunch = 0
			table.insert(list, beast)
		end
	end
end

function HugeService.Step(clock: number)
	local now = scene
	if not now then
		return
	end
	keep(now, clock)
	if clock < now.at then
		return
	end
	now.at = clock + THINK
	now.last = CreatureService.Noises(now.last, clock, now.noises)
	while now.noises[1] and clock - now.noises[1].at > HEARD do
		table.remove(now.noises, 1)
	end
	local ends = closing()
	local all, dark = people(now, clock)
	local world: Common.World = {
		now = clock, depth = now.sheet.depth or 1, rage = table.find(now.sheet.twists or {}, "Rage") ~= nil, people = all, dark = dark, noises = now.noises,
		broken = SmashService.Broken(), stands = SmashService.Stands, left = if ends then ends - clock else nil,
	}
	local function blocked(x: number, z: number, radius: number): (boolean, boolean)
		return Giant.crowded(now.map.plan, SmashService.Broken() or {}, light, x, z, radius)
	end
	for _, beast in now.beasts do
		local mind = beast.mind
		if Lunch.skip(beast, THINK) then continue end
		local beats = mind.beats
		if now.id == "HauntedHouse" and mind.mode == "Stir" and #beast.goods == 0 then
			beast.goods = inside(now, beast)
		end
		now.kind.step(mind, world, blocked)
		for _, strike in mind.strikes do
			if strike.kind == "Step" then
				strike.bodyX, strike.bodyZ = mind.x, mind.z
			elseif strike.kind == "Peek" and now.id == "Cyclops" then
				around(now, strike.x, strike.z, 42, "EyePeek")
			end
			local zone = StrikeService.Add(strike, beast.index)
			if zone then
				zone:SetAttribute("Swing", strike.swing)
				zone:SetAttribute("Holds", strike.holds)
			end
		end
		table.clear(mind.strikes)
		for _, meal in mind.takes or {} do -- out of the ground and into its hand
			if meal.house then
				SmashService.Breach(meal.x, meal.z, 22, 4)
			else
				SmashService.Crush(meal.x, meal.z, 1.5, true)
			end
		end
		if mind.takes then
			table.clear(mind.takes)
		end
		for _, id in mind.boards or {} do
			local player = Players:GetPlayerByUserId(id)
			local hold = if player then take(now, player, beast) else nil
			if player and hold then
				StateService.Tell(player, if HANDS[now.id] then HANDS[now.id].took or "HouseTaken" else "HouseTaken")
			else
				mind.riders[id] = nil
			end
		end
		if mind.boards then
			table.clear(mind.boards)
		end
		if mind.tosses and #mind.tosses > 0 then
			for _, to in mind.tosses do
				local player = Players:GetPlayerByUserId(to.id)
				local hold = if player then holds[player] else nil
				if player and hold and hold.beast == beast then
					let(now, player, hold, if HANDS[now.id] and HANDS[now.id].from then (HANDS[now.id].from :: any)(now, beast, player) else beast.part.Position + Vector3.yAxis * ((if mind.field.open then Huge.House.legs else 0) + 5), to.x, to.z, clock)
				end
			end
			table.clear(mind.tosses)
			spill(now, beast)
		end
		if beats and now.id == "HauntedHouse" and mind.beats > beats then -- another step: everything in there jumps
			for player, hold in holds do
				if hold.beast == beast and not hold.flyAt and StormService.Hurt then
					StormService.Hurt(player, RATTLE)
				end
			end
		end
		if #beast.goods > 0 then
			if mind.mode == "Walk" then
				for i, id in beast.goods do
					StorageService.Float(id, (beast.part.CFrame * CFrame.new((i % 4 - 1.5) * 2.5, Huge.House.legs + 1, (i // 4) * 2.5 - 3)).Position)
				end
			elseif mind.mode ~= "Stir" then
				spill(now, beast)
			end
		end
		show(now, beast)
	end
end

-- A camera goes off here, and points this way.
function HugeService.Flash(at: Vector3, aim: Vector3): boolean
	local now = scene
	local hit = false
	for _, beast in if now and now.id == "Cyclops" then now.beasts else {} do
		local off = (beast.part.Position - at) * Vector3.new(1, 0, 1)
		if off.Magnitude > 1 and aim.Magnitude > 0.1 and off.Unit:Dot((aim * Vector3.new(1, 0, 1)).Unit) > 0.8 then
			local x, z = Floor.map(at)
			hit = Cyclops.flash(beast.mind, workspace:GetServerTimeNow(), x, z) or hit
		end
	end
	return hit
end

-- Something heavy landed here. Gives whether one of them felt it.
function HugeService.Flinch(x: number, z: number, radius: number, seconds: number, below: number?): boolean
	local felt, clock = false, workspace:GetServerTimeNow()
	local now = scene
	for _, beast in if now then now.beasts else {} do
		if (not below or beast.part:GetAttribute("High") < below) and (now :: Scene).kind.flinch(beast.mind, clock, x, z, radius, seconds) then
			felt = true
			beast.part:SetAttribute("Flinch", clock + seconds)
		end
	end
	return felt
end

-- Somebody who is held jumps, to get away.
function HugeService.Wriggle(player: Player)
	local now, hold = scene, holds[player]
	local hand = if now then HANDS[now.id] else nil
	if now and hold and hand and hand.wriggle and not hold.flyAt then
		local clock = workspace:GetServerTimeNow()
		if clock >= (knocked[player] or 0) then
			knocked[player] = clock + 0.2
			hand.wriggle(now, player, hold, HugeService.Host)
		end
	end
end

function HugeService.Look(): any -- for tests
	return scene and scene.beasts[1].mind
end

CurseService.Worm = HugeService.Swallow
CurseService.Held = HugeService.Holds
CurseService.Loose = HugeService.Settle
CurseService.Kick = HugeService.Wriggle

return HugeService
