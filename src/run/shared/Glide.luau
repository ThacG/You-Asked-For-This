--!strict
-- How something that the server moves in steps looks smooth on every screen. Pure rules, no Roblox parts.
-- A drop or a throw is known from its first moment: the server says from where, when and how long, and both sides know the whole arc.
-- Everything else, such as loot on a river or in a tornado, is shown a moment late, so that there is always a next step to move towards.
-- StorageService says what moves, the client's Motion draws it.
local Glide = {}

export type Sample = { t: number, at: CFrame }
export type Track = { list: { Sample }, gap: number, last: number }

Glide.Moves = "Glides" -- the tag of whatever the server is moving right now
Glide.Falls = "Tossed" -- and of whatever was dropped or thrown. Its attributes: TossFrom, TossTime and, last, Toss
Glide.Delay = 0.18 -- seconds it is shown late. The server moves things 10 times a second or more often
Glide.Jump = 40 -- studs. Further in one step, and it was put there and did not travel
Glide.Hop = 11 -- studs a second upwards when something is let go of
Glide.Arc = 8 -- no throw goes higher than this, because there are ceilings

local KEEP = 12 -- samples

-- How long it is in the air. A throw takes its time, a drop only falls. Less gravity makes both slower.
function Glide.toss(from: Vector3, to: Vector3, gravity: number, hop: number?): number
	local pull, up = math.max(gravity, 5), hop or Glide.Hop
	local deep = from.Y - to.Y
	local flat = ((to - from) * Vector3.new(1, 0, 1)).Magnitude
	local falls = (up + math.sqrt(math.max(0, up * up + 2 * pull * deep))) / pull
	return math.max(falls, math.min(math.sqrt(2 * flat / pull), math.sqrt(8 * Glide.Arc / pull)), 0.05)
end

-- Where it is, this many seconds after it was let go. It ends exactly on its goal.
function Glide.fall(from: Vector3, to: Vector3, seconds: number, gravity: number, since: number): Vector3
	local t = math.clamp(since, 0, seconds)
	if t >= seconds then
		return to
	end
	local pull = math.max(gravity, 5)
	local up = (to.Y - from.Y) / seconds + pull * seconds / 2
	local share = t / seconds
	return Vector3.new(from.X + (to.X - from.X) * share, from.Y + up * t - pull * t * t / 2, from.Z + (to.Z - from.Z) * share)
end

function Glide.new(at: CFrame, now: number): Track
	return { list = { { t = now, at = at } }, gap = 0.1, last = now }
end

-- The server has moved it again. Steps arrive unevenly, so each one gets the time it was probably made at.
function Glide.push(track: Track, at: CFrame, now: number)
	local list = track.list
	local newest = list[#list]
	local since = now - track.last
	track.last = now
	if (at.Position - newest.at.Position).Magnitude > Glide.Jump then
		table.clear(list)
		table.insert(list, { t = now, at = at })
		return
	elseif since > 0.35 then -- it lay still until now
		if newest.t < now - track.gap then
			table.insert(list, { t = now - track.gap, at = newest.at })
		end
		table.insert(list, { t = math.max(now, list[#list].t + 1e-3), at = at })
	else
		track.gap += (since - track.gap) * 0.15
		local due = newest.t + track.gap
		table.insert(list, { t = math.max(due + (now - due) * 0.25, newest.t + 1e-3), at = at })
	end
	while #list > KEEP do
		table.remove(list, 1)
	end
end

-- How fast it goes at a step, without ever swinging past it: between two steps it stays between them.
local function lean(a: number, b: number): number
	return if a * b <= 0 then 0 else 2 * a * b / (a + b)
end

local function slope(a: Sample, b: Sample): Vector3
	return (b.at.Position - a.at.Position) / math.max(b.t - a.t, 1e-3)
end

local function through(before: Sample?, here: Sample, after: Sample?): Vector3
	if before and after then
		local a, b = slope(before, here), slope(here, after)
		return Vector3.new(lean(a.X, b.X), lean(a.Y, b.Y), lean(a.Z, b.Z))
	end
	return if before then slope(before, here) elseif after then slope(here, after) else Vector3.zero
end

-- Where it is shown at this time, and whether it has arrived at the last step. Then it is exactly there.
function Glide.at(track: Track, now: number): (CFrame, boolean)
	local list, t = track.list, now - Glide.Delay
	local n = #list
	if t >= list[n].t then
		return list[n].at, true
	elseif t <= list[1].t then
		return list[1].at, false
	end
	local i = n - 1
	while i > 1 and list[i].t > t do
		i -= 1
	end
	local a, b = list[i], list[i + 1]
	local long = b.t - a.t
	local s = (t - a.t) / long
	local m, k = through(list[i - 1], a, b) * long, through(a, b, list[i + 2]) * long
	local s2, s3 = s * s, s * s * s
	local p = a.at.Position * (2 * s3 - 3 * s2 + 1) + m * (s3 - 2 * s2 + s) + b.at.Position * (3 * s2 - 2 * s3) + k * (s3 - s2)
	return a.at:Lerp(b.at, s).Rotation + p, false
end

return Glide
