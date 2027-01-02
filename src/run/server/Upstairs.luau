--!strict
-- Where a body can walk above the ground of a single building: stairs, galleries, upper floors and roofs with a way up. The storeys of a
-- building made of rooms are something else, see Storeys.
-- Every model is probed once against its solid boxes, a stud at a time: how high each step is, whether there is support under the whole
-- width of the body, and how much room is over the head. What can be reached from the ground becomes the nodes of the model, and a map puts
-- them where its buildings stand. Grid searches them together with the ground. Nothing here casts a ray or needs a part.
-- The limits of the probe (the step, support on both sides, the seam between two treads) are after XyrosPath, by Thac.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Furniture = require(ReplicatedStorage.Run.Furniture)
local Decks = require(script.Parent.Shop.Decks)
local Turns = require(script.Parent.Turns)

local Upstairs = {}

type Solid = { number }
type Box = { solid: Solid, leans: boolean, x1: number, x2: number, z1: number, z2: number, low: number, high: number, ca: number, sa: number, cb: number, sb: number }
export type Model = {
	boxes: { [number]: { Box } }, reach: number, top: number, -- by square of 4 studs. reach: how far from its middle anything lies
	x: { number }, y: { number }, z: { number }, room: { number }, head: { number }, next: { { number } }, cells: { [number]: { number } },
}
export type Home = { house: boolean, kind: string, x: number, z: number, turn: number, base: number, model: Model, sin: number, cos: number }
export type Layer = {
	first: number, homes: { Home }, fallen: { [Home]: boolean }, crowd: { [any]: number }, -- first: the last number of the ground. homes: every building with a way up. fallen: those that broke. crowd: whoever hunts up there, and when it was last seen doing so. One list for the whole map, whoever came in when
	ids: { [Home]: { [number]: number } }, -- where this body gets up: from a node of the model to one in here
	x: { number }, z: { number }, up: { number }, home: { Home }, next: { { number } }, -- by number, from 1 on
	foot: { [Home]: { x: number, z: number, one: number } }, climb: { [number]: number }, -- where the way up begins on the ground, and how long it is from there to a node. With that a search goes straight for the stairs
	exits: { [Home]: { x: number, z: number } }, -- where people come out of it, once somebody asked, see Siege
	feet: { [number]: number }, joints: { [number]: { number } }, -- from a node to the ground beside it, and back
}

Upstairs.Rise = 1.45 -- from one stud to the next. Steps are lower, and the steepest ladder of the beach rises by 1.3
Upstairs.Low = 1.2 -- up to this height somebody still stands on the ground, such as a porch
Upstairs.High = 2.4 -- and from here on upstairs
Upstairs.Tall = 5.6 -- the least room over the head
Upstairs.Most = 4 -- the widest body that uses stairs, as in Kinds
Upstairs.Head = 8.2 -- and the tallest
Upstairs.Feet = 7 -- the probe keeps so much of the ground around the foot of the stairs
Upstairs.Apart = 6 -- two that stand further apart in height than this cannot touch each other
Upstairs.Pace = 0.8 -- the climb is a little slower than the flat
Upstairs.Crowd = 2 -- more than this never come up after somebody
local EYE, SQUARE, WIDE = 4.4, 4, 1024

local function key(x: number, z: number): number
	return (x + WIDE / 2) * WIDE + z + WIDE / 2
end

local function boxes(solids: { Solid }): ({ [number]: { Box } }, number, number)
	local list: { [number]: { Box } }, reach, top = {}, 0, 0
	for _, solid in solids do
		local a, b = math.rad(solid[7] or 0), math.rad(solid[8] or 0)
		local ca, sa, cb, sb = math.cos(a), math.sin(a), math.cos(b), math.sin(b)
		local w, h, d = solid[4] / 2, solid[5] / 2, solid[6] / 2
		-- around X after Z, as the parts are built
		local hx = math.abs(cb) * w + math.abs(sb) * h
		local hy = math.abs(ca * sb) * w + math.abs(ca * cb) * h + math.abs(sa) * d
		local hz = math.abs(sa * sb) * w + math.abs(sa * cb) * h + math.abs(ca) * d
		local box: Box = { solid = solid, leans = a ~= 0 or b ~= 0, x1 = solid[1] - hx, x2 = solid[1] + hx, z1 = solid[3] - hz, z2 = solid[3] + hz, low = solid[2] - hy, high = solid[2] + hy, ca = ca, sa = sa, cb = cb, sb = sb }
		reach, top = math.max(reach, math.abs(box.x1), math.abs(box.x2), math.abs(box.z1), math.abs(box.z2)), math.max(top, box.high)
		for sx = (box.x1 - 2.2) // SQUARE, (box.x2 + 2.2) // SQUARE do
			for sz = (box.z1 - 2.2) // SQUARE, (box.z2 + 2.2) // SQUARE do
				local id = key(sx, sz)
				list[id] = list[id] or {}
				table.insert(list[id], box)
			end
		end
	end
	return list, reach, top
end

local function inside(box: Box, x: number, y: number, z: number): boolean
	if x <= box.x1 or x >= box.x2 or z <= box.z1 or z >= box.z2 or y <= box.low or y >= box.high then
		return false
	elseif not box.leans then
		return true
	end
	local solid = box.solid
	local dx, dy, dz = x - solid[1], y - solid[2], z - solid[3]
	dy, dz = dy * box.ca + dz * box.sa, dz * box.ca - dy * box.sa
	dx, dy = dx * box.cb + dy * box.sb, dy * box.cb - dx * box.sb
	return math.abs(dx) < solid[4] / 2 and math.abs(dy) < solid[5] / 2 and math.abs(dz) < solid[6] / 2
end

local NONE: { Box } = {}
local AROUND = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 0.7, 0.7 }, { -0.7, 0.7 }, { 0.7, -0.7 }, { -0.7, -0.7 } }

-- house: how wide and deep it is when people walk in at the door. Then its whole ground floor counts as well, because the grid of the map is too
-- coarse for a door that is hardly wider than the body.
local function probe(solids: { Solid }, house: { w: number, d: number }?): Model?
	local near, reach, top = boxes(solids)
	local edge = math.ceil(reach) + 3
	local model: Model = { boxes = near, reach = reach, top = top, x = {}, y = {}, z = {}, room = {}, head = {}, next = {}, cells = {} }
	local function around(x: number, z: number): { Box }
		return near[key(x // SQUARE, z // SQUARE)] or NONE
	end
	local function support(list: { Box }, x: number, y: number, z: number): boolean -- something to stand on, a step up or down from here
		if y < Upstairs.Rise then
			return true
		end
		for _, box in list do
			if box.high > y - Upstairs.Rise and box.low < y + Upstairs.Rise then
				local here = Decks.top(box.solid, x, z)
				if here and math.abs(here - y) <= Upstairs.Rise then
					return true
				end
			end
		end
		return false
	end
	-- How wide a body can be that stands here, and how tall. Nothing when nobody can.
	local function fits(list: { Box }, x: number, y: number, z: number): (number, number)
		local wide, head = 2, 14
		for _, box in list do
			if box.high <= y + 1.4 or box.low >= y + 14 then
				continue
			elseif not box.leans then
				local dx, dz = math.max(box.x1 - x, x - box.x2, 0), math.max(box.z1 - z, z - box.z2, 0)
				local far = math.sqrt(dx * dx + dz * dz)
				if far < 1 and box.low >= y + Upstairs.Tall then
					head = math.min(head, box.low - y)
				elseif box.low < y + Upstairs.Tall then
					wide = math.min(wide, far)
				end
			else
				for _, far in { 0, 0.4, 1, 1.5, 2 } do
					for _, way in AROUND do
						for up = 1.5 + far, Upstairs.Tall, 0.7 do -- a slope in front of the feet is no wall
							if far < wide and inside(box, x + way[1] * far, y + up, z + way[2] * far) then
								wide = far
							end
						end
						if far <= 1 and head > Upstairs.Tall then
							for up = Upstairs.Tall, math.min(head, 9), 0.7 do
								if inside(box, x + way[1] * far, y + up, z + way[2] * far) then
									head = up
									break
								end
							end
						end
					end
				end
			end
		end
		return wide, head
	end
	local function add(x: number, y: number, z: number, wide: number, head: number): number
		local id = #model.x + 1
		model.x[id], model.y[id], model.z[id], model.room[id], model.head[id], model.next[id] = x, y, z, wide, head, {}
		return id
	end
	local function column(x: number, z: number): { number }
		local at = key(x, z)
		local known = model.cells[at]
		if known then
			return known
		end
		Turns.pause()
		local list = around(x, z)
		local heights, found = { 0 }, {}
		for _, box in list do
			local y = if box.high > 0.2 then Decks.top(box.solid, x, z) else nil
			if y and y > 0.2 then
				table.insert(heights, y)
			elseif not y and box.high > 0.2 then -- the seam between two treads
				y = Decks.top(box.solid, x + 0.3, z) or Decks.top(box.solid, x - 0.3, z) or Decks.top(box.solid, x, z + 0.3) or Decks.top(box.solid, x, z - 0.3)
				if y and y > Upstairs.Low and support(list, x + 0.3, y, z) and support(list, x - 0.3, y, z) and support(list, x, y, z + 0.3) and support(list, x, y, z - 0.3) then
					table.insert(heights, y)
				end
			end
		end
		table.sort(heights)
		local before = -9
		for _, y in heights do
			if y - before < 0.3 then
				continue
			end
			local wide, head = fits(list, x, y, z)
			if wide >= 0.4 and support(list, x + 0.5, y, z) and support(list, x - 0.5, y, z) and support(list, x, y, z + 0.5) and support(list, x, y, z - 0.5) then -- a lane of two studs always has a whole number in it with this much room
				table.insert(found, add(x, y, z, wide, head))
				before = y
			end
		end
		model.cells[at] = found
		return found
	end
	-- From the edge inwards, without a jump.
	local seen: { [number]: boolean }, queue, head, high = {}, {}, 1, 0
	for _, id in column(-edge, -edge) do
		seen[id] = true
		table.insert(queue, id)
	end
	while head <= #queue do
		local at = queue[head]
		head += 1
		local x, y, z = model.x[at], model.y[at], model.z[at]
		high = math.max(high, y)
		Turns.pause()
		for i = 1, 8 do
			local way = AROUND[i]
			local dx, dz = math.sign(way[1]), math.sign(way[2])
			if math.abs(x + dx) > edge or math.abs(z + dz) > edge then
				continue
			end
			for _, to in column(x + dx, z + dz) do
				local rise = math.abs(model.y[to] - y)
				if rise > Upstairs.Rise * (if i > 4 then 1.3 else 1) then
					continue
				elseif i > 4 then -- no cutting of corners
					local free = 0
					for _, side in { column(x + dx, z), column(x, z + dz) } do
						for _, one in side do
							if math.abs(model.y[one] - y) <= Upstairs.Rise then
								free += 1
								break
							end
						end
					end
					if free < 2 then
						continue
					end
				end
				table.insert(model.next[at], to)
				if not seen[to] then
					seen[to] = true
					table.insert(queue, to)
				end
			end
		end
	end
	if high < Upstairs.High and not house then
		return nil
	end
	-- Of the ground only what lies around the foot of the stairs is kept.
	local far: { [number]: number } = {}
	queue, head = {}, 1
	for at in seen do
		if model.y[at] > Upstairs.Low or (house and math.abs(model.x[at]) < house.w / 2 and math.abs(model.z[at]) < house.d / 2) then
			far[at] = 0
			table.insert(queue, at)
		end
	end
	while head <= #queue do
		local at = queue[head]
		head += 1
		for _, to in if far[at] < Upstairs.Feet then model.next[at] else {} do
			if not far[to] then
				far[to] = far[at] + 1
				table.insert(queue, to)
			end
		end
	end
	local small: Model = { boxes = near, reach = reach, top = top, x = {}, y = {}, z = {}, room = {}, head = {}, next = {}, cells = {} }
	local new: { [number]: number } = {}
	for at = 1, #model.x do
		if at % 64 == 0 then
			Turns.pause()
		end
		if far[at] then
			local id = #small.x + 1
			new[at] = id
			small.x[id], small.y[id], small.z[id], small.room[id], small.head[id] = model.x[at], model.y[at], model.z[at], model.room[at], model.head[at]
			local cell = key(model.x[at], model.z[at])
			small.cells[cell] = small.cells[cell] or {}
			table.insert(small.cells[cell], id)
		end
	end
	for at, id in new do
		local list = {}
		for _, to in model.next[at] do
			if new[to] then
				table.insert(list, new[to])
			end
		end
		small.next[id] = list
	end
	return small
end
Upstairs.probe = probe

local models: { [string]: Model | false } = {}

-- The model of this kind, or nothing when it has no way up. Each is probed once for all maps. house: people walk in, so it always has one.
function Upstairs.model(kind: string, house: boolean?): Model?
	local name = if house then kind .. " house" else kind
	local known = models[name]
	if known == nil then
		known = false
		local solids: { Solid }? = nil
		if kind == "Loft" then -- with the wall it leans on, the one that has no model
			local list: { Solid } = { { 0, 8, -0.5, 60, 16, 1 } }
			for _, part in { Decks.Loft.solids, Decks.Loft.flight } do
				for _, solid in part do
					table.insert(list, solid)
				end
			end
			solids = list
		else
			local row = Furniture.List[kind]
			solids = if row and math.max(row.w, row.d) >= 9 and row.h >= 4 then row.solids else nil
		end
		local first, slope = false, 0
		for _, solid in solids or {} do -- something has to begin low enough to step on, and the rest is higher
			local lean = math.abs(solid[7] or 0) + math.abs(solid[8] or 0)
			local long = if solid[7] and solid[7] ~= 0 then solid[6] else solid[4]
			local low = if lean > 0 then solid[2] - math.sin(math.rad(lean)) * long / 2 else solid[2] + solid[5] / 2
			first = first or low <= Upstairs.Rise + 0.3 and low > (if lean > 0 then -99 else 0.3) and lean <= 56
			slope += 1
		end
		local row = Furniture.List[kind]
		if solids and (house or first and slope > 2) then
			known = probe(solids, if house then { w = row.w, d = row.d } else nil) or false
		end
		models[name] = known
	end
	return known or nil
end

local function into(home: Home, x: number, z: number): (number, number)
	local dx, dz = home.x - x, z - home.z
	return dx * home.cos - dz * home.sin, dx * home.sin + dz * home.cos
end
Upstairs.into = into

-- Every building of this plan that has a way up. Remembered by the plan, so that what falls is gone for everybody.
function Upstairs.homes(plan: any): { Home }
	if plan.upstairs then
		return plan.upstairs
	end
	local list: { Home } = {}
	local function add(kind: string, x: number, z: number, turn: number, house: boolean?)
		local model = Upstairs.model(kind, house)
		if model then
			table.insert(list, { house = house == true, kind = kind, x = x, z = z, turn = turn, base = if plan.height then plan.height(x, z) else 0, model = model, sin = math.sin(turn), cos = math.cos(turn) })
		end
	end
	for _, one in plan.pieces or {} do
		add(one.kind, one.x, one.z, one.turn)
	end
	for _, one in Decks.houses(plan) do
		add(one.kind, one.x, one.z, one.turn, true)
	end
	local loft = plan.loft
	if loft then
		add("Loft", loft.x, loft.z, math.atan2(-loft.intoX, loft.intoZ))
	end
	plan.upstairs, plan.fallen, plan.crowd = list, {}, {}
	return list
end

-- A building came down, and everything upstairs with it.
function Upstairs.fall(plan: any, x: number, z: number)
	for _, home in Upstairs.homes(plan) do
		if (home.x - x) ^ 2 + (home.z - z) ^ 2 < 4 then
			plan.fallen[home] = true
		end
	end
end

-- Finds the foot of the stairs of a building and measures from there. Its nodes are the numbers from first to last.
local function measure(layer: Layer, home: Home, first: number, last: number)
	local queue, head, seen = {}, 1, {}
	for id = first, last do
		if layer.up[id] > Upstairs.High then
			seen[id] = true
			table.insert(queue, id)
		end
	end
	local foot
	while head <= #queue and not foot do -- the first ground that the upper floors lead to
		local id = queue[head]
		head += 1
		foot = if layer.feet[id] then id else nil
		for _, to in layer.next[id] do
			if not seen[to] then
				seen[to] = true
				table.insert(queue, to)
			end
		end
	end
	if not foot then
		return
	end
	layer.foot[home] = { x = layer.x[foot], z = layer.z[foot], one = foot }
	local climb = layer.climb
	climb[foot] = 0
	queue, head = { foot }, 1
	while head <= #queue do -- in rings, which is close enough to the shortest way for a hint
		local id = queue[head]
		head += 1
		for _, to in layer.next[id] do
			if not climb[to] then
				climb[to] = climb[id] + math.sqrt((layer.x[to] - layer.x[id]) ^ 2 + (layer.z[to] - layer.z[id]) ^ 2 + (layer.up[to] - layer.up[id]) ^ 2)
				table.insert(queue, to)
			end
		end
	end
end

-- What a body of this size can walk upstairs. open: can it stand on the ground here, and which number of the grid is that?
function Upstairs.layer(plan: any, first: number, body: number, tall: number, open: (number, number) -> number?): Layer?
	local homes = Upstairs.homes(plan)
	if #homes == 0 then
		return nil
	end
	local layer: Layer = { first = first, homes = homes, ids = {}, fallen = plan.fallen, crowd = plan.crowd, x = {}, z = {}, up = {}, home = {}, next = {}, foot = {}, climb = {}, exits = {}, feet = {}, joints = {} }
	local need, count = (if body <= 3 then 0.4 else body / 4) - 0.01, 0 -- whoever is no wider than a person squeezes past a rail as people do
	for _, home in if body > Upstairs.Most or tall > Upstairs.Head then {} else homes do
		local model = home.model
		local feet: { [number]: number }, queue, head, high = {}, {}, 1, 0
		local seen: { [number]: boolean } = {}
		for id = 1, #model.x do
			if model.y[id] <= Upstairs.Low and model.room[id] >= need and model.head[id] >= tall - 0.6 then
				local x, z = Decks.out(home :: any, model.x[id], model.z[id])
				local ground = open(x, z)
				if ground then
					feet[id], seen[id] = ground, true
					table.insert(queue, id)
				end
			end
		end
		while head <= #queue do
			local at = queue[head]
			head += 1
			high = math.max(high, model.y[at])
			for _, to in model.next[at] do
				if not seen[to] and model.room[to] >= need and model.head[to] >= tall - 0.6 then
					seen[to] = true
					table.insert(queue, to)
				end
			end
		end
		if high < Upstairs.High and (not home.house or body <= 2) then -- it gets no further than the first steps, and small ones find through a door on the grid
			continue
		end
		local ids: { [number]: number } = {}
		layer.ids[home] = ids
		for _, id in queue do
			count += 1
			ids[id] = count
			local x, z = Decks.out(home :: any, model.x[id], model.z[id])
			layer.x[count], layer.z[count], layer.home[count] = x, z, home
			layer.up[count] = math.max(0, home.base + model.y[id] - (if plan.height then plan.height(x, z) else 0))
			if feet[id] then
				layer.feet[count] = feet[id]
				layer.joints[feet[id]] = layer.joints[feet[id]] or {}
				table.insert(layer.joints[feet[id]], count)
			end
		end
		for _, id in queue do
			local list = {}
			for _, to in model.next[id] do
				if ids[to] then
					table.insert(list, ids[to])
				end
			end
			layer.next[ids[id]] = list
		end
		if high >= Upstairs.High then
			measure(layer, home, count - #queue + 1, count)
		end
	end
	return layer
end

-- The node somebody stands on up there, no further away than this and about as high. Nothing beside all of them.
function Upstairs.near(layer: Layer, x: number, z: number, up: number, far: number, high: number?): number?
	local best, close = nil :: number?, math.huge
	local most = high or 2
	for _, home in layer.homes do
		local reach = home.model.reach * 1.5 + far
		local ids = layer.ids[home]
		if not ids or layer.fallen[home] or math.abs(home.x - x) > reach or math.abs(home.z - z) > reach then
			continue
		end
		local lx, lz = into(home, x, z)
		local cx, cz = math.round(lx), math.round(lz)
		for ring = 0, math.ceil(far) do
			for dx = -ring, ring do
				for dz = -ring, ring do
					if math.max(math.abs(dx), math.abs(dz)) ~= ring then
						continue
					end
					for _, id in home.model.cells[key(cx + dx, cz + dz)] or {} do
						local one = ids[id]
						if one then
							local off = math.abs(layer.up[one] - up)
							local score = (cx + dx - lx) ^ 2 + (cz + dz - lz) ^ 2 + off * off
							if off <= most and score < close and (cx + dx - lx) ^ 2 + (cz + dz - lz) ^ 2 <= (far + 0.5) ^ 2 then
								best, close = one, score
							end
						end
					end
				end
			end
			if best then
				break
			end
		end
	end
	return best
end

-- Can a body go straight from here to there without leaving the steps and floors? Support is asked for every three quarters of a stud.
function Upstairs.clear(layer: Layer, a: any, b: any): boolean
	local dx, dz, from, to = b.x - a.x, b.z - a.z, a.up or 0, b.up or 0
	local count = math.max(1, math.ceil(math.sqrt(dx * dx + dz * dz) / 0.75))
	for i = 1, count - 1 do
		local t = i / count
		if not Upstairs.near(layer, a.x + dx * t, a.z + dz * t, from + (to - from) * t, 0, 0.8) then
			return false
		end
	end
	return true
end

-- Does a wall, a floor or a roof of the building stand between the two? outside: what hides them where there is no building.
function Upstairs.sees(layer: Layer, a: any, b: any, low: boolean?, outside: (number, number) -> boolean): boolean
	local from, to = (a.up or 0) + EYE, (b.up or 0) + (if low then 2 else EYE - 0.6)
	local dx, dz = b.x - a.x, b.z - a.z
	local count = math.max(1, math.ceil(math.sqrt(dx * dx + dz * dz + (to - from) ^ 2) / 0.8))
	local close: { any } = {}
	for _, home in layer.homes do
		local t = math.clamp(((home.x - a.x) * dx + (home.z - a.z) * dz) / math.max(dx * dx + dz * dz, 0.1), 0, 1)
		if not layer.fallen[home] and (a.x + dx * t - home.x) ^ 2 + (a.z + dz * t - home.z) ^ 2 < home.model.reach ^ 2 * 2 then
			local x1, z1 = into(home, a.x, a.z)
			local x2, z2 = into(home, b.x, b.z)
			table.insert(close, { home = home, x = x1, z = z1, dx = x2 - x1, dz = z2 - z1 })
		end
	end
	for i = 1, count - 1 do
		local t = i / count
		local y, within = from + (to - from) * t, false
		for _, one in close do
			local x, z = one.x + one.dx * t, one.z + one.dz * t
			local model = (one.home :: Home).model
			if math.abs(x) <= model.reach and math.abs(z) <= model.reach then
				within = true
				for _, box in model.boxes[key(x // SQUARE, z // SQUARE)] or NONE do
					if inside(box, x, y, z) then
						return false
					end
				end
			end
		end
		if not within and y < 8 and outside(a.x + dx * t, a.z + dz * t) then
			return false
		end
	end
	return true
end

-- The building somebody is in, or stands on. spare: this far beside it still counts, for the foot of its stairs.
function Upstairs.at(layer: Layer, x: number, z: number, spare: number?): Home?
	for _, home in layer.homes do
		if not layer.fallen[home] then
			local lx, lz = into(home, x, z)
			local reach = home.model.reach + (spare or 0)
			if math.abs(lx) <= reach and math.abs(lz) <= reach then
				return home
			end
		end
	end
	return nil
end

return Upstairs
