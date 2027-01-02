--!strict
-- Pure rules for one run: who is aboard, votes, depth and how it ends. The caller supplies the clock.
-- Boarding -> Write or Ballot -> Reveal -> Travel -> Contract -> Vote -> Write ... -> Ended
-- Once a run a contract that failed leads to Excuse, and from there to Vote or Ended.
-- Items live in Ledger and the job itself in Contract. Nothing here knows about Roblox.
local Modes = require(game:GetService("ReplicatedStorage").Common.Modes)
local Shift = require(game:GetService("ReplicatedStorage").Run.MonsterShift)
local Story = require(script.Parent.Story)
local Run = {}

export type Phase = "Boarding" | "Pick" | "Break" | "Ballot" | "Write" | "Reveal" | "Travel" | "Contract" | "Excuse" | "Vote" | "Ended"
export type Outcome = "Returned" | "Failed" | "Closed"
export type Mate = { id: any, seat: number, here: boolean }
export type Sheet = { depth: number, pay: number, [string]: any }
-- Who fills which blank, and the job that comes out of the words. Both come from the caller.
export type Desk = { training: ((words: { [string]: any }) -> Sheet)?, monster: any?, story: any?, quick: ((number, number) -> { any })?, share: (crew: { any }, turn: number) -> { [string]: any }, compose: (seed: number, depth: number, crew: number, words: { [string]: any }) -> Sheet, daily: ((day: number, crew: number) -> Sheet)? }
export type Saved = { mode: string?, id: string, capsule: string, crew: { any }, depth: number, damage: number, done: number, pot: number, seed: number, resume: Phase, sheet: Sheet?, status: string, missed: boolean?, daily: number?, excused: number? } -- daily: the day of a contract of the day, see Daily. excused: see Run
export type Run = {
	rules: any,
	mode: Modes.Mode, shift: any?, story: Story.State?, -- story: the chapter they play, see Story
	offers: { any }?,
	desk: Desk,
	id: string,
	capsule: string,
	crew: { Mate },
	depth: number,
	damage: number, -- times the doors had to force themselves shut. Looks only, no effect on the rules.
	done: number,
	pot: number, -- contract pay the crew has not banked yet
	seed: number,
	phase: Phase,
	resume: Phase, -- where to go once the crew is aboard
	endsAt: number?,
	settleAt: number?,
	votes: { [any]: any },
	asks: { [string]: any }, -- blank -> who fills it
	words: { [string]: any }, -- blank -> what they wrote. A secret until the reveal.
	sent: { [any]: boolean },
	sheet: Sheet?, -- nil until it is written
	loaded: boolean,
	shown: boolean, -- more than half skipped: the whole contract is on the table at once
	outcome: Outcome?,
	missed: boolean,
	excused: number?, -- the depth whose contract they wrote an excuse for. There is one in a run.
	failed: string?, -- how that contract ended
	daily: number?, -- the contract of this day: nothing to write, one contract, and home
	notes: { [string]: any }, -- what the Extras remember for the length of a run. Saved with it, never shown
}

local function build(rules: any, desk: Desk, saved: Saved, now: number, wait: number): Run
	local tale = if saved.mode == "Story" and desk.story then (saved :: any).story else nil -- a server without the chapter cannot play it
	local checks = if tale then desk.story.checks(tale.n) else nil
	local mode = Modes.find(saved.mode, (saved.mode == "Monster" and desk.monster ~= nil) or checks ~= nil) or Modes.Endless
	if saved.mode == "Training" and desk.training then
		mode = Modes.Training
	end
	if mode.id == "Story" and not checks then
		mode = Modes.Endless
	end
	-- Plan the maps before seating anybody, so the crew gets the full ten seconds.
	local offers = if mode.ballot and not saved.sheet and desk.quick then desk.quick(saved.seed, #saved.crew) else nil
	local crew = {}
	for seat, id in saved.crew do
		crew[seat] = { id = id, seat = seat, here = false }
	end
	return {
		shift = if mode.id == "Monster" then (saved :: any).shift or Shift.new(saved.crew, saved.seed) else nil,
		story = if mode.id == "Story" then Story.new(tale, checks) else nil,
		mode = mode, offers = offers, rules = rules, desk = desk, id = saved.id, capsule = saved.capsule, crew = crew,
		depth = saved.depth, damage = saved.damage, done = saved.done, pot = saved.pot, seed = saved.seed,
		phase = "Boarding", resume = saved.resume, endsAt = now + wait, settleAt = nil, votes = {},
		asks = {}, words = {}, sent = {}, sheet = saved.sheet, loaded = false, shown = false, outcome = nil, missed = false, excused = saved.excused, failed = nil, daily = if mode.form then saved.daily else nil, notes = (saved :: any).notes or {},
	}
end

function Run.new(rules: any, desk: Desk, id: string, capsule: string, crew: { any }, seed: number, now: number, daily: number?, mode: string?, story: any?): Run
	local saved: any = { mode = mode, story = story, id = id, capsule = capsule, crew = crew, depth = 1, damage = 0, done = 0, pot = 0, seed = seed, resume = "Write", sheet = nil, status = "Running", daily = daily }
	return build(rules, desk, saved, now, rules.BoardWait)
end

function Run.load(rules: any, desk: Desk, saved: Saved, now: number): Run
	return build(rules, desk, saved, now, rules.BoardWait)
end

-- A job without the words players typed. Those may only be shown while their writers are around.
local function plain(sheet: Sheet?): Sheet?
	if not sheet or not sheet.lines then
		return sheet
	end
	local copy = table.clone(sheet)
	copy.lines = nil
	return copy
end

-- The last safe room. Taken in the middle of a contract, it describes the moment before that contract.
function Run.save(run: Run): Saved
	local crew = {}
	for seat, mate in run.crew do
		crew[seat] = mate.id
	end
	local resume = run.phase
	if resume == "Boarding" then
		resume = run.resume
	elseif resume == "Contract" or resume == "Reveal" or resume == "Excuse" then
		resume = "Travel"
	end
	return {
		shift = if run.shift then Shift.save(run.shift) else nil, story = if run.story then Story.save(run.story) else nil, mode = run.mode.id, id = run.id, capsule = run.capsule, crew = crew, depth = run.depth, damage = run.damage, done = run.done, pot = run.pot,
		seed = run.seed, resume = resume, sheet = plain(run.sheet), status = run.outcome or "Running", missed = run.missed or nil, excused = run.excused, daily = run.daily,
		notes = if next(run.notes) then table.clone(run.notes) else nil,
	} :: any
end

function Run.mate(run: Run, id: any): Mate?
	for _, mate in run.crew do
		if mate.id == id then
			return mate
		end
	end
	return nil
end

function Run.here(run: Run): { any }
	local list = {}
	for _, mate in run.crew do
		if mate.here then
			table.insert(list, mate.id)
		end
	end
	return list
end

-- Once everyone aboard has voted, a short settling time starts. Anyone can still change their mind in it.
local function settle(run: Run, now: number)
	local waiting = #Run.here(run) == 0
	for _, id in Run.here(run) do
		waiting = waiting or run.votes[id] == nil
	end
	run.settleAt = if waiting then nil else now + run.rules.SettleTime
end

-- Has everyone who is here handed in their blanks?
local function written(run: Run): boolean
	for _, id in run.asks do
		local mate = Run.mate(run, id)
		if mate and mate.here and not run.sent[id] then
			return false
		end
	end
	return true
end

local function hurry(run: Run, now: number)
	if run.phase == "Write" and run.endsAt and written(run) then
		run.endsAt = math.min(run.endsAt, now)
	end
end

local function enter(run: Run, phase: Phase, seconds: number?, now: number)
	run.phase, run.votes, run.settleAt = phase, {}, nil
	run.endsAt = if seconds then now + seconds else nil
	run.loaded, run.shown = false, false
end

local function finish(run: Run, outcome: Outcome)
	run.phase, run.outcome, run.endsAt, run.settleAt = "Ended", outcome, nil, nil
end

-- Returns the player's seat, or nil when they are not part of this crew.
function Run.arrive(run: Run, id: any, now: number): number?
	local mate = Run.mate(run, id)
	if not mate or run.phase == "Ended" then
		return nil
	end
	mate.here = true
	if run.shift then Shift.join(run.shift, id) end
	if run.story then Story.join(run.story, id) end
	if run.phase == "Boarding" then
		run.endsAt = math.min(run.endsAt :: number, now + (run.mode.board or run.rules.BoardWait))
		if #Run.here(run) == #run.crew then
			run.endsAt = now
		end
	elseif run.phase == "Vote" or run.phase == "Ballot" then
		settle(run, now)
	end
	return mate.seat
end

-- Returns true when that was the last player. Then the run is over for good and nobody can come back to it (Thac, 1 January 2027).
-- coming: somebody of the crew is still on the way in. Only then it waits for them, as long as at the start.
function Run.leave(run: Run, id: any, now: number, coming: boolean?): boolean
	local mate = Run.mate(run, id)
	if not mate or not mate.here or run.phase == "Ended" then
		return false
	end
	mate.here, run.votes[id] = false, nil
	if #Run.here(run) > 0 then
		if run.phase == "Vote" or run.phase == "Ballot" then
			settle(run, now)
		end
		hurry(run, now)
		return false
	end
	if not coming or run.phase == "Excuse" then -- that contract is lost, so nobody gets to play it again
		finish(run, "Failed")
		return true
	end
	local resume = Run.save(run).resume
	enter(run, "Boarding", run.rules.BoardWait, now)
	run.resume, run.sheet = resume, plain(run.sheet)
	return true
end

-- Everyone can see the form, the ballot or the monsters, so the clock starts and the blanks are shared out.
function Run.begin(run: Run, now: number)
	if run.phase == "Write" and not run.endsAt then
		run.asks = run.desk.share(Run.here(run), run.seed)
		for blank in if run.mode.blanks then run.asks else {} do
			if not table.find(run.mode.blanks :: { string }, blank) then
				run.asks[blank] = nil
			end
		end
		run.endsAt = now + (run.mode.write or run.rules.WriteTime)
	elseif run.phase == "Ballot" and not run.endsAt then
		run.endsAt = now + (run.mode.ballot :: number)
	elseif run.phase == "Pick" and not run.endsAt then
		run.endsAt = now + Shift.Pick
		run.shift.untilPick = run.endsAt
	end
end

-- One player hands in their blanks, all at once and only once. Anything that is not theirs is ignored.
function Run.write(run: Run, id: any, words: { [string]: any }, now: number): boolean
	local mate = Run.mate(run, id)
	if run.phase ~= "Write" or not run.endsAt or not mate or not mate.here or run.sent[id] then
		return false
	end
	local mine = false
	for blank, owner in run.asks do
		if owner == id then
			mine, run.words[blank] = true, words[blank]
		end
	end
	if mine then
		run.sent[id] = true
		hurry(run, now)
	end
	return mine
end

function Run.vote(run: Run, id: any, choice: any, now: number): boolean
	local mate = Run.mate(run, id)
	if not mate or not mate.here then
		return false
	elseif run.phase == "Pick" then
		return Shift.choose(run.shift, id, choice, now)
	elseif run.phase == "Ballot" then
		if not run.endsAt or now >= run.endsAt or (choice ~= 1 and choice ~= 2 and choice ~= 3) then return false end
		if run.votes[id] ~= choice then
			run.votes[id] = choice
			settle(run, now)
		end
		return true
	elseif run.phase == "Vote" then
		if choice ~= "Return" and choice ~= "Deeper" then
			return false
		end
	elseif run.phase == "Reveal" then
		if choice ~= "Skip" then
			return false
		end
		run.votes[id] = choice
		if not run.shown and Run.count(run, "Skip") * 2 > #Run.here(run) then -- everything at once, and a moment to read it
			run.shown = true
			run.endsAt = math.min(run.endsAt :: number, now + run.rules.RevealSkip)
		end
		return true
	else
		return false
	end
	if run.votes[id] ~= choice then
		run.votes[id] = choice
		settle(run, now)
	end
	return true
end

function Run.count(run: Run, choice: any): number
	local n = 0
	for _, vote in run.votes do
		n += if vote == choice then 1 else 0
	end
	return n
end

-- A failed contract ends the run.
local function lost(run: Run, result: string)
	run.missed = result == "missed"
	finish(run, if run.missed then "Returned" else "Failed")
end

-- The map for the next contract is ready, and so is the crew. After a wait there is a moment before the doors open.
function Run.ready(run: Run, now: number?)
	run.loaded = true
	if now and run.endsAt then
		run.endsAt = math.max(run.endsAt, now + 2)
	end
end

-- result: "won", "missed" (doors shut before the job was done) or "wiped". forced: the clock ran out. After the last two the run is over.
-- Only what this contract brought is lost then: what was aboard when its doors opened and the pot stay the crew's (Thac, 1 January 2027).
-- share: how much of the pay is left, after teammates were left behind.
-- excuse: this crew may write one when it failed. Only the first time in a run, and then nothing is decided yet.
function Run.settleContract(run: Run, result: string, forced: boolean, now: number, share: number?, excuse: boolean?): boolean
	if run.phase ~= "Contract" then
		return false
	end
	run.damage += if forced then 1 else 0
	if run.shift then
		local s = run.shift
		Shift.step(s, now, Run.here(run), result == "won")
		Shift.finish(s, result == "won", run.sheet, run.desk.monster.xp(run.sheet), Run.here(run))
		if result == "won" then run.done += 1 end
		run.sheet = nil
		if s.turn >= #s.order then finish(run, "Returned") else enter(run, "Break", 6, now) end
		return true
	end
	if result == "won" then
		run.done += 1
		run.pot += math.floor((run.sheet :: Sheet).pay * (share or 1) + 0.5)
		if run.daily or not run.mode.deeper then
			finish(run, "Returned")
		else
			enter(run, "Vote", run.rules.VoteTime, now)
		end
	elseif excuse and not run.excused and not run.daily then
		run.excused, run.failed = run.depth, result
		enter(run, "Excuse", run.rules.ExcuseMost, now)
	else
		lost(run, result)
	end
	return true
end

-- The boss has read it. Accepted: they choose as after any contract, and only the pay of this one is missing.
function Run.excuse(run: Run, accepted: boolean, now: number): boolean
	if run.phase ~= "Excuse" then
		return false
	elseif accepted and not run.mode.deeper then -- a shift of one contract is over, with everything that was aboard
		finish(run, "Returned")
	elseif accepted then
		enter(run, "Vote", run.rules.VoteTime, now)
	else
		lost(run, run.failed :: string)
	end
	return true
end

-- Our server or Roblox is shutting down. The crew did nothing wrong, so the caller banks what they had.
function Run.close(run: Run)
	if run.phase ~= "Ended" then
		finish(run, "Closed")
	end
end

-- An empty contract. Its clock starts with Run.begin.
function Run.paper(run: Run, now: number)
	run.sheet, run.asks, run.words, run.sent = nil, {}, {}, {}
	enter(run, "Write", nil, now)
end

-- Call often. Returns what just happened: "ballot", "write", "reveal", "travel", "open", "vote", "returned" or "failed".
-- During Excuse the caller has the clock. What stands here is only for a boss who never answers.
function Run.tick(run: Run, now: number): string?
	local due = math.min(run.endsAt or math.huge, run.settleAt or math.huge)
	if run.phase == "Write" and not written(run) then
		due += run.rules.WriteGrace -- the last words are still on their way
	end
	if now < due or run.phase == "Ended" then
		return nil
	elseif run.shift and (run.phase == "Break" or (run.phase == "Boarding" and not run.sheet)) then
		local here = Run.here(run)
		if #here < 2 then
			if #here == 1 and not run.shift.waited then
				run.shift.waited, run.endsAt = true, now + run.rules.BoardWait
				return nil
			end
		else
			run.shift.waited = nil
			if run.resume == "Pick" and run.phase == "Boarding" then
				run.shift.untilPick = nil
				enter(run, "Pick", nil, now)
				return "pick"
			elseif run.phase == "Boarding" and Shift.deal(run.shift, here) then -- the clock waits for those who still load, see Run.begin
				enter(run, "Pick", nil, now)
				return "pick"
			elseif run.phase == "Break" and Shift.deal(run.shift, here, now) then
				enter(run, "Pick", Shift.Pick, now)
				return "pick"
			end
		end
		finish(run, "Returned")
		return "returned"
	elseif run.phase == "Pick" then
		run.sheet = Shift.sheet(run.shift, run.desk.monster.compose, #run.crew)
		enter(run, "Reveal", 3, now)
		run.shown = true
		return "reveal"
	elseif run.phase == "Boarding" then
		if #Run.here(run) == 0 then
			finish(run, "Failed")
			return "failed"
		elseif run.mode.ballot and not run.sheet then
			assert(run.offers, "Missing Quick shift offers")
			enter(run, "Ballot", nil, now)
			return "ballot"
		elseif run.resume == "Vote" then
			enter(run, "Vote", run.rules.VoteTime, now)
			return "vote"
		elseif run.story and not run.sheet then -- the chapter is printed already
			run.sheet = run.desk.story.sheet(run.story)
			run.seed = (run.sheet :: any).seed
			enter(run, "Reveal", run.rules.RevealStep * #((run.sheet :: Sheet).lines or {}) + run.rules.RevealRest, now)
			return "reveal"
		elseif run.daily and run.desk.daily and not run.sheet then
			run.sheet = run.desk.daily(run.daily, #run.crew)
			run.seed = (run.sheet :: any).seed or run.seed
			enter(run, "Reveal", run.rules.RevealStep * #((run.sheet :: Sheet).lines or {}) + run.rules.RevealRest, now)
			return "reveal"
		elseif run.resume == "Write" or not run.sheet then
			Run.paper(run, now)
			return "write"
		end
		enter(run, "Travel", run.mode.travel or (if run.depth == 1 then run.rules.FirstTravel else run.rules.TravelTime), now)
		return "travel"
	elseif run.phase == "Ballot" then
		local best = 1
		for i = 2, 3 do
			if Run.count(run, i) > Run.count(run, best) then best = i end
		end
		local sheet = (run.offers :: { any })[best]
		run.sheet, run.offers, run.depth, run.seed = sheet, nil, sheet.depth, sheet.seed
		enter(run, "Reveal", run.mode.reveal, now)
		run.shown = true
		return "reveal"
	elseif run.phase == "Travel" then
		if not run.loaded then
			return nil
		end
		enter(run, "Contract", nil, now)
		if run.shift then Shift.open(run.shift, now) end
		return "open"
	elseif run.phase == "Vote" then
		if Run.count(run, "Deeper") <= Run.count(run, "Return") then
			finish(run, "Returned")
			return "returned"
		end
		run.depth += 1
		run.seed += 1
		Run.paper(run, now)
		return "write"
	elseif run.phase == "Write" then
		run.sheet = if run.mode.id == "Training" and run.desk.training then run.desk.training(run.words) else run.desk.compose(run.seed, run.depth, #run.crew, run.words)
		local lines = #((run.sheet :: Sheet).lines or {})
		enter(run, "Reveal", run.rules.RevealStep * lines + run.rules.RevealRest, now)
		return "reveal"
	elseif run.phase == "Excuse" then
		Run.excuse(run, false, now)
		return if run.outcome == "Returned" then "returned" else "failed"
	elseif run.phase == "Reveal" then
		enter(run, "Travel", run.mode.travel or (if run.depth == 1 then run.rules.FirstTravel else run.rules.TravelTime), now)
		return "travel"
	end
	return nil
end

return Run
