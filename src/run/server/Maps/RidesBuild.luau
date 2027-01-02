--!strict
-- What only the theme park has on its land: the track on its posts, the trough of the flume, levers, queues, counters, seats and everything
-- that carries a button to get on. Stand-in shapes until their models exist, with the names the models will have. RideActs works all of
-- it, RideController draws what moves. Halls, stalls, posts and rocks are pieces of the plan, see Open/Funland.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Furniture = require(ReplicatedStorage.Run.Furniture)
local Rides = require(ReplicatedStorage.Run.Rides)
local ShopDress = require(script.Parent.ShopDress)
local Vehicles = require(ReplicatedStorage.Run.Vehicles)

local YELLOW, BOARD, WATER, CREAM, BULB = Color3.fromHex("F2B92C"), Color3.fromHex("6E1C1E"), Color3.fromHex("3E8FA0"), Color3.fromHex("FFF1D2"), Color3.fromHex("FFB257")
local GREEN = Color3.fromHex("24523F") -- cast iron, like the lamp posts
local LOOSE = { CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false }
local HIDDEN = { CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false, Transparency = 1 }
local IRON, TIE = Color3.fromHex("6C6561"), Color3.fromHex("5F3F28") -- the rails of the ghost train
local RAIL, LINK, TROUGH = 6.14, 3.14, 12.23 -- how long the models of the track, of its half piece and of the trough are
-- The golden frames around the words: which model, how big the whole is, and how much room it leaves for the words. Built by fair_signs.py.
local FRAMES = {
	Ride = { kind = "SignRide", wide = 12, high = 3.1, inner = { 10.9, 2.15 }, plain = { 11, 2.4 } },
	Long = { kind = "SignLong", wide = 14, high = 2.45, inner = { 13, 1.68 }, plain = { 14, 2.4 } },
	Prize = { kind = "SignPrize", wide = 18, high = 3, inner = { 16.9, 2.05 }, plain = { 18, 3 } },
}
local CARS = { "C9483E", "3F8FB5", "E8B24A", "5FA35A", "8C5CA8", "E07B39" }

local RidesBuild = {}

export type Made = {
	folder: Folder, base: CFrame, at: (number, number, number) -> CFrame, within: (any, number, number, number) -> CFrame,
	train: { Seat }, cars: { BasePart }, cabins: { Seat }, gondola: BasePart, log: BasePart, logs: { Seat }, cups: { Seat }, ghosts: { Seat }, ghostCars: { BasePart },
	bumpers: { Model }, queues: { [number]: Folder }, frames: { [number]: { Instance } }, house: { BasePart }, gadget: (any) -> BasePart, tins: { BasePart },
}

function RidesBuild.build(parent: Folder, threshold: CFrame, feet: number, plan: any, block: (...any) -> Part): Made
	local park: Rides.Plan = plan.rides
	local function folder(name: string, home: Instance?): Folder
		local item = Instance.new("Folder")
		item.Name, item.Parent = name, home or parent
		return item
	end
	-- Map space to the world, with y from the ground. A park is level.
	local function at(x: number, y: number, z: number): CFrame
		return threshold * CFrame.new(-x, feet + y, z)
	end
	local function within(ride: any, u: number, v: number, y: number): CFrame -- looks out of the ride
		local x, z = Rides.spot(ride, u, v)
		return at(x, y, z) * CFrame.Angles(0, -Rides.turn(ride), 0)
	end
	-- The model if it is there, or one plain block that is as big. It stands on the ground of its frame.
	local function show(home: Instance, kind: string, cf: CFrame, props: { [string]: any }?, scale: Vector3?): { BasePart }
		if ShopDress.Has(kind) then
			return ShopDress.Parts(home, kind, cf, scale)
		end
		local row, size = Furniture.List[kind], scale or Vector3.one
		local part = block(home, kind, Vector3.new(row.w, row.h, row.d) * size, cf * CFrame.new(0, row.h / 2 * size.Y, 0), Color3.fromHex(row.color), LOOSE)
		for key, value in props or {} :: { [string]: any } do
			(part :: any)[key] = value
		end
		return { part }
	end
	local function lamp(home: Instance, cf: CFrame, range: number, bright: number?)
		local bulb = block(home, "Bulb", Vector3.one, cf, BULB, HIDDEN)
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = BULB, range, bright or 1.2, false, bulb
	end
	-- cf is the middle of the board. The words stay text, and can be read from both sides. Frames look along +Z.
	local function sign(home: Instance, cf: CFrame, words: string, frame: { kind: string, wide: number, high: number, inner: { number }, plain: { number } })
		local framed = ShopDress.Has(frame.kind)
		local room = if framed then frame.inner else frame.plain
		local board = block(home, "RideSign", Vector3.new(room[1], room[2], if framed then 0.3 else 0.4), cf, BOARD, if framed then HIDDEN else LOOSE)
		if framed then
			ShopDress.Put(home, frame.kind, cf * CFrame.new(0, -frame.high / 2, 0), nil, true)
		end
		for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
			local gui = Instance.new("SurfaceGui")
			gui.Name, gui.Face, gui.PixelsPerStud, gui.SizingMode = "Sign", face, 30, Enum.SurfaceGuiSizingMode.PixelsPerStud
			gui.LightInfluence, gui.MaxDistance, gui.Parent = 0, 170, board
			local label = Instance.new("TextLabel")
			label.Size, label.Position, label.BackgroundTransparency = if framed then UDim2.fromScale(0.98, 0.96) else UDim2.fromScale(0.9, 0.8), if framed then UDim2.fromScale(0.01, 0.02) else UDim2.fromScale(0.05, 0.1), 1
			label.Text, label.TextColor3, label.TextScaled, label.Parent = words, CREAM, true, gui
			label.FontFace = Font.new("rbxasset://fonts/families/Bangers.json")
		end
	end
	local function seat(home: Instance, name: string): Seat
		local item = Instance.new("Seat")
		item.Name, item.Size, item.Transparency = name, Vector3.new(1.6, 0.4, 1.6), 1
		item.Anchored, item.CanCollide, item.CanTouch, item.CanQuery, item.CastShadow = true, false, false, false, false
		item.Parent = home
		return item
	end
	local function seats(home: Instance, tag: string, count: number, where: (number) -> CFrame): { Seat }
		local list = {}
		for i = 1, count do
			list[i] = seat(home, `Seat{i}`)
			list[i].CFrame = where(i)
			list[i]:SetAttribute("Seat", i)
			list[i]:SetAttribute("Ride", tag)
			CollectionService:AddTag(list[i], "RideSeat")
		end
		return list
	end
	local function hook(home: Instance, name: string, size: Vector3, cf: CFrame): BasePart -- clear, a button to get on hangs on it
		return block(home, name, size, cf, YELLOW, HIDDEN)
	end

	for key, value in Rides.tell(park) do
		parent:SetAttribute(key, value)
	end
	local base = at(0, 0, 0)
	parent:SetAttribute("Base", base)
	parent:SetAttribute("Seed", plan.seed) -- which ghost is not made of cardboard
	CollectionService:AddTag(parent, "Rides")

	-- The rollercoaster: rails all the way round, and posts that carry them.
	local track, rails = park.track, folder("Track")
	local function along(t: number): (number, number, number, number, number)
		return Rides.track(track, t)
	end
	for _, part in Rides.pieces(track.long) do
		local cf, far = Rides.laid(base, along, part[1], part[2])
		local half = part[2] - part[1] < 4
		show(rails, if half then "CoasterLink" else "CoasterTrack", cf * CFrame.new(0, -3, 0), nil, Vector3.new(1, 1, (far + 0.14) / (if half then LINK else RAIL)))
	end
	local frames: { [number]: { Instance } } = {}
	for i, post in park.posts do
		frames[i] = {}
		local count, tall = Rides.carry(post.high) -- the post itself is a piece of the plan, and grows by the same share
		for n = 1, count do
			local low = (Rides.Carry.post + (n - 1) * Rides.Carry.frame) * tall
			for _, part in show(rails, "CoasterFrame", at(post.x, low, post.z), nil, Vector3.new(1, tall, 1)) do
				table.insert(frames[i], part)
			end
		end
	end
	for _, one in Rides.timbers(track, park.posts) do -- a timber falls with either of its posts
		local from, to = at(one.from[1], one.from[2], one.from[3]).Position, at(one.to[1], one.to[2], one.to[3]).Position
		local cf = CFrame.lookAt((from + to) / 2, to, if one.spans[1] == one.spans[2] then base.ZVector else Vector3.yAxis) -- an upright looks straight up
		for _, part in show(rails, "CoasterBeam", cf, nil, Vector3.new(1, 1, (to - from).Magnitude / 10)) do
			table.insert(frames[one.post], part)
			table.insert(frames[one.other], part)
		end
	end
	for half = 0, 1 do
		local cf = Rides.rails(base, track, half * track.long / 2 + Rides.Arch[1])
		show(rails, "LowArch", cf * CFrame.new(0, -2.4, 0), { Transparency = 0.4 })
		sign(rails, cf * CFrame.new(0, 10.5, -1.66) * CFrame.Angles(0, math.pi, 0), "HEADS DOWN", FRAMES.Long) -- it looks at the train that comes
	end
	local train = folder("Train")
	local cars = {}
	for car = 1, Rides.Coaster.cars + 1 do -- the last one is the thirteenth, and only hangs there once somebody has pushed it
		cars[car] = hook(train, `Car{car}`, Vector3.new(7, 6, 11), Rides.car(base, track, 0, car) * CFrame.new(0, 3, 0))
	end
	local trainSeats = seats(train, "Coaster", (Rides.Coaster.cars + 1) * 2, function(i)
		return Rides.carSeat(base, track, 0, i)
	end)

	-- The big wheel
	local wheel = Rides.find(park, "Wheel")
	local high = folder("Wheel")
	local cabins = seats(high, "Wheel", Rides.Wheel.cabins * Rides.Wheel.seats, function(i)
		return Rides.cabinSeat(base, wheel, 0, i)
	end)
	local gondola = hook(high, "Gondola", Vector3.new(6, 7, 6), within(wheel, 0, 2, 4))

	-- The flume: a trough that climbs over the rocks, and water in it.
	local flume, stream = park.flume, folder("Flume")
	local bed = Rides.bed(flume)
	for _, part in Rides.trough() do
		local cf, far = Rides.laid(base, bed, part[1], part[2])
		cf *= CFrame.new(0, -1.6, 0)
		far += 0.23
		if ShopDress.Has("FlumeTrough") then
			show(stream, "FlumeTrough", cf, nil, Vector3.new(1.05, 1, far / TROUGH)) -- a hair wider than its model, so that the log does not rub
		else
			show(stream, "FlumeTrough", cf, { Size = Vector3.new(8, 1, far) })
			for _, side in { -1, 1 } do
				block(stream, "TroughSide", Vector3.new(0.8, 3, far), cf * CFrame.new(side * 3.8, 2, 0), Color3.fromHex("7A4B34"), LOOSE)
			end
		end
		block(stream, "TroughWater", Vector3.new(6.8, 0.3, far), cf * CFrame.new(0, 2, 0), WATER, { CanCollide = false, CanQuery = false, CastShadow = false, Transparency = 0.25, Reflectance = 0.05 })
	end
	local top = Rides.House
	local house = if not ShopDress.Has("FlumeHouse") then {} else show(stream, "FlumeHouse", at(flume.x, Rides.high(Rides.Slope, top.at) - 1 - top.low, Rides.Flume.from - top.at) * CFrame.Angles(0, math.pi, 0)) -- the logs come out of its front
	local pool = block(stream, "Water", Vector3.new(15, 0.3, 21), at(flume.x - flume.side * 4, 2.5, Rides.Flume.pool - 8), WATER, LOOSE)
	pool.Transparency, pool.Reflectance = 0.15, 0.06
	pool:SetAttribute("Still", true) -- the net of light on it, see OutdoorController
	local log = hook(stream, "Log", Vector3.new(6, 5, 13), Rides.logAt(base, flume, 0) * CFrame.new(0, 2.5, 0))
	local logs = seats(stream, "Flume", Rides.Flume.seats, function(i)
		return Rides.logSeat(base, flume, 0, i)
	end)

	-- Teacups and ghosts
	local cups, ghost = Rides.find(park, "Cups"), Rides.find(park, "Ghost")
	local round = folder("Cups")
	local cupSeats = seats(round, "Cups", Rides.Cups.seats, function(i)
		return Rides.cupSeat(base, cups, i, 0)
	end)
	local dark = folder("Ghost")
	local ghostCars = {}
	for car = 1, Rides.Ghost.cars do
		ghostCars[car] = hook(dark, `Ghost{car}`, Vector3.new(6, 5, 8), Rides.ghostAt(base, ghost, Rides.ghostCar(0, car)) * CFrame.new(0, 2.5, 0))
	end
	local ghostSeats = seats(dark, "Ghost", Rides.Ghost.cars * Rides.Ghost.seats, function(i)
		return Rides.ghostSeat(base, ghost, 0, i)
	end)
	-- The front and the hall bring their rails along. In front of them, where people get on, the same rails go round.
	local curve = folder("Rails", dark)
	local whole, t = Rides.tunnel(), 0
	while t < whole do
		local _, v = Rides.haunt(t)
		if v > 25 then
			local cf, far = Rides.laid(base, function(far2: number)
				local u1, v1, du, dv = Rides.haunt(far2)
				local x, z = Rides.spot(ghost, u1, v1)
				local ax, az = Rides.spot(ghost, u1 + du, v1 + dv)
				return x, 0, z, ax - x, az - z
			end, t, t + 1.7)
			for _, side in { -1.9, 1.9 } do
				block(curve, "GhostRail", Vector3.new(0.16, 0.28, far + 0.1), cf * CFrame.new(side, 0.16, 0), IRON, LOOSE).Material = Enum.Material.Metal
			end
			block(curve, "GhostTie", Vector3.new(5, 0.14, 0.55), cf * CFrame.new(0, 0.07, 0), TIE, LOOSE).Material = Enum.Material.Wood
		end
		t += 1.7
	end
	for _, v in { 10, -12 } do -- a little green light, or nobody would find the way
		lamp(dark, within(ghost, if v > 0 then -9 else 9, v, 11), 20, 0.5)
	end

	-- Bumper cars, drawn and steered by VehicleController
	local hall = Rides.find(park, "Bumpers")
	local floor = block(folder("Metal"), "MetalFloor", Vector3.new(Rides.Bumpers.wide * 2, 0.12, Rides.Bumpers.deep * 2), within(hall, 0, 0, 0.06), Color3.fromHex("59656C"), LOOSE)
	floor.Material = Enum.Material.DiamondPlate
	for _, u in { -16, 16 } do
		lamp(floor, within(hall, u, 0, 13), 30, 1.1)
	end
	local bumpers: { Model } = {}
	local home = folder("Bumpers")
	for i = 1, Rides.Bumpers.cars do
		local one = Rides.parked(hall, i)
		local model = Instance.new("Model")
		model.Name = "Bumper"
		model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		model:SetAttribute("Kind", "Bumper")
		model:SetAttribute("Number", i)
		model:SetAttribute("Origin", base)
		model:SetAttribute("Hall", Vector3.new(hall.x, 0, hall.z))
		model:SetAttribute("HallOut", Vector3.new(hall.outX, 0, hall.outZ))
		local stands = at(one.x, 0, one.z) * CFrame.Angles(0, -one.yaw, 0)
		local body = block(model, "Body", Vector3.new(6, 5, 8), stands * CFrame.new(0, Vehicles.List.Bumper.up, 0), YELLOW, HIDDEN)
		if not ShopDress.Has("BumperCar") then
			block(model, "Hull", Vector3.new(5, 2, 7), stands * CFrame.new(0, 1.6, 0), Color3.fromHex(CARS[i]), LOOSE)
			block(model, "Rubber", Vector3.new(6, 0.9, 8), stands * CFrame.new(0, 0.9, 0), Color3.fromHex("22262B"), LOOSE)
			block(model, "Back", Vector3.new(4, 2.4, 0.8), stands * CFrame.new(0, 3.4, -2.6), Color3.fromHex(CARS[i]), LOOSE)
			block(model, "Pole", Vector3.new(0.3, 12, 0.3), stands * CFrame.new(0, 8, -3.4), Color3.fromHex("C9CDD0"), LOOSE)
		end
		local place = seat(model, "Seat1")
		place.CFrame = stands * CFrame.new(table.unpack((Vehicles.List.Bumper.seats :: any)[1])) * CFrame.Angles(0, math.pi, 0)
		model:SetAttribute("Motion", Vehicles.pack({ t = workspace:GetServerTimeNow(), x = one.x, z = one.z, yaw = one.yaw, speed = 0, wheel = 0, ack = 0, held = 0, stop = 0, bend = 0, high = body.Position.Y - Vehicles.List.Bumper.up }))
		model.PrimaryPart = body
		model.Parent = home
		CollectionService:AddTag(model, "Vehicle")
		bumpers[i] = model
	end

	-- Queues: posts that stay, and ribbons that can tear.
	local queues: { [number]: Folder } = {}
	for i, ride in park.rides do
		local queue = ride.queue
		if queue then
			local set = folder("QueuePosts")
			local ribbons = folder("QueueRibbons", set)
			ribbons:SetAttribute("Ride", i)
			CollectionService:AddTag(ribbons, "RideQueue")
			local stood: { [string]: boolean } = {}
			for _, one in Rides.Ribbons do
				local far = math.sqrt((one[3] - one[1]) ^ 2 + (one[4] - one[2]) ^ 2)
				local count = math.ceil(far / 8)
				for n = 0, count do
					local u, v = one[1] + (one[3] - one[1]) * n / count, one[2] + (one[4] - one[2]) * n / count
					local key = string.format("%.0f %.0f", u, v)
					if not stood[key] then
						stood[key] = true
						show(set, "QueuePost", within(ride, queue[1] + u, queue[2] + v, 0))
					end
					if n < count then
						local mu, mv = one[1] + (one[3] - one[1]) * (n + 0.5) / count, one[2] + (one[4] - one[2]) * (n + 0.5) / count
						local turned = if one[1] == one[3] then math.pi / 2 else 0
						local cf = within(ride, queue[1] + mu, queue[2] + mv, if ShopDress.Has("QueueRibbon") then 1.93 else 2.6) * CFrame.Angles(0, turned, 0)
						for _, part in show(ribbons, "QueueRibbon", cf) do
							if not ShopDress.Has("QueueRibbon") then
								part.Size = Vector3.new(far / count, 0.7, 0.2)
							end
						end
					end
				end
			end
			queues[i] = ribbons
		end
		local lever = ride.lever
		sign(parent, within(ride, lever[1], lever[2] - 0.5, 9.5), Rides.Names[ride.kind], FRAMES.Ride)
		block(parent, "SignPole", Vector3.new(0.5, 8.3, 0.5), within(ride, lever[1], lever[2] - 0.5, 4.15), GREEN, LOOSE)
		lamp(parent, within(ride, lever[1], lever[2] + 2, 9), 24)
	end
	local rain = folder("Puddles") -- above the bumps of the paving, which are drawn higher than it is
	for _, one in park.puddles or {} do
		if ShopDress.Has("ParkPuddle") then
			show(rain, "ParkPuddle", at(one.x, 0.23, one.z) * CFrame.Angles(0, one.turn, 0), nil, Vector3.new(one.size, 1, one.size))
		end
	end
	lamp(parent, within(wheel, 0, 9, 16), 46, 1.6)
	lamp(parent, within(cups, 0, 0, 14), 34, 1.3)

	-- What people throw at. Clients slide the tins along the counter.
	local tins = {}
	for i, stall in park.stalls do
		local stand = hook(parent, "Tins", Vector3.new(4, 4, 2), within(stall, 0, 5.4, 6))
		stand:SetAttribute("Stall", i)
		stand:SetAttribute("Zero", within(stall, 0, 5.4, 4))
		CollectionService:AddTag(stand, "RideTins")
		sign(parent, within(stall, 0, 5.7, 13.5), if stall.prize == "Bear" then "WIN A BEAR" elseif stall.prize == "Balloon" then "WIN A BALLOON" else "WIN A SNACK", FRAMES.Long)
		tins[i] = stand
	end
	sign(parent, within(park.vault, 0, 6.6, 15.5), "MAIN PRIZE", FRAMES.Prize)

	return {
		folder = parent, base = base, at = at, within = within, train = trainSeats, cars = cars, cabins = cabins, gondola = gondola, log = log, logs = logs, cups = cupSeats,
		ghosts = ghostSeats, ghostCars = ghostCars, bumpers = bumpers, queues = queues, frames = frames, house = house, tins = tins,
		gadget = function(one: any): BasePart
			local cf = at(one.x, 0, one.z) * CFrame.Angles(0, -math.atan2(one.outX, one.outZ), 0)
			local nook = folder(one.kind)
			if one.kind == "ParkLever" then
				local on = block(nook, "RideLever", Vector3.new(2.4, 3, 2), cf * CFrame.new(0, 1.5, 0), YELLOW, if ShopDress.Has("RideLever") then HIDDEN else LOOSE)
				if ShopDress.Has("RideLever") then
					show(nook, "RideLever", cf)
				end
				local arm = folder("Arm", nook)
				arm:SetAttribute("Hinge", cf * CFrame.new(0, 2.8, 0))
				arm:SetAttribute("Ride", one.ride)
				show(arm, "RideLeverArm", cf * CFrame.new(0, 2.8, 0) * CFrame.Angles(0.6, 0, 0))
				CollectionService:AddTag(arm, "RideArm")
				return on
			end
			return block(nook, one.kind, Vector3.new(4, 0.6, 1.4), cf * CFrame.new(0, 3.6, -1), YELLOW, if one.kind == "ParkBell" and not ShopDress.Has("PrizeBell") then LOOSE else HIDDEN)
		end,
	}
end

return RidesBuild
