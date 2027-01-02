--!strict
-- The looks of the shop by level: every one complete, something new at nearly every level up to 100, prices that fit the pay, the lock on
-- the server, and that nobody loses what they have. Then footprints and confetti on the pretend client.
return function(theatre: any, Shop: any, Ladder: any, Levels: any, Flair: any): string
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
	local function at(level: number, more: any?): any
		local p = Shop.fill(more)
		p.xp = Ladder.at(level)
		return p
	end
	local function sold(item: any): boolean
		return item.slot ~= nil and not item.pass and not item.earned
	end

	test("every look has a name, a line, a price, a colour or a picture, and a level unless it is among the first", function()
		local free, names = 0, {}
		for _, item in Shop.List do
			if item.slot then
				assert(#item.name > 0 and #item.text > 0, item.id)
				assert(not names[item.name] or item.slot ~= names[item.name], item.id .. " has the name of another one")
				names[item.name] = item.slot
			end
			if sold(item) then
				eq(#item.price, 1)
				free += if item.level then 0 else 1
				assert(item.level == nil or item.level >= 2 and item.level <= Ladder.Most, item.id)
				assert(item.level or item.price[1] <= 500, item.id .. " costs a lot for the first day")
				assert(item.color or Shop.Waiting[item.id], item.id .. " has nothing to show")
				assert(item.slot ~= "Steps" or Flair.Steps[item.id], item.id .. " leaves no print")
				assert(item.slot ~= "Cheer" or Flair.Cheers[item.id], item.id .. " does nothing")
			end
			assert(not item.perk or not item.slot, item.id .. " is a look and helps")
		end
		assert(free >= 3 and free <= 8, `{free} looks without a level`)
		for id in Shop.From do
			assert(Shop.get(id) and sold(Shop.get(id)), id .. " has a level and is not for sale")
		end
		for _, list in { Flair.Steps, Flair.Cheers } :: { any } do
			for id in list do
				assert(Shop.get(id), id .. " is in no shelf")
			end
		end
	end)
	test("something new at nearly every level, never two in a row without", function()
		local news: { [number]: boolean } = { [20] = true }
		for _, item in Shop.List do
			if not Shop.Waiting[item.id] and #item.price > 0 and item.level then
				news[item.level] = true
				for _, level in item.better or {} do
					news[level] = true
				end
			end
		end
		local looks: { [number]: boolean }, empty = {}, 0
		for id, level in Shop.From do
			looks[level] = looks[level] or not Shop.Waiting[id]
		end
		for level = 2, Ladder.Most do
			local reward = Levels.reward(level)
			for _, id in reward.items or {} do
				news[level] = news[level] or Levels.shown(id)
			end
			news[level] = news[level] or reward.supplies ~= nil
			if not news[level] then
				empty += 1
				assert(level > 50, `nothing at level {level}`)
				assert(news[level - 1], `nothing at level {level - 1} and {level}`)
			end
		end
		assert(empty <= 12, `{empty} levels without anything`)
		for _, level in { 23, 29, 31 } do
			assert(looks[level], `only an improvement at level {level}`)
		end
	end)
	test("prices fit the pay", function()
		-- About $1,800 and 1,300 experience an hour, see the suite timecard and docs/plans/PROGRESSION.md
		local late = 0
		for _, item in Shop.List do
			if sold(item) then
				local price, level = item.price[1], item.level or 1
				assert(price % 10 == 0 and price >= 80, item.id)
				assert(level > 10 or price <= 1000, item.id .. " is too dear for a beginner")
				assert(level <= 50 or price >= 2000 and price <= 20000, item.id .. " has an odd price for its level")
				late += if level > 50 then price else 0
			end
		end
		local hours = (Ladder.at(100) - Ladder.at(50)) / 1300
		assert(late <= hours * 1800 * 1.15 and late >= hours * 1800 * 0.6, `all looks after level 50 cost {late}, {math.floor(hours)} hours pay {math.floor(hours * 1800)}`)
	end)
	test("below the level the shop refuses, at the level it sells", function()
		for _, item in Shop.List do
			if sold(item) and item.level and not Shop.Waiting[item.id] then
				local p = at(item.level - 1, { stats = { depth = 99, contracts = 999, objectives = 999 } })
				eq(Shop.buy(p, 1e9, item.id, 0), "Level"); eq(p.spent, 0); eq(next(p.owned), nil)
				p.xp = Ladder.at(item.level)
				eq(Shop.buy(p, item.price[1], item.id, 0), nil); eq(p.owned[item.id], 1); eq(p.equipped[item.slot], item.id)
			end
		end
	end)
	test("whatever somebody owns stays theirs at level 1, all of it can be worn and nothing is paid twice", function()
		local owned = {}
		for _, item in Shop.List do
			if sold(item) then
				owned[item.id] = 1
			end
		end
		local p = at(1, { owned = owned })
		for _, item in Shop.List do
			if sold(item) then
				eq(Shop.equip(p, item.slot, item.id, {}), nil); eq(Shop.worn(p, {})[item.slot], item.id)
				assert(Shop.refuse(p, 1e9, item.id, 1) == (if Shop.Waiting[item.id] then "Soon" else "Owned"), item.id)
			end
		end
	end)
	test("the server asks for the level, in the saved profile and not in what a client says", function()
		local here = theatre(false)
		local Profile = here.load("src/common/server/Profile.luau")
		here.stores.Players = { User_1 = { coins = 99999, receipts = {}, stash = {} }, User_2 = { coins = 99999, receipts = {}, stash = {} } }
		here.stores.Profiles = { User_1 = { xp = Ladder.at(3), owned = { TrailRainbow = 1 }, equipped = { Trail = "TrailRainbow" } }, User_2 = { xp = Ladder.at(4) } }
		here.play(function()
			eq((Profile.buy(1, "StepsMud", 0, "a")), "Level"); eq((Profile.buy(2, "StepsMud", 0, "b")), nil)
			eq((Profile.equip(1, "Trail", "TrailRainbow", {})), nil); eq((Profile.equip(1, "Steps", "StepsMud", {})), "NotYours")
			eq((Profile.equip(1, "Steps", { "StepsMud" }, {})), "NoSuchItem")
			eq(pcall(Profile.practice, 1, 60), false)
		end)
		local one, two = here.stores.Profiles.User_1, here.stores.Profiles.User_2
		eq(one.spent, 0); eq(one.equipped.Trail, "TrailRainbow"); eq(two.spent, 200); eq(two.equipped.Steps, "StepsMud")
	end)
	test("DevLevel lifts somebody in Studio, with everything the levels bring", function()
		local here = theatre(true)
		local Profile = here.load("src/common/server/Profile.luau")
		local now = Profile.practice(1, 60)
		eq(Shop.level(now), 60); eq(now.owned.RankManager, 1); eq(now.rewarded, 60)
		eq(Shop.level(Profile.practice(1, 5)), 60); eq(Shop.level(Profile.practice(2, 1e9)), 100)
	end)
	test("the compass has a use and is for sale", function()
		local p = Shop.fill(nil)
		eq(Shop.Waiting.Compass, nil); eq(Shop.buy(p, 150, "Compass", 0), nil)
		eq(Shop.perks({ profile = p, passes = {} }, {}).PerkCompass, 1); eq((Shop.get("Compass") :: any).by[4], Shop.Strip.Jobs); eq(Shop.perks({ profile = Shop.fill(nil), passes = {} }, {}).PerkCompass, 0)
	end)
	test("confetti goes up and comes down where it began", function()
		for id, cheer in Flair.Cheers do
			assert(cheer.count <= 32 and cheer.lasts <= 3.5, id .. " is too much")
			local seen = {}
			for i = 1, cheer.count do
				local x, y, z = Flair.at(cheer, i, cheer.lasts)
				assert(math.abs(x) < 30 and math.abs(z) < 30 and y > -60 and y < 30, `{id} {x} {y} {z}`)
				local key = `{math.round(x * 50)} {math.round(z * 50)}`
				assert(not seen[key], id .. " has two bits in one place")
				seen[key] = true
				local a, b, c = Flair.at(cheer, i, 0)
				eq(a, 0); eq(b, 0); eq(c, 0)
			end
		end
	end)

	-- On the pretend client --------------------------------------------------------------------------------------------------------------
	local function client(place: string): any
		local here = theatre(true)
		local V, CF = here.Vector3, here.CFrame
		local me = here.join(1, "Me", V.new(0, 3, 0))
		here.players.LocalPlayer = me
		here.workspace.CurrentCamera = { CFrame = CF.new(0, 10, 0) }
		here.ray = function(from)
			return if here.air then nil else { Position = V.new(from.X, 0, from.Z), Normal = V.new(0, 1, 0) }
		end
		local state = here.make("Configuration", "RunState")
		here.replicated.RunState = state
		here.state, here.me, here.level, here.still = state, me, 1, false
		local Show = here.load("src/common/client/FlairShow.luau")
		Show.start(place, { share = function()
			return here.level
		end, calm = function()
			return here.still
		end })
		here.run(0.1)
		here.count = function(): number
			assert(#here.errors == 0, here.errors[1])
			return #here.workspace:FindFirstChild("Flair"):GetChildren()
		end
		here.tick = function(seconds: number)
			for _ = 1, math.round(seconds / 0.1) do
				here.run(0.1)
				here.heartbeat:Fire(0.1)
			end
			assert(#here.errors == 0, here.errors[1])
		end
		here.walk = function(player: any, steps: number)
			for _ = 1, steps do
				local was = player.Character:FindFirstChild("HumanoidRootPart").Position
				player.Character:PivotTo(CF.new(was.X + 1.8, 3, was.Z))
				here.tick(0.1)
			end
		end
		return here
	end
	test("footprints follow whoever wears them, fade, and are used again", function()
		local here = client("Run")
		here.walk(here.me, 10)
		eq(here.count(), 0)
		here.me:SetAttribute("EquipSteps", "StepsMud")
		here.walk(here.me, 10)
		local first = here.count()
		assert(first >= 6 and first % 2 == 0, `{first} pieces`)
		for _, piece in here.workspace.Flair:GetChildren() do
			assert(piece.Anchored and piece.CanCollide == false and piece.CanQuery == false and piece.CanTouch == false, "in the way")
		end
		here.tick(Flair.Lasts + 0.3)
		eq(here.count(), 0)
		here.walk(here.me, 200)
		assert(here.count() <= Flair.Most * 2, `{here.count()} pieces after a long walk`)
		here.level = 0.35
		here.walk(here.me, 60)
		assert(here.count() <= 24 * 2, `{here.count()} on a phone`)
		here.tick(Flair.Lasts + 0.3)
		here.air = true
		here.walk(here.me, 10)
		eq(here.count(), 0) -- in the air
		here.air = false
		here.me.Character:FindFirstChild("Humanoid").SeatPart = here.me.Character
		here.walk(here.me, 10)
		eq(here.count(), 0) -- on a seat
		here.me.Character:FindFirstChild("Humanoid").SeatPart = nil
		here.me:SetAttribute("EquipSteps", "Nonsense")
		here.walk(here.me, 10)
		eq(here.count(), 0)
	end)
	test("those of others can be switched off, and whoever leaves takes theirs along", function()
		local here = client("Lobby")
		local ben = here.join(2, "Ben", here.Vector3.new(0, 3, 5))
		ben:SetAttribute("EquipSteps", "StepsDuck")
		here.walk(ben, 10)
		assert(here.count() > 0, "nobody walks")
		here.me:SetAttribute("SetTrails", false)
		here.tick(Flair.Lasts + 0.3)
		here.walk(ben, 10)
		ben:SetAttribute("EquipCheer", "CheerPaper")
		eq(here.count(), 0)
		here.me:SetAttribute("SetTrails", true)
		here.walk(ben, 10)
		here.quit(ben)
		here.tick(Flair.Lasts + 0.3)
		eq(here.count(), 0)
		ben:SetAttribute("EquipCheer", "CheerSnow")
		eq(here.count(), 0)
	end)
	test("in the lobby they cheer when somebody arrives, in a run after every finished contract, again and again", function()
		local lobby = client("Lobby")
		lobby.me:SetAttribute("EquipCheer", "CheerPaper")
		eq(lobby.count(), Flair.Cheers.CheerPaper.count)
		lobby.me:SetAttribute("EquipCheer", "CheerCoins")
		eq(lobby.count(), Flair.Cheers.CheerPaper.count) -- one at a time
		lobby.tick(4)
		eq(lobby.count(), 0)
		lobby.still = true
		lobby.me.CharacterAdded:Fire(lobby.me.Character)
		lobby.tick(0.7)
		eq(lobby.count(), math.floor(Flair.Cheers.CheerCoins.count * 0.4))
		lobby.tick(4)
		eq(lobby.count(), 0)

		local run = client("Run")
		run.me:SetAttribute("EquipCheer", "CheerPaper")
		local late = run.join(2, "Late", run.Vector3.new(3, 3, 0))
		late:SetAttribute("EquipCheer", "CheerStars")
		eq(run.count(), 0)
		for _ = 1, 2 do -- two runs on the same server
			for done = 1, 3 do
				run.state:SetAttribute("Done", done)
				eq(run.count(), Flair.Cheers.CheerPaper.count + Flair.Cheers.CheerStars.count)
				run.tick(4)
				eq(run.count(), 0)
			end
			run.state:SetAttribute("Done", 0)
			eq(run.count(), 0)
		end
	end)
	test("every thing of the shop can be drawn on its card", function()
		local here = theatre(true)
		here.join(1, "Me")
		here.players.LocalPlayer = here.players:FindFirstChild("Me")
		here.stand("src/common/client/Keys.luau", {})
		local Icons = here.load("src/lobby/client/Icons.luau")
		for _, item in Shop.List do
			local card = here.make("Frame")
			Icons.goods(card, item, 0, 84)
			local all = card:FindFirstChild(item.id)
			assert(all and #all:GetDescendants() > 0, item.id .. " has an empty card")
			if item.slot == "Steps" then
				assert(#all:GetChildren() == 2 and #all:GetChildren()[1]:GetChildren() >= #Flair.Steps[item.id], item.id)
			elseif item.slot == "Cheer" then
				eq(#all:GetChildren(), 13)
			end
		end
	end)
	return `{passed} passed, {#failed} failed\n{table.concat(failed, "\n")}`
end
