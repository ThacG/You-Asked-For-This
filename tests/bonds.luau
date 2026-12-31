--!strict
-- The friendship ribbon and tag: who is tied to whom, when the ribbon pulls, and how "it" goes round, also alone.
return function(Bonds: any, Problems: any, Contract: any, Fit: any, Blanks: any, RunText: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass then
			table.insert(failed, rule)
		end
	end
	for count = 1, 4 do
		local ids = {}
		for i = 1, count do
			ids[i] = 50 - i * 7
		end
		local with, alone = Bonds.pairs(ids)
		local tied = 0
		for id, partner in with do
			tied += 1
			check("both ends of a ribbon know it", with[partner] == id and partner ~= id)
		end
		check(`{count}: two and two, one left over at most`, tied == count - count % 2 and (alone ~= nil) == (count % 2 == 1))
	end
	check("slack at first, full at the end", Bonds.pull(5) == 0 and Bonds.pull(Bonds.Long) == 0 and Bonds.pull(Bonds.Long + 5) > 0 and Bonds.pull(Bonds.Long + Bonds.Full) == Bonds.Strong)
	check("never stronger than your own legs", Bonds.Strong < 1)
	check("far beyond its end it has let go", Bonds.pull(Bonds.Snap + 1) == 0 and not Bonds.holds(false, Bonds.Snap + 1))
	check("and holds again only once they are close", not Bonds.holds(true, Bonds.Long + 1) and Bonds.holds(true, Bonds.Long) and Bonds.holds(false, Bonds.Snap))
	local pact = Bonds.pact({ 4, 1, 3 })
	check("the pact is settled for the round", pact.with[1] == 3 and pact.with[3] == 1 and pact.alone == 4 and pact.with[4] == nil)
	local tie = Bonds.tie(nil, nil, 0)
	check("empty hands, no ribbon", tie == nil)
	tie = Bonds.tie(nil, { x = 1, y = 2, z = 3 }, 0)
	check("tied to what you carry", tie and tie.held)
	tie = Bonds.tie(tie, nil, 5)
	check("put down, it holds you there", tie and not tie.held and tie.x == 1)
	tie = Bonds.tie(tie, nil, 5 + Bonds.Stays - 0.1)
	check("for a while", tie)
	check("and then lets go", Bonds.tie(tie, nil, 5 + Bonds.Stays + 0.1) == nil)

	local function first()
		return 1
	end
	local tag = Bonds.tag(0)
	local a, b, c = { id = 1, x = 0, y = 0, z = 0 }, { id = 2, x = 30, y = 0, z = 0 }, { id = 3, x = 60, y = 0, z = 0 }
	check("somebody is it", Bonds.step(tag, 1, { a, b, c }, first) and tag.it == 1)
	check("nobody near, it stays", not Bonds.step(tag, 10, { a, b, c }, first))
	b.x = 3
	check("a touch passes it on", Bonds.step(tag, 11, { a, b, c }, first) and tag.it == 2)
	check("and not straight back", not Bonds.step(tag, 11.5, { a, b, c }, first))
	check("later it goes back", Bonds.step(tag, 11 + Bonds.Safe + 0.1, { a, b, c }, first) and tag.it == 1)
	check("it left, somebody else has it", Bonds.step(tag, 30, { b, c }, first) and tag.it == 2)
	check("nobody outside, nobody is it", Bonds.step(tag, 31, {}, first) and tag.it == nil)
	local solo = Bonds.tag(0)
	local on, turns, was = 0, 0, false
	for t = 0, 300 do
		Bonds.step(solo, t, { a }, first)
		on += if solo.it then 1 else 0
		turns += if solo.it and not was then 1 else 0
		was = solo.it ~= nil
	end
	check(`alone it comes and goes, {turns} times, {on} of 300 s`, turns >= 5 and on > 60 and on < 200)

	for _, id in { "Friendship", "Tag" } do
		check(`{id} is a problem`, Problems.Kinds[id] and table.find(Contract.twists, id) and Fit.Rows.Problems[id] and RunText.Twists[id])
	end
	for id, list in { Friendship = { "love", "friendship", "friends", "bff", "hearts" }, Tag = { "tag", "tagged" } } do
		for _, typed in list do
			local found = Blanks.match("Twist", typed)
			check(`{typed} is {id}, not {found}`, found == id)
		end
	end
	return (if #failed > 0 then "FAILED " .. table.concat(failed, "\nFAILED ") .. "\n" else "") .. `{checks - #failed} passed, {#failed} failed`
end
