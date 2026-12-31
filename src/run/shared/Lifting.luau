--!strict
-- The balloon: whoever holds it jumps higher and falls slowly, and it pops when something happens to them. Pure rules without parts, so
-- the server, the client and the tests read the same numbers.
local Lifting = {}

Lifting.Jump = 13 -- studs, against 7.2 without it
Lifting.Fall = 12 -- the fastest its holder comes down, in studs per second
Lifting.Run = 18 -- letting go of it faster than this is dropping it from a run, and that pops it
Lifting.Away = 60 -- the next one floats up at least this far from the pop, if the map allows it
Lifting.Loud = 130 -- a pop is heard by everything

-- headroom: how much room there is above a head here. It never lifts into a ceiling, and never takes away a jump somebody already has.
function Lifting.jump(base: number, headroom: number?): number
	return math.max(base, math.min(Lifting.Jump, headroom or Lifting.Jump))
end

-- The upward speed somebody may have while they hold it.
function Lifting.fall(speed: number): number
	return math.max(speed, -Lifting.Fall)
end

-- Where the next one comes up: any spot far enough from the pop, otherwise the farthest one there is. Nil when no spot will do.
function Lifting.spot(spots: { any }, x: number, z: number, fine: (number, number) -> boolean, random: any): { x: number, z: number }?
	local far: { { x: number, z: number } } = {}
	local best: { x: number, z: number }?, most = nil, -1
	for _, spot in spots do
		local at = { x = spot.X or spot.x, z = spot.Z or spot.z }
		if fine(at.x, at.z) then
			local gap = math.sqrt((at.x - x) ^ 2 + (at.z - z) ^ 2)
			if gap >= Lifting.Away then
				table.insert(far, at)
			end
			if gap > most then
				best, most = at, gap
			end
		end
	end
	return if #far > 0 then far[random:NextInteger(1, #far)] else best
end

return Lifting
