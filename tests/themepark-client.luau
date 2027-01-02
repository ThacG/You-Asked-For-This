--!strict
-- The theme park on a screen: the real map from the server, the real script of a client and no models, as somebody sees it who joins in the
-- middle. What is drawn has to be where the server says it is, signs have to be there for everybody, and nothing may be left when the map goes.
return function(_: any, Field: any, theatre: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and not table.find(failed, rule) then
			table.insert(failed, rule)
		end
	end
	local land = Field.of("ThemePark")
	for _, calm in { false, true } do
		local function say(rule: string): string
			return `{if calm then "reduced effects" else "all effects"}: {rule}`
		end
		local here = theatre(true)
		local base, client = "src/run/server/", "src/run/client/"
		local V, CF = here.Vector3, here.CFrame
		local Rides = here.load("src/run/shared/Rides.luau")
		here.stand(base .. "Maps/ShopDress.luau", { Has = function()
			return false
		end, Put = function() end })
		local RidesBuild = here.load(base .. "Maps/RidesBuild.luau")
		local Gadgets = here.load(base .. "Backrooms/Gadgets.luau")

		-- Stand-ins that keep count.
		local art = here.make("Folder", "Art", here.workspace)
		local sounds, bursts, fun, pushed = {} :: { [string]: number }, 0, 0, 0
		local none = function() end
		local Props: any = { has = function()
			return false
		end, burst = function()
			bursts += 1
		end, puffs = none }
		function Props.plain(size, color): any
			local part = here.make("Part", "Plain", art)
			part.Size, part.Color = size, color
			return part
		end
		function Props.make(_, scale, color): any
			return { pieces = { { part = Props.plain(V.one, color), at = CF.new() } }, scale = scale }
		end
		function Props.put(item, at)
			for _, piece in item.pieces do
				piece.part.CFrame = if at then at * piece.at else CF.new(0, -500, 0)
			end
		end
		function Props.drop(item)
			for _, piece in item.pieces do
				piece.part:Destroy()
			end
		end
		for name, value in {
			Fx = { Fall = function(edge)
				local foot = here.make("Part", "FallFoot", art)
				foot.CFrame, foot.Size = edge.CFrame, edge.Size
				here.make("ParticleEmitter", "Spray", foot)
				return foot
			end, Splash = none, Confetti = function()
				fun += 1
			end }, Props = Props,
			Sfx = { at = function(_, file)
				sounds[file] = (sounds[file] or 0) + 1
			end, play = none },
			Drift = { push = function(_, way, dt)
				pushed += way.Magnitude * dt
			end },
			Ui = { calm = function()
				return calm
			end, make = function(class, props, parent)
				local item = here.make(class, class, parent)
				for key, one in props do
					item[key] = one
				end
				return item
			end },
		} :: { [string]: any } do
			here.stand(`{if name == "Ui" then "src/lobby/client/" else client}{name}.luau`, value)
		end
		local shown = here.make("Folder", "Marks", here.workspace)
		here.stand(client .. "Controllers/FindController.luau", { Mark = function(kind, at)
			local part = here.make("Part", "Mark", shown)
			part.Position = at
			return { part = part, kind = kind, goal = at }
		end })
		local state = here.make("Configuration", "RunState", here.replicated)
		local remote = here.make("RemoteEvent", "Rides", state)
		local me = here.join(1, "me", V.new(0, 3, 60))
		here.players.LocalPlayer = me
		local camera = { CFrame = CF.new(0, 10, 100) }
		here.workspace.CurrentCamera = camera
		here.workspace.ChildRemoved = here.signal()
		local controller = here.load(client .. "Controllers/RideController.luau")
		controller.Start()

		for round = 1, 2 do
			local function now_(rule: string): string
				return say(`round {round}: {rule}`)
			end
			local plan = land.plan(round + 3)
			local park = plan.rides
			local folder = here.make("Folder", "ContractMap")
			folder:SetAttribute("Place", "ThemePark")
			local group = here.make("Folder", "Rides", folder)
			local zero = CF.new(5, 2, -3) * CF.Angles(0, 0.7, 0)
			local made = RidesBuild.build(group, zero, 0, plan, function(parent, name, size, cf, color, more)
				local part = here.make("Part", name, parent)
				part.Size, part.CFrame, part.Color = size, cf, color
				for key, value in more or {} do
					part[key] = value
				end
				return part
			end)
			for _, one in Gadgets.place("ThemePark", plan, land, plan.seed) do
				made.gadget(one)
			end
			here.tag(group)
			for _, item in folder:GetDescendants() do
				for _, tag in { "RideSeat", "RideArm", "RideQueue", "RideTins", "Vehicle" } do
					if item:HasTag(tag) then
						here.tag(item)
					end
				end
			end
			local function clock(): number
				return 1000 + here.now
			end
			local first = clock() - 9 -- the train has left four seconds ago
			group:SetAttribute("CoasterPower", first + 40)
			group:SetAttribute("CoasterStarts", first)
			group:SetAttribute("CoasterHome", 0)
			group:SetAttribute("CoasterCount", 2)
			camera.CFrame = zero * CF.new(-park.track.ring.x, 10, 190)
			folder.Parent = here.workspace
			here.workspace.ChildAdded:Fire(folder)
			local function pass(seconds: number, each: (() -> ())?)
				for _ = 1, math.round(seconds * 30) do
					here.run(1 / 30)
					if each then
						each()
					end
					here.services.RunService.Stepped:Fire(here.now, 1 / 30)
					here.services.RunService.PreRender:Fire(1 / 30)
				end
			end
			-- White water that runs down the slide, just over the water that the server has put there.
			local function sheets(): { any }
				local list = {}
				for _, part in art:GetChildren() do
					if part:FindFirstChildOfClass("Texture") then
						table.insert(list, part)
					end
				end
				return list
			end
			local function apart(a: any, b: any): number
				return (a.CFrame.Position - b.Position).Magnitude
			end
			pass(1.2)
			local bound = here.services.RunService.Bound.Rides
			check("rides move before the camera does", bound ~= nil and bound.at < here.Enum.RenderPriority.Camera.Value)
			check(now_("something is drawn"), #art:GetChildren() > 60)

			local falling = sheets()
			check(now_(`water falls on the slide: {#falling}`), #falling >= 3)
			for _, sheet in falling do
				check(now_("its front looks up and its top uphill"), -sheet.CFrame.ZVector.Y > 0.7 and sheet.CFrame.YVector.Y > 0 and sheet.CFrame.XVector:Cross(sheet.CFrame.YVector):Dot(sheet.CFrame.ZVector) > 0.99)
				local best = math.huge
				for _, water in group:GetDescendants() do
					if water.Name == "TroughWater" then
						best = math.min(best, (water.CFrame.Position - sheet.CFrame.Position).Magnitude)
					end
				end
				check(now_(`it lies on the water, {best}`), best > 0.14 and best < 0.3)
			end
			local offset = falling[1]:FindFirstChildOfClass("Texture").OffsetStudsV
			pass(0.2)
			check(now_("it runs, unless effects are reduced"), (falling[1]:FindFirstChildOfClass("Texture").OffsetStudsV ~= offset) == not calm)
			check(now_("far away there is no spray"), art:FindFirstChild("FallFoot").Spray.Enabled == ((art:FindFirstChild("FallFoot").Position - camera.CFrame.Position).Magnitude < 170))

			-- Everything that moves is where the server has it.
			local half, worst = park.track.long / 2, 0
			pass(20, function()
				here.services.RunService.PreRender:Fire(0)
				local far = Rides.coaster(clock() - first, 0, 2, half)
				for i, seat in made.train do
					worst = math.max(worst, apart(seat, Rides.carSeat(zero, park.track, far, i)))
				end
			end)
			check(now_(`seats of the train, {math.round(worst * 100) / 100}`), worst < 0.05)
			check(now_("it clatters up and rushes down"), (sounds.CoasterLift or 0) > 3 and (sounds.CoasterRush or 0) >= 1)
			group:SetAttribute("CoasterStarts", nil)
			group:SetAttribute("CoasterPower", nil)
			local wheel, started = Rides.find(park, "Wheel"), clock()
			group:SetAttribute("WheelFrom", 1)
			group:SetAttribute("WheelStarts", started)
			group:SetAttribute("WheelPower", started + 40)
			worst = 0
			pass(5, function()
				here.services.RunService.PreRender:Fire(0)
				for i, seat in made.cabins do
					worst = math.max(worst, apart(seat, Rides.cabinSeat(zero, wheel, Rides.angle(1, clock() - started, 0), i)))
				end
			end)
			check(now_(`seats of the wheel, {math.round(worst * 100) / 100}`), worst < 0.05)
			check(now_("lever and start are heard"), (sounds.RideLever or 0) >= 1 and (sounds.RideStart or 0) >= 1 and (sounds.RideMusic or 0) >= 1)
			group:SetAttribute("WheelStarts", nil)
			group:SetAttribute("WheelPower", nil)
			group:SetAttribute("WheelBroken", true)
			pass(0.2)
			check(now_("out of order is heard"), sounds.RideOutOfOrder == 1)

			-- Log, ghosts and cups.
			local flows = clock()
			group:SetAttribute("FlumeStarts", flows)
			group:SetAttribute("GhostStarts", flows)
			group:SetAttribute("CupsStarts", flows)
			worst = 0
			camera.CFrame = zero * CF.new(-Rides.find(park, "Ghost").x, 10, 230)
			pass(27, function()
				here.services.RunService.PreRender:Fire(0)
				local far = Rides.log(clock() - flows)
				worst = math.max(worst, apart(made.logs[2], Rides.logSeat(zero, park.flume, far, 2)), apart(made.ghosts[3], Rides.ghostSeat(zero, Rides.find(park, "Ghost"), clock() - flows, 3)))
			end)
			check(now_(`seats of the log and the ghost train, {math.round(worst * 100) / 100}`), worst < 0.05)
			check(now_("ghosts stand up and fold again"), (sounds.GhostHello or 0) >= 4 and (sounds.GhostFold or 0) >= 3)
			group:SetAttribute("SplashAt", clock())
			check(now_("a splash is heard"), sounds.FlumeSplash == 1)
			for _, name in { "FlumeStarts", "GhostStarts", "CupsStarts" } do
				group:SetAttribute(name, nil)
			end

			-- A throw, and everybody sees where it goes.
			local board = made.tins[1]
			camera.CFrame = board.CFrame * CF.new(0, 0, 20)
			board:SetAttribute("Hit", true)
			board:SetAttribute("By", 1)
			board:SetAttribute("Throws", 1)
			pass(0.5)
			check(now_("tins fall"), sounds.StallTins == 1 and sounds.StallThrow == 1)
			board:SetAttribute("Hit", false)
			board:SetAttribute("Throws", 2)
			pass(0.5)
			check(now_("or not"), sounds.StallMiss == 1)
			fun = 0
			board:SetAttribute("Wins", 1)
			check(now_("winning is heard, and seen unless effects are reduced"), sounds.StallWin == 1 and (fun > 0) == not calm)
			local before = #art:GetChildren()
			me:SetAttribute("PlushBear", true)
			pass(0.1)
			check(now_("a bear on the back"), #art:GetChildren() == before + 1)
			me:SetAttribute("PlushBear", nil)
			me:SetAttribute("Balloon", clock() + 90)
			pass(0.1)
			check(now_("or a balloon"), #art:GetChildren() == before + 1 and sounds.BalloonUp == 1)
			me:SetAttribute("Balloon", nil)
			pass(0.1)
			check(now_("and gone"), #art:GetChildren() == before)

			pushed = 0
			pass(0.5)
			check(now_("who is not dizzy walks straight"), pushed == 0)
			me:SetAttribute("Dizzy", clock() + 3)
			pass(4)
			check(now_(`who is dizzy does not: {math.round(pushed)}`), pushed > 5 and pushed < 16)
			me:SetAttribute("Dizzy", nil)

			made.bumpers[2]:SetAttribute("Hits", 1)
			check(now_("a bump is heard"), sounds.BumperHit == 1)
			for _, ribbons in made.queues do
				ribbons:SetAttribute("Torn", clock())
				ribbons:SetAttribute("Sighs", 1)
				break
			end
			check(now_("ribbons and sighs are heard"), sounds.QueueTear == 1 and sounds.QueueSigh == 1)
			group:SetAttribute("Rings", 1)
			group:SetAttribute("Won", clock())
			group:SetAttribute("Flashes", 1)
			group:SetAttribute("SulkAt", V.new(1, 2, 3))
			group:SetAttribute("Sulks", 1)
			pass(0.5)
			check(now_("bell, flash and bear"), sounds.BellRing == 1 and sounds.CoasterFlash == 1 and (sounds.BearSorry or 0) >= 1)

			remote.OnClientEvent:Fire("View", { V.new(1, 2, 3), V.new(4, 5, 6) }, V.new(7, 8, 9))
			check(now_("a mark for everybody who hunts and one for the target"), #shown:GetChildren() == 3)
			pass(0.5)
			remote.OnClientEvent:Fire("View", { V.new(1, 2, 3) }, nil)
			check(now_("marks go with what they mark"), #shown:GetChildren() == 1)
			remote.OnClientEvent:Fire("Nonsense", 5)
			pass(1.2)
			check(now_("and are gone soon after the last word"), #shown:GetChildren() == 0)

			remote.OnClientEvent:Fire("View", { V.new(1, 2, 3) }, nil)
			board:SetAttribute("Throws", 3) -- a ball is in the air when it ends
			folder.Parent = nil
			here.workspace.ChildRemoved:Fire(folder)
			check(now_(`nothing is left: {#art:GetChildren()}`), #art:GetChildren() == 0 and #shown:GetChildren() == 0)
			table.clear(sounds)
			pass(1)
			remote.OnClientEvent:Fire("View", { V.new(1, 2, 3) }, nil)
			check(now_("and nothing goes on"), next(sounds) == nil and #shown:GetChildren() == 0)
			check(table.concat(here.errors, "; "), #here.errors == 0)
		end
		local other = here.make("Folder", "ContractMap")
		other:SetAttribute("Place", "Forest")
		other.Parent = here.workspace
		here.workspace.ChildAdded:Fire(other)
		here.run(2)
		check(say("other places stay as they are"), #art:GetChildren() == 0 and #here.errors == 0)
	end
	return if #failed == 0 then `PASS themepark-client ({checks} checks)` else `{checks} checks, {#failed} failed. FAILED {table.concat(failed, "; ")}`
end
