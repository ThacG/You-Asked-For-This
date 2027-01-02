--!strict
-- The rules of the zoo: where an enclosure begins and ends, its gate, what each animal likes and what it does for that, the little train, the
-- march of the penguins and the aviary. Pure, so tests/zoo.luau can play them. Everything is in map space: z grows away from the capsule.
local Zoo = {}

export type Point = { x: number, z: number }
export type Rect = { x: number, z: number, w: number, d: number }
-- x, z: the middle. outX, outZ: the way its gate looks. off: how far the gate is from the middle of the front. side: 1 or -1, which way round
-- it is furnished. door: which of its side walls has the staff door, 1 or -1 along the front. shift: the number of its gate in plan.shifts
export type Yard = { kind: string, x: number, z: number, outX: number, outZ: number, off: number, side: number, door: number?, shift: number? }
export type Ring = { x: number, half: number, near: number, far: number, round: number, tight: number?, way: number } -- a rectangle with round corners, tight: how round on the side next to the capsule if not the same. way: 1 or -1, which way things go
export type Crossing = { x: number, z: number, s: number } -- s: how far along the track
export type Park = {
	middle: number, aviary: Point, yards: { Yard }, vault: number, kitchen: number, -- vault, kitchen: numbers in yards
	track: Ring, halt: number, crossings: { Crossing }, march: Ring, sprinklers: { Point }, doors: { Rect },
}

-- Enclosures -----------------------------------------------------------------------------------------------------

Zoo.Wide, Zoo.Deep, Zoo.Wall = 48, 44, 2 -- an enclosure from outside, and how thick its wall is
Zoo.Gate = 16 -- the opening for the gate. The two leaves are 7 wide each, and a post stands on either side
Zoo.Kinds = { "Hippo", "Giraffes", "Penguins", "Flamingos", "Meerkats", "Lion", "Reptiles", "Monkeys" }
-- What stands in each of them: piece, along the front, and how deep behind it.
Zoo.Stands = {
	Hippo = { { "Hippo", 0, 29 } },
	Giraffes = { { "LookoutTower", -14, 33 }, { "ZooGiraffe", 6, 32 }, { "ZooGiraffe", 18, 30 } },
	Penguins = { { "IceRock", -8, 32 } },
	Flamingos = {},
	Meerkats = { { "MeerkatMound", 0, 28 } },
	Lion = { { "LionCave", -6, 31 }, { "SleepingLion", -14, 13 } },
	Reptiles = { { "ReptileHouse", 0, 34 } },
	Monkeys = { { "MonkeyHut", 0, 31 } },
	Kitchen = { { "ArtCrates", -18, 38 }, { "SupplyCrate", -11, 38 }, { "StrapCrate", 11, 38 }, { "ArtCrates", 18, 38 }, { "WaterTrough", 0, 38 } },
	Vault = {},
} :: { [string]: { { any } } }
Zoo.Bins = { { "Fruit", -12, 29 }, { "Fish", 0, 29 }, { "Leaves", 12, 29 } } :: { { any } } -- in the kitchen
Zoo.Plinth = { 0, 30 } -- where the golden giraffe waits
Zoo.Pond = { u = 0, v = 24, wide = 13 } -- of the flamingos
Zoo.Mud = { u = 0, v = 27, wide = 15 } -- of the hippo
Zoo.Green = { { "FernPatch", -19, 38 }, { "FernPatch", 18, 37 }, { "FernPatch", -19, 9 }, { "FernPatch", 19, 22 } } -- what grows along the walls: only to look at
Zoo.Planted = { Hippo = 4, Monkeys = 4, Flamingos = 4, Giraffes = 0, Lion = 2, Penguins = 0, Meerkats = 2 } :: { [string]: number } -- so many of them
Zoo.Pool = { u = 12, v = 15, wide = 8 } -- of the penguins
Zoo.Mouth = { v = 21, wide = 11, deep = 8, high = 9 } -- of the hippo, while it is open
Zoo.Tyre = { u = 0, v = 22, high = 4 } -- where the monkeys hang things

function Zoo.spot(yard: Yard, u: number, v: number): (number, number) -- along the front, and how far behind it
	local along, out = u * yard.side, Zoo.Deep / 2 - v
	return yard.x - yard.outZ * along + yard.outX * out, yard.z + yard.outX * along + yard.outZ * out
end

function Zoo.locally(yard: Yard, x: number, z: number): (number, number) -- and the other way round
	local dx, dz = x - yard.x, z - yard.z
	return (dz * yard.outX - dx * yard.outZ) * yard.side, Zoo.Deep / 2 - dx * yard.outX - dz * yard.outZ
end

function Zoo.turn(yard: Yard): number -- the angle of everything that looks at the gate
	return math.atan2(yard.outX, yard.outZ)
end

function Zoo.box(yard: Yard): Rect
	return { x = yard.x, z = yard.z, w = if yard.outX ~= 0 then Zoo.Deep else Zoo.Wide, d = if yard.outX ~= 0 then Zoo.Wide else Zoo.Deep }
end

-- Is this inside the walls of an enclosure, and at least so far away from them?
function Zoo.inside(yard: Yard, x: number, z: number, more: number?): boolean
	local u, v = Zoo.locally(yard, x, z)
	local edge = Zoo.Wall + (more or 0)
	return math.abs(u) < Zoo.Wide / 2 - edge and v > edge and v < Zoo.Deep - edge
end

-- And is it in the one where these live?
function Zoo.at(park: Park, kind: string, x: number, z: number, more: number?): boolean
	for _, yard in park.yards do
		if yard.kind == kind and Zoo.inside(yard, x, z, more) then
			return true
		end
	end
	return false
end

function Zoo.pen(park: Park, x: number, z: number): Yard? -- whose enclosure is this, walls included?
	for _, yard in park.yards do
		local box = Zoo.box(yard)
		if math.abs(x - box.x) < box.w / 2 and math.abs(z - box.z) < box.d / 2 then
			return yard
		end
	end
	return nil
end

-- What the ground is made of: every animal has its own, the visitors walk on paving with lawns in it, and grass grows outside the track.
Zoo.Soils = { Hippo = "Trail", Giraffes = "Sawdust", Meerkats = "Sawdust", Lion = "Sawdust", Monkeys = "FairGrass", Flamingos = "FairGrass", Vault = "FairGrass" } :: { [string]: string }
function Zoo.soil(park: Park, x: number, z: number, lawn: number): string? -- lawn: -1 to 1, drifts over the land
	local yard = Zoo.pen(park, x, z)
	if yard then
		return Zoo.Soils[yard.kind] or "TownSquare"
	end
	local track = park.track
	local within = math.abs(x - track.x) < track.half - 5 and z > track.near + 5 and z < track.far - 5
	return if within and lawn < 0.3 then "Paving" else nil
end

function Zoo.gate(yard: Yard): Rect -- the wall that closes it
	local x, z = Zoo.spot(yard, yard.off * yard.side, Zoo.Wall / 2)
	return { x = x, z = z, w = if yard.outX ~= 0 then Zoo.Wall else Zoo.Gate, d = if yard.outX ~= 0 then Zoo.Gate else Zoo.Wall }
end

-- The pieces of the wall: kind, along the front, how deep, and if it runs from front to back. Whole ones are 16 long, half ones 8.
function Zoo.walls(yard: Yard): { { any } }
	local list: { { any } } = {}
	local off = yard.off * yard.side -- spot() turns the sides round, and the gate has to stay where it is
	local function run(from: number, to: number, v: number)
		while to - from > 0.1 do
			local long = if to - from >= 16 then 16 else 8
			table.insert(list, { if long == 16 then "ZooWall" else "ZooWallHalf", from + long / 2, v, false })
			from += long
		end
	end
	run(-Zoo.Wide / 2, off - Zoo.Gate / 2, 1)
	run(off + Zoo.Gate / 2, Zoo.Wide / 2, 1)
	run(-Zoo.Wide / 2, Zoo.Wide / 2, Zoo.Deep - 1)
	for _, side in { -1, 1 } do -- the staff door is near the front, where nothing large stands in the way
		for _, one in if yard.door == side then { { "ZooStaffDoor", 6 }, { "ZooWall", 18 }, { "ZooWall", 34 } } else { { "ZooWall", 10 }, { "ZooWall", 26 }, { "ZooWallHalf", 38 } } do
			table.insert(list, { one[1], side * (Zoo.Wide / 2 - 1), one[2], true })
		end
	end
	return list
end

-- Gates ----------------------------------------------------------------------------------------------------------

Zoo.Moves = 2 -- seconds a gate takes
Zoo.Waits = 3 -- and so long it waits for somebody to get out of the way, before it opens again
Zoo.Shut = 3 -- so many are shut in the beginning
Zoo.Caged = 25 -- seconds a hunter stays in there
Zoo.Again = 1.5 -- and if it knows the trick already
Zoo.Anger = { warn = 0.8, pace = 1.1 } -- afterwards
Zoo.Breaks = 3 -- as strong as this, a charge goes through a gate. See power in Fit
Zoo.Holds = 1 -- seconds both levers of the treasure have to be held
Zoo.Lean = 30 -- and so long somebody can hold one, before they have to take hold again

-- Food -----------------------------------------------------------------------------------------------------------

Zoo.Likes = { Hippo = "Fruit", Giraffes = "Leaves", Penguins = "Fish", Flamingos = "Fish", Meerkats = "Fruit", Lion = "Fish", Monkeys = "Fruit" } :: { [string]: string }
Zoo.Lasts = 60 -- seconds of a favour
Zoo.Gifts = { 2, 4 } -- in the mouth of the hippo
Zoo.Lick = 30 -- so long somebody may stay on the lookout, then a giraffe takes them down
Zoo.View = { lasts = 10, rest = 40, every = 0.5 } -- what they see from there
Zoo.Tower = { high = 24, half = 7 }
Zoo.Lift = { wait = 1, up = 3, stay = 4, down = 2, wide = 6 } -- the head of a giraffe: how long it waits with somebody on it, goes up, stays there and comes down
Zoo.Head = { from = { 6, 15, 1.2 }, to = { -3.6, 31, 24 } } -- where it is below and above: along the front, how deep, how high
Zoo.Points = 90 -- how far away somebody can see where the meerkats point
Zoo.Snore = 24 -- how close to the lion a noise counts
Zoo.Loud = 100 -- and how loud it has to be
Zoo.Roar = { reach = 120, lasts = 8 }
Zoo.Still = { Flamingos = 1, Reptiles = 2 } :: { [string]: number } -- seconds without a step until nobody sees you
Zoo.Slow = 1.5 -- studs a second that still count as standing
Zoo.Monkey = { reach = 14, rest = 30, most = 2 } -- how close they get at a pocket, how long they look at what they have, and how much they bring

-- The head of the giraffe, so many seconds after somebody stood on it: 0 is down, 1 is up. Nil: it is back and waits.
function Zoo.rises(since: number): number?
	local lift = Zoo.Lift
	local function ease(t: number): number
		return t * t * (3 - 2 * t)
	end
	if since < 0 then
		return 0
	elseif since < lift.up then
		return ease(since / lift.up)
	elseif since < lift.up + lift.stay then
		return 1
	elseif since < lift.up + lift.stay + lift.down then
		return ease(1 - (since - lift.up - lift.stay) / lift.down)
	end
	return nil
end

-- Where it is then: along the front, how deep, how high. Up first and then over to the tower, so that it goes through nothing.
function Zoo.head(share: number): (number, number, number)
	local a, b = Zoo.Head.from, Zoo.Head.to
	local over = math.clamp(share * 2 - 1, 0, 1)
	return a[1] + (b[1] - a[1]) * over, a[2] + (b[2] - a[2]) * over, a[3] + (b[3] - a[3]) * share
end

-- Rings: the track of the train and the march of the penguins -------------------------------------------------------

function Zoo.length(ring: Ring): number
	local near, far = ring.tight or ring.round, ring.round
	return 4 * ring.half + 2 * (ring.far - ring.near) + (math.pi - 4) * (near + far)
end

-- So far along a ring: where that is, and which way it goes there. It starts in the middle of the side next to the capsule.
function Zoo.along(ring: Ring, s: number): (number, number, number, number)
	local near, far = ring.tight or ring.round, ring.round -- how round its corners are, on the side next to the capsule and on the other one
	local front, back, side = ring.half - near, ring.half - far, ring.far - ring.near - near - far
	local function bend(cu: number, cz: number, r: number, from: number, gone: number): (number, number, number, number) -- from: the angle it begins at
		local a = from + gone / r
		return ring.x + (cu + math.sin(a) * r) * ring.way, cz - math.cos(a) * r, math.cos(a) * ring.way, math.sin(a)
	end
	local function line(u: number, z: number, du: number, dz: number): (number, number, number, number)
		return ring.x + u * ring.way, z, du * ring.way, dz
	end
	s %= Zoo.length(ring)
	if s < front then
		return line(s, ring.near, 1, 0)
	end
	s -= front
	if s < near * math.pi / 2 then
		return bend(front, ring.near + near, near, 0, s)
	end
	s -= near * math.pi / 2
	if s < side then
		return line(ring.half, ring.near + near + s, 0, 1)
	end
	s -= side
	if s < far * math.pi / 2 then
		return bend(back, ring.far - far, far, math.pi / 2, s)
	end
	s -= far * math.pi / 2
	if s < 2 * back then
		return line(back - s, ring.far, -1, 0)
	end
	s -= 2 * back
	if s < far * math.pi / 2 then
		return bend(-back, ring.far - far, far, math.pi, s)
	end
	s -= far * math.pi / 2
	if s < side then
		return line(-ring.half, ring.far - far - s, 0, -1)
	end
	s -= side
	if s < near * math.pi / 2 then
		return bend(-front, ring.near + near, near, math.pi * 1.5, s)
	end
	return line(s - near * math.pi / 2 - front, ring.near, 1, 0)
end

-- How far along a ring the nearest point to this one is, and how far away.
function Zoo.nearest(ring: Ring, x: number, z: number): (number, number)
	local best, far = 0, math.huge
	for s = 0, Zoo.length(ring), 2 do
		local px, pz = Zoo.along(ring, s)
		local away = (px - x) ^ 2 + (pz - z) ^ 2
		if away < far then
			best, far = s, away
		end
	end
	return best, math.sqrt(far)
end

-- The train --------------------------------------------------------------------------------------------------------

Zoo.Round = 80 -- seconds once round, the halt at the entrance included
Zoo.Halt = 7
Zoo.Start = 3 -- seconds until it is at full speed, and as long to stop
Zoo.Whistle = 3 -- seconds before a crossing
Zoo.Train = { engine = 14, wagon = 11, gap = 1, wide = 6, count = 3 }
Zoo.Seats = { -1.4, 1.4 } -- two side by side in every wagon
Zoo.Sit = 2.6 -- how high
Zoo.Nose = 4 -- so many people fit on it
Zoo.Clear = 5 -- this far from the middle of the track it touches nobody

-- How far the train has gone since the gates opened, and how fast it is. It waits at the halt first.
function Zoo.gone(ring: Ring, seconds: number): (number, number)
	local round, into = math.floor(seconds / Zoo.Round), seconds % Zoo.Round
	local long = Zoo.length(ring)
	local rides = Zoo.Round - Zoo.Halt
	local fast, t = long / (rides - Zoo.Start), into - Zoo.Halt
	local gone, speed
	if seconds < 0 or t <= 0 then
		gone, speed = 0, 0
	elseif t < Zoo.Start then
		gone, speed = fast * t * t / (2 * Zoo.Start), fast * t / Zoo.Start
	elseif t < rides - Zoo.Start then
		gone, speed = fast * (t - Zoo.Start / 2), fast
	else
		local left = rides - t
		gone, speed = long - fast * left * left / (2 * Zoo.Start), fast * left / Zoo.Start
	end
	return math.max(0, round) * long + gone, speed
end

-- How far behind the nose the middle of each part is: the engine first, then the wagons.
function Zoo.behind(part: number): number
	local train = Zoo.Train
	return if part == 1 then train.engine / 2 else train.engine + (part - 1) * train.gap + (part - 1.5) * train.wagon
end

function Zoo.long(): number
	return Zoo.Train.engine + Zoo.Train.count * (Zoo.Train.wagon + Zoo.Train.gap)
end

-- The train in the world, for the server and for clients. base: the zero of the map on its ground. part: 1 is the engine.
function Zoo.car(base: CFrame, ring: Ring, nose: number, part: number): CFrame
	local x, z, dx, dz = Zoo.along(ring, nose - Zoo.behind(part))
	return base * CFrame.new(-x, 0, z) * CFrame.Angles(0, -math.atan2(dx, dz), 0) -- models look along +Z
end

-- And its seats: two in every wagon, and after those the ones on the nose.
function Zoo.sits(base: CFrame, ring: Ring, nose: number, seat: number): CFrame
	local wagons = Zoo.Train.count * 2
	if seat <= wagons then
		return Zoo.car(base, ring, nose, 1 + math.ceil(seat / 2)) * CFrame.new(Zoo.Seats[(seat - 1) % 2 + 1], Zoo.Sit, 0) * CFrame.Angles(0, math.pi, 0)
	end
	return Zoo.car(base, ring, nose, 1) * CFrame.new((seat - wagons - (Zoo.Nose + 1) / 2) * 1.5, Zoo.Sit, Zoo.Train.engine / 2 + 1.2) * CFrame.Angles(0, math.pi, 0)
end

-- Where the nose is: how far along the ring.
function Zoo.nose(park: Park, seconds: number): (number, number)
	local gone, speed = Zoo.gone(park.track, seconds)
	return (park.halt + gone) % Zoo.length(park.track), speed
end

-- Is somebody in front of it? body: half of how wide they are.
function Zoo.hit(park: Park, nose: number, x: number, z: number, body: number): boolean
	local px, pz, dx, dz = Zoo.along(park.track, nose)
	local ahead, across = (x - px) * dx + (z - pz) * dz, math.abs((x - px) * dz - (z - pz) * dx)
	return ahead > -3 and ahead < body + 1.5 and across < Zoo.Train.wide / 2 + body
end

-- From here to the next bend: how far along it lets go of whoever it pushes.
function Zoo.bend(ring: Ring, s: number): number
	local front, side, arc = ring.half - ring.round, ring.far - ring.near - 2 * ring.round, math.pi / 2 * ring.round
	local long, best = Zoo.length(ring), math.huge
	for _, middle in { front + arc / 2, front + arc * 1.5 + side, 3 * front + arc * 2.5 + side, 3 * front + arc * 3.5 + 2 * side } do
		local far = (middle - s) % long
		if far > 6 then
			best = math.min(best, far)
		end
	end
	return best
end

-- Which crossing it is about to whistle at: the number of it, when its nose is so many seconds away.
function Zoo.whistles(park: Park, nose: number, speed: number): number?
	local long = Zoo.length(park.track)
	for i, one in park.crossings do
		local far = (one.s - nose) % long
		if speed > 3 and far < speed * Zoo.Whistle and far > speed * (Zoo.Whistle - 0.6) then
			return i
		end
	end
	return nil
end

-- The march -------------------------------------------------------------------------------------------------------

Zoo.March = { count = 12, apart = 4, wide = 6, lasts = 60 } -- wide: how close a hunter dares to come to one of them

-- Where one of them walks, so many seconds after the line set off.
function Zoo.marches(ring: Ring, from: number, seconds: number, number: number): (number, number, number, number)
	return Zoo.along(ring, from + Zoo.length(ring) * seconds / Zoo.March.lasts - (number - 1) * Zoo.March.apart)
end

-- Animals whose gate is broken stroll along the same way, much slower.
Zoo.Strolls = { Penguins = true, Flamingos = true, Meerkats = true, Monkeys = true } :: { [string]: boolean } -- the others are too comfortable
Zoo.Stroll = { pace = 3, wide = 5, slow = 0.6, apart = 6 } -- slow: how quick anybody is who pushes past them
function Zoo.strolls(ring: Ring, from: number, seconds: number, number: number): (number, number, number, number)
	return Zoo.along(ring, from + seconds * Zoo.Stroll.pace - number * Zoo.Stroll.apart)
end

-- The aviary ------------------------------------------------------------------------------------------------------

Zoo.Aviary = { half = 32, round = 30, echo = 2, hide = 6, rest = 25, runs = 15, loud = 200 } -- round: from its middle to the glass. hide: seconds the parrots are in the air

function Zoo.caged(park: Park, x: number, z: number): boolean -- inside the glass
	return (x - park.aviary.x) ^ 2 + (z - park.aviary.z) ^ 2 < Zoo.Aviary.round ^ 2
end

-- Sprinklers: on for a while, then off.
Zoo.Sprinkler = { every = 12, lasts = 4, wide = 7, slow = 0.65 }
function Zoo.sprays(seconds: number, number: number): boolean
	return (seconds + number * 5) % Zoo.Sprinkler.every < Zoo.Sprinkler.lasts
end

-- The sign of the empty enclosure. Three lines about whoever stands in it.
Zoo.Habits = { "HABITAT: offices, and wherever there is a %s.", "DIET: cold coffee. Carries %s in its pockets.", "HABITS: %s. Please do not feed." }
function Zoo.habit(line: number, load: number, sneaks: boolean): string
	if line == 1 then
		return "deadline"
	elseif line == 2 then
		return if load == 0 then "nothing" elseif load == 1 then "one thing it will not share" else `{load} things it will not share`
	end
	return if sneaks then "sneaks, and thinks nobody has noticed" else "runs first and reads signs later"
end

-- Nothing that somebody needs may be here: on the track, or behind the gate that only opens for two.
function Zoo.off(park: Park, x: number, z: number, more: number?): boolean
	local edge = more or 0
	local vault = Zoo.box(park.yards[park.vault])
	if math.abs(x - vault.x) < vault.w / 2 + edge + 2 and math.abs(z - vault.z) < vault.d / 2 + edge + 2 then -- a shut gate needs room for whoever stands in front of it
		return true
	end
	for _, yard in park.yards do -- nor in the way of any other gate, where a shut one would stand on it
		local gate = Zoo.gate(yard)
		if math.abs(x - gate.x) < gate.w / 2 + edge + 2 and math.abs(z - gate.z) < gate.d / 2 + edge + 2 then
			return true
		end
	end
	local track, clear = park.track, Zoo.Clear + edge
	local u = math.abs(x - track.x)
	local inner = u < track.half - clear and z > track.near + clear and z < track.far - clear
	local outer = u > track.half + clear or z < track.near - clear or z > track.far + clear
	return not inner and not outer
end

return Zoo
