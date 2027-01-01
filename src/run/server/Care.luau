--!strict
-- What really happened to what was brought home, and how many stars that is. The caller says a few times a second who has it and where they
-- are. Pure rules, without players or parts, so that a test can walk. What each target wishes for is in Wishes.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Wishes = require(ReplicatedStorage.Run.Wishes)

local Care = {}

export type Mode = "Loose" | "Held" | "Led" | "Floor" -- not taken yet, in somebody's arms, on its own feet beside somebody, put down again
-- Somebody of the crew: whoever holds it, or else the closest one. Everything in map space. fx, fz: where they face.
export type Look = {
	id: any, x: number, y: number, z: number, fx: number, fz: number, sneak: boolean, hurry: boolean, air: boolean,
	pockets: number, hunter: number, home: number, inside: boolean, water: boolean, -- studs to the closest monster and to the doors
}
export type Record = {
	wish: Wishes.Wish?, have: number, now: number, openAt: number?, takenAt: number?, homeAt: number?, left: number,
	drops: number, throws: number, hits: number, wet: number, loud: number, hands: number, held: number, danger: number, jumps: number, hurry: number, still: number, walk: number, rest: number, water: number,
	[string]: any, -- what the measures remember
}

Care.Near, Care.Lost = 14, 30 -- studs: beside it, and too far away for company
Care.Tips = { 0, 0, 0.05, 0.1, 0.2 } -- by stars, a share of what this contract paid

function Care.new(target: any): Record
	return {
		passes = target == "Potato", -- it is meant to be thrown
		wish = Wishes.of(target), have = 0, now = 0, openAt = nil, takenAt = nil, homeAt = nil, left = 0,
		drops = 0, throws = 0, hits = 0, wet = 0, loud = 0, hands = 0, held = 0, danger = 0, jumps = 0, hurry = 0, still = 0, walk = 0, rest = 0, water = 0,
		holders = {}, turn = 0, side = 0, swing = 0, since = 0, line = 0, pause = 0, nap = 0, round = 0, climb = 0, rush = 0, say = {}, said = 0, saidAt = -math.huge, near = 0,
	}
end

-- What the measures see of one moment.
type Move = { mode: Mode, look: Look, dt: number, step: number, dx: number, dz: number, still: boolean, ahead: number, across: number, up: number, turn: number, jumped: boolean, ducked: boolean, far: number, seen: boolean, mine: boolean }
local STILL = 1.5 -- studs a second

local function wrap(angle: number): number
	return (angle + math.pi) % (2 * math.pi) - math.pi
end

-- One for every measure of Wishes: what this moment adds to it. Those that are only known at the door are in DOOR below.
local COUNT: { [string]: (Record, Move) -> () } = {
	Hurry = function(r, m)
		r.have += if m.mine and m.look.hurry then m.dt else 0
	end,
	Sneak = function(r, m)
		r.have += if m.mine and m.look.sneak then m.dt else 0
	end,
	Stops = function(r, m) -- after every ten studs one may stop again
		if m.mine and not m.still then
			r.since, r.pause = r.since + m.step, 0
		elseif m.mine then
			r.pause += m.dt
			if r.pause >= 0.7 and r.since >= 10 then
				r.have, r.since = r.have + 1, 0
			end
		end
	end,
	Nap = function(r, m)
		r.nap = if m.still and (m.mine or (m.mode == "Floor" and m.far < Care.Near)) then r.nap + m.dt else 0
		r.have = math.max(r.have, r.nap)
	end,
	Floor = function(r, m)
		r.have += if m.mode == "Floor" or (m.mode == "Led" and m.still) then m.dt else 0
	end,
	Jump = function(r, m)
		r.have += if m.mine and m.jumped then 1 else 0
	end,
	Greet = function(r, m)
		r.have += if m.mode == "Loose" and m.jumped and m.far < Care.Near then 1 else 0
	end,
	Ducks = function(r, m)
		r.have += if m.mine and m.ducked then 1 else 0
	end,
	Side = function(r, m)
		r.have += if m.mine and not m.still and math.abs(m.across) > 0.7 then m.dt else 0
	end,
	Back = function(r, m)
		r.have += if m.mine and not m.still and m.ahead < -0.7 then m.dt else 0
	end,
	Line = function(r, m) -- the longest stretch without a turn
		if not m.mine or m.still then
			return
		end
		local way = math.atan2(m.dx, m.dz)
		if r.line == 0 or math.abs(wrap(way - r.way)) > 0.45 then
			r.line, r.way = 0, way
		end
		r.line += m.step
		r.have = math.max(r.have, r.line)
	end,
	Still = function(r, m)
		r.have += if m.mine and m.still then m.dt else 0
	end,
	Rest = function(r, m)
		r.have += if m.still and (m.mine or (m.mode == "Floor" and m.far < Care.Near)) then m.dt else 0
	end,
	Look = function(r, m)
		r.have += if not m.mine and m.still and m.seen and m.far < Care.Near then m.dt else 0
	end,
	Door = function(r, m)
		r.have += if m.mine and not m.look.inside and m.look.home < 11 then m.dt else 0
	end,
	Danger = function(r, m)
		r.have += if m.mine and m.look.hunter < 35 then m.dt else 0
	end,
	Climb = function(r, m) -- what has to be climbed to get home is not their fault, see Care.home
		r.have += if m.mine and m.up > 0 and not m.look.air and not r.flew then m.up else 0
	end,
	Held = function(r, m)
		r.have += if m.mine then m.dt else 0
	end,
	Round = function(r, m)
		local angle = math.atan2(m.look.x - r.tx, m.look.z - r.tz)
		if m.mode ~= "Held" and m.far > 1 and m.far < 20 then
			r.round += if r.angle then wrap(angle - r.angle) else 0
			r.angle = angle
			r.have = math.max(r.have, math.abs(r.round) / (2 * math.pi) * 1.05) -- nobody has to close it to the inch
		else
			r.angle = nil
		end
	end,
	Walk = function(r, m)
		r.have += if m.mine then m.step else 0
	end,
	Shakes = function(r, m) -- turning the other way counts once it is a real turn
		if not m.mine or m.turn == 0 then
			return
		end
		local way = math.sign(m.turn)
		if way ~= r.side then
			r.side, r.swing, r.shook = way, 0, false
		end
		r.swing += math.abs(m.turn)
		if r.swing > 0.35 and not r.shook then
			r.shook = true
			r.have += 1
		end
	end,
	Spin = function(r, m)
		if m.mine then
			r.turn += m.turn
			r.have = math.max(r.have, math.abs(r.turn) / (2 * math.pi))
		end
	end,
	Wait = function(r, m)
		r.have += if m.mode == "Loose" and m.still and m.far < Care.Near then m.dt else 0
	end,
	Bow = function(r, m)
		r.have += if m.mode == "Loose" and m.look.sneak and m.far < Care.Near then m.dt else 0
	end,
	Cheer = function(r, m)
		r.have += if m.mine and m.jumped and m.look.home < 45 then 1 else 0
	end,
	Away = function(r, m)
		r.have += if r.takenAt and m.far > Care.Lost then m.dt else 0
	end,
	Farther = function(r, m)
		if m.mine then
			r.from = r.from or m.look.home
			r.have = math.max(r.have, m.look.home - r.from)
		end
	end,
	Pat = function(r, m)
		r.have += if m.mode ~= "Held" and m.look.sneak and m.far < 9 then m.dt else 0
	end,
}
-- Known once it is home.
local DOOR: { [string]: (Record, Look?) -> number } = {
	Home = function(r)
		return r.now - (r.takenAt or r.now)
	end,
	Left = function(r)
		return r.left
	end,
	SneakIn = function(_, look)
		return if look and look.sneak then 1 else 0
	end,
	BackIn = function(r)
		return if (r.ahead or 0) < -0.3 then 1 else 0
	end,
	JumpIn = function(r)
		return if r.now - (r.flewAt or -math.huge) < 1.2 then 1 else 0
	end,
	Pockets = function(_, look)
		return if look then look.pockets else 0
	end,
	Shot = function(r)
		return r.rush
	end,
}
Care.Measures = {} :: { [string]: boolean }
for _, list in { COUNT, DOOR, { Taken = true, Loud = true } } :: { any } do
	for name in list do
		Care.Measures[name] = true
	end
end

-- One moment. look: nil when nobody is out there. tx, tz: where it is. Returns "Grumble" or "Cheer" when it has something to say.
function Care.step(r: Record, mode: Mode, look: Look?, tx: number, tz: number, now: number, dt: number, ready: boolean?): string?
	if r.homeAt then
		return nil
	end
	local wish = r.wish
	r.now = now
	if ready and not r.openAt then
		r.openAt = now
	end
	local speed = if r.tx and dt > 0 then math.sqrt((tx - r.tx) ^ 2 + (tz - r.tz) ^ 2) / dt else 0
	r.rush = if speed < 120 then math.max(speed, r.rush - 60 * dt) else r.rush -- a moment ago counts, too
	r.tx, r.tz = tx, tz
	if mode ~= "Loose" and not r.takenAt then
		r.takenAt = now
		if wish and wish.measure == "Taken" then
			r.have = now - (r.openAt or now)
		end
	end
	if not look then
		r.last = nil
		if wish and wish.measure == "Away" and r.takenAt then
			r.have += dt
		end
		return nil
	end
	local last: Look? = r.last
	local same = last ~= nil and last.id == look.id
	local dx, dz = if same then look.x - (last :: Look).x else 0, if same then look.z - (last :: Look).z else 0
	local step = math.sqrt(dx * dx + dz * dz)
	if step > 15 then -- moved by something else
		dx, dz, step = 0, 0, 0
	end
	local wx, wz = tx - look.x, tz - look.z
	local far = math.sqrt(wx * wx + wz * wz)
	local mine = mode == "Held" or (mode == "Led" and far < Care.Lost)
	local move: Move = {
		mode = mode, look = look, dt = dt, step = step, dx = dx, dz = dz, still = same and step < STILL * dt, far = far, mine = mine,
		ahead = if step > 0 then (dx * look.fx + dz * look.fz) / step else 0, across = if step > 0 then (dx * look.fz - dz * look.fx) / step else 0,
		up = if same then math.min(look.y - (last :: Look).y, 8) else 0, turn = if same then wrap(math.atan2(look.fx, look.fz) - math.atan2((last :: Look).fx, (last :: Look).fz)) else 0,
		jumped = same and look.air and not (last :: Look).air and look.y > (last :: Look).y, ducked = same and look.sneak and not (last :: Look).sneak,
		seen = far < 0.1 or (wx * look.fx + wz * look.fz) / far > 0.75,
	}
	if look.air then
		r.flewAt = now
	end
	if mine then
		if not r.holders[look.id] then
			r.holders[look.id] = true
			r.hands += 1
		end
		r.held += dt
		r.walk += step
		r.jumps += if move.jumped then 1 else 0
		r.hurry += if look.hurry then dt else 0
		r.still += if move.still then dt else 0
		r.danger += if look.hunter < 35 then dt else 0
		r.water += if look.water then dt else 0
		r.startY = r.startY or look.y
		if step > 2 * dt then
			r.ahead = move.ahead
		end
	elseif mode == "Floor" then
		r.rest += dt
	end
	local count = wish and COUNT[wish.measure]
	local before = r.have
	if count then
		count(r, move)
	end
	r.last, r.flew = look, look.air

	-- Out loud: three times at most, and never twice at once.
	r.near += if far < Care.Near or mine then dt else 0
	if not wish or r.said >= 3 or now - r.saidAt < 8 then
		return nil
	end
	local say: string? = nil
	if wish.least and r.have >= wish.least and not r.say.glad then
		r.say.glad, say = true, "Cheer"
	elseif r.say.glad or (wish.before and r.takenAt and wish.measure ~= "Taken") then
		return nil -- nothing left to ask for
	elseif wish.most and count then
		if r.have > before and ((not r.say.first and r.have >= wish.most / 2) or (not r.say.second and r.have > wish.most)) then
			r.say.second = r.have > wish.most
			r.say.first, say = true, "Grumble"
		end
	elseif wish.measure == "Loud" then
		if (wish.least and not r.say.first and r.held > 6) or (wish.most and r.have > (r.say.heard or 0)) then
			r.say.first, r.say.heard, say = true, r.have, "Grumble"
		end
	elseif wish.measure == "Taken" then
		if not r.takenAt and not r.say.first and r.openAt and (if wish.least then r.near > 1 and now - r.openAt < wish.least else now - r.openAt > (wish.most :: number) / 2) then
			r.say.first, say = true, "Grumble"
		end
	elseif wish.before or wish.measure == "Look" or wish.measure == "Round" then
		if r.near > (if r.say.first then 12 else 1.5) and not r.say.second then
			r.say.second = r.say.first
			r.say.first, say = true, "Grumble"
		end
	elseif r.held > (if r.say.first then 30 else 5) and not r.say.second then
		r.say.second = r.say.first
		r.say.first, say = true, "Grumble"
	end
	if say then
		r.said, r.saidAt = r.said + 1, now
	end
	return say
end

-- It left somebody's arms. how: "Hand" put down gently, "Itself" wriggled free, "Throw" to a colleague, or nothing when it was dropped.
function Care.loose(r: Record, how: string?, water: boolean)
	if r.homeAt or how == "Hand" or how == "Itself" then
		return
	end
	r[if how == "Throw" then "throws" else "drops"] += 1
	r.wet += if water and how ~= "Throw" then 1 else 0
end

-- Somebody who carries it was hit. One monster counts once.
function Care.hit(r: Record, now: number)
	if not r.homeAt and now - (r.hitAt or -math.huge) > 1.5 then
		r.hits, r.hitAt = r.hits + 1, now
	end
end

-- Something loud right beside it.
function Care.noise(r: Record, now: number)
	if not r.homeAt and r.takenAt and now - (r.heardAt or -math.huge) > 1 then
		r.loud, r.heardAt = r.loud + 1, now
		if r.wish and r.wish.measure == "Loud" then
			r.have += 1
		end
	end
end

-- It is aboard. left: seconds on the clock.
function Care.home(r: Record, now: number, left: number, look: Look?)
	if r.homeAt then
		return
	end
	r.now, r.left = now, left
	local seen = look or r.last
	local door = r.wish and DOOR[r.wish.measure]
	if door then
		r.have = door(r, seen)
	elseif r.wish and r.wish.measure == "Climb" and seen and r.startY then
		r.have = math.max(0, r.have - math.max(0, seen.y - r.startY))
	end
	r.homeAt = now
end

function Care.fulfilled(r: Record): boolean
	return r.wish ~= nil and r.homeAt ~= nil and Wishes.met(r.wish, r.have)
end

-- The table of the big update: begins with three.
function Care.stars(r: Record): number
	return math.clamp(3 + (if r.drops == 0 then 1 else 0) + (if Care.fulfilled(r) then 1 else 0) - (if r.drops + (if r.passes then 0 else r.throws) >= 3 then 1 else 0) - (if r.hits > 0 then 1 else 0), 1, 5)
end

-- A customer who got nothing to hold looks at the clock, the damage and the noise. left: share of the time that was left.
export type Service = { left: number, broken: number, loud: number, downs: number }
function Care.service(seen: Service): number
	return math.clamp(3 + (if seen.left >= 0.35 then 1 else 0) + (if seen.broken <= 2 and seen.loud <= 8 and seen.downs == 0 then 1 else 0) - (if seen.broken >= 10 then 1 else 0) - (if seen.loud >= 25 or seen.downs >= 3 then 1 else 0), 1, 5)
end

function Care.tip(stars: number, paid: number): number
	return math.floor(math.max(0, paid) * (Care.Tips[stars] or 0) + 0.5)
end

return Care
