--!strict
-- Finds on a finished plan of the cruise ship what CruiseActs needs: where to hold on, which doors may fall shut, the track of the safe,
-- the domes, the pumps, the wheel, the horn and the finds. Nil when something is missing, then Storeys takes another ground.
-- Pure rules, in map space.
local Cruise = require(game:GetService("ReplicatedStorage").Run.Cruise)
local Layout = require(script.Parent.Parent.Shop.Layout)

local Ship = {}

local CELL, GRID, HALF, SHIFT = Layout.Cell, Layout.Grid, Layout.Half, Cruise.Deck
local WAYS = { { 0, 1 }, { 1, 0 }, { 0, -1 }, { -1, 0 } }
Ship.Domes = { -1, 5, 11 } -- along a table
Ship.Holds = { BrassRail = { -5, 0, 5 }, ShipColumn = { 0 } } :: { [string]: { number } }

-- A point of a model in map space: u to its right as its builder sees it, v out of its front.
function Ship.at(thing: any, u: number, v: number): (number, number)
	local turn = thing.turn or 0
	return thing.x - math.cos(turn) * u - math.sin(turn) * v, thing.z - math.sin(turn) * u + math.cos(turn) * v
end

local function shuffle<T>(random: Random, list: { T }): { T }
	for i = #list, 2, -1 do
		local j = random:NextInteger(1, i)
		list[i], list[j] = list[j], list[i]
	end
	return list
end

-- The edges of a storey's rooms that have no opening. out: with nothing on the other side.
type Edge = { x: number, z: number, dx: number, dz: number, room: any, out: boolean } -- dx, dz: into the room
local function edges(plan: any, storey: number): { Edge }
	local at: { [string]: any }, open: { [string]: boolean } = {}, {}
	for _, room in plan.rooms do
		if math.floor((room.box.z + 20) / SHIFT) == storey and room.kind ~= "Stairs" then
			for c = room.c, room.c + room.w - 1 do
				for r = room.r, room.r + room.h - 1 do
					at[`{c},{r}`] = room
				end
			end
		end
	end
	for _, link in plan.links do
		open[`{math.round(link.x)},{math.round(link.z)}`] = true
	end
	for _, stair in plan.stairs or {} do -- the walls at both ends of a stairwell
		for _, one in { { -20, stair.from }, { 20, stair.from }, { 20, stair.to } } do
			open[`{math.round(stair.x + stair.dx * one[1])},{math.round(stair.z + stair.dz * one[1] + (one[2] - stair.from) * SHIFT)}`] = true
		end
	end
	local list: { Edge } = {}
	for c = 1, GRID do
		for r = 1, GRID do
			local row = r + storey * SHIFT // CELL
			local room = at[`{c},{row}`]
			if room then
				local x, z = (c - 0.5) * CELL - HALF, (row - 0.5) * CELL
				for _, way in WAYS do
					local ex, ez, other = x - way[1] * 20, z - way[2] * 20, at[`{c - way[1]},{row - way[2]}`]
					if other ~= room and not open[`{math.round(ex)},{math.round(ez)}`] and not (ex == 0 and ez == 0) then
						table.insert(list, { x = ex, z = ez, dx = way[1], dz = way[2], room = room, out = other == nil })
					end
				end
			end
		end
	end
	return list
end
Ship.edges = edges

-- Is the wall bare for so much to both sides of this point, as far out as `deep`?
local function bare(plan: any, x: number, z: number, edge: Edge, half: number, deep: number): boolean
	local cx, cz = x + edge.dx * deep / 2, z + edge.dz * deep / 2
	local w, d = if edge.dx == 0 then half * 2 else deep, if edge.dx == 0 then deep else half * 2
	for _, thing in plan.things do
		if math.abs(thing.x - cx) < (thing.w + w) / 2 and math.abs(thing.z - cz) < (thing.d + d) / 2 then
			return false
		end
	end
	return true
end

function Ship.lay(plan: any, seed: number): any?
	local random = Random.new(seed * 271 + 5)
	random:NextNumber()
	local hall, lower, upper = nil :: any, nil :: number?, nil :: number?
	for i, level in plan.storeys or { 0 } do
		lower = if level < 0 then i - 1 else lower
		upper = if level > 0 then i - 1 else upper
	end
	for _, room in plan.rooms do
		hall = if room.great then room else hall
	end
	if not hall then
		return nil
	end
	local flat = not lower and not upper
	local net: Cruise.Net = { hall = hall.box, great = hall.great, flat = flat, lower = lower, upper = upper, shut = {}, holds = {}, doors = {}, domes = {}, swans = {}, portholes = {}, pumps = {}, lift = {} } :: any
	local function shut(x: number, z: number, w: number, d: number)
		table.insert(net.shut, { x = x, z = z, w = w, d = d })
	end
	for _, room in plan.rooms do
		if room.kind == "Gallery" then
			shut(room.box.x, room.box.z, room.box.w, room.box.d)
		elseif room.kind == "Meeting" and not net.safe then
			local run = if room.box.w > CELL then Cruise.Safe.long else Cruise.Safe.short
			net.safe = { x = room.box.x, z = room.box.z, room = room.id, mark = if random:NextInteger(0, 1) == 1 then 1 else -1, run = run }
			shut(room.box.x, room.box.z, run * 2 + Cruise.Safe.w, Cruise.Safe.d) -- nothing else may lie on its track
		end
	end
	for _, stair in plan.stairs or {} do
		shut(stair.x, stair.z, if stair.dx ~= 0 then CELL + 4 else 18, if stair.dx ~= 0 then 18 else CELL + 4)
		local off = 20 + 5
		shut(stair.x + stair.dx * off, stair.z + stair.dz * off + (stair.to - stair.from) * SHIFT, if stair.dx ~= 0 then 10 else 18, if stair.dx ~= 0 then 18 else 10)
	end
	for i, thing in plan.things do
		local function use(list: { any }, u: number, v: number)
			local x, z = Ship.at(thing, u, v)
			table.insert(list, { x = x, z = z, turn = thing.turn or 0, thing = i, room = thing.room })
		end
		local kind = thing.kind
		if kind == "GrandStairs" or kind == "ShipHatch" then -- with the floor in front of the way down
			local x, z = Ship.at(thing, 0, 4)
			local across = math.abs(math.sin(thing.turn or 0)) > 0.5
			shut(x, z, thing.w + (if across then 8 else 0), thing.d + (if across then 0 else 8))
		elseif kind == "BuffetTable" then
			for _, u in Ship.Domes do
				use(net.domes, u, 0)
			end
		elseif kind == "TowelSwans" then
			use(net.swans, 0, 0)
		elseif kind == "ShipPump" then
			use(net.pumps, 0, 2)
		elseif kind == "DumbWaiter" then
			use(net.lift :: any, 0, 1.5)
		elseif kind == "ShowStage" then
			local list = {}
			use(list, 0, 2)
			net.stage = list[1]
		elseif kind == "ShipBridge" then
			local list = {}
			use(list, 0, 3)
			net.wheel = list[1]
		elseif kind == "ShipFunnel" then
			local list = {}
			use(list, 0, 9)
			net.rope = list[1]
		end
		for _, u in Ship.Holds[kind] or {} do
			local x, z = Ship.at(thing, u, 0)
			table.insert(net.holds, { x = x, z = z })
		end
	end
	for _, link in plan.links do -- both sides of every opening
		for _, side in { -1, 1 } do
			local off = side * (link.width / 2 + 0.5)
			table.insert(net.holds, { x = link.x + (if link.along == "X" then off else 0), z = link.z + (if link.along == "X" then 0 else off) })
		end
	end
	for i, shift in plan.shifts or {} do
		local wall = shift.wall
		table.insert(net.doors, { x = wall.x, z = wall.z, w = wall.w, d = wall.d, shift = i })
	end
	-- Portholes in the hull, and the cabin of the guest who overslept.
	for storey = 0, lower or 0 do
		local count, spare = 0, nil :: Edge? -- a passage is best for his door, any other room will do
		for _, edge in if storey == 0 or storey == lower then shuffle(random, edges(plan, storey)) else {} do
			if storey == 0 and not net.guest and edge.room.kind == "Corridor" and bare(plan, edge.x, edge.z, edge, 5, 6) then
				net.guest = { x = edge.x + edge.dx * 1.1, z = edge.z + edge.dz * 1.1, turn = math.atan2(-edge.dx, edge.dz), room = edge.room.id }
				continue
			elseif storey == 0 and not spare and edge.room.id ~= 1 and edge.room.id ~= hall.id and edge.room.wide and edge.room.kind ~= "Meeting" and bare(plan, edge.x, edge.z, edge, 5, 6) then
				spare = edge
			elseif edge.out and edge.room.id ~= 1 and edge.room.id ~= hall.id and count < 8 then
				for _, off in { 0, -12, 12 } do
					local x, z = edge.x + math.abs(edge.dz) * off, edge.z + math.abs(edge.dx) * off
					if bare(plan, x, z, edge, 4.5, 2) then
						count += 1
						table.insert(net.portholes, { x = x + edge.dx * 0.9, z = z + edge.dz * 0.9, turn = math.atan2(-edge.dx, edge.dz), room = edge.room.id })
						break
					end
				end
			end
		end
		if storey == 0 and not net.guest and spare then
			net.guest = { x = spare.x + spare.dx * 1.1, z = spare.z + spare.dz * 1.1, turn = math.atan2(-spare.dx, spare.dz), room = spare.room.id }
		end
	end
	for _, edge in if upper then edges(plan, upper) else {} do -- the railing of the sun deck
		for off = -18, if edge.out then 18 else -19, 6 do
			table.insert(net.holds, { x = edge.x + math.abs(edge.dz) * off, z = edge.z + math.abs(edge.dx) * off })
		end
	end
	local why = if not net.safe then "safe" elseif not net.stage then "stage" elseif not net.guest then "guest" elseif #net.domes < 6 then "domes" elseif #net.swans < 1 then "swans" elseif #net.portholes < 4 then "portholes" elseif #net.doors < 4 then "doors" elseif flat then nil elseif not net.wheel then "wheel" elseif not net.rope then "rope" elseif #net.pumps < 2 then "pumps" elseif #(net.lift :: any) < 2 then "lift" elseif not lower or not upper then "decks" else nil
	if why then
		Ship.Why = why
		return nil
	end
	-- The safe may stand at either end of its track while every door has fallen shut, and hunters still get through every wide opening.
	local safe = net.safe :: any
	local function id(x: number, z: number): number
		return math.round(z / Layout.Step) * Layout.Side + math.round((x + HALF) / Layout.Step) + 1
	end
	local moves: { [number]: boolean } = {}
	local worst = table.clone(plan)
	worst.walls = table.clone(plan.walls)
	for _, shift in plan.shifts or {} do
		moves[shift.link] = true
		table.insert(worst.walls, shift.wall)
	end
	for _, side in { -1, 1 } do
		worst.things = table.clone(plan.things)
		table.insert(worst.things, { kind = "ShipSafe", room = safe.room, x = safe.x + side * safe.run, z = safe.z, w = Cruise.Safe.w, d = Cruise.Safe.d, h = Cruise.Safe.h })
		local big = Layout.walk(worst, Layout.Body.Hunter + 1)
		for i, link in plan.links do
			if link.kind == "Wide" and not moves[i] and not big[id(link.x, link.z)] then
				Ship.Why = "safe in the way"
				return nil
			end
		end
	end
	-- Swans in a corner behind something are only for the eye.
	local foot = Layout.walk(plan, Layout.Body.Player)
	for i = #net.swans, 1, -1 do
		local one, close = net.swans[i], false
		for dx = -6, 6, 2 do
			for dz = -6, 6, 2 do
				local x, z = math.round(one.x / 2) * 2 + dx, math.round(one.z / 2) * 2 + dz
				close = close or ((x - one.x) ^ 2 + (z - one.z) ^ 2 <= (Cruise.Swans.reach - 0.5) ^ 2 and foot[id(x, z)] ~= nil)
			end
		end
		if not close then
			table.remove(net.swans, i)
		end
	end
	if #net.swans == 0 then
		Ship.Why = "no swans to hide behind"
		return nil
	end
	local new = table.clone(plan)
	local function track(spot: any): boolean
		return spot.room == safe.room and Cruise.within({ x = safe.x, z = safe.z, w = safe.run * 2 + Cruise.Safe.w, d = Cruise.Safe.d }, spot.x, spot.z, 2)
	end
	local big = Layout.walk(plan, Layout.Body.Hunter + 1)
	for _, who in { "chicken", "hunter" } do -- whoever would stand on it waits somewhere else
		local other = new[if who == "chicken" then "hunter" else "chicken"]
		for i, spot in if track(plan[who]) then plan.loot else {} do
			local room = plan.rooms[spot.room]
			if room.wide and room.kind ~= "Corridor" and not track(spot) and big[id(spot.x, spot.z)] and (spot.z > HALF * 2 + 20 or spot.x ^ 2 + spot.z ^ 2 >= 160 ^ 2) and (spot.x - other.x) ^ 2 + (spot.z - other.z) ^ 2 >= Layout.Safe ^ 2 then
				new.loot = table.clone(plan.loot)
				table.remove(new.loot, i)
				new[who] = spot
				break
			end
		end
		if track(new[who]) then
			Ship.Why = "somebody on the track"
			return nil
		end
	end
	local all = new.loot
	for _, name in { "loot", "food", "hides" } do -- nothing lies where the safe rolls
		new[name] = {}
		for _, spot in if name == "loot" then all else plan[name] do
			if not track(spot) then
				table.insert(new[name], spot)
			end
		end
	end
	new.ship = net
	return new
end

Ship.Why = nil :: string? -- what the last ground lacked, for the suite

return Ship
