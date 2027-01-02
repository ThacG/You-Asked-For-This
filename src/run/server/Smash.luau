--!strict
-- What happens to a building when something runs into it: small things fly, tall things tip over onto the next one, the rest
-- bursts. The strong ones also go through inner walls, and the strongest through the roof. Pure rules in map space, for every generated
-- map. Whatever is broken no longer blocks anybody, so it is also taken off the creatures' floors here. SmashService does it to the
-- real parts, clients draw it from the fate of each thing.
local Furniture = require(game:GetService("ReplicatedStorage").Run.Furniture)

local Smash = {}

export type Class = "Light" | "Firm" | "Tall" | "Fixed"
export type Fate = {
	index: number, how: "Throw" | "Topple" | "Burst", wait: number, -- seconds until it starts
	x: number, z: number, -- the way it goes
	landX: number, landZ: number, w: number, d: number, -- the middle and the size of what ends up on the floor
}
export type Rect = { x: number, z: number, w: number, d: number }
export type Breach = { wall: Rect, gone: Rect, left: { Rect }, outX: number?, outZ: number?, home: number? } -- a wall, the piece that is missing now, and what still stands. out: nothing but the end of the map is behind it. home: this whole house came down
type Watched = { floor: any, base: { boolean }, body: number, ignore: { [string]: boolean }, wide: boolean }
export type State = {
	plan: any, layout: any, broken: { [number]: boolean }, watched: { Watched }, random: Random,
	walls: { Rect }, fixed: number, -- the first of them, this many, never move. The others are doors of the back office, see Shifts.
	sight: { boolean }?, breached: boolean,
	pits: { Rect & { wades: number? } }, -- holes in the ice, lava: nothing walks over them, everything sees across. wades: from this size on they do
}

-- Light things fly at a touch. Firm ones only give way to something heavy. Tall ones tip over. Fixed ones only give way to the strongest.
Smash.Class = {
	Basket = "Light", Display = "Light", Crate = "Light", Chair = "Light", Boxes = "Light", Plant = "Light", Cooler = "Light",
	Trolleys = "Firm", Pallet = "Firm", Till = "Firm", Counter = "Firm", Freezer = "Firm", Desk = "Firm", Table = "Firm", Copier = "Firm", Cubicle = "Firm", HalfWall = "Firm",
	Shelf = "Tall", Rack = "Tall", Locker = "Tall", Fridge = "Tall", Oven = "Tall", Cabinet = "Tall", CabinetRow = "Tall", ServerRack = "Tall",
	Pillar = "Fixed",
} :: { [string]: Class }
for kind, row in Furniture.List do
	Smash.Class[kind] = row.class
end
-- Everything on a map can break. This is how strong something has to be for the heavy things, 3 for whatever is not listed. The pyramid
-- and a dig only lose chips, because a contract can need them.
Smash.Rock = {
	DesertRock = 2, DesertSlab = 2, MossBoulder = 2, BeachRock = 2, SeaweedRock = 2, TidePool = 2,
	Hoodoo = 3, RockArch = 3, StoneHead = 3, DesertWell = 3, SmileStone = 3,
	RedBarn = 4, GrainSilo = 4,
	CraterDrill = 4, TickleHead = 3,
	SlothTemple = 4, KapokTree = 3, TempleWall = 3, IdolStand = math.huge, -- the stand stays, or the plate could not be fooled
	DivingBell = math.huge, SeaDome = 4, SunkenShip = 4, ShipStern = 4, TempleGate = 3, WhaleBones = 3, CoralArch = 3, -- a bell never breaks
	Keep = 4, GateHouse = 4, CornerTower = 4, RingWall = 4, RingWallBroken = 3, StableRow = 3, BlacksmithHouse = 3, -- only a giant gets through the wall
	ClockTower = 4, BakeryHouse = 4, BarberHouse = 4, FireEscapeHouse = 4, BrownstoneHouse = 4, Cinema = 4, -- what a town is made of
	ZooAviary = 4, LookoutTower = 3, LionCave = 3, ReptileHouse = 3, MonkeyHut = 3, IceRock = 3, ZooGate = 3, StoneElephant = 3, MeerkatMound = 2, ZooWall = 2, ZooWallHalf = 2, ZooStaffDoor = 2,
	BigWheel = 4, GrandStall = 3, RideStation = 3, CoasterPost = 3, CoasterSkirt = 2, BumperHall = 4, FlumeRock = 4, FlumeBase = 3, FlumePool = 3, TeacupRide = 3, GhostFront = 3, GhostHall = 4, ParkGate = 3, PrizeBell = 3,
	ShipStairs = 4, ShipFunnel = 4, ShipEngine = 3, ShipColumn = 2, SunPool = 3,
	Lighthouse = 4, ShipWreck = 4, OldBus = 4, Pyramid = math.huge, DigMound = math.huge,
} :: { [string]: number }
Smash.Weight = { Light = 0, Firm = 1, Tall = 1, Fixed = 2 } :: { [string]: number }
-- What a monster can do to a building, see power in Fit: 1 pushes small things aside, 2 breaks furniture in a charge,
-- 3 runs through inner walls, 4 comes through the roof and nothing stops it. A charge goes through this much and is stopped by the next thing.
Smash.Force = { 0, 1, 2, math.huge }
Smash.Keep = 26 -- the building stays whole this close to the capsule door
Smash.Slide = 6 -- a tipping shelf is pushed this far, which is how it reaches the next row
Smash.Fall = 0.55 -- seconds from standing to lying
Smash.Chain = 3 -- shelves that take each other down
Smash.Fly = 22 -- how far light things are thrown by a charge

function Smash.new(plan: any, layout: any, seed: number): State
	return { plan = plan, layout = layout, broken = {}, watched = {}, random = Random.new(seed), walls = table.clone(plan.walls), fixed = #plan.walls, breached = false, pits = {} }
end

-- Never breaks, whatever hits it: holes, the pumps of the ship, the hotel's lift, and the desk with the lever of the airport, and no animal of the zoo.
Smash.Never = { LiftDoor = true, ControlDesk = true, Hippo = true, ZooGiraffe = true, SleepingLion = true, ShipVoid = true, ShipHatch = true, ShipPump = true } :: { [string]: boolean }

function Smash.class(state: State, index: number): Class
	return Smash.Class[state.plan.things[index].kind] or "Firm"
end

-- How strong something has to be to break this kind of heavy thing.
function Smash.need(kind: string): number
	return Smash.Rock[kind] or 3
end

local function strength(mighty: (boolean | number)?): number
	return if mighty == true then 4 elseif type(mighty) == "number" then mighty else 0
end

-- The same map without the things of some classes: what the ground looks like to something that runs straight through them.
function Smash.without(plan: any, classes: { [string]: boolean }): any
	local left = table.clone(plan)
	left.things = {}
	for _, thing in plan.things do
		if not classes[Smash.Class[thing.kind] or "Firm"] then
			table.insert(left.things, thing)
		end
	end
	return left
end

local function covers(thing: any, edge: number, x: number, z: number): boolean
	return math.abs(x - thing.x) <= thing.w / 2 + edge and math.abs(z - thing.z) <= thing.d / 2 + edge
end

local TALL, LOW = 6, 3 -- as in Grid

local function refresh(state: State, gone: Rect, only: Watched?, removed: Class?)
	local layout, things = state.layout, state.plan.things
	local step, side, half = layout.Step, layout.Side, layout.Half
	local rows = state.plan.rows or side
	for _, watched in state.watched do
		local floor, body = watched.floor, watched.body - 0.01
		if (only and only ~= watched) or (removed and watched.ignore[removed]) then
			continue
		end
		-- A door or counter can strand a pocket beyond its own footprint. Every hunter can reach reception.
		local wide = watched.wide and (state.plan.shifts or state.breached)
		local standing = {}
		local near = {}
		for i, thing in things do
			if state.broken[i] or watched.ignore[Smash.Class[thing.kind] or "Firm"] then
				continue
			end
			if wide then
				table.insert(standing, thing)
			end
			if math.abs(thing.x - gone.x) < (thing.w + gone.w) / 2 + body * 2 + 1 and math.abs(thing.z - gone.z) < (thing.d + gone.d) / 2 + body * 2 + 1 then
				table.insert(near, thing)
			end
		end
		if wide then
			local reached = layout.walk({ rooms = state.plan.rooms, walls = state.walls, things = standing, rows = state.plan.rows, portals = state.plan.portals }, watched.body)
			for id = 1, #floor.blocked do
				floor.blocked[id] = reached[id] == nil
			end
			for _, pit in state.pits do -- the walk above knows nothing of them
				if watched.body < (pit.wades or math.huge) then
					for row = math.max(0, math.ceil((pit.z - pit.d / 2 - 0.5) / step)), math.min(rows - 1, math.floor((pit.z + pit.d / 2 + 0.5) / step)) do
						for column = math.max(0, math.ceil((pit.x - pit.w / 2 - 0.5 + half) / step)), math.min(side - 1, math.floor((pit.x + pit.w / 2 + 0.5 + half) / step)) do
							floor.blocked[row * side + column + 1] = true
						end
					end
				end
			end
		end
		for row = math.ceil((gone.z - gone.d / 2 - body) / step), math.floor((gone.z + gone.d / 2 + body) / step) do
			for column = math.ceil((gone.x - gone.w / 2 - body + half) / step), math.floor((gone.x + gone.w / 2 + body + half) / step) do
				if row < 0 or column < 0 or row >= rows or column >= side then
					continue
				end
				local id, x, z = row * side + column + 1, column * step - half, row * step
				local blocked, cover = watched.base[id], (state.sight :: { boolean })[id]
				for i = state.fixed + 1, #state.walls do
					local wall = state.walls[i]
					blocked = blocked or covers(wall, body, x, z)
					cover = cover or covers(wall, -0.01, x, z)
				end
				for _, pit in state.pits do
					blocked = blocked or (watched.body < (pit.wades or math.huge) and covers(pit, 0.5, x, z)) -- right up to the edge
				end
				local tall, low = cover, cover
				for _, thing in near do
					blocked = blocked or covers(thing, body, x, z)
					tall = tall or (thing.h >= TALL and covers(thing, -0.01, x, z))
					low = low or (thing.h >= LOW and covers(thing, -0.01, x, z))
				end
				if not wide then
					floor.blocked[id] = blocked
				end
				floor.tall[id], floor.low[id] = tall, low
			end
		end
	end
end

-- Keep the permanent walls separate so opening a door never clears its jambs.
function Smash.wall(state: State, rect: Rect, closed: boolean)
	local index = table.find(state.walls, rect, state.fixed + 1)
	if closed and not index then
		table.insert(state.walls, rect)
	elseif not closed and index then
		table.remove(state.walls, index)
	else
		return
	end
	refresh(state, rect)
end

-- ignore: classes this floor never counted. wide: its body cannot enter staff rooms.
function Smash.watch(state: State, floor: any, body: number, ignore: { [string]: boolean }?, wide: boolean?)
	local bare = table.clone(state.plan)
	bare.things = {}
	state.sight = state.sight or state.layout.blocked(bare, 0)
	local watched = { floor = floor, base = state.layout.blocked(bare, body), body = body, ignore = ignore or {}, wide = wide == true }
	table.insert(state.watched, watched)
	for i = state.fixed + 1, #state.walls do
		refresh(state, state.walls[i], watched)
	end
	for _, pit in state.pits do
		refresh(state, pit, watched)
	end
end

-- A hole in the ice opens, or freezes over.
function Smash.pit(state: State, rect: Rect, open: boolean)
	local index = table.find(state.pits, rect)
	if open and not index then
		table.insert(state.pits, rect)
	elseif not open and index then
		table.remove(state.pits, index)
	else
		return
	end
	refresh(state, rect)
end

-- What is left of a rectangle after another one is taken out of it.
function Smash.carve(rect: Rect, hole: Rect): { Rect }
	local left: { Rect } = {}
	local x1, x2, z1, z2 = rect.x - rect.w / 2, rect.x + rect.w / 2, rect.z - rect.d / 2, rect.z + rect.d / 2
	local a1, a2, b1, b2 = math.max(x1, hole.x - hole.w / 2), math.min(x2, hole.x + hole.w / 2), math.max(z1, hole.z - hole.d / 2), math.min(z2, hole.z + hole.d / 2)
	if a1 >= a2 or b1 >= b2 then
		return { rect }
	end
	local function keep(fromX: number, toX: number, fromZ: number, toZ: number)
		if toX - fromX > 0.05 and toZ - fromZ > 0.05 then
			table.insert(left, { x = (fromX + toX) / 2, z = (fromZ + toZ) / 2, w = toX - fromX, d = toZ - fromZ })
		end
	end
	keep(x1, x2, z1, b1)
	keep(x1, x2, b2, z2)
	keep(x1, a1, b1, b2)
	keep(a2, x2, b1, b2)
	return left
end

local function indoors(state: State, x: number, z: number): boolean
	for _, room in state.plan.rooms do
		if math.abs(x - room.box.x) <= room.box.w / 2 and math.abs(z - room.box.z) <= room.box.d / 2 then
			return true
		end
	end
	return false
end

local STUB = 3 -- a piece of wall shorter than this falls over with the rest

local HOUSE = 24 -- the walls of a house are no further than this from its middle

local function house(state: State, wall: Rect): number?
	local best, close = nil :: number?, HOUSE
	for i, home in state.plan.homes or {} do
		local far = math.sqrt((home.x - wall.x) ^ 2 + (home.z - wall.z) ^ 2)
		if far < close then
			best, close = i, far
		end
	end
	return best
end

-- Knocks a hole into every wall that is in the way. Moving walls and the walls around the capsule hold. Power 4 also opens the outer
-- walls of a building, where SmashService puts an edge nobody sees, and brings a whole house down.
function Smash.breach(state: State, hole: Rect, power: number?): { Breach }
	local done: { Breach } = {}
	local all = (power or 4) >= 4
	local fallen: { [number]: boolean } = {}
	for _, wall in table.move(state.walls, 1, state.fixed, 1, {}) do
		local alongX = wall.w >= wall.d
		if math.abs(wall.x - hole.x) >= (wall.w + hole.w) / 2 or math.abs(wall.z - hole.z) >= (wall.d + hole.d) / 2 then
			continue
		elseif (wall :: any).firm then
			local home = if all then house(state, wall) else nil
			local at = home and state.plan.homes[home]
			if home and at and not fallen[home] and math.sqrt(at.x ^ 2 + at.z ^ 2) - 14 > Smash.Keep then
				fallen[home] = true
			end
			continue
		end
		local middle, half = if alongX then wall.x else wall.z, math.max(wall.w, wall.d) / 2
		local at, reach = if alongX then hole.x else hole.z, (if alongX then hole.w else hole.d) / 2
		local from, to = math.max(middle - half, math.floor((at - reach) / 2) * 2), math.min(middle + half, math.ceil((at + reach) / 2) * 2)
		if from - (middle - half) < STUB then
			from = middle - half
		end
		if middle + half - to < STUB then
			to = middle + half
		end
		local centre = (from + to) / 2
		local x, z = if alongX then centre else wall.x, if alongX then wall.z else centre
		local offX, offZ = if alongX then 0 else 2, if alongX then 2 else 0
		local before, behind = indoors(state, x - offX, z - offZ), indoors(state, x + offX, z + offZ)
		if to <= from or z < 2 or math.sqrt(x * x + z * z) - (to - from) / 2 < Smash.Keep or not (before or behind) or (before ~= behind and (not all or state.plan.land or z > 390)) then
			continue
		end
		local gone: Rect = { x = x, z = z, w = if alongX then to - from else wall.w, d = if alongX then wall.d else to - from }
		local left = Smash.carve(wall, gone)
		table.remove(state.walls, table.find(state.walls, wall) :: number)
		state.fixed -= 1
		for _, piece in left do
			table.insert(state.walls, 1, piece)
			state.fixed += 1
		end
		local out = if before == behind then 0 elseif before then 1 else -1
		table.insert(done, { wall = wall, gone = gone, left = left, outX = if out == 0 then nil else math.sign(offX) * out, outZ = if out == 0 then nil else math.sign(offZ) * out })
	end
	for i = state.fixed, 1, -1 do
		local wall = state.walls[i]
		local home = if (wall :: any).firm then house(state, wall) else nil
		if home and fallen[home] then
			table.remove(state.walls, i)
			state.fixed -= 1
			table.insert(done, { wall = wall, gone = wall, left = {}, home = home })
		end
	end
	if #done > 0 then
		state.breached = true
		for _, one in done do
			state.sight = state.sight and Smash.ground(state, state.sight, one.gone, -0.01)
			for _, watched in state.watched do
				Smash.ground(state, watched.base, one.gone, watched.body - 0.01)
			end
		end
		for _, one in done do
			refresh(state, one.gone)
		end
	end
	return done
end

-- Works out again where nothing but walls is in the way, around a wall that is gone.
function Smash.ground(state: State, blocked: { boolean }, gone: Rect, body: number): { boolean }
	local layout = state.layout
	local step, side, half = layout.Step, layout.Side, layout.Half
	local rows = state.plan.rows or side
	local reach = math.max(body, 0.01) -- the ends of the hole count too
	for row = math.max(0, math.ceil((gone.z - gone.d / 2 - reach) / step)), math.min(rows - 1, math.floor((gone.z + gone.d / 2 + reach) / step)) do
		for column = math.max(0, math.ceil((gone.x - gone.w / 2 - reach + half) / step)), math.min(side - 1, math.floor((gone.x + gone.w / 2 + reach + half) / step)) do
			local x, z = column * step - half, row * step
			local hit = not indoors(state, x, z)
			for i = 1, if hit then 0 else state.fixed do
				if covers(state.walls[i], body, x, z) then
					hit = true
					break
				end
			end
			blocked[row * side + column + 1] = hit
		end
	end
	return blocked
end

-- How deep a strip of ground fits outside this hole before the next room begins.
function Smash.outside(state: State, breach: Breach, most: number): number
	local gone, outX, outZ = breach.gone, breach.outX or 0, breach.outZ or 0
	local half = math.max(gone.w, gone.d) / 2 + 2
	for deep = 2, most, 2 do
		for _, side in { -half, -half / 2, 0, half / 2, half } do
			if indoors(state, gone.x + outX * deep + math.abs(outZ) * side, gone.z + outZ * deep + math.abs(outX) * side) then
				return deep - 2
			end
		end
	end
	return most
end

-- Everything still standing that a body at this spot touches.
function Smash.touching(state: State, x: number, z: number, body: number): { number }
	local found = {}
	for i, thing in state.plan.things do
		if not state.broken[i] and covers(thing, body, x, z) then
			table.insert(found, i)
		end
	end
	return found
end

-- How far something can go from here before a wall stops it.
local function room(state: State, x: number, z: number, dx: number, dz: number, most: number, half: number): number
	local far = most
	for _, wall in state.walls do
		for _, way in { 0, -half, half } do -- its middle and both ends
			local ax, az = x - dz * way, z + dx * way
			local near, last = 0, far
			for _, axis in { { ax, dx, wall.x, wall.w }, { az, dz, wall.z, wall.d } } do
				local from, go, middle, size = axis[1], axis[2], axis[3], axis[4]
				if math.abs(go) < 1e-3 then
					if math.abs(from - middle) > size / 2 then
						last = -1
					end
				else
					local a, b = (middle - size / 2 - from) / go, (middle + size / 2 - from) / go
					near, last = math.max(near, math.min(a, b)), math.min(last, math.max(a, b))
				end
			end
			if near <= last then
				far = near
			end
		end
	end
	return far
end

-- In open places one model can be several things. They all go together.
local function gone(state: State, index: number, class: Class)
	local things = state.plan.things
	local piece = things[index].piece
	for i = if piece then 1 else index, if piece then #things else index do
		if not state.broken[i] and things[i].piece == piece then
			state.broken[i] = true
			refresh(state, things[i], nil, class)
		end
	end
end

-- Breaks one thing, pushed along dx, dz. charge: hard enough to take others with it. Returns what happens to everything involved.
-- mighty: how strong it was, for heavy things, see Smash.Rock. True means as strong as it gets.
function Smash.hit(state: State, index: number, dx: number, dz: number, charge: boolean?, mighty: (boolean | number)?): { Fate }
	local fates: { Fate } = {}
	local strong = strength(mighty)
	local long = math.sqrt(dx * dx + dz * dz)
	if long < 1e-3 then
		local turn = state.random:NextNumber(0, math.pi * 2)
		dx, dz, long = math.sin(turn), math.cos(turn), 1
	end
	dx, dz = dx / long, dz / long

	local function hurt(i: number, wayX: number, wayZ: number, wait: number, link: number)
		local thing, class = state.plan.things[i], Smash.class(state, i)
		if state.broken[i] or Smash.Never[thing.kind] or (class == "Fixed" and strong < Smash.need(thing.kind)) then
			return
		end
		gone(state, i, class)
		local fate: Fate = { index = i, how = "Burst", wait = wait, x = wayX, z = wayZ, landX = thing.x, landZ = thing.z, w = thing.w, d = thing.d }
		table.insert(fates, fate)
		if class == "Light" then
			local fly = (if charge then Smash.Fly else 7) * state.random:NextNumber(0.6, 1)
			local turn = state.random:NextNumber(-0.5, 0.5)
			local outX, outZ = wayX * math.cos(turn) - wayZ * math.sin(turn), wayX * math.sin(turn) + wayZ * math.cos(turn)
			local far = math.max(0, room(state, thing.x, thing.z, outX, outZ, fly, 0) - thing.w / 2)
			fate.how, fate.x, fate.z = "Throw", outX, outZ
			fate.landX, fate.landZ = thing.x + outX * far, thing.z + outZ * far
			if charge and link < Smash.Chain then -- whatever it lands on
				for _, other in Smash.touching(state, fate.landX, fate.landZ, 1.5) do
					if Smash.class(state, other) == "Light" then
						hurt(other, outX, outZ, wait + 0.6, link + 1)
					end
				end
			end
		elseif class == "Tall" or (class == "Fixed" and thing.h > math.max(thing.w, thing.d) * 1.8) then -- trees, masts and pillars too
			-- It falls over its long edge, never lengthways.
			local alongX = thing.w > thing.d or (thing.w == thing.d and math.abs(wayX) < math.abs(wayZ))
			local push = if alongX then wayZ else wayX
			local sign = if math.abs(push) > 0.05 then math.sign(push) elseif state.random:NextNumber() < 0.5 then -1 else 1
			local fallX, fallZ = if alongX then 0 else sign, if alongX then sign else 0
			local wide, deep = if alongX then thing.w else thing.d, if alongX then thing.d else thing.w
			local free = room(state, thing.x, thing.z, fallX, fallZ, deep / 2 + Smash.Slide + thing.h, wide / 2 - 0.5) - deep / 2
			if free < thing.h then
				return -- no space to fall, so it breaks where it stands
			end
			local slide = math.min(Smash.Slide, free - thing.h)
			local far = deep / 2 + slide + thing.h / 2
			fate.how, fate.x, fate.z = "Topple", fallX, fallZ
			fate.landX, fate.landZ = thing.x + fallX * far, thing.z + fallZ * far
			fate.w, fate.d = if alongX then wide else thing.h, if alongX then thing.h else wide
			if link < Smash.Chain then
				for other, one in state.plan.things do
					local overX, overZ = (one.w + fate.w) / 2 - math.abs(one.x - fate.landX), (one.d + fate.d) / 2 - math.abs(one.z - fate.landZ)
					-- It has to reach it, and not just brush past its corner.
					if not state.broken[other] and overX >= -0.05 and overZ >= -0.05 and (if alongX then overX else overZ) > 3 and Smash.class(state, other) ~= "Firm" then
						hurt(other, fallX, fallZ, wait + Smash.Fall, link + 1)
					end
				end
			end
		end
	end
	hurt(index, dx, dz, 0, 1)
	return fates
end

-- Somebody very strong picks up the nearest thing and throws it to a spot. wait: seconds until it leaves the floor.
function Smash.grab(state: State, mind: any, toX: number, toZ: number, reach: number, wait: number): Fate?
	local best, close = nil :: number?, reach
	for i, thing in state.plan.things do
		local gap = math.sqrt(math.max(0, math.abs(mind.x - thing.x) - thing.w / 2) ^ 2 + math.max(0, math.abs(mind.z - thing.z) - thing.d / 2) ^ 2)
		if gap < close and not state.broken[i] and Smash.class(state, i) ~= "Fixed" and not Smash.Never[thing.kind] and math.max(thing.w, thing.d) <= 12 and math.sqrt(thing.x ^ 2 + thing.z ^ 2) > Smash.Keep then
			best, close = i, gap
		end
	end
	if not best then
		return nil
	end
	local thing = state.plan.things[best]
	gone(state, best, Smash.class(state, best))
	local dx, dz = toX - thing.x, toZ - thing.z
	local far = math.max(math.sqrt(dx * dx + dz * dz), 0.1)
	return { index = best, how = "Throw", wait = wait, x = dx / far, z = dz / far, landX = toX, landZ = toZ, w = thing.w, d = thing.d }
end

-- A hunter runs into whatever stands at x, z. Small things fly aside. In a charge it goes through bigger ones too, and with enough power
-- through walls, until its force is spent. Returns if it can go on, what broke, and which walls did.
function Smash.ram(state: State, mind: any, floor: any, x: number, z: number, body: number): (boolean, { Fate }, { Breach })
	local fates: { Fate }, breaches: { Breach } = {}, {}
	local step, power = state.layout.Step, mind.power or 2
	local cellX, cellZ = math.round(x / step) * step, math.round(z / step) * step -- floors think in points, so ask for the same point
	local charge, stopped = mind.mode == "Charge", false
	local function spend(weight: number)
		mind.force = (mind.force or Smash.Force[power]) - weight
		stopped = stopped or mind.force < 0
	end
	for _, index in Smash.touching(state, cellX, cellZ, body) do
		local class = Smash.class(state, index)
		local weight = Smash.Weight[class]
		if state.broken[index] or Smash.Never[state.plan.things[index].kind] or (weight > 0 and (not charge or power < 2)) or (class == "Fixed" and power < Smash.need(state.plan.things[index].kind)) then
			continue
		elseif class == "Fixed" and power == 2 then -- a small rock takes all it has
			spend(1)
		elseif weight > 0 then
			spend(weight)
		end
		local thing = state.plan.things[index]
		local wayX, wayZ = math.sin(mind.yaw), math.cos(mind.yaw)
		if class == "Light" then -- to the side it was hit from
			wayX, wayZ = wayX * 8 + thing.x - mind.x, wayZ * 8 + thing.z - mind.z
		end
		for _, fate in Smash.hit(state, index, wayX, wayZ, true, power) do
			table.insert(fates, fate)
		end
	end
	if charge and power >= 3 and not stopped then
		breaches = Smash.breach(state, { x = cellX, z = cellZ, w = body * 2 + 1, d = body * 2 + 1 }, power)
		if #breaches > 0 then
			spend(1)
		end
	end
	local id = math.round(z / step) * state.layout.Side + math.round((x + state.layout.Half) / step) + 1
	return not stopped and floor.blocked[id] == false, fates, breaches
end

-- Everything within reach of something that comes down from above.
-- Also returns what only lost a few chips.
function Smash.crush(state: State, x: number, z: number, radius: number, mighty: (boolean | number)?): ({ Fate }, { number })
	local fates, chips = {}, {}
	for _, index in Smash.touching(state, x, z, radius * 0.8) do
		local thing = state.plan.things[index]
		if Smash.Rock[thing.kind] == math.huge and strength(mighty) >= 3 then
			table.insert(chips, index)
		end
		for _, fate in Smash.hit(state, index, thing.x - x, thing.z - z, false, mighty) do
			table.insert(fates, fate)
		end
	end
	return fates, chips
end

-- Is this spot under what a fate leaves on the floor?
function Smash.under(fate: Fate, x: number, z: number): boolean
	return math.abs(x - fate.landX) <= fate.w / 2 + 0.5 and math.abs(z - fate.landZ) <= fate.d / 2 + 0.5
end

return Smash
