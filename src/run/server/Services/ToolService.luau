--!strict
local Players = game:GetService("Players")
local Run = game:GetService("ReplicatedStorage").Run
local Tools = require(Run.Tools)
local RackService = require(script.Parent.RackService)
local Jobs = require(Run.Jobs)
local Body = require(script.Parent.Parent.Body)
local DepthMap = require(script.Parent.Parent.DepthMap)
local Grid = require(script.Parent.Parent.Creatures.Grid)
local Capsule = require(script.Parent.CapsuleService)
local Creatures = require(script.Parent.CreatureService)
local Storage = require(script.Parent.StorageService)
local World = require(script.Parent.DepthWorld)
local State = require(script.Parent.StateService)
local Tally = require(script.Parent.Parent.Tally)
local Perks = require(game:GetService("ServerScriptService").Common.Perks)
local MACHINE = CFrame.new(6.35, 1.6, -6.36) -- under the status board, opposite the rack
-- The tools against trouble: out of cabinets, into a pocket. Those of the tasks stand on a rack and belong to RackService. Both share the
-- list, the waiting, the aiming, the remote and the button.
local Service = {}
local ctx: any
local devices: { any } = {}
local stock: { [number]: any } = {}
local used = 0
Service.Buy = nil :: ((Player, number, () -> boolean) -> boolean)?
Service.Write = nil :: ((Player, number) -> ())? -- somebody wants to use the red pen
Service.Photo = nil :: ((Player, any) -> ())?
Service.Snap = nil :: ((Vector3, Vector3) -> boolean)? -- set by ContractService: a flash goes off here and points there

local function give(p: Player, name: string): boolean
	local id = Storage.Give(p, "Tool" .. name)
	if not id then
		return false
	end
	stock[id] = Tools.new(name)
	return true
end

-- The red pen is a tool as well, but it lies out there: with this it has its button and ends with the contract, see PenService.
function Service.Lend(id: number, name: string)
	stock[id] = Tools.new(name)
end

function Service.Load(context: any)
	ctx = context
	table.clear(stock)
	table.clear(devices)
	if not ctx then
		return
	end
	local forced = World.dev("Tool")
	if forced == "Off" then
		return
	elseif forced and not table.find(Tools.Order, forced) then
		forced = nil
	end
	local picks = Tools.cabinets(ctx.sheet.seed, ctx.load.cabinets, forced)
	ctx.cameras = not (forced and Tools.List[forced] and forced ~= "Flash")
	for i, name in picks do
		local site = DepthMap.take(ctx.sites, false, 2)
		if not site then
			ctx.cameras = false
			break
		end
		local part = World.part(ctx, "ToolCabinet", site, Vector3.new(3, 5, 2), "Tools")
		local prompt = World.prompt(ctx, part, Tools.List[name].name, "Take", 0.35, function(p)
			if give(p, picks[i]) then
				World.done(part)
			end
		end)
		if i == 1 then
			ctx.camera = function()
				picks[1] = "Flash"
				prompt.ObjectText = Tools.List.Flash.name
				part:SetAttribute("DepthLabel", "Camera")
			end
		end
	end
	local machine = World.part(ctx, "Vending", Capsule.Origin * MACHINE, Vector3.new(1.92, 3.2, 1.28), "Supplies")
	local index = 1
	local list = if forced and Tools.List[forced] then { forced } else Tools.Order
	local buy = World.prompt(ctx, machine, "", "Buy", 0.3, function(p)
		local name = list[index]
		if Service.Buy then
			Service.Buy(p, Tools.List[name].price, function()
				return give(p, name)
			end)
		end
	end, true)
	local function label()
		local row = Tools.List[list[index]]
		buy.ObjectText = `{row.name} ${row.price}`
	end
	label()
	local cycle = World.prompt(ctx, machine, "Supplies", "Next tool", 0, function()
		index = index % #list + 1
		label()
	end, true)
	cycle.KeyboardKeyCode, cycle.GamepadKeyCode, cycle.UIOffset = Enum.KeyCode.R, Enum.KeyCode.ButtonY, Vector2.new(0, 75)
	ctx.machine = machine
end

-- As the doors open: a spare tool from the shop, when there is a pocket free for it.
function Service.Open()
	local random = Random.new(ctx.sheet.seed + 97)
	for _, p in Players:GetPlayers() do
		if (p:GetAttribute("BagSpareTool") or 0) > 0 and World.Member(p) and Storage.Free(p) and Perks.use(p, "SpareTool") then
			give(p, Tools.Order[random:NextInteger(1, #Tools.Order)])
		end
	end
end

function Service.Remove(p: Player)
	if not ctx then
		return
	end
	Storage.ReleaseTools(p, ctx)
	for i = #devices, 1, -1 do
		if devices[i].who == p then
			devices[i].part:Destroy()
			table.remove(devices, i)
		end
	end
	p:SetAttribute("ToolReady", nil)
	p:SetAttribute("ToolUses", nil)
end

function Service.Close()
	if not ctx then
		return
	end
	for _, item in Storage.Ledger().items do
		if stock[item.id] and (item.place == "World" or item.place == "Hand") then
			Storage.Discard(item)
		end
	end
	for _, p in Players:GetPlayers() do
		p:SetAttribute("ToolReady", nil)
		p:SetAttribute("ToolUses", nil)
	end
	for _, d in devices do
		d.part:Destroy()
	end
	Service.Load(nil)
end

local function clear(a: Vector3, b: Vector3): boolean
	if not ctx.sites.floor then
		local params = RaycastParams.new()
		params.RespectCanCollide = true
		return workspace:Raycast(a, b - a, params) == nil
	end
	local x, z = Creatures.Map(a)
	local u, v = Creatures.Map(b)
	return Grid.sees(ctx.sites.floor, { x = x, z = z }, { x = u, z = v })
end

-- Did it meet somebody, and how far away?
local function affect(p: Player, name: string, at: Vector3, aim: Vector3): (boolean, number)
	local row = Tools.List[name]
	local best, near = nil, math.huge
	if name == "Flash" and Service.Snap then
		Service.Snap(at, aim)
	end
	for _, target in Creatures.Subjects() do
		local pos = target.model:GetPivot().Position
		local delta = (pos - at) * Vector3.new(1, 0, 1)
		local range = delta.Magnitude
		if math.abs(pos.Y - at.Y) > 8 or not Tools.aim(name, range, delta.Unit:Dot(aim)) or not clear(at, pos) then
			continue
		end
		if name == "Flash" then
			if target.model:GetPivot().LookVector:Dot(-delta.Unit) < 0.25 then
				continue
			end
			if Service.Photo and range <= Jobs.Photo then
				Service.Photo(p, target)
			end
		end
		if name == "Flash" or name == "Crackers" then
			Creatures.Apply(target, p, row.source, row.hold, aim)
		elseif range < near then
			best, near = target, range
		end
	end
	if name == "Jam" or name == "Trap" or name == "Glove" then
		for _, other in Players:GetPlayers() do
			local root = Body.root(other)
			if
				not root
				or math.abs(root.Position.Y - at.Y) > 6
				or not World.ready(ctx, other)
				or (other == p and name ~= "Trap")
				or Capsule.Contains(root.Position)
			then
				continue
			end
			local delta = (root.Position - at) * Vector3.new(1, 0, 1)
			if delta.Magnitude < near and Tools.aim(name, delta.Magnitude, delta.Unit:Dot(aim)) and clear(at, root.Position) then
				best, near = other, delta.Magnitude
			end
		end
	end
	if typeof(best) == "Instance" then
		local root = Body.root(best)
		if root and name == "Glove" then
			root:ApplyImpulse(aim * root.AssemblyMass * 28)
			State.Tell(best, "ToolPush")
		else
			best:SetAttribute("SlowUntil", math.max(best:GetAttribute("SlowUntil") or 0, workspace:GetServerTimeNow() + Tools.Friendly))
			State.Tell(best, "ToolCaught")
		end
		if root and name == "Jam" then
			RackService.Drape(root, 4, 1.2, 1.9, Tools.Friendly)
		end
	elseif best then
		Creatures.Apply(best, p, row.source, row.hold, aim)
		if name == "Jam" then
			best.model:SetAttribute("Netted", workspace:GetServerTimeNow() + row.hold) -- CreatureController draws it
		end
	end
	return best ~= nil, near
end

-- id: of the item in the pocket, or "Kit" for what was borrowed from the rack.
function Service.Use(p: Player, id: any, yaw: any, extra: any)
	if id == "Kit" then
		RackService.Use(p, yaw, extra)
		return
	end
	if not ctx or not World.ready(ctx, p) or type(yaw) ~= "number" or not (math.abs(yaw) <= math.pi) then
		return
	end
	local item, root = Storage.Held(p), Body.root(p)
	if
		type(id) ~= "number"
		or not item
		or item.owner ~= p.UserId
		or not root
		or item.id ~= id
		or not stock[id]
		or p:GetAttribute("Carrying")
		or (stock[id].name ~= "Pen" and Capsule.Contains(root.Position))
	then
		return
	end
	local tool = stock[id]
	if tool.name == "Pen" then
		if Service.Write then
			Service.Write(p, id)
		end
		return
	end
	local name, now = tool.name, workspace:GetServerTimeNow()
	local aim, at = Vector3.new(math.sin(yaw), 0, math.cos(yaw)), root.Position
	local row = Tools.List[name]
	local hit, range = false, 0
	if name == "Duck" or name == "Trap" then
		local to = at + aim * row.reach
		while (to - at).Magnitude > 2 and not clear(at, to) do
			to -= aim * 2
		end
		local x, z = Creatures.Map(to)
		if x * x + z * z < (ctx.sites.safe + Tools.Radius) ^ 2 or not clear(at, to) or not Tools.use(tool, now) then
			return
		end
		local part = World.part(
			ctx,
			if name == "Trap" then "Staples" else "Decoy",
			{ x = x, z = z },
			if name == "Trap" then Vector3.new(3, 0.3, 3) else Vector3.new(1, 1, 1),
			name
		)
		table.insert(
			devices,
			{ part = part, who = p, name = name, ready = now + (if name == "Trap" then 0.8 else 0), stop = now + (if name == "Trap" then 90 else row.hold) }
		)
	else
		if not Tools.use(tool, now) then
			return
		end
		hit, range = affect(p, name, at, aim)
		if name == "Crackers" then
			Creatures.Noise("Clatter", at, Tools.Noise)
		end
	end
	used += 1 -- everybody sees and hears it, see ToolController
	p:SetAttribute("ToolUsed", `{name} {used} {if hit then math.floor(range) else -1} {math.floor(yaw * 100)}`)
	Tally.add(p, "Tool")
	if row.uses > 0 and tool.left == 0 then
		stock[id] = nil
		Storage.Discard(item)
	end
end

function Service.Step(now: number)
	if not ctx then
		return
	end
	for _, p in Players:GetPlayers() do
		local item = Storage.Held(p)
		local tool = item and stock[item.id]
		if tool or not p:GetAttribute("Kit") then -- otherwise RackService writes what was borrowed
			p:SetAttribute("ToolReady", if tool then tool.ready else nil)
			p:SetAttribute("ToolUses", if tool then tool.left else nil)
		end
	end
	for i = #devices, 1, -1 do
		local d = devices[i]
		if now < d.ready then
			continue
		end
		local at = d.part.Position + Vector3.yAxis * 2
		if now >= d.stop or (d.name == "Trap" and affect(d.who, d.name, at, Vector3.zero)) then
			d.part:Destroy()
			table.remove(devices, i)
		elseif d.name == "Duck" then
			d.ready = now + 1
			d.part:SetAttribute("Squeak", now)
			Creatures.Noise("Clatter", at, Tools.Noise)
		end
	end
end
return Service
