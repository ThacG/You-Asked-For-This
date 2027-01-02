--!strict
-- How tired somebody sounds and looks, from what is left of their breath.
local Breath = {}

Breath.Low = 0.4 -- from here on it is heard

-- Seconds until the next breath and how loud it is, or nothing while there is enough left.
function Breath.of(energy: number, spent: boolean): (number?, number)
	if spent then
		return 0.78, 0.42
	elseif energy >= Breath.Low then
		return nil, 0
	end
	local left = math.clamp(energy / Breath.Low, 0, 1)
	return 0.85 + 0.65 * left, 0.34 - 0.24 * left
end

-- 0 is rested, 1 is out of breath.
function Breath.tired(energy: number, spent: boolean): number
	return if spent then 1 else math.clamp(1 - energy / Breath.Low, 0, 1) * 0.8
end

return Breath
