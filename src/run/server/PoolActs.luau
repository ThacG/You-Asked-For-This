--!strict
-- What the swimming pool does: water that slows, hides steps and carries heavy things home, three slides, the wave machine, the plug with
-- the pump room under it, the whistle, the sauna, the big duck, wet footprints, and its two finds. The rules are in shared/Pool, the water
-- itself is built by Maps/PoolHall. The server decides all of it. Whoever slides, holds on or rides the duck moves their own body at once,
-- and here it is checked that they may, and that they are where they would have to be. PoolController draws it. PlaceService runs this.
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Body = require(script.Parent.Body)
local CapsuleService = require(script.Parent.Services.CapsuleService)
local CarryService = require(script.Parent.Services.CarryService)
local CreatureService = require(script.Parent.Services.CreatureService)
local Finds = require(ReplicatedStorage.Run.Finds)
local LootArt = require(ReplicatedStorage.Run.LootArt)
local Moon = require(ReplicatedStorage.Run.Moon)
local Pool = require(ReplicatedStorage.Run.Pool)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local ShopDress = require(script.Parent.Maps.ShopDress)
local SmashService = require(script.Parent.Services.SmashService)
local StateService = require(script.Parent.Services.StateService)
local StorageService = require(script.Parent.Services.StorageService)
local Tally = require(script.Parent.Tally)

local BEAT = 1 / 15 -- what floats and slides moves this often, which is smoother than the steps of a contract
local OFTEN = 0.15 -- seconds between two wishes of one player
local PATIENCE = 0.6 -- and between two presses of any button
local LATE = 1.2 -- seconds a slow line may be behind on a slide
local LOST = 1 -- this long somewhere else, and the server puts them where they belong
local AGAINST = 14 -- studs up the stream in one wave that nobody can walk
local SPILLS = 6 -- puddles from a broken wall at most
local SINKS, HEAVY = 0.5, 1 -- studs that floating things lie in the water
local UP = 390 -- from here on along Z it is the floor upstairs
-- HandHold is the rail somebody clings to. Holding would be the thing in their hand, which belongs to StorageService.
local ATTRIBUTES = { "Wade", "Hushed", "Wet", "Ride", "Slide", "SlideFast", "HandHold", "Duck", "Sauna", "Cough", "Steamed" }
-- No hands free, or somewhere else altogether.
local BUSY = { "Swallowed", "Frozen", "Flight", "Whirled", "Detention", "Pawed", "Bubble", "Hidden", "Pillowed", "Turtle", "Sheltered" }
local WATER, WOOD = Color3.fromHex("5CC6C8"), Color3.fromHex("C08A4E")

type Ride = { slide: number, since: number, fast: boolean, off: number, last: number }
type Sled = { slide: number, far: number, at: Vector3? }
type One = { wet: number, under: number, sits: number, from: { x: number, z: number, way: number, startX: number, startZ: number }?, off: number }
type State = {
	net: Pool.Net, home: Folder, opened: number?, quiet: number, wait: number, links: { RBXScriptConnection }, sent: { [Player]: number }, pressed: { [Player]: number },
	who: { [Player]: One }, riders: { [Player]: Ride }, slid: { [Player]: number }, holds: { Pool.Point }, seats: { [number]: Player }, duck: { far: number, at: number, drifts: boolean, hopped: number },
	out: number?, rest: number, pulls: { [Player]: boolean }, progress: number, level: number, filled: number, dry: boolean, open: boolean, pull: ProximityPrompt?,
	whistle: number, blown: number, steam: number, steamAt: { x: number, z: number }?, bell: number,
	pins: { [number]: Vector3 }, sleds: { [number]: Sled }, beasts: { [any]: Sled }, rested: { [any]: number }, lying: { Sled }, used: { [number]: number },
	prints: any, noses: { [any]: any }, marks: Folder, spills: { Pool.Rect }, deck: { Pool.Point }, turn: number,
	gold: number?, sought: boolean, ring: BasePart?, key: { part: BasePart, x: number, z: number, met: boolean }?, diver: { part: BasePart, met: boolean, held: { [Player]: number }, shows: number? }?,
}

return function(tools: any): { [string]: any }
	local toMap = tools.toMap

	local function clock(): number
		return workspace:GetServerTimeNow()
	end

	local function set(item: Instance, name: string, value: any)
		if item:GetAttribute(name) ~= value then
			item:SetAttribute(name, value)
		end
	end

	local function busy(player: Player): boolean
		for _, name in BUSY do
			if player:GetAttribute(name) then
				return true
			end
		end
		return false
	end

	-- A point of the world on the map of the ground floor, and its height over the deck. Upstairs as well, so a slide is one line.
	local function raw(position: Vector3): (number, number, number)
		local at = CapsuleService.Threshold:PointToObjectSpace(position)
		return -at.X, at.Y, at.Z
	end

	local function world(x: number, y: number, z: number): Vector3
		return CapsuleService.Threshold:PointToWorldSpace(Vector3.new(-x, y, z))
	end

	local function part(parent: Instance, name: string, size: Vector3, at: CFrame, color: Color3): BasePart
		local one = Instance.new("Part")
		one.Name, one.Size, one.CFrame, one.Color = name, size, at, color
		one.Anchored, one.Material, one.CanCollide, one.CanTouch, one.CanQuery, one.CastShadow = true, Enum.Material.SmoothPlastic, false, false, false, false
		one.Parent = parent
		return one
	end

	local function prompt(on: Instance, at: Vector3, what: string, action: string, hold: number, reach: number): (ProximityPrompt, Attachment)
		local hook = Instance.new("Attachment")
		hook.Parent = on
		hook.WorldPosition = at
		local one = Instance.new("ProximityPrompt")
		one.ObjectText, one.ActionText, one.HoldDuration, one.MaxActivationDistance, one.RequiresLineOfSight = what, action, hold, reach, false
		one.Parent = hook
		return one, hook
	end

	local function able(now: any, state: State, player: Player): boolean
		local humanoid = Body.humanoid(player)
		return now.pool == state and now.opened ~= nil and humanoid ~= nil and humanoid.Health > 0 and not busy(player) and (player:GetAttribute("Pinned") or 0) <= clock()
	end

	-- Every button is checked here: the right map, the crew under way, hands free, near enough and not too often.
	local function may(now: any, state: State, player: Player, at: Vector3, reach: number): boolean
		if not able(now, state, player) or state.riders[player] or not Body.near(player, at, reach + 3) or clock() - (state.pressed[player] or -100) < PATIENCE then
			return false
		end
		state.pressed[player] = clock()
		return true
	end

	local function put(player: Player, at: Vector3) -- at: where their feet go
		local character, root, humanoid = player.Character, Body.root(player), Body.humanoid(player)
		if character and root and humanoid then
			Body.unseat(character)
			character:PivotTo(CFrame.new(at + Vector3.yAxis * (humanoid.HipHeight + root.Size.Y / 2 + 0.3)) * root.CFrame.Rotation)
		end
	end

	local function gift(now: any, rank: number, count: number, x: number, y: number, z: number): { any }
		local list = {}
		for i, kind in Finds.gifts({ place = "Pool", rank = rank, gifts = count } :: any, now.random, if RunService:IsStudio() then nil else LootArt.ready) do
			local at = world(x + (i - (count + 1) / 2) * 2.4, y, z)
			local item = StorageService.Spawn(kind, math.floor(RunConfig.Loot[kind].value * now.reward + 0.5), CFrame.new(at), nil, true)
			StorageService.Return(item.id, at)
			table.insert(list, item)
		end
		return list
	end

	-- The next free spot on the edge of the basin, for whoever the water sets down.
	local function edge(state: State): (number, number)
		state.turn = state.turn % #state.deck + 1
		local at = state.deck[state.turn]
		return at.x, at.z
	end

	local function still(state: State): boolean
		return clock() < state.whistle
	end

	local function wave(state: State): (string?, number, number)
		if not state.opened then
			return nil, 0, 0
		end
		return Pool.now(clock() - state.opened, if state.out then clock() - state.out else nil)
	end

	local function drifted(state: State): number
		return Pool.drifted(state.duck.far, state.duck.at, state.duck.drifts, clock())
	end

	-- In the pump room? A canal may run over its roof, and that is not its water.
	local function pump(state: State, x: number, y: number, z: number): boolean
		return y < -Pool.Basin.deep / 2 and Pool.within(state.net.pump, x, z, 1.5) and not Pool.within(state.net.basin, x, z, 0)
	end

	-- Where the feet of somebody are, and how deep the water is there. Nothing for whoever is dead or aboard.
	local function feet(state: State, player: Player): (BasePart?, number, number, number, number)
		local root, humanoid = Body.root(player), Body.humanoid(player)
		if not root or not humanoid or CapsuleService.Contains(root.Position) then
			return nil, 0, 0, 0, 0
		end
		local x, y, z = raw(root.Position)
		local low = y - humanoid.HipHeight - root.Size.Y / 2
		local deep = if z < UP and not pump(state, x, y, z) then Pool.water(state.net, x, z, state.level) else 0
		return root, x, z, low, if deep > 0 and low < Pool.surface(state.level) - 0.1 then deep else 0
	end

	-- Slides ------------------------------------------------------------------------------------------------------

	local function landing(slide: Pool.Slide, fast: boolean?): (number, number)
		local x, z = Pool.at(slide, Pool.whole(slide, fast), fast)
		return x, z
	end

	local function done(state: State, player: Player)
		state.riders[player] = nil
		for _, name in { "Ride", "Slide", "SlideFast" } do
			player:SetAttribute(name, nil)
		end
	end

	local function slide(now: any, player: Player, index: any, fast: any): boolean
		local state: State = now.pool
		local one = if type(index) == "number" and index % 1 == 0 then state.net.slides[index] else nil
		local root = Body.root(player)
		if not one or not root or root.Anchored or not able(now, state, player) or state.riders[player] or player:GetAttribute("Duck") or clock() < (state.slid[player] or 0) then
			return false
		end
		local x, y, z = raw(root.Position)
		if Pool.off(one, x, y - 2.5, z, -6, 20) > 8 then -- at its mouth, or a little way down it already
			return false
		end
		local flies = fast == true and (player:GetAttribute("Gait") == "Sprint" or (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude > Pool.Slide.run * 0.8)
		local humanoid = Body.humanoid(player) :: Humanoid
		if humanoid.Sit then
			Body.unseat(player.Character :: Model)
		end
		state.riders[player] = { slide = index, since = clock(), fast = flies, off = 0, last = clock() }
		state.slid[player] = clock() + Pool.whole(one, flies) / Pool.Slide.speed + Pool.Slide.again
		state.used[index] = clock()
		player:SetAttribute("Ride", "Slide")
		player:SetAttribute("SlideFast", flies)
		player:SetAttribute("Slide", index)
		return true
	end

	local function riding(state: State, dt: number)
		for player, ride in state.riders do
			local one = state.net.slides[ride.slide]
			local root = Body.root(player)
			if player.Parent == nil or not root then
				done(state, player)
				continue
			end
			local far = (clock() - ride.since) * Pool.Slide.speed
			local whole = Pool.whole(one, ride.fast)
			local x, y, z = raw(root.Position)
			local off = Pool.off(one, x, y - 2.5, z, math.min(far - LATE * Pool.Slide.speed, whole), far + 25, ride.fast)
			ride.off = if off > 10 then ride.off + dt else 0
			local lx, lz = landing(one, ride.fast)
			local home = (x - lx) ^ 2 + (z - lz) ^ 2 < (5 + 26 * math.max(0, far - whole) / Pool.Slide.speed) ^ 2 -- or already on their way
			local over = far > whole + LATE * Pool.Slide.speed
			if ride.off > LOST or (over and not home) then -- nobody gets off on the way, and nobody stays up there
				put(player, world(lx, 0, lz))
				over = true
			end
			if over or (far >= whole and home) then
				done(state, player)
			end
		end
	end

	-- In a mouth upstairs? For things, for whoever lies there, and for monsters.
	local function mouth(net: Pool.Net, x: number, z: number, before: number): number?
		for i, one in net.slides do
			local along, aside = Pool.along(one, x, z)
			if along > -before and along < 6 and aside < 3.4 then
				return i
			end
		end
		return nil
	end

	-- Everything that does not move by itself goes down with the same speed as people. The answer is where it is now, or that it has arrived.
	local function sledge(state: State, sled: Sled, dt: number): (number, number, number, boolean)
		local one = state.net.slides[sled.slide]
		sled.far += Pool.Slide.speed * dt
		local x, z, y = Pool.at(one, sled.far)
		return x, y, z, sled.far >= Pool.whole(one)
	end

	-- Things, and whoever is down ---------------------------------------------------------------------------------

	-- Who is in the water, and pushes what is heavy.
	local function pushers(state: State): { Pool.Point }
		local list = {}
		for _, player in Players:GetPlayers() do
			local root, x, z, _, water = feet(state, player)
			if root and water > 0 and not state.riders[player] then
				table.insert(list, { x = x, z = z })
			end
		end
		return list
	end

	local function float(state: State, x: number, z: number, dt: number, people: { Pool.Point }, runs: boolean): (number, number)
		if state.level < 0.9 or still(state) then
			return x, z
		end
		local ax, az = Pool.afloat(state.net, x, z)
		if not ax or not az then
			return x, z
		end
		return Pool.step(state.net, ax, az, dt, people, runs)
	end

	local function near(state: State, x: number, z: number, n: number): (number, number) -- beside the capsule's canal, each a little further
		return state.net.dry.x + (n % 3 - 1) * 2.2 * math.sign(state.net.dry.x), state.net.dry.z - n % 2 * 2.4
	end

	local function loot(now: any, dt: number, people: { Pool.Point }, runs: boolean)
		local state: State = now.pool
		local net = state.net
		local here: { [number]: boolean } = {}
		for _, item in StorageService.Lying() do
			local id = item.id
			here[id] = true
			local x, y, z = raw(item.position)
			local low = y - StorageService.High(id) / 2
			local sled = state.sleds[id]
			if sled then
				local sx, sy, sz, there = sledge(state, sled, dt)
				if there then
					state.sleds[id] = nil
					StorageService.Return(id, world(sx, -0.1, sz))
				else
					StorageService.Float(id, world(sx, sy, sz))
				end
				continue
			end
			local pin = state.pins[id]
			if pin and (pin - item.position).Magnitude < 1 then
				continue -- it lies at the bottom until somebody takes it
			end
			state.pins[id] = nil
			if low > Pool.Slide.top - 3 then
				local mx, mz = toMap(item.position)
				local index = mouth(net, mx, mz, 1)
				if index then
					state.sleds[id] = { slide = index, far = 0 }
				end
				continue
			end
			if z > UP or low > 1 or Pool.depth(net, x, z) == 0 or pump(state, x, y, z) then
				continue
			end
			local nx, nz = float(state, x, z, dt, if item.heavy then people else {}, runs)
			if item.heavy and Pool.home(net, nx, nz) then
				local dx, dz = near(state, nx, nz, id)
				StorageService.Return(id, world(dx, -0.1, dz))
				tools.everybody("PoolHome")
				continue
			end
			local goal = Pool.lies(net, nx, nz, state.level, if item.heavy then HEAVY else SINKS)
			local ny = low + math.clamp(goal - low, -14 * dt, 6 * dt)
			if (nx - x) ^ 2 + (nz - z) ^ 2 + (ny - low) ^ 2 > 0.0001 then
				StorageService.Float(id, world(nx, ny, nz))
			end
		end
		for _, list in { state.sleds, state.pins } :: { any } do
			for id in list do
				if not here[id] then
					list[id] = nil
				end
			end
		end
	end

	-- For something that the server moves without a name: whoever is down, and the thing to catch. rise: how high its middle is over its
	-- underside. add: how much of that is ours to add.
	local function carried(now: any, dt: number, people: { Pool.Point }, runs: boolean, rise: number, add: number): (Vector3) -> (CFrame?, boolean?)
		local state: State = now.pool
		return function(position: Vector3): (CFrame?, boolean?)
			local net = state.net
			local x, y, z = raw(position)
			for i, sled in state.lying do
				if sled.at and (sled.at - position).Magnitude < 3 then
					local sx, sy, sz, there = sledge(state, sled, dt)
					if there then
						table.remove(state.lying, i)
						return CFrame.new(world(sx, 1, sz)), false
					end
					sled.at = world(sx, sy + rise, sz)
					return CFrame.new(world(sx, sy + add, sz)), true
				end
			end
			if y - rise > Pool.Slide.top - 3 then
				local mx, mz = toMap(position)
				local index = mouth(net, mx, mz, 1)
				if index then
					table.insert(state.lying, { slide = index, far = 0, at = position })
				end
				return nil, nil
			end
			if z > UP or y - rise > 1 or Pool.depth(net, x, z) == 0 or pump(state, x, y, z) then
				return nil, nil
			end
			local nx, nz = float(state, x, z, dt, people, runs)
			if Pool.home(net, nx, nz) then
				return CFrame.new(world(net.dry.x, 1, net.dry.z)), false
			end
			local ny = Pool.lies(net, nx, nz, state.level, SINKS)
			if (nx - x) ^ 2 + (nz - z) ^ 2 + (ny + rise - y) ^ 2 < 0.0025 then
				return nil, nil
			end
			return CFrame.new(world(nx, ny + add, nz)), true
		end
	end

	-- Monsters, and the thing to catch ----------------------------------------------------------------------------

	local function beasts(now: any, dt: number, runs: boolean)
		local state: State = now.pool
		local net, t = state.net, clock()
		local there: { [any]: boolean } = {}
		local function animal(one: any, x: number, z: number, chases: boolean, prey: boolean)
			there[one] = true
			local sled = state.beasts[one]
			if sled then
				local sx, sy, sz, over = sledge(state, sled, dt)
				if over then
					state.beasts[one], state.rested[one] = nil, t + 12
					CreatureService.Lift(one, sx, sz, 0)
					if prey then
						CreatureService.Move(sx, sz)
					else
						CreatureService.Dunk(one, sx, sz, Pool.Slide.up) -- on its bottom, and a little surprised
					end
				else
					CreatureService.Lift(one, sx, sz, sy)
				end
				return
			end
			if z > UP then
				local index = if t >= (state.rested[one] or 0) then mouth(net, x, z, 5) else nil
				if index and (chases or t - (state.used[index] or -100) < 8) then -- after somebody, and never by accident
					state.beasts[one] = { slide = index, far = 0 }
				end
			elseif runs and not still(state) and Pool.water(net, x, z, state.level) > 0 then
				local dx, dz = Pool.flow(net, x, z)
				CreatureService.Drift(one, dx * Pool.Waves.hunters * dt, dz * Pool.Waves.hunters * dt)
			end
		end
		for _, beast in CreatureService.Hunters() do
			if not beast.walls and not beast.under then
				animal(beast.hunter, beast.x, beast.z, beast.charging == true, false)
			end
		end
		local prey = CreatureService.Prey()
		if prey then
			animal(prey, prey.mind.x, prey.mind.z, prey.mind.mode == "Run", true)
		end
		for _, list in { state.beasts, state.rested } :: { any } do
			for one in list do
				if not there[one] then
					list[one] = nil
				end
			end
		end
	end

	-- The duck ----------------------------------------------------------------------------------------------------

	local function hop(state: State, player: Player)
		for seat, who in state.seats do
			if who == player then
				state.seats[seat] = nil
			end
		end
		if player:GetAttribute("Duck") then
			player:SetAttribute("Duck", nil)
			player:SetAttribute("Ride", nil)
		end
	end

	local function board(now: any, player: Player): boolean
		local state: State = now.pool
		local root = Body.root(player)
		if not root or root.Anchored or not able(now, state, player) or state.riders[player] or player:GetAttribute("Duck") or player:GetAttribute("HandHold") then
			return false
		end
		local x, y, z = raw(root.Position)
		local dx, dz = Pool.duck(state.net, drifted(state))
		if z > UP or y > 16 or (x - dx) ^ 2 + (z - dz) ^ 2 > (Pool.Duck.reach + 4) ^ 2 then
			return false
		end
		for number = 1, Pool.Duck.seats do
			if not state.seats[number] then
				state.seats[number] = player
				state.who[player].off = 0
				player:SetAttribute("Ride", "Duck")
				player:SetAttribute("Duck", number)
				if clock() - state.duck.hopped > Pool.Duck.again then
					state.duck.hopped = clock()
					local ducks = now.map.pool.ducks
					ducks:SetAttribute("Squeak", (ducks:GetAttribute("Squeak") or 0) + 1)
					CreatureService.Noise("Squeak", root.Position, Pool.Duck.loud)
				end
				return true
			end
		end
		return false
	end

	local function duck(now: any, dt: number)
		local state: State = now.pool
		local drifts = state.level >= 0.9 and not still(state)
		if drifts ~= state.duck.drifts then
			state.duck.far, state.duck.at, state.duck.drifts = drifted(state), clock(), drifts
			local ducks = now.map.pool.ducks
			ducks:SetAttribute("Far", state.duck.far)
			ducks:SetAttribute("Since", state.duck.at)
			ducks:SetAttribute("Drifts", drifts)
		end
		for number, player in state.seats do
			local root = Body.root(player)
			if player.Parent == nil or not root or busy(player) then
				hop(state, player)
				continue
			end
			local x, y, z = raw(root.Position)
			local one = state.who[player]
			local sx, sy, sz = Pool.seat(state.net, drifted(state), state.level, number)
			one.off = if (sx - x) ^ 2 + (sy + 1.5 - y) ^ 2 + (sz - z) ^ 2 > 9 ^ 2 then one.off + dt else 0
			if one.off > LOST + 0.5 then
				hop(state, player) -- they have long gone somewhere else
			end
		end
	end

	-- Waves -------------------------------------------------------------------------------------------------------

	local function hold(now: any, player: Player, index: any): boolean
		local state: State = now.pool
		local at = if type(index) == "number" and index % 1 == 0 then state.holds[index] else nil
		local root = Body.root(player)
		if not at or not root or root.Anchored or not able(now, state, player) or state.riders[player] or player:GetAttribute("Duck") or not wave(state) then
			return false
		end
		local x, y, z = raw(root.Position)
		if z > UP or y > 12 or (x - at.x) ^ 2 + (z - at.z) ^ 2 > (Pool.Hold.reach + 3) ^ 2 then
			return false
		end
		player:SetAttribute("HandHold", index)
		return true
	end

	-- Nobody walks up the stream while the waves run. Whoever seems to is put back to where they were.
	local function against(state: State, runs: boolean)
		for _, player in Players:GetPlayers() do
			local one = state.who[player]
			local root, x, z, low, water = feet(state, player)
			if not one then
				continue
			elseif not runs or not root or water == 0 or still(state) or player:GetAttribute("Ride") or player:GetAttribute("HandHold") or busy(player) then
				one.from = nil
				continue
			end
			local from = one.from
			if not from then
				one.from = { x = x, z = z, way = 0, startX = x, startZ = z }
				continue
			end
			local dx, dz = Pool.flow(state.net, x, z)
			from.way = math.max(0, from.way - (x - from.x) * dx - (z - from.z) * dz)
			from.x, from.z = x, z
			if from.way == 0 then
				from.startX, from.startZ = x, z
			elseif from.way > AGAINST then
				from.x, from.z, from.way = from.startX, from.startZ, 0
				put(player, world(from.startX, math.max(low, -Pool.depth(state.net, from.startX, from.startZ)), from.startZ))
			end
		end
	end

	local function waves(now: any)
		local state: State = now.pool
		local what, _, round = wave(state)
		if what == "Bell" and state.bell ~= round then
			state.bell = round
			CreatureService.Noise("Bell", world(state.net.basin.x, 2, state.net.basin.z), Pool.Waves.loud)
			for _, player in Players:GetPlayers() do -- twice for everybody, and after that only for whoever it concerns
				local root, x, z = feet(state, player)
				if root and (round <= 2 or z < UP and Pool.near(state.net, x, z, 8)) then
					StateService.Tell(player, "PoolBell")
				end
			end
		end
		if not what then
			for _, player in Players:GetPlayers() do
				set(player, "HandHold", nil)
			end
			return
		end
		for _, player in Players:GetPlayers() do
			local index = player:GetAttribute("HandHold")
			local at = index and state.holds[index :: number]
			local root, x, z = feet(state, player)
			if at and (not root or busy(player) or (x - at.x) ^ 2 + (z - at.z) ^ 2 > (Pool.Hold.reach + 4) ^ 2) then
				player:SetAttribute("HandHold", nil)
			end
		end
	end

	-- The plug ----------------------------------------------------------------------------------------------------

	local function pulling(now: any, dt: number)
		local state: State = now.pool
		local plug = state.pull
		if not plug then
			return
		end
		local ready = state.out == nil and clock() >= state.rest
		if plug.Enabled ~= ready then
			plug.Enabled = ready
		end
		local count = 0
		local at = world(state.net.plug.x, 2 - Pool.Basin.deep, state.net.plug.z)
		for player in state.pulls do
			if player.Parent == nil or not ready or not able(now, state, player) or not Body.near(player, at, Pool.Plug.reach + 3) then
				state.pulls[player] = nil
			else
				count += 1
			end
		end
		state.progress = if count == 0 then 0 else state.progress + dt / (if count > 1 then Pool.Plug.two else Pool.Plug.one)
		set(state.home, "Pulls", if count > 0 then math.floor(math.min(1, state.progress) * 20) / 20 else nil)
		if state.progress < 1 then
			return
		end
		state.progress, state.out, state.dry, state.filled = 0, clock(), false, 0
		table.clear(state.pulls)
		plug.Enabled = false
		set(state.home, "Pulls", nil)
		state.home:SetAttribute("Plug", state.out)
		tools.everybody("PoolPlug")
		CreatureService.Noise("Clatter", at, 90)
	end

	-- The door closes, and nobody and nothing stays behind it but the one good thing that waits there.
	local function flush(now: any)
		local state: State = now.pool
		for _, player in Players:GetPlayers() do
			local root = Body.root(player)
			if root and pump(state, raw(root.Position)) then
				local x, z = edge(state)
				put(player, world(x, 0, z))
				StateService.Tell(player, "PoolOut")
			end
		end
		local function out(position: Vector3): (CFrame?, boolean?)
			if pump(state, raw(position)) then
				local x, z = edge(state)
				return CFrame.new(world(x, 1, z)), false
			end
			return nil, nil
		end
		CarryService.Refloat(out)
		tools.refloat(out)
		for _, item in StorageService.Lying() do
			local pin = state.pins[item.id]
			if pump(state, raw(item.position)) and not (pin and (pin - item.position).Magnitude < 1) then
				local x, z = edge(state)
				StorageService.Return(item.id, world(x, -0.1, z))
			end
		end
	end

	local function water(now: any)
		local state: State = now.pool
		local since = if state.out then clock() - state.out else nil
		local level = Pool.level(since)
		if level ~= state.level and (clock() - state.filled > 0.45 or level == 0 or level == 1) then
			state.level, state.filled = level, clock()
			now.map.pool.set(level)
		end
		local open = Pool.open(since)
		if open ~= state.open then
			state.open = open
			local door: BasePart = now.map.pool.door
			door.CanCollide, door.CanQuery = not open, not open
			door:SetAttribute("Open", open)
			if not open then
				flush(now)
			end
		end
		if since and since >= Pool.Plug.dry and not state.dry then
			state.dry = true
			tools.everybody("PoolFill")
		end
		if since and level == 1 and since > Pool.Plug.dry then
			state.out, state.rest = nil, clock() + Pool.Plug.rest
			state.home:SetAttribute("Plug", nil)
		end
		if state.level < 0.5 then -- whoever swam there lies on dry tiles now and waits
			for _, beast in CreatureService.Hunters() do
				if beast.z < UP and Pool.within(state.net.basin, beast.x, beast.z, -1) and Pool.depth(state.net, beast.x, beast.z) > 2 then
					CreatureService.Stick(beast.hunter, 0.6)
				end
			end
		end
	end

	-- People: wading, wet feet, breath, the bench ------------------------------------------------------------------

	local function spilled(state: State, x: number, z: number, low: number): boolean
		if z < UP and low < 1 and low > -1 then
			for _, one in state.spills do
				if Pool.within(one, x, z, 0) then
					return true
				end
			end
		end
		return false
	end

	local function saunas(now: any, state: State, act: (CFrame, number) -> ()) -- every hut that still stands
		for i, thing in now.map.plan.things do
			if thing.kind == "SaunaHut" and not now.map.homes[i]:GetAttribute("Broken") then
				act(now.map.place(Vector3.new(thing.x, -0.1, thing.z)) * CFrame.Angles(0, thing.turn or 0, 0), i)
			end
		end
	end

	local function person(now: any, state: State, player: Player, dt: number, huts: { CFrame }, heavy: { Pool.Point })
		if player:GetAttribute("LunchBy") then return end
		local one = state.who[player]
		local root, x, z, low, deep = feet(state, player)
		if not root or busy(player) then
			one.under, one.sits = 0, 0
			for _, name in { "Wade", "Hushed" } do
				set(player, name, nil)
			end
			if not root then
				one.wet = 0
				set(player, "Wet", nil)
			end
			return
		end
		local t = clock()
		local rides = player:GetAttribute("Ride") ~= nil
		local wades = deep > 0.3 and not rides
		local ankle = not wades and not rides and spilled(state, x, z, low)
		local pace = if wades and deep < Pool.Swim then Pool.Wade elseif ankle then Pool.Spill.pace else nil
		if pace == Pool.Wade then -- behind something heavy that floats one walks as on land
			for _, thing in heavy do
				if (thing.x - x) ^ 2 + (thing.z - z) ^ 2 < Pool.Float.reach ^ 2 then
					pace = nil
				end
			end
		end
		set(player, "Wade", pace)
		set(player, "Hushed", if wades or ankle then Pool.Quiet else nil)

		-- Arms full of something heavy, nobody swims. It does not sink, it floats.
		if wades and deep >= Pool.Swim then
			local held = StorageService.Held(player)
			local row = held and RunConfig.Loot[held.kind]
			if held and row and row.heavy and StorageService.Lose(player.UserId, root.CFrame, held.slot) then
				StateService.Tell(player, "PoolFloats")
			end
		end

		-- Wet feet leave prints, upstairs too.
		if wades or ankle then
			one.wet = t + Pool.Wet.lasts
		end
		local wet = one.wet > t
		set(player, "Wet", if wet then one.wet else nil)
		local mx, mz = toMap(root.Position)
		local _, high = raw(now.map.place(Vector3.new(mx, -0.1, mz)).Position)
		local silent = not wet or wades or rides or math.abs(low - high) > Moon.Lifted
		Moon.walk(state.prints, player.UserId, mx, mz, t, player:GetAttribute("Gait") == "Sneak", silent)

		-- Under water for long: up they come, coughing. Nobody drowns here.
		local _, y = raw(root.Position)
		if deep >= Pool.Swim and y + 1.5 < Pool.surface(state.level) - 0.3 then
			one.under += dt
			if one.under >= Pool.Breath then
				one.under = 0
				put(player, world(x, Pool.surface(state.level) - 2.6, z))
				player:SetAttribute("Cough", t + Pool.Cough)
				player:SetAttribute("SlowUntil", math.max(player:GetAttribute("SlowUntil") or 0, t + Pool.Cough))
				StateService.Tell(player, "PoolCough")
			end
		else
			one.under = 0
		end

		-- The bench of a sauna: everybody keeps their clothes on, and sits still.
		local sits = false
		for _, hut in huts do
			local at = hut:PointToObjectSpace(root.Position)
			sits = sits or math.abs(at.X) < 8.4 and math.abs(at.Z) < 7.6 and at.Y > 0 and at.Y < 11
		end
		if sits and (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude < 2.5 then
			one.sits += dt
			if one.sits >= Pool.Sauna.sits then
				one.sits = 0
				player:SetAttribute("Sauna", t + Pool.Sauna.lasts)
				StateService.Tell(player, "PoolWarm")
			end
		elseif not sits then
			one.sits = 0
		end
		set(player, "Steamed", if sits and one.sits > 1 then math.floor(one.sits) else nil)
	end

	local function mirror(now: any, state: State) -- the prints, for every screen
		local prints = state.prints
		for slot in prints.changed do
			local one = prints.slots[slot]
			state.marks:SetAttribute(tostring(slot), if one then now.map.place(Vector3.new(one.x, -0.02, one.z)).Position else nil)
		end
		table.clear(prints.changed)
	end

	-- What can be used --------------------------------------------------------------------------------------------

	local function whistle(now: any, state: State, home: Instance, at: CFrame, index: number)
		local spot = at * CFrame.new(0, 4.5, 3.6)
		local blow = prompt(home, spot.Position, "Lifeguard's chair", "Sit down and whistle", 0.4, Pool.Whistle.reach)
		local place = Instance.new("Seat")
		place.Name, place.Size, place.Transparency = "GuardSeat", Vector3.new(2.6, 0.4, 2.4), 1
		place.Anchored, place.CanCollide, place.CanTouch, place.CanQuery = true, false, false, false
		place.CFrame, place.Parent = at * CFrame.new(0, 7, -0.4) * CFrame.Angles(0, math.pi, 0), home
		table.insert(state.links, blow.Triggered:Connect(function(player)
			if not may(now, state, player, spot.Position, Pool.Whistle.reach) or now.map.homes[index]:GetAttribute("Broken") then
				return
			elseif clock() - state.blown < Pool.Whistle.again then
				StateService.Tell(player, "PoolSoon")
				return
			end
			hop(state, player)
			local humanoid, character = Body.humanoid(player), player.Character
			if humanoid and character and not player:GetAttribute("Carrying") and place.Occupant == nil then
				Body.unseat(character)
				place:Sit(humanoid)
			end
			state.blown, state.whistle = clock(), clock() + Pool.Whistle.lasts
			state.home:SetAttribute("WhistleAt", spot.Position)
			state.home:SetAttribute("Whistle", state.whistle)
			CreatureService.Noise("Whistle", spot.Position, Pool.Whistle.loud, player.UserId)
			for _, beast in CreatureService.Hunters() do
				if not beast.walls and beast.z < UP and Pool.water(state.net, beast.x, beast.z, state.level) > 0 then
					CreatureService.Stick(beast.hunter, Pool.Whistle.lasts)
				end
			end
			tools.everybody("PoolWhistle", player.DisplayName)
		end))
	end

	local function towel(now: any, state: State, home: Instance, at: CFrame, index: number)
		local spot = at * CFrame.new(0, 4, 0.8)
		local take = prompt(home, spot.Position, "Towel rail", "Dry your feet", 0.2, Pool.Wet.towel)
		table.insert(state.links, take.Triggered:Connect(function(player)
			if not may(now, state, player, spot.Position, Pool.Wet.towel) or now.map.homes[index]:GetAttribute("Broken") then
				return
			end
			state.who[player].wet = 0
			player:SetAttribute("Wet", nil)
			StateService.Tell(player, "PoolDry")
			take.Enabled = false
			task.delay(Pool.Wet.rest, function()
				take.Enabled = now.pool == state
			end)
		end))
	end

	local function stones(now: any, state: State, home: Instance, at: CFrame, x: number, z: number, index: number)
		local spot = at * CFrame.new(-5.6, 4, 4.4)
		local pour = prompt(home, spot.Position, "Hot stones", "Pour water on them", 0.6, Pool.Sauna.reach)
		table.insert(state.links, pour.Triggered:Connect(function(player)
			if clock() < state.steam - Pool.Sauna.steam + Pool.Sauna.again or not may(now, state, player, spot.Position, Pool.Sauna.reach) or now.map.homes[index]:GetAttribute("Broken") then
				return
			end
			state.steam, state.steamAt = clock() + Pool.Sauna.steam, { x = x, z = z }
			state.home:SetAttribute("SteamAt", spot.Position)
			state.home:SetAttribute("Steam", state.steam)
			CreatureService.Noise("Hiss", spot.Position, 25, player.UserId)
			for _, other in Players:GetPlayers() do
				local root = Body.root(other)
				if root and (root.Position - spot.Position).Magnitude < Pool.Sauna.cloud + 10 then
					StateService.Tell(other, "PoolSteam")
				end
			end
		end))
	end

	local function plug(now: any, state: State)
		local at = world(state.net.plug.x, 2.4 - Pool.Basin.deep, state.net.plug.z)
		local pull = prompt(now.map.pool.door, at, "The plug", "Pull together", Pool.Plug.one + 0.4, Pool.Plug.reach)
		pull.Name = "Plug"
		state.pull = pull
		table.insert(state.links, pull.PromptButtonHoldBegan:Connect(function(player)
			if able(now, state, player) and state.out == nil and Body.near(player, at, Pool.Plug.reach + 3) then
				state.pulls[player] = true
			end
		end))
		table.insert(state.links, pull.PromptButtonHoldEnded:Connect(function(player)
			state.pulls[player] = nil
		end))
	end

	-- A wall broke beside a canal: it runs over.
	local function spill(now: any, state: State, x: number, z: number)
		if z > UP or #state.spills >= SPILLS or spilled(state, x, z, 0) then
			return
		end
		for _, one in state.net.canals do
			if Pool.within(one, x, z, Pool.Spill.reach) then
				local wide = Pool.Spill.wide
				table.insert(state.spills, { x = x, z = z, w = wide, d = wide })
				local sheet = part(state.home, "Spill", Vector3.new(wide, 0.12, wide), now.map.place(Vector3.new(x, 0.02, z)), WATER)
				sheet.Transparency, sheet.Reflectance = 0.5, 0.08
				return
			end
		end
	end

	-- The finds ----------------------------------------------------------------------------------------------------

	local function found(id: string)
		Tally.secret(Players:GetPlayers(), "Find" .. id)
		tools.everybody("Find" .. id)
	end

	local function met(at: Vector3, reach: number): boolean
		for _, player in Players:GetPlayers() do
			local root = Body.root(player)
			if root and not CapsuleService.Contains(root.Position) and (root.Position - at).Magnitude <= reach then
				return true
			end
		end
		return false
	end

	-- A ring with something on it: the key to a locker. And the locker it fits, which is full.
	local function key(now: any, state: State)
		local net = state.net
		local x, z = if net.spread then net.spread.x + 5 else net.basin.x + 12, if net.spread then net.spread.z + 5 else net.basin.z
		local ring = part(state.home, "PoolKey", Vector3.new(4, 1, 4), CFrame.new(world(x, -Pool.Top, z)), Color3.fromHex("D2564C"))
		ring.Transparency = 1
		CollectionService:AddTag(ring, "PoolRing")
		ring:AddTag("Glide")
		local act, row = Finds.Acts.Keyring, Finds.Rows.LostKey
		local reach = prompt(ring, ring.Position + Vector3.yAxis, row.name, act.action, act.hold, 8)
		state.key = { part = ring, x = x, z = z, met = false }
		table.insert(state.links, reach.Triggered:Connect(function(player)
			if not state.key or not may(now, state, player, ring.Position, 8) then
				return
			end
			state.key = nil
			ring:Destroy()
			tools.everybody("PoolKey")
			local lockers = {}
			for i, thing in now.map.plan.things do
				if thing.kind == "PoolLockers" and not now.map.homes[i]:GetAttribute("Broken") then
					table.insert(lockers, i)
				end
			end
			local function unpack(px: number, pz: number, y: number)
				gift(now, row.rank :: number, row.gifts :: number, px, y, pz)
				tools.everybody("PoolLocker")
			end
			local index = if #lockers > 0 then lockers[now.random:NextInteger(1, #lockers)] else nil
			if not index then -- every last one of them is broken, so it lies right here
				local _, px, pz = feet(state, player)
				unpack(px, pz, 0)
				return
			end
			local thing, home = now.map.plan.things[index], now.map.homes[index]
			local at = now.map.place(Vector3.new(thing.x, -0.1, thing.z)) * CFrame.Angles(0, thing.turn or 0, 0)
			local spot = at * CFrame.new(3.6, 4.5, 2)
			home:SetAttribute("Key", spot.Position) -- every screen shows which one
			local open = prompt(home, spot.Position, "Number 74", "Unlock", 0.6, 8)
			local over = false
			local function empty()
				if over or now.pool ~= state then
					return
				end
				over, open.Enabled = true, false
				home:SetAttribute("Key", nil)
				home:SetAttribute("Unlocked", true)
				local fx, fy, fz = raw((at * CFrame.new(2.4, 0, 4)).Position)
				unpack(fx, fy, fz)
			end
			table.insert(state.links, open.Triggered:Connect(function(who)
				if may(now, state, who, spot.Position, 8) then
					empty()
				end
			end))
			table.insert(state.links, home:GetAttributeChangedSignal("Broken"):Connect(empty)) -- the quick way works as well
		end))
	end

	local function diver(now: any, state: State)
		local basin, deep = state.net.basin, Pool.Basin.deep
		local at = CFrame.new(world(basin.x - state.net.tower * 20, -deep, basin.z + basin.d / 2 - 7)) * CapsuleService.Threshold.Rotation
		local body = part(state.home, "PoolDiver", Vector3.new(2, 2.2, 1.2), at * CFrame.new(0, 2.6, 0), Color3.fromHex("2C6F70"))
		if ShopDress.Has("PoolDiver") then
			body.Transparency = 1
			ShopDress.Put(state.home, "PoolDiver", at * CFrame.Angles(0, math.pi, 0), nil, true)
		else
			part(state.home, "DiverHead", Vector3.new(1.3, 1.3, 1.3), at * CFrame.new(0, 4.4, 0), Color3.fromHex("E8B48A"))
			part(state.home, "DiverMask", Vector3.new(1.1, 0.6, 0.3), at * CFrame.new(0, 4.5, -0.6), Color3.fromHex("C4504A"))
			part(state.home, "DiverLegs", Vector3.new(1.8, 1.5, 1.8), at * CFrame.new(0, 0.75, -0.3), Color3.fromHex("2C6F70"))
			part(state.home, "DiverSign", Vector3.new(3, 1.6, 0.2), at * CFrame.new(2.6, 1.2, 0), WOOD)
		end
		body:SetAttribute("Needs", Pool.Diver.holds)
		CollectionService:AddTag(body, "PoolDiver")
		state.diver = { part = body, met = false, held = {} }
	end

	-- The best thing that lies under water, or what he has kept for whoever lasted as long as he did.
	local function reveal(now: any, state: State)
		local best, worth = nil :: Vector3?, 0
		local items = StorageService.Ledger().items
		for _, item in StorageService.Lying() do
			local row = items[item.id]
			local x, y, z = raw(item.position)
			if row and row.value > worth and z < UP and y < 0 and (Pool.depth(state.net, x, z) > 0 or pump(state, x, y, z)) then
				best, worth = item.position, row.value
			end
		end
		now.map.folder:SetAttribute("Revealed", if best then HttpService:JSONEncode({ { x = math.round(best.X), y = math.round(best.Y), z = math.round(best.Z), k = "Goal" } }) else nil)
		return best ~= nil
	end

	local function finds(now: any, state: State, dt: number)
		local one = state.key
		if one and not one.met and met(one.part.Position, Finds.Acts.Keyring.near) then
			one.met = true
			found("LostKey")
		end
		local him = state.diver
		if not him then
			return
		elseif not him.met and met(him.part.Position, Finds.Acts.Breath.near) then
			him.met = true
			found("PoolDiver")
		end
		if him.shows then
			if clock() > him.shows then
				now.map.folder:SetAttribute("Revealed", nil)
				him.shows = nil
				state.diver = nil -- he has his record now, and goes on
			else
				reveal(now, state)
			end
			return
		end
		local most = 0
		for _, player in Players:GetPlayers() do
			local root = Body.root(player)
			local under = state.who[player].under
			if root and under > 0 and Body.near(player, him.part.Position, Pool.Diver.near) then
				him.held[player] = (him.held[player] or 0) + dt
				most = math.max(most, him.held[player])
				if him.held[player] >= Pool.Diver.holds then
					him.shows = clock() + Finds.Acts.Breath.lasts
					him.part:SetAttribute("Done", true)
					tools.everybody("PoolDiver")
					if not reveal(now, state) then
						local x, _, z = raw(him.part.Position)
						for _, item in gift(now, 4, 1, x, -Pool.Basin.deep, z - 4) do
							state.pins[item.id] = StorageService.At(item.id) :: Vector3
						end
						reveal(now, state)
					end
					return
				end
			else
				him.held[player] = nil
			end
		end
		set(him.part, "Held", if most > 0 then math.floor(most) else nil)
	end

	-- Everything that is there from the start ------------------------------------------------------------------------

	-- Three good things at the bottom, and a very good one behind the door. They stay down until somebody takes them.
	local function treasure(now: any, state: State)
		local net, deep = state.net, Pool.Basin.deep
		local b = net.basin
		local spots: { Pool.Point } = {}
		for x = b.x - b.w / 2 + 5, b.x + b.w / 2 - 5, 5 do
			for z = b.z - b.d / 2 + Pool.Basin.shelf + deep + 3, b.z + b.d / 2 - 5, 4 do
				local free = (x - net.plug.x) ^ 2 + (z - net.plug.z) ^ 2 > 8 ^ 2 and math.abs(x - net.door.x) > 6
				for _, thing in now.map.plan.things do
					free = free and (thing.kind == "PoolBasin" or not Pool.within(thing, x, z, 2))
				end
				if free then
					table.insert(spots, { x = x, z = z })
				end
			end
		end
		now.random:Shuffle(spots)
		local function pinned(rank: number, x: number, z: number)
			for _, item in gift(now, rank, 1, x, -deep - 0.1, z) do
				state.pins[item.id] = StorageService.At(item.id) :: Vector3
			end
		end
		for i = 1, math.min(#spots, Pool.Plug.gifts) do
			pinned(3, spots[i].x, spots[i].z)
		end
		pinned(5, net.pump.x, net.pump.z + 2)
	end

	-- The treasure of the pool sits on a ring in the middle of the deep end, and goes where the water goes.
	local function afloat(state: State)
		state.sought = true
		local items = StorageService.Ledger().items
		for _, one in StorageService.Lying() do
			if items[one.id].kind == "PoolTreasure" and not state.gold then
				local b = state.net.basin
				state.gold = one.id
				StorageService.Return(one.id, world(b.x, -Pool.Top, b.z + 3))
				local ring = part(state.home, "PoolRingGold", Vector3.new(5, 1.4, 5), CFrame.new(world(b.x, -Pool.Top, b.z + 3)), Color3.fromHex("F2C02E"))
				ring.Transparency = 1
				CollectionService:AddTag(ring, "PoolRing")
				ring:AddTag("Glide")
				state.ring = ring
			end
		end
	end

	local function rings(state: State, dt: number, runs: boolean)
		local ring, id = state.ring, state.gold
		if ring and id then
			local at = StorageService.At(id)
			if at then
				local x, y, z = raw(at)
				local spot = world(x, y - StorageService.High(id) / 2 + 0.3, z)
				if (spot - ring.Position).Magnitude > 0.03 then
					ring.CFrame = CFrame.new(spot)
				end
			else -- somebody has it
				ring:Destroy()
				state.ring, state.gold = nil, nil
			end
		end
		local one = state.key
		if one then
			one.x, one.z = float(state, one.x, one.z, dt, {}, runs)
			local spot = world(one.x, Pool.lies(state.net, one.x, one.z, state.level, 0.4) + 0.5, one.z)
			if (spot - one.part.Position).Magnitude > 0.03 then
				one.part.CFrame = CFrame.new(spot)
			end
		end
	end

	local function newcomer(state: State, player: Player)
		state.who[player] = state.who[player] or { wet = 0, under = 0, sits = 0, off = 0 }
	end

	local function ask(now: any, player: Player, what: any, index: any, fast: any)
		local state: State = now.pool
		if not now.opened or clock() - (state.sent[player] or -100) < OFTEN then
			return
		end
		state.sent[player] = clock()
		newcomer(state, player)
		local good = true
		if what == "Slide" then
			good = slide(now, player, index, fast)
		elseif what == "Hold" then
			good = hold(now, player, index)
		elseif what == "Duck" then
			good = board(now, player)
		elseif what == "Off" then
			hop(state, player)
			set(player, "HandHold", nil)
		end
		if not good then
			StateService.Pool:FireClient(player, "No", what) -- their screen has begun already, and stops again
		end
	end

	local function beat(now: any, dt: number)
		local state: State = now.pool
		local runs = wave(state) == "Run"
		local people = pushers(state)
		riding(state, dt)
		duck(now, dt)
		loot(now, dt, people, runs)
		CarryService.Refloat(carried(now, dt, people, runs, 0.65, 0))
		tools.refloat(carried(now, dt, people, runs, 1.3, 1.3))
		beasts(now, dt, runs)
		rings(state, dt, runs)
		against(state, runs)
	end

	return { Slides = {
		load = function(now: any)
			local map = now.map
			local plan = map.plan
			if not plan.pool or not map.pool then -- the plain shop that stands in for a map that could not be built
				return
			end
			local net: Pool.Net = plan.pool
			local marks = Instance.new("Folder")
			marks.Name, marks.Parent = "PoolPrints", map.pool.home
			local state: State = {
				net = net, home = map.pool.home, quiet = 0, wait = 0, links = {}, sent = {}, pressed = {}, who = {}, riders = {}, slid = {}, holds = Pool.holds(net, plan.things), seats = {},
				duck = { far = 0, at = clock(), drifts = false, hopped = -100 }, rest = 0, pulls = {}, progress = 0, level = 1, filled = 0, dry = false, open = false,
				whistle = 0, blown = -100, steam = -100, bell = 0, pins = {}, sleds = {}, beasts = {}, rested = {}, lying = {}, used = {},
				prints = Moon.prints(), noses = setmetatable({}, { __mode = "k" }), marks = marks, spills = {}, deck = {}, turn = 0, sought = false,
			}
			now.pool = state
			local b = net.basin
			for x = b.x - 32, b.x + 32, 4 do -- on the side of the capsule, where nothing stands and no canal begins
				local z = b.z - b.d / 2 - 5
				local free = Pool.depth(net, x - 2, z) == 0 and Pool.depth(net, x + 2, z) == 0
				for _, thing in plan.things do
					free = free and (thing.kind == "PoolBasin" or not Pool.within(thing, x, z, 2))
				end
				if free then
					table.insert(state.deck, { x = x, z = z })
				end
			end
			if #state.deck == 0 then
				table.insert(state.deck, { x = net.dry.x, z = net.dry.z })
			end
			for i, thing in plan.things do
				local home = map.homes[i]
				local at = map.place(Vector3.new(thing.x, -0.1, thing.z)) * CFrame.Angles(0, thing.turn or 0, 0)
				local stand = if thing.kind == "LifeguardChair" or thing.kind == "TowelRail" or thing.kind == "SaunaHut" then home:FindFirstChildWhichIsA("BasePart") else nil
				if stand and thing.kind == "LifeguardChair" then
					whistle(now, state, stand, at, i)
				elseif stand and thing.kind == "TowelRail" then
					towel(now, state, stand, at, i)
				elseif stand then
					stones(now, state, stand, at, thing.x, thing.z, i)
				end
			end
			plug(now, state)
			treasure(now, state)
			local has = map.finds or {}
			if table.find(has, "LostKey") then
				key(now, state)
			end
			if table.find(has, "PoolDiver") then
				diver(now, state)
			end

			-- What the clients need to do the same sums.
			local lines = Instance.new("StringValue")
			lines.Name, lines.Value, lines.Parent = "Net", HttpService:JSONEncode(net), state.home
			local holds = Instance.new("StringValue")
			holds.Name, holds.Value, holds.Parent = "Holds", HttpService:JSONEncode(state.holds), state.home
			state.home:SetAttribute("Base", CapsuleService.Threshold)
			CollectionService:AddTag(state.home, "PoolNet")

			CreatureService.Ground = function(x: number, z: number): number -- knee-deep they wade, and who can swims with its back out of the water
				local deep = if z < UP then Pool.depth(net, x, z) else 0
				return if deep <= Pool.Swim then -deep else Pool.lies(net, x, z, state.level, 2)
			end
			CreatureService.Drag = function(x: number, z: number): number
				if z > UP then
					return 1
				end
				local water = Pool.water(net, x, z, state.level)
				return if water > 0.3 and water < Pool.Swim then Pool.Wade elseif spilled(state, x, z, 0) then Pool.Spill.pace else 1
			end
			CreatureService.Apart = function(root: BasePart, x: number, z: number, scale: number): boolean -- nobody is caught from the edge of a dry basin
				local _, y = raw(root.Position)
				local _, high = raw(map.place(Vector3.new(x, -0.1, z)).Position)
				return math.abs(y - 3 - high - (CreatureService.Ground :: any)(x, z)) > 7.5 * math.max(1, scale)
			end
			CreatureService.Track = function(mind: any): any
				local nose = state.noses[mind]
				if not nose then
					nose = Moon.nose()
					state.noses[mind] = nose
				end
				return Moon.follow(state.prints, nose, mind.x, mind.z, clock())
			end
			CreatureService.Unseen = function(mind: any, who: any): boolean
				local player = Players:GetPlayerByUserId(who.id)
				if player and player:GetAttribute("Duck") and mind.z < UP and Pool.water(net, mind.x, mind.z, state.level) > 0 then
					return true -- from down there it is only a duck
				end
				local steam = state.steamAt
				if steam and clock() < state.steam then
					local function inside(x: number, z: number): boolean
						return (x - steam.x) ^ 2 + (z - steam.z) ^ 2 < Pool.Sauna.cloud ^ 2
					end
					return (inside(mind.x, mind.z) or inside(who.x, who.z)) and (who.x - mind.x) ^ 2 + (who.z - mind.z) ^ 2 > Pool.Sauna.sight ^ 2
				end
				return false
			end
			SmashService.Broke = function(x: number, z: number, wall: boolean?)
				if wall and now.pool == state then
					spill(now, state, x, z)
				end
			end
			for _, player in Players:GetPlayers() do
				newcomer(state, player)
			end
			table.insert(state.links, Players.PlayerRemoving:Connect(function(player)
				hop(state, player)
				for _, list in { state.who, state.riders, state.slid, state.sent, state.pressed, state.pulls } :: { any } do
					list[player] = nil
				end
			end))
			table.insert(state.links, RunService.Heartbeat:Connect(function(dt)
				state.quiet += dt
				state.wait += dt
				if now.pool == state and now.opened and state.opened and state.wait >= BEAT and state.quiet < 0.6 then -- it stands still when the contract does
					local passed = math.min(state.wait, 0.25)
					state.wait = 0
					beat(now, passed)
				end
			end))
			table.insert(state.links, StateService.Pool.OnServerEvent:Connect(function(player, what, index, fast)
				if player:GetAttribute("LunchBy") then return end
				if now.pool == state then
					ask(now, player, what, index, fast)
				end
			end))
		end,
		step = function(now: any, at: number)
			local state: State? = now.pool
			if not state then
				return
			end
			state.quiet = 0
			local dt = math.clamp(at - ((now :: any).poolLast or at), 0, 1)
			;(now :: any).poolLast = at
			if not state.opened then
				state.opened = clock()
				state.home:SetAttribute("Opened", state.opened)
			end
			if not state.sought then
				afloat(state)
			end
			for _, player in Players:GetPlayers() do
				newcomer(state, player)
			end
			pulling(now, dt)
			water(now)
			waves(now)
			local huts, heavy = {}, {}
			saunas(now, state, function(hut)
				table.insert(huts, hut)
			end)
			for _, item in StorageService.Lying() do
				local x, _, z = raw(item.position)
				if item.heavy and z < UP and not state.pins[item.id] and Pool.water(state.net, x, z, state.level) > 0 then
					table.insert(heavy, { x = x, z = z })
				end
			end
			for _, player in Players:GetPlayers() do
				person(now, state, player, dt, huts, heavy)
			end
			Moon.fade(state.prints, clock(), Pool.Wet.lasts)
			mirror(now, state)
			finds(now, state, dt)
		end,
		unload = function(now: any)
			local state: State? = now.pool
			now.pool = nil
			if state then
				for _, link in state.links do
					link:Disconnect()
				end
				now.map.folder:SetAttribute("Revealed", nil)
				CreatureService.Ground, CreatureService.Drag, CreatureService.Apart, CreatureService.Track, CreatureService.Unseen = nil, nil, nil, nil, nil
				SmashService.Broke = nil
			end
			for _, player in Players:GetPlayers() do
				for _, name in ATTRIBUTES do
					player:SetAttribute(name, nil)
				end
			end
		end,
	} }
end
