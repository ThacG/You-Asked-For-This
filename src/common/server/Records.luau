--!strict
-- The saved state of every run, under its run ID. The lobby writes a ticket, the run server writes everything after that.
-- Status: Running, Waiting (nobody aboard but a mate is still on the way in, until waitUntil), then finally Returned, Failed or Closed
-- with the pay per player. When the last player leaves, the run is Failed at once: there is no way back into an empty run.
local Vault = require(script.Parent.Vault)

local Records = {}

export type Pay = { [string]: number } -- user ID as text -> money
export type Goods = { [string]: { { k: string, v: number, m: { string }? } } } -- user ID as text -> what they take home to sell
export type Record = {
	run: any, items: { any }, status: string, at: number, waitUntil: number?, pay: Pay?,
	ifCrashed: Pay?, -- owed when the server dies or nobody comes back in time: everything from the last safe room
	goods: Goods?, -- goes with pay
	crashGoods: Goods?, -- goes with ifCrashed
	tally: any?, -- what everybody did so far, see Tally in the run
	gear: any?, -- uses that count for the whole run, and the copies they found, see GearService.Save
	career: { [string]: any }?, -- what the profiles get, by user ID as text. Goes with pay.
	crashCareer: { [string]: any }?, -- goes with ifCrashed
	server: string?, -- the private server it is played on, when that is not the one with its own ID: the crew went for another run there
	next: string?, -- the run that is played on this server now, see Records.follow
}

Records.Store = Vault.open("Runs") :: Vault.Store

local FINAL = { Returned = true, Failed = true, Closed = true }
local SILENT = 180 -- a running server saves far more often than this, so a longer silence means it crashed

function Records.isFinal(record: Record): boolean
	return FINAL[record.status] == true
end

function Records.read(runId: string): Record?
	return Records.Store.read(runId)
end

-- A ticket: which capsule, who sits where, and the number all its contracts are dealt from. The run server makes the run out of it.
-- daily: the day, for a contract of the day. The run server checks it and works the contract out itself.
-- server: for a run on a server that is there already.
function Records.open(runId: string, capsule: string, crew: { number }, seed: number, now: number, daily: number?, server: string?, mode: string?, story: any?) -- story: the chapter and its checkpoint, { n, k }
	local ticket: Record = { run = { fresh = true, capsule = capsule, crew = crew, seed = seed, daily = daily, mode = mode or "Endless", story = story }, items = {}, status = "Running", at = now, server = server }
	Records.Store.change(runId, function(old)
		return if old then nil else ticket
	end, crew)
end

-- The server of this first run plays another one now. Should it stop and start again, it finds the way from here.
function Records.follow(first: string, runId: string)
	Records.Store.change(first, function(old)
		if not old then
			return nil
		end
		old.next = runId
		return old
	end)
end

-- Nobody ever left the lobby.
function Records.cancel(runId: string)
	Records.Store.change(runId, function(old)
		if not old or not old.run.fresh or Records.isFinal(old) then
			return nil
		end
		old.status, old.pay = "Closed", {}
		return old
	end)
end

-- A finished run is never opened again, not even by a server that wakes up late.
function Records.save(runId: string, record: Record): boolean
	local written = false
	Records.Store.change(runId, function(old)
		if old and Records.isFinal(old) then
			return nil
		end
		written = true
		return record
	end, record.run.crew)
	return written
end

function Records.beat(runId: string, now: number)
	Records.Store.change(runId, function(old)
		if not old or Records.isFinal(old) then
			return nil
		end
		old.at = now
		return old
	end)
end

-- What a run found by the lobby means for its crew: "play" (can be rejoined), "pay" (finished), "expired" or "crashed".
function Records.judge(record: Record, now: number): string
	if Records.isFinal(record) then
		return "pay"
	elseif record.status == "Waiting" then
		return if now < (record.waitUntil or 0) then "play" else "expired"
	end
	return if now - record.at <= SILENT then "play" else "crashed"
end

-- What one player gets out of a finished run: money, and goods for their stash.
function Records.owed(record: Record?, userId: number): (number, { { k: string, v: number, m: { string }? } })
	local id = tostring(userId)
	return if record and record.pay then record.pay[id] or 0 else 0, if record and record.goods then record.goods[id] or {} else {}
end

-- Closes a run nobody can finish any more and says what is owed. Returns the verdict and the record as it is now.
function Records.settle(runId: string, now: number): (string, Record?)
	local verdict, record = "gone", nil
	Records.Store.change(runId, function(old)
		record = old
		if not old then
			return nil
		end
		verdict = Records.judge(old, now)
		if verdict == "expired" then
			old.status, old.pay, old.goods = "Failed", old.ifCrashed or {}, old.crashGoods
			old.career = old.crashCareer
			return old
		elseif verdict == "crashed" then
			old.status, old.pay, old.goods = "Closed", old.ifCrashed or {}, old.crashGoods
			old.career = old.crashCareer
			return old
		end
		return nil
	end)
	return verdict, record
end

return Records
