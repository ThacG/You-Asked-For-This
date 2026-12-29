--!strict
-- Puts creatures into a contract map. The brains live in Creatures and only see what this file tells them.
-- The server moves invisible bodies. Every client draws the animals on top of them, see CreatureController.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Body = require(script.Parent.Parent.Body)
local Brain = require(script.Parent.Parent.Creatures.Brain)
local CapsuleService = require(script.Parent.CapsuleService)
local Chicken = require(script.Parent.Parent.Creatures.Chicken)
local Dinosaur = require(script.Parent.Parent.Creatures.Dinosaur)
local Grid = require(script.Parent.Parent.Creatures.Grid)
local Layout = require(script.Parent.Parent.Shop.Layout)
local RunText = require(game:GetService("ReplicatedStorage").Run.RunText)
local Stimuli = require(script.Parent.Parent.Creatures.Stimuli)
local StorageService = require(script.Parent.StorageService)

local CreatureService = {}

local STEP, THINK = 1 / 20, 0.2
local HEIGHT = 1.5 -- from the floor to the middle of the body
local CLATTER = 70 -- how far a dropped item is heard
type Animal = { name: string, brain: any, mind: Brain.Mind, world: Brain.World, model: Model, bubble: any, thinkAt: number }
type Twists = { slick: boolean?, dark: boolean?, loud: boolean? }
type Scene = { map: any, now: number, noises: Stimuli.List, chicken: Animal, dinosaur: Animal, open: boolean, caught: boolean, held: boolean, cryAt: number, twists: Twists }
local scene: Scene?
local last: { [Player]: { x: number, z: number, at: number, speed: number } } = {}

CreatureService.Hit = nil :: ((Player, string, Vector3) -> ())? -- set by ContractService: who, "Bite" or "Charge", and which way it pushes

local function toMap(position: Vector3): (number, number)
	local at = CapsuleService.Threshold:PointToObjectSpace(position)
	return -at.X, at.Z
end

local function toWorld(x: number, z: number): Vector3 -- a direction
	return CapsuleService.Threshold:VectorToWorldSpace(Vector3.new(-x, 0, z))
end

local function show(now: Scene, animal: Animal)
	local mind = animal.mind
	local at = now.map.place(Vector3.new(mind.x, HEIGHT, mind.z))
	local root = animal.model.PrimaryPart :: BasePart
	root.CFrame = CFrame.lookAlong(at.Position, toWorld(math.sin(mind.yaw), math.cos(mind.yaw)))
end

local function makeBody(name: string, tall: number): (Model, any)
	local model = Instance.new("Model")
	model.Name = name
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- its sound and bubble have to reach everyone
	model:SetAttribute("Creature", name)
	local body = Instance.new("Part")
	body.Name, body.Size, body.Transparency = "Body", Vector3.new(3, HEIGHT * 2, 3), 1
	body.Anchored, body.CanCollide, body.CanTouch, body.CanQuery, body.Massless, body.CastShadow = true, false, false, false, true, false
	body.Parent, model.PrimaryPart = model, body
	local bubble = Instance.new("BillboardGui")
	bubble.Name, bubble.Size, bubble.StudsOffset, bubble.AlwaysOnTop, bubble.Enabled = "Bubble", UDim2.fromScale(9, 1.7), Vector3.new(0, tall, 0), true, false
	bubble.MaxDistance = 160
	local words = Instance.new("TextLabel")
	words.Name, words.Size, words.TextScaled = "Words", UDim2.fromScale(1, 1), true
	words.BackgroundColor3, words.TextColor3 = Color3.fromHex("FFF4D3"), Color3.fromHex("202440")
	words.FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold)
	local corner = Instance.new("UICorner")
	corner.CornerRadius, corner.Parent = UDim.new(0.3, 0), words
	words.Parent, bubble.Parent = bubble, body
	return model, bubble
end

-- One sound, seen and heard: clients play it from the attribute, the bubble shows it to everyone who cannot hear it.
local function voice(animal: Animal, kind: string)
	animal.model:SetAttribute("Say", `{kind}#{math.random(1, 1e6)}`)
	local lines = (RunText :: any)[animal.name][kind]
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

function CreatureService.Unload()
	scene = nil
	table.clear(last)
end

local function hatch(name: string, brain: any, mind: Brain.Mind, world: Brain.World, tall: number, map: any): Animal
	local model, bubble = makeBody(name, tall)
	model:SetAttribute("Nature", mind.nature)
	model:SetAttribute("Mode", mind.mode)
	local animal: Animal = { name = name, brain = brain, mind = mind, world = world, model = model, bubble = bubble, thinkAt = 0 }
	show({ map = map } :: any, animal)
	return animal
end

-- Builds both animals and returns the model of the one that has to be caught.
-- Workspace attributes for testing: DevNature for the chicken, DevDinosaur for the dinosaur's nature or "Off".
function CreatureService.Load(map: any, seed: number, depth: number, twists: Twists?): Model
	CreatureService.Unload()
	local plan, noises, crew = map.plan, Stimuli.new(), #Players:GetPlayers()
	local spots, rooms = {}, {}
	for _, list in { plan.loot, plan.food, plan.hides } do
		for _, spot in list do
			table.insert(spots, spot)
		end
	end
	local wide = Dinosaur.floor(Layout, plan)
	for _, room in plan.rooms do
		local id = room.wide and Grid.nearest(wide, room.box.x, room.box.z)
		if id then
			table.insert(rooms, Grid.at(wide, id))
		end
	end
	local function world(floor: Grid.Floor): Brain.World
		return { floor = floor, now = 0, people = {}, noises = noises, crew = crew, depth = depth, food = plan.food, hides = plan.hides, spots = spots, rooms = rooms, lures = {} }
	end
	local chicken = Chicken.new(plan.chicken.x, plan.chicken.z, seed, workspace:GetAttribute("DevNature") :: any)
	local wanted = workspace:GetAttribute("DevDinosaur") :: any
	local dinosaur = Dinosaur.new(plan.hunter.x, plan.hunter.z, seed, if Dinosaur.Natures[wanted] then wanted else nil)
	if twists and twists.slick then -- nobody has grip, so they start, stop and turn badly too
		chicken.push, chicken.twist = 45, 6
		dinosaur.push, dinosaur.twist, dinosaur.slick = 24, 2.8, true
	end
	local new: Scene = {
		map = map, now = 0, noises = noises, open = false, caught = false, held = false, cryAt = 8, twists = twists or {},
		chicken = hatch("Chicken", Chicken, chicken, world(Grid.new(Layout, plan, Chicken.Body)), 4.4, map),
		dinosaur = hatch("Dinosaur", Dinosaur, dinosaur, world(wide), 13, map),
	}
	new.dinosaur.thinkAt = THINK / 2 -- they take turns thinking
	if wanted ~= "Off" then
		new.dinosaur.model.Parent = map.folder
	end
	scene = new
	return new.chicken.model
end

function CreatureService.Open()
	if scene then
		scene.open = true
	end
end

-- From now on somebody carries it, and it lets everyone know.
function CreatureService.Caught()
	if scene then
		local animal = scene.chicken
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
		scene.chicken.model:SetAttribute("Mode", if held then "Carried" else "Tired")
	end
end

-- A noise somewhere in the shop. Every creature in earshot hears it.
function CreatureService.Noise(kind: string, position: Vector3, loud: number)
	if scene then
		local x, z = toMap(position)
		Stimuli.add(scene.noises, scene.now, kind, x, z, loud)
	end
end

function CreatureService.Look(name: string?): any -- for tests
	local animal: any = scene and (if name == "Dinosaur" then scene.dinosaur else scene.chicken)
	local mind = animal and animal.mind
	return mind and { mode = mind.mode, nature = mind.nature, x = mind.x, z = mind.z, stamina = mind.stamina, speed = mind.speed, mind = mind, now = scene.now }
end

-- Where everyone is and how fast they really move. Nobody inside the capsule exists for a creature.
local function people(clock: number, dark: boolean?): { Brain.Person }
	local list = {}
	for _, player in Players:GetPlayers() do
		local root = Body.root(player)
		if root and not CapsuleService.Contains(root.Position) then
			local x, z = toMap(root.Position)
			local look = CapsuleService.Threshold:VectorToObjectSpace(root.CFrame.LookVector)
			local before = last[player]
			local speed = 0
			if before and clock > before.at then
				local pace = math.sqrt((x - before.x) ^ 2 + (z - before.z) ^ 2) / (clock - before.at)
				speed = (before.speed + math.min(pace, 30)) / 2 -- one lag spike is not a sprint
			end
			last[player] = { x = x, z = z, at = clock, speed = speed }
			table.insert(list, { id = player.UserId, x = x, z = z, speed = speed, crouched = player:GetAttribute("Gait") == "Sneak", unlit = dark and player:GetAttribute("TorchOff") == true, lookX = -look.X, lookZ = look.Z })
		else
			last[player] = nil
		end
	end
	return list
end

local function events(animal: Animal)
	local mind = animal.mind
	for _, event in mind.events :: { any } do
		if event[1] == "Ate" then
			StorageService.Eat(event[2])
		elseif event[1] == "Hit" then
			local player = Players:GetPlayerByUserId(event[2])
			local root = player and Body.root(player)
			if player and root and CreatureService.Hit then
				local x, z = toMap(root.Position)
				local away = Vector3.new(x - mind.x, 0, z - mind.z)
				local side = if away.Magnitude > 0.5 then away.Unit else Vector3.new(math.sin(mind.yaw), 0, math.cos(mind.yaw))
				CreatureService.Hit(player, event[3], toWorld(side.X, side.Z))
			end
		else
			voice(animal, event[1])
		end
	end
	table.clear(mind.events)
end

local function lures(meat: boolean): { any }
	local list = {}
	for _, lure in StorageService.Lures() do
		if not meat or lure.meat then
			local x, z = toMap(lure.position)
			table.insert(list, { id = lure.id, x = x, z = z })
		end
	end
	return list
end

local function think(now: Scene, animal: Animal)
	local world, mind = animal.world, animal.mind
	world.crew = math.max(1, #Players:GetPlayers())
	world.lures = lures(animal == now.dinosaur)
	animal.brain.think(mind, world)
	animal.model:SetAttribute("Mode", if mind.mode == "Eat" and not Brain.arrived(mind) then "Wander" else mind.mode)
end

local function step(now: Scene)
	now.now += STEP
	local chicken, dinosaur = now.chicken, now.dinosaur
	chicken.world.now, dinosaur.world.now = now.now, now.now
	local hunts = dinosaur.model.Parent ~= nil

	if now.now >= chicken.thinkAt then
		chicken.thinkAt = now.now + THINK
		local crowd = people(now.now, now.twists.dark)
		dinosaur.world.people, dinosaur.world.alarm = crowd, now.caught
		Brain.footsteps(dinosaur.world)
		chicken.world.people = table.clone(crowd)
		if hunts then -- the chicken wants nothing to do with it either
			table.insert(chicken.world.people, { id = "Dinosaur", x = dinosaur.mind.x, z = dinosaur.mind.z, speed = dinosaur.mind.speed, crouched = false })
		end
		if now.caught then
			local mind = chicken.mind
			mind.x, mind.z = toMap((chicken.model.PrimaryPart :: BasePart).Position)
			if now.held and now.now >= now.cryAt then
				now.cryAt = now.now + mind.random:NextNumber(4, 7) * (if now.twists.loud then 0.6 else 1)
				if mind.z > 0 then -- quiet once it is aboard
					Stimuli.add(now.noises, now.now, "Squawk", mind.x, mind.z, 100, mind)
				end
				voice(chicken, "Carried")
			end
		else
			think(now, chicken)
			if now.twists.loud and now.now >= now.cryAt then -- this one cannot shut up
				now.cryAt = now.now + chicken.mind.random:NextNumber(7, 11)
				Stimuli.add(now.noises, now.now, "Squawk", chicken.mind.x, chicken.mind.z, 120, chicken.mind)
				voice(chicken, "Tattle")
			end
		end
	end
	if not now.caught then
		Chicken.move(chicken.mind, chicken.world, STEP)
		show(now, chicken)
		events(chicken)
	end

	if hunts then
		if now.now >= dinosaur.thinkAt then
			dinosaur.thinkAt = now.now + THINK
			think(now, dinosaur)
		end
		-- Between two thoughts it still has to know where everyone really is, or a charge would miss.
		for _, person in dinosaur.world.people do
			local player = Players:GetPlayerByUserId(person.id)
			local root = player and Body.root(player)
			if root then
				person.x, person.z = toMap(root.Position)
			end
		end
		Dinosaur.move(dinosaur.mind, dinosaur.world, STEP)
		show(now, dinosaur)
		events(dinosaur)
	end
end

function CreatureService.Start()
	StorageService.Dropped = function(position)
		CreatureService.Noise("Clatter", position, CLATTER)
	end
	local waiting = 0
	RunService.Heartbeat:Connect(function(dt)
		waiting = math.min(waiting + dt, STEP * 3) -- after a hitch they do not leap
		while waiting >= STEP do
			waiting -= STEP
			local now = scene
			if now and now.open and now.chicken.model.Parent then
				step(now)
			end
		end
	end)
end

return CreatureService
