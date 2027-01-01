--!strict
-- Side jobs, tools against trouble, locks and trouble as the server runs them, on the real maps of every place, with one to four pretend
-- players. Also that the code asks for every model of scripts/blender/depth by its name and in its size.
return function(of: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and not table.find(failed, rule) then
			table.insert(failed, rule)
		end
	end
	local Workload, RunConfig, Tools, Grid = of.Workload, of.RunConfig, of.Tools, of.Grid
	local SERVICES = "src/run/server/Services/"

	-- What the models are called and how large they are, straight from the list they were built from
	local sizes: { [string]: { number } } = {}
	local total = 0
	for line in string.gmatch(string.match(of.rows, 'ROWS = """(.-)"""') :: string, "[^\r\n]+") do
		local words = string.split(line, " ")
		sizes[words[1]] = if words[3] == "T" then { 1.1, 0.85, 1.45 } elseif words[3] == "." then { 1.2, 1.6, 1.2 } else { tonumber(words[3]), tonumber(words[4]), tonumber(words[5]) } :: any
		total += 1
	end
	check("77 models", total == 77)
	local function same(a: any, b: { number }): boolean
		return math.abs(a.X - b[1]) < 0.01 and math.abs(a.Y - b[2]) < 0.01 and math.abs(a.Z - b[3]) < 0.01
	end

	-- A pretend server. with: the finished models are there.
	local function open(studio: boolean, with: boolean): any
		local here = of.theatre(studio)
		local V, CF = here.Vector3, here.CFrame
		if with then
			local folder = here.make("Folder", "DepthPieces", here.replicated)
			for name, size in sizes do
				local model = here.make("Model", name, folder)
				model.CFrame = CF.new(0, size[2] / 2, 0)
				local function part(kind: string, at: any, large: any)
					local item = here.make("Part", kind, model)
					item.CFrame, item.Size = CF.new(0, size[2] / 2, 0) * CF.new(at), large
				end
				part("Body", V.new(0, 0, 0), V.new(size[1], size[2], size[3]))
				part(if name == "TargetCrate" then "Glow_red" else "Trim", V.new(size[1] / 2 - 0.1, size[2] / 2 - 0.1, size[3] / 2 - 0.02), V.new(0.2, 0.2, 0.04))
				if name == "TargetCrate" then
					part("Glow_yellow", V.new(0, 2, 2), V.new(0.2, 0.2, 0.2))
					part("Glow_mint", V.new(1, 2, 2), V.new(0.2, 0.2, 0.2))
				end
			end
		end
		local world: any = {
			here = here, state = {}, told = {}, noises = {}, brought = {}, walls = 0, items = {}, used = {}, asked = {}, released = 0, tripped = 0,
			hunter = nil, run = { phase = "Travel", pot = 0 },
		}
		local origin = CF.new(0, 20, 0)
		local function inside(at: any): boolean
			return math.abs(at.X) < 11 and math.abs(at.Z) < 7
		end
		here.stand(SERVICES .. "CapsuleService.luau", { Origin = origin, Threshold = CF.new(0, 0, 0), Contains = inside })
		local Creatures: any = { Trouble = 0, Map = function(at: any)
			return -at.X, at.Z
		end, Noise = function(_, _, loud: number)
			table.insert(world.noises, loud)
		end }
		for name, act in {
			First = function()
				return world.hunter
			end,
			Subjects = function()
				return if world.hunter then { world.hunter } else {}
			end,
			Hunters = function()
				return if world.hunter then { world.hunter.mind } else {}
			end,
			Closest = function()
				return world.hunter and world.hunter.mind
			end,
			Chased = function()
				return true
			end,
			Bring = function(want: any)
				table.insert(world.brought, want.id)
			end,
			Trip = function()
				world.tripped += 1
				return true
			end,
			Apply = function(_, _, cause: string)
				table.insert(world.used, cause)
			end,
			Reroute = function() end, Confine = function() end, Release = function() end,
		} :: { [string]: any } do
			Creatures[name] = act
		end
		world.Creatures = Creatures
		here.stand(SERVICES .. "CreatureService.luau", Creatures)
		here.stand(SERVICES .. "SmashService.luau", { Wall = function(_, closed: boolean)
			world.walls += if closed then 1 else -1
		end })
		here.stand(SERVICES .. "RackService.luau", { Use = function()
			table.insert(world.used, "Kit")
		end })
		here.stand("src/run/server/Tally.luau", { add = function() end, jobs = function() end })
		here.stand("src/common/server/Perks.luau", { use = function(player: any)
			player:SetAttribute("BagSpareTool", nil)
			return true
		end })
		local State = { Set = function(name: string, value: any)
			world.state[name] = value
		end, SetTable = function(name: string, value: any)
			world.state[name] = value
		end, Tell = function(_, why: string)
			table.insert(world.told, why)
		end }
		here.stand(SERVICES .. "StateService.luau", State)
		-- One pocket for everybody is enough in here
		local Storage: any = {}
		function Storage.Depth(ctx: any)
			world.ctx = ctx
			if ctx then
				ctx.old = {}
			end
		end
		function Storage.Ledger()
			return { items = world.items }
		end
		function Storage.Held(player: any)
			for _, item in world.items do
				if item.place == "Hand" and item.owner == player.UserId then
					return item
				end
			end
			return nil
		end
		function Storage.Free(player: any)
			return Storage.Held(player) == nil
		end
		local number = 0
		function Storage.Give(player: any, kind: string)
			if Storage.Held(player) then
				return nil
			end
			number += 1
			table.insert(world.items, { id = number, kind = kind, value = 0, place = "Hand", owner = player.UserId, slot = 1 })
			return number
		end
		function Storage.Discard(item: any)
			table.remove(world.items, table.find(world.items, item) :: number)
		end
		function Storage.ReleaseTools(player: any)
			local item = Storage.Held(player)
			if item then
				item.place = "World"
			end
		end
		function Storage.Steal(player: any)
			local item = Storage.Held(player)
			item.place = "Scale"
			return item.id
		end
		function Storage.Spawn(kind: string, value: number)
			number += 1
			local item = { id = number, kind = kind, value = value, place = "World" }
			table.insert(world.items, item)
			return item, here.make("Part", kind)
		end
		function Storage.Return() end
		function Storage.Step() end
		here.stand(SERVICES .. "StorageService.luau", Storage)
		world.Storage = Storage
		local Pieces = here.load("src/run/shared/DepthPieces.luau")
		local make = Pieces.make
		Pieces.make = function(name: string, size: any, ...: any)
			world.asked[name] = size
			return make(name, size, ...)
		end
		world.Pieces = Pieces
		world.Depth = here.load(SERVICES .. "DepthService.luau")
		world.World = here.load(SERVICES .. "DepthWorld.luau")
		world.Depth.Bind(function(player: any)
			return player.Parent ~= nil
		end, function()
			return world.run
		end, function()
			return true
		end)
		return world
	end

	local plans: { [string]: any } = {}
	local function load(world: any, place: string, seed: number, hard: number, extra: { [string]: any }?): any
		local here = world.here
		local CF = here.CFrame
		local key = `{place} {seed}`
		local layout = of.layout(place)
		plans[key] = plans[key] or layout.plan(seed)
		local plan = plans[key]
		local folder = here.make("Folder", "ContractMap", here.workspace)
		for i = 1, 40 do -- lamps
			local lamp = here.make("Part", "Lamp", folder)
			lamp.CFrame = CF.new(i * 20 - 400, 16, 120)
			here.make("PointLight", "PointLight", lamp).Enabled = true
		end
		local map = { layout = layout, plan = plan, loot = {}, calm = true, folder = folder, place = function(at: any)
			return CF.new(-at.X, at.Y, at.Z)
		end }
		local sheet: any = {
			seed = seed, depth = 1, hard = hard, pay = 40, seconds = 200, twists = {}, company = {}, task = "Collect",
			spec = { location = place, target = "Chicken" }, monster = { id = "Bear", form = "Whole", scale = 1 },
		}
		for name, value in extra or {} do
			sheet[name] = value
		end
		local function animal(name: string): any
			local model = here.make("Model", name, folder)
			model.CFrame = CF.new(0, 3, 300)
			return model
		end
		world.hunter = { name = sheet.monster.id, model = animal(sheet.monster.id), mind = { x = 0, z = 300, mode = "Chase", target = 1 } }
		local bird = animal("Chicken")
		local prompt = here.make("ProximityPrompt", "Catch", bird)
		world.run.phase, world.taken = "Travel", {}
		for i = 1, math.min(8, #plan.loot) do
			table.insert(world.taken, { x = plan.loot[i].x, z = plan.loot[i].z })
		end
		world.sheet, world.map, world.bird, world.prompt, world.before = sheet, map, bird, prompt, world.released
		world.Depth.Plan(map, sheet)
		world.Depth.Build(bird, prompt, function()
			world.released += 1
		end, world.taken)
		return world.ctx
	end
	local function start(world: any)
		world.run.phase = "Contract"
		world.from = world.here.workspace:GetServerTimeNow()
		world.Depth.Open(world.from, world.from + world.sheet.seconds)
	end
	local function step(world: any, seconds: number, caught: boolean?)
		for _ = 1, math.ceil(seconds * 2) do
			world.here.now += 0.5
			world.Depth.Step(world.here.workspace:GetServerTimeNow(), caught == true, world.bird)
		end
	end
	local function finish(world: any, won: boolean): number
		world.Depth.Finish(won, world.here.players:GetPlayers(), world.here.workspace:GetServerTimeNow())
		world.run.phase = "Vote"
		local pay = world.Depth.Settle(40)
		world.Depth.Reset()
		world.map.folder:Destroy()
		return pay
	end
	local function press(world: any, player: any, prompt: any) -- walks there and holds the button as long as it takes
		local at = prompt.Parent.CFrame.Position
		player.Character:PivotTo(world.here.CFrame.new(at.X, at.Y, at.Z + 2))
		world.here.now += 0.5
		prompt.PromptButtonHoldBegan:Fire(player)
		world.here.now += prompt.HoldDuration or 0
		prompt.PromptButtonHoldEnded:Fire(player)
		prompt.Triggered:Fire(player)
		return true
	end
	local function find(world: any, name: string): { any }
		local list = {}
		for _, part in world.map.folder:GetChildren() do
			if part.Name == name then
				table.insert(list, part)
			end
		end
		return list
	end
	local function button(part: any, action: string?): any
		for _, one in part:GetChildren() do
			if one.ClassName == "ProximityPrompt" and (not action or one.ActionText == action) then
				return one
			end
		end
		return nil
	end
	local function row(world: any, id: string): any
		for _, one in world.state.SmallPrint or {} do
			if one.id == id then
				return one
			end
		end
		return nil
	end

	-- Numbers: never more than the level allows, and more the harder it is
	local means = {}
	for index, level in { 2, 5, 7.5, 9.5 } do
		local jobs, troubles, locks = 0, 0, 0
		for seed = 1, 2000 do
			local load = Workload.plan(level, seed)
			local all = Workload.Rows[index]
			check("never more than the table", load.jobs <= #all.jobs and load.troubles <= #all.troubles and load.cabinets == all.cabinets)
			check("an easy contract stays easy", index > 1 or (load.jobs <= 1 and load.troubles <= 1 and not load.lock))
			jobs, troubles, locks = jobs + load.jobs, troubles + load.troubles, locks + (if load.lock then 1 else 0)
			local can = { Hurry = true, Dark = true, Help = true, Beacon = true }
			local picks = Workload.pick(level, seed, load.troubles, can)
			check("as many troubles as planned", #picks == math.min(load.troubles, if index == 1 then 2 elseif index == 2 then 3 else 4))
			check("no beeper in an easy one", index > 2 or not table.find(picks, "Beacon"))
			check("no second monster in an easy one", index > 1 or not table.find(picks, "Help"))
			check("only what can happen", not table.find(picks, "Shutter"))
		end
		table.insert(means, { jobs, troubles, locks })
	end
	for i = 2, 4 do
		for what = 1, 3 do
			check("more with every level", means[i][what] > means[i - 1][what])
		end
	end
	for count = 1, 4 do
		check("all of them strike in the end", Workload.struck(count, 4) == count and Workload.struck(count, 0) == 0)
	end
	check("deeper counts as harder", Workload.row(Workload.level(3.4, 1)) == 1 and Workload.row(Workload.level(3.4, 3)) == 2 and Workload.row(Workload.level(nil, 1)) == 2)

	-- Every tool and trophy has its own model in its own size
	local Loot = RunConfig.Loot
	for _, name in Tools.Order do
		local model = if name == "Jam" then "ToolNet" else `Tool{name}`
		check(`{name} has the size of its model`, name == "Flash" or sizes[model] and same(Loot[`Tool{name}`].size, sizes[model]))
		check(`{name} is in no rack`, not table.find({ "Camera", "Net" }, name))
	end
	for name in of.Nerve.List do
		if of.Unfinished and table.find(of.Unfinished.Monster, name) and not sizes[`Trophy{name}`] then
			check(`{name} at least has a stand-in trophy`, Loot[`Trophy{name}`]) -- its model comes with the monster's
			continue
		end
		check(`trophy of {name}`, sizes[`Trophy{name}`] and same(Loot[`Trophy{name}`].size, sizes[`Trophy{name}`]))
	end

	-- The models themselves: names, lamps, stretching and turning
	do
		local world = open(true, true)
		local here, Pieces = world.here, world.Pieces
		local V, gold = here.Vector3, Loot.ToolJam.color
		local jam = Pieces.make("ToolJam", Loot.ToolJam.size, gold)
		check("the paper jam shows its model", jam.Transparency == 1 and jam:FindFirstChild("ToolNet") ~= nil)
		local pieces = here.make("Folder", "LootPieces", here.replicated)
		for _, name in { "ToolNet", "ToolCamera" } do
			local part = here.make("Part", name, pieces)
			part.Size, part.CFrame = V.new(1, 2, 3), here.CFrame.new(0, 0, 0)
			part:SetAttribute("Surface", "Body")
		end
		local Art = here.load("src/run/shared/LootArt.luau")
		check("butterfly net and paper jam are two things", Art.make("ToolNet").Size.Y == 2 and Art.make("ToolJam").Transparency == 1)
		check("the evidence camera is the camera", Art.ready("ToolFlash") and Art.size("ToolFlash").Z == 3 and Art.ready("ToolJam") and not Art.ready("ToolNothing"))
		local function body(part: any): any
			for _, one in part:GetDescendants() do
				if one.Name == "Body" then
					return one
				end
			end
			return nil
		end
		local wide, long = Pieces.make("Shutter", V.new(6, 10, 1), gold), Pieces.make("Shutter", V.new(1, 10, 16), gold)
		check("the shutter is as wide as its door", same(body(wide).Size, { 6, 10, 1 }) and math.abs(body(wide).CFrame.LookVector.Z) > 0.99)
		check("and turned with it", same(body(long).Size, { 16, 10, 1 }) and math.abs(body(long).CFrame.LookVector.X) > 0.99)
		for _, door in { wide, long } do
			local trim = nil
			for _, one in door:GetDescendants() do
				if one.Name == "Trim" then
					trim = one
				end
			end
			local at = trim.CFrame.Position
			check("its parts stay on it", math.abs(at.X) < door.Size.X / 2 and math.abs(at.Y) < 5 and math.abs(at.Z) < door.Size.Z / 2 and math.max(math.abs(at.X), math.abs(at.Z)) > math.max(door.Size.X, door.Size.Z) / 2 - 0.3)
			check("only the root is solid", body(door).CanCollide == false and trim.CanCollide == false)
		end
		for _, crate in { Pieces.make("TargetCrate", V.new(5, 5, 5), gold) } do
			for _, on in { "red", "yellow", "mint" } do
				Pieces.light(crate, on)
				for _, one in crate:GetDescendants() do
					local lamp = string.match(one.Name, "^Glow_(.+)")
					if lamp then
						check("one lamp on, the others dark", (one.Material.Name == "Neon") == (lamp == on) and (one.Color.R + one.Color.G + one.Color.B > 0.9) == (lamp == on))
					end
				end
			end
		end
		local plain = open(true, false).Pieces
		local box = plain.make("TargetCrate", V.new(5, 5, 5), gold)
		plain.light(box, "mint")
		check("the stand-in changes colour", box.Color.G > box.Color.R and box.Transparency ~= 1)
	end

	-- The switch
	do
		local world = open(true, true)
		world.here.join(1, "Ann")
		check("on for everybody", load(world, "School", 3, 9) ~= nil and world.released == 1)
		start(world)
		finish(world, true)
		world.here.workspace:SetAttribute("DevDepth", "Off")
		check("Studio can switch it off", load(world, "School", 3, 9) == nil and world.released == 2 and world.state.SmallPrint == nil and world.state.Trouble == nil)
		start(world)
		step(world, 20)
		check("and then it does nothing", finish(world, true) == 0)
		world.here.workspace:SetAttribute("DevDepth", nil)
		check("nothing when a map needed four tries", load(world, "School", 3, 9, { bare = true }) == nil)
		world.Depth.Reset()
		local live = open(false, false)
		live.here.join(1, "Ann")
		check("players never see plain boxes", load(live, "School", 3, 9) == nil)
		live = open(false, true)
		live.here.join(1, "Ann")
		live.here.workspace:SetAttribute("DevDepth", "Off")
		check("and a Dev attribute means nothing to them", load(live, "School", 3, 9) ~= nil)
		check("no errors with the switch", #world.here.errors == 0 and #live.here.errors == 0)
	end

	-- All places, one to four players, easy to brutal, twice each on the same server
	local maps, jobsSeen, troublesSeen, shutters = 0, {} :: { [string]: boolean }, 0, 0
	local crowd = open(true, true)
	local stood, leaned = 0, 0
	local people = {}
	local places = {}
	for place in of.Places.Floors do
		table.insert(places, place)
	end
	table.sort(places)
	for i, place in places do
		while #people < (i - 1) % 4 + 1 do
			table.insert(people, crowd.here.join(#people + 1, `P{#people + 1}`))
		end
		while #people > (i - 1) % 4 + 1 do
			crowd.here.quit(table.remove(people))
		end
		for turn, hard in { 2, 9.5 } do
			table.clear(crowd.asked)
			table.clear(crowd.items)
			local ctx = load(crowd, place, 40 + i, hard, { task = if turn == 1 then "Collect" else "Catch" })
			if not ctx then
				check(`{place} has side jobs`, false)
				continue
			end
			maps += 1
			local list = crowd.state.SmallPrint or {}
			check(`{place}: how many`, #list <= (if turn == 1 then 1 else 3) and #ctx.troubles <= (if turn == 1 then 1 else 4) and (turn == 1 or #list == 3))
			check(`{place}: the lock only when it is caught`, turn == 2 or ctx.lock == nil)
			for _, one in list do
				jobsSeen[one.id] = true
				check("no job that is the task", turn == 2 or one.id ~= "Inventory")
			end
			for _, part in ctx.parts do
				local at = part.CFrame.Position
				local x, z = -at.X, at.Z
				if (math.abs(at.X) > 12 or at.Z > 8) and part.Name ~= "HunterCard" then -- the card hangs on the pretend hunter, who stands at the same spot on every map, in a shelf or not
					check(`{place}: {part.Name} can be reached`, Grid.nearest(ctx.sites.floor, x, z) ~= nil and x * x + z * z > ctx.sites.safe ^ 2)
					for _, other in if part.Name == "TargetCrate" or part:GetAttribute("MainJob") then {} else crowd.taken do
						check(`{place}: {part.Name} keeps away from the task`, (other.x - x) ^ 2 + (other.z - z) ^ 2 >= 24)
					end
					if part.Name == "ToolCabinet" or part.Name == "Machine" or part.Name == "Generator" or part.Name == "Safe" then -- its front is free
						local look = part.CFrame.LookVector
						local function solid(far: number): boolean
							return Grid.solid(ctx.original, x + look.X * far, z - look.Z * far)
						end
						stood += 1
						leaned += if solid(-part.Size.Z / 2 - 1.5) or solid(-part.Size.Z / 2 - 0.5) then 1 else 0
						check(`{place}: {part.Name} shows its front`, not solid(part.Size.Z / 2 + 1.5))
					end
				end
			end
			start(crowd)
			for _, player in people do -- nobody in a doorway, or the shutter waits
				player.Character:PivotTo(crowd.here.CFrame.new(0, 3, 0))
			end
			step(crowd, crowd.sheet.seconds - 10)
			check(`{place}: every trouble came`, crowd.state.Trouble == (if #ctx.troubles > 0 then #ctx.troubles else nil))
			troublesSeen += #ctx.troubles
			for _, door in find(crowd, "Shutter") do
				shutters += 1
				check(`{place}: the shutter blocks`, door.CanCollide and crowd.walls == 1 and math.min(door.Size.X, door.Size.Z) == 1)
				press(crowd, people[1], button(door, "Override"))
				check(`{place}: and opens again`, crowd.walls == 0 and door.Parent == nil and ctx.sites.floor == ctx.original)
			end
			for name, size in crowd.asked do
				local built = crowd.Pieces.Built[name]
				local real = sizes[if name == "ToolJam" then "ToolNet" else name]
				check(`{name} is a model that exists`, real)
				check(`{name} is asked for in its size`, real and (same(size, real) or built ~= nil and same(built, real)))
			end
			local parts = table.clone(ctx.parts)
			finish(crowd, turn == 1)
			for _, part in parts do
				check(`{place}: {part.Name} is cleared away`, part.Parent == nil)
			end
			check(`{place}: nothing is left`, crowd.state.SmallPrint == nil and crowd.state.Trouble == nil and crowd.state.TroubleMost == nil and crowd.state.Lock == nil and crowd.Creatures.Alert == nil and crowd.Creatures.Trouble == 0)
			for _, item in crowd.items do
				check("no tool is left", string.sub(item.kind, 1, 4) ~= "Tool" or item.place == "Scale")
			end
			crowd.walls = 0
		end
	end
	check("no errors in any place", #crowd.here.errors == 0)
	check(`most things stand against a wall: {leaned} of {stood}`, leaned > stood * 0.6)
	check("shutters come down somewhere", shutters > 0)

	-- The jobs played through
	local world = open(true, true)
	local here = world.here
	local ann, ben = here.join(1, "Ann"), here.join(2, "Ben")
	local function dev(name: string, value: string?)
		here.workspace:SetAttribute("Dev" .. name, value)
	end
	dev("Lock", "Off")
	dev("Trouble", "Off")
	local function job(id: string, place: string?): any
		dev("Jobs", id)
		local ctx = load(world, place or "School", 7, 2, { task = "Catch" })
		check(`{id} is on the small print`, row(world, id))
		start(world)
		return ctx
	end
	for id, thing in { Delivery = "Flagpole", Inventory = "CompanyDuck", Maintenance = "Machine" } do
		job(id)
		local all = find(world, thing)
		check(`{id}: as many as it says`, #all == row(world, id).need)
		local nose = here.load(SERVICES .. "JobService.luau").Nearest
		check(`{id}: the nosy compass finds it`, nose(all[1].Position) == all[1].Position and nose(all[1].Position + here.Vector3.new(0, 5000, 0)) == nil)
		button(all[1]).Triggered:Fire(ben) -- from the other end of the map
		check(`{id}: not from far away`, row(world, id).have == 0)
		for _, part in all do
			press(world, ann, button(part))
		end
		check(`{id}: done, and the nosy compass is quiet`, nose(here.Vector3.new(0, 0, 60)) == nil)
		check(`{id} done`, row(world, id).have == row(world, id).need and (id ~= "Delivery" or #find(world, "Flag") == 1))
		check(`{id} is paid`, finish(world, true) >= 4)
	end
	job("Inventory")
	check("half a job pays nothing", finish(world, true) == 0)
	job("Delivery")
	press(world, ann, button(find(world, "Flagpole")[1]))
	check("a lost contract pays nothing", finish(world, false) == 0)

	local ctx = job("Safe")
	local code = of.node("src/run/server").SmallPrint
	local digits = here.load(code.path).code(ctx.sheet.seed + 29, row(world, "Safe").need)
	local safe = find(world, "Safe")[1]
	check("as many signs as digits", #find(world, "CodeSign") == #digits)
	press(world, ann, button(safe, tostring(digits[1] % 3 + 1)))
	check("a wrong number is heard", world.told[#world.told] == "WrongCode" and row(world, "Safe").have == 0)
	for _, digit in digits do
		press(world, ann, button(safe, tostring(digit)))
	end
	check("the safe opens", row(world, "Safe").have == #digits and safe.Parent == nil and #find(world, "CodeSign") == 0)
	finish(world, true)

	job("Fragile")
	press(world, ann, button(find(world, "Fragile")[1]))
	check("the parcel is carried", world.ctx.parcel == ann)
	press(world, ben, button(find(world, "ParcelDesk")[1]))
	check("only by whoever has it", row(world, "Fragile").have == 0)
	press(world, ann, button(find(world, "ParcelDesk")[1]))
	check("and delivered", row(world, "Fragile").have == 1)
	finish(world, true)
	job("Fragile")
	press(world, ben, button(find(world, "Fragile")[1]))
	world.Depth.Remove(ben, false)
	here.quit(ben)
	check("a carrier who leaves breaks it", row(world, "Fragile").failed)
	check("the rest goes on", finish(world, true) == 0 and #here.errors == 0)
	ben = here.join(2, "Ben")

	job("Feeding")
	press(world, ann, button(find(world, "Snack")[1]))
	world.hunter.mind.x, world.hunter.mind.z = -ann.Character:GetPivot().Position.X, ann.Character:GetPivot().Position.Z
	step(world, 1)
	check("the hunter is fed", row(world, "Feeding").have == 1 and world.tripped == 1)
	finish(world, true)

	for _, place in { "School", "Mansion", "Desert" } do -- one floor, several, and open ground
		ctx = job("Intern", place)
		world.hunter.mind.x, world.hunter.mind.z = 900, 900
		local intern = find(world, "Intern")[1]
		press(world, ann, button(intern))
		ann.Character:PivotTo(here.CFrame.new(0, 3, 2))
		local far = 0
		for _ = 1, 1200 do
			local before = intern.CFrame.Position
			step(world, 0.5)
			far = math.max(far, (intern.CFrame.Position - before).Magnitude)
			if row(world, "Intern").have == 1 then
				break
			end
			check(`{place}: the intern stays on the floor`, Grid.nearest(ctx.sites.floor, -intern.CFrame.Position.X, intern.CFrame.Position.Z))
		end
		check(`{place}: the intern comes home`, row(world, "Intern").have == 1 and intern.Parent == nil)
		finish(world, true)
	end

	-- The evidence camera lies in a cabinet, and the picture needs somebody who is chased
	job("Evidence")
	local cabinet = nil
	for _, part in find(world, "ToolCabinet") do
		cabinet = if button(part).ObjectText == Tools.List.Flash.name then part else cabinet
	end
	check("the camera is in a cabinet", cabinet)
	if cabinet then
		press(world, ann, button(cabinet))
		local item = world.Storage.Held(ann)
		check("and then in the pocket", item and item.kind == "ToolFlash" and not cabinet:FindFirstChildOfClass("ProximityPrompt") and cabinet.Parent ~= nil)
		local at = ann.Character:GetPivot().Position
		world.hunter.model.CFrame = here.CFrame.lookAt(at + here.Vector3.new(0, 0, 10), at)
		world.hunter.mind.x, world.hunter.mind.z, world.hunter.mind.target = -at.X, at.Z + 10, 1
		world.Depth.Use(ben, item.id, 0)
		world.Depth.Use(ann, item.id, 0 / 0)
		world.Depth.Use(ann, 99, 0)
		check("nobody uses what is not theirs, or nonsense", #world.used == 0)
		world.Depth.Use(ann, item.id, 0)
		check("the picture counts", row(world, "Evidence").have == 1 and world.used[#world.used] == "Flash")
		local uses = #world.used
		world.Depth.Use(ann, item.id, 0)
		check("not twice at once", #world.used == uses)
		step(world, 0.5)
		check("the button knows it", ann:GetAttribute("ToolReady") ~= nil)
		ben:SetAttribute("Kit", "Camera")
		ben:SetAttribute("ToolReady", 5)
		step(world, 0.5)
		check("what was borrowed keeps its button", ben:GetAttribute("ToolReady") == 5)
		ben:SetAttribute("Kit", nil)
		world.Depth.Use(ben, "Kit", 0)
		check("the rack answers for itself", world.used[#world.used] == "Kit")
	end
	finish(world, true)
	check("its tool is gone afterwards", world.Storage.Held(ann) == nil)

	-- The machine in the capsule, and the spare tool from the shop
	dev("Jobs", "Off")
	load(world, "School", 7, 2)
	local machine = find(world, "Vending")[1]
	press(world, ann, button(machine, "Buy"))
	check("no money, no tool", world.Storage.Held(ann) == nil and world.told[#world.told] == "ToolShort")
	world.run.pot = 30
	press(world, ann, button(machine, "Buy"))
	check("a tool for a few coins", world.Storage.Held(ann) ~= nil and world.run.pot < 30)
	ann:SetAttribute("BagSpareTool", 1)
	ben:SetAttribute("BagSpareTool", 1)
	start(world)
	check("a spare tool needs a free pocket", ann:GetAttribute("BagSpareTool") == 1 and ben:GetAttribute("BagSpareTool") == nil and world.Storage.Held(ben) ~= nil)
	check("the machine closes with the doors", machine.Parent == nil)
	ann:SetAttribute("BagSpareTool", nil)
	finish(world, true)

	-- Decoy and staples
	for _, name in { "Duck", "Trap" } do
		dev("Tool", name)
		load(world, "School", 7, 2)
		start(world)
		press(world, ann, button(find(world, "ToolCabinet")[1]))
		world.hunter.model.CFrame = here.CFrame.new(0, 3, 900)
		world.Depth.Use(ann, world.Storage.Held(ann).id, 0)
		local thing = if name == "Duck" then "Decoy" else "Staples"
		check(`{thing} lies there`, #find(world, thing) == 1)
		check(`{thing} has its size`, same(world.asked[thing], sizes[thing]))
		if name == "Duck" then
			local before = #world.noises
			step(world, 12)
			check("it squeaks and then it is gone", #world.noises > before + 5 and #find(world, thing) == 0)
		else
			world.Depth.Remove(ann, true)
			check("whoever goes down takes the trap along", #find(world, thing) == 0)
		end
		finish(world, true)
		check("no device is left", #here.errors == 0)
	end
	dev("Tool", nil)

	-- Every lock, from the first red lamp to the open crate
	for _, kind in { "Code", "Generators", "Keycards", "Weight", "Bait" } do
		dev("Lock", kind)
		local loose = world.released
		ctx = load(world, "School", 9, 2, { task = "Catch" })
		check(`{kind}: locked`, world.Depth.Locked() and world.released == loose and world.prompt.Enabled == false and #world.Depth.Spots() == #ctx.lock.parts + 1)
		local function lit(): string?
			for _, one in ctx.crate:GetDescendants() do
				if string.sub(one.Name, 1, 5) == "Glow_" and one.Material.Name == "Neon" then
					return string.sub(one.Name, 6)
				end
			end
			return nil
		end
		start(world)
		check(`{kind}: red`, kind == "Bait" or lit() == "red")
		if kind == "Code" then
			for i, digit in here.load(code.path).code(ctx.sheet.seed + 45, ctx.lock.need) do
				press(world, ann, button(ctx.crate, tostring(digit)))
				check("yellow on the way", i == ctx.lock.need or lit() == "yellow")
			end
		elseif kind == "Weight" then
			for i = 1, 9 do
				if ctx.lock.open then
					break
				end
				table.insert(world.items, 1, { id = 9000 + i, kind = "Mug", value = RunConfig.ScaleUnit, place = "Hand", owner = 1, slot = 1 })
				press(world, ann, button(find(world, "Scale")[1]))
			end
			local gap = (world.asked.Scale.Z + world.asked.TargetCrate.Z) / 2
			check("the scale stands before the crate", gap <= 3.75)
		else
			if kind == "Keycards" then
				local card = find(world, "HunterCard")[1]
				check("the hunter has a card", card and same(world.asked.HunterCard, sizes.HunterCard))
				ann:SetAttribute("Gait", "Walk")
				press(world, ann, button(card))
				check("it notices whoever walks up", ctx.lock.have == 0)
			end
			for _, part in find(world, if kind == "Generators" then "Generator" elseif kind == "Bait" then "Bait" else "CardHolder") do
				press(world, ann, button(part))
			end
			if kind == "Bait" then
				press(world, ann, button(ctx.crate))
			end
		end
		check(`{kind}: open`, not world.Depth.Locked() and world.released == loose + 1 and world.prompt.Enabled == true and world.bird.Parent == world.map.folder)
		check(`{kind}: mint`, kind == "Bait" or lit() == "mint")
		finish(world, true)
	end
	dev("Lock", "Code")
	check("no lock when there is another task", load(world, "School", 9, 2, { task = "Photo" }).lock == nil)
	world.Depth.Reset()
	check("no lock on a ball", load(world, "School", 9, 2, { task = "Catch", spec = { location = "School", target = "Football" } }).lock == nil)
	world.Depth.Reset()
	dev("Lock", "Off")

	-- Troubles on request, one after the other
	dev("Trouble", "Hurry,Dark,Help,Beacon")
	ctx = load(world, "School", 9, 2)
	start(world)
	step(world, 11)
	check("the first one", world.state.Trouble == 1 and world.state.TroubleMost == 4 and world.Creatures.Trouble == 1)
	step(world, 10)
	local out = 0
	for _, lamp in find(world, "Lamp") do
		out += if lamp:GetAttribute("Out") and not lamp.PointLight.Enabled then 1 else 0
	end
	check("some lamps go off, not all", out > 3 and out < 30)
	step(world, 22)
	check("somebody who fits turns up", #world.brought > 0 and of.Fit.size(of.Fit.Rows.Places.School, of.Fit.Rows.Monsters[world.brought[#world.brought]]) == "Whole")
	check("the beeper is heard", world.state.Trouble == 4 and table.find(world.noises, 850))
	finish(world, true)

	for _, name in { "ToolCabinet", "Vending", "Machine", "Safe", "TargetCrate", "Generator", "Intern", "Shutter", "Flagpole", "Flag", "ParcelDesk", "Staples", "Decoy", "CompanyDuck", "Snack", "Fragile", "CodeSign", "BaitTray", "Scale", "Bait", "CardHolder", "HunterCard" } do
		local size = world.asked[name] or crowd.asked[name]
		check(`{name} exists`, sizes[name])
		check(`{name} is used in its size`, name == "Shutter" or size and (same(size, sizes[name]) or world.Pieces.Built[name] and same(world.Pieces.Built[name], sizes[name])))
	end
	check(`no errors: {here.errors[1] or ""}{crowd.here.errors[1] or ""}`, #here.errors == 0 and #crowd.here.errors == 0)

	local kinds = 0
	for _ in jobsSeen do
		kinds += 1
	end
	return `{checks} checks on {maps} maps of {#places} places, {kinds} kinds of job, {troublesSeen} troubles, {shutters} shutters, {if #failed == 0 then "0 failed" else `{#failed} FAILED: {table.concat(failed, " | ")}`}`
end
