--!strict
-- What the beach, the museum, the circus, the castle and the cavern do: a tide, beams in doorways, cannons for people, catapults for loot
-- and a ceiling that listens.
-- The other places are in PlaceService, which runs all of them and hands over its tools. Numbers are in Places.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Body)
local CapsuleService = require(script.Parent.Services.CapsuleService)
local Ceiling = require(ReplicatedStorage.Run.Ceiling)
local CreatureService = require(script.Parent.Services.CreatureService)
local Fit = require(ReplicatedStorage.Run.Fit)
local Floor = require(script.Parent.Floor)
local Furniture = require(ReplicatedStorage.Run.Furniture)
local Gadgets = require(script.Parent.Backrooms.Gadgets)
local Ledger = require(script.Parent.Ledger)
local LootArt = require(ReplicatedStorage.Run.LootArt)
local Places = require(ReplicatedStorage.Run.Places)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local ShopDress = require(script.Parent.Maps.ShopDress)
local SmashService = require(script.Parent.Services.SmashService)
local StateService = require(script.Parent.Services.StateService)
local StorageService = require(script.Parent.Services.StorageService)
local StrikeService = require(script.Parent.Services.StrikeService)
local Treasures = require(ReplicatedStorage.Run.Treasures)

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
			local whale = now.map.whale
			if whale then
				local prompt = Instance.new("ProximityPrompt")
				prompt.ObjectText, prompt.ActionText, prompt.HoldDuration = "WHALE ROPE", "Let go", 1
				prompt.MaxActivationDistance, prompt.RequiresLineOfSight, prompt.Parent = 9, false, whale.lever
				prompt.Triggered:Connect(function(player)
					local root = Body.root(player)
					if root and (root.Position - whale.lever.Position).Magnitude < 14 and SmashService.Whale() then
						prompt.Enabled = false
						whale.lever:SetAttribute("Pulled", true)
						StateService.Tell(player, "WhaleGo")
					end
				end)
				SmashService.Landed = function(x: number, z: number, reach: number)
					for _, player in Players:GetPlayers() do
						local root = Body.root(player)
						if root then
							local px, pz = tools.toMap(root.Position)
							if (px - x) ^ 2 + (pz - z) ^ 2 < (reach - 3) ^ 2 and feet(player, root) < 9 then
								tools.hit(player, now.row.whale, "Whaled")
							end
						end
					end
					CreatureService.Trip(x, z, reach + 4, now.row.flat, "Whale")
				end
			end
		end,
		unload = function()
			SmashService.Landed = nil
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

	-- Cavern ------------------------------------------------------------------------------------------------------

	local function depth(): number
		local state = ReplicatedStorage:FindFirstChild("RunState")
		local text = state and state:GetAttribute("Sheet")
		local sheet: any = if type(text) == "string" then HttpService:JSONDecode(text) else nil
		return sheet and sheet.depth or 1
	end

	local function whole(): { [number]: boolean } -- what is broken already
		return SmashService.Broken() or {}
	end

	-- What stands here right now, for as long as this second lasts.
	local function standing(now: any): any
		local plan, broken = table.clone(now.map.plan), whole()
		plan.things = {}
		for i, thing in now.map.plan.things do
			if not broken[i] then
				table.insert(plan.things, thing)
			end
		end
		local scene = SmashService.Look() -- gates that have dropped are walls, too
		plan.walls = if scene then scene.state.walls else plan.walls
		return plan
	end

	-- A stone that fell stays, unless somebody is in the way or it would close the way.
	local function pile(now: any, x: number, z: number)
		local block, room = Ceiling.Block, nil :: number?
		if now.piles >= Ceiling.Most or not Ceiling.safe(x, z) then
			return
		end
		for _, one in now.map.plan.rooms do
			if math.abs(one.box.x - x) < one.box.w / 2 - 1 and math.abs(one.box.z - z) < one.box.d / 2 - 1 then
				room = one.id
			end
		end
		local function under(at: Vector3, edge: number): boolean
			local px, pz = tools.toMap(at)
			return math.abs(px - x) < block.w / 2 + edge and math.abs(pz - z) < block.d / 2 + edge
		end
		for _, player in Players:GetPlayers() do
			local root = Body.root(player)
			if root and under(root.Position, 2.5) then
				return
			end
		end
		for _, item in StorageService.Lying() do
			if under(item.position, 1.5) then
				return
			end
		end
		for _, beast in CreatureService.Hunters() do -- the stone has just stunned it, and nobody gets walled into a rock
			local edge = (beast.body or 3) + 0.5
			if math.abs(beast.x - x) < block.w / 2 + edge and math.abs(beast.z - z) < block.d / 2 + edge then
				return
			end
		end
		local solid, plan = {}, standing(now)
		for _, list in { plan.walls, plan.things } do
			for _, one in list do
				if math.abs(one.x - x) < one.w / 2 + 20 and math.abs(one.z - z) < one.d / 2 + 20 then
					if math.abs(one.x - x) < (one.w + block.w) / 2 - 0.5 and math.abs(one.z - z) < (one.d + block.d) / 2 - 0.5 then
						return -- something stronger stands there
					end
					table.insert(solid, one)
				end
			end
		end
		if not room or not Ceiling.stays(x, z, solid, now.map.layout.Body.Player) then
			return
		end
		now.piles += 1
		local home, core = Instance.new("Folder"), Instance.new("Part")
		local ready, at = ShopDress.Has("StoneRubble"), now.map.place(Vector3.new(x, block.h / 2 - 0.1, z))
		home.Name, core.Name, core.Size, core.CFrame = "Thing", "StoneRubble", Vector3.new(block.w, block.h, block.d), at
		core.Anchored, core.Material, core.Color = true, Enum.Material.Slate, Color3.fromHex(Furniture.List.StoneRubble.color)
		core.Transparency, core.CastShadow, core.Parent = if ready then 1 else 0, not ready, home
		if ready then
			ShopDress.Put(home, "StoneRubble", now.map.place(Vector3.new(x, -0.1, z)))
		end
		home.Parent = now.map.rooms[room]
		-- From here on it is a thing like any other: it is in the way, and it can be broken.
		local things, rect = now.map.plan.things, { x = x, z = z, w = block.w, d = block.d }
		table.insert(things, { kind = "StoneRubble", room = room, x = x, z = z, w = block.w, d = block.d, h = block.h, turn = 0 })
		now.map.homes[#things] = home
		SmashService.Wall(rect, true) -- makes the floors of the hunters look at this spot again
		SmashService.Wall(rect, false)
		CreatureService.Reroute()
	end

	local function fall(now: any, clock: number)
		local stand = standing(now)
		local layout = now.map.layout
		local foot = layout.walk(stand, layout.Body.Player)
		local spots = Ceiling.spots(Ceiling.loudest(now.ears), Ceiling.stones(depth()), now.random, function(x: number, z: number): boolean
			return foot[math.round(z / layout.Step) * layout.Side + math.round((x + layout.Half) / layout.Step) + 1] ~= nil
		end)
		Ceiling.fell(now.ears)
		now.deaf = clock + Ceiling.Warn + #spots * Ceiling.Gap + 1.5 -- it does not listen to itself
		for i, spot in spots do
			local lands = workspace:GetServerTimeNow() + Ceiling.Warn + (i - 1) * Ceiling.Gap
			if StrikeService.Add({ kind = "Rubble", x = spot.x, z = spot.z, radius = Ceiling.Radius, lands = lands, hurts = Ceiling.Hurts, why = "Rubble" }) then
				table.insert(now.stones, { x = spot.x, z = spot.z, at = lands + 0.15 })
			end
		end
		if #spots > 0 then
			now.map.folder:SetAttribute("Falls", now.ears.falls) -- clients let it rumble
			tools.everybody("Echo3")
		end
	end

	-- Everything somebody does that can be heard up there.
	local function listen(now: any, clock: number, dt: number, share: number)
		local ears, close = now.ears, {}
		for _, player in Players:GetPlayers() do
			local root = Body.root(player)
			if not root or CapsuleService.Contains(root.Position) or player:GetAttribute("Hidden") or player:GetAttribute("Swallowed") then
				now.air[player] = nil
				continue
			end
			local x, z = tools.toMap(root.Position)
			local gait, speed = player:GetAttribute("Gait"), root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
			local who = `Player{player.UserId}`
			table.insert(close, { who = who, x = x, z = z })
			if speed.Magnitude > 5 and gait ~= "Sneak" then
				if gait == "Sprint" then
					Ceiling.hear(ears, who, x, z, Ceiling.Gain.Sprint * dt * share)
				else
					for _, item in Ledger.carried(StorageService.Ledger(), player.UserId) do
						local row = Treasures.Rows[item.kind]
						if row and row.catch == "Rumble" then
							Ceiling.hear(ears, who, x, z, Ceiling.Gain.Rumble * dt * share)
							break
						end
					end
				end
			end
			local above, before = feet(player, root), now.air[player]
			if above > 1.5 then
				now.air[player] = math.max(before or -math.huge, root.Position.Y)
			elseif before then
				now.air[player] = nil
				if gait ~= "Sneak" then
					Ceiling.hear(ears, who, x, z, Ceiling.landing(before - root.Position.Y + above) * share)
				end
			end
		end
		for index in whole() do
			if not now.gone[index] then
				now.gone[index] = true
				local thing = now.map.plan.things[index]
				local who, x, z, near = `Thing{index}`, thing.x, thing.z, 22
				for _, one in close do -- whoever is next to it did it
					local far = math.sqrt((one.x - thing.x) ^ 2 + (one.z - thing.z) ^ 2)
					if far < near then
						who, x, z, near = one.who, one.x, one.z, far
					end
				end
				Ceiling.hear(ears, who, x, z, (if SmashService.Light(thing.kind) then Ceiling.Gain.Light else Ceiling.Gain.Heavy) * share)
			end
		end
		for _, model in now.map.folder:GetChildren() do
			if model:IsA("Model") and model:GetAttribute("Hunter") then
				local x, z = tools.toMap(model:GetPivot().Position)
				local known, body = now.beasts[model], Fit.Rows.Monsters[model:GetAttribute("Creature")]
				if not known then
					now.herd += 1
					known = { who = `Beast{now.herd}`, x = x, z = z }
					now.beasts[model] = known
				end
				local far = math.sqrt((known.x - x) ^ 2 + (known.z - z) ^ 2)
				known.x, known.z = x, z
				if body and body.high * (model:GetAttribute("Scale") or 1) >= Ceiling.Big and far > 2 * dt and far < 8 then
					Ceiling.hear(ears, known.who, x, z, Ceiling.Gain.Stomp * dt * share)
				end
			end
		end
	end

	acts.Ceiling = {
		load = function(now: any)
			now.ears, now.air, now.gone, now.beasts, now.herd = Ceiling.new(), {}, {}, {}, 0
			now.stones, now.wards, now.piles, now.deaf, now.stage, now.told = {}, {}, 0, 0, 1, {}
			now.map.folder:SetAttribute("Loud", 0)
		end,
		step = function(now: any, clock: number)
			local dt = math.clamp(clock - (now.before or clock), 0, 0.5)
			now.before = clock
			if clock < now.deaf then
				table.clear(now.air)
				for index in whole() do
					now.gone[index] = true
				end
			else
				listen(now, clock, dt, Ceiling.share(#Players:GetPlayers()))
				if Ceiling.step(now.ears, dt) then
					fall(now, clock)
				end
			end
			local loud = math.floor(now.ears.level + 0.5)
			local stage = Ceiling.stage(loud)
			now.map.folder:SetAttribute("Loud", loud) -- the only thing clients need
			if stage > now.stage and clock > (now.told[stage] or 0) and clock >= now.deaf then
				now.told[stage] = clock + 20
				tools.everybody(if stage == 2 then "Echo1" else "Echo2")
			end
			now.stage = stage
			local time = workspace:GetServerTimeNow()
			for i = #now.stones, 1, -1 do
				local stone = now.stones[i]
				if time >= stone.at then
					table.remove(now.stones, i)
					CreatureService.Trip(stone.x, stone.z, Ceiling.Radius + 1.5, now.row.stun)
					local ward = { x = stone.x, z = stone.z, wide = now.row.ward, over = clock + now.row.scared }
					table.insert(now.wards, ward)
					table.insert(CreatureService.Wards, ward) -- hunters keep away from the dust for a moment
					pile(now, stone.x, stone.z)
				end
			end
			for i = #now.wards, 1, -1 do
				if clock >= now.wards[i].over then
					local at = table.find(CreatureService.Wards, now.wards[i])
					if at then
						table.remove(CreatureService.Wards, at)
					end
					table.remove(now.wards, i)
				end
			end
		end,
		unload = function(now: any)
			for _, ward in now.wards do
				local at = table.find(CreatureService.Wards, ward)
				if at then
					table.remove(CreatureService.Wards, at)
				end
			end
			table.clear(now.stones)
			table.clear(now.air)
			table.clear(now.beasts)
		end,
	}

	return acts
end
