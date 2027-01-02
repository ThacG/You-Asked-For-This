--!strict
-- The training: one real contract with a few hints, in place of a tutorial. First its rules, then whole ones on the pretend server with the
-- real RunDirector, maps and monster: done as told, out of order, caught, skipped, left and done twice.
return function(theatre: any, shared: any, Modes: any, files: any): string
	local passed, failed = 0, {} :: { string }
	local function check(rule: string, ok: any, more: any?)
		passed += if ok then 1 else 0
		if not ok then
			table.insert(failed, if more ~= nil then `{rule} ({more})` else rule)
		end
	end

	-- The files the place is made from -----------------------------------------------------------------------------------------------------
	local function same(a: any, b: any): boolean
		if type(a) ~= "table" or type(b) ~= "table" then
			return a == b
		end
		for key, value in a do
			if not same(value, b[key]) then
				return false
			end
		end
		for key in b do
			if a[key] == nil then
				return false
			end
		end
		return true
	end
	for _, where in { "", "scripts/publish/" } do
		local run, own = files[`{where}run.project.json`].tree, files[`{where}tutorial.project.json`].tree
		local storage = own.ReplicatedStorage or own.RS
		check(`{where}tutorial.project.json has its mark`, storage.Tutorial ~= nil)
		storage.Tutorial = nil
		check(`{where}tutorial.project.json is the run and nothing else`, same(run, own))
	end

	-- The rules ----------------------------------------------------------------------------------------------------------------------------
	local rules = theatre(true)
	local Training = rules.load("src/run/shared/Training.luau")
	local function words(text: string): number
		local count = 0
		for _ in string.gmatch(text, "%S+") do
			count += 1
		end
		return count
	end
	local many = 0
	for step, hint in Training.Hints do
		many += 1
		check(`the hint {step} has at most eight words`, words(`{hint.title} {hint.line}`) <= 8, `{hint.title} {hint.line}`)
	end
	check("there are six hints", many == 6, many)
	check("the boss says one short line", words(Training.Hello) <= 9)
	check("it is no mode that a crew can choose", Modes.find("Training", true) == nil and Modes.find("Training") == nil)
	check("one player, three blanks, nothing deeper", Modes.Training.to == 1 and #Modes.Training.blanks == 3 and not Modes.Training.deeper)

	local function look(change: { [string]: any }?): any
		local one: any = { target = "Loose", holds = false, inside = false, sneaks = false, down = false, near = nil }
		for key, value in change or {} do
			one[key] = value
		end
		return one
	end
	local function play(state: any, seconds: number, what: any): { string }
		local list = {}
		for _ = 1, math.floor(seconds * 10 + 0.5) do
			for _, event in Training.step(state, 0.1, what) do
				table.insert(list, event.kind .. (event.step or ""))
			end
		end
		return list
	end
	do -- quick: whoever knows it already sees no hint
		local state, all = Training.new(), {}
		for _, part in { { 3, look() }, { 3, look({ holds = true }) }, { 1, look({ holds = true, inside = true }) }, { 4, look() }, { 2, look({ target = "Carried" }) }, { 1, look({ target = "Aboard", inside = true }) } } :: { any } do
			for _, event in play(state, part[1], part[2]) do
				table.insert(all, event)
			end
		end
		check("whoever does it right away sees no hint", table.concat(all, " ") == "Monster", table.concat(all, " "))
	end
	do -- slow: each hint once, again after a while, and then with a marker
		local state = Training.new()
		local first = play(state, 5.1, look())
		check("the first hint comes after a moment", table.concat(first, " ") == "HintGrab" and not Training.marked(state))
		local second = play(state, Training.Again, look())
		check("whoever is stuck gets it again, with a marker", table.concat(second, " ") == "HintGrab" and Training.marked(state), table.concat(second, " "))
		play(state, 0.1, look({ holds = true }))
		check("the marker goes when the thing is done", not Training.marked(state) and state.step == "Home")
		local later = play(state, 30, look({ holds = true }))
		check("the monster comes, whatever they do", table.find(later, "Monster") ~= nil)
		check("it looks for somebody who stands about", table.find(play(state, 30, look({ holds = true, near = 90 })), "Nudge") ~= nil)
		check("close by, it is time to sneak", table.find(play(state, 1, look({ holds = true, near = 30 })), "HintHide") ~= nil)
	end
	do -- out of order: the target first
		local state = Training.new()
		play(state, 1, look({ target = "Carried" }))
		check("with the target in hand nobody is told to take loot", state.step == "Home" and state.done.Grab)
		play(state, 1, look({ target = "Aboard", inside = true }))
		check("with the target aboard there is only LEAVE", state.step == "Leave")
		play(state, 1, look({ target = "Floor" }))
		check("a target that was put down is to be taken up again", state.step == "Catch" or state.step == "Grab", state.step)
	end
	do -- sneaking before anybody says so
		local state = Training.new()
		check("whoever sneaks already is not told to", table.find(play(state, 10, look({ near = 30, sneaks = true })), "HintHide") == nil and state.done.Hide)
	end
	do -- caught
		local state, over = Training.new(), {}
		for i = 1, 3 do
			local joke, done = Training.caught(state)
			over[i] = done
			check("each time there is a joke", #joke == 2 and words(joke[1] .. " " .. joke[2]) <= 12)
		end
		check("after the third time it goes home", not over[1] and not over[2] and over[3])
		check("nobody is told anything while they are down", Training.next(state, look({ down = true })) == nil)
	end
	do -- the target gets easier
		local state = Training.new()
		local before = Training.fear(state)
		state.at.Catch = 100
		check("the longer they try, the easier it is", before > 0 and Training.fear(state) == 0)
	end
	do -- words
		local good, swapped = Training.words({ Target = { word = "hen", id = "Chicken" }, Place = { word = "moon", id = "Moon" }, Monster = { word = "ghost", id = "Ghost" } })
		check("words it can do stay, others are changed", good.Target.word == "hen" and not swapped.Target and good.Place.id == "School" and swapped.Place and good.Monster.id == "Zombie" and swapped.Monster ~= nil)
		local empty, none = Training.words({})
		check("an empty form is filled in without a joke", empty.Target.id == "Chicken" and next(none) == nil)
		local Blanks = rules.load("src/run/shared/Blanks.luau")
		for _, blank in Training.Blanks do
			local random, found = Random.new(3), {}
			for _ = 1, 40 do
				local word = Training.dice(blank, Blanks.Things[blank], random, "x")
				for _, thing in Blanks.Things[blank] do
					if table.find(thing.words, word) then
						found[thing.id] = true
						check(`the dice only roll what there is: {word}`, Training.takes(blank, thing.id) or #thing.words > 1)
					end
				end
			end
			check(`the dice roll something for {blank}`, next(found) ~= nil)
		end
		local count = 0
		for _, thing in Blanks.Things.Target do
			count += if Training.takes("Target", thing.id) then 1 else 0
		end
		check("there are several things to catch", count >= 4, count)
	end

	local function asked(list: any): number
		local count = 0
		for _ in list do
			count += 1
		end
		return count
	end

	-- Whole ones -----------------------------------------------------------------------------------------------------------------------------
	local function world(studio: boolean): any
		local here = theatre(studio)
		if not studio then -- the real place, with its mark and the real stores
			here.make("ModuleScript", "Tutorial", here.replicated)
		end
		local stage = here.load("tests/story-stage.luau")(here, shared)
		here.workspace:SetAttribute("DevMode", if studio then "Training" else nil)
		stage.Storage, stage.Service = here.load("src/run/server/Services/StorageService.luau"), here.load("src/run/server/Services/TrainingService.luau")
		stage.Contract.Start(); stage.Creatures.Start(); stage.Storage.Start()
		function stage.start(): any
			local ann = stage.join(1, "Ann")
			stage.Director.Init()
			here.begin(stage.Director.Start)
			stage.form(ann)
			return ann
		end
		function stage.form(player: any)
			stage.till("the form", 60, function()
				return stage.run() ~= nil and stage.run().phase == "Write" and stage.run().endsAt ~= nil
			end, function()
				if stage.run() then
					stage.ask(player, "Loaded")
				end
			end)
		end
		function stage.write(player: any, target: string, place: string, monster: string)
			stage.ask(player, "Write", { Target = target, Place = place, Monster = monster })
			stage.opened()
		end
		function stage.near(): any -- the closest loot that still lies about
			local best, gap = nil, math.huge
			local home = here.load("src/run/server/Services/CapsuleService.luau").Origin.Position
			for _, item in stage.Storage.Lying() do
				if (item.position - home).Magnitude < gap then
					best, gap = item, (item.position - home).Magnitude
				end
			end
			return best
		end
		function stage.grab(player: any): boolean
			local item = stage.near()
			player.Character.HumanoidRootPart.CFrame = here.CFrame.new(item.position + here.Vector3.new(0, 2, 0))
			stage.pass(0.3)
			return stage.Storage.Grab(player, item.id)
		end
		function stage.catch(player: any)
			stage.till("the catch", 40, function()
				return stage.Contract.Target() == "Carried"
			end, function()
				local prey = stage.Creatures.Prey()
				if prey and not stage.down(player) then
					local body = prey.model or prey.body
					local at = if body then body.PrimaryPart.Position else nil
					if at then
						player.Character.HumanoidRootPart.CFrame = here.CFrame.new(at + here.Vector3.new(0, 1, 2))
					end
				end
				stage.Contract.Catch(player)
			end)
		end
		function stage.hints(player: any): { string }
			local list = {}
			for _, letter in here.mail do
				if letter.to == player and letter[1] == "Note" and type(letter[2]) == "table" then
					table.insert(list, letter[2].title)
				end
			end
			return list
		end
		function stage.over(seconds: number?)
			stage.till("the end", seconds or 60, function()
				return stage.run().phase == "Ended" and stage.ended() ~= nil
			end)
		end
		stage.here = here
		return stage
	end
	local function whole(rule: string, studio: boolean, act: (any, any) -> ())
		local stage = world(studio)
		local ok, problem = pcall(function()
			act(stage, stage.start())
		end)
		check(rule, ok, problem)
		local wrong = stage.clean()
		check(`{rule}: no errors`, #wrong == 0, table.concat(wrong, " | "))
	end

	whole("as told, from the form to the pay slip, and once more", false, function(stage, ann)
		local here = stage.here
		check("the form has three blanks", asked(stage.run().asks) == 3)
		stage.write(ann, "chicken", "school", "zombie")
		local sheet = stage.run().sheet
		check("it is the contract they wrote", sheet.training and sheet.spec.target == "Chicken" and #sheet.lines == 3)
		check("the clock can be seen", here.replicated.RunState:GetAttribute("EndsAt") ~= nil)
		check("there is loot close by", #stage.Storage.Lying() >= 4, #stage.Storage.Lying())
		check("no monster yet", #stage.Creatures.Hunters() == 0)
		check("loot can be taken", stage.grab(ann))
		stage.home(ann)
		stage.pass(1.5)
		check("with the first loot at home the monster comes", #stage.Creatures.Hunters() == 1, #stage.Creatures.Hunters())
		stage.catch(ann)
		stage.home(ann)
		stage.pass(1)
		check("the target is aboard", stage.Contract.Target() == "Aboard")
		stage.ask(ann, "Leave")
		stage.over()
		local ending = stage.ended()
		check("the first day is paid once", ending.kind == "Returned" and ending.pay["1"].total == 150, here.services.HttpService:JSONEncode(ending))
		check("somebody quick saw hardly a hint", #stage.hints(ann) <= 3, table.concat(stage.hints(ann), ", "))
		local profile = here.stores.Profiles and here.stores.Profiles.User_1
		check("only the profile knows of it", profile and profile.tutorial.done and profile.tutorial.paid and (profile.xp or 0) == 0 and not (profile.stats and (profile.stats.runs or 0) > 0), here.services.HttpService:JSONEncode(here.stores))
		check("no run was written down", here.stores.Runs == nil or next(here.stores.Runs) == nil)
		stage.ask(ann, "After", "Again")
		stage.form(ann)
		check("the second time begins with a new form", stage.run().phase == "Write" and stage.Service.Look().time == 0)
		stage.write(ann, "chicken", "supermarket", "zombie")
		check("nothing of the first one is left", #stage.Creatures.Hunters() == 0 and stage.Contract.Target() == "Loose" and #stage.Storage.Pockets(1, function() return true end) == 0)
		stage.catch(ann) -- the other way round: the target first, and no loot
		stage.home(ann)
		stage.pass(1)
		stage.ask(ann, "Leave")
		stage.over()
		check("the second time there is no money", stage.ended().kind == "Returned" and stage.ended().pay["1"].total == 0)
	end)

	whole("caught three times", true, function(stage, ann)
		stage.write(ann, "dragon", "moon", "ghost")
		local sheet = stage.run().sheet
		check("words it cannot do are changed, and it says so", sheet.spec.location == "School" and sheet.lines[2].swap and #sheet.lines[2].say > 0, sheet.spec.location)
		check("loot", stage.grab(ann))
		stage.till("the monster", 60, function()
			return #stage.Creatures.Hunters() == 1
		end)
		for i = 1, 3 do
			stage.kill(ann)
			stage.till(`getting up {i}`, 15, function()
				return not stage.down(ann)
			end)
			stage.pass(0.5)
			check("nothing is lost", #stage.Storage.Pockets(1, function() return true end) == 1, i)
			check("the contract goes on", stage.run().phase == "Contract" and stage.Contract.IsOpen())
		end
		stage.pass(1)
		check("then the monster has gone home", #stage.Creatures.Hunters() == 0)
		local jokes = 0
		for _, title in stage.hints(ann) do
			jokes += if title == "FREE SAMPLE" or title == "IT LIKES YOU" or title == "IT NEEDS A BREAK" then 1 else 0
		end
		check("each time with a joke", jokes == 3, jokes)
	end)

	whole("somebody who does nothing at all", true, function(stage, ann)
		stage.pass(Training.Write + 20)
		stage.opened()
		check("an empty form is a contract, too", stage.run().sheet.spec.target == "Chicken")
		stage.put(ann, 0, 6)
		stage.pass(35)
		check("the hint came twice, and there is a marker", ann:GetAttribute("TaskGoals") ~= nil)
		stage.pass(300, function()
			if not stage.down(ann) then
				stage.home(ann) -- safe and idle
			end
		end)
		check("five minutes later it still goes on", stage.run().phase == "Contract" and stage.Contract.IsOpen())
		stage.ask(ann, "Leave")
		stage.pass(5)
		check("without the target nobody leaves, like in the real game", stage.run().phase == "Contract")
		stage.catch(ann)
		stage.home(ann)
		stage.pass(1)
		stage.ask(ann, "Leave")
		stage.over()
		check("late is as good as early", stage.ended().kind == "Returned" and stage.ended().pay["1"].total == 150)
	end)

	whole("the third place, and leaving in the middle", false, function(stage, ann)
		stage.write(ann, "chicken", "hospital", "zombie")
		check("it is the hospital", stage.run().sheet.spec.location == "Hospital")
		check("loot there, too", stage.grab(ann))
		stage.quit(ann)
		stage.pass(3)
		local bob = stage.join(2, "Bob")
		stage.form(bob)
		check("the next one gets a contract of their own", stage.run().mode.id == "Training" and stage.run().phase == "Write" and stage.run().crew[1].id == 2)
		stage.write(bob, "chicken", "school", "zombie")
		check("and empty pockets", #stage.Storage.Pockets(2, function() return true end) == 0)
		local profile = stage.here.stores.Profiles and stage.here.stores.Profiles.User_1
		check("whoever left was not paid", not (profile and profile.tutorial and profile.tutorial.paid))
	end)

	-- It stood still once, because only one room was in its reach.
	for place in Training.Places do
		whole(`the monster of the {place} has somewhere to walk`, true, function(stage, ann)
			local Grid, Hunter = stage.here.load("src/run/server/Creatures/Grid.luau"), stage.here.load("src/run/server/Creatures/Hunter.luau")
			stage.write(ann, "chicken", string.lower(place), "zombie")
			check(`it is the {place}`, stage.run().sheet.spec.location == place, stage.run().sheet.spec.location)
			stage.home(ann)
			stage.till("the monster", 60, function()
				return #stage.Creatures.Hunters() == 1
			end)
			local hunter = stage.Creatures.Hunters()[1]
			local own = hunter.hunter.world
			local apart = {} -- the points it may walk to, those right beside each other counted once
			for _, spot in own.rooms do
				local new = Grid.path(own.floor, { x = hunter.x, z = hunter.z }, spot) ~= nil
				for _, other in apart do
					new = new and math.sqrt((other.x - spot.x) ^ 2 + (other.z - spot.z) ^ 2) > 12
				end
				if new then
					table.insert(apart, spot)
				end
			end
			local far = 0
			for _, spot in apart do
				far += if math.sqrt(spot.x ^ 2 + spot.z ^ 2) >= Hunter.Rounds then 1 else 0
			end
			check(`{place}: several points to walk to, and none at the door`, far >= 4 and far == #apart, `{far} of {#apart}`)
			local fromX, fromZ, still, longest, farthest = hunter.x, hunter.z, 0, 0, 0
			local lastX, lastZ = fromX, fromZ
			stage.pass(60, function() -- nobody is there to be chased
				local now = stage.Creatures.Hunters()[1]
				farthest = math.max(farthest, math.sqrt((now.x - fromX) ^ 2 + (now.z - fromZ) ^ 2))
				if math.sqrt((now.x - lastX) ^ 2 + (now.z - lastZ) ^ 2) > 2 then
					still, lastX, lastZ = 0, now.x, now.z
				end
				still += 0.1
				longest = math.max(longest, still)
			end)
			check(`{place}: it walks about`, farthest > 20, math.floor(farthest))
			check(`{place}: it never stands still for long`, longest < 12, longest)
		end)
	end

	whole("skipping", false, function(stage, ann)
		local went = 0
		local Travel = stage.here.load("src/run/server/Services/TravelService.luau")
		Travel.ToLobby = function(list: { any }): boolean
			went += #list
			return true
		end
		stage.ask(ann, "SkipTraining")
		stage.pass(1)
		check("the form can be skipped", went == 1, went)
		stage.ask(ann, "SkipTraining"); stage.ask(ann, "SkipTraining")
		stage.pass(1)
		check("pressing again changes nothing", went == 1, went)
	end)

	return `{passed} passed, {#failed} failed\n{table.concat(failed, "\n")}`
end
