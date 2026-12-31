--!strict
-- Who sits in detention, for how long, and who may sign them out. Pure rules in map space, so that the tests can run them. The server
-- that moves people around is in CurseService.
local Brain = require(script.Parent.Brain)

local Detention = {}

Detention.Long, Detention.Alone = 25, 12 -- seconds with somebody who can come, and with nobody
Detention.Reach = 10 -- how close whoever signs has to stand
Detention.Spare = 20 -- seconds before closing at which everybody is let out
Detention.Near = 50 -- how far from the capsule somebody is put down who gets out in the last moment
Detention.Safe = 70 -- the chalk circle is at least this far from the capsule, where there is room for that

export type Kept = { at: number, over: number }

function Detention.seconds(helpers: number): number
	return if helpers > 0 then Detention.Long else Detention.Alone
end

-- helpers: how many of the crew could still come and sign. closing: when the doors shut.
function Detention.new(now: number, helpers: number, closing: number?): Kept
	local over = now + Detention.seconds(helpers)
	if closing then
		over = math.min(over, math.max(now + 2, closing - Detention.Spare))
	end
	return { at = now, over = over }
end

-- Is it time? Whoever is left without anybody to come only waits as long as somebody alone.
function Detention.over(kept: Kept, now: number, helpers: number, closing: number?): boolean
	if helpers == 0 then
		kept.over = math.min(kept.over, math.max(now, kept.at + Detention.Alone))
	end
	return now >= kept.over or (closing ~= nil and now >= closing - Detention.Spare)
end

-- Too late to keep anybody: whoever is caught now would be let out at once, and closer to home than before.
function Detention.late(now: number, closing: number?): boolean
	return closing ~= nil and now >= closing - Detention.Spare
end

-- May this one sign? Never yourself, never from detention, and only from close by.
function Detention.signs(helper: any, pupil: any, gap: number, helperKept: boolean): boolean
	return helper ~= pupil and not helperKept and gap <= Detention.Reach
end

-- Where the chalk circle goes: a room well away from the capsule, and of those the one closest to where it happened, so that a friend can
-- get there. rooms: places somebody can stand, in map space. bad: where nobody may sit, such as in the middle of a road. Nothing if there
-- are no rooms.
function Detention.spot(all: { { x: number, z: number } }, from: { x: number, z: number }, bad: ((number, number) -> boolean)?): { x: number, z: number }?
	local rooms = {}
	for _, room in all do
		if not bad or not bad(room.x, room.z) then
			table.insert(rooms, room)
		end
	end
	if #rooms == 0 then
		rooms = all
	end
	local furthest = 0
	for _, room in rooms do
		furthest = math.max(furthest, Brain.away(room, { x = 0, z = 0 }))
	end
	local least = math.min(Detention.Safe, furthest * 0.7)
	local best, close = nil, math.huge
	for _, room in rooms do
		local gap = Brain.away(room, from)
		if Brain.away(room, { x = 0, z = 0 }) >= least and gap < close and gap > 8 then
			best, close = room, gap
		end
	end
	return best or rooms[1]
end

-- Somebody opened the way home early and the doors shut in a moment. Whoever is let out now stands where the capsule can still be reached.
function Detention.home(rooms: { { x: number, z: number } }): { x: number, z: number }?
	local best, close = nil, math.huge
	for _, room in rooms do
		local gap = math.abs(Brain.away(room, { x = 0, z = 0 }) - Detention.Near)
		if gap < close then
			best, close = room, gap
		end
	end
	return best
end

return Detention
