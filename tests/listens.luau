--!strict
-- The cavern while people play in it: who makes the ceiling come down, when, on whom, and what is left behind. Real rules, real map, real
-- smashing. The players and the parts are pretend.
return function(maze: any, theatre: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and #failed < 20 then
			table.insert(failed, rule)
		end
	end
	local here = theatre(true)
	local V, CF = here.Vector3, here.CFrame
	local base = "src/run/server/"
	local strikes, trips, told, wards = {}, {}, {}, {}
	local scene: any
	local capsule = false
	here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Contains = function()
		return capsule
	end })
	local beasts, turned = {} :: { any }, 0
	here.stand(base .. "Services/CreatureService.luau", { Wards = wards, Hunters = function()
		return beasts
	end, Reroute = function()
		turned += 1
	end, Trip = function(x, z, _, seconds)
		table.insert(trips, { x = x, z = z, seconds = seconds })
		return true
	end })
	local Smash = here.load(base .. "Smash.luau")
	here.stand(base .. "Services/SmashService.luau", {
		Broken = function()
			return scene.broken
		end,
		Look = function()
			return { state = scene }
		end,
		Light = function(kind)
			return Smash.Class[kind] == "Light"
		end,
		Wall = function(rect, closed)
			Smash.wall(scene, rect, closed)
		end,
	})
	here.stand(base .. "Services/StrikeService.luau", { Add = function(strike)
		table.insert(strikes, strike)
		return {}
	end })
	here.stand(base .. "Services/StateService.luau", { Tell = function() end })
	here.stand(base .. "Services/StorageService.luau", { Lying = function()
		return {}
	end, Ledger = function()
		return { items = {} }
	end })
	here.stand("src/run/shared/LootArt.luau", {})
	here.stand(base .. "Maps/ShopDress.luau", { Has = function()
		return false
	end })
	here.stand(base .. "Floor.luau", { at = function()
		return 0
	end, map = function(position)
		return -position.X, position.Z
	end })
	here.stand(base .. "Backrooms/Gadgets.luau", {})
	local C = here.load("src/run/shared/Ceiling.luau")
	local act = here.load(base .. "PlaceActs.luau")({
		toMap = function(at)
			return -at.X, at.Z
		end,
		everybody = function(why)
			table.insert(told, why)
		end,
	}).Ceiling
	local row = here.load("src/run/shared/Places.luau").List.Cavern
	local layout = maze.of("Cavern")

	local function begin(seed: number): any
		local plan = layout.plan(seed)
		local folder, homes, rooms = here.make("Folder", "ContractMap"), {}, {}
		for _, room in plan.rooms do
			rooms[room.id] = here.make("Folder", room.kind, folder)
		end
		for i in plan.things do
			homes[i] = here.make("Folder", "Thing")
		end
		scene = Smash.new(plan, layout, seed)
		local now = { row = row, random = Random.new(seed), map = { plan = plan, layout = layout, folder = folder, homes = homes, rooms = rooms, place = function(at)
			return CF.new(-at.X, at.Y, at.Z)
		end } }
		act.load(now)
		return now
	end
	-- Somewhere far from the capsule with room around it.
	local function spot(now: any, most: number?): (number, number)
		local foot, best, bx, bz = layout.walk(now.map.plan, 6), -1, 0, 0
		for id, far in foot do
			local x, z = ((id - 1) % layout.Side) * layout.Step - layout.Half, (id - 1) // layout.Side * layout.Step
			if far > best and far < (most or 220) and C.safe(x, z) then
				best, bx, bz = far, x, z
			end
		end
		return bx, bz
	end
	local function put(player: any, x: number, z: number, y: number?, gait: string?, speed: number?)
		local root = player.Character.PrimaryPart
		root.Size = V.new(2, 2, 1)
		player.Character:FindFirstChild("Humanoid").HipHeight = 2
		root.CFrame, root.Position, root.AssemblyLinearVelocity = CF.new(-x, 3 + (y or 0), z), V.new(-x, 3 + (y or 0), z), V.new(speed or 0, 0, 0)
		player:SetAttribute("Gait", gait or "Walk")
	end
	local function go(now: any, seconds: number, each: (() -> ())?)
		for _ = 1, math.round(seconds * 20) do
			here.run(0.05)
			if each then
				each()
			end
			act.step(now, 1000 + here.now)
		end
	end
	local function level(now: any): number
		return now.map.folder:GetAttribute("Loud")
	end

	local now = begin(1)
	local ann, bob = here.join(1, "Ann"), here.join(2, "Bob")
	local x, z = spot(now)
	put(ann, x, z, 0, "Sneak", 8)
	put(bob, x, z, 0, "Walk", 14)
	go(now, 60)
	check("sneaking and walking for a minute: nothing", level(now) == 0 and #strikes == 0 and #told == 0)
	put(ann, x, z, 0, "Sneak", 30)
	go(now, 5)
	check("a sneaking player is never heard", level(now) == 0)
	-- Jumping and falling
	for _, high in { 0, 4, 7, 4, 0 } do
		put(ann, x, z, high)
		go(now, 0.05)
	end
	check("a jump is not heard", level(now) == 0)
	for _, high in { 20, 12, 4, 0 } do
		put(ann, x, z, high)
		go(now, 0.05)
	end
	check(`a fall is {level(now)}`, level(now) >= 5)
	go(now, 8)
	check("and forgotten", level(now) == 0)

	-- Running until it comes down
	put(ann, x, z, 0, "Sprint", 24)
	put(bob, x + 6, z, 0, "Sneak", 8)
	local seconds = 0
	while #strikes == 0 and seconds < 60 do
		go(now, 0.05)
		seconds += 0.05
	end
	check(`it comes down after {seconds} s`, seconds > 7 and seconds < 20)
	check(`told {table.concat(told, " ")}`, table.concat(told, " ") == "Echo1 Echo2 Echo3")
	check("two stones on the first depth", #strikes == 2)
	check("the first on the runner", math.abs(strikes[1].x - x) < 0.1 and math.abs(strikes[1].z - z) < 0.1)
	check("with a warning", strikes[1].lands - (1000 + here.now) >= 1.59)
	for _, strike in strikes do
		check("they hurt, and not at the capsule", strike.hurts == C.Hurts and strike.x ^ 2 + strike.z ^ 2 >= 900)
	end
	local things = #now.map.plan.things
	put(ann, 0, 10, 0, "Walk")
	put(bob, 4, 10, 0, "Walk")
	go(now, 1.5)
	check("nothing lands early", #trips == 0)
	go(now, 1)
	check("monsters under it are stunned", #trips == 2 and trips[1].seconds == row.stun)
	check("and stay away", #wards == 2)
	local piles = #now.map.plan.things - things
	check(`{piles} piles stay`, piles >= 1 and piles == now.piles and now.map.homes[#now.map.plan.things]:FindFirstChild("StoneRubble") ~= nil)
	check("everybody looks for a new way", turned == piles)
	check("it did not hear itself", level(now) <= C.Left)
	go(now, 6)
	check("the fear passes", #wards == 0)
	check("quiet again", level(now) == 0 and #strikes == 2)

	-- With a monster under every stone nothing stays, or it would stand inside a rock
	local before = now.piles
	put(ann, x, z, 0, "Sprint", 24)
	for _ = 1, 600 do
		go(now, 0.05)
		if #strikes > 2 then
			break
		end
	end
	put(ann, 0, 10, 0, "Walk")
	for i = 3, #strikes do
		table.insert(beasts, { x = strikes[i].x + 1, z = strikes[i].z, body = 3 })
	end
	go(now, 12)
	check("no rubble around a monster", #beasts >= 2 and now.piles == before)
	table.clear(beasts)
	while #strikes > 2 do
		table.remove(strikes)
	end
	while #trips > 2 do
		table.remove(trips)
	end
	table.clear(told)

	-- The pile breaks like everything else, and that is heard
	local index = #now.map.plan.things
	local pile = now.map.plan.things[index]
	put(bob, pile.x + 6, pile.z)
	check("it breaks", #Smash.hit(scene, index, 1, 0) > 0 and scene.broken[index])
	go(now, 0.1)
	check("and that is loud", level(now) >= 3)

	-- Big hunters shake the ground, small ones do not
	go(now, 8)
	local beast = here.make("Model", "Bear", now.map.folder)
	beast:SetAttribute("Hunter", true)
	beast:SetAttribute("Creature", "Bear")
	local function stomp(scale: number): number
		beast:SetAttribute("Scale", scale)
		local at = 0
		go(now, 3, function()
			at += 0.5
			beast.CFrame = CF.new(-x + at, 0, z)
		end)
		return level(now)
	end
	check("a small one is quiet", stomp(0.6) == 0)
	check("a big one is not", stomp(3) > 10)
	beast.Parent = nil
	go(now, 12)

	-- Everybody in the capsule: it grumbles, nothing falls
	capsule = true
	put(ann, x, z, 0, "Sprint", 24)
	go(now, 20)
	check("nobody is heard in the capsule", level(now) == 0 and #strikes == 2)
	capsule = false

	-- Somebody leaves right after the stones came loose
	local function wait(count: number)
		local left = 1200
		while #strikes < count and left > 0 do
			go(now, 0.05)
			left -= 1
		end
		check(`stone {count} came`, #strikes >= count)
	end
	wait(3)
	here.quit(ann)
	go(now, 4)
	check("it goes on without them", #trips == #strikes)

	-- The end of a contract in the middle of it, and the next one
	put(bob, x, z, 0, "Sprint", 24)
	local before = #strikes
	wait(before + 1)
	go(now, 2.2)
	check("wards again", #wards > 0)
	act.unload(now)
	check("nothing is left", #wards == 0 and #now.stones == 0)
	now = begin(2)
	put(bob, 0, 60, 0, "Walk")
	go(now, 5)
	check("the second contract starts quiet", level(now) == 0 and now.piles == 0)

	-- Two minutes of running wildly: never a way closed, never more than there may be
	here.make("Configuration", "RunState", here.replicated):SetAttribute("Sheet", '{"depth":9}')
	local start = layout.walk(now.map.plan, 2)
	local ids = {}
	for id in start do
		table.insert(ids, id)
	end
	table.sort(ids)
	local walkers, first = Random.new(5), #now.map.plan.things
	before = #strikes
	local rests = 0
	go(now, 240, function()
		rests -= 1
		if rests <= 0 then -- somewhere else every two seconds
			rests = 40
			local id = ids[walkers:NextInteger(1, #ids)]
			put(bob, ((id - 1) % layout.Side) * layout.Step - layout.Half, (id - 1) // layout.Side * layout.Step, 0, "Sprint", 24)
		end
	end)
	check(`{#strikes - before} stones, deeper means more`, #strikes - before > 40)
	local plan = now.map.plan
	local after, lost = layout.walk(plan, 2), 0
	for _, id in ids do
		if not after[id] then
			local px, pz = ((id - 1) % layout.Side) * layout.Step - layout.Half, (id - 1) // layout.Side * layout.Step
			local under = false
			for i = first + 1, #plan.things do
				local one = plan.things[i]
				under = under or (math.abs(one.x - px) <= one.w / 2 + 2 and math.abs(one.z - pz) <= one.d / 2 + 2)
			end
			lost += if under then 0 else 1
		end
	end
	check(`{lost} places cut off`, lost == 0)
	check(`{now.piles} piles`, now.piles > 4 and now.piles <= C.Most)
	check(`errors {here.errors[1]}`, #here.errors == 0)
	return `{checks - #failed}/{checks} passed, first fall after {math.round(seconds * 10) / 10} s of running with two people, {now.piles} piles after four wild minutes{if #failed > 0 then "\nFAILED: " .. table.concat(failed, " | ") else ""}`
end
