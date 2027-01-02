--!strict
-- What only the jungle has on its land: the water in the gorge, what crosses it, the ladders, the vines, the platforms in the trees, the
-- plants that snap and the stone of the temple. Where the models have to stand comes from scripts/blender/jungle/solids.py. Without them
-- there are a few blocks instead. Everything here is for JungleActs to work and for JungleController to move.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Furniture = require(ReplicatedStorage.Run.Furniture)
local Jungle = require(ReplicatedStorage.Run.Jungle)
local ShopDress = require(script.Parent.ShopDress)

local WATER, WOOD, ROPE, LEAF, STONE = Color3.fromHex("3FA8A0"), Color3.fromHex("8A6540"), Color3.fromHex("C9A870"), Color3.fromHex("4E8A3C"), Color3.fromHex("A8987C")
local LOOSE = { CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false }
local HIDDEN = { CanCollide = true, CanTouch = false, CanQuery = false, CastShadow = false, Transparency = 1 }

local Vines = {}

export type Bridge = { folder: Folder, deck: Part, planks: { { BasePart } }, ropes: { BasePart }, hanging: { BasePart } } -- hanging: the two ends as ladders, once it is torn
export type Made = {
	bridges: { Bridge }, vines: { BasePart }, nests: { { body: Model, home: CFrame, low: number } }, plants: { BasePart }, flocks: { BasePart },
	stone: BasePart, plate: BasePart, folder: Instance, upper: { Vector3 }, foot: CFrame, deck: (number, number, number) -> number?, log: (number, number) -> (),
}

function Vines.build(parent: Instance, threshold: CFrame, feet: number, plan: any, place: (Vector3) -> CFrame, block: (...any) -> Part): Made
	local v: Jungle.Vale = plan.vale
	local function folder(name: string, home: Instance?): Folder
		local item = Instance.new("Folder")
		item.Name, item.Parent = name, home or parent
		return item
	end
	-- Map space to the world, with y from the floor of the capsule, whatever the ground does there.
	local function at(x: number, y: number, z: number): CFrame
		return threshold * CFrame.new(-x, feet + y, z)
	end
	-- The model if it is there, or a few blocks that stand for it: { x, y, z, w, h, d, colour }.
	local function show(home: Instance, kind: string, cf: CFrame, shapes: { { any } }, scale: Vector3?)
		if ShopDress.Has(kind) then
			ShopDress.Put(home, kind, cf, scale, true)
			return
		end
		for _, one in shapes do
			local part = block(home, kind, Vector3.new(one[4], one[5], one[6]), cf * CFrame.new(one[1], one[2], one[3]), one[7], LOOSE)
			part.Material = Enum.Material.Wood
		end
	end
	local bottom, near, far = -Jungle.Deep, Jungle.Middle - Jungle.Half, Jungle.Middle + Jungle.Half

	-- The stream, flowing from the waterfall to the pool.
	local stream = folder("Stream")
	local water = block(stream, "Water", Vector3.new(Jungle.Edge * 2 + 5, 0.3, Jungle.Half * 2 - 4), at(0, bottom + Jungle.Water, Jungle.Middle), WATER, LOOSE)
	water.Transparency, water.Reflectance = 0.25, 0.08
	water:SetAttribute("JungleStream", v.side) -- clients let it flow this way, see JungleController. Its X runs against the one of the map
	local pool = block(stream, "Water", Vector3.new(Jungle.Pool.w + 6, 0.3, 12), at(v.pool, bottom + Jungle.Water + 0.02, near), WATER, LOOSE)
	pool.Transparency, pool.Reflectance = 0.25, 0.08
	local cliff = at(v.side * (Jungle.Edge + 3), bottom, Jungle.Middle) * CFrame.Angles(0, v.side * math.pi / 2, 0)
	show(stream, "WaterfallCliff", cliff, { { 0, 15, -2, 38, 30, 12, Color3.fromHex("7E8468") }, { -11, 32, -2, 10, 4, 12, LEAF }, { 11, 32, -2, 10, 4, 12, LEAF } })
	local fall = block(stream, "Waterfall", Vector3.new(7.1, 28.3, 0.6), cliff * CFrame.new(-0.55, 14.15, 1), Color3.fromHex("CDEFF0"), LOOSE)
	fall.Transparency = 0.25
	CollectionService:AddTag(fall, "JungleFall")

	-- A ladder up a side of the gorge: something to climb, and a plate at its top to step on.
	local function ladder(home: Instance, x: number, z: number, way: number, open: boolean): { BasePart }
		local truss = Instance.new("TrussPart")
		truss.Name, truss.Size, truss.Anchored, truss.Color = "Ladder", Vector3.new(2, 20, 2), true, ROPE
		truss.CFrame = at(x, bottom / 2 + 0.2, z + way * (Jungle.Lip + 1))
		truss.Transparency, truss.CanCollide = if open and not ShopDress.Has("RopeLadder") then 0 else 1, open
		truss.CanQuery, truss.Parent = false, home
		local plate = block(home, "Step", Vector3.new(5, 0.5, Jungle.Lip + 1), at(x, 0, z + way * (Jungle.Lip / 2 - 0.5)), WOOD, { Material = Enum.Material.WoodPlanks, CanCollide = open, Transparency = if open then 0 else 1 })
		if open then
			show(home, "RopeLadder", at(x, bottom, z + way * (Jungle.Lip + 2.1)) * CFrame.Angles(0, if way == 1 then 0 else math.pi, 0), {})
		end
		return { truss :: any, plate }
	end
	local ladders = folder("Ladders")
	for _, one in v.ladders do
		ladder(ladders, one.x, one.z, one.way, true)
	end

	-- What crosses the gorge. The top is flush with both banks, so the same floor works for hunters and people.
	local bridges: { Bridge } = {}
	for _, one in v.crossings do
		if one.kind == "GorgeTrunk" then
			local row, home = Furniture.List.GorgeTrunk, folder("Trunk")
			local foot = at(one.x, 0.25 - Jungle.Bark, one.z)
			for _, solid in row.solids or {} do -- its back to walk on, its flanks a step lower, and nobody gets inside
				block(home, "Crossing", Vector3.new(solid[4], solid[5], solid[6]), foot * CFrame.new(solid[1], solid[2], solid[3]), WOOD, HIDDEN)
			end
			if ShopDress.Has("GorgeTrunk") then
				ShopDress.Put(home, "GorgeTrunk", foot)
			else
				local trunk = block(home, "Trunk", Vector3.new(row.d, row.h - 2, row.h - 2), at(one.x, -(row.h - 2) / 2 - 0.3, one.z) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromHex(row.color), LOOSE)
				trunk.Shape, trunk.Material = Enum.PartType.Cylinder, Enum.Material.Wood
			end
			continue
		end
		local home = folder("RopeBridge")
		local deck = block(home, "Crossing", Vector3.new(one.w, 0.5, one.d), at(one.x, 0, one.z), WOOD, HIDDEN)
		-- Four parts of rope with four boards each. Two boards are one plank of the rules, because they break together.
		local row, planks, ropes, sets = Furniture.List.RopeBridgePart, {}, {}, {}
		local sides, long = folder("Ropes", home), one.d / 4
		for i = 1, Jungle.Planks do
			sets[i] = folder("Plank", home)
		end
		for i = 1, 4 do
			local foot, scale = at(one.x, 0.25 - Jungle.Tread, one.z - one.d / 2 + (i - 0.5) * long), Vector3.new(1, 1, long / row.d)
			show(sides, "RopeBridgePart", foot, {
				{ -3.35, 4.55, 0, 0.25, 0.25, long, ROPE }, { 3.35, 4.55, 0, 0.25, 0.25, long, ROPE }, { -3.35, 2.4, 0, 0.18, 4.3, 0.18, ROPE }, { 3.35, 2.4, 0, 0.18, 4.3, 0.18, ROPE },
			}, scale)
			for _, board in row.moving or {} do
				show(sets[i * 2 - (if board[4] < 0 then 1 else 0)], "BridgePlank", foot * CFrame.new(board[2], board[3], board[4] * scale.Z), { { 0, 0.2, 0, 6.2, 0.4, 1.9, WOOD } }, scale)
			end
		end
		for i, set in sets do
			planks[i] = set:GetChildren()
		end
		for _, solid in row.solids or {} do -- nobody steps through the ropes
			block(sides, "Rope", Vector3.new(solid[4], solid[5], one.d), at(one.x + solid[1], 0.25 - Jungle.Tread + solid[2], one.z), ROPE, HIDDEN)
		end
		for _, side in { -1, 1 } do -- what the ropes are tied to. It stays when the bridge is gone
			for _, way in { -1, 1 } do
				block(home, "Post", Vector3.new(0.8, 6.4, 0.8), at(one.x + side * 3.5, 1.9, one.z + way * (one.d / 2 + 0.3)), Color3.fromHex("6E5238"), { Material = Enum.Material.Wood, CanCollide = false, CanQuery = false })
			end
		end
		for _, part in sides:GetChildren() do
			table.insert(ropes, part)
		end
		local hanging = ladder(home, one.x, near, 1, false)
		table.move(ladder(home, one.x, far, -1, false), 1, 2, 3, hanging)
		home:SetAttribute("Planks", Jungle.Planks)
		home:SetAttribute("At", at(one.x, 0, one.z).Position)
		CollectionService:AddTag(home, "JungleBridge")
		table.insert(bridges, { folder = home, deck = deck, planks = planks :: any, ropes = ropes :: any, hanging = hanging })
	end

	-- Trees that have no model yet get a crown, and every vine the branch it hangs from. Branch and vine go when the tree does.
	local tops, hung = folder("Crowns"), folder("Vines")
	if not ShopDress.Has("KapokTree") then
		for i, piece in plan.pieces do
			if piece.kind == "KapokTree" then
				local cf = place(Vector3.new(piece.x, feet, piece.z))
				local crown = block(tops, "Crown", Vector3.new(34, 18, 34), cf * CFrame.new(0, 48, 0), LEAF, LOOSE)
				crown.Shape, crown.Material = Enum.PartType.Ball, Enum.Material.Grass
				crown.Size = Vector3.new(26, 26, 26)
				crown:SetAttribute("Tree", i)
			end
		end
	end
	local vines: { BasePart } = {}
	for i, vine in v.vines do
		local tree = plan.pieces[vine.tree :: number]
		local tip, root = at(vine.x, vine.y + 0.5, vine.z).Position, at(tree.x, vine.y + 3, tree.z).Position
		local long, along = (tip - root).Magnitude, CFrame.lookAt((tip + root) / 2, tip)
		local branch = folder("Branch", hung)
		show(branch, "VineBough", along, { { 0, 0, 0, 1.6, 1.6, long + 1, Color3.fromHex("6E5238") } }, Vector3.new(1, 1, long / 16.3)) -- it is 16.3 long from the heart of the tree to the vine
		for _, part in branch:GetChildren() do
			part:SetAttribute("Tree", vine.tree)
		end
		local top = at(vine.x, vine.y, vine.z)
		local hook = block(hung, "VineHook", Vector3.one, top, LEAF, LOOSE)
		hook.Transparency = 1
		hook:SetAttribute("Index", i)
		hook:SetAttribute("Tree", vine.tree)
		for key, value in { X = vine.x, Y = vine.y, Z = vine.z } do
			hook:SetAttribute(key, value)
		end
		hook:SetAttribute("High", vine.high == true)
		CollectionService:AddTag(hook, "JungleVine") -- clients draw the vine and swing it, see JungleController
		vines[i] = hook
	end

	-- The platforms: two floors and a bridge, one model that sinks as a whole.
	local nests, upper = {}, {}
	for i, nest in v.nests do
		local body = Instance.new("Model")
		body.Name = "Nest"
		local y = nest.y + Jungle.Up
		for n, rect in Jungle.floors(nest) do
			local floor = block(body, "Deck", Vector3.new(rect.w, 1, rect.d), at(rect.x, y - 0.5, rect.z), WOOD, { Material = Enum.Material.WoodPlanks })
			if n == 1 then
				body.PrimaryPart = floor
			end
			if n < 3 and ShopDress.Has("TreeDeck") then
				floor.Transparency, floor.CastShadow = 1, false
				-- The gaps in its railing look along z. One belongs to the bridge, the other to the ladder and the vine.
				ShopDress.Put(body, "TreeDeck", at(rect.x, y - Jungle.Board, rect.z) * CFrame.Angles(0, math.pi * (n - 0.5), 0), nil, true)
			elseif n < 3 then
				for side = -1, 1, 2 do -- a railing on two sides, open towards the vine, the ladder and the bridge
					block(body, "Rail", Vector3.new(rect.w, 0.3, 0.3), at(rect.x, y + 2.6, rect.z + side * rect.d / 2), ROPE, LOOSE)
				end
			else
				for side = -1, 1, 2 do
					block(body, "Rail", Vector3.new(rect.w, 0.25, 0.25), at(rect.x, y + 3, rect.z + side * rect.d / 2), ROPE, LOOSE)
				end
			end
		end
		for n, deck in nest.decks do
			local way = if n == 1 then -1 else 1
			local truss = Instance.new("TrussPart")
			truss.Name, truss.Size, truss.Anchored, truss.Color, truss.CanQuery = "Ladder", Vector3.new(2, 18, 2), true, ROPE, false
			truss.CFrame = at(deck.x + way * Jungle.Rung, y - 9, deck.z)
			truss.Transparency = if ShopDress.Has("RopeLadder") then 1 else 0
			truss.Parent = body
			show(body, "RopeLadder", at(deck.x + way * (Jungle.Rung + 1.1), y - 19, deck.z) * CFrame.Angles(0, -way * math.pi / 2, 0), {})
			local ux, uz = deck.x + way * 5, deck.z + way * 5 -- beside the trunk
			table.insert(upper, Vector3.new(ux, 1.1 + y - plan.height(ux, uz), uz))
		end
		body:SetAttribute("Nest", i)
		body.Parent = parent
		CollectionService:AddTag(body, "JungleNest")
		for _, item in body:GetDescendants() do -- it sinks under whoever stands on it, and nobody may see the steps
			if item:IsA("BasePart") then
				CollectionService:AddTag(item, "Glide")
			end
		end
		nests[i] = { body = body, home = body:GetPivot(), low = 0 }
	end

	-- The plants: a hook for the server, clients move the two halves of the mouth.
	local plants, beds = {}, folder("Plants")
	for i, one in v.plants do
		local cf = place(Vector3.new(one.x, feet, one.z)) * CFrame.Angles(0, i * 2.4, 0)
		local home = Instance.new("Model")
		home.Name = "SnapPlant"
		local hook = block(home, "Hook", Vector3.one, cf * CFrame.new(0, 1, 0), LEAF, LOOSE)
		hook.Transparency = 1
		home.PrimaryPart = hook
		local purple, green = Color3.fromHex("8C4FB0"), Color3.fromHex("6FB04A")
		show(home, "SnapPlant", cf, { { 0, 0.3, 0, 9, 0.6, 9, green }, { 0, 2, 0, 2, 4, 2, green } })
		local hinge = cf * CFrame.new(0, Jungle.Hinge.y, Jungle.Hinge.z)
		show(home, "SnapJawLow", hinge, { { 0, -0.5, 3.4, 6.4, 0.8, 6.8, purple } })
		show(home, "SnapJawTop", hinge * CFrame.Angles(Jungle.Open, 0, 0), { { 0, 0.5, 3.4, 6.4, 0.8, 6.8, purple } }) -- open, as somebody sees it from afar
		hook:SetAttribute("Plant", i)
		CollectionService:AddTag(hook, "JunglePlant")
		home.Parent = beds
		plants[i] = hook
	end

	-- Where the parrots sit. Clients draw them.
	local flocks, perches = {}, folder("Parrots")
	for i, one in v.flocks do
		local hook = block(perches, "Flock", Vector3.one, place(Vector3.new(one.x, feet + 0.5, one.z)), LEAF, LOOSE)
		hook.Transparency = 1
		hook:SetAttribute("Flock", i)
		CollectionService:AddTag(hook, "JungleFlock")
		flocks[i] = hook
	end

	-- In the temple: the stone, and beside it the stand with its plate.
	local hall = folder("Temple")
	local sx, sy, sz = Jungle.roll(v, 0)
	local stone = block(hall, "TempleBoulder", Vector3.one * Jungle.Stone * 2, at(sx, sy, sz), STONE, { Shape = Enum.PartType.Ball, Material = Enum.Material.Slate })
	if ShopDress.Has("TempleBoulder") then
		stone.Transparency = 1
		ShopDress.Put(stone, "TempleBoulder", stone.CFrame, nil, true)
	end
	stone:SetAttribute("Z", v.temple.z) -- clients work out its way from here
	CollectionService:AddTag(stone, "JungleStone")
	local up, bx, bz = Jungle.Hall.up, v.temple.x + Jungle.Stand.x, v.temple.z + Jungle.Stand.z
	local stand, foot = Furniture.List.IdolStand, at(bx, up, bz)
	for _, solid in stand.solids or {} do
		block(hall, "IdolStand", Vector3.new(solid[4], solid[5], solid[6]), foot * CFrame.new(solid[1], solid[2], solid[3]), STONE, if ShopDress.Has("IdolStand") then HIDDEN else { Material = Enum.Material.Sandstone })
	end
	show(hall, "IdolStand", foot, {})
	local flat = foot * CFrame.new(0, (stand.moving :: any)[1][3], 0)
	local plate = block(hall, "IdolPlate", Vector3.new(3.4, 0.5, 3.4), flat * CFrame.new(0, 0.25, 0), Color3.fromHex("FFC933"), LOOSE)
	if ShopDress.Has("IdolPlate") then
		plate.Transparency = 1
		ShopDress.Put(plate, "IdolPlate", flat, nil, true)
	end
	CollectionService:AddTag(plate, "JunglePlate")
	for _, spot in { { -11, up + 7.5, -8 }, { 11, up + 7.5, -8 }, { 0, Jungle.Ramp.up + 11, 11 } } do -- light in both bays and over the ramp
		local lamp = block(hall, "Bulb", Vector3.one, at(v.temple.x + spot[1], spot[2], v.temple.z + spot[3]), STONE, LOOSE)
		lamp.Transparency = 1
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = Color3.fromHex("FFDCA8"), 26, 0.9, false, lamp
	end

	return {
		bridges = bridges, vines = vines, nests = nests, plants = plants, flocks = flocks, stone = stone, plate = plate, folder = parent, upper = upper, foot = cliff * CFrame.new(-0.55, 6, 4),
		deck = function(x: number, z: number, y: number): number?
			for i, nest in v.nests do
				local level = nest.y + Jungle.level(nests[i].low)
				if y > level - 2 and Jungle.aboard(nest, x, z) then
					return level
				end
			end
			return nil
		end,
		log = function(x: number, lean: number) -- a tree that fell right across the gorge
			local log = block(parent, "FallenTree", Vector3.new(4, 2.4, Jungle.Half * 2 + 14), at(x, -0.6, Jungle.Middle) * CFrame.Angles(0, lean, 0), Color3.fromHex("6E5238"), { Material = Enum.Material.Wood })
			CollectionService:AddTag(log, "JungleLog")
		end,
	}
end

return Vines
