--!strict
-- The red pen on the pretend server, with the real contract, the real maps and every service that runs in one. Two players cross out
-- every line, one after the other, while a monster holds somebody and a problem is in the middle of its course.
return function(theatre: any, shared: any, part: string, exercise: any?): string
	local here = theatre(true)
	setmetatable(here.services, { __index = function(_, _name: string): any -- what the rest of Roblox does is not asked for in here
		return setmetatable({}, { __index = function(_, what: string): any
			return if string.find(what, "Added$") or string.find(what, "Removed$") then here.signal() else function() end
		end })
	end })
	here.workspace.Terrain = setmetatable({}, { __index = function(): any
		return function() end
	end })
	here.services.TextService = { FilterStringAsync = function(_, text: string): any
		here.wait(here.slow or 0.05)
		return { GetNonChatStringForBroadcastAsync = function()
			return (string.gsub(text, "rude", "####"))
		end }
	end }
	here.think = function(): string
		return "None"
	end
	local S, RUN, V, CF = "src/run/server/Services/", "src/run/shared/", here.Vector3, here.CFrame
	here.replicated.Contracts = shared
	here.ray = function(from: any, way: any): any -- the floor, and nothing else
		return if way.Y < -1 and from.Y > here.floor and from.Y + way.Y < here.floor then { Position = V.new(from.X, here.floor, from.Z), Distance = from.Y - here.floor, Normal = V.new(0, 1, 0) } else nil
	end
	local function of(name: string): any
		return here.load(`{S}{name}.luau`)
	end
	local Contract, State, Capsule = here.load("src/shared/Contract.lua"), of("StateService"), of("CapsuleService")
	here.floor = Capsule.Threshold.Y
	State.Init()
	local Service, Pen, Depth, Storage = of("ContractService"), of("PenService"), of("DepthService"), of("StorageService")
	local Creatures, Curses, Problems, Tools, Strikes = of("CreatureService"), of("CurseService"), of("ProblemService"), of("ToolService"), of("StrikeService")
	local Jobs, Lock, Giants, Words, Rewrites = of("JobService"), of("LockService"), of("GiantService"), of("WordService"), of("RewriteService")
	local Rewrite = here.load("src/run/server/Rewrite.luau")
	local Guard, Rules, Config = here.load("src/run/server/Guard.luau"), here.load(RUN .. "Pen.luau"), here.load(RUN .. "RunConfig.luau")
	local Blanks, Fit, Tricks = here.load(RUN .. "Blanks.luau"), here.load(RUN .. "Fit.luau"), here.load(RUN .. "Tricks.luau")
	local Kinds = here.load(RUN .. "Problems.luau").Kinds
	here.load("src/run/server/Maps/Rooms.luau")
	here.load("src/run/server/Maps/BigShop.luau")
	local desk = here.load("src/run/server/Desk.luau").new(Contract, Config, Blanks, Fit)
	local room = here.make("Model", "Capsule", here.workspace)
	Capsule.Parts = function(): any
		return { model = room, slots = {}, lockers = {}, cargo = {}, doors = {}, seats = {}, choices = {} }
	end
	Service.Start()
	local run = { phase = "Contract" }
	Depth.Bind(function()
		return true
	end, function()
		return run
	end, function()
		return true
	end)
	local counted = {}
	Words.Count = function(words: any)
		for blank, word in words do
			table.insert(counted, `{blank}/{word.word}`)
		end
	end

	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and not table.find(failed, rule) then
			table.insert(failed, rule)
		end
	end
	local sheet: any
	local function crew(): { any }
		return here.players:GetPlayers()
	end
	local function put(player: any, at: any)
		player.Character.HumanoidRootPart.CFrame = CF.new(at)
		player.Character.HumanoidRootPart.AssemblyLinearVelocity = V.new(0, 0, 0)
	end
	local function world(x: number, z: number): any
		return Capsule.Threshold:PointToWorldSpace(V.new(-x, 3, z))
	end
	local function home(player: any)
		put(player, Capsule.Origin:PointToWorldSpace(V.new(0, 3, 0)))
	end
	local result: string?
	-- Time goes by as the run lets it.
	local function pass(seconds: number)
		for _ = 1, math.ceil(seconds / 0.1) do
			for _, player in crew() do -- nobody goes down in here
				player.Character.Humanoid.Health = 100
			end
			Pen.Step(here.workspace:GetServerTimeNow())
			result = Service.Step(crew(), here.workspace:GetServerTimeNow()) or result
			here.run(0.1)
		end
	end
	local function begin(words: any, seed: number, change: ((any) -> ())?, task: string?)
		for _, player in crew() do
			home(player)
		end
		local form = {}
		for blank, id in words do
			form[blank] = { word = string.lower(id), id = id }
		end
		sheet = desk.compose(seed, 1, math.max(1, #crew()), form, task or "Catch")
		if change then
			change(sheet)
		end
		here.play(function()
			Service.Load(sheet)
		end, 3000)
		Service.Open(here.workspace:GetServerTimeNow())
		result = nil
	end
	local function folder(): any
		return here.workspace:FindFirstChild("ContractMap")
	end
	local function pens(): { any }
		local list = {}
		for _, item in Storage.Ledger().items do
			if item.kind == Rules.Kind and (item.place == "World" or item.place == "Hand") then
				table.insert(list, item)
			end
		end
		return list
	end
	-- Another pen, straight into somebody's hand.
	local function full(player: any): number
		player:SetAttribute("Slot", 1)
		local id = Storage.Give(player, Rules.Kind)
		assert(id, "no pocket")
		Tools.Lend(id, Rules.Name)
		for slot = 1, 4 do
			Storage.Select(player, slot)
			local held = Storage.Held(player)
			if held and held.id == id then
				break
			end
		end
		return id
	end
	local function unfold(player: any, id: number)
		Depth.Use(player, id, 0)
	end
	local function write(player: any, blank: any, raw: any, patience: number?)
		here.begin(function()
			Pen.Write(player, blank, raw, run)
		end)
		if patience ~= 0 then
			here.run(patience or 0.3)
		end
	end
	local function cross(player: any, blank: string, raw: string, patience: number?)
		unfold(player, full(player))
		write(player, blank, raw, patience)
	end
	local function told(player: any): { [string]: boolean }
		local list = {}
		for _, letter in here.post(player, "Notice") do
			list[letter[1]] = true
		end
		return list
	end
	local function lineOf(blank: string): any
		for _, line in sheet.lines do
			if line.blank == blank then
				return line
			end
		end
		return nil
	end
	local function hunts(id: string): number
		local count = 0
		for _, one in Creatures.Hunters() do
			count += if one.hunter.name == id then 1 else 0
		end
		return count
	end
	local function rest(): number -- whoever hunts for the contract, without those a surprise brought
		local count = 0
		for _, one in Creatures.Hunters() do
			count += if one.hunter.extra then 0 else 1
		end
		return count
	end
	local function models(name: string): number
		local count = 0
		for _, item in folder():GetDescendants() do
			count += if item:IsA("Model") and item.Name == name then 1 else 0
		end
		return count
	end
	local function clean(where: string)
		for _, text in here.errors do
			check(`{where}: {string.sub(text, 1, 400)}`, false)
		end
		table.clear(here.errors)
		table.clear(Guard.Seen)
	end
	local HOLDS = { "Swallowed", "Frozen", "Flight", "Detention", "Pawed", "Whirled", "Frog", "Copied", "SlowUntil", "Laced", "Turtle" }
	local function free(player: any): string
		for _, name in HOLDS do
			if player:GetAttribute(name) ~= nil then
				return name
			end
		end
		return if player.Character.HumanoidRootPart.Anchored then "Anchored" else ""
	end

	local function join(id: number, name: string): any
		local player = here.join(id, name)
		local root, humanoid = player.Character.HumanoidRootPart, player.Character.Humanoid
		root.Size, root.AssemblyLinearVelocity, root.AssemblyMass = V.new(2, 2, 1), V.new(0, 0, 0), 10
		humanoid.TakeDamage = function(_, much: number)
			humanoid.Health -= much
		end
		root.ApplyImpulse = function() end
		humanoid.HipHeight, humanoid.WalkSpeed, humanoid.JumpHeight, humanoid.Sit = 2, 16, 7.2, false
		return player
	end
	local ann, bob = join(1, "Ann"), join(2, "Bob")
	local PLAIN = { Target = "Cat", Place = "Forest", Monster = "Zombie", Twist = "Fog" }

	if exercise then
		return exercise({
			here = here, begin = begin, pass = pass, folder = folder, put = put, home = home, world = world,
			ann = ann, bob = bob, service = Service, guard = Guard, creatures = Creatures, strikes = Strikes,
			result = function() return result end, sheet = function() return sheet end,
		})
	end
	if part == "rules" then
		begin(PLAIN, 77)
		clean("the first contract")
		local lying = pens()
		check("one pen in every contract", #lying == 1)
		local spot
		for _, one in Storage.Lying() do
			spot = if one.id == lying[1].id then one.position else spot
		end
		local far = 0
		for _, site in (Depth :: any).Pen and {} or {} do
			far = math.max(far, site.walk)
		end
		check("it lies far from the capsule", (spot - Capsule.Origin.Position).Magnitude > 60)
		put(ann, spot + V.new(0, 2, 0))
		check("anybody can pick it up", Storage.Grab(ann, lying[1].id))
		Storage.Select(ann, 1)
		pass(0.3)
		check("its button is there", ann:GetAttribute("ToolReady") ~= nil)
		told(ann)
		write(ann, "Monster", "ghost")
		check("nobody writes without unfolding it", lineOf("Monster").id == "Zombie")
		unfold(bob, lying[1].id)
		check("nobody unfolds the pen of somebody else", bob:GetAttribute("PenUntil") == nil)
		unfold(ann, lying[1].id)
		check("it unfolds for 20 seconds", math.abs((ann:GetAttribute("PenUntil") or 0) - here.workspace:GetServerTimeNow() - 20) < 0.2)
		write(ann, "Place", "beach")
		check("the rent is paid", told(ann).PenRent and lineOf("Place").id == "Forest" and #pens() == 1 and ann:GetAttribute("PenUntil"))
		for _, bad in { 7, "", "Office", "Task" } :: { any } do
			write(ann, bad, "ghost")
		end
		write(ann, "Monster", 12)
		write(ann, "Monster", "   ")
		check("only what makes sense is read", told(ann).PenEmpty and #pens() == 1 and sheet.pen == nil)
		write(ann, "Monster", "rude")
		check("a refused word does not use up the pen", told(ann).PenCensored and #pens() == 1 and ann:GetAttribute("PenUntil"))
		write(ann, "Monster", "zombie")
		check("the same word is no other word", told(ann).PenSame and #pens() == 1)
		pass(21)
		check("when the time runs out the pen is still full", told(ann).PenTime and #pens() == 1 and ann:GetAttribute("PenUntil") == nil and Storage.Held(ann) ~= nil)
		clean("writing")

		-- Somebody leaves, drops it or is caught while the word is being read
		here.slow = 2
		unfold(ann, lying[1].id)
		here.run(Config.WriteAgain + 1)
		unfold(ann, lying[1].id)
		pass(0.1)
		if not ann:GetAttribute("PenUntil") then
			unfold(ann, lying[1].id)
		end
		write(ann, "Monster", "qwertz", 0.5)
		Storage.Drop(ann, 1)
		pass(3)
		check("whoever lets go of it writes no more", sheet.pen == nil and #pens() == 1 and ann:GetAttribute("PenUntil") == nil)
		here.slow = nil
		put(bob, spot + V.new(0, 2, 0))
		check("a friend goes on with it", Storage.Grab(bob, lying[1].id))
		Storage.Select(bob, 1)
		unfold(bob, lying[1].id)
		here.slow = 2
		write(bob, "Monster", "asdfgh", 0.5)
		here.quit(bob)
		Depth.Remove(bob, false)
		pass(3)
		here.slow = nil
		check("whoever leaves while writing writes nothing, and the pen stays", sheet.pen == nil and #pens() == 1 and pens()[1].place == "World")
		clean("leaving while writing")
		bob = join(2, "Bob")
		home(bob)

		-- Full slots
		for _ = 1, 4 do
			Storage.Give(bob, "Mug")
		end
		for _, one in Storage.Lying() do
			spot = if one.id == lying[1].id then one.position else spot
		end
		put(bob, spot + V.new(0, 2, 0))
		check("with full slots it stays where it is", not Storage.Grab(bob, lying[1].id) and #pens() == 1)
		for slot = 1, 4 do
			Storage.Drop(bob, slot)
		end
		clean("full slots")

		-- A word nobody listed goes the same way as on the form
		home(bob)
		table.clear(counted)
		here.run(Config.WriteAgain + 1)
		cross(bob, "Twist", "qwertz", 1)
		check("an unknown word is a surprise of head office", lineOf("Twist").pen and lineOf("Twist").swap and lineOf("Twist").id ~= "Fog" and lineOf("Twist").word == "QWERTZ")
		check("and it is counted", table.find(counted, "Twist/qwertz"))
		check("everybody sees who wrote it", sheet.pen and sheet.pen.by == "Bob" and sheet.pen.n == 1 and lineOf("Twist").old == "FOG")

		-- When it may not be used
		pass(6)
		local id = full(bob)
		Service.Extend(-(Service.Left(here.workspace:GetServerTimeNow()) - 61))
		unfold(bob, id)
		check("it still opens with 61 seconds left", bob:GetAttribute("PenUntil"))
		pass(2)
		check("but not in the last minute, not even unfolded", told(bob).PenLate and bob:GetAttribute("PenUntil") == nil)
		unfold(bob, id)
		check("nobody starts in the last minute", told(bob).PenLate)
		clean("the last minute")
		for what, change in {
			["the contract of the day"] = function(new: any)
				new.daily = "2027-01-02"
			end,
			["a contract of the quick shift"] = function(new: any)
				new.quickTime = 300
			end,
		} :: { [string]: any } do
			begin(PLAIN, 78, change)
			check(`no pen in {what}`, #pens() == 0)
			unfold(bob, full(bob))
			check(`and none of another contract either in {what}`, bob:GetAttribute("PenUntil") == nil)
			clean(what)
		end
		Service.Unload()
		Pen.Reset()
		check("nothing of it is left after a contract", #pens() == 0 and ann:GetAttribute("PenUntil") == nil)
	elseif part == "monsters" then
		begin(PLAIN, 77)
		clean("the start")
		home(ann)
		home(bob)
		local before = sheet.pay
		cross(ann, "Monster", "dragon")
		check("the old monster is gone at once", hunts("Zombie") == 0 and models("Zombie") == 0 and #Creatures.Hunters() == 0)
		check("a harder word pays more", sheet.pay > before and sheet.pen.n == 1)
		local early = table.clone(sheet)
		Rewrite.settle(early)
		check("but not to whoever leaves before it is there", early.pay == before and early.hard < sheet.hard and early.due == nil)
		pass(9)
		check("nobody comes too early", #Creatures.Hunters() == 0)
		pass(2)
		check("the new one is there after ten seconds", hunts("Dragon") == 1)
		local dear = sheet.pay
		Rewrite.settle(sheet)
		check("from then on it counts", sheet.pay == dear and dear > before)
		clean("the dragon")

		-- Everybody who may be held by one: first it has them, then the other one crosses it out
		local HOLD = {
			{ "Snake", "Swallowed" }, { "Yeti", "Frozen" }, { "Teacher", "Detained" }, { "Tiger", "Pawed" }, { "Wizard", "Frogged" }, { "Ninja", "Copied" }, { "Shoelace", "Laced" }, { "Tornado", "Whirled" },
		}
		for i, row in HOLD do
			local id, why = row[1], row[2]
			if not Fit.Rows.Monsters[id] then
				continue
			end
			cross(if i % 2 == 0 then ann else bob, "Monster", string.lower(id))
			if lineOf("Monster").id ~= id then
				Rewrites.Host.Left(0)
				lineOf("Monster").id = id
				sheet.monster = { id = id, form = "Whole", scale = 1, size = "Usual" }
				Rewrites.Apply("Monster", here.workspace:GetServerTimeNow())
			end
			pass(19)
			check(`{id} comes`, hunts(id) >= 1)
			local one: any = nil
			for _, hunter in Creatures.Hunters() do
				one = if hunter.hunter.name == id then hunter else one
			end
			if one then
				put(ann, world(one.x + 2, one.z))
				if why == "Pawed" then
					one.hunter.mind.paw = { id = 1 }
				end
				Curses.Struck(ann, why)
			end
			if why == "Swallowed" or why == "Pawed" or why == "Frozen" or why == "Frogged" or why == "Copied" then
				check(`{id} has somebody`, free(ann) ~= "")
			end
			ann:SetAttribute("SlowUntil", here.workspace:GetServerTimeNow() + 50)
			cross(bob, "Monster", "clown")
			check(`{id} lets go of everybody: {free(ann)}`, free(ann) == "")
			check(`nothing of {id} stays`, hunts(id) == 0 and models(id) == 0)
			pass(0.5)
			check(`and nothing of {id} comes back: {free(ann)}`, free(ann) == "")
			home(ann)
			clean(id)
		end
		pass(19)
		check("the last one is there, and only that one", hunts("Clown") == rest() and hunts("Clown") >= 1)

		-- Two changes within the ten seconds: only the last word comes
		Service.Extend(200)
		cross(ann, "Monster", "ghost")
		pass(4)
		cross(bob, "Monster", "robot")
		pass(8)
		check("the first of two words never comes", rest() == 0)
		pass(3)
		check("the second one does", hunts("Robot") >= 1 and hunts("Ghost") == 0)
		clean("two in a row")

		-- The giant outside
		cross(ann, "Monster", "kaiju")
		check("a giant hunts outside", sheet.monster.form == "Outside")
		pass(21)
		check("it is there", Giants.Look() ~= nil)
		cross(bob, "Monster", "chicken") -- no monster goes by that name, whatever comes instead
		check("a giant goes as well", Giants.Look() == nil and folder():FindFirstChild("Giant") == nil)
		clean("the giant")

		-- Everything that hunts can be written, and crossed out again
		local Huges, List = of("HugeService"), here.load("src/run/shared/Huge.luau").List
		local bodies = 0
		for id in Fit.Rows.Monsters do
			if id == "Kaiju" then
				continue
			end
			sheet.monster = { id = id, form = if List[id] then "Outside" else "Whole", scale = 1, size = "Usual" }
			Rewrites.Apply("Monster", here.workspace:GetServerTimeNow())
			pass(10.3)
			put(ann, world(6, 60))
			pass(if List[id] then 25 else 1) -- those that are huge by nature take longer to get going
			if List[id] then
				check(`{id} is there`, Huges.Look() ~= nil and folder():FindFirstChild("Huge") ~= nil)
			elseif Huges.Look() ~= nil or folder():FindFirstChild("Huge") then
				check(`something huge is still there with {id}`, false)
			end
			for _, item in folder():GetDescendants() do -- without the mark it would go in jerks on every screen, see GlideController
				if item.Name == "Huge" or (item.Name == "Body" and item.Parent:GetAttribute("Creature")) then
					bodies += 1
					check(`{item.Parent.Name}, {item.Name}: glides`, item:HasTag("Glide"))
				end
			end
			if Service.Left(here.workspace:GetServerTimeNow()) < 130 then
				Service.Extend(200)
			end
			home(ann)
			clean(`after {id}`)
		end
		check(`bodies to look at, {bodies}`, bodies > 30)
		local was = folder()
		begin(PLAIN, 90)
		check("a second contract has its own monster only", hunts("Zombie") == rest() and was.Parent == nil and sheet.pen == nil)
		pass(12)
		check("and nobody of the last one arrives", hunts("Zombie") == rest())
		clean("the second contract")
	elseif part == "problems" then
		begin(PLAIN, 77, function(new)
			new.monster = { id = "Zombie", form = "Whole", scale = 1, size = "Usual" }
		end)
		clean("the start")
		put(ann, world(0, 80))
		put(bob, world(6, 90))
		local own = {} -- what a map of this kind has on it without any problem
		for name in folder():GetAttributes() do
			own[name] = true
		end
		local gravity = 196.2
		local all = table.clone(Contract.twists)
		table.insert(all, "Fog")
		for i, id in all do
			if id == lineOf("Twist").id then
				continue
			end
			local old = lineOf("Twist").id
			pass(if i % 3 == 0 then 24 else 7) -- sometimes in the middle of its course
			local left = Service.Left(here.workspace:GetServerTimeNow())
			if left < 130 then
				Service.Extend(200)
			end
			sheet.twists = { id }
			lineOf("Twist").id = id
			Rewrites.Apply("Twist", here.workspace:GetServerTimeNow())
			for name, value in folder():GetAttributes() do
				if (Kinds[name] or not own[name]) and name ~= "OpenAt" and name ~= "MonsterSize" then
					check(`{old} is over at once: {name}`, not value)
				end
			end
			for _, player in crew() do
				for _, name in { "Ribbon", "RibbonAt", "It", "Bubble", "Candle", "Wax", "Fallen", "Golden", "Dancing", "Spotlit", "Tickle", "Call", "Snowball", "QuizAt", "Hiccups", "Head", "Stuck" } do
					check(`{old} leaves nobody with {name}`, player:GetAttribute(name) == nil or player:GetAttribute(name) == false)
				end
			end
			check(`{old} leaves everybody their size`, ann.Character:GetScale() == 1 and bob.Character:GetScale() == 1)
			check(`gravity is normal after {old}`, math.abs(here.workspace.Gravity - gravity) < 0.1)
			pass(4)
			check(`{id} waits five seconds`, not folder():GetAttribute(id))
			pass(1.5)
			check(`{id} starts`, folder():GetAttribute(id) ~= nil or not Kinds[id])
			if id == "LowGravity" then
				check("low gravity is low", here.workspace.Gravity < 100)
			end
			clean(`{old} to {id}`)
		end
		-- The clock
		local function swap(id: string)
			sheet.twists = { id }
			Rewrites.Apply("Twist", here.workspace:GetServerTimeNow())
			pass(5.2)
		end
		swap("Fog")
		local left = Service.Left(here.workspace:GetServerTimeNow())
		swap("Overtime")
		local less = Service.Left(here.workspace:GetServerTimeNow())
		check("overtime takes its share of what is left", math.abs(less - (left - 5) * 0.85) < 2)
		swap("Fog")
		check("and gives it back", math.abs(Service.Left(here.workspace:GetServerTimeNow()) - (left - 10.5)) < 3)
		local one = #Creatures.Hunters()
		swap("Double")
		pass(8)
		check("twice the trouble", #Creatures.Hunters() > one)
		swap("Fog")
		check("and back to one", #Creatures.Hunters() == one)
		clean("the clock")
		-- By hand, two in a row before the first has begun
		local so = Rewrites.Times()
		cross(ann, "Twist", "lava")
		pass(2)
		cross(bob, "Twist", "earthquake")
		pass(10)
		check("only the last word happens", folder():GetAttribute("Earthquake") and not folder():GetAttribute("Lava") and sheet.pen.n == so + 2 and #sheet.twists >= 1)
		begin(PLAIN, 91)
		pass(8)
		check("a second contract has its own problem only", folder():GetAttribute("Fog") and not folder():GetAttribute("Earthquake"))
		clean("the second contract")
	elseif part == "targets" then
		begin(PLAIN, 77)
		clean("the start")
		home(bob)
		local function bird(): any
			for _, item in folder():GetChildren() do
				if item:IsA("Model") and item.PrimaryPart and item.PrimaryPart:FindFirstChild("Catch") then
					return item
				end
			end
			return nil
		end
		local old = bird()
		local at = old.PrimaryPart.Position
		cross(ann, "Target", "pizza")
		check("the thing is another one right where it was", bird() and bird().Name == "Pizza" and old.Parent == nil and models("Cat") == 0 and (bird().PrimaryPart.Position - at).Magnitude < 12)
		clean("the pizza")
		-- Everything there is to catch, one after the other
		local function become(id: string)
			sheet.spec = table.clone(sheet.spec)
			local was = sheet.spec.target
			sheet.spec.target, sheet.size = id, 1
			Rewrites.Apply("Target", here.workspace:GetServerTimeNow())
			check(`{id} is there`, bird() and bird().Name == id)
			check(`{was} is gone`, was == id or models(was) == 0)
			local tales = 0
			for _, item in folder():GetChildren() do
				tales += if item.Name == "Tale" then 1 else 0
			end
			local trick = (Tricks.List[id] or {}).trick
			check(`no flags of {was} beside {id}`, tales == 0 or trick == "Podium" or trick == "Cross" or trick == "Slow" or trick == "Key")
			if Service.Left(here.workspace:GetServerTimeNow()) < 100 then
				Service.Extend(200)
			end
			put(ann, world(0, 60))
			pass(1.2)
			home(ann)
			clean(`{was} to {id}`)
		end
		local all = {}
		for _, thing in Blanks.Things.Target do
			if Creatures.Knows(thing.id) then
				table.insert(all, thing.id)
			end
		end
		for _, id in all do
			become(id)
		end
		-- In somebody's arms it cannot be changed, on the floor it can
		become("Cat")
		put(ann, bird().PrimaryPart.Position + V.new(2, 0, 0))
		for _ = 1, 30 do
			if Service.Target() == "Carried" then
				break
			end
			put(ann, bird().PrimaryPart.Position + V.new(2, 0, 0))
			Service.Catch(ann)
			pass(0.3)
		end
		check("caught", Service.Target() == "Carried")
		unfold(bob, full(bob))
		told(bob)
		write(bob, "Target", "burger")
		check("not while somebody carries it", told(bob).PenCarried and sheet.spec.target == "Cat" and #pens() >= 1)
		put(ann, world(0, 60))
		pass(0.2)
		Service.PutDown(ann, true)
		pass(0.2)
		write(bob, "Target", "burger")
		check("but on the floor", sheet.spec.target == "Burger" and bird().Name == "Burger" and Service.Target() == "Floor" and bird().PrimaryPart.Catch.Enabled)
		clean("on the floor")
		for _, id in all do -- and everything else when it was caught already
			become(id)
			check(`{id} was caught already`, Service.Target() == "Floor")
		end
		become("Cat")
		put(ann, bird().PrimaryPart.Position + V.new(2, 0, 0))
		Service.Catch(ann)
		home(ann)
		pass(0.3)
		check("the new one is brought home", Service.Target() == "Aboard")
		home(bob)
		told(bob)
		cross(bob, "Target", "taco")
		check("and then it stays what it is", told(bob).PenAboard and sheet.spec.target == "Cat")
		clean("aboard")
		-- Behind a lock
		here.workspace:SetAttribute("DevLock", "Generators")
		begin({ Target = "Cat", Place = "Forest", Monster = "Zombie", Twist = "Fog" }, 92)
		check("there is a lock", Lock.Locked())
		told(ann)
		cross(ann, "Target", "taco")
		check("not while it is locked away", told(ann).PenLocked and sheet.spec.target == "Cat")
		here.workspace:SetAttribute("DevLock", "Cards")
		begin({ Target = "Cat", Place = "Forest", Monster = "Zombie", Twist = "Fog" }, 93)
		if Lock.Locked() then
			Service.Extend(200)
		cross(ann, "Monster", "ghost")
			pass(3)
			local cards = 0
			for _, item in folder():GetChildren() do
				cards += if item.Name == "HunterCard" then 1 else 0
			end
			check("the card of a monster that went stays", cards == 1)
		end
		here.workspace:SetAttribute("DevLock", nil)
		clean("the locks")
	end
	if #failed > 0 then
		error(`{#failed} of {checks} failed:\n{table.concat(failed, "\n")}`, 0)
	end
	return `{checks} passed`
end
