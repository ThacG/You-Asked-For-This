--!strict
-- The signs as they are built, part by part, on the pretend server: nothing solid goes through one, nobody hits one, each has an arrow,
-- and the road signs of the city lead along the streets to the capsule.
return function(theatre: any, id: string, layout: any): string
	local checks, failed = 0, {} :: { [string]: number }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass then
			failed[rule] = (failed[rule] or 0) + 1
		end
	end
	local here = theatre(true)
	here.services.MaterialService, here.services.Debris = here.make("MaterialService"), here.make("Debris")
	local ground = here.make("Terrain", "Terrain", here.workspace);
	for _, name in { "FillBlock", "SetMaterialSlot", "SetMaterialColor", "FillRegion", "FillCylinder", "FillBall", "FillWedge", "WriteVoxels", "WriteVoxelChannels", "Clear" } do
		(ground :: any)[name] = function() end
	end
	(ground :: any).GetMaterialColor = function()
		return nil
	end
	local Signs = here.load("src/run/server/Signs.luau")
	check("read from the south, east is on the right", Signs.side(0, 1, 1, 0) == 1 and Signs.side(0, -1, 1, 0) == -1)
	check("read from the east, north is on the right", Signs.side(1, 0, 0, -1) == 1 and Signs.side(-1, 0, 0, -1) == -1)
	check("straight on", Signs.side(0, 1, 0, -1) == 0)
	local builder = here.load(if id == "Supermarket" then "src/run/server/Maps/BigShop.luau" else "src/run/server/Maps/Rooms.luau")
	local boards, crossings, most = 0, 0, 0
	for seed = 1, if id == "City" then 6 else 2 do
		local map = builder.Build(here.CFrame.new(0, 10, 0), seed, nil, id)
		local solid, signs, parts = {}, {}, 0
		for _, part in map.folder:GetDescendants() do
			parts += 1
			if part:IsA("BasePart") then
				if part.Name == "Exit" and part:FindFirstChild("Sign") and part.Transparency ~= 1 then
					table.insert(signs, part)
				elseif part.CanCollide ~= false then
					table.insert(solid, part)
				end
			end
		end
		most = math.max(most, parts)
		for _, board in signs do
			boards += 1
			check("nobody bumps into it", board.CanCollide == false and board.CanQuery == false)
			local at, size = board.Position, board.Size
			if id ~= "City" then
				for _, part in solid do
					local turned = math.abs(part.CFrame.LookVector.Y) + math.abs(part.CFrame.RightVector.Y) > 0.01 or math.abs(part.CFrame.LookVector.X * part.CFrame.LookVector.Z) > 0.01
					if not turned then
						local gap, across = part.Position - at, math.abs(part.CFrame.RightVector.X) > 0.5
						local w, d = if across then part.Size.X else part.Size.Z, if across then part.Size.Z else part.Size.X
						check("nothing solid goes through it", math.abs(gap.X) >= (w + size.X) / 2 - 0.15 or math.abs(gap.Y) >= (part.Size.Y + size.Y) / 2 - 0.15 or math.abs(gap.Z) >= (d + size.Z) / 2 - 0.15)
					end
				end
			end
		end
		if id == "City" then
			local plan = map.plan or layout.plan(seed)
			local foot = layout.walk(plan, layout.Body.Player)
			local function steps(x: number, z: number): number
				return foot[math.round(z / layout.Step) * layout.Side + math.round((x + layout.Half) / layout.Step) + 1] or math.huge
			end
			local list = Signs.crossings(plan, foot)
			crossings += #list
			check("a sign at most crossings", #list >= 3)
			for _, one in list do
				check("somebody can stand there", steps(one.x, one.z) < math.huge)
				check("not on the road", not here.load("src/run/server/Open/Town.luau").road(plan.town, one.x, one.z))
				-- From crossing to crossing the walk gets shorter, so nobody is led in a circle.
				local ahead = math.huge
				for reach = 20, 60, 4 do
					ahead = math.min(ahead, steps(one.x + one.toX * reach, one.z + one.toZ * reach))
				end
				check("the way it shows is shorter", ahead < steps(one.x, one.z))
			end
		end
	end
	check("there are signs", boards > 0)
	local broken = {}
	for rule, n in failed do
		table.insert(broken, `{rule} ({n})`)
	end
	return `{id}: {boards} boards, {crossings} at crossings, up to {most} instances in a map, {checks} checks, {#broken} failed {table.concat(broken, ", ")}`
end
