--!strict
-- The training: one real contract for somebody new, about two minutes long, in place of the old lesson. Pure rules: which words it takes,
-- what its contract looks like, and when which hint comes. TrainingService looks at the game and shows what this file decides.
--
-- Nobody has to follow the hints. A hint waits for a moment, and it never comes when the thing is done by then. Whoever is stuck gets it
-- again, with a marker. Everything may be done in any order, and the one thing that ends the training is what ends every contract: LEAVE.
local Difficulty = require(script.Parent.Difficulty)
local Tricks = require(script.Parent.Tricks)

local Training = {}

export type Step = "Form" | "Grab" | "Home" | "Hide" | "Catch" | "Leave"
export type Hint = { title: string, line: string, wait: number } -- wait: seconds of being at it until the hint comes
export type Look = { -- what the game looks like right now
	target: string, -- "Loose", "Floor", "Carried" or "Aboard", see ContractService.Target
	holds: boolean, -- something in their pockets
	inside: boolean, sneaks: boolean, down: boolean,
	near: number?, -- how far the monster is
}
export type State = {
	at: { [Step]: number }, -- how long they have been at each of them
	shown: { [Step]: number }, done: { [Step]: boolean },
	step: Step?, time: number, metAt: number?, quiet: number, downs: number,
}
export type Event = { kind: "Hint" | "Monster" | "Nudge", step: Step? }

-- Every hint there is. At most eight words, title and line together.
Training.Hints = {
	Form = { title = "", line = "Any words will do. Hand it in!", wait = 14 }, -- the boss says this one, because the form covers the rest
	Grab = { title = "GRAB SOMETHING", line = "Everything here has a price.", wait = 5 },
	Home = { title = "BRING IT HOME", line = "Put it in the capsule.", wait = 4 },
	Hide = { title = "SNEAK AWAY", line = "It hears every step.", wait = 0.4 },
	Catch = { title = "CATCH THE %s", line = "Sneak up from behind.", wait = 6 },
	Leave = { title = "PRESS LEAVE", line = "The green button.", wait = 2.5 },
} :: { [Step]: Hint }
Training.Hello = "Fill in the form. You get what you write!" -- the one line of the boss
Training.Again = 22 -- seconds until a hint comes again, with its marker
Training.Marks = { Grab = "LOOT", Home = "CAPSULE", Hide = "CAPSULE", Catch = "TARGET", Leave = "CAPSULE" } :: { [string]: string }
-- Being caught costs nothing. One of these instead, in turn.
Training.Jokes = {
	{ "FREE SAMPLE", "A real one costs you loot." },
	{ "IT LIKES YOU", "Too much. Up you get." },
	{ "IT NEEDS A BREAK", "So do you." }, -- and then it is gone
}
Training.Patience = 3 -- caught this often, and the monster goes home
Training.Down = 3 -- seconds until they stand in the capsule again

Training.Seconds = 240 -- on the clock. It gets more before it could run out
Training.Spare, Training.More = 50, 60
Training.Write = 45 -- seconds for the form
Training.Load = 90 -- and for loading the place before it, at most
Training.Late = 40 -- the monster comes after this at the latest
Training.Lonely = 20 -- and when it has not found anybody by then, it is told where to look
Training.Fear = { { 0, 0.55 }, { 20, 0.3 }, { 45, 0 } } -- how wary the target is, after so many seconds of trying to catch it

-- The words ----------------------------------------------------------------------------------------------------------------------------------
Training.Blanks = { "Target", "Place", "Monster" }
Training.Suggest = { Target = "CHICKEN", Place = "SCHOOL", Monster = "ZOMBIE" } :: { [string]: string } -- stands in the form already
Training.Ids = { Target = "Chicken", Place = "School", Monster = "Zombie" } :: { [string]: string }
Training.Places = { School = 7, Supermarket = 3, Hospital = 5 } :: { [string]: number } -- and the seed of its map, see tests/training.luau
-- What needs a lesson of its own: it rolls, drives, hatches or has to be led.
local AWKWARD = { Ball = true, Follow = true, Race = true, Trust = true, Shell = true, Podium = true, Slow = true, Cross = true, Key = true, Lifts = true } :: { [string]: boolean }

function Training.takes(blank: string, id: any): boolean
	if blank == "Place" then
		return Training.Places[id] ~= nil
	elseif blank == "Monster" then
		return id == Training.Ids.Monster -- the one that sneaking really helps against, and that nobody has to outrun
	end
	local row = Tricks.List[id]
	return blank == "Target" and row ~= nil and not AWKWARD[row.trick] and (Difficulty.List.Target[id] or 10) <= 5
end

local SAYS = {
	Target = "That one is for real employees. Take this.",
	Place = "Too far for a first day.",
	Monster = "On holiday. Its cousin comes instead.",
} :: { [string]: string }

-- Their words, with ours where the training cannot do theirs. The second result: the blanks that were changed.
function Training.words(words: { [string]: any }): ({ [string]: any }, { [string]: string })
	local out, swapped = {}, {}
	for _, blank in Training.Blanks do
		local wrote = words[blank]
		if wrote and Training.takes(blank, wrote.id) then
			out[blank] = { word = wrote.word, id = wrote.id, by = wrote.by, near = wrote.near, size = if blank == "Monster" then "Usual" else nil }
		else
			out[blank] = { word = if wrote then wrote.word else string.lower(Training.Suggest[blank]), id = Training.Ids[blank], by = wrote and wrote.by, size = if blank == "Monster" then "Usual" else nil }
			swapped[blank] = if wrote then SAYS[blank] else nil
		end
	end
	out.Twist = { word = "birthday", id = "Birthday" } -- taken off again below
	return out, swapped
end

-- The contract. compose: the desk every contract comes from, see Desk. pay: what the company pays for the first day.
function Training.sheet(compose: (number, number, number, any, string) -> any, words: { [string]: any }, pay: number): any
	local good, swapped = Training.words(words)
	local sheet = compose(Training.Places[good.Place.id], 1, 1, good, "Catch")
	local lines = {}
	for _, line in sheet.lines do
		if table.find(Training.Blanks, line.blank) then
			line.swap, line.say = if swapped[line.blank] then true else nil, swapped[line.blank]
			table.insert(lines, line)
		end
	end
	sheet.lines, sheet.twists, sheet.company, sheet.threats, sheet.training = lines, {}, {}, 0, true
	sheet.monster = { id = Training.Ids.Monster, form = "Whole", scale = 1, size = "Usual" }
	sheet.seconds, sheet.quickTime = Training.Seconds, Training.Seconds
	sheet.hard, sheet.pay = 1, pay
	return sheet
end

-- The hints ------------------------------------------------------------------------------------------------------------------------------------
function Training.new(): State
	return { at = {}, shown = {}, done = {}, step = nil, time = 0, metAt = nil, quiet = 0, downs = 0 }
end

-- What they would have to do next.
function Training.next(state: State, look: Look): Step?
	if look.down then
		return nil
	elseif look.target == "Aboard" then
		return "Leave"
	elseif not state.done.Hide and look.near and look.near < 42 and not look.inside then
		return "Hide"
	elseif look.target == "Carried" or (look.holds and not state.done.Home) then
		return "Home"
	elseif not state.done.Grab then
		return "Grab"
	end
	return "Catch"
end

-- The same for the form, which is open before there is anything to look at.
function Training.form(state: State, dt: number, sent: boolean): { Event }
	return if sent then {} else Training.wait(state, "Form", dt)
end

function Training.wait(state: State, step: Step, dt: number): { Event }
	local time = (state.at[step] or 0) + dt
	state.at[step] = time
	local shown = state.shown[step] or 0
	if time >= Training.Hints[step].wait + shown * Training.Again then
		state.shown[step] = shown + 1
		return { { kind = "Hint", step = step } }
	end
	return {}
end

-- Ten times a second while the doors are open.
function Training.step(state: State, dt: number, look: Look): { Event }
	local events: { Event } = {}
	state.time += dt
	if look.target ~= "Loose" then -- whoever has caught it knows how loot works
		state.done.Grab = true
	end
	if look.holds then
		state.done.Grab = true
		if look.inside and not state.done.Home then
			state.done.Home, state.at.Home = true, 0 -- the way home with the target counts anew
		end
	end
	if not state.metAt and (state.done.Home or look.target ~= "Loose" or state.time >= Training.Late) then
		state.metAt = state.time
		table.insert(events, { kind = "Monster" })
	end
	if look.near and look.near < 42 and not look.inside and not look.down then
		state.quiet += if look.sneaks then dt else 0
		state.done.Hide = state.done.Hide or state.quiet >= 2 or (state.at.Hide or 0) >= 14
		state.shown.Hide = state.shown.Hide or (if look.sneaks then 1 else 0)
		state.metAt = math.huge -- it has found somebody
	elseif state.metAt and state.time - state.metAt >= Training.Lonely and not look.inside then
		state.metAt = state.time
		table.insert(events, { kind = "Nudge" })
	end
	local step = Training.next(state, look)
	state.step = step
	if step then
		for _, event in Training.wait(state, step, dt) do
			table.insert(events, event)
		end
	end
	return events
end

-- Is there a marker for what they are at? Only once the hint came twice.
function Training.marked(state: State): boolean
	return state.step ~= nil and (state.shown[state.step] or 0) >= 2
end

-- The monster had them. Gives the joke, and whether it goes home now.
function Training.caught(state: State): ({ string }, boolean)
	state.downs += 1
	state.done.Hide = true
	return Training.Jokes[math.min(state.downs, #Training.Jokes)], state.downs >= Training.Patience
end

-- How wary the target is by now.
function Training.fear(state: State): number
	local of = Training.Fear[1][2]
	for _, row in Training.Fear do
		of = if (state.at.Catch or 0) >= row[1] then row[2] else of
	end
	return of
end

-- A word for the dice that the training can deliver. before: what stands there now.
function Training.dice(blank: string, things: { any }, random: Random, before: string): string
	local list = {}
	for _, thing in things do
		if Training.takes(blank, thing.id) then
			for _, word in thing.words do
				if string.lower(before) ~= word then
					table.insert(list, word)
				end
			end
		end
	end
	return if #list > 0 then list[random:NextInteger(1, #list)] else before
end

-- Is this the place of the training? There every run is one. It has a mark that the capsule run has not, see tutorial.project.json.
function Training.here(): boolean
	return game:GetService("ReplicatedStorage"):FindFirstChild("Tutorial") ~= nil
end

return Training
