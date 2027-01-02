--!strict
-- What only one place does: lockers to hide in, bells that ring somewhere else, gates, paintings that are doors, rooms without gravity,
-- special offers. Numbers are in Places, spots come from Gadgets, the looks are in PlaceController. Moving walls are in ShiftService.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HallActs = require(script.Parent.Parent.HallActs)
local HotelActs = require(script.Parent.Parent.HotelActs)
local AirportActs = require(script.Parent.Parent.AirportActs)
local ArcticActs = require(script.Parent.Parent.ArcticActs)
local CandyActs = require(script.Parent.Parent.CandyActs)
local VolcanoActs = require(script.Parent.Parent.VolcanoActs)
local CruiseActs = require(script.Parent.Parent.CruiseActs)
local DeepActs = require(script.Parent.Parent.DeepActs)
local MoonActs = require(script.Parent.Parent.MoonActs)
local JungleActs = require(script.Parent.Parent.JungleActs)
local PoolActs = require(script.Parent.Parent.PoolActs)
local RideActs = require(script.Parent.Parent.RideActs)
local ZooActs = require(script.Parent.Parent.ZooActs)
local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local CastleActs = require(script.Parent.Parent.CastleActs)
local CreatureService = require(script.Parent.CreatureService)
local Currents = require(script.Parent.Parent.Currents)
local FarmActs = require(script.Parent.Parent.FarmActs)
local Floor = require(script.Parent.Parent.Floor)
local Gadgets = require(script.Parent.Parent.Backrooms.Gadgets)
local OpenActs = require(script.Parent.Parent.OpenActs)
local PlaceActs = require(script.Parent.Parent.PlaceActs)
local Places = require(ReplicatedStorage.Run.Places)
local Roads = require(ReplicatedStorage.Run.Roads)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local SmashService = require(script.Parent.SmashService)
local StateService = require(script.Parent.StateService)
local StorageService = require(script.Parent.StorageService)

local PlaceService = {}

PlaceService.Burn = nil :: ((Player, number) -> ())? -- what hurts for as long as somebody stands in it
PlaceService.Hit = nil :: ((Player, number, string, Vector3?) -> boolean)? -- set by ContractService, never deadly
PlaceService.Uphill = nil :: (((number, number) -> (number?, number?)) -> ())? -- set by ContractService: moves the thing to catch

PlaceService.Refloat = nil :: (((Vector3) -> (CFrame?, boolean?)) -> ())? -- set by ContractService: the same once it has been caught and put down

type Spot = { part: BasePart, at: Gadgets.Gadget, stand: CFrame, name: string, prompt: ProximityPrompt?, readyAt: number }
type Car = { mark: Configuration, paused: boolean?, lane: number, long: number, back: boolean, starts: number, nose: number, by: Player?, hit: { [any]: boolean }, crushed: number }
type Job = {
	row: Places.Place, reward: number, map: any, seed: number, spots: { Spot }, now: number, opened: number?, lasts: number?, lava: any?, moon: any?, nextAt: number, round: number, on: any?,
	hidden: { [Player]: { spot: number, since: number, seen: boolean } }, bill: number?, hotel: any?, airport: any?, gates: { [number]: Instance }, rings: { { spot: number, at: number } }, fires: { [number]: number }, water: any?, lanes: { Roads.Road }, cars: { Car }, random: Random,
}
type Act = { load: ((Job) -> ())?, step: ((Job, number) -> ())?, use: ((Job, number, Player) -> ())?, unload: ((Job) -> ())?, began: ((Job, number, Player) -> ())?, ended: ((Job, number, Player) -> ())?, action: string?, hold: number? }
local Stop = require(script.Parent.Parent.LunchClock)
local job: Job?
Stop.watch(function(inside)
	local caught = {}
	if job then
		for _, car in job.cars do
			local lane = job.lanes[car.lane]
			local x, z = Roads.at(lane, car.back, math.clamp(car.nose - car.long / 2, 0, lane.long))
			if inside(job.map.place(Vector3.new(x, 0, z)).Position) then
				car.paused = true
				table.insert(caught, car)
			end
		end
	end
	return function(dt)
		for _, car in caught do
			car.paused = nil
			car.starts += dt
			car.mark:SetAttribute("Starts", car.starts)
		end
	end
end)

local toMap = Floor.map

local function everybody(why: string, detail: any?)
	for _, player in Players:GetPlayers() do
		StateService.Tell(player, why, detail)
	end
end

local function away(at: { x: number, z: number }, x: number, z: number): number
	return math.sqrt((at.x - x) ^ 2 + (at.z - z) ^ 2)
end

-- Can be used again in a moment. Clients dim it until then.
local function rest(now: Job, index: number, seconds: number)
	local spot = now.spots[index]
	spot.readyAt = now.now + seconds
	spot.part:SetAttribute("Rest", workspace:GetServerTimeNow() + seconds)
	if spot.prompt then
		spot.prompt.Enabled = false
	end
end

local function stand(player: Player, at: CFrame)
	local character, root = player.Character, Body.root(player)
	if character and root then
		local humanoid = Body.humanoid(player)
		character:PivotTo(at * CFrame.new(0, (if humanoid then humanoid.HipHeight else 2) + root.Size.Y / 2, 0) * CFrame.Angles(0, math.pi, 0)) -- they look into the room
	end
end

local acts: { [string]: Act } = {}

-- School ----------------------------------------------------------------------------------------------------------

local function come(now: Job, player: Player, why: string?)
	local where = now.hidden[player]
	now.hidden[player] = nil
	player:SetAttribute("Hidden", nil)
	local root = Body.root(player)
	if where then
		local spot = now.spots[where.spot]
		rest(now, where.spot, now.row.rest)
		if spot.prompt then
			spot.prompt.ActionText = "Hide"
		end
		spot.part:SetAttribute("Taken", nil)
		if root then
			root.Anchored = false
			stand(player, spot.stand)
		end
	end
	if why then
		StateService.Tell(player, why)
	end
end

acts.Hides = {
	action = "Hide", hold = 0.15,
	use = function(now, index, player)
		local spot, root = now.spots[index], Body.root(player)
		if now.hidden[player] then
			if now.hidden[player].spot == index then
				come(now, player)
			end
			return
		end
		for _, other in now.hidden do
			if other.spot == index then
				return
			end
		end
		if not root or not spot.part.CanCollide then -- a wreck hides nobody
			return
		end
		local x, z = toMap(root.Position)
		now.hidden[player] = { spot = index, since = now.now, seen = CreatureService.Chased(player.UserId, x, z, now.row.near) }
		root.Anchored = true
		local inside = spot.stand * CFrame.new(0, 0, -4.4)
		stand(player, inside)
		spot.part:SetAttribute("Taken", player.UserId)
		player:SetAttribute("Hidden", index)
		if spot.prompt then
			spot.prompt.ActionText = "Get out"
		end
	end,
	step = function(now, clock)
		for player, where in now.hidden do
			local spot = now.spots[where.spot]
			if not Body.root(player) then
				come(now, player)
			elseif not spot.part.Parent or not spot.part.CanCollide then
				come(now, player, "Dragged")
			elseif where.seen and clock - where.since > now.row.drag then -- it watched you do it
				come(now, player)
				SmashService.Knock(spot.at.thing :: number, spot.at.outX, spot.at.outZ)
				if PlaceService.Hit then
					PlaceService.Hit(player, now.row.hurts, "Dragged", nil)
				end
			elseif clock - where.since > now.row.lasts then
				come(now, player, "Stuffy")
			end
		end
	end,
	unload = function(now)
		for player in table.clone(now.hidden) do
			come(now, player)
		end
	end,
}

-- Hospital --------------------------------------------------------------------------------------------------------

acts.Calls = {
	action = "Ring", hold = 0.1,
	use = function(now, index, player)
		local other = now.spots[index].at.pair :: number
		rest(now, index, now.row.rest)
		rest(now, other, now.row.rest)
		for i = 0, now.row.rings - 1 do
			table.insert(now.rings, { spot = other, at = now.now + i * now.row.every })
		end
		StateService.Tell(player, "Rang", now.spots[other].name)
	end,
	step = function(now, clock)
		for i = #now.rings, 1, -1 do
			local ring = now.rings[i]
			if clock >= ring.at then
				table.remove(now.rings, i)
				local spot = now.spots[ring.spot]
				spot.part:SetAttribute("Ring", (spot.part:GetAttribute("Ring") or 0) + 1)
				CreatureService.Noise("Clatter", spot.stand.Position, now.row.loud)
			end
		end
	end,
}

-- Prison ----------------------------------------------------------------------------------------------------------

local function gate(now: Job, shift: number, closed: boolean)
	local rect = now.map.plan.shifts[shift].wall
	if closed then
		now.gates[shift] = now.map.gate(now.map.folder, rect)
	elseif now.gates[shift] then
		now.gates[shift]:Destroy()
		now.gates[shift] = nil
	end
	SmashService.Wall(rect, closed)
	for _, spot in now.spots do
		if spot.at.shift == shift then
			spot.part:SetAttribute("Closed", closed)
			if spot.prompt then
				spot.prompt.ActionText = if closed then "Open gate" else now.row.shuts or "Drop gate"
			end
		end
	end
	if closed then
		CreatureService.Reroute()
	end
end

-- Opens a gate or drops it, by a lever or by itself. Gives false if somebody stands under it.
local function pull(now: Job, shift: number, player: Player?): boolean
	local rect = now.map.plan.shifts[shift].wall
	local function tell(why: string)
		if player then
			StateService.Tell(player, why)
		end
	end
	if not now.gates[shift] then
		local pet = CreatureService.Look() -- the thing to catch would be stuck in it
		if pet and math.abs(pet.x - rect.x) < rect.w / 2 + 2 and math.abs(pet.z - rect.z) < rect.d / 2 + 2 then
			tell("Blocked")
			return false
		end
		for _, other in Players:GetPlayers() do
			local root = Body.root(other)
			if root then
				local x, z = toMap(root.Position)
				if math.abs(x - rect.x) < rect.w / 2 + 1.6 and math.abs(z - rect.z) < rect.d / 2 + 1.6 then
					tell("Blocked")
					return false
				end
			end
		end
	end
	for i, spot in now.spots do
		if spot.at.shift == shift then
			rest(now, i, now.row.rest)
		end
	end
	local at = now.map.place(Vector3.new(rect.x, 3, rect.z)).Position
	CreatureService.Noise("Clatter", at, now.row.loud)
	if now.gates[shift] then
		gate(now, shift, false)
		return true
	end
	local long = math.max(rect.w, rect.d) / 2
	local under = false
	for _, beast in CreatureService.Hunters() do
		local along, across = if rect.w > rect.d then beast.x - rect.x else beast.z - rect.z, if rect.w > rect.d then beast.z - rect.z else beast.x - rect.x
		under = under or (math.abs(along) < long + 2 and math.abs(across) < now.row.stun)
	end
	if under then -- it lands on something and stays up
		CreatureService.Trip(rect.x, rect.z, long + 4)
		now.map.folder:SetAttribute("Jam", at)
		now.map.folder:SetAttribute("Jams", (now.map.folder:GetAttribute("Jams") or 0) + 1)
		tell("Jammed")
	else
		gate(now, shift, true)
	end
	return true
end

acts.Gates = {
	action = "Drop gate", hold = 0.1,
	load = function(now)
		local order = {}
		for i in now.map.plan.shifts do
			order[i] = i
		end
		now.random:Shuffle(order)
		for i, shift in order do -- some are down already
			if i <= math.floor(#order * 0.4 + 0.5) then
				gate(now, shift, true)
			end
		end
	end,
	use = function(now, index, player)
		pull(now, now.spots[index].at.shift :: number, player)
	end,
}

local function refloat(way: (Vector3) -> (CFrame?, boolean?)) -- the thing to catch, once somebody has put it down
	if PlaceService.Refloat then
		PlaceService.Refloat(way)
	end
end

-- Forest ----------------------------------------------------------------------------------------------------------

local function warm(now: Job) -- where nothing that hunts may go
	local list = {}
	for index in now.fires do
		local thing = now.map.plan.things[now.spots[index].at.thing]
		table.insert(list, { x = thing.x, z = thing.z, wide = now.row.wide })
	end
	CreatureService.Wards = list
end

-- Water slows whoever is in it, on two legs or on four.
local function soak(now: Job)
	CreatureService.Drag = function(x: number, z: number): number
		return if now.map.plan.wading(x, z) then now.row.wade else 1
	end
end

local function wade(now: Job)
	for _, player in Players:GetPlayers() do
		local root, humanoid = Body.root(player), Body.humanoid(player)
		local slow: number? = nil
		if root and humanoid then
			local x, z = toMap(root.Position)
			local feet = root.Position.Y - humanoid.HipHeight - root.Size.Y / 2
			if now.map.plan.wading(x, z) and feet < CapsuleService.Threshold.Y then
				slow = now.row.wade
			end
		end
		if player:GetAttribute("Wade") ~= slow then
			player:SetAttribute("Wade", slow)
		end
		Currents.person(now, player, slow ~= nil)
	end
end

local function dry()
	CreatureService.Drag = nil
	for _, player in Players:GetPlayers() do
		player:SetAttribute("Wade", nil)
	end
	Currents.clear()
end

acts.Fires = {
	load = function(now)
		now.water = Currents.new()
		soak(now)
	end,
	action = "Light fire", hold = 0.6,
	use = function(now, index, player)
		now.fires[index] = now.now + now.row.lasts
		rest(now, index, now.row.lasts + now.row.rest)
		now.spots[index].part:SetAttribute("Burns", workspace:GetServerTimeNow() + now.row.lasts)
		warm(now)
		StateService.Tell(player, "Lit")
	end,
	step = function(now, clock)
		wade(now)
		Currents.step(now, now.water, clock, { refloat = refloat })
		for index, over in now.fires do
			if clock >= over then
				now.fires[index] = nil
				warm(now)
			end
		end
	end,
	unload = function()
		CreatureService.Wards = {}
		dry()
	end,
}

-- City ------------------------------------------------------------------------------------------------------------

local RIDES = { "CityVan", "CityTaxi", "CityBus", "CityTaxi" }

-- A point on the road, which lies lower than the pavement and goes on in the tunnels.
local function onRoad(now: Job, x: number, z: number): Vector3
	local flat = now.map.place(Vector3.new(x, -0.1, z)).Position
	return Vector3.new(flat.X, now.map.place(Vector3.new(now.lanes[1].x0, -0.1, 20)).Position.Y, flat.Z)
end

-- It cannot brake and it does not want to. back: from the second tunnel to the first one.
local function drive(now: Job, index: number, back: boolean, wait: number, kind: string, by: Player?)
	local lane = now.lanes[index]
	local a, b = onRoad(now, lane.x0, lane.z0), onRoad(now, lane.x1, lane.z1)
	local starts = workspace:GetServerTimeNow() + wait
	local mark = Instance.new("Configuration")
	mark.Name = "Car"
	mark:SetAttribute("Kind", kind)
	mark:SetAttribute("Lane", index)
	mark:SetAttribute("Back", back)
	mark:SetAttribute("Round", Roads.round(lane, back))
	mark:SetAttribute("From", if back then b else a)
	mark:SetAttribute("To", if back then a else b)
	mark:SetAttribute("Starts", starts)
	mark:SetAttribute("Speed", now.row.speed)
	mark.Parent = now.map.folder
	table.insert(now.cars, { mark = mark, lane = index, long = Roads.Long[kind], back = back, starts = starts, nose = 0, by = by, hit = {}, crushed = 0 })
	CreatureService.Noise("Clatter", if back then b else a, now.row.loud) -- it honks, and everything hears that
end

local function busy(now: Job, index: number): boolean
	for _, car in now.cars do
		if car.lane == index then
			return true
		end
	end
	return false
end

-- Would it meet another car where two streets cross?
local function clash(now: Job, index: number, back: boolean, wait: number): boolean
	local mine, starts = now.lanes[index], workspace:GetServerTimeNow() + wait
	for _, car in now.cars do
		local other = now.lanes[car.lane]
		if other.dx ~= mine.dx then
			local x, z = if mine.dx == 0 then mine.x0 else other.x0, if mine.dx == 0 then other.z0 else mine.z0
			local far = if mine.dx == 0 then math.abs(z - (if back then mine.z1 else mine.z0)) else math.abs(x - (if back then mine.x1 else mine.x0))
			local theirs = if other.dx == 0 then math.abs(z - (if car.back then other.z1 else other.z0)) else math.abs(x - (if car.back then other.x1 else other.x0))
			if math.abs(starts + far / now.row.speed - car.starts - theirs / now.row.speed) * now.row.speed < Roads.Apart then
				return true
			end
		end
	end
	return false
end

-- Mostly a road that somebody is close to. Traffic nobody sees is a waste of petrol.
local function road(now: Job): number?
	local list = {}
	for _, player in Players:GetPlayers() do
		local root = Body.root(player)
		local x, z = 0, -1000
		if root then
			x, z = toMap(root.Position)
		end
		for i, lane in now.lanes do
			local along = math.clamp((x - lane.x0) * lane.dx + (z - lane.z0) * lane.dz, 0, lane.long)
			if not busy(now, i) and away({ x = lane.x0 + lane.dx * along, z = lane.z0 + lane.dz * along }, x, z) < now.row.near then
				table.insert(list, i)
			end
		end
	end
	if #list == 0 or now.random:NextNumber() < 0.25 then
		local any = now.random:NextInteger(1, math.max(1, #now.lanes))
		return if now.lanes[any] and not busy(now, any) then any else nil
	end
	return list[now.random:NextInteger(1, #list)]
end

acts.Traffic = {
	action = "Call a taxi", hold = 0.15,
	load = function(now)
		now.lanes = now.map.plan.town.roads
	end,
	use = function(now, index, player)
		local home = now.spots[index].part.Parent
		if not home or home:GetAttribute("Broken") then -- nobody answers from a wreck
			return
		end
		local spot = now.spots[index].at
		if busy(now, spot.lane :: number) then
			return -- something is coming already
		end
		for i, other in now.spots do
			if other.at.lane == spot.lane then
				rest(now, i, now.row.rest)
			end
		end
		local wait = now.row.quick -- it lets the others pass first
		while clash(now, spot.lane :: number, spot.last == true, wait) and wait < now.row.quick + 3 do
			wait += 0.3
		end
		drive(now, spot.lane :: number, spot.last == true, wait, "CityTaxi", player)
		StateService.Tell(player, "Cab")
	end,
	step = function(now, clock)
		if now.nextAt == 0 then
			now.nextAt = (now.opened :: number) + now.row.first
		end
		if clock >= now.nextAt and #now.lanes > 0 then
			local index, back = road(now), now.random:NextInteger(0, 1) == 1
			if index and clash(now, index, back, now.row.warn) then
				now.nextAt = clock + 1
			else
				now.nextAt = clock + now.row.every * now.random:NextNumber(0.75, 1.25)
				if index then
					drive(now, index, back, now.row.warn, RIDES[now.random:NextInteger(1, #RIDES)])
				end
			end
		end
		local time = workspace:GetServerTimeNow()
		for i = #now.cars, 1, -1 do
			local car = now.cars[i]
			if car.paused then continue end
			local lane, nose = now.lanes[car.lane], (time - car.starts) * now.row.speed
			if nose <= 0 then
				continue
			end
			local tail = math.max(0, car.nose - car.long)
			nose = math.min(nose, lane.long + car.long)
			local way = (now.map.place(Vector3.new(lane.dx, 0, lane.dz)).Position - now.map.place(Vector3.zero).Position) * (if car.back then -1 else 1)
			for _, player in Players:GetPlayers() do
				local root = Body.root(player)
				if root and not car.hit[player] and root.Position.Y - Floor.at(root.Position) < 8 then
					local x, z = toMap(root.Position)
					if Roads.meets(lane, car.back, x, z, tail, math.min(nose, lane.long), 0.8) then
						car.hit[player] = true
						if PlaceService.Hit then
							PlaceService.Hit(player, now.row.hurts, "RunOver", way)
						end
					end
				end
			end
			for n, beast in CreatureService.Hunters() do
				if not car.hit[n] and Roads.meets(lane, car.back, beast.x, beast.z, tail, math.min(nose, lane.long), 2.5) then
					car.hit[n] = true
					if CreatureService.Trip(beast.x, beast.z, 2, now.row.stun) then
						now.map.folder:SetAttribute("Bump", now.map.place(Vector3.new(beast.x, 3, beast.z)).Position)
						now.map.folder:SetAttribute("Bumps", (now.map.folder:GetAttribute("Bumps") or 0) + 1)
						if car.by and car.by.Parent then
							StateService.Tell(car.by, "Fare")
						end
					end
				end
			end
			while car.crushed < math.min(nose, lane.long) do -- whatever was parked there
				local x, z = Roads.at(lane, car.back, car.crushed)
				SmashService.Crush(x, z, Roads.Half)
				car.crushed += 3
			end
			car.nose = nose
			if nose >= lane.long + car.long then
				car.mark:Destroy()
				table.remove(now.cars, i)
			end
		end
	end,
}

-- Mansion ---------------------------------------------------------------------------------------------------------

acts.Passages = {
	action = "Climb in", hold = 0.35,
	use = function(now, index, player)
		local other = now.spots[index].at.pair :: number
		rest(now, index, now.row.rest)
		rest(now, other, now.row.rest)
		player:SetAttribute("Dip", workspace:GetServerTimeNow()) -- their screen goes dark for a moment
		task.delay(0.28, function()
			if job == now and Body.root(player) then
				stand(player, now.spots[other].stand)
				now.spots[other].part:SetAttribute("Ring", (now.spots[other].part:GetAttribute("Ring") or 0) + 1)
			end
		end)
	end,
	step = function(now, clock)
		if clock < now.nextAt then
			return
		end
		now.nextAt = clock + 0.5
		local beasts = CreatureService.Hunters()
		for _, spot in now.spots do -- the eyes know what waits on the other side
			local other, danger = now.spots[spot.at.pair :: number].at, false
			for _, beast in beasts do
				danger = danger or away(beast, other.x, other.z) < now.row.warns
			end
			if (spot.part:GetAttribute("Danger") == true) ~= danger then
				spot.part:SetAttribute("Danger", danger)
			end
		end
	end,
}

-- Space station ---------------------------------------------------------------------------------------------------

local function weightless(now: Job, state: string?)
	local set = {}
	for _, id in now.on or {} do
		now.map.rooms[id]:SetAttribute("Gravity", state)
		set[id] = state == "Off"
	end
	CreatureService.Drag = if state == "Off" then function(x: number, z: number): number
		for id in set do
			local box = now.map.plan.rooms[id].box
			if math.abs(x - box.x) < box.w / 2 and math.abs(z - box.z) < box.d / 2 then
				return now.row.drag
			end
		end
		return 1
	end else nil
end

acts.Weightless = {
	step = function(now, clock)
		local row, since = now.row, clock - (now.opened :: number) - now.row.first
		if since < 0 then
			return
		end
		local round, into = math.floor(since / row.every), since % row.every
		local want = if into < row.warn then "Warn" elseif into < row.warn + row.lasts then "Off" else nil
		if round ~= now.round then
			weightless(now, nil)
			now.round, now.on = round, Gadgets.weightless(now.map.plan, now.seed, round, row.share)
			now.map.folder:SetAttribute("GravityState", nil)
		end
		if now.map.folder:GetAttribute("GravityState") ~= want then
			now.map.folder:SetAttribute("GravityState", want)
			weightless(now, want)
		end
	end,
	unload = function()
		CreatureService.Drag = nil
	end,
}

-- Supermarket -----------------------------------------------------------------------------------------------------

acts.Offers = {
	step = function(now, clock)
		local row = now.row
		if now.on and clock > now.nextAt - row.every + row.lasts then
			StorageService.Offer(now.on, 1 / row.times, false)
			now.on = nil
			now.map.folder:SetAttribute("Offer", nil)
		end
		if now.nextAt == 0 then
			now.nextAt = (now.opened :: number) + row.first
		end
		if clock >= now.nextAt then
			now.nextAt = clock + row.every
			local kinds = StorageService.Kinds() -- what still lies about, most of it first
			local kind = kinds[now.random:NextInteger(1, math.max(1, math.min(4, #kinds)))]
			if kind then
				now.on = kind
				StorageService.Offer(kind, row.times, true)
				now.map.folder:SetAttribute("Offer", kind)
				everybody("Offer", RunConfig.Loot[kind].name)
			end
		end
	end,
}

-- -----------------------------------------------------------------------------------------------------------------

local tools = {
	toMap = toMap, everybody = everybody, rest = rest, pull = pull, gate = gate, soak = soak, wade = wade, dry = dry,
	hit = function(player: Player, hurts: number, why: string): boolean
		return PlaceService.Hit ~= nil and PlaceService.Hit(player, hurts, why, nil)
	end,
	burn = function(player: Player, hurts: number)
		if PlaceService.Burn then
			PlaceService.Burn(player, hurts)
		end
	end,
	uphill = function(way: (number, number) -> (number?, number?))
		if PlaceService.Uphill then
			PlaceService.Uphill(way)
		end
	end,
	refloat = refloat,
}
for _, more in { PlaceActs, OpenActs, FarmActs, CastleActs, ArcticActs, HotelActs, CandyActs, VolcanoActs, DeepActs, MoonActs, AirportActs, JungleActs, PoolActs, ZooActs, CruiseActs, RideActs } do
	for only, act in more(tools) do
		acts[only] = act
	end
end

function PlaceService.Unload()
	HallActs.unload()
	local now = job
	job = nil
	if now then
		local act = acts[now.row.only]
		if act and act.unload then
			act.unload(now)
		end
	end
end

-- After SmashService and CreatureService. id: a row in Places. reward: what loot is worth at this depth.
function PlaceService.Load(map: any, id: string, seed: number, reward: number)
	PlaceService.Unload()
	local row = Places.List[id]
	local act = row and acts[row.only]
	if not act then
		return
	end
	local new: Job = { row = row, reward = reward, map = map, seed = seed, spots = {}, now = 0, nextAt = 0, round = -1, hidden = {}, gates = {}, rings = {}, fires = {}, lanes = {}, cars = {}, random = Random.new(seed + 57) }
	for i, one in map.gadgets or {} do
		local spot: Spot = { part = one.part, at = one.at, stand = one.stand, name = one.name, readyAt = 0 }
		if act.use then
			local use = act.use
			local prompt = Instance.new("ProximityPrompt")
			prompt.Name, prompt.ActionText, prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = "Gadget", act.action or "Use", act.hold or 0, 7, false
			local hook = Instance.new("Attachment") -- in front of it, so it can be seen from inside a locker, too
			hook.Name, hook.Parent = "Hook", one.part
			hook.WorldPosition = (one.stand * CFrame.new(0, 4, -0.8)).Position
			prompt.Parent = hook
			prompt.Triggered:Connect(function(player)
				local now = job
				local mine = now and now.hidden[player]
				if player:GetAttribute("LunchBy") or player:GetAttribute("Swallowed") or player:GetAttribute("Frozen") or player:GetAttribute("Flight") or player:GetAttribute("Whirled") or player:GetAttribute("Turtle") then
					return -- no hands free
				end
				if now == new and new.opened and (mine or (new.now >= spot.readyAt and Body.near(player, hook.WorldPosition, 12))) then
					use(new, i, player)
				end
			end)
			for signal, tell in { [prompt.PromptButtonHoldBegan] = act.began, [prompt.PromptButtonHoldEnded] = act.ended } :: { [any]: any } do
				signal:Connect(function(player)
					if job == new then
						tell(new, i, player)
					end
				end)
			end
			spot.prompt = prompt
		end
		new.spots[i] = spot
	end
	job = new
	if act.load then
		act.load(new)
	end
	HallActs.load(map, tools) -- a tall hall has a rule of its own on top
end

function PlaceService.Open(now: number, lasts: number?)
	HallActs.open(now)
	if job then
		job.now, job.opened, job.lasts = now, now, lasts
	end
end

function PlaceService.Step(clock: number)
	local now = job
	if not now or not now.opened then
		return
	end
	now.now = clock
	HallActs.step(clock)
	for _, spot in now.spots do
		if spot.prompt and not spot.prompt.Enabled and clock >= spot.readyAt then
			spot.prompt.Enabled = true
		end
	end
	local act = acts[now.row.only]
	if act.step then
		act.step(now, clock)
	end
end

-- Run cash the crew has spent on this map.
function PlaceService.Bill(): number
	return if job then job.bill or 0 else 0
end

function PlaceService.Look(): any -- for tests
	return job and { job = job, use = function(index: number, player: Player)
		local act = acts[(job :: Job).row.only]
		if act.use then
			act.use(job :: Job, index, player)
		end
	end }
end

function PlaceService.Start()
	Players.PlayerRemoving:Connect(function(player)
		HallActs.remove(player)
		if job and job.hidden[player] then
			come(job, player)
		end
	end)
end

return PlaceService
