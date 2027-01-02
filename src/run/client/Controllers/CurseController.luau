--!strict
-- What flies, floats and grows on people when one of the odd monsters attacks: bones that come back, a cloud of bats, a saucer, a bandage,
-- flasks, cannonballs, smoke, throwing stars, frog hats, the pirate's chest, flames, shock waves, rings of fire and snowballs.
-- SurpriseController marks the floor below them. What the beasts do to people is in BeastController.
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Client = script.Parent.Parent
local Drill = require(Client:WaitForChild("GearFxDrill"))
local Fx = require(Client:WaitForChild("Fx"))
local MoodController = require(script.Parent:WaitForChild("MoodController"))
local Props = require(Client:WaitForChild("Props"))
local Sfx = require(Client:WaitForChild("Sfx"))
local SnowCover = require(Client:WaitForChild("SnowCover"))
local Steps = require(Client:WaitForChild("Steps")) :: any
local Ui = require(script.Parent.Parent:WaitForChild("Ui"))

local CurseController = {}

type Prop = Props.Prop
type Flight = { zone: BasePart, kind: string, lands: number, over: number, from: Vector3, to: Vector3, radius: number, props: { Prop }, strip: BasePart?, down: boolean, seed: number, real: number, lasts: number, parts: { BasePart }, out: boolean? } -- real, lasts: the strike itself, without the moment before it
type Saucer = { ship: Prop, cone: BasePart, light: SpotLight, at: Vector3, high: number, track: any }
local flights: { [Instance]: Flight } = {}
local saucers: { [Instance]: Saucer } = {}
local hats: { [Player]: { hat: Prop, croakAt: number } } = {}
local chests: { [Instance]: Prop } = {}

local plain, prop, put, drop, near, puffs, burst = Props.plain, Props.make, Props.put, Props.drop, Props.near, Props.puffs, Props.burst
local MINT, VIOLET, CLOTH = Color3.fromHex("65F5BE"), Color3.fromHex("9A5CFF"), Color3.fromHex("F0E4CB")
local HOVER = 7.2 -- how high the saucer floats

local function along(from: Vector3, to: Vector3, part: number, high: number): Vector3 -- a throw
	return from:Lerp(to, part) + Vector3.yAxis * math.sin(part * math.pi) * high
end

-- How each of them flies. t: 0 when it leaves, 1 when it arrives. now: the clock, for everything that spins.
type Look = { count: number, name: string, scale: number, color: Color3, fly: (Flight, number, number) -> (), start: ((Flight) -> ())?, land: ((Flight) -> ())?, early: number?, long: boolean? } -- early: seconds in the air before it lands. long: it goes on for as long as the strike lasts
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
		pool.CFrame, pool.Material, pool.Transparency = CFrame.new(one.to + Vector3.yAxis * (0.08 + SnowCover.rise())) * CFrame.Angles(0, 0, math.pi / 2), Enum.Material.Neon, 0.35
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
		beam.CFrame, beam.Material, beam.Transparency = CFrame.new(one.to + Vector3.yAxis * HOVER / 2) * CFrame.Angles(0, 0, math.pi / 2), Enum.Material.Neon, if Ui.calm() then 0.75 else 0.45
		TweenService:Create(beam, TweenInfo.new(0.7), { Transparency = 1, Size = Vector3.new(HOVER, 0.4, 0.4) }):Play()
		Debris:AddItem(beam, 0.75)
		burst(one.to, MINT, 10, one.radius * 0.8)
	end,
}

local FIRE, SNOW, MUD = Color3.fromHex("FF9A3C"), Color3.fromHex("EAF6FF"), Color3.fromHex("8A6A4C")

-- Dragons come in every size, and the fire has to leave the mouth of this one.
local AHEAD, UP = 4.5, 6.2 -- where the mouth of the usual one is
local function grown(at: Vector3): number
	local map = workspace:FindFirstChild("ContractMap")
	local best, scale = 16, 1
	for _, model in if map then map:GetChildren() else {} do
		if model:IsA("Model") and model:GetAttribute("Creature") == "Dragon" then
			local away = ((model:GetPivot().Position - at) * Vector3.new(1, 0, 1)).Magnitude
			if away < best then
				best, scale = away, (model:GetAttribute("Scale") or 1) :: number
			end
		end
	end
	return scale
end

looks.Breath = {
	count = 0, name = "", scale = 1, color = FIRE,
	start = function(one)
		Sfx.at(one.from + Vector3.yAxis * 4, "DragonFire", 1, 190)
		local way = one.to - one.from
		local whole = math.max(way.Magnitude, 5)
		local speed = whole / math.max(one.lasts, 0.1) -- as fast as the danger on the server
		local scale = grown(one.from)
		local ahead = math.min(AHEAD * scale, whole * 0.6)
		local mouth = one.from + way.Unit * ahead + Vector3.yAxis * UP * scale
		local jet = plain(Vector3.new(0.6, 0.6, 0.6), FIRE)
		jet.Transparency, jet.CFrame = 1, CFrame.lookAt(mouth, one.to + Vector3.yAxis * 2.8)
		Props.breath(jet, speed, math.max((whole - ahead) / speed, 0.15) * 1.12, one.radius * 1.9).Enabled = false
		jet:SetAttribute("Ahead", ahead)
		local front = plain(Vector3.one, FIRE) -- the light flies along with the first ball
		front.Transparency, front.CFrame = 1, jet.CFrame
		Props.lamp(front, FIRE, 30, 1.8)
		one.parts = { jet, front }
	end,
	fly = function(one, t)
		local jet, front = one.parts[1], one.parts[2]
		if jet and front then
			local long, ahead = math.max((one.to - one.from).Magnitude, 5), (jet:GetAttribute("Ahead") or AHEAD) :: number;
			(jet:FindFirstChildOfClass("ParticleEmitter") :: ParticleEmitter).Enabled = t * long >= ahead and t < math.max(0.6, ahead / long + 0.3) -- then its tail leaves the mouth
			front.CFrame = jet.CFrame * CFrame.new(0, 0, -math.max(0, t * long - ahead))
			MoodController.Thump(near(front.Position, 50) * 0.5)
		end
	end,
	land = function(one)
		local jet, front = one.parts[1], one.parts[2]
		if jet and front then
			(jet:FindFirstChildOfClass("ParticleEmitter") :: ParticleEmitter).Enabled = false;
			(front:FindFirstChildOfClass("PointLight") :: PointLight).Enabled = false
		end
	end,
}
-- Furniture, or a patch of floor. The flames need no picture of the thing they burn: that is still there, only darker below them.
looks.Blaze = {
	count = 0, name = "", scale = 1, color = FIRE, early = 0.45, long = true,
	start = function(one)
		local size = one.zone:GetAttribute("Size") :: Vector3?
		local bed = plain(if size then Vector3.new(size.X * 0.8, 0.3, size.Z * 0.8) else Vector3.new(one.radius * 1.3, 0.2, one.radius * 1.3), FIRE)
		bed.Transparency = 1
		bed.CFrame = CFrame.new(one.to + Vector3.yAxis * (if size then math.min(size.Y * 0.55, 5) + 1 else 1.2))
		local wide = if size then math.max(size.X, size.Z) else one.radius * 2
		Props.flames(bed, if size then math.clamp(size.Y * 0.9, 4.5, 8) else 3.4, math.clamp(wide * 0.55, 2.4, 7) * (if Ui.calm() then 0.6 else 1))
		if size then
			Props.lamp(bed, FIRE, 15, 0.5)
			Sfx.at(one.to + Vector3.yAxis * 2, "FireLight", 0.8, 80, 0.95 + one.seed % 1 * 0.1)
			Sfx.at(one.to + Vector3.yAxis * 2, "FireLoop", 0.7, 55)
		end
		one.parts = { bed }
	end,
	fly = function(one, t)
		if t > 0.86 and one.parts[1] then -- it goes out before it is gone
			(one.parts[1]:FindFirstChildOfClass("ParticleEmitter") :: ParticleEmitter).Enabled = false
		end
	end,
}
local WAVES = 26
looks.Ring = { -- a wave runs through the floor, and it is as high as it looks
	count = 0, name = "", scale = 1, color = MUD, early = 0.01, long = true,
	start = function(one)
		Sfx.at(one.to, "BearSlam", 1, 200)
		MoodController.Thump(near(one.to, 80))
		Fx.Step(one.to, 1.4, true)
		for i = 1, WAVES do
			local stone = plain(Vector3.one, if i % 3 == 0 then Color3.fromHex("6A5440") else MUD)
			table.insert(one.parts, stone)
		end
	end,
	fly = function(one, t, now)
		local far = one.radius * t
		local high = 1.9 * math.min(1, (1 - t) * 5) + 0.05
		for i, stone in one.parts do
			local turn = i / WAVES * math.pi * 2
			local bump = high * (0.75 + 0.25 * math.sin(i * 2.7 + one.seed))
			stone.Size = Vector3.new(far * math.pi * 2 / WAVES * 1.15 + 0.2, bump, 1.3)
			stone.CFrame = CFrame.new(one.to) * CFrame.Angles(0, turn, 0) * CFrame.new(0, bump / 2 - 0.1, -far) * CFrame.Angles(-0.5, 0, math.sin(i * 5) * 0.1)
			if i % 5 == math.floor(now * 30) % 5 and t < 0.9 and not Ui.calm() then
				Fx.Step(stone.Position, 0.3)
			end
		end
	end,
	land = function(one)
		for _, stone in one.parts do
			stone:Destroy()
		end
		table.clear(one.parts)
	end,
}
local POSTS = 26
looks.Cage = { -- flames all around, one gap, and a mint arrow on the floor that points out of it
	count = 0, name = "", scale = 1, color = FIRE, early = 0.7, long = true,
	start = function(one)
		Sfx.at(one.to, "DevilRing", 1, 130)
		for i = 1, POSTS do
			local turn = -math.pi + (i - 0.5) / POSTS * math.pi * 2
			local post = plain(Vector3.new(1, 0.5, 0.7), Color3.fromHex("FF5A12"))
			post.Material = Enum.Material.Neon
			post:SetAttribute("Turn", turn)
			if math.abs(turn) < (one.zone:GetAttribute("Half") :: number) then
				post:Destroy()
				continue
			end
			if i % 2 == 0 then
				Props.flames(post, 4.6, 5)
			end
			table.insert(one.parts, post)
		end
		for i = 1, 2 do -- the way out
			for side = -1, 1, 2 do
				local bar = plain(Vector3.new(0.6, 0.08, 2.4), MINT)
				bar.Material = Enum.Material.Neon
				bar:SetAttribute("Arrow", side * i)
				table.insert(one.parts, bar)
			end
		end
		Props.lamp(one.parts[1], FIRE, 24, 1)
	end,
	fly = function(one, _, now)
		local close = math.clamp((now - one.real) / one.lasts, 0, 1)
		local up = math.clamp((now - one.lands) / 0.4, 0, 1)
		local far = one.radius + (1 - one.radius) * close -- the same as Giant.ring
		local middle = CFrame.lookAlong(one.to, one.zone:GetAttribute("Mid") :: Vector3)
		for _, part in one.parts do
			local arrow = part:GetAttribute("Arrow") :: number?
			if arrow then
				local side, row = math.sign(arrow), math.abs(arrow)
				part.CFrame = middle * CFrame.new(side * 0.75, 0.14, -(one.radius * 0.55 + row * 2.6 + (now * 3) % 1.3)) * CFrame.Angles(0, side * 0.75, 0)
				part.Transparency = if close > 0.85 then 1 else 0.1
			else
				part.Size = Vector3.new(far * math.pi * 2 / POSTS * 1.05 + 0.2, 0.5 * up, 0.7)
				part.CFrame = middle * CFrame.Angles(0, part:GetAttribute("Turn") :: number, 0) * CFrame.new(0, 0.25, -far)
			end
		end
	end,
	land = function(one)
		for _, part in one.parts do
			part.Transparency = 1
			local fire = part:FindFirstChildOfClass("ParticleEmitter")
			if fire then
				fire.Enabled = false
			end
		end
		burst(one.to, FIRE, 12, 3)
	end,
}
looks.Snowball = {
	count = 0, name = "", scale = 1, color = SNOW,
	start = function(one)
		Sfx.at(one.from:Lerp(one.to, 0.4), "SnowRoll", 1, 150, math.clamp(2 / math.max(one.lasts, 0.8), 0.8, 1.6))
		local ball = plain(Vector3.one * 3, SNOW, Enum.PartType.Ball)
		ball.Material, ball.CastShadow = Enum.Material.Snow, true
		one.parts = { ball }
		for i = 1, 5 do -- lumps, or nobody would see that it rolls
			table.insert(one.parts, plain(Vector3.one, if i % 2 == 0 then Color3.fromHex("C9DFF2") else SNOW, Enum.PartType.Ball))
		end
	end,
	fly = function(one, t, now)
		local size = 1.5 + (one.radius - 1.5) * t -- the same as Giant.snow
		local way = one.to - one.from
		local at = CFrame.lookAt(one.from:Lerp(one.to, t) + Vector3.yAxis * size, one.to + Vector3.yAxis * size + way.Unit) * CFrame.Angles(-way.Magnitude * t / (size * 0.8), 0, 0)
		for i, part in one.parts do
			if i == 1 then
				part.Size, part.CFrame = Vector3.one * size * 2, at
			else
				local turn = i * 1.26
				part.Size = Vector3.one * size * 0.9
				part.CFrame = at * CFrame.new(math.sin(i * 2.1) * size * 0.45, math.sin(turn) * size * 0.66, math.cos(turn) * size * 0.66)
			end
		end
		if now > one.seed then
			one.seed = now + 0.09
			Fx.Step(at.Position - Vector3.yAxis * size, 0.35 * size / 2)
		end
	end,
	land = function(one)
		for _, part in one.parts do
			part:Destroy()
		end
		table.clear(one.parts)
		puffs(one.to, 4, 1.3)
		burst(one.to + Vector3.yAxis * 2, SNOW, 12, one.radius)
		Fx.Step(one.to, 1.1)
	end,
}
looks.Hurl = {
	count = 0, name = "", scale = 1, color = Color3.fromHex("A66B3D"), early = 0.6,
	start = function(one)
		if not one.zone:GetAttribute("Thing") then -- nothing stood there, so it had something in its pocket
			local crate = plain(Vector3.one * 2.3, Color3.fromHex("A66B3D"))
			crate.Material = Enum.Material.WoodPlanks
			one.parts = { crate }
		end
	end,
	fly = function(one, t, now)
		if one.parts[1] then
			one.parts[1].CFrame = CFrame.new(along(one.from + Vector3.yAxis * 5, one.to + Vector3.yAxis * 1.2, t, 4)) * CFrame.Angles(now * 9, now * 3, 0)
		end
	end,
	land = function(one)
		if one.parts[1] then
			one.parts[1]:Destroy()
			table.clear(one.parts)
			Sfx.at(one.to, "SmashWood", 1, 130)
		end
		Fx.Step(one.to, 1.2, true)
		Fx.Chips(one.to + Vector3.yAxis, Vector3.yAxis)
		MoodController.Thump(near(one.to, 60) * 0.8)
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
		zone = part, kind = part:GetAttribute("Kind") :: string, lands = lands - (if to then 0 else look.early or 0), over = if to then lands + (lasts or 0.45) elseif look.long then lands + (lasts or 0) else lands, real = lands, lasts = lasts or 0, parts = {},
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
		for _, part in one.parts do
			part:Destroy()
		end
	end
end

local function fly(now: number)
	for zone, one in flights do
		local look = looks[one.kind]
		if look.long and zone:GetAttribute("Out") then -- somebody has put it out
			if not one.out then
				one.out = true
				Drill.Steam(zone)
			end
			one.over = math.min(one.over, zone:GetAttribute("Out") :: number)
		end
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
			ship = { ship = prop("AlienSaucer", 0.9, MINT), cone = cone, light = light, at = aim, high = 26, track = Steps.new(CFrame.new(aim), os.clock()) }
			saucers[model] = ship
		end
		if ship then
			ship.high += ((if aim then HOVER else 40) - ship.high) * (1 - math.exp(-(if aim then 7 else 3) * dt))
			ship.at = ship.at:Lerp(if aim then Steps.follow(ship.track, CFrame.new(aim), os.clock()).Position else ship.at, 1 - math.exp(-14 * dt))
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
