--!strict
-- Finds the ways of the airport's belts through a finished floor plan, before its doors are chosen. Pure rules in map space.
-- Every cell of 40 studs has four points, 13 from its middle. A belt goes from point to point: along a wall, through one, or on into the
-- next cell of the same room. So it always hugs the walls. Those it runs along stay closed, so no opening is ever behind a belt.
-- The sixth belt comes first, because there are few ways to the check-in. The others start at the carousel and grow outwards, and one
-- may join another instead of going all the way, as in a real airport.
local Belts = require(game:GetService("ReplicatedStorage").Run.Belts)
local Layout = require(script.Parent.Parent.Shop.Layout)

local Conveyors = {}

local CELL, GRID, HALF = Layout.Cell, Layout.Grid, Layout.Half
local OFF, COLUMNS = 13, GRID * 2
Conveyors.Count = 5
Conveyors.Far = 75 -- a belt is at least this long
Conveyors.Narrow = 14 -- an opening beside a curtain. The biggest hunter still fits, see Layout.Width
Conveyors.Tries, Conveyors.Wishes = 4, 10 -- other ways through the same rooms, and ends to try for each belt
Conveyors.Loops = 12 -- so many ways round are left for the building, half of them for the walls that move
Conveyors.Wall = 90 -- what it costs to take a wall where an opening could have been, in studs

type Node = number

local function id(i: number, j: number): Node
	return j * 100 + i
end
local function at(node: Node): (number, number) -- in map space
	local i, j = node % 100, node // 100
	return (i // 2 + 0.5) * CELL - HALF + (if i % 2 == 0 then -OFF else OFF), (j // 2 + 0.5) * CELL + (if j % 2 == 0 then -OFF else OFF)
end

local function shuffle<T>(random: Random, list: { T }): { T }
	for i = #list, 2, -1 do
		local j = random:NextInteger(1, i)
		list[i], list[j] = list[j], list[i]
	end
	return list
end

-- The second answer is about openings, by z * 400 + x as in Maze.connect: 0 where there can be none, and how wide where a belt goes
-- through the same wall beside them.
function Conveyors.lay(random: Random, rooms: { any }): (Belts.Net?, { [number]: number })
	local cell: { [number]: any }, shut: { [number]: number } = {}, {}
	local hall: any = nil
	for _, room in rooms do
		for c = room.c, room.c + room.w - 1 do
			for r = room.r, room.r + room.h - 1 do
				cell[r * 100 + c] = room
			end
		end
		hall = if room.kind == "Hall" then room else hall
	end
	local function roomOf(node: Node): any
		return cell[(node // 100 // 2 + 1) * 100 + node % 100 // 2 + 1]
	end
	local function room(x: number, z: number): number
		local one = cell[(math.floor(z / CELL) + 1) * 100 + math.floor((x + HALF) / CELL) + 1]
		return if one then one.id else 0
	end

	-- Can a belt go from this point to the next one? i and j count points, one of the two grows by one. The second answer is the wall it
	-- runs beside, if there is one with a room behind it, because no opening can be there any more.
	local function edge(a: Node, b: Node): (boolean, number?)
		if b < a then
			a, b = b, a
		end
		local one, two = roomOf(a), roomOf(b)
		if not one or not two then
			return false, nil
		end
		local i, j, alongX = a % 100, a // 100, b - a == 1
		local cx, cz = (i // 2 + 0.5) * CELL - HALF, (j // 2 + 0.5) * CELL
		if (if alongX then i else j) % 2 == 0 then -- beside a wall of its own cell
			local wx, wz = if alongX then cx else cx + (if i % 2 == 0 then -20 else 20), if alongX then cz + (if j % 2 == 0 then -20 else 20) else cz
			local beyond = cell[(math.floor((wz + (if alongX then (if j % 2 == 0 then -1 else 1) else 0)) / CELL) + 1) * 100 + math.floor((wx + HALF + (if alongX then 0 else (if i % 2 == 0 then -1 else 1))) / CELL) + 1]
			return beyond ~= one and not (wx == 0 and wz == 0), if beyond then wz * 400 + wx else nil
		end
		if one == two then -- along the edge of a big room, never across its middle
			local c, r = i // 2 + 1 + (if alongX then 0 elseif i % 2 == 0 then -1 else 1), j // 2 + 1 + (if not alongX then 0 elseif j % 2 == 0 then -1 else 1)
			return cell[r * 100 + c] ~= one and cell[(r + (if alongX then 0 else 1)) * 100 + c + (if alongX then 1 else 0)] ~= one, nil
		end
		return true, nil
	end
	-- How many walls two rooms share, and how many rooms with a wide way each room has beside it. A belt never takes the last way but one.
	local shared: { [number]: number }, beside: { [number]: number }, between: { [number]: { number } } = {}, {}, {}
	local function pair(a: number, b: number): number
		return math.min(a, b) * 1000 + math.max(a, b)
	end
	for c = 1, GRID do
		for r = 1, GRID do
			local one = cell[r * 100 + c]
			for _, step in { { 1, 0 }, { 0, 1 } } do
				local two = cell[(r + step[2]) * 100 + c + step[1]]
				if one and two and one ~= two and (one.wide or two.wide) then
					local key = pair(one.id, two.id)
					between[if step[1] == 1 then (r * CELL - 20) * 400 + c * CELL - HALF else r * CELL * 400 + c * CELL - HALF - 20] = { one.id, two.id }
					if not shared[key] then
						beside[one.id], beside[two.id] = (beside[one.id] or 0) + (if two.wide then 1 else 0), (beside[two.id] or 0) + (if one.wide then 1 else 0)
					end
					shared[key] = (shared[key] or 0) + 1
				end
			end
		end
	end
	local ways, wide = 0, 0 -- pairs of wide rooms side by side, and wide rooms
	for key in shared do
		ways += if rooms[key // 1000].wide and rooms[key % 1000].wide then 1 else 0
	end
	for _, one in rooms do
		wide += if one.wide then 1 else 0
	end
	local function least(room: number): number
		return if rooms[room].wide and room > 1 then 2 else 1
	end
	if ways < wide + Conveyors.Loops then
		return nil, shut
	end
	for _, one in rooms do
		if (beside[one.id] or 0) < least(one.id) then
			return nil, shut
		end
	end
	-- Could this wall stay closed for good?
	local function spare(wall: number): boolean
		local two = between[wall]
		return shut[wall] == 0 or not two or shared[pair(two[1], two[2])] > 1 or (ways > wide + Conveyors.Loops and beside[two[1]] > least(two[1]) and beside[two[2]] > least(two[2]))
	end
	local function take(wall: number, back: boolean?) -- back: give it back
		local two = between[wall]
		if two and (shut[wall] == 0) == (back == true) then
			local key, one = pair(two[1], two[2]), if back then 1 else -1
			shut[wall] = if back then nil else 0
			local before = shared[key]
			shared[key] += one
			if before == 0 or shared[key] == 0 then
				ways += if rooms[two[1]].wide and rooms[two[2]].wide then one else 0
				beside[two[1]] += if rooms[two[2]].wide then one else 0
				beside[two[2]] += if rooms[two[1]].wide then one else 0
			end
		end
	end
	-- With one room in the way, does everybody still get nearly everywhere? The same question as routes in Maze asks.
	local function sound(): boolean
		local near: { { number } } = {}
		for i = 1, #rooms do
			near[i] = {}
		end
		for key, walls in shared do
			if walls > 0 then
				local a, b = key // 1000, key % 1000
				table.insert(near[a], b)
				table.insert(near[b], a)
			end
		end
		for skip = 0, #rooms do
			if skip == 1 or (skip > 1 and (not rooms[skip].wide or (#near[1] == 1 and near[1][1] == skip))) then
				continue
			end
			local seen, stack, big, all = { [1] = true, [skip] = true }, { 1 }, 0, 0
			while #stack > 0 do
				local here = table.remove(stack) :: number
				all += 1
				if rooms[here].wide then
					big += 1
					for _, to in near[here] do
						if not seen[to] then
							seen[to] = true
							table.insert(stack, to)
						end
					end
				end
			end
			if skip == 0 then
				if all < #rooms then
					return false
				end
			elseif wide - 1 - big > wide / 4 or #rooms - 1 - all > #rooms / 4 then
				return false
			end
		end
		return true
	end
	-- Is there room for all the corners of this way? points: from end to end.
	local function smooth(points: { Belts.Point }): boolean
		local long, bends = 0, 0
		for i = 2, #points do
			local a, b, c = points[i - 1], points[i], points[i + 1]
			long += math.abs(b.x - a.x) + math.abs(b.z - a.z)
			if not c or not ((a.x == b.x and b.x == c.x) or (a.z == b.z and b.z == c.z)) then
				if long < Belts.Turn * ((if bends > 0 then 1 else 0) + (if c then 1 else 0)) then
					return false
				end
				long, bends = 0, bends + 1
			end
		end
		return true
	end
	-- Takes the walls of a whole way, if all of them can be spared at once.
	local function whole(from: Node, before: { [Node]: Node }): boolean
		local got: { number } = {}
		local node = from
		while before[node] do
			local _, wall = edge(node, before[node])
			if wall and shut[wall] ~= 0 then
				if not spare(wall) then
					for _, one in got do
						take(one, true)
					end
					return false
				end
				take(wall)
				table.insert(got, wall)
			end
			node = before[node]
		end
		if #got > 0 and not sound() then
			for _, one in got do
				take(one, true)
			end
			return false
		end
		return true
	end
	local inner: { [Node]: boolean }, ports: { [Node]: { number } } = {}, {} -- the points under the carousel, and those in front of it
	local hx, hz = hall.box.x, hall.box.z
	for i = 0, COLUMNS - 1 do
		for j = 0, COLUMNS - 1 do
			local node = id(i, j)
			local x, z = at(node)
			local u, v = x - hx, z - hz
			if math.abs(u) == 7 and math.abs(v) == 7 then
				inner[node] = true
			elseif math.abs(u) == 7 and math.abs(v) == 33 then
				ports[node] = { 0, math.sign(v), u }
			elseif math.abs(v) == 7 and math.abs(u) == 33 then
				ports[node] = { math.sign(u), 0, v }
			end
		end
	end
	local taken: { [Node]: number } = {}
	local function usable(node: Node): boolean
		local one = roomOf(node)
		return one ~= nil and one.wide and one.id > 1 and not inner[node]
	end

	local steps: { [Node]: { { to: Node, by: number, long: number, wall: number? } } } = {} -- looked up once, because this is asked often
	for i = 0, COLUMNS - 1 do
		for j = 0, COLUMNS - 1 do
			local here = id(i, j)
			steps[here] = {}
			for _, by in if usable(here) then { 1, -1, 100, -100 } else {} do
				local to = here + by
				if to >= 0 and to % 100 < COLUMNS and to // 100 < COLUMNS and usable(to) then
					local fine, wall = edge(here, to)
					if fine then
						local low = math.min(here, to)
						table.insert(steps[here], { to = to, by = by, long = if (if math.abs(by) == 1 then low % 100 else low // 100) % 2 == 0 then 26 else 14, wall = wall })
					end
				end
			end
		end
	end

	local function spoke(port: { number }): Belts.Point -- where a belt goes under the edge of the carousel
		return { x = hx + port[1] * 17 + math.abs(port[2]) * port[3], z = hz + port[2] * 17 + math.abs(port[1]) * port[3] }
	end

	-- Every point that is reached from these, and where it is reached from.
	local function spread(from: { { any } }): ({ [Node]: number }, { [Node]: Node }, { Node })
		local cost: { [Node]: number }, before: { [Node]: Node }, done, order = {}, {}, {}, {}
		local open: { Node } = {}
		local function entering(node: Node): number? -- the step that led here. In front of the carousel it is the one away from it
			local port = ports[node]
			return if before[node] then node - before[node] elseif port then port[1] + port[2] * 100 else nil
		end
		for _, one in from do
			cost[one[1]] = one[2]
			table.insert(open, one[1])
		end
		while #open > 0 do
			local best = 1
			for k = 2, #open do
				if cost[open[k]] < cost[open[best]] then
					best = k
				end
			end
			local here = table.remove(open, best) :: Node
			if done[here] then
				continue
			end
			done[here] = true
			table.insert(order, here)
			-- Two corners need 16 studs from one to the next, and a step through a wall is only 14 long.
			local way, last = entering(here), before[here]
			local early = way ~= nil and last ~= nil and entering(last) ~= nil and entering(last) ~= way and (math.min(here, last) // (if math.abs(way) == 1 then 1 else 100)) % 2 == 1
			for _, step in steps[here] do
				local to, wall = step.to, step.wall
				if not done[to] and not taken[to] and not (early and step.by ~= way) and (not wall or spare(wall)) then
					local new = cost[here] + step.long + (if wall and shut[wall] ~= 0 then Conveyors.Wall else 0) + (if before[here] and here - before[here] ~= step.by then 6 else 0)
					if not cost[to] or new < cost[to] then
						cost[to], before[to] = new, here
						table.insert(open, to)
					end
				end
			end
		end
		return cost, before, order
	end

	local net: Belts.Net = { hall = hall.id, x = hx, z = hz, belts = {}, pieces = {}, holes = {}, out = { dx = 0, dz = 0, side = 0 }, landing = { x = 0, z = 0 } }
	local corner: { [Node]: boolean } = {} -- where a belt turns or begins. Another one cannot join it there, its rubber would not meet the other
	-- Notes a belt down. nodes: in the direction it runs. first, last: what comes before and after them.
	local function add(nodes: { Node }, to: string, first: Belts.Point?, last: Belts.Point?)
		local number = #net.belts + 1
		local all: { Belts.Point } = {}
		if first then
			table.insert(all, first)
		end
		for _, node in nodes do
			local x, z = at(node)
			table.insert(all, { x = x, z = z })
		end
		if last then
			table.insert(all, last)
		end
		local path: { Belts.Point }, long = {}, 0
		for i, point in all do
			local a, b = all[i - 1], all[i + 1]
			if a then
				long += math.abs(point.x - a.x) + math.abs(point.z - a.z)
			end
			if not a or not b or not ((a.x == point.x and point.x == b.x) or (a.z == point.z and point.z == b.z)) then
				table.insert(path, point)
			end
		end
		for i = 2, #path - 1 do
			for _, node in nodes do
				local x, z = at(node)
				corner[node] = corner[node] or (x == path[i].x and z == path[i].z)
			end
		end
		corner[nodes[1]] = true
		for i = 1, #nodes do
			taken[nodes[i]] = number
			local next = nodes[i + 1]
			local _, wall = nil, nil :: number?
			if next then
				_, wall = edge(nodes[i], next)
			end
			if wall then
				take(wall)
			end
			if next and roomOf(nodes[i]) ~= roomOf(next) then
				local ax, az = at(nodes[i])
				local bx, bz = at(next)
				local alongX = ax == bx -- the wall lies across the belt
				table.insert(net.holes, { belt = number, x = (ax + bx) / 2, z = (az + bz) / 2, w = if alongX then Belts.Wide else 1, d = if alongX then 1 else Belts.Wide, along = if alongX then "X" else "Z" })
			end
		end
		table.insert(net.belts, { id = number, from = if first then hall.id else roomOf(nodes[1]).id, to = to, path = path, long = long })
		for _, piece in Belts.pieces(number, path, room) do
			table.insert(net.pieces, piece)
		end
	end

	-- The sixth belt, to one side of the check-in.
	local starts = {}
	for node in ports do
		table.insert(starts, node)
	end
	table.sort(starts)
	local sources = {}
	for _, node in starts do
		table.insert(sources, { node, random:NextInteger(0, 20) })
	end
	local cost, before = spread(sources)
	local ends: { Node } = {}
	for _, i in shuffle(random, { 6, 7, 10, 11 }) do -- cells 4 and 6, never in front of the doors
		local node = id(i, 2)
		local x = at(node)
		if math.abs(x) > 23 and cost[node] and usable(node) then
			table.insert(ends, node)
		end
	end
	table.sort(ends, function(a, b)
		return cost[a] < cost[b]
	end)
	local goal = nil :: Node?
	local function trail(from: Node, before: { [Node]: Node }): { Belts.Point } -- the points of a way, to where the rubber ends
		local list: { Belts.Point }, node = {}, from
		while true do
			local x, z = at(node)
			table.insert(list, { x = x, z = z })
			if not before[node] then
				break
			end
			node = before[node]
		end
		if taken[node] then -- the edge of the belt it joins
			local last, prior = list[#list], list[#list - 1]
			last.x += math.sign(prior.x - last.x) * Belts.Wide / 2
			last.z += math.sign(prior.z - last.z) * Belts.Wide / 2
		else
			table.insert(list, spoke(ports[node]))
		end
		return list
	end
	for _, node in ends do
		local points = trail(node, before)
		table.insert(points, 1, { x = points[1].x, z = 24 })
		if smooth(points) and whole(node, before) then
			goal = node
			break
		end
	end
	if not goal then
		return nil, shut
	end
	local way: { Node } = { goal - 100, goal }
	while before[way[#way]] do
		table.insert(way, before[way[#way]])
	end
	local port = ports[way[#way]]
	local out: { Node } = {}
	for i = #way, 1, -1 do
		table.insert(out, way[i])
	end
	local ex = at(goal)
	net.out = { dx = port[1], dz = port[2], side = port[3] * (port[2] - port[1]) }
	net.landing = { x = ex, z = 20 }
	add(out, "CheckIn", spoke(port), { x = ex, z = 24 })
	local sixth = net.belts[1]
	ports[way[#way]] = nil

	-- The five that bring things.
	local far: { [number]: boolean } = { [hall.id] = true, [1] = true }
	for _ = 1, Conveyors.Count do
		sources = {}
		for _, node in starts do
			if ports[node] and not taken[node] then
				table.insert(sources, { node, if #net.belts == 1 then 0 else 160 })
			end
		end
		for node, belt in taken do
			if belt > 1 and not corner[node] then
				table.insert(sources, { node, 30 })
			end
		end
		table.sort(sources, function(a, b)
			return a[1] < b[1]
		end)
		local cost, before, order = spread(sources)
		local wishes: { { any } } = {}
		for _, node in order do
			local one = roomOf(node)
			if not taken[node] and not far[one.id] and before[node] and cost[node] >= Conveyors.Far then
				-- Far is good, but not always the very furthest. One that comes out of a wall looks best.
				local worth = math.min(cost[node], 220) * random:NextNumber(0.6, 1)
				table.insert(wishes, { node, worth })
			end
		end
		table.sort(wishes, function(a, b)
			return a[2] > b[2]
		end)
		local wish = nil :: Node?
		for k, one in wishes do
			if k > Conveyors.Wishes then
				break
			elseif smooth(trail(one[1], before)) and whole(one[1], before) then
				wish = one[1]
				break
			end
		end
		if not wish then
			return nil, shut
		end
		far[roomOf(wish).id] = true
		local nodes: { Node } = { wish }
		while before[nodes[#nodes]] do
			table.insert(nodes, before[nodes[#nodes]])
		end
		local last = nodes[#nodes]
		if taken[last] then -- it joins that belt at its edge
			table.remove(nodes)
			local x, z = at(last)
			local px, pz = at(nodes[#nodes])
			local _, wall = edge(nodes[#nodes], last)
			if wall then
				take(wall)
			end
			local gap = Belts.Wide / 2
			add(nodes, "Belt", nil, { x = x + math.sign(px - x) * gap, z = z + math.sign(pz - z) * gap })
			if roomOf(nodes[#nodes]) ~= roomOf(last) then
				table.insert(net.holes, { belt = #net.belts, x = (x + px) / 2, z = (z + pz) / 2, w = if x == px then Belts.Wide else 1, d = if x == px then 1 else Belts.Wide, along = if x == px then "X" else "Z" })
			end
		else
			add(nodes, "Ring", nil, spoke(ports[last]))
		end
	end
	-- The one to the check-in is the sixth everywhere else.
	table.remove(net.belts, 1)
	table.insert(net.belts, sixth)
	for _, list in { net.pieces, net.holes } :: { { any } } do
		for _, one in list do
			one.belt = if one.belt == 1 then 6 else one.belt - 1
		end
	end
	for i, belt in net.belts do
		belt.id = i
	end
	for _, hole in net.holes do
		local x = if hole.along == "X" then math.floor((hole.x + HALF) / CELL) * CELL - HALF + 20 else hole.x
		local z = if hole.along == "X" then hole.z else math.floor(hole.z / CELL) * CELL + 20
		shut[z * 400 + x] = shut[z * 400 + x] or Conveyors.Narrow
	end
	return net, shut
end

-- Opens the walls where a belt goes through.
function Conveyors.cut(walls: { Layout.Rect }, holes: { Belts.Hole })
	for _, hole in holes do
		for i = #walls, 1, -1 do
			local wall = walls[i]
			local alongX = wall.w > wall.d
			local off, aside = if alongX then hole.x - wall.x else hole.z - wall.z, if alongX then hole.z - wall.z else hole.x - wall.x
			local long = if alongX then wall.w else wall.d
			if alongX ~= (hole.along == "X") or math.abs(aside) > 0.1 or math.abs(off) + 4 > long / 2 then
				continue
			end
			table.remove(walls, i)
			for _, part in { { -long / 2, off - 4 }, { off + 4, long / 2 } } do
				local middle, size = (part[1] + part[2]) / 2, part[2] - part[1]
				if size > 0.1 then
					table.insert(walls, { x = wall.x + (if alongX then middle else 0), z = wall.z + (if alongX then 0 else middle), w = if alongX then size else 1, d = if alongX then 1 else size })
				end
			end
			break
		end
	end
end

-- What the belts cover, as if nobody could step onto them: with this in the way every room still has to be reached.
function Conveyors.solid(net: Belts.Net): { Layout.Rect }
	local list: { Layout.Rect } = {}
	for _, piece in net.pieces do
		table.insert(list, { x = piece.x, z = piece.z, w = piece.w, d = piece.d, h = Belts.High, room = piece.room, kind = "Belt" } :: any)
	end
	table.insert(list, { x = net.x, z = net.z, w = Belts.Ring.out * 2, d = Belts.Ring.out * 2, h = Belts.High, room = net.hall, kind = "Belt" } :: any)
	return list
end

return Conveyors
