--!strict
-- The end of a run for one player: statistics, pay and leaderboards. The run server calls it when a run is over, the lobby calls it for
-- everybody whose run ended without an answer. Both may do it, every part counts once per run.
local Bank = require(script.Parent.Bank)
local Boards = require(script.Parent.Boards)
local Profile = require(script.Parent.Profile)
local Records = require(script.Parent.Records)

local Ending = {}

-- What a finished run says about one player. nil when nobody ever flew. A depth counts once its contract is done.
function Ending.summary(record: Records.Record?, total: number, goods: Bank.Goods?, userId: number?): Profile.Summary?
	local run = record and record.run
	if not record or not run or run.fresh or type(run.depth) ~= "number" then
		return nil
	end
	local won = record.status == "Returned"
	local value, find = total, (run.finds or {})[tostring(userId)] or 0 -- found is found, also when it never got home
	for _, thing in goods or {} do
		value += thing.v
		find = math.max(find, thing.v)
	end
	return {
		depth = math.max(run.done or 0, if won then run.depth else run.depth - 1), contracts = run.done or 0, objectives = run.objectives or run.done or 0, value = value, won = won,
		find = find,
	}
end

-- Yields. Returns whether they were paid just now, false when they had been paid before.
-- The statistics go first: as long as the pay is open, the lobby looks at this run again, so nothing is forgotten. When they cannot be
-- saved this raises an error and the lobby is the second chance. There, anyway = true pays without them, because money comes first.
function Ending.settle(userId: number, runId: string, total: number, goods: Bank.Goods?, summary: Profile.Summary?, anyway: boolean?): boolean
	local profile
	if summary then
		local ok, result = pcall(function()
			return (select(2, Profile.finish(userId, runId, summary)))
		end)
		if ok then
			profile = result
		elseif anyway then
			warn("[Ending] the statistics of", userId, "are lost for this run:", result)
		else
			error(result, 0)
		end
	end
	local paid = Bank.pay(userId, runId, total, goods)
	if profile then
		task.spawn(pcall, function()
			Boards.post(userId, profile.stats, Profile.purse(profile, Bank.read(userId).coins), profile.posted)
		end)
	end
	return paid
end

return Ending
