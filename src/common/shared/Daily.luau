--!strict
-- The contract of the day: the same for everybody, worked out from the date in UTC and nothing else, so no server has to tell another one.
-- Anybody may try it as often as they like. The best result of the day counts for the board, and the first try that was played to its end
-- gives the reward of the day and keeps the streak alive. Pure rules, shared by runs and the lobby.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local run = ReplicatedStorage.Run :: any
local Difficulty = require(run.Difficulty) :: any
local Fit = require(run.Fit) :: any
local Unfinished = require(run.Unfinished) :: { [string]: { string } }

export type Sheet = { day: number, seed: number, place: string, monster: string, task: string, target: string, twist: string }
export type Reward = { money: number, xp: number, supplies: { [string]: number }? }
export type State = { day: number, streak: number, best: number, bestDay: number, tries: number } -- day: the last one with a reward. best: the best result of bestDay. tries: how many of that day, only to show

local Daily = {}

Daily.Depth = 1
Daily.Grace = 3 * 3600 -- a run that was started before midnight still counts for its own day for so long
Daily.Rewards = { -- by the length of the streak, and from day 7 on always the last one
	{ money = 60, xp = 50 },
	{ money = 80, xp = 60 },
	{ money = 100, xp = 70, supplies = { Biscuit = 1 } },
	{ money = 130, xp = 80 },
	{ money = 160, xp = 100, supplies = { EnergyBar = 1 } },
	{ money = 200, xp = 120 },
	{ money = 300, xp = 200, supplies = { Doughnuts = 1, WakeCall = 1 } },
} :: { Reward }
Daily.Won, Daily.Second, Daily.MostTime, Daily.MostLoot = 1000, 5, 1500, 1500 -- for doing it, for each second left, and the most that time and loot bring

function Daily.day(time: number): number
	return time // 86400
end

-- Seconds until the next contract.
function Daily.left(time: number): number
	return 86400 - time % 86400
end

local function ready(blank: string): { string }
	local list = {}
	for id in Difficulty.List[blank] do
		if not table.find(Unfinished[if blank == "Task" then "Objective" else blank] or {}, id) then
			table.insert(list, id)
		end
	end
	table.sort(list)
	return list
end

-- One of a list for each day. Everything comes once before anything comes again, and never twice in a row.
local function turn(list: { string }, day: number, salt: number): string
	local function round(number: number): { string }
		local order = table.clone(list)
		Random.new(number * 7919 + salt):Shuffle(order)
		return order
	end
	local number, at = day // #list, day % #list + 1
	local order = round(number)
	if at <= 2 and #list > 2 and round(number - 1)[#list] == order[1] then
		order[1], order[2] = order[2], order[1]
	end
	return order[at]
end

local function first(day: number, blank: string, salt: number, fine: (string) -> boolean): string
	local list = ready(blank)
	Random.new(day * 7919 + salt):Shuffle(list)
	for _, id in list do
		if fine(id) then
			return id
		end
	end
	return list[1]
end

function Daily.sheet(day: number): Sheet
	local place = turn(ready("Place"), day, 11)
	return {
		day = day, seed = day * 131 + 17, place = place, task = turn(ready("Task"), day, 23),
		monster = first(day, "Monster", 37, function(id)
			return Fit.monster(place, id).form ~= "Swap"
		end),
		target = first(day, "Target", 41, function(id)
			return Fit.target(place, id).form ~= "Swap"
		end),
		twist = first(day, "Twist", 53, function(id)
			return Fit.problem(place, id, {})
		end),
	}
end

-- Whether a run for this day may still count now.
function Daily.open(day: any, time: number): boolean
	return type(day) == "number" and (Daily.day(time) == day or (Daily.day(time) == day + 1 and time % 86400 < Daily.Grace))
end

-- won: the contract was done and this player came home. left: seconds on the clock. loot: what they brought home.
function Daily.score(won: boolean, left: number, loot: number): number
	if not won then
		return 0
	end
	return Daily.Won + math.floor(math.clamp(left * Daily.Second, 0, Daily.MostTime)) + math.floor(math.clamp(loot, 0, Daily.MostLoot))
end

function Daily.clean(raw: any): State
	local old = if type(raw) == "table" then raw else {}
	local function of(key: string): number
		return math.max(0, math.floor(tonumber(old[key]) or 0))
	end
	return { day = of("day"), streak = of("streak"), best = of("best"), bestDay = of("bestDay"), tries = of("tries") }
end

-- The streak that a try today makes. Every missed day costs one, instead of all of them.
function Daily.streak(state: State, day: number): number
	if state.day == 0 or state.streak == 0 then
		return 1
	elseif state.day >= day then
		return state.streak
	end
	return math.max(1, state.streak + 1 - 2 * (day - state.day - 1))
end

-- The streak as it stands on this day. It is what a try today would make, less that try.
function Daily.standing(state: State, day: number): number
	return if state.day >= day - 1 then state.streak else math.max(0, Daily.streak(state, day) - 1)
end

-- The streak as it stands on this day. It is what a try today would make, less that try.
function Daily.standing(state: State, day: number): number
	return if state.day >= day - 1 then state.streak else math.max(0, Daily.streak(state, day) - 1)
end

function Daily.reward(streak: number): Reward
	return Daily.Rewards[math.clamp(streak, 1, #Daily.Rewards)]
end

-- A try that was played to its end. Changes the state and returns the reward, which there is once for each day. A late message about an
-- earlier day neither pays again nor touches the best result of today.
function Daily.finish(state: State, day: number, score: number): Reward?
	if day > state.bestDay then
		state.bestDay, state.best, state.tries = day, 0, 0
	end
	if day == state.bestDay then
		state.best, state.tries = math.max(state.best, score), state.tries + 1
	end
	if day <= state.day then
		return nil
	end
	state.streak = Daily.streak(state, day)
	state.day = day
	return Daily.reward(state.streak)
end

return Daily
