--!strict
-- The teacher and the scarecrow: what starts them, what does not, and detention. The rules run on real maps without parts. Detention
-- as the server does it runs in the pretend server, with pretend players.
return function(part: string, Layout: any, creatures: any, theatre: any?, Blanks: any?): string
	local Hunter, Kinds = require(creatures.Hunter) :: any, require(creatures.Kinds) :: any
	local Brain, Grid, Stimuli = require(creatures.Brain) :: any, require(creatures.Grid) :: any, require(creatures.Stimuli) :: any
	local Sizes, Detention = require(creatures.Sizes) :: any, require(creatures.Detention) :: any
	local checks, failed, notes = 0, {} :: { string }, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and #failed < 30 then
			table.insert(failed, rule)
		end
	end
	local function done(): string
		return table.concat(notes, "\n") .. "\n" .. (if #failed > 0 then "FAILED " .. table.concat(failed, "\nFAILED ") .. "\n" else "") .. `{checks - #failed} passed, {#failed} failed`
	end
	local DT = 1 / 20

	-- One monster and a few people on a real map.
	local function stage(name: string, seed: number, scale: number?): any
		local plan = Layout.plan(seed)
		local row = if scale then Sizes.row(Kinds.List[name], scale) else Kinds.List[name]
		local floor = Hunter.floor(Layout, plan, row.body)
		local rooms = {}
		for _, room in plan.rooms do
			local id = room.wide and Grid.nearest(floor, room.box.x, room.box.z)
			local at = if id then Grid.at(floor, id) else nil
			if at and Brain.away(at, { x = 0, z = 0 }) > 50 then
				table.insert(rooms, at)
			end
		end
		local start = rooms[seed % #rooms + 1]
		local mind = Hunter.new(name, start.x, start.z, seed)
		mind.kind = row
		local world = { floor = floor, now = 0, people = {} :: { any }, noises = Stimuli.new(), crew = 1, depth = 1, food = {}, hides = {}, spots = rooms, rooms = rooms, lures = {} }
		return { mind = mind, world = world, floor = floor, rooms = rooms, hits = {} :: { any }, windups = 0, was = "", frames = 0 }
	end
	-- Somebody this far from it, where it can see them.
	local function beside(s: any, far: number, id: number?): any
		for i = 0, 15 do
			local turn = s.mind.yaw + i * math.pi / 8
			local at = { x = s.mind.x + math.sin(turn) * far, z = s.mind.z + math.cos(turn) * far }
			if Grid.open(s.floor, at.x, at.z) and Grid.sees(s.floor, s.mind, at) then
				local person = { id = id or 1, x = at.x, z = at.z, speed = 0, crouched = false, high = 0 }
				table.insert(s.world.people, person)
				return person
			end
		end
		error("no room beside it")
	end
	local function play(s: any, seconds: number, each: (() -> ())?)
		for _ = 1, math.round(seconds / DT) do
			s.frames += 1
			s.world.now += DT
			if each then
				each()
			end
			if s.frames % 4 == 0 then
				Brain.footsteps(s.world)
				Hunter.think(s.mind, s.world)
			end
			Hunter.move(s.mind, s.world, DT)
			if s.mind.mode == "Windup" and s.was ~= "Windup" then
				s.windups += 1
			end
			s.was = s.mind.mode
			for _, event in s.mind.events do
				if event[1] == "Hit" then
					table.insert(s.hits, { at = s.world.now, id = event[2], why = event[3] })
				end
			end
			table.clear(s.mind.events)
			table.clear(s.mind.strikes)
		end
	end
	-- Walks from room to room at this pace, and never minds the monster.
	local function stroll(s: any, person: any, pace: number, seed: number): () -> ()
		local random, way, step = Random.new(seed), {} :: { any }, 1
		return function()
			if not way[step] then
				way, step = Grid.path(s.floor, person, s.rooms[random:NextInteger(1, #s.rooms)]) or {}, 1
			end
			local goal = way[step]
			person.speed = if goal then pace else 0
			if goal then
				local far = Brain.away(person, goal)
				if far <= pace * DT then
					person.x, person.z, step = goal.x, goal.z, step + 1
				else
					person.x, person.z = person.x + (goal.x - person.x) / far * pace * DT, person.z + (goal.z - person.z) / far * pace * DT
				end
			end
		end
	end
	-- Jogs on the spot: as loud and as obvious as running, without getting anywhere.
	local function runs(person: any): () -> ()
		return function()
			person.speed = 21
		end
	end

	-- Words, the clock of detention and the chalk circle
	local function words()
		local want = {
			Teacher = { "teacher", "principal", "headmaster", "mom", "mum", "nanny", "lunch lady", "lunchlady", "Teachers" },
			Scarecrow = { "scarecrow", "straw man", "strawman", "crow", "crows", "raven", "Scarecrows" },
		}
		for id, list in want do
			for _, typed in list do
				local got = (Blanks :: any).match("Monster", (Blanks :: any).clean(typed, "Monster"))
				check(`{typed} brings the {id}, not {got}`, got == id)
			end
		end
		check("somebody alone waits 12 seconds, a crew 25", Detention.seconds(0) == 12 and Detention.seconds(1) == 25 and Detention.seconds(3) == 25)
		local kept = Detention.new(100, 2)
		check("not over after 24 s", not Detention.over(kept, 124, 2))
		check("over after 25 s", Detention.over(kept, 125, 2))
		local left = Detention.new(100, 1)
		check("the others are gone after 3 s: still 12 s", not Detention.over(left, 103, 0) and not Detention.over(left, 111, 0) and Detention.over(left, 112, 0))
		local late = Detention.new(100, 0)
		check("nobody is kept in the last moment", Detention.late(181, 200) and not Detention.late(179, 200) and not Detention.late(181, nil))
		check("alone from the start", not Detention.over(late, 111.9, 0) and Detention.over(late, 112, 0))
		check("out well before the doors shut", Detention.new(100, 2, 130).over == 110 and Detention.over(Detention.new(100, 2), 110, 2, 130))
		check("nobody signs for themselves", not Detention.signs("ann", "ann", 1, false))
		check("nobody signs from detention, or from far away", not Detention.signs("bob", "ann", 3, true) and not Detention.signs("bob", "ann", 30, false))
		check("a colleague close by signs", Detention.signs("bob", "ann", 6, false))
		for seed = 1, 20 do
			local plan = Layout.plan(seed)
			local rooms = {}
			for _, room in plan.rooms do
				table.insert(rooms, { x = room.box.x, z = room.box.z })
			end
			local spot = Detention.spot(rooms, { x = 10, z = 60 })
			local furthest = 0
			for _, room in rooms do
				furthest = math.max(furthest, Brain.away(room, { x = 0, z = 0 }))
			end
			check(`map {seed}: the circle is far from the capsule`, spot and Brain.away(spot, { x = 0, z = 0 }) >= math.min(Detention.Safe, furthest * 0.7))
		end
		local road = Detention.spot({ { x = 0, z = 100 }, { x = 0, z = 140 } }, { x = 0, z = 90 }, function(_, z)
			return z == 100
		end)
		check("nobody sits on a road", road ~= nil and road.z == 140)
		check("a road is better than nothing", Detention.spot({ { x = 0, z = 100 } }, { x = 0, z = 90 }, function()
			return true
		end) ~= nil)
		local home = Detention.home({ { x = 0, z = 10 }, { x = 0, z = 60 }, { x = 0, z = 300 } })
		check("let out late, they stand close to the capsule", home ~= nil and home.z == 60)
		check("no rooms, no detention", Detention.spot({}, { x = 0, z = 0 }) == nil)
	end

	local function teacher(seeds: number)
		local walkers, runners, caught, first = 0, 0, 0, 0
		for seed = 1, seeds do
			for _, pace in { 16, 8 } do -- walking and sneaking past, right under her nose
				local s = stage("Teacher", seed)
				local person = beside(s, 10)
				person.crouched = pace == 8
				play(s, 60, stroll(s, person, pace, seed))
				walkers += s.windups + #s.hits
			end
			local s = stage("Teacher", seed)
			local person = beside(s, 16)
			play(s, 30, runs(person))
			runners += 1
			if s.hits[1] then
				caught += 1
				first += s.hits[1].at
				check("she sends to detention and nothing else", s.hits[1].why == "Detained")
			end
		end
		check(`walking and sneaking past her is safe, {walkers} times she reached out`, walkers == 0)
		check(`whoever runs beside her is caught, {caught} of {runners}`, caught >= runners * 0.9)
		notes[#notes + 1] = `teacher: caught {caught} of {runners} runners after {math.round(first / math.max(caught, 1) * 10) / 10} s`

		local s = stage("Teacher", 2)
		local person = beside(s, 40)
		play(s, 2.5, runs(person))
		check("she is after a runner", s.mind.mode == "Chase" or s.mind.mode == "Windup")
		s.mind.x, s.mind.z = s.rooms[1].x, s.rooms[1].z
		person.speed = 0
		play(s, Kinds.Strict.grudge + 1)
		local before = s.windups
		s.mind.x, s.mind.z = person.x, person.z
		play(s, 6)
		check("whoever behaves again is forgiven", s.windups == before)

		s = stage("Teacher", 3)
		local ann, bob = beside(s, 30, 1), beside(s, 18, 2)
		ann.x, ann.z = s.mind.x, s.mind.z + 45
		Stimuli.add(s.world.noises, s.world.now, "Clatter", bob.x, bob.z, 70)
		play(s, 0.2)
		check("a racket is blamed on whoever stands by it, and nobody else", s.mind.naughty[2] and not s.mind.naughty[1])
		s = stage("Teacher", 3)
		bob = beside(s, 18, 2)
		Stimuli.add(s.world.noises, s.world.now, "Clatter", bob.x, bob.z, 70, {})
		play(s, 6)
		check("what a monster knocks over is not your fault", not s.mind.naughty[2] and #s.hits == 0)

		s = stage("Teacher", 4)
		person = beside(s, 10)
		play(s, 20, function()
			person.speed, person.sprints = 16 * 1.3, false
		end)
		check("a walk that a problem made fast is still a walk", #s.hits == 0 and s.windups == 0)
		play(s, 20, function()
			person.speed, person.sprints = 21, true
		end)
		check("and whoever really sprints is caught", #s.hits > 0)
	end

	local function scarecrow(seeds: number)
		local moved, quiet, woke, hits = 0, 0, 0, 0
		for seed = 1, seeds do
			for _, pace in { 16, 8 } do
				local s = stage("Scarecrow", seed)
				local person = beside(s, 10)
				person.crouched = pace == 8
				local x, z = s.mind.x, s.mind.z
				play(s, 60, stroll(s, person, pace, seed))
				quiet += s.windups + #s.hits
				moved += if s.mind.x ~= x or s.mind.z ~= z then 1 else 0
			end
			local s = stage("Scarecrow", seed)
			local person = beside(s, 20)
			play(s, 20, runs(person))
			woke += if s.mind.upUntil > 0 then 1 else 0
			hits += if #s.hits > 0 then 1 else 0
		end
		check(`a quiet crew walks right past, {quiet} attacks and {moved} moves`, quiet == 0 and moved == 0)
		check(`running close sends the crows up, {woke} of {seeds}`, woke == seeds)
		check(`and it comes, {hits} of {seeds}`, hits >= seeds * 0.9)
		notes[#notes + 1] = `scarecrow: came for {hits} of {seeds} runners`

		local s = stage("Scarecrow", 2)
		local person = beside(s, 45)
		play(s, 1)
		check("it starts as a scarecrow", s.mind.mode == "Perch" and s.world.now >= s.mind.upUntil)
		Stimuli.add(s.world.noises, s.world.now, "Spot", person.x, person.z, 120, {})
		play(s, 0.4)
		check("another monster talking does not scare the crows", s.mind.mode == "Perch")
		Stimuli.add(s.world.noises, s.world.now, "Clatter", person.x, person.z, 70)
		local x, z = s.mind.x, s.mind.z
		play(s, 2)
		check("something dropped sends them up, and it goes to look", s.mind.mode ~= "Perch" and Brain.away(s.mind, { x = x, z = z }) > 3)
		play(s, Kinds.Crows.lasts - 2 + 0.3)
		x, z = s.mind.x, s.mind.z
		play(s, 5)
		check("they settle after 7 s and it stops where it is", s.mind.mode == "Perch" and s.mind.x == x and s.mind.z == z and s.mind.speed == 0)

		s = stage("Scarecrow", 5)
		person = beside(s, 25)
		play(s, 2, runs(person))
		check("it chases a runner", s.mind.mode == "Chase" or s.mind.mode == "Windup")
		person.speed = 0
		play(s, Kinds.Crows.lasts + 0.3)
		x, z = s.mind.x, s.mind.z
		person.x, person.z = x, z
		local was = #s.hits
		play(s, 10)
		check("mid-chase too: quiet, and it cannot touch you", s.mind.x == x and s.mind.z == z and #s.hits == was)

		s = stage("Scarecrow", 6)
		s.mind.x, s.mind.z = 0, 22
		play(s, 2)
		check("it never stands still by the capsule", s.mind.mode ~= "Perch")
	end

	local function sizes()
		for _, name in { "Teacher", "Scarecrow" } do
			check(`{name} is Big at most`, not Sizes.Walkers[name])
			for _, one in { { "Small", 0.6 }, { "Small", 0.8 }, { "Usual", 1 }, { "Big", 1.25 }, { "Big", 1.6 } } :: { { any } } do -- neither has a giant that walks outside
				local size, scale = one[1], one[2]
				local walked, caught = 0, 0
				for seed = 1, 4 do
					local s = stage(name, seed, scale)
					local person = beside(s, 14)
					play(s, 30, stroll(s, person, 16, seed))
					walked += s.windups
					s = stage(name, seed, scale)
					person = beside(s, 14)
					play(s, 20, runs(person))
					caught += if #s.hits > 0 then 1 else 0
				end
				check(`{size} {name}: walking past is safe`, walked == 0)
				check(`{size} {name}: a runner is caught, {caught} of 4`, caught >= 3)
			end
		end
	end

	-- Detention as the server does it
	local function server()
		local here = (theatre :: any)(true)
		local base = "src/run/server/"
		local V, CF = here.Vector3, here.CFrame
		local told, dropped = {} :: { any }, 0
		local rooms = { { x = 0, z = 60 }, { x = 40, z = 120 }, { x = -30, z = 180 } }
		here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Contains = function()
			return false
		end })
		here.stand(base .. "Floor.luau", { at = function()
			return 0
		end, map = function(position)
		return -position.X, position.Z
	end })
		here.stand(base .. "Services/CreatureService.luau", { Map = function(at)
			return -at.X, at.Z
		end, Rooms = function(name)
			return if name == "Teacher" then rooms else {}
		end, Hunters = function()
			return {}
		end })
		for _, name in { "ProblemService", "SmashService", "StorageService", "StrikeService" } do
			here.stand(base .. `Services/{name}.luau`, {})
		end
		here.stand(base .. "Services/StateService.luau", { Tell = function(player, why)
			table.insert(told, `{player.Name} {why}`)
		end })
		local Curse = here.load(base .. "Services/CurseService.luau")
		Curse.Drop = function()
			dropped += 1
		end
		Curse.Start()
		local state = here.make("Configuration", "RunState", here.replicated)
		local function place(at)
			return CF.new(-at.X, at.Y, at.Z)
		end
		local folder
		local function load()
			folder = here.make("Folder", "ContractMap")
			Curse.Load({ folder = folder, place = place }, nil, Random.new(1))
		end
		local function go(seconds: number)
			for _ = 1, math.round(seconds * 4) do
				here.run(0.25)
				Curse.Step(1000 + here.now)
			end
		end
		load()
		local ann = here.join(1, "Ann", V.new(-10, 3, 50))
		local bob = here.join(2, "Bob", V.new(10, 3, 50))
		local function body(player)
			local humanoid = player.Character:FindFirstChild("Humanoid")
			return player.Character.PrimaryPart, humanoid
		end
		for _, player in { ann, bob } do
			local root, humanoid = body(player)
			humanoid.JumpHeight, humanoid.HipHeight, root.Size = 7, 2, V.new(2, 2, 1)
		end
		local function detain(player)
			Curse.Struck(player, "Detained")
			return folder:FindFirstChild("SignOut")
		end
		local mark = detain(ann)
		local root, humanoid = body(ann)
		check("she sits down far from the capsule", root.Anchored and humanoid.JumpHeight == 0 and ann:GetAttribute("DetentionAt") and root.Position.Magnitude >= 60)
		check("what she carried is put down", dropped == 1)
		check("nothing hurts her there, and her hands are busy", Curse.Safe(ann) and not Curse.Safe(bob))
		local prompt = mark and mark:FindFirstChild("SignOut")
		check("there is something to sign", prompt)
		prompt.Triggered:Fire(ann)
		prompt.Triggered:Fire(bob)
		check("not by herself, and not from far away", ann:GetAttribute("Detention"))
		bob.Character:PivotTo(CF.new(root.Position + V.new(4, 0, 0)))
		prompt.Triggered:Fire(bob)
		check("a colleague signs her out", not ann:GetAttribute("Detention") and not root.Anchored and humanoid.JumpHeight == 7 and not folder:FindFirstChild("SignOut"))
		check("and she hears about it", table.find(told, "Ann SignedOut"))
		detain(ann)
		go(24)
		check("still there after 24 s", ann:GetAttribute("Detention"))
		go(1.5)
		check("out after 25 s", not ann:GetAttribute("Detention") and not root.Anchored)
		detain(ann)
		root.CFrame, root.Position = CF.new(0, 3, 20), V.new(0, 3, 20)
		go(0.25)
		check("whatever moves her, she is back in her circle", (root.Position - folder:FindFirstChild("SignOut").Position).Magnitude < 3)
		here.quit(bob)
		go(13)
		check("left alone, 12 s are enough", not ann:GetAttribute("Detention"))
		detain(ann)
		go(11)
		check("alone: still there after 11 s", ann:GetAttribute("Detention"))
		go(1.5)
		check("alone: out after 12 s", not ann:GetAttribute("Detention"))
		state:SetAttribute("EndsAt", 1000 + here.now + 26)
		detain(ann)
		go(6.5)
		check("out before the capsule leaves", not ann:GetAttribute("Detention"))
		state:SetAttribute("EndsAt", nil)
		for round = 1, 2 do -- the contract ends while somebody sits
			detain(ann)
			Curse.Unload()
			check(`round {round}: the end of a contract lets everybody go`, not ann:GetAttribute("Detention") and not root.Anchored and humanoid.JumpHeight == 7 and not Curse.Safe(ann))
			load()
		end
		detain(ann)
		check("and it works again in the next one", ann:GetAttribute("Detention"))
		here.quit(ann)
		check("leaving takes the circle away", not folder:FindFirstChild("SignOut") and #here.errors == 0)
	end

	if part == "rules" then
		words()
		teacher(8)
		scarecrow(8)
	elseif part == "server" then
		server()
	elseif part == "sizes" then
		sizes()
	else
		teacher(6)
		scarecrow(6)
	end
	return done()
end
