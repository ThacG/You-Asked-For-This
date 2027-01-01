--!strict
-- Wave seven, the monsters: baby, elephant, troll, giant crab, bat, nutcracker and noob. Pure rules on a real map without parts. What the
-- server does with them is in wave7-server.
return function(Layout: any, creatures: any, shared: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and #failed < 30 then
			table.insert(failed, rule)
		end
	end
	local DT = 1 / 20
	local Hunter, Kinds = require(creatures.Hunter) :: any, require(creatures.Kinds) :: any
	local Brain, Grid, Stimuli = require(creatures.Brain) :: any, require(creatures.Grid) :: any, require(creatures.Stimuli) :: any
	local Baby, Trunk, Troll, Crab, Bat, Drummer, Noob = require(creatures.Baby) :: any, require(creatures.Trunk) :: any, require(creatures.Troll) :: any, require(creatures.Crab) :: any, require(creatures.Bat) :: any, require(creatures.Drummer) :: any, require(creatures.Noob) :: any

	local function stage(name: string, seed: number): any
		local plan = Layout.plan(seed)
		local row = Kinds.List[name]
		local floor = Hunter.floor(Layout, plan, row.body)
		local rooms = {}
		for _, room in plan.rooms do
			local id = room.wide and Grid.nearest(floor, room.box.x, room.box.z)
			local at = if id then Grid.at(floor, id) else nil
			if at and Brain.away(at, { x = 0, z = 0 }) > 60 then
				table.insert(rooms, at)
			end
		end
		local start = rooms[seed % #rooms + 1]
		local mind = Hunter.new(name, start.x, start.z, seed)
		mind.kind = row
		local world = { floor = floor, now = 0, people = {} :: { any }, noises = Stimuli.new(), crew = 1, depth = 1, food = {}, hides = {}, spots = rooms, rooms = rooms, lures = {} } :: any
		return { mind = mind, world = world, floor = floor, rooms = rooms, events = {} :: { any }, frames = 0 }
	end
	local function ahead(s: any, far: number): any
		local best, most = 0, -1
		for i = 0, 31 do
			local turn = i * math.pi / 16
			local free = 0
			while free < 60 and Grid.open(s.floor, s.mind.x + math.sin(turn) * (free + 1), s.mind.z + math.cos(turn) * (free + 1)) do
				free += 1
			end
			if free > most then
				best, most = turn, free
			end
		end
		s.mind.yaw = best
		local person = { id = #s.world.people + 1, x = s.mind.x + math.sin(best) * math.min(far, most), z = s.mind.z + math.cos(best) * math.min(far, most), speed = 0, crouched = false, high = 0, load = 0 }
		table.insert(s.world.people, person)
		return person
	end
	local function play(s: any, seconds: number, each: (() -> ())?)
		for _ = 1, math.round(seconds / DT) do
			s.frames += 1
			s.world.now += DT
			if each then
				each()
			end
			if s.frames % 4 == 0 then
				Hunter.think(s.mind, s.world)
			end
			Hunter.move(s.mind, s.world, DT)
			for _, event in s.mind.events do
				table.insert(s.events, event)
			end
			table.clear(s.mind.events)
		end
	end
	local function count(s: any, what: string): number
		local n = 0
		for _, event in s.events do
			n += if event[1] == what then 1 else 0
		end
		return n
	end
	local function noise(s: any, loud: number, by: any?, x: number?, z: number?)
		Stimuli.add(s.world.noises, s.world.now, "Crash", x or s.mind.x, z or s.mind.z, loud, by)
	end
	-- Ducks so many times, with so many seconds from one to the next.
	local function bow(s: any, who: any, times: number, pause: number)
		for _ = 1, times do
			who.crouched = true
			play(s, pause / 2)
			who.crouched = false
			play(s, pause / 2)
		end
	end
	-- Stands right in front of it, wherever it has got to, and then ducks.
	local function greet(s: any, who: any, times: number)
		play(s, 0.3)
		for _ = 1, 3 do -- it may turn a corner in between
			if s.mind.mode == "Salute" or s.mind.mode == "Follow" then
				break
			end
			s.mind.turning = s.mind.yaw
			who.x, who.z = s.mind.x + math.sin(s.mind.yaw) * 3, s.mind.z + math.cos(s.mind.yaw) * 3
			bow(s, who, times, 0.8)
		end
	end
	local function hits(s: any, id: any): number
		local n = 0
		for _, event in s.events do
			n += if event[1] == "Hit" and event[2] == id then 1 else 0
		end
		return n
	end

	for seed = 1, 3 do
		-- The baby
		do
			local s = stage("Baby", seed)
			local one = ahead(s, 10)
			play(s, 5)
			check("the baby sleeps while nobody is loud", s.mind.mode == "Sleep" and s.mind.sleep == 3)
			noise(s, 89, 1)
			play(s, 2)
			check("a noise below 90 studs does not count", s.mind.sleep == 3)
			noise(s, 100, 1)
			noise(s, 100, 1)
			play(s, 2)
			check("one crash takes a third, however often it clatters", s.mind.sleep == 2 and count(s, "Stir") == 1)
			noise(s, 100, 1)
			play(s, 2)
			noise(s, 100, 1)
			play(s, 1)
			check("the third one wakes it", s.mind.mode == "Cry" and s.mind.target == 1)
			play(s, 12)
			check("it hugs whoever was loud", hits(s, 1) >= 1 and count(s, "Hold") >= 1)
			check("a hug hurts nobody", Kinds.Hurts.Hugged[1] == 0)
			check("the crying carries far", count(s, "Cry") >= 2)
			one.x, one.z = s.mind.x + 4, s.mind.z
			local was = count(s, "Hold")
			bow(s, one, 4, 1.2)
			check("three slow bows beside it put it to sleep", s.mind.mode == "Sleep" and s.mind.sleep == 3)
			play(s, 20)
			check("and it stays asleep", s.mind.mode == "Sleep" and count(s, "Hold") <= was + 1)
			-- two of them sing twice as fast
			local function song(crew: number): number
				local t = stage("Baby", seed)
				local all = {}
				for i = 1, crew do
					all[i] = ahead(t, 6)
				end
				play(t, 0.4)
				t.mind.sleep, t.mind.target = 0, nil
				Brain.become(t.mind, t.world.now, "Sit")
				for i = 1, 40 do
					for at, singer in all do
						singer.crouched = (i + at) % 6 < 3
					end
					play(t, 0.2)
					if t.mind.mode == "Sleep" then
						return i
					end
				end
				return 99
			end
			local alone, pair = song(1), song(2)
			check("one person can sing it to sleep", alone < 40)
			check("two are faster", pair < alone)
			local hasty = stage("Baby", seed)
			local fan = ahead(hasty, 6)
			play(hasty, 0.4)
			hasty.mind.sleep = 0
			Brain.become(hasty.mind, hasty.world.now, "Sit")
			bow(hasty, fan, 8, 0.4)
			check("hopping up and down is no lullaby", hasty.mind.mode ~= "Sleep")
			hasty.world.people = {}
			play(hasty, Kinds.Baby.tired + 3)
			check("left alone it goes back to sleep by itself", hasty.mind.mode == "Sleep")
		end
		-- Four people, one of them leaves in the middle of a hug
		do
			local s = stage("Baby", seed)
			for _ = 1, 4 do
				ahead(s, 12)
			end
			for _ = 1, 3 do
				noise(s, 100, 3)
				play(s, 1.8)
			end
			check("of four, the loud one is meant", s.mind.target == 3)
			for _ = 1, 200 do
				if s.mind.mode == "Hug" then
					break
				end
				play(s, 0.1)
			end
			check("and hugged", s.mind.mode == "Hug")
			s.world.people = { s.world.people[1] }
			play(s, 0.5)
			check("somebody who leaves is let go", s.mind.target ~= 3)
		end

		-- The elephant
		do
			local s = stage("Elephant", seed)
			local one = ahead(s, 30)
			one.holds = false
			play(s, 4)
			check("empty hands do not interest it", s.mind.follows == nil)
			s.mind.way, s.mind.step = {}, 1
			one.x, one.z = s.mind.x + math.sin(s.mind.yaw) * 6, s.mind.z + math.cos(s.mind.yaw) * 6
			one.holds = true
			for _ = 1, 100 do
				play(s, 0.2)
				if s.mind.follows then
					break
				end
			end
			check("whoever carries something is followed", s.mind.follows == 1)
			local two = { id = 2, x = one.x, z = one.z, speed = 0, crouched = false, high = 0, load = 1, holds = true }
			table.insert(s.world.people, two)
			play(s, 2)
			check("and nobody else after that", s.mind.follows == 1)
			-- behind a wall it makes a doorway
			local walls = 0
			s.world.breach = function(x: number, z: number): boolean
				walls += 1
				for dx = -6, 6, 1 do
					for dz = -6, 6, 1 do
						local id = Grid.nearest(s.floor, x + dx, z + dz)
						local _ = id
					end
				end
				s.floor = table.clone(s.floor)
				s.floor.blocked = table.clone(s.floor.blocked)
				for id, blocked in s.floor.blocked do
					local at = Grid.at(s.floor, id)
					if blocked and (at.x - x) ^ 2 + (at.z - z) ^ 2 < 64 then
						s.floor.blocked[id] = false
					end
				end
				s.world.floor = s.floor
				return Grid.open(s.floor, x, z)
			end
			local far, most = nil, 0
			for _, room in s.rooms do
				local gap = Brain.away(room, s.mind)
				if gap > most and gap < 130 and Grid.Storey(room.z) == Grid.Storey(s.mind.z) and not Grid.sees(s.floor, s.mind, room) then
					far, most = room, gap
				end
			end
			if far then
				s.world.people = { one }
				one.x, one.z = far.x, far.z
				local straight = most
				play(s, straight / 6 + 25)
				check("it comes in a straight line through the walls", walls > 0 and Brain.away(s.mind, one) < 25)
			end
			-- food and friendship
			s.world.lures = { { id = 77, x = s.mind.x + 6, z = s.mind.z } }
			one.x, one.z = s.mind.x + 8, s.mind.z
			play(s, 4)
			s.world.lures = {}
			check("it eats what lies there", count(s, "Ate") >= 1)
			check("and remembers who brought it", s.mind.friend == 1 and count(s, "Friend") >= 1)
			check("a stranger cannot load it", not Trunk.load(s.mind, 2, s.world.now))
			check("a friend can", Trunk.load(s.mind, 1, s.world.now) and s.mind.mode == "Haul")
			check("one thing for one meal", not Trunk.load(s.mind, 1, s.world.now))
			play(s, 90)
			check("it takes the load to the capsule", count(s, "Unload") == 1 and s.mind.haul == nil)
			check("and never into it", Brain.away(s.mind, { x = 0, z = 0 }) > 10)
			s.world.people = {}
			play(s, Kinds.Trunk.waits + 2)
			check("somebody who is gone for good is forgotten", s.mind.follows == nil)
		end

		-- The troll
		do
			local s = stage("Troll", seed)
			local post = Troll.post(s.floor, s.rooms, s.rooms[1])
			local _, way = 0, 0
			for _, room in s.rooms do
				for _, corner in Grid.path(s.floor, { x = post.x, z = post.z }, room) or {} do
					local _ = corner
				end
				way += 1
			end
			check("he sits well away from the capsule", Brain.away(post, { x = 0, z = 0 }) > Kinds.Toll.door)
			local busy = 0
			local id = Grid.nearest(s.floor, 0, 20)
			for _, room in s.rooms do
				local at = Grid.at(s.floor, id)
				for _, corner in Grid.path(s.floor, at, room) or {} do
					local long = math.max(Brain.away(at, corner), 0.1)
					local t = math.clamp(((post.x - at.x) * (corner.x - at.x) + (post.z - at.z) * (corner.z - at.z)) / long / long, 0, 1)
					if Brain.away(post, { x = at.x + (corner.x - at.x) * t, z = at.z + (corner.z - at.z) * t }) < 7 then
						busy += 1
						break
					end
					at = corner
				end
			end
			check("more than one way leads past him", busy >= 2)
			s.mind.x, s.mind.z = post.x, post.z
			local one = { id = 1, x = post.x + 10, z = post.z, speed = 0, crouched = false, high = 0, load = 1 }
			s.world.people = { one }
			play(s, 1)
			check("he holds out his hand", s.mind.mode == "Toll" and count(s, "Ask") == 1)
			one.x = post.x + 4
			play(s, 1)
			check("squeezing past is stopped", count(s, "Shove") >= 1 and s.events[#s.events] ~= nil)
			local shove: any = nil
			for _, event in s.events do
				shove = if event[1] == "Shove" then event else shove
			end
			check("and thrown back to where they came from", shove and shove[3] > post.x + 5)
			check("then it costs two", Troll.owes(s.mind) == 2)
			check("one is not enough", not Troll.pay(s.mind, s.world.now) and not Troll.open(s.mind, s.world.now))
			check("two are", Troll.pay(s.mind, s.world.now) and Troll.open(s.mind, s.world.now))
			local was = count(s, "Shove")
			table.insert(s.world.people, { id = 2, x = post.x + 2, z = post.z, speed = 10, crouched = false, high = 0, load = 0 })
			play(s, 50)
			check("everybody may pass for a minute", count(s, "Shove") == was)
			s.world.people = { one }
			one.x = post.x + 10
			play(s, 15)
			check("then he wants one thing again", s.mind.mode == "Toll" and Troll.owes(s.mind) == 1)
			one.load = 0
			play(s, Kinds.Toll.sighs + 1)
			check("whoever has nothing waits, and he sighs", count(s, "Sigh") == 1 and Troll.open(s.mind, s.world.now))
			play(s, Kinds.Toll.mercy + 2)
			s.world.people, s.world.others = {}, { { x = post.x + 3, z = post.z } }
			play(s, 1)
			check("monsters have nothing to give", count(s, "Bounce") >= 1)
			s.world.others = {}
			s.mind.x += 6
			play(s, 8)
			check("pushed away, he goes back to his door", Brain.away(s.mind, post) < 2)
		end

		-- The giant crab
		do
			local s = stage("GiantCrab", seed)
			local one = ahead(s, 16)
			one.load = 1
			play(s, 0.5)
			check("it has to turn first", s.mind.mode == "Windup")
			play(s, 2)
			check("for three seconds", s.mind.mode == "Windup" and hits(s, 1) == 0)
			play(s, 3)
			check("then it runs sideways and snips", hits(s, 1) == 1 and count(s, "Snip") == 1)
			check("once, and then it rests", s.mind.mode == "Rest" or s.mind.mode == "Roam")
			local t = stage("GiantCrab", seed)
			t.mind.yaw = 0
			check("what is in front of its nose is not beside it", not Crab.beside(t.mind, { x = t.mind.x, z = t.mind.z + 5 }))
			check("nor behind it", not Crab.beside(t.mind, { x = t.mind.x, z = t.mind.z - 5 }))
			check("left and right are", Crab.beside(t.mind, { x = t.mind.x + 5, z = t.mind.z }) and Crab.beside(t.mind, { x = t.mind.x - 5, z = t.mind.z }))
			local dodge = ahead(t, 16)
			play(t, 2.6)
			local dx, dz = dodge.x - t.mind.x, dodge.z - t.mind.z
			dodge.x, dodge.z = t.mind.x - dz, t.mind.z + dx -- a quarter of the way around it
			play(t, 1.5)
			check("whoever walks around it at the last moment is fine", hits(t, 1) == 0)
			t.world.people = {}
			play(t, 6)
			check("and with nobody there it strolls on", t.mind.mode == "Roam")
		end

		-- The bat
		do
			local s = stage("Bat", seed)
			local still, runs = ahead(s, 20), ahead(s, 30)
			still.speed, runs.speed = 0, 0
			play(s, 7)
			check("it squeaks every four seconds", count(s, "Ping") == 2)
			check("nobody who stands still is found", count(s, "Found") == 0)
			check("it hangs from the ceiling", s.mind.high > 7)
			runs.speed = 16
			for _ = 1, 40 do
				play(s, 0.2)
				if s.mind.mode ~= "Hang" then
					break
				end
			end
			check("whoever moves is", s.mind.target == 2 and count(s, "Found") == 1)
			check("and told before it comes", hits(s, 2) == 0)
			play(s, 7)
			check("still moving there, and it bites", hits(s, 2) >= 1)
			check("the other one is furniture", hits(s, 1) == 0)
			local t = stage("Bat", seed)
			local one = ahead(t, 24)
			one.speed = 16
			for _ = 1, 40 do
				play(t, 0.2)
				if t.mind.mode == "Notice" then
					break
				end
			end
			one.speed = 0
			play(t, 6)
			check("freezing saves you", hits(t, 1) == 0 and count(t, "Furniture") >= 1)
			t.world.people = {}
			local x, z = t.mind.x, t.mind.z
			play(t, 40)
			check("alone it tries other ceilings", Brain.away(t.mind, { x = x, z = z }) > 1)
			local u = stage("Bat", seed)
			table.insert(u.world.people, { id = 1, x = 0, z = 10, speed = 16, crouched = false })
			u.mind.x, u.mind.z = 0, 40
			play(u, 9)
			check("nobody is found beside the capsule", count(u, "Found") == 0)
		end

		-- The nutcracker
		do
			local s = stage("Nutcracker", seed)
			local one = ahead(s, 10)
			greet(s, one, 2)
			check("two bows and he salutes", count(s, "Salute") == 1)
			play(s, 1.5)
			check("then he marches behind you", s.mind.mode == "Follow" and s.mind.target == 1)
			check("he opens something for you", Drummer.cracks(s.mind, 1, s.world.now) and not Drummer.cracks(s.mind, 2, s.world.now))
			s.mind.cracked = true
			check("but only once", not Drummer.cracks(s.mind, 1, s.world.now))
			one.speed, one.sprints = 21, true
			play(s, 5)
			check("his own colleague may run", count(s, "Attack") == 0)
			play(s, Kinds.Drum.serves)
			check("after forty seconds he goes back", count(s, "Dismissed") == 1 and s.mind.target ~= 1 or s.mind.mode == "Alarm")
			local t = stage("Nutcracker", seed)
			local two = ahead(t, 25)
			t.mind.turning = t.mind.yaw
			two.speed, two.sprints = 16, false
			play(t, 1)
			check("walking is allowed", count(t, "Attack") == 0)
			t.mind.way = {}
			two.x, two.z = t.mind.x + math.sin(t.mind.yaw) * 14, t.mind.z + math.cos(t.mind.yaw) * 14
			two.speed, two.sprints = 21, true
			play(t, 0.6)
			check("running where he looks is not", count(t, "Attack") == 1 and t.mind.mode == "Alarm")
			local loud = 0
			for _, one_ in t.world.noises.noises do
				loud = math.max(loud, one_.loud)
			end
			check("and everybody hears his drum", loud >= 150)
			t.world.people = {}
			play(t, 1)
			check("somebody who leaves ends the alarm", t.mind.mode ~= "Alarm")
			local u = stage("Nutcracker", seed)
			local back = ahead(u, 10)
			u.mind.turning = u.mind.yaw
			back.x, back.z = u.mind.x - math.sin(u.mind.yaw) * 8, u.mind.z - math.cos(u.mind.yaw) * 8
			back.speed, back.sprints = 21, true
			u.mind.way = {}
			local seen = Drummer.front(u.mind, back, 60)
			check("behind him he sees nothing", not seen)
			-- he only looks somewhere else on a beat
			local turns, last, beats = 0, u.mind.yaw, 0
			u.world.people = {}
			play(u, 12, function()
				if u.mind.yaw ~= last then
					turns += 1
					last = u.mind.yaw
				end
			end)
			beats = 12 / Kinds.Drum.beat
			check("he turns on the beat", turns <= beats + 1)
		end

		-- The new colleague
		do
			local s = stage("Noob", seed)
			local one = ahead(s, 8)
			play(s, 1)
			check("he does not know anybody yet", s.mind.target == nil)
			greet(s, one, 1)
			check("a bow and he follows you", s.mind.target == 1 and count(s, "Friend") == 1)
			local near = s.rooms[1]
			for _, room in s.rooms do
				if Brain.away(room, s.mind) < Brain.away(near, s.mind) and Brain.away(room, s.mind) > 4 then
					near = room
				end
			end
			s.world.prizes = { { id = 5, x = near.x, z = near.z }, { id = 6, x = near.x + 3, z = near.z }, { id = 7, x = near.x, z = near.z, heavy = true } }
			check("only for a friend", not Noob.point(s.mind, 2, 5, s.world))
			check("nothing heavy", not Noob.point(s.mind, 1, 7, s.world))
			check("point, and he goes", Noob.point(s.mind, 1, 5, s.world))
			play(s, 40)
			check("he brings something back", count(s, "PickUp") >= 1 and count(s, "PutDown") >= 1)
			check("nobody is ever hurt by him", hits(s, 1) == 0 and Kinds.Hurts.Helped[1] == 0)
			local wrong = 0
			for i = 1, 60 do
				s.mind.haul, s.mind.errand = nil, nil
				Noob.point(s.mind, 1, 5, s.world)
				wrong += if s.mind.errand and s.mind.errand.id == 5 then 0 else 1
				local _ = i
			end
			check("half the time it is something like it", wrong > 15 and wrong < 45)
			s.mind.errand, s.mind.haul, s.world.prizes = nil, nil, {}
			play(s, 30)
			check("he presses things", count(s, "Press") >= 1)
			s.world.people = {}
			play(s, Kinds.Noob.waits + 2)
			check("a friend who left is missed, and then he finds another", s.mind.target == nil)
		end
	end

	-- Net, horn, glove: every one of them has to sit still for a moment and then goes on as before.
	for _, name in { "Baby", "Elephant", "Troll", "GiantCrab", "Bat", "Nutcracker", "Noob" } do
		local s = stage(name, 2)
		ahead(s, 20)
		play(s, 3)
		s.mind.until_ = s.world.now + 2.4
		Brain.stop(s.mind)
		Brain.become(s.mind, s.world.now, "Rest")
		local x, z = s.mind.x, s.mind.z
		play(s, 2)
		check(`{name} stays down after a hit`, s.mind.mode == "Rest" and Brain.away(s.mind, { x = x, z = z }) < 2)
		play(s, 4)
		check(`{name} gets up again`, s.mind.mode ~= "Rest" or name == "GiantCrab" or name == "Bat")
		check(`{name} has a hurt of its own`, Kinds.Hurts[Kinds.List[name].attack.why] ~= nil)
	end

	-- Words
	local Blanks, RunText, Fit = shared.Blanks, shared.RunText, shared.Fit
	for word, id in {
		baby = "Baby", toddler = "Baby", infant = "Baby", crying = "Baby", elephant = "Elephant", mammoth = "Elephant", trunk = "Elephant", troll = "Troll", ogre = "Troll", toll = "Troll",
		crab = "GiantCrab", lobster = "GiantCrab", claw = "GiantCrab", pincers = "GiantCrab", bat = "Bat", bats = "Bat", sonar = "Bat", nutcracker = "Nutcracker", toysoldier = "Nutcracker", tinsoldier = "Nutcracker",
		noob = "Noob", newbie = "Noob", beginner = "Noob", newplayer = "Noob", rookie = "Noob",
	} do
		check(`"{word}" is the {id}`, Blanks.match("Monster", word) == id)
	end
	local lone, small = Blanks.sized("baby")
	check("a baby is a baby and not something small", lone == "baby" and small == nil)
	local bear, little = Blanks.sized("baby bear")
	check("a baby bear is a small bear", bear == "bear" and little == "Small")
	for _, id in { "Baby", "Elephant", "Troll", "GiantCrab", "Bat", "Nutcracker", "Noob" } do
		check(`{id} has a row, tips and lines`, Fit.Rows.Monsters[id] ~= nil and #RunText.MonsterTips[id] == 4 and RunText[id] ~= nil)
		check(`{id} tells what it did`, RunText.Notices[Kinds.List[id].attack.why] ~= nil)
	end
	-- Until the models are there the words keep their old meaning in the live game.
	local copy = table.clone(Blanks.Things)
	Blanks.hold({ Monster = { "Baby", "Elephant", "Troll", "GiantCrab", "Bat", "Nutcracker", "Noob" } })
	check("held back, a bat is a vampire again", Blanks.match("Monster", "bat") == "Vampire" and Blanks.match("Monster", "elephant") == "Dinosaur")
	Blanks.Things = copy

	return (if #failed > 0 then "FAILED " .. table.concat(failed, "\nFAILED ") .. "\n" else "") .. `{checks - #failed} passed, {#failed} failed`
end
