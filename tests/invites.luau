--!strict
-- Invitations into a capsule party: the rules alone, and then the real rooms on a pretend server with players who walk away, answer
-- twice or never answer. Run it with: sh scripts/luau/test.sh invites
return function(Invites: any, Party: any, theatre: any): string
	local passed, failed = 0, {}
	local function test(name: string, fn: () -> ())
		local ok, problem = pcall(fn)
		if ok then
			passed += 1
		else
			table.insert(failed, `{name}: {problem}`)
		end
	end
	local function eq(got: any, want: any)
		if got ~= want then
			error(`expected {want}, got {got}`, 2)
		end
	end
	local function ask(book: any, now: number, host: string, guest: string, wish: string?, friend: any, aboard: boolean?): (any, string?, number?)
		return Invites.ask(book, now, host, guest, 1, 1, wish or "Everybody", friend, aboard == true)
	end

	-- The rules ----------------------------------------------------------------------------------------------------------------------
	test("an invitation lasts 30 seconds", function()
		local book = Invites.new()
		local card = ask(book, 100, "ann", "bob")
		eq(card.endsAt, 130); eq(Invites.find(book, 129.9, card.id, "bob"), card); eq(Invites.find(book, 130, card.id, "bob"), nil)
		local due = Invites.due(book, 130, function() return nil end)
		eq(#due, 1); eq(due[1].how, "Expired")
	end)
	test("only one is open between the same two, and only the guest can answer", function()
		local book = Invites.new()
		local card = ask(book, 0, "ann", "bob")
		eq(select(2, ask(book, 1, "ann", "bob")), "Open"); eq(Invites.find(book, 1, card.id, "cleo"), nil); eq(Invites.find(book, 1, "1", "bob"), nil); eq(Invites.find(book, 1, nil, "bob"), nil)
		assert(ask(book, 1, "ann", "cleo")); assert(ask(book, 1, "dan", "bob"))
	end)
	test("after a no the same host waits a minute, others do not", function()
		local book = Invites.new()
		local card = ask(book, 0, "ann", "bob")
		eq(Invites.close(book, card, 10, "Declined"), true)
		local _, reason, rest = ask(book, 69.9, "ann", "bob")
		eq(reason, "Cooling"); eq(rest, 70); assert(ask(book, 20, "cleo", "bob")); assert(ask(book, 70, "ann", "bob"))
	end)
	test("after no answer, or a party that ended, there is the same pause", function()
		for _, how in { "Expired", "Gone" } do
			local book = Invites.new()
			Invites.close(book, ask(book, 0, "ann", "bob"), 30, how)
			local _, reason, rest = ask(book, 89.9, "ann", "bob")
			eq(reason, "Cooling"); eq(rest, 90); assert(ask(book, 90, "ann", "bob"))
		end
	end)
	test("an invitation ends once", function()
		local book = Invites.new()
		local card = ask(book, 0, "ann", "bob")
		eq(Invites.close(book, card, 1, "Joined"), true); eq(Invites.close(book, card, 1, "Declined"), false)
		assert(ask(book, 2, "ann", "bob")) -- the late no has not started a pause
	end)
	test("the guest's own setting decides", function()
		local book = Invites.new()
		eq(select(2, ask(book, 0, "ann", "bob", "Nobody", true)), "Off"); eq(select(2, ask(book, 0, "ann", "bob", "Friends", false)), "FriendsOnly"); eq(select(2, ask(book, 0, "ann", "bob", "Friends", nil)), "CheckFailed")
		assert(ask(book, 0, "ann", "bob", "Friends", true))
	end)
	test("nobody invites themselves or somebody who is aboard", function()
		eq(select(2, ask(Invites.new(), 0, "ann", "ann")), "Aboard"); eq(select(2, ask(Invites.new(), 0, "ann", "bob", nil, nil, true)), "Aboard")
	end)
	test("three cards are the most one player gets", function()
		local book = Invites.new()
		for _, host in { "a", "b", "c" } do
			assert(ask(book, 0, host, "bob"))
		end
		eq(select(2, ask(book, 0, "d", "bob")), "TooMany")
	end)
	test("somebody who leaves takes their cards and pauses along", function()
		local book = Invites.new()
		ask(book, 0, "ann", "bob"); ask(book, 0, "bob", "cleo"); ask(book, 0, "ann", "cleo")
		Invites.close(book, ask(book, 0, "ann", "dan"), 1, "Declined")
		eq(#Invites.forget(book, "bob"), 2); eq(#book.open, 1); eq(#Invites.forget(book, "bob"), 0)
		Invites.forget(book, "dan")
		assert(ask(book, 2, "ann", "dan"))
	end)
	test("a party that ends is not the next party, and an invite can be taken back", function()
		local party = Party.new({ MaxPlayers = 4, SetupTime = 30, BoardTime = 30, FullTime = 8, SealTime = 1 })
		Party.enter(party, "ann", 0); Party.create(party, "ann", 4, "Friends", 1); Party.invite(party, "ann", "bob")
		Party.uninvite(party, "bob")
		eq((Party.enter(party, "bob", 2, false)), false)
		local before = party.serial
		Party.reset(party)
		assert(party.serial > before)
	end)

	-- The rooms ----------------------------------------------------------------------------------------------------------------------
	-- Two decks, 300 studs apart, with the capsule 12 studs behind each. Everybody starts far away.
	local function lobby(): any
		local here = theatre(false)
		local rooms = here.load("src/lobby/server/Services/RoomService.luau")
		here.rooms, here.decks = rooms, {}
		for id = 1, 5 do
			local deck, capsule = here.make("Part", "Deck"), here.make("Part", "Capsule")
			deck.Size, deck.CFrame, deck.Position = here.Vector3.new(16, 1, 16), here.CFrame.new(id * 300, 0, 0), here.Vector3.new(id * 300, 0, 0)
			capsule.CFrame, capsule.Position = here.CFrame.new(id * 300, 0, 20), here.Vector3.new(id * 300, 0, 20)
			here.tag(deck, `Room{id}`, "BoardingDeck"); here.tag(capsule, `Room{id}`, "Capsule")
			here.decks[id] = deck
		end
		rooms.Init()
		coroutine.wrap(rooms.Start)()
		local state = here.replicated.RoomState
		function here.room(id: number): any
			return state:FindFirstChild(`Room{id}`)
		end
		function here.ask(player: any, ...: any)
			state.Request.OnServerEvent:Fire(player, ...)
		end
		function here.reply(player: any, id: any, yes: any)
			state.Invite.OnServerEvent:Fire(player, "Answer", id, yes)
		end
		function here.walk(player: any, id: number)
			player.Character:PivotTo(here.CFrame.new(id * 300, 3, 0))
		end
		-- Somebody opens a party in this room.
		function here.host(player: any, id: number, max: number, access: string)
			here.walk(player, id)
			here.run(0.5)
			here.ask(player, "Create", max, access)
			here.run(0.5)
			eq(here.room(id):GetAttribute("State"), "Filling")
		end
		function here.letters(player: any, what: string): { any }
			local list = {}
			for _, letter in here.post(player, "Invite") do
				if letter[1] == what then
					table.insert(list, letter)
				end
			end
			return list
		end
		return here
	end
	local function quiet(here: any)
		assert(#here.errors == 0, table.concat(here.errors, "\n"))
	end
	local function members(here: any, id: number): string
		return here.room(id):GetAttribute("Members")
	end

	test("a yes brings the guest onto the deck and into the crew", function()
		local here = lobby()
		local ann, bob = here.join(1, "Ann"), here.join(2, "Bob")
		here.host(ann, 1, 4, "Friends")
		here.ask(ann, "Invite", 2)
		local card = here.letters(bob, "Ask")[1][2]
		eq(card.from, "Ann"); eq(card.capsule, "STAPLE EXPRESS"); eq(card.members, 1); eq(here.letters(ann, "State")[1][3], "Open")
		here.reply(bob, card.id, true)
		eq(members(here, 1), "1,2")
		assert(math.abs(bob.Character.HumanoidRootPart.Position.X - 300) < 8)
		here.run(3)
		eq(members(here, 1), "1,2"); eq(here.letters(ann, "State")[1][3], "Joined"); eq(here.letters(bob, "Close")[1][3], "Joined")
		here.reply(bob, card.id, true)
		eq(members(here, 1), "1,2")
		quiet(here)
	end)
	test("whoever is in a crew or at a deck is held, others are free to go", function()
		local here = lobby()
		local ann, bob = here.join(1, "Ann"), here.join(2, "Bob")
		eq(here.rooms.Holds(ann), false)
		here.host(ann, 1, 4, "Friends")
		eq(here.rooms.Holds(ann), true); eq(here.rooms.Holds(bob), false)
		bob.Character:PivotTo(here.CFrame.new(300 + 8 + 2, 3, 0)) -- touches the wall
		eq(here.rooms.Holds(bob), true)
		bob.Character:PivotTo(here.CFrame.new(300 + 8 + 4, 3, 0))
		eq(here.rooms.Holds(bob), false)
		here.ask(ann, "Leave")
		eq(here.rooms.Holds(ann), false)
		quiet(here)
	end)
	test("the guest stays aboard while their computer is still catching up", function()
		local here = lobby()
		local ann, bob = here.join(1, "Ann"), here.join(2, "Bob")
		here.host(ann, 1, 4, "Public")
		here.ask(ann, "Invite", 2)
		here.reply(bob, here.letters(bob, "Ask")[1][2].id, true)
		local there = bob.Character.HumanoidRootPart.CFrame
		bob.Character:PivotTo(here.CFrame.new(500, 3, 500))
		here.run(0.4)
		eq(members(here, 1), "1,2")
		bob.Character:PivotTo(there)
		here.run(2)
		eq(members(here, 1), "1,2")
		quiet(here)
	end)
	test("touching the wall from outside joins, walking out does not leave, the button does", function()
		local here = lobby()
		local ann, bob = here.join(1, "Ann"), here.join(2, "Bob")
		here.host(ann, 1, 4, "Public")
		bob.Character:PivotTo(here.CFrame.new(300 + 8 + 4, 3, 0))
		here.run(1)
		eq(members(here, 1), "1") -- near, but not touching
		bob.Character:PivotTo(here.CFrame.new(300 + 8 + 2, 3, 0))
		here.run(0.5)
		eq(members(here, 1), "1,2")
		assert(math.abs(bob.Character.HumanoidRootPart.Position.X - 300) < 8, "still outside")
		here.run(2)
		here.walk(bob, 4)
		here.run(1)
		eq(members(here, 1), "1,2")
		assert(math.abs(bob.Character.HumanoidRootPart.Position.X - 300) < 8, "not brought back")
		here.run(2)
		here.ask(bob, "Leave")
		eq(members(here, 1), "1")
		here.run(3)
		eq(members(here, 1), "1") -- beside the pad, and not taken in again by itself
		quiet(here)
	end)
	test("somebody who is not let in stays outside", function()
		local here = lobby()
		local ann, bob = here.join(1, "Ann"), here.join(2, "Bob")
		here.host(ann, 1, 4, "Friends")
		bob.Character:PivotTo(here.CFrame.new(300 + 8 + 2, 3, 0))
		here.run(2)
		eq(members(here, 1), "1"); eq(bob.Character.HumanoidRootPart.Position.X, 310)
		here.walk(bob, 1)
		here.run(2)
		eq(members(here, 1), "1")
		local at = bob.Character.HumanoidRootPart.Position
		assert(math.abs(at.X - 300) > 8 or math.abs(at.Z) > 8, "shut in without a seat")
		quiet(here)
	end)
	test("a no is told to the host, takes the right to enter away, and starts the pause", function()
		local here = lobby()
		local ann, bob = here.join(1, "Ann"), here.join(2, "Bob")
		here.host(ann, 1, 4, "Friends")
		here.ask(ann, "Invite", 2)
		here.reply(bob, here.letters(bob, "Ask")[1][2].id, false)
		local states = here.letters(ann, "State")
		eq(states[2][3], "Declined"); assert(states[2][4] > 1060)
		here.run(1)
		here.ask(ann, "Invite", 2)
		eq(here.letters(ann, "State")[1][4], "Cooling"); eq(#here.letters(bob, "Ask"), 0)
		here.walk(bob, 1)
		here.run(3)
		eq(members(here, 1), "1")
		quiet(here)
	end)
	test("no answer closes the card after 30 seconds", function()
		local here = lobby()
		local ann, bob = here.join(1, "Ann"), here.join(2, "Bob")
		here.host(ann, 1, 4, "Public")
		here.ask(ann, "Invite", 2)
		local card = here.letters(bob, "Ask")[1][2]
		here.letters(ann, "State")
		here.run(31)
		local closed = here.letters(bob, "Close")[1]
		eq(closed[2], card.id); assert(closed[3] == "Expired" or closed[3] == "Gone", closed[3])
		here.reply(bob, card.id, true)
		eq(here.letters(bob, "Close")[1][3], "Gone"); eq(bob.Character.HumanoidRootPart.Position.X, 500)
		quiet(here)
	end)
	test("the capsule fills up first", function()
		local here = lobby()
		local ann, bob, cleo = here.join(1, "Ann"), here.join(2, "Bob"), here.join(3, "Cleo")
		here.host(ann, 1, 2, "Public")
		here.ask(ann, "Invite", 2)
		local card = here.letters(bob, "Ask")[1][2]
		here.walk(cleo, 1)
		here.run(0.5)
		eq(members(here, 1), "1,3"); eq(here.letters(bob, "Close")[1][3], "Full")
		here.reply(bob, card.id, true)
		eq(members(here, 1), "1,3"); eq(bob.Character.HumanoidRootPart.Position.X, 500)
	end)
	test("two guests say yes to the last seat at once, one gets it", function()
		local here = lobby()
		local ann, bob, cleo = here.join(1, "Ann"), here.join(2, "Bob"), here.join(3, "Cleo")
		here.host(ann, 1, 2, "Public")
		here.ask(ann, "Invite", 2); here.ask(ann, "Invite", 3)
		local first, second = here.letters(bob, "Ask")[1][2], here.letters(cleo, "Ask")[1][2]
		here.reply(bob, first.id, true); here.reply(cleo, second.id, true)
		eq(members(here, 1), "1,2"); eq(here.letters(cleo, "Close")[1][3], "Full"); eq(cleo.Character.HumanoidRootPart.Position.X, 500)
	end)
	test("the host presses LEAVE or leaves the game", function()
		for _, gone in { false, true } do
			local here = lobby()
			local ann, bob = here.join(1, "Ann"), here.join(2, "Bob")
			here.host(ann, 1, 4, "Public")
			here.ask(ann, "Invite", 2)
			local card = here.letters(bob, "Ask")[1][2]
			if gone then
				here.quit(ann)
			else
				here.ask(ann, "Leave")
			end
			here.run(0.5)
			eq(here.letters(bob, "Close")[1][3], "Gone")
			here.reply(bob, card.id, true)
			eq(members(here, 1), ""); eq(bob.Character.HumanoidRootPart.Position.X, 500)
			quiet(here)
		end
	end)
	test("the guest leaves the game with the card open", function()
		local here = lobby()
		local ann, bob = here.join(1, "Ann"), here.join(2, "Bob")
		here.host(ann, 1, 4, "Public")
		here.ask(ann, "Invite", 2)
		here.letters(ann, "State")
		here.quit(bob)
		eq(here.letters(ann, "State")[1][3], "Gone")
		here.run(1)
		here.ask(ann, "Invite", 2)
		eq(here.letters(ann, "State")[1][3], "Gone")
		quiet(here)
	end)
	test("somebody who changes to another crew keeps one seat only", function()
		local here = lobby()
		local ann, bob, cleo = here.join(1, "Ann"), here.join(2, "Bob"), here.join(3, "Cleo")
		here.host(ann, 1, 4, "Public"); here.host(cleo, 2, 4, "Public")
		here.ask(ann, "Invite", 2); here.ask(cleo, "Invite", 2)
		local cards = here.letters(bob, "Ask")
		here.reply(bob, cards[1][2].id, true)
		here.reply(bob, cards[2][2].id, true)
		here.run(1)
		eq(members(here, 1), "1,2"); eq(members(here, 2), "3")
	end)
	test("the setting of the guest is kept on the server", function()
		local here = lobby()
		local ann, bob = here.join(1, "Ann"), here.join(2, "Bob")
		here.host(ann, 1, 4, "Public")
		bob:SetAttribute("SetInvites", "Nobody")
		here.ask(ann, "Invite", 2)
		eq(here.letters(ann, "State")[1][4], "Off")
		bob:SetAttribute("SetInvites", "Friends")
		here.ask(ann, "Invite", 2)
		here.run(1)
		eq(here.letters(ann, "State")[1][4], "FriendsOnly"); eq(#here.letters(bob, "Ask"), 0)
		quiet(here)
	end)
	test("a friend gets through, and an outage of the friend list says so", function()
		local here = lobby()
		local ann, bob, cleo = here.join(1, "Ann"), here.join(2, "Bob"), here.join(3, "Cleo")
		here.host(ann, 1, 4, "Public")
		bob:SetAttribute("SetInvites", "Friends"); cleo:SetAttribute("SetInvites", "Friends")
		here.friends[2] = true
		here.ask(ann, "Invite", 2)
		here.run(1)
		eq(#here.letters(bob, "Ask"), 1)
		here.letters(ann, "State")
		here.down.Friends = true
		here.ask(ann, "Invite", 3)
		here.run(1)
		eq(here.letters(ann, "State")[1][4], "CheckFailed")
	end)
	test("the guest leaves while Roblox looks up the friendship", function()
		local here = lobby()
		local ann, bob = here.join(1, "Ann"), here.join(2, "Bob")
		here.host(ann, 1, 4, "Public")
		bob:SetAttribute("SetInvites", "Friends")
		here.friends[2] = true
		here.ask(ann, "Invite", 2)
		here.quit(bob)
		here.run(3)
		eq(#here.letters(ann, "State"), 0)
		quiet(here)
	end)
	test("only the host invites, only while the capsule waits, and only real players", function()
		local here = lobby()
		local ann, bob, cleo = here.join(1, "Ann"), here.join(2, "Bob"), here.join(3, "Cleo")
		here.ask(bob, "Invite", 3)
		here.walk(ann, 1)
		here.run(0.5)
		here.ask(ann, "Invite", 3)
		eq(here.letters(ann, "State")[1][4], "NotNow")
		here.ask(ann, "Create", 4, "Public")
		here.walk(bob, 1)
		here.run(0.5)
		here.ask(bob, "Invite", 3)
		eq(here.letters(bob, "State")[1][4], "NotNow"); eq(#here.letters(cleo, "Ask"), 0)
		here.run(3)
		for _, id in { "3", 99, {}, 1, 0 / 0 } :: { any } do
			here.ask(ann, "Invite", id)
		end
		eq(#here.letters(cleo, "Ask"), 0)
		here.reply(cleo, 1, true); here.reply(cleo, {}, true); here.reply(cleo, nil, nil)
		eq(members(here, 1), "1,2")
		quiet(here)
	end)
	test("nobody without a body is moved, and they may try again", function()
		local here = lobby()
		local ann, bob = here.join(1, "Ann"), here.join(2, "Bob")
		here.host(ann, 1, 4, "Public")
		here.ask(ann, "Invite", 2)
		local card = here.letters(bob, "Ask")[1][2]
		bob.Character.Humanoid.Health = 0
		here.reply(bob, card.id, true)
		eq(here.letters(bob, "Sorry")[1][3], "NoCharacter"); eq(members(here, 1), "1")
		bob.Character.Humanoid.Health = 100
		here.reply(bob, card.id, true)
		eq(members(here, 1), "1,2")
	end)
	test("a flood of invites is held back", function()
		local here = lobby()
		local ann = here.join(1, "Ann")
		for id = 2, 14 do
			here.join(id, `P{id}`)
		end
		here.host(ann, 1, 4, "Public")
		here.run(3)
		for id = 2, 14 do
			here.ask(ann, "Invite", id)
		end
		assert(#here.letters(ann, "State") <= 6)
	end)

	return `{passed} passed, {#failed} failed\n{table.concat(failed, "\n")}`
end
