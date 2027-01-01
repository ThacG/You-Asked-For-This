--!strict
-- The land of the jungle with its models in it: every one stands where its real size wants it, see scripts/blender/jungle/solids.py.
-- Nothing is drawn here. The pretend ShopDress writes down what it is asked to place, and where.
return function(load: any, theatre: any): string
	local checks, failed = 0, {} :: { string }
	local function check(rule: string, pass: any)
		checks += 1
		if not pass and not table.find(failed, rule) then
			table.insert(failed, rule)
		end
	end
	local here = theatre(true)
	local base = "src/run/server/"
	local V, CF = here.Vector3, here.CFrame
	local Jungle, List = here.load("src/run/shared/Jungle.luau"), here.load("src/run/shared/Furniture.luau").List
	local put: { { kind: string, at: any, scale: any, home: any } } = {}
	here.stand(base .. "Maps/ShopDress.luau", { Has = function()
		return true
	end, Put = function(home, kind, at, scale)
		local part = here.make("Part", kind, home)
		part.CFrame, part.Transparency, part.CanCollide = at, 0, false
		table.insert(put, { kind = kind, at = at, scale = scale, home = home })
	end })
	local Vines = here.load(base .. "Maps/Vines.luau")
	for seed = 1, 6 do
		table.clear(put)
		local plan = load.of("Jungle").plan(seed)
		local v = plan.vale
		local function say(rule: string): string
			return `seed {seed}: {rule}`
		end
		local function place(at: any): any
			return CF.new(-at.X, at.Y + plan.height(at.X, at.Z), at.Z)
		end
		local parts: { any } = {}
		local function block(parent: any, name: string, size: any, cf: any, color: any, more: any): any
			local part = here.make("Part", name, parent)
			part.Size, part.CFrame, part.Color, part.CanCollide, part.Transparency = size, cf, color, true, 0
			for key, value in more or {} do
				part[key] = value
			end
			table.insert(parts, part)
			return part
		end
		local made = Vines.build(here.make("Folder", "ContractMap"), CF.new(0, 0, 0), 0, plan, place, block)
		local function all(kind: string): { any }
			local list = {}
			for _, one in put do
				if one.kind == kind then
					table.insert(list, one)
				end
			end
			return list
		end
		local function top(name: string, near: number): number -- of the solid boxes with this name
			local high = -math.huge
			for _, part in parts do
				if part.Name == name and part.CanCollide and part.CFrame.Position.Y + part.Size.Y / 2 <= near then
					high = math.max(high, part.CFrame.Position.Y + part.Size.Y / 2)
				end
			end
			return high
		end

		-- Platforms: on the boards, the gaps of the railing towards the bridge and the ladder.
		local decks = all("TreeDeck")
		check(say("four platforms"), #decks == 4)
		for i, one in decks do
			local nest = v.nests[math.ceil(i / 2)]
			check(say("somebody stands on the boards"), math.abs(one.at.Position.Y + 1.9 - nest.y - Jungle.Up) < 0.01)
			check(say("the gaps look along the bridge"), math.abs(one.at:VectorToWorldSpace(V.new(0, 0, 1)).X) > 0.99)
		end
		for i, nest in made.nests do
			for _, part in nest.body:GetChildren() do
				if part.Name == "Ladder" then
					local x, z = -part.CFrame.Position.X, part.CFrame.Position.Z
					local home = v.nests[i].decks[if x < v.nests[i].x then 1 else 2]
					check(say("a ladder ends in the gap away from the bridge"), math.abs(z - home.z) < 0.01 and math.abs(math.abs(x - v.nests[i].x) - Jungle.Apart / 2 - 10) < 0.01)
				end
			end
		end

		-- The trunk.
		local trunk = all("GorgeTrunk")[1]
		check(say("the back of the trunk is flush with the banks"), trunk and math.abs(trunk.at.Position.Y + 13.2 - 0.25) < 0.01 and math.abs(top("Crossing", 0.3) - 0.25) < 0.02)

		-- The bridges: four parts that meet, sixteen boards, and their tops are what somebody walks on.
		local ropes, boards = all("RopeBridgePart"), all("BridgePlank")
		check(say("two bridges of four parts with four boards each"), #ropes == 8 and #boards == 32)
		for i, one in ropes do
			if i % 4 ~= 0 then
				check(say("the ropes meet"), math.abs(ropes[i + 1].at.Position.Z - one.at.Position.Z - 8 * one.scale.Z) < 0.01)
			end
		end
		for _, one in boards do
			check(say("the boards are level with the banks"), math.abs(one.at.Position.Y + 0.4 - 0.25) < 0.01)
		end
		for _, bridge in made.bridges do
			check(say("every plank of the rules is two boards"), #bridge.planks == Jungle.Planks)
			local last = -math.huge
			for _, set in bridge.planks do
				check(say("side by side, in order"), #set == 2 and math.min(set[1].CFrame.Position.Z, set[2].CFrame.Position.Z) > last)
				last = math.max(set[1].CFrame.Position.Z, set[2].CFrame.Position.Z)
			end
		end

		-- The waterfall runs down the face of its cliff.
		local cliff = all("WaterfallCliff")[1]
		local fall
		for _, part in parts do
			fall = if part.Name == "Waterfall" then part else fall
		end
		local seat = cliff.at:PointToObjectSpace(fall.CFrame.Position)
		check(say("the water covers the channel"), math.abs(seat.X - fall.Size.X / 2 + 4.1) < 0.02 and math.abs(seat.X + fall.Size.X / 2 - 3) < 0.02 and math.abs(seat.Y + fall.Size.Y / 2 - 28.3) < 0.02 and seat.Z - fall.Size.Z / 2 >= 0.69)
		check(say("and falls into the gorge"), cliff.at:VectorToWorldSpace(V.new(0, 0, 1)).X * -v.side < -0.99)

		-- The plants: both jaws on the hinge, the upper one open.
		for i, jaw in all("SnapJawTop") do
			local plant, low = all("SnapPlant")[i], all("SnapJawLow")[i]
			local hinge = plant.at:PointToObjectSpace(jaw.at.Position)
			check(say("the jaws turn at the back of the cup"), (hinge - V.new(0, 4.9, -3.1)).Magnitude < 0.01 and (low.at.Position - jaw.at.Position).Magnitude < 0.01)
			check(say("and the upper one opens upwards"), plant.at:VectorToObjectSpace(jaw.at:VectorToWorldSpace(V.new(0, 0, 1))).Y > 0.7)
		end

		-- The temple: the stone lies on the floor at the back, the stand in a bay, and the good thing on its plate.
		local stone, stand, plate = all("TempleBoulder")[1], all("IdolStand")[1], all("IdolPlate")[1]
		check(say("the stone lies behind the ramp"), math.abs(stone.at.Position.Y - 16.4) < 0.05 and math.abs(stone.at.Position.Z - v.temple.z - 20.2) < 0.01 and stone.at.Position.Z + 6 < v.temple.z + 26.4)
		local sx, sz = -stand.at.Position.X - v.temple.x, stand.at.Position.Z - v.temple.z
		check(say("the stand is on the floor of the hall"), math.abs(stand.at.Position.Y - 4) < 0.01 and math.abs(plan.height(v.temple.x + sx, v.temple.z + sz) - 4) < 0.05)
		check(say("free of the walls and of the stone"), sx - 2.5 > 7.2 and sx + 2.5 < 14 and sz - 2.5 > -13.6 and sz + 2.5 < -2.4)
		check(say("the plate lies on the stand"), math.abs(plate.at.Position.Y - stand.at.Position.Y - 4.5) < 0.01 and math.abs(made.plate.CFrame.Position.Y + 0.25 - 9) < 0.01)
		for i, solid in List.SlothTemple.solids do -- in the walls nobody finds it
			local inside = math.abs(sx - solid[1]) < solid[4] / 2 and math.abs(-sz - solid[3]) < solid[6] / 2 and solid[2] - solid[5] / 2 < 10 and solid[2] + solid[5] / 2 > 4.1
			check(say(`the stand is not in box {i} of the temple`), not inside)
		end
	end
	check(table.concat(here.errors, "; "), #here.errors == 0)
	return if #failed == 0 then `PASS jungle-models ({checks} checks)` else `{checks} checks, {#failed} failed. FAILED {table.concat(failed, "; ")}`
end
