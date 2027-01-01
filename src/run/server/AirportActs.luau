--!strict
-- What the airport does: belts that carry whatever lies or stands on them, the lever that turns them round, four gates that open in turn,
-- arches that hear how much somebody has in their pockets, and its two finds. The server alone decides what moves, what is open and what
-- rings. AirportController only draws it. The rules are in shared/Belts, the shapes in shared/Airport. PlaceService runs this.
-- Who is moved how, and why, is at the top of shared/Belts.
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Airport = require(ReplicatedStorage.Run.Airport)
local Belts = require(ReplicatedStorage.Run.Belts)
local Body = require(script.Parent.Body)
local CapsuleService = require(script.Parent.Services.CapsuleService)
local CarryService = require(script.Parent.Services.CarryService)
local CreatureService = require(script.Parent.Services.CreatureService)
local FindService = require(script.Parent.Services.FindService)
local Finds = require(ReplicatedStorage.Run.Finds)
local LootArt = require(ReplicatedStorage.Run.LootArt)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local ShopDress = require(script.Parent.Maps.ShopDress)
local SmashService = require(script.Parent.Services.SmashService)
local StateService = require(script.Parent.Services.StateService)
local StorageService = require(script.Parent.Services.StorageService)
local Tally = require(script.Parent.Tally)
local Treasures = require(ReplicatedStorage.Run.Treasures)

local BEAT = 1 / 20 -- seconds between two steps of what is carried
local PATIENCE = 0.6 -- between two presses of anything by the same player
local HUGE = 8 -- a body wider than this, to each side, steps over a belt and never feels it
local STUBBORN, FREE = 0.8, 4 -- pushed against a wall for so long, a big one walks without the belt for that long
local ACROSS = 4 -- studs around a curtain in which something heavy stops the belt
local LAMP, NAVY = Color3.fromHex("3A8C6E"), Color3.fromHex("2F4A6B")
-- No hands free, or somewhere else altogether.
local BUSY = { "Swallowed", "Frozen", "Flight", "Whirled", "Detention", "Pawed", "Bubble", "Pillowed" }

type Gate = { at: Airport.Gate, leaf: BasePart, out: Vector3, shut: boolean, given: boolean }
type Arch = { link: any, home: Folder, rang: number, count: number, down: boolean }
type Case = { ride: Belts.Ride, part: BasePart, prompt: ProximityPrompt, met: boolean }
type Pilot = { part: BasePart, met: boolean, awake: number? }
type State = {
	net: Belts.Net, lever: Belts.Lever, board: Belts.Board, gates: { Gate }, arches: { Arch }, mark: Folder, last: number?,
	rides: { [number]: Belts.Ride }, still: { [number]: Vector3 }, jam: { [number]: number }, target: Belts.Ride?, prey: Belts.Ride?, downs: { Belts.Ride },
	beasts: { [any]: { ride: Belts.Ride, held: number, free: number } }, went: { [any]: { x: number, z: number } }, slope: { [number]: number }?, away: { [number]: boolean }, rolls: { [number]: { x: number, z: number } },
	pressed: { [Player]: number }, connections: { RBXScriptConnection }, case: Case?, pilot: Pilot?, flaps: Instance?, waits: number, lookAt: number,
}

return function(tools: any): { [string]: any }
	local toMap = tools.toMap

	local function part(parent: Instance, name: string, size: Vector3, at: CFrame, color: Color3, solid: boolean?): BasePart
		local one = Instance.new("Part")
		one.Name, one.Size, one.CFrame, one.Color = name, size, at, color
		one.Anchored, one.Material, one.CanCollide, one.CanTouch, one.CanQuery = true, Enum.Material.SmoothPlastic, solid == true, false, solid == true
		one.Parent = parent
		return one
	end

	local function prompt(on: BasePart, at: Vector3, what: string, action: string, hold: number, reach: number): (ProximityPrompt, Attachment)
		local hook = Instance.new("Attachment")
		hook.Parent = on
		hook.WorldPosition = at
		local one = Instance.new("ProximityPrompt")
		one.ObjectText, one.ActionText, one.HoldDuration, one.MaxActivationDistance, one.RequiresLineOfSight = what, action, hold, reach, false
		one.Parent = hook
		return one, hook
	end

	-- Every prompt is checked here: the right map, the crew under way, on their feet, hands free, near enough and not too often.
	local function may(now: any, state: State, player: Player, at: Vector3, reach: number): boolean
		if now.airport ~= state or not now.opened then
			return false
		end
		for _, name in BUSY do
			if player:GetAttribute(name) then
				return false
			end
		end
		local humanoid = Body.humanoid(player)
		if not humanoid or humanoid.Health <= 0 or not Body.near(player, at, reach + 3) or now.now - (state.pressed[player] or -100) < PATIENCE then
			return false
		end
		state.pressed[player] = now.now
		return true
	end

	local function alive(player: Player): BasePart?
		local root, humanoid = Body.root(player), Body.humanoid(player)
		return if root and humanoid and humanoid.Health > 0 then root else nil
	end

	local function ground(now: any, x: number, z: number, up: number?): Vector3
		return now.map.place(Vector3.new(x, (up or 0) - 0.1, z)).Position
	end

	-- What a good thing is worth here, as everywhere.
	local function gift(now: any, rank: number, at: Vector3)
		for _, kind in Finds.gifts({ place = "Airport", rank = rank, gifts = 1 } :: any, now.random, if RunService:IsStudio() then nil else LootArt.ready) do
			StorageService.Spawn(kind, math.floor(RunConfig.Loot[kind].value * now.reward + 0.5), CFrame.new(at + Vector3.yAxis * LootArt.height(kind) / 2))
		end
	end

	-- The belts ------------------------------------------------------------------------------------------------------

	local function moving(now: any, state: State): (number) -> boolean
		return function(belt: number): boolean
			return (state.jam[belt] or 0) <= now.now
		end
	end

	-- People are carried by the speed of the rubber, on their own device. Every screen sets the same speed once more, from these attributes.
	local function speed(now: any, state: State)
		local back, runs = Belts.back(state.lever), moving(now, state)
		for _, one in now.map.belts.rubber do
			one.part.AssemblyLinearVelocity = one.way * (if runs(one.belt) then Belts.Speed * back else 0)
		end
		local stuck = {}
		for belt in state.jam do
			table.insert(stuck, tostring(belt))
		end
		table.sort(stuck)
		state.mark:SetAttribute("Back", back)
		state.mark:SetAttribute("Jam", if #stuck > 0 then table.concat(stuck, ",") else nil)
		state.mark:SetAttribute("Lever", state.lever.mode)
	end

	-- Something heavy came down across a curtain.
	local function across(now: any, state: State, x: number, z: number)
		for _, hole in state.net.holes do
			if (hole.x - x) ^ 2 + (hole.z - z) ^ 2 <= ACROSS ^ 2 and not state.jam[hole.belt] then
				state.jam[hole.belt] = now.now + Belts.Jam
				speed(now, state)
				tools.everybody("BeltJam")
				return
			end
		end
	end

	-- Things that lie there. They are anchored, so the server moves them from spot to spot.
	local function lying(now: any, state: State, dt: number, runs: (number) -> boolean, dice: () -> number)
		local net, back = state.net, Belts.back(state.lever)
		local seen: { [number]: boolean } = {}
		for _, item in StorageService.Lying() do
			local id, position = item.id, item.position
			seen[id] = true
			local ride = state.rides[id]
			if not ride then
				if state.still[id] == position or state.rolls[id] then
					continue -- looked at already
				end
				state.still[id] = position
				local x, z = toMap(position)
				if z < 1 or not Belts.on(net, x, z) then
					continue
				end
				ride = { x = x, z = z }
				state.rides[id] = ride
				if item.heavy then
					across(now, state, x, z)
				end
			end
			if Belts.step(net, ride, dt, back, runs, dice) then
				StorageService.Float(id, ground(now, ride.x, ride.z, Belts.High))
			else -- over the end, and a little to one side, so that not everything lies on one heap
				state.rides[id] = nil
				local x, z = ride.x + now.random:NextNumber(-2.5, 2.5), ride.z
				if Belts.on(net, x, z) then
					x = ride.x
				end
				StorageService.Return(id, ground(now, x, z))
				state.still[id] = StorageService.At(id) :: Vector3
			end
		end
		for _, list in { state.rides, state.still, state.rolls } :: { { [number]: any } } do
			for id in list do
				if not seen[id] then
					list[id] = nil -- somebody took it
				end
			end
		end
	end

	-- The treasure of the airport is checked luggage: put down on the ground floor it rolls to the nearest belt.
	local function luggage(now: any, state: State, dt: number)
		local where: { [number]: Vector3 } = {}
		for _, item in StorageService.Lying() do
			where[item.id] = item.position
		end
		for id, item in StorageService.Ledger().items do
			local row = Treasures.Rows[item.kind]
			if not row or row.catch ~= Treasures.Catches.Airport[1] then
				continue
			elseif item.place ~= "World" then
				state.away[id], state.rolls[id] = true, nil
			elseif state.away[id] and where[id] then
				state.away[id] = nil
				if not CapsuleService.Contains(where[id]) and not state.rides[id] then
					local x, z = toMap(where[id])
					state.rolls[id] = { x = x, z = z }
				end
			end
		end
		for id, roll in state.rolls do
			if not where[id] then
				state.rolls[id] = nil
				continue
			end
			if not state.slope then
				state.slope = Airport.slope(state.net, now.map.layout, now.map.layout.walk(now.map.plan, now.map.layout.Body.Player))
			end
			local x, z = Airport.roll(state.net, now.map.layout, state.slope :: any, roll.x, roll.z, dt)
			if x and z and not Belts.on(state.net, x, z) then
				roll.x, roll.z = x, z
				StorageService.Float(id, ground(now, x, z))
			else
				state.rolls[id] = nil
				if x and z then -- up it goes
					state.rides[id] = { x = x, z = z }
				end
			end
		end
	end

	-- Whatever walks by itself. Its own rule moves it, and the belt's speed comes on top. Nothing is pushed into a wall, so a big one stays
	-- in front of a curtain. Its way may lead along the belt, so after a moment it stops minding it.
	local function walking(now: any, state: State, dt: number, runs: (number) -> boolean, dice: () -> number)
		local net, back = state.net, Belts.back(state.lever)
		local prey = CreatureService.Prey()
		if prey then
			local mind = prey.mind
			local ride = state.prey or { x = 0, z = 0 }
			ride.x, ride.z = mind.x, mind.z
			if mind.z < 1 or not Belts.on(net, mind.x, mind.z) then
				state.prey = nil
			else
				state.prey = ride
				Belts.step(net, ride, dt, back, runs, dice)
				CreatureService.Drift(prey, ride.x - mind.x, ride.z - mind.z)
			end
		end
		local here: { [any]: boolean } = {}
		for _, beast in CreatureService.Hunters() do
			if beast.walls or beast.under or (beast.body or 3) > HUGE or beast.z < 1 or not Belts.on(net, beast.x, beast.z) then
				continue
			end
			local hunter = beast.hunter
			local one = state.beasts[hunter] or { ride = { x = beast.x, z = beast.z }, held = 0, free = 0 }
			state.beasts[hunter], here[hunter] = one, true
			if now.now < one.free then
				continue
			end
			one.ride.x, one.ride.z = beast.x, beast.z
			Belts.step(net, one.ride, dt, back, runs, dice)
			local dx, dz = one.ride.x - beast.x, one.ride.z - beast.z
			CreatureService.Drift(hunter, dx, dz)
			if (dx ~= 0 or dz ~= 0) and hunter.mind.x == beast.x and hunter.mind.z == beast.z then
				one.held += dt
				if one.held >= STUBBORN then
					one.held, one.free = 0, now.now + FREE
				end
			else
				one.held = 0
			end
		end
		for hunter, one in state.beasts do
			if not here[hunter] and now.now >= one.free then
				state.beasts[hunter] = nil
			end
		end
	end

	-- The thing to catch once somebody has put it down, and teammates who are down. Both are anchored.
	local function helpless(now: any, state: State, dt: number, runs: (number) -> boolean, dice: () -> number)
		local net, back = state.net, Belts.back(state.lever)
		local function carried(ride: Belts.Ride?, position: Vector3): (Belts.Ride?, CFrame?)
			local x, z = toMap(position)
			if z < 1 or not Belts.on(net, x, z) then
				return nil, nil
			end
			local new = ride or { x = x, z = z }
			new.x, new.z = x, z
			local on = Belts.step(net, new, dt, back, runs, dice)
			return if on then new else nil, CFrame.new(ground(now, new.x, new.z, if on then Belts.High + 0.5 else 0.5))
		end
		if not CreatureService.Loose() then
			local asked = false -- it is not while somebody carries it
			tools.refloat(function(position: Vector3): CFrame?
				asked = true
				local fresh, to = state.target == nil, nil :: CFrame?
				state.target, to = carried(state.target, position)
				if fresh and state.target then -- two arms full is heavy enough
					across(now, state, state.target.x, state.target.z)
				end
				return to
			end)
			state.target = if asked then state.target else nil
		end
		local downs: { Belts.Ride } = {}
		CarryService.Refloat(function(position: Vector3): CFrame?
			local x, z = toMap(position)
			local mine = nil :: Belts.Ride?
			for _, ride in state.downs do
				if (ride.x - x) ^ 2 + (ride.z - z) ^ 2 < 25 and not table.find(downs, ride) then
					mine = ride
					break
				end
			end
			local ride, to = carried(mine, position)
			if ride then
				table.insert(downs, ride)
			end
			return to
		end)
		state.downs = downs
	end

	local function carry(now: any, state: State, dt: number)
		for belt, over in state.jam do
			if now.now >= over then
				state.jam[belt] = nil
				speed(now, state)
			end
		end
		local runs = moving(now, state)
		local function dice(): number
			return now.random:NextNumber()
		end
		lying(now, state, dt, runs, dice)
		luggage(now, state, dt)
		walking(now, state, dt, runs, dice)
		helpless(now, state, dt, runs, dice)
		local case = state.case
		if case then -- never down the sixth belt, it likes it here
			Belts.step(state.net, case.ride, dt, Belts.back(state.lever), runs, function()
				return 1
			end)
			case.part.CFrame = now.map.place(Vector3.new(case.ride.x, Belts.High + 0.9, case.ride.z)) * CFrame.Angles(0, math.atan2(case.ride.x - state.net.x, case.ride.z - state.net.z), 0)
		end
	end

	local function lever(now: any, state: State)
		local at = Airport.lever(now.map.plan)
		if not at then
			return
		end
		-- It turns round the foot of this part, towards whoever pulls it. The model sits at that foot too.
		local foot = now.map.place(Vector3.new(at.foot.x, at.foot.y - 0.1, at.foot.z)) * CFrame.Angles(0, at.turn, 0)
		local arm = part(state.mark, "BeltLever", Vector3.new(0.5, 2.5, 0.5), foot * CFrame.new(0, 1.25, 0), Color3.fromHex("E2574C"))
		CollectionService:AddTag(arm, "AirportLever")
		local pull, hook = prompt(arm, now.map.place(Vector3.new(at.x, 4.6, at.z)).Position, "The big lever", "Turn the belts round", 0.6, 10)
		pull.Triggered:Connect(function(player)
			if not may(now, state, player, hook.WorldPosition, 10) then
				return
			elseif not Belts.pull(state.lever) then
				StateService.Tell(player, "BeltsWait")
				return
			end
			speed(now, state) -- the lamps blink for two seconds first
			tools.everybody("BeltsTurn")
		end)
	end

	-- The gates ------------------------------------------------------------------------------------------------------

	local function swing(now: any, gate: Gate, shut: boolean)
		if gate.shut == shut then
			return
		end
		gate.shut = shut
		if gate.leaf:IsDescendantOf(now.map.folder) then
			gate.leaf.CanCollide, gate.leaf.CanQuery = shut, shut
			gate.leaf:SetAttribute("Open", not shut)
		end
		SmashService.Wall(gate.at.rect, shut)
		CreatureService.Reroute()
	end

	-- How close anybody is to the inside of a gate, or nothing if the small room is empty. Hunters, whoever is down and the thing to catch
	-- cannot walk up to the door, so the door does not wait for them.
	local function inside(gate: Gate, goal: Vector3?): number?
		local at = gate.at
		local near = nil :: number?
		local function count(x: number, z: number, helpless: boolean)
			if math.abs(x - at.rect.x) < at.rect.w / 2 + 1.8 and math.abs(z - at.rect.z) < at.rect.d / 2 + 1.8 then
				near = 0 -- in the doorway, where no door may close
			elseif Airport.within(at.box, x, z) then
				near = math.min(near or math.huge, if helpless then 0 else math.sqrt((x - at.rect.x) ^ 2 + (z - at.rect.z) ^ 2))
			end
		end
		for _, player in Players:GetPlayers() do
			local root = Body.root(player)
			if root then
				local x, z = toMap(root.Position)
				count(x, z, alive(player) == nil)
				if player:GetAttribute("King") and alive(player) and (root.Position - gate.leaf.Position).Magnitude <= 7 then
					near = 0 -- doors open for a king
				end
			end
		end
		for _, beast in CreatureService.Hunters() do
			if not beast.walls then
				count(beast.x, beast.z, true)
			end
		end
		if goal then
			local x, z = toMap(goal)
			count(x, z, true)
		end
		return near
	end

	local function gates(now: any, state: State, dt: number)
		if Belts.flap(state.board, dt, now.random) then
			state.mark:SetAttribute("Flaps", (state.mark:GetAttribute("Flaps") or 0) + 1)
		end
		local shown = state.gates[state.board.shown]
		state.mark:SetAttribute("Shown", if shown then shown.at.mark else nil)
		local goal = FindService.Target and FindService.Target()
		for i, gate in state.gates do
			local lit = state.board.shown == i
			if gate.leaf:GetAttribute("Lit") ~= lit then
				gate.leaf:SetAttribute("Lit", lit)
			end
			local gone = not gate.leaf:IsDescendantOf(now.map.folder) -- something went through it
			swing(now, gate, not gone and not Belts.open(state.board, i, inside(gate, goal)))
			if not gate.shut and not gate.given then -- what waits behind it, five studs in
				gate.given = true
				gift(now, Belts.rank(now.random), ground(now, gate.at.rect.x + gate.at.inX * 5, gate.at.rect.z + gate.at.inZ * 5))
			end
			for _, player in if state.board.found[i] then {} else Players:GetPlayers() do
				local root = alive(player)
				if root and Airport.within(gate.at.box, toMap(root.Position)) then
					state.board.found[i] = true
					StateService.Tell(player, "GateFound")
				end
			end
		end
	end

	local function doors(now: any, state: State)
		local modelled = ShopDress.Has("GateLeaf")
		for _, at in Airport.gates(now.map.plan) do
			local rect = at.rect
			local alongX = rect.w > rect.d
			local home = now.map.place(Vector3.new(rect.x, 4.4, rect.z))
			local out = now.map.place(Vector3.new(rect.x - at.inX, 4.4, rect.z - at.inZ)).Position - home.Position
			local leaf = part(state.mark, "GateLeaf", if alongX then Vector3.new(rect.w, 9, 0.6) else Vector3.new(0.6, 9, rect.d), home, NAVY, true)
			leaf.Transparency = if modelled then 1 else 0
			leaf:SetAttribute("Mark", at.mark)
			leaf:SetAttribute("Out", out)
			local foot = CFrame.lookAlong(home.Position - Vector3.yAxis * 4.5, -out) * CFrame.new(0, 0, Airport.Gate.out) -- its front looks out of the room, and the portal stands in front of the wall
			if ShopDress.Has("GateDoor") then
				ShopDress.Put(state.mark, "GateDoor", foot, nil, true)
				for _, box in { { 5.2, 1.7, 0.95, 3.4, 3.4, 1.1 }, { -5.2, 1.5, 1.15, 2.8, 3, 0.3 } } do -- the clerk's desk and the rail, beside the way through
					part(state.mark, "GateDesk", Vector3.new(box[4], box[5], box[6]), foot * CFrame.new(box[1], box[2], box[3]), NAVY, true).Transparency = 1
				end
			end
			local lit = ShopDress.Has("GateLamp")
			for _, lamp in if lit then ShopDress.Parts(state.mark, "GateLamp", foot * CFrame.new(Airport.Gate.lamp)) else {} do
				if string.find(lamp:GetAttribute("Surface") or "", "^Glow_") then
					lamp:SetAttribute("Gate", at.index)
					CollectionService:AddTag(lamp, "AirportGateLamp")
				end
			end
			for _, side in if lit then {} else { -1, 1 } do -- mint while it is open, seen from far away
				local aside = (rect.w + rect.d - 1) / 2 + 0.9
				local lamp = part(state.mark, "GateLamp", Vector3.new(0.7, 3, 0.7), now.map.place(Vector3.new(rect.x + (if alongX then side * aside else 0), 7, rect.z + (if alongX then 0 else side * aside))) + out * 0.9, LAMP)
				lamp:SetAttribute("Gate", at.index)
				CollectionService:AddTag(lamp, "AirportGateLamp")
			end
			leaf:SetAttribute("Gate", at.index)
			CollectionService:AddTag(leaf, "AirportGate")
			SmashService.Wall(rect, true)
			table.insert(state.gates, { at = at, leaf = leaf, out = out, shut = true, given = false })
		end
		CreatureService.Reroute()
	end

	-- The arches -----------------------------------------------------------------------------------------------------

	local function ring(now: any, arch: Arch, by: string)
		if arch.down or now.now - arch.rang < Belts.Quiet then
			return
		end
		arch.rang = now.now
		arch.count += 1
		arch.home:SetAttribute("By", by)
		arch.home:SetAttribute("Rang", arch.count)
	end

	-- It lies on the floor, nobody stumbles over it and it is silent.
	local function knock(arch: Arch)
		if arch.down then
			return
		end
		arch.down = true
		for _, piece in arch.home:GetDescendants() do
			if piece:IsA("BasePart") then
				piece.CanCollide, piece.CanQuery = false, false
			end
		end
		arch.home:SetAttribute("Down", true) -- every screen lets it fall over
		tools.everybody("ArchDown")
	end

	local function arches(now: any, state: State)
		local seen: { [any]: boolean } = {}
		local function through(who: any, x: number, z: number, act: (Arch) -> ())
			local last = state.went[who]
			seen[who] = true
			if last then
				for _, arch in state.arches do
					if Belts.passed(arch.link, last.x, last.z, x, z) then
						act(arch)
					end
				end
				last.x, last.z = x, z
			else
				state.went[who] = { x = x, z = z }
			end
		end
		for _, player in Players:GetPlayers() do
			local root = alive(player)
			if root then
				local x, z = toMap(root.Position)
				through(player, x, z, function(arch)
					local things = #StorageService.Pockets(player.UserId, function()
						return true
					end)
					if Belts.rings(things) and not arch.down and now.now - arch.rang >= Belts.Quiet then
						ring(now, arch, "Crew")
						CreatureService.Noise("Clatter", arch.home:GetAttribute("At") :: Vector3, Belts.Loud)
						StateService.Tell(player, "ArchRings")
					end
				end)
				local rides = z > 1 and Belts.on(state.net, x, z) -- then their own legs did not do it, see ProblemService
				if (player:GetAttribute("Belt") == true) ~= rides then
					player:SetAttribute("Belt", if rides then true else nil)
				end
			elseif player:GetAttribute("Belt") then
				player:SetAttribute("Belt", nil)
			end
		end
		for _, beast in CreatureService.Hunters() do
			if not beast.walls and not beast.under then
				through(beast.hunter, beast.x, beast.z, function(arch)
					if (beast.body or 3) > Belts.Small then
						knock(arch)
					else
						ring(now, arch, "Hunter") -- the crew hears it, and no other hunter minds
					end
				end)
			end
		end
		for who in state.went do
			if not seen[who] then
				state.went[who] = nil
			end
		end
	end

	-- The finds ------------------------------------------------------------------------------------------------------

	local function met(at: Vector3, near: number): boolean
		for _, player in Players:GetPlayers() do
			local root = alive(player)
			if root and not CapsuleService.Contains(root.Position) and (root.Position - at).Magnitude <= near then
				return true
			end
		end
		return false
	end

	local function found(id: string)
		Tally.secret(Players:GetPlayers(), "Find" .. id)
		tools.everybody("Find" .. id)
	end

	local function suitcase(now: any, state: State)
		local act = Finds.Acts.Ring
		local box = part(state.mark, "RingingCase", Vector3.new(3, 2, 1.6), now.map.place(Vector3.new(state.net.x, 4, state.net.z + Belts.Ring.mid)), Color3.fromHex("C8503A"))
		CollectionService:AddTag(box, "AirportCase")
		local stop = prompt(box, box.Position, Finds.Rows.RingingCase.name, act.action, act.hold, 9)
		local case: Case = { ride = { x = state.net.x, z = state.net.z + Belts.Ring.mid }, part = box, prompt = stop, met = false }
		state.case = case
		stop.Triggered:Connect(function(player)
			if state.case ~= case or not may(now, state, player, box.Position, 9) then
				return
			end
			state.case = nil
			box:SetAttribute("Stopped", true)
			stop.Enabled = false
			gift(now, Finds.Rows.RingingCase.rank :: number, ground(now, case.ride.x, case.ride.z, Belts.High)) -- and it goes round in its place
			box.Transparency = 1
			tools.everybody("CaseRings")
		end)
	end

	local function pilot(now: any, state: State)
		local seat = Airport.pilot(now.map.plan)
		if not seat then
			return
		end
		local face = CFrame.Angles(0, math.atan2(-seat.outX, seat.outZ), 0) -- lying on the seats, feet to one side
		local at = now.map.place(Vector3.new(seat.x, 3, seat.z)) * face * CFrame.new(0, 0, 0.5)
		local body = part(state.mark, "Pilot", Vector3.new(3.4, 1.2, 1.4), at, NAVY)
		part(state.mark, "PilotHead", Vector3.new(1.2, 1.2, 1.2), at * CFrame.new(2.4, 0.2, 0), Color3.fromHex("E8B48A"))
		part(state.mark, "PilotCap", Vector3.new(0.5, 1.6, 1.6), at * CFrame.new(3.1, 0.3, 0), Color3.fromHex("F4EFE2"))
		part(state.mark, "PilotLegs", Vector3.new(2.6, 0.9, 1.2), at * CFrame.new(-3, -0.1, 0), Color3.fromHex("22334A"))
		CollectionService:AddTag(body, "AirportPilot")
		state.pilot = { part = body, met = false }
	end

	-- Where the best thing is that still lies about, for as long as the pilot remembers.
	local function point(now: any, state: State)
		local best, worth = nil :: Vector3?, 0
		local items = StorageService.Ledger().items
		for _, item in StorageService.Lying() do
			local row = items[item.id]
			if row and row.value > worth and not CapsuleService.Contains(item.position) then
				best, worth = item.position, row.value
			end
		end
		now.map.folder:SetAttribute("Revealed", if best then HttpService:JSONEncode({ { x = math.round(best.X), y = math.round(best.Y), z = math.round(best.Z), k = "Best" } }) else nil)
	end

	local function finds(now: any, state: State)
		local case, one = state.case, state.pilot
		if case and not case.met and met(case.part.Position, Finds.Acts.Ring.near) then
			case.met = true
			found("RingingCase")
		end
		if not one then
			return
		end
		local act = Finds.Acts.Pilot
		if not one.met and met(one.part.Position, act.near) then
			one.met = true
			found("SleepyPilot")
		end
		if one.awake then
			if now.now < one.awake then
				point(now, state)
			else
				state.pilot = nil -- asleep again, for good
				one.part:SetAttribute("Awake", nil)
				now.map.folder:SetAttribute("Revealed", nil)
			end
			return
		end
		local items = StorageService.Ledger().items
		for _, item in if one.met then StorageService.Lying() else {} do
			local row = items[item.id]
			local look, own = row and RunConfig.Loot[row.kind], row and Treasures.Rows[row.kind]
			if look and (look.food or (own and own.trait == "Glow") or row.kind == "LavaLamp") and (item.position - one.part.Position).Magnitude <= act.reach then
				one.awake = now.now + act.lasts
				one.part:SetAttribute("Awake", true)
				tools.everybody("PilotUp")
				point(now, state)
				return
			end
		end
	end

	-- -----------------------------------------------------------------------------------------------------------------

	return {
		Belts = {
			load = function(now: any)
				local plan = now.map.plan
				local mark = Instance.new("Folder")
				mark.Name, mark.Parent = "Airport", now.map.folder
				local state: State = {
					net = plan.belts, lever = Belts.lever(), board = Belts.board(#Airport.gates(plan), now.random), gates = {}, arches = {}, mark = mark,
					rides = {}, still = {}, jam = {}, downs = {}, beasts = {}, went = {}, away = {}, rolls = {}, pressed = {}, connections = {}, waits = 0, lookAt = 0,
				}
				now.airport = state
				CreatureService.Ground = function(x: number, z: number): number
					return if z > 1 and Belts.on(state.net, x, z) then Belts.High else 0
				end
				lever(now, state)
				doors(now, state)
				for i, link in Belts.arches(plan, now.seed) do
					table.insert(state.arches, { link = link, home = now.map.arches(link, i), rang = -100, count = 0, down = false })
				end
				for i, thing in plan.things do -- and those that stand in security, one by one. The way round them is part of the joke
					local home = if thing.kind == "MetalArch" then now.map.homes[i] else nil
					if home then
						local alongX = thing.w > thing.d
						local arch: Arch = { link = { x = thing.x, z = thing.z, along = if alongX then "X" else "Z", width = 7 }, home = home, rang = -100, count = 0, down = false }
						home:SetAttribute("At", ground(now, thing.x, thing.z, 6.1))
						home:SetAttribute("Axis", (ground(now, thing.x + (if alongX then 1 else 0), thing.z + (if alongX then 0 else 1)) - ground(now, thing.x, thing.z)).Unit)
						if ShopDress.Has("ArchLamp") then
							ShopDress.Put(home, "ArchLamp", now.map.place(Vector3.new(thing.x, -0.1, thing.z)) * CFrame.Angles(0, thing.turn or 0, 0) * CFrame.new(0, 10, 0), nil, true)
						end
						CollectionService:AddTag(home, "AirportArch")
						table.insert(state.connections, home:GetAttributeChangedSignal("Broken"):Connect(function()
							arch.down = true -- in pieces, and silent
						end))
						table.insert(state.arches, arch)
					end
				end
				for i, thing in plan.things do
					local home = if thing.kind == "FlapBoard" then now.map.homes[i] else nil
					if home then
						state.flaps = home
						home:SetAttribute("Turn", thing.turn or 0)
						home:SetAttribute("At", ground(now, thing.x, thing.z))
						home:SetAttribute("Face", ground(now, thing.x - math.sin(thing.turn or 0), thing.z + math.cos(thing.turn or 0)) - ground(now, thing.x, thing.z))
						CollectionService:AddTag(home, "AirportBoard")
						table.insert(state.connections, home:GetAttributeChangedSignal("Broken"):Connect(function()
							tools.everybody("FlapsDown")
						end))
					end
				end
				local has = now.map.finds or {}
				if table.find(has, "RingingCase") then
					suitcase(now, state)
				end
				if table.find(has, "SleepyPilot") then
					pilot(now, state)
				end
				speed(now, state)
				local lines = Instance.new("StringValue") -- for the luggage that every screen lets ride along for itself
				lines.Name, lines.Value, lines.Parent = "Net", HttpService:JSONEncode(Airport.lines(plan.belts)), mark
				mark:SetAttribute("Base", now.map.place(Vector3.zero))
				CollectionService:AddTag(mark, "Airport")
				table.insert(state.connections, Players.PlayerRemoving:Connect(function(player)
					state.pressed[player], state.went[player] = nil, nil
				end))
				table.insert(state.connections, RunService.Heartbeat:Connect(function(dt)
					if now.airport ~= state or not now.opened then
						return
					end
					state.waits = math.min(state.waits + dt, BEAT * 4)
					while state.waits >= BEAT do
						state.waits -= BEAT
						carry(now, state, BEAT)
					end
				end))
			end,
			step = function(now: any, clock: number)
				local state: State = now.airport
				local dt = math.clamp(clock - (state.last or clock), 0, 1)
				state.last = clock
				local mode = Belts.tick(state.lever, dt)
				if mode then
					speed(now, state)
					if mode == "Rest" then
						tools.everybody("BeltsBack")
					end
				end
				gates(now, state, dt)
				arches(now, state)
				if clock >= state.lookAt then
					state.lookAt = clock + 0.5
					finds(now, state)
				end
			end,
			unload = function(now: any)
				local state: State? = now.airport
				now.airport = nil
				CreatureService.Ground = nil
				if state then
					for _, connection in state.connections do
						connection:Disconnect()
					end
					if state.pilot then
						now.map.folder:SetAttribute("Revealed", nil)
					end
				end
				for _, player in Players:GetPlayers() do
					player:SetAttribute("Belt", nil)
				end
			end,
		},
	}
end
