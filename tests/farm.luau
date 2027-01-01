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
		check("a farm is full of corn", #plan.corn.blocks >= 150)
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
			local back = 0 -- a driver who bumps into something backs up for a moment and tries another way
			local x, z = rig.x, rig.z
			for tick = 1, 120 * 20 do
				if tick % 20 == 0 then
					steer = if style == 1 then 0 elseif style == 2 then -1 elseif style == 3 then dice:NextNumber(-1, 1) else (if dice:NextNumber() < 0.7 then 0 else dice:NextInteger(-1, 1))
				end
				back -= 1
				local done = Tractor.step(rig, 0.05, steer, if back > 0 then -1 else 1, solid, nobody)
				if done == "Bump" then
					back = if back > 0 then 0 else dice:NextInteger(40, 120)
					steer = dice:NextInteger(0, 1) * 2 - 1
				end
				check("never inside anything solid", Tractor.stuck(rig, solid) == 0)
				local step = math.sqrt((rig.x - x) ^ 2 + (rig.z - z) ^ 2)
				check("never a jump", step <= 3) -- one stud is usual, rolling back in its own tracks can take a little more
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
	-- Riding it, with pretend players ------------------------------------------------------------------------------
	do
		local here = theatre(true)
		local V, CF = here.Vector3, here.CFrame
		local base = "src/run/server/"
		local plan = plans[3]
		local state = Smash.new(plan, layout, 5)
		local capsule, beasts, trips, noises, told = false, {} :: { any }, {} :: { any }, 0, {} :: { any }
		here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Contains = function()
			return capsule
		end })
		here.stand(base .. "Services/CreatureService.luau", { Hunters = function()
			return beasts
		end, Noise = function(_, _, loud)
			noises += if loud == 400 then 1 else 0
		end, Trip = function(x, z, _, seconds, source, by)
			table.insert(trips, { x = x, z = z, seconds = seconds, source = source, by = by })
			return true
		end })
		here.stand(base .. "Maps/ShopDress.luau", { Has = function()
			return false
		end })
		local mowed, crushed = 0, 0
		here.stand(base .. "Services/SmashService.luau", {
			Watch = function(floor, body, soft)
				Smash.watch(state, floor, body, soft)
			end,
			Crush = function(x, z, radius)
				crushed += #Smash.crush(state, x, z, radius)
			end,
			Mow = function(x, z, radius)
				mowed += #Corn.mow(plan.corn, x, z, radius)
			end,
		})
		local remote = here.make("UnreliableRemoteEvent", "Steer")
		here.stand(base .. "Services/StateService.luau", { Steer = remote, Tell = function(player, why)
			table.insert(told, { player = player, why = why })
		end })
		local function heard(player: any, why: string): boolean
			for _, one in told do
				if one.player == player and one.why == why then
					return true
				end
			end
			return false
		end
		local act = here.load(base .. "FarmActs.luau")({ toMap = function(at)
			return -at.X, at.Z
		end }).Tractor
		local folder = here.make("Folder", "ContractMap", here.workspace)
		local map = { folder = folder, plan = plan, layout = layout, place = function(at)
			return CF.new(-at.X, at.Y + (if at.Z > 0 then plan.height(at.X, at.Z) else 0), at.Z)
		end }
		local crew = {}
		for i = 1, 5 do
			crew[i] = here.join(i, `P{i}`, V.new(0, 3, -10))
			local root, humanoid = crew[i].Character.HumanoidRootPart, crew[i].Character.Humanoid
			root.Size, humanoid.HipHeight = V.new(2, 2, 1), 2
		end
		local now: any
		local function open() -- what PlaceService does for a new contract
			now = { map = map, row = { loud = 400 }, spots = {}, now = 0, opened = 0 }
			for i, one in plan.tractor.cans do
				local part = here.make("Part", "Can", folder)
				part.CFrame, part.Transparency = map.place(V.new(one.x, 1, one.z)), 0
				now.spots[i] = { part = part, at = one, readyAt = 0, prompt = { Enabled = true } }
			end
			act.load(now)
		end
		local function live(seconds: number, dead: boolean?) -- dead: the contract no longer runs
			for _ = 1, math.floor(seconds * 20 + 0.5) do
				if not dead then
					now.now += 0.05
					act.step(now)
				end
				here.heartbeat:Fire(0.05)
				if now.farm then
					for i, rider in now.farm.riders do
						rider.player.Character.HumanoidRootPart.CFrame = now.farm.seats[i].CFrame -- the weld does this
					end
				end
				here.run(0)
			end
		end
		local function root(i: number): any
			return crew[i].Character.HumanoidRootPart
		end
		local function to(i: number, part: any)
			root(i).CFrame = part.CFrame * CF.new(6, 0, 0)
		end
		local function climb(i: number, trailer: boolean?)
			local part = if trailer then now.farm.bed else now.farm.body
			part.Climb.Triggered:Fire(crew[i])
		end
		local function free(i: number): boolean -- not in anything solid, and not in the tractor
			local x, z = -root(i).Position.X, root(i).Position.Z
			return Grid.open(now.farm.foot, x, z) and not Tractor.under(now.farm.rig, x, z, 0)
		end

		local number = 0
		local function send(i: number, steer: any, gas: any)
			number += 1
			remote.OnServerEvent:Fire(crew[i], steer, gas, number)
		end
		local function held(i: number, steer: number, gas: number, seconds: number) -- as a screen sends it
			for _ = 1, math.floor(seconds * 10 + 0.5) do
				send(i, steer, gas)
				live(0.1)
			end
		end

		open()
		live(0.2)
		check("solid while it is parked", now.farm.body.CanCollide)
		climb(1)
		check("too far away to climb on", next(now.farm.riders) == nil)
		to(1, now.farm.body)
		climb(1)
		check("the driver sits", now.farm.riders[1].player == crew[1] and crew[1]:GetAttribute("Ride") == "Drive" and crew[1].Character.Humanoid.SeatPart == now.farm.seats[1])
		for i = 2, 5 do
			to(i, if i == 2 then now.farm.body else now.farm.bed)
			climb(i, i ~= 2) -- the second one tries the front, too
		end
		check("four seats and no more", #now.farm.riders == 4 and crew[5]:GetAttribute("Ride") == nil)
		root(5).CFrame = map.place(V.new(0, 3, 10))
		-- What they send
		send(2, 1, 1)
		check("only the driver steers", now.farm.steer == 0 and now.farm.gas == 0)
		for _, wrong in { 0 / 0, math.huge, "left", true, {} } :: { any } do
			send(1, wrong, 1)
			send(1, 1, wrong)
			remote.OnServerEvent:Fire(crew[1], 1, 1, wrong)
			check("nonsense is ignored", now.farm.steer == 0 and now.farm.gas == 0)
		end
		send(1, 50, 50)
		check("never more than all the way", now.farm.steer == 1 and now.farm.gas == 1)
		remote.OnServerEvent:Fire(crew[1], -1, -1, number)
		remote.OnServerEvent:Fire(crew[1], -1, -1, number - 1)
		check("a message that was overtaken does not count", now.farm.steer == 1 and now.farm.gas == 1)
		live(1.1)
		check("an old message fades", now.farm.steer == 0 and now.farm.gas == 0)
		local top = 0
		local past = now.farm.rig
		local px, pz = past.x, past.z
		held(1, 0, 1, 1)
		top = now.farm.rig.speed
		check("nobody can make it faster than it is", top > 3 and top <= 20 and math.sqrt((past.x - px) ^ 2 + (past.z - pz) ^ 2) < 25)
		live(4)
		check("without gas it rolls out and stands", now.farm.rig.speed == 0 and now.farm.model:GetAttribute("State") == "Still")
		local parked = now.farm.rig.fuel
		live(1)
		check("standing costs no fuel", now.farm.rig.fuel == parked)
		send(1, "Horn")
		send(1, "Horn")
		check("one honk at a time", now.farm.model:GetAttribute("Horns") == 1)
		send(2, "Horn")
		live(1.1)
		send(2, "Horn")
		check("passengers have no horn", now.farm.model:GetAttribute("Horns") == 1)
		for _ = 1, 100 do
			send(1, 0.5, 1)
		end
		send(1, -0.5, 1)
		check("too many messages", now.farm.steer == 0.5)
		local before = now.farm.rig.fuel
		live(1.1) -- the next second has messages again
		held(1, 0, 1, 4)
		check("it drives and burns", now.farm.rig.fuel < before - 2 and now.farm.model:GetAttribute("Driver") == 1)
		check("it does not push while it drives", not now.farm.body.CanCollide)
		check("everybody hears it", noises >= 1)
		-- A hunter
		local rig = now.farm.rig
		beasts = { { x = rig.x + math.sin(rig.yaw) * 9, z = rig.z + math.cos(rig.yaw) * 9, body = 2 } }
		held(1, 0, 1, 1.5)
		check("a hunter is thrown aside once", #trips == 1 and trips[1].source == "Tractor" and trips[1].by == crew[1] and folder:GetAttribute("Bumps") == 1)
		beasts = {}
		-- Somebody jumps off, dies, leaves
		crew[2].Character.Humanoid.SeatPart = nil
		live(0.1)
		check("jumping off leads beside it", crew[2]:GetAttribute("Ride") == nil and free(2))
		root(2).CFrame = map.place(V.new(0, 3, 10))
		crew[3].Character.Humanoid.Health = 0
		live(0.1)
		check("the dead do not ride", crew[3]:GetAttribute("Ride") == nil and now.farm.riders[3] == nil)
		here.quit(crew[1])
		check("nobody drives after the driver has left", now.farm.riders[1] == nil and now.farm.model:GetAttribute("Driver") == nil)
		local x, z = rig.x, rig.z
		live(1)
		check("and it stands still", rig.x == x and rig.z == z and now.farm.model:GetAttribute("State") == "Off" and now.farm.riders[4] ~= nil)
		-- The last one is taken home by the end of the contract, as RunDirector does it
		capsule = true
		root(4).CFrame, crew[4].Character.Humanoid.SeatPart = CF.new(0, 3, -10), nil
		live(1, true)
		check("whoever is in the capsule stays there", crew[4]:GetAttribute("Ride") == nil and root(4).Position.Z == -10)
		capsule = false
		live(0.1)
		-- Fuel
		to(2, now.farm.body)
		climb(2)
		rig.fuel = 0.3
		held(2, 0, 1, 1)
		check("an empty tank puts everybody off", next(now.farm.riders) == nil and heard(crew[2], "TractorEmpty") and free(2))
		climb(2)
		check("nobody drives without fuel", next(now.farm.riders) == nil)
		act.use(now, 1, crew[2])
		check("a can on the back", crew[2]:GetAttribute("FuelCan") and now.spots[1].part.Transparency == 1 and crew[2].Character:FindFirstChild("FuelCan"))
		act.use(now, 2, crew[2])
		check("one each", heard(crew[2], "TractorOneCan") and now.farm.cans[2].by == nil)
		act.use(now, 1, crew[4])
		check("and nobody else can take it", crew[4]:GetAttribute("FuelCan") == nil)
		to(2, now.farm.body)
		climb(2)
		check("filled up", now.farm.rig.fuel == Tractor.Can and not crew[2]:GetAttribute("FuelCan") and now.farm.cans[1].used and not crew[2].Character:FindFirstChild("FuelCan"))
		act.use(now, 1, crew[4])
		check("a can is good for one time", crew[4]:GetAttribute("FuelCan") == nil)
		act.use(now, 2, crew[4])
		to(4, now.farm.body)
		climb(4)
		check("with a full tank a can stays on the back and its carrier climbs on", crew[4]:GetAttribute("FuelCan") and crew[4]:GetAttribute("Ride") ~= nil)
		here.quit(crew[4])
		check("a can comes back when its carrier leaves", now.farm.cans[2].by == nil and not now.farm.cans[2].used and now.spots[2].part.Transparency == 0)
		-- Hands and curses
		crew[2]:SetAttribute("Carrying", "Chicken")
		climb(2)
		check("the driver needs both hands", next(now.farm.riders) == nil and heard(crew[2], "TractorArms"))
		to(2, now.farm.bed)
		climb(2, true)
		check("the trailer does not", now.farm.riders[2] ~= nil)
		crew[2]:SetAttribute("Carrying", nil)
		crew[2]:SetAttribute("Swallowed", "Snake")
		live(0.1)
		check("whoever is swallowed is no longer aboard", next(now.farm.riders) == nil)
		crew[2]:SetAttribute("Swallowed", nil)
		-- Somebody in the way. A pretend player walks along in front of it.
		to(2, now.farm.body)
		climb(2)
		root(5).CFrame = map.place(V.new(rig.x + math.sin(rig.yaw) * 10, 3, rig.z + math.cos(rig.yaw) * 10))
		x, z = rig.x, rig.z
		before = rig.fuel
		held(2, 0, 1, 1)
		check("it waits for people on foot", rig.x == x and rig.z == z and rig.fuel == before and now.farm.model:GetAttribute("State") == "Brake")
		root(5).CFrame = map.place(V.new(0, 3, 10))
		-- A long wild ride never leaves anybody in something solid
		local dice = Random.new(9)
		for _ = 1, 60 do
			rig.fuel = 40
			if not now.farm.riders[1] then
				to(2, now.farm.body)
				climb(2)
			end
			held(2, dice:NextNumber(-1, 1), if dice:NextNumber() < 0.75 then 1 else -1, 1.5)
			remote.OnServerEvent:Fire(crew[2], "Off")
			check("off again wherever that is", not now.farm.riders[1] and free(2) and Grid.nearest(now.farm.foot, -root(2).Position.X, root(2).Position.Z) ~= nil)
		end
		check("corn and fences fall", mowed > 0 and crushed > 0)
		-- The end, and the next round
		climb(2)
		act.use(now, 3, crew[5])
		local model, old = now.farm.model, now
		live(1, true)
		check("nobody sits when the contract no longer runs", next(now.farm.riders) == nil)
		act.unload(now)
		check("all of it is gone", model.Parent == nil and crew[2]:GetAttribute("Ride") == nil and crew[5]:GetAttribute("FuelCan") == nil and old.farm == nil)
		remote.OnServerEvent:Fire(crew[2], 1)
		here.heartbeat:Fire(0.05)
		plan = plans[4]
		state = Smash.new(plan, layout, 6)
		map.plan = plan
		open()
		live(0.2)
		to(5, now.farm.body)
		climb(5)
		number = 0 -- somebody else counts on their own
		held(5, 0, 1, 2)
		check("the second round starts afresh", now.farm.rig.fuel < Tractor.Fuel and now.farm.riders[1].player == crew[5] and not now.farm.cans[1].used)
		act.unload(now)
		check("no errors " .. table.concat(here.errors, " / "), #here.errors == 0)
	end

	-- Eyes in the corn ---------------------------------------------------------------------------------------------
	do
		local seen, pairs_ = 0, 0
		for seed = 5, 10 do
			local plan = plans[seed]
			local floor, bare = Grid.new(layout, plan, 1), Grid.new(layout, plan, 1)
			bare.corn = nil
			for i = 1, #plan.corn.blocks, 7 do
				local block = plan.corn.blocks[i]
				for angle = 0, 5 do
					for _, far in { 8, 11, 14, 30 } do
						local other = { x = block.x + math.sin(angle) * far, z = block.z + math.cos(angle) * far }
						local a, b = Grid.sees(floor, block, other), Grid.sees(floor, other, block)
						pairs_ += 1
						seen += if a then 1 else 0
						check("nobody sees into the corn, nobody sees out of it", far <= 12 or not (a or b))
						check("close by it changes nothing", far > 12 or (a == Grid.sees(bare, block, other) and b == Grid.sees(bare, other, block)))
					end
				end
				Corn.mow(plan.corn, block.x, block.z, 1)
				check("flat corn is flat for every eye", not Corn.hides(plan.corn, block.x - 3, block.z, block.x + 3, block.z))
			end
		end
		check("somebody is seen", seen > 0 and seen < pairs_)
	end
	return `{checks - #failed}/{checks} checks, {blocks // 60} blocks of corn ({least} to {most}), {math.round(share / 60 * 100)}% corn, {mazes / 60} mazes, {jammed} of {drives} drives stuck, {math.round(far / drives)} studs each{if #failed > 0 then "\nFAILED: " .. table.concat(failed, " | ") else ""}`
end
