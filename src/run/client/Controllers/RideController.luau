--!strict
-- The theme park on your screen: trains, the wheel, the log, cups, ghosts, tins and the bell. The server only says when something began, and
-- everybody works out the rest from the same rules (shared/Rides), so rides are smooth on a slow line. Nothing in here decides anything.
-- Bumper cars belong to VehicleController. Until the models of the park exist, plain shapes of the same size stand in for them.
-- Reduced effects: lamps do not blink, cups do not spin, no flash and only a few drops, but every sign that matters stays.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Art = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Art"))
local Client = script.Parent.Parent
local Drift = require(Client:WaitForChild("Drift"))
local FindController = require(script.Parent:WaitForChild("FindController")) :: any
local Furniture = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Furniture"))
local Fx = require(Client:WaitForChild("Fx"))
local Props = require(Client:WaitForChild("Props"))
local Rides = require(ReplicatedStorage.Run:WaitForChild("Rides"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Ui = require(Client:WaitForChild("Ui"))

local FAR = 260 -- studs. nothing that is further away than this moves
local GOLD, MINT, BULB, WATER = Color3.fromHex("FFC933"), Color3.fromHex("7FE0B8"), Color3.fromHex("FFC46B"), Color3.fromHex("9ED9E6")
local COLD = Color3.fromHex("8A6A45") -- a bulb that is off: amber glass
local SHOWN = 0.9 -- seconds a mark from the wheel stays without a new word from the server
local BULBS = 8 -- lamps over the sign of every ride
local SUNK = 9.6 -- studs a cardboard ghost waits below the floor
local STAGGER = 5 -- studs a second that somebody dizzy is carried off
local MIST = 170 -- studs from where the spray below the slide is seen
local MUSIC = 12 -- seconds of one turn of the barrel organ

type Mark = { part: Part, gui: BillboardGui, kind: string, goal: Vector3 }
type Arm = { hinge: CFrame, kind: string, parts: { [BasePart]: CFrame }, at: number }
type Tins = { board: BasePart, number: number, prop: Props.Prop, gone: number, thrown: { ball: Part, from: Vector3, to: Vector3, since: number, hit: boolean }? }
type Light = { bulbs: { Part }, kind: string, stop: number, music: number }
type Gift = { prop: Props.Prop, kind: string }

local me = Players.LocalPlayer
local RideController = {}

local map: Instance?
local home: Instance? -- the folder that says everything
local park: Rides.Plan?, base = nil, CFrame.identity
local links: { RBXScriptConnection } = {}
local made: { Instance } = {}
local props: { [string]: Props.Prop } = {} -- what moves, by a name of its own
local seats: { [string]: { [number]: BasePart } } = {}
local hooks: { [string]: BasePart } = {}
local arms: { [Instance]: Arm } = {}
local tins: { [Instance]: Tins } = {}
local lights: { Light } = {}
local gifts: { [Player]: Gift } = {}
local marks: { Mark } = {}
local popped: { [number]: number } = {}
local sat: BasePart?, facing: number = nil, 0
local told, clicks, rushed, creaked, spun, called = 0, 0, 0, 0, 0, 0
local wet: Part?, flash: Part? = nil, nil
local falls: { { layer: Texture, speed: number, from: number } } = {} -- the water on the slide
local spray: BasePart?, misty = nil, true
local glow: Props.Prop? = nil -- the lamp that climbs to the bell

local function link(signal: RBXScriptSignal, act: (...any) -> ())
	table.insert(links, signal:Connect(act))
end

local function eye(): Vector3
	return workspace.CurrentCamera.CFrame.Position
end

local function get(name: string): any
	return if home then home:GetAttribute(name) else nil
end

-- A model of the park, or a plain block that is as big. Both stand on the ground.
local function model(name: string, scale: number?): Props.Prop
	local size = scale or 1
	if Props.has(name) then
		return Props.make(name, size, Color3.new(1, 1, 1))
	end
	local row = Furniture.List[name]
	return { pieces = { { part = Props.plain(Vector3.new(row.w, row.h, row.d) * size, Color3.fromHex(row.color)), at = CFrame.new(0, row.h / 2 * size, 0) } }, scale = size }
end

-- The big wheel without a model: a hub, eight spokes and a rim of sixteen pieces. One block would hide the whole sky.
local function ring(): Props.Prop
	if Props.has("WheelRing") then
		return Props.make("WheelRing", 1, Color3.new(1, 1, 1))
	end
	local pieces: { any } = { { part = Props.plain(Vector3.new(5, 5, 4), GOLD), at = CFrame.identity } }
	local far = Rides.Wheel.radius
	for i = 1, 8 do
		table.insert(pieces, { part = Props.plain(Vector3.new(0.8, far, 0.8), Color3.fromHex("E8E2D2")), at = CFrame.Angles(0, 0, i * math.pi / 4) * CFrame.new(0, far / 2, 0) })
	end
	for i = 1, 16 do
		table.insert(pieces, { part = Props.plain(Vector3.new(far * 0.4, 1, 1.4), Color3.fromHex(if i % 2 == 0 then "C9483E" else "F2E6C8")), at = CFrame.Angles(0, 0, i * math.pi / 8) * CFrame.new(0, far, 0) })
	end
	return { pieces = pieces, scale = 1 }
end

local function prop(key: string, name: string): Props.Prop
	local one = props[key]
	if not one then
		one = if name == "WheelRing" then ring() else model(name)
		props[key] = one
	end
	return one
end

-- Cabins and cups come in three colours that take turns.
local function tone(name: string, number: number): string
	local other = if number % 3 == 1 then name else `{name}{(number - 1) % 3 + 1}`
	return if Props.has(other) then other else name
end

local function put(key: string, name: string, at: CFrame?)
	if at and (at.Position - eye()).Magnitude > FAR * 1.6 then
		at = nil
	end
	if at or props[key] then
		Props.put(prop(key, name), at)
	end
end

local function spot(at: any, u: number, v: number, y: number): CFrame -- looks out of it
	local x, z = Rides.spot(at, u, v)
	return base * CFrame.new(-x, y, z) * CFrame.Angles(0, -Rides.turn(at), 0)
end

local function sit(kind: string, where: (number) -> CFrame)
	for i, seat in seats[kind] or {} do
		seat.CFrame = where(i)
	end
end

local function hang(key: string, at: CFrame) -- clear, but a button hangs on it
	if hooks[key] then
		hooks[key].CFrame = at
	end
end

-- Whoever rides along looks ahead when they get on, and turns with it in every bend. Not in a cup: that would make people sick.
local function lookAhead()
	local character, camera = me.Character, workspace.CurrentCamera
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local seat = humanoid and humanoid.SeatPart
	local kind = seat and seat:GetAttribute("Ride")
	if not seat or not kind or kind == "Cups" or not seats[kind] or seats[kind][seat:GetAttribute("Seat") :: number] ~= seat or camera.CameraType == Enum.CameraType.Scriptable then
		sat = nil
		return
	end
	local look = seat.CFrame.LookVector
	local now = math.atan2(-look.X, -look.Z)
	if sat ~= seat then
		camera.CFrame = CFrame.lookAlong(camera.CFrame.Position, Vector3.new(look.X, 0, look.Z).Unit - Vector3.yAxis * 0.1)
	elseif now ~= facing then
		camera.CFrame = CFrame.new(camera.CFrame.Position) * CFrame.Angles(0, now - facing, 0) * camera.CFrame.Rotation
	end
	sat, facing = seat, now
end

-- Rides ------------------------------------------------------------------------------------------------------------

local function coaster(plan: Rides.Plan, now: number)
	local starts, track = get("CoasterStarts"), plan.track
	local half, from = track.long / 2, (get("CoasterHome") or 0) :: number
	local far, speed = from * half, 0
	if starts then
		far, speed = Rides.coaster(now - starts, from, get("CoasterCount") or 0, half)
	end
	local last = Rides.Coaster.cars + 1
	for car = 1, last do
		local at = Rides.car(base, track, far, car)
		hang(`Car{car}`, at * CFrame.new(0, 3, 0))
		if car < last or get("Thirteen") then
			put(`Car{car}`, "CoasterTrain", at)
		end
	end
	sit("Coaster", function(i)
		return Rides.carSeat(base, track, far, i)
	end)
	if speed > 0 then
		local nose = Rides.car(base, track, far, 1)
		if speed < 17 and nose.LookVector.Y < -0.2 and now > clicks + 0.45 then -- models look along +Z, so this is uphill
			clicks = now
			Sfx.at(nose.Position, "CoasterLift", 0.5, 130)
		elseif speed > 27 and now > rushed + 5 then
			rushed = now
			Sfx.at(nose.Position, "CoasterRush", 0.9, 220)
			for _, player in Players:GetPlayers() do
				if player:GetAttribute("Ride") == "Coaster" then
					Sfx.at(nose.Position, "CoasterCheer", 0.7, 220)
					break
				end
			end
		end
	end
end

local function wheel(plan: Rides.Plan, now: number)
	local ride, starts = Rides.find(plan, "Wheel"), get("WheelStarts")
	local gone = get("WheelBroken") ~= nil
	local angle = (get("WheelFrom") or 0) :: number
	if starts then
		angle = Rides.angle(angle, now - starts, 0)
		if now > starts and now > creaked + 6 then
			creaked = now
			Sfx.at(spot(ride, 0, 0, Rides.Wheel.hub).Position, "WheelCreak", 0.5, 150)
		end
	end
	put("WheelRing", "WheelRing", if gone then nil else spot(ride, 0, 0, Rides.Wheel.hub) * CFrame.Angles(0, 0, angle))
	for cabin = 1, Rides.Wheel.cabins do
		put(`Cabin{cabin}`, tone("WheelCabin", cabin), if gone then nil else Rides.cabinAt(base, ride, Rides.cabin(angle, cabin)))
	end
	sit("Wheel", function(i)
		return Rides.cabinSeat(base, ride, angle, i)
	end)
end

local function flume(plan: Rides.Plan, now: number, calm: boolean)
	local starts = get("FlumeStarts")
	local far, speed, seen = Rides.log(if starts then math.max(0, now - starts) else 0)
	local at = Rides.logAt(base, plan.flume, far)
	put("Log", "FlumeLog", if seen then at * CFrame.new(0, if calm then 0 else math.sin(now * 2.1) * 0.12, 0) else nil)
	hang("Log", at * CFrame.new(0, 2.5, 0))
	sit("Flume", function(i)
		return Rides.logSeat(base, plan.flume, far, i)
	end)
	if speed > 18 and now > spun + 4 then
		spun = now
		Sfx.at(at.Position, "FlumeRun", 0.7, 160)
	end
	if not calm then
		for _, one in falls do
			one.layer.OffsetStudsV = (one.from - now * one.speed) % one.layer.StudsPerTileV
		end
	end
	if spray then
		local near = (spray.Position - eye()).Magnitude < MIST
		if near ~= misty then
			misty = near
			for _, item in spray:GetChildren() do
				if item:IsA("ParticleEmitter") then
					item.Enabled = near
				end
			end
		end
	end
	local splash = get("SplashAt")
	local left = if splash then splash + Rides.Flume.splash.lasts - now else 0
	if wet then
		wet.Transparency = if left > 0 then 0.55 + 0.45 * math.clamp(1 - left / 2, 0, 1) else 1
	end
end

local function cups(plan: Rides.Plan, now: number, calm: boolean)
	local ride, starts = Rides.find(plan, "Cups"), get("CupsStarts")
	local gone, since = get("CupsBroken") ~= nil, if starts then now - starts else 0
	local turn = since * Rides.Cups.spin * math.min(1, since / 3) * (if calm then 0.3 else 1)
	put("CupPlate", "CupPlate", if gone then nil else spot(ride, 0, 0, 0.1) * CFrame.Angles(0, turn * 0.5, 0))
	for cup = 1, Rides.Cups.seats do
		local u, v = Rides.cup(cup)
		local own = if calm then 0 else turn * (if cup % 2 == 0 then -2 else 2)
		put(`Cup{cup}`, tone("TeaCup", cup), if gone then nil else spot(ride, u, v, 0.3) * CFrame.Angles(0, own, 0))
	end
	sit("Cups", function(i)
		return Rides.cupSeat(base, ride, i, if calm then 0 else turn * (if i % 2 == 0 then -2 else 2))
	end)
	if starts and now > called + 4 then
		called = now
		Sfx.at(spot(ride, 0, 0, 3).Position, "CupSpin", 0.4, 90, 0.7)
	end
end

local function ghosts(plan: Rides.Plan, now: number, calm: boolean, dt: number)
	local ride, starts = Rides.find(plan, "Ghost"), get("GhostStarts")
	local gone, since = get("GhostBroken") ~= nil, if starts then now - starts else 0
	local cars = {}
	for car = 1, Rides.Ghost.cars do
		local at = Rides.ghostAt(base, ride, Rides.ghostCar(since, car))
		cars[car] = at.Position
		put(`Ghost{car}`, "GhostCar", if gone then nil else at)
		hang(`Ghost{car}`, at * CFrame.new(0, 2.5, 0))
	end
	sit("Ghost", function(i)
		return Rides.ghostSeat(base, ride, since, i)
	end)
	local real = get("GhostReal")
	local which = (get("Seed") or 0) % Rides.Ghost.ghosts + 1
	for n = 1, Rides.Ghost.ghosts do
		local u, v, to = Rides.spook(n)
		local x, z = Rides.spot(ride, u, v)
		local lx, lz = Rides.spot(ride, u + to, v + (if to == 0 then 1 else 0))
		local stands = base * CFrame.new(-x, 0.3, z) * CFrame.Angles(0, -math.atan2(lx - x, lz - z), 0)
		local near = false
		for _, at in cars do
			near = near or (starts ~= nil and (at - stands.Position).Magnitude < Rides.Ghost.pops)
		end
		local before = popped[n] or 0
		local up = before + ((if near then 1 else 0) - before) * (1 - math.exp(-17 * dt))
		popped[n] = up
		if near and before < 0.02 then
			Sfx.at(stands.Position, "GhostHello", 0.7, 60, 0.9 + n * 0.05)
		elseif not near and before > 0.9 then
			Sfx.at(stands.Position, "GhostFold", 0.4, 40)
		end
		local free = if real and n == which then math.min(1, (now - real) / 3) else 0 -- this one is not made of cardboard, and off it goes
		put(`Spook{n}`, "CardboardGhost", if gone or (free >= 1) then nil else stands * CFrame.new(0, free * 9 - (if calm then 0 else SUNK * (1 - up)), 0) * CFrame.Angles(0, 0, if calm then 0 else math.sin(up * math.pi) * 0.12)) -- out of a slot in the floor, like a target at a fair
	end
end

-- Stalls, the bell, levers and lamps ---------------------------------------------------------------------------------

local function stalls(now: number, calm: boolean)
	for _, one in tins do
		local zero = one.board:GetAttribute("Zero") :: CFrame?
		local thrown = one.thrown
		if thrown then
			local p = math.min(1, (now - thrown.since) / 0.3)
			thrown.ball.CFrame = CFrame.new(thrown.from:Lerp(thrown.to, p) + Vector3.yAxis * math.sin(p * math.pi) * 1.5)
			if p >= 1 then
				thrown.ball:Destroy()
				one.thrown = nil
				if thrown.hit then
					one.gone = now + 0.5
					Sfx.at(thrown.to, "StallTins", 0.8, 80)
					Props.burst(thrown.to, GOLD, if calm then 3 else 9, 1.5)
				else
					Sfx.at(thrown.to, "StallMiss", 0.5, 50)
				end
			end
		end
		Props.put(one.prop, if zero and now >= one.gone and not one.board:GetAttribute("Broken") and (zero.Position - eye()).Magnitude < FAR then zero * CFrame.new(Rides.tins(now, one.number), 0, 0) else nil)
	end
end

local function throw(one: Tins)
	if (one.board:GetAttribute("Throws") or 0) == 0 or one.thrown then
		return
	end
	local zero = one.board:GetAttribute("Zero") :: CFrame?
	local who = Players:GetPlayerByUserId((one.board:GetAttribute("By") or 0) :: number)
	local character = who and who.Character
	if not zero then
		return
	end
	local now, hit = workspace:GetServerTimeNow(), one.board:GetAttribute("Hit") == true
	local from = if character then character:GetPivot().Position + Vector3.yAxis else (zero * CFrame.new(0, 1, 8)).Position
	local to = (zero * CFrame.new(Rides.tins(now + 0.3, one.number) * (if hit then 1 else 0.2) + (if hit then 0 else 2.5), 1.5, 0)).Position
	local ball = Props.plain(Vector3.one * 0.9, Color3.fromHex("F4F0E0"), Enum.PartType.Ball)
	ball.CFrame = CFrame.new(from)
	one.thrown = { ball = ball, from = from, to = to, since = now, hit = hit }
	Sfx.at(from, "StallThrow", 0.5, 50, 1.4)
end

local function bell(plan: Rides.Plan, now: number)
	local light = glow
	if light then
		local high = Rides.light(now)
		local top = high > 1 - Rides.Bell.good
		local size = if top then 1.3 else 1 -- it swells as well, for everybody who cannot tell the two colours apart
		Props.put(light, if get("Won") then nil else spot(plan.vault, 19, 4.15, 3 + 14.5 * high))
		for _, piece in light.pieces do
			local part = piece.part
			if light.scale ~= size then
				part.Size *= size / light.scale
				piece.at = CFrame.new(piece.at.Position * size / light.scale)
			end
			if part.Material == Enum.Material.Neon then
				part.Color = if top then MINT else GOLD
			end
		end
		light.scale = size
	end
end

local function swing(dt: number)
	for _, one in arms do
		local down = get(one.kind .. "Power") ~= nil
		one.at += ((if down then -0.6 else 0.6) - one.at) * (1 - math.exp(-14 * dt))
		for part, from in one.parts do
			part.CFrame = one.hinge * CFrame.Angles(one.at, 0, 0) * from
		end
	end
end

local function lamps(plan: Rides.Plan, now: number, calm: boolean)
	for _, one in lights do
		local on = get(one.kind .. "Power") ~= nil
		for i, bulb in one.bulbs do
			local lit = on and (calm or (i + math.floor(now * 4)) % 2 == 0)
			bulb.Material = if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
			bulb.Color = if lit then BULB else COLD
		end
		if on and now > one.music then
			one.music = now + MUSIC
			local ride = Rides.find(plan, one.kind)
			Sfx.at(spot(ride, 0, 8, 6).Position, "RideMusic", 0.35, Rides.Music, 1, "Music")
		end
	end
end

-- What people have won, on their backs and over their heads.
local function carried(now: number, calm: boolean)
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local kind = if player:GetAttribute("PlushBear") then "PlushBear" elseif player:GetAttribute("Balloon") then "PrizeBalloon" else nil
		local one = gifts[player]
		if one and (one.kind ~= kind or not root) then
			Props.drop(one.prop)
			gifts[player], one = nil, nil
		end
		if kind and root and root:IsA("BasePart") then
			if not one then
				one = { prop = model(kind, if kind == "PlushBear" then 0.3 else 0.7), kind = kind }
				gifts[player] = one
				Sfx.at(root.Position, if kind == "PlushBear" then "BearSorry" else "BalloonUp", 0.6, 60)
			end
			local sway = if calm then 0 else math.sin(now * 2) * 0.15
			Props.put((one :: Gift).prop, root.CFrame * (if kind == "PlushBear" then CFrame.new(0, -0.6, 1.5) else CFrame.new(1.4, 1.6, 0) * CFrame.Angles(0, 0, sway)))
		end
	end
	for player, one in gifts do
		if not player.Parent then
			Props.drop(one.prop)
			gifts[player] = nil
		end
	end
	local till, at = get("BearTill"), get("BearAt")
	local lies = till and at and now < till
	put("Bear", "PlushBear", if lies then CFrame.new(at) * CFrame.Angles(0, if calm then 0 else math.sin(now * 9) * 0.25, 0) else nil)
end

-- The view from the wheel. Only whoever is up there is told.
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
		if not marks[i] or marks[i].kind ~= one.kind then
			if marks[i] then
				marks[i].part:Destroy()
			end
			marks[i] = FindController.Mark(one.kind, one.at)
		end
		marks[i].goal = one.at
	end
	for i = #marks, #list + 1, -1 do
		marks[i].part:Destroy()
		table.remove(marks, i)
	end
end

-- Whoever is dizzy does not walk where they wanted to.
local function stagger(dt: number)
	local till = me:GetAttribute("Dizzy") :: number?
	local now = workspace:GetServerTimeNow()
	local character = me.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if till and now < till and root and root:IsA("BasePart") and humanoid and humanoid.Health > 0 and not humanoid.SeatPart then
		Drift.push(root, Vector3.new(math.sin(now * 2.6), 0, math.cos(now * 2.6)) * STAGGER * math.min(1, till - now), dt)
	end
end

-- ------------------------------------------------------------------------------------------------------------------------

local function seat(item: Instance)
	local number, kind = item:GetAttribute("Seat"), item:GetAttribute("Ride")
	if item:IsA("BasePart") and type(number) == "number" and type(kind) == "string" then
		seats[kind] = seats[kind] or {}
		seats[kind][number] = item
	end
end

local function arm(item: Instance)
	local hinge, index = item:GetAttribute("Hinge") :: CFrame?, item:GetAttribute("Ride") :: number?
	if arms[item] or not hinge or not index then
		return
	end
	local one: Arm = { hinge = hinge, kind = Rides.Kinds[index], parts = {}, at = 0.6 }
	local function add(part: Instance)
		if part:IsA("BasePart") then
			one.parts[part] = (hinge * CFrame.Angles(0.6, 0, 0)):ToObjectSpace(part.CFrame)
		end
	end
	for _, part in item:GetDescendants() do
		add(part)
	end
	link(item.DescendantAdded, add)
	link(item.DescendantRemoving, function(part)
		one.parts[part :: BasePart] = nil
	end)
	arms[item] = one
end

local function queue(item: Instance)
	local function here(): Vector3
		local ride = park and park.rides[item:GetAttribute("Ride") :: number]
		local lines = ride and ride.queue
		return if ride and lines then spot(ride, lines[1], lines[2] + 7, 3).Position else Vector3.zero
	end
	link(item:GetAttributeChangedSignal("Torn"), function()
		Sfx.at(here(), "QueueTear", 0.8, 90)
	end)
	link(item:GetAttributeChangedSignal("Sighs"), function()
		Sfx.at(here(), "QueueSigh", 0.8, 90)
	end)
end

local function board(item: Instance)
	local number = item:GetAttribute("Stall")
	if tins[item] or not item:IsA("BasePart") or type(number) ~= "number" then
		return
	end
	local one: Tins = { board = item, number = number, prop = model("TinPyramid"), gone = 0, thrown = nil }
	tins[item] = one
	link(item:GetAttributeChangedSignal("Throws"), function()
		throw(one)
	end)
	link(item:GetAttributeChangedSignal("Wins"), function()
		Sfx.at(item.Position, "StallWin", 0.7, 100)
		if not Ui.calm() then
			Fx.Confetti(item.Position, Vector3.yAxis)
		end
	end)
end

local function bumper(item: Instance)
	if item:GetAttribute("Kind") == "Bumper" then
		link(item:GetAttributeChangedSignal("Hits"), function()
			local body = (item :: Model).PrimaryPart
			if body then
				Sfx.at(body.Position, "BumperHit", 0.7, 110)
				if not Ui.calm() then
					Props.burst(body.Position + Vector3.yAxis, BULB, 4, 2)
				end
			end
		end)
	end
end

-- The voice that asks for the smallest of the crew, until somebody has answered it.
local function missed(item: Instance)
	if not item:IsA("BasePart") or item:GetAttribute("Find") ~= "LostChild" then
		return
	end
	local here = map
	task.spawn(function()
		task.wait(12)
		while map == here and item.Parent and not item:GetAttribute("Gone") do
			Sfx.at(item.Position, "ParkVoice", 0.8, 240)
			task.wait(28)
		end
	end)
end

local WHAT = { RideSeat = seat, RideArm = arm, RideQueue = queue, RideTins = board, Vehicle = bumper, Find = missed } :: { [string]: (Instance) -> () }
local HOOKS = { Train = { "Car1", "Car2", "Car3", "Car4" }, Flume = { "Log" }, Ghost = { "Ghost1", "Ghost2" } } :: { [string]: { string } }

local function forget(item: Instance) -- it has streamed out
	for _, list in seats do
		for number, part in list do
			if part == item then
				list[number] = nil
			end
		end
	end
	arms[item] = nil
	local one = tins[item]
	if one then
		Props.drop(one.prop)
		if one.thrown then
			one.thrown.ball:Destroy()
		end
		tins[item] = nil
	end
end

local function leave()
	RunService:UnbindFromRenderStep("Rides")
	for _, one in links do
		one:Disconnect()
	end
	for _, one in props do
		Props.drop(one)
	end
	for item in table.clone(tins) do
		forget(item)
	end
	for _, one in gifts do
		Props.drop(one.prop)
	end
	if glow then
		Props.drop(glow)
	end
	for _, item in made do
		item:Destroy()
	end
	clear()
	for _, list in { links, made, props, seats, hooks, arms, tins, lights, gifts, popped, falls } :: { any } do
		table.clear(list)
	end
	map, home, park, wet, glow, flash, sat, spray = nil, nil, nil, nil, nil, nil, nil, nil
	misty = true
	told, clicks, rushed, creaked, spun, called = 0, 0, 0, 0, 0, 0
end

-- Clicks, gongs and splashes, whenever the server counts one of them on.
local function hear(plan: Rides.Plan)
	local folder = home :: Instance
	local function on(name: string, act: () -> ())
		link(folder:GetAttributeChangedSignal(name), act)
	end
	for _, ride in plan.rides do
		local at = spot(ride, ride.queue and 12 or 0, (ride.queue and ride.queue[2] or 9), 3).Position
		on(ride.kind .. "Power", function()
			if get(ride.kind .. "Power") then
				Sfx.at(at, "RideLever", 0.8, 80)
				Sfx.at(at, "RideStart", 0.7, 160)
			end
		end)
		on(ride.kind .. "Stops", function()
			Sfx.at(at, "RideStop", 0.7, 160)
		end)
		on(ride.kind .. "Broken", function()
			Sfx.at(at, "RideOutOfOrder", 0.9, 200)
		end)
	end
	on("CoasterWaits", function()
		if get("CoasterWaits") then
			local x, _, z = Rides.track(plan.track, ((get("CoasterHome") or 0) :: number) * plan.track.long / 2)
			Sfx.at((base * CFrame.new(-x, 3, z)).Position, "CoasterBrake", 0.7, 140)
		end
	end)
	on("Flashes", function()
		local half = plan.track.long / 2
		local since = workspace:GetServerTimeNow() - (get("CoasterStarts") or 0)
		local _, _, leg = Rides.coaster(since, get("CoasterHome") or 0, 2, half)
		local number = leg or 1
		local at = Rides.car(base, plan.track, (number - 1) * half + Rides.Drop[number], 1).Position + Vector3.yAxis * 6
		Sfx.at(at, "CoasterFlash", 0.9, 240)
		if flash and not Ui.calm() then
			local light = flash
			light.CFrame, light.Transparency = CFrame.new(at), 0.2
			task.delay(0.15, function()
				light.Transparency = 1
			end)
		end
	end)
	on("Bonks", function()
		if me:GetAttribute("Ride") == "Coaster" then
			Sfx.play("StallMiss", 0.8)
		end
	end)
	on("SplashAt", function()
		if not get("SplashAt") then
			return
		end
		local at = (base * CFrame.new(-plan.flume.x, 3, Rides.Flume.pool)).Position
		Sfx.at(at, "FlumeSplash", 1, 220)
		for i = 1, if Ui.calm() then 1 else 4 do
			Fx.Splash(at + Vector3.new(math.sin(i * 1.7) * 6, 0, math.cos(i * 1.7) * 6))
		end
	end)
	on("GhostReal", function()
		if get("GhostReal") then
			Sfx.at(spot(Rides.find(plan, "Ghost"), 0, 0, 4).Position, "GhostGift", 0.8, 90)
		end
	end)
	on("Sulks", function()
		Sfx.at(get("SulkAt") or Vector3.zero, "BearSorry", 0.9, 100)
	end)
	on("Rings", function()
		Sfx.at(spot(plan.vault, 19, 3, 18).Position, "BellRing", 0.9, 220)
	end)
	on("Won", function()
		local at = spot(plan.vault, 4, 12, 4)
		Sfx.at(at.Position, "StallWin", 1, 260)
		if not Ui.calm() then
			Fx.Confetti(at.Position, Vector3.yAxis)
		end
	end)
end

local function decorate(plan: Rides.Plan)
	local function keep(part: Part): Part
		table.insert(made, part)
		return part
	end
	for _, ride in plan.rides do
		local one: Light = { bulbs = {}, kind = ride.kind, stop = 0, music = 0 }
		local lever = Rides.Levers[ride.kind]
		for i = 1, BULBS do
			local bulb = keep(Props.plain(Vector3.one * 0.7, BULB, Enum.PartType.Ball))
			bulb.CFrame = spot(ride, lever[1] - 5.25 + (i - 1) * 1.5, lever[2] - 0.5, 11.2)
			one.bulbs[i] = bulb
		end
		table.insert(lights, one)
	end
	local pool = keep(Props.plain(Vector3.new(0.15, (Rides.Flume.splash.wide + 10) * 2, (Rides.Flume.splash.wide + 10) * 2), WATER, Enum.PartType.Cylinder))
	pool.CFrame, pool.Transparency, pool.Reflectance = base * CFrame.new(-plan.flume.x, 0.1, Rides.Flume.pool) * CFrame.Angles(0, 0, math.pi / 2), 1, 0.1
	wet = pool
	-- White water down the slide, on sheets that stand on their heads: their front looks up, so the picture of a waterfall runs downhill.
	for _, part in Rides.trough() do
		if part[1] >= Rides.Fall[1] - 0.1 and part[2] <= Rides.Fall[2] + 6 then
			local cf, far = Rides.laid(base, Rides.bed(plan.flume), part[1], part[2])
			local sheet = keep(Props.plain(Vector3.new(6.6, far, 0.1), WATER))
			sheet.CFrame, sheet.Transparency = CFrame.fromMatrix((cf * CFrame.new(0, 0.62, 0)).Position, -cf.XVector, -cf.ZVector, -cf.YVector), 0.45
			for i, row in { { 9, 22, 17, 0.1 }, { 13, 34, 27, 0.45 } } do
				local layer = Instance.new("Texture")
				layer.Texture, layer.Face, layer.StudsPerTileU, layer.StudsPerTileV = Art.of("PlaceSurfaceFall.png"), Enum.NormalId.Front, row[1], row[2]
				layer.Transparency, layer.ZIndex, layer.Parent = row[4], i, sheet
				table.insert(falls, { layer = layer, speed = row[3], from = part[1] })
			end
		end
	end
	local foot, _ = Rides.laid(base, Rides.bed(plan.flume), Rides.Fall[2] - 1, Rides.Fall[2] + 1)
	local edge = Props.plain(Vector3.new(8, 6, 0.2), WATER) -- only says where
	edge.CFrame = foot * CFrame.new(0, 1.5, 0)
	local mist = Fx.Fall(edge)
	edge:Destroy()
	table.insert(made, mist)
	spray = mist
	if Props.has("BellLamp") then
		glow = Props.make("BellLamp", 1, GOLD)
	else
		local light = Props.plain(Vector3.one * 1.5, GOLD, Enum.PartType.Ball)
		light.Material = Enum.Material.Neon
		glow = { pieces = { { part = light, at = CFrame.identity } }, scale = 1 }
	end
	local bright = keep(Props.plain(Vector3.one * 7, Color3.new(1, 1, 1), Enum.PartType.Ball))
	bright.Material, bright.Transparency = Enum.Material.Neon, 1
	flash = bright
end

local function enter(new: Instance)
	if new.Name ~= "ContractMap" or new == map then
		return
	end
	leave()
	task.wait(1) -- its parts arrive after it
	if new.Parent ~= workspace or new:GetAttribute("Place") ~= "ThemePark" or map == new then
		return
	end
	local folder: Instance? = nil
	for _, item in CollectionService:GetTagged("Rides") do
		if item:IsDescendantOf(new) then
			folder = item
		end
	end
	local plan = folder and Rides.hear(function(name)
		return folder:GetAttribute(name)
	end)
	if not folder or not plan then
		return
	end
	map, home, park, base = new, folder, plan, folder:GetAttribute("Base") :: CFrame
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
		link(CollectionService:GetInstanceRemovedSignal(tag), forget)
	end
	local function find()
		for where, names in HOOKS do
			local inside = folder:FindFirstChild(where)
			for _, name in names do
				hooks[name] = (if inside then inside:FindFirstChild(name) else nil) :: any
			end
		end
	end
	find()
	decorate(plan)
	hear(plan)
	link(((ReplicatedStorage:WaitForChild("RunState") :: Instance):WaitForChild("Rides") :: RemoteEvent).OnClientEvent, view)
	link(RunService.Stepped, function(_, dt)
		stagger(dt)
	end)
	local looked = 0
	-- Before the camera of this frame. The server writes the seats too, and a camera that is placed first would follow an old one.
	RunService:BindToRenderStep("Rides", Enum.RenderPriority.Camera.Value - 5, function(dt)
		local now, calm = workspace:GetServerTimeNow(), Ui.calm()
		if now > looked + 1 then
			looked = now
			find()
		end
		coaster(plan, now)
		wheel(plan, now)
		flume(plan, now, calm)
		cups(plan, now, calm)
		ghosts(plan, now, calm, dt)
		stalls(now, calm)
		bell(plan, now)
		swing(dt)
		lamps(plan, now, calm)
		carried(now, calm)
		lookAhead()
		for _, one in marks do -- the server says it twice a second, so they glide
			one.part.Position = one.part.Position:Lerp(one.goal, 1 - math.exp(-6 * dt))
		end
		if #marks > 0 and os.clock() - told > SHOWN then
			clear()
		end
	end)
end

function RideController.Start()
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

return RideController
