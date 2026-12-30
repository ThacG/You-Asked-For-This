--!strict
-- Where the special things of a place go: lockers to hide in, call buttons, levers and secret paintings. Everybody can reach them, nothing
-- stands in front of them. Pure rules in map space.
local Lanes = require(script.Parent.Lanes)
local Places = require(game:GetService("ReplicatedStorage").Run.Places)

local Gadgets = {}

-- x, z: on the wall, or the front of a thing. outX, outZ: away from it, where people stand. pair: another one in this list.
export type Gadget = { kind: string, x: number, z: number, outX: number, outZ: number, room: number, thing: number?, shift: number?, pair: number?, lane: number?, last: boolean? }

local STAND = 3 -- how far in front of it people stand

local function reach(layout: any, foot: { [number]: number }, x: number, z: number): boolean
	local column, row = math.round((x + layout.Half) / layout.Step), math.round(z / layout.Step)
	return foot[row * layout.Side + column + 1] ~= nil
end

local function away(a: Gadget, b: Gadget): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

-- Free places on the walls that never move.
local function walls(plan: any, layout: any, foot: { [number]: number }, kind: string): { Gadget }
	local open: { [number]: boolean }, list: { Gadget } = {}, {}
	for _, link in plan.links do
		open[link.z * 400 + link.x] = true
	end
	for _, room in plan.rooms do
		if not room.wide or room.id == 1 then
			continue
		end
		local box = room.box
		for c = room.c, room.c + room.w - 1 do
			for r = room.r, room.r + room.h - 1 do
				local x, z = (c - 0.5) * layout.Cell - layout.Half, (r - 0.5) * layout.Cell
				for _, way in { { 0, 1 }, { 1, 0 }, { 0, -1 }, { -1, 0 } } do
					local ex, ez = x - way[1] * layout.Cell / 2, z - way[2] * layout.Cell / 2
					local outer = (way[1] ~= 0 and math.abs(math.abs(ex - box.x) - box.w / 2) < 1) or (way[2] ~= 0 and math.abs(math.abs(ez - box.z) - box.d / 2) < 1)
					if not outer then
						continue
					end
					for _, along in if open[ez * 400 + ex] then { -16, 16 } else { 0, -7, 7, -15, 15 } do
						local px, pz = ex + way[1] * 0.5 + math.abs(way[2]) * along, ez + way[2] * 0.5 + math.abs(way[1]) * along
						local free = reach(layout, foot, px + way[1] * STAND, pz + way[2] * STAND)
						for _, thing in plan.things do
							if not free then
								break
							end
							free = not (thing.room == room.id and math.abs(thing.x - px - way[1] * 2) < thing.w / 2 + 2.6 and math.abs(thing.z - pz - way[2] * 2) < thing.d / 2 + 2.6)
						end
						if free then
							table.insert(list, { kind = kind, x = px, z = pz, outX = way[1], outZ = way[2], room = room.id })
							break
						end
					end
				end
			end
		end
	end
	return list
end

-- As many as wanted, spread out, and each with a partner far away.
local function pairs_(list: { Gadget }, random: Random, count: number, apart: number): { Gadget }
	local picked: { Gadget } = {}
	random:Shuffle(list)
	while #picked < count and apart > 12 do
		for _, one in list do
			local fine = #picked < count and not table.find(picked, one)
			for _, other in picked do
				fine = fine and away(one, other) >= apart
			end
			if fine then
				table.insert(picked, one)
			end
		end
		apart *= 0.75
	end
	if #picked % 2 == 1 then
		table.remove(picked)
	end
	-- Line them up along some direction and join the first half to the second one. The best of a few directions wins.
	local best, partner = -1, {} :: { [Gadget]: Gadget }
	local half = #picked / 2
	for step = 0, 11 do
		local dx, dz = math.cos(step * math.pi / 12), math.sin(step * math.pi / 12)
		local line = table.clone(picked)
		table.sort(line, function(a, b)
			return a.x * dx + a.z * dz < b.x * dx + b.z * dz
		end)
		local near, now = math.huge, {}
		for i = 1, half do
			now[line[i]], now[line[i + half]] = line[i + half], line[i]
			near = math.min(near, away(line[i], line[i + half]))
		end
		if near > best then
			best, partner = near, now
		end
	end
	for _, one in picked do
		one.pair = table.find(picked, partner[one])
	end
	return picked
end

-- layout: Maze. The same plan always gets the same list.
function Gadgets.place(id: string, plan: any, layout: any, seed: number): { Gadget }
	local only, row = Places.List[id].only, Places.List[id]
	local random = Random.new(seed + 401)
	if only == "Hides" then
		local list, foot = {}, layout.walk(plan, layout.Body.Player)
		for i, thing in plan.things do
			if thing.kind == "SchoolLocker" then
				local outX, outZ = -math.sin(thing.turn), math.cos(thing.turn)
				local x, z = thing.x + outX * 1.5, thing.z + outZ * 1.5
				if reach(layout, foot, x + outX * STAND, z + outZ * STAND) then
					table.insert(list, { kind = "Locker", x = x, z = z, outX = outX, outZ = outZ, room = thing.room, thing = i })
				end
			end
		end
		return list
	elseif only == "Fires" then
		local list, foot = {}, layout.walk(plan, layout.Body.Player)
		for i, thing in plan.things do
			if thing.kind == "CampFire" then
				for _, way in { { 0, -1 }, { 1, 0 }, { 0, 1 }, { -1, 0 } } do
					local x, z = thing.x + way[1] * thing.w / 2, thing.z + way[2] * thing.d / 2
					if reach(layout, foot, x + way[1] * STAND, z + way[2] * STAND) then
						table.insert(list, { kind = "Fire", x = x, z = z, outX = way[1], outZ = way[2], room = thing.room, thing = i })
						break
					end
				end
			end
		end
		return list
	elseif only == "Traffic" then -- one button beside every tunnel
		local list, foot = {}, layout.walk(plan, layout.Body.Player)
		for i, lane in Lanes.find(plan, layout) do
			for _, last in { false, true } do
				local x, z, way = if last then lane.x1 else lane.x0, if last then lane.z1 else lane.z0, if last then -1 else 1
				local outX, outZ = lane.dx * way, lane.dz * way
				for _, side in { 7.6, -7.6 } do
					local px, pz = x + lane.dz * side, z + lane.dx * side
					if reach(layout, foot, px + outX * STAND, pz + outZ * STAND) then
						for _, room in plan.rooms do
							if math.abs(px + outX - room.box.x) < room.box.w / 2 and math.abs(pz + outZ - room.box.z) < room.box.d / 2 then
								table.insert(list, { kind = "Taxi", x = px, z = pz, outX = outX, outZ = outZ, room = room.id, lane = i, last = last })
								break
							end
						end
						break
					end
				end
			end
		end
		return list
	elseif only == "Calls" or only == "Passages" then
		local foot = layout.walk(plan, layout.Body.Player)
		return pairs_(walls(plan, layout, foot, if only == "Calls" then "Call" else "Painting"), random, row.count, row.apart)
	elseif only == "Gates" then
		local list, foot = {}, layout.walk(plan, layout.Body.Player)
		for i, shift in plan.shifts do
			local link = plan.links[shift.link]
			for _, side in { -1, 1 } do
				local outX, outZ = if link.along == "X" then 0 else side, if link.along == "X" then side else 0
				for _, along in { 16.5, -16.5 } do
					local x, z = link.x + (if link.along == "X" then along else outX * 0.5), link.z + (if link.along == "X" then outZ * 0.5 else along)
					if reach(layout, foot, x + outX * STAND, z + outZ * STAND) then
						local room = plan.rooms[link.a]
						local inside = math.abs(x + outX - room.box.x) < room.box.w / 2 and math.abs(z + outZ - room.box.z) < room.box.d / 2
						table.insert(list, { kind = "Lever", x = x, z = z, outX = outX, outZ = outZ, room = if inside then link.a else link.b, shift = i })
						break
					end
				end
			end
		end
		return list
	end
	return {}
end

-- Rooms that lose their gravity in this round. Never the one in front of the capsule, and not the same ones twice in a row.
function Gadgets.weightless(plan: any, seed: number, round: number, share: number): { number }
	local random, rooms, before = Random.new(seed * 31 + round), {}, {}
	if round > 1 then
		for _, id in Gadgets.weightless(plan, seed, round % 2, share) do
			before[id] = true
		end
	end
	for _, room in plan.rooms do
		if room.wide and room.id > 1 and not before[room.id] then
			table.insert(rooms, room.id)
		end
	end
	random:Shuffle(rooms)
	return table.move(rooms, 1, math.max(1, math.floor(#plan.rooms * share)), 1, {})
end

return Gadgets
