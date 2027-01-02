--!strict
-- How the boss talks: what keys are called, how he types, and lines that take the place of ours.
return function(theatre: any, common: any): string
	local Text, Typing = require(common.shared.TutorialText), require(common.shared.Typing)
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
	local function ok(fine: any, what: string?)
		if not fine then
			error(what or "not true", 2)
		end
	end

	test("keys have the name of the keyboard or controller in use", function()
		eq(Text.key("Space", " "), "SPACE"); eq(Text.key("W", "Z"), "Z"); eq(Text.key("ButtonX", "ButtonSquare"), "SQUARE"); eq(Text.key("ButtonX"), "X")
	end)

	-- How he types ----------------------------------------------------------------------------------------------------------------------
	local function shown(line: string): { string } -- every text that is seen, in its order
		local plan, list = Typing.plan(line), {}
		for _, beat in plan.beats do
			local text = string.sub(plan.states[beat.state], 1, beat.letters)
			if text ~= list[#list] then
				table.insert(list, text)
			end
		end
		return list
	end
	test("a plain line is typed letter by letter", function()
		local list = shown("Hi you")
		eq(table.concat(list, "|"), "H|Hi|Hi |Hi y|Hi yo|Hi you")
		local plan = Typing.plan("Hi you")
		eq(#plan.states, 1); eq(plan.final, "Hi you"); ok(plan.long > 0)
	end)
	test("a correction is typed, left standing and deleted", function()
		local line = "I like ~~tea~~ milk."
		local plan = Typing.plan(line)
		eq(plan.final, "I like milk."); eq(Typing.final(line), "I like milk.")
		local list = shown(line)
		ok(table.find(list, "I like tea")); ok(table.find(list, "I like te")); eq(list[#list], "I like milk.")
		for i = 2, #plan.beats do
			ok(plan.beats[i].at >= plan.beats[i - 1].at, "time runs backwards")
		end
		local wait_, first, last, erased
		for i, beat in plan.beats do
			if beat.wait then
				wait_ = beat.at
			elseif beat.erase then
				first, last, erased = first or beat.at, beat.at, (erased or 0) + 1
			end
		end
		eq(erased, 3); ok(math.abs(first - wait_ - Typing.Think) < 1e-6)
		ok((last - first) / (erased - 1) < 1 / Typing.Moods.Angry.speed, "deleting is not faster than typing")
	end)
	test("several corrections, at the start and at the end", function()
		eq(Typing.final("~~One~~ Two ~~three~~ four ~~five~~"), "Two four ")
		eq(Typing.final("~~One~~Two"), "Two"); eq(Typing.final("~~all~~"), "")
		local list = shown("~~One~~ Two ~~three~~ four")
		ok(table.find(list, "One")); ok(table.find(list, "Two three")); eq(list[#list], "Two four"); ok(table.find(list, ""))
	end)
	test("an open mark is plain text, and no mark is ever seen", function()
		eq(Typing.final("I like ~~tea"), "I like tea"); eq(Typing.final("~~"), ""); eq(Typing.final("~~~~"), ""); eq(Typing.final("a ~~b~~ c ~~d"), "a c d")
		for _, line in { "I like ~~tea", "~~", "~~~~", "a~~b~~c~~d~~", "~~a", "a~~", "~~ä~~ö" } do
			local plan = Typing.plan(line)
			ok(not string.find(plan.final, "~~", 1, true))
			for _, state in plan.states do
				ok(not string.find(state, "~~", 1, true), line)
			end
		end
	end)
	test("the beat of a moment, and clicking ahead", function()
		local plan = Typing.plan("I like ~~tea~~ milk.", "Happy")
		eq(Typing.beat(plan, -1), 0); eq(Typing.beat(plan, 0), 1); eq(Typing.beat(plan, 1e9), #plan.beats)
		for i, beat in plan.beats do
			ok(Typing.beat(plan, beat.at) >= i)
			ok(beat.letters <= (utf8.len(plan.states[beat.state]) or 0))
		end
		ok(not string.find(plan.final, "tea")) -- what a click shows
		eq(Typing.plan("", "Nonsense").long, 0); eq(#Typing.plan("").beats, 0)
	end)
	test("he mumbles, and never the same twice in a row", function()
		for _, line in { Text.Offer.text, "I like ~~tea~~ milk.", "I have nine phones and no help. So you start today!" } do
			local last, count = 0, 0
			for _, beat in Typing.plan(line).beats do
				if beat.mumble then
					ok(beat.mumble >= 1 and beat.mumble <= Typing.Mumbles and beat.mumble ~= last)
					last, count = beat.mumble, count + 1
				end
			end
			ok(count > 0, line)
		end
		for _, id in { "Calm", "Phone", "Happy", "Angry", "Surprised" } do
			ok(Typing.Moods[id])
		end
	end)

	-- Other lines -----------------------------------------------------------------------------------------------------------------------
	test("other lines win, and whatever is wrong with them changes nothing", function()
		local here = theatre(false)
		local Talk = here.load("src/common/server/Talk.luau")
		local good = Talk.read(function()
			return { Offer = "Hello ~~there~~ you.", Nonsense = "x" }
		end)
		eq(good.Offer, "Hello ~~there~~ you."); eq(good.Nonsense, nil)
		eq(Text.line("Offer", good), "Hello ~~there~~ you."); eq(Text.line("Offer"), Text.Offer.text); eq(Text.line("Nonsense"), "")
		for _, bad in { 5, "  ", string.rep("a", 301), "\255\254" } :: { any } do
			eq(next(Talk.read(function()
				return { Offer = bad }
			end)), nil)
		end
		for _, odd in { nil, 5, "text", true, {}, { 1, 2 } } :: { any } do
			eq(next(Talk.read(function()
				return odd
			end)), nil)
		end
		eq(next(Talk.read(function()
			error("broken")
		end)), nil)
	end)
	test("without the module there are no other lines", function()
		local here = theatre(false)
		eq(here.load("src/common/server/Talk.luau").of({ "Offer" }), nil); eq(#here.warned, 0)
		here = theatre(false)
		here.scripts.Extras = { FindFirstChild = function()
			return { path = "tests/there_is_no_such_file.luau", IsA = function()
				return true
			end }
		end }
		eq(here.load("src/common/server/Talk.luau").of({ "Offer" }), nil); eq(#here.warned, 1)
	end)

	-- The card in the lobby ----------------------------------------------------------------------------------------------------------------
	local function profile(here: any, id: number): any
		return here.stores.Profiles and here.stores.Profiles[`User_{id}`] or {}
	end
	test("the lobby asks once, and only if there is a tour", function()
		local function lobby(there: boolean, tutorial_: any?): (any, any, any)
			local here = theatre(false)
			here.stores.Profiles = { User_1 = { tutorial = tutorial_ } }
			here.busy, here.sent = false, {}
			here.stand("src/common/server/Atlas.luau", { Tutorial = "Tutorial", Run = "Capsule Run", find = function(name: string)
				return if there and name == "Tutorial" then 77 else nil
			end, lobby = function() return nil end })
			here.stand("src/common/server/Flight.luau", { send = function(place: number, players: any)
				table.insert(here.sent, place)
				return players
			end })
			here.stand("src/lobby/server/Services/RoomService.luau", { Busy = function()
				return here.busy
			end })
			local Perks, Service = here.load("src/common/server/Perks.luau"), here.load("src/lobby/server/Services/TutorialService.luau")
			Service.Init(); Perks.start("Lobby")
			coroutine.wrap(Service.Start)()
			local ann = here.join(1, "Ann")
			here.run(5)
			return here, ann, function(what: any)
				here.replicated.Tour.OnServerEvent:Fire(ann, what)
				here.run(2)
			end
		end
		local here, ann, press = lobby(true)
		eq(ann:GetAttribute("TutorialOpen"), true); eq(ann:GetAttribute("TutorialOffer"), Text.Offer.text)
		press("Later"); eq(ann:GetAttribute("TutorialOffer"), nil); eq(profile(here, 1).tutorial.offered, true); eq(#here.sent, 0)
		here.busy = true; press("Go"); eq(#here.sent, 0); eq(here.post(ann, "Tour")[1][1], "Busy")
		here.busy = false; press("Go"); eq(here.sent[1], 77)
		eq(#here.errors, 0)
		here, ann, press = lobby(true, { offered = true })
		eq(ann:GetAttribute("TutorialOpen"), true); eq(ann:GetAttribute("TutorialOffer"), nil)
		here, ann, press = lobby(false)
		here.run(200); eq(ann:GetAttribute("TutorialOpen"), nil); eq(ann:GetAttribute("TutorialOffer"), nil)
		press("Go"); eq(#here.sent, 0)
	end)

	return if #failed == 0 then `{passed} passed, 0 failed` else `{passed} passed, {#failed} failed\n` .. table.concat(failed, "\n")
end
