--!strict
-- The tractor of the farm: how it drives, turns, backs off and pulls its trailer. Pure rules in map space, see Open/Corn for the axes. The
-- server moves it, the driver only says where to. It never goes through anything solid, and it stops for people on foot.
local Tractor = {}

export type Pose = { number } -- x, z and yaw of the tractor, then of the trailer
export type Rig = {
	x: number, z: number, yaw: number, -- the tractor. It looks along (sin, cos)
	tx: number, tz: number, tyaw: number, -- the trailer
	speed: number, fuel: number,
	back: number, hold: number, aim: number, -- after a bump: studs backwards, then studs forwards and to which side
	fresh: number, least: number, -- how far it came since the last bump, and how far it has to back off if that was not far
	trail: { Pose }, gone: number, roll: number, -- where it has just been, one for every stud
}
export type Solid = (x: number, z: number) -> boolean
export type Done = "Drive" | "Bump" | "Back" | "Brake" | "Empty"

Tractor.Speed, Tractor.Reverse, Tractor.Gain, Tractor.Turn = 20, 9, 14, 2 -- studs and radians in a second
Tractor.Fuel, Tractor.Can, Tractor.Cans = 40, 40, 3 -- seconds in the tank at the start, in a can, and how many cans there are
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

-- A number from a driver, or nothing if it is not one.
function Tractor.steer(value: any): number?
	return if type(value) == "number" and value == value and math.abs(value) < 1e6 then math.clamp(value, -1, 1) else nil
end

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

local function fold(angle: number): number
	return (angle + math.pi) % (2 * math.pi) - math.pi
end

-- Where it would be after rolling this far and turning this much. The trailer follows on its pole.
local function roll(rig: Rig, far: number, turn: number): Rig
	local new = table.clone(rig)
	new.yaw = rig.yaw + turn
	new.x, new.z = rig.x + math.sin(new.yaw) * far, rig.z + math.cos(new.yaw) * far
	local hx, hz = new.x - math.sin(new.yaw) * Tractor.Hitch, new.z - math.cos(new.yaw) * Tractor.Hitch
	local yaw = math.atan2(hx - rig.tx, hz - rig.tz)
	new.tyaw = new.yaw + math.clamp(fold(yaw - new.yaw), -Tractor.Bend, Tractor.Bend)
	new.tx, new.tz = hx - math.sin(new.tyaw) * Tractor.Pole, hz - math.cos(new.tyaw) * Tractor.Pole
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

-- How to get away from whatever it ran into. Nobody can push a trailer backwards round a corner, so it rolls back in its own tracks, where
-- there is always room, and then turns off another way. It thinks a few of them through and takes the one that leads furthest. Where the
-- driver points to counts for more.
local STEP = 0.12
local function escape(rig: Rig, steer: number, solid: Solid)
	local best, back, aim = -1, #rig.trail, if rig.aim > 0 then -1 else 1
	local least = if rig.fresh > 12 then 0 else rig.least + 8 -- the last idea did not get it far
	rig.fresh, rig.least = 0, if least > #rig.trail then 0 else least
	for _, long in { 0, 5, 10, 16, 24, 40, #rig.trail } do
		if long > #rig.trail or long < least then
			continue
		end
		for _, way in if long > 10 then { -1, 0, 1 } else { -1, -0.5, 0, 0.5, 1 } do
			local ahead, free = table.clone(rig), 0
			if long > 0 then
				take(ahead, rig.trail[#rig.trail - long + 1])
			end
			while free < 3.6 and try(ahead, Tractor.Speed * STEP, Tractor.Turn * STEP * way * (if free < 1.6 then 1 else 0), solid) do
				free += STEP
			end
			if long < 3 and free < 0.5 then
				continue -- it would only scrape along
			end
			local score = free * Tractor.Speed - long * 0.7 + (if math.abs(steer) > 0.2 and way * steer > 0 then 30 else 0)
			if score > best then
				best, back, aim = score, long, way
			end
		end
	end
	rig.back, rig.hold, rig.aim = back, 1.6 * Tractor.Speed, aim
end

-- Parked, with a straight trailer. It could roll straight back from there, as far as there is room.
function Tractor.new(x: number, z: number, yaw: number, solid: Solid): Rig
	local far = Tractor.Hitch + Tractor.Pole
	local rig: Rig = { x = x, z = z, yaw = yaw, tx = x - math.sin(yaw) * far, tz = z - math.cos(yaw) * far, tyaw = yaw, speed = 0, fuel = Tractor.Fuel, back = 0, hold = 0, aim = 0, fresh = 100, least = 0, trail = {}, gone = 0, roll = 0 }
	local ghost = table.clone(rig)
	while #rig.trail < 40 and try(ghost, -1, 0, solid) do
		table.insert(rig.trail, 1, { ghost.x, ghost.z, ghost.yaw, ghost.tx, ghost.tz, ghost.tyaw })
	end
	return rig
end

-- One moment of driving. steer: -1 left to 1 right. solid: what stops it. crowd: is anybody on foot here?
function Tractor.step(rig: Rig, dt: number, steer: number, solid: Solid, crowd: Solid): Done
	if rig.fuel <= 0 then
		rig.speed, rig.back = 0, 0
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
	if rig.back > 0 then
		rig.speed = 0
		if anybody(false, Tractor.Bed) then
			return "Brake"
		end
		rig.fuel -= dt
		rig.roll += Tractor.Reverse * dt
		while rig.roll >= 1 and rig.back > 0 do -- one of its own tracks after the other
			rig.roll -= 1
			rig.back -= 1
			local pose = table.remove(rig.trail)
			if pose then
				take(rig, pose)
			else
				rig.back = 0
			end
		end
		return "Back"
	end
	if anybody(true, Tractor.Long) then
		rig.speed = 0
		return "Brake"
	end
	rig.fuel -= dt
	rig.speed = math.min(Tractor.Speed, rig.speed + Tractor.Gain * dt)
	local want = steer
	if rig.hold > 0 then -- on its way out
		rig.hold -= rig.speed * dt
		want = rig.aim
	end
	local far, turn = rig.speed * dt, Tractor.Turn * dt * rig.speed / Tractor.Speed -- the same bend at every speed
	local last: Pose = { rig.x, rig.z, rig.yaw, rig.tx, rig.tz, rig.tyaw }
	if try(rig, far, turn * want, solid) or (want ~= 0 and try(rig, far, 0, solid)) then
		rig.gone += far
		rig.fresh += far
		if rig.gone >= 1 then
			rig.gone -= 1
			table.insert(rig.trail, last)
			if #rig.trail > Tractor.Tracks then
				table.remove(rig.trail, 1)
			end
		end
		return "Drive"
	end
	rig.speed = 0
	escape(rig, steer, solid)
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
