--!strict
-- Monsters that want something from the crew instead of hunting it: the baby, the elephant, the troll, the giant crab, the bat, the
-- nutcracker and the new colleague. Their brains decide what happens, and this does it to people, loot and walls.
-- CreatureService calls everything in here and hands over its own scene, so nothing stays behind when a contract ends.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Parent.Body)
local Brain = require(script.Parent.Parent.Creatures.Brain)
local CapsuleService = require(script.Parent.CapsuleService)
local Drummer = require(script.Parent.Parent.Creatures.Drummer)
local Floor = require(script.Parent.Parent.Floor)
local Grid = require(script.Parent.Parent.Creatures.Grid)
local Kinds = require(script.Parent.Parent.Creatures.Kinds)
local Noob = require(script.Parent.Parent.Creatures.Noob)
local Pings = require(script.Parent.Parent.Pings)
local Pointing = require(script.Parent.Parent.Pointing)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local SmashService = require(script.Parent.SmashService)
local StateService = require(script.Parent.StateService)
local StorageService = require(script.Parent.StorageService)
local Trades = require(ReplicatedStorage.Run.Trades)
local Troll = require(script.Parent.Parent.Creatures.Troll)
local Trunk = require(script.Parent.Parent.Creatures.Trunk)

local VisitorService = {}

type Animal = { [string]: any }
type Scene = { [string]: any }

VisitorService.Crack = nil :: ((number, number) -> boolean)? -- set by LockService: a strong jaw at the lock of the target
VisitorService.Hit = nil :: ((Player, string, Vector3, number?) -> ())? -- set by CreatureService

local pointers: { [Player]: { friend: string, at: number } } = {} -- who has somebody to point things out to

local function takable(item: any): boolean
	return Trades.refuses(item.kind) ~= "TradeNo" and not StorageService.Weight(item.id)
end

local function there(now: Scene, x: number, z: number): Vector3
	local at = now.map.place(Vector3.new(x, 0, z)).Position
	return Vector3.new(at.X, Floor.at(at + Vector3.yAxis * 3), at.Z)
end

local function alive(player: Player?): (BasePart?, Humanoid?)
	local root, humanoid = if player then Body.root(player) else nil, if player then Body.humanoid(player) else nil
	return if humanoid and humanoid.Health > 0 then root else nil, humanoid
end

local function everybody(reason: string)
	for _, player in Players:GetPlayers() do
		StateService.Tell(player, reason)
	end
end

-- A prompt on a monster. The server checks again that they are out there, awake and close enough.
local function offer(now: Scene, animal: Animal, name: string, action: string, object: string, hold: number, reach: number, act: (Player) -> ())
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name, prompt.ActionText, prompt.ObjectText = name, action, object
	prompt.MaxActivationDistance, prompt.HoldDuration, prompt.RequiresLineOfSight = reach, hold, false
	prompt.Enabled = false -- see Step
	prompt.Parent = animal.model.PrimaryPart
	prompt.Triggered:Connect(function(player: Player)
		local root = alive(player)
		if now.open and prompt.Enabled and animal.model.Parent and root and not CapsuleService.Contains(root.Position) and Body.near(player, animal.model.PrimaryPart.Position, reach + 3) then
			act(player)
		end
	end)
	animal.offer = prompt
end

local function friend(animal: Animal, id: number)
	local player = Players:GetPlayerByUserId(id)
	for other, one in pointers do
		if one.friend == animal.name then
			pointers[other] = nil
			other:SetAttribute("CanPoint", nil)
		end
	end
	if player and animal.name == "Noob" then
		pointers[player] = { friend = animal.name, at = 0 }
		player:SetAttribute("CanPoint", animal.name)
	end
	if player then
		StateService.Tell(player, if animal.name == "Noob" then "NoobFriend" else "ElephantFriend")
	end
end

-- Puts one of them where it belongs and gives it its prompt. first: the first of its kind, which gets the best spot.
function VisitorService.Bring(now: Scene, animal: Animal, first: boolean)
	local mind, world = animal.mind, animal.world
	local own = mind.kind and mind.kind.own
	if own == "Baby" and first then -- the middle of the biggest room
		local most = 0
		for _, room in now.map.plan.rooms do
			local box = room.box
			local id = room.wide and Grid.nearest(world.floor, box.x, box.z)
			local at = if id then Grid.at(world.floor, id) else nil
			if at and Brain.away(at, { x = 0, z = 0 }) > Kinds.Baby.door + 20 and box.w * box.d > most and Grid.Storey(at.z) == 0 then
				most, mind.x, mind.z = box.w * box.d, at.x, at.z
			end
		end
	elseif own == "Troll" and first then
		local at = Troll.post(world.floor, world.rooms, { x = mind.x, z = mind.z })
		mind.x, mind.z = at.x, at.z
	elseif own == "Trunk" then
		world.breach = function(x: number, z: number): boolean
			if world.smash and world.smash(mind, x, z) and Grid.open(world.floor, x, z) then
				return true
			end
			SmashService.Breach(x, z, mind.kind.body * 2 + 3, 3)
			return Grid.open(world.floor, x, z)
		end
	end
	if own == "Trunk" then
		offer(now, animal, "Load", "Load it up", "Elephant", 0.8, 11, function(player)
			local item = StorageService.Held(player)
			if not item or not takable(item) or not (RunConfig.Loot[item.kind] and RunConfig.Loot[item.kind].heavy) then
				StateService.Tell(player, "ElephantHeavy")
			elseif Trunk.load(mind, player.UserId, now.now) then
				animal.cargo = StorageService.Steal(player)
				if animal.cargo then
					StorageService.Return(animal.cargo, there(now, mind.x, mind.z) + Vector3.yAxis * 6)
				end
				StateService.Tell(player, "ElephantLoaded")
			else
				StateService.Tell(player, "ElephantStranger")
			end
		end)
	elseif own == "Troll" then
		offer(now, animal, "Pay", "Pay the toll", "Troll", 0.6, 12, function(player)
			local held = StorageService.Held(player)
			local pocket = StorageService.Pockets(player.UserId, takable)[1]
			local id = if held and takable(held) then StorageService.Steal(player) elseif pocket then StorageService.Pick(player, (pocket :: any).slot) else nil
			if not id then
				StateService.Tell(player, "TollEmpty")
				return
			end
			animal.till = animal.till or {}
			table.insert(animal.till, id)
			if Troll.pay(mind, now.now) then
				everybody("TollPaid")
			else
				StateService.Tell(player, "TollMore")
			end
		end)
	elseif own == "Drummer" then
		offer(now, animal, "Crack", "Crack it open", "Nutcracker", 0.8, 11, function(player)
			if not Drummer.cracks(mind, player.UserId, now.now) then
				StateService.Tell(player, "NotYourGuard")
				return
			end
			local done = VisitorService.Crack ~= nil and VisitorService.Crack(mind.x, mind.z)
			if not done then -- no lock here, but anything made of wood is a nut
				local thing = SmashService.Near(mind.x, mind.z, Kinds.Drum.locks)[1]
				if thing then
					done = true
					SmashService.Knock(thing.index, math.sin(mind.yaw), math.cos(mind.yaw), mind)
					local worth = math.floor(40 * RunConfig.depth(world.depth).reward + 0.5)
					StorageService.Spawn("Cash", worth, CFrame.new(there(now, mind.x + math.sin(mind.yaw) * 3, mind.z + math.cos(mind.yaw) * 3) + Vector3.yAxis * 0.6))
				end
			end
			if done then
				mind.cracked = true
				VisitorService.Voice(animal, "Crack")
				everybody("NutCracked")
			else
				StateService.Tell(player, "NothingToCrack")
			end
		end)
	elseif own == "Noob" then
		offer(now, animal, "Hello", "Say hello", "New colleague", 0.3, 9, function(player)
			Noob.like(mind, player.UserId, now.now)
		end)
	end
end

VisitorService.Voice = function(_: Animal, _: string) end -- set by CreatureService

-- What they can know about before they think.
function VisitorService.Think(now: Scene, animal: Animal)
	local own, world = animal.mind.kind and animal.mind.kind.own, animal.world
	if own == "Noob" then
		local prizes = {}
		for _, one in StorageService.Lying() do
			if not CapsuleService.Contains(one.position) and not StorageService.Weight(one.id) then
				local x, z = Floor.map(one.position)
				table.insert(prizes, { id = one.id, x = x, z = z, heavy = one.heavy })
			end
		end
		world.prizes = prizes
	elseif own == "Troll" then
		local others, minds = {}, {}
		for _, other in now.hunters do
			local mind = other.mind
			if other ~= animal and mind.kind and not mind.kind.walls and not mind.kind.under and mind.kind.own ~= "Whirl" and mind.kind.own ~= "Troll" then
				table.insert(others, { x = mind.x, z = mind.z })
				table.insert(minds, other)
			end
		end
		world.others, animal.passing = others, minds
	end
end

local function putDown(now: Scene, animal: Animal, x: number, z: number)
	if animal.cargo then
		StorageService.Return(animal.cargo, there(now, x, z))
		animal.cargo = nil
	end
end

-- Everything that one of them still has is on the floor again.
function VisitorService.Empty(now: Scene, animal: Animal)
	local mind = animal.mind
	if animal.cargo then
		putDown(now, animal, mind.x, mind.z)
		mind.haul = nil
	end
	for i, id in animal.till or {} do
		StorageService.Return(id, there(now, mind.x + math.cos(i * 2.4) * 2.5, mind.z + math.sin(i * 2.4) * 2.5))
	end
	animal.till = nil
	if animal.hugged then
		animal.hugged:SetAttribute("Hugged", nil)
		animal.hugged = nil
	end
end

-- True when the event was one of theirs.
function VisitorService.Event(now: Scene, animal: Animal, event: { any }): boolean
	local what, mind = event[1], animal.mind
	local player = if type(event[2]) == "number" and what ~= "Lullaby" and what ~= "Bounce" and what ~= "PickUp" then Players:GetPlayerByUserId(event[2]) else nil
	if what == "Hold" then -- a hug
		if player and alive(player) then
			player:SetAttribute("Hugged", workspace:GetServerTimeNow() + event[3])
			animal.hugged = player
		end
	elseif what == "Lullaby" then
		VisitorService.Voice(animal, if event[2] < 2 then "Lullaby" else "Drowsy") -- letters only, the clients read no numbers
	elseif what == "Asleep" then
		if animal.hugged then
			animal.hugged:SetAttribute("Hugged", nil)
			animal.hugged = nil
		end
		VisitorService.Voice(animal, "Asleep")
		everybody("BabyAsleep")
	elseif what == "Friend" then
		friend(animal, event[2])
		VisitorService.Voice(animal, "Friend")
	elseif what == "Unload" or what == "PutDown" then
		local back = if what == "Unload" then 4 else 1.5
		putDown(now, animal, mind.x - math.sin(mind.yaw) * back, mind.z - math.cos(mind.yaw) * back)
		VisitorService.Voice(animal, if what == "PutDown" and event[2] and not event[3] then "Wrong" else "Done")
		if what == "Unload" then
			everybody("ElephantUnloaded")
		end
	elseif what == "PickUp" then
		animal.cargo = event[2]
		VisitorService.Voice(animal, "PickUp")
	elseif what == "Press" then -- he tries the nearest thing. It falls over
		for _, thing in SmashService.Near(mind.x, mind.z, 7) do
			if thing.h <= 4 then
				SmashService.Knock(thing.index, math.sin(mind.yaw), math.cos(mind.yaw), mind)
				break
			end
		end
	elseif what == "Paid" or what == "Sigh" or what == "More" then
		VisitorService.Voice(animal, what)
		if what == "Sigh" then
			everybody("TollMercy")
		end
	elseif what == "Shove" then
		local root = player and alive(player)
		if player and root and VisitorService.Hit then
			local x, z = event[3] - mind.x, event[4] - mind.z
			local far = math.max(math.sqrt(x * x + z * z), 0.1)
			VisitorService.Hit(player, mind.kind.attack.why, CapsuleService.Threshold:VectorToWorldSpace(Vector3.new(-x / far, 0, z / far)), mind.share)
		end
	elseif what == "Bounce" then
		local other = (animal.passing or {})[event[2]]
		if other and other.model.Parent then
			local one = other.mind
			local far = math.max(Brain.away(one, mind), 0.1)
			local id = Grid.nearest(other.world.floor, mind.x + (one.x - mind.x) / far * Kinds.Toll.throw, mind.z + (one.z - mind.z) / far * Kinds.Toll.throw)
			local back = id and Grid.at(other.world.floor, id)
			if back and Grid.clear(other.world.floor, one, back) then
				one.x, one.z = back.x, back.z
			end
			Brain.stop(one)
			one.pinned = math.max(one.pinned or 0, now.now + 2.5)
		end
	elseif what == "Snip" then
		local first = player and alive(player) and StorageService.Pockets(player.UserId, takable)[1]
		local id = first and player and StorageService.Pick(player, (first :: any).slot)
		if id then
			StorageService.Return(id, there(now, mind.x + math.sin(mind.yaw) * 4, mind.z + math.cos(mind.yaw) * 4))
			StateService.Tell(player :: Player, "PocketOpen")
		end
	elseif what == "Found" or what == "Furniture" then
		if player then
			StateService.Tell(player, if what == "Found" then "BatFound" else "BatFurniture")
		end
		if what == "Furniture" then
			VisitorService.Voice(animal, "Furniture")
		end
	elseif what == "Salute" then
		VisitorService.Voice(animal, "Salute")
		if player then
			StateService.Tell(player, "Saluted")
		end
	else
		return false
	end
	return true
end

-- Twenty times a second, for what everybody has to see.
function VisitorService.Step(now: Scene, animal: Animal, helpless: boolean)
	local mind, model = animal.mind, animal.model
	local own = mind.kind and mind.kind.own
	local prompt = animal.offer
	if prompt then
		local on = false
		if own == "Trunk" then
			on = mind.rides == true and not mind.haul
		elseif own == "Troll" then
			on = mind.post ~= nil and not Troll.open(mind, now.now)
		elseif own == "Drummer" then
			on = mind.mode == "Follow" and not mind.cracked
		elseif own == "Noob" then
			on = mind.target == nil
		end
		on = on and not helpless
		if prompt.Enabled ~= on then
			prompt.Enabled = on
		end
		if own == "Troll" and animal.owes ~= Troll.owes(mind) then
			animal.owes = Troll.owes(mind)
			prompt.ActionText = if animal.owes > 1 then `Pay the toll ({animal.owes} things)` else "Pay the toll"
		end
	end
	if own == "Bat" and animal.ping ~= mind.ping then -- every screen draws the ring from this
		animal.ping = mind.ping
		model:SetAttribute("Ring", if mind.ping then workspace:GetServerTimeNow() - (now.now - mind.ping) else nil)
	elseif own == "Baby" and animal.sleep ~= mind.sleep then
		animal.sleep = mind.sleep
		model:SetAttribute("Sleep", mind.sleep)
	end
	if animal.hugged and (mind.mode ~= "Hug" or helpless) then
		animal.hugged:SetAttribute("Hugged", nil)
		animal.hugged = nil
	end
	if animal.cargo then
		if helpless and own == "Noob" then
			VisitorService.Empty(now, animal)
			return
		end
		local at = StorageService.At(animal.cargo)
		local x, z = 0, 0
		if at then
			x, z = Floor.map(at)
		end
		if not at or Brain.away(mind, { x = x, z = z }) > 7 then -- somebody took it back
			animal.cargo = nil
			mind.haul = nil
			if own == "Noob" then
				Noob.lost(mind, now.now)
			end
			return
		end
		local front, high = if own == "Noob" then 1.6 else -0.6, if own == "Noob" then 1.8 else 6.4 * animal.scale
		local to = there(now, mind.x + math.sin(mind.yaw) * front, mind.z + math.cos(mind.yaw) * front) + Vector3.yAxis * high
		StorageService.Float(animal.cargo, to)
	end
end

-- Somebody points at something. Only the server knows where they look and what lies there.
function VisitorService.Point(now: Scene?, player: Player, lookX: number, lookZ: number): boolean
	local mine = pointers[player]
	local root = alive(player)
	if not now or not now.open or not mine or not root or CapsuleService.Contains(root.Position) then
		return false
	end
	for _, animal in now.hunters do
		if animal.name == mine.friend and animal.mind.target == player.UserId then
			if now.now - mine.at < Kinds.Point.rest then
				return true
			end
			mine.at = now.now
			VisitorService.Think(now, animal)
			local x, z = Floor.map(root.Position)
			local id = Pointing.pick({ x = x, z = z }, lookX, lookZ, animal.world.prizes)
			local goes = id ~= nil and Noob.point(animal.mind, player.UserId, id, animal.world)
			VisitorService.Voice(animal, if goes then "Nod" else "Huh")
			if goes then
				Pings.thing(player, id, StorageService.Lying(), workspace:GetServerTimeNow())
			end
			StateService.Tell(player, if goes then "PointedAt" else "PointedNowhere")
			return true
		end
	end
	return false
end

-- One of them is gone for good, with everything it had and everybody it knew.
function VisitorService.Part(now: Scene, animal: Animal)
	VisitorService.Empty(now, animal)
	for player, one in pointers do
		if one.friend == animal.name then
			pointers[player] = nil
			player:SetAttribute("CanPoint", nil)
		end
	end
end

function VisitorService.Forget(player: Player)
	pointers[player] = nil
end

function VisitorService.Unload()
	table.clear(pointers)
	for _, player in Players:GetPlayers() do
		player:SetAttribute("CanPoint", nil)
		player:SetAttribute("Hugged", nil)
	end
end

return VisitorService
