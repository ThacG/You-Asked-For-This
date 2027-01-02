--!strict
-- The zoo on your screen: the little train, gates and levers, and every animal. The server only says when something began, and everybody works
-- out the rest from the same rules (shared/Zoo), so the train is smooth on a slow line. Nothing in here decides anything.
-- Until the models of the zoo exist, plain shapes of the same size stand in for them. Reduced effects: animals hold still unless it means
-- something, nothing rattles, no smoke and no drops, but every sign that matters stays.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Client = script.Parent.Parent
local CreatureArt = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("CreatureArt")) :: any
local FindController = require(script.Parent:WaitForChild("FindController")) :: any
local Furniture = require(ReplicatedStorage.Run:WaitForChild("Furniture"))
local Fx = require(Client:WaitForChild("Fx"))
local Poses = require(Client:WaitForChild("Poses"))
local Props = require(Client:WaitForChild("Props"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Ui = require(Client:WaitForChild("Ui"))
local Zoo = require(ReplicatedStorage.Run:WaitForChild("Zoo"))
local Sticker = require(script.Parent.Parent:WaitForChild("Sticker"))

local FAR = 230 -- studs. no animal moves further away than this
local YELLOW, WATER, DUST, WET = Color3.fromHex("FFC933"), Color3.fromHex("8FD8E8"), Color3.fromHex("B9A57E"), Color3.fromHex("26343A")
local FEATHERS = { Color3.fromHex("E5483B"), Color3.fromHex("2F8FE0"), Color3.fromHex("F2C230"), Color3.fromHex("3FB55A") }
local SHOWN = 0.9 -- seconds a mark from the lookout stays without a new word from the server
local CALLS = { Penguins = "PenguinHonk", Monkeys = "MonkeyChatter", Flamingos = "DuckQuack", Meerkats = "RabbitSqueak" } :: { [string]: string } -- borrowed, until each has a voice of its own

local ONELEG = { -- what flamingos do
	Root = CFrame.identity, Waist = CFrame.Angles(-0.05, 0, 0), Neck = CFrame.Angles(0.1, 0, 0),
	LeftHip = CFrame.Angles(1.35, 0, 0.1), RightHip = CFrame.Angles(0, 0, 0.05), LeftKnee = CFrame.Angles(-2.1, 0, 0), RightKnee = CFrame.identity,
	LeftShoulder = CFrame.Angles(0, 0, -1.1), RightShoulder = CFrame.Angles(0, 0, 1.1), LeftElbow = CFrame.Angles(1.5, 0, 0), RightElbow = CFrame.Angles(1.5, 0, 0),
	LeftAnkle = CFrame.Angles(-0.4, 0, 0), RightAnkle = CFrame.identity,
} :: Poses.Pose

type Hung = { item: Instance, parts: { [BasePart]: CFrame } } -- parts that turn round a hinge, and where each of them is from there
type Leaf = Hung & { hinge: CFrame, way: number, yard: number }
type Arm = Hung & { hinge: CFrame, yard: number, sign: Instance?, at: number }
type Animal = { props: { Props.Prop }, u: number, v: number, y: number, turn: number, phase: number }
type Yard = { note: Instance, yard: Zoo.Yard, number: number, open: number, torn: number?, animals: { Animal }, more: { Props.Prop }, hidden: boolean, jaw: number, rattles: number, speaks: number } -- open: 0 is shut. speaks: when it has something to say again
type Mark = { part: Part, gui: BillboardGui, kind: string, goal: Vector3 }

local me = Players.LocalPlayer
local ZooController = {}

local map: Instance?
local home: Instance? -- the folder that says everything
local park: any, base = nil, CFrame.identity
local links: { RBXScriptConnection } = {}
local made: { Instance } = {}
local leaves: { [Instance]: Leaf } = {}
local arms: { [Instance]: Arm } = {}
local yards: { [Instance]: Yard } = {}
local cars: { [number]: BasePart } = {}
local seats: { [number]: BasePart } = {}
local crowns: { [number]: BasePart } = {} -- the seats on the head of the giraffe
local sat: BasePart?, facing: number = nil, 0 -- the seat under this player, and where it looked
local train: { Props.Prop } = {}
local penguins: Yard? = nil
local parrots: { { prop: Props.Prop, phase: number } } = {}
local sprinklers: { { at: Vector3, ring: BasePart, number: number, next: number } } = {}
local marks: { Mark } = {}
local told = 0 -- when the lookout had its last word
local flown, chugs, whistled = -99, 0, 0
local aviaryHidden = false

local function link(signal: RBXScriptSignal, act: (...any) -> ())
	table.insert(links, signal:Connect(act))
end

local function eye(): Vector3
	return workspace.CurrentCamera.CFrame.Position
end

-- A model of the zoo, or a plain block that is as big. Both stand on the ground.
local function model(name: string): Props.Prop
	if Props.has(name) then
		return Props.make(name, 1, Color3.new(1, 1, 1))
	end
	local row = Furniture.List[name]
	return { pieces = { { part = Props.plain(Vector3.new(row.w, row.h, row.d), Color3.fromHex(row.color)), at = CFrame.new(0, row.h / 2, 0) } }, scale = 1 }
end

-- A whole animal out of the pieces of something that can be caught. They are all modelled in one space, so nothing has to be fitted.
local function whole(kind: string, scale: number): { Props.Prop }
	local art, list = CreatureArt.Kinds[kind], {}
	for _, joint in art.order do
		if joint == "Lids" then
			continue
		elseif Props.has(kind .. joint) then
			table.insert(list, Props.make(kind .. joint, scale, Color3.new(1, 1, 1)))
		else
			local pieces = {}
			for _, shape in art.plain[joint] or {} do
				table.insert(pieces, { part = Props.plain(shape.size * scale, Color3.fromHex(shape.color), if shape.ball then Enum.PartType.Ball else nil), at = CFrame.new(shape.at * scale) })
			end
			table.insert(list, { pieces = pieces, scale = scale })
		end
	end
	return list
end

local function put(props: { Props.Prop }, at: CFrame?)
	for _, one in props do
		Props.put(one, at)
	end
end

-- Map space to the world. dx, dz: which way it looks.
local function world(x: number, y: number, z: number, dx: number?, dz: number?): CFrame
	local at = base * CFrame.new(-x, y, z)
	return if dx and dz then at * CFrame.Angles(0, -math.atan2(dx, dz), 0) else at
end

local function within(yard: Zoo.Yard, u: number, v: number, y: number): CFrame -- looks at the gate
	local x, z = Zoo.spot(yard, u, v)
	return world(x, y, z, yard.outX, yard.outZ)
end

local function clock(): number -- seconds since the capsule opened, as the train counts them
	local starts = home and home:GetAttribute("Starts") :: number?
	return if starts then workspace:GetServerTimeNow() - starts else -1
end

-- Gates and levers ------------------------------------------------------------------------------------------------------

-- Keeps in mind where every part is, seen from the hinge, also for parts that stream in later.
local function hang(item: Instance, from: CFrame): { [BasePart]: CFrame }
	local parts: { [BasePart]: CFrame } = {}
	local function add(part: Instance)
		if part:IsA("BasePart") then
			parts[part] = from:ToObjectSpace(part.CFrame)
		end
	end
	for _, part in item:GetDescendants() do
		add(part)
	end
	link(item.DescendantAdded, add)
	link(item.DescendantRemoving, function(part)
		parts[part :: BasePart] = nil
	end)
	return parts
end

local function swing(parts: { [BasePart]: CFrame }, at: CFrame)
	for part, from in parts do
		part.CFrame = at * from
	end
end

local function leaf(item: Instance)
	local hinge, way = item:GetAttribute("Hinge") :: CFrame, item:GetAttribute("Way") :: number
	if not leaves[item] and hinge then
		leaves[item] = { item = item, hinge = hinge, way = way, yard = item:GetAttribute("Yard") :: number, parts = hang(item, hinge * CFrame.Angles(0, way * math.pi / 2, 0)) } -- it arrives open
	end
end

local function arm(item: Instance)
	local hinge = item:GetAttribute("Hinge") :: CFrame
	if not arms[item] and hinge then
		arms[item] = { item = item, hinge = hinge, yard = item:GetAttribute("Yard") :: number, sign = item.Parent and item.Parent:FindFirstChild("GateLever"), at = 0.6, parts = hang(item, hinge * CFrame.Angles(0.6, 0, 0)) }
	end
end

local function gates(dt: number)
	local calm = Ui.calm()
	local known: { [number]: Yard } = {}
	for _, one in yards do
		known[one.number] = one
		local closed, torn = one.note:GetAttribute("Closed") == true, one.note:GetAttribute("Torn") == true
		local goal = if closed then 0 else 1
		if one.note:GetAttribute("Moves") then
			goal = 1 - goal
		end
		one.open = if torn then 1 else math.clamp(one.open + math.sign(goal - one.open) * math.min(math.abs(goal - one.open), dt / Zoo.Moves), 0, 1)
		one.torn = if torn then math.min((one.torn or 0) + dt * 2.5, 1) else nil
		if one.note:GetAttribute("Shakes") then
			one.rattles -= dt
			if one.rattles <= 0 then
				one.rattles = 0.7
				Sfx.at(within(one.yard, one.yard.off * one.yard.side, 0, 4).Position, "GateBonk", 0.7, 130, 0.9)
			end
		end
	end
	local t = os.clock()
	for _, one in leaves do
		local yard = known[one.yard]
		if yard and (one.hinge.Position - eye()).Magnitude < FAR then
			local angle = yard.open * math.pi / 2
			if yard.note:GetAttribute("Shakes") and not calm then
				angle += math.sin(t * 31) * 0.035
			end
			local fall = if yard.torn then CFrame.Angles(-math.pi / 2 * yard.torn * yard.torn, 0, 0) else CFrame.identity -- flat on the grass
			swing(one.parts, one.hinge * fall * CFrame.Angles(0, one.way * (if yard.torn then 0.25 else angle), 0))
		end
	end
	for _, one in arms do
		if (one.hinge.Position - eye()).Magnitude < FAR then
			local yard = known[one.yard]
			local down = if one.sign and one.sign:GetAttribute("Down") ~= nil then one.sign:GetAttribute("Down") == true else yard ~= nil and yard.open < 0.5
			one.at += ((if down then -0.6 else 0.6) - one.at) * (1 - math.exp(-14 * dt))
			swing(one.parts, one.hinge * CFrame.Angles(one.at, 0, 0))
		end
	end
end

-- The train ---------------------------------------------------------------------------------------------------------------

-- Whoever rides along looks ahead when they hop on, and turns with the wagon in every bend.
local function lookAhead()
	local character, camera = Players.LocalPlayer.Character, workspace.CurrentCamera
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local seat = humanoid and humanoid.SeatPart
	if not seat or seats[seat:GetAttribute("Seat") :: number] ~= seat or camera.CameraType == Enum.CameraType.Scriptable then
		sat = nil
		return
	end
	local look = seat.CFrame.LookVector
	local now = math.atan2(-look.X, -look.Z)
	if sat ~= seat then
		camera.CFrame = CFrame.lookAlong(camera.CFrame.Position, look - Vector3.yAxis * 0.1)
	elseif now ~= facing then
		camera.CFrame = CFrame.new(camera.CFrame.Position) * CFrame.Angles(0, now - facing, 0) * camera.CFrame.Rotation
	end
	sat, facing = seat, now
end

-- The head of the giraffe, with whoever stands on it. The server only says when it began to rise.
local function heads()
	local note: Instance?, yard = nil, nil :: any
	for _, one in yards do
		if one.yard.kind == "Giraffes" then
			note, yard = one.note, one.yard
		end
	end
	local rise = note and note:GetAttribute("Rise") :: number?
	local share = if rise then Zoo.rises(workspace:GetServerTimeNow() - rise) else nil
	if not share then
		return
	end
	local u, v, y = Zoo.head(share)
	for i, item in crowns do
		item.CFrame = within(yard, u + (i - 1.5) * 1.8, v, y + 0.4) * CFrame.Angles(0, math.pi, 0)
	end
end

local function ride(dt: number)
	local since = clock()
	local nose, speed = Zoo.nose(park, since)
	for part, body in cars do
		local at = Zoo.car(base, park.track, nose, part)
		if not train[part] then
			train[part] = model(if part == 1 then "ZooEngine" else "ZooWagon")
		end
		Props.put(train[part], at)
		body.CFrame = at * CFrame.new(0, body.Size.Y / 2, 0) -- clear, but the button to hop on hangs on it
	end
	for seat, item in seats do
		item.CFrame = Zoo.sits(base, park.track, nose, seat)
	end
	lookAhead()
	local engine = Zoo.car(base, park.track, nose, 1).Position
	local crossing = Zoo.whistles(park, nose, speed)
	local this = if crossing then math.floor(since / Zoo.Round) * 100 + crossing else 0
	if crossing and this ~= whistled then
		whistled = this
		Sfx.at(engine, "TideHorn", 0.8, 220, 1.7)
	end
	chugs += speed * dt
	if chugs > 9 then
		chugs = 0
		if (engine - eye()).Magnitude < FAR then
			Sfx.at(engine, "WadeStep", 0.5, 110, 0.55)
			if not Ui.calm() then
				Fx.Step(engine + Vector3.yAxis * 9, 0.5)
			end
		end
	end
end

-- The animals ---------------------------------------------------------------------------------------------------------------

local function sunflower(i: number, wide: number, count: number): (number, number) -- spread evenly over a circle
	local far = wide * math.sqrt((i - 0.5) / count)
	return math.sin(i * 2.4) * far, math.cos(i * 2.4) * far
end

local function animals(one: Yard)
	local function add(props: { Props.Prop }, u: number, v: number, y: number, turn: number?)
		table.insert(one.animals, { props = props, u = u, v = v, y = y, turn = turn or #one.animals * 2.4, phase = #one.animals * 1.7 + one.number })
	end
	local kind = one.yard.kind
	if kind == "Hippo" then
		table.insert(one.more, model("HippoJaw"))
	elseif kind == "Giraffes" then
		table.insert(one.more, model("GiraffeNeck"))
		table.insert(one.more, model("GiraffeNeck"))
	elseif kind == "Lion" then
		table.insert(one.more, model("LionHead"))
	elseif kind == "Flamingos" then
		for i = 1, 9 do
			local u, v = sunflower(i, Zoo.Pond.wide - 2, 9)
			add({ model("ZooFlamingo") }, Zoo.Pond.u + u, Zoo.Pond.v + v, 0)
		end
	elseif kind == "Penguins" then
		penguins = one
		for i = 1, Zoo.March.count do
			local u, v = sunflower(i, 9, Zoo.March.count)
			add(whole("Penguin", 0.9), 6 + u, 14 + v, 0)
		end
	elseif kind == "Meerkats" then
		for i = 1, 5 do
			add({ model("ZooMeerkat") }, (i - 3) * 2.3, 28 - (i % 2) * 2.4, 6.5, 0)
		end
		local pieces = {} -- an arrow with a dark rim. Colour, shape and five meerkats say the same
		for _, rim in { true, false } do
			local more = if rim then 0.5 else 0
			for _, bar in { { 7, CFrame.new(0, 0, -0.5) }, { 5.4, CFrame.new(1.6, 0, 2.4) * CFrame.Angles(0, -math.pi / 4, 0) }, { 5.4, CFrame.new(-1.6, 0, 2.4) * CFrame.Angles(0, math.pi / 4, 0) } } :: { { any } } do
				local part = Props.plain(Vector3.new(1.3 + more, if rim then 0.7 else 1, bar[1] + more), if rim then Color3.fromHex("2A2320") else Color3.fromHex("D9941E"), Enum.PartType.Block)
				part.Material = if rim then Enum.Material.SmoothPlastic else Enum.Material.Neon
				table.insert(pieces, { part = part, at = bar[2] })
			end
		end
		table.insert(one.more, { pieces = pieces, scale = 1 })
	elseif kind == "Monkeys" then
		table.insert(one.more, model("MonkeyTyre"))
		for _, at in { { -7, 13, 0 }, { 6, 12, 0 }, { 9, 19, 0 }, { 3, 30, 18 } } do
			add(whole("Monkey", 0.85), at[1], at[2], at[3])
		end
	end
end

-- Where each of them is now. Nil: nobody looks.
local function graze(one: Yard, t: number, dt: number, calm: boolean)
	local yard, kind = one.yard, one.yard.kind
	local away = one.note:GetAttribute("StrollAt") :: number?
	local now = workspace:GetServerTimeNow()
	local hide = (world(yard.x, 0, yard.z).Position - eye()).Magnitude > FAR
	local fed = ((one.note:GetAttribute("Fed") or 0) :: number) > now
	if away then -- out for a walk, the first four of them
		for i, animal in one.animals do
			if i > 4 then
				put(animal.props, nil)
				continue
			end
			local x, z, dx, dz = Zoo.strolls(park.march, one.note:GetAttribute("StrollFrom") :: number, now - away, i)
			local at = world(x, 0, z, dx, dz)
			put(animal.props, if (at.Position - eye()).Magnitude > FAR then nil else at * CFrame.Angles(0, 0, math.sin(t * 5 + animal.phase) * 0.06))
		end
		for _, more in one.more do
			if kind ~= "Monkeys" then
				Props.put(more, nil)
			end
		end
		if kind ~= "Monkeys" then
			return
		end
	end
	if hide then
		if not one.hidden and not away then
			for _, animal in one.animals do
				put(animal.props, nil)
			end
		end
		if not one.hidden then
			for _, more in one.more do
				Props.put(more, nil)
			end
		end
		one.hidden = true
		return
	end
	one.hidden = false
	local points = one.note:GetAttribute("Points") :: Vector3?
	local started = home and home:GetAttribute("MarchAt") :: number?
	local marching = kind == "Penguins" and started ~= nil
	if not away and not marching then
		for _, animal in one.animals do
			local at = within(yard, animal.u, animal.v, animal.y)
			if points then -- all of them at once
				at = CFrame.lookAlong(at.Position, -points) -- models look along +Z
			else
				at *= CFrame.Angles(0, animal.turn, 0)
				if not calm then
					local hop = if fed and kind == "Monkeys" then math.abs(math.sin(t * 7 + animal.phase)) * 1.2 else 0
					at = at * CFrame.new(0, hop, 0) * CFrame.Angles(math.max(0, math.sin(t * 0.9 + animal.phase)) ^ 8 * 0.25, math.sin(t * 0.35 + animal.phase) * 0.5, math.sin(t * 1.4 + animal.phase) * 0.03)
				end
			end
			put(animal.props, at)
		end
	end
	if kind == "Hippo" then
		local open = one.note:GetAttribute("Open") == true
		one.jaw += ((if open then 1 else 0) - one.jaw) * (1 - math.exp(-5 * dt))
		local breath = if calm then 0 else math.max(0, math.sin(t * 0.8)) * 0.03
		Props.put(one.more[1], within(yard, Zoo.Stands.Hippo[1][2], Zoo.Stands.Hippo[1][3], 0) * CFrame.new(0, 5, 4) * CFrame.Angles(-one.jaw * 0.95 - breath, 0, 0) * CFrame.new(0, 0, 5.5))
	elseif kind == "Giraffes" then
		local rise = one.note:GetAttribute("Rise") :: number?
		for i, neck in one.more do
			local stand = Zoo.Stands.Giraffes[i + 1]
			local hinge = within(yard, stand[2], stand[3], 0) * CFrame.new(0, 13, 5)
			local up = CFrame.Angles(0.35 + (if calm then 0 else math.sin(t * 0.5 + i * 2) * 0.06), 0, if calm then 0 else math.sin(t * 0.3 + i) * 0.05)
			if i == 1 and (fed or rise) then -- this one puts its head down, and up again with whoever stands on it
				local u, v, y = Zoo.head(if rise then Zoo.rises(now - rise) or 0 else 0)
				local to = hinge:PointToObjectSpace(within(yard, u, v, y).Position)
				up = CFrame.Angles(0, math.atan2(to.X, to.Z), 0) * CFrame.Angles(math.acos(math.clamp(to.Y / to.Magnitude, -1, 1)), 0, 0)
			end
			Props.put(neck, hinge * up)
		end
	elseif kind == "Lion" then
		local roar = now - ((one.note:GetAttribute("Roar") or -99) :: number)
		local stand = Zoo.Stands.Lion[2]
		local lift = if roar < 2.5 then math.sin(math.clamp(roar / 2.5, 0, 1) * math.pi) * 0.6 elseif calm then 0 else math.sin(t * 1.1) * 0.05
		Props.put(one.more[1], within(yard, stand[2], stand[3], 0) * CFrame.new(4, 3, 3) * CFrame.Angles(-lift, 0, 0) * CFrame.new(0, -2.5, 1.5))
	elseif kind == "Meerkats" then
		Props.put(one.more[1], if points then CFrame.lookAlong(within(yard, 0, 28, 14.5 + (if calm then 0 else math.sin(t * 2.6) * 0.5)).Position, -points) * CFrame.Angles(0, 0, 0.5) else nil)
	elseif kind == "Monkeys" then
		local high = Zoo.Tyre.high + 9
		local wide = if calm then 0 else math.sin(t * 1.5) * 0.16
		Props.put(one.more[1], within(yard, Zoo.Tyre.u, Zoo.Tyre.v, high) * CFrame.Angles(0, 0, wide) * CFrame.new(0, 1 - high, 0))
	end
	-- A call now and then, and the lion snores as long as nobody feeds it.
	if t >= one.speaks and not away then
		local voice = CALLS[kind]
		one.speaks = t + (if kind == "Lion" then 4 else 9 + (t * 7 + one.number * 3.1) % 6)
		if kind == "Lion" and not fed and not one.note:GetAttribute("Roar") then
			Sfx.at(within(yard, Zoo.Stands.Lion[2][2], Zoo.Stands.Lion[2][3], 2).Position, "BearRoar", 0.22, 70, 0.55, "Creatures")
		elseif voice then
			Sfx.at(within(yard, 0, 20, 2).Position, voice, 0.35, 110, 0.95 + one.number % 3 * 0.06, "Creatures")
		end
	end
end

-- Twelve penguins on their way round the zoo.
local function march(t: number, calm: boolean)
	local starts = home and home:GetAttribute("MarchAt") :: number?
	if not starts or not home or not penguins or penguins.note:GetAttribute("StrollAt") then
		return
	end
	local since = workspace:GetServerTimeNow() - starts
	for i, animal in penguins.animals do
		local x, z, dx, dz = Zoo.marches(park.march, home:GetAttribute("MarchFrom") :: number, since, i)
		local at = world(x, 0, z, dx, dz)
		if (at.Position - eye()).Magnitude > FAR then
			put(animal.props, nil)
		else
			put(animal.props, if calm then at else at * CFrame.new(0, math.abs(math.sin(t * 9 + i)) * 0.25, 0) * CFrame.Angles(0, 0, math.sin(t * 9 + i) * 0.14))
		end
	end
end

-- Parrots: in the tree of the aviary, or all over it.
local function flutter(t: number, calm: boolean)
	local middle = world(park.aviary.X, 0, park.aviary.Z)
	local since = workspace:GetServerTimeNow() - flown
	local hide = (middle.Position - eye()).Magnitude > FAR
	if hide and aviaryHidden then
		return
	end
	aviaryHidden = hide
	for i, bird in parrots do
		local at: CFrame? = nil
		if not hide then
			local turn = i * 2.4
			if since < Zoo.Aviary.hide then
				local round = turn + since * (1.1 + i % 3 * 0.3)
				at = middle * CFrame.Angles(0, round, 0) * CFrame.new(8 + i % 5 * 4, 8 + i % 4 * 5 + math.sin(t * 3 + i) * 2, 0) * CFrame.Angles(0, 0, if calm then 0 else math.sin(t * 24 + i) * 0.6)
			else
				at = middle * CFrame.Angles(0, turn, 0) * CFrame.new(3 + i % 3 * 2, 13 + i % 4 * 3, 0) * CFrame.Angles(0, turn * 2, 0)
			end
		end
		Props.put(bird.prop, at)
	end
end

local function spray(t: number, calm: boolean)
	local since = clock()
	for _, one in sprinklers do
		local on = since >= 0 and Zoo.sprays(since, one.number)
		one.ring.Transparency = if on then 0.55 else 1 -- how far it reaches, also for whoever wants no drops
		if on and not calm and t > one.next and (one.at - eye()).Magnitude < 110 then
			one.next = t + 0.3
			Props.burst(one.at + Vector3.yAxis, WATER, 6, Zoo.Sprinkler.wide)
			Sfx.at(one.at, "TideRush", 0.12, 50, 1.8)
		end
	end
end

-- Yards ------------------------------------------------------------------------------------------------------------------------

local function pen(note: Instance)
	if yards[note] or not note:GetAttribute("Kind") then
		return
	end
	local function of(name: string): any
		return note:GetAttribute(name)
	end
	local yard: Zoo.Yard = { kind = of("Kind"), x = of("X"), z = of("Z"), outX = of("OutX"), outZ = of("OutZ"), off = of("Off"), side = of("Side"), door = nil, shift = nil }
	local one: Yard = { note = note, yard = yard, number = of("Number"), open = if of("Closed") then 0 else 1, torn = nil, animals = {}, more = {}, hidden = false, jaw = 0, rattles = 0, speaks = os.clock() + of("Number") * 1.3 }
	yards[note] = one
	animals(one)
	local door = within(yard, yard.off * yard.side, 0, 4).Position
	link(note:GetAttributeChangedSignal("Moves"), function()
		if of("Moves") then
			Sfx.at(door, "CeilingCreak", 0.8, 150, 1.3)
		end
	end)
	link(note:GetAttributeChangedSignal("Closed"), function()
		Sfx.at(door, "GateSlam", if of("Closed") then 0.9 else 0.5, 170, if of("Closed") then 1 else 1.2)
	end)
	link(note:GetAttributeChangedSignal("Torn"), function()
		if of("Torn") then
			Sfx.at(door, "SmashCans", 1, 220, 0.7)
			Props.puffs(door - Vector3.yAxis * 3, 4, 1.2)
		end
	end)
	link(note:GetAttributeChangedSignal("Fed"), function()
		Sfx.at(door, "SnackCrunch", 0.7, 90)
		if not Ui.calm() then
			Props.burst(door, YELLOW, 8, 4)
		end
	end)
	link(note:GetAttributeChangedSignal("Open"), function()
		Sfx.at(within(yard, 0, Zoo.Mouth.v, 4).Position, if of("Open") then "ProblemYawn" else "DinosaurSnap", 1, 150, 0.6)
	end)
	link(note:GetAttributeChangedSignal("Roar"), function()
		local stand = Zoo.Stands.Lion[2]
		local mouth = within(yard, stand[2], stand[3], 0) * CFrame.new(4, 5, 7)
		Sfx.at(mouth.Position, "GorillaRoar", 1, 320, 0.9, "Creatures")
		Fx.Roar(mouth * CFrame.Angles(0, math.pi, 0), base.Position.Y)
	end)
	link(note:GetAttributeChangedSignal("Stole"), function()
		Sfx.at(within(yard, Zoo.Tyre.u, Zoo.Tyre.v, 4).Position, "MonkeyScream", 0.8, 110, 1, "Creatures")
	end)
	link(note:GetAttributeChangedSignal("Rise"), function()
		if of("Rise") then
			Sfx.at(within(yard, 6, 15, 3).Position, "CeilingCreak", 0.5, 80, 0.8)
		end
	end)
end

-- What the sign of the empty enclosure has to say about somebody.
local function talk(part: Instance)
	if not part:IsA("BasePart") or part:GetAttribute("Find") ~= "EmptyEnclosure" then
		return
	end
	local gui = Instance.new("BillboardGui")
	gui.Size, gui.StudsOffset, gui.MaxDistance, gui.LightInfluence, gui.Enabled = UDim2.fromOffset(300, 78), Vector3.new(0, 6, 0), 90, 0, false
	local words = Ui.make("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromHex("FFF6E0"), TextColor3 = Color3.fromHex("192438"), TextWrapped = true, TextScaled = true, Text = "", FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold) }, gui) :: TextLabel
	Ui.make("UICorner", { CornerRadius = UDim.new(0, 10) }, words)
	Ui.make("UITextSizeConstraint", { MaxTextSize = 20 }, words)
	Ui.make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, words)
	Sticker.bubble(words)
	gui.Adornee, gui.Parent = part, part
	table.insert(made, gui)
	local function say()
		local says = part:GetAttribute("Says")
		gui.Enabled = type(says) == "string"
		if type(says) == "string" then
			words.Text = says
			Sfx.at(part.Position, "TeacherWhistle", 0.25, 60, 1.6)
		end
	end
	link(part:GetAttributeChangedSignal("Says"), say)
	if part:GetAttribute("Says") then
		say()
	end
end

-- From the lookout: where everybody is. Only whoever stands up there is told.
local function clear()
	for _, one in marks do
		one.part:Destroy()
	end
	table.clear(marks)
end

local function view(what: any, hunters: any, target: any)
	if what ~= "View" or type(hunters) ~= "table" then
		return
	end
	told = os.clock()
	local list: { { kind: string, at: Vector3 } } = {}
	for _, at in hunters do
		table.insert(list, { kind = "Hunter", at = at })
	end
	if typeof(target) == "Vector3" then
		table.insert(list, { kind = "Goal", at = target })
	end
	for i, one in list do
		if marks[i] and marks[i].kind ~= one.kind then
			marks[i].part:Destroy()
			marks[i] = FindController.Mark(one.kind, one.at)
		elseif not marks[i] then
			marks[i] = FindController.Mark(one.kind, one.at)
		end
		marks[i].goal = one.at
	end
	for i = #marks, #list + 1, -1 do
		marks[i].part:Destroy()
		table.remove(marks, i)
	end
end

-- Everybody who pretends to be a flamingo looks like one on every screen.
local function pose()
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character and player:GetAttribute("Unseen") == "Flamingo" then
			Poses.apply(character, ONELEG, 1)
		end
	end
end

-- ---------------------------------------------------------------------------------------------------------------------------

local function car(part: Instance)
	local number = part:GetAttribute("Part")
	if part:IsA("BasePart") and type(number) == "number" then
		cars[number] = part
	end
end

local function seat(part: Instance)
	local number = part:GetAttribute("Seat")
	if part:IsA("BasePart") and type(number) == "number" then
		seats[number] = part
	end
end

local function crown(part: Instance)
	local number = part:GetAttribute("Head")
	if number then
		crowns[number] = part :: BasePart
	end
end

local WHAT = { ZooHead = crown, ZooYard = pen, ZooLeaf = leaf, ZooArm = arm, ZooTrain = car, ZooSeat = seat, Find = talk } :: { [string]: (Instance) -> () }

local function leave()
	RunService:UnbindFromRenderStep("ZooRides")
	for _, one in links do
		one:Disconnect()
	end
	for _, one in yards do
		for _, animal in one.animals do
			for _, prop in animal.props do
				Props.drop(prop)
			end
		end
		for _, prop in one.more do
			Props.drop(prop)
		end
	end
	for _, prop in train do
		Props.drop(prop)
	end
	for _, bird in parrots do
		Props.drop(bird.prop)
	end
	for _, item in made do
		item:Destroy()
	end
	clear()
	for _, list in { links, made, leaves, arms, yards, cars, seats, crowns, train, parrots, sprinklers } :: { any } do
		table.clear(list)
	end
	map, home, park, penguins = nil, nil, nil, nil
	flown, chugs, whistled, aviaryHidden = -99, 0, 0, false
end

-- The two rings and the crossings, as the server wrote them down.
local function read(from: Instance): boolean
	local function ring(name: string): any
		local list: any = {}
		for _, key in { "x", "half", "near", "far", "round", "way" } do
			list[key] = from:GetAttribute(name .. key)
			if type(list[key]) ~= "number" then
				return nil
			end
		end
		return list
	end
	local track, around, halt, aviary, zero = ring("Track"), ring("March"), from:GetAttribute("Halt"), from:GetAttribute("Aviary"), from:GetAttribute("Base")
	if not track or not around or not halt or not aviary or not zero then
		return false
	end
	local crossings, i = {}, 1
	while from:GetAttribute(`Crossing{i}`) do
		table.insert(crossings, { s = from:GetAttribute(`Crossing{i}`) })
		i += 1
	end
	park, base = { track = track, march = around, halt = halt, aviary = aviary, crossings = crossings }, zero :: CFrame
	return true
end

local function enter(new: Instance)
	if new.Name ~= "ContractMap" or new == map then
		return
	end
	leave()
	task.wait(1) -- its parts arrive after it
	if new.Parent ~= workspace or new:GetAttribute("Place") ~= "Zoo" or map == new then
		return
	end
	local folder: Instance? = nil
	for _, item in CollectionService:GetTagged("Zoo") do
		if item:IsDescendantOf(new) then
			folder = item
		end
	end
	if not folder or not read(folder) then
		return
	end
	map, home = new, folder
	for tag, act in WHAT do
		for _, item in CollectionService:GetTagged(tag) do
			if item:IsDescendantOf(new) then
				act(item)
			end
		end
		link(CollectionService:GetInstanceAddedSignal(tag), function(item) -- what streams in later
			if item:IsDescendantOf(new) then
				act(item)
			end
		end)
		link(CollectionService:GetInstanceRemovedSignal(tag), function(item) -- and what streams out
			for _, list in { cars, seats, crowns } :: { any } do
				for number, part in list do
					if part == item then
						list[number] = nil
					end
				end
			end
			leaves[item], arms[item] = nil, nil
		end)
	end
	for i = 1, 14 do
		table.insert(parrots, { prop = Props.make("Parrot", 1, FEATHERS[i % #FEATHERS + 1]), phase = i * 1.7 })
	end
	local number = 1
	while folder:GetAttribute(`Sprinkler{number}`) do
		local at = folder:GetAttribute(`Sprinkler{number}`) :: Vector3
		local post = Props.plain(Vector3.new(0.5, 1.4, 0.5), DUST)
		post.CFrame = CFrame.new(at + Vector3.yAxis * 0.7)
		local ring = Props.plain(Vector3.new(0.2, Zoo.Sprinkler.wide * 2, Zoo.Sprinkler.wide * 2), WET, Enum.PartType.Cylinder)
		ring.Reflectance = 0.18
		ring.CFrame, ring.Transparency = CFrame.new(at + Vector3.yAxis * 0.25) * CFrame.Angles(0, 0, math.pi / 2), 1
		table.insert(made, post)
		table.insert(made, ring)
		table.insert(sprinklers, { at = at, ring = ring, number = number, next = 0 })
		number += 1
	end
	link(folder:GetAttributeChangedSignal("Flown"), function()
		flown = (folder:GetAttribute("Flown") or -99) :: number
		local at = world(park.aviary.X, 14, park.aviary.Z).Position
		Sfx.at(at, "RabbitSqueak", 0.9, 260, 0.75)
		Sfx.at(at, "NetThrow", 0.9, 260, 1.4)
		Fx.Feathers(at, if Ui.calm() then 3 else 10)
	end)
	link(folder:GetAttributeChangedSignal("Bumps"), function()
		if cars[1] then
			Sfx.at(cars[1].Position, "CarBump", 0.9, 190, 1.1)
			Props.puffs(cars[1].Position - Vector3.yAxis * 3, 2, 1)
		end
	end)
	link(((ReplicatedStorage:WaitForChild("RunState") :: Instance):WaitForChild("Zoo") :: RemoteEvent).OnClientEvent, view)
	link(RunService.Stepped, pose)
	RunService:BindToRenderStep("ZooRides", Enum.RenderPriority.Camera.Value - 5, function(dt) -- before the camera, or it follows where the server saw the seat
		ride(dt)
		heads()
	end)
	link(RunService.PreRender, function(dt)
		local t, calm = os.clock(), Ui.calm()
		gates(dt)
		for _, one in yards do
			graze(one, t, dt, calm)
		end
		march(t, calm)
		flutter(t, calm)
		spray(t, calm)
		for _, one in marks do -- the server says it twice a second, so they glide
			one.part.Position = one.part.Position:Lerp(one.goal, 1 - math.exp(-6 * dt))
		end
		if #marks > 0 and t - told > SHOWN then
			clear()
		end
	end)
end

function ZooController.Start()
	workspace.ChildAdded:Connect(enter)
	workspace.ChildRemoved:Connect(function(old)
		if old == map then
			leave()
		end
	end)
	local now = workspace:FindFirstChild("ContractMap")
	if now then
		task.spawn(enter, now)
	end
end

return ZooController
