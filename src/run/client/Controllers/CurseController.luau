--!strict
-- What flies, floats and grows on people when one of the odd monsters attacks: bones that come back, a cloud of bats, a saucer, a bandage,
-- flasks, cannonballs, smoke, throwing stars, frog hats and the pirate's chest. SurpriseController marks the floor below them.
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Client = script.Parent.Parent
local Fx = require(Client:WaitForChild("Fx"))
local MoodController = require(script.Parent:WaitForChild("MoodController"))
local Sfx = require(Client:WaitForChild("Sfx"))

local CurseController = {}

type Piece = { part: BasePart, at: CFrame }
type Prop = { pieces: { Piece }, scale: number }
type Flight = { zone: BasePart, kind: string, lands: number, over: number, from: Vector3, to: Vector3, radius: number, props: { Prop }, strip: BasePart?, down: boolean, seed: number }
type Saucer = { ship: Prop, cone: BasePart, light: SpotLight, at: Vector3, high: number }
local flights: { [Instance]: Flight } = {}
local saucers: { [Instance]: Saucer } = {}
local hats: { [Player]: { hat: Prop, croakAt: number } } = {}
local chests: { [Instance]: Prop } = {}
local art: Folder

local MINT, VIOLET, CLOTH = Color3.fromHex("65F5BE"), Color3.fromHex("9A5CFF"), Color3.fromHex("F0E4CB")
local HOVER = 7.2 -- how high the saucer floats

local function plain(size: Vector3, color: Color3, shape: Enum.PartType?): Part
	local part = Instance.new("Part")
	part.Size, part.Color, part.Material, part.Shape = size, color, Enum.Material.SmoothPlastic, shape or Enum.PartType.Block
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
	part.Parent = art
	return part
end

-- One of the loose models, or a ball that stands in for it.
local function prop(name: string, scale: number, color: Color3): Prop
	local pieces: { Piece } = {}
	local folder = ReplicatedStorage:FindFirstChild("CreaturePieces")
	for _, ready in if folder then folder:GetChildren() else {} do
		if ready.Name == name then
			local part = ready:Clone() :: BasePart
			part.Size *= scale
			part.CastShadow, part.Parent = false, art
			table.insert(pieces, { part = part, at = CFrame.new((ready:GetAttribute("Centre") :: Vector3) * scale) })
		end
	end
	if #pieces == 0 then
		table.insert(pieces, { part = plain(Vector3.one * 1.4 * scale, color, Enum.PartType.Ball), at = CFrame.identity })
	end
	return { pieces = pieces, scale = scale }
end

local function put(item: Prop, at: CFrame?)
	for _, piece in item.pieces do
		piece.part.CFrame = if at then at * piece.at else CFrame.new(0, -500, 0)
	end
end

local function drop(item: Prop)
	for _, piece in item.pieces do
		piece.part:Destroy()
	end
end

local function near(at: Vector3, far: number): number
	return math.clamp(1 - (workspace.CurrentCamera.CFrame.Position - at).Magnitude / far, 0, 1)
end

local function puffs(at: Vector3, count: number, size: number)
	for i = 1, count do
		Fx.Step(at + Vector3.new(math.sin(i * 2.4), 0.5 * i, math.cos(i * 2.4)), size)
	end
end

-- Coloured drops that jump out of a spot and shrink.
local function burst(at: Vector3, color: Color3, count: number, wide: number)
	for i = 1, count do
		local ball = plain(Vector3.one * (0.5 + i % 3 * 0.3), color, Enum.PartType.Ball)
		ball.Material, ball.Transparency = Enum.Material.Neon, 0.2
		ball.CFrame = CFrame.new(at + Vector3.yAxis * 0.4)
		local turn = i * 2.4
		local goal = at + Vector3.new(math.sin(turn) * wide * (0.4 + i % 4 * 0.2), 1.4 + i % 3, math.cos(turn) * wide * (0.4 + i % 4 * 0.2))
		TweenService:Create(ball, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = CFrame.new(goal), Size = Vector3.one * 0.05, Transparency = 1 }):Play()
		Debris:AddItem(ball, 0.6)
	end
end

local function along(from: Vector3, to: Vector3, part: number, high: number): Vector3 -- a throw
	return from:Lerp(to, part) + Vector3.yAxis * math.sin(part * math.pi) * high
end

-- How each of them flies. t: 0 when it leaves, 1 when it arrives. now: the clock, for everything that spins.
type Look = { count: number, name: string, scale: number, color: Color3, fly: (Flight, number, number) -> (), start: ((Flight) -> ())?, land: ((Flight) -> ())?, early: number? } -- early: seconds in the air before it lands
local looks: { [string]: Look } = {}
looks.Bone = {
	count = 1, name = "SkeletonHand", scale = 1, color = CLOTH,
	fly = function(one, t, now)
		put(one.props[1], CFrame.new(one.from:Lerp(one.to, t) + Vector3.yAxis * 2.7) * CFrame.Angles(0, now * 17, 0.25))
	end,
}
looks.Bats = {
	count = 11, name = "VampireBat", scale = 0.85, color = Color3.fromHex("373248"),
	fly = function(one, t, now)
		local way = CFrame.lookAt(one.from, one.to)
		local long = (one.to - one.from).Magnitude
		for i, bat in one.props do
			local lag = (i - 6) * 0.55
			local swing = now * 9 + i * 1.7
			local at = way * CFrame.new(math.sin(i * 2.4) * 2.3 + math.sin(swing) * 0.6, 2.4 + math.cos(i * 1.9) * 1.7 + math.sin(swing * 1.4) * 0.5, -math.clamp(t * long + lag, 0, long))
			put(bat, at * CFrame.Angles(math.sin(now * 38 + i) * 0.45, math.pi, math.sin(now * 31 + i * 2) * 0.5))
		end
	end,
	land = function(one)
		puffs(one.to, 4, 0.8)
	end,
}
looks.Star = {
	count = 1, name = "NinjaStar", scale = 1.1, color = Color3.fromHex("D3D8DC"),
	start = function(one)
		if one.seed % 3 < 1.01 then -- one sound for three stars
			Sfx.at(one.from + Vector3.yAxis * 3, "NinjaStar", 0.6, 100)
		end
	end,
	fly = function(one, t, now)
		put(one.props[1], CFrame.new(one.from:Lerp(one.to, t) + Vector3.yAxis * 3) * CFrame.Angles(0.15, now * 32, 0))
	end,
}
looks.Wrap = {
	count = 1, name = "MummyRoll", scale = 1, color = CLOTH,
	start = function(one)
		one.strip = plain(Vector3.new(0.7, 0.06, 0.1), CLOTH)
	end,
	fly = function(one, t)
		local out = if t < 0.3 then t / 0.3 else 1 - (t - 0.3) / 0.7 -- there and back
		local from, to = one.from + Vector3.yAxis * 2.8, one.from:Lerp(one.to, out) + Vector3.yAxis * 2.6
		local strip = one.strip :: BasePart
		local long = math.max(0.1, (to - from).Magnitude)
		strip.Size, strip.CFrame = Vector3.new(0.75, 0.06, long), CFrame.lookAt((from + to) / 2, to + Vector3.xAxis * 0.001) * CFrame.Angles(0, 0, t * 5)
		put(one.props[1], CFrame.lookAt(to, to + (to - from) + Vector3.xAxis * 0.001))
	end,
}
looks.Brew = {
	count = 1, name = "WitchFlask", scale = 1.1, color = VIOLET, early = 0.8,
	fly = function(one, t, now)
		put(one.props[1], CFrame.new(along(one.from + Vector3.yAxis * 4, one.to + Vector3.yAxis * 0.6, t, 5)) * CFrame.Angles(now * 8, 0, now * 3))
	end,
	land = function(one)
		Sfx.at(one.to, "FlaskSmash", 0.9, 110, 0.95 + one.seed % 1 * 0.12)
		burst(one.to, VIOLET, 14, one.radius)
		local pool = plain(Vector3.new(0.1, one.radius * 1.7, one.radius * 1.7), VIOLET, Enum.PartType.Cylinder)
		pool.CFrame, pool.Material, pool.Transparency = CFrame.new(one.to + Vector3.yAxis * 0.08) * CFrame.Angles(0, 0, math.pi / 2), Enum.Material.Neon, 0.35
		TweenService:Create(pool, TweenInfo.new(1.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1, Size = Vector3.new(0.1, one.radius, one.radius) }):Play()
		Debris:AddItem(pool, 1.7)
	end,
}
looks.Ball = {
	count = 1, name = "PirateBall", scale = 1.15, color = Color3.fromHex("2A313B"), early = 0.75,
	fly = function(one, t, now)
		put(one.props[1], CFrame.new(along(one.from + Vector3.yAxis * 4, one.to + Vector3.yAxis * 0.9, t, 5.5)) * CFrame.Angles(now * 6, now * 2, 0))
	end,
	land = function(one)
		Sfx.at(one.to, "SurpriseCrash", 0.9, 170, 0.85 + one.seed % 1 * 0.2)
		Fx.Step(one.to, 1.2, true)
		Fx.Chips(one.to + Vector3.yAxis, Vector3.yAxis)
		puffs(one.to, 3, 1.1)
		burst(one.to, Color3.fromHex("FF9A3C"), 8, one.radius * 0.7)
		MoodController.Thump(near(one.to, 70))
	end,
}
looks.Ambush = {
	count = 0, name = "", scale = 1, color = CLOTH, early = 1,
	fly = function(one, _, now) -- smoke that gathers where it will stand
		if now > one.seed then
			one.seed = now + 0.13
			Fx.Step(one.to + Vector3.new(math.sin(now * 9) * 1.4, 0.4, math.cos(now * 9) * 1.4), 0.7)
		end
	end,
	land = function(one)
		puffs(one.to, 5, 1)
	end,
}
looks.Abduct = {
	count = 0, name = "", scale = 1, color = MINT, early = 0.01,
	fly = function() end,
	land = function(one)
		Sfx.at(one.to + Vector3.yAxis * 3, "SaucerBeam", 1, 150)
		local beam = plain(Vector3.new(HOVER, one.radius * 1.9, one.radius * 1.9), MINT, Enum.PartType.Cylinder)
		beam.CFrame, beam.Material, beam.Transparency = CFrame.new(one.to + Vector3.yAxis * HOVER / 2) * CFrame.Angles(0, 0, math.pi / 2), Enum.Material.Neon, if GuiService.ReducedMotionEnabled then 0.75 else 0.45
		TweenService:Create(beam, TweenInfo.new(0.7), { Transparency = 1, Size = Vector3.new(HOVER, 0.4, 0.4) }):Play()
		Debris:AddItem(beam, 0.75)
		burst(one.to, MINT, 10, one.radius * 0.8)
	end,
}

local function add(zone: Instance)
	local look = if zone:IsA("BasePart") then looks[zone:GetAttribute("Kind") :: string] else nil
	if not look or flights[zone] then
		return
	end
	local part = zone :: BasePart
	local lands = part:GetAttribute("Lands") :: number
	local lasts, to = part:GetAttribute("Lasts") :: number?, part:GetAttribute("To") :: Vector3?
	local one: Flight = {
		zone = part, kind = part:GetAttribute("Kind") :: string, lands = lands - (if to then 0 else look.early or 0), over = if to then lands + (lasts or 0.45) else lands,
		from = if to then part.Position else (part:GetAttribute("From") or part.Position) :: Vector3, to = to or part.Position, radius = part:GetAttribute("Radius") :: number, props = {}, strip = nil, down = false, seed = math.random() * 100,
	}
	for _ = 1, look.count do
		local item = prop(look.name, look.scale, look.color)
		put(item)
		table.insert(one.props, item)
	end
	flights[zone] = one
end

local function remove(zone: Instance)
	local one = flights[zone]
	if one then
		flights[zone] = nil
		for _, item in one.props do
			drop(item)
		end
		if one.strip then
			one.strip:Destroy()
		end
	end
end

local function fly(now: number)
	for zone, one in flights do
		local look = looks[one.kind]
		if now >= one.lands and not one.down then
			if one.lands > 0 and look.start and not one.zone:GetAttribute("Begun") then
				one.zone:SetAttribute("Begun", true)
				look.start(one)
			end
			local t = math.clamp((now - one.lands) / math.max(one.over - one.lands, 0.05), 0, 1)
			look.fly(one, t, now)
			if t >= 1 then
				one.down = true
				for _, item in one.props do
					put(item)
				end
				if one.strip then
					one.strip:Destroy()
					one.strip = nil
				end
				if look.land then
					look.land(one)
				end
			end
		end
		if not zone.Parent then
			remove(zone)
		end
	end
end

-- The saucer flies wherever its visitor points, see Moves.Abduct.
local aliens: { [Model]: boolean } = {}
local function saucer(now: number, dt: number)
	for model in aliens do
		local aim = model:GetAttribute("Aim") :: Vector3?
		local ship = saucers[model]
		if aim and not ship and model.Parent then
			local cone = plain(Vector3.new(HOVER, 8, 8), MINT, Enum.PartType.Cylinder)
			cone.Material, cone.Transparency = Enum.Material.Neon, 0.94
			local light = Instance.new("SpotLight")
			light.Face, light.Color, light.Range, light.Angle, light.Brightness, light.Shadows, light.Parent = Enum.NormalId.Left, MINT, 22, 70, 6, false, cone
			ship = { ship = prop("AlienSaucer", 0.9, MINT), cone = cone, light = light, at = aim, high = 26 }
			saucers[model] = ship
		end
		if ship then
			ship.high += ((if aim then HOVER else 40) - ship.high) * (1 - math.exp(-(if aim then 7 else 3) * dt))
			ship.at = ship.at:Lerp(aim or ship.at, 1 - math.exp(-14 * dt))
			local bob = math.sin(now * 4) * 0.2
			local floor = ship.at
			put(ship.ship, CFrame.new(floor + Vector3.yAxis * (ship.high + bob)) * CFrame.Angles(math.sin(now * 3) * 0.06, now * 1.6, math.cos(now * 2.6) * 0.06))
			local tall = math.max(1, ship.high)
			ship.cone.Size, ship.cone.CFrame = Vector3.new(tall, 8.4, 8.4), CFrame.new(floor + Vector3.yAxis * tall / 2) * CFrame.Angles(0, 0, math.pi / 2)
			ship.cone.Transparency = if aim then 0.93 + math.sin(now * 11) * 0.02 else 1
			ship.light.Enabled = aim ~= nil
			if (not aim and ship.high > 34) or not model.Parent then
				drop(ship.ship)
				ship.cone:Destroy()
				saucers[model] = nil
			end
		end
		if not model.Parent then
			aliens[model] = nil
		end
	end
end

-- Everybody who met a flask wears the hat for a while.
local function frogs(now: number)
	for _, player in Players:GetPlayers() do
		local head = player.Character and player.Character:FindFirstChild("Head") :: BasePart?
		local mine = hats[player]
		if head and player:GetAttribute("Frog") then
			if not mine then
				mine = { hat = prop("FrogHat", 0.62, Color3.fromHex("58A852")), croakAt = 0 }
				hats[player] = mine
				burst(head.Position, VIOLET, 8, 2)
			end
			local own = player == Players.LocalPlayer and (workspace.CurrentCamera.CFrame.Position - head.Position).Magnitude < 1.5
			put(mine.hat, if own then nil else head.CFrame * CFrame.new(0, -head.Size.Y * 0.35, 0) * CFrame.Angles(0, math.pi, 0))
			if now >= mine.croakAt then
				mine.croakAt = now + 1.6 + math.random() * 1.4
				Sfx.at(head.Position, "FrogRibbit", 0.7, 60, 0.9 + math.random() * 0.3)
			end
		elseif mine then
			hats[player] = nil
			drop(mine.hat)
			if head then
				burst(head.Position, VIOLET, 8, 2)
			end
		end
	end
	for player, mine in hats do
		if not player.Parent then
			drop(mine.hat)
			hats[player] = nil
		end
	end
end

local function chest(part: Instance)
	if part:IsA("BasePart") and part:IsDescendantOf(workspace) and not chests[part] then
		local box = prop("PirateChest", 1, Color3.fromHex("A66B3D"))
		put(box, part.CFrame * CFrame.new(0, -part.Size.Y / 2, 0))
		chests[part] = box
		local shine = Instance.new("PointLight")
		shine.Color, shine.Range, shine.Brightness, shine.Shadows, shine.Parent = Color3.fromHex("FFC933"), 15, 1.6, false, part
		part:GetAttributeChangedSignal("Count"):Connect(function()
			Sfx.at(part.Position, "ChestLoot", 0.9, 90)
			burst(part.Position + Vector3.yAxis, Color3.fromHex("FFD23F"), 9, 2.4)
		end)
	end
end

function CurseController.Start()
	art = Instance.new("Folder")
	art.Name, art.Parent = "CurseArt", workspace
	CollectionService:GetInstanceAddedSignal("PirateChest"):Connect(chest)
	CollectionService:GetInstanceRemovedSignal("PirateChest"):Connect(function(part)
		if chests[part] then
			drop(chests[part])
			chests[part] = nil
		end
	end)
	for _, part in CollectionService:GetTagged("PirateChest") do
		chest(part)
	end
	local function look(item: Instance)
		if item.Name == "Zone" then
			add(item)
		elseif item:IsA("Model") and item:GetAttribute("Creature") == "Alien" then
			aliens[item] = true
		end
	end
	local function map(folder: Instance)
		if folder.Name == "ContractMap" then
			for _, item in folder:GetChildren() do
				look(item)
			end
			folder.ChildAdded:Connect(look)
			folder.ChildRemoved:Connect(remove)
		end
	end
	workspace.ChildAdded:Connect(map)
	for _, item in workspace:GetChildren() do
		map(item)
	end
	RunService.PreRender:Connect(function(dt)
		local now = workspace:GetServerTimeNow()
		fly(now)
		saucer(now, dt)
		frogs(now)
	end)
end

return CurseController
