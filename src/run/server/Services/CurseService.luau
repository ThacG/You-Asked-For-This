--!strict
-- What is left of an attack after it landed: a frog that was a colleague, somebody who wakes up in another room, a vampire that feels
-- better, loot in a pirate's chest, a snake with somebody inside, a snowman, and furniture on fire. Who attacks whom is decided in Creatures/Hunter and Moves, the numbers are in Kinds.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local CreatureService = require(script.Parent.CreatureService)
local Detention = require(script.Parent.Parent.Creatures.Detention)
local Floor = require(script.Parent.Parent.Floor)
local Homeward = require(script.Parent.Parent.Homeward)
local Kinds = require(script.Parent.Parent.Creatures.Kinds)
local ProblemService = require(script.Parent.ProblemService)
local SmashService = require(script.Parent.SmashService)
local StateService = require(script.Parent.StateService)
local StorageService = require(script.Parent.StorageService)
local StrikeService = require(script.Parent.StrikeService)
local Town = require(script.Parent.Parent.Open.Town)

local Brain = require(script.Parent.Parent.Creatures.Brain)
local Whirl = require(script.Parent.Parent.Creatures.Whirl)
local RunService = game:GetService("RunService")
local CurseService = {}

type Chest = { part: BasePart, x: number, z: number, count: number }
type Meal = { mind: any, model: Model, over: number, wriggles: number, at: number }
type Fire = { index: number, x: number, z: number, w: number, d: number, over: number, next: number, blaze: number }
local map: any
local chest: Chest?
local bellies: { [Player]: Meal } = {}
local iced: { [Player]: { over: number, hard: boolean? } } = {} -- hard: the cold itself, a touch is not enough
local toys: { [Player]: { mind: any, model: Model } } = {} -- in a tiger's mouth
local thawed: { [Player]: number } = {}
local fires: { [number]: Fire } = {} -- by the furniture that burns
local lit: { [number]: number } = {} -- how many things each blaze has reached
local blaze, floorAt = 0, 0
type Pupil = { kept: Detention.Kept, at: CFrame, part: BasePart }
local pupils: { [Player]: Pupil } = {} -- who sits in detention

CurseService.Drop = nil :: ((Player) -> ())? -- set by ContractService: lets go of the target or a colleague

-- Tied shoelaces, and whoever the tornado carries.
type Knot = { since: number, part: Attachment, alone: number } -- alone: seconds with nobody there to help
type Ride = { over: number, from: CFrame, to: CFrame, eye: Model }
local knots: { [Player]: Knot } = {}
local rides: { [Player]: Ride } = {}
local dropped: { [any]: number } = {} -- by player, thing or monster: when the tornado may take it again
local turned = 0 -- when the tornado last looked for something to take

-- Who of the crew could kneel down here?
local function hands(laced: Player): number
	local count = 0
	for _, other in Players:GetPlayers() do
		local humanoid = Body.humanoid(other)
		if other ~= laced and not knots[other] and not rides[other] and Body.root(other) and humanoid and humanoid.Health > 0 then
			count += 1
		end
	end
	return count
end

local function untie(player: Player, why: string?)
	local knot = knots[player]
	if not knot then
		return
	end
	knots[player] = nil
	knot.part:Destroy()
	player:SetAttribute("Laced", nil)
	if why then
		StateService.Tell(player, why)
	end
end

local function near(player: Player): boolean -- the capsule
	local root = Body.root(player)
	return root ~= nil and (CapsuleService.Home(root.Position) or (root.Position - CapsuleService.Threshold.Position).Magnitude < Kinds.Lace.door)
end

local function lace(player: Player)
	local root = Body.root(player)
	if not root or knots[player] or rides[player] or CurseService.Safe(player) or near(player) then
		return
	end
	local part = Instance.new("Attachment")
	part.Name = "Laces"
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name, prompt.ActionText, prompt.ObjectText = "Untie", "Untie", player.DisplayName
	prompt.MaxActivationDistance, prompt.HoldDuration, prompt.RequiresLineOfSight = Kinds.Lace.reach, Kinds.Lace.help, false
	prompt.Parent = part
	part.Position = Vector3.new(0, -1, 0)
	part.Parent = root
	knots[player] = { since = workspace:GetServerTimeNow(), part = part, alone = 0 }
	player:SetAttribute("Laced", true)
	prompt.Triggered:Connect(function(helper: Player)
		local from, at, humanoid = Body.root(helper), Body.root(player), Body.humanoid(helper)
		if knots[player] and knots[player].part == part and helper ~= player and from and at and humanoid and humanoid.Health > 0
			and not knots[helper] and not CurseService.Safe(helper) and (from.Position - at.Position).Magnitude <= Kinds.Lace.reach + 2 then
			untie(player, "Untied")
		end
	end)
end

local function knotted(now: number, dt: number)
	for player, knot in knots do
		local root, humanoid = Body.root(player), Body.humanoid(player)
		knot.alone = if hands(player) == 0 then knot.alone + dt else 0
		if not root or not humanoid or humanoid.Health <= 0 or knot.part.Parent ~= root or near(player) then
			untie(player)
		elseif knot.alone >= Kinds.Lace.alone or now - knot.since >= Kinds.Lace.most then
			untie(player, "Untied")
		end
	end
end

-- Down again, at the far end of the flight. early: it ends where they are.
local function land(player: Player, why: string?, early: boolean?)
	local ride = rides[player]
	if not ride then
		return
	end
	rides[player] = nil
	dropped[player] = workspace:GetServerTimeNow() + Kinds.Whirl.safe
	player:SetAttribute("Whirled", nil)
	local root = Body.root(player)
	if root then
		if not early then
			(player.Character :: Model):PivotTo(ride.to)
		end
		root.Anchored = false
		root.AssemblyLinearVelocity = Vector3.zero
		if why then
			StateService.Tell(player, why)
		end
	end
end

-- Every frame, only for those in the air: a turn or two around the funnel, then over to where they are put down.
local function fly()
	local now = workspace:GetServerTimeNow()
	for player, ride in rides do
		local root, humanoid, eye = Body.root(player), Body.humanoid(player), ride.eye.PrimaryPart
		if not root or not humanoid or humanoid.Health <= 0 then
			land(player, nil, true)
			continue
		end
		local part = math.clamp(1 - (ride.over - now) / Kinds.Whirl.flies, 0, 1)
		if part >= 1 then
			land(player, "SetDown")
			continue
		end
		local turn = part * math.pi * 6
		local center = if eye then eye.Position else ride.from.Position
		local round = center + Vector3.new(math.sin(turn) * 3, Kinds.Whirl.high * math.min(1, part * 3), math.cos(turn) * 3)
		local at = ride.from.Position:Lerp(round, math.min(1, part * 4))
		if part > 0.6 then -- the way down ends softly
			local way = (part - 0.6) / 0.4
			at = round:Lerp(ride.to.Position, way * way * (3 - 2 * way))
		end
		(player.Character :: Model):PivotTo(CFrame.new(at) * ride.from.Rotation * CFrame.Angles(0, turn, 0))
	end
end

-- Everything loose that the funnel passes over goes somewhere else.
local function whirl(now: number)
	if now - turned < 0.2 or not map then
		return
	end
	turned = now
	for _, one in CreatureService.Hunters() do
		local mind = one.hunter.mind
		if not (mind.kind and mind.kind.own == "Whirl") then
			continue
		end
		local eye = one.hunter.model :: Model
		local reach = if mind.small then Kinds.Whirl.small else Kinds.Whirl.reach
		local rooms: { any } = CreatureService.Rooms("Tornado")
		local function under(x: number, z: number): boolean
			return (x - mind.x) ^ 2 + (z - mind.z) ^ 2 < reach ^ 2 and Whirl.takes({ x = x, z = z })
		end
		local function at(spot: any): Vector3
			local world = map.place(Vector3.new(spot.x, 0, spot.z)).Position
			return Vector3.new(world.X, Floor.at(world + Vector3.yAxis * 3), world.Z)
		end
		for _, lying in StorageService.Lying() do -- loot, heavy things too: that is what the taxi is for
			local x, z = CreatureService.Map(lying.position)
			if under(x, z) and now >= (dropped[lying.id] or 0) then
				local spot = Whirl.spot(rooms, mind, mind.random)
				if spot then
					dropped[lying.id] = now + Kinds.Whirl.safe
					StorageService.Return(lying.id, at(spot))
				end
			end
		end
		if mind.small then
			continue
		end
		for _, player in Players:GetPlayers() do
			local root, humanoid = Body.root(player), Body.humanoid(player)
			if not root or not humanoid or humanoid.Health <= 0 or rides[player] or now < (dropped[player] or 0) or CurseService.Safe(player)
				or player:GetAttribute("Sheltered") or player:GetAttribute("Passage") or player:GetAttribute("Flight") or player:GetAttribute("Hidden")
				or player:GetAttribute("Bubble") or humanoid.SeatPart or root:FindFirstChild("Carried") or CapsuleService.Home(root.Position) then
				continue
			end
			local x, z = CreatureService.Map(root.Position)
			local spot = if under(x, z) then Whirl.spot(rooms, mind, mind.random) else nil
			if spot then
				if CurseService.Drop then -- nobody flies with the thing to catch, it may only move a little at a time
					CurseService.Drop(player)
				end
				Body.unseat(player.Character :: Model)
				local to = at(spot) + Vector3.yAxis * (humanoid.HipHeight + root.Size.Y / 2)
				rides[player] = { over = now + Kinds.Whirl.flies, from = root.CFrame, to = CFrame.new(to) * root.CFrame.Rotation, eye = eye }
				root.Anchored = true
				player:SetAttribute("Whirled", now + Kinds.Whirl.flies)
				StateService.Tell(player, "Whirled")
			end
		end
		for _, other in CreatureService.Hunters() do -- monsters go along
			local beast = other.hunter.mind
			if beast ~= mind and not other.walls and not (beast.kind and beast.kind.own == "Whirl") and now >= (dropped[beast] or 0) and under(beast.x, beast.z) then
				local spot = Whirl.spot(rooms, mind, mind.random)
				if spot then
					dropped[beast] = now + Kinds.Whirl.safe
					CreatureService.Dunk(other.hunter, spot.x, spot.z, Kinds.Whirl.flies)
				end
			end
		end
		local x, z = CreatureService.Loose() -- the thing to catch, never far further from home
		if x and z and under(x, z) and now >= (dropped.prey or 0) then
			local from = { x = x, z = z }
			local spot = Whirl.spot(rooms, from, mind.random, function(to)
				return Whirl.fine(from, to)
			end)
			if spot and CreatureService.Move(spot.x, spot.z) then
				dropped.prey = now + Kinds.Whirl.safe
			end
		end
		local broken, looked = 0, SmashService.Look()
		for _, thing in SmashService.Near(mind.x, mind.z, reach) do -- loose furniture, a little of it
			local plan = looked and looked.state.plan.things[thing.index]
			if broken < 2 and plan and SmashService.Light(plan.kind) and Brain.away(thing, { x = 0, z = 0 }) >= Kinds.Whirl.home then
				broken += 1
				SmashService.Knock(thing.index, mind.random:NextNumber() - 0.5, mind.random:NextNumber() - 0.5, mind)
			end
		end
	end
end

-- When the doors shut, as every clock shows it.
local function closing(): number?
	local state = ReplicatedStorage:FindFirstChild("RunState")
	return if state then state:GetAttribute("EndsAt") :: number? else nil
end

-- The end of detention, by a signature, by the clock, or because it all ends.
local function release(player: Player, why: string?)
	local pupil = pupils[player]
	if not pupil then
		return
	end
	pupils[player] = nil
	pupil.part:Destroy()
	player:SetAttribute("Detention", nil)
	player:SetAttribute("DetentionAt", nil)
	local root, humanoid = Body.root(player), Body.humanoid(player)
	if root then
		root.Anchored = false
	end
	if humanoid then
		Body.free(humanoid, "Detention")
	end
	if why and root then
		StateService.Tell(player, why)
	end
end

-- Who of the crew could still come and sign?
local function helpers(pupil: Player): number
	local count = 0
	for _, other in Players:GetPlayers() do
		if other ~= pupil and not pupils[other] and Body.root(other) then
			count += 1
		end
	end
	return count
end

-- A teacher caught them running. They sit in a chalk circle far from the capsule until a colleague signs, or the time is up.
local function detain(player: Player)
	local root, humanoid = Body.root(player), Body.humanoid(player)
	if pupils[player] or not root or not humanoid or Detention.late(workspace:GetServerTimeNow(), closing()) then
		return
	end
	local x, z = CreatureService.Map(root.Position)
	local town = map.plan and map.plan.town
	local spot = Detention.spot(CreatureService.Rooms("Teacher"), { x = x, z = z }, if town then function(roomX, roomZ)
		return Town.road(town, roomX, roomZ)
	end else nil)
	if not spot then
		return
	end
	if CurseService.Drop then
		CurseService.Drop(player)
	end
	local ground = map.place(Vector3.new(spot.x, 0, spot.z)).Position
	local floor = Floor.at(ground + Vector3.yAxis * 3)
	local at = CFrame.new(ground.X, floor + humanoid.HipHeight + root.Size.Y / 2, ground.Z) * root.CFrame.Rotation
	Body.unseat(player.Character :: Model)
	;(player.Character :: Model):PivotTo(at)
	root.AssemblyLinearVelocity = Vector3.zero
	root.Anchored = true

	local part = Instance.new("Part")
	part.Name, part.Size, part.Transparency = "SignOut", Vector3.one, 1
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
	part.CFrame = CFrame.new(ground.X, floor + 3, ground.Z)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name, prompt.ActionText, prompt.ObjectText = "SignOut", "Sign out", player.DisplayName
	prompt.MaxActivationDistance, prompt.HoldDuration, prompt.RequiresLineOfSight = Detention.Reach - 2, 1.2, false
	prompt.Parent = part
	part.Parent = map.folder

	local now = workspace:GetServerTimeNow()
	local kept = Detention.new(now, helpers(player), closing())
	pupils[player] = { kept = kept, at = at, part = part }
	Body.hold(humanoid, "Detention")
	player:SetAttribute("Detention", kept.over)
	player:SetAttribute("DetentionAt", Vector3.new(ground.X, floor, ground.Z))
	prompt.Triggered:Connect(function(helper: Player)
		local pupil, from = pupils[player], Body.root(helper)
		if pupil and pupil.part == part and from and not CurseService.Safe(helper) and Detention.signs(helper, player, (from.Position - part.Position).Magnitude, pupils[helper] ~= nil) then
			release(player, "SignedOut")
		end
	end)
end

local function sit(now: number)
	local shuts = closing()
	for player, pupil in pupils do
		local root = Body.root(player)
		if not root then
			release(player)
		elseif Detention.over(pupil.kept, now, helpers(player), shuts) then
			local late = shuts and shuts - now < Detention.Spare - 2 -- somebody pressed the green button
			local near = if late then Detention.home(CreatureService.Rooms("Teacher")) else nil
			release(player, "Released")
			if near then
				local ground = map.place(Vector3.new(near.x, 0, near.z)).Position
				local humanoid = Body.humanoid(player)
				;(player.Character :: Model):PivotTo(CFrame.new(ground.X, Floor.at(ground + Vector3.yAxis * 3) + (if humanoid then humanoid.HipHeight else 2) + root.Size.Y / 2, ground.Z) * root.CFrame.Rotation)
			end
		else
			player:SetAttribute("Detention", pupil.kept.over)
			if (root.Position - pupil.at.Position).Magnitude > 2 then -- something moved them. Detention is here
				(player.Character :: Model):PivotTo(pupil.at)
			end
		end
	end
end

-- A tiger puts you down, wherever the two of you are right now.
local function drop(player: Player, why: string?)
	local toy = toys[player]
	if not toy then
		return
	end
	toys[player] = nil
	player:SetAttribute("Pawed", nil)
	local root = Body.root(player)
	if root then
		root.Anchored = false
		root.AssemblyLinearVelocity = Vector3.zero
		if why then
			StateService.Tell(player, why)
		end
	end
end

local function play(shuts: number?, now: number)
	for player, toy in toys do
		local root, humanoid, body = Body.root(player), Body.humanoid(player), toy.model.PrimaryPart
		local paw = toy.mind.paw
		if not root or not humanoid or humanoid.Health <= 0 or not body or not toy.model.Parent then
			drop(player)
		elseif not paw or paw.id ~= player.UserId or paw.phase ~= "Carry" or toy.mind.tripped and toy.mind.mode == "Rest" or toy.mind.mode == "Stunned" or (shuts and now >= shuts - Detention.Spare) then
			drop(player, "PutDown")
		else -- dangling in front of its nose
			(player.Character :: Model):PivotTo(body.CFrame * CFrame.new(0, 1, -3.5))
		end
	end
end

-- Out it goes, wherever the snake is right now.
local function spit(player: Player, why: string)
	local meal = bellies[player]
	bellies[player] = nil
	player:SetAttribute("Swallowed", nil)
	player:SetAttribute("Wriggles", nil)
	if meal then
		meal.mind.full = nil
		meal.model:SetAttribute("Full", nil)
		meal.mind.bored[player.UserId] = CreatureService.Clock() + 9
	end
	local root = Body.root(player)
	if root then
		root.Anchored = false
		root.AssemblyLinearVelocity = Vector3.zero
		StateService.Tell(player, why)
	end
end

local function thaw(player: Player, why: string?)
	local ice = iced[player]
	iced[player] = nil
	player:SetAttribute("Frozen", nil)
	thawed[player] = workspace:GetServerTimeNow()
	local humanoid = Body.humanoid(player)
	if ice and humanoid then
		Body.free(humanoid, "Ice")
	end
	if why then
		StateService.Tell(player, why)
	end
end

-- A block of ice from the cold of the arctic. It only melts with time, or when a colleague works at it, see ArcticActs.
function CurseService.Freeze(player: Player, seconds: number): boolean
	local humanoid = Body.humanoid(player)
	if not humanoid or CurseService.Safe(player) then
		return false
	end
	local now = workspace:GetServerTimeNow()
	iced[player] = { over = now + seconds, hard = true }
	Body.hold(humanoid, "Ice")
	Body.unseat(player.Character :: Model)
	player:SetAttribute("Frozen", now + seconds)
	return true
end

function CurseService.Thaw(player: Player, why: string?)
	if iced[player] then
		thaw(player, why)
	end
end

-- Nothing else hurts somebody who is inside a snake or a block of ice.
function CurseService.Safe(player: Player): boolean
	return bellies[player] ~= nil or iced[player] ~= nil or pupils[player] ~= nil or toys[player] ~= nil or rides[player] ~= nil or player:GetAttribute("Turtle") ~= nil
end

-- One kick against the inside of a snake.
function CurseService.Wriggle(player: Player)
	local meal, now = bellies[player], os.clock()
	if meal and now - meal.at > 0.2 then
		meal.at = now
		meal.wriggles += 1
		player:SetAttribute("Wriggles", meal.wriggles)
		meal.model:SetAttribute("Kick", meal.wriggles)
		if meal.wriggles >= Kinds.Belly.wriggles then
			spit(player, "SpatOut")
		end
	end
end

-- Furniture that burns, for a while. first: the blaze it belongs to.
local function ignite(thing: any, first: number)
	local fire, clock = Kinds.Fire, workspace:GetServerTimeNow()
	if fires[thing.index] or (lit[first] or 0) >= fire.most then
		return
	end
	lit[first] = (lit[first] or 0) + 1
	local wet = map.folder:GetAttribute("Flood") == true
	local lasts = fire.lasts * (if wet then fire.wet else 1)
	fires[thing.index] = { index = thing.index, x = thing.x, z = thing.z, w = thing.w, d = thing.d, over = clock + 0.5 + lasts, next = if wet then math.huge else clock + fire.spreads * (0.8 + 0.4 * math.random()), blaze = first }
	StrikeService.Add({ kind = "Blaze", x = thing.x, z = thing.z, w = thing.w, d = thing.d, size = Vector3.new(thing.w, thing.h, thing.d), radius = 1.4, lands = clock + 0.5, lasts = lasts, hurts = fire.hurts, why = "Scorched" })
end

local function burn(now: number)
	for index, fire in fires do
		if now >= fire.next and now < fire.over then -- on to the next thing
			fire.next = now + Kinds.Fire.spreads
			for _, thing in SmashService.Near(fire.x, fire.z, Kinds.Fire.far + math.max(fire.w, fire.d) / 2) do
				local gap = math.max(math.abs(thing.x - fire.x) - (thing.w + fire.w) / 2, math.abs(thing.z - fire.z) - (thing.d + fire.d) / 2)
				if not fires[thing.index] and gap < Kinds.Fire.far then
					ignite(thing, fire.blaze)
					break
				end
			end
		elseif now >= fire.over then
			fires[index] = nil
			SmashService.Knock(index, math.random() - 0.5, math.random() - 0.5)
		end
	end
end

-- Dragon's breath passes over this spot.
local function passed(_: string, x: number, z: number, radius: number)
	if not map then
		return
	end
	local now = workspace:GetServerTimeNow()
	if now - floorAt > 1.5 then -- a new breath
		blaze += 1
		floorAt = 0
	end
	for _, thing in SmashService.Near(x, z, radius) do
		ignite(thing, blaze)
	end
	if now - floorAt > 0.17 then -- and the floor burns for a moment
		floorAt = now
		StrikeService.Add({ kind = "Blaze", x = x, z = z, radius = 2.6, lands = now + 0.35, lasts = Kinds.Fire.floor * (if map.folder:GetAttribute("Flood") then Kinds.Fire.wet else 1), hurts = Kinds.Fire.hurts, why = "Scorched" })
	end
end

-- The doors are shut and they are about to be sat down: the flight ends here.
function CurseService.Settle(player: Player)
	land(player, nil, true)
end

function CurseService.Unload()
	for player in table.clone(pupils) do
		release(player)
	end
	map, chest = nil, nil
	for player in table.clone(toys) do
		drop(player)
	end
	for player in table.clone(bellies) do
		spit(player, "SpatOut")
	end
	for player in table.clone(iced) do
		thaw(player)
	end
	for player in table.clone(knots) do
		untie(player)
	end
	for player in table.clone(rides) do
		land(player, nil, true) -- the map they would come down on is about to go
	end
	table.clear(dropped)
	turned = 0
	table.clear(fires)
	table.clear(lit)
	CreatureService.Chest = nil
	for _, player in Players:GetPlayers() do
		player:SetAttribute("Frog", nil)
		player:SetAttribute("Copied", nil)
	end
end

-- monster: from Fit. random: so that the chest is somewhere else every time.
function CurseService.Load(new: any, monster: any, random: Random)
	CurseService.Unload()
	map = new
	if not monster or monster.id ~= "Pirate" or monster.form == "Outside" then
		return
	end
	local best, most = nil, -math.huge
	for _, spot in new.loot do -- somewhere at the back
		local score = math.min(110, math.sqrt(spot.X ^ 2 + spot.Z ^ 2)) + random:NextNumber(0, 30)
		if score > most then
			best, most = spot, score
		end
	end
	if best then
		local part = Instance.new("Part")
		part.Name, part.Size, part.Transparency = "Chest", Vector3.new(3, 2, 2), 1
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, true, false, false
		part.CFrame = new.place(Vector3.new(best.X, 1, best.Z)) * CFrame.Angles(0, random:NextNumber(0, 6.28), 0)
		part:AddTag("PirateChest")
		part.Parent = new.folder
		chest = { part = part, x = best.X, z = best.Z, count = 0 }
		CreatureService.Chest = { x = best.X, z = best.Z }
	end
end

-- He found something, and it is his now. Or is it?
local function loot(id: number)
	local mine = chest
	if mine and mine.count < Kinds.Chest.most then
		mine.count += 1
		local turn = mine.count * 2.4
		StorageService.Return(id, (mine.part.CFrame * CFrame.Angles(0, turn, 0) * CFrame.new(0, -1, -2.6 - mine.count * 0.12)).Position)
		mine.part:SetAttribute("Count", mine.count)
	end
	if mine and mine.count >= Kinds.Chest.most then
		CreatureService.Chest = nil -- full
	end
end

-- Monsters that put somebody down elsewhere let go of whoever is close to the capsule, and some of whoever has their arms full. The bite
-- still hurts. See Homeward.
local AWAY = { Abducted = Homeward.moves, Detained = Homeward.moves, Pawed = Homeward.grabs, Swallowed = Homeward.grabs, Tongued = Homeward.grabs } :: { [string]: (Homeward.Who) -> boolean }
function CurseService.Spares(player: Player, why: string): boolean
	local may, root = AWAY[why], Body.root(player)
	if not may or not root then
		return false
	end
	local x, z = CreatureService.Map(root.Position)
	return not may(Homeward.of(player, root, x, z))
end

-- Somebody was hit, and survived it.
function CurseService.Struck(player: Player, why: string)
	local now = workspace:GetServerTimeNow()
	local root = Body.root(player)
	if not map or not root or CurseService.Spares(player, why) then
		return
	elseif why == "Frogged" then
		player:SetAttribute("Frog", now + Kinds.Frog.lasts)
		ProblemService.Resize(player, Kinds.Frog.size)
	elseif why == "Drained" then
		CreatureService.Feed()
	elseif why == "Abducted" then
		local spot = ProblemService.Elsewhere(root.Position)
		if spot then
			Body.unseat(player.Character :: Model)
			;(player.Character :: Model):PivotTo(CFrame.new(spot.X, root.Position.Y + 0.2 + Floor.at(spot) - Floor.at(root.Position), spot.Z) * root.CFrame.Rotation)
			root.AssemblyLinearVelocity = Vector3.zero
		end
	elseif why == "Swallowed" then
		local x, z = CreatureService.Map(root.Position)
		local mind, model = CreatureService.Closest("Snake", x, z)
		if mind and model and not mind.full and not bellies[player] then
			if CurseService.Drop then
				CurseService.Drop(player)
			end
			mind.full = true
			Body.unseat(player.Character :: Model)
			bellies[player] = { mind = mind, model = model, over = now + Kinds.Belly.lasts, wriggles = 0, at = 0 }
			root.Anchored = true
			player:SetAttribute("Wriggles", 0)
			player:SetAttribute("Swallowed", model.Name)
			model:SetAttribute("Full", true)
		end
	elseif why == "Tongued" then -- spat out behind the frog
		local x, z = CreatureService.Map(root.Position)
		local mind = CreatureService.Closest("Frog", x, z)
		if mind then
			local bx, bz = mind.x - math.sin(mind.yaw) * 5, mind.z - math.cos(mind.yaw) * 5
			local back = if CreatureService.Free("Frog", mind.x, mind.z, bx, bz) then CreatureService.World(bx, bz) else nil -- or they stay where they are
			if back then
				Body.unseat(player.Character :: Model)
				;(player.Character :: Model):PivotTo(CFrame.new(back.X, root.Position.Y + Floor.at(back) - Floor.at(root.Position), back.Z) * root.CFrame.Rotation)
				root.AssemblyLinearVelocity = Vector3.zero
			end
		end
	elseif why == "Laced" then
		lace(player)
	elseif why == "Detained" then
		detain(player)
	elseif why == "Pawed" then
		local x, z = CreatureService.Map(root.Position)
		local mind, model = CreatureService.Closest("Tiger", x, z)
		if mind and model and not CurseService.Safe(player) and mind.paw and mind.paw.id == player.UserId then
			if CurseService.Drop then
				CurseService.Drop(player)
			end
			Body.unseat(player.Character :: Model)
			toys[player] = { mind = mind, model = model }
			root.Anchored = true
			mind.tripped = nil
			player:SetAttribute("Pawed", model.Name)
		end
	elseif why == "Copied" then
		player:SetAttribute("Copied", now + Kinds.Fake.blank)
		CreatureService.Wear(player)
	elseif why == "Frozen" then
		local humanoid = Body.humanoid(player)
		if humanoid and not iced[player] and now - (thawed[player] or 0) > Kinds.Ice.after then
			iced[player] = { over = now + Kinds.Ice.lasts }
			Body.hold(humanoid, "Ice")
			Body.unseat(player.Character :: Model)
			player:SetAttribute("Frozen", now + Kinds.Ice.lasts)
		end
	end
end

local lastStep = 0
function CurseService.Step(now: number)
	local dt = math.clamp(now - lastStep, 0, 0.5)
	lastStep = now
	for player, meal in bellies do
		local root, humanoid = Body.root(player), Body.humanoid(player)
		if not root or not humanoid or not meal.model.Parent then
			spit(player, "SpatOut")
			continue
		end
		(player.Character :: Model):PivotTo((meal.model.PrimaryPart :: BasePart).CFrame + Vector3.yAxis * 1.5)
		humanoid.Health = math.max(1, humanoid.Health - Kinds.Belly.squeeze * dt)
		if now >= meal.over or meal.mind.mode == "Rest" and meal.mind.tripped then
			spit(player, "SpatOut")
		end
	end
	for player, ice in iced do
		local root = Body.root(player)
		local help = false
		for _, other in Players:GetPlayers() do
			local near = other ~= player and not iced[other] and Body.root(other)
			help = help or (root ~= nil and near and (near.Position - root.Position).Magnitude < Kinds.Ice.touch) == true
		end
		if not root or now >= ice.over or (help and not ice.hard and ice.over - now < Kinds.Ice.lasts - 0.6) then
			thaw(player, if help then "Thawed" else nil)
		end
	end
	knotted(now, dt)
	whirl(now)
	burn(now)
	sit(now)
	play(closing(), now)
	for _, player in Players:GetPlayers() do
		local over = player:GetAttribute("Frog")
		if over and now >= over then
			player:SetAttribute("Frog", nil)
			ProblemService.Resize(player, 1)
			StateService.Tell(player, "Unfrogged")
		end
		local blank = player:GetAttribute("Copied")
		if blank and now >= blank then
			player:SetAttribute("Copied", nil)
		end
	end
end

function CurseService.Start()
	CreatureService.Loot = loot
	StrikeService.Passed = passed
	RunService.Heartbeat:Connect(function() -- at most the crew, and only while somebody is in the air
		if next(rides) then
			fly()
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		if bellies[player] then
			bellies[player].mind.full = nil
			bellies[player].model:SetAttribute("Full", nil)
		end
		release(player)
		untie(player)
		bellies[player], iced[player], thawed[player], toys[player], rides[player], dropped[player] = nil, nil, nil, nil, nil, nil
	end)
	StorageService.Barred = function(player)
		return if player:GetAttribute("Frog") then "FrogHands" elseif CurseService.Safe(player) then "NoHands" else nil
	end
end

return CurseService
