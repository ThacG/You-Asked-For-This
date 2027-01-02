--!strict
-- How everything that is driven feels, the same for the rover of the moon and the tractor of the farm: speeding up, braking, rolling out,
-- steering that gets calmer with speed, and the sway of the body. Also how the two ends agree: the server alone decides where a vehicle is.
-- The screen of the driver runs the same rules ahead of it, so that a key is felt at once, and is put right whenever the server says where
-- the vehicle really was. Everybody else sees it a moment late and smoothly. Pure, so tests/vehicles.luau can drive.
-- Map space as everywhere: z grows away from the capsule, x to the right of whoever looks along it, a vehicle looks along (sin, cos).
local Vehicles = {}

export type Wheel = { name: string, x: number, y: number, z: number, turn: number, steers: boolean } -- name: its model. x to the left, y is also its radius
export type Row = {
	name: string, drive: string, ride: string, -- what the attribute Ride of the driver and of the others says
	set: string, body: string, block: string?, -- its models: the folder, the body, and all wheels in one piece while there are no single ones
	top: number, back: number, gain: number, brake: number, coast: number, -- studs a second, and studs a second more or less in a second
	bend: number, calm: number, -- radians for each stud with the wheel all the way round, and how much of that is gone at full speed
	half: number, long: number, up: number, -- half its width and length, and how high the middle of its body part is
	pulse: number, pitch: number, horn: number, loud: number, -- the sound of its engine and of its horn
	sit: number?, -- how much higher the eyes of its driver are, where the steering wheel would be in front of them
	wheels: { Wheel },
	coats: boolean?, -- every one has a model of its own: the name of the body with its number behind it, and the plain one where that is missing
	seats: { { number } }?, -- where somebody sits, for those that have no module of their own
}

Vehicles.Wheel = { go = 4.5, home = 7 } -- how fast the steering wheel turns, from the middle to one side is 1, and how fast it comes back
Vehicles.Late = 0.12 -- seconds that everybody but the driver sees a vehicle late
Vehicles.Snap = 14 -- an error larger than this is not glided over
Vehicles.Trust = 0.35 -- how much of an error is put right with every message. All of it from Large on
Vehicles.Large = 5
Vehicles.Horn = 0.8 -- seconds between two honks

local function wheel(name: string, x: number, y: number, z: number, steers: boolean): Wheel
	return { name = name, x = x, y = y, z = z, turn = if x < 0 then 180 else 0, steers = steers }
end
Vehicles.List = {
	Rover = {
		name = "MOON ROVER", drive = "RoverDrive", ride = "RoverSeat", set = "MoonPieces", body = "MoonRover", block = "Wheels",
		top = 34, back = 12, gain = 24, brake = 52, coast = 15, bend = 0.1, calm = 0.65, half = 4.5, long = 6.5, up = 2.5,
		pulse = 0.7, pitch = 1, horn = 1.25, loud = 0.35,
		wheels = { wheel("RoverWheel", 3.6, 2.1, 4.45, true), wheel("RoverWheel", -3.6, 2.1, 4.45, true), wheel("RoverWheel", 3.6, 2.1, -4.3, false), wheel("RoverWheel", -3.6, 2.1, -4.3, false) },
	},
	Tractor = {
		name = "TRACTOR", drive = "Drive", ride = "Trailer", set = "FarmPieces", body = "FarmTractor", block = nil,
		top = 20, back = 9, gain = 13, brake = 34, coast = 11, bend = 0.1, calm = 0.4, half = 4, long = 7, up = 3,
		pulse = 0.85, pitch = 0.55, horn = 0.6, loud = 0.5, sit = 1.3,
		wheels = { wheel("WheelFront", 3.35, 1.95, 5.2, true), wheel("WheelFront", -3.35, 1.95, 5.2, true), wheel("WheelBack", 3.38, 3.4, -4.1, false), wheel("WheelBack", -3.38, 3.4, -4.1, false) },
	},
	Bumper = { -- there are six of them, see shared/Rides and RideActs
		name = "BUMPER CAR", drive = "Bumpers", ride = "BumperSeat", set = "ThemeParkPieces", body = "BumperCar", block = nil,
		top = 19, back = 10, gain = 26, brake = 40, coast = 12, bend = 0.15, calm = 0.35, half = 3, long = 4, up = 2.5,
		pulse = 0.5, pitch = 1.7, horn = 1.6, loud = 0.16,
		wheels = {}, seats = { { 0, 1.86, -0.6 } }, coats = true,
	},
} :: { [string]: Row }

-- The model of this one: in its own colour if there is one, or the plain one.
function Vehicles.coat(row: Row, number: any, has: (string) -> boolean): string
	local own = if row.coats and type(number) == "number" then `{row.body}{number}` else row.body
	return if has(own) then own else row.body
end

-- Which vehicle somebody with this attribute Ride is on, and whether they drive it.
function Vehicles.of(ride: any): (string?, boolean)
	for id, row in Vehicles.List do
		if ride == row.drive or ride == row.ride then
			return id, ride == row.drive
		end
	end
	return nil, false
end

-- A number from a driver, or nothing if it is not one.
function Vehicles.input(value: any): number?
	return if type(value) == "number" and value == value and math.abs(value) < 1e6 then math.clamp(value, -1, 1) else nil
end

-- The number of a message. They may overtake each other on their way, and only a newer one counts.
function Vehicles.newer(value: any, last: number): boolean
	return type(value) == "number" and value == value and value > last and value < 1e9 and value % 1 == 0
end

function Vehicles.fold(angle: number): number
	return (angle + math.pi) % (2 * math.pi) - math.pi
end

-- Driving ------------------------------------------------------------------------------------------------------------

-- The next speed. gas: -1 back to 1 ahead. Against the way it rolls it brakes first. Without gas it rolls out. It pulls hardest from a stand.
function Vehicles.pace(row: Row, speed: number, gas: number, dt: number): number
	local want = if gas >= 0 then gas * row.top else gas * row.back
	local rate
	if want * speed < 0 then
		rate, want = row.brake, 0 -- it stands for a moment before it goes the other way
	elseif math.abs(want) < math.abs(speed) then
		rate = row.coast
	else
		rate = row.gain * (1 - 0.55 * math.min(1, math.abs(speed) / (if want >= 0 then row.top else row.back)))
	end
	return speed + math.clamp(want - speed, -rate * dt, rate * dt)
end

-- Where the steering wheel is next, -1 left to 1 right. It follows the thumb quickly, but never in one step.
function Vehicles.wheel(now: number, steer: number, dt: number): number
	local rate = if steer * now < 0 or math.abs(steer) < math.abs(now) then Vehicles.Wheel.home else Vehicles.Wheel.go
	return now + math.clamp(steer - now, -rate * dt, rate * dt)
end

-- How far it turns in a second. Never on the spot, the other way round in reverse, and wider the faster it is.
function Vehicles.turn(row: Row, speed: number, wheel: number): number
	return wheel * speed * row.bend * (1 - row.calm * math.min(1, math.abs(speed) / row.top))
end

-- Something is in front of one corner only, or the driver steers away from it: it scrapes along and turns off, and does not stand there as if
-- glued on. side: where it goes, 1 is the side it steers to with 1. Slower the longer it scrapes. try: which share of its way still goes
-- ahead, the number in Scrape.ahead. Nearly head-on it has to turn first.
Vehicles.Scrape = { turn = 1.9, slow = 1.6, ahead = { 0.6, 0.2, -0.15 } }
function Vehicles.graze(one: { x: number, z: number, yaw: number, speed: number }, side: number, dt: number, try: number)
	local way, far = math.sign(one.speed), one.speed * dt
	one.yaw += side * way * Vehicles.Scrape.turn * dt
	local sin, cos, out = math.sin(one.yaw), math.cos(one.yaw), side * math.abs(far) * 0.6
	one.x += sin * far * Vehicles.Scrape.ahead[try] + cos * out
	one.z += cos * far * Vehicles.Scrape.ahead[try] - sin * out
	one.speed *= math.exp(-Vehicles.Scrape.slow * dt)
end

-- Which way it gets off, if at all. left and right: is something in front of that corner?
function Vehicles.dodge(left: boolean, right: boolean, steer: number): number
	return if left ~= right then (if left then 1 else -1) elseif left and math.abs(steer) > 0.3 then math.sign(steer) else 0
end

-- How far the front wheels are turned for the eye.
function Vehicles.lock(row: Row, speed: number, wheel: number): number
	return wheel * 0.55 * (1 - 0.5 * math.min(1, math.abs(speed) / row.top))
end

-- How much further a wheel has rolled, in radians. The one outside in a bend goes further. x: to the left of the middle.
function Vehicles.roll(far: number, turned: number, x: number, radius: number): number
	return (far + turned * x) / radius
end

-- The body --------------------------------------------------------------------------------------------------------

export type Sway = { pitch: number, pitchV: number, roll: number, rollV: number, up: number, upV: number }

function Vehicles.sway(): Sway
	return { pitch = 0, pitchV = 0, roll = 0, rollV = 0, up = 0, upV = 0 }
end

local function spring(at: number, speed: number, goal: number, stiff: number, damp: number, dt: number): (number, number)
	local new = speed + ((goal - at) * stiff - speed * damp) * dt
	return at + new * dt, new
end

-- One frame of its springs. push: how much faster it gets, side: how hard the bend pulls, both in studs a second in a second. bump: how fast
-- the ground comes up. pitch above 0 lifts the nose, roll above 0 leans to the right, up is in studs. calm: it does not sway at all.
function Vehicles.lean(sway: Sway, dt: number, push: number, side: number, bump: number, calm: boolean?)
	if calm then
		sway.pitch, sway.pitchV, sway.roll, sway.rollV, sway.up, sway.upV = 0, 0, 0, 0, 0, 0
		return
	end
	local left = math.min(dt, 0.1)
	while left > 0 do -- in short steps, or the springs would throw it about on a slow phone
		local step = math.min(left, 1 / 120)
		left -= step
		sway.pitch, sway.pitchV = spring(sway.pitch, sway.pitchV, math.clamp(push * 0.0012, -0.045, 0.035), 90, 13, step)
		sway.roll, sway.rollV = spring(sway.roll, sway.rollV, math.clamp(-side * 0.0016, -0.055, 0.055), 80, 12, step)
		sway.up, sway.upV = spring(sway.up, sway.upV, math.clamp(-bump * 0.03, -0.22, 0.22), 120, 11, step)
	end
end

-- What the server says --------------------------------------------------------------------------------------------

-- t: when, on the clock of the server. ack: the last message of the driver it had heard, and held: for how long it had acted on that. stop: 1 or
-- -1 while something holds it that way. While it scrapes along something it is side * (1 + try), so 2 to 4 or -2 to -4. bend: where its trailer points, if it has one. high: how high the ground is there, in the world.
export type Motion = { t: number, x: number, z: number, yaw: number, speed: number, wheel: number, ack: number, held: number, stop: number, bend: number, high: number }

function Vehicles.pack(one: Motion): string
	return string.format("%.3f;%.3f;%.3f;%.4f;%.2f;%.2f;%d;%.3f;%d;%.4f;%.2f", one.t, one.x, one.z, one.yaw, one.speed, one.wheel, one.ack, one.held, one.stop, one.bend, one.high)
end

function Vehicles.read(text: any): Motion?
	if type(text) ~= "string" then
		return nil
	end
	local list = {}
	for _, word in string.split(text, ";") do
		local number = tonumber(word)
		if not number or number ~= number then
			return nil
		end
		table.insert(list, number)
	end
	if #list ~= 11 then
		return nil
	end
	return { t = list[1], x = list[2], z = list[3], yaw = list[4], speed = list[5], wheel = list[6], ack = list[7], held = list[8], stop = list[9], bend = list[10], high = list[11] }
end

-- For the driver -----------------------------------------------------------------------------------------------------

export type Spot = { x: number, z: number, yaw: number, speed: number, bend: number }
export type Past = { t: number, x: number, z: number, yaw: number, speed: number, bend: number }
export type Track = { past: { Past }, sent: { [number]: number }, first: number } -- where it was on this screen, and when each message left

function Vehicles.track(): Track
	return { past = {}, sent = {}, first = 1 }
end

function Vehicles.note(track: Track, t: number, at: Spot)
	table.insert(track.past, { t = t, x = at.x, z = at.z, yaw = at.yaw, speed = at.speed, bend = at.bend })
	while #track.past > 2 and t - track.past[1].t > 1.5 do
		table.remove(track.past, 1)
	end
end

function Vehicles.sent(track: Track, number: number, t: number)
	track.sent[number] = t
	track.sent[number - 60] = nil
end

local function between(a: number, b: number, share: number): number
	return a + (b - a) * share
end

-- Where this screen had it then.
function Vehicles.was(track: Track, t: number): Spot?
	local past = track.past
	if #past == 0 or t < past[1].t - 0.05 then
		return nil
	end
	for i = #past, 1, -1 do
		local a, b = past[i], past[i + 1]
		if a.t <= t or i == 1 then
			if not b then
				return a
			end
			local share = math.clamp((t - a.t) / math.max(b.t - a.t, 1e-4), 0, 1)
			return { x = between(a.x, b.x, share), z = between(a.z, b.z, share), yaw = a.yaw + Vehicles.fold(b.yaw - a.yaw) * share, speed = between(a.speed, b.speed, share), bend = a.bend + Vehicles.fold(b.bend - a.bend) * share }
		end
	end
	return nil
end

-- Moves a spot the way that takes where it was to where it should have been.
local function carry(one: any, was: Spot, dx: number, dz: number, turn: number, faster: number, bend: number)
	local u, v, sin, cos = one.x - was.x, one.z - was.z, math.sin(turn), math.cos(turn)
	one.x, one.z = was.x + dx + u * cos + v * sin, was.z + dz + v * cos - u * sin
	one.yaw += turn
	one.speed += faster
	one.bend += bend
end

-- Puts the vehicle of the driver right. at is moved, and everything noted since then with it, so that no error is counted twice. Returns how
-- far off it was, or nothing when this message cannot be compared with anything.
function Vehicles.correct(track: Track, at: Spot, theirs: Motion): number?
	local left = track.sent[theirs.ack]
	local was = left and Vehicles.was(track, left + theirs.held)
	if not left or not was then
		return nil
	end
	local dx, dz, turn = theirs.x - was.x, theirs.z - was.z, Vehicles.fold(theirs.yaw - was.yaw)
	local off = math.sqrt(dx * dx + dz * dz)
	local share = if off > Vehicles.Large then 1 else Vehicles.Trust
	dx, dz, turn = dx * share, dz * share, turn * share
	local faster, bend = (theirs.speed - was.speed) * share, Vehicles.fold(theirs.bend - was.bend) * share
	local from = left + theirs.held
	for _, one in track.past do
		if one.t >= from - 1e-6 then
			carry(one, was, dx, dz, turn, faster, bend)
		end
	end
	carry(at, was, dx, dz, turn, faster, bend)
	return off
end

-- For everybody else ---------------------------------------------------------------------------------------------------

export type Film = { Motion }

function Vehicles.film(film: Film, one: Motion)
	local last = film[#film]
	if last and one.t <= last.t then
		if last.t - one.t > 5 then
			table.clear(film) -- another round has begun
		else
			return
		end
	end
	if last and one.t - last.t > 0.3 and #film > 0 then -- it stood still in between, so it leaves from there now and not since then
		local still = table.clone(last)
		still.t = one.t - 0.05
		table.insert(film, still)
	end
	table.insert(film, one)
	while #film > 20 do
		table.remove(film, 1)
	end
end

-- Where it was then, between two messages. A little further than the last one, when the next is late.
function Vehicles.look(film: Film, t: number): Motion?
	local last = film[#film]
	if not last then
		return nil
	elseif t >= last.t then
		local on = table.clone(last)
		local more = if math.abs(last.stop) == 1 then 0 else math.min(t - last.t, 0.15)
		on.x += math.sin(last.yaw) * last.speed * more
		on.z += math.cos(last.yaw) * last.speed * more
		return on
	end
	for i = #film - 1, 1, -1 do
		local a, b = film[i], film[i + 1]
		if a.t <= t then
			local share, on = (t - a.t) / math.max(b.t - a.t, 1e-4), table.clone(b)
			on.x, on.z, on.yaw = between(a.x, b.x, share), between(a.z, b.z, share), a.yaw + Vehicles.fold(b.yaw - a.yaw) * share
			on.speed, on.wheel, on.high = between(a.speed, b.speed, share), between(a.wheel, b.wheel, share), between(a.high, b.high, share)
			on.bend = a.bend + Vehicles.fold(b.bend - a.bend) * share
			return on
		end
	end
	return table.clone(film[1])
end

return Vehicles
