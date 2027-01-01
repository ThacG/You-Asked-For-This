--!strict
-- Bubble wrap, see vfx/GearWrap/BRIEF.md. What is worn hangs on the attribute Wrapped, which says how many hits it still takes.
local Players = game:GetService("Players")

local Client = script.Parent
local Common = game:GetService("ReplicatedStorage"):WaitForChild("Common")
local Art = require(Common:WaitForChild("Art"))
local Fx = require(Client:WaitForChild("GearFx"))

local GearFxWrap = {}

local V = Vector3.new
local UP = Vector3.yAxis
local FOIL, MINT = Color3.fromHex("BFE4FF"), Color3.fromHex("7CF0C0")
local AROUND, ROWS = 4, 2
local WIDE, HIGH = 3.9, 2.6 -- of one sheet
local span, soft, out, over, keys = Fx.span, Fx.soft, Fx.out, Fx.over, Fx.keys

GearFxWrap.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow

type Sheet = { part: BasePart, foil: { Decal }, turn: number, row: number, gone: boolean, flies: number?, way: Vector3, spin: Vector3, from: CFrame }
type Worn = { player: Player, began: number, sheets: { Sheet }, hits: number, cast: Fx.Cast, edge: { ImageLabel } }
local worn: { [Player]: Worn } = {}

local function root(player: Player): BasePart?
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

-- How much there is to wrap: how wide somebody is with both arms against a plain body of 4 studs, how far the soles are below the middle, and
-- how high the shoulders are above the soles.
type Fit = { wide: number, sole: number, high: number }
local PLAIN: Fit = { wide = 1, sole = 3, high = 4 }
local function measure(player: Player?): Fit
	local character = player and player.Character
	local body, chest = player and root(player), character and (character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")) :: BasePart?
	local arm = character and (character:FindFirstChild("RightUpperArm") or character:FindFirstChild("Right Arm")) :: BasePart?
	local human = character and character:FindFirstChildOfClass("Humanoid")
	if not body or not chest or not arm or not human then
		return PLAIN
	end
	local sole = body.Size.Y / 2 + (if chest.Name == "Torso" then 2 else human.HipHeight)
	return { wide = math.clamp((chest.Size.X + arm.Size.X * 2) / 4, 0.4, 2.5), sole = sole, high = math.clamp(sole + body.CFrame:PointToObjectSpace(chest.Position).Y + chest.Size.Y / 2, 1.5, 9) }
end

-- Where a sheet belongs on a body. round: how much air is in it.
local function place(one: Sheet, body: CFrame, round: number, slips: number, fit: Fit): CFrame
	local tall = fit.high * (if one.row == 1 then 0.36 else 0.76) - fit.sole
	local lean = (if one.row == 1 then 0.10 else -0.10) + 0.05 * math.sin(one.turn * 3)
	return body * CFrame.new(0, tall - slips, 0) * CFrame.Angles(0, one.turn, 0) * CFrame.new(0, 0, (-1.72 - round) * fit.wide) * CFrame.Angles(lean, 0, if one.row == 1 then 0.16 else -0.11)
end

local function put(player: Player, began: number, hits: number, fresh: boolean)
	local sheets: { Sheet } = {}
	local edge: { ImageLabel } = {}
	local model: Fx.Model?
	local calm, fit = Fx.calm(), measure(player)
	local cast: Fx.Cast
	cast = Fx.start(`Wrap {player.UserId}`, began, 200, function(t, dt)
		local body = root(player)
		if not body then
			Fx.stop(cast.name)
			return
		end
		if #sheets == 0 then
			for i = 0, AROUND * ROWS - 1 do
				local row = i // AROUND + 1
				local part = Fx.part(cast, "Foil", V(WIDE, HIGH, 0.06), FOIL)
				part.Transparency = 1
				table.insert(sheets, { part = part, foil = { Fx.picture(part, "GearFoil", Enum.NormalId.Front), Fx.picture(part, "GearFoil", Enum.NormalId.Back) }, turn = (i % AROUND + (if row == 2 then 0.5 else 0)) * math.pi * 2 / AROUND, row = row, gone = false, way = Vector3.zero, spin = Vector3.zero, from = CFrame.identity })
			end
			model = Fx.model(cast, "GearWrapWorn") -- once it sits, the finished model is worn over them, and the glint runs round the sheets
			local home = player == Players.LocalPlayer and player:FindFirstChild("PlayerGui")
			if home then -- foil in the two lower corners of the own view
				local gui = Instance.new("ScreenGui")
				gui.Name, gui.IgnoreGuiInset, gui.DisplayOrder, gui.ResetOnSpawn = "GearFoil", true, 1, false
				for side = 0, 1 do
					local image = Instance.new("ImageLabel")
					image.BackgroundTransparency, image.Image, image.ImageTransparency, image.AnchorPoint = 1, Art.of("FxGearFoil.png"), 1, Vector2.new(0.5, 0.5)
					image.Position, image.Rotation, image.SizeConstraint, image.Size = UDim2.fromScale(side, 1.06), if side == 0 then 38 else -38, Enum.SizeConstraint.RelativeYY, UDim2.fromScale(0.62, 0.44)
					image.Parent = gui
					table.insert(edge, image)
				end
				gui.Parent = home
				table.insert(cast.undo, function()
					gui:Destroy()
				end)
			end
			worn[player].sheets, worn[player].edge = sheets, edge
		end
		local own, far = Fx.own(player), Fx.far(body.Position)
		local sits = fresh and not calm
		local whole = model ~= nil and hits > 0 and (not sits or t > 0.44)
		if model then
			local air = if calm then 0 else 0.022 * math.sin(t * 2.1) + (if sits then 0.07 * keys(t, { 0.44, -1, 0.54, 0.6, 0.64, 0 }) else 0)
			Fx.pose(model, body.CFrame * CFrame.new(0, 0.12 * fit.high - fit.sole, 0), (4.5 * fit.wide + 0.2) / model.size.X * (1 + air), 0.86 * fit.high / model.size.Y * (1 + air * 0.4), if whole and not own and not far then 0 else 1)
		end
		for i, one in sheets do
			if not one.gone then
				-- It is rolled on from the feet up: each sheet swings in from the side, a little too far, and back
				local starts = 0.045 * (i - 1)
				local comes = if sits then over(span(t, starts, starts + 0.16), 2) else 1
				local tug = if sits then 0.24 * keys(t, { 0.38, 0, 0.43, 1, 0.52, -0.35, 0.6, 0 }) else 0
				local breath = if calm then 0 else 0.11 * math.sin(t * 2.1 - one.turn * 1.3 + one.row * 1.1)
				local at = place(one, body.CFrame, (if whole then 0.45 else 0.12) + breath - tug + 1.3 * (1 - comes), 0, fit)
				one.part.CFrame = if comes < 1 and sits then at * CFrame.Angles(0, 1.3 * (1 - comes), 0) else at
				one.part.Size = V(WIDE * fit.wide * math.max(0.05, comes) * (1 + breath * 0.25), HIGH * fit.high / 4 * (1 + breath * 0.2), 0.06)
				-- A glint runs round, by making one sheet after the other a little clearer and brighter
				local round = (t % 3.4) / 0.5 * AROUND
				local lit = if t > 0.42 then math.max(0, 1 - math.abs(round - one.turn / (math.pi * 2) * AROUND - 0.5)) else 0
				for _, foil in one.foil do
					foil.Transparency = if own or far or t < starts then 1 elseif whole then 0.6 - 0.4 * lit else 0.1 - 0.1 * lit
					foil.Color3 = Color3.new(0.86, 0.92, 0.97):Lerp(Color3.new(1.25, 1.25, 1.2), lit)
				end
			end
		end
		for side, image in edge do
			image.ImageTransparency = if own and hits > 0 then 1 - 0.55 * soft(span(t, 0.1, 0.45)) else 1
			image.Position = UDim2.fromScale(side - 1, 1.06 + (if calm then 0 else 0.012 * math.sin(t * 2.1 + side)) + 0.2 * (1 - soft(span(t, 0.1, 0.45))))
		end
		if fresh then
			Fx.beat(cast, t, 0.42, "sits", function()
				GearFxWrap.Sound("BwTug", body.Position, 0.4, 35)
				if not own then
					local spot = Fx.spot(cast, body.CFrame * CFrame.new(1.2, 1.4, -2.3))
					Fx.throw(spot, "GearPop", 1, { Color = MINT, Lifetime = 0.16, Size = NumberSequence.new(0.5, 1.5), Speed = 0 })
				end
			end)
		end
	end)
	worn[player] = { player = player, began = began, sheets = sheets, hits = hits, cast = cast, edge = edge }
end

-- All of it, or the last of it, goes off -----------------------------------------------------------------------------------------------

function GearFxWrap.Pop(event: any)
	local player = Players:GetPlayerByUserId(event.who)
	local body = player and root(player)
	local at = event.at :: Vector3
	if Fx.far(at) then
		return
	end
	local push = (event.push or Vector3.zAxis) * V(1, 0, 1)
	local blow = if push.Magnitude > 0.1 then push.Unit else Vector3.zAxis
	local left = (event.left or 0) :: number
	local now = if player then worn[player] else nil
	local stood = if body then body.CFrame else CFrame.new(at)
	local from = CFrame.lookAlong(at, -blow) -- its front is where it was hit
	local fling: { { part: BasePart, foil: { Decal }, from: CFrame, way: Vector3, spin: Vector3, late: number } } = {}
	local stars: { { spot: Attachment, late: number, item: ParticleEmitter } } = {}
	local scraps: { { part: BasePart, foil: Decal, way: Vector3, turn: number } } = {}
	local last: BasePart
	local own = player ~= nil and Fx.own(player)
	local calm, fit = Fx.calm(), measure(player)
	local floor = at - UP * (fit.sole - 0.05)
	local cast: Fx.Cast
	cast = Fx.start(`Pop {event.who} {left}`, event.when, 1.45, function(t)
		if not last then
			-- Its own sheets, which the wrap has just lost: all, or every second one
			for i = 1, AROUND * ROWS do
				if left == 0 or i % 2 == 0 then
					local part = Fx.part(cast, "Foil", V(WIDE, HIGH, 0.06), FOIL)
					part.Transparency = 1
					local one = { turn = ((i - 1) % AROUND + (if i > AROUND then 0.5 else 0)) * math.pi * 2 / AROUND, row = (i - 1) // AROUND + 1 } :: any
					local sits = place(one, stood, 0.12, 0, fit)
					local way = (sits.LookVector * V(1, 0, 1)).Unit
					local side = way:Dot(-blow)
					table.insert(fling, { part = part, foil = { Fx.picture(part, "GearFoil", Enum.NormalId.Front), Fx.picture(part, "GearFoil", Enum.NormalId.Back) }, from = sits, way = (way * (15 + 7 * Fx.roll(cast.seed, i)) + blow * 8 + UP * (9 + 10 * Fx.roll(cast.seed, i + 9))), spin = V(Fx.roll(cast.seed, i + 3) - 0.5, Fx.roll(cast.seed, i + 5) - 0.5, Fx.roll(cast.seed, i + 7) - 0.5) * 18, late = 0.04 + 0.17 * (1 - side) / 2 })
				end
			end
			for i = 0, 11 do -- stars in two rings, from the spot that was hit to the other side
				local turn = (i // 2 + 0.25 * (i % 2)) / 6 * math.pi * 2
				local away = math.abs((turn + math.pi) % (math.pi * 2) - math.pi) / math.pi
				local spot = Fx.spot(cast, from * CFrame.Angles(0, turn, 0) * CFrame.new(0, (if i % 2 == 0 then 1.2 else -1.3) + 0.6 * (Fx.roll(cast.seed, i) - 0.5), -2.3))
				table.insert(stars, { spot = spot, late = 0.035 + 0.17 * away, item = Fx.emitter(spot, "GearPop", { Lifetime = 0.17, Speed = NumberRange.new(0), LightInfluence = 0.1, Rotation = NumberRange.new(0, 90), Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(0.25, if away < 0.1 then 3.9 else 1.3 + 1.1 * Fx.roll(cast.seed, i + 30)), NumberSequenceKeypoint.new(1, if away < 0.1 then 3 else 1.1) }) }) })
			end
			for i = 1, 4 do
				local part = Fx.part(cast, "Scrap", V(0.9, 0.9, 0.05), FOIL)
				part.Transparency = 1
				local turn = i * 1.7 + cast.seed
				scraps[i] = { part = part, foil = Fx.picture(part, "GearFoil", Enum.NormalId.Front), way = V(math.sin(turn) * (4 + i), 15 + 3 * i, math.cos(turn) * (4 + i)) + blow * 5, turn = turn }
			end
			last = Fx.part(cast, "LastBubble", V(0.7, 0.7, 0.7), FOIL)
			;(last :: any).Shape = Enum.PartType.Ball
			last.Transparency = 1
		end
		Fx.beat(cast, t, 0, "pop", function()
			GearFxWrap.Sound("BwPop", at, 0.9, 90)
			Fx.throw(Fx.spot(cast, CFrame.new(floor + UP * 0.6)), "GearToner", 7, { Color = Fx.ground(floor).color:Lerp(Color3.new(1, 1, 1), 0.4), EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(9, 18), SpreadAngle = Vector2.new(86, 86), Drag = 5, Lifetime = NumberRange.new(0.5, 0.8), Size = Fx.swell(0.6, 2, 2.3, 0.2) })
		end)
		for i, star in stars do
			Fx.beat(cast, t, star.late, `star{i}`, function()
				if not (calm and i % 2 == 0) then
					star.item:Emit(1)
				end
			end)
		end
		Fx.beat(cast, t, 0.05, "bits", function() -- small foil bits, which say how loud it was
			Fx.throw(Fx.spot(cast, CFrame.new(at)), "GearScrap", 12, { Color = FOIL, EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(12, 34), SpreadAngle = Vector2.new(100, 100), Drag = 2.5, Acceleration = UP * -22, Lifetime = NumberRange.new(0.6, 1.1), Size = NumberSequence.new(0.5, 0.3) })
		end)
		for _, one in fling do
			local u = t - one.late
			local pressed = one.late < 0.07 -- two frames of a dent where it was hit
			if u < 0 then
				one.part.CFrame = one.from * CFrame.new(0, 0, if pressed then 0.8 * out(t / 0.03) else -0.15 * span(t, 0, one.late))
			else
				local slow = (1 - math.exp(-3.2 * u)) / 3.2
				local spot = one.from.Position + one.way * slow - UP * 26 * u * u
				one.part.CFrame = CFrame.new(V(spot.X, math.max(spot.Y, floor.Y + 0.1), spot.Z)) * one.from.Rotation * CFrame.Angles(one.spin.X * slow * 1.6, one.spin.Y * slow * 1.6, one.spin.Z * slow * 1.6)
				local torn = 1 - 0.45 * out(span(u, 0, 0.1)) - 0.2 * span(u, 0.1, 0.7)
				one.part.Size = V(WIDE * torn, HIGH * torn, 0.06)
			end
			for _, foil in one.foil do
				foil.Transparency = if own and u < 0.08 then 1 else 0.05 + 0.95 * soft(span(u, 0.42, 0.72))
			end
		end
		for i, one in scraps do -- they bounce twice and lie still
			local u, high, first = t - 0.05, 0, 2 * one.way.Y / 90
			local run = math.min(u, first * 1.75)
			if u < first then
				high = one.way.Y * u - 45 * u * u
			elseif u < first * 1.5 then
				local v = u - first
				high = one.way.Y * 0.5 * v - 45 * v * v
			elseif u < first * 1.75 then
				local v = u - first * 1.5
				high = one.way.Y * 0.25 * v - 45 * v * v
			end
			local lies = span(u, first * 1.4, first * 1.75)
			one.part.CFrame = CFrame.new(floor + V(one.way.X * run, 0.08 + 0.01 * i + math.max(0, high), one.way.Z * run)) * CFrame.Angles(0, one.turn, 0) * CFrame.Angles((1 - lies) * (one.turn + run * 9) + math.pi / 2 * lies, 0, (1 - lies) * run * 7)
			one.foil.Transparency = if u < 0 then 1 else soft(span(t, 1.15, 1.45))
		end
		-- The last bubble. It thinks about it
		local lies = floor + blow * 2.6 + blow:Cross(UP) * 1.1 + UP * 0.35
		local size = if t < 0.3 then 0.01 else 0.7 * over(span(t, 0.3, 0.45), 2) * (1 + 0.35 * soft(span(t, 0.98, 1.1)) + (if t > 0.8 then 0.05 * math.sin(t * 60) else 0))
		last.Transparency = if t < 0.3 or t > 1.1 then 1 else 0.25
		last.Size, last.CFrame = Vector3.one * math.max(0.05, size), CFrame.new(lies)
		Fx.beat(cast, t, 1.1, "pip", function()
			GearFxWrap.Sound("BwPip", lies, 0.4, 30)
			Fx.throw(Fx.spot(cast, CFrame.new(lies + UP * 0.2)), "GearPop", 1, { Lifetime = 0.15, Speed = 0, Size = NumberSequence.new(0.5, 1.3), LightInfluence = 0.1 })
		end)
	end)
	if now then
		for i, one in now.sheets do
			if left == 0 or i % 2 == 0 then
				one.gone = true
				one.part:Destroy()
			else
				one.turn += math.pi / AROUND * 0.25 -- what is left closes up
			end
		end
		if left == 0 then
			Fx.stop(now.cast.name)
			if player then
				worn[player] = nil
			end
		else
			now.hits = left
		end
	end
end

-- The air goes out: nobody has hit it, its time is over.
function GearFxWrap.Off(event: any)
	local player = Players:GetPlayerByUserId(event.who)
	local now = if player then worn[player] else nil
	if not player or not now then
		return
	end
	worn[player] = nil
	Fx.stop(now.cast.name)
	local body = root(player)
	if not body or Fx.far(body.Position) or Fx.own(player) then
		return
	end
	local sheets: { any } = {}
	local cast: Fx.Cast
	cast = Fx.start(`Sag {player.UserId}`, event.when, 0.9, function(t)
		local here = root(player)
		if not here then
			Fx.stop(cast.name)
			return
		end
		if #sheets == 0 then
			for i = 0, AROUND - 1 do
				local part = Fx.part(cast, "Foil", V(WIDE, HIGH, 0.06), FOIL)
				part.Transparency = 1
				table.insert(sheets, { part = part, foil = Fx.picture(part, "GearFoil", Enum.NormalId.Front), turn = i * math.pi / 2 + 0.3, row = i % 2 + 1 })
			end
		end
		for i, one in sheets do
			local u = span(t, 0.05 * i, 0.55 + 0.08 * i)
			local low = if one.row == 1 then 1.5 else 3.5
			one.part.CFrame = place(one, here.CFrame, -0.15 + 0.5 * u, low * u * u, measure(player)) * CFrame.Angles(-0.9 * u, 0, 0.2 * math.sin(u * 9))
			one.part.Size = V(WIDE, HIGH * (1 - 0.6 * u), 0.06)
			one.foil.Transparency = 0.1 + 0.9 * soft(span(t, 0.5, 0.88))
		end
	end)
end

function GearFxWrap.Cast(event: any)
	local player = Players:GetPlayerByUserId(event.who)
	if player and root(player) then
		GearFxWrap.Sound("BwWrap", event.at, 0.5, 40)
		Fx.stop(`Sag {player.UserId}`)
		put(player, event.when, (player:GetAttribute("Wrapped") or 1) :: number, true)
	end
end

-- Called a few times each second: whoever comes later sees what is worn, and nothing stays that is no longer worn.
function GearFxWrap.Watch(player: Player, clock: number)
	local hits, now = player:GetAttribute("Wrapped") :: number?, worn[player]
	if now and (now.cast.gone or (not hits and clock - now.began > 1)) then
		Fx.stop(now.cast.name)
		worn[player], now = nil, nil
	end
	if hits and not now and root(player) then
		put(player, clock, hits, false)
	end
end

function GearFxWrap.Gone(player: Player)
	if worn[player] then
		Fx.stop(worn[player].cast.name)
		worn[player] = nil
	end
end

return GearFxWrap
