--!strict
-- Puts creatures into a contract map. The brains live in Creatures and only see what this file tells them.
-- The server moves invisible bodies. Every client draws the animals on top of them, see CreatureController.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Lunch = require(game:GetService("ReplicatedStorage").Run.LunchRules)
local Body = require(script.Parent.Parent.Body)
local Brain = require(script.Parent.Parent.Creatures.Brain)
local CapsuleService = require(script.Parent.CapsuleService)
local Cat = require(script.Parent.Parent.Creatures.Cat)
local Chicken = require(script.Parent.Parent.Creatures.Chicken)
local Dinosaur = require(script.Parent.Parent.Creatures.Dinosaur)
local Granny = require(script.Parent.Parent.Creatures.Granny)
local Octopus = require(script.Parent.Parent.Creatures.Octopus)
local Rat = require(script.Parent.Parent.Creatures.Rat)
local Extras = require(game:GetService("ServerScriptService").Common.Extras)
local Fit = require(game:GetService("ReplicatedStorage").Run.Fit)
local Floor = require(script.Parent.Parent.Floor)
local GearRules = require(game:GetService("ReplicatedStorage").Run.GearRules)
local Grid = require(script.Parent.Parent.Creatures.Grid)
local Hunter = require(script.Parent.Parent.Creatures.Hunter)
local Kinds = require(script.Parent.Parent.Creatures.Kinds)
local Loaf = require(script.Parent.Parent.Creatures.Loaf)
local Pets = require(script.Parent.Parent.Creatures.Pets)
local Shifts = require(script.Parent.Parent.Backrooms.Shifts)
local Shy = require(script.Parent.Parent.Creatures.Shy)
local Siege = require(script.Parent.Parent.Creatures.Siege)
local Thought = require(script.Parent.Parent.Creatures.Thought)
local Turns = require(script.Parent.Parent.Turns)
local Upstairs = require(script.Parent.Parent.Upstairs)
local RunConfig = require(game:GetService("ReplicatedStorage").Run.RunConfig)
local RunText = require(game:GetService("ReplicatedStorage").Run.RunText)
local Sizes = require(script.Parent.Parent.Creatures.Sizes)
local Smash = require(script.Parent.Parent.Smash)
local Stimuli = require(script.Parent.Parent.Creatures.Stimuli)
local Tools = require(game:GetService("ReplicatedStorage").Run.Tools)
local Toughness = require(game:GetService("ReplicatedStorage").Run.Toughness)
local SmashService = require(script.Parent.SmashService)
local StateService = require(script.Parent.StateService)
local StorageService = require(script.Parent.StorageService)
local Pen = require(game:GetService("ReplicatedStorage").Run.Pen)
local Trades = require(game:GetService("ReplicatedStorage").Run.Trades)

local NerveService = require(script.Parent.NerveService)
local Ailments = require(game:GetService("ReplicatedStorage").Run.Ailments)
local VisitorService = require(script.Parent.VisitorService)
local Volcano = require(game:GetService("ReplicatedStorage").Run.Volcano)
local DepthPieces = require(game:GetService("ReplicatedStorage").Run.DepthPieces)
local CreatureService = {}
CreatureService.Trouble = 0
CreatureService.Alert = nil :: ((number) -> ())?

local STEP, THINK = 1 / 20, 0.2
local LAZY = { Roam = true, Leave = true, Wander = true, Search = true } :: { [string]: boolean }
local LEAST = 8 -- and the one whose turn it is gets on by so many pieces in any case, see Turns.go
local BUDGET = 0.003 -- seconds that all of them together may think in one step. Whoever is not done goes on in the next one, see Turns
local GROUNDED = { Ginger = true, Whirl = true, Croc = true, Trunk = true, Baby = true, Crab = true, Troll = true, Loaf = true } :: { [string]: boolean } -- own brains that take no stairs
local HEIGHT = 1.5 -- from the floor to the middle of the body
local CLATTER = 70 -- how far a dropped item is heard
type Animal = { departing: boolean?, bounce: number?, lunch: number?, name: string, tall: number, scale: number, brain: any, mind: Brain.Mind, world: Brain.World, model: Model, bubble: any, thinkAt: number, thought: Thought.Thought?, servedAt: number?, stolen: number?, arms: { number }?, sack: { { id: number, at: number } }?, struck: boolean?, extra: boolean?, twin: boolean?, grip: { any }?, might: number? } -- extra: head office sent it, nobody wrote it. twin: only here because of Double. grip, might: how it turns and what it breaks without any problem. sack: Santa's. arms: what an octopus holds. stolen: what a goose has in its beak
type Twists = { slick: boolean?, dark: boolean?, echo: boolean?, rage: boolean?, double: boolean?, pace: number?, sight: number?, loud: number? } -- the last three are factors, see Problems
type Size = Sizes.Size -- from Fit and Sizes
-- What a place without air does to whatever lives there, see MoonActs. hush: no noise from here carries. track: where somebody's trail leads
-- a monster that has nothing better to do. bound: how high one is after having come this far.
type Moon = { hush: (number, number) -> boolean, track: (Brain.Mind) -> Grid.Point?, bound: (number) -> number }
type Scene = { map: any, now: number, noises: Stimuli.List, prey: Animal, hunters: { Animal }, fakes: { Animal }, open: boolean, caught: boolean, held: boolean, cryAt: number, lamps: Folder?, twists: Twists, hunt: { sight: number, pace: number }, haze: number?, turn: boolean?, moon: Moon? } -- hunt: from Lands, for open ground. haze: see Haze
local scene: Scene?
-- Every monster that can hunt, and everything that can be caught: its brain, how high its bubble floats. Sizes are in Fit.
local TARGETS = { Chicken = { brain = Chicken, tall = 4.4 }, Cat = { brain = Cat, tall = 5.2 } } :: { [string]: { brain: any, tall: number } }
for name, brain in Pets do
	TARGETS[name] = { brain = brain, tall = 5 }
end
local HUNTERS = { Dinosaur = { brain = Dinosaur, tall = 13 } } :: { [string]: { brain: any, tall: number } } -- all others are rows in Kinds, played by Hunter
local BUSY = { Stalk = true, Notice = true, Chase = true, Snap = true, Windup = true, Charge = true, Miss = true, Proud = true, Air = true, Pop = true, Rest = true, Won = true, Smoke = true, Track = true, Carry = true } :: { [string]: boolean }
local BREAKS = { Light = true, Firm = true, Tall = true }
local last: { [Player]: { x: number, z: number, at: number, speed: number, up: number?, upAt: number? } } = {}

CreatureService.Hit = nil :: ((Player, string, Vector3, number?) -> ())? -- set by ContractService: who, the row in Kinds.Hurts, which way it pushes, and how much of the usual damage, see Sizes.hurt
CreatureService.Drive = nil :: ((any, number, number) -> boolean)? -- set by PairService: somebody else moves this animal now. Gives whether it did. mind.led: it does not think for itself meanwhile
CreatureService.Golden = nil :: ((Player) -> boolean)? -- set by ContractService: does this monster turn to gold at their touch?
CreatureService.Apart = nil :: ((BasePart, number, number, number) -> boolean)? -- set by JungleActs: is somebody too far above or below a monster that stands at x, z and is this big?
CreatureService.Drop = nil :: ((Player) -> ())? -- set by ContractService: lets go of what the contract has them carry
CreatureService.Strike = nil :: ((Hunter.Strike, number, Animal) -> ())? -- set by ContractService: an attack that is marked on the floor, and how strong it is
CreatureService.Landed = nil :: ((Vector3, Player?) -> ())? -- set by PyramidService: something thrown came down here
CreatureService.Overlooked = nil :: ((Player) -> boolean)? -- set by ZooActs: nobody that hunts notices them right now
CreatureService.Louder = nil :: ((number, number) -> number)? -- set by ZooActs: how much farther a noise carries from there
CreatureService.Ground = nil :: ((number, number) -> number)? -- set by AirportActs: how much higher the floor is there than the map says
CreatureService.Track = nil :: ((Brain.Mind) -> Grid.Point?)? -- set by PoolActs: where wet footprints lead a monster that has nothing better to do
CreatureService.Unseen = nil :: ((Brain.Mind, Brain.Person) -> boolean)? -- set by PoolActs: can this monster not see this person, such as up on the duck or through steam?
CreatureService.Loot = nil :: ((number) -> ())? -- set by CurseService: a pirate found this
CreatureService.Chest = nil :: Grid.Point? -- where he takes it, for as long as there is room
local looks: { [Player]: { x: number, z: number, at: number } } = {} -- where their cameras point, for whatever stops when it is looked at

local toMap = Floor.map

local function toWorld(x: number, z: number): Vector3 -- a direction
	return CapsuleService.Threshold:VectorToWorldSpace(Vector3.new(-x, 0, z))
end

local function show(now: Scene, animal: Animal)
	local mind = animal.mind
	local hop = 0
	if now.moon then
		local went = math.sqrt((mind.x - (mind.wasX or mind.x)) ^ 2 + (mind.z - (mind.wasZ or mind.z)) ^ 2)
		mind.wasX, mind.wasZ = mind.x, mind.z
		if went > 0.02 then
			mind.far = (mind.far or 0) + math.min(4, went)
			hop = now.moon.bound(mind.far)
		else -- whoever stops comes down, and the next bound begins on the ground
			hop = math.max(0, (mind.hung or 0) - 0.35)
			mind.far = 0
		end
		mind.hung = hop
	end
	local bounce = animal.bounce
	if bounce then
		local t = math.clamp((now.now - bounce) / 0.6, 0, 1)
		hop += 12 * t * (1 - t)
		if t == 1 then animal.bounce = nil end
	end
	local ground = CreatureService.Ground
	if ground then -- one step up and one step down again
		mind.stood = (mind.stood or 0) + (ground(mind.x, mind.z) - (mind.stood or 0)) * 0.35
	end
	local at = now.map.place(Vector3.new(mind.x, HEIGHT + (mind.high or 0) + (mind.over or 0) + (mind.up or 0) + (if ground then mind.stood else 0) + hop, mind.z))
	local root = animal.model.PrimaryPart :: BasePart
	root.CFrame = CFrame.lookAlong(at.Position, toWorld(math.sin(mind.yaw), math.cos(mind.yaw)))
end

local function makeBody(name: string, tall: number, scale: number): (Model, any)
	local model = Instance.new("Model")
	model.Name = name
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- its sound and bubble have to reach everyone
	model:SetAttribute("Creature", name)
	model:SetAttribute("Scale", scale)
	local body = Instance.new("Part")
	body.Name, body.Size, body.Transparency = "Body", Vector3.new(3, HEIGHT * 2, 3), 1
	body.Anchored, body.CanCollide, body.CanTouch, body.CanQuery, body.Massless, body.CastShadow = true, false, false, false, true, false
	body.Parent, model.PrimaryPart = model, body
	body:AddTag("Glide") -- it is moved in steps, by whoever moves it, and what hangs on it goes along
	local bubble = Instance.new("BillboardGui")
	bubble.Name, bubble.Size, bubble.StudsOffset, bubble.LightInfluence, bubble.Enabled = "Bubble", UDim2.fromScale(9, 1.7), Vector3.new(0, tall * scale, 0), 0, false
	bubble.MaxDistance = RunConfig.LabelReach.Speech
	local words = Instance.new("TextLabel")
	words.Name, words.Size, words.TextScaled = "Words", UDim2.fromScale(1, 1), true
	words.BackgroundColor3, words.TextColor3 = Color3.fromHex("FFF4D3"), Color3.fromHex("202440")
	words.FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold)
	local corner = Instance.new("UICorner")
	corner.CornerRadius, corner.Parent = UDim.new(0.3, 0), words
	bubble:AddTag("Speech") -- its look is made on the screen, see Sticker
	words.Parent, bubble.Parent = bubble, body
	return model, bubble
end

-- One sound, seen and heard: clients play it from the attribute, the bubble shows it to everyone who cannot hear it.
local function voice(animal: Animal, kind: string)
	if animal.model:GetAttribute("Mute") then
		return
	end
	animal.model:SetAttribute("Say", `{kind}#{math.random(1, 1e6)}`)
	local lines = ((RunText :: any)[animal.name] or {})[kind]
	if not lines and RunText.Pets[animal.name] then
		lines = RunText.Pets[animal.name][kind] or RunText.Pets.Any[kind]
	end
	if lines then
		local line, bubble = lines[math.random(#lines)], animal.bubble
		bubble.Words.Text, bubble.Enabled = line, true
		task.delay(1.8, function()
			if bubble.Parent and bubble.Words.Text == line then
				bubble.Enabled = false
			end
		end)
	end
end

-- May this be taken out of a pocket and be given back later? Nothing bought, and nothing of a lock. The red pen was not bought.
local function takable(item: any): boolean
	return (item.kind == Pen.Kind or Trades.refuses(item.kind) ~= "TradeNo") and not StorageService.Weight(item.id)
end

-- A goose takes what somebody holds, unless it was paid for or belongs to a lock. It is out of reach until the goose lets go of it.
local function snatch(now: Scene, animal: Animal, player: Player)
	if player:GetAttribute("AwayTill") then return end
	local held = StorageService.Held(player)
	if not held or not takable(held) then
		return
	end
	local id, kind = StorageService.Steal(player)
	if id and kind then
		animal.mind.haul, animal.mind.until_ = { id = id, at = now.now }, now.now
		animal.stolen = id
		animal.model:SetAttribute("HaulLook", if held.m then table.concat(held.m, ",") else nil)
		animal.model:SetAttribute("Haul", kind)
		StateService.Tell(player, "Snatched", RunConfig.Loot[kind].name)
	end
end

local function around(now: Scene, animal: Animal, i: number): Vector3
	local at = now.map.place(Vector3.new(animal.mind.x, 0, animal.mind.z)).Position
	return Vector3.new(at.X + math.cos(i * 2.4) * 1.5, Floor.at(at + Vector3.yAxis * 3), at.Z + math.sin(i * 2.4) * 1.5)
end

-- Everything rolls out of Santa's sack, or only what has been in it too long.
local function empty(now: Scene, animal: Animal, older: number?)
	local sack = animal.sack
	if not sack then
		return
	end
	local out = 0
	for i = #sack, 1, -1 do
		if not older or sack[i].at <= older then
			StorageService.Return(sack[i].id, around(now, animal, i))
			table.remove(sack, i)
			out += 1
		end
	end
	if out > 0 then
		animal.model:SetAttribute("Sack", #sack)
		if not older then
			voice(animal, "Startle")
			for _, player in Players:GetPlayers() do
				StateService.Tell(player, "SackOpen")
			end
		end
	end
end

-- A thing was dropped or thrown beside him.
local function atSack(position: Vector3)
	for _, hunter in if scene then scene.hunters else {} do
		if not hunter.lunch and hunter.sack then
			local x, z = toMap(position)
			if (x - hunter.mind.x) ^ 2 + (z - hunter.mind.z) ^ 2 <= Kinds.Santa.sack ^ 2 then
				empty(scene :: Scene, hunter)
			end
		end
	end
end

-- The naughtiest loses one thing into the sack.
local function takes(animal: Animal, player: Player)
	local first = StorageService.Pockets(player.UserId, takable)[1]
	local id = first and StorageService.Pick(player, first.slot :: number)
	if id then
		animal.sack = animal.sack or {}
		table.insert(animal.sack :: any, { id = id, at = scene and scene.now or 0 })
		animal.model:SetAttribute("Sack", #(animal.sack :: any))
		StateService.Tell(player, "Naughty")
	end
end

-- Empty hands get the oldest thing out of the sack, or else a little money, once a contract.
local function gives(animal: Animal, player: Player)
	local root = Body.exposed(player)
	if not root or not scene then
		return
	end
	local at = root.Position + root.CFrame.LookVector * 2
	at = Vector3.new(at.X, Floor.at(at), at.Z)
	local first = animal.sack and table.remove(animal.sack, 1)
	if first then
		StorageService.Return(first.id, at)
		animal.model:SetAttribute("Sack", #(animal.sack :: any))
	else
		StorageService.Spawn("Cash", math.floor(Kinds.Santa.present * RunConfig.depth(animal.world.depth).reward + 0.5), CFrame.new(at + Vector3.yAxis * 0.6))
	end
	StateService.Tell(player, "Present")
end

-- The one nest of the rats: the room spot furthest from the capsule.
local function nest(rooms: { Grid.Point }, fallback: Grid.Point): Grid.Point
	local best, most = fallback, -1
	for _, room in rooms do
		local far = math.min(Brain.away(room, { x = 0, z = 0 }), Kinds.Rats.far)
		if far > most then
			best, most = room, far
		end
	end
	return best
end

-- A rat drags what it took along the floor, or has let go of it.
local function drag(now: Scene, animal: Animal)
	local mind, haul = animal.mind, animal.mind.haul
	if not haul then
		return
	end
	local at = StorageService.At(haul.id)
	local x, z = 0, 0
	if at then
		x, z = toMap(at)
	end
	if not at or (x - mind.x) ^ 2 + (z - mind.z) ^ 2 > (Kinds.Rats.grabs + 1.5) ^ 2 then
		Rat.lost(mind, animal.world)
		return
	end
	local to = now.map.place(Vector3.new(mind.x, 0, mind.z)).Position
	StorageService.Float(haul.id, Vector3.new(to.X, Floor.at(to + Vector3.yAxis * 3), to.Z))
end

-- It lies where the goose is now.
local function letGo(now: Scene, animal: Animal)
	local id, mind = animal.stolen, animal.mind
	if id then
		animal.stolen, mind.haul = nil, nil
		animal.model:SetAttribute("Haul", nil)
		animal.model:SetAttribute("HaulLook", nil)
		local at = now.map.place(Vector3.new(mind.x, 0, mind.z)).Position
		StorageService.Return(id, Vector3.new(at.X, Floor.at(at + Vector3.yAxis * 3), at.Z))
		voice(animal, "Hiss")
	end
end

function CreatureService.Unload()
	scene = nil
	VisitorService.Unload()
	table.clear(last)
	table.clear(looks)
end

local function hatch(name: string, brain: any, mind: Brain.Mind, world: Brain.World, tall: number, map: any, scale: number): Animal
	local model, bubble = makeBody(name, tall, scale)
	model:SetAttribute("Nature", mind.nature)
	model:SetAttribute("Mode", mind.mode)
	local animal: Animal = { name = name, tall = tall, scale = scale, brain = brain, mind = mind, world = world, model = model, bubble = bubble, thinkAt = 0 }
	show({ map = map } :: any, animal)
	return animal
end

local SEATS = { "Chair", "Bench", "Sofa", "Stool", "Couch", "Throne", "Bed" }
local gifted: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any -- who has handed back a lost thing already

-- Grandma asks for an arm. Holding E is the answer, and she only takes it from somebody who is there.
local function offerArm(animal: Animal)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name, prompt.ActionText, prompt.ObjectText = "Arm", "Give an arm", "Grandma"
	prompt.MaxActivationDistance, prompt.HoldDuration, prompt.RequiresLineOfSight = 8, 1, false
	prompt.Enabled = false -- only while she asks, see step
	prompt.Parent = animal.model.PrimaryPart
	prompt.Triggered:Connect(function(player: Player)
		local root, humanoid = Body.exposed(player), Body.humanoid(player)
		if scene and scene.open and animal.model.Parent and root and humanoid and humanoid.Health > 0 and not CapsuleService.Contains(root.Position)
			and Body.near(player, (animal.model.PrimaryPart :: BasePart).Position, 10) then
			if Granny.take(animal.mind, player.UserId, scene.now) then
				StateService.Tell(player, "OnMyArm")
			end
		end
	end)
end

-- She sits and knits: a biscuit for whoever walked her there, and once a contract something that somebody lost.
local function seated(animal: Animal, userId: number)
	local player = Players:GetPlayerByUserId(userId)
	local humanoid = player and Body.humanoid(player)
	if not player or not humanoid or humanoid.Health <= 0 then
		return
	end
	humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + Kinds.Granny.heals)
	StateService.Tell(player, "Biscuit")
	if not gifted[animal.model] then
		gifted[animal.model] = true
		local at = (animal.model.PrimaryPart :: BasePart).CFrame * CFrame.new(0, 0, -3)
		StorageService.Spawn("Cash", math.floor(30 * RunConfig.depth(animal.world.depth).reward + 0.5), CFrame.new(at.X, Floor.at(at.Position) + 0.6, at.Z))
	end
end

-- Small ones bow to a crown, once in a while: they stand and do nothing. Big ones do not care.
function CreatureService.Bow(x: number, z: number, radius: number, seconds: number, again: number)
	for _, one in if scene then scene.hunters else {} do
		local mind, now = one.mind, (scene :: Scene).now
		if not one.lunch and (mind.power or 0) <= 1 and not mind.big and now >= (mind.bowed or 0) and Brain.away(mind, { x = x, z = z }) <= radius then
			mind.bowed, mind.pinned = now + again, math.max(mind.pinned or 0, now + seconds)
			Brain.stop(mind)
			voice(one, "Idle")
		end
	end
end

-- And the big ones want it: they know where the king is.
function CreatureService.Want(id: number, x: number, z: number, far: number)
	for _, one in if scene then scene.hunters else {} do
		local mind = one.mind
		if not one.lunch and mind.known and ((mind.power or 0) >= 2 or mind.big) and Brain.away(mind, { x = x, z = z }) <= far then
			mind.known[id] = { id = id, x = x, z = z, at = (scene :: Scene).now, seen = true, gait = "Walk" }
		end
	end
end

-- A sneeze: whatever small stands where hit says so tumbles over and lies there.
function CreatureService.Tumble(hit: (number, number) -> boolean, seconds: number)
	for _, one in if scene then scene.hunters else {} do
		local mind = one.mind
		if not one.lunch and (mind.power or 0) <= 1 and not mind.big and hit(mind.x, mind.z) then
			mind.pinned = math.max(mind.pinned or 0, (scene :: Scene).now + seconds)
			Brain.stop(mind)
			voice(one, "Startle")
		end
	end
end

-- Everything that hunts stands still for this long: a song, or gold.
function CreatureService.Pin(seconds: number, hunter: any?)
	if not scene then
		return
	end
	for _, one in if hunter then { hunter } else scene.hunters do
		if one.lunch then continue end
		one.mind.pinned = math.max(one.mind.pinned or 0, scene.now + seconds)
	end
end

-- Builds the target and whatever hunts, and returns the model of the one that has to be caught. No hunter walks in here when the
-- monster is too big for the place, see Fit and SurpriseService.
-- Workspace attributes for testing: DevSize for the monster, one of Sizes.Order. DevNature for the target, DevDinosaur for the dinosaur's nature or "Off".
function CreatureService.Load(map: any, seed: number, depth: number, twists: Twists?, monster: Size?, target: string, size: number?): Model
	CreatureService.Unload()
	local forced = workspace:GetAttribute("DevSize") :: any
	if monster and RunService:IsStudio() and table.find(Sizes.Order, forced) then -- the sheet itself, because GiantService and the clients read it too
		local place = if map.id and Fit.Rows.Places[map.id] then map.id else "Supermarket"
		local new = Sizes.make(Fit.monster(place, monster.id), place, forced, Random.new(seed))
		monster.form, monster.scale, monster.size, monster.build = new.form, new.scale, new.size, new.build
	end
	if map.folder then
		map.folder:SetAttribute("MonsterSize", monster and monster.size)
	end
	local plan, Layout, noises, crew = map.plan, map.layout, Stimuli.new(), #Players:GetPlayers()
	local spots, rooms = {}, {}
	for _, list in { plan.loot, plan.food, plan.hides } do
		for _, spot in list do
			table.insert(spots, spot)
		end
	end
	Upstairs.homes(plan) -- before anybody makes a copy of the plan, so that a house that falls is gone for all of them
	local feet = Grid.new(Layout, plan, 1) -- where people can walk, also up the stairs, for whoever waits at the bottom
	Grid.raise(feet, plan, 1, Upstairs.Tall)
	SmashService.Watch(feet, 1)
	local function world(floor: Grid.Floor): Brain.World
		return { floor = floor, feet = feet, now = 0, people = {}, noises = noises, crew = crew, depth = depth, food = plan.food, hides = plan.hides, spots = spots, rooms = rooms, lures = {}, sight = (twists or {} :: Twists).sight }
	end
	local quarry = TARGETS[target]
	local coop = Grid.new(Layout, plan, quarry.brain.Body)
	SmashService.Watch(coop, quarry.brain.Body)
	local hop = if quarry.brain.hops then Grid.new(Layout, Smash.without(plan, BREAKS), quarry.brain.Body) else nil
	if hop then
		SmashService.Watch(hop, quarry.brain.Body, BREAKS)
	end
	local nature = workspace:GetAttribute("DevNature") :: any
	local prey = quarry.brain.new(plan.chicken.x, plan.chicken.z, seed, if quarry.brain.Natures[nature] then nature else nil)
	local odd: Twists = twists or {}
	noises.echo = (if odd.echo then RunConfig.Echo else 1) * (odd.loud or 1) * (Layout.Hunt and Layout.Hunt.echo or 1) -- under water it carries further
	local grip = { prey.push, prey.twist } :: { any }
	if odd.slick then -- nobody has grip, so they start, stop and turn badly too
		prey.push, prey.twist = 45, 6
	end
	prey.tough = Toughness.of(target).live -- how fast, how sharp and how long, by the number of what was written
	local home = world(coop)
	home.hop, home.sight = hop, (home.sight or 1) * prey.tough
	local new: Scene = {
		map = map, now = 0, noises = noises, open = false, caught = false, held = false, cryAt = 8, twists = table.clone(odd),
		prey = hatch(target, quarry.brain, prey, home, quarry.tall, map, size or 1), hunters = {}, fakes = {}, hunt = Layout.Hunt or { sight = 1, pace = 1 },
	}
	new.prey.grip = grip
	scene = new
	CreatureService.Bring(monster or { id = "Dinosaur", form = "Whole", scale = 1 }, seed)
	return new.prey.model
end

-- Warm lamps come with a snowman, in rooms well apart and away from the capsule. They go with the map.
local function lamps(now: Scene, rooms: { Grid.Point }, seed: number): { any }
	local folder = Instance.new("Folder")
	folder.Name = "HeatLamps"
	local random, list = Random.new(seed + 71), {} :: { any }
	for _ = 1, Kinds.Snow.lamps do
		local best, most = nil, -math.huge
		for _, room in rooms do
			local near = math.min(70, Brain.away(room, { x = 0, z = 0 }))
			for _, lamp in list do
				near = math.min(near, Brain.away(room, lamp))
			end
			local score = near + random:NextNumber(0, 12)
			if score > most and Brain.away(room, { x = 0, z = 0 }) > 30 then
				best, most = room, score
			end
		end
		if not best then
			break
		end
		table.insert(list, { x = best.x, z = best.z, wide = Kinds.Snow.warm })
		local at = now.map.place(Vector3.new(best.x, 0, best.z)).Position
		local floor = Floor.at(at + Vector3.yAxis * 3)
		local part = Instance.new("Part")
		part.Name, part.Shape, part.Size = "HeatLamp", Enum.PartType.Ball, Vector3.one * 2.2
		part.Color, part.Material = Color3.fromHex("FF9A3C"), Enum.Material.Neon
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
		part.Position = Vector3.new(at.X, floor + 7, at.Z)
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Shadows, light.Parent = part.Color, Kinds.Snow.warm + 5, false, part
		local ring = Instance.new("Part")
		ring.Name, ring.Shape, ring.Size = "Warm", Enum.PartType.Cylinder, Vector3.new(0.1, Kinds.Snow.warm * 2, Kinds.Snow.warm * 2)
		ring.Color, ring.Material, ring.Transparency = part.Color, Enum.Material.Neon, 0.82
		ring.Anchored, ring.CanCollide, ring.CanTouch, ring.CanQuery = true, false, false, false
		ring.CFrame = CFrame.new(at.X, floor + 0.08, at.Z) * CFrame.Angles(0, 0, math.pi / 2)
		part.Parent, ring.Parent = folder, folder
		if DepthPieces.has("HeatLamp") then
			part.Transparency = 1
			local lamp = DepthPieces.make("HeatLamp", Vector3.new(1, 1, 1), part.Color)
			lamp:PivotTo(CFrame.new(at.X, floor + 0.5, at.Z))
			lamp.Parent = folder
		end
	end
	folder.Parent = now.map.folder
	now.lamps = folder
	return list
end

-- How far the nearest person is from this spot of the map, also from one floor to the next.
local function lonely(now: Scene, x: number, z: number): number
	local at, near = now.map.place(Vector3.new(x, 2, z)).Position, math.huge
	for _, player in Players:GetPlayers() do
		local root = Body.exposed(player)
		if root then
			near = math.min(near, (root.Position - at).Magnitude)
		end
	end
	return near
end

-- Is there any place that is so far from everybody? Otherwise whoever comes waits a little.
function CreatureService.Lonely(far: number): boolean
	local now = scene
	for _, spot in if now then now.prey.world.spots else {} do
		if lonely(now :: Scene, spot.x, spot.z) >= far then
			return true
		end
	end
	return false
end

-- Where somebody who comes late comes in: far from everybody, from the capsule and from whatever hunts already.
local function entry(now: Scene, floor: Grid.Floor, rooms: { Grid.Point }, safe: number, far: number): Grid.Point
	local list, best, most = table.clone(rooms), now.map.plan.hunter, -math.huge
	for _, spot in now.prey.world.spots do
		local id = Grid.nearest(floor, spot.x, spot.z)
		local at = if id then Grid.at(floor, id) else nil
		if at and Brain.away(at, spot) < 8 then
			table.insert(list, at)
		end
	end
	for _, at in list do
		local alone = lonely(now, at.x, at.z)
		local score = if alone >= far then 1000 else alone
		if Brain.away(at, { x = 0, z = 0 }) < safe then
			score -= 2000
		end
		local near = 60
		for _, other in now.hunters do
			near = math.min(near, Brain.away(at, { x = other.mind.x, z = other.mind.z }))
		end
		score += near * 0.5
		if score > most then
			best, most = at, score
		end
	end
	return best
end

-- Lets whatever hunts into the loaded map, instead of what was there. late: the red pen wrote it, so it comes in this far from everybody
-- and nothing else has to go. twins: only those that Double adds.
function CreatureService.Bring(want: Size, seed: number, extra: boolean?, late: { far: number, twins: boolean?, at: Grid.Point? }?) -- at: just one, and it starts here
	local new = scene :: Scene
	if not extra and not late then
		for _, old in new.hunters do
			old.model:Destroy()
		end
		table.clear(new.hunters)
		if new.lamps then
			new.lamps:Destroy()
			new.lamps = nil
		end
	end
	local map, odd, crew, depth = new.map, new.twists, new.prey.world.crew :: number, new.prey.world.depth :: number
	local plan, Layout, rooms = map.plan, map.layout, new.prey.world.rooms :: { Grid.Point }
	if extra or late then
		rooms = {}
	end
	local usual, kind = Extras.call("Run", "Kind", want.id) or Kinds.List[want.id], HUNTERS[want.id]
	local row = if usual then Sizes.row(usual, want.scale) else nil
	local ground = plan
	if plan.pool and Sizes.Swimmers[want.id] then -- the basin is a hole for everybody else
		ground = table.clone(plan)
		ground.things = {}
		for _, thing in plan.things do
			if thing.kind ~= "PoolBasin" then
				table.insert(ground.things, thing)
			end
		end
	end
	local tall = if row and GROUNDED[row.own or ""] then math.huge else Fit.Rows.Monsters[want.id].high * want.scale
	local wide = if row then Hunter.floor(Layout, if row.climbs then Smash.without(ground, BREAKS) else ground, row.body, tall) else Dinosaur.floor(Layout, plan, tall)
	table.clear(rooms)
	for _, room in plan.rooms do
		local id = room.wide and Grid.nearest(wide, room.box.x, room.box.z)
		if id then
			table.insert(rooms, Grid.at(wide, id))
		end
	end
	local function world(): Brain.World
		local same = table.clone(new.prey.world)
		same.rooms = rooms
		same.floor, same.people, same.lures, same.hop = wide, {}, {}, nil
		same.sight = (odd.sight or 1) * new.hunt.sight
		;(same :: any).wet = function(x: number, z: number): boolean -- for whatever minds water
			local wading = map.plan.wading
			return map.folder ~= nil and map.folder:GetAttribute("Flood") == true or wading ~= nil and wading(x, z)
		end
		return same
	end
	local wanted = workspace:GetAttribute("DevDinosaur") :: any
	local count = if wanted == "Off" or want.form == "Outside" then 0 elseif row and row.count then Sizes.count(row.count(crew, depth), want.size) else 1
	local single = count
	if odd.double and count > 0 then
		count = if row and row.horde then math.ceil(count * 1.6) else count * 2
	end
	if row and row.own == "Rat" then
		count = if count > 0 then row.count(crew, depth) else 0 -- a crowd is always twelve
		single = count
	end
	if extra or (late and late.at) then
		count, single = 1, 1
	elseif CreatureService.Driver then
		count = 1
	end
	local shared = { claims = {}, nest = nest(rooms, plan.hunter) } -- what the rats have between them
	local heat: { any } = if count > 0 and row and row.rolls then lamps(new, rooms, seed) else {}
	local rough, hard
	if count > 0 and row then
		SmashService.Watch(wide, row.body, if row.climbs then BREAKS else nil, row.own ~= "Whirl") -- the tornado breaks so much that this alone would cost too much
	elseif count > 0 then -- nobody else needs to know where a big body can go
		local small = { Light = true }
		rough, hard = Dinosaur.floor(Layout, Smash.without(plan, small)), Dinosaur.floor(Layout, Smash.without(plan, BREAKS))
		SmashService.Watch(wide, Dinosaur.Body, nil, true)
		SmashService.Watch(rough, Dinosaur.Body, small, true)
		SmashService.Watch(hard, Dinosaur.Body, BREAKS, true)
	end
	for i = if late and late.twins then single + 1 else 1, count do
		local at = plan.hunter
		if late then
			at = late.at or entry(new, wide, rooms, Layout.Safe, late.far)
		elseif i > 1 or extra then -- the second one starts as far from the first as it can, and just as far from the capsule
			local best = -math.huge
			for _, room in rooms do
				local score = -4 * math.max(0, Layout.Safe - Brain.away(room, { x = 0, z = 0 }))
				local near = Brain.away(room, plan.hunter)
				for _, other in new.hunters do
					near = math.min(near, Brain.away(room, { x = other.mind.x, z = other.mind.z }))
				end
				score += near
				if score > best and (not extra or Brain.away(room, { x = 0, z = 0 }) > Layout.Safe) then
					at, best = room, score
				end
			end
		end
		local mind = if row then Hunter.new(want.id, at.x, at.z, seed + (i - 1) * 101) else kind.brain.new(at.x, at.z, seed + (i - 1) * 101, if i == 1 and kind.brain.Natures[wanted] then wanted else nil)
		local scale = want.scale * (if count > 1 and not row then RunConfig.Twin elseif row and row.horde then 0.94 + 0.12 * mind.random:NextNumber() else 1)
		if row and row.own == "Whirl" then -- under a roof it is smaller, see Whirl
			local place = map.id and Fit.Rows.Places[map.id]
			mind.small = not (place and place.has.Sky)
			mind.lands = math.huge -- until StormService has sounded the siren
			mind.bare = Grid.new(Layout, Smash.without(plan, BREAKS), 0)
		end
		if row and row ~= Kinds.List[want.id] then
			mind.kind, mind.push, mind.twist = row, (row.push or 60) * want.scale ^ -0.3, (row.twist or 6) * want.scale ^ -0.4
		end
		mind.size, mind.power = scale, math.min(4, Sizes.power(Fit.Rows.Monsters[want.id].power or 2, want.size) + (if odd.rage then 1 else 0)) -- an angry one goes through walls
		mind.share = Sizes.hurt(want.scale)
		mind.big = want.size == "Big" and row ~= nil and not row.walls and not row.under and row.own ~= "Whirl"
		local grip = { mind.push, mind.twist } :: { any }
		if odd.slick then
			mind.push, mind.twist, mind.slick = math.min(24, mind.push), math.min(2.8, mind.twist), true
		end
		local animal = hatch(want.id, if row then Hunter else kind.brain, mind, world(), if row then Fit.Rows.Monsters[want.id].high + 1.5 else kind.tall, map, scale)
		animal.extra, animal.twin, animal.grip, animal.might = extra, i > single or nil, grip, Sizes.power(Fit.Rows.Monsters[want.id].power or 2, want.size)
		animal.world.rage, animal.world.rough, animal.world.hard = odd.rage == true, rough, hard
		;(animal.world :: any).heat = heat
		animal.world.smash = function(who: Brain.Mind, x: number, z: number): boolean
			return SmashService.Ram(who, wide, x, z, Dinosaur.Body)
		end
		animal.world.grab = function(who: Brain.Mind, to: Grid.Point, wait: number): Grid.Point?
			return SmashService.Grab(who, to.x, to.z, wait)
		end
		animal.model:SetAttribute("Hunter", true)
		animal.model:SetAttribute("Size", want.size)
		animal.model:SetAttribute("Build", want.build)
		animal.model:SetAttribute("Rage", odd.rage == true)
		if row and row.own == "Granny" then
			local seats = {}
			for _, thing in plan.things or {} do
				for _, word in SEATS do
					if string.find(thing.kind, word) then
						table.insert(seats, { x = thing.x, z = thing.z })
						break
					end
				end
			end
			;(animal.world :: any).seats = seats
			offerArm(animal)
		end
		if row and row.own == "Rat" then
			local own = animal.world :: any
			own.claims, own.nest = shared.claims, shared.nest
		end
		VisitorService.Bring(new, animal, i == 1 and not extra and not late)
		animal.thinkAt = THINK * i / (count + 1) -- they take turns thinking
		animal.model.Parent = map.folder
		table.insert(new.hunters, animal)
	end
end

-- The red pen. Whatever was written hunts no more: it gives back everything and is gone. Head office's own stay. twins: only what Double added.
function CreatureService.Dismiss(twins: boolean?, only: any?)
	local now = scene
	if not now then
		return
	end
	for i = #now.hunters, 1, -1 do
		local animal = now.hunters[i]
		if animal == only or (not only and not animal.extra and (not twins or animal.twin)) then
			letGo(now, animal)
			if animal.sack then
				for n, one in animal.sack :: any do
					StorageService.Return(one.id, around(now, animal, n))
				end
				animal.sack = nil
			end
			for n, id in animal.arms or {} do
				StorageService.Return(id, around(now, animal, n))
			end
			animal.arms = nil
			;(animal :: any).gone = true -- the card on its back stays, see LockService
			VisitorService.Part(now, animal)
			NerveService.Forget(animal)
			animal.model:Destroy()
			table.remove(now.hunters, i)
		end
	end
	if now.lamps and not twins and not only then
		now.lamps:Destroy()
		now.lamps = nil
	end
end

-- The red pen: another problem, for everybody who is here already.
function CreatureService.Retwist(twists: Twists)
	local now = scene
	if not now then
		return
	end
	local layout = now.map.layout
	now.twists = table.clone(twists)
	now.noises.echo = (if twists.echo then RunConfig.Echo else 1) * (twists.loud or 1) * (layout.Hunt and layout.Hunt.echo or 1)
	local prey = now.prey
	prey.world.sight = (twists.sight or 1) * ((prey.mind :: any).tough or 1)
	local grip = prey.grip or {}
	prey.mind.push, prey.mind.twist = if twists.slick then 45 else grip[1], if twists.slick then 6 else grip[2]
	prey.mind.pinned = nil
	for _, animal in now.hunters do
		local mind, own = animal.mind, animal.grip or { animal.mind.push, animal.mind.twist }
		mind.push, mind.twist, mind.slick = own[1], own[2], nil
		if twists.slick then
			mind.push, mind.twist, mind.slick = math.min(24, own[1] or 110), math.min(2.8, own[2] or 6), true
		end
		mind.pinned = nil -- by a song or a red light
		if mind.floats then
			mind.floats = now.now -- in a bubble that is gone, so down it comes
		end
		mind.power = math.min(4, (animal.might or 2) + (if twists.rage then 1 else 0))
		animal.world.rage = twists.rage == true
		animal.model:SetAttribute("Rage", twists.rage == true)
	end
end

-- The red pen: what has to be caught is something else from now on, right where it is. Gives its new model.
function CreatureService.Become(target: string, size: number, seed: number): Model?
	local now = scene
	local quarry = TARGETS[target]
	if not now or not quarry then
		return nil
	end
	CreatureService.Crumble(function()
		return true
	end)
	local old, plan, layout = now.prey, now.map.plan, now.map.layout
	local floor = Grid.new(layout, plan, quarry.brain.Body)
	SmashService.Watch(floor, quarry.brain.Body)
	local hop = if quarry.brain.hops then Grid.new(layout, Smash.without(plan, BREAKS), quarry.brain.Body) else nil
	if hop then
		SmashService.Watch(hop, quarry.brain.Body, BREAKS)
	end
	local x, z = toMap(old.model:GetPivot().Position)
	local id = if Grid.open(floor, x, z) then nil else Grid.nearest(floor, x, z)
	if id and z > 0 then -- it needs more room than the one before
		local at = Grid.at(floor, id)
		x, z = at.x, at.z
	end
	local mind = quarry.brain.new(x, z, seed, nil)
	local grip = { mind.push, mind.twist } :: { any }
	if now.twists.slick then
		mind.push, mind.twist = 45, 6
	end
	mind.tough, mind.yaw, mind.lockedAway = Toughness.of(target).live, old.mind.yaw, old.mind.lockedAway
	local home = table.clone(old.world)
	home.floor, home.hop, home.sight = floor, hop, (now.twists.sight or 1) * (mind.tough :: any)
	local animal = hatch(target, quarry.brain, mind, home, quarry.tall, now.map, size)
	local turn = old.model:GetPivot()
	if now.caught then -- it lies where somebody put it down, which may be the capsule
		animal.model:PivotTo(turn)
		animal.model:SetAttribute("Mode", if now.held then "Carried" else "Tired")
	end
	animal.grip, animal.thinkAt = grip, now.now
	local folder = old.model.Parent
	NerveService.Forget(old)
	old.model:Destroy()
	now.prey = animal
	animal.model.Parent = folder
	return animal.model
end

function CreatureService.Open()
	if scene then
		scene.open = true
	end
end

-- From now on somebody carries it, and it lets everyone know.
function CreatureService.Caught()
	if scene then
		local animal = scene.prey
		scene.caught, scene.held = true, true
		scene.cryAt = scene.now + 2.5
		animal.model:SetAttribute("Mode", "Carried")
		animal.model:SetAttribute("Speed", 0)
		voice(animal, "Caught")
		Stimuli.add(scene.noises, scene.now, "Squawk", animal.mind.x, animal.mind.z, 100, animal.mind)
	end
end

-- In somebody's arms it makes a scene. On the floor it sits there, out of breath.
function CreatureService.Held(held: boolean)
	if scene then
		scene.held = held
		scene.prey.model:SetAttribute("Mode", if held then "Carried" else "Tired")
	end
end

-- For the tricks of a target, see TrickService. Peace: how far around it nobody hunts. Greedy: it eats all loot, not only food.
CreatureService.Peace, CreatureService.Greedy = 0, false
CreatureService.Hush = nil :: (() -> boolean)? -- is somebody keeping it quiet?

-- Copies of the target that run off on their own. x, z: from there, instead of from where it is.
function CreatureService.Fake(count: number, x: number?, z: number?): { Model }
	local list = {}
	if scene then
		local old = scene.prey
		local near = if x and z then Grid.nearest(old.world.floor, x, z) else nil
		local from = if near then Grid.at(old.world.floor, near) else old.mind
		for _ = 1, count do
			local mind = old.brain.new(from.x, from.z, math.random(1, 1e6), old.mind.nature)
			mind.tough = old.mind.tough
			mind.yaw, mind.known, mind.mode, mind.since, mind.fledAt = old.mind.yaw, table.clone(old.mind.known), "Startle", scene.now, scene.now
			local fake = hatch(old.name, old.brain, mind, table.clone(old.world), old.tall, scene.map, old.scale)
			fake.model:SetAttribute("Fake", true)
			fake.model.Parent = scene.map.folder
			table.insert(scene.fakes, fake)
			table.insert(list, fake.model)
		end
	end
	return list
end

-- How well feet grip at this spot: 1 is normal. Set while some rooms have no gravity, see PlaceService.
CreatureService.Drag = nil :: ((number, number) -> number)?
CreatureService.Meet = nil :: ((number, number) -> number)?
CreatureService.Snow = nil :: ((number, number) -> number)? -- and how deep the snow lies there, see BotherService
local function wade(x: number, z: number): number
	return (if CreatureService.Meet then CreatureService.Meet(x, z) else 1) * (if CreatureService.Drag then CreatureService.Drag(x, z) else 1) * (if CreatureService.Snow then CreatureService.Snow(x, z) else 1)
end
CreatureService.Wards = {} :: { { x: number, z: number, wide: number } } -- fires that keep hunters away
CreatureService.Glow = nil :: { x: number, z: number, wide: number }? -- the candle of the pumpkin, which moves

-- Every safe circle there is right now.
local function wards(): { { x: number, z: number, wide: number } }
	if not CreatureService.Glow then
		return CreatureService.Wards
	end
	local list = table.clone(CreatureService.Wards)
	table.insert(list, CreatureService.Glow)
	return list
end

-- Drop the last sighting too, or a chase can continue on memory alone.
function CreatureService.LoseSight(player: Player)
	last[player] = nil
	for _, hunter in if scene then scene.hunters else {} do
		local mind = hunter.mind
		if mind.known then mind.known[player.UserId] = nil end
		if mind.target == player.UserId then
			mind.target = nil
			Brain.stop(mind)
		end
	end
end

-- Is something close after this player right now?
function CreatureService.Chased(id: number, x: number, z: number, near: number): boolean
	for _, hunter in if scene then scene.hunters else {} do
		local mind = hunter.mind
		if not NerveService.Down(hunter) and mind.target == id and BUSY[mind.mode] and Brain.away(mind, { x = x, z = z }) < near then
			return true
		end
	end
	return false
end

-- How many copies of the target run about.
function CreatureService.Doubles(): number
	return if scene then #scene.fakes else 0
end

-- Where the target and all its copies are, while nobody holds it.
function CreatureService.Flock(): { { x: number, z: number } }
	local list = {}
	for _, fake in if scene then scene.fakes else {} do
		table.insert(list, { x = fake.mind.x, z = fake.mind.z })
	end
	local x, z = CreatureService.Loose()
	if x and z and not (scene :: Scene).prey.mind.lockedAway then
		table.insert(list, { x = x, z = z })
	end
	return list
end

-- Takes away every copy that this says yes to.
function CreatureService.Crumble(gone: (Model) -> boolean): number
	local count = 0
	if scene then
		for i = #scene.fakes, 1, -1 do
			local fake = scene.fakes[i]
			if gone(fake.model) then
				fake.model:Destroy()
				table.remove(scene.fakes, i)
				count += 1
			end
		end
	end
	return count
end

-- Makes the target say something, or change its size.
function CreatureService.Say(kind: string)
	if scene then
		voice(scene.prey, kind)
	end
end
function CreatureService.Resize(share: number)
	if scene then
		scene.prey.model:SetAttribute("Scale", scene.prey.scale * share)
	end
end

-- Whether anybody can grab it, or it gets away once more and is out of reach for a moment.
function CreatureService.Escape(kind: string?)
	if scene then
		local mind, now = scene.prey.mind, scene.now
		mind.stamina, mind.mode, mind.since, mind.planAt, mind.fledAt = math.max(mind.stamina, 0.45), "Run", now, 0, now - 1
		voice(scene.prey, kind or "Gasp")
	end
end

-- Can the target and somebody at this place see each other?
function CreatureService.Sees(at: Grid.Point): boolean
	return scene ~= nil and Grid.sees(scene.prey.world.floor, scene.prey.mind, at)
end

-- The target is suddenly somewhere else, as calm as if nothing had happened.
function CreatureService.Move(x: number, z: number): boolean
	local id = scene and Grid.nearest(scene.prey.world.floor, x, z)
	if not scene or not id then
		return false
	end
	local mind, at = scene.prey.mind, Grid.at(scene.prey.world.floor, id)
	Brain.stop(mind)
	mind.x, mind.z, mind.until_, mind.spot = at.x, at.z, 0, nil
	table.clear(mind.known)
	Brain.become(mind, scene.now, "Wander")
	return true
end

-- Whatever hunts and steps here lies flat for a moment. Not everything has feet.
function CreatureService.Trip(x: number, z: number, radius: number, seconds: number?, source: string?, player: Player?): boolean
	local any = false
	for _, hunter in if scene then scene.hunters else {} do
		local mind = hunter.mind
		local kind = mind.kind
		local busy = mind.mode == "Crumbs" or mind.mode == "Rest" or mind.mode == "Stunned" or mind.mode == "Air" or mind.mode == "Gone" or mind.mode == "Vanish" or mind.mode == "Smoke" or mind.mode == "Pile" or mind.mode == "Melted"
		if (scene :: Scene).open and not busy and not (kind and (kind.walls or kind.under or kind.own == "Whirl")) and Brain.away(mind, { x = x, z = z }) < radius then
			if not NerveService.Hit(hunter, (scene :: Scene).now, source, player) then
				continue
			end
			Brain.stop(mind)
			mind.tripped = true -- whoever is in its belly gets out
			letGo(scene :: Scene, hunter)
			empty(scene :: Scene, hunter)
			mind.until_, any = (scene :: Scene).now + (seconds or 2.4), true
			hunter.model:SetAttribute("FlatFrom", workspace:GetServerTimeNow()) -- every screen lays it down, see Flop
			hunter.model:SetAttribute("FlatUntil", workspace:GetServerTimeNow() + (seconds or 2.4))
			Brain.become(mind, (scene :: Scene).now, if kind then "Rest" else "Stunned")
		end
	end
	return any
end

-- A present that has stood there for a while opens by itself, for this one person within far, and he knows where they are.
function CreatureService.Unwrap(id: number, far: number, wait: number): boolean
	for _, hunter in if scene and scene.open then scene.hunters else {} do
		local mind, now = hunter.mind, (scene :: Scene).now
		if not hunter.lunch and mind.mode == "Box" and now - mind.since >= wait then
			for _, person in hunter.world.people do
				if person.id == id and Brain.away(mind, person) < far then
					mind.target = id
					Brain.become(mind, now, "Pop")
					Brain.say(mind, "Spot", 90, hunter.world)
					return true
				end
			end
		end
	end
	return false
end

-- Music: whatever hunts within radius stops where it is, sways and forgets what it was doing. Told again as long as it plays.
function CreatureService.Lull(x: number, z: number, radius: number, seconds: number)
	for _, hunter in if scene then scene.hunters else {} do
		local mind, kind = hunter.mind, hunter.mind.kind
		if not hunter.lunch and (scene :: Scene).open and mind.mode ~= "Gone" and mind.mode ~= "Air" and mind.mode ~= "Vanish" and Brain.away(mind, { x = x, z = z }) < radius then
			local still = if kind then "Rest" else "Stunned"
			if mind.mode ~= still then
				Brain.stop(mind)
				mind.tripped = true -- whoever is in its belly gets out
				letGo(scene :: Scene, hunter)
				Brain.become(mind, (scene :: Scene).now, still)
			end
			mind.until_ = (scene :: Scene).now + seconds
		end
	end
end

-- A soap bubble holds one that Hunters() gave: up it goes, and it does nothing up there.
function CreatureService.Float(hunter: any, seconds: number, high: number)
	if hunter.lunch then return end
	if scene then
		hunter.mind.pinned = math.max(hunter.mind.pinned or 0, scene.now + seconds)
		hunter.mind.floats, hunter.mind.floatHigh = scene.now + seconds, high
		Brain.stop(hunter.mind)
	end
end

-- One that Hunters() gave lands somewhere else, and lies there for a while: out of the lake and onto the snow.
function CreatureService.Dunk(hunter: any, x: number, z: number, seconds: number)
	if hunter.lunch then return end
	if not scene then
		return
	end
	local mind, floor = hunter.mind, hunter.world.floor
	local id = Grid.nearest(floor, x, z)
	if not id then
		return
	end
	local at = Grid.at(floor, id)
	Brain.stop(mind)
	mind.tripped = true -- whoever is in its belly gets out
	letGo(scene, hunter)
	mind.x, mind.z, mind.up, mind.until_ = at.x, at.z, nil, scene.now + seconds
	Brain.become(mind, scene.now, if mind.kind then "Rest" else "Stunned")
	show(scene, hunter)
end

-- One that Hunters() gave is carried along by a river: it goes where the water takes it and does nothing meanwhile.
function CreatureService.Carry(hunter: any, x: number, z: number)
	if hunter.lunch then return end
	if not scene then
		return
	end
	local mind = hunter.mind
	Brain.stop(mind)
	mind.x, mind.z = x, z
	mind.pinned = math.max(mind.pinned or 0, scene.now + 0.3)
end

-- The thing to catch with everything that belongs to it, while it is loose and may go where it likes.
function CreatureService.Prey(): any
	return if scene and not scene.caught and not scene.prey.mind.lockedAway then scene.prey else nil
end

-- The tornado has this one, a hunter or the thing to catch: it is where the wind says, this high over the floor, and does nothing meanwhile.
function CreatureService.Lift(animal: any, x: number, z: number, high: number)
	if animal.lunch then return end
	if scene then
		local mind = animal.mind
		Brain.stop(mind)
		mind.x, mind.z, mind.over = x, z, high
		mind.pinned = math.max(mind.pinned or 0, scene.now + 0.3)
		show(scene, animal)
	end
end

-- The wind pushes one of them a little, but never into anything.
function CreatureService.Drift(animal: any, dx: number, dz: number)
	if animal.lunch then return end
	local mind = animal.mind
	if Grid.tread(animal.world.floor, mind, mind.x + dx, mind.z + dz) and scene and animal.model.PrimaryPart then
		show(scene, animal) -- one that is stunned is not drawn by its own step
	end
end

-- One that Hunters() gave leaves what it was doing and comes over, as near as said, and then looks at that spot. It thinks of nothing else
-- meanwhile. Told again some times a second for as long as it should last, afterwards it goes on where it was. Gives whether it is there.
-- nil: there is no way for it.
local AGAIN = 1 -- seconds between two looks for a way
function CreatureService.Call(hunter: any, x: number, z: number, near: number, dt: number): boolean?
	if hunter.lunch then return nil end
	local now = scene
	if not now or not now.open then
		return nil
	end
	local mind, goal = hunter.mind, { x = x, z = z }
	if (mind.pinned or 0) > now.now and mind.pinned ~= mind.calledPin then -- something else holds it, such as glue or the wind
		return false
	end
	local row = if type(mind.kind) == "table" then mind.kind else { body = Dinosaur.Body }
	local there = Brain.away(mind, goal) <= near + row.body and Grid.sees(hunter.world.floor, mind, goal)
	local new = (mind.calledTill or 0) < now.now
	mind.calledTill = now.now + 0.3
	if there then
		Brain.stop(mind)
		mind.face = math.atan2(x - mind.x, z - mind.z)
	elseif new or (Brain.arrived(mind) and now.now >= (mind.calledAt or 0) + AGAIN) then
		mind.calledAt = now.now
		local id = Grid.nearest(hunter.world.floor, x, z)
		local way = if id then Grid.path(hunter.world.floor, mind, Grid.at(hunter.world.floor, id)) else nil
		if not way then
			return nil
		end
		Brain.follow(mind, way, math.clamp(mind.want or 12, 11, 17))
	end
	mind.pinned = math.max(mind.pinned or 0, now.now + 0.3)
	mind.calledPin = mind.pinned
	Brain.move(mind, dt)
	show(now, hunter)
	return there
end

-- One that Hunters() gave is stuck where it stands, such as in caramel.
function CreatureService.Stick(hunter: any, seconds: number)
	if hunter.lunch then return end
	if scene then
		hunter.mind.pinned = math.max(hunter.mind.pinned or 0, scene.now + seconds)
		Brain.stop(hunter.mind)
	end
end

-- Where the thing to catch is, while nobody has it.
function CreatureService.Loose(): (number?, number?)
	if scene and not scene.caught then
		return scene.prey.mind.x, scene.prey.mind.z
	end
	return nil, nil
end

function CreatureService.First(): any
	return scene and scene.hunters[1]
end

-- Could whoever hunts by this name stand all the way from here to there?
function CreatureService.Free(name: string, x: number, z: number, toX: number, toZ: number): boolean
	for _, hunter in if scene then scene.hunters else {} do
		if hunter.name == name then
			local far = math.sqrt((toX - x) ^ 2 + (toZ - z) ^ 2)
			for i = 0, math.ceil(far) do
				local share = i / math.max(1, math.ceil(far))
				if not Grid.open(hunter.world.floor, x + (toX - x) * share, z + (toZ - z) * share) then
					return false
				end
			end
			return true
		end
	end
	return false
end

-- A spot of the map as a point in the world, while there is one.
function CreatureService.World(x: number, z: number): Vector3?
	return if scene then scene.map.place(Vector3.new(x, 0, z)).Position else nil
end

function CreatureService.Confine()
	if scene then
		scene.prey.mind.lockedAway = true
	end
end

function CreatureService.Unconfine()
	if scene then
		scene.prey.mind.lockedAway = nil
	end
end

function CreatureService.Release(site: any)
	if scene then
		scene.prey.mind.lockedAway = nil
		CreatureService.Move(site.x, site.z)
		CreatureService.Escape()
		show(scene, scene.prey)
	end
end

function CreatureService.Subjects(): { any }
	return NerveService.Subjects(scene)
end

function CreatureService.Apply(a: any, p: Player, cause: string, seconds: number, aim: Vector3)
	NerveService.Apply(scene, show, a, p, cause, seconds, aim)
end

-- A net on the target: for a moment it only gets on slowly. Gives its model, or nothing when there is none to slow down.
function CreatureService.Slow(seconds: number): Model?
	if not scene or not scene.open or scene.caught or scene.prey.mind.lockedAway or not scene.prey.model.Parent then
		return nil
	end
	(scene.prey.mind :: any).netted = scene.now + seconds
	return scene.prey.model
end

CreatureService.Map = toMap
function CreatureService.Clock(): number -- the clock that brains go by
	return if scene then scene.now else 0
end

-- The nearest hunter of this kind: its mind, and the model that clients draw it on.
function CreatureService.Closest(name: string, x: number, z: number): (Brain.Mind?, Model?)
	local best: Animal?, close = nil, math.huge
	for _, hunter in if scene then scene.hunters else {} do
		local gap = Brain.away(hunter.mind, { x = x, z = z })
		if hunter.name == name and gap < close then
			best, close = hunter, gap
		end
	end
	if best then
		return best.mind, best.model
	end
	return nil, nil
end

-- Where the hunter of this kind that is nearest could send somebody: places it knows, in map space.
function CreatureService.Rooms(name: string): { Grid.Point }
	for _, hunter in if scene then scene.hunters else {} do
		if hunter.name == name then
			return hunter.world.rooms
		end
	end
	return {}
end

-- A vampire that bit somebody is stronger for a while.
function CreatureService.Feed()
	for _, hunter in if scene then scene.hunters else {} do
		if hunter.name == "Vampire" then
			hunter.mind.fed = (scene :: Scene).now + Kinds.Fed.lasts
			hunter.model:SetAttribute("Fed", workspace:GetServerTimeNow() + Kinds.Fed.lasts)
			voice(hunter, "Fed")
		end
	end
end

-- A noise somewhere in the shop. Every creature in earshot hears it.
CreatureService.Ear = nil :: ((number, Vector3) -> ())? -- whoever counts noises, see CareService
function CreatureService.Noise(kind: string, position: Vector3, loud: number, by: any?)
	if CreatureService.Ear then
		CreatureService.Ear(loud, position)
	end
	if CreatureService.Alert and not (scene and scene.moon and scene.moon.hush(toMap(position))) then
		CreatureService.Alert(loud)
	end
	if scene then
		local x, z = toMap(position)
		loud *= if CreatureService.Louder then CreatureService.Louder(x, z) else 1
		if NerveService.Place() == "Museum" and loud == 130 and kind ~= "Song" then
			CreatureService.Trip(x, z, 5, 1, "Laser")
		end
		local feet = (scene.prey.world :: any).feet
		Stimuli.add(scene.noises, scene.now, kind, x, z, loud, by, nil, if feet then Grid.height(feet, x, z, position.Y - Floor.at(position)) else nil)
	end
end

-- Adds every noise since the last time to a list, for whoever is not one of the creatures. Nobody runs after what an animal says.
-- after: what it answered the last time, or math.huge to skip what there was. clock: stands in the list as the time of the noise.
function CreatureService.Noises(after: number, clock: number, list: { { x: number, z: number, loud: number, at: number } }): number
	if not scene then
		return 0
	end
	for _, noise in scene.noises.noises do
		if noise.id > after and noise.kind ~= "Squawk" then
			table.insert(list, { x = noise.x, z = noise.z, loud = noise.loud, at = clock })
		end
	end
	return scene.noises.count
end

-- Was there something this loud within so many studs of this spot? after: the last noise that counted, from the last time.
function CreatureService.Heard(x: number, z: number, near: number, loud: number, after: number): (boolean, number)
	if not scene then
		return false, 0
	end
	local list, last = Stimuli.heard(scene.noises, x, z, after)
	for _, noise in list do
		if noise.loud >= loud and noise.by ~= scene.prey.mind and (noise.x - x) ^ 2 + (noise.z - z) ^ 2 < near ^ 2 then
			return true, last
		end
	end
	return false, last
end

-- A place without air. It lasts as long as the scene does.
function CreatureService.Airless(moon: Moon)
	if scene then
		scene.moon, scene.noises.hush = moon, moon.hush
	end
end

-- Something hangs in the air, and hunters see only this share as far. 1 when it is gone.
function CreatureService.Haze(share: number)
	if scene then
		scene.haze = share
	end
end

-- The lights went out, or came back. In the dark everyone sees less of you.
function CreatureService.Dark(dark: boolean)
	if scene then
		scene.twists.dark = dark
	end
end

-- Where everything that hunts is, in map space.
-- body: how much room it needs to every side.
function CreatureService.Hunters(): { any }
	local list = {}
	for _, hunter in if scene then scene.hunters else {} do
		if hunter.lunch or hunter.departing then continue end
		local row = hunter.mind.kind
		local kind = if type(row) == "table" then row else { body = Dinosaur.Body }
		local mode = hunter.mind.mode
		table.insert(list, { x = hunter.mind.x, z = hunter.mind.z, body = kind.body, walls = kind.walls, under = kind.under,
			power = hunter.mind.power or 2, charging = mode == "Chase" or mode == "Charge", hunter = hunter })
	end
	return list
end

-- Where somebody's camera points, as told by their client. It can only ever make a monster stand still.
function CreatureService.Looks(player: Player, yaw: any)
	if type(yaw) == "number" and yaw == yaw and math.abs(yaw) < 10 then
		local way = CapsuleService.Threshold:VectorToObjectSpace(Vector3.new(math.sin(yaw), 0, math.cos(yaw)))
		looks[player] = { x = -way.X, z = way.Z, at = os.clock() }
	end
end

-- Somebody points something out to whoever listens to them. Where they look is what the server knows, never what a client claims.
function CreatureService.Point(player: Player): boolean
	local x, z = CreatureService.Facing(player)
	return VisitorService.Point(scene, player, x, z)
end

-- Which way somebody looks, in map space.
function CreatureService.Facing(player: Player): (number, number)
	local root, seen = Body.exposed(player), looks[player]
	if seen and os.clock() - seen.at < 0.7 then
		return seen.x, seen.z
	end
	local look = if root then CapsuleService.Threshold:VectorToObjectSpace(root.CFrame.LookVector) else Vector3.zero
	return -look.X, look.Z
end

-- Has a target got a brain of its own yet?
function CreatureService.Knows(target: string): boolean
	return TARGETS[target] ~= nil
end

-- A wall went up. Whoever was on their way through it looks for another way.
function CreatureService.Reroute()
	if scene then
		if not scene.caught then
			Shifts.reroute(scene.prey.mind, scene.prey.world.floor)
		end
		for _, hunter in scene.hunters do
			Shifts.reroute(hunter.mind, hunter.world.floor)
		end
	end
end

-- Is anybody running for their life right now?
function CreatureService.Hunting(): boolean
	for _, hunter in if scene then scene.hunters else {} do
		if not NerveService.Down(hunter) and BUSY[hunter.mind.mode] then
			return true
		end
	end
	return false
end

function CreatureService.Look(name: string?, number: number?): any -- for tests
	local animal: any = scene and (if name then scene.hunters[number or 1] else scene.prey)
	local mind = animal and animal.mind
	return mind and { mode = mind.mode, nature = mind.nature, x = mind.x, z = mind.z, stamina = mind.stamina, speed = mind.speed, mind = mind, now = scene.now }
end

-- Is this next to a fire?
function CreatureService.Warm(x: number, z: number): boolean
	for _, ward in wards() do
		if (ward.x - x) ^ 2 + (ward.z - z) ^ 2 < (ward.wide - 1) ^ 2 then
			return true
		end
	end
	return false
end

local function high(player: Player, root: BasePart): number -- how far their feet are above the floor
	local humanoid = Body.humanoid(player)
	return root.Position.Y - Floor.at(root.Position) - (if humanoid then humanoid.HipHeight + root.Size.Y / 2 else 3)
end

-- The floor of a building they stand on, for whoever wants to get up there. In the middle of a jump it is still the one they left.
local function upstairs(player: Player, root: BasePart, x: number, z: number, clock: number): number?
	local feet, before = scene and (scene.prey.world :: any).feet, last[player]
	local far = high(player, root)
	if not feet or far < 0.5 then
		if before then
			before.up, before.upAt = nil, clock
		end
		return nil
	end
	local humanoid = Body.humanoid(player)
	if before and before.upAt and clock - before.upAt < 2.5 and far > 2 and humanoid and humanoid.FloorMaterial == Enum.Material.Air then
		return before.up
	end
	local up = Grid.height(feet, x, z, far)
	if before then
		before.up, before.upAt = up, clock
	end
	return up
end

-- Where everyone is and how fast they really move. Nobody inside the capsule exists for a creature.
local function people(clock: number, dark: boolean?): { Brain.Person }
	local list = {}
	for _, player in Players:GetPlayers() do
		local root = Body.exposed(player)
		if root and not CapsuleService.Contains(root.Position) and not (CreatureService.Overlooked and CreatureService.Overlooked(player)) and not GearRules.papered(player, workspace:GetServerTimeNow()) and not player:GetAttribute("Hidden") and not player:GetAttribute("LootHidden") and not player:GetAttribute("Sheltered") and not player:GetAttribute("Swallowed") and not player:GetAttribute("Frozen") and not player:GetAttribute("Flight") and not player:GetAttribute("Detention") and not player:GetAttribute("Pawed") and not player:GetAttribute("Whirled") and not player:GetAttribute("Bubble") and not player:GetAttribute("Turtle") then
			local x, z = toMap(root.Position)
			local look = CapsuleService.Threshold:VectorToObjectSpace(root.CFrame.LookVector)
			local lookX, lookZ, seen = -look.X, look.Z, looks[player]
			if seen and os.clock() - seen.at < 0.7 then
				lookX, lookZ = seen.x, seen.z
			end
			local before = last[player]
			local speed = 0
			if before and clock > before.at then
				local wentX, wentZ = Grid.between(before, { x = x, z = z })
				local pace = math.sqrt(wentX ^ 2 + wentZ ^ 2) / (clock - before.at)
				speed = (before.speed + math.min(pace, 30)) / 2 -- one lag spike is not a sprint
			end
			last[player] = { x = x, z = z, at = clock, speed = speed, up = before and before.up, upAt = before and before.upAt }
			table.insert(list, { id = player.UserId, x = x, z = z, speed = speed, crouched = player:GetAttribute("Gait") == "Sneak", sprints = player:GetAttribute("Gait") == "Sprint", unlit = dark and player:GetAttribute("TorchOff") == true, wetBoots = player:GetAttribute("MeetStep") == "Moon", quiet = (player:GetAttribute("MeetNoise") or 1) * (player:GetAttribute("LootHush") or 1) * (player:GetAttribute("PerkQuiet") or 1) * Ailments.loud(player:GetAttribute("Clung") :: number?) * (if (player:GetAttribute("Rush") or 0) > workspace:GetServerTimeNow() then 2 else 1) * (if CreatureService.Louder then CreatureService.Louder(x, z) else 1), big = Ailments.seen(player:GetAttribute("HeadSize") or 1) * (if player:GetAttribute("EggGlow") then Volcano.Egg else 1), lookX = lookX, lookZ = lookZ, high = high(player, root), up = upstairs(player, root, x, z, clock), it = player:GetAttribute("It") == true or nil, laced = player:GetAttribute("Laced") == true or nil,
				holds = player:GetAttribute("Carrying") ~= nil or StorageService.Held(player) ~= nil or nil, load = #StorageService.Pockets(player.UserId, takable), hush = player:GetAttribute("Hushed") :: number? })
		else
			last[player] = nil
		end
	end
	return list
end

-- One becomes two, and both are a little smaller.
local function split(now: Scene, animal: Animal)
	local old, scale = animal.mind, animal.scale * 0.84
	local mind = Hunter.new(animal.name, old.x, old.z, math.random(1, 1e6))
	for _, key in { "push", "twist", "slick", "power", "yaw", "target", "hunger", "kind", "share", "size" } do
		mind[key] = old[key]
	end
	mind.until_, mind.mode, mind.since = now.now + 1.2, "Rest", now.now
	animal.scale = scale
	animal.model:SetAttribute("Scale", scale)
	local world = table.clone(animal.world)
	world.lures = {}
	local other = hatch(animal.name, animal.brain, mind, world, animal.tall, now.map, scale)
	other.model:SetAttribute("Hunter", true)
	for _, name in { "Size", "Build" } do
		other.model:SetAttribute(name, animal.model:GetAttribute(name))
	end
	other.model:SetAttribute("Rage", animal.model:GetAttribute("Rage"))
	other.extra, other.twin, other.grip, other.might = animal.extra, animal.twin, animal.grip, animal.might
	other.thinkAt = now.now + THINK * 0.5
	other.model.Parent = now.map.folder
	table.insert(now.hunters, other)
	voice(other, "Split")
end

-- An octopus lets go of everything, around itself.
local function dropArms(animal: Animal)
	for i, id in animal.arms or {} do
		local at = (animal.model.PrimaryPart :: BasePart).Position
		StorageService.Return(id, Vector3.new(at.X + math.cos(i) * 4, Floor.at(at), at.Z + math.sin(i) * 4))
	end
	animal.arms = nil
	animal.mind.arms = 0
	animal.model:SetAttribute("Arms", 0)
end

-- What the hunters know about where this player stands.
local function stands(player: Player): Brain.Person?
	for _, person in if scene then scene.prey.world.people else {} do
		if person.id == player.UserId then
			return person
		end
	end
	return nil
end

local function events(animal: Animal)
	local mind = animal.mind
	for _, event in mind.events :: { any } do
		if scene and mind.kind and VisitorService.Event(scene, animal, event) then
			continue
		elseif event[1] == "Ate" then
			StorageService.Eat(event[2])
		elseif event[1] == "Knock" then -- a paw, and something falls
			SmashService.Knock(event[2], math.sin(mind.yaw), math.cos(mind.yaw), mind)
			voice(animal, "Knock")
		elseif event[1] == "Steal" then
			local player = Players:GetPlayerByUserId(event[2])
			if player and Body.exposed(player) then
				local id = StorageService.Steal(player)
				if id then
					animal.arms = animal.arms or {}
					table.insert(animal.arms :: { number }, id)
					Octopus.holds(mind)
					animal.model:SetAttribute("Arms", mind.arms)
					StateService.Tell(player, "Tentacled")
				elseif player:GetAttribute("Carrying") and CreatureService.Drop then
					CreatureService.Drop(player) -- the thing of the contract it only knocks out of their arms
					StateService.Tell(player, "Tentacled")
				end
			end
		elseif event[1] == "Take" or event[1] == "Gift" then
			local player = Players:GetPlayerByUserId(event[2])
			if player and Body.exposed(player) then
				(if event[1] == "Take" then takes else gives)(animal, player)
			end
		elseif event[1] == "Stash" then
			local nest_ = (animal.world :: any).nest
			local at = scene and nest_ and scene.map.place(Vector3.new(nest_.x + math.cos(event[2]) * 2, 0, nest_.z + math.sin(event[2]) * 2)).Position
			if at then
				StorageService.Float(event[2], Vector3.new(at.X, Floor.at(at + Vector3.yAxis * 3), at.Z))
			end
		elseif event[1] == "DropAll" then
			dropArms(animal)
		elseif event[1] == "Seated" then
			seated(animal, event[2])
		elseif event[1] == "Tongue" then
			SmashService.Bump(event[2], event[3], 2, event[4], event[5], mind)
		elseif event[1] == "Drop" then
			if scene then
				letGo(scene, animal)
			end
		elseif event[1] == "Split" then
			if scene and #scene.hunters < (Kinds.List[animal.name].splits or 0) then
				split(scene, animal)
			end
		elseif type(event[2]) == "number" and event[1] == "Loot" then
			if CreatureService.Loot then
				CreatureService.Loot(event[2])
			end
		elseif event[1] == "Hit" then
			local player = Players:GetPlayerByUserId(event[2])
			local root = player and Body.exposed(player)
			if player and root and CreatureService.Hit then
				local x, z = toMap(root.Position)
				local feet, mine = stands(player), { x = mind.x, z = mind.z, up = mind.up }
				local theirs = { x = x, z = z, up = Floor.up(root.Position) or (feet and feet.up) }
				if not Siege.touches(animal.world.floor, mine, theirs, animal.scale) or CreatureService.Warm(x, z) then -- not through the floor they stand on, and not into a fire
					if event[3] == "Pawed" then
						mind.paw = nil
					end
					continue
				end
				if CreatureService.Apart and CreatureService.Apart(root, mind.x, mind.z, animal.scale) then -- up on the cliff, down in the gorge, see JungleActs
					if event[3] == "Pawed" then
						mind.paw = nil
					end
					continue
				end
				if CreatureService.Golden and CreatureService.Golden(player) then -- it turns to gold, once for each of them
					CreatureService.Pin(4, animal)
					animal.model:SetAttribute("Gilded", workspace:GetServerTimeNow() + 4)
					continue
				end
				local away = Vector3.new(x - mind.x, 0, z - mind.z)
				local side = if away.Magnitude > 0.5 then away.Unit else Vector3.new(math.sin(mind.yaw), 0, math.cos(mind.yaw))
				CreatureService.Hit(player, event[3], toWorld(side.X, side.Z), mind.share)
				if event[3] == "Pawed" and not player:GetAttribute("Pawed") then
					mind.paw = nil -- it came to nothing
				end
				if scene and mind.kind and mind.kind.snatches and not animal.stolen then
					snatch(scene, animal, player)
				end
			end
		else
			voice(animal, event[1])
		end
	end
	table.clear(mind.events)
end

local function lures(meat: boolean, all: boolean?): { any }
	local list = {}
	for _, lure in StorageService.Lures(all) do
		if not meat or lure.meat then
			local x, z = toMap(lure.position)
			table.insert(list, { id = lure.id, x = x, z = z })
		end
	end
	return list
end

-- Where the crew has to get to, for whatever likes to lie in the way: the thing, the markers of the task, or the way home.
local function goals(now: Scene): { Grid.Point }
	local list: { Grid.Point } = {}
	if now.caught then
		table.insert(list, { x = 0, z = Kinds.Loaf.home + 4 })
	elseif now.prey.model.Parent then
		table.insert(list, { x = now.prey.mind.x, z = now.prey.mind.z })
	end
	for _, player in Players:GetPlayers() do
		local json = player:GetAttribute("TaskGoals")
		if type(json) == "string" then
			for _, goal in HttpService:JSONDecode(json) do
				local x, z = toMap(Vector3.new(goal.x, goal.y, goal.z))
				table.insert(list, { x = x, z = z })
			end
			break
		end
	end
	return list
end

-- Solid while it lies there, so that it really is in the way. Low enough to hop over, and never around somebody.
local function lie(now: Scene, hunter: Animal)
	local body = hunter.model.PrimaryPart :: BasePart
	local down = hunter.mind.mode == "Lie"
	if down and not body.CanCollide then
		for _, person in hunter.world.people do
			if Brain.away(person, hunter.mind) < 5 then
				return
			end
		end
		body.Size, body.CanCollide = Vector3.new(4.6, 2.8, 4.6) * hunter.scale, true
	elseif not down and body.CanCollide then
		body.Size, body.CanCollide = Vector3.new(3, HEIGHT * 2, 3), false
	end
	for _, other in now.hunters do
		if down and other ~= hunter and other.mind.kind and not other.mind.kind.lies and Loaf.calms(hunter.mind, other.mind) then
			Loaf.calm(other.mind, now.now)
		end
	end
end

local function think(now: Scene, animal: Animal)
	if animal.mind.led then
		return
	end
	local world, mind = animal.world, animal.mind
	world.crew = math.max(1, #Players:GetPlayers())
	local eats = mind.kind ~= nil and mind.kind.eats == true
	local toyed, lies = mind.kind ~= nil and mind.kind.toyed == true, mind.kind ~= nil and mind.kind.lies == true
	world.lures = lures(animal ~= now.prey and not eats and not toyed and not lies, eats or toyed or (animal == now.prey and CreatureService.Greedy))
	if lies then
		(world :: any).goals = goals(now)
	end
	if mind.kind and mind.kind.rolls then -- campfires melt it just as well as its own lamps
		local mine = (world :: any).warmth or (world :: any).heat or {}
		;(world :: any).warmth = mine
		local all = table.clone(mine)
		for _, ward in wards() do
			table.insert(all, ward)
		end
		;(world :: any).heat = all
	end
	VisitorService.Think(now, animal)
	if mind.kind and mind.kind.own == "Rat" then
		local prizes = {}
		for _, one in StorageService.Lying() do
			if not CapsuleService.Contains(one.position) and not StorageService.Weight(one.id) then -- the weights of a lock stay
				local x, z = toMap(one.position)
				table.insert(prizes, { id = one.id, x = x, z = z, heavy = one.heavy })
			end
		end
		world.prizes = prizes
		;(world :: any).dark = now.twists.dark == true
	end
	local chest = CreatureService.Chest
	if mind.kind and mind.kind.loots then
		local prizes = {}
		for _, one in if chest then StorageService.Lying() else {} do
			local x, z = toMap(one.position)
			if Brain.away(chest :: Grid.Point, { x = x, z = z }) > Kinds.Chest.near then
				table.insert(prizes, { id = one.id, x = x, z = z })
			end
		end
		world.prizes = prizes
	end
	if animal.brain.toys then
		world.toys = animal.brain.toys(now.map.plan, Smash.Class, SmashService.Broken())
	end
	if animal == now.prey or lies or table.find(now.fakes, animal) then
		animal.brain.think(mind, world)
	else
		Siege.think(animal.brain, mind, world)
	end
	-- With nothing better to do, a hunter goes where the footprints lead.
	local track = if now.moon then now.moon.track else CreatureService.Track
	if track and animal ~= now.prey and not mind.siege and not lies and not (mind.kind and mind.kind.own) and (mind.mode == "Roam" or mind.mode == "Wander" or mind.mode == "Search") then
		local to = track(mind)
		if to and (mind.trail ~= to or mind.way ~= mind.trailWay or Brain.arrived(mind)) then
			local pace = if mind.kind then (mind.kind.roam + mind.kind.run) / 2 else Dinosaur.legs(world.crew, world.depth or 1) * 0.75
			Brain.follow(mind, Grid.path(world.floor, mind, to), pace)
			mind.trail, mind.trailWay = to, mind.way
		end
	end
	animal.model:SetAttribute("Mode", if mind.mode == "Eat" and not Brain.arrived(mind) then "Wander" else mind.mode)
end

local function ponder(now: Scene, animal: Animal, till: number, least: number?)
	Thought.go(animal, now.now, till, function()
		think(now, animal)
	end, animal == now.prey, least)
end

-- Whose face a doppelganger wears: somebody of the crew, if possible not the one it is after. The avatar itself is put on by every screen.
local function disguise(now: Scene, animal: Animal, whom: Player?)
	local list = Players:GetPlayers()
	if not whom and #list > 1 then
		for i = #list, 1, -1 do
			if list[i].UserId == animal.mind.target or list[i].UserId == animal.model:GetAttribute("Wears") then
				table.remove(list, i)
			end
		end
	end
	local face = whom or (if #list > 0 then list[math.random(#list)] else nil)
	if face then
		animal.mind.wornAt = now.now
		animal.model:SetAttribute("Wears", face.UserId)
	end
end

-- It touched somebody, and now it looks like them.
function CreatureService.Wear(player: Player)
	local root = Body.exposed(player)
	if scene and root then
		local x, z = toMap(root.Position)
		local mind = CreatureService.Closest("Doppelganger", x, z)
		for _, hunter in scene.hunters do
			if mind and hunter.mind == mind then
				disguise(scene, hunter, player)
			end
		end
	end
end

-- A big one does not walk round everything. Small things fly out of its way, and when somebody it knows about is behind an inner wall it
-- stops, roars and goes through. The pause is the warning.
local BARGE = { wait = 0.9, rest = 6, most = 8, far = 8, near = 45 }
local function barge(now: Scene, hunter: Animal)
	local mind = hunter.mind
	local plan = mind.barge
	if plan then
		if now.now >= plan.at then
			mind.barge = nil
			SmashService.Breach(plan.x, plan.z, mind.kind.body * 2 + 2, 3)
			hunter.thinkAt = now.now
		end
		return
	elseif mind.mode ~= "Chase" and not mind.siege or now.now < (mind.bargeAt or 0) then
		return
	end
	mind.bargeAt = now.now + 0.3
	SmashService.Bump(mind.x, mind.z, mind.kind.body + 1, math.sin(mind.yaw), math.cos(mind.yaw), mind)
	local known = mind.target and mind.known[mind.target]
	local gap = known and Brain.away(mind, known) or math.huge
	if gap > BARGE.near or gap < 3 or (mind.barged or 0) >= BARGE.most or Grid.sees(hunter.world.floor, mind, known) then
		return
	end
	local dx, dz = (known.x - mind.x) / gap, (known.z - mind.z) / gap
	local wall = SmashService.Ahead(mind.x, mind.z, dx, dz, math.min(BARGE.far, gap))
	if wall then
		mind.barge, mind.barged, mind.bargeAt = { x = wall.x, z = wall.z, at = now.now + BARGE.wait }, (mind.barged or 0) + 1, now.now + BARGE.rest
		mind.pinned = now.now + BARGE.wait
		mind.yaw = math.atan2(dx, dz)
		Brain.stop(mind)
		show(now, hunter)
		voice(hunter, "Spot")
	end
end

CreatureService.Driver = nil :: any -- a player who is the monster, see MonsterDriver. Drive is for the extras
local function driven(now: Scene, animal: Animal): boolean
	local drive = CreatureService.Drive
	if not drive then
		animal.mind.led = nil
		return false
	elseif not drive(animal, now.now, STEP) then
		return false
	end
	show(now, animal)
	return true
end

function CreatureService.Lunch(animal: any, stop: boolean)
	if not scene then return end
	if stop then
		animal.lunch = scene.now
	elseif animal.lunch then
		local dt = scene.now - animal.lunch
		animal.lunch = nil
		Lunch.delay(animal.mind, dt)
		Lunch.shift(animal, dt)
		if animal.thought then Lunch.shift(animal.thought, dt) end
		for _, item in animal.sack or {} do
			if type(item) == "table" and item.at then item.at += dt end
		end
		animal.mind.heard = scene.noises.count
		NerveService.Resume(animal, dt)
	end
end

local function step(now: Scene, ends: number) -- ends: until then there is time to think
	now.now += STEP
	NerveService.Check(now.now, now.hunters)
	local prey = now.prey
	prey.world.now = now.now

	if now.now >= prey.thinkAt then
		prey.thinkAt = now.now + THINK
		local crowd = people(now.now, now.twists.dark)
		prey.world.people = crowd
		Brain.footsteps(prey.world)
		prey.world.people = table.clone(crowd)
		local peace = CreatureService.Peace
		local seen = if peace > 0 then {} else crowd
		for _, person in if peace > 0 then crowd else {} do -- nobody hunts anybody next to a capybara
			if Brain.away(person, prey.mind) > peace then
				table.insert(seen, person)
			end
		end
		for i, hunter in now.hunters do -- the target wants nothing to do with them either
			local unseen, mine = CreatureService.Unseen, seen
			if unseen then
				mine = {}
				for _, person in seen do
					if not unseen(hunter.mind, person) then
						table.insert(mine, person)
					end
				end
			end
			hunter.world.people, hunter.world.alarm = mine, now.caught
			table.insert(prey.world.people, { id = `Hunter{i}`, x = hunter.mind.x, z = hunter.mind.z, speed = hunter.mind.speed, crouched = false })
		end
		if now.caught then
			local mind = prey.mind
			mind.x, mind.z = toMap((prey.model.PrimaryPart :: BasePart).Position)
			prey.thought = nil
			if now.held and now.now >= now.cryAt then
				now.cryAt = now.now + mind.random:NextNumber(4, 7)
				local quiet = CreatureService.Hush ~= nil and CreatureService.Hush()
				local cry = if quiet then 0 else prey.brain.cry or 100
				if mind.z > 0 and cry > 0 then -- quiet once it is aboard
					Stimuli.add(now.noises, now.now, "Squawk", mind.x, mind.z, cry, mind)
				end
				voice(prey, if quiet then "Peep" else "Carried")
			end
		elseif not prey.mind.lockedAway and now.now >= (prey.mind.pinned or 0) then
			ponder(now, prey, ends - BUDGET * 0.6)
		end
	elseif prey.thought and not now.caught and not prey.mind.lockedAway and now.now >= (prey.mind.pinned or 0) then
		ponder(now, prey, ends - BUDGET * 0.6)
	end
	for _, fake in now.fakes do -- they do as they would, and nobody can hold them
		fake.world.now, fake.world.people = now.now, prey.world.people
		if fake.thought or now.now >= fake.thinkAt then
			fake.thinkAt = now.now + THINK
			ponder(now, fake, ends - BUDGET * 0.4)
		end
		if driven(now, fake) then
			continue
		end
		fake.brain.move(fake.mind, fake.world, STEP * (now.twists.pace or 1))
		show(now, fake)
		events(fake)
	end
	if not now.caught and not prey.mind.lockedAway and now.now >= (prey.mind.pinned or 0) and not driven(now, prey) then
		prey.brain.move(prey.mind, prey.world, STEP * (now.twists.pace or 1) * wade(prey.mind.x, prey.mind.z) * (if now.now < ((prey.mind :: any).netted or 0) then Tools.Slow else 1))
		if prey.world.hop then
			local over = if prey.mind.mode == "Run" then SmashService.Top(prey.mind.x, prey.mind.z) else 0
			prey.mind.over = (prey.mind.over or 0) + (over - (prey.mind.over or 0)) * 0.4
		end
		show(now, prey)
		events(prey)
	end

	-- Between two thoughts they still have to know where everyone really is, or a charge would miss.
	for _, person in if now.hunters[1] then prey.world.people else {} do -- the same ones that every hunter looks at
		local player = if type(person.id) == "number" then Players:GetPlayerByUserId(person.id) else nil -- the target sees hunters as people too
		local root = player and Body.exposed(player)
		if root then
			person.x, person.z = toMap(root.Position)
			person.up = upstairs(player :: Player, root, person.x, person.z, now.now)
		end
	end
	local first, since = nil :: Animal?, math.huge -- whoever has waited longest. Most of the time is kept for it, or the last of a long list would never get a turn
	now.turn = not now.turn
	for _, hunter in now.hunters do
		if hunter.lunch or hunter.departing then continue end
		local thought = hunter.thought -- in every other step it is the thought that began first, so that they are finished one after another. A stroll can wait
		local waits = if not thought then hunter.thinkAt + (if now.turn then 1 else 0) elseif now.turn then thought.since + (if LAZY[hunter.mind.mode] then 3 else 0) else hunter.servedAt :: number
		if (now.now >= waits or thought) and waits < since then
			first, since = hunter, waits
		end
	end
	for i, hunter in now.hunters do
		if hunter.lunch or hunter.departing then continue end
		hunter.world.now = now.now
		if hunter.mind.big then
			barge(now, hunter)
		end
		if (hunter.mind.power or 0) >= 3 then -- too heavy for corn
			SmashService.Mow(hunter.mind.x, hunter.mind.z, if type(hunter.mind.kind) == "table" then hunter.mind.kind.body else 3)
		end
		local helpless = NerveService.Step(hunter, now.now) or now.now < (hunter.mind.pinned or 0)
		local arm = hunter.mind.kind and hunter.mind.kind.own == "Granny" and hunter.model.PrimaryPart and (hunter.model.PrimaryPart :: BasePart):FindFirstChild("Arm")
		if arm then
			(arm :: ProximityPrompt).Enabled = not helpless and Granny.asking(hunter.mind)
		end
		if hunter.mind.kind and hunter.mind.kind.sings then -- it only sings while it is after somebody, and stops to catch its breath
			local sings = not helpless and (hunter.mind.mode == "Chase" or hunter.mind.mode == "Windup")
			hunter.model:SetAttribute("Song", if sings then hunter.model:GetAttribute("Song") or workspace:GetServerTimeNow() else nil)
		end
		if hunter.mind.kind and hunter.mind.kind.crows then -- every screen draws the birds
			hunter.model:SetAttribute("Crows", not helpless and now.now < hunter.mind.upUntil)
		end
		local grown = hunter.mind.grown
		if hunter.mind.floats then -- in a bubble, and then softly down again
			local up = if now.now < hunter.mind.floats then hunter.mind.floatHigh else 0
			hunter.mind.over = (hunter.mind.over or 0) + (up - (hunter.mind.over or 0)) * 0.08
			show(now, hunter)
			if up == 0 and hunter.mind.over < 0.1 then
				hunter.mind.floats, hunter.mind.over = nil, 0
			end
		end
		if hunter.mind.kind and (hunter.mind.kind.own == "Ginger" or hunter.mind.kind.own == "Frog" or hunter.mind.kind.own == "Crab") then -- every screen draws his line, and the tongue
			local mind = hunter.mind
			local line = if (mind.mode == "Windup" or mind.mode == "Charge") and mind.to then now.map.place(Vector3.new(mind.to.x, 0, mind.to.z)).Position else nil
			hunter.model:SetAttribute("Line", line)
		end
		if grown and hunter.mind.kind and hunter.mind.kind.rolls and math.abs((hunter.model:GetAttribute("Scale") :: number) - hunter.scale * grown) > 0.02 then
			hunter.model:SetAttribute("Scale", hunter.scale * grown)
		end
		if hunter.sack then
			if NerveService.Down(hunter) or hunter.struck then
				empty(now, hunter)
			else
				empty(now, hunter, now.now - Kinds.Santa.keeps)
			end
		end
		hunter.struck = nil
		local thinkAt, servedAt = hunter.thinkAt, hunter.servedAt
		hunter.servedAt = now.now
		hunter.thinkAt = math.max(thinkAt, now.now) -- whoever cannot think right now does not stand first in the queue
		if CreatureService.Driver and i == 1 then
			CreatureService.Driver(now, hunter, helpless, STEP, if CreatureService.Snow or CreatureService.Meet then wade else CreatureService.Drag)
			Siege.settle(hunter.mind, hunter.world, STEP)
			show(now, hunter)
			continue
		end
		VisitorService.Step(now, hunter, helpless)
		if helpless then
			hunter.mind.paw = nil
			continue
		elseif driven(now, hunter) then
			continue
		end
		hunter.thinkAt, hunter.servedAt = thinkAt, servedAt
		local before = hunter.mind.mode
		local till = if hunter == first then ends - BUDGET * 0.2 elseif first then ends - BUDGET * 0.8 else ends
		if hunter.thought then
			if hunter == first or Turns.clock() < till then
				ponder(now, hunter, till, if hunter == first then LEAST else nil)
			end
		elseif now.now >= hunter.thinkAt and (hunter == first or Turns.clock() < till) then
			hunter.thinkAt = now.now + THINK
			hunter.world.sight = (now.twists.sight or 1) * now.hunt.sight * (now.haze or 1) * (if CreatureService.Trouble >= 1 then RunConfig.Trouble.Sight else 1)
			hunter.world.taken = Brain.taken(now.hunters, i, BUSY)
			hunter.world.ease = Brain.ease(#Players:GetPlayers(), #now.hunters)
			ponder(now, hunter, till, if hunter == first then LEAST else nil)
		end
		if hunter == first then
			first = nil
		end
		local mind = hunter.mind
		NerveService.Move(hunter, now, STEP, before, CreatureService.Trouble, if CreatureService.Snow or CreatureService.Meet then wade else CreatureService.Drag, CreatureService.Warm(mind.x, mind.z))
		Siege.step(mind, hunter.world, STEP)
		local circles = wards()
		if #circles > 0 and not (mind.kind and mind.kind.rolls) then -- a snowman walks right up to a fire, and regrets it
			Shy.step(mind, circles, hunter.world.floor, STEP, now.now)
		else
			mind.out = nil
		end
		if NerveService.Down(hunter) then
			letGo(now, hunter)
			VisitorService.Empty(now, hunter)
			dropArms(hunter) -- beaten, so it hands everything back
			continue
		end
		if mind.kind then
			if mind.kind.climbs then
				local over = if mind.mode == "Air" then 0 else SmashService.Top(mind.x, mind.z)
				mind.over = (mind.over or 0) + (over - (mind.over or 0)) * 0.35
			end
			if mind.kind.attack.way == "Abduct" then -- where the light of the saucer is
				hunter.model:SetAttribute("Aim", if mind.aim then now.map.place(Vector3.new(mind.aim.x, 0, mind.aim.z)).Position else nil)
			end
			if mind.kind.attack.way == "Orb" then
				local ball = if mind.mode == "Windup" then mind.orb else nil
				hunter.model:SetAttribute("Orb", if ball then now.map.place(Vector3.new(ball.x, 0, ball.z)).Position else nil)
			end
			if mind.kind.fakes and (not mind.wornAt or (mind.mode == "Leave" and now.now - mind.wornAt > 20)) then
				disguise(now, hunter)
			end
			if mind.kind.shy then
				hunter.model:SetAttribute("Still", mind.still)
			end
			for _, one in mind.strikes do
				mind.marked = true
				(one :: any).share = mind.share
				NerveService.Mark(hunter, one, now.now)
				if CreatureService.Strike then
					CreatureService.Strike(one, mind.power, hunter)
				end
			end
			table.clear(mind.strikes)
		end
		show(now, hunter)
		events(hunter)
		if mind.kind and mind.kind.own == "Rat" then
			drag(now, hunter)
		end
		if mind.kind and mind.kind.lies then
			lie(now, hunter)
		end
	end
end

function CreatureService.Start()
	VisitorService.Voice = voice :: any
	VisitorService.Hit = function(player, why, away, share)
		if CreatureService.Hit then
			CreatureService.Hit(player, why, away, share)
		end
	end
	Players.PlayerRemoving:Connect(VisitorService.Forget)
	SmashService.Noise = function(position, loud, by)
		CreatureService.Noise("Clatter", position, loud, by)
		local x, z = toMap(position)
		NerveService.Furniture(scene, by, x, z)
	end
	StorageService.Landed = function(position, player)
		atSack(position)
		local root = player and Body.exposed(player)
		if scene then -- small things fall over when something is thrown at them
			local x, z = toMap(position)
			local fromX, fromZ = x, z - 1
			if root then
				fromX, fromZ = toMap(root.Position)
			end
			SmashService.Bump(x, z, 1.5, x - fromX, z - fromZ)
		end
		if CreatureService.Landed then
			CreatureService.Landed(position, player)
		end
		if scene and NerveService.Place() == "Castle" then
			local x, z = toMap(position)
			CreatureService.Trip(x, z, 9, 2, "Catapult", player)
		end
	end
	StorageService.Dropped = function(position)
		atSack(position)
		CreatureService.Noise("Clatter", position, CLATTER)
	end
	local waiting = 0
	RunService.Heartbeat:Connect(function(dt)
		waiting = math.min(waiting + dt, STEP * 3) -- after a hitch they do not leap
		local ends = Turns.clock() + BUDGET -- one budget, also when there are several steps to catch up on
		while waiting >= STEP do
			waiting -= STEP
			local now = scene
			if now and now.open and now.map.folder.Parent then
				step(now, ends)
			end
		end
	end)
end

return CreatureService
