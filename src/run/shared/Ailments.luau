--!strict
-- The numbers and rules of the problems that happen to your own body: giant heads, hiccups and everything sticking to you. Server and
-- clients read the same ones. Pure rules, the caller supplies the clock.
local Ailments = {}

-- growth: per minute of the contract. door: from here on a head only passes a narrow door when you duck. sight: how much further a big
-- head is seen, per 1 of extra size. band: how far in front of a door it stops you.
Ailments.Head = { growth = 0.25, most = 2.2, step = 0.05, door = 1.6, sight = 0.2, band = 2.5 }
-- least, most: seconds between two. warn: before the hop. still: standing this long stops them, for rest seconds. loud: how far a
-- squeak is heard. hop: upward speed, well below a jump.
Ailments.Hiccup = { least = 6, most = 11, warn = 0.5, still = 3, rest = 20, moving = 1.5, loud = 60, hop = 22 }
-- most: pieces on one person. slow, rattle: per piece. again: seconds before a shaken off piece sticks again. jump: upward speed that shakes.
Ailments.Sticky = { most = 4, reach = 2.4, slow = 0.06, rattle = 0.12, pieces = 40, again = 2.5, jump = 28, rise = 5, within = 0.4 }

-- How big every head is this many seconds after the doors opened.
function Ailments.head(since: number): number
	local row = Ailments.Head
	return math.min(row.most, 1 + math.floor(math.max(0, since) / 60 * row.growth / row.step + 1e-6) * row.step)
end

function Ailments.seen(head: number): number -- how much further somebody who stands upright is seen
	return 1 + math.max(0, head - 1) * Ailments.Head.sight
end

-- Does this door stop you? x: sideways from its middle. z: how far in, negative is still outside. wide: of the opening.
-- Only somebody outside and close is ever stopped, so nobody is kept inside.
function Ailments.bars(head: number, ducked: boolean, x: number, z: number, wide: number): boolean
	return head >= Ailments.Head.door - 1e-6 and not ducked and z < 0 and z > -Ailments.Head.band and math.abs(x) < wide / 2
end

-- A walk without the part that goes in through the door. The way out and along it stay.
function Ailments.barred(move: Vector3, inward: Vector3): Vector3
	return move - inward * math.max(0, move:Dot(inward))
end

export type Hic = { nextAt: number, stillSince: number?, quietUntil: number, warned: boolean }

local function gap(random: any): number
	return random:NextNumber(Ailments.Hiccup.least, Ailments.Hiccup.most)
end

function Ailments.hic(now: number, random: any): Hic
	return { nextAt = now + gap(random), quietUntil = 0, warned = false }
end

-- One person, one look. "Warn": it comes at nextAt. "Hop": now. "Cured": they stood still long enough.
function Ailments.hiccup(mine: Hic, now: number, speed: number, random: any): string?
	local row = Ailments.Hiccup
	if now < mine.quietUntil then
		return nil
	end
	if speed < row.moving then
		local since = mine.stillSince or now
		mine.stillSince = since
		if now - since >= row.still then
			mine.quietUntil, mine.stillSince, mine.warned = now + row.rest, nil, false
			mine.nextAt = mine.quietUntil + gap(random)
			return "Cured"
		end
	else
		mine.stillSince = nil
	end
	if not mine.warned and now >= mine.nextAt - row.warn then
		mine.warned, mine.nextAt = true, math.max(mine.nextAt, now + row.warn)
		return "Warn"
	elseif mine.warned and now >= mine.nextAt then
		mine.warned, mine.nextAt = false, now + gap(random)
		return "Hop"
	end
	return nil
end

local function pieces(count: number?): number
	return math.clamp(count or 0, 0, Ailments.Sticky.most)
end

function Ailments.legs(count: number?): number -- how fast you still walk
	return 1 - pieces(count) * Ailments.Sticky.slow
end

function Ailments.loud(count: number?): number -- how much further your steps carry
	return 1 + pieces(count) * Ailments.Sticky.rattle
end

-- Did somebody jump? Going up fast says so at once. When the server looked too late for that, the height gained in a moment
-- does: no hill and no stairs lift anybody that quickly. trail: the heights seen lately, this one is added.
function Ailments.jumped(trail: { { at: number, y: number } }, clock: number, y: number, up: number): boolean
	local row = Ailments.Sticky
	while trail[1] and clock - trail[1].at > row.within + 1e-6 do
		table.remove(trail, 1)
	end
	local lowest = y
	for _, one in trail do
		lowest = math.min(lowest, one.y)
	end
	table.insert(trail, { at = clock, y = y })
	return up > row.jump or y - lowest > row.rise
end

return Ailments
