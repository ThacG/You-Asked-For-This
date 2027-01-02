--!strict
-- The vehicle under whoever drives it, on their own screen. It obeys in the same frame, by the same rules the server uses, and is put right by
-- what the server says. The server never learns where this screen has it, only what the driver wants, so nobody can cheat with it. What the
-- two disagree about is glided over. Pure, so tests/vehicles.luau can drive over a slow line.
local Moon = require(script.Parent.Moon)
local Tractor = require(script.Parent.Tractor)
local Vehicles = require(script.Parent.Vehicles)

local Pilot = {}

export type Slip = { x: number, z: number, yaw: number, bend: number }
export type Pilot = {
	id: string, rig: any, track: Vehicles.Track, stop: number, slip: Slip, -- slip: how far what is drawn lies beside what is reckoned
	number: number, sentAt: number, steer: number, gas: number, goodAt: number,
}
export type Shown = { x: number, z: number, yaw: number, speed: number, wheel: number, bend: number }

Pilot.Often, Pilot.Least = 1 / 15, 1 / 24 -- seconds between two messages, and between two when something has changed. The server takes 30 a second
Pilot.Glide = 7 -- how quickly a slip is made up for
local LOST = 1 -- seconds without anything to compare with, after which the server is simply believed

local function nothing(): boolean
	return false
end

-- Takes over where the vehicle was last seen. number: of the last message this player ever sent, because those must never start over.
function Pilot.new(id: string, at: Vehicles.Motion, number: number, now: number): Pilot
	local rig: any
	if id == "Tractor" then
		rig = { x = at.x, z = at.z, yaw = at.yaw, tx = 0, tz = 0, tyaw = at.bend, speed = at.speed, wheel = at.wheel, fuel = math.huge, trail = {}, gone = 0 }
		Tractor.hang(rig)
	else
		rig = { x = at.x, z = at.z, yaw = at.yaw, speed = at.speed, wheel = at.wheel, stop = 0 }
	end
	return { id = id, rig = rig, track = Vehicles.track(), stop = at.stop, slip = { x = 0, z = 0, yaw = 0, bend = 0 }, number = number, sentAt = -1, steer = 0, gas = 0, goodAt = now }
end

local function spot(pilot: Pilot): Vehicles.Spot
	local rig = pilot.rig
	return { x = rig.x, z = rig.z, yaw = rig.yaw, speed = rig.speed, bend = rig.tyaw or 0 }
end

-- One frame. blocked: is there a wall right in front of its left and its right corner, 1 ahead or -1 behind? Returns the number of the message that has to be sent now.
function Pilot.step(pilot: Pilot, now: number, dt: number, steer: number, gas: number, blocked: (way: number) -> (boolean, boolean)): number?
	local rig, stop = pilot.rig, pilot.stop
	local way = math.sign(if rig.speed ~= 0 then rig.speed else gas)
	local held = math.abs(stop) == 1 and (rig.speed * stop > 0 or (rig.speed == 0 and gas * stop > 0))
	local left, right = false, false
	if way ~= 0 and not held then
		local one, other = blocked(way)
		left, right = one == true, other == true
	end
	local side, try = if pilot.id == "Rover" then Vehicles.dodge(left, right, steer) else 0, 2
	if math.abs(stop) > 1 and way ~= 0 then -- the server sees it scrape along something
		side, try = math.sign(stop), math.abs(stop) - 1
	end
	if side ~= 0 then
		rig.wheel, rig.speed = Vehicles.wheel(rig.wheel, steer, dt), Vehicles.pace(Vehicles.List[pilot.id], rig.speed, gas, dt)
		Vehicles.graze(rig, side, dt, try)
	elseif held or left or right then
		rig.speed, rig.wheel = 0, Vehicles.wheel(rig.wheel, steer, dt)
	elseif pilot.id == "Tractor" then
		if #rig.trail == 0 and (gas < 0 or rig.speed < 0) then -- it does not know where it came from, so it takes a guess: straight
			for back = 3, 1, -1 do
				local ghost = table.clone(rig)
				ghost.x, ghost.z = rig.x - math.sin(rig.yaw) * back, rig.z - math.cos(rig.yaw) * back
				Tractor.hang(ghost)
				table.insert(rig.trail, { ghost.x, ghost.z, ghost.yaw, ghost.tx, ghost.tz, ghost.tyaw })
			end
		end
		Tractor.step(rig, dt, steer, gas, nothing, nothing)
	else
		Moon.drive(rig, dt, steer, gas, nothing, Vehicles.List[pilot.id])
	end
	Vehicles.note(pilot.track, now, spot(pilot))
	local since = now - pilot.sentAt
	local changed = math.abs(steer - pilot.steer) > 0.04 or math.abs(gas - pilot.gas) > 0.04
	if since >= Pilot.Often or (changed and since >= Pilot.Least) then
		pilot.number += 1
		pilot.sentAt, pilot.steer, pilot.gas = now, steer, gas
		Vehicles.sent(pilot.track, pilot.number, now - dt) -- what was wanted in this frame has already moved it
		return pilot.number
	end
	return nil
end

-- The server has said where it was. Returns how far off this screen was.
function Pilot.hear(pilot: Pilot, theirs: Vehicles.Motion, now: number): number?
	local rig, slip = pilot.rig, pilot.slip
	pilot.stop = theirs.stop
	local before, after = spot(pilot), spot(pilot)
	local off = Vehicles.correct(pilot.track, after, theirs)
	if off then
		pilot.goodAt = now
	elseif now - pilot.goodAt > LOST then
		pilot.goodAt, pilot.track.past = now, {}
		after = { x = theirs.x, z = theirs.z, yaw = theirs.yaw, speed = theirs.speed, bend = theirs.bend }
	else
		return nil
	end
	rig.x, rig.z, rig.yaw, rig.speed = after.x, after.z, after.yaw, after.speed
	if rig.tyaw then
		rig.tyaw = after.bend
		Tractor.hang(rig)
	end
	slip.x += before.x - after.x
	slip.z += before.z - after.z
	slip.yaw += Vehicles.fold(before.yaw - after.yaw)
	slip.bend += Vehicles.fold(before.bend - after.bend)
	if slip.x ^ 2 + slip.z ^ 2 > Vehicles.Snap ^ 2 then
		slip.x, slip.z, slip.yaw, slip.bend = 0, 0, 0, 0
	end
	return off
end

-- Makes up for a part of every slip.
function Pilot.ease(slip: Slip, dt: number)
	local left = math.exp(-Pilot.Glide * dt)
	slip.x, slip.z, slip.yaw, slip.bend = slip.x * left, slip.z * left, slip.yaw * left, slip.bend * left
end

function Pilot.shown(pilot: Pilot): Shown
	local rig, slip = pilot.rig, pilot.slip
	return { x = rig.x + slip.x, z = rig.z + slip.z, yaw = rig.yaw + slip.yaw, speed = rig.speed, wheel = rig.wheel, bend = (rig.tyaw or 0) + slip.bend }
end

return Pilot
