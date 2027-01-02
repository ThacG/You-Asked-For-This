--!strict
-- Quests: what opens the strong items and abilities of Gear (Thac, 2 January 2027). Legendary and Mythic ones have a quest in place of a
-- level, Rare and Epic ones a level or a quest, whichever comes first. They still cost their money. The rules are in section 30 of
-- docs/plans/BIG_UPDATE.md: things that happen while playing well, one or two evenings long, and every one of them can be done alone. Never
-- money, friends or a visit every day. They count over all runs, and only the server counts: Tally in a run, then Profile once for each run.
export type Row = {
	id: string, -- of the thing in Gear
	ask: string, -- what to do, on the card in the shop
	need: number, -- in the unit that is shown
	by: { [string]: number }?, -- what Tally counts -> how much of the quest it is worth
	places: boolean?, met: boolean?, -- or so many different places, or monsters in the index
	per: number?, unit: string?, -- so many of what is counted make one of what is shown
}

local Quests = {}

local function quest(id: string, need: number, ask: string, by: { [string]: number }?, per: number?, unit: string?): Row
	return { id = id, ask = ask, need = need, by = by, per = per, unit = unit }
end

-- What begins with Q is only counted for these, see Tally.feats. Such a contract counts for whoever was out there working, and came home.
Quests.List = {
	-- Rare
	quest("InflatableBoss", 10, "Get 10 side jobs done", { Job = 1 }),
	quest("EmergencySlide", 5000, "Walk 5,000 metres to work", { Walk = 1 }, 1 / 0.28, "M"),
	quest("SwapShift", 6, "Work in 6 different places"),
	quest("FireDrill", 8, "Be home a minute early, 8 times", { QEarly = 1 }),
	quest("CtrlZ", 6, "Get hurt badly, get home, 6 times", { QSore = 1 }),
	quest("PersonalSpace", 6, "Get home without a scratch, 6 times", { QClean = 1 }),
	quest("StickyNote", 15, "Write 15 words on contracts", { QWord = 1 }),
	-- Epic
	quest("LetterOpener", 50, "Be there when 50 things break", { Break = 1 }),
	quest("RevolvingDoors", 15, "Out and home again, 15 contracts", { QHome = 1 }),
	quest("CompanyMagnet", 40, "Bring home 40 finds", { Home = 1 }),
	quest("StaffEntrance", 10, "Be the last one in, 10 times", { QLast = 1 }),
	quest("HundredHits", 100, "Pick up 100 new finds. We count.", { QNew = 1 }),
	quest("FirmHandshake", 40, "Earn 40 stars from customers", { Stars = 1 }),
	quest("OutOfOffice", 50, "Be out and about for 50 minutes", { QOut = 1 }, 60, "MIN"),
	-- Legendary
	quest("StaplerScroll", 8, "Get home from depth 4 or deeper, 8 times", { QDeep = 1 }),
	quest("FinalDeadline", 12, "Contract and a side job in one go, 12 times", { QBoth = 1 }),
	quest("LunchBreak", 3, "Get home with under 10 seconds left, 3 times", { QLate = 1 }),
	quest("ConflictOfInterest", 8, "Two problems at once, and home, 8 times", { QTwo = 1 }),
	-- Mythic
	quest("ImmortalityClause", 10, "Help 10 colleagues up. Alone: 5 close calls", { Rescue = 1, QBack = 2 }),
	quest("Termination", 15, "Meet 15 different monsters. Learn their names", nil),
	quest("Promotion", 12, "Get 12 HARD contracts done", { QHard = 1 }),
} :: { Row }

Quests.Rows = {} :: { [string]: Row }
for _, row in Quests.List do
	Quests.Rows[row.id] = row
end
Quests.Rows.SwapShift.places = true
Quests.Rows.Termination.met = true

-- The numbers behind the words above.
Quests.Early, Quests.Late = 60, 10 -- seconds on the clock
Quests.Sore = 50 -- health lost in one contract
Quests.Low, Quests.Well = 20, 70 -- a close call: from this health or less, back to this much
Quests.Deep, Quests.Hard, Quests.Problems = 4, 6.5, 2 -- depth, difficulty (HARD begins there, see Difficulty.Words) and problems of the contract
Quests.Work = 15 -- seconds somebody has to be on their feet outside, or the contract was done by others
Quests.Trip = 10 -- seconds outside before coming in counts as coming home, so that nobody hops in and out of the door

local function raw(row: Row): number
	return row.need * (row.per or 1)
end

function Quests.done(saved: any, id: string): boolean
	local row = Quests.Rows[id]
	return row ~= nil and type(saved) == "table" and (tonumber(saved[id]) or 0) >= raw(row) - 1e-6
end

-- How far somebody is, as it is shown: have, need.
function Quests.progress(saved: any, id: string): (number, number)
	local row = Quests.Rows[id]
	local have = if type(saved) == "table" then tonumber(saved[id]) or 0 else 0
	return math.clamp(math.floor(have / (row.per or 1) + 1e-6), 0, row.need), row.need
end

-- As it stands on a card: "3 OF 10"
function Quests.text(saved: any, id: string): string
	local have, need = Quests.progress(saved, id)
	local unit = Quests.Rows[id].unit
	return `{have} OF {need}{if unit then " " .. unit else ""}`
end

-- Adds one finished run to what is saved, and returns what was finished with it. career: from Tally.close. stats, index: of the profile, with
-- this run in them already. Nothing ever goes down.
function Quests.count(saved: { [string]: number }, career: any, stats: any, index: any): { string }
	local n, new = if type(career.n) == "table" then career.n else {}, {}
	local function of(what: string): number
		local count = tonumber(if what == "Home" then career.home else n[what]) or 0
		return if count == count then math.clamp(count, 0, 1e7) else 0
	end
	local places, met = 0, 0
	for _, count in if type(stats.places) == "table" then stats.places else {} do
		places += if (tonumber(count) or 0) > 0 then 1 else 0
	end
	for entry in index do
		met += if string.sub(entry, 1, 1) == "B" then 1 else 0
	end
	for _, row in Quests.List do
		if Quests.done(saved, row.id) then
			continue
		end
		local before = tonumber(saved[row.id]) or 0
		local now = before
		for what, worth in row.by or {} do
			now += of(what) * worth
		end
		now = if row.places then math.max(now, places) elseif row.met then math.max(now, met) else now
		if now > before then
			saved[row.id] = math.min(now, raw(row))
			if Quests.done(saved, row.id) then
				table.insert(new, row.id)
			end
		end
	end
	return new
end

return Quests
