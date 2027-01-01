--!strict
return function(run: any, server: any, shop: any, maze: any)
	local Access = require(server.DepthAccess)
	local s = Access.new()
	Access.begin(s, 1, "generator", 1, 0)
	assert(not Access.accept(s, 2, "generator", 1, 4, 4))
	assert(not Access.accept(s, 1, "other", 1, 4, 4))
	Access.begin(s, 1, "generator", 1, 5)
	assert(not Access.accept(s, 1, "generator", 1, 6, 4))
	Access.begin(s, 1, "generator", 1, 7)
	assert(not Access.accept(s, 1, "generator", 2, 11, 4))
	Access.begin(s, 1, "generator", 2, 12)
	Access.cancel(s, 1, "generator")
	assert(not Access.accept(s, 1, "generator", 2, 16, 4))
	Access.begin(s, 1, "generator", 2, 17)
	assert(Access.accept(s, 1, "generator", 2, 21, 4))
	assert(not Access.accept(s, 1, "card", 2, 21.1, 0))
	-- A full hold ends just before it triggers. That used to cancel it, so nobody ever got a tool out of a cabinet.
	Access.begin(s, 1, "cabinet", 2, 30)
	Access.ended(s, 1, "cabinet", 30.35, 0.35)
	assert(Access.accept(s, 1, "cabinet", 2, 30.36, 0.35))
	Access.begin(s, 1, "cabinet", 2, 31)
	Access.ended(s, 1, "cabinet", 31.1, 0.35)
	assert(not Access.accept(s, 1, "cabinet", 2, 31.36, 0.35))
	Access.remove(s, 1)
	assert(not s.holds[1] and not s.nextUse[1])
	assert(not Access.accept(Access.new(), 1, "generator", 2, 26, 4))
	local T, D, G = require(run.Tools), require(server.DepthMap), require(server.Creatures.Grid)
	local Ledger, C = require(server.Ledger), require(run.RunConfig)
	for name, row in T.List do
		local ledger = Ledger.new(C)
		local item = Ledger.add(ledger, "Tool" .. name, 0)
		assert(Ledger.grab(ledger, item.id, 91, 2) and item.owner == 91)
		assert(Ledger.at(ledger, "Hand", 91, 2) == item)
		assert(Ledger.drop(ledger, 91, 2) == item and Ledger.ruin(ledger, item.id))
		assert(not Ledger.at(ledger, "Hand", 91, 2) and Ledger.risk(ledger) == 0)
		local s = T.new(name)
		for i = 1, math.max(3, row.uses) do
			assert(T.use(s, i * 10) == (row.uses == 0 or i <= row.uses))
			assert(not T.use(s, i * 10 + 0.1))
		end
		assert(T.new(name).left == row.uses)
		assert(not table.find(T.Order, name) or T.cabinets(83, 1, name)[1] == name)
		assert(C.Loot["Tool" .. name].value == 0 and C.Loot["Tool" .. name].odds == 0)
		assert(not T.aim(name, row.reach + 1, 1))
	end
	assert(not T.aim("Jam", 30, 0.92) and T.aim("Jam", 30, 0.995))
	for seed = 1, 500 do
		local t = T.cabinets(seed, seed % 3 + 1)
		assert(#t == seed % 3 + 1 and t[1] ~= t[2] and (not t[3] or t[2] ~= t[3] and t[1] ~= t[3]))
		if seed <= 16 then
			local layout = if seed % 2 == 0 then shop else maze
			local s = D.new(layout, layout.plan(seed), {}, seed)
			for _ in t do
				local p = D.take(s)
				assert(p.x ^ 2 + p.z ^ 2 > layout.Safe ^ 2 and G.path(s.floor, { x = 0, z = 0 }, p))
			end
		end
	end
	-- The rack: borrowed, put back, lost, and there again
	local Rack, Photos, Objectives = require(server.Rack), require(run.Photos), require(run.Objectives)
	for task, name in T.For do
		local row = T.List[name]
		assert(Objectives.List[task] and row and row.tip and #row.tip <= 32 and #row.name <= 20, task)
		assert(not table.find(T.Order, name), `{name} is both in a cabinet and on the rack`)
		for crew = 1, 4 do
			local r = Rack.new(task, crew)
			assert(#r.units == (if row.pair and crew > 2 then 2 else 1))
			assert(Rack.take(r, 1, "A") and Rack.of(r, "A") == r.units[1])
			assert(not Rack.take(r, 1, "B"))
			if r.units[2] then
				local ok, why = Rack.take(r, 2, "A")
				assert(not ok and why == "KitOne" and Rack.take(r, 2, "B"))
			end
			assert(Rack.leave(r, "A", true, 5, "deck").place == "Rack" and not Rack.of(r, "A")) -- aboard
			assert(Rack.take(r, 1, "A") and Rack.leave(r, "A", false, 10, "floor").place == "Floor")
			assert(#Rack.step(r, 10 + T.Back - 0.1) == 0 and Rack.take(r, 1, "C")) -- somebody else picked it up
			assert(#Rack.step(r, 99) == 0 and Rack.leave(r, "C", false, 100).place == "Lost") -- left the game
			assert(not Rack.take(r, 1, "A") and not Rack.leave(r, "C", false, 101))
			local back = Rack.step(r, 100 + T.Back)
			assert(#back == 1 and back[1].place == "Rack" and #Rack.step(r, 200) == 0)
			assert(not Rack.take(r, 9, "A") and not Rack.take(r, "x", "A") and not Rack.take(r, nil, "A"))
		end
		local late = Rack.new(task, 1)
		assert(Rack.grow(late, 4) == (row.pair == true) and not Rack.grow(late, 4))
		assert(T.active(name) == (row.source ~= "Room" and row.source ~= "Quick" and row.source ~= "Signal" and row.source ~= "Bonk" and row.source ~= "Glow"))
	end
	assert(#Rack.new("Swap", 4).units == 0)
	local horn = Rack.new("Guard", 1)
	Rack.take(horn, 1, "A")
	for i = 1, 3 do
		assert(T.use(horn.units[1].tool, i * 10) and not T.use(horn.units[1].tool, i * 10 + 1))
	end
	Rack.leave(horn, "A", false, 40, "floor")
	Rack.step(horn, 70)
	assert(not T.use(horn.units[1].tool, 80), "a lost horn comes back full")
	local cover = Rack.new("Deliver", 1).units[1]
	assert(not Rack.run(cover, 5) and cover.tool.left == 25)
	cover.on = true
	assert(not Rack.run(cover, 10) and not Rack.run(cover, 14.9) and Rack.run(cover, 1) and not cover.on and cover.tool.left == 0)
	assert(T.aim("Net", 20, 0.95) and not T.aim("Net", 21, 1) and not T.aim("Net", 10, 0.5))
	local before = 2
	for far = 0, 100, 5 do
		local signal = T.signal(far)
		assert(signal <= before and signal >= 0 and signal <= 1)
		before = signal
	end
	assert(T.beep(0) == nil and (T.beep(1) :: number) < 0.2 and (T.beep(0.1) :: number) > 1)
	assert(Photos.Reach == require(server.Objectives.Rules).Lens)
	assert(Photos.view(10, 5, 70) == "Ready" and Photos.view(30, 5, 70) == "Far" and Photos.view(10, 40, 70) == "Off" and Photos.view(10, 36, 70, Photos.Slack) == "Ready")
	assert(Photos.field(0 / 0) == 70 and Photos.field("x") == 70 and Photos.field(1e9) == Photos.Most and Photos.field(-4) == Photos.Least)
	assert(Photos.score(8, 0, 40, 4) > Photos.score(20, 0, 70, 4) and Photos.score(8, 0, 40, 4) > Photos.score(8, 18, 40, 4))
	for range = 1, 22 do
		local score = Photos.score(range, range, 40, 4)
		assert(score >= 0 and score <= 100)
	end
	return "Six tools against trouble, twelve on the rack, 500 rolls, 16 connected cabinet layouts"
end
