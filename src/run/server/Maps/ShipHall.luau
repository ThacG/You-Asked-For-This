--!strict
-- The cruise ship's own building parts: the ballroom through all three decks with its gallery and chandelier, the way down into the hold,
-- the railings and lamps of the open deck, and what moves on the pieces of the plan. Rooms calls this, CruiseActs runs it on the server,
-- and CruiseController draws it. Until the models are there, plain blocks of the same sizes stand in.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Cruise = require(ReplicatedStorage.Run.Cruise)
local Furniture = require(ReplicatedStorage.Run.Furniture)
local PoolHall = require(script.Parent.PoolHall)
local ShopDress = require(script.Parent.ShopDress)

local ShipHall = {}

type Rect = Cruise.Rect
type Colors = { edge: Color3, trim: Color3, glow: Color3, ceiling: Color3, bulb: Color3? }

local BRASS, MAHOGANY, RED, STEEL = Color3.fromHex("C99B3A"), Color3.fromHex("6B3A26"), Color3.fromHex("8E2F33"), Color3.fromHex("8A949C")
local LINEN, INK, NIGHT = Color3.fromHex("F7F4EA"), Color3.fromHex("23252B"), Color3.fromHex("1C3A52")
local WARM = Color3.fromHex("FFD79A") -- see GLOW in scripts/blender/capsule/stage.py
local LOOSE = { CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }
local WAYS = { [0] = { 0, 1 }, { 1, 0 }, { 0, -1 }, { -1, 0 } }
ShipHall.Rail = 3.6 -- how high the railing of the gallery is
ShipHall.Bulwark, ShipHall.Bulkhead = 4, 11 -- the walls of the open deck: towards the sea, and between two parts of it

-- Where a point of the ballroom lies: u to one side and v out from its back wall. The same on every deck.
function ShipHall.from(net: Cruise.Net, x: number, z: number): (number, number)
	local way, off = WAYS[net.great], (z + 20) // Cruise.Deck * Cruise.Deck
	local dx, dz = x - net.hall.x, z - off - net.hall.z
	return dx * way[2] + dz * way[1], dx * way[1] + dz * way[2] + Cruise.Hall / 2
end

-- And back: map coordinates on the ground.
function ShipHall.at(net: Cruise.Net, u: number, v: number): (number, number)
	local way = WAYS[net.great]
	return net.hall.x + way[1] * (v - Cruise.Hall / 2) + way[2] * u, net.hall.z + way[2] * (v - Cruise.Hall / 2) + way[1] * u
end

-- A rectangle in u and v, in map coordinates of the ground.
local function rect(net: Cruise.Net, u1: number, u2: number, v1: number, v2: number): Rect
	local x1, z1 = ShipHall.at(net, u1, v1)
	local x2, z2 = ShipHall.at(net, u2, v2)
	return { x = (x1 + x2) / 2, z = (z1 + z2) / 2, w = math.abs(x1 - x2), d = math.abs(z1 - z2) }
end

-- The way down, as a hole in the floor of the ballroom. storey: in the ceiling of the hold it is the same hole.
function ShipHall.hatch(net: Cruise.Net, storey: number): { Rect }
	if net.flat then
		return {}
	end
	local hole = rect(net, -Cruise.Hatch.w / 2, Cruise.Hatch.w / 2, Cruise.Hatch.from, Cruise.Hatch.to)
	hole.z += storey * Cruise.Deck
	return { hole }
end

-- The middle of the gallery is air.
function ShipHall.void(net: Cruise.Net, storey: number): { Rect }
	local inner = Cruise.Hall / 2 - Cruise.Ring
	return { { x = net.hall.x, z = net.hall.z + storey * Cruise.Deck, w = inner * 2, d = inner * 2 } }
end

-- How high the ground is over the floor of its deck: on the grand stairs, and on the way down seen from the hold.
function ShipHall.height(net: Cruise.Net, x: number, z: number): number
	local storey = (z + 20) // Cruise.Deck
	if storey ~= 0 and storey ~= net.lower then
		return 0
	end
	local u, v = ShipHall.from(net, x, z)
	local stairs, hatch = Cruise.Stairs, Cruise.Hatch
	if storey == 0 then
		local middle, half = Cruise.flight(v - 10)
		if math.abs(math.abs(u) - middle) <= half and v >= 10 and v <= 10 + stairs.deep then
			return Cruise.Lift * (10 + stairs.deep - v) / stairs.deep
		end
	elseif math.abs(u) <= hatch.w / 2 and v >= hatch.from and v <= hatch.to then
		return Cruise.Lift * (v - hatch.from) / (hatch.to - hatch.from)
	end
	return 0
end

-- Is this point of the ground plan in the hole that the gallery runs round?
function ShipHall.air(net: Cruise.Net, x: number, z: number): boolean
	local inner = Cruise.Hall / 2 - Cruise.Ring
	return math.abs(x - net.hall.x) < inner and math.abs(z - net.hall.z) < inner
end

-- How high a wall of the open deck is. rooms: which room lies at a point of the map.
function ShipHall.wall(wall: any, room: (number, number) -> any, full: number): number
	local alongX = wall.w >= wall.d
	local a, b = room(wall.x + (if alongX then 0 else 2), wall.z + (if alongX then 2 else 0)), room(wall.x - (if alongX then 0 else 2), wall.z - (if alongX then 2 else 0))
	if (a and a.kind == "Gallery") or (b and b.kind == "Gallery") then
		return full
	end
	return if a and b then ShipHall.Bulkhead else ShipHall.Bulwark
end

-- The ballroom. Its walls up to the first ceiling and its furniture come from the plan like those of any other room.
-- low: that height. tools: place, block, paper and around of Rooms.
function ShipHall.Build(home: Instance, net: Cruise.Net, low: number, tools: any, colors: Colors): any
	local block, paper, place = tools.block, tools.paper, tools.place
	local box, tall, top = net.hall, Cruise.Tall, Cruise.Lift + low -- top: where the walls of the gallery end
	local middle = Vector3.new(box.x, 0, box.z)
	local function raise(from: number, to: number, plain: boolean?)
		for quarter = 0, 3 do
			local face = Vector3.new(WAYS[quarter][1], 0, WAYS[quarter][2])
			local side = Vector3.new(math.abs(face.Z), 0, math.abs(face.X))
			local thick = Vector3.new(math.abs(face.X), 0, math.abs(face.Z))
			local out = middle - face * Cruise.Hall / 2
			local wall = block(home, "Wall", side * Cruise.Hall + thick + Vector3.yAxis * (to - from), out + Vector3.yAxis * ((to + from) / 2 - 0.1), colors.edge, { CastShadow = false })
			if not plain then
				paper(wall, side.X > 0.5, to - from)
			end
			block(home, "Ledge", side * Cruise.Hall + Vector3.yAxis * 0.8 + thick * 1.8, out + face * 0.9 + Vector3.yAxis * (from + 0.2), BRASS, LOOSE)
		end
	end
	raise(low, Cruise.Lift, true)
	if net.flat then
		raise(Cruise.Lift, top) -- elsewhere these are walls of the gallery, with doors in them
		for _, one in PoolHall.without({ x = box.x, z = box.z, w = Cruise.Hall, d = Cruise.Hall }, ShipHall.void(net, 0) :: any) do
			block(home, "Floor", Vector3.new(one.w, 1, one.d), Vector3.new(one.x, Cruise.Lift - 0.6, one.z), MAHOGANY)
		end
		local lid = rect(net, -Cruise.Hatch.w / 2, Cruise.Hatch.w / 2, Cruise.Hatch.from, Cruise.Hatch.to)
		block(home, "Ledge", Vector3.new(lid.w, 0.3, lid.d), Vector3.new(lid.x, 0.05, lid.z), STEEL, { Material = Enum.Material.DiamondPlate })
	end
	raise(top, tall)
	local ceiling = block(home, "Ceiling", Vector3.new(box.w, 1, box.d), Vector3.new(box.x, tall + 0.4, box.z), colors.ceiling, { CastShadow = false })

	-- The railing round the gallery, open where the stairs arrive. With the models only brass rails and the stairs are seen, and these blocks
	-- just stop people.
	local inner, y = Cruise.Hall / 2 - Cruise.Ring, Cruise.Lift - 0.1
	local stairs = ShopDress.Has("ShipStairs")
	local function bar(u1: number, u2: number, v1: number, v2: number, dressed: boolean?) -- dressed: the railing is part of the stairs
		local one = rect(net, u1, u2, v1, v2)
		local w, d, ready = math.max(one.w, 0.5), math.max(one.d, 0.5), if dressed then stairs else ShopDress.Has("BrassRail")
		block(home, "Rail", Vector3.new(w, 0.5, d), Vector3.new(one.x, y + ShipHall.Rail - 0.25, one.z), BRASS, { Material = Enum.Material.Metal, Transparency = if ready then 1 else 0, CastShadow = not ready })
		block(home, "Rail", Vector3.new(w, ShipHall.Rail - 0.5, d), Vector3.new(one.x, y + (ShipHall.Rail - 0.5) / 2, one.z), MAHOGANY, { Transparency = if ready then 1 else 0.35, CastShadow = false })
		if ready and not dressed then
			local alongX, long = one.w > one.d, math.max(one.w, one.d)
			local count = math.max(1, math.round(long / 12))
			for i = 1, count do
				local off = (i - 0.5) * long / count - long / 2
				ShopDress.Put(home, "BrassRail", place(Vector3.new(one.x + (if alongX then off else 0), y, one.z + (if alongX then 0 else off))) * CFrame.Angles(0, if alongX then 0 else math.pi / 2, 0), Vector3.new(long / count / 12, ShipHall.Rail / 4, 1), true)
			end
		end
	end
	bar(-inner, inner, Cruise.Hall - Cruise.Ring, Cruise.Hall - Cruise.Ring)
	bar(-inner, -inner, Cruise.Ring, Cruise.Hall - Cruise.Ring)
	bar(inner, inner, Cruise.Ring, Cruise.Hall - Cruise.Ring)
	local arrives, half = Cruise.flight(0)
	local from, to = arrives - half, arrives + half
	bar(-inner, -to, Cruise.Ring, Cruise.Ring)
	bar(-from, from, Cruise.Ring, Cruise.Ring, true)
	bar(to, inner, Cruise.Ring, Cruise.Ring)
	local function edge(side: number, out: number, far: number): Vector3
		local flight, wide = Cruise.flight(far)
		local x, z = ShipHall.at(net, side * (flight + out * wide), 10 + far)
		return place(Vector3.new(x, Cruise.Lift * (1 - far / Cruise.Stairs.deep) + 1.9, z)).Position
	end
	local steps = 10
	for _, side in { -1, 1 } do -- and along both sides of the two flights. Nobody falls off sideways
		for _, out in { -1, 1 } do
			for i = 1, steps do
				local a, b = edge(side, out, (i - 1) * Cruise.Stairs.deep / steps), edge(side, out, i * Cruise.Stairs.deep / steps)
				block(home, "Rail", Vector3.new(0.4, ShipHall.Rail - 0.4, (a - b).Magnitude + 0.2), Vector3.zero, BRASS, { Transparency = if stairs then 1 else 0.35, CastShadow = false }).CFrame = CFrame.lookAt((a + b) / 2, b)
			end
		end
	end

	-- Brass lamps in their cages: under the gallery they hang from its floor, above it from an arm on the wall.
	local function lamp(u: number, high: number, v: number, range: number, bright: number, wall: boolean?)
		local x, z = ShipHall.at(net, u, v)
		local bulb: BasePart? = nil
		if ShopDress.Has("ShipGlobeLamp") and ShopDress.Has("ShipLampArm") then
			local at = place(Vector3.new(x, Cruise.Lift - 1.1, z)) -- right under the floor of the gallery
			if wall then
				local side = math.sign(u)
				local wx, wz = ShipHall.at(net, side * (Cruise.Hall / 2 - 0.5), v)
				local nx, nz = ShipHall.at(net, 0, v)
				at = place(Vector3.new(wx, high + 1, wz)) * CFrame.Angles(0, math.atan2(wx - nx, nz - wz), 0)
				ShopDress.Put(home, "ShipLampArm", at, nil, true)
				local hook = Furniture.List.ShipLampArm.moving[1]
				at *= CFrame.new(hook[2], hook[3], hook[4])
			end
			bulb = ShopDress.Put(home, "ShipGlobeLamp", at, nil, true).Glow_warm
		end
		if bulb then
			CollectionService:RemoveTag(bulb, "ShopGlow") -- a lamp that goes out with the others instead
			bulb.Name, bulb.Color = "Lamp", colors.bulb or colors.glow
		else
			bulb = block(home, "Lamp", Vector3.one * 2, Vector3.new(x, high, z), colors.bulb or colors.glow, { Shape = Enum.PartType.Ball, Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, CastShadow = false })
		end
		local light, on = Instance.new("PointLight"), bulb :: BasePart
		light.Range, light.Brightness, light.Color, light.Shadows, light.Parent = range, bright, colors.glow, false, on
		on:SetAttribute("State", "On")
		CollectionService:AddTag(on, "ShopLamp")
	end
	for _, u in { -35, 35 } do
		for _, v in { 22, 58 } do
			lamp(u, 15.6, v, 24, 0.9)
			lamp(u, 33, v, 26, 0.9, true)
		end
	end

	-- The chandelier. Clients swing it, so nobody bumps into it here. It falls like the museum's whale, see SmashService.
	local light = Instance.new("Folder")
	light.Name, light.Parent = "Thing", home
	local hang = place(Vector3.new(box.x, tall - 0.1, box.z))
	local ready = ShopDress.Has("ShipChandelier")
	local function piece(name: string, size: Vector3, at: Vector3, color: Color3, props: { [string]: any }?): Part
		local part = block(light, name, size, Vector3.new(box.x, at.Y, box.z), color, props)
		part.CFrame = place(Vector3.new(box.x, at.Y, box.z)) * CFrame.new(at.X, 0, at.Z)
		return part
	end
	local ring = Cruise.Light.floor - 0.6
	local foot = if ready then Cruise.Light.floor + Cruise.Light.hangs - 0.2 else ring + 16 -- where the rope ends
	local rope = piece("ShipChandelier", Vector3.new(0.4, tall - foot, 0.4), Vector3.new(0, (tall + foot) / 2, 0), BRASS, LOOSE)
	if ready then
		ShopDress.Put(light, "ShipChandelier", hang * CFrame.new(0, Cruise.Light.floor + Cruise.Light.hangs - tall, 0), nil, true)
	else
		piece("Pole", Vector3.new(1.4, 16, 1.4), Vector3.new(0, ring + 8, 0), BRASS, LOOSE)
		for i = 0, 7 do
			local turn = CFrame.Angles(0, i * math.pi / 4, 0)
			local arm = piece("Arm", Vector3.new(2.6, 0.9, 7.2), Vector3.new(0, ring, 0), BRASS, LOOSE)
			arm.CFrame = place(Vector3.new(box.x, ring, box.z)) * turn * CFrame.new(Cruise.Light.ring, 0, 0)
			local candle = piece("Candle", Vector3.new(0.8, 2.4, 0.8), Vector3.new(0, ring + 5, 0), colors.glow, { Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, CastShadow = false })
			candle.CFrame = place(Vector3.new(box.x, ring + 5, box.z)) * turn * CFrame.new(5, 0, 0)
		end
	end
	local function shine(range: number, bright: number, from: Instance)
		local one = Instance.new("PointLight")
		one.Range, one.Brightness, one.Color, one.Shadows, one.Parent = range, bright, colors.glow, false, from
	end
	shine(46, 1, rope)
	for _, part in light:GetChildren() do
		if not part:IsA("MeshPart") then
			continue
		elseif part.Material == Enum.Material.Neon then
			part.Color = colors.bulb or colors.glow
			shine(40, 2.2, part)
		else -- cut glass: light from inside shines through, and four small ones around it light the faces that one sees
			part.Transparency = 0.12
			shine(14, 1.5, part)
			for i = 0, 3 do
				local around = Instance.new("Attachment")
				around.Position, around.Parent = Vector3.new(math.cos(i * math.pi / 2 + 0.8) * 14.5, -3, math.sin(i * math.pi / 2 + 0.8) * 14.5), part
				shine(13, 1.6, around)
			end
		end
	end
	CollectionService:AddTag(light, "HangingWhale") -- clients let it fall, see SightsController
	CollectionService:AddTag(light, "ShipChandelier")
	light:SetAttribute("Hangs", hang) -- where it is fixed, for clients

	return {
		bays = {}, ceiling = ceiling, loot = {}, box = box, light = light,
		whale = { home = light, kind = "ShipChandelier", x = box.x, z = box.z, high = if ready then Cruise.Light.floor + Cruise.Light.hangs - Furniture.List.ShipChandelier.h else ring - 1, reach = 11, crush = 10, w = 20, d = 20, hall = { x = box.x, z = box.z, w = box.w, d = box.d } },
	}
end

-- A model's front looks along +Z, so this turns it out of the back wall of the ballroom.
function ShipHall.turn(net: Cruise.Net): CFrame
	local way = WAYS[net.great]
	return CFrame.Angles(0, math.atan2(-way[1], way[2]), 0)
end

export type Ship = {
	home: Folder, safe: Model?, domes: { Model }, holes: { BasePart }, guest: BasePart, fore: { any },
	lights: any, rope: BasePart?, wheel: BasePart?, pumps: { BasePart }, waiters: { BasePart }, stage: BasePart?, swans: { BasePart },
}

-- Everything that moves or can be used. homes: the folders of the pieces of the plan.
function ShipHall.Fit(folder: Instance, plan: any, homes: { Folder }, hall: any, tools: any, colors: Colors): Ship
	local place, block = tools.place, tools.block
	local net: Cruise.Net = plan.ship
	local home = Instance.new("Folder")
	home.Name, home.Parent = "Ship", folder
	local function facing(one: Cruise.Use, y: number): CFrame
		return place(Vector3.new(one.x, y, one.z)) * CFrame.Angles(0, one.turn, 0)
	end
	-- The parts of a model that are models of their own. Clients turn them.
	local function limbs(parent: Instance, kind: string, at: CFrame)
		for _, one in Furniture.List[kind].moving or {} do
			ShopDress.Put(parent, one[1], at * CFrame.new(one[2], one[3], one[4]) * CFrame.Angles(0, math.rad(one[5] or 0), 0), nil, true)
		end
	end
	-- A model with a block as its heart, or the block alone.
	local function thing(kind: string, at: CFrame, tag: string, solid: boolean?, index: number?): Model
		local row, ready = Furniture.List[kind], ShopDress.Has(kind)
		local model = Instance.new("Model")
		model.Name = kind
		local core = Instance.new("Part")
		core.Name, core.Anchored, core.Size, core.Color, core.Material = "Core", true, Vector3.new(row.w, row.h, row.d), Color3.fromHex(row.color), Enum.Material.SmoothPlastic
		core.CFrame, core.CanCollide, core.CanTouch = at * CFrame.new(0, row.h / 2, 0), solid == true, false
		core.Transparency, core.CastShadow, core.CanQuery = if ready then 1 else 0, not ready, solid == true
		core.Parent, model.PrimaryPart = model, core
		ShopDress.Put(model, kind, at)
		if ready then
			limbs(model, kind, at)
		end
		model:SetAttribute("Index", index)
		model.Parent = home
		CollectionService:AddTag(model, tag)
		return model
	end
	-- Something to put a prompt on, where the plan already has the model. Nobody sees it.
	local function spot(name: string, one: Cruise.Use, y: number, index: number?): BasePart
		local part = block(home, name, Vector3.one, Vector3.new(one.x, y, one.z), BRASS, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
		part.CFrame = facing(one, y)
		part:SetAttribute("Index", index)
		CollectionService:AddTag(part, name)
		return part
	end

	local safe: Model? = nil
	local track = net.safe
	if track then
		safe = thing("ShipSafe", place(Vector3.new(track.x - track.mark * track.run, -0.1, track.z)), "ShipSafe", true)
		for _, side in { -1, 1 } do -- two rails in the floor, and the brass mark at the end that counts
			block(home, "Track", Vector3.new(track.run * 2 + Cruise.Safe.w, 0.1, 0.5), Vector3.new(track.x, -0.07, track.z + side * 2.2), STEEL, { Material = Enum.Material.Metal, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
		end
		local mark = block(home, "ShipMark", Vector3.new(Cruise.Safe.w + 0.6, 0.12, Cruise.Safe.d + 0.6), Vector3.new(track.x + track.mark * track.run, -0.06, track.z), BRASS, { Material = Enum.Material.Metal, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
		CollectionService:AddTag(mark, "ShipMark")
	end
	local domes: { Model } = {}
	for i, one in net.domes do
		domes[i] = thing("SilverDome", facing(one, 3.9), "ShipDome", false, i)
	end
	for i, piece in plan.things do -- the jelly trembles before anybody feels the swell
		local row = Furniture.List[piece.kind]
		if row and row.moving and piece.turn and ShopDress.Has(piece.kind) then
			limbs(homes[i], piece.kind, place(Vector3.new(piece.x, -0.1, piece.z)) * CFrame.Angles(0, piece.turn, 0))
			for _, part in homes[i]:GetChildren() do
				if part.Name == "BuffetJelly" then
					CollectionService:AddTag(part, "ShipJelly")
				end
			end
		end
		if piece.kind == "BuffetTable" and not ShopDress.Has("BuffetJelly") then
			local turn = piece.turn or 0
			local jelly = block(home, "ShipJelly", Vector3.new(2, 2.6, 2), Vector3.new(piece.x + math.cos(turn) * 9, 5.2, piece.z + math.sin(turn) * 9), Color3.fromHex("58B86A"), { Transparency = 0.25, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
			CollectionService:AddTag(jelly, "ShipJelly")
		elseif piece.kind == "SunPool" then
			block(home, "Water", Vector3.new(22, 0.2, 22), Vector3.new(piece.x, 1.7, piece.z), Color3.fromHex("3E9C92"), { Transparency = 0.35, Reflectance = 0.1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
		end
	end
	local holes: { BasePart } = {}
	for i, one in net.portholes do -- the night outside, and a brass ring around it
		holes[i] = thing("PortholePanel", facing(one, 1.4), "ShipPorthole", false, i).PrimaryPart :: BasePart
		if not ShopDress.Has("PortholePanel") then
			local glass = block(home, "Glass", Vector3.new(0.3, 5, 5), Vector3.zero, NIGHT, { Shape = Enum.PartType.Cylinder, Reflectance = 0.15, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
			glass.CFrame = facing(one, 5.6) * CFrame.new(0, 0, 0.45) * CFrame.Angles(0, math.pi / 2, 0)
		end
	end
	local guest = net.guest :: Cruise.Use
	local door = thing("ShipCabinDoor", facing(guest, -0.1), "ShipGuestDoor", false).PrimaryPart :: BasePart
	block(home, "GuestLamp", Vector3.new(1.6, 0.5, 0.4), Vector3.zero, colors.glow, { Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }).CFrame = facing(guest, 10.8)

	-- Plates in the floor whose arrow shows where the next swell pushes. One in every large room, where nothing stands.
	for _, room in plan.rooms do
		if not room.wide or room.kind == "Stairs" or room.id == 1 then
			continue
		end
		local best: Point?, near = nil, math.huge
		for dx = -12, 12, 4 do
			for dz = -12, 12, 4 do
				local x, z, clear = room.box.x + dx, room.box.z + dz, true
				for _, list in { plan.things, plan.walls } :: { { any } } do
					for _, item in list do
						clear = clear and (math.abs(item.x - x) > item.w / 2 + 3.4 or math.abs(item.z - z) > item.d / 2 + 3.4)
					end
				end
				if clear and Cruise.free(net, x, z) and dx * dx + dz * dz < near then
					best, near = { x = x, z = z }, dx * dx + dz * dz
				end
			end
		end
		if best then
			local plate = block(home, "SwellPlate", Vector3.new(6, 0.12, 4), Vector3.new(best.x, -0.06, best.z), BRASS, { Material = Enum.Material.Metal, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
			CollectionService:AddTag(plate, "SwellPlate")
		end
	end

	if not net.flat then -- the way down, closed underneath, with a railing on both sides
		local hatch, deep = Cruise.Hatch, net.lower :: number
		local run, half = hatch.to - hatch.from, hatch.w / 2
		local turn, slope = ShipHall.turn(net), math.atan(Cruise.Lift / run)
		local long = math.sqrt(run ^ 2 + Cruise.Lift ^ 2)
		local function lay(name: string, u: number, v: number, y: number, size: Vector3, tilt: number, color: Color3, props: { [string]: any }?)
			local x, z = ShipHall.at(net, u, v)
			block(home, name, size, Vector3.zero, color, props).CFrame = place(Vector3.new(x, y, z + deep * Cruise.Deck)) * turn * CFrame.Angles(-tilt, 0, 0)
		end
		lay("Ramp", 0, (hatch.from + hatch.to) / 2, Cruise.Lift / 2 - 0.1 - 0.5 / math.cos(slope), Vector3.new(hatch.w, 1, long), slope, MAHOGANY)
		for i = 1, 5 do
			local high = Cruise.Lift * (i - 1) / 5
			if high > 1 then
				lay("Side", 0, hatch.from + (i - 0.5) * run / 5, high / 2 - 0.1, Vector3.new(hatch.w, high, run / 5), 0, MAHOGANY)
			end
		end
		for _, side in { -1, 1 } do
			lay("Rail", side * (half + 0.3), (hatch.from + hatch.to) / 2, Cruise.Lift / 2 + 1.6, Vector3.new(0.5, ShipHall.Rail, long), slope, BRASS, { Transparency = if ShopDress.Has("ShipStairs") then 1 else 0.35, CastShadow = false })
		end
	end

	for _, part in if colors.bulb then folder:GetDescendants() else {} do -- lamps that belong to a model
		if part:IsA("MeshPart") and part.Material == Enum.Material.Neon and part.Color == WARM then
			part.Color = colors.bulb
		end
	end
	local pumps, waiters, swans = {}, {}, {}
	for i, one in net.pumps do
		pumps[i] = spot("ShipPumpUse", one, 4, i)
	end
	for i, one in net.lift or {} do
		waiters[i] = spot("ShipWaiter", one, 4, i)
	end
	for i, one in net.swans do
		swans[i] = spot("ShipSwans", one, 3, i)
	end
	return {
		home = home, safe = safe, domes = domes, holes = holes, guest = door, fore = {}, lights = hall and hall.light,
		rope = if net.rope then spot("ShipHorn", net.rope, 5) else nil, wheel = if net.wheel then spot("ShipWheelUse", net.wheel, 5) else nil,
		pumps = pumps, waiters = waiters, stage = if net.stage then spot("ShipStage", net.stage, 5) else nil, swans = swans,
	}
end
type Point = Cruise.Point

-- One lamp of a string over the open deck, its wire, and a pole at either end.
function ShipHall.String(home: Instance, block: any, left: number, z: number, first: boolean, last: boolean)
	block(home, "Wire", Vector3.new(40, 0.12, 0.12), Vector3.new(left + 20, 13.1, z), INK, LOOSE)
	for _, one in { { first, left + 1 }, { last, left + 39 } } :: { { any } } do
		if one[1] then
			block(home, "LampPole", Vector3.new(0.5, 13.3, 0.5), Vector3.new(one[2], 6.5, z), LINEN, LOOSE)
		end
	end
end

-- A door of steel that falls shut while the ship leans. What stops everybody is one block, the rest is for the eyes. Clients let it drop.
function ShipHall.Gate(parent: Instance, wall: Rect, high: number, block: any): Instance
	local alongX, long = wall.w >= wall.d, math.max(wall.w, wall.d)
	local home = Instance.new("Folder")
	home.Name = "Gate"
	local function slab(name: string, wide: number, tall: number, deep: number, y: number, color: Color3, props: { [string]: any })
		block(home, name, if alongX then Vector3.new(wide, tall, deep) else Vector3.new(deep, tall, wide), Vector3.new(wall.x, y, wall.z), color, props)
	end
	slab("Stop", long, high, 1, high / 2 - 0.1, STEEL, { Transparency = 1 })
	slab("Bar", long, high, 0.6, high / 2 - 0.1, LINEN, LOOSE)
	for _, y in { 2, high - 2 } do
		slab("Bar", long, 1, 0.8, y, RED, LOOSE)
	end
	slab("Bar", 2.4, 2.4, 1, high / 2, BRASS, LOOSE)
	CollectionService:AddTag(home, "PlaceGate")
	CollectionService:AddTag(home, "ShipDoor")
	home.Parent = parent
	return home
end

return ShipHall
