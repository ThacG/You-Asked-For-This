--!strict
-- The monster that does not fit through the door, seen through the capsule's window: it walks around the building, stops behind the
-- car park to look who is in there, and roars. Its feet and tail inside belong to SurpriseController. Only for the eye, every client draws its own.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Client = script.Parent.Parent
local CreatureArt = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("CreatureArt"))
local SceneryController = require(script.Parent:WaitForChild("SceneryController"))
local Sfx = require(Client:WaitForChild("Sfx"))
local State = require(Client:WaitForChild("State"))

local KaijuController = {}

local SCALE = 4.5 -- 54 studs, see Fit
local BACK, DOWN = 108, -9 -- how far behind the window it walks, on the far side of the little moon
local OUT = 170 -- here nobody can see it any more
local WALK, STARE, AWAY = 9, 7, 7 -- seconds for one way in or out, looking in, and being somewhere else
local ROUND = WALK * 2 + STARE + AWAY

type Shown = { part: BasePart, joint: string, at: CFrame, color: Color3?, along: number }
local shown: { Shown } = {}
local folder: Folder?
local lamps: { { part: BasePart, at: Vector3 } } = {} -- the car park's lamps from the front, its own fire from below
local yaw, look, phase, clock = 0, 0, 0, 0
local stepped, roared = 0, false

local function hide()
	if folder then
		folder:Destroy()
		folder = nil
		table.clear(shown)
		table.clear(lamps)
	end
end

local function build()
	local new = Instance.new("Folder")
	new.Name = "Kaiju"
	for _, joint in CreatureArt.Kinds.Kaiju.order do
		for _, item in CreatureArt.pieces("Kaiju", joint) do
			local part = item.part
			part.Size *= SCALE
			part.CastShadow, part.Parent = false, new
			local glows = part.Material == Enum.Material.Neon
			table.insert(shown, { part = part, joint = joint, at = item.at, color = if glows then part.Color else nil, along = item.at.Position.Z })
		end
	end
	for _, lamp in { { Vector3.new(26, 46, 44), Color3.fromHex("FFC890"), 3 }, { Vector3.new(-24, 30, 40), Color3.fromHex("9CC4FF"), 1.6 }, { Vector3.new(0, 38, 22), Color3.fromHex("38B0FF"), 1.8 } } :: { { any } } do
		local part, light = Instance.new("Part"), Instance.new("PointLight")
		part.Name, part.Size, part.Transparency = "Light", Vector3.one, 1
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
		light.Color, light.Brightness, light.Range, light.Shadows, light.Parent = lamp[2], lamp[3], 60, false, part
		part.Parent = new
		table.insert(lamps, { part = part, at = lamp[1] })
	end
	new.Parent = workspace
	folder = new
	clock, roared = WALK * 0.35, false -- already on its way when the doors open
end

-- Where it is on its round: how far to the side, and whether it stands still.
local function route(t: number): (number, boolean)
	local side = if math.floor(t / ROUND) % 2 == 0 then 1 else -1
	local now = t % ROUND
	if now < WALK then
		return side * OUT * (1 - now / WALK), false
	elseif now < WALK + STARE then
		return 0, true
	end
	return -side * OUT * math.min(1, (now - WALK - STARE) / WALK), false
end

local function wanted(): boolean
	local sheet = State.list("Sheet")
	return State.get("Phase") == "Contract" and sheet ~= nil and sheet.monster ~= nil and sheet.monster.form == "Outside" and SceneryController.Docked()
end

local function draw(dt: number)
	local home = SceneryController.Home()
	if not home or not wanted() then
		hide()
		return
	elseif not folder then
		build()
	end
	clock += dt
	local x, still = route(clock)
	local next = route(clock + 0.1)
	local heading = if still then 0 else math.sign(next - x) * math.pi / 2
	local ease = 1 - math.exp(-2.2 * dt)
	yaw += (heading - yaw) * ease
	local eye = home:PointToObjectSpace(workspace.CurrentCamera.CFrame.Position)
	local toEye = math.atan2(eye.X - x, eye.Z - (SceneryController.Edge - BACK))
	look += (math.clamp(toEye - yaw, -0.9, 0.9) - look) * ease
	local walking = if still then 0 else 1
	phase += dt * 2.1 * walking
	local step = math.floor(phase / math.pi)
	if step ~= stepped then
		stepped = step
		Sfx.at((home * CFrame.new(x, 0, SceneryController.Edge - BACK)).Position, "KaijuStep", 0.5, 170)
	end
	local since = clock % ROUND - WALK
	local roar = if still then math.clamp((since - 1.5) / 0.4, 0, 1) * math.clamp((4.6 - since) / 0.6, 0, 1) else 0
	if roar > 0 and not roared then
		roared = true
		Sfx.play("KaijuRoar", 0.75) -- the whole building hears it
	elseif not still then
		roared = false
	end
	if math.abs(x) > OUT * 0.98 and (home.Position - workspace.CurrentCamera.CFrame.Position).Magnitude > 40 then
		return -- nobody can see it from there
	end

	local swing, sin, t = math.sin(phase) * 0.42 * walking, math.sin, clock
	local placed = CreatureArt.solve("Kaiju", {
		Body = CFrame.new(0, sin(t * 1.1) * 0.08 + math.abs(math.cos(phase)) * 0.12 * walking, 0) * CFrame.Angles(0.05 - roar * 0.14, 0, sin(phase) * 0.05 * walking),
		Head = CFrame.Angles(0.12 - roar * 0.3, look, sin(t * 0.7) * 0.05),
		Jaw = CFrame.Angles(0.05 + roar * 0.5, 0, 0),
		Tail = CFrame.Angles(0, sin(t * 0.8) * 0.2, 0),
		TailTip = CFrame.Angles(-0.05, sin(t * 0.8 - 0.8) * 0.3, 0),
		ArmL = CFrame.Angles(swing * 0.6 - roar * 0.35, 0, 0),
		ArmR = CFrame.Angles(-swing * 0.6 - roar * 0.35, 0, 0),
		LegL = CFrame.Angles(-swing, 0, 0),
		LegR = CFrame.Angles(swing, 0, 0),
		ShinL = CFrame.Angles(math.max(0, math.cos(phase)) * 0.4 * walking, 0, 0),
		ShinR = CFrame.Angles(math.max(0, -math.cos(phase)) * 0.4 * walking, 0, 0),
	})
	local feet = home * CFrame.new(x, DOWN, SceneryController.Edge - BACK) * CFrame.Angles(0, yaw, 0)
	local parts, frames = table.create(#shown), table.create(#shown)
	for i, piece in shown do
		local at = placed[piece.joint] * piece.at
		parts[i], frames[i] = piece.part, feet * (at.Rotation + at.Position * SCALE)
		if piece.color then -- the glow runs from the tail to the head, brighter in a roar
			local wave = 0.72 + 0.28 * sin(t * 3 - piece.along * 0.5)
			piece.part.Color = (Color3.new() :: Color3):Lerp(piece.color, wave):Lerp(Color3.fromHex("D8F6FF"), roar * 0.55)
		end
	end
	for _, lamp in lamps do
		table.insert(parts, lamp.part)
		table.insert(frames, home * CFrame.new(Vector3.new(x, DOWN, SceneryController.Edge - BACK) + lamp.at))
	end
	workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

function KaijuController.Start()
	RunService.PreRender:Connect(draw)
end

return KaijuController
