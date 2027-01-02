--!strict
-- The cruise ship on your screen: the floor that pushes you when the ship leans, you on the chandelier, and everything that moves there: the
-- arrows in the floor, the trembling jelly, the chandelier, the safe, the domes, the water in the hold, the night sea around the open deck,
-- broken portholes, the tray, the wheel, the pumps and the band. Your own body is moved here at once, with the rules the server checks
-- (shared/Cruise). Jump takes hold of the chandelier and lets go again, on a keyboard, a controller and a phone alike. Everything else is a
-- prompt. Reduced effects: no tilting camera, no trembling, fewer drops.
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Art = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Art"))
local Cruise = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Cruise"))
local Drift = require(Client:WaitForChild("Drift"))
local Fx = require(Client:WaitForChild("Fx"))
local Obey = require(Client:WaitForChild("Obey"))
local Poses = require(Client:WaitForChild("Poses"))
local Props = require(Client:WaitForChild("Props"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Ui = require(Client:WaitForChild("Ui"))

local SOUNDS = {
	Warn = "ShipWarn", Glasses = "ShipGlasses", Lean = "ShipLean", Roll = "ShipSafeRoll", Stop = "ShipSafeStop", Click = "ShipSafeOpen", Horn = "ShipHorn",
	Dome = "ShipDome", Glass = "ShipPorthole", Spray = "ShipSpray", Lift = "LiftBell", Wheel = "ShipWheel", Grab = "LootThud", Swing = "ShipChandelier",
	Pump = "ShipPump", Dry = "ShipDry", Band = "ShipEncore", Door = "ShipGuest",
}
local WATER, SEA, FOAM, GOLD, BRASS, STEEL = Color3.fromHex("4E8C8A"), Color3.fromHex("101C34"), Color3.fromHex("DDF3F2"), Color3.fromHex("FFCA38"), Color3.fromHex("C99B3A"), Color3.fromHex("DDE3E8")
local AGAIN, OFTEN, ANSWER = 0.15, 0.2, 2 -- as on the slides of the pool
local FAR = 160 -- studs. Further away nothing is moved
local OPEN = 15 -- studs over the floor of the capsule: from here on one sees the sea
local STUCK = { "Hidden", "Swallowed", "Frozen", "Flight", "Whirled", "Detention", "Pawed", "Bubble", "Pillowed", "Turtle", "Sheltered" }

type Mine = { seat: number, since: number, sure: boolean }
type Moving = { part: BasePart, at: CFrame, turn: number, arm: CFrame? } -- arm: from where a model turns, its anchor, to the middle of its part

local me = Players.LocalPlayer
local CruiseController = {}

local map: Instance?
local home: Instance?
local net: Cruise.Net
local base = CFrame.identity
local remote: RemoteEvent?
local links: { RBXScriptConnection } = {}
local made: { Instance } = {}
local mine: Mine? = nil
local pressed, asked = 0, 0
local phase: string? = nil

type Jet = { part: BasePart, beams: { Beam } } -- the sea that comes in through a broken porthole

local arrows: { [Instance]: { at: Vector3, bars: { { part: BasePart, x: number, z: number } } } } = {}
local jellies: { [Instance]: Moving } = {}
local domes: { [Instance]: { model: Model, parts: { Moving }, up: number } } = {}
local holes: { [Instance]: { part: BasePart, open: boolean, drops: number, jet: Jet? } } = {}
local machines: { [BasePart]: Moving } = {}
local light: { home: Instance, hang: CFrame, parts: { Moving } }? = nil
local safe: { model: Model, pivot: CFrame, parts: { Moving }, rolls: boolean, door: number }? = nil
local TRAY = 0.75 -- how big the dome is that somebody carries
local trays: { [Player]: BasePart } = {}
local water: BasePart?
local sea: BasePart?
local layer: Texture?
local notes, flowed = 0, 0

local function link(signal: RBXScriptSignal, act: (...any) -> ())
	table.insert(links, signal:Connect(act))
end

local function clock(): number
	return workspace:GetServerTimeNow()
end

local function since(): number
	local opened = home and home:GetAttribute("Opened") :: number?
	return if opened then clock() - opened else -1
end

local function side(round: number): number
	return (home and home:GetAttribute(`S{round}`) or 1) :: number
end

-- Of the whole ship, before it is turned into the world. x, z: on the ground plan.
local function world(x: number, y: number, z: number): Vector3
	return base:PointToWorldSpace(Vector3.new(-x, y, z))
end

-- The storey somebody is on, where that is on the map, and how high above its floor.
local function where(position: Vector3): (number, number, number)
	local at = base:PointToObjectSpace(position)
	local x, y, z = -at.X, at.Y, at.Z
	if net.lower and y < -1.5 then
		return x, y + Cruise.Lift, z + net.lower * Cruise.Deck
	elseif net.upper and y > Cruise.Lift - 1.5 and not (math.abs(x - net.hall.x) < Cruise.Hall / 2 - Cruise.Ring and math.abs(z - net.hall.z) < Cruise.Hall / 2 - Cruise.Ring) then
		return x, y - Cruise.Lift, z + net.upper * Cruise.Deck
	end
	return x, y, z
end

-- Your own body -------------------------------------------------------------------------------------------------------

local function body(): (BasePart?, Humanoid?)
	local character = me.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then
		return root, humanoid
	end
	return nil, nil
end

local function stuck(root: BasePart): boolean
	for _, name in STUCK do
		if me:GetAttribute(name) ~= nil then
			return true
		end
	end
	return root.Anchored or ((me:GetAttribute("Pinned") or 0) :: number) > clock()
end

local function swing(t: number): number
	return Cruise.swing(t, side(math.max(1, math.floor(t / Cruise.Swell.every))))
end

local function seat(t: number, number: number): Vector3
	local across, along, high = Cruise.seat(swing(t), number)
	return world(net.hall.x + across, high, net.hall.z + along)
end

local function stand(way: Vector3?)
	if not mine then
		return
	end
	mine = nil
	local root, humanoid = body()
	if root and humanoid then
		humanoid.PlatformStand = false
		humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
		root.AssemblyLinearVelocity = way or Vector3.zero
	end
end

local function jump()
	local now = os.clock()
	local fresh = now - pressed > AGAIN -- holding the button asks again and again
	pressed = now
	local one, line = mine, remote
	if not fresh or not home or not line then
		return
	end
	if one then
		if now - one.since > 0.25 then -- off it goes, with all the speed of the swing
			local t = since()
			local way = (swing(t + 0.05) - swing(t - 0.05)) * 10
			line:FireServer("Off")
			asked = now
			stand(base:VectorToWorldSpace(Vector3.new(-math.clamp(way, -Cruise.Light.hurl, Cruise.Light.hurl) * 1.3, 0, 0)) + Vector3.yAxis * 32)
		end
		return
	end
	local root, humanoid = body()
	if not root or not humanoid or stuck(root) or humanoid.SeatPart or now - asked < OFTEN or me:GetAttribute("Tray") or me:GetAttribute("Ride") or not light or light.home:GetAttribute("Falls") then
		return
	end
	local taken, best, near = {}, nil :: number?, Cruise.Light.reach
	for _, player in Players:GetPlayers() do
		taken[player:GetAttribute("Lamp") or 0] = true
	end
	for number = 1, Cruise.Light.seats do
		local far = (seat(since(), number) - root.Position).Magnitude
		if not taken[number] and far < near then
			best, near = number, far
		end
	end
	if best then
		asked = now
		mine = { seat = best, since = now, sure = false }
		humanoid.PlatformStand = true
		line:FireServer("Lamp")
		Sfx.at(root.Position, SOUNDS.Grab, 0.4, 50, 1.3)
	end
end

-- How fast the floor pushes at a place, across the ship and along it.
local function pushed(x: number, z: number, t: number): (number, number)
	local what, _, round = Cruise.now(t)
	local sneaks = me:GetAttribute("Gait") == "Sneak" or me:GetAttribute("LootAnchor") -- an anchor in your arms
	if what == "Lean" then
		local row = safe
		local track = net.safe
		if row and track and row.rolls then -- out of the way of two tons of steel
			local middle = where(row.pivot.Position)
			if math.abs(x - middle) < Cruise.Safe.w / 2 + 2 and math.abs(z - track.z) < Cruise.Safe.d / 2 + 2 then
				return 0, if z >= track.z then 16 else -16
			end
		end
		local way = side(round)
		if not sneaks and Cruise.free(net, x, z) and Cruise.free(net, x + way, z) and not Cruise.hold(net.holds, x, z, Cruise.Swell.hold) then
			return way * Cruise.Swell.speed * Cruise.lean(t), 0
		end
		return 0, 0
	end
	if not sneaks then
		for i, one in net.portholes do -- wet tiles in front of an open window
			local out = (x - one.x) ^ 2 + (z - one.z) ^ 2
			if out < Cruise.Spray.reach ^ 2 then
				for _, hole in holes do
					if hole.open and hole.part.Parent and hole.part.Parent:GetAttribute("Index") == i then
						return -math.sin(one.turn) * Cruise.Spray.push, math.cos(one.turn) * Cruise.Spray.push
					end
				end
			end
		end
	end
	return 0, 0
end

-- Before physics: whatever carries you right now.
local function move(dt: number)
	if not home then
		return
	end
	local root, humanoid = body()
	if not root or not humanoid then
		mine = nil
		return
	end
	local one, t = mine, since()
	if one then
		local theirs = me:GetAttribute("Lamp") :: number?
		if stuck(root) or not light or light.home:GetAttribute("Falls") then
			stand()
			return
		elseif theirs then
			one.sure, one.seat = true, theirs -- somebody else was quicker with the first seat
		elseif one.sure or os.clock() - one.since > ANSWER then
			stand()
			return
		end
		local goal = CFrame.new(seat(t, one.seat) + Vector3.yAxis * (humanoid.HipHeight + root.Size.Y / 2)) * root.CFrame.Rotation
		root.CFrame = root.CFrame:Lerp(goal, math.min(1, (os.clock() - one.since) / 0.3))
		root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
		return
	end
	if humanoid.SeatPart or stuck(root) or me:GetAttribute("Ride") then
		return
	end
	local x, y, z = where(root.Position)
	if y - humanoid.HipHeight - root.Size.Y / 2 > 4 then
		return -- on a table, on the stairs or in the air
	end
	local dx, dz = pushed(x, z, t)
	if dx ~= 0 or dz ~= 0 then
		Drift.push(root, base:VectorToWorldSpace(Vector3.new(-dx, 0, dz)), dt)
	end
end

-- Over the animation, for everybody.
local function pose()
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character and ((player == me and mine ~= nil) or player:GetAttribute("Lamp")) then
			Poses.apply(character, Poses.Hang, 1)
		end
	end
end

-- The ship --------------------------------------------------------------------------------------------------------------

local function gather(item: Instance, from: CFrame): { Moving }
	local list: { Moving } = {}
	for _, part in item:GetDescendants() do
		if part:IsA("BasePart") then
			table.insert(list, { part = part, at = from:ToObjectSpace(part.CFrame), turn = 0 })
		end
	end
	return list
end

-- What one hears when the ship begins to lean, and when it is over.
local function mood(t: number, eye: Vector3)
	local what, _, round = Cruise.now(t)
	if what == phase then
		return
	end
	phase = what
	local hall = world(net.hall.x, 20, net.hall.z)
	if what == "Warn" then
		Sfx.at(hall, SOUNDS.Warn, 0.8, 500)
		task.delay(0.6, function()
			if home then
				Sfx.at(eye, SOUNDS.Glasses, 0.4, 60)
			end
		end)
	elseif what == "Lean" then
		Sfx.at(eye + base:VectorToWorldSpace(Vector3.new(-side(round) * 10, 0, 0)), SOUNDS.Lean, 1, 200)
		Sfx.at(hall, SOUNDS.Swing, 0.7, 160)
	end
end

-- Arrows that run to the lower side, in every large room.
local function arrow(item: Instance)
	if not item:IsA("BasePart") or arrows[item] then
		return
	end
	local one = { at = item.Position, bars = {} :: { { part: BasePart, x: number, z: number } } }
	for i = -1, 1 do
		for _, half in { -1, 1 } do
			local bar = Props.plain(Vector3.new(0.45, 0.1, 1.9), GOLD)
			bar.Transparency = 1
			table.insert(one.bars, { part = bar, x = i * 1.8, z = half })
			table.insert(made, bar)
		end
	end
	arrows[item] = one
end

local function pointing(t: number, eye: Vector3, calm: boolean)
	local what, into, round = Cruise.now(t)
	local way = side(round)
	for _, one in arrows do
		local near = what ~= nil and (one.at - eye).Magnitude < FAR
		for k, bar in one.bars do
			if not near then
				bar.part.Transparency = 1
				continue
			end
			local lit = calm or math.floor(into * 5) % 3 == (if way > 0 then (k - 1) // 2 else 2 - (k - 1) // 2)
			bar.part.Transparency = if lit then 0 else 0.6
			bar.part.Material = if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
			bar.part.CFrame = CFrame.new(one.at + Vector3.yAxis * 0.1) * base.Rotation * CFrame.new(-bar.x, 0, bar.z * 0.62) * CFrame.Angles(0, way * bar.z * 0.72, 0)
		end
	end
end

-- A part that turns around the anchor of its model and not around its own middle. at: where that anchor is.
local function hinged(part: BasePart): Moving
	local centre = part:GetAttribute("Centre")
	local arm = if typeof(centre) == "Vector3" then CFrame.new(centre) else CFrame.identity
	return { part = part, at = part.CFrame * arm:Inverse(), turn = 0, arm = arm }
end

local function broken(part: BasePart): boolean -- then it flies about with the rest of its piece
	return part.Parent == nil or part.Parent:GetAttribute("Broken") ~= nil
end

local function jelly(item: Instance)
	if item:IsA("BasePart") then
		jellies[item] = jellies[item] or hinged(item)
	end
end

local function wobble(t: number, eye: Vector3, calm: boolean)
	local what = Cruise.now(t)
	for _, one in jellies do
		local shakes = what ~= nil and not calm and (one.at.Position - eye).Magnitude < 90
		if (shakes or one.turn ~= 0) and not broken(one.part) then
			one.turn = if shakes then 1 else 0
			local much = if not shakes then 0 elseif what == "Warn" then 0.07 else 0.16
			one.part.CFrame = one.at * CFrame.Angles(math.sin(t * 23) * much, 0, math.cos(t * 19) * much) * (one.arm or CFrame.identity)
		end
	end
end

local function chandelier(item: Instance)
	local hang = item:GetAttribute("Hangs")
	if typeof(hang) == "CFrame" and not item:GetAttribute("Falls") then
		light = { home = item, hang = hang, parts = gather(item, hang) }
	end
end

local function swinging(t: number)
	local one = light
	if not one or one.home:GetAttribute("Falls") then -- SightsController lets it fall
		return
	end
	local off = swing(t)
	local long = Cruise.Tall - Cruise.Light.floor
	local way = base.RightVector * -1 -- to the side that counts up on the map
	local at = CFrame.new(one.hang.Position) * CFrame.fromAxisAngle(way:Cross(Vector3.yAxis), math.asin(math.clamp(off / long, -0.95, 0.95))) * one.hang.Rotation
	for _, piece in one.parts do
		piece.part.CFrame = at * piece.at
	end
end

local function strongbox(model: Instance)
	if model:IsA("Model") and model.PrimaryPart and not safe then
		local pivot = model:GetPivot()
		safe = { model = model, pivot = pivot, parts = gather(model, pivot), rolls = false, door = 0 }
		link(model:GetAttributeChangedSignal("Open"), function()
			Sfx.at(model:GetPivot().Position, SOUNDS.Click, 1, 120)
			Fx.Sparkle(model:GetPivot().Position)
		end)
	end
end

-- It is at its goal already for the server, and takes its time here.
local function rolling(dt: number)
	local one, track = safe, net.safe
	if not one or not track or not one.model.Parent then
		return
	end
	local from, to, began = one.model:GetAttribute("From") :: number?, one.model:GetAttribute("To") :: number?, one.model:GetAttribute("Rolls") :: number?
	local rolls = false
	if from and to and began then
		local at = Cruise.roll(from, math.sign(to - from), math.max(0, clock() - began), track.run)
		rolls = at ~= to
		if rolls or one.rolls then
			one.pivot = CFrame.new(world(track.x + at, 0, track.z)) * CFrame.new(0, one.pivot.Position.Y - world(0, 0, 0).Y, 0) * one.pivot.Rotation
			for _, piece in one.parts do
				piece.part.CFrame = one.pivot * piece.at
			end
		end
		if rolls ~= one.rolls then
			Sfx.at(one.pivot.Position, if rolls then SOUNDS.Roll else SOUNDS.Stop, 0.9, 150)
			if not rolls then
				Fx.Step(one.pivot.Position - Vector3.yAxis * 4, 1)
			end
		end
	end
	one.rolls = rolls
	if one.model:GetAttribute("Open") and one.door < 1 then
		one.door = math.min(1, one.door + dt * 1.4)
		for _, piece in one.parts do
			if piece.part.Name == "SafeDoor" then
				local centre = piece.part:GetAttribute("Centre")
				local arm = if typeof(centre) == "Vector3" then CFrame.new(centre) else CFrame.identity
				piece.part.CFrame = one.pivot * piece.at * arm:Inverse() * CFrame.Angles(0, -1.9 * one.door, 0) * arm
			end
		end
	end
end

local function dome(model: Instance)
	if not model:IsA("Model") or domes[model] then
		return
	end
	local parts: { Moving } = {}
	local pivot = model:GetPivot()
	for _, one in gather(model, pivot) do
		if one.part.Name == "DomeLid" or (one.part.Name == "Core" and one.part.Transparency < 1) then
			one.at = one.part.CFrame
			table.insert(parts, one)
		end
	end
	domes[model] = { model = model, parts = parts, up = 0 } -- whoever comes later sees it lift at once
	link(model:GetAttributeChangedSignal("Lifted"), function()
		if model:GetAttribute("Lifted") then
			Sfx.at(pivot.Position, SOUNDS.Dome, 0.6, 60)
			Props.burst(pivot.Position + Vector3.yAxis * 2, FOAM, if Ui.calm() then 2 else 6, 1.5)
		end
	end)
end

local function lifting(dt: number)
	for model, one in domes do
		if model:GetAttribute("Gone") then
			for _, piece in one.parts do
				piece.part.Transparency = 1
			end
			domes[model] = nil
			continue
		end
		local goal = if model:GetAttribute("Lifted") then 1 else 0
		if one.up ~= goal then
			one.up += math.clamp(goal - one.up, -dt * 3, dt * 3)
			for _, piece in one.parts do
				piece.part.CFrame = piece.at * CFrame.new(0, one.up * 2.2, -one.up * 1.2) * CFrame.Angles(-one.up * 0.9, 0, 0)
			end
		end
	end
end

local function porthole(model: Instance)
	local part = if model:IsA("Model") then model.PrimaryPart else nil
	if not part or holes[model] then
		return
	end
	local one: { part: BasePart, open: boolean, drops: number, jet: Jet? } = { part = part, open = part:GetAttribute("Broken") ~= nil, drops = 0 }
	holes[model] = one
	local function glass()
		for _, item in if one.open and home then home:GetDescendants() else {} do
			if item:IsA("BasePart") and (item.Name == "PortholeGlass" or item.Name == "Glass") and (item.Position - part.Position).Magnitude < 4 then
				item.Transparency = 1
			end
		end
	end
	glass()
	link(part:GetAttributeChangedSignal("Broken"), function()
		one.open = part:GetAttribute("Broken") ~= nil
		glass()
		Sfx.at(part.Position, SOUNDS.Glass, 0.9, 130)
		Props.burst(part.Position, FOAM, if Ui.calm() then 5 else 14, 4)
	end)
end

-- It falls in an arc onto the tiles, with foam where it lands. Two layers of the drawn water, the bright one in front and faster.
local JET = { { wide = 4.4, long = 7, speed = 1.5, tone = "5FB9CC", clear = 0.05 }, { wide = 3, long = 5, speed = 2.1, tone = "DDF8FC", clear = 0.1 } }

local function gush(hole: BasePart): Jet
	local into = -hole.CFrame.LookVector
	local window = hole.Position + Vector3.yAxis * 0.6 + into * 0.5
	local lands = Vector3.new(window.X, hole.Position.Y - 5.2, window.Z) + into * 7.5
	local part = Props.plain(Vector3.new(2.6, 0.4, 2.6), FOAM)
	part.Transparency, part.CFrame = 1, CFrame.new(lands)
	local beams = {}
	for i, look in JET do
		local from, to, beam = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Beam")
		from.Parent, to.Parent = part, part
		from.WorldCFrame = CFrame.fromMatrix(window, into, Vector3.yAxis)
		to.WorldCFrame = CFrame.fromMatrix(lands, -Vector3.yAxis, into)
		beam.Attachment0, beam.Attachment1, beam.CurveSize0, beam.CurveSize1, beam.FaceCamera, beam.Segments = from, to, 4.6, 3.4, true, 16
		beam.Width0, beam.Width1 = look.wide * 0.62, look.wide
		beam.Texture, beam.TextureMode, beam.TextureLength, beam.TextureSpeed = Art.of("FxHugePour.png"), Enum.TextureMode.Wrap, look.long, if Ui.calm() then look.speed / 3 else look.speed
		beam.Color, beam.LightInfluence, beam.LightEmission, beam.ZOffset = ColorSequence.new(Color3.fromHex(look.tone)), 0.25, 0, i * 0.1
		beam.Transparency = NumberSequence.new(look.clear, look.clear + 0.1)
		beam.Parent = part
		beams[i] = beam
	end
	local less = Obey.look().particles * (if Ui.calm() then 0.4 else 1)
	for _, foam in { true, false } do
		local bit = Instance.new("ParticleEmitter")
		bit.Texture, bit.Rate, bit.EmissionDirection = Art.of(if foam then "FxHugeDust.png" else "FxHugeDrop.png"), (if foam then 12 else 9) * less, Enum.NormalId.Top
		bit.Speed, bit.SpreadAngle = if foam then NumberRange.new(2, 5) else NumberRange.new(8, 14), if foam then Vector2.new(75, 75) else Vector2.new(50, 50)
		bit.Acceleration, bit.Lifetime = Vector3.yAxis * (if foam then -8 else -42), if foam then NumberRange.new(0.5, 0.8) else NumberRange.new(0.35, 0.6)
		bit.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(0.3, if foam then 1.7 else 0.45), NumberSequenceKeypoint.new(1, 0) })
		bit.Color, bit.LightInfluence = if foam then ColorSequence.new(Color3.fromHex("D8F6FB")) else bit.Color, 0.25
		if foam then
			bit.FlipbookLayout, bit.FlipbookMode = Enum.ParticleFlipbookLayout.Grid4x4, Enum.ParticleFlipbookMode.OneShot
		end
		bit.Parent = part
	end
	return { part = part, beams = beams }
end

local function stop(one: { jet: Jet? })
	local jet = one.jet
	if jet then
		jet.part:Destroy()
		one.jet = nil
	end
end

local function spraying(t: number, eye: Vector3, calm: boolean)
	for _, one in holes do
		local near = one.open and (one.part.Position - eye).Magnitude < 90
		if near and not one.jet then
			one.jet = gush(one.part)
		elseif one.jet and not near then
			stop(one)
		end
		for i, beam in if one.jet and not calm then one.jet.beams else {} do -- the sea comes in waves, not as from a tap
			local wide = JET[i].wide * (1 + 0.22 * math.sin(t * 5.1 + one.part.Position.X) + 0.1 * math.sin(t * 13))
			beam.Width0, beam.Width1 = wide * 0.62, wide
		end
		if one.open and t > one.drops and (one.part.Position - eye).Magnitude < 70 then
			one.drops = t + (if calm then 2.5 else 0.9)
			Sfx.at(one.part.Position, SOUNDS.Spray, 0.3, 45)
		end
	end
end

-- The sea, and the water in the hold --------------------------------------------------------------------------------------

local function sheet(size: Vector3, color: Color3): (BasePart, Texture)
	local part = Props.plain(size, color)
	part.Transparency, part.CFrame = 1, CFrame.new(0, -500, 0)
	local look = Instance.new("Texture")
	look.Texture, look.Face, look.Transparency = Art.of("PlaceSurfaceTideWater.png"), Enum.NormalId.Top, 1
	look.StudsPerTileU, look.StudsPerTileV, look.Parent = 24, 24, part
	table.insert(made, part)
	return part, look
end

local function wet(t: number, dt: number, eye: Vector3, calm: boolean)
	local pumped = home and home:GetAttribute("Pumped") :: number?
	local deep = if net.lower then Cruise.water(t, if pumped then clock() - pumped else nil) else 0
	local part, look = water, layer
	local high = (base:PointToObjectSpace(eye)).Y
	if part and look then
		local shows = deep > 0.02 and high < 1
		part.Transparency, look.Transparency = if shows then 0.4 else 1, if shows then 0.55 else 1
		flowed = if calm then flowed else (flowed + dt * 0.8) % 24
		look.OffsetStudsV = flowed
		if shows then
			part.CFrame = base * CFrame.new(0, -Cruise.Lift - 0.1 + deep - 0.5 + (if calm then 0 else math.sin(t * 1.1) * 0.05), 180)
		end
	end
	local out = high > OPEN and not (math.abs(-base:PointToObjectSpace(eye).X - net.hall.x) < Cruise.Hall / 2 and math.abs(base:PointToObjectSpace(eye).Z - net.hall.z) < Cruise.Hall / 2)
	if (me:GetAttribute("OnDeck") == true) ~= out then
		me:SetAttribute("OnDeck", if out then true else nil) -- only on this screen, for MoodController
	end
	if sea then -- under the floors of the ship, so it is only there while one looks from the open deck
		sea.Transparency = if out then 0 else 1
		sea.CFrame = if out then base * CFrame.new(0, -3 + (if calm then 0 else math.sin(t * 0.5) * 0.6), 180) else CFrame.new(0, -500, 0)
	end
end

-- Things in hands and on hinges ----------------------------------------------------------------------------------------------

local function carried()
	for _, player in Players:GetPlayers() do
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local part = trays[player]
		if player:GetAttribute("Tray") and root and root:IsA("BasePart") then
			if not part then
				part = Props.plain(Vector3.new(0.3, 2.8, 2.8), STEEL, Enum.PartType.Cylinder)
				trays[player] = part
				if Props.has("SilverDome") then -- the breakfast under its dome
					part.Transparency = 1
					for name, high in { SilverDome = 0, DomeLid = 0.4 } do
						for _, piece in Props.make(name, TRAY, STEEL).pieces do
							piece.part:SetAttribute("At", CFrame.new(0, high * TRAY, 0) * piece.at)
							piece.part.Parent = part
						end
					end
				end
			end
			local held = root.CFrame * CFrame.new(0, -1.1, -2)
			part.CFrame = held * CFrame.Angles(0, 0, math.pi / 2)
			for _, piece in part:GetChildren() do
				if piece:IsA("BasePart") then
					piece.CFrame = held * (piece:GetAttribute("At") :: CFrame)
				end
			end
		elseif part then
			part:Destroy()
			trays[player] = nil
		end
	end
	for player, part in trays do
		if player.Parent == nil then
			part:Destroy()
			trays[player] = nil
		end
	end
end

local NAMES = { ShipWheel = true, ShipLever = true, PumpHandle = true, EnginePiston = true, EngineCrank = true, StageDrums = true, StageSax = true, StageBass = true, CabinLeaf = true } :: { [string]: boolean }
local function machine(item: Instance) -- pieces of the finished models that move
	if item:IsA("BasePart") and NAMES[item.Name] and not machines[item] then
		machines[item] = hinged(item)
	end
end

local function working(t: number, dt: number, eye: Vector3, calm: boolean)
	local wheel, stage, guest, pumps = 0, nil :: Instance?, nil :: Instance?, {}
	for _, item in CollectionService:GetTagged("ShipWheelUse") do
		wheel = (item:GetAttribute("Turned") or 0) :: number
	end
	for _, item in CollectionService:GetTagged("ShipStage") do
		stage = item
	end
	for _, item in CollectionService:GetTagged("ShipGuestDoor") do
		guest = item
	end
	for _, item in CollectionService:GetTagged("ShipPumpUse") do
		if item:IsA("BasePart") and item:GetAttribute("Pumps") then
			table.insert(pumps, item.Position)
		end
	end
	local plays = stage and stage:GetAttribute("Band") and not calm
	for part, one in machines do
		if broken(part) or not part.Anchored then
			machines[part] = nil
			continue
		elseif (one.at.Position - eye).Magnitude > FAR then
			continue
		end
		local name, way = part.Name, CFrame.identity
		if name == "ShipWheel" then
			one.turn += (wheel * 3 - one.turn) * math.min(1, dt * 3)
			way = CFrame.Angles(0, 0, one.turn)
		elseif name == "ShipLever" then -- a new order for the engine with every turn of the wheel, and it hums a little
			one.turn += (math.sin(wheel * 2.1) * 0.45 - one.turn) * math.min(1, dt * 4)
			way = CFrame.new(0, 1, 0) * CFrame.Angles(one.turn + (if calm then 0 else math.sin(t * 31) * 0.012), 0, 0) * CFrame.new(0, -1, 0)
		elseif name == "PumpHandle" then
			local busy = false
			for _, at in pumps do
				busy = busy or (at - one.at.Position).Magnitude < 8
			end
			way = CFrame.Angles(0, 0, if busy then math.sin(t * 7) * 0.3 else 0)
		elseif name == "EnginePiston" then
			way = CFrame.new(0, math.sin(t * 2.4 + one.at.Position.X + one.at.Position.Z) * 1.2, 0)
		elseif name == "EngineCrank" then
			way = CFrame.Angles(0, 0, t * 2.4 % (math.pi * 2))
		elseif name == "CabinLeaf" then
			local opens = guest and guest:IsA("Model") and guest.PrimaryPart and guest.PrimaryPart:GetAttribute("Opens") and part:IsDescendantOf(guest)
			one.turn += ((if opens then 1 else 0) - one.turn) * math.min(1, dt * 4)
			way = CFrame.Angles(0, -1.2 * one.turn, 0)
		else -- the instruments play by themselves
			way = CFrame.new(0, if plays then math.abs(math.sin(t * 5 + #name)) * 0.25 else 0, 0)
		end
		part.CFrame = one.at * way * (one.arm or CFrame.identity)
	end
	if stage and stage:IsA("BasePart") and stage:GetAttribute("Band") and t > notes and (stage.Position - eye).Magnitude < 90 then
		local loud = ((stage:GetAttribute("Encore") or 0) :: number) > clock()
		notes = t + (if loud then 1.2 else 3)
		Props.burst(stage.Position + Vector3.yAxis * 3, if loud then GOLD else BRASS, if calm then 1 elseif loud then 6 else 2, 4)
	end
end

-- The camera tips a little with the ship. Never with reduced effects.
local function tilt()
	local camera = workspace.CurrentCamera
	if not home or not camera or camera.CameraType == Enum.CameraType.Scriptable or Ui.calm() then -- in a film nobody sets the camera back, the tilt would add up
		return
	end
	local t = since()
	local lean = Cruise.lean(t)
	if lean == 0 or me:GetAttribute("InCinematic") or base:PointToObjectSpace(camera.CFrame.Position).Z < 0 then
		return
	end
	local _, _, round = Cruise.now(t)
	local way = base:VectorToWorldSpace(Vector3.new(-side(round), 0, 0))
	camera.CFrame *= CFrame.Angles(0, 0, math.rad(Cruise.Swell.tilt) * lean * way:Dot(camera.CFrame.RightVector))
end

-- -----------------------------------------------------------------------------------------------------------------------

local WHAT = {
	SwellPlate = arrow, ShipJelly = jelly, ShipChandelier = chandelier, ShipSafe = strongbox, ShipDome = dome, ShipPorthole = porthole,
	ShipGuestDoor = function(model: Instance)
		local part = if model:IsA("Model") then model.PrimaryPart else nil
		if not part then
			return
		end
		if part:GetAttribute("Guest") then -- light under his door
			local glow = Props.plain(Vector3.new(6, 0.25, 0.4), GOLD)
			glow.Material, glow.CFrame = Enum.Material.Neon, part.CFrame * CFrame.new(0, -part.Size.Y / 2 + 0.2, 0.8)
			table.insert(made, glow)
		end
		link(part:GetAttributeChangedSignal("Opens"), function()
			Sfx.at(part.Position, SOUNDS.Door, 0.9, 80)
			Props.burst(part.Position, GOLD, if Ui.calm() then 4 else 10, 3)
		end)
	end,
	ShipWheelUse = function(item: Instance)
		link(item:GetAttributeChangedSignal("Turned"), function()
			Sfx.at((item :: BasePart).Position, SOUNDS.Wheel, 0.8, 90)
		end)
	end,
	ShipStage = function(item: Instance)
		link(item:GetAttributeChangedSignal("Encore"), function()
			Sfx.at((item :: BasePart).Position, SOUNDS.Band, 1, 220)
		end)
	end,
	ShipPumpUse = function(item: Instance)
		link(item:GetAttributeChangedSignal("Pumps"), function()
			if item:GetAttribute("Pumps") then
				Sfx.at((item :: BasePart).Position, SOUNDS.Pump, 0.8, 80)
			end
		end)
	end,
} :: { [string]: (Instance) -> () }

local function drop(item: Instance) -- it streams out, or it is over
	local one = arrows[item]
	if one then
		for _, bar in one.bars do
			bar.part:Destroy()
		end
	end
	if holes[item] then
		stop(holes[item])
	end
	arrows[item], jellies[item], domes[item], holes[item] = nil, nil, nil, nil
	if light and light.home == item then
		light = nil
	end
	if safe and safe.model == item then
		safe = nil
	end
end

local function leave()
	stand()
	for _, one in links do
		one:Disconnect()
	end
	RunService:UnbindFromRenderStep("ShipLean")
	for _, one in holes do
		stop(one)
	end
	for _, list in { made, trays } :: { any } do
		for _, item in list do
			item:Destroy()
		end
	end
	for _, list in { links, made, trays, arrows, jellies, domes, holes, machines } :: { any } do
		table.clear(list)
	end
	light, safe, water, sea, layer, phase, map, home, remote = nil, nil, nil, nil, nil, nil, nil, nil, nil
	pressed, asked, notes = 0, 0, 0
	me:SetAttribute("OnDeck", nil)
end

local function enter(new: Instance)
	if new.Name ~= "ContractMap" or new == map then
		return
	end
	leave()
	task.wait(1) -- its parts arrive after it
	if new.Parent ~= workspace or new:GetAttribute("Place") ~= "Cruise" or map == new then
		return
	end
	map = new
	local middle: Instance?
	while new.Parent == workspace and map == new and not middle do -- the server writes its sums down when it takes the map over
		for _, item in CollectionService:GetTagged("ShipNet") do
			if item:IsDescendantOf(new) then
				middle = item
			end
		end
		if not middle then
			task.wait(0.5)
		end
	end
	local lines = middle and middle:WaitForChild("Net", 20)
	if not middle or not lines or map ~= new or new.Parent ~= workspace then
		return
	end
	net = HttpService:JSONDecode((lines :: StringValue).Value)
	base = middle:GetAttribute("Base") :: CFrame
	remote = (ReplicatedStorage:WaitForChild("RunState") :: Instance):WaitForChild("Cruise") :: RemoteEvent
	home = middle
	for tag, act in WHAT do
		for _, item in CollectionService:GetTagged(tag) do
			if item:IsDescendantOf(new) then
				act(item)
			end
		end
		link(CollectionService:GetInstanceAddedSignal(tag), act) -- what streams in later
		link(CollectionService:GetInstanceRemovedSignal(tag), drop)
	end
	for _, item in new:GetDescendants() do
		machine(item)
	end
	link(new.DescendantAdded, machine)
	water, layer = sheet(Vector3.new(360, 1, 360), WATER)
	sea = sheet(Vector3.new(900, 1, 900), SEA) -- the water beside the ship. Farther out it is painted, see vfx/ShipSky
	if sea then
		sea.Reflectance = 0.06
	end
	link(middle:GetAttributeChangedSignal("Horn"), function()
		for _, item in CollectionService:GetTagged("ShipHorn") do
			Sfx.at((item :: BasePart).Position, SOUNDS.Horn, 1, 900)
		end
	end)
	link(middle:GetAttributeChangedSignal("Pumped"), function()
		if middle:GetAttribute("Pumped") then
			Sfx.at(world(net.hall.x, -Cruise.Lift, net.hall.z), SOUNDS.Dry, 1, 300)
		end
	end)
	link(middle:GetAttributeChangedSignal("Waiter"), function()
		for _, item in CollectionService:GetTagged("ShipWaiter") do
			Sfx.at((item :: BasePart).Position, SOUNDS.Lift, 0.6, 70)
		end
	end)
	link((remote :: RemoteEvent).OnClientEvent, function(what)
		if what == "No" and mine and not mine.sure then
			stand()
		end
	end)
	link(UserInputService.JumpRequest, jump)
	link(RunService.PreSimulation, move)
	link(RunService.Stepped, pose)
	link(me.CharacterAdded, function()
		mine = nil
	end)
	RunService:BindToRenderStep("ShipLean", Enum.RenderPriority.Camera.Value + 2, tilt)
	link(RunService.PreRender, function(dt)
		local t, eye, calm = since(), workspace.CurrentCamera.CFrame.Position, Ui.calm()
		mood(t, eye)
		pointing(t, eye, calm)
		wobble(t, eye, calm)
		swinging(t)
		rolling(dt)
		lifting(dt)
		spraying(t, eye, calm)
		wet(t, dt, eye, calm)
		carried()
		working(t, dt, eye, calm)
	end)
end

function CruiseController.Start()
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

return CruiseController
