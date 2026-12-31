--!strict
-- Wave five's things to bring home: the hot potato, the egg, the unicorn, the teddy and the toy car. Pure rules in map space, the caller
-- supplies the time, the ground and the people. The numbers are in Tricks.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Grid = require(script.Parent.Creatures.Grid)
local Tricks = require(ReplicatedStorage.Run.Tricks)

local Toys = {}

-- The potato ---------------------------------------------------------------------------------------------------------------------------
export type Potato = { holder: any?, held: number, cool: number } -- seconds in these hands, and seconds until it may be taken again

function Toys.potato(): Potato
	return { holder = nil, held = 0, cool = 0 }
end

-- "Drop": too hot, it has to go. around: wet and warm, where it is now.
function Toys.heat(state: Potato, dt: number, holder: any?, around: { wet: boolean?, warm: boolean? }): string?
	local row = Tricks.List.Potato
	if holder then
		if holder ~= state.holder then -- caught, so it starts again
			state.holder, state.held = holder, 0
		end
		state.cool = row.cools
		state.held += dt
		if state.held >= row.holds then
			state.holder, state.held = nil, 0
			return "Drop"
		end
		return nil
	end
	state.holder, state.held = nil, 0
	if around.wet then
		state.cool = 0
	elseif not around.warm then
		state.cool = math.max(0, state.cool - dt)
	end
	return nil
end

-- The egg ------------------------------------------------------------------------------------------------------------------------------
export type Egg = { cracks: number, clean: number, rest: number, hatched: boolean } -- clean: seconds carried since the last crack

function Toys.egg(): Egg
	return { cracks = 0, clean = 0, rest = 0, hatched = false }
end

-- A knock. "Cracked", "Scrambled" with the last one, and nothing right after a knock or once it has hatched.
function Toys.knock(state: Egg): string?
	if state.hatched or state.rest > 0 then
		return nil
	end
	state.cracks, state.clean, state.rest = state.cracks + 1, 0, Tricks.List.NestEgg.rest
	if state.cracks >= Tricks.List.NestEgg.cracks then
		state.cracks = 0 -- the hen lays a new one
		return "Scrambled"
	end
	return "Cracked"
end

function Toys.nurse(state: Egg, dt: number, carried: boolean): string?
	state.rest = math.max(0, state.rest - dt)
	if carried and not state.hatched then
		state.clean += dt
		if state.clean >= Tricks.List.NestEgg.hatches then
			state.hatched = true
			return "Hatched"
		end
	end
	return nil
end

-- The teddy ----------------------------------------------------------------------------------------------------------------------------
export type Teddy = { down: number, cry: number }

function Toys.teddy(): Teddy
	return { down = 0, cry = 0 }
end

function Toys.cry(state: Teddy, dt: number, held: boolean): boolean
	local row = Tricks.List.Teddy
	if held then
		state.down, state.cry = 0, 0
		return false
	end
	state.down += dt
	if state.down >= row.after and state.down >= state.cry then
		state.cry = state.down + row.again
		return true
	end
	return false
end

-- The unicorn --------------------------------------------------------------------------------------------------------------------------
-- It trusts empty hands that do not run.
function Toys.trusts(holds: boolean, running: boolean): boolean
	return not holds and not running
end

export type Led = { x: number, z: number, way: { Grid.Point }, step: number, again: number }

function Toys.led(x: number, z: number): Led
	return { x = x, z = z, way = {}, step = 1, again = 0 }
end

-- Comes along behind its leader, round every corner.
function Toys.follow(led: Led, floor: Grid.Floor, to: Grid.Point, pace: number, now: number, dt: number)
	if math.sqrt((to.x - led.x) ^ 2 + (to.z - led.z) ^ 2) < 4 then
		return
	end
	if now >= led.again or led.step > #led.way then
		led.again, led.way, led.step = now + 0.5, Grid.path(floor, led, to) or {}, 1
	end
	local left = pace * dt
	while left > 0 and led.way[led.step] do
		local goal = led.way[led.step]
		local dx, dz = goal.x - led.x, goal.z - led.z
		local far = math.sqrt(dx * dx + dz * dz)
		if far <= left then
			led.x, led.z, left = goal.x, goal.z, left - far
			led.step += 1
		else
			led.x, led.z, left = led.x + dx / far * left, led.z + dz / far * left, 0
		end
	end
end

-- The car ------------------------------------------------------------------------------------------------------------------------------
-- It drives its lap, there and round again. way: 1 or -1. stopped: seconds it stands still, and only then can it be caught.
export type Car = { x: number, z: number, lap: { Grid.Point }, at: number, way: number, stopped: number, turns: { number }, wound: number, honked: number }

-- The lap through these spots, in order and back to the first.
function Toys.lap(floor: Grid.Floor, spots: { Grid.Point }): { Grid.Point }
	local lap: { Grid.Point } = {}
	for i, spot in spots do
		for _, point in Grid.path(floor, spot, spots[i % #spots + 1]) or {} do
			local last = lap[#lap]
			if not last or math.abs(last.x - point.x) + math.abs(last.z - point.z) > 0.5 then
				table.insert(lap, point)
			end
		end
	end
	return lap
end

function Toys.car(lap: { Grid.Point }): Car
	local from = lap[1] or { x = 0, z = 40 }
	return { x = from.x, z = from.z, lap = lap, at = 2, way = 1, stopped = 0, turns = {}, wound = 0, honked = 0 }
end

-- Whoever is near may stand anywhere. Wherever the car was put down, it takes its lap up at the nearest spot.
function Toys.place(car: Car, x: number, z: number)
	car.x, car.z = x, z
	local near = math.huge
	for i, point in car.lap do
		local gap = (point.x - x) ^ 2 + (point.z - z) ^ 2
		if gap < near then
			car.at, near = i, gap
		end
	end
end

local function step(car: Car, from: number): number
	return (from - 1 + car.way) % #car.lap + 1
end

-- blockers: whatever stands in its way, people and heavy things. "Honk" before a corner, "Turn" when it turns round, "Stuck" when it has
-- somebody on both sides, "Dizzy" after turning too often, "Unwound" when its spring has run down.
function Toys.drive(car: Car, blockers: { Grid.Point }, now: number, dt: number): string?
	local row = Tricks.List.ToyCar
	if car.stopped > 0 then
		car.stopped = math.max(0, car.stopped - dt)
		return nil
	elseif #car.lap < 2 then
		car.stopped = 1
		return nil
	end
	car.wound += dt
	if car.wound >= row.winds then
		car.wound, car.stopped = 0, row.rest
		return "Unwound"
	end
	local goal = car.lap[car.at]
	local dx, dz = goal.x - car.x, goal.z - car.z
	local far = math.sqrt(dx * dx + dz * dz)
	if far < 0.05 then
		car.at = step(car, car.at)
		return nil
	end
	local ux, uz = dx / far, dz / far
	local ahead, behind = false, false
	for _, one in blockers do
		local bx, bz = one.x - car.x, one.z - car.z
		local gap = math.sqrt(bx * bx + bz * bz)
		if gap < row.sees then
			local along = if gap < 0.1 then 1 else (bx * ux + bz * uz) / gap
			ahead = ahead or along > 0.5 and gap < row.stops
			behind = behind or along < -0.5
		end
	end
	if ahead and behind then
		car.stopped = 0.6
		return "Stuck"
	elseif ahead then
		car.way = -car.way
		car.at = step(car, car.at) -- the other end of the leg it is on
		table.insert(car.turns, now)
		while now - car.turns[1] > row.within do
			table.remove(car.turns, 1)
		end
		if #car.turns >= row.dizzy then
			table.clear(car.turns)
			car.stopped = row.spins
			return "Dizzy"
		end
		return "Turn"
	end
	local go = math.min(far, row.speed * dt)
	car.x, car.z = car.x + ux * go, car.z + uz * go
	if car.honked ~= car.at and far - go < row.honks then
		local after = car.lap[step(car, car.at)]
		local ax, az = after.x - goal.x, after.z - goal.z
		local length = math.sqrt(ax * ax + az * az)
		if length > 0.1 and (ax * ux + az * uz) / length < 0.7 then
			car.honked = car.at
			return "Honk"
		end
	end
	return nil
end

return Toys
