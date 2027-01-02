--!strict
-- How long a step of the server takes with fourteen hunters, on the real maps, with the real CreatureService on the pretend server. First the
-- crew stands on a roof, then on the ground far away, then half of them here and half of them there.
-- A busy computer makes single steps slow, so a few that took too long are no failure.
return function(theatre: any, base: any, id: string): string
	local failed: { string }, checks, notes: { string } = {}, 0, {}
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
	local Grid, Brain = here.load("src/run/server/Creatures/Grid.luau"), here.load("src/run/server/Creatures/Brain.luau")
	here.load("src/run/server/Turns.luau").clock = os.clock -- the clock of the pretend server stands still
	local Layout = here.load("src/run/server/Open/Field.luau").of(id)
	Creatures.Start()
	local hits = 0
	Creatures.Hit = function()
		hits += 1
	end
	local plan = Layout.plan(1)
	local folder = here.make("Folder", "ContractMap", here.workspace)
	Floor.set(plan.height)
	local map = { id = id, plan = plan, layout = Layout, folder = folder, homes = {}, place = function(at: any): any
		return Capsule.Threshold * CF.new(-at.X, at.Y + (if plan.height then plan.height(at.X, at.Z) else 0), at.Z)
	end }
	Creatures.Load(map, 1, 6, { double = true }, { id = "Zombie", form = "Whole", scale = 1, size = "Usual" }, "Chicken", 1)
	Creatures.Bring({ id = "Gorilla", form = "Whole", scale = 1, size = "Usual" }, 98, true)
	Creatures.Bring({ id = "Gorilla", form = "Whole", scale = 1, size = "Usual" }, 195, true)
	Creatures.Open()
	local list = Creatures.Hunters()
	check(`{#list} hunters`, #list > 12)
	local upper, top = list[1].hunter.world.floor.upper, 1
	for i, up in upper.up do
		top = if up > upper.up[top] + 0.5 then i else top
	end
	local roof, far, most = { x = upper.x[top], z = upper.z[top], up = upper.up[top] }, { x = 0, z = 60 }, 0
	for _, room in list[1].hunter.world.rooms do
		if Brain.away(room, roof) > most then
			far, most = room, Brain.away(room, roof)
		end
	end
	local crew = {}
	for i = 1, 4 do
		local player = here.join(i, `Crew{i}`, map.place(V.new(roof.x, roof.up + 3, roof.z)).Position)
		local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
		player.Character.PrimaryPart.Size, humanoid.HipHeight, humanoid.FloorMaterial = V.new(2, 2, 1), 2, here.Enum.Material.Wood
		crew[i] = player
	end
	local function put(i: number, at: any)
		crew[i].Character:PivotTo(map.place(V.new(at.x + i * 0.4, (at.up or 0) + 3, at.z)))
	end
	local function run(name: string, seconds: number)
		local all, spent, wait, turns = {}, 0, 0, {}
		local was = {}
		for step = 1, seconds * 20 do
			if step % 60 == 1 then -- somebody drops something, and all of them want to go there
				for i, player in crew do
					Creatures.Noise("Clatter", player.Character.PrimaryPart.Position, 120)
				end
			end
			local clock = os.clock()
			here.heartbeat:Fire(0.0501)
			clock = os.clock() - clock
			spent += clock
			table.insert(all, clock)
			for i, one in list do
				turns[i] = if one.hunter.thinkAt ~= was[i] then 0 else (turns[i] or 0) + 1
				was[i] = one.hunter.thinkAt
				wait = math.max(wait, turns[i])
			end
		end
		table.sort(all)
		local late = 0
		for _, one in all do
			late += if one > 0.006 then 1 else 0
		end
		local function ms(at: number): number
			return math.round(all[math.max(1, math.ceil(#all * at))] * 1e4) / 10
		end
		table.insert(notes, `{id}, {name}: {math.round(spent / #all * 1e6)} us a step, 99 of 100 under {ms(0.99)} ms, the worst {ms(1)} ms, {late} of {#all} over 6 ms, longest wait for a thought {wait} steps, {hits} hits`)
		check(`{name}: {late} steps of {#all} took longer than 6 ms`, late <= #all / 20) -- measured alone it is none, but other programs take their share
		check(`{name}: everybody gets a turn, the longest wait was {wait} steps`, wait <= 300)
	end
	for i = 1, 4 do
		put(i, roof)
	end
	run("on a roof", 40)
	for i = 1, 4 do
		put(i, far)
	end
	run("far away on the ground", 40)
	for i = 1, 4 do
		put(i, if i % 2 == 0 then roof else far)
	end
	run("here and there", 40)
	Creatures.Unload()
	return `{table.concat(notes, "\n")}\n{checks - #failed} passed, {#failed} failed\n{table.concat(failed, "\n")}`
end
