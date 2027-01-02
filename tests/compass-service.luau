--!strict
-- What the server tells the strips, on the pretend server: nothing of the target before somebody has seen it, who is down, pings, people
-- who leave or come late, and that the next contract starts blank.
return function(theatre: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass then
			table.insert(failed, rule)
		end
	end
	local here = theatre(true)
	local base = "src/run/server/"
	local V, CF = here.Vector3, here.CFrame
	local state: { [string]: any } = {}
	local sees, doubles, saved = false, 0, false
	here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Contains = function(at)
		return at.Z < 0
	end })
	here.stand(base .. "Floor.luau", { map = function(at)
		return -at.X, at.Z
	end })
	here.stand(base .. "Services/CarryService.luau", { Saved = function()
		return saved
	end })
	here.stand(base .. "Services/CreatureService.luau", { Sees = function()
		return sees
	end, Doubles = function()
		return doubles
	end })
	here.stand(base .. "Services/StateService.luau", { Set = function(name, value)
		state[name] = value
	end })
	local job: any = nil
	here.stand(base .. "Services/JobService.luau", { Nearest = function()
		return job
	end })
	local Service = here.load(base .. "Services/CompassService.luau")
	local Pings = here.load(base .. "Pings.luau")
	local folder = here.make("Folder", "ContractMap", here.workspace)
	local crew = {}
	local function arrive(id: number, name: string, z: number): any
		local player = here.join(id, name, V.new(0, 3, z))
		table.insert(crew, player)
		return player
	end
	local function put(player: any, x: number, y: number, z: number)
		player.Character:PivotTo(CF.new(x, y, z))
	end
	local ann, ben, cid = arrive(1, "Ann", 10), arrive(2, "Ben", 20), arrive(3, "Cid", -5)
	put(ann, 0, 3, 10)
	put(ben, 0, 3, 20)
	put(cid, 0, 3, -5)
	local target = V.new(137, 3, 283)
	for _, player in crew do
		player:SetAttribute("PerkCompass", 3)
	end
	local function step(now: number, at: any, open: boolean?)
		Service.Step(crew, now, at, open == true, folder)
	end

	step(0, target)
	check("nothing before the contract", state.Compass == nil)
	for round = 1, 3 do
		local start = round * 1000
		Service.Open(start)
		check("blank at the start", state.Compass == nil and ann:GetAttribute("CompassZone") == nil)
		sees, doubles = false, 0
		for now = start + 1, start + 59 do
			step(now, target)
			check("no word of the target", not string.find(state.Compass, "task") and not string.find(state.Compass, "137") and not string.find(state.Compass, "283"))
			check("no hint yet", ann:GetAttribute("CompassZone") == nil)
		end
		check("colleagues, but not who sits in the capsule", string.find(state.Compass, `"id":1`) and string.find(state.Compass, `"id":2`) and not string.find(state.Compass, `"id":3`))
		step(start + 61, target)
		local zone = ann:GetAttribute("CompassZone")
		check("a hint after a minute", type(zone) == "string")
		check("three numbers, and a wide one", #string.split(zone, ",") == 3 and tonumber(string.split(zone, ",")[2]) :: number >= 35)
		check("still no word of the target", not string.find(state.Compass, "task"))
		check("none inside the capsule is fine too", cid:GetAttribute("CompassZone") ~= nil)
		ann:SetAttribute("PerkCompass", 4)
		ben:SetAttribute("PerkCompass", 2)
		job = V.new(12.4, 3, 60)
		step(start + 61.5, target)
		check("no zone on a lesser compass", ann:GetAttribute("CompassZone") ~= nil and ben:GetAttribute("CompassZone") == nil)
		check("a side job only on the best compass", ann:GetAttribute("CompassJob") == "12,3,60" and ben:GetAttribute("CompassJob") == nil)
		job = nil
		doubles, sees = 2, true
		step(start + 62, target)
		check("no side job left, no mark", ann:GetAttribute("CompassJob") == nil)
		check("doubles give nothing away", not string.find(state.Compass, "task"))
		doubles = 0
		folder:SetAttribute("Dark", true)
		step(start + 63, target)
		check("too dark to see that far", not string.find(state.Compass, "task"))
		folder:SetAttribute("Dark", nil)
		put(ben, 100, 3, 200)
		step(start + 64, target)
		check("seen by one of them", string.find(state.Compass, `"task"`) and string.find(state.Compass, "137"))
		check("then the zone is gone", ann:GetAttribute("CompassZone") == nil)
		sees = false
		step(start + 65, V.new(-90, 3, 90))
		check("where it was, not where it ran", string.find(state.Compass, "137") and not string.find(state.Compass, `-90`))
		check("and not sure any more", string.find(state.Compass, `"sure":false`))
		step(start + 66, nil)
		check("in somebody's arms it has no mark", not string.find(state.Compass, "task"))
		step(start + 67, V.new(-90, 3, 90), true)
		check("dropped: everybody knows", string.find(state.Compass, `"sure":true`) and string.find(state.Compass, `-90`))
		Pings.add("key", V.new(44, 3, 55), here.workspace:GetServerTimeNow() + start + 9999)
		step(start + 68, nil)
		check("a ping", string.find(state.Compass, `"x":44`))
		put(ben, 0, 3, 20)
		ben.Character:FindFirstChild("Humanoid").Health = 0
		step(start + 69, nil)
		check("somebody down", string.find(state.Compass, `"d":true`))
		ben.Character:FindFirstChild("Humanoid").Health = 100
		Service.Unload()
		check("gone with the contract", state.Compass == nil and ann:GetAttribute("CompassZone") == nil and #Pings.live(0) == 0)
		step(start + 70, target)
		check("silent afterwards", state.Compass == nil)
	end
	-- One leaves in the middle, one comes late.
	Service.Open(9000)
	local dan = arrive(4, "Dan", 30)
	put(dan, 0, 3, 30)
	step(9001, target)
	check("the late one is there", string.find(state.Compass, `"id":4`))
	table.remove(crew, 2)
	here.quit(ben)
	step(9002, target)
	check("the one who left is not", not string.find(state.Compass, `"id":2`))
	ann.Character = nil
	step(9003, target)
	check("nor somebody without a body", not string.find(state.Compass, `"id":1`))
	Service.Reveal(target)
	step(9004, target)
	check("a clue shows it", string.find(state.Compass, "137"))
	check(`no errors: {table.concat(here.errors, "; ")}`, #here.errors == 0)
	return `{checks} checks, {#failed} failed {table.concat(failed, ", ")}`
end
