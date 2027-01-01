--!strict
-- Under water: the air everybody carries, the currents, the clam, the whale and what floats. Pure rules in map space, no Roblox parts.
-- DeepActs runs them on the server, DeepController draws them. Nobody comes to harm here: whoever is out of air is fetched by a turtle.
local Deep = {}

Deep.Air = 60 -- seconds of air, drawn as bubbles
Deep.Bubbles = 6
Deep.Low = 15 -- the bubbles blink from here on
Deep.BellReach = 7 -- around a diving bell
Deep.Fill = 4 -- seconds from empty to full in a bell, a dome or the capsule
Deep.VentEvery = 15
Deep.VentBlows = 2 -- how long the column stands
Deep.VentReach = 5
Deep.VentAir = 15
Deep.FriendReach = 8
Deep.Give = 5 -- a second, from the one with more air to the one with less
Deep.Turtle = 3 -- seconds the ride takes
Deep.TurtleAir = 30
Deep.Wide = 14 -- of a current
Deep.Push = 12 -- studs a second
Deep.Loose = 0.5 -- loot goes this much of it
Deep.Turn = 40 -- seconds until a current turns round
Deep.Warn = 5
Deep.Jump = 2 -- times as high
Deep.Fall = 12 -- studs a second, coming down
Deep.Walk = 0.8 -- a fifth slower, monsters too
Deep.Monster = 0.8
Deep.Water = { Croc = true, Octopus = true, Frog = true } :: { [string]: boolean } -- at home here, so not slowed
Deep.ClamEvery = 10
Deep.ClamOpen = 4
Deep.ClamLate = 3 -- from here on a hand is caught as it shuts
Deep.ClamHeld = 3
Deep.WhaleReach = 60
Deep.WhaleDrift = 40
Deep.FloatHigh = 8
Deep.FloatTime = 6
Deep.FloatRise = 1 -- seconds up, and the same down
Deep.FloatDrift = 4 -- studs a second with the current

export type Lane = { x: number, z: number, tx: number, tz: number } -- from a far spot to beside the capsule

function Deep.bubbles(air: number): number
	return math.clamp(math.ceil(air / Deep.Air * Deep.Bubbles - 1e-9), 0, Deep.Bubbles)
end

function Deep.breathe(air: number, dt: number, filling: boolean): number
	return if filling then math.min(Deep.Air, air + Deep.Air / Deep.Fill * dt) else math.max(0, air - dt)
end

-- Two friends side by side: what each has afterwards. Never more than would make them equal.
function Deep.share(a: number, b: number, dt: number): (number, number)
	local give = math.min(Deep.Give * dt, math.abs(a - b) / 2)
	if a < b then
		return a + give, b - give
	end
	return a - give, b + give
end

-- The number of the blow of vent index that stands right now, or nothing. They do not all blow at once.
function Deep.blow(time: number, index: number): number?
	local at = time + index * 4
	return if at % Deep.VentEvery < Deep.VentBlows then math.floor(at / Deep.VentEvery) else nil
end

-- Two bands from the far corners to beside the capsule.
function Deep.lanes(random: Random): { Lane }
	local list = {}
	for _, side in { -1, 1 } do
		table.insert(list, { x = side * random:NextInteger(70, 120), z = random:NextInteger(220, 280), tx = side * 16, tz = 30 })
	end
	return list
end

-- 1: towards the capsule, -1: away from it.
function Deep.way(time: number): number
	return if math.floor(time / Deep.Turn) % 2 == 0 then 1 else -1
end

function Deep.warns(time: number): boolean
	return time % Deep.Turn >= Deep.Turn - Deep.Warn
end

-- What the water does to somebody here, in studs a second.
function Deep.current(lanes: { Lane }, x: number, z: number, time: number): (number, number)
	for _, lane in lanes do
		local dx, dz = lane.tx - lane.x, lane.tz - lane.z
		local long = math.sqrt(dx * dx + dz * dz)
		local t = ((x - lane.x) * dx + (z - lane.z) * dz) / (long * long)
		if t >= 0 and t <= 1 and math.sqrt((x - lane.x - dx * t) ^ 2 + (z - lane.z - dz * t) ^ 2) <= Deep.Wide / 2 then
			local speed = Deep.Push * Deep.way(time) / long
			return dx * speed, dz * speed
		end
	end
	return 0, 0
end

-- The number of the nearest of these, or nothing.
function Deep.nearest(spots: { { x: number, z: number } }, x: number, z: number): number?
	local best, far = nil, math.huge
	for i, spot in spots do
		local d = (spot.x - x) ^ 2 + (spot.z - z) ^ 2
		if d < far then
			best, far = i, d
		end
	end
	return best
end

-- Reaching into the clam at this moment: "Pearl", "Caught" as it shuts, or "Shut" when there is nothing to reach into.
function Deep.clam(time: number): string
	local at = time % Deep.ClamEvery
	return if at < Deep.ClamLate then "Pearl" elseif at < Deep.ClamOpen + 0.5 then "Caught" else "Shut"
end

-- Where loot goes that the whale passes over: towards the capsule, never closer than ten studs. Nothing outside its shadow moves.
function Deep.drifts(x: number, z: number, shadowX: number, shadowZ: number): (number?, number?)
	if (x - shadowX) ^ 2 + (z - shadowZ) ^ 2 > Deep.WhaleReach ^ 2 then
		return nil, nil
	end
	local far = math.sqrt(x * x + z * z)
	local go = math.min(Deep.WhaleDrift, far - 10)
	if go <= 0 then
		return nil, nil
	end
	return x - x / far * go, z - z / far * go
end

-- How high something that floats is, this long after it was let go.
function Deep.float(since: number): number
	if since < 0 or since >= Deep.FloatTime then
		return 0
	end
	return Deep.FloatHigh * math.min(1, since / Deep.FloatRise, (Deep.FloatTime - since) / Deep.FloatRise)
end

return Deep
