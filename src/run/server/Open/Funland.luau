--!strict
-- The theme park has a shape with room for chance: the gate at the capsule, a main street with prize stalls up to the big wheel, a ride on
-- either side of it, the rollercoaster as one loop around the back half, the ghost train and the main prize inside that loop, and the log
-- flume along one edge. The seed decides which side everything is on, where the stations are and which way the train goes.
-- Field calls lay instead of laying zones, fixed for everything that belongs to the plan, and height at the end. The numbers are in shared/Rides.
local Run = game:GetService("ReplicatedStorage").Run
local Furniture = require(Run.Furniture)
local Rides = require(Run.Rides)
local Ground = require(script.Parent.Ground)

local Funland = {}

local CELL, HALF = 40, 180
Funland.Gate = 42 -- z of the entrance
Funland.Wheel = 120
Funland.Apart = 22 -- studs of track from one post to the next
Funland.Posted = 13.5 -- and how high it has to run there

function Funland.lay(random: any, land: any, board: any, put: (...any) -> (), key: (number, number) -> number): { any }?
	local first = nil
	for c = 1, 9 do
		if board.at[key(c, 2)] == false then
			first = first or c
		end
	end
	if not first then
		return nil
	end
	local middle = (first - 1 + land.wide / 2) * CELL - HALF
	put(board, "Entrance", 4, 1, 3, 1, true)
	put(board, land.landmark, 5, 3, 1, 2, true)
	for r = 1, land.deep do
		for c = first, first + land.wide - 1 do
			if board.at[key(c, r)] == false then
				put(board, if r <= 4 then "Street" elseif r >= 7 then "Back" else land.rest, c, r, 1, 1, true)
			end
		end
	end
	for _, room in board.rooms do
		room.full = true -- rides and the track run right through the squares
	end

	local function flip(): number
		return random:NextInteger(0, 1) * 2 - 1
	end
	local side, way, left, back, offset = flip(), flip(), flip(), flip(), flip() * random:NextInteger(66, 78)
	local ring = Rides.ring(middle - side * 8, way)
	local track: Rides.Track = { ring = ring, first = offset, long = Rides.round() }
	local front = random:NextInteger(-4, 4)
	local rides: { Rides.Ride } = {
		{ kind = "Coaster", x = ring.x + offset * way, z = ring.near, outX = 0, outZ = -1, queue = { 0, 17 }, bear = { -13, 17 }, lever = Rides.Levers.Coaster },
		{ kind = "Wheel", x = 0, z = Funland.Wheel, outX = 0, outZ = -1, queue = { 0, 11 }, bear = nil, lever = Rides.Levers.Wheel },
		{ kind = "Bumpers", x = middle + left * 102, z = 108 + front, outX = -left, outZ = 0, queue = { 0, 27 }, bear = { -14, 26 }, lever = Rides.Levers.Bumpers },
		{ kind = "Flume", x = middle + side * Rides.Flume.edge, z = Rides.Flume.from, outX = -side, outZ = 0, lever = Rides.Levers.Flume },
		{ kind = "Cups", x = middle - left * 92, z = 104 - front, outX = left, outZ = 0, queue = { 0, 20 }, bear = nil, lever = Rides.Levers.Cups },
		{ kind = "Ghost", x = ring.x + back * 62, z = 246, outX = 0, outZ = -1, queue = { 0, 35 }, bear = { -15, 33 }, lever = Rides.Levers.Ghost },
	}
	local stalls: { Rides.Stall }, prizes = {}, { "Snack", "Balloon", "Bear" }
	random:Shuffle(prizes)
	local third = flip()
	for i, at in { { -1, 66 }, { 1, 66 }, { third, 94 } } do
		stalls[i] = { kind = "PrizeStall", x = at[1] * 25, z = at[2], outX = -at[1], outZ = 0, prize = prizes[i] }
	end
	local vault: Rides.Stall = { kind = "GrandStall", x = ring.x - back * random:NextInteger(66, 88), z = 268, outX = 0, outZ = -1, prize = "Treasure" }

	local posts = {}
	local t = 0
	while t < track.long do
		local x, high, z = Rides.track(track, t)
		if high >= Funland.Posted then
			table.insert(posts, { x = x, z = z, t = t, high = high })
			t += Funland.Apart
		else
			t += 2
		end
	end
	board.rides = {
		middle = middle, side = side, rides = rides, stalls = stalls, vault = vault, track = track, flume = { x = middle + side * Rides.Flume.edge, side = side }, posts = posts,
		doors = {},
	} :: Rides.Plan
	return {}
end

-- Everything that belongs to the plan. add: puts a piece down without asking. doors: where nothing else may stand.
function Funland.fixed(random: any, board: any, add: (string, number, number, number, number) -> (), doors: { any }, key: (number, number) -> number)
	local park: Rides.Plan = board.rides
	local function room(x: number, z: number): number
		local there = board.at[key(math.floor((x + HALF) / CELL) + 1, math.clamp(math.floor(z / CELL) + 1, 1, 8))]
		return if there then there.id else 1
	end
	local function free(x: number, z: number, w: number, d: number)
		table.insert(doors, { x = x, z = z, w = w, d = d })
		table.insert(park.doors, { x = x, z = z, w = w, d = d })
	end
	local function around(at: any, u: number, v: number, w: number, d: number) -- w along its front
		local x, z = Rides.spot(at, u, v)
		free(x, z, if at.outZ ~= 0 then w else d, if at.outZ ~= 0 then d else w)
	end
	local function stand(kind: string, at: any, u: number, v: number)
		local x, z = Rides.spot(at, u, v)
		add(kind, x, z, Rides.turn(at), room(x, z))
	end

	add("ParkGate", 0, Funland.Gate, math.pi, 1)
	local till = random:NextInteger(0, 1) * 2 - 1
	add("InfoDesk", till * 42, 32, math.pi, room(till * 42, 32))
	free(till * 42, 26, 14, 12)

	for _, ride in park.rides do
		local queue = ride.queue
		if queue then
			around(ride, queue[1], queue[2] + 8, 22, 30)
		end
		if ride.bear then
			stand("HeightBear", ride, ride.bear[1], ride.bear[2])
		end
		around(ride, ride.lever[1], ride.lever[2] + 1, 9, 9)
		if ride.kind == "Coaster" then
			stand("RideStation", ride, 0, Rides.Platform)
		elseif ride.kind == "Wheel" then
			stand("BigWheel", ride, 0, 0)
			around(ride, 0, 0, 56, 22)
		elseif ride.kind == "Bumpers" then
			stand("BumperHall", ride, 0, 0)
			around(ride, 0, 0, 62, 60)
		elseif ride.kind == "Cups" then
			stand("TeacupRide", ride, 0, 0)
			around(ride, 0, 0, 42, 42)
		elseif ride.kind == "Ghost" then
			stand("GhostFront", ride, 0, 20)
			stand("GhostHall", ride, 0, -5)
			around(ride, 0, 6, 46, 74)
		end
	end

	-- The other station, and what keeps people from walking under a train that runs low.
	local track = park.track
	local half = track.long / 2
	local ax, _, az = Rides.track(track, half)
	local other = { x = ax, z = az, outX = 0, outZ = -1 }
	stand("RideStation", other, 0, Rides.Platform)
	around(other, 0, 12, 34, 20)
	for _, home in { 0, half } do
		for _, off in { -27, -19, 19, 27 } do
			local x, _, z, dx, dz = Rides.track(track, home + off)
			add("CoasterSkirt", x, z, if math.abs(dx) > 0.7 then 0 else math.pi / 2, room(x, z))
			local _ = dz
		end
	end
	for _, post in park.posts do
		add("CoasterPost", post.x, post.z, 0, room(post.x, post.z))
	end
	local ring = track.ring
	for _, z in { ring.near, ring.far } do
		free(ring.x, z, ring.half * 2 + 12, 12)
	end
	for _, side in { -1, 1 } do
		free(ring.x + side * ring.half, (ring.near + ring.far) / 2, 12, ring.far - ring.near)
	end

	-- The flume closes its whole edge, so nobody gets lost behind it.
	local flume, row = park.flume, Rides.Flume
	for t = 6, row.long - 12, 12 do
		local z = row.from - t
		if t < 72 or t > 168 then
			add("FlumeBase", flume.x, z, 0, room(flume.x, z))
		end
	end
	for z = row.from - 84, row.from - 156, -24 do
		add("FlumeRock", flume.x, z, 0, room(flume.x, z))
	end
	local poolX = flume.x - flume.side * 4
	add("FlumePool", poolX, row.pool - 8, 0, room(poolX, row.pool - 8))
	free(flume.x - flume.side * 14, row.from - 2, 22, 26) -- the dock
	free(flume.x - flume.side * 22, row.pool - 6, 22, 34) -- and where it comes ashore

	for _, stall in park.stalls do
		stand(stall.kind, stall, 0, 0)
		around(stall, 0, 11, 20, 10)
	end
	-- Low hedges behind the cups, the wheel and the stalls and beside the gate, with ways between them.
	local function hedge(at: any, u: number, v: number, along: boolean?)
		local x, z = Rides.spot(at, u, v)
		add("ParkHedge", x, z, Rides.turn(at) + (if along then math.pi / 2 else 0), room(x, z))
	end
	local cups, wheel = Rides.find(park, "Cups"), Rides.find(park, "Wheel")
	for _, side in { -1, 1 } do
		hedge(cups, side * 9, -25)
		hedge(cups, side * 25, -9, true)
		hedge(wheel, side * 15, -15)
		hedge(wheel, side * 26.5, -15)
		hedge({ x = 0, z = Funland.Gate, outX = 0, outZ = -1 }, side * 27, 0)
	end
	for i = 1, 2 do -- behind the third one people queue
		hedge(park.stalls[i], 0, -9.5)
	end
	stand(park.vault.kind, park.vault, 0, 0)
	stand("PrizeBell", park.vault, 19, 3)
	around(park.vault, 6, 14, 42, 16)
	free(0, 80, 30, 78) -- the street
end

-- Rain that stayed on the paving: near lamps and the wheel, flat on the ground, and never where somebody has something to do. Only looks.
Funland.Puddles = { most = 9, apart = 22, wide = 6 }
function Funland.puddles(seed: number, plan: any)
	local row, park: Rides.Plan = Funland.Puddles, plan.rides
	local random, list, lamps = Random.new(seed + 4711), {}, {}
	for _, piece in plan.pieces do
		if piece.kind == "BulbLamp" and plan.rooms[piece.room].kind ~= "Back" then
			table.insert(lamps, { piece.x, piece.z })
		end
	end
	random:Shuffle(lamps)
	for _, u in { -14, 14, 0 } do
		table.insert(lamps, 1, { u, Funland.Wheel - 15 })
	end
	local function free(x: number, z: number): boolean
		if x == 0 or z < 8 or z > 232 or math.abs(x - park.middle) > 150 or Rides.off(park, x, z, row.wide) then
			return false
		end
		for _, ride in park.rides do
			local lx, lz = Rides.spot(ride, ride.lever[1], ride.lever[2] + 2)
			if (lx - x) ^ 2 + (lz - z) ^ 2 < 10 ^ 2 then
				return false
			end
		end
		for _, thing in plan.things do
			if math.abs(thing.x - x) < thing.w / 2 + row.wide - 1 and math.abs(thing.z - z) < thing.d / 2 + row.wide - 1 then
				return false
			end
		end
		for _, spots in { plan.loot, plan.food, plan.hides } do
			for _, spot in spots do
				if (spot.x - x) ^ 2 + (spot.z - z) ^ 2 < (row.wide + 1.5) ^ 2 then
					return false
				end
			end
		end
		for _, one in list do
			if (one.x - x) ^ 2 + (one.z - z) ^ 2 < row.apart ^ 2 then
				return false
			end
		end
		return true
	end
	for _, lamp in lamps do
		for _ = 1, 14 do
			if #list >= row.most then
				break
			end
			local turn, far = random:NextNumber(0, 2 * math.pi), random:NextNumber(6, 13)
			local x, z = lamp[1] + math.sin(turn) * far, lamp[2] + math.cos(turn) * far
			if free(x, z) then
				table.insert(list, { x = x, z = z, turn = random:NextNumber(0, 2 * math.pi), size = random:NextNumber(0.75, 1.08) })
				break
			end
		end
	end
	park.puddles = list
end

-- May something lie here that only looks nice?
function Funland.clear(park: Rides.Plan, box: any): boolean
	for _, door in park.doors do
		if math.abs(box.x - door.x) < (box.w + door.w) / 2 and math.abs(box.z - door.z) < (box.d + door.d) / 2 then
			return false
		end
	end
	return true
end

-- A park is paved, so it is level. Only its edge rises.
function Funland.height(seed: number, land: any, flats: { any }): (number, number) -> number
	table.clear(flats)
	table.insert(flats, { x = 0, z = 160, w = 400, d = 380, level = 0, soft = 10 })
	return Ground.new(seed, land.ground, flats)
end

Funland.High = Furniture.List.CoasterPost.h
return Funland
