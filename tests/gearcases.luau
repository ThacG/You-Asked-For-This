--!strict
-- Cases between two things: one ability that ends while another one runs, somebody who leaves, a contract that ends in the middle, and
-- every item and ability in every grade used at random by two people. Played on the pretend server of gearservice.
return function(t: any): boolean
	local check, service, a, b, here = t.check, t.service, t.ann, t.ben, t.here
	local V, step, last, move = here.Vector3, t.step, t.last, t.move
	local gear = here.load("src/common/shared/Gear.luau")
	local ahead = V.new(0, 4.5, 90)
	local function setup(first: string, second: string?, grade: number?)
		service.Rest()
		service.Fresh()
		t.fresh()
		local slots = {}
		for i, id in { first, second :: any } do
			local row = gear.Rows[id]
			slots[(if row.kind == "Item" then "Item" else "Skill") .. i] = { id = id, grade = grade or 1 }
		end
		for _, p in { a, b } do
			t.equip(p, slots)
		end
		return function(p: any, id: string, to: any?)
			for slot, one in slots do
				if one.id == id then
					t.use(p, slot, to or ahead)
				end
			end
		end
	end
	local function body(): any
		return { Health = 100, MaxHealth = 100, TakeDamage = function(self: any, n: number) self.Health -= n end }
	end

	-- One ends, the other one goes on ------------------------------------------------------------------------------------------------
	local use = setup("OutOfOffice", "Promotion")
	use(a, "OutOfOffice")
	step(0.2)
	use(a, "Promotion")
	step(0.6)
	check("out of office gives way to a promotion and leaves its protection alone", a:GetAttribute("FormsStill") and a:GetAttribute("AwayTill") ~= nil)
	use = setup("FinalDeadline", "OutOfOffice")
	use(a, "FinalDeadline")
	step(2.9)
	use(a, "OutOfOffice")
	step(1)
	check("nor does it take away the one of the final deadline", last(a, "Loose") ~= nil and a:GetAttribute("AwayTill") ~= nil)

	use = setup("ImmortalityClause", "Termination")
	local human = body()
	human.Health = 5
	service.Damage(a, human, 50)
	t.beast(4, 60).name = "IceMan"
	step(20)
	use(a, "Termination")
	step(0.2)
	service.Answer(a, "Item2", "IceMan")
	human.Health = 100
	check("signed", last(a, "Stamp") ~= nil)
	step(1.3)
	service.Damage(a, human, 20)
	check("the wings are gone, and whoever signs is still safe", a:GetAttribute("ClauseTill") == nil and human.Health == 100)

	use = setup("Promotion")
	use(a, "Promotion")
	step(2) -- it has begun to grow at 1 s, and the film is over at 2.3 s
	check("whoever still stands there growing cannot be touched", a:GetAttribute("FormsStill") ~= nil and a:GetAttribute("AwayTill") ~= nil)
	step(0.6)
	check("and walks on after that", a:GetAttribute("FormsStill") == nil and a:GetAttribute("AwayTill") == nil and a:GetAttribute("Promoted") == 6)

	use = setup("OutOfOffice")
	a:SetAttribute("Carrying", "Ben")
	use(a, "OutOfOffice")
	step(1)
	check("nobody walks through walls with a colleague or a cupboard in their arms", last(a, "Out") == nil and a:GetAttribute("AwayTill") == nil)
	a:SetAttribute("Carrying", nil)
	use = setup("OutOfOffice")
	use(a, "OutOfOffice")
	step(0.2)
	a:SetAttribute("Carrying", "Ben")
	step(1)
	check("nor after picking one up in the last moment", last(a, "Out") == nil and a:GetAttribute("AwayTill") == nil)
	a:SetAttribute("Carrying", nil)

	-- Counting ------------------------------------------------------------------------------------------------------------------------
	local tally = here.load("src/run/server/Tally.luau")
	local was, opened = tally.open, 0
	tally.open = function() opened += 1 end
	use = setup("FinalDeadline")
	opened = 0
	use(a, "FinalDeadline")
	step(1)
	use(a, "FinalDeadline")
	step(3)
	check(`a beam is one use in the index, not {opened}`, opened == 1)
	tally.open = was

	-- A giant does not fit where a person stood -----------------------------------------------------------------------------------------
	a:SetAttribute("Skill2", "CtrlZ") -- what the real loadout says, for the log of Ctrl+Z
	for _, id in { "SwapShift", "StickyNote", "CtrlZ" } do
		use = setup("Promotion", id)
		if id == "StickyNote" then
			move(b, 0, 50)
			use(a, id, t.root(b).Position)
			step(0.3)
			move(a, 0, 60)
		end
		step(1)
		use(a, "Promotion")
		step(3)
		check("grown", a:GetAttribute("Promoted") == 6)
		move(a, 0, 60)
		step(0.1)
		move(b, 0, 80)
		local before = t.root(a).Position
		use(a, id, t.root(b).Position)
		step(1)
		check(`{id} does not put a giant where a person stood`, (t.root(a).Position - before).Magnitude < 1)
	end
	use = setup("Promotion", "SwapShift")
	use(a, "Promotion")
	step(3)
	move(b, 20, 60)
	use(b, "SwapShift", t.root(a).Position)
	step(1)
	check("nor does a colleague trade places with one", last(b, "Swap") == nil)

	use = setup("Promotion", "GrapplingStapler")
	use(a, "Promotion")
	step(3)
	move(a, 0, 70)
	use(a, "GrapplingStapler", V.new(0, 8, 100))
	check("no chain pulls a giant onto a ledge", last(a, "Pull") == nil)
	move(b, 20, 60)
	use(b, "GrapplingStapler", t.root(a).Position)
	check("and no colleague pulls one", last(b, "Pull") == nil)

	-- The door ------------------------------------------------------------------------------------------------------------------------
	for id, from in { FirmHandshake = 40, PersonalSpace = 40 } do
		use = setup(id)
		move(a, 0, from)
		local one = t.beast(0, from - 14)
		use(a, id, V.new(0, 4, 0))
		check(`{id} works from here`, last(a, "Cast") ~= nil)
		step(0.5)
		move(a, 0, from - 10)
		step(3)
		local z = one.model:GetPivot().Position.Z
		check(`{id} throws nobody to the capsule, but to {z}`, z >= 15.9 and z < from - 14)
	end

	-- Several storeys: on the map one lies 400 studs behind the other ------------------------------------------------------------------------
	local grid, creatures = here.load("src/run/server/Creatures/Grid.luau"), here.load("src/run/server/Services/CreatureService.luau")
	local was_ = { new = grid.new, nearest = grid.nearest, at = grid.at }
	local function tower(gates: any, rows: number?): any
		local open = {}
		for i = 1, 181 * (rows or 181) do
			open[i] = false
		end
		return { half = 180, side = 181, rows = rows, step = 2, blocked = open, gates = gates }
	end
	grid.Storey = t.grid.Storey
	grid.nearest, grid.at = t.grid.nearest, t.grid.at
	local reach = here.load("src/run/server/Gears/Reach.luau")
	for name, sheet in { ["one storey"] = tower(nil, nil), ["three storeys"] = tower({}, 581) } do
		grid.new = function() return sheet end
		reach.Load({ plan = {}, layout = {} })
		local x, z = reach.edge(V.new(5, 3, 50))
		check(`{name}: what is erased goes to the far end of the ground floor, not to {x}, {z}`, math.abs(math.abs(x) - 174) < 2 and math.abs(z - 354) < 2)
	end
	use = setup("FireDrill", nil, 3)
	move(a, 0, 340)
	local one, sheet = t.beast(0, 355, { mode = "Roam" }), tower({}, 581)
	one.world = { floor = sheet }
	local call, far = creatures.Call, 0
	creatures.Call = function(beast: any, x: number, z: number, near: number, dt: number): boolean?
		far = math.max(far, z)
		return call(beast, x, z, near, dt)
	end
	use(a, "FireDrill")
	step(2)
	check(`a drill sends nobody to another storey, to {far}`, far > 0 and far < 380)
	creatures.Call, grid.new, grid.nearest, grid.at = call, was_.new, was_.nearest, was_.at

	-- A shelf that tips over ---------------------------------------------------------------------------------------------------------------
	do
		local it = t.theatre(true)
		local base = "src/run/server/"
		it.services.Debris = { AddItem = function() end }
		it.stand(base .. "Services/CapsuleService.luau", { Threshold = it.CFrame.new(0, 0, 0), Contains = function() return false end })
		it.stand(base .. "Maps/ShopDress.luau", {})
		local smash = it.load(base .. "Services/SmashService.luau")
		local cara = it.join(3, "Cara", it.Vector3.new(0, 3, 105))
		local root = cara.Character:FindFirstChild("HumanoidRootPart")
		local hurt = 0
		smash.Hit = function() hurt += 1 end
		for _, mild in { false, true } do
			local home = it.make("Folder", "Thing")
			smash.Load({
				plan = { seed = 1, rooms = { { id = 1, kind = "Aisles", box = { x = 0, z = 100, w = 120, d = 120 } } }, links = {}, walls = {}, things = { { kind = "Shelf", room = 1, x = 0, z = 100, w = 12, d = 3, h = 9 } }, loot = {} },
				layout = it.load(base .. "Shop/Layout.luau"), homes = { home },
				place = function(at: any): any return it.CFrame.new(-at.X, at.Y, at.Z) end, folder = it.workspace,
			}, 1)
			smash.Mild = mild
			smash.Crush(0, 97, 6, 3)
			smash.Mild = false
			check("the shelf falls", home:GetAttribute("How") == "Topple")
			root.Position = it.Vector3.new(0, 3, home:GetAttribute("Land").Z)
			it.run(2)
			smash.Step(it.workspace:GetServerTimeNow())
			check(if mild then "one that a colleague has tipped over hurts nobody" else "a shelf hurts whoever stands under it", hurt == 1)
		end
		local mild = here.load("src/run/server/Services/SmashService.luau")
		local crush, told = mild.Crush, nil
		mild.Crush = function(...)
			told = mild.Mild
			crush(...)
		end
		use = setup("PersonalSpace")
		use(a, "PersonalSpace")
		step(2)
		check("and that goes for items and abilities", told == true and mild.Mild == false)
		mild.Crush = crush
	end

	-- At random ----------------------------------------------------------------------------------------------------------------------
	local ids = {}
	for _, row in gear.List do
		table.insert(ids, row.id)
	end
	local random = Random.new(7)
	local function clean(what: string)
		for _, p in { a, b } do
			for _, name in { "AwayTill", "FormsStill", "Promoted", "Deadline", "LunchBy", "Stuck", "Pulled", "Wrapped", "OverFrom", "EspFrom", "PaperFrom", "ClauseTill" } do
				check(`{what} leaves {name}`, p:GetAttribute(name) == nil)
			end
			check(`{what} leaves somebody small`, p.Character:GetScale() == 1)
			check(`{what} leaves nobody anchored`, not t.root(p).Anchored)
		end
		local world = here.workspace:FindFirstChild("GearWorld")
		check(`{what} leaves nothing lying there`, world == nil or #world:GetChildren() == 0)
	end
	local guard = here.load("src/run/server/Guard.luau")
	for round = 1, 400 do
		local one, two = ids[random:NextInteger(1, #ids)], ids[random:NextInteger(1, #ids)]
		local grade = random:NextInteger(1, 3)
		service.Fresh()
		t.fresh()
		local function slots(x: string, y: string): any
			return { [(if gear.Rows[x].kind == "Item" then "Item" else "Skill") .. 1] = { id = x, grade = grade }, [(if gear.Rows[y].kind == "Item" then "Item" else "Skill") .. 2] = { id = y, grade = grade } }
		end
		t.equip(a, slots(one, two))
		t.equip(b, slots(two, one))
		for i = 1, 4 do
			local beast = t.beast(random:NextNumber(-20, 20), random:NextNumber(45, 90), { prey = i == 4 or nil, big = i == 3 or nil, mode = "Chase", kind = if i == 2 then {} else nil })
			beast.name, beast.world = ({ "IceMan", "Robot", "Dinosaur", "Chicken" })[i], { floor = {} }
		end
		for i = 1, 6 do
			t.loot[i] = { at = V.new(random:NextNumber(-20, 20), 0.5, random:NextNumber(40, 90)), heavy = i == 6, value = 10 }
		end
		move(a, 0, 45)
		move(b, 5, 60)
		local name = `{one}, {two}, grade {grade}, round {round}`
		for _ = 1, random:NextInteger(3, 30) do
			local p, other = a, b
			if random:NextNumber() < 0.5 then
				p, other = b, a
			end
			local dice = random:NextNumber()
			if dice < 0.45 then
				local to = if random:NextNumber() < 0.4 then t.root(other).Position + V.new(0.1, 0, 0.1) else V.new(random:NextNumber(-30, 30), random:NextNumber(0, 10), random:NextNumber(30, 100))
				for slot in slots(one, two) do
					t.use(p, slot, to)
					service.Answer(p, slot, "IceMan")
					here.now += 0.16
				end
			elseif dice < 0.55 then
				service.Damage(p, body(), random:NextNumber(5, 120))
				service.Takes(p, V.new(0, 0, 1))
			elseif dice < 0.62 then
				service.Drop(p)
			elseif dice < 0.7 then
				move(p, random:NextNumber(-30, 30), random:NextNumber(-8, 90))
			elseif dice < 0.74 then
				t.loot[random:NextInteger(1, 6)].at = nil
			end
			step(random:NextNumber(0.1, 2.5))
			check(`{name}: {tostring(guard.Seen[1])}`, #guard.Seen == 0)
		end
		service.Rest()
		clean(name)
		if #guard.Seen > 0 then
			break
		end
	end

	-- Somebody leaves the game for good. Last, because nobody comes back ------------------------------------------------------------------
	use = setup("OutOfOffice")
	table.clear(t.loot)
	move(b, 0, 40)
	t.loot[1] = { at = V.new(0, 1, 55) }
	use(b, "OutOfOffice", t.loot[1].at)
	step(8)
	check("it lies in the drawer, also when its owner is back", t.loot[1].at == nil and not b:GetAttribute("AwayTill"))
	service.Drop(b)
	here.quit(b)
	step(0.5)
	local at = t.loot[1].at
	check("whoever leaves the game leaves what they filed to the others", at ~= nil and math.abs(at.Z - 40) < 3)
	return true
end
