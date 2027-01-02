--!strict
-- What the cruise ship does: the swell that moves whatever is loose, the doors that fall shut, the wheel, the horn, the chandelier, the
-- leak with its two pumps, the silver domes, the towel swans, the safe on wheels, the little lift, broken portholes, and its two finds.
-- The rules are in shared/Cruise, the places come from Backrooms/Ship, and Maps/ShipHall built them. The server decides all of it. People
-- are pushed and swung by their own client, and here it is checked that they may ride. CruiseController draws it. PlaceService runs this.
local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Body = require(script.Parent.Body)
local CapsuleService = require(script.Parent.Services.CapsuleService)
local CarryService = require(script.Parent.Services.CarryService)
local CreatureService = require(script.Parent.Services.CreatureService)
local Cruise = require(ReplicatedStorage.Run.Cruise)
local Finds = require(ReplicatedStorage.Run.Finds)
local Grid = require(script.Parent.Creatures.Grid)
local LootArt = require(ReplicatedStorage.Run.LootArt)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local SmashService = require(script.Parent.Services.SmashService)
local StateService = require(script.Parent.Services.StateService)
local StorageService = require(script.Parent.Services.StorageService)
local Tally = require(script.Parent.Tally)

local BEAT = 1 / 15 -- what slides moves this often, which is smoother than the steps of a contract
local OFTEN = 0.15 -- seconds between two wishes of one player
local PATIENCE = 0.6 -- and between two presses of any button
local LOW = 2 -- studs over the floor of its deck that something may lie and still slide
local HUSH = 10 -- how far soft steps are heard after warm milk
local WET = 0.3 -- studs of water that count
local AWAY = Vector3.new(0, -500, 0) -- where StorageService keeps what is nowhere
local ATTRIBUTES = { "Wade", "Hushed", "Ride", "Lamp", "Buffet", "Milk", "Tray", "Folded" }
-- No hands free, or somewhere else altogether.
local BUSY = { "Swallowed", "Frozen", "Flight", "Whirled", "Detention", "Pawed", "Bubble", "Hidden", "Pillowed", "Turtle", "Sheltered" }

type State = {
	net: Cruise.Net, ship: any, home: Folder, floor: any, opened: number?, links: { RBXScriptConnection }, sent: { [Player]: number }, pressed: { [Player]: number },
	quiet: number, wait: number, round: number, phase: string?, turned: { [number]: number }, shut: { [number]: boolean },
	horn: number, honked: number, hooted: number, honks: boolean,
	seats: { [number]: Player }, off: { [Player]: number }, hopped: { [Player]: number },
	pumped: number?, done: { [number]: boolean }, told: number,
	at: number, rolls: { from: number, to: number, began: number, side: number }?, rect: Cruise.Rect?, gold: number?, sought: boolean, open: boolean,
	tray: number?, holder: Player?, met: { [string]: boolean }, band: boolean, sways: { till: number, deck: number }?, guest: boolean,
	broken: { [number]: boolean }, slips: { [number]: number }, seed: number, prompts: { [string]: { ProximityPrompt } },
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

	local function deck(z: number): number
		return (z + 20) // Cruise.Deck
	end

	local function away(dx: number, dz: number): Vector3 -- a step on the map, in the world
		return CapsuleService.Threshold:VectorToWorldSpace(Vector3.new(-dx, 0, dz))
	end

	local function floorAt(now: any, x: number, z: number): number
		return now.map.place(Vector3.new(x, -0.1, z)).Position.Y
	end

	local function prompt(on: Instance, at: Vector3, what: string, action: string, hold: number, reach: number): ProximityPrompt
		local hook = Instance.new("Attachment")
		hook.Parent = on
		hook.WorldPosition = at
		local one = Instance.new("ProximityPrompt")
		one.ObjectText, one.ActionText, one.HoldDuration, one.MaxActivationDistance, one.RequiresLineOfSight = what, action, hold, reach, false
		one.Parent = hook
		return one
	end

	local function able(now: any, state: State, player: Player): boolean
		local humanoid = Body.humanoid(player)
		return now.ship == state and now.opened ~= nil and state.opened ~= nil and humanoid ~= nil and humanoid.Health > 0 and not busy(player) and not player:GetAttribute("Lamp") and (player:GetAttribute("Pinned") or 0) <= clock()
	end

	-- Every button is checked here: the right map, the crew under way, hands free, near enough and not too often.
	local function may(now: any, state: State, player: Player, at: Vector3, reach: number): boolean
		if not able(now, state, player) or not Body.near(player, at, reach + 3) or clock() - (state.pressed[player] or -100) < PATIENCE then
			return false
		end
		state.pressed[player] = clock()
		return true
	end

	local function gift(now: any, rank: number, count: number, at: Vector3): { any }
		local list = {}
		for i, kind in Finds.gifts({ place = "Cruise", rank = rank, gifts = count } :: any, now.random, if RunService:IsStudio() then nil else LootArt.ready) do
			local spot = at + away((i - (count + 1) / 2) * 2.4, 0)
			local item = StorageService.Spawn(kind, math.floor(RunConfig.Loot[kind].value * now.reward + 0.5), CFrame.new(spot), nil, true)
			StorageService.Return(item.id, spot)
			table.insert(list, item)
		end
		return list
	end

	-- In front of something that has a front, on the floor.
	local function before(now: any, one: Cruise.Use, far: number): Vector3
		return (now.map.place(Vector3.new(one.x, -0.1, one.z)) * CFrame.Angles(0, one.turn, 0) * CFrame.new(0, 0, far)).Position
	end

	local function since(state: State): number
		return if state.opened then clock() - state.opened else -1
	end

	local function gone(now: any, thing: number?): boolean -- is that piece of the plan in ruins?
		local home = thing and now.map.homes[thing]
		return home ~= nil and home:GetAttribute("Broken") ~= nil
	end

	-- People ------------------------------------------------------------------------------------------------------

	-- Where somebody is on the map, and how high their feet are over that deck. Nothing for whoever is dead or aboard.
	local function feet(now: any, player: Player): (BasePart?, number, number, number)
		local root, humanoid = Body.root(player), Body.humanoid(player)
		if not root or not humanoid or CapsuleService.Contains(root.Position) then
			return nil, 0, 0, 0
		end
		local x, z = toMap(root.Position)
		return root, x, z, root.Position.Y - humanoid.HipHeight - root.Size.Y / 2 - floorAt(now, x, z)
	end

	local function water(state: State): number
		return if state.net.lower then Cruise.water(since(state), if state.pumped then clock() - state.pumped else nil) else 0
	end

	-- The swell ---------------------------------------------------------------------------------------------------

	local function solid(state: State): (number, number) -> boolean
		return function(x: number, z: number): boolean
			return not Grid.open(state.floor, x, z)
		end
	end

	-- Whatever lies where the safe rolls is put aside along Z. Gives how far.
	local function aside(state: State, x: number, z: number, gap: number): number
		local rolls, safe = state.rolls, state.net.safe
		if rolls and safe then
			local at = safe.x + Cruise.roll(rolls.from, rolls.side, clock() - rolls.began, safe.run)
			if math.abs(x - at) < Cruise.Safe.w / 2 + gap and math.abs(z - safe.z) < Cruise.Safe.d / 2 + gap then
				return (if z >= safe.z then 1 else -1) * 16
			end
		end
		return 0
	end

	local function crack(now: any, state: State, index: number) -- a porthole is open from now on
		if state.broken[index] then
			return
		end
		local one, hole = state.net.portholes[index], state.ship.holes[index]
		state.broken[index] = true
		hole:SetAttribute("Broken", clock())
		CreatureService.Noise("Clatter", hole.Position, 60)
		for _, player in Players:GetPlayers() do
			local root, x, z = feet(now, player)
			if root and deck(z) == deck(one.z) and (x - one.x) ^ 2 + (z - one.z) ^ 2 < 24 ^ 2 then
				StateService.Tell(player, "CruiseSpray")
			end
		end
	end

	local function bang(now: any, state: State, x: number, z: number, reach: number) -- something heavy hit the hull here
		for i, one in state.net.portholes do
			if not state.broken[i] and (x - one.x) ^ 2 + (z - one.z) ^ 2 < reach * reach then
				crack(now, state, i)
			end
		end
	end

	local function loot(now: any, state: State, side: number, dt: number)
		local blocked = solid(state)
		for _, item in StorageService.Lying() do
			local x, z = toMap(item.position)
			if item.position.Y - StorageService.High(item.id) / 2 - floorAt(now, x, z) > LOW or CapsuleService.Contains(item.position) then
				continue -- on a table, or in the capsule
			end
			local new = Cruise.slide(state.net, x, z, side * (if item.heavy then Cruise.Swell.heavy else Cruise.Swell.speed) * dt, blocked)
			if new ~= x then
				StorageService.Float(item.id, item.position + away(new - x, 0) - Vector3.yAxis * StorageService.High(item.id) / 2)
			elseif item.heavy then
				bang(now, state, x, z, 6)
			end
		end
	end

	-- For what the server moves without a name: whoever is down, and the thing to catch once somebody has put it down.
	local function carried(now: any, state: State, side: number, dt: number): (Vector3) -> (CFrame?, boolean?)
		local blocked = solid(state)
		return function(position: Vector3): (CFrame?, boolean?)
			if CapsuleService.Contains(position) then
				return nil, nil
			end
			local x, z = toMap(position)
			if position.Y - floorAt(now, x, z) > 7 then
				return nil, nil
			end
			local push = aside(state, x, z, 2) * dt
			local nx, nz = if push == 0 then Cruise.slide(state.net, x, z, side * Cruise.Swell.speed * dt, blocked) else x, z + push
			if (nx == x and nz == z) or blocked(nx, nz) then
				return nil, nil
			end
			return CFrame.new(position + away(nx - x, nz - z)), true
		end
	end

	local function beasts(state: State, side: number, dt: number)
		local function animal(one: any, x: number, z: number)
			local push = aside(state, x, z, 4) * dt
			if push ~= 0 then
				CreatureService.Drift(one, 0, push)
				return
			end
			local step = side * Cruise.Swell.speed * dt
			if Cruise.free(state.net, x, z) and Cruise.free(state.net, x + step, z) then
				CreatureService.Drift(one, step, 0)
			end
		end
		for _, beast in CreatureService.Hunters() do
			if not beast.walls and not beast.under then
				animal(beast.hunter, beast.x, beast.z)
			end
		end
		local prey = CreatureService.Prey()
		if prey then
			animal(prey, prey.mind.x, prey.mind.z)
		end
	end

	-- Doors on the lower side fall shut, unless somebody or something stands in them.
	local function doors(now: any, state: State, side: number)
		local left = if now.lasts then now.lasts - since(state) else nil
		local there: { Cruise.Point } = {}
		for _, player in Players:GetPlayers() do
			local root = Body.root(player)
			if root then
				local x, z = toMap(root.Position)
				table.insert(there, { x = x, z = z })
			end
		end
		for _, beast in CreatureService.Hunters() do
			table.insert(there, { x = beast.x, z = beast.z })
		end
		local pet = CreatureService.Look()
		if pet then
			table.insert(there, pet)
		end
		local any = false
		for i, door in state.net.doors do
			if state.shut[i] or not Cruise.falls(door, side, left) then
				continue
			end
			local free = true
			for _, one in there do
				free = free and not Cruise.within(door, one.x, one.z, now.row.stun)
			end
			if free then
				state.shut[i], any = true, true
				tools.gate(now, door.shift, true)
			end
		end
		if any then
			state.home:SetAttribute("Slam", clock())
		end
	end

	local function unbar(now: any, state: State)
		for i in state.shut do
			tools.gate(now, state.net.doors[i].shift, false)
			state.shut[i] = nil
		end
	end

	-- The safe ------------------------------------------------------------------------------------------------------

	local function stand(state: State) -- a block for whoever plans a way around it
		local safe = state.net.safe
		if safe then
			if state.rect then
				SmashService.Wall(state.rect, false)
			end
			state.rect = { x = safe.x + state.at, z = safe.z, w = Cruise.Safe.w, d = Cruise.Safe.d }
			SmashService.Wall(state.rect, true)
			CreatureService.Reroute()
		end
	end

	-- It rolls all the way in one go. Screens draw it on its way, here it is at its goal at once, and blocks nobody until it has arrived.
	local function roll(state: State, side: number)
		local safe, model = state.net.safe, state.ship.safe
		if not safe or not model then
			return
		end
		local to = Cruise.roll(state.at, side, Cruise.Swell.lasts, safe.run)
		if to == state.at then
			return
		end
		state.rolls = { from = state.at, to = to, began = clock(), side = side }
		if state.rect then
			SmashService.Wall(state.rect, false)
			state.rect = nil
		end
		model:SetAttribute("From", state.at)
		model:SetAttribute("To", to)
		model:SetAttribute("Rolls", clock())
		model:PivotTo(model:GetPivot() + away(to - state.at, 0))
	end

	local function rolled(state: State)
		local rolls = state.rolls
		if rolls and clock() - rolls.began >= math.abs(rolls.to - rolls.from) / Cruise.Safe.speed then
			state.at, state.rolls = rolls.to, nil
			stand(state)
			CreatureService.Noise("Clatter", state.ship.safe:GetPivot().Position, 60)
		end
	end

	-- What belongs in the safe is not on the map until somebody opens it.
	local function park(state: State)
		state.sought = true
		local items = StorageService.Ledger().items
		for _, one in StorageService.Lying() do
			if items[one.id].kind == "CruiseTreasure" and not state.gold then
				state.gold = one.id
				StorageService.Return(one.id, AWAY)
			end
		end
	end

	local function unlock(now: any, state: State, player: Player)
		local safe = state.net.safe :: any
		if state.open or state.rolls or not may(now, state, player, state.ship.safe:GetPivot().Position, Cruise.Safe.reach) then
			return
		elseif not Cruise.opens(state.at, safe.mark, safe.run) then
			StateService.Tell(player, "CruiseSafeShut")
			return
		end
		state.open = true
		state.ship.safe:SetAttribute("Open", clock())
		local x, z = safe.x + state.at, safe.z + Cruise.Safe.d / 2 + 2.5
		if not Grid.open(state.floor, x, z) then
			z = safe.z - Cruise.Safe.d / 2 - 2.5
		end
		local spot = now.map.place(Vector3.new(x, -0.1, z)).Position
		if state.gold then
			StorageService.Return(state.gold, spot)
			state.gold = nil
		else
			gift(now, 4, 1, spot)
		end
		tools.everybody("CruiseSafeOpen")
	end

	-- The chandelier -----------------------------------------------------------------------------------------------

	local function hop(state: State, player: Player)
		for seat, who in state.seats do
			if who == player then
				state.seats[seat] = nil
			end
		end
		if player:GetAttribute("Lamp") then
			player:SetAttribute("Lamp", nil)
			player:SetAttribute("Ride", nil)
			state.hopped[player] = clock()
		end
	end

	local function course(state: State, round: number): number
		return Cruise.course(state.seed, round, state.turned)
	end

	-- Where a seat is right now, in the world.
	local function seat(now: any, state: State, number: number): Vector3
		local after = since(state)
		local across, along, high = Cruise.seat(Cruise.swing(after, course(state, math.max(1, math.floor(after / Cruise.Swell.every)))), number)
		local hall = state.net.hall
		return now.map.place(Vector3.new(hall.x + across, high, hall.z + along)).Position
	end

	local function falls(state: State): boolean
		return state.ship.lights == nil or state.ship.lights:GetAttribute("Falls") ~= nil
	end

	local function board(now: any, state: State, player: Player): boolean
		local root = Body.root(player)
		if falls(state) or not root or root.Anchored or not able(now, state, player) or player:GetAttribute("Ride") or player:GetAttribute("Tray") or clock() - (state.hopped[player] or -100) < Cruise.Light.again then
			return false
		end
		local best, near = nil :: number?, Cruise.Light.reach + 5 -- a slow line is a little behind
		for number = 1, Cruise.Light.seats do
			if not state.seats[number] then
				local far = (seat(now, state, number) - root.Position).Magnitude
				if far < near then
					best, near = number, far
				end
			end
		end
		if not best then
			return false
		end
		state.seats[best], state.off[player] = player, 0
		player:SetAttribute("Ride", "Chandelier")
		player:SetAttribute("Lamp", best)
		return true
	end

	local function riding(now: any, state: State, dt: number)
		for number, player in state.seats do
			local root = Body.root(player)
			if player.Parent == nil or not root or busy(player) or falls(state) then
				hop(state, player)
				continue
			end
			state.off[player] = if (seat(now, state, number) - root.Position).Magnitude > 13 then (state.off[player] or 0) + dt else 0
			if state.off[player] > Cruise.Light.late then
				hop(state, player) -- they have long gone somewhere else
			end
		end
	end

	-- The leak ------------------------------------------------------------------------------------------------------

	-- In the water one person pushes what two would have to carry.
	local function shove(now: any, state: State, dt: number)
		if water(state) < WET then
			return
		end
		local people = {}
		for _, player in Players:GetPlayers() do
			local root, x, z, low = feet(now, player)
			if root and deck(z) == state.net.lower and low < 2 and not busy(player) then
				local speed = CapsuleService.Threshold:VectorToObjectSpace(root.AssemblyLinearVelocity)
				table.insert(people, { x = x, z = z, dx = -speed.X, dz = speed.Z })
			end
		end
		if #people == 0 then
			return
		end
		for _, item in StorageService.Lying() do
			local x, z = toMap(item.position)
			if not item.heavy or deck(z) ~= state.net.lower then
				continue
			end
			for _, one in people do
				local dx, dz = x - one.x, z - one.z
				local far, pace = math.sqrt(dx * dx + dz * dz), math.sqrt(one.dx ^ 2 + one.dz ^ 2)
				if far < Cruise.Leak.near and far > 0.1 and pace > 3 and (dx * one.dx + dz * one.dz) / far / pace > 0.5 then
					local step = math.min(pace, Cruise.Leak.push) * dt / pace
					local nx, nz = x + one.dx * step, z + one.dz * step
					if Grid.open(state.floor, nx, z) and Cruise.free(state.net, nx, z) then
						x = nx
					end
					if Grid.open(state.floor, x, nz) and Cruise.free(state.net, x, nz) then
						z = nz
					end
					StorageService.Float(item.id, now.map.place(Vector3.new(x, -0.1, z)).Position)
					break
				end
			end
		end
	end

	local function leak(now: any, state: State)
		if not state.net.lower then
			return
		end
		local t, row = since(state), Cruise.Leak
		if state.pumped and clock() - state.pumped >= row.dry then
			state.pumped = nil
			table.clear(state.done)
			state.home:SetAttribute("Pumped", nil)
			for _, one in state.ship.pumps do
				one:SetAttribute("Done", nil)
			end
			state.home:SetAttribute("Back", clock())
			tools.everybody("CruiseAnkle")
		end
		local stage = if t >= row.knee then 2 elseif t >= row.ankle then 1 else 0
		if stage > state.told then
			state.told = stage
			if not state.pumped then
				tools.everybody(if stage == 1 then "CruiseAnkle" else "CruiseKnee")
			end
		end
		for i, one in state.prompts.Pump or {} do
			local ready = stage > 0 and not state.pumped and not state.done[i] and not gone(now, state.net.pumps[i].thing)
			if one.Enabled ~= ready then
				one.Enabled = ready
			end
		end
	end

	local function pumps(now: any, state: State)
		state.prompts.Pump = {}
		for i, part in state.ship.pumps do
			local use = prompt(part, part.Position, "Pump", "Keep pumping", Cruise.Leak.hold, Cruise.Leak.reach)
			use.Enabled = false
			state.prompts.Pump[i] = use
			table.insert(state.links, use.PromptButtonHoldBegan:Connect(function(player)
				if able(now, state, player) and use.Enabled and Body.near(player, part.Position, Cruise.Leak.reach + 3) then
					part:SetAttribute("Pumps", true)
				end
			end))
			table.insert(state.links, use.PromptButtonHoldEnded:Connect(function()
				part:SetAttribute("Pumps", nil)
			end))
			table.insert(state.links, use.Triggered:Connect(function(player)
				if not use.Enabled or state.done[i] or state.pumped or not may(now, state, player, part.Position, Cruise.Leak.reach) then
					return
				end
				state.done[i], use.Enabled = true, false
				part:SetAttribute("Done", true)
				local all = true
				for k in state.ship.pumps do
					all = all and (state.done[k] == true or gone(now, state.net.pumps[k].thing))
				end
				if all then
					state.pumped = clock()
					state.home:SetAttribute("Pumped", state.pumped)
					tools.everybody("CruiseDry")
				else
					tools.everybody("CruisePumpOne")
				end
			end))
		end
	end

	-- What can be used ------------------------------------------------------------------------------------------------

	local function publish(state: State, round: number) -- screens need the side of every swell up to the next one
		for i = math.max(1, round - 1), round do
			set(state.home, `S{i}`, course(state, i))
		end
	end

	local function wheel(now: any, state: State)
		local part = state.ship.wheel
		local turn = prompt(part, part.Position, "The wheel", "Turn it", Cruise.Wheel.hold, Cruise.Wheel.reach)
		table.insert(state.links, turn.Triggered:Connect(function(player)
			if gone(now, state.net.wheel and state.net.wheel.thing) or not may(now, state, player, part.Position, Cruise.Wheel.reach) then
				return
			end
			local round = Cruise.aims(since(state))
			state.turned[round] = -course(state, round)
			set(state.home, `S{round}`, state.turned[round])
			part:SetAttribute("Turned", (part:GetAttribute("Turned") or 0) + state.turned[round])
			tools.everybody("CruiseWheel", player.DisplayName)
		end))
	end

	local function horn(now: any, state: State)
		local part = state.ship.rope
		local pull = prompt(part, part.Position, "The ship's horn", "Pull the rope", Cruise.Horn.hold, Cruise.Horn.reach)
		table.insert(state.links, pull.Triggered:Connect(function(player)
			if gone(now, state.net.rope and state.net.rope.thing) or not may(now, state, player, part.Position, Cruise.Horn.reach) then
				return
			elseif clock() - state.honked < Cruise.Horn.again then
				StateService.Tell(player, "CruiseHoarse")
				return
			end
			state.honked, state.horn, state.hooted = clock(), clock() + Cruise.Horn.lasts, 0
			state.home:SetAttribute("Horn", state.horn)
			tools.everybody("CruiseHorn", player.DisplayName)
		end))
	end

	local function honk(state: State) -- nobody hears anything else, and everything that hunts goes to look
		if state.ship.rope and clock() < state.horn and clock() - state.hooted >= Cruise.Horn.every then
			state.hooted, state.honks = clock(), true
			CreatureService.Noise("Horn", state.ship.rope.Position, Cruise.Horn.loud)
			state.honks = false
		end
	end

	local function back(state: State, tell: boolean) -- the tray stands in the buffet again
		local player, index = state.holder, state.tray
		state.holder = nil
		if player then
			player:SetAttribute("Tray", nil)
			if tell then
				StateService.Tell(player, "CruiseTrayGone")
			end
		end
		if index and state.ship.domes[index] then
			state.ship.domes[index]:SetAttribute("Lifted", nil)
			state.ship.domes[index]:SetAttribute("Dish", "Tray")
			state.prompts.Dome[index].Enabled = true
		end
	end

	local function domes(now: any, state: State)
		state.prompts.Dome = {}
		for i, model in state.ship.domes do
			local one, core = state.net.domes[i], model.PrimaryPart :: BasePart
			local lift = prompt(core, core.Position + Vector3.yAxis, "Silver dome", "Lift it", Cruise.Dome.hold, Cruise.Dome.reach)
			state.prompts.Dome[i] = lift
			if state.tray == i then
				model:SetAttribute("Dish", "Tray")
				lift.ObjectText, lift.ActionText = "Breakfast for 217", "Take the tray"
			end
			table.insert(state.links, lift.Triggered:Connect(function(player)
				if not lift.Enabled or gone(now, one.thing) or not may(now, state, player, core.Position, Cruise.Dome.reach) then
					return
				end
				if state.tray == i then
					if state.holder or StorageService.Held(player) or player:GetAttribute("Carrying") then
						StateService.Tell(player, "CruiseTray")
						return
					end
					state.holder, lift.Enabled = player, false
					player:SetAttribute("Tray", true)
					model:SetAttribute("Lifted", clock())
					StateService.Tell(player, "CruiseDishTray")
					return
				end
				lift.Enabled = false
				local dish = Cruise.dish(now.random:NextNumber())
				model:SetAttribute("Dish", dish)
				model:SetAttribute("Lifted", clock())
				if dish == "Fast" then
					player:SetAttribute("Buffet", clock() + Cruise.Dome.lasts)
				elseif dish == "Quiet" then
					player:SetAttribute("Milk", clock() + Cruise.Dome.lasts)
				elseif dish == "Good" then
					gift(now, 3, 1, before(now, one, 5))
				else
					CreatureService.Noise("Clatter", core.Position, Cruise.Dome.loud, player.UserId)
				end
				StateService.Tell(player, "CruiseDish" .. dish)
			end))
			if one.thing then -- a broken table takes its domes with it
				table.insert(state.links, now.map.homes[one.thing]:GetAttributeChangedSignal("Broken"):Connect(function()
					lift.Enabled = false
					model:SetAttribute("Gone", true)
				end))
			end
		end
	end

	local function waiters(now: any, state: State)
		local lift = state.net.lift or {}
		local function rest()
			return clock() - (state.slips[0] or -100) < Cruise.Waiter.again
		end
		for i, part in state.ship.waiters do
			local other = lift[i % #lift + 1]
			if #lift < 2 then
				return
			end
			local up = deck(lift[i].z) ~= 0
			local send = prompt(part, part.Position, "Dumb waiter", if up then "Send it up" else "Send it down", Cruise.Waiter.hold, Cruise.Waiter.reach)
			table.insert(state.links, send.Triggered:Connect(function(player)
				if rest() or gone(now, lift[i].thing) or gone(now, other.thing) or not may(now, state, player, part.Position, Cruise.Waiter.reach) then
					return
				end
				local id = if StorageService.Held(player) then StorageService.Steal(player) else nil
				if not id then
					StateService.Tell(player, "CruiseWaiterEmpty")
					return
				end
				state.slips[0] = clock()
				state.home:SetAttribute("Waiter", clock())
				StateService.Tell(player, "CruiseWaiter")
				task.delay(Cruise.Waiter.takes, function()
					if now.ship == state then
						local at = before(now, other, 2.5)
						StorageService.Return(id, at)
						CreatureService.Noise("Bell", at, 40)
					end
				end)
			end))
		end
	end

	-- The finds ---------------------------------------------------------------------------------------------------------

	local function met(now: any, state: State, id: string, at: Vector3, reach: number)
		if state.met[id] then
			return
		end
		for _, player in Players:GetPlayers() do
			local root = Body.root(player)
			if root and not CapsuleService.Contains(root.Position) and (root.Position - at).Magnitude <= reach then
				state.met[id] = true
				Tally.secret(Players:GetPlayers(), "Find" .. id)
				tools.everybody("Find" .. id)
				return
			end
		end
	end

	local function band(now: any, state: State)
		local part: BasePart = state.ship.stage
		local play = prompt(part, part.Position, "The empty chair", Finds.Acts.Encore.action, Cruise.Band.holds, Cruise.Band.reach)
		state.band = true
		part:SetAttribute("Band", true)
		part:SetAttribute("Sound", "ShipBand") -- one hears them before one sees that nobody is there
		part:SetAttribute("Far", 130)
		part:SetAttribute("Loud", 0.45)
		CollectionService:AddTag(part, "Humming")
		table.insert(state.links, play.PromptButtonHoldBegan:Connect(function(player)
			if able(now, state, player) and Body.near(player, part.Position, Cruise.Band.reach + 3) then
				part:SetAttribute("Plays", player.UserId)
			end
		end))
		table.insert(state.links, play.PromptButtonHoldEnded:Connect(function(player)
			if part:GetAttribute("Plays") == player.UserId then
				part:SetAttribute("Plays", nil)
				if play.Enabled and not state.sways then
					StateService.Tell(player, "CruiseBandOff")
				end
			end
		end))
		table.insert(state.links, play.Triggered:Connect(function(player)
			if not play.Enabled or gone(now, state.net.stage and state.net.stage.thing) or not may(now, state, player, part.Position, Cruise.Band.reach) then
				return
			end
			play.Enabled = false
			part:SetAttribute("Plays", nil)
			CollectionService:RemoveTag(part, "Humming")
			part:SetAttribute("Encore", clock() + Cruise.Band.sway)
			state.sways = { till = clock() + Cruise.Band.sway, deck = deck((state.net.stage :: Cruise.Use).z) }
			tools.everybody("CruiseEncore")
		end))
	end

	local function guest(now: any, state: State)
		local door: BasePart, one = state.ship.guest, state.net.guest :: Cruise.Use
		local act = Finds.Acts.Breakfast
		local knock = prompt(door, before(now, one, 1.5) + Vector3.yAxis * 4.5, "Cabin 217", act.action, act.hold, Cruise.Guest.reach)
		state.guest = true
		door:SetAttribute("Guest", true) -- light under the door
		table.insert(state.links, knock.Triggered:Connect(function(player)
			if not knock.Enabled or not may(now, state, player, door.Position, Cruise.Guest.reach) then
				return
			elseif state.holder ~= player then
				StateService.Tell(player, "CruiseNoTray")
				return
			end
			knock.Enabled, state.tray = false, nil
			back(state, false)
			door:SetAttribute("Opens", clock())
			local row = Finds.Rows.LateGuest
			gift(now, row.rank :: number, row.gifts :: number, before(now, one, 4))
			tools.everybody("CruiseTip")
		end))
	end

	-- Every step --------------------------------------------------------------------------------------------------------

	local function person(now: any, state: State, player: Player, deep: number)
		local root, x, z, low = feet(now, player)
		local t = clock()
		local wades = root ~= nil and deep > WET and deck(z) == state.net.lower and low < deep and not busy(player)
		set(player, "Wade", if wades then Cruise.Leak.pace else nil)
		local milk = player:GetAttribute("Milk")
		if milk and milk <= t then
			player:SetAttribute("Milk", nil)
			milk = nil
		end
		if (player:GetAttribute("Buffet") or math.huge) <= t then
			player:SetAttribute("Buffet", nil)
		end
		set(player, "Hushed", if milk then HUSH else nil)
		local folded = false
		if root and player:GetAttribute("Gait") == "Sneak" and not busy(player) then
			for _, one in state.net.swans do
				folded = folded or ((x - one.x) ^ 2 + (z - one.z) ^ 2 <= Cruise.Swans.reach ^ 2 and low < 4 and not gone(now, one.thing))
			end
		end
		if folded and not player:GetAttribute("Folded") then
			StateService.Tell(player, "CruiseSwans")
		end
		set(player, "Folded", folded or nil)
	end

	local function slippery(state: State) -- hunters lie down in front of an open porthole
		for i in state.broken do
			local one = state.net.portholes[i]
			if clock() - (state.slips[i] or -100) > Cruise.Spray.again and CreatureService.Trip(one.x, one.z, Cruise.Spray.reach, Cruise.Spray.trip) then
				state.slips[i] = clock()
			end
		end
	end

	local function swell(now: any, state: State)
		local what, _, round = Cruise.now(since(state))
		publish(state, round)
		if what == state.phase and round == state.round then
			return
		end
		local last = state.phase
		state.phase, state.round = what, round
		now.map.folder:SetAttribute("Leaning", if what == "Lean" then true else nil) -- for what likes it, see LootLife
		local side = course(state, round)
		if last == "Lean" and what ~= "Lean" then
			unbar(now, state)
		end
		if what == "Warn" then
			local hall = state.net.hall
			CreatureService.Noise("Bell", now.map.place(Vector3.new(hall.x, 6, hall.z)).Position, Cruise.Swell.quiet)
			for _, player in Players:GetPlayers() do -- twice for everybody, after that the ship speaks for itself
				if round <= 2 then
					StateService.Tell(player, "CruiseSwell")
				end
			end
		elseif what == "Lean" then
			doors(now, state, side)
			roll(state, side)
		end
	end

	local function beat(now: any, state: State, dt: number)
		if state.phase == "Lean" and Cruise.now(since(state)) == "Lean" then
			local side = course(state, state.round)
			loot(now, state, side, dt)
			local way = carried(now, state, side, dt)
			CarryService.Refloat(way)
			tools.refloat(way)
			beasts(state, side, dt)
		end
		rolled(state)
		riding(now, state, dt)
		shove(now, state, dt)
	end

	local function ask(now: any, state: State, player: Player, what: any)
		if not now.opened or clock() - (state.sent[player] or -100) < OFTEN then
			return
		end
		state.sent[player] = clock()
		if what == "Lamp" then
			if not board(now, state, player) then
				StateService.Cruise:FireClient(player, "No", what) -- their screen has begun already, and stops again
			end
		elseif what == "Off" then
			hop(state, player)
		end
	end

	return { Swell = {
		load = function(now: any)
			local map = now.map
			if not map.plan.ship or not map.ship then -- the plain shop that stands in for a map that could not be built
				return
			end
			local net: Cruise.Net, ship = map.plan.ship, map.ship
			local floor = Grid.new(map.layout, map.plan, 2)
			SmashService.Watch(floor, 2)
			local state: State = {
				net = net, ship = ship, home = ship.home, floor = floor, links = {}, sent = {}, pressed = {}, quiet = 0, wait = 0, round = 0, turned = {}, shut = {},
				horn = -100, honked = -100, hooted = -100, honks = false, seats = {}, off = {}, hopped = {}, done = {}, told = 0,
				at = if net.safe then -net.safe.mark * net.safe.run else 0, sought = false, open = false, met = {}, band = false, guest = false,
				broken = {}, slips = {}, seed = now.seed, prompts = {},
			}
			now.ship = state
			local has = map.finds or {}
			if table.find(has, "LateGuest") and net.guest and #net.domes > 0 then
				state.tray = now.random:NextInteger(1, #net.domes)
				guest(now, state)
			end
			if table.find(has, "LastBand") and ship.stage then
				band(now, state)
			end
			domes(now, state)
			pumps(now, state)
			waiters(now, state)
			if ship.wheel then
				wheel(now, state)
			end
			if ship.rope then
				horn(now, state)
			end
			if ship.safe then
				stand(state)
				local open = prompt(ship.safe.PrimaryPart, ship.safe:GetPivot().Position, "The ship's safe", "Turn the dial", Cruise.Safe.hold, Cruise.Safe.reach)
				table.insert(state.links, open.Triggered:Connect(function(player)
					unlock(now, state, player)
					open.Enabled = not state.open
				end))
			end

			-- What the clients need to do the same sums.
			local lines = Instance.new("StringValue")
			lines.Name, lines.Value, lines.Parent = "Net", HttpService:JSONEncode(net), state.home
			state.home:SetAttribute("Base", CapsuleService.Threshold)
			CollectionService:AddTag(state.home, "ShipNet")
			publish(state, 1)

			CreatureService.Drag = function(_: number, z: number): number
				return if deck(z) == net.lower and water(state) > WET then Cruise.Leak.pace else 1
			end
			CreatureService.Louder = function(): number
				return if clock() < state.horn and not state.honks then Cruise.Horn.other else 1
			end
			CreatureService.Overlooked = function(player: Player): boolean
				return player:GetAttribute("Folded") == true
			end
			CreatureService.Unseen = function(_: any, who: any): boolean -- nobody looks up
				local player = Players:GetPlayerByUserId(who.id)
				return player ~= nil and player:GetAttribute("Lamp") ~= nil
			end
			SmashService.Broke = function(x: number, z: number)
				if now.ship == state then
					bang(now, state, x, z, 8)
				end
			end
			SmashService.Landed = function(x: number, z: number, reach: number)
				if now.ship == state then
					CreatureService.Trip(x, z, reach + 4, 4, "Trip")
				end
			end
			table.insert(state.links, Players.PlayerRemoving:Connect(function(player)
				hop(state, player)
				if state.holder == player then
					back(state, false)
				end
				for _, list in { state.sent, state.pressed, state.off, state.hopped } :: { any } do
					list[player] = nil
				end
			end))
			table.insert(state.links, RunService.Heartbeat:Connect(function(dt)
				state.quiet += dt
				state.wait += dt
				if now.ship == state and now.opened and state.opened and state.wait >= BEAT and state.quiet < 0.6 then -- it stands still when the contract does
					local passed = math.min(state.wait, 0.25)
					state.wait = 0
					beat(now, state, passed)
				end
			end))
			table.insert(state.links, StateService.Cruise.OnServerEvent:Connect(function(player, what)
				if player:GetAttribute("LunchBy") then return end
				if now.ship == state then
					ask(now, state, player, what)
				end
			end))
		end,
		step = function(now: any, _: number)
			local state: State? = now.ship
			if not state then
				return
			end
			state.quiet = 0
			if not state.opened then
				state.opened = clock()
				state.home:SetAttribute("Opened", state.opened)
			end
			if not state.sought then
				park(state)
			end
			swell(now, state)
			honk(state)
			leak(now, state)
			slippery(state)
			local deep = water(state)
			for _, player in Players:GetPlayers() do
				person(now, state, player, deep)
			end
			local holder = state.holder
			if holder and (holder.Parent == nil or not Body.root(holder) or busy(holder) or StorageService.Held(holder) or holder:GetAttribute("Carrying")) then
				back(state, true)
			end
			for _, beast in CreatureService.Hunters() do -- whoever is big and in a hurry goes through the glass as well
				if beast.charging and beast.power >= 3 then
					bang(now, state, beast.x, beast.z, (beast.body or 4) + 3)
				end
			end
			if state.band then
				met(now, state, "LastBand", state.ship.stage.Position, Finds.Acts.Encore.near)
			end
			if state.guest then
				met(now, state, "LateGuest", state.ship.guest.Position, Finds.Acts.Breakfast.near)
			end
			local sways = state.sways
			if sways then
				local left = sways.till - clock()
				if left <= 0 then
					state.sways = nil
				else
					for _, beast in CreatureService.Hunters() do
						if deck(beast.z) == sways.deck then
							CreatureService.Lull(beast.x, beast.z, 1, math.min(left, 1))
						end
					end
				end
			end
		end,
		unload = function(now: any)
			local state: State? = now.ship
			now.ship = nil
			if state then
				for _, link in state.links do
					link:Disconnect()
				end
				CreatureService.Drag, CreatureService.Louder, CreatureService.Overlooked, CreatureService.Unseen = nil, nil, nil, nil
				SmashService.Broke, SmashService.Landed = nil, nil
			end
			for _, player in Players:GetPlayers() do
				for _, name in ATTRIBUTES do
					player:SetAttribute(name, nil)
				end
			end
		end,
	} }
end
