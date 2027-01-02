--!strict
-- The found copy of a contract: a single item or ability of the shop, far from the capsule. This lays it down and lets one person take it.
-- What lies where is in GearFinds, what becomes of it in GearService, how it looks in GearFindController.
-- In Studio the Workspace attribute DevGearFind forces one by its id, in a locker with "LunchBreak:Locker", or none with "Off".
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Parent.Body)
local Depth = require(script.Parent.DepthService)
local DepthMap = require(script.Parent.Parent.DepthMap)
local Finds = require(ReplicatedStorage.Run.GearFinds)
local Gear = require(ReplicatedStorage.Common.Gear)
local GearService = require(script.Parent.GearService)
local StateService = require(script.Parent.StateService)
local World = require(script.Parent.DepthWorld)

local GearFindService = {}

local function body(ctx: any, row: Gear.Row, at: any): BasePart
	local part = World.part(ctx, Finds.Tag, at, Vector3.new(2, 2, 2))
	part:ClearAllChildren() -- every screen draws it by itself
	part.Transparency = 1
	part:SetAttribute("Copy", row.id)
	return part
end

-- It is theirs, if they have room for it. Whoever calls this has made sure that they are right beside it.
local function give(ctx: any, row: Gear.Row, part: BasePart, player: Player): boolean
	local why = GearService.Lend(player, row.id, ctx.sheet.depth)
	if why then
		StateService.Tell(player, why)
		return false
	end
	StateService.Tell(player, "Note", { title = `FOUND: {string.upper(row.name)}`, line = "Works once. Head office wants it back after the run.", sign = "good" })
	part:SetAttribute("By", player.UserId) -- it was taken and not cleared away, so it is heard
	part:ClearAllChildren()
	task.delay(0.05, part.Destroy, part) -- a moment later, so that every screen has the mark before the thing is gone
	return true
end

-- On the floor, for whoever holds the button.
local function open(ctx: any, row: Gear.Row, at: any)
	local part, gone = body(ctx, row, at), false
	World.prompt(ctx, part, `{row.name} · {row.rarity}`, "Take", 0.5, function(player)
		gone = gone or give(ctx, row, part, player)
	end)
	part:AddTag(Finds.Tag)
end

-- In a locker, for whoever gets into it. Nobody has to choose between hiding and taking: one button does both. A locker that is smashed
-- drops it on the floor. one: a gadget of the map, which PlaceService runs. It also checks who is close enough to get in.
local function stow(ctx: any, row: Gear.Row, one: any)
	local home: BasePart = one.part
	local part, gone = body(ctx, row, one.stand * CFrame.new(0, 4.5, -4.4)), false
	local prompt = home:FindFirstChildWhichIsA("ProximityPrompt", true) :: ProximityPrompt?
	local links: { RBXScriptConnection } = {}
	local function clear()
		gone = true
		for _, link in links do
			link:Disconnect()
		end
		if prompt then
			prompt.ObjectText = ""
		end
	end
	if prompt then
		prompt.ObjectText = `{row.name} · {row.rarity}`
	end
	table.insert(links, home:GetAttributeChangedSignal("Taken"):Connect(function()
		local id = home:GetAttribute("Taken")
		local player = if type(id) == "number" then Players:GetPlayerByUserId(id) else nil
		if not gone and player and World.there(ctx, player) and Body.near(player, part.Position, 8) and give(ctx, row, part, player) then
			clear()
		end
	end))
	table.insert(links, home:GetPropertyChangedSignal("CanCollide"):Connect(function()
		if not gone and ctx.live and not home.CanCollide then
			clear()
			part:Destroy()
			open(ctx, row, one.stand * CFrame.new(0, 1, 0))
		end
	end))
	part:SetAttribute("Stowed", true)
	part:AddTag(Finds.Tag)
end

local function lay(ctx: any)
	local sheet, wish = ctx.sheet, World.dev("GearFind")
	if wish == "Off" or sheet.extra or sheet.story or sheet.shift or GearService.Taken(sheet.depth) then
		return
	end
	local id, where, stowed = Finds.roll(sheet.seed, sheet.hard or Finds.Middle)
	local name, spot = string.match(wish or "", "^(%a+):?(%a*)$")
	local wished = Gear.get(name)
	if wished and wished.ready and wished.rarity ~= "Mythic" then
		id, stowed = wished.id, spot == "Locker"
	end
	local row = Gear.get(id)
	if not row then
		return
	end
	local locker = if stowed then DepthMap.locker(ctx.sites, ctx.map.plan, ctx.map.gadgets, where) else nil
	if locker then
		stow(ctx, row, locker)
		return
	end
	local site = DepthMap.far(ctx.sites, where)
	if site then
		open(ctx, row, site)
	end
end

Depth.Find = lay

return GearFindService
