--!strict
-- What happens to the furniture when something runs into it: small things fly, tall things tip over onto the next one, the rest
-- bursts. Pure rules in map space, for every generated map. A broken thing no longer blocks anybody, so it is also taken off the
-- creatures' floors here. SmashService does it to the real parts, clients draw it from the fate of each thing.
local Smash = {}

export type Class = "Light" | "Firm" | "Tall" | "Fixed"
export type Fate = {
	index: number, how: "Throw" | "Topple" | "Burst", wait: number, -- seconds until it starts
	x: number, z: number, -- the way it goes
	landX: number, landZ: number, w: number, d: number, -- the middle and the size of what ends up on the floor
}
type Rect = { x: number, z: number, w: number, d: number }
type Watched = { floor: any, base: { boolean }, body: number, ignore: { [string]: boolean }, wide: boolean }
export type State = {
	plan: any, layout: any, broken: { [number]: boolean }, watched: { Watched }, random: Random,
	walls: { Rect }, sight: { boolean }?,
}

-- Light things fly at a touch. Firm ones only give way to something heavy. Tall ones tip over. Fixed ones hold the roof up.
Smash.Class = {
	Basket = "Light", Display = "Light", Crate = "Light", Chair = "Light", Boxes = "Light", Plant = "Light", Cooler = "Light",
	Trolleys = "Firm", Pallet = "Firm", Till = "Firm", Counter = "Firm", Freezer = "Firm", Desk = "Firm", Table = "Firm", Copier = "Firm", Cubicle = "Firm", HalfWall = "Firm",
	Shelf = "Tall", Rack = "Tall", Locker = "Tall", Fridge = "Tall", Oven = "Tall", Cabinet = "Tall", CabinetRow = "Tall", ServerRack = "Tall",
	Pillar = "Fixed",
} :: { [string]: Class }
Smash.Weight = { Light = 0, Firm = 1, Tall = 1, Fixed = math.huge } :: { [string]: number }
Smash.Force = 1 -- a charge goes through this much and is stopped by the next thing
Smash.Slide = 6 -- a tipping shelf is pushed this far, which is how it reaches the next row
Smash.Fall = 0.55 -- seconds from standing to lying
Smash.Chain = 3 -- shelves that take each other down
Smash.Fly = 22 -- how far light things are thrown by a charge

function Smash.new(plan: any, layout: any, seed: number): State
	return { plan = plan, layout = layout, broken = {}, watched = {}, random = Random.new(seed), walls = table.clone(plan.walls) }
end

function Smash.class(state: State, index: number): Class
	return Smash.Class[state.plan.things[index].kind] or "Firm"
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
	for _, watched in state.watched do
		local floor, body = watched.floor, watched.body - 0.01
		if (only and only ~= watched) or (removed and watched.ignore[removed]) then
			continue
		end
		-- A door or counter can strand a pocket beyond its own footprint. Every hunter can reach reception.
		local wide = watched.wide and state.plan.shifts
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
			local reached = layout.walk({ rooms = state.plan.rooms, walls = state.walls, things = standing }, watched.body)
			for id = 1, #floor.blocked do
				floor.blocked[id] = reached[id] == nil
			end
		end
		for row = math.ceil((gone.z - gone.d / 2 - body) / step), math.floor((gone.z + gone.d / 2 + body) / step) do
			for column = math.ceil((gone.x - gone.w / 2 - body + half) / step), math.floor((gone.x + gone.w / 2 + body + half) / step) do
				if row < 0 or column < 0 or row >= side or column >= side then
					continue
				end
				local id, x, z = row * side + column + 1, column * step - half, row * step
				local blocked, cover = watched.base[id], (state.sight :: { boolean })[id]
				for i = #state.plan.walls + 1, #state.walls do
					local wall = state.walls[i]
					blocked = blocked or covers(wall, body, x, z)
					cover = cover or covers(wall, -0.01, x, z)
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
	local index = table.find(state.walls, rect, #state.plan.walls + 1)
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
	for i = #state.plan.walls + 1, #state.walls do
		refresh(state, state.walls[i], watched)
	end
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

-- Breaks one thing, pushed along dx, dz. charge: hard enough to take others with it. Returns what happens to everything involved.
function Smash.hit(state: State, index: number, dx: number, dz: number, charge: boolean?): { Fate }
	local fates: { Fate } = {}
	local long = math.sqrt(dx * dx + dz * dz)
	if long < 1e-3 then
		local turn = state.random:NextNumber(0, math.pi * 2)
		dx, dz, long = math.sin(turn), math.cos(turn), 1
	end
	dx, dz = dx / long, dz / long

	local function hurt(i: number, wayX: number, wayZ: number, wait: number, link: number)
		local thing, class = state.plan.things[i], Smash.class(state, i)
		if state.broken[i] or class == "Fixed" then
			return
		end
		state.broken[i] = true
		refresh(state, thing, nil, class)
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
		elseif class == "Tall" then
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

-- A hunter runs into whatever stands at x, z. Small things fly aside. In a charge it goes through bigger ones too, until its force is
-- spent. Returns if it can go on, and what broke.
function Smash.ram(state: State, mind: any, floor: any, x: number, z: number, body: number): (boolean, { Fate })
	local fates: { Fate } = {}
	local step = state.layout.Step
	local cellX, cellZ = math.round(x / step) * step, math.round(z / step) * step -- floors think in points, so ask for the same point
	local charge, stopped = mind.mode == "Charge", false
	for _, index in Smash.touching(state, cellX, cellZ, body) do
		local class = Smash.class(state, index)
		local weight = Smash.Weight[class]
		if state.broken[index] or (weight > 0 and not charge) or class == "Fixed" then
			continue
		elseif weight > 0 then
			mind.force = (mind.force or Smash.Force) - weight
			stopped = stopped or mind.force < 0
		end
		local thing = state.plan.things[index]
		local wayX, wayZ = math.sin(mind.yaw), math.cos(mind.yaw)
		if class == "Light" then -- to the side it was hit from
			wayX, wayZ = wayX * 8 + thing.x - mind.x, wayZ * 8 + thing.z - mind.z
		end
		for _, fate in Smash.hit(state, index, wayX, wayZ, true) do
			table.insert(fates, fate)
		end
	end
	local id = math.round(z / step) * state.layout.Side + math.round((x + state.layout.Half) / step) + 1
	return not stopped and floor.blocked[id] == false, fates
end

-- Everything within reach of something that comes down from above.
function Smash.crush(state: State, x: number, z: number, radius: number): { Fate }
	local fates = {}
	for _, index in Smash.touching(state, x, z, radius * 0.8) do
		local thing = state.plan.things[index]
		for _, fate in Smash.hit(state, index, thing.x - x, thing.z - z) do
			table.insert(fates, fate)
		end
	end
	return fates
end

-- Is this spot under what a fate leaves on the floor?
function Smash.under(fate: Fate, x: number, z: number): boolean
	return math.abs(x - fate.landX) <= fate.w / 2 + 0.5 and math.abs(z - fate.landZ) <= fate.d / 2 + 0.5
end

return Smash
