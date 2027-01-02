--!strict
-- Rivers: which places have water that runs, that it leads past nothing that holds somebody, and the server's part of it in the forest.
return function(run: any, server: any, Field: any, theatre: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and not table.find(failed, rule) then
			table.insert(failed, rule)
		end
	end
	local here = theatre(true)
	local base = "src/run/server/"
	local River, Jungle = here.load("src/run/shared/River.luau"), here.load("src/run/shared/Jungle.luau")
	local Config = here.load("src/run/shared/RunConfig.luau")
	local Places = here.load("src/run/shared/Places.luau")

	-- The rules -----------------------------------------------------------------------------------------------
	local bed = { line = { { x = 0, z = 100 }, { x = 100, z = 100 }, { x = 200, z = 110 } }, half = 5, speed = 6, push = 5, stop = 180 }
	local dx, dz = River.push(bed, 50, 100)
	check("full speed in the middle", math.abs(dx - 5) < 0.01 and math.abs(dz) < 0.01)
	check("weak at the bank", (River.push(bed, 50, 104.9)) < 1.1 and (River.push(bed, 50, 104.9)) > 0.9)
	check("nothing outside and at the end", (River.push(bed, 50, 105.1)) == 0 and (River.push(bed, 185, 109)) == 0)
	local x, z, t, done = 10, 103, 0, false
	while not done and t < 60 do
		local nx, nz, over = River.drift(bed.line, x, z, 0.1, bed.speed, bed.stop)
		check("no jumps", over or (nx - x) ^ 2 + (nz - z) ^ 2 < 1)
		x, z, done = nx, nz, over
		t += 0.1
	end
	check("down to where it comes ashore", done and math.abs(t - 170 / 6) < 1)
	check("what falls in behind that is there at once", select(3, River.drift(bed.line, 195, 109, 0.1, 6, 180)) == true)

	-- Every land ----------------------------------------------------------------------------------------------
	local RUNS = { Forest = true, Jungle = true }
	for _, id in { "Forest", "Castle", "Jungle", "Beach", "Desert", "Graveyard", "Farm", "Arctic", "City", "Circus", "Volcano", "Underwater", "Moon", "Candyland", "Zoo", "ThemePark" } do
		local field = Field.of(id)
		for seed = 1, if RUNS[id] then 60 else 2 do
			local plan = field.plan(seed)
			check(`{id}: running water where there should be some`, (plan.current ~= nil) == (RUNS[id] == true))
			local river = plan.current
			if not river then
				continue
			end
			local wade = Places.List[id].wade
			check(`{id}: everybody walks against it`, Config.Speed.Walk * wade > river.push + 2 and Config.Speed.Carry * wade > river.push and river.push <= river.speed)
			local foot = field.walk(if id == "Jungle" then here.load(base .. "Open/Vale.luau").solid(plan) else plan, 2)
			local function dry(px: number, pz: number): boolean
				return foot[math.round(pz / field.Step) * field.Side + math.round((px + field.Half) / field.Step) + 1] ~= nil
			end
			if id == "Jungle" then
				local v = plan.vale
				check("the gorge runs from the waterfall to the pool", river.line[1].x == v.side * Jungle.Edge and river.line[2].x == v.pool)
				for _, one in v.ladders do -- at their foot
					local lx, lz = River.push(river, one.x, one.z + one.way * (Jungle.Lip + 3))
					check("a ladder is within reach", math.sqrt(lx * lx + lz * lz) < Config.Speed.Carry * wade * 0.6)
				end
				continue
			end
			for n = 1, 12 do
				local bx, bz = River.bank(river, n)
				check("forest: it comes ashore on dry ground on the capsule's side", not plan.wading(bx, bz) and not River.wet(river, bx, bz) and bz < (select(2, River.at(river.line, river.stop))) - 3)
				check("forest: and somebody gets there, close enough to pick it up", dry(bx, bz) or dry(bx - 3, bz) or dry(bx + 3, bz) or dry(bx, bz - 3))
				for _, thing in plan.things do
					check("forest: nothing stands there", math.abs(thing.x - bx) > thing.w / 2 or math.abs(thing.z - bz) > thing.d / 2)
				end
			end
			for _, spots in { plan.loot, plan.food } do
				for _, one in spots do
					check("forest: nothing starts in the water", not River.wet(river, one.x, one.z))
				end
			end
		end
	end

	-- The server's part, in the forest ------------------------------------------------------------------------
	local V, CF = here.Vector3, here.CFrame
	local beasts, lying, moved, drifted, downs = {} :: { any }, {} :: { any }, {} :: { any }, {} :: { any }, {} :: { any }
	local prey: any, bird: any = nil, nil
	local returned = 0
	here.load(base .. "Body.luau")
	here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Home = function()
		return false
	end, Contains = function()
		return false
	end })
	here.stand(base .. "Services/CarryService.luau", { Refloat = function(way)
		for _, one in downs do
			local to, exact = way(one.at)
			if to then
				one.at, one.exact = to.Position, exact
			end
		end
	end })
	local creatures: any = {
		Hunters = function()
			return beasts
		end,
		Prey = function()
			return prey
		end,
		Loose = function()
			return if prey then prey.mind.x else nil, if prey then prey.mind.z else nil
		end,
		Drift = function(one, x_, z_)
			drifted[one] = (drifted[one] or 0) + x_
			if one.mind then
				one.mind.x += x_
				one.mind.z += z_
			end
		end,
	}
	here.stand(base .. "Services/CreatureService.luau", creatures)
	here.stand(base .. "Services/StorageService.luau", {
		Lying = function()
			return lying
		end,
		High = function()
			return 2
		end,
		Float = function(id, at)
			for _, one in lying do
				if one.id == id then
					moved[id] = (moved[id] or 0) + 1
					one.position = at + V.new(0, 1, 0)
				end
			end
		end,
		Return = function(id, at)
			for _, one in lying do
				if one.id == id then
					returned += 1
					one.position = at + V.new(0, 1, 0)
				end
			end
		end,
	})
	local Currents = here.load(base .. "Currents.luau")
	local plan = Field.of("Forest").plan(3)
	local folder = here.make("Folder", "ContractMap")
	folder:SetAttribute("FloorY", -0.1)
	local now: any = { map = { plan = plan, folder = folder, place = function(point: any): any
		return CF.new(-point.X, point.Y + plan.height(point.X, point.Z), point.Z)
	end } }
	local river = plan.current
	local tools = { refloat = function(way)
		local to = bird and way(bird)
		if to then
			bird = to.Position
		end
	end }

	for round = 1, 2 do
		local state, clock = Currents.new(), 0
		local function pass(seconds: number)
			for _ = 1, math.floor(seconds * 10 + 0.5) do
				clock += 0.1
				Currents.step(now, state, clock, tools)
			end
		end
		local function say(rule: string): string
			return `round {round}: {rule}`
		end
		local sx, sz = River.at(river.line, 12)
		local player = here.join(round, `p{round}`, V.new(-sx, 1.4, sz))
		local root, humanoid = player.Character:FindFirstChild("HumanoidRootPart"), player.Character:FindFirstChildOfClass("Humanoid")
		root.Size, humanoid.HipHeight = V.new(2, 2, 1), 2
		Currents.person(now, player, true)
		local current = player:GetAttribute("Current")
		check(say("the stream carries"), current ~= nil and -current.X > 3 and current.Magnitude <= river.push + 0.3)
		for _, name in { "Swallowed", "Flight", "Ride", "Bubble" } do
			player:SetAttribute(name, true)
			Currents.person(now, player, true)
			check(say("not while something else has them"), player:GetAttribute("Current") == nil)
			player:SetAttribute(name, nil)
		end
		Currents.person(now, player, false)
		check(say("nobody on a bridge or on dry ground"), player:GetAttribute("Current") == nil)
		Currents.person(now, player, true)

		-- Loot all the way down, underneath the trunk and the bridge. What lies on a bridge or beside the water stays.
		local deck = plan.crossings[1]
		lying, moved, returned, drifted = { { id = 1, position = V.new(-sx, 0, sz) }, { id = 2, position = V.new(-deck.x, 1.2, deck.z) }, { id = 3, position = V.new(-sx, 1, sz + 9) } }, {}, 0, {}
		downs, bird = { { at = V.new(-sx, 0, sz) } }, V.new(-sx, 0, sz)
		local stream = { mind = { kind = { own = "Croc" } } }
		beasts = { { hunter = "small", x = sx, z = sz, body = 3 }, { hunter = "big", x = sx, z = sz, body = 5 }, { hunter = stream, x = sx, z = sz, body = 3 }, { hunter = "ghost", x = sx, z = sz, body = 2, walls = true }, { hunter = "dry", x = sx, z = sz + 20, body = 2 } }
		beasts[1].hunter, beasts[2].hunter, beasts[4].hunter, beasts[5].hunter = {}, {}, {}, {}
		pass(1)
		check(say("the first step takes no time"), moved[1] == 9)
		check(say("loot floats at the surface"), math.abs(lying[1].position.Y - 1 + 0.84) < 0.05 and -lying[1].position.X - sx > 4)
		check(say("and keeps dry on a bridge and on the bank"), not moved[2] and not moved[3])
		check(say("small monsters are pushed, big ones, ghosts and crocodiles are not"), (drifted[beasts[1].hunter] or 0) > 3 and not drifted[beasts[2].hunter] and not drifted[stream] and not drifted[beasts[4].hunter] and not drifted[beasts[5].hunter])
		check(say("whoever is down floats, exactly at the surface"), downs[1].exact == true and -downs[1].at.X - sx > 4)
		check(say("the put down target floats"), -bird.X - sx > 4 and bird.Y > 0.5)
		pass(80)
		local function ashore(at: any): boolean
			return not River.wet(river, -at.X, at.Z) and at.Z < 166 and math.abs(at.Y - 1 - plan.height(-at.X, at.Z)) < 0.3
		end
		check(say("all of it comes ashore"), returned == 1 and ashore(lying[1].position) and ashore(downs[1].at) and ashore(bird))
		local count = moved[1]
		pass(2)
		check(say("and stays there"), moved[1] == count and returned == 1)
		prey = { mind = { x = sx, z = sz } }
		pass(2)
		check(say("the thing to catch is pushed along"), prey.mind.x - sx > 6)
		prey, beasts = nil, {}
		Currents.clear()
		check(say("nothing stays behind"), player:GetAttribute("Current") == nil)
	end
	-- The same through the forest's own step, as a contract runs it.
	creatures.Wards = {}
	here.services.Debris = here.services.Debris or { AddItem = function() end }
	local PlaceService = here.load(base .. "Services/PlaceService.luau")
	PlaceService.Refloat = tools.refloat
	local wader = here.join(9, "wader", V.zero)
	local wx, wz = River.at(river.line, 12)
	local trunk, legs = wader.Character:FindFirstChild("HumanoidRootPart"), wader.Character:FindFirstChildOfClass("Humanoid")
	trunk.Size, legs.HipHeight = V.new(2, 2, 1), 2
	for round = 1, 2 do
		PlaceService.Load(now.map, "Forest", 3, 1)
		PlaceService.Open(0, 300)
		trunk.CFrame = CF.new(-wx, 1.4, wz)
		lying = { { id = 1, position = V.new(-wx, 0, wz) } }
		for i = 1, 20 do
			PlaceService.Step(i / 10)
		end
		check("a contract in the forest: wading and carried", wader:GetAttribute("Wade") == 0.8 and wader:GetAttribute("Current") ~= nil and -lying[1].position.X - wx > 8)
		trunk.CFrame = CF.new(-wx, 3, wz + 12)
		PlaceService.Step(2.1)
		check("a contract in the forest: out on the bank", wader:GetAttribute("Wade") == nil and wader:GetAttribute("Current") == nil)
		trunk.CFrame = CF.new(-wx, 1.4, wz)
		PlaceService.Step(2.2)
		PlaceService.Unload()
		check("a contract in the forest: over", wader:GetAttribute("Wade") == nil and wader:GetAttribute("Current") == nil and creatures.Drag == nil)
	end
	check(table.concat(here.errors, "; "), #here.errors == 0)
	return if #failed == 0 then `PASS rivers ({checks} checks)` else `FAILED {table.concat(failed, "; ")}`
end
