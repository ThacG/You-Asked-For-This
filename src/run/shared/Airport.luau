--!strict
-- The airport's shapes: where its gates, its lever, the late pilot and the window with the plane are in a plan, how luggage finds the
-- nearest belt, and the four pictures. Pure rules in map space, no parts. How belts, gates and arches behave is in Belts.
-- Maps/BaggageHall builds it, AirportActs runs it, AirportController draws it.
local Belts = require(script.Parent.Belts)

local Airport = {}

Airport.Tall = 40 -- the baggage hall. The tower is 34 high
Airport.Hatch = { wide = 12, deep = 2.5, high = 11 } -- round a curtain
Airport.Arch = { wide = 9, deep = 3, high = 11, way = 6.4 }
Airport.Plane = { far = 46, turn = 0.5 } -- how far behind the glass its middle is
Airport.Pane = { from = 2, to = 13 } -- the glass, over the floor
Airport.Lever = { aside = 5.1, high = 4.62, deep = -0.6 } -- where the lever is on the model of the desk
Airport.Flaps = { x = -9, y = 4.8, out = 0.9, plain = 1.14, wide = 5.9, high = 7.7 } -- the field for the picture on the model of the board: two of its eight columns, all four rows. plain: in front of the block that stands in
Airport.Gate = { out = 0.75, hinge = 3, deep = -0.5, lamp = Vector3.new(0, 8.95, 0.62), field = Vector3.new(0, 10.55, 0.52) } -- on the model of the gate, from the middle of its foot. out: how far the model stands out of the wall, so that its portal shows
Airport.Case = 2 -- seconds to hold the suitcase that rings

local STAIRS = 390 -- further along Z begins the next storey, see Storeys

export type Gate = { index: number, room: number, rect: any, box: any, inX: number, inZ: number, mark: string }

-- The gates in the order of their pictures. in: from the door into the small room.
function Airport.gates(plan: any): { Gate }
	local list: { Gate } = {}
	for i, lock in plan.locks or {} do
		if i <= Belts.Gates then
			local box = plan.rooms[lock.room].box
			local alongX = lock.w > lock.d
			table.insert(list, {
				index = i, room = lock.room, rect = lock, box = box, mark = Belts.Marks[i],
				inX = if alongX then 0 else math.sign(box.x - lock.x), inZ = if alongX then math.sign(box.z - lock.z) else 0,
			})
		end
	end
	return list
end

function Airport.within(box: any, x: number, z: number, more: number?): boolean
	local by = more or 0
	return math.abs(x - box.x) < box.w / 2 + by and math.abs(z - box.z) < box.d / 2 + by
end

-- The lever that turns the belts round: on the desk in the control room, and on the foot of the tower in a building without one.
-- thing: its number in the plan. x, z: where a hand finds it. out: towards whoever pulls it. foot: the axis it turns round, turn: which way
-- its piece looks.
function Airport.lever(plan: any): { thing: number, x: number, z: number, outX: number, outZ: number, turn: number, foot: { x: number, y: number, z: number } }?
	for _, kind in { "ControlDesk", "BaggageTower" } do
		for i, thing in plan.things do
			if thing.kind == kind then
				local outX, outZ = math.round(-math.sin(thing.turn or 0)), math.round(math.cos(thing.turn or 0))
				local far = (if outX ~= 0 then thing.w else thing.d) / 2 + 0.4
				local desk = kind == "ControlDesk"
				local aside = if desk then Airport.Lever.aside else 0 -- to the piece's right, which is this way in the map
				local sideX, sideZ = -outZ * aside, outX * aside
				local deep = if desk then Airport.Lever.deep else far
				return {
					thing = i, x = thing.x + outX * far + sideX, z = thing.z + outZ * far + sideZ, outX = outX, outZ = outZ, turn = thing.turn or 0,
					foot = { x = thing.x + outX * deep + sideX, y = if desk then Airport.Lever.high else 3.4, z = thing.z + outZ * deep + sideZ },
				}
			end
		end
	end
	return nil
end

-- The seat of the pilot who overslept: in a lounge, the row that is furthest from the capsule. Never behind a gate or in the first room.
function Airport.pilot(plan: any): { x: number, z: number, outX: number, outZ: number, room: number }?
	local best, score = nil :: any, -1
	for _, thing in plan.things do
		local room = plan.rooms[thing.room]
		if thing.kind == "GateSeats" and not room.locked and thing.room > 1 then
			local rank = (if room.kind == "Waiting" then 3e6 elseif room.kind == "Meeting" then 2e6 else 0) + thing.x ^ 2 + thing.z ^ 2
			if rank > score then
				best, score = thing, rank
			end
		end
	end
	return best and { x = best.x, z = best.z, outX = math.round(-math.sin(best.turn or 0)), outZ = math.round(math.cos(best.turn or 0)), room = best.room }
end

-- The glass front: a long piece of the outer wall, in a lounge if one lies there. side: 1 or -1, which end of the map it looks out of.
-- Only walls to the left and right. Behind the far one lies the next storey in map space.
function Airport.window(plan: any, half: number): { wall: any, side: number, room: number }?
	local best, score = nil :: any, 0
	for _, wall in plan.walls do
		if wall.d < 26 or wall.w > 2 or wall.z > STAIRS or wall.z < 1 or math.abs(math.abs(wall.x) - half) > 1 then
			continue
		end
		local side = math.sign(wall.x)
		for _, room in plan.rooms do
			if room.id > 1 and room.kind ~= "Stairs" and not room.locked and Airport.within(room.box, wall.x - side * 3, wall.z) then
				local rank = (if room.kind == "Waiting" then 1000 elseif room.kind == "Meeting" then 600 elseif room.wide then 200 else 0) + wall.d
				if rank > score then
					best, score = { wall = wall, side = side, room = room.id }, rank
				end
			end
		end
	end
	return best
end

-- For every spot somebody can stand on, the next one on the shortest way to a belt. foot: what Layout.walk found for a person.
-- The other storeys have no belts, so there is no way from there and luggage stays where it is.
function Airport.slope(net: Belts.Net, layout: any, foot: { [number]: any }): { [number]: number }
	local side, step, half = layout.Side, layout.Step, layout.Half
	local nexts: { [number]: number }, queue = {}, {}
	for index in foot do
		if Belts.on(net, (index - 1) % side * step - half, (index - 1) // side * step) then
			nexts[index] = index
			table.insert(queue, index)
		end
	end
	table.sort(queue) -- the same way every time
	local head = 1
	while head <= #queue do
		local at = queue[head]
		head += 1
		local column = (at - 1) % side
		for i, to in { at - side, at + side, at - 1, at + 1 } do
			if foot[to] and not nexts[to] and (i < 3 or (i == 3 and column > 0) or (i == 4 and column < side - 1)) then
				nexts[to] = at
				table.insert(queue, to)
			end
		end
	end
	return nexts
end

-- One step of luggage that rolls. Answers with nothing where no way leads to a belt.
function Airport.roll(net: Belts.Net, layout: any, nexts: { [number]: number }, x: number, z: number, dt: number): (number?, number?)
	local side, step, half = layout.Side, layout.Step, layout.Half
	local index = math.round(z / step) * side + math.round((x + half) / step) + 1
	local to = nexts[index]
	if not to then
		return nil, nil
	end
	local gx, gz = (to - 1) % side * step - half, (to - 1) // side * step
	local far = math.sqrt((gx - x) ^ 2 + (gz - z) ^ 2)
	local go = math.min(far, Belts.Roll * dt)
	if far < 0.01 then
		return x, z
	end
	return x + (gx - x) / far * go, z + (gz - z) / far * go
end

-- Where the name of a room hangs beside its doorway: on the side it would like, on the other one if a curtain has its frame there, and with
-- curtains on both sides in the middle, which is above.
function Airport.beside(net: Belts.Net, link: any, side: number): number
	for _, try in { side, -side } do
		local free = true
		for _, hole in net.holes do
			local along, off = hole.x - link.x, hole.z - link.z
			if link.along ~= "X" then
				along, off = off, along
			end
			free = free and not (hole.along == link.along and math.abs(off) < 2 and math.abs(along - try) < Airport.Hatch.wide / 2 + 3)
		end
		if free then
			return try
		end
	end
	return 0
end

-- Luggage that only rides along for the looks -----------------------------------------------------------------------
-- Clients move it with the same rules as everything else. Nobody can take it, bump into it or trip over it.

-- dx, dz: where it goes. turn: how it lies. seen: 0 to 1, it fades in where a belt begins and out where one ends.
export type Load = { x: number, z: number, asked: boolean?, dx: number, dz: number, turn: number, seen: number, gone: boolean? }
export type Traffic = { net: Belts.Net, rides: { Load }, random: Random }
local APART = 3.8 -- studs from one to the next

-- The part of a net that belts need to run.
function Airport.lines(net: Belts.Net): any
	return { x = net.x, z = net.z, out = net.out, pieces = net.pieces, belts = net.belts }
end

local function enter(traffic: Traffic, load: Load, back: number)
	local net, random = traffic.net, traffic.random
	local starts = {}
	for _, belt in net.belts do
		if (belt.to == "CheckIn") == (back < 0) then -- run backwards, everything comes from the check-in
			table.insert(starts, belt)
		end
	end
	local path = starts[random:NextInteger(1, #starts)].path
	local a, b = path[if back < 0 then #path else 1], path[if back < 0 then #path - 1 else 2]
	load.x, load.z = a.x + math.sign(b.x - a.x) * 1.5, a.z + math.sign(b.z - a.z) * 1.5
	load.dx, load.dz, load.asked, load.gone, load.seen = math.sign(b.x - a.x), math.sign(b.z - a.z), nil, nil, 0
end

function Airport.traffic(net: Belts.Net, count: number, random: Random): Traffic
	local traffic: Traffic = { net = net, rides = {}, random = random }
	for i = 1, count do -- spread over everything that runs
		local piece = net.pieces[random:NextInteger(1, #net.pieces)]
		local angle = random:NextNumber(0, 2 * math.pi)
		local load: Load = { x = piece.x, z = piece.z, dx = piece.dx, dz = piece.dz, turn = random:NextNumber(-0.35, 0.35) + math.pi / 2 * random:NextInteger(0, 3), seen = 1 }
		if i % 3 == 0 or piece.kind ~= "Straight" then -- a third goes round on the carousel
			load.x, load.z, load.dx, load.dz = net.x + math.cos(angle) * Belts.Ring.mid, net.z + math.sin(angle) * Belts.Ring.mid, -math.sin(angle), math.cos(angle)
		end
		table.insert(traffic.rides, load)
	end
	return traffic
end

-- One step of all of it. Whoever would run into the next one waits for it, so nothing lies inside anything for long.
function Airport.ride(traffic: Traffic, dt: number, back: number, moving: (number) -> boolean)
	local net, rides = traffic.net, traffic.rides
	local function dice(): number
		return traffic.random:NextNumber()
	end
	for i, load in rides do
		if load.gone then
			load.seen = math.max(0, load.seen - dt * 3)
			if load.seen == 0 then
				enter(traffic, load, back)
			end
			continue
		end
		load.seen = math.min(1, load.seen + dt * 3)
		local dx, dz = Belts.way(net, load.x, load.z, back)
		if dx and dz then
			load.dx, load.dz = dx, dz
		end
		local waits = false
		for j, other in rides do
			local x, z = other.x - load.x, other.z - load.z
			if i ~= j and not other.gone and x * x + z * z < APART * APART and x * load.dx + z * load.dz >= 0 then
				waits = waits or i > j or x * other.dx + z * other.dz > 0 -- both see the other one ahead: the first goes first
			end
		end
		if not waits and not Belts.step(net, load, dt, back, moving, dice) then
			load.gone = true
		end
	end
end

-- The four pictures of the gates, as boxes and circles on a square of 1 by 1: { x, y, w, h, round, turn }. Shapes, so that nobody needs
-- to read or to know the colours.
Airport.Pictures = {
	Plane = { { 0.5, 0.5, 0.16, 0.84, 1, 0 }, { 0.3, 0.52, 0.44, 0.13, 0, -24 }, { 0.7, 0.52, 0.44, 0.13, 0, 24 }, { 0.41, 0.83, 0.2, 0.08, 0, -20 }, { 0.59, 0.83, 0.2, 0.08, 0, 20 } },
	Cloud = { { 0.5, 0.62, 0.78, 0.26, 1, 0 }, { 0.34, 0.48, 0.34, 0.34, 1, 0 }, { 0.58, 0.42, 0.42, 0.42, 1, 0 } },
	Sun = { { 0.5, 0.5, 0.44, 0.44, 1, 0 }, { 0.5, 0.1, 0.09, 0.16, 0, 0 }, { 0.5, 0.9, 0.09, 0.16, 0, 0 }, { 0.1, 0.5, 0.16, 0.09, 0, 0 }, { 0.9, 0.5, 0.16, 0.09, 0, 0 }, { 0.22, 0.22, 0.16, 0.09, 0, 45 }, { 0.78, 0.78, 0.16, 0.09, 0, 45 }, { 0.78, 0.22, 0.16, 0.09, 0, -45 }, { 0.22, 0.78, 0.16, 0.09, 0, -45 } },
	Umbrella = { { 0.5, 0.36, 0.8, 0.34, 1, 0 }, { 0.5, 0.44, 0.8, 0.1, 0, 0 }, { 0.5, 0.62, 0.07, 0.5, 0, 0 }, { 0.42, 0.86, 0.22, 0.08, 1, 0 } },
} :: { [string]: { { number } } }

return Airport
