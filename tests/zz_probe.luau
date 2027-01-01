return function(Maze: any): string
	local theme = Maze.of("Airport").Theme
	local out, tries, worst, slow, spare = {}, 0, 0, 0, 0
	local start = os.clock()
	for seed = 1, 40 do
		local t = os.clock()
		local plan
		for try = 1, 64 do
			local why
			plan, why = Maze.attempt(seed, try, theme)
			if plan then break end
			_G.T = _G.T or {}; _G.T[why] = (_G.T[why] or 0) + 1
		end
		if not plan then for k, v in _G.T do table.insert(out, `{seed} {k} {v}`) end break end
		t = os.clock() - t
		slow = math.max(slow, t)
		tries += plan.tries
		worst = math.max(worst, plan.tries)
		if plan.seed ~= seed then spare += 1 table.insert(out, `spare for {seed}`) end
	end
	table.insert(out, `{tries / 40} tries, worst {worst}, {(os.clock() - start) / 40} s each, slowest {slow}, spare {spare}`)
	for k,v in _G.T or {} do table.insert(out, `{k} {v}`) end
	return table.concat(out, "\n")
end
