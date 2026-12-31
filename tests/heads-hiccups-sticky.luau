--!strict
-- Giant heads, hiccups and sticky: the rules of Ailments and that all three are wired up.
return function(M: { Ailments: any, Fit: any, Blanks: any, Problems: any, RunText: any, Contract: any }): string
	local Ailments, Fit, Blanks = M.Ailments, M.Fit, M.Blanks
	local log, failed, passed = {}, 0, 0
	local function test(name: string, run: () -> ())
		local ok, err = pcall(run)
		if ok then
			passed += 1
		else
			failed += 1
			table.insert(log, `{name}: {err}`)
		end
	end
	local function eq(a: any, b: any)
		if a ~= b then
			error(`got {a}, wanted {b}`, 2)
		end
	end
	test("heads grow slowly, pass doors for two minutes and stop growing", function()
		eq(Ailments.head(0), 1)
		assert(Ailments.head(60) > 1.2 and Ailments.head(60) < Ailments.Head.door)
		assert(Ailments.head(145) >= Ailments.Head.door - 1e-6)
		eq(Ailments.head(3600), Ailments.Head.most)
		local before = 1
		for t = 0, 600, 5 do
			local now = Ailments.head(t)
			assert(now >= before and now - before <= 0.051)
			before = now
		end
	end)
	test("a door stops only a big upright head on the way in", function()
		eq(Ailments.bars(1.8, false, 0, -1, 6), true)
		eq(Ailments.bars(1.5, false, 0, -1, 6), false) -- small enough
		eq(Ailments.bars(1.8, true, 0, -1, 6), false) -- sneaking
		eq(Ailments.bars(2.2, false, 0, 1, 6), false) -- inside: nobody is held there
		eq(Ailments.bars(2.2, false, 4, -1, 6), false) -- beside the opening
		eq(Ailments.bars(2.2, false, 0, -5, 6), false)
		local inward = Vector3.new(0, 0, 1)
		eq(Ailments.barred(Vector3.new(0, 0, 1), inward).Magnitude, 0)
		eq(Ailments.barred(Vector3.new(0, 0, -1), inward).Z, -1) -- out always works
		eq(Ailments.barred(Vector3.new(1, 0, 1), inward).X, 1)
	end)
	test("a big head is seen a little further", function()
		eq(Ailments.seen(1), 1)
		assert(Ailments.seen(Ailments.Head.most) > 1.1 and Ailments.seen(Ailments.Head.most) <= 1.3)
	end)
	test("hiccups come unevenly, always warned, and standing still stops them", function()
		local row = Ailments.Hiccup
		local random = Random.new(4)
		local mine = Ailments.hic(0, random)
		local warnedAt, hops, last, gaps = nil :: number?, 0, 0, {}
		for i = 1, 2400 do
			local now = i * 0.05
			local what = Ailments.hiccup(mine, now, 16, random)
			if what == "Warn" then
				warnedAt = now
			elseif what == "Hop" then
				assert(warnedAt and now - warnedAt >= row.warn - 1e-6, "no warning")
				assert(now - last >= row.least - 0.1 and (hops == 0 or now - last <= row.most + 0.6), "odd gap")
				gaps[math.floor(now - last)] = true
				warnedAt, hops, last = nil, hops + 1, now
			end
		end
		assert(hops >= 10 and next(gaps, next(gaps)), "too regular")
		local cured: number? = nil
		for i = 1, 100 do
			if Ailments.hiccup(mine, 200 + i * 0.05, 0, random) == "Cured" then
				cured = 200 + i * 0.05
				break
			end
		end
		assert(cured and math.abs(cured - 203.05) < 0.1, "three seconds")
		for t = cured, cured + row.rest - 0.1, 0.1 do
			eq(Ailments.hiccup(mine, t, 16, random), nil)
		end
		assert(mine.nextAt >= cured + row.rest + row.least)
	end)
	test("litter slows and rattles, four at most", function()
		eq(Ailments.legs(nil), 1); eq(Ailments.loud(0), 1)
		eq(Ailments.legs(9), Ailments.legs(4)); assert(Ailments.legs(4) >= 0.7 and Ailments.legs(4) < 0.85)
		assert(Ailments.loud(4) > 1.3 and Ailments.loud(4) < 1.7)
		assert(Ailments.Sticky.jump > Ailments.Hiccup.hop, "a hiccup is no jump")
		-- A jump is noticed however late the server looks, climbing a hill or a hiccup is not one.
		for _, step in { 0.1, 0.15, 0.2, 0.25 } do
			for late = 0, step - 0.01, 0.02 do
				local trail, seen = {}, false
				Ailments.jumped(trail, 0, 0, 0)
				for at = late, 0.51, step do
					seen = Ailments.jumped(trail, at, 50 * at - 98.1 * at * at, 50 - 196.2 * at) or seen
				end
				assert(seen, `a jump is missed when looked at every {step} s, {late} s late`)
			end
			local hill, hop = {}, {}
			for at = 0, 4, step do
				assert(not Ailments.jumped(hill, at, 11.5 * at, 11.5), "running up a hill is no jump")
				local since, up = at % 1, Ailments.Hiccup.hop
				assert(not Ailments.jumped(hop, at, math.max(0, up * since - 98.1 * since * since), up - 196.2 * since), "a hiccup shakes nothing off")
			end
		end
	end)
	test("all three are rows everywhere, fit and are found by their words", function()
		for _, id in { "GiantHeads", "Hiccups", "Sticky" } do
			assert(table.find(M.Contract.twists, id), id)
			assert(M.Problems.Kinds[id] and M.RunText.Twists[id], id)
			assert(#M.RunText.Twists[id].short <= 36 and #M.RunText.Twists[id].tip <= 48, id .. " text")
			assert(Fit.problem("Supermarket", id, {}), id)
		end
		eq(Fit.problem("School", "GiantHeads", { "Tiny" }), false)
		eq(Fit.problem("School", "Sticky", { "Slippery" }), false)
		for word, want in { bighead = "GiantHeads", bigheads = "GiantHeads", bobblehead = "GiantHeads", hugehead = "GiantHeads", balloonhead = "GiantHeads", inflatedheads = "GiantHeads",
			hiccup = "Hiccups", hiccups = "Hiccups", burps = "Hiccups", glue = "Sticky", honey = "Sticky", gum = "Sticky", stickyfloor = "Sticky", slimefloor = "Sticky", balloons = "LowGravity" } do
			eq(Blanks.match("Twist", word), want)
		end
		eq(Blanks.clean("big heads", "Twist"), "big") -- the form joins it while typing: big, then bigheads
		eq(Blanks.clean("bigheads", "Twist"), "bigheads")
	end)
	table.insert(log, `{passed} passed, {failed} failed`)
	local text = table.concat(log, "\n")
	if failed > 0 then
		error(text)
	end
	return text
end
