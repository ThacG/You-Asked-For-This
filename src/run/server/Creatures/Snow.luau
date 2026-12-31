--!strict
-- The monster snowman, apart from how it hunts: it grows while it rolls after somebody and melts where it is warm. Pure rules in map space.
local Brain = require(script.Parent.Brain)
local Kinds = require(script.Parent.Kinds)

local Snow = {}

-- Is it warm here? A fire, or one of the lamps that came with it.
function Snow.warm(world: any, x: number, z: number): boolean
	for _, heat in world.heat or {} do
		if (heat.x - x) ^ 2 + (heat.z - z) ^ 2 < heat.wide ^ 2 then
			return true
		end
	end
	return false
end

-- Every step, also while somebody looks at it. True while it is a puddle and can do nothing.
function Snow.step(mind: any, world: any, dt: number): boolean
	local rules = Kinds.Snow
	if mind.mode == "Melted" then
		if world.now < mind.until_ then
			mind.speed = 0
			return true
		end
		mind.grown = 1
		Brain.become(mind, world.now, "Roam")
		mind.until_, mind.planAt = world.now, 0
		return false
	end
	if Snow.warm(world, mind.x, mind.z) then
		mind.grown -= rules.melts * dt
		if mind.grown <= rules.puddle then
			mind.grown, mind.speed, mind.target, mind.locked = rules.puddle, 0, nil, nil
			Brain.stop(mind)
			Brain.become(mind, world.now, "Melted")
			mind.until_ = world.now + rules.gone
			Brain.say(mind, "Melt", 30, world)
			return true
		end
	elseif mind.mode == "Chase" and mind.speed > 2 and not mind.still then
		mind.grown = math.min(rules.most, mind.grown + rules.grows * dt)
	end
	return false
end

-- It bursts on somebody, or has gone to rest: small again.
function Snow.reset(mind: any)
	mind.grown = 1
end

return Snow
