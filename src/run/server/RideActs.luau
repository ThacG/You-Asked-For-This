--!strict
-- What the theme park does: six rides that wake for a while when somebody pulls their lever, never more than two at once, queues that
-- hunters respect, bears that measure, stalls with prizes, and a bell for everybody. The rules are in shared/Rides, what stands where
-- comes from Open/Funland and Maps/RidesBuild. Everything is decided here. RideController draws it, most of it from a time and nothing
-- else. PlaceService runs this.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Body = require(script.Parent.Body)
local CapsuleService = require(script.Parent.Services.CapsuleService)
local CreatureService = require(script.Parent.Services.CreatureService)
local Finds = require(ReplicatedStorage.Run.Finds)
local FindService = require(script.Parent.Services.FindService)
local Fit = require(ReplicatedStorage.Run.Fit)
local Ledger = require(script.Parent.Ledger)
local LootArt = require(ReplicatedStorage.Run.LootArt)
local Moon = require(ReplicatedStorage.Run.Moon)
local Rides = require(ReplicatedStorage.Run.Rides)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local SmashService = require(script.Parent.Services.SmashService)
local StateService = require(script.Parent.Services.StateService)
local StorageService = require(script.Parent.Services.StorageService)
local Vehicles = require(ReplicatedStorage.Run.Vehicles)

local BEAT = 1 / 15 -- what rides does so this often, clients make it smooth
local LATE = 0.5 -- no step from the contract for so long: it is over
local LAST = 1e6 -- seconds, for a lever that nobody needs any more
local GRIP = 0.6 -- seconds without a word from the driver until a bumper car rolls out
local RATE = 30 -- messages a second that a driver may send
local AWAY = Vector3.new(0, -450, 0) -- where the main prize waits until somebody wins it. Under -400 nothing counts as lying about
local ATTRIBUTES = { "Ride", "Snack", "Balloon", "Dizzy", "PlushBear", "Splashed" }
local STAYS = { Parcel = true, Mug = true, Cash = true } -- what a task needs stays in the hand, whatever the sign says
local SEATS = { Coaster = "RideCoaster", Wheel = "RideWheel", Bumpers = "RideBumpers", Flume = "RideFlume", Ghost = "RideGhost" } :: { [string]: string }

type Rider = { player: Player, kind: string, index: number, since: number, turned: number, seen: boolean } -- turned: where the wheel was when they got on
type Power = { on: number, till: number, music: number, held: boolean }
type Driver = { steer: number, gas: number, at: number, ack: number, honk: number, sent: number, count: number }
type Throw = { player: Player, balls: number, hits: number, at: number }
type State = {
	wait: number, quiet: number, links: { RBXScriptConnection }, foot: { [number]: number }, paws: { [number]: number },
	power: { [string]: Power }, starts: { [string]: number }, broken: { [string]: boolean }, torn: { [number]: boolean }, pieces: { { thing: number, kind: string, post: number?, stall: number? } },
	riders: { [Seat]: Rider }, home: number, count: number, far: number, half: number?, from: number, cars: { any }, drivers: { [number]: Driver }, hit: { [any]: number }, viewed: number,
	goods: { { id: number, slot: number } }, splashed: boolean, gifted: boolean, line: { [any]: { ride: number, at: number, since: number } }, polite: { [any]: number }, sulked: { [any]: { [number]: boolean } },
	curls: { [any]: { x: number, z: number, since: number } }, steady: { [any]: number }, last: { [Player]: { x: number, z: number } },
	throws: { [number]: Throw }, sold: { [number]: number }, bear: { x: number, z: number, till: number }?, bell: { [Player]: number }, prize: number?, hidden: boolean, won: boolean, thirteen: boolean, company: boolean,
}

return function(tools: any): { [string]: any }
	local toMap = tools.toMap

	local function busy(player: Player): boolean -- no hands free, or no hands
		for _, name in { "Swallowed", "Frozen", "Flight", "Whirled", "Detention", "Pawed", "Bubble", "Hidden" } do
			if player:GetAttribute(name) then
				return true
			end
		end
		return false
	end

	local function set(item: Instance, name: string, value: any)
		if item:GetAttribute(name) ~= value then
			item:SetAttribute(name, value)
		end
	end

	local function count(item: Instance, name: string)
		item:SetAttribute(name, (item:GetAttribute(name) or 0) + 1)
	end

	-- Where somebody is: map space, and how high their feet are.
	local function feet(player: Player): (BasePart?, Humanoid?, number, number, number)
		local root, humanoid = Body.root(player), Body.humanoid(player)
		if not root or not humanoid then
			return nil, nil, 0, 0, 0
		end
		local x, z = toMap(root.Position)
		return root, humanoid, x, z, root.Position.Y - CapsuleService.Threshold.Y - humanoid.HipHeight - root.Size.Y / 2
	end

	local function put(player: Player, at: Vector3) -- at: where their feet go
		local character, root, humanoid = player.Character, Body.root(player), Body.humanoid(player)
		if character and root and humanoid then
			Body.unseat(character)
			character:PivotTo(CFrame.new(at + Vector3.yAxis * (humanoid.HipHeight + root.Size.Y / 2 + 0.3)) * root.CFrame.Rotation)
		end
	end

	local function open(now: any, cells: { [number]: number }, x: number, z: number): boolean
		local layout = now.map.layout
		return math.abs(x) <= layout.Half and cells[math.round(z / layout.Step) * layout.Side + math.round((x + layout.Half) / layout.Step) + 1] ~= nil
	end

	-- The nearest ground where somebody can stand and walk away: no track, no trough, no floor that turns.
	local function near(now: any, x: number, z: number): (number, number)
		return Rides.near(now.map.plan.rides, function(px, pz)
			return open(now, now.rides.foot, px, pz)
		end, x, z)
	end

	local function ground(now: any, x: number, z: number): Vector3
		return now.map.rides.at(x, 0, z).Position
	end

	local function gifts(now: any, rank: number, many: number, at: (number) -> Vector3)
		for i, kind in Finds.gifts({ place = "ThemePark", rank = rank, gifts = many } :: any, now.random, if RunService:IsStudio() then nil else LootArt.ready) do
			local item = StorageService.Spawn(kind, math.floor(RunConfig.Loot[kind].value * now.reward + 0.5), CFrame.new(at(i)), nil, true)
			StorageService.Return(item.id, at(i))
		end
	end

	local function levers(now: any, kind: string, act: (number, any) -> ())
		for i, spot in now.spots do
			if spot.at.ride and now.map.plan.rides.rides[spot.at.ride].kind == kind then
				act(i, spot)
			end
		end
	end

	-- Seats --------------------------------------------------------------------------------------------------------

	local function rides(now: any, player: Player): boolean
		for _, rider in now.rides.riders do
			if rider.player == player then
				return true
			end
		end
		return false
	end

	local function off(now: any, seat: Seat)
		local state: State = now.rides
		local rider = state.riders[seat]
		if not rider then
			return
		end
		state.riders[seat] = nil
		local player = rider.player
		player:SetAttribute("Ride", nil)
		if rider.kind == "Bumpers" then
			now.map.rides.bumpers[rider.index]:SetAttribute("Driver", nil)
			state.drivers[rider.index] = nil
		end
		local character, root, humanoid = player.Character, Body.root(player), Body.humanoid(player)
		if not character or not root or not humanoid then
			return
		end
		if rider.kind == "Cups" and not busy(player) then
			player:SetAttribute("Dizzy", workspace:GetServerTimeNow() + Rides.Cups.dizzy)
			StateService.Tell(player, "RideDizzy")
		end
		local mine = humanoid.SeatPart == seat
		if (mine or not humanoid.SeatPart) and not busy(player) and not CapsuleService.Contains(root.Position) and (root.Position - seat.CFrame.Position).Magnitude < 30 then
			local x, z = toMap(seat.CFrame.Position)
			if rider.kind == "Flume" and z < 110 then -- at its end people go ashore, towards the middle of the park
				x -= now.map.plan.rides.flume.side * 18
			end
			x, z = near(now, x, z)
			put(player, ground(now, x, z))
		elseif mine then
			Body.unseat(character)
		end
	end

	local function empty(now: any, kind: string, only: ((Seat, Rider) -> boolean)?)
		for seat, rider in table.clone(now.rides.riders) do
			if rider.kind == kind and (not only or only(seat, rider)) then
				off(now, seat)
			end
		end
	end

	local function aboard(now: any, kind: string): number
		local sum = 0
		for _, rider in now.rides.riders do
			sum += if rider.kind == kind then 1 else 0
		end
		return sum
	end

	local function sit(now: any, player: Player, kind: string, index: number, seat: Seat)
		local state: State, character, humanoid = now.rides, player.Character, Body.humanoid(player)
		if not character or not humanoid then
			return
		end
		Body.unseat(character)
		local clock = workspace:GetServerTimeNow()
		state.riders[seat] = { player = player, kind = kind, index = index, since = clock, turned = if state.starts.Wheel then Rides.angle(state.from, clock - state.starts.Wheel, 0) else state.from, seen = false }
		if kind == "Bumpers" then
			state.drivers[index] = { steer = 0, gas = 0, at = clock, ack = 0, honk = 0, sent = clock, count = 0 }
			now.map.rides.bumpers[index]:SetAttribute("Driver", player.UserId)
		end
		player:SetAttribute("Ride", kind)
		seat:Sit(humanoid)
		if SEATS[kind] then
			StateService.Tell(player, SEATS[kind])
		end
	end

	-- Somebody wants to get on. list: the seats they can reach right now, in the order they fill up.
	local function hop(now: any, player: Player, kind: string, hook: BasePart, list: { { index: number, seat: Seat } })
		local state: State = now.rides
		local character = player.Character
		if not now.opened or state.quiet > LATE or not character or busy(player) or rides(now, player) or not Body.near(player, hook.CFrame.Position, 15) then
			return
		elseif state.broken[kind] then
			StateService.Tell(player, "RideBroken")
			return
		elseif not state.power[kind] then
			StateService.Tell(player, "RideDark")
			return
		elseif character:GetScale() < 0.7 then
			StateService.Tell(player, "RideSmall")
			return
		elseif kind ~= "Flume" and (player:GetAttribute("Carrying") or Ledger.heavy(StorageService.Ledger(), player.UserId)) then
			StateService.Tell(player, "RideHeavy")
			return
		end
		for _, one in list do
			if not state.riders[one.seat] then
				sit(now, player, kind, one.index, one.seat)
				return
			end
		end
		StateService.Tell(player, "RideFull")
	end

	-- Power ---------------------------------------------------------------------------------------------------------

	local function note(now: any, kind: string, name: string, value: any) -- what clients draw from
		set(now.map.rides.folder, kind .. name, value)
	end

	local function rests(now: any, kind: string) -- it has come to its end
		local state: State = now.rides
		state.starts[kind] = nil
		note(now, kind, "Starts", nil)
		empty(now, kind)
		if kind == "Flume" then
			table.clear(state.goods)
		end
	end

	-- The power goes. Whatever is high up or in the dark still finishes its way, slowly and safely.
	local function dark(now: any, kind: string, clock: number)
		local state: State = now.rides
		if not state.power[kind] then
			return
		end
		state.power[kind] = nil
		note(now, kind, "Power", nil)
		count(now.map.rides.folder, kind .. "Stops")
		local since = clock - (state.starts[kind] or clock)
		if kind == "Coaster" then
			state.count = math.min(state.count, math.max(0, Rides.brake(since)))
			note(now, kind, "Count", state.count)
		elseif kind == "Flume" then
			if since < 0 then
				rests(now, kind)
			end
		elseif kind == "Ghost" then
			state.starts.GhostEnd = if since < 0 then clock else (state.starts.Ghost or clock) + math.ceil(since / Rides.Ghost.round) * Rides.Ghost.round
		elseif kind == "Cups" then
			rests(now, kind)
			table.clear(state.curls)
		elseif kind == "Bumpers" then
			rests(now, kind)
			for _, car in state.cars do
				car.speed, car.sideX, car.sideZ = 0, 0, 0
			end
			for _, model in now.map.rides.bumpers do
				model:SetAttribute("Power", nil)
			end
		end
	end

	local function wake(now: any, kind: string, clock: number, player: Player)
		local state: State = now.rides
		local oldest: string?, many = nil, 0
		for other, one in state.power do
			many += 1
			if not oldest or one.on < state.power[oldest].on then
				oldest = other
			end
		end
		if many >= Rides.Power and oldest then
			dark(now, oldest, clock)
			tools.everybody("RideOut")
		else
			tools.everybody("RideOn", Rides.Names[kind])
		end
		state.power[kind] = { on = clock, till = clock + Rides.Lasts, music = 0, held = false }
		note(now, kind, "Power", clock + Rides.Lasts)
		CreatureService.Noise("Clatter", ground(now, Rides.spot(Rides.find(now.map.plan.rides, kind), 0, 10)), now.row.loud, player.UserId)
		local starts = clock
		if kind == "Coaster" then
			state.count, state.half = 2, state.home
			note(now, kind, "Home", state.home)
			note(now, kind, "Count", 2)
		elseif kind == "Wheel" then
			if state.starts.Wheel then -- it is still on its way down with somebody
				return
			end
			note(now, kind, "From", state.from)
		elseif kind == "Flume" then
			starts += Rides.Flume.wait
			state.splashed = false
		elseif kind == "Ghost" then
			starts += Rides.Ghost.wait
			state.starts.GhostEnd = starts + 2 * Rides.Ghost.round
		elseif kind == "Bumpers" then
			for _, model in now.map.rides.bumpers do
				model:SetAttribute("Power", true)
			end
		end
		state.starts[kind] = starts
		note(now, kind, "Starts", starts)
	end

	local function lever(now: any, index: number, player: Player)
		local state: State, clock = now.rides, workspace:GetServerTimeNow()
		local kind: string = now.map.plan.rides.rides[now.spots[index].at.ride].kind
		local power = state.power[kind]
		if state.broken[kind] then
			StateService.Tell(player, "RideBroken")
			return
		elseif power then
			if kind == "Wheel" and not power.held and aboard(now, "Wheel") > 0 then
				power.held = true
				state.from = Rides.angle(state.from, clock - state.starts.Wheel, 0)
				state.starts.Wheel = clock + Rides.Wheel.hold
				power.till = math.max(power.till, clock + Rides.Wheel.hold)
				note(now, kind, "From", state.from)
				note(now, kind, "Starts", state.starts.Wheel)
				note(now, kind, "Power", power.till)
				count(now.map.rides.folder, "WheelHolds")
				tools.everybody("RideHeld")
			else
				StateService.Tell(player, "RideBusy")
			end
			return
		elseif state.starts[kind] and kind ~= "Wheel" then -- it still finishes its last way
			StateService.Tell(player, "RideBusy")
			return
		end
		levers(now, kind, function(i)
			tools.rest(now, i, now.row.rest)
		end)
		wake(now, kind, clock, player)
	end

	-- Out of order for good: everybody gets down, and the lever stays dead.
	local function breaks(now: any, kind: string)
		local state: State = now.rides
		if state.broken[kind] then
			return
		end
		state.broken[kind] = true
		dark(now, kind, workspace:GetServerTimeNow())
		rests(now, kind)
		note(now, kind, "Broken", true)
		levers(now, kind, function(i)
			tools.rest(now, i, LAST)
		end)
		tools.everybody("RideBroke", Rides.Names[kind])
	end

	-- The rollercoaster ---------------------------------------------------------------------------------------------

	local function coaster(now: any, clock: number)
		local state: State, made, track = now.rides, now.map.rides, now.map.plan.rides.track
		local starts = state.starts.Coaster
		local half = track.long / 2
		local far, speed, on = state.home * half, 0, nil :: number?
		if starts then
			far, speed, on = Rides.coaster(clock - starts, state.home, state.count, half)
		end
		local before = state.far
		state.far = far
		for car, hook in made.cars do
			hook.CFrame = Rides.car(made.base, track, far, car) * CFrame.new(0, 3, 0)
		end
		for i, seat in made.train do
			seat.CFrame = Rides.carSeat(made.base, track, far, i)
		end
		set(made.folder, "CoasterWaits", if starts and speed == 0 then true else nil)
		if not starts then
			return
		elseif not on then
			local alone: Rider?, all = nil, 0
			for _, rider in state.riders do
				if rider.kind == "Coaster" then
					all += 1
					alone = if rider.index > Rides.Coaster.cars * 2 then rider else alone
				end
			end
			state.home = (state.home + state.count) % 2
			note(now, "Coaster", "Home", state.home)
			if alone and all == 1 and not state.company then -- the seat beside them was not empty
				state.company = true
				local x, _, z = Rides.track(track, far)
				x, z = near(now, x, z - 8)
				gifts(now, 5, 1, function()
					return ground(now, x, z)
				end)
				StateService.Tell(alone.player, "ParkCompany")
			end
			dark(now, "Coaster", clock)
			rests(now, "Coaster")
			return
		end
		if speed == 0 then
			return
		end
		local from = ((on :: number) - 1) * half
		local function passes(at: number): boolean -- did its front go past this point since the last time?
			return before - from < at and far - from >= at and far - before < 40
		end
		for _, rider in state.riders do
			if rider.kind ~= "Coaster" then
				continue
			end
			local lead = (2 - (rider.index + 1) // 2) * Rides.Coaster.apart
			if before + lead - from < Rides.Arch[1] and far + lead - from >= Rides.Arch[1] and rider.player:GetAttribute("Gait") ~= "Sneak" then
				local item = StorageService.Held(rider.player)
				if item and not RunConfig.Loot[item.kind].heavy and not STAYS[item.kind] and string.sub(item.kind, 1, 6) ~= "Trophy" and string.sub(item.kind, 1, 4) ~= "Tool" then
					local id = StorageService.Pick(rider.player, item.slot)
					if id then
						local x, _, z = Rides.track(track, far + lead)
						StorageService.Return(id, ground(now, near(now, x, z)))
						StateService.Tell(rider.player, "RideLost")
					end
				end
				count(made.folder, "Bonks")
			end
		end
		if passes(Rides.Drop[on :: number]) and aboard(now, "Coaster") > 0 then
			local x, _, z = Rides.track(track, far)
			local by: Player? = nil
			for _, rider in state.riders do
				by = if rider.kind == "Coaster" then rider.player else by
			end
			count(made.folder, "Flashes")
			if CreatureService.Trip(x, z, Rides.Coaster.flash.reach, Rides.Coaster.flash.stun, "Flash", by) then
				tools.everybody("RideFlash")
			end
		end
		-- Nobody is run over. Whoever stands on the track is pushed aside, and a hunter tumbles.
		for car = 1, Rides.Coaster.cars do
			local x, y, z, dx, dz = Rides.track(track, far + (2 - car) * Rides.Coaster.apart + 4)
			if y > 7 then
				continue
			end
			for _, player in Players:GetPlayers() do
				local root, _, px, pz, low = feet(player)
				if root and low < y + 5 and not busy(player) and not rides(now, player) and math.abs((px - x) * dx + (pz - z) * dz) < 8 and math.abs((px - x) * dz - (pz - z) * dx) < 4 then
					put(player, ground(now, near(now, px, pz)))
				end
			end
			for _, beast in CreatureService.Hunters() do
				if not beast.walls and not beast.under and (beast.body or 3) < Rides.Queue.giant and (beast.x - x) ^ 2 + (beast.z - z) ^ 2 < 36 and clock >= (state.hit[beast.hunter] or 0) then
					state.hit[beast.hunter] = clock + 4
					CreatureService.Trip(beast.x, beast.z, 1.5, 3, "Rover", nil)
				end
			end
		end
	end

	-- The big wheel -----------------------------------------------------------------------------------------------------

	local function angle(state: State, clock: number): number
		return if state.starts.Wheel then Rides.angle(state.from, clock - state.starts.Wheel, 0) else state.from
	end

	local function wheel(now: any, clock: number)
		local state: State, made = now.rides, now.map.rides
		local ride = Rides.find(now.map.plan.rides, "Wheel")
		local turned = angle(state, clock)
		for i, seat in made.cabins do
			seat.CFrame = Rides.cabinSeat(made.base, ride, turned, i)
		end
		if not state.starts.Wheel then
			return
		end
		for seat, rider in table.clone(state.riders) do -- once round, and they get off by themselves
			if rider.kind == "Wheel" and turned - rider.turned > 1.6 * math.pi then
				local around = Rides.cabin(turned, (rider.index + 1) // 2)
				if around < 0.3 or around > 2 * math.pi - 0.1 then
					off(now, seat)
				end
			end
		end
		if clock >= state.viewed + Rides.Wheel.every then
			state.viewed = clock
			local hunters: { Vector3 }? = nil
			for _, rider in state.riders do
				if rider.kind == "Wheel" and 0.5 - 0.5 * math.cos(Rides.cabin(turned, (rider.index + 1) // 2)) > Rides.Wheel.top then
					if not hunters then
						local list = {}
						for _, beast in CreatureService.Hunters() do
							table.insert(list, now.map.place(Vector3.new(beast.x, 3, beast.z)).Position)
						end
						hunters = list
					end
					if not rider.seen then
						rider.seen = true
						StateService.Tell(rider.player, "RideView")
					end
					StateService.Rides:FireClient(rider.player, "View", hunters, if FindService.Target then FindService.Target() else nil)
				end
			end
		end
		if not state.power.Wheel and aboard(now, "Wheel") == 0 then
			state.from = turned % (2 * math.pi)
			note(now, "Wheel", "From", state.from)
			rests(now, "Wheel")
		end
	end

	-- The flume ------------------------------------------------------------------------------------------------------------

	local function flume(now: any, clock: number)
		local state: State, made, row = now.rides, now.map.rides, Rides.Flume
		local way: Rides.Flume = now.map.plan.rides.flume
		local starts = state.starts.Flume
		local since = if starts then clock - starts else -1
		if since >= row.down + row.unload then -- while the log is still at the pool, a moment later it is back at the dock
			empty(now, "Flume")
		end
		local far = Rides.log(math.max(0, since))
		local frame = Rides.logAt(made.base, way, far)
		made.log.CFrame = frame * CFrame.new(0, 2.5, 0)
		for i, seat in made.logs do
			seat.CFrame = Rides.logSeat(made.base, way, far, i)
		end
		if not starts then
			return
		end
		if since >= 0 and since < row.down and #state.goods == 0 and far < 4 then -- whatever lies at the dock comes along
			for _, item in StorageService.Lying() do
				local x, z = toMap(item.position)
				if #state.goods < row.goods and math.abs(x - way.x) < row.dock and math.abs(z - row.from) < row.dock and item.position.Y - CapsuleService.Threshold.Y < 8 then
					table.insert(state.goods, { id = item.id, slot = #state.goods + 1 })
				end
			end
		end
		for i = #state.goods, 1, -1 do
			local one = state.goods[i]
			local item = StorageService.Ledger().items[one.id]
			if not item or item.place ~= "World" then -- somebody has taken it out of the log
				table.remove(state.goods, i)
			elseif since >= row.down then
				table.remove(state.goods, i)
				local x, z = near(now, way.x - way.side * 18, row.pool - 12 + one.slot * 4)
				StorageService.Return(one.id, ground(now, x, z))
			else
				StorageService.Float(one.id, (frame * CFrame.new(if one.slot % 2 == 1 then -1 else 1, 1, if one.slot <= 2 then -2.5 else -4.5)).Position)
			end
		end
		if not state.splashed and since > 0 and far >= 184 then
			state.splashed = true
			made.folder:SetAttribute("SplashAt", clock)
			CreatureService.Noise("Clatter", ground(now, way.x, row.pool), now.row.loud)
			for _, player in Players:GetPlayers() do
				if rides(now, player) and player:GetAttribute("Ride") == "Flume" then
					StateService.Tell(player, "RideSplash")
				end
			end
		end
		local wet = made.folder:GetAttribute("SplashAt")
		local till = if wet and clock < wet + row.splash.lasts then wet + row.splash.lasts else nil
		for _, player in Players:GetPlayers() do
			local root, _, x, z, low = feet(player)
			local here = till ~= nil and root ~= nil and low < 2 and not player:GetAttribute("Ride") and (x - way.x) ^ 2 + (z - row.pool) ^ 2 < (row.splash.wide + 10) ^ 2
			set(player, "Splashed", if here then till else nil)
		end
		if since >= row.down + row.unload + row.back then
			dark(now, "Flume", clock)
			rests(now, "Flume")
		end
	end

	-- Teacups and the ghost train --------------------------------------------------------------------------------------------

	local function cups(now: any, clock: number)
		local state: State = now.rides
		local ride = Rides.find(now.map.plan.rides, "Cups")
		if not state.starts.Cups then
			return
		end
		for _, beast in CreatureService.Hunters() do
			local one = state.curls[beast.hunter]
			if one then
				local since = clock - one.since
				if since >= Rides.Cups.curl then
					state.curls[beast.hunter], state.steady[beast.hunter] = nil, clock + Rides.Cups.rest
				else
					local x, z = Rides.curl(since, one.x, one.z)
					if open(now, state.paws, x, z) then
						CreatureService.Carry(beast.hunter, x, z)
					else
						CreatureService.Stick(beast.hunter, 0.3)
					end
				end
			elseif not beast.walls and not beast.under and (beast.body or 3) < Rides.Queue.giant and clock >= (state.steady[beast.hunter] or 0) and (beast.x - ride.x) ^ 2 + (beast.z - ride.z) ^ 2 < Rides.Cups.wide ^ 2 then
				state.curls[beast.hunter] = { x = beast.x, z = beast.z, since = clock }
				count(now.map.rides.folder, "Curls")
			end
		end
		for _, player in Players:GetPlayers() do -- and nobody walks straight on a floor that turns
			local root, _, x, z, low = feet(player)
			if root and low < 2 and not player:GetAttribute("Ride") and (x - ride.x) ^ 2 + (z - ride.z) ^ 2 < Rides.Cups.wide ^ 2 and (player:GetAttribute("Dizzy") or 0) < clock + 1 then
				player:SetAttribute("Dizzy", clock + Rides.Cups.dizzy)
			end
		end
	end

	local function ghosts(now: any, clock: number)
		local state: State, made = now.rides, now.map.rides
		local ride = Rides.find(now.map.plan.rides, "Ghost")
		local starts = state.starts.Ghost
		local since = if starts then clock - starts else 0
		for car, hook in made.ghostCars do
			hook.CFrame = Rides.ghostAt(made.base, ride, Rides.ghostCar(since, car)) * CFrame.new(0, 2.5, 0)
		end
		for i, seat in made.ghosts do
			seat.CFrame = Rides.ghostSeat(made.base, ride, since, i)
		end
		if not starts then
			return
		end
		if not state.gifted then -- one of them is not made of cardboard
			local u, v = Rides.spook(((made.folder:GetAttribute("Seed") or 0) :: number) % Rides.Ghost.ghosts + 1)
			local x, z = Rides.spot(ride, u, v)
			for seat, rider in state.riders do
				local sx, sz = toMap(seat.CFrame.Position)
				if rider.kind == "Ghost" and (sx - x) ^ 2 + (sz - z) ^ 2 < Rides.Ghost.pops ^ 2 then
					state.gifted = true
					set(made.folder, "GhostReal", clock)
					local gx, gz = near(now, Rides.spot(ride, 8, 26))
					gifts(now, 2, 1, function()
						return ground(now, gx, gz)
					end)
					StateService.Tell(rider.player, "RideGhostGift")
					break
				end
			end
		end
		if clock >= (state.starts.GhostEnd or 0) then
			dark(now, "Ghost", clock)
			rests(now, "Ghost")
			state.starts.GhostEnd = nil
		end
	end

	-- Bumper cars ------------------------------------------------------------------------------------------------------------

	local function pack(now: any, i: number, clock: number)
		local state: State, model = now.rides, now.map.rides.bumpers[i]
		local car, driver = state.cars[i], state.drivers[i]
		model:SetAttribute("Motion", Vehicles.pack({
			t = clock, x = car.x, z = car.z, yaw = car.yaw, speed = car.speed, wheel = car.wheel, ack = if driver then driver.ack else 0, held = if driver then clock - driver.at else 0,
			stop = car.stop, bend = 0, high = now.map.rides.at(0, 0, 0).Position.Y,
		}))
		local stands = now.map.rides.at(car.x, 0, car.z) * CFrame.Angles(0, -car.yaw, 0)
		model:PivotTo(stands * CFrame.new(0, Vehicles.List.Bumper.up, 0))
	end

	local function bumpers(now: any, clock: number, dt: number)
		local state: State, row = now.rides, Rides.Bumpers
		if not state.power.Bumpers then
			return
		end
		local hall = Rides.find(now.map.plan.rides, "Bumpers")
		for i, car in state.cars do
			local driver = state.drivers[i]
			local held = driver ~= nil and clock - driver.at < GRIP
			Moon.drive(car, dt, if held then driver.steer else 0, if held then driver.gas else 0, function()
				return false
			end, Vehicles.List.Bumper)
			Rides.slide(car, dt)
			if Rides.kerb(hall, car) then
				if math.abs(car.speed) > row.hit then
					count(now.map.rides.bumpers[i], "Hits")
				end
				car.speed *= 0.5
			end
		end
		for _, met in Rides.crash(state.cars) do
			if met.hard > row.hit then
				count(now.map.rides.bumpers[met.a], "Hits")
			end
			state.cars[met.a].speed *= 0.5
			state.cars[met.b].speed *= 0.5
		end
		for _, car in state.cars do
			Rides.kerb(hall, car)
		end
		for i, car in state.cars do
			local vx, vz = math.sin(car.yaw) * car.speed + car.sideX, math.cos(car.yaw) * car.speed + car.sideZ
			local fast = math.sqrt(vx * vx + vz * vz)
			if fast > row.hit then
				for _, beast in CreatureService.Hunters() do
					local far = math.sqrt((beast.x - car.x) ^ 2 + (beast.z - car.z) ^ 2)
					if beast.walls or beast.under or far > row.body + (beast.body or 3) * 0.7 or clock < (state.hit[beast.hunter] or 0) then
						continue
					end
					state.hit[beast.hunter] = clock + row.again
					count(now.map.rides.bumpers[i], "Hits")
					if (beast.body or 3) >= Rides.Queue.giant then
						car.speed *= -0.5
					else
						CreatureService.Dunk(beast.hunter, beast.x + vx / fast * row.flies, beast.z + vz / fast * row.flies, row.stun)
					end
				end
				for _, player in Players:GetPlayers() do
					local root, _, x, z, low = feet(player)
					if root and low < 4 and not busy(player) and not rides(now, player) and (x - car.x) ^ 2 + (z - car.z) ^ 2 < (row.body + 1) ^ 2 and clock >= (state.hit[player] or 0) then
						state.hit[player] = clock + row.again
						local u, v = Rides.locally(hall, x + vx / fast * 10, z + vz / fast * 10) -- off the floor, where no car comes
						local px, pz = Rides.spot(hall, math.clamp(u, -20, 20), if v > -6 then 25 else -25)
						px, pz = near(now, px, pz)
						put(player, ground(now, px, pz))
						count(now.map.rides.bumpers[i], "Hits")
					end
				end
			end
			pack(now, i, clock)
		end
	end

	-- What a driver sends: "Off", "Horn", or steering, gas and the number of the message.
	local function steer(now: any, player: Player, value: any, ahead: any, number: any)
		local state: State, clock = now.rides, workspace:GetServerTimeNow()
		for seat, rider in state.riders do
			if rider.player ~= player or rider.kind ~= "Bumpers" then
				continue
			end
			local driver = state.drivers[rider.index]
			if not driver then
				return
			end
			if clock - driver.sent >= 1 then
				driver.sent, driver.count = clock, 0
			end
			driver.count += 1
			if driver.count > RATE then
				return
			end
			if value == "Off" then
				if clock - rider.since > 0.5 then -- the same press that let them climb in
					off(now, seat)
				end
			elseif value == "Horn" then
				if clock - driver.honk >= Vehicles.Horn then
					driver.honk = clock
					count(now.map.rides.bumpers[rider.index], "Horns")
				end
			else
				local way, gas = Vehicles.input(value), Vehicles.input(ahead)
				if way and gas and Vehicles.newer(number, driver.ack) then
					driver.steer, driver.gas, driver.at, driver.ack = way, gas, clock, number
				end
			end
			return
		end
	end

	-- Queues and bears -----------------------------------------------------------------------------------------------------------

	local function tear(now: any, index: number)
		local state: State = now.rides
		if state.torn[index] then
			return
		end
		state.torn[index] = true
		local ribbons = now.map.rides.queues[index]
		ribbons:SetAttribute("Torn", workspace:GetServerTimeNow())
		ribbons:ClearAllChildren()
		for hunter, one in table.clone(state.line) do
			if one.ride == index then
				state.line[hunter] = nil
			end
		end
	end

	-- How far along the zigzag somebody is who steps into the queue here, in seconds.
	local function joins(u: number, v: number): number
		local best, least = 0, math.huge
		for i = 0, 100 do
			local seconds = i * 0.25
			local pu, pv = Rides.waits(seconds)
			if not pu or not pv then
				break
			end
			local far = (pu - u) ^ 2 + (pv - v) ^ 2
			if far < least then
				best, least = seconds, far
			end
		end
		return best
	end

	local function queues(now: any, clock: number, dt: number)
		local state: State, list = now.rides, now.map.plan.rides.rides
		for _, beast in CreatureService.Hunters() do
			if beast.walls or beast.under or state.curls[beast.hunter] then
				continue
			end
			local one = state.line[beast.hunter]
			if one then
				local ride = list[one.ride]
				local u, v = Rides.waits(clock - one.since)
				if not u or not v then
					state.line[beast.hunter], state.polite[beast.hunter] = nil, clock + Rides.Queue.rest
				else
					local x, z = Rides.spot(ride, ride.queue[1] + u, ride.queue[2] + v)
					local dx, dz = x - beast.x, z - beast.z -- never in one jump, whoever steps in beside the way walks over to it
					local far = math.sqrt(dx * dx + dz * dz)
					local most = math.min(1, Rides.Queue.pace * 2.5 * dt / math.max(far, 1e-3))
					CreatureService.Carry(beast.hunter, beast.x + dx * most, beast.z + dz * most)
				end
				continue
			end
			for i, ride in list do
				local queue = ride.queue
				if not queue or state.torn[i] or state.broken[ride.kind] then
					continue
				end
				local u, v = Rides.locally(ride, beast.x, beast.z)
				u, v = u - queue[1], v - queue[2]
				if not Rides.queued(u, v, 0.5) then
					continue
				elseif (beast.body or 3) >= Rides.Queue.giant then -- somebody of that size waits for nothing
					tear(now, i)
					tools.everybody("RideTorn")
				elseif clock >= (state.polite[beast.hunter] or 0) then
					state.line[beast.hunter] = { ride = i, at = clock, since = clock - joins(u, v) }
					count(now.map.rides.queues[i], "Sighs")
				end
				break
			end
		end
		for _, player in Players:GetPlayers() do
			local root, _, x, z, low = feet(player)
			local last = state.last[player]
			state.last[player] = if root then { x = x, z = z } else nil
			if not root or not last or low > Rides.Queue.duck or low < -2 or player:GetAttribute("Ride") or player:GetAttribute("Gait") == "Sneak" or busy(player) then
				continue
			end
			local far = math.sqrt((x - last.x) ^ 2 + (z - last.z) ^ 2)
			if far / dt < Rides.Queue.tear or far > 12 then -- slowly enough to duck, or put there by something
				continue
			end
			for i, ride in list do
				local queue = ride.queue
				if queue and not state.torn[i] then
					local u0, v0 = Rides.locally(ride, last.x, last.z)
					local u1, v1 = Rides.locally(ride, x, z)
					if Rides.crosses(u0 - queue[1], v0 - queue[2], u1 - queue[1], v1 - queue[2]) then
						tear(now, i)
						StateService.Tell(player, "RideTorn")
					end
				end
			end
		end
	end

	local function bears(now: any, clock: number)
		local state: State = now.rides
		local made = now.map.rides.folder
		for _, beast in CreatureService.Hunters() do
			local row = Fit.Rows.Monsters[beast.hunter.name]
			if not row or beast.walls or beast.under or row.high * (beast.hunter.scale or 1) >= Rides.Small then
				continue
			end
			for i, ride in now.map.plan.rides.rides do
				if ride.bear and not (state.sulked[beast.hunter] and state.sulked[beast.hunter][i]) then
					local x, z = Rides.spot(ride, ride.bear[1], ride.bear[2])
					if (beast.x - x) ^ 2 + (beast.z - z) ^ 2 < 81 then
						state.sulked[beast.hunter] = state.sulked[beast.hunter] or {}
						state.sulked[beast.hunter][i] = true
						CreatureService.Stick(beast.hunter, Rides.Sulk)
						made:SetAttribute("SulkAt", ground(now, x, z))
						count(made, "Sulks")
					end
				end
			end
		end
		-- The plush bear that somebody won: once a hunter comes close it falls down, and all of them want it.
		for _, player in Players:GetPlayers() do
			local root, _, x, z, low = feet(player)
			if player:GetAttribute("PlushBear") and root and not state.bear and low < 6 and not player:GetAttribute("Ride") and not busy(player) then
				for _, beast in CreatureService.Hunters() do
					if not beast.walls and not beast.under and beast.charging and (beast.x - x) ^ 2 + (beast.z - z) ^ 2 < Rides.Bear.near ^ 2 then
						player:SetAttribute("PlushBear", nil)
						state.bear = { x = x, z = z, till = clock + Rides.Bear.lasts }
						made:SetAttribute("BearAt", ground(now, x, z))
						made:SetAttribute("BearTill", clock + Rides.Bear.lasts)
						StateService.Tell(player, "RideBearGone")
						break
					end
				end
			end
		end
		local bear = state.bear
		if bear and clock >= bear.till then
			state.bear = nil
			made:SetAttribute("BearTill", nil)
		end
	end

	local function lures(now: any, dt: number)
		local state: State = now.rides
		local bear = state.bear
		if bear then
			for _, beast in CreatureService.Hunters() do
				if not beast.walls and not beast.under and not state.line[beast.hunter] and not state.curls[beast.hunter] and (beast.x - bear.x) ^ 2 + (beast.z - bear.z) ^ 2 < Rides.Bear.lures ^ 2 then
					CreatureService.Call(beast.hunter, bear.x, bear.z, 4, dt)
				end
			end
		end
	end

	-- Stalls, the bell and the main prize ----------------------------------------------------------------------------------------------

	local function wins(now: any, index: number, player: Player)
		local state: State, prize = now.rides, now.map.plan.rides.stalls[index].prize
		local clock = workspace:GetServerTimeNow()
		state.sold[index] = (state.sold[index] or 0) + 1
		if prize == "Snack" then
			player:SetAttribute("Snack", clock + Rides.Snack.lasts)
		elseif prize == "Balloon" then
			player:SetAttribute("Balloon", clock + Rides.Balloon.lasts)
			local humanoid = Body.humanoid(player)
			if humanoid then
				Body.jump(humanoid, Rides.Balloon.high)
			end
		else
			player:SetAttribute("PlushBear", true)
		end
		StateService.Tell(player, "Ride" .. prize)
	end

	local function stall(now: any, index: number, player: Player)
		local state: State, number, clock = now.rides, now.spots[index].at.stall, workspace:GetServerTimeNow()
		if (state.sold[number] or 0) >= Rides.Stall.most then
			StateService.Tell(player, "RideEmpty")
			return
		end
		local one = state.throws[number]
		if one and one.player ~= player and one.player.Parent and clock - one.at < 8 then
			return -- it is somebody else's turn
		elseif not one or one.player ~= player or clock - one.at >= 8 then
			one = { player = player, balls = Rides.Stall.balls, hits = 0, at = clock }
			state.throws[number] = one
		end
		local hit, board = Rides.hits(clock, number), now.map.rides.tins[number]
		one.balls -= 1
		one.hits += if hit then 1 else 0
		one.at = clock
		board:SetAttribute("Hit", hit)
		board:SetAttribute("By", player.UserId)
		board:SetAttribute("Left", one.balls)
		count(board, "Throws")
		tools.rest(now, index, Rides.Stall.soon)
		if one.balls > 0 and one.hits < Rides.Stall.need then
			StateService.Tell(player, "RideTins", tostring(one.hits))
			return
		end
		state.throws[number] = nil
		tools.rest(now, index, if (state.sold[number] or 0) + 1 >= Rides.Stall.most and one.hits >= Rides.Stall.need then LAST else Rides.Stall.rest)
		if one.hits >= Rides.Stall.need then
			wins(now, number, player)
			count(board, "Wins")
		else
			StateService.Tell(player, "RideMissed")
		end
	end

	-- Comes out of the stall: the treasure if this contract has one, otherwise something else that is good.
	local function pays(now: any)
		local state: State = now.rides
		if state.won then
			return
		end
		state.won = true
		local x, z = near(now, Rides.spot(now.map.plan.rides.vault, 4, 14))
		local items = StorageService.Ledger().items
		if state.prize and items[state.prize] and items[state.prize].place == "World" then
			StorageService.Return(state.prize, ground(now, x, z))
		else
			gifts(now, 4, 1, function()
				return ground(now, x, z)
			end)
		end
		set(now.map.rides.folder, "Won", workspace:GetServerTimeNow())
		for i, spot in now.spots do
			if spot.at.kind == "ParkBell" then
				tools.rest(now, i, LAST)
			end
		end
		tools.everybody("RidePrize")
	end

	local function bell(now: any, index: number, player: Player)
		local state: State, clock = now.rides, workspace:GetServerTimeNow()
		local root = Body.root(player)
		if state.won or not root or not Body.near(player, now.spots[index].part.Position, Rides.Bell.reach) then
			return
		end
		count(now.map.rides.folder, "Rings")
		CreatureService.Noise("Clatter", now.spots[index].part.Position, now.row.loud, player.UserId)
		state.bell[player] = clock
		local crew, rang = 0, 0
		for _, mate in Players:GetPlayers() do -- everybody who is out here and on their feet
			local body = Body.root(mate)
			if body and not CapsuleService.Contains(body.Position) and not busy(mate) then
				crew += 1
				rang += if state.bell[mate] and clock - state.bell[mate] <= Rides.Bell.within then 1 else 0
			end
		end
		if crew <= 1 then
			if Rides.rings(clock) then
				pays(now)
			else
				StateService.Tell(player, "RideBellSolo")
			end
		elseif rang >= crew then
			pays(now)
		else
			tools.everybody("RideBell")
		end
	end

	-- What was broken ------------------------------------------------------------------------------------------------------------------------

	local BELONGS = {
		RideStation = "Coaster", CoasterPost = "Coaster", BigWheel = "Wheel", BumperHall = "Bumpers", FlumeBase = "Flume", FlumeRock = "Flume", FlumePool = "Flume", TeacupRide = "Cups",
		GhostFront = "Ghost", GhostHall = "Ghost", PrizeStall = "Stall", GrandStall = "Vault", PrizeBell = "Vault",
	} :: { [string]: string }

	local function wrecks(now: any)
		local state: State, broken = now.rides, SmashService.Broken()
		for i = #state.pieces, 1, -1 do
			local one = state.pieces[i]
			if not broken or not broken[one.thing] then
				continue
			end
			table.remove(state.pieces, i)
			if one.post then
				for _, part in now.map.rides.frames[one.post] or {} do
					part:Destroy()
				end
			end
			if one.house then
				for _, part in now.map.rides.house do
					part:Destroy()
				end
			end
			if one.kind == "Vault" then -- it breaks open, so nobody ever loses what the contract asks for
				pays(now)
			elseif one.kind == "Stall" then
				state.sold[one.stall :: number] = Rides.Stall.most
				now.map.rides.tins[one.stall :: number]:SetAttribute("Broken", true)
			else
				breaks(now, one.kind)
			end
		end
	end

	-- The main prize is out of reach until somebody wins it.
	local function hide(now: any)
		local items = StorageService.Ledger().items
		for _, one in StorageService.Lying() do
			if items[one.id].kind == "ThemeParkTreasure" then
				now.rides.prize = one.id
				StorageService.Return(one.id, AWAY)
				return
			end
		end
	end

	-- A balloon takes them up once.
	local function balloons(clock: number)
		for _, player in Players:GetPlayers() do
			local till = player:GetAttribute("Balloon")
			if till then
				local _, humanoid, _, _, low = feet(player)
				if not humanoid or low > 11 or clock > till then
					player:SetAttribute("Balloon", nil)
					if humanoid then
						Body.jump(humanoid, 7.2)
					end
				end
			end
			local snack = player:GetAttribute("Snack")
			if snack and clock > snack then
				player:SetAttribute("Snack", nil)
			end
		end
	end

	local function beat(now: any, dt: number)
		local state: State, clock = now.rides, workspace:GetServerTimeNow()
		for seat, rider in table.clone(state.riders) do
			local humanoid = Body.humanoid(rider.player)
			if rider.player.Parent == nil or not humanoid or busy(rider.player) or (clock - rider.since > 0.5 and humanoid.SeatPart ~= seat) then
				off(now, seat)
			end
		end
		for kind, one in table.clone(state.power) do
			if clock >= one.till and (kind == "Wheel" or kind == "Cups" or kind == "Bumpers") then -- the others stop where they arrive
				dark(now, kind, clock)
			elseif clock >= one.music + Rides.Often then
				one.music = clock
				CreatureService.Noise("Clatter", ground(now, Rides.find(now.map.plan.rides, kind).x, Rides.find(now.map.plan.rides, kind).z), Rides.Music)
			end
		end
		coaster(now, clock)
		wheel(now, clock)
		flume(now, clock)
		cups(now, clock)
		ghosts(now, clock)
		bumpers(now, clock, dt)
		queues(now, clock, dt)
		lures(now, dt)
	end

	return { Rides = {
		hold = 0.1, action = "Use",
		use = function(now: any, index: number, player: Player)
			local state: State? = now.rides
			if not state or busy(player) or player:GetAttribute("Ride") then
				return
			end
			local kind = now.spots[index].at.kind
			if kind == "ParkLever" then
				lever(now, index, player)
			elseif kind == "ParkStall" then
				stall(now, index, player)
			else
				bell(now, index, player)
			end
		end,
		load = function(now: any)
			local plan, made = now.map.plan, now.map.rides
			if not plan.rides or not made then -- the plain shop that stands in for a map that could not be built
				return
			end
			local park: Rides.Plan = plan.rides
			local state: State = {
				wait = 0, quiet = 0, links = {}, foot = now.map.layout.walk(plan, 2), paws = now.map.layout.walk(plan, 7), power = {}, starts = {}, broken = {}, torn = {}, pieces = {},
				riders = {}, home = 0, count = 0, far = 0, half = nil, from = 0, cars = {}, drivers = {}, hit = {}, viewed = 0, goods = {}, splashed = false, gifted = false, line = {}, polite = {}, sulked = {},
				curls = {}, steady = {}, last = {}, throws = {}, sold = {}, bear = nil, bell = {}, prize = nil, hidden = false, won = false, thirteen = false, company = false,
			}
			now.rides = state
			for i, thing in plan.things do
				local kind = BELONGS[thing.kind]
				if kind then
					local one: any = { thing = i, kind = kind }
					one.house = thing.kind == "FlumeRock" and math.abs(Rides.Flume.from - Rides.House.at - thing.z) < 15 or nil -- the rocks it stands on
					for p, post in if thing.kind == "CoasterPost" then park.posts else {} do
						one.post = if math.abs(post.x - thing.x) + math.abs(post.z - thing.z) < 1 then p else one.post
					end
					for s, stand in if thing.kind == "PrizeStall" then park.stalls else {} do
						one.stall = if (stand.x - thing.x) ^ 2 + (stand.z - thing.z) ^ 2 < 200 and (not one.stall or (stand.x - thing.x) ^ 2 + (stand.z - thing.z) ^ 2 < (park.stalls[one.stall].x - thing.x) ^ 2 + (park.stalls[one.stall].z - thing.z) ^ 2) then s else one.stall
					end
					if kind ~= "Stall" or one.stall then
						table.insert(state.pieces, one)
					end
				end
			end
			for _, spot in now.spots do
				if spot.prompt then
					local kind = spot.at.kind
					spot.prompt.ActionText = if kind == "ParkLever" then "Pull" elseif kind == "ParkStall" then "Throw" else "Ring"
					spot.prompt.ObjectText = if kind == "ParkLever" then Rides.Names[park.rides[spot.at.ride].kind] elseif kind == "ParkStall" then "Three balls" else "Main prize"
					spot.prompt.HoldDuration = if kind == "ParkLever" then 0.3 else 0
				end
			end
			for i = 1, Rides.Bumpers.cars do
				state.cars[i] = Rides.parked(Rides.find(park, "Bumpers"), i)
				pack(now, i, workspace:GetServerTimeNow())
			end
			local function prompt(hook: BasePart, kind: string, text: string, list: () -> { { index: number, seat: Seat } }): ProximityPrompt
				local one = Instance.new("ProximityPrompt")
				one.Name, one.ActionText, one.ObjectText = "Hop", "Get on", text
				one.HoldDuration, one.MaxActivationDistance, one.RequiresLineOfSight, one.Parent = 0.15, 11, false, hook
				table.insert(state.links, one.Triggered:Connect(function(player)
					if now.rides == state then
						hop(now, player, kind, hook, list())
					end
				end))
				return one
			end
			local function pair(seats: { Seat }, car: number): { { index: number, seat: Seat } }
				return { { index = car * 2 - 1, seat = seats[car * 2 - 1] }, { index = car * 2, seat = seats[car * 2] } }
			end
			local thirteenth: ProximityPrompt? = nil
			for car, hook in made.cars do
				thirteenth = prompt(hook, "Coaster", if car > Rides.Coaster.cars then "Car thirteen" else "Rollercoaster", function()
					local starts = state.starts.Coaster
					if (car > Rides.Coaster.cars and not state.thirteen) or not starts then
						return {}
					end
					local _, speed = Rides.coaster(workspace:GetServerTimeNow() - starts, state.home, state.count, park.track.long / 2)
					return if speed == 0 then pair(made.train, car) else {}
				end)
			end
			if thirteenth then -- it does not hang there yet
				thirteenth.Enabled = false
			end
			prompt(made.gondola, "Wheel", "Big wheel", function()
				return pair(made.cabins, (Rides.lowest(angle(state, workspace:GetServerTimeNow()))))
			end)
			prompt(made.log, "Flume", "Log, heavy things too", function()
				local starts, list = state.starts.Flume, {}
				if starts and workspace:GetServerTimeNow() < starts then
					for i, seat in made.logs do
						list[i] = { index = i, seat = seat }
					end
				end
				return list
			end)
			for car, hook in made.ghostCars do
				prompt(hook, "Ghost", "Ghost train", function()
					return pair(made.ghosts, car)
				end)
			end
			for i, seat in made.cups do
				prompt(seat, "Cups", "Teacup", function()
					return { { index = i, seat = seat } }
				end)
			end
			for i, model in made.bumpers do
				local seat = model:FindFirstChild("Seat1") :: Seat
				prompt(model.PrimaryPart :: BasePart, "Bumpers", "Bumper car", function()
					return { { index = i, seat = seat } }
				end)
			end
			CreatureService.Overlooked = function(player: Player): boolean -- nothing looks into the ghost train
				return player:GetAttribute("Ride") == "Ghost"
			end
			FindService.Thirteen = function()
				state.thirteen = true
				if thirteenth then
					thirteenth.Enabled = true
				end
				made.folder:SetAttribute("Thirteen", true)
			end
			table.insert(state.links, RunService.Heartbeat:Connect(function(dt)
				state.quiet += dt
				state.wait += dt
				if now.rides == state and now.opened and state.wait >= BEAT and state.quiet < LATE then
					local passed = math.min(state.wait, 0.25)
					state.wait = 0
					beat(now, passed)
				end
			end))
			table.insert(state.links, StateService.Steer.OnServerEvent:Connect(function(player, value, ahead, number)
				if player:GetAttribute("LunchBy") then return end
				if now.rides == state then
					steer(now, player, value, ahead, number)
				end
			end))
			table.insert(state.links, Players.PlayerRemoving:Connect(function(player)
				for seat, rider in table.clone(state.riders) do
					if rider.player == player then
						state.riders[seat] = nil
						if rider.kind == "Bumpers" then
							made.bumpers[rider.index]:SetAttribute("Driver", nil)
							state.drivers[rider.index] = nil
						end
					end
				end
				state.last[player], state.bell[player], state.hit[player] = nil, nil, nil
			end))
		end,
		step = function(now: any, _: number)
			local state: State? = now.rides
			if not state then
				return
			end
			local clock = workspace:GetServerTimeNow()
			state.quiet = 0
			if not state.hidden then
				state.hidden = true
				hide(now)
			end
			wrecks(now)
			bears(now, clock)
			balloons(clock)
		end,
		unload = function(now: any)
			local state: State? = now.rides
			if not state then
				return
			end
			for _, link in state.links do
				link:Disconnect()
			end
			for seat in table.clone(state.riders) do
				off(now, seat)
			end
			CreatureService.Overlooked, FindService.Thirteen = nil, nil
			for _, player in Players:GetPlayers() do
				if player:GetAttribute("Balloon") then
					local humanoid = Body.humanoid(player)
					if humanoid then
						Body.jump(humanoid, 7.2)
					end
				end
				for _, name in ATTRIBUTES do
					player:SetAttribute(name, nil)
				end
			end
			now.rides = nil
		end,
	} }
end
