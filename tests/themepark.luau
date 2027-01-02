--!strict
-- The theme park: its rules and words, then what the server does in a real park with pretend players, twice in a row: power for two rides,
-- all six rides, the low arch, the flash, queues, bears, stalls, the bell, both finds' part in it, cheats, leavers, things that break and the
-- clean-up. Its maps are in themepark-map, what a screen shows is in themepark-client.
return function(run: any, Field: any, theatre: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and not table.find(failed, rule) then
			table.insert(failed, rule)
		end
	end
	local here = theatre(true)
	local base = "src/run/server/"
	local V, CF = here.Vector3, here.CFrame
	local Rides = here.load("src/run/shared/Rides.luau")
	local Zoo = here.load("src/run/shared/Zoo.luau")
	local land = Field.of("ThemePark")

	-- The rules -------------------------------------------------------------------------------------------------------
	local half = Rides.round() / 2
	local track = { ring = Rides.ring(0, 1), first = 70, long = half * 2 }
	local top, fastest, last = 0, 0, nil :: any
	for t = 0, 40, 0.05 do
		local far, speed, on = Rides.coaster(t, 0, 2, half)
		local x, y, z = Rides.track(track, far)
		top, fastest = math.max(top, y), math.max(fastest, speed)
		if last then
			local step = math.sqrt((x - last.x) ^ 2 + (z - last.z) ^ 2)
			check(`the train never jumps: {t}`, step < 4 and math.abs(y - last.y) < 2.6)
		end
		check("it waits five seconds at both stations", (t % 20 < 5) == (speed == 0) or t % 20 < 5.2 or t > 39.9)
		check("one half after the other", on == (if t < 20 then 1 else 2) or t > 39.94)
		last = { x = x, y = y, z = z }
	end
	check(`high and fast, but not too fast: {math.round(top)} {math.round(fastest)}`, top > 34 and fastest > 30 and fastest < 70)
	local home = Rides.coaster(40, 0, 2, half)
	check("after both halves it is home", home == 0)
	check("after one half at the other station", Rides.coaster(20, 0, 1, half) == half and Rides.coaster(20, 1, 1, half) == 0)
	-- What is laid and stacked under it
	local posts, pieces = 0, math.ceil(track.long / 6)
	local function along(t: number): (number, number, number, number, number)
		return Rides.track(track, t)
	end
	for high = 13.5, 36, 0.25 do
		local count, tall = Rides.carry(high)
		local ends = (Rides.Carry.post + count * Rides.Carry.frame) * tall
		posts += 1
		check(`a post ends in the track, {high}`, ends > high - 3 and ends < high - 2.4)
		check(`and its boards stay boards, {high}: {tall}`, tall > 0.74 and tall < 1.3 and count <= 3)
	end
	for i = 1, pieces do
		local cf, long = Rides.laid(CF.new(), along, (i - 1) * track.long / pieces, i * track.long / pieces)
		local after, more = Rides.laid(CF.new(), along, i * track.long / pieces, (i + 1) * track.long / pieces)
		local gap = (cf * CF.new(0, 0, long / 2)):PointToObjectSpace((after * CF.new(0, 0, -more / 2)).Position) -- behind its end: no hole between them
		check(`the rails meet, {i}: {gap}`, gap.Z < 0.05 and gap.Z > -1.2 and math.abs(gap.X) < 0.4 and math.abs(gap.Y) < 0.25)
		local _, y = Rides.track(track, (i - 0.5) * track.long / pieces)
		check(`and wheels stay on them, {i}`, math.abs(cf.Position.Y - y) < 0.25)
	end
	local flume, at = { x = 150, side = 1 }, 0
	-- Where the track bends up or down its pieces are short, so that no gap opens between the beams below.
	local till, links = 0, 0
	for _, part in Rides.pieces(Rides.round()) do
		check("the track has no gap", math.abs(part[1] - till) < 1e-6 and part[2] > till)
		till = part[2]
		links += if part[2] - part[1] < 4 then 1 else 0
		local function slope(t: number): number
			return math.atan(Rides.rail(t + 0.5, Rides.round() / 2) - Rides.rail(t - 0.5, Rides.round() / 2))
		end
		check("no piece turns far from the next", math.abs(slope(part[2]) - slope(part[1])) < 0.24)
	end
	check(`the track goes all the way round, with some short pieces: {links}`, math.abs(till - Rides.round()) < 1e-6 and links >= 6 and links < 70)
	for _, part in Rides.trough() do
		check("the trough has no gap", part[1] == at and part[2] > at)
		local cf = Rides.laid(CF.new(), Rides.bed(flume), part[1], part[2])
		check(`the log stays in it, {at}`, math.abs(cf.Position.Y - Rides.high(Rides.Slope, (part[1] + part[2]) / 2) - 0.6) < 0.5)
		at = part[2]
	end
	check("the trough is as long as the way", at == Rides.Flume.long)
	check("rocks reach the trough", Rides.grows({ posts = {} }, { kind = "FlumeRock", x = 0, z = 120 }) > 1.1 and Rides.grows({ posts = {} }, { kind = "BulbLamp", x = 0, z = 0 }) == nil)
	for t = 0, Rides.tunnel(), 0.5 do
		local u, v, du, dv = Rides.haunt(t)
		check("the way of the ghost train has a direction", math.abs(du * du + dv * dv - 1) < 1e-6)
		if v < 24.9 and v > -8 then
			check(`it keeps to the rails of its models, {v}`, math.abs(math.abs(u) - 9.5) < 0.05)
		end
	end
	local Vehicles = here.load("src/run/shared/Vehicles.luau")
	local function coat(number: any, ...: string): string
		local there = { ... }
		return Vehicles.coat(Vehicles.List.Bumper, number, function(name)
			return table.find(there, name) ~= nil
		end)
	end
	check("a bumper car has a colour of its own", coat(4, "BumperCar", "BumperCar4") == "BumperCar4" and coat(3, "BumperCar", "BumperCar4") == "BumperCar" and coat(nil, "BumperCar") == "BumperCar")
	check("other vehicles have one look", Vehicles.coat(Vehicles.List.Rover, 2, function()
		return true
	end) == "MoonRover")
	check("the brake takes the next station", Rides.brake(3) == 0 and Rides.brake(8) == 1 and Rides.brake(19.9) == 1 and Rides.brake(22) == 1 and Rides.brake(30) == 2)
	for on = 1, 2 do
		local arch = Rides.rail((on - 1) * half + Rides.Arch[on], half)
		check("the arch hangs high over the ground", arch > 13)
		check("the camera stands on the way down", Rides.rail((on - 1) * half + Rides.Drop[on] - 8, half) > Rides.rail((on - 1) * half + Rides.Drop[on] + 8, half) + 2)
	end
	for cabin = 1, 8 do
		local around = Rides.cabin(0, cabin)
		local u, y = Rides.sways(around)
		check("cabins stay over the ground and on the wheel", y > 0.5 and y < 48 and math.abs(u) < 23.1)
	end
	check("the lowest cabin is the lowest", Rides.lowest(0) == 1 and select(2, Rides.sways(Rides.cabin(0.1, (Rides.lowest(0.1))))) < 2)
	local seconds = 0
	while Rides.waits(seconds) do
		seconds += 0.1
	end
	check(`a queue takes about twelve seconds: {seconds}`, seconds > 10 and seconds < 16)
	local u0, v0 = Rides.waits(0)
	for t = 0.1, seconds - 0.1, 0.1 do
		local u, v = Rides.waits(t)
		if u and v then
			check("whoever is polite never goes through a ribbon", not Rides.crosses(u0, v0, u, v))
			u0, v0 = u, v
		end
	end
	check("straight through tears one", Rides.crosses(0, 15, 0, 13) and not Rides.crosses(-6, 15, -6, 13) and Rides.crosses(-9, 7, -7, 7))
	local good, all_ = 0, 0
	for t = 0, 26, 0.01 do
		for number = 1, 3 do
			all_ += 1
			good += if Rides.hits(t, number) then 1 else 0
		end
	end
	check(`tins can be hit, but not by throwing blindly: {math.round(good / all_ * 100)} %`, good / all_ > 0.2 and good / all_ < 0.55)
	local parked = {}
	local hall = { x = 10, z = 20, outX = 1, outZ = 0 }
	for i = 1, 6 do
		parked[i] = Rides.parked(hall, i)
	end
	check("six cars have room", #Rides.crash(parked) == 0)
	local a, b = { x = 0, z = 0, yaw = 0, speed = 18, wheel = 0, stop = 0, sideX = 0, sideZ = 0 }, { x = 0, z = 6, yaw = math.pi, speed = 0, wheel = 0, stop = 0, sideX = 0, sideZ = 0 }
	local met = Rides.crash({ a, b })
	check("a hit pushes the other one away", #met == 1 and met[1].hard > 9 and b.sideZ > 5 and a.sideZ < -5)

	-- The words -------------------------------------------------------------------------------------------------------
	local Blanks = require(run.Blanks)
	for _, word in { "theme park", "amusement park", "fairground", "ferris wheel", "rollercoaster", "roller coaster" } do
		local row = Blanks.match("Place", Blanks.clean(word))
		check(`{word} means the theme park`, row == "ThemePark" or type(row) == "table" and row.id == "ThemePark")
	end

	-- The server's part -----------------------------------------------------------------------------------------------
	local Places, RunConfig = here.load("src/run/shared/Places.luau"), here.load("src/run/shared/RunConfig.luau")
	local RunText = here.load("src/run/shared/RunText.luau")
	local Ledger = here.load(base .. "Ledger.luau")
	local told, all = {} :: { any }, {} :: { string }
	local noises, beasts = {} :: { any }, {} :: { any }
	local dunked, stuck, tripped, called = {} :: any, {} :: any, {} :: { any }, {} :: any
	local ledger, floor, broken = nil :: any, {} :: { [number]: any }, {} :: { [number]: boolean }
	here.load(base .. "Body.luau")
	here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Contains = function(at)
		return at.Z < 0
	end })
	local function move(hunter: any, x: number, z: number)
		for _, beast in beasts do
			if beast.hunter == hunter then
				beast.x, beast.z = x, z
			end
		end
	end
	local creatures: any = {
		Hunters = function()
			local list = {}
			for i, beast in beasts do
				list[i] = table.clone(beast)
			end
			return list
		end,
		Carry = move,
		Dunk = function(hunter, x, z, seconds_)
			dunked[hunter] = { x = x, z = z, seconds = seconds_ }
			move(hunter, x, z)
		end,
		Stick = function(hunter, seconds_)
			stuck[hunter] = seconds_
		end,
		Call = function(hunter, x, z)
			called[hunter] = { x = x, z = z }
		end,
		Trip = function(x, z, radius, seconds_, source)
			local any = false
			for _, beast in beasts do
				if (beast.x - x) ^ 2 + (beast.z - z) ^ 2 < radius ^ 2 then
					any = true
					table.insert(tripped, { hunter = beast.hunter, source = source, seconds = seconds_ })
				end
			end
			return any
		end,
		Noise = function(kind, at, loud, by)
			table.insert(noises, { kind = kind, x = -at.X, z = at.Z, loud = loud, by = by })
		end,
	}
	here.stand(base .. "Services/CreatureService.luau", creatures)
	local finds: any = { Target = function()
		return V.new(1, 2, 3)
	end }
	here.stand(base .. "Services/FindService.luau", finds)
	here.stand(base .. "Services/SmashService.luau", { Broken = function()
		return broken
	end })
	local views = {} :: { any }
	local steering = here.make("RemoteEvent", "Steer")
	here.stand(base .. "Services/StateService.luau", {
		Steer = steering,
		Rides = { FireClient = function(_, player, what, hunters, target)
			table.insert(views, { to = player, what = what, hunters = hunters, target = target })
		end },
		Tell = function(player, why)
			check(`there is a text for {why}`, RunText[why] ~= nil or RunText.Notices and RunText.Notices[why] ~= nil)
			table.insert(told, { who = player, why = why })
		end,
	})
	here.stand("src/run/shared/LootArt.luau", { ready = function()
		return true
	end })
	local storage: any = {}
	function storage.Lying()
		local list = {}
		for _, item in ledger.items do
			if item.place == "World" and floor[item.id] and floor[item.id].Y > -400 then
				table.insert(list, { id = item.id, position = floor[item.id], heavy = RunConfig.Loot[item.kind].heavy == true })
			end
		end
		return list
	end
	function storage.Ledger()
		return ledger
	end
	function storage.Return(id, at)
		floor[id] = at
	end
	storage.Float = storage.Return
	function storage.Spawn(kind, value, at)
		local item = Ledger.add(ledger, kind, value)
		floor[item.id] = at.Position
		return item
	end
	function storage.Held(player)
		return Ledger.at(ledger, "Hand", player.UserId, 1)
	end
	function storage.Pick(player, slot)
		local item = Ledger.drop(ledger, player.UserId, slot)
		if item then
			floor[item.id] = V.new(0, -500, 0)
			return item.id, item.kind
		end
		return nil
	end
	here.stand(base .. "Services/StorageService.luau", storage)
	here.stand(base .. "Maps/ShopDress.luau", { Has = function()
		return false
	end, Put = function() end })
	local RidesBuild, Gadgets = here.load(base .. "Maps/RidesBuild.luau"), here.load(base .. "Backrooms/Gadgets.luau")
	local heavy, light = nil :: string?, nil :: string?
	for kind, row in RunConfig.Loot do
		if row.heavy and not row.place then
			heavy = heavy or kind
		elseif not row.heavy and not row.place and kind:sub(1, 4) ~= "Tool" and kind:sub(1, 6) ~= "Trophy" and kind ~= "Parcel" and kind ~= "Mug" and kind ~= "Cash" then
			light = light or kind
		end
	end

	local now: any, rested = nil, {} :: { [number]: number }
	local act = here.load(base .. "RideActs.luau")({
		toMap = function(position)
			return -position.X, position.Z
		end,
		everybody = function(why: string)
			table.insert(all, why)
			check(`there is a text for {why}`, RunText[why] ~= nil or RunText.Notices and RunText.Notices[why] ~= nil)
		end,
		rest = function(job, index, seconds_)
			job.spots[index].readyAt, rested[index] = job.now + seconds_, seconds_
		end,
	}).Rides
	local function root(player: any): any
		return player.Character:FindFirstChild("HumanoidRootPart")
	end
	local function legs(player: any): any
		return player.Character:FindFirstChildOfClass("Humanoid")
	end
	local function stands(player: any) -- as in Roblox, a jump destroys the weld of the seat
		local seat = legs(player).SeatPart
		if seat then
			seat:FindFirstChild("SeatWeld"):Destroy()
			legs(player).SeatPart = nil
		end
	end
	local function put(player: any, x: number, z: number, low: number?) -- low: how high their feet are
		stands(player)
		player.Character:PivotTo(CF.new(-x, (low or 0) + 3, z))
	end
	local function where(player: any): (number, number, number)
		local at = root(player).Position
		return -at.X, at.Z, at.Y - 3
	end
	local id, clock = 0, 0
	local function crew(x: number, z: number): any
		id += 1
		local player = here.join(id, `p{id}`, V.new(0, 3, 14))
		root(player).Size, root(player).AssemblyLinearVelocity = V.new(2, 2, 1), V.zero
		legs(player).HipHeight, legs(player).JumpHeight = 2, 7.2
		put(player, x, z)
		return player
	end
	local function heard(why: string, who: any?): boolean
		for _, one in told do
			if one.why == why and (not who or one.who == who) then
				return true
			end
		end
		return who == nil and table.find(all, why) ~= nil
	end
	local function forget()
		told, all = {}, {}
	end
	local function pass(seconds_: number, each: ((number) -> ())?)
		for _ = 1, math.floor(seconds_ * 10 + 0.5) do
			clock += 0.1
			here.now, now.now = clock, clock
			if each then
				each(0.1)
			end
			for _ = 1, 3 do
				here.heartbeat:Fire(1 / 30)
				for _, player in here.players:GetPlayers() do -- the weld of a seat takes its rider along
					local seat = legs(player).SeatPart
					if seat then
						root(player).CFrame = seat.CFrame * CF.new(0, 1.5, 0)
					end
				end
			end
			act.step(now, clock)
		end
	end

	for round = 1, 2 do
		local function say(rule: string): string
			return `round {round}: {rule}`
		end
		ledger = Ledger.new(RunConfig)
		beasts, noises, views, dunked, stuck, tripped, called = {}, {}, {}, {}, {}, {}, {}
		table.clear(floor)
		table.clear(broken)
		forget()
		local plan = land.plan(round * 11)
		local park = plan.rides
		local function place(at: any): any
			return CF.new(-at.X, at.Y, at.Z)
		end
		local function block(parent: any, name: string, size: any, cf: any, color: any, more: any): any
			local part = here.make("Part", name, parent)
			part.Size, part.CFrame, part.Color, part.CanCollide, part.Transparency = size, cf, color, true, 0
			for key, value in more or {} do
				part[key] = value
			end
			return part
		end
		local folder = here.make("Folder", "ContractMap", here.workspace)
		local made = RidesBuild.build(here.make("Folder", "Rides", folder), CF.new(0, 0, 0), 0, plan, block)
		now = { map = { plan = plan, layout = land, rides = made, folder = folder, place = place }, row = Places.List.ThemePark, spots = {}, gates = {}, random = Random.new(round), reward = 1, now = clock, seed = plan.seed }
		for i, one in Gadgets.place("ThemePark", plan, land, plan.seed) do
			now.spots[i] = { at = one, part = made.gadget(one), name = one.kind, readyAt = 0, prompt = here.make("ProximityPrompt", "Gadget") }
			now.spots[i].part.Position = now.spots[i].part.CFrame.Position
		end
		local prize = storage.Spawn("ThemeParkTreasure", 300, CF.new(-20, 0, 90))
		act.load(now)
		now.opened = clock
		local state = now.rides
		local foot = state.foot
		local function free(player: any): boolean -- on the ground, where somebody can walk away
			local x, z, low = where(player)
			return math.abs(low) < 1 and foot[math.round(z / 2) * 181 + math.round((x + 180) / 2) + 1] ~= nil and not Rides.off(park, x, z, 0.5)
		end
		local function lever(kind: string): (number, any)
			for i, spot in now.spots do
				if spot.at.ride and park.rides[spot.at.ride].kind == kind then
					return i, spot
				end
			end
			error("no lever")
		end
		local function pull(kind: string, player: any)
			local index = lever(kind)
			if now.now >= now.spots[index].readyAt then
				act.use(now, index, player)
			end
		end
		local function stand(player: any, kind: string, u: number, v: number, low: number?)
			local x, z = Rides.spot(Rides.find(park, kind), u, v)
			put(player, x, z, low)
		end
		local function board(player: any, hook: any) -- walks up to it and presses
			root(player).CFrame = hook.CFrame
			root(player).Position = hook.CFrame.Position
			hook:FindFirstChild("Hop").Triggered:Fire(player)
		end
		local function out(list: { any })
			for i, player in list do
				put(player, -6 + i * 3, 26)
			end
		end
		local one, two, three, four = crew(0, 26), crew(3, 26), crew(6, 26), crew(-3, 26)
		local team = { one, two, three, four }
		pass(0.3)
		check(say("the main prize is out of reach"), floor[prize.id].Y < -400 and state.prize == prize.id)
		check(say("seven levers, three stalls, one bell"), #now.spots == 11)
		check(say("an arrow back to the same plan for screens"), (function()
			local heardPlan = Rides.hear(function(name)
				return made.folder:GetAttribute(name)
			end)
			local x, y, z = Rides.track(heardPlan.track, 100)
			local x2, y2, z2 = Rides.track(park.track, 100)
			return x == x2 and y == y2 and z == z2 and heardPlan.rides[3].x == park.rides[3].x and heardPlan.stalls[2].prize == park.stalls[2].prize
		end)())

		-- Power
		board(one, made.cars[1])
		check(say("nothing runs without a lever"), heard("RideDark", one) and not one:GetAttribute("Ride"))
		pull("Cups", one)
		pass(1)
		pull("Bumpers", two)
		pass(1)
		check(say("two at once"), state.power.Cups and state.power.Bumpers and heard("RideOn"))
		forget()
		pass(1.2)
		pull("Bumpers", two)
		check(say("a second pull does nothing"), heard("RideBusy", two))
		pull("Ghost", three)
		check(say("the third takes the power of the oldest"), heard("RideOut") and not state.power.Cups and state.power.Bumpers and state.power.Ghost)
		local music = 0
		for _, noise in noises do
			music += if noise.loud == Rides.Music then 1 else 0
		end
		check(say("hunters hear the music"), music >= 2)
		pass(50)
		check(say("everything goes out by itself"), next(state.power) == nil and not state.starts.Ghost and not state.starts.Bumpers)

		-- The rollercoaster
		forget()
		out(team)
		for i = 1, 3 do
			local item = Ledger.add(ledger, light, 10)
			check("they hold something", Ledger.grab(ledger, item.id, team[i].UserId, 1))
			item.place, item.by, item.slot = "Hand", team[i].UserId, 1
		end
		pull("Coaster", one)
		for i, player in team do
			board(player, made.cars[(i + 1) // 2])
			check(say(`seat for player {i}`), player:GetAttribute("Ride") == "Coaster" and legs(player).SeatPart ~= nil)
		end
		check(say("everybody has a seat of their own"), legs(one).SeatPart ~= legs(two).SeatPart)
		one:SetAttribute("Gait", "Sneak")
		two:SetAttribute("Gait", "Walk")
		local fx, _, fz = Rides.track(park.track, Rides.Drop[1])
		table.insert(beasts, { x = fx + 8, z = fz - 8, body = 4, power = 2, charging = true, hunter = { name = "Dinosaur", scale = 1 } })
		local highest = 0
		pass(19, function()
			highest = math.max(highest, root(one).Position.Y)
		end)
		check(say(`up they go: {math.round(highest)}`), highest > 26)
		check(say("the flash blinds what hunts below"), #tripped > 0 and heard("RideFlash") and tripped[1].source == "Flash")
		check(say("who ducks keeps everything"), storage.Held(one) ~= nil and not heard("RideLost", one))
		check(say("who does not loses what they hold"), storage.Held(two) == nil and heard("RideLost", two))
		for _, item in storage.Lying() do
			local x, z = -item.position.X, item.position.Z
			check(say("what falls can be picked up"), foot[math.round(z / 2) * 181 + math.round((x + 180) / 2) + 1] ~= nil)
		end
		beasts = {}
		-- one jumps off in the middle
		pass(8)
		stands(three)
		pass(0.2)
		check(say("a jump gets off, onto the ground"), not three:GetAttribute("Ride") and free(three))
		pass(15)
		check(say("and everybody gets down where it ends"), not one:GetAttribute("Ride") and free(one) and free(two) and free(four) and not state.starts.Coaster and state.home == 0)
		-- cut short: it takes the next station
		out(team)
		pull("Coaster", one)
		board(one, made.cars[2])
		pass(8)
		pull("Wheel", two)
		pass(0.5)
		pull("Cups", two)
		pass(0.2)
		check(say("the power is gone and it still rides"), not state.power.Coaster and state.starts.Coaster and one:GetAttribute("Ride") == "Coaster")
		pass(13)
		check(say("it stops at the other station"), state.home == 1 and not state.starts.Coaster and free(one))
		for car, hook in made.cars do
			local x, _, z = Rides.track(park.track, half + (2 - car) * Rides.Coaster.apart)
			check(say("and stands there"), (hook.CFrame.Position - V.new(-x, hook.CFrame.Position.Y, z)).Magnitude < 3)
		end
		pass(45)

		-- The wheel
		out(team)
		forget()
		views = {}
		table.insert(beasts, { x = 50, z = 200, body = 4, power = 2, hunter = { name = "Dinosaur", scale = 1 } })
		pull("Wheel", one)
		pass(0.2)
		board(one, made.gondola)
		board(two, made.gondola)
		check(say("two in one cabin"), one:GetAttribute("Ride") == "Wheel" and two:GetAttribute("Ride") == "Wheel")
		board(three, made.gondola)
		check(say("a third waits for the next one"), not three:GetAttribute("Ride") and heard("RideFull", three))
		pass(5.5)
		board(three, made.gondola)
		check(say("and gets on then"), three:GetAttribute("Ride") == "Wheel")
		pass(14)
		check(say("from the top they see everybody"), heard("RideView", one) and #views > 2 and views[1].what == "View" and #views[1].hunters == 1)
		for _, view in views do
			check(say("only who is up there is told"), view.to ~= four)
		end
		pull("Wheel", four)
		check(say("a second pull holds it"), heard("RideHeld"))
		local y = root(one).Position.Y
		pass(15)
		check(say("and it stands"), math.abs(root(one).Position.Y - y) < 0.3)
		check(say("only once"), state.power.Wheel.held)
		pass(40)
		check(say("once round, and they get down by themselves"), free(one) and free(two) and free(three) and not one:GetAttribute("Ride"))
		pass(10)
		check(say("then it rests"), not state.starts.Wheel and not state.power.Wheel)
		beasts = {}

		-- The flume
		forget()
		local way = park.flume
		for i, player in team do
			put(player, way.x - way.side * 12, 270 + i * 3)
		end
		local cargo = {}
		for i = 1, 5 do
			cargo[i] = storage.Spawn(if i == 1 then heavy else light, 10, CF.new(-(way.x - way.side * 11), 0.3, 272 + i * 2))
		end
		four:SetAttribute("Carrying", "Chicken")
		pull("Flume", one)
		for _, player in team do
			board(player, made.log)
		end
		check(say("four in the log, one with full arms"), four:GetAttribute("Ride") == "Flume" and one:GetAttribute("Ride") == "Flume")
		pass(3)
		check(say("it waits for everybody"), math.abs(root(one).Position.Z - 276) < 6)
		pass(25.5)
		for i, player in team do
			local _, z = where(player)
			check(say(`player {i} is at the pool: {math.round(z)}`), z < 90)
		end
		check(say("with a splash"), heard("RideSplash", one) and made.folder:GetAttribute("SplashAt"))
		pass(6)
		for i, player in team do
			check(say(`player {i} goes ashore`), free(player) and not player:GetAttribute("Ride") and select(2, where(player)) < 110)
		end
		check(say("the floor there is slippery"), one:GetAttribute("Splashed") ~= nil)
		local came = 0
		for i, item in cargo do
			local at = floor[item.id]
			came += if at.Z < 110 and at.Y < 1 then 1 else 0
			local _ = i
		end
		check(say(`four things came along: {came}`), came == 4)
		four:SetAttribute("Carrying", nil)
		pass(14)
		check(say("and dry again"), one:GetAttribute("Splashed") == nil and not state.starts.Flume)

		-- Teacups
		forget()
		out(team)
		local cups = Rides.find(park, "Cups")
		pull("Cups", one)
		board(one, made.cups[1])
		board(two, made.cups[2])
		local curler = { name = "Dinosaur", scale = 1 }
		table.insert(beasts, { x = cups.x + 1, z = cups.z + 15, body = 4, power = 2, charging = true, hunter = curler })
		pass(1)
		check(say("a hunter walks in curls"), state.curls[curler] ~= nil)
		pass(8)
		check(say("for eight seconds"), state.curls[curler] == nil and state.steady[curler])
		stand(three, "Cups", 0, 14)
		pass(0.3)
		check(say("nobody walks straight there"), (three:GetAttribute("Dizzy") or 0) > here.workspace:GetServerTimeNow())
		out({ three })
		pass(32)
		check(say("the cups stop, and heads go on"), free(one) and free(two) and heard("RideDizzy", one) and not one:GetAttribute("Ride"))
		beasts = {}

		-- The ghost train
		forget()
		out(team)
		pull("Ghost", one)
		board(one, made.ghostCars[1])
		board(two, made.ghostCars[2])
		check(say("nothing finds them in there"), creatures.Overlooked(one) and not creatures.Overlooked(three))
		local before = #storage.Lying()
		pass(24)
		check(say("one of them is no cardboard"), heard("RideGhostGift") and #storage.Lying() == before + 1)
		pass(23)
		check(say("out again at the front"), free(one) and free(two) and #storage.Lying() == before + 1)

		-- Bumper cars
		forget()
		local hallAt = Rides.find(park, "Bumpers")
		out(team)
		pull("Bumpers", one)
		for i, player in team do
			board(player, made.bumpers[i].PrimaryPart)
			check(say(`car {i} has a driver`), made.bumpers[i]:GetAttribute("Driver") == player.UserId)
			local vehicle, drives = Vehicles.of(player:GetAttribute("Ride"))
			check(say(`the screen of player {i} gives them the wheel`), vehicle == "Bumper" and drives)
		end
		local victim = { name = "Dinosaur", scale = 1 }
		local hx, hz = Rides.spot(hallAt, state.cars[1].x * 0, 0)
		table.insert(beasts, { x = hx, z = hz, body = 4, power = 2, hunter = victim })
		local number, most = 0, 0
		pass(25, function()
			number += 1
			for i, player in team do
				steering.OnServerEvent:Fire(player, math.sin(clock * 1.3 + i), 1, number)
			end
			for _, car in state.cars do
				local u, v = Rides.locally(hallAt, car.x, car.z)
				check(say("cars stay on their floor"), math.abs(u) <= Rides.Bumpers.wide - Rides.Bumpers.body + 0.01 and math.abs(v) <= Rides.Bumpers.deep - Rides.Bumpers.body + 0.01)
				check(say("numbers stay numbers"), car.x == car.x and car.speed == car.speed and math.abs(car.sideX) < 80)
				most = math.max(most, math.abs(car.speed))
			end
		end)
		check(say(`they drive: {math.round(most)}`), most > 10 and most < 20)
		local hits = 0
		for _, model in made.bumpers do
			hits += model:GetAttribute("Hits") or 0
		end
		check(say(`and bump: {hits}`), hits > 3)
		check(say("a hunter flies"), dunked[victim] ~= nil)
		local speed = state.cars[1].speed
		steering.OnServerEvent:Fire(one, 0 / 0, 1e9, number + 1)
		steering.OnServerEvent:Fire(one, "x", {}, number + 2)
		check(say("nonsense is not steering"), state.drivers[1].ack == number and state.cars[1].speed == speed)
		steering.OnServerEvent:Fire(one, "Horn")
		steering.OnServerEvent:Fire(one, "Horn")
		check(say("one honk at a time"), made.bumpers[1]:GetAttribute("Horns") == 1)
		steering.OnServerEvent:Fire(one, "Off")
		check(say("and off"), not one:GetAttribute("Ride") and free(one) and made.bumpers[1]:GetAttribute("Driver") == nil)
		steering.OnServerEvent:Fire(one, 1, 1, number + 9)
		check(say("nobody steers from outside"), state.drivers[1] == nil)
		pass(16)
		check(say("when the power goes they get out"), free(two) and free(three) and not two:GetAttribute("Ride") and made.bumpers[2]:GetAttribute("Power") == nil)
		beasts = {}

		-- Queues
		forget()
		out(team)
		local first, line = nil :: any, 0
		for i, ride in park.rides do
			if ride.queue and ride.kind ~= "Wheel" and not first then
				first, line = ride, i
			end
		end
		local polite = { name = "Dinosaur", scale = 1 }
		local px, pz = Rides.spot(first, first.queue[1] - 5.8, first.queue[2] + 14)
		local guest = { x = px, z = pz, body = 4, power = 2, charging = true, hunter = polite }
		table.insert(beasts, guest)
		local took, far = 0, 0
		pass(20, function(dt)
			local lx, lz = guest.x, guest.z
			took += if state.line[polite] then dt else 0
			far = math.max(far, math.sqrt((guest.x - lx) ^ 2 + (guest.z - lz) ^ 2))
		end)
		check(say(`hunters wait in line: {math.round(took)} seconds`), took > 9 and took < 16)
		local _, v = Rides.locally(first, guest.x, guest.z)
		check(say("and come out at the ride"), v - first.queue[2] < 0.6)
		guest.x, guest.z = px, pz
		pass(1)
		check(say("but not twice in a row"), not state.line[polite])
		beasts = {}
		stand(one, first.kind, first.queue[1] - 12, first.queue[2] + 7)
		one:SetAttribute("Gait", "Sneak")
		local function walk(player: any, steps: number, pace: number, low: number?)
			for i = 0, steps do
				stand(player, first.kind, first.queue[1] - 12 + i * pace, first.queue[2] + 7, low)
				pass(0.1)
			end
		end
		walk(one, 28, 0.8)
		check(say("who sneaks ducks under"), not state.torn[line])
		one:SetAttribute("Gait", "Walk")
		walk(one, 15, 1.6, 4)
		check(say("who jumps goes over"), not state.torn[line])
		walk(one, 15, 1.6)
		check(say("who runs tears it"), state.torn[line] and heard("RideTorn", one) and #made.queues[line]:GetChildren() == 0)
		for i, ride in park.rides do
			if ride.queue and i ~= line then
				local gx, gz = Rides.spot(ride, ride.queue[1], ride.queue[2] + 7)
				beasts = { { x = gx, z = gz, body = 12, power = 5, charging = true, hunter = { name = "Dragon", scale = 3 } } }
				pass(0.2)
				check(say("somebody huge tears it"), state.torn[i])
				break
			end
		end

		-- The bear that measures
		beasts = {}
		forget()
		for i, ride in park.rides do
			if ride.bear then
				local tiny = { name = "Dinosaur", scale = 0.1 }
				local bx, bz = Rides.spot(ride, ride.bear[1], ride.bear[2] + 3)
				beasts = { { x = bx, z = bz, body = 1, power = 1, hunter = tiny } }
				pass(0.2)
				check(say("small hunters are offended"), stuck[tiny] == Rides.Sulk)
				stuck[tiny] = nil
				pass(1)
				check(say("once by every bear"), stuck[tiny] == nil)
				local _ = i
				break
			end
		end
		beasts = {}
		out(team)
		one.Character:ScaleTo(0.4)
		pull("Cups", two)
		board(one, made.cups[1])
		check(say("small people may not ride"), heard("RideSmall", one) and not one:GetAttribute("Ride"))
		one.Character:ScaleTo(1)
		pass(42)

		-- Stalls
		forget()
		local function good_(stall: number): boolean
			return Rides.hits(here.workspace:GetServerTimeNow(), stall)
		end
		for i, spot in now.spots do
			local stall = spot.at.stall
			if not stall then
				continue
			end
			local who = team[stall]
			root(who).CFrame = spot.part.CFrame
			local wins = 0
			for _ = 1, 400 do
				if clock >= spot.readyAt and good_(stall) then
					act.use(now, i, who)
				end
				pass(0.1)
				wins = made.tins[stall]:GetAttribute("Wins") or 0
				if wins == 1 and park.stalls[stall].prize == "Snack" and not who:GetAttribute("SnackSeen") then
					check(say("a snack makes quick"), who:GetAttribute("Snack"))
					who:SetAttribute("SnackSeen", true)
				end
			end
			check(say(`{park.stalls[stall].prize} twice and no more: {wins}`), wins == 2)
			act.use(now, i, who)
			check(say("sold out"), heard("RideEmpty", who))
			who:SetAttribute("SnackSeen", nil)
			local prizeKind = park.stalls[stall].prize
			if prizeKind == "Balloon" then
				check(say("a balloon lifts"), who:GetAttribute("Balloon") and legs(who).JumpHeight == Rides.Balloon.high)
				put(who, 0, 30, 14)
				pass(0.2)
				check(say("once"), not who:GetAttribute("Balloon") and legs(who).JumpHeight == 7.2)
			elseif prizeKind == "Bear" then
				check(say("a bear on the back"), who:GetAttribute("PlushBear"))
				put(who, 0, 60)
				local fan = { name = "Dinosaur", scale = 1 }
				beasts = { { x = 10, z = 60, body = 4, power = 2, charging = true, hunter = fan } }
				pass(1)
				check(say("hunters want the bear"), called[fan] and math.abs(called[fan].z - 60) < 1 and not who:GetAttribute("PlushBear") and heard("RideBearGone", who))
				pass(8)
				called[fan] = nil
				pass(1)
				check(say("for a while"), not called[fan])
				beasts = {}
			end
		end
		forget()
		-- blind throwing mostly fails, and a stranger does not get the third ball
		out(team)

		-- The bell
		local bellAt, bellSpot = 0, nil :: any
		for i, spot in now.spots do
			if spot.at.kind == "ParkBell" then
				bellAt, bellSpot = i, spot
			end
		end
		act.use(now, bellAt, one)
		check(say("nobody rings from far away"), not made.folder:GetAttribute("Rings"))
		for _, player in team do
			root(player).CFrame = bellSpot.part.CFrame
		end
		if round == 1 then
			act.use(now, bellAt, one)
			act.use(now, bellAt, one)
			pass(1)
			act.use(now, bellAt, two)
			act.use(now, bellAt, three)
			check(say("three of four are not everybody"), not state.won and heard("RideBell"))
			pass(2.5)
			act.use(now, bellAt, four)
			check(say("four seconds are too long"), not state.won)
			act.use(now, bellAt, one)
			act.use(now, bellAt, two)
			act.use(now, bellAt, three)
			check(say("everybody within three seconds"), state.won and heard("RidePrize"))
		else
			put(two, 0, -5) -- in the capsule
			put(three, 0, -5)
			put(four, 0, -5)
			while Rides.rings(here.workspace:GetServerTimeNow()) do
				pass(0.1)
			end
			act.use(now, bellAt, one)
			check(say("one alone has to wait for the light"), not state.won and heard("RideBellSolo", one))
			while not Rides.rings(here.workspace:GetServerTimeNow()) do
				pass(0.1)
			end
			act.use(now, bellAt, one)
			check(say("and then it rings"), state.won)
		end
		local at = floor[prize.id]
		check(say("the treasure lies there"), at.Y > -1 and foot[math.round(at.Z / 2) * 181 + math.round((-at.X + 180) / 2) + 1] ~= nil)
		out(team)

		-- Car thirteen
		forget()
		local hopOn = made.cars[4]:FindFirstChild("Hop")
		check(say("nobody gets into a car that is not there"), hopOn.Enabled == false)
		finds.Thirteen()
		pass(0.2)
		check(say("now it is"), hopOn.Enabled == true)
		pull("Coaster", one)
		board(one, made.cars[4])
		check(say("car thirteen has a seat"), one:GetAttribute("Ride") == "Coaster" and made.folder:GetAttribute("Thirteen"))
		pass(41)
		check(say("and company"), heard("ParkCompany", one) and free(one))

		-- Somebody leaves in the middle of it, and something breaks.
		forget()
		out(team)
		pull("Wheel", one)
		pull("Bumpers", one)
		board(three, made.gondola)
		board(two, made.bumpers[1].PrimaryPart)
		pass(6)
		here.quit(two)
		pass(0.3)
		check(say("the car of somebody who left is free"), made.bumpers[1]:GetAttribute("Driver") == nil and state.drivers[1] == nil)
		for i, thing in plan.things do
			if thing.kind == "BigWheel" then
				broken[i] = true
			elseif thing.kind == "CoasterPost" and not state.broken.Coaster then
				broken[i] = true
			end
		end
		pass(0.2)
		check(say("out of order for good"), state.broken.Wheel and state.broken.Coaster and heard("RideBroke") and free(three) and not three:GetAttribute("Ride"))
		act.use(now, (lever("Wheel")), one)
		check(say("the lever is dead"), heard("RideBroken", one) and not state.power.Wheel)

		-- The end, in the middle of a ride
		board(four, made.bumpers[3].PrimaryPart)
		pass(0.3)
		check(say("still riding"), four:GetAttribute("Ride") == "Bumpers")
		act.unload(now)
		check(say("nothing is left"), now.rides == nil and creatures.Overlooked == nil and finds.Thirteen == nil and not four:GetAttribute("Ride") and legs(four).SeatPart == nil)
		for _, player in here.players:GetPlayers() do
			for _, name in { "Ride", "Snack", "Balloon", "Dizzy", "PlushBear", "Splashed" } do
				check(say(`{name} is gone`), player:GetAttribute(name) == nil)
			end
		end
		local was = #noises
		for _ = 1, 30 do
			here.heartbeat:Fire(0.1)
		end
		check(say("and nothing goes on"), #noises == was)
		for _, player in here.players:GetPlayers() do
			here.quit(player)
		end
		folder:Destroy()
	end
	local _ = Zoo
	if #failed > 0 then
		error(`{checks} checks\n` .. table.concat(failed, "\n"), 0)
	end
	return `{checks} checks, all pass`
end
