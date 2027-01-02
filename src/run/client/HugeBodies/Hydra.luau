--!strict
-- How the hydra looks and moves: a round body that shuffles along, and five heads on long necks that each do what they like. A neck is
-- five pieces on a curve from the shoulders to wherever its head is. Plain blocks until the model is there, see HugeArt.
local Client = script.Parent.Parent

local GearFx = require(Client:WaitForChild("GearFx"))
local HugeArt = require(Client:WaitForChild("HugeArt"))
local HugeFxHydra = require(Client:WaitForChild("HugeFxHydra"))
local HugeThrow = require(Client:WaitForChild("HugeThrow"))
local MoodController = require(Client:WaitForChild("Controllers"):WaitForChild("MoodController"))
local Sfx = require(Client:WaitForChild("Sfx"))

local V = Vector3.new
local TEAL, BELLY, DARK, EYE, PUPIL = "4FA79B", "EAD9B0", "3B857B", "F6F1E2", "2A1A12"
local CRESTS = { "D8432F", "EE8A2C", "F0C53A", "4B7FD1", "8C5BBF" } -- red, orange, yellow, blue, purple, as the rules count them
local CHANNEL = "Creatures"
local HEADS, PIECES = 5, 5
-- As on the sheet, and the same numbers as in scripts/blender/creatures/joints_huge.py, for the middle one, its neighbours and the outer ones.
local SHOULDER = { V(0, 7.9, 5.6), V(5.5, 7, 5), V(10, 4.6, 4.4) } -- where a neck leaves the body, from the joint of the body
local NECK = 4.4 -- how long a piece of neck is. It stretches
local LEAVES = { V(0, 1, 0.3).Unit, V(0.5, 1, 0.26).Unit, V(0.8, 0.95, 0.3).Unit } -- and which way
local REST = { V(0, 33.6, 0), V(12.4, 31.2, 0), V(25, 24.4, 0) } -- where their heads are in the open
local LOOKS = { 0.75, 0.68, 0.55, 0.42, -0.62 } -- to which side they look: four of them at the worried one
local OPEN = { 0.34, 0.05, 0.46, 0.3, 0.38 } -- how far their mouths hang open

local Hydra = { busy = { Quarrel = true }, out = "HydraPeck" }
local kind: any = {
	order = { "Body", "Tail", "TailTip", "LegFL", "LegFR", "LegBL", "LegBR", "Bubble" },
	joints = {
		Body = { V(0, 8, 0) }, Tail = { V(0, 6, -11), "Body" }, TailTip = { V(0, 4, -21), "Tail" }, Bubble = { V(0, 0, 0) },
		LegFL = { V(8, 5, 6), "Body" }, LegFR = { V(-8, 5, 6), "Body" }, LegBL = { V(8, 5, -7), "Body" }, LegBR = { V(-8, 5, -7), "Body" },
	},
	plain = {
		Body = { { V(21, 15, 26), V(0, 0.6, 0), TEAL, "Ball" }, { V(17, 12, 20), V(0, -1.6, 3.4), BELLY, "Ball" }, { V(16, 8, 9), V(0, 5, 7), TEAL, "Ball" } },
		Tail = { { V(9, 8, 15), V(0, -0.6, -4), TEAL, "Ball" } }, TailTip = { { V(5, 5, 13), V(0, -0.8, -5), DARK, "Ball" } },
		LegFL = { { V(7, 8, 8), V(0.6, -1.2, 0), DARK, "Ball" } }, LegFR = { { V(7, 8, 8), V(-0.6, -1.2, 0), DARK, "Ball" } },
		LegBL = { { V(8, 9, 10), V(0.6, -0.6, 0), DARK, "Ball" } }, LegBR = { { V(8, 9, 10), V(-0.6, -0.6, 0), DARK, "Ball" } },
		Bubble = { { V(2.4, 2.4, 2.4), V(0, 0, 0), "BFE6F2", "Ball" } },
	},
}
for i = 1, HEADS do
	for n = 1, PIECES do -- each lies along +Z from its joint
		local name, wide = `Neck{i}{string.char(64 + n)}`, 5.6 - n * 0.35
		table.insert(kind.order, name)
		kind.joints[name] = { V((i - 3) * 3, 12 + n * 4, 8) }
		kind.plain[name] = { { V(wide, wide, 11), V(0, 0, 4.4), TEAL, "Ball" }, { V(wide * 0.6, wide * 0.6, 9), V(0, -wide * 0.24, 4.4), BELLY, "Ball" } }
	end
	table.insert(kind.order, "Head" .. i)
	table.insert(kind.order, "Jaw" .. i)
	kind.joints["Head" .. i] = { V((i - 3) * 9, 36, 12) }
	kind.joints["Jaw" .. i] = { V((i - 3) * 9, 34.8, 12.6), "Head" .. i }
	kind.plain["Head" .. i] = {
		{ V(7, 5.4, 9.6), V(0, 0.6, 3), TEAL, "Ball" }, { V(1, 4.4, 7), V(0, 3.6, 0), CRESTS[i], "Ball" },
		{ V(1.9, 2.3, 1.4), V(1.7, 2.3, 5), EYE, "Ball" }, { V(1.9, 2.3, 1.4), V(-1.7, 2.3, 5), EYE, "Ball" }, { V(0.8, 1.1, 0.6), V(1.7, 2.2, 5.7), PUPIL, "Ball" }, { V(0.8, 1.1, 0.6), V(-1.7, 2.2, 5.7), PUPIL, "Ball" },
	}
	kind.plain["Jaw" .. i] = { { V(5.8, 2.2, 8), V(0, -0.9, 2.6), BELLY, "Ball" }, { V(3, 0.5, 5), V(0, 0.2, 2.8), "C65B54", "Ball" } }
end
Hydra.kinds = { Hydra = kind }

local function ease(from: number, to: number, speed: number, dt: number): number
	return from + (to - from) * (1 - math.exp(-speed * dt))
end
local function wrap(angle: number): number
	return (angle + math.pi) % (math.pi * 2) - math.pi
end
local function along(at: Vector3, way: Vector3): CFrame -- a frame whose +Z looks along this way
	local up = if math.abs(way.Unit.Y) > 0.98 then Vector3.xAxis else Vector3.yAxis
	return CFrame.lookAlong(at, way, up) * CFrame.Angles(0, math.pi, 0)
end
local function thump(at: Vector3, strength: number, far: number)
	MoodController.Thump(math.clamp(strength * (1 - (workspace.CurrentCamera.CFrame.Position - at).Magnitude / far), 0, 1))
end

function Hydra.part(now: any)
	HugeThrow.clear(now.own.lumps or {})
	HugeFxHydra.gone(now)
end

function Hydra.changed(now: any, mode: string)
	if mode == "Quarrel" then
		Sfx.at(now.at + V(0, 20, 0), "HydraQuarrel", 1, 220, 1, CHANNEL)
	elseif mode == "Sulk" then
		Sfx.at(now.at + V(0, 8, 0), "HydraSulk", 1, 200, 1, CHANNEL)
	elseif mode == "Lean" then
		Sfx.at(now.at, "HydraShuffle", 1, 180, 1, CHANNEL)
	end
end

function Hydra.draw(now: any, time: number, dt: number)
	local rig, part, mode, scale, own = now.rig, now.part, now.mode, now.scale, now.own
	own.lumps = own.lumps or {}
	HugeThrow.step(own.lumps, part, "Scrap", time, 14)
	if mode == "Away" then
		for _, name in rig.order do
			HugeArt.hide(rig, name)
		end
		own.heads, own.rip, own.bubble = nil, nil, nil
		HugeFxHydra.step(now, time, mode)
		return
	end
	local goal = part.Position
	local new = own.heads == nil
	if new then
		now.at, now.yaw = goal, math.atan2(part.CFrame.LookVector.X, part.CFrame.LookVector.Z)
		own.heads, own.busy, own.belly = {}, {}, 0
	end
	-- What the zones say: where a head is about to be, and how far the belly slides.
	local index, map = part:GetAttribute("Index"), part.Parent
	for _, zone in if map then map:GetChildren() else {} do
		if zone.Name == "Zone" and zone:GetAttribute("Giant") == index and not own.busy[zone] then
			local what, lands = zone:GetAttribute("Kind"), zone:GetAttribute("Lands") or 0
			if time >= lands then
				continue
			elseif what == "Peck" then
				own.busy[zone] = { i = zone:GetAttribute("Foot") or 1, at = zone.Position, from = time, lands = lands, stay = 0.6 }
			elseif what == "Tear" then
				for n, name in { "TearA", "TearB" } do
					local i = part:GetAttribute(name)
					if i then
						own.busy[if n == 1 then zone else part] = { i = i, at = zone.Position + CFrame.Angles(0, now.yaw, 0) * V(if n == 1 then 4 else -4, 2, 0), from = time, lands = lands, stay = 1.2, pulls = true }
					end
				end
				own.rip = { at = zone.Position + V(0, 6, 0), when = lands + HugeFxHydra.Rip }
			elseif what == "Belly" and lands > own.belly then
				own.belly = lands
				Sfx.at(goal, "HydraShuffle", 0.7, 130, 0.9 + math.random() * 0.2, CHANNEL)
			end
		end
	end
	if own.rip and time >= own.rip.when then -- to me, to you, and it gives
		if time < own.rip.when + 0.5 then
			Sfx.at(own.rip.at, "HydraRip", 1, 240, 1, CHANNEL)
		end
		own.rip = nil
	end
	local asks = {}
	for zone, one in own.busy do
		if time > one.lands + one.stay then
			own.busy[zone] = nil
		else
			asks[one.i] = one
			if time >= one.lands and not one.down then
				one.down = true
				thump(one.at, 0.5, 60)
				if one.bonks then
					Sfx.at(one.at + V(0, 4, 0), "HydraBonk", 1, 200, 1, CHANNEL)
				end
			end
		end
	end
	for _, one in own.busy do -- two that want the same thing bump their cheeks there, instead of being in the same place
		for _, other in own.busy do
			if one.i < other.i and not one.pulls and not other.pulls and not one.bumps and (one.at - other.at).Magnitude < 4.5 and math.abs(one.lands - other.lands) < 0.6 then
				one.bumps, other.bumps = true, true
				one.bonks = true -- one sound for both
				local mid, side = (one.at + other.at) / 2, CFrame.Angles(0, now.yaw, 0) * V(3.4 * scale, 0, 0)
				one.at, other.at = mid - side, mid + side
			end
		end
	end
	local sulks, shouts = mode == "Sulk", mode == "Quarrel"
	now.at = if (now.at - goal).Magnitude > 60 then goal else now.at:Lerp(goal, 1 - math.exp(-2.2 * dt))
	now.yaw += wrap(math.atan2(part.CFrame.LookVector.X, part.CFrame.LookVector.Z) - now.yaw) * (1 - math.exp(-2 * dt))
	now.lean = ease(now.lean, if sulks then 1 else 0, 2, dt)
	local push = math.clamp((own.belly - time) / 1.7, 0, 1) -- it gathers itself, and slides
	local hump = math.sin(push * math.pi)
	local root = CFrame.new(now.at) * CFrame.Angles(0, now.yaw, 0) * GearFx.stagger(part)
	rig.joints.Body.frame = root * HugeArt.rest(rig, "Body") * CFrame.new(0, (hump * 1.2 - now.lean * 1.5) * scale, 0) * CFrame.Angles(hump * 0.1, 0, math.sin(now.clock * 2.1) * 0.03)
	local wag = math.sin(now.clock * (if shouts then 9 else 1.8)) * (if sulks then 0.05 else 0.35)
	HugeArt.hang(rig, "Tail", CFrame.Angles(0, wag, 0))
	HugeArt.hang(rig, "TailTip", CFrame.Angles(0, wag * 1.3, 0))
	for n, name in { "LegFL", "LegFR", "LegBL", "LegBR" } do
		HugeArt.hang(rig, name, CFrame.Angles(math.sin(push * math.pi * 2 + (if n % 3 == 1 then 0 else 2)) * 0.5 * (if push > 0 then 1 else 0), 0, 0))
	end
	local indoors = part:GetAttribute("Open") ~= true
	local sleepsBlue = part:GetAttribute("Up4") ~= true
	for i = 1, HEADS do
		local fan, ask = (i - 3) * 0.5, asks[i]
		local knot = part:GetAttribute("Knot" .. i) :: number?
		local far, mirror = math.abs(i - 3) + 1, V(if i < 3 then -1 else 1, 1, 1)
		local shoulder = rig.joints.Body.frame * (SHOULDER[far] * mirror * scale)
		local breath = math.sin(now.clock * (1.1 + i * 0.13) + i * 2)
		local rest, look = nil :: Vector3?, nil :: Vector3?
		if sulks then -- flat on the ground, each of them looking somewhere else
			rest = V(math.sin(fan * 1.8) * 25, 2.6, 8 + math.cos(fan * 1.8) * 15)
			look = V(math.sin(fan * 3), -0.1, math.cos(fan * 3))
		elseif knot then -- nose to nose, and around each other
			local mid, side = ((i + knot) / 2 - 3) * 7, if i < knot then 1 else -1
			local shake = if shouts then math.sin(now.clock * 23 + i) * 0.9 else 0
			rest = V(mid + side * 5 + shake, 29 + breath, 15 - side)
			look = V(-side, 0.1 + shake * 0.1, 0.3)
		elseif i == 4 and sleepsBlue and not ask then
			rest, look = V(math.sin(fan) * 24, 18 + breath * 0.8, 15), V(0.2, -0.9, 1)
		elseif indoors then
			rest, look = V(math.sin(fan) * 11, 8 + (i % 2) * 5 + breath, 19 + (i % 3) * 3), V(math.sin(fan), -0.1, 1)
		else
			rest, look = REST[far] * mirror + V(0, breath * 1.2, 9 + math.cos(fan) * 5), V(math.tan(LOOKS[i] + breath * 0.15), -0.14, 1)
		end
		local want, face = root * ((rest :: Vector3) * scale), root:VectorToWorldSpace(look :: Vector3)
		local open = if shouts and knot then 0.25 + math.abs(math.sin(now.clock * 11 + i)) * 0.5 elseif sulks or indoors then 0.04 else OPEN[i] + breath * 0.04
		local quick = 4
		if ask then -- up, back, and down with its mouth open
			local p = math.clamp((time - ask.from) / math.max(0.2, ask.lands - ask.from), 0, 1)
			local down = math.clamp((p - 0.62) / 0.38, 0, 1) ^ 2
			local over = (ask.at - shoulder) * V(1, 0, 1)
			local high = shoulder + over * 0.55 + Vector3.yAxis * (if indoors then 5 else 18) * scale
			local to = ask.at + Vector3.yAxis * 2.6 * scale
			if ask.pulls and time > ask.lands then
				to -= over.Unit * 7 * math.min(1, (time - ask.lands) * 2) -- and pulls
			end
			want = want:Lerp(high, math.min(1, p / 0.5)):Lerp(to, down)
			face = (ask.at - want).Unit:Lerp(Vector3.yAxis * -1, down * 0.3)
			open, quick = if time < ask.lands then p * 0.7 else 0, 30
		end
		local head = own.heads[i]
		if not head then
			head = { at = want, face = face }
			own.heads[i] = head
		end
		head.at = head.at:Lerp(want, 1 - math.exp(-quick * dt))
		head.face = head.face:Lerp(face, 1 - math.exp(-quick * dt))
		if head.face.Magnitude < 0.05 then
			head.face = face
		end
		local frame = along(head.at, head.face)
		HugeArt.set(rig, "Head" .. i, frame)
		HugeArt.hang(rig, "Jaw" .. i, CFrame.Angles(open, 0, 0))
		-- The neck: out of the shoulder upwards, and into the back of the head.
		local span = (head.at - shoulder).Magnitude
		local a = shoulder + root:VectorToWorldSpace(LEAVES[far] * mirror) * span * (if sulks then 0.15 else 0.36)
		local front, top = frame:VectorToWorldSpace(Vector3.zAxis), frame:VectorToWorldSpace(Vector3.yAxis)
		local into = (front * 0.3 + top * 0.7 + (head.at - shoulder) / math.max(span, 0.1) * 0.55).Unit -- from below and behind
		local b = head.at - into * span * 0.34
		if knot and not sulks then -- over to the other side first, so that the two cross
			a += root:VectorToWorldSpace(Vector3.xAxis) * (if i < knot then 9 else -9) * scale
		end
		local function at(t: number): Vector3
			local u = 1 - t
			return shoulder * (u * u * u) + a * (3 * u * u * t) + b * (3 * u * t * t) + head.at * (t * t * t)
		end
		-- How far the neck has to turn on its way, so that its back ends at the back of the head.
		local back = root:VectorToWorldSpace(-Vector3.zAxis)
		local straight = HugeArt.lay(Vector3.zero, into, back)
		local wants = straight:VectorToObjectSpace(top * 0.3 - front * 0.9)
		local twist = head.twist or 0
		twist += wrap(math.atan2(-wants.X, wants.Y) - twist) * (1 - math.exp(-6 * dt))
		head.twist = math.clamp(twist, -2.6, 2.6)
		for n = 1, PIECES do
			local p, q = at((n - 1) / PIECES), at(n / PIECES)
			local name = `Neck{i}{string.char(64 + n)}`
			HugeArt.stretch(rig, name, (q - p).Magnitude / (NECK * scale))
			HugeArt.set(rig, name, HugeArt.lay(p, if (q - p).Magnitude > 0.05 then q - p else Vector3.yAxis, back) * CFrame.Angles(0, 0, head.twist * (n - 0.5) / PIECES))
		end
		if i == 4 then
			if sleepsBlue and not ask and not knot and not sulks then
				local size = 0.5 + breath * 0.5
				local at = frame * CFrame.new(V(1, 2.1, 8.8 + size) * scale)
				HugeArt.set(rig, "Bubble", at)
				own.bubble = at.Position
			else
				if own.bubble then -- it was there a moment ago
					Sfx.at(own.bubble, "HydraPop", 0.7, 90, 1, CHANNEL)
					own.bubble = nil
				end
				HugeArt.hide(rig, "Bubble")
			end
		end
	end
	HugeFxHydra.step(now, time, mode)
	if now.clock >= now.nextAt then
		now.nextAt = now.clock + 5 + math.random() * 3
		if sulks then
			Sfx.at(now.at + V(0, 5, 0), "HydraSulk", 0.5, 80, 1, CHANNEL)
		elseif not shouts then
			Sfx.at(now.at + V(0, 30, 0), "HydraMutter", 0.6, 120, 0.8 + math.random() * 0.4, CHANNEL)
		end
	end
end

return Hydra
