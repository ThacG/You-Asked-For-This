--!strict
-- Loot that moves: the arc of a drop and a throw, the smooth way between the server's steps, what StorageService says about it, and what
-- the client's Motion does with the real body. Without Studio, so nobody has seen it here.
return function(Glide: any, theatre: any, motion: (any) -> any): string
	local log, failed, passed = {}, 0, 0
	local function test(name: string, run: () -> ())
		local ok, err = pcall(run)
		if ok then
			passed += 1
		else
			failed += 1
			table.insert(log, `FAILED {name}: {err}`)
		end
	end
	local V, CF = Vector3.new, CFrame.new
	local EARTH, LIGHT = 196.2, 55

	test("a drop falls in an arc, never below its goal, and ends exactly there", function()
		for _, gravity in { EARTH, LIGHT, EARTH / 5 } do
			for _, case in { { V(0, 3, 0), V(0, 0.5, 1) }, { V(0, 3, 0), V(40, 0.5, 0) }, { V(0, 30, 0), V(0, 1, 0) }, { V(0, 0, 0), V(3, 6, 0) } } do
				local from, to = case[1], case[2]
				local lasts = Glide.toss(from, to, gravity)
				assert((Glide.fall(from, to, lasts, gravity, 0) - from).Magnitude < 1e-4, "it does not start in the hand")
				assert(Glide.fall(from, to, lasts, gravity, lasts) == to and Glide.fall(from, to, lasts, gravity, 99) == to, "not exactly where it lies")
				local top, before = -math.huge, from
				for i = 1, 200 do
					local at = Glide.fall(from, to, lasts, gravity, lasts * i / 200)
					assert(at.Y >= math.min(from.Y, to.Y) - 0.01, "through the floor")
					assert((at - before).Magnitude < 1.5, "a jump")
					top, before = math.max(top, at.Y), at
				end
				assert(top - math.max(from.Y, to.Y) < Glide.Arc + 2, `{top} studs high`)
			end
		end
	end)
	test("low gravity makes it at least twice as slow, but nothing hangs", function()
		local from, to = V(0, 3, 0), V(0, 0.5, 1)
		local usual, slow = Glide.toss(from, to, EARTH), Glide.toss(from, to, LIGHT)
		assert(slow > usual * 2 and slow < 1, `{usual} s and {slow} s`)
		assert(Glide.toss(from, V(0, 2.5, 0), EARTH, 0) < 0.1, "a thing that loses its shelf does not hop")
	end)

	-- steps: the real way. Every frame has to be close to it, a moment late, and never faster than it by much.
	local function ride(way: (number) -> Vector3, seconds: number, tick: () -> number, lag: () -> number): (number, number, CFrame, CFrame)
		local arrivals, t = {}, 0
		while t < seconds do
			table.insert(arrivals, { t = t + lag(), at = CF(way(t)) })
			t += tick()
		end
		table.insert(arrivals, { t = seconds + lag(), at = CF(way(seconds)) })
		local track = Glide.new(CF(way(0)), 0)
		local shown, worst, still, n = way(0), 0, 0, 0
		local last = CF(way(0))
		for frame = 1, math.ceil((seconds + 1) * 60) do
			local now = frame / 60
			while arrivals[1] and arrivals[1].t <= now do
				last = table.remove(arrivals, 1).at
				Glide.push(track, last, now)
			end
			local at = Glide.at(track, now).Position
			local real = math.max(1e-3, (way(math.clamp(now, 0, seconds)) - way(math.clamp(now - 1 / 60, 0, seconds))).Magnitude)
			if now > 0.5 and now < seconds - 0.1 then
				n += 1
				worst = math.max(worst, (at - shown).Magnitude / real)
				still += if (at - shown).Magnitude < real * 0.2 then 1 else 0
			end
			shown = at
		end
		return worst, still / n, (Glide.at(track, seconds + 2)), last
	end
	test("ten steps a second look like a river at 60 frames", function()
		local random = Random.new(3)
		local function way(t: number): Vector3 -- as fast as the chocolate, round a bend
			return V(math.sin(t * 0.8) * 20, 0, t * 9)
		end
		local worst, still, ends, goal = ride(way, 6, function()
			return 0.1
		end, function()
			return random:NextNumber(0.02, 0.05)
		end)
		assert(worst < 1.7, `a frame goes {worst} times as far as it should`)
		assert(still < 0.02, `it stands still in {still * 100}% of the frames`)
		assert(ends == goal, "it ends somewhere else")
	end)
	test("a server and a line that stutter do not show", function()
		local random = Random.new(8)
		local worst, still, ends, goal = ride(function(t: number)
			return V(t * 16, 0, 0)
		end, 6, function()
			return random:NextNumber(0.08, 0.13)
		end, function()
			return random:NextNumber(0.02, 0.06)
		end)
		assert(worst < 2 and still < 0.04, `{worst} times as far, {still * 100}% standing`)
		assert(ends == goal, "it ends somewhere else")
	end)
	test("it lands on the floor and not in it", function()
		local track = Glide.new(CF(0, 10, 0), 0)
		for i = 1, 20 do
			Glide.push(track, CF(0, math.max(0, 10 - i), 0), i * 0.1)
			for f = 0, 5 do
				assert(Glide.at(track, i * 0.1 + f / 60).Position.Y >= 0, "below the floor")
			end
		end
	end)
	test("what was put somewhere else is there at once, and what lay still does not creep", function()
		local track = Glide.new(CF(0, 0, 0), 0)
		Glide.push(track, CF(500, 0, 0), 1)
		assert(Glide.at(track, 1).Position.X == 500, "it flies through the map")
		track = Glide.new(CF(0, 0, 0), 0)
		Glide.push(track, CF(1, 0, 0), 30)
		assert(Glide.at(track, 30).Position.X == 0 and Glide.at(track, 30.3).Position.X == 1, "half a minute for one stud")
	end)

	-- The server ------------------------------------------------------------------------------------------------
	local here = theatre(false)
	local base = "src/run/server/"
	local solid = { Y = 0 }
	here.stand(base .. "Floor.luau", { map = function(at)
		return -at.X, at.Z
	end, at = function()
		return 0
	end })
	here.stand(base .. "Services/CapsuleService.luau", { Contains = function()
		return false
	end, Parts = function()
		return {}
	end })
	here.stand(base .. "Services/DepthWorld.luau", {})
	here.stand(base .. "Services/StateService.luau", { Set = function() end, SetTable = function() end, Tell = function() end })
	here.stand("src/run/shared/LootArt.luau", {
		make = function(kind)
			local part = here.make("Part", kind)
			part.Size, part.Anchored = V(1, 1, 1), true
			return part
		end,
		height = function()
			return 1
		end,
		size = function()
			return V(1, 1, 1)
		end,
		scale = function()
			return 1
		end,
		ready = function()
			return true
		end,
	})
	here.ray = function(from: Vector3)
		return if solid.Y and from.Y >= solid.Y then { Position = V(from.X, solid.Y, from.Z) } else nil
	end
	local Storage = here.load(base .. "Services/StorageService.luau")
	Storage.Depth(nil)
	local function loose(at: CFrame): (any, any)
		return Storage.Spawn("Mug", 10, at, nil, true)
	end
	test("who carries it along tags it, the model stays the same one, and after a moment it is at rest", function()
		local item, body = loose(CF(0, 0.5, 0))
		assert(not body:HasTag(Glide.Moves) and not body:HasTag(Glide.Falls), "work for something that lies still")
		Storage.Float(item.id, V(1, 0, 0))
		assert(body:HasTag(Glide.Moves) and body.CFrame.Position == V(1, 0.5, 0), "not tagged")
		Storage.Still(here.now + 0.5)
		assert(body:HasTag(Glide.Moves), "too soon")
		Storage.Return(item.id, V(2, 0, 0))
		assert(body.Parent and body.CFrame.Position == V(2, 0.5, 0) and Storage.At(item.id) == V(2, 0.5, 0), "another model, or another place")
		Storage.Still(here.now + 5)
		assert(not body:HasTag(Glide.Moves), "still looked at")
		Storage.Moved(item.id, body.CFrame)
		assert(body:HasTag(Glide.Moves), "the magnet does not count")
	end)
	test("somebody takes it on the way, and the next contract knows nothing of it", function()
		local item, body = loose(CF(0, 0.5, 0))
		Storage.Float(item.id, V(1, 0, 0))
		Storage.Eat(item.id)
		assert(body.Parent == nil, "its body is still there")
		Storage.Still(here.now + 5)
		Storage.Use(Storage.Ledger())
		Storage.Still(here.now + 5)
	end)
	test("knocked away it flies there, and where it lies counts at once", function()
		local item = loose(CF(0, 0.5, 0))
		Storage.Return(item.id, V(6, 0, 0))
		local body
		for _, one in here.workspace:GetDescendants() do
			if one:GetAttribute("Item") == item.id then
				body = one
			end
		end
		assert(body and body:HasTag(Glide.Falls) and body:GetAttribute("TossFrom") == V(0, 0.5, 0) and body:GetAttribute("TossTo").Position == V(6, 0.5, 0), "no flight")
		assert(body.CFrame.Position == V(6, 0.5, 0) and body:GetAttribute("TossTime") > 0.1, "it lies somewhere else")
		Storage.Float(item.id, V(6, 2, 0))
		assert(body:GetAttribute("Toss") == nil, "two things move it")
	end)
	test("what it stood on breaks: it falls, and does not hang", function()
		local item, body = loose(CF(0, 5.5, 0))
		solid.Y = 5
		local two, second = loose(CF(3, 5.5, 0))
		solid.Y = 0
		Storage.Settle(V(0, 0, 0), 20)
		assert(second.CFrame.Position == V(3, 0.5, 0) and second:GetAttribute("TossFrom") == V(3, 5.5, 0), `it hangs in the air: {second.CFrame.Position}, {second:GetAttribute("TossFrom")}`)
		assert(body.CFrame.Position.Y == 5.5, "what was up there on purpose came down")
		Storage.Eat(item.id)
		Storage.Eat(two.id)
	end)

	-- The screen ------------------------------------------------------------------------------------------------
	test("the screen moves the real body, lets go of it, and starts again for the next thing", function()
		local links, frames = {}, {} :: { [any]: boolean }
		local function signal(name: string): any
			return { Connect = function(_, act)
				links[name] = act
			end }
		end
		local now, tags = 0, {} :: { [any]: { [string]: boolean } }
		local world = { Gravity = LIGHT }
		world.GetServerTimeNow, world.GetChildren, world.ChildAdded = function()
			return now
		end, function()
			return {}
		end, signal("Map")
		local services = {
			CollectionService = { HasTag = function(_, body, tag)
				return tags[body] ~= nil and tags[body][tag] == true
			end, GetTagged = function()
				return {}
			end, GetInstanceAddedSignal = function(_, tag)
				return signal(tag)
			end },
			RunService = { PreRender = { Connect = function(_, act)
				frames[act] = true
				return { Disconnect = function()
					frames[act] = nil
				end }
			end } },
			ReplicatedStorage = { WaitForChild = function()
				return { WaitForChild = function()
					return Glide
				end }
			end },
		}
		local Motion = motion({ workspace = world, os = { clock = function()
			return now
		end }, game = { GetService = function(_, name)
			return services[name]
		end }, require = function(what)
			return what
		end })
		local let = 0
		Motion.Started = function()
			let += 1
		end
		Motion.Start()
		local function thing(at: CFrame, values: { [string]: any }): any
			local body = { CFrame = at, Anchored = true, here = true }
			tags[body] = {}
			function body.IsA()
				return true
			end
			function body.IsDescendantOf()
				return body.here
			end
			function body.GetAttribute(_, name)
				return values[name]
			end
			function body.GetAttributeChangedSignal()
				return signal("Attribute")
			end
			return body
		end
		local function play(seconds: number, each: ((number) -> ())?)
			for _ = 1, seconds * 60 do
				now += 1 / 60
				if each then
					each(now)
				end
				for act in table.clone(frames) do
					act(1 / 60)
				end
			end
		end
		assert(next(frames) == nil, "work before anything moves")
		for round = 1, 2 do -- the second contract is like the first
			-- a river, ten steps a second
			local body = thing(CF(0, 0, 0), {})
			local began, real, before, moved = now, CF(0, 0, 0), 0, 0
			tags[body][Glide.Moves] = true
			links[Glide.Moves](body)
			assert(Motion.On(body) and let == round * 3 - 2, "nobody else was told to let go")
			play(3, function()
				local step = math.floor((now - began) * 10 + 1e-6)
				if CF(step, 0, 0) ~= real then
					real = CF(step, 0, 0)
					body.CFrame = real -- what the server says
				end
				if now - began > 0.5 then
					moved += if body.CFrame.Position.X > before + 0.02 and body.CFrame.Position.X < before + 3 then 1 else 0
				end
				before = if body.CFrame == real then before else body.CFrame.Position.X
			end)
			tags[body][Glide.Moves] = nil
			play(1.5)
			assert(body.CFrame == real, `it ends at {body.CFrame.Position} and not at {real.Position}`)
			assert(moved > 100, `it moved in only {moved} frames`)
			assert(not Motion.On(body) and next(frames) == nil, "work for something at rest")
			-- a drop
			local goal = CF(5, 0.5, 0) * CFrame.Angles(0, 1, 0)
			local fallen = thing(goal, { Toss = now, TossTime = 0.6, TossFrom = V(4, 3, 0), TossTo = goal })
			links[Glide.Falls](fallen)
			assert(fallen.CFrame.Position == V(4, 3, 0), "one frame on the ground")
			play(0.3)
			assert(fallen.CFrame.Position.Y > 1 and fallen.CFrame.Position.Y < 5, "not in the air")
			play(1.5)
			assert(fallen.CFrame == goal and next(frames) == nil, "it does not lie where the server says")
			-- taken in the air, and one that somebody sees only later
			local caught = thing(goal, { Toss = now, TossTime = 0.6, TossFrom = V(4, 3, 0), TossTo = goal })
			links[Glide.Falls](caught)
			play(0.1)
			caught.here = false
			play(0.1)
			assert(not Motion.On(caught) and next(frames) == nil, "it is still looked at")
			local late = thing(goal, { Toss = now - 5, TossTime = 0.6, TossFrom = V(4, 3, 0), TossTo = goal })
			links[Glide.Falls](late)
			assert(late.CFrame == goal and next(frames) == nil, "it falls again for whoever comes late")
		end
	end)

	table.insert(log, `{passed} passed, {failed} failed`)
	return table.concat(log, "\n")
end
