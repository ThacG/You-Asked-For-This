--!strict
-- Pure rules for one run: who is aboard, votes, depth and how it ends. The caller supplies the clock.
-- Boarding -> Travel -> Contract -> Vote -> Offer -> Travel ... -> Ended
-- Items live in Ledger and the job itself in Contract. Nothing here knows about Roblox.
local Run = {}

export type Phase = "Boarding" | "Travel" | "Contract" | "Vote" | "Offer" | "Ended"
export type Outcome = "Returned" | "Failed" | "Closed"
export type Mate = { id: any, seat: number, here: boolean }
export type Sheet = { depth: number, pay: number, [string]: any }
export type Deal = (seed: number, depth: number, crew: number, count: number) -> { Sheet }
export type Saved = { id: string, capsule: string, crew: { any }, depth: number, damage: number, done: number, pot: number, seed: number, resume: Phase, sheet: Sheet?, offers: { Sheet }, status: string }
export type Run = {
	rules: any,
	deal: Deal,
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
	sheet: Sheet?,
	offers: { Sheet },
	loaded: boolean,
	outcome: Outcome?,
	missed: boolean,
}

local function build(rules: any, deal: Deal, saved: Saved, now: number, wait: number): Run
	local crew = {}
	for seat, id in saved.crew do
		crew[seat] = { id = id, seat = seat, here = false }
	end
	return {
		rules = rules, deal = deal, id = saved.id, capsule = saved.capsule, crew = crew,
		depth = saved.depth, damage = saved.damage, done = saved.done, pot = saved.pot, seed = saved.seed,
		phase = "Boarding", resume = saved.resume, endsAt = now + wait, settleAt = nil, votes = {},
		sheet = saved.sheet, offers = saved.offers, loaded = false, outcome = nil, missed = false,
	}
end

function Run.new(rules: any, deal: Deal, id: string, capsule: string, crew: { any }, seed: number, now: number): Run
	local first = deal(seed, 1, #crew, 1)
	local saved: Saved = { id = id, capsule = capsule, crew = crew, depth = 1, damage = 0, done = 0, pot = 0, seed = seed, resume = "Travel", sheet = first[1], offers = {}, status = "Running" }
	return build(rules, deal, saved, now, rules.BoardWait)
end

function Run.load(rules: any, deal: Deal, saved: Saved, now: number): Run
	return build(rules, deal, saved, now, rules.BoardWait)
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
	elseif resume == "Contract" then
		resume = "Travel"
	end
	return {
		id = run.id, capsule = run.capsule, crew = crew, depth = run.depth, damage = run.damage, done = run.done, pot = run.pot,
		seed = run.seed, resume = resume, sheet = run.sheet, offers = run.offers, status = run.outcome or "Running",
	}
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

local function enter(run: Run, phase: Phase, seconds: number?, now: number)
	run.phase, run.votes, run.settleAt = phase, {}, nil
	run.endsAt = if seconds then now + seconds else nil
	run.loaded = false
end

-- Returns the player's seat, or nil when they are not part of this crew.
function Run.arrive(run: Run, id: any, now: number): number?
	local mate = Run.mate(run, id)
	if not mate or run.phase == "Ended" then
		return nil
	end
	mate.here = true
	if run.phase == "Boarding" then
		run.endsAt = math.min(run.endsAt :: number, now + run.rules.BoardWait)
		if #Run.here(run) == #run.crew then
			run.endsAt = now
		end
	elseif run.phase == "Vote" or run.phase == "Offer" then
		settle(run, now)
	end
	return mate.seat
end

-- Returns true when that was the last player. The run then waits at the last safe room.
function Run.leave(run: Run, id: any, now: number): boolean
	local mate = Run.mate(run, id)
	if not mate or not mate.here or run.phase == "Ended" then
		return false
	end
	mate.here, run.votes[id] = false, nil
	if #Run.here(run) > 0 then
		if run.phase == "Vote" or run.phase == "Offer" then
			settle(run, now)
		end
		return false
	end
	local resume = Run.save(run).resume
	enter(run, "Boarding", run.rules.EmptyWait, now)
	run.resume = resume
	return true
end

function Run.canDeepen(run: Run): boolean
	return run.depth < run.rules.DepthLimit
end

function Run.vote(run: Run, id: any, choice: any, now: number): boolean
	local mate = Run.mate(run, id)
	if not mate or not mate.here then
		return false
	elseif run.phase == "Vote" then
		if choice ~= "Return" and not (choice == "Deeper" and Run.canDeepen(run)) then
			return false
		end
	elseif run.phase == "Offer" then
		if type(choice) ~= "number" or not run.offers[choice] then
			return false
		end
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

-- The map for the next contract is ready, and so is the crew. After a wait there is a moment before the doors open.
function Run.ready(run: Run, now: number?)
	run.loaded = true
	if now and run.endsAt then
		run.endsAt = math.max(run.endsAt, now + 2)
	end
end

local function finish(run: Run, outcome: Outcome)
	run.phase, run.outcome, run.endsAt, run.settleAt = "Ended", outcome, nil, nil
end

-- result: "won", "missed" (doors shut before the job was done) or "wiped". forced: the clock ran out.
-- share: how much of the pay is left, after teammates were left behind.
function Run.settleContract(run: Run, result: string, forced: boolean, now: number, share: number?): boolean
	if run.phase ~= "Contract" then
		return false
	end
	run.damage += if forced then 1 else 0
	if result == "won" then
		run.done += 1
		run.pot += math.floor((run.sheet :: Sheet).pay * (share or 1) + 0.5)
		enter(run, "Vote", run.rules.VoteTime, now)
	elseif result == "missed" then
		run.missed = true
		finish(run, "Returned")
	else
		finish(run, "Failed")
	end
	return true
end

-- Our server or Roblox is shutting down. The crew did nothing wrong, so the caller banks what they had.
function Run.close(run: Run)
	if run.phase ~= "Ended" then
		finish(run, "Closed")
	end
end

-- Call often. Returns what just happened: "travel", "open", "vote", "offer", "returned" or "failed".
function Run.tick(run: Run, now: number): string?
	local due = math.min(run.endsAt or math.huge, run.settleAt or math.huge)
	if now < due or run.phase == "Ended" then
		return nil
	elseif run.phase == "Boarding" then
		if #Run.here(run) == 0 then
			finish(run, "Failed")
			return "failed"
		elseif run.resume == "Vote" then
			enter(run, "Vote", run.rules.VoteTime, now)
			return "vote"
		elseif run.resume == "Offer" then
			enter(run, "Offer", run.rules.OfferTime, now)
			return "offer"
		end
		enter(run, "Travel", if run.depth == 1 then run.rules.FirstTravel else run.rules.TravelTime, now)
		return "travel"
	elseif run.phase == "Travel" then
		if not run.loaded then
			return nil
		end
		enter(run, "Contract", nil, now)
		return "open"
	elseif run.phase == "Vote" then
		if Run.count(run, "Deeper") <= Run.count(run, "Return") then
			finish(run, "Returned")
			return "returned"
		end
		run.depth += 1
		run.seed += 1
		run.offers = run.deal(run.seed, run.depth, #run.crew, 3)
		enter(run, "Offer", run.rules.OfferTime, now)
		return "offer"
	elseif run.phase == "Offer" then
		local best = 1 -- no votes, or a tie, picks the one listed first
		for index in run.offers do
			if Run.count(run, index) > Run.count(run, best) then
				best = index
			end
		end
		run.sheet, run.offers = run.offers[best], {}
		enter(run, "Travel", run.rules.TravelTime, now)
		return "travel"
	end
	return nil
end

return Run
