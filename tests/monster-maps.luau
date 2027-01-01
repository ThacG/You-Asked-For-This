--!strict
return function(M, shop, beach, Grid, Kinds)
	for _, layout in { shop, beach } do
		local plan = layout.plan(27)
		for _, kind in M.Names do
			local move, row = M.Moves[kind], Kinds.List[kind]
			if row then assert(move.pace == row.run and move.reach == row.attack.reach and move.attack == row.attack.why) end
			local floor = Grid.new(layout, plan, if row then row.body else 6)
			local spawn = Grid.at(floor, assert(Grid.nearest(floor, plan.hunter.x, plan.hunter.z)))
			for count = 2, 4 do
				local ids = { 1, 2, 3, 4 }
				while #ids > count do table.remove(ids) end
				local s = M.new(ids, count)
				for turn = 1, count do
					assert(M.deal(s, ids, 0))
					s.kind = kind
					M.open(s, 10)
					local at = table.clone(spawn)
					for t = 1, 240 do
						M.step(s, t+10, ids, t > 200)
						local go = M.input(s, s.owner, turn, 1, 0, "Move", t+10)
						if go then
							M.walk(Grid, floor, at, math.sin(t/10), math.cos(t/10), M.speed(s, t+10))
						end
						assert(Grid.open(floor, at.x, at.z))
					end
					M.finish(s, true, {pay = 100}, 100, ids)
					assert(s.off == 200)
				end
			end
		end
	end
	return "90 rounds on the supermarket and beach grids"
end
