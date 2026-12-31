--!strict
-- The time clock of the office. PUNCH: one stamp for each UTC day somebody comes to the lobby, on a card of seven. OVERTIME: eight parcels
-- for the time they played on this UTC day, in the lobby and on runs together. A missed day takes nothing away, the card just waits.
-- Nothing is random and nothing can be bought. All balance is here, docs/plans/PROGRESSION.md explains it. Pure rules, no player, no clock.
local TimeCard = {}

export type Reward = { money: number, xp: number, supplies: { [string]: number }?, item: string? }
-- Saved in the profile. at: stamps on this card. full: cards that were filled. day: of the last stamp. on: the day that the rest is about.
-- time: seconds played on that day, by visit or run, so that the same message can come twice. open: parcels that were opened.
-- ticket: the last press of a button, so that a lost answer does not give anything twice.
export type State = { at: number, full: number, day: number, on: number, time: { [string]: number }, open: { number }, ticket: string? }

TimeCard.Size = 7
TimeCard.Idle = 300 -- seconds without a step or a press after which time stands still
TimeCard.Bonus, TimeCard.MostBonus = 0.1, 0.5 -- more money on the card for each full one before it, and the most
TimeCard.Card = { -- one picture for each day: money or a supply. Only the last one has two.
	{ money = 50, xp = 20 },
	{ money = 0, xp = 25, supplies = { Batteries = 2 } },
	{ money = 80, xp = 30 },
	{ money = 0, xp = 35, supplies = { EnergyBar = 3 } },
	{ money = 130, xp = 40 },
	{ money = 0, xp = 50, supplies = { Biscuit = 3 } },
	{ money = 200, xp = 80 }, -- and one of Gifts
} :: { Reward }
TimeCard.Gifts = { "GlowClock", "ClockTitle", "LampLunch", "TrailStamp", "ClockLegend" } -- day 7 of the first cards. After those:
TimeCard.After = { Doughnuts = 2 }

export type Parcel = { need: number, reward: Reward } -- need: minutes
TimeCard.Parcels = {
	{ need = 5, reward = { money = 15, xp = 10 } },
	{ need = 10, reward = { money = 25, xp = 10 } },
	{ need = 20, reward = { money = 0, xp = 15, supplies = { Batteries = 1 } } },
	{ need = 30, reward = { money = 50, xp = 20 } },
	{ need = 45, reward = { money = 0, xp = 25, supplies = { EnergyBar = 2 } } },
	{ need = 60, reward = { money = 80, xp = 30 } },
	{ need = 90, reward = { money = 0, xp = 40, supplies = { Biscuit = 2 } } },
	{ need = 120, reward = { money = 120, xp = 50 } },
} :: { Parcel }

local DAY, VISITS = 86400, 40

local function whole(value: any, most: number): number
	return if type(value) == "number" and value == value then math.clamp(math.floor(value), 0, most) else 0
end

-- A copy with everything in it, whatever was saved.
function TimeCard.clean(raw: any): State
	local old = if type(raw) == "table" then raw else {}
	local time, open = {}, {}
	for visit, seconds in if type(old.time) == "table" then old.time else {} do
		time[tostring(visit)] = whole(seconds, DAY)
	end
	for _, number in if type(old.open) == "table" then old.open else {} do
		if TimeCard.Parcels[number] and not table.find(open, number) then
			table.insert(open, number)
		end
	end
	return {
		at = whole(old.at, TimeCard.Size), full = whole(old.full, 1e6), day = whole(old.day, 1e6), on = whole(old.on, 1e6), time = time, open = open,
		ticket = if type(old.ticket) == "string" then old.ticket else nil,
	}
end

-- Seconds played on this day.
function TimeCard.played(state: State, day: number): number
	local sum = 0
	for _, seconds in if state.on == day then state.time else {} do
		sum += seconds
	end
	return math.min(sum, DAY)
end

-- What a stamp brings. number: 1 to 7. full: how many cards were filled before this one.
function TimeCard.stamp(number: number, full: number): Reward
	local row = TimeCard.Card[number]
	local reward: Reward = { money = math.floor(row.money * (1 + math.min(TimeCard.MostBonus, TimeCard.Bonus * full)) + 0.5), xp = row.xp, supplies = row.supplies }
	if number == TimeCard.Size then
		local gift = TimeCard.Gifts[full + 1]
		if gift then
			reward.item = gift
		else
			reward.supplies = TimeCard.After
		end
	end
	return reward
end

local function ready(state: State, day: number): { number }
	local played, list = TimeCard.played(state, day), {}
	for number, parcel in TimeCard.Parcels do
		if played >= parcel.need * 60 and not table.find(state.open, number) then
			table.insert(list, number)
		end
	end
	return list
end

-- A new day begins. Returns the rewards of parcels that were ready and that nobody opened: they are handed over, so nobody has to hurry.
local function turn(state: State, day: number): { Reward }
	local late = {}
	if day > state.on then
		for _, number in if state.on > 0 then ready(state, state.on) else {} do
			table.insert(late, TimeCard.Parcels[number].reward)
		end
		state.on, state.time, state.open = day, {}, {}
	end
	return late
end

-- Time that was played. visit: of this stay in the lobby, or of this run. seconds: all of it on this day so far, so telling it twice counts
-- once, in any order. Days have to come in their order. An earlier day than the newest one is over. Returns whether something changed, and
-- the rewards nobody had opened.
function TimeCard.put(state: State, day: number, visit: string, seconds: number): (boolean, { Reward })
	local more = whole(seconds, DAY)
	if day < state.on or more <= (if day == state.on then state.time[visit] or 0 else 0) then
		return false, {}
	end
	local late = turn(state, day)
	state.time[visit] = more
	local count = 0
	for _ in state.time do
		count += 1
	end
	if count > VISITS then -- the entry must not grow. All the finished visits become one number.
		local sum = 0
		for other, time in state.time do
			sum += if other == visit then 0 else time
		end
		state.time = { [visit] = more, before = math.min(sum, DAY) }
	end
	return true, late
end

-- The stamp of this day. Returns the reward, or nil and why not.
function TimeCard.punch(state: State, day: number): (Reward?, string?)
	if day <= state.day then
		return nil, "Stamped"
	end
	if state.at >= TimeCard.Size then
		state.at = 0
	end
	state.at += 1
	state.day = day
	local reward = TimeCard.stamp(state.at, state.full)
	if state.at == TimeCard.Size then
		state.full += 1
	end
	return reward
end

function TimeCard.parcel(state: State, day: number, number: any): (Reward?, string?)
	local parcel = if type(number) == "number" then TimeCard.Parcels[number] else nil
	if not parcel then
		return nil, "Failed"
	elseif day == state.on and table.find(state.open, number) then
		return nil, "Opened"
	elseif TimeCard.played(state, day) < parcel.need * 60 then
		return nil, "TooSoon"
	end
	table.insert(state.open, number)
	return parcel.reward
end

-- How many things can be taken now, and the seconds that still have to be played for the next one, or nil after the last.
function TimeCard.waiting(state: State, day: number): (number, number?)
	local played = TimeCard.played(state, day)
	local count = #ready(state, day) + (if day > state.day then 1 else 0)
	for _, parcel in TimeCard.Parcels do
		if played < parcel.need * 60 then
			return count, parcel.need * 60 - played
		end
	end
	return count, nil
end

-- What the screen draws. See docs/plans/PROGRESSION.md.
function TimeCard.view(state: State, day: number): { [string]: any }
	local stamped = day <= state.day
	local over = state.at >= TimeCard.Size
	local at = if over and not stamped then 0 else state.at
	local before = if over and stamped then state.full - 1 else state.full -- the card that was filled today still shows its own rewards
	local rewards, parcels, played = {}, {}, TimeCard.played(state, day)
	for number = 1, TimeCard.Size do
		rewards[number] = TimeCard.stamp(number, math.max(0, before))
	end
	for number, parcel in TimeCard.Parcels do
		local opened = state.on == day and table.find(state.open, number) ~= nil
		parcels[number] = { need = parcel.need * 60, state = if opened then "open" elseif played >= parcel.need * 60 then "ready" else "wait", reward = parcel.reward }
	end
	return { day = day, card = { at = at, stamped = stamped, full = state.full }, played = played, parcels = parcels, rewards = rewards }
end

return TimeCard
