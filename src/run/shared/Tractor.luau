--!strict
-- The tractor of the farm: how it drives, turns, backs up and pulls its trailer. Pure rules in map space, see Open/Corn for the axes. How fast
-- and how sharp is in Vehicles. The server moves it, the driver only says where to. It never goes through anything solid, and it stops for
-- people on foot.
local Vehicles = require(script.Parent.Vehicles)

local Tractor = {}

export type Pose = { number } -- x, z and yaw of the tractor, then of the trailer
export type Rig = {
	x: number, z: number, yaw: number, -- the tractor. It looks along (sin, cos)
	tx: number, tz: number, tyaw: number, -- the trailer
	speed: number, wheel: number, fuel: number,
	trail: { Pose }, gone: number, -- where it has just been, one for every stud, and how far it came since the last one
}
export type Solid = (x: number, z: number) -> boolean
export type Done = "Still" | "Drive" | "Bump" | "Back" | "Brake" | "Empty"

Tractor.Fuel, Tractor.Can, Tractor.Cans = 40, 40, 3 -- seconds of driving in the tank at the start, in a can, and how many cans there are. Standing costs nothing
Tractor.Room = 35 -- a can only goes in when there is no more than this in the tank
Tractor.Half, Tractor.Long = 4, 7 -- half of its width and length, as far as it counts for walls
Tractor.Tracks = 60 -- it remembers its way for so many studs
Tractor.Bed = 6 -- half of the trailer's length
Tractor.Hitch, Tractor.Pole = 8, 7.5 -- from the middle of the tractor to the coupling, and on to the middle of the trailer
Tractor.Bend = 1.25 -- the trailer never folds further than this
Tractor.Ahead = 6 -- people this close in front of it, or behind it, make it stop
Tractor.Mow, Tractor.Break = 5, 5 -- how wide it flattens corn, and breaks fences and bales
Tractor.Beat, Tractor.Rest = 1 / 20, 3 -- seconds between two moves, and between two roars that hunters hear
Tractor.Stun, Tractor.Again = 4, 4 -- a hunter it hits lies there for so long, and is not hit again before
Tractor.Rate, Tractor.Grip = 30, 0.6 -- messages in a second from the driver, and how long one of them counts
-- Seats, from the middle of the tractor or of the trailer: to its left, up and to its front. Driver first.
Tractor.Seats = { { 0, 5.2, -2.4 }, { 0, 3.4, 2.6 }, { -2.2, 3.4, -2.6 }, { 2.2, 3.4, -2.6 } }

local OUTLINE: { { number } } = {} -- on the tractor and, with 1 in front, on the trailer
for body, long in { Tractor.Long, Tractor.Bed } do
	for _, side in { -1, 1 } do
		for step = -1, 1, 0.25 do
			table.insert(OUTLINE, { body, side * Tractor.Half, step * long })
			if math.abs(step) < 1 then
				table.insert(OUTLINE, { body, step * Tractor.Half, side * long })
			end
		end
	end
	table.insert(OUTLINE, { body, 0, 0 })
end

-- How much of it is inside something.
function Tractor.stuck(rig: Rig, solid: Solid): number
	local count = 0
	local sin, cos, tsin, tcos = math.sin(rig.yaw), math.cos(rig.yaw), math.sin(rig.tyaw), math.cos(rig.tyaw)
	for _, point in OUTLINE do
		local first = point[1] == 1
		local s, c, u, v = if first then sin else tsin, if first then cos else tcos, point[2], point[3]
		if solid((if first then rig.x else rig.tx) + u * c + v * s, (if first then rig.z else rig.tz) - u * s + v * c) then
			count += 1
		end
	end
	return count
end

local fold = Vehicles.fold

-- Puts the trailer where its pole holds it: behind the tractor, pointing along tyaw.
function Tractor.hang(rig: Rig)
	local hx, hz = rig.x - math.sin(rig.yaw) * Tractor.Hitch, rig.z - math.cos(rig.yaw) * Tractor.Hitch
	rig.tx, rig.tz = hx - math.sin(rig.tyaw) * Tractor.Pole, hz - math.cos(rig.tyaw) * Tractor.Pole
end

-- Where it would be after rolling this far and turning this much. The trailer follows on its pole.
local function roll(rig: Rig, far: number, turn: number): Rig
	local new = table.clone(rig)
	new.yaw = rig.yaw + turn
	new.x, new.z = rig.x + math.sin(new.yaw) * far, rig.z + math.cos(new.yaw) * far
	local hx, hz = new.x - math.sin(new.yaw) * Tractor.Hitch, new.z - math.cos(new.yaw) * Tractor.Hitch
	local yaw = math.atan2(hx - rig.tx, hz - rig.tz)
	new.tyaw = new.yaw + math.clamp(fold(yaw - new.yaw), -Tractor.Bend, Tractor.Bend)
	Tractor.hang(new)
	return new
end

-- Rolls it one moment further, unless that would take it into something. False: it did not move.
local function try(rig: Rig, far: number, turn: number, solid: Solid): boolean
	local new = roll(rig, far, turn)
	local now = Tractor.stuck(new, solid)
	if now > 0 and now >= Tractor.stuck(rig, solid) then
		return false
	end
	rig.x, rig.z, rig.yaw, rig.tx, rig.tz, rig.tyaw = new.x, new.z, new.yaw, new.tx, new.tz, new.tyaw
	return true
end

local function take(rig: Rig, pose: Pose)
	rig.x, rig.z, rig.yaw, rig.tx, rig.tz, rig.tyaw = pose[1], pose[2], pose[3], pose[4], pose[5], pose[6]
end

-- Backwards it rolls in its own tracks. Nobody can push a trailer round a corner, and where it came from there is always room. Returns how far
-- it got, which is less at the end of what it remembers.
local function retrace(rig: Rig, far: number, solid: Solid): number
	local left = far
	while left > 1e-4 do
		local pose = rig.trail[#rig.trail]
		if not pose then
			break
		end
		local dx, dz = pose[1] - rig.x, pose[2] - rig.z
		local away = math.sqrt(dx * dx + dz * dz)
		if away <= left then
			take(rig, pose)
			table.remove(rig.trail)
			left -= away
		else
			local share = left / away
			rig.x, rig.z, rig.yaw = rig.x + dx * share, rig.z + dz * share, rig.yaw + fold(pose[3] - rig.yaw) * share
			rig.tyaw += fold(pose[6] - rig.tyaw) * share
			Tractor.hang(rig)
			left = 0
			if Tractor.stuck(rig, solid) > 0 then -- halfway between two places that were free, a corner can still touch something
				take(rig, pose)
				table.remove(rig.trail)
			end
		end
	end
	rig.gone = 0
	return far - left
end

-- Parked, with a straight trailer. It could roll straight back from there, as far as there is room.
function Tractor.new(x: number, z: number, yaw: number, solid: Solid): Rig
	local far = Tractor.Hitch + Tractor.Pole
	local rig: Rig = { x = x, z = z, yaw = yaw, tx = x - math.sin(yaw) * far, tz = z - math.cos(yaw) * far, tyaw = yaw, speed = 0, wheel = 0, fuel = Tractor.Fuel, trail = {}, gone = 0 }
	local ghost = table.clone(rig)
	while #rig.trail < 40 and try(ghost, -1, 0, solid) do
		table.insert(rig.trail, 1, { ghost.x, ghost.z, ghost.yaw, ghost.tx, ghost.tz, ghost.tyaw })
	end
	return rig
end

-- One moment of driving. steer: -1 left to 1 right. gas: -1 back to 1 ahead. solid: what stops it. crowd: is anybody on foot here?
function Tractor.step(rig: Rig, dt: number, steer: number, gas: number, solid: Solid, crowd: Solid): Done
	if rig.fuel <= 0 then
		rig.speed = 0
		return "Empty"
	end
	local function anybody(first: boolean, from: number): boolean -- in front of it, or behind the trailer
		local yaw, way = if first then rig.yaw else rig.tyaw, if first then 1 else -1
		for v = from, from + Tractor.Ahead, 1.5 do
			for u = -4.5, 4.5, 1.5 do
				if crowd((if first then rig.x else rig.tx) + u * math.cos(yaw) + v * way * math.sin(yaw), (if first then rig.z else rig.tz) - u * math.sin(yaw) + v * way * math.cos(yaw)) then
					return true
				end
			end
		end
		return false
	end
	local row = Vehicles.List.Tractor
	rig.wheel = Vehicles.wheel(rig.wheel, steer, dt)
	rig.speed = Vehicles.pace(row, rig.speed, gas, dt)
	if gas == 0 and math.abs(rig.speed) < 0.2 then
		rig.speed = 0
		return "Still"
	end
	local far = rig.speed * dt
	if rig.speed < 0 then
		if anybody(false, Tractor.Bed) then
			rig.speed = 0
			return "Brake"
		end
		if retrace(rig, -far, solid) < -far * 0.5 then
			rig.speed = 0
			return "Bump" -- it does not remember any further
		end
		rig.fuel -= dt
		return "Back"
	elseif anybody(true, Tractor.Long) then
		rig.speed = 0
		return "Brake"
	end
	local turn = Vehicles.turn(row, rig.speed, rig.wheel) * dt
	local last: Pose = { rig.x, rig.z, rig.yaw, rig.tx, rig.tz, rig.tyaw }
	if try(rig, far, turn, solid) or (turn ~= 0 and try(rig, far, 0, solid)) then
		rig.fuel -= dt
		rig.gone += far
		if rig.gone >= 1 or #rig.trail == 0 then
			rig.gone = 0
			table.insert(rig.trail, last)
			if #rig.trail > Tractor.Tracks then
				table.remove(rig.trail, 1)
			end
		end
		return "Drive"
	end
	rig.speed = 0
	return "Bump"
end

-- Is this spot under the tractor or its trailer? edge: and this much around them.
function Tractor.under(rig: Rig, x: number, z: number, edge: number): boolean
	for body = 1, 2 do
		local first = body == 1
		local dx, dz, yaw = x - (if first then rig.x else rig.tx), z - (if first then rig.z else rig.tz), if first then rig.yaw else rig.tyaw
		local u, v = dx * math.cos(yaw) - dz * math.sin(yaw), dx * math.sin(yaw) + dz * math.cos(yaw)
		if math.abs(u) <= Tractor.Half + edge and math.abs(v) <= (if first then Tractor.Long else Tractor.Bed) + edge then
			return true
		end
	end
	return false
end

return Tractor
