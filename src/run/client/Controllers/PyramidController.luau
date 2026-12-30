--!strict
-- Shows what PyramidService decides in the desert's pyramid: stones that slide and sink, the light from mirror to mirror, darts, and sand
-- that comes down once somebody took the cat. The sizes are in shared/Tomb. Nothing of it is drawn from far away.
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Client = script.Parent.Parent
local Art = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Art"))
local Fx = require(Client:WaitForChild("Fx"))
local Props = require(Client:WaitForChild("Props"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Weather = require(Client:WaitForChild("Weather"))
local Tomb = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Tomb"))

local PyramidController = {}

local V = Vector3.new
local FAR = 105 -- the room is not drawn from further away than this, its walls hide it
local LIGHT, HOT, OCHRE = Color3.fromHex("FFE9B0"), Color3.fromHex("FFC24A"), Color3.fromHex("DDA868")
local FALLS = { V(-12, 16.5, 6), V(10, 16.5, -1), V(-6, 16.5, -12), V(16, 16.5, -17), V(-17, 16.5, -20), V(3, 16.5, 14) } -- where the sand comes through
local random = Random.new()

-- A group of parts that moves as one: from where it stood to goal, in the group's own words.
type Slide = { folder: Folder, about: CFrame, base: { [BasePart]: CFrame }, now: CFrame, from: CFrame, goal: CFrame, at: number, lasts: number, style: Enum.EasingStyle }
type Site = { folder: Folder, at: CFrame, slides: { [string]: Slide }, near: boolean, beams: Folder, hidden: { [BasePart]: number }, sand: { Instance }, links: { RBXScriptConnection } }
local site: Site?

local function world(now: Site, spot: Vector3): Vector3
	return now.at * spot
end

local function slide(now: Site, name: string, about: Vector3): Slide?
	local folder = now.folder:FindFirstChild(name)
	if not folder then
		return nil
	end
	local new: Slide = { folder = folder :: Folder, about = now.at * CFrame.new(about), base = {}, now = CFrame.identity, from = CFrame.identity, goal = CFrame.identity, at = 0, lasts = 0, style = Enum.EasingStyle.Quad }
	for _, part in folder:GetChildren() do
		if part:IsA("BasePart") then
			new.base[part] = new.about:ToObjectSpace(part.CFrame)
		end
	end
	now.slides[name] = new
	return new
end

local function go(now: Site, name: string, goal: CFrame, lasts: number, style: Enum.EasingStyle?)
	local one = now.slides[name]
	if one then
		one.from, one.goal, one.at, one.lasts, one.style = one.now, goal, os.clock(), lasts, style or Enum.EasingStyle.Quad
	end
end

local function draw(one: Slide)
	if one.lasts == 0 then
		return
	end
	local share = math.clamp((os.clock() - one.at) / one.lasts, 0, 1)
	one.now = one.from:Lerp(one.goal, TweenService:GetValue(share, one.style, Enum.EasingDirection.InOut))
	for part, base in one.base do
		part.CFrame = one.about * one.now * base
	end
	if share >= 1 then
		one.lasts = 0
	end
end

-- Light -----------------------------------------------------------------------------------------------------------

local function ray(now: Site, from: Vector3, to: Vector3, wide: number, clear: number)
	local a, b = world(now, from), world(now, to)
	local part = Instance.new("Part")
	part.Name, part.Shape, part.Material, part.Color = "Ray", Enum.PartType.Cylinder, Enum.Material.Neon, LIGHT
	part.Size, part.Transparency = V((b - a).Magnitude, wide, wide), clear
	part.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
	part.Parent = now.beams
end

local function shine(now: Site)
	now.beams:ClearAllChildren()
	ray(now, Tomb.Shaft, Tomb.Upper, 2.6, 0.72)
	ray(now, Tomb.Shaft, Tomb.Upper, 0.8, 0.35)
	local both = true
	for i, mirror in Tomb.Mirrors do
		local turns = now.folder:GetAttribute(`Turn{i}`) or 0
		local way, far = Tomb.beam(i, turns)
		both = both and turns == 0
		for wide, clear in { [0.26] = 0.2, [0.9] = 0.8 } do
			ray(now, Tomb.Upper, mirror, wide, clear)
			ray(now, mirror, mirror + way * far, wide, clear)
		end
		-- The glass looks halfway between where the light comes from and where it goes.
		local face = ((Tomb.Upper - mirror).Unit + way).Unit
		go(now, `Mirror{i}`, CFrame.Angles(0, math.atan2(face.X, face.Z), 0), 0.45, Enum.EasingStyle.Back)
	end
	if both then
		local glow = Instance.new("Part")
		glow.Name, glow.Shape, glow.Material, glow.Color, glow.Transparency = "Glow", Enum.PartType.Cylinder, Enum.Material.Neon, HOT, 0.25
		glow.Size, glow.CFrame = V(0.3, 4.4, 4.4), now.at * CFrame.new(Tomb.Sun) * CFrame.Angles(0, math.pi / 2, 0)
		glow.Anchored, glow.CanCollide, glow.CanTouch, glow.CanQuery, glow.CastShadow, glow.Parent = true, false, false, false, false, now.beams
		Props.lamp(glow, HOT, 34, 2.4)
	end
end

-- Darts -----------------------------------------------------------------------------------------------------------

local function shoot(now: Site, row: number, wait: number)
	local z = Tomb.Rows[row]
	Sfx.at(world(now, V(0, 1, z)), "LeverPull", 0.8, 70, 1.5)
	task.delay(math.max(0, wait - 0.12), function()
		if site ~= now or not now.near then
			return
		end
		Sfx.at(world(now, V(0, 3, z)), "NinjaStar", 0.9, 90, 0.9)
		for i = 1, 6 do
			local side, y, off = if i % 2 == 0 then 1 else -1, 1.6 + i * 0.7, random:NextNumber(-1, 1)
			local dart = Props.plain(V(0.16, 0.16, 2.6), Color3.fromHex("8B5A34"))
			local tip = Props.plain(V(0.3, 0.3, 0.7), Color3.fromHex("C9D0D2"))
			tip.Material = Enum.Material.Metal
			local a, b = world(now, V(side * (Tomb.Wide - 2.4), y, z + off)), world(now, V(-side * (Tomb.Wide - 2.6), y - 0.4, z + off))
			local look = CFrame.lookAt(a, b)
			for part, back in { [dart] = 0, [tip] = -1.6 } :: { [Part]: number } do
				part.CFrame = look * CFrame.new(0, 0, back)
				TweenService:Create(part, TweenInfo.new(0.3, Enum.EasingStyle.Linear), { CFrame = look.Rotation + b + look.LookVector * -back }):Play()
				Debris:AddItem(part, 1.6)
			end
		end
	end)
end

-- Sand ------------------------------------------------------------------------------------------------------------

local function fall(now: Site, since: number)
	if since > 60 then
		return
	end
	Sfx.at(world(now, V(0, 12, 0)), "SurpriseRumble", 1, 160, 0.8)
	local few = GuiService.ReducedMotionEnabled
	for i, spot in FALLS do
		task.delay(math.max(0, i * 0.7 - since), function()
			if site ~= now then
				return
			end
			local hole = Props.plain(V(1.6, 0.2, 1.6), OCHRE)
			hole.Transparency, hole.CFrame = 1, now.at * CFrame.new(spot)
			for art, look in {
				SandClod = { Rate = 60, Size = NumberSequence.new(0.35, 0.2), Lifetime = NumberRange.new(0.85, 1), Speed = NumberRange.new(4, 8), SpreadAngle = Vector2.new(5, 5), Acceleration = V(0, -34, 0) },
				SandBank = { Rate = 9, Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.6), NumberSequenceKeypoint.new(1, 6) }), Lifetime = NumberRange.new(0.9, 1.2), Speed = NumberRange.new(12, 16), SpreadAngle = Vector2.new(3, 3), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) }) },
			} :: { [string]: { [string]: any } } do
				local item = Instance.new("ParticleEmitter") :: any
				item.Texture, item.EmissionDirection, item.Color, item.LightInfluence = Art.of(`{art}.png`), Enum.NormalId.Bottom, ColorSequence.new(OCHRE), 0.7
				for key, value in look do
					item[key] = value
				end
				item.Rate *= if few then 0.4 else 1
				item.Parent = hole
			end
			table.insert(now.sand, hole)
			Sfx.at(hole.Position, "SandDig", 0.7, 60, 0.7)
		end)
	end
	-- The pit fills up, from the bottom to just under the spikes' tips.
	local drift = Props.plain(V(Tomb.Wide * 2, 1, Tomb.Front - Tomb.Back), OCHRE)
	drift.Material = Enum.Material.Sand
	local low, high = now.at * CFrame.new(0, Tomb.Pit - 0.6, -4), now.at * CFrame.new(0, Tomb.Pit + 4, -4)
	drift.CFrame = low
	TweenService:Create(drift, TweenInfo.new(Tomb.Shut, Enum.EasingStyle.Linear), { CFrame = high }):Play()
	table.insert(now.sand, drift)
	table.insert(now.sand, Props.plain(V(0.1, 0.1, 0.1), OCHRE))
end

-- Everything ------------------------------------------------------------------------------------------------------

local function dust(now: Site, spots: { Vector3 }, strength: number)
	for _, spot in spots do
		Fx.Step(world(now, spot), strength)
	end
end

local function leave()
	local old = site
	site = nil
	Weather.Inside = 0
	if old then
		for _, link in old.links do
			link:Disconnect()
		end
		for _, item in old.sand do
			item:Destroy()
		end
		old.beams:Destroy()
	end
end

-- The room has been open a while when somebody joins late, so the first look is without noise.
local function enter(folder: Instance)
	leave()
	local at = folder:GetAttribute("At") :: CFrame?
	if not at or not folder:IsA("Folder") then
		return
	end
	local beams = Instance.new("Folder")
	beams.Name, beams.Parent = "TombLight", workspace
	local now: Site = { folder = folder, at = at, slides = {}, near = true, beams = beams, hidden = {}, sand = {}, links = {} }
	site = now
	slide(now, "Door", Tomb.Door)
	slide(now, "Bars", V(0, 0, Tomb.Rim))
	slide(now, "Cage", Tomb.Idol)
	for i = 1, 2 do
		slide(now, `Pot{i}`, Tomb.Pots[i])
		slide(now, `Mirror{i}`, V(Tomb.Mirrors[i].X, Tomb.High, Tomb.Mirrors[i].Z))
	end
	for i = 1, 9 do
		slide(now, `Stone{i}`, V(0, 0, 0))
	end
	local function on(name: string, act: (any, boolean) -> ())
		table.insert(now.links, folder:GetAttributeChangedSignal(name):Connect(function()
			act(folder:GetAttribute(name), true)
		end))
		local value = folder:GetAttribute(name)
		if value ~= nil then
			act(value, false)
		end
	end
	on("Door", function(open, loud)
		go(now, "Door", if open then CFrame.new(0, -11.7, 0) else CFrame.identity, if not loud then 0.01 elseif open then 1.7 else 0.9, if open then Enum.EasingStyle.Quad else Enum.EasingStyle.Bounce)
		if loud then
			Sfx.at(world(now, Tomb.Door), "StatueScrape", 1, 120, 0.7)
			dust(now, { V(-3, 0, 31.5), V(3, 0, 31.5), V(0, 0, 28.6) }, 0.6)
		end
	end)
	on("Bars", function(_, loud)
		go(now, "Bars", CFrame.new(0, 12.4, 0), if loud then 1.3 else 0.01)
		if loud then
			Sfx.at(world(now, V(0, 5, Tomb.Rim)), "GateSlam", 0.9, 110, 0.8)
		end
	end)
	on("Cage", function(_, loud)
		go(now, "Cage", CFrame.new(0, -9.4, 0), if loud then 1.6 else 0.01)
		if loud then
			Sfx.at(world(now, Tomb.Idol), "StatueScrape", 0.8, 90, 1.1)
			Sfx.at(world(now, Tomb.Idol), "SurpriseChime", 0.8, 90)
			dust(now, { Tomb.Idol + V(-2.6, 0, 2.6), Tomb.Idol + V(2.6, 0, 2.6) }, 0.5)
		end
	end)
	for i = 1, 2 do
		on(`Pot{i}`, function(_, loud)
			local way = Tomb.Plates[i] - Tomb.Pots[i]
			go(now, `Pot{i}`, CFrame.new(way + V(0, 0.35, 0)), if loud then Tomb.Slide else 0.01)
			if loud then
				Sfx.at(world(now, Tomb.Pots[i]), "StatueScrape", 0.7, 70, 1.5)
				dust(now, { Tomb.Pots[i] }, 0.35)
			end
		end)
		on(`Plate{i}`, function(down, loud)
			if loud then
				Sfx.at(world(now, Tomb.Plates[i]), "LeverPull", 0.7, 60, if down then 0.8 else 1.1)
			end
		end)
		on(`Turn{i}`, function(_, loud)
			shine(now)
			if loud then
				Sfx.at(world(now, Tomb.Mirrors[i]), "LeverPull", 0.6, 60, 1.2)
			end
		end)
	end
	for i = 1, 9 do
		on(`Stone{i}`, function(_, loud)
			if loud then
				go(now, `Stone{i}`, CFrame.new(0, -0.35, 0), 0.12)
				task.delay(1.6, function()
					if site == now then
						go(now, `Stone{i}`, CFrame.identity, 0.6)
					end
				end)
			end
		end)
	end
	on("Volley", function(value: Vector3, loud)
		if loud then
			shoot(now, math.round(value.X), value.Z)
		end
	end)
	on("FallAt", function(value)
		fall(now, workspace:GetServerTimeNow() - value)
	end)
end

local function show(now: Site, near: boolean)
	now.near = near
	for _, part in now.folder:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency < 1 then
			part.LocalTransparencyModifier = if near then 0 else 1
		elseif part:IsA("Light") then
			part.Enabled = near
		end
	end
	for _, part in now.beams:GetChildren() do
		(part :: BasePart).LocalTransparencyModifier = if near then 0 else 1
	end
end

local flames: { [BasePart]: ParticleEmitter } = {}
local function burn(part: Instance)
	if part:IsA("BasePart") and not flames[part] then
		local big = part:GetAttribute("Big") ~= nil
		flames[part] = Props.flames(part, if big then 3.4 else 1.9, if big then 9 else 6)
		part.Destroying:Once(function()
			flames[part] = nil
		end)
	end
end

function PyramidController.Start()
	for tag, add in { Tomb = enter, TombFire = burn } :: { [string]: (Instance) -> () } do
		CollectionService:GetInstanceAddedSignal(tag):Connect(function(item)
			task.defer(add, item)
		end)
		for _, item in CollectionService:GetTagged(tag) do
			task.defer(add, item)
		end
	end
	CollectionService:GetInstanceRemovedSignal("Tomb"):Connect(function(item)
		if site and site.folder == item then
			leave()
		end
	end)
	local wait = 0
	RunService.PreRender:Connect(function(dt)
		local now = site
		if not now then
			return
		end
		for _, one in now.slides do
			draw(one)
		end
		wait += dt
		if wait > 0.25 then
			wait = 0
			local eye = now.at:PointToObjectSpace(workspace.CurrentCamera.CFrame.Position)
			local near = eye.Magnitude < FAR
			Weather.Inside = if math.abs(eye.X) < Tomb.Wide and eye.Y < Tomb.Roof + 6 then math.clamp((Tomb.Door.Z - eye.Z) / 9, 0, 1) else 0
			if eye.Z < Tomb.Back then
				Weather.Inside = 0
			end
			if near ~= now.near then
				show(now, near)
			end
			for part, flame in flames do
				flame.Enabled = near or part:GetAttribute("Big") ~= nil
			end
		end
	end)
end

return PyramidController
