--!strict
-- The toy train, in map space. It drives straight at whoever pulled its whistle last, at walking speed. It does not know corners: it
-- bumps into whatever is in the way and waits until somebody whistles again. Pure rules without parts, ContractService moves the thing.
local RunConfig = require(game:GetService("ReplicatedStorage").Run.RunConfig)

local Train = {}

Train.Row = { speed = RunConfig.Speed.Walk, short = 4, reach = 12, again = 0.8, loud = 110, bump = 60 }

export type Engine = { x: number, z: number, dx: number, dz: number, follow: number? } -- dx, dz: where it looks
-- open: may it be here? The doorway of the capsule counts. inside: is this in the capsule?
export type World = { open: (number, number) -> boolean, inside: (number, number) -> boolean, through: ((number, number) -> number?)? }
-- through: in the opening at the end of some stairs, how much further along Z it is from there on, see Grid.through

function Train.new(x: number, z: number): Engine
	return { x = x, z = z, dx = 0, dz = 1, follow = nil }
end

function Train.whistle(train: Engine, id: number)
	train.follow = id
end

-- One step towards where whoever it follows stands. "Bump": it ran into something and stops. "Inside": it is home.
function Train.step(train: Engine, world: World, tx: number, tz: number, dt: number): string?
	if not train.follow then
		return nil
	end
	-- Somebody calls from inside: the only way in is through the doors.
	local round = tz < 0 and train.z > 2 and math.abs(train.x) > 1.5
	if round then
		tx, tz = 0, 5
	end
	local dx, dz = tx - train.x, tz - train.z
	local far = math.sqrt(dx * dx + dz * dz)
	local goal = if tz < 0 or round then 0.2 else Train.Row.short -- all the way in, but never onto somebody's feet
	if far <= goal then
		return nil
	end
	dx, dz = dx / far, dz / far
	train.dx, train.dz = dx, dz
	local left = math.min(Train.Row.speed * dt, far - goal)
	while left > 0 do
		local step = math.min(left, 0.5)
		left -= step
		local x, z = train.x + dx * step, train.z + dz * step
		if world.inside(x, z) then
			train.x, train.z, train.follow = x, z, nil
			return "Inside"
		elseif not world.open(x, z) then
			train.follow = nil
			return "Bump"
		end
		train.x, train.z = x, z
		local over = world.through and world.through(x, z) or 0
		if over ~= 0 then
			train.z += over -- down the stairs or up, and from there it looks again
			return nil
		end
	end
	return nil
end

return Train
