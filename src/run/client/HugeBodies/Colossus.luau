--!strict
-- How the stone colossus looks and moves: a hill with a camp on top that folds up over its own legs, and the rocks that roll off it.
-- Plain blocks until its model is there. Everything is placed by the names of its joints, see HugeArt and HugeController.
-- Space of the model: it sits. Its front is +Z, its left +X, the ground is 0, and the grass of the camp is at 24.
local Client = script.Parent.Parent
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GearFx = require(Client:WaitForChild("GearFx"))
local Huge = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Huge"))
local HugeArt = require(Client:WaitForChild("HugeArt"))
local HugeFx = require(Client:WaitForChild("HugeFx"))
local HugeFxColossus = require(Client:WaitForChild("HugeFxColossus"))
local MoodController = require(Client:WaitForChild("Controllers"):WaitForChild("MoodController"))
local Poses = require(Client:WaitForChild("Poses"))
local Sfx = require(Client:WaitForChild("Sfx"))

local V = Vector3.new
local ROCK, DARK, MOSS, WOOD, CLOTH, GOLD, EYE = "8C8A86", "6F6D6A", "6E8F3A", "7A5636", "D9C39A", "E8C45A", "7FF0C4"
local CHANNEL = "Creatures"

local Colossus = { pose = Poses.Bench, busy = { Wake = true, Walk = true, Sit = true }, out = "ColossusStep" }
Colossus.kinds = {
	Colossus = {
		order = { "Body", "Head", "Lids", "ArmL", "ArmR", "HandL", "HandR", "LegL", "LegR", "ShinL", "ShinR", "Ladder", "Chest" },
		joints = { -- legs and arms as they are when it stands, hanging down. Sitting, they are bent
			Body = { V(0, 8, 0) }, Head = { V(0, 22, 9), "Body" }, Lids = { V(0, 26, 13.6), "Head" },
			ArmL = { V(12, 20, 3), "Body" }, ArmR = { V(-12, 20, 3), "Body" }, HandL = { V(14, 8, 5), "ArmL" }, HandR = { V(-14, 8, 5), "ArmR" },
			LegL = { V(7, 8, 1), "Body" }, LegR = { V(-7, 8, 1), "Body" }, ShinL = { V(8, -7, 2), "LegL" }, ShinR = { V(-8, -7, 2), "LegR" },
			Ladder = { V(0, 24, -12), "Body" }, Chest = { V(6, 24.6, -5), "Body" },
		},
		plain = {
			Body = {
				{ V(27, 22, 25), V(0, 4, -1), ROCK, "Ball" }, { V(24, 5, 22), V(0, 13.6, -2), MOSS, "Ball" }, { V(20, 1, 18), V(0, 15.6, -2), MOSS },
				{ V(6, 0.5, 1.6), V(-4, 17.2, -4), WOOD }, { V(6, 1.6, 0.4), V(-4, 18.2, -4.8), WOOD }, { V(5, 4, 5), V(6, 17.8, 2), CLOTH, "Wedge" },
				{ V(1, 5, 1), V(-8, 18.4, 3), WOOD }, { V(5, 8, 5), V(-8, 23, 3), "4F7A43", "Ball" }, { V(1, 4, 1), V(8, 18, -7), WOOD }, { V(4, 7, 4), V(8, 22, -7), "4F7A43", "Ball" },
			},
			Head = { { V(13, 11, 11), V(0, 2, 0), ROCK, "Ball" }, { V(11, 3, 9), V(0, 7, -1), MOSS, "Ball" }, { V(8, 7, 5), V(0, -3, 4), MOSS, "Ball" }, { V(1.8, 1.8, 1), V(2.6, 3, 4.8), EYE, "Neon" }, { V(1.8, 1.8, 1), V(-2.6, 3, 4.8), EYE, "Neon" } },
			Lids = { { V(8, 2.6, 1.6), V(0, 0, 0), DARK } },
			ArmL = { { V(8, 12, 8), V(1, -4, 0), ROCK, "Ball" } }, ArmR = { { V(8, 12, 8), V(-1, -4, 0), ROCK, "Ball" } },
			HandL = { { V(8, 9, 8), V(0, -2, 0), DARK, "Ball" } }, HandR = { { V(8, 9, 8), V(0, -2, 0), DARK, "Ball" } },
			LegL = { { V(9, 18, 10), V(0.5, -7, 0.5), ROCK, "Ball" } }, LegR = { { V(9, 18, 10), V(-0.5, -7, 0.5), ROCK, "Ball" } },
			ShinL = { { V(8, 16, 8), V(0, -6, 0), ROCK, "Ball" }, { V(10, 4, 13), V(0, -12.2, 2), DARK, "Ball" } }, ShinR = { { V(8, 16, 8), V(0, -6, 0), ROCK, "Ball" }, { V(10, 4, 13), V(0, -12.2, 2), DARK, "Ball" } },
			Ladder = { { V(0.4, 24, 0.4), V(1.2, -12, -1.5), WOOD }, { V(0.4, 24, 0.4), V(-1.2, -12, -1.5), WOOD }, { V(2.6, 0.4, 0.4), V(0, -4, -1.5), WOOD }, { V(2.6, 0.4, 0.4), V(0, -8, -1.5), WOOD }, { V(2.6, 0.4, 0.4), V(0, -12, -1.5), WOOD }, { V(2.6, 0.4, 0.4), V(0, -16, -1.5), WOOD }, { V(2.6, 0.4, 0.4), V(0, -20, -1.5), WOOD } },
			Chest = { { V(4, 2.4, 2.6), V(0, 1.2, 0), WOOD }, { V(3.4, 0.6, 2), V(0, 2.5, 0), GOLD } },
		},
	},
}

local ANKLE = V(0, -14, 0) -- from the joint of the shin to its sole

local function ease(from: number, to: number, speed: number, dt: number): number
	return from + (to - from) * (1 - math.exp(-speed * dt))
end
local function wrap(angle: number): number
	return (angle + math.pi) % (math.pi * 2) - math.pi
end
local function thump(at: Vector3, strength: number, far: number)
	MoodController.Thump(math.clamp(strength * (1 - (workspace.CurrentCamera.CFrame.Position - at).Magnitude / far), 0, 1))
end

-- The rocks on their way. Each zone called Roll has one.
local function rocks(now: any, time: number)
	local own, map = now.own, now.part.Parent
	own.rocks = own.rocks or {}
	for _, zone in if map then map:GetChildren() else {} do
		if zone.Name == "Zone" and zone:GetAttribute("Kind") == "Roll" and zone:GetAttribute("Giant") == now.part:GetAttribute("Index") and not own.rocks[zone] and time < (zone:GetAttribute("Lands") or 0) then
			local radius = zone:GetAttribute("Radius") or 4
			local part = HugeFxColossus.boulder(radius * 1.9)
			if not part then
				local ball = Instance.new("Part")
				ball.Shape, ball.Size = Enum.PartType.Ball, Vector3.one * radius * 1.9
				ball.Color, ball.Material = Color3.fromHex(ROCK), Enum.Material.Slate
				part = ball
			end
			local rock = part :: BasePart
			rock.Name, rock.Anchored, rock.CanCollide, rock.CanTouch, rock.CanQuery, rock.Parent = "Rock", true, false, false, false, workspace
			local way, path = (zone:GetAttribute("To") or zone.Position) - zone.Position, {}
			local steps = math.clamp(math.ceil(way.Magnitude / 6), 2, 9)
			for i = 0, steps do -- where the ground really is along its way
				path[i + 1] = HugeFx.level(zone.Position + way * i / steps)
			end
			own.rocks[zone] = { part = rock, size = radius * 1.9, path = path, from = now.at + Vector3.yAxis * (Huge.Stone.top + Huge.Stone.legs * 0.6), start = time, fx = HugeFxColossus.roll(now, path, zone:GetAttribute("Lands"), zone:GetAttribute("Lasts") or 1, radius) }
		end
	end
	for zone, rock in own.rocks do
		local lands, lasts, to = zone:GetAttribute("Lands"), zone:GetAttribute("Lasts") or 1, zone:GetAttribute("To")
		if not zone.Parent or time > lands + lasts then
			if not zone.Parent and time < lands then -- it was called off
				GearFx.stop(rock.fx)
			end
			rock.part:Destroy()
			own.rocks[zone] = nil
		elseif time < lands then -- off its shoulder
			local t = math.clamp((time - rock.start) / (lands - rock.start), 0, 1)
			rock.part.CFrame = CFrame.new(rock.from:Lerp(rock.path[1] + Vector3.yAxis * rock.size / 2, t * t) + Vector3.yAxis * math.sin(t * math.pi) * 4) * CFrame.Angles(t * 2.4, 0, t * 0.9)
		else
			if not rock.rolls then
				rock.rolls = true
				Sfx.at(zone.Position, "ColossusRock", 1, 160, 0.9 + math.random() * 0.2, CHANNEL)
				thump(zone.Position, 0.5, 80)
			end
			local t, way = (time - lands) / lasts, to - zone.Position
			local size = rock.size
			local along = math.clamp(t, 0, 1) * (#rock.path - 1)
			local i = math.min(math.floor(along), #rock.path - 2)
			rock.part.CFrame = CFrame.new(rock.path[i + 1]:Lerp(rock.path[i + 2], along - i) + Vector3.yAxis * (size / 2 + math.abs(math.sin(t * 14)) * 0.8)) * CFrame.fromAxisAngle(Vector3.yAxis:Cross(way.Unit), way.Magnitude * t / (size / 2))
		end
	end
end

function Colossus.part(now: any)
	for _, rock in now.own.rocks or {} do
		rock.part:Destroy()
		GearFx.stop(rock.fx)
	end
	HugeFxColossus.gone(now)
end

function Colossus.changed(now: any, mode: string)
	if mode ~= "Sleep" then
		HugeFxColossus.awake(now)
	end
	if mode == "Wake" then
		Sfx.at(now.at, "ColossusWake", 1, 240, 1, CHANNEL)
		if not now.own.away and now.own.feet then
			HugeFxColossus.wake(now)
		end
	elseif mode == "Reach" then
		Sfx.at(now.at, "ColossusWake", 1, 200, 1.1, CHANNEL)
	end
end

function Colossus.draw(now: any, time: number, dt: number)
	local rig, part, mode, scale, own = now.rig, now.part, now.mode, now.scale, now.own
	rocks(now, time)
	if mode == "Away" then
		for _, name in rig.order do
			HugeArt.hide(rig, name)
		end
		if not own.away then
			HugeFxColossus.gone(now)
		end
		own.away = true
		return
	end
	if own.away or not own.feet then
		own.away = nil
		now.at, now.yaw = part.Position, math.atan2(part.CFrame.LookVector.X, part.CFrame.LookVector.Z)
		own.feet = {}
		for i = 1, 2 do
			local at = part:GetAttribute("Leg" .. i) or part.Position
			own.feet[i] = { at = at, from = at, lands = 0 }
		end
	end
	local map, index = part.Parent, part:GetAttribute("Index")
	for _, zone in if map then map:GetChildren() else {} do
		if zone.Name == "Zone" and zone:GetAttribute("Kind") == "Stomp" and zone:GetAttribute("Giant") == index then
			local foot, lands = own.feet[zone:GetAttribute("Foot") or 1], zone:GetAttribute("Lands") or 0
			if lands > foot.lands then
				foot.from, foot.to, foot.lands = foot.at, zone.Position, lands
			end
		elseif zone.Name == "Zone" and (zone:GetAttribute("Kind") == "Sit" or zone:GetAttribute("Kind") == "Lean") and zone:GetAttribute("Giant") == index and (zone:GetAttribute("Lands") or 0) > (own.sat or 0) then
			own.sat = zone:GetAttribute("Lands")
			HugeFxColossus.sit(now, zone.Position, own.sat, zone:GetAttribute("Radius") or Huge.Stone.bottom, zone:GetAttribute("Kind") == "Lean")
		end
	end
	local stands = mode == "Walk"
	now.lift = ease(now.lift, if stands then Huge.Stone.legs * scale elseif mode == "Wake" then 1.5 else 0, if mode == "Sit" then 2.2 else 1.6, dt)
	local goal = part.Position
	now.at = if (now.at - goal).Magnitude > 60 then goal else now.at:Lerp(goal, 1 - math.exp((if stands then -1.3 else -5) * dt))
	now.yaw += wrap(math.atan2(part.CFrame.LookVector.X, part.CFrame.LookVector.Z) - now.yaw) * (1 - math.exp(-1.6 * dt))
	local tilt = 0
	for i, foot in own.feet do
		if foot.to then
			local p = math.clamp(1 - (foot.lands - time) / 1.1, 0, 1)
			foot.at = foot.from:Lerp(foot.to, p * p * (3 - 2 * p)) + Vector3.yAxis * 9 * scale * math.sin(p * math.pi)
			tilt += (if i == 1 then -1 else 1) * math.sin(p * math.pi) * 0.07
			if p >= 1 then
				foot.at, foot.to = foot.to, nil
				thump(foot.at, 1, 170)
				HugeFxColossus.step(now, i, foot.at)
			end
		elseif not stands then
			local at = part:GetAttribute("Leg" .. i)
			foot.at = if at then foot.at:Lerp(at, 1 - math.exp(-4 * dt)) else foot.at
		end
	end
	local sleeps = mode == "Sleep"
	local breath = math.sin(now.clock * (if sleeps then 1 else 1.6)) * (if sleeps then 0.35 else 0.12)
	local shake = if mode == "Wake" then math.sin(now.clock * 31) * 0.012 else 0
	local root = CFrame.new(now.at + Vector3.yAxis * (now.lift + breath)) * CFrame.Angles(0, now.yaw, 0) * GearFx.stagger(part)
	local body = root * HugeArt.rest(rig, "Body") * CFrame.Angles(shake, 0, tilt + shake)
	rig.joints.Body.frame = body
	own.up = body -- for its guests
	-- While it is a hill, its head hangs on its chest and its eyes are shut.
	local hides = mode == "Still" or sleeps
	now.look = ease(now.look, if hides then 0.5 else 0.05, 2, dt)
	HugeArt.hang(rig, "Head", CFrame.Angles(now.look, math.sin(now.clock * 0.6) * (if hides then 0 else 0.3), 0))
	now.shut = ease(now.shut, if hides then 1 elseif now.clock % 4.7 < 0.2 then 1 else 0, 9, dt)
	HugeArt.hang(rig, "Lids", CFrame.new(0, 3.4 * (1 - now.shut) * scale, 0))
	HugeFxColossus.eyes(now)
	if sleeps then
		HugeFxColossus.sleep(now)
	end
	-- Its arms: folded over its knees, swinging as it walks, and one through the wall of a building.
	local reach = mode == "Reach" or mode == "Hand" or mode == "Lift"
	now.lean = ease(now.lean, if reach then (if mode == "Lift" then 2.2 else 0.95) elseif stands then 0 else 0.85, 3, dt)
	local swing = if stands then math.sin(now.clock * 1.65) * 0.3 else 0
	HugeArt.hang(rig, "ArmR", CFrame.Angles(-now.lean + swing, 0, 0))
	HugeArt.hang(rig, "HandR", CFrame.Angles(if reach then -0.35 else -0.4, 0, 0))
	HugeArt.hang(rig, "ArmL", CFrame.Angles(-(if reach then 0.3 else now.lean) - swing, 0, 0))
	HugeArt.hang(rig, "HandL", CFrame.Angles(-0.4, 0, 0))
	for i, side in { "L", "R" } do
		if now.lift > 3 then
			local hip = body * HugeArt.rest(rig, "Leg" .. side)
			HugeArt.leg(rig, "Leg" .. side, "Shin" .. side, hip, own.feet[i].at, root:VectorToWorldSpace(Vector3.zAxis), ANKLE)
		else -- folded in front of its belly: the thigh lies, and the foot stands
			local hip = body * HugeArt.rest(rig, "Leg" .. side)
			rig.joints["Leg" .. side].frame = hip * CFrame.Angles(-1.9, 0, 0)
			rig.joints["Shin" .. side].frame = root * CFrame.new((if side == "L" then 8.5 else -8.5) * scale, 14 * scale, 15 * scale)
		end
	end
	HugeArt.hang(rig, "Ladder", CFrame.Angles(math.sin(now.clock * 1.7) * (if stands then 0.12 else 0.01), 0, 0))
	now.door = ease(now.door, if sleeps then 1 else 0, 3, dt) -- its chest falls over while it sleeps
	HugeArt.hang(rig, "Chest", CFrame.Angles(0, 0, -1.4 * now.door))
	local rap = part:GetAttribute("Knock") or 0
	if rap > now.knock then
		now.knock = rap
		Sfx.at(now.at + Vector3.yAxis * 20, "ColossusScratch", 0.9, 90, 1, CHANNEL)
		HugeFxColossus.scratch(now)
	end
	if (sleeps or mode == "Still") and now.clock >= now.nextAt then -- whoever listens hears that the hill hums
		now.nextAt = now.clock + 7
		Sfx.at(now.at + Vector3.yAxis * 8, "ColossusHum", if sleeps then 0.8 else 0.25, if sleeps then 90 else 40, 1, CHANNEL)
	elseif mode == "Wake" then
		thump(now.at, 0.5, 70)
	end
end

-- On the bench, side by side, with the view behind it. The bench stands at 25.9 above the ground it sits on, and the body is at 8.
function Colossus.seat(now: any, player: Player): CFrame?
	local body = now.own.up
	return body and body * CFrame.new(((player.UserId % Huge.Stone.seats) - 1.5) * Huge.Stone.apart * now.scale, (Huge.Stone.bench - 8) * now.scale + 1.7, -1.6 * now.scale)
end

return Colossus
