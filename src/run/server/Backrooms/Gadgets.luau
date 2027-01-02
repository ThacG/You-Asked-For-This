--!strict
-- Where the special things of a place go: lockers to hide in, call buttons, levers and secret paintings. Everybody can reach them, nothing
-- stands in front of them. Pure rules in map space.
local Furniture = require(game:GetService("ReplicatedStorage").Run.Furniture)
local Rides = require(game:GetService("ReplicatedStorage").Run.Rides)
local Zoo = require(game:GetService("ReplicatedStorage").Run.Zoo)
local Volcano = require(game:GetService("ReplicatedStorage").Run.Volcano)
local Places = require(game:GetService("ReplicatedStorage").Run.Places)

local Gadgets = {}

-- x, z: on the wall, or the front of a thing. outX, outZ: away from it, where people stand. pair: another one in this list.
export type Gadget = { kind: string, x: number, z: number, outX: number, outZ: number, room: number, thing: number?, shift: number?, pair: number?, lane: number?, last: boolean?, yard: number?, food: string? } -- last: from the second tunnel of its street. yard, food: in the zoo

local STAND = 3 -- how far in front of it people stand

-- Places whose special thing is a piece of furniture, and what it becomes.
local FURNITURE = { Fires = { "CampfireRing", "Fire" }, Tide = { "BoardStand", "Surf" }, Cannons = { "StarCannon", "Cannon" }, Siege = { "BigCatapult", "Catapult" }, Cold = { "SnowBrazier", "Brazier" }, Sugar = { "GumballMachine", "Gumball" }, Dig = { "DigMound", "Dig" }, Trades = { "OfferingStone", "Trade" }, Traffic = { "CallBox", "Taxi" }, Lava = { "LavaPump", "Pump" }, Air = { "DivingBell", "Bell" } } :: { [string]: { string } }

-- Is a place about this piece? Then nothing else may take its spot.
function Gadgets.special(kind: string): boolean
	for _, one in FURNITURE do
		if one[1] == kind then
			return true
		end
	end
	return kind == "SchoolLocker"
end

local function reach(layout: any, foot: { [number]: number }, x: number, z: number): boolean
	local column, row = math.round((x + layout.Half) / layout.Step), math.round(z / layout.Step)
	return foot[row * layout.Side + column + 1] ~= nil
end

local function away(a: Gadget, b: Gadget): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

-- Free places on the walls that never move.
local function walls(plan: any, layout: any, foot: { [number]: number }, kind: string): { Gadget }
	local open: { [number]: boolean }, list: { Gadget } = {}, {}
	for _, link in plan.links do
		open[link.z * 400 + link.x] = true
	end
	for _, room in plan.rooms do
		if not room.wide or room.id == 1 or room.kind == "Stairs" then
			continue
		end
		local box = room.box
		for c = room.c, room.c + room.w - 1 do
			for r = room.r, room.r + room.h - 1 do
				local x, z = (c - 0.5) * layout.Cell - layout.Half, (r - 0.5) * layout.Cell
				for _, way in { { 0, 1 }, { 1, 0 }, { 0, -1 }, { -1, 0 } } do
					local ex, ez = x - way[1] * layout.Cell / 2, z - way[2] * layout.Cell / 2
					local outer = (way[1] ~= 0 and math.abs(math.abs(ex - box.x) - box.w / 2) < 1) or (way[2] ~= 0 and math.abs(math.abs(ez - box.z) - box.d / 2) < 1)
					if not outer then
						continue
					end
					for _, along in if open[ez * 400 + ex] then { -16, 16 } else { 0, -7, 7, -15, 15 } do
						local px, pz = ex + way[1] * 0.5 + math.abs(way[2]) * along, ez + way[2] * 0.5 + math.abs(way[1]) * along
						local free = reach(layout, foot, px + way[1] * STAND, pz + way[2] * STAND)
						for _, thing in plan.things do
							if not free then
								break
							end
							free = not (thing.room == room.id and math.abs(thing.x - px - way[1] * 2) < thing.w / 2 + 2.6 and math.abs(thing.z - pz - way[2] * 2) < thing.d / 2 + 2.6)
						end
						if free then
							table.insert(list, { kind = kind, x = px, z = pz, outX = way[1], outZ = way[2], room = room.id })
							break
						end
					end
				end
			end
		end
	end
	return list
end

-- As many as wanted, spread out.
local function spread(list: { Gadget }, random: Random, count: number, apart: number): { Gadget }
	local picked: { Gadget } = {}
	random:Shuffle(list)
	while #picked < count and apart > 12 do
		for _, one in list do
			local fine = #picked < count and not table.find(picked, one)
			for _, other in picked do
				fine = fine and away(one, other) >= apart
			end
			if fine then
				table.insert(picked, one)
			end
		end
		apart *= 0.75
	end
	return picked
end

-- The same, and each with a partner far away.
local function pairs_(list: { Gadget }, random: Random, count: number, apart: number): { Gadget }
	local picked = spread(list, random, count, apart)
	if #picked % 2 == 1 then
		table.remove(picked)
	end
	-- Line them up along some direction and join the first half to the second one. The best of a few directions wins.
	local best, partner = -1, {} :: { [Gadget]: Gadget }
	local half = #picked / 2
	for step = 0, 11 do
		local dx, dz = math.cos(step * math.pi / 12), math.sin(step * math.pi / 12)
		local line = table.clone(picked)
		table.sort(line, function(a, b)
			return a.x * dx + a.z * dz < b.x * dx + b.z * dz
		end)
		local near, now = math.huge, {}
		for i = 1, half do
			now[line[i]], now[line[i + half]] = line[i + half], line[i]
			near = math.min(near, away(line[i], line[i + half]))
		end
		if near > best then
			best, partner = near, now
		end
	end
	for _, one in picked do
		one.pair = table.find(picked, partner[one])
	end
	return picked
end

-- The side of a piece of furniture somebody can stand at to use it: its front, then its back, then the sides.
local function side(plan: any, layout: any, foot: { [number]: number }, thing: any, only: string): { x: number, z: number, outX: number, outZ: number }?
	local turn = math.round(thing.turn / (math.pi / 2))
	for _, way in { turn, turn + 2, turn + 1, turn + 3 } do
		local outX, outZ = -math.round(math.sin(way * math.pi / 2)), math.round(math.cos(way * math.pi / 2))
		local x, z = thing.x + outX * thing.w / 2, thing.z + outZ * thing.d / 2
		local box = plan.rooms[thing.room].box
		local inside = math.abs(x + outX * STAND - box.x) < box.w / 2 and math.abs(z + outZ * STAND - box.z) < box.d / 2
		if (inside or (only ~= "Fires" and only ~= "Tide" and only ~= "Siege" and only ~= "Cold" and only ~= "Cannons" and only ~= "Lava" and only ~= "Air")) and reach(layout, foot, x + outX * STAND, z + outZ * STAND) then
			return { x = x, z = z, outX = outX, outZ = outZ }
		end
	end
	return nil
end

-- Can somebody light the fire basket of that number?
function Gadgets.lights(plan: any, layout: any, thing: any): boolean
	return side(plan, layout, layout.walk(plan, layout.Body.Player), thing, "Cold") ~= nil
end

-- layout: Maze. The same plan always gets the same list.
function Gadgets.place(id: string, plan: any, layout: any, seed: number): { Gadget }
	local only, row = Places.List[id].only, Places.List[id]
	local random = Random.new(seed + 401)
	if only == "Hides" then
		local list, foot = {}, layout.walk(plan, layout.Body.Player)
		for i, thing in plan.things do
			if thing.kind == "SchoolLocker" then
				local outX, outZ = -math.sin(thing.turn), math.cos(thing.turn)
				local x, z = thing.x + outX * 1.5, thing.z + outZ * 1.5
				if reach(layout, foot, x + outX * STAND, z + outZ * STAND) then
					table.insert(list, { kind = "Locker", x = x, z = z, outX = outX, outZ = outZ, room = thing.room, thing = i })
				end
			end
		end
		return list
	elseif FURNITURE[only] then
		local solid = plan
		if only == "Lava" then -- nobody reaches anything across a stream
			solid = table.clone(plan)
			solid.walls = table.clone(plan.walls)
			for _, cell in Volcano.cells(plan.volcano) do
				table.insert(solid.walls, cell)
			end
		end
		local list, foot = {}, layout.walk(solid, layout.Body.Player)
		for i, thing in plan.things do
			if thing.kind == FURNITURE[only][1] and (not plan.pieces or plan.pieces[thing.piece].things[1] == i) then
				local found = side(plan, layout, foot, thing, only)
				if found then
					table.insert(list, { kind = FURNITURE[only][2], x = found.x, z = found.z, outX = found.outX, outZ = found.outZ, room = thing.room, thing = i })
				end
			end
		end
		for _, one in if only == "Traffic" then list else {} do -- a taxi comes down its street, on this side of it
			local best = math.huge
			for i, road in plan.town.roads do
				local right = (one.x - road.x0) * road.dz - (one.z - road.z0) * road.dx
				if math.abs(right) < best then
					best, one.lane, one.last = math.abs(right), i, right < 0
				end
			end
		end
		if only == "Siege" then -- the levers of the gate, one on each side of the wall
			for _, side in { -1, 1 } do
				local x, z = -side * 13, plan.shifts[1].wall.z + side * 10.1
				if reach(layout, foot, x, z + side * STAND) then
					table.insert(list, { kind = "Lever", x = x, z = z, outX = 0, outZ = side, room = 1, shift = 1 })
					for _, room in plan.rooms do
						if math.abs(x - room.box.x) < room.box.w / 2 and math.abs(z - room.box.z) < room.box.d / 2 then
							list[#list].room = room.id
						end
					end
				end
			end
		end
		if only == "Cold" then -- the hot chocolate of the workshop, and the horn of the snowcat
			for _, piece in plan.pieces do
				if piece.kind == "ParcelCabin" then
					local outX, outZ = -math.round(math.sin(piece.turn)), math.round(math.cos(piece.turn))
					local x, z = piece.x + outX * 9, piece.z + outZ * 9
					if reach(layout, foot, x, z) then
						table.insert(list, { kind = "Cocoa", x = x, z = z, outX = outX, outZ = outZ, room = piece.room, thing = piece.things[1] })
					end
				elseif piece.kind == "SnowCat" then -- it stands a little askew, so go by the whole of it and not by one of its boxes
					local row = Furniture.List[piece.kind]
					local turn = math.round(piece.turn / (math.pi / 2))
					local w, d = if turn % 2 == 0 then row.w else row.d, if turn % 2 == 0 then row.d else row.w
					for _, way in { turn, turn + 2, turn + 1, turn + 3 } do
						local outX, outZ = -math.round(math.sin(way * math.pi / 2)), math.round(math.cos(way * math.pi / 2))
						local x, z = piece.x + outX * (w / 2 + 0.6), piece.z + outZ * (d / 2 + 0.6)
						if reach(layout, foot, x + outX * STAND, z + outZ * STAND) then
							table.insert(list, { kind = "Horn", x = x, z = z, outX = outX, outZ = outZ, room = piece.room, thing = piece.things[1] })
							break
						end
					end
				end
			end
		end
		if only == "Lava" then -- besides the pumps, the barrels on the banks and the cage of the lift. The vents blow by themselves
			local kinds = { CoolingBarrel = "Barrel", MineLift = "Lift" }
			for _, piece in plan.pieces do
				local kind = kinds[piece.kind]
				if not kind then
					continue
				end
				-- A barrel that stands for itself only is one of the ones on a bank.
				local bank = kind ~= "Barrel"
				for _, one in plan.volcano.barrels do
					bank = bank or (math.abs(one.x - piece.x) < 0.1 and math.abs(one.z - piece.z) < 0.1)
				end
				if not bank then
					continue
				end
				local row = Furniture.List[piece.kind]
				local i = piece.things[1]
				local first = if piece.kind == "MineLift" then math.pi else 0
				for _, turn in { first, first + math.pi, first + math.pi / 2, first - math.pi / 2 } do
					local outX, outZ = math.round(math.sin(turn)), math.round(math.cos(turn))
					local x, z = piece.x + outX * (row.w / 2), piece.z + outZ * (row.d / 2)
					local box = plan.rooms[piece.room].box
					local inside = math.abs(x + outX * STAND - box.x) < box.w / 2 and math.abs(z + outZ * STAND - box.z) < box.d / 2
					if inside and reach(layout, foot, x + outX * STAND, z + outZ * STAND) then
						table.insert(list, { kind = kind, x = x, z = z, outX = outX, outZ = outZ, room = piece.room, thing = i })
						break
					end
				end
			end
		end
		if only ~= "Cannons" then
			return list
		end
		local all = table.clone(list)
		local picked = pairs_(list, random, #list, row.apart)
		local paired = #picked
		for _, one in all do -- no cannon stays without somewhere to go
			if not table.find(picked, one) then
				for i = 1, paired do
					if not one.pair or away(one, picked[i]) > away(one, picked[one.pair]) then
						one.pair = i
					end
				end
				table.insert(picked, one)
			end
		end
		return picked
	elseif only == "Tractor" then -- cans of fuel. They lie on the ground and belong to no thing
		local list, foot = {}, layout.walk(plan, layout.Body.Player)
		for _, spot in plan.tractor.cans do
			for _, way in { { 0, 1 }, { 1, 0 }, { 0, -1 }, { -1, 0 } } do
				if reach(layout, foot, spot.x + way[1] * STAND, spot.z + way[2] * STAND) then
					table.insert(list, { kind = "Can", x = spot.x, z = spot.z, outX = way[1], outZ = way[2], room = spot.room })
					break
				end
			end
		end
		return list
	elseif only == "Rides" then -- a lever for every ride, one more at the other station, a counter for every stall, and the bell
		local list = {}
		local function add(kind: string, at: any, u: number, v: number): any
			local x, z = Rides.spot(at, u, v)
			local one: any = { kind = kind, x = x, z = z, outX = at.outX, outZ = at.outZ, room = 1 }
			for _, room in plan.rooms do
				if math.abs(x + at.outX * STAND - room.box.x) <= room.box.w / 2 and math.abs(z + at.outZ * STAND - room.box.z) <= room.box.d / 2 then
					one.room = room.id
				end
			end
			table.insert(list, one)
			return one
		end
		local park: Rides.Plan? = plan.rides
		if park then
			for i, ride in park.rides do
				add("ParkLever", ride, ride.lever[1], ride.lever[2]).ride = i
			end
			local x, _, z = Rides.track(park.track, park.track.long / 2)
			add("ParkLever", { x = x, z = z, outX = 0, outZ = -1 }, 12, 17).ride = 1
			for i, stall in park.stalls do
				add("ParkStall", stall, 0, 7).stall = i
			end
			add("ParkBell", park.vault, 19, 6.5)
		end
		return list
	elseif only == "Cages" then -- a lever and a hatch for food beside every gate, both out on the path, and the buckets in the kitchen
		local list = {}
		local function add(kind: string, yard: any, number: number, u: number, v: number): Gadget
			local x, z = Zoo.spot(yard, u, v)
			local one: Gadget = { kind = kind, x = x, z = z, outX = yard.outX, outZ = yard.outZ, room = 1, yard = number }
			for _, room in plan.rooms do
				if math.abs(x + yard.outX * STAND - room.box.x) < room.box.w / 2 and math.abs(z + yard.outZ * STAND - room.box.z) < room.box.d / 2 then
					one.room = room.id
				end
			end
			table.insert(list, one)
			return one
		end
		for i, yard in plan.zoo and plan.zoo.yards or {} do
			local u = yard.off * yard.side
			if yard.kind == "Kitchen" then
				for _, bin in Zoo.Bins do
					add("ZooBin", yard, i, bin[2], bin[3]).food = bin[1]
				end
			elseif yard.kind == "Vault" then
				add("ZooTwin", yard, i, u - 11, -1.6)
				add("ZooTwin", yard, i, u + 11, -1.6)
			else
				add("ZooLever", yard, i, u + 11, -1.6).shift = yard.shift
				if Zoo.Likes[yard.kind] then
					add("ZooFeeder", yard, i, u - 11, -1)
				end
			end
		end
		return list
	elseif only == "Lasers" then
		return spread(walls(plan, layout, layout.walk(plan, layout.Body.Player), "Fuse"), random, row.count, row.apart)
	elseif only == "Calls" or only == "Passages" then
		local foot = layout.walk(plan, layout.Body.Player)
		return pairs_(walls(plan, layout, foot, if only == "Calls" then "Call" else "Painting"), random, row.count, row.apart)
	elseif only == "Gates" then
		local list, foot = {}, layout.walk(plan, layout.Body.Player)
		for i, shift in plan.shifts do
			local link = plan.links[shift.link]
			for _, side in { -1, 1 } do
				local outX, outZ = if link.along == "X" then 0 else side, if link.along == "X" then side else 0
				for _, along in { 16.5, -16.5 } do
					local x, z = link.x + (if link.along == "X" then along else outX * 0.5), link.z + (if link.along == "X" then outZ * 0.5 else along)
					if reach(layout, foot, x + outX * STAND, z + outZ * STAND) then
						local room = plan.rooms[link.a]
						local inside = math.abs(x + outX - room.box.x) < room.box.w / 2 and math.abs(z + outZ - room.box.z) < room.box.d / 2
						table.insert(list, { kind = "Lever", x = x, z = z, outX = outX, outZ = outZ, room = if inside then link.a else link.b, shift = i })
						break
					end
				end
			end
		end
		return list
	end
	return {}
end

-- What a mound hides when a storm made it.
function Gadgets.hoard(random: Random): string
	local roll = random:NextNumber()
	return if roll < 0.62 then "Loot" elseif roll < 0.8 then "Nest" else "Bones"
end

-- What every mound hides: one chest, some loot, a few nests, and old bones in the rest.
function Gadgets.hoards(count: number, seed: number, row: Places.Place): { string }
	local list = { "Chest" }
	for i = 2, count do
		list[i] = if i <= 1 + row.loot then "Loot" elseif i <= 1 + row.loot + row.nests then "Nest" else "Bones"
	end
	Random.new(seed + 911):Shuffle(list)
	return list
end

-- Doorways with a beam in them. Low ones are for jumping, the others blink.
export type Beam = { link: number, low: boolean, x: number, z: number, along: string, width: number, phase: number }
function Gadgets.beams(plan: any, seed: number, share: number): { Beam }
	local random, list = Random.new(seed + 733), {}
	for i, link in plan.links do
		if link.a ~= 1 and link.b ~= 1 and link.kind ~= "Open" and plan.rooms[link.a].kind ~= "Stairs" and plan.rooms[link.b].kind ~= "Stairs" then -- the way out of the first room is free
			table.insert(list, { link = i, low = random:NextInteger(0, 1) == 1, x = link.x, z = link.z, along = link.along, width = link.width, phase = random:NextNumber(0, 8) })
		end
	end
	random:Shuffle(list)
	return table.move(list, 1, math.ceil(#list * share), 1, {})
end

-- Rooms that lose their gravity in this round. Never the one in front of the capsule, and not the same ones twice in a row.
function Gadgets.weightless(plan: any, seed: number, round: number, share: number): { number }
	local random, rooms, before = Random.new(seed * 31 + round), {}, {}
	if round > 1 then
		for _, id in Gadgets.weightless(plan, seed, round % 2, share) do
			before[id] = true
		end
	end
	for _, room in plan.rooms do -- on the ground only: the lower deck is not high enough to jump about in
		if room.wide and room.id > 1 and room.kind ~= "Stairs" and room.box.z < 380 and not before[room.id] then
			table.insert(rooms, room.id)
		end
	end
	random:Shuffle(rooms)
	local list = table.move(rooms, 1, math.max(1, math.floor(#plan.rooms * share)), 1, {})
	-- The tall hall of the station floats every second time, so that its grip bars are of use.
	for _, room in plan.rooms do
		if (room :: any).great then
			local at = table.find(list, room.id)
			if round % 2 == 0 and not at then
				table.insert(list, room.id)
			elseif round % 2 == 1 and at then
				table.remove(list, at)
			end
		end
	end
	return list
end

return Gadgets
