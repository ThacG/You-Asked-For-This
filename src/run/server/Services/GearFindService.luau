--!strict
-- The found copy of a contract: a single item or ability of the shop, far from the capsule. This lays it down and lets one person take it.
-- What lies where is in GearFinds, what becomes of it in GearService, how it looks in GearFindController.
-- In Studio the Workspace attribute DevGearFind forces one by its id, or "Off".
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Depth = require(script.Parent.DepthService)
local DepthMap = require(script.Parent.Parent.DepthMap)
local Finds = require(ReplicatedStorage.Run.GearFinds)
local Gear = require(ReplicatedStorage.Common.Gear)
local GearService = require(script.Parent.GearService)
local StateService = require(script.Parent.StateService)
local World = require(script.Parent.DepthWorld)

local GearFindService = {}

local function lay(ctx: any)
	local sheet, wish = ctx.sheet, World.dev("GearFind")
	if wish == "Off" or sheet.extra or sheet.story or sheet.shift or GearService.Taken(sheet.depth) then
		return
	end
	local id, where = Finds.roll(sheet.seed, sheet.hard or Finds.Middle)
	local wished = Gear.get(wish)
	id = if wished and wished.ready and wished.rarity ~= "Mythic" then wished.id else id
	local row = Gear.get(id)
	local site = if row then DepthMap.far(ctx.sites, where) else nil
	if not row or not site then
		return
	end
	local part = World.part(ctx, Finds.Tag, site, Vector3.new(2, 2, 2))
	part:ClearAllChildren() -- every screen draws it by itself
	part.Transparency = 1
	part:SetAttribute("Copy", row.id)
	local gone = false
	World.prompt(ctx, part, `{row.name} · {row.rarity}`, "Take", 0.5, function(player)
		if gone then
			return
		end
		local why = GearService.Lend(player, row.id, sheet.depth)
		if why then
			StateService.Tell(player, why)
			return
		end
		gone = true
		StateService.Tell(player, "Note", { title = `FOUND: {string.upper(row.name)}`, line = "Works once. Head office wants it back after the run.", sign = "good" })
		part:Destroy()
	end)
	part:AddTag(Finds.Tag)
end

Depth.Find = lay

return GearFindService
