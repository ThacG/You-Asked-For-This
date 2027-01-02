--!strict
-- Out of office, see vfx/GearAway/BRIEF.md. A whirlpool of bent space opens behind somebody, swallows one light thing and then the body, and
-- only a body of blue light comes out again. It walks through walls and through arms. Moment 0 is when the server takes the body away. Only
-- looks, with one exception: the own screen lets its own body through the walls and lays a floor under its feet.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting: Lighting? = nil
pcall(function()
	Lighting = game:GetService("Lighting")
end)

local Client = script.Parent
local Art = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Art"))
local Fx = require(Client:WaitForChild("GearFx"))
local Swap = require(Client:WaitForChild("GearFxSwap"))

local GearFxAway = {}

local V, CF, A, N = Vector3.new, CFrame.new, CFrame.Angles, NumberRange.new
local UP, FLAT, WHITE = Vector3.yAxis, Vector3.new(1, 0, 1), Color3.new(1, 1, 1)
local LIGHT, PALE, DEEP = Color3.fromHex("2A8CFF"), Color3.fromHex("BFE8FF"), Color3.fromHex("3A1FD0")
local GLOWS, GOES = -0.44, -0.27 -- the body begins to shine, and is drawn in
local OUT = 0.3 -- seconds until the body of light stands
local CLOSES = 1.5 -- the whirlpool behind it is gone
local WIDE = 12 -- studs, of the whirlpool
local LEAVES = 0.32 -- seconds before the end in which it opens again
local AFTER = 0.75 -- and what is still seen after it
local TRACE, FADES = 0.15, 0.62 -- a new after-image, and how long it is seen
local none = function() end
local span, soft, out, over, keys, roll = Fx.span, Fx.soft, Fx.out, Fx.over, Fx.keys, Fx.roll

GearFxAway.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow

-- A picture that hangs in the air, shines by itself and can turn -------------------------------------------------------------------------------
type Disc = { beam: Beam, a: Attachment, b: Attachment }
local function disc(cast: Fx.Cast, art: string, bright: number, glow: number): Disc
	local a, b = Fx.spot(cast, CF()), Fx.spot(cast, CF())
	local beam = Fx.beam(cast, art, a, b, { LightInfluence = 0, LightEmission = glow, Brightness = bright, Segments = 1, CurveSize0 = 0, CurveSize1 = 0, FaceCamera = false, Width0 = 0, Width1 = 0 })
	beam.Enabled = false
	return { beam = beam, a = a, b = b }
end
local function lay(one: Disc, at: Vector3, front: Vector3, size: number, turn: number, clear: number)
	local beam = one.beam
	beam.Enabled = size > 0.03 and clear < 0.99
	if not beam.Enabled then
		return
	end
	local side = if math.abs(front.Y) > 0.98 then Vector3.xAxis else UP:Cross(front).Unit
	local u = side * math.cos(turn) + front:Cross(side) * math.sin(turn)
	local turned = CFrame.fromMatrix(Vector3.zero, u, front:Cross(u), front)
	one.a.WorldCFrame, one.b.WorldCFrame = turned + (at - u * size / 2), turned + (at + u * size / 2)
	beam.Width0, beam.Width1, beam.Transparency = size, size, NumberSequence.new(math.clamp(clear, 0, 1))
end

-- The whirlpool: layers that turn at their own speed, each deeper and smaller, with arms of light that run down into the hole ----------------------
-- picture, size, how deep, turns, brightness, glow
local LAYERS = {
	{ "AwaySwirl", 1, 0, 1.5, 1.5, 0.25 }, { "AwayFlow", 1.1, -0.03, 2.3, 2.4, 0.9 }, { "AwaySwirl", 0.68, 0.14, 3.2, 1.7, 0.4 }, { "AwayFlow", 0.62, 0.17, 4.6, 2.6, 0.9 }, { "AwayHole", 0.36, 0.26, 0.5, 1.6, 0 },
} :: { { any } }
type Well = (Vector3, Vector3, number, number, number) -> ()
local function well(cast: Fx.Cast, lite: boolean): Well
	local discs: { Disc }, arms: { Disc } = {}, {}
	for i, row in LAYERS do
		discs[i] = disc(cast, row[1], row[5], row[6])
		discs[i].beam.ZOffset = -0.02 * i
	end
	for i = 1, if lite then 0 else 9 do
		local one = disc(cast, "AwayTail", 2.2, 0.85)
		one.beam.FaceCamera, one.beam.Segments = true, 12
		one.beam.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, DEEP), ColorSequenceKeypoint.new(0.45, LIGHT), ColorSequenceKeypoint.new(1, PALE) })
		arms[i] = one
	end
	return function(at, front, size, t, clear)
		for i, row in LAYERS do
			lay(discs[i], at - front * row[3] * size, front, size * row[2], -t * row[4] * 2.2 + i, clear)
		end
		local side = if math.abs(front.Y) > 0.98 then Vector3.xAxis else UP:Cross(front).Unit
		local high = front:Cross(side)
		for i, one in arms do
			one.beam.Enabled = size > 0.3 and clear < 0.99
			if one.beam.Enabled then
				local turn = -t * (3.4 + roll(cast.seed, i) * 1.6) + i * 2.4
				local far = size * (0.42 + 0.2 * roll(cast.seed, i + 20))
				local way = side * math.cos(turn) + high * math.sin(turn)
				local round = front:Cross(way) * -1
				local from = at + way * far + front * size * (0.05 + 0.16 * roll(cast.seed, i + 40))
				local last = turn - 2.6
				local goal = at - front * size * 0.2 + (side * math.cos(last) + high * math.sin(last)) * size * 0.13
				one.a.WorldCFrame = CFrame.lookAlong(from, (round - way * 0.25).Unit) * A(0, math.pi / 2, 0)
				one.b.WorldCFrame = CFrame.lookAlong(goal, (high * math.cos(last) - side * math.sin(last)).Unit * -1) * A(0, math.pi / 2, 0)
				one.beam.CurveSize0, one.beam.CurveSize1 = far * 0.95, far * 0.55
				one.beam.Width0, one.beam.Width1 = size * 0.035, size * 0.012
				one.beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.35, clear + (1 - clear) * 0.1), NumberSequenceKeypoint.new(0.75, clear + (1 - clear) * 0.1), NumberSequenceKeypoint.new(1, 1) })
			end
		end
	end
end

-- The body of light: a shell for every part that can be seen of somebody -------------------------------------------------------------------------
-- Three layers: dark and deep inside, a strong blue that gets brighter towards its edges, and a pale rim. ForceField goes brighter below zero.
type Shell = { from: BasePart, part: BasePart, size: Vector3, clear: number, wide: number }
local LAYER = { { Enum.Material.Neon, Color3.fromHex("03082E"), 0.2, 0.97 }, { Enum.Material.ForceField, Color3.fromHex("1058FF"), -4, 1 }, { Enum.Material.ForceField, Color3.fromHex("9FECFF"), 0.3, 1.03 } } :: { { any } }
local TRAIL = { { Enum.Material.ForceField, LIGHT, -2, 1 } } :: { { any } }
local function shell(cast: Fx.Cast, character: Model, layers: { { any } }): { Shell }
	local list = {}
	for _, item in character:GetDescendants() do
		if item:IsA("BasePart") and item.Name ~= "HumanoidRootPart" and (item.Transparency or 0) < 0.95 then
			local could = item.Archivable
			item.Archivable = true
			for _, row in layers do
				local part = item:Clone() :: BasePart
				for _, child in part:GetChildren() do
					if child:IsA("SpecialMesh") then
						child.TextureId = ""
					else
						child:Destroy()
					end
				end
				if part:IsA("MeshPart") then
					part.TextureID = ""
				end
				part.Material, part.Color, part.Transparency, part.LocalTransparencyModifier, part.Reflectance = row[1], row[2], 1, 0, 0
				part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow, part.Massless = true, false, false, false, false, true
				part.Parent = cast.folder
				table.insert(list, { from = item, part = part, size = (item.Size or Vector3.one) * row[4], clear = row[3], wide = row[4] })
			end
			item.Archivable = could
		end
	end
	return list
end
local function hideShell(list: { Shell })
	for _, one in list do
		one.part.Transparency = 1
	end
end

-- Through the walls, only for the own body. The server has made the two groups, see OutOfOffice ----------------------------------------------------
local function passes(player: Player): () -> ()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local human = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not root or not human then
		return function() end
	end
	local before: { [BasePart]: string } = {}
	local floor = Instance.new("Part")
	local good = pcall(function()
		floor.Name, floor.Size, floor.Transparency, floor.Anchored, floor.CanQuery, floor.CanTouch, floor.CastShadow = "AwayFloor", V(12, 1, 12), 1, true, false, false, false
		floor.CollisionGroup = "AwayFloor"
		for _, item in character:GetDescendants() do
			if item:IsA("BasePart") then
				before[item] = item.CollisionGroup
				item.CollisionGroup = "Away"
			end
		end
	end)
	local low = if human.RigType == Enum.HumanoidRigType.R6 then 3 else human.HipHeight + root.Size.Y / 2
	local feet = root.Position.Y - low
	local first = Fx.ray(root.Position, UP * -(low + 3))
	feet = if first then first.Position.Y else feet
	local function tread()
		local at = root.Position
		local hit = Fx.ray(V(at.X, feet + 1.6, at.Z), UP * -13.6) -- what lies under it, and nothing that it stands in
		if hit and hit.Normal.Y > 0.5 then
			feet = hit.Position.Y
		end
		floor.CFrame = CF(at.X, feet - 0.5, at.Z)
	end
	tread()
	floor.Parent = workspace
	local link = RunService.Stepped:Connect(tread)
	local done = false
	return function()
		if done then
			return
		end
		done = true
		link:Disconnect()
		if good then
			for item, group in before do
				if item.Parent then
					item.CollisionGroup = group
				end
			end
		end
		floor:Destroy()
	end
end

-- What the own eyes see ----------------------------------------------------------------------------------------------------------------------------
local function eyes(cast: Fx.Cast, lite: boolean): (number, number, boolean) -> ()
	local me = Players.LocalPlayer
	local home = me and me:FindFirstChild("PlayerGui")
	local calm = Fx.calm()
	local gui, dark = Instance.new("ScreenGui"), Instance.new("Frame")
	gui.Name, gui.IgnoreGuiInset, gui.DisplayOrder, gui.ResetOnSpawn = "GearAway", true, 1, false
	dark.BackgroundColor3, dark.BackgroundTransparency, dark.Size, dark.BorderSizePixel, dark.Parent = Color3.fromHex("05030F"), 1, UDim2.fromScale(1, 1), 0, gui
	local edges: { ImageLabel } = {}
	for i = 1, if lite then 1 else 2 do
		local image = Instance.new("ImageLabel")
		image.AnchorPoint, image.Position, image.BackgroundTransparency, image.ImageTransparency, image.Image, image.Parent = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), 1, 1, Art.of("FxAwayEdge.png"), gui
		edges[i] = image
	end
	gui.Parent = home
	local tint: ColorCorrectionEffect? = nil
	if Lighting then
		local new = Instance.new("ColorCorrectionEffect")
		new.Name, new.Parent = "GearAway", Lighting
		tint = new
	end
	local funnel = if calm then nil else well(cast, lite)
	local arms: { [Instance]: { any } } = {}
	local function bare()
		for item, was in arms do
			if item.Parent and item:IsA("BasePart") then
				(item :: any).Material, item.Color = was[1], was[2]
				if item:IsA("MeshPart") then
					item.TextureID = was[3]
				end
			end
		end
		table.clear(arms)
	end
	table.insert(cast.undo, function()
		gui:Destroy()
		if tint then
			tint:Destroy()
		end
		bare()
	end)
	return function(t, ends, own)
		local camera = workspace.CurrentCamera
		gui.Enabled = own
		if tint then
			tint.Enabled = own
		end
		if not camera or not own then -- somebody else's camera shows it
			if funnel then
				funnel(Vector3.zero, UP, 0, 0, 1)
			end
			return
		end
		local here = soft(span(t, 0, 0.3)) * (1 - soft(span(t, ends - 0.1, ends + 0.15)))
		if tint then
			tint.TintColor, tint.Saturation, tint.Contrast = WHITE:Lerp(Color3.fromHex("A9CBFF"), here * 0.75), -0.4 * here, 0.1 * here
		end
		for i, image in edges do
			local sway = if calm then 0 else math.sin(t * 0.9 + i * 2) * 4
			local wide = 1.16 + (if calm then 0 else 0.05 * math.sin(t * 1.7 + i * 2.6)) + 0.6 * (1 - here)
			image.Size, image.Rotation, image.ImageTransparency = UDim2.fromScale(wide, wide * 1.06), sway, 1 - here * (if i == 1 then 0.9 else 0.55)
		end
		if funnel then
			-- In front of the eyes it opens, comes nearer and swallows the view. Behind it lies the same room in another light.
			local near = camera.CFrame
			local size = keys(t, { -0.6, 0.05, -0.4, 0.9, -0.16, 1.7, -0.02, 7 })
			if t < 0.02 then
				funnel(near.Position + near.LookVector * 1.5, -near.LookVector, size, t * 1.6, 0.05)
			elseif t < 0.4 then
				local u = span(t, 0.02, 0.4)
				funnel(near.Position + near.LookVector * 1.5, -near.LookVector, 4 + 9 * out(u), t * 1.2, u)
			else
				funnel(near.Position, -near.LookVector, 0, 0, 1)
			end
			dark.BackgroundTransparency = keys(t, { -0.09, 1, -0.01, 0.02, 0.04, 0.02, 0.24, 1, ends - 0.12, 1, ends, 0.35, ends + 0.2, 1 })
			Fx.push(keys(t, { -0.6, 0, -0.15, -4, 0, 6, 0.35, 0, ends - 0.25, 0, ends, 5, ends + 0.3, 0 }), 0)
		end
		-- The own hands are light, too
		local rig = camera:FindFirstChild("MyArms") or workspace:FindFirstChild("MyArms")
		if rig and t > 0 and t < ends then
			for _, item in rig:GetDescendants() do
				if item:IsA("BasePart") and not arms[item] then
					arms[item] = { item.Material, item.Color, if item:IsA("MeshPart") then item.TextureID else "" }
					item.Material, item.Color = Enum.Material.ForceField, LIGHT
					if item:IsA("MeshPart") then
						item.TextureID = ""
					end
				end
			end
		elseif next(arms) ~= nil then
			bare()
		end
	end
end

-- Somebody goes ------------------------------------------------------------------------------------------------------------------------------------

type Trace = { list: { Shell }, born: number }
type Trip = { cast: Fx.Cast, player: Player, out: boolean, near: { Model }, back: number?, free: (() -> ())?, ripple: (Vector3, number) -> (), wonder: (number) -> () }
local trips: { [number]: Trip } = {}

local function lootOf(id: number?): BasePart?
	local map = workspace:FindFirstChild("ContractMap")
	for _, item in if map and id then map:GetChildren() else {} do
		if item:IsA("BasePart") and item:GetAttribute("Item") == id then
			return item
		end
	end
	return nil
end

-- The thing that goes into the drawer: it clings to its place, gets long, and is gone
local function swallow(cast: Fx.Cast, id: number?, from: Vector3): ((number, Vector3) -> ())?
	local thing = lootOf(id)
	if not thing then
		return nil
	end
	local copy = thing:Clone() :: BasePart
	local bits: { { part: BasePart, at: CFrame, size: Vector3 } } = {}
	for _, item in { copy :: Instance, table.unpack(copy:GetDescendants()) } do
		if item:IsA("BasePart") then
			item.Anchored, item.CanCollide, item.CanTouch, item.CanQuery, item.CastShadow = true, false, false, false, false
			table.insert(bits, { part = item, at = copy.CFrame:ToObjectSpace(item.CFrame), size = item.Size })
		elseif not (item:IsA("SpecialMesh") or item:IsA("Decal") or item:IsA("Texture") or item:IsA("SurfaceAppearance")) then
			item:Destroy()
		end
	end
	copy.Name, copy.Parent = "Filed", cast.folder
	local home, color = copy.CFrame.Rotation + from, if thing:IsA("MeshPart") and thing.TextureID ~= "" then Color3.fromHex("C9A98C") else thing.Color
	local tails: { Disc } = {}
	for i = 1, 2 do
		local one = disc(cast, "AwayTail", if i == 1 then 1.3 else 2, if i == 1 then 0 else 0.8)
		one.beam.FaceCamera, one.beam.Segments, one.beam.LightInfluence = true, 14, if i == 1 then 0.25 else 0
		one.beam.Color = if i == 1 then ColorSequence.new(color, color:Lerp(DEEP, 0.5)) else ColorSequence.new(LIGHT, PALE)
		tails[i] = one
	end
	local hidden: { any } = {}
	local function veil(clear: number)
		for _, item in { thing :: Instance, table.unpack(thing:GetDescendants()) } do
			if item:IsA("BasePart") or item:IsA("Decal") then
				(item :: any).LocalTransparencyModifier = clear
				table.insert(hidden, item)
			end
		end
	end
	table.insert(cast.undo, function()
		veil(0)
	end)
	return function(t, hole)
		if t > 0.05 then
			if copy.Parent then
				copy:Destroy()
				for _, one in tails do
					one.beam.Enabled = false
				end
				veil(0)
			end
			return
		end
		if #hidden == 0 then
			veil(1)
		end
		local u = keys(t, { -0.52, 0, -0.36, 0.06, -0.24, 0.2, -0.1, 0.72, -0.02, 1 })
		local size = 1 - 0.86 * u ^ 1.6
		local way = hole - home.Position
		local round = way:Cross(UP)
		round = if round.Magnitude > 0.1 then round.Unit else Vector3.xAxis
		local at = home.Position:Lerp(hole, u) + (round * 1.4 + UP * 1.1) * math.sin(math.pi * u)
		local shakes = if t < -0.3 then 0.12 * math.sin(t * 90) * span(t, -0.5, -0.3) else 0
		local place = CF(at + round * shakes) * A(u * 3, u * 4, u * 2) * home.Rotation
		for _, bit in bits do
			bit.part.Size = bit.size * size
			bit.part.CFrame = place * (bit.at.Rotation + bit.at.Position * size)
		end
		local grows = soft(span(t, -0.5, -0.34))
		local thick = math.min(thing.Size.X, thing.Size.Y, thing.Size.Z) * size
		for i, one in tails do
			one.beam.Enabled = grows > 0.02
			local tip = at:Lerp(hole, grows)
			one.a.WorldCFrame, one.b.WorldCFrame = CFrame.lookAlong(at, (way + UP * way.Magnitude * 0.3).Unit) * A(0, math.pi / 2, 0), CFrame.lookAlong(tip, (way - round * way.Magnitude * 0.5).Unit) * A(0, math.pi / 2, 0)
			local long = (tip - at).Magnitude
			one.beam.CurveSize0, one.beam.CurveSize1 = long * 0.35, long * 0.35
			one.beam.Width0, one.beam.Width1 = thick * (if i == 1 then 0.95 else 1.25), 0.08
			one.beam.Transparency = NumberSequence.new(if i == 1 then 0 else 0.55)
		end
	end
end

function GearFxAway.Cast(event: any)
	local old = trips[event.by]
	if old then
		Fx.stop(old.cast.name)
	end
	local who = Swap.Find(event.by, nil)
	if not who or not who.player or Fx.far(event.at) then
		return
	end
	local player = who.player :: Player
	local calm, heard = Fx.calm(), GearFxAway.Sound
	local lite = calm or Fx.few(10) < 7
	local mine = player == Players.LocalPlayer
	local ends = math.max(0.5, (event.stops or event.when + 4) - event.when)
	local trip: Trip
	local funnel: Well?
	local ghost: { Shell } = {}
	local traces: { Trace } = {}
	local rings: { { disc: Disc, at: Vector3, front: Vector3, size: number, born: number } } = {}
	local view: ((number, number) -> ())?
	local feeds: ((number, Vector3) -> ())?
	local lamp: PointLight?
	local hole, front = event.at + UP * 2, Vector3.zAxis
	local set = false
	local before: Vector3?
	local last, next_, touched = -9, 1, {} :: { [Model]: number }
	local cast: Fx.Cast

	local function ripple(at: Vector3, way: Vector3, size: number, t: number)
		local one = rings[next_]
		next_ = next_ % #rings + 1
		one.at, one.front, one.size, one.born = at, way, size, t
	end
	local function wonders(body: Model, t: number, late: number)
		if touched[body] and t - touched[body] < 2 then
			return
		end
		touched[body] = t
		task.delay(late, function()
			if cast.gone or not body.Parent then
				return
			end
			local high = Fx.Measure(body) or 5
			local low = body:GetPivot().Position - UP * ((body.PrimaryPart and body.PrimaryPart.Size.Y or 4) / 2)
			local spot = Fx.spot(cast, CF(low + UP * (high + 1.5)))
			Fx.throw(spot, "AwayHuh", 2, { LightInfluence = 0, LightEmission = 0.15, Brightness = 1.6, Rotation = N(-8, 8), Lifetime = 1.5, Speed = 0.7, EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.zero, ZOffset = 1.5, Transparency = Fx.fade(0, 0.75),
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(0.1, 2.9), NumberSequenceKeypoint.new(0.17, 2.3), NumberSequenceKeypoint.new(1, 2.3) }) })
		end)
	end

	local function build(root: BasePart, character: Model)
		set = true
		local look = root.CFrame.LookVector * FLAT
		look = if look.Magnitude > 0.1 then look.Unit else Vector3.zAxis
		-- Behind it, over one shoulder and as far away as walls and ceiling allow, so that it never hides the one it is about
		local function room(way: Vector3, far: number): number
			local hit = Fx.ray(root.Position, way * (far + 1.5))
			return if hit then math.max(0.3, (hit.Position - root.Position).Magnitude - 1.5) else far
		end
		local side = look:Cross(UP)
		local right, left = room(side, 4), room(-side, 4)
		side = if left > right + 0.5 then side * -left else side * right
		hole = root.Position - look * room(-look, 3.6) + side + UP * room(UP, 3.4)
		local eye = workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position or hole + look
		local toward = eye - hole
		front = if Fx.own(player) or toward.Magnitude < 0.1 then look else (look * 0.6 + (toward * FLAT + UP * toward.Y * 0.4).Unit).Unit
		if front.X ~= front.X then
			front = look
		end
		if not Fx.own(player) then
			funnel = well(cast, lite)
			ghost = shell(cast, character, if lite then { LAYER[2], LAYER[3] } else LAYER)
			for i = 1, if calm then 0 elseif lite then 1 else 4 do
				traces[i] = { list = shell(cast, character, TRAIL), born = -9 }
			end
		end
		for i = 1, if lite then 3 else 8 do
			rings[i] = { disc = disc(cast, "AwayRing", 2, 0.9), at = hole, front = front, size = 1, born = -9 }
		end
		if event.filed and not calm then
			feeds = swallow(cast, event.id, event.filed)
		end
		lamp = Fx.light(cast, Color3.fromHex("5AA8FF"), 18)
		;(lamp :: PointLight).Parent = Fx.spot(cast, CF(hole))
		if mine then
			view = eyes(cast, lite)
		end
	end

	-- k: how much of the body is in the hole
	local function pose(k: (number) -> number, clear: number)
		local low, high = math.huge, -math.huge
		for _, one in ghost do
			low, high = math.min(low, one.from.Position.Y), math.max(high, one.from.Position.Y)
		end
		-- Layers with the same middle change places from frame to frame. So each lies a little nearer to the eye than the one under it.
		local eye = workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position or hole
		for _, one in ghost do
			local part, at = one.part, one.from.CFrame
			local toward = eye - at.Position
			at += (if toward.Magnitude > 1 then toward.Unit else UP) * (one.wide - 0.97) * 1.2
			local u = k((high - at.Position.Y) / math.max(1, high - low)) -- the head goes first
			local size = 1 - 0.9 * u
			part.Size = one.size * size
			if u > 0.001 then
				local away = at.Position - hole
				local turned = CFrame.fromAxisAngle(front, -u * 3.2) * away * (1 - u)
				part.CFrame = CFrame.fromAxisAngle(front, -u * 3.2) * at.Rotation + hole - front * u * 1.5 + turned
			else
				part.CFrame = at
			end
			part.Transparency = if u > 0.97 then 1 else one.clear + (1 - one.clear) * clear
		end
	end

	cast = Fx.start(`Away {event.by}`, event.when, ends + AFTER + 0.5, function(t)
		local root, character = Swap.Root(who), player.Character
		if not root or not character then
			return
		end
		if not set then
			build(root, character)
		end
		local now_ = root.Position
		local over_ = trip.back or ends
		local home = trip.back ~= nil
		local own = Fx.own(player)

		-- The hole behind it
		if funnel then
			local leaving = not home and t > ends - LEAVES
			if leaving or (home and t < over_ + 0.3) then
				local u = if home then 1 - span(t, over_, over_ + 0.28) else over(span(t, ends - LEAVES, ends - 0.05), 1.2)
				if not home then
					local look = root.CFrame.LookVector * FLAT
					hole = now_ + UP * 0.8 - (if look.Magnitude > 0.1 then look.Unit else front) * 0.6
				end
				funnel(hole, front, WIDE * 0.72 * u, t, 0)
			else
				local size = if calm then 0 else WIDE * (if t < 0 then over(span(t, -0.6, -0.3), 1.4) * (1 + 0.12 * soft(span(t, -0.3, 0))) else 1.12 - 0.35 * soft(span(t, 0, 0.5)) - 0.77 * soft(span(t, 0.9, CLOSES)))
				funnel(hole, front, size, t, 0)
			end
		end
		if feeds then
			feeds(t, hole - front * 2)
		end

		-- The body: it shines, is drawn in, and only light comes out again
		local lit = t >= GLOWS and not home
		if lit and not own then
			Swap.Veil(who, t >= GOES)
			if calm then
				pose(function()
					return 0
				end, 1 - soft(span(t, GLOWS, 0)))
			elseif t < 0 then
				pose(function(rank)
					return span(t, GOES + 0.1 * rank, GOES + 0.17 + 0.1 * rank) ^ 1.8
				end, 1 - soft(span(t, GLOWS, GLOWS + 0.1)))
			elseif t < OUT then
				pose(function(rank)
					return 1 - math.min(1.0, over(span(t, 0.1 * (1 - rank), 0.18 + 0.1 * (1 - rank)), 0.6))
				end, 0)
			elseif t > ends - 0.16 then
				pose(function(rank)
					return span(t, ends - 0.16 + 0.05 * rank, ends - 0.05 + 0.05 * rank) ^ 1.6
				end, 0)
			else
				pose(function()
					return 0
				end, 0)
			end
		else
			hideShell(ghost)
			if home or own then
				Swap.Veil(who, false)
			end
		end

		-- What stays of it for a moment where it was
		local moved = before and (now_ - before).Magnitude or 0
		if #traces > 0 and t > OUT and not home and not own and t - last > TRACE and root.AssemblyLinearVelocity.Magnitude > 4 then
			last = t
			local oldest = traces[1]
			for _, one in traces do
				oldest = if one.born < oldest.born then one else oldest
			end
			oldest.born = t
			for _, one in oldest.list do
				one.part.CFrame, one.part.Size = one.from.CFrame, one.size
			end
		end
		for _, one in traces do
			local u = (t - one.born) / FADES
			for _, bit in one.list do
				bit.part.Transparency = if u < 1 then -1.2 + 2.2 * math.sqrt(u) else 1
				bit.part.Color = LIGHT:Lerp(DEEP, math.clamp(u * 1.4, 0, 1))
			end
		end

		-- Through a wall, and through somebody's arms
		if trip.out and not home and before and moved > 0.12 and #rings > 0 then
			if moved < 12 then
				for _, way in { now_ - before, before - now_ } do
					local hit = Fx.ray(if way == now_ - before then before else now_, way)
					if hit then
						ripple(hit.Position + hit.Normal * 0.08, hit.Normal, 8.5, t)
						ripple(hit.Position + hit.Normal * 0.1, hit.Normal, 5, t + 0.12)
						heard("AwRipple", hit.Position, 0.6, 45)
					end
				end
			end
			before = now_
		elseif not before or moved > 0.12 then
			before = now_
		end
		if trip.out and not home then
			for _, body in trip.near do
				if body.Parent then
					local high, wide = Fx.Measure(body)
					local there = body:GetPivot().Position
					if ((there - now_) * FLAT).Magnitude < 2 + (wide or 3) / 2 and math.abs(there.Y - now_.Y) < (high or 6) and (not touched[body] or t - touched[body] > 2) then
						local way = (there - now_) * FLAT
						way = if way.Magnitude > 0.1 then way.Unit else front
						ripple(now_ + way * 0.9 + UP * 0.6, way, 4.5, t)
						ripple(now_ + way * 1.4 + UP * 0.6, way, 6.5, t + 0.1)
						wonders(body, t, 0.15)
						heard("AwRipple", now_, 0.6, 45)
					end
				end
			end
		end
		for _, one in rings do
			local u = span(t, one.born, one.born + 0.75)
			lay(one.disc, one.at, one.front, one.size * (0.12 + 0.88 * out(u, 2.4)), 0, if t < one.born or u >= 1 then 1 else soft(u) ^ 1.5)
		end

		if lamp then
			(lamp.Parent :: Attachment).WorldPosition = if t < 0.1 then hole + front * 1.5 else now_ + UP * 1.2
			local bright = if t < 0 then 2.2 * soft(span(t, -0.6, -0.2)) elseif home then 2 * (1 - span(t, over_, over_ + 0.4)) else 1.1 + 2.4 * (1 - span(t, 0, 0.45))
			lamp.Brightness = bright * (if own then 0.35 else 1) * (if Fx.flashes() then 1 else 0.6) * (0.35 + 0.65 * Fx.dim())
			lamp.Enabled = lamp.Brightness > 0.02
		end
		if view then
			view(t, over_, own)
		end

		Fx.beat(cast, t, -0.6, "open", function()
			heard("AwOpen", hole, 0.8, 70)
			if not calm and not own then -- the air of the room is pulled in
				Fx.throw(Fx.spot(cast, CFrame.lookAlong(hole + front * 5, -front) * A(math.pi / 2, 0, 0)), "AwaySpark", 26, {  LightInfluence = 0, LightEmission = 0.7, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = N(90, 90), Shape = Enum.ParticleEmitterShape.Sphere, Speed = N(14, 24), SpreadAngle = Vector2.new(30, 30), Lifetime = N(0.2, 0.34), Size = Fx.swell(0.3, 1.5, 0.2, 0.5) })
			end
		end)
		Fx.beat(cast, t, GOES, "suck", function()
			heard("AwSuck", hole, 0.9, 80)
		end)
		Fx.beat(cast, t, 0, "hit", function()
			heard("AwHit", hole, 1, 90)
			if calm then
				return
			end
			ripple(hole + front * 0.5, front, 15, t)
			ripple(hole + front * 0.6, front, 10, t + 0.1)
			if not own then
				Fx.throw(Fx.spot(cast, CFrame.lookAlong(hole, front)), "AwaySpark", 34, { LightInfluence = 0, LightEmission = 0.9, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = N(90, 90), EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(55, 55), Speed = N(10, 26), Drag = 3, Lifetime = N(0.35, 0.8), Size = Fx.swell(0.3, 1.3, 0, 0.5) })
			end
		end)
		if not home then
			Fx.beat(cast, t, ends - LEAVES, "opens", function()
				heard("AwOpen", now_, 0.5, 50)
			end)
		end
	end)
	trip = { cast = cast, player = player, out = false, near = {}, back = nil, free = nil, ripple = none, wonder = none }
	trips[event.by] = trip
	table.insert(cast.undo, function()
		if trip.free then
			trip.free()
		end
		if trips[event.by] == trip then
			trips[event.by] = nil
		end
		Swap.Veil(who, false)
	end)
	trip.ripple = function(at: Vector3, t: number)
		if set and #rings > 0 then
			local eye = workspace.CurrentCamera and (workspace.CurrentCamera.CFrame.Position - at) or UP
			ripple(at, if eye.Magnitude > 0.1 then eye.Unit else UP, 9, t)
			ripple(at, if eye.Magnitude > 0.1 then eye.Unit else UP, 5, t + 0.08)
		end
	end
	trip.wonder = function(t: number)
		for i, body in trip.near do
			if (body:GetPivot().Position - event.at).Magnitude < 32 then
				wonders(body, t, 0.35 + 0.5 * roll(cast.seed, i))
			end
		end
	end
end

-- The server has let it go
function GearFxAway.Out(event: any)
	local trip = trips[event.by]
	if not trip or trip.out then
		return
	end
	trip.out, trip.near = true, event.near or {}
	trip.wonder(workspace:GetServerTimeNow() - trip.cast.when)
	if trip.player == Players.LocalPlayer then
		trip.free = passes(trip.player)
		local free = trip.free
		task.delay(math.max(0, (event.stops or event.when + 4) - workspace:GetServerTimeNow()) + 0.7, free) -- should the word of the end never come
	end
end

-- And it has hands again
function GearFxAway.Back(event: any)
	local trip = trips[event.by]
	if not trip then
		return
	end
	if not trip.out then
		Fx.stop(trip.cast.name)
		return
	end
	local t = workspace:GetServerTimeNow() - trip.cast.when
	local at = (event.to or event.at) + UP * 3
	trip.back, trip.cast.ends = t, t + AFTER
	trip.ripple(at, t)
	GearFxAway.Sound("AwBack", at, 0.9, 70)
	if not Fx.calm() then
		Fx.throw(Fx.spot(trip.cast, CF(at)), "AwaySpark", 30, { LightInfluence = 0, LightEmission = 0.9, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = N(90, 90), SpreadAngle = Vector2.new(180, 180), Speed = N(8, 20), Drag = 3.4, Lifetime = N(0.3, 0.7), Size = Fx.swell(0.3, 1.1, 0, 0.5) })
	end
	local free = trip.free
	if free then
		task.delay(0.12, free) -- the server has just put it where nothing is in the way
	end
end

-- The thing from last time comes out of a small hole
function GearFxAway.Spit(event: any)
	local at = (event.to or event.at) + UP * 1.6
	if Fx.far(at) then
		return
	end
	local calm = Fx.calm()
	local funnel: Well?, ring: Disc?
	local cast: Fx.Cast
	cast = Fx.start(`Spits {event.by}`, event.when, 0.8, function(t)
		if calm then
			return
		end
		funnel, ring = funnel or well(cast, true), ring or disc(cast, "AwayRing", 2, 0.9)
		local camera = workspace.CurrentCamera
		local way = if camera then camera.CFrame.Position - at else UP
		way = if way.Magnitude > 0.1 then way.Unit else UP
		;(funnel :: Well)(at, way, 3.6 * keys(t, { 0, 0, 0.12, 1.1, 0.3, 1, 0.6, 0 }), t, 0)
		lay(ring :: Disc, at + way * 0.3, way, 6 * out(span(t, 0.08, 0.6)), 0, span(t, 0.1, 0.6))
	end)
	GearFxAway.Sound("AwSpit", at, 0.8, 50)
end

function GearFxAway.Gone(player: Player)
	local trip = trips[player.UserId]
	if trip then
		Fx.stop(trip.cast.name)
	end
end

return GearFxAway
