--!strict
-- The rules of the moon: the prints people leave and how a monster follows them, the silence outside, the meteors, the rover, the shy
-- alien and the golden ball. Pure, so tests/moon.luau can play them. Everything is in map space: z grows away from the capsule.
local Vehicles = require(script.Parent.Vehicles)

local Moon = {}

Moon.Gravity = 196.2 / 5
Moon.Jump = 14 -- studs high
Moon.Muffle = 0.25 -- how loud the world is for somebody outdoors
Moon.Leap = 12 -- the longest bound of a monster, and of whatever hops along
Moon.Hop = 4 -- and how high it goes in the middle of one

Moon.Step, Moon.Sneak = 5, 10 -- studs between two prints
Moon.Life, Moon.Fresh = 90, 60 -- seconds a print lies, and how long it can be picked up as a trail
Moon.Max = 240
Moon.Find = 14 -- this close to a print a monster starts following
Moon.Lose = 30 -- and loses the trail when the next one is further than this
Moon.Reached = 4
Moon.Near, Moon.Patience = 12, 1.5 -- stuck this close for so many seconds, it goes on to the next print. further away four times as long
Moon.Lifted = 1.5 -- feet this far above the ground are in the air

Moon.Every, Moon.Shower, Moon.Warn = 80, 10, 5 -- seconds: from one shower to the next, how long one lasts, how long the lamps are red before
Moon.Hurt, Moon.Spare = 15, 10 -- what a hit costs, and the health it never takes
Moon.Fall = 1.2 -- seconds a meteor's shadow is seen before it lands
Moon.Drop = 0.8 -- seconds between two meteors of a shower
Moon.Hit = 4 -- and how close to it somebody is hit
Moon.Crystal = 0.25 -- one crater in this many has a crystal
Moon.Crystals, Moon.Craters = 8, 10 -- at most in a contract, and at once

Moon.Sinks, Moon.Floats = 2, 4 -- seconds something dropped takes to come down, and the treasure of the moon
Moon.Lifts = 6 -- studs it starts above the ground

export type Rect = { x: number, z: number, w: number, d: number }
export type Point = { x: number, z: number }

function Moon.within(rects: { Rect }, x: number, z: number, more: number?): boolean
	local edge = more or 0
	for _, one in rects do
		if math.abs(x - one.x) <= one.w / 2 + edge and math.abs(z - one.z) <= one.d / 2 + edge then
			return true
		end
	end
	return false
end

-- Prints --------------------------------------------------------------------------------------------------------

export type Print = { x: number, z: number, born: number, owner: any, n: number, slot: number }
export type Prints = { slots: { [number]: Print }, count: number, last: { [any]: Point }, changed: { [number]: boolean } } -- changed: slots to tell the clients about

function Moon.prints(): Prints
	return { slots = {}, count = 0, last = {}, changed = {} }
end

-- Somebody is at x, z. Leaves a print if they have come far enough since their last one. quiet: they sneak. silent: there is no dust
-- here, or they are in the air or aboard the rover, so no print.
function Moon.walk(prints: Prints, owner: any, x: number, z: number, now: number, quiet: boolean?, silent: boolean?): Print?
	local last = prints.last[owner]
	if not last then
		prints.last[owner] = { x = x, z = z }
		return nil
	end
	local spacing = if quiet then Moon.Sneak else Moon.Step
	if silent or (x - last.x) ^ 2 + (z - last.z) ^ 2 < spacing * spacing then
		return nil
	end
	prints.count += 1
	local slot = (prints.count - 1) % Moon.Max + 1 -- the oldest goes first
	local new: Print = { x = x, z = z, born = now, owner = owner, n = prints.count, slot = slot }
	prints.slots[slot] = new
	prints.changed[slot] = true
	prints.last[owner] = { x = x, z = z }
	return new
end

local function drop(prints: Prints, slot: number)
	prints.slots[slot] = nil
	prints.changed[slot] = true
end

function Moon.fade(prints: Prints, now: number, life: number?) -- life: wet ones at the swimming pool dry sooner
	for slot, one in prints.slots do
		if now - one.born >= (life or Moon.Life) then
			drop(prints, slot)
		end
	end
end

-- The rover rolls over them. Returns how many it took.
function Moon.wipe(prints: Prints, x: number, z: number, radius: number): number
	local count = 0
	for slot, one in prints.slots do
		if (one.x - x) ^ 2 + (one.z - z) ^ 2 <= radius * radius then
			drop(prints, slot)
			count += 1
		end
	end
	return count
end

function Moon.lying(prints: Prints): number
	local count = 0
	for _ in prints.slots do
		count += 1
	end
	return count
end

-- What one monster knows of the trail it is on. at: the print it walks to. done: per owner, the last one it has been to or lost.
-- close, since: how near it has come to that print and when, because some lie where a wide body cannot go.
export type Nose = { at: Print?, done: { [any]: number }, close: number?, since: number? }

function Moon.nose(): Nose
	return { done = {} }
end

-- The next print of the same owner after this one.
local function after(prints: Prints, owner: any, n: number): Print?
	local best: Print? = nil
	for _, one in prints.slots do
		if one.owner == owner and one.n > n and (not best or one.n < best.n) then
			best = one
		end
	end
	return best
end

-- Where a monster standing at x, z goes now, or nothing when it has no trail. Always towards the younger print.
function Moon.follow(prints: Prints, nose: Nose, x: number, z: number, now: number): Print?
	local at = nose.at
	if not at then
		local youngest: Print? = nil
		for _, one in prints.slots do
			if now - one.born <= Moon.Fresh and one.n > (nose.done[one.owner] or 0) and (one.x - x) ^ 2 + (one.z - z) ^ 2 <= Moon.Find ^ 2 and (not youngest or one.n > youngest.n) then
				youngest = one
			end
		end
		nose.at = youngest
		if not youngest then
			return nil
		end
		at = youngest
	end
	local here = at :: Print
	local there = prints.slots[here.slot]
	local gone = there == nil or there.n ~= here.n -- wiped out, faded or overwritten
	local far = math.sqrt((here.x - x) ^ 2 + (here.z - z) ^ 2)
	if not nose.close or not nose.since or far < nose.close - 0.5 then
		nose.close, nose.since = far, now
	end
	local tired = now - (nose.since :: number) > (if far <= Moon.Near then Moon.Patience else Moon.Patience * 4)
	if gone or tired or far <= Moon.Reached then
		nose.close, nose.since = nil, nil
		nose.done[here.owner] = math.max(nose.done[here.owner] or 0, here.n)
		local next = after(prints, here.owner, here.n)
		if not next or (next.x - x) ^ 2 + (next.z - z) ^ 2 > Moon.Lose ^ 2 then
			-- Lost or at its end. It does not pick up the far end of the same jump.
			for _, one in prints.slots do
				if one.owner == here.owner then
					nose.done[here.owner] = math.max(nose.done[here.owner], one.n)
				end
			end
			nose.at = nil
			return nil
		end
		nose.at = next
		return next
	end
	return here
end

-- A monster in low gravity bounds along: how high it is now, after having come this far in all.
function Moon.bound(far: number): number
	return math.abs(math.sin(math.pi * far / Moon.Leap)) * Moon.Hop
end

-- Meteors -------------------------------------------------------------------------------------------------------

-- since: seconds after the doors opened. Which shower is next or running, whether the lamps are red and whether rocks fall.
function Moon.weather(since: number): (number, string?)
	local n = math.floor((since + Moon.Warn) / Moon.Every)
	if n < 1 then
		return 1, nil
	end
	local into = since - n * Moon.Every
	return n, if into < 0 then "Warn" elseif into < Moon.Shower then "Fall" else nil
end

-- What a hit costs. It never takes the last of anybody.
function Moon.cost(health: number): number
	return math.max(0, math.min(Moon.Hurt, health - Moon.Spare))
end

-- The rover -----------------------------------------------------------------------------------------------------

Moon.Rover = { half = 4.5, long = 6.5, wipe = 5, stun = 3, again = 4, rate = 30, grip = 0.6, yard = 30, small = 5, push = 7, reach = 16 } -- how it drives is in Vehicles
-- Seats, from its middle: to its left, up and to its front. Driver first.
Moon.Seats = { { 1.28, 4, 0.5 }, { -1.28, 4, 0.5 } }

export type Rover = { x: number, z: number, yaw: number, speed: number, wheel: number, stop: number } -- stop: what it has hit, see Vehicles.Motion
export type Solid = (x: number, z: number) -> boolean

function Moon.rover(x: number, z: number, yaw: number): Rover
	return { x = x, z = z, yaw = yaw, speed = 0, wheel = 0, stop = 0 }
end

local OUTLINE: { { number } } = { { 0, 0 } }
for _, side in { -1, 1 } do
	for step = -1, 1, 0.25 do
		table.insert(OUTLINE, { side * Moon.Rover.half, step * Moon.Rover.long })
		if math.abs(step) < 1 then
			table.insert(OUTLINE, { step * Moon.Rover.half, side * Moon.Rover.long })
		end
	end
end

-- How much of it would be inside something.
function Moon.stuck(x: number, z: number, yaw: number, solid: Solid): number
	local sin, cos, count = math.sin(yaw), math.cos(yaw), 0
	for _, point in OUTLINE do
		local u, v = point[1], point[2]
		if solid(x + u * cos + v * sin, z - u * sin + v * cos) then
			count += 1
		end
	end
	return count
end

local function try(rover: Rover, far: number, turn: number, solid: Solid): boolean
	local yaw = rover.yaw + turn
	local x, z = rover.x + math.sin(yaw) * far, rover.z + math.cos(yaw) * far
	local count = Moon.stuck(x, z, yaw, solid)
	if count > 0 and count >= Moon.stuck(rover.x, rover.z, rover.yaw, solid) then
		return false
	end
	rover.x, rover.z, rover.yaw = x, z, yaw
	return true
end

-- Gets it off what it has hit, if it was only a graze.
local function graze(rover: Rover, dt: number, steer: number, solid: Solid): boolean
	local way, sin, cos = math.sign(rover.speed), math.sin(rover.yaw), math.cos(rover.yaw)
	local left, right = false, false
	for reach = 0, 2, 0.25 do -- the corner that is nearer to it counts
		for _, point in OUTLINE do
			local u, v = point[1], point[2] + way * (math.abs(rover.speed) * dt + reach)
			if point[2] * way > 0 and math.abs(u) > Moon.Rover.half * 0.4 and solid(rover.x + u * cos + v * sin, rover.z - u * sin + v * cos) then
				left, right = left or u < 0, right or u > 0
			end
		end
		if left or right then
			break
		end
	end
	local side = Vehicles.dodge(left, right, steer)
	local now = Moon.stuck(rover.x, rover.z, rover.yaw, solid)
	for try = 1, if side == 0 then 0 else #Vehicles.Scrape.ahead do
		local new = { x = rover.x, z = rover.z, yaw = rover.yaw, speed = rover.speed }
		Vehicles.graze(new, side, dt, try)
		if Moon.stuck(new.x, new.z, new.yaw, solid) <= now then
			rover.x, rover.z, rover.yaw, rover.speed, rover.stop = new.x, new.z, new.yaw, new.speed, side * (1 + try)
			return true
		end
	end
	return false
end

-- One moment of driving. steer: -1 left to 1 right. gas: -1 back to 1 ahead. Says what it did: "Still", "Drive" or "Bump".
function Moon.drive(rover: Rover, dt: number, steer: number, gas: number, solid: Solid, other: Vehicles.Row?): string -- other: something else that drives by the same rules
	local row = other or Vehicles.List.Rover
	rover.wheel = Vehicles.wheel(rover.wheel, steer, dt)
	rover.speed = Vehicles.pace(row, rover.speed, gas, dt)
	if gas == 0 and math.abs(rover.speed) < 0.2 then
		rover.speed, rover.stop = 0, 0
		return "Still"
	end
	-- It turns wide, and never on the spot. Right is towards larger x when it looks along z, see CapsuleService for the map.
	local turn = Vehicles.turn(row, rover.speed, rover.wheel) * dt
	local far = rover.speed * dt
	-- In short pieces, so that nothing thin is jumped over.
	local pieces = math.max(1, math.ceil(math.abs(far) / 1.5))
	rover.stop = 0
	for _ = 1, pieces do
		if not try(rover, far / pieces, turn / pieces, solid) and not (turn ~= 0 and try(rover, far / pieces, 0, solid)) then
			if graze(rover, dt / pieces, steer, solid) then
				continue
			end
			rover.stop, rover.speed = math.sign(rover.speed), 0
			return "Bump"
		end
	end
	return "Drive"
end

-- Is this spot under it? edge: and this much around it.
function Moon.under(rover: Rover, x: number, z: number, edge: number): boolean
	local dx, dz = x - rover.x, z - rover.z
	local u, v = dx * math.cos(rover.yaw) - dz * math.sin(rover.yaw), dx * math.sin(rover.yaw) + dz * math.cos(rover.yaw)
	return math.abs(u) <= Moon.Rover.half + edge and math.abs(v) <= Moon.Rover.long + edge
end

-- Where somebody who is in its way is pushed to: out to the nearer side.
function Moon.aside(rover: Rover, x: number, z: number): (number, number)
	local dx, dz = x - rover.x, z - rover.z
	local u = dx * math.cos(rover.yaw) - dz * math.sin(rover.yaw)
	local far = (if u >= 0 then Moon.Rover.push else -Moon.Rover.push) - u
	return x + math.cos(rover.yaw) * far, z - math.sin(rover.yaw) * far
end

-- The shy alien ------------------------------------------------------------------------------------------------

-- Who is near, and which way they look (lookX, lookZ, of length 1).
export type Watcher = { id: any, x: number, z: number, lookX: number, lookZ: number }
Moon.Alien = { near = 12, turned = 3, sees = 45, run = 18 }

local function facing(one: Watcher, x: number, z: number): number
	local dx, dz = x - one.x, z - one.z
	local far = math.sqrt(dx * dx + dz * dz)
	return if far < 0.1 then 0 else (dx * one.lookX + dz * one.lookZ) / far
end

-- Who looks at it, within 35 degrees of straight ahead, the nearest of them.
function Moon.watched(x: number, z: number, watchers: { Watcher }): Watcher?
	local best: Watcher?, near = nil, Moon.Alien.sees
	for _, one in watchers do
		local far = math.sqrt((one.x - x) ^ 2 + (one.z - z) ^ 2)
		if far < near and facing(one, x, z) > 0.82 then
			best, near = one, far
		end
	end
	return best
end

-- Counts how long each has had their back to it, close by. Returns whoever has done so long enough.
function Moon.trust(since: { [any]: number }, x: number, z: number, watchers: { Watcher }, dt: number): any?
	local seen: { [any]: boolean } = {}
	for _, one in watchers do
		if (one.x - x) ^ 2 + (one.z - z) ^ 2 <= Moon.Alien.near ^ 2 and facing(one, x, z) < -0.3 then
			seen[one.id] = true
			since[one.id] = (since[one.id] or 0) + dt
			if since[one.id] >= Moon.Alien.turned then
				return one.id
			end
		end
	end
	for id in since do
		if not seen[id] then
			since[id] = nil
		end
	end
	return nil
end

-- The golden ball ----------------------------------------------------------------------------------------------

Moon.Ball = { flies = 120, hole = 24, seconds = 2.5, high = 30 }

-- Hit from where the hitter stands, away from them. open: may it come down there? It falls shorter until it may.
function Moon.hit(x: number, z: number, fromX: number, fromZ: number, open: (number, number) -> boolean): (number, number)
	local dx, dz = x - fromX, z - fromZ
	local far = math.sqrt(dx * dx + dz * dz)
	if far < 0.1 then
		dx, dz, far = 0, 1, 1
	end
	for fly = Moon.Ball.flies, 4, -4 do
		local tx, tz = x + dx / far * fly, z + dz / far * fly
		if math.abs(tx) <= 150 and tz >= 20 and tz <= 300 and open(tx, tz) then
			return tx, tz
		end
	end
	return x, z
end

return Moon
