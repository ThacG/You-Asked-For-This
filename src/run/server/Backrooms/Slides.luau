--!strict
-- Lays the slides of the pool into a finished building: a mouth on the floor upstairs, and below it the way down through the ceiling of a
-- large room, with free floor in front of its end. What a slide covers so low that nobody walks under it counts as a wall, and everything
-- is checked again afterwards. Pure rules in map space. Shapes and numbers are in shared/Pool.
local Furniture = require(game:GetService("ReplicatedStorage").Run.Furniture)
local Pool = require(game:GetService("ReplicatedStorage").Run.Pool)
local Layout = require(script.Parent.Parent.Shop.Layout)

local Slides = {}

local STEP, SIDE, HALF = Layout.Step, Layout.Side, Layout.Half
Slides.Count = 3
Slides.Shift = 400 -- as in Storeys
Slides.Tries = 14 -- finished looks at a whole building, for all of them together
local STAY = { WaveMachine = true, SaunaHut = true, DivingTower = true, PoolBasin = true, LifeguardChair = true, IceKiosk = true } :: { [string]: boolean }
local WAYS = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }

type Rect = Pool.Rect
local function meets(a: any, b: any, gap: number): boolean
	return math.abs(a.x - b.x) < (a.w + b.w) / 2 + gap and math.abs(a.z - b.z) < (a.d + b.d) / 2 + gap
end
local function inside(box: Rect, one: Rect, gap: number): boolean
	return math.abs(one.x - box.x) + one.w / 2 <= box.w / 2 - gap and math.abs(one.z - box.z) + one.d / 2 <= box.d / 2 - gap
end
-- A strip along a way: from so far ahead of a point to so far.
local function strip(x: number, z: number, dx: number, dz: number, from: number, to: number, wide: number): Rect
	local middle, long = (from + to) / 2, to - from
	return { x = x + dx * middle, z = z + dz * middle, w = if dx ~= 0 then long else wide, d = if dz ~= 0 then long else wide }
end
local function point(x: number, z: number): number
	return math.round(z / STEP) * SIDE + math.round((x + HALF) / STEP) + 1
end

type Try = { slide: any, high: { any }, over: Rect, room: any, upper: any, shape: number }

-- Every slide that fits by itself, in a random order.
local function wishes(random: Random, plan: any): { Try }
	local net: Pool.Net, s = plan.pool, Pool.Slide
	local water = table.clone(net.canals) :: { any }
	if net.spread then
		table.insert(water, net.spread)
	end
	local list: { Try } = {}
	local ways: { [number]: { Rect } } = {} -- what stays free in front of the openings
	for _, link in plan.links do
		for _, id in { link.a, link.b } do
			ways[id] = ways[id] or {}
			table.insert(ways[id], if link.along == "X" then { x = link.x, z = link.z, w = 16, d = 24 } else { x = link.x, z = link.z, w = 24, d = 16 })
		end
	end
	local never, tall = {}, {} -- what not even a pipe under the ceiling goes through: stairs and the room of the capsule. And what stands in its way
	for _, room in plan.rooms do
		if room.id == 1 or room.kind == "Stairs" and room.box.z < Slides.Shift - 20 then
			table.insert(never, room)
		end
	end
	for _, thing in plan.things do
		if STAY[thing.kind] and thing.h > s.high and thing.z < Slides.Shift - 20 then
			table.insert(tall, thing)
		end
	end
	local halls, uppers = {}, {}
	for _, room in plan.rooms do
		if room.box.z > Slides.Shift - 20 then
			if room.wide and room.kind ~= "Stairs" and not room.great and room.box.z < Slides.Shift * 2 - 20 then
				table.insert(uppers, room)
			end
		elseif room.wide and room.id > 1 and room.id ~= net.hall and room.w * room.h > 1 and room.kind ~= "Stairs" then
			table.insert(halls, room)
		end
	end
	local inRoom: { [any]: { walls: { any }, things: { any } } } = {} -- what is in or around one room, so that not everything is asked every time
	local function around(room: any): { walls: { any }, things: { any } }
		if not inRoom[room] then
			local new = { walls = {}, things = {} }
			for _, wall in plan.walls do
				if meets(wall, room.box, 1) then
					table.insert(new.walls, wall)
				end
			end
			for _, shift in plan.shifts or {} do
				if meets(shift.wall, room.box, 1) then
					table.insert(new.walls, shift.wall)
				end
			end
			for _, thing in plan.things do
				if STAY[thing.kind] and meets(thing, room.box, 1) then
					table.insert(new.things, thing)
				end
			end
			inRoom[room] = new
		end
		return inRoom[room]
	end
	for _, upper in uppers do
		for _, room in halls do
			if not meets({ x = upper.box.x, z = upper.box.z - Slides.Shift, w = upper.box.w, d = upper.box.d }, room.box, 24) then
				continue
			end
			for x = upper.box.x - upper.box.w / 2 + 4, upper.box.x + upper.box.w / 2 - 4, 4 do
				for z = upper.box.z - upper.box.d / 2 + 4, upper.box.z + upper.box.d / 2 - 4, 4 do
					local gx, gz = x, z - Slides.Shift
					for _, way in WAYS do
						local dx, dz = way[1], way[2]
						local over = strip(x, z, dx, dz, -7, s.hole + 0.6, 8) -- where one walks up to it, and what stands there
						if not inside(upper.box, over, 0.6) then
							continue
						end
						local fine = true
						for _, wall in around(upper).walls do
							fine = fine and not meets(wall, over, 0.2)
						end
						for _, one in if fine then ways[upper.id] or {} else {} do
							fine = fine and not meets(one, over, 0)
						end
						for _, thing in if fine then around(upper).things else {} do
							fine = fine and not meets(thing, over, 1)
						end
						if not fine then
							continue
						end
						for number, kinds in Pool.Shapes do
							local chutes = Pool.chutes(gx, gz, dx, dz, kinds)
							local last = chutes[#chutes]
							local foot = { x = last.x + last.dx * last.flat, z = last.z + last.dz * last.flat, dx = last.dx, dz = last.dz }
							local free = strip(foot.x, foot.z, foot.dx, foot.dz, 0, s.land, s.half * 2)
							if not inside(room.box, free, 0.6) then
								continue
							end
							local solids, high, good = {}, {}, true
							for _, one in chutes do
								local box, low = Pool.cover(one)
								if low < s.high then -- higher up it may come through a wall, over the openings
									good = good and inside(room.box, box, 0.6)
									table.insert(solids, box)
								else
									table.insert(high, { x = box.x, z = box.z, w = box.w, d = box.d, low = low })
								end
							end
							for _, box in if good then high else {} do
								for _, one in never do
									good = good and not meets(one.box, box, 1)
								end
								for _, thing in if good then tall else {} do
									good = good and not (thing.h > box.low and meets(thing, box, 0.5))
								end
							end
							for _, box in if good then solids else {} do
								for _, one in water do
									good = good and not meets(one, box, 0.5)
								end
								for _, one in ways[room.id] or {} do
									good = good and not meets(one, box, 0)
								end
							end
							for _, wall in if good then around(room).walls else {} do
								good = good and not meets(wall, free, 0.2)
								for _, box in solids do
									good = good and not meets(wall, box, 0.2)
								end
							end
							for _, thing in if good then around(room).things else {} do
								good = good and not meets(thing, free, 1)
								for _, box in solids do
									good = good and not meets(thing, box, 1)
								end
							end
							for _, spot in if good then { plan.chicken, plan.hunter } else {} do
								good = good and not Pool.within(free, spot.x, spot.z, 3)
								for _, box in solids do
									good = good and not Pool.within(box, spot.x, spot.z, 3)
								end
							end
							if good then
								local long = last.from + last.long
								table.insert(list, {
									slide = { room = room.id, top = upper.id, chutes = chutes, long = long, mouth = { x = x, z = z, dx = dx, dz = dz }, foot = foot, solids = solids, free = free },
									high = high, over = over, room = room, upper = upper, shape = number,
								})
							end
						end
					end
				end
			end
		end
	end
	random:Shuffle(list)
	return list
end

-- The plan with one more slide, or nothing if somebody could not get somewhere any more.
local function with(plan: any, want: Try): any?
	local new = table.clone(plan)
	for _, name in { "walls", "things", "loot", "food", "hides" } do
		new[name] = table.clone(plan[name])
	end
	local slide, m = want.slide, want.slide.mouth
	local blocks: { any } = table.clone(slide.solids)
	table.insert(blocks, strip(m.x, m.z, m.dx, m.dz, 2, Pool.Slide.hole + 0.6, 8)) -- the tube, before it is through the floor
	for i = #new.things, 1, -1 do
		local thing = new.things[i]
		local hit = meets(thing, want.over, 0.3) or meets(thing, slide.free, 0.3)
		for _, box in blocks do
			hit = hit or meets(thing, box, 0.3)
		end
		for _, box in want.high do
			hit = hit or thing.h > box.low and meets(thing, box, 0.3)
		end
		if hit then
			if Furniture.List[thing.kind].class == "Fixed" then
				return nil
			end
			table.remove(new.things, i)
		end
	end
	for _, box in blocks do
		table.insert(new.walls, { x = box.x, z = box.z, w = box.w, d = box.d, firm = true, well = true, slide = true })
	end
	local moves: { [number]: boolean } = {}
	local shut = table.clone(new) -- asked on the worst day, with every moving wall shut
	shut.walls = table.clone(new.walls)
	for _, shift in plan.shifts or {} do
		moves[shift.link] = true
		table.insert(shut.walls, shift.wall)
	end
	local foot, hunter = Layout.walk(shut, Layout.Body.Player), Layout.walk(shut, Layout.Body.Hunter + 1)
	for at, blocked in Layout.blocked(shut, Layout.Body.Player) do
		if not blocked and not foot[at] then
			return nil
		end
	end
	for i, link in plan.links do
		if link.kind == "Wide" and not moves[i] and not hunter[point(link.x, link.z)] then
			return nil
		end
	end
	if not foot[point(new.chicken.x, new.chicken.z)] or not hunter[point(new.hunter.x, new.hunter.z)] then
		return nil
	end
	local function near(spot: any): boolean
		local close = Pool.within(slide.free, spot.x, spot.z, 1.5) or Pool.within(want.over, spot.x, spot.z, 1.5)
		for _, box in blocks do
			close = close or Pool.within(box, spot.x, spot.z, 2.5)
		end
		return close or not foot[point(spot.x, spot.z)]
	end
	for _, name in { "food", "hides", "loot" } do
		local least = if name == "food" then 4 elseif name == "hides" then 6 else 20
		for i = #new[name], 1, -1 do
			if near(new[name][i]) then
				table.remove(new[name], i)
			end
		end
		if #new[name] < least then
			return nil
		end
	end
	return new
end

-- All three, each into another room and none with its mouth beside another one. Nothing if they do not fit.
function Slides.lay(plan: any, random: Random): any?
	local list = wishes(random, plan)
	local rooms, count = {}, 0
	for _, one in list do
		count += if rooms[one.room] then 0 else 1
		rooms[one.room] = true
	end
	if count < Slides.Count then
		return nil
	end
	local now = table.clone(plan)
	local picked: { Try } = {}
	local left = Slides.Tries
	for round = 1, 2 do -- first only shapes that are not there yet
		for _, want in list do
			if #picked == Slides.Count or left == 0 then
				break
			end
			local fine = true
			for _, other in picked do
				fine = fine and other.room ~= want.room and (round > 1 or other.shape ~= want.shape) and not meets(other.over, want.over, 6)
			end
			if fine then
				left -= 1
				local made = with(now, want)
				if made then
					now = made
					table.insert(picked, want)
				end
			end
		end
	end
	if #picked < Slides.Count then
		return nil
	end
	local net = table.clone(plan.pool)
	net.slides = {}
	for i, want in picked do
		want.slide.color = i -- yellow, coral and mint
		table.insert(net.slides, want.slide)
	end
	now.pool = net
	return now
end

return Slides
