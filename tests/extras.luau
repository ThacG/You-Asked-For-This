--!strict
-- The places where optional modules can join in, with made-up ones, and that nothing changes without them. See Common.Extras.
return function(theatre: any, shared: any, server: any, common: any): string
	local passed, failed = 0, {}
	local function test(name: string, fn: () -> ())
		local good, problem = pcall(fn)
		if good then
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
	local function ok(fine: any, what: string?)
		if not fine then
			error(what or "not true", 2)
		end
	end
	local function stage(modules: { [string]: any }?): (any, any)
		local here = theatre(false)
		local Extras = here.load("src/common/server/Extras.luau")
		for name, module in modules or {} do
			Extras.use(name, module)
		end
		return here, Extras
	end

	test("without a folder nobody answers, and nothing is said about it", function()
		local here, Extras = stage()
		local words, sheet = { Place = "a" }, { pay = 1 }
		eq(Extras.has("Run"), false); eq(Extras.call("Run", "Close", 1, 2), nil)
		eq(Extras.read({}, words, {}), words); eq(Extras.swap(sheet, {}), sheet); eq(#here.warned, 0)
	end)
	test("a broken module or hook changes nothing and is reported once", function()
		local here = theatre(false)
		here.scripts.Extras = { FindFirstChild = function()
			return { path = "tests/there_is_no_such_file.luau" }
		end }
		local Extras = here.load("src/common/server/Extras.luau")
		eq(Extras.call("Run", "Close"), nil); eq(Extras.call("Run", "Close"), nil); eq(#here.warned, 1)
		here, Extras = stage({ Run = { Read = function()
			error("broken")
		end, Swap = function()
			error("broken")
		end } })
		local words, sheet = { Place = "a" }, { pay = 1 }
		for _ = 1, 3 do
			eq(Extras.read({}, words, {}), words); eq(Extras.swap(sheet, {}), sheet)
		end
		eq(#here.warned, 2)
	end)
	test("words a hook keeps to itself go no further", function()
		local seen: any
		local _, Extras = stage({ Run = { Read = function(_player: any, _words: any, form: any)
			seen = form
			return { Place = true }
		end } })
		local words, form = { Place = { text = "teapot" }, Target = { text = "spoon" } }, { left = 3 }
		local others = Extras.read({}, words, form)
		eq(others.Place, nil); eq(others.Target, words.Target); ok(words.Place, "the form itself stays"); eq(seen, form)
	end)
	test("only a sheet that can be played takes the place of ours", function()
		local other: any = { spec = {}, pay = 5, seed = 1, seconds = 60, lines = {} }
		local _, Extras = stage({ Run = { Swap = function()
			return other
		end } })
		local ours = { pay = 1 }
		eq(Extras.swap(ours, {}), other)
		for _, key in { "spec", "pay", "seed", "seconds", "lines" } do
			local kept = other[key]
			other[key] = nil
			eq(Extras.swap(ours, {}), ours)
			other[key] = kept
		end
		other = true
		eq(Extras.swap(ours, {}), ours)
	end)
	test("a run keeps the notes they make, also on the way to another server", function()
		local Run = require(server.Run)
		local rules = setmetatable({}, { __index = function()
			return 10
		end })
		local run = Run.new(rules, {} :: any, "r", "C", { 1, 2 }, 7, 0)
		eq((Run.save(run) :: any).notes, nil)
		run.notes.Spoons = 3
		local saved = Run.save(run)
		run.notes.Spoons = 4
		eq(Run.load(rules, {} :: any, saved, 0).notes.Spoons, 3)
	end)
	test("a contract of theirs is work, but opens nothing in the index", function()
		local Tally = require(server.Tally)
		local ours, theirs = { hard = 5, depth = 2, spec = { location = "Forest" } }, { hard = 5, depth = 2, spec = { location = "Forest" }, monster = { id = "Bear" }, extra = {} }
		eq(Tally.plain(ours), ours)
		local plain = Tally.plain(theirs)
		eq(plain.hard, 5); eq(plain.depth, 2); eq(plain.spec.location, nil); eq(plain.monster, nil)
	end)
	test("things only they know have a row, and never stand in a list", function()
		local here = theatre(false)
		local Rows, Items, Shop = here.load("src/common/shared/Rows.luau"), here.load("src/common/shared/Items.luau"), here.load("src/common/shared/Shop.luau")
		Rows.learn({ X_Spoon = { name = "A spoon", value = 12 }, X_Sir = { name = "Sir Spoon", slot = "Title" }, Spoon = { name = "not ours" } })
		eq(Items.Rows.X_Spoon.name, "A spoon"); eq(Items.Rows.X_Spoon.value, 12); eq(Items.Rows.X_Spoon.odds, 0); eq(Items.Rows.Spoon, nil)
		ok(Items.Rows.X_Unheard.name, "one nobody knows is a plain thing")
		for kind in Items.Rows do
			ok(not Rows.is(kind), kind)
		end
		eq(Shop.get("X_Sir").name, "Sir Spoon"); eq(Shop.get("X_Spoon"), nil); eq(Shop.get("X_Unheard"), nil)
		for _, item in Shop.List do
			ok(not Rows.is(item.id), item.id)
		end
		Rows.learn({ X_Vase = { name = "A vase", slot = "Keepsake" } })
		eq(Shop.get("X_Vase").section, "Keepsake"); eq(next(Shop.get("X_Vase").price), nil)
		eq(#Rows.goods({}), 0); eq(Rows.goods({ X_Sir = 1 })[1].id, "X_Sir")
	end)
	test("marks are saved once, without money, levels or anything in the index", function()
		local here = theatre(false)
		local Profile, Rows = here.load("src/common/server/Profile.luau"), here.load("src/common/shared/Rows.luau")
		Rows.learn({ X_Sir = { name = "Sir Spoon", slot = "Title" } })
		here.play(function()
			local before = Profile.read(1)
			local new, profile = Profile.mark(1, { "A", "B" }, 5, { "X_Sir", "X_Unheard" })
			eq(#new, 2); eq(profile.marks.A, 5); eq(profile.owned.X_Sir, 1); eq(profile.owned.X_Unheard, nil)
			eq(profile.xp, before.xp); eq(profile.extra, before.extra); eq(next(profile.index or {}), next((before :: any).index or {}))
			new, profile = Profile.mark(1, { "B", "C" }, 6, { "X_Sir" })
			eq(table.concat(new, " "), "C"); eq(profile.marks.B, 5); eq(profile.owned.X_Sir, 1)
			local many = {}
			for i = 1, 200 do
				many[i] = "n" .. i
			end
			eq(#Profile.mark(1, many, 7), 77)
		end)
	end)

	return `{passed} passed, {#failed} failed\n{table.concat(failed, "\n")}`
end
