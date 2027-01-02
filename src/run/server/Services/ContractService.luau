--!strict
-- One contract at a time: loads its map, runs its threats and twists, and counts who is aboard. The rules are in Contract.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local Capsules = require(ReplicatedStorage.Common.Capsules)
local CareService = require(script.Parent.CareService)
local CarryService = require(script.Parent.CarryService)
local Contract = (require :: any)(ReplicatedStorage.Contracts.Contract)
local CreatureArt = require(ReplicatedStorage.Run.CreatureArt)
local CompassService = require(script.Parent.CompassService)
local CreatureService = require(script.Parent.CreatureService)
local CurseService = require(script.Parent.CurseService)
local Deep = require(game:GetService("ReplicatedStorage").Run.Deep)
local FindService = require(script.Parent.FindService)
local Fit = require(ReplicatedStorage.Run.Fit)
local Sizes = require(script.Parent.Parent.Creatures.Sizes)
local Floor = require(script.Parent.Parent.Floor)
local Giant = require(script.Parent.Parent.Creatures.Giant)
local Guard = require(script.Parent.Parent.Guard)
local Grid = require(script.Parent.Parent.Creatures.Grid)
local Extras = require(game:GetService("ServerScriptService").Common.Extras)
local Lifting = require(ReplicatedStorage.Run.Lifting)
local Rolling = require(script.Parent.Parent.Rolling)
local Train = require(script.Parent.Parent.Train)
local Toys = require(script.Parent.Parent.Toys)
local RollingRow = require(ReplicatedStorage.Run.Rolling)
local Tricks = require(ReplicatedStorage.Run.Tricks)
local GearService = require(script.Parent.GearService)
local GiantService = require(script.Parent.GiantService)
local HugeService = require(script.Parent.HugeService)
local Kinds = require(script.Parent.Parent.Creatures.Kinds)
local LootArt = require(ReplicatedStorage.Run.LootArt)
local LootLifeService = require(script.Parent.LootLifeService)
local ObjectiveService = require(script.Parent.ObjectiveService)
local PairService = require(script.Parent.PairService)
local PlaceService = require(script.Parent.PlaceService)
local PyramidService = require(script.Parent.PyramidService)
local ProblemService = require(script.Parent.ProblemService)
local Places = require(ReplicatedStorage.Run.Places)
local Problems = require(ReplicatedStorage.Run.Problems)
local RackService = require(script.Parent.RackService)
local RewriteService = require(script.Parent.RewriteService)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local RunText = require(ReplicatedStorage.Run.RunText)
local ShiftService = require(script.Parent.ShiftService)
local SmashService = require(script.Parent.SmashService)
local StateService = require(script.Parent.StateService)
local StorageService = require(script.Parent.StorageService)
local StoryService = require(script.Parent.StoryService)
local StormService = require(script.Parent.StormService)
local Whirl = require(script.Parent.Parent.Creatures.Whirl)
local StrikeService = require(script.Parent.StrikeService)
local SurpriseService = require(script.Parent.SurpriseService)
local Threats = require(ReplicatedStorage.Run.Threats)
local TaleService = require(script.Parent.TaleService)
local TrickService = require(script.Parent.TrickService)
local Toughness = require(ReplicatedStorage.Run.Toughness)
local TrapService = require(script.Parent.TrapService)
local Training = require(ReplicatedStorage.Run.Training)
local TrainingService = require(script.Parent.TrainingService)

local Depth = require(script.Parent.DepthService)
local ContractService = {}

type Threat = { path: Threats.Threat, part: BasePart, reach: number }
local map: any, sheet: any, round: any, bird: Model?
local threats: { Threat } = {}
local hitAt: { [Player]: number } = {}
local last: { [number]: { at: CFrame, inside: boolean } } = {} -- where each crew member was last seen alive
local carrier: Player? -- has the caught bird in both arms
local arms, held = Toughness.arms(), 0 -- how long it has been in them, and when that was last counted
local delivered = false
local talkAt = 0
local normalGravity = workspace.Gravity
local ball: Rolling.Ball?, ground: any -- the football, and what it rolls over
local train: Train.Engine? -- the toy train, on the same ground
local whistled: { [Player]: number } = {}
local kicked: { [Player]: number } = {}
local rolledAt = 0
-- The toy car on its lap, and whatever walks along behind somebody: the unicorn by the hand, the chick of a hatched egg.
local car: Toys.Car?, pace: Grid.Floor?
local led: Toys.Led?, leader: number?
local leaderBody: Model? -- the one they had when it went with them
local marked: { x: number, z: number } = { x = 0, z = 0 } -- where the last spot of rainbow is
local calls = 0
local health = 0 -- what whoever holds the balloon had left a moment ago
local HOLD = CFrame.new(0, -0.45, -2) * CFrame.Angles(0, math.rad(65), 0) -- in both arms, half turned so everyone sees its face

local going: { string }? -- the problems that go on right now, once the red pen has changed them
local function has(twist: string): boolean
	return sheet ~= nil and table.find(going or sheet.twists, twist) ~= nil
end

-- What this target does that changes how it is carried: "Lifts" is the balloon, "Ball" the football. See Tricks.
local function habit(): string?
	local row = sheet and Tricks.List[sheet.spec.target]
	return if row then row.trick else nil
end

local function jump(): number
	return (if has("LowGravity") then RunConfig.LowGravityJump else 7.2) * (if map and map.id == "Underwater" then Deep.Jump else 1) -- the water carries
end

-- The balloon lifts whoever holds it.
local function lift(player: Player, on: boolean)
	local humanoid = Body.humanoid(player)
	if humanoid then
		Body.jump(humanoid, if on then Lifting.jump(jump(), map and map.float) else jump())
		health = humanoid.Health
	end
	player:SetAttribute("Balloon", if on then true else nil)
end

local toMap = Floor.map

-- Animals on four legs are held higher.
local function long(name: string): boolean
	local art = CreatureArt.Kinds[name]
	return name == "Cat" or (art ~= nil and art.moves == "Cat")
end

-- Deeper down every hit is harder, but nothing ever takes all of somebody's health at once.
local MOST = 90
local function pain(damage: number): number
	return if damage > 0 then math.min(MOST, math.floor(damage * RunConfig.depth(sheet.depth).hurt + 0.5)) else 0
end

local function makeBird(at: CFrame): Model
	local duck = sheet.spec.target == "Duck"
	local model = Instance.new("Model")
	model.Name = sheet.spec.target
	local function piece(name: string, size: Vector3, offset: Vector3, color: string, ball: boolean?): Part
		local part = Instance.new("Part")
		part.Name, part.Size, part.CFrame, part.Color = name, size, at * CFrame.new(offset), Color3.fromHex(color)
		part.Shape = if ball then Enum.PartType.Ball else Enum.PartType.Block
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.Massless = true, false, false, false, true
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		part.Parent = model
		return part
	end
	local body = piece("Body", Vector3.new(3, 3, 3), Vector3.zero, if duck then "FFE345" else "FFFFEF", true)
	piece("Beak", Vector3.new(1, 0.5, 1), Vector3.new(0, 0, -1.4), "FF943B")
	if not duck then
		piece("Comb", Vector3.new(0.5, 0.8, 1), Vector3.new(0, 1.5, 0), "EA4558")
	end
	for _, x in { -0.6, 0.6 } do
		piece("Eye", Vector3.new(0.3, 0.3, 0.27), Vector3.new(x, 0.55, -1.25), "192438")
	end
	model.PrimaryPart = body
	local bubble = Instance.new("BillboardGui")
	bubble.Name, bubble.Size, bubble.StudsOffset, bubble.LightInfluence, bubble.Enabled = "Bubble", UDim2.fromScale(16, 2.4), Vector3.new(0, 4, 0), 0, false
	bubble.MaxDistance = RunConfig.LabelReach.Speech
	local words = Instance.new("TextLabel")
	words.Name, words.Size, words.TextScaled = "Words", UDim2.fromScale(1, 1), true
	words.BackgroundColor3, words.TextColor3 = Color3.fromHex("FFF4D3"), Color3.fromHex("202440")
	words.FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold)
	bubble:AddTag("Speech") -- its look is made on the screen, see Sticker
	words.Parent, bubble.Parent = bubble, body
	return model
end

-- The caught bird fills both arms, waits on the floor where it was put down, or stands on the control once it is aboard.
local function place(player: Player?, at: CFrame?)
	CareService.Moved(carrier, player, delivered)
	local body = bird and bird.PrimaryPart
	if carrier then
		carrier:SetAttribute("HasTarget", nil)
		carrier:SetAttribute("Carrying", nil)
		carrier:SetAttribute("Heft", nil)
		StorageService.Refresh(carrier)
		if habit() == "Lifts" then
			lift(carrier, false)
		end
	end
	carrier = player
	if not bird or not body then
		return
	end
	local old = body:FindFirstChild("Hold")
	if old then
		old:Destroy()
	end
	body.Anchored = true
	local prompt = body:FindFirstChild("Catch") :: ProximityPrompt?
	if prompt then
		prompt.Enabled, prompt.ActionText = player == nil and not delivered, "Pick up"
	end
	CreatureService.Held(player ~= nil)
	local root = player and Body.root(player)
	if player and root then
		player:SetAttribute("HasTarget", true)
		player:SetAttribute("Carrying", bird.Name)
		player:SetAttribute("Heft", Toughness.of(sheet.spec.target).carry)
		StorageService.Refresh(player)
		if habit() == "Lifts" then
			lift(player, true)
		end
		for _, part in bird:GetChildren() do
			if part:IsA("BasePart") and part ~= body then
				local join = part:FindFirstChildOfClass("WeldConstraint") or Instance.new("WeldConstraint")
				join.Part0, join.Part1, join.Parent = body, part, part
				part.Anchored = false
			end
		end
		bird:PivotTo(root.CFrame * (if long(bird.Name) then CFrame.new(0, 0.4, 0) else CFrame.identity) * HOLD) -- its paws hang down
		local weld = Instance.new("WeldConstraint")
		weld.Name, weld.Part0, weld.Part1, weld.Parent = "Hold", root, body, body
		body.Anchored = false
	elseif delivered then
		bird:PivotTo(CapsuleService.Origin * CFrame.new(0, 4.6, -5.8) * CFrame.Angles(0, math.pi, 0))
	elseif at then
		local inside = CapsuleService.Contains(at.Position)
		local _, turn = at:ToOrientation()
		bird:PivotTo(CFrame.new(at.X, (if inside then CapsuleService.Origin.Y elseif Floor.up(at.Position) then CapsuleService.Threshold.Y + (Floor.up(at.Position) :: number) else Floor.at(at.Position)) + 1.5, at.Z) * CFrame.Angles(0, turn, 0))
	end
end

-- The balloon bursts, loudly, and the next one floats up somewhere else.
local function pop()
	if delivered or not bird or not carrier or habit() ~= "Lifts" then
		return
	end
	local mine, holder = bird :: Model, carrier :: Player
	local at = mine:GetPivot().Position
	local x, z = toMap(at)
	local spot = Lifting.spot(map.loot, x, z, function(sx, sz)
		return Giant.safe(sx, sz, 6)
	end, Random.new())
	mine:SetAttribute("PopAt", at)
	CareService.Say("Itself")
	mine:SetAttribute("Pop", (mine:GetAttribute("Pop") or 0) + 1) -- last, because clients wait for this one
	place(nil, map.place(Vector3.new(if spot then spot.x else x, 0, if spot then spot.z else z)))
	CreatureService.Noise("Clatter", at, Lifting.Loud)
	StateService.Tell(holder, "Popped")
end

local function popped(player: Player)
	if player == carrier then
		pop()
	end
end

-- Who can this colleague throw to: somebody in front, near enough, with free arms.
local function catcherFor(thrower: Player, from: BasePart): Player?
	local best, near = nil, Tricks.List.Potato.throw
	for _, other in Players:GetPlayers() do
		local root, humanoid = Body.root(other), Body.humanoid(other)
		if other ~= thrower and root and humanoid and humanoid.Health > 0 and not Body.full(other) and not other:GetAttribute("Carrying") and not CurseService.Safe(other) then
			local way = root.Position - from.Position
			if way.Magnitude < near and way.Magnitude > 0.1 and way.Unit:Dot(from.CFrame.LookVector) > 0.6 then
				best, near = other, way.Magnitude
			end
		end
	end
	return best
end

local throw: (Player, Vector3, Player?) -> ()

-- Puts the bird, or whatever else the task has them carry, down in front of somebody. False when they carry neither.
function ContractService.PutDown(player: Player, byHand: boolean?): boolean -- byHand: they asked for it themselves
	if carrier ~= player then
		return ObjectiveService.PutDown(player)
	end
	local root = Body.root(player)
	if habit() == "Lifts" and not root then
		pop()
		return true
	end
	local catcher = if Toys.throws(habit(), byHand) and root then catcherFor(player, root) else nil
	if catcher then
		CareService.Say("Throw")
		throw(player, (Body.root(catcher) :: BasePart).Position, catcher)
		return true
	end
	if byHand then
		CareService.Say("Hand")
	end
	place(nil, if root then root.CFrame * CFrame.new(0, 0, -1.5) else last[player.UserId].at)
	return true
end

-- The thing lies where way() knows better, for example where its house came down.
function ContractService.Refloat(way: (Vector3) -> (CFrame?, boolean?)) -- the second answer: at just that height
	local mine = bird
	if mine and mine.PrimaryPart and mine.PrimaryPart.Anchored and not carrier and not delivered then
		local to, exact = way(mine:GetPivot().Position)
		if to then
			if not exact or (to.Position - mine:GetPivot().Position).Magnitude > 4 then
				place(nil, to)
			end
			if exact then
				mine:PivotTo(to)
			end
		end
	end
end

local function deliver()
	delivered = true
	place(nil)
	for _, player in Players:GetPlayers() do
		StateService.Tell(player, "Delivered")
	end
end

-- It jumps out of somebody's arms and lands over there, even aboard. Anybody may pick it up on the way.
function throw(player: Player, to: Vector3, catcher: Player?)
	local from = player == carrier and bird and bird:GetPivot()
	if not from then
		return
	end
	local mine, goal = bird :: Model, CFrame.new(to) * from.Rotation
	place(nil, goal)
	goal = mine:GetPivot()
	task.spawn(function()
		local t = 0
		while t < 1 and carrier == nil and bird == mine and not delivered do
			t = math.min(1, t + task.wait() / 0.55)
			mine:PivotTo(goal.Rotation + from.Position:Lerp(goal.Position, t) + Vector3.yAxis * 4.5 * 4 * t * (1 - t))
		end
		if carrier == nil and bird == mine and not delivered and CapsuleService.Contains(goal.Position) then
			deliver()
		end
		local root = catcher and Body.root(catcher)
		if root and carrier == nil and bird == mine and not delivered and not Body.full(catcher :: Player) and not (catcher :: Player):GetAttribute("Carrying") and (root.Position - goal.Position).Magnitude < 10 then
			place(catcher)
		end
	end)
end

local function say(line: string)
	local bubble: any = bird and bird.PrimaryPart and bird.PrimaryPart:FindFirstChild("Bubble")
	if bubble then
		bubble.Words.Text = line
		bubble.Enabled = true
		task.delay(3, function()
			if bubble.Parent and bubble.Words.Text == line then
				bubble.Enabled = false
			end
		end)
	end
end

local function addThreat(kind: string, path: { [string]: any })
	local look = Threats.Kinds[kind]
	local full: Threats.Threat = { kind = kind, axis = path.axis, from = path.from, to = path.to, period = path.period / (if has("Rage") then RunConfig.Rage else 1), offset = path.offset or 0, home = path.lane, lureFrom = path.lane, lureTo = path.lane, lureAt = 0 }
	-- The painted lane is the warning: it shows where the threat runs before it arrives.
	local middle, long = (full.from + full.to) / 2, full.to - full.from
	local lane = Instance.new("Part")
	lane.Name, lane.Anchored, lane.CanCollide, lane.CanQuery, lane.CanTouch = "Lane", true, false, false, false
	lane.Size = if full.axis == "X" then Vector3.new(long, 0.05, look.size.Z) else Vector3.new(look.size.X, 0.05, long)
	lane.CFrame = map.place(if full.axis == "X" then Vector3.new(middle, -0.07, path.lane) else Vector3.new(path.lane, -0.07, middle))
	lane.Color, lane.Transparency, lane.Material = look.color, 0.65, Enum.Material.SmoothPlastic
	lane.Parent = map.folder
	-- Clients move this part themselves, so the server copy stays where it is.
	local part = Instance.new("Part")
	part.Name, part.Size, part.Color, part.Material = "Threat", look.size, look.color, Enum.Material.Neon
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
	part.CFrame = map.place(Threats.at(full, workspace:GetServerTimeNow()) + Vector3.yAxis * look.size.Y / 2)
	Threats.write(full, part)
	part.Parent = map.folder
	table.insert(threats, { path = full, part = part, reach = look.reach })
end

-- Every part ends by itself. One that fails must not keep the next map from being built.
function ContractService.Unload()
	Extras.call("Run", "Unload")
	Guard.run("End StoryService.Unload", StoryService.Unload)
	Guard.run("End TrainingService.Unload", TrainingService.Unload)
	Guard.run("Pair", PairService.Unload)
	RewriteService.Unload()
	RunText.Other = nil
	Guard.run("End CompassService.Unload", CompassService.Unload)
	Guard.run("End Depth.Reset", Depth.Reset)
	Guard.run("End GearService.Unload", GearService.Unload)
	Guard.run("End LootLifeService.Unload", LootLifeService.Unload)
	Guard.run("End RackService.Unload", RackService.Unload)
	Guard.run("End ObjectiveService.Unload", ObjectiveService.Unload)
	if carrier then
		Guard.run("End carrying", place, nil)
	end
	Guard.run("End PlaceService.Unload", PlaceService.Unload)
	Guard.run("End PyramidService.Unload", PyramidService.Unload)
	Guard.run("End FindService.Unload", FindService.Unload)
	Guard.run("End TaleService.Unload", TaleService.Unload)
	Guard.run("End TrickService.Unload", TrickService.Unload)
	Guard.run("End TrapService.Unload", TrapService.Unload)
	arms = Toughness.arms()
	Guard.run("End ProblemService.Unload", ProblemService.Unload)
	Guard.run("End SurpriseService.Unload", SurpriseService.Unload)
	Guard.run("End GiantService.Unload", GiantService.Unload)
	Floor.Deck = nil
	Guard.run("End StrikeService.Unload", StrikeService.Unload)
	Guard.run("End CurseService.Unload", CurseService.Unload)
	Guard.run("End CreatureService.Unload", CreatureService.Unload)
	Guard.run("End SmashService.Unload", SmashService.Unload)
	Guard.run("End ShiftService.Unload", ShiftService.Unload)
	if bird then
		bird:Destroy()
	end
	if map then
		map.folder:Destroy()
	end
	table.clear(threats)
	table.clear(kicked)
	table.clear(whistled)
	going = nil
	ball, ground, train = nil, nil, nil
	car, pace, led, leader, leaderBody = nil, nil, nil, nil, nil
	map, bird, round, sheet, delivered = nil, nil, nil, nil, false
	workspace.Gravity = normalGravity
end

-- May the ball be kicked about now? Once the thing may be carried, and for pictures, because a kick gives it a new pose.
local function kickable(): boolean
	return ball ~= nil and not delivered and bird ~= nil and bird.Parent ~= nil and (ObjectiveService.Catchable() or ObjectiveService.Id() == "Photo")
end

-- The first kick is the catch: from now on all that counts is getting it home.
local function took()
	if round.phase == "search" and ObjectiveService.Catchable() then
		Contract.step(round, workspace:GetServerTimeNow(), "catch", true)
		CreatureService.Caught()
		CreatureService.Held(false)
		for _, other in if ObjectiveService.Id() == "Catch" then Players:GetPlayers() else {} do
			StateService.Tell(other, "KickedOff")
		end
	end
end

-- Puts the thing where the rules say the ball is, turned the way it rolls.
local function put()
	local now, mine = ball :: Rolling.Ball, bird :: Model
	local look = CreatureService.Look()
	if look then -- so that whatever asks where the thing is hears the same
		look.mind.x, look.mind.z, look.mind.high = now.x, now.z, now.high
	end
	local speed = Rolling.speed(now)
	local way = if speed > 0.5 then CapsuleService.Threshold:VectorToWorldSpace(Vector3.new(-now.vx / speed, 0, now.vz / speed)) else mine:GetPivot().LookVector * Vector3.new(1, 0, 1)
	local at = map.place(Vector3.new(now.x, 1.5 + now.high, now.z)).Position
	mine:PivotTo(CFrame.lookAlong(at, if way.Magnitude > 0.1 then way.Unit else Vector3.zAxis))
end

-- Where it is now. Whatever else moved it, such as a task, is where it rolls on from.
local function find(): Rolling.Ball
	local now = ball :: Rolling.Ball
	local x, z = toMap((bird :: Model):GetPivot().Position)
	if (x - now.x) ^ 2 + (z - now.z) ^ 2 > 16 then
		now = Rolling.new(x, z)
		ball = now
		if not ground.way(x, z) then
			now.startX, now.startZ = 0, 12 -- in front of the doors, which always works
		end
	end
	return now
end

-- Somebody kicks the football the way they face. By the prompt, or by walking into it.
function ContractService.Kick(player: Player, soft: boolean?): boolean
	local now = workspace:GetServerTimeNow()
	local root, body = Body.root(player), bird and bird.PrimaryPart
	if Depth.Locked() or not kickable() or not ContractService.IsOpen() or now >= round.deadline or not root or not body
		or not Body.near(player, body.Position, RollingRow.Reach) or now - (kicked[player] or 0) < RollingRow.Again then
		return false
	end
	local way = CapsuleService.Threshold:VectorToObjectSpace(root.CFrame.LookVector)
	local rush = (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
	local speed = if not soft then RollingRow.Kick elseif rush > RunConfig.Speed.Walk + 1 then RollingRow.Sprint else RollingRow.Walk
	local mine = find()
	if not Rolling.kick(mine, ground, -way.X, way.Z, speed) then
		return false
	end
	kicked[player] = now
	took()
	mine.lost = 0
	CreatureService.Noise("Clatter", body.Position, RollingRow.Loud)
	local sign = bird :: Model
	sign:SetAttribute("Kick", (sign:GetAttribute("Kick") or 0) + 1)
	return true
end

local function roll(crew: { Player }, now: number)
	local dt = math.clamp(now - rolledAt, 0, 0.2)
	rolledAt = now
	local body = bird and bird.PrimaryPart
	local prompt = if body then body:FindFirstChild("Catch") :: ProximityPrompt? else nil
	if not kickable() or not body then
		if prompt and prompt.ActionText == "Kick" then -- nothing left to kick it for
			prompt.Enabled = false
		end
		return
	end
	if prompt then
		prompt.Enabled, prompt.ActionText, prompt.HoldDuration = true, "Kick", 0
	end
	local mine = find()
	for _, player in crew do
		local root = Body.root(player)
		if root and math.abs(root.Position.Y - body.Position.Y) < 4 and ((root.Position - body.Position) * Vector3.new(1, 0, 1)).Magnitude < RollingRow.Touch
			and (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude > RollingRow.Walking then
			ContractService.Kick(player, true)
		end
	end
	mine = find()
	local event = Rolling.step(mine, ground, dt)
	put()
	bird:SetAttribute("Mode", if Rolling.speed(mine) > 2 then "Run" else "Tired")
	if event == "Bounce" then
		CreatureService.Noise("Clatter", body.Position, RollingRow.Thud)
	elseif event == "Inside" then
		took()
		deliver()
	end
end

-- Somebody pulls the whistle of the train. It comes after them until it bumps into something.
function ContractService.Whistle(player: Player): boolean
	local now = workspace:GetServerTimeNow()
	local root, body = Body.root(player), bird and bird.PrimaryPart
	if not train or Depth.Locked() or delivered or not ObjectiveService.Catchable() or not ContractService.IsOpen() or now >= round.deadline
		or not root or not body or not Body.near(player, body.Position, Train.Row.reach) or now - (whistled[player] or 0) < Train.Row.again then
		return false
	end
	whistled[player] = now
	took()
	Train.whistle(train :: Train.Engine, player.UserId)
	local sign = bird :: Model
	sign:SetAttribute("Whistle", (sign:GetAttribute("Whistle") or 0) + 1)
	CreatureService.Noise("Clatter", body.Position, Train.Row.loud)
	return true
end

local function drive(now: number)
	local dt = math.clamp(now - rolledAt, 0, 0.2)
	rolledAt = now
	local body = bird and bird.PrimaryPart
	if not body or delivered then
		return
	end
	local mine = bird :: Model
	local prompt = body:FindFirstChild("Catch") :: ProximityPrompt?
	if not ObjectiveService.Catchable() then
		return
	end
	if prompt then
		prompt.Enabled, prompt.ActionText, prompt.HoldDuration = true, "Whistle", 0
	end
	local engine = train :: Train.Engine
	local x, z = toMap(mine:GetPivot().Position)
	if (x - engine.x) ^ 2 + (z - engine.z) ^ 2 > 16 then -- something else moved it
		engine.x, engine.z, engine.follow = x, z, nil
	end
	local event: string? = nil
	local leader = engine.follow and Players:GetPlayerByUserId(engine.follow)
	local root = leader and Body.root(leader)
	if root then
		local tx, tz = toMap(root.Position)
		if Grid.Storey(tz) ~= Grid.Storey(engine.z) then -- they whistle from another storey: straight at the nearest stairs
			local exit = ground.exit(engine, { x = tx, z = tz })
			if exit then
				tx, tz = exit.x, exit.z
			end
		end
		event = Train.step(engine, ground, tx, tz, dt)
	else
		engine.follow = nil -- gone, or lying down
	end
	local look = CreatureService.Look()
	if look then
		look.mind.x, look.mind.z, look.mind.high = engine.x, engine.z, 0
	end
	local way = CapsuleService.Threshold:VectorToWorldSpace(Vector3.new(-engine.dx, 0, engine.dz))
	mine:PivotTo(CFrame.lookAlong(map.place(Vector3.new(engine.x, 1.5, engine.z)).Position, way))
	mine:SetAttribute("Mode", if engine.follow then "Run" else "Tired")
	if event == "Bump" then
		mine:SetAttribute("Bump", (mine:GetAttribute("Bump") or 0) + 1)
		CreatureService.Noise("Clatter", body.Position, Train.Row.bump)
	elseif event == "Inside" then
		deliver()
	end
end

-- Somebody holds out an empty hand, and it comes along.
local function lead(player: Player): boolean
	local now = workspace:GetServerTimeNow()
	local root, body = Body.root(player), bird and bird.PrimaryPart
	if Depth.Locked() or delivered or not ObjectiveService.Catchable() or not ContractService.IsOpen() or now >= round.deadline
		or not root or not body or not Body.near(player, body.Position, Tricks.List.Unicorn.reach) or leader == player.UserId then
		return false
	end
	if not Toys.trusts(player:GetAttribute("Carrying") ~= nil or StorageService.Held(player) ~= nil, player:GetAttribute("Gait") == "Sprint") then
		StateService.Tell(player, "Shy")
		return false
	end
	took()
	leader, leaderBody = player.UserId, player.Character
	local x, z = toMap((bird :: Model):GetPivot().Position)
	led, marked = Toys.led(x, z), { x = x, z = z }
	CreatureService.Confine()
	return true
end

-- The egg has hatched: the chick follows whoever carried it, on its own two feet.
function ContractService.Hatch(player: Player)
	if not pace or carrier ~= player or not bird then
		return
	end
	CareService.Say("Itself")
	place(nil, (Body.root(player) :: BasePart).CFrame * CFrame.new(0, 0, 3))
	local x, z = toMap((bird :: Model):GetPivot().Position)
	led, leader, leaderBody = Toys.led(x, z), player.UserId, player.Character
	CreatureService.Confine()
	local prompt = bird.PrimaryPart and bird.PrimaryPart:FindFirstChild("Catch") :: ProximityPrompt?
	if prompt then
		prompt.Enabled = false
	end
end

-- The third crack: a new egg waits in the furthest nest.
function ContractService.Relay()
	if not bird or delivered then
		return
	end
	CareService.Say("Itself")
	local nest = Toys.furthest(map.plan.loot) or map.plan.chicken
	place(nil, map.place(Vector3.new(nest.x, 0, nest.z)))
end

local function walk(now: number)
	local dt = math.clamp(now - rolledAt, 0, 0.2)
	rolledAt = now
	local mine, body = bird, bird and bird.PrimaryPart
	if not mine or not body or delivered then
		return
	end
	if car then
		if carrier or not ObjectiveService.Catchable() then
			if mine:GetAttribute("Racing") ~= nil then -- only what it confined itself: until it can be caught it belongs to the task, which moves it
				CreatureService.Unconfine()
				mine:SetAttribute("Racing", nil)
			end
			return
		end
		CreatureService.Confine()
		local x, z = toMap(mine:GetPivot().Position)
		if (x - car.x) ^ 2 + (z - car.z) ^ 2 > 9 then -- it was carried somewhere, so it takes up a lap from there
			car.lap = Toys.route(pace :: Grid.Floor, { x = x, z = z }, map.plan.loot)
			Toys.place(car, x, z)
		end
		local blockers = {}
		for _, player in Players:GetPlayers() do
			local root = Body.root(player)
			if root and not CapsuleService.Contains(root.Position) then
				local px, pz = toMap(root.Position)
				table.insert(blockers, { x = px, z = pz })
			end
		end
		for _, lying in StorageService.Lying() do
			if lying.heavy then
				local lx, lz = toMap(lying.position)
				table.insert(blockers, { x = lx, z = lz })
			end
		end
		local event = Toys.drive(car, blockers, now, dt)
		if event == "Honk" or event == "Turn" or event == "Dizzy" then
			mine:SetAttribute("Honks", (mine:GetAttribute("Honks") or 0) + 1)
			CreatureService.Noise("Clatter", body.Position, 40)
		end
		local ahead = car.lap[car.at] or car
		local way = Vector3.new(ahead.x - car.x, 0, ahead.z - car.z)
		way = if way.Magnitude > 0.1 then CapsuleService.Threshold:VectorToWorldSpace(Vector3.new(-way.X, 0, way.Z).Unit) else mine:GetPivot().LookVector
		mine:PivotTo(CFrame.lookAlong(map.place(Vector3.new(car.x, 1.5, car.z)).Position, way))
		mine:SetAttribute("Racing", car.stopped == 0)
		mine:SetAttribute("Mode", if car.stopped == 0 then "Run" else "Tired")
		local look = CreatureService.Look()
		if look then
			look.mind.x, look.mind.z = car.x, car.z
		end
		return
	end
	if not led or carrier then
		return
	end
	local row = Tricks.List[sheet.spec.target]
	local player = leader and Players:GetPlayerByUserId(leader)
	local root = player and Body.root(player)
	local humanoid = player and Body.humanoid(player)
	if player and not Toys.same(leaderBody, player.Character, humanoid and humanoid.Health) then
		leader, root = nil, nil -- reset or knocked out: a new body in the capsule brings nothing home
	end
	-- The unicorn lets go of whoever runs or picks something up. A chick does not mind.
	if habit() == "Trust" and (not player or not root or player:GetAttribute("Gait") == "Sprint" or player:GetAttribute("Carrying") or StorageService.Held(player) ~= nil) then
		if player then
			StateService.Tell(player, "Shy")
		end
		led, leader = nil, nil
		mine:SetAttribute("Led", nil)
		CreatureService.Unconfine()
		return
	elseif not player or not root then -- the chick waits until somebody comes close
		mine:SetAttribute("Led", nil)
		for _, other in Players:GetPlayers() do
			local near = Body.root(other)
			if near and (near.Position - body.Position).Magnitude < 10 then
				leader, leaderBody = other.UserId, other.Character
				break
			end
		end
		return
	end
	local tx, tz = toMap(root.Position)
	local bx, bz = led.x, led.z
	Toys.home(led, pace :: Grid.Floor, { x = tx, z = tz }, row.pace, now, dt)
	local dx, dz = led.x - bx, led.z - bz
	local moved = math.sqrt(dx * dx + dz * dz)
	local way = if moved > 0.02 then CapsuleService.Threshold:VectorToWorldSpace(Vector3.new(-dx, 0, dz).Unit) else mine:GetPivot().LookVector
	local at = map.place(Vector3.new(led.x, 1.5, led.z)).Position
	mine:PivotTo(CFrame.lookAlong(at, way))
	mine:SetAttribute("Led", true)
	mine:SetAttribute("Mode", if moved > 0.02 then "Trot" else "Idle")
	local look = CreatureService.Look()
	if look then
		look.mind.x, look.mind.z = led.x, led.z
	end
	if habit() == "Trust" then
		if (led.x - marked.x) ^ 2 + (led.z - marked.z) ^ 2 >= row.trail ^ 2 then
			marked = { x = led.x, z = led.z }
			TrickService.Trail(led.x, led.z)
		end
		if now >= calls and moved > 0.02 then -- the monsters find the way too
			calls = now + row.calls
			CreatureService.Noise("Clatter", at, row.loud)
		end
	end
	if CapsuleService.Contains(at) then
		deliver()
	end
end

function ContractService.Catch(player: Player): boolean
	if habit() == "Trust" and pace then
		return lead(player)
	elseif car and not carrier and car.stopped <= 0 and not delivered then
		StateService.Tell(player, "TooFast")
		return false
	end
	if train then
		return ContractService.Whistle(player)
	elseif ball then
		return ContractService.Kick(player)
	end
	local now = workspace:GetServerTimeNow()
	local body = bird and bird.PrimaryPart
	if Depth.Locked() or not ObjectiveService.Catchable() or not ContractService.IsOpen() or now >= round.deadline or carrier or delivered or not body or not Body.near(player, body.Position, 11) then
		return false
	elseif Body.full(player) or player:GetAttribute("Carrying") then
		StateService.Tell(player, "ArmsFull")
		return false
	end
	if PairService.Refuses(player) then
		return false
	end
	local own = TaleService.Catch(player)
	if own ~= nil then
		return own
	end
	if round.phase == "search" then
		if not TrickService.Grab(player) then -- not that easily
			return false
		end
		Contract.step(round, now, "catch", true)
		CreatureService.Caught()
		for _, other in if ObjectiveService.Id() == "Catch" then Players:GetPlayers() else {} do -- the other tasks said it when they were done
			StateService.Tell(other, "JobDone")
		end
	elseif not TrickService.Lift(player) then
		StateService.Tell(player, TrickService.Why(player))
		return false
	end
	place(player)
	return true
end

-- "Loose", "Carried", "Floor" or "Aboard".
function ContractService.Target(): string
	return if delivered then "Aboard" elseif carrier then "Carried" elseif round and round.phase == "returning" then "Floor" else "Loose"
end

-- What the problems do to whoever lives there.
local function twists(list: { string }): any
	local function on(id: string): boolean
		return table.find(list, id) ~= nil
	end
	return { slick = on("Slippery"), dark = on("Blackout"), echo = on("Echoes"), rage = on("Rage"), double = on("Double"), pace = Problems.factor(list, "beasts"), sight = Problems.factor(list, "sight"), loud = Problems.factor(list, "loud", map and map.id) }
end

-- Builds everything while the doors are still shut.
-- Spots of this map that something has already, so that no side job comes there.
local function busy(): { { x: number, z: number } }
	local list = ObjectiveService.Spots()
	for _, find in map.plan.finds or {} do
		table.insert(list, { x = find.x, z = find.z })
	end
	local laid = TrapService.Look()
	for _, trap in if laid then laid.traps else {} do
		table.insert(list, { x = trap.x, z = trap.z })
	end
	return list
end

-- How long a ball rolls on.
local function drag(): number
	return (if has("Slippery") then 0.4 else 1) * (if has("LowGravity") then 0.6 else 1)
end

-- What moves the thing when it is a ball, a train, a car or something with a story of its own. task: see TaleService.Load.
local function habits(task: string?)
	if (habit() == "Ball" or habit() == "Follow") and map.calm then
		local floor = Grid.new(map.layout, map.plan, RollingRow.Body)
		SmashService.Watch(floor, RollingRow.Body)
		ground = {
			drag = drag(),
			height = map.plan.height,
			open = function(x: number, z: number): boolean
				if z < 0 then -- between the map and the room there is only the doorway
					return z > -Capsules.Room.Wall - 2 and math.abs(x) <= Capsules.Room.Door.X / 2 - 1.5
				end
				return Grid.open(floor, x, z) or Grid.through(floor, x, z) ~= nil
			end,
			through = function(x: number, z: number): number?
				return Grid.through(floor, x, z)
			end,
			exit = function(from: Grid.Point, to: Grid.Point): Grid.Point?
				return Grid.exit(floor, from, to)
			end,
			inside = function(x: number, z: number): boolean
				return CapsuleService.Contains(map.place(Vector3.new(x, 1.5, z)).Position)
			end,
			way = function(x: number, z: number): boolean
				return Grid.path(floor, { x = x, z = z }, { x = 0, z = 2 }) ~= nil
			end,
		}
		if habit() == "Follow" then
			train = Train.new(0, -1000) -- nowhere yet, like the ball
		else
			ball = Rolling.new(0, -1000) -- nowhere yet, so that the first kick takes it from where it lies
		end
	end
	if (habit() == "Race" or habit() == "Trust" or habit() == "Shell") and map.calm then
		local floor = Grid.new(map.layout, map.plan, RollingRow.Body)
		SmashService.Watch(floor, RollingRow.Body)
		pace = floor
		if habit() == "Race" then
			local x, z = toMap((bird :: Model):GetPivot().Position)
			car = Toys.car(Toys.route(floor, { x = x, z = z }, map.plan.loot))
			Toys.place(car :: Toys.Car, x, z)
		end
	end
	if (habit() == "Podium" or habit() == "Slow" or habit() == "Cross" or habit() == "Key") and map.calm then
		local floor = Grid.new(map.layout, map.plan, RollingRow.Body)
		SmashService.Watch(floor, RollingRow.Body)
		TaleService.Load(map, sheet.spec.target, bird :: Model, sheet.seed, floor, task)
	end
end

-- The button on the thing.
local function button(): (ProximityPrompt, BasePart?)
	local body = (bird :: Model).PrimaryPart
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "Catch"
	prompt.ObjectText, prompt.ActionText = RunText.name(sheet.spec.target), sheet.spec.objective
	prompt.MaxActivationDistance, prompt.HoldDuration, prompt.RequiresLineOfSight = 8, 0.35, false
	prompt.Parent = body
	prompt.Triggered:Connect(ContractService.Catch)
	return prompt, body
end

function ContractService.Load(newSheet: any)
	ContractService.Unload()
	sheet = newSheet
	local random = Random.new(sheet.seed)
	local big = sheet.quickTime ~= nil or workspace:GetAttribute("BigShop") ~= false -- false brings back the first shop, which stays playable
	if not big then -- the first shop is the only place without a generator
		sheet.spec.location = "Supermarket"
	end
	local maps = script.Parent.Parent.Maps
	local extra = sheet.extra -- a contract that only the Extras know: nothing of ours gets mixed into it
	local first = sheet.training == true -- the training: the thing to catch, some loot and one monster, see Training
	if extra or first then
		StateService.Set("DepthReport", nil)
	end
	RunText.Other = extra and extra.names
	local builder = if sheet.spec.location ~= "Supermarket" then maps.Rooms elseif big then maps.BigShop else maps.Supermarket
	-- Something this strong comes through the ceiling, so its building has the ground floor only.
	local beast = sheet.monster
	local tall = workspace:GetAttribute("DevGiant") ~= nil
		or beast ~= nil and (beast.form == "Outside" or Sizes.power((Fit.Rows.Monsters[beast.id] or {} :: any).power or 2, beast.size) >= 4)
	local own = if sheet.story then StoryService.Build(CapsuleService.Threshold, sheet) elseif extra then Extras.call("Run", "Build", CapsuleService.Threshold, sheet) else nil -- a place of their own, as Maps/Supermarket returns one
	map = if type(own) == "table" and own.folder and own.place and own.loot and own.objective then own else (require :: any)(builder).Build(CapsuleService.Threshold, sheet.seed, { lamps = RunConfig.depth(sheet.depth).lamps, sealed = has("LowGravity"), slick = has("Slippery"), finds = if extra or first then nil else FindService.Roll(sheet), flat = tall, land = extra and extra.land }, sheet.spec.location)
	if not map.seconds and sheet.spec.target ~= "Duck" then -- the first shop only has birds
		sheet.spec = table.clone(sheet.spec)
		sheet.spec.target = "Chicken"
	end
	if map.seconds then -- a bigger map needs a longer clock, with the same cuts
		sheet.share = sheet.share or (if sheet.quickTime then 1 else sheet.seconds / RunConfig.ContractTime)
		sheet.seconds, sheet.big, sheet.threats = math.floor(Places.time(sheet.spec.location, map.seconds, if tall then 1 else nil) * sheet.share + 0.5), true, 1
		sheet.spec = table.clone(sheet.spec)
		sheet.spec.target = if CreatureService.Knows(sheet.spec.target) then sheet.spec.target else "Chicken"
	end
	if first then
		TrainingService.Plan(map, sheet)
	end
	ObjectiveService.Plan(map, sheet)
	local giant = workspace:GetAttribute("DevGiant")
	if giant and RunService:IsStudio() then -- testing: a monster of this size, as a share of the real one. Too big ones stay outside.
		local real = Fit.Rows.Monsters.Dinosaur
		local form, scale = Fit.size(Fit.Rows.Places[sheet.spec.location], { high = real.high * giant, wide = real.wide * giant, least = 0.5, needs = real.needs, outside = "Roof" })
		sheet.monster = { id = if form == "Outside" or not form then "Kaiju" else "Dinosaur", form = form or "Outside", scale = scale * giant }
	end
	for _, twist in { "Slippery", "Blackout" } do -- clients do the sliding and the darkness, see SlipController and MoodController
		map.folder:SetAttribute(twist, has(twist))
	end
	map.dusk = map.folder:GetAttribute("Dark") -- as it is without the problem
	if has("Blackout") then
		map.folder:SetAttribute("Dark", true)
	end
	for _, player in Players:GetPlayers() do
		player:SetAttribute("TorchOff", nil)
		player:SetAttribute("SlowUntil", nil)
	end
	map.folder:SetAttribute("Turn", CapsuleService.Threshold) -- clients need it to place threats
	if not sheet.story and not first then
		Extras.call("Run", "Map", map, sheet)
	end
	map.folder.Parent = workspace

	local kinds, total = {}, 0
	local odds: { [string]: number } = {}
	for kind, look in RunConfig.Loot do
		if look.odds ~= 0 and not (first and look.heavy) then
			odds[kind] = look.odds
		end
	end
	if extra and extra.items and #extra.items > 0 then
		odds = {}
		for _, kind in extra.items do
			odds[kind] = 1
		end
	end
	for kind, share in odds do
		table.insert(kinds, kind)
		total += share
	end
	table.sort(kinds)
	local spots = {}
	for _, spot in map.loot do
		if not ObjectiveService.Taken(spot.X, spot.Z) then
			table.insert(spots, spot)
		end
	end
	local high = table.clone(map.upper or {}) -- spots on the upper floors of a house, worth the way up
	local most = math.min(math.floor(sheet.loot * (map.lootShare or 1)), #spots + #high)
	if not extra and not first then
		Guard.run("Plan Depth", Depth.Plan, map, sheet)
	end
	if sheet.quickTime then sheet.seconds = sheet.quickTime end
	for _ = 1, most do
		local pool = if #high > 0 and (#spots == 0 or random:NextNumber() < 0.4) then high else spots
		local at = table.remove(pool, random:NextInteger(1, #pool)) :: Vector3
		local roll, pick = random:NextNumber(0, total), kinds[1]
		for _, kind in kinds do
			roll -= odds[kind]
			if roll <= 0 then
				pick = kind
				break
			end
		end
		StorageService.Spawn(pick, math.floor(RunConfig.Loot[pick].value * RunConfig.depth(sheet.depth).reward * (if map.worth then map.worth(at) else 1) + 0.5), map.place(Vector3.new(at.X, math.max(0, at.Y - 1.1) + LootArt.height(pick) / 2 - 0.05, at.Z)) * CFrame.Angles(0, random:NextNumber(0, 6.28), 0), nil, first)
	end

	Floor.Deck = map.deck
	StrikeService.Load(map)
	if not extra and not first then
		SurpriseService.Load(map, sheet, if #spots > 0 then spots else map.loot)
	end
	ProblemService.Load(map, sheet, map.loot)

	if map.calm then
		SmashService.Load(map, sheet.seed)
		bird = CreatureService.Load(map, sheet.seed, sheet.depth, twists(sheet.twists), if first or (sheet.story and not sheet.monster) then { id = "Dinosaur", form = "Outside", scale = 1 } else sheet.monster, sheet.spec.target, sheet.size)
		for i, id in if workspace:GetAttribute("DevDinosaur") == "Off" then {} else sheet.company or {} do -- whoever else came along
			CreatureService.Bring({ id = id, form = "Whole", scale = 1 }, sheet.seed + 97 * i, true)
		end
		CurseService.Load(map, sheet.monster, Random.new(sheet.seed + 77))
		ShiftService.Load(map, sheet.seed)
		map.depth = sheet.depth
		if not first and (not extra or extra.place) then
			PlaceService.Load(map, sheet.spec.location, sheet.seed, RunConfig.depth(sheet.depth).reward)
		end
		PyramidService.Load(map, sheet.seed, RunConfig.depth(sheet.depth).reward)
		if not extra and not first then
			FindService.Load(map, sheet)
		end
		GiantService.Load(map, sheet)
		map.folder:SetAttribute("Echoes", has("Echoes"))
	else
		bird = makeBird(map.place(map.objective[random:NextInteger(1, #map.objective)]))
	end
	habits(sheet.task)
	local prompt, body = button();
	(bird :: Model).Parent = map.folder
	CareService.Load(sheet)
	if sheet.task ~= "Catch" then
		prompt.Enabled, prompt.ActionText = false, "Pick up"
		ObjectiveService.Load(bird :: Model)
	end
	if ball or train then -- it has no legs of its own: it is kicked, or it follows
		CreatureService.Confine()
	end
	if map.calm and map.plan and not extra and not first then
		local spots = ObjectiveService.Spots()
		local around = if Toughness.of(sheet.spec.target).far then table.move(spots, 1, math.min(#spots, 8), 1, {}) else nil
		local x, z = toMap(body and (body :: BasePart).Position or Vector3.zero)
		table.insert(spots, { x = x, z = z })
		for _, spot in Depth.Spots() do
			table.insert(spots, spot)
		end
		TrapService.Load(map, sheet, spots, around)
	end
	if not (extra and (extra.free or extra.lasting)) then
		Guard.run("Rack", RackService.Load, sheet.task) -- a contract without its tools can still be done
	end
	Guard.run("Gear", GearService.Load, map)
	if sheet.story then
		StoryService.Load(map, sheet, bird)
		return
	elseif extra then
		Extras.call("Run", "Load", map, sheet, bird)
		return
	elseif first then
		TrainingService.Load(map, sheet, bird :: Model)
		return
	end
	Depth.Build(bird :: Model, prompt, function()
		if map.calm and (sheet.task == "Catch" or TrickService.Anytime(sheet.spec.target)) then -- most tricks are all about being caught
			TrickService.Load(map, sheet.spec.target, bird :: Model, sheet.seed, sheet.depth)
		end
	end, if map.plan then busy() else {})
	Extras.call("Run", "Load", map, sheet, bird)
	RewriteService.Load(map, sheet)
	if map.calm then
		Guard.run("Pair", PairService.Load, map, sheet, bird)
	end

	if map.calm then
		return
	end
	if sheet.spec.hazard == "Microwave" then
		addThreat("Microwave", { axis = "X", from = -31, to = 31, period = 3.9, lane = 25 })
	end
	local trolleys = { { lane = 5, offset = 0 }, { lane = -5, offset = 0.5 }, { lane = 0, offset = 0.25 } }
	for index = 1, math.min((if has("Double") then math.max(2, sheet.threats * 2) else sheet.threats) - #threats, #trolleys) do
		addThreat("Trolley", { axis = "Z", from = 12, to = 58, period = 6, lane = trolleys[index].lane, offset = trolleys[index].offset })
	end
end

-- Low gravity needs stronger legs too, because Roblox keeps the jump height the same.
function ContractService.Prepare(player: Player)
	local humanoid = Body.humanoid(player)
	if humanoid then
		humanoid.UseJumpPower = false
		Body.jump(humanoid, if round then jump() else 7.2)
	end
	ProblemService.Prepare(player)
end

-- The red pen wrote another problem. list: those that go on right now. Gravity, legs and the ball follow.
function ContractService.Weigh(list: { string })
	going = list
	workspace.Gravity = if has("LowGravity") then RunConfig.LowGravity else normalGravity
	if ground then
		ground.drag = drag()
	end
	for _, player in Players:GetPlayers() do
		local humanoid = Body.humanoid(player)
		local lifted = player:GetAttribute("Balloon") == true
		Guard.run("Prepare", ContractService.Prepare, player)
		if lifted and humanoid then
			Body.jump(humanoid, Lifting.jump(jump(), map and map.float))
		end
	end
end

-- The red pen wrote another thing, and the sheet says already what it is. It is right where the old one was, in nobody's arms.
function ContractService.Become(seed: number)
	local open_ = ObjectiveService.Catchable()
	TaleService.Clear()
	TrickService.Clear()
	StrikeService.Clear("Target")
	ball, ground, train, car, pace, led, leader, leaderBody = nil, nil, nil, nil, nil, nil, nil, nil
	arms = Toughness.arms()
	table.clear(kicked)
	table.clear(whistled)
	for _, player in Players:GetPlayers() do -- the lucky block made them lighter
		if player:GetAttribute("Balloon") then
			lift(player, false)
		end
	end
	if not ObjectiveService.Owns() then
		CreatureService.Unconfine()
	end
	bird = CreatureService.Become(sheet.spec.target, sheet.size or 1, seed) or bird
	local task = if round.phase == "returning" then "Done" else sheet.task -- its race or its cross is over before it began
	habits(task)
	local prompt = button()
	if sheet.task ~= "Catch" or round.phase == "returning" then
		prompt.Enabled, prompt.ActionText = open_, "Pick up"
	end
	ObjectiveService.Become(bird :: Model)
	if ball or train then
		CreatureService.Confine()
	end
	CareService.Load(sheet)
	if (sheet.task or "Catch") == "Catch" or TrickService.Anytime(sheet.spec.target) then
		TrickService.Load(map, sheet.spec.target, bird :: Model, seed, sheet.depth)
	end
end

-- The red pen is done with the sheet.
function ContractService.Rewritten(now: number)
	PairService.Rewritten(sheet, map, bird, now, RewriteService.Ready)
end

function ContractService.Open(now: number)
	round = Contract.begin(sheet.spec, now, sheet.seconds)
	if sheet.limit then round.limit = now + sheet.limit end
	if map then
		map.folder:SetAttribute("Lasts", sheet.seconds) -- the tower clock of the city goes once around in this time
	end
	Guard.run("Start Depth", Depth.Open, now, round.deadline)
	Guard.run("Start GearService", GearService.Open, ContractService.EndsAt)
	Guard.run("Start LootLifeService", LootLifeService.Open, map)
	Guard.run("Start ObjectiveService", ObjectiveService.Open, round.deadline)
	Guard.run("Start CreatureService", CreatureService.Open)
	Guard.run("Start ShiftService", ShiftService.Open, now)
	Guard.run("Start PlaceService", PlaceService.Open, now, round.deadline - now)
	Guard.run("Start PyramidService", PyramidService.Open, now)
	Guard.run("Start FindService", FindService.Open, round.deadline)
	Guard.run("Start SurpriseService", SurpriseService.Open, now, sheet.seconds)
	Guard.run("Start GiantService", GiantService.Open, now)
	Guard.run("Start ProblemService", ProblemService.Open, now)
	Guard.run("Start CompassService", CompassService.Open, now)
	if sheet.story then
		Guard.run("Start StoryService", StoryService.Open, now)
	elseif not sheet.training then
		Extras.call("Run", "Open", now, round.deadline)
	end
	if sheet.extra and sheet.extra.free then -- nothing has to be done, so LEAVE works from the start
		Contract.step(round, now, "catch", true)
		delivered = true
	end
	talkAt, rolledAt = now + 4, now
	table.clear(hitAt)
	if has("LowGravity") then
		workspace.Gravity = RunConfig.LowGravity
	end
	for _, player in Players:GetPlayers() do
		Guard.run("Prepare", ContractService.Prepare, player)
	end
end

-- More time, for everything that looks at the clock. Not once somebody has pulled the lever to leave.
function ContractService.Extend(seconds: number)
	if not ContractService.IsOpen() or round.leaveAt then
		return
	end
	if round.limit then seconds = math.min(seconds, round.limit - round.deadline) end
	round.deadline += seconds
	Depth.Extend(seconds)
	ObjectiveService.Extend(seconds)
	FindService.Extend(seconds)
end

function ContractService.IsOpen(): boolean
	return round ~= nil and (round.phase == "search" or round.phase == "returning")
end

-- In the big shop nobody wakes up during a contract. Teammates carry each other.
function ContractService.Rescues(): boolean
	return map ~= nil and map.calm == true
end

function ContractService.Phase(): string?
	return if round then round.phase else nil
end

-- When the doors shut: the clock, or an earlier departure.
function ContractService.EndsAt(): (number, boolean)
	return math.min(round.deadline, round.leaveAt or math.huge), round.leaveAt ~= nil
end

local function count(crew: { Player }): { alive: number, aboard: number, delivered: boolean }
	local result = { alive = 0, aboard = 0, delivered = delivered }
	for _, player in crew do
		local root = Body.root(player)
		if root then
			local inside = CapsuleService.Contains(root.Position)
			last[player.UserId] = { at = root.CFrame, inside = inside }
			result.alive += 1
			result.aboard += if inside then 1 else 0
		end
	end
	return result
end

function ContractService.LastSeen(userId: number): { at: CFrame, inside: boolean }?
	return last[userId]
end

-- The lucky block takes some of somebody's weight for a while.
local function light(player: Player, on: boolean)
	if player ~= carrier or habit() ~= "Lifts" then
		lift(player, on)
	end
end

-- The next star.
local function fell(spot: { x: number, z: number })
	if delivered or carrier or not bird then
		return
	end
	bird:PivotTo(map.place(Vector3.new(spot.x, 1.5, spot.z)))
	local look = CreatureService.Look()
	if look then
		look.mind.x, look.mind.z = spot.x, spot.z
	end
end

local function hit(player: Player, now: number)
	hitAt[player] = now
	local root, humanoid = Body.root(player), Body.humanoid(player)
	if not root or not humanoid or GearService.Takes(player, nil) then
		return
	end
	popped(player) -- before anybody is moved
	local dropped = StorageService.Lose(player.UserId, root.CFrame, player:GetAttribute("Slot") or 0)
	Depth.Hurt(player)
	GearService.Damage(player, humanoid, pain(RunConfig.HitDamage))
	if humanoid.Health > 0 then
		local back = if round.phase == "search" then map.setback.near else map.setback.far
		local character = player.Character :: Model
		Body.unseat(character)
		character:PivotTo(map.place(back))
		StateService.Tell(player, if dropped then "HitDropped" else "Hit")
	end
end

-- A creature got somebody. It costs health and nothing else, except that a charge also throws you.
local function strike(player: Player, how: string, away: Vector3, share: number?, catch: boolean?) -- share: how much of the damage, from the monster's size
	if player:GetAttribute("Promoted") then return end
	local now = workspace:GetServerTimeNow()
	local root, humanoid = Body.root(player), Body.humanoid(player)
	if player:GetAttribute("LunchBy") or not ContractService.IsOpen() or not root or not humanoid or now - (hitAt[player] or 0) < RunConfig.HitRest or CapsuleService.Contains(root.Position) or CurseService.Safe(player) or PairService.Spares(player, how) then
		return
	end
	local hurts = Kinds.Hurts[how]
	if hurts[1] > 0 and GearService.Takes(player, away) then
		hitAt[player] = now
		return
	elseif hurts[1] > 0 and TrickService.Braces(player) then -- the teddy takes it
		hitAt[player] = now
		StateService.Tell(player, "Braver")
		return
	end
	if hurts[1] > 0 then -- a howl is only a howl
		hitAt[player] = now
		Depth.Hurt(player)
		GearService.Damage(player, humanoid, if catch then humanoid.Health else pain(hurts[1] * (share or 1)))
	end
	if hurts.slow then
		player:SetAttribute("SlowUntil", now + hurts.slow)
	end
	if hurts[1] > 0 or hurts.slow then
		popped(player)
	end
	if humanoid.Health > 0 then
		StateService.Tell(player, if CurseService.Spares(player, how) then "LetGo" else how, away)
		CurseService.Struck(player, how)
	end
	if sheet.story then
		StoryService.Struck(player, how)
	else
		Extras.call("Run", "Struck", player, how)
	end
end

ContractService.ShiftStrike = strike

local Stop = require(script.Parent.Parent.LunchClock)
Stop.watch(function(inside, clock)
	local caught = {}
	for _, threat in threats do
		if map and inside(map.place(Threats.at(threat.path, clock)).Position) then
			threat.path.paused = clock
			Threats.write(threat.path, threat.part)
			table.insert(caught, threat)
		end
	end
	return function(dt)
		for _, threat in caught do
			local path = threat.path
			path.paused = nil
			path.offset -= dt / path.period
			path.lureAt += dt
			threat.part:SetAttribute("paused", nil)
			Threats.write(path, threat.part)
		end
	end
end)

local function dangers(crew: { Player }, now: number)
	for _, player in crew do
		local root = Body.root(player)
		if root and now - (hitAt[player] or 0) >= RunConfig.HitRest and not CapsuleService.Contains(root.Position) then
			for _, threat in threats do
				local at = map.place(Threats.at(threat.path, now) + Vector3.yAxis * 2).Position
				if not threat.path.paused and (root.Position - at).Magnitude < threat.reach then
					hit(player, now)
					break
				end
			end
		end
	end
end

-- Gives away whoever is closest to the bird, or carrying it. Threats drift toward that spot for a moment.
local function chatter(crew: { Player }, now: number)
	if now < talkAt then
		return
	end
	talkAt = now + RunConfig.TalkEvery
	local from = (bird :: Model):GetPivot().Position
	local best: BasePart?, near = nil, math.huge
	for _, player in crew do
		local root = Body.root(player)
		if root and not player:GetAttribute("AwayTill") and not CapsuleService.Contains(root.Position) and (root.Position - from).Magnitude < near then
			best, near = root, (root.Position - from).Magnitude
		end
	end
	local lines = if best then RunText.Chatter.Lure else RunText.Chatter.Idle
	say(lines[math.random(#lines)])
	if not best then
		return
	end
	local flat = map.place(Vector3.zero):PointToObjectSpace(best.Position)
	for _, threat in threats do
		if threat.path.axis == "X" then
			Threats.lure(threat.path, math.clamp(flat.Z, 10, 78), now)
		else
			Threats.lure(threat.path, math.clamp(-flat.X, -35, 35), now)
		end
		Threats.write(threat.path, threat.part)
		local path, part = threat.path, threat.part
		task.delay(4, function()
			if part.Parent then
				Threats.lure(path, path.home, workspace:GetServerTimeNow())
				Threats.write(path, part)
			end
		end)
	end
end

-- A hard thing wriggles in the same arms, and gets down unless it is handed on or they stand still, see Toughness.
local function wriggle(now: number)
	local dt = math.clamp(now - held, 0, 0.3)
	held = now
	local mine, holder = bird, carrier
	local root = holder and Body.root(holder)
	local own = Toughness.Own[habit() or ""]
	if not root or own or CapsuleService.Contains(root.Position) then
		holder = nil
	end
	local still = root ~= nil and (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude < Toughness.Still
	local event = Toughness.hold(arms, Toughness.of(sheet.spec.target), holder, still, dt)
	if mine then
		mine:SetAttribute("Wriggle", arms.wriggles or nil)
	end
	if event == "Wriggle" then
		StateService.Tell(holder :: Player, "Wriggling")
	elseif event == "Settle" then
		StateService.Tell(holder :: Player, "Settled")
	elseif event == "Jump" then
		CareService.Say("Itself")
		place(nil, (root :: BasePart).CFrame * CFrame.new(0, 0, -2))
		StateService.Tell(holder :: Player, "JumpedDown")
	end
end

-- Whoever carries it is down, gone or aboard.
local function bring(crew: { Player })
	if carrier then
		local root, humanoid = Body.root(carrier), Body.humanoid(carrier)
		if not root then -- down or gone: it stays where they were
			if habit() == "Lifts" then
				pop()
			else
				place(nil, last[carrier.UserId].at)
				for _, player in crew do
					StateService.Tell(player, "TargetDown")
				end
			end
		elseif CapsuleService.Contains(root.Position) then
			if TaleService.Ready() then -- a map is not a treasure yet
				deliver()
			end
		elseif habit() == "Lifts" and humanoid then
			if humanoid.Health < health then -- hurt by anything at all
				pop()
			end
			health = humanoid.Health
		end
	end
end

-- Returns "won", "missed" or "wiped" once, when the doors shut.
function ContractService.Step(crew: { Player }, now: number): string?
	if not ContractService.IsOpen() then
		return nil
	end
	Guard.run("Dangers", dangers, crew, now)
	Guard.run("Bring", bring, crew)
	if ball then
		Guard.run("Ball", roll, crew, now)
	elseif train then
		Guard.run("Train", drive, now)
	elseif pace then
		Guard.run("Pace", walk, now)
	end
	if map.calm and not delivered then
		Guard.run("Tale", TaleService.Step, now, carrier, ObjectiveService.Catchable())
	end
	if has("Echoes") and not map.calm then
		Guard.run("Echoes", chatter, crew, now)
	end
	local ended = Guard.run("Objective", ObjectiveService.Step, now)
	if ended == "Home" then -- done out there, and nothing has to be carried
		Contract.step(round, now, "catch", true)
		delivered = true
		if ObjectiveService.Id() == "Escort" then -- it came aboard on its own feet
			Guard.run("Escort", function()
				CreatureService.Caught()
				place(nil)
			end)
		end
	elseif ended == "Carry" then
		local prompt = bird and bird.PrimaryPart and bird.PrimaryPart:FindFirstChild("Catch") :: ProximityPrompt?
		if prompt then
			prompt.Enabled = true
		end
	end
	Guard.run("Rack", RackService.Step, now)
	Guard.run("Depth", Depth.Step, now, ContractService.Target() ~= "Loose", bird :: Model)
	Guard.run("Smash", SmashService.Step, now)
	Guard.run("Shift", ShiftService.Step, now, ContractService.Target() ~= "Loose")
	Guard.run("Place", PlaceService.Step, now)
	Guard.run("Pyramid", PyramidService.Step, now)
	Guard.run("Find", FindService.Step, now)
	Guard.run("Surprise", SurpriseService.Step, now, ContractService.Target() ~= "Loose", round.leaveAt ~= nil)
	Guard.run("Giant", GiantService.Step, now)
	Guard.run("Gear", GearService.Step, now)
	Guard.run("LootLife", LootLifeService.Step, now)
	Guard.run("Trap", TrapService.Step, now)
	Guard.run("Wriggle", wriggle, now)
	Guard.run("Problem", ProblemService.Step, now)
	Guard.run("Rewrite", RewriteService.Step, now)
	Guard.run("Pair", PairService.Step, now, crew)
	if not Depth.Locked() then
		Guard.run("Trick", TrickService.Step, now, ContractService.Target(), carrier, ObjectiveService.Owns())
	end
	Guard.run("Care", CareService.Step, now, bird, if delivered then nil else carrier, ContractService.Target(), ObjectiveService.Catchable() and not Depth.Locked(), ContractService.Left(now), crew)
	Guard.run("Strike", StrikeService.Step, now)
	-- Only what may be caught or carried. While a task is being worked on ObjectiveService says itself where it goes on.
	local state, body = ContractService.Target(), bird and bird.PrimaryPart
	local wanted = not sheet.extra and ObjectiveService.Catchable() and (state == "Loose" or state == "Floor")
	Guard.run("Compass", CompassService.Step, crew, now, if wanted and body then body.Position else nil, state == "Floor" or ObjectiveService.Id() ~= "Catch", map and map.folder)
	Guard.run("Curse", CurseService.Step, now)
	local counted = count(crew)
	if sheet.story then -- no clock, and nobody loses. It is over when the chapter says so, or when they leave after it is done
		round.deadline = math.max(round.deadline, now + 600)
		local ended = Guard.run("Story", StoryService.Step, now)
		if ended == "won" then
			round.phase = "won"
			return "won"
		elseif counted.alive == 0 then
			return nil
		elseif round.leaveAt and now >= round.leaveAt and counted.aboard > 0 then
			StoryService.Win()
			return nil
		end
	end
	if sheet.training then -- nobody can fail here: whoever goes down gets up again, and the clock waits for them
		Guard.run("Training", TrainingService.Step, crew, now, ContractService.Target())
		if round.deadline - now < Training.Spare then
			ContractService.Extend(Training.More)
			round.deadline = math.max(round.deadline, now + Training.Spare)
		end
		if counted.alive == 0 then
			round.leaveAt = nil
			return nil
		end
	end
	if sheet.shift and counted.alive == 0 and now < round.deadline then
		round.leaveAt = nil
		return nil
	end
	if counted.alive == 0 and sheet.extra and sheet.extra.free then -- they wake up in the capsule
		return nil
	end
	local result = Contract.watch(round, now, counted)
	return if result == "search" or result == "returning" then nil else result
end

-- Something fell on somebody. The same short mercy as after a bite.
local function crush(player: Player, damage: number, why: string, away: Vector3?)
	local now = workspace:GetServerTimeNow()
	local humanoid = Body.humanoid(player)
	if not player:GetAttribute("LunchBy") and ContractService.IsOpen() and humanoid and not CurseService.Safe(player) and now - (hitAt[player] or 0) >= RunConfig.HitRest and not PairService.Spares(player, why) then
		hitAt[player] = now
		if TrickService.Shades(player, why) then
			StateService.Tell(player, "Shaded")
			return
		end
		if damage > 0 and GearService.Takes(player, away) then
			return
		elseif damage > 0 and TrickService.Braces(player) then
			StateService.Tell(player, "Braver")
			return
		end
		Depth.Hurt(player)
		GearService.Damage(player, humanoid, pain(damage))
		popped(player)
		local hurts = Kinds.Hurts[why]
		if hurts and hurts.slow then
			player:SetAttribute("SlowUntil", now + hurts.slow)
		end
		if humanoid.Health > 0 then
			StateService.Tell(player, if CurseService.Spares(player, why) then "LetGo" else why, away)
			CurseService.Struck(player, why)
		end
	end
end

-- The target itself did something to somebody.
local function trick(player: Player, damage: number, why: string, away: Vector3?): boolean
	local now, humanoid = workspace:GetServerTimeNow(), Body.humanoid(player)
	if player:GetAttribute("LunchBy") or not ContractService.IsOpen() or not humanoid or humanoid.Health <= 0 or CurseService.Safe(player) then
		return false
	end
	if now - (hitAt[player] or 0) >= RunConfig.HitRest then
		hitAt[player] = now
		if damage > 0 and GearService.Takes(player, away) then
			return true
		end
		Depth.Hurt(player)
		GearService.Damage(player, humanoid, math.min(damage, humanoid.Health - 1)) -- catching something never kills
		if damage > 0 then
			popped(player)
		end
	end
	StateService.Tell(player, why, away)
	return true
end

function ContractService.Start()
	StoryService.Home = function()
		Contract.step(round, workspace:GetServerTimeNow(), "catch", true)
		delivered = true
	end
	TaleService.Took = function(reason)
		if round and round.phase == "search" then
			Contract.step(round, workspace:GetServerTimeNow(), "catch", true)
			CreatureService.Caught()
			CreatureService.Held(false)
			for _, other in if reason then Players:GetPlayers() else {} do
				StateService.Tell(other, reason :: string)
			end
		end
	end
	TaleService.Deliver = deliver
	TaleService.Hold = function(player, at)
		if not player then
			CareService.Say("Itself")
		end
		place(player, at)
	end
	CreatureService.Hit = strike
	CreatureService.Golden = ProblemService.Golden
	CreatureService.Drop = function(player)
		if carrier == player then
			ContractService.PutDown(player)
		end
	end
	CreatureService.Strike = function(one, power, hunter)
		StrikeService.Add({
			hunter = hunter, kind = one.kind, x = one.x, z = one.z, toX = one.toX, toZ = one.toZ, radius = one.radius, lands = workspace:GetServerTimeNow() + one.wait,
			hurts = Kinds.Hurts[one.why][1] * (one.share or 1), why = one.why, power = power, lasts = one.lasts, fromX = one.fromX, fromZ = one.fromZ, thing = one.thing, gap = one.gap, half = one.half,
		})
	end
	RewriteService.Host = { Twists = twists, Weigh = ContractService.Weigh, Extend = ContractService.Extend, Left = ContractService.Left, Become = ContractService.Become }
	StateService.Look.OnServerEvent:Connect(CreatureService.Looks)
	CurseService.Drop = function(player)
		if not CarryService.PutDown(player) then
			ContractService.PutDown(player)
		end
	end
	StormService.Drop = CurseService.Drop
	require(script.Parent.ToolService).Snap = HugeService.Flash
	ObjectiveService.Snap = HugeService.Flash
	StormService.Hurt = function(player, hurts) -- a hard landing, which nobody dies from
		local humanoid = Body.humanoid(player)
		if ContractService.IsOpen() and humanoid then
			hitAt[player] = workspace:GetServerTimeNow()
			if GearService.Takes(player, nil) then
				return
			end
			Depth.Hurt(player)
			GearService.Damage(player, humanoid, Whirl.hurt(humanoid.Health, pain(hurts)))
			popped(player)
		end
	end
	StrikeService.Hit = function(player, damage, why, away)
		if not Depth.Blocked(why) then
			crush(player, damage, why, away)
		end
	end
	SmashService.Hit = crush
	StoryService.Hit = crush
	SmashService.Gone = StorageService.Settle
	ProblemService.Hit = crush
	ProblemService.Extend = ContractService.Extend
	TrickService.Hit = function(player, damage, why, away)
		CareService.Mercy = true -- its own fault
		local done = trick(player, damage, why, away)
		CareService.Mercy = false
		return done
	end
	TrapService.Hit = function(player, damage, why, away)
		if TrickService.Shades(player, why) then
			StateService.Tell(player, "Shaded")
			return false
		end
		return trick(player, damage, why, away)
	end
	local function sheltered(player: Player): boolean
		local root = Body.root(player)
		return root ~= nil and Stop.inside(root.Position)
	end
	PlaceService.Hit = function(player, damage, why, away)
		return not sheltered(player) and trick(player, damage, why, away)
	end
	PlaceService.Burn = function(player, damage)
		if player:GetAttribute("LunchBy") or sheltered(player) then return end
		local humanoid = Body.humanoid(player)
		if ContractService.IsOpen() and humanoid and humanoid.Health > 0 and not CurseService.Safe(player) and not PairService.Spares(player, "Burnt") then
			Depth.Hurt(player)
			GearService.Damage(player, humanoid, pain(damage))
		end
	end
	PlaceService.Uphill = function(way)
		local body = bird
		if not body or not body.Parent or carrier or delivered or not map then
			return
		end
		local x, z = way(toMap(body:GetPivot().Position))
		if x and z then
			CreatureService.Move(x, z)
			body:PivotTo(map.place(Vector3.new(x, 1.5, z)))
			if car then
				Toys.place(car, x, z)
			end
		end
	end
	PlaceService.Refloat = ContractService.Refloat
	PyramidService.Hit = trick
	FindService.Target = function(): Vector3?
		local body = bird and bird.Parent and bird.PrimaryPart
		return if body and not delivered then body.Position else nil
	end
	HugeService.Target = FindService.Target
	TrickService.Throw = function(player, to)
		CareService.Say("Itself")
		throw(player, to)
	end
	TrickService.Hatch = ContractService.Hatch
	TrickService.Light = light
	TrickService.Fall = fell
	TrickService.Relay = ContractService.Relay
	TrickService.Drop = function(player)
		CareService.Say("Itself")
		ContractService.PutDown(player)
	end
end

-- What the crew earned on top of the pay, as a share of it. Ask before the map is gone.
function ContractService.Bonus(): number
	return SurpriseService.Bonus() + TrickService.Bonus() + PairService.Bonus()
end

-- What the crew owes, taken out of the pay: the hotel's minibar. Ask before the map is gone.
function ContractService.Bill(): number
	return PlaceService.Bill()
end

-- Seconds until head office shuts the doors itself.
function ContractService.Left(now: number): number
	return math.max(0, round.deadline - now)
end

function ContractService.Ending(): (boolean, string?)
	return round.forced == true, round.why
end

function ContractService.Leave(player: Player, crew: { Player }, now: number): boolean
	local root = Body.root(player)
	if not ContractService.IsOpen() or not root or not CapsuleService.Contains(root.Position) then
		return false
	elseif not delivered then
		StateService.Tell(player, "NotDone")
		return false
	end
	return Contract.leave(RunConfig, round, now, count(crew))
end

return ContractService
