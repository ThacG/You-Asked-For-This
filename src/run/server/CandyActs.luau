--!strict
-- What Candyland does: the current of the chocolate river and its bridges, jelly, caramel and the gumball machines. The server alone
-- decides who swims, who bounces, who is stuck and who gets a sweet. A client moves only its own body, as it is told in the attributes
-- Current, Bounce, BounceWay and BounceHigh, and CandyController draws the rest. PlaceService runs this.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Body)
local CapsuleService = require(script.Parent.Services.CapsuleService)
local Candy = require(ReplicatedStorage.Run.Candy)
local CreatureService = require(script.Parent.Services.CreatureService)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local StateService = require(script.Parent.Services.StateService)
local StorageService = require(script.Parent.Services.StorageService)

local ATTRIBUTES = { "Current", "Bounce", "BounceWay", "BounceHigh", "Rush", "Crash", "Choco", "Wade" }

type Stuck = { patch: number, hook: Instance }
type One = { swims: boolean, choco: number, bounced: number, free: number, bounces: number, given: { [number]: number }, stuck: Stuck? }
type Sweet = {
	who: { [Player]: One }, bridges: { Candy.Bridge }, arcs: { [number]: { from: Vector3, to: Vector3, since: number } }, landed: number, afloat: { [number]: boolean }, prey: boolean?,
	beasts: { [any]: { bounce: number, stick: number, swims: boolean? } }, last: number?,
}

return function(tools: any): { [string]: any }
	local toMap = tools.toMap

	local function busy(player: Player): boolean -- in a belly, in the air, in the hand of somebody, or a block of ice
		return (player:GetAttribute("Swallowed") or player:GetAttribute("Frozen") or player:GetAttribute("Flight") or player:GetAttribute("Whirled") or player:GetAttribute("Detention") or player:GetAttribute("Pawed") or player:GetAttribute("Bubble")) and true or false
	end

	local function one(state: Sweet, player: Player): One
		state.who[player] = state.who[player] or { swims = false, choco = 0, bounced = 0, free = 0, bounces = 0, given = {} }
		return state.who[player]
	end

	-- A point of the map in the world, on the level of the ground around the river.
	local function at(now: any, x: number, z: number, high: number): Vector3
		local flat = now.map.place(Vector3.new(x, -0.1, z)).Position
		return Vector3.new(flat.X, (now.map.folder:GetAttribute("FloorY") :: number) + high, flat.Z)
	end

	local function set(player: Player, name: string, value: any)
		if player:GetAttribute(name) ~= value then
			player:SetAttribute(name, value)
		end
	end

	-- The deck somebody at x, z stands on, while it is there.
	local function deck(now: any, x: number, z: number): number?
		for i, bridge in now.map.plan.bridges do
			if Candy.on(bridge, x, z) and not now.candy.bridges[i].back then
				return i
			end
		end
		return nil
	end

	-- In the chocolate. A bridge only keeps those dry who are on it: whatever the river has already goes on underneath.
	local function swimming(now: any, x: number, z: number, already: boolean?): boolean
		return Candy.wet(now.map.plan.river, x, z) and (already or not deck(now, x, z))
	end

	-- Caramel ---------------------------------------------------------------------------------------------------

	local function release(state: Sweet, player: Player)
		local mine = state.who[player]
		local stuck = mine and mine.stuck
		if not mine or not stuck then
			return
		end
		mine.stuck = nil
		stuck.hook:Destroy()
		local humanoid = Body.humanoid(player)
		if humanoid then
			Body.free(humanoid, "Caramel")
		end
	end

	local function grab(now: any, player: Player, patch: number)
		local state: Sweet = now.candy
		local humanoid, root = Body.humanoid(player), Body.root(player)
		if not humanoid or not root then
			return
		end
		local hook = Instance.new("Attachment")
		hook.Name, hook.Parent = "PullOut", root
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name, prompt.ActionText, prompt.ObjectText, prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = "PullOut", "Pull out", player.DisplayName, Candy.Pull, 10, false
		prompt.Parent = hook
		prompt.Triggered:Connect(function(other)
			local mine = state.who[player]
			local theirs = state.who[other]
			local target, helper = Body.root(player), Body.root(other)
			if other == player or now.candy ~= state or not mine or not mine.stuck or busy(other) or (theirs and theirs.stuck) or not target or not helper or not Body.near(other, target.Position, 12) then
				return
			end
			local hx, hz = toMap(helper.Position)
			local x, z = Candy.out(now.map.plan.caramel[mine.stuck.patch], hx, hz)
			local stand = Body.humanoid(player) :: Humanoid
			release(state, player)
			mine.free = now.now + 2
			local character = player.Character :: Model
			Body.unseat(character)
			character:PivotTo(now.map.place(Vector3.new(x, -0.1, z)) * CFrame.new(0, stand.HipHeight + target.Size.Y / 2 + 0.2, 0))
			StateService.Tell(player, "CandyPulled")
		end)
		one(state, player).stuck = { patch = patch, hook = hook }
		Body.hold(humanoid, "Caramel")
		StateService.Tell(player, "CandyStuck")
	end

	-- People ----------------------------------------------------------------------------------------------------

	local function person(now: any, player: Player)
		local state: Sweet = now.candy
		local mine = one(state, player)
		local root, humanoid = Body.root(player), Body.humanoid(player)
		if not root or not humanoid or humanoid.Health <= 0 or busy(player) or CapsuleService.Home(root.Position) then
			release(state, player)
			mine.swims = false
			set(player, "Current", nil)
			set(player, "Wade", nil)
			return
		end
		local clock = workspace:GetServerTimeNow()
		local x, z = toMap(root.Position)
		local feet = root.Position.Y - humanoid.HipHeight - root.Size.Y / 2
		local floor = now.map.folder:GetAttribute("FloorY") :: number

		local swims = feet < floor + 0.4 and swimming(now, x, z, feet < floor - 0.4)
		if swims then
			local held = StorageService.Held(player)
			local row = held and RunConfig.Loot[held.kind]
			if held and row and row.heavy and StorageService.Lose(player.UserId, root.CFrame, held.slot) then
				StateService.Tell(player, "CandySank")
			end
			local dx, dz = Candy.flow(now.map.plan.river, x, z)
			set(player, "Current", if dx and dz then (at(now, x + dx, z + dz, 0) - at(now, x, z, 0)).Unit * Candy.Speed else nil)
		else
			set(player, "Current", nil)
			if mine.swims and feet < floor + 3 then -- climbed out
				mine.choco = now.now + Candy.Chocolate
				player:SetAttribute("Choco", clock + Candy.Chocolate)
			end
		end
		mine.swims = swims

		local high = feet - now.map.place(Vector3.new(x, -0.1, z)).Position.Y
		local patch = if high < 1.5 and now.now >= mine.free then Candy.caught(now.map.plan.caramel, x, z) else nil
		local stuck = mine.stuck
		if stuck and stuck.patch ~= patch then
			release(state, player)
		end
		if patch and not mine.stuck then
			grab(now, player, patch)
		end

		set(player, "Wade", if mine.stuck then Candy.CaramelPace elseif swims then Candy.Swim elseif mine.choco > now.now then Candy.ChocolatePace else nil)

		if now.now >= mine.bounced and humanoid.Sit ~= true and not root.Anchored then
			if Candy.jelly(now.map.plan.jellies, x, z, high, now.now) then
				mine.bounced, mine.bounces = now.now + Candy.Again, mine.bounces + 1
				local velocity = root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
				player:SetAttribute("BounceWay", if velocity.Magnitude > 45 then velocity.Unit * 45 else velocity)
				player:SetAttribute("BounceHigh", Candy.High)
				player:SetAttribute("Bounce", mine.bounces) -- last, because their client waits for it
			end
		end
	end

	-- Loot ------------------------------------------------------------------------------------------------------

	local function loot(now: any, dt: number)
		local state: Sweet = now.candy
		local floor = now.map.folder:GetAttribute("FloorY") :: number
		local seen: { [number]: boolean } = {}
		for _, item in StorageService.Lying() do
			seen[item.id] = true
			local x, z = toMap(item.position)
			local arc = state.arcs[item.id]
			local floats = not arc and item.position.Y < floor + 4 and swimming(now, x, z, state.afloat[item.id])
			state.afloat[item.id] = floats or nil
			if arc then -- through the air, off a jelly
				local t = (now.now - arc.since) / 1.6
				if t >= 1 then
					state.arcs[item.id] = nil
					StorageService.Return(item.id, arc.to)
				else
					StorageService.Float(item.id, arc.from:Lerp(arc.to, t) + Vector3.yAxis * Candy.High * 0.7 * 4 * t * (1 - t))
				end
			elseif floats then
				local nx, nz, done = Candy.drift(now.map.plan.river, x, z, dt)
				if done then
					state.landed += 1
					local lx, lz = Candy.landing(now.map.plan.river, state.landed)
					StorageService.Return(item.id, at(now, lx, lz, 0))
				else
					StorageService.Float(item.id, at(now, nx, nz, -0.6))
				end
			else
				local index = Candy.jelly(now.map.plan.jellies, x, z, item.position.Y - now.map.place(Vector3.new(x, -0.1, z)).Position.Y - 1.5, now.now)
				if index then -- off to the side, so that it does not come down on the same one
					local blob = now.map.plan.jellies[index]
					local dx, dz = x - blob.x, z - blob.z
					local long = math.sqrt(dx * dx + dz * dz)
					if long < 0.5 then
						dx, dz, long = 0, -1, 1
					end
					local tx, tz = blob.x + dx / long * (blob.r + 4), blob.z + dz / long * (blob.r + 4)
					state.arcs[item.id] = { from = item.position, to = now.map.place(Vector3.new(tx, -0.1, tz)).Position, since = now.now }
				end
			end
		end
		for id in state.afloat do
			if not seen[id] then
				state.afloat[id] = nil
			end
		end
		for id in state.arcs do
			if not seen[id] then
				state.arcs[id] = nil -- somebody took it out of the air
			end
		end
	end

	-- Monsters and the thing to catch ---------------------------------------------------------------------------

	local function beasts(now: any, dt: number)
		local state: Sweet = now.candy
		local plan = now.map.plan
		for _, beast in CreatureService.Hunters() do
			if beast.walls or beast.under then
				continue
			end
			local mine = state.beasts[beast.hunter] or { bounce = 0, stick = 0 }
			state.beasts[beast.hunter] = mine
			mine.swims = swimming(now, beast.x, beast.z, mine.swims)
			if mine.swims then
				local x, z, done = Candy.drift(plan.river, beast.x, beast.z, dt)
				if done then
					x, z = Candy.landing(plan.river, 1)
				end
				CreatureService.Carry(beast.hunter, x, z)
				continue
			end
			if now.now >= mine.stick and Candy.caught(plan.caramel, beast.x, beast.z) then
				mine.stick = now.now + Candy.Stick + Candy.Free
				CreatureService.Stick(beast.hunter, Candy.Stick)
			end
			local index = if now.now >= mine.bounce then Candy.jelly(plan.jellies, beast.x, beast.z, 0, now.now) else nil
			if index then
				mine.bounce = now.now + 3
				if (beast.body or 3) >= Candy.Big then
					plan.jellies[index].flat = now.now + Candy.Squashed
					now.map.candy.jellies[index]:SetAttribute("Flat", workspace:GetServerTimeNow() + Candy.Squashed)
				else
					CreatureService.Float(beast.hunter, 1.6, 14)
				end
			end
		end
		local x, z = CreatureService.Loose()
		state.prey = x ~= nil and z ~= nil and swimming(now, x, z, state.prey)
		if x and z and state.prey then
			local nx, nz, done = Candy.drift(plan.river, x, z, dt)
			if done then
				nx, nz = Candy.landing(plan.river, 2)
			end
			CreatureService.Move(nx, nz)
		end
	end

	-- Bridges ---------------------------------------------------------------------------------------------------

	local function show(home: Instance, there: boolean)
		for _, part in home:GetDescendants() do
			if part:IsA("BasePart") then
				if part:GetAttribute("Clear") == nil then
					part:SetAttribute("Clear", part.Transparency)
					part:SetAttribute("Solid", part.CanCollide)
				end
				part.Transparency = if there then part:GetAttribute("Clear") else 1
				part.CanCollide = there and part:GetAttribute("Solid") == true
				part.CanQuery = there
			end
		end
		home:SetAttribute("Broken", not there or nil)
	end

	local function bridges(now: any)
		local state: Sweet = now.candy
		local floor = now.map.folder:GetAttribute("FloorY") :: number
		for i, bridge in now.map.plan.bridges do
			local people, big = 0, false
			for _, player in Players:GetPlayers() do
				local root, humanoid = Body.root(player), Body.humanoid(player)
				if root and humanoid then
					local x, z = toMap(root.Position)
					local feet = root.Position.Y - humanoid.HipHeight - root.Size.Y / 2
					people += if Candy.on(bridge, x, z) and math.abs(feet - floor) < 2.5 then 1 else 0
				end
			end
			for _, beast in CreatureService.Hunters() do
				big = big or (not beast.walls and not beast.under and (beast.body or 3) >= Candy.Big and Candy.on(bridge, beast.x, beast.z))
			end
			local what = Candy.load(state.bridges[i], people, big, now.now)
			if what then
				show(now.map.candy.bridges[i], what == "Grown")
				if what == "Broke" then
					tools.everybody("CandyBridge")
				end
			end
		end
	end

	-- What a machine gives. The server counts who had one when.
	local function sweet(now: any, index: number, player: Player)
		local state: Sweet = now.candy
		if not now.opened or now.spots[index].at.kind ~= "Gumball" or busy(player) then
			return
		end
		if not Candy.sweet(one(state, player).given, index, now.now) then
			StateService.Tell(player, "CandyNoSweet")
			return
		end
		local clock = workspace:GetServerTimeNow()
		player:SetAttribute("Crash", clock + Candy.Rush + Candy.Crash)
		player:SetAttribute("Rush", clock + Candy.Rush)
		StateService.Tell(player, "CandySweet")
	end

	return { Sugar = {
		action = "Take a sweet", hold = 0.4,
		load = function(now: any)
			now.candy = { who = {}, bridges = { {}, {} }, arcs = {}, afloat = {}, landed = 0, beasts = {} } :: Sweet
		end,
		use = sweet,
		step = function(now: any, clock: number)
			local state: Sweet = now.candy
			local dt = math.clamp(clock - (state.last or clock), 0, 0.5)
			state.last = clock
			if not now.map.plan.river then
				return
			end
			bridges(now)
			for _, player in Players:GetPlayers() do
				person(now, player)
			end
			for player in state.who do
				if player.Parent == nil then
					release(state, player)
					state.who[player] = nil
				end
			end
			loot(now, dt)
			beasts(now, dt)
		end,
		unload = function(now: any)
			local state: Sweet? = now.candy
			if state then
				for player in state.who do
					release(state, player)
				end
			end
			for _, player in Players:GetPlayers() do
				for _, name in ATTRIBUTES do
					player:SetAttribute(name, nil)
				end
			end
		end,
	} }
end
