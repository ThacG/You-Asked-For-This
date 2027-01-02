--!strict
-- Puts the task of a contract into the world. What counts is decided in Objectives/Rules, this file builds what stands around, checks
-- who presses what, moves whatever is carried and tells everybody where to go next. ContractService asks it what is still to do.
-- In Studio the Workspace attribute DevObjective forces a task, see docs/plans/OBJECTIVES.md.
local Debris = game:GetService("Debris")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Access = require(script.Parent.Parent.DepthAccess)
local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local Floor = require(script.Parent.Parent.Floor)
local CreatureService = require(script.Parent.CreatureService)
local DepthMap = require(script.Parent.Parent.DepthMap)
local DepthPieces = require(ReplicatedStorage.Run.DepthPieces)
local Grid = require(script.Parent.Parent.Creatures.Grid)
local LootArt = require(ReplicatedStorage.Run.LootArt)
local Fit = require(ReplicatedStorage.Run.Fit)
local Objectives = require(ReplicatedStorage.Run.Objectives)
local Photos = require(ReplicatedStorage.Run.Photos)
local Rules = require(script.Parent.Parent.Objectives.Rules)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local RunText = require(ReplicatedStorage.Run.RunText)
local StateService = require(script.Parent.StateService)
local StorageService = require(script.Parent.StorageService)
local Toughness = require(ReplicatedStorage.Run.Toughness)
local World = require(script.Parent.DepthWorld)
local Tally = require(script.Parent.Parent.Tally)

local ObjectiveService = {}

-- One post in the world. body: what the prompt sits on. own: made here, so it goes away again. The others sit on the thing itself.
type Item = { post: Rules.Post, thing: Instance, body: BasePart, prompt: ProximityPrompt?, own: boolean, high: number, look: string, shown: string }
type Scene = {
	map: any, sheet: any, state: Rules.State, ctx: any, items: { Item }, bird: Model?, before: number, stage: string, last: { [Player]: { x: number, z: number } },
	bubbleAt: number, turned: CFrame?, shots: number,
}
local scene: Scene?

local SMALL = 0.45 -- of its real size
local FOLDED = 0.5 -- the cardboard copy, until it stands where it belongs
-- One good picture, for the frame in the capsule. eye: where the camera was and what it looked at.
export type Shot = { n: number, by: Player, kind: string, scale: number, mode: string, eye: CFrame, at: Vector3, field: number, score: number }
ObjectiveService.Snap = nil :: ((Vector3, Vector3) -> boolean)? -- set by ContractService: a flash goes off here and points there
ObjectiveService.Pictured = nil :: ((Shot) -> ())? -- set by RackService
local SNACKS = { "Beans", "Fish", "Pizza", "Cheese", "Pineapple" }
-- Stand-ins from DepthPieces until each has a model of its own: size and colour.
local PIECES = {
	Box = { Vector3.new(2.4, 1.8, 2), "C98F4E" }, Parcel = { Vector3.new(2.2, 2, 2.2), "D8A35C" }, Bench = { Vector3.new(6, 3, 3), "4B565F" }, Clock = { Vector3.new(2, 3.4, 1.4), "FFCA38" },
	Pinata = { Vector3.new(3, 3.6, 2.2), "FF7A2F" }, Sweet = { Vector3.new(1.2, 1, 1.2), "E0439B" }, End = { Vector3.new(4, 0.6, 4), "8B93A3" },
} :: { [string]: { any } }
local MODES = { Feed = "Tired", Deliver = "Watch", Guard = "Eat", Wake = "Loaf", Swap = "Watch", Escort = "Hide", Pinata = "Watch", Rainbow = "Watch" } :: { [string]: string } -- how it waits for you

local toMap = Floor.map

local function tell(reason: string, detail: any?)
	for _, player in Players:GetPlayers() do
		StateService.Tell(player, reason, detail)
	end
end

-- Another one of the thing that was written. Clients draw it like any animal, see CreatureController.
local function figure(name: string, scale: number, mode: string): (Model, BasePart)
	local model, body = Instance.new("Model"), Instance.new("Part")
	model.Name, model.ModelStreamingMode = name, Enum.ModelStreamingMode.Atomic
	for key, value in { Creature = name, Scale = scale, Mode = mode, Fake = true } :: { [string]: any } do
		model:SetAttribute(key, value)
	end
	body.Name, body.Size, body.Transparency = "Body", Vector3.new(3, 3, 3), 1
	body.Anchored, body.CanCollide, body.CanTouch, body.CanQuery, body.Massless, body.CastShadow = true, false, false, false, true, false
	body.Parent, model.PrimaryPart = model, body
	body:AddTag("Glide")
	return model, body
end

local function pivot(thing: Instance, at: CFrame)
	if thing:IsA("Model") then
		thing:PivotTo(at)
	else
		(thing :: BasePart):PivotTo(at) -- takes along what is welded to it, also before it is in the world
	end
end

local function where(now: Scene, x: number, high: number, z: number): CFrame
	if z < 0 then -- the capsule is no part of the map and has only one floor
		return CapsuleService.Threshold * CFrame.new(-x, high, z)
	end
	return now.map.place(Vector3.new(x, high, z))
end

local function person(player: Player): Rules.Person?
	local root = Body.root(player)
	if not root then
		return nil
	end
	local x, z = toMap(root.Position)
	return { id = player.UserId, x = x, z = z, speed = (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude, aboard = CapsuleService.Contains(root.Position) }
end

local function world(now: Scene, clock: number): Rules.World
	return { now = clock, hunters = CreatureService.Hunters(), sees = function(a, b)
		return Grid.sees(now.state.sites.floor, a, b)
	end }
end

-- How much somebody carries for the task, for their arms, their speed and their screen.
local function burden(now: Scene, player: Player)
	local count = Rules.holds(now.state, player.UserId)
	local before = player:GetAttribute("TaskBag") or 0
	player:SetAttribute("TaskBag", if count > 0 then count else nil)
	if now.state.row.big and (count > 0) ~= (before > 0) then
		player:SetAttribute("Carrying", if count > 0 then now.state.row.bag else nil)
		player:SetAttribute("Heft", if count > 0 then Toughness.of(now.sheet.spec.target).carry else nil)
		StorageService.Refresh(player)
	end
end

local function let(item: Item)
	for _, name in { "Hold", "Ride" } do
		local weld = item.body:FindFirstChild(name)
		if weld then
			weld:Destroy()
		end
	end
	item.body.Anchored = true
	CollectionService:RemoveTag(item.body, "InArms")
end

-- Up to three small things lie side by side in front of the chest: the middle, left, right. A basket holds one more on top.
local ASIDE, TOP = { 0, -1.15, 1.15, 0 }, { 0, 0, 0, 1.1 }

-- Brings one post into the state the rules say it is in.
local function show(now: Scene, item: Item)
	local post = item.post
	local place = 0
	if post.by ~= nil then
		place = table.find(now.state.bag[post.by] or {}, post) or 1
	end
	local key = `{post.on}/{post.done}/{post.by}/{place}/{post.needs}/{post.lit ~= nil}/{math.round(post.x)}/{math.round(post.z)}`
	if key == item.shown then
		return
	end
	item.shown = key
	if item.prompt then
		item.prompt.Enabled = post.on and not post.done and post.by == nil and now.state.stage == "Work"
		item.prompt.HoldDuration = post.hold
		if post.kind == "Bench" then
			item.prompt.ActionText = if post.needs then "Put it down" else "Build"
		end
		item.prompt:SetAttribute("Full", post.hold) -- a tool makes it shorter, see ToolController
		item.prompt:SetAttribute("Work", if post.needs then nil else post.kind)
	end
	if not item.own then
		return
	end
	local kind = post.kind
	if kind == "Bench" or kind == "Desk" or kind == "Clock" then
		if post.done then
			item.body:SetAttribute("DepthLabel", nil)
			if kind == "Clock" then
				item.body.Color = Color3.fromHex("65F5BE")
			elseif item.thing:IsA("Model") then
				item.thing:SetAttribute("Mode", "Loaf")
			end
		end
		return
	elseif post.done then -- eaten, built in, brought aboard or seen through
		if kind == "Pinata" and DepthPieces.has("TaskPinataOpen") then -- what is left of it stays hanging there
			local rest = DepthPieces.make("TaskPinataOpen", item.body.Size, item.body.Color)
			rest:PivotTo(item.body.CFrame)
			rest.Parent = now.map.folder
		end
		item.thing:Destroy()
		return
	end
	if post.kind == "End" then -- a column of light stands on a lit end
		local column = item.body:FindFirstChild("Column")
		item.body.Color = Color3.fromHex(if post.lit then "65F5BE" else "8B93A3")
		local lens = item.body:FindFirstChild("RainbowLens") :: BasePart?
		if lens then
			lens.Material, lens.Color = if post.lit then Enum.Material.Neon else Enum.Material.Glass, item.body.Color
		end
		if post.lit and not column then
			local light = Instance.new("Part")
			light.Name, light.Size = "Column", Vector3.new(1.6, 16, 1.6)
			light.Color, light.Material, light.Transparency = Color3.fromHex(if post.id == 1 then "65F5BE" else "FFCA38"), Enum.Material.Neon, 0.35
			light.Anchored, light.CanCollide, light.CanTouch, light.CanQuery = true, false, false, false
			light.CFrame = item.body.CFrame * CFrame.new(0, 8, 0)
			light.Parent = item.body
		elseif not post.lit and column then
			column:Destroy()
		end
	end
	let(item)
	local holder = post.by and Players:GetPlayerByUserId(post.by)
	local root = holder and Body.root(holder)
	if root then
		local big = now.state.row.big
		if item.thing:IsA("Model") then
			item.thing:SetAttribute("Mode", if big then "Carried" else "Loaf")
			pivot(item.thing, root.CFrame * (if big then CFrame.new(0, -0.45, -2) * CFrame.Angles(0, math.rad(65), 0) else CFrame.new(ASIDE[place] or 0, (TOP[place] or 0) - 0.3, -1.8) * CFrame.Angles(0, math.rad(65), 0)))
		else
			item.body:SetAttribute("DepthLabel", nil)
			pivot(item.thing, root.CFrame * (if big then CFrame.new(0, -0.5, -1.4 - item.body.Size.Z / 2) else CFrame.new(ASIDE[place] or 0, (TOP[place] or 0) - 0.4, -1.3 - item.body.Size.Z / 2)))
		end
		local weld = Instance.new("WeldConstraint")
		weld.Name, weld.Part0, weld.Part1, weld.Parent = if big then "Hold" else "Ride", root, item.body, item.body
		item.body.Anchored = false
		-- For the arms of whoever carries it, see HandsController.
		item.body:SetAttribute("By", post.by)
		item.body:SetAttribute("Place", place)
		item.body:SetAttribute("Beast", item.thing:IsA("Model") or nil)
		CollectionService:AddTag(item.body, "InArms")
	else
		if item.thing:IsA("Model") then
			item.thing:SetAttribute("Mode", item.look)
		else
			item.body:SetAttribute("DepthLabel", Objectives.Labels[kind])
		end
		pivot(item.thing, where(now, post.x, item.high, post.z) * CFrame.Angles(0, post.id * 2.4, 0))
		local column = item.body:FindFirstChild("Column") :: BasePart?
		if column then
			column.CFrame = item.body.CFrame * CFrame.new(0, 8, 0)
		end
	end
end

-- Somebody held a prompt for long enough, and World.guard checked who, where, when and how long.
local function use(now: Scene, item: Item, player: Player)
	local state, post, id = now.state, item.post, player.UserId
	if scene ~= now or state.stage ~= "Work" then
		return
	end
	local takes = not post.needs and state.row.bag ~= nil and post.kind ~= "Bench"
	if takes and state.row.big and player:GetAttribute("Carrying") then
		StateService.Tell(player, "ArmsFull")
	elseif not Rules.can(state, id, post) then
		if post.needs or takes then
			StateService.Tell(player, if post.needs then "BringFirst" else "BagFull")
		end
	else
		Rules.use(state, id, post.id, world(now, workspace:GetServerTimeNow()))
		ObjectiveService.Sync()
	end
end

-- Everything that belongs to one post: what stands there, and the prompt on it.
local function build(now: Scene, post: Rules.Post, name: string, size: number)
	local kind = post.kind
	local folder, bird = now.map.folder, now.bird :: Model
	local thing: Instance, body: BasePart, own, high, look = bird, bird.PrimaryPart :: BasePart, false, 1.5, "Watch"
	if kind == "Copy" or kind == "Look" or kind == "Stand" or (kind == "Desk" and post.id > 2) then
		look = if kind == "Copy" then "Eat" elseif kind == "Stand" then "Loaf" else "Watch"
		thing, body = figure(name, size * (if kind == "Copy" then SMALL elseif kind == "Stand" then FOLDED else 1), look)
		own = true
	elseif kind == "Snack" then
		local snack = SNACKS[(now.sheet.seed + post.id) % #SNACKS + 1]
		body = LootArt.make(snack)
		thing, own, high = body, true, LootArt.height(snack) / 2
	elseif PIECES[kind] then
		local row = PIECES[kind]
		body = DepthPieces.make("Task" .. kind, row[1], Color3.fromHex(row[2]), post.id)
		thing, own, high = body, true, row[1].Y / 2
	end
	local item: Item = { post = post, thing = thing, body = body, prompt = nil, own = own, high = high, look = look, shown = "" }
	if own then
		pivot(thing, where(now, post.x, high, post.z) * CFrame.Angles(0, post.id * 2.4, 0))
		if not thing:IsA("Model") then
			body:SetAttribute("DepthLabel", Objectives.Labels[kind])
		end
		thing.Parent = folder
		if kind == "Sweet" then -- out of the pinata and across the floor
			local to = body.CFrame
			body:PivotTo(where(now, now.state.home.x, 3, now.state.home.z))
			CollectionService:AddTag(body, "Glide")
			TweenService:Create(body, TweenInfo.new(Rules.Roll, Enum.EasingStyle.Bounce), { CFrame = to }):Play()
			item.shown = `{post.on}/{post.done}/{post.by}/0/{post.needs}/false/{math.round(post.x)}/{math.round(post.z)}`
		end
	end
	if kind ~= "Post" then
		local act = Objectives.Acts[kind]
		item.prompt = World.prompt(now.ctx, body, if thing:IsA("Model") then RunText.name(name) else Objectives.Labels[kind], act, post.hold, function(player)
			use(now, item, player)
		end, nil, function(player)
			return Rules.hold(now.state, player.UserId, post)
		end);
		(item.prompt :: ProximityPrompt).Name = "Task"
		CollectionService:AddTag(item.prompt :: ProximityPrompt, "Task")
	end
	table.insert(now.items, item)
end

-- Everybody sees the flash.
local function flash(now: Scene, from: Rules.Person)
	local bulb, light = Instance.new("Part"), Instance.new("PointLight")
	bulb.Name, bulb.Size, bulb.Transparency = "Flash", Vector3.one * 0.2, 1
	bulb.Anchored, bulb.CanCollide, bulb.CanTouch, bulb.CanQuery = true, false, false, false
	bulb.CFrame = where(now, from.x, 5, from.z)
	light.Range, light.Brightness, light.Shadows, light.Parent = 26, 6, false, bulb
	bulb.Parent = now.map.folder
	Debris:AddItem(bulb, 0.18)
end

-- Somebody took a picture. aim: where the lens points in the world, or nothing when it was taken with E, which always aims well.
-- The rules say what it is worth. The card that comes out of the camera is drawn by the client, see PhotoController.
local function shoot(now: Scene, player: Player, aim: Vector3?, field: number)
	local from, look, root = person(player), CreatureService.Look(), Body.root(player)
	local bird, clock = now.bird, workspace:GetServerTimeNow()
	if not from or not look or not root or not bird or now.state.stage ~= "Work" then
		return
	end
	if ObjectiveService.Snap and clock >= now.state.nextAt then
		ObjectiveService.Snap(root.Position, aim or root.CFrame.LookVector)
	end
	local at = bird:GetPivot().Position
	local way = (at - root.Position) * Vector3.new(1, 0, 1)
	local off = if aim and way.Magnitude > 0.5 then math.deg(math.acos(math.clamp(way.Unit:Dot(aim), -1, 1))) else 0
	local range = math.sqrt((from.x - look.x) ^ 2 + (from.z - look.z) ^ 2)
	local verdict: string? = Photos.view(range, off, field, Photos.Slack)
	if from.aboard then
		verdict = "Far"
	elseif verdict == "Ready" then
		local before = now.state.nextAt
		Rules.photo(now.state, player.UserId, from, { x = look.x, z = look.z, mode = look.mode }, world(now, clock))
		verdict = if now.state.nextAt ~= before then now.state.shot else nil
	elseif clock < now.state.nextAt then
		verdict = nil
	else
		now.state.nextAt = clock + 1.5
		CreatureService.Noise("Clatter", root.Position, 40)
	end
	if not verdict then
		return
	end
	now.shots += 1
	flash(now, from)
	StateService.Tell(player, "Snap", { n = now.shots, v = verdict, kind = bird.Name })
	if verdict == "Good" then
		Tally.add(player, "Photo")
	end
	if verdict == "Good" and ObjectiveService.Pictured then
		local row = Fit.Rows.Targets[bird.Name]
		local scale = (bird:GetAttribute("Scale") or 1) :: number
		local tall = (if row then row.high else 4.4) * scale
		local eye = root.Position + Vector3.yAxis * 1.6
		ObjectiveService.Pictured({
			n = now.shots, by = player, kind = bird.Name, scale = scale, mode = look.mode, eye = CFrame.lookAt(eye, at + Vector3.yAxis * (tall / 2 - 1.5)), at = at, field = field,
			score = Photos.score((at - eye).Magnitude, off, field, tall),
		})
	end
	ObjectiveService.Sync()
end

-- Without aiming: whoever has the camera in the hand can simply press E near the model. It works from further away than anything else, so it is checked here.
local function camera(now: Scene, bird: Model)
	local body = bird.PrimaryPart :: BasePart
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name, prompt.ObjectText, prompt.ActionText = "Task", RunText.name(bird.Name), "Photograph"
	prompt.MaxActivationDistance, prompt.HoldDuration, prompt.RequiresLineOfSight = Rules.Lens - 2, 0, false
	prompt.Triggered:Connect(function(player)
		if scene ~= now or not World.ready(now.ctx, player) or not Access.accept(now.ctx.access, player, prompt, player.Character, os.clock(), 0) then
			return
		elseif player:GetAttribute("Holding") ~= "ToolCamera" then
			StateService.Tell(player, "NoCamera")
			return
		end
		shoot(now, player, nil, 70)
	end)
	prompt.Parent = body
end

function ObjectiveService.Unload()
	if scene then
		scene.ctx.live = false
		for _, item in scene.items do
			if item.own then
				item.thing:Destroy()
			end
		end
	end
	scene = nil
	for _, player in Players:GetPlayers() do
		if player:GetAttribute("TaskBag") then
			player:SetAttribute("Carrying", nil)
			player:SetAttribute("Heft", nil)
			StorageService.Refresh(player)
		end
		player:SetAttribute("TaskBag", nil)
		player:SetAttribute("TaskGoals", nil)
	end
	StateService.Set("Task", nil)
end

-- As soon as the map stands, before any loot lies around: where everything will be, and a clock that is long enough for it.
function ObjectiveService.Plan(map: any, sheet: any)
	ObjectiveService.Unload()
	local wanted = World.dev("Objective")
	if wanted and Objectives.List[wanted] then
		sheet.task = wanted
	end
	if not map.calm or not map.plan then -- the first shop has no floor plan
		sheet.task = "Catch"
	end
	sheet.task = sheet.task or "Catch"
	if sheet.task == "Catch" then
		return
	end
	local crew = math.clamp(#Players:GetPlayers(), 1, RunConfig.MaxCrew)
	local sites = DepthMap.new(map.layout, map.plan, map.loot, sheet.seed)
	local home = if Objectives.List[sheet.task].live then map.plan.chicken else DepthMap.home(sites, map.plan) -- what walks finds its own way uphill
	local tough = Toughness.of(sheet.spec.target)
	local slow = if Objectives.List[sheet.task].bag then 1 / tough.carry else 1 -- heavy things take longer to bring
	sheet.seconds = math.max(sheet.seconds, Rules.clock(Rules.measure(sheet.task, sites, home, crew, sheet.depth, sheet.seed, tough) * slow, RunConfig.FairTime))
	local state = Rules.new(sheet.task, sites, home, crew, sheet.depth, sheet.seed, tough)
	scene = {
		map = map, sheet = sheet, state = state, items = {}, bird = nil, before = 0, stage = "Work", last = {}, bubbleAt = 0, turned = nil, shots = 0,
		ctx = { map = map, sheet = sheet, live = true, open = false, deadline = math.huge, access = Access.new(), parts = {} },
	}
end

-- Is this spot on the map taken by something of the task?
function ObjectiveService.Taken(x: number, z: number): boolean
	for _, post in if scene then scene.state.posts else {} do
		if (post.x - x) ^ 2 + (post.z - z) ^ 2 < 16 then
			return true
		end
	end
	return false
end

-- Where everything of the task stands, and where it waits.
function ObjectiveService.Spots(): { { x: number, z: number } }
	local list = {}
	for _, post in if scene then scene.state.posts else {} do
		table.insert(list, { x = post.x, z = post.z })
	end
	return list
end

-- Once the thing and whatever hunts are there.
function ObjectiveService.Load(bird: Model)
	local now = scene
	if not now then
		return
	end
	now.bird = bird
	local state, row = now.state, now.state.row
	if not row.live then
		CreatureService.Confine()
		bird:PivotTo(where(now, state.home.x, 1.5, state.home.z) * CFrame.new(if state.id == "Pinata" then 5 else 0, 0, 0)) -- a guest stands beside the pinata, not in it
		bird:SetAttribute("Mode", MODES[state.id] or "Watch")
		if row.gone then
			bird.Parent = nil
		end
	end
	for _, post in state.posts do
		build(now, post, bird.Name, bird:GetAttribute("Scale") or 1)
	end
	if state.id == "Photo" then
		camera(now, bird)
	end
	ObjectiveService.Sync()
end

-- The red pen: the thing is another one from now on. Its copies and everything that was to be pressed on it are made again, and what has
-- been done stays done.
function ObjectiveService.Become(bird: Model)
	local now = scene
	if not now or not now.bird then
		return
	end
	local old = now.bird.Name
	now.bird = bird
	local scale = bird:GetAttribute("Scale") or 1
	for _, copy in now.map.folder:GetChildren() do -- the one that stayed in the place of the real one
		if copy:IsA("Model") and copy:GetAttribute("Fake") and copy.Name == old then
			local mine = false
			for _, item in now.items do
				mine = mine or item.thing == copy
			end
			if not mine and copy.PrimaryPart then
				local new, body = figure(bird.Name, scale :: number, copy:GetAttribute("Mode") :: any)
				body:PivotTo(copy:GetPivot())
				new.Parent = copy.Parent
				copy:Destroy()
			end
		end
	end
	for i, item in now.items do
		if item.own and (not item.thing:IsA("Model") or not item.thing.Parent) then
			continue
		elseif item.own then
			item.thing:Destroy()
		end
		build(now, item.post, bird.Name, scale :: number)
		now.items[i] = table.remove(now.items) :: Item
	end
	if now.state.id == "Photo" then
		camera(now, bird)
	end
	if not now.state.row.live and now.state.stage == "Work" then
		bird:SetAttribute("Mode", MODES[now.state.id] or "Watch")
	end
	ObjectiveService.Sync()
end

-- More time on the clock.
function ObjectiveService.Extend(seconds: number)
	if scene and scene.ctx.open then
		scene.ctx.deadline += seconds
	end
end

function ObjectiveService.Open(deadline: number)
	if scene then
		scene.ctx.open, scene.ctx.deadline, scene.before = true, deadline, workspace:GetServerTimeNow()
		tell("TaskStart", scene.state.id)
	end
end

-- May the thing itself be picked up now?
function ObjectiveService.Catchable(): boolean
	return scene == nil or scene.state.stage == "Carry"
end

-- Does the task decide where the thing is? Then nothing else may move it.
function ObjectiveService.Owns(): boolean
	return scene ~= nil and scene.state.stage ~= "Carry" and not scene.state.row.live
end

-- What the tools of the rack do for the task, see RackService. Nobody has to have one.
-- name: what this player has, or nothing. quiet: the cover lies over their parcel.
function ObjectiveService.Gear(userId: number, name: string?, quiet: boolean)
	if scene then
		scene.state.kit[userId], scene.state.quiet[userId] = name, if quiet then true else nil
	end
end

local function live(player: Player): Scene?
	return if scene and World.ready(scene.ctx, player) then scene else nil
end

function ObjectiveService.Shoot(player: Player, aim: Vector3, field: number)
	local now = live(player)
	if now and now.state.id == "Photo" then
		shoot(now, player, aim, field)
	end
end

function ObjectiveService.Whistle(player: Player)
	local now, one = live(player), person(player)
	if now and one then
		Rules.whistle(now.state, player.UserId, one, workspace:GetServerTimeNow())
		ObjectiveService.Sync()
	end
end

function ObjectiveService.Signal(player: Player): number
	local now, one = live(player), person(player)
	return if now and one and not one.aboard then Rules.signal(now.state, one) else 0
end

-- The parcel somebody carries, for the cover.
function ObjectiveService.Parcel(player: Player): BasePart?
	for _, item in if scene and scene.state.id == "Deliver" then scene.items else {} do
		if item.post.by == player.UserId and not item.post.done then
			return item.body
		end
	end
	return nil
end

function ObjectiveService.Id(): string
	return if scene then scene.state.id else "Catch"
end

-- Everything on the map and on the screens follows the rules.
function ObjectiveService.Sync()
	local now = scene
	if not now then
		return
	end
	local state = now.state
	for i = #now.items + 1, #state.posts do -- sweets that were not there before
		local bird = now.bird :: Model
		build(now, state.posts[i], bird.Name, bird:GetAttribute("Scale") or 1)
	end
	for _, item in now.items do
		show(now, item)
	end
	StateService.SetTable("Task", { id = state.id, have = state.have, need = state.need, stage = state.stage, mood = state.mood, last = state.id == "Assemble" and state.have >= state.need })
	for _, player in Players:GetPlayers() do
		burden(now, player)
		local goals, root = {}, Body.root(player)
		local aboard = root ~= nil and CapsuleService.Contains(root.Position)
		for _, goal in Rules.goals(state, player.UserId) do
			if goal.label == "Home" or (goal.z < 0 and not aboard) then -- the way back is on the compass, see CompassService
				continue
			end
			local at = where(now, goal.x, if goal.label == "Bench" then 4 else 3, goal.z).Position
			table.insert(goals, { x = math.round(at.X), y = math.round(at.Y), z = math.round(at.Z), l = goal.label })
		end
		player:SetAttribute("TaskGoals", if #goals > 0 then HttpService:JSONEncode(goals) else nil)
	end
	for _, event in state.out do
		if event.kind == "Noise" then
			CreatureService.Noise("Clatter", where(now, event.x :: number, 1.5, event.z :: number).Position, event.loud :: number)
		elseif event.kind == "Say" then
			CreatureService.Say(event.reason :: string)
		elseif event.who then
			local player = Players:GetPlayerByUserId(event.who)
			if player then
				StateService.Tell(player, event.reason :: string, event.detail)
			end
		else
			tell(event.reason :: string, event.detail)
		end
	end
	table.clear(state.out)
end

-- Down in front of whoever carries it. False when they carry nothing for the task.
function ObjectiveService.PutDown(player: Player): boolean
	local now = scene
	local one = now and person(player)
	local at = one or (now and now.last[player])
	if not now or not at or not Rules.drop(now.state, player.UserId, at.x, at.z) then
		return false
	end
	ObjectiveService.Sync()
	return true
end

-- Ten times a second. Gives "Carry" or "Home" once, in the moment the work out there is done.
function ObjectiveService.Step(clock: number): string?
	local now = scene
	if not now or not now.bird or not now.ctx.open then
		return nil
	end
	local state, people = now.state, {}
	for _, player in Players:GetPlayers() do
		local one = person(player)
		if one and World.Member(player) then
			table.insert(people, one)
			now.last[player] = { x = one.x, z = one.z }
		elseif Rules.holds(state, player.UserId) > 0 then -- down
			local at = now.last[player] or state.home
			Rules.drop(state, player.UserId, at.x, at.z)
			tell("TaskDropped")
		end
	end
	for id in state.bag do -- gone from the game
		local here = Players:GetPlayerByUserId(id)
		if not here then
			local at = state.home
			for player, place in now.last do
				if player.UserId == id then
					at = place
				end
			end
			Rules.drop(state, id, at.x, at.z)
			tell("TaskDropped")
			break
		end
	end
	local look = if state.row.live then CreatureService.Look() else nil
	Rules.step(state, math.clamp(clock - now.before, 0, 0.5), clock, people, CreatureService.Hunters(), look)
	now.before = clock
	local walker, bird = state.walker, now.bird
	if walker and state.stage == "Work" then -- afterwards it stands aboard
		local at = where(now, walker.x, 1.5, walker.z).Position
		local way = CapsuleService.Threshold:VectorToWorldSpace(Vector3.new(-math.sin(walker.yaw), 0, math.cos(walker.yaw)))
		bird:PivotTo(CFrame.lookAlong(at, way))
		bird:SetAttribute("Mode", if walker.mode == "Panic" then "Run" elseif walker.mode == "Follow" then "Wander" else "Hide")
	elseif state.id == "Guard" and state.stage == "Work" then
		bird:SetAttribute("Mode", if state.mood == "Scared" then "Hide" elseif state.mood == "Alone" then "Watch" else "Eat")
	end
	ObjectiveService.Sync()
	if state.stage == now.stage then
		return nil
	end
	now.stage = state.stage
	for _, item in now.items do
		if item.own and state.id == "Find" then
			item.thing:Destroy() -- the other fakes fall over too, and the real one takes the place of its double
		elseif item.own and state.id == "Swap" and item.post.kind == "Stand" then
			local copy, body = figure(bird.Name, bird:GetAttribute("Scale") or 1, "Loaf") -- it stays where the real one was
			body:PivotTo(where(now, state.home.x, 1.5, state.home.z))
			copy.Parent = now.map.folder
		end
	end
	if state.stage == "Carry" then
		local beside = if state.id == "Swap" or state.id == "Assemble" then 4 else 0
		bird:PivotTo(where(now, state.spot.x, 1.5, state.spot.z) * CFrame.new(0, 0, beside))
		bird:SetAttribute("Mode", "Watch")
		bird.Parent = now.map.folder
		CreatureService.Say("Startle")
	end
	return state.stage
end

function ObjectiveService.Look(): any -- for tests
	return scene
end

function ObjectiveService.Start()
	Players.PlayerRemoving:Connect(function(player)
		local now = scene
		if now then
			Access.remove(now.ctx.access, player)
			local at = now.last[player]
			now.last[player] = nil
			if Rules.drop(now.state, player.UserId, if at then at.x else now.state.home.x, if at then at.z else now.state.home.z) then
				tell("TaskDropped")
				ObjectiveService.Sync()
			end
		end
	end)
end

return ObjectiveService
