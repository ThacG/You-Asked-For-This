--!strict
-- What head office springs on the crew during a contract, and when. Works on any map with any monster: a surprise only asks the map
-- what it has, see Fit. Fair play: every surprise is announced, there is only one at a time, none comes in the first moments or near
-- the end, and none can close the way home for good. Pure rules, the caller supplies the clock. SurpriseService does the rest.
local Surprises = {}

export type Kind = { warn: number, lasts: number, depth: number, needs: string?, clash: { string }? } -- depth: the first one where it may come
export type Planned = { id: string, at: number }
export type State = { plan: { Planned }, now: Planned?, step: string?, ends: number, last: number, free: number, peace: number }

Surprises.Gap = 45 -- seconds of peace after one is over
Surprises.First = 35
Surprises.End = 60 -- none starts this close to the end
Surprises.Shortest = 70 -- contracts shorter than this have enough going on
Surprises.Count = { 1, 2, 2, 3, 3, 3, 4, 4, 5 } -- for every depth
Surprises.Hurry = 4 -- seconds less peace for every depth after the third, down to a third of it
Surprises.Order = { "PowerCut", "Quake", "Jam", "Parcel", "Bonus" }
Surprises.Kinds = {
	PowerCut = { warn = 3, lasts = 45, depth = 1, needs = "Lamps", clash = { "Blackout", "Fog" } }, -- comes back by itself if nobody repairs it
	Quake = { warn = 3, lasts = 10, depth = 1, clash = { "Meteors", "Lava" } }, -- the floor is busy enough
	Jam = { warn = 4, lasts = 25, depth = 2 },
	Parcel = { warn = 4, lasts = 50, depth = 1 },
	Bonus = { warn = 0, lasts = math.huge, depth = 1 }, -- an offer, until the doors shut. It does not keep others away.
} :: { [string]: Kind }

-- Seconds of peace after one is over, at this depth.
function Surprises.peace(depth: number): number
	return math.max(Surprises.Gap / 3, Surprises.Gap - Surprises.Hurry * math.max(0, depth - 3))
end

function Surprises.fits(id: string, depth: number, has: { [string]: boolean }, twists: { string }): boolean
	local kind = Surprises.Kinds[id]
	if depth < kind.depth or (kind.needs and not has[kind.needs]) then
		return false
	end
	for _, twist in kind.clash or {} do
		if table.find(twists, twist) then
			return false
		end
	end
	return true
end

-- Never the same one twice in a contract. Times count from the moment the doors open.
function Surprises.plan(seed: number, depth: number, seconds: number, has: { [string]: boolean }, twists: { string }): { Planned }
	local random, list, pool = Random.new(seed * 17 + depth), {}, {}
	if seconds < Surprises.Shortest then
		return list
	end
	for _, id in Surprises.Order do
		if Surprises.fits(id, depth, has, twists) then
			table.insert(pool, id)
		end
	end
	local at, last = math.min(Surprises.First, seconds * 0.3), seconds - math.min(Surprises.End, seconds * 0.4)
	local count = math.min(Surprises.Count[math.min(depth, #Surprises.Count)], #pool)
	for _ = 1, count do
		local spare = (last - at) / count
		if spare < 0 then
			break
		end
		local id = table.remove(pool, random:NextInteger(1, #pool)) :: string
		at += random:NextNumber(0, math.min(spare, 40))
		table.insert(list, { id = id, at = at })
		local kind = Surprises.Kinds[id]
		at += kind.warn + (if kind.lasts == math.huge then 0 else kind.lasts) + Surprises.peace(depth)
	end
	return list
end

function Surprises.new(plan: { Planned }, now: number, seconds: number, depth: number?): State
	local list = {}
	for _, item in plan do
		table.insert(list, { id = item.id, at = now + item.at })
	end
	return { plan = list, now = nil, step = nil, ends = 0, last = now + seconds - math.min(Surprises.End, seconds * 0.4), free = 0, peace = Surprises.peace(depth or 1) }
end

-- Call often. Returns "warn", "start" or "stop" and which one, when something just happened.
-- ready: is this a fair moment? If not, it waits. If the moment never comes, it stays away.
function Surprises.step(state: State, now: number, ready: (string) -> boolean): (string?, string?)
	local current = state.now
	if current then
		if now < state.ends then
			return nil, nil
		elseif state.step == "warn" then
			state.step, state.ends = "on", now + Surprises.Kinds[current.id].lasts
			if state.ends == math.huge then -- an offer stands on its own
				Surprises.stop(state, now)
			end
			return "start", current.id
		end
		Surprises.stop(state, now)
		return "stop", current.id
	end
	local coming = state.plan[1]
	if not coming or now < coming.at or now < state.free then
		return nil, nil
	elseif now > state.last then
		table.remove(state.plan, 1)
		return nil, nil
	elseif not ready(coming.id) then
		coming.at = now + 2
		return nil, nil
	end
	table.remove(state.plan, 1)
	state.now, state.step, state.ends = coming, "warn", now + Surprises.Kinds[coming.id].warn
	return "warn", coming.id
end

-- Over, by itself or because the crew dealt with it.
function Surprises.stop(state: State, now: number)
	state.now, state.step, state.free = nil, nil, now + state.peace
end

return Surprises
