--!strict
-- Whoever came after the first three huge ones, on the pretend server: what is done with a prompt or a jump, who may do it, whoever is
-- held comes back, somebody leaves in the middle, the red pen takes it away, and the next contract starts clean.
local ALL = { "Sandworm", "Cyclops", "HauntedHouse", "Colossus", "Flytrap", "Hydra", "Jellyfish", "Centipede", "SkyWhale", "WalkingVolcano" }
return function(T: any)
	local check, clean, stage = T.check, T.clean, T.stage
	local function prompt(it: any, name: string): any
		for _, item in it.folder:GetDescendants() do
			if item.ClassName == "ProximityPrompt" and item.Name == name then
				return item
			end
		end
		return nil
	end
	local function until_(it: any, seconds: number, done: () -> any, each: (() -> ())?): boolean
		for _ = 1, seconds * 10 do
			if done() then
				return true
			end
			it.step(0.1, each)
		end
		return done() and true or false
	end
	local function gone(it: any, where: string)
		local left = {}
		for _, item in it.folder:GetChildren() do
			if string.sub(item.Name, 1, 4) == "Huge" then
				table.insert(left, item.Name)
			end
		end
		check(`{where}: nothing of it is left {table.concat(left, " ")}`, #left == 0)
	end
	local function finish(it: any, where: string)
		check(`{where}: no errors {it.here.errors[1]}`, #it.here.errors == 0)
	end

	for _, place in { "Desert", "Backrooms" } do -- the stone colossus
		local it = stage("Colossus", place)
		local name = "colossus " .. place
		local one, two = it.join(1, "One", it.V.new(0, 3, 24)), it.join(2, "Two", it.V.new(4, 3, 24))
		it.begin()
		it.state:SetAttribute("EndsAt", 3000)
		it.step(0.5)
		local function foot(player: any)
			local at = it.load("Creatures/Huge/Colossus.luau").ladder(it.mind)
			it.at(player, at.x, at.z)
		end
		check(name .. ": one can get at it", until_(it, 30, function()
			return it.mind.mode == "Still" or it.mind.mode == "Hand"
		end))
		if place == "Desert" then
			check(name .. ": a hill to bump into", it.folder:FindFirstChild("HugeHill"))
		end
		local climb = prompt(it, "Climb")
		climb.Triggered:Fire(two)
		check(name .. ": not from the other end of the map", next(it.mind.riders) == nil)
		foot(one)
		climb.Triggered:Fire(one)
		it.step(0.2)
		check(name .. ": up", it.Huge.Holds(one) and it.told[one].HillUp and it.dropped[one])
		it.step(2)
		check(name .. ": it sits up there", one.Character.PrimaryPart.Position.Y > 18)
		local ear = prompt(it, "Scratch")
		ear.Triggered:Fire(two)
		check(name .. ": nobody scratches it from below", it.mind.scratches == 0)
		prompt(it, "Climb down").Triggered:Fire(one)
		it.step(2.5)
		clean(it, one, name .. ": down again")
		check(name .. ": by themselves", it.told[one].HillDown)
		check(name .. ": again", until_(it, 60, function()
			return it.mind.mode == "Still" or it.mind.mode == "Hand"
		end))
		foot(one)
		climb.Triggered:Fire(one)
		it.step(0.5)
		for _ = 1, 3 do
			ear.Triggered:Fire(one)
			ear.Triggered:Fire(one)
			it.step(0.6)
		end
		check(name .. ": it falls asleep", until_(it, 60, function()
			return it.mind.mode == "Sleep"
		end))
		it.step(0.3)
		check(name .. `: three things and a trophy, {#it.spawned}`, #it.spawned == 4)
		check(name .. ": it wakes up and lets them down", until_(it, 60, function()
			return it.mind.mode ~= "Sleep" and not it.Huge.Holds(one)
		end))
		check(name .. ": loot only once", #it.spawned == 4)
		-- Somebody stands where it sits down: pushed out, and not shut in
		if place == "Desert" then
			it.hurt[two] = nil
			check(name .. ": it sits down once more", until_(it, 120, function()
				return it.mind.mode == "Sit"
			end))
			it.at(two, it.mind.x, it.mind.z)
			it.step(3)
			local x, z = it.spot(two)
			check(name .. ": nobody is shut in the hill", (x - it.mind.x) ^ 2 + (z - it.mind.z) ^ 2 > 13 ^ 2)
		end
		-- The red pen, with somebody up there, and somebody who leaves
		check(name .. ": once more", until_(it, 60, function()
			return it.mind.mode == "Still" or it.mind.mode == "Hand"
		end))
		foot(one)
		climb.Triggered:Fire(one)
		it.step(0.5)
		foot(two)
		climb.Triggered:Fire(two)
		it.step(0.5)
		check(name .. ": both", it.Huge.Holds(one) and it.Huge.Holds(two))
		it.here.quit(two)
		it.step(0.3)
		check(name .. ": one of them left", next(it.mind.riders) == 1 and next(it.mind.riders, 1) == nil)
		it.Strike.Clear("Monster")
		it.Giant.Leave()
		clean(it, one, name .. ": crossed out")
		gone(it, name)
		check(name .. ": a new one", it.again().slept == 0)
		if place == "Desert" then
			local x, z = it.spot(one)
			check(name .. ": not on top of anybody", (x - it.mind.x) ^ 2 + (z - it.mind.z) ^ 2 > 60 ^ 2)
		end
		it.step(20)
		it.Giant.Unload()
		gone(it, name .. " at the end")
		finish(it, name)
	end

	for _, place in { "Desert", "Backrooms" } do -- the hungry plant
		local it = stage("Flytrap", place)
		local name = "plant " .. place
		local one, two = it.join(1, "One", it.V.new(0, 3, 24)), it.join(2, "Two", it.V.new(4, 3, 24))
		it.begin()
		it.state:SetAttribute("EndsAt", 9000)
		it.step(40)
		local parts = 0
		for _, item in it.folder:GetChildren() do
			parts += if item.Name == "HugeVine" then 1 else 0
		end
		check(name .. ": a part for every piece", parts == #it.mind.vines and parts > 6)
		local function flower(): any
			for _, vine in it.mind.vines do
				local away = (vine.x - it.mind.x) ^ 2 + (vine.z - it.mind.z) ^ 2
				if vine.flower and vine.open and vine.holds == nil and away > 30 ^ 2 and vine.x ^ 2 + vine.z ^ 2 > 50 ^ 2 then
					return vine
				end
			end
			return nil
		end
		local function caught(): boolean
			return until_(it, 60, function()
				return it.Huge.Holds(one)
			end, function()
				local vine = flower()
				if vine then
					it.at(one, vine.x + 6, vine.z)
				end
			end)
		end
		check(name .. ": a flower sees somebody who stands there", caught() and it.told[one].PlantWakes)
		it.step(1)
		check(name .. ": up in the air", one.Character.PrimaryPart.Position.Y > 9)
		check(name .. ": not for long", until_(it, 8, function()
			return not it.Huge.Holds(one)
		end))
		clean(it, one, name .. ": thrown away")
		it.at(one, 0, 24)
		it.step(5)
		check(name .. ": again", caught())
		it.step(0.5)
		local since = it.here.now
		for _ = 1, 5 do
			it.Huge.Wriggle(one)
			it.Huge.Wriggle(one)
			it.step(0.3)
		end
		check(name .. ": kicking helps", until_(it, 3, function()
			return not it.Huge.Holds(one)
		end) and it.here.now - since < 4.5)
		clean(it, one, name .. ": kicked")
		-- Flowers, by hand
		local function close(id: number, who: any)
			for _, item in it.folder:GetChildren() do
				if item.Name == "HugeVine" and item:GetAttribute("Vine") == id then
					for _, deep in item:GetDescendants() do
						if deep.ClassName == "ProximityPrompt" then
							deep.Triggered:Fire(who)
						end
					end
				end
			end
		end
		it.at(one, 0, 24)
		it.at(two, 4, 24)
		it.step(1)
		close(flower().id, two)
		check(name .. ": not from afar", it.mind.closed == 0)
		for _ = 1, 3 do
			local vine
			until_(it, 30, function()
				vine = flower()
				return vine
			end)
			if vine then
				it.at(two, vine.x + 2, vine.z)
				close(vine.id, two)
				close(vine.id, two)
				it.at(two, 4, 24)
				it.step(0.5)
			end
		end
		check(`{name}: three closed and it sleeps, {it.mind.closed}`, it.mind.mode == "Droop" and it.mind.closed == 3)
		check(`{name}: loot and a trophy, {#it.spawned}`, #it.spawned == 4 and it.told[two].PlantShut)
		it.step(38)
		check(name .. ": awake again", it.mind.mode == "Awake")
		check(name .. ": loot only once", #it.spawned == 4)
		-- Leaves while it has them
		check(name .. ": a third time", caught())
		it.here.quit(one)
		it.step(0.5)
		local holds = false
		for _, vine in it.mind.vines do
			holds = holds or vine.holds ~= nil
		end
		check(name .. ": it holds nobody who left", not holds)
		it.Giant.Unload()
		gone(it, name)
		finish(it, name)
	end

	for _, place in { "Desert", "Backrooms" } do -- the hydra
		local it = stage("Hydra", place)
		local name = "hydra " .. place
		local one, two = it.join(1, "One", it.V.new(0, 3, 24)), it.join(2, "Two", it.V.new(4, 3, 24))
		it.begin()
		it.state:SetAttribute("EndsAt", 9000)
		it.step(12)
		local function beside(player: any)
			local side = it.mind.side
			it.at(player, if side then side.x - side.outX * 14 else it.mind.x + 4, if side then side.z - side.outZ * 14 else math.max(30, it.mind.z - 26))
		end
		local pairs_ = 0
		check(`{name}: standing still makes two of them quarrel, {it.mind.mode}`, until_(it, 60, function()
			return it.mind.total >= 1
		end, function()
			beside(one)
		end))
		it.step(0.2)
		for i = 1, 5 do
			local with = it.mind.heads[i].with
			pairs_ += if with then 1 else 0
			check(`{name}: the screens know who is tied to whom, {i}`, T.part(it):GetAttribute("Knot" .. i) == with)
		end
		check(name .. ": one knot", pairs_ == 2)
		check(name .. ": they are told", it.told[one].HydraComes and (it.told[one].HydraKnot or it.mind.mode == "Sulk"))
		check(name .. ": nobody else is hurt", not it.hurt[two])
		check(name .. ": in the end it sulks", until_(it, 120, function()
			return it.mind.mode == "Sulk"
		end, function()
			beside(one)
		end))
		it.step(0.3)
		check(`{name}: loot and a trophy, {#it.spawned}`, #it.spawned == 4 and it.told[one].HydraSulks)
		check(name .. ": it hurts", (it.hurt[one] or 0) > 0 and not it.Huge.Holds(one))
		local hurt = it.hurt[one] or 0
		it.step(20, function()
			beside(one)
		end)
		check(name .. ": while it sulks one may stand beside it", it.hurt[one] - hurt <= 60 and it.mind.mode == "Sulk")
		it.here.quit(one)
		it.step(20)
		check(`{name}: and it goes on, {it.mind.mode}`, it.mind.mode ~= "Sulk")
		it.Giant.Unload()
		gone(it, name)
		finish(it, name)
	end

	for _, place in { "Desert", "Backrooms" } do -- the jellyfish of the sky
		local it = stage("Jellyfish", place)
		local name = "jellyfish " .. place
		local one, two = it.join(1, "One", it.V.new(0, 3, 24)), it.join(2, "Two", it.V.new(4, 3, 24))
		it.begin()
		it.state:SetAttribute("EndsAt", 9000)
		local asked = 0
		it.Huge.Target = function()
			asked += 1
			return it.V.new(10, 3, 100)
		end
		local function ride(player: any): boolean
			return until_(it, 90, function()
				return it.Huge.Holds(player)
			end, function()
				if it.mind.mode == "Drift" and it.mind.sparkAt - it.here.now > 6 then
					for _, thread in it.mind.threads do
						if thread.holds == nil and not thread.cargo and thread.x ^ 2 + thread.z ^ 2 > 50 ^ 2 then
							it.at(player, thread.x, thread.z)
							return
						end
					end
				else
					it.at(player, 0, 24)
				end
			end)
		end
		it.step(1)
		check(name .. ": nobody presses what is not there", not prompt(it, "Take the cord").Enabled)
		check(name .. ": a thread lifts somebody", ride(one))
		it.step(0.3)
		check(name .. ": slowly", one.Character.PrimaryPart.Position.Y < 20 and it.told[one].JellyUp and asked == 0)
		it.step(3)
		check(name .. ": all the way, and it costs nothing", one.Character.PrimaryPart.Position.Y > 35 and not it.hurt[one])
		check(name .. ": the crew sees what they see", asked > 0 and #it.load("Pings.luau").live(it.here.now) == 1 and it.told[one].JellySee)
		prompt(it, "Take the cord").Triggered:Fire(two)
		check(name .. ": not from the ground", not it.mind.cord)
		prompt(it, "Let go").Triggered:Fire(one)
		it.step(3)
		clean(it, one, name .. ": let go")
		check(name .. ": a spark up there", ride(one))
		it.mind.sparkAt = it.here.now
		until_(it, 8, function()
			return not it.Huge.Holds(one)
		end)
		check(`{name}: it tickles, {it.hurt[one]}`, it.hurt[one] == 15 and it.told[one].JellyZap)
		clean(it, one, name .. ": sparked")
		check(name .. ": up again", ride(one))
		it.step(3)
		prompt(it, "Take the cord").Triggered:Fire(one)
		prompt(it, "Take the cord").Triggered:Fire(one)
		check(name .. ": the cord comes along", it.mind.cord and it.told[one].JellyCord)
		it.step(2.5)
		clean(it, one, name .. ": with the cord")
		it.at(one, 0, 24)
		check(name .. ": out", until_(it, 15, function()
			return it.mind.mode == "Dim"
		end))
		it.step(0.3)
		check(`{name}: loot and a trophy, {#it.spawned}`, #it.spawned == 4)
		check(name .. ": nobody was under it", not it.hurt[two])
		it.step(38)
		check(name .. ": on again", it.mind.mode ~= "Dim")
		check(name .. ": somebody leaves from up there", ride(two))
		it.here.quit(two)
		it.step(0.5)
		check(name .. ": and it holds nobody", next(it.mind.riders) == nil)
		it.Giant.Unload()
		gone(it, name)
		finish(it, name)
	end

	for _, place in { "Desert", "Backrooms" } do -- the giant centipede
		local it = stage("Centipede", place)
		local name = "centipede " .. place
		local one, two = it.join(1, "One", it.V.new(0, 3, 24)), it.join(2, "Two", it.V.new(4, 3, 24))
		it.begin()
		it.state:SetAttribute("EndsAt", 9000)
		local rules = it.load("Creatures/Huge/Centipede.luau")
		local function solids(): number
			local count = 0
			for _, item in it.folder:GetChildren() do
				count += if item.Name == "HugeLong" then 1 else 0
			end
			return count
		end
		local function to(mode: string, seconds: number): boolean
			return until_(it, seconds, function()
				return it.mind.mode == mode
			end)
		end
		local function laces(): { any }
			local list = {}
			for _, item in T.part(it):GetDescendants() do
				if item.ClassName == "ProximityPrompt" and item.Name == "Tie together" then
					table.insert(list, item)
				end
			end
			return list
		end
		it.step(1)
		check(name .. ": nothing to tie yet", not laces()[1].Enabled)
		check(name .. ": it comes to a rest", to("Rest", 90))
		it.step(0.3)
		check(`{name}: a wall, {solids()}`, solids() >= 4)
		check(name .. ": every screen knows its way", type(T.part(it):GetAttribute("Trail")) == "string" and T.part(it):GetAttribute("Pace") == 0)
		laces()[1].Triggered:Fire(two)
		check(name .. ": not from the other end of the map", it.mind.ties == 0)
		for i = 1, #it.mind.laces do
			local lace = it.mind.laces[i]
			local at = rules.shoe(it.mind, lace.seg, lace.side)
			it.at(one, at.x, at.z)
			local x, z = it.spot(one)
			check(`{name}: the button is at the shoe, {i}`, laces()[i].Enabled and (laces()[i].Parent.WorldPosition - it.V.new(-x, 2, z)).Magnitude < 2)
			laces()[i].Triggered:Fire(one)
			laces()[i].Triggered:Fire(one)
			it.step(0.5)
		end
		check(`{name}: it trips, {it.mind.ties}`, it.mind.mode == "Trip" and it.told[one].LongTied == 2)
		check(name .. ": it lies there", to("Knot", 5))
		it.step(0.3)
		check(`{name}: loot and a trophy, {#it.spawned}`, #it.spawned == 4)
		it.at(one, 0, 24)
		check(name .. ": and up again", to("Run", 45))
		it.step(0.2)
		check(name .. ": nothing to bump into", solids() == 0)
		-- Somebody who stands in it is not shut in and not moved
		local seg = 6
		check(name .. ": once more", to("Rest", 90))
		it.Strike.Clear("Monster")
		it.at(two, 0, 24)
		check(name .. ": loot only once", #it.spawned == 4)
		it.here.quit(two)
		it.step(1)
		local x, z = rules.piece(it.mind, seg)
		it.at(one, x, z)
		it.step(0.5)
		local ox, oz = it.spot(one)
		check(name .. ": nobody is moved", (ox - x) ^ 2 + (oz - z) ^ 2 < 1)
		it.Giant.Unload()
		gone(it, name)
		finish(it, name)
	end

	for _, place in { "Desert", "Backrooms" } do -- the sky whale
		local it = stage("SkyWhale", place)
		local name = "whale " .. place
		local one, two = it.join(1, "One", it.V.new(0, 3, 24)), it.join(2, "Two", it.V.new(4, 3, 24))
		it.begin()
		it.state:SetAttribute("EndsAt", 9000)
		local function into(player: any): boolean -- they stand where it breathes in
			return until_(it, 90, function()
				return it.Huge.Holds(player)
			end, function()
				local mouth = it.mind.mouth
				if mouth then
					it.at(player, mouth.x, mouth.z)
				elseif it.mind.x ^ 2 + it.mind.z ^ 2 > 60 ^ 2 then
					it.at(player, it.mind.x, it.mind.z)
				end
			end)
		end
		check(name .. ": up through the swirl", into(one) and it.dropped[one])
		prompt(it, "Grind").Triggered:Fire(one)
		check(name .. ": not on the way up", it.mind.turns == 0)
		it.step(2)
		check(name .. ": it sits up there", one.Character.PrimaryPart.Position.Y > 30 and it.told[one].WhaleIn == 1)
		prompt(it, "Grind").Triggered:Fire(two)
		check(name .. ": nobody grinds from below", it.mind.turns == 0)
		check(name .. ": what it ate", type(T.part(it):GetAttribute("Belly")) == "string")
		prompt(it, "Get off").Triggered:Fire(one)
		it.step(2.5)
		clean(it, one, name .. ": down again")
		check(name .. ": once more", into(one))
		it.step(2)
		for _ = 1, 3 do
			prompt(it, "Grind").Triggered:Fire(one)
			prompt(it, "Grind").Triggered:Fire(one)
			it.step(0.6)
		end
		check(`{name}: it has to sneeze, {it.mind.mode}`, it.mind.mode == "Sneeze" and it.told[one].WhalePepper == 2)
		it.step(3)
		check(name .. ": out", it.mind.mode == "Dizzy" and not T.part(it):GetAttribute("Mouth"))
		it.step(1.5)
		clean(it, one, name .. ": sneezed out")
		check(`{name}: loot and a trophy, {#it.spawned}`, #it.spawned == 4)
		it.at(one, 0, 24)
		it.step(38)
		check(name .. ": again, and with a friend", into(one) and into(two))
		check(name .. ": loot only once", #it.spawned == 4)
		if it.Huge.Holds(one) then
			check(name .. ": an armchair each", one:GetAttribute("HugeVine") ~= two:GetAttribute("HugeVine"))
		end
		it.here.quit(two)
		it.step(0.3)
		check(name .. ": one of them left", it.mind.riders[2] == nil)
		it.Strike.Clear("Monster")
		it.Giant.Leave()
		clean(it, one, name .. ": crossed out")
		gone(it, name)
		check(name .. ": a new one", it.again().sneezes == 0)
		it.step(10)
		it.Giant.Unload()
		gone(it, name .. " at the end")
		finish(it, name)
	end

	for _, place in { "Desert", "Backrooms" } do -- the walking volcano
		local it = stage("WalkingVolcano", place)
		local name = "volcano " .. place
		local one, two = it.join(1, "One", it.V.new(0, 3, 24)), it.join(2, "Two", it.V.new(4, 3, 24))
		it.begin()
		it.state:SetAttribute("EndsAt", 9000)
		local function lava(): number
			local count = 0
			for _, item in it.folder:GetChildren() do
				count += if item.Name == "Zone" and item:GetAttribute("Kind") == "Lava" then 1 else 0
			end
			return count
		end
		check(name .. ": its steps are lakes", until_(it, 60, function()
			return lava() >= 2
		end))
		local turn = 0
		local function run() -- round it, or to and fro before its nose
			turn += 0.07
			local side = it.mind.side
			if side then
				local off = math.sin(turn * 1.7) * 14
				it.at(one, side.x - side.outX * 15 + side.outZ * off, side.z - side.outZ * 15 + side.outX * off)
			elseif place == "Desert" then
				it.at(one, it.mind.x + math.sin(turn) * 26, it.mind.z + math.cos(turn) * 26)
			end
		end
		check(`{name}: dizzy, {it.mind.mode}`, until_(it, 240, function()
			return it.mind.mode == "Daze"
		end, run))
		check(name .. ": whoever does it learns that it works", (it.told[one].PeakTurns or 0) >= 1 and not (it.told[two] and it.told[two].PeakTurns))
		it.step(3)
		check(`{name}: it sleeps, {it.mind.mode}`, it.mind.mode == "Nap")
		check(`{name}: loot and a trophy, {#it.spawned}`, #it.spawned == 4)
		it.step(20)
		check(name .. ": everything has cooled down", lava() == 0)
		it.at(one, 0, 24)
		it.step(20)
		check(name .. ": up again", it.mind.mode ~= "Nap")
		until_(it, 60, function()
			return lava() > 0
		end)
		check(name .. ": loot only once", #it.spawned == 4)
		it.Strike.Clear("Target")
		check(name .. ": its lava is its own", lava() > 0)
		it.Strike.Clear("Monster")
		check(name .. ": and goes with it", lava() == 0)
		it.here.quit(two)
		it.step(0.5)
		it.Giant.Leave()
		gone(it, name)
		check(name .. ": a new one", it.again().naps == 0)
		it.step(10)
		it.Giant.Unload()
		gone(it, name .. " at the end")
		finish(it, name)
	end

	-- The red pen crosses out each of them in the middle of whatever it does, and writes it again. So does the problem Double.
	for _, id in ALL do
		for _, place in { "Desert", "Backrooms" } do
			local it = stage(id, place)
			local name = `{id} {place}, crossed out`
			local one = it.join(1, "One", it.V.new(0, 3, 90))
			it.begin()
			it.state:SetAttribute("EndsAt", 9000)
			for round = 1, 8 do
				local seconds = 7 + round * 6.3
				it.step(seconds, function()
					local mind = it.mind
					if not it.Huge.Holds(one) then -- always where it is busy
						it.at(one, mind.x + math.sin(it.here.now * 2) * 6, math.max(6, mind.z + math.cos(it.here.now * 2) * 6))
					end
				end)
				it.Strike.Clear("Monster")
				it.Giant.Leave()
				clean(it, one, name)
				gone(it, name)
				it.step(10)
				gone(it, name .. " and for a while")
				check(name .. ": nobody is held", not it.Huge.Holds(one))
				it.sheet.twists = if round % 2 == 0 then { "Double", "Rage" } else {}
				local mind = it.again()
				local x, z = it.spot(one)
				check(`{name}: it comes back {mind.mode} right beside somebody`, mind.mode == "Away" or mind.mode == "Deep" or (x - mind.x) ^ 2 + (z - mind.z) ^ 2 > 30 ^ 2)
			end
			it.Giant.Unload()
			finish(it, name)
		end
	end
end
