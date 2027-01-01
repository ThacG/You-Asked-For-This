--!strict
-- What goes wrong while a contract runs. Workload says how many troubles there are and which, Trouble how the alarm climbs, and here each
-- one happens: the hunters hurry, lamps go off, a shutter comes down, somebody else turns up, or the target gets a beeper.
local Players = game:GetService("Players")
local Run = game:GetService("ReplicatedStorage").Run
local Fit = require(Run.Fit)
local Settings = require(Run.RunConfig).Trouble
local Workload = require(Run.Workload)
local Trouble = require(script.Parent.Parent.Trouble)
local Body = require(script.Parent.Parent.Body)
local World = require(script.Parent.DepthWorld)
local Creatures = require(script.Parent.CreatureService)
local Smash = require(script.Parent.SmashService)
local State = require(script.Parent.StateService)
local Service = {}
local ctx: any

local LAMPS = 6 -- with fewer out there nobody would notice
local TRIAL = 10 -- seconds between two troubles that were asked for in Studio

local function shut(): boolean -- false as long as somebody stands in the doorway
	local rect = ctx.gate
	for _, p in Players:GetPlayers() do
		local root = Body.root(p)
		if root then
			local x, z = Creatures.Map(root.Position)
			if math.abs(x - rect.x) < rect.w / 2 + 4 and math.abs(z - rect.z) < rect.d / 2 + 4 then
				return false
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
		if ctx ~= mine or not door.Parent then
			return
		end
		door:Destroy()
		Smash.Wall(rect, false)
		Creatures.Reroute()
		ctx.sites.floor = ctx.original
	end)
	return true
end

-- Every third block of lamps out there. The way home keeps its light.
local function lamps(): { Light }
	local list = {}
	for _, lamp in ctx.map.folder:GetDescendants() do
		if lamp:IsA("Light") and lamp.Parent and lamp.Parent:IsA("BasePart") and lamp.Parent:GetAttribute("State") ~= "Exit" then
			local x, z = Creatures.Map(lamp.Parent.Position)
			if x * x + z * z > ctx.sites.safe ^ 2 and (math.floor(x / 40) + math.floor(z / 40) + ctx.sheet.seed) % 3 == 0 then
				table.insert(list, lamp)
			end
		end
	end
	return list
end

local function dark()
	for _, lamp in lamps() do
		lamp.Enabled = false;
		(lamp.Parent :: BasePart):SetAttribute("Out", true) -- every client runs the ceiling lamps itself, see MoodController
	end
end

-- One more monster that fits in here and is not here yet.
local function helper(): string?
	local sheet = ctx.sheet
	local monster = sheet.monster and sheet.monster.id
	for _, id in if workspace:GetAttribute("DevDinosaur") == "Off" then {} else Fit.company(sheet.spec.location, monster or "", 6, sheet.seed + 998) do
		if not table.find(sheet.company or {}, id) then
			return id
		end
	end
	return nil
end

-- Each answers whether it happened. What did not is tried again with the next step.
local ACTS = {
	Hurry = function(): boolean
		Creatures.Trouble = 1
		World.tell("TroubleHurry")
		return true
	end,
	Dark = function(): boolean
		dark()
		World.tell("TroubleDark")
		return true
	end,
	Shutter = function(): boolean
		if not shut() then
			return false
		end
		World.tell("TroubleShutter")
		return true
	end,
	Help = function(): boolean
		Creatures.Bring({ id = ctx.helper, form = "Whole", scale = 1 }, ctx.sheet.seed + 998, true)
		World.tell("Reinforcements", ctx.helper)
		return true
	end,
	Beacon = function(): boolean
		ctx.beacon = 0
		World.tell("TroubleBeacon")
		return true
	end,
} :: { [string]: () -> boolean }

local function publish()
	local most = ctx and #ctx.troubles or 0
	State.Set("TroubleMost", if most > 0 then most else nil)
	State.Set("Trouble", if most > 0 then ctx.struck else nil)
end

-- For testing in Studio: DevTrouble is "Off" or a list such as "Dark,Shutter". Those strike one after the other, soon after the doors open.
local function choose(can: { [string]: boolean }): { string }
	local wish = World.dev("Trouble")
	if wish == "Off" then
		return {}
	end
	local asked = {}
	for id in string.gmatch(wish or "", "%a+") do
		if can[id] and not table.find(asked, id) and #asked < #Workload.Strikes then
			table.insert(asked, id)
		end
	end
	ctx.trial = #asked > 0
	return if ctx.trial then asked else Workload.pick(ctx.level, ctx.sheet.seed, ctx.load.troubles, can)
end

function Service.Load(context: any)
	ctx = context
	Creatures.Alert = nil
	Creatures.Trouble = 0
	if not ctx then
		publish()
		return
	end
	ctx.heat, ctx.struck = Trouble.new(), 0
	ctx.original = ctx.sites.floor
	ctx.gate, ctx.detour = Trouble.gate(ctx.map.layout, ctx.map.plan, if ctx.lock then ctx.lock.crate else ctx.map.plan.chicken)
	ctx.helper = helper()
	local hunted = Creatures.First() ~= nil
	ctx.troubles = choose({
		Hurry = hunted, Beacon = hunted, Help = ctx.helper ~= nil, Shutter = ctx.gate ~= nil,
		Dark = not table.find(ctx.sheet.twists or {}, "Blackout") and #lamps() >= LAMPS,
	})
	publish()
	Creatures.Alert = function(loud)
		if ctx and ctx.live and ctx.open then
			Trouble.noise(ctx.heat, workspace:GetServerTimeNow(), loud)
		end
	end
end

function Service.Step(now: number, caught: boolean, target: Model)
	if not ctx or #ctx.troubles == 0 then
		return
	end
	local alarm = Trouble.step(ctx.heat, now - ctx.opened, ctx.sheet.seconds, ctx.unsealed, ctx.stolen, caught)
	local due = if ctx.trial then math.min(#ctx.troubles, math.floor((now - ctx.opened) / TRIAL)) else Workload.struck(#ctx.troubles, alarm)
	if ctx.struck < due and ACTS[ctx.troubles[ctx.struck + 1]]() then -- one per step
		ctx.struck += 1
		publish()
	end
	if ctx.beacon and now >= ctx.beacon then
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
