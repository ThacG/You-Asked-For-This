--!strict
-- Everything that is driven, on this screen: the rover of the moon and the tractor of the farm. The server decides where they are and who
-- sits on them, see MoonActs and FarmActs. Whoever drives sees their own orders at once (shared/Pilot), everybody else sees the way the
-- server tells a moment later. Here the wheels turn and steer, the body leans, follows the ground and hums. What is sent is only the wish.
-- All of it happens right before the camera in the same frame, or the view from the seat would shake.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Common, Run = ReplicatedStorage:WaitForChild("Common"), ReplicatedStorage:WaitForChild("Run")
local Art = require(Common:WaitForChild("Art"))
local DriveView = require(Client:WaitForChild("DriveView"))
local Furniture = require(Run:WaitForChild("Furniture"))
local Fx = require(Client:WaitForChild("Fx"))
local Keys = require(Common:WaitForChild("Client"):WaitForChild("Keys"))
local Moon = require(Run:WaitForChild("Moon"))
local Obey = require(Client:WaitForChild("Obey"))
local Pilot = require(Run:WaitForChild("Pilot"))
local Rides = require(Run:WaitForChild("Rides"))
local Published = require(Common:WaitForChild("Published"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Tractor = require(Run:WaitForChild("Tractor"))
local Ui = require(Client:WaitForChild("Ui"))
local Vehicles = require(Run:WaitForChild("Vehicles"))

local VehicleController = {}

local me = Players.LocalPlayer
local HALF = CFrame.Angles(0, math.pi, 0)
local DEAD = 0.12 -- of a stick, before it counts
local EYES = 0.3 -- seconds after climbing on in which the view turns to the front
local MOTOR = { Rover = "RoverMotor", Tractor = "TractorMotor", Bumper = "BumperHum" } :: { [string]: string } -- loops that are still missing. Until then CarPass stands in

type Ground = { high: number?, nose: Vector3, left: Vector3, rise: number, last: number? }
type Piece = { part: BasePart, at: CFrame, bed: boolean }
type Wheel = { part: BasePart, at: Vector3, face: CFrame, centre: CFrame, round: number, way: number, steers: boolean, turned: number }
type One = {
	model: Model, id: string, row: Vehicles.Row, origin: CFrame, body: BasePart, bed: BasePart?, seats: { BasePart }, art: Folder, pieces: { Piece }, wheels: { Wheel },
	film: Vehicles.Film, pilot: Pilot.Pilot?, slip: Pilot.Slip, shown: Pilot.Shown?, high: number, ground: Ground, under: Ground, sway: Vehicles.Sway, push: number,
	soundAt: number, puffAt: number, bumpAt: number, driven: boolean, askedAt: number, motor: AudioPlayer?, links: { RBXScriptConnection },
}
local all: { [Instance]: One } = {}
local steer: UnreliableRemoteEvent?
local controls: any
local number = 0 -- of the last message. It never starts over, so that an old one cannot count again
local aboard: One?, climbedAt, honkedAt = nil, -1, -10
local left: One? -- whose driver has got off in this frame
local context: InputContext, gasKey: InputAction, brakeKey: InputAction
local seen = RaycastParams.new() -- the ground
seen.FilterType, seen.FilterDescendantsInstances, seen.IgnoreWater = Enum.RaycastFilterType.Include, { workspace.Terrain }, true
local touch = RaycastParams.new() -- what it could run into
touch.FilterType, touch.RespectCanCollide, touch.IgnoreWater = Enum.RaycastFilterType.Exclude, true, true

-- Its model --------------------------------------------------------------------------------------------------------

local function copies(one: One, name: string, act: (BasePart, CFrame) -> ()): boolean
	local set = ReplicatedStorage:FindFirstChild(one.row.set)
	local any = false
	for _, ready in if set then set:GetChildren() else {} do
		if ready.Name == name and ready:IsA("BasePart") then
			local part = ready:Clone()
			part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
			part.Parent = one.art
			act(part, CFrame.new((ready:GetAttribute("Centre") or Vector3.zero) :: Vector3))
			any = true
		end
	end
	return any
end

local function dress(one: One)
	local row = one.row
	local function body(name: string, bed: boolean): boolean
		return copies(one, name, function(part, centre)
			table.insert(one.pieces, { part = part, at = centre, bed = bed })
		end)
	end
	local set = ReplicatedStorage:FindFirstChild(row.set)
	if body(Vehicles.coat(row, one.model:GetAttribute("Number"), function(name)
		return set ~= nil and set:FindFirstChild(name) ~= nil
	end), false) then
		if one.bed then
			body("FarmTrailer", true)
		end
		local round = false
		for _, wheel in row.wheels do
			round = copies(one, wheel.name, function(part, centre)
				table.insert(one.wheels, { part = part, at = Vector3.new(wheel.x, wheel.y, wheel.z), face = CFrame.Angles(0, math.rad(wheel.turn), 0), centre = centre, round = wheel.y, way = if wheel.turn == 180 then -1 else 1, steers = wheel.steers, turned = 0 })
			end) or round
		end
		if not round and row.block then -- all four in one piece: they cannot turn, but at least they are there
			body(row.block, false)
		end
		return
	end
	-- No model yet: the plain blocks of the server
	local home = one.body.CFrame * (if one.id == "Rover" then HALF else CFrame.identity) * CFrame.new(0, -row.up, 0)
	for _, part in one.model:GetChildren() do
		if part:IsA("BasePart") and not part:IsA("Seat") and part ~= one.body and part ~= one.bed then
			local at = home:ToObjectSpace(part.CFrame)
			if part.Name == "Wheel" then
				table.insert(one.wheels, { part = part, at = at.Position, face = at.Rotation, centre = CFrame.identity, round = part.Size.Y / 2, way = if at.LookVector.Z > 0 then -1 else 1, steers = at.Z > 0, turned = 0 })
			else
				table.insert(one.pieces, { part = part, at = at, bed = false })
			end
		end
	end
end

local function drop(model: Instance)
	local one = all[model]
	all[model] = nil
	if not one then
		return
	end
	for _, link in one.links do
		link:Disconnect()
	end
	one.art:Destroy()
	if one.motor then
		one.motor:Destroy()
	end
	if aboard == one then
		aboard = nil
		context.Enabled = false
		DriveView.Show(nil)
	end
end

local function level(): Ground
	return { high = nil, nose = Vector3.zAxis, left = Vector3.xAxis, rise = 0, last = nil }
end

-- It ran into something. The tractor tells that by itself, see Thuds in FarmController.
local function bump(one: One, way: number)
	local now = os.clock()
	if one.id == "Rover" and now > one.bumpAt then
		one.bumpAt = now + 1
		local nose = one.body.Position + one.body.CFrame.LookVector * one.row.long * way -- its body part looks ahead
		Sfx.at(nose, "CarBump", 0.6, 110)
		Fx.Chips(nose, Vector3.yAxis)
	end
end

local function hear(one: One)
	local said = Vehicles.read(one.model:GetAttribute("Motion"))
	if said then
		local last = one.film[#one.film]
		if last and last.stop == 0 and said.stop ~= 0 and math.abs(last.speed) > 6 then
			bump(one, math.sign(last.speed))
		end
		one.high = said.high
		Vehicles.film(one.film, said)
		local pilot = one.pilot
		if pilot then
			Pilot.hear(pilot, said, os.clock())
		end
	end
end

local function horn(one: One)
	local at = one.body.Position + Vector3.yAxis * 2
	Sfx.at(at, "TaxiHorn", 0.7, 170, one.row.horn)
end

local function meet(model: Instance)
	local id = model:GetAttribute("Kind")
	local row = if type(id) == "string" then Vehicles.List[id] else nil
	local body = model:WaitForChild("Body", 10) :: BasePart?
	local bed = if id == "Tractor" then model:WaitForChild("Bed", 10) :: BasePart? else nil
	local origin = model:GetAttribute("Origin")
	if not row or not body or typeof(origin) ~= "CFrame" or not model:IsA("Model") or not model:IsDescendantOf(workspace) or all[model] then
		return
	end
	local seats = {}
	for i = 1, #(row.seats or (if id == "Tractor" then Tractor.Seats else Moon.Seats)) do
		local seat = model:WaitForChild(`Seat{i}`, 10)
		if not seat then
			return
		end
		seats[i] = seat :: BasePart
	end
	if all[model] or not model:IsDescendantOf(workspace) then -- it took a while
		return
	end
	local art = Instance.new("Folder")
	art.Name = "VehicleArt"
	local one: One = {
		model = model, id = id :: string, row = row, origin = origin, body = body, bed = bed, seats = seats, art = art, pieces = {}, wheels = {},
		film = {}, pilot = nil, slip = { x = 0, z = 0, yaw = 0, bend = 0 }, shown = nil, high = body.Position.Y - row.up, ground = level(), under = level(), sway = Vehicles.sway(), push = 0,
		soundAt = 0, puffAt = 0, bumpAt = 0, driven = false, askedAt = 0, motor = nil, links = {},
	}
	dress(one)
	art.Parent = workspace
	all[model] = one
	table.insert(one.links, model:GetAttributeChangedSignal("Motion"):Connect(function()
		hear(one)
	end))
	table.insert(one.links, model:GetAttributeChangedSignal("Horns"):Connect(function()
		if aboard ~= one or not one.pilot or os.clock() - honkedAt > 1.5 then -- the driver has heard it already
			horn(one)
		end
	end))
	hear(one)
end

-- What the driver wants ----------------------------------------------------------------------------------------------

local function wish(): (number, number) -- to the side, and ahead
	if not controls then
		local scripts = me:FindFirstChild("PlayerScripts")
		local module = scripts and scripts:FindFirstChild("PlayerModule")
		if module then
			local ok, found = pcall(function()
				return (require :: any)(module):GetControls()
			end)
			controls = if ok then found else nil
		end
	end
	local move: Vector3 = if controls then controls:GetMoveVector() else Vector3.zero
	local function stick(value: number): number -- a thumb never lies quite still, and never pushes quite all the way
		return if math.abs(value) < DEAD then 0 else math.clamp(math.sign(value) * (math.abs(value) - DEAD) / (0.9 - DEAD), -1, 1)
	end
	local side, gas = stick(move.X), stick(-move.Z)
	local pressed = DriveView.Pressed
	if pressed.Left or pressed.Right then
		side = (if pressed.Right then 1 else 0) - (if pressed.Left then 1 else 0)
	end
	if pressed.Brake or brakeKey:GetState() then
		gas = -1
	elseif pressed.Gas or gasKey:GetState() then
		gas = 1
	end
	return side, gas
end

-- Does the server think that this stops it? Lamps and crates fly aside, and the tractor goes through everything but trees and houses. What is
-- not known here is left to the server.
local function hard(one: One, part: BasePart): boolean
	local kind = Furniture.List[part.Name]
	if not kind and part.Name == "Solid" and part.Parent then
		for _, other in part.Parent:GetChildren() do
			kind = kind or Furniture.List[other.Name]
		end
	end
	return kind ~= nil and (if one.id == "Tractor" then kind.class == "Fixed" else kind.class ~= "Light")
end

local function wall(one: One, way: number, dt: number): (boolean, boolean) -- on its left, on its right
	local pilot, row = one.pilot, one.row
	if not pilot or not one.shown or (way < 0 and one.bed) or one.id == "Bumper" then -- bumper cars only know the edge of their floor
		return false, false
	end
	local rig = pilot.rig
	local at = one.origin * CFrame.new(-rig.x, 0, rig.z) * CFrame.Angles(0, -rig.yaw, 0)
	local high = (one.ground.high or one.high) + 2.6
	local far = row.long + 0.5 + math.abs(rig.speed) * dt
	local ahead = at.LookVector * -way * far -- it looks along +Z
	local left, right = false, false
	for _, side in { -0.85, 0, 0.85 } do
		local from = (at * CFrame.new(side * row.half, 0, 0)).Position
		local hit = workspace:Raycast(Vector3.new(from.X, high, from.Z), ahead, touch)
		if hit and hit.Instance:IsA("BasePart") and hard(one, hit.Instance) then
			left, right = left or side >= 0, right or side <= 0
		end
	end
	return left, right
end

local function off()
	if aboard and steer then -- a slide or the duck has its own way off
		steer:FireServer("Off")
	end
end

local function honk()
	local one = aboard
	if one and one.pilot and steer and os.clock() - honkedAt > Vehicles.Horn then
		honkedAt = os.clock()
		horn(one)
		steer:FireServer("Horn")
	end
end

-- Somebody who sits needs no legs, and no prompt for the seat they are in.
local function board(now: number)
	local id, drives = Vehicles.of(me:GetAttribute("Ride"))
	local found: One? = nil
	for _, one in all do
		if id and one.id == id and (id ~= "Bumper" or one.model:GetAttribute("Driver") == me.UserId) then -- of some there are several
			found = one
		end
	end
	local was = aboard
	local wasDriver = was ~= nil and was.pilot ~= nil
	if found == was and (found == nil or wasDriver == drives) then
		return
	end
	if was and was.pilot then -- from here on it is shown as the server tells it, and glides over to that
		was.pilot = nil
	end
	aboard = found
	if found and drives then
		local last = found.film[#found.film]
		if last then
			found.pilot = Pilot.new(found.id, last, number, now)
		end
		climbedAt = now
	end
	local rover = (found or was) :: One
	local prompt = if rover.id == "Bumper" then nil else rover.body:FindFirstChild("Ride") -- the prompts of the tractor belong to FarmController, those of bumper cars to the server
	if prompt and prompt:IsA("ProximityPrompt") then
		prompt.Enabled = found == nil
	end
	local driving = found ~= nil and found.pilot ~= nil
	context.Enabled = driving
	DriveView.Show(if driving then "Drive" elseif found then "Ride" else nil, if found then found.row.name else nil, found ~= nil and found.id == "Tractor")
end

-- Drawing ------------------------------------------------------------------------------------------------------------

-- Lays a vehicle on the ground below its four corners. The frame looks along +Z and its left is +X.
local function lay(one: One, ground: Ground, x: number, z: number, yaw: number, half: number, long: number, dt: number): CFrame
	local flat = one.origin * CFrame.new(-x, 0, z) * CFrame.Angles(0, -yaw, 0)
	local top = (ground.high or one.high) + 9
	local function corner(u: number, v: number): Vector3
		local at = (flat * CFrame.new(u * half * 0.8, 0, v * long * 0.65)).Position
		local hit = workspace:Raycast(Vector3.new(at.X, top, at.Z), Vector3.yAxis * -24, seen)
		return Vector3.new(at.X, if hit then hit.Position.Y else one.high, at.Z)
	end
	local a, b, c, d = corner(1, 1), corner(-1, 1), corner(1, -1), corner(-1, -1)
	local nose, port = (a + b - c - d).Unit, (a + c - b - d).Unit
	local mean = (a.Y + b.Y + c.Y + d.Y) / 4
	local was = ground.high
	-- In the frame of the vehicle, so that a turn is never smoothed, only the slope
	nose, port = flat:VectorToObjectSpace(nose), flat:VectorToObjectSpace(port)
	local soft = 1 - math.exp(-13 * dt)
	if was and math.abs(mean - was) < 6 then
		ground.high = was + (mean - was) * (1 - math.exp(-28 * dt))
		ground.nose, ground.left = ground.nose:Lerp(nose, soft), ground.left:Lerp(port, soft)
		local rate = (mean - (ground.last or mean)) / math.max(dt, 1 / 240)
		ground.rise += (rate - ground.rise) * (1 - math.exp(-5 * dt))
	else
		ground.high, ground.nose, ground.left, ground.rise = mean, nose, port, 0
	end
	ground.last = mean
	local up = ground.nose:Cross(ground.left).Unit
	local look = ground.nose.Unit
	return CFrame.new(flat.X, ground.high :: number, flat.Z) * flat.Rotation * CFrame.fromMatrix(Vector3.zero, up:Cross(look), up, look)
end

local function sounds(one: One, now: number, at: Vector3, speed: number)
	local row = one.row
	local share = math.min(1, math.abs(speed) / row.top)
	local runs = one.driven or math.abs(speed) > 1
	local loop = MOTOR[one.id]
	if Published.Sounds[loop] then
		local motor = one.motor
		if runs and not motor then
			local stand, voice, wire, new = Instance.new("Attachment"), Instance.new("AudioEmitter"), Instance.new("Wire"), Instance.new("AudioPlayer")
			stand.Name, stand.Parent = "Motor", one.body
			voice:SetDistanceAttenuation({ [0] = 1, [34] = 0.75, [170] = 0 })
			voice.Parent = stand
			Art.hear(new, loop)
			wire.SourceInstance, wire.TargetInstance, wire.Parent = new, voice, new
			new.Looping, new.Volume, new.Parent = true, 0, stand
			new:Play()
			one.motor = new
			motor = new
		end
		if motor then
			motor.Volume = (if runs then row.loud * (0.6 + 0.4 * share) else 0) * Sfx.share() * Sfx.heard()
			motor.PlaybackSpeed = 0.8 + 0.7 * share
			if not runs then
				(motor.Parent :: Instance):Destroy()
				one.motor = nil
			end
		end
	elseif runs and now > one.soundAt then
		local rough = one.id == "Tractor" and ((one.model:GetAttribute("Fuel") or 99) :: number) < 8 -- it coughs before it stops
		one.soundAt = now + row.pulse * (if rough then 1.5 else 1.15 - 0.35 * share)
		Sfx.at(at, "CarPass", row.loud * (0.6 + 0.4 * share), 190, row.pitch * (0.78 + 0.4 * share))
	end
end

local function draw(one: One, now: number, dt: number)
	local row, pilot, before = one.row, one.pilot, one.shown
	local new: Pilot.Shown
	if pilot then
		local side, gas = wish()
		if one.id == "Bumper" and not one.model:GetAttribute("Power") then
			side, gas = 0, 0
		end
		local send = Pilot.step(pilot, now, dt, side, gas, function(way)
			return wall(one, way, dt)
		end)
		if send and steer then
			number = send
			steer:FireServer(side, gas, send)
		end
		local rig = pilot.rig
		local hall, out = one.model:GetAttribute("Hall") :: Vector3?, one.model:GetAttribute("HallOut") :: Vector3?
		if hall and out and Rides.kerb({ x = hall.X, z = hall.Z, outX = out.X, outZ = out.Z }, rig) then -- it stays on its metal floor, as on the server
			rig.speed *= 0.5
		end
		new = { x = rig.x, z = rig.z, yaw = rig.yaw, speed = rig.speed, wheel = rig.wheel, bend = rig.tyaw or 0 }
		if one.slip ~= pilot.slip then -- it has just been taken over, a little ahead of what was seen until now
			one.slip = pilot.slip
			if before then
				local slip = pilot.slip
				slip.x, slip.z, slip.yaw, slip.bend = before.x - new.x, before.z - new.z, Vehicles.fold(before.yaw - new.yaw), Vehicles.fold(before.bend - new.bend)
			end
		end
	else
		local said = Vehicles.look(one.film, workspace:GetServerTimeNow() - Vehicles.Late)
		if not said then
			return
		end
		new = { x = said.x, z = said.z, yaw = said.yaw, speed = said.speed, wheel = said.wheel, bend = said.bend }
	end
	local slip = one.slip
	if not pilot and left == one then -- the driver has just got off: what they saw was ahead of what everybody sees
		left = nil
		if before then
			slip = { x = before.x - new.x, z = before.z - new.z, yaw = Vehicles.fold(before.yaw - new.yaw), bend = Vehicles.fold(before.bend - new.bend) }
			one.slip = slip
		end
	end
	if slip.x ^ 2 + slip.z ^ 2 > Vehicles.Snap ^ 2 then
		slip.x, slip.z, slip.yaw, slip.bend = 0, 0, 0, 0
	end
	Pilot.ease(slip, dt)
	new.x, new.z, new.yaw, new.bend = new.x + slip.x, new.z + slip.z, new.yaw + slip.yaw, new.bend + slip.bend
	one.shown = new
	local turned = if before then Vehicles.fold(new.yaw - before.yaw) else 0
	local moved = if before then Vector2.new(new.x - before.x, new.z - before.z) else Vector2.zero
	local far = moved.X * math.sin(new.yaw) + moved.Y * math.cos(new.yaw)
	if math.abs(far) > 20 then
		far, turned = 0, 0
	end

	-- Where it lies
	local base = lay(one, one.ground, new.x, new.z, new.yaw, row.half, row.long, dt)
	local calm = Ui.calm()
	local push = if before then (new.speed - before.speed) / math.max(dt, 1 / 240) else 0
	one.push += (math.clamp(push, -60, 40) - one.push) * (1 - math.exp(-9 * dt))
	local steps = if one.ground.last then one.ground.rise else 0
	Vehicles.lean(one.sway, dt, one.push, turned / math.max(dt, 1 / 240) * new.speed, steps, calm)
	local sway = one.sway
	local shiver = if calm or not one.driven then 0 else math.sin(now * 24) * 0.012
	local body = base * CFrame.new(0, sway.up + shiver, 0) * CFrame.Angles(-sway.pitch, 0, sway.roll)
	local bed = body
	if one.bed then
		local rig = { x = new.x, z = new.z, yaw = new.yaw, tx = 0, tz = 0, tyaw = new.bend } :: any
		Tractor.hang(rig)
		bed = lay(one, one.under, rig.tx, rig.tz, rig.tyaw, Tractor.Half, Tractor.Bed, dt) * CFrame.new(0, sway.up * 0.6, 0)
		one.bed.CFrame = bed * CFrame.new(0, row.up, 0)
	end
	one.body.CFrame = body * CFrame.new(0, row.up, 0) * (if one.id == "Rover" then HALF else CFrame.identity)
	for _, piece in one.pieces do
		piece.part.CFrame = (if piece.bed then bed else body) * piece.at
	end
	local lock = Vehicles.lock(row, new.speed, new.wheel)
	for _, wheel in one.wheels do -- they stay on the ground while the body leans
		wheel.turned = (wheel.turned + Vehicles.roll(far, turned, wheel.at.X, wheel.round)) % (2 * math.pi)
		wheel.part.CFrame = base * CFrame.new(wheel.at) * CFrame.Angles(0, if wheel.steers then -lock else 0, 0) * wheel.face * CFrame.Angles(wheel.way * wheel.turned, 0, 0) * wheel.centre
	end
	for i, seat in one.seats do -- whoever sits there is welded to it and comes along
		local spot = if row.seats then row.seats[i] elseif one.id == "Tractor" then Tractor.Seats[i] else Moon.Seats[i]
		seat.CFrame = (if one.bed and i > 1 then bed else body) * CFrame.new(spot[1], spot[2], spot[3]) * HALF
	end

	-- The view turns with the seat, as in any car. Looking around stays free.
	local camera = workspace.CurrentCamera
	if aboard == one and camera and camera.CameraType ~= Enum.CameraType.Scriptable and not me:GetAttribute("InCinematic") then
		local eye = camera.CFrame
		if pilot and now - climbedAt < EYES then
			camera.CFrame = CFrame.lookAlong(eye.Position, (base.LookVector * -1 * Vector3.new(1, 0, 1)).Unit - Vector3.yAxis * 0.1)
		else
			local around = if one.bed and me:GetAttribute("Ride") == row.ride and before then Vehicles.fold(new.bend - before.bend) else turned
			camera.CFrame = CFrame.new(eye.Position) * CFrame.Angles(0, -around, 0) * eye.Rotation
		end
	end

	-- Sound and dust
	if now > one.askedAt then
		one.askedAt = now + 0.3
		local driven = false
		for _, player in Players:GetPlayers() do
			driven = driven or player:GetAttribute("Ride") == row.drive
		end
		one.driven = if one.id == "Bumper" then one.model:GetAttribute("Driver") ~= nil else driven
	end
	sounds(one, now, body.Position + Vector3.yAxis * 3, new.speed)
	if one.id ~= "Bumper" and math.abs(new.speed) > 3 and now > one.puffAt then
		one.puffAt = now + (if calm or not Obey.look().extras then 0.6 else 0.2)
		for _, side in { -0.75, 0.75 } do
			Fx.Step((base * CFrame.new(side * row.half, 0.3, -row.long * 0.7 * math.sign(new.speed))).Position, 0.2 + 0.25 * math.abs(new.speed) / row.top)
		end
	end
	if pilot and before and math.abs(before.speed) > 9 and math.abs(new.speed) < 1 then -- stopped by something, not by the brakes
		bump(one, math.sign(before.speed))
	end
	if aboard == one and pilot then
		local fuel = one.model:GetAttribute("Fuel") :: number?
		DriveView.Draw(new.speed, row.top, new.wheel, if fuel then fuel / Tractor.Fuel else nil)
	end
end

local function frame(dt: number)
	local now = os.clock()
	local was = aboard
	local drove = was ~= nil and was.pilot ~= nil
	board(now)
	if was and drove and not was.pilot then
		left = was
	end
	if aboard and aboard.pilot then
		touch.FilterDescendantsInstances = { workspace.Terrain, aboard.model, aboard.art, me.Character :: Instance }
	end
	for model, one in all do
		if model:IsDescendantOf(workspace) then
			draw(one, now, math.min(dt, 0.1))
		else
			drop(model)
		end
	end
end

local function keys()
	context = Instance.new("InputContext")
	context.Name, context.Priority, context.Sink, context.Enabled = "Driving", 1800, true, false
	local function action(name: string, list: { string | Enum.KeyCode }): InputAction
		local item = Instance.new("InputAction")
		item.Name, item.Type = name, Enum.InputActionType.Bool
		for _, key in list do
			Keys.attach(item, key)
		end
		item.Parent = context
		return item
	end
	gasKey, brakeKey = action("Gas", { Enum.KeyCode.ButtonR2 }), action("Brake", { Enum.KeyCode.ButtonL2 })
	action("Horn", { "KeyOther", "PadOther" }).Pressed:Connect(honk)
	local home = Instance.new("ScreenGui") -- what lies in PlayerGui itself is gone after the first knock-down
	home.Name, home.ResetOnSpawn, home.Parent = "DriveKeys", false, me:WaitForChild("PlayerGui")
	context.Parent = home
end

function VehicleController.Start()
	task.spawn(function()
		steer = ReplicatedStorage:WaitForChild("RunState"):WaitForChild("Steer") :: UnreliableRemoteEvent
	end)
	keys()
	DriveView.Start()
	DriveView.Horn, DriveView.Exit = honk, off
	UserInputService.JumpRequest:Connect(off) -- works on a keyboard, a controller and a phone
	CollectionService:GetInstanceAddedSignal("Vehicle"):Connect(meet)
	CollectionService:GetInstanceRemovedSignal("Vehicle"):Connect(drop)
	for _, model in CollectionService:GetTagged("Vehicle") do
		task.spawn(meet, model)
	end
	-- After the thumbs and keys of this frame, before the camera of this frame.
	RunService:BindToRenderStep("Vehicles", Enum.RenderPriority.Camera.Value - 5, frame)
end

return VehicleController
