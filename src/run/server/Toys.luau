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

-- Only a potato is ever thrown, and only by whoever chose to let go of it.
function Toys.throws(habit: string?, byHand: boolean?): boolean
	return habit == "Heat" and byHand == true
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

-- Where the hen lays the next one: the spot furthest from the capsule.
function Toys.furthest(spots: { Grid.Point }): Grid.Point?
	local best, most = nil, -1
	for _, spot in spots do
		local far = spot.x ^ 2 + spot.z ^ 2
		if far > most then
			best, most = spot, far
		end
	end
	return best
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
function Toys.follow(led: Led, floor: Grid.Floor, to: Grid.Point, pace: number, now: number, dt: number, stop: number?)
	if math.sqrt((to.x - led.x) ^ 2 + (to.z - led.z) ^ 2) < (stop or 4) then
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

local function straight(led: Led, x: number, z: number, most: number)
	local gap = math.sqrt((x - led.x) ^ 2 + (z - led.z) ^ 2)
	if gap > 0.01 and most > 0 then
		local go = math.min(most, gap)
		led.x, led.z = led.x + (x - led.x) / gap * go, led.z + (z - led.z) / gap * go
	end
end

-- One step behind the leader. With the leader in the capsule (z below 0) it goes round the walls to the door, and only from there straight in.
function Toys.home(led: Led, floor: Grid.Floor, to: Grid.Point, pace: number, now: number, dt: number)
	if to.z >= 0 then
		Toys.follow(led, floor, to, pace, now, dt)
	elseif led.z < 0 then
		straight(led, to.x, to.z, math.min(pace * dt, math.sqrt((to.x - led.x) ^ 2 + (to.z - led.z) ^ 2) - 3))
	elseif math.abs(led.x) <= 1.5 and led.z <= 4 then
		straight(led, 0, -4, pace * dt)
	else
		Toys.follow(led, floor, { x = 0, z = 2 }, pace, now, dt, 0.5)
	end
end

-- Is the leader still who took it along? A new body, after a reset or a knock-out, is not.
function Toys.same(was: any, body: any, health: number?): boolean
	return body ~= nil and body == was and (health or 0) > 0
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

-- How far once round is.
function Toys.length(lap: { Grid.Point }): number
	local long = 0
	for i, point in lap do
		local after = lap[i % #lap + 1]
		long += math.sqrt((after.x - point.x) ^ 2 + (after.z - point.z) ^ 2)
	end
	return long
end

-- A lap for the car, whatever the place looks like: a ring of open spots around where it stands, at least Tricks' lap studs long. spots:
-- more places to start from, should it stand in a pocket. Never right in front of the capsule.
function Toys.route(floor: Grid.Floor, from: Grid.Point, spots: { Grid.Point }?): { Grid.Point }
	local row = Tricks.List.ToyCar
	local best, long = {} :: { Grid.Point }, 0
	local starts = { from }
	for _, spot in spots or {} do
		table.insert(starts, spot)
	end
	for _, start in starts do
		local id = Grid.nearest(floor, start.x, start.z)
		if not id then
			continue
		end
		local first = Grid.at(floor, id)
		for _, radius in { 30, 45, 22, 65 } do
			local ring = { first }
			for turn = 0, 3 do
				local angle = turn * math.pi / 2
				local at = Grid.nearest(floor, first.x + math.sin(angle) * radius, first.z + math.cos(angle) * radius)
				local point = if at then Grid.at(floor, at) else nil
				if point and point.x ^ 2 + point.z ^ 2 > row.home ^ 2 and Grid.path(floor, ring[#ring], point) then
					table.insert(ring, point)
				end
			end
			local lap = Toys.lap(floor, ring)
			local length = Toys.length(lap)
			if #lap > 1 and length > long then
				best, long = lap, length
			end
			if long >= row.lap then
				return best
			end
		end
	end
	return best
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

-- The lucky block ------------------------------------------------------------------------------------------------------------------------
Toys.Good, Toys.Bad = { "Sweets", "Light", "Door" }, { "Hop", "Call", "Glue" }

-- One round of six, three good and three bad, so nobody has bad luck for long.
function Toys.bag(random: any): { string }
	local bag = table.clone(Toys.Good)
	for _, one in Toys.Bad do
		table.insert(bag, one)
	end
	for i = #bag, 2, -1 do
		local j = random:NextInteger(1, i)
		bag[i], bag[j] = bag[j], bag[i]
	end
	return bag
end

-- The umbrella ---------------------------------------------------------------------------------------------------------------------------
export type Brolly = { open: boolean, ready: number }

function Toys.brolly(): Brolly
	return { open = false, ready = 0 }
end

function Toys.toggle(state: Brolly, clock: number): boolean
	if clock < state.ready then
		return false
	end
	state.open, state.ready = not state.open, clock + Tricks.List.Umbrella.wait
	return true
end

-- The star -------------------------------------------------------------------------------------------------------------------------------
export type Star = { age: number, dark: number, out: boolean }

function Toys.star(): Star
	return { age = 0, dark = 0, out = false }
end

-- "Out": nobody has touched it for too long. "Fall": the next one comes down. Never while somebody holds it.
function Toys.shine(state: Star, dt: number, held: boolean): string?
	local row = Tricks.List.Star
	if held then
		state.dark = 0
		return nil
	end
	state.age += dt
	state.dark += dt
	if state.age >= row.every then
		state.age, state.dark, state.out = 0, 0, false
		return "Fall"
	elseif not state.out and state.dark >= row.glows then
		state.out = true
		return "Out"
	end
	return nil
end

-- The crown ------------------------------------------------------------------------------------------------------------------------------
export type Crown = { king: any?, held: number, last: any?, again: number }

function Toys.crown(): Crown
	return { king = nil, held = 0, last = nil, again = 0 }
end

-- "Fall": it has sat on this head long enough.
function Toys.reign(state: Crown, dt: number, holder: any?, clock: number): string?
	if not holder then -- a short pause on the floor does not start the time again
		state.held = math.max(0, state.held - dt)
		return nil
	elseif holder ~= state.king then
		state.king, state.held = holder, 0
	end
	state.held += dt
	if state.held >= Tricks.List.Crown.reigns then
		state.last, state.again, state.king, state.held = holder, clock + Tricks.List.Crown.rest, nil, 0
		return "Fall"
	end
	return nil
end

-- May this head wear it? The last one has to let somebody else have it first. Alone, a short rest does.
function Toys.crowns(state: Crown, who: any, others: number, clock: number): boolean
	return state.last ~= who or others == 0 and clock >= state.again
end

return Toys
