--!strict
-- What only the zoo has on its land: the track and the little train, the leaves of the gates, levers, hatches and buckets, the heads and
-- mouths that move, the pond, the tyre and the sprinklers. Stand-in shapes until their models exist, with the names the models will have.
-- ZooActs works all of it, ZooController moves it. Walls, houses and animals that stand still are pieces of the plan, see Open/Park.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Furniture = require(ReplicatedStorage.Run.Furniture)
local Zoo = require(ReplicatedStorage.Run.Zoo)
local ShopDress = require(script.Parent.ShopDress)

local YELLOW, IRON, WATER, GOLD = Color3.fromHex("F2B92C"), Color3.fromHex("3A4A44"), Color3.fromHex("4FA3B5"), Color3.fromHex("FFC933")
local LOOSE = { CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false }
local HIDDEN = { CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false, Transparency = 1 }
local FOOD = { Fruit = "D9503F", Fish = "7FA9C0", Leaves = "6FA83C" } :: { [string]: string }

local ZooBuild = {}

export type Made = {
	folder: Folder, yards: { Configuration }, mouth: BasePart, head: { Seat }, train: { BasePart }, seats: { Seat }, -- seats: two in every wagon, then the ones on the nose
	gate: (Instance, any) -> Instance, gadget: (any, number) -> BasePart, bucket: (string) -> BasePart, at: (number, number, number) -> CFrame, ride: (number) -> (),
}

function ZooBuild.build(parent: Folder, threshold: CFrame, feet: number, plan: any, place: (Vector3) -> CFrame, block: (...any) -> Part): Made
	local park: Zoo.Park = plan.zoo
	local function folder(name: string, home: Instance?): Folder
		local item = Instance.new("Folder")
		item.Name, item.Parent = name, home or parent
		return item
	end
	-- Map space to the world, with y from the ground. Everything in here stands on level ground.
	local function at(x: number, y: number, z: number): CFrame
		return threshold * CFrame.new(-x, feet + y, z)
	end
	local function within(yard: Zoo.Yard, u: number, v: number, y: number): CFrame -- looks at the gate
		local x, z = Zoo.spot(yard, u, v)
		return at(x, y, z) * CFrame.Angles(0, -Zoo.turn(yard), 0)
	end
	-- The model if it is there, or one plain block that is as big.
	local function show(home: Instance, kind: string, cf: CFrame, props: { [string]: any }?)
		if ShopDress.Has(kind) then
			ShopDress.Put(home, kind, cf, nil, true)
			return
		end
		local row = Furniture.List[kind]
		local part = block(home, kind, Vector3.new(row.w, row.h, row.d), cf * CFrame.new(0, row.h / 2, 0), Color3.fromHex(row.color), LOOSE)
		for key, value in props or {} :: { [string]: any } do
			(part :: any)[key] = value
		end
	end
	local function lamp(home: Instance, cf: CFrame, range: number)
		local bulb = block(home, "Bulb", Vector3.one, cf, GOLD, HIDDEN)
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = Color3.fromHex("FFC36A"), range, 1.2, false, bulb
	end

	-- What clients need to work out the train, the march and the yards for themselves. Nobody learns where anything hides from it.
	parent:SetAttribute("Base", at(0, 0, 0))
	for name, ring in { Track = park.track, March = park.march } do
		for key, value in ring :: any do
			parent:SetAttribute(name .. key, value)
		end
	end
	parent:SetAttribute("Halt", park.halt)
	parent:SetAttribute("Aviary", Vector3.new(park.aviary.x, 0, park.aviary.z))
	for i, one in park.crossings do
		parent:SetAttribute(`Crossing{i}`, one.s)
	end
	for i, one in park.sprinklers do
		parent:SetAttribute(`Sprinkler{i}`, place(Vector3.new(one.x, feet, one.z)).Position)
	end
	CollectionService:AddTag(parent, "Zoo")

	-- The track, and the crossings with boards over the rails.
	local rails = folder("Track")
	local long = Zoo.length(park.track)
	local count = math.floor(long / 10)
	for i = 1, count do
		local x, z, dx, dz = Zoo.along(park.track, i * long / count)
		show(rails, "ZooTrack", at(x, -0.35, z) * CFrame.Angles(0, -math.atan2(dx, dz), 0))
	end
	for _, one in park.crossings do
		local x, z, dx, dz = Zoo.along(park.track, one.s)
		local cf = at(x, 0.1, z) * CFrame.Angles(0, -math.atan2(dx, dz), 0)
		block(rails, "Crossing", Vector3.new(10, 0.35, 12), cf, Color3.fromHex("8A6540"), { Material = Enum.Material.WoodPlanks, CanCollide = false, CanQuery = false })
		for _, side in { -1, 1 } do -- a post with a yellow cross says what comes here
			local post = cf * CFrame.new(side * 6.4, 0, side * 6)
			block(rails, "CrossingPost", Vector3.new(0.5, 7, 0.5), post * CFrame.new(0, 3.5, 0), IRON, LOOSE)
			for _, lean in { -1, 1 } do
				block(rails, "CrossingSign", Vector3.new(0.3, 0.7, 4), post * CFrame.new(0, 6.4, 0) * CFrame.Angles(lean * math.pi / 4, 0, 0), YELLOW, LOOSE)
			end
		end
	end

	-- The enclosures: one Configuration each, which says what is going on there, and the parts that move.
	local yards: { Configuration }, leaves, moving = {}, folder("Leaves"), folder("Moving")
	local pond = folder("Water")
	local mouth: BasePart = nil :: any
	local head: { Seat } = {}
	local function seat(home: Instance, name: string): Seat
		local item = Instance.new("Seat")
		item.Name, item.Size, item.Transparency = name, Vector3.new(1.6, 0.4, 1.6), 1
		item.Anchored, item.CanCollide, item.CanTouch, item.CanQuery, item.CastShadow = true, false, false, false, false
		item.Parent = home
		return item
	end
	local function pool(yard: Zoo.Yard, spot: { u: number, v: number, wide: number }, color: string?)
		local water = block(pond, "Water", Vector3.new(0.3, spot.wide * 2, spot.wide * 2), within(yard, spot.u, spot.v, 0.08) * CFrame.Angles(0, 0, math.pi / 2), if color then Color3.fromHex(color) else WATER, LOOSE)
		water.Shape, water.Transparency, water.Reflectance = Enum.PartType.Cylinder, 0.15, 0.06
		water:SetAttribute("Still", true) -- the net of light on it, see OutdoorController
		local shore = block(pond, "Shore", Vector3.new(0.3, spot.wide * 2 + 2.6, spot.wide * 2 + 2.6), within(yard, spot.u, spot.v, 0.02) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromHex("4B3D2E"), LOOSE)
		shore.Shape, shore.Material = Enum.PartType.Cylinder, Enum.Material.Ground
		local count = math.floor(spot.wide * 1.5) -- and stones all around it, none like the one before
		for n = 1, count do
			local angle, out = n / count * 2 * math.pi, spot.wide + 0.5 + n % 3 * 0.35
			show(pond, "Pebbles", within(yard, spot.u + math.cos(angle) * out, spot.v + math.sin(angle) * out, 0.05) * CFrame.Angles(0, n * 2.4, 0))
		end
	end
	for i, yard in park.yards do
		local note = Instance.new("Configuration")
		note.Name = "Yard"
		for key, value in { Number = i, Kind = yard.kind, X = yard.x, Z = yard.z, OutX = yard.outX, OutZ = yard.outZ, Off = yard.off, Side = yard.side, Closed = false } :: { [string]: any } do
			note:SetAttribute(key, value)
		end
		if yard.shift then
			for side = -1, 1, 2 do -- two leaves that hang on the posts and stand open, into the enclosure
				local x, z = Zoo.spot(yard, (yard.off + side * 7.4) * yard.side, 1)
				local set = folder("Leaf", leaves)
				set:SetAttribute("Hinge", at(x, 0, z) * CFrame.Angles(0, -Zoo.turn(yard), 0))
				set:SetAttribute("Way", side)
				set:SetAttribute("Yard", i)
				show(set, "CageGateLeaf", at(x, 0, z) * CFrame.Angles(0, -Zoo.turn(yard) + side * math.pi / 2, 0) * CFrame.new(-side * 3.5, 0, 0), { Transparency = 0.35 })
				CollectionService:AddTag(set, "ZooLeaf")
			end
		end
		if yard.kind == "Hippo" then
			pool(yard, Zoo.Mud, "4A4630")
			mouth = block(moving, "Shut", Vector3.new(11, 9, 8), within(yard, 0, Zoo.Mouth.v, 4.5), Color3.fromHex("8C7C88"), { CanQuery = false, CastShadow = false, Transparency = 1 })
		elseif yard.kind == "Giraffes" then
			for n = 1, 2 do
				head[n] = seat(moving, "HeadSeat")
				head[n].CFrame = within(yard, Zoo.Head.from[1], Zoo.Head.from[2], Zoo.Head.from[3])
				head[n]:SetAttribute("Head", n)
				CollectionService:AddTag(head[n], "ZooHead")
			end
		elseif yard.kind == "Flamingos" then
			pool(yard, Zoo.Pond, "C98AA6") -- pink, like everything they eat
		elseif yard.kind == "Penguins" then
			pool(yard, Zoo.Pool)
		elseif yard.kind == "Vault" then
			block(moving, "Plinth", Vector3.new(4, 0.8, 4), within(yard, Zoo.Plinth[1], Zoo.Plinth[2], 0.4), Color3.fromHex("9A968C"), { Material = Enum.Material.Slate })
			lamp(moving, within(yard, Zoo.Plinth[1], Zoo.Plinth[2], 9), 22)
		end
		lamp(moving, within(yard, yard.off * yard.side, -2, 9), 26)
		lamp(moving, within(yard, 0, 12, 11), 30) -- and one for whoever lives there
		if yard.kind == "Reptiles" then -- what falls out of the glass cases
			for _, u in { -9, 9 } do
				lamp(moving, within(yard, u, 34, 6), 15)
			end
		end
		for n = 1, Zoo.Planted[yard.kind] or 0 do
			local one = Zoo.Green[n]
			show(pond, one[1] :: string, within(yard, one[2] :: number, one[3] :: number, 0) * CFrame.Angles(0, n * 1.7, 0))
		end
		note.Parent = parent
		CollectionService:AddTag(note, "ZooYard")
		yards[i] = note
	end

	for n = 1, 16 do -- a green wreath around the great cage, open at its four doors. Everybody walks through it
		if n % 4 ~= 0 then
			local angle = n * math.pi / 8
			show(pond, if n % 4 == 2 then "BerryBush" else "FernPatch", at(park.aviary.x + math.cos(angle) * 34.5, 0, park.aviary.z + math.sin(angle) * 34.5) * CFrame.Angles(0, n * 2.1, 0))
		end
	end
	for n = 1, 4 do -- the great cage glows from inside
		lamp(moving, at(park.aviary.x + math.cos(n * math.pi / 2 + 0.8) * 16, 15, park.aviary.z + math.sin(n * math.pi / 2 + 0.8) * 16), 42)
	end

	-- The train. What the server moves is clear, clients draw the models over it at every frame.
	local engine = folder("Train")
	local train: { BasePart }, seats: { Seat } = {}, {}
	for part = 1, 1 + Zoo.Train.count do
		local kind = if part == 1 then "ZooEngine" else "ZooWagon"
		local row = Furniture.List[kind]
		train[part] = block(engine, kind, Vector3.new(row.w, row.h, row.d), at(0, 0, 0), Color3.fromHex(row.color), HIDDEN)
		train[part]:SetAttribute("Part", part)
		CollectionService:AddTag(train[part], "ZooTrain")
	end
	for n = 1, Zoo.Train.count * 2 + Zoo.Nose do
		seats[n] = seat(engine, `Seat{n}`)
		seats[n]:SetAttribute("Seat", n)
		CollectionService:AddTag(seats[n], "ZooSeat")
	end
	local base = at(0, 0, 0)
	local function ride(nose: number)
		for part, body in train do
			body.CFrame = Zoo.car(base, park.track, nose, part) * CFrame.new(0, Furniture.List[body.Name].h / 2, 0)
		end
		for n, one in seats do
			one.CFrame = Zoo.sits(base, park.track, nose, n)
		end
	end
	ride(park.halt)

	local function bucket(food: string): BasePart -- to carry, or to hang on a lever
		local kind = "FeedBucket" .. food
		local row = Furniture.List[kind]
		local part = block(parent, "Bucket", Vector3.new(row.w, row.h, row.d) * 0.8, at(0, 0, 0), Color3.fromHex(FOOD[food]), LOOSE)
		part.Shape = Enum.PartType.Cylinder
		if ShopDress.Has(kind) then
			part.Transparency = 1
			ShopDress.Put(part, kind, part.CFrame * CFrame.new(0, -row.h * 0.4, 0), Vector3.one * 0.8, true)
			for _, piece in part:GetDescendants() do
				if piece:IsA("BasePart") then
					local weld = Instance.new("WeldConstraint")
					weld.Part0, weld.Part1, weld.Parent = part, piece, piece
				end
			end
		end
		return part
	end

	return {
		folder = parent, yards = yards, mouth = mouth, head = head, train = train, seats = seats, at = at, ride = ride, bucket = bucket,
		gate = function(home: Instance, rect: any): Instance -- only what stops everybody. The leaves swing by themselves
			local stop = block(home, "Stop", Vector3.new(rect.w, 11, rect.d), at(rect.x, 5.5, rect.z), IRON, { Transparency = 1, CanQuery = false, CastShadow = false })
			return stop
		end,
		gadget = function(one: any, _: number): BasePart
			local cf = at(one.x, 0, one.z) * CFrame.Angles(0, -math.atan2(one.outX, one.outZ), 0)
			local home = folder(one.kind, moving)
			if one.kind == "ZooLever" or one.kind == "ZooTwin" then
				local on = block(home, "GateLever", Vector3.new(2, 2.2, 2), cf * CFrame.new(0, 1.1, 0), YELLOW, if ShopDress.Has("GateLever") then HIDDEN else LOOSE)
				if ShopDress.Has("GateLever") then
					show(home, "GateLever", cf)
				end
				local arm = folder("Arm", home)
				arm:SetAttribute("Hinge", cf * CFrame.new(0, 2, 0))
				arm:SetAttribute("Yard", one.yard)
				show(arm, "GateLeverArm", cf * CFrame.new(0, 2, 0) * CFrame.Angles(0.6, 0, 0))
				CollectionService:AddTag(arm, "ZooArm")
				return on
			elseif one.kind == "ZooBin" then
				local kind = "FeedBucket" .. one.food
				local row = Furniture.List[kind]
				local on = block(home, kind, Vector3.new(row.w, row.h, row.d), cf * CFrame.new(0, row.h / 2, 0), Color3.fromHex(FOOD[one.food]), if ShopDress.Has(kind) then HIDDEN else LOOSE)
				if ShopDress.Has(kind) then
					show(home, kind, cf)
				end
				return on
			end
			-- a trough in front of the wall, with what goes into it
			local food, ready = Zoo.Likes[park.yards[one.yard].kind], ShopDress.Has("ZooTrough")
			local on = block(home, "Hatch", Vector3.new(4, 1, 2), cf * CFrame.new(0, 1.4, -0.2), IRON, if ready then HIDDEN else LOOSE)
			if ready then
				show(home, "ZooTrough", cf * CFrame.new(0, 0, 0.25))
				show(home, "Trough" .. food, cf * CFrame.new(0, 0, 0.25))
			else
				block(home, "HatchFood", Vector3.new(3.4, 0.3, 1.4), cf * CFrame.new(0, 1.95, -0.2), Color3.fromHex(FOOD[food]), LOOSE)
			end
			return on
		end,
	}
end

return ZooBuild
