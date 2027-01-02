--!strict
-- How the sky whale looks and moves: a back like the night sky, a moustache like a broom, a chimney instead of a blowhole, wings, a tail
-- in three pieces, and the room in its belly with lamps, armchairs, a pepper mill and everything it ate. The room is a model of its own
-- and is only drawn for whoever sits in there or while its mouth is open. Whoever is inside sees the room and not its skin. Plain blocks
-- until the models are there, see HugeArt.
local Client = script.Parent.Parent
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GearFx = require(Client:WaitForChild("GearFx"))
local Huge = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Huge"))
local HugeArt = require(Client:WaitForChild("HugeArt"))
local HugeFxWhale = require(Client:WaitForChild("HugeFxWhale"))
local HugeThrow = require(Client:WaitForChild("HugeThrow"))
local Poses = require(Client:WaitForChild("Poses"))
local Sfx = require(Client:WaitForChild("Sfx"))

local V = Vector3.new
local NIGHT, CREAM, BROOM, BRASS, BRICK, LIT, WHITE, DARK = "2E3270", "E9DDC6", "F3E2AE", "C79A45", "8E4A3A", "FFC85A", "F6F1E2", "1D1A22"
local WOOD, PLANK, RED, STAR = "6E4526", "9A6B3F", "B3392F", "FFF2C9"
local CHANNEL, ROOM = "Creatures", Huge.Whale.room
local SEATS = { V(5.4, 0, 3), V(-5.4, 0, 3), V(5.4, 0, -5), V(-5.4, 0, -5) } -- the armchairs, from the middle of the floor
local LOOK = { -1.25, 1.25, -0.8, 0.8 } -- how far each is turned from its front, so that all look at the mill and a little to the mouth
local MEALS = { V(-3, 0, 9.8), V(2.4, 0, 11.4), V(5.6, 0, 11), V(-0.4, 0, 6.6), V(-7.6, 0, 9), V(3.2, 0, 7.6) } -- where there is room for what it ate
local AMBER = Color3.fromHex("B3671B") -- neon burns brighter than its colour

local SkyWhale = { pose = Poses.Bench, busy = { Suck = true, Sneeze = true }, out = "WhaleSpit" }
local function windows(): { any }
	local list = { { V(26, 20, 34), V(0, 1, 0), NIGHT, "Ball" }, { V(25, 12, 32), V(0, -4.6, 1), CREAM, "Ball" } }
	for i = -1, 1 do
		for _, side in { 1, -1 } do
			table.insert(list, { V(0.8, 4.4, 4.4), V(side * (12.6 - math.abs(i) * 1.6), 2, i * 7.5), BRASS, "Cylinder" })
			table.insert(list, { V(1, 3.2, 3.2), V(side * (12.7 - math.abs(i) * 1.6), 2, i * 7.5), LIT, "Neon" })
			table.insert(list, { V(0.7, 0.7, 0.7), V(side * 6, 9.6 - math.abs(i) * 1.5, i * 7 + 2), STAR, "Neon" })
		end
	end
	return list
end
local function room(): { any }
	local list = {
		{ V(19, 0.8, 27), V(0, -0.4, 0), PLANK }, { V(11, 0.2, 14), V(0, 0.1, -1), RED }, -- floor and carpet
		{ V(1.8, 2.4, 1.8), V(0, 1.2, -1), WOOD }, -- a small table for the mill
		{ V(2.8, 5.8, 2.8), V(7.2, 2.9, 6.9), WHITE }, { V(2.9, 0.3, 2.9), V(7.2, 4.2, 6.9), DARK }, -- a fridge
		{ V(8, 0.5, 2.4), V(0, 4, -12), WOOD }, { V(8, 0.5, 2.4), V(0, 7, -12), WOOD }, { V(0.6, 8, 2.4), V(4, 4, -12), WOOD }, { V(0.6, 8, 2.4), V(-4, 4, -12), WOOD },
		{ V(0.4, 6, 0.4), V(-8, 3, 9), BRASS }, { V(3, 2.4, 3), V(-8, 6.8, 9), LIT, "Neon" }, -- a lamp to read by
		{ V(2.4, 2.4, 2.4), V(0, 9, 2), LIT, "Neon" },
	}
	return list
end
local function chair(): { any }
	return {
		{ V(3.6, 1.6, 3.6), V(0, 0.8, 0), RED }, { V(3.8, 4.4, 1), V(0, 2.2, -1.7), RED }, { V(0.8, 2.6, 3.2), V(1.8, 1.3, 0), RED }, { V(0.8, 2.6, 3.2), V(-1.8, 1.3, 0), RED },
	}
end
local function shell(): { any } -- what one sees from in there
	local list = { { V(20, 0.6, 28), V(0, 11.5, 0), WOOD } }
	for z = -12, 12, 6 do
		for _, side in { 1, -1 } do
			table.insert(list, { V(0.8, 12, 1.4), V(side * 9.6, 5.6, z), WOOD })
			table.insert(list, { V(0.3, 3, 3), V(side * 9.8, 5.6, z + 3), LIT, "Neon" })
		end
	end
	return list
end
SkyWhale.kinds = {
	SkyWhale = {
		order = { "Body", "Head", "Jaw", "Chimney", "Vane", "FinL", "FinR", "Tail", "TailB", "Fluke", "Room", "Mill", "MillTop" },
		joints = { -- its nose points to +Z, and the floor of the room lies at Huge.Whale.room
			Body = { V(0, ROOM + 4, 0) }, Head = { V(0, ROOM + 5, 12), "Body" }, Jaw = { V(0, ROOM - 0.6, 11), "Body" }, Chimney = { V(0, ROOM + 14.9, 3), "Body" }, Vane = { V(0, ROOM + 15.3, 10.6), "Body" },
			FinL = { V(13, ROOM - 0.5, 4.6), "Body" }, FinR = { V(-13, ROOM - 0.5, 4.6), "Body" }, Tail = { V(0, ROOM + 4, -14), "Body" }, TailB = { V(0, ROOM + 8, -27), "Tail" }, Fluke = { V(0, ROOM + 17.5, -39.8), "TailB" },
			Room = { V(0, ROOM, 0), "Body" }, Mill = { V(0, ROOM + 2.4, -1), "Room" }, MillTop = { V(0, ROOM + 4.9, -1), "Mill" },
		},
		plain = {
			Body = windows(), Room = {}, Mill = {}, MillTop = {}, -- the room is a model of its own
			Head = {
				{ V(27, 13, 26), V(0, 3, 4), NIGHT, "Ball" }, { V(24, 5, 2.4), V(0, -2.4, 14), BROOM }, { V(2, 5, 12), V(11.6, -2.4, 8), BROOM }, { V(2, 5, 12), V(-11.6, -2.4, 8), BROOM },
				{ V(3, 4, 4), V(11.4, 4.4, 9), WHITE, "Ball" }, { V(3, 4, 4), V(-11.4, 4.4, 9), WHITE, "Ball" }, { V(1.6, 2, 2), V(12.6, 4.2, 10), DARK, "Ball" }, { V(1.6, 2, 2), V(-12.6, 4.2, 10), DARK, "Ball" },
			},
			Jaw = { { V(26, 8, 28), V(0, -3, 4), CREAM, "Ball" }, { V(20, 1, 20), V(0, 0.4, 4), "C65B54", "Ball" } },
			Chimney = { { V(6, 6, 6), V(0, 0.8, 0), BRICK, "Cylinder", CFrame.Angles(0, 0, math.pi / 2) }, { V(1.2, 7, 7), V(0, 4.2, 0), BRASS, "Cylinder", CFrame.Angles(0, 0, math.pi / 2) } },
			Vane = { { V(0.5, 5, 0.5), V(0, 2, 0), BRASS }, { V(0.4, 0.4, 7), V(0, 3, 0), BRASS }, { V(1.4, 1.8, 4), V(0, 5, 0), BRASS, "Ball" } },
			FinL = { { V(24, 2.4, 10), V(11, 0, -2), NIGHT, "Ball", CFrame.Angles(0, 0.25, 0) }, { V(22, 2, 9), V(11, -0.8, -2), CREAM, "Ball", CFrame.Angles(0, 0.25, 0) } },
			FinR = { { V(24, 2.4, 10), V(-11, 0, -2), NIGHT, "Ball", CFrame.Angles(0, -0.25, 0) }, { V(22, 2, 9), V(-11, -0.8, -2), CREAM, "Ball", CFrame.Angles(0, -0.25, 0) } },
			Tail = { { V(18, 14, 19), V(0, 0, -6), NIGHT, "Ball" }, { V(16, 8, 17), V(0, -3.4, -6), CREAM, "Ball" } },
			TailB = { { V(10, 8, 17), V(0, 0, -6), NIGHT, "Ball" } },
			Fluke = { { V(13, 1.8, 7), V(5.6, 0.6, -3), NIGHT, "Ball", CFrame.Angles(0, 0.5, 0.2) }, { V(13, 1.8, 7), V(-5.6, 0.6, -3), NIGHT, "Ball", CFrame.Angles(0, -0.5, -0.2) } },
		},
	},
	SkyWhaleRoom = {
		order = { "Room", "Shell", "Chair1", "Chair2", "Chair3", "Chair4", "Mill", "MillTop" },
		joints = {
			Room = { V(0, 0, 0) }, Shell = { V(0, 0, 0), "Room" }, Chair1 = { SEATS[1], "Room" }, Chair2 = { SEATS[2], "Room" }, Chair3 = { SEATS[3], "Room" }, Chair4 = { SEATS[4], "Room" },
			Mill = { V(0, 2.4, -1), "Room" }, MillTop = { V(0, 4.9, -1), "Mill" },
		},
		plain = {
			Room = room(), Shell = shell(), Chair1 = chair(), Chair2 = chair(), Chair3 = chair(), Chair4 = chair(),
			Mill = { { V(1.4, 2.6, 1.4), V(0, 1.3, 0), "5A3344" } }, MillTop = { { V(1.6, 1, 1.6), V(0, 0.3, 0), BRASS }, { V(0.5, 0.5, 2.6), V(0, 1, 0.8), BRASS } },
		},
	},
} :: any

local function ease(from: number, to: number, speed: number, dt: number): number
	return from + (to - from) * (1 - math.exp(-speed * dt))
end
local function wrap(angle: number): number
	return (angle + math.pi) % (math.pi * 2) - math.pi
end

local function empty(own: any)
	for _, lump in own.meals or {} do
		lump:Destroy()
	end
	own.meals, own.ate = {}, nil
	if own.lump then
		own.lump:Destroy()
		own.lump = nil
	end
end

-- Its lit windows and lamps in the colour that looks right when it burns.
local function amber(rig: any)
	for _, joint in rig.joints do
		for _, piece in joint.pieces do
			if piece.part:IsA("MeshPart") and piece.part.Material == Enum.Material.Neon then
				piece.part.Color = AMBER
			end
		end
	end
end

-- The room, on the floor that its body carries, for as long as somebody can see it.
local function inner(now: any, seen: boolean, turned: number)
	local own = now.own
	local rig = own.room
	if not seen then
		if rig and own.open then
			own.open = false
			for _, name in rig.order do
				HugeArt.hide(rig, name)
			end
			HugeArt.draw(rig)
		end
		return
	end
	if not rig then
		rig = HugeArt.build("SkyWhaleRoom", now.scale)
		own.room = rig
		amber(rig)
		local base = rig.joints.Room.pieces[1]
		local spot, lamp = Instance.new("Attachment"), Instance.new("PointLight") -- the lamp under its ceiling
		spot.CFrame = base.at:Inverse() * CFrame.new(0, 8.6 * now.scale, 1 * now.scale)
		lamp.Color, lamp.Brightness, lamp.Range, lamp.Shadows = Color3.fromHex("FFC98A"), 1.2, math.min(60, 24 * now.scale), false
		lamp.Parent, spot.Parent = spot, base.part
	end
	own.open = true
	HugeArt.set(rig, "Room", now.rig.joints.Room.frame)
	HugeArt.hang(rig, "Shell")
	for i, look in LOOK do
		HugeArt.hang(rig, "Chair" .. i, CFrame.Angles(0, look, 0))
	end
	HugeArt.hang(rig, "Mill")
	HugeArt.hang(rig, "MillTop", CFrame.Angles(0, turned, 0))
	HugeArt.draw(rig)
end

function SkyWhale.part(now: any)
	HugeFxWhale.gone(now)
	HugeThrow.clear(now.own.falls or {})
	if now.own.room then
		HugeArt.destroy(now.own.room)
		now.own.room = nil
	end
	empty(now.own)
end

function SkyWhale.changed(now: any, mode: string)
	local at, own = now.at + Vector3.yAxis * ROOM, now.own
	local was = own.was -- nothing for somebody who comes late
	own.was = mode
	if mode == "Suck" then
		Sfx.at(at, "WhaleSuck", 1, 220, 1, CHANNEL)
	elseif mode == "Sneeze" then
		Sfx.at(at, "WhaleAhh", 1, 240, 1, CHANNEL)
	elseif mode == "Dizzy" then
		Sfx.at(at, "WhaleAchoo", 1, 320, 1, CHANNEL)
		if was == "Sneeze" then -- and the chimney pops
			Sfx.at(now.rig.joints.Chimney.frame.Position, "WhalePop", 0.9, 240, 1, CHANNEL)
		end
		own.burst = now.clock
	elseif mode == "Peek" then
		Sfx.at(at, "WhaleSong", 1, 180, 1, CHANNEL)
	end
end

function SkyWhale.draw(now: any, time: number, dt: number)
	local rig, part, mode, scale, own = now.rig, now.part, now.mode, now.scale, now.own
	own.falls = own.falls or {}
	local clock = now.clock
	if not own.lit then
		own.lit = true
		amber(rig)
	end
	HugeThrow.step(own.falls, part, "Spout", time, 26, function(): Vector3?
		return rig.joints.Chimney.frame.Position
	end)
	if mode == "Away" then
		for _, name in rig.order do
			HugeArt.hide(rig, name)
		end
		empty(own)
		inner(now, false, 0)
		own.here, own.bubble, own.hic = nil, nil, nil
		HugeFxWhale.step(now, time, mode)
		return
	end
	local goal, turn = part.Position, math.atan2(part.CFrame.LookVector.X, part.CFrame.LookVector.Z)
	if not own.here or (now.at - goal).Magnitude > 60 then
		own.here = true
		now.at, now.yaw, now.low = goal, turn, if mode == "Peek" then 40 else 0
	end
	now.at = now.at:Lerp(goal, 1 - math.exp(-3 * dt))
	now.yaw += wrap(turn - now.yaw) * (1 - math.exp(-2.5 * dt))
	local dizzy, sucks, ahh = mode == "Dizzy", mode == "Suck", mode == "Sneeze"
	now.low = ease(now.low, if dizzy then -10 else 0, 1.2, dt)
	now.lean = ease(now.lean, if sucks then 1 elseif ahh then -1 else 0, 3, dt)
	local jolt = if dizzy then math.max(0, 1 - (clock - (own.burst or -9)) * 1.4) + (if clock % 3.2 < 0.25 then 0.5 else 0) else 0 -- the sneeze, and then the hiccups
	local wave = clock * (if sucks then 0.8 else 1.4)
	-- Its nose goes down to what it breathes in, and far up before it sneezes.
	local root = CFrame.new(now.at + Vector3.yAxis * (now.low + math.sin(wave * 0.7) * 1.6 + jolt * 3)) * CFrame.Angles(0, now.yaw, 0) * GearFx.stagger(part)
	local body = root * HugeArt.rest(rig, "Body") * CFrame.Angles(now.lean * 0.22 + jolt * 0.35 + math.sin(wave * 0.7) * 0.03, 0, math.sin(wave * 0.5) * 0.05 + (if dizzy then math.sin(clock * 1.1) * 0.16 else 0))
	HugeArt.set(rig, "Body", body)
	HugeArt.hang(rig, "Head", CFrame.Angles(-math.abs(now.lean) * 0.3, 0, 0)) -- as far up as the room needs to be seen
	HugeArt.hang(rig, "Jaw", CFrame.Angles(0.02 + math.abs(now.lean) * 0.56 + (if dizzy then 0.12 else 0) + math.sin(wave) * 0.02, 0, 0))
	HugeArt.hang(rig, "Chimney", CFrame.new(0, jolt * 1.5, 0))
	own.vane = (own.vane or 0) + dt * (if dizzy then 14 else 0.9)
	HugeArt.hang(rig, "Vane", CFrame.Angles(0, own.vane, 0))
	for side, name in { [1] = "FinL", [-1] = "FinR" } do
		HugeArt.hang(rig, name, CFrame.Angles(0, 0, side * (math.sin(wave) * 0.3 - 0.12)))
	end
	for i, name in { "Tail", "TailB", "Fluke" } do
		HugeArt.hang(rig, name, CFrame.Angles(math.sin(wave - i * 0.8) * (0.07 + i * 0.05), 0, 0))
	end
	HugeArt.hang(rig, "Room", nil)
	HugeArt.hang(rig, "Mill", nil)
	local knock = part:GetAttribute("Knock") or 0
	if knock > now.knock then
		now.knock = knock
		own.mill = clock
		Sfx.at(body.Position, "WhaleMill", 1, 60, 1, CHANNEL)
	end
	local turned = math.clamp((clock - (own.mill or -9)) * 2, 0, 1) * math.pi * 2
	HugeArt.hang(rig, "MillTop", CFrame.Angles(0, turned, 0))
	-- From in there its skin is not in the way.
	local me = Players.LocalPlayer
	local inside = me ~= nil and me:GetAttribute("Swallowed") == "SkyWhale" and me:GetAttribute("HugeBy") == part:GetAttribute("Index") and me:GetAttribute("HugeOut") == nil
	if inside then
		for _, name in { "Body", "Head", "Jaw" } do
			HugeArt.hide(rig, name)
		end
	end
	local open = inside or math.abs(now.lean) > 0.1
	inner(now, open, turned)
	-- What it ate stands on the floor of the room, as small as it has to be to fit.
	local floor, ate = rig.joints.Room.frame, part:GetAttribute("Belly") or ""
	if ate ~= own.ate then
		for _, lump in own.meals or {} do
			lump:Destroy()
		end
		own.ate, own.meals = ate, {}
		for _, what in if ate == "" then {} else string.split(ate, ",") do
			local lump = HugeThrow.lump(what)
			lump.Size *= (if what == "House" then 0.28 else 0.3) * scale
			table.insert(own.meals, lump)
		end
	end
	for i, lump in own.meals do
		lump.CFrame = (if open then floor else CFrame.new(0, -500, 0)) * CFrame.new(MEALS[(i - 1) % #MEALS + 1] * scale + Vector3.yAxis * lump.Size.Y / 2) * CFrame.Angles(0, i * 0.7, 0)
	end
	-- What is on its way in
	local mouth = part:GetAttribute("Mouth") :: Vector3?
	if sucks and mouth then
		own.mouth = mouth
	end
	if clock >= now.nextAt and mode == "Swim" then
		now.nextAt = clock + 11
		Sfx.at(body.Position, "WhaleSong", 0.6, 170, 1, CHANNEL)
	end
	local hic = if dizzy then clock % 3.2 else nil -- with its hop and its bubbles, not at any other time
	if hic and own.hic and hic < own.hic and clock - (own.burst or -9) > 1.5 then
		Sfx.at(body.Position, "WhaleHic", 0.7, 130, 1, CHANNEL)
		own.bubble = { at = rig.joints.Chimney.frame.Position + V(3, 30, 2) * scale, when = clock + 2.4 } -- where the biggest one bursts
	end
	own.hic = hic
	if own.bubble and clock >= own.bubble.when then
		Sfx.at(own.bubble.at, "WhaleBubble", 0.4, 110, 0.94 + math.random() * 0.12, CHANNEL)
		own.bubble = nil
	end
	HugeFxWhale.step(now, time, mode)
end

-- Up through the swirl, and then in their armchair with a view of the mill.
function SkyWhale.seat(now: any, player: Player, time: number): CFrame?
	local joint = now.rig.joints.Room
	local own, place = now.own, ((player:GetAttribute("HugeVine") or 1) - 1) % #SEATS + 1
	local seat = SEATS[place]
	if not joint or joint.frame.Position.Y < -400 then
		return nil
	end
	own.came = own.came or {}
	local since = own.came[player]
	if not since or time - since.last > 1 then
		since = { at = time, last = time, from = own.mouth or now.part.Position }
		own.came[player] = since
	end
	since.last = time
	local chair = joint.frame * CFrame.new((seat + V(0, 3.6, 0)) * now.scale) * CFrame.Angles(0, LOOK[place] + math.pi, 0)
	local t = math.clamp((time - since.at) / Huge.Whale.rise, 0, 1)
	if t >= 1 then
		return chair
	end
	local e = t * t * (3 - 2 * t)
	local turn = t * math.pi * 5
	return CFrame.new(since.from:Lerp(chair.Position, e) + V(math.cos(turn), 0, math.sin(turn)) * 6 * (1 - t) + Vector3.yAxis * 3 * (1 - t)) * CFrame.Angles(0, turn, 0)
end

return SkyWhale
