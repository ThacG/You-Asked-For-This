--!strict
-- Where the signs hang that lead back to the capsule, and which way they point. They follow the way one walks, never the straight line.
-- Pure rules in map space, see Shop/Layout: no parts, no players. Maps/SignBoard draws them.
local Layout = require(script.Parent.Shop.Layout)

-- Door: over the opening one leaves through. Blade: beside it, straight out from the wall, for whoever comes along that wall.
-- toX, toZ: the way to go. arrow: On is straight through, Up and Down are stairs.
export type Mark = { room: number, kind: "Door" | "Blade", x: number, y: number, z: number, toX: number, toZ: number, arrow: "On" | "Up" | "Down", w: number, h: number, d: number, open: boolean }
export type Cross = { x: number, z: number, toX: number, toZ: number } -- a post at a crossing of streets
export type Look = { back: string, ink: string, wood: boolean? }
-- stone: a cornice stands out around the wide openings
export type Heights = { open: { [string]: number }, high: (z: number) -> number, stone: boolean?, door: ((link: any) -> number)? }

local Signs = {}

Signs.Low = 8.4 -- nothing of a blade hangs lower. Players are five studs high, and jump in between
Signs.Blade = { w = 2.8, h = 1.5, d = 0.3, out = 2 } -- out: its middle from the wall, close enough to fall with the wall, see SmashService
Signs.Plate = { w = 5, h = 1.3, d = 0.3 }
Signs.Staff = 4000 -- studs a way through a staff room counts extra, because its other door may be hard to find
local SHIFT = 400 -- from one storey to the next, see Storeys

-- One lit sign for every building, and a board of wood with an arrow where nobody would have hung one.
local LIT: Look = { back = "1F5A45", ink = "D9FFEF" }
local WOOD: Look = { back = "6B4A2E", ink = "8FF0C6", wood = true }
Signs.Looks = { Mansion = WOOD, Cavern = WOOD } :: { [string]: Look }

function Signs.look(id: string): Look
	return Signs.Looks[id] or LIT
end

-- How far b lies along Z from a. Storeys lie behind each other in map space and above each other in the world.
local function apart(a: number, b: number): number
	return (b - a + SHIFT / 2) % SHIFT - SHIFT / 2
end

local function gap(ax: number, az: number, bx: number, bz: number): number
	return math.sqrt((bx - ax) ^ 2 + apart(az, bz) ^ 2)
end

-- From an opening into one of its rooms.
function Signs.into(room: any, link: any): (number, number)
	if link.along == "X" then
		return 0, math.sign(apart(link.z, room.box.z))
	end
	return math.sign(room.box.x - link.x), 0
end

-- For every room the opening on the shortest walk to the capsule. Openings that can shut are never used.
function Signs.ways(plan: any): { [number]: any }
	local moves: { [number]: boolean } = {}
	for _, shift in plan.shifts or {} do
		moves[shift.link] = true
	end
	local doors: { [number]: { any } } = {}
	for i, link in plan.links do
		if not moves[i] then
			for _, id in { link.a, link.b } do
				doors[id] = doors[id] or {}
				table.insert(doors[id], link)
			end
		end
	end
	local far: { [number]: number }, exits: { [number]: any }, done: { [number]: boolean } = { [1] = 0 }, {}, {}
	while true do
		local id: number?, least = nil, math.huge
		for other, steps in far do
			if not done[other] and (steps < least or steps == least and other < (id or math.huge)) then
				id, least = other, steps
			end
		end
		if not id then
			return exits
		end
		done[id] = true
		local room = plan.rooms[id]
		for _, link in doors[id] or {} do
			local other = plan.rooms[if link.a == id then link.b else link.a]
			local steps = least + gap(room.box.x, room.box.z, link.x, link.z) + gap(link.x, link.z, other.box.x, other.box.z) + (if room.wide then 0 else Signs.Staff)
			if not done[other.id] and steps < (far[other.id] or math.huge) then
				far[other.id], exits[other.id] = steps, link
			end
		end
	end
end

local function storey(z: number): number
	return math.max(0, math.floor((z + 20) / SHIFT))
end

-- Up or down, when the way goes over stairs.
local function arrow(plan: any, room: any, link: any): "On" | "Up" | "Down"
	local there = plan.rooms[if link.a == room.id then link.b else link.a]
	if room.kind ~= "Stairs" and there.kind == "Stairs" then
		local here, levels = storey(room.box.z), plan.storeys or { 0 }
		for _, stair in plan.stairs or {} do
			if stair.room == there.id then
				local to = if stair.from == here then stair.to else stair.from
				return if (levels[to + 1] or to) > (levels[here + 1] or here) then "Up" else "Down"
			end
		end
	end
	return "On"
end

local function touches(a: any, x: number, z: number, w: number, d: number): boolean
	return math.abs(a.x - x) < (a.w + w) / 2 and math.abs(a.z - z) < (a.d + d) / 2
end

-- Is there a wall that stays to hang it on, and nothing in the way?
local function hangs(plan: any, room: any, link: any, x: number, z: number): boolean
	local size, alongX = Signs.Blade, link.along == "X"
	local baseX, baseZ = if alongX then x else link.x, if alongX then link.z else z
	local held = false
	if math.abs(x - room.box.x) > room.box.w / 2 - 1 or math.abs(z - room.box.z) > room.box.d / 2 - 1 then -- past the corner of the room
		return false
	end
	local w, d = if alongX then size.d + 0.4 else size.w, if alongX then size.w else size.d + 0.4
	for _, wall in plan.walls do
		if touches(wall, baseX, baseZ, 0.6, 0.6) then
			held = true
		elseif touches(wall, x, z, w, d) then
			return false
		end
	end
	for _, shift in plan.shifts or {} do
		if touches(shift.wall, baseX, baseZ, 1, 1) or touches(shift.wall, x, z, w, d) then
			return false
		end
	end
	for _, other in plan.links do -- never in an opening
		local long = other.width + 1
		if touches({ x = other.x, z = other.z, w = if other.along == "X" then long else 5, d = if other.along == "X" then 5 else long }, x, z, w, d) then
			return false
		end
	end
	for _, hole in if plan.belts then plan.belts.holes else {} do -- the belts of the airport go through walls
		if touches({ x = hole.x, z = hole.z, w = 14, d = 14 }, baseX, baseZ, 0, 0) then
			return false
		end
	end
	for _, thing in plan.things do
		if thing.h > Signs.Low - 0.4 and touches(thing, x, z, w + 0.4, d + 0.4) then
			return false
		end
	end
	return held
end

-- Every sign of a building. taken: on which side of an opening something else hangs already, 1 or -1.
function Signs.list(plan: any, heights: Heights, taken: ((link: any) -> number)?): { Mark }
	local list: { Mark } = {}
	local ways = Signs.ways(plan)
	local openings: { [number]: number } = {}
	for _, link in plan.links do
		openings[link.a], openings[link.b] = (openings[link.a] or 0) + 1, (openings[link.b] or 0) + 1
	end
	for _, room in plan.rooms do
		local link = ways[room.id]
		if not link then
			continue
		end
		local outX, outZ = Signs.into(room, link)
		local alongX, up = link.along == "X", arrow(plan, room, link)
		local from, high = heights.open[link.kind], heights.high(link.z)
		local off = if heights.stone and link.kind == "Wide" then 1.3 else 0.75 -- in front of the keystone
		local plate = Signs.Plate
		table.insert(list, {
			room = room.id, kind = "Door", x = link.x + outX * off, y = if heights.door then heights.door(link) else math.min(from + math.min(high - from, 2) / 2 - 0.1, high - plate.h / 2 - 0.15), z = link.z + outZ * off,
			toX = -outX, toZ = -outZ, arrow = up, w = if alongX then plate.w else plate.d, h = plate.h, d = if alongX then plate.d else plate.w, open = link.kind == "Open",
		})
		-- A second one wherever there is a choice. In a small room with one door nobody needs it.
		if room.kind == "Stairs" or not room.wide or ((openings[room.id] or 0) < 3 and room.w * room.h < 2) then
			continue
		end
		local blade = Signs.Blade
		local used = if taken then taken(link) else 0 -- 0: nothing hangs there
		local first = if used == 0 then 1 else -used
		for _, side in { first, -first } do
			local aside = side * (link.width / 2 + 1.6)
			local x, z = link.x + outX * blade.out + (if alongX then aside else 0), link.z + outZ * blade.out + (if alongX then 0 else aside)
			if side ~= used and hangs(plan, room, link, x, z) then
				table.insert(list, {
					room = room.id, kind = "Blade", x = x, y = Signs.Low + blade.h / 2, z = z, toX = -outX, toZ = -outZ, arrow = up,
					w = if alongX then blade.d else blade.w, h = blade.h, d = if alongX then blade.w else blade.d, open = false,
				})
				break
			end
		end
	end
	return list
end

-- Which way the arrow points for somebody who reads this face: 1 to the right, -1 to the left, 0 straight on. All in the world, on the flat.
function Signs.side(faceX: number, faceZ: number, toX: number, toZ: number): number
	local right = toX * faceZ - toZ * faceX -- whoever reads it looks against the face
	return if math.abs(right) < 0.5 then 0 else math.sign(right)
end

-- A post at every crossing of the streets, on the pavement, towards the street with the shortest walk home.
-- foot: steps on foot from the capsule, see Layout.walk.
function Signs.crossings(plan: any, foot: { [number]: number }): { Cross }
	local town, list = plan.town, {}
	if not town then
		return list
	end
	local function steps(x: number, z: number): number
		if math.abs(x) > Layout.Half or z < 0 then
			return math.huge
		end
		return foot[math.round(z / Layout.Step) * Layout.Side + math.round((x + Layout.Half) / Layout.Step) + 1] or math.huge
	end
	for _, x in town.xs do
		for _, z in town.zs do
			local round = x == town.x and z == town.z
			local arm, corner = if round then 40 else 26, if round then 22.5 else 15
			local best, toX, toZ = math.huge, 0, 0
			for _, way in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
				local far = steps(x + way[1] * arm, z + way[2] * arm)
				if far < best then
					best, toX, toZ = far, way[1], way[2]
				end
			end
			if best == math.huge then
				continue
			end
			local spot: Cross?, least = nil, math.huge -- the corner one reaches first on the way home
			for _, side in { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } } do
				local px, pz = x + side[1] * corner, z + side[2] * corner
				local far, free = steps(px, pz), true
				for _, thing in plan.things do
					free = free and not touches(thing, px, pz, 3, 3)
				end
				if free and far < least then
					spot, least = { x = px, z = pz, toX = toX, toZ = toZ }, far
				end
			end
			if spot then
				table.insert(list, spot)
			end
		end
	end
	return list
end

return Signs
