--!strict
-- The lesson with the boss: what is learned in which order, the clock that never runs out, leaving and coming back, what the words say on
-- which device, how he types, and the service with several players on the pretend server.
return function(theatre: any, common: any, tutorial: any): string
	local Steps, Course, Pieces, Toy, Hen = require(tutorial.shared.Steps), require(tutorial.shared.Course), require(tutorial.shared.Pieces), require(tutorial.shared.Toy), require(tutorial.shared.Hen)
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

	-- The steps ------------------------------------------------------------------------------------------------------------------------
	local FREE = { "Walk", "Look", "Jump", "Sprint", "Sneak", "Pass", "Carry" }
	local THINGS = { "Bell", "Mug", "Counter", "Hen", "Pad" }
	-- The right thing to do next, found the way the screen finds it.
	local function onward(state: any)
		local task_, hint = Steps.task(state), Steps.hint(state)
		if Steps.usable(state) then
			Steps.use(state, Steps.usable(state) :: string, 0)
		elseif hint == "Pocket" or hint == "Draw" or hint == "MugPocket" then
			Steps.slot(state)
		elseif task_ == "Drop" then
			Steps.drop(state)
		elseif task_ == "Write" then
			Steps.write(state, "ROBOT", "Known")
		elseif task_ == "Choose" then
			Steps.choose(state, "Home")
		else
			Steps.reach(state, task_ :: string)
		end
	end
	test("the whole lesson, in its order", function()
		local state, order = Steps.begin(nil, 0), {}
		for _ = 1, 40 do
			if state.over then
				break
			end
			table.insert(order, Steps.task(state) :: string)
			local before = Steps.task(state)
			onward(state)
			ok(Steps.task(state) ~= before or state.mug == "Hand", `{before} did not move on`)
		end
		ok(state.over); eq(Steps.task(state), nil)
		eq(table.concat(order, " "), "Walk Look Bell Jump Sprint Take Pocket Draw Drop Counter Counter Write Sneak Pass Catch Carry Home Choose")
	end)
	test("whatever somebody does, they can always get to the end", function()
		local function key(state: any): string
			return `{state.room} {state.task} {state.mug} {state.hen} {state.over}`
		end
		local seen, open, count = {}, {}, 0
		for room = 0, 7 do
			table.insert(open, Steps.begin(room, 0))
		end
		while #open > 0 do
			local state = table.remove(open) :: any
			if seen[key(state)] then
				continue
			end
			seen[key(state)] = true
			count += 1
			local copy = table.clone(state)
			for _ = 1, 40 do
				if copy.over then
					break
				end
				onward(copy)
			end
			ok(copy.over, `stuck from {key(state)}`)
			ok(state.over or Steps.hint(state) ~= nil)
			local function try(act: (any) -> ())
				local new = table.clone(state)
				act(new)
				table.insert(open, new)
			end
			for _, name in FREE do
				try(function(new)
					Steps.reach(new, name)
				end)
			end
			for _, name in THINGS do
				try(function(new)
					Steps.use(new, name, 0)
				end)
			end
			try(Steps.slot); try(Steps.drop)
			try(function(new)
				Steps.write(new, "A", "New")
			end)
			try(function(new)
				Steps.choose(new, "Deeper")
			end)
			try(function(new)
				Steps.choose(new, "Home")
			end)
		end
		ok(count >= 20 and count < 100, `{count} states`)
	end)
	test("nothing counts before its turn", function()
		local state = Steps.begin(0, 0)
		eq(Steps.reach(state, "Look"), nil); eq(Steps.reach(state, "Bell"), nil); eq(Steps.use(state, "Bell", 0), nil); eq(Steps.write(state, "A", "New"), nil); eq(Steps.choose(state, "Home"), nil)
		eq(Steps.task(state), "Walk")
		eq(Steps.drop(state).why, "NoHand"); eq(next(Steps.slot(state)), nil); eq(state.mug, "Shelf")
	end)
	test("both hands are full of chicken", function()
		local state = Steps.begin(5, 0)
		eq(state.hen, "Arms"); eq(Steps.slot(state).why, "Hands"); eq(Steps.drop(state).why, "Hands"); eq(state.mug, "Pocket")
	end)
	test("going deeper is not for the first day", function()
		local state = Steps.begin(5, 0)
		onward(state); onward(state)
		eq(Steps.task(state), "Choose"); eq(Steps.choose(state, "Deeper"), nil); eq(Steps.choose(state, nil :: any), nil); eq(Steps.task(state), "Choose")
		local last = Steps.choose(state, "Home") :: any
		eq(last.room, 6); ok(state.over)
	end)
	test("the clock never fails anybody", function()
		local state = Steps.begin(5, 100)
		eq(state.ends, 100 + Steps.Clock.First); eq(Steps.tick(state, 150), false)
		for i = 1, 20 do
			eq(Steps.tick(state, state.ends :: number), true); eq(state.extra, i); eq(Steps.task(state), "Carry")
		end
		onward(state); onward(state)
		eq(state.ends, nil); eq(Steps.tick(state, 1e9), false)
	end)
	test("coming back starts in the next room, with what was there by then", function()
		for done = 0, 5 do
			local state = Steps.begin(done, 0)
			eq(state.room, done + 1); eq(state.task, 1); eq(state.mug, if done < 3 then "Shelf" else "Pocket"); eq(state.hen, if done < 5 then "Yard" else "Arms")
			eq(state.word, if done < 3 then nil else "CHICKEN")
		end
		for _, odd in { -3, 0 / 0, 99, math.huge, 2.7 } do
			local state = Steps.begin(odd, 0)
			ok(state.room >= 1 and state.room <= 6)
		end
	end)

	-- The words -------------------------------------------------------------------------------------------------------------------------
	test("every task has its words, and they name the right keys", function()
		for _, room in Steps.Rooms do
			ok(Text.Rooms[room.id], room.id)
			for _, id in room.tasks do
				local words = Text.Tasks[id]
				ok(words and #words.list > 0 and #words.list <= 24, id)
			end
		end
		for key, line in Text.lines() do
			for _, device in { "Keyboard", "Gamepad", "Touch" } do
				local full = Text.fill(Text.line(key, nil, "ROBOT"), device :: any)
				ok(not string.find(full, "[{}%%~]"), `{key} on {device}: {full}`)
				ok(#full <= 125, `{key} is too long`)
			end
		end
	end)
	test("texts follow the device and the settings", function()
		eq(Text.fill("Go! {Sprint}", "Keyboard"), "Go! Hold SHIFT."); eq(Text.fill("{Sprint}", "Keyboard", { Sprint = true }), "Press SHIFT.")
		eq(Text.fill("{Sprint}", "Gamepad", { Sprint = true }), "Push the left stick in."); eq(Text.fill("{Use}", "Touch"), "Tap the tag.")
		eq(Text.fill("{Use}", "Gamepad", nil, function()
			return "ButtonSquare"
		end), "Press SQUARE.")
		eq(Text.fill("{Walk}", "Keyboard", nil, function(code)
			return ({ W = "Z", A = "Q" } :: any)[code] or code -- a French keyboard
		end), "Use Z Q S D.")
		eq(Text.fill("{Jump}", "Keyboard", nil, function()
			return " "
		end), "Press SPACE.")
		eq(Text.fill("{Nonsense}", "Touch"), "{Nonsense}")
	end)
	test("a word with odd signs does no harm", function()
		eq(Text.line("Word.Known", nil, "%1%s"), (string.gsub(Text.Word.Known.text, "%%s", "%%1%%s")))
		eq(Text.line("Nonsense"), "")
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
		for _, line in Text.lines() do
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
			return { ["Walk.1"] = "Hello ~~there~~ you.", ["Walk.hint"] = 5, Nonsense = "x", ["Bell.1"] = "  ", ["Bell.2"] = string.rep("a", 301), ["Jump.1"] = "\255\254" }
		end)
		eq(good["Walk.1"], "Hello ~~there~~ you.")
		local count = 0
		for _ in good do
			count += 1
		end
		eq(count, 1); eq(Text.line("Walk.1", good), "Hello ~~there~~ you."); eq(Text.line("Walk.2", good), Text.lines()["Walk.2"])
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
		eq(here.load("src/common/server/Talk.luau").of({ "Walk", "Bell" }), nil); eq(#here.warned, 0)
		here = theatre(false)
		here.scripts.Extras = { FindFirstChild = function()
			return { path = "tests/there_is_no_such_file.luau", IsA = function()
				return true
			end }
		end }
		eq(here.load("src/common/server/Talk.luau").of({ "Walk" }), nil); eq(#here.warned, 1)
	end)

	-- The course ------------------------------------------------------------------------------------------------------------------------
	test("rooms and doors are wide enough", function()
		ok(Course.Wide >= 24); eq(Course.Door.Wide, 8); eq(Course.Door.High, 9); eq(#Course.Rooms, #Steps.Rooms)
		for i, room in Course.Rooms do
			ok(room.long >= 24); eq(room.id, Steps.Rooms[i].id); eq(Course.roomAt(Course.Starts[i] + 1), i)
		end
		local doors = 0
		for _, wall in Course.walls() do
			ok(wall.size.X > 0 and wall.size.Y > 0 and wall.size.Z > 0, wall.name)
			doors += if string.find(wall.name, "^Door%d$") then 1 else 0
		end
		eq(doors, 5)
	end)
	local function solidAt(room: number, x: number, z: number, room_: number): any -- is somebody standing here inside of something
		for _, thing in Course.Things do
			if thing.solid and thing.room == room and math.abs(x - thing.at.X) < thing.size.X / 2 + room_ and math.abs(z - thing.at.Z) < thing.size.Z / 2 + room_ then
				return thing.piece
			end
		end
		return nil
	end
	test("nothing stands where people start, and the doors are free", function()
		for i, room in Course.Rooms do
			eq(solidAt(i, Course.Flag.X, Course.Flag.Z, 1.5), nil)
			if i < #Course.Rooms then
				for z = -3, 3 do
					eq(solidAt(i, room.long - 1, z, 1), nil)
				end
			end
			eq(solidAt(i, 1, 0, 1), nil)
		end
	end)
	test("the books can be jumped over", function()
		for _, thing in Course.Things do
			if thing.room == 2 and thing.solid and thing.at.Y == 0 and thing.size.Z > 20 then
				ok(thing.size.Y <= 5, "higher than people jump")
			end
		end
	end)
	test("a dropped mug always lies where everybody can get it", function()
		for x = -20, Course.Long + 20, 1.7 do
			for z = -25, 25, 1.3 do
				local at = Course.lay(3, Vector3.new(x, 9, z))
				eq(Course.roomAt(at.X), 3); eq(at.Y, 0); ok(math.abs(at.Z) < Course.Wide / 2 - 1)
				eq(solidAt(3, at.X - Course.Starts[3], at.Z, 0.5), nil)
			end
		end
	end)
	test("every piece has a stand-in that fits its size", function()
		local function check(piece: string, size: Vector3)
			local bits = Pieces[piece]
			ok(bits and #bits > 0, `{piece} has no stand-in`)
			for i, bit in bits do
				if bit.turn then
					continue
				end
				local at, half = bit.at, bit.size / 2
				ok(math.abs(at.X) + half.X <= size.X / 2 + 0.6 and math.abs(at.Z) + half.Z <= size.Z / 2 + 0.6 and at.Y - half.Y >= -0.3 and at.Y + half.Y <= size.Y + 0.6, `{piece}, bit {i} sticks out`)
			end
		end
		for _, thing in Course.Things do
			check(thing.piece, if thing.piece == "PaintedRing" then Vector3.new(20, 0.1, 20) else thing.size)
		end
		for _, item in Course.Scenery do
			check(item.piece, item.size)
		end
		for _, name in { "WindUpDinosaur", "Mug", "DoorFlap" } do
			ok(Pieces[name], name)
		end
	end)
	test("two copies never meet", function()
		for a = 1, 20 do
			for b = a + 1, 20 do
				ok((Course.origin(a) - Course.origin(b)).Magnitude >= 1000)
			end
		end
	end)

	-- The toy and the chicken -----------------------------------------------------------------------------------------------------------
	-- Goes straight through the toy room, next to the crate in the middle, and starts again at the flag after every bump.
	local function through(toy: any, z: number, speed: number, sneaks: boolean): (number, number)
		local bumps, seconds = 0, 0
		local x = Course.Flag.X - Course.Ring.Dino.X
		while x < Course.Lines.Pass - Course.Ring.Dino.X and seconds < 300 do
			seconds += 0.1
			x += speed * 0.1
			if Toy.step(toy, 0.1, { x = x, z = z, sneaks = sneaks }) == "Bump" then
				bumps += 1
				toy.tired = bumps >= Steps.Tired
				x = Course.Flag.X - Course.Ring.Dino.X
			end
		end
		return bumps, seconds
	end
	test("everybody gets past the toy, even without looking", function()
		for _, z in { -4.5, 4.5 } do
			for _, way in { { 8, 1 }, { 16, 0 } } do
				local clean = 0
				for phase = 0, 15 do
					local toy = Toy.new()
					toy.turn = phase / 16 * math.pi * 2
					local bumps, seconds = through(toy, z, way[1], way[2] == 1)
					ok(bumps <= 6 and seconds < 60, `{bumps} bumps, {seconds} seconds at {way[1]} from {phase}`)
					clean += if bumps == 0 then 1 else 0
				end
				ok(clean >= 4, `only {clean} of 16 get through at the first try at {way[1]}`)
			end
		end
	end)
	test("it does not see through the crate, and sneaking helps", function()
		local toy = Toy.new()
		toy.turn = 0 -- stands at +x and looks to +z
		ok(Toy.sees(toy, { x = 10, z = 12, sneaks = false })); ok(not Toy.sees(toy, { x = 10, z = 12, sneaks = true })); ok(not Toy.sees(toy, { x = 10, z = -12, sneaks = false }))
		ok(Toy.hidden(10, 0, -10, 0)); ok(not Toy.hidden(10, 0, 10, 10)); ok(not Toy.hidden(-10, 8, 10, 8))
		eq(Toy.step(toy, 0.1, nil), nil)
	end)
	test("the chicken stays in its circle and is caught by everybody", function()
		for seed = 1, 20 do
			local hen, random = Hen.new(), Random.new(seed)
			local x, z = Course.Flag.X - Course.Ring.Yard.X, 0
			local seconds = 0
			while seconds < 60 do
				seconds += 0.1
				Hen.step(hen, 0.1, x, z, random:NextNumber())
				ok(math.sqrt(hen.x ^ 2 + hen.z ^ 2) <= Hen.Radius + 1e-6)
				local dx, dz = hen.x - x, hen.z - z
				local far = math.sqrt(dx * dx + dz * dz)
				if far < 3 then -- closer than the tag needs
					break
				end
				x, z = x + dx / far * 1.3, z + dz / far * 1.3 -- somebody slow
			end
			ok(seconds < 40, `{seconds} seconds`)
		end
		local hen = Hen.new()
		for i = 1, 600 do
			Hen.step(hen, 0.1, nil, nil, (i * 37 % 100) / 100)
			ok(math.sqrt(hen.x ^ 2 + hen.z ^ 2) <= Hen.Radius + 1e-6)
		end
	end)

	-- The service -----------------------------------------------------------------------------------------------------------------------
	local V = Vector3.new
	local function world(shared: any?, talk: any?): any
		local here = theatre(false)
		if shared then
			here.stores = shared.stores
		end
		here.stages = {}
		here.stand("src/tutorial/server/Stage.luau", {
			new = function(player: any, copy: number, used: any)
				local stage = { player = player, copy = copy, used = used, at = nil, origin = Course.origin(copy), doors = {}, shown = nil, flags = 0, speed = 0, spots = {}, poses = {}, removed = false }
				here.stages[player.UserId] = stage
				return stage
			end,
			wake = function(stage: any, room: number, died: any)
				stage.at, stage.died = Course.place(room, Course.Flag) + V(0, 3, 0), died
			end,
			flag = function(stage: any, room: number)
				stage.at = Course.place(room, Course.Flag) + V(0, 3, 0)
				stage.flags += 1
			end,
			where = function(stage: any)
				return stage.at
			end,
			pace = function(stage: any, speed: number)
				stage.speed = speed
			end,
			open = function(stage: any, room: number)
				stage.doors[room] = true
			end,
			show = function(stage: any, name: string?)
				stage.shown = name
			end,
			move = function(stage: any, name: string, at: any)
				stage.spots[name] = at
			end,
			pose = function(stage: any, name: string, pose: any)
				stage.poses[name] = pose
			end,
			filter = function(_: any, word: string): string?
				here.filtered = (here.filtered or 0) + 1
				return if here.refuse then nil else word
			end,
			remove = function(stage: any)
				stage.removed = true
			end,
		})
		if talk then
			here.stand("src/common/server/Talk.luau", talk)
		end
		for _, name in { "Profile", "Lesson" } do
			here[name] = here.load(`src/common/server/{name}.luau`)
		end
		here.Service = here.load("src/tutorial/server/Services/LessonService.luau")
		here.Service.Init()
		coroutine.wrap(here.Service.Start)()
		function here.act(player: any, what: any, value: any)
			here.replicated.Lesson.Act.OnServerEvent:Fire(player, what, value)
		end
		function here.ready(id: number, name: string): (any, any)
			local player = here.join(id, name)
			here.act(player, "Ready"); here.run(1); here.act(player, "Seen")
			return player, here.stages[id]
		end
		function here.walk(stage: any, x: number, z: number, speed: number?) -- in the course
			for _ = 1, 400 do
				local by = V(x, 3, z) - stage.at
				if by.Magnitude < 0.01 then
					break
				end
				stage.at += if by.Magnitude > (speed or 16) * 0.1 then by.Unit * (speed or 16) * 0.1 else by
				here.run(0.1)
			end
		end
		function here.view(player: any): any -- the newest view
			for _, letter in here.post(player, "Said") do
				if letter[1] == "View" then
					here.seen = here.seen or {}
					here.seen[player] = letter[2]
				else
					here.told = here.told or {}
					table.insert(here.told, `{letter[1]} {letter[2]}`)
				end
			end
			return here.seen and here.seen[player]
		end
		return here
	end
	local function task_(here: any, player: any): string?
		return Steps.task(here.Service.state(player))
	end
	-- Plays the whole lesson from wherever it stands.
	local function play(here: any, player: any, stage: any, word: string?)
		local function spot(name: string): any
			return Course.anchor(name)
		end
		for _ = 1, 60 do
			local now = task_(here, player)
			if not now then
				return
			end
			if now == "Walk" then
				here.walk(stage, 20, 0)
			elseif now == "Look" then
				here.act(player, "Look")
			elseif now == "Jump" then
				here.walk(stage, Course.Starts[2] + 32, 0)
			elseif now == "Sprint" then
				here.act(player, "Gait", "Sprint"); here.walk(stage, Course.Starts[2] + 50, 0, 21); here.act(player, "Gait", "Walk")
				if task_(here, player) == "Sprint" then
					here.walk(stage, Course.Starts[2] + 32, 0)
				end
			elseif now == "Write" then
				here.act(player, "Write", word or "robot"); here.run(0.5)
			elseif now == "Sneak" then
				here.act(player, "Gait", "Sneak"); here.walk(stage, Course.Starts[4] + 12, 0, 8)
			elseif now == "Pass" then
				here.walk(stage, Course.Starts[4] + 44, 4.5, 8); here.act(player, "Gait", "Walk")
			elseif now == "Catch" then
				local hen = stage.spots.Hen or spot("Hen")
				here.walk(stage, hen.X, hen.Z); stage.used(player, "Hen")
			elseif now == "Carry" then
				here.walk(stage, Course.Starts[6] + 20, 0, 12)
			elseif now == "Choose" then
				here.act(player, "Choose", "Home")
			elseif stage.shown then
				local at = if stage.shown == "Mug" and stage.spots.Mug then stage.spots.Mug else spot(stage.shown)
				here.walk(stage, at.X, at.Z + 4); stage.used(player, stage.shown)
			elseif now == "Drop" and here.Service.state(player).mug == "Hand" then
				here.act(player, "Drop")
			else
				here.act(player, "Slot", 1)
			end
			here.run(0.3)
		end
	end
	local function profile(here: any, id: number): any
		return here.stores.Profiles and here.stores.Profiles[`User_{id}`] or {}
	end
	local function quiet(here: any)
		assert(#here.errors == 0, table.concat(here.errors, "\n"))
		assert(#here.warned == 0, table.concat(here.warned, "\n"))
	end

	test("one player learns everything and is paid once", function()
		local here = world()
		local ann, stage = here.ready(1, "Ann")
		eq(here.view(ann).task, "Walk"); eq(here.view(ann).room, 1)
		play(here, ann, stage); here.run(5)
		ok(here.Service.state(ann).over, `stands at {task_(here, ann)}`)
		local view = here.view(ann)
		eq(view.reward.money, here.Lesson.Reward.money); eq(view.reward.xp, here.Lesson.Reward.xp); eq(view.over, true); eq(view.word, "ROBOT"); eq(view.about, "Known")
		for room = 1, 6 do
			ok(stage.doors[room])
		end
		local now = profile(here, 1)
		eq(now.tutorial.done, true); eq(now.tutorial.room, nil); ok(now.extra >= 150); ok(now.xp >= 50)
		quiet(here)
		-- The second time
		here.quit(ann); here.run(1)
		ok(stage.removed)
		local money = now.extra
		local again, other = here.ready(1, "Ann")
		eq(here.view(again).room, 1)
		play(here, again, other); here.run(5)
		eq(here.view(again).reward.again, true); eq(profile(here, 1).extra, money); eq(profile(here, 1).tutorial.room, nil)
		quiet(here)
	end)
	test("leaving in the middle, and going on at the last finished room", function()
		local here = world()
		local ann, stage = here.ready(1, "Ann")
		here.walk(stage, 20, 0); here.act(ann, "Look"); here.run(0.1); here.walk(stage, 24, -4); stage.used(ann, "Bell"); here.quit(ann); here.run(3)
		eq(profile(here, 1).tutorial.room, 1); eq(profile(here, 1).tutorial.done, nil)
		local later = world(here)
		local back, place = later.ready(1, "Ann")
		eq(later.view(back).room, 2); ok(place.doors[1]); ok(not place.doors[2]); eq(Course.roomAt(place.at.X), 2)
		play(later, back, place); later.run(5)
		eq(profile(later, 1).tutorial.done, true); ok(later.view(back).reward.money)
		quiet(here); quiet(later)
	end)
	test("skipping takes them home and pays nothing", function()
		local here = world()
		local flown = {}
		here.Service.GoHome = function(players)
			table.insert(flown, players[1].UserId)
			return true
		end
		local ann, stage = here.ready(1, "Ann")
		here.act(ann, "Leave"); here.run(1)
		eq(flown[1], 1); eq(profile(here, 1).tutorial.done, nil); eq(profile(here, 1).extra or 0, 0)
		here.view(ann)
		eq(here.told[#here.told], "Stay Trip") -- the flight did not take her, so she can go on
		play(here, ann, stage); ok(here.Service.state(ann).over)
		here.Service.GoHome = function()
			return false
		end
		here.act(ann, "Leave"); here.run(1); here.view(ann); eq(here.told[#here.told], "Stay NoLobby")
		quiet(here)
	end)
	test("the boss finds another minute, again and again", function()
		local here = world({ stores = { Profiles = { User_1 = { tutorial = { begun = true, room = 5 } } } } })
		local ann, stage = here.ready(1, "Ann")
		local view = here.view(ann)
		eq(view.task, "Carry"); eq(view.hen, "Arms"); ok(view.ends); eq(stage.speed, 12)
		here.run(300)
		view = here.view(ann)
		ok(view.extra >= 3); eq(view.task, "Carry"); ok(view.ends > 1000 + here.now)
		play(here, ann, stage); here.run(3)
		ok(here.Service.state(ann).over); ok(here.view(ann).reward.money)
		quiet(here)
	end)
	test("two players never disturb each other", function()
		local here = world()
		local ann, one = here.ready(1, "Ann")
		local bob, two = here.ready(2, "Bob")
		ok(one.copy ~= two.copy)
		here.walk(one, 20, 0)
		eq(task_(here, ann), "Look"); eq(task_(here, bob), "Walk")
		two.used(ann, "Bell"); eq(task_(here, bob), "Walk")
		here.quit(ann); here.run(1)
		play(here, bob, two); here.run(4)
		ok(here.Service.state(bob).over)
		local cid, three = here.ready(3, "Cid")
		eq(three.copy, one.copy); eq(here.view(cid).task, "Walk")
		quiet(here)
	end)
	test("the server believes nothing it has not seen", function()
		local here = world()
		local ann, stage = here.ready(1, "Ann")
		for _, odd in { "Bell", "Jump", "Finish", 5, {}, "Choose", "Write" } :: { any } do
			here.act(ann, odd, "Home")
		end
		here.act(ann, nil); here.act(ann, "Gait", 7); here.act(ann, "Gait", "Fly")
		stage.used(ann, "Bell"); stage.used(ann, "Pad"); here.run(1)
		eq(task_(here, ann), "Walk")
		here.walk(stage, 20, 0); here.act(ann, "Look"); here.run(0.1)
		stage.at = V(200, 3, 0); stage.used(ann, "Bell") -- from far away
		eq(task_(here, ann), "Bell"); here.view(ann); eq(here.told[#here.told], "Notice Far")
		stage.at = V(Course.Starts[6] + 20, 3, 0); here.run(1); eq(task_(here, ann), "Bell")
		for _ = 1, 200 do
			here.act(ann, "Slot", 1)
		end
		quiet(here)
	end)
	test("their word: known, new, refused, empty and nonsense", function()
		local here = world({ stores = { Profiles = { User_1 = { tutorial = { room = 2 } } } } })
		local ann, stage = here.ready(1, "Ann")
		for _ = 1, 30 do
			if task_(here, ann) == "Write" then
				break
			end
			if stage.shown then
				local at = if stage.shown == "Mug" and stage.spots.Mug then stage.spots.Mug else Course.anchor(stage.shown)
				here.walk(stage, at.X, at.Z + 4); stage.used(ann, stage.shown)
			elseif task_(here, ann) == "Drop" then
				here.act(ann, "Drop")
			else
				here.act(ann, "Slot", 1)
			end
			here.run(0.2)
		end
		eq(task_(here, ann), "Write"); eq(here.Service.state(ann).mug, "Pocket")
		for _, odd in { "", "   ", "!!!", 5, {}, string.rep("a", 500) } :: { any } do
			here.act(ann, "Write", odd); here.run(1)
			eq(task_(here, ann), "Write")
		end
		local function judge(text: any): (string?, string?)
			return here.play(function()
				return here.Service.judge(ann, text)
			end)
		end
		local word, about = judge("chicken"); eq(word, "CHICKEN"); eq(about, "Chicken")
		word, about = judge("cat"); eq(word, "CAT"); eq(about, "Known"); eq(here.filtered, nil)
		word, about = judge("zorblax please"); eq(word, "ZORBLAX"); eq(about, "New"); eq(here.filtered, 1)
		here.refuse = true
		word, about = judge("zorblax"); eq(word, "CHICKEN"); eq(about, "Refused")
		here.act(ann, "Write", "zorblax"); here.run(1)
		eq(here.Service.state(ann).word, "CHICKEN"); eq(here.view(ann).about, "Refused"); eq(here.view(ann).task, "Sneak")
		quiet(here)
	end)
	test("falling, and a new character at the same flag", function()
		local here = world({ stores = { Profiles = { User_1 = { tutorial = { room = 3 } } } } })
		local ann, stage = here.ready(1, "Ann")
		stage.at = V(stage.at.X, -20, 0); here.run(0.3)
		eq(stage.at.X, Course.Starts[4] + Course.Flag.X); here.view(ann); ok(table.find(here.told, "Notice Fallen"))
		stage.at = nil; coroutine.wrap(stage.died)(); here.run(3)
		eq(stage.at.X, Course.Starts[4] + Course.Flag.X); eq(here.Service.state(ann).room, 4)
		quiet(here)
	end)
	test("the toy bumps them back, and gets tired", function()
		local here = world({ stores = { Profiles = { User_1 = { tutorial = { room = 3 } } } } })
		local ann, stage = here.ready(1, "Ann")
		for _ = 1, 4 do
			stage.at = Course.place(4, Course.Ring.Dino) + V(Toy.Radius, 3, 0)
			local flags = stage.flags
			for _ = 1, 300 do
				here.run(0.1)
				if stage.flags > flags then
					break
				end
				stage.at = Course.place(4, Course.Ring.Dino) + V(Toy.Radius, 3, 0)
			end
			ok(stage.flags > flags, "it never came")
		end
		here.view(ann)
		ok(table.find(here.told, "Bump 1")); ok(table.find(here.told, "Bump 3")); eq(here.Service.state(ann).bumps, 4); eq(task_(here, ann), "Sneak")
		ok(stage.poses.Toy); quiet(here)
	end)
	test("a store that is down costs nobody the lesson", function()
		local here = world()
		here.fail = function()
			error("pretend outage")
		end
		local ann, stage = here.join(1, "Ann"), nil
		here.act(ann, "Ready"); here.run(90)
		stage = here.stages[1]
		ok(stage, "no lesson"); play(here, ann, stage); ok(here.Service.state(ann).over, `stands at {task_(here, ann)}`)
		here.run(400)
		eq(here.view(ann).reward.late, true); eq(#here.errors, 0)
	end)
	test("only the lines that are needed now go to the client", function()
		local lines = { ["Walk.1"] = "Hello ~~there~~ you.", ["Jump.1"] = "Hop ~~hop~~ up." }
		local here = world(nil, { of = function(groups: { string })
			local list, some = {}, false
			for key, text in lines do
				if table.find(groups, string.match(key, "^%a+") :: string) then
					list[key], some = text, true
				end
			end
			return if some then list else nil
		end })
		local ann, stage = here.ready(1, "Ann")
		local view = here.view(ann)
		eq(view.lines["Walk.1"], lines["Walk.1"]); eq(view.lines["Jump.1"], nil)
		here.walk(stage, 20, 0); eq(here.view(ann).lines, nil)
		quiet(here)
	end)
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
