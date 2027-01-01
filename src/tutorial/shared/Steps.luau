--!strict
-- The lesson itself: what is learned in which room, in which order, and what is allowed when. Pure rules without any Roblox parts.
-- The server keeps one State for each player and is the only one who changes it. The words are in Common.TutorialText.
local Steps = {}

export type Mug = "Shelf" | "Hand" | "Pocket" | "Floor"
export type Hen = "Yard" | "Arms" | "Home"
export type State = {
	room: number, task: number, -- where they are in Rooms
	mug: Mug, hen: Hen, word: string?, about: string?, -- their word, and what the boss thinks of it, see Word in TutorialText
	ends: number?, extra: number, -- when the capsule leaves, and how often the boss has found another minute
	bumps: number, over: boolean,
}
export type Result = { done: string?, room: number?, why: string? } -- a finished task, a finished room, or why it did not work, see Notices

Steps.Rooms = {
	{ id = "Reception", tasks = { "Walk", "Look", "Bell" } },
	{ id = "Books", tasks = { "Jump", "Sprint" } },
	{ id = "Shop", tasks = { "Take", "Pocket", "Draw", "Drop", "Counter", "Write" } },
	{ id = "Dino", tasks = { "Sneak", "Pass" } },
	{ id = "Yard", tasks = { "Catch" } },
	{ id = "Capsule", tasks = { "Carry", "Home", "Choose" } },
} :: { { id: string, tasks: { string } } }

Steps.Clock = { First = 90, More = 60 } -- seconds. It can never fail anybody
Steps.Need = { Walk = 12, Sprint = 0.7, Sneak = 0.8 } -- studs, and seconds in motion
Steps.Tired = 3 -- after so many bumps the toy gets slow

-- finished: how many rooms they have done before. The things they had by then come along.
function Steps.begin(finished: number?, now: number): State
	local done = finished or 0
	local room = if done == done then math.clamp(math.floor(done), 0, #Steps.Rooms - 1) + 1 else 1
	return {
		room = room, task = 1, mug = if room > 3 then "Pocket" else "Shelf", hen = if room > 5 then "Arms" else "Yard",
		word = if room > 3 then "CHICKEN" else nil, about = nil, ends = if room > 5 then now + Steps.Clock.First else nil, extra = 0, bumps = 0, over = false,
	}
end

function Steps.task(state: State): string?
	return if state.over then nil else Steps.Rooms[state.room].tasks[state.task]
end

local function finish(state: State): Result
	local room = Steps.Rooms[state.room]
	local result: Result = { done = room.tasks[state.task] }
	if state.task < #room.tasks then
		state.task += 1
		return result
	end
	result.room = state.room
	if state.room < #Steps.Rooms then
		state.room, state.task = state.room + 1, 1
	else
		state.over = true
	end
	return result
end

-- Something was reached that only needs doing: Walk, Look, Jump, Sprint, Sneak, Pass and Carry. nil when it is not its turn.
local FREE = { Walk = true, Look = true, Jump = true, Sprint = true, Sneak = true, Pass = true, Carry = true } :: { [string]: boolean }
function Steps.reach(state: State, task: string): Result?
	return if FREE[task] and Steps.task(state) == task then finish(state) else nil
end

-- The one thing in the world that can be used right now: Bell, Mug, Counter, Hen or Pad.
function Steps.usable(state: State): string?
	local task = Steps.task(state)
	if task == "Bell" then
		return "Bell"
	elseif task == "Take" or (task == "Counter" and state.mug == "Floor") then
		return "Mug"
	elseif task == "Counter" and state.mug == "Hand" then
		return "Counter"
	elseif task == "Catch" then
		return "Hen"
	elseif task == "Home" then
		return "Pad"
	end
	return nil
end

function Steps.use(state: State, thing: string, now: number): Result?
	if Steps.usable(state) ~= thing then
		return nil
	elseif thing == "Mug" then
		state.mug = "Hand"
		return if Steps.task(state) == "Take" then finish(state) else {}
	elseif thing == "Counter" then
		state.mug = "Pocket" -- paid for, and back it goes
	elseif thing == "Hen" then
		state.hen, state.ends = "Arms", now + Steps.Clock.First
		state.mug = "Pocket"
	elseif thing == "Pad" then
		state.hen, state.ends = "Home", nil
	end
	return finish(state)
end

-- The key of the pocket: puts the mug away or takes it out.
function Steps.slot(state: State): Result
	if state.over or state.mug == "Shelf" or state.mug == "Floor" then
		return {}
	elseif state.hen == "Arms" then
		return { why = "Hands" }
	end
	local task = Steps.task(state)
	state.mug = if state.mug == "Hand" then "Pocket" else "Hand"
	return if (task == "Pocket" and state.mug == "Pocket") or (task == "Draw" and state.mug == "Hand") then finish(state) else {}
end

function Steps.drop(state: State): Result
	local task = Steps.task(state)
	if state.hen == "Arms" then
		return { why = "Hands" }
	elseif state.mug ~= "Hand" then
		return { why = "NoHand" }
	elseif task == "Drop" then
		state.mug = "Floor"
		return finish(state)
	elseif task == "Counter" then
		state.mug = "Floor"
		return {}
	end
	return { why = if state.room > 3 or task == "Write" then "Keep" else "Later" }
end

-- word: as it may be printed. about: Chicken, Known, New or Refused.
function Steps.write(state: State, word: string, about: string): Result?
	if Steps.task(state) ~= "Write" then
		return nil
	end
	state.word, state.about = word, about
	return finish(state)
end

function Steps.choose(state: State, what: string): Result?
	return if Steps.task(state) == "Choose" and what == "Home" then finish(state) else nil
end

-- Returns true when the time was up and the boss has found some more.
function Steps.tick(state: State, now: number): boolean
	if state.over or not state.ends or now < state.ends then
		return false
	end
	state.ends, state.extra = now + Steps.Clock.More, state.extra + 1
	return true
end

-- Which hint is right: the name of a task, or one of First in TutorialText.
function Steps.hint(state: State): string?
	local task = Steps.task(state)
	if (task == "Drop" or task == "Counter") and state.mug == "Pocket" then
		return "MugPocket"
	elseif task == "Counter" and state.mug == "Hand" then
		return "CounterHand"
	end
	return task
end

-- What the arrow points at: the name of a place in Course, or Mug and Hen, which move.
function Steps.target(state: State): string?
	local task = Steps.task(state)
	return Steps.usable(state) or (if task == "Walk" then "Carpet" elseif task == "Jump" then "BooksEnd" elseif task == "Sprint" then "BooksDoor" elseif task == "Pass" then "DinoFlag" elseif task == "Carry" then "Pad" else nil)
end

return Steps
