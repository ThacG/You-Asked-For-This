--!strict
-- What the sea floor does: everybody's air, the diving bells and vents, sharing with a friend, the turtle that fetches whoever is out of
-- air, the currents, what floats and what the whale's song does. The server alone decides. A client only moves its own body as the
-- attribute Stream says, sinks slowly, and draws the rest, see DeepController. Numbers and rules: shared/Deep. PlaceService runs this.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Body)
local CapsuleService = require(script.Parent.Services.CapsuleService)
local CarryService = require(script.Parent.Services.CarryService)
local Currents = require(script.Parent.Currents)
local CurseService = require(script.Parent.Services.CurseService)
local Meets = require(ReplicatedStorage.Run.Meets)
local Stop = require(script.Parent.LunchClock)
local Config = require(ReplicatedStorage.Run.RunConfig)
local Problems = require(ReplicatedStorage.Run.Problems)
local Deep = require(ReplicatedStorage.Run.Deep)
local SmashService = require(script.Parent.Services.SmashService)
local StateService = require(script.Parent.Services.StateService)
local StorageService = require(script.Parent.Services.StorageService)
local Treasures = require(ReplicatedStorage.Run.Treasures)
local Trip = require(ReplicatedStorage.Run.Trip)

local ATTRIBUTES = { "Air", "Stream", "Wade", "Turtle", "Clammed" }
local RISE = 8 -- how high the turtle swims over the way
local DOME = 18 -- this far from the middle of a dome is inside it
local STAYS = { Parcel = true, Mug = true, Cash = true } -- what a task needs lies where somebody put it
local GLIDE = 3 -- seconds loot needs on its way in the whale's song
-- These anchor whoever they take and let go of them again, so the turtle leaves the anchor to them.
local ANCHORED_BY = { "Swallowed", "Frozen", "Whirled", "Detention" }

type Ride = { root: BasePart, from: CFrame, to: CFrame, since: number }
type One = { air: number, low: boolean, ride: Ride?, blown: { [number]: number }, held: Humanoid? }
type Glide = { from: Vector3, to: Vector3, since: number }
type Floating = { since: number, x: number, z: number }
type Sea = {
	who: { [Player]: One }, foot: { [number]: number }, bells: { { x: number, z: number, stand: Vector3 } }, vents: { { x: number, z: number } },
	away: { [number]: boolean }, floats: { [number]: Floating }, glides: { [number]: Glide }, song: number?, last: number?, held: { [number]: boolean }, -- held: what somebody has had in their hands
}

return function(tools: any): { [string]: any }
	local toMap = tools.toMap

	local function busy(player: Player): boolean -- in a belly, in the air, in the hand of somebody, or a block of ice
		return (player:GetAttribute("Swallowed") or player:GetAttribute("Frozen") or player:GetAttribute("Flight") or player:GetAttribute("Whirled") or player:GetAttribute("Detention") or player:GetAttribute("Pawed") or player:GetAttribute("Bubble")) and true or false
	end

	local function set(player: Player, name: string, value: any)
		if player:GetAttribute(name) ~= value then
			player:SetAttribute(name, value)
		end
	end

	local function ground(now: any, x: number, z: number, up: number): Vector3
		return now.map.place(Vector3.new(x, up - 0.1, z)).Position
	end

	local function walkable(now: any, x: number, z: number): boolean
		local layout = now.map.layout
		local column, row = math.round((x + layout.Half) / layout.Step), math.round(z / layout.Step)
		return column >= 0 and column < layout.Side and now.deep.foot[row * layout.Side + column + 1] ~= nil
	end

	local function current(now: any, x: number, z: number, clock: number): (number, number)
		local folder = now.map.folder
		if not folder:GetAttribute("MeetFlood") then
			return Deep.current(now.map.plan.tide or {}, x, z, clock)
		end
		local open = folder:GetAttribute("OpenAt")
		if not open or z < 8 or Stop.inside(ground(now, x, z, 2)) then return 0, 0 end
		local row = Meets.Rows.Flood.Underwater
		local dx, dz = Meets.current(folder:GetAttribute("Seed"), clock-open)
		for d = 1, row.shelter, 2 do
			if not walkable(now, x-dx*d, z-dz*d) then return 0, 0 end
		end
		return dx*Config.Speed.Walk*row.push, dz*Config.Speed.Walk*row.push
	end

	-- The nearest spot somebody can stand on, from a few rings around.
	local function beside(now: any, x: number, z: number): (number?, number?)
		local step = now.map.layout.Step
		for ring = 0, 12 do
			for i = -ring, ring do
				for _, off in { { i, -ring }, { i, ring }, { -ring, i }, { ring, i } } do
					local cx, cz = math.round(x / step + off[1]) * step, math.round(z / step + off[2]) * step
					if walkable(now, cx, cz) then
						return cx, cz
					end
				end
			end
		end
		return nil, nil
	end

	-- Is this a place to breathe? Aboard, inside a dome or under a bell.
	local function filling(now: any, position: Vector3): boolean
		if CapsuleService.Home(position) or CapsuleService.Contains(position) then
			return true
		end
		local x, z = toMap(position)
		if now.map.air then -- a chapter of the story says itself where there is air, see StoryService
			return now.map.air(x, z)
		end
		for i, home in now.map.plan.homes do
			if SmashService.Stands(i) and math.abs(x - home.x) <= DOME and math.abs(z - home.z) <= DOME then
				return true
			end
		end
		for _, bell in now.deep.bells do
			if (x - bell.x) ^ 2 + (z - bell.z) ^ 2 <= Deep.BellReach ^ 2 then
				return true
			end
		end
		return false
	end

	-- The turtle -----------------------------------------------------------------------------------------------

	local function let(player: Player, one: One)
		local ride = one.ride
		if not ride then
			return
		end
		one.ride = nil
		Trip.stop(ride.root)
		local keeps = false
		for _, name in ANCHORED_BY do
			keeps = keeps or player:GetAttribute(name) ~= nil
		end
		if not keeps and ride.root.Parent then
			ride.root.Anchored = false
			ride.root.AssemblyLinearVelocity = Vector3.zero
		end
		player:SetAttribute("Turtle", nil)
	end

	local function fetch(now: any, player: Player, one: One, root: BasePart, humanoid: Humanoid)
		local state: Sea = now.deep
		local x, z = toMap(root.Position)
		local bell = state.bells[Deep.nearest(state.bells, x, z) or 0]
		local at = if bell and not now.map.air then bell.stand else ground(now, 0, 12, 0)
		local safe = if now.map.air and now.map.refuge then now.map.refuge() else nil
		if safe then
			at = ground(now, safe.x, safe.z, 0)
		end
		local held = StorageService.Held(player)
		if held then -- what they held lies on the ground below them, where somebody can pick it up
			local floor = ground(now, x, z, 0).Y + humanoid.HipHeight + root.Size.Y / 2
			StorageService.Lose(player.UserId, CFrame.new(root.Position.X, math.min(root.Position.Y, floor), root.Position.Z) * root.CFrame.Rotation, held.slot)
		end
		if CurseService.Drop then -- and nobody rides with a colleague or the thing to catch
			CurseService.Drop(player)
		end
		CarryService.PutDown(player)
		Body.unseat(player.Character :: Model)
		root.Anchored = true
		local to = at + Vector3.yAxis * (humanoid.HipHeight + root.Size.Y / 2 + 0.3)
		local way = (to - root.Position) * Vector3.new(1, 0, 1)
		local looks = if way.Magnitude > 0.5 then CFrame.lookAlong(Vector3.zero, way) else CFrame.identity
		one.ride = { root = root, from = looks + root.Position, to = looks + to, since = now.now }
		Trip.start(root, looks + root.Position, looks + to, now.now, Deep.Turtle, RISE)
		player:SetAttribute("Turtle", workspace:GetServerTimeNow() + Deep.Turtle)
		StateService.Tell(player, "DeepTurtle")
	end

	local function carry(now: any, player: Player, one: One)
		local ride = one.ride :: Ride
		local t = math.clamp((now.now - ride.since) / Deep.Turtle, 0, 1)
		local character = player.Character :: Model
		character:PivotTo(Trip.at(ride.from, ride.to, t, RISE)) -- every screen draws the steps in between, see Trip
		if t >= 1 then
			let(player, one)
			one.air = Deep.TurtleAir
		end
	end

	-- People ---------------------------------------------------------------------------------------------------

	local function release(player: Player, one: One)
		let(player, one)
		if one.held then
			Body.free(one.held, "Clam")
			one.held = nil
		end
	end

	local function person(now: any, player: Player, dt: number)
		if player:GetAttribute("LunchBy") then return end
		local state: Sea = now.deep
		local one = state.who[player] or { air = Deep.Air, low = false, blown = {} }
		state.who[player] = one
		local root, humanoid = Body.root(player), Body.humanoid(player)
		if not root or not humanoid or humanoid.Health <= 0 then -- whoever comes back starts with full lungs
			release(player, one)
			one.air, one.low = Deep.Air, false
			set(player, "Stream", nil)
			set(player, "Wade", nil)
			set(player, "Air", nil)
			return
		end
		if one.ride then
			if one.ride.root ~= root or busy(player) then -- something else has them now
				let(player, one)
			else
				carry(now, player, one)
			end
			set(player, "Stream", nil)
			set(player, "Air", math.ceil(one.air))
			return
		end
		local home = CapsuleService.Home(root.Position)
		-- Somebody who is down, or has been taken by something, holds their breath and nothing happens to it.
		local taken = busy(player) or root:FindFirstChild("Carry") ~= nil or root:FindFirstChild("Carried") ~= nil
		local x, z = toMap(root.Position)
		local clock = workspace:GetServerTimeNow()

		local extra = player:GetAttribute("LootAir") -- out of a safe, see LootLife
		if extra then
			player:SetAttribute("LootAir", nil)
			one.air = math.min(Deep.Air, one.air + extra)
		end
		if not taken then
			local full = filling(now, root.Position)
			one.air = Deep.breathe(one.air, dt, full)
			for i, vent in if now.map.air then {} else state.vents do
				local blow = Deep.blow(clock, i)
				if blow and one.blown[i] ~= blow and (x - vent.x) ^ 2 + (z - vent.z) ^ 2 <= Deep.VentReach ^ 2 then
					one.blown[i] = blow
					one.air = math.min(Deep.Air, one.air + Deep.VentAir)
				end
			end
		end

		local held = (player:GetAttribute("Clammed") or 0) > clock
		if held and not one.held then
			one.held = humanoid
			Body.hold(humanoid, "Clam")
		elseif not held and one.held then
			Body.free(one.held, "Clam")
			one.held = nil
			player:SetAttribute("Clammed", nil)
		end
		set(player, "Wade", if home then nil elseif held then 0 else Deep.Walk)

		local dx, dz = 0, 0
		local folder = now.map.folder
		local freeze = folder:GetAttribute("MeetFlood") and folder:GetAttribute("Freeze") and folder:GetAttribute("OpenAt")
			and Problems.wave("Freeze", folder:GetAttribute("Seed"), clock - folder:GetAttribute("OpenAt")).step == "On"
		if not freeze and not taken and not home and not held and not player:GetAttribute("Frozen") and not player:GetAttribute("LunchBy") and now.map.plan.tide then
			dx, dz = current(now, x, z, clock)
		end
		local stream = nil
		if dx ~= 0 or dz ~= 0 then
			stream = if folder:GetAttribute("MeetFlood") then CapsuleService.Threshold:VectorToWorldSpace(Vector3.new(-dx, 0, dz))
				else ground(now, x + dx, z + dz, 0) - ground(now, x, z, 0)
		end
		set(player, "Stream", stream)

		if one.air <= Deep.Low and not one.low then
			one.low = true
			StateService.Tell(player, "DeepLow")
		elseif one.air > Deep.Low then
			one.low = false
		end
		if one.air <= 0 and not taken then
			fetch(now, player, one, root, humanoid)
		end
		set(player, "Air", math.ceil(one.air))
	end

	-- Friends side by side give each other air.
	local function friends(now: any, dt: number)
		local list = {}
		for player, one in (now.deep :: Sea).who do
			local root = Body.root(player)
			if root and not player:GetAttribute("LunchBy") and not one.ride and not busy(player) then
				table.insert(list, { one = one, at = root.Position })
			end
		end
		for i = 1, #list do
			for j = i + 1, #list do
				if (list[i].at - list[j].at).Magnitude <= Deep.FriendReach then
					list[i].one.air, list[j].one.air = Deep.share(list[i].one.air, list[j].one.air, dt)
				end
			end
		end
	end

	-- What lies about ------------------------------------------------------------------------------------------

	local function glide(now: any, dt: number)
		local state: Sea = now.deep
		local items = StorageService.Ledger().items
		local lying = {}
		for _, item in StorageService.Lying() do
			lying[item.id] = item.position
		end

		-- The treasure of the deep floats whenever somebody lets go of it.
		for id, item in items do
			local row = Treasures.Rows[item.kind]
			if not row or row.catch ~= Treasures.Catches.Underwater[1] then
				continue
			end
			if item.place ~= "World" then
				state.away[id] = true
				state.floats[id] = nil
			elseif state.away[id] and lying[id] then
				state.away[id] = nil
				if not CapsuleService.Home(lying[id]) and not CapsuleService.Contains(lying[id]) then
					local x, z = toMap(lying[id])
					state.floats[id] = { since = now.now, x = x, z = z }
				end
			end
		end
		local clock = workspace:GetServerTimeNow()

		-- A current takes along what somebody let go of in it. What has lain there from the start is stuck in the sand.
		for id, item in items do
			if item.place ~= "World" and not STAYS[item.kind] then
				state.held[id] = true
			end
		end
		for id, position in lying do
			if (state.held[id] or (now.map.folder:GetAttribute("MeetFlood") and items[id] and not STAYS[items[id].kind])) and not state.floats[id] and not state.glides[id] and not CapsuleService.Home(position) then
				local x, z = toMap(position)
				local dx, dz = current(now, x, z, clock)
				local nx, nz = x + dx * Deep.Loose * dt, z + dz * Deep.Loose * dt
				if (dx ~= 0 or dz ~= 0) and position.Y < ground(now, x, z, 4).Y and walkable(now, nx, nz) then -- so everybody gets to it at any time
					StorageService.Float(id, ground(now, nx, nz, 0))
				end
			end
		end
		for id, one in state.floats do
			if not lying[id] then
				state.floats[id] = nil
				continue
			end
			local since = now.now - one.since
			local dx, dz = current(now, one.x, one.z, clock)
			if dx == 0 and dz == 0 and not now.map.folder:GetAttribute("MeetFlood") then -- outside the bands the water still goes their way
				dx, dz = -one.x * Deep.way(clock), -one.z * Deep.way(clock)
			end
			local long = math.max(0.001, math.sqrt(dx * dx + dz * dz))
			local x, z = one.x + dx / long * Deep.FloatDrift * dt, one.z + dz / long * Deep.FloatDrift * dt
			if walkable(now, x, z) then -- so it always comes down where somebody can fetch it
				one.x, one.z = x, z
			end
			if since >= Deep.FloatTime then
				state.floats[id] = nil
				local x2, z2 = beside(now, one.x, one.z)
				StorageService.Return(id, ground(now, x2 or one.x, z2 or one.z, 0))
			else
				StorageService.Float(id, ground(now, one.x, one.z, Deep.float(since)))
			end
		end

		-- The whale's song takes whatever lies under its shadow a good way towards the capsule. See FindService.
		local song = now.map.folder:GetAttribute("Song")
		if song and song ~= state.song then
			state.song = song
			local sx, sz = now.map.folder:GetAttribute("SongX") or 0, now.map.folder:GetAttribute("SongZ") or 0
			for player, one in state.who do
				if Body.root(player) then
					one.air = Deep.Air
					StateService.Tell(player, "DeepSong")
				end
			end
			for id, position in lying do
				local x, z = toMap(position)
				local nx, nz = Deep.drifts(x, z, sx, sz)
				if nx and nz and not state.floats[id] then
					local bx, bz = beside(now, nx, nz)
					if bx and bz then
						state.glides[id] = { from = position, to = ground(now, bx, bz, 0), since = now.now }
					end
				end
			end
		end
		for id, one in state.glides do
			if not lying[id] then
				state.glides[id] = nil -- somebody took it on its way
				continue
			end
			local t = (now.now - one.since) / GLIDE
			if t >= 1 then
				state.glides[id] = nil
				StorageService.Return(id, one.to)
			else
				StorageService.Float(id, one.from:Lerp(one.to, t) + Vector3.yAxis * 4 * math.sin(math.pi * t))
			end
		end
	end

	return { Air = {
		load = function(now: any)
			local plan, layout = now.map.plan, now.map.layout
			local state: Sea = { who = {}, foot = layout.walk(plan, layout.Body.Player), bells = {}, vents = {}, away = {}, floats = {}, glides = {}, held = {} }
			now.deep = state
			for _, gadget in now.map.gadgets or {} do
				if gadget.at.kind == "Bell" then
					local thing = plan.things[gadget.at.thing]
					local x, z = if thing then thing.x else gadget.at.x, if thing then thing.z else gadget.at.z
					table.insert(state.bells, { x = x, z = z, stand = gadget.stand.Position })
				end
			end
			for _, piece in plan.pieces do
				if piece.kind == "BubbleVent" then
					table.insert(state.vents, { x = piece.x, z = piece.z })
				end
			end
			-- Every screen draws the columns and the drifting bubbles from these.
			now.map.folder:SetAttribute("Vents", #state.vents)
			for i, vent in state.vents do
				now.map.folder:SetAttribute(`Vent{i}`, ground(now, vent.x, vent.z, 1))
			end
			for i, lane in plan.tide or {} do
				now.map.folder:SetAttribute(`Lane{i}From`, ground(now, lane.x, lane.z, 3))
				now.map.folder:SetAttribute(`Lane{i}To`, ground(now, lane.tx, lane.tz, 3))
			end
		end,
		step = function(now: any, clock: number)
			local state: Sea = now.deep
			local dt = math.clamp(clock - (state.last or clock), 0, 0.5)
			state.last = clock
			for _, player in Players:GetPlayers() do
				person(now, player, dt)
			end
			for player, one in state.who do
				if player.Parent == nil then
					release(player, one)
					state.who[player] = nil
				end
			end
			friends(now, dt)
			for player, one in state.who do
				if Body.root(player) then
					set(player, "Air", math.ceil(one.air))
				end
			end
			glide(now, dt)
			Currents.creatures(function(x: number, z: number): (number, number)
				return current(now, x, z, workspace:GetServerTimeNow())
			end, dt)
		end,
		unload = function(now: any)
			local state: Sea? = now.deep
			if state then
				for player, one in state.who do
					release(player, one)
				end
				for id in state.floats do
					local one = state.floats[id]
					StorageService.Return(id, ground(now, one.x, one.z, 0))
				end
				for id, one in state.glides do
					StorageService.Return(id, one.to)
				end
			end
			for _, player in Players:GetPlayers() do
				for _, name in ATTRIBUTES do
					player:SetAttribute(name, nil)
				end
				local humanoid = Body.humanoid(player)
				if humanoid then
					Body.jump(humanoid, 7.2) -- the water no longer carries them
				end
			end
		end,
	} }
end
