--!strict
-- Floors above the ground inside one building: the keep of the castle, the two houses of the town people can enter, and the staff loft of
-- the supermarket. How hunters get up there is in Upstairs, see docs/plans/DECKS.md. Pure rules, apart from Decks.fall.
-- A row is in the space of its model: the middle of its foot, looking along +Z. The solids themselves are in shared/OpenPieces.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Furniture = require(ReplicatedStorage.Run.Furniture)

export type Solid = { number } -- x, y, z, w, h, d, tilt around X, tilt around Z, as in OpenPieces
export type Storey = { y: number, x1: number, x2: number, z1: number, z2: number }
export type Lamp = { number } -- x, y, z, how far, how bright
export type Row = { floors: { Storey }, loot: { { number } }, lamps: { Lamp } } -- loot: x, z and the number of its floor
export type Loft = { x: number, z: number, intoX: number, intoZ: number, room: number, things: { number } } -- x, z: the foot of the wall it leans on
type Rect = { x: number, z: number, w: number, d: number }

local Decks = {}

Decks.Rows = {
	Keep = {
		floors = { { y = 18, x1 = -22.5, x2 = 22.5, z1 = -19.5, z2 = 15.5 }, { y = 34, x1 = -22.5, x2 = 22.5, z1 = -19.5, z2 = 15.5 } },
		loot = { { 10, -11, 1 }, { -11, 11, 1 }, { 12, 11, 1 }, { 2, -9, 2 }, { -8, 1, 2 }, { 12, 5, 2 } },
		lamps = { { 0, 29, 0, 34, 1.2 }, { 0, 43, 0, 34, 1.2 } },
	},
	Diner = {
		floors = { { y = 14, x1 = -15.3, x2 = 15.3, z1 = -10.6, z2 = 7.2 } },
		loot = { { -4.4, -1, 1 }, { 6, -2.5, 1 }, { -13, -4, 1 } },
		lamps = { { -4, 20, 2, 26, 0.9 } },
	},
	LaunderetteHouse = {
		floors = { { y = 14, x1 = -16.4, x2 = 16.4, z1 = -10.4, z2 = 6.9 } },
		loot = { { -1, 1, 1 }, { 8, 3, 1 }, { -12, -7, 1 } },
		lamps = { { 0, 20.5, 0, 28, 1 } },
	},
	LookoutTower = {
		floors = { { y = 24, x1 = -3.5, x2 = 7, z1 = -7, z2 = 3.5 }, { y = 24, x1 = -7, x2 = -3.5, z1 = -7, z2 = -2 } },
		loot = { { 4, -4, 1 }, { 0, -4, 1 } },
		lamps = { { 0, 27.5, 0, 22, 1 } },
	},
} :: { [string]: Row }

Decks.High = 6 -- whatever lies this far over the ground lies upstairs
Decks.Worth = { 1.3, 1.6 } -- one floor up, and at the top of the keep

function Decks.worth(at: Vector3): number
	return if at.Y > 30 then Decks.Worth[2] elseif at.Y > Decks.High then Decks.Worth[1] else 1
end

-- The camera stops at what it can see. Of a house with an upstairs that is its walls and floors, not its rails, steps and furniture.
function Decks.shown(kind: string, solid: Solid): boolean
	return Decks.Rows[kind] == nil or (not solid[7] and (solid[5] <= 1 or solid[5] >= 9.3))
end

type Place = { kind: string, x: number, z: number, turn: number }

-- Everything in this plan that has an upstairs.
local function places(plan: any): { Place }
	local list: { Place } = {}
	for _, one in plan.pieces or {} do
		if Decks.Rows[one.kind] then
			table.insert(list, { kind = one.kind, x = one.x, z = one.z, turn = one.turn })
		end
	end
	for _, one in plan.homes or {} do
		if Decks.Rows[one.kind] then
			table.insert(list, { kind = one.kind, x = one.x, z = one.z, turn = -math.atan2(one.outX, one.outZ) })
		end
	end
	return list
end
Decks.places = places

-- From the space of a model to the map, which runs mirrored along X, and back.
function Decks.out(at: Place, x: number, z: number): (number, number)
	local sin, cos = math.sin(at.turn), math.cos(at.turn)
	return at.x - x * cos - z * sin, at.z - x * sin + z * cos
end
function Decks.into(at: Place, x: number, z: number): (number, number)
	local sin, cos = math.sin(at.turn), math.cos(at.turn)
	local dx, dz = at.x - x, z - at.z
	return dx * cos - dz * sin, dx * sin + dz * cos
end

-- Every house people can walk into, with or without an upstairs.
function Decks.houses(plan: any): { Place }
	local list: { Place } = {}
	for _, one in plan.homes or {} do
		table.insert(list, { kind = one.kind, x = one.x, z = one.z, turn = -math.atan2(one.outX, one.outZ) })
	end
	return list
end

-- Nothing on the ground lies under the steps or in a counter of a house. The planner of the map only knows its walls.
function Decks.clear(plan: any)
	local all = places(plan)
	for _, at in Decks.houses(plan) do
		if not Decks.Rows[at.kind] and Furniture.List[at.kind].shown then
			table.insert(all, at)
		end
	end
	for _, at in all do
		for _, spots in { plan.loot, plan.food, plan.hides } do
			for i = #spots, 1, -1 do
				local x, z = Decks.into(at, spots[i].x, spots[i].z)
				for _, solid in Furniture.List[at.kind].solids or {} do
					local low, high = solid[2] - solid[5] / 2, solid[2] + solid[5] / 2
					if low < 5 and high > 0.6 and math.abs(x - solid[1]) < solid[4] / 2 + 1 and math.abs(z - solid[3]) < solid[6] / 2 + 1 then
						table.remove(spots, i)
						break
					end
				end
			end
		end
	end
end

-- Where something can lie upstairs, in map space. Y is how high over the ground, as in every list of loot.
function Decks.upper(plan: any): { Vector3 }
	local list = {}
	local height = plan.height or function(): number
		return 0
	end
	for _, at in places(plan) do
		local row = Decks.Rows[at.kind]
		for _, spot in row.loot do
			local x, z = Decks.out(at, spot[1], spot[2])
			table.insert(list, Vector3.new(x, 1.1 + row.floors[spot[3]].y + height(at.x, at.z) - height(x, z), z))
		end
	end
	return list
end

-- The floor somebody stands on up there, measured from the zero of the map. y: where their middle is. Nil on the ground.
function Decks.level(plan: any, x: number, z: number, y: number): number?
	local best = nil :: number?
	for _, at in places(plan) do
		local lx, lz = Decks.into(at, x, z)
		local base = if plan.height then plan.height(at.x, at.z) else 0
		for _, one in Decks.Rows[at.kind].floors do
			if y > base + one.y and lx >= one.x1 and lx <= one.x2 and lz >= one.z1 and lz <= one.z2 then
				best = math.max(best or -math.huge, base + one.y)
			end
		end
	end
	local loft: Loft? = plan.loft
	if loft and y > Decks.Loft.top then
		local lx, lz = Decks.inLoft(loft, x, z)
		if lx >= -2 and lx <= 14 and lz >= 0 and lz <= 11 then
			best = Decks.Loft.top
		end
	end
	return best
end

-- The roof, the porch or the rock somebody stands on in an open place, measured from the zero of the map. y: where their middle is.
function Decks.roof(plan: any, x: number, z: number, y: number): number?
	local best = nil :: number?
	local function look(kind: string, at: Place)
		local row = Furniture.List[kind]
		local reach = (row.w + row.d) / 2 + 2
		if math.abs(at.x - x) > reach or math.abs(at.z - z) > reach then
			return
		end
		local lx, lz = Decks.into(at, x, z)
		local base = if plan.height then plan.height(at.x, at.z) else 0
		for _, solid in row.solids or {} do
			local top = Decks.top(solid, lx, lz)
			if top and top > Decks.High and y > base + top - 0.5 and base + top > (best or -math.huge) then
				best = base + top
			end
		end
	end
	for _, one in plan.pieces or {} do
		look(one.kind, one)
	end
	for _, at in Decks.houses(plan) do
		look(at.kind, at)
	end
	return best
end

-- How high the upper side of a solid is over one point of its model, or nil beside it.
function Decks.top(solid: Solid, x: number, z: number): number?
	local a, b = math.rad(solid[7] or 0), math.rad(solid[8] or 0)
	local rise = math.cos(a) * math.cos(b) -- how far the side that looks up does so
	if rise < 0.2 then
		return nil
	end
	-- the axes of the box, turned around X after Z
	local half = solid[5] / 2
	local up = { -math.sin(b), rise, math.sin(a) * math.cos(b) }
	local dx, dz = x - solid[1] - up[1] * half, z - solid[3] - up[3] * half
	local dy = -(up[1] * dx + up[3] * dz) / up[2]
	local across = math.cos(b) * dx + math.cos(a) * math.sin(b) * dy + math.sin(a) * math.sin(b) * dz
	local along = -math.sin(a) * dy + math.cos(a) * dz
	if math.abs(across) > solid[4] / 2 or math.abs(along) > solid[6] / 2 then
		return nil
	end
	return solid[2] + up[2] * half + dy
end

-- The staff loft of the supermarket --------------------------------------------------------------------------------
-- An office on top of a locked store. It leans on a wall of the warehouse behind the racks. X runs along that wall, from the steps to the
-- office, and Z into the room. From the steps nobody can jump over the walls of the shop, which are 16 high.
local TOP = 8.2
local FROM, TO, LANE = -14, -2, 6 -- where the steps begin and end, and how wide they are

local function ramp(): Solid
	local run, rise = TO - FROM, TOP
	local a = math.atan2(rise, run)
	return { (FROM + TO) / 2 + math.sin(a) / 2, TOP / 2 - math.cos(a) / 2, LANE / 2, math.sqrt(run * run + rise * rise), 1, LANE, 0, math.deg(a) }
end

Decks.Loft = {
	top = TOP, from = FROM, to = TO, lane = LANE,
	office = { x = 6, z = 5.5, w = 16, d = 11, h = 17.2 }, steps = { x = (FROM + TO) / 2, z = LANE / 2, w = TO - FROM, d = LANE, h = TOP },
	-- What people stand on and bump into. The first is the store, its top is the floor of the office.
	solids = {
		{ 6, TOP / 2, 5.5, 16, TOP, 11 },
		{ 6, 12.5, 10.8, 16, 8.6, 0.4 }, { 13.8, 12.5, 5.5, 0.4, 8.6, 11 }, { -1.8, 12.5, 8.5, 0.4, 8.6, 5 }, { 6, 12.5, 0.15, 16, 8.6, 0.3 }, { 6, 17, 5.5, 16, 0.4, 11 },
		{ 8.6, TOP + 1.7, 7.7, 9, 3.4, 5 }, -- the desk
	} :: { Solid },
	flight = { ramp(), { -8, 8.5, 6.1, 12, 17, 0.2 } } :: { Solid }, -- and a pane nobody sees over the rail
	loot = { { 1.4, 8.4 }, { 1.4, 3 }, { 5.4, 3 } },
}
for i = 1, 4 do -- nobody gets under the steps
	local high = TOP * i / 5 - 0.9
	table.insert(Decks.Loft.flight, { FROM + (i + 0.5) * (TO - FROM) / 5, high / 2, LANE / 2, (TO - FROM) / 5, high, LANE })
end

function Decks.fromLoft(loft: Loft, x: number, z: number): (number, number)
	return loft.x - loft.intoZ * x + loft.intoX * z, loft.z + loft.intoX * x + loft.intoZ * z
end
function Decks.inLoft(loft: Loft, x: number, z: number): (number, number)
	local dx, dz = x - loft.x, z - loft.z
	return -dx * loft.intoZ + dz * loft.intoX, dx * loft.intoX + dz * loft.intoZ
end

local function rect(loft: Loft, x: number, z: number, w: number, d: number): Rect
	local mx, mz = Decks.fromLoft(loft, x, z)
	return if loft.intoZ ~= 0 then { x = mx, z = mz, w = w, d = d } else { x = mx, z = mz, w = d, d = w }
end

local function meets(a: Rect, b: Rect, gap: number): boolean
	return math.abs(a.x - b.x) < (a.w + b.w) / 2 + gap - 0.01 and math.abs(a.z - b.z) < (a.d + b.d) / 2 + gap - 0.01
end

-- Finds a wall for it. Changes the plan like Secrets does: two things more, and no loot under them. The shop stays as it was planned, and
-- whoever could walk somewhere before still can. Nil when there is no room, then this shop has no loft.
function Decks.loft(plan: any, layout: any, seed: number): Loft?
	local office, steps = Decks.Loft.office, Decks.Loft.steps
	local options: { Loft } = {}
	for _, room in plan.rooms do
		if room.kind ~= "Warehouse" then
			continue
		end
		local box = room.box
		local across = box.d > box.w -- its long side runs along Z
		local long, deep = math.max(box.w, box.d), math.min(box.w, box.d)
		for _, side in { -1, 1 } do
			for along = -long / 2 + 20, long / 2 - 20, 2 do
				local off = side * (deep / 2 - 0.5)
				table.insert(options, {
					x = if across then box.x + off else box.x + along, z = if across then box.z + along else box.z + off,
					intoX = if across then -side else 0, intoZ = if across then 0 else -side, room = room.id, things = {},
				})
			end
		end
	end
	Random.new(seed + 59):Shuffle(options)
	local people, hunters = layout.walk(plan, layout.Body.Player), layout.walk(plan, layout.Body.Hunter)
	local function point(x: number, z: number): number
		return math.round(z / layout.Step) * layout.Side + math.round((x + layout.Half) / layout.Step) + 1
	end
	local tries = 0
	for _, loft in options do
		local rects = { rect(loft, office.x, office.z, office.w, office.d), rect(loft, steps.x, steps.z, steps.w, steps.d) }
		local whole, before = rect(loft, 0, office.z, 28, office.d), rect(loft, FROM - 3, LANE / 2, 6, LANE)
		local free = true
		for _, thing in plan.things do -- a person fits between it and everything else
			free = free and not meets(whole, thing, 5) and not meets(before, thing, 0.5)
		end
		for _, link in plan.links do
			local x, z = Decks.inLoft(loft, link.x, link.z)
			free = free and not (math.abs(z) < 14 and math.abs(x) < 14 + link.width / 2 + 5)
		end
		for _, spots in { plan.food, plan.hides, { plan.chicken, plan.hunter } } do
			for _, spot in spots do
				free = free and not meets(whole, { x = spot.x, z = spot.z, w = 6, d = 6 }, 0)
			end
		end
		if not free then
			continue
		end
		tries += 1
		if tries > 8 then
			break
		end
		local new = table.clone(plan)
		new.things, new.loot = table.clone(plan.things), {}
		for i, kind in { "Loft", "LoftStairs" } do
			local own = rects[i]
			table.insert(new.things, { kind = kind, room = loft.room, x = own.x, z = own.z, w = own.w, d = own.d, h = if i == 1 then office.h else steps.h })
			loft.things[i] = #new.things
		end
		for _, spot in plan.loot do
			local own = { x = spot.x, z = spot.z, w = 4, d = 4 }
			if not meets(rects[1], own, 0) and not meets(rects[2], own, 0) then
				table.insert(new.loot, spot)
			end
		end
		local foot, paws = layout.walk(new, layout.Body.Player), layout.walk(new, layout.Body.Hunter)
		local fine = foot[point(before.x, before.z)] ~= nil
		for _, spots in { new.loot, plan.food, plan.hides, { plan.chicken, plan.hunter } } do
			for _, spot in spots do
				local id = point(spot.x, spot.z)
				fine = fine and foot[id] ~= nil and (hunters[id] == nil or paws[id] ~= nil)
			end
		end
		for _, link in plan.links do
			local id = point(link.x, link.z)
			fine = fine and (people[id] == nil or foot[id] ~= nil) and (hunters[id] == nil or paws[id] ~= nil)
		end
		if fine then
			plan.things, plan.loot, plan.loft = new.things, new.loot, loft
			return loft
		end
	end
	return nil
end

function Decks.loftLoot(loft: Loft): { Vector3 }
	local list = {}
	for _, spot in Decks.Loft.loot do
		local x, z = Decks.fromLoft(loft, spot[1], spot[2])
		table.insert(list, Vector3.new(x, 1.1 + TOP, z))
	end
	return list
end

-- What lay upstairs lies on the ground once the building is gone: goods, whoever is down, and the thing the crew is after. home: its folder. middle: where it stood, in the world.
function Decks.fall(home: Instance, middle: Vector3, reach: number)
	home:GetAttributeChangedSignal("Broken"):Once(function()
		local storage = require(script.Parent.Parent.Services.StorageService) :: any -- not above, or the tests would need all of the game
		local floor = require(script.Parent.Parent.Floor) :: any
		local before, x0, z0 = floor.Deck, floor.map(middle)
		floor.Deck = function(x: number, z: number, y: number): number? -- nobody stands up there any more
			return if (x - x0) ^ 2 + (z - z0) ^ 2 < reach ^ 2 or not before then nil else before(x, z, y)
		end
		task.wait(0.6)
		local function down(at: Vector3): CFrame?
			local ground = floor.at(at)
			return if ((at - middle) * Vector3.new(1, 0, 1)).Magnitude < reach and at.Y - ground > Decks.High * 0.8 then CFrame.new(at.X, ground, at.Z) else nil
		end
		(require(script.Parent.Parent.Services.CarryService) :: any).Refloat(down);
		(require(script.Parent.Parent.Services.ContractService) :: any).Refloat(down)
		for _, lying in storage.Lying() do
			local at: Vector3 = lying.position
			local ground = floor.at(at)
			if ((at - middle) * Vector3.new(1, 0, 1)).Magnitude < reach and at.Y - ground > Decks.High then
				storage.Return(lying.id, Vector3.new(at.X, ground, at.Z))
			end
		end
	end)
end

return Decks
