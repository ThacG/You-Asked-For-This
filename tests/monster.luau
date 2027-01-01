--!strict
return function(M, Run, Desk, Contract, Config, Blanks, Fit, Party)
	local desk = Desk.new(Contract, Config, Blanks, Fit)
	desk.monster = { compose = desk.compose, xp = function() return 100 end }
	local party = Party.new({ MaxPlayers = 4, SetupTime = 5, BoardTime = 12, FullTime = 1 })
	Party.enter(party, 11, 0)
	assert(not Party.create(party, 11, 1, "Public", 0, false, "Monster", true))
	assert(Party.create(party, 11, 2, "Public", 0, false, "Monster", true))
	assert(not Party.startNow(party, 11, 1))
	for count = 2, 4 do
		local ids = {}
		for i = 1, count do table.insert(ids, i) end
		for seed = 1, 40 do
			local r = Run.new(Config, desk, "practice", "Stapler", ids, seed, 0, nil, "Monster")
			local s = r.shift
			assert(s.turn == 0 and s.order[1] == M.new(ids, seed).order[1])
			for _, id in ids do Run.arrive(r, id, 0) end
			local function reconnect()
				for _, id in ids do
					assert(not Run.leave(r, id, 0))
					assert(Run.arrive(r, id, 0))
				end
			end
			reconnect()
			local now, seen = 0, {}
			for turn = 1, count do
				assert(Run.tick(r, now) == "pick")
				assert((r.endsAt == nil) == (turn == 1)) -- the first choice waits for everybody who still loads
				if turn == 1 then
					assert(not Run.tick(r, now + 50))
					Run.begin(r, now)
				end
				reconnect()
				assert(not seen[s.owner] and s.cards[1] ~= s.cards[2] and s.cards[2] ~= s.cards[3])
				seen[s.owner] = true
				assert(not Run.vote(r, s.order[turn % count + 1], 1, now))
				assert(not Run.vote(r, s.owner, {}, now) and not Run.vote(r, s.owner, 2, now+10))
				if turn > 1 then assert(Run.vote(r, s.owner, 3, now+9)) end
				assert(Run.tick(r, now+10) == "reveal")
				assert(s.kind == s.cards[if turn == 1 then 1 else 3] and r.sheet.monster.id == s.kind and r.sheet.monster.form ~= "Outside", s.kind)
				assert(r.sheet.seconds == 240)
				reconnect()
				assert(Run.tick(r, now+13) == "travel")
				reconnect()
				local restored = Run.load(Config, desk, Run.save(r), now)
				assert(restored.shift.owner == s.owner and restored.mode.id == "Monster")
				Run.ready(r)
				now = r.endsAt
				assert(Run.tick(r, now) == "open")
				reconnect()
				local owner = s.owner
				assert(not M.input(s, owner, turn, 1, 0, "Attack", now+19))
				for _, value in { math.huge, 0/0, {}, "1", 2 } do
					assert(not M.input(s, owner, turn, value, 0, "Move", now+21))
				end
				assert(not M.input(s, owner, turn-1, 0, 0, "Attack", now+21))
				assert(not M.input(s, 55, turn, 0, 0, "Attack", now+21))
				assert(not M.input(s, owner, turn, 0, 0, "Hit", now+21))
				assert(M.input(s, owner, turn, 1, 0, "Special", now+21))
				assert(not M.input(s, owner, turn, 1, 0, "Special", now+22))
				assert(M.input(s, owner, turn, 1, 0, "Attack", now+23))
				assert(not M.input(s, owner, turn, 1, 0, "Attack", now+24))
				local before = s.scores[tostring(owner)]
				M.step(s, now+100, ids, false)
				M.caught(s)
				M.step(s, now+240, ids, true)
				assert(s.scores[tostring(owner)] == before + 145)
				assert(Run.settleContract(r, if turn == 1 then "missed" else "won", true, now+240))
				if turn < count then assert(r.phase == "Break") reconnect() end
				now += 246
			end
			assert(r.phase == "Ended" and s.winner)
			for _, id in ids do assert(seen[id] and s.pay[tostring(id)] > 0 and s.xp[tostring(id)] == 80 * count) end
		end
	end
	assert(not M.revive(15, 14.99, false, false) and M.revive(15, 15, false, false))
	assert(M.revive(15, 8, false, true) and M.revive(15, 3, true, false))
	local late = Run.new(Config, desk, "late", "Stapler", {1,2}, 5, 0, nil, "Monster")
	Run.arrive(late, 1, 0)
	Run.arrive(late, 2, 0)
	assert(Run.tick(late, 0) == "pick")
	local chosen = late.shift.owner
	local saved = Run.save(late)
	local back = Run.load(Config, desk, saved, 2)
	Run.arrive(back, 1, 2)
	Run.arrive(back, 2, 2)
	assert(Run.tick(back, 2) == "pick" and back.shift.owner == chosen and back.shift.turn == 1)
	table.insert(back.crew, {id = 3, seat = 3, here = false})
	assert(Run.arrive(back, 3, 3) == 3 and back.shift.order[3] == 3)
	assert(not Run.leave(back, chosen, 4))
	assert(not Run.vote(back, chosen, 2, 5))
	assert(Run.arrive(back, chosen, 6) and Run.vote(back, chosen, 2, 7))
	local s = M.new({1,2}, 17)
	assert(M.deal(s, {1,2}, 0))
	M.open(s, 10)
	M.step(s, 30, {1,2}, false)
	local checkpoint = M.save(s)
	assert(checkpoint.scores[tostring(s.owner)] == 0)
	M.caught(s)
	assert(checkpoint.scores[tostring(s.owner)] == 0)
	s = M.new({1,2}, 17)
	M.join(s, 3)
	M.join(s, 3)
	assert(#s.order == 3 and M.deal(s, {1,2}, 0) and s.owner ~= 3)
	assert(not M.expel(s, 0, 29, 20) and not M.expel(s, 4.99, 29, 20) and M.expel(s, 5, 29, 20))
	assert(not M.expel(s, 6, 30, 20) and M.expel(s, 6, 60, 11))
	assert(not M.hit(1, 7, 1, 29, true, 1) and not M.hit(1, 7, 1, 40, false, 1))
	assert(M.hit(8, 7, 0.1, 40, true, 1) and not M.hit(10, 7, 2, 40, true, 1))
	return "120 shifts, reconnects, choices, scoring and forged input"
end
