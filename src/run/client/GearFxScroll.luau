--!strict
-- The forbidden stapler scroll, see vfx/GearScroll/BRIEF.md. A hand slaps the end of an endless form on the floor, it unrolls in a spiral,
-- writes, ticks and signs itself, and torn pages close the sky. Then nothing for a moment. Then staples as large as doors. They hit no
-- one. They nail down shadows, and whoever belongs to one pulls at it like at chewing gum. Only looks: the server holds the monsters.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Client = script.Parent
local Fx = require(Client:WaitForChild("GearFx"))
local Hands = require(Client:WaitForChild("Controllers"):WaitForChild("HandsController"))
local Poses = require(Client:WaitForChild("Poses"))
local Shock = require(Client:WaitForChild("GearFxShock"))

local GearFxScroll = {}

local V, CF, A, N = Vector3.new, CFrame.new, CFrame.Angles, NumberRange.new
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local PAPER, INK, FRESH, TAR, STEEL, LAMP = Color3.fromHex("EFD9A8"), Color3.fromHex("C9480A"), Color3.fromHex("E8780E"), Color3.fromHex("0D0C13"), Color3.fromHex("8C919C"), Color3.fromHex("FF9A3C")
local BEGINS = 1.4 -- seconds before the hit, as the effect was drawn
local SLAP, ROLLS, WRITES, CLOSES, STILL = -1.24, -0.66, -0.98, -0.95, -0.2 -- the hand is down, the roll has run out, the ink begins, the pages rise, nothing moves
local BACK, TING = 2.3, 1.75 -- seconds after the hit: it rolls up again, and the small staple
local BANDS, EIGHTH, GROW = 14, math.pi / 4, 1.10 -- of the spiral, as its bands were built
local NEAR = 8 -- studs from the middle to the middle of a band, as it was built
local span, soft, out, over, keys, roll = Fx.span, Fx.soft, Fx.out, Fx.over, Fx.keys, Fx.roll

GearFxScroll.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow

local RAISES = { -- the scroll high over the head
	Root = CF(0, 0.05, 0), Waist = A(0.18, -0.25, 0), Neck = A(-0.1, 0.1, 0), RightShoulder = A(2.9, 0, -0.1), RightElbow = A(0.3, 0, 0), LeftShoulder = A(0.5, 0, -0.5), LeftElbow = A(0.6, 0, 0),
	LeftHip = A(0.25, 0, -0.2), RightHip = A(-0.15, 0, 0.2), LeftKnee = A(-0.35, 0, 0), RightKnee = A(-0.3, 0, 0),
} :: Poses.Pose
local SLAPS = { -- on one knee, one flat hand on the floor
	Root = CF(0, -1.45, -0.1) * A(-0.35, 0, 0), Waist = A(-0.45, 0.25, 0), Neck = A(0.55, -0.1, 0), RightShoulder = A(0.95, 0.1, 0.1), RightElbow = A(0.1, 0, 0), RightWrist = A(0.5, 0, 0), LeftShoulder = A(0.2, 0, -0.9), LeftElbow = A(1.1, 0, 0),
	LeftHip = A(1.7, 0, -0.25), LeftKnee = A(-1.75, 0, 0), LeftAnkle = A(0.35, 0, 0), RightHip = A(0.1, 0, 0.3), RightKnee = A(-1.85, 0, 0), RightAnkle = A(-0.5, 0, 0),
} :: Poses.Pose

-- The own hand: up, and down on the floor in front.
local function slaps(when: number, pace: number)
	Hands.Sign = function()
		local t = workspace:GetServerTimeNow() - when
		t = if t < 0 then t / pace else t
		if t < -BEGINS or t > 0.35 then
			return nil
		end
		local up = soft(span(t, -BEGINS, SLAP - 0.07))
		local down = span(t, SLAP - 0.07, SLAP) ^ 2
		local away = soft(span(t, 0.05, 0.35))
		local presses = if t > STILL - 0.05 and not Fx.calm() then 0.03 * math.sin(t * 70) else 0
		return { V(0.5 - 0.2 * down, -1.6 + 1.9 * up - 1.55 * down - 1.2 * away + presses, -2.2 - 0.5 * down), V(-0.1, 1 - 1.15 * down, -0.35 - 0.75 * down), V(-1, 0, 0.1) }, nil
	end
end

local function lit(model: Fx.Model, color: Color3)
	for _, piece in model.pieces do
		piece.part.Color = color
	end
end

-- One staple: from high above with its lines, into the floor, trembling, and out again. t: seconds since it hit. stays: until it comes out.
type Staple = { model: Fx.Model, lines: Fx.Model, cracks: { Fx.Model }, at: CFrame, size: number, side: number, heard: boolean }
local function forge(cast: Fx.Cast, at: CFrame, size: number, seed: number): Staple
	return {
		model = Shock.bring(cast, "GearScrollStaple", V(4.6, 6.5, 0.8), STEEL), lines = Shock.bring(cast, "GearScrollStreaks", V(4.4, 9, 0.5), PAPER),
		cracks = { Shock.bring(cast, "GearScrollCrack", V(2, 0.2, 2), TAR), Shock.bring(cast, "GearScrollCrack", V(2, 0.2, 2), TAR) }, at = at * A(0, 0, (roll(seed, 3) - 0.5) * 0.16), size = size, side = if roll(seed, 5) > 0.5 then 1 else -1, heard = false,
	}
end
local DEEP = 0.9 -- so much of the legs is in the floor
local function drive(cast: Fx.Cast, one: Staple, t: number, stays: number, calm: boolean, tint: Color3, loud: number)
	local falls = if calm then 0.1 else 0.17
	local leaves = t - stays
	if t < -falls or leaves > 0.55 then
		Fx.hide(one.model)
		Fx.hide(one.lines)
		for _, crack in one.cracks do
			Fx.hide(crack)
		end
		return
	end
	local stand = one.at * CF(0, -DEEP * one.size, 0)
	if t < 0 then
		local high = (-t / falls) * 26
		Fx.set(one.model, stand * CF(0, high, 0) * A(0, 0, one.side * 0.25 * (-t / falls)), V(1, 1.15, 1) * one.size)
		if not calm then
			Fx.set(one.lines, stand * CF(0, high + 1.5, 0), V(1, 1.5, 1) * one.size, 0.1)
		end
	elseif leaves < 0 then
		local rings = if calm then 0 else 0.13 * math.sin(t * 58) * (1 - span(t, 0, 0.45)) ^ 2
		local squash = keys(t, { 0, 0.82, 0.05, 1.07, 0.12, 0.98, 0.2, 1 })
		Fx.set(one.model, stand * A(rings * 0.5, 0, rings), V(1 + (1 - squash) * 0.6, squash, 1) * one.size)
		if t < 0.12 and not calm then
			Fx.set(one.lines, stand * CF(0, 1.5, 0), V(1 - t * 6, 1.5 - t * 4, 1 - t * 6) * one.size, 0.1 + t * 6)
		else
			Fx.hide(one.lines)
		end
	else -- it wriggles out, hops and is gone
		Fx.hide(one.lines)
		local u = leaves / 0.55
		Fx.set(one.model, stand * CF(0, 5 * u * (1.35 - u) * one.size, 0) * A(u * 2.2, 0, one.side * u * 4.5), V(1, 1, 1) * one.size * (1 - u ^ 3))
	end
	for i, crack in one.cracks do
		local u = if t < 0 then 0 else over(span(t, 0, 0.09), 2) * (1 - soft(span(leaves, 0.05, 0.5)))
		if u <= 0.01 then
			Fx.hide(crack)
		else
			Fx.set(crack, one.at * CF(if i == 1 then 1.9 * one.size else -1.9 * one.size, 0.03, 0) * A(0, i * 2.1 + one.size * 7, 0), V(u, math.min(1, u), u) * one.size * 0.95)
		end
	end
	if t >= 0 and not one.heard then
		one.heard = true
		if t < 0.5 then
			GearFxScroll.Sound("NsStaple", one.at.Position, loud, 110)
			if not calm then
				for _, x in { -1.9, 1.9 } do
					local foot = Fx.spot(cast, one.at * CF(x * one.size, 0.2, 0))
					Fx.throw(foot, "GearScrap", 5, { Color = PAPER, EmissionDirection = Enum.NormalId.Top, Speed = N(10, 26), SpreadAngle = Vector2.new(50, 50), Acceleration = UP * -38, Drag = 1.4, Lifetime = N(0.7, 1.3), Size = Fx.swell(0.3, 0.75, 0.5, 0.25) })
					Fx.throw(foot, "HugeClods", 3, { Color = tint, EmissionDirection = Enum.NormalId.Top, Speed = N(14, 30), SpreadAngle = Vector2.new(48, 48), Acceleration = UP * -80, RotSpeed = N(-260, 260), Lifetime = N(0.4, 0.8), Size = Fx.swell(0.3, 0.6, 0.4, 0.2) })
					Fx.throw(foot, "HugeDust", 2, { Color = tint:Lerp(Color3.new(1, 1, 1), 0.45), EmissionDirection = Enum.NormalId.Top, Speed = N(4, 11), SpreadAngle = Vector2.new(85, 85), Drag = 3, Lifetime = N(0.5, 0.9), Size = Fx.swell(0.8, 2.4, 2.8, 0.3) })
				end
			end
		end
	end
end

-- Where the spiral is after so many bands, in the plane of its middle: how large, and how far it has turned.
type Band = { model: Fx.Model, at: CFrame, size: number, there: boolean }
type Word = { model: Fx.Model, at: CFrame, size: number, long: boolean, from: number }

local held: { [number]: { Vector3 } } = {} -- where somebody is nailed down, per player: no other staple may stand there

function GearFxScroll.Cast(event: any)
	if Fx.far(event.at) then
		return
	end
	local player = Players:GetPlayerByUserId(event.by)
	local calm, heard = Fx.calm(), GearFxScroll.Sound
	held[event.by] = {}
	local mine = player == Players.LocalPlayer
	local pace = math.max(0.3, event.when - (event.from or event.when - BEGINS)) / BEGINS
	local at, radius = event.at :: Vector3, (event.radius or 24) :: number
	local body = player and player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local face = if body then CFrame.lookAlong(Vector3.zero, body.CFrame.LookVector * FLAT).Rotation else CFrame.identity
	local first = 4.5 * math.min(radius, 27) / 24 / NEAR -- the size of the first band
	local home = CF(at) * face * A(0, 1.1, 0) -- it starts at the hand, in front on the right
	local start = home
	local bands: { Band }, words: { Word }, staples: { { one: Staple, late: number } } = {}, {}, {}
	local pages: { { model: Fx.Model, turn: number, far: number, high: number, late: number, size: number } } = {}
	local roller: Fx.Model, small: Fx.Model
	local lamp: PointLight, glow: Attachment
	local reach, built, high, tint = 0, false, 14, PAPER
	local function along(s: number): (CFrame, number) -- the edge where the paper runs out after s bands
		local size = first * GROW ^ s
		return home * A(0, s * EIGHTH, 0), size
	end
	local cast: Fx.Cast
	cast = Fx.start(`Scroll {event.by}`, event.when, 3.5, function(t)
		t = if t < 0 then t / pace else t
		if not built then
			built = true
			tint = Shock.floor(at, 8):Lerp(Color3.new(1, 1, 1), 0.12)
			local top = Fx.ray(at + UP * 3, UP * 30)
			high = math.clamp((if top then top.Position.Y - at.Y else 30) - 2, 7, 19)
			-- It slips under furniture and stops at a wall, so it begins where it gets furthest
			local plain, best = home, -1
			for k = 0, 7 do
				home = plain * A(0, k * EIGHTH, 0)
				local s = 0
				while s < BANDS do
					local place, size = along(s + 0.5)
					local middle = place * V(NEAR * size, 0, 0)
					if Fx.ray(at + UP * 5, (middle - at) * FLAT) then
						break
					end
					s += 1
				end
				if s > best then
					best, reach, start = s, s, home
				end
				if s >= BANDS then
					break
				end
			end
			home = start
			for i = 1, reach do
				local place, size = along(i - 0.5)
				local middle = place * V(NEAR * size, 0, 0)
				local floor = Fx.ray(middle + UP * 1.2, UP * -2.6)
				local lift = (if floor then floor.Position.Y else at.Y) - at.Y + 0.02 * i
				local from = along(i - 1)
				table.insert(bands, { model = Shock.bring(cast, if i % 2 == 1 then "GearScrollBandA" else "GearScrollBandB", V(3.4, 0.1, 6), PAPER), at = from + UP * lift, size = first * GROW ^ (i - 1), there = false })
				if i > 1 and (not calm or i % 2 == 0) and Fx.few(10) >= (if i % 2 == 0 then 1 else 6) then
					local kind = ({ "Sign", "Seal", "Ticks" })[i % 3 + 1]
					local where = along(i - 1 + (if i % 2 == 1 then 0.74 else 0.16))
					local model = Shock.bring(cast, `GearScroll{kind}`, V(2, 0.05, 1.4), INK)
					Shock.plain(model, FRESH, Enum.Material.Neon)
					local wide = size * (if kind == "Sign" then 0.68 else 0.92)
					table.insert(words, { model = model, at = where * CF(NEAR * size, lift + 0.14 * size + 0.06, 0) * (if kind == "Sign" then A(0, math.pi / 2, 0) else CFrame.identity), size = wide, long = kind == "Sign", from = (i - 1) / BANDS })
				end
			end
			roller = Shock.bring(cast, "GearScrollRoller", V(4, 2, 2), PAPER)
			for i = 1, if calm then 6 else Fx.few(18) do
				table.insert(pages, { model = Shock.bring(cast, "GearScrollPage", V(3, 0.1, 4), PAPER), turn = (i + 0.5 * roll(cast.seed, i)) / (if calm then 6 else Fx.few(18)) * 6.283, far = radius * (0.40 + 0.16 * roll(cast.seed, i + 30)), high = high - 1.6 * roll(cast.seed, i + 60), late = 0.3 * roll(cast.seed, i + 90), size = 0.85 + 0.6 * roll(cast.seed, i + 120) })
			end
			for i, spot in event.spots or {} do
				if not calm or i % 3 == 1 then
					table.insert(staples, { one = forge(cast, CF(spot.at) * A(0, spot.turn, 0), spot.size, cast.seed + i), late = spot.late })
				end
			end
			small = Shock.bring(cast, "GearScrollStaple", V(4.6, 6.5, 0.8), STEEL)
			glow = Fx.spot(cast, CF(at + UP * 4))
			lamp = Fx.light(cast, LAMP, 30)
			lamp.Parent = glow
		end
		local count = #bands
		-- How far it has run out. It goes back the same way, only faster
		local s = if t < SLAP then 0 elseif t < BACK then reach * out(span(t, SLAP, ROLLS), 1.7) else reach * (1 - soft(span(t, BACK, BACK + 0.55)))
		for i, one in bands do
			if s < i - 0.55 then
				one.there = false
				Fx.hide(one.model)
			else
				local since = math.clamp((s - i + 0.55) * 1.2, 0, 1)
				local slams = if t > 0 and t < 0.35 and not calm then 0.5 * math.sin(t * 40 - i) * (1 - t / 0.35) else 0
				Fx.set(one.model, one.at, V(one.size, one.size * (1 + 2.6 * (1 - out(since, 2)) + slams), one.size))
				one.there = true
			end
		end
		if t > SLAP and s > 0.02 and count > 0 then
			local place, size = along(math.min(s, count))
			local spins = s * 7 + (if t > ROLLS and t < STILL then (t - ROLLS) * 9 * (1 - span(t, ROLLS, STILL)) else 0)
			local lift = bands[math.clamp(math.ceil(s), 1, count)].at.Position.Y
			local hops = if t < ROLLS and not calm then 0.12 * math.abs(math.sin(t * 50)) else 0
			local here = place * V(NEAR * size, 0, 0)
			Fx.set(roller, CF(here.X, lift + hops, here.Z) * place.Rotation * CF(0, 1.08 * size, 0) * A(-spins, 0, 0) * CF(0, -1.08 * size, 0), Vector3.one * size * (1.18 - 0.35 * s / BANDS) * (if t > BACK + 0.4 then 1 - span(t, BACK + 0.4, BACK + 0.55) else 1))
		elseif body and t <= SLAP then -- still in the hand
			local hand = player and player.Character and player.Character:FindFirstChild("RightHand") :: BasePart?
			if hand and not Fx.own(player) then
				Fx.set(roller, CF(hand.Position) * body.CFrame.Rotation * A(0, 0, 0) * CF(0, -0.3, 0), Vector3.one * 0.34 * over(span(t, -BEGINS, -BEGINS + 0.1), 2))
			else
				Fx.hide(roller)
			end
		else
			Fx.hide(roller)
		end

		-- It fills itself in
		for i, word in words do
			local starts = WRITES + 0.55 * word.from + 0.06 * (i % 3)
			local u = if calm then span(t, starts, starts + 0.3) else out(span(t, starts, starts + 0.2), 2)
			local gone = if t > BACK then span(t, BACK, BACK + 0.15) else 0
			if u <= 0 or gone >= 1 then
				Fx.hide(word.model)
			else
				local flares = math.max(1 - span(t, starts + 0.1, starts + 0.5), if t > STILL - 0.12 and t < 0.12 then 1 else 0, 0.35 * span(t, 1.4, 0))
				lit(word.model, INK:Lerp(FRESH, flares))
				local size = word.size * (1 + 0.16 * (if t < 0.2 and t > -0.05 then 1 else 0))
				if word.long then -- written from its left end
					Fx.set(word.model, word.at * CF(-2.5 * size * (1 - u), 0, 0), V(size * math.max(u, 0.02), size, size * (1 - gone)))
				else
					Fx.set(word.model, word.at * A(0, (1 - u) * 0.9, 0), V(1, 1, 1) * size * over(u, 1.5) * (1 - gone))
				end
				if u < 1 and u > 0 then
					Fx.beat(cast, t, starts, `writes {i}`, function()
						if i % 2 == 1 then
							heard("NsWrite", word.at.Position, 0.35, 45)
						end
					end)
				end
			end
		end

		-- Torn pages close the sky, hold their breath, and fall
		for i, page in pages do
			local u = soft(span(t, CLOSES + page.late, CLOSES + page.late + 0.42))
			local falls = math.max(0, t - 0.15 - page.late * 1.6)
			local sinks = math.min(falls * 7, page.high - 0.4)
			local ends = span(t, BACK - 0.1 + page.late, BACK + 0.35 + page.late)
			if u <= 0.01 or ends >= 1 then
				Fx.hide(page.model)
			else
				local turns = if t < STILL then page.turn + (t + 1) * 1.1 * (1 - 0.5 * span(t, -0.6, STILL)) else page.turn + 0.8 * 0.55 + falls * 0.35
				local far = page.far * (0.25 + 0.75 * u) + falls * 3.4
				local lies = sinks >= page.high - 0.45
				local sway = if calm or lies or t < 0.15 then 0 else math.sin(falls * 5 + i)
				local where = at + V(math.sin(turns) * far, page.high * u - sinks, math.cos(turns) * far)
				local near = (where - workspace.CurrentCamera.CFrame.Position).Magnitude < 5 -- never right before the eyes
				Fx.set(page.model, CF(where) * A(0, turns + math.pi / 2, 0) * A(sway * 0.5 + (1 - u) * 2, 0, (if lies then 0 else 0.35) + sway * 0.4), V(1, if lies then 0.35 else 1, 1) * page.size * (1 - ends) * (if near then 0.01 else 1))
			end
		end

		for _, row in staples do
			local taken = false
			for _, place in held[event.by] or {} do
				taken = taken or ((place - row.one.at.Position) * FLAT).Magnitude < 2.6 + 2 * row.one.size
			end
			drive(cast, row.one, if taken then -1 else t - row.late, BACK - 0.35 + row.late * 0.5 - row.late, calm, tint, 0.45)
		end

		-- And one of the usual size
		local head = player and player.Character and player.Character:FindFirstChild("Head") :: BasePart?
		if head and t > TING - 0.5 and t < 3.3 and not Fx.own(player) then
			local u = span(t, TING - 0.5, TING)
			local spot = head.CFrame * CF(0, head.Size.Y * 0.5 + 0.45, 0)
			Fx.set(small, if u < 1 then CF(spot.Position + UP * (1 - u) * 9) * A(0, t * 9, 0) else spot * CF(0, -0.1, 0) * A(0, 0.5, 0.12), Vector3.one * 0.13 * (1 - span(t, 3.1, 3.3)))
			Fx.beat(cast, t, TING, "ting", function()
				heard("NsTing", spot.Position, 0.6, 45)
			end)
		else
			Fx.hide(small)
		end

		lamp.Brightness = keys(t, { SLAP - 0.02, 0, SLAP, if Fx.flashes() then 4 else 1, SLAP + 0.25, 0.4, STILL, 0.7, -0.02, 0.3, 0, if Fx.flashes() then 3 else 1, 0.3, 0.5, BACK, 0.4, BACK + 0.4, 0 }) * Fx.dim()
		lamp.Enabled = lamp.Brightness > 0.02
		glow.WorldPosition = at + UP * (if t < SLAP + 0.2 then 2 else 8)
		Fx.beat(cast, t, SLAP, "slaps", function()
			heard("NsSlap", at, 0.9, 80)
			heard("NsUnroll", at, 0.6, 60)
			if not calm then
				local spot = Fx.spot(cast, CF(at + face * V(0.4, 0.3, -2)))
				Fx.throw(spot, "GearScrap", 9, { Color = PAPER, EmissionDirection = Enum.NormalId.Top, Speed = N(10, 24), SpreadAngle = Vector2.new(75, 75), Acceleration = UP * -30, Drag = 1.5, Lifetime = N(0.6, 1.2), Size = Fx.swell(0.25, 0.6, 0.4, 0.2) })
				Fx.throw(spot, "HugeStar", 3, { Color = Color3.fromHex("FFE0A0"), EmissionDirection = Enum.NormalId.Top, Speed = N(8, 18), SpreadAngle = Vector2.new(80, 80), Drag = 3, Lifetime = N(0.2, 0.32), Size = Fx.swell(0.4, 1.2, 0.2, 0.3) })
			end
		end)
		Fx.beat(cast, t, STILL, "still", function()
			heard("NsStill", at, 0.6, 60)
		end)
		Fx.beat(cast, t, 0, "hit", function()
			if mine then
				Fx.ink(cast, at + face * V(0, 3, -12))
			end
		end)
		Fx.beat(cast, t, BACK, "back", function()
			heard("NsUnroll", at, 0.5, 50)
		end)
		if mine and not calm then
			Fx.push(keys(t, { -1.4, 0, SLAP, 3, SLAP + 0.05, -5, ROLLS, 2, STILL, 5, -0.01, 6, 0.05, -7, 0.5, 0 }), 0)
		end
	end)
	local link = RunService.Stepped:Connect(function()
		local character = player and player.Character
		local t = workspace:GetServerTimeNow() - event.when
		t = if t < 0 then t / pace else t
		if character and character.Parent and t > -BEGINS and t < 1 and not Fx.own(player) then
			local down = span(t, SLAP - 0.08, SLAP) ^ 2
			if down < 1 then
				Poses.apply(character, RAISES, soft(span(t, -BEGINS, SLAP - 0.12)) * (1 - down))
			end
			if down > 0 then
				Poses.apply(character, SLAPS, down * (1 - soft(span(t, 0.55, 1))))
			end
		end
	end)
	if mine then
		slaps(event.when, pace)
	end
	table.insert(cast.undo, function()
		link:Disconnect()
		if mine then
			Hands.Sign = nil
		end
	end)
end

-- Somebody is held by their shadow. event.way: where it lies, event.stops: until it lets go.
function GearFxScroll.Nail(event: any)
	local body = event.body :: Model?
	local root = body and body.Parent and (body.PrimaryPart or body:FindFirstChildWhichIsA("BasePart")) :: BasePart?
	if not body or not root or not event.way or Fx.far(event.at) then
		return
	end
	local way, far, calm = event.way :: Vector3, (event.far or 6) :: number, Fx.calm()
	local stays = (event.stops or event.when + 5) - event.when
	local axis, lead = UP:Cross(way).Unit, math.max(0.1, event.when - (event.from or event.when - 0.3))
	local wide = math.clamp(math.max(root.Size.X, root.Size.Z) / 5, 0.8, 2.2)
	local offset = event.at - root.Position
	local spot = (event.at + way * far) :: Vector3
	local foot = Fx.ray(spot + UP * 3, UP * -6)
	spot = V(spot.X, if foot then foot.Position.Y else spot.Y, spot.Z)
	local tint = Shock.floor(spot, 2):Lerp(Color3.new(1, 1, 1), 0.12)
	local name = `Nailed {Fx.id(body)}`
	local places = held[event.by] or {}
	held[event.by] = places
	table.insert(places, event.at)
	table.insert(places, spot)
	local cast: Fx.Cast
	local shadow: Fx.Model, rim: Fx.Model, one: Staple
	cast = Fx.start(name, event.when, stays + 0.7, function(t)
		if not body.Parent then
			Fx.stop(name)
			return
		end
		if not shadow then
			shadow = Shock.bring(cast, "GearScrollShadow", V(3, 0.1, 8), TAR)
			rim = Shock.bring(cast, "GearScrollShadow", V(3, 0.1, 8), INK) -- glows round it, or nobody would see it on a dark floor
			Shock.plain(rim, INK, Enum.Material.Neon)
			one = forge(cast, CFrame.lookAlong(spot, way), math.clamp(wide, 0.85, 1.35), cast.seed)
		end
		-- It pulls with everything it has, and is pulled back
		local beat = 0.95 + 0.25 * roll(cast.seed, 9)
		local u = if t > 0.15 and t < stays then ((t - 0.15) % beat) / beat else 0
		local pulls = if t < 0.15 or t > stays then 0 else keys(u, { 0, 0, 0.45, 1, 0.62, 0.92, 0.7, -0.25, 0.8, 0.1, 1, 0 })
		local shivers = if pulls > 0.6 and not calm then 0.03 * math.sin(t * 60) else 0
		local trips = keys(t, { stays, 0, stays + 0.12, 1, stays + 0.5, 0 })
		local much = if calm then 0.15 else 0.52
		Fx.Tugs[body] = CFrame.fromAxisAngle(axis, -(pulls * much + shivers) + (if t > -0.1 and t < 0.15 then 0.25 * math.sin(span(t, -0.1, 0.15) * math.pi) else 0) - trips * 0.3)
		local feet = V(root.Position.X + offset.X, event.at.Y, root.Position.Z + offset.Z)
		local line = (spot - feet) * FLAT
		local long = math.max(1, line.Magnitude)
		local comes = if t < 0 then soft(span(t, -lead, -0.03)) else 1 - soft(span(t, stays, stays + 0.16)) -- it snaps back under its owner
		if comes <= 0.02 then
			Fx.hide(shadow)
			Fx.hide(rim)
		else
			local thin = 1 - 0.16 * math.max(0, pulls)
			local lies = CFrame.lookAlong(feet + UP * 0.09, line.Unit) * CF(0, 0, 0.35 * math.max(0, pulls))
			local across, down = wide * (0.35 + 0.65 * comes) * thin, long / 6.1 * comes
			Fx.set(shadow, lies * A(0, math.pi, 0), V(across, 1, down))
			lit(rim, INK:Lerp(FRESH, math.clamp(pulls, 0, 1)))
			Fx.set(rim, lies * CF(0, -0.05, 0.16) * A(0, math.pi, 0), V(across * (1.12 + 0.05 * math.max(0, pulls)), 1, down * 1.05))
		end
		drive(cast, one, t, stays, calm, tint, 0.9)
		if t > 0.3 and t < stays and u > 0.3 and u < 0.45 then
			Fx.beat(cast, t, 0.15 + math.floor((t - 0.15) / beat) * beat + 0.3 * beat, `strain {math.floor((t - 0.15) / beat)}`, function()
				GearFxScroll.Sound("NsStrain", root.Position, 0.35, 45)
				if not calm then
					local above = Fx.spot(cast, CF(root.Position + UP * (root.Size.Y * 0.5 + 0.6) - way * 0.8))
					Fx.throw(above, "HugeStreak", 4, { Color = Color3.fromHex("FFE0A0"), EmissionDirection = Enum.NormalId.Top, Speed = N(7, 12), SpreadAngle = Vector2.new(55, 55), Drag = 4, Lifetime = N(0.18, 0.26), Size = Fx.swell(0.3, 1, 0.5, 0.3) })
				end
			end)
		end
		Fx.beat(cast, t, stays, "rips", function()
			GearFxScroll.Sound("NsRip", spot, 0.7, 70)
		end)
	end)
	table.insert(cast.undo, function()
		Fx.Tugs[body] = nil
	end)
end

function GearFxScroll.Off(event: any)
	Fx.stop(`Scroll {event.by}`)
	held[event.by] = nil
end

return GearFxScroll
