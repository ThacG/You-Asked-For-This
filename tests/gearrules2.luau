--!strict
return function(t: any): boolean
	local check, service, a, b = t.check, t.service, t.ann, t.ben
	local V, step, last, move = t.here.Vector3, t.step, t.last, t.move
	local gear = t.here.load("src/common/shared/Gear.luau")
	local ahead = V.new(0, 4.5, 90)
	local enabled = {} :: { [string]: boolean }
	local function setup(id: string, grade: number?)
		service.Fresh()
		t.fresh()
		local row = gear.Rows[id]
		if not enabled[id] then
			check(id .. " starts disabled", not row.ready or id ~= "ConflictOfInterest")
			enabled[id] = true
		end
		row.ready = true
		local slot = if row.kind == "Item" then "Item1" else "Skill1"
		for _, p in { a, b } do
			t.equip(p, { [slot] = { id = id, grade = grade or 1 } })
		end
		return function(p: any, to: any?) t.use(p, slot, to or ahead) end
	end

	local use = setup("ImmortalityClause")
	use(a)
	check("automatic only", last(a, "No").why == "GearItself")
	local h = { Health = 10, MaxHealth = 100, TakeDamage = function(self: any, n: number) self.Health -= n end }
	t.beast(0, 45)
	service.Damage(a, h, 10)
	check("saved before going down", h.Health == 100 and #t.flat == 1 and #t.flinched == 0 and a:GetAttribute("ItemLeft1") == 0 and a:GetAttribute("FormsStill"))
	service.Damage(a, h, 50)
	check("one second safe", h.Health == 100)
	step(1.1)
	check("who is near stumbles back when the wings open", #t.flinched == 1 and #t.flat == 2)
	service.Damage(a, h, 50)
	check("and safe until they stand again", h.Health == 100)
	step(1.3)
	check("then they can walk", not a:GetAttribute("FormsStill"))
	service.Damage(a, h, 50)
	check("half afterwards", h.Health == 75 and t.here.load("src/run/shared/GearRules.luau").legs(a, t.now()) == 1.2)
	service.Drop(a)
	check("drop", not a:GetAttribute("ClauseTill"))
	move(b, 0, -1)
	service.Damage(b, h, 75)
	check("no rescue inside", h.Health == 0)
	move(b, 0, 40)
	h.Health = 1
	service.Damage(b, h, 1)
	check("each has one", h.Health == 100)
	service.Rest()
	check("rest", not b:GetAttribute("ClauseTill"))
	t.fresh()
	t.equip(a, { Item1 = { id = "ImmortalityClause", grade = 1 } })
	service.Damage(a, h, 100)
	check("once across contracts", h.Health == 0)
	use = setup("Termination", 3)
	local function answer(p: any, name: any)
		service.Answer(p, "Item1", name)
	end
	local near, far = t.beast(1, 40), t.beast(15, 40)
	near.name, far.name = "IceMan", "IceMan"
	t.beast(2, 40, { big = true }).name = "Boss"
	t.beast(3, 40, { prey = true }).name = "Prey"
	use(a)
	check("private and eligible", #last(a, "Form").kinds == 1 and not last(b, "Form"))
	answer(a, "IceMan")
	check("same rate", not last(a, "Stamp"))
	for _, name in { false, {}, string.rep("x", 65), "Boss", "Prey", "Absent" } do
		step(0.2)
		answer(a, name)
	end
	check("bad names free", not last(a, "Stamp") and a:GetAttribute("ItemLeft1") == 1)
	step(0.2)
	answer(a, " Ice MAN ")
	check("nearest", last(a, "Stamp").body == near.model and not near.departing)
	check("everybody can see how long", near.model:GetAttribute("NoticeTill") == t.now() + 28 and near.model:GetAttribute("NoticeName") == "IceMan")
	check("whoever signs stands still", a:GetAttribute("FormsStill") == true)
	local whole = { Health = 100, MaxHealth = 100, TakeDamage = function(self: any, n: number) self.Health -= n end }
	service.Damage(a, whole, 10)
	check("and is safe", whole.Health == 100)
	use(b)
	step(0.2)
	answer(b, "iceman")
	check("next free", last(a, "Stamp").body == far.model)
	step(2.5)
	check("then they can walk again", not a:GetAttribute("FormsStill"))
	step(25.5)
	check("leave", near.departing and far.departing and not near.model:GetAttribute("NoticeTill"))
	check("a way out", last(a, "Leave").way.Magnitude > 0.99)
	service.Drop(b)
	check("drop cancels", not far.departing)
	step(4.1)
	check("only one leaves", near.gone and not far.gone)
	use(a)
	check("spent", last(a, "No").why == "GearOver")
	use = setup("Termination")
	t.beast(5, 40).name = "IceMan"
	use(a)
	step(15.1)
	answer(a, "IceMan")
	check("form expired", not last(a, "Stamp") and a:GetAttribute("ItemLeft1") == 1)
	step(0.2)
	use(a)
	step(0.2)
	answer(a, "IceMan")
	service.Rest()
	check("cancel pending", last(a, "Off") ~= nil)
	use = setup("OutOfOffice")
	a:SetAttribute("HasTarget", true)
	use(a)
	local meets = t.here.services.PhysicsService.Pairs
	check("not with target", last(a, "No").why == "GearArms")
	a:SetAttribute("HasTarget", nil)
	step(0.2)
	t.loot[1] = { at = V.new(0, 1, 55) }
	t.loot[2] = { at = V.new(0, 1, 50), heavy = true }
	use(a, t.loot[1].at)
	step(0.4)
	check("windup", not a:GetAttribute("AwayTill") and t.loot[1].at)
	step(0.3)
	check("meets only its own floor", meets["Away AwayFloor"] == true and meets["Away Default"] == false and meets["AwayFloor Default"] == false)
	local went = last(a, "Out")
	check("says who is near and how long", type(went.near) == "table" and went.stops == a:GetAttribute("AwayTill"))
	check("file light only", a:GetAttribute("AwayTill") and service.Takes(a) and not t.loot[1].at and t.loot[2].at)
	move(a, 0, -5)
	step(0.2)
	check("outside capsule", t.root(a).Position.Z > 0)
	step(4)
	check("back", not a:GetAttribute("AwayTill") and last(a, "Back").id == 1)
	use(a)
	check("cooldown", last(a, "No").why == "GearWait")
	t.here.now += 85
	use(a)
	check("file returned", t.loot[1].at and last(a, "Spit").id == 1)
	service.Drop(a)
	step(1)
	check("interrupted", not a:GetAttribute("AwayTill"))
	use(b)
	step(1)
	service.Rest()
	check("away cleared", not b:GetAttribute("AwayTill"))
	use = setup("Promotion")
	move(a, 0, 20)
	use(a)
	check("door", last(a, "No").why == "GearHome")
	move(a, 0, 40)
	step(0.2)
	local ray = t.here.ray
	t.here.ray = function(from: any, go: any)
		if go.Y > 0 then return { Position = V.new(0, 9, 40) } end
		return ray(from, go)
	end
	use(a)
	check("low roof", last(a, "No").why == "GearRoom")
	t.here.ray = ray
	step(0.2)
	move(b, 2, 40)
	local target = t.beast(0, 40, { prey = true })
	t.beast(1, 40)
	t.loot[3] = { at = V.new(0, 1, 40) }
	use(a)
	check("stands still and safe while growing", a:GetAttribute("FormsStill") and a:GetAttribute("AwayTill") and a.Character:GetScale() == 1)
	step(1.1)
	check("grow", a.Character:GetScale() == 6 and a:GetAttribute("Promoted") == 6)
	check("impact", #t.flat == 1 and t.flat[1].seconds == 3 and target.bounce and last(a, "Bounce") and t.loot[3].hop)
	step(1.4)
	check("walks again", not a:GetAttribute("FormsStill") and not a:GetAttribute("AwayTill"))
	move(a, 0, 59)
	step(0.2)
	check("stride", last(a, "Step").foot == 2 and #t.crushed == 2)
	use(a)
	check("one use", last(a, "No").why == "GearEmpty")
	move(a, 0, 25)
	step(0.3)
	check("shrink early", last(a, "Shrink") and a:GetAttribute("Promoted") < 6)
	step(1.6)
	check("restored", a.Character:GetScale() == 1 and not a:GetAttribute("Promoted"))
	use = setup("Promotion", 3)
	use(a)
	use(b)
	step(1.1)
	service.Drop(a)
	check("individual drop", a.Character:GetScale() == 1 and b.Character:GetScale() == 6)
	service.Rest()
	check("both restored", b.Character:GetScale() == 1)
	use = setup("ConflictOfInterest")
	move(a, 0, 10)
	use(a)
	check("door protected", last(a, "No").why == "GearHome")
	step(0.2)
	move(a, 0, 40)
	use(a, V.new(0, 50, 40))
	check("no vertical", last(a, "No").why == "GearSteep")
	step(0.2)
	move(b, 1, 60)
	local hunter = t.beast(0, 55)
	local prey = t.beast(0, 65, { prey = true })
	t.loot[1] = { at = V.new(0, 1, 110), value = 123 }
	t.loot[2] = { at = V.new(10, 1, 110), value = 20 }
	t.late()
	use(a)
	step(1.8)
	check("still winding up", not last(a, "Roll") and a:GetAttribute("FormsStill"))
	step(2.6)
	local sent = {} :: { [string]: any }
	for _, event in t.events(a) do sent[event.what] = event end
	check("full path", not a:GetAttribute("FormsStill") and sent.Roll.far == 90 and sent.Off.at.Z == 133)
	check("through wall", t.loot[1].lost and not t.loot[2].lost and sent.Gone.pay == 123 and #t.breached > 0)
	check("monster delayed", t.held[1].beast == hunter and t.held[1].seconds == 20)
	check("target kept", sent.Fly.body == prey.model)
	check("late hop", sent.Bounce.push.X == 0)
	t.here.now += 130
	use(a, V.new(0, 3, 0))
	step(3)
	local stop = last(a, "Off").at.Z
	check("stops before door", stop >= 20.5 and stop < 22)
	use(a)
	check("two uses", last(a, "No").why == "GearEmpty")
	use = setup("ConflictOfInterest", 3)
	use(a)
	service.Drop(a)
	step(2)
	check("cancel before roll", not last(a, "Roll"))
	use(b)
	step(2)
	service.Rest()
	local count = #t.crushed
	service.Open()
	step(2)
	check("clear rolling", #t.crushed == count and last(a, "Off"))
	local body = t.here.load("src/run/server/Body.luau")
	local rules = t.here.load("src/run/shared/GearRules.luau")
	use = setup("OutOfOffice", 3)
	t.loot[1] = { at = V.new(0, 1, 75) }
	use(a, t.loot[1].at)
	step(0.7)
	check("no hands or targeting", body.full(a) and not body.exposed(a) and not body.near(a, t.root(a).Position, 5) and rules.held(a, t.now()))
	check("file range", t.loot[1].at and a:GetAttribute("AwayTill") - t.now() > 5.8)
	h.Health = 40
	service.Damage(a, h, 10)
	check("away no damage", h.Health == 40)
	move(a, 205, 40)
	step(0.2)
	check("map edge", t.root(a).Position.X == 0)
	local box = t.here.box
	t.here.box = function(cf: any)
		if math.abs(cf.Position.X - 4) < 1 then
			return { { CanCollide = true, FindFirstAncestorOfClass = function() return nil end } }
		end
		return {}
	end
	move(a, 4, 40)
	step(6)
	check("out of solid on return", math.abs(t.root(a).Position.X - 4) >= 1 and body.exposed(a))
	t.here.box = box

	use = setup("Promotion", 2)
	t.here.ray = function(from: any, go: any)
		if go.Y > 0 then return { Position = V.new(0, 16, 40) } end
		return ray(from, go)
	end
	use(a)
	step(1.2)
	check("indoor height", math.abs(a.Character:GetScale() - 2.88) < 0.01 and body.full(a))
	local old = a.Character
	a.Character = nil
	step(0.2)
	check("lost character", old:GetScale() == 1 and not body.full(a))
	a.Character = old
	t.here.ray = ray
	use(b)
	step(10.2)
	check("grade two time", last(b, "Shrink") and b.Character:GetScale() > 1)
	step(1.6)
	check("natural end", b.Character:GetScale() == 1)

	use = setup("ImmortalityClause", 3)
	h.Health = 5
	service.Damage(a, h, 5)
	step(1.2)
	a:SetAttribute("OverFrom", t.now() - 1)
	a:SetAttribute("OverUntil", t.now() + 1)
	a:SetAttribute("OverFast", 1.5)
	check("faster wins", rules.legs(a, t.now()) == 1.5)
	step(29.5)
	check("wings last thirty", rules.running(a, t.now()))
	step(0.5)
	check("wings expire", not rules.running(a, t.now()) and last(a, "Off"))
	service.Rest()
	h.Health = 5
	service.Damage(b, h, 5)
	check("closed contract cannot save", h.Health == 0)

	use = setup("Termination")
	local huge = t.beast(1, 40)
	huge.name = "HugeOne"
	huge.model:SetAttribute("Size", "Huge")
	local driver = t.beast(2, 40)
	driver.name = "Driver"
	local creatures = t.here.load("src/run/server/Services/CreatureService.luau")
	creatures.Driver, creatures.First = true, function() return driver end
	use(a)
	check("driver and huge immune", #last(a, "Form").kinds == 0)
	step(0.3)
	answer(a, "Driver")
	check("cannot type driver", last(a, "No").why == "GearName")
	creatures.Driver = nil
	service.Drop(a)
	step(0.3)
	answer(a, "Driver")
	check("no stale form", last(a, "No").why == "GearNot")
	use = setup("ConflictOfInterest", 2)
	move(a, 175, 40)
	use(a, V.new(300, 3, 40))
	step(2.6)
	check("edge cuts path", last(a, "Off").at.X == 200)
	use(b)
	step(1.7)
	service.Drop(b)
	check("release forms", not b:GetAttribute("FormsStill"))
	for id in enabled do gear.Rows[id].ready = false end
	return true
end
