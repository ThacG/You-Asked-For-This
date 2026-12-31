--!strict
-- Keeps one broken rule from stopping the whole run. The clock, the doors and LEAVE have to work whatever else goes wrong: a rule may
-- fail, and a rule may wait for something that never comes.
local Guard = {}
local PATIENCE = 5 -- seconds before a rule that still waits is asked again
local told: { [string]: boolean } = {}
local busy: { [string]: number } = {} -- since when a rule waits for something

-- What went wrong so far, each thing once. For the tests.
Guard.Seen = {} :: { string }

local function report(text: string)
	if not told[text] then
		told[text] = true
		table.insert(Guard.Seen, text)
		task.spawn(error, text, 0) -- as a real error, so that the error report of Roblox lists it too
	end
end

local function trace(problem: any): string
	return `{problem}\n{debug.traceback(nil, 2)}`
end

-- Calls it and gives back its answer, or nil when it failed or had to wait. Nobody waits for it.
function Guard.run(name: string, act: (...any) -> ...any, ...: any): any
	local now = os.clock()
	if busy[name] and now - busy[name] < PATIENCE then
		return nil
	end
	local done, ok, answer = false, false, nil :: any
	busy[name] = now
	local thread = task.spawn(function(...)
		ok, answer = xpcall(act, trace, ...)
		done = true
		if busy[name] == now then
			busy[name] = nil
		end
		if not ok then
			report(`[{name}] {answer}`)
		end
	end, ...)
	if not done then
		report(`[{name}] waits for something\n{debug.traceback(thread)}`)
		return nil
	end
	return if ok then answer else nil
end

-- The same for something that may take its time, such as saving.
function Guard.wait(name: string, act: (...any) -> ...any, ...: any): any
	local ok, answer = xpcall(act, trace, ...)
	if not ok then
		report(`[{name}] {answer}`)
	end
	return if ok then answer else nil
end

return Guard
