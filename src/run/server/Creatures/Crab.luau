--!strict
-- The giant crab, with a chest of drawers for a house. It only ever walks sideways. To run at somebody it first has to turn until they
-- are beside it, and that takes three seconds. Whoever stands right in front of its nose is safe. A snip costs a pocket.
-- Hunter runs this, numbers in Kinds.Crab. Pure rules in map space.
local Brain = require(script.Parent.Brain)
local Grid = require(script.Parent.Grid)
local Kinds = require(script.Parent.Kinds)
local Manners = require(script.Parent.Manners)

local Crab = {}
local QUARTER, FULL = math.pi / 2, math.pi * 2

local function gap(from: number, to: number): number
	return (to - from + math.pi) % FULL - math.pi
end

-- Which way it has to look so that this lies beside it, the shorter turn of the two.
function Crab.aside(mind: any, to: Grid.Point): number
	local way = math.atan2(to.x - mind.x, to.z - mind.z)
	local left, right = gap(mind.yaw, way + QUARTER), gap(mind.yaw, way - QUARTER)
	return if math.abs(left) < math.abs(right) then left else right
end

-- Is it beside the crab, where the claws are?
function Crab.beside(mind: any, at: Grid.Point): boolean
	local dx, dz = at.x - mind.x, at.z - mind.z
	local far = math.max(math.sqrt(dx * dx + dz * dz), 0.1)
	return math.abs((dx * math.sin(mind.yaw) + dz * math.cos(mind.yaw)) / far) < Kinds.Crab.nose
end

-- The end of a run in their direction, which is also what is drawn on the floor.
local function along(mind: any, at: Grid.Point): Grid.Point
	local far = math.max(Brain.away(mind, at), 0.1)
	return { x = mind.x + (at.x - mind.x) / far * Kinds.Crab.far, z = mind.z + (at.z - mind.z) / far * Kinds.Crab.far }
end

function Crab.think(mind: any, world: any)
	local now, rules, row = world.now, Kinds.Crab, mind.kind
	Brain.sense(mind, world, { sight = row.sight, crouched = row.crouched, view = -1, close = row.close })
	if Manners.resting(mind, now) then
		mind.line, mind.to = nil, nil
		return
	elseif mind.mode == "Windup" or mind.mode == "Charge" then
		return -- see move
	end
	local prey, near = Manners.closest(mind, world, rules.door)
	if prey and near <= row.attack.reach and now >= (mind.quiet or 0) and Grid.sees(world.floor, mind, prey) then
		mind.target = prey.id
		Brain.stop(mind)
		Brain.become(mind, now, "Windup")
		Brain.say(mind, "Attack", 50, world)
		mind.to = along(mind, prey)
		return
	end
	mind.target = nil
	Brain.become(mind, now, "Roam")
	if prey and now >= (mind.quiet or 0) then
		if now >= mind.planAt or Brain.arrived(mind) then
			mind.planAt = now + 1
			Manners.go(mind, world, prey, row.run * 0.6)
		end
	else
		Manners.stroll(mind, world, row.roam, rules.door)
	end
end

local function finish(mind: any, now: number, wait: number)
	mind.line, mind.to, mind.target, mind.quiet, mind.until_ = nil, nil, nil, now + wait, now + wait
	mind.speed = 0
	Brain.become(mind, now, "Rest")
end

function Crab.move(mind: any, world: any, dt: number)
	local now, rules, row = world.now, Kinds.Crab, mind.kind
	if mind.mode == "Windup" then
		local prey = Manners.person(world, mind.target)
		local age = now - mind.since
		if prey and age < rules.turns - rules.locks then -- it follows them with its eyes until it has made up its mind
			mind.to = along(mind, prey)
		end
		if not mind.to then
			finish(mind, now, 1)
			return
		end
		local turn = Crab.aside(mind, mind.to)
		mind.yaw += math.clamp(turn, -rules.turn * dt, rules.turn * dt)
		if age >= rules.turns then
			local way = math.atan2(mind.to.x - mind.x, mind.to.z - mind.z)
			local side = if gap(mind.yaw, way) > 0 then 1 else -1
			mind.line = { x = math.sin(mind.yaw + side * QUARTER), z = math.cos(mind.yaw + side * QUARTER) }
			mind.ran, mind.snipped = 0, {}
			Brain.become(mind, now, "Charge")
		end
		return
	elseif mind.mode == "Charge" and mind.line then
		mind.speed = math.min(row.run, mind.speed + 120 * dt)
		local step = mind.speed * dt
		local x, z = mind.x + mind.line.x * step, mind.z + mind.line.z * step
		if not Grid.open(world.floor, x, z) or not Manners.out({ x = x, z = z }, rules.door - 8) or mind.ran >= rules.far then
			finish(mind, now, row.attack.rest)
			return
		end
		mind.x, mind.z = x, z
		mind.ran += step
		for _, one in world.people do
			if not mind.snipped[one.id] and (one.high or 0) < 3 and Brain.away(mind, one) <= row.attack.jaw and Crab.beside(mind, one) then
				mind.snipped[one.id] = true
				table.insert(mind.events, { "Hit", one.id, row.attack.why } :: any)
				table.insert(mind.events, { "Snip", one.id } :: any)
				finish(mind, now, row.attack.rest + 1)
				return
			end
		end
		return
	end
	local yaw = mind.yaw
	Brain.move(mind, dt)
	local goal = mind.way[mind.step]
	mind.yaw = yaw
	if goal then -- strolling works sideways too
		local turn = Crab.aside(mind, goal)
		mind.yaw += math.clamp(turn, -rules.turn * dt, rules.turn * dt)
	end
end

return Crab
