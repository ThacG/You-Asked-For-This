--!strict
-- The farm: corn that hides, a tractor that stops for everything it should stop for, and nobody left in a seat.
return function(run: any, server: any, Field: any, theatre: any): string
	local checks, failed = 0, {}
	local function check(what: string, fine: any)
		checks += 1
		if not fine and not table.find(failed, what) then
			table.insert(failed, what)
		end
	end
	local get = require :: any
	local Tractor, Corn, Grid, Smash = get(run.Tractor), get(server.Open.Corn), get(server.Creatures.Grid), get(server.Smash)
	local layout = Field.of("Farm")
	local SOFT = { Light = true, Firm = true, Tall = true }

	-- Corn by itself -----------------------------------------------------------------------------------------------
	do
		local corn = Corn.new({ { x = 0, z = 100, room = 2 }, { x = 40, z = 100, room = 2 } })
		check("seen from 12", not Corn.hides(corn, 0, 100, 12, 100))
		check("not from 13", Corn.hides(corn, 0, 100, 13, 100) and Corn.hides(corn, 13, 100, 0, 100))
		check("not through it", Corn.hides(corn, -20, 100, 20, 100))
		check("past it", not Corn.hides(corn, -20, 90, 60, 90))
		check("edge of it", corn.at(4.9, 104.9) == 1 and corn.at(5.1, 100) == nil and corn.at(-5, 95) == 1)
		check("one falls", #Corn.mow(corn, 0, 92, 4) == 1 and corn.at(0, 100) == nil and corn.at(40, 100) == 2)
		check("only once", #Corn.mow(corn, 0, 92, 4) == 0)
		check("flat hides nobody", not Corn.hides(corn, -20, 100, 20, 100) and Corn.hides(corn, 20, 100, 60, 100))
		local ring = Corn.circle(Corn.new({ { x = 0, z = 0, room = 1 }, { x = 30, z = 0, room = 1 } }), 0, 0, 15)
		check("a circle lies down from the start", ring.at(0, 0) == nil and ring.at(30, 0) == 2)
		check("without", #Corn.without(corn, { { x = 40, z = 100, w = 2, d = 2 } }, 0).blocks == 1)
	end
	do -- every way in a maze leads to every other one, and to the outside
		for seed = 1, 200 do
			local grid = Corn.maze(Random.new(seed))
			local open, seen, queue = 0, {}, {}
			for c = 1, 8 do
				for r = 1, 8 do
					open += if grid[c][r] then 0 else 1
				end
			end
			queue[1], seen[11] = { 1, 1 }, true
			local head, out = 1, 0
			while head <= #queue do
				local c, r = queue[head][1], queue[head][2]
				head += 1
				out += if c == 8 or r == 8 then 1 else 0
				for _, way in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
					local x, z = c + way[1], r + way[2]
					if grid[x] and grid[x][z] == false and not seen[x * 10 + z] then
						seen[x * 10 + z] = true
						table.insert(queue, { x, z })
					end
				end
			end
			check("the maze hangs together", #queue == open and open >= 28 and open <= 42)
			check("two ways out at the thick sides", out >= 2)
		end
	end

	-- The land -----------------------------------------------------------------------------------------------------
	local blocks, share, mazes, least, most = 0, 0, 0, 999, 0
	local plans = {}
	for seed = 1, 60 do
		local plan = layout.plan(seed)
		plans[seed] = plan
		local grown, land = 0, 0
		for _, room in plan.rooms do
			local size = room.w * room.h
			land += size
			grown += if room.kind == "Corn" or room.kind == "Maze" then size else 0
			mazes += if room.kind == "Maze" then 1 else 0
		end
		share += grown / land
		least, most = math.min(least, #plan.corn.blocks), math.max(most, #plan.corn.blocks)
		blocks += #plan.corn.blocks
		check("never too many blocks", #plan.corn.blocks <= Corn.Most)
		check("about half of it is corn", grown / land > 0.38 and grown / land < 0.62)
		for i, block in plan.corn.blocks do
			local room = plan.rooms[block.room]
			check("corn grows in its zones", (room.kind == "Corn" or room.kind == "Maze") and math.abs(block.x - room.box.x) <= room.box.w / 2 - 5 and math.abs(block.z - room.box.z) <= room.box.d / 2 - 5)
			for _, thing in plan.things do
				check("nothing in the corn", math.abs(thing.x - block.x) >= thing.w / 2 + 5 or math.abs(thing.z - block.z) >= thing.d / 2 + 5)
			end
			check("the capsule is in the open", block.x ^ 2 + block.z ^ 2 > 45 ^ 2)
			for j = i + 1, #plan.corn.blocks do
				local other = plan.corn.blocks[j]
				check("no block in another", math.abs(other.x - block.x) >= 9.9 or math.abs(other.z - block.z) >= 9.9)
			end
		end
		for _, list in { plan.loot, plan.hides, plan.food, plan.tractor.cans } do
			for _, spot in list do
				check("nothing to look for inside the corn", plan.corn.at(spot.x, spot.z) == nil)
			end
		end
		local barn
		for _, piece in plan.pieces do
			barn = if piece.kind == "RedBarn" then piece else barn
		end
		local top, highest = plan.height(barn.x, barn.z), 0
		for x = -160, 160, 10 do
			for z = 10, 310, 10 do
				highest = math.max(highest, plan.height(x, z))
			end
		end
		check("the barn is on the highest hill", top > 5.9 and highest <= top + 0.2)
		check("three cans", #plan.tractor.cans == 3)
		for i, can in plan.tractor.cans do
			check("cans are far from the tractor", (can.x - plan.tractor.x) ^ 2 + (can.z - plan.tractor.z) ^ 2 >= 50 ^ 2)
			for j = i + 1, 3 do
				check("and from each other", (can.x - plan.tractor.cans[j].x) ^ 2 + (can.z - plan.tractor.cans[j].z) ^ 2 >= 50 ^ 2)
			end
		end
	end

	-- What stops the tractor on a real map: everything that is no fence, bale or cart, and the ground around the capsule
	local function hard(plan: any): (number, number) -> boolean
		local blocked = layout.blocked(Smash.without(plan, SOFT), 1)
		return function(x: number, z: number): boolean
			if x * x + z * z < 32 ^ 2 then
				return true
			end
			local c, r = math.round((x + 180) / 2), math.round(z / 2)
			return c < 0 or r < 0 or c > 180 or r > 180 or blocked[r * 181 + c + 1]
		end
	end
	local function nobody()
		return false
	end
	local jammed, drives, far = 0, 0, 0
	for seed = 1, 24 do
		local plan = plans[seed]
		local solid = hard(plan)
		local rig = Tractor.new(plan.tractor.x, plan.tractor.z, plan.tractor.turn, solid)
		check("it is parked in the open", Tractor.stuck(rig, solid) == 0)
		for _, thing in plan.things do
			check("nothing stands in the tractor", not Tractor.under(rig, thing.x, thing.z, 0))
		end
		for style = 1, 4 do -- asleep, always left, a dizzy one, and one that turns away from what it hits
			local dice = Random.new(seed * 10 + style)
			rig = Tractor.new(plan.tractor.x, plan.tractor.z, plan.tractor.turn, solid)
			rig.fuel = 120
			local steer, still, longest, corner = 0, 0, 0, { x = rig.x, z = rig.z }
			local x, z = rig.x, rig.z
			for tick = 1, 120 * 20 do
				if tick % 20 == 0 then
					steer = if style == 1 then 0 elseif style == 2 then -1 elseif style == 3 then dice:NextNumber(-1, 1) else (if dice:NextNumber() < 0.7 then 0 else dice:NextInteger(-1, 1))
				end
				local done = Tractor.step(rig, 0.05, steer, solid, nobody)
				check("never inside anything solid", Tractor.stuck(rig, solid) == 0)
				local step = math.sqrt((rig.x - x) ^ 2 + (rig.z - z) ^ 2)
				check("never faster than it should be", step <= Tractor.Speed * 0.05 + 0.001)
				far += step
				x, z = rig.x, rig.z
				check("the trailer stays on its pole", math.abs(math.sqrt((rig.x - math.sin(rig.yaw) * 8 - rig.tx) ^ 2 + (rig.z - math.cos(rig.yaw) * 8 - rig.tz) ^ 2) - Tractor.Pole) < 0.01)
				if (rig.x - corner.x) ^ 2 + (rig.z - corner.z) ^ 2 > 15 ^ 2 then
					corner, still = { x = rig.x, z = rig.z }, 0
				else
					still += 1
				end
				longest = math.max(longest, still)
				if done == "Empty" then
					break
				end
			end
			drives += 1
			jammed += if longest > 20 * 20 and style ~= 2 then 1 else 0
		end
	end
	check(`{jammed} of {drives} drives get stuck`, jammed <= drives * 0.03)
	return `{checks - #failed}/{checks} checks, {blocks // 60} blocks of corn ({least} to {most}), {math.round(share / 60 * 100)}% corn, {mazes / 60} mazes, {jammed} of {drives} drives stuck, {math.round(far / drives)} studs each{if #failed > 0 then "\nFAILED: " .. table.concat(failed, " | ") else ""}`
end
