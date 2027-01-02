--!strict
-- The wet streets of the city and the paving of the theme park: every lamp lies on the ground as a long streak that points at whoever looks, and lights the slabs around it.
-- Only the nearest ones are drawn, from a small pool that moves along. Only looks, only on this client.
local Art = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Art"))

local Wet = {}

local FLAT = Vector3.new(1, 0, 1)
local LIFT = 0.52 -- where there are puddles, a streak lies on top of them
-- It fades towards both ends, so that nothing on the paving has an edge
local FAINT = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(0.25, 0.25), NumberSequenceKeypoint.new(0.6, 0.5), NumberSequenceKeypoint.new(1, 1) })
local FAR = 130 -- further away a streak is only a few pixels
local LAMPS: { [string]: string } = { OldStreetLamp = "FFB060", CallBox = "FF9A48", BulbLamp = "FFB257" }

type Streak = { from: Attachment, to: Attachment, beam: Beam, light: PointLight?, lamp: BasePart? }
local pool: { Streak } = {}
local lamps: { BasePart } = {}
local home: Part?
local map: Instance?
local nextLook, nextPick = 0, 0

local function streak(parent: Instance, damp: boolean): Streak
	local from, to = Instance.new("Attachment"), Instance.new("Attachment")
	from.Parent, to.Parent = parent, parent
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1, beam.FaceCamera, beam.Segments = from, to, false, 6
	beam.Width0, beam.Width1, beam.Texture, beam.TextureMode = 3.6, 4.4, Art.of("FxGleam.png"), Enum.TextureMode.Stretch
	beam.LightEmission, beam.LightInfluence, beam.Brightness, beam.Enabled = 1, 0, 2.6, false
	beam.Transparency = if damp then FAINT else NumberSequence.new(0.05)
	beam.Parent = parent
	if damp then -- its lamps light the ground themselves
		return { from = from, to = to, beam = beam, light = nil, lamp = nil }
	end
	local light = Instance.new("PointLight")
	light.Range, light.Brightness, light.Shadows, light.Enabled = 24, 1.1, false, false
	light.Parent = Instance.new("Attachment", parent)
	return { from = from, to = to, beam = beam, light = light, lamp = nil }
end

function Wet.start(new: Instance, few: boolean, damp: boolean?) -- damp: only the streaks, and fainter
	Wet.stop()
	local part = Instance.new("Part")
	part.Name, part.Size, part.Transparency, part.CFrame = "WetStreet", Vector3.one, 1, CFrame.identity
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
	part.Parent = workspace
	home, map, nextLook, nextPick = part, new, 0, 0
	for _ = 1, if few then 5 else 12 do
		table.insert(pool, streak(part, damp == true))
	end
end

function Wet.stop()
	if home then
		home:Destroy()
	end
	table.clear(pool)
	table.clear(lamps)
	home, map = nil, nil
end

-- A lamp that was knocked over or is gone shines no more.
local function stands(lamp: BasePart): boolean
	return lamp.Parent ~= nil and lamp.CFrame.UpVector.Y > 0.9
end

function Wet.step(eye: Vector3, t: number)
	if not map then
		return
	end
	if t > nextLook then -- far streets stream in later
		nextLook = t + 3
		table.clear(lamps)
		for _, item in map:GetDescendants() do
			if LAMPS[item.Name] and item:IsA("Part") and not item:GetAttribute("Dry") then -- dry: it stands on grass
				table.insert(lamps, item)
			end
		end
	end
	if t > nextPick then
		nextPick = t + 0.3
		local near: { { lamp: BasePart, far: number } } = {}
		for _, lamp in lamps do
			local far = ((lamp.Position - eye) * FLAT).Magnitude
			if far < FAR and stands(lamp) then
				table.insert(near, { lamp = lamp, far = far })
			end
		end
		table.sort(near, function(a, b)
			return a.far < b.far
		end)
		for i, one in pool do
			local lamp = near[i] and near[i].lamp
			one.lamp, one.beam.Enabled = lamp, lamp ~= nil
			if one.light then
				one.light.Enabled = lamp ~= nil
			end
			if lamp then
				local color = Color3.fromHex(LAMPS[lamp.Name])
				one.beam.Color = ColorSequence.new(color)
				if one.light then
					one.light.Color = color
				end
			end
		end
	end
	for _, one in pool do
		local lamp = one.lamp
		if lamp then
			local foot = lamp.Position - Vector3.yAxis * (lamp.Size.Y / 2 - (if one.light then 0.22 else LIFT))
			local way = (eye - foot) * FLAT
			local far = way.Magnitude
			if far > 1 then
				way = way.Unit
				local side = way:Cross(Vector3.yAxis)
				one.from.WorldCFrame = CFrame.fromMatrix(foot, way, side)
				one.to.WorldCFrame = CFrame.fromMatrix(foot + way * math.clamp(far * 0.7, 3, 30), way, side)
				if one.light then
					(one.light.Parent :: Attachment).WorldPosition = foot + Vector3.yAxis * (lamp.Size.Y - 2) + way * 1.5
				end
			end
		end
	end
end

return Wet
