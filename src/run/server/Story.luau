--!strict
-- The rules of a run in the mode Story, without players or parts: which chapter, which checkpoint, and what everybody gets for their time.
-- It is a part of the run like the state of a monster shift, and is saved with it, so whoever comes back finds the crew where it was.
-- Time only counts once its stretch is done: up to a checkpoint, or to the end. Waiting around is worth nothing.
local Story = {}

Story.Again = 1 / 3 -- what a chapter pays that somebody has finished before
Story.Most = 1.5 -- a stretch pays at most this many times its share of the chapter

-- n: the chapter. from: the checkpoint this run began at. k: the last one. data: what the chapter wants to remember, only plain values.
-- By user ID as text: open (seconds since the last checkpoint), time (seconds that count), again (has finished it before), here (took part),
-- there (was there at the end).
export type State = {
	n: number, from: number, k: number, data: { [string]: any }, open: { [string]: number }, time: { [string]: number },
	again: { [string]: boolean }, here: { [string]: boolean }, there: { [string]: boolean }, won: boolean?, saw: boolean?, last: number?,
}

local function number(value: any): number
	return if type(value) == "number" and value == value then math.max(0, value) else 0
end

-- old: a saved one, or only n and k from the lobby. checks: how many checkpoints the chapter has.
function Story.new(old: any, checks: number): State
	local k = math.min(math.floor(number(old.k)), checks)
	local function list(name: string): any
		return if type(old[name]) == "table" then table.clone(old[name]) else {}
	end
	return {
		n = old.n, from = math.min(math.floor(number(old.from or old.k)), k), k = k, data = list("data"), open = {}, time = list("time"), again = list("again"), here = list("here"), there = list("there"),
		won = old.won, saw = old.saw, last = nil,
	}
end

-- What is open since the last checkpoint is left out, because whoever loads this begins there again.
function Story.save(state: State): any
	return {
		n = state.n, from = state.from, k = state.k, data = table.clone(state.data), time = table.clone(state.time), again = table.clone(state.again), here = table.clone(state.here), there = table.clone(state.there),
		won = state.won, saw = state.saw,
	}
end

function Story.join(state: State, id: any, again: boolean?)
	local key = tostring(id)
	state.here[key] = true
	if again ~= nil then
		state.again[key] = again or nil
	end
end

-- Call often, while the doors are open.
function Story.watch(state: State, here: { any }, now: number)
	local dt = math.clamp(now - (state.last or now), 0, 1)
	state.last = now
	for _, id in here do
		local key = tostring(id)
		state.here[key] = true
		state.open[key] = (state.open[key] or 0) + dt
	end
end

-- A stretch is done, and its time counts.
local function bank(state: State, minutes: number, checks: number, parts: number)
	local share = minutes * 60 / (checks + 1) * parts
	for key, seconds in state.open do
		state.time[key] = (state.time[key] or 0) + math.min(seconds, share * Story.Most)
	end
	table.clear(state.open)
end

-- True when it is a new one. They only ever go up.
function Story.reach(state: State, k: number, minutes: number, checks: number): boolean
	if k <= state.k or k > checks then
		return false
	end
	bank(state, minutes, checks, k - state.k)
	state.k = k
	return true
end

-- here: who finishes it now, also those who joined late.
function Story.win(state: State, minutes: number, checks: number, here: { any })
	if not state.won then
		for _, id in here do
			state.there[tostring(id)] = true
		end
		bank(state, minutes, checks, checks + 1 - state.k)
		state.won = true
	end
end

-- How much of an ordinary contract this was for somebody: 1 is five minutes. Never more than the stretches they did are made for.
function Story.worth(state: State, id: any, minutes: number, checks: number): number
	local key = tostring(id)
	local parts = (if state.won then checks + 1 else state.k) - state.from
	local seconds = math.min(state.time[key] or 0, minutes * 60 * parts / (checks + 1))
	return seconds / 300 * (if state.again[key] then Story.Again else 1)
end

-- What a profile gets to know about it. Whoever left before the end has its last checkpoint, and not the chapter.
function Story.report(state: State, id: any): any
	return { n = state.n, k = state.k, won = state.won == true and state.there[tostring(id)] == true }
end

return Story
