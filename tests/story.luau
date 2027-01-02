--!strict
-- The mode Story with two harmless chapters made up for this test. part "rules": who may play what, what is remembered and what is paid.
-- part "play": the chapters on the pretend server. Real chapters bring their own tests.
local function chapter(number: number, change: { [string]: any }?): any
	local one: any = {
		number = number, title = `Test {number}`, place = "Backrooms", seed = 11, minutes = 10, hard = 4.5, checks = 1, goal = "PRESS THE BUTTONS", tips = { "There are two." },
		lines = { { lead = "PRESS", word = "TWO BUTTONS" } }, wear = `X_Test{number}`, goods = { [`X_Test{number}`] = { name = `Test hat {number}`, slot = "Title" } },
		film = function(when: string, facts: any): any
			assert(facts.capsule and #facts.people > 0)
			return { length = if when == "before" then 9 else 5, shots = { { t = 0, from = (facts :: any).CFrame } }, when = when }
		end,
		play = function(stage: any): any
			local play, pressed = {}, 0
			function play.begin(k: number)
				pressed = k
				for i = k + 1, 2 do
					local part = stage.block(`Button{i}`, stage.Vector3.new(2, 2, 2), stage.plan.loot[i].x, stage.plan.loot[i].z, 0, "FFD24A")
					stage.prompt(part, "Button", "Press", 0, function(id: number)
						pressed = i
						part:Destroy()
						stage.memory.by = id
						if i == 1 then
							stage.checkpoint(1, stage.plan.loot[1].x, stage.plan.loot[1].z)
							stage.goal("ONE MORE")
						elseif number == 1 then
							stage.home()
							stage.goal("BACK HOME")
						else
							stage.finish()
						end
					end)
				end
			end
			play.goals = function(_id: number): { any }
				local spot = stage.plan.loot[pressed + 1]
				return if pressed < 2 then { { x = spot.x, z = spot.z, text = "BUTTON" } } else {}
			end
			play.pressed = function(): number
				return pressed
			end
			return play
		end,
	}
	for key, value in change or {} do
		one[key] = value
	end
	return one
end

return function(theatre: any, shared: any, part: string, Run: any, Config: any, Story: any): string
	local here = theatre(true)
	local passed, failed = 0, {} :: { string }
	local function check(rule: string, ok: any, more: any?)
		passed += if ok then 1 else 0
		if not ok then
			table.insert(failed, if more ~= nil then `{rule} ({more})` else rule)
		end
	end
	local function answer(): string
		return `{passed} passed, {#failed} failed\n{table.concat(failed, "\n")}`
	end
	local function near(a: number, b: number): boolean
		return math.abs(a - b) < 0.01
	end

	if part == "rules" then
		local Extras, Chapters = here.load("src/common/server/Extras.luau"), here.load("src/common/server/Chapters.luau")
		check("without chapters there is no such mode", not Chapters.ready(true) and Chapters.get(1) == nil and Chapters.start(Chapters.clean(nil), 1) == nil)
		local given: any = { chapter(1), chapter(2), chapter(3), chapter(5) }
		given[3].wear = "MugDuck"
		Extras.use("Story", { List = function()
			return given
		end })
		Chapters.forget()
		check("a broken chapter ends the list", #Chapters.list() == 2)
		check("unfinished it is only there in Studio", Chapters.ready(true) and not Chapters.ready(false))
		Extras.use("Story", { List = function()
			return { chapter(1), chapter(2), chapter(3) }
		end, Finished = function()
			return true
		end })
		Chapters.forget()
		check("finished it is there for everybody", Chapters.ready(false))

		local new = Chapters.clean(nil)
		check("only the first one is open", Chapters.open(new, 1) and not Chapters.open(new, 2) and not Chapters.open(new, 9) and not Chapters.open(new, "1") and not Chapters.open(new, 0))
		check("nobody hears of the others", #Chapters.shelf(new) == 1 and Chapters.shelf(new)[1].title == "Test 1")
		check("asking for a closed one gives the newest", Chapters.start(new, 3).n == 1 and Chapters.start(new, {}).n == 1)
		local mid = Chapters.take(new, { n = 1, k = 1, won = false })
		check("a checkpoint is remembered", Chapters.start(mid, 1).k == 1 and #Chapters.shelf(mid) == 1 and new.at == nil)
		check("nothing reached is nothing to remember", Chapters.take(new, { n = 1, k = 0, won = false }).at == nil)
		check("and never goes back", Chapters.take(Chapters.take(new, { n = 1, k = 2 }), { n = 1, k = 1 }).at.k == 2)
		local one = Chapters.take(mid, { n = 1, k = 1, won = true })
		check("the next one opens", Chapters.open(one, 2) and not Chapters.open(one, 3) and one.at == nil and Chapters.newest(one) == 2)
		check("played again it starts from the beginning", Chapters.start(one, 1).k == 0 and Chapters.take(one, { n = 1, won = true }).done["1"] == 2)
		local guest = Chapters.take(new, { n = 2, won = true })
		check("a guest keeps what they finished", Chapters.open(guest, 2) and Chapters.open(guest, 3) and Chapters.newest(guest) == 1)
		check("nonsense in a profile does no harm", next(Chapters.clean({ done = { x = -1, ["2"] = "a", [3] = 1 }, at = { n = "a" } }).done) == nil and Chapters.clean(7).at == nil)

		-- Time
		local state = Story.new({ n = 1, k = 0 }, 1)
		for t = 0, 3000 do
			Story.watch(state, if t <= 1500 then { 1, 2 } else { 1 }, t / 10)
		end
		check("waiting is worth nothing", Story.worth(state, 1, 10, 1) == 0)
		check("a checkpoint counts once", Story.reach(state, 1, 10, 1) and not Story.reach(state, 1, 10, 1) and not Story.reach(state, 2, 10, 1))
		check("everybody is paid for their own time", near(Story.worth(state, 1, 10, 1), 1) and near(Story.worth(state, 2, 10, 1), 0.5))
		local saved = Story.save(state)
		for t = 3000, 30000 do
			Story.watch(state, { 1 }, t / 10)
		end
		local back = Story.new(saved, 1)
		check("whoever comes back is at the checkpoint", back.k == 1 and near(Story.worth(back, 1, 10, 1), 1) and next(back.open) == nil)
		Story.win(state, 10, 1, { 1 })
		check("slow crews are not paid without end", near(Story.worth(state, 1, 10, 1), 2))
		Story.join(state, 1, true)
		check("a chapter played again pays a third", near(Story.worth(state, 1, 10, 1), 2 / 3))
		check("only who is there at the end has finished it", Story.report(state, 1).won and not Story.report(state, 2).won and Story.report(state, 2).k == 1)
		local late = Story.new({ n = 1, k = 1 }, 1)
		for t = 0, 6000 do
			Story.watch(late, { 1 }, t / 10)
		end
		Story.win(late, 10, 1, { 1 })
		check("whoever starts at a checkpoint is paid from there", near(Story.worth(late, 1, 10, 1), 1))
		check("no more checkpoints than there are", Story.new({ n = 1, k = 9 }, 2).k == 2)

		-- The run
		local desk: any = { story = { checks = function(n: any): number?
			return if n == 1 or n == 2 then 1 else nil
		end, sheet = function(tale: any): any
			return { depth = 1, pay = 0, seed = 11, lines = { {}, {} }, story = tale.n }
		end } }
		local run = Run.new(Config, desk, "a", "Stapler", { 1, 2 }, 5, 0, nil, "Story", { n = 2, k = 1 })
		check("the run knows its chapter", run.mode.id == "Story" and run.story.n == 2 and run.story.k == 1)
		Run.arrive(run, 1, 0)
		Run.arrive(run, 2, 0)
		check("its contract is printed already", Run.tick(run, 0) == "reveal" and run.sheet.story == 2 and run.seed == 11)
		check("and then they fly", Run.tick(run, 60) == "travel" and Run.tick(run, 200) == nil)
		Run.ready(run)
		check("the doors open", Run.tick(run, 201) == "open")
		local again = Run.load(Config, desk, Run.save(run), 300)
		check("a saved run goes on in its chapter", again.story.k == 1 and again.resume == "Travel" and again.sheet.story == 2)
		check("done is done", Run.settleContract(run, "won", false, 400) and run.phase == "Ended" and run.outcome == "Returned" and run.pot == 0)
		check("a server without the chapter plays an ordinary run", Run.new(Config, desk, "b", "Stapler", { 1 }, 5, 0, nil, "Story", { n = 7 }).mode.id == "Endless"
			and Run.new(Config, { }, "c", "Stapler", { 1 }, 5, 0, nil, "Story", { n = 1 }).mode.id == "Endless" and Run.new(Config, desk, "d", "Stapler", { 1 }, 5, 0, nil, "Story").mode.id == "Endless")
		return answer()
	end

	local play = here.load("tests/story-stage.luau")(here, shared)
	local function made(number: number, change: any?): any -- gives the chapter what its test needs of Roblox
		local one = chapter(number, change)
		local act, film = one.play, one.film
		one.play = function(stage: any)
			stage.Vector3, play.stage = here.Vector3, stage
			return act(stage)
		end
		one.film = function(when: string, facts: any)
			facts.CFrame = here.CFrame.new()
			return film(when, facts)
		end
		return one
	end
	local list = { made(1), made(2, { monster = { id = "Ghost" } }) }

	if part == "solo" then
		local ann = play.open(list, { crew = 1 })[1]
		check("the film on the way there", #play.films == 1 and play.films[1].when == "before")
		check("nothing else is on the map", #play.Creatures.Hunters() == 0 and play.map():FindFirstChild("Duck") == nil)
		check("the goal is there and no clock", play.goal() == "PRESS THE BUTTONS" and here.replicated:FindFirstChild("RunState"):GetAttribute("EndsAt") == nil)
		local goal = here.services.HttpService:JSONDecode(ann:GetAttribute("TaskGoals") or "[]")[1]
		check("the compass and the markers lead there", goal and goal.t == "BUTTON" and math.abs(goal.x - play.part("Button1").Position.X) < 1 and math.abs(goal.z - play.part("Button1").Position.Z) < 1)
		check("nobody leaves before it is done", (function()
			play.home(ann)
			play.ask(ann, "Leave")
			play.pass(8)
			return play.run().phase == "Contract"
		end)())
		local second = play.part("Button2")
		play.prompt(second).Triggered:Fire(ann)
		play.pass(0.2)
		check("pressing from far away does nothing", play.part("Button2") ~= nil and play.goal() == "PRESS THE BUTTONS")
		play.press(ann, play.part("Button1"))
		play.pass(0.3)
		check("a checkpoint", play.run().story.k == 1 and play.goal() == "ONE MORE")
		play.pass(120)
		play.put(ann, 0, 30)
		play.kill(ann)
		play.pass(0.5)
		check("down", play.down(ann))
		play.pass(4)
		local x, z = play.at(ann)
		local spot = play.run() and list[1] and play.part("Button2") and play.part("Button2").Position
		check("everybody down: back at the checkpoint", not play.down(ann) and play.run().phase == "Contract" and spot ~= nil and z > 1, `{x} {z}`)
		check("with its goal from the start of it", play.goal() == "PRESS THE BUTTONS" and play.part("Button1") == nil)
		play.press(ann, play.part("Button2"))
		play.pass(0.3)
		play.home(ann)
		play.pass(0.3)
		play.ask(ann, "Leave")
		play.till("the end", 40, function()
			return play.run().phase == "Ended"
		end)
		play.pass(2)
		local ending = play.ended()
		check("no marker stays behind", ann:GetAttribute("TaskGoals") == nil)
		check("it is finished", ending and ending.chapter.won and ending.chapter.more and ending.kind == "Returned")
		check("the last film", play.films[2] and play.films[2].when == "after")
		check("it pays for the time", ending.pay["1"].total >= 10 and ending.pay["1"].total <= 80, ending.pay["1"].total)
		local profile = play.Perks.profile(ann)
		check("the profile remembers", profile.story.done["1"] == 1 and profile.story.at == nil and profile.owned.X_Test1 == 1)
		check("experience", (profile.xp or 0) > 20, profile.xp)
		check("the slip says what there is to wear", ann:GetAttribute("NewToWear") == "Test hat 1", ann:GetAttribute("NewToWear"))
		play.ask(ann, "After", "Again")
		play.pass(3)
		play.ask(ann, "Loaded")
		play.opened()
		check("and the next chapter follows", play.run().story.n == 2 and play.run().story.k == 0)
		check("with its monster", #play.Creatures.Hunters() == 1)
		play.stage.sign(1, "TEST")
		play.stage.unseen(function(id: number): boolean
			return id == 1
		end)
		play.pass(0.3)
		check("a sign to wear", play.part("Sign") and play.part("Sign"):FindFirstChildWhichIsA("WeldConstraint").Part0 == ann.Character.HumanoidRootPart)
		check("its wearer knows what it says", ann:GetAttribute("SignText") == "TEST" and ann:GetAttribute("SignColor") ~= nil and play.part("Sign"):GetAttribute("Wearer") == 1)
		local paper = play.stage.block("Paper", here.Vector3.new(4, 0.1, 2), 0, 60, 0, "FFFFFF")
		play.stage.words(paper, "Top", "HELLO", "000000")
		local words = paper:FindFirstChildWhichIsA("SurfaceGui"):FindFirstChildWhichIsA("TextLabel")
		check("words on the floor run from side to side", words.Rotation == 90 and words.Size.X.Offset > words.Size.Y.Offset)
		check("a prompt can be for full arms only", play.stage.prompt(paper, "Paper", "Put", 0, function() end, "Carrying"):GetAttribute("Needs") == "Carrying")
		paper:Destroy()
		check("nobody hunts whom they do not see", play.Creatures.Unseen(nil, { id = 1 }) and not play.Creatures.Unseen(nil, { id = 2 }))
		local old = play.stage
		play.kill(ann)
		play.pass(5)
		check("a new try begins without any of it", play.part("Sign") == nil and ann:GetAttribute("SignText") == nil and play.Creatures.Unseen == nil)
		old.sign(1, "OLD")
		old.unseen(function(): boolean
			return true
		end)
		play.pass(0.3)
		check("and the old one can do nothing any more", play.part("Sign") == nil and play.Creatures.Unseen == nil)
		play.press(ann, play.part("Button1"))
		play.pass(0.5)
		play.quit(ann)
		play.pass(3)
		local Profile = here.load("src/common/server/Profile.luau")
		local story = here.play(function()
			return Profile.read(1).story
		end)
		check("whoever leaves keeps the checkpoint", story.at and story.at.n == 2 and story.at.k == 1 and story.done["2"] == nil)
	else
		local crew = play.open(list, { crew = 4, chapter = 2, check = 0 })
		local ann, bob, cat, dan = crew[1], crew[2], crew[3], crew[4]
		check("four of them", #play.run().crew == 4 and play.run().story.n == 2)
		play.press(bob, play.part("Button1"))
		play.pass(0.2)
		play.put(cat, 0, 20)
		play.kill(cat)
		play.pass(3)
		check("the others go on", play.down(cat) and play.run().phase == "Contract" and play.part("Button2") ~= nil)
		play.pass(5)
		local _, z = play.at(cat)
		check("and she is back at the checkpoint", not play.down(cat) and z > 1)
		play.quit(dan)
		play.pass(2)
		check("somebody leaves, and it goes on", play.run().phase == "Contract")
		dan = play.join(4, "Dan")
		play.pass(3)
		_, z = play.at(dan)
		check("back again, with the crew and not in the capsule", dan.Character and z > 1, z)
		local record = here.play(function()
			return here.load("src/common/server/Records.luau").read(play.run().id)
		end)
		check("a crash would cost nobody anything", record.run.story.k == 1 and record.crashCareer["1"].story.k == 1 and record.crashCareer["1"].story.n == 2)
		for _, player in { ann, bob, cat, dan } do
			play.kill(player)
		end
		play.pass(0.5)
		check("all down, and nobody hunts", #play.Creatures.Hunters() == 0 and play.run().phase == "Contract")
		play.pass(5)
		check("all up again, and the hunt goes on", not play.down(ann) and not play.down(dan) and #play.Creatures.Hunters() > 0)
		play.quit(cat)
		play.press(ann, play.part("Button2"))
		play.till("the end", 40, function()
			return play.run().phase == "Ended"
		end)
		play.pass(2)
		local ending = play.ended()
		check("one that ends out there", ending.chapter.won and not ending.chapter.more)
		check("everybody who is there has finished it", play.Perks.profile(dan).story.done["2"] == 1 and play.Perks.profile(ann).owned.X_Test2 == 1)
		local Profile = here.load("src/common/server/Profile.luau")
		local story = here.play(function()
			return Profile.read(3).story
		end)
		check("whoever left early has the checkpoint", story.done["2"] == nil and story.at and story.at.k == 1)
	end
	local wrong = play.clean()
	check("no errors", #wrong == 0, table.concat(wrong, " | "))
	return answer()
end
