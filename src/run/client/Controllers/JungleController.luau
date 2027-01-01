--!strict
-- The jungle on your screen: you on a vine, every vine as it hangs or swings, plants, parrots, the stone, bridges and the waterfall.
-- Your own swing is worked out here, at once and with the same rules the server checks (shared/Jungle), so a slow line does not matter.
-- Jump takes a vine and jump lets go, on a keyboard, a controller and a phone alike. If the server says no, you simply fall.
-- Nobody else's body is moved here. Reduced effects: nothing sways, no leaves, no dust from afar.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Art = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Art"))
local Furniture = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Furniture"))
local Fx = require(Client:WaitForChild("Fx"))
local Jungle = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Jungle"))
local Poses = require(Client:WaitForChild("Poses"))
local Props = require(Client:WaitForChild("Props"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Ui = require(Client:WaitForChild("Ui"))

local FAR, CLOSE = 260, 130 -- studs. no vine moves further away than the first, and no plant or bird than the second
local LEAF, GLOW, DUST = Color3.fromHex("4E8A3C"), Color3.fromHex("9BE26A"), Color3.fromHex("B9A57E")
local BIRDS = 4 -- in a flock
local COLORS = { Color3.fromHex("E5483B"), Color3.fromHex("2F8FE0"), Color3.fromHex("F2C230"), Color3.fromHex("3FB55A") }
local BELOW = 1.7 -- the middle of the body hangs this far under the hands
local JAW = CFrame.new(0, Jungle.Hinge.y - 1, Jungle.Hinge.z) -- from the hook of a plant, which is one stud over its foot
local AGAIN = 0.15 -- seconds without a jump until the next one counts as a new press

local HANG = { -- both arms up, legs together and a little behind
	Root = CFrame.identity, Waist = CFrame.Angles(0.08, 0, 0), Neck = CFrame.Angles(0.2, 0, 0),
	LeftHip = CFrame.Angles(-0.25, 0, 0.04), RightHip = CFrame.Angles(0.15, 0, -0.04), LeftKnee = CFrame.Angles(-0.7, 0, 0), RightKnee = CFrame.Angles(-0.4, 0, 0),
	LeftShoulder = CFrame.Angles(2.95, 0, 0.12), RightShoulder = CFrame.Angles(3.05, 0, -0.12), LeftElbow = CFrame.Angles(0.15, 0, 0), RightElbow = CFrame.Angles(0.1, 0, 0),
	LeftAnkle = CFrame.Angles(-0.4, 0, 0), RightAnkle = CFrame.Angles(-0.4, 0, 0),
} :: Poses.Pose

type Swing = Jungle.Swing
type Rope = { hook: BasePart, vine: Jungle.Vine, art: Props.Prop?, line: Part?, bright: boolean, phase: number, hidden: boolean }
type Jaw = { part: BasePart, at: CFrame, top: boolean }
type Plant = { hook: BasePart, jaws: { Jaw }, state: string, since: number, angle: number }
type Flock = { hook: BasePart, birds: { { body: Props.Prop, wings: { Props.Prop }, at: Vector3, turn: number, phase: number } }, up: number?, hidden: boolean }
type Limb = { joint: CFrame, at: CFrame } -- a wing or an arm of a find, and where it sits on its shoulder
type Stone = { part: BasePart, home: CFrame, parts: { { part: BasePart, at: CFrame } }, dust: number, began: boolean, over: boolean }

local me = Players.LocalPlayer
local JungleController = {}

local map: Instance?
local links: { RBXScriptConnection } = {}
local made: { Instance } = {}
local ropes: { [Instance]: Rope } = {}
local plants: { [Instance]: Plant } = {}
local flocks: { [Instance]: Flock } = {}
local flows: { { layer: Texture, speed: number, side: boolean } } = {}
local stone: Stone?
local limbs: { [BasePart]: Limb } = {}
local waited, chatter = 0, -99 -- how long somebody has kept the sloth company, 0 to 1, and when the parrot last said something
local remote: RemoteEvent?

-- Your own swing. flies: what you have left of it after letting go.
local mine: { rope: Rope, swing: Swing, since: number, sure: boolean }? = nil
local flies: { way: Vector3, since: number }? = nil
local pressed, asked = 0, 0

local params = RaycastParams.new()
params.FilterType, params.RespectCanCollide = Enum.RaycastFilterType.Exclude, true

local function body(): (BasePart?, Humanoid?)
	local character = me.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then
		return root, humanoid
	end
	return nil, nil
end

local function link(signal: RBXScriptSignal, act: (...any) -> ())
	table.insert(links, signal:Connect(act))
end

-- Swinging ----------------------------------------------------------------------------------------------------------

local function stand() -- on your own feet again
	local was = mine or flies
	mine, flies = nil, nil
	local _, humanoid = body()
	if was and humanoid then
		humanoid.PlatformStand = false
		humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
	end
end

local function free(rope: Rope): boolean
	return not rope.hook:GetAttribute("Gone") and rope.hook:GetAttribute("Rider") == nil
end

-- The best vine in reach, for the way somebody runs or looks.
local function reachable(root: BasePart): Rope?
	local list, vines = {}, {}
	for _, rope in ropes do
		if free(rope) then
			table.insert(list, rope)
			table.insert(vines, rope.vine)
		end
	end
	local way = root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
	if way.Magnitude < 3 then
		way = workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)
	end
	way = if way.Magnitude > 0.01 then way.Unit else Vector3.zAxis
	local index = Jungle.pick(vines, root.Position.X, root.Position.Y, root.Position.Z, way.X, way.Z)
	return if index then list[index] else nil
end

local function stuck(humanoid: Humanoid, root: BasePart): boolean
	return root.Anchored or humanoid.SeatPart ~= nil or me:GetAttribute("Hidden") ~= nil or me:GetAttribute("Swallowed") ~= nil or me:GetAttribute("Frozen") ~= nil or ((me:GetAttribute("Pinned") or 0) :: number) > workspace:GetServerTimeNow()
end

local function take()
	local root, humanoid = body()
	if not root or not humanoid or not remote or stuck(humanoid, root) or os.clock() - asked < Jungle.Often + 0.05 then
		return
	end
	local rope = reachable(root)
	if not rope then
		return
	end
	asked = os.clock()
	remote:FireServer("Grab", rope.hook:GetAttribute("Index"))
	if me:GetAttribute("Carrying") then
		return -- the server says why not
	end
	local look, way = workspace.CurrentCamera.CFrame.LookVector, if flies then flies.way else root.AssemblyLinearVelocity
	flies = nil
	mine = { rope = rope, swing = Jungle.grab(rope.vine, root.Position.X, root.Position.Z, way.X, way.Z, look.X, look.Z), since = os.clock(), sure = false }
	humanoid.PlatformStand = true
	Sfx.at(root.Position, "NetThrow", 0.5, 60, 0.9)
end

local function let(hop: boolean)
	local one = mine
	if not one then
		return
	end
	mine = nil
	if remote then
		remote:FireServer("Drop")
	end
	local _, _, _, vx, vy, vz = Jungle.at(one.rope.vine, one.swing)
	flies = { way = Vector3.new(vx, vy + (if hop then Jungle.Hop else 0), vz), since = os.clock() }
	if hop then
		Sfx.play("PassageWhoosh", 0.35, 1.25)
	end
end

local function jump()
	local now = os.clock()
	local fresh = now - pressed > AGAIN -- holding the button asks again and again
	pressed = now
	if mine then
		if fresh and now - mine.since > 0.2 then
			let(true)
		end
	else
		take()
	end
end

-- Is something solid in the way?
local function blocked(root: BasePart, step: Vector3): RaycastResult?
	if step.Magnitude < 0.01 then
		return nil
	end
	params.FilterDescendantsInstances = { root.Parent :: Instance }
	return workspace:Blockcast(CFrame.new(root.Position), Vector3.new(1.6, 2.6, 1.6), step, params)
end

local function face(root: BasePart, at: Vector3, way: Vector3): CFrame
	local flat = way * Vector3.new(1, 0, 1)
	return CFrame.lookAlong(at, if flat.Magnitude > 2 then flat.Unit else root.CFrame.LookVector * Vector3.new(1, 0, 1))
end

-- Before physics. On the vine you are where the rope lets you be, and in the air you keep what you had.
local function move(dt: number)
	if not mine and not flies then
		return
	end
	local root, humanoid = body()
	if not root or not humanoid or root.Anchored then
		stand()
		return
	end
	local one = mine
	if one then
		local index = one.rope.hook:GetAttribute("Index")
		if me:GetAttribute("Vine") == index then
			one.sure = true
		elseif one.sure or os.clock() - one.since > 2 then -- the server has let go: tired arms, full hands, or the tree is gone
			let(false)
			return
		end
		local s = one.swing
		local push = humanoid.MoveDirection:Dot(Vector3.new(s.dx, 0, s.dz))
		Jungle.swing(s, push, dt)
		local x, y, z, vx, vy, vz = Jungle.at(one.rope.vine, s)
		local goal, way = Vector3.new(x, y - BELOW, z), Vector3.new(vx, vy, vz)
		local settle = math.min(1, (os.clock() - one.since) / 0.15) -- the hands reach for it, instead of a jolt
		local at = root.Position:Lerp(goal, settle)
		if blocked(root, at - root.Position) then -- a trunk: bounce off, a little slower
			local before = s.a
			s.w = -s.w * 0.6
			s.a = before + math.sign(s.w) * 0.02
			if math.abs(s.w) * Jungle.Hang > 8 then
				Sfx.at(root.Position, "LootThud", 0.4, 60)
			end
			at = root.Position
		end
		root.CFrame = face(root, at, if s.w >= 0 then way else -way) -- nobody turns round for the way back
		root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = way, Vector3.zero
		return
	end
	local flight = flies :: any
	flight.way -= Vector3.yAxis * Jungle.Drop * math.min(dt, 0.1)
	local hit = blocked(root, flight.way * math.min(dt, 0.1) * 1.5)
	params.FilterDescendantsInstances = { root.Parent :: Instance }
	local under = workspace:Raycast(root.Position, Vector3.yAxis * -(humanoid.HipHeight + root.Size.Y / 2 + 0.6 - math.min(0, flight.way.Y) * dt), params)
	if (under and flight.way.Y <= 0) or os.clock() - flight.since > Jungle.Flight then
		local way = flight.way
		stand()
		root.AssemblyLinearVelocity = Vector3.new(way.X, math.max(way.Y, -20), way.Z) * 0.6
		Fx.Step(root.Position - Vector3.yAxis * 2.8, 0.7)
		Sfx.at(root.Position, "LootThud", 0.5, 70)
		return
	elseif hit then -- into something: down along it
		flight.way = Vector3.new(0, math.min(0, flight.way.Y), 0)
	end
	root.CFrame = face(root, root.Position, flight.way)
	root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = flight.way, Vector3.zero
end

-- Over the animation, for everybody on a vine.
local function pose()
	for _, rope in ropes do
		local id = rope.hook:GetAttribute("Rider")
		local who = if mine and mine.rope == rope then me elseif id then Players:GetPlayerByUserId(id :: number) else nil
		if who and who.Character then
			Poses.apply(who.Character, HANG, 1)
		end
	end
	if flies and me.Character then
		Poses.apply(me.Character, Poses.Hero, math.clamp((os.clock() - flies.since) * 6, 0, 1), HANG)
	end
end

-- Vines -------------------------------------------------------------------------------------------------------------

local function vine(hook: Instance)
	if not hook:IsA("BasePart") or ropes[hook] then
		return
	end
	local at = hook.Position
	local rope: Rope = { hook = hook, vine = { x = at.X, y = at.Y, z = at.Z, high = hook:GetAttribute("High") == true }, bright = false, phase = at.X * 0.7 + at.Z, hidden = false }
	if Props.has("Vine") then
		rope.art = Props.make("Vine", 1, LEAF)
	else
		local line = Props.plain(Vector3.new(0.5, Jungle.Rope, 0.5), LEAF)
		line.Material, rope.line = Enum.Material.Grass, line
	end
	ropes[hook] = rope
	link(hook:GetAttributeChangedSignal("Gone"), function()
		if mine and mine.rope == rope then
			let(false)
		end
	end)
end

local function hang(t: number)
	local eye, calm = workspace.CurrentCamera.CFrame.Position, Ui.calm()
	local root = body()
	local best = if root and not mine and not me:GetAttribute("Carrying") then reachable(root) else nil
	for _, rope in ropes do
		local top = rope.hook.Position
		local hide = rope.hook:GetAttribute("Gone") == true or (top - eye).Magnitude > FAR
		if hide and rope.hidden then
			continue
		end
		rope.hidden = hide
		local down = -Vector3.yAxis
		local id = rope.hook:GetAttribute("Rider")
		if mine and mine.rope == rope and root then
			local beside = if (eye - root.Position).Magnitude < 4 then workspace.CurrentCamera.CFrame.RightVector * 1.7 else Vector3.zero -- your own one must not hide where you are going
			down = (root.Position + Vector3.yAxis * BELOW + beside - top).Unit
		elseif id then
			local who = Players:GetPlayerByUserId(id :: number)
			local theirs = who and who.Character and who.Character:FindFirstChild("HumanoidRootPart")
			if theirs and theirs:IsA("BasePart") then
				down = (theirs.Position + Vector3.yAxis * BELOW - top).Unit
			end
		elseif not calm then
			down = (Vector3.new(math.sin(t * 0.9 + rope.phase) * 0.035, -1, math.cos(t * 0.7 + rope.phase) * 0.035)).Unit
		end
		local side = if math.abs(down.X) > 0.9 then Vector3.zAxis else Vector3.xAxis
		local at = if hide then CFrame.new(0, -500, 0) else CFrame.fromMatrix(top, down:Cross(side:Cross(down)).Unit, -down)
		if rope.art then
			Props.put(rope.art, if hide then nil else at)
		elseif rope.line then
			rope.line.CFrame = at * CFrame.new(0, -Jungle.Rope / 2, 0)
		end
		local bright = rope == best -- the one that jump would take
		if bright ~= rope.bright then
			rope.bright = bright
			if rope.line then
				rope.line.Color, rope.line.Material = if bright then GLOW else LEAF, if bright then Enum.Material.Neon else Enum.Material.Grass
			elseif rope.art then
				for _, piece in rope.art.pieces do
					local glow = piece.part:FindFirstChildOfClass("Highlight") or Instance.new("Highlight")
					glow.FillTransparency, glow.OutlineColor, glow.OutlineTransparency, glow.DepthMode = 1, GLOW, 0, Enum.HighlightDepthMode.Occluded
					glow.Enabled, glow.Parent = bright, piece.part
				end
			end
		end
	end
end

-- Plants --------------------------------------------------------------------------------------------------------------

local function plant(hook: Instance)
	local home = hook.Parent
	if not hook:IsA("BasePart") or not home or plants[hook] then
		return
	end
	local one: Plant = { hook = hook, jaws = {}, state = (hook:GetAttribute("State") :: string?) or "Open", since = os.clock(), angle = Jungle.Open }
	local hinge = hook.CFrame * JAW
	for _, part in home:GetDescendants() do
		if part:IsA("BasePart") and (part.Name == "SnapJawTop" or part.Name == "SnapJawLow") then
			local top = part.Name == "SnapJawTop"
			table.insert(one.jaws, { part = part, at = (if top then hinge * CFrame.Angles(Jungle.Open, 0, 0) else hinge):ToObjectSpace(part.CFrame), top = top })
		end
	end
	plants[hook] = one
	link(hook:GetAttributeChangedSignal("State"), function()
		local state = (hook:GetAttribute("State") :: string?) or "Open"
		one.state, one.since = state, os.clock()
		if state == "Hold" or state == "Hunter" or state == "Chew" then
			Sfx.at(hook.Position, "DinosaurSnap", 0.6, 90, 1.3)
		elseif state == "Yawn" then
			Sfx.at(hook.Position, "SlimeBlorp", 0.6, 90, 1.2)
			Props.burst(hook.Position + Vector3.yAxis * 4, GLOW, if Ui.calm() then 3 else 9, 4)
		end
	end)
end

local function chew(t: number, dt: number)
	local eye = workspace.CurrentCamera.CFrame.Position
	for hook, one in plants do
		if (one.hook.Position - eye).Magnitude > CLOSE then
			continue
		end
		local want = Jungle.Open + math.sin(t * 1.3 + one.hook.Position.X) * 0.06
		if one.state == "Hold" or one.state == "Hunter" then
			want = -0.35 + math.sin(t * 9) * 0.08 -- it tickles
		elseif one.state == "Chew" then
			want = -0.18 + math.sin(t * 7) * 0.16
		elseif one.state == "Sleep" then
			want = -0.05 + math.sin(t * 0.8) * 0.04
		elseif one.state == "Yawn" then
			want = -1.25
		end
		one.angle += (want - one.angle) * (1 - math.exp(-dt * (if one.state == "Open" then 5 else 18)))
		for _, jaw in one.jaws do
			jaw.part.CFrame = one.hook.CFrame * JAW * CFrame.Angles(if jaw.top then one.angle else -one.angle * 0.12, 0, 0) * jaw.at
		end
		if hook:GetAttribute("Gold") and not Ui.calm() and (t + one.hook.Position.X) % 2.5 < dt then
			Props.burst((one.hook.CFrame * JAW * CFrame.new(0, 0, 6)).Position, Color3.fromHex("FFCA38"), 2, 1.5) -- something shines through its teeth
		end
	end
end

-- Parrots ---------------------------------------------------------------------------------------------------------------

local function flock(hook: Instance)
	if not hook:IsA("BasePart") or flocks[hook] then
		return
	end
	local one: Flock = { hook = hook, birds = {}, hidden = false }
	for i = 1, BIRDS do
		local turn = i * 2.4 + hook.Position.X
		local wings = {}
		for _, name in { "ParrotWingL", "ParrotWingR" } do
			if Props.has(name) then
				table.insert(wings, Props.make(name, 1, COLORS[i % #COLORS + 1]))
			else
				table.insert(wings, { pieces = { { part = Props.plain(Vector3.new(1.3, 0.12, 0.8), COLORS[i % #COLORS + 1]), at = CFrame.new(if name == "ParrotWingL" then 0.75 else -0.75, 0, 0) } }, scale = 1 })
			end
		end
		table.insert(one.birds, { body = Props.make("Parrot", 1, COLORS[i % #COLORS + 1]), wings = wings, at = Vector3.new(math.sin(turn), 0, math.cos(turn)) * (1.2 + i * 0.7), turn = turn * 3, phase = i * 1.7 })
	end
	flocks[hook] = one
	link(hook:GetAttributeChangedSignal("Flown"), function()
		one.up = os.clock()
		Sfx.at(hook.Position, "RabbitSqueak", 0.7, Jungle.Loud, 0.75)
		Sfx.at(hook.Position, "NetThrow", 0.7, Jungle.Loud, 1.4)
		Fx.Feathers(hook.Position + Vector3.yAxis * 2, if Ui.calm() then 3 else 8)
	end)
end

local function flutter(t: number)
	local eye = workspace.CurrentCamera.CFrame.Position
	for hook, one in flocks do
		local left = ((hook:GetAttribute("Flown") or 0) :: number) - workspace:GetServerTimeNow()
		local since = if one.up then os.clock() - one.up else 99
		local hide = (one.hook.Position - eye).Magnitude > CLOSE * 1.3 or (left > 0 and since > 4)
		if hide and one.hidden then
			continue
		end
		one.hidden = hide
		for _, bird in one.birds do
			-- Everything looks along +Z. The model sits on a branch with its tail hanging, so on the ground it leans forward over its feet.
			local at, up = one.hook.CFrame * CFrame.new(bird.at) * CFrame.Angles(0, bird.turn, 0), left > 0
			if up then -- away over the trees
				at *= CFrame.new(math.sin(since * 3 + bird.phase) * 3, since * 13, since * (12 + bird.phase)) * CFrame.Angles(-0.3, 0, 0)
			else
				local peck = if Ui.calm() then 0 else math.max(0, math.sin(t * 2.2 + bird.phase)) ^ 6 * 0.6 -- now and then
				at *= CFrame.new(0, -0.5, 0) * CFrame.Angles(0.25 + peck, 0, 0) * CFrame.new(0, -0.5, -0.1)
			end
			Props.put(bird.body, if hide then nil else at)
			for i, wing in bird.wings do
				local side, seat = if i == 1 then 1 else -1, (Furniture.List.Parrot.moving :: any)[i]
				local pose = if up
					then CFrame.Angles(0, 0, side * math.sin(t * 26 + bird.phase) * 1.1)
					else CFrame.Angles(-0.25, 0, 0) * CFrame.Angles(0, side * 1.4, 0) * CFrame.Angles(0.6, 0, 0) -- folded along the back
				Props.put(wing, if hide then nil else at * CFrame.new(seat[2], seat[3], seat[4]) * pose)
			end
		end
	end
end

-- The stone ------------------------------------------------------------------------------------------------------------

local function boulder(part: Instance)
	if not part:IsA("BasePart") or stone then
		return
	end
	local parts = { { part = part, at = CFrame.identity } }
	for _, more in part:GetDescendants() do
		if more:IsA("BasePart") then
			table.insert(parts, { part = more, at = part.CFrame:ToObjectSpace(more.CFrame) })
		end
	end
	stone = { part = part, home = part.CFrame, parts = parts, dust = 0, began = false, over = part:GetAttribute("Rests") == true }
end

local function rumble(dt: number)
	local one = stone
	local starts = one and one.part:GetAttribute("Starts") :: number?
	if not one or not starts or one.over then
		return
	end
	local since = workspace:GetServerTimeNow() - starts
	local z0 = one.part:GetAttribute("Z") :: number
	local v: any = { lane = 0, temple = { x = 0, z = z0 } }
	local _, y0 = Jungle.roll(v, 0)
	one.dust -= dt
	if since < 0 then
		if one.dust <= 0 then
			one.dust = 0.45
			Sfx.at(one.home.Position, "StoneFall", 0.8, 170, 0.7)
			for i = 1, if Ui.calm() then 1 else 3 do -- it trickles onto the ramp, and comes out of the mouth
				local z = z0 + 12 - (Jungle.Front + 12) * i / 3
				Fx.Step((one.home * CFrame.new(math.sin(i * 7 + since * 9) * 6, Jungle.ramp(v, 0, z) + 0.5 - y0, z - z0 - Jungle.Seat)).Position, 1)
			end
		end
		return
	end
	local _, y, z, turned, still = Jungle.roll(v, since)
	local at = one.home * CFrame.new(0, y - y0, z - z0 - Jungle.Seat)
	for _, piece in one.parts do
		piece.part.CFrame = at * CFrame.Angles(-turned, 0, 0) * piece.at
	end
	if not one.began then
		one.began = true
		Sfx.at(at.Position, "SurpriseRumble", 1, 220, 0.8)
	end
	if one.dust <= 0 and not still then
		one.dust = if Ui.calm() then 0.5 else 0.16
		Fx.Step(at.Position - Vector3.yAxis * (Jungle.Stone - 0.5), 1.3)
		Sfx.at(at.Position, "StoneFall", 0.55, 140, 0.55)
	end
	if still then
		one.over = true
		Sfx.at(at.Position, "ProblemSplash", 1, 200, 0.8)
		Fx.Splash(at.Position)
		Props.puffs(at.Position, 3, 1.5)
	end
end

local function rolled() -- the stone has hit you: off to the side, and up again
	local way = me:GetAttribute("Rolled") :: Vector3?
	local root, humanoid = body()
	if not way or not root or not humanoid or root.Anchored then
		return
	end
	stand()
	humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	root.AssemblyLinearVelocity = way * 42 + Vector3.yAxis * 38
	Sfx.play("TurtlePop", 0.6, 0.8)
end

-- Bridges, platforms, water ------------------------------------------------------------------------------------------------

local function bridge(home: Instance)
	local before = (home:GetAttribute("Planks") or Jungle.Planks) :: number
	link(home:GetAttributeChangedSignal("Planks"), function()
		local now, at = (home:GetAttribute("Planks") or 0) :: number, home:GetAttribute("At") :: Vector3
		if now < before and now > 0 and (workspace.CurrentCamera.CFrame.Position - at).Magnitude < CLOSE then
			Sfx.at(at, "SmashWood", 0.5, 100, 1.2)
			for i = 1, before - now do -- a plank tumbles into the gorge
				local plank = Props.plain(Vector3.new(6, 0.4, 2.6), Color3.fromHex("8A6540"))
				plank.CFrame = CFrame.new(at + Vector3.new(0, -1, (i - 2) * 4)) * CFrame.Angles(0.3, 0, 0.2)
				plank.Anchored, plank.AssemblyAngularVelocity = false, Vector3.new(3, 1, 2)
				game:GetService("Debris"):AddItem(plank, 1.6)
			end
		end
		before = now
	end)
	link(home:GetAttributeChangedSignal("Torn"), function()
		local at = home:GetAttribute("At") :: Vector3
		Sfx.at(at, "SmashWood", 1, 200, 0.8)
		Sfx.at(at, "NetThrow", 0.9, 200, 0.6)
		Props.puffs(at - Vector3.yAxis * 2, 3, 1)
	end)
end

local function nest(model: Instance)
	link(model:GetAttributeChangedSignal("Phase"), function()
		local phase = model:GetAttribute("Phase")
		local at = (model :: Model):GetPivot().Position
		if phase == "Creak" then
			Sfx.at(at, "CeilingCreak", 0.9, 120)
		elseif phase == "Sink" or phase == "Rise" then
			Sfx.at(at, "CeilingCreak", 0.7, 120, 0.7)
		elseif phase == "Down" then
			Sfx.at(at, "LootThud", 0.8, 120)
			Props.puffs(at - Vector3.yAxis, 3, 1.1)
		end
	end)
end

local function stream(part: Instance)
	local way = part:GetAttribute("JungleStream")
	local falls = part:HasTag("JungleFall")
	if not part:IsA("BasePart") or part:FindFirstChildOfClass("Texture") or not (way or falls) then
		return
	end
	local layer = Instance.new("Texture")
	layer.Texture, layer.Face, layer.Transparency = Art.of(if falls then "PlaceSurfaceFall.png" else "PlaceSurfaceRiver.png"), if falls then Enum.NormalId.Front else Enum.NormalId.Top, 0.05
	layer.StudsPerTileU, layer.StudsPerTileV, layer.Parent = if falls then 9 else 34, if falls then 22 else 26, part
	table.insert(made, layer)
	if falls then
		local back, veil = layer:Clone(), layer:Clone()
		back.Face, back.Parent = Enum.NormalId.Back, part
		veil.StudsPerTileU, veil.StudsPerTileV, veil.Transparency, veil.Parent = 13, 34, 0.45, part -- a second one that falls faster, so it never looks like a picture that slides
		table.insert(made, back)
		table.insert(made, veil)
		table.insert(flows, { layer = layer, speed = 26, side = false })
		table.insert(flows, { layer = back, speed = 26, side = false })
		table.insert(flows, { layer = veil, speed = 41, side = false })
		table.insert(made, Fx.Fall(part))
		local mouth, voice, sound, wire = Instance.new("Attachment"), Instance.new("AudioEmitter"), Instance.new("AudioPlayer"), Instance.new("Wire")
		mouth.Position = Vector3.new(0, -part.Size.Y / 2, 0)
		voice:SetDistanceAttenuation({ [0] = 1, [30] = 0.7, [130] = 0 })
		sound.Looping, sound.Volume = true, 0.5 * Sfx.share()
		Art.hear(sound, "TideLoop")
		wire.SourceInstance, wire.TargetInstance = sound, voice
		voice.Parent, sound.Parent, wire.Parent, mouth.Parent = mouth, mouth, mouth, part
		sound:Play()
		table.insert(made, mouth)
	else
		table.insert(flows, { layer = layer, speed = Jungle.Flow * (way :: number), side = true })
	end
end

-- The wings of the parrot with the tie and the arm of the sloth. They come and go with the stream of the map.
local function limb(part: Instance)
	local joint = part:GetAttribute("Joint")
	if part:IsA("BasePart") and typeof(joint) == "CFrame" and not limbs[part] then
		limbs[part] = { joint = joint, at = joint:ToObjectSpace(part.CFrame) }
	end
end

local function wave(t: number)
	local eye, calm = workspace.CurrentCamera.CFrame.Position, Ui.calm()
	for part, one in limbs do
		if (one.joint.Position - eye).Magnitude > CLOSE then
			continue
		end
		local pose
		if part.Name == "BreakSlothArm" then -- hangs down, and comes up the longer somebody waits
			pose = CFrame.Angles(0.9 * (1 - math.clamp(waited, 0, 1)) + (if calm then 0 else math.sin(t * 0.7) * 0.04), 0, 0)
		else -- a shrug, and a lot of it while it talks
			local side = if part.Name == "TieParrotWingL" then 1 else -1
			local talks = t - chatter < 2.5
			pose = CFrame.Angles(0, 0, side * (if talks then 0.35 + math.sin(t * (if calm then 3 else 14)) * 0.3 else 0))
		end
		part.CFrame = one.joint * pose * one.at
	end
end

-- What a find has to say, and how long somebody has kept the sloth company.
local function talk(part: Instance)
	local kind = part:GetAttribute("Find")
	if not part:IsA("BasePart") or (kind ~= "TieParrot" and kind ~= "BreakSloth") then
		return
	end
	local gui = Instance.new("BillboardGui")
	gui.Size, gui.StudsOffset, gui.MaxDistance, gui.LightInfluence, gui.Enabled = UDim2.fromOffset(260, 64), Vector3.new(0, 4, 0), 70, 0, false
	local words = Ui.make("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromHex("FFF6E0"), TextColor3 = Color3.fromHex("192438"), TextWrapped = true, TextScaled = true, Text = "", FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold) }, gui) :: TextLabel
	Ui.make("UICorner", { CornerRadius = UDim.new(0, 10) }, words)
	Ui.make("UITextSizeConstraint", { MaxTextSize = 20 }, words)
	Ui.make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, words)
	gui.Adornee, gui.Parent = part, part
	table.insert(made, gui)
	local turn = 0
	link(part:GetAttributeChangedSignal("Says"), function()
		local says = part:GetAttribute("Says")
		if type(says) == "string" then
			turn += 1
			local now = turn
			words.Text, gui.Enabled = says, true
			chatter = os.clock()
			Sfx.at(part.Position, "RabbitSqueak", 0.6, 70, 0.6)
			task.delay(7, function()
				if turn == now and gui.Parent then
					gui.Enabled = false
				end
			end)
		end
	end)
	link(part:GetAttributeChangedSignal("Waited"), function()
		local share = (part:GetAttribute("Waited") or 0) :: number
		waited = share
		gui.Enabled = share > 0 and share < 1
		words.Text = "He reaches into his bag. " .. string.rep(".", math.floor(share * 10))
	end)
end

-- ---------------------------------------------------------------------------------------------------------------------------

local WHAT = { JungleVine = vine, JunglePlant = plant, JungleFlock = flock, JungleStone = boulder, JungleBridge = bridge, JungleNest = nest, JungleFall = stream, JungleLimb = limb, Find = talk } :: { [string]: (Instance) -> () }

local function leave()
	stand()
	for _, one in links do
		one:Disconnect()
	end
	for _, rope in ropes do
		if rope.art then
			Props.drop(rope.art)
		elseif rope.line then
			rope.line:Destroy()
		end
	end
	for _, one in flocks do
		for _, bird in one.birds do
			Props.drop(bird.body)
			for _, wing in bird.wings do
				Props.drop(wing)
			end
		end
	end
	for _, item in made do
		item:Destroy()
	end
	for _, list in { links, ropes, flocks, plants, made, flows, limbs } :: { any } do
		table.clear(list)
	end
	stone, map, remote, waited, chatter = nil, nil, nil, 0, -99
end

local function enter(new: Instance)
	if new.Name ~= "ContractMap" or new == map then
		return
	end
	leave()
	task.wait(1) -- its parts arrive after it
	if new.Parent ~= workspace or new:GetAttribute("Place") ~= "Jungle" or map == new then
		return
	end
	map = new
	remote = (ReplicatedStorage:WaitForChild("RunState") :: Instance):WaitForChild("Vine") :: RemoteEvent
	for tag, act in WHAT do
		for _, item in CollectionService:GetTagged(tag) do
			if item:IsDescendantOf(new) then
				act(item)
			end
		end
		link(CollectionService:GetInstanceAddedSignal(tag), act) -- what streams in later
		link(CollectionService:GetInstanceRemovedSignal(tag), function(item) -- and what streams out
			local rope, birds = ropes[item], flocks[item]
			if rope then
				if mine and mine.rope == rope then
					let(false)
				end
				if rope.art then
					Props.drop(rope.art)
				elseif rope.line then
					rope.line:Destroy()
				end
				ropes[item] = nil
			elseif birds then
				for _, bird in birds.birds do
					Props.drop(bird.body)
					for _, wing in bird.wings do
						Props.drop(wing)
					end
				end
				flocks[item] = nil
			elseif stone and stone.part == item then
				stone = nil
			end
			plants[item] = nil
			limbs[item :: any] = nil
		end)
	end
	for _, item in new:GetDescendants() do
		if item:GetAttribute("JungleStream") then
			stream(item)
		end
	end
	link((remote :: RemoteEvent).OnClientEvent, function(what, index)
		if what == "No" and mine and mine.rope.hook:GetAttribute("Index") == index then
			stand()
		end
	end)
	link(UserInputService.JumpRequest, jump)
	link(RunService.PreSimulation, move)
	link(RunService.Stepped, pose)
	link(me:GetAttributeChangedSignal("Rolled"), rolled)
	link(me.CharacterAdded, function()
		mine, flies = nil, nil
	end)
	link(RunService.PreRender, function(dt)
		local t = os.clock()
		hang(t)
		chew(t, dt)
		flutter(t)
		wave(t)
		rumble(dt)
		if not Ui.calm() then
			for _, flow in flows do
				if flow.side then
					flow.layer.OffsetStudsU = (flow.layer.OffsetStudsU + flow.speed * dt) % flow.layer.StudsPerTileU
				else
					flow.layer.OffsetStudsV = (flow.layer.OffsetStudsV - flow.speed * dt) % flow.layer.StudsPerTileV
				end
			end
		end
	end)
end

function JungleController.Start()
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

return JungleController
