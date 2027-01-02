--!strict
-- Owns one stop. The director supplies the live roster and the run purse.
local Run = game:GetService("ReplicatedStorage").Run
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
local DepthMap = require(script.Parent.Parent.DepthMap)
local Access = require(script.Parent.Parent.DepthAccess)
local CareService = require(script.Parent.CareService)
local Depth = {}
local ctx: any
Depth.Locked = Lock.Locked
Depth.Pen = nil :: ((any) -> ())? -- lays down the red pen, see PenService
Depth.Find = nil :: ((any) -> ())? -- lays down an item or ability to find, see GearFindService
function Depth.Hurt(player: Player)
	Jobs.Hurt(player)
	CareService.Hurt(player)
end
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

-- Before any loot lies around: is there anything extra, and where does a lock go?
function Depth.Plan(map: any, sheet: any)
	ctx = World.new(map, sheet)
	State.Set("DepthReport", nil)
	Storage.Depth(ctx)
	sheet.depthOn = ctx ~= nil
	if not ctx then
		return
	end
	Lock.Plan(ctx)
	Nerve.Load(ctx)
end

-- Where the lock has its things, so that no trap lies there.
function Depth.Spots(): { { x: number, z: number } }
	local lock = ctx and ctx.lock
	local list = {}
	if lock then
		table.insert(list, { x = lock.crate.x, z = lock.crate.z })
		for _, part in lock.parts do
			table.insert(list, { x = part.x, z = part.z })
		end
	end
	return list
end

-- taken: where the task, the traps and the finds of this map are.
function Depth.Build(bird: Model, prompt: ProximityPrompt, release: () -> (), taken: { { x: number, z: number } })
	Lock.Build(bird, prompt, release)
	if not ctx then
		return
	end
	DepthMap.avoid(ctx.sites, taken, 5)
	Tools.Load(ctx)
	Jobs.Load(ctx)
	Trouble.Load(ctx)
	if Depth.Pen then
		Depth.Pen(ctx) -- last, so that everything else lies where it always did
	end
	if Depth.Find then
		Depth.Find(ctx)
	end
end

-- More time on the clock.
function Depth.Extend(seconds: number)
	if ctx and ctx.open then
		ctx.deadline += seconds
	end
end

function Depth.Open(now: number, deadline: number)
	if ctx then
		ctx.open, ctx.deadline, ctx.opened = true, deadline, now
		if ctx.machine then
			ctx.machine:Destroy()
		end
		Tools.Open()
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

-- base: what the contract itself paid. Returns what the side jobs add to it.
function Depth.Settle(base: number): number
	if not ctx or ctx.settled then
		return 0
	end
	ctx.settled = true
	local report = DepthPay.receipt(Storage.Ledger().items, ctx.old, ctx.jobsPay or 0, ctx.sheet.pay, base)
	State.SetTable("DepthReport", report)
	return report.Jobs
end
return Depth
