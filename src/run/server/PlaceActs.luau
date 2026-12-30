--!strict
-- What the beach, the museum, the circus and the castle do: a tide, beams in doorways, cannons for people and catapults for loot.
-- The other places are in PlaceService, which runs all of them and hands over its tools. Numbers are in Places.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Body)
local CapsuleService = require(script.Parent.Services.CapsuleService)
local CreatureService = require(script.Parent.Services.CreatureService)
local Floor = require(script.Parent.Floor)
local Gadgets = require(script.Parent.Backrooms.Gadgets)
local LootArt = require(ReplicatedStorage.Run.LootArt)
local Places = require(ReplicatedStorage.Run.Places)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local StateService = require(script.Parent.Services.StateService)
local StorageService = require(script.Parent.Services.StorageService)

-- tools: toMap, everybody, rest and hit from PlaceService
return function(tools: any): { [string]: any }
	local acts: { [string]: any } = {}

	local function feet(player: Player, root: BasePart): number -- above the floor
		local humanoid = Body.humanoid(player)
		return root.Position.Y - Floor.at(root.Position) - (if humanoid then humanoid.HipHeight + root.Size.Y / 2 else 3)
	end

	-- Beach -------------------------------------------------------------------------------------------------------

	local function dry()
		for _, player in Players:GetPlayers() do
			player:SetAttribute("Wade", nil)
			player:SetAttribute("Surf", nil)
		end
		CreatureService.Drag = nil
	end

	-- The sea is polite: it always leaves something.
	local function gifts(now: any)
		local spots, kinds, total = {}, {}, 0
		for _, at in now.map.loot do
			local y = now.map.plan.height(at.X + 0.9, at.Z + 0.9)
			if y >= now.row.sea and Places.depth(now.row.deep, y) > 0 then
				table.insert(spots, at)
			end
		end
		for kind, loot in RunConfig.Loot do
			if loot.odds > 0 and not loot.heavy then
				table.insert(kinds, kind)
				total += loot.odds
			end
		end
		table.sort(kinds)
		for _ = 1, math.min(now.row.gifts, #spots) do
			local at = table.remove(spots, now.random:NextInteger(1, #spots)) :: Vector3
			local roll, pick = now.random:NextNumber(0, total), kinds[1]
			for _, kind in kinds do
				roll -= RunConfig.Loot[kind].odds
				if roll <= 0 then
					pick = kind
					break
				end
			end
			-- Beside whatever lay there from the start.
			local spot = now.map.place(Vector3.new(at.X + 0.9, LootArt.height(pick) / 2 - 0.05, at.Z + 0.9))
			StorageService.Spawn(pick, math.floor(RunConfig.Loot[pick].value * now.reward + 0.5), spot * CFrame.Angles(0, now.random:NextNumber(0, 6.28), 0))
		end
	end

	local function wet(now: any, player: Player, level: number): boolean
		local root = Body.root(player)
		if not root or CapsuleService.Contains(root.Position) then
			return false
		end
		local x, z = tools.toMap(root.Position)
		local ground = now.map.plan.height(x, z)
		return z > 0 and Places.depth(level, ground, ground + feet(player, root)) > 0
	end

	acts.Tide = {
		load = function(now: any)
			now.level = now.row.sea
			CreatureService.Drag = function(x: number, z: number): number
				return if z > 0 and Places.depth(now.level, now.map.plan.height(x, z)) > 0 then now.row.drag else 1
			end
		end,
		action = "Take a board", hold = 0.15,
		use = function(now: any, index: number, player: Player)
			if not wet(now, player, now.level) or player:GetAttribute("Carrying") then
				StateService.Tell(player, if player:GetAttribute("Carrying") then "ArmsFull" else "NoWaves")
			elseif not player:GetAttribute("Surf") then
				player:SetAttribute("Surf", now.row.ride)
				StateService.Tell(player, "Surfing")
			end
		end,
		step = function(now: any, clock: number)
			local row = now.row
			if now.nextAt == 0 then
				now.nextAt = now.opened + row.first
			end
			if not now.on and clock >= now.nextAt then
				now.on = now.nextAt + row.warn -- from here on it rises
				now.map.folder:SetAttribute("TideAt", workspace:GetServerTimeNow() + row.warn)
				tools.everybody("TideSoon")
			end
			local since = if now.on then clock - now.on else -1
			if since > row.rise * 2 + row.lasts then
				now.on, now.nextAt = nil, now.nextAt + row.every
				now.map.folder:SetAttribute("TideAt", nil)
				since = -1
				gifts(now)
				tools.everybody("Gifts")
			end
			now.level = Places.level(since)
			for _, player in Players:GetPlayers() do
				local wade = if wet(now, player, now.level) then row.wade else nil
				if player:GetAttribute("Wade") ~= wade then
					player:SetAttribute("Wade", wade)
				end
				if player:GetAttribute("Surf") and (not wade or player:GetAttribute("Carrying")) then
					player:SetAttribute("Surf", nil)
				end
			end
		end,
		unload = dry,
	}

	-- Museum ------------------------------------------------------------------------------------------------------

	acts.Lasers = {
		action = "Pull the fuse", hold = 0.5,
		load = function(now: any)
			now.beams, now.sides, now.resting = Gadgets.beams(now.map.plan, now.seed, now.row.share), {}, {}
			now.marks = {}
			for i, beam in now.beams do
				local mark = Instance.new("Configuration")
				mark.Name = "Beam"
				mark:SetAttribute("At", now.map.place(Vector3.new(beam.x, 0, beam.z)) * CFrame.Angles(0, if beam.along == "X" then 0 else math.pi / 2, 0))
				mark:SetAttribute("Width", beam.width)
				mark:SetAttribute("Low", beam.low)
				mark:SetAttribute("Phase", beam.phase)
				mark.Parent = now.map.folder
				now.marks[i] = mark
			end
		end,
		use = function(now: any, _: number, player: Player)
			for i in now.spots do
				tools.rest(now, i, now.row.rest)
			end
			now.off = now.now + now.row.off
			now.map.folder:SetAttribute("BeamsOff", workspace:GetServerTimeNow() + now.row.off)
			StateService.Tell(player, "Fused")
		end,
		step = function(now: any, clock: number)
			local time = workspace:GetServerTimeNow()
			for _, player in Players:GetPlayers() do
				local root = Body.root(player)
				if not root then
					now.sides[player] = nil
					continue
				end
				local x, z = tools.toMap(root.Position)
				local before = now.sides[player]
				now.sides[player] = { x = x, z = z }
				if not before or clock < (now.off or 0) or math.abs(x - before.x) + math.abs(z - before.z) > 14 then
					continue
				end
				for i, beam in now.beams do
					if clock < (now.resting[i] or 0) then
						continue
					end
					local alongX = beam.along == "X"
					local a, b = if alongX then before.z - beam.z else before.x - beam.x, if alongX then z - beam.z else x - beam.x
					local across = if alongX then x - beam.x else z - beam.z
					if math.abs(across) > beam.width / 2 + 1 or (a * b > 0 and math.min(math.abs(a), math.abs(b)) > now.row.reach) then
						continue
					end
					-- A tall one counts a moment after it lights up, because players see the past.
					if if beam.low then feet(player, root) < now.row.low else Places.beam(now.row, time, beam.phase) > 0.3 then
						if tools.hit(player, now.row.hurts, "Alarmed") then
							now.resting[i] = clock + now.row.again
							now.marks[i]:SetAttribute("Rest", time + now.row.again)
							CreatureService.Noise("Clatter", root.Position, now.row.loud)
						end
					end
				end
			end
		end,
	}

	-- Circus ------------------------------------------------------------------------------------------------------

	local function land(now: any, player: Player, flight: any)
		now.flights[player] = nil
		local root, character = Body.root(player), player.Character
		if root and character then
			character:PivotTo(flight.at)
		end
		task.delay(0.12, function() -- their own screen ignores a move that arrives together with the anchor
			if root and root.Parent then
				root.Anchored = false
				root.AssemblyLinearVelocity = Vector3.zero
			end
			player:SetAttribute("Flight", nil)
		end)
	end

	acts.Cannons = {
		action = "Climb in", hold = 0.3,
		load = function(now: any)
			now.flights = {}
		end,
		use = function(now: any, index: number, player: Player)
			local root = Body.root(player)
			local spot = now.spots[index]
			local other = now.spots[spot.at.pair]
			if not root or now.flights[player] or not other then
				return
			elseif player:GetAttribute("Carrying") then
				StateService.Tell(player, "CannonFull")
				return
			end
			local row = now.row
			tools.rest(now, index, row.rest)
			local starts = workspace:GetServerTimeNow() + row.fuse
			local up = root.Position.Y - Floor.at(root.Position) - feet(player, root) -- how high their middle is when they stand
			-- Not into the mouth of the other one, but in front of it.
			local at = other.stand * CFrame.new(0, up, 0) * CFrame.Angles(0, math.pi, 0)
			local thing = now.map.plan.things[spot.at.thing]
			local mouth = now.map.place(Vector3.new(thing.x - math.sin(thing.turn) * 2.6, 5.4, thing.z + math.cos(thing.turn) * 2.6)).Position
			now.flights[player] = { lands = now.now + row.fuse + row.flight, at = at, spot = other.at }
			root.Anchored = true
			player:SetAttribute("FlyFrom", mouth)
			player:SetAttribute("FlyTo", at)
			player:SetAttribute("Flight", starts) -- last, because clients wait for it
			spot.part:SetAttribute("Fires", starts)
			StateService.Tell(player, "Loaded")
			CreatureService.Noise("Clatter", mouth, row.loud)
		end,
		step = function(now: any, clock: number)
			for player, flight in now.flights do
				if not Body.root(player) then
					land(now, player, flight)
				elseif clock >= flight.lands then
					land(now, player, flight)
					local x, z = tools.toMap(flight.at.Position)
					if CreatureService.Trip(x, z, now.row.squash, now.row.stun) then
						StateService.Tell(player, "Landed")
					end
					CreatureService.Noise("Clatter", flight.at.Position, now.row.loud)
				end
			end
		end,
		unload = function(now: any)
			for player, flight in now.flights do
				land(now, player, flight)
			end
		end,
	}

	-- Castle ------------------------------------------------------------------------------------------------------

	acts.Catapults = {
		action = "Throw loot home", hold = 0.35,
		load = function(now: any)
			now.shots = {}
		end,
		use = function(now: any, index: number, player: Player)
			local row, spot = now.row, now.spots[index]
			if not player:GetAttribute("Holding") then
				StateService.Tell(player, "NoAmmo")
				return
			end
			local to = now.map.place(Vector3.new(now.random:NextNumber(-row.wide, row.wide), 3, now.random:NextNumber(row.near, row.far))) * CFrame.Angles(0, now.random:NextNumber(0, 6.28), 0)
			local item = StorageService.Fling(player, to)
			if not item then
				StateService.Tell(player, "NoAmmo")
				return
			end
			tools.rest(now, index, row.rest)
			local thing = now.map.plan.things[spot.at.thing]
			local starts = workspace:GetServerTimeNow() + 0.35
			local mark = Instance.new("Configuration") -- clients draw the way it takes
			mark.Name = "Shot"
			mark:SetAttribute("Item", item)
			mark:SetAttribute("From", now.map.place(Vector3.new(thing.x, 7, thing.z)).Position)
			mark:SetAttribute("Starts", starts)
			mark.Parent = now.map.folder
			task.delay(row.flight + 2, mark.Destroy, mark)
			spot.part:SetAttribute("Fires", starts)
			table.insert(now.shots, { lands = now.now + 0.35 + row.flight, at = to.Position })
			StateService.Tell(player, "Flung")
		end,
		step = function(now: any, clock: number)
			for i = #now.shots, 1, -1 do
				if clock >= now.shots[i].lands then
					CreatureService.Noise("Clatter", now.shots[i].at, now.row.loud)
					table.remove(now.shots, i)
				end
			end
		end,
	}

	return acts
end
