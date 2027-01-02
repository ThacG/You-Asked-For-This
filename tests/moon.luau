-- The moon: its lands, footprints and the trail a monster follows, silence, meteors, the rover, the alien and the ball, and the server's
-- part of it with pretend players.
return function(run: any, server: any, Field: any, theatre: any): string
	local checks, failed = 0, {} :: { [string]: number }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass then
			failed[rule] = (failed[rule] or 0) + 1
		end
	end
	local function near(a: number, b: number, by: number?): boolean
		return math.abs(a - b) < (by or 0.01)
	end
	local here = theatre(true)
	local base = "src/run/server/"
	local Moon = here.load("src/run/shared/Moon.luau")
	local Vehicles = here.load("src/run/shared/Vehicles.luau")
	local Grid = here.load(base .. "Creatures/Grid.luau")
	local Stimuli = here.load(base .. "Creatures/Stimuli.luau")

	-- Lands -------------------------------------------------------------------------------------------------------
	local field = Field.of("Moon")
	local roomy, drives = 0, 0
	for seed = 1, 60 do
		local plan = field.plan(seed)
		local ground = plan.moon
		local count: { [string]: number } = {}
		for _, piece in plan.pieces do
			count[piece.kind] = (count[piece.kind] or 0) + 1
		end
		for _, kind in { "FreightRocket", "RadarDish", "MoonDrill", "LunarLander", "BlankFlag", "BaseDome", "GlassTunnel" } do
			check(`{kind} stands there`, (count[kind] or 0) >= 1)
		end
		check("two domes to be safe in", #plan.homes == 2)
		check("air in the domes, the office and the base", #ground.air >= 4)
		check("no air at the capsule's front", not Moon.within(ground.air, 0, 20))
		check("plates lead out", #ground.plates == 5 and Moon.within(ground.hard, 0, 20))
		check("a flag to aim for", ground.flag ~= nil)
		for _, home in plan.homes do
			check("air in every safe house", Moon.within(ground.air, home.x, home.z))
		end
		local floor = Grid.new(field, plan, 1)
		local function solid(x: number, z: number): boolean
			return x * x + z * z < Moon.Rover.yard ^ 2 or not Grid.open(floor, x, z)
		end
		local park = ground.park
		check("the rover starts clear", Moon.stuck(park.x, park.z, park.yaw, solid) == 0)
		local best = 0
		for _, steer in { -1, 0, 1 } do
			for _, gas in { 1, -1 } do
				local rover = Moon.rover(park.x, park.z, park.yaw)
				for _ = 1, 40 do
					Moon.drive(rover, 0.05, steer, gas, solid)
				end
				best = math.max(best, math.sqrt((rover.x - park.x) ^ 2 + (rover.z - park.z) ^ 2))
			end
		end
		drives += if best > 8 then 1 else 0
		roomy += if #plan.loot >= 20 then 1 else 0
	end
	check("the rover gets out of its garage", drives >= 57)
	check("enough to take", roomy == 60)

	-- Prints ------------------------------------------------------------------------------------------------------
	local prints = Moon.prints()
	check("the first step is only remembered", Moon.walk(prints, "a", 0, 40, 0) == nil and Moon.lying(prints) == 0)
	check("no print before five studs", Moon.walk(prints, "a", 0, 44.9, 0.1) == nil)
	check("one after five", Moon.walk(prints, "a", 0, 45, 0.2) ~= nil)
	check("sneaking waits for ten", Moon.walk(prints, "a", 0, 54, 0.3, true) == nil and Moon.walk(prints, "a", 0, 55, 0.4, true) ~= nil)
	check("none in the air or on a floor", Moon.walk(prints, "a", 0, 80, 0.5, false, true) == nil and Moon.lying(prints) == 2)
	Moon.fade(prints, 90.25)
	check("after ninety seconds they are gone", Moon.lying(prints) == 1)
	local many = Moon.prints()
	for i = 0, 300 do
		Moon.walk(many, "a", 0, i * 5, i)
	end
	check("never more than 240, the oldest goes first", Moon.lying(many) == 240 and many.slots[1].n == 241)
	check("the rover wipes its way", Moon.wipe(many, 0, 1000, 5) == 3 and Moon.lying(many) == 237)

	local trail = Moon.prints()
	for i = 0, 10 do
		Moon.walk(trail, "a", i * 5, 100, i)
	end
	local nose = Moon.nose()
	check("too far to smell", Moon.follow(trail, nose, 0, 160, 11) == nil)
	local x, z, to = 0.0, 108.0, nil :: any
	to = Moon.follow(trail, nose, x, z, 11)
	check("picks the youngest it can see", to ~= nil and to.x >= 10)
	local last, hops = 0, 0
	while to and hops < 30 do
		check("always towards the younger", to.n > last)
		last, x, z = to.n, to.x, to.z
		to = Moon.follow(trail, nose, x, z, 11)
		hops += 1
	end
	check("and ends at the newest", x == 50 and to == nil)
	check("not back again", Moon.follow(trail, nose, x, z, 11) == nil)
	local old = Moon.nose()
	check("a trail older than a minute is cold", Moon.follow(trail, old, 25, 100, 90) == nil)
	local jumped = Moon.prints()
	for _, at in { 0, 5, 10, 45, 50 } do
		Moon.walk(jumped, "a", at, 100, at / 10)
	end
	local lost = Moon.nose()
	local here_ = Moon.follow(jumped, lost, 5, 112, 6)
	check("on the trail", here_ ~= nil)
	lost = Moon.nose()
	lost.at = jumped.slots[2]
	check("a jump of more than thirty loses it", Moon.follow(jumped, lost, 10, 100, 6) == nil and lost.at == nil)
	local wide = Moon.nose() -- a print somewhere a wide body cannot reach: it goes on after a moment
	local first = Moon.follow(trail, wide, x + 7, z, 11)
	local later = first
	for i = 1, 20 do
		later = Moon.follow(trail, wide, x + 7, z, 11 + i / 10)
	end
	check("it does not stand at a print it cannot reach", first == nil or later == nil or later.n > first.n)
	local wiped = Moon.nose()
	wiped.at = trail.slots[3]
	Moon.wipe(trail, trail.slots[3].x, trail.slots[3].z, 1)
	local next_ = Moon.follow(trail, wiped, 10, 110, 11)
	check("a wiped print leads on to the next", next_ ~= nil and next_.n > 3)

	-- Silence -----------------------------------------------------------------------------------------------------
	local noises = Stimuli.new()
	noises.hush = function(nx: number, _: number): boolean
		return nx > 0
	end
	Stimuli.add(noises, 0, "Clatter", 10, 0, 500)
	check("outdoors nothing carries", #Stimuli.heard(noises, 10, 0, 0) == 0)
	Stimuli.add(noises, 0, "Clatter", -10, 0, 130)
	check("indoors it does", #Stimuli.heard(noises, -40, 0, 0) == 1)

	-- Meteors and hopping -------------------------------------------------------------------------------------------
	local function phase(since: number): string?
		local _, now = Moon.weather(since)
		return now
	end
	check("quiet at the start", phase(0) == nil and phase(70) == nil)
	check("five seconds of warning", phase(75.1) == "Warn" and phase(79.9) == "Warn")
	check("ten seconds of rocks", phase(80) == "Fall" and phase(89.9) == "Fall" and phase(90) == nil)
	check("and again", phase(155.5) == "Warn" and phase(161) == "Fall")
	check("a hit costs fifteen, never the last ten", Moon.cost(100) == 15 and Moon.cost(20) == 10 and Moon.cost(8) == 0)
	check("a bound is at most 12 long", Moon.bound(0) == 0 and near(Moon.bound(6), Moon.Hop) and near(Moon.bound(12), 0, 0.001))
	check("a jump goes about 25 far", math.abs(2 * math.sqrt(2 * Moon.Jump / Moon.Gravity) * 16 - 27) < 4)

	-- The rover ---------------------------------------------------------------------------------------------------
	local function free(): boolean
		return false
	end
	local rover = Moon.rover(0, 0, 0)
	for _ = 1, 60 do
		Moon.drive(rover, 0.05, 0, 1, free)
	end
	check("34 studs a second", near(rover.speed, 34) and rover.z > 60 and near(rover.x, 0))
	local turning = Moon.rover(0, 0, 0)
	for _ = 1, 20 do
		Moon.drive(turning, 0.05, 1, 1, free)
	end
	check("steering right goes to its right", turning.x > 1) -- right is +x for whoever looks along +z
	local still = Moon.rover(0, 0, 0)
	check("no turning on the spot", Moon.drive(still, 0.05, 1, 0, free) == "Still" and still.yaw == 0)
	local walled = Moon.rover(0, 0, 0)
	local done = "Drive"
	for _ = 1, 60 do
		local result = Moon.drive(walled, 0.05, 0, 1, function(_, wz)
			return wz > 30
		end)
		done = if result == "Bump" then "Bump" else done
	end
	check("it stops at stones", done == "Bump" and walled.z + Moon.Rover.long <= 30.01)
	-- A wall along z = 60, met at every angle, from both sides, ahead and in reverse
	for _, way in { 1, -1 } do
		for degrees = -70, 70, 10 do
			local function run(steer: number): (number, number, number)
				local one = Moon.rover(0, if way == 1 then 30 else 90, math.rad(degrees))
				local worst = 0
				for _ = 1, 150 do
					Moon.drive(one, 1 / 30, steer, way, function(_, z) return if way == 1 then z > 60 else z < 60 end)
					worst = math.max(worst, Moon.stuck(one.x, one.z, one.yaw, function(_, z) return if way == 1 then z > 60 else z < 60 end))
				end
				return math.abs(one.x), math.abs(one.speed), worst
			end
			local far, speed, worst = run(0)
			check(`a wall at {degrees} degrees, way {way}: {far} studs along it, {speed} fast, {worst} in it`, worst == 0 and (if degrees == 0 then speed < 1 else far > 30 and speed > 5))
			if degrees == 0 then
				local off, quick, deep = run(1)
				check(`steering gets it off a wall: {off}, {quick}`, off > 5 and quick > 5 and deep == 0)
			end
		end
	end
	check("driver input is checked", Vehicles.input(5) == 1 and Vehicles.input(-0.5) == -0.5 and Vehicles.input("1") == nil and Vehicles.input(0 / 0) == nil)
	local ax, az = Moon.aside(Moon.rover(0, 0, 0), 1, 2)
	check("people are pushed aside, not under", not Moon.under(Moon.rover(0, 0, 0), ax, az, 0.5))

	-- The alien and the ball ----------------------------------------------------------------------------------------
	local function watcher(id: number, wz: number, look: number): any
		return { id = id, x = 0, z = wz, lookX = 0, lookZ = look }
	end
	check("seen when looked at", Moon.watched(0, 20, { watcher(1, 0, 1) }) ~= nil and Moon.watched(0, 20, { watcher(1, 0, -1) }) == nil)
	local since = {}
	local friend = nil
	for _ = 1, 29 do
		friend = friend or Moon.trust(since, 0, 8, { watcher(1, 0, -1) }, 0.1)
	end
	check("not before three seconds", friend == nil)
	for _ = 1, 3 do
		friend = friend or Moon.trust(since, 0, 8, { watcher(1, 0, -1) }, 0.1)
	end
	check("a turned back earns its trust", friend == 1)
	Moon.trust(since, 0, 8, { watcher(2, 0, -1) }, 1)
	Moon.trust(since, 0, 8, { watcher(2, 0, 1) }, 0.1)
	check("looking round starts over", since[2] == nil)
	local bx, bz = Moon.hit(0, 100, 0, 90, function()
		return true
	end)
	check("the ball flies 120 away from the hitter", near(bx, 0) and near(bz, 220))
	local _, short = Moon.hit(0, 100, 0, 90, function(_, wz)
		return wz < 150
	end)
	check("and falls shorter if it must", short < 150 and short > 100)

	-- The server's part, with pretend players ------------------------------------------------------------------------
	local Places = here.load("src/run/shared/Places.luau")
	local Ledger = here.load(base .. "Ledger.luau")
	local V, CF = here.Vector3, here.CFrame
	local told, hurt, trips, airless, spawned = {}, {}, {}, nil :: any, {}
	local beasts = {} :: { any }
	local bumps = {} :: { any }
	local ledger = Ledger.load({ HandSlots = 4, Loot = { MoonHeavy = { heavy = true }, MoonCrystal = {} } }, {})
	local floor = {} :: { [number]: any }
	here.load(base .. "Body.luau")
	here.stand(base .. "Services/CapsuleService.luau", {
		Threshold = CF.new(0, 0, 0),
		Contains = function(at)
			return at.Z < 0
		end,
	})
	here.stand(base .. "Services/CreatureService.luau", {
		Hunters = function()
			return beasts
		end,
		Trip = function(x, z)
			table.insert(trips, { x = x, z = z })
			return true
		end,
		Airless = function(moon)
			airless = moon
		end,
	})
	here.stand(base .. "Services/SmashService.luau", {
		Watch = function() end,
		Bump = function(x, z, _, dx, dz)
			table.insert(bumps, { x = x, z = z, dx = dx, dz = dz })
		end,
	})
	local steer = here.make("RemoteEvent", "Steer")
	here.stand(base .. "Services/StateService.luau", {
		Steer = steer,
		Tell = function(_, why)
			table.insert(told, why)
		end,
	})
	here.stand(base .. "Services/StorageService.luau", {
		Lying = function()
			local list = {}
			for _, item in ledger.items do
				if item.place == "World" then
					table.insert(list, { id = item.id, position = floor[item.id], heavy = false })
				end
			end
			return list
		end,
		Ledger = function()
			return ledger
		end,
		Spawn = function(kind, value, at)
			table.insert(spawned, { kind = kind, value = value })
			local item = Ledger.add(ledger, kind, value)
			floor[item.id] = at.Position
		end,
		High = function()
			return 1
		end,
		Float = function(id, at)
			floor[id] = at + V.new(0, 0.5, 0)
		end,
	})
	here.stand(base .. "Maps/ShopDress.luau", { Has = function()
		return false
	end, Put = function() end })
	local plan = field.plan(7)
	local function place(at: any): any
		return CF.new(-at.X, at.Y, at.Z)
	end
	local folder = here.make("Folder", "ContractMap")
	local acts = here.load(base .. "MoonActs.luau")({
		toMap = function(position)
			return -position.X, position.Z
		end,
		everybody = function(why)
			table.insert(told, why)
		end,
		hit = function(player, damage)
			table.insert(hurt, damage)
			player.Character:FindFirstChildOfClass("Humanoid").Health -= damage
			return true
		end,
	})
	local act = acts.Prints
	local now: any = { row = Places.List.Moon, map = { plan = plan, folder = folder, place = place, layout = field }, spots = {}, random = Random.new(1), reward = 2, now = 0 }
	local function crew(id: number, cx: number, cz: number): any
		local player = here.join(id, `p{id}`, V.new(-cx, 3, cz))
		local root = player.Character:FindFirstChild("HumanoidRootPart")
		root.Size, root.AssemblyLinearVelocity = V.new(2, 2, 1), V.zero
		player.Character:FindFirstChildOfClass("Humanoid").HipHeight = 2
		return player
	end
	local function move(player: any, cx: number, cz: number, up: number?)
		player.Character:PivotTo(CF.new(-cx, 3 + (up or 0), cz))
	end
	local clock = 0
	local function pass(seconds: number)
		for _ = 1, math.floor(seconds * 10 + 0.5) do
			clock += 0.1
			here.now, now.now = clock, clock
			act.step(now, clock)
			for _ = 1, 3 do
				here.heartbeat:Fire(1 / 30)
			end
		end
	end
	local function count(holder: any): number
		local n = 0
		for i = 1, Moon.Max do
			n += if holder:GetAttribute(tostring(i)) then 1 else 0
		end
		return n
	end

	local outside = Grid.new(field, plan, 1)
	local function walkable(): (number, number) -- a straight stretch of 40 studs of open dust
		for cz = 60, 300, 6 do
			for cx = -150, 110, 6 do
				local good = true
				for i = 0, 40, 2 do
					good = good and Grid.open(outside, cx + i, cz) and not Moon.within(plan.moon.hard, cx + i, cz) and not Moon.within(plan.moon.air, cx + i, cz)
				end
				if good then
					return cx, cz
				end
			end
		end
		error("no open stretch")
	end
	local wx, wz = walkable()
	here.workspace.Gravity = 196.2
	for round = 1, 2 do
		act.load(now)
		now.opened = clock
		check("a rover waits", folder:FindFirstChild("Rover") ~= nil and airless ~= nil)
		local marks = folder:FindFirstChild("Prints")
		check("the round starts without prints", count(marks) == 0)
		local one = crew(round * 10, wx, wz)
		pass(0.2)
		check("gravity is a fifth, the jump 14", near(here.workspace.Gravity, Moon.Gravity) and one.Character:FindFirstChildOfClass("Humanoid").JumpHeight == 14)
		check("outdoors has no air", one:GetAttribute("Airless") == true)
		for i = 1, 8 do
			move(one, wx + i * 5, wz)
			pass(0.1)
		end
		check("walking leaves prints", count(marks) == 8)
		local before = count(marks)
		for i = 1, 4 do
			move(one, wx + 40 - i * 5, wz, 8)
			pass(0.1)
		end
		check("a jump leaves none", count(marks) == before)
		one:SetAttribute("LootSoft", true)
		for i = 1, 4 do
			move(one, wx + i * 5, wz)
			pass(0.1)
		end
		check("a sock over the boot leaves none", count(marks) == before)
		one:SetAttribute("LootSoft", nil)
		local mind = { x = wx, z = wz + 8 }
		check("a monster finds the trail", airless.track(mind) ~= nil)
		check("no noise carries out here", airless.hush(wx, wz))
		local home = plan.homes[1]
		check("in a dome it does", not airless.hush(home.x, home.z))
		move(one, home.x, home.z)
		pass(0.2)
		check("and there is air", one:GetAttribute("Airless") == nil)

		-- Heavy loot counts as light.
		local anvil = Ledger.add(ledger, "MoonHeavy", 90)
		anvil.place, anvil.owner, anvil.slot = "Hand", one.UserId, 1
		pass(0.1)
		check("heavy is light here", one:GetAttribute("Light") == true)
		anvil.place, anvil.owner, anvil.slot = "World", nil, nil
		floor[anvil.id] = V.new(0, 1, 50)
		pass(0.1)
		check("dropped, it starts high", one:GetAttribute("Light") == nil and floor[anvil.id].Y > 5)
		pass(Moon.Sinks + 0.2)
		check("and floats down to where it was", near(floor[anvil.id].Y, 1))
		anvil.place = "Van"

		-- The rover: two seats, only the driver steers.
		local body = folder:FindFirstChild("Rover"):FindFirstChild("Body")
		local prompt = body:FindFirstChild("Ride")
		local two, three = crew(round * 10 + 1, 0, 20), crew(round * 10 + 2, 0, 20)
		for _, player in { two, three, one } do
			player.Character:PivotTo(CF.new(body.Position.X, 3, body.Position.Z + 6))
			prompt.Triggered:Fire(player)
		end
		check("two seats", two:GetAttribute("Ride") == "RoverDrive" and three:GetAttribute("Ride") == "RoverSeat" and one:GetAttribute("Ride") == nil)
		move(one, wx, wz)
		local rover_ = folder:FindFirstChild("Rover") -- the pretend server moves a model, not its parts
		local start = rover_.Position
		local number = 0
		local function send(player: any, side: any, gas: any)
			number += 1
			steer.OnServerEvent:Fire(player, side, gas, number)
		end
		send(three, 0, 1)
		pass(0.5)
		check("a passenger does not drive", (rover_.Position - start).Magnitude < 0.1)
		send(two, "fast", 1)
		steer.OnServerEvent:Fire(two, 0, 1)
		pass(0.3)
		check("nonsense is ignored", (rover_.Position - start).Magnitude < 0.1)
		for _ = 1, 10 do
			send(two, 0, 1)
			pass(0.1)
		end
		local forth = (rover_.Position - start).Magnitude
		for _ = 1, 10 do
			send(two, 0, -1)
			pass(0.1)
		end
		check("the driver does", forth > 1 or (rover_.Position - start).Magnitude > 1)
		-- Whatever is light in front of the bumper gets knocked away, and nothing beside or behind it.
		local shoved = #bumps > 0
		for _, one_ in bumps do
			local dx, dz = one_.x + rover_.Position.X, one_.z - rover_.Position.Z
			shoved = shoved and near(one_.dx ^ 2 + one_.dz ^ 2, 1) and math.sqrt(dx * dx + dz * dz) < 60
		end
		check("it knocks light things aside", shoved)
		pass(3) -- it rolls out
		bumps = {}
		pass(1)
		check("but not when it stands", #bumps == 0)
		-- Something big stands between its wheels: it still gets away.
		beasts = { { hunter = "x", x = -rover_.Position.X, z = rover_.Position.Z, body = 6 } }
		start = rover_.Position
		for _ = 1, 10 do
			send(two, 0, if forth > 1 then 1 else -1)
			pass(0.1)
		end
		check("a big monster under it does not hold it", (rover_.Position - start).Magnitude > 4)
		beasts = {}
		steer.OnServerEvent:Fire(two, "Off")
		steer.OnServerEvent:Fire(three, "Off")
		check("they get off", two:GetAttribute("Ride") == nil and three:GetAttribute("Ride") == nil)

		-- Meteors.
		move(one, wx, wz)
		now.opened = clock - 76
		local heard = #told
		pass(1)
		check("warned five seconds before", folder:GetAttribute("Meteor") == "Warn" and #told > heard and table.find(told, "MeteorWarn") ~= nil)
		pass(9)
		local health = one.Character:FindFirstChildOfClass("Humanoid").Health
		check("rocks fall", folder:GetAttribute("Meteor") == "Fall" and #folder:FindFirstChild("Meteors"):GetChildren() > 0)
		pass(8)
		check("and stop", folder:GetAttribute("Meteor") == nil and #folder:FindFirstChild("Meteors"):GetChildren() == 0)
		check("never the last ten", one.Character:FindFirstChildOfClass("Humanoid").Health >= Moon.Spare and health <= 100)

		act.unload(now)
		check("cleaned up", folder:FindFirstChild("Rover") == nil and folder:FindFirstChild("Prints") == nil and folder:FindFirstChild("Meteors") == nil)
		check("gravity and jumps are back", here.workspace.Gravity == 196.2 and one.Character:FindFirstChildOfClass("Humanoid").JumpHeight == 7.2 and one:GetAttribute("Airless") == nil)
		for _, player in { one, two, three } do
			here.quit(player)
		end
	end
	check("somebody was hit at least once", #hurt >= 1)

	local lines = {}
	for rule, n in failed do
		table.insert(lines, `{rule} x{n}`)
	end
	table.sort(lines)
	return `{checks} checks, {#lines} failed` .. (if #lines > 0 then "\nFAILED: " .. table.concat(lines, " | ") else "")
end
