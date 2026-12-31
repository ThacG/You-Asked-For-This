--!strict
-- What the open places do. The desert: mounds to dig up and storms that bury new things. The graveyard: graves that trade. PlaceService runs this and hands over its tools.
-- Numbers are in Places, what lies where comes from Gadgets.hoards.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Body = require(script.Parent.Body)
local CapsuleService = require(script.Parent.Services.CapsuleService)
local CreatureService = require(script.Parent.Services.CreatureService)
local Gadgets = require(script.Parent.Backrooms.Gadgets)
local Ledger = require(script.Parent.Ledger)
local LootArt = require(ReplicatedStorage.Run.LootArt)
local Places = require(ReplicatedStorage.Run.Places)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local ShopDress = require(script.Parent.Maps.ShopDress)
local SmashService = require(script.Parent.Services.SmashService)
local StateService = require(script.Parent.Services.StateService)
local StorageService = require(script.Parent.Services.StorageService)
local Tally = require(script.Parent.Tally)
local Trades = require(ReplicatedStorage.Run.Trades)

local VOXEL = 4
local CHANNELS = { "SolidOccupancy", "SolidMaterialIndex" }
local FINE = { "Plush", "Pineapple", "Briefcase" } -- what head office would have liked to keep
local BOWL = { wide = 6.5, deep = 3.4 } -- a hole somebody dug
local FORGOTTEN = 1.5 -- things from a chest are worth this much more

-- tools: toMap, everybody, rest and hit from PlaceService
return function(tools: any): { [string]: any }
	local acts: { [string]: any } = {}

	-- Desert ------------------------------------------------------------------------------------------------------

	local function spawn(now: any, kind: string, x: number, z: number, factor: number?)
		local at = now.map.place(Vector3.new(x, LootArt.height(kind) / 2 - 0.05, z)) * CFrame.Angles(0, now.random:NextNumber(0, 6.28), 0)
		StorageService.Spawn(kind, math.floor(RunConfig.Loot[kind].value * now.reward * (factor or 1) + 0.5), at)
	end

	local function anything(random: Random): string
		local kinds, total = {}, 0
		for kind, loot in RunConfig.Loot do
			if loot.odds > 0 and not loot.heavy then
				table.insert(kinds, kind)
				total += loot.odds
			end
		end
		table.sort(kinds)
		local roll = random:NextNumber(0, total)
		for _, kind in kinds do
			roll -= RunConfig.Loot[kind].odds
			if roll <= 0 then
				return kind
			end
		end
		return kinds[1]
	end

	-- Takes a bowl out of the ground. A ball of air is too coarse for this: the terrain only knows how full each block of four studs is.
	local function scoop(region: Region3, at: Vector3)
		local ground = workspace.Terrain:ReadVoxelChannels(region, VOXEL, CHANNELS)
		local from = region.CFrame.Position - region.Size / 2
		for i, plane in ground.SolidOccupancy do
			for j, row in plane do
				for k, full in row do
					local x, z = from.X + (i - 0.5) * VOXEL, from.Z + (k - 0.5) * VOXEL
					local far = math.sqrt((x - at.X) ^ 2 + (z - at.Z) ^ 2)
					if far < BOWL.wide then
						local top = at.Y - BOWL.deep * math.clamp((BOWL.wide - far) / (BOWL.wide - 1), 0, 1)
						row[k] = math.min(full, math.clamp((top - 2 - (from.Y + (j - 1) * VOXEL)) / VOXEL, 0, 1)) -- the surface is two studs above this, see Outdoors
					end
				end
			end
		end
		workspace.Terrain:WriteVoxelChannels(region, VOXEL, { SolidOccupancy = ground.SolidOccupancy, SolidMaterialIndex = ground.SolidMaterialIndex })
	end

	-- A real hole in the ground. What was there is kept, so that a storm can fill it again.
	local function open(now: any, index: number, what: string)
		local spot = now.spots[index]
		local thing, home = now.map.plan.things[spot.at.thing], now.map.homes[spot.at.thing]
		local at = now.map.place(Vector3.new(thing.x, 0, thing.z)).Position
		local region = Region3.new(at - Vector3.one * 8, at + Vector3.one * 8):ExpandToGrid(VOXEL)
		local earth = workspace.Terrain:ReadVoxelChannels(region, VOXEL, CHANNELS)
		local hole = { parts = {}, region = region, earth = { SolidOccupancy = earth.SolidOccupancy, SolidMaterialIndex = earth.SolidMaterialIndex }, holder = Instance.new("Folder") }
		scoop(region, at)
		for _, part in home:GetChildren() do
			if part ~= spot.part and part:IsA("BasePart") then
				part.Parent = nil
				table.insert(hole.parts, part)
			end
		end
		spot.part.CanCollide = false
		hole.holder.Name, hole.holder.Parent = "Hole", now.map.folder
		if what == "Chest" then
			ShopDress.Put(hole.holder, "TreasureChestOpen", now.map.place(Vector3.new(thing.x, -2.3, thing.z)) * CFrame.Angles(0, math.atan2(-spot.at.outX, spot.at.outZ), 0.09))
		end
		now.holes[index] = hole
	end

	local function fill(now: any, index: number)
		local spot, hole = now.spots[index], now.holes[index]
		now.holes[index] = nil
		workspace.Terrain:WriteVoxelChannels(hole.region, VOXEL, hole.earth)
		for _, part in hole.parts do
			part.Parent = now.map.homes[spot.at.thing]
		end
		hole.holder:Destroy()
		spot.part.CanCollide = true
		spot.part:SetAttribute("Dug", nil)
		spot.part:SetAttribute("Rest", nil)
		spot.readyAt = now.now
		now.hoards[index] = Gadgets.hoard(now.random)
	end

	local function sheltered(now: any, x: number, z: number): boolean
		for index, home in now.map.plan.homes do
			if math.abs(home.x - x) < 19 and math.abs(home.z - z) < 19 and SmashService.Stands(index) then
				return true
			end
		end
		for _, piece in now.map.plan.pieces do
			if piece.kind == "Pyramid" and math.abs(piece.x - x) < 31 and math.abs(piece.z - z) < 31 then
				return true
			end
		end
		return false
	end

	local function calm(now: any)
		CreatureService.Haze(1)
		now.map.folder:SetAttribute("StormAt", nil)
		for _, player in Players:GetPlayers() do
			player:SetAttribute("Wade", nil)
		end
	end

	local function digging(player: Player, at: Vector3?)
		player:SetAttribute("Digging", at)
	end

	acts.Dig = {
		action = "Dig", hold = 2.2,
		load = function(now: any)
			now.hoards, now.holes, now.blowAt = Gadgets.hoards(#now.spots, now.seed, now.row), {}, 0
			local turn = now.random:NextNumber(0, math.pi * 2)
			now.windX, now.windZ = math.sin(turn), math.cos(turn)
			now.map.folder:SetAttribute("StormWind", CapsuleService.Threshold:VectorToWorldSpace(Vector3.new(-now.windX, 0, now.windZ)))
		end,
		began = function(now: any, index: number, player: Player) -- clients let the sand fly
			if now.opened and not now.holes[index] then
				digging(player, now.spots[index].part.Position)
				CreatureService.Noise("Clatter", now.spots[index].part.Position, now.row.loud * 0.6)
			end
		end,
		ended = function(_: any, _: number, player: Player)
			digging(player, nil)
		end,
		use = function(now: any, index: number, player: Player)
			if now.holes[index] then
				return
			end
			local row, spot, what = now.row, now.spots[index], now.hoards[index]
			local x, z = spot.at.x + spot.at.outX * 2.4, spot.at.z + spot.at.outZ * 2.4 -- in front of the hole
			digging(player, nil)
			tools.rest(now, index, 1e5)
			open(now, index, what)
			spot.part:SetAttribute("Dug", what)
			CreatureService.Noise("Clatter", spot.part.Position, if what == "Nest" then row.loud * 2 else row.loud)
			if what == "Chest" then
				for i, kind in FINE do
					spawn(now, kind, x + spot.at.outZ * (i - 2) * 1.9, z + spot.at.outX * (i - 2) * 1.9, FORGOTTEN)
				end
				tools.everybody("Chest", player.DisplayName)
			elseif what == "Loot" then
				spawn(now, anything(now.random), x, z)
				StateService.Tell(player, "DugLoot")
			elseif what == "Nest" then
				tools.hit(player, row.sting, "Scorpions")
			else
				StateService.Tell(player, "DugBones")
			end
		end,
		step = function(now: any, clock: number)
			local row = now.row
			if now.nextAt == 0 then
				now.nextAt = now.opened + row.first
			end
			if not now.on and clock >= now.nextAt then
				now.on = now.nextAt + row.warn
				now.map.folder:SetAttribute("StormLasts", row.lasts)
				now.map.folder:SetAttribute("StormAt", workspace:GetServerTimeNow() + row.warn)
				tools.everybody("StormSoon")
			end
			local since = if now.on then clock - now.on else -1
			if since < 0 then
				return
			elseif since > row.lasts then
				now.on, now.nextAt = nil, now.nextAt + row.every
				calm(now)
				local holes = {}
				for index in now.holes do
					local at, free = now.spots[index].part.Position, true
					for _, player in Players:GetPlayers() do
						local root = Body.root(player)
						free = free and not (root and (root.Position - at).Magnitude < 8)
					end
					if free then
						table.insert(holes, index)
					end
				end
				table.sort(holes)
				now.random:Shuffle(holes)
				for i = 1, math.min(row.fills, #holes) do
					fill(now, holes[i])
				end
				tools.everybody(if #holes > 0 then "StormBuried" else "StormOver")
				return
			end
			CreatureService.Haze(row.blind)
			local outside = {}
			for _, player in Players:GetPlayers() do
				local root = Body.root(player)
				local x, z = 0, 0
				if root then
					x, z = tools.toMap(root.Position)
				end
				local open = root ~= nil and not CapsuleService.Contains(root.Position) and not player:GetAttribute("Sheltered") and not sheltered(now, x, z)
				local slow = if open then row.slow else nil
				if player:GetAttribute("Wade") ~= slow then
					player:SetAttribute("Wade", slow)
				end
				if open then
					table.insert(outside, { x = x, z = z })
				end
			end
			if clock >= now.blowAt and #outside > 0 then -- whatever is light goes with the wind
				now.blowAt = clock + row.blows
				local near = outside[now.random:NextInteger(1, #outside)]
				local light = {}
				for _, one in SmashService.Near(near.x, near.z, 55) do
					if SmashService.Light(now.map.plan.things[one.index].kind) then
						table.insert(light, one.index)
					end
				end
				if #light > 0 then
					SmashService.Knock(light[now.random:NextInteger(1, #light)], now.windX, now.windZ)
				end
			end
		end,
		unload = function(now: any)
			calm(now)
			for _, player in Players:GetPlayers() do
				digging(player, nil)
			end
		end,
	}

	-- Graveyard ---------------------------------------------------------------------------------------------------

	-- What was laid down is gone, and something else lies in front of the stone. The bell tells everybody where, hunters too.
	local function swap(now: any, index: number)
		local grave, spot = now.graves[index], now.spots[index]
		local item = Ledger.get(StorageService.Ledger(), grave.item)
		if not item or item.place ~= "World" then
			return -- it is not ours any more
		end
		local rank, outcome = Trades.roll(now.dice, grave.rank)
		local kind = Trades.pick(now.dice, rank, "Graveyard", grave.kind, if RunService:IsStudio() then nil else LootArt.ready)
		local at = now.map.place(Vector3.new(spot.at.x + spot.at.outX * 1.6, LootArt.height(kind) / 2 - 0.05, spot.at.z + spot.at.outZ * 1.6)) * CFrame.Angles(0, now.dice:NextNumber(0, 6.28), 0)
		StorageService.Trade(item.id, kind, math.floor(RunConfig.Loot[kind].value * now.reward + 0.5), at)
		Tally.add(grave.owner, "Trade")
		spot.part:SetAttribute("Trade", nil)
		spot.part:SetAttribute("Traded", outcome)
		CreatureService.Noise("Clatter", at.Position, now.row.loud)
		local owner = Players:GetPlayerByUserId(grave.owner)
		if owner then
			StateService.Tell(owner, "Trade" .. outcome, RunConfig.Loot[kind].name)
		end
	end

	acts.Trades = {
		action = "Trade", hold = Places.List.Graveyard.hold,
		load = function(now: any)
			now.graves, now.dice = Trades.new(#now.spots), Random.new() -- not the seed of the map, clients know that one
		end,
		use = function(now: any, index: number, player: Player)
			local grave, held = now.graves[index], StorageService.Held(player)
			if grave.state ~= "Open" then
				return
			elseif player:GetAttribute("Carrying") or not held then
				StateService.Tell(player, if held then "ArmsFull" else "TradeEmpty")
				return
			end
			local no = if StorageService.Weight(held.id) then "TradeNo" else Trades.refuses(held.kind)
			if no then
				StateService.Tell(player, no)
				return
			end
			local id, kind = StorageService.Steal(player)
			if not id or not kind then
				return
			end
			Trades.lay(grave, id, kind, player.UserId, now.now + now.row.takes)
			tools.rest(now, index, 1e5) -- once per contract
			now.spots[index].part:SetAttribute("Trade", workspace:GetServerTimeNow() + now.row.takes)
			StateService.Tell(player, "TradeTook")
		end,
		step = function(now: any, clock: number)
			for index, grave in now.graves do
				if Trades.finish(grave, clock) then -- also when whoever laid it down has left
					swap(now, index)
				end
			end
		end,
		unload = function(now: any)
			for index, grave in now.graves do
				if grave.state == "Busy" then -- nothing is ever lost in between
					grave.state = "Done"
					StorageService.Return(grave.item, now.map.place(Vector3.new(now.spots[index].at.x, 0, now.spots[index].at.z)).Position)
				end
			end
		end,
	}

	return acts
end
