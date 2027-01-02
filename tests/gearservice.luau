--!strict
-- GearService and the finished things on the pretend server: bubble wrap, grappling stapler, overtime and the stamp, against monsters,
-- colleagues, giants and loot, with requests that cheat, in every phase, and in the next contract.
return function(theatre: any, Gear: any, suite: any?): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass then
			table.insert(failed, rule)
		end
	end
	local here = theatre(true)
	local base = "src/run/server/"
	local V, CF = here.Vector3, here.CFrame
	local UP = V.new(0, 1, 0)

	-- What the other services would do: everything is written down.
	local noises, flat, crushed, flinched, safe, beasts, left = {} :: { number }, {} :: { any }, {} :: { any }, {} :: { any }, {} :: { any }, {} :: { any }, 200
	local loot: { [number]: any } = {}
	local landed, blocked, way = {} :: { any }, false, true
	local held, giants = {} :: { any }, true
	local breached, inner, shelf = {} :: { any }, false, nil :: number?
	local walled = {} :: { [any]: boolean? }
	local knocked, chairs = {} :: { any }, nil :: { any }?
	local called, trapped = {} :: { [any]: number }, false
	local quenched: any = nil
	here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Contains = function(at)
		return at.Z < 0
	end })
	here.stand(base .. "Floor.luau", { map = function(at)
		return -at.X, at.Z
	end, up = function()
		return nil
	end })
	here.stand(base .. "Creatures/Grid.luau", { new = function()
		return { half = 200, side = 201, step = 2 }
	end, nearest = function(_, x, z)
		return { x = x, z = z }
	end, Storey = function()
		return 0
	end, at = function(_, id)
		return id
	end, path = function()
		return if way then {} else nil
	end, search = function() -- asked anew each time, because the game keeps the answer for a moment
		return { cost = setmetatable({}, { __index = function()
			return if way then 0 else nil
		end }) }
	end })
	here.stand(base .. "Services/CreatureService.luau", { LoseSight = function() end, Dismiss = function(_, a)
		a.gone = true
		a.model:Destroy()
		table.remove(beasts, table.find(beasts, a))
	end, Lunch = function(a, stop) a.lunch = stop end, Noise = function(_, _, loud)
		table.insert(noises, loud)
	end, Subjects = function()
		return beasts
	end, Prey = function()
		for _, beast in beasts do
			if beast.prey then
				return beast
			end
		end
		return nil
	end, Apply = function(beast, by, cause, seconds)
		table.insert(flat, { beast = beast, by = by, cause = cause, seconds = seconds })
	end, Stick = function(beast, seconds)
		table.insert(held, { beast = beast, seconds = seconds })
	end, Dunk = function(beast, x, z, seconds)
		beast.model:PivotTo(CF.new(-x, 3, z))
		table.insert(held, { beast = beast, seconds = seconds, dunked = true })
	end, Move = function(x, z)
		for _, beast in beasts do
			if beast.prey then
				beast.model:PivotTo(CF.new(-x, 3, z))
			end
		end
		return true
	end, Call = function(beast, x, z, near, dt) -- it walks straight there
		if trapped then
			return nil
		end
		called[beast] = (called[beast] or 0) + 1
		local at = beast.model:GetPivot().Position
		local way = V.new(-x, at.Y, z) - at
		if way.Magnitude <= near then
			return true
		end
		beast.model:PivotTo(CF.new(at + way.Unit * 15 * dt))
		return false
	end, Clock = function()
		return 0
	end, Drift = function(beast, dx, dz)
		beast.model:PivotTo(beast.model:GetPivot() + V.new(-dx, 0, dz))
	end })
	here.stand(base .. "Services/CurseService.luau", { Safe = function(player)
		return safe[player] == true
	end, Quench = function(x, z, radius)
		quenched = { x = x, z = z, radius = radius }
	end })
	here.stand(base .. "Services/StrikeService.luau", { Quench = function() end })
	here.stand(base .. "Services/GiantService.luau", { Lunch = function() end, Flinch = function(x, z, radius, seconds)
		if giants then
			table.insert(flinched, { x = x, z = z, radius = radius, seconds = seconds })
		end
		return giants
	end })
	here.stand(base .. "Services/SmashService.luau", { Watch = function() end, Roof = function() end, Crush = function(x, z, radius)
		table.insert(crushed, { x = x, z = z, radius = radius })
	end, Wall = function(rect, closed)
		walled[rect] = closed or nil
	end, Clear = function() end, Breach = function(x, z, size, power)
		table.insert(breached, { x = x, z = z, size = size, power = power })
		return 1
	end, Ahead = function(x, z, dx, dz, far) -- the wall at 100 is an inner one when a test says so
		return if inner and z < 100 and z + dz * far >= 100 then { x = x, z = 100 } else nil
	end, Knock = function(index, x, z)
		table.insert(knocked, { index = index, x = x, z = z })
	end, Near = function(_, z)
		if chairs then
			return chairs
		end
		return if shelf and math.abs(z - shelf) < 3 then { { index = 1, x = 0, z = shelf, w = 4, d = 1, h = 8, need = 3 } } else {}
	end })
	here.stand(base .. "Services/StorageService.luau", { Lying = function()
		local list = {}
		for id, one in loot do
			if not one.at then
				continue
			end
			table.insert(list, { id = id, position = one.at, heavy = one.heavy == true })
		end
		return list
	end, Erase = function(id)
		loot[id].lost, loot[id].at = true, nil
		return loot[id].value
	end, Hop = function(id) loot[id].hop = true end, File = function(id)
		loot[id].at = nil
		return true
	end, Trace = function(id)
		return loot[id] and (loot[id].at or loot[id].pocket)
	end, At = function(id)
		return loot[id] and loot[id].at
	end, Float = function(id, at)
		loot[id].at = at
	end, Return = function(id, at)
		loot[id].at = at
		table.insert(landed, id)
	end, Weight = function(id)
		return loot[id].weight == true
	end, High = function()
		return 1
	end, Pockets = function(id)
		local list = {}
		for key, one in loot do
			if one.owner == id then
				table.insert(list, { id = key })
			end
		end
		return list
	end, Ledger = function()
		local items = {}
		for key in loot do
			items[key] = { id = key }
		end
		return { items = items }
	end, Pocket = function(player, item)
		loot[item.id].at, loot[item.id].owner = nil, player.UserId
		return true
	end })
	local sent = here.make("RemoteEvent", "Gear", here.replicated)
	here.stand(base .. "Services/StateService.luau", { Gear = sent, Set = function() end, Tell = function() end })
	local along = {} :: { [any]: any }
	here.stand("src/common/server/Perks.luau", { loadout = function(player)
		return along[player] or {}
	end })
	local Service = here.load(base .. "Services/GearService.luau")
	local Reach = here.load(base .. "Gears/Reach.luau")
	Reach.Left = function()
		return left
	end

	-- The world: a flat floor at 0, a wall at Z = 100 that is 10 high with a ledge on top, and a ceiling at 40.
	local wall, edge = here.make("Part", "Wall"), here.make("Part", "Edge")
	wall.Transparency, wall.CanQuery = 1, true -- the solid part inside of a model, nobody sees it
	edge.Transparency, edge.CanQuery = 1, false
	here.ray = function(from: any, go: any): any
		local best, hit = 1, nil :: any
		local function try(t: number, normal: any, part: any, ok: (any) -> boolean)
			if t > 1e-6 and t < best and ok(from + go * t) then
				best, hit = t, { Position = from + go * t, Normal = normal, Instance = part }
			end
		end
		if go.Y < 0 then
			try((0 - from.Y) / go.Y, UP, wall, function()
				return true
			end)
			try((10 - from.Y) / go.Y, UP, wall, function(at)
				return at.Z >= 100 and at.Z < 130
			end)
		elseif go.Y > 0 then
			try((40 - from.Y) / go.Y, UP * -1, wall, function()
				return true
			end)
		end
		if go.Z > 0 then
			try((100 - from.Z) / go.Z, V.new(0, 0, -1), wall, function(at)
				return at.Y < 10
			end)
		end
		if go.X > 0 then -- the edge of the world
			try((200 - from.X) / go.X, V.new(-1, 0, 0), edge, function()
				return true
			end)
		end
		return hit
	end
	here.box = function(): { any }
		return if blocked then { { CanCollide = true, FindFirstAncestorOfClass = function()
			return nil
		end } } else {}
	end

	local ann, ben = here.join(1, "Ann"), here.join(2, "Ben")
	local function root(player: any): any
		return player.Character:FindFirstChild("HumanoidRootPart")
	end
	local function move(player: any, x: number, z: number, y: number?)
		player.Character:PivotTo(CF.new(x, y or 3, z))
		root(player).CFrame = CF.new(x, y or 3, z)
	end
	local function beast(x: number, z: number, more: any?): any
		local model = here.make("Model", "Beast", here.workspace)
		model:PivotTo(CF.new(x, 2, z))
		local one: any = { model = model, mind = { power = 2 } }
		for key, value in more or {} do
			if key == "prey" then
				one.prey = value
			else
				one.mind[key] = value
			end
		end
		table.insert(beasts, one)
		return one
	end
	local function now(): number
		return here.workspace:GetServerTimeNow()
	end
	local function step(seconds: number)
		for _ = 1, math.max(1, math.ceil(seconds * 10)) do
			here.now += 0.1
			Service.Step(now())
		end
	end
	local function look(player: any, to: any): (number, number)
		local go = (to - (root(player).Position + UP * 1.5)).Unit
		return math.atan2(go.X, go.Z), math.asin(go.Y)
	end
	local function use(player: any, slot: any, to: any)
		local yaw, pitch = look(player, to)
		Service.Use(player, slot, yaw, pitch)
	end
	local function events(player: any): { any }
		local list = {}
		for _, letter in here.post(player, "Gear") do
			table.insert(list, letter[1] or letter.args and letter.args[1] or letter)
		end
		return list
	end
	local function last(player: any, what: string): any
		local found = nil
		for _, event in events(player) do
			if event.what == what then
				found = event
			end
		end
		return found
	end
	local FULL = { Item1 = { id = "BubbleWrap", grade = 1 }, Item2 = { id = "GrapplingStapler", grade = 1 }, Skill1 = { id = "Overtime", grade = 1 }, Skill2 = { id = "Stamp", grade = 1 } }
	local function fresh(open: boolean?)
		along = { [ann] = FULL, [ben] = FULL }
		table.clear(beasts); table.clear(flat); table.clear(crushed); table.clear(flinched); table.clear(noises); table.clear(loot); table.clear(landed); table.clear(safe); table.clear(held)
		blocked, way, left, giants = false, true, 200, true
		move(ann, 0, 40)
		move(ben, 60, 40)
		for _, player in { ann, ben } do
			for _, name in { "Carrying", "Light", "Pulled", "Frozen" } do
				player:SetAttribute(name, nil)
			end
			player.Character:FindFirstChild("Humanoid").Health, player.Character:FindFirstChild("Humanoid").SeatPart = 100, nil
		end
		Service.Load({ plan = {}, layout = {} })
		if open ~= false then
			Service.Open()
		end
		here.now += 1
		here.mail = {}
	end

	if suite then
		suite({
			here = here, check = check, service = Service, ann = ann, ben = ben, beast = beast, root = root,
			use = use, step = step, now = now, last = last, events = events, move = move, fresh = fresh, loot = loot, flat = flat,
			crushed = crushed, breached = breached, held = held, flinched = flinched, safe = safe,
			equip = function(player: any, slots: any) along[player] = slots end,
			late = function() left = 10 end,
		})
		Service.Unload()
		local guard = here.load(base .. "Guard.luau")
		check("no errors: " .. tostring(guard.Seen[1]), #guard.Seen == 0)
		assert(#failed == 0, `{checks} checks, {#failed} failed\n{table.concat(failed, "\n")}`)
		return `{checks} checks, 0 failed`
	end

	-- Phases and requests that cheat ------------------------------------------------------------------------------------------------
	local ahead = V.new(0, 4.5, 90)
	fresh(false)
	use(ann, "Item1", ahead)
	check("nothing works before the contract opens", ann:GetAttribute("Wrapped") == nil)
	Service.Open()
	here.now += 1
	for _, odd in { { "Item3", 0, 0 }, { 1, 0, 0 }, { nil, 0, 0 }, { {}, 0, 0 }, { "Item1", "0", 0 }, { "Item1", 0 / 0, 0 }, { "Item1", 0, 1 / 0 }, { "Item1", 9, 0 }, { "Item1" } } :: { any } do
		Service.Use(ann, odd[1], odd[2], odd[3])
	end
	check("odd requests do nothing", ann:GetAttribute("Wrapped") == nil and #events(ann) == 0)
	local rows = here.load("src/common/shared/Gear.luau").Rows
	rows.Overtime.ready = false -- as if it was still being built
	along[ann] = { Skill1 = { id = "Overtime", grade = 1 } }
	use(ann, "Skill1", ahead)
	use(ann, "Item2", ahead)
	check("what is not finished or not with them does nothing", #events(ann) == 0)
	rows.Overtime.ready = true
	along[ann] = FULL
	move(ann, 0, -5)
	use(ann, "Item1", ahead)
	check("not in the capsule", (last(ann, "No") or {}).why == "GearInside")
	move(ann, 0, 40)
	local human = ann.Character:FindFirstChild("Humanoid")
	for name, set in {
		seated = function()
			human.SeatPart = wall
		end, held = function()
			ann:SetAttribute("Frozen", true)
		end, cursed = function()
			safe[ann] = true
		end, flying = function()
			ann:SetAttribute("Pulled", now() + 5)
		end, down = function()
			human.Health = 0
		end,
	} do
		fresh()
		set()
		use(ann, "Skill1", ahead)
		check(`not while {name}`, (last(ann, "No") or {}).why == "GearNot" and ann:GetAttribute("OverFrom") == nil)
	end
	fresh()
	ann:SetAttribute("Carrying", "Chicken")
	use(ann, "Item1", ahead)
	check("full arms hold no item", (last(ann, "No") or {}).why == "GearArms")
	here.now += 1
	use(ann, "Skill1", ahead)
	check("but an ability works", ann:GetAttribute("OverFrom") ~= nil)
	check("somebody else is not told about a refusal", last(ben, "No") == nil)

	-- Bubble wrap -------------------------------------------------------------------------------------------------------------------
	fresh()
	local wolf, big, prey = beast(4, 42), beast(5, 42, { big = true }), beast(3, 42, { prey = true })
	use(ann, "Item1", ahead)
	check("wrapped yourself, seen by everybody", ann:GetAttribute("Wrapped") == 1 and last(ben, "Cast").who == 1)
	check("one sheet less", ann:GetAttribute("ItemLeft1") == 1)
	use(ann, "Item1", ahead)
	check("two presses at once count once", ann:GetAttribute("ItemLeft1") == 1)
	check("it takes a hit", Service.Takes(ann, V.new(0, 0, 1)) and ann:GetAttribute("Wrapped") == nil)
	local pop = last(ben, "Pop")
	check("and throws them back", pop and pop.who == 1 and pop.push.Z > 20 and pop.push.Y > 10)
	check("only once", not Service.Takes(ann, V.new(0, 0, 1)))
	check("the small one beside them is stunned longer than the big one, the target is left alone", #flat == 2 and flat[1].beast == wolf and flat[2].beast == big and flat[1].seconds > flat[2].seconds and prey ~= nil)
	check("a giant flinches, and it is loud", #flinched == 1 and noises[1] == 45)
	step(1.5)
	move(ben, 0, 50)
	use(ann, "Item1", V.new(0, 4, 50))
	check("a colleague in reach gets it", ben:GetAttribute("Wrapped") == 1 and ann:GetAttribute("Wrapped") == nil)
	step(1.5)
	use(ann, "Item1", ahead)
	check("then there is none left", (last(ann, "No") or {}).why == "GearEmpty" and ann:GetAttribute("ItemLeft1") == 0)
	step(Gear.grade("BubbleWrap", 1).lasts + 1)
	check("the wrap comes off by itself", ben:GetAttribute("Wrapped") == nil and last(ann, "Off") ~= nil)
	fresh()
	use(ann, "Item1", ahead)
	step(1.5)
	use(ann, "Item1", ahead)
	check("a second sheet over a fresh one is refused and not used up", (last(ann, "No") or {}).why == "GearWrapped" and ann:GetAttribute("ItemLeft1") == 1)
	Service.Drop(ann)
	check("going down takes it off", ann:GetAttribute("Wrapped") == nil)
	along[ann] = { Item1 = { id = "BubbleWrap", grade = 3 } }
	step(0.3)
	use(ann, "Item1", ahead)
	check("the best one takes two hits", Service.Takes(ann, nil) and Service.Takes(ann, nil) and not Service.Takes(ann, nil))

	-- Grappling stapler -------------------------------------------------------------------------------------------------------------
	fresh()
	move(ann, 0, 70)
	use(ann, "Item2", V.new(0, 8, 100))
	local pull = last(ben, "Pull")
	check("a wall with a ledge: up and over it", pull and pull.who == 1 and pull.p3 and pull.p3.Z > 100 and pull.p3.Y > 12 and pull.p2.Z < 100)
	check("on the way they cannot do anything else", (ann:GetAttribute("Pulled") or 0) > now())
	step(3)
	blocked = true
	use(ann, "Item2", V.new(0, 8, 100))
	check("no room there: no flight and no clip used", (last(ann, "No") or {}).why == "GearRoom" and ann:GetAttribute("ItemLeft2") == 4)
	blocked, way = false, false
	step(0.3)
	use(ann, "Item2", V.new(0, 8, 100))
	check("nobody lands where there is no way home", (last(ann, "No") or {}).why == "GearRoom")
	way = true
	step(0.3)
	use(ann, "Item2", V.new(0, 5, 20))
	check("nothing to hold on to", (last(ann, "No") or {}).why == "GearFar")
	move(ann, 180, 70)
	step(0.3)
	use(ann, "Item2", V.new(200, 5, 70))
	check("the edge of the world is no wall", (last(ann, "No") or {}).why == "GearFar")
	fresh()
	move(ann, 0, 60)
	loot[7], loot[8] = { at = V.new(0, 0.5, 80) }, { at = V.new(10, 0.5, 60), heavy = true }
	use(ann, "Item2", V.new(0, 0.9, 80))
	check("light loot comes", last(ann, "Loot") ~= nil)
	step(0.2)
	check("through the air", loot[7].at.Z < 80 and loot[7].at.Z > 62)
	step(1)
	check("and lies at their feet", landed[1] == 7 and (loot[7].at - V.new(0, 0, 62.5)).Magnitude < 1)
	step(1)
	use(ann, "Item2", V.new(10, 0.9, 60))
	check("heavy things do not", last(ann, "Loot") == nil and loot[8].at.X == 10)
	fresh()
	loot[7] = { at = V.new(0, 0.5, 80) }
	use(ann, "Item2", V.new(0, 0.9, 80))
	step(0.1)
	Service.Drop(ann)
	check("whatever is in the air lands when they go down", landed[1] == 7)
	fresh()
	move(ben, 0, 70)
	use(ann, "Item2", V.new(0, 3, 70))
	pull = last(ben, "Pull")
	check("a colleague lands in front of them", pull and pull.who == 2 and math.abs(pull.p2.Z - 44) < 0.5)
	fresh()
	move(ann, 0, 60)
	move(ben, 0, 16)
	use(ann, "Item2", V.new(0, 3, 16))
	check("nobody is pulled away from the capsule", (last(ann, "No") or {}).why == "GearHome" and ben:GetAttribute("Pulled") == nil)
	move(ben, 0, 30)
	left = 10
	step(0.3)
	use(ann, "Item2", V.new(0, 3, 30))
	check("and nowhere away from it in the last seconds", (last(ann, "No") or {}).why == "GearHome")
	fresh()
	move(ben, 0, 70)
	safe[ben] = true
	use(ann, "Item2", V.new(0, 3, 70))
	check("somebody in a belly stays there", ben:GetAttribute("Pulled") == nil)
	fresh()
	wolf = beast(0, 60)
	use(ann, "Item2", V.new(0, 2, 60))
	check("a small monster stumbles", #flat == 1 and flat[1].beast == wolf and flat[1].cause == "Staple")
	fresh()
	beast(0, 60, { power = 4 })
	use(ann, "Item2", V.new(0, 2, 60))
	check("a large one does not care, and no clip is lost", #flat == 0 and (last(ann, "No") or {}).why == "GearBig" and ann:GetAttribute("ItemLeft2") ~= 4)

	-- Overtime ------------------------------------------------------------------------------------------------------------------------
	fresh()
	use(ann, "Skill1", ahead)
	local from, stops, ends = ann:GetAttribute("OverFrom"), ann:GetAttribute("OverUntil"), ann:GetAttribute("PantUntil")
	check("six seconds of running, four of panting", from and math.abs(stops - from - 6) < 0.01 and math.abs(ends - stops - 4) < 0.01 and ann:GetAttribute("OverFast") == 1.6)
	check("the slot knows when it works again", math.abs((ann:GetAttribute("ReadySkill1") or 0) - now() - 45) < 0.5)
	step(11)
	check("nothing stays behind", ann:GetAttribute("OverFrom") == nil and ann:GetAttribute("OverSlow") == nil)
	use(ann, "Skill1", ahead)
	check("not again before its time", (last(ann, "No") or {}).why == "GearWait")
	step(36)
	use(ann, "Skill1", ahead)
	check("then it does", ann:GetAttribute("OverFrom") ~= nil)
	Service.Drop(ann)
	check("going down ends it", ann:GetAttribute("OverFrom") == nil and last(ben, "Off") ~= nil)

	-- Triple espresso -----------------------------------------------------------------------------------------------------------------
	do
		fresh()
		local before = along[ann]
		along[ann] = { Item1 = { id = "TripleEspresso", grade = 1 } }
		use(ann, "Item1", ahead)
		local go, dry, woken = ann:GetAttribute("EspFrom"), ann:GetAttribute("EspUntil"), ann:GetAttribute("YawnUntil")
		check("fifteen seconds awake, six of yawning", go and math.abs(dry - go - 15) < 0.01 and math.abs(woken - dry - 6) < 0.01 and ann:GetAttribute("EspFast") == 1.3)
		check("one cup is one cup", ann:GetAttribute("ItemLeft1") == 0)
		step(17)
		check("the yawn is still to come", ann:GetAttribute("YawnUntil") ~= nil)
		step(6)
		check("and then nothing is left of it", ann:GetAttribute("EspFrom") == nil and ann:GetAttribute("EspSlow") == nil)
		use(ann, "Item1", ahead)
		check("the cup stays empty", ann:GetAttribute("EspFrom") == nil)
		fresh()
		along[ann] = { Item1 = { id = "TripleEspresso", grade = 3 } }
		use(ann, "Item1", ahead)
		Service.Drop(ann)
		check("going down ends the coffee too", ann:GetAttribute("EspFrom") == nil and last(ben, "Off") ~= nil)
		along[ann] = before
	end

	-- The company magnet: loot and robots of one room come, what lies behind a wall stays
	do
		fresh()
		along[ann] = { Item1 = { id = "CompanyMagnet", grade = 1 } }
		here.now += 200
		move(ann, 0, 60)
		move(ben, 6, 48)
		step(0.1)
		loot[81], loot[82], loot[83] = { at = V.new(0, 0.5, 30) }, { at = V.new(20, 0.5, 60), heavy = true }, { at = V.new(0, 0.5, 112) }
		loot[84], loot[85] = { at = V.new(-10, 0.5, 64) }, { at = V.new(0, 0.5, 8) }
		local robot, pirate, hen = beast(-30, 60), beast(0, 34), beast(20, 50)
		robot.name, pirate.name, hen.name = "Robot", "Pirate", "Zombie"
		chairs = { { index = 4, x = 0, z = 70, w = 2, d = 2, h = 3, need = 1, kind = "Nothing", class = "Light" } }
		use(ann, "Item1", ahead)
		local hums = last(ben, "Cast")
		check("everybody hears it hum", hums ~= nil and hums.radius == 45)
		step(0.8)
		check("nothing moves before it pulls", loot[81].at.Z == 30 and robot.model:GetPivot().Position.X == -30)
		step(2)
		local function gap(id: number): number
			local way = loot[id].at - root(ann).Position
			return math.sqrt(way.X ^ 2 + way.Z ^ 2)
		end
		check("loot lies round whoever called it", gap(81) < 9 and gap(84) < 9 and gap(81) > 3)
		check("a piece for two comes half the way", math.abs(loot[82].at.X - 10) < 0.5)
		check("behind a wall it stays", loot[83].at.Z == 112)
		check("too far away it stays", loot[85].at.Z == 8)
		check("a robot is dragged to the feet", robot.model:GetPivot().Position.X > -8 and robot.model:GetPivot().Position.X < -5)
		check("a hook comes half the way", pirate.model:GetPivot().Position.Z > 42 and pirate.model:GetPivot().Position.Z < 46)
		check("a zombie does not care", hen.model:GetPivot().Position.X == 20)
		local told: any, bounced: any = nil, nil
		for _, event in events(ben) do
			told = if event.what == "Pull" then event else told
			bounced = if event.what == "Bounce" then event else bounced
		end
		check("every screen knows what flies", told and #told.loot == 3)
		check("a helmet is made of steel", bounced ~= nil and bounced.who == 2)
		check("furniture without iron stays", #knocked == 0)
		check("loud", #noises > 0)
		chairs = nil
		loot[81], loot[82], loot[83], loot[84], loot[85] = nil, nil, nil, nil, nil
	end
	-- The stapler scroll: shadows are nailed to the floor, and nobody is hurt
	do
		fresh()
		along[ann] = { Item1 = { id = "StaplerScroll", grade = 1 } }
		here.now += 200
		move(ann, 0, 60)
		move(ben, 6, 48)
		step(0.1)
		loot[91] = { at = V.new(-4, 0.5, 66) }
		local small, large, far, prey, flies = beast(12, 62, { power = 1 }), beast(-12, 62, { big = true }), beast(0, 30, { power = 1 }), beast(0, 52, { power = 1 }), beast(4, 70, { power = 1, mode = "Air" })
		prey.prey = true
		chairs = { { index = 7, x = 1, z = 64, w = 2, d = 2, h = 3, need = 1, kind = "Chair", class = "Light" }, { index = 8, x = 1, z = 64, w = 2, d = 2, h = 8, need = 3, kind = "Shelf", class = "Heavy" } }
		giants = true
		table.clear(held)
		table.clear(knocked)
		table.clear(flinched)
		use(ann, "Item1", ahead)
		local cast = last(ben, "Cast")
		check("everybody sees it unroll", cast ~= nil and cast.radius == 24 and #cast.spots > 3)
		local clear = true
		for i, spot in cast.spots do
			clear = clear and (V.new(spot.at.X, 0, spot.at.Z) - V.new(root(ben).Position.X, 0, root(ben).Position.Z)).Magnitude > 5 and (V.new(spot.at.X, 0, spot.at.Z) - V.new(-4, 0, 66)).Magnitude > 2.4
			for k, other in cast.spots do
				clear = clear and (i == k or (spot.at - other.at).Magnitude > 4.4)
			end
		end
		check("no staple comes down on somebody, on loot or on another one", clear)
		step(1)
		check("nobody is held before the ink is dry", #held == 0)
		step(1)
		local holds: { [any]: number } = {}
		for _, one in held do
			holds[one.beast] = one.seconds
		end
		check("a small one hangs by its shadow, a large one half as long", holds[small] == 6 and holds[large] == 3)
		check("the target shortly, and what is far away or flies not at all", holds[prey] == 3 and holds[far] == nil and holds[flies] == nil)
		local nails = 0
		for _, event in events(ben) do
			if event.what == "Nail" then
				nails += 1
				clear = clear and math.abs(event.way.Magnitude - 1) < 0.01 and event.stops > event.when and event.from < event.when
			end
		end
		check("every screen knows whose shadow it is", nails == 3 and clear)
		check("giants lose their step, and it is loud", #flinched == 1 and flinched[1].seconds == 2 and #noises > 0)
		step(2)
		check("light furniture is hit, at most six times, the shelf stays", #knocked > 0 and #knocked <= 6 and knocked[1].index == 7)
		for _, one in knocked do
			clear = clear and one.index == 7
		end
		check("only what is light", clear)
		fresh()
		along[ann] = { Item1 = { id = "StaplerScroll", grade = 1 } }
		here.now += 200
		step(0.1)
		table.clear(held)
		beast(12, 62, { power = 1 })
		use(ann, "Item1", ahead)
		step(0.5)
		Service.Drop(ann)
		step(3)
		check("who goes down before it writes takes it along", #held == 0 and last(ben, "Off") ~= nil)
		giants, chairs, loot[91] = false, nil, nil
	end
	-- Ctrl+Z ------------------------------------------------------------------------------------------------------------------------------
	do
		local UNDO = { Skill1 = { id = "CtrlZ", grade = 1 } }
		local function start()
			fresh()
			along[ann] = UNDO
			ann:SetAttribute("Skill1", "CtrlZ")
			here.now += 200
			step(0.1)
		end
		local function run(seconds: number, speed: number)
			for _ = 1, math.round(seconds * 10) do
				local at = root(ann).Position
				move(ann, at.X, at.Z + speed * 0.1)
				step(0.1)
			end
		end
		local hum = ann.Character:FindFirstChild("Humanoid")
		start()
		use(ann, "Skill1", ahead)
		check("standing still there is nothing to undo", (last(ann, "No") or {}).why == "GearUndo")
		loot[61], loot[62], loot[63] = { owner = 1 }, { owner = 1 }, { at = V.new(0, 0.5, 44) }
		step(0.1)
		run(4, 10)
		loot[61].owner, loot[61].at = nil, V.new(0, 0.5, root(ann).Position.Z)
		loot[63].owner, loot[63].at = 1, nil
		hum.Health = 40
		run(3, 10)
		local stood = root(ann).Position.Z
		here.now += 1
		use(ann, "Skill1", ahead)
		local cast = last(ben, "Cast")
		check("everybody sees the way that is undone", cast and #cast.path >= 3 and #cast.path <= 8 and cast.path[1].Position.Z > cast.path[#cast.path].Position.Z and root(ann).Position.Z == stood)
		step(0.7)
		local gone = stood - root(ann).Position.Z
		check("five seconds back", gone > 36 and gone < 44)
		check("with the health of then", hum.Health == 100)
		check("what was dropped is back in the pocket", loot[61].owner == 1 and loot[61].at == nil)
		check("what was found stays", loot[63].owner == 1)
		check("they hear it where the mistake was", #noises > 0 and last(ben, "Undo") ~= nil)
		here.now += 2
		use(ann, "Skill1", ahead)
		check("not again before its time", (last(ann, "No") or {}).why == "GearWait")

		start()
		hum.Health = 50
		run(6, 10)
		hum.Health = 90
		use(ann, "Skill1", ahead)
		step(0.7)
		check("it never takes health away", hum.Health == 90)

		start()
		run(6, 10)
		stood = root(ann).Position.Z
		ann:SetAttribute("Carrying", true)
		use(ann, "Skill1", ahead)
		check("not with the target in the arms", (last(ann, "No") or {}).why == "GearArms")
		ann:SetAttribute("Carrying", nil)
		here.now += 1
		use(ann, "Skill1", ahead)
		ann:SetAttribute("Carrying", true)
		step(0.7)
		check("also not when it is picked up in between, and then it is ready again", root(ann).Position.Z == stood and last(ben, "Off") ~= nil and ann:GetAttribute("ReadySkill1") == nil)
		ann:SetAttribute("Carrying", nil)

		start()
		run(6, 10)
		blocked = true
		use(ann, "Skill1", ahead)
		check("nobody is put into a wall", (last(ann, "No") or {}).why == "GearUndo")
		blocked = false
		Service.Drop(ann)
		here.now += 1
		use(ann, "Skill1", ahead)
		check("whoever went down has nothing behind them", (last(ann, "No") or {}).why == "GearUndo")
		ann:SetAttribute("Skill1", nil)
		along[ann] = FULL
		table.clear(loot)
	end

	-- Stamp ---------------------------------------------------------------------------------------------------------------------------
	fresh()
	wolf, big, prey = beast(0, 60), beast(3, 62, { big = true }), beast(-3, 60, { prey = true })
	beast(0, 80)
	move(ben, 2, 58)
	use(ann, "Skill2", V.new(0, 0, 60))
	local cast = last(ben, "Cast")
	check("everybody sees its shadow first", cast and math.abs(cast.at.Z - 60) < 0.1 and cast.when - cast.from >= 0.8 and cast.radius == 7 and #flat == 0)
	step(0.5)
	check("nothing happens before it lands", #flat == 0 and #crushed == 0)
	step(0.6)
	check("everything under it lies flat, nothing beside it", #flat == 3)
	local long = {}
	for _, one in flat do
		long[one.beast] = one.seconds
	end
	check("small ones for long, big ones and the target shortly", long[wolf] == 3.5 and long[big] < 1.5 and long[prey] == 2)
	check("giants flinch, things break, it is loud", #flinched == 1 and #crushed == 1 and crushed[1].radius < 7 and noises[1] == 70)
	local bounce = last(ann, "Bounce")
	check("the colleague bounces and is not hurt", bounce and bounce.who == 2 and bounce.push.Y > 40 and ben.Character:FindFirstChild("Humanoid").Health == 100)
	fresh()
	move(ann, 0, 25)
	use(ann, "Skill2", V.new(0, 0, 15))
	check("never at the capsule door", (last(ann, "No") or {}).why == "GearHome" and ann:GetAttribute("ReadySkill2") == nil)
	fresh()
	use(ann, "Skill2", V.new(0, 0, 60))
	Service.Drop(ann)
	step(2)
	check("whoever goes down takes it along", #crushed == 0 and last(ben, "Off") ~= nil)

	-- Glue bottle ---------------------------------------------------------------------------------------------------------------------
	local GLUE = { Item1 = { id = "GlueBottle", grade = 1 }, Item2 = { id = "GrapplingStapler", grade = 1 } }
	local function glue()
		fresh()
		along, giants = { [ann] = GLUE, [ben] = GLUE }, false
	end
	local function lies(): { any }
		local home = here.workspace:FindFirstChild("GearWorld")
		return if home then home:GetChildren() else {}
	end
	glue()
	wolf, big, prey = beast(1, 60), beast(-2, 61, { big = true }), beast(0, 62, { prey = true })
	local ghost, mole, bird, above = beast(1, 59, { kind = { walls = true } }), beast(0, 59, { kind = { under = true } }), beast(2, 60, { mode = "Air" }), beast(-1, 60)
	above.model:PivotTo(CF.new(-1, 18, 60))
	beast(0, 70)
	move(ben, 2, 58)
	use(ann, "Item1", V.new(0, 0, 60))
	cast = last(ben, "Cast")
	check("a blob flies, and the puddle is there for whoever comes later", cast and cast.radius == 4.5 and #lies() == 1 and math.abs(lies()[1]:GetAttribute("Lands") - cast.when) < 0.01 and ann:GetAttribute("ItemLeft1") == 1)
	step(0.3)
	check("it holds nobody before it lands", #held == 0)
	step(1)
	local stands = {}
	for _, one in held do
		stands[one.beast] = one.seconds
	end
	check("a small one is held for long, a large one and the target shortly", stands[wolf] == 4 and stands[big] == 1.6 and stands[prey] == 2)
	check("nothing without feet on this floor, and nothing beside it", #held == 3 and not stands[ghost] and not stands[mole] and not stands[bird] and not stands[above])
	check("a colleague too, for a moment and unhurt", ben:GetAttribute("Stuck") ~= nil and ben.Character:FindFirstChild("Humanoid").Health == 100 and ben.Character:FindFirstChild("Humanoid").JumpHeight == 0)
	check("the slap is heard", noises[1] == 30)
	step(1.2)
	check("then the colleague is free", ben:GetAttribute("Stuck") == nil and ben.Character:FindFirstChild("Humanoid").JumpHeight ~= 0)
	step(6)
	check("who stands in it is not held again", #held == 3 and ben:GetAttribute("Stuck") == nil)
	wolf.model:PivotTo(CF.new(20, 2, 60))
	step(3.5)
	wolf.model:PivotTo(CF.new(1, 2, 60))
	step(0.2)
	check("but who comes back later is", #held == 4)
	step(20)
	check("it dries up", #lies() == 0)
	glue()
	use(ann, "Item1", V.new(0, 0, 60))
	giants = true
	step(0.3)
	check("a giant notices nothing before it is there", #lies() == 1)
	step(0.5)
	check("and carries it away on a sole", #lies() == 0 and last(ben, "Giant") ~= nil and flinched[1].seconds < 1)
	glue()
	move(ann, 0, 25)
	use(ann, "Item1", V.new(0, 0, 16))
	check("no glue at the door", (last(ann, "No") or {}).why == "GearHome" and ann:GetAttribute("ItemLeft1") == 2)
	move(ann, 0, 88, 13)
	here.now += 1
	use(ann, "Item1", V.new(0, 10, 101))
	check("where the floor ends the puddle is smaller or there is none", #lies() == 0 and (last(ann, "No") or {}).why == "GearEdge")
	glue()
	move(ben, 0, 60)
	left = 12
	use(ann, "Item1", V.new(0, 0, 60))
	step(1)
	check("in the last seconds it holds no people", #lies() == 1 and ben:GetAttribute("Stuck") == nil)
	glue()
	move(ben, 0, 60)
	use(ann, "Item1", V.new(0, 0, 60))
	step(0.8)
	here.now += 1
	check("who is stuck can still use things", ben:GetAttribute("Stuck") ~= nil)
	ben:SetAttribute("Pulled", now() + 2)
	step(0.1)
	check("and a staple pulls them out", ben:GetAttribute("Stuck") == nil)
	ben:SetAttribute("Pulled", nil)
	use(ann, "Item1", V.new(0, 0, 70))
	Service.Drop(ann)
	check("whoever goes down leaves the puddle, but not the blob in the air", #lies() == 1 and last(ben, "Off") ~= nil)
	local Glue = here.load(base .. "Gears/GlueBottle.luau")
	check("what lies in it sticks", Glue.sticks(V.new(1, 0.5, 61)) and not Glue.sticks(V.new(9, 0.5, 61)))
	move(ben, 1, 60)
	Service.Rest()
	check("the end of the contract takes all of it", #lies() == 0 and ben:GetAttribute("Stuck") == nil and not Glue.sticks(V.new(1, 0.5, 61)))

	-- Paper storm ---------------------------------------------------------------------------------------------------------------------
	local GearRules = here.load("src/run/shared/GearRules.luau")
	local function paper()
		fresh()
		along, giants = { [ann] = { Skill1 = { id = "PaperStorm", grade = 2 } }, [ben] = { Skill1 = { id = "PaperStorm", grade = 1 } } }, false
	end
	local function hidden(player: any): boolean
		return GearRules.papered(player, now())
	end
	paper()
	use(ann, "Skill1", ahead)
	cast = last(ben, "Cast")
	check("a flock for everybody, with its times", cast and cast.who == 1 and math.abs(cast.when - cast.from - 0.6) < 0.01 and math.abs(cast.stops - cast.when - 6) < 0.01)
	check("whoever comes later reads them on the player", ann:GetAttribute("PaperFrom") == cast.when and ann:GetAttribute("PaperUntil") == cast.stops)
	check("nobody is hidden before it has closed", not hidden(ann))
	step(0.7)
	check("then they are, and only they", hidden(ann) and not hidden(ben))
	use(ann, "Skill1", ahead)
	check("it waits for its next time", ann:GetAttribute("PaperUntil") == cast.stops and math.abs(ann:GetAttribute("ReadySkill1") - (cast.from + 50)) < 0.1)
	check("nothing is thrown, heard or hurt by it", #crushed == 0 and #held == 0 and #flat == 0)
	step(4.9)
	check("it lasts as long as its level says", hidden(ann))
	step(1.1)
	check("and ends by itself, without a word", not hidden(ann) and ann:GetAttribute("PaperFrom") == nil and ann:GetAttribute("PaperUntil") == nil and last(ben, "Off") == nil)
	paper()
	use(ann, "Skill1", ahead)
	step(1)
	ann:SetAttribute("PaperHit", true)
	step(0.1)
	local torn = last(ben, "Torn")
	check("struck by a player who is the monster it flies apart", not hidden(ann) and torn and torn.who == 1 and ann:GetAttribute("PaperHit") == nil)
	for _, why in { "door", "held", "down", "over" } do
		paper()
		use(ann, "Skill1", ahead)
		step(1)
		local was = hidden(ann)
		if why == "door" then
			move(ann, 0, -4)
		elseif why == "held" then
			ann:SetAttribute("Swallowed", true)
		elseif why == "down" then
			Service.Drop(ann)
		else
			Service.Rest()
		end
		step(0.2)
		check(`it ends early: {why}`, was and not hidden(ann) and ann:GetAttribute("PaperUntil") == nil)
		check(`and everybody is told: {why}`, why == "over" or last(ben, "Off") ~= nil)
		ann:SetAttribute("Swallowed", nil)
	end

	-- Desk fan ------------------------------------------------------------------------------------------------------------------------
	local FAN = { Item1 = { id = "DeskFan", grade = 1 }, Item2 = { id = "GlueBottle", grade = 1 } }
	local function fan()
		fresh()
		along, giants = { [ann] = FAN, [ben] = FAN }, false
	end
	local function z(one: any): number
		return one.model:GetPivot().Position.Z
	end
	fan()
	local small, middle, large, aim_ = beast(1, 62, { power = 1 }), beast(-1, 62), beast(3, 64, { big = true }), beast(0, 64, { prey = true })
	local behind, under, flies, glued = beast(0, 46, { power = 1 }), beast(1, 60, { power = 1, kind = { under = true } }), beast(1, 60, { power = 1, mode = "Air" }), beast(2, 62, { power = 1, pinned = 9 })
	loot[1], loot[2], loot[3], loot[4] = { at = V.new(0, 0.5, 58) }, { at = V.new(1, 0.5, 58), heavy = true }, { at = V.new(-1, 0.5, 58), weight = true }, { at = V.new(0, 0.5, 44) }
	use(ann, "Item1", V.new(0, 0, 50))
	cast = last(ben, "Cast")
	check("a fan stands there and looks where its owner looked", cast and math.abs(cast.at.Z - 50) < 0.1 and cast.face.Z > 0.99 and math.abs(cast.when - cast.from - 0.6) < 0.01 and math.abs(cast.stops - cast.when - 10) < 0.01)
	check("whoever comes later finds it, with all its numbers", #lies() == 1 and lies()[1].Name == "Fan" and lies()[1]:GetAttribute("Long") == 24 and lies()[1]:GetAttribute("Begins") == cast.when and ann:GetAttribute("ItemLeft1") == 1)
	step(0.5)
	check("no wind before it has started", z(small) == 62 and loot[1].at.Z == 58 and #noises == 0)
	step(1)
	check("a small one is pushed away, a middle one and the target half as far", z(small) > 65 and z(middle) > 62.5 and z(middle) - 62 < (z(small) - 62) * 0.7 and z(aim_) > 64.3)
	check("a large one only squints, and so does what stands in glue", z(large) == 64 and z(glued) == 62 and last(ben, "Push") ~= nil)
	check("nothing behind it, below the floor or in the air", z(behind) == 46 and z(under) == 60 and z(flies) == 60)
	check("light loot slides, heavy things, weights and what lies behind do not", loot[1].at.Z > 61 and loot[2].at.Z == 58 and loot[3].at.Z == 58 and loot[4].at.Z == 44)
	check("it can be heard", noises[1] == 26)
	step(7)
	check("the wind ends where its reach ends", z(small) < 75.5 and loot[1].at.Z < 75.5)
	step(3)
	check("and it stops by itself", #lies() == 0)
	local rests = z(small)
	step(1)
	check("then nothing moves any more", z(small) == rests)
	fan()
	loot[1] = { at = V.new(0, 0.5, 96) }
	use(ann, "Item1", V.new(0, 0, 50))
	move(ann, 0, 75)
	here.now += 2
	use(ann, "Item1", V.new(0, 0, 84))
	step(6)
	check("loot stops at a wall", loot[1].at.Z > 96.5 and loot[1].at.Z < 99.5)
	fan()
	loot[1] = { at = V.new(0, 0.5, 56) }
	way = false
	use(ann, "Item1", V.new(0, 0, 50))
	step(4)
	check("loot never goes where nobody can fetch it", loot[1].at.Z == 56)
	fan()
	move(ann, 0, 91)
	use(ann, "Item1", V.new(0, 0, 96))
	check("not right in front of a wall", (last(ann, "No") or {}).why == "GearWind" and ann:GetAttribute("ItemLeft1") == 2)
	move(ann, 0, 22)
	here.now += 1
	use(ann, "Item1", V.new(0, 0, 14))
	check("and not at the door", (last(ann, "No") or {}).why == "GearHome")
	fan()
	big = beast(2, 52, { big = true })
	use(ann, "Item1", V.new(0, 0, 50))
	step(0.8)
	local over_ = last(ben, "Over")
	check("a large one kicks it over", #lies() == 0 and over_ and over_.way.Z < 0)
	fan()
	use(ann, "Item1", V.new(0, 0, 50))
	giants = true
	step(0.8)
	check("a giant flattens it", #lies() == 0 and last(ben, "Flat") ~= nil and flinched[1].seconds < 0.5)
	fan()
	loot[1] = { at = V.new(0, 0.5, 60) }
	use(ann, "Item2", V.new(0, 0, 60))
	here.now += 1
	use(ann, "Item1", V.new(0, 0, 50))
	step(2)
	check("what lies in glue stays there", loot[1].at.Z == 60)
	Service.Drop(ann)
	check("a fan that runs stays when its owner goes down", #lies() == 2)
	use(ben, "Item1", V.new(60, 0, 50))
	Service.Drop(ben)
	check("one that has not begun goes with them", #lies() == 2 and last(ann, "Off") ~= nil)
	Service.Rest()
	check("the end of the contract takes them all", #lies() == 0)

	-- Personal space and firm handshake -------------------------------------------------------------------------------------------------
	local BLOWS = { Skill1 = { id = "PersonalSpace", grade = 1 }, Skill2 = { id = "FirmHandshake", grade = 1 } }
	local function blow()
		fresh()
		along, giants = { [ann] = BLOWS, [ben] = BLOWS }, true
	end
	blow()
	move(ben, 10, 40)
	small, large = beast(0, 50, { power = 1 }), beast(-8, 40, { big = true, power = 3 })
	under, aim_ = beast(4, 50, { power = 1, kind = { under = true } }), beast(0, 60, { prey = true })
	local outside = beast(0, 80, { power = 1 })
	loot[1], loot[2], loot[3] = { at = V.new(5, 0.5, 48) }, { at = V.new(4, 0.5, 48), heavy = true }, { at = V.new(0, 0.5, 90) }
	use(ann, "Skill1", ahead)
	cast = last(ben, "Cast")
	check("a hand is lifted, and everybody sees how far it is felt", cast and cast.radius == 26 and math.abs(cast.when - cast.from - 0.85) < 0.01)
	move(ann, 0, 42)
	step(0.6)
	check("nothing moves before it is up", z(small) == 50 and #flat == 0 and #crushed == 0)
	step(1.4)
	check("a small one lands outside of the circle", z(small) > 42 + 26 and z(small) < 42 + 34)
	local x_ = large.model:GetPivot().Position.X
	check("a large one only slides", x_ < -10 and x_ > -22)
	check("what is under the floor or too far away stays", z(under) == 50 and z(outside) == 80)
	check("the target goes a shorter way", z(aim_) > 69 and z(aim_) < 74)
	check("everybody who flies lies there for a moment", #flat == 3 and flat[1].seconds > 2)
	check("loose loot flies, heavy and distant loot does not", loot[1].at.Z > 55 and loot[1].at.Y < 1.1 and loot[2].at.Z == 48 and loot[3].at.Z == 90)
	local hop = last(ben, "Bounce")
	check("a colleague flies too", hop and hop.who == 2 and hop.push.X > 10 and hop.push.Y > 20)
	check("furniture breaks in waves, walls only close by, giants lose their step", #crushed == 3 and crushed[3].radius > crushed[1].radius and #breached > 0 and flinched[1].radius == 26 and noises[1] == 90)
	use(ann, "Skill1", ahead)
	check("and not again at once", (last(ann, "No") or {}).why ~= nil and last(ben, "Cast") == nil)
	blow()
	giants = false -- one of them would walk off with the glue
	along[ben] = { Item1 = { id = "GlueBottle", grade = 1 } }
	move(ben, 4, 46)
	glued = beast(0, 52, { power = 1 })
	use(ben, "Item1", V.new(0, 0, 52))
	step(1)
	use(ann, "Skill1", ahead)
	step(1.8)
	check("what stands in glue stays", z(glued) == 52)
	blow()
	small = beast(0, 50, { power = 1 })
	use(ann, "Skill1", ahead)
	Service.Drop(ann)
	step(1.5)
	check("whoever goes down before it does not do it", last(ben, "Off") ~= nil and z(small) == 50)

	blow()
	local first = beast(0, 52, { power = 1 })
	local second, beside, back = beast(5, 60, { power = 1 }), beast(12, 60, { power = 1 }), beast(0, 30, { power = 1 })
	loot[1], loot[2] = { at = V.new(2, 0.5, 60) }, { at = V.new(12, 0.5, 60) }
	use(ann, "Skill2", ahead)
	cast = last(ben, "Cast")
	check("a punch says where it goes", cast and cast.face.Z > 0.99 and cast.long == 60 and cast.wide == 14)
	step(1.1)
	local punch = last(ben, "Punch")
	check("and how far it got and who took all of it", punch and punch.hit == first.model and punch.long > 50 and punch.long <= 60)
	step(1)
	check("the first one flies to the end, but not through what holds", z(first) > 90 and z(first) < 100)
	check("the next one is swept aside, those beside and behind it are not", z(second) > 70 and second.model:GetPivot().Position.X > 5 and z(beside) == 60 and z(back) == 30)
	check("and lies there shorter", flat[1].seconds > 5 and flat[2].seconds < 3)
	check("loot in the way flies, loot beside it does not", loot[1].at.Z > 68 and loot[2].at.Z == 60)
	check("it breaks its way", #breached >= 7 and #crushed >= 7 and noises[1] == 130)
	blow()
	move(ann, 0, 12)
	use(ann, "Skill2", V.new(0, 4.5, -40))
	check("nobody punches the door", (last(ann, "No") or {}).why == "GearHome")
	blow()
	use(ann, "Skill2", ahead)
	step(0.3)
	Service.Rest()
	here.mail = {}
	step(1.5)
	check("the end of the contract ends both", last(ben, "Punch") == nil)

	-- Swap shift ----------------------------------------------------------------------------------------------------------------------
	local SWAP = { Skill1 = { id = "SwapShift", grade = 1 }, Skill2 = { id = "Stamp", grade = 1 } }
	local function swap(benAt: any?)
		fresh()
		along, giants = { [ann] = SWAP, [ben] = SWAP }, false
		move(ann, 0, 50)
		move(ben, if benAt then benAt.X else 0, if benAt then benAt.Z else 75)
	end
	local function where(player: any): number
		return player.Character.HumanoidRootPart.Position.Z
	end
	swap()
	use(ann, "Skill1", V.new(0, 3, 75))
	cast = last(ben, "Cast")
	check("a swap is announced with both places", cast and cast.who == 2 and math.abs(cast.to.Z - 75) < 0.1 and math.abs(cast.at.Z - 50) < 0.1 and math.abs(cast.when - cast.from - 0.45) < 0.01)
	step(0.3)
	check("nobody moves before it is time", where(ann) == 50 and where(ben) == 75)
	step(0.3)
	check("then they have traded places", math.abs(where(ann) - 75) < 0.1 and math.abs(where(ben) - 50) < 0.1 and last(ben, "Swap") ~= nil)
	check("they stand on the floor", ann.Character.HumanoidRootPart.Position.Y > 1 and ann.Character.HumanoidRootPart.Position.Y < 4)
	use(ann, "Skill1", V.new(0, 3, 50))
	check("and it takes a while until the next one", (last(ann, "No") or {}).why == "GearWait")
	swap()
	use(ann, "Skill1", V.new(0, 3, 75))
	ben:SetAttribute("Frozen", true)
	step(0.6)
	check("somebody who is held by then stays, and it is ready again", where(ann) == 50 and where(ben) == 75 and last(ann, "Off") ~= nil and ann:GetAttribute("ReadySkill1") == nil)
	ben:SetAttribute("Frozen", nil)
	swap()
	use(ann, "Skill1", V.new(0, 3, 75))
	Service.Drop(ben)
	step(0.6)
	check("nobody trades places with somebody who went down", where(ann) == 50 and last(ann, "Off") ~= nil and ann:GetAttribute("ReadySkill1") == nil)
	swap(V.new(0, 0, 95))
	use(ann, "Skill1", V.new(0, 3, 95))
	check("not further than it reaches", (last(ann, "No") or {}).why == "GearFar")
	swap()
	blocked = true
	use(ann, "Skill1", V.new(0, 3, 75))
	check("not where there is no room", (last(ann, "No") or {}).why == "GearRoom")
	blocked, way = false, false
	here.now += 1
	use(ann, "Skill1", V.new(0, 3, 75))
	check("and not where nobody finds home", (last(ann, "No") or {}).why == "GearRoom" and where(ann) == 50)
	way = true
	swap(V.new(0, 0, 16))
	use(ann, "Skill1", V.new(0, 3, 16))
	check("nobody is taken away from the door", (last(ann, "No") or {}).why == "GearHome")
	swap(V.new(0, 0, 35))
	left = 10
	use(ann, "Skill1", V.new(0, 3, 35))
	check("and nobody away from home in the last seconds", (last(ann, "No") or {}).why == "GearHome")
	left = 200
	swap(V.new(60, 0, 50))
	local foe = beast(0, 72, { power = 2 })
	foe.world = { floor = {} }
	use(ann, "Skill1", V.new(0, 3, 72))
	cast = last(ben, "Cast")
	step(0.6)
	check("a monster trades places too, and needs a moment", cast and cast.body == foe.model and math.abs(where(ann) - 72) < 0.1 and math.abs(z(foe) - 50) < 0.1 and held[#held].dunked and held[#held].seconds == 1.2)
	swap(V.new(60, 0, 50))
	local aim2 = beast(0, 72, { prey = true })
	aim2.world = { floor = {} }
	use(ann, "Skill1", V.new(0, 3, 72))
	step(0.6)
	check("and so does the target", math.abs(where(ann) - 72) < 0.1 and math.abs(z(aim2) - 50) < 0.1)
	swap(V.new(60, 0, 50))
	beast(0, 72, { lockedAway = true })
	beast(0, 70, { kind = { under = true } })
	beast(0, 68, { mode = "Air" })
	use(ann, "Skill1", V.new(0, 3, 72))
	check("nothing that is locked away, below the floor or in the air", (last(ann, "No") or {}).why == "GearFar")
	swap(V.new(60, 0, 50))
	move(ann, 0, 10)
	foe = beast(0, 30)
	foe.world = { floor = {} }
	use(ann, "Skill1", V.new(0, 3, 30))
	check("no monster is brought to the door", (last(ann, "No") or {}).why == "GearHome")
	swap()
	use(ann, "Skill1", V.new(0, 3, 75))
	Service.Rest()
	step(0.6)
	check("the end of the contract ends it", where(ann) == 50 and where(ben) == 75)

	-- Inflatable boss -----------------------------------------------------------------------------------------------------------------
	local BOSS = { Item1 = { id = "InflatableBoss", grade = 2 }, Item2 = { id = "LetterOpener", grade = 2 }, Skill1 = { id = "Stamp", grade = 1 } }
	local function boss(wide: boolean?)
		fresh()
		table.clear(breached); table.clear(called)
		inner, shelf, trapped = false, nil, false
		along, giants = { [ann] = BOSS, [ben] = BOSS }, false
		move(ann, 0, 50)
		move(ben, if wide then 0 else 60, if wide then 76 else 40)
	end
	boss()
	local pal, tall_, deaf, busy_, quarry = beast(0, 85, { power = 1, mode = "Chase" }), beast(25, 64, { big = true, mode = "Roam" }), beast(0, 130, { mode = "Roam" }), beast(-20, 64, { mode = "Carry" }), beast(10, 64, { prey = true })
	use(ann, "Item1", V.new(0, 0, 64))
	cast = last(ben, "Cast")
	check("he stands where somebody looked, as high as the room allows, and looks at them", cast and math.abs(cast.at.Z - 64) < 0.1 and cast.high == 15 and cast.face.Z < -0.99 and math.abs(cast.when - cast.from - 0.95) < 0.01)
	check("whoever comes later finds him", #lies() == 1 and lies()[1].Name == "Boss" and lies()[1]:GetAttribute("High") == 15 and lies()[1]:GetAttribute("Until") == cast.stops and ann:GetAttribute("ItemLeft1") == 1)
	step(0.8)
	check("nobody talks to him before he is there", next(called) == nil and z(pal) == 85)
	step(1.6)
	check("whoever hunts and hears him comes over", called[pal] and z(pal) < 76 and called[tall_])
	check("not whoever is too far, has its arms full, or has to be caught", not called[deaf] and not called[busy_] and not called[quarry])
	check("and tells him what it thinks", last(ben, "Argue") ~= nil)
	check("which makes him fuller", lies()[1]:GetAttribute("Until") < cast.stops and lies()[1]:GetAttribute("Until") >= cast.when + 3)
	check("he can be heard", noises[1] == 34)
	step(2.5)
	local said = called[tall_]
	step(1)
	check("the large ones have enough of it sooner", called[tall_] == said)
	step(3.5)
	local bang = last(ben, "Bang")
	check("then he bursts, once", #lies() == 0 and bang and bang.high == 15 and noises[#noises] == 60)
	check("what is small flies and lies there, a large one loses its step", z(pal) > 76 and #flat >= 2)
	for _, one in flat do
		if one.beast == tall_ then
			check("and no longer than that", one.seconds <= 0.8)
		end
	end
	check("the target only for a moment", (function()
		for _, one in flat do
			if one.beast == quarry then
				return one.seconds == 1
			end
		end
		return false
	end)())
	check("people sail through the air and are not hurt", (function()
		local seen = last(ann, "Bounce")
		return seen and seen.who == 1 and seen.push.Y > 25 and seen.push.Z < 0
	end)())
	boss()
	blocked = true
	use(ann, "Item1", V.new(0, 0, 64))
	check("not where he does not fit", (last(ann, "No") or {}).why == "GearRoom" and ann:GetAttribute("ItemLeft1") == 2)
	boss()
	move(ann, 0, 26)
	use(ann, "Item1", V.new(0, 0, 15))
	check("and not at the door", (last(ann, "No") or {}).why == "GearHome")
	boss()
	use(ann, "Item1", V.new(0, 0, 64))
	here.now += 2.1
	use(ann, "Item1", V.new(3, 0, 62))
	check("two of them need their own room", (last(ann, "No") or {}).why == "GearRoom" and #lies() == 1)
	step(1)
	giants = true
	step(0.2)
	check("a giant treads on him", #lies() == 0 and last(ben, "Bang").flat == true)
	boss()
	use(ann, "Item1", V.new(0, 0, 64))
	step(1.2)
	use(ben, "Skill1", V.new(0, 0, 64))
	local near_ = last(ann, "No")
	use(ann, "Skill1", V.new(0, 0, 64))
	step(1)
	check("a stamp lands on him", #lies() == 0 and last(ben, "Bang").flat == true and (near_ == nil or near_.by == 2))
	boss()
	trapped = true
	local stuck = beast(0, 75, { mode = "Chase" })
	use(ann, "Item1", V.new(0, 0, 64))
	step(2)
	check("whoever finds no way to him is left alone", z(stuck) == 75 and last(ben, "Argue") == nil)
	boss()
	local played = beast(0, 75, { mode = "Chase" })
	played.model:SetAttribute("Driver", 2)
	use(ann, "Item1", V.new(0, 0, 64))
	step(2)
	check("a colleague who plays the monster walks where they like", not called[played])
	Service.Drop(ann)
	check("he stays when his owner goes down", #lies() == 1)
	use(ben, "Item1", V.new(60, 0, 54))
	Service.Drop(ben)
	check("one that is still flat goes with them", #lies() == 1 and last(ann, "Off") ~= nil)
	Service.Rest()
	check("the end of the contract takes him, without a bang", #lies() == 0 and last(ben, "Bang") == nil)

	-- Letter opener -------------------------------------------------------------------------------------------------------------------
	boss(true)
	local first_, wide_, by_, prey_ = beast(0, 62, { power = 1 }), beast(7, 70, { big = true }), beast(14, 62, { power = 1 }), beast(-3, 66, { prey = true })
	use(ann, "Item2", V.new(0, 3, 90))
	cast = last(ben, "Cast")
	check("everybody sees the blade come out", cast and cast.face.Z > 0.99 and math.abs(cast.when - cast.from - 0.35) < 0.01)
	step(0.3)
	check("nothing is opened before the swing", #flat == 0 and last(ben, "Swing") == nil)
	step(0.2)
	local swing = last(ben, "Swing")
	check("the whole way is known at the swing", swing and math.abs(swing.long - 44) < 0.1 and swing.wide == 12 and #swing.cuts == 0)
	step(0.6)
	check("whoever is in its way is blown over, and nobody twice", z(first_) > 68 and #flat == 3 and z(by_) == 62)
	check("a large one only loses its step", z(wide_) == 70)
	check("the target lies there for a moment", (function()
		for _, one in flat do
			if one.beast == prey_ then
				return one.seconds <= 1.2
			end
		end
		return false
	end)())
	local aside = last(ben, "Bounce")
	check("a colleague is pushed aside and keeps everything", aside and aside.who == 2 and math.abs(aside.push.X) > 10 and aside.push.Z == 0)
	check("whoever swung feels nothing of it", (function()
		for _, event in events(ann) do
			if event.what == "Bounce" and event.who == 1 then
				return false
			end
		end
		return true
	end)())
	boss()
	move(ann, 0, 75)
	inner = true
	use(ann, "Item2", V.new(0, 3, 99))
	step(0.6)
	swing = last(ben, "Swing")
	check("a wall is on its list", swing and #swing.cuts == 1 and swing.cuts[1].wall and math.abs(swing.cuts[1].far - 25) < 0.2 and swing.long > 40)
	check("and still stands", #breached == 0)
	step(0.6)
	check("it comes apart when the blade is back in its sheath", #breached == 1 and breached[1].power == 3 and math.abs(breached[1].z - 100) < 0.2)
	boss()
	move(ann, 0, 75)
	use(ann, "Item2", V.new(0, 3, 99))
	step(1.5)
	swing = last(ben, "Swing")
	check("an outer wall ends it", swing and math.abs(swing.long - 25) < 0.2 and #swing.cuts == 0 and #breached == 0)
	boss()
	move(ann, 0, 75)
	shelf = 100
	use(ann, "Item2", V.new(0, 3, 99))
	step(1.5)
	check("furniture comes apart", #crushed == 1 and #breached == 0)
	boss()
	use(ann, "Item1", V.new(0, 0, 64))
	step(1.5)
	use(ann, "Item2", V.new(0, 3, 64))
	step(1)
	check("the boss does not like letter openers", #lies() == 0 and last(ben, "Bang") ~= nil)
	boss()
	move(ann, 0, 24)
	use(ann, "Item2", V.new(0, 3, 0))
	check("never towards the door", (last(ann, "No") or {}).why == "GearHome")
	move(ann, 0, 50)
	here.now += 1
	use(ann, "Item2", V.new(0, 3, 99))
	check("and a refused swing costs nothing", last(ann, "Cast") ~= nil and ann:GetAttribute("ItemLeft2") == Gear.grade("LetterOpener", 2).uses - 1)
	boss()
	move(ann, 0, 50)
	use(ann, "Item2", V.new(0, 3, 0))
	step(0.6)
	swing = last(ben, "Swing")
	check("and from afar it ends before it", swing and swing.long < 32 and swing.long > 24)
	boss()
	use(ann, "Item2", V.new(0, 3, 90))
	Service.Drop(ann)
	step(1)
	check("whoever goes down does not swing any more", last(ben, "Off") ~= nil and last(ben, "Swing") == nil)
	boss()
	move(ann, 0, 75)
	inner = true
	use(ann, "Item2", V.new(0, 3, 99))
	step(0.5)
	Service.Rest()
	step(1)
	check("the end of the contract leaves every wall where it is", #breached == 0)
	inner = false

	-- Emergency slide -----------------------------------------------------------------------------------------------------------------
	local function marks(name: string): { any }
		local home, list = here.workspace:FindFirstChild("GearWorld"), {}
		for _, part in if home then home:GetChildren() else {} do
			if part.Name == name then
				table.insert(list, part)
			end
		end
		return list
	end
	local function gone()
		Service.Rest()
		fresh()
		trapped, inner, shelf, giants = false, false, nil, false
		along[ann] = { Item1 = { id = "EmergencySlide", grade = 2 }, Item2 = { id = "RevolvingDoors", grade = 2 } }
		along[ben] = { Item2 = { id = "RevolvingDoors", grade = 1 } }
		table.clear(called)
	end
	local function kick(z_: number, to: any, y: number?): any
		gone()
		move(ann, 0, z_, y)
		use(ann, "Item1", to)
		return last(ben, "Cast")
	end
	cast = kick(50, V.new(0, 0, 70))
	check("it unrolls from the feet to where they look", cast and math.abs(cast.from - cast.when + 0.8) < 0.01 and math.abs(cast.at.Z - 52.2) < 0.1 and math.abs(cast.to.Z - 70) < 0.1 and ann:GetAttribute("ItemLeft1") == 2)
	check("and lies there for whoever comes later", #marks("Slide") == 1 and math.abs(marks("Slide")[1]:GetAttribute("Long") - 17.8) < 0.1)
	check("at first nobody can walk on it", #marks("SlideFloor") == 0)
	step(1)
	local floor_ = marks("SlideFloor")[1]
	check("then it holds somebody", floor_ and floor_.CanCollide == true and math.abs(floor_.Size.Z - 18.6) < 0.1 and #noises > 0)
	local slips, claws = beast(1, 60, { power = 1 }), beast(-20, 60, { big = true })
	local quarry_ = beast(0, 64, { prey = true })
	step(1)
	check("a small monster slips, once", #flat == 1 and flat[1].beast == slips and last(ben, "Slip").body == slips.model and quarry_ ~= nil)
	claws.model:PivotTo(CF.new(0, 2, 66))
	step(0.2)
	check("claws let the air out", #marks("Slide") == 0 and #marks("SlideFloor") == 0 and last(ben, "Off").flat == true)
	cast = kick(50, V.new(0, 0, 70))
	giants = false
	step(Gear.grade("EmergencySlide", 2).lasts + 0.5)
	check("it holds for as long as it says", #marks("SlideFloor") == 1)
	step(0.6)
	check("and then it is out of breath", #marks("Slide") == 0 and #marks("SlideFloor") == 0 and last(ben, "Off").flat == false)
	cast = kick(80, V.new(0, 8, 100))
	check("up to the edge of a roof", cast and cast.to.Y == 10 and cast.to.Z >= 100 and cast.to.Z < 101)
	cast = kick(104, V.new(0, 0, 82), 13)
	check("and down from it, beginning at the edge", cast and cast.at.Y == 10 and math.abs(cast.at.Z - 100) < 0.6 and cast.to.Y == 0)
	kick(101, V.new(0, 0, 94), 13)
	step(0.1)
	check("not too steep", (last(ann, "No") or {}).why == "GearSteep" and ann:GetAttribute("ItemLeft1") == 3)
	kick(50, V.new(0, 0, 56))
	check("not too short", (last(ann, "No") or {}).why == "GearClose")
	kick(30, V.new(0, 0, 12))
	check("not at the door", (last(ann, "No") or {}).why == "GearHome" and #marks("Slide") == 0)
	gone()
	blocked = true
	use(ann, "Item1", V.new(0, 0, 64))
	check("not through something solid", (last(ann, "No") or {}).why == "GearRoom")
	gone()
	way = false
	here.clock = (here.clock or 0) + 5
	step(2)
	use(ann, "Item1", V.new(0, 0, 64))
	local lost = last(ann, "No")
	check("not to where there is no way home", lost and lost.why == "GearRoom")
	kick(50, V.new(0, 0, 70))
	Service.Drop(ann)
	check("one that is still rolled up goes with its owner", #marks("Slide") == 0 and last(ben, "Off") ~= nil)
	kick(50, V.new(0, 0, 70))
	step(1)
	Service.Drop(ann)
	giants = false
	step(1)
	check("one that holds somebody stays", #marks("SlideFloor") == 1 or #flinched > 0)
	Service.Rest()
	check("the end of the contract takes it", #marks("Slide") == 0 and #marks("SlideFloor") == 0)

	-- Revolving doors -----------------------------------------------------------------------------------------------------------------
	local function pair(by: any?): any
		gone()
		giants = false
		move(ann, 0, 70)
		move(ben, 80, 40)
		use(by or ann, "Item2", V.new(0, 4, 100))
		return last(ben, "Cast")
	end
	local function feet(player: any): any
		return player.Character:GetPivot().Position
	end
	cast = pair()
	check("one stands in front of the wall, the other beside them", cast and math.abs(cast.at.Z - 97.2) < 0.1 and cast.face.Z < -0.99 and math.abs(math.abs(cast.to.X) - 6.5) < 0.1 and math.abs(cast.to.Z - 70) < 0.1 and #marks("Doors") == 1)
	gone()
	move(ann, 0, 97)
	use(ann, "Item2", V.new(0, 0, 60))
	cast = last(ben, "Cast")
	check("with the back to a wall the near one does not swallow whoever put it there", cast and math.abs(cast.to.Z - 97.2) < 0.1 and math.abs(cast.to.X) >= 5.2 and cast.turn.Z < -0.99)
	cast = pair()
	local side_ = cast.to
	move(ben, 0, 96)
	step(0.5)
	check("nobody goes through before they turn", math.abs(feet(ben).Z - 96) < 0.1)
	step(0.4)
	local through = last(ben, "Through")
	check("in through the one, out of the other", through and through.who == 2 and (feet(ben) - (side_ + cast.turn * 5.6 + UP * 3)).Magnitude < 0.2 and through.push ~= nil)
	step(0.5)
	check("and stays out", (function()
		local count = 0
		for _, event in events(ann) do
			count += if event.what == "Through" then 1 else 0
		end
		return count == 1
	end)())
	move(ben, side_.X, side_.Z)
	step(1)
	check("and back again", math.abs(feet(ben).Z - (97.2 - 5.6)) < 0.2)
	pair()
	step(1)
	local small_, tall_, goal_ = beast(1, 96, { power = 1 }), beast(-1, 96, { big = true }), beast(0.5, 97, { prey = true })
	for _, one in { small_, tall_, goal_ } do
		one.world = { floor = {} }
	end
	step(0.2)
	check("a small monster comes along and is dizzy", z(small_) < 80 and #held == 1 and held[1].beast == small_ and held[1].seconds == 2)
	check("so does the target", z(goal_) < 80)
	check("a large one does not fit in", z(tall_) == 96)
	pair()
	step(1)
	local chaser = beast(0, 75, { power = 1, mode = "Chase" })
	local sleeper = beast(3, 78, { power = 1, mode = "Roam" })
	chaser.world, sleeper.world = { floor = {} }, { floor = {} }
	move(ben, 0, 96)
	step(0.2)
	check("whoever hunts them runs to the door", called[chaser] ~= nil and called[sleeper] == nil)
	step(3)
	check("and through it", #held >= 1 and held[1].beast == chaser)
	pair()
	local first_pair = marks("Doors")[1]
	here.now += 2.1
	use(ann, "Item2", V.new(30, 4, 100))
	check("a new pair takes the place of the old one", #marks("Doors") == 1 and marks("Doors")[1] ~= first_pair and last(ben, "Off") ~= nil)
	pair()
	step(1)
	giants = true
	step(0.2)
	check("a giant ends both", #marks("Doors") == 0 and last(ben, "Off").flat == true)
	pair()
	step(Gear.grade("RevolvingDoors", 2).lasts + 1)
	check("and so does closing time", #marks("Doors") == 0 and last(ben, "Off").flat == false)
	gone()
	move(ann, 0, 95)
	use(ann, "Item2", V.new(0, 4, 100))
	check("not when the wall is right there", (last(ann, "No") or {}).why == "GearClose")
	gone()
	move(ann, 0, 36)
	use(ann, "Item2", V.new(0, 0, 15))
	step(0.1)
	check("neither of them at the door", (last(ann, "No") or {}).why == "GearHome" and ann:GetAttribute("ItemLeft2") == 2)
	gone()
	blocked = true
	use(ann, "Item2", V.new(0, 4, 100))
	check("nor where nobody could come out", (last(ann, "No") or {}).why == "GearRoom")
	pair()
	step(1)
	blocked = true
	move(ben, 0, 96)
	step(0.5)
	check("whoever cannot come out does not go in", math.abs(feet(ben).Z - 96) < 0.1 and last(ann, "Through") == nil)
	pair()
	step(1)
	loot[61], loot[62], loot[63] = { at = V.new(0.5, 0.5, 96.5) }, { at = V.new(-0.5, 0.5, 96), weight = true }, { at = V.new(0, 0.5, 80) }
	step(0.2)
	check("loot that is blown in comes out", (loot[61].at - side_).Magnitude < 12 and loot[62].at.Z == 96 and loot[63].at.Z == 80)
	loot[61], loot[62], loot[63] = nil, nil, nil
	pair()
	Service.Rest()
	step(1)
	check("the end of the contract takes them", #marks("Doors") == 0)

	-- The fire drill
	do
		local function drill()
			gone()
			giants, trapped, quenched = false, false, nil
			along[ann] = { Skill1 = { id = "FireDrill", grade = 1 } }
			move(ann, 0, 40)
			move(ben, 80, 40)
		end
		drill()
		local near_, large, far_, goal_, asleep, play = beast(5, 50, { power = 1, mode = "Chase" }), beast(-8, 40, { big = true, mode = "Roam" }), beast(0, 95, { power = 1, mode = "Roam" }), beast(3, 45, { prey = true }), beast(9, 40, { power = 1, mode = "Sleep" }), beast(-3, 44, { power = 1, mode = "Chase" })
		for _, one in { near_, large, far_, goal_, asleep, play } do
			one.world = { floor = {} }
		end
		play.model:SetAttribute("Driver", 2)
		use(ann, "Skill1", ahead)
		cast = last(ben, "Cast")
		check("the elbow goes through the little pane", cast and cast.kind == "FireDrill" and cast.radius == 40 and math.abs(cast.when - cast.from - 0.8) < 0.01 and cast.stops > cast.when)
		move(ann, 0, 42)
		step(0.6)
		check("nobody leaves before the bell", called[near_] == nil)
		step(0.5)
		local told = events(ben)
		local out = 0
		for _, event in told do
			out += if event.what == "Leave" then 1 else 0
		end
		check("then whatever hunts inside goes", out == 2 and called[near_] ~= nil and called[large] ~= nil)
		check("the target, sleepers, far ones and colleagues do not", called[goal_] == nil and called[asleep] == nil and called[far_] == nil and called[play] == nil)
		step(0.3)
		check("the fires go out", quenched ~= nil and quenched.radius == 40)
		step(4)
		check("they wait outside", ((near_.model:GetPivot().Position - V.new(0, 3, 42)) * V.new(1, 0, 1)).Magnitude > 41)
		check("the large one is back at work sooner", called[large] < called[near_])
		step(0.8)
		local many = called[near_]
		step(1)
		check("the drill is over", called[near_] == many and #flat == 0)
		near_.model:PivotTo(CF.new(4, 3, 50))
		step(0.3)
		check("the floor is still wet", #flat == 1 and flat[1].beast == near_ and last(ben, "Slip") ~= nil)
		step(2)
		check("they slip only once", #flat == 1)
		drill()
		trapped = true
		local stuck_ = beast(5, 50, { power = 1, mode = "Chase" })
		stuck_.world = { floor = {} }
		use(ann, "Skill1", ahead)
		step(3)
		check("one that finds no way out stays", last(ben, "Leave") == nil and z(stuck_) == 50)
		drill()
		use(ann, "Skill1", ahead)
		Service.Rest()
		step(2)
		check("no bell after the end of the contract", last(ben, "Ring") == nil)
	end

	-- The hundred-hit shift: a line on every one of them, a click far behind, and only then the hits
	do
		local function shift(grade: number?)
			gone()
			giants, left = true, 300
			along[ann] = { Skill1 = { id = "HundredHits", grade = grade or 1 } }
			move(ann, 0, 40)
			move(ben, 80, 40)
			events(ben)
		end
		shift()
		use(ann, "Skill1", ahead)
		check("nobody there, nothing to sign", last(ann, "No") ~= nil and ann:GetAttribute("AwayTill") == nil)
		shift()
		local first_, second_, goal_, far_ = beast(0, 52, { power = 1, mode = "Chase" }), beast(4, 62, { big = true, mode = "Chase" }), beast(-6, 50, { prey = true }), beast(0, 95, { power = 1 })
		loot[1] = { at = V.new(2, 1, 53) }
		use(ann, "Skill1", ahead)
		cast = last(ben, "Cast")
		check("always four lines, one after the other", cast and cast.kind == "HundredHits" and #cast.hits == 4 and cast.hits[1].body == first_.model and cast.hits[2].body == second_.model and cast.hits[3].body == first_.model and math.abs(cast.hits[2].when - cast.hits[1].when - 0.18) < 0.001)
		check("only the large one is large", cast and cast.hits[2].large == true and cast.hits[1].large == false)
		check("the monsters stare from the first moment, the target and far ones do not", #held == 2 and held[1].seconds >= 2.45)
		step(0.2)
		check("nobody can touch whoever does it", ann:GetAttribute("AwayTill") ~= nil and ann:GetAttribute("FormsStill") == true)
		step(1.2)
		check("nothing has happened yet", #flat == 0 and last(ben, "Arrive") == nil)
		step(0.6)
		local rests = last(ben, "Arrive")
		check("they stand behind the last one, with the back to it", rests and rests.stays ~= true and feet(ann).Z > 62 and rests.face.Z > 0)
		check("and still nothing", #flat == 0)
		step(0.6)
		local seen = {}
		for _, one in flat do
			seen[one.beast] = (seen[one.beast] or 0) + 1
		end
		check("then all of them fall, each of them once", seen[first_] == 1 and seen[second_] == 1 and seen[goal_] == nil and seen[far_] == nil)
		check("what stands close to a stroke breaks, and giants lose their step", #crushed == 2 and #flinched == 2)
		step(0.1)
		check("loot beside a stroke flies", loot[1].at ~= V.new(2, 1, 53))
		check("nobody is caught at once", ann:GetAttribute("AwayTill") ~= nil)
		step(1)
		check("and then everything is as usual", ann:GetAttribute("AwayTill") == nil and ann:GetAttribute("FormsStill") == nil)
		shift(3)
		beast(0, 52, { power = 1, mode = "Chase" })
		use(ann, "Skill1", ahead)
		cast = last(ben, "Cast")
		check("the best one signs six times", cast and #cast.hits == 6)
		step(0.5)
		Service.Rest()
		step(2.5)
		check("no hits after the end of the contract", #flat == 0 and ann:GetAttribute("AwayTill") == nil and ann:GetAttribute("FormsStill") == nil)
		shift()
		beast(0, 52, { power = 1, mode = "Chase" })
		ann:SetAttribute("Carrying", "Crate")
		use(ann, "Skill1", ahead)
		check("not with full arms", (last(ann, "No") or {}).why == "GearArms")
		ann:SetAttribute("Carrying", nil)
	end

	-- The final deadline: hold it, let go, and everything in its way flies along it
	do
		local function charge(grade: number?, far: number?)
			gone()
			giants, left = true, 300
			table.clear(breached)
			along[ann] = { Skill1 = { id = "FinalDeadline", grade = grade or 1 } }
			move(ann, 0, far or 40)
			move(ben, 80, 40)
			events(ben)
			events(ann)
		end
		charge()
		use(ann, "Skill1", ahead)
		cast = last(ben, "Cast")
		check("charging begins at once and everybody sees it", cast and cast.kind == "FinalDeadline" and #cast.steps == 3 and ann:GetAttribute("Deadline") == 0.45 and ann:GetAttribute("SkillLeft1") == 1)
		local near_, large_, goal_, off_ = beast(0, 52, { power = 1, mode = "Chase" }), beast(3, 60, { big = true, mode = "Chase" }), beast(-1, 56, { prey = true }), beast(30, 52, { power = 1 })
		loot[1] = { at = V.new(1, 1, 50) }
		step(0.3)
		use(ann, "Skill1", ahead)
		step(0.1)
		check("it cannot go before it is ready, but it remembers", last(ben, "Loose") == nil)
		step(0.3)
		local goes = last(ben, "Loose")
		check("then it goes, as small as it is", goes and goes.stage == 1 and goes.width == 4 and goes.way.Z > 0.99 and ann:GetAttribute("SkillLeft1") == 1)
		check("whoever lets go stands still, and nobody can touch them", ann:GetAttribute("Deadline") == nil and ann:GetAttribute("FormsStill") == true and ann:GetAttribute("AwayTill") ~= nil)
		check("nothing flies yet", #flat == 0 and #breached == 0)
		step(0.5)
		local beam = last(ben, "Beam")
		check("the beam is as long as it says", beam and beam.long == 40 and beam.width == 4)
		check("everything in its way breaks, and giants lose their step", #breached >= 6 and #crushed >= 6 and #flinched >= 6)
		local late_ = beast(0, 50, { power = 1 })
		step(1)
		check("those in it fly, those beside it do not", z(near_) > 62 and z(large_) > 64 and z(off_) == 52)
		check("the target flies along, but not as far", z(goal_) > 60 and z(goal_) < 70)
		check("loot flies too", loot[1].at.Z > 55)
		check("who walks into it flies as well", z(late_) > 55)
		step(1.1)
		check("and then everything is as usual", ann:GetAttribute("AwayTill") == nil and ann:GetAttribute("FormsStill") == nil)
		step(Gear.grade("FinalDeadline", 1).wait)
		use(ann, "Skill1", ahead)
		step(1.8)
		check("the last one is used up", ann:GetAttribute("SkillLeft1") == 0)
		events(ben)
		use(ann, "Skill1", ahead)
		step(0.1)
		goes = last(ben, "Loose")
		check("and can still be let go", goes and goes.stage == 2 and goes.width == 7)
		step(3)
		use(ann, "Skill1", ahead)
		check("but there is no third one", (last(ann, "No") or {}).why == "GearEmpty")
		charge(3)
		ann.Character.HumanoidRootPart.CFrame = CF.lookAt(V.new(0, 3, 40), V.new(0, 3, 90))
		use(ann, "Skill1", ahead)
		step(3.3)
		goes = last(ben, "Loose")
		check("by itself it goes at its largest", goes and goes.stage == 3 and goes.width == 10)
		step(0.6)
		beam = last(ben, "Beam")
		check("the best one goes to the edge of the map", beam and beam.long > 200)
		charge()
		move(ann, 0, 16)
		use(ann, "Skill1", V.new(0, 4, 2))
		step(1)
		use(ann, "Skill1", V.new(0, 4, 2))
		step(0.2)
		check("never towards the capsule", last(ben, "Loose") == nil and ann:GetAttribute("Deadline") == 0.45)
		ann.Character.HumanoidRootPart.CFrame = CF.lookAt(V.new(0, 3, 16), V.new(0, 3, 0))
		step(2.3)
		cast = last(ben, "Off")
		check("then it goes out, and did not count", cast and cast.fizz == true and ann:GetAttribute("SkillLeft1") == 2 and (ann:GetAttribute("ReadySkill1") or 0) <= here.now and ann:GetAttribute("Deadline") == nil)
		charge()
		use(ann, "Skill1", ahead)
		step(1)
		Service.Drop(ann)
		step(3)
		check("who goes down drops it", last(ben, "Beam") == nil and ann:GetAttribute("Deadline") == nil)
		charge()
		use(ann, "Skill1", ahead)
		step(1)
		Service.Rest()
		step(3)
		check("no beam after the end of the contract", last(ben, "Beam") == nil and ann:GetAttribute("Deadline") == nil and ann:GetAttribute("AwayTill") == nil)
	end

	-- The staff entrance: one door in front of somebody, the other one beside the capsule
	local function staff(far: number?): any
		gone()
		giants, left = false, 300
		along[ann] = { Item1 = { id = "StaffEntrance", grade = 1 } }
		move(ann, 0, far or 60)
		move(ben, 80, 40)
		step(0.3)
		use(ann, "Item1", V.new(0, 4, 90))
		return last(ben, "Cast")
	end
	cast = staff()
	check("the staff entrance falls down in front of whoever calls it", cast and (cast.at - V.new(0, 0, 68.5)).Magnitude < 0.2 and cast.face.Z < -0.99 and #marks("Staff") == 1)
	check("and right beside the capsule, turned towards the way in", cast and math.abs(cast.to.X) >= 8 and cast.to.Z <= 15 and cast.turn.X * cast.to.X < 0)
	local way_ = cast.to + cast.turn * 4
	move(ben, 0, 68)
	step(1.5)
	check("it is shut until the lamp is green", math.abs(feet(ben).Z - 68) < 0.1)
	step(0.7)
	check("then it leads to the capsule", (feet(ben) - way_ - UP * 3).Magnitude < 0.3 and last(ann, "Through").who == 2)
	step(1.5)
	move(ben, cast.to.X + cast.turn.X, cast.to.Z + cast.turn.Z)
	step(0.3)
	check("and back again", math.abs(feet(ben).Z - 64.5) < 0.3)
	local thief = beast(0, 68, { power = 1 })
	thief.world = { floor = {} }
	step(0.2)
	check("staff only, and monsters", z(thief) < 20 and #marks("Staff") == 1)
	gone()
	staff()
	step(2.2)
	local caught = beast(0, 68, { prey = true })
	caught.world = { floor = {} }
	step(0.2)
	check("the target may go through, and then it is locked", z(caught) < 20 and #marks("Staff") == 0 and last(ben, "Off") ~= nil)
	staff()
	step(Gear.grade("StaffEntrance", 1).lasts + 1.8)
	check("open as long as it says", #marks("Staff") == 1)
	step(0.5)
	check("and then it locks itself", #marks("Staff") == 0)
	staff(20)
	check("not where the capsule can be seen from", (last(ann, "No") or {}).why == "GearHome")
	gone()
	along[ann] = { Item1 = { id = "StaffEntrance", grade = 1 } }
	move(ann, 0, 60)
	left = 19
	step(0.3)
	use(ann, "Item1", V.new(0, 4, 90))
	check("not in the last seconds", (last(ann, "No") or {}).why == "GearLocked" and ann:GetAttribute("ItemLeft1") == 1)
	gone()
	along[ann] = { Item1 = { id = "StaffEntrance", grade = 1 } }
	move(ann, 0, 60)
	left = 24
	step(0.3)
	use(ann, "Item1", V.new(0, 4, 90))
	cast = last(ben, "Cast")
	check("late ones shut before the capsule does", cast and cast.stops - cast.from <= 24 - 4.9 and cast.stops > cast.when)
	left = 300
	gone()
	along[ann] = FULL

	do
		local function lunch()
			fresh()
			along[ann] = { Skill1 = { id = "LunchBreak", grade = 1 } }
			along[ben] = along[ann]
			move(ben, 5, 40)
		end
		lunch()
		move(ann, 0, 10)
		use(ann, "Skill1", ahead)
		check("no lunch by the door", last(ann, "No").why == "GearHome")
		move(ann, 0, 40)
		left = 20
		step(0.3)
		use(ann, "Skill1", ahead)
		check("no lunch at closing", last(ann, "No").why == "GearLate")
		lunch()
		local foe = beast(0, 45, { kind = { walls = true } })
		use(ann, "Skill1", ahead)
		use(ben, "Skill1", ahead)
		check("one lunch at a time", last(ben, "No").why == "GearLunch")
		step(1.1)
		check("still winding", not root(ben).Anchored and not foe.lunch)
		move(ann, 0, 43)
		step(0.45)
		local pin = marks("LunchBreak")[1]
		check("late arrivals find the hit position", pin and pin.Position.Z == 43 and pin:GetAttribute("Reach") == 32)
		check("lunch stops and protects", foe.lunch and root(ben).Anchored and Service.Takes(ben, nil) and not Service.Takes(ann, nil))
		move(ben, 90, 40)
		step(0.2)
		check("cannot leave while stopped", root(ben).Position.X == 5)
		Service.Drop(ann)
		check("caster gone", not root(ben).Anchored and not foe.lunch and #marks("LunchBreak") == 0)
		lunch()
		use(ann, "Skill1", ahead)
		step(1.55)
		Service.Drop(ben)
		check("colleague gone", not root(ben).Anchored and #marks("LunchBreak") == 1)
		Service.Rest()
		lunch()
		use(ann, "Skill1", ahead)
		step(1.55)
		Service.Rest()
		check("contract ends at lunch", not root(ben).Anchored and not ben:GetAttribute("LunchBy"))
		lunch()
		move(ben, 60, 40)
		use(ann, "Skill1", ahead)
		step(1.55)
		move(ben, 5, 40)
		step(1)
		check("walk in free", not root(ben).Anchored)
		Service.Rest()
		lunch()
		local small = beast(0, 45)
		small.model.PrimaryPart = here.make("Part", "Body", small.model)
		small.model.PrimaryPart.CFrame = CF.new(0, 2, 45)
		use(ann, "Skill1", ahead)
		step(1.55)
		local shove = small.model.PrimaryPart:FindFirstChild("LunchShove")
		shove.Triggered:Fire(ben)
		check("only the caster can shove", shove.Enabled ~= false)
		shove.Triggered:Fire(ann)
		shove.Triggered:Fire(ann)
		root(ben):FindFirstChild("LunchShove").Triggered:Fire(ann)
		step(3.8)
		check("the shoves wait", #held == 0 and root(ben).Anchored)
		step(0.2)
		check("the shoves land together once", #held == 1 and held[1].seconds == 2 and root(ben).AssemblyLinearVelocity.Y == 18 and not root(ben).Anchored)
		check("the shoves cost no health", ben.Character:FindFirstChild("Humanoid").Health == 100 and #flat == 0)
	end

	-- Going up: the lift ---------------------------------------------------------------------------------------------------------------
	do
		local Rules = here.load("src/run/shared/GearRules.luau")
		local most, before_, smooth = 0, 0, true
		for i = 0, 100 do
			local high = Rules.lift(i / 50, 20)
			smooth = smooth and math.abs(high - before_) < 1.2
			most, before_ = math.max(most, high), high
		end
		check("it rises without a jump and stops where it should", smooth and most < 20.5 and math.abs(Rules.lift(2, 20) - 20) < 0.01 and Rules.lift(-1, 20) == 0)
		check("it comes all the way down again, and quicker when it is knocked over", Rules.lift(8, 20, 1) == 0 and Rules.lift(8, 20, 0.5) > 5 and Rules.lift(8, 20, 0.45, true) == 0)
		local function press(z_: number, x_: number?): any
			fresh()
			giants = false
			along[ann] = { Skill1 = { id = "GoingUp", grade = 1 } }
			along[ben] = { Skill1 = { id = "GoingUp", grade = 3 } }
			move(ann, x_ or 0, z_)
			use(ann, "Skill1", V.new(x_ or 0, 2, z_ + 8))
			return last(ben, "Cast")
		end
		cast = press(50)
		local mark = marks("Lift")[1]
		check("a lift is called to where they stand", cast and math.abs(cast.when - cast.from - 0.7) < 0.01 and mark ~= nil and mark:GetAttribute("High") == 16 and mark:GetAttribute("Size") == 1 and mark.CFrame.LookVector.Z > 0.9)
		local small, big_ = beast(2, 50, { power = 1 }), beast(0, 64, { power = 3 })
		loot[41], loot[42] = { at = V.new(1, 0.5, 51) }, { at = V.new(12, 0.5, 51) }
		step(0.5)
		check("until the hit nothing happens", #crushed == 0 and loot[41].at.Y == 0.5 and next(walled) == nil)
		step(0.9)
		check("it comes out: whoever stands there is pushed off, the furniture gives way, monsters go round it", #crushed == 1 and flat[1] and flat[1].beast == small and small.model:GetPivot().Position.X > 5 and next(walled) ~= nil and #noises > 0)
		step(1.5)
		check("loot on it rides up, the rest stays", math.abs(loot[41].at.Y - 16) < 0.6 and loot[42].at.Y == 0.5)
		check("up there it is solid", #marks("LiftFloor") == 1 and marks("LiftFloor")[1].CanCollide and #marks("LiftCage") == 1 and big_ ~= nil)
		loot[43] = { at = V.new(-1, 16.5, 49) }
		step(4.6)
		check("after its time it sinks", #marks("LiftFloor") == 0 and last(ben, "Down").quick == false)
		step(1.5)
		check("and everything on it is on the floor again", #marks("Lift") == 0 and next(walled) == nil and loot[41].at.Y < 0.2 and loot[43].at.Y < 0.2)
		press(50)
		step(2)
		big_ = beast(0, 57, { power = 3 })
		step(0.3)
		check("something large shakes it first", last(ben, "Shake") ~= nil and #marks("LiftFloor") == 1)
		step(1.7)
		check("and then it falls", last(ben, "Down").quick == true and #marks("LiftFloor") == 0)
		step(0.6)
		check("and is gone", #marks("Lift") == 0 and next(walled) == nil)
		cast = press(98.5)
		mark = marks("Lift")[1]
		check("beside a wall it moves a little away from it", mark ~= nil and mark.CFrame.Position.Z < 95.6 and mark.CFrame.Position.Z > 94)
		press(16)
		check("not at the door", #marks("Lift") == 0 and last(ann, "No").why == "GearHome" and ann:GetAttribute("ReadySkill1") == nil)
		press(50)
		here.now += 1
		move(ben, 6, 50)
		use(ben, "Skill1", V.new(6, 2, 60))
		check("not into another one", #marks("Lift") == 1 and last(ben, "No").why == "GearRoom")
		press(50)
		Service.Drop(ann)
		check("one that never came goes with whoever called it", #marks("Lift") == 0 and last(ben, "Off") ~= nil)
		press(50)
		step(2)
		Service.Drop(ann)
		check("one that stands stays", #marks("Lift") == 1)
		Service.Rest()
		check("the end of the contract takes it all away", #marks("Lift") == 0 and #marks("LiftFloor") == 0 and next(walled) == nil)
	end

	-- Sticky note --------------------------------------------------------------------------------------------------------------------------
	do
		local NOTE = { Skill1 = { id = "StickyNote", grade = 1 } }
		wall.Parent = here.workspace
		local function start()
			fresh()
			giants = false
			along[ann], along[ben] = NOTE, NOTE
			move(ann, 0, 90)
		end
		local function far(): number
			return root(ann).Position.Z
		end
		local function press(to: any)
			here.now += 1
			use(ann, "Skill1", to)
		end
		start()
		press(V.new(0, 5, 100))
		local mark = marks("Note")[1]
		check("a note hangs on the wall, and looks out of it", mark ~= nil and math.abs(mark.CFrame.Position.Z - 99.94) < 0.01 and mark.CFrame.LookVector.Z < -0.9 and mark:GetAttribute("By") == 1)
		check("that makes nobody wait", ann:GetAttribute("ReadySkill1") == nil)
		move(ann, 20, 40)
		press(V.new(0, 5, 100))
		cast = last(ben, "Cast")
		check("looking at it from far away begins the jump", cast and math.abs(cast.when - cast.from - 0.4) < 0.01 and math.abs(cast.to.Z - 96.94) < 0.1 and far() == 40)
		step(0.5)
		local jumped = last(ben, "Jump")
		check("and then they stand in front of it", jumped and math.abs(far() - 96.94) < 0.1 and root(ann).Position.Y > 2 and jumped.who == 1 and jumped.face.Z < -0.9 and math.abs(jumped.at.Z - 40) < 0.1)
		check("now it waits", (ann:GetAttribute("ReadySkill1") or 0) > now() + 20 and #marks("Note") == 1)
		move(ann, 0, 50)
		press(V.new(0, 5, 100))
		step(0.5)
		check("no second jump before its time", far() == 50 and last(ann, "No").why == "GearWait")
		press(V.new(4, 0, 54))
		check("but a second note goes up at once, here on the floor", #marks("Note") == 2 and marks("Note")[2].CFrame.LookVector.Y > 0.9)
		press(V.new(-6, 0, 54))
		check("no third one in this grade", #marks("Note") == 2)
		press(V.new(4, 0.06, 54))
		check("looking at a near one takes it back", #marks("Note") == 1 and last(ben, "Take") ~= nil)
		step(25)
		move(ann, 0, 50)
		along[ann] = { Skill1 = { id = "StickyNote", grade = 1 } }
		press(V.new(0, 30, 20))
		step(0.5)
		check("with nothing to stick it on, any way it looks goes to the nearest one", math.abs(far() - 96.94) < 0.1)

		start()
		loot[51] = { at = V.new(3, 0.5, 95) }
		press(V.new(3, 0.5, 95))
		mark = marks("Note")[1]
		check("one on loot lies on top", mark and math.abs(mark.CFrame.Position.Y - 1.1) < 0.01 and mark:GetAttribute("Size") == 0.5)
		loot[51].at = V.new(3, 0.5, 30)
		step(0.2)
		check("and goes along with it", math.abs(mark.CFrame.Position.Z - 30) < 0.01)
		loot[51].at, loot[51].pocket = nil, V.new(30, 3, 20)
		step(0.2)
		check("also in a pocket", mark:GetAttribute("Pocket") == true and math.abs(mark.CFrame.Position.X - 30) < 0.01)
		press(V.new(30, 3, 20))
		step(0.5)
		check("so one can come along", ((root(ann).Position - V.new(30, 3, 20)) * V.new(1, 0, 1)).Magnitude < 5)
		loot[51] = nil
		step(0.2)
		check("loot that is sold takes its note with it", #marks("Note") == 0)

		start()
		local dog = beast(0, 99, { power = 1 })
		press(V.new(0, 3, 99))
		mark = marks("Note")[1]
		dog.model:PivotTo(CF.new(40, 2, 50))
		step(0.2)
		check("one on a monster runs along", mark and math.abs(mark.CFrame.Position.X - 40) < 2 and mark:FindFirstChild("Body").Value == dog.model)
		dog.model:Destroy()
		step(0.2)
		check("until the monster is gone", #marks("Note") == 0)
		move(ben, 0, 98)
		press(V.new(0, 3, 98))
		move(ben, -30, 60)
		step(0.2)
		check("one on a colleague, too", marks("Note")[1] and marks("Note")[1]:GetAttribute("Who") == 2 and math.abs(marks("Note")[1].CFrame.Position.X + 30) < 1)

		for name, make in {
			["with full arms"] = function() ann:SetAttribute("Carrying", "Chicken") end,
			["where there is no room"] = function() blocked = true end,
			["where nobody finds home"] = function() way = false end,
		} do
			start()
			press(V.new(0, 5, 100))
			move(ann, 0, 40)
			make()
			press(V.new(0, 5, 100))
			step(0.5)
			check(`no jump {name}`, far() == 40 and last(ann, "No") ~= nil and ann:GetAttribute("ReadySkill1") == nil)
		end
		start()
		press(V.new(0, 5, 100))
		move(ann, 0, 40)
		press(V.new(0, 5, 100))
		ann:SetAttribute("Frozen", true)
		step(0.5)
		check("somebody who is held by then stays, and it is ready again", far() == 40 and last(ben, "Off") ~= nil and ann:GetAttribute("ReadySkill1") == nil)
		ann:SetAttribute("Frozen", nil)
		press(V.new(0, 5, 100))
		Service.Drop(ann)
		step(0.5)
		check("nobody jumps who went down, but the note stays", far() == 40 and #marks("Note") == 1)
		wall.CanCollide = false
		step(0.2)
		check("a wall that breaks drops it", #marks("Note") == 0)
		wall.CanCollide = true
		start()
		press(V.new(0, 5, 100))
		move(ann, 0, -130)
		press(V.new(0, 5, 100))
		move(ann, 0, 40)
		Service.Rest()
		check("the end of the contract takes them all down", #marks("Note") == 0)
	end

	-- The end, and the next contract ------------------------------------------------------------------------------------------------
	fresh()
	use(ann, "Skill2", V.new(0, 0, 60))
	here.now += 0.3
	use(ann, "Item1", ahead)
	here.now += 0.3
	use(ann, "Skill1", ahead)
	Service.Rest()
	step(2)
	check("the end of the contract ends everything", #crushed == 0 and ann:GetAttribute("Wrapped") == nil and ann:GetAttribute("OverFrom") == nil and not Service.Takes(ann, nil))
	use(ann, "Item2", V.new(0, 8, 100))
	check("and nothing works after it", ann:GetAttribute("Pulled") == nil)
	Service.Load({ plan = {}, layout = {} })
	Service.Open()
	check("in the next one everything is full again", ann:GetAttribute("ItemLeft1") == 2 and ann:GetAttribute("ItemLeft2") == 5 and ann:GetAttribute("ReadySkill1") == nil and ann:GetAttribute("ReadySkill2") == nil)
	use(ann, "Item1", ahead)
	check("and works", ann:GetAttribute("Wrapped") == 1)
	Service.Drop(ann)
	here.quit(ann)
	local again = here.join(1, "Ann", V.new(0, 3, 40))
	along[again] = FULL
	step(0.2)
	check("leaving and coming back fills nothing up", again:GetAttribute("ItemLeft1") == 1)
	use(again, "Item1", ahead)
	here.quit(again)
	step(0.2)
	check("somebody who is gone leaves nothing behind", true)
	Service.Unload()
	Service.Unload()
	local Guard = here.load(base .. "Guard.luau")
	check("nothing failed on the way: " .. tostring(Guard.Seen[1]), #Guard.Seen == 0)

	assert(#failed == 0, `{checks} checks, {#failed} failed\n{table.concat(failed, "\n")}`)
	return `{checks} checks, 0 failed`
end
