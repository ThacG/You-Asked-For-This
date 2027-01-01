--!strict
-- The thumbs up an office gets: one a day from each visitor, never from its owner. It stands in the profile of the owner as
-- likes = { n = all of them, day = the day of the last one, from = who it came from on that day }. Nothing can be bought with it.
local Likes = {}

export type State = { n: number, day: number, from: { [string]: boolean } }

function Likes.clean(raw: any): State
	local from = {}
	if type(raw) == "table" and type(raw.from) == "table" then
		for id, yes in raw.from do
			if yes == true then
				from[tostring(id)] = true
			end
		end
	end
	local function number(value: any): number
		return if type(value) == "number" and value == value then math.clamp(math.floor(value), 0, 1e12) else 0
	end
	return { n = if type(raw) == "table" then number(raw.n) else 0, day = if type(raw) == "table" then number(raw.day) else 0, from = from }
end

-- A new state, or why not. A server whose day is behind never opens a day again.
function Likes.give(raw: any, owner: number, visitor: number, day: number): (State?, string?)
	if owner == visitor then
		return nil, "LikeSelf"
	end
	local state = Likes.clean(raw)
	if day > state.day then
		state.day, state.from = day, {}
	end
	local key = tostring(visitor)
	if state.from[key] then
		return nil, "Liked"
	end
	state.from[key] = true
	state.n += 1
	return state, nil
end

return Likes
