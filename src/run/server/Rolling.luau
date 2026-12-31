--!strict
-- Rolls the football over a map, in map space: friction, bounces off whatever is solid, slopes, and the way out when it lies badly.
-- Pure rules without parts. ContractService moves the thing and says what is solid.
local Row = require(game:GetService("ReplicatedStorage").Run.Rolling)

local Rolling = {}

export type Ball = {
	x: number, z: number, vx: number, vz: number, high: number, startX: number, startZ: number,
	corner: number, lost: number, check: number, -- seconds it has lain in a corner, had no way, and since that was last looked at
	air: number, fromX: number, fromZ: number, toX: number, toZ: number, -- a lifting kick in flight
}
export type World = {
	open: (number, number) -> boolean, -- may it be here? The doorway of the capsule counts
	inside: (number, number) -> boolean, -- is this in the capsule?
	way: (number, number) -> boolean, -- is there any way from here to the capsule?
	height: ((number, number) -> number)?, -- the ground of an open place
	through: ((number, number) -> number?)?, -- in the opening at the end of some stairs, how much further along Z it is from there on, see Grid.through
	drag: number, -- share of the usual friction, less on a slippery floor and in low gravity
}

function Rolling.new(x: number, z: number): Ball
	return { x = x, z = z, vx = 0, vz = 0, high = 0, startX = x, startZ = z, corner = 0, lost = 0, check = 0, air = 0, fromX = x, fromZ = z, toX = x, toZ = z }
end

function Rolling.speed(ball: Ball): number
	return math.sqrt(ball.vx ^ 2 + ball.vz ^ 2)
end

local function free(world: World, x: number, z: number): boolean
	return world.inside(x, z) or world.open(x, z)
end

-- Three of eight sides shut close by.
function Rolling.cornered(world: World, x: number, z: number): boolean
	local shut = 0
	for i = 0, 7 do
		local turn = i * math.pi / 4
		if not free(world, x + math.sin(turn) * 3, z + math.cos(turn) * 3) then
			shut += 1
		end
	end
	return shut >= 3
end

-- Somewhere to come down that is better than here: the way of the kick first, then whatever is closest to it.
local function landing(ball: Ball, world: World, dx: number, dz: number): (number?, number?)
	local first, asked = math.atan2(dx, dz), 0
	for i = 0, 15 do
		local turn = first + (if i % 2 == 0 then 1 else -1) * math.ceil(i / 2) * math.pi / 8
		for far = Row.Hop, 4, -2 do
			local x, z = ball.x + math.sin(turn) * far, ball.z + math.cos(turn) * far
			if world.inside(x, z) then
				return x, z
			elseif asked < 10 and world.open(x, z) and not Rolling.cornered(world, x, z) then
				asked += 1 -- looking for a way takes a while, so not for ever
				if world.way(x, z) then
					return x, z
				end
			end
		end
	end
	return nil, nil
end

-- Gives "Roll", "Lift" when it goes over whatever held it, or nil when it cannot be kicked now.
function Rolling.kick(ball: Ball, world: World, dx: number, dz: number, speed: number): string?
	local long = math.sqrt(dx * dx + dz * dz)
	if ball.air > 0 or long < 0.01 then
		return nil
	end
	dx, dz = dx / long, dz / long
	if ball.corner >= Row.Corner then
		local x, z = landing(ball, world, dx, dz)
		if x and z then
			ball.air, ball.fromX, ball.fromZ, ball.toX, ball.toZ, ball.vx, ball.vz, ball.corner = Row.Air, ball.x, ball.z, x, z, 0, 0, 0
			return "Lift"
		end
	end
	local pace = math.min(Row.Most, speed)
	ball.vx, ball.vz = dx * pace, dz * pace
	return "Roll"
end

local function home(ball: Ball)
	ball.x, ball.z, ball.vx, ball.vz, ball.high, ball.air, ball.lost, ball.corner = ball.startX, ball.startZ, 0, 0, 0, 0, 0, 0
end

-- Gives "Inside" when it rolls into the capsule, "Home" when it came back to its start, "Bounce" off something solid, or nil.
function Rolling.step(ball: Ball, world: World, dt: number): string?
	if world.inside(ball.x, ball.z) then
		ball.vx, ball.vz, ball.high, ball.air = 0, 0, 0, 0
		return "Inside"
	end
	if ball.air > 0 then
		ball.air = math.max(0, ball.air - dt)
		local t = 1 - ball.air / Row.Air
		ball.x, ball.z, ball.high = ball.fromX + (ball.toX - ball.fromX) * t, ball.fromZ + (ball.toZ - ball.fromZ) * t, Row.High * 4 * t * (1 - t)
		return nil
	end
	local height = world.height
	if height then
		ball.vx -= (height(ball.x + 1, ball.z) - height(ball.x - 1, ball.z)) / 2 * Row.Slope * dt
		ball.vz -= (height(ball.x, ball.z + 1) - height(ball.x, ball.z - 1)) / 2 * Row.Slope * dt
	end
	local speed = Rolling.speed(ball)
	if speed > 0 then
		local left = math.clamp(speed - Row.Friction * world.drag * dt, 0, Row.Most)
		ball.vx, ball.vz = ball.vx * left / speed, ball.vz * left / speed
	end

	local event: string? = nil
	local steps = math.max(1, math.ceil(Rolling.speed(ball) * dt / 0.5))
	local stuck = not free(world, ball.x, ball.z) -- something fell onto it, so it may roll out
	for _ = 1, steps do
		local x = ball.x + ball.vx * dt / steps
		if stuck or free(world, x, ball.z) then
			ball.x = x
		else
			event = if math.abs(ball.vx) > 8 then "Bounce" else event
			ball.vx = -ball.vx * Row.Bounce
		end
		local z = ball.z + ball.vz * dt / steps
		if stuck or free(world, ball.x, z) then
			ball.z = z
		else
			event = if math.abs(ball.vz) > 8 then "Bounce" else event
			ball.vz = -ball.vz * Row.Bounce
		end
		ball.z += world.through and world.through(ball.x, ball.z) or 0
		if world.inside(ball.x, ball.z) then
			ball.vx, ball.vz = 0, 0
			return "Inside"
		end
	end

	ball.corner = if Rolling.speed(ball) < 1 and Rolling.cornered(world, ball.x, ball.z) then ball.corner + dt else 0
	ball.check += dt
	if ball.check >= 1 then
		if free(world, ball.x, ball.z) and world.way(ball.x, ball.z) then
			ball.lost = 0
		else
			ball.lost += ball.check
		end
		ball.check = 0
		if ball.lost >= Row.Lost then
			home(ball)
			return "Home"
		end
	end
	return event
end

return Rolling
