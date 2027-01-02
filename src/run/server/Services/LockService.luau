--!strict
local Run = game:GetService("ReplicatedStorage").Run
local Config = require(Run.RunConfig)
local Pieces = require(Run.DepthPieces)
local RunText = require(Run.RunText)
local Lock = require(script.Parent.Parent.Lock)
local Pings = require(script.Parent.Parent.Pings)
local Print = require(script.Parent.Parent.SmallPrint)
local Body = require(script.Parent.Parent.Body)
local Creatures = require(script.Parent.CreatureService)
local Storage = require(script.Parent.StorageService)
local Kinds = require(script.Parent.Parent.Creatures.Kinds)
local State = require(script.Parent.StateService)
local World = require(script.Parent.DepthWorld)
local Visitors = require(script.Parent.VisitorService)
local Service = {}
local ctx: any

function Service.Unload()
	ctx = nil
	State.Set("Lock", nil)
end

function Service.Plan(context: any)
	if not context then
		return
	end
	local sheet, wish = context.sheet, World.dev("Lock")
	if sheet.task ~= "Catch" or not (wish or context.load.lock) or not Lock.fits(sheet.spec.target) then
		return
	end
	local kind = Lock.choose(sheet.seed, sheet.spec.location, sheet.spec.target, sheet.monster and sheet.monster.form == "Outside", wish)
	if not kind then
		return
	end
	local lock = Lock.new(kind, context.crew, context.sites)
	if not lock then
		return
	end
	context.lock, ctx = lock, context
	sheet.seconds = Config.lockTime(sheet.seconds, Lock.measure(lock, ctx.sites))
end

function Service.Locked(): boolean
	return ctx ~= nil and not ctx.lock.open
end

local function update()
	local s = ctx.lock
	local part = ctx.crate
	Pieces.light(part, if s.open then "mint" elseif s.have > 0 then "yellow" else "red")
	part:SetAttribute("DepthLabel", if s.open then "OPEN" elseif s.kind == "Bait" then "Lay bait" else RunText.LockSigns[s.kind])
	if not s.open then
		State.SetTable("Lock", { kind = s.kind, have = s.have, need = s.need })
		return
	end
	State.Set("Lock", nil)
	for _, obj in ctx.lockObjects do
		if obj.Name == "Generator" and obj.Parent then
			World.done(obj) -- it runs on, in its place
		else
			obj:Destroy()
		end
	end
	for i, id in ctx.deposits do
		local p = s.parts[(i - 1) % #s.parts + 1]
		local to = if i <= 5 then Vector3.new(s.crate.x + math.cos(i * 1.25), 0, s.crate.z + math.sin(i * 1.25)) else Vector3.new(p.x, 0, p.z)
		Storage.Return(id, ctx.map.place(to).Position)
	end
	ctx.prompt.Enabled = true
	ctx.bird.Parent = ctx.map.folder
	Creatures.Release(s.crate)
	ctx.release()
	ctx.unsealed = true
	World.tell("Unlocked")
	task.delay(2, part.Destroy, part)
end

-- The jaw of the nutcracker at the crate of the target. True when there was a lock there, and now there is none.
function Service.Crack(x: number, z: number): boolean
	if not Service.Locked() or not ctx.crate or (ctx.lock.crate.x - x) ^ 2 + (ctx.lock.crate.z - z) ^ 2 > Kinds.Drum.locks ^ 2 then
		return false
	end
	ctx.lock.open = true
	update()
	return true
end
Visitors.Crack = Service.Crack

local function objective(name: string, site: any, size: Vector3, label: string): BasePart
	local part = World.part(ctx, name, site, size, label)
	part:SetAttribute("MainJob", true)
	table.insert(ctx.lockObjects, part)
	return part
end

function Service.Build(bird: Model, prompt: ProximityPrompt, release: () -> ())
	if not ctx then
		release()
		return
	end
	local s = ctx.lock
	ctx.release, ctx.bird, ctx.prompt = release, bird, prompt
	ctx.deposits, ctx.lockObjects = {}, {}
	prompt.Enabled = false
	bird.Parent = game:GetService("ServerStorage")
	bird:PivotTo(ctx.map.place(Vector3.new(s.crate.x, 1.5, s.crate.z)))
	Creatures.Confine()
	local bait = s.kind == "Bait"
	local crate = World.part(ctx, if bait then "BaitTray" else "TargetCrate", s.crate, if bait then Vector3.new(4, 0.6, 3) else Vector3.new(5, 5, 5), "Target")
	crate:SetAttribute("MainJob", true)
	ctx.crate = crate
	if s.kind == "Code" then
		World.code(ctx, crate, "Crate", Print.code(ctx.sheet.seed + 45, s.need), function(n)
			s.have, s.open = n, n == s.need
			update()
		end, function(p)
			State.Tell(p, "WrongCode")
			Creatures.Noise("Clatter", crate.Position, 100)
		end, s.parts)
	elseif s.kind == "Weight" then
		local scale = objective("Scale", crate.CFrame * CFrame.new(0, -2, 3.75), Vector3.new(3, 1, 2), "Scale")
		World.prompt(ctx, scale, "Loan loot", "Weigh", 0.4, function(p)
			local item = Storage.Held(p)
			if not item or item.owner ~= p.UserId or item.value <= 0 or s.used[item.id] or ctx.old[item.id] then
				State.Tell(p, if item and ctx.old[item.id] then "ScaleOld" else "ScaleEmpty")
				return
			end
			local id = Storage.Steal(p)
			if id and Lock.add(s, id, item.value) then
				table.insert(ctx.deposits, id)
				update()
			end
		end)
		for _, p in s.parts do
			local _, weight = Storage.Spawn("Mug", Config.ScaleUnit, ctx.map.place(Vector3.new(p.x, 0.45, p.z)), true)
			if weight then
				weight:SetAttribute("MainJob", true)
				weight:SetAttribute("DepthLabel", "Scale weight")
			end
		end
	else
		local generator = s.kind == "Generators"
		local id = if generator then "Generator" elseif bait then "Bait" else "CardHolder"
		local label = if generator then "Generator" elseif bait then ctx.sheet.spec.target .. " bait" else "Keycard"
		for i, p in s.parts do
			local part = objective(id, p, if generator then Vector3.new(4, 4, 3) else Vector3.new(2, 2, 1), label)
			World.prompt(ctx, part, label, if generator then "Start" else "Take", if generator then Config.StartGenerator else 0.4, function()
				if Lock.add(s, i) then
					if generator then
						Creatures.Noise("Clatter", part.Position, 155)
						World.done(part, "mint")
					else
						part:Destroy()
					end
					update()
				end
			end)
		end
		if not bait then -- whoever tries the crate itself is shown where to go
			World.prompt(ctx, crate, "Crate", "Open", 0, function(p)
				for _, obj in ctx.lockObjects do
					if obj.Parent and obj:GetAttribute("DepthLabel") then
						obj:SetAttribute("Ping", workspace:GetServerTimeNow() + 20)
						Pings.add(obj, obj.Position, workspace:GetServerTimeNow() + 20)
					end
				end
				State.Tell(p, if generator then "CratePower" else "CrateCards")
			end)
		end
		if bait then
			World.prompt(ctx, crate, "Bait tray", "Lay bait", 0.5, function(p)
				if Lock.lay(s) then
					update()
				else
					State.Tell(p, "NeedBait")
				end
			end)
		elseif not generator then
			local hunter = Creatures.First()
			if hunter then
				local card = objective("HunterCard", hunter.model:GetPivot() * CFrame.new(0, 1, 2), Vector3.new(1, 1.5, 0.2), "Keycard")
				ctx.card, ctx.guard = card, hunter
				card:AddTag("Glide")
				World.prompt(ctx, card, "Hunter card", "Swipe", 0.4, function(p)
					local root = Body.root(p)
					if not root then
						return
					end
					local back = hunter.model:GetPivot():PointToObjectSpace(root.Position).Z > 0
					if not (hunter :: any).gone and not hunter.model:GetAttribute("DownUntil") and (not back or p:GetAttribute("Gait") ~= "Sneak") then
						State.Tell(p, "SneakCard")
						return
					end
					if Lock.add(s, 0) then
						ctx.card = nil
						card:Destroy()
						update()
					end
				end)
			end
		end
	end
	update()
end

function Service.Step()
	if Service.Locked() and ctx.card then
		local a = ctx.guard
		if a.gone then -- the red pen crossed it out: its card stays where it was, and nobody has to sneak any more
			return
		elseif not a.model.Parent then
			ctx.card:Destroy()
			ctx.card = nil
			return
		end
		ctx.card.CFrame = a.model:GetPivot() * CFrame.new(0, 1, 2)
	end
end
return Service
