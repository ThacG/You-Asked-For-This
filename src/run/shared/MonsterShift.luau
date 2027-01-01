--!strict
-- Only the director advances the round. Times on this card use the server clock.
local Shift = {}
Shift.Length, Shift.HeadStart, Shift.Down, Shift.Pick = 240, 20, 15, 10
Shift.Door, Shift.Grace, Shift.Guard = 30, 5, 12
Shift.Title = "MONSTER OF THE MONTH"
Shift.Names = { "Dinosaur", "Ghost", "Clown", "Werewolf", "Zombie" }
Shift.Moves = {
	Dinosaur = { pace = 18, reach = 8.5, rest = 2, attack = "Bite", move = "Charge", wait = 12, speed = 52, duration = 0.55 },
	Ghost = { pace = 13.5, reach = 5, rest = 2.4, attack = "Chilled", move = "Vanish", wait = 14, speed = 20, duration = 3 },
	Clown = { pace = 22.4, reach = 6, rest = 1.4, attack = "Honked", move = "Honk", wait = 10, speed = 0, duration = 0.35 },
	Werewolf = { pace = 18.4, reach = 6.5, rest = 2.6, attack = "Clawed", move = "Howl", wait = 15, speed = 24, duration = 2 },
	Zombie = { pace = 11.2, reach = 4.6, rest = 2.6, attack = "Grabbed", move = "Lunge", wait = 8, speed = 32, duration = 0.8 },
} :: { [string]: any }

local function shuffle(list: { any }, seed: number)
	local random = Random.new(seed)
	for i = #list, 2, -1 do
		local j = random:NextInteger(1, i)
		list[i], list[j] = list[j], list[i]
	end
end

function Shift.new(ids: { any }, seed: number): any
	local order = table.clone(ids)
	shuffle(order, seed)
	local scores = {}
	for _, id in order do scores[tostring(id)] = 0 end
	return { order = order, scores = scores, seed = seed, turn = 0, pay = {}, xp = {} }
end

-- A save can outlive the current step. Keep only the last settled scores when
-- restarting a contract, so a replay cannot pay twice or keep old catches.
function Shift.save(s: any): any
	local copy = table.clone(s)
	copy.order, copy.scores = table.clone(s.order), table.clone(s.before or s.scores)
	copy.pay, copy.xp = table.clone(s.pay), table.clone(s.xp)
	copy.opened, copy.played, copy.before, copy.input = nil, nil, nil, nil
	return copy
end

function Shift.join(s: any, id: number)
	if #s.order < 4 and not table.find(s.order, id) then
		table.insert(s.order, id)
		s.scores[tostring(id)] = 0
		if s.before then s.before[tostring(id)] = 0 end
	end
end

-- now: nothing while somebody is still loading. Then the clock starts with Shift.clock.
function Shift.deal(s: any, here: { any }, now: number?): boolean
	for i = s.turn + 1, #s.order do
		if not table.find(here, s.order[i]) then continue end
		s.turn += 1
		s.order[i], s.order[s.turn] = s.order[s.turn], s.order[i]
		s.owner = s.order[s.turn]
		local pack = table.clone(Shift.Names)
		shuffle(pack, s.seed + s.turn * 101)
		s.cards = { pack[1], pack[2], pack[3] }
		s.pick, s.untilPick, s.opened, s.kind = 1, if now then now + Shift.Pick else nil, nil, nil
		return true
	end
	return false
end

function Shift.choose(s: any, who: number, index: any, now: number): boolean
	if who ~= s.owner or (s.untilPick and now >= s.untilPick) or (index ~= 1 and index ~= 2 and index ~= 3) then return false end
	s.pick = index
	return true
end

function Shift.sheet(s: any, compose: any, count: number): any
	s.kind = s.cards[s.pick]
	local seed = s.seed + s.turn
	local words = {}
	for blank, id in { Monster = s.kind, Target = "Duck", Twist = "Echoes", Place = if seed % 2 == 0 then "Supermarket" else "Beach" } do
		words[blank] = { id = id, word = id, size = if blank == "Monster" then "Usual" else nil }
	end
	local sheet = compose(seed, 1, math.max(1, count - 1), words, "Catch")
	sheet.seconds, sheet.limit, sheet.quickTime, sheet.shift = Shift.Length, Shift.Length, Shift.Length, true
	return sheet
end

function Shift.open(s: any, now: number)
	s.before = table.clone(s.before or s.scores)
	s.scores, s.down = table.clone(s.before), {}
	s.opened, s.last, s.off, s.played = now, now, 0, {}
	s.attack, s.special, s.active, s.near, s.input = 0, 0, 0, nil, nil
end

local function add(s: any, id: number, amount: number)
	s.scores[tostring(id)] += amount
end

function Shift.step(s: any, now: number, here: { any }, aboard: boolean)
	local t = math.min(now, s.opened + Shift.Length)
	local dt = math.max(0, t - s.last)
	s.last = t
	if #here < 2 then return end
	for _, id in here do
		local key = tostring(id)
		s.played[key] = (s.played[key] or 0) + dt
		if id == s.owner and not aboard then
			add(s, id, math.floor(s.off + dt) - math.floor(s.off))
			s.off += dt
		end
	end
end

function Shift.caught(s: any)
	add(s, s.owner, 45)
end

function Shift.finish(s: any, won: boolean, sheet: any, fullXP: number, here: { any })
	for id, elapsed in s.played do
		local fraction = elapsed / 300
		local cash = sheet.pay * fraction / #s.order
		s.pay[id] = (s.pay[id] or 0) + cash
		s.xp[id] = (s.xp[id] or 0) + fullXP * fraction
		if tonumber(id) ~= s.owner and won and table.find(here, tonumber(id)) then
			add(s, tonumber(id) :: number, math.floor((360 - s.off) * elapsed / math.max(1, s.last - s.opened)))
		end
	end
	s.winner = s.order[1]
	for _, id in s.order do
		if s.scores[tostring(id)] > s.scores[tostring(s.winner)] then s.winner = id end
	end
	s.won, s.opened, s.before, s.down = won, nil, nil, nil
end

-- A direction and a button, never a destination. Reject stale packets across turns.
function Shift.input(s: any, who: number, turn: any, x: any, z: any, action: any, now: number): boolean
	if who ~= s.owner or turn ~= s.turn or not s.opened or now < s.opened + Shift.HeadStart or now >= s.opened + Shift.Length
		or type(x) ~= "number" or type(z) ~= "number" or not (x*x + z*z <= 1.001)
		or (action ~= "Move" and action ~= "Attack" and action ~= "Special") then return false end
	if s.input and now - s.input.at < 1/35 then return false end
	local move = Shift.Moves[s.kind]
	if action == "Attack" then
		if now < s.attack then return false end
		s.attack = now + move.rest
	elseif action == "Special" then
		if now < s.special then return false end
		s.special, s.active = now + move.wait, now + move.duration
	end
	s.input = { x = x, z = z, at = now }
	return true
end

function Shift.expel(s: any, now: number, door: number, down: number): boolean
	s.near = if door < Shift.Door then s.near or now else nil
	return down < Shift.Guard or (s.near ~= nil and now - s.near >= Shift.Grace)
end

function Shift.revive(deadline: number, now: number, rescued: boolean, intern: boolean): boolean
	return rescued or now >= deadline - (if intern then 7 else 0)
end

-- Sub-stud steps keep a charge from skipping a closed door. Use the hunter's
-- own floor, including changes from broken furniture and the stair openings.
function Shift.walk(grid: any, floor: any, m: any, dx: number, dz: number, distance: number)
	local steps = math.max(1, math.ceil(distance))
	for _ = 1, steps do
		local step = distance / steps
		local x, z = m.x + dx * step, m.z + dz * step
		if grid.open(floor, x, m.z) then m.x = x end
		if grid.open(floor, m.x, z) then m.z = z end
		m.z += grid.through(floor, m.x, m.z) or 0
	end
end

function Shift.speed(s: any, now: number): number
	local move = Shift.Moves[s.kind]
	return if now < (s.active or 0) then move.speed else move.pace
end

function Shift.allowance(ping: number): number
	return math.clamp(ping, 0, 0.15) * 16
end

function Shift.hit(distance: number, reach: number, ping: number, door: number, clear: boolean, facing: number): boolean
	return clear and door >= Shift.Door and facing >= 0.25 and distance <= reach + Shift.allowance(ping)
end

return Shift
