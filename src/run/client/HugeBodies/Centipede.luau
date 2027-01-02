--!strict
-- How the giant centipede looks and moves: a head with lost glasses, sixteen shells behind it on exactly the way the head took, a pair of
-- legs under each, and a different shoe on every foot. The server sends its way as text and how fast it runs, and every screen lays the
-- shells along it by itself, also up a wall and over a roof. Plain blocks until the model is there, see HugeArt.
local Client = script.Parent.Parent
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GearFx = require(Client:WaitForChild("GearFx"))
local Huge = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Huge"))
local HugeArt = require(Client:WaitForChild("HugeArt"))
local HugeFxCentipede = require(Client:WaitForChild("HugeFxCentipede"))
local MoodController = require(Client:WaitForChild("Controllers"):WaitForChild("MoodController"))
local Sfx = require(Client:WaitForChild("Sfx"))

local V = Vector3.new
local SHELL, EDGE, WHITE, DARK, LACE, MOUTH = "7A1F2E", "E0A32E", "F6F1E2", "1D1A22", "F3E7CC", "C65B54"
local SHOES = { "4A6FA5", "2B2B33", "3E7D4B", "E58FB0", "8A5A34", "F2F2F2", "6B4FA0", "C23B32" } -- slipper, boot, hiking shoe, bunny, leather shoe, clog, buckles, sneaker
local CHANNEL = "Creatures"
local LACED = 0.45 -- seconds the last lace has for itself before it starts to wobble
local PIECES, GAP, FIRST = Huge.Long.pieces, Huge.Long.gap, Huge.Long.first
local MIDDLE = 7 -- how high the middle of a shell is above the ground

local Centipede = { busy = { Run = true, Trip = true }, out = "LongTrip" }
local kind: any = {
	order = { "Head", "FeelerL", "FeelerR", "PincerL", "PincerR", "Glasses", "Tail" },
	joints = { -- its nose points to +Z, and the middle of every shell is its joint
		Head = { V(0, 8, 0) }, FeelerL = { V(1.8, 14, 2), "Head" }, FeelerR = { V(-1.8, 14, 2), "Head" }, PincerL = { V(3.6, 4.6, 5.4), "Head" }, PincerR = { V(-3.6, 4.6, 5.4), "Head" },
		Glasses = { V(0, 8.6, 7.2), "Head" }, Tail = { V(0, MIDDLE, -(FIRST + PIECES * GAP)) },
	},
	plain = {
		Head = {
			{ V(13, 12.5, 12), V(0, 0, 0), SHELL, "Ball" }, { V(13.4, 3, 12.4), V(0, -3.4, 0), EDGE, "Ball" }, { V(6, 2, 2), V(0, -2.4, 5), MOUTH, "Ball" },
			{ V(4, 4.6, 3), V(2.6, 2.2, 4.4), WHITE, "Ball" }, { V(4, 4.6, 3), V(-2.6, 2.2, 4.4), WHITE, "Ball" }, { V(1.8, 2.2, 1.2), V(2.3, 2, 5.7), DARK, "Ball" }, { V(1.8, 2.2, 1.2), V(-2.3, 2, 5.7), DARK, "Ball" },
		},
		FeelerL = { { V(0.9, 7, 0.9), V(0.8, 3, 0.4), EDGE, nil, CFrame.Angles(0.2, 0, -0.25) }, { V(2.4, 2.4, 0.9), V(2, 7, 1), EDGE, "Ball" } },
		FeelerR = { { V(0.9, 7, 0.9), V(-0.8, 3, 0.4), EDGE, nil, CFrame.Angles(0.2, 0, 0.25) }, { V(2.4, 2.4, 0.9), V(-2, 7, 1), EDGE, "Ball" } },
		PincerL = { { V(2.2, 4.4, 2.2), V(0, -1.4, 0.6), EDGE, "Ball" } }, PincerR = { { V(2.2, 4.4, 2.2), V(0, -1.4, 0.6), EDGE, "Ball" } },
		Glasses = { { V(2.4, 2.4, 0.3), V(1.6, 0, 0), "BFE6F2", "Ball" }, { V(2.4, 2.4, 0.3), V(-1.6, 0, 0), "BFE6F2", "Ball" }, { V(1, 0.3, 0.3), V(0, 0.2, 0), EDGE } },
		Tail = { { V(5, 5, 8), V(0, 0, 0), SHELL, "Ball" }, { V(2, 2, 7), V(0, 3, -4), SHELL, "Ball", CFrame.Angles(0.9, 0, 0) } },
	},
}
local function piece(name: string, at: Vector3, parent: string?, looks: any)
	table.insert(kind.order, name)
	kind.joints[name] = { at, parent }
	kind.plain[name] = looks
end
for i = 1, PIECES do
	local wide, back = 11, -(FIRST + (i - 1) * GAP) -- all alike, so that one model does for all of them, and the tail gets thinner by itself
	piece("Seg" .. i, V(0, MIDDLE, back), nil, { { V(wide, wide * 0.86, GAP + 2.4), V(0, 0.6, 0), SHELL, "Ball" }, { V(wide + 0.5, 2.2, GAP - 1), V(0, -2, 0), EDGE } })
	for n, side in { L = 1, R = -1 } do
		local shoe = SHOES[(i * 2 + (if side == 1 then 0 else 1)) % #SHOES + 1]
		piece(`Shoe{n}{i}`, V(side * wide * 0.44, MIDDLE - 2, back), "Seg" .. i, { { V(1.6, 4, 1.6), V(side * 0.6, -1.4, 0), EDGE }, { V(2.8, 2, 4.6), V(side * 0.8, -4, 0.8), shoe }, { V(2.8, 1.4, 2), V(side * 0.8, -2.8, -0.4), shoe } })
	end
end
for i = 1, Huge.Long.need do -- the lace on a shoe: loose it hangs to both sides, tied it is a bow
	piece("Lace" .. i, V(0, 0, 0), nil, { { V(0.4, 2.8, 0.4), V(2, -1, 0.9), LACE }, { V(0.4, 2.8, 0.4), V(-2, -1, 0.9), LACE }, { V(4, 0.4, 0.4), V(0, 0.4, 0.3), LACE } })
	piece("LaceTied" .. i, V(0, 0, 0), nil, { { V(2.2, 1.2, 0.4), V(1.3, 0.6, 0.3), LACE, "Ball" }, { V(2.2, 1.2, 0.4), V(-1.3, 0.6, 0.3), LACE, "Ball" }, { V(0.4, 2.2, 0.4), V(0.6, -1.1, 0.8), LACE }, { V(0.4, 2.2, 0.4), V(-0.6, -1.1, 0.8), LACE } })
end
Centipede.kinds = { Centipede = kind }

local function ease(from: number, to: number, speed: number, dt: number): number
	return from + (to - from) * (1 - math.exp(-speed * dt))
end

type Spot = { s: number, at: Vector3 }
local function read(text: string): { Spot }
	local list = {}
	for _, part in string.split(text, ";") do
		local n = string.split(part, ",")
		table.insert(list, { s = tonumber(n[1]) or 0, at = V(tonumber(n[2]) or 0, tonumber(n[3]) or 0, tonumber(n[4]) or 0) })
	end
	return list
end
local function on(trail: { Spot }, s: number): Vector3
	local first, last = trail[1], trail[#trail]
	if s <= first.s then
		return first.at
	elseif s >= last.s then
		return last.at
	end
	for i = #trail, 2, -1 do
		local a, b = trail[i - 1], trail[i]
		if s >= a.s then
			return a.at:Lerp(b.at, (s - a.s) / math.max(0.01, b.s - a.s))
		end
	end
	return first.at
end

-- On its way, with its belly to whatever it runs on. high: how far its middle is above that.
local function frame(trail: { Spot }, s: number, high: number, last: Vector3?): CFrame
	local at, way = on(trail, s), on(trail, s + 4) - on(trail, s - 4)
	local flat = (on(trail, s + 14) - on(trail, s - 14)) * V(1, 0, 1)
	flat = if flat.Magnitude > 0.5 then flat.Unit else last or Vector3.zAxis
	way = if way.Magnitude > 0.2 then way.Unit else flat
	local up = flat:Cross(Vector3.yAxis):Cross(way)
	up = if up.Magnitude > 0.1 then up.Unit else Vector3.yAxis
	return CFrame.lookAlong(at + up * high, way, up) * CFrame.Angles(0, math.pi, 0)
end

function Centipede.changed(now: any, mode: string)
	local at, own = now.at + V(0, 8, 0), now.own
	local was = own.was -- nothing for somebody who comes late
	own.was = mode
	if mode == "Rest" then
		own.winded = true -- its first breath is the loud one
		if was == "Run" then -- one shell after the other runs into the one before, and then it has to puff
			Sfx.at(at, "LongStop", 0.9, 190, 1, CHANNEL)
			now.nextAt = now.clock + 1.2
		else
			now.nextAt = now.clock
		end
	elseif mode == "Trip" then
		own.wiggleAt = now.clock + LACED -- the last lace is heard first
	elseif mode == "Knot" then -- LongTrip comes with its rings, see SurpriseController
		if was == "Trip" then
			own.shoesAt = now.clock + 0.1
		end
		MoodController.Thump(math.clamp(1.2 - (workspace.CurrentCamera.CFrame.Position - at).Magnitude / 150, 0, 1))
	elseif mode == "Run" then
		Sfx.at(at, "LongWiggle", 0.9, 170, 1, CHANNEL)
	end
end

function Centipede.draw(now: any, time: number, dt: number)
	local rig, part, mode, scale, own = now.rig, now.part, now.mode, now.scale, now.own
	local text = part:GetAttribute("Trail") :: string?
	if text and text ~= own.text then
		own.text, own.trail = text, read(text)
	end
	local trail = own.trail :: { Spot }?
	if mode == "Away" or not trail or #trail < 2 then
		for _, name in rig.order do
			HugeArt.hide(rig, name)
		end
		own.s = nil
		HugeFxCentipede.step(now, time, mode)
		return
	end
	-- How far it is, by the clock. A step too far is taken back gently.
	local pace = part:GetAttribute("Pace") or 0
	local goAt, along = part:GetAttribute("GoAt") or time, part:GetAttribute("Along") or 0
	local want = along + pace * math.max(0, time - goAt)
	local s = own.s
	if not s or math.abs(want - s) > 30 then
		s = want
	else
		s += pace * (if time >= goAt then dt else 0)
		s = ease(s, want, 3, dt)
	end
	s = math.min(s, trail[#trail].s)
	own.s = s
	local runs, knot = mode == "Run" and time >= goAt, mode == "Knot" or mode == "Trip"
	own.flat = ease(own.flat or 0, if mode == "Knot" then 1 else 0, if mode == "Knot" then 9 else 2.5, dt)
	local flat = own.flat
	local shiver = if (mode == "Run" and not runs) or mode == "Trip" then 1 else 0
	local clock = now.clock

	-- The head looks about while it rests, and hops on its nose when it trips.
	local head = frame(trail, s, (8 - flat * 3) * scale, own.way)
	own.way = (head.LookVector * V(-1, 0, -1))
	own.way = if own.way.Magnitude > 0.1 then own.way.Unit else nil
	now.at = head.Position
	local look = if mode == "Rest" then math.sin(clock * 0.9) * 0.7 else 0
	HugeArt.set(rig, "Head", head * CFrame.Angles(flat * 0.5 + math.sin(clock * (if runs then 11 else 1.6)) * 0.05, look, flat * 0.4) * GearFx.stagger(part))
	for _, side in { "L", "R" } do
		local way = if side == "L" then 1 else -1
		HugeArt.hang(rig, "Feeler" .. side, CFrame.Angles(math.sin(clock * (if runs then 7 else 2) + way) * 0.25 - (if runs then 0.5 else 0), 0, math.cos(clock * 1.7) * 0.1 * way))
		HugeArt.hang(rig, "Pincer" .. side, CFrame.Angles(0, 0, way * (0.1 + math.sin(clock * (if runs then 9 else 3)) * 0.15)))
	end
	HugeArt.hang(rig, "Glasses", CFrame.new(0, -flat * 2.5 * scale, 0) * CFrame.Angles(0, 0, 0.15 + flat * 1.1))

	-- The shells, and two feet under each. They are set down one after another, so that it ripples from front to back.
	local seats: { [number]: CFrame } = {}
	own.open = if mode == "Rest" or mode == "Trip" then own.open or {} else {}
	for i = 1, PIECES + 1 do
		local back = s - (FIRST + (i - 1) * GAP)
		local roll = flat * (if i % 2 == 0 then 1.15 else -1.15)
		local hop = if runs then math.abs(math.sin(clock * 9 - i * 0.9)) * 0.5 else math.sin(clock * 1.8 - i * 0.3) * 0.18
		local at = frame(trail, back, (MIDDLE - flat * 2.4 + hop) * scale, own.way)
			* CFrame.new(flat * (if i % 2 == 0 then 1.6 else -1.6) * scale + math.sin(clock * 30 + i) * 0.25 * shiver, 0, 0) * CFrame.Angles(0, flat * math.sin(i * 2.1) * 0.6, roll)
		if i > PIECES then
			HugeArt.set(rig, "Tail", at * CFrame.Angles(0.1 * math.sin(clock * 3), math.sin(clock * 2.2) * 0.3, 0))
			break
		end
		seats[i] = at
		HugeArt.set(rig, "Seg" .. i, at)
		for n, side in { L = 1, R = -1 } do
			local beat = clock * (if runs then 9 elseif flat > 0.3 then 6 else 0) - i * 0.9 + (if side == 1 then 0 else math.pi)
			local swing = if runs then 0.55 elseif flat > 0.3 then 0.8 else 0
			HugeArt.hang(rig, `Shoe{n}{i}`, CFrame.Angles(math.sin(beat) * swing, 0, side * (0.1 + math.max(0, math.cos(beat)) * swing * 0.5)))
		end
	end
	for i = 1, Huge.Long.need do
		local which = part:GetAttribute("Lace" .. i) :: number?
		local seat = if which then seats[math.abs(which)] else nil
		if which and seat then -- the map runs mirrored: more than nothing is its right foot
			local tied = part:GetAttribute("Tied" .. i) == true
			local side = if which > 0 then -1 else 1
			-- On the front of that shoe, which swings a little with its leg.
			local at = seat * CFrame.new(side * 5 * scale, -4.1 * scale, 1.5 * scale)
			HugeArt.set(rig, (if tied then "LaceTied" else "Lace") .. i, at * CFrame.Angles(0, if tied then 0 else math.sin(clock * 2 + i) * 0.15, 0))
			HugeArt.hide(rig, (if tied then "Lace" else "LaceTied") .. i)
			if not tied then
				own.open[i] = at.Position
			elseif own.open[i] then
				own.tied, own.open[i] = own.open[i], nil
			end
		else
			HugeArt.hide(rig, "Lace" .. i)
			HugeArt.hide(rig, "LaceTied" .. i)
		end
	end

	-- What one hears of it.
	local knock = part:GetAttribute("Knock") or 0
	if knock > now.knock then
		now.knock = knock
		local _, last = next(own.open) -- it trips so soon that the last one is never told
		Sfx.at(own.tied or last or now.at, "LongLace", 1, 90, 1, CHANNEL) -- at that shoe, its head can be 100 studs away
		own.tied = nil
	end
	if own.wiggleAt and clock >= own.wiggleAt then
		own.wiggleAt = nil
		Sfx.at(now.at, "LongWiggle", 1, 200, 1.2, CHANNEL)
	end
	if own.shoesAt and clock >= own.shoesAt then
		own.shoesAt = nil
		Sfx.at(seats[math.ceil(PIECES / 2)].Position, "LongShoes", 0.8, 200, 1, CHANNEL)
	end
	if runs and clock >= now.nextAt then
		now.nextAt = clock + 1.4
		for _, i in { 2, 8, 14 } do -- along its whole length
			Sfx.at(seats[i].Position, "LongRun", 0.7, 110, 0.95 + i * 0.01, CHANNEL)
		end
	elseif knot and mode == "Knot" and clock >= now.nextAt then
		now.nextAt = clock + 5
		Sfx.at(now.at, "LongGiggle", 0.7, 110, 1, CHANNEL)
	elseif mode == "Rest" and clock >= now.nextAt then
		now.nextAt = clock + 4
		Sfx.at(now.at, "LongPuff", if own.winded then 1 else 0.5, if own.winded then 170 else 90, 1, CHANNEL)
		own.winded = false
	end
	HugeFxCentipede.step(now, time, mode)
end

function Centipede.part(now: any)
	HugeFxCentipede.gone(now)
end

return Centipede
