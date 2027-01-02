--!strict
-- The same on the pretend server, with the real CreatureService: where the body of a monster is on the stairs, who can be hit from where, a
-- jump upstairs, a house that breaks, somebody who leaves in the middle, and the next contract.
return function(theatre: any, base: any): string
	local failed: { string }, checks = {}, 0
	local function check(rule: string, pass: any)
		checks += 1
		if not pass then
			table.insert(failed, rule)
		end
	end
	local S = "src/run/server/Services/"
	local here = theatre(false)
	setmetatable(here.services, { __index = function()
		return setmetatable({}, { __index = function(_, what: string): any
			return if string.find(what, "Added$") or string.find(what, "Removed$") then here.signal() else function() end
		end })
	end })
	here.workspace.Terrain = { FillBlock = function() end, Clear = function() end }
	here.replicated.Contracts = base
	local V, CF = here.Vector3, here.CFrame
	local State, Capsule = here.load(S .. "StateService.luau"), here.load(S .. "CapsuleService.luau")
	here.floor = Capsule.Threshold.Y
	State.Init()
	local Creatures, Floor = here.load(S .. "CreatureService.luau"), here.load("src/run/server/Floor.luau")
	local Upstairs, Grid, Brain = here.load("src/run/server/Upstairs.luau"), here.load("src/run/server/Creatures/Grid.luau"), here.load("src/run/server/Creatures/Brain.luau")
	local Layout = here.load("src/run/server/Open/Field.luau").of("City")
	Creatures.Start()
	local hits = {}
	Creatures.Hit = function(player, why)
		table.insert(hits, { player = player, why = why })
	end
	local function begin(seed: number): (any, any)
		local plan = Layout.plan(seed)
		local folder = here.make("Folder", "ContractMap", here.workspace)
		Floor.set(plan.height)
		local map = { id = "City", plan = plan, layout = Layout, folder = folder, homes = {}, place = function(at: any): any
			return Capsule.Threshold * CF.new(-at.X, at.Y + (if plan.height then plan.height(at.X, at.Z) else 0), at.Z)
		end }
		Creatures.Load(map, seed, 1, {}, { id = "Zombie", form = "Whole", scale = 1, size = "Usual" }, "Chicken", 1)
		Creatures.Open()
		return map, plan
	end
	local function at(map: any, x: number, z: number, high: number): any -- where the root of somebody is whose feet are this high
		return map.place(V.new(x, high + 3, z))
	end
	local function spot(plan: any, kind: string): (any, any)
		for _, home in Upstairs.homes(plan) do
			if home.kind == kind then
				local layer = Upstairs.layer(plan, 0, 3, 6.4, function()
					return 1
				end)
				local best
				for i, one in layer.home do
					if one == home and (not best or layer.up[i] > layer.up[best] + 0.5) then
						best = i
					end
				end
				return { x = layer.x[best], z = layer.z[best], up = layer.up[best] }, home
			end
		end
		return nil, nil
	end
	local map, plan = begin(1)
	local high, home = spot(plan, "Diner")
	check("the diner has an upstairs", high and high.up > 10)
	local hunters = Creatures.Hunters()
	check("the zombies are there", #hunters >= 1)
	local function join(id: number, name: string, place: any): any
		local player = here.join(id, name, place.Position)
		local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
		player.Character.PrimaryPart.Size, humanoid.HipHeight, humanoid.FloorMaterial = V.new(2, 2, 1), 2, here.Enum.Material.Wood
		return player
	end
	local function minds(): { any }
		local list = {}
		for _, one in Creatures.Hunters() do
			table.insert(list, one.hunter)
		end
		return list
	end
	local ann = join(1, "Ann", at(map, high.x, high.z, high.up))
	local longest, spent, steps = 0, 0, 0
	local function run(seconds: number, each: (() -> boolean?)?): boolean
		for _ = 1, seconds * 20 do
			local clock = os.clock()
			here.heartbeat:Fire(0.0501)
			clock = os.clock() - clock
			longest, spent, steps = math.max(longest, clock), spent + clock, steps + 1
			if each and each() then
				return true
			end
		end
		return false
	end
	-- They begin beside the house, and know that somebody is up there.
	local function near(list: { any }, far: number)
		for i, hunter in list do
			for turn = 0, 6.2, 0.2 do
				local x, z = home.x + math.sin(turn + i) * far, home.z + math.cos(turn + i) * far
				local id = Grid.nearest(hunter.world.floor, x, z)
				if id and math.sqrt(x * x + z * z) > 45 then
					local spot_ = Grid.at(hunter.world.floor, id)
					hunter.mind.x, hunter.mind.z, hunter.mind.up = spot_.x, spot_.z, nil
					break
				end
			end
		end
	end
	local all = minds()
	near(all, 34)
	local clockAt, most, worst, off = 0, 0, 0, 0
	local came = run(40, function(): boolean?
		clockAt += 0.05
		if clockAt % 1 < 0.05 then
			Creatures.Noise("Clatter", at(map, high.x, high.z, high.up).Position, 60)
		end
		local count = 0
		for _, hunter in all do
			local mind = hunter.mind
			count += if (mind.up or 0) > 4 then 1 else 0
			local y = hunter.model.PrimaryPart.Position.Y - map.place(V.new(mind.x, 0, mind.z)).Y
			worst = math.max(worst, math.abs(y - 1.5 - (mind.up or 0) - (mind.high or 0) - (mind.over or 0)))
			if (mind.up or 0) > 1.5 and not Upstairs.near(hunter.world.floor.upper, mind.x, mind.z, mind.up, 1, 1.6) then
				off += 1
			end
		end
		most = math.max(most, count)
		return #hits > 0
	end)
	check("somebody upstairs is caught upstairs", came and most >= 1)
	check(`the body stands on the steps, {worst} off`, worst < 0.05 and off == 0)
	local by = nil
	for _, hunter in all do
		by = if (hunter.mind.up or 0) > 4 and Brain.away(hunter.mind, high) < 12 then hunter else by
	end
	check("by one that stands on the same floor", by ~= nil)
	-- From below nobody is hit, whatever a monster does there.
	table.clear(hits)
	local one = all[1]
	one.mind.x, one.mind.z, one.mind.up = high.x, high.z, nil
	table.insert(one.mind.events, { "Hit", 1, "Grabbed" })
	here.heartbeat:Fire(0.0501)
	check("nobody is hit through the floor", #hits == 0)
	one.mind.x, one.mind.z, one.mind.up = high.x, high.z, high.up
	table.insert(one.mind.events, { "Hit", 1, "Grabbed" })
	here.heartbeat:Fire(0.0501)
	check("but on the floor they are", #hits == 1)
	-- A hop upstairs is still upstairs.
	local root, humanoid = ann.Character.PrimaryPart, ann.Character:FindFirstChildOfClass("Humanoid")
	local function theirs(): any
		for _, person in one.world.people do
			if person.id == 1 then
				return person
			end
		end
		return nil
	end
	run(0.5)
	local before = theirs()
	check(`they are known to be up there, {before and before.up}`, before and math.abs((before.up or 0) - high.up) < 0.6)
	-- The house breaks, and everybody is on the ground again.
	Upstairs.fall(plan, home.x, home.z)
	ann.Character:PivotTo(at(map, high.x, high.z, 0))
	one.mind.up, one.mind.x, one.mind.z = high.up, high.x, high.z
	run(2)
	local still = 0
	for _, hunter in all do
		still += if hunter.mind.up then 1 else 0
	end
	check("they fall with the house", still == 0)
	check("and nobody is upstairs any more", theirs() == nil or theirs().up == nil)
	-- Somebody calls one over, such as the inflatable boss. Glue holds it all the same, and lets go when it is dry and not before.
	local stuck = Creatures.Hunters()[1]
	local from = { x = stuck.hunter.mind.x, z = stuck.hunter.mind.z }
	Creatures.Stick(stuck.hunter, 2)
	local function calls(seconds: number): number
		for _ = 1, seconds * 20 do
			Creatures.Call(stuck.hunter, 0, 60, 8, 0.0501)
			here.heartbeat:Fire(0.0501)
		end
		return Brain.away(stuck.hunter.mind, from)
	end
	local held = calls(1.8)
	check(`glue holds whoever is called, it went {held} studs`, held < 0.5)
	local free = calls(3)
	check(`afterwards it comes, {free} studs`, free > 8)
	-- Ann leaves in the middle, and nothing breaks.
	here.quit(ann)
	check("somebody leaves", not run(3, function(): boolean?
		return #here.players:GetPlayers() > 0
	end))
	Creatures.Unload()
	map.folder:Destroy()

	-- The next contract, with four people on a roof and the most hunters there are.
	map, plan = begin(1)
	check("the next contract has its houses back", next(plan.fallen) == nil)
	high, home = spot(plan, "Diner")
	local crew = {}
	for i = 1, 4 do
		crew[i] = join(10 + i, `Crew{i}`, at(map, high.x + i * 0.3, high.z, high.up))
	end
	local jitter, ticks = Random.new(1), 0 -- a server that is sometimes slow, and the same way every time
	here.load("src/run/server/Turns.luau").clock = function(): number
		ticks += jitter:NextNumber() ^ 6 * 0.0015
		return ticks
	end
	Creatures.Load(map, 1, 6, { double = true }, { id = "Zombie", form = "Whole", scale = 1, size = "Usual" }, "Chicken", 1)
	for i = 1, 3 do
		Creatures.Bring({ id = "Gorilla", form = "Whole", scale = 1, size = "Usual" }, 90 * i, true)
	end
	Creatures.Open()
	all = minds()
	near(all, 50)
	longest, spent, steps, most = 0, 0, 0, 0
	table.clear(hits)
	run(30, function(): boolean?
		local count = 0
		for _, hunter in all do
			count += if (hunter.mind.up or 0) > 4 then 1 else 0
		end
		most = math.max(most, count)
		return false
	end)
	check(`{most} of {#all} are upstairs at once`, most <= Upstairs.Crowd + 1)
	-- However many there are, each of them gets its turn to think, also when some are knocked out.
	local list = Creatures.Hunters()
	local turns, real = {}, #list
	for i, hunter in list do
		hunter.hunter.mind.pinned = if i <= 3 then math.huge else nil
	end
	local slowest = 0
	local was = {}
	run(6, function(): boolean?
		for i, hunter in list do
			if hunter.hunter.thinkAt ~= was[i] then
				was[i], turns[i] = hunter.hunter.thinkAt, 0
			end
			turns[i] = (turns[i] or 0) + 1
			slowest = math.max(slowest, if i > 3 then turns[i] else 0)
		end
		return false
	end)
	check(`each of {real} gets its turn, the longest wait was {slowest} steps`, real > 12 and slowest <= 300)
	print(`{#all} hunters and four people on a roof: {math.round(spent / steps * 1e6)} us a step, {math.round(longest * 1e4) / 10} ms at most, {#hits} hits`)
	Creatures.Unload()
	return `{checks - #failed} passed, {#failed} failed\n{table.concat(failed, "\n")}`
end
