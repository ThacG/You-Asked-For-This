--!strict
-- What TrapService does when somebody stands on a trap, on the pretend server: clip, bell, dryer, puddle, parcel and the clean-up.
return function(theatre: any, Traps: any): string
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
	local told, noises, hits, laid = {} :: { string }, {} :: { number }, {} :: { any }, {} :: { any }
	local hunters, trips = {} :: { any }, 0
	here.stand(base .. "Services/CapsuleService.luau", { Threshold = CF.new(0, 0, 0), Contains = function()
		return false
	end })
	here.stand(base .. "Floor.luau", { map = function(at)
		return -at.X, at.Z
	end, at = function()
		return 0
	end })
	here.stand(base .. "Creatures/Giant.luau", { safe = function()
		return true
	end })
	here.stand(base .. "Services/CreatureService.luau", { Noise = function(_, _, loud)
		table.insert(noises, loud)
	end, Hunters = function()
		return hunters
	end, Trip = function()
		trips += 1
		return true
	end })
	here.stand(base .. "Services/CurseService.luau", { Safe = function()
		return false
	end })
	here.stand(base .. "Services/StateService.luau", { Tell = function(_, why)
		table.insert(told, why)
	end })
	here.stand(base .. "TrapPlan.luau", { lay = function()
		return { traps = laid }
	end })
	local Service = here.load(base .. "Services/TrapService.luau")
	local refuse = false
	Service.Hit = function(player, damage, why)
		table.insert(hits, { player, damage, why })
		return not refuse
	end
	Service.Start()
	local folder = here.make("Folder", "ContractMap", here.workspace)
	local map = { id = "Volcano", plan = {}, layout = {}, open = true, folder = folder, place = function(at)
		return CF.new(at.X, at.Y, at.Z)
	end }
	for i, kind in { "Clip", "Bell", "Dryer", "Glue" } do
		table.insert(laid, { kind = kind, x = i * 40, z = 0, phase = 0 })
	end
	local player = here.join(1, "Ann", V.new(0, 3, 500))
	local friend = here.join(2, "Ben", V.new(0, 3, 600))
	local function move(who: any, x: number, z: number?)
		who.Character:PivotTo(CF.new(x, 3, z or 0))
		local root = who.Character:FindFirstChild("HumanoidRootPart")
		root.Size, root.AssemblyLinearVelocity = V.new(2, 2, 1), V.new(0, 0, 0)
		who.Character:FindFirstChild("Humanoid").HipHeight = 2
	end
	move(player, 0, 500)
	move(friend, 0, 600)
	local clock = 1000
	local function workspace_now(): number
		return here.workspace:GetServerTimeNow()
	end
	local function step(seconds: number)
		for _ = 1, math.ceil(seconds * 10) do
			clock += 0.1
			here.now += 0.1
			Service.Step(clock)
		end
	end
	Service.Load(map, { seed = 3, spec = { location = "Volcano" } }, {}, nil)
	local scene = Service.Look()
	check("four traps stand", scene and #scene.traps == 4)
	local clip, glue = scene.traps[1], scene.traps[4]

	player:SetAttribute("Gait", "Sneak")
	move(player, 40)
	step(0.2)
	check("sneaking does not set the clip off", clip.state == "Armed")
	player:SetAttribute("Gait", "Walk")
	step(0.2)
	check("walking does", clip.state == "Shut" and player:GetAttribute("Pinned") ~= nil and told[#told] == "Clipped")
	check("not by yourself", not Service.Open(player, clip))
	check("not from far away", not Service.Open(friend, clip))
	move(friend, 44)
	check("a friend opens it", Service.Open(friend, clip) and player:GetAttribute("Pinned") == nil and told[#told] == "Unclipped")
	move(friend, 0, 600)
	step(0.2)
	check("it does not snap again at once", clip.state == "Rest")
	move(player, 0, 500)
	step(Traps.Clip.again + 0.5)
	check("then it is ready", clip.state == "Armed")
	move(player, 40)
	step(0.2)
	step(Traps.hold(9) + 0.5)
	check("it lets go by itself", player:GetAttribute("Pinned") == nil)

	move(player, 80)
	local before = #noises
	step(0.5)
	check("the bell rings once", #noises == before + 1 and noises[#noises] == Traps.loud(9) and told[#told] == "BellRung")

	move(player, 121)
	before = #hits
	step(Traps.Cycle + 0.1)
	check("the dryer blows once a turn", #hits == before + 1 and hits[#hits][3] == "HandDried" and hits[#hits][2] == Traps.Dryer.hurts)

	move(player, 160)
	step(0.2)
	check("the puddle is slow", player:GetAttribute("Glue") == Traps.Glue.pace)
	move(player, 0, 500)
	step(0.2)
	check("and only while in it", player:GetAttribute("Glue") == nil)

	-- A parcel for somebody who walks. The attribute stays, so the next one comes where they stand.
	before = #hits
	for _ = 1, 600 do
		move(player, 0, 500)
		player.Character:FindFirstChild("HumanoidRootPart").AssemblyLinearVelocity = V.new(8, 0, 0)
		if #scene.parcels > 0 then
			local at = scene.parcels[1].at
			move(player, at.X, at.Z)
		end
		step(0.1)
		if #hits > before then
			break
		end
	end
	check("a parcel lands and stuns", #hits > before and hits[#hits][3] == "Delivery" and player:GetAttribute("Pinned") ~= nil)

	-- One more parcel at this player. prepare runs when it is in the air.
	local function parcel(prepare: (() -> ())?)
		local had = #hits
		for _ = 1, 900 do
			local lies = scene.parcels[#scene.parcels]
			local coming = lies and not lies.landed
			local at = if coming then lies.at else nil
			move(player, if at then at.X else 0, if at then at.Z else 500)
			player.Character:FindFirstChild("HumanoidRootPart").AssemblyLinearVelocity = V.new(8, 0, 0)
			if coming and prepare and lies.lands - clock < 0.25 then
				prepare()
				prepare = nil
			end
			step(0.1)
			if #hits > had then
				return
			end
		end
	end
	step(5)
	refuse = true
	before = #hits
	parcel()
	check("a refused parcel does not stun", #hits > before and player:GetAttribute("Pinned") == nil)
	refuse = false
	step(5)
	parcel(function()
		player:SetAttribute("Pinned", workspace_now() + 30)
	end)
	check("a parcel keeps the longer time", (player:GetAttribute("Pinned") or 0) > workspace_now() + 20)
	player:SetAttribute("Pinned", nil)

	-- A clip that runs out does not end a longer stun.
	step(Traps.Clip.again + 5)
	clip.state, clip.victim, clip.over = "Shut", player, clock + 1
	player:SetAttribute("Pinned", clock + 4)
	move(player, 0, 500)
	step(1.5)
	check("the longer stun outlasts the clip", clip.state == "Rest" and player:GetAttribute("Pinned") ~= nil)
	step(3)
	check("and then it ends", player:GetAttribute("Pinned") == nil)

	table.insert(hunters, { x = 40, z = 0, power = 4, charging = true, hunter = {} })
	step(0.1)
	check("a strong one that charges breaks a trap", clip.state == "Broken")
	table.clear(hunters)
	table.insert(hunters, { x = 80, z = 0, power = 2, charging = false, hunter = {} })
	step(0.3)
	check("a bell is not a clip", trips == 0 and glue.state == "Armed")

	move(player, 160)
	step(0.2)
	Service.Unload()
	check("everything is cleared", player:GetAttribute("Pinned") == nil and player:GetAttribute("Glue") == nil and Service.Look() == nil and not clip.part.Parent)
	step(1)
	Service.Load(map, { seed = 4, spec = { location = "Volcano" } }, {}, nil)
	check("and the second round works", Service.Look() and #Service.Look().traps == 4)
	here.quit(player)
	Service.Unload()
	check("no errors", #here.errors == 0)

	return `{checks} checks, {if #failed == 0 then "0 failed" else `{#failed} FAILED: {table.concat(failed, " | ")}`}`
end
