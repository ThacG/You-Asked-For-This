--!strict
-- The monsters that are huge by nature and work like nothing else in the game: the sandworm, the cyclops and the haunted house on legs.
-- What the server and every screen have to agree on: how big they are, how long each of their moves takes, and the way through the air of
-- somebody they let go. What they decide is in Creatures/Huge, the server around it is HugeService, and HugeController draws them.
local Huge = {}

Huge.List = { Sandworm = true, Cyclops = true, HauntedHouse = true } :: { [string]: boolean }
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
