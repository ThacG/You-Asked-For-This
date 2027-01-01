--!strict
-- What the crew knows about where the target is. Nobody is told its place before one of them has seen it. Whoever looks for long enough
-- hears roughly which way, from a wide circle the target is somewhere in. Nothing that leaves this module before that is made from the
-- target itself, only from the circle. Pure rules in the world's studs.
local Compass = require(game:GetService("ReplicatedStorage").Run.Compass)

export type Place = { x: number, y: number, z: number }
export type Mate = { x: number, y: number, z: number, sees: boolean } -- sees: nothing stands between them and the target
export type Hunt = { random: any, since: number, known: Place?, fresh: boolean, circle: Place?, skews: { [number]: number } }
export type Zone = { way: number, half: number, level: number } -- a bearing, and degrees to either side. 180 means all around

local Seeking = {}

Seeking.Wait = 60 -- seconds without finding it before the strip gives a hint
Seeking.Near = 40 -- studs in which somebody notices it anyway
Seeking.Far = 140 -- as far as somebody sees it in a clear line
Seeking.Dark = 60 -- the same when the lights are out
Seeking.Round = 70 -- half the circle
Seeking.Least = 35 -- a zone is never narrower than this to either side
Seeking.Skew = 25 -- the middle of a zone is off by up to this much, for everybody differently
Seeking.Step = 5 -- and it only moves in steps
Seeking.There = 14 -- so close to where it was last seen, one knows that it has gone

function Seeking.new(random: any, now: number): Hunt
	return { random = random, since = now, known = nil, fresh = false, circle = nil, skews = {} }
end

local function flat(a: { x: number, z: number }, b: { x: number, z: number }): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

-- Somebody has seen it, or something told them.
function Seeking.reveal(hunt: Hunt, target: Place)
	hunt.known, hunt.fresh, hunt.circle = { x = target.x, y = target.y, z = target.z }, true, nil
end

-- target: nil while there is nothing to look for. hidden: nobody can tell which one it is.
function Seeking.step(hunt: Hunt, now: number, target: Place?, crew: { Mate }, far: number, hidden: boolean?)
	if not target then
		hunt.known, hunt.fresh, hunt.circle, hunt.since = nil, false, nil, now
		return
	end
	for _, mate in if hidden then {} else crew do
		local level, gap = Compass.level(target.y - mate.y), flat(mate, target)
		if (gap <= Seeking.Near and level == 0) or (mate.sees and gap <= far) then
			Seeking.reveal(hunt, target)
			hunt.since = now
			return
		end
	end
	hunt.fresh = false
	local known = hunt.known
	if known then
		for _, mate in crew do
			if Compass.level(known.y - mate.y) == 0 and flat(mate, known) <= Seeking.There then -- it is not here any more
				hunt.known, hunt.since = nil, now
				break
			end
		end
	elseif now - hunt.since >= Seeking.Wait then
		local circle = hunt.circle
		if not circle or flat(circle, target) > Seeking.Round or Compass.level(target.y - circle.y) ~= 0 then -- it ran out of it
			local way, off = hunt.random:NextNumber(0, math.pi * 2), math.sqrt(hunt.random:NextNumber()) * Seeking.Round * 0.95
			hunt.circle = { x = target.x + math.cos(way) * off, y = target.y, z = target.z + math.sin(way) * off }
		end
	end
end

-- What one player may know: nothing, or which way the circle lies. id: who asks.
function Seeking.zone(hunt: Hunt, id: number, from: Place): Zone?
	local circle = hunt.circle
	if not circle or hunt.known then
		return nil
	end
	local skew = hunt.skews[id]
	if not skew then
		skew = hunt.random:NextNumber(-Seeking.Skew, Seeking.Skew)
		hunt.skews[id] = skew
	end
	local gap, level = flat(from, circle), Compass.level(circle.y - from.y)
	if gap <= Seeking.Round * 1.1 then
		return { way = 0, half = 180, level = level }
	end
	local step = Seeking.Step
	local half = math.max(Seeking.Least, math.deg(math.asin(Seeking.Round / gap)) + math.abs(skew :: number) + step / 2)
	return { way = math.round((Compass.bearing(circle.x - from.x, circle.z - from.z) + skew :: number) / step) * step % 360, half = math.ceil(half / step) * step, level = level }
end

return Seeking
