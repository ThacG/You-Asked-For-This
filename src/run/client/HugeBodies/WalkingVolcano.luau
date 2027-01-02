--!strict
-- How the walking volcano looks and moves: a mountain on two legs with snow on its shoulders, a ski hut, both hands on its belly, and
-- cheeks that get rounder the sicker it is. Its eyes follow whoever it watches, and spin when it is dizzy. What it spits is drawn here,
-- the lakes are zones like every other, see SurpriseController. Plain blocks until the model is there, see HugeArt.
local Client = script.Parent.Parent
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GearFx = require(Client:WaitForChild("GearFx"))
local Huge = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Huge"))
local HugeArt = require(Client:WaitForChild("HugeArt"))
local HugeFxVolcano = require(Client:WaitForChild("HugeFxVolcano"))
local MoodController = require(Client:WaitForChild("Controllers"):WaitForChild("MoodController"))
local Sfx = require(Client:WaitForChild("Sfx"))

local V = Vector3.new
local ROCK, DARK, HOT, GLOW, SNOW, CHEEK, EYE, BLACK, LOG, PINE, SMOKE = "5E4A44", "48383A", "FF6A1E", "FFC23A", "F2F6FA", "B8504A", "FFD84A", "1D1A22", "7A5636", "3F6B45", "8B8794"
local CHANNEL = "Creatures"

local WalkingVolcano = { busy = { Heave = true, Walk = true, Look = true, Daze = true }, out = "PeakStep" }
WalkingVolcano.kinds = {
	WalkingVolcano = {
		order = { "Body", "Crater", "Brows", "EyeL", "EyeR", "CheekL", "CheekR", "Mouth", "MouthOpen", "Hut", "Woods", "ArmL", "ArmR", "HandL", "HandR", "LegL", "LegR", "ShinL", "ShinR", "Smoke" },
		joints = { -- it stands. Its front is +Z, its left +X, the ground is 0
			Body = { V(0, 17, 0) }, Crater = { V(0, 46, 0), "Body" }, Brows = { V(0, 40.9, 11), "Body" }, EyeL = { V(3.2, 37.8, 11.4), "Body" }, EyeR = { V(-3.2, 37.8, 11.4), "Body" },
			CheekL = { V(6.6, 33.2, 12.6), "Body" }, CheekR = { V(-6.6, 33.2, 12.6), "Body" }, Mouth = { V(0, 32.4, 14.9), "Body" }, MouthOpen = { V(0, 32.4, 14.9), "Body" },
			ArmL = { V(16.8, 28.6, 1.4), "Body" }, ArmR = { V(-16.8, 28.6, 1.4), "Body" }, HandL = { V(18.6, 21.3, 15), "ArmL" }, HandR = { V(-18.6, 21.3, 15), "ArmR" }, Hut = { V(-15, 33, 6), "Body" }, Woods = { V(0, 34, 0), "Body" },
			LegL = { V(8, 17, 0), "Body" }, LegR = { V(-8, 17, 0), "Body" }, ShinL = { V(8, 9, 0), "LegL" }, ShinR = { V(-8, 9, 0), "LegR" }, Smoke = { V(0, 52, 0), "Crater" },
		},
		plain = {
			Body = { -- a cone of four steps
				{ V(36, 11, 33), V(0, 2, 0), ROCK, "Ball" }, { V(11, 32, 32), V(0, 5, 0), ROCK, "Cylinder", CFrame.Angles(0, 0, math.pi / 2) }, { V(9, 25, 25), V(0, 14, 0), ROCK, "Cylinder", CFrame.Angles(0, 0, math.pi / 2) },
				{ V(9, 19, 19), V(0, 21, 0), DARK, "Cylinder", CFrame.Angles(0, 0, math.pi / 2) }, { V(5, 14, 14), V(0, 27, 0), DARK, "Cylinder", CFrame.Angles(0, 0, math.pi / 2) },
				{ V(0.8, 32.4, 32.4), V(0, 3, 0), HOT, "Neon", CFrame.Angles(0, 0, math.pi / 2) }, { V(22, 0.7, 1), V(0, 11, 12.3), HOT, "Neon" },
				{ V(12, 5, 15), V(8, 24, -3), SNOW, "Ball" }, { V(12, 5, 15), V(-8, 24, -3), SNOW, "Ball" }, { V(14, 3, 10), V(0, 17, -11), SNOW, "Ball" },
			},
			Crater = { { V(2, 13, 13), V(0, 0, 0), DARK, "Cylinder", CFrame.Angles(0, 0, math.pi / 2) }, { V(0.6, 11, 11), V(0, 1, 0), HOT, "Neon", CFrame.Angles(0, 0, math.pi / 2) }, { V(3, 2.4, 3), V(1.6, 1.6, 1), GLOW, "Neon" } },
			Brows = { { V(5, 1.2, 1.4), V(3, 0, 0), DARK, nil, CFrame.Angles(0, 0, -0.35) }, { V(5, 1.2, 1.4), V(-3, 0, 0), DARK, nil, CFrame.Angles(0, 0, 0.35) } },
			EyeL = { { V(4, 3.6, 2.4), V(0, 0, 0), EYE, "Ball" }, { V(1.5, 1.9, 1), V(0.7, 0, 1), BLACK, "Ball" } }, EyeR = { { V(4, 3.6, 2.4), V(0, 0, 0), EYE, "Ball" }, { V(1.5, 1.9, 1), V(0.7, 0, 1), BLACK, "Ball" } },
			CheekL = { { V(7, 6.4, 5), V(0, 0, 0), CHEEK, "Ball" } }, CheekR = { { V(7, 6.4, 5), V(0, 0, 0), CHEEK, "Ball" } },
			Hut = { { V(6, 4, 5), V(0, 2, 0), LOG }, { V(7, 1, 6), V(0, 4.4, 0), SNOW } }, Woods = { { V(3, 7, 3), V(-12, 1, -4), PINE, "Ball" }, { V(3, 6, 3), V(12, 2, 2), PINE, "Ball" }, { V(3, 7, 3), V(13, 0, -5), PINE, "Ball" } },
			MouthOpen = { { V(5.6, 7, 3), V(0, -0.8, -0.6), CHEEK, "Ball" }, { V(3.4, 4.8, 1.4), V(0, -0.8, 0.6), BLACK, "Ball" } },
			Mouth = { { V(3.4, 1, 1), V(0, 0, 0), BLACK }, { V(0.9, 3.4, 0.9), V(-1.6, -1.8, 0.4), HOT, "Neon" } },
			ArmL = { { V(7, 9, 17), V(3, -4, 6), ROCK, "Ball" } }, ArmR = { { V(7, 9, 17), V(-3, -4, 6), ROCK, "Ball" } },
			HandL = { { V(13, 7, 5), V(-6, 0, 4), DARK, "Ball" } }, HandR = { { V(13, 7, 5), V(6, 0, 4), DARK, "Ball" } },
			LegL = { { V(10, 11, 10), V(0, -4, 0), ROCK, "Ball" } }, LegR = { { V(10, 11, 10), V(0, -4, 0), ROCK, "Ball" } },
			ShinL = { { V(10, 10, 10), V(0, -3, 0), DARK, "Ball" }, { V(11, 4, 14), V(0, -7, 1.6), ROCK, "Ball" } }, ShinR = { { V(10, 10, 10), V(0, -3, 0), DARK, "Ball" }, { V(11, 4, 14), V(0, -7, 1.6), ROCK, "Ball" } },
			Smoke = { { V(13, 8, 13), V(0, 1, 0), SMOKE, "Ball" }, { V(9, 7, 9), V(6, 3, 2), SMOKE, "Ball" }, { V(10, 7, 10), V(-5, 4, -2), SMOKE, "Ball" } },
		},
	},
} :: any

local ANKLE = V(0, -9, 0) -- from the joint of the shin to its sole

local function ease(from: number, to: number, speed: number, dt: number): number
	return from + (to - from) * (1 - math.exp(-speed * dt))
end
local function wrap(angle: number): number
	return (angle + math.pi) % (math.pi * 2) - math.pi
end
local function thump(at: Vector3, strength: number, far: number)
	MoodController.Thump(math.clamp(strength * (1 - (workspace.CurrentCamera.CFrame.Position - at).Magnitude / far), 0, 1))
end

-- What it spits, from its mouth to the ring on the ground.
local function blobs(now: any, time: number)
	local own, map, index = now.own, now.part.Parent, now.part:GetAttribute("Index")
	own.blobs = own.blobs or {}
	for _, zone in if map then map:GetChildren() else {} do
		if zone.Name == "Zone" and zone:GetAttribute("Kind") == "Spew" and zone:GetAttribute("Giant") == index and not own.blobs[zone] and time < (zone:GetAttribute("Lands") or 0) then
			local part = Instance.new("Part")
			part.Name, part.Shape, part.Size = "Lump", Enum.PartType.Ball, Vector3.one * 4.6
			part.Color, part.Material = Color3.fromHex(HOT), Enum.Material.Neon
			part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow, part.Parent = true, false, false, false, false, workspace
			own.blobs[zone] = { part = part, start = math.max(time, (zone:GetAttribute("Lands") :: number) - 1.5) }
			Sfx.at(now.at + Vector3.yAxis * 30, "PeakBurp", 1, 170, 0.9 + math.random() * 0.2, CHANNEL)
		end
	end
	for zone, one in own.blobs do
		local lands = zone:GetAttribute("Lands") or 0
		if not zone.Parent or time >= lands then
			one.part:Destroy()
			own.blobs[zone] = nil
		else
			local t = math.clamp((time - one.start) / math.max(0.1, lands - one.start), 0, 1)
			local from = now.rig.joints.Mouth.frame.Position
			from = if from.Y < -400 then now.at + Vector3.yAxis * 30 else from
			one.part.CFrame = CFrame.new(from:Lerp((zone :: BasePart).Position, t) + Vector3.yAxis * 18 * 4 * t * (1 - t))
			one.part.Transparency = if t <= 0 then 1 else 0
		end
	end
end

-- A puddle that is cold again.
local function lakes(now: any, time: number)
	local own, map, index = now.own, now.part.Parent, now.part:GetAttribute("Index")
	own.lakes = own.lakes or {}
	for _, zone in if map then map:GetChildren() else {} do
		if zone.Name == "Zone" and zone:GetAttribute("Kind") == "Lava" and zone:GetAttribute("Giant") == index and not own.lakes[zone] then
			own.lakes[zone] = { at = zone.Position, over = (zone:GetAttribute("Lands") or 0) + (zone:GetAttribute("Lasts") or 0) }
		end
	end
	for zone, lake in own.lakes do
		if time >= lake.over and not lake.told then
			lake.told = true
			if time < lake.over + 0.5 then
				Sfx.at(lake.at, "PeakSteam", 0.5, 60, 0.9 + math.random() * 0.2, CHANNEL)
			end
		end
		if not zone.Parent then
			own.lakes[zone] = nil
		end
	end
end

function WalkingVolcano.part(now: any)
	HugeFxVolcano.gone(now)
	for _, one in now.own.blobs or {} do
		one.part:Destroy()
	end
end

function WalkingVolcano.changed(now: any, mode: string)
	local at, own = now.at + Vector3.yAxis * 28, now.own
	local was = own.was -- nothing for somebody who comes late
	own.was = mode
	own.hics = nil
	if mode == "Heave" then
		own.hics = if was then { at = now.clock + 2.6, told = 0 } else nil
		Sfx.at(at, "PeakHeave", 1, 260, 1, CHANNEL)
	elseif mode == "Sit" then
		Sfx.at(at, "PeakSpew", 1, 320, 1, CHANNEL)
	elseif mode == "Daze" then
		Sfx.at(at, "PeakDizzy", 1, 240, 1, CHANNEL)
	elseif mode == "Nap" and was == "Daze" then -- over it goes, onto its back
		Sfx.at(now.at + Vector3.yAxis * 6, "PeakFall", 1, 300, 1, CHANNEL)
	elseif mode == "Lean" then
		Sfx.at(at, "PeakRumble", 1, 220, 1, CHANNEL)
	end
end

function WalkingVolcano.draw(now: any, time: number, dt: number)
	local rig, part, mode, scale, own = now.rig, now.part, now.mode, now.scale, now.own
	blobs(now, time)
	lakes(now, time)
	if mode == "Away" then
		for _, name in rig.order do
			HugeArt.hide(rig, name)
		end
		own.feet = nil
		HugeFxVolcano.step(now, time, mode)
		return
	end
	local goal, turn = part.Position, math.atan2(part.CFrame.LookVector.X, part.CFrame.LookVector.Z)
	if not own.feet then
		now.at, now.yaw = goal, turn
		own.feet = {}
		for i = 1, 2 do
			local at = part:GetAttribute("Leg" .. i) or goal
			own.feet[i] = { at = at, from = at, lands = 0 }
		end
	end
	local map, index = part.Parent, part:GetAttribute("Index")
	for _, zone in if map then map:GetChildren() else {} do
		if zone.Name == "Zone" and zone:GetAttribute("Kind") == "Squash" and zone:GetAttribute("Giant") == index then
			local foot, lands = own.feet[zone:GetAttribute("Foot") or 1], zone:GetAttribute("Lands") or 0
			if lands > foot.lands then
				foot.from, foot.to, foot.lands = foot.at, zone.Position, lands
			end
		end
	end
	now.at = if (now.at - goal).Magnitude > 60 then goal else now.at:Lerp(goal, 1 - math.exp(-1.3 * dt))
	now.yaw += wrap(turn - now.yaw) * (1 - math.exp(-2.4 * dt))
	local tilt = 0
	for i, foot in own.feet do
		if foot.to then
			local p = math.clamp(1 - (foot.lands - time) / 1.1, 0, 1)
			foot.at = foot.from:Lerp(foot.to, p * p * (3 - 2 * p)) + Vector3.yAxis * 8 * scale * math.sin(p * math.pi)
			tilt += (if i == 1 then -1 else 1) * math.sin(p * math.pi) * 0.08
			if p >= 1 then
				foot.at, foot.to = foot.to, nil
				thump(foot.at, 1, 170)
			end
		end
	end
	local sits, naps = mode == "Sit", mode == "Nap"
	local clock, turned = now.clock, if mode == "Daze" then 1 else part:GetAttribute("Turned") or 0
	now.lift = ease(now.lift, if sits or naps then -11 * scale else 0, if naps then 5 else 2.2, dt)
	now.lean = ease(now.lean, if naps then 1 else 0, 4, dt) -- flat on its back
	-- The fuller, the rounder its cheeks.
	local sick = if mode == "Heave" then 1 elseif sits then 0 else math.clamp((time - (part:GetAttribute("Since") or time)) / 24, 0, 0.7)
	own.sick = ease(own.sick or 0, sick, if sits then 8 else 2, dt)
	local gulp = if mode == "Heave" then math.sin(clock * 9) * 0.06 else 0
	local wobble = turned * 0.16
	local root = CFrame.new(now.at + Vector3.yAxis * (now.lift + math.sin(clock * 1.5) * 0.3)) * CFrame.Angles(0, now.yaw, 0) * GearFx.stagger(part)
	local body = root * HugeArt.rest(rig, "Body") * CFrame.Angles(-now.lean * 0.9 + gulp + math.sin(clock * 3.1) * wobble, 0, tilt + math.cos(clock * 2.7) * wobble)
	HugeArt.set(rig, "Body", body)
	HugeArt.hang(rig, "Crater", CFrame.new(0, math.abs(gulp) * 12, 0))
	HugeArt.hang(rig, "Brows", CFrame.new(0, own.sick * 0.8 * scale, 0))
	local look = part:GetAttribute("Look") :: Vector3?
	local side = if look then math.clamp(wrap(math.atan2(look.X, look.Z) - now.yaw), -0.9, 0.9) else 0
	for i, name in { "EyeL", "EyeR" } do
		HugeArt.hang(rig, name, CFrame.Angles(0, side * 0.5, if turned > 0.3 then clock * (4 + turned * 9) * (if i == 1 then 1 else -1) else 0))
	end
	for i, name in { "CheekL", "CheekR" } do
		local way = if i == 1 then 1 else -1
		HugeArt.hang(rig, name, CFrame.new(way * own.sick * 1.6 * scale, math.sin(clock * 6) * own.sick * 0.2, own.sick * 1.4 * scale))
	end
	-- Shut, with something running out of a corner, and wide open for as long as something comes out.
	local spits = false
	for _, one in own.blobs do
		spits = spits or (time >= one.start and time < one.start + 0.55)
	end
	HugeArt.hang(rig, if spits then "MouthOpen" else "Mouth", CFrame.new(0, if mode == "Heave" then math.sin(clock * 20) * 0.15 else 0, 0))
	HugeArt.hide(rig, if spits then "Mouth" else "MouthOpen")
	HugeArt.hang(rig, "Hut")
	HugeArt.hang(rig, "Woods")
	-- Both hands on its belly, which is how they are modelled, and in the air while it is dizzy.
	local swing = math.sin(clock * 1.65)
	for i, side_ in { "L", "R" } do
		local way = if i == 1 then 1 else -1
		local up = math.max(turned, now.lean * 0.6)
		HugeArt.hang(rig, "Arm" .. side_, CFrame.Angles(-up * 1.3 + swing * way * 0.03, way * (0.05 + swing * 0.04 + up * 0.35), way * up * 0.35))
		HugeArt.hang(rig, "Hand" .. side_, CFrame.Angles(0, way * (up * 0.9 - own.sick * 0.04), math.sin(clock * 6 + i) * up * 0.2))
		local hip = body * HugeArt.rest(rig, "Leg" .. side_)
		if now.lift < -4 or now.lean > 0.3 then -- stretched out in front of it
			rig.joints["Leg" .. side_].frame = hip * CFrame.Angles(-1.35, way * 0.2, 0)
			rig.joints["Shin" .. side_].frame = hip * CFrame.Angles(-1.35, way * 0.2, 0) * CFrame.new(0, -8 * scale, 0) * CFrame.Angles(0.3 + math.sin(clock * 2 + i) * 0.1, 0, 0)
		else
			HugeArt.leg(rig, "Leg" .. side_, "Shin" .. side_, hip, own.feet[i].at, root:VectorToWorldSpace(Vector3.zAxis), ANKLE)
		end
	end
	HugeArt.hang(rig, "Smoke", CFrame.new(math.sin(clock * 0.5) * 1.5, math.sin(clock * 0.8) + own.sick * 4, 0) * CFrame.Angles(0, clock * 0.3, 0))
	if not own.light then -- its crater lights the smoke and the snow
		local light, rim, spot = Instance.new("PointLight"), rig.joints.Crater.pieces[1], Instance.new("Attachment")
		light.Color, light.Brightness, light.Range, light.Shadows = Color3.fromHex("FF8A3A"), 2, math.min(60, 26 * scale), false
		light.Parent, spot.Parent = spot, rim.part
		spot.CFrame = rim.at:Inverse() * CFrame.new(0, 6 * scale, 0)
		own.light = light
	end
	local hics = own.hics
	local when = hics and HugeFxVolcano.Hiccups[hics.told + 1]
	if hics and when and clock >= hics.at + when then -- each of them a little higher and louder
		hics.told += 1
		Sfx.at(rig.joints.Crater.frame.Position, "PeakHic", 0.55 + hics.told * 0.07, 200, 0.88 + hics.told * 0.06, CHANNEL)
	end
	if clock >= now.nextAt then
		now.nextAt = clock + (if naps then 5 else 7)
		Sfx.at(now.at + Vector3.yAxis * 24, if naps then "PeakSnore" else "PeakRumble", if naps then 0.8 else 0.45, 120, 1, CHANNEL)
	end
	HugeFxVolcano.step(now, time, mode)
end

return WalkingVolcano
