--!strict
-- Which thing does somebody point at? The one closest to the middle of where they look, and not too far away. Pure rules in map space.
local Kinds = require(script.Parent.Creatures.Kinds)

local Pointing = {}

function Pointing.pick(from: { x: number, z: number }, lookX: number, lookZ: number, things: { any }?): any?
	local long = math.sqrt(lookX * lookX + lookZ * lookZ)
	local best, most = nil, -math.huge
	for _, thing in if long > 0.1 then things or {} else {} do
		local dx, dz = thing.x - from.x, thing.z - from.z
		local far = math.max(math.sqrt(dx * dx + dz * dz), 0.1)
		local straight = (dx * lookX + dz * lookZ) / far / long
		if not thing.heavy and far <= Kinds.Point.far and straight >= Kinds.Point.view then
			local score = straight - far / Kinds.Point.far * 0.06
			if score > most then
				best, most = thing.id, score
			end
		end
	end
	return best
end

return Pointing
