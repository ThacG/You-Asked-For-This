--!strict
-- Puts the finds of a map into its finished plan: one room gets another name and other furniture, one piece of open land becomes a zone of
-- its own, or something lies under free ground. Nothing else moves, so every rule the generator checked still holds, and it is checked
-- again. A plan without finds is not touched. Pure rules in map space. What exists is in shared/Finds.
local Run = game:GetService("ReplicatedStorage").Run
local Finds = require(Run.Finds)
local Furniture = require(Run.Furniture)
local Corn = require(script.Parent.Parent.Open.Corn)
local Field = require(script.Parent.Parent.Open.Field)
local Funland = require(script.Parent.Parent.Open.Funland)
local Park = require(script.Parent.Parent.Open.Park)
local Frozen = require(script.Parent.Parent.Open.Frozen)
local Candy = require(Run.Candy)
local Jungle = require(Run.Jungle)
local Crater = require(script.Parent.Parent.Open.Crater)
local Volcano = require(game:GetService("ReplicatedStorage").Run.Volcano)
local Gadgets = require(script.Parent.Gadgets)

local Secrets = {}

-- x, z: the front of the piece, or the spot to dig. out: away from it, where people stand. thing: its number in the plan.
export type Secret = { id: string, x: number, z: number, outX: number, outZ: number, room: number, thing: number? }
type Box = { x: number, z: number, w: number, d: number }

Secrets.Away = 100 -- from the capsule
local GAP, STAND = 0.65, 3 -- as in Maze and Gadgets
local HUNTER = 7 -- the biggest one that has to pass, with a stud to spare
local WAYS = { { 0, 1 }, { 1, 0 }, { 0, -1 }, { -1, 0 } }

local function meets(a: any, b: any, gap: number): boolean
	return math.abs(a.x - b.x) < (a.w + b.w) / 2 + gap and math.abs(a.z - b.z) < (a.d + b.d) / 2 + gap
end

local function point(layout: any, x: number, z: number): number
	return math.round(z / layout.Step) * layout.Side + math.round((x + layout.Half) / layout.Step) + 1
end

local function within(box: Box, at: any): boolean
	return math.abs(at.x - box.x) <= box.w / 2 and math.abs(at.z - box.z) <= box.d / 2
end

-- How well people and hunters get around on the worst day, with every moving wall shut.
type Health = { foot: { [number]: number }, lost: number, passes: { [number]: boolean }, share: number, hunter: { [number]: number } }
local function examine(plan: any, layout: any): Health
	local shut, moving = table.clone(plan), {}
	shut.walls = table.clone(plan.walls)
	for _, shift in plan.shifts or {} do
		table.insert(shut.walls, shift.wall)
		moving[shift.link] = true
	end
	local foot, hunter = layout.walk(shut, layout.Body.Player), layout.walk(shut, HUNTER)
	local lost, open, reached = 0, 0, 0
	for id, solid in layout.blocked(shut, layout.Body.Player) do
		lost += if not solid and not foot[id] then 1 else 0
	end
	for id, solid in layout.blocked(shut, HUNTER) do
		open += if solid then 0 else 1
		reached += if hunter[id] then 1 else 0
	end
	local passes = {}
	for i, link in plan.links do
		passes[i] = not moving[i] and hunter[point(layout, link.x, link.z)] ~= nil
	end
	return { foot = foot, lost = lost, passes = passes, share = reached / math.max(1, open), hunter = hunter }
end

local function fine(plan: any, layout: any, before: Health, secret: Secret): boolean
	local now = examine(plan, layout)
	if now.lost > before.lost or now.share < before.share - 0.01 or not now.foot[point(layout, secret.x + secret.outX * STAND, secret.z + secret.outZ * STAND)] then
		return false
	end
	for i, passed in if plan.pieces then {} else before.passes do -- open land has no openings, only the share counts there
		if passed and not now.passes[i] then
			return false
		end
	end
	for _, list in { plan.food, plan.hides, plan.loot, { plan.chicken, plan.hunter } } do
		for _, spot in list do
			if not now.foot[point(layout, spot.x, spot.z)] then
				return false
			end
		end
	end
	local den = point(layout, plan.hunter.x, plan.hunter.z)
	if before.hunter[den] and not now.hunter[den] then
		return false
	end
	if plan.pieces then
		return Field.covered(plan) >= 0.8
	end
	return layout.sheltered == nil or layout.sheltered(plan, now.foot)
end

-- Ordinary loot makes room for it. Everything else that lies around is kept clear of new pieces.
local function loot(plan: any, secret: Secret, boxes: { Box }): { any }
	local list = {}
	local x, z = secret.x + secret.outX * STAND, secret.z + secret.outZ * STAND
	for _, spot in plan.loot do
		local clear = (spot.x - x) ^ 2 + (spot.z - z) ^ 2 >= 36
		for _, box in boxes do
			clear = clear and not meets(box, { x = spot.x, z = spot.z, w = 4.2, d = 4.2 }, 0)
		end
		if clear then
			table.insert(list, spot)
		end
	end
	return list
end

local function keep(plan: any): { Box } -- where nothing new may stand
	local list = {}
	for _, spots in { plan.food, plan.hides, { plan.chicken, plan.hunter } } do
		for _, spot in spots do
			table.insert(list, { x = spot.x, z = spot.z, w = 4.4, d = 4.4 })
		end
	end
	return list
end

local function free(boxes: { { any } }, box: Box, gap: number): boolean
	for _, list in boxes do
		for _, other in list do
			if meets(box, other, gap) then
				return false
			end
		end
	end
	return true
end

-- Buildings ---------------------------------------------------------------------------------------------------

type Slot = { x: number, z: number, outX: number, outZ: number, far: number }

local function chamber(random: Random, plan: any, layout: any, row: Finds.Find, before: Health, taken: { [number]: boolean }): Secret?
	local ways: { [number]: { any } }, moves = {}, {}
	for _, shift in plan.shifts or {} do
		moves[shift.link] = true
	end
	local levers = {}
	for i, link in plan.links do
		for _, id in { link.a, link.b } do
			ways[id] = ways[id] or {}
			table.insert(ways[id], link)
			levers[id] = levers[id] or moves[i]
		end
	end
	-- A dead end first: small, with few doors, and off everybody's way. A hall only when nothing else is left.
	local rooms = {}
	for _, room in plan.rooms do
		local good = room.id ~= 1 and room.kind ~= "Entrance" and room.kind ~= "Stairs" and room.kind ~= "Corridor" and room.kind ~= "Checkouts" and not (room :: any).locked and not levers[room.id] and not taken[room.id]
			and room.box.x ^ 2 + room.box.z ^ 2 >= Secrets.Away ^ 2 and not within(room.box, plan.chicken) and not within(room.box, plan.hunter)
		for _, thing in if good then plan.things else {} do
			good = good and not (thing.room == room.id and Gadgets.special(thing.kind))
		end
		if good then
			table.insert(rooms, { room = room, score = #(ways[room.id] or {}) + (room.w * room.h - 1) * 4 + random:NextNumber(0, 1.5) })
		end
	end
	table.sort(rooms, function(a, b)
		return a.score < b.score
	end)
	local spots = keep(plan)
	for _, candidate in rooms do
		local room = candidate.room
		local box, open, lanes = room.box, {}, {}
		for _, link in ways[room.id] or {} do -- the same way in that Maze keeps clear
			open[link.z * 400 + link.x] = true
			local x, z = math.clamp(link.x, box.x - box.w / 2 + 20, box.x + box.w / 2 - 20), math.clamp(link.z, box.z - box.d / 2 + 20, box.z + box.d / 2 - 20)
			local wide = if link.kind == "Door" then 8 else 15.2
			table.insert(lanes, if link.along == "X" then { x = link.x, z = (link.z + z) / 2, w = wide, d = 20 } else { x = (link.x + x) / 2, z = link.z, w = 20, d = wide })
		end
		local slots: { Slot } = {}
		for c = room.c, room.c + room.w - 1 do
			for r = room.r, room.r + room.h - 1 do
				local x, z = (c - 0.5) * layout.Cell - layout.Half, (r - 0.5) * layout.Cell
				for _, way in WAYS do
					local ex, ez = x - way[1] * 20, z - way[2] * 20
					local outer = (way[1] ~= 0 and math.abs(math.abs(ex - box.x) - box.w / 2) < 1) or (way[2] ~= 0 and math.abs(math.abs(ez - box.z) - box.d / 2) < 1)
					if outer then
						for _, along in if open[ez * 400 + ex] then { -14, 14 } else { 0, -8, 8, -14, 14 } do
							local sx, sz = ex + math.abs(way[2]) * along, ez + math.abs(way[1]) * along
							local far = math.huge
							for _, link in ways[room.id] or {} do
								far = math.min(far, math.sqrt((link.x - sx) ^ 2 + (link.z - sz) ^ 2))
							end
							table.insert(slots, { x = sx, z = sz, outX = way[1], outZ = way[2], far = far - math.abs(along) * 0.2 })
						end
					end
				end
			end
		end
		table.sort(slots, function(a, b)
			return if a.far ~= b.far then a.far > b.far elseif a.x ~= b.x then a.x < b.x else a.z < b.z
		end)
		local others = {}
		for _, thing in plan.things do
			if thing.room ~= room.id or thing.kind == "Pillar" or room.w * room.h > 2 then -- a hall keeps what it has
				table.insert(others, thing)
			end
		end
		local function put(kind: string, slot: Slot): any
			local size = Finds.Sizes[kind] or Furniture.List[kind]
			local w, d = if slot.outX == 0 then size.w else size.d, if slot.outX == 0 then size.d else size.w
			local deep = GAP + size.d / 2
			return { kind = kind, room = room.id, x = slot.x + slot.outX * deep, z = slot.z + slot.outZ * deep, w = w, d = d, h = size.h, turn = math.atan2(-slot.outX, slot.outZ) }
		end
		local function inside(thing: any): boolean
			return math.abs(thing.x - box.x) + thing.w / 2 <= box.w / 2 - 0.6 and math.abs(thing.z - box.z) + thing.d / 2 <= box.d / 2 - 0.6
		end
		for s = 1, math.min(#slots, 6) do
			local slot = slots[s]
			local main = put(Finds.main(row), slot)
			local secret: Secret = { id = row.id, x = main.x + slot.outX * (if slot.outX == 0 then 0 else main.w / 2), z = main.z + slot.outZ * (if slot.outZ == 0 then 0 else main.d / 2), outX = slot.outX, outZ = slot.outZ, room = room.id }
			local front = { x = secret.x + slot.outX * STAND, z = secret.z + slot.outZ * STAND, w = 6.5, d = 6.5 }
			if not inside(main) or not free({ plan.walls, others, lanes, spots }, main, 0.1) or not free({ plan.walls, others }, { x = front.x, z = front.z, w = 4, d = 4 }, 0) then
				continue
			end
			local mine = { main }
			for _, kind in row.set or {} do
				for _, where in slots do
					local thing = put(kind, where)
					if inside(thing) and free({ plan.walls, others, lanes, spots, mine, { front } }, thing, 0.3) then
						table.insert(mine, thing)
						break
					end
				end
			end
			while #mine > 0 do -- if somebody would be stuck, with less around it
				local try = table.clone(plan)
				try.things = table.move(mine, 1, #mine, #others + 1, table.clone(others))
				try.loot = loot(plan, secret, mine)
				if fine(try, layout, before, secret) then
					secret.thing = #others + 1
					plan.things, plan.loot, room.name = try.things, try.loot, row.name
					return secret
				end
				table.remove(mine)
			end
		end
	end
	return nil
end

-- Open land ---------------------------------------------------------------------------------------------------

-- What nothing new may close: the ways to the doors, water, and where the land ends.
local function shut(plan: any): { Box }
	local list = { { x = 0, z = Field.Clear.d / 2, w = Field.Clear.w, d = Field.Clear.d } }
	for _, home in plan.homes do
		table.insert(list, { x = home.x + home.outX * 28, z = home.z + home.outZ * 28, w = if home.outX ~= 0 then 20 else 9, d = if home.outZ ~= 0 then 20 else 9 })
	end
	for _, piece in plan.pieces do
		if Furniture.List[piece.kind].square then
			local outX, outZ = math.round(math.sin(-piece.turn)), math.round(math.cos(-piece.turn))
			table.insert(list, { x = piece.x + outX * 50, z = piece.z + outZ * 50, w = if outX ~= 0 then 24 else 12, d = if outZ ~= 0 then 24 else 12 })
		end
	end
	local rig = plan.tractor
	if rig then
		local x, z = rig.x - math.sin(rig.turn) * 7.5, rig.z - math.cos(rig.turn) * 7.5
		local across = math.abs(math.sin(rig.turn)) > 0.5
		table.insert(list, { x = x, z = z, w = if across then Field.Rig.d else Field.Rig.w, d = if across then Field.Rig.w else Field.Rig.d })
		for _, can in rig.cans do
			table.insert(list, { x = can.x, z = can.z, w = 9, d = 9 })
		end
	end
	for _, crossing in plan.crossings or {} do
		table.insert(list, { x = crossing.x, z = crossing.z, w = crossing.w + 8, d = crossing.d + 8 })
	end
	return list
end

local function dry(plan: any, x: number, z: number, wide: number): boolean
	if plan.stream then
		return Field.distance(plan.stream, x, z) >= Field.Bank + 3 + wide
	elseif plan.shore then
		return plan.shore.line - x * plan.shore.side > plan.shore.sand + 6 + wide
	elseif plan.river then
		for _, list in { plan.jellies, plan.caramel } do
			for _, one in list do
				if (x - one.x) ^ 2 + (z - one.z) ^ 2 < (one.r + wide + 1) ^ 2 then
					return false
				end
			end
		end
		return not Candy.touches(plan.river, { x = x, z = z, w = wide * 2, d = wide * 2 }, 1)
	elseif plan.lake then -- nothing is hidden under the ice
		return not Frozen.wet(x, z, wide * 2, wide * 2)
	elseif plan.volcano then -- never on a rim, a ramp or in a stream
		return Crater.clear(plan.volcano, { x = x, z = z, w = wide * 2, d = wide * 2 }, true)
	elseif plan.vale then -- not in the gorge, in the temple, in front of its stone or beside a plant
		return not Jungle.off(plan.vale, x, z, wide + 2)
	elseif plan.zoo then -- out on the lawn, not in an enclosure or on the track
		return Park.clear(plan.zoo, { x = x, z = z, w = wide * 2, d = wide * 2 })
	elseif plan.rides then
		return Funland.clear(plan.rides, { x = x, z = z, w = wide * 2, d = wide * 2 })
	end
	return true
end

local function zone(random: Random, plan: any, layout: any, row: Finds.Find, before: Health, taken: { [number]: boolean }): Secret?
	local rooms, about = {}, {}
	for _, wish in plan.land.spread do
		about[wish.kind] = true
	end
	for _, room in plan.rooms do
		if (room.kind == plan.land.rest or (plan.zoo and room.kind == "Plaza") or (plan.rides and (room.kind == "Street" or room.kind == "Back"))) and not taken[room.id] and room.box.x ^ 2 + room.box.z ^ 2 >= Secrets.Away ^ 2 and not within(room.box, plan.chicken) and not within(room.box, plan.hunter) then
			table.insert(rooms, room)
		end
	end
	random:Shuffle(rooms)
	local spots, closed = keep(plan), shut(plan)
	for _, gap in { Field.Gap, 8, Field.Pass } do -- room for the biggest hunter all around it, if there is any
		for _, room in rooms do
			-- The dunes that stood here give way, but never what the whole place is about.
			local pieces, things = {}, {}
			for _, piece in plan.pieces do
				if piece.room ~= room.id or about[piece.kind] or (plan.lake and Gadgets.special(piece.kind)) then -- the fire baskets stay
					local copy = table.clone(piece)
					copy.things = {}
					for _, index in piece.things do
						local thing = table.clone(plan.things[index])
						thing.piece = #pieces + 1
						table.insert(things, thing)
						table.insert(copy.things, #things)
					end
					table.insert(pieces, copy)
				end
			end
			local others, count = table.clone(things), #pieces
			local inner = { x = room.box.x, z = room.box.z, w = room.box.w - Field.Pass * 2, d = room.box.d - Field.Pass * 2 }
			local mine: { any } = {}
			local front: Box? = nil
			local function put(kind: string, x: number, z: number, angle: number): boolean
				local boxes = Field.boxes(kind, x, z, angle)
				for _, box in boxes do
					local clear = math.abs(box.x - inner.x) + box.w / 2 <= inner.w / 2 and math.abs(box.z - inner.z) + box.d / 2 <= inner.d / 2
					if not clear or not free({ others }, box, gap) or not free({ mine }, box, 0.4) or not free({ spots, closed, { front } }, box, 0) or not dry(plan, box.x, box.z, math.sqrt(box.w ^ 2 + box.d ^ 2) / 2) then
						return false
					end
				end
				local piece = { kind = kind, room = room.id, x = x, z = z, turn = -angle, things = {} }
				table.insert(pieces, piece)
				for _, box in boxes do
					local thing = { kind = kind, room = room.id, x = box.x, z = box.z, w = box.w, d = box.d, h = box.h, turn = -angle, piece = #pieces }
					table.insert(things, thing)
					table.insert(mine, thing)
					table.insert(piece.things, #things)
				end
				return true
			end
			local secret: Secret? = nil
			for _ = 1, 24 do
				local way = WAYS[random:NextInteger(1, 4)]
				local x, z = room.box.x + random:NextNumber(-8, 8), room.box.z + random:NextNumber(-8, 8)
				if put(Finds.main(row), x, z, math.atan2(way[1], way[2])) then
					local first = mine[1]
					local new: Secret = { id = row.id, x = first.x + way[1] * first.w / 2, z = first.z + way[2] * first.d / 2, outX = way[1], outZ = way[2], room = room.id, thing = pieces[count + 1].things[1] }
					front = { x = new.x + way[1] * STAND, z = new.z + way[2] * STAND, w = 6.5, d = 6.5 }
					secret = new
					break
				end
			end
			if not secret then
				continue
			end
			local whole = true
			for _, kind in row.set or {} do
				local set = false
				local fire = if row.act == "Thaw" then Finds.Acts.Thaw.fire - 3 else nil -- it only melts the ice from close to its front
				for _ = 1, if fire then 90 else 30 do
					local turn, far = random:NextNumber(0, math.pi * 2), random:NextNumber(6, 14)
					local x, z = mine[1].x + math.sin(turn) * far, mine[1].z + math.cos(turn) * far
					if fire and (x - secret.x) ^ 2 + (z - secret.z) ^ 2 > fire ^ 2 then
						continue
					end
					if put(kind, x, z, random:NextInteger(0, 3) * math.pi / 2) then
						set = true
						break
					end
				end
				whole = whole and set
			end
			if row.act == "Thaw" and not whole then -- the mammoth needs its fire basket
				continue
			end
			local try = table.clone(plan)
			try.things, try.pieces, try.loot = things, pieces, loot(plan, secret, mine)
			local lit = row.act ~= "Thaw"
			for _, thing in mine do
				lit = lit or thing.kind == "SnowBrazier" and Gadgets.lights(try, layout, thing)
			end
			if row.act == "Cake" then -- somebody gets to every candle
				local foot, wide = examine(try, layout).foot, Furniture.List[Finds.main(row)].w
				for i = 1, Candy.Candles do
					local x, z = Candy.candle(secret.x - secret.outX * wide / 2, secret.z - secret.outZ * wide / 2, wide, i)
					local near = false
					for dx = -6, 6, 2 do
						for dz = -6, 6, 2 do
							near = near or foot[point(layout, x + dx, z + dz)] ~= nil
						end
					end
					lit = lit and near
				end
			end
			if lit and fine(try, layout, before, secret) then
				local litter = {}
				for _, one in plan.litter do
					if free({ mine }, { x = one.x, z = one.z, w = 1, d = 1 }, 1) then
						table.insert(litter, one)
					end
				end
				plan.things, plan.pieces, plan.loot, plan.litter, room.name = things, pieces, try.loot, litter, row.name
				if plan.corn then
					plan.corn = Corn.without(plan.corn, table.move(mine, 1, #mine, 2, { front :: Box }), 1)
				end
				return secret
			end
		end
	end
	return nil
end

-- Under free ground, a few steps from anything that stands there.
local function bury(random: Random, plan: any, layout: any, row: Finds.Find, before: Health, taken: { [number]: boolean }): Secret?
	local lists = { keep(plan), plan.things, plan.walls, if plan.pieces then shut(plan) else {} }
	for _ = 1, 600 do
		local room = plan.rooms[random:NextInteger(1, #plan.rooms)]
		local box = room.box
		local x, z = box.x + random:NextInteger(-box.w / 4 + 2, box.w / 4 - 2) * layout.Step, box.z + random:NextInteger(-box.d / 4 + 2, box.d / 4 - 2) * layout.Step
		if room.id ~= 1 and room.wide and not taken[room.id] and x * x + z * z >= Secrets.Away ^ 2 and before.foot[point(layout, x, z)] and free(lists, { x = x, z = z, w = 5, d = 5 }, 0) and dry(plan, x, z, 3) and (row.act ~= "Nest" or Volcano.terrace(z) == 4) and (row.act ~= "Golf" or x * x + z * z >= 150 ^ 2) then
			local secret: Secret = { id = row.id, x = x, z = z, outX = 0, outZ = 1, room = room.id }
			if before.foot[point(layout, x, z + STAND)] then
				plan.loot = loot(plan, secret, {})
				return secret
			end
		end
	end
	return nil
end

-- A circle that somebody pressed into the corn. Nothing stands in it, and whatever was there before made room.
Secrets.Circle = 15
local function press(random: Random, plan: any, layout: any, row: Finds.Find, before: Health, taken: { [number]: boolean }): Secret?
	local rooms = {}
	for _, room in if plan.corn then plan.rooms else {} do
		if (room.kind == "Corn" or room.kind == "Maze") and not taken[room.id] and room.box.x ^ 2 + room.box.z ^ 2 >= Secrets.Away ^ 2 then
			table.insert(rooms, room)
		end
	end
	random:Shuffle(rooms)
	local lists = { keep(plan), plan.things, shut(plan) }
	for _, free_ in { 9, 5 } do -- the wider the better
		for _, room in rooms do
			for _, at in { { 0, 0 }, { 6, 0 }, { -6, 0 }, { 0, 6 }, { 0, -6 } } do
				local x, z = room.box.x + at[1], room.box.z + at[2]
				if before.foot[point(layout, x, z)] and before.foot[point(layout, x, z + STAND)] and free(lists, { x = x, z = z, w = free_ * 2, d = free_ * 2 }, 0) then
					local corn, lost, stands = Corn.circle(plan.corn, x, z, Secrets.Circle), 0, 0
					for i, block in corn.blocks do
						local near = (block.x - x) ^ 2 + (block.z - z) ^ 2
						lost += if corn.down[i] and near < Secrets.Circle ^ 2 then 1 else 0
						stands += if not corn.down[i] and near < 30 ^ 2 then 1 else 0
					end
					local secret: Secret = { id = row.id, x = x, z = z, outX = 0, outZ = 1, room = room.id }
					local try = table.clone(plan)
					try.corn, try.loot = corn, loot(plan, secret, {})
					if lost >= 4 and stands >= 2 and Field.covered(try) >= 0.8 then
						plan.corn, plan.loot = corn, try.loot
						return secret
					end
				end
			end
		end
	end
	return nil
end

-- finds: what Finds.roll said. The plan gets a list called finds, and stays exactly as it was when there are none.
function Secrets.add(plan: any, layout: any, finds: { string }?, seed: number): any
	local taken: { [number]: boolean } = {}
	local list: { Secret } = {}
	for _, id in finds or {} do
		local row = Finds.Rows[id]
		if not row or row.built then
			continue
		end
		local random, before = Finds.dice(id .. "Place", seed), examine(plan, layout)
		local secret = if row.act == "Dig" or row.act == "Aurora" or row.act == "Geyser" or row.act == "Nest" or row.act == "Whale" or row.act == "Shy" or row.act == "Golf" or row.act == "Listen" or row.act == "Linger" then bury(random, plan, layout, row, before, taken)
			elseif row.act == "Lift" then press(random, plan, layout, row, before, taken)
			elseif plan.pieces then zone(random, plan, layout, row, before, taken)
			else chamber(random, plan, layout, row, before, taken)
		if secret then
			for _, other in list do -- the things have been counted again. Its own piece is the closest one, there may be more benches
				if other.thing then
					local least = math.huge
					for i, thing in plan.things do
						local away = (thing.x - other.x) ^ 2 + (thing.z - other.z) ^ 2
						if thing.kind == Finds.main(Finds.Rows[other.id]) and thing.room == other.room and away < least then
							other.thing, least = i, away
						end
					end
				end
			end
			taken[secret.room] = true
			table.insert(list, secret)
		end
	end
	if #list > 0 then
		plan.finds = list
	end
	return plan
end

return Secrets
