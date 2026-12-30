--!strict
local Players = game:GetService("Players")
local Run = game:GetService("ReplicatedStorage").Run
local Settings = require(Run.RunConfig).Trouble
local Trouble = require(script.Parent.Parent.Trouble)
local Body = require(script.Parent.Parent.Body)
local World = require(script.Parent.DepthWorld)
local Creatures = require(script.Parent.CreatureService)
local Smash = require(script.Parent.SmashService)
local State = require(script.Parent.StateService)
local Service = {}
local ctx: any
local function shut()
	local rect = ctx.gate
	if not rect then
		return
	end
	for _, p in Players:GetPlayers() do
		local root = Body.root(p)
		if root then
			local x, z = Creatures.Map(root.Position)
			if math.abs(x - rect.x) < rect.w / 2 + 4 and math.abs(z - rect.z) < rect.d / 2 + 4 then
				return
			end
		end
	end
	local door = World.part(ctx, "Shutter", rect, Vector3.new(rect.w, 10, rect.d), "Detour", "C92F2F")
	door.CanCollide, door.CanQuery = true, true
	Smash.Wall(rect, true)
	Creatures.Reroute()
	ctx.sites.floor = ctx.detour
	local mine = ctx
	World.prompt(ctx, door, "Emergency exit", "Override", 3, function()
		if ctx ~= mine then
			return
		end
		door:Destroy()
		Smash.Wall(rect, false)
		Creatures.Reroute()
		ctx.sites.floor = ctx.original
	end)
end

local function dark()
	local rooms = ctx.map.rooms or {}
	for i, room in rooms do
		if type(i) == "number" and i % 3 == ctx.sheet.seed % 3 then
			room:SetAttribute("LampFailure", true)
			for _, lamp in room:GetDescendants() do
				if lamp:IsA("Light") then
					lamp.Enabled = false
				end
			end
		end
	end
	for _, lamp in ctx.map.folder:GetDescendants() do
		if lamp:IsA("Light") and lamp.Parent and lamp.Parent:IsA("BasePart") then
			local x, z = Creatures.Map(lamp.Parent.Position)
			if x * x + z * z > ctx.sites.safe ^ 2 and (math.floor(x / 40) + math.floor(z / 40) + ctx.sheet.seed) % 3 == 0 then
				lamp.Enabled = false
			end
		end
	end
end

function Service.Load(context: any)
	ctx = context
	Creatures.Alert = nil
	Creatures.Trouble = 0
	State.Set("Trouble", if ctx then 0 else nil)
	if not ctx then
		return
	end
	ctx.heat, ctx.beacon = Trouble.new(), 0
	if ctx.map.plan then
		ctx.original = ctx.sites.floor
		ctx.gate, ctx.detour = Trouble.gate(ctx.map.layout, ctx.map.plan, if ctx.lock then ctx.lock.crate else ctx.map.plan.chicken)
	end
	Creatures.Alert = function(loud)
		if ctx and ctx.live and ctx.open then
			Trouble.noise(ctx.heat, workspace:GetServerTimeNow(), loud)
		end
	end
end

function Service.Step(now: number, caught: boolean, target: Model)
	if not ctx then
		return
	end
	local old = ctx.heat.level
	local level = Trouble.step(ctx.heat, now - ctx.opened, ctx.sheet.seconds, ctx.unsealed, ctx.stolen, caught)
	if level > old then
		State.Set("Trouble", level)
		Creatures.Trouble = level
		if old < 2 and level >= 2 then
			local id = if ctx.sheet.monster and ctx.sheet.monster.id == "Zombie" then "Skeleton" else "Zombie"
			if ctx.map.calm and workspace:GetAttribute("DevDinosaur") ~= "Off" then
				Creatures.Bring({ id = id, form = "Whole", scale = 1 }, ctx.sheet.seed + 998, true)
				World.tell("Reinforcements", id)
			elseif ctx.more then
				ctx.more()
				World.tell("Reinforcements", "Trolley")
			end
		end
		if old < 3 and level >= 3 then
			dark()
			shut()
		end
	end
	if level == 4 and now >= ctx.beacon then
		ctx.beacon = now + Settings.Beacon
		local pos = target:GetPivot().Position
		local offset = Vector3.new(math.sin(now), 0, math.cos(now)) * 6
		local x, z = Creatures.Map(pos + offset)
		ctx.signal = if x * x + z * z > 34 ^ 2 then { x = x, z = z } else nil
		if ctx.signal then
			Creatures.Noise("Clatter", pos + offset, 850)
		end
	end
end
return Service
