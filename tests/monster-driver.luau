--!strict
-- Run the actual remote handler and creature step on the pretend server.
return function(theatre: any): string
	local here = theatre(true)
	local V, CF = here.Vector3, here.CFrame
	local path = "src/run/server/"
	local service = path .. "Services/"
	local creatures, hits, wrapped = {}, 0, false
	here.stand(service .. "CreatureService.luau", creatures)
	here.stand(service .. "CapsuleService.luau", { Threshold = CF.new(), Contains = function(at) return at.Z < 0 end })
	here.stand(service .. "CarryService.luau", { Saved = function() return false end })
	here.stand(service .. "JobService.luau", { Assist = function(_, p) return { who = p } end })
	here.stand(service .. "StateService.luau", { Hunt = here.make("RemoteEvent", "Hunt", here.replicated) })
	here.stand(service .. "ContractService.luau", {
		IsOpen = function() return true end, Target = function() return "Loose" end,
		ShiftStrike = function(p, why, away, share, catch)
			if wrapped then return end
			hits += 1
			if catch then p.Character:FindFirstChildOfClass("Humanoid").Health = 0 end
		end,
	})
	local Driver = here.load(path .. "MonsterDriver.luau")
	local M = here.load("src/run/shared/MonsterShift.luau")
	local Kinds = here.load(path .. "Creatures/Kinds.luau")
	local Grid = here.load(path .. "Creatures/Grid.luau")
	local Stimuli = here.load(path .. "Creatures/Stimuli.luau")
	local owner, crew = here.join(1, "Driver"), here.join(2, "Runner", V.new(0, 3, 55))
	owner.GetNetworkPing = function() return 0.1 end
	local model = here.make("Model", "Hunter")
	model.PrimaryPart = here.make("Part", "Body", model)
	model:PivotTo(CF.new(0, 3, 50))
	local floor = { side = 101, half = 100, step = 2, blocked = {}, low = {}, tall = {} }
	local scene = { now = 10, hunt = {pace = 1}, noises = Stimuli.new(), map = { place = CF.new } }
	for _, kind in M.Names do
		local s = M.new({1,2}, 9)
		s.turn, s.owner, s.kind = 1, 1, kind
		M.open(s, 1000 + here.now)
		Driver.bind(s)
		Driver.park(owner)
		local m = { kind = Kinds.List[kind], x = 0, z = 50, yaw = 0, mode = "Chase" }
		local a = { model = model, mind = m, world = { floor = floor, people = { {id = 2} } } }
		local function tick(stop)
			creatures.Driver(scene, a, stop == true, 0.05)
		end
		local function send(player, action)
			Driver.request(player, 1, 0, 1, action)
		end
		tick()
		send(owner, "Attack")
		assert(not s.input)
		here.run(20.1)
		send(crew, "Attack")
		assert(not s.input)
		send(owner, "Move")
		tick(true)
		assert(m.z == 50)
		tick()
		assert(m.z > 50 and m.z < 52)
		here.run(0.5)
		local before = hits
		wrapped = true
		send(owner, "Attack")
		tick()
		assert(hits == before)
		wrapped = false
		here.run(3)
		local wasX, wasZ = m.x, m.z
		a.world.people = {} -- inside a paper storm nothing that hunts sees anybody, but a player sees paper and strikes at it
		crew:SetAttribute("PaperFrom", here.workspace:GetServerTimeNow() - 1)
		crew:SetAttribute("PaperUntil", here.workspace:GetServerTimeNow() + 5)
		send(owner, "Attack")
		tick()
		assert(hits == before and crew:GetAttribute("PaperHit") == true, "the flock takes the blow")
		for _, name in { "PaperFrom", "PaperUntil", "PaperHit" } do
			crew:SetAttribute(name, nil)
		end
		here.run(3)
		send(owner, "Attack")
		tick()
		assert(hits == before, "nobody is hit who is not there")
		a.world.people = { { id = 2 } }
		m.x, m.z = wasX, wasZ
		here.run(3)
		send(owner, "Attack")
		tick()
		assert(hits == before+1 and s.scores["1"] == 45, kind)
		tick()
		assert((m.x^2 + (m.z-55)^2) >= 144)
		crew.Character:FindFirstChildOfClass("Humanoid").Health = 100
		m.x, m.z = 0, 25
		tick()
		here.run(5.1)
		tick()
		assert(m.x*m.x + m.z*m.z > 900)
		assert(Grid.open(floor, m.x, m.z))
		Driver.bind(nil)
		assert(creatures.Driver == nil)
	end
	return "Five drivers, head start, gear interruption, catches, exclusion zones and reset"
end
