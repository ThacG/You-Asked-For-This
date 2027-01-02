--!strict
-- Personal space, see vfx/GearSpace/BRIEF.md. Moment 0 is when the hand is up and everything has to keep its distance.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Client = script.Parent
local Fx = require(Client:WaitForChild("GearFx"))
local Hands = require(Client:WaitForChild("Controllers"):WaitForChild("HandsController"))
local Poses = require(Client:WaitForChild("Poses"))
local Shock = require(Client:WaitForChild("GearFxShock"))

local GearFxSpace = {}

local V, CF, A, N = Vector3.new, CFrame.new, CFrame.Angles, NumberRange.new
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local WHITE, IVORY, BLUE, SAFE, UNDER = Color3.new(1, 1, 1), Color3.fromHex("FFF6E2"), Color3.fromHex("9CCBF2"), Color3.fromHex("FFC93C"), Color3.fromHex("3B2A12")
local BEGINS = 0.85 -- seconds from the press to the blow, which all times before it are made for
local STILL = -0.2 -- nothing moves any more
local SINKS, ENDS = 4.6, 6 -- the floor closes again, and the last of it is gone
local RING = 0.46 -- where the floor breaks, as a share of how far it is felt
local span, soft, out, over, keys = Fx.span, Fx.soft, Fx.out, Fx.over, Fx.keys

local DRAWS = { -- both arms drawn in, as if somebody had come much too close
	Root = CF(0, -0.25, 0.15) * A(0.1, 0.25, 0), Waist = A(0.1, 0.15, 0), Neck = A(0.05, -0.3, 0),
	LeftHip = A(0.35, 0, -0.16), RightHip = A(-0.1, 0, 0.18), LeftKnee = A(-0.5, 0, 0), RightKnee = A(-0.35, 0, 0), LeftAnkle = A(0.15, 0, 0.1), RightAnkle = A(0.3, 0, -0.1),
	LeftShoulder = A(0.55, 0, 0.2), RightShoulder = A(0.5, 0, -0.35), LeftElbow = A(1.7, 0, 0), RightElbow = A(2.1, 0, 0),
} :: Poses.Pose
local HOLDS = { -- one flat hand, straight out
	Root = CF(0, -0.3, -0.1) * A(-0.04, -0.3, 0), Waist = A(0.04, -0.2, 0), Neck = A(0.02, 0.45, 0),
	LeftHip = A(-0.25, 0, -0.26), RightHip = A(0.5, 0, 0.24), LeftKnee = A(-0.35, 0, 0), RightKnee = A(-0.7, 0, 0), LeftAnkle = A(0.35, 0, 0.2), RightAnkle = A(0.15, 0, -0.2),
	LeftShoulder = A(-0.35, 0, -0.35), RightShoulder = A(1.5, 0.1, 0.1), LeftElbow = A(0.5, 0, 0), RightElbow = A(0.05, 0, 0), RightWrist = A(1.25, 0, 0),
} :: Poses.Pose

GearFxSpace.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow

-- Your own hand in the first person: it comes up with the palm to the front, and stays there for a moment.
local function sign(begins: number, pace: number)
	Hands.Sign = function()
		local p = workspace:GetServerTimeNow() - begins
		p = if p < 0 then p / pace else p
		if p < -BEGINS or p > 1.15 then
			return nil
		end
		local up = if p < STILL then 0.35 * soft(span(p, -BEGINS, -0.4)) else 0.35 + 0.65 * out(span(p, STILL, STILL + 0.09), 2.5)
		local push = keys(p, { 0, 0, 0.04, 1, 0.3, 0.25, 0.9, 0 })
		local down = soft(span(p, 0.8, 1.15))
		return { V(0.62, -1.9 + 1.75 * up - 1.9 * down, -2.35 - 0.55 * push), V(0.02, 1, -0.12 - 0.25 * push), V(-1, 0, 0.1) }, nil
	end
end

function GearFxSpace.Cast(event: any)
	if Fx.far(event.at) then
		return
	end
	local calm, heard = Fx.calm(), GearFxSpace.Sound
	local lite = calm or Fx.few(10) < 7 -- a phone
	local radius = event.radius :: number
	local by, me = Players:GetPlayerByUserId(event.by), Players.LocalPlayer
	local mine = me ~= nil and event.by == me.UserId
	local pace = math.max(0.3, event.when - (event.from or event.when - BEGINS)) / BEGINS
	local at = event.at :: Vector3
	local cast: Fx.Cast
	local plates: { Shock.Plate }
	local roller: (number, number, number, number) -> (), second: ((number, number, number, number) -> ())? = nil :: any, nil
	local dome: Part, rays: { Fx.Model }, words: Fx.Model, under: Fx.Model, light: PointLight, cracks: Decal, hole: BasePart
	local hung: { Model } = {}
	local face, tint = V(0, 0, -1), WHITE

	local function build()
		tint = Shock.floor(at, radius * RING * 1.2)
		plates = Shock.ring(cast, at, radius * RING, if calm then 9 elseif lite then 12 else 21, tint)
		roller = Shock.dust(cast, at, tint:Lerp(WHITE, 0.45), lite)
		if not lite then
			second = Shock.dust(cast, at, tint:Lerp(WHITE, 0.65), true)
		end
		hole = Fx.part(cast, "Hole", V(1, 0.05, 1), WHITE, Enum.Material.Fabric)
		hole.Transparency, hole.CFrame = 1, CF(at + UP * 0.05)
		cracks = Fx.picture(hole, "GearCracks", Enum.NormalId.Top)
		dome = Fx.part(cast, "Dome", Vector3.one, BLUE, Enum.Material.ForceField) :: Part
		dome.Shape, dome.Transparency = Enum.PartType.Ball, 1
		rays = {}
		for i = 1, if calm then 0 elseif lite then 1 else 3 do
			rays[i] = Shock.bring(cast, "GearShockRays", V(30, 3, 30), IVORY)
			Shock.plain(rays[i], IVORY, Enum.Material.Neon)
		end
		words, under = Shock.bring(cast, "GearSpaceSign", V(20, 0.05, 20), SAFE), Shock.bring(cast, "GearSpaceSign", V(20, 0.05, 20), UNDER)
		Shock.plain(under, UNDER)
		light = Fx.light(cast, IVORY, math.min(60, radius * 1.8))
	end

	-- Everybody near by hangs in the air for a blink, before they are gone.
	local function hang()
		local map = workspace:FindFirstChild("ContractMap")
		for _, body in if map and not calm then map:GetChildren() else {} do
			if body:IsA("Model") and body:GetAttribute("Creature") and ((body:GetPivot().Position - at) * FLAT).Magnitude < radius and not Fx.Tugs[body] then
				table.insert(hung, body)
			end
		end
	end

	cast = Fx.start(`Space {event.by}`, event.when, ENDS, function(t)
		local p = if t < 0 then t / pace else t
		local root = by and by.Character and by.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if p < 0 and root then -- it goes along until it happens
			local hit = Fx.ray(root.Position, UP * -9)
			at = if hit then hit.Position else root.Position - UP * 3
			face = if (root.CFrame.LookVector * FLAT).Magnitude > 0.1 then (root.CFrame.LookVector * FLAT).Unit else face
		end
		Fx.beat(cast, p, -BEGINS, "in", function()
			heard("SpIn", at, 0.6, 80)
		end)
		if p > -0.45 and not plates then
			build()
			hang()
		elseif not plates then
			return
		end

		-- The held breath: what is near hangs in the air
		for i, body in hung do
			local lift = keys(p, { -0.4, 0, STILL, 1, 0, 1, 0.25, 0 })
			if body.Parent and not Fx.get(`Thrown {Fx.id(body)}`) then
				Fx.Tugs[body] = if p < 0.25 then CF(UP * 1.4 * lift) * A(0.16 * lift * (if i % 2 == 0 then 1 else -1), 0, 0.1 * lift) else nil
			end
		end

		Fx.beat(cast, p, 0, "blow", function()
			heard("SpHit", at, 1, 170)
			for i = 0, 11 do
				local turn = i * math.pi / 6 + 0.2
				local dir = V(math.sin(turn), 0, math.cos(turn))
				local spot = Fx.spot(cast, CFrame.lookAlong(at + dir * radius * RING + UP * 1.5, (dir + UP * 0.35).Unit))
				Shock.burst(cast, spot.WorldCFrame, tint, 1, 3)
				if i % 3 == 0 then
					Fx.throw(spot, "GearScrap", 2, { EmissionDirection = Enum.NormalId.Front, Speed = N(18, 40), Drag = 2.2, SpreadAngle = Vector2.new(40, 40), Acceleration = UP * -9, Lifetime = N(1.3, 2.3), Size = NumberSequence.new(1.2, 0.9) })
				end
			end
		end)
		Fx.beat(cast, p, 0.05, "slabs", function()
			heard("SpSlabs", at, 0.8, 110)
		end)
		Fx.beat(cast, p, 0.5, "sign", function()
			heard("SpSign", at, 0.6, 50)
		end)
		Fx.beat(cast, p, SINKS, "sinks", function()
			heard("SpSink", at, 0.4, 60)
		end)

		-- The thin skin that nobody gets through
		local seen = mine and not calm -- from inside
		local wide = radius * (if calm then RING * soft(span(p, 0, 0.3)) else keys(p, { 0, 0.02, 0.05, 0.30, 0.13, 0.41, 0.34, 0.43, 0.7, 1 }))
		dome.Size, dome.CFrame = Vector3.one * math.max(0.1, wide * 2), CF(at + UP * 1.5)
		dome.Transparency = if p < 0 then 1 else math.max(if seen then 0.35 else 0, keys(p, { 0, 0, 0.13, 0.05, 0.36, 0.3, 0.7, 1 }))
		-- Air is drawn in, and then it all goes the other way
		for i, one in rays do
			if p < 0 then
				local goes = span(p, -0.42 + 0.06 * i, STILL - 0.02)
				Fx.set(one, CF(at + UP * 0.6) * A(0, i * 2.1, 0), V(1, 0.8, 1) * (radius / 13) * (1 - 0.8 * soft(goes)), if goes <= 0 or goes >= 1 then 1 else 0.45)
			else
				local goes = span(p, 0.03 * (i - 1), 0.34 + 0.07 * i)
				Fx.set(one, CF(at + UP * (0.3 + 0.9 * i)) * A(0, i * 2.1, 0), V(1, 0.9, 1) * (radius / 13) * (0.3 + 0.95 * out(goes, 2)), if goes <= 0 or goes >= 1 then 1 else soft(span(goes, 0.55, 1)))
			end
		end
		if p < 0 then
			return
		end

		Shock.stand(plates, p, SINKS, calm)
		local clears = soft(span(p, 1.0, 2.3))
		roller(radius * keys(p, { 0, 0.12, 0.1, 0.56, 0.2, 0.62, 0.9, 0.9, 2.3, 1.04 }), (radius / 26) * keys(p, { 0, 0.3, 0.1, 1.5, 0.22, 1.55, 0.9, 1.05, 2.3, 0.3 }), if calm then math.max(0.4, clears) else clears, p * 0.10)
		if second then -- a lower and paler one that rolls out behind it
			second(radius * keys(p, { 0.05, 0.1, 0.22, 0.5, 1.1, 0.7, 2.6, 0.8 }), (radius / 26) * keys(p, { 0.05, 0.2, 0.25, 0.8, 1.1, 0.6, 2.6, 0.1 }), soft(span(p, 1.3, 2.6)), 0.5 - p * 0.16)
		end
		local dent = radius * RING * 2 / 0.49 * (if calm then 1 else 0.7 + 0.3 * out(span(p, 0, 0.1)))
		hole.Size, hole.CFrame = V(dent, 0.05, dent), CF(at + UP * 0.05)
		cracks.Transparency = 0.15 + 0.85 * soft(span(p, SINKS - 0.6, SINKS + 0.5))

		-- And then the floor says it once more, for those who cannot hear
		local comes, goes = over(span(p, 0.5, 0.72), 1.6), soft(span(p, SINKS + 0.2, SINKS + 1))
		local size = radius * RING * 0.088 * (if calm then 1 else 1.25 - 0.25 * comes)
		local lies = CFrame.lookAlong(at + UP * 0.14, -face) * A(0, if calm then 0 else 0.5 * (1 - comes), 0)
		local clear = if p < 0.5 then 1 else math.max(1 - comes, goes)
		Fx.set(words, lies, V(size, 1, size), math.clamp(clear, 0, 1))
		Fx.set(under, lies * CF(0.1, -0.045, 0.1), V(size, 1, size), math.clamp(clear, 0, 1))

		Fx.knock(light, p, { 0, 3.5, 0.06, 2.4, 0.16, 1.2, 0.4, 0 })
		if mine and not calm then -- the view draws a breath, holds it, and is knocked wide
			Fx.push(keys(p, { 0, -3, 0.05, 6, 0.4, 0 }), keys(p, { 0, 0, 0.05, 0.3, 0.3, 0 }))
		end
	end)
	local poses = RunService.Stepped:Connect(function()
		local p = cast.last / (if cast.last < 0 then pace else 1)
		local character = by and by.Character
		if character and p > -BEGINS and p < 1.1 then
			if p < STILL then
				Poses.apply(character, DRAWS, soft(span(p, -BEGINS, -0.45)))
			else
				Poses.apply(character, HOLDS, soft(span(p, 1.1, 0.8)) * (if p < 0 then out(span(p, STILL, STILL + 0.09), 3) else 1), if p < 0 then DRAWS else nil)
			end
		end
	end)
	if mine then
		sign(event.when, pace)
	end
	table.insert(cast.undo, function()
		poses:Disconnect()
		if mine then
			Hands.Sign = nil
		end
		for _, body in hung do
			if not Fx.get(`Thrown {Fx.id(body)}`) then
				Fx.Tugs[body] = nil
			end
		end
	end)
end

function GearFxSpace.Off(event: any)
	Fx.stop(`Space {event.by}`)
end

return GearFxSpace
