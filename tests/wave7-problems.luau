--!strict
-- Wave seven, the problems: snow, loudspeaker, quiz and meeting. Pure rules. What the server does with them is in wave7-bothers.
return function(_: any, _: any, shared: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and #failed < 30 then
			table.insert(failed, rule)
		end
	end
	local Bothers, Quiz, Problems, RunText = shared.Bothers, shared.Quiz, shared.Problems, shared.RunText
	for _, id in { "Snow", "Loudspeaker", "Quiz", "Meeting" } do
		check(`{id} is a problem`, table.find(shared.Contract.twists, id) and Problems.Kinds[id] and shared.Fit.Rows.Problems[id])
		check(`{id} has its words`, RunText.Twists[id] and #RunText.Twists[id].short <= 36)
		if Problems.Kinds[id].wave then
			check(`{id} has its signs`, RunText.Signals[id] and RunText.Signals[id].Warn and RunText.Signals[id].On)
		end
	end
	for word, id in { snow = "Snow", snowfall = "Snow", blizzard = "Snow", snowball = "Snow", loudspeaker = "Loudspeaker", announcement = "Loudspeaker", megaphone = "Loudspeaker", microphone = "Loudspeaker",
		quiz = "Quiz", question = "Quiz", exam = "Quiz", maths = "Quiz", test = "Quiz", meeting = "Meeting", ["phone call"] = "Meeting", call = "Meeting", conference = "Meeting", ["boss calls"] = "Meeting" } do
		check(`{word} means {id}, not {shared.Blanks.match("Twist", word)}`, shared.Blanks.match("Twist", word) == id)
	end

	-- Snow
	do
		local snow = Bothers.snow()
		check("a thin cover slows nobody", Bothers.pace(snow, 0, 50, 50) == 1)
		check("it grows every 20 seconds", Bothers.deep(19) == 0 and Bothers.deep(21) == 1 and Bothers.deep(61) == 3)
		check("and stops growing", Bothers.deep(9999) == Bothers.Snow.most and Bothers.pace(snow, Bothers.Snow.most, 50, 50) >= 0.6)
		for _ = 1, 50 do
			Bothers.tread(snow, 1, 52, 52)
		end
		check("standing about makes no path", not Bothers.trodden(snow, 52, 52))
		Bothers.tread(snow, 1, 60, 52)
		Bothers.tread(snow, 1, 52, 52)
		check("one person who comes back does", Bothers.trodden(snow, 52, 52) and Bothers.pace(snow, 7, 52, 52) == 1)
		Bothers.tread(snow, 2, 60, 52)
		check("and so do two people", Bothers.trodden(snow, 60, 52))
		for i = 1, 400 do
			Bothers.tread(snow, 1, i * 5 + 100, 0)
			Bothers.tread(snow, 2, i * 5 + 100, 0)
		end
		check("old paths snow over", #snow.order == Bothers.Snow.paths and not Bothers.trodden(snow, 52, 52) and Bothers.trodden(snow, 400 * 5 + 100, 0))
		local at = { x = 0, z = 0 }
		local near, side, behind, off = { x = 1, z = 20 }, { x = 20, z = 2 }, { x = 0, z = -10 }, { x = 0, z = 60 }
		check("a ball hits what is in front", Bothers.aim(at, 0, 1, { side, behind, near, off }) == near)
		check("and nothing else", Bothers.aim(at, 0, 1, { side, behind, off }) == nil and Bothers.aim(at, 0, 0, { near }) == nil)
	end

	-- The loudspeaker
	do
		local box = { left = -50, right = 50, near = 0, far = 100 }
		check("where is what", Bothers.area(box, 40, 50) == "East" and Bothers.area(box, -40, 50) == "West" and Bothers.area(box, 0, 95) == "North" and Bothers.area(box, 3, 8) == "South" and Bothers.area(box, 2, 52) == "Middle")
		local x, z = Bothers.mirror(box, 40, 90)
		check("the wrong corner is the other one", x == -40 and z == 10)
		check("nobody mentions who stands still with nothing", Bothers.doing({ speed = 0 }) == nil and Bothers.doing({ speed = 1.5, sneaks = true }) == nil)
		check("but who stands still with a lamp", Bothers.doing({ speed = 0, holding = "Lamp" }) == "Hold")
		check("carrying comes first", Bothers.doing({ speed = 20, holding = "Lamp", carrying = "Turtle" }) == "Carry")
		check("running, walking, sneaking", Bothers.doing({ speed = 24 }) == "Run" and Bothers.doing({ speed = 16 }) == "Walk" and Bothers.doing({ speed = 7, sneaks = true }) == "Sneak")
		check("a, an and some", Bothers.some("Lamp") == "a lamp" and Bothers.some("Egg") == "an egg" and Bothers.some("Socks") == "some socks" and Bothers.some("Glass") == "a glass")
		for _, what in { "Carry", "Hold", "Run", "Walk", "Sneak", "Praise" } do
			check(`there is a line for {what}`, type(RunText.Loud[what]) == "string" and RunText.Loud[what]:find("%%s"))
		end
	end

	-- The quiz
	do
		check(`{#Quiz.List} questions`, #Quiz.List >= 24)
		local seen = {}
		for i, one in Quiz.List do
			check(`question {i} is short`, #one.ask <= 40 and #one.right[1] <= 20 and #one.wrong[1] <= 20 and one.show ~= "")
			check(`question {i} has two different answers`, one.right[1] ~= one.wrong[1] and one.right[2] ~= one.wrong[2])
			check(`question {i} is there once`, not seen[one.ask .. one.show])
			seen[one.ask .. one.show] = true
		end
		-- the ones that count, counted again
		for _, one in Quiz.List do
			for name, shape in { stars = "★", hearts = "♥", triangles = "▲", circles = "●", notes = "♪", squares = "■" } do
				if one.ask == `How many {name}?` then
					local _, count = one.show:gsub(shape, "")
					check(`{one.ask} {one.show}`, tostring(count) == one.right[1])
				end
			end
		end
		local right = 0
		for seed = 1, 60 do
			local used = {}
			for index = 0, 7 do
				local number, onRight = Quiz.pick(seed, index)
				local again, side = Quiz.pick(seed, index)
				check("the same for everybody", number == again and onRight == side)
				check("no question twice", not used[number])
				used[number] = true
				right += if onRight then 1 else 0
			end
		end
		check(`both sides come up, {right} of 480 right`, right > 180 and right < 300)
		check("alone one step is enough", Bothers.answer({ 3 }, true) == "Right" and Bothers.answer({ -3 }, true) == "Wrong")
		check("the crew decides together", Bothers.answer({ 3, 4, -3, 0 }, true) == "Right" and Bothers.answer({ -3, -4, 3, 0 }, true) == "Wrong")
		check("nobody, or no agreement", Bothers.answer({ 0, 1, -1 }, true) == "Nobody" and Bothers.answer({ 3, -3 }, true) == "Nobody")
	end

	-- The meeting
	do
		local function call(speed: (any) -> number, act: (any, string?) -> ()): ({ string }, any, number)
			local mine, said, time, random = Bothers.call(), {}, 0, Random.new(4)
			while mine.stage ~= "Over" and time < 60 do
				time += 0.1
				local event, number = Bothers.ring(mine, 0.1, speed(mine), random)
				if event then
					table.insert(said, event .. (number or ""))
				end
				act(mine, event)
			end
			return said, mine, time
		end
		local function still(): number
			return 0
		end
		local done: string? = nil
		local said, mine, time = call(still, function(one, event)
			if event == "Cue" then
				done = Bothers.say(one, Random.new(1))
			end
		end)
		check(`three times Mm-hm at the right moment: {table.concat(said, " ")}`, done == "Done" and mine.said == 3 and mine.strikes == 0 and table.concat(said, " ") == "Ring1 Talk Cue Cue Cue")
		check(`and it is over after {time} s`, time < 14)
		said = call(function()
			return 16
		end, function() end)
		check(`nobody answers: {table.concat(said, " ")}`, table.concat(said, " ") == "Ring1 Ring2 Ring3 Ring4 Angry")
		said = call(still, function() end)
		check(`somebody says nothing: {table.concat(said, " ")}`, table.concat(said, " ") == "Ring1 Talk Cue Hello Cue Hello Cue Angry")
		local walks = call(function(one)
			return if one.stage == "Ring" then 0 else 16
		end, function() end)
		check(`somebody walks away: {table.concat(walks, " ")}`, walks[#walks] == "Angry")
		local one = Bothers.call()
		check("no Mm-hm before the call", Bothers.say(one, Random.new(1)) == nil)
		one.stage, one.cue = "Talk", 5
		check("too early is rude", Bothers.say(one, Random.new(1)) == "Hello" and Bothers.say(one, Random.new(1)) == "Hello" and Bothers.say(one, Random.new(1)) == "Angry")
		check("every ring is louder", Bothers.Call.loud[1] < Bothers.Call.loud[2] and Bothers.Call.loud[2] < Bothers.Call.loud[3] and #Bothers.Call.loud == Bothers.Call.rings)
	end

	-- While they wait for their models, nobody outside Studio gets any of it, and the words mean what they meant before. They are in the game
	-- by now, so the list is written here instead of read.
	do
		shared.Unfinished = { Monster = {}, Target = { "Trophy", "Turtle", "TreasureMap", "RobotDog" }, Twist = { "Snow", "Loudspeaker", "Quiz", "Meeting" } }
		shared.Blanks.hold(shared.Unfinished)
		shared.Contract.hold(shared.Unfinished.Twist)
		for blank, ids in { Monster = shared.Unfinished.Monster, Target = shared.Unfinished.Target, Twist = shared.Unfinished.Twist } do
			for _, thing in shared.Blanks.Things[blank] do
				check(`{thing.id} is not offered`, not table.find(ids, thing.id))
			end
		end
		for _, id in shared.Unfinished.Twist do
			check(`head office does not send {id} either`, not table.find(shared.Contract.twists, id))
		end
		check("the old problems are still there", table.find(shared.Contract.twists, "Sneeze") and #shared.Contract.twists == #shared.Blanks.Things.Twist)
		for word, was in { snow = { "Twist", "Slippery" }, megaphone = { "Twist", "Echoes" }, exam = { "Twist", "Overtime" }, trophy = { "Target", "Diamond" }, turtle = { "Target", "Capybara" }, robot = { "Target", "Phone" } } do
			check(`{word} means {was[2]} again`, shared.Blanks.match(was[1], word) == was[2])
		end
	end

	for _, rule in failed do
		print(`failed: {rule}`)
	end
	return `{checks - #failed} passed, {#failed} failed`
end
