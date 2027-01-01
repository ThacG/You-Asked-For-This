--!strict
-- How the jellyfish of the sky looks and moves: a bell like a lamp shade with a bulb in it, six threads that trail over the ground, what
-- hangs on them, and the cord in the middle. A thread is five pieces on a curve from the rim to its handle. Plain blocks until the model
-- is there, see HugeArt.
local Client = script.Parent.Parent
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fx = require(Client:WaitForChild("Fx"))
local GearFx = require(Client:WaitForChild("GearFx"))
local Huge = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Huge"))
local HugeArt = require(Client:WaitForChild("HugeArt"))
local HugeThrow = require(Client:WaitForChild("HugeThrow"))
local Poses = require(Client:WaitForChild("Poses"))
local Sfx = require(Client:WaitForChild("Sfx"))

local V = Vector3.new
local PINK, PEACH, GOLD, GLOW, GREY, LILAC, SPOT, STRAP = "F08FA0", "F7B58C", "E3B04B", "FFE7A3", "8A8078", "C9A6E0", "FFF2C9", "7A5636"
local CHANNEL = "Creatures"
local THREADS, PIECES, CORDS = Huge.Jelly.threads, 5, 6
local RIM, WIDE = 48, 13 -- how high its rim is, and how far from the middle the threads begin

local Jellyfish = { pose = Poses.Hang, busy = { Charge = true }, out = "JellyDown" }
local kind: any = {
	order = { "Bell", "Rim", "Lamp", "LampOff" },
	joints = { Bell = { V(0, 52, 0) }, Rim = { V(0, RIM, 0), "Bell" }, Lamp = { V(0, 50, 0), "Bell" }, LampOff = { V(0, 50, 0), "Bell" } },
	plain = {
		Bell = {
			{ V(32, 26, 32), V(0, 4, 0), PINK, "Ball" }, { V(25, 8, 25), V(0, 14, 0), PEACH, "Ball" },
			{ V(3, 0.8, 1), V(5, 4, 15.4), "5A3344", "Ball" }, { V(3, 0.8, 1), V(-5, 4, 15.4), "5A3344", "Ball" }, { V(5, 1, 1), V(0, 0.4, 15.8), "5A3344", "Ball" }, -- asleep, and smiling
		},
		Rim = { { V(1.6, 31, 31), V(0, 0, 0), GOLD, "Cylinder", CFrame.Angles(0, 0, math.pi / 2) } },
		Lamp = { { V(9, 11, 9), V(0, -1, 0), GLOW, "Neon" } }, LampOff = { { V(9, 11, 9), V(0, -1, 0), GREY, "Ball" } },
	},
}
local function piece(name: string, looks: any)
	table.insert(kind.order, name)
	kind.joints[name] = { V(0, 0, 0) }
	kind.plain[name] = looks
end
for i = 1, THREADS do
	for n = 1, PIECES do -- each lies along +Z from its joint
		piece(`Thread{i}{string.char(64 + n)}`, { { V(1.9, 0.5, 11), V(0, 0, 4.6), LILAC }, { V(0.9, 0.9, 0.9), V(0, 0, 4.6), SPOT, "Neon" } })
	end
	piece("Hook" .. i, { { V(2.4, 0.5, 0.6), V(0, 0, 0), STRAP }, { V(0.4, 2, 0.5), V(1.1, 1, 0), STRAP }, { V(0.4, 2, 0.5), V(-1.1, 1, 0), STRAP } })
end
for n = 1, CORDS do
	piece("Cord" .. n, { { V(0.5, 0.5, 9.5), V(0, 0, 4.4), GOLD }, { V(1.3, 1.3, 1.3), V(0, 0, 8.6), GOLD, "Ball" } })
end
Jellyfish.kinds = { Jellyfish = kind }

local function ease(from: number, to: number, speed: number, dt: number): number
	return from + (to - from) * (1 - math.exp(-speed * dt))
end
local function wrap(angle: number): number
	return (angle + math.pi) % (math.pi * 2) - math.pi
end
local function along(at: Vector3, way: Vector3): CFrame -- a frame whose +Z looks along this way
	if way.Magnitude < 0.05 then
		way = -Vector3.yAxis
	end
	local up = if math.abs(way.Unit.Y) > 0.98 then Vector3.xAxis else Vector3.yAxis
	return CFrame.lookAlong(at, way, up) * CFrame.Angles(0, math.pi, 0)
end

function Jellyfish.part(now: any)
	HugeThrow.clear(now.own.falls or {})
	for _, one in now.own.threads or {} do
		if one.lump then
			one.lump:Destroy()
		end
	end
end

function Jellyfish.changed(now: any, mode: string)
	local at = now.at + Vector3.yAxis * 40
	if mode == "Charge" then
		Sfx.at(at, "JellyCharge", 1, 200, 1, CHANNEL)
	elseif mode == "Dim" then
		Sfx.at(at, "JellyOut", 1, 220, 0.8, CHANNEL)
	elseif mode == "Peek" then
		Sfx.at(at, "JellyHum", 1, 160, 0.8, CHANNEL)
	end
end

function Jellyfish.draw(now: any, time: number, dt: number)
	local rig, part, mode, scale, own = now.rig, now.part, now.mode, now.scale, now.own
	own.falls, own.threads = own.falls or {}, own.threads or {}
	HugeThrow.step(own.falls, part, "Cargo", time, 0, function(zone: Instance): Vector3?
		local one = own.threads[zone:GetAttribute("Foot") or 0]
		return one and one.at
	end)
	if mode == "Away" then
		for _, name in rig.order do
			HugeArt.hide(rig, name)
		end
		for _, one in own.threads do
			if one.lump then
				one.lump:Destroy()
				one.lump = nil
			end
		end
		own.here = nil
		return
	end
	local goal, turn = part.Position, math.atan2(part.CFrame.LookVector.X, part.CFrame.LookVector.Z)
	if not own.here or (now.at - goal).Magnitude > 60 then
		own.here = true
		now.at, now.yaw, now.low = goal, turn, if mode == "Peek" then 30 else 0
	end
	now.at = now.at:Lerp(goal, 1 - math.exp(-3 * dt))
	now.yaw += wrap(turn - now.yaw) * (1 - math.exp(-4 * dt))
	now.low = ease(now.low, 0, 1.4, dt)
	local dim, charge = mode == "Dim", mode == "Charge"
	now.lean = ease(now.lean, if dim then 1 else 0, 1.5, dt)
	-- The bell breathes, and hangs a bit when its light is out.
	local pulse = math.sin(now.clock * (if charge then 9 else 1.3))
	local root = CFrame.new(now.at + Vector3.yAxis * (now.low + pulse * 1.2 - now.lean * 5)) * CFrame.Angles(0, now.yaw * 0.4, 0) * GearFx.stagger(part)
	local bell = root * HugeArt.rest(rig, "Bell") * CFrame.Angles(math.sin(now.clock * 0.7) * 0.04 + now.lean * 0.12, 0, math.cos(now.clock * 0.6) * 0.04)
	HugeArt.set(rig, "Bell", bell)
	HugeArt.hang(rig, "Rim", CFrame.new(0, pulse * 0.5 * scale, 0))
	local lit = not dim and not (charge and math.noise(now.clock * 14, 3) > 0.12)
	HugeArt.hang(rig, if lit then "Lamp" else "LampOff", nil)
	HugeArt.hide(rig, if lit then "LampOff" else "Lamp")
	local ring = part:GetAttribute("Ring") or 12
	own.ring = ease(own.ring or ring, ring, 3, dt)
	for i = 1, THREADS do
		local one = own.threads[i]
		if not one then
			one = { high = 0, at = now.at, cargo = 0 }
			own.threads[i] = one
		end
		local angle = now.yaw + (i - 1) * math.pi * 2 / THREADS * -1 -- the map runs mirrored
		local out = V(math.sin(angle), 0, math.cos(angle))
		local since, cargo = part:GetAttribute("Lift" .. i) :: number?, part:GetAttribute("Cargo" .. i) :: string?
		if since then
			local t = math.clamp((time - since) / Huge.Jelly.rise, 0, 1)
			one.high = Huge.Jelly.up * t * t * (3 - 2 * t)
			if not one.rode then
				one.rode = true
				Sfx.at(now.at + out * own.ring, "JellyLift", 0.9, 90, 1, CHANNEL)
			end
		else
			one.rode = nil
			one.high = ease(one.high, if cargo then Huge.Jelly.up - 12 elseif mode == "Peek" then 20 else 0, 1.6, dt)
		end
		local sway = V(math.sin(now.clock * 1.1 + i * 2), 0, math.cos(now.clock * 0.9 + i)) * (if charge then 0.2 else 1)
		local foot = now.at + out * own.ring + sway * (if since then 0.3 else 0.8) + Vector3.yAxis * (one.high + 1.4 + (if since then 4.4 else 0))
		one.at = foot
		-- What hangs there
		if cargo and not one.lump then
			one.lump = HugeThrow.lump(cargo)
		elseif not cargo and one.lump then
			one.lump:Destroy()
			one.lump = nil
		end
		if one.lump then
			one.lump.CFrame = CFrame.new(foot - Vector3.yAxis * one.lump.Size.Y * 0.5) * CFrame.Angles(0.12, now.clock * 0.3, sway.X * 0.1)
		end
		local rim = bell * (V(0, (RIM - 52), 0) * scale) + out * WIDE * scale
		local span = (rim - foot).Magnitude
		local a = rim - Vector3.yAxis * span * 0.35 + sway * 4
		local b = foot + Vector3.yAxis * span * 0.35 - sway * 3
		local function at(t: number): Vector3
			local u = 1 - t
			return rim * (u * u * u) + a * (3 * u * u * t) + b * (3 * u * t * t) + foot * (t * t * t)
		end
		for n = 1, PIECES do
			local p, q = at((n - 1) / PIECES), at(n / PIECES)
			HugeArt.set(rig, `Thread{i}{string.char(64 + n)}`, along(p, q - p))
		end
		HugeArt.set(rig, "Hook" .. i, CFrame.new(foot - Vector3.yAxis * 1.6) * CFrame.Angles(sway.X * 0.15, now.clock * 0.4 + i, 0))
	end
	-- The cord: out of its middle, or down to where somebody took it.
	local ends, top = part:GetAttribute("Cord") :: Vector3?, bell * (V(0, -6, 0) * scale)
	local want = if ends then ends + Vector3.yAxis * 0.5 else top - Vector3.yAxis * (14 + math.sin(now.clock) * 0.5) * scale
	own.cord = if own.cord then own.cord:Lerp(want, 1 - math.exp(-3 * dt)) else want
	local slack = top:Lerp(own.cord, 0.5) - Vector3.yAxis * (if ends then 6 else 0)
	for n = 1, CORDS do
		local t, u = (n - 1) / CORDS, n / CORDS
		local p, q = top:Lerp(slack, t):Lerp(slack:Lerp(own.cord, t), t), top:Lerp(slack, u):Lerp(slack:Lerp(own.cord, u), u)
		HugeArt.set(rig, "Cord" .. n, along(p, q - p))
	end
	if charge and now.clock >= (own.crackle or 0) then
		own.crackle = now.clock + 0.35
		Fx.Step(if ends then ends else own.threads[math.random(THREADS)].at, 0.5)
	end
	if now.clock >= now.nextAt and not charge then
		now.nextAt = now.clock + 8
		Sfx.at(now.at + Vector3.yAxis * 30, "JellyHum", if dim then 0.3 else 0.5, 110, if dim then 0.6 else 1, CHANNEL)
	end
end

-- On the handle of their thread, turning slowly so that they see all of it.
function Jellyfish.seat(now: any, player: Player): CFrame?
	local one = (now.own.threads or {})[player:GetAttribute("HugeVine") or 0]
	return if one then CFrame.new(one.at - Vector3.yAxis * 2.7) * CFrame.Angles(0, now.clock * 0.25, 0) else nil
end

return Jellyfish
