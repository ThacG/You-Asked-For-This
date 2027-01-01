--!strict
-- How much experience each level takes. On its own, because the shop asks for levels and Levels asks the shop for prizes.
local Ladder = {}

Ladder.Most = 100 -- after that every further step is a golden star, without an end
Ladder.Step, Ladder.Bend = 50, 1.8 -- level n begins at Step * (n - 1) ^ Bend
Ladder.Star = 3600 -- experience for each star

-- The experience at which a level begins. After level 100: the stars.
function Ladder.at(level: number): number
	if level <= 1 then
		return 0
	elseif level > Ladder.Most then
		return Ladder.at(Ladder.Most) + (level - Ladder.Most) * Ladder.Star
	end
	return math.floor(Ladder.Step * (level - 1) ^ Ladder.Bend / 10 + 0.5) * 10
end

-- How many steps somebody has made: 1 to 100 are levels, everything above is a star.
function Ladder.steps(xp: number): number
	xp = if xp == xp then math.clamp(xp, 0, 1e12) else 0
	local top = Ladder.at(Ladder.Most)
	if xp >= top then
		return Ladder.Most + (xp - top) // Ladder.Star
	end
	local level = math.clamp(math.floor((xp / Ladder.Step) ^ (1 / Ladder.Bend)) + 1, 1, Ladder.Most)
	while level < Ladder.Most and xp >= Ladder.at(level + 1) do -- the rounding above is off by one at most
		level += 1
	end
	while xp < Ladder.at(level) do
		level -= 1
	end
	return level
end

function Ladder.level(xp: number): number
	return math.min(Ladder.steps(xp), Ladder.Most)
end

return Ladder
