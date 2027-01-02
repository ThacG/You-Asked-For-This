--!strict
-- What moves in the open places although nobody touches it: the stream, the searchlight of the tower, the lighthouse, smoke from the
-- chimneys, spray under the waterfall, fireflies, mist, steam and the clock of the city. Only looks, and nothing of it matters for the game.
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")

local Art = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Art"))
local Obey = require(script.Parent.Parent:WaitForChild("Obey"))
local Sfx = require(script.Parent.Parent:WaitForChild("Sfx"))
local State = require(script.Parent.Parent:WaitForChild("State"))
local Ui = require(script.Parent.Parent:WaitForChild("Ui"))
local Wet = require(script.Parent.Parent:WaitForChild("Wet"))

local OutdoorController = {}

local N, S, K, V = NumberRange.new, NumberSequence.new, NumberSequenceKeypoint.new, Vector3.new
local hex = Color3.fromHex

local function few(): boolean -- phones and people who asked for less movement
	return Ui.calm() or UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

local function emitter(parent: Instance, art: string, rate: number, props: { [string]: any }): ParticleEmitter
	local item = Instance.new("ParticleEmitter") :: any
	item.Texture, item.Rate, item.LightInfluence, item.EmissionDirection = Art.of(`{art}.png`), (if few() then rate * 0.4 else rate) * Obey.look().particles, 0.6, Enum.NormalId.Top
	for key, value in props do
		item[key] = value
	end
	item.Parent = parent
	return item
end

local STEAM = { FlipbookLayout = Enum.ParticleFlipbookLayout.Grid8x8, FlipbookMode = Enum.ParticleFlipbookMode.OneShot }
local function steam(parent: Instance, rate: number, props: { [string]: any }): ParticleEmitter
	for key, value in STEAM :: { [string]: any } do
		props[key] = value
	end
	return emitter(parent, "FxSteam", rate, props)
end

-- Where on a model it happens, in the axes of the model: x to its right side, y up, z out of its front.
type Ray = { part: BasePart, from: Attachment, to: Attachment, beam: Beam, at: Vector3, heading: number, sweep: number?, long: number, dip: number }
local rays: { Ray } = {}
local waters: { { layer: Texture, speed: number, from: number } } = {} -- speed: nothing for a moat, which only rocks. from: so that the pieces of a stream join
local brook: AudioPlayer? -- one sound for the whole stream, heard from several places along it
local hands: { { part: BasePart, at: CFrame, turn: number } } = {} -- of the clock tower. turn: how much of a circle one contract is
local total, tickAt = 0, 0 -- how long the contract is, and when the hands move next
local map: Instance?
local air: { box: Part, flies: ParticleEmitter, mist: ParticleEmitter?, over: number? }? -- over: it hangs so high above your eyes, for rain

local function spot(part: BasePart, at: Vector3): Attachment
	local item = Instance.new("Attachment")
	item.Position, item.Parent = at - (part:GetAttribute("Centre") :: Vector3), part
	return item
end

-- sweep: how far it swings to each side, in radians. Nothing: it goes all the way round.
local function ray(part: BasePart, at: Vector3, heading: number, sweep: number?, long: number, wide: number, dip: number)
	local from, to = spot(part, at), spot(part, at)
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = from, to
	beam.Width0, beam.Width1, beam.FaceCamera, beam.Segments = 1.6, wide, true, 8
	beam.Color, beam.LightEmission, beam.LightInfluence = ColorSequence.new(hex("FFE2A8")), 0.8, 0
	beam.Transparency, beam.Parent = S({ K(0, 0.45), K(0.3, 0.78), K(1, 1) }), part
	table.insert(rays, { part = part, from = from, to = to, beam = beam, at = from.Position, heading = heading, sweep = sweep, long = long, dip = dip })
end

local function chimney(part: BasePart, at: Vector3)
	steam(spot(part, at), 2.2, { Size = S({ K(0, 2.4), K(1, 9) }), Lifetime = N(4, 6), Speed = N(3, 4.5), SpreadAngle = Vector2.new(8, 8), Color = ColorSequence.new(hex("A7B0C4")), Transparency = S({ K(0, 0.55), K(1, 1) }), Acceleration = V(0.7, 0.2, 0) })
end

local LIFE: { [string]: (BasePart) -> () } = {
	RangerTower = function(part)
		ray(part, V(10.6, 33.3, 6.8), math.rad(72), math.rad(34), 110, 26, 0.16)
	end,
	Lighthouse = function(part)
		local high = part.Size.Y * 0.86
		ray(part, V(0, high, 0), 0, nil, 190, 34, 0.1)
		ray(part, V(0, high, 0), math.pi, nil, 190, 34, 0.1)
	end,
	LogCabin = function(part)
		chimney(part, V(-14.9, 27.2, 15.6))
	end,
	RangerHut = function(part)
		chimney(part, V(-3.4, 24, 4))
	end,
	SweetFactory = function(part) -- white puffs of sugar out of the three copper chimneys
		for _, at in { V(-21.6, 38.6, -4), V(9.6, 47, 3), V(18, 37.6, 7) } do
			steam(spot(part, at), 1.6, { Size = S({ K(0, 2.6), K(0.5, 6), K(1, 9) }), Lifetime = N(4, 6), Speed = N(3, 4.5), SpreadAngle = Vector2.new(8, 8), Color = ColorSequence.new(hex("FFF1EA")), Transparency = S({ K(0, 0.25), K(0.6, 0.5), K(1, 1) }), Acceleration = V(1.2, 0.2, 0) })
		end
	end,
	StoneFountain = function(part)
		emitter(spot(part, V(0, 9.8, 0)), "FxSpark", 22, { Size = S(0.36, 0.1), Lifetime = N(0.6, 1), Speed = N(6, 10), SpreadAngle = Vector2.new(24, 24), Acceleration = V(0, -26, 0), Color = ColorSequence.new(hex("E8F8FF")) })
		steam(spot(part, V(0, 3.2, 0)), 1.2, { Size = S({ K(0, 3), K(1, 7) }), Lifetime = N(1.4, 2.2), Speed = N(0.5, 1.5), SpreadAngle = Vector2.new(60, 60), Color = ColorSequence.new(hex("DDF1FA")), Transparency = S({ K(0, 0.8), K(1, 1) }) })
	end,
	Waterfall = function(part)
		for i, x in { -3, 0, 3 } do
			steam(spot(part, V(x, 1.6, 4)), 1.6, { Size = S({ K(0, 2.5), K(1, 6.5) }), Lifetime = N(1.4, 2.2), Speed = N(1.5, 3), SpreadAngle = Vector2.new(35, 35), Color = ColorSequence.new(hex("DDF1FA")), Transparency = S({ K(0, 0.62), K(1, 1) }) })
			emitter(spot(part, V(x, if i == 2 then 9.4 else 1.6, if i == 2 then 0 else 3.8)), "FxSpark", 9, { Size = S(0.34, 0.08), Lifetime = N(0.4, 0.8), Speed = N(4, 8), SpreadAngle = Vector2.new(50, 50), Acceleration = V(0, -24, 0), Color = ColorSequence.new(hex("E8F8FF")) })
		end
	end,
}

local function murmur(part: BasePart)
	local sound = brook
	if not sound then
		sound = Instance.new("AudioPlayer")
		local new = sound :: AudioPlayer
		new.Name, new.Looping, new.Volume = "Brook", true, 0.2 * Sfx.share()
		Art.hear(new, "TideLoop")
		new.Parent = SoundService
		new:Play()
		brook = new
	end
	local mouth, voice, wire = Instance.new("Attachment"), Instance.new("AudioEmitter"), Instance.new("Wire")
	voice:SetDistanceAttenuation({ [0] = 1, [12] = 0.7, [45] = 0 })
	wire.SourceInstance, wire.TargetInstance = sound :: AudioPlayer, voice
	voice.Parent, wire.Parent, mouth.Parent = mouth, mouth, part
end

local function flow(part: BasePart) -- two layers that drift apart, down the stream
	if part:FindFirstChildOfClass("Texture") then -- it streamed out and came back
		return
	end
	local speed, along = (part:GetAttribute("Stream") or 0) :: number, (part:GetAttribute("Along") or 0) :: number
	if speed > 0 and math.round(along / 20) % 2 == 0 then
		murmur(part)
	end
	for i, wide in { 19, 31 } do
		local layer = Instance.new("Texture")
		layer.Texture, layer.Face, layer.StudsPerTileU, layer.StudsPerTileV = Art.of("PlaceSurfaceTideWater.png"), if part:IsA("Part") and part.Shape == Enum.PartType.Cylinder then Enum.NormalId.Right else Enum.NormalId.Top, wide, wide -- a round pond lies on its side
		layer.Transparency, layer.ZIndex, layer.Parent = if i == 1 then 0.76 else 0.84, i, part
		table.insert(waters, { layer = layer, speed = if i == 1 then speed else speed * 0.7, from = along })
	end
end

local function meet(item: Instance)
	if not item:IsA("BasePart") then
		return
	end
	if item:GetAttribute("Stream") or item:GetAttribute("Still") then
		flow(item)
	elseif item:GetAttribute("Steam") then
		steam(item, 1.6, { Size = S({ K(0, 1.6), K(1, 6) }), Lifetime = N(2.4, 3.6), Speed = N(2, 3.4), SpreadAngle = Vector2.new(10, 10), EmissionDirection = Enum.NormalId.Right, Color = ColorSequence.new(hex("D8CCDC")), Transparency = S({ K(0, 0.7), K(1, 1) }) }) -- a lid is a cylinder that lies down
	elseif (item.Name == "Hour" or item.Name == "Minute") and item:GetAttribute("Centre") then
		table.insert(hands, { part = item, at = item.CFrame * CFrame.new(-(item:GetAttribute("Centre") :: Vector3)), turn = if item.Name == "Hour" then 1 / 12 else 1 })
	elseif LIFE[item.Name] and item:GetAttribute("Surface") == "Body" then
		LIFE[item.Name](item)
	end
end

local function breathe(low: boolean?): typeof(air)
	local box = Instance.new("Part")
	box.Name, box.Size, box.Transparency = "NightAir", V(110, 9, 110), 1
	box.Anchored, box.CanCollide, box.CanTouch, box.CanQuery, box.CastShadow, box.Parent = true, false, false, false, false, workspace
	if low then -- a white layer around your knees
		box.Size = V(130, 2, 130)
		return {
			box = box,
			flies = emitter(box, "FxSpark", 3, { Texture = "rbxasset://textures/particles/explosion01_core_main.dds", Size = S({ K(0, 0), K(0.2, 0.34), K(0.5, 0.12), K(0.8, 0.34), K(1, 0) }), Lifetime = N(5, 8), Speed = N(0.5, 1.4), SpreadAngle = Vector2.new(60, 60), Color = ColorSequence.new(hex("8FF0CC")), LightEmission = 1, LightInfluence = 0, Brightness = 2 }),
			mist = steam(box, 7, { Size = S({ K(0, 10), K(1, 20) }), Lifetime = N(7, 10), Speed = N(0.2, 0.6), SpreadAngle = Vector2.new(180, 4), Squash = S(-0.6), Color = ColorSequence.new(hex("B9A9CC")), Transparency = S({ K(0, 1), K(0.3, 0.8), K(0.7, 0.84), K(1, 1) }) }),
		}
	end
	return {
		box = box,
		flies = emitter(box, "FxSpark", 8, { Texture = "rbxasset://textures/particles/explosion01_core_main.dds", Size = S({ K(0, 0), K(0.12, 0.42), K(0.3, 0.12), K(0.48, 0.46), K(0.68, 0.12), K(0.86, 0.42), K(1, 0) }), Lifetime = N(5, 8), Speed = N(0.4, 1.6), SpreadAngle = Vector2.new(180, 180), Color = ColorSequence.new(hex("E4F57A")), LightEmission = 1, LightInfluence = 0, Brightness = 2 }),
		mist = steam(box, 2.4, { Size = S({ K(0, 16), K(1, 30) }), Lifetime = N(7, 10), Speed = N(0.3, 1), SpreadAngle = Vector2.new(180, 10), Color = ColorSequence.new(hex("7F9CC8")), Transparency = S({ K(0, 1), K(0.3, 0.9), K(0.7, 0.92), K(1, 1) }) }),
	}
end

-- Rain over the city. It stops while there is a roof above you.
local dryAt = 0
local function pour(): typeof(air)
	local box = Instance.new("Part")
	box.Name, box.Size, box.Transparency = "NightAir", V(96, 1, 96), 1
	box.Anchored, box.CanCollide, box.CanTouch, box.CanQuery, box.CastShadow, box.Parent = true, false, false, false, false, workspace
	return {
		box = box, over = 30,
		flies = emitter(box, "FxStreak", 600, { EmissionDirection = Enum.NormalId.Bottom, Orientation = Enum.ParticleOrientation.VelocityParallel, Size = S(0.8), Squash = S(-2.8), Lifetime = N(0.42, 0.5), Speed = N(92, 108), SpreadAngle = Vector2.new(1.5, 1.5), Color = ColorSequence.new(hex("BFD0F4")), Transparency = S(0.55), LightInfluence = 0.5, LightEmission = 0.3 }),
	}
end
local function roofed(eye: Vector3): boolean
	local rule = RaycastParams.new()
	rule.FilterType, rule.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { map :: Instance }
	return workspace:Raycast(eye, V(0, 40, 0), rule) ~= nil
end

-- Gulls: a body and two wings that beat for a while and then glide.
type Gull = { body: Part, wings: { Part }, wide: number, high: number, speed: number, phase: number }
local gulls: { Gull } = {}

local function feather(size: Vector3, color: string): Part
	local part = Instance.new("Part")
	part.Name, part.Size, part.Color, part.Material = "Gull", size, hex(color), Enum.Material.SmoothPlastic
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow, part.Parent = true, false, false, false, false, workspace
	return part
end

local function flock()
	for i = 1, if not Obey.look().extras then 0 elseif few() then 3 else 6 do
		gulls[i] = { body = feather(V(0.5, 0.45, 1.9), "FBFBF8"), wings = { feather(V(2.2, 0.12, 0.8), "E8ECEF"), feather(V(2.2, 0.12, 0.8), "E8ECEF") }, wide = 46 + i * 17, high = 44 + i % 3 * 9, speed = 0.16 + i % 4 * 0.025, phase = i * 2.4 }
	end
end

local function glide(t: number)
	local middle = map and map:GetAttribute("Middle") :: CFrame?
	if not middle then
		return
	end
	for _, one in gulls do
		local turn = t * one.speed + one.phase
		local at = middle * CFrame.new(math.cos(turn) * one.wide, one.high + math.sin(t * 0.5 + one.phase) * 3, math.sin(turn) * one.wide * 1.3)
		local ahead = middle * CFrame.new(math.cos(turn + 0.05) * one.wide, one.high + math.sin(t * 0.5 + one.phase) * 3, math.sin(turn + 0.05) * one.wide * 1.3)
		local body = CFrame.lookAt(at.Position, ahead.Position) * CFrame.Angles(0, 0, 0.25)
		local beat = 0.18 + math.max(0, math.sin(t * 0.7 + one.phase)) * math.sin(t * 9 + one.phase) * 0.55
		one.body.CFrame = body
		for i, wing in one.wings do
			local side = if i == 1 then 1 else -1
			wing.CFrame = body * CFrame.new(side * 0.2, 0.1, 0) * CFrame.Angles(0, 0, side * beat) * CFrame.new(side * 1.1, 0, 0)
		end
	end
end

-- The clock shows how much of the contract is left: once around, and both hands stand at twelve when the gate closes.
local function strike()
	local left = State.left()
	total = (map and map:GetAttribute("Lasts") or 0) :: number
	local share = if left and total > 0 then math.min(1, left / total) else 1
	for i = #hands, 1, -1 do
		local one = hands[i]
		if one.part.Parent then
			one.part.CFrame = one.at * CFrame.Angles(0, 0, share * one.turn * 2 * math.pi) * CFrame.new(one.part:GetAttribute("Centre") :: Vector3)
		else
			table.remove(hands, i)
		end
	end
end

local function leave()
	for _, one in gulls do
		one.body:Destroy()
		one.wings[1]:Destroy()
		one.wings[2]:Destroy()
	end
	table.clear(gulls)
	table.clear(rays)
	table.clear(waters)
	if brook then
		brook:Destroy()
		brook = nil
	end
	table.clear(hands)
	total, tickAt = 0, 0
	map = nil
	if air then
		air.box:Destroy()
		air = nil
	end
	Wet.stop()
end

local function enter(new: Instance)
	if new.Name ~= "ContractMap" or new == map or not new:GetAttribute("Open") then
		return
	end
	leave()
	map = new
	if new:GetAttribute("Place") == "Forest" or new:GetAttribute("Place") == "ThemePark" or new:GetAttribute("Place") == "Farm" or new:GetAttribute("Place") == "Castle" or new:GetAttribute("Place") == "Arctic" or new:GetAttribute("Place") == "Circus" or new:GetAttribute("Place") == "Candyland" or new:GetAttribute("Place") == "Volcano" or new:GetAttribute("Place") == "Jungle" or new:GetAttribute("Place") == "Zoo" then
		air = breathe()
	elseif new:GetAttribute("Place") == "Underwater" then
		air = breathe()
		-- What drifts here is pale specks in blue water, not fireflies.
		local sea = air :: any
		sea.flies.Color, sea.mist.Color = ColorSequence.new(Color3.fromHex("BEE8F4")), ColorSequence.new(Color3.fromHex("3A8AB0"))
	elseif new:GetAttribute("Place") == "Graveyard" then
		air = breathe(true)
	elseif new:GetAttribute("Place") == "City" then
		air = pour()
		Wet.start(new, few())
	elseif new:GetAttribute("Place") == "Beach" then
		flock()
	end
	if new:GetAttribute("Place") == "ThemePark" then -- it has rained, and the lamps lie on the paving
		Wet.start(new, few(), true)
	end
	new.DescendantAdded:Connect(meet)
	for _, item in new:GetDescendants() do
		meet(item)
	end
end

function OutdoorController.Start()
	workspace.ChildAdded:Connect(enter)
	workspace.ChildRemoved:Connect(function(old)
		if old == map then
			leave()
		end
	end)
	local now = workspace:FindFirstChild("ContractMap")
	if now then
		enter(now)
	end
	RunService.PreRender:Connect(function()
		if not map then
			return
		end
		local t = workspace:GetServerTimeNow()
		local slow = if Ui.calm() then 0.35 else 1
		if #hands > 0 and t > tickAt then
			tickAt = t + 0.5
			strike()
		end
		for _, one in waters do
			one.layer.OffsetStudsU = if one.speed > 0 then (one.from - t * one.speed * slow) % one.layer.StudsPerTileU else math.sin(t * 0.25 * slow + one.layer.StudsPerTileU) * 1.2
		end
		local night = Lighting.ClockTime > 17.4 or Lighting.ClockTime < 6.6
		for _, one in rays do
			one.beam.Enabled = night
			if night then
				local turn = if one.sweep then one.heading + math.sin(t * 0.22 * slow) * one.sweep else one.heading + t * 0.5 * slow
				one.to.Position = one.at + V(math.sin(turn), -one.dip, math.cos(turn)) * one.long
			end
		end
		glide(t)
		Wet.step(workspace.CurrentCamera.CFrame.Position, t)
		if air then
			local eye = workspace.CurrentCamera.CFrame
			local ahead = eye.LookVector * V(1, 0, 1)
			if air.over then
				air.box.CFrame = CFrame.new(eye.Position + V(0, air.over, 0) + ahead * 26)
				if t > dryAt then
					dryAt = t + 0.3
					air.flies.Enabled = not roofed(eye.Position)
				end
				return
			end
			local low = ((map :: Instance):GetAttribute("FloorY") or 0) :: number
			air.box.CFrame = CFrame.new(V(eye.X, low + air.box.Size.Y / 2 + 0.5, eye.Z) + (if ahead.Magnitude > 0.1 then ahead.Unit * 34 else Vector3.zero))
		end
	end)
end

return OutdoorController
