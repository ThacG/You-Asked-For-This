--!strict
-- Owns one stop. The director supplies the live roster and the run purse.
local Run = game:GetService("ReplicatedStorage").Run
local Config = require(Run.RunConfig)
local DepthPay = require(script.Parent.Parent.DepthPay)
local World = require(script.Parent.DepthWorld)
local State = require(script.Parent.StateService)
local Storage = require(script.Parent.StorageService)
local Creatures = require(script.Parent.CreatureService)
local Trouble = require(script.Parent.TroubleService)
local Lock = require(script.Parent.LockService)
local Jobs = require(script.Parent.JobService)
local Tools = require(script.Parent.ToolService)
local Nerve = require(script.Parent.NerveService)
local Capsule = require(script.Parent.CapsuleService)
local Body = require(script.Parent.Parent.Body)
local Access = require(script.Parent.Parent.DepthAccess)
local Depth = {}
local ctx: any
Depth.Locked = Lock.Locked
Depth.Hurt = Jobs.Hurt
Depth.Use = Tools.Use
Depth.Blocked = Nerve.Blocked

function Depth.Bind(member: (Player) -> boolean, run: () -> any, allowed: (Player) -> boolean)
	World.Member = member
	World.Phase = function()
		local current = run()
		return current and current.phase
	end
	Tools.Buy = function(p, price, give)
		local current = run()
		if not current or current.phase ~= "Travel" or not member(p) or not allowed(p) then
			return false
		end
		if current.pot < price then
			State.Tell(p, "ToolShort")
			return false
		end
		if not give() then
			return false
		end
		current.pot -= price
		return true
	end
	Storage.Sound = function(at, loud)
		Creatures.Noise("Clatter", at, loud)
	end
end

function Depth.Remove(p: Player, down: boolean)
	if not ctx then
		return
	end
	Access.remove(ctx.access, p)
	Storage.RemoveHelper(p)
	Tools.Remove(p)
	if ctx.live and ctx.open then
		Jobs.Remove(p, down)
	end
end

function Depth.Reset()
	if ctx then
		ctx.live = false
	end
	Trouble.Load(nil)
	Lock.Unload()
	Jobs.Unload()
	Tools.Close()
	Storage.Depth(nil)
	Nerve.Load(nil)
	ctx = nil
end

function Depth.Plan(map: any, sheet: any, count: number): number
	ctx = World.new(map, sheet)
	State.Set("DepthReport", nil)
	Storage.Depth(ctx)
	sheet.depthOn = ctx ~= nil
	if not ctx then
		return count
	end
	ctx.count = count
	Lock.Plan(ctx)
	sheet.seconds = math.max(sheet.seconds, Config.DepthTime)
	Nerve.Load(ctx)
	return count - math.min(5, math.ceil(count / 2))
end

function Depth.Build(bird: Model, prompt: ProximityPrompt, release: () -> (), addThreat: any)
	Lock.Build(bird, prompt, release)
	if not ctx then
		return
	end
	Tools.Load(ctx)
	Jobs.Load(ctx)
	Storage.LocalLoot(ctx, ctx.count)
	if not ctx.map.calm then
		ctx.more = function()
			addThreat("Trolley", { axis = "X", from = -31, to = 31, period = 5, lane = 45 })
		end
	end
	Trouble.Load(ctx)
end

function Depth.Open(now: number, deadline: number)
	if ctx then
		ctx.open, ctx.deadline, ctx.opened = true, deadline, now
		if ctx.machine then
			ctx.machine:Destroy()
		end
	end
end

function Depth.Step(now: number, caught: boolean, bird: Model)
	if not ctx or not ctx.live then
		return
	end
	Trouble.Step(now, caught, bird)
	Storage.Step(now)
	Tools.Step(now)
	Jobs.Step(now)
	Lock.Step()
end

function Depth.Finish(won: boolean, crew: { Player }, now: number)
	if not ctx then
		return
	end
	ctx.live = false
	local all = true
	for _, p in crew do
		local root = Body.root(p)
		if not root or not Capsule.Contains(root.Position) then
			all = false
		end
	end
	ctx.jobsPay = Jobs.Finish(won, all, ctx.deadline - now)
	Tools.Close()
	Jobs.Unload()
	Lock.Unload()
	Trouble.Load(nil)
	Nerve.Load(nil)
	for _, part in ctx.parts do
		part:Destroy()
	end
	table.clear(ctx.parts)
	ctx.access = Access.new()
end

function Depth.Factor(): number
	return if ctx then Config.TargetShare else 1
end

function Depth.Settle(base: number): number
	if not ctx or ctx.settled then
		return 0
	end
	ctx.settled = true
	local report = DepthPay.settle(Storage.Ledger().items, ctx.old, ctx.sheet.depth, ctx.jobsPay, base)
	State.SetTable("DepthReport", report)
	Storage.Publish()
	return report.Jobs
end
return Depth
