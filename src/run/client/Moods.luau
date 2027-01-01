--!strict
-- The moods of wave seven: how the baby sleeps, how the troll holds out his hand, how the nutcracker salutes. Each one changes the pose
-- that Rigs has made for a person. A mood here is a mode of the brain with the same name. s: seconds since it began, t: a clock.
type Pose = { [string]: number }
type Mood = (Pose, number, number, any) -> ()

local sin, clamp, abs = math.sin, math.clamp, math.abs
local PI = math.pi
local BEAT = 0.6 -- as Kinds.Drum.beat on the server

local function set(pose: Pose, values: Pose)
	for name, value in values do
		pose[name] = value
	end
end

local Moods: { [string]: { [string]: Mood } } = {}

local function hang(pose: Pose, _: number, t: number) -- upside down, wrapped up in its own wings
	local sway = sin(t * 1.1) * 0.08
	set(pose, { lean = sway, head = 0, look = sin(t * 0.7) * 0.5, tilt = 0, roll = PI, lift = 2, wideL = -0.8, wideR = -0.8, armL = -0.25, armR = -0.25, foreL = 0, foreR = 0, stride = 0 }) -- turned round its front, as in joints7.py
end
local function flap(pose: Pose, _: number, t: number)
	local beat = sin(t * 17)
	set(pose, { lean = 0.5, head = -0.1, lift = 0.3 - beat * 0.25, wideL = 0.35 + beat * 0.8, wideR = 0.35 + beat * 0.8, armL = 0.35, armR = 0.35, foreL = 0, foreR = 0, stride = 0 })
end

Moods.Baby = {
	Sleep = function(pose, _, t)
		local breath = sin(t * 1.3)
		set(pose, { lean = 0.22 + breath * 0.03, head = 0.55 + breath * 0.04, look = 0.2, tilt = 0.25, jaw = math.max(0, breath) * 0.12, armL = -0.1, armR = -0.1, lift = breath * 0.05 })
	end,
	Cry = function(pose, s, t)
		local up = clamp(s / 0.5, 0, 1)
		set(pose, { lean = -0.12 * up, head = -0.35 * up, look = sin(t * 9) * 0.1, tilt = 0, jaw = 0.5, armL = -0.9 * up + sin(t * 12) * 0.35, armR = -0.9 * up - sin(t * 12) * 0.35, lift = abs(sin(t * 6)) * 0.15 })
	end,
	Crawl = function(pose, _, t)
		set(pose, { lean = 0.5, head = -0.45, look = 0, jaw = 0.25, armL = -0.6 + sin(t * 6) * 0.45, armR = -0.6 - sin(t * 6) * 0.45, roll = sin(t * 6) * 0.1, lift = abs(sin(t * 6)) * 0.25 })
	end,
	Hug = function(pose, _, t)
		local rock = sin(t * 3)
		set(pose, { lean = 0.35, head = 0.25, look = 0, tilt = rock * 0.15, roll = rock * 0.08, jaw = abs(sin(t * 7)) * 0.4, armL = -1.25, armR = -1.25, wideL = -0.45, wideR = -0.45, foreL = -0.5, foreR = -0.5 })
	end,
	Sit = function(pose, _, t)
		set(pose, { head = -0.1, look = sin(t * 0.9) * 0.5, tilt = sin(t * 1.7) * 0.12, armL = -0.4 + sin(t * 2.4) * 0.3, armR = -0.3, jaw = 0.1 })
	end,
}
Moods.Elephant = {
	Eat = function(pose, _, t)
		set(pose, { low = 0, lean = 0, head = 0.15, look = 0, jaw = -1.1 + sin(t * 4) * 0.35, armL = 0, armR = 0, wideL = 0, wideR = 0 })
	end,
	Haul = function(pose, _, t)
		set(pose, { head = -0.15, look = 0, jaw = -0.5 + sin(t * 2) * 0.1, wideL = 0, wideR = 0 })
	end,
	Follow = function(pose, _, t)
		set(pose, { jaw = sin(t * 1.3) * 0.25, wideL = 0, wideR = 0 })
	end,
	Rest = function(pose, _, t)
		set(pose, { low = 0, lean = 0, head = 0.3, jaw = sin(t * 2) * 0.1, armL = 0, armR = 0, wideL = 0, wideR = 0 })
	end,
}
Moods.Troll = {
	Wait = function(pose, _, t)
		set(pose, { lean = 0.08, head = 0.2 + sin(t * 0.9) * 0.1, look = sin(t * 0.5) * 0.5, armL = -0.2, armR = -0.2 })
	end,
	Toll = function(pose, s, t) -- palm up, and then the fingers wave: come on
		local out = clamp(s / 0.4, 0, 1)
		set(pose, { lean = 0.18 * out, head = -0.12, look = 0, tilt = 0.12, armR = -1.1 * out, foreR = -0.45 * out + sin(t * 5) * 0.12, wideR = 0.1, armL = -0.1 })
	end,
	Shove = function(pose, s)
		local push = sin(clamp(s / 0.35, 0, 1) * PI)
		set(pose, { lean = -0.1 + 0.55 * push, head = -0.2, look = 0, jaw = 0.6, armL = -1.5 * push, armR = -1.5 * push, foreL = -0.3, foreR = -0.3 })
	end,
	Pass = function(pose, _, t) -- he counts his takings and waves you through
		set(pose, { lean = -0.1, head = 0.1, look = 0.5, armL = -0.6, foreL = -1, armR = -0.9 + sin(t * 3) * 0.25, foreR = -0.4, wideR = 0.6, jaw = 0.15 })
	end,
}
Moods.Crab = {
	Windup = function(pose, s, t) -- claws up, snapping faster and faster
		local wild = clamp(s / 3, 0, 1)
		set(pose, { lean = 0, head = 0, look = sin(t * 4) * 0.3, jaw = abs(sin(t * (4 + wild * 8))) * 0.25, armL = -0.5 - wild * 0.4, armR = -0.5 - wild * 0.4, foreL = sin(t * (6 + wild * 12)) * 0.3, foreR = -sin(t * (6 + wild * 12)) * 0.3, roll = sin(t * 9) * 0.04 })
	end,
	Charge = function(pose, _, t)
		set(pose, { lean = 0, head = 0, look = 0, jaw = abs(sin(t * 14)) * 0.35, armL = -0.3, armR = -0.3, wideL = 0.3, wideR = 0.3, foreL = sin(t * 18) * 0.4, foreR = -sin(t * 18) * 0.4, roll = sin(t * 16) * 0.08, lift = abs(sin(t * 16)) * 0.2 })
	end,
	Rest = function(pose, _, t)
		set(pose, { low = 0, lean = 0.1, head = 0.2, look = sin(t * 3) * 0.4, armL = 0.3, armR = 0.3, jaw = 0.05 })
	end,
}
Moods.Bat = {
	Hang = hang,
	Notice = function(pose, s, t)
		hang(pose, s, t)
		pose.wideL, pose.wideR, pose.look = clamp(s / 0.4, 0, 1) * 0.9, clamp(s / 0.4, 0, 1) * 0.9, 0
	end,
	Roam = flap, Chase = flap,
}
Moods.Nutcracker = {
	Salute = function(pose, s)
		local up = clamp(s / 0.25, 0, 1)
		set(pose, { lean = -0.06, head = -0.05, look = 0, tilt = 0, roll = 0, lift = 0, jaw = 0.3, armR = -1.7 * up, foreR = -1.9 * up, wideR = 0.5 * up, armL = 0, foreL = 0 })
	end,
	Halt = function(pose)
		set(pose, { lean = -0.05, head = 0, look = 0, tilt = 0, roll = 0, lift = 0, armL = 0, armR = 0, foreL = 0, foreR = 0, jaw = 0.05 })
	end,
	Alarm = function(pose, s, t)
		if s < 1.2 then -- the drum roll
			set(pose, { lean = 0.15, head = -0.1, look = 0, jaw = 0.6, armL = -0.7 + sin(t * 30) * 0.15, armR = -0.7 - sin(t * 30) * 0.15, foreL = -0.8, foreR = -0.8 })
		else
			set(pose, { jaw = 0.35 + abs(sin(t * PI / BEAT)) * 0.3, head = -0.1, look = 0 })
		end
	end,
}
Moods.Noob = {
	Roam = function(pose, _, t) -- turning the map around does not help
		set(pose, { armL = -1.1, foreL = -0.9, head = 0.25, tilt = sin(t * 1.4) * 0.4, look = 0.2 })
	end,
	Follow = function(pose, _, t)
		set(pose, { head = -0.15, look = 0, tilt = sin(t * 2) * 0.15, armR = -0.3 + sin(t * 8) * 0.15 })
	end,
	Fetch = function(pose)
		set(pose, { armL = -1.3, armR = -1.3, foreL = -0.3, foreR = -0.3, wideL = 0, wideR = 0, head = -0.1, look = 0 })
	end,
}

-- What this mood does to the pose. Nutcrackers walk stiffly whatever they are doing.
return function(pose: Pose, animal: any, s: number, t: number)
	local own = Moods[animal.art.mood]
	if animal.art.mood == "Nutcracker" and pose.stride > 0 then
		pose.roll, pose.tilt, pose.look, pose.foreL, pose.foreR = 0, 0, 0, 0, 0
		pose.lift = math.round(pose.lift * 8) / 8
	end
	local mood = own and own[animal.mode]
	if mood then
		mood(pose, s, t, animal)
	end
end
