--!strict
-- What the game does around two words that change each other. The module that knows them is not in here: this one is made up, and so are its
-- words, a teapot and a gazebo. Real contracts, a real map and the real services, as far as they are needed.
return function(theatre: any, shared: any): string
	local passed, failed = 0, {}
	local function check(what: string, pass: any)
		if pass then
			passed += 1
		else
			table.insert(failed, what)
		end
	end
	local S, RUN = "src/run/server/Services/", "src/run/shared/"
	local calls: { string } = {}
	local ends, share, spare, refuse, drives = {} :: { string }, nil :: any, false, false, 0
	local asked: any = nil
	local function module(find: (any) -> any): any
		return {
			Count = 2, Find = find, Task = function(words)
				asked = words
				return if words.Place == "Gazebo" then "Catch" else nil
			end,
			Begin = function(number, world)
				table.insert(calls, `Begin{number}/{world.late}`)
			end,
			Step = function() end,
			End = function(number, blank)
				table.insert(ends, blank or "over")
			end,
			Drive = function(animal)
				drives += 1
				animal.mind.led, animal.mind.x, animal.mind.z = true, 5, 50
				return true
			end,
			Spare = function()
				return spare
			end,
			Refuse = function()
				return refuse
			end,
			Bonus = function()
				return share
			end,
			Card = function(number)
				return { name = `Card {number}`, line = "A line.", icon = "Map", secret = "never" }
			end,
		}
	end
	local function teapot(words: any): any
		return if words.Target == "Teapot" and words.Place == "Gazebo" then { number = 1, blanks = { "Target", "Place" } } else nil
	end

	-- On paper
	do
		local here = theatre(false)
		here.stand(S .. "CreatureService.luau", {})
		local Extras, Pairs, Text = here.load("src/common/server/Extras.luau"), here.load(S .. "PairService.luau"), here.load(RUN .. "RunText.luau")
		local function sheet(target: string, place: string, change: ((any) -> ())?): any
			local new = { task = "Feed", lines = { { blank = "Target", id = target }, { blank = "Place", id = place }, { blank = "Monster", id = "Nobody" }, { blank = "Twist", id = "Nothing" }, { blank = "Office", id = "Gazebo" } } }
			if change then
				change(new)
			end
			return new
		end
		Extras.use("Pairs", nil)
		local plain = Pairs.Meet(sheet("Teapot", "Gazebo"), nil)
		check("without the module there is nothing", plain.pair == nil and plain.stamp == nil and Pairs.Found() == nil and Pairs.Bonus() == 0 and not Pairs.Spares(nil, "x") and not Pairs.Refuses(nil))
		Extras.use("Pairs", module(teapot))
		local again = nil
		local other = Pairs.Task(sheet("Teapot", "Gazebo"), nil, function(task)
			again = task
			return sheet("Teapot", "Gazebo", function(new)
				new.task = task
			end)
		end)
		check("it can ask for another task", again == "Catch" and other.task == "Catch" and asked.Task == "Feed")
		check("but not for the contract of the day", Pairs.Task(sheet("Teapot", "Gazebo"), 5, function() return nil end).task == "Feed")
		local met = Pairs.Meet(sheet("Teapot", "Gazebo"), nil)
		check("two circles and the stamp", met.pair and table.concat(met.pair.blanks, "+") == "Target+Place" and met.stamp == Text.Advice)
		check("the sheet says nothing else about it", next(met.pair, next(met.pair)) == nil)
		local text = here.services.HttpService:JSONEncode(met)
		check("and no name of it", not string.find(text, "Card"))
		for what, change in {
			["a contract of the day"] = function(new) new.daily = 3 end, ["one of the extras"] = function(new) new.extra = {} end, ["a quick shift"] = function(new) new.quickTime = 300 end,
			["a word nobody wrote"] = function(new) new.lines[1].swap = true end, ["a word that did not fit"] = function(new) new.lines[2].fit = "Swap" end,
			["only one of the two"] = function(new) new.lines[2].id = "Larder" end,
		} :: { [string]: (any) -> () } do
			local none = Pairs.Meet(sheet("Teapot", "Gazebo", change), nil)
			check(`nothing for {what}`, none.pair == nil and none.stamp == nil)
		end
		check("nothing on a day of its own", Pairs.Meet(sheet("Teapot", "Gazebo"), 7).pair == nil)
		check("another stamp stays", Pairs.Meet(sheet("Teapot", "Larder", function(new) new.stamp = "OTHER" end), nil).stamp == "OTHER")
		-- The red pen
		local map, ready = {}, false
		local page = sheet("Teapot", "Larder")
		Pairs.Load(map, page, "bird")
		check("nothing begins", #calls == 0)
		Pairs.Crossed("Place"); page.lines[2].id = "Gazebo"
		Pairs.Rewritten(page, map, "bird", 50, function() return ready end)
		check("the pen completes it", page.pair and page.pair.at == 50 and page.stamp == Text.Advice and Pairs.Found() == 1)
		Pairs.Step(51, {}); check("it waits until everything is there", #calls == 0)
		ready = true; Pairs.Step(52, {}); Pairs.Step(53, {}); check("and then begins once", table.concat(calls, " ") == "Begin1/true")
		share = -5; check("the share of the pay has limits", Pairs.Bonus() == -0.6); share = 0 / 0; check("and is a number", Pairs.Bonus() == 0); share = nil
		Pairs.Crossed("Monster"); Pairs.Rewritten(page, map, "other bird", 60, function() return true end); check("another line changes nothing", #ends == 0 and page.pair.at == 50)
		Pairs.Crossed("Target"); check("it ends before the word goes", #ends == 1 and ends[1] == "Target")
		page.lines[1].id = "Kettle"; Pairs.Rewritten(page, map, "bird", 70, function() return true end)
		check("and the circles go with it", page.pair == nil and page.stamp == nil and Pairs.Bonus() == 0); check("but it was found", Pairs.Found() == 1)
		Extras.use("Pairs", module(function() return { number = 2, blanks = { "Target", "Place" } } end))
		Pairs.Rewritten(page, map, "bird", 80, function() return true end); check("one pair a contract at most", page.pair == nil and Pairs.Found() == 1)
		Pairs.Unload(); check("the next contract begins empty", Pairs.Found() == nil)
		Extras.use("Pairs", { Find = function() error("broken") end }); check("an error in it costs nothing", Pairs.Meet(sheet("Teapot", "Gazebo"), nil).pair == nil)
	end

	-- On a map
	do
		calls, ends, drives = {}, {}, 0
		local here = theatre(false)
		setmetatable(here.services, { __index = function()
			return setmetatable({}, { __index = function(_, what: string): any
				return if string.find(what, "Added$") or string.find(what, "Removed$") then here.signal() else function() end
			end })
		end })
		here.workspace.Terrain = { FillBlock = function() end, Clear = function() end }
		here.replicated.Contracts = shared
		local State, Capsule = here.load(S .. "StateService.luau"), here.load(S .. "CapsuleService.luau")
		here.floor = Capsule.Threshold.Y
		State.Init()
		local Service, Creatures, Pairs, Index = here.load(S .. "ContractService.luau"), here.load(S .. "CreatureService.luau"), here.load(S .. "PairService.luau"), here.load("src/common/shared/Index.luau")
		local Extras = here.load("src/common/server/Extras.luau")
		here.load("src/run/server/Maps/Rooms.luau")
		here.load("src/run/server/Maps/BigShop.luau")
		Extras.use("Pairs", module(function() return { number = 2, blanks = { "Monster", "Twist" } } end))
		local desk = here.load("src/run/server/Desk.luau").new(here.load("src/shared/Contract.lua"), here.load(RUN .. "RunConfig.luau"), here.load(RUN .. "Blanks.luau"), here.load(RUN .. "Fit.luau"))
		local room = here.make("Model", "Capsule", here.workspace)
		Capsule.Parts = function(): any
			return { model = room, slots = {}, lockers = {}, cargo = {}, doors = {}, seats = {}, choices = {} }
		end
		Service.Start()
		Creatures.Start()
		local words = {}
		for blank, id in { Target = "Chicken", Place = "Supermarket", Monster = "Zombie", Twist = "Fog" } do
			words[blank] = { word = string.lower(id), id = id }
		end
		local sheet = Pairs.Meet(desk.compose(5, 1, 1, words, "Catch"), nil)
		here.play(function()
			Service.Load(sheet)
		end, 3000)
		Service.Open(here.workspace:GetServerTimeNow())
		check("it begins with the map", calls[1] == "Begin2/false")
		for _ = 1, 5 do
			here.heartbeat:Fire(0.1)
		end
		local moved = Creatures.Hunters()[1]
		check("a driven monster is where it was put", drives > 0 and moved and moved.x == 5 and moved.z == 50)
		Service.Unload()
		check("it ends with the map", #ends == 1 and ends[1] == "over" and Creatures.Drive == nil and Pairs.Found() == nil)

		-- The index
		local Strange = here.load("src/lobby/server/Strange.luau")
		local book = {}
		check("an entry is new once", Index.add(book, Index.strange(2), 1, 0, 1) and not Index.add(book, Index.strange(2), 1, 0, 1))
		check("it gives what every entry gives", Index.prize(Index.strange(2)).xp > 0)
		local have, of = Index.count(book)
		check("but the whole does not wait for it", have == 0 and of == Index.Count and Index.page(Index.Strange.id) == nil)
		local leaf, page = Strange.leaf(book), Strange.page(book)
		check("twelve cards, and one of them is known", leaf.have == 1 and leaf.of == 12 and #page.rows == 1 and #page.locked == 11)
		check("a card says what the module says, and no more", page.rows[1].name == "Card 2" and page.rows[1].line == "A line." and page.rows[1].secret == nil)
		local empty = Strange.page({})
		check("nobody learns about the others", #empty.rows == 0 and #empty.locked == 12 and not string.find(here.services.HttpService:JSONEncode(empty), "Card"))
		Extras.use("Pairs", nil)
		check("without the module there is no page", Strange.leaf(book) == nil and Strange.page(book) == nil)
	end
	return `{passed} passed, {#failed} failed\n{table.concat(failed, "\n")}`
end
