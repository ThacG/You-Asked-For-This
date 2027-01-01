--!strict
-- Four targets with a job of their own before they come home: the trophy and its race, the turtle that walks by itself, the treasure map
-- and the chest under its cross, and the robot dog with its key. Rules in Tales, numbers in Tricks, looks in TaleController.
-- ContractService owns the thing and the phases. It asks here first when somebody takes hold of it.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local CreatureService = require(script.Parent.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local Grid = require(script.Parent.Parent.Creatures.Grid)
local Pings = require(script.Parent.Parent.Pings)
local Pointing = require(script.Parent.Parent.Pointing)
local StateService = require(script.Parent.StateService)
local StorageService = require(script.Parent.StorageService)
local Tales = require(script.Parent.Parent.Tales)
local Toys = require(script.Parent.Parent.Toys)
local Tricks = require(ReplicatedStorage.Run.Tricks)

local TaleService = {}

-- Set by ContractService.
TaleService.Took = nil :: ((string?) -> ())? -- the catch is done. The notice everybody gets
TaleService.Deliver = nil :: (() -> ())? -- it came aboard on its own feet
TaleService.Hold = nil :: ((Player?, CFrame?) -> ())? -- into these arms, or down on this spot

type Errand = { id: number, has: boolean }
type Job = {
	trick: string, row: Tricks.Trick, map: any, model: Model, floor: Grid.Floor, spots: { Grid.Point }, random: Random, last: number,
	race: Tales.Race, flags: { Tales.Flag }, signs: { BasePart }, podium: BasePart?,
	led: Toys.Led?, turtle: Tales.Turtle, heard: number,
	cross: Grid.Point?, dig: BasePart?, holder: Player?, open: boolean, read: boolean, dug: boolean, toggled: number,
	spring: Tales.Spring, leader: Player?, body: Instance?, errand: Errand?, caught: boolean, done: boolean,
}
local job: Job?

local toMap = Floor.map

local function everybody(reason: string, about: any?)
	for _, player in Players:GetPlayers() do
		StateService.Tell(player, reason, about)
	end
end

local function there(now: Job, x: number, z: number): Vector3
	return now.map.place(Vector3.new(x, 0, z)).Position
end

local function alive(player: Player?): BasePart?
	local root, humanoid = if player then Body.root(player) else nil, if player then Body.humanoid(player) else nil
	return if player and player.Parent and humanoid and humanoid.Health > 0 then root else nil
end

-- Everybody who is on their feet out there.
local function people(): { { id: any, x: number, z: number } }
	local list = {}
	for _, player in Players:GetPlayers() do
		local root = alive(player)
		if root and not CapsuleService.Contains(root.Position) then
			local x, z = toMap(root.Position)
			table.insert(list, { id = player, x = x, z = z })
		end
	end
	return list
end

-- A place that clients put something on.
local function mark(now: Job, kind: string, x: number, z: number): BasePart
	local part = Instance.new("Part")
	part.Name, part.Size, part.Transparency = "Tale", Vector3.new(1, 1, 1), 1
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
	part.CFrame = CFrame.new(there(now, x, z))
	part:SetAttribute("Kind", kind)
	part.Parent = now.map.folder
	return part
end

local function prompt(now: Job, words: string, hold: number, on: boolean)
	local body = now.model.PrimaryPart
	local item = if body then body:FindFirstChild("Catch") :: ProximityPrompt? else nil
	if item and (item.ActionText ~= words or item.HoldDuration ~= hold or item.Enabled ~= on) then
		item.ActionText, item.HoldDuration, item.Enabled = words, hold, on
	end
end

-- It stands or walks at this spot.
local function put(now: Job, x: number, z: number, dx: number, dz: number, mode: string)
	local long = math.sqrt(dx * dx + dz * dz)
	local way = if long > 0.02 then CapsuleService.Threshold:VectorToWorldSpace(Vector3.new(-dx / long, 0, dz / long)) else now.model:GetPivot().LookVector * Vector3.new(1, 0, 1)
	now.model:PivotTo(CFrame.lookAlong(now.map.place(Vector3.new(x, 1.5, z)).Position, if way.Magnitude > 0.1 then way.Unit else Vector3.zAxis))
	if now.model:GetAttribute("Mode") ~= mode then
		now.model:SetAttribute("Mode", mode)
	end
	local look = CreatureService.Look()
	if look then
		look.mind.x, look.mind.z = x, z
	end
end

local function took(now: Job, reason: string?)
	if not now.caught then
		now.caught = true
		if TaleService.Took then
			TaleService.Took(reason)
		end
	end
end

local function clear(player: Player)
	player:SetAttribute("MapOpen", nil)
	player:SetAttribute("Cross", nil)
	player:SetAttribute("Winner", nil)
	if player:GetAttribute("CanPoint") == "RobotDog" then
		player:SetAttribute("CanPoint", nil)
	end
end

function TaleService.Unload()
	local now = job
	job = nil
	if now and now.holder then
		now.holder:SetAttribute("Light", nil)
	end
	for _, player in Players:GetPlayers() do
		clear(player)
	end
end

-- The red pen: this thing is something else from now on, so its podium, its flags and its cross go too.
function TaleService.Clear()
	local folder = if job then job.map.folder else nil
	TaleService.Unload()
	for _, part in if folder then folder:GetChildren() else {} do
		if part.Name == "Tale" then
			part:Destroy()
		end
	end
	if folder then
		folder:SetAttribute("Plan", nil)
	end
end

-- task: what the contract wants. The race and the cross are only for a contract that says to catch it.
function TaleService.Load(map: any, target: string, model: Model, seed: number, floor: Grid.Floor, task: string?)
	TaleService.Unload()
	local row = Tricks.List[target]
	if not row or not (row.trick == "Podium" or row.trick == "Slow" or row.trick == "Cross" or row.trick == "Key") then
		return
	elseif (row.trick == "Podium" or row.trick == "Cross") and (task or "Catch") ~= "Catch" then
		return
	end
	local random = Random.new(seed + 707)
	local spots = {}
	for _, list in { map.plan.loot or {}, map.plan.spots or {} } do
		for _, spot in list do
			table.insert(spots, { x = spot.x, z = spot.z })
		end
	end
	local now: Job = {
		trick = row.trick, row = row, map = map, model = model, floor = floor, spots = spots, random = random, last = workspace:GetServerTimeNow(),
		race = Tales.race(), flags = {}, signs = {}, podium = nil, led = nil, turtle = Tales.turtle(), heard = 0,
		cross = nil, dig = nil, holder = nil, open = false, read = false, dug = false, toggled = 0,
		spring = Tales.spring(), leader = nil, body = nil, errand = nil, caught = false, done = false,
	}
	local x, z = toMap(model:GetPivot().Position)
	local from = { x = x, z = z }
	if row.trick == "Podium" then
		now.flags = Tales.flags(floor, from, spots, random)
		if #now.flags == 0 then -- nowhere to run: it is an ordinary trophy
			return
		end
		now.podium = mark(now, "Podium", x, z)
		for i, flag in now.flags do
			local sign = mark(now, "Flag", flag.x, flag.z)
			sign:SetAttribute("Number", i)
			now.signs[i] = sign
		end
		CreatureService.Confine()
	elseif row.trick == "Cross" then
		now.cross = Tales.cross(floor, from, spots, random)
		if not now.cross then
			return
		end
		local level = Grid.Storey(now.cross.z)
		local plan = {}
		for _, room in map.plan.rooms or {} do -- the plan that the map shows
			local box = room.box
			if box and Grid.Storey(box.z) == level then
				table.insert(plan, `{math.floor(box.x)},{math.floor(box.z - level * 400)},{math.floor(box.w)},{math.floor(box.d)}`)
			end
		end
		map.folder:SetAttribute("Plan", table.concat(plan, ";"))
		CreatureService.Confine()
		model:SetAttribute("Mode", "Tired")
	end
	job = now
end

-- The trophy ---------------------------------------------------------------------------------------------------------------------------
local function race(now: Job, clock: number, dt: number)
	if now.caught then
		return
	end
	prompt(now, "Ring the bell", 0.35, now.race.at == 0)
	local event, who = Tales.run(now.race, now.flags, people(), dt)
	for i, sign in now.signs do
		local state = if now.race.at == i then "Lit" elseif i < now.race.at then "Done" else "Wait"
		if sign:GetAttribute("State") ~= state then
			sign:SetAttribute("Until", if state == "Lit" then clock + now.race.left else nil)
			sign:SetAttribute("State", state)
		end
	end
	if event == "Flag" then
		for _, player in Players:GetPlayers() do
			StateService.Tell(player, "FlagDone", tostring(now.race.at))
		end
	elseif event == "Late" then
		everybody("RaceLate")
		CreatureService.Noise("Clatter", now.model:GetPivot().Position, now.row.loud)
	elseif event == "Won" then
		for _, sign in now.signs do
			sign:Destroy()
		end
		table.clear(now.signs)
		who:SetAttribute("Winner", clock + now.row.shines)
		took(now, "TrophyWon")
		if TaleService.Hold then
			TaleService.Hold(nil, now.model:GetPivot())
		end
	end
end

-- The turtle ---------------------------------------------------------------------------------------------------------------------------
local function scared(now: Job, x: number, z: number): boolean
	local loud, id = CreatureService.Heard(x, z, now.row.scared, now.row.loud, now.heard)
	now.heard = id
	if loud then
		return true
	end
	for _, hunter in CreatureService.Hunters() do
		if (hunter.x - x) ^ 2 + (hunter.z - z) ^ 2 < now.row.scared ^ 2 then
			return true
		end
	end
	return false
end

-- Something else moved it, such as a slide of sand, so it goes on from there.
local function resume(now: Job): Toys.Led
	local x, z = toMap(now.model:GetPivot().Position)
	local led = now.led or Toys.led(x, z)
	if (x - led.x) ^ 2 + (z - led.z) ^ 2 > 16 then
		led = Toys.led(x, z)
	end
	now.led = led
	return led
end

local function aboard(now: Job): boolean
	if CapsuleService.Contains(now.model:GetPivot().Position) then
		now.done = true
		if TaleService.Deliver then
			TaleService.Deliver()
		end
		return true
	end
	return false
end

local function plod(now: Job, clock: number, dt: number)
	if not now.caught then
		prompt(now, "Show it the way", 0.35, true)
		return
	end
	prompt(now, "Lift it", 0.35, true)
	local led = resume(now)
	if now.turtle.fast <= 0 then
		for _, food in StorageService.Lures() do
			local x, z = toMap(food.position)
			if (x - led.x) ^ 2 + (z - led.z) ^ 2 < now.row.eats ^ 2 then
				StorageService.Eat(food.id)
				now.turtle.fast = now.row.fast
				CreatureService.Say("Salad")
				everybody("TurtleSalad")
				break
			end
		end
	end
	local pace, event = Tales.plod(now.turtle, scared(now, led.x, led.z), dt)
	if event == "Hide" then
		CreatureService.Say("Gasp")
		for _, one in people() do
			if (one.x - led.x) ^ 2 + (one.z - led.z) ^ 2 < 60 ^ 2 then
				StateService.Tell(one.id, "TurtleHides")
			end
		end
	elseif event == "Peek" then
		CreatureService.Say("Peep")
	end
	local x, z = led.x, led.z
	if pace > 0 then
		Toys.home(led, now.floor, { x = 0, z = -6 }, pace, clock, dt)
	end
	put(now, led.x, led.z, led.x - x, led.z - z, if now.turtle.hides > 0 then "Hide" else "Trot")
	aboard(now)
end

-- The map ------------------------------------------------------------------------------------------------------------------------------
local function unhold(now: Job)
	local holder = now.holder
	if holder then
		holder:SetAttribute("MapOpen", nil)
		holder:SetAttribute("Cross", nil)
		holder:SetAttribute("Light", nil)
	end
	now.holder, now.open = nil, false
end

-- The chest comes up where the cross is, whoever dug.
local function dig(now: Job, player: Player)
	local cross, root = now.cross, alive(player)
	if job ~= now or now.dug or now.caught or not now.read or not cross or not root or not now.dig or not Body.near(player, now.dig.Position, now.row.near + 3) then
		return
	end
	now.dug = true
	local at = now.dig.CFrame
	unhold(now)
	now.dig:Destroy()
	now.dig = nil
	mark(now, "Mound", cross.x, cross.z)
	now.model:SetAttribute("Stage", "Chest") -- clients draw a chest from now on
	local body = now.model.PrimaryPart
	local item = if body then body:FindFirstChild("Catch") :: ProximityPrompt? else nil
	if item then
		item.ObjectText = "Treasure chest"
	end
	took(now, "ChestUp")
	if TaleService.Hold then
		TaleService.Hold(nil, at)
	end
	CreatureService.Noise("Clatter", at.Position, 50)
end

local function spade(now: Job)
	local cross = now.cross :: Grid.Point
	local part = now.dig
	if not part then
		part = mark(now, "Cross", cross.x, cross.z)
		now.dig = part
		local item = Instance.new("ProximityPrompt")
		item.Name, item.ActionText, item.ObjectText = "Dig", "Dig", "The ground"
		item.MaxActivationDistance, item.HoldDuration, item.RequiresLineOfSight = now.row.near, now.row.digs, false
		item.Parent = part
		item.Triggered:Connect(function(player: Player)
			dig(now, player)
		end)
	end
	(part :: BasePart).CFrame = CFrame.new(there(now, cross.x, cross.z))
end

local function chart(now: Job, clock: number, carrier: Player?)
	if now.caught then
		return
	end
	prompt(now, "Pick up", 0.35, carrier == nil)
	if carrier ~= now.holder then
		unhold(now)
		now.holder = carrier
		if carrier then
			StateService.Tell(carrier, "MapHeld")
		end
	end
	local holder = now.holder
	local root = alive(holder)
	if not holder or not root then
		return
	end
	holder:SetAttribute("Light", if now.open then nil else true) -- folded, it is only paper
	holder:SetAttribute("Heft", nil)
	holder:SetAttribute("MapOpen", if now.open then true else nil)
	local others = 0
	for _, one in people() do
		others += if one.id ~= holder then 1 else 0
	end
	local speed = (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
	local cross = now.cross :: Grid.Point
	holder:SetAttribute("Cross", if Tales.reads(now.open, speed, others) then there(now, cross.x, cross.z) else nil)
end

-- Opens or folds the map. False when it is not theirs to fold.
function TaleService.Toggle(player: Player): boolean
	local now = job
	if not now or now.trick ~= "Cross" or now.caught or now.holder ~= player or not alive(player) then
		return false
	end
	local clock = workspace:GetServerTimeNow()
	if clock < now.toggled then
		return true
	end
	now.toggled, now.open = clock + 0.4, not now.open
	if now.open then
		local first = not now.read
		now.read = true
		spade(now)
		if first then
			local others = #people() > 1
			StateService.Tell(player, if others then "MapHelp" else "MapAlone")
			for _, other in Players:GetPlayers() do
				if other ~= player then
					StateService.Tell(other, "MapLead", player.DisplayName)
				end
			end
		end
	else
		now.cross = Tales.drift(now.floor, now.cross :: Grid.Point, now.random)
		spade(now)
	end
	return true
end

-- The robot dog ------------------------------------------------------------------------------------------------------------------------
local function follow(now: Job, player: Player?)
	if now.leader and now.leader ~= player and now.leader:GetAttribute("CanPoint") == "RobotDog" then
		now.leader:SetAttribute("CanPoint", nil)
	end
	now.leader, now.body = player, if player then player.Character else nil
	if player and now.spring.left > 0 and player:GetAttribute("CanPoint") == nil then
		player:SetAttribute("CanPoint", "RobotDog")
	end
end

local function wind(now: Job, player: Player): boolean
	local look = CreatureService.Look()
	if not now.caught and (not look or look.mode ~= "Tired") then
		StateService.Tell(player, "DogRuns")
		return false
	end
	took(now)
	CreatureService.Confine()
	Tales.wind(now.spring)
	follow(now, player)
	CreatureService.Say("Wind")
	everybody("DogWound")
	now.model:SetAttribute("Wound", workspace:GetServerTimeNow() + now.row.winds)
	return true
end

-- Sends the dog for what its leader looks at.
function TaleService.Point(player: Player): boolean
	local now = job
	local root = alive(player)
	if not now or now.trick ~= "Key" or not now.caught or now.done or now.leader ~= player or not root or CapsuleService.Contains(root.Position) then
		return false
	elseif now.errand or not Tales.fetches(now.spring) then
		StateService.Tell(player, if now.spring.left > 0 then "DogBusy" else "DogStopped")
		return true
	end
	local lookX, lookZ = CreatureService.Facing(player)
	local x, z = toMap(root.Position)
	local things = {}
	for _, one in StorageService.Lying() do
		if not one.heavy and not CapsuleService.Contains(one.position) and not StorageService.Weight(one.id) then
			local tx, tz = toMap(one.position)
			table.insert(things, { id = one.id, x = tx, z = tz })
		end
	end
	local id = Pointing.pick({ x = x, z = z }, lookX, lookZ, things)
	if not id then
		StateService.Tell(player, "PointedNowhere")
		return true
	end
	now.errand = { id = id, has = false }
	Pings.thing(player, id, StorageService.Lying(), workspace:GetServerTimeNow())
	CreatureService.Say("Fetch")
	return true
end

-- The thing it was sent for, as long as it lies there and nobody was quicker.
local function wanted(errand: Errand): Vector3?
	for _, one in StorageService.Lying() do
		if one.id == errand.id then
			return one.position
		end
	end
	return nil
end

local function dog(now: Job, clock: number, dt: number)
	if not now.caught then
		prompt(now, "Wind up", now.row.turns, true)
		return
	end
	prompt(now, "Wind up", now.row.turns, now.spring.left < now.row.winds - 10)
	local led = resume(now)
	local event = Tales.unwind(now.spring, dt)
	if event == "Low" then
		CreatureService.Say("Low")
		everybody("DogLow")
	elseif event == "Stop" then
		now.errand = nil
		follow(now, now.leader)
		if now.leader and now.leader:GetAttribute("CanPoint") == "RobotDog" then
			now.leader:SetAttribute("CanPoint", nil)
		end
		everybody("DogStopped")
	end
	if now.spring.left <= 0 then
		put(now, led.x, led.z, 0, 0, "Tired")
		return
	end
	local root = alive(now.leader)
	if not root or (now.leader :: Player).Character ~= now.body then -- gone or down: whoever is nearest now
		local near, best = math.huge, nil
		for _, one in people() do
			local far = (one.x - led.x) ^ 2 + (one.z - led.z) ^ 2
			if far < near then
				near, best = far, one.id
			end
		end
		follow(now, best)
		root = alive(best)
	elseif (now.leader :: Player):GetAttribute("CanPoint") == nil then
		(now.leader :: Player):SetAttribute("CanPoint", "RobotDog")
	end
	local x, z = led.x, led.z
	local errand = now.errand
	if errand then
		local at = wanted(errand)
		if not at or not root then
			now.errand, now.spring.rest = nil, now.row.every / 2
		elseif not errand.has then
			local tx, tz = toMap(at)
			Toys.follow(led, now.floor, { x = tx, z = tz }, now.row.pace, clock, dt, 2.5)
			if (tx - led.x) ^ 2 + (tz - led.z) ^ 2 < 4 ^ 2 then
				errand.has = true
			elseif led.x == x and led.z == z and #led.way == 0 then -- it cannot get there
				now.errand = nil
				CreatureService.Say("Pant")
			end
		end
	end
	errand = now.errand
	if root and (not errand or errand.has) then
		local tx, tz = toMap(root.Position)
		if errand then
			local goal = if tz < 0 then { x = 0, z = 3 } else { x = tx, z = tz } -- it puts it down before the door, where all may have it
			Toys.follow(led, now.floor, goal, now.row.pace, clock, dt, 3)
			StorageService.Float(errand.id, there(now, led.x, led.z) + Vector3.yAxis * 2.4)
			if (goal.x - led.x) ^ 2 + (goal.z - led.z) ^ 2 < 5 ^ 2 then
				StorageService.Float(errand.id, there(now, led.x, led.z))
				now.errand, now.spring.rest = nil, now.row.every
				CreatureService.Say("Carried")
			end
		else
			Toys.home(led, now.floor, { x = tx, z = tz }, now.row.pace, clock, dt)
		end
	end
	local dx, dz = led.x - x, led.z - z
	if now.spring.barked <= 0 then
		for _, hunter in CreatureService.Hunters() do
			if (hunter.x - led.x) ^ 2 + (hunter.z - led.z) ^ 2 < now.row.barks ^ 2 then
				now.spring.barked = now.row.bark
				CreatureService.Say("Warn")
				if dx * dx + dz * dz < 0.001 then -- it looks where it comes from
					dx, dz = hunter.x - led.x, hunter.z - led.z
				end
				break
			end
		end
	end
	put(now, led.x, led.z, dx, dz, if led.x ~= x or led.z ~= z then "Trot" else "Idle")
	aboard(now)
end

-- Somebody takes hold of it. Nil: nothing special about it now, so it is caught or lifted like anything else.
function TaleService.Catch(player: Player): boolean?
	local now = job
	if not now or now.done then
		return nil
	elseif now.trick == "Podium" then
		if now.caught then
			return nil
		elseif not Tales.ring(now.race, now.flags) then
			StateService.Tell(player, "RaceRest")
			return false
		end
		everybody("RaceStarted")
		CreatureService.Noise("Clatter", now.model:GetPivot().Position, now.row.loud)
		return true
	elseif now.trick == "Slow" then
		if now.caught then
			StateService.Tell(player, "TurtleHeavy")
			return false
		end
		took(now, "TurtleGoes")
		CreatureService.Confine()
		return true
	elseif now.trick == "Cross" then
		if now.caught then
			return nil
		elseif TaleService.Hold then
			TaleService.Hold(player, nil)
		end
		return true
	end
	return wind(now, player)
end

-- Is there something to bring home yet? Somebody who stands in the capsule with only the map has nothing.
function TaleService.Ready(): boolean
	local now = job
	return now == nil or now.trick ~= "Cross" or now.caught
end

function TaleService.Step(clock: number, carrier: Player?, loose: boolean) -- loose: the contract lets somebody take it now
	local now = job
	if not now then
		return
	end
	local dt = math.clamp(clock - now.last, 0, 0.3)
	now.last = clock
	if now.done or not loose or not now.model.Parent then
		return
	elseif now.trick == "Podium" then
		race(now, clock, dt)
	elseif now.trick == "Slow" then
		plod(now, clock, dt)
	elseif now.trick == "Cross" then
		chart(now, clock, carrier)
	else
		dog(now, clock, dt)
	end
end

function TaleService.Look(): any -- for tests
	return job
end

return TaleService
