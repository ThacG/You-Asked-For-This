--!strict
-- The graves that trade: the rules, and then the real service with real pockets and pretend players.
return function(run: any, theatre: any, items: any): string
	local T, Items = require(run.Trades), require(items)
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and #failed < 20 then
			table.insert(failed, rule)
		end
	end
	local top = #Items.Rarities

	-- The odds are the ones on the sign
	local random, count = Random.new(7), { Up = 0, Same = 0 } :: { [string]: number }
	for rank = 1, top do
		for _ = 1, 20000 do
			local new, outcome = T.roll(random, rank)
			count[outcome] += 1
			check("one step at most, and never down", new >= rank and new <= rank + 1 and new <= top)
			check("the word fits", new == rank + (if outcome == "Up" then 1 else 0))
		end
	end
	local better = count.Up / ((top - 1) * 20000) -- there is nothing better than the best
	check(`{better} better`, math.abs(better - T.Better) < 0.01 and T.Better == 0.5)
	check("the sign says so", string.find(T.Sign[2], "50%%") and string.find(T.Sign[3], "AS GOOD"))
	for _, words in T.Epitaphs do
		check(`{words} is short`, #words <= 48)
	end

	-- What it takes and what it gives
	check("no tools, trophies or jobs", T.refuses("ToolCamera") == "TradeNo" and T.refuses("TrophyDinosaur") == "TradeNo" and T.refuses("Parcel") == "TradeNo" and T.refuses("Nonsense") == "TradeNo")
	local light: { [number]: string } = {}
	for kind, row in Items.Rows do
		if row.heavy and not row.alone then
			check(`{kind} is too big`, T.refuses(kind) == "TradeHeavy")
		elseif not row.alone then
			check(`{kind} is welcome`, T.refuses(kind) == nil)
			light[Items.rank(kind)] = light[Items.rank(kind)] or kind
		end
	end
	for rank = 1, top do
		for i = 1, 300 do
			local before = light[rank]
			local kind = T.pick(random, rank, "Graveyard", before, nil)
			check("the right rarity, for one hand", Items.rank(kind) == rank and not T.refuses(kind))
			check("from here or from everywhere", Items.Home[kind] == nil or Items.Home[kind] == "Graveyard")
			check("something else", kind ~= before)
			check("also when nothing has a model", Items.rank(T.pick(random, rank, "Graveyard", before, function()
				return false
			end)) == rank)
		end
	end

	-- In the service
	local here = theatre(true)
	local V, CF = here.Vector3, here.CFrame
	local base, noises, told, sizes = "src/run/server/", {}, {}, V.new(1, 1, 1)
	here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Contains = function()
		return false
	end, Parts = function()
		return {}
	end })
	here.stand(base .. "Services/CreatureService.luau", { Noise = function(_, at, loud)
		table.insert(noises, { at = at, loud = loud })
	end })
	here.stand(base .. "Services/SmashService.luau", {})
	here.stand(base .. "Services/DepthWorld.luau", {})
	here.stand(base .. "Maps/ShopDress.luau", {})
	here.stand(base .. "Backrooms/Gadgets.luau", {})
	here.stand(base .. "Services/StateService.luau", { Set = function() end, SetTable = function() end, Tell = function(player, why, detail)
		table.insert(told, { player = player, why = why, detail = detail })
	end })
	here.stand("src/run/shared/LootArt.luau", {
		make = function(kind)
			local part = here.make("Part", kind)
			part.Size = sizes
			return part
		end,
		height = function()
			return 1
		end,
		size = function()
			return sizes
		end,
		scale = function()
			return 1
		end,
		ready = function()
			return true
		end,
	})
	local Storage = here.load(base .. "Services/StorageService.luau")
	local Ledger = here.load(base .. "Ledger.luau")
	local Config = here.load("src/run/shared/RunConfig.luau")
	local acts = here.load(base .. "OpenActs.luau")({ rest = function(now, index, seconds)
		now.spots[index].readyAt = now.now + seconds
	end })
	local act = acts.Trades
	local row = here.load("src/run/shared/Places.luau").List.Graveyard
	local function grave(x: number): any
		return { part = here.make("Part", "OfferingStone"), at = { x = x, z = 60, outX = 0, outZ = 1 }, readyAt = 0 }
	end
	local function begin(): any
		local now = { row = row, reward = 1.5, now = here.now, spots = { grave(0), grave(40), grave(80) }, map = { place = function(at)
			return CF.new(-at.X, at.Y, at.Z)
		end } }
		act.load(now)
		return now
	end
	local function loose(): { any }
		local list = {}
		for _, item in Storage.Ledger().items do
			if item.place == "World" then
				table.insert(list, item)
			end
		end
		return list
	end
	local function alive(): number
		local many = 0
		for _, item in Storage.Ledger().items do
			many += if item.place == "World" or item.place == "Hand" then 1 else 0
		end
		return many
	end
	local function last(player: any): string?
		for i = #told, 1, -1 do
			if told[i].player == player then
				return told[i].why
			end
		end
		return nil
	end
	local function wait(now: any, seconds: number)
		here.run(seconds)
		now.now = here.now
		act.step(now, now.now)
	end

	-- `exact` keeps the kind. Without it something else may lie there, as before.
	here.make("Configuration", "RunState", here.replicated):SetAttribute("Sheet", '{"depth":6,"spec":{"location":"Graveyard","target":"Ghost"},"twists":[]}')
	Storage.Depth(nil)
	local some = light[1]
	for kind in Items.General do -- what belongs to one place stays what it is, so take one of the general ones
		if Items.rank(kind) == 1 and not Items.Rows[kind].heavy and not T.refuses(kind) then
			some = kind
		end
	end
	local kept, changed = 0, 0
	for _ = 1, 400 do
		local item = Storage.Spawn(some, 10, CF.new(0, 1, 0), nil, true)
		kept += if item.kind == some then 1 else 0
	end
	for _ = 1, 400 do
		local item = Storage.Spawn(some, 10, CF.new(0, 1, 0))
		changed += if item.kind ~= some then 1 else 0
	end
	check(`exact kept {kept} of 400`, kept == 400)
	check(`without it {changed} of 400 became something else`, changed > 20)

	Storage.Use(Ledger.new(Config))
	local ann, bob = here.join(1, "Ann"), here.join(2, "Bob")
	local function give(player: any, kind: string): any
		player:SetAttribute("Slot", 1)
		return Storage.Give(player, kind)
	end
	local now = begin()
	act.use(now, 1, ann)
	check("empty hands", last(ann) == "TradeEmpty" and now.graves[1].state == "Open")

	-- One trade
	local id = give(ann, light[2])
	check("she holds it", Storage.Held(ann) and Storage.Held(ann).id == id)
	act.use(now, 1, ann)
	check("it is gone from her hand at once", Storage.Held(ann) == nil and last(ann) == "TradeTook" and alive() == 1)
	give(bob, light[3])
	act.use(now, 1, bob)
	check("the second one keeps his", Storage.Held(bob) and Storage.Held(bob).kind == light[3])
	wait(now, 2.8)
	check("not before three seconds", now.graves[1].state == "Busy" and #noises == 0)
	wait(now, 0.3)
	local lying = loose()
	check("one thing for one thing", #lying == 1 and lying[1].id ~= id and alive() == 2)
	check("as good or one rarity better", Items.rank(lying[1].kind) == 2 or Items.rank(lying[1].kind) == 3)
	check("the bell rings once", #noises == 1 and noises[1].loud == row.loud)
	check("she is told", last(ann) == "TradeUp" or last(ann) == "TradeSame")
	wait(now, 10)
	give(ann, light[1])
	act.use(now, 1, ann)
	check("once for each grave", Storage.Held(ann) ~= nil and #noises == 1 and #loose() == 1)

	-- What was odd about it stays odd, and nobody ever loses by it
	for _ = 1, 60 do
		local round = begin()
		local other = here.join(3, "Cleo")
		local rare = give(other, light[3])
		local laid = Storage.Ledger().items[rare]
		laid.m, laid.value = { "Diamond", "Tiny" }, 400
		act.use(round, 1, other)
		wait(round, 3.1)
		local got = Storage.Ledger().items[#Storage.Ledger().items]
		check("another thing", got.id ~= rare and got.kind ~= light[3] and got.place == "World")
		check(`worth {got.value}, never less`, got.value >= 400)
		check("still a tiny diamond", got.m and table.concat(got.m, " ") == "Diamond Tiny")
		Storage.Eat(got.id)
		here.quit(other)
	end
	table.clear(noises)
	table.insert(noises, { loud = row.loud })

	-- Both press in the same moment
	act.use(now, 2, ann)
	act.use(now, 2, bob)
	check("one of two", Storage.Held(ann) == nil and Storage.Held(bob) ~= nil)
	-- and she leaves before it is ready
	here.quit(ann)
	wait(now, 3.1)
	check("it finishes without her", now.graves[2].state == "Done" and #loose() == 2 and alive() == 3)

	-- The contract ends in the middle
	act.use(now, 3, bob)
	check("busy", now.graves[3].state == "Busy")
	act.unload(now)
	act.unload(now)
	check("he gets his own thing back", #loose() == 3 and alive() == 3)
	wait(now, 5)
	check("and nothing more", alive() == 3)

	-- The next contract
	now = begin()
	give(bob, light[4])
	act.use(now, 1, bob)
	wait(now, 3.1)
	check("the graves trade again", now.graves[1].state == "Done" and alive() == 4)

	-- Nothing stays in the air: what is let go of in a jump, and what lay on something that broke. The ground is at 0, a table at 4 for x under 20.
	local table_ = true
	local function at(x: number, y: number, z: number): any
		return CF.new(x, y, z).Position
	end
	here.ray = function(from)
		local top = if table_ and from.X < 20 and from.Y >= 4 then 4 else 0
		return if from.Y >= top then { Position = at(from.X, top, from.Z) } else nil
	end
	local function rests(number: number): number
		return math.round((Storage.At(number).Y - 0.5) * 100) / 100
	end
	Storage.Use(Ledger.new(Config))
	local function let(x: number, high: number): number -- feet so high over the ground
		local number = give(bob, some)
		assert(Storage.Lose(2, CF.new(x, high + 2.9, 0), 1), "nothing to lose")
		return number
	end
	check("standing it lies at their feet", rests(let(50, 0)) == 0)
	check("from a jump it falls to the ground", rests(let(50, 9)) == 0)
	local onTable, high = let(0, 4), let(0, 12)
	check("on a table it stays on the table", rests(onTable) == 4 and rests(high) == 4)
	here.ray = nil
	local bubble = Storage.Spawn(some, 10, CF.new(5, 30, 0), nil, true).id -- nothing below it: somebody put it into the air
	here.ray = function(from)
		return if from.Y >= 0 then { Position = at(from.X, 0, from.Z) } else nil
	end
	local far = Storage.At(onTable).Y
	Storage.Settle(at(60, 0, 0), 10)
	check("only what was near comes down", Storage.At(onTable).Y == far)
	Storage.Settle(at(0, 0, 0), 10)
	here.run(1)
	check("the table is gone and so it lies on the ground", rests(onTable) == 0 and rests(high) == 0)
	check("what hangs there on purpose goes on hanging", Storage.At(bubble).Y == 30)
	here.ray = nil
	check(`errors {here.errors[1]}`, #here.errors == 0)
	return `{checks - #failed}/{checks} passed, {math.round(better * 1000) / 10}% better{if #failed > 0 then "\nFAILED: " .. table.concat(failed, " | ") else ""}`
end
