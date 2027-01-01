--!strict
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
local SCREEN = CFrame.new(10.85, 8.9, 0.1) * CFrame.Angles(0, -math.pi / 2, 0) -- on the right wall, opposite the picture
local function publish()
	State.SetTable("SmallPrint", ctx.jobs.list)
	local lines = { "SMALL PRINT" }
	for _, r in ctx.jobs.list do
		table.insert(lines, Jobs.List[r.id].title .. "  " .. (if r.failed then "X" elseif r.have == r.need then "OK" else `{r.have}/{r.need}`))
	end
	ctx.screen.Text = table.concat(lines, "\n")
end
local function add(id: string, fail: boolean?)
	if ctx and ctx.jobs and Print.add(ctx.jobs, id, fail) then
		publish()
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
		ctx.intern = nil
	end
	if ctx.feeder == p then
		add("Feeding", true)
		ctx.feeder = nil
	end
	Service.Hurt(p)
end

function Service.Hurt(p: Player)
	if ctx and ctx.parcel == p then
		add("Fragile", true)
		ctx.parcel = nil
		ctx.box:Destroy()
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

local function pickup(id: string, name: string, label: string, action: string, on: (Player, BasePart) -> (), size: Vector3?)
	local site = DepthMap.take(ctx.sites, id == "Delivery")
	if not site then
		return
	end
	local part = World.part(ctx, name, site, size or Vector3.new(1.6, 1.6, 1.6), label)
	World.prompt(ctx, part, label, action, if id == "Maintenance" then 2 else 0.35, function(p)
		on(p, part)
	end)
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
					end
					part:Destroy()
					add(id)
				end,
				if repair then Vector3.new(3, 4, 2) else nil
			)
		end
	elseif id == "Feeding" then
		pickup(id, "Snack", Jobs.Snacks[ctx.monster], "Take snack", function(p, part)
			ctx.feeder = p
			part:Destroy()
			State.Tell(p, "FeedNow")
		end)
	elseif id == "Fragile" then
		pickup(id, "Fragile", "Glass parcel", "Carry", function(p, part)
			local root = Body.root(p)
			if not root or p:GetAttribute("Carrying") or p:GetAttribute("Gait") == "Sprint" then
				return
			end
			ctx.parcel, ctx.box = p, part
			part:FindFirstChildOfClass("ProximityPrompt"):Destroy()
			part:SetAttribute("DepthLabel", nil)
			part.CFrame = root.CFrame * CFrame.new(0, 0, 1.5)
			local weld = Instance.new("WeldConstraint")
			weld.Part0, weld.Part1, weld.Parent = root, part, part
			part.Anchored = false
			State.Tell(p, "Glass")
		end)
		pickup(id, "ParcelDesk", "Parcel desk", "Deliver", function(p, part)
			if ctx.parcel ~= p then
				return
			end
			ctx.box:Destroy()
			part:Destroy()
			ctx.parcel = nil
			add(id)
		end)
	elseif id == "Intern" then
		pickup(id, "Intern", "Lost intern", "Lead", function(p, part)
			ctx.intern = { part = part, who = p, planAt = 0, cry = 0, stepAt = workspace:GetServerTimeNow(), panic = 0 }
			part:SetAttribute("DepthLabel", "Intern")
		end, Vector3.new(2, 4, 1.5))
	elseif id == "Safe" then
		local site = DepthMap.take(ctx.sites)
		local safe = World.part(ctx, "Safe", site, Vector3.new(3, 3, 3), "Safe")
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
		grid = ctx.sites.floor ~= nil,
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
	local screen = World.part(ctx, "Briefing", Capsule.Origin * SCREEN, Vector3.new(4, 2.4, 0.24), nil, "20262D")
	local gui = Instance.new("SurfaceGui")
	gui.Face, gui.CanvasSize, gui.Parent = Enum.NormalId.Back, Vector2.new(450, 270), screen
	local label = Instance.new("TextLabel")
	label.Size, label.TextSize, label.Font = UDim2.fromScale(1, 1), 28, Enum.Font.GothamBold
	label.TextColor3, label.BackgroundTransparency, label.Parent = Color3.fromHex("65F5BE"), 1, gui
	ctx.screen = label
	for _, r in ctx.jobs.list do
		build(r)
	end
	publish()
end

local function escort(now: number, a: any)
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
		if now > a.cry then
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
	if x * x + z * z < 10 ^ 2 and Capsule.Contains(root.Position) then
		a.part:Destroy()
		ctx.intern = nil
		add("Intern")
		return
	end
	if not a.path or (u - x) ^ 2 + (v - z) ^ 2 < 3 ^ 2 then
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
			add("Feeding", true)
			ctx.feeder = nil
			return
		end
		local x, z = Creatures.Map(root.Position)
		local m = Creatures.Closest(ctx.monster, x, z)
		if m and (m.x - x) ^ 2 + (m.z - z) ^ 2 <= 7 ^ 2 and m.mode ~= "Gone" and Grid.sees(ctx.sites.floor, m, { x = x, z = z }) then
			Creatures.Trip(m.x, m.z, 2, 2, "Trip", ctx.feeder)
			add("Feeding")
			ctx.feeder = nil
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
