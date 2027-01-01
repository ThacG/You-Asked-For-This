--!strict
-- Reviews: every target has one wish of its own, a careful round and a careless one end in clearly different reviews, and the service on the
-- pretend server sees what it should.
return function(theatre: any, run: any, server: any, common: any): string
	local Care, Wishes, Reviews, Tally = require(server.Care), require(run.Wishes), require(run.Reviews), require(server.Tally)
	local Difficulty, Objectives, Tricks = require(run.Difficulty), require(run.Objectives), require(run.Tricks)
	local Index, Stats, Shop = require(common.shared.Index), require(common.shared.Stats), require(common.shared.Shop)
	local passed, failed = 0, {}
	local function test(name: string, fn: () -> ())
		local ok, problem = pcall(fn)
		if ok then
			passed += 1
		else
			table.insert(failed, `{name}: {problem}`)
		end
	end
	local function eq(got: any, want: any)
		if got ~= want then
			error(`expected {want}, got {got}`, 2)
		end
	end
	local LEADS = { Ball = true, Follow = true, Trust = true, Slow = true, Key = true }

	-- The lines
	test("every target has one wish, and no two are the same", function()
		local seen: { [string]: string } = {}
		for target in Difficulty.List.Target do
			local wish = Wishes.List[target]
			assert(wish, `{target} has no wish`)
			assert(Care.Measures[wish.measure], `nobody counts {wish.measure}`)
			assert((wish.least == nil) ~= (wish.most == nil), `{target} wants nothing or two things`)
			for _, line in { wish.hint, wish.glad, wish.good, wish.bad, wish.index } do
				assert(not seen[line], `{target} and {seen[line]} say the same: {line}`)
				seen[line] = target
			end
			for _, line in { wish.hint, wish.glad } do
				assert(#line <= 52, `too long for a note: {line}`)
			end
			assert(#wish.good <= 62 and #wish.bad <= 62 and #wish.index <= 92, `too long: {target}`)
			local what = `{wish.measure} {wish.least and "least" or "most"}`
			assert(not seen[what], `{target} wants what {seen[what]} wants`)
			seen[what] = target
		end
		for target in Wishes.List do
			assert(Difficulty.List.Target[target], `{target} is no target`)
		end
	end)
	test("enough lines, and all of them are short", function()
		local moments = 0
		for stars = 1, 5 do
			assert(#Reviews.Openings[stars] >= 6, `{stars} stars`)
		end
		for _, list in { Reviews.Bad, Reviews.Good, Reviews.Service.Bad, Reviews.Service.Good } :: { any } do
			for _, one in list do
				moments += #one.lines
				for _, line in one.lines do
					assert(#line <= 66, line)
				end
			end
		end
		print(`{moments} moment lines`)
		assert(moments >= 40, `only {moments} moments`)
		for id, row in Objectives.List do
			assert(row.ends == "Carry" or id == "Escort" or Reviews.Tasks[id], `nobody writes about {id}`)
		end
	end)

	-- Rounds. A walk in map space, ten looks a second.
	local DT = 0.1
	type Round = { r: any, now: number, x: number, y: number, z: number, turn: number, mode: string, said: { string }, tx: number, tz: number, hunter: number, sneak: boolean, hurry: boolean, pockets: number, air: boolean }
	local function open(target: string): Round
		return { r = Care.new(target), now = 0, x = 0, y = 3, z = 120, turn = math.pi, mode = "Loose", said = {}, tx = 0, tz = 126, hunter = 200, sneak = false, hurry = false, pockets = 1, air = false }
	end
	local function look(w: Round): any
		return { id = 1, x = w.x, y = w.y, z = w.z, fx = math.sin(w.turn), fz = math.cos(w.turn), sneak = w.sneak, hurry = w.hurry, air = w.air, pockets = w.pockets, hunter = w.hunter, home = math.sqrt(w.x ^ 2 + w.z ^ 2), inside = w.z < 0, water = false }
	end
	local function tick(w: Round, vx: number?, vz: number?)
		w.now += DT
		w.x, w.z = w.x + (vx or 0) * DT, w.z + (vz or 0) * DT
		if w.mode == "Held" or w.mode == "Led" then
			w.tx, w.tz = w.x, w.z - (if w.mode == "Led" then 3 else 0)
		end
		local say = Care.step(w.r, w.mode, look(w), w.tx, w.tz, w.now, DT, true)
		if say then
			table.insert(w.said, say)
		end
	end
	local function pass(w: Round, seconds: number, vx: number?, vz: number?)
		for _ = 1, math.floor(seconds / DT + 0.5) do
			tick(w, vx, vz)
		end
	end
	local function hop(w: Round, vz: number?)
		w.air, w.y = true, w.y + 3
		pass(w, 0.4, 0, vz)
		w.air, w.y = false, w.y - 3
		pass(w, 0.4, 0, vz)
	end
	local function held(target: string): string
		return if LEADS[Tricks.List[target].trick] then "Led" else "Held"
	end
	local function walkHome(w: Round, pace: number?)
		w.turn = math.pi
		local speed = pace or 12
		while w.z > 1 do
			tick(w, 0, -speed)
		end
	end
	local function finish(w: Round, left: number?)
		Care.home(w.r, w.now, left or 100, look(w))
	end
	-- What somebody does who has found out the wish. Each by its measure: before it is picked up, and with it.
	local BEFORE: { [string]: (Round) -> () } = {
		Greet = function(w) for _ = 1, 3 do hop(w) end end,
		Wait = function(w) pass(w, 5) end,
		Bow = function(w) w.sneak = true; pass(w, 4); w.sneak = false end,
		Look = function(w) w.turn = 0; pass(w, 5) end,
		Round = function(w)
			for i = 0, 70 do
				local angle = math.pi + i / 70 * 2 * math.pi
				w.x, w.z = w.tx + math.sin(angle) * 6, w.tz + math.cos(angle) * 6
				tick(w)
			end
		end,
	}
	local WITH: { [string]: (Round) -> () } = {
		Sneak = function(w) w.sneak = true; pass(w, 11, 0, -4); w.sneak = false end,
		Stops = function(w) for _ = 1, 4 do pass(w, 1.2, 0, -12); pass(w, 1) end end,
		Nap = function(w) pass(w, 9) end,
		Floor = function(w) Care.loose(w.r, "Hand", false); w.mode = "Floor"; pass(w, 7); w.mode = held(w.r.of) end,
		Jump = function(w) if w.r.wish.least then for _ = 1, 6 do hop(w, -8) end end end,
		Home = function(w) if w.r.wish.least then pass(w, 62, 0, -0.5) end end,
		Ducks = function(w) for _ = 1, 3 do w.sneak = true; pass(w, 0.5); w.sneak = false; pass(w, 0.5) end end,
		Side = function(w) w.turn = math.pi / 2; pass(w, 7, 0, -6); w.turn = math.pi end,
		Back = function(w) w.turn = 0; pass(w, 6, 0, -6); w.turn = math.pi end,
		Line = function(w) pass(w, 5, 0, -12) end,
		Hurry = function(w) if w.r.wish.least then w.hurry = true; pass(w, 11, 0, -8); w.hurry = false end end,
		Loud = function(w) if w.r.wish.least then for _ = 1, 3 do Care.noise(w.r, w.now); pass(w, 1.5) end end end,
		Door = function(w) w.z = 8; pass(w, 6) end,
		Danger = function(w) if w.r.wish.least then w.hunter = 20; pass(w, 6); w.hunter = 200 end end,
		Rest = function(w) pass(w, 13) end,
		Held = function(w) pass(w, 46, 0, -1) end,
		Walk = function(w) pass(w, 12, 12, 0); pass(w, 12, -12, 0) end,
		Shakes = function(w) for i = 1, 9 do for _ = 1, 4 do w.turn += if i % 2 == 0 then 0.15 else -0.15; tick(w) end end end,
		Spin = function(w) for _ = 1, 100 do w.turn += 0.2; tick(w) end end,
		Cheer = function(w) w.z = 30; for _ = 1, 3 do hop(w) end end,
		Farther = function(w) pass(w, 4, 0, 12) end,
		Pat = function(w) w.sneak = true; pass(w, 6); w.sneak = false end,
		Pockets = function(w) w.pockets = if w.r.wish.least then 4 else 0 end,
		SneakIn = function(w) w.sneak = true end,
	}
	local facts = function(r: any): any
		return { drops = r.drops, throws = r.throws, hits = r.hits, wet = r.wet, loud = r.loud, hands = r.hands, held = r.held, danger = r.danger, jumps = r.jumps, hurry = r.hurry, still = r.still, walk = r.walk, rest = r.rest, water = r.water, left = 0.3, broken = 0, downs = 0, mates = 2 }
	end
	local function careful(target: string): Round
		local w = open(target)
		w.r.of = target
		local wish = Wishes.List[target]
		if wish.measure == "Taken" and wish.least then
			pass(w, wish.least + 2)
		end
		pass(w, 1)
		if BEFORE[wish.measure] then
			BEFORE[wish.measure](w)
		end
		w.x, w.z = w.tx, w.tz - 2
		w.mode = held(target)
		tick(w)
		local act = WITH[wish.measure]
		if act and not (wish.measure == "Stops" and wish.most) then
			act(w)
		end
		walkHome(w)
		if wish.measure == "JumpIn" then
			hop(w, -2)
		elseif wish.measure == "BackIn" then
			w.turn = 0; pass(w, 1, 0, -4)
		elseif wish.measure == "Shot" then
			w.tz -= 4; tick(w, 0, 0); w.mode = "Led"; w.r.rush = 40
		end
		finish(w)
		return w
	end
	-- Everything that upsets anybody, and nothing that anybody asked for.
	local function careless(target: string): Round
		local w = open(target)
		local wish = Wishes.List[target]
		if wish.measure == "Taken" and wish.most then
			w.now = 0; pass(w, 100)
		end
		w.x, w.z, w.mode = w.tx, w.tz - 2, held(target)
		tick(w)
		if wish.most then
			w.hurry = true; pass(w, 4); w.hunter = 15; pass(w, 6); w.hunter = 200; pass(w, 60); hop(w); hop(w); w.hurry = false
			w.y += 14; tick(w); w.y += 0; tick(w)
			for _ = 1, 5 do
				pass(w, 1.2, 0, -12); pass(w, 1)
				Care.noise(w.r, w.now)
			end
			w.r.startY = w.y -- home is not up here
			if wish.measure == "Away" then
				w.mode = "Floor"; w.x = 90; pass(w, 10); w.x = w.tx; w.mode = "Led"
			end
		end
		for i = 1, 3 do
			pass(w, 0.3, if i % 2 == 0 then 6 else -6, -8)
			Care.loose(w.r, nil, i == 2)
			w.mode = "Floor"
			w.x += 40; tick(w); w.x -= 40
			w.mode = held(target); tick(w)
			Care.hit(w.r, w.now)
		end
		local hasty = 0
		w.turn = math.pi
		while w.z > 1 do
			tick(w, if math.floor(hasty / 20) % 2 == 0 then 9 else -9, -10)
			hasty += 1
		end
		if wish.measure ~= "Left" then
			finish(w)
		else
			finish(w, 3)
		end
		return w
	end
	for target in Difficulty.List.Target do
		test(`{target}, carefully`, function()
			local w = careful(target)
			assert(Care.fulfilled(w.r), `wish {Wishes.List[target].measure} not fulfilled: {w.r.have}`)
			eq(Care.stars(w.r), 5)
			assert(#w.said <= 3, "it talks too much")
			local words = Reviews.write(target, 5, true, facts(w.r), 7)
			eq(words.own, Wishes.List[target].good)
			assert(#words.text + #words.own <= 170, words.text)
		end)
		test(`{target}, carelessly`, function()
			local w = careless(target)
			assert(not Care.fulfilled(w.r), `wish {Wishes.List[target].measure} fulfilled by accident: {w.r.have}`)
			eq(Care.stars(w.r), 1)
			local words, good = Reviews.write(target, 1, false, facts(w.r), 7), Reviews.write(target, 5, true, facts(careful(target).r), 7)
			eq(words.own, Wishes.List[target].bad)
			assert(words.text ~= good.text)
		end)
	end
	test("it grumbles about its wish, and cheers once it is fulfilled", function()
		local quiet, glad = {}, {}
		for target, wish in Wishes.List do
			local said = table.concat(careful(target).said, " ") .. table.concat(careless(target).said, " ")
			if not string.find(said, "Grumble") then
				table.insert(quiet, target)
			end
			if wish.least and wish.measure == "Sneak" then
				table.insert(glad, string.find(said, "Cheer") ~= nil)
			end
		end
		table.sort(quiet)
		eq(table.concat(quiet, " "), ""); eq(glad[1], true)
	end)

	-- Stars and tips
	local function stars(drops: number, throws: number, hits: number, wish: boolean, target: string?): number
		local r = Care.new(target or "Cat")
		for _ = 1, drops do Care.loose(r, nil, false) end
		for _ = 1, throws do Care.loose(r, "Throw", false) end
		for i = 1, hits do Care.hit(r, i * 5) end
		r.have = if wish then 99 else 0
		Care.home(r, 50, 50, nil)
		return Care.stars(r)
	end
	test("the table of stars", function()
		eq(stars(0, 0, 0, true), 5); eq(stars(0, 0, 0, false), 4); eq(stars(1, 0, 0, false), 3); eq(stars(1, 0, 0, true), 4); eq(stars(3, 0, 0, false), 2)
		eq(stars(3, 0, 1, false), 1); eq(stars(9, 9, 9, false), 1); eq(stars(0, 0, 1, true), 4); eq(stars(0, 3, 0, false), 3); eq(stars(0, 5, 0, false, "Potato"), 4)
	end)
	test("put down gently or its own fault is no drop", function()
		local r = Care.new("Cow")
		Care.loose(r, "Hand", false); Care.loose(r, "Itself", true); eq(r.drops, 0); eq(r.wet, 0)
		Care.hit(r, 1); Care.hit(r, 1.5); eq(r.hits, 1); Care.hit(r, 4); eq(r.hits, 2)
	end)
	test("the tip is never a fine", function()
		for i, share in { 0, 0, 5, 10, 20 } do
			eq(Care.tip(i, 100), share)
		end
		eq(Care.tip(5, -50), 0); eq(Care.tip(3, 0), 0)
	end)
	test("a piano that lives downstairs has to come up", function()
		for up, fine in { [0] = true, [14] = true } do
			local w = open("Piano")
			w.mode = "Held"; tick(w)
			for _ = 1, up do
				w.y += 1; tick(w, 0, -5)
			end
			finish(w); eq(Care.fulfilled(w.r), fine)
		end
		local w = open("Piano")
		w.mode = "Held"; tick(w)
		for i = 1, 28 do
			w.y += if i <= 14 then 1 else -1; tick(w, 0, -5)
		end
		finish(w); eq(Care.fulfilled(w.r), false)
	end)
	test("customers look at time, damage and noise", function()
		eq(Care.service({ left = 0.6, broken = 0, loud = 2, downs = 0 }), 5); eq(Care.service({ left = 0.1, broken = 30, loud = 60, downs = 4 }), 1); eq(Care.service({ left = 0.2, broken = 4, loud = 12, downs = 1 }), 3)
		local good, bad = {}, {}
		for task in Reviews.Tasks do
			local f = facts(Care.new("Cat"))
			good[task], bad[task] = Reviews.serve(task, "Cat", 5, f, 3), Reviews.serve(task, "Cat", 1, f, 3)
			assert(good[task].own ~= bad[task].own); assert(string.find(good[task].own, "cat"), good[task].own)
		end
	end)

	-- Profile and index
	test("the wish is found for good, and the average is written down", function()
		local sheet = { hard = 4, depth = 1, task = "Catch", spec = { location = "Beach", target = "Cat" }, twists = {} }
		Tally.start(nil)
		Tally.contract({ 1 }, sheet, true); Tally.add(1, "Review"); Tally.add(1, "Stars", 4)
		local first = Tally.close({ 1 }, {})["1"]
		eq(first.index.CCat[2], 0)
		Tally.contract({ 1 }, sheet, true); Tally.add(1, "Review"); Tally.add(1, "Stars", 5); Tally.add(1, "WishCat")
		local career = Tally.close({ 1 }, {})["1"]
		eq(career.index.CCat[2], 1); eq(career.n.WishCat, nil); eq(career.n.Stars, 9)
		local book = {}
		Index.add(book, "CCat", 2, career.index.CCat[2], 5); Index.add(book, "CCat", 1, 0, 6)
		eq(Index.clean(book).CCat[2], 1)
		for _, one in Index.view(book, "Catches").open do
			eq(one.best, 1)
		end
		local profile = Shop.fill(nil)
		eq(Stats.text("stars", Stats.view(profile, 0).stars), "None yet")
		profile.stats.stars, profile.stats.reviews = 9, 2
		eq(Stats.text("stars", Stats.view(profile, 0).stars), "4.5 of 5"); eq(Stats.Of.Review, "reviews"); eq(Stats.Of.Stars, "stars")
	end)

	-- The service
	local function stage(target: string, task: string?): any
		local here = theatre(true)
		local base = "src/run/server/"
		local V = here.Vector3
		here.stand(base .. "Services/CapsuleService.luau", { Threshold = here.CFrame.new(0, 0, 0), Contains = function(at: any)
			return at.Z < 0
		end })
		here.hunters = {}
		here.creatures = { Hunters = function()
			return here.hunters
		end }
		here.stand(base .. "Services/CreatureService.luau", here.creatures)
		here.stand(base .. "Services/StorageService.luau", { Pockets = function()
			return { 1, 2 }
		end })
		here.state = here.load(base .. "Services/StateService.luau")
		here.tally = here.load(base .. "Tally.luau")
		here.care = here.load(base .. "Services/CareService.luau")
		here.state.Init()
		here.care.Start()
		here.tally.start(nil); here.tally.doors()
		here.me, here.you = here.join(1, "Ann", V.new(0, 3, 60)), here.join(2, "Bob", V.new(5, 3, 60))
		here.crew = { here.me, here.you }
		here.bird = here.make("Model", target, here.workspace)
		here.make("Part", "HumanoidRootPart", here.bird)
		here.bird:PivotTo(here.CFrame.new(0, 3, 64))
		here.sheet = { spec = { target = target, location = "Beach" }, task = task or "Catch", seed = 11, depth = 1, seconds = 200 }
		here.care.Load(here.sheet)
		here.left = 150
		function here.pass(seconds: number, carrier: any?, state: string?, vz: number?)
			for _ = 1, math.floor(seconds / 0.1 + 0.5) do
				here.run(0.1)
				if carrier then
					local root = carrier.Character.HumanoidRootPart
					root.CFrame = here.CFrame.new(root.Position + V.new(0, 0, (vz or 0) * 0.1))
					here.bird:PivotTo(root.CFrame)
				end
				here.care.Step(1000 + here.now, here.bird, carrier, state or (if carrier then "Carried" else "Loose"), true, here.left, here.crew)
			end
		end
		function here.review(): any
			local text = here.replicated:FindFirstChild("RunState"):GetAttribute("Review")
			return text and here.services.HttpService:JSONDecode(text)
		end
		return here
	end
	test("a careful crew gets five stars and a fifth on top", function()
		local here = stage("Cat")
		here.pass(1)
		here.care.Moved(nil, here.me, false); here.me:SetAttribute("Carrying", "Cat"); here.me:SetAttribute("Gait", "Sneak")
		here.pass(11, here.me, nil, -4); here.pass(4, here.me) -- it says so once its last word is long enough ago
		here.care.Moved(here.me, nil, true)
		eq(here.care.Close(here.sheet, 100, here.crew), 20)
		local review = here.review()
		eq(review.stars, 5); eq(review.by, "THE CAT"); eq(review.wish, true); eq(review.own, Wishes.List.Cat.good); eq(here.tally.of(2, "WishCat"), 1); eq(here.tally.of(1, "Stars"), 5)
		local notes = {}
		for _, letter in here.post(here.me, "Notice") do
			table.insert(notes, letter[2].line)
		end
		eq(table.find(notes, Wishes.List.Cat.glad) ~= nil, true); eq(#here.post(here.you, "Notice") > 0, true)
		here.care.Load(here.sheet); eq(here.review(), nil)
	end)
	test("a careless crew gets one star and no fine", function()
		local here = stage("Cat")
		for i = 1, 3 do
			here.care.Moved(nil, here.me, false); here.me:SetAttribute("Carrying", "Cat")
			here.pass(2, here.me, nil, -8)
			here.care.Hurt(here.me); here.care.Hurt(here.you)
			here.care.Moved(here.me, nil, false); here.me:SetAttribute("Carrying", nil)
			here.pass(1, nil, "Floor")
		end
		here.care.Moved(nil, here.me, false); here.pass(1, here.me); here.care.Moved(here.me, nil, true)
		eq(here.care.Close(here.sheet, 100, here.crew), 0)
		eq(here.review().stars, 1); eq(here.review().wish, false)
	end)
	test("what the thing itself does is not held against them", function()
		local here = stage("Cow")
		here.care.Moved(nil, here.me, false); here.me:SetAttribute("Carrying", "Cow"); here.pass(1, here.me)
		here.care.Mercy = true; here.care.Hurt(here.me); here.care.Mercy = false
		here.care.Say("Itself"); here.care.Moved(here.me, nil, false); here.pass(1, nil, "Floor")
		here.care.Moved(nil, here.me, false); here.pass(1, here.me)
		here.me.Character.HumanoidRootPart.AssemblyLinearVelocity = here.Vector3.zero
		here.care.Say("Hand"); here.care.Moved(here.me, nil, false); here.pass(7, nil, "Floor")
		here.care.Moved(nil, here.me, false); here.pass(1, here.me); here.care.Moved(here.me, nil, true)
		here.care.Close(here.sheet, 100, here.crew); eq(here.review().stars, 5)
	end)
	test("a word that nobody used is not kept for the next drop", function()
		local here = stage("Cat")
		here.care.Moved(nil, here.me, false); here.care.Say("Itself"); here.pass(0.2, here.me); here.care.Moved(here.me, nil, false)
		here.care.Moved(nil, here.me, false); here.care.Moved(here.me, nil, true)
		here.care.Close(here.sheet, 100, here.crew); eq(here.review().stars, 3)
	end)
	test("noise is counted beside it", function()
		local here = stage("Cake")
		here.care.Moved(nil, here.me, false); here.me:SetAttribute("Carrying", "Cake")
		for _ = 1, 3 do
			here.pass(2, here.me, nil, -2); here.creatures.Ear(60, here.me.Character.HumanoidRootPart.Position)
			here.creatures.Ear(60, here.Vector3.new(400, 0, 400)); here.creatures.Ear(10, here.me.Character.HumanoidRootPart.Position)
		end
		here.care.Moved(here.me, nil, true); here.care.Close(here.sheet, 100, here.crew); eq(here.review().wish, true)
	end)
	test("with nothing to carry the customer writes, and an extra gets none", function()
		local here = stage("Cat", "Photo")
		here.pass(5)
		eq(here.care.Close(here.sheet, 100, here.crew), 20)
		eq(here.review().by, "THE CUSTOMER"); eq(here.review().own, "The cat looks better in the pictures than I do.")
		here.sheet.extra = {}
		here.care.Load(here.sheet); eq(here.care.Close(here.sheet, 100, here.crew), 0); eq(here.review(), nil)
	end)
	test("somebody who leaves while carrying it", function()
		local here = stage("Cat")
		here.care.Moved(nil, here.me, false); here.pass(1, here.me)
		here.quit(here.me); here.crew = { here.you }
		here.care.Moved(here.me, nil, false); here.pass(1, nil, "Floor")
		here.care.Moved(nil, here.you, false); here.pass(1, here.you); here.care.Moved(here.you, nil, true)
		eq(here.care.Close(here.sheet, 100, here.crew) >= 0, true); eq(here.review().stars, 3)
	end)

	return `{passed} passed, {#failed} failed\n{table.concat(failed, "\n")}`
end
