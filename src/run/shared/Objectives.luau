--!strict
-- What head office wants done with the thing the crew wrote. One row for each task: its words and its numbers. How hard it is, and so what it
-- pays, is in Difficulty.
-- The rules are in Objectives/Rules on the server, and docs/plans/OBJECTIVES.md explains them.
local Toughness = require(script.Parent.Toughness)

local Objectives = {}

export type Row = {
	lead: string, -- on the paper, in front of the thing
	some: boolean?, -- takes "a" or "an" on the paper
	verb: string, -- in front of its name under the clock
	line: string, -- one line under the clock, and on the paper
	hint: string?, -- the same line while you carry something for it
	last: string?, -- and when only the last step is left
	title: string, body: string, -- the note when it is done
	ends: string, -- Carry: the thing has to be carried home. Home: the crew only has to get back
	need: { number }, -- how many alone at depth 1, how many more for a crew of 3 or 4, one more after this many depths, and the most
	bag: string?, -- what is carried around for it
	room: number?, -- how many of those one person can take
	big: boolean?, -- it fills both arms
	live: boolean?, -- the thing walks around with its own head
	gone: boolean?, -- the thing itself is not there yet
	quiet: boolean?, -- no marker shows the way
	unit: string?, -- after the number
}

Objectives.Order = { "Catch", "Photo", "Escort", "Feed", "Collect", "Assemble", "Deliver", "Guard", "Wake", "Swap", "Find", "Pinata", "Rainbow" }
Objectives.List = {
	Catch = {
		lead = "CATCH", some = true, verb = "CATCH THE", line = "Net it, tire it out, then grab it.", title = "CAUGHT", body = "Carry it to the capsule. It will not shut up.",
		ends = "Carry", need = { 1, 0, 99, 1 }, live = true, quiet = true,
	},
	Photo = {
		lead = "PHOTOGRAPH", some = true, verb = "PHOTOGRAPH THE", line = "Camera in hand. A new pose each time.", title = "LOVELY PICTURES", body = "Marketing is happy. Back to the capsule.",
		ends = "Home", need = { 3, 0, 4, 5 }, live = true,
	},
	Escort = {
		lead = "RESCUE", some = true, verb = "RESCUE THE", line = "Whistle and it follows. For a while.", title = "SAFE AND SOUND", body = "It is aboard and already complaining.",
		ends = "Home", need = { 1, 0, 99, 1 },
	},
	Feed = {
		lead = "FEED", some = true, verb = "FEED THE", line = "Its snacks! The lunchbox holds three.", hint = "Bring it over. Everybody smells it.", title = "FULL AND HAPPY", body = "It burped. That counts. Back to the capsule.",
		ends = "Home", need = { 3, 1, 4, 5 }, bag = "Snack", room = 2,
	},
	Collect = {
		lead = "ROUND UP EVERY", verb = "ROUND UP EVERY", line = "It multiplied. Sneak, basket ready.", hint = "Bring the small ones aboard.", title = "ALL ACCOUNTED FOR", body = "Nobody ask how this happened.",
		ends = "Home", need = { 4, 2, 3, 9 }, bag = "Copy", room = 3, gone = true,
	},
	Assemble = {
		lead = "ASSEMBLE", some = true, verb = "ASSEMBLE THE", line = "Carry every box to the workbench.", hint = "Bring it to the workbench.", last = "Build it. Loud, but the wrench helps.", title = "SOME PARTS LEFT OVER", body = "Probably fine. Carry it to the capsule.",
		ends = "Carry", need = { 3, 1, 4, 5 }, bag = "Box", room = 1, big = true, gone = true,
	},
	Deliver = {
		lead = "DELIVER TO", some = true, verb = "DELIVER TO THE", line = "Fetch the parcel in the capsule.", hint = "It hums. The cosy keeps it quiet.", title = "SIGNED", body = "Nobody asks what was in it. Back to the capsule.",
		ends = "Home", need = { 1, 1, 4, 3 }, bag = "Parcel", room = 1, big = true,
	},
	Guard = {
		lead = "GUARD", some = true, verb = "GUARD THE", line = "Stay close. Honk at whatever comes.", title = "SHIFT COMPLETE", body = "It finished its work. That makes one of us.",
		ends = "Home", need = { 40, 0, 1, 70 }, unit = "s",
	},
	Wake = {
		lead = "WAKE UP", some = true, verb = "WAKE UP THE", line = "Wind the alarm clocks. All are loud.", title = "GOOD MORNING", body = "It is awake and grumpy. Carry it home.",
		ends = "Carry", need = { 3, 0, 5, 4 },
	},
	Swap = {
		lead = "REPLACE", some = true, verb = "REPLACE THE", line = "Fetch the cardboard in the capsule.", hint = "Swap them while no monster looks.", title = "PERFECT COPY", body = "Carry the real one home before they notice.",
		ends = "Carry", need = { 1, 0, 99, 1 }, bag = "Copy", room = 1, big = true,
	},
	Find = {
		lead = "FIND THE REAL", verb = "FIND THE REAL", line = "The detector beeps near the real one.", title = "THE REAL ONE", body = "It has the receipt. Carry it to the capsule.",
		ends = "Carry", need = { 4, 0, 2, 7 }, gone = true,
	},
	Pinata = {
		lead = "THROW A PARTY FOR", some = true, verb = "PARTY FOR THE", line = "Stick, bonk, sweets. In that order.", title = "SWEET VICTORY", body = "Every sweet counted. Back to the capsule.",
		ends = "Home", need = { 8, 4, 4, 14 },
	},
	Rainbow = {
		lead = "MAKE A RAINBOW FOR", some = true, verb = "RAINBOW FOR THE", line = "Light both ends at once. Bring glass.", title = "LOVELY COLOURS", body = "Head office has a new logo. Go home.",
		ends = "Home", need = { 1, 0, 5, 2 },
	},
} :: { [string]: Row }

-- Names on the labels of what stands around for a task.
Objectives.Labels = { Snack = "FAVOURITE SNACK", Copy = "SMALL ONE", Box = "BOX", Bench = "WORKBENCH", Parcel = "PARCEL", Desk = "SIGN HERE", Clock = "ALARM CLOCK", Stand = "CARDBOARD COPY", Look = "REAL OR FAKE?", Walker = "SAY HELLO", Mouth = "HUNGRY", Post = "AT WORK", Target = "PICK IT UP", Ball = "KICK IT HOME", Model = "SEEN HERE", Pinata = "PINATA", Sweet = "SWEET", End = "RAINBOW END" } :: { [string]: string }
-- What a prompt says you do.
Objectives.Acts = { Snack = "Take", Copy = "Scoop up", Box = "Lift", Bench = "Build", Parcel = "Lift", Desk = "Get a signature", Clock = "Ring", Stand = "Lift", Look = "Check", Walker = "Come along!", Mouth = "Feed", Swap = "Swap", Pinata = "Bonk", Sweet = "Pick up", End = "Light it" } :: { [string]: string }

function Objectives.row(id: string?): Row
	return Objectives.List[id or "Catch"] or Objectives.List.Catch
end

-- What a contract is about in one line: CATCH THE CHICKEN.
function Objectives.title(id: string?, thing: string): string
	return `{Objectives.row(id).verb} {thing}`
end

-- How much of it there is to do. extra: what a hard thing adds, see Toughness. Guarding takes longer instead, and waking holds longer.
function Objectives.need(id: string, crew: number, depth: number, extra: number?): number
	local need = Objectives.row(id).need
	local more = math.max(0, depth - 1) // need[3]
	local hard = if id == "Wake" then 0 else (extra or 0) * (if id == "Guard" then Toughness.Longer else 1)
	return math.min(need[4], need[1] + (if crew >= 3 then need[2] else 0) + more * (if id == "Guard" then 5 else 1) + hard)
end

-- A run takes one seed higher for each depth, so both together always lead back to where it began. Every task has its turn before one
-- comes again, and the last of one round is never the first of the next.
function Objectives.pick(seed: number, depth: number): string
	local base, count = seed - depth, #Objectives.Order
	local function round(number: number): { string }
		local list = table.clone(Objectives.Order)
		Random.new(base * 37 + number * 101 + 11):Shuffle(list)
		return list
	end
	local at = math.max(0, depth - 1)
	local number, place = at // count, at % count + 1
	local list = round(number)
	if number > 0 and place <= 2 then
		local before = round(number - 1)
		if before[count] == list[1] then
			list[1], list[2] = list[2], list[1]
		end
	end
	return list[place]
end

-- The live game leaves out tasks whose models are not ready, see Unfinished.
function Objectives.hold(ids: { string })
	for i = #Objectives.Order, 1, -1 do
		if table.find(ids, Objectives.Order[i]) then
			table.remove(Objectives.Order, i)
		end
	end
end

return Objectives
