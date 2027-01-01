--!strict
-- HugeService on the pretend server: whoever is swallowed or carried off comes back, a stranger far away cannot knock, somebody leaves
-- in the middle, a stamp and a camera are felt, and the next contract starts clean.
return function(theatre: any, more: any?): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and not table.find(failed, rule) then
			table.insert(failed, rule)
		end
	end
	local base = "src/run/server/"
	local GRABS = { Wormed = true, Vined = true, Inhaled = true }
	local function stage(id: string, place: string): any
		local here = theatre(true)
		local V, CF = here.Vector3, here.CFrame
		local it: any = { here = here, told = {}, hurt = {}, spawned = {}, loot = {}, broken = {}, crushed = 0, noises = {}, dropped = {}, face = {} }
		local state = here.make("Folder", "RunState", here.replicated)
		state:SetAttribute("EndsAt", 3000)
		it.state = state
		local function map(at: any): (number, number)
			return -at.X, at.Z
		end
		here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Contains = function(at)
			return at.Z < 0
		end })
		here.stand(base .. "Floor.luau", { map = map, at = function()
			return 0
		end, up = function()
			return nil
		end })
		here.stand(base .. "Services/CreatureService.luau", { Noise = function() end, Noises = function(after, clock, list)
			for i, noise in it.noises do
				if i > after then
					table.insert(list, { x = noise.x, z = noise.z, loud = noise.loud, at = clock })
				end
			end
			return #it.noises
		end, Facing = function(player)
			local way = it.face[player]
			return if way then way[1] else 0, if way then way[2] else 1
		end, Warm = function()
			return false
		end })
		here.stand(base .. "Services/CurseService.luau", { Drop = function(player)
			it.dropped[player] = true
		end })
		here.stand(base .. "Services/SmashService.luau", { Watch = function() end, Broken = function()
			return it.broken
		end, Stands = function()
			return true
		end, Open = function()
			return true
		end, Covered = function()
			return false
		end, Roof = function() end, Clear = function() end, Breach = function()
			return 0
		end, Crush = function()
			it.crushed += 1
		end })
		here.stand(base .. "Services/StateService.luau", { Tell = function(player, what)
			it.told[player] = it.told[player] or {}
			it.told[player][what] = (it.told[player][what] or 0) + 1
		end })
		here.stand(base .. "Services/StorageService.luau", { Held = function()
			return nil
		end, Lying = function()
			local list = {}
			for key, at in it.loot do
				table.insert(list, { id = key, position = at })
			end
			return list
		end, Float = function(key, at)
			it.loot[key] = at
		end, Return = function(key, at)
			it.loot[key] = at
		end, Kinds = function()
			return { "Stapler" }
		end, Spawn = function(kind, value, at)
			table.insert(it.spawned, { kind = kind, value = value, at = at.Position })
		end })
		here.stand(base .. "Services/StormService.luau", { Flying = function()
			return false
		end, Hurt = function(player, hurts)
			it.hurt[player] = (it.hurt[player] or 0) + hurts
		end })
		local Giant, Strike = here.load(base .. "Services/GiantService.luau"), here.load(base .. "Services/StrikeService.luau")
		it.Giant, it.Strike, it.Huge, it.Curse = Giant, Strike, here.load(base .. "Services/HugeService.luau"), here.load(base .. "Services/CurseService.luau")
		it.Row, it.House = here.load("src/run/shared/Huge.luau"), here.load(base .. "Creatures/Huge/HauntedHouse.luau")
		it.layout = if place == "Backrooms" then here.load(base .. "Backrooms/Maze.luau").of(place) else here.load(base .. "Open/Field.luau").of(place)
		it.plan = it.layout.plan(1)
		function it.load(path: string): any
			return here.load(base .. path)
		end
		-- The red pen wrote it into a contract that goes on.
		function it.again(): any
			Giant.Load(it.now, it.sheet)
			Giant.Open(1000 + here.now)
			it.mind = Giant.Look()
			return it.mind
		end
		function it.join(number: number, name: string, at: any): any
			local player = here.join(number, name, at)
			player.Character.PrimaryPart.Size = V.new(2, 2, 1)
			player.Character:FindFirstChild("Humanoid").HipHeight = 2
			return player
		end
		function it.begin(twists: { string }?): any
			local folder = here.make("Folder", "ContractMap", here.workspace)
			local new = { folder = folder, plan = it.plan, layout = it.layout, open = place ~= "Backrooms", place = function(at)
				return CF.new(-at.X, at.Y, at.Z)
			end }
			it.folder = folder
			Strike.Load(new)
			it.now, it.sheet = new, { monster = { id = id, form = "Outside", scale = 1 }, twists = twists or {}, depth = 1, seed = 5, spec = { target = "Cat" } }
			Giant.Load(new, it.sheet)
			Giant.Open(1000 + here.now)
			it.mind = Giant.Look()
			return it.mind
		end
		Strike.Hit = function(player, hurts, why)
			if it.Huge.Holds(player) then
				return
			end
			it.hurt[player] = (it.hurt[player] or 0) + hurts
			it.told[player] = it.told[player] or {}
			it.told[player][why] = true
			if GRABS[why] then
				it.Curse.Worm(player, why)
			end
		end
		function it.at(player: any, x: number, z: number) -- somebody goes there
			local root = player.Character.PrimaryPart
			if not root.Anchored then
				player.Character:PivotTo(CF.new(-x, 3, z))
			end
		end
		function it.spot(player: any): (number, number)
			return map(player.Character.PrimaryPart.Position)
		end
		function it.step(seconds: number, each: ((number) -> ())?)
			for _ = 1, seconds * 10 do
				here.run(0.1)
				if each then
					each(here.now)
				end
				Giant.Step(1000 + here.now)
				Strike.Step(1000 + here.now)
			end
		end
		it.V = V
		return it
	end
	local function part(it: any): any
		return it.folder:FindFirstChild("Huge")
	end
	local function clean(it: any, player: any, why: string)
		local root = player.Character.PrimaryPart
		check(why .. ": free", not root.Anchored and player:GetAttribute("Swallowed") == nil and player:GetAttribute("HugeOut") == nil and not it.Huge.Holds(player))
		local x, z = it.spot(player)
		check(why .. ": on the ground", root.Position.Y < 8 and root.Position.Y > 0 and z > 0 and math.abs(x) < 200)
	end

	if more then
		more({ stage = stage, check = check, clean = clean, part = part, failed = failed })
		return `{checks} checks, {#failed} failed{if #failed > 0 then "\n" .. table.concat(failed, "\n") else ""}`
	end
	do -- the sandworm
		local it = stage("Sandworm", "Desert")
		local one, two = it.join(1, "One", it.V.new(0, 3, 90)), it.join(2, "Two", it.V.new(0, 3, -10))
		it.begin()
		local taken, longest, since, back, startX, startZ = 0, 0, nil :: number?, 0, 0, 0
		it.step(200, function(now)
			local held = it.Huge.Holds(one)
			if held and not since then
				since, taken = now, taken + 1
				startX, startZ = it.spot(one)
			elseif not held and since then
				longest = math.max(longest, now - since)
				since, back = nil, back + 1
				local x, z = it.spot(one)
				check("far away", (x - startX) ^ 2 + (z - startZ) ^ 2 > 24 ^ 2)
				clean(it, one, "spat out")
			elseif not held then -- stands right where it comes up
				local mind = it.mind
				if mind.mode == "Rise" and mind.until_ - 1000 - now < 0.5 then
					it.at(one, mind.x, mind.z)
				end
			end
		end)
		check("it swallows", taken >= 1 and back >= taken - 1)
		check("not for long", longest < 4)
		check("nothing goes with them", it.dropped[one])
		check("the one in the capsule is left alone", not it.hurt[two])
		-- Somebody leaves while it has them, and the contract ends while it has the other one
		for _, how in { "leave", "end" } do
			local done = false
			it.at(one, 0, 90)
			it.step(150, function(now)
				if not done and it.mind.mode == "Rise" and it.mind.until_ - 1000 - now < 0.5 then
					it.at(one, it.mind.x, it.mind.z)
				end
				if not done and it.Huge.Holds(one) then
					done = true
					if how == "end" then
						it.Giant.Unload()
						clean(it, one, "the contract ends in the belly")
					end
				end
				if done and how == "leave" and it.Huge.Holds(one) then
					it.here.quit(one)
				end
			end)
			check(how .. " happened", done)
			check(how .. ": nobody is held", not it.Huge.Holds(one))
			if how == "leave" then
				one = it.join(3, "Three", it.V.new(0, 3, 90)) -- and somebody comes late
			end
		end
		check("the body is gone", part(it) == nil or part(it).Parent == nil)
		it.folder:Destroy()
		local mind = it.begin({ "Double" })
		check("the next contract starts from nothing", mind.bursts == 0 and mind.fooled == 0 and mind.mode == "Deep" and #it.noises == 0)
		it.step(60)
		local count = 0
		for _, item in it.folder:GetChildren() do
			count += if item.Name == "Huge" then 1 else 0
		end
		check("two of them", count == 2)
		it.state:SetAttribute("EndsAt", 1000 + it.here.now + 8)
		it.Curse.Worm(one)
		check("nobody is taken along just before the doors shut", not it.Huge.Holds(one))
		check("no errors with the worm", #it.here.errors == 0)
	end

	do -- the cyclops
		local it = stage("Cyclops", "Desert")
		local one = it.join(1, "One", it.V.new(0, 3, 90))
		it.begin()
		it.state:SetAttribute("EndsAt", 2000)
		local blind, thrown = 0, 0
		it.step(60, function()
			local body = part(it)
			check("two feet", body == nil or (body:GetAttribute("FootL") and body:GetAttribute("FootR")))
		end)
		check("it is there", part(it) and part(it):GetAttribute("Look"))
		local function before(far: number) -- to a spot it looks at
			local mind = it.mind
			it.at(one, mind.x + math.sin(mind.gaze) * far, mind.z + math.cos(mind.gaze) * far)
			local x, z = it.spot(one)
			it.face[one] = { mind.x - x, mind.z - z }
		end
		one:SetAttribute("TorchOff", false)
		it.step(30, function()
			if it.mind.mode ~= "Blind" then
				before(50)
			end
			blind += if it.mind.mode == "Blind" then 1 else 0
		end)
		check("a torch dazzles it", blind > 20 and it.mind.dazzled >= 1 and it.told[one].Dazzled)
		one:SetAttribute("TorchOff", true)
		it.step(40)
		local had = it.mind.dazzled
		for _ = 1, 50 do
			before(40)
			it.step(0.1)
			local x, z = it.spot(one)
			if it.Huge.Flash(it.V.new(-x, 3, z), it.V.new(-(it.mind.x - x), 0, it.mind.z - z)) then
				break
			end
		end
		check("a camera does too", it.mind.dazzled == had + 1)
		it.step(1)
		local trophies = 0
		for _, item in it.spawned do
			trophies += if item.kind == "TrophyCyclops" then 1 else 0
			check("a trophy is worth something", item.value >= 1)
		end
		check("one trophy", trophies == 1)
		it.step(25)
		it.step(60, function()
			if it.mind.mode == "Walk" or it.mind.mode == "Rest" then
				before(60)
			end
			for _, item in it.folder:GetChildren() do
				if item:GetAttribute("Kind") == "Boulder" then
					thrown += 1
					check("a boulder says what it is and where from", item:GetAttribute("Holds") and item:GetAttribute("From"))
				end
			end
		end)
		check("it throws", thrown > 0)
		local felt = false
		it.step(30, function()
			if not felt and it.mind.mode == "Walk" then
				felt = it.Giant.Flinch(it.mind.x, it.mind.z, 14, 2)
			end
		end)
		check("it feels a stamp", felt and part(it):GetAttribute("Flinch"))
		it.Giant.Unload()
		check("no errors with the cyclops", #it.here.errors == 0)
	end

	for _, place in { "Desert", "Backrooms" } do -- the house
		local it = stage("HauntedHouse", place)
		local one, two = it.join(1, "One", it.V.new(0, 3, 24)), it.join(2, "Two", it.V.new(4, 3, 24))
		it.begin()
		it.state:SetAttribute("EndsAt", 3000)
		local function enter(player: any)
			local mind = it.mind
			if mind.side then
				it.at(player, mind.side.x + mind.side.outX * 4, mind.side.z + mind.side.outZ * 4)
			else
				it.at(player, mind.x + 2, mind.z + 2)
			end
		end
		local function bell(): any
			for _, item in part(it):GetDescendants() do
				if item.ClassName == "ProximityPrompt" then
					return item
				end
			end
			return nil
		end
		local rides, since, longest = 0, nil :: number?, 0
		it.step(70, function(now)
			if it.mind.mode == "Still" and not it.Huge.Holds(one) and rides == 0 then
				enter(one)
				if place == "Desert" and not it.loot.Mug then
					it.loot.Mug = one.Character.PrimaryPart.Position - it.V.new(0, 2, 0)
				end
			end
			if it.Huge.Holds(one) and not since then
				since = now
			elseif since and not it.Huge.Holds(one) then
				longest, since, rides = math.max(longest, now - since), nil, rides + 1
				clean(it, one, place .. ": thrown out")
				it.at(one, 0, 24)
			end
		end)
		check(place .. ": it takes them for a ride", rides >= 1 and it.told[one].HouseTaken and it.told[one].HouseOut)
		check(`{place}: a short one, {longest} s`, longest < 16)
		check(place .. ": only whoever was inside", not (it.told[two] and it.told[two].HouseTaken))
		if place == "Desert" then
			check("what lay inside comes out again", it.loot.Mug.Y < 3 and it.hurt[one])
		end
		local function wait(mode: string, seconds: number): boolean
			local seen = false
			it.step(seconds, function()
				seen = seen or it.mind.mode == mode
			end)
			return seen
		end
		for _ = 1, 80 do
			if it.mind.mode == "Still" then
				break
			end
			it.step(1)
		end
		check(place .. ": it sits down again", it.mind.mode == "Still")
		if place == "Desert" then
			check("walls while it sits", it.folder:FindFirstChild("HugeHouse"))
		end
		local prompt = bell()
		check(place .. ": a door to knock at", prompt and prompt.Enabled)
		it.at(two, 0, 24)
		for _ = 1, 4 do
			prompt.Triggered:Fire(two)
			it.step(0.4)
		end
		check(place .. ": nobody knocks from the other end of the map", it.mind.mode ~= "Sleep" and it.mind.knocks == 0)
		if it.mind.mode == "Still" then
			local door = it.House.door(it.mind)
			it.at(one, door.x, door.z)
			prompt.Triggered:Fire(one)
			prompt.Triggered:Fire(one)
			check(place .. ": not twice at once", it.mind.knocks == 1)
			it.step(0.4)
			prompt.Triggered:Fire(one)
			it.step(0.4)
			prompt.Triggered:Fire(one)
			check(place .. ": three knocks and it sleeps", it.mind.mode == "Sleep")
			it.step(0.3)
			check(place .. ": loot and a trophy", #it.spawned == 3 and it.told[one].HouseSleeps)
			check(place .. ": no knocking while it sleeps", not prompt.Enabled)
		end
		it.step(45)
		check(place .. ": it wakes up", it.mind.mode ~= "Sleep")
		check(place .. ": loot only once", #it.spawned == 3)
		-- The end, with somebody inside
		local caught = false
		for _ = 1, 1500 do
			if it.mind.mode == "Still" then
				enter(one)
			end
			it.step(0.1)
			if it.Huge.Holds(one) then
				caught = true
				break
			end
		end
		check(place .. ": caught again", caught)
		it.Giant.Unload()
		clean(it, one, place .. ": the contract ends on the way")
		check(place .. ": the walls are gone", it.folder:FindFirstChild("HugeHouse") == nil)
		check(place .. ": a second one", it.begin().slept == 0 and wait("Still", 40))
		it.Giant.Unload()
		check(place .. ": no errors", #it.here.errors == 0)
		if #it.here.errors > 0 then
			table.insert(failed, it.here.errors[1])
		end
	end
	-- The bodies: every joint hangs on one that is placed before it, and has blocks for a place without the models.
	do
		local here = theatre(true)
		here.services.MaterialService, here.services.Debris, here.services.Lighting = here.make("MaterialService"), here.make("Debris"), here.make("Lighting", "Lighting")
		local Art, Kinds = here.load("src/run/client/HugeArt.luau"), here.load("src/run/shared/HugeBodies.luau")
		for _, kind in { "Sandworm", "Cyclops", "HauntedHouse" } do
			local rig = Art.build(kind, 1)
			local seen = {}
			for _, name in Kinds[kind].order do
				local joint = rig.joints[name]
				check(`{kind}: {name} has a body`, joint and #joint.pieces > 0)
				check(`{kind}: {name} comes after the one it hangs on`, joint and (joint.parent == nil or seen[joint.parent]))
				seen[name] = true
			end
		end
		check("five petals, like in the picture", Kinds.Sandworm.joints.Petal5 and not Kinds.Sandworm.joints.Petal6)
	end
	return `{checks} checks, {#failed} failed{if #failed > 0 then "\n" .. table.concat(failed, "\n") else ""}`
end
