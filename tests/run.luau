--!strict
-- Rules for a capsule run, without players, places or waiting.
-- Run it in Studio: call the returned function with the modules named below.
return function(M: { Run: any, Ledger: any, Contract: any, RunConfig: any, Capsules: any, Blanks: any, Desk: any, Fit: any, Surprises: any, Words: any, Problems: any, RunText: any, Tricks: any, Kinds: any, Unfinished: any }): string
	local Run, Ledger, Contract, Config, Capsules, Blanks, Desk, Fit, Surprises, Words = M.Run, M.Ledger, M.Contract, M.RunConfig, M.Capsules, M.Blanks, M.Desk, M.Fit, M.Surprises, M.Words
	local Problems, RunText = M.Problems, M.RunText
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
	local desk = Desk.new(Contract, Config, Blanks, Fit)
	local function start(...: string): any
		local crew = { ... }
		local run = Run.new(Config, desk, "run-1", "Stapler", crew, 7, 0)
		for _, id in crew do
			Run.arrive(run, id, 0)
		end
		return run
	end
	-- From an empty form to open doors, with everything left to the dice. Returns the time.
	local function toDoors(run: any, now: number): number
		eq(run.phase, "Write")
		Run.begin(run, now)
		now += Config.WriteTime + Config.WriteGrace + 1e-6
		eq(Run.tick(run, now), "reveal")
		now = run.endsAt
		eq(Run.tick(run, now), "travel")
		Run.ready(run)
		now = run.endsAt
		eq(Run.tick(run, now), "open")
		return now
	end
	-- The same up to the vote after that contract.
	local function toVote(run: any, now: number): number
		if run.phase == "Boarding" then
			eq(Run.tick(run, now), "write")
		end
		now = toDoors(run, now) + 50
		eq(Run.settleContract(run, "won", false, now), true)
		eq(run.phase, "Vote")
		return now
	end

	-- Boarding
	test("a full crew starts writing at once", function()
		eq(Run.tick(start("ann", "bob"), 0), "write")
	end)
	test("nobody writes until everyone has loaded", function()
		local run = start("ann", "bob")
		Run.tick(run, 0)
		eq(run.endsAt, nil); eq(Run.write(run, "ann", {}, 5), false); eq(Run.tick(run, 500), nil)
		Run.begin(run, 30); eq(run.endsAt, 30 + Config.WriteTime)
		Run.begin(run, 40); eq(run.endsAt, 30 + Config.WriteTime) -- only once
	end)
	test("a missing player is waited for, then the run starts without them", function()
		local run = Run.new(Config, desk, "r", "Stapler", { "ann", "bob" }, 7, 0)
		eq(Run.arrive(run, "ann", 5), 1)
		eq(Run.tick(run, 39.9), nil); eq(Run.tick(run, 40), "write")
		Run.begin(run, 40)
		for _, blank in Blanks.Order do eq(run.asks[blank], "ann") end
		eq(Run.arrive(run, "bob", 60), 2)
	end)
	test("strangers get no seat", function()
		eq(Run.arrive(start("ann"), "eve", 1), nil)
	end)
	test("a run nobody reaches fails", function()
		local run = Run.new(Config, desk, "r", "Stapler", { "ann" }, 7, 0)
		eq(Run.tick(run, 40), "failed"); eq(run.outcome, "Failed")
	end)
	test("the doors wait for the map, and then for a moment", function()
		local run = start("ann")
		Run.tick(run, 0); Run.begin(run, 0); Run.tick(run, 24); eq(Run.tick(run, 60), "travel")
		eq(Run.tick(run, 100), nil)
		Run.ready(run, 100); eq(Run.tick(run, 101), nil); eq(Run.tick(run, 102), "open")
	end)

	-- Writing the contract
	local function writing(...: string): any
		local run = start(...)
		Run.tick(run, 0); Run.begin(run, 0)
		return run
	end
	local function said(word: string, id: string?): any
		return { word = word, id = id }
	end
	test("everyone gets a fair share of blanks, and a different one each contract", function()
		for size = 1, 4 do
			local crew = { "ann", "bob", "cat", "dan" }
			for i = size + 1, 4 do crew[i] = nil end
			local had = {}
			for turn = 1, 4 do
				local count, asks = {}, Blanks.deal(crew, turn)
				for _, blank in Blanks.Order do
					local id = asks[blank]
					assert(id, "a blank without a writer")
					count[id] = (count[id] or 0) + 1; had[id .. blank] = true
				end
				for _, id in crew do
					assert((count[id] or 0) >= math.floor(4 / size) and count[id] <= math.ceil(4 / size), "unfair share")
				end
			end
			for _, id in crew do
				if size ~= 2 then for _, blank in Blanks.Order do assert(had[id .. blank], `{id} never got {blank} in a crew of {size}`) end end
			end
		end
	end)
	test("the contract is what the crew wrote", function()
		local run = writing("ann")
		eq(Run.write(run, "ann", { Target = said("hen", "Chicken"), Place = said("store", "Supermarket"), Monster = said("raptor", "Dinosaur"), Twist = said("ice", "Slippery") }, 6), true)
		eq(Run.tick(run, 6), "reveal") -- at once, nobody is left to wait for
		eq(#run.sheet.lines, 4); eq(run.sheet.lines[1].word, "HEN"); eq(run.sheet.twists[1], "Slippery"); eq(#run.sheet.twists, 1)
		eq(run.sheet.spec.target, "Chicken"); eq(run.sheet.spec.location, "Supermarket")
	end)
	test("words stay secret until the reveal and only your own blanks count", function()
		local run = writing("ann", "bob")
		local all = { Target = said("hen", "Chicken"), Place = said("shop", "Supermarket"), Monster = said("lizard", "Dinosaur"), Twist = said("soap", "Slippery") }
		eq(Run.write(run, "ann", all, 1), true); eq(run.sheet, nil)
		local n = 0
		for blank in run.words do n += 1; eq(run.asks[blank], "ann") end
		eq(n, 2)
		eq(Run.write(run, "ann", all, 2), false); eq(Run.write(run, "eve", all, 2), false) -- once, and no strangers
		eq(Run.tick(run, 10), nil)
	end)
	test("missing words are filled by the dice after twenty seconds", function()
		local run = writing("ann", "bob")
		eq(Run.tick(run, Config.WriteTime), nil) -- the last words may still arrive
		eq(Run.tick(run, Config.WriteTime + Config.WriteGrace), "reveal")
		for _, line in run.sheet.lines do assert(line.word and line.word ~= "" and line.by == nil and not line.swap, "empty line") end
	end)
	test("a writer who leaves is not waited for", function()
		local run = writing("ann", "bob")
		Run.write(run, "ann", {}, 3); eq(Run.tick(run, 4), nil)
		Run.leave(run, "bob", 5); eq(Run.tick(run, 5), "reveal")
	end)
	test("a writer who comes back in time still has their blanks", function()
		local run = writing("ann", "bob", "cat")
		Run.leave(run, "bob", 2); Run.arrive(run, "bob", 6)
		eq(Run.write(run, "bob", {}, 7), true)
	end)
	test("someone who arrives late does not block the others", function()
		local run = Run.new(Config, desk, "r", "Stapler", { "ann", "bob" }, 7, 0)
		Run.arrive(run, "ann", 0); Run.tick(run, 40); Run.begin(run, 40); Run.arrive(run, "bob", 45)
		eq(Run.write(run, "bob", {}, 46), false); Run.write(run, "ann", {}, 47); eq(Run.tick(run, 47), "reveal")
	end)
	test("a skip shows every word at once and then closes", function()
		local run = writing("ann", "bob", "cat", "dan")
		for _, id in { "ann", "bob", "cat", "dan" } do Run.write(run, id, {}, 1) end
		Run.tick(run, 1)
		eq(Run.vote(run, "ann", "Deeper", 2), false); eq(Run.vote(run, "ann", "Skip", 2), true); eq(Run.vote(run, "ann", "Skip", 2), true)
		Run.vote(run, "bob", "Skip", 2); eq(Run.tick(run, 2), nil); eq(run.shown, false)
		Run.vote(run, "cat", "Skip", 2.5); eq(run.shown, true)
		eq(Run.tick(run, 2.5), nil); eq(run.endsAt, 2.5 + Config.RevealSkip)
		Run.vote(run, "dan", "Skip", 4); eq(run.endsAt, 2.5 + Config.RevealSkip) -- a late vote changes nothing
		eq(Run.tick(run, 2.5 + Config.RevealSkip), "travel"); eq(run.shown, false)
	end)
	test("a late skip never makes the paper stay longer", function()
		local run = writing("ann")
		Run.write(run, "ann", {}, 1); Run.tick(run, 1)
		local ends = run.endsAt
		Run.vote(run, "ann", "Skip", ends - 1); eq(run.endsAt, ends)
	end)
	test("an unknown word is printed and replaced by something real", function()
		local run = writing("ann")
		Run.write(run, "ann", { Target = said("spoon"), Twist = said("spoon") }, 1); Run.tick(run, 1)
		eq(run.sheet.lines[1].word, "SPOON"); eq(run.sheet.lines[1].swap, true); assert(table.find(Contract.targets, run.sheet.lines[1].id), "not real"); eq(run.sheet.spec.target, run.sheet.lines[1].id)
		eq(run.sheet.lines[4].swap, true); assert(table.find(Contract.twists, run.sheet.twists[1]), "no real problem")
	end)
	test("one word means one word", function()
		for typed, want in {
			["gravity is low"] = "gravity", ["  gravity"] = "gravity", ["gravity-is-low"] = "gravity", ["low_gravity"] = "low", ["T-Rex"] = "TRex", ["don't"] = "dont",
			["a\u{A0}b"] = "a", ["ice\u{200B}cream"] = "ice", ["ice\ncream"] = "ice", ["12345"] = "", ["..."] = "", [""] = "", ["1ce"] = "ce", ["abcdefghijklmnopqrstuvwxyz"] = "abcdefghijklmn", ["\u{E9}clair"] = "\u{E9}clair",
		} do
			eq(Blanks.clean(typed), want)
		end
		for _, junk in { 5, {}, true, string.rep("a", 401), "\xff\xfe" } :: { any } do eq(Blanks.clean(junk), "") end
		eq(Blanks.clean(nil), "")
		eq(Blanks.clean("giant bear"), "giant") -- only a monster has a size
		for typed, want in { ["giant bear"] = "giant bear", ["Giant "] = "Giant ", ["tiny  zombie horde"] = "tiny zombie", ["angry bear"] = "angry", bear = "bear" } do eq(Blanks.clean(typed, "Monster"), want) end
		for typed, want in { ["giant bear"] = { "bear", "Giant" }, ["Giant "] = { "Giant", "Giant" }, bear = { "bear" } } do local word, size = Blanks.sized(typed) eq(word, want[1]); eq(size, want[2]) end
	end)
	test("words find their meaning, typos included", function()
		for word, want in { gravity = "LowGravity", GRAVITY = "LowGravity", gravty = "LowGravity", graivty = "LowGravity", gravitational = "LowGravity", moon = "LowGravity", bananas = "Slippery", slippy = "Slippery", slipperiness = "Slippery", dark = "Blackout", lamps = "Blackout", deadlines = "Overtime", noisy = "Echoes", angry = "Rage", clones = "Double", spoon = false, a = false } :: { [string]: any } do
			eq(Blanks.match("Twist", word) or false, want)
		end
		eq(Blanks.match("Target", "chiken"), "Chicken"); eq(Blanks.match("Monster", "TRex"), "Dinosaur"); eq(Blanks.match("Target", "gravity"), nil); eq(Blanks.match("Target", "kitties"), "Cat"); eq(Blanks.match("Monster", "titans"), "Kaiju")
	end)
	test("nobody is sent to a place that has not passed the quality gate", function()
		local all = Blanks.Things.Place
		Blanks.hold({ Place = M.Unfinished.Place })
		Blanks.hold({ Place = { "Castle" } })
		eq(Blanks.match("Place", "castle"), nil); eq(Blanks.sorted("Place", "Castle"), nil); eq(Blanks.match("Place", "school"), "School")
		for _, id in M.Unfinished.Place do eq(#all > #Blanks.Things.Place, true); assert(not string.find(Blanks.brief("Place"), id .. ":", 1, true), id) end
		for i = 1, 400 do
			local _, id = Blanks.dice("Place", Random.new(i))
			assert(id ~= "Castle" and not table.find(M.Unfinished.Place, id), id)
		end
		Blanks.Things.Place = all
		eq(Blanks.match("Place", "castle"), "Castle")
	end)
	test("every word means one real thing, and is one word", function()
		local real = { Target = Contract.targets, Place = Contract.places, Monster = {}, Twist = Contract.twists }
		for name in Fit.Rows.Monsters do table.insert(real.Monster, name) end
		for blank, things in Blanks.Things do
			local seen = {}
			for _, thing in things do
				assert(table.find(real[blank], thing.id), `{thing.id} does not exist`)
				assert(#thing.is > 3, `the AI is not told what {thing.id} is`)
				for _, list in { thing.words, thing.also or {}, thing.close or {}, thing.meant or {} } do
					for _, word in list do
						assert(not seen[word], `{word} is listed twice`); seen[word] = true
						eq(Blanks.clean(word), word); eq(word:lower(), word); eq(Blanks.match(blank, word), thing.id)
						local _, printed, near = Blanks.match(blank, word)
						eq(near == true, list == thing.close)
						assert(not table.find(thing.meant or {}, printed :: string), `{word} must not be printed`)
					end
				end
			end
		end
		eq(#Blanks.Things.Twist, #Contract.twists)
	end)
	test("a name that belongs to somebody else is understood, but never printed", function()
		for _, typed in { "godzilla", "Godzila", "GODZILLA", "Gojira" } do
			local id, printed = Blanks.match("Monster", typed); eq(id, "Kaiju"); eq(printed, "kaiju")
		end
		local known = Desk.read(Blanks, { Monster = "ann" }, "ann", { Monster = "Godzilla please" })
		eq(known.Monster.word, "kaiju"); eq(known.Monster.id, "Kaiju")
	end)
	test("the AI can only ever pick from our list", function()
		for answer, want in { ["Kaiju"] = "Kaiju", ["Content generated by artificial intelligence, may make mistakes. Dinosaur"] = "Dinosaur", ["Dinosaur, not Kaiju"] = "Dinosaur", ["None"] = false, ["None. Kaiju"] = false, ["Kaiju. None"] = "Kaiju", ["Kaijus"] = false, ["kaiju"] = false, [""] = false, ["Chicken"] = false } :: { [string]: any } do
			eq(Blanks.sorted("Monster", answer) or false, want)
		end
		for blank, things in Blanks.Things do
			local brief = Blanks.brief(blank)
			for _, thing in things do assert(string.find(brief, thing.id, 1, true), thing.id) end
		end
	end)
	test("a close thing is delivered and marked", function()
		local desk = Desk.new(Contract, Config, Blanks, Fit)
		local sheet = desk.compose(5, 1, 2, { Monster = { word = "wasp", id = "Dinosaur", near = true }, Target = { word = "blorp" } })
		eq(sheet.lines[3].word, "WASP"); eq(sheet.lines[3].near, true); eq(sheet.lines[3].swap, nil); eq(sheet.lines[1].swap, true); eq(sheet.lines[1].near, nil)
	end)
	test("the dice always finds a new word that works", function()
		local random, seen = Random.new(3), {}
		for _, blank in Blanks.Order do
			local before = ""
			for _ = 1, 1500 do
				local word, id = Blanks.dice(blank, random, before:upper())
				assert(word ~= before, "the same word twice in a row"); eq(Blanks.match(blank, word), id)
				before = word; seen[id] = (seen[id] or 0) + 1
			end
		end
		for _, twist in Contract.twists do assert(seen[twist] > 30, `{twist} hardly ever comes up`) end
	end)
	test("a form is read by the server, not believed", function()
		local asks = { Target = "ann", Place = "bob", Monster = "ann", Twist = "bob" }
		local known, new = Desk.read(Blanks, asks, "ann", { Target = "chickn", Place = "shop", Monster = "my phone is 555", Twist = "ice", Extra = "x" })
		eq(known.Target.word, "chicken"); eq(known.Place, nil); eq(known.Twist, nil); eq(#new, 1); eq(new[1].word, "my")
		for _, junk in { 5, "chicken", true, { Target = {}, Monster = 7 } } :: { any } do
			known, new = Desk.read(Blanks, asks, "ann", junk); eq(next(known), nil); eq(#new, 0)
		end
	end)

	-- Votes
	test("a tie means return", function()
		local run = start("ann", "bob")
		local now = toVote(run, 0)
		Run.vote(run, "ann", "Deeper", now); Run.vote(run, "bob", "Return", now + 1)
		eq(Run.tick(run, now + 3.9), nil); eq(Run.tick(run, now + 4), "returned"); eq(run.outcome, "Returned")
	end)
	test("no votes means return after the full time", function()
		local run = start("ann")
		local now = toVote(run, 0)
		eq(Run.tick(run, now + 29.9), nil); eq(Run.tick(run, now + 30), "returned")
	end)
	test("the majority goes deeper", function()
		local run = start("ann", "bob", "cat")
		local now = toVote(run, 0)
		Run.vote(run, "ann", "Deeper", now); Run.vote(run, "bob", "Return", now); Run.vote(run, "cat", "Deeper", now)
		eq(Run.tick(run, now + 3), "write"); eq(run.depth, 2); eq(run.sheet, nil)
	end)
	test("a vote can be changed, which restarts the settling time", function()
		local run = start("ann")
		local now = toVote(run, 0)
		Run.vote(run, "ann", "Deeper", now); Run.vote(run, "ann", "Return", now + 2)
		eq(Run.tick(run, now + 4), nil); eq(Run.tick(run, now + 5), "returned")
	end)
	test("changing forever cannot outlast the clock", function()
		local run = start("ann")
		local now = toVote(run, 0)
		for i = 1, 29 do
			Run.vote(run, "ann", if i % 2 == 0 then "Return" else "Deeper", now + i)
		end
		eq(Run.tick(run, now + 30), "write")
	end)
	test("repeating the same vote changes nothing", function()
		local run = start("ann")
		local now = toVote(run, 0)
		Run.vote(run, "ann", "Return", now); Run.vote(run, "ann", "Return", now + 2)
		eq(Run.tick(run, now + 3), "returned")
	end)
	test("a player who leaves no longer counts", function()
		local run = start("ann", "bob", "cat")
		local now = toVote(run, 0)
		Run.vote(run, "ann", "Deeper", now); Run.vote(run, "bob", "Return", now); Run.leave(run, "bob", now + 1)
		eq(run.settleAt, nil) -- cat has not voted
		Run.vote(run, "cat", "Deeper", now + 2)
		eq(Run.tick(run, now + 5), "write")
	end)
	test("the last undecided player leaving ends the vote", function()
		local run = start("ann", "bob")
		local now = toVote(run, 0)
		Run.vote(run, "ann", "Deeper", now); Run.leave(run, "bob", now + 1)
		eq(Run.tick(run, now + 4), "write")
	end)
	test("a returning player is waited for again", function()
		local run = start("ann", "bob")
		local now = toVote(run, 0)
		Run.leave(run, "bob", now); Run.vote(run, "ann", "Deeper", now); Run.arrive(run, "bob", now + 1)
		eq(Run.tick(run, now + 10), nil); eq(Run.tick(run, now + 30), "write")
	end)
	test("bad votes are refused", function()
		local run = start("ann")
		eq(Run.vote(run, "ann", "Return", 0), false) -- wrong phase
		local now = toVote(run, 0)
		for _, choice in { "Up", 1, 0 / 0, {}, true, "" } :: { any } do
			eq(Run.vote(run, "ann", choice, now), false)
		end
		eq(Run.vote(run, "ann", nil, now), false); eq(Run.vote(run, "eve", "Deeper", now), false)
		Run.vote(run, "ann", "Deeper", now); Run.tick(run, now + 3)
		for _, choice in { 0, 1, 1.5, 0 / 0, math.huge, "1", {}, "Return", "Skip" } :: { any } do
			eq(Run.vote(run, "ann", choice, now + 4), false)
		end
	end)

	-- Going deeper
	test("there is no last depth", function()
		local run = start("ann")
		local now = 0
		for _ = 2, 40 do
			now = toVote(run, now)
			Run.vote(run, "ann", "Deeper", now); eq(Run.tick(run, now + 3), "write"); now += 3
		end
		now = toVote(run, now)
		eq(run.depth, 40); eq(Run.vote(run, "ann", "Deeper", now), true)
		eq(Run.vote(run, "ann", "Return", now), true); eq(Run.tick(run, now + 3), "returned")
	end)
	test("contract pay adds up and is not banked yet", function()
		local run = start("ann")
		local now = toVote(run, 0)
		local first = run.pot
		eq(first > 0, true); eq(run.done, 1)
		Run.vote(run, "ann", "Deeper", now); Run.tick(run, now + 3); toVote(run, now + 3)
		eq(run.pot > first, true) -- both count, and how much the second pays depends on its words, see Difficulty
	end)
	test("missing a contract ends the run", function()
		local run = start("ann")
		Run.tick(run, 0); toDoors(run, 0)
		Run.settleContract(run, "missed", true, 96)
		eq(run.outcome, "Returned"); eq(run.missed, true); eq(run.pot, 0); eq(run.damage, 1)
	end)
	test("teammates left behind cost a share of this contract's pay, and only this one", function()
		local run = start("ann", "bob")
		local now = toVote(run, 0)
		local before = run.pot
		Run.vote(run, "ann", "Deeper", now); Run.vote(run, "bob", "Deeper", now); Run.tick(run, now + 3)
		now = toDoors(run, now + 3)
		local pick = run.sheet.pay
		eq(Run.settleContract(run, "won", false, now + 60, 1 - Config.LeftBehind), true)
		eq(run.pot, before + math.floor(pick * (1 - Config.LeftBehind) + 0.5))
	end)
	test("a failed contract keeps the money earned before it", function()
		local run = start("ann", "bob")
		local now = toVote(run, 0)
		local before = run.pot
		Run.vote(run, "ann", "Deeper", now); Run.vote(run, "bob", "Deeper", now); Run.tick(run, now + 3)
		toDoors(run, now + 3); Run.settleContract(run, "wiped", false, now + 60)
		eq(run.pot, before)
		local Encore = (M :: any).Encore
		local after = Encore.new(0, 60)
		eq(Encore.tick(after, { "ann", "bob" }, 1), nil); eq(Encore.pick(after, "ann", "Nonsense"), false); eq(Encore.pick(after, "ann", "Again"), true)
		eq(Encore.tick(after, { "ann", "bob" }, 2), nil); eq(Encore.pick(after, "bob", "Lobby"), true); eq(Encore.pick(after, "bob", "Again"), false)
		eq(table.concat(Encore.tick(after, { "ann", "bob" }, 3) :: any, " "), "ann")
		after = Encore.new(0, 60); Encore.pick(after, "bob", "Again")
		eq(table.concat(Encore.tick(after, { "ann", "bob" }, 60) :: any, " "), "bob"); eq(#(Encore.tick(Encore.new(0, 60), { "ann" }, 60) :: any), 0); eq(#(Encore.tick(Encore.new(0, 60), {}, 1) :: any), 0)
		eq(Config.failed(4, 900, 3), 300); eq(Config.failed(1, 0, 4), Config.consolation(1)); eq(Config.failed(2, 10, 4), Config.consolation(2))
	end)
	test("ruined food is gone, and only from the floor", function()
		local ledger = Ledger.new(Config)
		local fish, mug = Ledger.add(ledger, "Fish", 10), Ledger.add(ledger, "Mug", 5)
		Ledger.grab(ledger, mug.id, "ann")
		eq(Ledger.ruin(ledger, fish.id), fish); eq(fish.place, "Lost")
		eq(Ledger.ruin(ledger, fish.id), nil); eq(Ledger.ruin(ledger, mug.id), nil); eq(mug.place, "Hand")
	end)
	test("a wiped crew fails, once", function()
		local run = start("ann")
		Run.tick(run, 0); toDoors(run, 0)
		eq(Run.settleContract(run, "wiped", false, 20), true); eq(run.outcome, "Failed")
		eq(Run.settleContract(run, "won", false, 21), false); eq(run.outcome, "Failed")
		eq(Run.arrive(run, "ann", 22), nil)
	end)

	-- Quitting, crashing and coming back
	test("the last player leaving ends the run for good", function()
		local run = start("ann", "bob")
		Run.tick(run, 0); toDoors(run, 0)
		eq(Run.leave(run, "ann", 60), false); eq(run.phase, "Contract")
		eq(Run.leave(run, "bob", 61), true); eq(run.phase, "Ended"); eq(run.outcome, "Failed")
		eq(Run.arrive(run, "bob", 62), nil); eq(Run.arrive(run, "ann", 62), nil)
	end)
	test("the last player leaving between two contracts ends the run and keeps the pot", function()
		local run = start("ann")
		toVote(run, 0); local pot = run.pot
		eq(Run.leave(run, "ann", 500), true); eq(run.phase, "Ended"); eq(run.outcome, "Failed"); eq(run.pot, pot); assert(pot > 0)
	end)
	test("with a mate still on the way in, the run rewinds to the safe room and waits for them", function()
		local run = start("ann", "bob")
		Run.tick(run, 0); toDoors(run, 0)
		eq(Run.leave(run, "ann", 60), false); eq(Run.leave(run, "bob", 61, true), true)
		eq(run.phase, "Boarding"); eq(run.resume, "Travel"); eq(run.sheet.lines, nil) -- their words go with them
		eq(Run.arrive(run, "bob", 90), 2); eq(Run.tick(run, 60 + Config.BoardWait), nil); eq(Run.tick(run, 61 + Config.BoardWait), "travel")
	end)
	test("a mate who never makes it in does not keep the run open", function()
		local run = start("ann")
		Run.tick(run, 0); Run.leave(run, "ann", 5, true)
		eq(Run.tick(run, 5 + Config.BoardWait - 1), nil); eq(Run.tick(run, 5 + Config.BoardWait), "failed")
	end)
	test("leaving twice is harmless", function()
		local run = start("ann", "bob")
		eq(Run.leave(run, "ann", 1), false); eq(Run.leave(run, "ann", 1), false); eq(#Run.here(run), 1)
	end)
	test("a saved run comes back the same", function()
		local run = start("ann", "bob")
		local now = toVote(run, 0)
		local saved = Run.save(run)
		local again = Run.load(Config, desk, saved, now)
		eq(again.id, "run-1"); eq(again.capsule, "Stapler"); eq(again.pot, run.pot); eq(again.depth, 1); eq(again.done, 1)
		eq(Run.arrive(again, "bob", now), 2); eq(Run.arrive(again, "ann", now), 1)
		eq(Run.tick(again, now), "vote")
	end)
	test("a save made in a contract points at the start of that contract", function()
		local run = start("ann")
		Run.tick(run, 0); toDoors(run, 0)
		local saved = Run.save(run)
		eq(saved.resume, "Travel"); eq(saved.sheet.seed, run.sheet.seed); eq(saved.sheet.twists[1], run.sheet.twists[1])
		eq(saved.sheet.lines, nil); eq(#run.sheet.lines, 4) -- words players typed are never saved
	end)
	test("a restart while writing hands out new forms", function()
		local run = start("ann")
		local now = toVote(run, 0)
		Run.vote(run, "ann", "Deeper", now); Run.tick(run, now + 3); Run.begin(run, now + 3)
		eq(Run.save(run).resume, "Write")
		local again = Run.load(Config, desk, Run.save(run), now + 4)
		Run.arrive(again, "ann", now + 5)
		eq(Run.tick(again, now + 5), "write"); eq(again.depth, 2); eq(again.sheet, nil)
	end)
	test("a restart during the reveal keeps the contract", function()
		local run = writing("ann")
		Run.write(run, "ann", { Twist = said("ice", "Slippery") }, 1); Run.tick(run, 1)
		local again = Run.load(Config, desk, Run.save(run), 2)
		Run.arrive(again, "ann", 3)
		eq(Run.tick(again, 3), "travel"); eq(again.sheet.twists[1], "Slippery")
	end)
	test("a server shutdown is not a failure", function()
		local run = start("ann")
		Run.close(run); eq(run.outcome, "Closed"); eq(Run.tick(run, 999), nil)
	end)

	-- Items
	local function store(l: any, who: any, from: number, place: any, slot: any?): (boolean, string?)
		local item = Ledger.at(l, "Hand", who, from)
		if not item then
			return false, "NothingHeld"
		end
		return Ledger.move(l, who, item.id, place, slot)
	end
	local function take(l: any, id: any, who: any, slot: any?): (boolean, string?)
		return Ledger.move(l, who, id, "Hand", slot)
	end
	local function stocked(): (any, any, any)
		local ledger = Ledger.new(Config)
		return ledger, Ledger.add(ledger, "Cheese", 20), Ledger.add(ledger, "Beans", 11)
	end
	test("four slots hold four items", function()
		local l = Ledger.new(Config)
		for i = 1, 5 do
			local ok, why = Ledger.grab(l, Ledger.add(l, "Beans", 1).id, "ann")
			eq(ok, i <= 4); eq(why, if ok then nil else "HandsFull")
		end
		eq(#Ledger.carried(l, "ann"), 4)
		for i, item in Ledger.carried(l, "ann") do
			eq(item.slot, i)
		end
	end)
	test("with empty hands a new item takes the first free slot, and nothing can be dropped", function()
		local l = Ledger.new(Config)
		local beans, cheese = Ledger.add(l, "Beans", 8), Ledger.add(l, "Cheese", 20)
		eq(Ledger.grab(l, beans.id, "ann", 0), true); eq(beans.slot, 1)
		eq(Ledger.grab(l, cheese.id, "ann", 0), true); eq(cheese.slot, 2)
		eq(Ledger.drop(l, "ann", 0), nil); eq(#Ledger.carried(l, "ann"), 2)
		eq((store(l, "ann", 0, "Locker")), false); eq(beans.place, "Hand")
	end)
	test("a new item goes into the slot in use when that is free", function()
		local l, cheese, beans = stocked()
		Ledger.grab(l, cheese.id, "ann", 3); eq(cheese.slot, 3)
		Ledger.grab(l, beans.id, "ann", 3); eq(beans.slot, 1)
		eq(Ledger.drop(l, "ann", 2), nil); eq(Ledger.drop(l, "ann", 3), cheese)
	end)
	test("heavy loot takes both arms", function()
		local l, cheese, beans = stocked()
		local register = Ledger.add(l, "Register", 95)
		Ledger.grab(l, cheese.id, "ann"); eq(Ledger.heavy(l, "ann"), nil)
		eq(Ledger.grab(l, register.id, "ann"), true); eq(Ledger.heavy(l, "ann"), register)
		eq(select(2, Ledger.grab(l, beans.id, "ann")), "ArmsFull")
		Ledger.drop(l, "ann", register.slot); eq(Ledger.grab(l, beans.id, "ann"), true)
	end)
	test("two players cannot grab the same item", function()
		local l, cheese = stocked()
		eq(Ledger.grab(l, cheese.id, "ann"), true); eq(select(2, Ledger.grab(l, cheese.id, "bob")), "Gone")
	end)
	test("bad item numbers are refused", function()
		local l = stocked()
		for _, id in { 0, 99, -1, 1.5, 0 / 0, "1", {}, true } :: { any } do
			eq(Ledger.grab(l, id, "ann"), false); eq(take(l, id, "ann"), false)
		end
	end)
	test("lockers open only for their owner", function()
		local l, cheese = stocked()
		Ledger.grab(l, cheese.id, "ann"); eq(store(l, "ann", 1, "Locker"), true)
		eq(select(2, take(l, cheese.id, "bob")), "NotYours")
		eq(take(l, cheese.id, "ann"), true); eq(cheese.place, "Hand")
	end)
	test("anyone may take cargo, once", function()
		local l, cheese = stocked()
		Ledger.grab(l, cheese.id, "ann"); store(l, "ann", 1, "Cargo")
		eq(take(l, cheese.id, "bob"), true); eq(select(2, take(l, cheese.id, "ann")), "NotYours")
	end)
	test("a full locker leaves the item in the hand", function()
		local l = Ledger.new(Config)
		for i = 1, Config.LockerSlots + 1 do
			Ledger.grab(l, Ledger.add(l, "Beans", 1).id, "ann")
			local ok, why = store(l, "ann", 1, "Locker")
			eq(ok, i <= Config.LockerSlots); eq(why, if ok then nil else "Full")
		end
		eq(Ledger.carried(l, "ann")[1].id, Config.LockerSlots + 1)
		eq(store(l, "ann", 1, "Cargo"), true)
	end)
	test("cargo holds twelve", function()
		local l = Ledger.new(Config)
		for i = 1, 13 do
			Ledger.grab(l, Ledger.add(l, "Beans", 1).id, i)
			eq(store(l, i, 1, "Cargo"), i <= 12)
		end
	end)
	test("a chosen slot must be real, and what is in it changes places", function()
		local l, cheese, beans = stocked()
		Ledger.grab(l, cheese.id, "ann"); eq(store(l, "ann", 1, "Cargo", 5), true); eq(cheese.slot, 5)
		Ledger.grab(l, beans.id, "bob"); eq(store(l, "bob", 1, "Cargo", 5), true); eq(beans.slot, 5); eq(cheese.place, "Hand"); eq(cheese.owner, "bob"); eq(cheese.slot, 1)
		for _, slot in { 0, 13, 1.5, -2, 0 / 0, "2", {} } :: { any } do
			eq(select(2, store(l, "bob", 1, "Cargo", slot)), "NoSuchShelf")
		end
		for _, place in { "Banked", "World", "Lost", 3, {} } :: { any } do
			eq(select(2, store(l, "bob", 1, place)), "NoSuchShelf")
		end
		eq(cheese.place, "Hand")
	end)
	test("things move inside one place and between any two of them", function()
		local l, cheese, beans = stocked()
		Ledger.grab(l, cheese.id, "ann"); Ledger.grab(l, beans.id, "ann")
		eq(Ledger.move(l, "ann", cheese.id, "Hand", 4), true); eq(cheese.slot, 4)
		eq(Ledger.move(l, "ann", cheese.id, "Hand", 2), true); eq(cheese.slot, 2); eq(beans.slot, 4)
		eq(Ledger.move(l, "ann", cheese.id, "Locker", 16), true); eq(Ledger.move(l, "ann", cheese.id, "Locker", 3), true); eq(cheese.slot, 3)
		eq(Ledger.move(l, "ann", cheese.id, "Cargo"), true); eq(cheese.owner, nil); eq(cheese.slot, 1)
		eq(select(2, Ledger.move(l, "bob", beans.id, "Cargo")), "NotYours"); eq(beans.place, "Hand")
	end)
	test("whoever holds something heavy can put it away, but takes nothing else", function()
		local l, cheese, beans = stocked()
		local register = Ledger.add(l, "Register", 95)
		Ledger.grab(l, cheese.id, "ann"); store(l, "ann", 1, "Cargo", 1)
		Ledger.grab(l, beans.id, "ann"); Ledger.grab(l, register.id, "ann")
		eq(select(2, take(l, cheese.id, "ann")), "ArmsFull")
		eq(select(2, Ledger.move(l, "ann", beans.id, "Cargo", 1)), "ArmsFull"); eq(beans.place, "Hand")
		eq(Ledger.move(l, "ann", register.id, "Cargo", 1), true); eq(cheese.place, "Hand"); eq(cheese.slot, register and 2)
	end)
	test("a borrowed tool takes up a pocket", function()
		local l, cheese, beans = stocked()
		eq(Ledger.reserve(l, "ann", 0), 1)
		Ledger.grab(l, cheese.id, "ann", 1); eq(cheese.slot, 2)
		Ledger.grab(l, beans.id, "ann"); eq(beans.slot, 3)
		eq(Ledger.move(l, "ann", beans.id, "Hand", 1), true); eq(beans.slot, 1); eq((l.kits :: any).ann, 3)
		Ledger.move(l, "ann", cheese.id, "Cargo")
		eq(select(2, Ledger.move(l, "ann", cheese.id, "Hand", 3)), "HandsFull")
		Ledger.move(l, "ann", cheese.id, "Hand")
		Ledger.grab(l, Ledger.add(l, "Beans", 5).id, "ann")
		eq(select(2, Ledger.grab(l, Ledger.add(l, "Beans", 5).id, "ann")), "HandsFull"); eq(#Ledger.carried(l, "ann"), 3)
		eq(Ledger.reserve(l, "bob"), 1); Ledger.release(l, "ann")
		Ledger.grab(l, Ledger.add(l, "Beans", 5).id, "ann"); eq(#Ledger.carried(l, "ann"), 4)
		eq(Ledger.reserve(l, "ann"), nil)
	end)
	test("nothing can be stored twice", function()
		local l, cheese = stocked()
		Ledger.grab(l, cheese.id, "ann"); store(l, "ann", 1, "Cargo")
		eq(select(2, store(l, "ann", 1, "Locker")), "NothingHeld")
	end)
	test("a dropped item can be picked up again", function()
		local l, cheese = stocked()
		Ledger.grab(l, cheese.id, "ann"); eq(Ledger.drop(l, "ann", 1), cheese); eq(Ledger.drop(l, "ann", 1), nil)
		eq(Ledger.grab(l, cheese.id, "bob"), true)
	end)
	test("closing the doors loses only what is outside", function()
		local l, cheese, beans = stocked()
		Ledger.grab(l, cheese.id, "ann"); store(l, "ann", 1, "Cargo")
		eq(Ledger.sweep(l), 1); eq(beans.place, "Lost"); eq(Ledger.risk(l), 20)
	end)
	test("cargo and contract pay are split to the last coin", function()
		local l, cheese, beans = stocked()
		Ledger.grab(l, cheese.id, "ann"); store(l, "ann", 1, "Cargo")
		Ledger.grab(l, beans.id, "bob"); store(l, "bob", 1, "Locker")
		local pay = Ledger.bank(l, { "ann", "bob", "cat" }, 40)
		eq(pay.ann.total + pay.bob.total + pay.cat.total, 60)
		eq(pay.ann.own, 0); eq(pay.bob.own, 11); eq(pay.cat.share, 20); eq(#pay.ann.goods, 0); eq(pay.bob.goods[1].k, "Beans"); eq(pay.bob.goods[1].v, 11)
	end)
	test("banking twice pays once", function()
		local l, cheese = stocked()
		Ledger.grab(l, cheese.id, "ann")
		local first, again = Ledger.bank(l, { "ann" }, 0).ann, Ledger.bank(l, { "ann" }, 0).ann
		eq(#first.goods, 1); eq(first.own, 20); eq(first.total, 0); eq(#again.goods, 0); eq(again.own, 0)
	end)
	test("an absent owner still gets their locker", function()
		local l, cheese = stocked()
		Ledger.grab(l, cheese.id, "ann"); store(l, "ann", 1, "Locker")
		local pay = Ledger.bank(l, { "bob" }, 10)
		eq(pay.ann.own, 20); eq(#pay.ann.goods, 1); eq(pay.ann.total, 0); eq(pay.bob.total, 10)
	end)
	test("failing never touches banked items", function()
		local l, cheese, beans = stocked()
		Ledger.grab(l, cheese.id, "ann"); Ledger.bank(l, { "ann" }, 0); Ledger.lose(l)
		eq(cheese.place, "Banked"); eq(beans.place, "Lost"); eq(Ledger.risk(l), 0)
	end)
	test("rewinding cannot copy an item", function()
		local l, cheese = stocked()
		local safe = Ledger.save(l)
		Ledger.grab(l, cheese.id, "ann"); store(l, "ann", 1, "Cargo")
		local again = Ledger.load(Config, safe)
		eq(#again.items, 2); eq(Ledger.risk(again), 0); eq(again.items[1].place, "World")
		Ledger.grab(again, 1, "ann"); eq(safe[1].place, "World") -- the save itself is untouched
	end)
	test("random play never copies or misplaces an item", function()
		local random = Random.new(4)
		local l = Ledger.new(Config)
		for _ = 1, 30 do Ledger.add(l, "Beans", 1) end
		local who = { "ann", "bob", "cat", "dan" }
		for _ = 1, 4000 do
			local p, id, slot = who[random:NextInteger(1, 4)], random:NextInteger(1, 32), random:NextInteger(1, 4)
			local act = random:NextInteger(1, 5)
			if act == 1 then Ledger.grab(l, id, p, slot)
			elseif act == 2 then Ledger.drop(l, p, slot)
			elseif act == 3 then store(l, p, slot, "Locker")
			elseif act == 4 then store(l, p, slot, "Cargo", random:NextInteger(1, 13))
			elseif random:NextInteger(1, 2) == 1 then take(l, id, p, slot)
			else Ledger.move(l, p, id, ({ "Hand", "Locker", "Cargo" })[random:NextInteger(1, 3)], random:NextInteger(0, 17)) end
			local spots = {}
			for _, item in l.items do
				if item.place ~= "World" then
					local spot = `{item.place}/{item.owner}/{item.slot}`
					assert(not spots[spot], "two items in one slot"); spots[spot] = true
				end
			end
		end
		eq(#l.items, 30)
	end)

	-- Contracts
	local function job(seed: number, depth: number, crew: number, twist: string?): any
		return Contract.sheet(Config, seed, depth, crew, { target = "Chicken", location = "Supermarket", twist = twist or "Slippery" })
	end
	test("every contract is fair for one player, whatever the crew writes", function()
		for depth = 1, 9 do
			for _, twist in Contract.twists do
				for seed = 1, 20 do
					local sheet = job(seed, depth, 1, twist)
					eq(sheet.twists[1], twist)
					assert(sheet.seconds >= Config.ContractTime * Config.MinTime - 0.5, "too much time cut")
					assert(Contract.fair(Config, sheet), "not fair for one player")
				end
			end
		end
	end)
	test("the same seed and words give the same job", function()
		local a, b = desk.compose(9, 3, 2, {}), desk.compose(9, 3, 2, {})
		for i = 1, #a.lines do eq(a.lines[i].word, b.lines[i].word); eq(a.lines[i].id, b.lines[i].id) end
		eq(a.pay, b.pay); eq(a.seconds, b.seconds)
	end)
	test("head office adds its own problem from depth 3, never the same one", function()
		local seen = {}
		for seed = 1, 80 do
			eq(#job(seed, 1, 1).twists, 1); eq(#job(seed, 2, 1).twists, 1)
			local t = job(seed, 3, 1).twists
			eq(#t, 2); eq(t[1] ~= t[2], true); seen[t[2]] = true
			t = job(seed, 5, 1).twists
			eq(#t, 3); eq(t[1] ~= t[2] and t[2] ~= t[3] and t[1] ~= t[3], true)
			eq(#desk.compose(seed, 3, 1, {}).lines, 5)
		end
		for _, twist in Contract.twists do eq(seen[twist] or false, twist ~= "Slippery") end
	end)
	-- Fitting things together
	local function world(high: number, wide: number, ...: string): any
		local has = {}
		for _, name in { ... } do has[name] = true end
		return { high = high, wide = wide, has = has }
	end
	local many = { -- today's rows and some that may come one day
		Places = { Supermarket = Fit.Rows.Places.Supermarket, City = world(200, 60, "Ground", "Lamps", "Air"), Reef = world(80, 80, "Water"), Submarine = world(8, 5, "Ground", "Lamps", "Water", "Roof"), Desert = world(500, 500, "Ground", "Air") },
		Monsters = { Dinosaur = Fit.Rows.Monsters.Dinosaur, Kaiju = { high = 90, wide = 40, least = 0.5, needs = "Ground", outside = "Roof" }, Shark = { high = 6, wide = 5, least = 0.4, needs = "Water" }, Bear = { high = 14, wide = 8, least = 0.5, needs = "Ground" }, Ghost = { high = 8, wide = 4, least = 0.2 } },
		Targets = { Chicken = Fit.Rows.Targets.Chicken, Whale = { high = 40, wide = 30, least = 0.05, needs = "Water" }, Piano = { high = 9, wide = 9, least = 0.45 } },
		Problems = Fit.Rows.Problems,
	}
	test("a giant is itself in the city, stays outside the shop and never fits a door", function()
		local city, shop, reef = Fit.monster("City", "Kaiju", many), Fit.monster("Supermarket", "Kaiju", many), Fit.monster("Reef", "Kaiju", many)
		eq(city.form, "Whole"); eq(city.scale, 1); eq(shop.form, "Outside"); eq(shop.id, "Kaiju"); eq(reef.form, "Swap"); eq(reef.id == "Kaiju", false)
		local bear = Fit.monster("Supermarket", "Bear", many); eq(bear.form, "Smaller"); assert(bear.scale * 14 <= 12.001 and bear.scale < 1, "still too tall")
		eq(Fit.monster("Supermarket", "Shark", many).form, "Swap"); eq(Fit.monster("Reef", "Shark", many).form, "Whole")
		eq(Fit.target("Reef", "Whale", many).form, "Smaller"); eq(Fit.target("Supermarket", "Whale", many).form, "Swap"); eq(Fit.target("City", "Piano", many).form, "Smaller")
	end)
	local function everything(rows: any)
		for name, place in rows.Places do
			for id in rows.Monsters do
				local got = Fit.monster(name, id, rows)
				local body = rows.Monsters[got.id]
				assert(got.form == "Outside" or (body.high * got.scale <= place.high + 0.001 and body.wide * got.scale <= place.wide + 0.001 and got.scale >= body.least), `{id} in {name}`)
				assert(not body.needs or place.has[body.needs], `{got.id} cannot live in {name}`)
			end
			for id in rows.Targets do
				local got = Fit.target(name, id, rows)
				local body = rows.Targets[got.id]
				assert(math.max(body.high, body.wide) * got.scale <= Fit.Arms + 0.001 and got.scale >= body.least, `{id} in {name}`)
			end
		end
	end
	test("every monster and target works in every place, today and with later ones", function()
		everything(Fit.Rows)
		many.Targets.Piano.needs = nil
		everything(many)
	end)
	test("everything the crew can write has a row, and every problem has a place", function()
		for _, id in Contract.places do assert(Fit.Rows.Places[id], id) end
		for _, id in Contract.targets do assert(Fit.Rows.Targets[id], id) end
		for place in Fit.Rows.Places do eq(Fit.monster(place, "Kaiju").form, "Outside"); eq(Fit.target(place, "Cat").form, "Whole") end
		for _, thing in Blanks.Things.Monster do assert(Fit.Rows.Monsters[thing.id], thing.id) end
		for _, id in Contract.twists do
			assert(Fit.Rows.Problems[id], id)
			for place in Fit.Rows.Places do assert(Fit.problem(place, id, {}), `{id} in {place}`) end
		end
		eq(Fit.problem("Desert", "Blackout", {}, many), false); eq(Fit.problem("City", "Blackout", {}, many), true)
	end)
	test("problems that clash never meet, and the sheet says what fits", function()
		for seed = 1, 120 do
			for _, first in { "Rage", "Double", "Overtime" } do
				local sheet = desk.compose(seed, 5, 2, { Twist = { word = "x", id = first } })
				eq(sheet.twists[1], first); eq(#sheet.twists, 3)
				eq(table.find(sheet.twists, "Rage") ~= nil and table.find(sheet.twists, "Double") ~= nil, false)
				local size, base = sheet.monster.size, Fit.monster(sheet.spec.location, sheet.monster.id)
				eq(base.form, if Fit.Rows.Monsters[sheet.monster.id].high >= 40 then "Outside" elseif sheet.monster.id == "Dinosaur" and sheet.spec.location == "Backrooms" then "Smaller" else "Whole")
				eq(sheet.monster.form, if size == "Huge" or size == "Giant" then "Outside" else base.form) -- a huge one never walks in, see Sizes
				eq(size ~= "Usual" or sheet.monster.scale == base.scale, true); eq(sheet.size <= 1, true)
				if size == "Small" or size == "Usual" then eq(sheet.monster.scale <= 1, true) elseif size == "Big" then eq(sheet.monster.scale > 1, true) end
			end
		end
	end)

	-- Problems
	test("problems that come and go are announced, never overlap and are the same for everybody", function()
		for id, kind in Problems.Kinds do
			assert(table.find(Contract.twists, id), id)
			if kind.wave then
				local wave = kind.wave
				assert(wave.warn + wave.lasts + wave.shaky < wave.every, `{id} runs into itself`)
				for seed = 1, 20 do
					local last, lastIndex, counts = "Calm", -1, { Calm = 0, Warn = 0, On = 0 }
					for i = 0, 1300 do
						local since = i * 0.2
						local now = Problems.wave(id, seed, since)
						assert(now.left > 0 and now.left < wave.every * 2 + wave.first, `{id} {now.left}`)
						eq(Problems.wave(id, seed, since).left, now.left)
						if now.step ~= last then
							eq(now.step, if last == "Calm" then "Warn" elseif last == "Warn" then "On" else "Calm")
							if now.step == "Warn" then assert(now.index == lastIndex + 1, `{id} skipped a wave`); lastIndex = now.index end
							last = now.step
						end
						counts[now.step] += 1
					end
					assert(counts.On > 0 and counts.Calm > counts.On, `{id} is on too often`)
				end
			end
		end
		eq(Problems.wave("Fog", 3, 50).step, "Calm"); eq(Problems.wave("LowGravity", 3, 50).step, "Calm")
	end)
	-- Nothing in this game is another thing with a different hat. A new target, monster or problem fails here until it has something of its own.
	test("every target has a trick that no other one has, and a tip about it", function()
		local seen, first = {}, {}
		for _, id in Contract.targets do
			local row, tips = M.Tricks.List[id], RunText.TargetTips[id]
			assert(row and row.trick, `{id} has no trick`)
			assert(not seen[row.trick], `{id} does the same as {seen[row.trick]}`)
			assert(tips and #tips >= 4, `{id} needs four tips`)
			assert(not first[tips[1]], `{id} has the tip of {first[tips[1]]}`)
			for _, tip in tips do
				assert(#tip <= 48, `too long: {tip}`)
			end
			seen[row.trick], first[tips[1]] = id, id
		end
	end)
	test("every monster hurts in its own way", function()
		local seen = {}
		for id, kind in M.Kinds.List do
			local why = kind.attack.why
			assert(not seen[why], `{id} hurts like {seen[why]}`)
			assert(M.Kinds.Hurts[why] and RunText.Notices[why], `{id} has no {why}`)
			seen[why] = id
		end
	end)
	test("a cow knows what is behind it, and ice cream gets smaller", function()
		assert(M.Tricks.behind(0, 0, -5) and not M.Tricks.behind(0, 0, 5) and not M.Tricks.behind(math.pi / 2, 5, 0) and M.Tricks.behind(math.pi / 2, -5, 0))
		local row = M.Tricks.List.IceCream
		assert(M.Tricks.melted(row, 0) == 1 and M.Tricks.melted(row, 999) == row.least and M.Tricks.melted(row, 5) < 1)
	end)
	test("factors multiply, and a swap moves everybody exactly once", function()
		eq(Problems.factor({}, "legs"), 1); eq(Problems.factor({ "Slippery", "Fog" }, "legs"), 1)
		assert(math.abs(Problems.factor({ "Flood", "Tiny" }, "legs") - 0.82 * 0.88) < 1e-6, "legs"); assert(Problems.factor({ "Tiny" }, "size") == 0.5, "size")
		for count = 1, 4 do
			local seen = {}
			for from, to in Problems.swap(count) do assert(not seen[to] and (count == 1 or from ~= to), "swap"); seen[to] = true end
			eq(#Problems.swap(count), count)
		end
	end)
	test("every problem says what it does", function()
		for _, id in Contract.twists do
			local text = M.RunText.Twists[id]
			assert(text and text.name and text.tip and text.short and #text.name + #text.short <= 48, id)
		end
		for id, kind in Problems.Kinds do
			if kind.wave and kind.wave.lasts >= 0.5 then assert(M.RunText.Signals[id].Warn and M.RunText.Signals[id].On, id) end
		end
	end)

	-- Surprises
	test("surprises come one at a time, in time, and never the same twice", function()
		local seen = {}
		for seed = 1, 300 do
			for _, depth in { 1, 2, 3, 4, 5, 9, 30 } do
				local seconds = 180 + seed % 180
				local plan = Surprises.plan(seed, depth, seconds, Fit.Rows.Places.Supermarket.has, if seed % 2 == 0 then { "Blackout" } else {})
				assert(#plan >= 1 and #plan <= Surprises.Count[math.min(depth, #Surprises.Count)], `{#plan} surprises at depth {depth}`)
				local free, names = 0, {}
				for _, item in plan do
					local kind = Surprises.Kinds[item.id]
					assert(item.at >= Surprises.First and item.at <= seconds - Surprises.End, `{item.id} at {item.at} of {seconds}`)
					assert(item.at >= free, "too close together"); eq(names[item.id], nil); names[item.id] = true
					assert(depth >= kind.depth, `{item.id} at depth {depth}`); eq(item.id == "PowerCut" and seed % 2 == 0, false)
					free = item.at + kind.warn + (if kind.lasts == math.huge then 0 else kind.lasts) + Surprises.peace(depth)
					seen[item.id] = (seen[item.id] or 0) + 1
				end
			end
		end
		for _, id in Surprises.Order do assert((seen[id] or 0) > 100, `{id} hardly ever comes`) end
		eq(#Surprises.plan(1, 5, 60, {}, {}), 0)
		for _, item in Surprises.plan(3, 5, 300, {}, {}) do eq(item.id == "PowerCut", false) end -- no lamps, no power cut
	end)
	test("a surprise warns first, waits for a fair moment and always ends", function()
		for seed = 1, 60 do
			local state = Surprises.new(Surprises.plan(seed, 3, 300, { Lamps = true }, {}), 100, 300)
			local open, warned, last = nil :: string?, nil :: string?, -math.huge
			for tick = 1000, 4000 do
				local now = tick / 10
				local event, id = Surprises.step(state, now, function() return (tick // 70) % 3 ~= 0 end)
				if event == "warn" then
					eq(open, nil); eq(warned, nil); warned = id; assert(now - last >= Surprises.Gap - 0.01 or last < 0, "no peace"); assert(now <= 100 + 300 - Surprises.End, "too late")
					eq((tick // 70) % 3 ~= 0, true)
				elseif event == "start" then
					eq(warned, id); warned = nil
					if Surprises.Kinds[id].lasts == math.huge then last = now else open = id end
				elseif event == "stop" then
					eq(open, id); open = nil; last = now
				end
			end
			eq(open, nil); eq(warned, nil)
		end
	end)
	test("the crew can end a surprise early, and what never suits stays away", function()
		local state = Surprises.new({ { id = "PowerCut", at = 10 } }, 0, 300)
		eq(Surprises.step(state, 10, function() return true end), "warn"); eq(Surprises.step(state, 13, function() return true end), "start")
		Surprises.stop(state, 20); eq(state.now, nil); eq(Surprises.step(state, 90, function() return true end), nil)
		state = Surprises.new({ { id = "Jam", at = 10 } }, 0, 300)
		for now = 0, 400 do eq(Surprises.step(state, now, function() return false end), nil) end
		eq(#state.plan, 0)
	end)

	test("overtime pays more for less time, whoever asked for it", function()
		local normal, rush = job(4, 1, 1), job(4, 1, 1, "Overtime")
		eq(rush.pay, math.floor(normal.pay * Config.OvertimePay + 0.5)); assert(rush.seconds < normal.seconds, "no rush")
	end)
	test("every depth is harder than the one before and says how", function()
		for depth = 2, #Config.Depths do
			local before, now = Config.depth(depth - 1), Config.depth(depth)
			assert(now.reward > before.reward and now.time <= before.time and now.lamps <= before.lamps and now.twists >= before.twists and #now.harder > 0, `depth {depth}`)
		end
	end)
	test("every depth is worse than the last one and pays better, for ever", function()
		local before = Config.depth(1)
		for depth = 2, 300 do
			local row = Config.depth(depth)
			assert(row.reward > before.reward, `depth {depth} pays no better`)
			assert(row.time <= before.time and row.lamps <= before.lamps and row.hurt >= before.hurt and row.twists >= before.twists and row.company >= before.company, `depth {depth} is easier`)
			assert(row.time >= Config.MinTime and row.lamps >= 0.1 and row.hurt <= Config.MostHurt and row.twists <= Config.MostTwists and row.company <= Config.MostCompany, `depth {depth} is out of bounds`)
			assert(row.twists - before.twists + row.company - before.company <= 1, `too much new at depth {depth}`)
			assert(#row.harder >= 1 and #row.harder <= 3); for _, line in row.harder do assert(#line <= 32, line) end
			before = row
		end
		eq(Config.depth(300), Config.depth(300)) -- made once
	end)
	test("the company of a monster fits the place and is never the same one", function()
		for place in Fit.Rows.Places do
			for seed = 1, 40 do
				for id in Fit.Rows.Monsters do
					local list, seen = Fit.company(place, id, 3, seed), { [id] = true }
					eq(#list, 3)
					for _, other in list do
						assert(not seen[other] and not Fit.Packs[other] and Fit.monster(place, other).form == "Whole", `{other} in {place}`); seen[other] = true
					end
				end
			end
		end
		eq(#Fit.company("School", "Ghost", 0, 1), 0)
	end)
	local function round(): any
		return Contract.begin(job(1, 1, 1).spec, 0, 90)
	end
	test("leaving needs the job done and someone aboard", function()
		local r = round()
		eq(Contract.leave(Config, r, 5, { alive = 2, aboard = 2 }), false)
		Contract.step(r, 10, "catch", true); eq(r.phase, "returning")
		eq(Contract.leave(Config, r, 11, { alive = 2, aboard = 0 }), false)
		eq(Contract.leave(Config, r, 12, { alive = 2, aboard = 1 }), true); eq(r.leaveAt, 22)
		eq(Contract.leave(Config, r, 13, { alive = 2, aboard = 2 }), true); eq(r.leaveAt, 16)
		eq(Contract.watch(r, 15.9, { alive = 2, aboard = 2 }), "returning"); eq(Contract.watch(r, 16, { alive = 2, aboard = 2 }), "won")
		eq(r.forced, false)
	end)
	test("stepping out stops an empty capsule from leaving", function()
		local r = round()
		Contract.step(r, 10, "catch", true); Contract.leave(Config, r, 12, { alive = 1, aboard = 1 })
		eq(Contract.watch(r, 13, { alive = 1, aboard = 0 }), "returning"); eq(Contract.watch(r, 16, { alive = 1, aboard = 1 }), "returning")
	end)
	test("time running out", function()
		local r = round(); eq(Contract.watch(r, 90, { alive = 1, aboard = 1 }), "missed"); eq(r.forced, true)
		r = round(); eq(Contract.watch(r, 90, { alive = 2, aboard = 0 }), "wiped"); eq(r.why, "LeftBehind")
		r = round(); Contract.step(r, 5, "catch", true); eq(Contract.watch(r, 90, { alive = 2, aboard = 1 }), "won")
		r = round(); Contract.step(r, 5, "catch", true); eq(Contract.watch(r, 90, { alive = 2, aboard = 1, delivered = false }), "missed")
		r = round(); Contract.step(r, 5, "catch", true); eq(Contract.leave(Config, r, 6, { alive = 1, aboard = 1, delivered = false }), false)
	end)
	test("everyone down fails at once", function()
		local r = round(); eq(Contract.watch(r, 5, { alive = 0, aboard = 0 }), "wiped"); eq(r.why, "Down")
		eq(Contract.watch(r, 6, { alive = 1, aboard = 1 }), "wiped")
	end)

	-- Capsules
	test("capsules have their own ID and the same room", function()
		local ids = {}
		for _, c in Capsules.List do
			eq(ids[c.id], nil); ids[c.id] = true; eq(Capsules.get(c.id), c)
		end
		eq(#Capsules.List, 5); eq(Capsules.get("Toaster"), nil); eq(Capsules.get(nil), nil)
		eq(#Capsules.Room.Seats, Config.MaxCrew); eq(#Capsules.Room.Lockers, Config.MaxCrew)
	end)
	test("nothing in the room overlaps or sticks out", function()
		local room, spots = Capsules.Room, {}
		for _, group in { room.Seats, room.Lockers, room.Cargo, { room.Control } } do
			for _, s in group do table.insert(spots, s) end
		end
		for i, a in spots do
			assert(math.abs(a[1]) + a[3] / 2 <= room.Size.X / 2 + 0.01 and math.abs(a[2]) + a[4] / 2 <= room.Size.Z / 2 + 0.01, `spot {i} sticks out`)
			for j = i + 1, #spots do
				local b = spots[j]
				assert(math.abs(a[1] - b[1]) >= (a[3] + b[3]) / 2 - 0.01 or math.abs(a[2] - b[2]) >= (a[4] + b[4]) / 2 - 0.01, `spots {i} and {j} overlap`)
			end
		end
	end)

	-- Words the game does not know
	local names = 0
	local function name(): string
		names += 1
		return `batch-{names}`
	end
	test("unknown words are counted without their case", function()
		local box, queue = {}, {}
		Words.add(box, "Monster", "Shark")
		Words.add(box, "Monster", "shark")
		Words.add(box, "Place", "shark")
		Words.pack(box, queue, name)
		eq(#queue, 1)
		eq(#queue[1].words, 2)
		for _, item in queue[1].words do
			eq(item.n, if item.blank == "Monster" then 2 else 1)
			eq(item.word, "shark")
		end
		eq(next(box), nil)
		Words.pack(box, queue, name)
		eq(#queue, 1)
	end)
	test("a full bag becomes several batches with their own names, and the queue has an end", function()
		local box, queue = {}, {}
		for i = 1, Words.Most * 2 + 1 do
			Words.add(box, "Twist", `word{i}`)
		end
		Words.pack(box, queue, name)
		eq(#queue, 3)
		assert(queue[1].batch ~= queue[2].batch, "two names")
		eq(#queue[1].words + #queue[2].words + #queue[3].words, Words.Most * 2 + 1)
		for i = 1, Words.Keep + 5 do
			Words.add(box, "Twist", `more{i}`)
			Words.pack(box, queue, name)
		end
		eq(#queue, Words.Keep)
	end)
	test("only a batch that arrived or can never arrive is let go", function()
		eq(Words.after(true, 200), "done")
		eq(Words.after(true, 400), "drop")
		eq(Words.after(true, 413), "drop")
		for _, status in { 301, 401, 404, 408, 429, 500, 502, 503 } do
			eq(Words.after(true, status), "keep")
		end
		eq(Words.after(false, 0), "keep")
	end)

	return `{passed} passed, {#failed} failed\n{table.concat(failed, "\n")}`
end
