--!strict
-- Overtime, see vfx/GearOvertime/BRIEF.md. The punch of the card is an event. Running and panting hang on the attributes OverFrom, OverUntil
-- and PantUntil of the player, so that somebody who comes later sees the rest of it. Moment 0 is when the speed comes.
local Players = game:GetService("Players")

local Client = script.Parent
local Common = game:GetService("ReplicatedStorage"):WaitForChild("Common")
local Art = require(Common:WaitForChild("Art"))
local Fx = require(Client:WaitForChild("GearFx"))

local GearFxOvertime = {}

local V = Vector3.new
local UP = Vector3.yAxis
local BRASS, IVORY = Color3.fromHex("C8952F"), Color3.fromHex("FFF1D2")
local NODES, LONG = 4, 14 -- points of a tape besides the shoulder, and its length in studs at full speed
local PANT = 4.2 -- seconds after the end until the last chad has gone
local span, soft, out, over, keys = Fx.span, Fx.soft, Fx.out, Fx.over, Fx.keys

GearFxOvertime.Sound = function(_: string, _: Vector3, _: number, _: number) end -- set by GearShow
GearFxOvertime.Step = function(_: number) end -- the hand of the own eyes pumps along, set by GearShow

type Tape = { side: number, long: number, nodes: { Vector3 }, old: { Vector3 }, near: Beam, far: Beam, a: Attachment, b: Attachment, c: Attachment, cut: number }

local function root(player: Player): BasePart?
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
end
local function title(player: Player): string
	return `Overtime {player.UserId}`
end

-- The clock that is not there -----------------------------------------------------------------------------------------------------------

function GearFxOvertime.Cast(event: any)
	local player = Players:GetPlayerByUserId(event.who or event.by)
	local body = player and root(player)
	if not player or not body or Fx.far(body.Position) then
		return
	end
	local pace = math.max(0.1, event.when - (event.from or event.when - 0.35)) / 0.35
	local clock: Fx.Model, card: Fx.Model, scale: number
	local held: { ParticleEmitter } = {}
	local cast: Fx.Cast
	local own = Fx.own(player)
	cast = Fx.start(`Clock {player.UserId}`, event.when, 0.55, function(t)
		local u = if t < 0 then t / pace else t
		local now = root(player)
		if not now then
			Fx.stop(cast.name)
			return
		end
		if not clock then
			clock = Fx.model(cast, "GearClock") or Fx.plain(cast, {
				{ "Case", V(2.2, 2.6, 1.1), V(0, 1.3, 0), BRASS, nil, Enum.Material.Metal },
				{ "Face", V(1.5, 1.4, 0.14), V(0, 1.5, -0.56), IVORY, nil },
			}, V(2.2, 2.6, 1.1))
			scale = (if own then 1.25 else 1.7) / clock.size.Y
			card = Fx.model(cast, "GearCard") or Fx.plain(cast, { { "Card", V(0.7, 1.1, 0.06), V(0, 0.55, 0), IVORY, nil } }, V(0.7, 1.1, 0.06))
		end
		-- In front of the chest, a little to the right, so that the own eyes see it too. It is knocked down, jumps and is gone
		local base = now.CFrame * CFrame.new(if own then 1.5 else 1.2, if own then -0.7 else -0.3, -3.1) * CFrame.Angles(0, math.pi + 0.35, 0)
		local size = over(span(u, -0.35, -0.24), 1.6) * (1 - soft(span(u, 0.06, 0.26)))
		local high = size * keys(u, { -0.21, 1, -0.18, 0.66, -0.11, 1.14, -0.06, 1 })
		Fx.pose(clock, base * CFrame.Angles(0, 0, keys(u, { -0.21, 0, -0.18, 0.1, -0.1, -0.04, 0, 0, 0.1, 0.5 })) * CFrame.new(0, 2.2 * span(u, 0.04, 0.26) ^ 2, 0), math.max(size, 0.02) * scale, math.max(high, 0.02) * scale)
		local drop = span(u, -0.32, -0.21) ^ 2
		Fx.pose(card, base * CFrame.new(0, (if own then 1.35 else 1.9) * (1 - drop) + (if own then 0.7 else 1), 0), if u < -0.16 then 0.8 else 0.01, if u < -0.16 then 0.8 else 0.01)
		Fx.beat(cast, u, -0.35, "punch", function()
			GearFxOvertime.Sound("OtPunch", now.Position, 0.6, 40)
		end)
		Fx.beat(cast, u, -0.21, "chads", function() -- little round bits, all to one side
			Fx.throw(Fx.spot(cast, base * CFrame.new(1, 1, 0) * CFrame.Angles(0, 0, -0.9)), "GearScrap", 10, { EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(5, 15), SpreadAngle = Vector2.new(24, 24), Acceleration = UP * -45, Lifetime = NumberRange.new(0.35, 0.7), Size = NumberSequence.new(0.34, 0.22) })
		end)
		Fx.beat(cast, u, -0.20, "inhale", function() -- the floor draws a breath: scraps slide to the heels
			GearFxOvertime.Sound("OtInhale", now.Position, 0.4, 40)
			local feet = now.Position - UP * 2.7
			for i = 0, 5 do
				local turn = i * math.pi / 3 + cast.seed
				local way = V(math.sin(turn), 0, math.cos(turn))
				table.insert(held, Fx.throw(Fx.spot(cast, CFrame.lookAlong(feet + way * 6.2, -way)), if i % 2 == 0 then "GearScrap" else "GearToner", 1, { Color = if i % 2 == 0 then Color3.new(1, 1, 1) else Color3.fromHex("8A8378"), EmissionDirection = Enum.NormalId.Front, Speed = NumberRange.new(24, 32), SpreadAngle = Vector2.new(8, 2), Lifetime = NumberRange.new(0.2, 0.24), Size = NumberSequence.new(0.5, 1) }))
			end
		end)
		for _, item in held do -- and then it holds it
			item.TimeScale = if u > -0.1 and u < 0 then 0 else 1
		end
	end)
end

-- The run and what comes after -------------------------------------------------------------------------------------------------------------

local function tape(cast: Fx.Cast, side: number, long: number): Tape
	local a, b, c = Fx.spot(cast, CFrame.new()), Fx.spot(cast, CFrame.new()), Fx.spot(cast, CFrame.new())
	return {
		side = side, long = long, nodes = {}, old = {}, a = a, b = b, c = c, cut = 0,
		near = Fx.beam(cast, "GearTape", a, b, { FaceCamera = false, TextureMode = Enum.TextureMode.Wrap, TextureLength = 4.4, Width0 = 1.0, Width1 = 1.5, Segments = 14, LightInfluence = 0.35 }),
		far = Fx.beam(cast, "GearTapeEnd", b, c, { FaceCamera = false, Width0 = 1.5, Width1 = 1.7, Segments = 14, LightInfluence = 0.35 }),
	}
end

-- A chain of points that follows the shoulder. Air takes their speed, and a wave runs along them, which is what makes paper of it.
local function follow(one: Tape, from: Vector3, back: Vector3, speed: number, t: number, dt: number, long: number, falls: boolean)
	local gap = math.max(0.2, long / NODES)
	if #one.nodes == 0 then
		for i = 0, NODES do
			one.nodes[i + 1] = from + back * gap * i * 0.3
			one.old[i + 1] = one.nodes[i + 1]
		end
	end
	local steps = math.clamp(math.ceil(dt * 60), 1, 4)
	local side = back:Cross(UP)
	if t < 0.09 then -- the crack: out at once, as straight as a whip, with one bend that runs to the end
		for i = 1, NODES + 1 do
			local u = (i - 1) / NODES
			local spot = from + back * gap * (i - 1) + (UP * (0.5 - u) + side * one.side * 0.6) * 2.2 * math.sin(u * 2.6 + t * 30) * u
			one.nodes[i], one.old[i] = spot, spot - back * 0.1
		end
		return
	end
	for _ = 1, steps do
		for i = 2, NODES + 1 do
			local at = one.nodes[i]
			local wave = math.sin(t * 15 - i * 1.5 + one.side) * (0.10 + 0.05 * i)
			local pull = if falls then UP * -0.016 + side * wave * 0.10 else back * (0.05 + speed * 0.0028) + UP * (0.055 * math.cos(t * 11 - i * 1.9 + one.side * 2) + 0.004) + side * (wave * 0.34 + 0.05 * one.side)
			one.nodes[i] = at + (at - one.old[i]) * (if falls then 0.93 else 0.80) + pull
			one.old[i] = at
		end
		one.nodes[1] = from
		for _ = 1, 3 do
			for i = 2, NODES + 1 do
				local way = one.nodes[i] - one.nodes[i - 1]
				local far = way.Magnitude
				if far > gap then
					one.nodes[i] = one.nodes[i - 1] + way * (gap / far)
				end
			end
		end
	end
end

-- Two beams along the chain, twisted, so that light and dark sides take turns.
local function lay(one: Tape, t: number, flutter: number)
	local n = one.nodes
	local half = n[NODES // 2 + 1]
	local way0, way1, way2 = (n[2] - n[1]), (n[NODES // 2 + 2] - n[NODES // 2]), (n[NODES + 1] - n[NODES])
	local function hang(at: Vector3, way: Vector3, roll: number): CFrame
		way = if way.Magnitude > 0.01 then way.Unit else V(0, 0, 1)
		local side = way:Cross(UP)
		side = if side.Magnitude > 0.1 then side.Unit else V(1, 0, 0)
		local up = side:Cross(way)
		return CFrame.fromMatrix(at, way, (up * math.cos(roll) + side * math.sin(roll)))
	end
	one.a.WorldCFrame = hang(n[1], way0, 0.2 * one.side)
	one.b.WorldCFrame = hang(half, way1, (0.7 + 0.4 * math.sin(t * 9 + one.side)) * one.side * flutter)
	one.c.WorldCFrame = hang(n[NODES + 1], way2, (1.3 + 0.7 * math.sin(t * 13 + one.side * 2)) * -one.side * flutter)
	local first, second = (half - n[1]).Magnitude, (n[NODES + 1] - half).Magnitude
	one.near.CurveSize0, one.near.CurveSize1, one.far.CurveSize0, one.far.CurveSize1 = first * 0.34, first * 0.34, second * 0.34, second * 0.34
end

local function run(player: Player, from: number, till: number, pant: number)
	local cast: Fx.Cast
	local last = till - from
	local tapes: { Tape } = {}
	local prints: { { part: BasePart, mark: Texture, born: number } } = {}
	local skid: BasePart, skids: Texture
	local wake: ParticleEmitter, ash: ParticleEmitter, chads: ParticleEmitter, heels: Attachment, mouth: Attachment
	local light: PointLight
	local lines: ImageLabel?
	local nose: BasePart?
	local foot, stepped, next_, seen = 1, 0, 0, nil :: Vector3?
	local torn, ticked, breath = 0, 0, 0
	local tone: { [string]: Fx.Ground } = {}
	local heard = GearFxOvertime.Sound
	local calm = Fx.calm()

	cast = Fx.start(title(player), from, last + PANT, function(t, dt)
		local body = root(player)
		if not body or (player:GetAttribute("OverFrom") == nil and player:GetAttribute("PantUntil") == nil) then
			Fx.stop(cast.name)
			return
		end
		local own = Fx.own(player)
		local at = body.CFrame
		local moved = if seen then (body.Position - seen) * V(1, 0, 1) else Vector3.zero
		seen = body.Position
		local speed = if dt > 0 then math.min(60, moved.Magnitude / dt) else 0
		local back = if moved.Magnitude > 0.02 then -moved.Unit else -at.LookVector
		local feet = body.Position - UP * 2.95
		local hidden = Fx.far(body.Position)
		if #tapes == 0 then
			tapes = { tape(cast, 1, LONG) }
			if not calm then
				table.insert(tapes, tape(cast, -1, LONG * 0.68)) -- never the same length
			end
			heels, mouth = Fx.spot(cast, at), Fx.spot(cast, at)
			wake = Fx.emitter(heels, "GearToner", { Color = Color3.fromHex("5C544C"), Rate = 0, EmissionDirection = Enum.NormalId.Back, Speed = NumberRange.new(2, 6), SpreadAngle = Vector2.new(25, 12), Drag = 3, Lifetime = NumberRange.new(0.55, 0.95), Size = Fx.swell(0.7, 2.5, 3, 0.3) })
			chads = Fx.emitter(heels, "GearScrap", { EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(5, 11), SpreadAngle = Vector2.new(45, 45), Acceleration = UP * -30, Lifetime = NumberRange.new(0.5, 0.7), Size = 0.3 })
			ash = Fx.emitter(mouth, "GearScrap", { Color = Color3.fromHex("3A322C"), Rate = 0, EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(1, 4), SpreadAngle = Vector2.new(60, 60), Drag = 1, Acceleration = UP * 3, Lifetime = NumberRange.new(0.4, 0.8), Size = NumberSequence.new(0.34, 0.08) })
			light = Fx.light(cast, Fx.ORANGE, 11)
			for i = 1, 4 do
				local part = Fx.part(cast, "Sole", V(1.5, 0.05, 2.3), Color3.new(1, 1, 1))
				part.Transparency = 1
				prints[i] = { part = part, mark = Fx.mark(part, "Sole", Enum.NormalId.Top, 1.5, 2.3), born = -9 }
			end
			skid = Fx.part(cast, "Skid", V(2.6, 0.05, 7.5), Color3.new(1, 1, 1))
			skid.Transparency = 1
			skids = Fx.mark(skid, "Skid", Enum.NormalId.Top, 7.5, 2.6)
			skid.Size = V(7.5, 0.05, 2.6)
			local home = player == Players.LocalPlayer and not calm and player:FindFirstChild("PlayerGui")
			if home then
				local gui, image = Instance.new("ScreenGui"), Instance.new("ImageLabel")
				gui.Name, gui.IgnoreGuiInset, gui.DisplayOrder, gui.ResetOnSpawn = "GearLines", true, 1, false
				image.BackgroundTransparency, image.Image, image.ImageTransparency, image.Size, image.Position, image.AnchorPoint = 1, Art.of("FxGearLines.png"), 1, UDim2.fromScale(1.12, 1.12), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)
				image.ImageRectSize, image.Parent, gui.Parent = Vector2.new(512, 512), gui, home
				lines = image
				table.insert(cast.undo, function()
					gui:Destroy()
				end)
			end
		end

		local runs, left = t >= 0 and t < last, last - t
		Fx.beat(cast, t, 0, "go", function()
			heard("OtGo", body.Position, 0.6, 60)
			local ground = Fx.ground(feet)
			local way = at.LookVector * V(1, 0, 1)
			skid.CFrame = CFrame.lookAlong(feet + UP * 0.06 - way * 3.2, way) * CFrame.Angles(0, math.pi / 2, 0) -- thick in front, and on a top side a picture begins at +X
			-- A fan of toner, low and straight back
			for i = -1, 1 do
				Fx.throw(Fx.spot(cast, CFrame.lookAlong(feet + UP * 0.7, CFrame.Angles(0, i * 0.5, 0) * -way)), "GearToner", 4, { Color = (if i == 0 then Fx.CHAR else ground.color):Lerp(Color3.new(1, 1, 1), 0.28), EmissionDirection = Enum.NormalId.Front, Speed = NumberRange.new(9, 34), Drag = 4, SpreadAngle = Vector2.new(12, 9), Lifetime = NumberRange.new(0.5, 0.9), Size = Fx.swell(0.8, 2.6, 3, 0.3) })
			end
			Fx.throw(Fx.spot(cast, CFrame.lookAlong(feet + UP, -way)), "GearScrap", 8, { EmissionDirection = Enum.NormalId.Front, Speed = NumberRange.new(10, 30), Drag = 2, SpreadAngle = Vector2.new(35, 30), Acceleration = UP * -12, Lifetime = NumberRange.new(0.6, 1.1), Size = 0.55 })
		end)
		skids.Transparency = if cast.done.go and t < 3 and skid.CFrame.Position ~= Vector3.zero then soft(span(t, 1.6, 2.8)) else 1

		-- Steps. Each prints a shoe, throws a chad and moves the card in the own fist
		local touches = body.Parent ~= nil and (body :: any).AssemblyLinearVelocity ~= nil and math.abs((body :: any).AssemblyLinearVelocity.Y) < 8
		stepped += moved.Magnitude
		if runs and touches and speed > 6 and stepped > 4.6 and not hidden then
			stepped, foot = 0, -foot
			next_ = next_ % #prints + 1
			local one = prints[next_]
			local way = -back
			one.born = t
			one.part.CFrame = CFrame.lookAlong(feet + back:Cross(UP) * 0.5 * foot + UP * (0.07 + 0.004 * next_) - way * 0.4, -way) -- on a top side the upper edge of a picture is at +Z
			if player == Players.LocalPlayer then
				GearFxOvertime.Step(0.35)
			end
			wake:Emit(Fx.few(2))
			chads:Emit(Fx.few(1))
		end
		heels.WorldCFrame = CFrame.lookAlong(feet + UP * 0.6, -back)
		for _, one in prints do
			local age = t - one.born
			one.mark.Transparency = if age < 1.1 then 0.05 + 0.95 * soft(span(age, 0.45, 1.1)) else 1
		end

		-- The tapes: cracked out too far, back, a strip torn off every two seconds, burning from behind, and let go
		local burns = soft(span(t, last - 2, last))
		local loose = t - last
		if runs and math.floor(t / 2) > torn then
			torn = math.floor(t / 2)
			local one = tapes[torn % #tapes + 1]
			one.cut += 1
			if #one.nodes > 0 then
				Fx.throw(Fx.spot(cast, CFrame.lookAlong(one.nodes[NODES + 1], back)), "GearScrap", 3, { EmissionDirection = Enum.NormalId.Front, Speed = NumberRange.new(3, 12), Drag = 2, SpreadAngle = Vector2.new(50, 50), Acceleration = UP * -7, Lifetime = NumberRange.new(0.8, 1.3), Size = NumberSequence.new(1, 0.8) })
			end
		end
		Fx.beat(cast, t, last - 2, "smoulder", function()
			for _, one in tapes do
				one.far.Texture = Art.of("FxGearTapeBurn.png")
			end
		end)
		Fx.beat(cast, t, last, "rip", function()
			heard("OtRip", body.Position, 0.6, 50)
			for _, side in { 1, -1 } do
				Fx.throw(Fx.spot(cast, at * CFrame.new(0.9 * side, 1, 0.5)), "GearScrap", 4, { EmissionDirection = Enum.NormalId.Back, Speed = NumberRange.new(4, 12), SpreadAngle = Vector2.new(50, 50), Drag = 2, Acceleration = UP * -14, Lifetime = NumberRange.new(0.6, 1), Size = 0.6 })
			end
		end)
		for i, one in tapes do
			local shown = t > 0 and loose < 1.1 and not hidden and not (own and not runs)
			one.near.Enabled, one.far.Enabled = shown, shown
			if shown then
				local shoulder = (at * CFrame.new(0.85 * one.side, 0.9, 0.55)).Position
				local grows = keys(t, { 0, 0.15, 0.06, 1.32, 0.16, 0.86, 0.26, 1.05, 0.36, 1 })
				local long = one.long * grows * (0.35 + 0.65 * math.min(1, speed / 16)) * (1 - 0.07 * one.cut) * (1 - 0.32 * burns)
				if loose < 0 then
					follow(one, shoulder, back, speed, t, dt, long, false)
				elseif loose > 0.12 then -- they stand in the air for a moment, and then they fall
					local first = one.nodes[1]
					follow(one, first - UP * 3.2 * dt * span(loose, 0.12, 0.5), back, 0, t, dt, one.long * 0.6, true)
				end
				lay(one, t, if loose > 0 then 0.5 else 1)
				local clear = soft(span(loose, 0.75, 1.1))
				one.near.Transparency, one.far.Transparency = NumberSequence.new(clear), NumberSequence.new(clear)
				one.near.TextureSpeed = 0
				if i == 1 and burns > 0 then
					mouth.WorldCFrame = CFrame.new(one.nodes[NODES + 1])
				end
			end
		end
		wake.Enabled, wake.Rate = runs and speed > 6 and not hidden, Fx.few(12)
		ash.Enabled, ash.Rate = burns > 0 and runs and not hidden, Fx.few(14)
		Fx.knock(light, 1, { 0, 0 })
		if burns > 0 and loose < 0.1 then -- it flickers slowly, and without flashes not at all
			light.Brightness = (1.6 + (if Fx.flashes() then 0.5 * math.sin(t * 7) else 0)) * burns * (1 - span(loose, 0, 0.1))
			light.Enabled = true
			cast.anchor.CFrame = CFrame.new(feet + back * 2 + UP)
			heels.WorldCFrame, mouth.WorldCFrame = CFrame.lookAlong(feet + UP * 0.6, -back), CFrame.new(if #tapes[1].nodes > 0 then tapes[1].nodes[NODES + 1] else feet)
		end
		if runs and left < 2 and math.floor(left * 4) ~= ticked then
			ticked = math.floor(left * 4)
			heard("OtTick", body.Position, 0.35, 25)
		end

		-- The own eyes: lines in the outer fifth, in twos, shorter when it runs out
		if lines then
			local strong = if runs then math.min(1, 0.35 + speed / 30) * (1 - 0.45 * burns) else 0
			strong = math.max(strong * (1 - 0.35 * soft(span(t, 0.1, 0.5))), if t >= 0 and t < 0.06 and Fx.flashes() then 1 else 0)
			lines.ImageTransparency = 1 - strong * 0.8
			local which = if Fx.flashes() then math.floor(t * 11) % 4 else 0
			lines.ImageRectOffset = Vector2.new(which % 2 * 512, which // 2 * 512)
			local wide = 1.12 + 0.3 * burns + (if t < 0.15 then 0.25 * (1 - span(t, 0, 0.15)) else 0)
			lines.Size = UDim2.fromScale(wide, wide)
			if t > 0 and t < 0.45 then
				Fx.push(4 * keys(t, { 0, 0, 0.06, 1, 0.45, 0 }), 0)
			end
		end

		-- Panting: two puffs with every breath, and each breath takes longer
		if t >= last and t < pant - from then
			local since = t - last
			local due = 0.35 + breath * 0.72 + breath * breath * 0.07
			if since > due then
				breath += 1
				heard("OtPant", body.Position, 0.35, 35)
				local head = player.Character and player.Character:FindFirstChild("Head") :: BasePart?
				if head and not hidden then
					local way = (if own then at.LookVector + V(0, -0.5, 0) else at.LookVector + V(0, 0.15, 0)).Unit
					for i = 1, 2 do
						local puff = Fx.emitter(Fx.spot(cast, CFrame.lookAlong((head.CFrame * CFrame.new(0, -0.3, -0.8)).Position, way)), "GearToner", { Color = Color3.fromHex("F4F1EA"), EmissionDirection = Enum.NormalId.Front, Speed = NumberRange.new(3 + i * 2), Drag = 3, SpreadAngle = Vector2.new(10, 10), Acceleration = UP * 2.5, Lifetime = NumberRange.new(0.7, 0.9), Size = Fx.swell(0.25, 0.75 + 0.2 * i, 1 + 0.2 * i, 0.1), Transparency = Fx.fade(0.15, 0.6) })
						task.delay((i - 1) * 0.13, function()
							if not cast.gone then
								puff:Emit(1)
							end
						end)
					end
				end
			end
		end
		-- The joke at the end: one last chad comes down and lands on the nose
		local since = t - (pant - from) + 2.5
		local head = player.Character and player.Character:FindFirstChild("Head") :: BasePart?
		if since > 0 and since < 2.6 and head and not own then
			if not nose then
				nose = Fx.part(cast, "Chad", V(0.34, 0.06, 0.34), IVORY)
			end
			local sits = (head.CFrame * CFrame.new(0, 0.12, -head.Size.Z / 2 - 0.05)) * CFrame.Angles(math.rad(-62), 0, 0)
			local falls = 1 - span(since, 0, 1.15)
			local sway = math.sin(since * 6.5) * falls
			nose.CFrame = (sits + UP * 4.2 * falls + head.CFrame.RightVector * sway * 1.3) * CFrame.Angles(sway * 1.2, since * 3 * falls, sway)
			nose.Transparency = span(since, 2.3, 2.48)
		end
	end)
end

-- Called a few times each second for everybody. Starts what the attributes ask for, and ends what they do not ask for any more.
local known: { [Player]: number } = {}
function GearFxOvertime.Watch(player: Player, clock: number)
	local from, till = player:GetAttribute("OverFrom") :: number?, player:GetAttribute("OverUntil") :: number?
	if not from or not till then
		known[player] = nil
		return
	end
	local pant = (player:GetAttribute("PantUntil") or till) :: number
	if known[player] ~= from and clock < till + PANT - 0.5 and root(player) then
		known[player] = from
		run(player, from, till, pant)
	end
end

function GearFxOvertime.Off(event: any)
	local player = Players:GetPlayerByUserId(event.who or event.by)
	if player then
		Fx.stop(title(player))
		Fx.stop(`Clock {player.UserId}`)
	end
end

function GearFxOvertime.Gone(player: Player)
	known[player] = nil
	Fx.stop(title(player))
	Fx.stop(`Clock {player.UserId}`)
end

return GearFxOvertime
