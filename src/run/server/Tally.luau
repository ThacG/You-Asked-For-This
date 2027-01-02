--!strict
-- Counts what every player does on a run, and turns it into what their profile gets at the end. It lives in the saved record of the run, so
-- a crash, a rejoin or a second delivery never counts anything twice: the profile takes a run once, by its receipt.
-- Where something happens, one line is enough: Tally.add(player, "Rescue"). The numbers are the ones Stats and Awards read.
-- Pure rules, without players or parts, except that a player may be handed over instead of their number.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Awards = require(ReplicatedStorage.Common.Awards)
local Meets = require(ReplicatedStorage.Run.Meets)
local Index = require(ReplicatedStorage.Common.Index)
local Items = require(ReplicatedStorage.Common.Items)
local Levels = require(ReplicatedStorage.Common.Levels)
local Mutations = require(ReplicatedStorage.Common.Mutations)
local Quests = require(ReplicatedStorage.Common.Quests)
local Rows = require(ReplicatedStorage.Common.Rows)

export type Thing = { k: string, v: number, m: { string }? }
type Person = { n: { [string]: number }, xp: number, won: number, lost: number, places: { [string]: number }, open: { [string]: number } } -- open: entries of the index they met or did
export type State = { people: { [string]: Person } } -- by user ID as text, because this is saved
-- What one run is for one player, see Profile.finish. index: entry -> how many and the best value.
export type Career = {
	n: { [string]: number }, xp: number, won: number, lost: number, places: { [string]: number },
	index: { [string]: { number } }, home: number, best: Thing?, awards: { string }?, daily: { day: number, score: number }?, clock: { [string]: number }?, -- clock: seconds they were busy, by UTC day
}

local Tally = {}
local state: State = { people = {} }

local function id(who: any): string
	return tostring(if type(who) == "number" or type(who) == "string" then who else who.UserId)
end

local function person(who: any): Person
	local key = id(who)
	local one = state.people[key]
	if not one then
		one = { n = {}, xp = 0, won = 0, lost = 0, places = {}, open = {} }
		state.people[key] = one
	end
	return one
end

-- A new run, or one that goes on. saved: from Tally.save.
function Tally.start(saved: any)
	state = { people = {} }
	for key, old in if type(saved) == "table" and type(saved.people) == "table" then saved.people else {} do
		local one = person(key)
		one.xp, one.won, one.lost = tonumber(old.xp) or 0, tonumber(old.won) or 0, tonumber(old.lost) or 0
		for _, list in { "n", "places", "open" } do
			for name, value in if type(old[list]) == "table" then old[list] else {} do
				(one :: any)[list][name] = tonumber(value) or 0
			end
		end
	end
end

function Tally.save(): State
	local copy: State = { people = {} }
	for key, one in state.people do
		local n = {}
		for name, value in one.n do
			n[name] = math.floor(value + 0.5)
		end
		copy.people[key] = { n = n, xp = one.xp, won = one.won, lost = one.lost, places = table.clone(one.places), open = table.clone(one.open) }
	end
	return copy
end

function Tally.add(who: any, what: string, count: number?)
	local more = count or 1
	if more == more and more > 0 then
		local n = person(who).n
		n[what] = math.min(1e9, (n[what] or 0) + more)
	end
end

-- The most of something, not the sum.
function Tally.most(who: any, what: string, value: number)
	local n = person(who).n
	if value > (n[what] or 0) then
		n[what] = value
	end
end

function Tally.of(who: any, what: string): number
	return person(who).n[what] or 0
end

-- Seconds they were busy on this UTC day, for the time clock.
function Tally.busy(who: any, day: number, seconds: number)
	Tally.add(who, "Day" .. day, seconds)
end

-- Somebody met or did something that is in the index.
function Tally.open(who: any, entry: string)
	if Index.Rows[entry] then
		local open = person(who).open
		open[entry] = (open[entry] or 0) + 1
	end
end

-- A special find that the crew has just heard about. notice: the word their screens get, such as "FindCaravan".
function Tally.secret(everybody: { any }, notice: string)
	local entry = "F" .. string.sub(notice, 5)
	if string.sub(notice, 1, 4) == "Find" and Index.Rows[entry] then
		for _, who in everybody do
			Tally.open(who, entry)
			Tally.add(who, "Find")
		end
	end
end

-- The side jobs of a contract are over, see SmallPrint.
function Tally.jobs(everybody: { any }, rows: { any })
	for _, row in rows do
		for _, who in if row.failed or row.have < row.need then {} else everybody do
			Tally.add(who, "Job")
			person(who).xp += Levels.Job
		end
	end
end

-- What a contract counts as. One that only the Extras know is work like any other, but opens nothing in the index.
function Tally.plain(sheet: any): any
	return if sheet and sheet.extra then { hard = sheet.hard, depth = sheet.depth, task = "Extra", spec = {}, story = sheet.story } else sheet
end

-- A contract is settled. everybody: who is still on the crew. won: done and home. sheet: from the desk.
function Tally.contract(everybody: { any }, sheet: any, won: boolean)
	local xp = Levels.contract(tonumber(sheet.hard) or Levels.Middle, sheet.depth or 1, won)
	for _, who in everybody do
		local one = person(who)
		if not sheet.shift and not sheet.story then one.xp += xp end -- those pay by the time, see RunDirector
		one.won += if won then 1 else 0
		one.lost += if won then 0 else 1
		local place = sheet.spec and sheet.spec.location
		if place then
			one.places[place] = (one.places[place] or 0) + 1
			for _, problem in sheet.twists or {} do
				if Meets.get(problem, place) then Tally.open(who, Meets.id(problem, place)) end
			end
		end
		local met = { sheet.monster and sheet.monster.id }
		for _, other in sheet.company or {} do
			if not table.find(met, other) then
				table.insert(met, other)
			end
		end
		for _, monster in met do
			Tally.open(who, "B" .. monster)
		end
		if won then
			Tally.open(who, "O" .. (sheet.task or "Catch"))
			if sheet.spec and sheet.spec.target then
				Tally.open(who, "C" .. sheet.spec.target)
			end
			for _, twist in sheet.twists or {} do
				Tally.open(who, "P" .. twist)
			end
		end
	end
end

local ABOARD = { Hand = true, Locker = true, Cargo = true }

-- What everybody gets if the run ended like this. items: those of the ledger before anything is banked, nil when nothing comes home.
-- crew: user IDs. seed: also hands out the awards, nil for a run that nobody sees the end of.
-- In the index a thing counts for whoever takes it home, and out of the cargo for whoever picked it up first. As a best find it counts
-- only for whoever picked it up first, wherever it lies and whoever carried it (Thac, 1 January 2027).
function Tally.close(crew: { number }, items: { any }?, seed: number?): { [string]: Career }
	local out: { [string]: Career } = {}
	for _, who in crew do
		local one = person(who)
		local n, index = {}, {} :: { [string]: { number } }
		local clock, wishes = {}, {}
		for name, value in one.n do
			local day = string.match(name, "^Day(%d+)$")
			if day then
				clock[day] = math.floor(value)
			elseif string.sub(name, 1, 4) == "Wish" then
				wishes["C" .. string.sub(name, 5)] = true
			else
				n[name] = math.floor(value + 0.5)
			end
		end
		for entry, count in one.open do
			index[entry] = { count, if wishes[entry] then 1 else 0 } -- a thing to catch has no price, so 1 says that its wish was found
		end
		out[id(who)] = { n = n, xp = one.xp, won = one.won, lost = one.lost, places = table.clone(one.places), index = index, home = 0, clock = clock }
	end
	for _, item in items or {} do
		if not ABOARD[item.place] or string.sub(item.kind, 1, 4) == "Tool" then
			continue
		end
		local first, taker = out[tostring(item.first)], out[tostring(if item.place == "Cargo" then item.first else item.owner)]
		if first and Items.Rows[item.kind] and not Rows.is(item.kind) then
			first.n.Best = math.max(first.n.Best or 0, item.value)
			first.n.Odd = (first.n.Odd or 0) + (if item.m then 1 else 0)
			first.n.Cargo = (first.n.Cargo or 0) + (if item.place == "Cargo" then 1 else 0)
			if not first.best or item.value > (first.best :: Thing).v then
				first.best = { k = item.kind, v = item.value, m = item.m }
			end
		end
		if taker then
			taker.home += 1
			taker.n.Value = (taker.n.Value or 0) + item.value
			local entries = { Index.item(item.kind) or "" }
			for _, mutation in Mutations.clean(item.m) do
				table.insert(entries, "M" .. mutation)
			end
			for _, entry in entries do
				if Index.Rows[entry] then
					local old = taker.index[entry] or { 0, 0 }
					taker.index[entry] = { old[1] + 1, math.max(old[2], item.value) }
				end
			end
		end
	end
	if seed then
		local numbers = {}
		for key, career in out do
			numbers[key] = career.n
		end
		for key, list in Awards.give(numbers, seed) do
			out[key].awards = list
		end
	end
	return out
end

-- How the crew moves, a few times a second: where they are on the map, see Floor.map, with the capsule doors at 0. Whoever is down is left out. Pure, so that a test can walk.
export type Look = { x: number, y: number, z: number, inside: boolean, air: boolean, health: number, heavy: boolean, task: boolean }
local tracks: { [string]: Look } = {}
local cameIn: { [string]: number } = {} -- when each of them last came back in, in looks since the doors opened
local looked, anybody = 0, false -- anybody: somebody has gone out
local atDoors: { [string]: number } = {} -- what the whole crew had counted by then
-- For the quests: what each of them had counted when the doors opened, how long they are out there right now, and when they came home.
local began: { [string]: { [string]: number } }, trip: { [string]: number }, homeAt: { [string]: { looked: number, left: number } }, low: { [string]: boolean? } = {}, {}, {}, {}

local function together(): { [string]: number }
	local sum = {}
	for _, one in state.people do
		for name, value in one.n do
			sum[name] = (sum[name] or 0) + value
		end
	end
	return sum
end

function Tally.doors() -- they open for a new contract
	tracks, cameIn, looked, anybody, atDoors = {}, {}, 0, false, together()
	began, trip, homeAt, low = {}, {}, {}, {}
	for key, one in state.people do
		began[key] = table.clone(one.n)
	end
end

-- How much the whole crew has counted of something in this contract.
function Tally.since(what: string): number
	return (together()[what] or 0) - (atDoors[what] or 0)
end

local JUMP, NEAR, FAR = 40, 30, 90 -- studs: a larger step is a teleport. Colleagues closer than NEAR are company, further than FAR is alone.

-- left: seconds on the clock.
function Tally.watch(looks: { [string]: Look }, dt: number, left: number?)
	looked += 1
	local alone = next(looks) ~= nil and next(looks, next(looks)) == nil
	for key, look in looks do
		Tally.add(key, "Time", dt)
		local before = tracks[key]
		if before then
			local step = math.sqrt((look.x - before.x) ^ 2 + (look.z - before.z) ^ 2)
			if step < JUMP then
				Tally.add(key, "Walk", step)
			end
			Tally.add(key, "Still", if step < 0.3 * dt and not look.inside then dt else 0)
			Tally.add(key, "QOut", if step >= 0.3 * dt and step < JUMP and not look.inside then dt else 0)
			Tally.add(key, "Jump", if look.air and not before.air and look.y > before.y then 1 else 0)
			Tally.add(key, "Hurt", before.health - look.health)
		end
		if look.inside and before and not before.inside then
			cameIn[key] = looked
			if (trip[key] or 0) >= Quests.Trip then
				homeAt[key] = { looked = looked, left = left or math.huge }
			end
		end
		trip[key] = if look.inside then 0 else (trip[key] or 0) + dt
		if trip[key] >= Quests.Trip then
			homeAt[key] = nil
		end
		if low[key] and look.health >= Quests.Well then
			low[key] = nil
			Tally.add(key, "QBack")
		elseif alone and look.health > 0 and look.health <= Quests.Low then
			low[key] = true
		end
		Tally.add(key, "Aboard", if look.inside then dt else 0)
		Tally.add(key, "Heavy", if look.heavy then dt else 0)
		Tally.add(key, "Objective", if look.task then dt else 0)
		if not look.inside then
			Tally.most(key, "Far", math.sqrt(look.x ^ 2 + look.z ^ 2))
			local closest = math.huge
			for other, there in looks do
				if other ~= key then
					closest = math.min(closest, math.sqrt((look.x - there.x) ^ 2 + (look.z - there.z) ^ 2 + (look.y - there.y) ^ 2))
				end
			end
			if closest < math.huge then
				Tally.add(key, if closest <= NEAR then "Near" elseif closest >= FAR then "Alone" else "Between", dt)
			end
			if not anybody and next(looks, next(looks)) then -- with one player there is nobody to be faster than
				anybody = true
				Tally.add(key, "FirstOut")
			end
			cameIn[key] = nil
		end
		tracks[key] = look
	end
	for key in tracks do
		if not looks[key] then -- down: the next step starts from the new place
			tracks[key], trip[key], homeAt[key], low[key] = nil, nil, nil, nil
		end
	end
end

-- Something fell apart out there. It is put down to whoever stood next to it. x, z: like in Look.
function Tally.broke(x: number, z: number)
	local who, best = nil, 45
	for key, look in tracks do
		local far = math.sqrt((look.x - x) ^ 2 + (look.z - z) ^ 2)
		if far < best then
			who, best = key, far
		end
	end
	if who then
		Tally.add(who, "Break")
	end
end

-- A contract is done, and these are still on the crew. What their quests want to know about it, see Quests. It counts only for whoever
-- was out there on their feet and came home on them.
function Tally.feats(everybody: { any }, sheet: any)
	local last = 0
	for _, at in homeAt do
		last = math.max(last, at.looked)
	end
	for _, who in everybody do
		local key = id(who)
		local at, track, n, before = homeAt[key], tracks[key], person(who).n, began[key] or {}
		local function since(what: string): number
			return (n[what] or 0) - (before[what] or 0)
		end
		if not at or not track or not track.inside or since("QOut") < Quests.Work then
			continue
		end
		for what, yes in {
			QHome = true, QLast = at.looked == last, QEarly = at.left >= Quests.Early and at.left < math.huge, QLate = at.left < Quests.Late,
			QClean = since("Hurt") <= 0 and since("Down") <= 0, QSore = since("Hurt") >= Quests.Sore, QBoth = since("Job") > 0,
			QDeep = (sheet.depth or 1) >= Quests.Deep, QHard = (sheet.hard or 0) >= Quests.Hard, QTwo = #(sheet.twists or {}) >= Quests.Problems,
		} do
			if yes then
				Tally.add(who, what)
			end
		end
	end
end

-- The doors shut. Whoever came in last gets a word for it.
function Tally.shut()
	local last, at, count = nil, 0, 0
	for key, time in cameIn do
		count += 1
		if time > at then
			last, at = key, time
		end
	end
	if last and count > 1 then
		Tally.add(last, "LastIn")
	end
end

return Tally
