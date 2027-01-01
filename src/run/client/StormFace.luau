--!strict
-- The pompous old removal man that the tornado is made of: a face on the upper half of the funnel, two cloud hands on arms of wind, a belt and
-- a traffic cone. StormController says where he stands and what happens, this decides his mood and where every piece of him goes.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CreatureArt = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("CreatureArt"))

local StormFace = {}

local V, CF, turn = Vector3.new, CFrame.new, CFrame.Angles
local TALL = 12.7 -- how high he is modelled, with his cone
local INDOORS = 11.6 -- how high he may be under a roof, because the lowest ceiling is at 12 and would hide his face
local CHIN, CROWN = 5.5, 13 -- between these heights the funnel has no body of its own, because the head is there
local AWAY = CFrame.new(0, -500, 0)
local ARMS, FEWER = 4, 3 -- whirls of one arm, and on a phone
local SHOUTS, SUCKS, HOLDS = 1.6, 1.3, 7 -- seconds
local WOOD = Color3.fromHex("B0703A")
local ASKEW = V(0, 0.6, -0.8) -- no arm ever points this way, so it can tell the sides of each whirl
local HEAD = { "Head", "Shout", "Suck", "EyeL", "EyeR", "PupilL", "PupilR", "Lids", "BrowL", "BrowR", "Nose", "Moustache", "Cone" }
local WHIRLS = { L = { "L1", "L2", "L3", "L4" }, R = { "R1", "R2", "R3", "R4" } }
local REST = { HandL = true, HandR = true, Fist = true, Belt = true, Waist = true, Chest = true } -- his own body hides where the arms begin, because the dust stays behind him
-- What he holds up in his fist: a chair in the colour of something he took. Size and place, seen from the fist.
local CHAIR = { { V(1.9, 0.24, 1.7), V(0, 0, 0) }, { V(1.9, 1.9, 0.22), V(0, 1.05, -0.74) }, { V(0.22, 1.7, 0.22), V(0.8, -0.9, 0.7) }, { V(0.22, 1.7, 0.22), V(-0.8, -0.9, 0.7) }, { V(1.8, 1.7, 0.2), V(0, -0.9, -0.74) } }

export type Mood = "Glare" | "Suck" | "Shout" | "Tired"
export type Face = {
	parts: { BasePart }, at: { string }, offset: { CFrame }, slots: { [string]: CFrame }, scale: number, push: number, arms: number, joints: any,
	yaw: number?, tired: number, suck: number, shout: number, eyeYaw: number, eyePitch: number, sucksTill: number, shoutsTill: number, holdsTill: number, chair: { BasePart },
}
-- eye: the foot of the funnel. lean: where the wind bends it at the height of the face. look: where he goes. target: whom he watches
export type Scene = { eye: Vector3, lean: Vector3, look: Vector3, target: Vector3?, now: number, dt: number, spin: number, down: boolean, calm: boolean }

-- How large he is in studs for each stud of his model.
function StormFace.scale(high: number, small: boolean): number
	return (if small then INDOORS else high) / TALL
end

-- Whether the head is at this height, so that the funnel leaves room for it.
function StormFace.covers(scale: number, height: number): boolean
	return height > CHIN * scale and height < CROWN * scale
end

function StormFace.mood(face: Face, now: number, down: boolean): Mood
	return if down then "Tired" elseif now < face.shoutsTill then "Shout" elseif now < face.sucksTill then "Suck" else "Glare"
end

-- Something is on its way into his mouth. color: of what he took, which he may hold up afterwards.
function StormFace.Took(face: Face, now: number, color: string?)
	face.sucksTill = math.max(face.sucksTill, now + SUCKS)
	if color and now > face.holdsTill + HOLDS then
		face.holdsTill = now + SUCKS + HOLDS
		for _, part in face.chair do
			part.Color = Color3.fromHex(color):Lerp(WOOD, 0.35)
		end
	end
end

function StormFace.Shout(face: Face, now: number)
	face.shoutsTill = now + SHOUTS
end

-- high: of the whole funnel. radius: of the funnel at this height, so that face and belt always lie outside it.
function StormFace.make(high: number, small: boolean, few: boolean, radius: (number) -> number, quiet: (BasePart) -> ()): Face
	local scale, joints = StormFace.scale(high, small), CreatureArt.Kinds.Tornado.joints
	local arms = if few then FEWER else ARMS
	local face: Face = {
		parts = {}, at = {}, offset = {}, slots = {}, scale = scale, push = math.max(0, radius(8.75 * scale) + 0.5 - 2.6 * scale), arms = arms, joints = joints,
		tired = 0, suck = 0, shout = 0, eyeYaw = 0, eyePitch = 0, sucksTill = 0, shoutsTill = 0, holdsTill = -HOLDS, chair = {},
	}
	local function add(part: BasePart, slot: string, offset: CFrame)
		quiet(part)
		table.insert(face.parts, part)
		table.insert(face.at, slot)
		table.insert(face.offset, offset)
	end
	local function piece(name: string, slot: string, size: Vector3)
		for _, item in CreatureArt.pieces("Tornado", name) do
			item.part.Size *= size
			add(item.part, slot, CF((item.at.Position - joints[name].at) * size))
		end
	end
	for _, name in HEAD do
		piece(name, name, Vector3.one * scale)
	end
	for name in REST do
		local wide = if name == "Belt" then math.max(scale, (radius(joints.Belt.at.Y * scale) + 0.4) / 2.2) else scale
		piece(name, name, V(wide, scale, wide))
	end
	for _, side in { "L", "R" } do
		for i = 1, arms do
			local thick = scale * (1.06 - 0.2 * (i - 0.5) / arms)
			piece("Arm", WHIRLS[side][i], V(thick, scale * 1.05 * ARMS / arms, thick))
		end
	end
	for _, row in CHAIR do
		local part = Instance.new("Part")
		part.Size, part.Color, part.Material = row[1] * scale, WOOD, Enum.Material.Wood
		add(part, "Held", CF(row[2] * scale))
		table.insert(face.chair, part)
	end
	return face
end

-- Where everything goes, written into frames after the first ones. Nothing here makes a table.
function StormFace.draw(face: Face, scene: Scene, frames: { CFrame }, first: number)
	local now, dt, calm, slots, joints, k = scene.now, scene.dt, scene.calm, face.slots, face.joints, face.scale
	local mood = StormFace.mood(face, now, scene.down)
	local t, blend = now % 3600, 1 - math.exp(-(if calm then 3 else 6) * dt)
	face.tired += ((if mood == "Tired" then 1 else 0) - face.tired) * blend
	face.suck += ((if mood == "Suck" then 1 else 0) - face.suck) * blend
	face.shout += ((if mood == "Shout" then 1 else 0) - face.shout) * blend
	local tired, suck, shout, live = face.tired, face.suck, face.shout, if calm then 0.35 else 1
	local heading = math.atan2(scene.look.X, scene.look.Z)
	local before = face.yaw or heading
	local yaw = before + ((heading - before + math.pi) % (2 * math.pi) - math.pi) * (1 - math.exp(-1.6 * dt)) -- the short way round
	face.yaw = yaw
	local base = CF(scene.eye) * turn(0, yaw, 0)
	local leaned = CF(scene.eye + scene.lean) * turn(0, yaw, 0)

	-- The head, and all that sits on it
	local laugh = shout * live * math.sin(t * 21)
	local nod = 0.03 * live * math.sin(t * 1.3) + 0.12 * suck - 0.14 * shout + 0.05 * laugh + 0.3 * tired
	local neck: Vector3 = joints.Head.at
	local head = leaned * CF(0, (neck.Y + 0.1 * live * math.sin(t * 1.9) - 0.7 * tired) * k, face.push) * turn(nod, 0.3 * face.eyeYaw + 0.04 * live * math.sin(t * 0.9), 0.05 * live * math.sin(t * 1.1) + 0.1 * tired)
	local function on(name: string, x: number, y: number, z: number, bend: CFrame?)
		local spot = head * CF((joints[name].at - neck + V(x, y, z)) * k)
		slots[name] = if bend then spot * bend else spot
	end
	-- Both eyes watch the same spot.
	local wantYaw, wantPitch = 0, 0
	if scene.target and mood ~= "Tired" then
		local way = head:PointToObjectSpace(scene.target) - V(0, 2.8, 2.78) * k
		wantYaw = math.clamp(math.atan2(way.X, math.max(way.Z, 0.1)), -0.34, 0.34)
		wantPitch = math.clamp(math.atan2(-way.Y, math.sqrt(way.X * way.X + way.Z * way.Z)), -0.26, 0.3)
	elseif mood == "Tired" then
		wantPitch = 0.28
	end
	local quick = 1 - math.exp(-(if calm then 3 else 9) * dt)
	face.eyeYaw += (wantYaw - face.eyeYaw) * quick
	face.eyePitch += (wantPitch - face.eyePitch) * quick
	local gaze = turn(face.eyePitch, face.eyeYaw, 0)
	local blink = if not calm and t % 4.3 < 0.14 then 1 else 0
	local flutter = live * math.sin(t * 7.3)

	on("Head", 0, 0, 0)
	on("Nose", 0, (0.15 + 0.05 * flutter) * suck, 0.35 * suck)
	on("EyeL", 0, 0, 0)
	on("EyeR", 0, 0, 0)
	on("PupilL", 0, 0, 0, gaze)
	on("PupilR", 0, 0, 0, gaze)
	on("Lids", 0, 0, 0, turn(math.max(1.55 * blink, 1.05 * tired), 0, 0))
	local raise, tip = 0.3 * suck + 0.22 * shout + 0.3 * tired + 0.05 * flutter, 0.1 * suck - 0.8 * tired + 0.05 * flutter -- tip: how far the outer ends stand up
	on("BrowL", 0, raise, 0, turn(0, 0, tip))
	on("BrowR", 0, raise, 0, turn(0, 0, -tip))
	on("Moustache", 0, 0.3 * suck + 0.12 * shout - 0.2 * tired, 0.35 * suck, turn(0.06 * flutter + 0.14 * tired, 0, 0.04 * live * math.sin(t * 4.1)))
	on("Cone", 0.55 * tired, 0.25 * math.abs(laugh) - 0.45 * tired, 0.5 * tired, turn(0.3 * tired, 0, -0.5 * tired + 0.06 * live * math.sin(t * 2.3)))
	if mood == "Suck" then
		on("Suck", 0, 0, 0.12 * live * math.sin(t * 11))
		slots.Shout = AWAY
	else
		on("Shout", 0, 0, 0, turn(0.05 * live * math.sin(t * 1.7) + 0.1 * shout + 0.05 * laugh - 0.12 * tired, 0, 0))
		slots.Suck = AWAY
	end

	-- The hands hang beside it. While he takes something they reach for it in turn.
	local open = mood ~= "Glare" and mood ~= "Shout"
	for side = 1, -1, -2 do
		local fist = side == 1 and not open
		local name = if side == -1 then "HandR" elseif fist then "Fist" else "HandL"
		local grab = suck * math.max(0, math.sin(t * (if calm then 1.6 else 3.4) + side * 1.57))
		local rest: Vector3 = joints[name].at
		local at = rest + V(side * (-1.5 * grab - 1.1 * tired), 0.25 * live * math.sin(t * 1.7 + side) - 1.7 * grab + 1.3 * shout - 2.7 * tired, 2.5 * grab + 0.3 * shout + 0.4 * tired)
		if fist then
			at += V(0, 0.3 * live * math.sin(t * 2.6), 0)
		end
		slots[name] = leaned * CF(at * k) * turn(0.6 * grab + 0.35 * tired, 0, side * (0.08 * live * math.sin(t * 2.1 + side) + 0.25 * shout - 0.6 * tired))
		local from = V(side * 1.5, 5.3, -0.1) -- deep enough that the thin funnel of a phone hides where the arm begins
		local over = (from + at) / 2 + V(0, if fist then -0.85 else 0.5, 0)
		local whirls = if side == 1 then WHIRLS.L else WHIRLS.R
		for i = 1, face.arms do
			local u = (i - 0.5) / face.arms
			local spot = from * (1 - u) ^ 2 + over * (2 * u * (1 - u)) + at * u ^ 2
			local way = ((over - from) * (1 - u) + (at - over) * u).Unit
			slots[whirls[i]] = leaned * CFrame.fromMatrix(spot * k, way:Cross(ASKEW).Unit, way) * turn(0, (scene.spin * 1.4 + i) % 6.2832, 0)
		end
	end
	slots[if open then "Fist" else "HandL"] = AWAY
	slots.Held = if now < face.holdsTill and not open then slots.Fist * CF(V(0.55, 3.95, 0.35) * k) * turn(0.1, 0.5, -0.16) else AWAY
	slots.Chest = leaned * CF(0, (joints.Chest.at.Y - 0.4 * tired) * k, 0) * turn(0, scene.spin % 6.2832, 0)
	slots.Waist = base * CF(0, (joints.Waist.at.Y - 0.5 * tired) * k, 0) * turn(0, scene.spin % 6.2832, 0)
	slots.Belt = base * CF(0, (joints.Belt.at.Y + 0.08 * live * math.sin(t * 2.2) - 0.5 * tired) * k, 0) * turn(0.03 * live * math.sin(t * 1.5), 0.25 * live * math.sin(t * 0.7), 0.04 * live * math.cos(t * 1.5) + 0.07 * tired)

	for i, slot in face.at do
		frames[first + i] = slots[slot] * face.offset[i]
	end
end

return StormFace
