--!strict
-- Every number a player profile can show, its words and how it is written. The numbers are saved in profile.stats under the same ids, unless
-- a row says where they come from. Pure rules, shared by runs and the lobby.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Index = require(script.Parent.Index)
local RunText = require((ReplicatedStorage.Run :: any).RunText) :: any
local Difficulty = require((ReplicatedStorage.Run :: any).Difficulty) :: any

export type Kind = "Count" | "Time" | "Money" | "Distance" | "Word" | "Item" | "Stars"
export type Row = { id: string, group: string, name: string, kind: Kind, tally: string?, top: boolean? } -- tally: what Tally counts in a run for it. top: the best of all runs, not the sum
export type Thing = { k: string, v: number, m: { string }? } -- as in the storage of a player

local Stats = {}

Stats.Groups = { "Time", "Contracts", "Money", "Finds", "Out there" }
Stats.List = {
	{ id = "time", group = "Time", name = "Time played", kind = "Time" }, -- lobby and runs together
	{ id = "lobbyTime", group = "Time", name = "Time in the office", kind = "Time" },
	{ id = "runTime", group = "Time", name = "Time on runs", kind = "Time", tally = "Time" },
	{ id = "stamps", group = "Time", name = "Days clocked in", kind = "Count" },
	{ id = "parcels", group = "Time", name = "Overtime parcels", kind = "Count" },
	{ id = "streakBest", group = "Time", name = "Longest daily streak", kind = "Count" },

	{ id = "runs", group = "Contracts", name = "Runs", kind = "Count" },
	{ id = "wins", group = "Contracts", name = "Runs that came home", kind = "Count" },
	{ id = "contracts", group = "Contracts", name = "Contracts done", kind = "Count" },
	{ id = "lost", group = "Contracts", name = "Contracts missed", kind = "Count" },
	{ id = "rowBest", group = "Contracts", name = "Most contracts in a row", kind = "Count" },
	{ id = "depth", group = "Contracts", name = "Deepest depth", kind = "Count" },
	{ id = "objectives", group = "Contracts", name = "Objectives done", kind = "Count" },
	{ id = "objective", group = "Contracts", name = "Favourite objective", kind = "Word" },
	{ id = "jobs", group = "Contracts", name = "Side jobs", kind = "Count", tally = "Job" },
	{ id = "stars", group = "Contracts", name = "Average review", kind = "Stars", tally = "Stars" }, -- the sum is saved, see Stats.Reviews
	{ id = "place", group = "Contracts", name = "Favourite place", kind = "Word" },

	{ id = "money", group = "Money", name = "Money now", kind = "Money" },
	{ id = "earned", group = "Money", name = "Money earned", kind = "Money" },
	{ id = "spent", group = "Money", name = "Money spent", kind = "Money" },
	{ id = "bestRun", group = "Money", name = "Best run", kind = "Money" },

	{ id = "home", group = "Finds", name = "Items brought home", kind = "Count" },
	{ id = "best", group = "Finds", name = "Best find", kind = "Item" }, -- picked up first by them, and it came home
	{ id = "mutation", group = "Finds", name = "Rarest mutation", kind = "Word" },
	{ id = "index", group = "Finds", name = "In the index", kind = "Count" },

	{ id = "walked", group = "Out there", name = "Distance walked", kind = "Distance", tally = "Walk" },
	{ id = "downs", group = "Out there", name = "Naps on the job", kind = "Count", tally = "Down" },
	{ id = "rescues", group = "Out there", name = "Colleagues helped up", kind = "Count", tally = "Rescue" },
	{ id = "met", group = "Out there", name = "Different monsters met", kind = "Count" },
	{ id = "monster", group = "Out there", name = "Most dangerous monster met", kind = "Word" },
	{ id = "broken", group = "Out there", name = "Things broken", kind = "Count", tally = "Break" },
	{ id = "photos", group = "Out there", name = "Photos taken", kind = "Count", tally = "Photo" },
	{ id = "tools", group = "Out there", name = "Tools used", kind = "Count", tally = "Tool" },
	{ id = "awards", group = "Out there", name = "Crew awards", kind = "Count" },
} :: { Row }
Stats.Reviews = "reviews" -- how many stars were given is in stats.stars, how many times in here
Stats.Rows = {} :: { [string]: Row }
Stats.Of = {} :: { [string]: string } -- what Tally counts -> where it is saved
for _, row in Stats.List do
	Stats.Rows[row.id] = row
	if row.tally then
		Stats.Of[row.tally] = row.id
	end
end
Stats.Of.Review = Stats.Reviews

local STUD = 0.28 -- metres

local function commas(amount: number): string
	local digits = string.format("%d", math.max(0, math.floor(amount)))
	local out = string.gsub(string.reverse(digits), "(%d%d%d)", "%1,")
	return (string.gsub(string.reverse(out), "^,", ""))
end

-- As it stands on a screen. Items are drawn by whoever shows them, see Mutations.title.
function Stats.text(id: string, value: any): string
	local row = Stats.Rows[id]
	if row.kind == "Word" then
		return if type(value) == "string" and value ~= "" then value else "None yet"
	end
	local number = tonumber(value) or 0
	if row.kind == "Stars" then
		return if number > 0 then string.format("%.1f of 5", number) else "None yet"
	elseif row.kind == "Money" then
		return "$" .. commas(number)
	elseif row.kind == "Time" then
		local minutes = number // 60
		return if minutes >= 60 then `{commas(minutes // 60)} h {minutes % 60} min` else `{minutes} min`
	elseif row.kind == "Distance" then
		local metres = number * STUD
		return if metres >= 1000 then string.format("%.1f km", metres / 1000) else `{math.floor(metres)} m`
	end
	return commas(number)
end

local function top(list: { [string]: any }?, score: (string, any) -> number): string?
	local best, most = nil, 0
	for id, value in list or {} do
		local now = score(id, value)
		if now > most or (now == most and best and id < best) then
			best, most = id, now
		end
	end
	return best
end

-- All numbers of one player for a profile, by id. profile: from the store, filled. earned: all money they ever got.
function Stats.view(profile: any, earned: number): { [string]: any }
	local stats, view = profile.stats, {} :: { [string]: any }
	for _, row in Stats.List do
		if row.kind ~= "Word" and row.kind ~= "Item" then
			view[row.id] = tonumber(stats[row.id]) or 0
		end
	end
	view.time = view.lobbyTime + view.runTime
	view.earned, view.spent, view.money = earned, profile.spent, math.max(0, earned - profile.spent)
	view.stars = view.stars / math.max(1, tonumber(stats[Stats.Reviews]) or 0)
	view.best = profile.best
	view.index = Index.count(profile.index)
	local kinds: { [string]: { [string]: number } } = { O = {}, B = {}, M = {} }
	for id, row in profile.index do
		local entry = Index.Rows[id]
		if entry and kinds[entry.kind] then
			kinds[entry.kind][entry.of] = row[1]
			view.met += if entry.kind == "B" then 1 else 0
		end
	end
	local function called(kind: string, id: string?): string?
		return if id then Index.Rows[kind .. id].name else nil
	end
	view.objective = called("O", top(kinds.O, function(_, count)
		return count
	end))
	view.monster = called("B", top(kinds.B, function(id)
		return Difficulty.List.Monster[id]
	end))
	view.mutation = called("M", top(kinds.M, function(id)
		return Index.Rows["M" .. id].rank
	end))
	local place = top(stats.places, function(id, count)
		return if Difficulty.List.Place[id] then tonumber(count) or 0 else 0
	end)
	view.place = if place then RunText.name(place) else nil
	return view
end

return Stats
