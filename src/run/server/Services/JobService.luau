--!strict
local CollectionService = game:GetService("CollectionService")
local Jobs = require(game:GetService("ReplicatedStorage").Run.Jobs)
local Print = require(script.Parent.Parent.SmallPrint)
local DepthMap = require(script.Parent.Parent.DepthMap)
local Grid = require(script.Parent.Parent.Creatures.Grid)
local Body = require(script.Parent.Parent.Body)
local Capsule = require(script.Parent.CapsuleService)
local Creatures = require(script.Parent.CreatureService)
local World = require(script.Parent.DepthWorld)
local State = require(script.Parent.StateService)
local Tools = require(script.Parent.ToolService)
local Tally = require(script.Parent.Parent.Tally)
local Service = {}
local ctx: any
local previous: string?
local function publish()
	State.SetTable("SmallPrint", ctx.jobs.list)
end
local function add(id: string, fail: boolean?)
	if ctx and ctx.jobs and Print.add(ctx.jobs, id, fail) then
		publish()
	end
end

-- The sign that says Lead, only as long as nobody does. The sign of the parcel desk, only as long as somebody brings the parcel.
local function offer(part: BasePart?, on: boolean)
	local prompt = part and part:FindFirstChildOfClass("ProximityPrompt")
	if prompt then
		prompt.Enabled = on
	end
end

-- Before the chest, where everybody sees it. HandsController draws the arms of whoever holds it.
local function hold(p: Player, root: BasePart, part: BasePart)
	part:FindFirstChildOfClass("ProximityPrompt"):Destroy()
	part:SetAttribute("DepthLabel", nil)
	part.CFrame = root.CFrame * CFrame.new(0, -0.4, -1.3 - part.Size.Z / 2)
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1, weld.Parent = root, part, part
	for _, one in { part, table.unpack(part:GetDescendants()) } :: { any } do
		if one:IsA("BasePart") then
			one.CanCollide, one.Massless, one.Anchored = false, true, false
		end
	end
	part:SetAttribute("By", p.UserId)
	part:SetAttribute("Place", if (p:GetAttribute("TaskBag") or 0) :: number > 0 then 4 else 1) -- on top of what they carry for the main job
	CollectionService:AddTag(part, "InArms")
end

-- Whatever became of the snack, nobody holds it any more.
local function fed(well: boolean)
	add("Feeding", not well)
	ctx.feeder = nil
	if ctx.meal then
		ctx.meal:Destroy()
		ctx.meal = nil
	end
end

function Service.Remove(p: Player, down: boolean)
	if not ctx then
		return
	end
	if down then
		add("Clean", true)
	end
	if ctx.intern and ctx.intern.who == p then
		offer(ctx.intern.part, true) -- somebody else may lead them
		ctx.intern = nil
	end
	if ctx.feeder == p then
		fed(false)
	end
	Service.Hurt(p)
end

function Service.Hurt(p: Player)
	if ctx and ctx.parcel == p then
		add("Fragile", true)
		ctx.parcel = nil
		ctx.box:Destroy()
		offer(ctx.desk, false)
	end
end

function Service.Unload()
	if ctx then
		if ctx.box then
			ctx.box:Destroy()
		end
		ctx = nil
		State.Set("SmallPrint", nil)
	end
	Tools.Photo = nil
end

-- The nearest place where a side job can go on right now, for the nosy compass. Whatever is carried, led or done has no press left.
function Service.Nearest(from: Vector3): Vector3?
	local best: Vector3?, least = nil, Jobs.Nose
	for _, part in if ctx then ctx.spots or {} else {} do
		local prompt = part:IsDescendantOf(workspace) and part:FindFirstChildOfClass("ProximityPrompt")
		local gap = (part.Position - from).Magnitude
		if prompt and prompt.Enabled and gap < least then
			best, least = part.Position, gap
		end
	end
	return best
end

local function pickup(id: string, name: string, label: string, action: string, on: (Player, BasePart) -> (), size: Vector3?): BasePart?
	size = size or Vector3.new(1.6, 1.6, 1.6)
	local deep = if name == "Machine" or name == "ParcelDesk" then (size :: Vector3).Z else nil -- these stand against a wall
	local site = DepthMap.take(ctx.sites, id == "Delivery", deep)
	if not site then
		return nil
	end
	local part = World.part(ctx, name, site, size :: Vector3, label)
	World.prompt(ctx, part, label, action, if id == "Maintenance" then 2 else 0.35, function(p)
		on(p, part)
	end)
	table.insert(ctx.spots, part)
	return part
end

local function build(r: any)
	local id = r.id
	if id == "Evidence" then
		ctx.camera()
		Tools.Photo = function(p, a)
			local m = a.mind
			if
				a.name == ctx.monster
				and m.target == p.UserId
				and Creatures.Chased(p.UserId, m.x, m.z, Jobs.Photo)
				and (m.mode == "Chase" or m.mode == "Windup" or m.mode == "Snap" or m.mode == "Charge")
			then
				add(id)
			end
		end
	elseif id == "Delivery" then
		pickup(id, "Flagpole", "Flag site", "Plant", function(_, part)
			part:Destroy()
			add(id)
			World.part(ctx, "Flag", part.CFrame, Vector3.new(1, 6, 1), "Claimed", "65F5BE")
		end, Vector3.new(1, 6, 1))
	elseif id == "Inventory" or id == "Maintenance" then
		local repair = id == "Maintenance"
		for _ = 1, r.need do
			pickup(
				id,
				if repair then "Machine" else "CompanyDuck",
				if repair then "Machine" else "Duck",
				if repair then "Repair" else "Count",
				function(_, part)
					if repair then
						Creatures.Noise("Clatter", part.Position, 110)
						World.done(part, "mint")
					else
						part:Destroy()
					end
					add(id)
				end,
				if repair then Vector3.new(3, 4, 2) else nil
			)
		end
	elseif id == "Feeding" then
		pickup(id, "Snack", Jobs.Snacks[ctx.monster], "Take snack", function(p, part)
			local root = Body.root(p)
			if not root or p:GetAttribute("Carrying") or ctx.parcel == p then
				return
			end
			ctx.feeder, ctx.meal = p, part
			hold(p, root, part)
			State.Tell(p, "FeedNow")
		end)
	elseif id == "Fragile" then
		pickup(id, "Fragile", "Glass parcel", "Carry", function(p, part)
			local root = Body.root(p)
			if not root or p:GetAttribute("Carrying") or p:GetAttribute("Gait") == "Sprint" or ctx.feeder == p then
				return
			end
			ctx.parcel, ctx.box = p, part
			hold(p, root, part)
			offer(ctx.desk, true)
			State.Tell(p, "Glass")
		end)
		ctx.desk = pickup(id, "ParcelDesk", "Parcel desk", "Deliver", function(p, part)
			if ctx.parcel ~= p then
				return
			end
			ctx.box:Destroy()
			part:Destroy()
			ctx.parcel = nil
			add(id)
		end, Vector3.new(3, 3, 3))
		offer(ctx.desk, false)
	elseif id == "Intern" then
		pickup(id, "Intern", "Lost intern", "Lead", function(p, part)
			offer(part, false)
			ctx.intern = { part = part, who = p, planAt = 0, cry = 0, stepAt = workspace:GetServerTimeNow(), panic = 0 }
			part:SetAttribute("DepthLabel", "Intern")
		end, Vector3.new(2, 4, 1.5))
	elseif id == "Safe" then
		local site = DepthMap.take(ctx.sites, false, 3)
		local safe = World.part(ctx, "Safe", site, Vector3.new(3, 3, 3), "Safe")
		table.insert(ctx.spots, safe)
		World.code(ctx, safe, "Safe", Print.code(ctx.sheet.seed + 29, r.need), function(correct)
			r.have = correct
			if correct == r.need then
				safe:Destroy()
			end
			publish()
		end, function(p)
			Creatures.Noise("Clatter", safe.Position, 155)
			State.Tell(p, "WrongCode")
		end)
	end
end

function Service.Load(context: any)
	Service.Unload()
	local wish = World.dev("Jobs")
	if not context or wish == "Off" or context.load.jobs == 0 and not wish then
		return
	end
	ctx = context
	local sheet = ctx.sheet
	local monster = sheet.monster
	ctx.monster = if ctx.map.calm
			and (not monster or monster.form ~= "Outside")
			and workspace:GetAttribute("DevDinosaur") ~= "Off"
		then (if monster then monster.id else "Dinosaur")
		else nil
	local options = {
		crew = ctx.crew,
		sites = #ctx.sites.free,
		grid = ctx.sites.floor ~= nil and not sheet.shift,
		monster = ctx.monster,
		camera = ctx.cameras and ctx.camera ~= nil,
		place = sheet.spec.location,
		task = sheet.task,
		seconds = sheet.seconds,
		slippery = table.find(sheet.twists, "Slippery") ~= nil,
	}
	local daily = sheet.daily ~= nil -- the contract of the day is the same for everybody, whatever they did before
	local jobs = Print.plan(sheet.seed, options, ctx.load.jobs, if daily then nil else previous, wish)
	if #jobs.list == 0 then
		ctx = nil
		return
	end
	ctx.jobs, previous = jobs, if daily then previous else jobs.key
	ctx.spots = {}
	for _, r in ctx.jobs.list do
		build(r)
	end
	publish()
end

-- The red pen: another monster hunts here, or none for now. A job that was all about the old one is off, without any loss.
function Service.Renew(monster: string?)
	if not ctx then
		return
	end
	ctx.monster = if ctx.map.calm and workspace:GetAttribute("DevDinosaur") ~= "Off" then monster else nil
	local list = ctx.jobs.list
	for i = #list, 1, -1 do
		local r = list[i]
		if (r.id ~= "Evidence" and r.id ~= "Feeding") or r.failed or r.have >= r.need then
			continue
		end
		local fits = ctx.monster ~= nil and Print.fits(r.id, { monster = ctx.monster, camera = true })
		if not fits then
			table.remove(list, i)
			ctx.jobs.byId[r.id] = nil
		end
		for _, part in if r.id == "Feeding" then ctx.parts else {} do
			if part.Name ~= "Snack" or not part.Parent then
				continue
			elseif fits then
				local prompt = part:FindFirstChildOfClass("ProximityPrompt")
				if prompt then
					prompt.ObjectText = Jobs.Snacks[ctx.monster]
					part:SetAttribute("DepthLabel", Jobs.Snacks[ctx.monster])
				end
			else
				part:Destroy()
				ctx.feeder, ctx.meal = nil, nil
			end
		end
	end
	publish()
end

local function escort(now: number, a: any, context: any?)
	local ctx = context or ctx
	local root = Body.root(a.who)
	if not root then
		return
	end
	local x, z = Creatures.Map(a.part.Position)
	local u, v = Creatures.Map(root.Position)
	local floor = ctx.sites.floor
	local dt = math.min(0.3, now - a.stepAt)
	a.stepAt = now
	if now >= a.planAt then
		a.planAt = now + 0.75
		local goal = Grid.nearest(floor, u, math.max(0, v))
		a.path = if goal then Grid.path(floor, { x = x, z = z }, Grid.at(floor, goal)) else nil
		if not context and now > a.cry then
			for _, hunter in Creatures.Hunters() do
				if (hunter.x - x) ^ 2 + (hunter.z - z) ^ 2 < Jobs.Panic ^ 2 then
					a.cry, a.panic = now + 9, now + 1.4
					Creatures.Noise("Clatter", a.part.Position, 125)
					a.part:SetAttribute("DepthLabel", "HELP!")
					World.tell("InternPanic")
					break
				end
			end
		end
	end
	if now < a.panic then
		return
	end
	a.part:SetAttribute("DepthLabel", "Intern")
	if not context and x * x + z * z < 10 ^ 2 and Capsule.Contains(root.Position) then
		a.part:Destroy()
		ctx.intern = nil
		add("Intern")
		return
	end
	if not a.path or (u - x) ^ 2 + (v - z) ^ 2 < 5.5 ^ 2 then
		return
	end
	local distance, at = dt * Jobs.Walk, { x = x, z = z }
	while a.path[1] and distance > 0 do
		distance = Grid.step(at, a.path[1], distance) -- also up and down the stairs
		if at.x == a.path[1].x and at.z == a.path[1].z then
			table.remove(a.path, 1)
		end
	end
	local before, to = a.part.Position, ctx.map.place(Vector3.new(at.x, 2, at.z)).Position
	local way = (to - before) * Vector3.new(1, 0, 1)
	a.part:PivotTo(if way.Magnitude > 0.05 and way.Magnitude < 5 then CFrame.lookAt(to, to - way) else CFrame.new(to) * a.part.CFrame.Rotation) -- the model looks along +Z
end

-- A duel borrows the escort's walk without starting or paying a side job.
function Service.Assist(a: any, player: Player, hunter: any, now: number): any
	if not a then
		local map = { folder = hunter.model.Parent, place = function(at: Vector3)
			return CFrame.new(Creatures.World(at.X, at.Z) :: Vector3) + Vector3.yAxis * at.Y
		end }
		local context = { map = map, sites = { floor = hunter.world.floor }, parts = {} }
		local part = World.part(context, "Intern", { x = 0, z = 6 }, Vector3.new(2, 4, 1.5), "First aid intern")
		a = { part = part, planAt = 0, stepAt = now, panic = 0, context = context }
	end
	a.who = player
	escort(now, a, a.context)
	return a
end

function Service.Step(now: number)
	if not ctx then
		return
	end
	if ctx.parcel then
		local p = ctx.parcel
		local h = Body.humanoid(p)
		if not h or h.Health <= 0 or h.Jump or h:GetState() == Enum.HumanoidStateType.Jumping or p:GetAttribute("Gait") == "Sprint" then
			Service.Hurt(p)
		end
	end
	if ctx.feeder then
		local root = Body.root(ctx.feeder)
		if not root then
			fed(false)
			return
		end
		local x, z = Creatures.Map(root.Position)
		local m = Creatures.Closest(ctx.monster, x, z)
		if m and (m.x - x) ^ 2 + (m.z - z) ^ 2 <= 7 ^ 2 and m.mode ~= "Gone" and Grid.sees(ctx.sites.floor, m, { x = x, z = z }) then
			Creatures.Trip(m.x, m.z, 2, 2, "Trip", ctx.feeder)
			fed(true)
		end
	end
	if ctx.intern then
		escort(now, ctx.intern)
	end
end

function Service.Finish(won: boolean, all: boolean, left: number): number
	if not ctx then
		return 0
	end
	local pay = Print.finish(ctx.jobs, won, all, left)
	Tally.jobs(game:GetService("Players"):GetPlayers(), ctx.jobs.list)
	publish()
	return pay
end
return Service
