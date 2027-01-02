--!strict
-- What the jungle does: vines, rope bridges, the gorge and what falls into it, the stone of the temple, plants that snap, parrots and the
-- platforms in the trees. The rules are in shared/Jungle, what stands where comes from Open/Vale and Maps/Vines. Whoever swings moves their
-- own body, so that it feels right on a slow line. The server says who may take which vine, and checks that they stay on its rope, how fast
-- they go and where they land. Everything else is decided here alone. JungleController draws it. PlaceService runs this.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Body = require(script.Parent.Body)
local CapsuleService = require(script.Parent.Services.CapsuleService)
local CarryService = require(script.Parent.Services.CarryService)
local CreatureService = require(script.Parent.Services.CreatureService)
local Currents = require(script.Parent.Currents)
local Finds = require(ReplicatedStorage.Run.Finds)
local Items = require(ReplicatedStorage.Common.Items)
local Jungle = require(ReplicatedStorage.Run.Jungle)
local Ledger = require(script.Parent.Ledger)
local LootArt = require(ReplicatedStorage.Run.LootArt)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local SmashService = require(script.Parent.Services.SmashService)
local StateService = require(script.Parent.Services.StateService)
local StorageService = require(script.Parent.Services.StorageService)

local BEAT = 1 / 15 -- what moves does so this often, which is smoother than the steps of a contract
local ATTRIBUTES = { "Vine", "Wade", "Current", "Rolled" }
local STAYS = { Parcel = true, Mug = true, Cash = true } -- no plant eats what a task needs
local AWAY = Vector3.new(0, -500, 0) -- where things are that somebody chews on, as with everything a monster holds
local ORDER = { 4, 6, 2, 7, 3, 5, 1, 8 } -- which plank breaks first, so that the gaps lie apart

type Rider = { vine: number, since: number, from: Vector3, last: Vector3, lastX: number, lastZ: number, lost: number, took: boolean }
type Flyer = { vine: number, x: number, z: number, since: number, from: Vector3 }
type Plant = { state: string, over: number, who: Player?, hook: Instance?, pinned: number?, item: number?, spot: Vector3?, gold: number? } -- gold: the treasure asleep in it
type State = {
	time: number, quiet: number, wait: number, last: number?, links: { RBXScriptConnection },
	riders: { [Player]: Rider }, flyers: { [Player]: Flyer }, sent: { [Player]: number }, gone: { [number]: boolean }, things: { [number]: { number } }, logs: { number },
	spans: { Jungle.Span }, decks: { any }, sunk: { [any]: { x: number, z: number, out: number, goal: number } },
	lifts: { Jungle.Lift }, fallen: { [number]: boolean }, plants: { Plant }, full: { [any]: number }, polished: { [number]: boolean },
	flocks: { number }, known: { [number]: boolean }?, afloat: { [number]: { x: number, z: number, since: number } },
	heavy: boolean, idol: number?, fair: boolean, rolls: number?, hit: { [any]: boolean }, rests: boolean,
}

return function(tools: any): { [string]: any }
	local toMap = tools.toMap

	local function busy(player: Player): boolean -- no hands free, or no hands
		for _, name in { "Swallowed", "Frozen", "Flight", "Whirled", "Detention", "Pawed", "Bubble", "Hidden", "Ride" } do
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

	-- A point of the map in the world: on its ground, or this high over the floor of the capsule.
	local function ground(now: any, x: number, z: number): Vector3
		return now.map.place(Vector3.new(x, -0.1, z)).Position
	end

	local function up(position: Vector3): number
		return position.Y - CapsuleService.Threshold.Y
	end

	-- Where somebody is: map space, and how high their feet are.
	local function feet(player: Player): (BasePart?, Humanoid?, number, number, number)
		local root, humanoid = Body.root(player), Body.humanoid(player)
		if not root or not humanoid then
			return nil, nil, 0, 0, 0
		end
		local x, z = toMap(root.Position)
		return root, humanoid, x, z, up(root.Position) - humanoid.HipHeight - root.Size.Y / 2
	end

	local function full(player: Player): boolean -- something heavy takes both arms
		return player:GetAttribute("Carrying") ~= nil or Ledger.heavy(StorageService.Ledger(), player.UserId) ~= nil
	end

	local function put(now: any, player: Player, at: Vector3) -- at: where their feet go
		local character, root, humanoid = player.Character, Body.root(player), Body.humanoid(player)
		if character and root and humanoid then
			Body.unseat(character)
			character:PivotTo(CFrame.new(at + Vector3.yAxis * (humanoid.HipHeight + root.Size.Y / 2 + 0.3)) * root.CFrame.Rotation)
		end
	end

	-- Is there something to stand on over the gorge here?
	local function bridged(now: any, x: number, z: number): boolean
		for _, one in now.map.plan.crossings do
			if not one.gone and Jungle.within(one, x, z, 0.5) then
				return true
			end
		end
		for _, log in now.jungle.logs do
			if math.abs(x - log) < 2.5 then
				return true
			end
		end
		return false
	end

	local function over(now: any, x: number, z: number): boolean -- the open gorge
		return Jungle.down(now.map.plan.vale, x, z) > 6 and not bridged(now, x, z)
	end

	-- Vines -----------------------------------------------------------------------------------------------------

	local function back(now: any, player: Player, from: Vector3)
		put(now, player, from)
		StateService.Tell(player, "VineBack")
	end

	-- No longer on the vine. They fly on from there, and are watched until they come down.
	local function off(now: any, player: Player)
		local state: State = now.jungle
		local mine = state.riders[player]
		if not mine then
			return
		end
		state.riders[player] = nil
		now.map.jungle.vines[mine.vine]:SetAttribute("Rider", nil)
		player:SetAttribute("Vine", nil)
		if Body.root(player) then
			state.flyers[player] = { vine = mine.vine, x = mine.lastX, z = mine.lastZ, since = state.time, from = mine.from }
		end
	end

	local function grab(now: any, player: Player, index: any): boolean
		local state: State = now.jungle
		local vines = now.map.plan.vale.vines
		local vine = if type(index) == "number" and index % 1 == 0 then vines[index] else nil
		local root, _, x, z = feet(player)
		if not now.opened or not vine or not root or root.Anchored or state.gone[vine.tree] or state.riders[player] or busy(player) or (player:GetAttribute("Pinned") or 0) > workspace:GetServerTimeNow() then
			return false
		end
		if full(player) then
			StateService.Tell(player, "VineFull")
			return false
		end
		for _, other in state.riders do
			if other.vine == index then
				return false
			end
		end
		if not Jungle.near(vine, x, up(root.Position), z, 4) then -- a little further than their own client allows, for a slow line
			return false
		end
		local flight = state.flyers[player]
		if flight and not Jungle.lands(vines[flight.vine], flight.x, flight.z, x, z) then
			return false
		end
		state.flyers[player] = nil
		state.riders[player] = { vine = index, since = state.time, from = if flight then flight.from else root.Position - Vector3.yAxis * 2.5, last = root.Position, lastX = x, lastZ = z, lost = 0, took = false }
		now.map.jungle.vines[index]:SetAttribute("Rider", player.UserId)
		player:SetAttribute("Vine", index)
		return true
	end

	local function ask(now: any, player: Player, what: any, index: any)
		local state: State = now.jungle
		if what == "Drop" then
			off(now, player)
		elseif what == "Grab" and state.time - (state.sent[player] or -1) >= Jungle.Often then
			state.sent[player] = state.time
			if not grab(now, player, index) then
				StateService.Vine:FireClient(player, "No", if type(index) == "number" then index else 0) -- their client has begun already, and stops again
			end
		end
	end

	-- Somebody passes over a teammate who stands still, and takes along what they hold. Once in every swing.
	local function take(now: any, player: Player, mine: Rider, root: BasePart)
		local ledger = StorageService.Ledger()
		if mine.took or #Ledger.carried(ledger, player.UserId) >= Ledger.hands(ledger, player.UserId) then
			return
		end
		for _, mate in Players:GetPlayers() do
			local body = Body.root(mate)
			if mate == player or not body or now.jungle.riders[mate] or busy(mate) or mate:GetAttribute("Carrying") or (body.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude > 5 or (body.Position - root.Position).Magnitude > 7 or body.Position.Y > root.Position.Y + 1 then
				continue
			end
			local held = StorageService.Held(mate)
			if held and not RunConfig.Loot[held.kind].heavy then
				mine.took = true
				local id = StorageService.Steal(mate)
				local item = id and Ledger.get(ledger, id)
				if id and item then
					if StorageService.Pocket(player, item, Ledger.grab) then
						StateService.Tell(mate, "VineTook")
						StateService.Tell(player, "VineGot")
					else
						local x, z = toMap(body.Position)
						StorageService.Return(id, ground(now, x, z))
					end
				end
				return
			end
		end
	end

	local function swings(now: any, dt: number)
		local state: State = now.jungle
		local vines = now.map.plan.vale.vines
		for player, mine in state.riders do
			local root, _, x, z, low = feet(player)
			local vine = vines[mine.vine]
			if player.Parent == nil or not root then
				off(now, player)
				state.flyers[player] = nil
				continue
			elseif state.gone[vine.tree] or busy(player) or full(player) then
				off(now, player)
				continue
			elseif state.time - mine.since > Jungle.Longest then
				StateService.Tell(player, "VineTired")
				off(now, player)
				continue
			end
			local speed = (root.Position - mine.last).Magnitude / dt
			local fine = state.time - mine.since < Jungle.Settle or (Jungle.holds(vine, x, up(root.Position), z) and speed < Jungle.Fast + Jungle.Slack / dt)
			mine.last = root.Position
			if not fine then
				mine.lost += dt
				if mine.lost > 0.5 then
					off(now, player)
					state.flyers[player] = nil
					back(now, player, mine.from)
				end
				continue
			end
			mine.lost, mine.lastX, mine.lastZ = 0, x, z
			take(now, player, mine, root)
			if speed >= Jungle.Knock and low - up(ground(now, x, z)) < 8 then
				CreatureService.Trip(x, z, 5, Jungle.Stun, "Vine", player)
			end
		end
		for player, flight in state.flyers do
			local root, _, x, z, low = feet(player)
			if player.Parent == nil or not root or busy(player) then
				state.flyers[player] = nil
				continue
			end
			local since = state.time - flight.since
			local floor = now.map.jungle.deck(x, z, low) or up(ground(now, x, z))
			if (since > 0.25 and low - floor < 1.5) or since > Jungle.Flight then
				state.flyers[player] = nil
				if not CapsuleService.Contains(root.Position) and not Jungle.lands(vines[flight.vine], flight.x, flight.z, x, z) then
					back(now, player, flight.from)
				end
			end
		end
	end

	-- Trees ----------------------------------------------------------------------------------------------------------

	-- A big tree that breaks takes along what hangs in it. One beside the gorge falls right across it, and a platform comes down gently.
	local function trees(now: any)
		local state: State = now.jungle
		local broken = SmashService.Broken()
		for tree, things in if broken then state.things else {} do
			local down = false
			for _, thing in things do
				down = down or (broken :: any)[thing] == true
			end
			if not down or state.gone[tree] then
				continue
			end
			state.gone[tree] = true
			local made, v = now.map.jungle, now.map.plan.vale
			for _, part in made.folder:GetDescendants() do
				if part:IsA("BasePart") and part:GetAttribute("Tree") == tree then
					if part:GetAttribute("Index") then
						part:SetAttribute("Gone", true)
					else
						part.Transparency = 1
					end
				end
			end
			for i, nest in v.nests do
				if table.find(nest.trees, tree) and not state.fallen[i] then
					state.fallen[i] = true
					local lift = state.lifts[i]
					if lift.phase == "Up" or lift.phase == "Creak" or lift.phase == "Rise" then
						lift.phase, lift.since = "Sink", lift.low * Jungle.Sink
						made.nests[i].body:SetAttribute("Phase", "Sink")
					end
				end
			end
			for _, vine in v.vines do
				if vine.tree == tree and vine.line then
					local x = now.map.plan.pieces[tree].x
					table.insert(state.logs, x)
					made.log(x, 0)
				end
			end
		end
	end

	-- Bridges -------------------------------------------------------------------------------------------------------

	local function hide(part: BasePart)
		part.Transparency, part.CanCollide = 1, false
	end

	local function tear(now: any, i: number)
		local state: State = now.jungle
		local one, made = state.decks[i], now.map.jungle.bridges[i]
		state.spans[i].torn, state.spans[i].planks = true, 0
		one.gone = true -- the ground is the gorge again, see Field
		hide(made.deck)
		for _, list in { made.ropes, table.unpack(made.planks) } :: { any } do
			for _, part in list do
				hide(part)
			end
		end
		for _, part in made.hanging do
			part.CanCollide, part.Transparency = true, 0
		end
		set(made.folder, "Planks", 0)
		set(made.folder, "Torn", true)
		SmashService.Pit({ x = one.x, z = one.z, w = one.w, d = Jungle.Half * 2 }, true)
		CreatureService.Reroute()
		tools.everybody("BridgeTorn")
	end

	local function bridges(now: any)
		local state: State = now.jungle
		for i, one in state.decks do
			local span = state.spans[i]
			if span.torn then
				continue
			end
			local lost = 0
			for _, player in Players:GetPlayers() do
				local root, _, x, z, low = feet(player)
				lost += Jungle.tread(span, player, root ~= nil and math.abs(low) < 2.5 and Jungle.within(one, x, z, 0.5), z, full(player))
			end
			for who in span.sides do
				if (who :: Player).Parent == nil then
					span.sides[who] = nil
				end
			end
			local big = false
			for _, beast in CreatureService.Hunters() do
				big = big or (not beast.walls and not beast.under and (beast.body or 3) >= Jungle.Brute and Jungle.within(one, beast.x, beast.z))
			end
			if lost > 0 then
				local made = now.map.jungle.bridges[i]
				set(made.folder, "Planks", span.planks)
				for n = 1, Jungle.Planks - span.planks do
					for _, part in made.planks[ORDER[n]] do
						hide(part)
					end
				end
				if span.planks <= 2 and span.planks + lost > 2 and span.planks > 0 then
					for player in span.sides do
						StateService.Tell(player, "BridgeWorn")
					end
				end
			end
			if big or Jungle.tears(span) then
				tear(now, i)
			end
		end
	end

	-- What is in the gorge ------------------------------------------------------------------------------------------

	local function bank(now: any, x: number, z: number): (number, number) -- a dry place at the top, next to the nearest ladder
		local best, far = now.map.plan.vale.ladders[1], math.huge
		for _, one in now.map.plan.vale.ladders do
			local away = math.abs(one.x - x) + (if (z < Jungle.Middle) == (one.way == 1) then 0 else 20)
			if away < far then
				best, far = one, away
			end
		end
		return best.x, best.z - best.way * 8
	end

	local function beasts(now: any, dt: number)
		local state: State = now.jungle
		local there: { [any]: boolean } = {}
		for _, beast in CreatureService.Hunters() do
			if beast.walls or beast.under then
				continue
			end
			there[beast.hunter] = true
			local sunk = state.sunk[beast.hunter]
			if not sunk and over(now, beast.x, beast.z) then
				sunk = { x = beast.x, z = math.clamp(beast.z, Jungle.Middle - 9, Jungle.Middle + 9), out = state.time + Jungle.Climb, goal = if beast.z < Jungle.Middle then 1 else -1 } -- it comes out on the side it wanted to
				state.sunk[beast.hunter] = sunk
			end
			if sunk and state.time < sunk.out then
				if Currents.light(beast) then -- the water takes the small ones along while they look for a way out
					sunk.x, sunk.z = Jungle.float(now.map.plan.vale, sunk.x, sunk.z, dt)
				end
				CreatureService.Carry(beast.hunter, sunk.x, sunk.z)
			elseif sunk then
				state.sunk[beast.hunter] = nil
				CreatureService.Dunk(beast.hunter, sunk.x, Jungle.Middle + sunk.goal * (Jungle.Half + 8), 0.5)
			end
		end
		for hunter in state.sunk do
			if not there[hunter] then
				state.sunk[hunter] = nil
			end
		end
		local x, z = CreatureService.Loose()
		if x and z and over(now, x, z) then
			CreatureService.Move(bank(now, x, z))
		end
	end

	local function downed(now: any)
		CarryService.Refloat(function(position: Vector3): CFrame?
			local x, z = toMap(position)
			if over(now, x, z) then
				return CFrame.new(ground(now, bank(now, x, z)) + Vector3.yAxis)
			end
			for i, nest in now.map.plan.vale.nests do -- somebody lies on a platform that goes up or down
				local level = nest.y + Jungle.level(now.map.jungle.nests[i].low)
				if Jungle.aboard(nest, x, z) and up(position) > nest.y + 4 and math.abs(up(position) - level) > 2.5 then
					return CFrame.new(Vector3.new(position.X, CapsuleService.Threshold.Y + level + 1, position.Z))
				end
			end
			return nil
		end)
	end

	-- Where the river leaves things: on the slope beside the pool. It is dry there and everybody gets to it.
	local function ashore(now: any, n: number): Vector3
		return ground(now, now.map.plan.vale.pool + (n % 7 - 3) * 2.4, Jungle.Pool.to - 5 - n % 3 * 1.5)
	end

	-- The thing to catch, once somebody has put it down in the water.
	local function adrift(now: any, dt: number)
		if CreatureService.Loose() then
			return
		end
		local v = now.map.plan.vale
		tools.refloat(function(position: Vector3): (CFrame?, boolean?)
			local x, z = toMap(position)
			if up(position) > 5 - Jungle.Deep or not now.map.plan.wading(x, z) then
				return nil, nil
			end
			local nx, nz, done = Jungle.float(v, x, z, dt)
			if done then
				return CFrame.new(ashore(now, 3) + Vector3.yAxis), false
			end
			local spot = ground(now, nx, nz)
			return CFrame.new(spot.X, CapsuleService.Threshold.Y - Jungle.Deep + Jungle.Water + 1, spot.Z), true
		end)
	end

	-- Things float to the pool, and what was let go in the air comes down.
	local function loot(now: any)
		local state: State = now.jungle
		local v = now.map.plan.vale
		local here: { [number]: boolean } = {}
		for _, item in StorageService.Lying() do
			here[item.id] = true
			local x, z = toMap(item.position)
			local high = up(item.position) - StorageService.High(item.id) / 2
			local one = state.afloat[item.id]
			local slope = math.abs(x - v.pool) < Jungle.Pool.w / 2 and z < Jungle.Pool.to - 2 -- dry, and everybody gets there
			if not one and not slope and over(now, x, z) and not now.map.jungle.deck(x, z, high) then
				one = { x = x, z = z, since = state.time }
				state.afloat[item.id] = one
			end
			if one then
				local fx, fz, done = Jungle.float(v, one.x, one.z, state.time - one.since)
				if done then -- washed up on the slope beside the pool
					state.afloat[item.id] = nil
					StorageService.Return(item.id, ashore(now, item.id))
				else
					StorageService.Float(item.id, Vector3.new(ground(now, fx, fz).X, CapsuleService.Threshold.Y - Jungle.Deep + Jungle.Water - 0.4, ground(now, fx, fz).Z))
				end
			elseif state.known and not state.known[item.id] and high - up(ground(now, x, z)) > 3.5 and not Jungle.inside(v, x, z) and not now.map.jungle.deck(x, z, high) and not bridged(now, x, z) then
				StorageService.Return(item.id, ground(now, x, z))
			end
		end
		for id in state.afloat do
			if not here[id] then
				state.afloat[id] = nil
			end
		end
		state.known = here
	end

	-- Platforms -----------------------------------------------------------------------------------------------------

	local function nests(now: any, dt: number)
		local state: State = now.jungle
		for i, nest in now.map.plan.vale.nests do
			local made, lift = now.map.jungle.nests[i], state.lifts[i]
			local level = nest.y + Jungle.level(made.low)
			local on, riders = false, {}
			for _, player in Players:GetPlayers() do
				local root, _, x, z, low = feet(player)
				if root and low > level - 1.5 and low < level + 10 and Jungle.aboard(nest, x, z) then
					on = true
					table.insert(riders, player)
				end
			end
			local phase = Jungle.carryOn(lift, on or state.fallen[i] == true, dt)
			if phase then
				set(made.body, "Phase", phase)
				for _, player in if phase == "Creak" then riders else {} do
					StateService.Tell(player, "PerchCreak")
				end
			end
			if lift.low == made.low then
				continue
			end
			made.low = lift.low
			made.body:PivotTo(made.home * CFrame.new(0, Jungle.level(lift.low) - Jungle.Up, 0))
			local new = nest.y + Jungle.level(lift.low)
			for _, item in StorageService.Lying() do -- what lies on it goes along
				local x, z = toMap(item.position)
				if math.abs(up(item.position) - StorageService.High(item.id) / 2 - level) < 1.5 and Jungle.aboard(nest, x, z) then
					StorageService.Float(item.id, Vector3.new(item.position.X, CapsuleService.Threshold.Y + new, item.position.Z))
				end
			end
			for _, player in Players:GetPlayers() do -- and whoever stands underneath gets on, instead of under it
				local root, _, x, z, low = feet(player)
				if root and low < new - 1.5 and new - low < 7 and Jungle.aboard(nest, x, z) and not busy(player) and not state.riders[player] then
					put(now, player, Vector3.new(root.Position.X, CapsuleService.Threshold.Y + new, root.Position.Z))
				end
			end
		end
	end

	-- Plants --------------------------------------------------------------------------------------------------------

	local function turn(now: any, i: number, to: string, seconds: number)
		local plant: Plant = now.jungle.plants[i]
		plant.state, plant.over = to, now.jungle.time + seconds
		now.map.jungle.plants[i]:SetAttribute("State", to)
	end

	local function free(now: any, i: number)
		local plant: Plant = now.jungle.plants[i]
		local player = plant.who
		if player then
			local humanoid = Body.humanoid(player)
			if humanoid then
				Body.free(humanoid, "Plant")
			end
			if player:GetAttribute("Pinned") == plant.pinned then
				player:SetAttribute("Pinned", nil)
			end
			if plant.hook then
				plant.hook:Destroy()
			end
			plant.who, plant.hook, plant.pinned = nil, nil, nil
		end
	end

	local function snap(now: any, i: number, player: Player, root: BasePart, humanoid: Humanoid)
		local state: State = now.jungle
		local plant = state.plants[i]
		local hook = Instance.new("Attachment")
		hook.Name, hook.Parent = "Tickle", root
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name, prompt.ActionText, prompt.ObjectText, prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = "Tickle", "Tickle free", player.DisplayName, 0.3, 10, false
		prompt.Parent = hook
		prompt.Triggered:Connect(function(other)
			if other ~= player and now.jungle == state and plant.who == player and plant.hook == hook and not busy(other) and Body.near(other, root.Position, 12) then
				free(now, i)
				turn(now, i, "Yawn", Jungle.Yawn)
			end
		end)
		Body.hold(humanoid, "Plant")
		plant.who, plant.hook, plant.pinned = player, hook, workspace:GetServerTimeNow() + Jungle.Held
		player:SetAttribute("Pinned", math.max(player:GetAttribute("Pinned") or 0, plant.pinned :: number))
		turn(now, i, "Hold", Jungle.Held)
		StateService.Tell(player, "PlantHeld")
	end

	local function edible(now: any, id: number): boolean
		local item = Ledger.get(StorageService.Ledger(), id)
		local kind = item and item.kind
		return kind ~= nil and not now.jungle.polished[id] and not STAYS[kind] and string.sub(kind, 1, 6) ~= "Trophy" and string.sub(kind, 1, 4) ~= "Tool" and not StorageService.Weight(id)
	end

	-- Everything comes back where somebody put it down. polish: it is worth a little more now, once.
	local function spit(now: any, plant: Plant, polish: boolean)
		local id = plant.item
		plant.item = nil
		local item = id and Ledger.get(StorageService.Ledger(), id)
		if not id or not item or item.place ~= "World" then
			return
		end
		StorageService.Return(id, plant.spot :: Vector3)
		now.jungle.polished[id] = true
		if polish then
			StorageService.Become(item, item.kind, math.floor(item.value * Jungle.Shine + 0.5))
			tools.everybody("PlantDone")
		end
	end

	local function plants(now: any)
		local state: State = now.jungle
		local lying = StorageService.Lying()
		for i, at in now.map.plan.vale.plants do
			local plant = state.plants[i]
			local base = ground(now, at.x, at.z)
			if plant.state ~= "Chew" and plant.state ~= "Yawn" then
				for _, item in lying do
					local away = (item.position - base) * Vector3.new(1, 0, 1)
					if away.Magnitude < Jungle.Throw and math.abs(item.position.Y - base.Y) < 5 and item.id ~= plant.gold and edible(now, item.id) then
						free(now, i)
						plant.item, plant.spot = item.id, item.position - Vector3.yAxis * StorageService.High(item.id) / 2
						StorageService.Float(item.id, AWAY)
						if plant.gold then -- it has something else to chew on now
							local id = plant.gold
							plant.gold = nil
							now.map.jungle.plants[i]:SetAttribute("Gold", nil)
							state.polished[id] = true
							StorageService.Return(id, (plant.spot :: Vector3) + Vector3.new(1.4, 0, 1.4))
							tools.everybody("PlantWoke")
						else
							tools.everybody("PlantFed")
						end
						turn(now, i, "Chew", Jungle.Chews)
						break
					end
				end
			end
			if plant.state == "Hold" then
				local root = plant.who and Body.root(plant.who)
				if not root or (plant.who :: Player).Parent == nil or state.time >= plant.over or (root.Position - base).Magnitude > 12 then
					free(now, i)
					turn(now, i, "Yawn", Jungle.Yawn)
				end
			elseif plant.state == "Chew" and state.time >= plant.over then
				spit(now, plant, true)
				turn(now, i, "Yawn", Jungle.Yawn)
			elseif (plant.state == "Yawn" or plant.state == "Hunter") and state.time >= plant.over then
				turn(now, i, "Open", 0)
			elseif plant.state == "Open" then
				for _, player in Players:GetPlayers() do
					local root, humanoid, x, z, low = feet(player)
					if root and humanoid and not busy(player) and not state.riders[player] and (player:GetAttribute("Pinned") or 0) <= workspace:GetServerTimeNow() and low - up(base) < 2.5 and (x - at.x) ^ 2 + (z - at.z) ^ 2 < Jungle.Mouth ^ 2 then
						snap(now, i, player, root, humanoid)
						break
					end
				end
				for _, beast in if plant.state == "Open" then CreatureService.Hunters() else {} do
					if not beast.walls and not beast.under and (beast.body or 3) < Jungle.Brute and state.time >= (state.full[beast.hunter] or 0) and (beast.x - at.x) ^ 2 + (beast.z - at.z) ^ 2 < Jungle.Mouth ^ 2 then
						state.full[beast.hunter] = state.time + Jungle.Hunter + Jungle.Full
						CreatureService.Stick(beast.hunter, Jungle.Hunter)
						turn(now, i, "Hunter", Jungle.Hunter)
						break
					end
				end
			end
		end
	end

	-- The treasure of the jungle sleeps inside a plant from the beginning.
	local function asleep(now: any)
		local state: State = now.jungle
		local items = StorageService.Ledger().items
		for _, one in StorageService.Lying() do
			if items[one.id].kind == "JungleTreasure" and one.id ~= state.idol then
				local i = now.random:NextInteger(1, #state.plants)
				if not state.plants[i].gold then
					state.plants[i].gold = one.id
					StorageService.Float(one.id, AWAY)
					now.map.jungle.plants[i]:SetAttribute("Gold", true)
					turn(now, i, "Sleep", 0)
				end
			end
		end
	end

	-- Parrots -------------------------------------------------------------------------------------------------------

	local function parrots(now: any)
		local state: State = now.jungle
		for i, at in now.map.plan.vale.flocks do
			if state.time < state.flocks[i] then
				continue
			end
			local by: Player?, rise = nil, false
			for _, player in Players:GetPlayers() do
				local root, _, x, z = feet(player)
				if root and not rise and player:GetAttribute("Gait") ~= "Sneak" and (x - at.x) ^ 2 + (z - at.z) ^ 2 < Jungle.Flutter ^ 2 and (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude >= Jungle.Runs then
					by, rise = player, true
				end
			end
			for _, beast in if rise then {} else CreatureService.Hunters() do
				rise = rise or (not beast.under and (beast.x - at.x) ^ 2 + (beast.z - at.z) ^ 2 < (Jungle.Flutter / 2) ^ 2)
			end
			if rise then
				state.flocks[i] = state.time + Jungle.Away
				now.map.jungle.flocks[i]:SetAttribute("Flown", workspace:GetServerTimeNow() + Jungle.Away)
				if by then -- a hunter does not follow its own noise
					CreatureService.Noise("Parrots", ground(now, at.x, at.z), Jungle.Loud, by.UserId)
				end
			end
		end
	end

	-- The stone -------------------------------------------------------------------------------------------------------

	-- Something good on the plate: epic or better, and now and then heavy.
	local function idol(now: any)
		local state: State = now.jungle
		local ready = if RunService:IsStudio() then nil else LootArt.ready
		local rank = if now.random:NextNumber() < 0.25 then 5 else 4
		local kind: string? = nil
		if now.random:NextNumber() < 0.25 then
			local heavy = {}
			for _, one in Items.ByRarity[Items.Rarities[rank].id] do
				if Items.Rows[one].heavy and not Items.Rows[one].alone and (not ready or ready(one)) then
					table.insert(heavy, one)
				end
			end
			kind = heavy[if #heavy > 0 then now.random:NextInteger(1, #heavy) else 1]
		end
		kind = kind or Finds.gifts({ place = "Jungle", rank = rank, gifts = 1 } :: any, now.random, ready)[1]
		if not kind then
			return
		end
		local plate: BasePart = now.map.jungle.plate
		local item = StorageService.Spawn(kind, math.floor(RunConfig.Loot[kind].value * now.reward + 0.5), plate.CFrame, nil, true)
		StorageService.Return(item.id, plate.Position + Vector3.yAxis * 0.25)
		state.idol, state.heavy, state.polished[item.id] = item.id, RunConfig.Loot[kind].heavy == true, true
	end

	local function plate(now: any)
		local state: State = now.jungle
		if state.rolls or not state.idol then
			return
		end
		local v, still, own = now.map.plan.vale, false, false
		for _, item in StorageService.Lying() do
			local x, z = toMap(item.position)
			if item.heavy == state.heavy and Jungle.offered(v, x, z) then
				still, own = true, own or item.id == state.idol
			end
		end
		if not still then
			state.rolls = state.time + Jungle.Warn
			local stone: BasePart = now.map.jungle.stone
			stone.CanCollide = false
			stone:SetAttribute("Starts", workspace:GetServerTimeNow() + Jungle.Warn) -- clients let it rumble until then, and roll
			for _, player in Players:GetPlayers() do
				local root, _, x, z = feet(player)
				if root and (Jungle.inside(v, x, z) or math.abs(x - v.lane) < 30) and z > Jungle.Middle then
					StateService.Tell(player, "StoneSoon")
				end
			end
			CreatureService.Noise("Clatter", stone.Position, 120)
		elseif not own and not state.fair then
			state.fair = true
			tools.everybody("StoneFair")
		end
	end

	local function roll(now: any)
		local state: State = now.jungle
		if not state.rolls or state.rests or state.time < state.rolls then
			return
		end
		local v, since = now.map.plan.vale, state.time - state.rolls
		local x, y, z, turned, still = Jungle.roll(v, since)
		for _, player in Players:GetPlayers() do
			local root, humanoid, px, pz, low = feet(player)
			if root and humanoid and not state.hit[player] and not busy(player) and Jungle.hit(v, since, px, pz, low, 2) then
				state.hit[player] = true
				off(now, player)
				local cost = Jungle.costs(humanoid.Health)
				if cost > 0 then
					tools.hit(player, cost, "StoneHit")
				else
					StateService.Tell(player, "StoneHit")
				end
				local side = if px >= x then 1 else -1
				player:SetAttribute("Rolled", (ground(now, x + side, z) - ground(now, x, z)) * Vector3.new(1, 0, 1)) -- their own client lets them tumble that way
			end
		end
		for _, beast in CreatureService.Hunters() do
			if not beast.walls and not beast.under and not state.hit[beast.hunter] and not state.sunk[beast.hunter] and Jungle.hit(v, since, beast.x, beast.z, up(ground(now, beast.x, beast.z)), beast.body or 3) then
				state.hit[beast.hunter] = true
				CreatureService.Trip(beast.x, beast.z, 1.5, Jungle.Flat, "Stone")
			end
		end
		if z > Jungle.Middle + Jungle.Half and z < v.temple.z - Jungle.Front then
			SmashService.Crush(x, z, Jungle.Stone - 0.5, Jungle.Breaks)
		end
		if still then
			state.rests = true
			local stone: BasePart = now.map.jungle.stone
			local base = ground(now, x, z)
			local at = CFrame.new(base.X, CapsuleService.Threshold.Y + y, base.Z) * CapsuleService.Threshold.Rotation * CFrame.Angles(-turned, 0, 0)
			local change = at * stone.CFrame:Inverse()
			for _, part in stone:GetDescendants() do
				if part:IsA("BasePart") then
					part.CFrame = change * part.CFrame
				end
			end
			stone.CFrame, stone.CanCollide = at, true
			stone:SetAttribute("Rests", true)
		end
	end

	-- -----------------------------------------------------------------------------------------------------------------

	local function wade(now: any)
		for _, player in Players:GetPlayers() do
			local root, _, x, z, low = feet(player)
			local wet = root ~= nil and low < 1 - Jungle.Deep and now.map.plan.wading ~= nil and now.map.plan.wading(x, z)
			set(player, "Wade", if wet then now.row.wade else nil)
			Currents.person(now, player, wet)
		end
	end

	return { Vines = {
		load = function(now: any)
			local plan, made = now.map.plan, now.map.jungle
			local v = plan.vale
			if not v or not made then -- the plain shop that stands in for a map that could not be built
				return
			end
			local state: State = {
				time = 0, quiet = 0, wait = 0, links = {}, riders = {}, flyers = {}, sent = {}, gone = {}, things = {}, logs = {}, spans = {}, decks = {}, sunk = {},
				lifts = {}, fallen = {}, plants = {}, full = {}, polished = {}, flocks = {}, known = nil, afloat = {}, heavy = false, fair = false, hit = {}, rests = false,
			}
			now.jungle = state
			for _, one in plan.crossings do
				if one.kind == "RopeBridge" then
					one.gone = nil
					table.insert(state.decks, one)
					table.insert(state.spans, Jungle.span())
				end
			end
			for i in v.nests do
				state.lifts[i] = Jungle.lift()
			end
			for i in v.plants do
				state.plants[i] = { state = "Open", over = 0 }
			end
			for i in v.flocks do
				state.flocks[i] = 0
			end
			for i, thing in plan.things do
				if thing.kind == "KapokTree" then
					state.things[thing.piece] = state.things[thing.piece] or {}
					table.insert(state.things[thing.piece], i)
				end
			end
			for _, rect in Jungle.gulf(v) do -- everything sees across it, and nothing walks into it
				SmashService.Pit(rect, true)
			end
			CreatureService.Reroute()
			CreatureService.Apart = function(root: BasePart, x: number, z: number, scale: number): boolean -- nobody is caught from the top of a cliff, and nobody off a vine
				local theirs = if over(now, x, z) then -Jungle.Deep else up(ground(now, x, z))
				return math.abs(up(root.Position) - 3 - theirs) > 7.5 * math.max(1, scale)
			end
			idol(now)
			table.insert(state.links, RunService.Heartbeat:Connect(function(dt)
				state.quiet += dt
				state.wait += dt
				if now.jungle == state and now.opened and state.wait >= BEAT and state.quiet < 0.5 then -- it stands still when the contract does
					local passed = math.min(state.wait, 0.25)
					state.wait = 0
					state.time += passed
					swings(now, passed)
					nests(now, passed)
					roll(now)
				end
			end))
			table.insert(state.links, StateService.Vine.OnServerEvent:Connect(function(player, what, index)
				if player:GetAttribute("LunchBy") then return end
				if now.jungle == state then
					ask(now, player, what, index)
				end
			end))
		end,
		step = function(now: any, clock: number)
			local state: State? = now.jungle
			if not state then
				return
			end
			state.quiet = 0
			local dt = math.clamp(clock - (state.last or clock), 0, 0.5)
			state.last = clock
			if not state.known then
				asleep(now)
			end
			trees(now)
			bridges(now)
			beasts(now, dt)
			downed(now)
			adrift(now, dt)
			plants(now) -- before the loot, so that nothing thrown to a plant counts as dropped in the air
			loot(now)
			parrots(now)
			plate(now)
			wade(now)
			for player in state.sent do
				if player.Parent == nil then
					state.sent[player] = nil
				end
			end
		end,
		unload = function(now: any)
			local state: State? = now.jungle
			if not state then
				return
			end
			for _, link in state.links do
				link:Disconnect()
			end
			CreatureService.Apart = nil
			for player in table.clone(state.riders) do
				off(now, player)
			end
			for i, plant in state.plants do
				free(now, i)
				spit(now, plant, false)
				if plant.gold then
					StorageService.Return(plant.gold, ground(now, now.map.plan.vale.plants[i].x, now.map.plan.vale.plants[i].z))
				end
			end
			for _, player in Players:GetPlayers() do
				for _, name in ATTRIBUTES do
					player:SetAttribute(name, nil)
				end
			end
			now.jungle = nil
		end,
	} }
end
