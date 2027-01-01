--!strict
-- The monsters that are huge by nature and work like nothing else in the game: the sandworm, the cyclops and everybody
-- else in List.
-- What the server and every screen have to agree on: how big they are, how long each of their moves takes, and the way through the air of
-- somebody they let go. What they decide is in Creatures/Huge, the server around it is HugeService, and HugeController draws them.
local Huge = {}

Huge.List = { Sandworm = true, Cyclops = true, HauntedHouse = true, Colossus = true, Flytrap = true, Hydra = true, Jellyfish = true, Centipede = true, SkyWhale = true, WalkingVolcano = true } :: { [string]: boolean }
Huge.Scale = { Small = { 0.85, 0.92 }, Big = { 1.06, 1.14 }, Huge = { 1.14, 1.22 }, Giant = { 1.22, 1.3 } } :: { [string]: { number } } -- they are huge at every size

Huge.Worm = {
	warn = 2, -- seconds the ring is there before it comes up
	arc = 1.9, -- seconds in the air
	gulp = 11, dive = 9, -- how wide it comes up and goes down again, in studs
	high = 34, -- the top of its arc
	inside = 1.2, -- seconds somebody is in its mouth
}
Huge.Eye = {
	high = 46, out = 6, -- where the eye is: above the ground, and in front of its middle
	half = math.rad(27), -- half of what it sees, to each side
	far = 130, lean = 60, -- how far, in the open and through a roof
	blind = 9, wary = 8, -- seconds it holds its hands over its eye, and how long after that no light bothers it
	pick = 1.4, warn = 1.9, -- seconds until it has something in its hand, and how long the shadow is there before it lands
}
Huge.House = {
	half = 9, room = 7, -- from its middle to its outer wall, and how far from the middle counts as inside
	door = 3.2, mat = 3.5, -- half of the door, and how far in front of the wall the doormat lies
	stir = 1.8, -- seconds of warning before it gets up
	beat = 1.25, pace = 11, -- seconds for one step, and how long that is
	tread = 1.5, sit = 1.6, -- how long a step and its bottom are announced
	foot = 5, bottom = 11,
	legs = 20, -- how high it carries its floor while it walks
	side = 7, -- from the middle to each foot
	knocks = 3, window = 8, -- so many knocks within so many seconds
	sleep = 40,
}
Huge.Stone = { -- the colossus
	half = 13, top = 24, -- from its middle to its side while it sits, and how high the camp on its back is then
	legs = 20, -- so much higher while it walks
	side = 8.5, foot = 7.5, bottom = 15, -- from its middle to each foot, how wide a foot is, and the ground it sits on
	wake = 2.4, sit = 2.4, tread = 1.8, -- seconds of warning
	beat = 1.9, pace = 13, -- seconds for one step, and how long that is
	rock = 4.5, lane = 52, speed = 26, warn = 1.7, -- what rolls off it: how wide, how far, how fast, and how long it is announced
	seats = 4, apart = 3.2, bench = 25.9, -- how far from each other its guests sit, and how high the bench is while it sits
	scratches = 3, window = 10, sleep = 45,
}
Huge.Plant = { -- the hungry one
	need = 3, nap = 45, droop = 35, -- so many flowers closed at once, how long one stays closed, and how long all of it sleeps then
	hang = 13, -- how high somebody dangles
	head = 26, -- how high its head is
}
Huge.Heads = { -- the hydra
	reach = 46, -- how far a head gets from its shoulders
	knot = 24, need = 3, sulk = 30, -- how long two necks are tied, how many quarrels are too many, and how long it is offended
}
Huge.Jelly = { -- the one in the sky
	threads = 6, up = 38, rise = 2.5, -- how high somebody is lifted, and how long that takes
	charge = 2.8, dim = 35, -- seconds of flickering before the spark, and how long its light is out
}
Huge.Long = { -- the centipede
	pieces = 16, gap = 7, first = 9, -- how many there are behind its head, from one to the next, and from its nose to the first
	wide = 11, high = 9, -- what one bumps into while it rests
	home = 13, roof = 15, climb = 60, -- how wide a house is for it, how high its roof, and the most it runs up
	need = 3, trip = 2.2, knot = 40, -- so many laces tied, seconds until it lands on its nose, and how long it lies there
}
Huge.Whale = { -- the one in the sky with a room in it
	room = 44, seats = 4, -- how high its floor is, and how many armchairs stand there
	suck = 2.5, rise = 1.6, stay = 15, -- seconds it is announced, until somebody sits in there, and until it lets them out by itself
	turns = 3, window = 9, -- so many turns of the pepper mill, with no longer between two of them
	sneeze = 2, dizzy = 36, -- seconds it goes ahh, and how long it has the hiccups after that
}
Huge.Peak = { -- the volcano on two legs
	side = 7.5, foot = 7, bottom = 15, -- from its middle to each foot, how wide a foot is, and the ground it sits on
	beat = 1.9, pace = 12, tread = 1.8, -- seconds for one step, how long that is, and how long it is announced
	heave = 2.6, sit = 2, rest = 14, -- seconds it holds its belly, until it sits, and how long it has to
	rounds = 1, fro = 0.75, -- how often one has to run round it, and how much to and fro it takes in a building
	daze = 2.2, nap = 36, -- seconds until it falls over, and how long it sleeps
}
Huge.Fly = 1.4 -- seconds through the air for everybody who is let go

-- Where somebody is on that way. t: 0 to 1.
function Huge.flight(from: Vector3, to: Vector3, t: number): Vector3
	t = math.clamp(t, 0, 1)
	local high = 10 + (to - from).Magnitude * 0.18
	return from:Lerp(to, t) + Vector3.yAxis * high * 4 * t * (1 - t)
end

-- And where the worm's head is between coming up and going down.
function Huge.arc(from: Vector3, to: Vector3, t: number): Vector3
	return from:Lerp(to, t) + Vector3.yAxis * (Huge.Worm.high * 4 * t * (1 - t))
end

return Huge
