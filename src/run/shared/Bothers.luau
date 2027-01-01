--!strict
-- The rules of four problems that come from the office itself: snow, the loudspeaker, the quiz and the meeting. Pure, the caller supplies
-- the time. BotherService does them, BotherController shows them, the questions are in Quiz.
local Bothers = {}

-- grows: seconds until it is deeper. most: how often. slower: pace lost each time. cell: studs. treads: pairs of feet that make a path.
-- paths: how many spots of it stay, then the oldest snow over. makes: seconds crouched still for a ball. far, view: how it is thrown.
-- shakes: seconds a monster that was hit does nothing. fed: and how long it is not impressed by another one.
Bothers.Snow = { grows = 20, most = 7, slower = 0.05, cell = 5, treads = 2, paths = 260, makes = 0.9, still = 1.5, far = 45, view = 0.9, shakes = 2, fed = 7, again = 1 }

-- horns: how many hang about. loud: every hunter hears it.
Bothers.Loud = { horns = 3, loud = 2000, reach = 9, moves = 2 }

-- steps: studs to one side that count. room: studs that have to be free there. more: seconds for a right answer. loud: the buzzer.
Bothers.Quiz = { steps = 2, room = 3.2, more = 15, loud = 150 }

-- first, every: seconds. rings: how many, ring: seconds between two, loud: how far each one is heard. connects: seconds of standing still that
-- pick it up. still: speed that counts as standing. says: how many times Mm-hm. gap: seconds between two cues. window: seconds to answer,
-- late: and a little for a slow line. strikes: what the boss puts up with. waits: hunters this close wait politely. angry, all: how loud it is
-- when the boss has had enough, and when everybody's phone rings.
Bothers.Call = { first = 16, every = 45, rings = 4, ring = 2, loud = { 40, 70, 100, 130 }, connects = 0.5, still = 1.5, says = 3, gap = { 1.6, 2.8 }, window = 1.9, late = 0.35, strikes = 3, waits = 60, angry = 130, all = 60, buzz = 3 }

-- Snow ---------------------------------------------------------------------------------------------------------------------------------
export type Snow = { cells: { [string]: number }, order: { string }, at: { [any]: string }, changed: boolean }

function Bothers.snow(): Snow
	return { cells = {}, order = {}, at = {}, changed = false }
end

function Bothers.deep(since: number): number
	return math.clamp(math.floor(since / Bothers.Snow.grows), 0, Bothers.Snow.most)
end

function Bothers.cell(x: number, z: number): string
	return `{math.floor(x / Bothers.Snow.cell)},{math.floor(z / Bothers.Snow.cell)}`
end

function Bothers.trodden(snow: Snow, x: number, z: number): boolean
	return (snow.cells[Bothers.cell(x, z)] or 0) >= Bothers.Snow.treads
end

-- Somebody walks here, a person or a monster. Standing about makes no path, coming through does.
function Bothers.tread(snow: Snow, who: any, x: number, z: number)
	local key = Bothers.cell(x, z)
	if snow.at[who] == key then
		return
	end
	snow.at[who] = key
	local count = (snow.cells[key] or 0) + 1
	snow.cells[key] = math.min(count, Bothers.Snow.treads)
	if count == Bothers.Snow.treads then
		table.insert(snow.order, key)
		snow.changed = true
		if #snow.order > Bothers.Snow.paths then
			snow.cells[table.remove(snow.order, 1) :: string] = nil
		end
	end
end

-- Share of the usual pace at this spot.
function Bothers.pace(snow: Snow, deep: number, x: number, z: number): number
	return if Bothers.trodden(snow, x, z) then 1 else 1 - Bothers.Snow.slower * deep
end

-- Who or what a ball hits: the one closest to the middle of where they look.
function Bothers.aim(from: { x: number, z: number }, lookX: number, lookZ: number, things: { any }): any?
	local long = math.sqrt(lookX * lookX + lookZ * lookZ)
	local best, most = nil, -math.huge
	for _, thing in if long > 0.1 then things else {} do
		local dx, dz = thing.x - from.x, thing.z - from.z
		local far = math.sqrt(dx * dx + dz * dz)
		local straight = (dx * lookX + dz * lookZ) / math.max(far, 0.1) / long
		if far > 0.5 and far <= Bothers.Snow.far and straight >= Bothers.Snow.view and straight - far / 400 > most then
			best, most = thing, straight - far / 400
		end
	end
	return best
end

-- The loudspeaker ------------------------------------------------------------------------------------------------------------------------
export type Box = { left: number, right: number, near: number, far: number }

-- Away from the capsule is north.
function Bothers.area(box: Box, x: number, z: number): string
	local across, along = (x - (box.left + box.right) / 2) / math.max(1, box.right - box.left), (z - (box.near + box.far) / 2) / math.max(1, box.far - box.near)
	if math.max(math.abs(across), math.abs(along)) < 0.14 then
		return "Middle"
	elseif math.abs(across) > math.abs(along) then
		return if across > 0 then "East" else "West"
	end
	return if along > 0 then "North" else "South"
end

-- The same spot, seen from the other side.
function Bothers.mirror(box: Box, x: number, z: number): (number, number)
	return box.left + box.right - x, box.near + box.far - z
end

-- What there is to say about somebody. Nil: they stand still and hold nothing, and nobody mentions that.
function Bothers.doing(one: { carrying: string?, holding: string?, speed: number, sneaks: boolean? }): (string?, string?)
	if one.carrying then
		return "Carry", one.carrying
	elseif one.holding then
		return "Hold", one.holding
	elseif one.speed > 18 then
		return "Run", nil
	elseif one.speed > Bothers.Loud.moves then
		return if one.sneaks then "Sneak" else "Walk", nil
	end
	return nil, nil
end

-- "a lamp", "an egg", "some socks".
function Bothers.some(name: string): string
	local low = string.lower(name)
	if low:sub(-1) == "s" and low:sub(-2) ~= "ss" then
		return `some {low}`
	end
	return (if low:match("^[aeiou]") then "an " else "a ") .. low
end

-- The quiz -------------------------------------------------------------------------------------------------------------------------------
-- sides: how far each of them has stepped, right is positive. "Right", "Wrong", or "Nobody" when nobody moved or they could not agree.
function Bothers.answer(sides: { number }, onRight: boolean): string
	local right, left = 0, 0
	for _, side in sides do
		right += if side >= Bothers.Quiz.steps then 1 else 0
		left += if side <= -Bothers.Quiz.steps then 1 else 0
	end
	if right == left then
		return "Nobody"
	end
	return if (right > left) == onRight then "Right" else "Wrong"
end

-- The meeting ----------------------------------------------------------------------------------------------------------------------------
export type Call = { stage: string, rung: number, time: number, still: number, said: number, strikes: number, cue: number, open: number, walked: number } -- cue: seconds until the boss pauses. open: seconds left to say it

function Bothers.call(): Call
	return { stage = "Ring", rung = 0, time = 0, still = 0, said = 0, strikes = 0, cue = 0, open = 0, walked = 0 }
end

local function strike(call: Call): string
	call.strikes += 1
	if call.strikes >= Bothers.Call.strikes then
		call.stage = "Over"
		return "Angry"
	end
	return "Hello" -- are you still there?
end

-- One step of it. "Ring" with its number, "Talk" when they pick up, "Cue" when it is time to say something, "Hello" for a slip,
-- "Angry" when the boss has had enough.
function Bothers.ring(call: Call, dt: number, speed: number, random: any): (string?, number?)
	local row = Bothers.Call
	local stands = speed < row.still
	if call.stage == "Ring" then
		call.still = if stands then call.still + dt else 0
		if call.rung > 0 and call.still >= row.connects then
			call.stage, call.cue = "Talk", random:NextNumber(row.gap[1], row.gap[2])
			return "Talk", nil
		end
		call.time -= dt
		if call.time <= 0 then
			if call.rung >= row.rings then
				call.stage = "Over"
				return "Angry", nil
			end
			call.rung, call.time = call.rung + 1, row.ring
			return "Ring", call.rung
		end
		return nil, nil
	elseif call.stage ~= "Talk" then
		return nil, nil
	end
	call.walked = if stands then 0 else call.walked + dt
	if call.walked > 0.6 then
		call.walked = -1.5 -- a moment to stop
		return strike(call), nil
	end
	if call.open > 0 then
		call.open -= dt
		if call.open <= 0 then
			call.open, call.cue = 0, random:NextNumber(row.gap[1], row.gap[2])
			return strike(call), nil
		end
		return nil, nil
	end
	call.cue -= dt
	if call.cue <= 0 then
		call.open = row.window + row.late
		return "Cue", nil
	end
	return nil, nil
end

-- "Mm-hm." "Good", "Done" with the third, "Hello" or "Angry" when nobody asked, nil when there is no call.
function Bothers.say(call: Call, random: any): string?
	local row = Bothers.Call
	if call.stage ~= "Talk" then
		return nil
	elseif call.open <= 0 then
		return strike(call)
	end
	call.open, call.said, call.cue = 0, call.said + 1, random:NextNumber(row.gap[1], row.gap[2])
	if call.said >= row.says then
		call.stage = "Over"
		return "Done"
	end
	return "Good"
end

return Bothers
