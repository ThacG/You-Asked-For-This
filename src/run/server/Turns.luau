--!strict
-- Long work in small pieces, so that no step of the server takes long: a search over half the map, or looking over all the houses.
-- The work is written as if it were done at once. Every now and then it asks whether its time is up, and then it goes on in the next step.
-- Outside of a turn nothing ever pauses, so everything still works when somebody needs the answer right away.
local Turns = {}

export type Job = { thread: thread, goal: any? } -- goal: where the search goes that is waiting right now, see Grid.path

Turns.clock = os.clock -- a test may put its own clock here

local current: Job?, ends, spare = nil, 0, 0

function Turns.new(work: () -> ()): Job
	return { thread = coroutine.create(work) }
end

-- Works on it until that time. Says whether it is done. What fails in there fails here. least: it gets so many pieces done in any case, so
-- that a slow server comes to an end too.
function Turns.go(job: Job, till: number, least: number?): boolean
	local before, beforeEnds, beforeSpare = current, ends, spare
	current, ends, spare = job, till, least or 0
	local fine, why = coroutine.resume(job.thread)
	current, ends, spare = before, beforeEnds, beforeSpare
	if not fine then
		error(why, 0)
	end
	return coroutine.status(job.thread) == "dead"
end

function Turns.stop(job: Job)
	coroutine.close(job.thread)
end

-- For the middle of long loops.
function Turns.pause()
	if spare > 0 then
		spare -= 1
		return
	end
	while current and Turns.clock() >= ends do
		coroutine.yield()
	end
end

-- Where the next search goes. Whoever waits for it can already set out.
function Turns.aim(goal: any?)
	if current then
		current.goal = goal
	end
end

return Turns
