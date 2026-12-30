--!strict
-- Shows what PyramidService decides in the tomb of the desert: the dark moment at the door, stones that slide and sink, the light from
-- mirror to mirror, darts, and sand that comes down once somebody took the cat. The sizes are in shared/Tomb.
-- The tomb is far away, so its parts come and go at any time (streaming). Nothing here counts on a part being there: what moves is worked
-- out from the moment it started, and every part takes its place in that whenever it arrives.
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Art = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Art"))
local Fx = require(Client:WaitForChild("Fx"))
local Props = require(Client:WaitForChild("Props"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Weather = require(Client:WaitForChild("Weather"))
local Tomb = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Tomb"))
local Obey = require(script.Parent.Parent:WaitForChild("Obey"))
local Ui = require(script.Parent.Parent:WaitForChild("Ui"))

local PyramidController = {}

local V = Vector3.new
local LIGHT, HOT, OCHRE = Color3.fromHex("FFE9B0"), Color3.fromHex("FFC24A"), Color3.fromHex("DDA868")
local GLOW, DUSK = 125, 30 -- how far away a fire still gives light, and over how many studs it fades before that
local GLOW_PHONE = 80 -- on a phone, where every lamp costs
local SUNK = 15 -- how far the slabs of the vault and the way out go down
local DOWN, UP, OPEN = 0.7, 0.8, 1.6 -- the pyramid's own door: down, up again, and how long it stays open for the eye
local BLACK, CLEAR = 0.22, 0.38 -- seconds for the screen to go dark and to come back
local FALLS = { -- where the sand comes through the roof
	V(-13, Tomb.VaultRoof, -158), V(12, Tomb.VaultRoof, -163), V(-6, Tomb.VaultRoof, -171), V(17, Tomb.VaultRoof, -176), V(-18, Tomb.VaultRoof, -186),
	V(12, Tomb.CourtRoof, -115), V(-11, Tomb.CourtRoof, -97), V(16, Tomb.Roof, -8), V(-15, Tomb.Roof, 6),
}
local random = Random.new()

-- A group of parts that moves as one: from one pose to another since a moment on the server's clock, around a point.
type Slide = { about: CFrame, parts: { [BasePart]: CFrame }, now: CFrame, from: CFrame, goal: CFrame, at: number, lasts: number, style: Enum.EasingStyle }
type Site = {
	folder: Folder, at: CFrame, front: CFrame, data: Tomb.Data, slides: { [string]: Slide }, near: boolean, beams: Folder,
	lights: { [Light]: number }, sand: { BasePart }, links: { RBXScriptConnection }, lit: number,
}
local site: Site?

local function world(now: Site, spot: Vector3): Vector3
	return now.at * spot
end

local function clock(): number
	return workspace:GetServerTimeNow()
end

-- What moves -----------------------------------------------------------------------------------------------------------

local function link(now: Site, signal: RBXScriptSignal, act: (...any) -> ())
	table.insert(now.links, signal:Connect(act))
end

local function slide(now: Site, name: string, about: CFrame)
	now.slides[name] = { about = about, parts = {}, now = CFrame.identity, from = CFrame.identity, goal = CFrame.identity, at = 0, lasts = 0, style = Enum.EasingStyle.Quad }
end

-- A folder of moving parts is here. Its parts arrive now, later, or again and again.
local function bind(now: Site, folder: Instance)
	local one = now.slides[folder.Name]
	if not one or not folder:IsA("Folder") then
		return
	end
	local function join(part: Instance)
		if part:IsA("BasePart") then
			local rest = part:GetAttribute("Rest") :: CFrame? -- never where it is, because this computer may have moved it before
			one.parts[part] = one.about:ToObjectSpace(rest or part.CFrame)
			part.CFrame = one.about * one.now * one.parts[part]
		end
	end
	link(now, folder.ChildAdded, join)
	link(now, folder.ChildRemoved, function(part)
		one.parts[part] = nil
	end)
	for _, part in folder:GetChildren() do
		join(part)
	end
end

local function pose(one: Slide)
	for part, base in one.parts do
		part.CFrame = one.about * one.now * base
	end
end

-- since: when it started on the server's clock. Long ago means that it is there already.
local function go(now: Site, name: string, goal: CFrame, lasts: number, style: Enum.EasingStyle?, since: number?)
	local one = now.slides[name]
	one.from, one.goal, one.at, one.lasts, one.style = one.now, goal, since or clock(), lasts, style or Enum.EasingStyle.Quad
end

local function draw(one: Slide, t: number)
	if one.lasts > 0 then
		local share = math.clamp((t - one.at) / one.lasts, 0, 1)
		local way = if one.style == Enum.EasingStyle.Bounce then Enum.EasingDirection.Out else Enum.EasingDirection.InOut
		one.now = if share >= 1 then one.goal else one.from:Lerp(one.goal, TweenService:GetValue(share, one.style, way))
		if share >= 1 then
			one.lasts = 0
		end
		pose(one)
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

local function turns(now: Site): { number }
	local list = {}
	for i = 1, #now.data.mirrors do
		list[i] = now.folder:GetAttribute(`Turn{i}`) or now.data.turns[i]
	end
	return list
end

-- The light goes on until the first mirror that sends it the wrong way.
local function shine(now: Site)
	now.beams:ClearAllChildren()
	if not now.near then
		return
	end
	local list = turns(now)
	local lit = Tomb.lit(list)
	ray(now, Tomb.Shaft, Tomb.Upper, 4, 0.75)
	ray(now, Tomb.Shaft, Tomb.Upper, 1.2, 0.35)
	local from = Tomb.Upper
	for i = 1, math.min(lit, #list) do
		local mirror = now.data.mirrors[i]
		local way, far = Tomb.beam(now.data, i, list[i])
		for wide, clear in { [0.34] = 0.15, [1.2] = 0.8 } do
			ray(now, from, mirror, wide, clear)
			if i == lit or i == #list then
				ray(now, mirror, mirror + way * far, wide, clear)
			end
		end
		from = mirror
	end
	local function glow(at: CFrame, wide: number, range: number, bright: number)
		local part = Instance.new("Part")
		part.Name, part.Shape, part.Material, part.Color, part.Transparency = "Glow", Enum.PartType.Cylinder, Enum.Material.Neon, HOT, 0.25
		part.Size, part.CFrame = V(0.3, wide, wide), now.at * at * CFrame.Angles(0, math.pi / 2, 0)
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow, part.Parent = true, false, false, false, false, now.beams
		Props.lamp(part, HOT, range, bright)
	end
	if lit > #list then
		glow(CFrame.new(Tomb.Sun), 4.2, 46, 2.6)
	else -- where it ends, the wall is warm. So people see where the light goes even from far away.
		local way, far = Tomb.beam(now.data, lit, list[lit])
		local lamp = Instance.new("Attachment")
		local tip = now.beams:FindFirstChild("Ray") :: BasePart?
		if tip then
			lamp.Parent = tip
			lamp.WorldPosition = world(now, now.data.mirrors[lit] + way * (far - 1.5))
			local spot = Instance.new("PointLight")
			spot.Color, spot.Range, spot.Brightness, spot.Shadows, spot.Parent = LIGHT, 18, 1.6, false, lamp
		end
	end
end

local function turn(now: Site, i: number, lasts: number)
	local list = turns(now)
	go(now, `Mirror{i}`, CFrame.Angles(0, Tomb.face(now.data, i, list[i]), 0), lasts, Enum.EasingStyle.Back)
end

-- Darts -----------------------------------------------------------------------------------------------------------

local function shoot(now: Site, row: number, wait: number)
	local z = Tomb.Rows[row]
	Sfx.at(world(now, V(0, 1, z)), "LeverPull", 0.8, 70, 1.5)
	task.delay(math.max(0, wait - 0.22), function() -- they are in the middle when it counts
		if site ~= now or not now.near then
			return
		end
		Sfx.at(world(now, V(0, 3, z)), "NinjaStar", 0.9, 90, 0.9)
		local wide = Tomb.Wide - 2.4
		for i = 1, 6 do
			local side, y, off = if i % 2 == 0 then 1 else -1, 1.6 + i * 0.7, random:NextNumber(-1.2, 1.2)
			local dart = Props.plain(V(0.2, 0.2, 3.4), Color3.fromHex("8B5A34"))
			local tip = Props.plain(V(0.36, 0.36, 0.9), Color3.fromHex("C9D0D2"))
			tip.Material = Enum.Material.Metal
			local a, b = world(now, V(side * wide, y, z + off)), world(now, V(-side * wide, y - 0.4, z + off))
			local look = CFrame.lookAt(a, b)
			for part, back in { [dart] = 0, [tip] = -2.1 } :: { [Part]: number } do
				part.CFrame = look * CFrame.new(0, 0, back)
				TweenService:Create(part, TweenInfo.new(0.44, Enum.EasingStyle.Linear), { CFrame = look.Rotation + b + look.LookVector * -back }):Play()
				Debris:AddItem(part, 1.6)
			end
		end
	end)
end

-- Once somebody was in the tomb their computer may keep it. Seen from the desert it would be a block on the horizon, so then it is not drawn.
local function veil(now: Site, part: BasePart)
	local home = part.Parent
	if not (home and (home.Name == "Porch" or home.Name == "Door")) then
		part.LocalTransparencyModifier = if now.near then 0 else 1
	end
end

-- Sand ------------------------------------------------------------------------------------------------------------

local function fall(now: Site, since: number)
	Sfx.at(world(now, V(0, 12, -165)), "SurpriseRumble", 1, 220, 0.8)
	local few = Ui.calm()
	for i, spot in FALLS do
		task.delay(math.max(0, i * 0.6 - since), function()
			if site ~= now then
				return
			end
			local hole = Props.plain(V(2, 0.2, 2), OCHRE)
			hole.Transparency, hole.CFrame = 1, now.at * CFrame.new(spot)
			local long = math.sqrt(spot.Y / 17) -- a higher roof takes longer to fall from
			for art, look in {
				SandClod = { Rate = 60, Size = NumberSequence.new(0.42, 0.26), Lifetime = NumberRange.new(0.85 * long, long), Speed = NumberRange.new(4, 8), SpreadAngle = Vector2.new(5, 5), Acceleration = V(0, -34, 0) },
				SandBank = { Rate = 9, Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.8), NumberSequenceKeypoint.new(1, 7) }), Lifetime = NumberRange.new(1.2 * long, 1.5 * long), Speed = NumberRange.new(13, 17), SpreadAngle = Vector2.new(3, 3), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) }) },
			} :: { [string]: { [string]: any } } do
				local item = Instance.new("ParticleEmitter") :: any
				item.Texture, item.EmissionDirection, item.Color, item.LightInfluence = Art.of(`{art}.png`), Enum.NormalId.Bottom, ColorSequence.new(OCHRE), 0.7
				for key, value in look do
					item[key] = value
				end
				item.Rate *= (if few then 0.4 else 1) * Obey.look().particles
				item.Enabled = now.near
				item.Parent = hole
			end
			table.insert(now.sand, hole)
			if since < 20 then
				Sfx.at(hole.Position, "SandDig", 0.7, 60, 0.7)
			end
		end)
	end
	-- The vault fills up to the knees and the chasm to under the spikes' tips. It is only to look at.
	local gone = math.clamp(since / Tomb.Shut, 0, 1)
	for _, bank in {
		{ size = V(Tomb.VaultWide * 2, 1, Tomb.Vault - Tomb.Dais), x = 0, z = (Tomb.Vault + Tomb.Dais) / 2, low = -0.7, high = 1.1 },
		{ size = V(Tomb.Wide * 2, 1, Tomb.Edge - Tomb.Rim), x = 0, z = (Tomb.Edge + Tomb.Rim) / 2, low = Tomb.Pit - 0.6, high = Tomb.Pit + 7 },
	} do
		local drift = Props.plain(bank.size, OCHRE)
		drift.Material = Enum.Material.Sand
		drift.CFrame = now.at * CFrame.new(bank.x, bank.low + (bank.high - bank.low) * gone, bank.z)
		if gone < 1 then
			TweenService:Create(drift, TweenInfo.new(Tomb.Shut - since, Enum.EasingStyle.Linear), { CFrame = now.at * CFrame.new(bank.x, bank.high, bank.z) }):Play()
		end
		table.insert(now.sand, drift)
		veil(now, drift)
	end
end

-- Everything ------------------------------------------------------------------------------------------------------

local function dust(at: CFrame, spots: { Vector3 }, strength: number)
	for _, spot in spots do
		Fx.Step(at * spot, strength)
	end
end

local flames: { [BasePart]: ParticleEmitter } = {}

-- A few times a second: whether anybody is looking at all, and which fires burn.
local function look(now: Site)
	local eye = workspace.CurrentCamera.CFrame.Position
	local at = now.at:PointToObjectSpace(eye)
	local near = math.abs(at.X) < Tomb.Wide + 20 and at.Y > Tomb.Pit - 20 and at.Y < Tomb.Roof + 20 and at.Z < Tomb.Out + 20 and at.Z > Tomb.Back - 20
	Weather.Inside = if Tomb.inside(at.X, at.Y, at.Z) then 1 else 0
	local far = if UserInputService.PreferredInput == Enum.PreferredInput.Touch then GLOW_PHONE else GLOW
	for light, bright in now.lights do
		local part = light.Parent
		local share = if part and part:IsA("BasePart") then math.clamp((far - (part.Position - eye).Magnitude) / DUSK, 0, 1) else 0
		light.Enabled, light.Brightness = share > 0, bright * share
	end
	for part, flame in flames do
		flame.Enabled = (part.Position - eye).Magnitude < GLOW * 1.5
	end
	if near ~= now.near then
		now.near = near
		shine(now)
		for _, part in now.folder:GetDescendants() do
			if part:IsA("BasePart") then
				veil(now, part)
			end
		end
		for _, item in now.sand do
			veil(now, item)
			for _, emitter in item:GetChildren() do
				(emitter :: ParticleEmitter).Enabled = near
			end
		end
	end
end

local function leave()
	local old = site
	site = nil
	Weather.Inside = 0
	if old then
		for _, one in old.links do
			one:Disconnect()
		end
		for _, item in old.sand do
			item:Destroy()
		end
		old.beams:Destroy()
	end
end

-- Somebody who joins late finds everything where it is by now, and hears nothing of it.
local function enter(folder: Instance)
	if site and site.folder == folder then
		return
	end
	leave()
	local at, front, seed = folder:GetAttribute("At") :: CFrame?, folder:GetAttribute("Front") :: CFrame?, folder:GetAttribute("Seed") :: number?
	if not at or not front or not seed or not folder:IsA("Folder") or not folder:IsDescendantOf(workspace) then
		return
	end
	local beams = Instance.new("Folder")
	beams.Name, beams.Parent = "TombLight", workspace
	local data = Tomb.data(seed)
	local now: Site = { folder = folder, at = at, front = front, data = data, slides = {}, near = false, beams = beams, lights = {}, sand = {}, links = {}, lit = 0 }
	site = now
	slide(now, "Door", front * CFrame.new(0, 0, 30))
	slide(now, "Exit", at * CFrame.new(0, Tomb.High, Tomb.Out))
	slide(now, "Bars", at * CFrame.new(0, 0, Tomb.Gate))
	slide(now, "Vault", at * CFrame.new(0, 0, Tomb.CourtBack))
	for i, pot in Tomb.Pots do
		slide(now, `Pot{i}`, at * CFrame.new(pot))
	end
	for i, mirror in data.mirrors do
		slide(now, `Mirror{i}`, at * CFrame.new(mirror.X, 0, mirror.Z))
	end
	for i = 1, #Tomb.Rows * #Tomb.Columns do
		slide(now, `Stone{i}`, at)
	end
	link(now, folder.ChildAdded, function(item)
		bind(now, item)
	end)
	for _, item in folder:GetChildren() do
		bind(now, item)
	end
	local function arrived(item: Instance)
		if item:IsA("PointLight") then -- the daylight in the court stays on
			now.lights[item], item.Enabled = item.Brightness, false
		elseif item:IsA("BasePart") then
			veil(now, item)
		end
	end
	link(now, folder.DescendantAdded, arrived)
	link(now, folder.DescendantRemoving, function(item)
		if item:IsA("Light") then
			now.lights[item] = nil
		end
	end)
	for _, item in folder:GetDescendants() do
		arrived(item)
	end

	-- Every act gets the value, and whether it happened just now.
	local function on(name: string, act: (any, boolean) -> ())
		link(now, folder:GetAttributeChangedSignal(name), function()
			act(folder:GetAttribute(name), true)
		end)
		local value = folder:GetAttribute(name)
		if value ~= nil then
			act(value, false)
		end
	end
	on("Knock", function(since, loud)
		if loud then
			go(now, "Door", CFrame.new(0, -11.7, 0), DOWN, nil, since)
			Sfx.at(front * Tomb.Front.Door, "StatueScrape", 1, 120, 0.8)
			dust(front, { V(-3, 0, 31.5), V(3, 0, 31.5) }, 0.6)
			task.delay(OPEN, function()
				if site == now and folder:GetAttribute("Knock") == since then -- nobody else is on the way in
					go(now, "Door", CFrame.identity, UP)
					Sfx.at(front * Tomb.Front.Door, "StatueScrape", 0.7, 90, 1.1)
				end
			end)
		end
	end)
	go(now, "Exit", CFrame.new(0, -SUNK, 0), 0.01, nil, 0)
	on("Shut", function(since, loud)
		go(now, "Exit", CFrame.identity, 1.1, Enum.EasingStyle.Bounce, since)
		if loud then
			Sfx.at(world(now, Tomb.Exit), "GateSlam", 1, 260, 0.6)
			dust(at, { Tomb.Exit + V(-4, -4.4, -1), Tomb.Exit + V(4, -4.4, -1) }, 0.7)
		end
	end)
	on("Leave", function(_, loud)
		if loud then
			Sfx.at(world(now, Tomb.Exit), "StatueScrape", 0.8, 80, 1)
		end
	end)
	on("Bars", function(since, loud)
		go(now, "Bars", CFrame.new(0, Tomb.GateHigh - 0.3, 0), Tomb.Lift, nil, since)
		if loud then
			Sfx.at(world(now, V(0, 6, Tomb.Gate)), "GateSlam", 1, 190, 0.8)
			dust(at, { V(-4, 0, Tomb.Gate + 1), V(4, 0, Tomb.Gate + 1) }, 0.6)
		end
	end)
	on("Vault", function(since, loud)
		go(now, "Vault", CFrame.new(0, -SUNK, 0), Tomb.Sink, nil, since)
		if loud then
			Sfx.at(world(now, V(0, 6, Tomb.CourtBack)), "StatueScrape", 1, 150, 0.7)
			Sfx.at(world(now, Tomb.Sun), "SurpriseChime", 0.9, 150)
			dust(at, { V(-4, 0, Tomb.CourtBack + 1), V(0, 0, Tomb.CourtBack + 1), V(4, 0, Tomb.CourtBack + 1) }, 0.7)
		end
	end)
	for i = 1, #Tomb.Pots do
		on(`Pot{i}`, function(since, loud)
			go(now, `Pot{i}`, CFrame.new(Tomb.Plates[i] - Tomb.Pots[i] + V(0, 0.35, 0)), Tomb.Slide, nil, since)
			if loud then
				Sfx.at(world(now, Tomb.Pots[i]), "StatueScrape", 0.7, 80, 1.3)
				dust(at, { Tomb.Pots[i] }, 0.35)
			end
		end)
		on(`Plate{i}`, function(down, loud)
			if loud then
				Sfx.at(world(now, Tomb.Plates[i]), "LeverPull", 0.8, 80, if down then 0.8 else 1.1)
			end
		end)
	end
	for i = 1, #data.mirrors do
		on(`Turn{i}`, function(_, loud)
			turn(now, i, if loud then 0.45 else 0.01)
			shine(now)
			local lit = Tomb.lit(turns(now))
			if loud then
				Sfx.at(world(now, data.mirrors[i]), "LeverPull", 0.6, 60, 1.2)
				if lit > now.lit and lit <= #data.mirrors then -- one more mirror has light on it
					Sfx.at(world(now, data.mirrors[lit]), "SurpriseChime", 0.45, 110, 0.8 + lit * 0.1)
				end
			end
			now.lit = lit
		end)
	end
	for i = 1, #Tomb.Rows * #Tomb.Columns do
		on(`Stone{i}`, function(since, loud)
			if loud then
				go(now, `Stone{i}`, CFrame.new(0, -0.35, 0), 0.12)
				task.delay(1.6, function()
					if site == now and folder:GetAttribute(`Stone{i}`) == since then
						go(now, `Stone{i}`, CFrame.identity, 0.6)
					end
				end)
			end
		end)
	end
	on("Volley", function(value: Vector3, loud)
		if loud and now.near then
			shoot(now, math.round(value.X), value.Z)
		end
	end)
	on("FallAt", function(value)
		fall(now, math.max(0, clock() - value))
	end)
	look(now)
end

local function burn(part: Instance)
	if part:IsA("BasePart") and not flames[part] then
		local big = part:GetAttribute("Big") ~= nil
		flames[part] = Props.flames(part, if big then 4.2 else 2.8, if big then 9 else 6)
	end
end

local function out(part: Instance) -- gone, or only streamed out. When it comes back it burns again.
	local flame = flames[part :: BasePart]
	flames[part :: BasePart] = nil
	if flame then
		flame:Destroy()
	end
end

-- The dark moment ---------------------------------------------------------------------------------------------------

local function curtain(): (boolean) -> ()
	local gui, sheet = Instance.new("ScreenGui"), Instance.new("Frame")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder, gui.Enabled = "TombPassage", true, false, 40, false
	sheet.Size, sheet.BackgroundColor3, sheet.BorderSizePixel, sheet.BackgroundTransparency, sheet.Parent = UDim2.fromScale(1, 1), Color3.fromHex("0B0908"), 0, 1, gui
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local running: Tween?
	return function(dark: boolean)
		if running then
			running:Cancel()
		end
		gui.Enabled = true
		local new = TweenService:Create(sheet, TweenInfo.new(if dark then BLACK else CLEAR, Enum.EasingStyle.Quad), { BackgroundTransparency = if dark then 0 else 1 })
		running = new
		new.Completed:Once(function(state)
			if state == Enum.PlaybackState.Completed and not dark then
				gui.Enabled = false
			end
		end)
		new:Play()
	end
end

-- Dark while the server has a place to go for this player. It says where they will stand, and which way they look.
local function watch()
	local me, draw = Players.LocalPlayer, curtain()
	local turnTo: CFrame?
	local count = 0
	local function arrive(feet: CFrame, mine: number)
		local start = os.clock()
		repeat -- the move itself may arrive a moment later than the word that it is done
			local root = me.Character and me.Character.PrimaryPart
			if root and (root.Position - feet.Position).Magnitude < 25 then
				for _ = 1, 4 do -- the camera takes the direction of its last frame, so hold it for a few
					workspace.CurrentCamera.CFrame = CFrame.lookAlong(workspace.CurrentCamera.CFrame.Position, feet.LookVector)
					RunService.PreRender:Wait()
				end
				if site then
					look(site) -- before anybody sees anything
				end
				break
			end
			RunService.PreRender:Wait()
		until os.clock() - start > 0.5
		if mine == count then
			draw(false)
		end
	end
	me:GetAttributeChangedSignal("Passage"):Connect(function()
		count += 1
		local mine, feet = count, me:GetAttribute("Passage") :: CFrame?
		if feet then
			turnTo = feet
			Sfx.play("PassageWhoosh", 0.7)
			draw(true)
			task.delay(5, function() -- whatever happens, nobody stays in the dark
				if mine == count then
					draw(false)
				end
			end)
		elseif turnTo then
			local to = turnTo
			turnTo = nil
			arrive(to, mine)
		end
	end)
end

function PyramidController.Start()
	for tag, act in { Tomb = { enter, leave }, TombFire = { burn, out } } :: { [string]: { any } } do
		CollectionService:GetInstanceAddedSignal(tag):Connect(function(item)
			task.defer(act[1], item)
		end)
		CollectionService:GetInstanceRemovedSignal(tag):Connect(function(item)
			if tag ~= "Tomb" or (site and site.folder == item) then
				act[2](item)
			end
		end)
		for _, item in CollectionService:GetTagged(tag) do
			task.defer(act[1], item)
		end
	end
	task.spawn(watch)
	local wait = 0
	RunService.PreRender:Connect(function(dt)
		local now = site
		if not now then
			return
		end
		local t = clock()
		for _, one in now.slides do
			draw(one, t)
		end
		wait += dt
		if wait > 0.25 then
			wait = 0
			look(now)
		end
	end)
end

return PyramidController
