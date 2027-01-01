--!strict
-- What the zoo does: gates that catch hunters, buckets and what the animals do for them, the little train, the aviary, the lookout and the
-- treasure behind two levers. The rules are in shared/Zoo, what stands where comes from Open/Park and Maps/ZooBuild. Everything is decided
-- here. ZooController draws it, most of it from a time and nothing else. PlaceService runs this.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Body = require(script.Parent.Body)
local CapsuleService = require(script.Parent.Services.CapsuleService)
local CreatureService = require(script.Parent.Services.CreatureService)
local Finds = require(ReplicatedStorage.Run.Finds)
local FindService = require(script.Parent.Services.FindService)
local Hunter = require(script.Parent.Creatures.Hunter)
local Ledger = require(script.Parent.Ledger)
local LootArt = require(ReplicatedStorage.Run.LootArt)
local Park = require(script.Parent.Open.Park)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local SmashService = require(script.Parent.Services.SmashService)
local StateService = require(script.Parent.Services.StateService)
local StorageService = require(script.Parent.Services.StorageService)
local Zoo = require(ReplicatedStorage.Run.Zoo)

local BEAT = 1 / 15 -- what rides does so this often, clients make it smooth
local LATE = 0.5 -- no step from the contract for so long: it is over
local LAST = 1e6 -- seconds, for a lever that nobody needs any more
local GIANT = 9 -- who needs this much room to every side is not impressed by a train
local ATTRIBUTES = { "Ride", "Wade", "Bucket", "Unseen" }
local STAYS = { Parcel = true, Mug = true, Cash = true } -- no monkey takes what a task needs

type Rider = { player: Player, since: number, off: number? } -- off: how far the train has gone when its nose lets go
type Push = { off: number, body: number }
type Bucket = { food: string, part: BasePart? }
type Stroll = { from: number, starts: number, count: number }
type State = {
	time: number, quiet: number, wait: number, links: { RBXScriptConnection }, starts: number?, foot: { [number]: number }, paws: { [number]: number },
	moving: { [number]: { at: number, by: Player? } }, caged: { [any]: { yard: number, till: number, again: boolean } }, knows: { [any]: { [number]: boolean } }, torn: { [number]: boolean },
	buckets: { [Player]: Bucket }, hung: { [number]: BasePart }, holding: { [number]: { by: Player, since: number } }, open: boolean,
	fed: { [number]: number }, emptied: boolean, brought: number, wards: { any }, march: { from: number, starts: number }?, strolls: { [number]: Stroll }, roared: boolean, heard: number,
	riders: { [number]: Rider }, pushed: { [any]: Push }, whistled: number, rise: number?, stood: number, climbers: { [number]: Player },
	up: { [Player]: { since: number, seen: number } }, still: { [Player]: { x: number, z: number, since: number } }, unseen: { [Player]: string },
	flown: number, parrots: number, stole: number, tower: number?, cage: number?,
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

	local function high(position: Vector3): number -- over the ground, which is level wherever this matters
		return position.Y - CapsuleService.Threshold.Y
	end

	-- Where somebody is: map space, and how high their feet are.
	local function feet(player: Player): (BasePart?, Humanoid?, number, number, number)
		local root, humanoid = Body.root(player), Body.humanoid(player)
		if not root or not humanoid then
			return nil, nil, 0, 0, 0
		end
		local x, z = toMap(root.Position)
		return root, humanoid, x, z, high(root.Position) - humanoid.HipHeight - root.Size.Y / 2
	end

	local function full(player: Player): boolean -- something heavy takes both arms
		return player:GetAttribute("Carrying") ~= nil or Ledger.heavy(StorageService.Ledger(), player.UserId) ~= nil
	end

	local function put(player: Player, at: Vector3) -- at: where their feet go
		local character, root, humanoid = player.Character, Body.root(player), Body.humanoid(player)
		if character and root and humanoid then
			Body.unseat(character)
			character:PivotTo(CFrame.new(at + Vector3.yAxis * (humanoid.HipHeight + root.Size.Y / 2 + 0.3)) * root.CFrame.Rotation)
		end
	end

	local function world(now: any, yard: Zoo.Yard, u: number, v: number, y: number): Vector3
		local x, z = Zoo.spot(yard, u, v)
		return now.map.zoo.at(x, y, z).Position
	end

	local function kindOf(now: any, kind: string): (Zoo.Yard, number)
		for i, yard in now.map.plan.zoo.yards do
			if yard.kind == kind then
				return yard, i
			end
		end
		error(`no {kind} in this zoo`)
	end

	local function active(now: any, number: number): boolean -- have they been fed, and not so long ago?
		return (now.zoo.fed[number] or 0) > now.zoo.time
	end

	local function gifts(now: any, rank: number, count: number, at: (number) -> Vector3)
		for i, kind in Finds.gifts({ place = "Zoo", rank = rank, gifts = count } :: any, now.random, if RunService:IsStudio() then nil else LootArt.ready) do
			local item = StorageService.Spawn(kind, math.floor(RunConfig.Loot[kind].value * now.reward + 0.5), CFrame.new(at(i)), nil, true)
			StorageService.Return(item.id, at(i))
		end
	end

	-- A free spot beside the track, on the side of the middle if there is one.
	local function beside(now: any, x: number, z: number, body: number): (number, number)
		local ring, layout = now.map.plan.zoo.track, now.map.layout
		local s = Zoo.nearest(ring, x, z)
		local cells = if body > 2 then now.zoo.paws else now.zoo.foot
		for along = 0, 24, 4 do
			for _, back in { s - along, s + along } do
				local tx, tz, dx, dz = Zoo.along(ring, back)
				for _, far in { 5.5 + body, 8 + body, 12 + body } do
					for _, side in { ring.way, -ring.way } do
						local px, pz = tx - dz * side * far, tz + dx * side * far
						if cells[math.round(pz / layout.Step) * layout.Side + math.round((px + layout.Half) / layout.Step) + 1] then
							return px, pz
						end
					end
				end
			end
		end
		return x, z
	end

	-- Gates ------------------------------------------------------------------------------------------------------

	local function spots(now: any, number: number, act: (number, any) -> ())
		for i, spot in now.spots do
			if spot.at.yard == number then
				act(i, spot)
			end
		end
	end

	-- Starts to open or shut one. It takes two seconds, and everybody hears it from the first moment.
	local function swing(now: any, number: number, player: Player?)
		local state: State, yard = now.zoo, now.map.plan.zoo.yards[number]
		if state.moving[number] or state.torn[number] or not yard.shift or (now.zoo.open and yard.kind == "Vault") then
			return
		end
		state.moving[number] = { at = state.time + Zoo.Moves, by = player }
		spots(now, number, function(i, spot)
			if spot.at.shift then
				tools.rest(now, i, Zoo.Moves + Zoo.Waits)
			end
		end)
		now.map.zoo.yards[number]:SetAttribute("Moves", workspace:GetServerTimeNow())
		CreatureService.Noise("Clatter", world(now, yard, yard.off * yard.side, 0, 3), now.row.loud)
	end

	local function shows(now: any, number: number) -- what clients see of it
		local shift = now.map.plan.zoo.yards[number].shift
		set(now.map.zoo.yards[number], "Closed", shift ~= nil and now.gates[shift] ~= nil)
	end

	-- Whoever hunts and stands in there now has a problem for a while.
	local function cage(now: any, number: number)
		local state: State, yard = now.zoo, now.map.plan.zoo.yards[number]
		for _, beast in CreatureService.Hunters() do
			if not beast.walls and not beast.under and not state.caged[beast.hunter] and Zoo.inside(yard, beast.x, beast.z, -1) then
				local knows = state.knows[beast.hunter] or {}
				state.knows[beast.hunter] = knows
				state.caged[beast.hunter] = { yard = number, till = state.time + (if knows[number] then Zoo.Again else Zoo.Caged), again = knows[number] == true }
				tools.everybody(if knows[number] then "ZooAgain" else "ZooCaged")
				knows[number] = true
			end
		end
	end

	local function gates(now: any)
		local state: State = now.zoo
		for number, move in table.clone(state.moving) do
			if state.time < move.at then
				continue
			end
			local shift = now.map.plan.zoo.yards[number].shift :: number
			if tools.pull(now, shift, if state.time >= move.at + Zoo.Waits then move.by else nil) then
				state.moving[number] = nil
				if now.gates[shift] then
					cage(now, number)
				end
			elseif state.time >= move.at + Zoo.Waits then -- somebody still stands in it, so it stays as it was
				state.moving[number] = nil
			end
			if not state.moving[number] then
				shows(now, number)
				now.map.zoo.yards[number]:SetAttribute("Moves", nil)
			end
		end
		local there: { [any]: any } = {}
		for _, beast in CreatureService.Hunters() do
			there[beast.hunter] = beast
		end
		for hunter, one in table.clone(state.caged) do
			local shift = now.map.plan.zoo.yards[one.yard].shift :: number
			local note = now.map.zoo.yards[one.yard]
			if not there[hunter] or not now.gates[shift] then -- somebody let it out
				state.caged[hunter] = nil
				set(note, "Shakes", nil)
			elseif state.time >= one.till then -- it has shaken the bars until they gave way
				state.caged[hunter] = nil
				set(note, "Shakes", nil)
				if not state.moving[one.yard] then
					tools.pull(now, shift, nil)
					shows(now, one.yard)
				end
				if not one.again then
					Hunter.anger(hunter.mind, Zoo.Anger.warn, Zoo.Anger.pace)
				end
			else
				set(note, "Shakes", true)
				CreatureService.Stick(hunter, 0.6)
			end
		end
	end

	-- A gate that something strong runs into is gone for good, and who lives behind it goes for a walk.
	local function breaks(now: any)
		local state: State, plan = now.zoo, now.map.plan
		for number, yard in plan.zoo.yards do
			if not yard.shift or not now.gates[yard.shift] or yard.kind == "Vault" then
				continue
			end
			local rect = plan.shifts[yard.shift].wall
			for _, beast in CreatureService.Hunters() do
				if beast.walls or beast.under or state.caged[beast.hunter] then
					continue
				end
				local far = math.max(math.abs(beast.x - rect.x) - rect.w / 2, math.abs(beast.z - rect.z) - rect.d / 2) - (beast.body or 3)
				if (beast.power >= Zoo.Breaks and beast.charging and far < 3) or (beast.power > Zoo.Breaks and far < 1.5) then
					state.torn[number], state.moving[number] = true, nil
					tools.gate(now, yard.shift, false)
					local note = now.map.zoo.yards[number]
					note:SetAttribute("Torn", true)
					note:SetAttribute("Moves", nil)
					shows(now, number)
					spots(now, number, function(i, spot)
						if spot.at.shift then
							tools.rest(now, i, LAST)
						end
					end)
					CreatureService.Noise("Clatter", world(now, yard, yard.off * yard.side, 0, 3), 150)
					tools.everybody("ZooTorn")
					if Zoo.Strolls[yard.kind] then
						local x, z = Zoo.spot(yard, yard.off * yard.side, -8)
						local from = Zoo.nearest(plan.zoo.march, x, z)
						state.strolls[number] = { from = from, starts = workspace:GetServerTimeNow(), count = 4 }
						note:SetAttribute("StrollFrom", from)
						note:SetAttribute("StrollAt", state.strolls[number].starts)
					end
					break
				end
			end
		end
	end

	-- Buckets ----------------------------------------------------------------------------------------------------

	local function drop(now: any, player: Player)
		local mine = now.zoo.buckets[player]
		now.zoo.buckets[player] = nil
		if mine then
			player:SetAttribute("Bucket", nil)
			if mine.part then
				mine.part:Destroy()
			end
		end
	end

	local function take(now: any, index: number, player: Player)
		local state: State, food = now.zoo, now.spots[index].at.food :: string
		local root = Body.root(player)
		if not root then
			return
		elseif full(player) or StorageService.Held(player) then
			StateService.Tell(player, "ZooHands")
			return
		end
		drop(now, player)
		local part = now.map.zoo.bucket(food)
		part.CFrame = root.CFrame * CFrame.new(0, -0.4, -1.9)
		for _, item in { part, table.unpack(part:GetDescendants()) } :: { any } do
			if item:IsA("BasePart") then
				item.Massless, item.Anchored = true, false
			end
		end
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1, weld.Parent = root, part, part
		part.Parent = root.Parent
		state.buckets[player] = { food = food, part = part }
		player:SetAttribute("Bucket", food)
		StateService.Tell(player, "ZooBucket" .. food)
	end

	local function feed(now: any, index: number, player: Player)
		local state: State, number = now.zoo, now.spots[index].at.yard :: number
		local kind: string = now.map.plan.zoo.yards[number].kind
		local mine = state.buckets[player]
		if state.strolls[number] then
			StateService.Tell(player, "ZooAway")
			return
		elseif not mine then
			StateService.Tell(player, "ZooHungry")
			return
		elseif mine.food ~= Zoo.Likes[kind] then
			StateService.Tell(player, "ZooWrong")
			return
		elseif active(now, number) then
			StateService.Tell(player, "ZooFull")
			return
		end
		drop(now, player)
		state.fed[number] = state.time + Zoo.Lasts
		local note = now.map.zoo.yards[number]
		note:SetAttribute("Fed", workspace:GetServerTimeNow() + Zoo.Lasts)
		tools.everybody("Zoo" .. kind)
		local yard = now.map.plan.zoo.yards[number]
		if kind == "Hippo" then
			now.map.zoo.mouth.CanCollide = false
			if not state.emptied then -- what visitors dropped lies in there once
				state.emptied = true
				gifts(now, 3, now.random:NextInteger(Zoo.Gifts[1], Zoo.Gifts[2]), function(i)
					return world(now, yard, (i - 2.5) * 2.2, Zoo.Mouth.v - 1 + i % 2 * 2, 0.9)
				end)
			end
		elseif kind == "Penguins" then
			if now.gates[yard.shift] then
				swing(now, number, nil)
			end
			local x, z = Zoo.spot(yard, yard.off * yard.side, -8)
			state.march = { from = Zoo.nearest(now.map.plan.zoo.march, x, z), starts = workspace:GetServerTimeNow() }
			now.map.zoo.folder:SetAttribute("MarchFrom", state.march.from)
			now.map.zoo.folder:SetAttribute("MarchAt", state.march.starts)
		elseif kind == "Monkeys" and state.brought < Zoo.Monkey.most then
			state.brought += 1
			local spot = now.spots[index]
			gifts(now, 2, 1, function()
				return now.map.zoo.at(spot.at.x + spot.at.outX * 4, 0, spot.at.z + spot.at.outZ * 4).Position
			end)
		end
	end

	-- What the animals do ------------------------------------------------------------------------------------------

	local function hippo(now: any)
		local state: State = now.zoo
		local yard, number = kindOf(now, "Hippo")
		local note, open = now.map.zoo.yards[number], active(now, number)
		if note:GetAttribute("Open") and not open then
			local out = world(now, yard, 0, Zoo.Mouth.v - 8, 0)
			local function inside(x: number, z: number): boolean
				local u, v = Zoo.locally(yard, x, z)
				return math.abs(u) < Zoo.Mouth.wide / 2 + 0.5 and math.abs(v - Zoo.Mouth.v) < Zoo.Mouth.deep / 2 + 0.5
			end
			for _, player in Players:GetPlayers() do
				local root, _, x, z, low = feet(player)
				if root and low < Zoo.Mouth.high and inside(x, z) then
					put(player, out)
					StateService.Tell(player, "ZooSpat")
				end
			end
			for i, item in StorageService.Lying() do
				if inside(toMap(item.position)) and high(item.position) < Zoo.Mouth.high then
					StorageService.Return(item.id, out + Vector3.new(i % 3 - 1, 0, i % 2) * 1.6)
				end
			end
			now.map.zoo.mouth.CanCollide = true
			state.fed[number] = nil
		end
		set(note, "Open", if open then true else nil)
	end

	local function meerkats(now: any)
		local yard, number = kindOf(now, "Meerkats")
		local way: Vector3? = nil
		if active(now, number) then
			local best = math.huge
			for _, beast in CreatureService.Hunters() do
				local far = (beast.x - yard.x) ^ 2 + (beast.z - yard.z) ^ 2
				if far < best then
					best = far
					local flat = (now.map.zoo.at(beast.x, 0, beast.z).Position - now.map.zoo.at(yard.x, 0, yard.z).Position) * Vector3.new(1, 0, 1)
					way = if flat.Magnitude > 1 then flat.Unit else Vector3.zAxis -- only which way, never how far
				end
			end
		end
		local note = now.map.zoo.yards[number]
		local before = note:GetAttribute("Points") :: Vector3?
		if (before == nil) ~= (way == nil) or (before and way and before:Dot(way) < 0.995) then
			note:SetAttribute("Points", way)
		end
	end

	local function lion(now: any)
		local state: State = now.zoo
		local yard, number = kindOf(now, "Lion")
		if state.roared then
			return
		end
		local x, z = Zoo.spot(yard, Zoo.Stands.Lion[2][2], Zoo.Stands.Lion[2][3])
		local heard, last = CreatureService.Heard(x, z, Zoo.Snore, Zoo.Loud, state.heard)
		state.heard = last
		if heard and not active(now, number) then
			state.roared = true
			table.insert(state.wards, { x = x, z = z, wide = Zoo.Roar.reach, till = state.time + Zoo.Roar.lasts })
			now.map.zoo.yards[number]:SetAttribute("Roar", workspace:GetServerTimeNow())
			tools.everybody("ZooRoar")
		end
	end

	local function monkeys(now: any)
		local state: State = now.zoo
		local yard, number = kindOf(now, "Monkeys")
		if active(now, number) or state.time < state.stole or state.strolls[number] then
			return
		end
		local x0, z0 = Zoo.spot(yard, Zoo.Tyre.u, Zoo.Tyre.v)
		for _, player in Players:GetPlayers() do
			local root, _, x, z, low = feet(player)
			if not root or busy(player) or low > 6 or (x - x0) ^ 2 + (z - z0) ^ 2 > Zoo.Monkey.reach ^ 2 or not Zoo.inside(yard, x, z) then
				continue
			end
			local item = StorageService.Pockets(player.UserId, function(one)
				return not RunConfig.Loot[one.kind].heavy and not STAYS[one.kind] and string.sub(one.kind, 1, 6) ~= "Trophy" and string.sub(one.kind, 1, 4) ~= "Tool"
			end)[1]
			local id = item and StorageService.Pick(player, item.slot)
			if id then
				state.stole = state.time + Zoo.Monkey.rest
				local at = now.map.zoo.at(x0, Zoo.Tyre.high - 1, z0).Position
				StorageService.Return(id, at)
				set(now.map.zoo.yards[number], "Stole", (now.map.zoo.yards[number]:GetAttribute("Stole") or 0) + 1)
				StateService.Tell(player, "ZooStole")
				return
			end
		end
	end

	-- Penguins that march, and animals that stroll. wards: where no hunter goes.
	local function walks(now: any)
		local state: State, ring = now.zoo, now.map.plan.zoo.march
		for i = #CreatureService.Wards, 1, -1 do -- only our own, other things have theirs
			if (CreatureService.Wards[i] :: any).zoo then
				table.remove(CreatureService.Wards, i)
			end
		end
		for i = #state.wards, 1, -1 do
			local ward = state.wards[i]
			if state.time >= ward.till then
				table.remove(state.wards, i)
			else
				table.insert(CreatureService.Wards, { x = ward.x, z = ward.z, wide = ward.wide, zoo = true } :: any)
			end
		end
		local march = state.march
		if march then
			local since = workspace:GetServerTimeNow() - march.starts
			if since > Zoo.March.lasts then
				state.march = nil
				now.map.zoo.folder:SetAttribute("MarchAt", nil)
			else
				for n = 1, Zoo.March.count do
					local x, z = Zoo.marches(ring, march.from, since, n)
					table.insert(CreatureService.Wards, { x = x, z = z, wide = Zoo.March.wide, zoo = true } :: any)
				end
			end
		end
	end

	-- How quick anybody is at this spot: sprinklers and animals in the way.
	local function slow(now: any, x: number, z: number): number
		local state: State, park = now.zoo, now.map.plan.zoo
		local time = workspace:GetServerTimeNow() - (state.starts or 0)
		for i, one in park.sprinklers do
			if Zoo.sprays(time, i) and (x - one.x) ^ 2 + (z - one.z) ^ 2 < Zoo.Sprinkler.wide ^ 2 then
				return Zoo.Sprinkler.slow
			end
		end
		for _, walk in state.strolls do
			for n = 1, walk.count do
				local ax, az = Zoo.strolls(park.march, walk.from, workspace:GetServerTimeNow() - walk.starts, n)
				if (x - ax) ^ 2 + (z - az) ^ 2 < Zoo.Stroll.wide ^ 2 then
					return Zoo.Stroll.slow
				end
			end
		end
		return 1
	end

	-- Hiding in plain sight -------------------------------------------------------------------------------------------

	local function broken(thing: number?): boolean
		local list = SmashService.Broken()
		return thing ~= nil and list ~= nil and (list :: any)[thing] == true
	end

	local function hiding(now: any)
		local state: State, park = now.zoo, now.map.plan.zoo
		local pond, wet = kindOf(now, "Flamingos")
		local dark = kindOf(now, "Reptiles")
		for _, player in Players:GetPlayers() do
			local root, _, x, z, low = feet(player)
			local how: string? = nil
			if root and not busy(player) then
				local was = state.still[player]
				if not was or (x - was.x) ^ 2 + (z - was.z) ^ 2 > 0.6 ^ 2 or (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude > Zoo.Slow then
					was = { x = x, z = z, since = state.time }
					state.still[player] = was
				end
				local still = state.time - was.since
				local u, v = Zoo.locally(pond, x, z)
				if active(now, wet) and low < 3 and (u - Zoo.Pond.u) ^ 2 + (v - Zoo.Pond.v) ^ 2 < Zoo.Pond.wide ^ 2 and still >= Zoo.Still.Flamingos then
					how = "Flamingo"
				end
				u, v = Zoo.locally(dark, x, z)
				if math.abs(u) < 16 and v > 36.5 and v < 41 and low < 6 and still >= Zoo.Still.Reptiles then
					how = "Chameleon"
				end
				if state.time < state.flown and Zoo.caged(park, x, z) then
					how = "Parrots"
				end
			else
				state.still[player] = nil
			end
			if how and state.unseen[player] ~= how then
				StateService.Tell(player, "ZooHides" .. how)
			end
			state.unseen[player] = how
			set(player, "Unseen", how)
		end
	end

	local function parrots(now: any)
		local state: State, park = now.zoo, now.map.plan.zoo
		if state.time < state.parrots or broken(state.cage) then
			return
		end
		for _, player in Players:GetPlayers() do
			local root, _, x, z = feet(player)
			if root and Zoo.caged(park, x, z) and player:GetAttribute("Gait") ~= "Sneak" and (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude >= Zoo.Aviary.runs then
				state.flown, state.parrots = state.time + Zoo.Aviary.hide, state.time + Zoo.Aviary.rest
				now.map.zoo.folder:SetAttribute("Flown", workspace:GetServerTimeNow())
				CreatureService.Noise("Parrots", now.map.zoo.at(park.aviary.x, 4, park.aviary.z).Position, Zoo.Aviary.loud / Zoo.Aviary.echo, player.UserId) -- it echoes, too
				return
			end
		end
	end

	-- The lookout --------------------------------------------------------------------------------------------------------

	local function board(now: any) -- is somebody waiting on the head of the giraffe?
		local state: State = now.zoo
		local yard, number = kindOf(now, "Giraffes")
		if state.rise then
			return
		elseif not active(now, number) or broken(state.tower) then
			state.stood = state.time
			return
		end
		local list: { Player } = {}
		local x0, z0 = Zoo.spot(yard, Zoo.Head.from[1], Zoo.Head.from[2])
		for _, player in Players:GetPlayers() do
			local root, _, x, z, low = feet(player)
			if root and #list < 2 and low < 5 and not busy(player) and not player:GetAttribute("Carrying") and not player:GetAttribute("Ride") and (x - x0) ^ 2 + (z - z0) ^ 2 < (Zoo.Lift.wide / 2) ^ 2 then
				table.insert(list, player)
			end
		end
		if #list == 0 then
			state.stood = state.time
		elseif state.time - state.stood >= Zoo.Lift.wait then
			state.rise = state.time
			now.map.zoo.yards[number]:SetAttribute("Rise", workspace:GetServerTimeNow())
			for i, player in list do
				local humanoid, character = Body.humanoid(player), player.Character
				if humanoid and character then
					Body.unseat(character)
					state.climbers[i] = player
					player:SetAttribute("Ride", "Giraffe")
					now.map.zoo.head[i]:Sit(humanoid)
				end
			end
		end
	end

	local function lifts(now: any)
		local state: State = now.zoo
		if not state.rise then
			return
		end
		local yard, number = kindOf(now, "Giraffes")
		local since = state.time - state.rise
		local share = Zoo.rises(since)
		local u, v, y = Zoo.head(share or 0)
		for i, seat in now.map.zoo.head do
			local x, z = Zoo.spot(yard, u + (i - 1.5) * 1.8, v)
			seat.CFrame = now.map.zoo.at(x, y + 0.4, z) * CFrame.Angles(0, -Zoo.turn(yard) + math.pi, 0)
		end
		for i, player in table.clone(state.climbers) do
			if since >= Zoo.Lift.up or not Body.root(player) or busy(player) or broken(state.tower) then
				state.climbers[i] = nil
				player:SetAttribute("Ride", nil)
				if Body.root(player) and not busy(player) then
					put(player, if broken(state.tower) then world(now, yard, 0, 12, 0) else world(now, yard, -11 + i, 34, Zoo.Tower.high))
				end
			end
		end
		if not share then
			state.rise, state.stood = nil, state.time
			now.map.zoo.yards[number]:SetAttribute("Rise", nil)
		end
	end

	-- Whoever stands up there sees everything for a while. Only they get to know it, and nobody stays there for ever.
	local function lookout(now: any)
		local state: State = now.zoo
		local yard = kindOf(now, "Giraffes")
		for _, player in Players:GetPlayers() do
			local root, _, x, z, low = feet(player)
			local u, v = Zoo.locally(yard, x, z)
			local one = state.up[player]
			if not root or low < Zoo.Tower.high - 1.5 or math.abs(u - Zoo.Stands.Giraffes[1][2]) > Zoo.Tower.half or math.abs(v - Zoo.Stands.Giraffes[1][3]) > Zoo.Tower.half or busy(player) then
				if one and state.time - one.since > Zoo.View.rest then
					state.up[player] = nil
				elseif one then
					one.seen = -1 -- not up there right now, but it still counts
				end
				continue
			end
			if not one then
				one = { since = state.time, seen = 0 }
				state.up[player] = one
				StateService.Tell(player, "ZooView")
			elseif one.seen < 0 then
				one.seen = 0
			end
			if state.time - one.since < Zoo.View.lasts and state.time >= one.seen + Zoo.View.every then
				one.seen = state.time
				local hunters = {}
				for _, beast in CreatureService.Hunters() do
					table.insert(hunters, now.map.place(Vector3.new(beast.x, 3, beast.z)).Position)
				end
				StateService.Zoo:FireClient(player, "View", hunters, if FindService.Target then FindService.Target() else nil)
			elseif state.time - one.since > Zoo.Lick then
				state.up[player] = nil
				put(player, world(now, yard, -4, 12, 0))
				StateService.Tell(player, "ZooLicked")
			end
		end
		for player in state.up do
			if player.Parent == nil then
				state.up[player] = nil
			end
		end
	end

	-- The treasure -----------------------------------------------------------------------------------------------------------

	-- It lies on the stone behind the gate from the beginning. A contract without one has something else that is good.
	local function plinth(now: any)
		local yard = now.map.plan.zoo.yards[now.map.plan.zoo.vault]
		local at = world(now, yard, Zoo.Plinth[1], Zoo.Plinth[2], 0.85)
		local items = StorageService.Ledger().items
		for _, one in StorageService.Lying() do
			if items[one.id].kind == "ZooTreasure" then
				StorageService.Return(one.id, at)
				return
			end
		end
		gifts(now, 4, 1, function()
			return at
		end)
	end

	local function twins(now: any)
		local state: State, number = now.zoo, now.map.plan.zoo.vault
		if state.open then
			return
		end
		local held, all = 0, 0
		spots(now, number, function(i, spot)
			all += 1
			local hold = state.holding[i]
			if hold and (hold.by.Parent == nil or busy(hold.by) or not Body.near(hold.by, spot.stand.Position, 14)) then
				state.holding[i], hold = nil, nil
			end
			local down = state.hung[i] ~= nil or hold ~= nil
			set(spot.part, "Down", down)
			held += if state.hung[i] or (hold and state.time - hold.since >= Zoo.Holds) then 1 else 0
		end)
		if all == 2 and held == 2 then
			state.open = true
			tools.gate(now, now.map.plan.zoo.yards[number].shift, false)
			shows(now, number)
			CreatureService.Noise("Clatter", world(now, now.map.plan.zoo.yards[number], 0, 0, 3), now.row.loud)
			spots(now, number, function(i)
				tools.rest(now, i, LAST)
			end)
			table.clear(state.holding)
			tools.everybody("ZooGold")
		end
	end

	-- The train ---------------------------------------------------------------------------------------------------------------

	local function off(now: any, index: number)
		local state: State = now.zoo
		local rider = state.riders[index]
		if not rider then
			return
		end
		state.riders[index] = nil
		local player, seat = rider.player, now.map.zoo.seats[index]
		player:SetAttribute("Ride", nil)
		local character, root, humanoid = player.Character, Body.root(player), Body.humanoid(player)
		if not character or not root or not humanoid then
			return
		end
		local mine = humanoid.SeatPart == seat
		if (mine or not humanoid.SeatPart) and not busy(player) and not CapsuleService.Contains(root.Position) and (root.Position - seat.Position).Magnitude < 12 then
			local x, z = toMap(seat.Position)
			x, z = beside(now, x, z, 2)
			put(player, now.map.zoo.at(x, 0, z).Position)
		elseif mine then
			Body.unseat(character)
		end
	end

	local function sit(now: any, player: Player, index: number, last: number?)
		local state: State = now.zoo
		local humanoid, character = Body.humanoid(player), player.Character
		if humanoid and character then
			Body.unseat(character)
			state.riders[index] = { player = player, since = state.time, off = last }
			player:SetAttribute("Ride", if last then "Nose" else "Train")
			now.map.zoo.seats[index]:Sit(humanoid)
		end
	end

	local function rides(now: any, player: Player): boolean
		for _, rider in now.zoo.riders do
			if rider.player == player then
				return true
			end
		end
		return player:GetAttribute("Ride") ~= nil
	end

	local function hop(now: any, player: Player, wagon: number) -- 1 to 3
		local state: State = now.zoo
		if not now.opened or state.quiet > LATE or busy(player) or rides(now, player) or not Body.near(player, now.map.zoo.train[wagon + 1].Position, 14) then
			return
		elseif full(player) and wagon < Zoo.Train.count then
			StateService.Tell(player, "ZooHeavy")
			return
		end
		for index = wagon * 2 - 1, wagon * 2 do
			if not state.riders[index] then
				sit(now, player, index)
				StateService.Tell(player, "ZooTrain")
				return
			end
		end
		StateService.Tell(player, "ZooSeats")
	end

	local function drive(now: any)
		local state: State, park = now.zoo, now.map.plan.zoo
		local ring = park.track
		local since = workspace:GetServerTimeNow() - (state.starts :: number)
		local gone, speed = Zoo.gone(ring, since)
		local nose = (park.halt + gone) % Zoo.length(ring)
		now.map.zoo.ride(nose)
		for index, rider in table.clone(state.riders) do
			local humanoid = Body.humanoid(rider.player)
			if rider.player.Parent == nil or not humanoid or busy(rider.player) or (state.time - rider.since > 0.5 and humanoid.SeatPart ~= now.map.zoo.seats[index]) or (rider.off and gone >= rider.off) then
				off(now, index)
			end
		end
		if speed > 1 then
			for _, player in Players:GetPlayers() do
				local root, _, x, z, low = feet(player)
				if root and low < 5 and not busy(player) and not rides(now, player) and Zoo.hit(park, nose, x, z, 1) then
					local first = Zoo.Train.count * 2
					local index = nil :: number?
					for n = first + 1, first + Zoo.Nose do
						index = index or (if state.riders[n] then nil else n)
					end
					if index then
						sit(now, player, index, gone + Zoo.bend(ring, nose))
						StateService.Tell(player, "ZooNose")
					end
				end
			end
		end
		local x, z, dx, dz = Zoo.along(ring, nose)
		for _, beast in CreatureService.Hunters() do
			local push = state.pushed[beast.hunter]
			if push and (gone >= push.off or speed <= 0.5) then
				state.pushed[beast.hunter] = nil
				local ax, az = beside(now, x, z, 3)
				CreatureService.Dunk(beast.hunter, ax, az, 2)
			elseif push then
				CreatureService.Carry(beast.hunter, x + dx * push.body, z + dz * push.body)
			elseif speed > 1 and not beast.walls and not beast.under and (beast.body or 3) < GIANT and not state.caged[beast.hunter] and Zoo.hit(park, nose, beast.x, beast.z, beast.body or 3) then
				state.pushed[beast.hunter] = { off = gone + Zoo.bend(ring, nose), body = beast.body or 3 }
				set(now.map.zoo.folder, "Bumps", (now.map.zoo.folder:GetAttribute("Bumps") or 0) + 1)
			end
		end
		local crossing = Zoo.whistles(park, nose, speed)
		local this = if crossing then math.floor(since / Zoo.Round) * 100 + crossing else 0
		if crossing and this ~= state.whistled then -- clients hear it by themselves, this is for other ears
			state.whistled = this
			CreatureService.Noise("Clatter", now.map.zoo.train[1].Position, now.row.whistle)
		end
	end

	-- ---------------------------------------------------------------------------------------------------------------------------

	return { Cages = {
		hold = 0.1,
		use = function(now: any, index: number, player: Player)
			if not now.zoo or busy(player) or player:GetAttribute("Ride") then
				return
			end
			local at = now.spots[index].at
			if at.kind == "ZooLever" then
				swing(now, at.yard, player)
			elseif at.kind == "ZooBin" then
				take(now, index, player)
			elseif at.kind == "ZooFeeder" then
				feed(now, index, player)
			end
		end,
		began = function(now: any, index: number, player: Player) -- a lever of the treasure: a bucket hangs on it, hands have to hold it
			local state: State? = now.zoo
			local spot = now.spots[index]
			if not state or not now.opened or state.open or spot.at.kind ~= "ZooTwin" or state.hung[index] or busy(player) or not Body.near(player, spot.stand.Position, 12) then
				return
			end
			if state.buckets[player] then
				local part = now.map.zoo.bucket(state.buckets[player].food)
				drop(now, player)
				part.CFrame = spot.part.CFrame * CFrame.new(0, 0.6, 1.8)
				state.hung[index] = part
				state.holding[index] = nil
				StateService.Tell(player, "ZooHung")
			elseif not state.holding[index] then
				state.holding[index] = { by = player, since = state.time }
				if next(state.hung) == nil then
					StateService.Tell(player, "ZooTwins")
				end
			end
		end,
		ended = function(now: any, index: number, player: Player)
			local state: State? = now.zoo
			if state and state.holding[index] and state.holding[index].by == player then
				state.holding[index] = nil
			end
		end,
		load = function(now: any)
			local plan, made = now.map.plan, now.map.zoo
			if not plan.zoo or not made then -- the plain shop that stands in for a map that could not be built
				return
			end
			local solid = Park.solid(plan)
			local state: State = {
				time = 0, quiet = 0, wait = 0, links = {}, starts = nil, foot = now.map.layout.walk(solid, 2), paws = now.map.layout.walk(solid, 7),
				moving = {}, caged = {}, knows = {}, torn = {}, buckets = {}, hung = {}, holding = {}, open = false, fed = {}, emptied = false, brought = 0, wards = {}, march = nil,
				strolls = {}, roared = false, heard = 0, riders = {}, pushed = {}, whistled = 0, rise = nil, stood = 0, climbers = {}, up = {}, still = {}, unseen = {},
				flown = 0, parrots = 0, stole = 0, tower = nil, cage = nil,
			}
			now.zoo = state
			for i, thing in plan.things do
				state.tower = state.tower or (if thing.kind == "LookoutTower" then i else nil)
				state.cage = state.cage or (if thing.kind == "ZooAviary" then i else nil)
			end
			for _, spot in now.spots do
				if spot.prompt then
					local kind = spot.at.kind
					spot.prompt.ActionText = if kind == "ZooLever" then now.row.shuts elseif kind == "ZooBin" then `Take {string.lower(spot.at.food)}` elseif kind == "ZooFeeder" then "Feed" else "Hold"
					spot.prompt.HoldDuration = if kind == "ZooTwin" then Zoo.Lean elseif kind == "ZooLever" then 0.1 else 0.3
				end
			end
			-- The treasure is locked away, and three more gates are shut. Never the one with the thing to catch or a hunter behind it.
			local free = {}
			for number, yard in plan.zoo.yards do
				if number == plan.zoo.vault then
					tools.gate(now, yard.shift, true)
					shows(now, number)
				elseif yard.shift then
					local inside = false
					for _, one in { plan.chicken, plan.hunter } do
						inside = inside or Zoo.inside(yard, one.x, one.z, -4)
					end
					if not inside then
						table.insert(free, number)
					end
				end
			end
			now.random:Shuffle(free)
			for i = 1, math.min(Zoo.Shut, #free) do
				tools.gate(now, plan.zoo.yards[free[i]].shift, true)
				shows(now, free[i])
			end
			CreatureService.Reroute()
			CreatureService.Overlooked = function(player: Player): boolean
				return state.unseen[player] ~= nil
			end
			CreatureService.Louder = function(x: number, z: number): number
				return if Zoo.caged(plan.zoo, x, z) and not broken(state.cage) then Zoo.Aviary.echo else 1
			end
			CreatureService.Drag = function(x: number, z: number): number
				return slow(now, x, z)
			end
			FindService.Whistle = function() -- one blow, and every gate on the map shuts
				for number, yard in plan.zoo.yards do
					if yard.shift and not now.gates[yard.shift] then
						swing(now, number, nil)
					end
				end
			end
			for wagon = 1, Zoo.Train.count do
				local prompt = Instance.new("ProximityPrompt")
				prompt.Name, prompt.ActionText, prompt.ObjectText = "Hop", "Hop on", if wagon == Zoo.Train.count then "Last wagon, heavy things too" else "Wagon"
				prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight, prompt.Parent = 0.15, 10, false, made.train[wagon + 1]
				table.insert(state.links, prompt.Triggered:Connect(function(player)
					if now.zoo == state then
						hop(now, player, wagon)
					end
				end))
			end
			table.insert(state.links, RunService.Heartbeat:Connect(function(dt)
				state.quiet += dt
				state.wait += dt
				if now.zoo == state and now.opened and state.starts and state.wait >= BEAT and state.quiet < LATE then
					local passed = math.min(state.wait, 0.25)
					state.wait = 0
					state.time += passed
					drive(now)
					lifts(now)
				end
			end))
			table.insert(state.links, Players.PlayerRemoving:Connect(function(player)
				drop(now, player)
				for index, rider in table.clone(state.riders) do
					if rider.player == player then
						state.riders[index] = nil
					end
				end
				for i, other in table.clone(state.climbers) do
					if other == player then
						state.climbers[i] = nil
					end
				end
				state.up[player], state.still[player], state.unseen[player] = nil, nil, nil
			end))
		end,
		step = function(now: any, _: number)
			local state: State? = now.zoo
			if not state then
				return
			end
			state.quiet = 0
			if not state.starts then
				state.starts = workspace:GetServerTimeNow()
				now.map.zoo.folder:SetAttribute("Starts", state.starts)
				plinth(now)
			end
			for player in table.clone(state.buckets) do
				local root = Body.root(player)
				if not root or busy(player) or full(player) or StorageService.Held(player) then
					drop(now, player)
					if root then
						StateService.Tell(player, "ZooPutDown")
					end
				end
			end
			gates(now)
			breaks(now)
			hippo(now)
			meerkats(now)
			lion(now)
			monkeys(now)
			walks(now)
			parrots(now)
			hiding(now)
			board(now)
			lookout(now)
			twins(now)
			for _, player in Players:GetPlayers() do
				local root, _, x, z, low = feet(player)
				local share = if root and low < 4 and not player:GetAttribute("Ride") then slow(now, x, z) else 1
				set(player, "Wade", if share < 1 then share else nil)
			end
		end,
		unload = function(now: any)
			local state: State? = now.zoo
			if not state then
				return
			end
			for _, link in state.links do
				link:Disconnect()
			end
			for index in table.clone(state.riders) do
				off(now, index)
			end
			for _, player in state.climbers do
				player:SetAttribute("Ride", nil)
				put(player, world(now, (kindOf(now, "Giraffes")), 0, 12, 0))
			end
			for player in table.clone(state.buckets) do
				drop(now, player)
			end
			for _, part in state.hung do
				part:Destroy()
			end
			table.clear(state.wards)
			state.march = nil
			walks(now) -- takes our wards away
			CreatureService.Overlooked, CreatureService.Louder, CreatureService.Drag, FindService.Whistle = nil, nil, nil, nil
			for _, player in Players:GetPlayers() do
				for _, name in ATTRIBUTES do
					player:SetAttribute(name, nil)
				end
			end
			now.zoo = nil
		end,
	} }
end
