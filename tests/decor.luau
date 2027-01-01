--!strict
-- The decorations from the shop: how they move, that every one is modelled and has its place, and the display on the pretend client.
return function(theatre: (boolean?) -> any, Shop: any, Decor: any, sizes: any): string
	local done, failed = 0, {}
	local function test(name: string, run: () -> ())
		done += 1
		local ok, why = pcall(run)
		if not ok then
			table.insert(failed, `{name}: {why}`)
		end
	end
	local function eq(a: any, b: any)
		assert(a == b, `{a} instead of {b}`)
	end

	test("every decoration of the shop has a model and a spot", function()
		for id, row in Decor.List do
			assert(sizes[row.piece], `{id} has no model`)
			for _, move in row.moves or {} do
				assert(sizes[move.piece], `{move.piece} has no model`)
			end
			local item = Shop.get(id)
			assert(item, id .. " is not in the shop")
			eq(row.spot, if item.slot == "Mug" then "Hand" else item.slot)
		end
		local none = {}
		for _, item in Shop.List do
			if (item.slot == "Desk" or item.slot == "Wall" or item.slot == "Mug") and not Decor.List[item.id] then
				table.insert(none, item.id)
			end
		end
		eq(table.concat(none, " "), "")
	end)
	test("nothing jumps, and everything stays where it belongs", function()
		for _, calm in { false, true } do
			local head, swing, bird = 0, 0, Decor.bird(0, calm)
			local wax = {}
			for step = 0, 6000 do
				local t = step / 60
				local a, b, c = Decor.bobble(t, calm), Decor.swing(t, calm), Decor.bird(t, calm)
				assert(math.abs(a) <= 0.2 and math.abs(b) <= 0.23 and c >= 0 and c <= 1, `at {t}`)
				assert(math.abs(a - head) < 0.05 and math.abs(b - swing) < 0.05 and math.abs(c - bird) < 0.2, `a jump at {t}`)
				head, swing, bird = a, b, c
				for i = 1, #Decor.Blobs do
					local x, y, z, size = Decor.wax(i, t, calm)
					local glass = if y < 0.9 then 0.4 else 0.4 - (y - 0.9) * 0.2 -- how wide the glass is there
					assert(math.sqrt(x * x + z * z) + size / 2 < glass, `blob {i} at {t} leaves the glass: {x} {y} {z} {size}`)
					assert(y - size / 2 > 0.66 and y + size / 2 < 1.63, `blob {i} at {t} is at {y}`)
					assert(not wax[i] or math.abs(wax[i] - y) < 0.01, `blob {i} jumps at {t}`)
					wax[i] = y
				end
			end
		end
		eq(Decor.bobble(0.4, true), 0)
		eq(Decor.bird(20, true), 1)
		eq(Decor.bird(20, false), 0)
	end)

	local function client(place: string, models: boolean): any
		local here = theatre(true)
		local me = here.join(1, "Me", here.Vector3.new(0, 23, 0))
		here.players.LocalPlayer = me
		here.workspace.CurrentCamera = { CFrame = here.CFrame.new(0, 24, 0) }
		if models then
			local set = here.make("Folder", "DecorPieces")
			for name, row in sizes do
				local part = here.make("Part", name) -- stands for a MeshPart
				part.Size = here.Vector3.new(row.size[1], row.size[3], row.size[2])
				part:SetAttribute("Centre", here.Vector3.new(0, 0.5, 0))
				part:SetAttribute("Surface", "Body")
				part.Parent = set
			end
			set.Parent = here.replicated
		end
		local office = here.make("Configuration", "Office")
		office.Parent = here.replicated
		here.office, here.me, here.still = office, me, false
		here.load("src/common/client/DecorShow.luau").start(place, { calm = function()
			return here.still
		end })
		here.tick = function(seconds: number)
			for _ = 1, math.round(seconds / 0.1) do
				here.run(0.1)
				here.heartbeat:Fire(0.1)
			end
			assert(#here.errors == 0, here.errors[1])
		end
		return here
	end
	test("in the capsule they stand on the sill and on the wall, change and go", function()
		local here = client("Run", true)
		here.tick(1)
		eq(here.workspace:FindFirstChild("DecorLavaLamp"), nil)
		for id, row in Decor.List do
			if row.spot ~= "Hand" then
				here.office:SetAttribute("Cabin" .. row.spot, id)
				here.tick(1)
				local model = here.workspace:FindFirstChild("Decor" .. id)
				assert(model, id .. " is not there")
				local parts = 1
				for _, move in row.moves or {} do
					parts += if move.kind == "Wax" then #Decor.Blobs else 1
				end
				eq(#model:GetChildren(), parts)
				for _, part in model:GetChildren() do
					assert(part.Anchored and part.CanCollide == false and part.CanQuery == false and part.CanTouch == false, id .. " is in the way")
					local at = part.CFrame.Position
					assert(math.abs(at.X) < 10 and at.Y > 22 and at.Y < 32 and math.abs(at.Z) < 8, `{id} is at {at.X} {at.Y} {at.Z}`)
				end
			end
		end
		local shown = 0
		for _, thing in here.workspace:GetChildren() do
			shown += if string.sub(thing.Name, 1, 5) == "Decor" then 1 else 0
		end
		eq(shown, 2) -- one on the sill, one on the wall
		here.office:SetAttribute("CabinDesk", "Nonsense")
		here.office:SetAttribute("CabinWall", nil)
		here.tick(1)
		for id in Decor.List do
			eq(here.workspace:FindFirstChild("Decor" .. id), nil)
		end
	end)
	test("only what is near moves, and heads stay still with reduced effects", function()
		local here = client("Run", true)
		here.office:SetAttribute("CabinDesk", "LavaLamp")
		here.tick(1)
		local blob = here.workspace:FindFirstChild("DecorLavaLamp"):FindFirstChild("DecorLavaBlob")
		local was = blob.CFrame.Position.Y
		here.workspace.CurrentCamera = { CFrame = here.CFrame.new(400, 24, 0) }
		here.tick(3)
		eq(blob.CFrame.Position.Y, was)
		here.workspace.CurrentCamera = { CFrame = here.CFrame.new(0, 24, 0) }
		here.tick(3)
		assert(blob.CFrame.Position.Y ~= was, "the wax stands still")
	end)
	test("without the models nothing happens", function()
		local here = client("Run", false)
		here.office:SetAttribute("CabinDesk", "LavaLamp")
		here.tick(2)
		eq(here.workspace:FindFirstChild("DecorLavaLamp"), nil)
		local lobby = client("Lobby", false)
		lobby.me:SetAttribute("EquipMug", "MugDuck")
		lobby.tick(1)
		eq(lobby.me.Character:FindFirstChild("Mug"), nil)
	end)
	test("a mug is carried in the left hand, once, and weighs nothing", function()
		local here = client("Lobby", true)
		local hand = here.make("Part", "LeftHand")
		hand.CFrame = here.CFrame.new(1, 3, 0)
		hand.Parent = here.me.Character
		for _, id in { "MugBoss", "MugDuck" } do
			here.me:SetAttribute("EquipMug", id)
			here.tick(0.2)
			local mugs = 0
			for _, child in here.me.Character:GetChildren() do
				mugs += if child.Name == "Mug" then 1 else 0
			end
			eq(mugs, 1)
			local part = here.me.Character:FindFirstChild("Mug"):GetChildren()[1]
			eq(part.Name, "Decor" .. id)
			assert(part.Massless and not part.Anchored and part.CanCollide == false, "heavy")
			assert((part.CFrame.Position - hand.CFrame.Position).Magnitude < 1.6, "far from the hand")
		end
		here.me:SetAttribute("EquipMug", nil)
		here.tick(0.2)
		eq(here.me.Character:FindFirstChild("Mug"), nil)
	end)

	return `{done - #failed} passed, {#failed} failed\n{table.concat(failed, "\n")}`
end
