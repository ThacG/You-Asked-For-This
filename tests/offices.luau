--!strict
-- The sixteen offices: who gets which, what stands there, likes, lifts, and the service with people who come, go, sit and press too often.
return function(theatre: any, Offices: any, Likes: any, Shop: any, Levels: any): string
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

	-- The rules -------------------------------------------------------------------------------------------------------------------------
	test("sixteen people get sixteen offices, in order", function()
		local plan = Offices.new()
		for id = 101, 116 do
			eq(Offices.join(plan, id), id - 100)
		end
		eq(Offices.join(plan, 105), 5) -- twice changes nothing
		eq(#plan.queue, 0)
	end)
	test("a seventeenth waits and gets the next free one, unless they leave first", function()
		local plan = Offices.new()
		for id = 1, 16 do
			Offices.join(plan, id)
		end
		eq(Offices.join(plan, 17), nil); eq(Offices.join(plan, 17), nil); eq(Offices.join(plan, 18), nil); eq(#plan.queue, 2)
		eq(Offices.leave(plan, 17), nil)
		local n, heir = Offices.leave(plan, 9)
		eq(n, 9); eq(heir, 18); eq(Offices.of(plan, 18), 9); eq(#plan.queue, 0)
		n, heir = Offices.leave(plan, 9)
		eq(n, nil); eq(heir, nil)
	end)
	test("whoever comes back gets their old office, and newcomers take others while they can", function()
		local plan = Offices.new()
		for id = 1, 3 do
			Offices.join(plan, id)
		end
		Offices.leave(plan, 2)
		eq(Offices.of(plan, 2), nil); eq(Offices.join(plan, 4), 4); eq(Offices.join(plan, 2), 2)
		Offices.leave(plan, 2)
		for id = 5, 16 do
			Offices.join(plan, id)
		end
		eq(Offices.join(plan, 30), 2) -- the last one there is
		eq(Offices.join(plan, 2), nil)
	end)
	test("five hundred who come and go never share and never get lost", function()
		local plan, random, here = Offices.new(), Random.new(7), {}
		for step = 1, 5000 do
			local id = random:NextInteger(1, 500)
			if here[id] then
				Offices.leave(plan, id)
				here[id] = nil
			elseif #plan.queue < 4 then
				Offices.join(plan, id)
				here[id] = true
			end
			local seen, owners, people = {}, 0, 0
			for n, owner in plan.owner do
				assert(n >= 1 and n <= 16 and not seen[owner] and here[owner], "shared or lost")
				seen[owner] = true
				owners += 1
			end
			for other in here do
				people += 1
				assert(seen[other] or table.find(plan.queue, other), "nobody knows them")
			end
			eq(owners, math.min(16, people)); eq(#plan.queue, math.max(0, people - 16))
		end
	end)
	test("stands by rank: 6 for an intern, 24 for the boss, never more than stand there", function()
		eq(Offices.stands(1), 6); eq(Offices.stands(100), 24); eq(Offices.stands(999), 24); eq(Offices.stands(nil), 6); eq(Offices.stands("x"), 6); eq(Offices.stands(0 / 0), 6); eq(Offices.stands(-5), 6)
		local before = 0
		for level = 1, Levels.Most do
			assert(Offices.stands(level) >= before)
			before = Offices.stands(level)
		end
	end)
	test("what stands where: one thing a stand, nothing broken, nothing beyond the rank", function()
		local places = Offices.place({ { s = 1, k = "Mug", v = 5 }, { s = 1, k = "Second", v = 9 }, { s = 7, k = "Far", v = 1 }, { s = 2.5, k = "Half", v = 1 }, { s = 3, v = 1 }, { s = 4, k = "Free" }, "no", { s = 6, k = "Vase", v = 2, m = { "Golden" } }, { s = 0, k = "None", v = 1 } }, 6)
		local count = 0
		for _ in places do
			count += 1
		end
		eq(count, 2); eq(places[1].k, "Mug"); eq(places[6].m[1], "Golden"); eq(next(Offices.place(nil, 6)), nil)
	end)
	test("a giant fits on its stand, small things stay small", function()
		eq(Offices.fit(Vector3.new(1, 1, 1), 1), 1); assert(math.abs(Offices.fit(Vector3.new(8, 1, 1), 1) - 0.45) < 1e-5 and math.abs(Offices.fit(Vector3.new(1, 1, 8), 6) - 0.45) < 1e-5)
		assert(Offices.fit(Vector3.new(1, 3.5, 1), 9) < Offices.fit(Vector3.new(1, 3.5, 1), 1))
	end)
	test("the hall is far from the plaza", function()
		local V = Vector3.new
		assert(Offices.inside(V(3000, 3, 0)) and Offices.inside(V(3050, 18, -120)) and Offices.inside(V(3000, -20, 0)))
		assert(not Offices.inside(V(0, 3, 0)) and not Offices.inside(V(91, 4, 31)) and not Offices.inside(V(3000, 3, 200)))
	end)
	test("a lift sets off and arrives softly, both ways", function()
		eq(Offices.ride(true, 10, 9), 0); eq(Offices.ride(true, 10, 10), 0); eq(Offices.ride(true, 10, 10 + Offices.Ride), 1); eq(Offices.ride(true, 10, 99), 1)
		eq(Offices.ride(false, 10, 10), 1); eq(Offices.ride(false, 10, 99), 0)
		assert(math.abs(Offices.ride(true, 0, Offices.Ride / 2) - 0.5) < 1e-6 and Offices.ride(true, 0, 0.1) < 0.01)
	end)
	test("a like a day for each visitor, never for oneself", function()
		local state, why = Likes.give(nil, 1, 2, 100)
		eq(state.n, 1); eq(why, nil)
		eq(select(2, Likes.give(state, 1, 2, 100)), "Liked"); eq(select(2, Likes.give(state, 1, 1, 100)), "LikeSelf")
		local more = Likes.give(state, 1, 3, 100)
		eq(more.n, 2); eq(state.n, 1) -- what was given is not changed
		local tomorrow = Likes.give(more, 1, 2, 101)
		eq(tomorrow.n, 3); eq(tomorrow.from["3"], nil)
		eq(select(2, Likes.give(tomorrow, 1, 2, 100)), "Liked") -- a server that is a day behind
	end)
	test("broken likes are mended", function()
		for _, raw in { false, "x", { n = -4 }, { n = 0 / 0, from = 7 }, { n = "9", day = {}, from = { a = 1 } } } :: { any } do
			local state = Likes.clean(raw)
			eq(state.n, 0); eq(state.day, 0); eq(next(state.from), nil)
		end
	end)
	test("the shelf for the office: four to nine of each, every one with a look", function()
		for _, slot in Shop.Room do
			local many = 0
			for _, item in Shop.List do
				if item.slot == slot then
					many += 1
					assert(item.color and #item.price == 1 and item.price[1] >= 300, item.id)
					assert(slot == "OfficeLamp" or item.material and pcall(function()
						return (Enum.Material :: any)[item.material].Name
					end), item.id .. " has no material")
					eq(Offices.look(slot, item.id), item)
				end
			end
			assert(many >= 4 and many <= 9, slot)
		end
		eq(Offices.look("OfficeWall", "FloorOak"), nil); eq(Offices.look("OfficeWall", nil), nil); eq(Offices.look("OfficeWall", "TrailMint"), nil)
	end)

	-- The service -----------------------------------------------------------------------------------------------------------------------
	local function lobby(shared: any?, none: boolean?): any
		local here = theatre(false)
		if shared then
			here.stores = shared.stores
		end
		for _, name in { "Vault", "Bank", "Records", "Profile", "Boards", "Ending", "Career", "Clock", "Watcher", "Lesson", "Atlas", "PassDesk", "GiftDesk", "Perks" } do
			here[name] = here.load(`src/common/server/{name}.luau`)
		end
		here.held = {}
		here.stand("src/lobby/server/Services/RoomService.luau", { Holds = function(player: any): boolean
			return here.held[player] == true
		end })
		local hall = if none then nil else here.make("Folder", "OfficeHall", here.workspace)
		local V, C = here.Vector3, here.CFrame
		local function part(parent: any, name: string, at: any, more: any?): any
			local new = here.make("Part", name, parent)
			new.Size, new.CFrame, new.Transparency, new.CanCollide, new.Color, new.TextureID = V.new(2, 0.2, 2), C.new(at), 0, false, Color3.new(1, 1, 1), "own"
			for key, value in more or {} do
				new[key] = value
			end
			return new
		end
		if hall then
			for n = 1, 16 do
				local office, at = here.make("Folder", "Office" .. n, hall), V.new(3000, 0, -n * 8)
				part(office, "Door", at); part(office, "Spawn", at + V.new(0, 0, 2)); part(office, "Inside", at + V.new(0, 0, -2)); part(office, "Wall", at); part(office, "Floor", at); part(office, "Desk", at)
				part(office, "DeskLampGlow", at); part(office, "Vacant", at, { Transparency = 1 })
				local bulb = part(office, "RoomLight", at)
				here.make("PointLight", "PointLight", bulb).Color = Color3.fromRGB(255, 184, 104)
				local like = here.make("Attachment", "Prompt", part(office, "LikeSpot", at))
				like.CFrame = C.new(0, 3, 0)
				local sit = here.make("Attachment", "Sit", part(office, "Chair", at))
				sit.CFrame = C.new(0, 2, 0)
				for s = 1, 24 do
					part(office, "Stand" .. s, at, { CanCollide = s ~= 6 }); part(office, `Stand{s}Tile`, at)
				end
			end
			local lift = here.make("Folder", "LiftL", hall)
			part(lift, "Car", V.new(3000, 1, 0)); part(lift, "Low", V.new(3000, 1, 0)); part(lift, "High", V.new(3000, 15, 0)); part(lift, "BellLow", V.new(3003, 0, 0)); part(lift, "BellHigh", V.new(3003, 15, 0))
			part(here.make("Folder", "Hall", hall), "Exit", V.new(3000, 5, 20))
			here.tag(part(here.workspace, "WorkNotice", V.new(91, 4, 31)), "WorkScreen")
			here.make("SpawnLocation", "Start", here.workspace).CFrame = C.new(0, 0, 0)
			here.workspace.Start.Size = V.new(4, 1, 4)
		end
		here.service = here.load("src/lobby/server/Services/OfficeService.luau")
		here.service.Init()
		here.Perks.start("Lobby")
		here.service.Start()
		function here.ask(player: any, ...: any): any
			local args = table.pack(...)
			return here.play(function()
				return here.replicated.Office.Hall.OnServerInvoke(player, table.unpack(args, 1, args.n))
			end)
		end
		function here.office(n: number): any
			return hall:FindFirstChild("Office" .. n)
		end
		function here.at(player: any): any
			return player.Character.HumanoidRootPart.Position
		end
		function here.like(player: any, n: number)
			here.office(n).LikeSpot.Prompt.Like.Triggered:Fire(player)
			here.run(1)
		end
		function here.news(player: any): string
			local list = {}
			for _, letter in here.post(player, "News") do
				if letter[1] == "Hall" then
					table.insert(list, tostring(letter[2]))
				end
			end
			return table.concat(list, ",")
		end
		return here
	end
	local function quiet(here: any)
		assert(#here.errors == 0, table.concat(here.errors, "\n"))
		assert(#here.warned == 0, table.concat(here.warned, "\n"))
	end

	test("without the hall in the place nothing happens and nothing breaks", function()
		local here = lobby(nil, true)
		here.join(1, "Ann")
		here.run(3)
		eq(here.Perks.office():FindFirstChild("Hall"), nil); eq(here.Perks.office():GetAttribute("Hall"), nil)
		quiet(here)
	end)
	test("somebody arrives, gets an office with six stands and a light, and leaves it empty again", function()
		local here = lobby()
		local room = here.office(1)
		eq(room.Vacant.Transparency, 0); eq(room.Stand1.Transparency, 1); eq(room.Stand1.CanCollide, false); eq(room.RoomLight.PointLight.Enabled, false)
		local ann = here.join(1, "Ann")
		here.run(3)
		eq(room:GetAttribute("Owner"), 1); eq(room:GetAttribute("Likes"), 0); eq(room.Vacant.Transparency, 1); eq(room.RoomLight.PointLight.Enabled, true)
		eq(room.Stand6.Transparency, 0); eq(room.Stand5.CanCollide, true); eq(room.Stand6.CanCollide, false); eq(room.Stand6Tile.Transparency, 0); eq(room.Stand7.Transparency, 1); eq(room.Stand7Tile.Transparency, 1)
		ann:SetAttribute("Level", 100)
		eq(room.Stand24.Transparency, 0); eq(room.Stand24.CanCollide, true)
		here.quit(ann)
		here.run(1)
		eq(room:GetAttribute("Owner"), nil); eq(room:GetAttribute("Likes"), nil); eq(room.Vacant.Transparency, 0); eq(room.Stand1.Transparency, 1)
		ann:SetAttribute("Level", 5) -- nobody listens any more
		eq(room.Stand1.Transparency, 1)
		here.join(2, "Bob"); here.join(1, "Ann")
		here.run(3)
		eq(room:GetAttribute("Owner"), 1); eq(here.office(2):GetAttribute("Owner"), 2)
		quiet(here)
	end)
	test("sixteen and one more", function()
		local here = lobby()
		local all = {}
		for id = 1, 17 do
			all[id] = here.join(id, "P" .. id)
		end
		here.run(3)
		eq(here.ask(all[17], "Home").reason, "NoOffice"); eq(here.ask(all[1], "Visit", 17).reason, "NoneThere")
		here.quit(all[4])
		here.run(1)
		eq(here.office(4):GetAttribute("Owner"), 17); eq(here.news(all[17]), "Moved"); eq(here.ask(all[17], "Home").ok, true)
		quiet(here)
	end)
	test("home, to somebody else and back to the plaza", function()
		local here = lobby()
		local ann, bob = here.join(1, "Ann"), here.join(2, "Bob")
		here.run(2)
		local answer = here.ask(ann, "Home")
		eq(answer.ok, true); eq(here.at(ann).Z, -10); assert(here.at(ann).Y > 2)
		eq(here.ask(ann, "Visit", 2).ok, true); eq(here.at(ann).Z, -14) -- in front of it
		eq(here.ask(ann, "Visit", 1).ok, true); eq(here.at(ann).Z, -10)
		eq(here.ask(ann, "Leave").ok, true); assert(here.at(ann).X < 100, "still in the hall")
		local before = here.at(bob)
		eq(here.ask(bob, "Leave").ok, true); eq(here.at(bob), before) -- was never there
		quiet(here)
	end)
	test("nobody is taken out of a crew, a chair or a bad moment", function()
		local here = lobby()
		local ann = here.join(1, "Ann")
		here.run(2)
		local before, human = here.at(ann), ann.Character.Humanoid
		here.held[ann] = true
		eq(here.ask(ann, "Home").reason, "Aboard")
		here.held[ann] = nil
		human.Health = 0
		eq(here.ask(ann, "Home").reason, "NoCharacter")
		human.Health = 100
		here.run(5)
		human.SeatPart = here.workspace.Start
		eq(here.ask(ann, "Home").reason, "Seated")
		human.SeatPart = nil
		eq(here.at(ann), before)
		quiet(here)
	end)
	test("everything is checked again after the wait for the far end", function()
		local here = lobby()
		local ann, bob = here.join(1, "Ann"), here.join(2, "Bob")
		here.run(2)
		local before = here.at(ann)
		ann.RequestStreamAroundAsync = function()
			here.run(0) -- the wait itself is not what counts
			here.held[ann] = true
		end
		eq(here.ask(ann, "Home").reason, "Aboard"); eq(here.at(ann), before)
		bob.RequestStreamAroundAsync = function()
			error("pretend outage")
		end
		eq(here.ask(bob, "Home").ok, true)
		quiet(here)
	end)
	test("nonsense and hurry are refused", function()
		local here = lobby()
		local ann = here.join(1, "Ann")
		here.run(2)
		eq(here.ask(ann, "Explode").reason, "Failed"); eq(here.ask(ann, nil).reason, "Failed"); eq(here.ask(ann, {}).reason, "Failed")
		eq(here.ask(ann, "Visit").reason, "Gone"); eq(here.ask(ann, "Visit", "2").reason, "Gone"); eq(here.ask(ann, "Visit", 0 / 0).reason, "Gone"); eq(here.ask(ann, "Visit", 99).reason, "Gone")
		eq(here.ask(ann, "Home").ok, true); eq(here.ask(ann, "Home").ok, true); eq(here.ask(ann, "Home").reason, "Busy")
		here.run(5)
		eq(here.ask(ann, "Home").ok, true)
		quiet(here)
	end)
	test("a like counts once a day, is saved, and needs somebody who stands there", function()
		local here = lobby()
		local ann, bob = here.join(1, "Ann"), here.join(2, "Bob")
		here.run(2)
		here.like(bob, 1)
		eq(here.office(1):GetAttribute("Likes"), 0) -- from the plaza
		here.ask(bob, "Visit", 1)
		here.like(bob, 1)
		eq(here.office(1):GetAttribute("Likes"), 1); eq(here.news(bob), "Thanks"); eq(here.news(ann), "Got")
		here.like(bob, 1)
		eq(here.office(1):GetAttribute("Likes"), 1); eq(here.news(bob), "Liked"); eq(here.news(ann), "")
		here.ask(ann, "Home")
		here.like(ann, 1)
		eq(here.office(1):GetAttribute("Likes"), 1); eq(here.news(ann), "LikeSelf")
		here.run(5)
		here.ask(bob, "Visit", 2)
		here.office(3).LikeSpot.Prompt.Like.Triggered:Fire(bob) -- belongs to nobody
		eq(here.stores.Profiles.User_1.likes.n, 1)
		-- Another server, later the same day
		local there = lobby(here)
		local again, guest = there.join(1, "Ann"), there.join(2, "Bob")
		there.run(3)
		eq(there.office(1):GetAttribute("Likes"), 1)
		there.ask(guest, "Visit", 1)
		there.like(guest, 1)
		eq(there.office(1):GetAttribute("Likes"), 1); eq(there.news(guest), "Liked"); eq(there.news(again), "")
		quiet(here); quiet(there)
	end)
	test("a like during an outage says so and can be given again", function()
		local here = lobby()
		local _, bob = here.join(1, "Ann"), here.join(2, "Bob")
		here.run(2)
		here.ask(bob, "Visit", 1)
		here.fail = function(what: string, store: string)
			assert(not (what == "Update" and store == "Profiles"), "pretend outage")
		end
		here.office(1).LikeSpot.Prompt.Like.Triggered:Fire(bob)
		here.run(60)
		eq(here.office(1):GetAttribute("Likes"), 0); eq(here.news(bob), "Failed")
		here.fail = nil
		here.like(bob, 1)
		eq(here.office(1):GetAttribute("Likes"), 1)
	end)
	test("what was bought shows, and taking it off brings the old look back", function()
		local here = lobby()
		local ann = here.join(1, "Ann")
		here.run(2)
		local room = here.office(1)
		local lamp = room.RoomLight.PointLight.Color
		ann:SetAttribute("EquipOfficeWall", "WallBrick"); ann:SetAttribute("EquipOfficeLamp", "LightMint"); ann:SetAttribute("EquipOfficeFloor", "TrailMint")
		assert(room.Wall.TextureID ~= "own" and (room.Wall.TextureID ~= "" or room.Wall.Material == Enum.Material.Brick)); eq(room.Floor.TextureID, "own"); assert(room.RoomLight.PointLight.Color ~= lamp)
		ann:SetAttribute("EquipOfficeWall", nil); ann:SetAttribute("EquipOfficeLamp", nil)
		eq(room.Wall.TextureID, "own"); eq(room.RoomLight.PointLight.Color, lamp)
		ann:SetAttribute("EquipOfficeWall", "WallBrick")
		here.quit(ann)
		eq(room.Wall.TextureID, "own")
		quiet(here)
	end)
	test("one person on a chair", function()
		local here = lobby()
		local ann, bob = here.join(1, "Ann"), here.join(2, "Bob")
		here.run(2)
		local seat = here.office(1).ChairSeat
		local key = seat.Press:FindFirstChild("Sit")
		key.Triggered:Fire(ann)
		eq(ann.Character.Humanoid.SeatPart, nil) -- from the plaza
		here.ask(ann, "Home"); here.ask(bob, "Visit", 1)
		key.Triggered:Fire(ann)
		eq(ann.Character.Humanoid.SeatPart, seat)
		seat.Occupant = ann.Character.Humanoid
		seat:GetPropertyChangedSignal("Occupant"):Fire()
		eq(key.Enabled, false)
		key.Triggered:Fire(bob) -- pressed in the same moment
		eq(bob.Character.Humanoid.SeatPart, nil); eq(here.news(bob), "Taken")
		quiet(here)
	end)
	test("the lift goes up and comes when it is called, one ride at a time", function()
		local here = lobby()
		local ann = here.join(1, "Ann")
		here.run(2)
		local lift = here.workspace.OfficeHall.LiftL
		local up, down, low, high = lift.Low.Go.Go, lift.High.Go.Go, lift.BellLow.Call.Call, lift.BellHigh.Call.Call
		eq(up.Enabled, true); eq(down.Enabled, false); eq(low.Enabled, false); eq(high.Enabled, true)
		up.Triggered:Fire(ann)
		eq(lift:GetAttribute("Up"), false) -- from the plaza
		ann.Character:PivotTo(here.CFrame.new(3000, 4, 0))
		up.Triggered:Fire(ann)
		eq(lift:GetAttribute("Up"), true); eq(up.Enabled, false); eq(high.Enabled, false)
		here.run(1)
		low.Triggered:Fire(ann) -- on its way
		eq(lift:GetAttribute("Up"), true)
		here.run(3)
		eq(lift.Car.CFrame.Position.Y, 15); eq(down.Enabled, true); eq(low.Enabled, true); eq(up.Enabled, false); eq(high.Enabled, false)
		low.Triggered:Fire(ann)
		eq(lift:GetAttribute("Up"), false)
		here.run(4)
		eq(lift.Car.CFrame.Position.Y, 1); eq(up.Enabled, true)
		quiet(here)
	end)

	return if #failed == 0 then `offices: {passed} passed, 0 failed` else `offices: {passed} passed, {#failed} failed\n  {table.concat(failed, "\n  ")}`
end
