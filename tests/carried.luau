--!strict
-- Whoever is carried, on their own screen: turtle, lift, cannon, tornado, the paw of a tiger. A frame goes like the real one: first what stands
-- before the camera in its order, then the camera looks, then the rest is drawn, and only then the words of the server arrive, a few times a
-- second and unevenly. So the camera has to see the body exactly where it is drawn, and neither of them may ever go backwards.
return function(theatre: any, Trip: any): string
	local passed, failed = 0, {} :: { string }
	local function check(rule: string, ok: any)
		passed += if ok then 1 else 0
		if not ok then
			table.insert(failed, rule)
		end
	end
	local client = "src/run/client/"
	local anything: any = {} -- stands in for everything that only draws and sounds
	setmetatable(anything, { __index = function()
		return anything
	end, __call = function()
		return anything
	end })

	-- One screen with the scripts it needs, and a camera that follows what it is told to.
	local function screen(names: { string }): any
		local here = theatre(true)
		local run, came, gone = here.services.RunService, {} :: { [string]: any }, {} :: { [string]: any }
		local function of(list: { [string]: any }): any
			return function(_, tag: string)
				list[tag] = list[tag] or here.signal()
				return list[tag]
			end
		end
		here.services.CollectionService.GetInstanceAddedSignal = of(came)
		here.services.CollectionService.GetInstanceRemovedSignal = of(gone)
		run.BindToRenderStep = function(self: any, name: string, at: any, act: any)
			self.Bound[name] = { at = at, act = act }
		end
		here.workspace.ChildRemoved = here.signal()
		here.services.UserInputService.JumpRequest = here.signal()
		setmetatable(here.services, { __index = function(): any
			return anything
		end })
		for _, name in { "Hardware", "Sticker", "Kit", "Fx", "Props", "Sfx", "State" } do
			here.stand(`{client}{name}.luau`, anything)
		end
		for _, name in { "Obey", "Ui" } do
			here.stand(`src/lobby/client/{name}.luau`, if name == "Ui" then { calm = function()
				return false
			end } else anything)
		end
		here.stand("src/common/client/Keys.luau", anything)
		here.stand(client .. "Poses.luau", { apply = function() end })
		here.stand("src/common/shared/Art.luau", { of = tostring, either = tostring })
		local me = here.join(1, "me", here.Vector3.new(0, 10, 0))
		here.players.LocalPlayer = me
		here.workspace.CurrentCamera = { CFrame = here.CFrame.new(0, 12, 0), FindFirstChildOfClass = function() end }
		for _, name in names do
			here.load(`{client}Controllers/{name}.luau`).Start()
		end
		local one = { here = here, me = me, body = me.Character.PrimaryPart, looked = {} :: { any }, drawn = {} :: { any } }
		function one.mark(part: any, tag: string, on: boolean?)
			if on == false then
				part:RemoveTag(tag)
				if gone[tag] then
					gone[tag]:Fire(part)
				end
			else
				here.tag(part, tag)
				if came[tag] then
					came[tag]:Fire(part)
				end
			end
		end
		function one.frame(what: any, words: (() -> ())?)
			local order = {}
			for _, bound in run.Bound do
				table.insert(order, bound)
			end
			table.sort(order, function(a, b)
				return a.at < b.at
			end)
			here.run(1 / 60)
			local camera, seen = here.Enum.RenderPriority.Camera.Value, false
			for _, bound in order do
				if bound.at > camera and not seen then
					seen = true
					table.insert(one.looked, what.CFrame)
				end
				bound.act(1 / 60)
			end
			if not seen then
				table.insert(one.looked, what.CFrame)
			end
			run.PreRender:Fire(1 / 60)
			table.insert(one.drawn, what.CFrame)
			if words then
				words()
			end
			run.Stepped:Fire(here.now, 1 / 60)
			run.Heartbeat:Fire(1 / 60)
		end
		-- The server speaks about every `gap` seconds, never quite on time.
		function one.ride(what: any, seconds: number, gap: number, words: (number) -> ())
			table.clear(one.looked)
			table.clear(one.drawn)
			local begun, nextAt, turn = here.now, here.now, 0
			while here.now - begun < seconds do
				one.frame(what, if here.now >= nextAt then function()
					turn += 1
					nextAt = here.now + gap * (if turn % 3 == 0 then 1.3 elseif turn % 3 == 1 then 0.85 else 0.85)
					words(here.now - begun)
				end else nil)
			end
		end
		return one
	end
	-- way: along this it only goes forward. pace: studs a second. early: frames that do not count yet, before the first words are there.
	local function judge(name: string, one: any, way: any, pace: number, early: number)
		local back, leap, apart = 0, 0, 0
		for i = early, #one.drawn do
			apart = math.max(apart, (one.drawn[i].Position - one.looked[i].Position).Magnitude)
			for _, list in { one.drawn, one.looked } do
				local step = (list[i].Position - list[i - 1].Position):Dot(way)
				back, leap = math.min(back, step), math.max(leap, step)
			end
		end
		check(`{name}: the camera looks where the body is drawn, {apart}`, apart < 1e-3)
		check(`{name}: never backwards, {back}`, back > -1e-3)
		check(`{name}: no leap, {leap}`, leap < pace / 60 * 2.2)
		check(`{name}: it does move, {leap}`, leap > pace / 60 * 0.5)
	end

	-- A way that is known from the start: the turtle, the basket of the volcano, the grip bar of the station, the ball of the gym.
	do
		local one = screen({ "GlideController" })
		local here, body = one.here, one.body
		local V, CF = here.Vector3, here.CFrame
		body.Anchored = true
		for round = 1, 2 do
			for _, high in { 0, 8 } do
				local from, to = CF.new(0, 10, 0), CF.new(60, 20, 0)
				local starts = here.workspace:GetServerTimeNow()
				Trip.start(body, from, to, starts, 3, high)
				one.mark(body, "Trip")
				one.ride(body, 2.9, 0.1, function(since)
					body.CFrame = Trip.at(from, to, since / 3, high)
				end)
				judge(`trip, round {round}, {high} high`, one, V.xAxis, 20, 3)
				Trip.stop(body)
				one.mark(body, "Trip", false)
				check("nothing of the trip is left on it", body:GetAttribute("Trip") == nil and body:GetAttribute("TripFrom") == nil)
				body.CFrame = CF.new(5, 3, 5)
				one.frame(body)
				check("and nobody holds it any more", one.drawn[#one.drawn].Position.X == 5)
			end
		end
		-- Somebody joins in the middle of it.
		local late = screen({})
		late.body.Anchored = true
		Trip.start(late.body, CF.new(0, 10, 0), CF.new(60, 10, 0), late.here.workspace:GetServerTimeNow() - 1.5, 3)
		late.here.tag(late.body, "Trip")
		late.here.load(client .. "Controllers/GlideController.luau").Start()
		late.frame(late.body)
		check("who joins later sees it where it is", math.abs(late.drawn[1].Position.X - 30) < 1)
		late.me:SetAttribute("LunchBy", 1)
		local stood = late.body.CFrame.Position
		late.frame(late.body)
		check("in a lunch break it stands still", late.body.CFrame.Position == stood)
	end

	-- Without a known way, such as somebody who lies on a belt.
	for _, gap in { 1 / 20, 1 / 15, 0.1 } do
		local one = screen({ "GlideController" })
		one.body.Anchored = true
		one.mark(one.body, "Glide")
		one.ride(one.body, 4, gap, function(since)
			one.body.CFrame = one.here.CFrame.new(since * 12, 3, 0)
		end)
		judge(string.format("glide, every %.2f s", gap), one, one.here.Vector3.xAxis, 12, 60)
		local last = one.here.CFrame.new(50, 3, 0)
		one.body.CFrame = last
		for _ = 1, 40 do
			one.frame(one.body)
		end
		check("and it ends where the server put it", (one.body.CFrame.Position - last.Position).Magnitude < 1e-4)
		one.body.CFrame = one.here.CFrame.new(51, 3, 0)
		one.frame(one.body)
		one.body.AssemblyRootPart = one.body
		one.body.Anchored = false -- on its own feet again
		one.frame(one.body)
		check("who gets up does so where the server says", math.abs(one.body.CFrame.Position.X - 51) < 1e-4)
		one.body.CFrame = one.here.CFrame.new(51.5, 3, 0)
		one.frame(one.body)
		check("and nobody holds their legs", one.body.CFrame.Position.X == 51.5)
	end

	-- The soap bubble is where its guest is.
	do
		local one = screen({ "GlideController" })
		local CF = one.here.CFrame
		local bubble = one.here.make("Part", "Bubble", one.here.workspace)
		bubble.Anchored, bubble.CFrame = true, CF.new(0, 3, 0)
		one.mark(bubble, "Glide")
		bubble:SetAttribute("Around", 1)
		one.body.CFrame = CF.new(7, 4, 2)
		one.frame(bubble)
		check("the bubble goes along with its guest", (bubble.CFrame.Position - one.body.CFrame.Position).Magnitude < 1e-4)
		bubble:SetAttribute("Around", 77) -- who has left
		one.frame(bubble)
		check("and stays where it is without one", bubble.CFrame.Position.X == 7)
	end

	-- In the paw of a tiger. There is another one of the same name further away.
	do
		local one = screen({ "GlideController", "BeastController" })
		local here = one.here
		local CF = here.CFrame
		local map = here.make("Folder", "ContractMap", here.workspace)
		local function tiger(z: number): any
			local model = here.make("Model", "Tiger", map)
			model:SetAttribute("Creature", "Tiger")
			local body = here.make("Part", "Body", model)
			body.Anchored, body.CFrame = true, CF.new(0, 3, z)
			return body
		end
		tiger(15)
		local body = tiger(0)
		one.mark(body, "Glide")
		one.body.Anchored, one.body.CFrame = true, CF.new(0, 4, -3.5)
		one.me:SetAttribute("Pawed", "Tiger")
		one.ride(one.body, 3, 0.1, function(since)
			body.CFrame = CF.new(since * 14, 3, 0)
			one.body.CFrame = body.CFrame * CF.new(0, 1, -3.5)
		end)
		judge("the paw", one, here.Vector3.xAxis, 14, 60)
		one.me:SetAttribute("Pawed", nil)
		one.body.CFrame = CF.new(0, 3, 0)
		one.frame(one.body)
		check("put down, nobody holds them", one.drawn[#one.drawn].Position.X == 0)
	end

	-- Out of the cannon of the circus. The server says it about ten times a second as well.
	do
		local one = screen({ "GlideController", "SightsController" })
		local here, me = one.here, one.me
		local V, CF = here.Vector3, here.CFrame
		one.body.Anchored = true
		me:SetAttribute("FlyFrom", V.new(0, 5, 0))
		me:SetAttribute("FlyTo", CF.new(90, 3, 0))
		me:SetAttribute("Flight", here.workspace:GetServerTimeNow())
		local lasts = here.load("src/run/shared/Places.luau").List.Circus.flight
		one.ride(one.body, lasts * 0.9, 0.1, function(since)
			one.body.CFrame = CF.new(since / lasts * 90, 5, 0)
		end)
		judge("the cannon", one, V.xAxis, 90 / lasts, 3)
	end

	-- A monster that runs: the picture goes as evenly as its body, and comes back to it when it has been held up.
	do
		local one = screen({ "GlideController" })
		local here = one.here
		local CF = here.CFrame
		for name, value in { GearFx = { Shown = {}, Tugs = {} }, Doubles = anything, Songs = anything, SnowCover = anything, Still = anything } :: { [string]: any } do
			here.stand(`{client}{name}.luau`, value)
		end
		for _, name in { "HandsController", "MoodController" } do
			here.stand(`{client}Controllers/{name}.luau`, anything)
		end
		here.stand(client .. "MonsterView.luau", { pose = function(_, goal, mode)
			return goal, mode, false
		end })
		local map = here.make("Folder", "ContractMap", here.workspace)
		map.ChildAdded, map.ChildRemoved = here.signal(), here.signal()
		local model = here.make("Model", "Cat", map)
		model:SetAttribute("Creature", "Cat")
		model:SetAttribute("Mode", "Run")
		local body = here.make("Part", "Body", model)
		body.Size, body.Anchored, body.CFrame = here.Vector3.new(2, 2, 2), true, CF.new(0, 3, 0)
		one.mark(body, "Glide")
		here.load(client .. "Controllers/CreatureController.luau").Start()
		local art = here.workspace:FindFirstChild("CreatureArt")
		one.frame(body)
		check("the cat is drawn", art and #art:GetChildren() > 0)
		local xs: { number } = {}
		for i = 1, 180 do
			one.frame(body, if i % 6 == 0 then function()
				body.CFrame = CF.new(i / 60 * 16, 3, 0)
			end else nil)
			local sum, all = 0, art:GetChildren()
			for _, piece in all do
				sum += piece.CFrame.Position.X
			end
			table.insert(xs, sum / #all)
		end
		local least, most = math.huge, 0
		for i = 61, 180 do
			least, most = math.min(least, xs[i] - xs[i - 1]), math.max(most, xs[i] - xs[i - 1])
		end
		check(`a monster runs evenly, {least} to {most}`, least > 16 / 60 * 0.8 and most < 16 / 60 * 1.25)
		check(`no errors: {here.errors[1]}`, #here.errors == 0)
	end

	-- What draws whoever it holds has its place before the camera. Who it holds and how is in the suites storm, huge-hands and gear-client.
	local all = #failed == 0
	return `{if all then "PASS " else ""}carried ({passed} checks){if all then "" else ": " .. table.concat(failed, "; ")}`
end
