--!strict
return function(Modes, Party, Run, Config, Encore)
	local party = Party.new({ MaxPlayers = 4, SetupTime = 10, BoardTime = 30, FullTime = 5 })
	Party.enter(party, 11, 0)
	assert(not Party.create(party, 22, 3, "Public", 1, false, "Quick"))
	for _, id in { "Monster", "Story", "Fake", {}, 3 } do
		assert(not Party.create(party, 11, 3, "Public", 1, false, id))
	end
	assert(Modes.find("Monster", true).unfinished and Modes.find("Story", true).unfinished)
	assert(not Party.create(party, 11, 3, "Public", 1, true, "Quick"))
	assert(Party.create(party, 11, 3, "Public", 1, false, "Quick"))
	assert(not Party.create(party, 11, 3, "Public", 2, false, "Endless"))
	assert(party.mode == "Quick")
	Party.reset(party)
	assert(party.mode == "Endless")

	local desk = { quick = function(seed)
		local offers = {}
		for i = 1, 3 do offers[i] = { depth = i, seed = seed * 10 + i, pay = i * 100 } end
		return offers
	end }
	local old = Run.new(Config, desk, "old", "Stapler", { 11 }, 1, 0)
	local saved = Run.save(old)
	saved.mode = nil
	old = Run.load(Config, desk, saved, 0)
	Run.arrive(old, 11, 0)
	assert(old.mode == Modes.Endless and Run.tick(old, 0) == "write")

	local hard = Run.new(Config, desk, "hard", "Stapler", { 11 }, 3, 0, nil, "Quick")
	Run.arrive(hard, 11, 10)
	assert(Run.tick(hard, 10) == "ballot" and not hard.endsAt and not Run.vote(hard, 11, 1, 11) and not Run.tick(hard, 40)) -- somebody is still loading
	Run.begin(hard, 16)
	assert(hard.endsAt == 26 and Run.vote(hard, 11, 1, 17) and Run.vote(hard, 11, 3, 18)) -- and a moment to change their mind
	assert(not Run.tick(hard, 20.9) and Run.tick(hard, 21) == "reveal" and hard.depth == 3)
	assert(Run.tick(hard, 28) == "travel")
	Run.ready(hard)
	assert(Run.tick(hard, 31) == "open" and Run.settleContract(hard, "wiped", false, 70))
	assert(hard.phase == "Ended" and hard.pot == 0)

	local sorry = Run.new(Config, desk, "sorry", "Stapler", { 11 }, 4, 0, nil, "Quick") -- a good excuse saves the shift, but there is no second contract
	Run.arrive(sorry, 11, 10)
	assert(Run.tick(sorry, 16) == "ballot")
	Run.begin(sorry, 16)
	assert(Run.tick(sorry, 26) == "reveal" and Run.tick(sorry, 28) == "travel")
	Run.ready(sorry)
	assert(Run.tick(sorry, 31) == "open" and Run.settleContract(sorry, "missed", false, 70, 1, true) and sorry.phase == "Excuse")
	assert(Run.excuse(sorry, true, 90) and sorry.phase == "Ended" and sorry.outcome == "Returned")

	local ids = { 11, 22, 33 }
	for shift = 1, 2 do
		local run = Run.new(Config, desk, tostring(shift), "Stapler", ids, shift, 0, nil, "Quick")
		Run.arrive(run, ids[1], 0)
		Run.arrive(run, ids[2], 0)
		assert(Run.tick(run, 6) == "ballot")
		Run.begin(run, 6)
		assert(run.endsAt == 16)
		assert(not Run.write(run, ids[1], {}, 7))
		assert(not Run.vote(run, 44, 1, 7) and not Run.vote(run, ids[1], "Deeper", 7))
		if shift == 1 then
			assert(Run.vote(run, 11, 3, 7))
			assert(not Run.leave(run, 11, 8))
			assert(Run.arrive(run, 33, 9))
			assert(Run.vote(run, 22, 3, 10) and Run.vote(run, 33, 2, 11))
		end
		if shift == 2 then -- nobody votes, so it takes the whole time
			assert(not Run.tick(run, 15.99) and not Run.vote(run, 22, 1, 16))
		end
		assert(not Run.tick(run, 13.9) and Run.tick(run, if shift == 1 then 14 else 16) == "reveal")
		local depth = if shift == 1 then 2 else 1
		assert(run.depth == depth and run.seed == shift * 10 + depth)
		assert(Run.tick(run, 18) == "travel")
		local restored = Run.load(Config, desk, Run.save(run), 18)
		assert(restored.mode == Modes.Quick and restored.sheet.seed == run.seed)
		Run.ready(run)
		assert(Run.tick(run, 21) == "open")
		assert(Run.settleContract(run, "won", false, 320))
		assert(run.phase == "Ended" and run.pot == depth * 100)
		local after = Encore.new(320, 60)
		for _, id in Run.here(run) do Encore.pick(after, id, if shift == 1 then "Again" else "Lobby") end
		ids = Encore.tick(after, Run.here(run), 321)
	end
	assert(#ids == 0)
	return "party rights, legacy tickets, late vote, tie, abstention, reload and encore"
end
