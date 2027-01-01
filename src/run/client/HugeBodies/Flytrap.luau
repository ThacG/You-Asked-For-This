--!strict
-- How the hungry plant looks and moves: the pot with its head on a long stem, and every piece of vine with its flower. The server only
-- puts one part where each piece ends, see HugeHands.Flytrap. Plain blocks until the models are there.
-- Two models: Flytrap is the pot, the stem and the head. FlytrapVine is one piece of vine with a flower, and there are up to 46 of it.
local Client = script.Parent.Parent
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GearFx = require(Client:WaitForChild("GearFx"))
local Huge = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Huge"))
local HugeArt = require(Client:WaitForChild("HugeArt"))
local HugeFxFlytrap = require(Client:WaitForChild("HugeFxFlytrap"))
local Poses = require(Client:WaitForChild("Poses"))
local Sfx = require(Client:WaitForChild("Sfx"))

local V = Vector3.new
local GREEN, STEM, GUM, TOOTH, POT, PETAL, FACE, LEAF = "8BC34A", "5B7F34", "B8306A", "B9D66A", "B5683E", "9A5BC0", "F2B53A", "6FA83C"
local CHANNEL = "Creatures"
local STEMS = 5
local GROWS, SINKS = 1.5, 0.8 -- seconds until a piece is up, and until one that withers is down again

local Flytrap = { pose = Poses.Hang, busy = {}, out = "PlantSpit" }
local head: any = {
	order = { "Pot", "Stem1", "Stem2", "Stem3", "Stem4", "Stem5", "Head", "Jaw", "Leaf1", "Leaf2", "Leaf3" },
	joints = {
		Pot = { V(0, 0, 0) }, Head = { V(0, 30, 0) }, Jaw = { V(0, 29, 0.5), "Head" },
		Leaf1 = { V(0, 7, 4), "Pot" }, Leaf2 = { V(3.6, 7, -2), "Pot" }, Leaf3 = { V(-3.6, 7, -2), "Pot" },
	},
	plain = {
		Pot = { { V(8, 11, 11), V(0, 4, 0), POT, "Cylinder", CFrame.Angles(0, 0, math.pi / 2) }, { V(1.6, 13, 13), V(0, 7.4, 0), POT, "Cylinder", CFrame.Angles(0, 0, math.pi / 2) }, { V(0.6, 11, 11), V(0, 8, 0), "4B3626", "Cylinder", CFrame.Angles(0, 0, math.pi / 2) } },
		Head = { { V(13, 7, 17), V(0, 2.4, 7), GREEN, "Ball" }, { V(10, 1, 13), V(0, 0.3, 7.4), GUM }, { V(1.4, 2, 1.4), V(4, -0.6, 12), TOOTH, "Ball" }, { V(1.4, 2, 1.4), V(-4, -0.6, 12), TOOTH, "Ball" }, { V(1.4, 2, 1.4), V(0, -0.6, 14.6), TOOTH, "Ball" }, { V(2, 6, 5), V(0, 6, -1), LEAF, "Ball" } },
		Jaw = { { V(12.4, 5, 16), V(0, -1.8, 6.6), GREEN, "Ball" }, { V(9.6, 1, 12.6), V(0, 0, 6.8), GUM }, { V(1.4, 2, 1.4), V(2.2, 0.8, 13), TOOTH, "Ball" }, { V(1.4, 2, 1.4), V(-2.2, 0.8, 13), TOOTH, "Ball" } },
		Leaf1 = { { V(6, 0.8, 11), V(0, 0, 5), LEAF, "Ball" } }, Leaf2 = { { V(6, 0.8, 11), V(0, 0, 5), LEAF, "Ball" } }, Leaf3 = { { V(6, 0.8, 11), V(0, 0, 5), LEAF, "Ball" } },
	},
}
for i = 1, STEMS do -- each lies along +Z from its joint, like the vines
	head.joints["Stem" .. i] = { V(0, 7 + (i - 1) * 4.6, 0) }
	head.plain["Stem" .. i] = { { V(8, 5.4 - i * 0.3, 5.4 - i * 0.3), V(0, 0, 3), if i % 2 == 0 then STEM else "688F3C", "Cylinder", CFrame.Angles(0, math.pi / 2, 0) } }
end
Flytrap.kinds = {
	Flytrap = head,
	FlytrapVine = {
		order = { "VineA", "VineB", "Flower", "Bud" },
		joints = { VineA = { V(0, 0.6, 0) }, VineB = { V(0, 0.6, 12) }, Flower = { V(0, 2, 22) }, Bud = { V(0, 2, 22) } },
		plain = {
			VineA = { { V(13, 2.4, 2.4), V(0, 0, 6.2), STEM, "Cylinder", CFrame.Angles(0, math.pi / 2, 0) }, { V(3, 0.4, 2.4), V(1.6, 1, 5), LEAF, "Ball" } },
			VineB = { { V(13, 2, 2), V(0, 0, 6.2), "688F3C", "Cylinder", CFrame.Angles(0, math.pi / 2, 0) }, { V(3, 0.4, 2.4), V(-1.6, 0.9, 8), LEAF, "Ball" } },
			Flower = {
				{ V(2.4, 2.4, 1), V(0, 0, 0.5), FACE, "Ball" }, { V(2.4, 3.2, 0.6), V(0, 2.4, 0), PETAL, "Ball" }, { V(2.4, 3.2, 0.6), V(0, -2.4, 0), PETAL, "Ball" }, { V(3.2, 2.4, 0.6), V(2.4, 0, 0), PETAL, "Ball" }, { V(3.2, 2.4, 0.6), V(-2.4, 0, 0), PETAL, "Ball" },
				{ V(0.5, 0.7, 0.4), V(0.5, 0.3, 1), "2A1A12", "Ball" }, { V(0.5, 0.7, 0.4), V(-0.5, 0.3, 1), "2A1A12", "Ball" },
			},
			Bud = { { V(2.6, 3.4, 2.6), V(0, 0, 0), PETAL, "Ball" }, { V(2, 1, 2), V(0, -1.6, 0), LEAF, "Ball" } },
		},
	},
}

local function ease(from: number, to: number, speed: number, dt: number): number
	return from + (to - from) * (1 - math.exp(-speed * dt))
end
-- A frame whose +Z looks along this way.
local function along(at: Vector3, way: Vector3): CFrame
	local up = if math.abs(way.Unit.Y) > 0.98 then Vector3.xAxis else Vector3.yAxis
	return CFrame.lookAlong(at, way, up) * CFrame.Angles(0, math.pi, 0)
end

-- Where the tip of a piece is while it grabs: it rises, whips over to the ring, lies there for a moment and is drawn back.
local function reach(rest: Vector3, strike: any, time: number): Vector3
	local whip = math.clamp((time - strike.from) / math.max(0.1, strike.lands - strike.from), 0, 1)
	local there = GearFx.span(whip, 0.66, 1) ^ 2.6
	local back = GearFx.soft(GearFx.span(time, strike.lands + 0.12, strike.lands + 0.75))
	return rest:Lerp(strike.at + Vector3.yAxis * 1.4, there * (1 - back)) + Vector3.yAxis * (14 * math.sin(math.min(1, whip / 0.6) * math.pi / 2) * (1 - there) + 4 * math.sin(back * math.pi))
end

-- One piece. It comes up out of the ground, lies there, and only what moves is drawn again.
local function vine(now: any, one: any, time: number, dt: number)
	local part, rig = one.part, one.rig
	local from, to = part:GetAttribute("From") :: Vector3, part.Position
	local grown = math.clamp((time - (part:GetAttribute("Grown") or 0)) / GROWS + 1, 0, 1) -- the server says when it is up. The ground breaks when its strike lands, and that is earlier
	local sinks = if one.gone then GearFx.soft((time - one.gone) / SINKS) else 0
	local awake, holds = part:GetAttribute("Awake") == true, part:GetAttribute("Holds") == true
	one.lift = ease(one.lift, if holds then 1 else 0, 5, dt)
	local strike = one.strike -- it whips towards a ring on the ground
	if strike and time > strike.lands + 0.75 then
		one.strike, strike = nil, nil
	end
	local moves = grown < 1 or sinks > 0 or one.lift > 0.01 or strike ~= nil or one.awake ~= awake or not one.drawn
	one.sway += dt
	if not moves and one.sway < 0.1 then -- a flower turns its head ten times a second
		return false
	end
	one.sway, one.drawn, one.awake = 0, grown >= 1, awake
	if grown <= 0 then -- it is still under there, and only the floor shows it
		one.tip = to
		for _, name in rig.order do
			HugeArt.hide(rig, name)
		end
		HugeArt.draw(rig)
		return true
	end
	local way = (to - from) * Vector3.new(1, 0, 1)
	local long = math.max(4, way.Magnitude)
	local mid = from:Lerp(to, 0.5) + Vector3.yAxis * (1.6 + one.lift * 2)
	local tip = to + Vector3.yAxis * 1
	if strike then
		tip = reach(tip, strike, time)
	end
	tip += Vector3.yAxis * one.lift * (Huge.Plant.hang - 1)
	if grown < 1 then
		-- its tip shoots up first, then its back comes up behind it, like that of a whale, and lies down
		local rise = GearFx.over(GearFx.span(grown, 0, 0.3), 1.4)
		tip += Vector3.yAxis * (9 * (rise - 1) + 7 * rise * math.cos(GearFx.span(grown, 0.25, 1) * math.pi / 2))
		mid += way * 0.36 * (1 - GearFx.soft(GearFx.span(grown, 0.15, 0.6))) + Vector3.yAxis * (6 * (GearFx.soft(GearFx.span(grown, 0.12, 0.6)) - 1) + 4 * math.sin(GearFx.span(grown, 0.3, 1) * math.pi))
	end
	if sinks > 0 then
		mid, tip, from = mid - Vector3.yAxis * 5 * sinks, tip - Vector3.yAxis * 7 * sinks, from - Vector3.yAxis * 4 * sinks
	end
	one.tip = tip
	local a, b = mid - from, tip - mid
	HugeArt.set(rig, "VineA", along(from + Vector3.yAxis * 0.6, if a.Magnitude > 0.1 then a else Vector3.zAxis))
	-- The far half hangs at its end, so that the tip is always where it should be.
	local ahead = if b.Magnitude > 0.1 then b.Unit else way / long
	HugeArt.set(rig, "VineB", along(tip - ahead * 12.5, ahead))
	if part:GetAttribute("Flower") then
		local camera = workspace.CurrentCamera.CFrame.Position
		local look = (camera - to) * Vector3.new(1, 0, 1)
		local nod = math.sin(now.clock * 1.3 + one.id)
		local stand = CFrame.new(tip + Vector3.yAxis * 2.6) * along(Vector3.zero, if awake and look.Magnitude > 1 and look.Magnitude < 60 then look else way / long) * CFrame.Angles(-0.5 + nod * 0.08, 0, nod * 0.1)
		if awake and grown >= 1 then
			HugeArt.set(rig, "Flower", stand)
			HugeArt.hide(rig, "Bud")
		else
			HugeArt.hide(rig, "Flower")
			HugeArt.set(rig, "Bud", CFrame.new(tip + Vector3.yAxis * (1.6 + nod * 0.1)) * CFrame.Angles(0.9, one.id, 0))
		end
		if one.was ~= awake then
			if one.was ~= nil then
				Sfx.at(to, "PlantShut", 0.6, 50, if awake then 1.15 else 1, CHANNEL)
				if now.mode ~= "Droop" then -- then all of them close at once, see HugeFxFlytrap.sleep
					HugeFxFlytrap.flower(now, one.id, stand.Position, awake)
				end
			end
			one.was = awake
		end
	else
		HugeArt.hide(rig, "Flower")
		HugeArt.hide(rig, "Bud")
	end
	HugeArt.draw(rig)
	return true
end

function Flytrap.part(now: any)
	local ids = {}
	for _, one in now.own.vines or {} do
		HugeArt.destroy(one.rig)
		table.insert(ids, one.id)
	end
	HugeFxFlytrap.gone(now, ids)
	now.own.vines = {}
end

function Flytrap.changed(now: any, mode: string)
	if mode == "Droop" then
		Sfx.at(now.at, "PlantYawn", 1, 220, 0.9, CHANNEL)
	elseif mode == "Awake" then
		Sfx.at(now.at, "PlantGrow", 1, 220, 1, CHANNEL)
	end
end

function Flytrap.draw(now: any, time: number, dt: number)
	local rig, part, mode, scale, own = now.rig, now.part, now.mode, now.scale, now.own
	local index, map = part:GetAttribute("Index"), part.Parent
	own.vines = own.vines or {}
	local seen = {}
	for _, item in if map then map:GetChildren() else {} do
		if item.Name == "HugeVine" and item:GetAttribute("Index") == index then
			local one = own.vines[item]
			if not one then
				one = { part = item, rig = HugeArt.build("FlytrapVine", 1), id = item:GetAttribute("Vine") or 0, lift = 0, sway = 0, tip = item.Position }
				own.vines[item] = one
				HugeFxFlytrap.sprout(now, one.id, item:GetAttribute("From") or item.Position, item.Position, (item:GetAttribute("Grown") or 0) - GROWS)
			end
			seen[item] = true
			vine(now, one, time, dt)
		elseif item.Name == "Zone" and item:GetAttribute("Giant") == index then
			local kind, lands = item:GetAttribute("Kind"), item:GetAttribute("Lands") or 0
			if kind == "Snap" then -- the server takes the mark away as soon as it has landed, the head is not done yet
				if not own.bite or own.bite.lands ~= lands then
					own.bite = { at = item.Position, lands = lands }
					HugeFxFlytrap.snap(now, item.Position, lands)
				end
			elseif kind == "Squeeze" then
				if own.squeezed ~= lands then
					own.squeezed = lands
					HugeFxFlytrap.squeeze(now, item.Position, lands, item:GetAttribute("Radius") or 15)
				end
			elseif kind == "Lean" then
				if own.leant ~= lands then
					own.leant = lands
					local into = (item.Position - part.Position) * Vector3.new(1, 0, 1)
					HugeFxFlytrap.wall(now, item.Position, if into.Magnitude > 0.5 then into.Unit else Vector3.zAxis, lands)
				end
			elseif kind == "Snatch" and time < lands then
				for _, one in own.vines do
					if one.id == item:GetAttribute("Foot") and not one.strike then
						local strike, rest = { at = item.Position, from = time, lands = lands }, one.part.Position + Vector3.yAxis
						one.strike = strike
						HugeFxFlytrap.whip(now, one.id, item.Position, lands, function(when: number): Vector3
							return reach(rest, strike, when)
						end)
					end
				end
			end
		end
	end
	for item, one in own.vines do
		if not seen[item] and not one.gone then
			one.gone = time
			HugeFxFlytrap.wilt(now, one.id, one.tip)
		elseif not seen[item] then
			vine(now, one, time, dt)
			if time > one.gone + SINKS then
				HugeArt.destroy(one.rig)
				own.vines[item] = nil
			end
		end
	end
	-- The head on its stem
	now.at = part.Position
	local sleeps = mode == "Droop"
	local look = part:GetAttribute("Look") or part.CFrame.LookVector
	local want = math.atan2(look.X, look.Z)
	now.yaw += ((want - now.yaw + math.pi) % (math.pi * 2) - math.pi) * (1 - math.exp(-3 * dt))
	now.lean = ease(now.lean, if sleeps then 1 else 0, 1.5, dt)
	local grown = if mode == "Seed" then 0.55 else 1
	now.look = ease(now.look, grown, 1.2, dt)
	local foot = CFrame.new(now.at) * CFrame.Angles(0, now.yaw, 0) * (GearFx.stagger(part))
	local top = foot * CFrame.new(math.sin(now.clock * 0.7) * 2.4, (Huge.Plant.head * (1 - 0.6 * now.lean) + math.sin(now.clock * 1.3)) * scale * now.look, (4 + 9 * now.lean) * scale)
	local aim, open = top, 0.25 + math.sin(now.clock * 1.9) * 0.08 * (1 - now.lean) - now.lean * 0.2
	local bite = own.bite
	if bite and time < bite.lands + 1.6 then
		local lands = bite.lands
		local t = math.clamp(1 - (lands - time) / 1.1, 0, 1)
		if t > 0 then -- up and back, then down with its mouth open
			local down = math.clamp((t - 0.45) / 0.55, 0, 1) ^ 2
			local since = time - lands
			down *= 1 - GearFx.soft(GearFx.span(since, 0.95, 1.6)) -- it stays down, chews on nothing, burps and goes up again
			local toward = (bite.at - now.at) * Vector3.new(1, 0, 1)
			local middle = bite.at - (if toward.Magnitude > 1 then toward.Unit else foot.LookVector * -1) * 7.5 * scale -- its mouth is in front of its joint, and it is the mouth that belongs on the mark
			local at = top.Position:Lerp(middle + Vector3.yAxis * (2.6 + 0.5 * math.sin(math.max(0, since) * 14) * (1 - GearFx.span(since, 0.2, 0.6)) + (if since > 0 and since < 0.2 then -0.8 * math.sin(since / 0.2 * math.pi) else 0)), down) + Vector3.yAxis * math.sin(math.min(1, t / 0.45) * math.pi) * 5
			aim = CFrame.new(at) * foot.Rotation * CFrame.Angles(down * (if since < 0 then 0.9 * (1 - t ^ 8) else 0), 0, 0)
			open = if since < 0 then 0.3 + t * 0.6 - 0.9 * GearFx.span(t, 0.93, 1) else 0.42 * math.sin(GearFx.span(since, HugeFxFlytrap.Burp - 0.08, HugeFxFlytrap.Burp + 0.35) * math.pi) + 0.2 * GearFx.span(since, 1.1, 1.6)
		end
	end
	HugeArt.set(rig, "Pot", CFrame.new(now.at) * CFrame.identity)
	local from, to = now.at + Vector3.yAxis * 7 * scale, aim.Position
	local bend = from + Vector3.yAxis * 15 * scale + (from - to) * Vector3.new(0.5, 0, 0.5)
	local side = foot.RightVector * 2.2 * scale
	local function at(t: number): Vector3 -- a bow, and an S across it
		return from:Lerp(bend, t):Lerp(bend:Lerp(to, t), t) + side * math.sin(t * 2 * math.pi)
	end
	for i = 1, STEMS do
		local a, b = at((i - 1) / STEMS), at(i / STEMS)
		HugeArt.set(rig, "Stem" .. i, along(a, if (b - a).Magnitude > 0.05 then b - a else Vector3.yAxis))
	end
	HugeArt.set(rig, "Head", CFrame.new(to) * aim.Rotation * CFrame.Angles(0.1 + now.lean * 0.6, 0, math.sin(now.clock * 0.9) * 0.06))
	HugeArt.hang(rig, "Jaw", CFrame.Angles(open, 0, 0))
	for i = 1, 3 do
		HugeArt.hang(rig, "Leaf" .. i, CFrame.Angles(0, (i - 1) * 2.1, 0) * CFrame.Angles(0.35 + math.sin(now.clock * 1.1 + i) * 0.06, 0, 0))
	end
	if sleeps then
		local breath = now.clock >= now.nextAt
		if breath then
			now.nextAt = now.clock + 5
			Sfx.at(now.at + Vector3.yAxis * 8, "PlantYawn", 0.6, 90, 1, CHANNEL)
		end
		if breath or not own.sleep or now.clock >= own.sleep.at then
			local flowers = {}
			for _, one in own.vines do
				if not one.gone and one.part:GetAttribute("Flower") then
					table.insert(flowers, one.tip)
				end
			end
			HugeFxFlytrap.sleep(now, flowers, breath)
		end
	else
		HugeFxFlytrap.awake(now)
	end
end

-- Under the tip of its vine, swinging.
function Flytrap.seat(now: any, player: Player, _: number): CFrame?
	for _, one in now.own.vines or {} do
		if one.id == player:GetAttribute("HugeVine") then
			local swing = math.sin(now.clock * 3.4 + player.UserId)
			return CFrame.new(one.tip - Vector3.yAxis * 3) * CFrame.Angles(0, now.clock * 0.9, 0) * CFrame.Angles(swing * 0.35, 0, swing * 0.2)
		end
	end
	return nil
end

return Flytrap
