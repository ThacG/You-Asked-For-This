--!strict
-- The swimming pool on your screen: you on a slide, in the waves, at a ladder and on the duck, and everything that moves there: the water,
-- the crests, the big wheel, the bell, the plug, the pump room's door, swim rings, wet footprints, steam and the diver's bubbles.
-- Your own body is moved here at once and with the same rules the server checks (shared/Pool), so a slow line does not matter. If the
-- server says no, you simply stand there. Jump holds on, gets on the duck and lets go again, on a keyboard, a controller and a phone alike.
-- Nobody else's body is moved here. Reduced effects: no crests, no swinging, fewer drops.
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Art = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Art"))
local Drift = require(Client:WaitForChild("Drift"))
local Fx = require(Client:WaitForChild("Fx"))
local Pool = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Pool"))
local Poses = require(Client:WaitForChild("Poses"))
local Props = require(Client:WaitForChild("Props"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Ui = require(Client:WaitForChild("Ui"))
local Sticker = require(script.Parent.Parent:WaitForChild("Sticker"))

local WATER, FOAM, WET, GOLD = Color3.fromHex("5CC6C8"), Color3.fromHex("E4FBF7"), Color3.fromHex("2F5F5C"), Color3.fromHex("FFCA38")
local AGAIN = 0.15 -- seconds without a jump until the next one counts as a new press
local OFTEN = 0.2 -- seconds between two wishes, a little longer than the server asks for
local ANSWER = 2 -- seconds to wait for the server before a guess is given up
local UP = 390 -- from here on along Z it is the floor upstairs
local FAR = 220 -- studs. Further away nothing is moved
local LIES = 1.7 -- the middle of a body that sits is this high over the slide
local STUCK = { "Hidden", "Swallowed", "Frozen", "Flight", "Whirled", "Detention", "Pawed", "Bubble", "Pillowed", "Turtle", "Sheltered" }

local function legs(hip: number, knee: number, arm: number, out: number, back: number): Poses.Pose
	return {
		Root = CFrame.Angles(back, 0, 0), Waist = CFrame.Angles(-back * 0.4, 0, 0), Neck = CFrame.Angles(-back * 0.5, 0, 0),
		LeftHip = CFrame.Angles(hip, 0, -0.06), RightHip = CFrame.Angles(hip, 0, 0.06), LeftKnee = CFrame.Angles(knee, 0, 0), RightKnee = CFrame.Angles(knee, 0, 0),
		LeftShoulder = CFrame.Angles(arm, 0, -out), RightShoulder = CFrame.Angles(arm, 0, out), LeftElbow = CFrame.Angles(0.2, 0, 0), RightElbow = CFrame.Angles(0.2, 0, 0),
		LeftAnkle = CFrame.identity, RightAnkle = CFrame.identity,
	}
end
local SLIDE = legs(1.25, -0.1, 2.5, 0.35, 0.3) -- feet first, arms up
local SIT = legs(1.5, -1.3, 0.5, 0.2, 0)
local HOLD = legs(0.5, -0.7, 1.5, -0.1, 0.25) -- both arms around the column, the legs float

type Mine = { kind: string, index: number, since: number, sure: boolean, far: number, fast: boolean, at: CFrame } -- what you do right now: "Slide", "Hold" or "Duck"
type Moving = { parts: { { part: BasePart, at: CFrame } }, at: CFrame, turn: number, home: Instance }

local me = Players.LocalPlayer
local PoolController = {}

local map: Instance?
local home: Instance?
local net: Pool.Net
local holds: { Pool.Point } = {}
local base = CFrame.identity
local remote: RemoteEvent?
local links: { RBXScriptConnection } = {}
local made: { Instance } = {}

local mine: Mine? = nil
local pressed, asked, slid = 0, 0, 0

local plates: { [Instance]: { part: BasePart, at: CFrame, layer: Texture? } } = {}
local moving: { [Instance]: Moving } = {}
local rings: { [Instance]: { part: BasePart, art: Props.Prop?, plain: Part?, at: Vector3 } } = {}
local divers: { [Instance]: { part: BasePart, words: TextLabel, gui: BillboardGui, bubble: number } } = {}
local leaves: { [Instance]: Moving } = {}
local prints: { [string]: BasePart } = {}
local grip: Attachment? -- your hand on the chain of the plug
local crests: { Part } = {}
local foams: { Part } = {} -- the foam on each of them
local plugs: { { part: BasePart, at: CFrame } } = {}
local door: { part: BasePart, at: CFrame, up: number }? = nil
local CLEAR = Color3.fromRGB(38, 140, 128)
local waves: { [string]: any }? = nil -- how the real water looked before
local heard: string? = nil
local drops: { [Player]: number } = {}
local splash, glint, flowed = 0, 0, 0 -- the next splash and the next glitter, and how far the pattern of the water has run

local function link(signal: RBXScriptSignal, act: (...any) -> ())
	table.insert(links, signal:Connect(act))
end

local function clock(): number
	return workspace:GetServerTimeNow()
end

local function world(x: number, y: number, z: number): Vector3
	return base:PointToWorldSpace(Vector3.new(-x, y, z))
end

local function raw(position: Vector3): (number, number, number)
	local at = base:PointToObjectSpace(position)
	return -at.X, at.Y, at.Z
end

local function facing(x: number, y: number, z: number, dx: number, dz: number): CFrame -- a body looks along -Z, and the map runs mirrored along X
	local at = world(x, y, z)
	return CFrame.lookAt(at, at + base:VectorToWorldSpace(Vector3.new(-dx, 0, dz)))
end

local function level(): number
	local out = home and home:GetAttribute("Plug") :: number?
	return Pool.level(if out then clock() - out else nil)
end

local function wave(): (string?, number)
	local opened = home and home:GetAttribute("Opened") :: number?
	local out = home and home:GetAttribute("Plug") :: number?
	if not opened then
		return nil, 0
	end
	local what, into = Pool.now(clock() - opened, if out then clock() - out else nil)
	return what, into
end

local function still(): boolean -- somebody has blown the whistle
	return ((home and home:GetAttribute("Whistle") or 0) :: number) > clock()
end

local function drifted(): number
	local duck = moving[CollectionService:GetTagged("PoolDuck")[1]]
	local item = duck and duck.home
	return if item then Pool.drifted((item:GetAttribute("Far") or 0) :: number, (item:GetAttribute("Since") or 0) :: number, item:GetAttribute("Drifts") == true, clock()) else 0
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

local function stuck(humanoid: Humanoid, root: BasePart): boolean
	for _, name in STUCK do
		if me:GetAttribute(name) ~= nil then
			return true
		end
	end
	return root.Anchored or ((me:GetAttribute("Pinned") or 0) :: number) > clock()
end

local function stand(way: Vector3?) -- on your own feet again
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

local function begin(kind: string, index: number, fast: boolean, at: CFrame)
	local _, humanoid = body()
	if not humanoid or not remote then
		return
	end
	asked = os.clock()
	mine = { kind = kind, index = index, since = os.clock(), sure = false, far = 0, fast = fast, at = at }
	humanoid.PlatformStand = true
	if kind == "Slide" then
		remote:FireServer("Slide", index, fast)
	elseif kind == "Hold" then
		remote:FireServer("Hold", index)
	else
		remote:FireServer("Duck")
	end
end

local function let(up: number)
	if mine then
		if remote then
			remote:FireServer("Off")
		end
		asked = os.clock()
		stand(Vector3.yAxis * up)
	end
end

-- Past the edge of a mouth, and down it goes. Whoever ran flies at the end.
local function edge(root: BasePart, x: number, y: number, z: number)
	if y < Pool.Slide.top - 3 or os.clock() < slid then
		return
	end
	for index, slide in net.slides do
		local along, aside = Pool.along(slide, x, z + 400)
		if along > 0.3 and along < 6 and aside < 3.3 then
			local way = base:VectorToObjectSpace(root.AssemblyLinearVelocity)
			local speed = -way.X * slide.mouth.dx + way.Z * slide.mouth.dz
			local fast = speed > Pool.Slide.run and me:GetAttribute("Gait") == "Sprint"
			begin("Slide", index, fast, root.CFrame)
			slid = os.clock() + Pool.whole(slide, fast) / Pool.Slide.speed + Pool.Slide.again
			Sfx.at(root.Position, "PassageWhoosh", 0.6, 90, 0.9)
			return
		end
	end
end

local function jump()
	local now = os.clock()
	local fresh = now - pressed > AGAIN -- holding the button asks again and again
	pressed = now
	if mine then
		if fresh and mine.kind ~= "Slide" and now - mine.since > 0.25 then
			let(32)
		end
		return
	end
	local root, humanoid = body()
	if not fresh or not root or not humanoid or not home or stuck(humanoid, root) or humanoid.SeatPart or now - asked < OFTEN then
		return
	end
	local x, y, z = raw(root.Position)
	if z > UP or y > 16 or y < -Pool.Basin.deep / 2 then
		return
	end
	local index = if wave() and y < 10 then Pool.hold(holds, x, z, Pool.Hold.reach) else nil
	if index then
		begin("Hold", index, false, root.CFrame)
		Sfx.at(root.Position, "LootThud", 0.3, 40, 1.4)
		return
	end
	local dx, dz = Pool.duck(net, drifted())
	if (x - dx) ^ 2 + (z - dz) ^ 2 < Pool.Duck.reach ^ 2 then
		local taken = {}
		for _, player in Players:GetPlayers() do
			taken[player:GetAttribute("Duck") or 0] = true
		end
		for seat = 1, Pool.Duck.seats do
			if not taken[seat] then
				begin("Duck", seat, false, root.CFrame)
				return
			end
		end
	end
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
	local one = mine
	if one and stuck(humanoid, root) then
		stand()
		return
	end
	local x, y, z = raw(root.Position)
	if not one then
		if humanoid.SeatPart or stuck(humanoid, root) then
			return
		end
		edge(root, x, y, z)
		if mine or z > UP or still() or wave() ~= "Run" then
			return
		end
		local low = y - humanoid.HipHeight - root.Size.Y / 2
		if low < Pool.surface(1) - 0.1 and y > -Pool.Basin.deep - 1 and Pool.depth(net, x, z) > 0 then
			local dx, dz = Pool.flow(net, x, z)
			Drift.push(root, base:VectorToWorldSpace(Vector3.new(-dx, 0, dz)) * Pool.Waves.push, dt)
		end
		return
	end

	-- Does the server see it the same way?
	local theirs: any
	if one.kind == "Hold" then
		theirs = me:GetAttribute("HandHold")
	else
		theirs = if me:GetAttribute("Ride") == one.kind then me:GetAttribute(one.kind) else nil
	end
	if theirs then
		one.sure = true
		if one.kind == "Duck" then
			one.index = theirs -- somebody else was quicker with the first seat
		elseif one.kind == "Slide" then
			one.fast = me:GetAttribute("SlideFast") == true
		end
	elseif one.sure or os.clock() - one.since > ANSWER then
		stand()
		return
	end

	if one.kind == "Slide" then
		local slide = net.slides[one.index]
		one.far += Pool.Slide.speed * math.min(dt, 0.1)
		local whole = Pool.whole(slide, one.fast)
		local sx, sz, sy, dx, dz = Pool.at(slide, math.min(one.far, whole), one.fast)
		local goal = facing(sx, sy + LIES, sz, dx, dz)
		local settle = math.min(1, (os.clock() - one.since) / 0.15)
		root.CFrame = root.CFrame:Lerp(goal, settle)
		local way = goal.LookVector * Pool.Slide.speed
		root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = way, Vector3.zero
		if one.far >= whole then
			local wet = Pool.water(net, sx, sz, level()) > 0
			stand(way * 0.25)
			root.CFrame = CFrame.lookAlong(world(sx, humanoid.HipHeight + root.Size.Y / 2 + 0.2, sz), goal.LookVector)
			if wet then
				Fx.Splash(world(sx, 0, sz))
				Sfx.at(root.Position, "ProblemSplash", 0.5, 90, 1.2)
			else
				Fx.Step(world(sx, 0.2, sz), 0.8)
				Sfx.at(root.Position, "LootThud", 0.5, 70)
			end
		end
	elseif one.kind == "Hold" then
		root.CFrame, root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = one.at, Vector3.zero, Vector3.zero
	else
		local sx, sy, sz, dx, dz = Pool.seat(net, drifted(), level(), one.index)
		local goal = facing(sx, sy + 1.3, sz, dx, dz)
		root.CFrame = root.CFrame:Lerp(goal, math.min(1, (os.clock() - one.since) / 0.3))
		root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
	end
end

-- Over the animation, for everybody.
local function pose()
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character then
			local kind = if player == me and mine then mine.kind elseif player:GetAttribute("HandHold") then "Hold" else player:GetAttribute("Ride")
			if kind == "Slide" or kind == "Duck" or kind == "Hold" then
				Poses.apply(character, if kind == "Slide" then SLIDE elseif kind == "Duck" then SIT else HOLD, 1)
			end
		end
	end
end

-- Water ---------------------------------------------------------------------------------------------------------------

local function plate(part: Instance)
	if not part:IsA("BasePart") or plates[part] then
		return
	end
	local layer = Instance.new("Texture")
	layer.Texture, layer.Face, layer.Transparency = Art.of("PlaceSurfaceTideWater.png"), Enum.NormalId.Top, 0.45
	layer.StudsPerTileU, layer.StudsPerTileV, layer.Parent = 18, 18, part
	table.insert(made, layer)
	plates[part] = { part = part, at = part.CFrame, layer = layer }
end

local function water(t: number, dt: number, eye: Vector3, calm: boolean)
	local full, what, into = level(), wave()
	local runs = what == "Run" and not still()
	local sunk = Pool.surface(full) + Pool.Top -- how much lower than usual
	flowed = if calm then flowed else (flowed + dt * (if runs then Pool.Waves.push else 0.6)) % 18
	local dry = -sunk > Pool.Canal.deep - 0.35
	for _, one in plates do
		local lift = if runs and not calm then math.sin(t * 5 + one.at.Position.X * 0.3 + one.at.Position.Z * 0.3) * 0.22 else 0
		one.part.Transparency = if dry then 1 else 0.45
		one.part.CFrame = one.at + Vector3.yAxis * (math.max(sunk, -Pool.Canal.deep) + lift)
		if one.layer then
			one.layer.Transparency = if dry then 1 else 0.45
			one.layer.OffsetStudsV = flowed
		end
	end
	-- The real water of the deep basin swells, and crests run over it to the shallow end.
	local real = workspace:FindFirstChildOfClass("Terrain")
	if real then
		if not waves then
			waves = { WaterWaveSize = real.WaterWaveSize, WaterWaveSpeed = real.WaterWaveSpeed, WaterColor = real.WaterColor, WaterTransparency = real.WaterTransparency, WaterReflectance = real.WaterReflectance }
			real.WaterColor, real.WaterTransparency, real.WaterReflectance = CLEAR, 0.85, 0.15 -- green and clear, one sees to the bottom
		end
		real.WaterWaveSize = if calm or still() then 0.02 elseif runs then 0.6 else 0.08
		real.WaterWaveSpeed = if runs then 30 else 6
	end
	local b = net.basin
	local long = b.d - 4
	for i, crest in crests do
		local way = (into * Pool.Waves.push + i * long / #crests) % long
		if not runs or calm or way > into * Pool.Waves.push then -- it has not come out of the machine yet
			crest.CFrame, foams[i].CFrame = CFrame.new(0, -500, 0), CFrame.new(0, -500, 0)
		else
			local swell = math.sin(way / long * math.pi)
			crest.Size = Vector3.new(b.w - 2, 0.6 + swell * 2.6, 7)
			crest.CFrame = base * CFrame.new(-b.x, -Pool.Top, b.z + b.d / 2 - 2 - way)
			foams[i].CFrame = base * CFrame.new(-b.x, -Pool.Top + 0.3 + swell * 1.3, b.z + b.d / 2 - 2 - way - 1.5) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, 0.12 * swell)
		end
	end
	if runs and t > splash then
		splash = t + (if calm then 1.2 else 0.35)
		for _, canal in net.canals do -- where it runs fast, near you
			local x, z = canal.a.x + canal.dx * (t * 15 % math.max(1, canal.long)), canal.a.z + canal.dz * (t * 15 % math.max(1, canal.long))
			local at = world(x, 0, z)
			if (at - eye).Magnitude < 70 then
				Fx.Splash(at)
			end
		end
	end
	-- What one hears of it
	local mark = if runs then "Run" elseif what == "Bell" then "Bell" else nil
	if mark ~= heard then
		heard = mark
		local at = world(b.x, 4, b.z + b.d / 2)
		if mark == "Bell" then
			for i = 0, 3 do
				task.delay(i * 0.9, function()
					if home then
						Sfx.at(at, "CallBell", 1, 320, 0.7)
					end
				end)
			end
		elseif mark == "Run" then
			Sfx.at(at, "MachineWake", 0.7, 200, 0.8)
			Sfx.at(at, "TideRush", 1, 280)
		end
	end
end

-- What moves ------------------------------------------------------------------------------------------------------------

local function gather(item: Instance): Moving
	local one: Moving = { parts = {}, at = (item:GetAttribute("At") or CFrame.identity) :: CFrame, turn = 0, home = item }
	for _, part in item:GetDescendants() do
		if part:IsA("BasePart") then
			table.insert(one.parts, { part = part, at = one.at:ToObjectSpace(part.CFrame) })
		end
	end
	return one
end

local function put(one: Moving, at: CFrame)
	for _, piece in one.parts do
		piece.part.CFrame = at * piece.at
	end
end

local function mover(item: Instance)
	if not moving[item] then
		moving[item] = gather(item)
	end
	if item:HasTag("PoolDuck") then
		link(item:GetAttributeChangedSignal("Squeak"), function()
			Sfx.at(moving[item].parts[1].part.Position, "RabbitSqueak", 0.9, 110, 0.7)
		end)
	end
end

local function machines(t: number, dt: number, eye: Vector3, calm: boolean)
	local what, into = wave()
	local pulls = (home and home:GetAttribute("Pulls") or 0) :: number
	local out = home and home:GetAttribute("Plug") ~= nil and level() < 0.3
	local low = level()
	for item, one in moving do
		if (one.at.Position - eye).Magnitude > FAR and not item:HasTag("PoolDuck") then
			continue
		end
		if item:HasTag("PoolWheel") then
			local want = if what == "Run" and not still() then 4 elseif what == "Bell" then 1.5 else 0.15
			one.turn += want * dt
			put(one, one.at * CFrame.Angles(one.turn, 0, 0))
		elseif item:HasTag("PoolBell") then
			local swing = if what == "Bell" then math.sin(into * 14) * (if calm then 0.15 else 0.55) else 0
			if swing ~= one.turn then
				one.turn = swing
				put(one, one.at * CFrame.Angles(0, 0, swing))
			end
		elseif item:HasTag("PoolChain") then
			local goal = if out then 5 else pulls * 2.5
			one.turn += (goal - one.turn) * math.min(1, dt * 6)
			put(one, one.at * CFrame.new(0, one.turn, 0) * CFrame.Angles(if pulls > 0 and not calm then math.sin(t * 20) * 0.03 else 0, 0, 0))
			for _, plug in plugs do
				plug.part.CFrame = plug.at + Vector3.new(0, one.turn, one.turn * 0.6)
			end
		elseif item:HasTag("PoolDuck") then
			local x, z, dx, dz = Pool.duck(net, drifted())
			local at = CFrame.new(-x, Pool.lies(net, x, z, low, Pool.Duck.sinks), z) * CFrame.Angles(0, math.atan2(-dx, dz), 0)
			if not calm and low > 0.5 then
				at *= CFrame.Angles(math.sin(t * 1.1) * 0.04, 0, math.sin(t * 1.5) * 0.05)
			end
			put(one, base * at)
		end
	end
	local shut = door
	if shut then
		local goal = if shut.part:GetAttribute("Open") then (shut.part:GetAttribute("Lift") or 8) :: number else 0
		if math.abs(goal - shut.up) > 0.01 then
			shut.up += math.clamp(goal - shut.up, -5 * dt, 8 * dt)
			shut.part.CFrame = shut.at + Vector3.yAxis * shut.up
		end
	end
	for item, leaf in leaves do -- the locker that the key fits
		local goal = if item.Parent and item.Parent:GetAttribute("Unlocked") then -1.9 else 0
		if math.abs(goal - leaf.turn) > 0.01 then
			leaf.turn += (goal - leaf.turn) * math.min(1, dt * 7)
			put(leaf, leaf.at * CFrame.Angles(0, leaf.turn, 0))
		end
		local key = item.Parent and item.Parent:GetAttribute("Key") :: Vector3?
		if key and t > glint then
			glint = t + 1.1
			Fx.Sparkle(key)
		end
	end
end

local function gate(part: Instance)
	if part:IsA("BasePart") and not door then
		door = { part = part, at = part.CFrame, up = 0 }
		link(part:GetAttributeChangedSignal("Open"), function()
			Sfx.at(part.Position, "StoneGateOpen", 0.8, 130, if part:GetAttribute("Open") then 1.1 else 0.9)
		end)
	end
end

local function ring(part: Instance)
	if not part:IsA("BasePart") or rings[part] then
		return
	end
	local one: any = { part = part, at = part.Position }
	if Props.has("SwimRing") then
		one.art = Props.make("SwimRing", part.Size.X / 5, part.Color)
	else
		one.plain = Props.plain(Vector3.new(1.2, part.Size.X, part.Size.Z), part.Color, Enum.PartType.Cylinder)
	end
	rings[part] = one
end

local function float(t: number, dt: number, calm: boolean)
	for _, one in rings do
		one.at = one.at:Lerp(one.part.Position, math.min(1, dt * 10)) -- the server moves them in steps
		local at = CFrame.new(one.at) * CFrame.Angles(if calm then 0 else math.sin(t * 1.3) * 0.06, 0, if calm then 0 else math.cos(t * 1.1) * 0.06)
		if one.art then
			Props.put(one.art, at * CFrame.new(0, -0.7 * one.art.scale, 0)) -- its foot is its middle
		elseif one.plain then
			one.plain.CFrame = at * CFrame.Angles(0, 0, math.pi / 2)
		end
	end
end

-- Wet feet, steam, the diver ------------------------------------------------------------------------------------------------

local function print_(folder: Instance, name: string)
	local at, part = folder:GetAttribute(name), prints[name]
	if typeof(at) ~= "Vector3" then
		if part then
			part:Destroy()
			prints[name] = nil
		end
		return
	end
	if not part then
		part = Props.plain(Vector3.new(0.05, 1.5, 1), WET, Enum.PartType.Cylinder)
		part.Transparency, part.Reflectance = 0.45, 0.15
		prints[name] = part
	end
	(part :: BasePart).CFrame = CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2)
end

local function drip(t: number, eye: Vector3, calm: boolean)
	for _, player in Players:GetPlayers() do
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if player:GetAttribute("Wet") and root and root:IsA("BasePart") and t > (drops[player] or 0) and (root.Position - eye).Magnitude < 60 then
			drops[player] = t + (if calm then 1.6 else 0.6)
			Props.burst(root.Position - Vector3.yAxis * 1.5, WATER, 1, 0.8)
		end
	end
end

local function steam()
	local root = body()
	local at, until_ = home and home:GetAttribute("SteamAt") :: Vector3?, (home and home:GetAttribute("Steam") or 0) :: number
	local inside = root ~= nil and at ~= nil and until_ > clock() and ((root.Position - at) * Vector3.new(1, 0.5, 1)).Magnitude < Pool.Sauna.cloud
	if (me:GetAttribute("InSteam") == true) ~= inside then
		me:SetAttribute("InSteam", if inside then true else nil) -- only on this screen, for MoodController
	end
end

local function hiss()
	local at = home and home:GetAttribute("SteamAt") :: Vector3?
	if not at or ((home :: Instance):GetAttribute("Steam") or 0) :: number <= clock() then
		return
	end
	Sfx.at(at, "FuseHiss", 0.9, 90, 0.7)
	local cloud = Props.plain(Vector3.new(Pool.Sauna.cloud * 1.4, 1, Pool.Sauna.cloud * 1.4), FOAM)
	cloud.Transparency, cloud.CFrame = 1, CFrame.new(at)
	Fx.Mist(cloud)
	table.insert(made, cloud)
	task.delay(Pool.Sauna.steam, function()
		cloud:Destroy()
	end)
end

local function diver(part: Instance)
	if not part:IsA("BasePart") or divers[part] then
		return
	end
	local gui = Instance.new("BillboardGui")
	gui.Size, gui.StudsOffset, gui.MaxDistance, gui.LightInfluence, gui.Enabled = UDim2.fromOffset(220, 48), Vector3.new(0, 4.5, 0), 40, 0, false
	local words = Ui.make("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromHex("FFF6E0"), TextColor3 = Color3.fromHex("192438"), TextWrapped = true, TextScaled = true, Text = "", FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold) }, gui) :: TextLabel
	Ui.make("UICorner", { CornerRadius = UDim.new(0, 10) }, words)
	Ui.make("UITextSizeConstraint", { MaxTextSize = math.floor(20 * Ui.text()) }, words)
	Ui.make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, words)
	Sticker.bubble(words)
	gui.Adornee, gui.Parent = part, part
	table.insert(made, gui)
	divers[part] = { part = part, words = words, gui = gui, bubble = 0 }
	link(part:GetAttributeChangedSignal("Held"), function()
		local held = part:GetAttribute("Held") :: number?
		gui.Enabled = held ~= nil and not part:GetAttribute("Done")
		words.Text = `Hold your breath: {math.max(0, ((part:GetAttribute("Needs") or 10) :: number) - (held or 0))}`
	end)
	link(part:GetAttributeChangedSignal("Done"), function()
		gui.Enabled = false
		Props.burst(part.Position + Vector3.yAxis * 2, GOLD, if Ui.calm() then 4 else 10, 3)
		Sfx.at(part.Position, "SurpriseChime", 0.8, 80)
	end)
end

local function bubbles(t: number, eye: Vector3, calm: boolean)
	for _, one in divers do
		if t > one.bubble and (one.part.Position - eye).Magnitude < 60 then
			one.bubble = t + (if calm then 4 else 1.8)
			Props.burst(one.part.Position + Vector3.yAxis * 2.4, FOAM, 2, 0.5)
		end
	end
end

-- -----------------------------------------------------------------------------------------------------------------------

local WHAT = {
	PoolWater = plate, PoolWheel = mover, PoolBell = mover, PoolChain = mover, PoolDuck = mover, PoolDoor = gate, PoolRing = ring, PoolDiver = diver,
	PoolLeaf = function(item: Instance)
		leaves[item] = leaves[item] or gather(item)
	end,
} :: { [string]: (Instance) -> () }

local function drop(item: Instance) -- it streams out, or it is over
	local one = rings[item]
	if one then
		if one.art then
			Props.drop(one.art)
		elseif one.plain then
			one.plain:Destroy()
		end
	end
	rings[item], plates[item], moving[item], divers[item], leaves[item] = nil, nil, nil, nil, nil
	if door and door.part == item then
		door = nil
	end
end

local function ungrip()
	if grip then
		grip:Destroy()
		grip = nil
	end
end

local function leave()
	ungrip()
	stand()
	for _, one in links do
		one:Disconnect()
	end
	for item in table.clone(rings) do
		drop(item)
	end
	for _, list in { made, prints, crests } :: { any } do
		for _, item in list do
			item:Destroy()
		end
	end
	local real = workspace:FindFirstChildOfClass("Terrain")
	if real and waves then
		for name, was in waves do
			(real :: any)[name] = was
		end
	end
	for _, list in { links, made, prints, crests, foams, plates, moving, divers, leaves, plugs, drops, holds } :: { any } do
		table.clear(list)
	end
	door, waves, heard, map, home, remote = nil, nil, nil, nil, nil, nil
	pressed, asked, slid, splash, glint = 0, 0, 0, 0, 0
	me:SetAttribute("InSteam", nil)
end

local function enter(new: Instance)
	if new.Name ~= "ContractMap" or new == map then
		return
	end
	leave()
	task.wait(1) -- its parts arrive after it
	if new.Parent ~= workspace or new:GetAttribute("Place") ~= "Pool" or map == new then
		return
	end
	map = new
	local middle: Instance?
	while new.Parent == workspace and map == new and not middle do -- the server writes its sums down when it takes the map over
		for _, item in CollectionService:GetTagged("PoolNet") do
			if item:IsDescendantOf(new) then
				middle = item
			end
		end
		if not middle then
			task.wait(0.5)
		end
	end
	local lines = middle and middle:WaitForChild("Net", 20)
	local spots = middle and middle:WaitForChild("Holds", 20)
	if not middle or not lines or not spots or map ~= new or new.Parent ~= workspace then
		return
	end
	net, holds = HttpService:JSONDecode((lines :: StringValue).Value), HttpService:JSONDecode((spots :: StringValue).Value)
	base = middle:GetAttribute("Base") :: CFrame
	remote = (ReplicatedStorage:WaitForChild("RunState") :: Instance):WaitForChild("Pool") :: RemoteEvent
	home = middle
	for _, item in middle:GetDescendants() do
		if item.Name == "BathPlug" and item:IsA("BasePart") then
			table.insert(plugs, { part = item, at = item.CFrame })
		end
	end
	for tag, act in WHAT do
		for _, item in CollectionService:GetTagged(tag) do
			if item:IsDescendantOf(new) then
				act(item)
			end
		end
		link(CollectionService:GetInstanceAddedSignal(tag), act) -- what streams in later
		link(CollectionService:GetInstanceRemovedSignal(tag), drop)
	end
	for _ = 1, 3 do
		local crest = Props.plain(Vector3.new(net.basin.w - 2, 1, 3), FOAM)
		crest.Transparency, crest.CFrame, crest.Color = 0.25, CFrame.new(0, -500, 0), WATER
		local round = Instance.new("SpecialMesh") -- a long flat swell instead of a beam
		round.MeshType, round.Parent = Enum.MeshType.Cylinder, crest
		table.insert(crests, crest)
		local foam = Props.plain(Vector3.new(7, 0.05, net.basin.w - 2), FOAM)
		foam.Transparency, foam.CFrame = 1, CFrame.new(0, -500, 0)
		local layer = Instance.new("Texture")
		layer.Texture, layer.Face, layer.StudsPerTileU, layer.StudsPerTileV, layer.Parent = Art.of("FxFoam.png"), Enum.NormalId.Top, 7, 24, foam
		table.insert(made, foam)
		table.insert(foams, foam)
	end
	local marks = middle:FindFirstChild("PoolPrints")
	if marks then
		for name in marks:GetAttributes() do
			print_(marks, name)
		end
		link(marks.AttributeChanged, function(name)
			print_(marks, name)
		end)
	end
	link(middle:GetAttributeChangedSignal("Steam"), hiss)
	link(middle:GetAttributeChangedSignal("Whistle"), function()
		Sfx.at(middle:GetAttribute("WhistleAt") :: Vector3, "TeacherWhistle", 1, 300)
	end)
	link(middle:GetAttributeChangedSignal("Plug"), function()
		if middle:GetAttribute("Plug") then
			Sfx.at(world(net.plug.x, -8, net.plug.z), "ToiletFlush", 1, 260, 0.6)
		end
	end)
	link(me:GetAttributeChangedSignal("Cough"), function()
		if me:GetAttribute("Cough") then
			Sfx.play("GuestCough", 0.7)
		end
	end)
	link((remote :: RemoteEvent).OnClientEvent, function(what, kind)
		if what == "No" and mine and mine.kind == kind and not mine.sure then
			stand()
		end
	end)
	link(UserInputService.JumpRequest, jump)
	-- Whoever pulls at the plug holds on to its chain. Otherwise the water lifts one out of reach before it is out.
	link(ProximityPromptService.PromptButtonHoldBegan, function(prompt)
		local root = me.Character and me.Character.PrimaryPart
		if prompt.Name == "Plug" and root and not grip then
			grip = Instance.new("Attachment")
			local pull = Instance.new("AlignPosition")
			local aside = (root.Position - world(net.plug.x, 0, net.plug.z)) * Vector3.new(1, 0, 1)
			pull.Mode, pull.Attachment0, pull.MaxForce, pull.Responsiveness = Enum.PositionAlignmentMode.OneAttachment, grip, 1e5, 12
			pull.Position = world(net.plug.x, 3.2 - Pool.Basin.deep, net.plug.z) + (if aside.Magnitude > 0.5 then aside.Unit else Vector3.xAxis) * 4
			pull.Parent, (grip :: Attachment).Parent = grip, root
		end
	end)
	link(ProximityPromptService.PromptButtonHoldEnded, function(prompt)
		if prompt.Name == "Plug" then
			ungrip()
		end
	end)
	link(RunService.PreSimulation, move)
	link(RunService.Stepped, pose)
	link(me.CharacterAdded, function()
		mine = nil
	end)
	link(RunService.PreRender, function(dt)
		local t, eye, calm = os.clock(), workspace.CurrentCamera.CFrame.Position, Ui.calm()
		water(t, dt, eye, calm)
		machines(t, dt, eye, calm)
		float(t, dt, calm)
		drip(t, eye, calm)
		bubbles(t, eye, calm)
		steam()
	end)
end

function PoolController.Start()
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

return PoolController
