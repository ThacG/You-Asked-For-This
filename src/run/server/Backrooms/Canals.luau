--!strict
-- Finds the ways of the pool's canals through a finished floor plan: from a few far rooms to the deep basin, and from its shallow end to the
-- door of the capsule. They run through the middle of cells and of openings that never move, so they close nothing. Pure rules in map space.
-- What the water does is in shared/Pool, the slides come later, see Slides.
local Pool = require(game:GetService("ReplicatedStorage").Run.Pool)
local Layout = require(script.Parent.Parent.Shop.Layout)

local Canals = {}

local CELL, HALF = Layout.Cell, Layout.Half
Canals.Far = 2 -- rooms with a canal besides the one with the wave machine
Canals.Steps = 4 -- cells from there to the water at most
Canals.Long = 700 -- studs of canal in one building at most

type Edge = { from: number, to: number, link: any? }

local function key(c: number, r: number): number
	return r * 100 + c
end
local function centre(id: number): (number, number)
	return (id % 100 - 0.5) * CELL - HALF, (id // 100 - 0.5) * CELL
end

-- rooms, links: from Maze. fixed: how many of the links never move. Nothing if the basin has no way out towards the capsule.
function Canals.lay(random: Random, rooms: { any }, links: { any }, fixed: number): (Pool.Net?, string?)
	local cells: { [number]: any }, hall, waves = {}, nil :: any, nil :: any
	for _, room in rooms do
		for c = room.c, room.c + room.w - 1 do
			for r = room.r, room.r + room.h - 1 do
				cells[key(c, r)] = room
			end
		end
		hall = if room.kind == "Hall" then room else hall
		waves = if room.kind == "Waiting" then room else waves
	end
	if not hall then
		return nil, "no basin"
	end
	local open: { [number]: any } = {}
	for i = 1, fixed do
		if links[i].kind == "Wide" then
			open[links[i].z * 1000 + links[i].x] = links[i]
		end
	end
	local front = hall.box.z - hall.box.d / 2 -- the wall of the hall on the side of the capsule
	-- From the door outwards. The hall is one place: into it only through its front wall, out of it through any other opening.
	local entrance = key(5, 1)
	local parent: { [number]: number }, gate: { [number]: any } = { [entrance] = 0 }, {}
	local queue, head, exit = { entrance }, 1, nil :: any
	local WAYS = { 1, -1, 100, -100 }
	while head <= #queue do
		local id = queue[head]
		head += 1
		local x, z = centre(id)
		for _, way in WAYS do
			local to = id + way
			local there = cells[to]
			if not there or not there.wide or parent[to] then
				continue
			end
			local nx, nz = centre(to)
			local link = open[(z + nz) / 2 * 1000 + (x + nx) / 2]
			if there ~= cells[id] and not link then
				continue
			end
			if there == hall then
				if not exit and link and link.z == front then
					exit = link
					for c = hall.c, hall.c + hall.w - 1 do
						for r = hall.r, hall.r + hall.h - 1 do
							parent[key(c, r)] = id
							table.insert(queue, key(c, r))
						end
					end
				end
				continue
			end
			parent[to], gate[to] = id, link
			table.insert(queue, to)
		end
	end
	if not exit then
		return nil, "the basin has no way to the capsule"
	end

	local basin = Pool.basin(hall.box)
	local canals: { any } = {}
	local function add(ax: number, az: number, bx: number, bz: number)
		if math.abs(ax - bx) + math.abs(az - bz) > 0.5 then
			table.insert(canals, { a = { x = ax, z = az }, b = { x = bx, z = bz } })
		end
	end
	-- From an opening of the hall to the edge of the basin, as points.
	local function shore(link: any): { Pool.Point }
		if link.along == "X" then
			local into = if link.z < hall.box.z then 1 else -1
			if math.abs(link.x - hall.box.x) < basin.w / 2 then
				return { { x = link.x, z = link.z }, { x = link.x, z = basin.z - into * basin.d / 2 } }
			end
			local side = math.sign(link.x - hall.box.x)
			return { { x = link.x, z = link.z }, { x = link.x, z = link.z + into * 20 }, { x = basin.x + side * basin.w / 2, z = link.z + into * 20 } }
		end
		return { { x = link.x, z = link.z }, { x = basin.x + math.sign(link.x - basin.x) * basin.w / 2, z = link.z } }
	end

	-- Home: from the basin to the first room, and there to one side of the capsule's door.
	local way = shore(exit)
	local id = parent[key(hall.c, hall.r)]
	local points: { Pool.Point } = {}
	for i = #way, 1, -1 do
		table.insert(points, way[i])
	end
	while cells[id].id ~= 1 do
		local x, z = centre(id)
		table.insert(points, { x = x, z = z })
		id = parent[id]
	end
	local last = points[#points] -- in the room before the first one, so its opening lies between the two
	local ex, ez = centre(id)
	local doorX, doorZ = (if last == way[1] then last.x else (last.x + ex) / 2), (if last == way[1] then last.z else (last.z + ez) / 2)
	if last ~= way[1] then
		table.insert(points, { x = doorX, z = doorZ })
	end
	local home, dry: Pool.Point
	if doorZ < CELL - 1 then -- through a side wall
		local side = math.sign(doorX)
		home = { x = side * 23, z = doorZ }
	elseif math.abs(doorX) > 1 then
		local side = math.sign(doorX)
		table.insert(points, { x = doorX, z = 20 })
		home = { x = side * 23, z = 20 }
	else -- straight ahead, so first along the wall. The map hangs on the other side
		table.insert(points, { x = 0, z = 34 })
		table.insert(points, { x = -26, z = 34 })
		home = { x = -26, z = 20 }
	end
	table.insert(points, home)
	dry = { x = math.sign(home.x) * 19, z = 13 }
	for i = 1, #points - 1 do
		add(points[i].x, points[i].z, points[i + 1].x, points[i + 1].z)
	end
	local trunk = #canals

	-- The others lead into the basin, or into a canal that is there already. So now from the basin outwards, through its other openings.
	local reached: { [number]: boolean } = {}
	local trunkCells: { [number]: boolean } = { [entrance] = true }
	id = parent[key(hall.c, hall.r)]
	while id ~= 0 do
		trunkCells[id] = true
		id = parent[id]
	end
	parent, gate, queue, head = {}, {}, {}, 1
	for c = hall.c, hall.c + hall.w - 1 do
		for r = hall.r, hall.r + hall.h - 1 do
			parent[key(c, r)] = 0
			table.insert(queue, key(c, r))
		end
	end
	while head <= #queue do
		local id = queue[head]
		head += 1
		local x, z = centre(id)
		for _, way in WAYS do
			local to = id + way
			local there = cells[to]
			if not there or not there.wide or parent[to] or there.id == 1 or trunkCells[to] then
				continue
			end
			local nx, nz = centre(to)
			local link = open[(z + nz) / 2 * 1000 + (x + nx) / 2]
			if link ~= exit and (link or there == cells[id]) then
				parent[to], gate[to] = id, link
				table.insert(queue, to)
			end
		end
	end
	local function stretch(from: number): boolean
		local id, list, entry = from, {}, nil :: any
		while true do
			local x, z = centre(id)
			table.insert(list, { x = x, z = z })
			if reached[id] then
				break
			end
			local to = parent[id]
			if not to or to == 0 then
				return false
			elseif cells[to] == hall then
				entry = gate[id]
				break
			end
			id = to
		end
		if #list < 2 and not entry then
			return false
		end
		id = from
		while id and id ~= 0 and cells[id] ~= hall and not reached[id] do
			reached[id] = true
			id = parent[id]
		end
		if entry then
			for _, point in shore(entry) do
				table.insert(list, point)
			end
		end
		for i = 1, #list - 1 do
			add(list[i].x, list[i].z, list[i + 1].x, list[i + 1].z)
		end
		return true
	end
	local spread: Pool.Rect? = nil
	if waves then
		local best, near = nil :: number?, math.huge
		for c = waves.c, waves.c + waves.w - 1 do
			for r = waves.r, waves.r + waves.h - 1 do
				local at, far = key(c, r), 0
				local step = at
				while parent[step] and parent[step] ~= 0 and cells[step] == waves do
					step, far = parent[step], far + 1
				end
				if parent[at] and far < near then
					best, near = at, far
				end
			end
		end
		if not best then
			return nil, "nobody gets to the waves"
		end
		local x, z = centre(best)
		if not stretch(best) then
			return nil, "no canal from the waves"
		end
		spread = { x = waves.box.x, z = waves.box.z, w = Pool.Spread, d = Pool.Spread }
		add(waves.box.x, waves.box.z, waves.box.x, z) -- from the middle of the room into it
		add(waves.box.x, z, x, z)
	end
	local far = {}
	for id in parent do
		local room, cell, steps = cells[id], id, 0
		while cells[cell] ~= hall and not reached[cell] do
			cell, steps = parent[cell], steps + 1
		end
		if steps <= Canals.Steps and room ~= hall and room ~= waves and room.id ~= 1 and room.kind ~= "Corridor" and parent[id] and not reached[id] then
			table.insert(far, id)
		end
	end
	table.sort(far)
	random:Shuffle(far)
	local count = 0
	local used: { [any]: boolean } = {}
	for _, id in far do
		if count < Canals.Far and not used[cells[id]] and not reached[id] and stretch(id) then
			used[cells[id]] = true
			count += 1
		end
	end
	if count == 0 then
		return nil, "only one canal"
	end

	-- Straight on is one piece. rest: how far it is from its end to the capsule.
	local i = 1
	while i <= #canals do
		local one, next = canals[i], canals[i + 1]
		if next and i ~= trunk and next.a.x == one.b.x and next.a.z == one.b.z and math.sign(next.b.x - next.a.x) == math.sign(one.b.x - one.a.x) and math.sign(next.b.z - next.a.z) == math.sign(one.b.z - one.a.z) then
			one.b = next.b
			table.remove(canals, i + 1)
			if i < trunk then
				trunk -= 1
			end
		else
			i += 1
		end
	end
	local total = 0
	for _, one in canals do
		one.dx, one.dz = math.sign(one.b.x - one.a.x), math.sign(one.b.z - one.a.z)
		one.long = math.abs(one.b.x - one.a.x) + math.abs(one.b.z - one.a.z)
		total += one.long
		local wide = Pool.Canal.wide
		one.x, one.z = (one.a.x + one.b.x) / 2, (one.a.z + one.b.z) / 2 -- half its width further at both ends, which fills the corners and reaches into the basin
		one.w, one.d = if one.dx ~= 0 then one.long + wide else wide, if one.dz ~= 0 then one.long + wide else wide
	end
	if total > Canals.Long then
		return nil, "too much canal"
	end
	for _ = 1, #canals do -- a few rounds settle it, because every canal ends in another one, in the basin or at home
		for _, one in canals do
			local rest = math.huge
			if one.b.x == home.x and one.b.z == home.z then
				rest = 0
			elseif Pool.within(basin, one.b.x, one.b.z, 0.1) then
				rest = 1000
			else
				for _, other in canals do
					if other ~= one and other.rest and Pool.within(other, one.b.x, one.b.z, 0.1) and (other.b.x ~= one.b.x or other.b.z ~= one.b.z) then
						rest = math.min(rest, math.max(0, (other.b.x - one.b.x) * other.dx + (other.b.z - one.b.z) * other.dz) + other.rest)
					end
				end
			end
			one.rest = if rest < math.huge then rest else one.rest
		end
	end
	for _, one in canals do
		if not one.rest then
			return nil, "a canal that ends nowhere"
		end
	end

	-- The duck swims from the basin along the longest of the others and back.
	local tower = if random:NextInteger(0, 1) == 1 then 1 else -1
	local duck: { Pool.Point } = { { x = basin.x, z = basin.z + 6 } }
	local start = nil :: any
	for _, one in canals do
		if one.rest >= 1000 and (not start or one.rest + one.long > start.rest + start.long) then
			start = one
		end
	end
	local trail: { Pool.Point } = {}
	local at = start
	while at do
		if #trail == 0 then
			table.insert(trail, at.a)
		end
		table.insert(trail, at.b)
		local next = nil :: any
		for _, other in canals do
			if other ~= at and at.rest > 1000 and Pool.within(other, at.b.x, at.b.z, 0.1) and other.rest < at.rest and (other.b.x ~= at.b.x or other.b.z ~= at.b.z) and (not next or other.rest < next.rest) then
				next = other
			end
		end
		at = next
	end
	if #trail > 0 then -- into the basin and to its middle, one axis at a time
		local edge = trail[#trail]
		if math.abs(edge.x - basin.x) < basin.w / 2 - 0.5 then
			table.insert(duck, { x = edge.x, z = basin.z + 6 })
		else
			table.insert(duck, { x = basin.x, z = edge.z })
		end
		for i = #trail, 1, -1 do
			table.insert(duck, trail[i])
		end
	end
	local long = 0
	for i = 1, #duck - 1 do
		long += math.abs(duck[i + 1].x - duck[i].x) + math.abs(duck[i + 1].z - duck[i].z)
	end

	local back = basin.z + basin.d / 2
	local function ladder(x: number, z: number, dx: number, dz: number): any -- dx, dz: into the water
		return { x = x, z = z, dx = dx, dz = dz }
	end
	return {
		hall = hall.id, basin = basin, tower = tower, exit = way[#way], canals = canals, waves = waves and waves.id, spread = spread, home = home, dry = dry,
		pump = { x = basin.x, z = back + 1 + Pool.Pump.d / 2, w = Pool.Pump.w, d = Pool.Pump.d }, door = { x = basin.x, z = back }, plug = { x = basin.x, z = basin.z + 13 },
		ladders = {
			ladder(basin.x - 22, back, 0, -1), ladder(basin.x + 22, back, 0, -1),
			ladder(basin.x + tower * basin.w / 2, basin.z + 19, -tower, 0), ladder(basin.x - tower * basin.w / 2, basin.z + 10, tower, 0),
			ladder(basin.x - tower * basin.w / 2, basin.z - 10, tower, 0),
		},
		duck = duck, duckLong = long, slides = {},
	} :: any
end

return Canals
