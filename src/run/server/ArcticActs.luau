--!strict
-- What the arctic does: the cold, the fire baskets and the campfire, hot chocolate, the horn of the snowcat and the ice of the lake.
-- The server alone decides who is warm, who freezes and where the ice gives way. FrostController only draws it. PlaceService runs this.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Body)
local CapsuleService = require(script.Parent.Services.CapsuleService)
local Cold = require(ReplicatedStorage.Run.Cold)
local CreatureService = require(script.Parent.Services.CreatureService)
local CurseService = require(script.Parent.Services.CurseService)
local SmashService = require(script.Parent.Services.SmashService)
local StateService = require(script.Parent.Services.StateService)
local StorageService = require(script.Parent.Services.StorageService)

local START = 5 -- how many of the ten baskets burn when the crew arrives

type One = { warmth: number, wet: boolean, at: Vector3?, sip: number, had: boolean, sunk: number?, cracked: number, gait: string? }
type Arctic = {
	who: { [Player]: One }, fires: { [number]: number }, ice: Cold.Ice?, rects: { [number]: any }, horn: { player: Player, index: number }?, blown: number,
	thaws: { [Player]: Instance }, rooms: { any }, camps: { any }, last: number?, honked: number, stepped: { [any]: any },
}

return function(tools: any): { [string]: any }
	local toMap = tools.toMap

	local function busy(player: Player): boolean -- in a belly, in the air, or in the hand of somebody
		return (player:GetAttribute("Swallowed") or player:GetAttribute("Flight") or player:GetAttribute("Whirled") or player:GetAttribute("Detention") or player:GetAttribute("Pawed")) and true or false
	end

	local function one(state: Arctic, player: Player): One
		state.who[player] = state.who[player] or { warmth = Cold.Full, wet = false, sip = 0, had = false, cracked = 0 }
		return state.who[player]
	end

	local function thingAt(now: any, index: number): any
		return now.map.plan.things[now.spots[index].at.thing]
	end

	-- The middle of the snowcat, whose first box may be only a slice of it.
	local function cat(now: any, index: number): any
		return now.map.plan.pieces[thingAt(now, index).piece]
	end

	local function douse(now: any, index: number)
		local state: Arctic = now.cold
		state.fires[index] = nil
		now.spots[index].part:SetAttribute("Burns", nil)
		tools.rest(now, index, 1)
	end

	local function kindle(now: any, index: number, seconds: number)
		local state: Arctic = now.cold
		state.fires[index] = now.now + seconds
		now.spots[index].part:SetAttribute("Burns", workspace:GetServerTimeNow() + seconds)
		tools.rest(now, index, seconds)
	end

	-- A warm place: the capsule, a building, a fire, the snowcat with its horn held.
	local function warm(now: any, position: Vector3): boolean
		if CapsuleService.Home(position) then
			return true
		end
		local state: Arctic = now.cold
		local x, z = toMap(position)
		for _, room in state.rooms do
			if Cold.inside(room.kind, room.x, room.z, room.angle, x, z) and room.stands() then
				return true
			end
		end
		for _, camp in state.camps do
			if (camp.x - x) ^ 2 + (camp.z - z) ^ 2 < Cold.Fire ^ 2 then
				return true
			end
		end
		for index in state.fires do
			local thing = thingAt(now, index)
			if (thing.x - x) ^ 2 + (thing.z - z) ^ 2 < Cold.Fire ^ 2 then
				return true
			end
		end
		local horn = state.horn
		if horn then
			local thing = cat(now, horn.index)
			if (thing.x - x) ^ 2 + (thing.z - z) ^ 2 < Cold.Horn ^ 2 then
				return true
			end
		end
		return false
	end

	local function unthaw(state: Arctic, player: Player)
		local prompt = state.thaws[player]
		if prompt then
			prompt:Destroy()
			state.thaws[player] = nil
		end
	end

	-- A block of ice gets a prompt for everybody else.
	local function freeze(now: any, player: Player)
		local state: Arctic = now.cold
		local humanoid, root = Body.humanoid(player), Body.root(player)
		if not humanoid or not root or CurseService.Safe(player) then
			return
		end
		local cost = Cold.cost(humanoid.Health)
		if cost > 0 then
			tools.hit(player, cost, "IceCold")
		end
		if not CurseService.Freeze(player, Cold.Iced) then
			return
		end
		one(state, player).warmth = Cold.Back
		unthaw(state, player)
		local hook = Instance.new("Attachment")
		hook.Name, hook.Parent = "Thaw", root
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name, prompt.ActionText, prompt.ObjectText, prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = "Thaw", "Break the ice", player.DisplayName, Cold.Thaw, 8, false
		prompt.Parent = hook
		prompt.Triggered:Connect(function(other)
			if other == player or other:GetAttribute("Frozen") or busy(other) or not player:GetAttribute("Frozen") then
				return
			end
			local at = Body.root(player)
			if at and Body.near(other, at.Position, 10) then
				CurseService.Thaw(player, "Thawed")
			end
		end)
		state.thaws[player] = hook
	end

	-- Ice ------------------------------------------------------------------------------------------------------

	local function rect(state: Arctic, index: number): any
		if not state.rects[index] then
			local x, z = Cold.centre((state.ice :: Cold.Ice).lake, index)
			state.rects[index] = { x = x, z = z, w = Cold.Cell, d = Cold.Cell }
		end
		return state.rects[index]
	end

	local function show(now: any, index: number, what: string?)
		local slab = now.map.ice and now.map.ice[index]
		if slab then
			slab:SetAttribute("State", what) -- clients draw the web and the edge of the hole
			slab.CanCollide, slab.CanQuery = what ~= "Hole", what ~= "Hole"
			slab.Transparency = if what == "Hole" then 1 else 0
		end
	end

	-- What lay there slides to the edge.
	local function slide(now: any, index: number)
		local state: Arctic = now.cold
		for _, item in StorageService.Lying() do
			local x, z = toMap(item.position)
			if Cold.cell((state.ice :: Cold.Ice).lake, x, z) == index then
				local bx, bz = Cold.bank(state.ice :: Cold.Ice, x, z)
				StorageService.Return(item.id, now.map.place(Vector3.new(bx, -0.1, bz)).Position)
			end
		end
	end

	local function crack(now: any, x: number, z: number)
		local state: Arctic = now.cold
		local ice = state.ice :: Cold.Ice
		local index = Cold.cell(ice.lake, x, z)
		if index and Cold.crack(ice, index, now.now) then
			show(now, index, "Web")
		end
	end

	-- Whatever hunts breaks it too, and lies in the water if it does. The thing to catch is put back on the snow.
	local function beasts(now: any)
		local state: Arctic = now.cold
		local ice = state.ice :: Cold.Ice
		for _, beast in CreatureService.Hunters() do
			if beast.walls or beast.under then
				continue
			end
			if Cold.hole(ice, beast.x, beast.z) then
				if (beast.body or 3) > 2 then
					local x, z = Cold.bank(ice, beast.x, beast.z)
					CreatureService.Dunk(beast.hunter, x, z, Cold.Dunk)
				end
			elseif Cold.breaks(beast, beast.power or 2, beast.charging == true) then
				local last = state.stepped[beast.hunter]
				if not last or (last.x - beast.x) ^ 2 + (last.z - beast.z) ^ 2 > 36 then
					state.stepped[beast.hunter] = { x = beast.x, z = beast.z }
					crack(now, beast.x, beast.z)
				end
			end
		end
		local x, z = CreatureService.Loose()
		if x and z and Cold.hole(ice, x, z) then
			local bx, bz = Cold.bank(ice, x, z)
			CreatureService.Move(bx, bz)
		end
	end

	-- People run on it, fall in and climb out.
	local function walkers(now: any, dt: number)
		local state: Arctic = now.cold
		local ice = state.ice :: Cold.Ice
		local floor = now.map.folder:GetAttribute("FloorY") :: number
		for _, player in Players:GetPlayers() do
			local root, humanoid = Body.root(player), Body.humanoid(player)
			if not root or not humanoid then
				continue
			end
			local mine = one(state, player)
			local before = mine.at
			mine.at = root.Position
			if busy(player) then
				continue
			end
			local x, z = toMap(root.Position)
			local index = Cold.cell(ice.lake, x, z)
			local feet = root.Position.Y - humanoid.HipHeight - root.Size.Y / 2
			local hole = Cold.hole(ice, x, z)
			if hole and feet < floor + 0.5 then
				mine.sunk = mine.sunk or now.now
				if now.now - (mine.sunk :: number) >= 1.1 then -- long enough to know what happened
					mine.sunk = nil
					local bx, bz = Cold.bank(ice, x, z)
					local character = player.Character :: Model
					Body.unseat(character)
					character:PivotTo(now.map.place(Vector3.new(bx, -0.1, bz)) * CFrame.new(0, humanoid.HipHeight + root.Size.Y / 2 + 0.2, 0))
					mine.wet, mine.warmth, mine.at = true, math.min(mine.warmth, Cold.Bath), nil
					StateService.Tell(player, "Dunked")
				end
				continue
			end
			mine.sunk = nil
			if not index or not before or dt <= 0 or feet > floor + 1.5 then
				continue
			end
			local step = Vector3.new(root.Position.X - before.X, 0, root.Position.Z - before.Z)
			local speed = step.Magnitude / dt
			local running = speed > Cold.Slow or (player:GetAttribute("Gait") == "Sprint" and speed > 10)
			if running and speed < 120 and now.now - mine.cracked >= 0.35 then -- faster is a teleport
				mine.cracked = now.now
				crack(now, x, z)
			end
		end
	end

	local function cold(now: any, dt: number)
		local state: Arctic = now.cold
		local list, places = {}, {}
		for _, player in Players:GetPlayers() do
			local root = Body.root(player)
			if root then
				local x, z = toMap(root.Position)
				table.insert(list, { x = x, z = z })
				table.insert(places, { player = player, root = root })
			end
		end
		local paired = Cold.pairs(list)
		for i, here in places do
			local player, root = here.player, here.root
			local mine = one(state, player)
			local iced = player:GetAttribute("Frozen") ~= nil
			if not iced then
				unthaw(state, player)
			end
			if iced or busy(player) or not now.opened then
				continue
			end
			local hot = warm(now, root.Position) or player:GetAttribute("Warmed") == true
			local velocity = root.AssemblyLinearVelocity
			if player:GetAttribute("ColdHole") then
				mine.wet, mine.warmth = true, math.min(mine.warmth, Cold.Bath)
			end
			local slow = if player:GetAttribute("LootWarm") and not hot then dt / 4 else dt -- a light in the hand, see LootLife
			mine.warmth = Cold.step(mine.warmth, slow, { warm = hot, wet = mine.wet, cocoa = mine.sip > now.now, paired = paired[i], running = Vector3.new(velocity.X, 0, velocity.Z).Magnitude > 10 })
			if hot and mine.warmth >= Cold.Full then
				mine.wet = false
			end
			if mine.warmth <= 0 then
				freeze(now, player)
			end
			player:SetAttribute("Warmth", math.floor(mine.warmth + 0.5))
			player:SetAttribute("Wet", mine.wet or nil)
		end
	end

	-- What happens at the fires: they burn down, a gust takes one, a smashed basket is gone.
	local function burn(now: any)
		local state: Arctic = now.cold
		local broken = SmashService.Broken() or {}
		for index, over in state.fires do
			if now.now >= over then
				douse(now, index)
			end
		end
		for index, spot in now.spots do
			if spot.at.kind == "Brazier" and broken[spot.at.thing] then
				if state.fires[index] then
					douse(now, index)
				end
				tools.rest(now, index, math.huge)
			end
		end
		local gust = now.map.folder:GetAttribute("Gust")
		if gust and gust ~= state.blown then
			state.blown = gust
			local lit = {}
			for index in state.fires do
				table.insert(lit, index)
			end
			table.sort(lit)
			if #lit > 0 then
				douse(now, lit[now.random:NextInteger(1, #lit)])
				tools.everybody("GustOut")
			end
		end
	end

	-- Where hands reach it. The part of a big thing can be its far side.
	local function reached(spot: any): Vector3
		local hook = spot.prompt and spot.prompt.Parent
		return if hook and hook:IsA("Attachment") then hook.WorldPosition else spot.part.Position
	end

	local function honk(now: any)
		local state: Arctic = now.cold
		local horn = state.horn
		if not horn then
			return
		end
		local spot = now.spots[horn.index]
		if not spot or not Body.near(horn.player, reached(spot), 14) or horn.player:GetAttribute("Frozen") or busy(horn.player) then
			state.horn = nil
			now.map.folder:SetAttribute("Horn", nil)
		elseif now.now >= state.honked then
			state.honked = now.now + 1.5
			CreatureService.Noise("Clatter", spot.part.Position, now.row.loud) -- it wakes everything
		end
	end

	return { Cold = {
		action = "Light fire", hold = Cold.Light,
		load = function(now: any)
			local plan = now.map.plan
			local state: Arctic = { who = {}, fires = {}, rects = {}, blown = 0, thaws = {}, rooms = {}, camps = {}, honked = 0, stepped = {} }
			now.cold = state
			state.ice = if plan.lake then Cold.ice(plan.lake) else nil
			for i, home in plan.homes do
				table.insert(state.rooms, { kind = home.kind, x = home.x, z = home.z, angle = math.atan2(home.outX, home.outZ), stands = function()
					return SmashService.Stands(i)
				end })
			end
			for _, piece in plan.pieces do
				if Cold.Rooms[piece.kind] and piece.kind ~= "BigIgloo" then
					local first = piece.things[1]
					table.insert(state.rooms, { kind = piece.kind, x = piece.x, z = piece.z, angle = -piece.turn, stands = function()
						return not (SmashService.Broken() or {})[first]
					end })
				elseif piece.kind == "CampRing" then
					table.insert(state.camps, { x = piece.x, z = piece.z }) -- it never goes out
					now.map.folder:SetAttribute("Campfire", now.map.place(Vector3.new(piece.x, -0.1, piece.z)).Position)
				end
			end
			local baskets = {}
			for index, spot in now.spots do
				local prompt = spot.prompt
				if spot.at.kind == "Brazier" then
					table.insert(baskets, index)
				elseif prompt and spot.at.kind == "Cocoa" then
					prompt.ActionText, prompt.HoldDuration = "Hot chocolate", 0.4
				elseif prompt and spot.at.kind == "Horn" then
					prompt.ActionText, prompt.HoldDuration = "Hold the horn", now.row.hold
				end
			end
			now.random:Shuffle(baskets)
			now.now = os.clock()
			for i = 1, math.min(START, #baskets) do
				kindle(now, baskets[i], Cold.Burns + i * 12) -- not all at once
			end
		end,
		use = function(now: any, index: number, player: Player)
			local state: Arctic = now.cold
			local kind = now.spots[index].at.kind
			if kind == "Brazier" then
				if not state.fires[index] then
					kindle(now, index, Cold.Burns)
					StateService.Tell(player, "Kindled")
				end
			elseif kind == "Cocoa" then
				local mine = one(state, player)
				if mine.had then
					StateService.Tell(player, "CocoaGone")
					return
				end
				mine.had, mine.sip = true, now.now + Cold.Cocoa
				player:SetAttribute("Cocoa", workspace:GetServerTimeNow() + Cold.Cocoa)
				StateService.Tell(player, "Cocoa")
				tools.rest(now, index, now.row.rest)
			end
		end,
		began = function(now: any, index: number, player: Player)
			local spot = now.spots[index]
			if spot.at.kind == "Horn" and now.opened and not now.cold.horn and Body.near(player, reached(spot), 12) and not player:GetAttribute("Frozen") and not busy(player) then
				now.cold.horn = { player = player, index = index }
				now.cold.honked = 0
				now.map.folder:SetAttribute("Horn", spot.part.Position)
			end
		end,
		ended = function(now: any, _: number, player: Player)
			local horn = now.cold.horn
			if horn and horn.player == player then
				now.cold.horn = nil
				now.map.folder:SetAttribute("Horn", nil)
			end
		end,
		step = function(now: any, clock: number)
			local state: Arctic = now.cold
			local dt = math.clamp(clock - (state.last or clock), 0, 0.5)
			state.last = clock
			burn(now)
			honk(now)
			local ice = state.ice
			if ice then
				local opened, closed = Cold.tick(ice, clock)
				for _, index in opened do
					show(now, index, "Hole")
					SmashService.Pit(rect(state, index), true)
					slide(now, index)
				end
				for _, index in closed do
					show(now, index, nil)
					SmashService.Pit(rect(state, index), false)
				end
				if #opened + #closed > 0 then
					CreatureService.Reroute()
				end
				walkers(now, dt)
				beasts(now)
			end
			cold(now, dt)
		end,
		unload = function(now: any)
			local state: Arctic? = now.cold
			for player in if state then state.thaws else {} do
				unthaw(state :: Arctic, player)
			end
			for _, player in Players:GetPlayers() do
				for _, name in { "Warmth", "Wet", "Cocoa", "Warmed" } do
					player:SetAttribute(name, nil)
				end
			end
		end,
	} }
end
