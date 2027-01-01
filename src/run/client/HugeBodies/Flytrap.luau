--!strict
-- How the hungry plant looks and moves: the pot with its head on a long stem, and every piece of vine with its flower. The server only
-- puts one part where each piece ends, see HugeHands.Flytrap. Plain blocks until the models are there.
-- Two models: Flytrap is the pot, the stem and the head. FlytrapVine is one piece of vine with a flower, and there are up to 46 of it.
local Client = script.Parent.Parent
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fx = require(Client:WaitForChild("Fx"))
local GearFx = require(Client:WaitForChild("GearFx"))
local Huge = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Huge"))
local HugeArt = require(Client:WaitForChild("HugeArt"))
local Poses = require(Client:WaitForChild("Poses"))
local Sfx = require(Client:WaitForChild("Sfx"))

local V = Vector3.new
local GREEN, STEM, GUM, TOOTH, POT, PETAL, FACE, LEAF = "8BC34A", "5B7F34", "B8306A", "B9D66A", "B5683E", "9A5BC0", "F2B53A", "6FA83C"
local CHANNEL = "Creatures"
local STEMS = 5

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

-- One piece. It grows out of the ground, lies there, and only what moves is drawn again.
local function vine(now: any, one: any, time: number, dt: number)
	local part, rig = one.part, one.rig
	local from, to = part:GetAttribute("From") :: Vector3, part.Position
	local grown = math.clamp((time - (part:GetAttribute("Grown") or 0)) / 1.5, 0, 1)
	local awake, holds = part:GetAttribute("Awake") == true, part:GetAttribute("Holds") == true
	one.lift = ease(one.lift, if holds then 1 else 0, 5, dt)
	local strike = one.strike -- it whips towards a ring on the ground
	local whip = if strike then math.clamp((time - strike.from) / math.max(0.1, strike.lands - strike.from), 0, 1) else 0
	if strike and time > strike.lands + 0.4 then
		one.strike, strike = nil, nil
	end
	local moves = grown < 1 or one.lift > 0.01 or strike ~= nil or one.awake ~= awake or not one.drawn
	one.sway += dt
	if not moves and one.sway < 0.1 then -- a flower turns its head ten times a second
		return false
	end
	one.sway, one.drawn, one.awake = 0, grown >= 1, awake
	local way = (to - from) * Vector3.new(1, 0, 1)
	local long = math.max(4, way.Magnitude)
	local mid = from:Lerp(to, 0.5) + Vector3.yAxis * (1.6 + one.lift * 2)
	local tip = to + Vector3.yAxis * 1
	if strike then
		tip = tip:Lerp(strike.at + Vector3.yAxis * 2, math.clamp(whip * 1.6 - 0.6, 0, 1)) + Vector3.yAxis * math.sin(whip * math.pi) * 14
	end
	tip += Vector3.yAxis * one.lift * (Huge.Plant.hang - 1)
	if grown < 1 then
		mid, tip = from:Lerp(mid, math.min(1, grown * 2)), from:Lerp(tip, grown)
	end
	one.tip = tip
	local a, b = mid - from, tip - mid
	HugeArt.set(rig, "VineA", along(from + Vector3.yAxis * 0.6, if a.Magnitude > 0.1 then a else Vector3.zAxis))
	-- The far half hangs at its end, so that the tip is always where it should be.
	local reach = if b.Magnitude > 0.1 then b.Unit else way / long
	HugeArt.set(rig, "VineB", along(tip - reach * 12.5, reach))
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
				Sfx.at(to, "PlantShut", 0.6, 50, if awake then 1.2 else 0.8, CHANNEL)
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
	for _, one in now.own.vines or {} do
		HugeArt.destroy(one.rig)
	end
	now.own.vines = {}
end

function Flytrap.changed(now: any, mode: string)
	if mode == "Droop" then
		Sfx.at(now.at, "PlantYawn", 1, 220, 0.6, CHANNEL)
	elseif mode == "Awake" then
		Sfx.at(now.at, "PlantGrow", 1, 220, 0.7, CHANNEL)
	end
end

function Flytrap.draw(now: any, time: number, dt: number)
	local rig, part, mode, scale, own = now.rig, now.part, now.mode, now.scale, now.own
	local index, map = part:GetAttribute("Index"), part.Parent
	own.vines = own.vines or {}
	local seen = {}
	local bite: BasePart? = nil
	for _, item in if map then map:GetChildren() else {} do
		if item.Name == "HugeVine" and item:GetAttribute("Index") == index then
			local one = own.vines[item]
			if not one then
				one = { part = item, rig = HugeArt.build("FlytrapVine", 1), id = item:GetAttribute("Vine") or 0, lift = 0, sway = 0, tip = item.Position }
				own.vines[item] = one
				Fx.Step(item.Position, 0.6)
			end
			seen[item] = true
			vine(now, one, time, dt)
		elseif item.Name == "Zone" and item:GetAttribute("Giant") == index then
			local kind, lands = item:GetAttribute("Kind"), item:GetAttribute("Lands") or 0
			if kind == "Snap" and time < lands + 0.5 then
				bite = item
			elseif kind == "Snatch" and time < lands then
				for _, one in own.vines do
					if one.id == item:GetAttribute("Foot") and not one.strike then
						one.strike = { at = item.Position, from = time, lands = lands }
					end
				end
			end
		end
	end
	for item, one in own.vines do
		if not seen[item] then
			Fx.Step(one.tip, 0.6)
			HugeArt.destroy(one.rig)
			own.vines[item] = nil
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
	if bite then
		local zone = bite :: BasePart
		local lands = zone:GetAttribute("Lands") :: number
		local t = math.clamp(1 - (lands - time) / 1.1, 0, 1)
		if t > 0 then -- up and back, then down with its mouth open
			local down = math.clamp((t - 0.45) / 0.55, 0, 1) ^ 2
			local away = math.clamp((time - lands) / 0.5, 0, 1)
			down *= 1 - away
			local at = top.Position:Lerp(zone.Position + Vector3.yAxis * 4, down) + Vector3.yAxis * math.sin(math.min(1, t / 0.45) * math.pi) * 5
			aim = CFrame.new(at) * foot.Rotation * CFrame.Angles(down * 0.9, 0, 0)
			open = if time < lands then 0.3 + t * 0.6 else 0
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
	if sleeps and now.clock >= now.nextAt then
		now.nextAt = now.clock + 5
		Sfx.at(now.at + Vector3.yAxis * 8, "PlantYawn", 0.6, 90, 0.6, CHANNEL)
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
