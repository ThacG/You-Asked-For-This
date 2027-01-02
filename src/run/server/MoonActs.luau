--!strict
-- What the moon does: low gravity, silence outdoors, the footprints that hunters follow, the rover and the meteor showers. The rules are
-- in shared/Moon, what lies where comes from Open/Lunar. The server alone keeps the prints and decides who is hit and who drives.
-- MoonController only draws. PlaceService runs this.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Body = require(script.Parent.Body)
local CapsuleService = require(script.Parent.Services.CapsuleService)
local CreatureService = require(script.Parent.Services.CreatureService)
local Grid = require(script.Parent.Creatures.Grid)
local Ledger = require(script.Parent.Ledger)
local Moon = require(ReplicatedStorage.Run.Moon)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local ShopDress = require(script.Parent.Maps.ShopDress)
local SmashService = require(script.Parent.Services.SmashService)
local StateService = require(script.Parent.Services.StateService)
local StorageService = require(script.Parent.Services.StorageService)
local Vehicles = require(ReplicatedStorage.Run.Vehicles)

local BEAT = 1 / 30 -- the rover moves this often, which is smoother than the steps of a contract
local JUMP = 7.2 -- how high everybody jumps anywhere else

type Falling = { x: number, z: number, at: number, mark: Instance }
type Sinking = { id: number, from: Vector3, since: number, over: number }
type Rider = { player: Player, since: number }
type State = {
	prints: any, noses: { [any]: any }, marks: Folder, meteors: Folder, craters: { Instance }, falling: { Falling }, shower: number, phase: string?, nextRock: number,
	crystals: number, known: { [number]: boolean }?, sinking: { Sinking }, gravity: number,
	rover: any, floor: any, model: Model, body: BasePart, seats: { Seat }, riders: { [number]: Rider },
	steer: number, gas: number, steerAt: number, time: number, ack: number, ackAt: number, honkAt: number, -- time: seconds the rover has lived. ack: the last message of the driver, and when it came
	sent: { [Player]: { at: number, count: number } }, hit: { [any]: number },
	links: { RBXScriptConnection }, moved: boolean, quiet: number, wait: number, -- seconds since the last step of the contract, and until the next move of the rover
}

return function(tools: any): { [string]: any }
	local toMap = tools.toMap

	local function busy(player: Player): boolean -- no hands free, or no hands
		return (player:GetAttribute("Swallowed") or player:GetAttribute("Frozen") or player:GetAttribute("Flight") or player:GetAttribute("Whirled") or player:GetAttribute("Hidden")) and true or false
	end

	local function ground(now: any, x: number, z: number, up: number): Vector3
		return now.map.place(Vector3.new(x, up - 0.1, z)).Position
	end

	local function sits(state: State, player: Player): number?
		for index, rider in state.riders do
			if rider.player == player then
				return index
			end
		end
		return nil
	end

	-- The rover -------------------------------------------------------------------------------------------------

	local function show(now: any)
		local state: State = now.moon
		local rover = state.rover
		local at = ground(now, rover.x, rover.z, 0)
		local ahead = ground(now, rover.x + math.sin(rover.yaw), rover.z + math.cos(rover.yaw), 0)
		local way = Vector3.new(ahead.X - at.X, 0, ahead.Z - at.Z)
		state.model:PivotTo(CFrame.lookAt(at + Vector3.yAxis * 2.5, at + Vector3.yAxis * 2.5 + way))
		state.model:SetAttribute("Motion", Vehicles.pack({ -- what VehicleController draws it from
			t = workspace:GetServerTimeNow(), x = rover.x, z = rover.z, yaw = rover.yaw, speed = rover.speed, wheel = rover.wheel,
			ack = state.ack, held = state.time - state.ackAt, stop = rover.stop, bend = 0, high = at.Y,
		}))
	end

	-- Somebody is no longer on it. Whoever has been taken elsewhere in the meantime stays there.
	local function off(now: any, index: number)
		local state: State = now.moon
		local rider = state.riders[index]
		if not rider then
			return
		end
		state.riders[index] = nil
		local player, seat = rider.player, state.seats[index]
		player:SetAttribute("Ride", nil)
		if index == 1 then
			state.steer, state.gas = 0, 0 -- it brakes by itself, see drive
		end
		local character, root, humanoid = player.Character, Body.root(player), Body.humanoid(player)
		if not character or not root or not humanoid then
			return
		end
		local mine = humanoid.SeatPart == seat
		if mine then
			Body.unseat(character)
		end
		if (mine or not humanoid.SeatPart) and not busy(player) and not CapsuleService.Contains(root.Position) and (root.Position - seat.Position).Magnitude < 9 then
			local rover = state.rover
			local side = if index == 1 then 1 else -1
			local x, z = Moon.aside(rover, rover.x + math.cos(rover.yaw) * side, rover.z - math.sin(rover.yaw) * side)
			if not Grid.open(state.floor, x, z) then
				x, z = Moon.aside(rover, rover.x - math.cos(rover.yaw) * side, rover.z + math.sin(rover.yaw) * side)
			end
			character:PivotTo(CFrame.new(ground(now, x, z, humanoid.HipHeight + root.Size.Y / 2 + 0.3)) * root.CFrame.Rotation)
		end
	end

	-- One prompt for everything: the driver's seat if it is free, otherwise the other one.
	local function press(now: any, player: Player)
		local state: State = now.moon
		local humanoid, character = Body.humanoid(player), player.Character
		if not now.opened or not humanoid or not character or busy(player) or sits(state, player) or not Body.near(player, state.body.Position, Moon.Rover.reach) then
			return
		end
		local index = if not state.riders[1] and not player:GetAttribute("Carrying") then 1 elseif not state.riders[2] then 2 else nil
		if not index then
			return
		end
		Body.unseat(character)
		state.riders[index] = { player = player, since = now.now }
		player:SetAttribute("Ride", if index == 1 then "RoverDrive" else "RoverSeat")
		state.seats[index]:Sit(humanoid)
		if index == 1 then
			state.steer, state.gas, state.steerAt, state.ack, state.ackAt = 0, 0, now.now, 0, state.time
		end
		StateService.Tell(player, if index == 1 then "RoverOn" else "RoverSeat")
	end

	-- What a client sends: "Off", "Horn", or steering, gas and the number of the message. Only the driver's counts, and only so many a second.
	local function steer(now: any, player: Player, value: any, ahead: any, number: any)
		local state: State = now.moon
		local index = sits(state, player)
		if not index then
			return
		end
		local sent = state.sent[player] or { at = now.now, count = 0 }
		state.sent[player] = sent
		if now.now - sent.at >= 1 then
			sent.at, sent.count = now.now, 0
		end
		sent.count += 1
		if sent.count > Moon.Rover.rate then
			return
		end
		if value == "Off" then
			if now.now - state.riders[index].since > 0.5 then -- the same press that let them climb on
				off(now, index)
			end
		elseif index == 1 and value == "Horn" then
			if state.time - state.honkAt >= Vehicles.Horn then
				state.honkAt = state.time
				state.model:SetAttribute("Horns", (state.model:GetAttribute("Horns") or 0) + 1)
			end
		elseif index == 1 then
			local way, gas = Vehicles.input(value), Vehicles.input(ahead)
			if way and gas and Vehicles.newer(number, state.ack) then
				state.steer, state.gas, state.steerAt, state.ack, state.ackAt = way, gas, now.now, number, state.time
			end
		end
	end

	-- Is that spot in front of the bumper it drives with? What is behind it or came in from the side never holds it back.
	local function ahead(rover: any, x: number, z: number): boolean
		local along = (x - rover.x) * math.sin(rover.yaw) + (z - rover.z) * math.cos(rover.yaw)
		return along * math.sign(rover.speed) > Moon.Rover.long * 0.6
	end

	-- Nobody is rolled over: people are pushed to the side and small monsters tumble.
	local function shove(now: any)
		local state: State = now.moon
		local rover = state.rover
		for _, player in Players:GetPlayers() do
			local root, humanoid, character = Body.root(player), Body.humanoid(player), player.Character
			if root and humanoid and character and not sits(state, player) and not busy(player) and not CapsuleService.Contains(root.Position) then
				local x, z = toMap(root.Position)
				if Moon.under(rover, x, z, 1) then
					local tx, tz = Moon.aside(rover, x, z)
					if Grid.open(state.floor, tx, tz) then
						character:PivotTo(CFrame.new(ground(now, tx, tz, humanoid.HipHeight + root.Size.Y / 2 + 0.3)) * root.CFrame.Rotation)
					elseif ahead(rover, x, z) then
						rover.speed = 0
					end
				end
			end
		end
		for _, beast in CreatureService.Hunters() do
			if not beast.walls and not beast.under and Moon.under(rover, beast.x, beast.z, beast.body) then
				if beast.body >= Moon.Rover.small then
					if ahead(rover, beast.x, beast.z) then
						rover.speed = 0
					end
				elseif now.now >= (state.hit[beast.hunter] or 0) then
					state.hit[beast.hunter] = now.now + Moon.Rover.again
					CreatureService.Trip(beast.x, beast.z, 1.5, Moon.Rover.stun, "Rover", state.riders[1] and state.riders[1].player)
				end
			end
		end
	end

	local function drive(now: any, dt: number)
		local state: State = now.moon
		state.time += dt
		for index, rider in state.riders do
			local humanoid = Body.humanoid(rider.player)
			if not rider.player.Parent or not humanoid or humanoid.Health <= 0 or busy(rider.player) or (now.now - rider.since > 0.5 and humanoid.SeatPart ~= state.seats[index]) or (index == 1 and rider.player:GetAttribute("Carrying")) then
				off(now, index)
			end
		end
		if now.now - state.steerAt > Moon.Rover.grip or not state.riders[1] then
			state.steer, state.gas = 0, 0 -- nothing came for a while
		end
		local rover = state.rover
		local gas = state.gas
		if not state.riders[1] and math.abs(rover.speed) > 1 then
			gas = -math.sign(rover.speed) -- whoever jumps off leaves it braking
		end
		if rover.speed ~= 0 or gas ~= 0 then -- lamps, crates and tanks fly aside, rocks and houses stop it
			local way = math.sign(if rover.speed ~= 0 then rover.speed else gas)
			local dx, dz = math.sin(rover.yaw) * way, math.cos(rover.yaw) * way
			for _, side in { -0.6, 0.6 } do
				local out = side * Moon.Rover.half
				SmashService.Bump(rover.x + dx * Moon.Rover.long + math.cos(rover.yaw) * out, rover.z + dz * Moon.Rover.long - math.sin(rover.yaw) * out, 3, dx, dz)
			end
		end
		local done = Moon.drive(rover, dt, state.steer, gas, function(x: number, z: number): boolean
			return x * x + z * z < Moon.Rover.yard ^ 2 or not Grid.open(state.floor, x, z)
		end)
		if done ~= "Still" then
			Moon.wipe(state.prints, rover.x, rover.z, Moon.Rover.wipe)
			shove(now)
		end
		if done ~= "Still" or state.riders[1] or state.moved then
			show(now)
		end
		state.moved = done ~= "Still" -- once more after it has come to rest
	end

	-- A chassis on four wheels. The model replaces it once it is there.
	local function build(now: any)
		local model = Instance.new("Model")
		model.Name = "Rover"
		model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
		model:SetAttribute("Kind", "Rover")
		model:SetAttribute("Origin", now.map.place(Vector3.zero)) -- from the numbers of Motion to the world
		local function part(name: string, size: Vector3, at: CFrame, color: string): Part
			local new = Instance.new("Part")
			new.Name, new.Size, new.CFrame, new.Color = name, size, at, Color3.fromHex(color)
			new.Anchored, new.CanTouch, new.Parent = true, false, model
			return new
		end
		local centre = CFrame.new(0, 2.5, 0)
		local body = part("Body", Vector3.new(7, 1.4, 12), centre, "E8C04A")
		model.PrimaryPart = body
		if ShopDress.Has("MoonRover") then
			body.Transparency = 1 -- every client puts the model there, see VehicleController
		else
			for _, x in { -4, 4 } do
				for _, z in { -4.5, 4.5 } do
					local wheel = part("Wheel", Vector3.new(1.4, 3.6, 3.6), CFrame.new(x, 1.8, z), "3A3A40")
					wheel.Shape, wheel.CanCollide, wheel.Material = Enum.PartType.Cylinder, false, Enum.Material.Rubber
				end
			end
			part("Mast", Vector3.new(0.3, 4, 0.3), CFrame.new(2.6, 5, 4.6), "C9CCD6").CanCollide = false
			part("Flag", Vector3.new(0.2, 1.4, 2), CFrame.new(2.6, 6.4, 5.6), "4FD6A0").CanCollide = false
		end
		local seats = {}
		for i, offset in Moon.Seats do
			local seat = Instance.new("Seat")
			seat.Name, seat.Size = `Seat{i}`, Vector3.new(2, 0.6, 2)
			-- The model looks along -Z, so its left is -X and its front -Z.
			seat.CFrame = centre * CFrame.new(-offset[1], offset[2] - 2.5, -offset[3])
			seat.Anchored, seat.CanCollide, seat.CanTouch, seat.Color, seat.Parent = true, false, false, Color3.fromHex("2A2A30"), model
			seats[i] = seat
		end
		CollectionService:AddTag(model, "Vehicle")
		model.Parent = now.map.folder
		return model, body, seats
	end

	-- Prints ------------------------------------------------------------------------------------------------------

	local function walk(now: any, player: Player)
		local state: State = now.moon
		local moon = now.map.plan.moon
		local root, humanoid = Body.root(player), Body.humanoid(player)
		if not root or not humanoid then
			player:SetAttribute("Airless", nil)
			return
		end
		local x, z = toMap(root.Position)
		local inside = CapsuleService.Contains(root.Position) or Moon.within(moon.air, x, z)
		player:SetAttribute("Airless", if inside then nil else true)
		local high = root.Position.Y - ground(now, x, z, 0).Y - humanoid.HipHeight - root.Size.Y / 2
		local silent = inside or player:GetAttribute("LootSoft") == true or z < 0 or high > Moon.Lifted or player:GetAttribute("Ride") ~= nil or busy(player) or Moon.within(moon.hard, x, z) or not Grid.open(state.floor, x, z)
		Moon.walk(state.prints, player.UserId, x, z, now.now, player:GetAttribute("Gait") == "Sneak", silent)
	end

	local function mirror(now: any)
		local state: State = now.moon
		local prints = state.prints
		for slot in prints.changed do
			local one = prints.slots[slot]
			state.marks:SetAttribute(tostring(slot), if one then ground(now, one.x, one.z, 0.15) else nil)
		end
		table.clear(prints.changed)
	end

	-- Meteors -----------------------------------------------------------------------------------------------------

	local function mark(now: any, parent: Instance, name: string, x: number, z: number): Instance
		local new = Instance.new("Vector3Value")
		new.Name, new.Value, new.Parent = name, ground(now, x, z, 0.1), parent
		return new
	end

	local function outside(player: Player): BasePart?
		local root = Body.root(player)
		return if root and not CapsuleService.Contains(root.Position) then root else nil
	end

	local function rocks(now: any)
		local state: State = now.moon
		local spots = {}
		for _, player in Players:GetPlayers() do
			local root = outside(player)
			if root then
				local x, z = toMap(root.Position)
				table.insert(spots, { x = x + now.random:NextNumber(-6, 6), z = z + now.random:NextNumber(-6, 6) })
			end
		end
		local rooms = now.map.plan.rooms
		local box = rooms[now.random:NextInteger(1, #rooms)].box
		table.insert(spots, { x = box.x + now.random:NextNumber(-18, 18), z = box.z + now.random:NextNumber(-18, 18) })
		for _, spot in spots do
			table.insert(state.falling, { x = spot.x, z = spot.z, at = now.now + Moon.Fall, mark = mark(now, state.meteors, "Meteor", spot.x, spot.z) })
		end
	end

	local function land(now: any, one: Falling)
		local state: State = now.moon
		one.mark:Destroy()
		local moon = now.map.plan.moon
		if Moon.within(moon.roofs, one.x, one.z) or one.z < 8 then
			return -- it has hit a roof
		end
		for _, player in Players:GetPlayers() do
			local root, humanoid = outside(player), Body.humanoid(player)
			if root and humanoid and not player:GetAttribute("Hidden") then
				local x, z = toMap(root.Position)
				if (x - one.x) ^ 2 + (z - one.z) ^ 2 < Moon.Hit ^ 2 and not Moon.within(moon.roofs, x, z) then
					local cost = Moon.cost(humanoid.Health)
					if cost > 0 then
						tools.hit(player, cost, "MeteorHit")
					end
				end
			end
		end
		if not Grid.open(state.floor, one.x, one.z) then
			return
		end
		table.insert(state.craters, mark(now, state.meteors.Parent :: Instance, "Crater", one.x, one.z))
		if #state.craters > Moon.Craters then
			(table.remove(state.craters, 1) :: Instance):Destroy()
		end
		if state.crystals < Moon.Crystals and now.random:NextNumber() < Moon.Crystal then
			state.crystals += 1
			StorageService.Spawn("MoonCrystal", math.floor(RunConfig.Loot.MoonCrystal.value * now.reward + 0.5), now.map.place(Vector3.new(one.x, 1.1, one.z)))
		end
	end

	local function weather(now: any)
		local state: State = now.moon
		local n, phase = Moon.weather(now.now - now.opened)
		if phase ~= state.phase then
			state.phase = phase
			now.map.folder:SetAttribute("Meteor", phase)
			if phase == "Warn" then
				state.shower = n
				tools.everybody("MeteorWarn")
			elseif phase == "Fall" then
				state.nextRock = now.now
			end
		end
		if phase == "Fall" and now.now >= state.nextRock then
			state.nextRock = now.now + Moon.Drop
			rocks(now)
		end
		for i = #state.falling, 1, -1 do
			if now.now >= state.falling[i].at then
				land(now, table.remove(state.falling, i) :: Falling)
			end
		end
	end

	-- Things float down -------------------------------------------------------------------------------------------

	local function float(now: any)
		local state: State = now.moon
		local lying, here = StorageService.Lying(), {}
		local items = StorageService.Ledger().items
		local carried = {}
		for _, one in lying do
			local shift = now.map.meetDrift and now.map.meetDrift(one.position, now.now)
			if shift then
				carried[one.id] = true
				StorageService.Float(one.id, one.position + shift - Vector3.yAxis * StorageService.High(one.id)/2)
			end
			here[one.id] = true
			if not shift and state.known and not state.known[one.id] then
				local item = items[one.id]
				local from = one.position - Vector3.yAxis * (item and StorageService.High(one.id) / 2 or 0)
				table.insert(state.sinking, { id = one.id, from = from, since = now.now, over = if item and item.kind == "MoonTreasure" then Moon.Floats else Moon.Sinks })
			end
		end
		state.known = here
		for i = #state.sinking, 1, -1 do
			local one = state.sinking[i]
			local share = (now.now - one.since) / one.over
			if not here[one.id] or carried[one.id] then
				table.remove(state.sinking, i) -- somebody has caught it
			else
				StorageService.Float(one.id, one.from + Vector3.yAxis * Moon.Lifts * math.max(0, 1 - share))
				if share >= 1 then
					table.remove(state.sinking, i)
				end
			end
		end
	end

	-- -------------------------------------------------------------------------------------------------------------

	return {
		Prints = {
			load = function(now)
				local map = now.map
				local plan, layout = map.plan, map.layout
				local floor = Grid.new(layout, plan, 1)
				SmashService.Watch(floor, 1)
				local function folder(name: string): Folder
					local new = Instance.new("Folder")
					new.Name, new.Parent = name, map.folder
					return new
				end
				local spot = plan.moon.park
				local model, body, seats = build(now)
				local state: State = {
					prints = Moon.prints(), noses = {}, marks = folder("Prints"), meteors = folder("Meteors"), craters = {}, falling = {}, shower = 0, nextRock = 0,
					crystals = 0, sinking = {}, gravity = workspace.Gravity,
					rover = Moon.rover(spot.x, spot.z, spot.yaw), floor = floor, model = model, body = body, seats = seats, riders = {},
					steer = 0, gas = 0, steerAt = 0, time = 0, ack = 0, ackAt = 0, honkAt = -1, moved = false, sent = {}, hit = {}, links = {}, quiet = 0, wait = 0,
				}
				now.moon = state
				show(now)
				CreatureService.Airless({
					hush = function(x: number, z: number): boolean
						return not Moon.within(plan.moon.air, x, z)
					end,
					track = function(mind: any): any
						local nose = state.noses[mind]
						if not nose then
							nose = Moon.nose()
							state.noses[mind] = nose
						end
						return Moon.follow(state.prints, nose, mind.x, mind.z, now.now)
					end,
					bound = Moon.bound,
				})
				local prompt = Instance.new("ProximityPrompt")
				prompt.Name, prompt.ActionText, prompt.ObjectText, prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = "Ride", "Ride", "Moon rover", 0.2, 10, false
				prompt.Parent = body
				table.insert(state.links, prompt.Triggered:Connect(function(player)
					if now.moon == state then
						press(now, player)
					end
				end))
				table.insert(state.links, RunService.Heartbeat:Connect(function(dt)
					state.quiet += dt
					state.wait += dt
					if now.moon == state and state.wait >= BEAT and state.quiet < 0.5 then -- it stands still when the contract does
						local passed = math.min(state.wait, 0.1)
						state.wait = 0
						drive(now, passed)
					end
				end))
				table.insert(state.links, StateService.Steer.OnServerEvent:Connect(function(player, value, ahead, number)
				if player:GetAttribute("LunchBy") then return end
					if now.moon == state then
						steer(now, player, value, ahead, number)
					end
				end))
			end,
			step = function(now, clock)
				local state: State = now.moon
				workspace.Gravity = Moon.Gravity
				local ledger = StorageService.Ledger()
				for _, player in Players:GetPlayers() do
					local humanoid = Body.humanoid(player)
					if humanoid then
						Body.jump(humanoid, Moon.Jump)
					end
					-- A heavy thing weighs a fifth here, so it slows nobody down.
					player:SetAttribute("Light", if Ledger.heavy(ledger, player.UserId) then true else nil)
					walk(now, player)
				end
				state.quiet = 0
				Moon.fade(state.prints, clock)
				mirror(now)
				weather(now)
				float(now)
			end,
			unload = function(now)
				local state: State = now.moon
				if not state then
					return
				end
				for _, link in state.links do
					link:Disconnect()
				end
				for index in table.clone(state.riders) do
					off(now, index)
				end
				workspace.Gravity = state.gravity
				for _, player in Players:GetPlayers() do
					player:SetAttribute("Light", nil)
					player:SetAttribute("Airless", nil)
					local humanoid = Body.humanoid(player)
					if humanoid then
						Body.jump(humanoid, JUMP)
					end
				end
				state.model:Destroy()
				state.marks:Destroy()
				state.meteors:Destroy()
				for _, crater in state.craters do
					crater:Destroy()
				end
				now.moon = nil
			end,
		},
	}
end
