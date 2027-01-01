--!strict
-- The belts of the airport, the four gates and the metal arches: shapes, numbers and rules. Pure rules in map space, no parts, no players.
-- Backrooms/Conveyors finds their ways through a building, AirportActs runs them, AirportController draws them.
--
-- Who is moved how, and why:
--   People      by the belt itself. Its parts are anchored and have an AssemblyLinearVelocity, so physics on their own device carries them,
--               with everything they hold welded to them. That costs the server nothing and never fights with their input.
--   Lying loot  by the server. It is anchored to where it lies (see StorageService), and a belt does not move what is anchored.
--   Hunters     by the server. They are anchored bodies without weight that a rule puts somewhere every step, so the belt's speed is added
--               to that rule, on top of whatever they walk themselves.
local Belts = {}

export type Point = { x: number, z: number }
-- Straight: along dx, dz. Corner: a quarter turn of radius Turn round px, pz. spin: 1 or -1, the way it goes round.
export type Piece = { belt: number, room: number, kind: "Straight" | "Corner", x: number, z: number, w: number, d: number, dx: number, dz: number, px: number?, pz: number?, spin: number? }
export type Hole = { belt: number, x: number, z: number, w: number, d: number, along: "X" | "Z" } -- the curtain in a wall
export type Belt = { id: number, from: number, to: string, path: { Point }, long: number } -- from: the room it starts in. to: "Ring", "Belt" or "CheckIn"
export type Net = {
	hall: number, x: number, z: number, belts: { Belt }, pieces: { Piece }, holes: { Hole }, out: { dx: number, dz: number, side: number }, landing: Point,
}

Belts.Speed = 14
Belts.Wide = 8
Belts.High = 2.7 -- the top of the rubber, as the models have it
Belts.Turn = 8 -- radius of the middle line in a corner. The piece is 12 by 12 and turns round one of its own corners
Belts.Ring = { out = 20, inner = 13, mid = 16.5 } -- the carousel
Belts.Hole = { wide = 8, high = 10 } -- over the floor. The rubber lies at 2.7, which leaves 7.3 for a head, so everybody rides through standing
Belts.Small = 3.9 -- the widest body, to each side, that gets through a curtain
Belts.Leave = 1 / 3 -- of what passes the sixth belt goes along with it
Belts.Jam = 6 -- seconds a belt stands still with something heavy in its curtain
Belts.Warn, Belts.Back, Belts.Rest = 2, 30, 20 -- the lever: bell, the time it runs the other way, and the pause after that
Belts.Gates, Belts.Every = 4, 60
Belts.Marks = { "Plane", "Cloud", "Sun", "Umbrella" }
Belts.Good = 1 / 4 -- of the gates have something epic or better behind them
Belts.Near = 9 -- somebody this close to the inside of a gate opens it
Belts.Arches, Belts.Loud = 6, 130
Belts.Quiet = 4 -- seconds before the same arch rings again
Belts.Roll = 5 -- studs a second, the luggage that looks for a belt

local WIDE, TURN, RING = Belts.Wide, Belts.Turn, Belts.Ring

-- The pieces of one belt. path: corner points, every stretch along one axis. rooms: which room a point is in. The ends are as given.
function Belts.pieces(id: number, path: { Point }, room: (number, number) -> number): { Piece }
	local list: { Piece } = {}
	for i = 1, #path - 1 do
		local a, b = path[i], path[i + 1]
		local dx, dz = math.sign(b.x - a.x), math.sign(b.z - a.z)
		local from, to = if i > 1 then TURN else 0, math.abs(b.x - a.x) + math.abs(b.z - a.z) - (if i < #path - 1 then TURN else 0)
		if to - from > 0.01 then
			local m = (from + to) / 2
			local x, z = a.x + dx * m, a.z + dz * m
			table.insert(list, { belt = id, room = room(x, z), kind = "Straight", x = x, z = z, w = if dx ~= 0 then to - from else WIDE, d = if dz ~= 0 then to - from else WIDE, dx = dx, dz = dz })
		end
		if i < #path - 1 then
			local c = path[i + 2]
			local ex, ez = math.sign(c.x - b.x), math.sign(c.z - b.z)
			-- The turn goes round a point beside the corner, on the inside.
			table.insert(list, { belt = id, room = room(b.x, b.z), kind = "Corner", x = b.x + (ex - dx) * (TURN - 6), z = b.z + (ez - dz) * (TURN - 6), w = 12, d = 12, dx = dx, dz = dz, px = b.x + (ex - dx) * TURN, pz = b.z + (ez - dz) * TURN, spin = dx * ez - dz * ex })
		end
	end
	return list
end

-- Which way a piece pulls at a point that lies on it, or nothing. Off the middle it pulls back a little, so nothing hangs over the edge.
local function pull(piece: Piece, x: number, z: number, back: number): (number?, number?)
	if math.abs(x - piece.x) > piece.w / 2 or math.abs(z - piece.z) > piece.d / 2 then
		return nil, nil
	end
	if piece.kind == "Straight" then
		local off = (x - piece.x) * piece.dz - (z - piece.z) * piece.dx -- to one side of the middle line
		return piece.dx * back - piece.dz * off * 0.15, piece.dz * back + piece.dx * off * 0.15
	end
	local rx, rz = x - piece.px :: number, z - piece.pz :: number
	local r = math.sqrt(rx * rx + rz * rz)
	if r < TURN - WIDE / 2 - 0.01 or r > TURN + WIDE / 2 then
		return nil, nil
	end
	r = math.max(r, 0.1)
	local spin = (piece.spin :: number) * back
	local fix = (TURN - r) * 0.15
	return -rz / r * spin + rx / r * fix, rx / r * spin + rz / r * fix
end

function Belts.onRing(net: Net, x: number, z: number): boolean
	local r2 = (x - net.x) ^ 2 + (z - net.z) ^ 2
	return r2 >= RING.inner ^ 2 and r2 <= RING.out ^ 2
end

local function unit(x: number, z: number): (number, number)
	local long = math.max(math.sqrt(x * x + z * z), 0.001)
	return x / long, z / long
end

-- The way of whatever lies at this point, 1 long, and the number of the belt, 0 for the carousel. Nothing beside the belts.
-- back: -1 while the lever has turned them round. The carousel lies over the ends of the belts that reach it.
function Belts.way(net: Net, x: number, z: number, back: number): (number?, number?, number?)
	if math.abs(x - net.x) <= RING.out and math.abs(z - net.z) <= RING.out and Belts.onRing(net, x, z) then
		local rx, rz = unit(x - net.x, z - net.z)
		local fix = (RING.mid - math.sqrt((x - net.x) ^ 2 + (z - net.z) ^ 2)) * 0.15
		local dx, dz = unit(-rz * back + rx * fix, rx * back + rz * fix)
		return dx, dz, 0
	end
	for _, piece in net.pieces do
		local dx, dz = pull(piece, x, z, back)
		if dx and dz then
			dx, dz = unit(dx, dz)
			return dx, dz, piece.belt
		end
	end
	return nil, nil, nil
end

-- Is this point on rubber?
function Belts.on(net: Net, x: number, z: number): boolean
	return Belts.way(net, x, z, 1) ~= nil
end

-- Is this point on a belt, closer to one than this, inside the carousel or where the sixth belt puts things down? Nothing stands there.
function Belts.near(net: Net, x: number, z: number, more: number): boolean
	if (x - net.x) ^ 2 + (z - net.z) ^ 2 < (RING.out + more) ^ 2 or (x - net.landing.x) ^ 2 + (z - net.landing.z) ^ 2 < (5 + more) ^ 2 then
		return true
	end
	for _, piece in net.pieces do
		if math.abs(x - piece.x) < piece.w / 2 + more and math.abs(z - piece.z) < piece.d / 2 + more then
			return true
		end
	end
	return false
end

-- Something that rides: where it is, and whether the sixth belt has asked it already since it last came by.
export type Ride = { x: number, z: number, asked: boolean?, off: boolean? }

-- In front of the belt that takes things away from the carousel.
function Belts.atExit(net: Net, x: number, z: number): boolean
	local rx, rz = x - net.x, z - net.z
	local out, aside = rx * net.out.dx + rz * net.out.dz, rx * net.out.dz - rz * net.out.dx
	return out > 0 and math.abs(aside - net.out.side) < 2
end

-- One step of something that lies on a belt. moving: does that belt run? dice: 0 to 1, asked once each time it passes the sixth belt.
-- Answers with false once it lies on the floor. The check-in end and, the other way round, the far ends put it down in front of them.
function Belts.step(net: Net, ride: Ride, dt: number, back: number, moving: (number) -> boolean, dice: () -> number): boolean
	local left = Belts.Speed * dt
	while left > 0 do
		local go = math.min(left, 0.5)
		left -= go
		local dx, dz, belt = Belts.way(net, ride.x, ride.z, back)
		if not dx or not dz then
			return false
		elseif not moving(belt :: number) then
			return true
		end
		if belt == 0 then
			local there = Belts.atExit(net, ride.x, ride.z)
			if not there then
				ride.asked = nil
			elseif not ride.asked and back > 0 then
				ride.asked = true
				if dice() < Belts.Leave then -- over the edge and onto the sixth belt
					ride.x, ride.z = net.x + net.out.dx * (RING.out + 0.3) + net.out.dz * net.out.side, net.z + net.out.dz * (RING.out + 0.3) - net.out.dx * net.out.side
					ride.asked = nil
					continue
				end
			end
		end
		ride.x += dx * go
		ride.z += dz * go
	end
	return true
end

-- The lever -----------------------------------------------------------------------------------------------------

export type Lever = { mode: "Ready" | "Warn" | "Back" | "Rest", left: number }

function Belts.lever(): Lever
	return { mode = "Ready", left = 0 }
end

function Belts.pull(lever: Lever): boolean
	if lever.mode ~= "Ready" then
		return false
	end
	lever.mode, lever.left = "Warn", Belts.Warn
	return true
end

-- Answers with the new mode when it changes.
function Belts.tick(lever: Lever, dt: number): string?
	if lever.mode == "Ready" then
		return nil
	end
	lever.left -= dt
	if lever.left > 0 then
		return nil
	end
	if lever.mode == "Warn" then
		lever.mode, lever.left = "Back", Belts.Back + lever.left
	elseif lever.mode == "Back" then
		lever.mode, lever.left = "Rest", Belts.Rest + lever.left
	else
		lever.mode, lever.left = "Ready", 0
	end
	return lever.mode
end

-- 1 as always, -1 the other way.
function Belts.back(lever: Lever): number
	return if lever.mode == "Back" then -1 else 1
end

-- The gates -----------------------------------------------------------------------------------------------------

export type Board = { shown: number, next: number, found: { [number]: boolean }, count: number }

function Belts.board(count: number, random: Random): Board
	return { shown = if count > 0 then random:NextInteger(1, count) else 0, next = Belts.Every, found = {}, count = count }
end

-- The board flaps over: another gate than before, one nobody has been in yet if there is one.
function Belts.flap(board: Board, dt: number, random: Random): boolean
	if board.count < 2 then
		return false
	end
	board.next -= dt
	if board.next > 0 then
		return false
	end
	board.next += Belts.Every
	local new, others = {}, {}
	for i = 1, board.count do
		if i ~= board.shown then
			table.insert(others, i)
			if not board.found[i] then
				table.insert(new, i)
			end
		end
	end
	local list = if #new > 0 then new else others
	board.shown = list[random:NextInteger(1, #list)]
	return true
end

-- Is a gate open? inside: how far from it the nearest living thing in the room behind it is, or the target, or nothing.
function Belts.open(board: Board, gate: number, inside: number?): boolean
	return board.shown == gate or (inside ~= nil and inside <= Belts.Near)
end

function Belts.rank(random: Random): number
	return if random:NextNumber() < Belts.Good then 4 else 3
end

-- The arches ----------------------------------------------------------------------------------------------------

-- things: in the hand and the pockets together.
function Belts.rings(things: number): boolean
	return things > 1
end

-- Did somebody go through this opening between two steps? arch: x, z, along and width of a link.
function Belts.passed(arch: any, ax: number, az: number, bx: number, bz: number): boolean
	local a, b, c, d = az - arch.z, bz - arch.z, ax - arch.x, bx - arch.x
	if arch.along == "Z" then
		a, b, c, d = c, d, a, b
	end
	if a * b > 0 or a == b or math.abs(a - b) > 20 then -- further than that in one step is a teleport
		return false
	end
	return math.abs(c + (d - c) * (a / (a - b))) <= arch.width / 2
end

-- Six wide doorways, far from each other, never at the capsule's first room. Each has a row of three arches, and the row rings as one.
function Belts.arches(plan: any, seed: number): { any }
	local random, moving, list = Random.new(seed * 7 + 41), {}, {}
	for _, shift in plan.shifts or {} do
		moving[shift.link] = true
	end
	for i, link in plan.links do
		if link.kind == "Wide" and link.width == 26 and not moving[i] and link.a ~= 1 and link.b ~= 1 and plan.rooms[link.a].kind ~= "Stairs" and plan.rooms[link.b].kind ~= "Stairs" then
			table.insert(list, link)
		end
	end
	for i = #list, 2, -1 do
		local j = random:NextInteger(1, i)
		list[i], list[j] = list[j], list[i]
	end
	local picked = {}
	for _, apart in { 100, 70, 38, 0 } do
		for _, link in list do
			local fine = #picked < Belts.Arches and not table.find(picked, link)
			for _, other in picked do
				fine = fine and (link.x - other.x) ^ 2 + (link.z - other.z) ^ 2 >= apart * apart
			end
			if fine then
				table.insert(picked, link)
			end
		end
	end
	return picked
end

return Belts
