--!strict
-- The floor of a generated shop as points 2 studs apart: where a body can stand, what blocks a view, and how to get somewhere.
-- Pure rules in map space, so a chase can be played out in a test without parts or players.
local Corn = require(script.Parent.Parent.Open.Corn)
local Turns = require(script.Parent.Parent.Turns)
local Upstairs = require(script.Parent.Parent.Upstairs)
local Grid = {}

export type Floor = { rows: number?, portals: { [number]: number }?, gates: { { Point } }?, corn: Corn.Corn?, blocked: { boolean }, tall: { boolean }, low: { boolean }, step: number, side: number, half: number, upper: Upstairs.Layer? } -- upper: stairs, floors and roofs of single buildings. Their points have numbers after those of the ground
export type Point = { x: number, z: number, up: number? } -- up: how high over the ground, for whoever is on some stairs or an upper floor
export type Danger = { x: number, z: number, near: number } -- paths go around it, within this many studs
export type Search = { cost: { [number]: number }, from: { [number]: number }, reached: { number } }

local DIAGONAL = math.sqrt(2)
local TALL, LOW = 6, 3 -- a shelf this high hides someone standing, a counter this high hides someone crouching

local SHIFT = 400 -- from one storey to the next in map space, as in Storeys

-- The storey of a point, 0 for the ground.
local function storey(z: number): number
	return math.max(0, math.floor((z + 20) / SHIFT))
end
Grid.Storey = storey

local GATE = 8 -- a body leaves a storey this far before the wall at the end of the stairs, as Storeys.Gate

-- The way from here to there, as if both were in one building: over the storeys there is no gap. The third is how many storeys lie between.
function Grid.between(from: Point, to: Point): (number, number, number)
	local apart = storey(to.z) - storey(from.z)
	return to.x - from.x, to.z - from.z - apart * SHIFT, apart
end

-- One step along a path, at most this far, and through the opening at the end of the stairs. Answers with what is left of the step.
function Grid.step(at: Point, to: Point, most: number): number
	local dx, dz, apart = Grid.between(at, to)
	local far = math.sqrt(dx * dx + dz * dz)
	if apart ~= 0 and far - GATE <= most then -- from here on it is the next storey
		local go = math.max(far - GATE, 0)
		at.x += dx / math.max(far, 0.01) * go
		at.z += dz / math.max(far, 0.01) * go + apart * SHIFT
		most -= go
		dx, dz = to.x - at.x, to.z - at.z
		far = math.sqrt(dx * dx + dz * dz)
	end
	if far <= most then
		at.x, at.z = to.x, to.z
		return most - far
	end
	at.x, at.z = at.x + dx / far * most, at.z + dz / far * most
	return 0
end

-- For what rolls instead of walking: is this in the opening at the end of some stairs? Then how much further along Z it is from now on,
-- 0 before the wall and a storey behind it.
function Grid.through(floor: Floor, x: number, z: number): number?
	for _, gate in floor.gates or {} do
		for i = 1, 2 do
			local one, two = gate[i], gate[3 - i]
			local dx, dz, apart = Grid.between(one, two)
			dx, dz = dx / 4, dz / 4
			local along = (x - one.x) * dx + (z - one.z) * dz - 2 -- 0 at the wall
			if storey(z) == storey(one.z) and along >= -GATE - 1 and along <= 1 and math.abs((x - one.x) * dz - (z - one.z) * dx) <= 6 then
				return if along > 0 then apart * SHIFT else 0
			end
		end
	end
	return nil
end

-- The wall at the end of the nearest stairs towards that storey, for something that goes straight at whatever it wants.
function Grid.exit(floor: Floor, from: Point, to: Point): Point?
	local here, there = storey(from.z), storey(to.z)
	local best, near = nil :: Point?, math.huge
	for _, gate in floor.gates or {} do
		for i = 1, 2 do
			local one, two = gate[i], gate[3 - i]
			local dx, dz, apart = Grid.between(one, two)
			local far = math.sqrt((one.x - from.x) ^ 2 + (one.z - from.z) ^ 2)
			if storey(one.z) == here and apart * (there - here) > 0 and far < near then
				best, near = { x = one.x + dx * 2, z = one.z + dz * 2 }, far -- well behind the wall, so that nothing stops in front of it
			end
		end
	end
	return best
end

function Grid.new(Layout: any, plan: any, body: number): Floor
	local blocked = Layout.blocked(plan, body)
	local gates: { { Point } }? = nil
	if plan.stairs and #plan.stairs > 0 then
		gates = {}
		for _, stair in plan.stairs do -- the opening at the end of the stairs, on both storeys
			local x, z = stair.x + stair.dx * 20, stair.z + stair.dz * 20
			table.insert(gates :: { { Point } }, { { x = x - stair.dx * 2, z = z - stair.dz * 2 }, { x = x + stair.dx * 2, z = z + stair.dz * 2 + (stair.to - stair.from) * SHIFT } })
		end
	end
	return {
		rows = plan.rows, portals = if Layout.portals then Layout.portals(plan, blocked) else nil, gates = gates,
		blocked = blocked, tall = Layout.blocked(plan, 0, TALL), low = Layout.blocked(plan, 0, LOW),
		step = Layout.Step, side = Layout.Side, half = Layout.Half, corn = plan.corn, -- the same one for everybody, so what is flat is flat for all
	}
end

local NONE: { any } = {}
local index: (floor: Floor, x: number, z: number) -> number?

-- The stairs, upper floors and roofs of single buildings, for a body of this size. Only for a floor that is finished.
function Grid.raise(floor: Floor, plan: any, body: number, tall: number)
	floor.upper = Upstairs.layer(plan, #floor.blocked, body, tall, function(x: number, z: number): number?
		local id = index(floor, x, z)
		return if id and not floor.blocked[id] then id else nil
	end)
end

-- How high the floor is that somebody stands on, or nothing on the ground. high: how far their feet are over the ground. floor: where people
-- can walk. Somebody in the middle of a jump still belongs to the floor below, and on a roof without a way up nothing is as high as they are.
function Grid.height(floor: Floor, x: number, z: number, high: number): number?
	local upper = floor.upper
	if high < 0.5 or not upper then
		return if high > Upstairs.Apart + 2 then high else nil
	end
	local id = Upstairs.near(upper, x, z, high, 1, 1.2) or Upstairs.near(upper, x, z, high - 4, 1, 4)
	if id then
		return if upper.up[id] > 0.3 then upper.up[id] else nil
	end
	return if high > Upstairs.Apart + 2 then high else nil
end

function index(floor: Floor, x: number, z: number): number?
	local column, row = math.round((x + floor.half) / floor.step), math.round(z / floor.step)
	if column < 0 or row < 0 or column >= floor.side or row >= (floor.rows or floor.side) then
		return nil
	end
	return row * floor.side + column + 1
end

function Grid.at(floor: Floor, id: number): Point
	local upper = floor.upper
	if upper and id > upper.first then
		id -= upper.first
		return { x = upper.x[id], z = upper.z[id], up = upper.up[id] }
	end
	return { x = (id - 1) % floor.side * floor.step - floor.half, z = (id - 1) // floor.side * floor.step }
end

function Grid.open(floor: Floor, x: number, z: number): boolean
	local id = index(floor, x, z)
	return id ~= nil and not floor.blocked[id]
end

-- Is there a wall, a shelf or a counter right here?
function Grid.solid(floor: Floor, x: number, z: number): boolean
	local id = index(floor, x, z)
	return id ~= nil and floor.low[id] == true
end

-- Moves a body to this spot if it can stand there, also up and down some stairs. Says whether it did.
function Grid.tread(floor: Floor, mind: any, x: number, z: number): boolean
	local upper, up = floor.upper, mind.up
	if not up and Grid.open(floor, x, z) then
		mind.x, mind.z = x, z
		return true
	elseif not upper then
		return false
	end
	local id = Upstairs.near(upper, x, z, (up or 0) + 0.8, 0.6, 2.4) -- rather up the first tread than into it
	if id then
		mind.x, mind.z, mind.up = x, z, upper.up[id]
		return true
	elseif up and up <= Upstairs.Low + 0.4 and Grid.open(floor, x, z) then
		mind.x, mind.z, mind.up = x, z, nil
		return true
	end
	return false
end

-- The closest point a body can stand on. up: the same floor of a building, where there is one.
function Grid.nearest(floor: Floor, x: number, z: number, up: number?): number?
	local upper = floor.upper
	if upper and ((up or 0) > 0.3 or not Grid.open(floor, x, z)) then
		local id = Upstairs.near(upper, x, z, up or 0, if (up or 0) > Upstairs.High then 4 else 1.5)
		if id then
			return upper.first + id
		end
	end
	local best, near = nil, math.huge
	for ring = 0, 8 do
		for dx = -ring, ring do
			for dz = -ring, ring do
				if math.max(math.abs(dx), math.abs(dz)) == ring then
					local id = index(floor, x + dx * floor.step, z + dz * floor.step)
					if id and not floor.blocked[id] then
						local at = Grid.at(floor, id)
						local far = (at.x - x) ^ 2 + (at.z - z) ^ 2
						if far < near then
							best, near = id, far
						end
					end
				end
			end
		end
		if best then
			return best
		end
	end
	return nil
end

local function line(floor: Floor, map: { boolean }, fine: number, ax: number, az: number, bx: number, bz: number): boolean
	local far = math.sqrt((bx - ax) ^ 2 + (bz - az) ^ 2)
	local steps = math.max(1, math.ceil(far / (floor.step * fine)))
	for i = 0, steps do
		local id = index(floor, ax + (bx - ax) * i / steps, az + (bz - az) * i / steps)
		if not id or map[id] then
			return false
		end
	end
	return true
end

-- Can a body go straight from a to b?
function Grid.clear(floor: Floor, a: Point, b: Point): boolean
	return line(floor, floor.blocked, 0.2, a.x, a.z, b.x, b.z)
end

-- Whoever leans on a wall is closest to a point inside that wall. They count as standing on the nearest free point beside it.
local function beside(floor: Floor, map: { boolean }, at: Point): Point
	local id = index(floor, at.x, at.z)
	if not id or not map[id] then
		return at
	end
	local best, near = at, floor.step * 1.1
	for dx = -1, 1 do
		for dz = -1, 1 do
			local other = index(floor, at.x + dx * floor.step, at.z + dz * floor.step)
			if other and not map[other] then
				local point = Grid.at(floor, other)
				local far = math.sqrt((point.x - at.x) ^ 2 + (point.z - at.z) ^ 2)
				if far < near then
					best, near = point, far
				end
			end
		end
	end
	return best
end

-- Corn between two points, or around one of them. Close by it hides nobody, see Corn.
Grid.Steam = nil :: ((Point, Point) -> boolean)?
function Grid.hidden(floor: Floor, a: Point, b: Point): boolean
	return (Grid.Steam ~= nil and Grid.Steam(a, b)) or floor.corn ~= nil and Corn.hides(floor.corn, a.x, a.z, b.x, b.z)
end

-- Is there a line of sight from a to b? Someone who crouches is hidden by lower things too.
function Grid.sees(floor: Floor, a: Point, b: Point, crouched: boolean?): boolean
	if Grid.hidden(floor, a, b) then
		return false
	end
	local upper = floor.upper
	if upper and ((a.up or 0) > Upstairs.High or (b.up or 0) > Upstairs.High) then
		return Upstairs.sees(upper, a, b, crouched, function(x: number, z: number): boolean
			local id = index(floor, x, z)
			return id == nil or floor.tall[id]
		end)
	end
	local map = if crouched then floor.low else floor.tall
	local here, there = storey(a.z), storey(b.z)
	if here ~= there then -- only through the opening at the end of the stairs
		for _, gate in floor.gates or {} do
			local one, two = gate[1], gate[2]
			if storey(one.z) == there and storey(two.z) == here then
				one, two = two, one
			end
			if storey(one.z) == here and storey(two.z) == there and Grid.sees(floor, a, one, crouched) and Grid.sees(floor, two, b, crouched) then
				return true
			end
		end
		return false
	end
	local from, to = beside(floor, map, a), beside(floor, map, b)
	return line(floor, map, 0.5, from.x, from.z, to.x, to.z)
end

-- Spreads out from a point, cheapest first, until it reaches the goal, enough says yes, or it has gone as far as the limit.
function Grid.search(floor: Floor, start: Point, limit: number, goal: Point?, dangers: { Danger }?, enough: ((number, number, number?) -> boolean)?): Search
	local first = Grid.nearest(floor, start.x, start.z, start.up)
	local target = if goal then Grid.nearest(floor, goal.x, goal.z, goal.up) else nil
	local cost: { [number]: number }, from: { [number]: number }, reached: { number } = {}, {}, {}
	if not first then
		return { cost = cost, from = from, reached = reached }
	end
	local side, step, blocked = floor.side, floor.step, floor.blocked
	local portals = floor.portals
	local last, slant = side * (floor.rows or side), step * DIAGONAL
	local aim = if target then Grid.at(floor, target) else nil
	if aim and first and storey(aim.z) ~= storey(Grid.at(floor, first).z) then
		aim = nil -- straight on means nothing across storeys
	end
	local fear: { [number]: number }? = nil -- how much worse a point of the ground is because of the dangers
	if dangers and #dangers > 0 then
		local worse: { [number]: number } = {}
		for _, danger in dangers do
			Turns.pause()
			local near = danger.near
			for row = math.max(0, math.ceil((danger.z - near) / step)), math.min(last / side - 1, math.floor((danger.z + near) / step)) do
				for column = math.max(0, math.ceil((danger.x - near + floor.half) / step)), math.min(side - 1, math.floor((danger.x + near + floor.half) / step)) do
					local away = math.sqrt((column * step - floor.half - danger.x) ^ 2 + (row * step - danger.z) ^ 2)
					if away < near then
						local id = row * side + column + 1
						worse[id] = (worse[id] or 0) + (1 - away / near) * step * 4
					end
				end
			end
		end
		fear = worse
	end
	local ids, keys, size = { first }, { 0 }, 1 -- a small heap
	local done = buffer.create(math.max(#blocked, last) + (if floor.upper then #floor.upper.x else 0) + 1) -- 1 for every point that is settled
	local count = 0
	cost[first] = 0
	local upper = floor.upper
	-- How far it still is from here, about. Somebody upstairs is reached by the foot of their stairs, not through the wall below them.
	local one = if upper and target and target > upper.first and upper.up[target - upper.first] > Upstairs.High then target - upper.first else nil
	local house = if one then (upper :: Upstairs.Layer).home[one :: number] else nil
	local only = if upper and target and target > upper.first then upper.home[target - upper.first] else nil -- it goes into no other building on its way
	local foot = if house then (upper :: Upstairs.Layer).foot[house] else nil
	local rest = if foot then (upper :: Upstairs.Layer).climb[one :: number] or 0 else 0
	local hereX, hereZ = if foot then foot.x elseif aim then aim.x else 0, if foot then foot.z elseif aim then aim.z else 0
	local greed = if foot then 1.15 else 1.0 -- more for a long way with a climb at its end
	local function flat(x: number, z: number): number
		local dx, dz = math.abs(x - hereX), math.abs(z - hereZ)
		return (if dx > dz then dx + 0.414 * dz else dz + 0.414 * dx) * greed + rest -- as the grid really walks, and a little greedy
	end
	local function ahead(id: number, x: number, z: number): number
		if not aim then
			return 0
		elseif upper and id > upper.first then
			local node = id - upper.first
			local home, climb = upper.home[node], upper.climb[node]
			if foot and home == house and climb then
				return math.max(math.sqrt((x - aim.x) ^ 2 + (z - aim.z) ^ 2), math.abs(rest - climb))
			elseif climb and upper.up[node] > Upstairs.High then
				local down = upper.foot[home]
				return climb + math.sqrt((down.x - hereX) ^ 2 + (down.z - hereZ) ^ 2) + rest
			end
		end
		return flat(x, z)
	end
	local function stairs(to: number, far: number, id: number) -- one point of a building, or the ground at its foot
		if far <= limit and buffer.readu8(done, to) == 0 and (not cost[to] or far < cost[to]) then
			cost[to], from[to] = far, id
			local at = if aim then Grid.at(floor, to) else nil
			local key = far + (if at then ahead(to, at.x, at.z) else 0)
			size += 1
			local spot = size
			while spot > 1 and keys[spot // 2] > key do
				ids[spot], keys[spot] = ids[spot // 2], keys[spot // 2]
				spot //= 2
			end
			ids[spot], keys[spot] = to, key
		end
	end
	while size > 0 do
		local id = ids[1]
		local lastId, lastKey = ids[size], keys[size]
		size -= 1
		local hole = 1
		while hole * 2 <= size do
			local child = hole * 2
			if child < size and keys[child + 1] < keys[child] then
				child += 1
			end
			if keys[child] >= lastKey then
				break
			end
			ids[hole], keys[hole] = ids[child], keys[child]
			hole = child
		end
		ids[hole], keys[hole] = lastId, lastKey
		if buffer.readu8(done, id) == 1 then
			continue
		end
		buffer.writeu8(done, id, 1)
		count += 1
		reached[count] = id
		if count % 16 == 0 then
			Turns.pause()
		end
		if id == target then
			break
		end
		if upper then
			if id > upper.first then
				local one = id - upper.first
				local x, z, up, base = upper.x[one], upper.z[one], upper.up[one], cost[id]
				if enough and enough(x, z, up) then
					break
				end
				if not upper.fallen[upper.home[one]] then
					for _, other in upper.next[one] do
						local rise = upper.up[other] - up
						local far = math.sqrt((upper.x[other] - x) ^ 2 + (upper.z[other] - z) ^ 2 + rise * rise)
						for _, danger in dangers or NONE do
							local away = math.sqrt((upper.x[other] - danger.x) ^ 2 + (upper.z[other] - danger.z) ^ 2)
							if away < danger.near then
								far += (1 - away / danger.near) * 4
							end
						end
						stairs(upper.first + other, base + far, id)
					end
				end
				local ground = upper.feet[one]
				if ground and not blocked[ground] then
					local at = Grid.at(floor, ground)
					stairs(ground, base + math.sqrt((at.x - x) ^ 2 + (at.z - z) ^ 2), id)
				end
				continue
			end
			local joint = upper.joints[id]
			for _, one in joint or NONE do
				if not upper.fallen[upper.home[one]] and (not target or upper.home[one] == only) then
					local at = Grid.at(floor, id)
					stairs(upper.first + one, cost[id] + math.sqrt((at.x - upper.x[one]) ^ 2 + (at.z - upper.z[one]) ^ 2) + 0.5, id)
				end
			end
		end
		local base, column = cost[id], (id - 1) % side
		if enough and enough(column * step - floor.half, (id - 1) // side * step) then
			break
		end
		local beyond = portals and portals[id]
		if beyond and buffer.readu8(done, beyond) == 0 and base + 16 <= limit and (not cost[beyond] or base + 16 < cost[beyond]) then
			cost[beyond], from[beyond] = base + 16, id
			size += 1
			ids[size], keys[size] = beyond, base + 16
			local spot = size
			while spot > 1 and keys[spot // 2] > keys[spot] do
				ids[spot], ids[spot // 2], keys[spot], keys[spot // 2] = ids[spot // 2], ids[spot], keys[spot // 2], keys[spot]
				spot //= 2
			end
		end
		local px, pz = column * step - floor.half, (id - 1) // side * step
		local west, east = column > 0 and not blocked[id - 1], column < side - 1 and not blocked[id + 1]
		local north, south = id > side and not blocked[id - side], id + side <= last and not blocked[id + side]
		for way = 1, 8 do
			local free, by, dx, dz
			if way <= 4 then
				if way == 1 then
					free, by, dx, dz = west, -1, -1, 0
				elseif way == 2 then
					free, by, dx, dz = east, 1, 1, 0
				elseif way == 3 then
					free, by, dx, dz = north, -side, 0, -1
				else
					free, by, dx, dz = south, side, 0, 1
				end
			elseif way == 5 then -- no squeezing past a corner
				free, by, dx, dz = north and west, -side - 1, -1, -1
			elseif way == 6 then
				free, by, dx, dz = north and east, -side + 1, 1, -1
			elseif way == 7 then
				free, by, dx, dz = south and west, side - 1, -1, 1
			else
				free, by, dx, dz = south and east, side + 1, 1, 1
			end
			local to = id + by
			if not free or buffer.readu8(done, to) == 1 or way > 4 and blocked[to] then
				continue
			end
			local far = base + (if way > 4 then slant else step)
			local x, z = px + dx * step, pz + dz * step
			if fear then
				far += fear[to] or 0
			end
			local known = cost[to]
			if far <= limit and (not known or far < known) then
				cost[to], from[to] = far, id
				local key = far
				if aim then
					local ax, az = math.abs(x - hereX), math.abs(z - hereZ)
					key += (if ax > az then ax + 0.414 * az else az + 0.414 * ax) * greed + rest
				end
				size += 1
				local spot = size
				while spot > 1 do
					local above = spot // 2
					local other = keys[above]
					if other <= key then
						break
					end
					ids[spot], keys[spot] = ids[above], other
					spot = above
				end
				ids[spot], keys[spot] = to, key
			end
		end
	end
	return { cost = cost, from = from, reached = reached }
end

local function passes(a: Point, b: Point, dangers: { Danger }): boolean
	local dx, dz = b.x - a.x, b.z - a.z
	local long = dx * dx + dz * dz
	for _, danger in dangers do
		local t = if long > 0 then math.clamp(((danger.x - a.x) * dx + (danger.z - a.z) * dz) / long, 0, 1) else 0
		if (a.x + dx * t - danger.x) ^ 2 + (a.z + dz * t - danger.z) ^ 2 < (danger.near * 0.7) ^ 2 then
			return true
		end
	end
	return false
end

-- The way to a point a search has reached, with every needless corner cut, but never closer past a danger.
function Grid.way(floor: Floor, search: Search, to: number, start: Point, dangers: { Danger }?): { Point }
	local points = {}
	local id: number? = to
	while id do
		table.insert(points, 1, Grid.at(floor, id))
		id = search.from[id]
	end
	local way: { Point } = {}
	local at, i = start, 1
	while i <= #points do
		Turns.pause()
		local far = i
		for j = math.min(#points, i + (if points[i].up then 16 else 32)), i + 1, -1 do -- never from the flat across a flight of stairs
			if (if at.up or points[j].up then floor.upper ~= nil and Upstairs.clear(floor.upper, at, points[j]) else Grid.clear(floor, at, points[j])) and not (dangers and passes(at, points[j], dangers)) then
				far = j
				break
			end
		end
		at = points[far]
		table.insert(way, at)
		i = far + 1
	end
	if floor.gates and Grid.through(floor, start.x, start.z) == 0 then -- already on the way through: never back to where the opening begins
		for j = 2, #way do
			if storey(way[j].z) ~= storey(start.z) then
				local dx, dz = Grid.between(start, way[j])
				if dx * dx + dz * dz < 18 ^ 2 then
					table.move(way, j, #way + j - 1, 1)
				end
				break
			end
		end
	end
	return way
end

function Grid.path(floor: Floor, a: Point, b: Point, dangers: { Danger }?): { Point }?
	local goal = Grid.nearest(floor, b.x, b.z, b.up)
	if not goal then
		return nil
	end
	local shun = (a :: any).shun -- where it got stuck a moment ago, see Siege
	if shun then
		dangers = table.clone(dangers or {})
		table.insert(dangers :: { Danger }, shun)
	end
	if not a.up and goal <= #floor.blocked and not floor.gates then -- nothing in between, so there is nothing to look for
		local at = Grid.at(floor, goal)
		if Grid.clear(floor, a, at) and not (dangers and passes(a, at, dangers)) then
			return { at }
		end
	end
	local fromX, fromZ = a.x, a.z
	Turns.aim(b)
	local found = Grid.search(floor, a, math.huge, b, dangers)
	local way = if found.cost[goal] then Grid.way(floor, found, goal, a, dangers) else nil
	Turns.aim(nil)
	if way and way[1] and (a.x ~= fromX or a.z ~= fromZ) then -- it kept walking while it looked
		local one = way[1]
		if not (if a.up or one.up then floor.upper ~= nil and Upstairs.clear(floor.upper, a, one) else Grid.clear(floor, a, one)) then
			local first = Grid.nearest(floor, one.x, one.z, one.up)
			local back = Grid.search(floor, a, 60, one, dangers)
			if first and back.cost[first] then
				local join = Grid.way(floor, back, first, a, dangers)
				table.move(way, 2, #way, #join + 1, join)
				return join
			end
		end
	end
	return way
end

return Grid
