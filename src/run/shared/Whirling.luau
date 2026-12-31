--!strict
-- How the tornado pulls, and the way through the air of whatever it took: up, round and round it, and out in an arc. The server moves loot
-- and creatures along it, every screen draws the players, so both have the same numbers. Pure rules, world space, seconds and studs.
local Whirling = {}

export type Shape = { high: number, base: number, top: number, pull: number, core: number, small: boolean } -- pull and core: how far it reaches, and from where nobody gets away

Whirling.Home = 45 -- this close to the capsule nobody feels it
Whirling.Lift = 0.5 -- from where it was taken into the circle
Whirling.Circles = 2.5 -- the lift is part of it
Whirling.Arc = 1.4
Whirling.Lasts = Whirling.Circles + Whirling.Arc
Whirling.Warn = 4 -- the siren, and then it is there
Whirling.Turns = 2.6
Whirling.Strong = 22 -- the pull right at the core. A sprint is 21, a walk 16, full arms 12
Whirling.Covered = 0.15 -- what is left of it behind something solid

-- How fast it draws somebody in from this far away.
function Whirling.pull(away: number, reach: number, covered: boolean?): number
	if away >= reach then
		return 0
	end
	return Whirling.Strong * (1 - math.max(away, 0) / reach) ^ 1.3 * (if covered then Whirling.Covered else 1)
end

-- How wide the funnel is at this share of its height.
function Whirling.wide(shape: Shape, share: number): number
	return shape.base + (shape.top - shape.base) * share ^ 1.35
end

-- Round the funnel, seen from its foot. seed: so that two things never fly in the same place. calm: one slow turn, for whoever has turned
-- movement down.
local function round(shape: Shape, since: number, seed: number, calm: boolean?): Vector3
	local share = math.clamp(since / Whirling.Circles, 0, 1)
	local high = 3 + (math.min(shape.high * 0.42, if shape.small then 15 else 30) - 3 + seed % 3) * share
	local turn = seed * 2.4 + (if calm then 0.8 else Whirling.Turns) * 2 * math.pi * share
	local far = Whirling.wide(shape, high / shape.high) / 2 + 1.5
	return Vector3.new(math.sin(turn) * far, high, math.cos(turn) * far)
end

-- Where it is so many seconds after it was taken. eye: the foot of the funnel right now. release: where the arc began, once it has.
function Whirling.at(shape: Shape, from: Vector3, eye: Vector3, to: Vector3, since: number, seed: number, release: Vector3?, calm: boolean?): Vector3
	if since < Whirling.Circles then
		local at = eye + round(shape, since, seed, calm)
		local share = math.clamp(since / Whirling.Lift, 0, 1)
		return if share < 1 then from:Lerp(at, share * share * (3 - 2 * share)) else at
	end
	local start = release or eye + round(shape, Whirling.Circles, seed, calm)
	local share = math.clamp((since - Whirling.Circles) / Whirling.Arc, 0, 1)
	local over = 5 + (to - start).Magnitude * 0.12
	return start:Lerp(to, share) + Vector3.yAxis * over * 4 * share * (1 - share)
end

return Whirling
