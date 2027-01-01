--!strict
-- The boss as a moving model, put together from ReplicatedStorage.BossPieces. Whoever wants him gives him a place, a mood and a tick, the rest
-- he does himself: breathing, blinking, a jaw that moves while he talks, legs that step when he is moved. His faces and gestures are the ones of
-- scripts/blender/boss/joints.py, which also says which way each joint turns. nil when his pieces are not in this place.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BossBody = {}

type Turns = { [string]: Vector3 } -- degrees, as for CFrame.Angles
local V = Vector3.new
BossBody.Poses = {
	Rest = {},
	Boss = { ArmL = V(0, 0, 34), ArmR = V(0, 0, -34), ForeL = V(-38, 0, -92), ForeR = V(-38, 0, 92), Head = V(0, 0, -4), PupilL = V(4, 14, 0), PupilR = V(4, 14, 0) },
	Happy = { LidL = V(47, 0, 0), LidR = V(47, 0, 0), Head = V(-9, 0, 0), ArmL = V(0, 0, 40), ArmR = V(0, 0, -40), ForeL = V(0, 0, 50), ForeR = V(0, 0, -50), Jaw = V(8, 0, 0) },
	Angry = { LidL = V(10, 0, 26), LidR = V(10, 0, -26), Head = V(3, 0, 0), ArmL = V(0, 0, 34), ArmR = V(0, 0, -34), ForeL = V(-38, 0, -92), ForeR = V(-38, 0, 92) },
	Surprised = { Jaw = V(14, 0, 0), LidL = V(-68, 0, 0), LidR = V(-68, 0, 0), ArmL = V(0, 0, 60), ArmR = V(0, 0, -60) },
	Cup = { ArmL = V(-52, -4, -22), ArmR = V(-52, 4, 22), ForeL = V(-37, 4, -37), ForeR = V(-37, -4, 37), LegL = V(-62, 0, 0), LegR = V(-62, 0, 0), LidL = V(-6, 0, 0), LidR = V(-6, 0, 0), Head = V(3, 0, 0) }, -- sitting, with something warm in both hands
	Hold = { ArmR = V(-14, 0, -10), ForeR = V(-88, 0, 14) }, -- something in his right hand, see hand
	Point = { ArmR = V(-80, -8, 0), ForeR = V(-8, 0, 0), Head = V(0, -8, 0), Tie = V(-6, 0, 4) },
	Wave = { ArmL = V(0, 0, 98), ForeL = V(0, 0, 62), LidL = V(-20, 0, 0), LidR = V(-20, 0, 0) },
	Phone = { ArmR = V(-30, 0, -40), ForeR = V(-110, 0, 0), Head = V(0, 0, 6) },
} :: { [string]: Turns }
BossBody.High = 9.3 -- studs at scale 1, horns included
local FIST = V(-0.45, -2, 0.45) -- from his elbow, the arm hanging down
local EYES = Color3.fromHex("FFE6B0") -- in the dark
local OPEN = 47 -- turn of a lid that is shut

export type Body = {
	model: Model,
	feel: (string) -> (), -- one of Poses, or a face of Typing.Moods. Calm is Rest
	talk: (boolean) -> (), -- his jaw moves
	look: (Vector3?) -> (), -- his head turns there, as far as a neck goes
	step: (CFrame, number, boolean?) -> (), -- where his feet are, the time since, and calm for no bouncing. He faces along +Z of it
	hand: () -> CFrame?, -- the middle of his right fist, upright. nil before the first step
	destroy: () -> (),
}
type Piece = { part: BasePart, name: string, joint: Vector3, offset: Vector3, under: string }

local function degrees(turn: Vector3): CFrame
	return CFrame.Angles(math.rad(turn.X), math.rad(turn.Y), math.rad(turn.Z))
end

function BossBody.ready(): boolean
	return ReplicatedStorage:FindFirstChild("BossPieces") ~= nil
end

-- shade: all of him in this one colour without any picture on it, and only his eyes glow. For somebody who stands in the dark
function BossBody.new(parent: Instance, scale: number?, shade: Color3?): Body?
	local folder = ReplicatedStorage:FindFirstChild("BossPieces")
	if not folder then
		return nil
	end
	local size = scale or 1
	local model = Instance.new("Model")
	model.Name = "TheBoss"
	local pieces: { [string]: Piece } = {}
	for _, source in folder:GetChildren() do
		if source:IsA("BasePart") then
			local part = source:Clone()
			local name = string.sub(source.Name, 5)
			local joint, centre = source:GetAttribute("Joint") :: Vector3, source:GetAttribute("Centre") :: Vector3
			part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.Massless = true, false, false, false, true
			part.Size *= size
			if shade then
				local eye = string.sub(name, 1, 5) == "Pupil"
				part.Color, part.Material, part.CastShadow = if eye then EYES else shade, if eye then Enum.Material.Neon else Enum.Material.SmoothPlastic, false
				if part:IsA("MeshPart") then
					part.TextureID = ""
				end
				for _, item in part:GetChildren() do
					if item:IsA("SurfaceAppearance") then
						item:Destroy()
					end
				end
			end
			pieces[name] = { part = part, name = name, joint = joint, offset = centre - joint, under = source:GetAttribute("Under") :: string }
			part.Parent = model
		end
	end
	local order: { Piece } = {} -- parents first
	local placed: { [string]: boolean } = { [""] = true }
	local found = true
	while found do
		found = false
		for name, piece in pieces do
			if not placed[name] and placed[piece.under] then
				placed[name], found = true, true
				table.insert(order, piece)
			end
		end
	end
	model.Parent = parent

	local pose: Turns = BossBody.Poses.Rest
	local now: Turns = {}
	local speaking, mouth, time, blink, stride, pace = false, 0, math.random() * 10, 2, 0, 0
	local target: Vector3? = nil
	local fist: CFrame? = nil
	local last: Vector3? = nil
	local phone = pieces.Phone and pieces.Phone.part
	local function feel(name: string)
		pose = BossBody.Poses[name] or BossBody.Poses.Rest
		if phone then
			phone.Transparency = if name == "Phone" then 0 else 1
		end
	end
	feel("Rest")

	return {
		model = model,
		feel = feel,
		talk = function(on)
			speaking = on
		end,
		look = function(at)
			target = at
		end,
		step = function(root, dt, calm)
			time += dt
			local share = 1 - math.exp(-9 * dt)
			local moved = if last then (root.Position - last).Magnitude else 0
			last = root.Position
			pace += ((if dt > 0 then math.min(1, moved / dt / (size * 4)) else 0) - pace) * share
			stride += moved / size
			mouth += ((if speaking then math.abs(math.sin(time * 13)) * 18 * (0.55 + 0.45 * math.sin(time * 5.3)) else 0) - mouth) * (1 - math.exp(-26 * dt))
			blink -= dt
			if blink < -0.14 then
				blink = 2 + math.random() * 3.5
			end
			local bounce = if calm then 0 else 1
			local step = math.sin(stride * 2.2) * pace
			local live: Turns = {
				Body = V(0, step * 4, math.sin(time * 1.7) * 1.2 * bounce + math.cos(stride * 2.2) * 5 * pace * bounce),
				Head = V(math.sin(time * 2.1) * 1.5 * bounce + (if speaking then math.sin(time * 6) * 2.5 * bounce else 0), 0, math.sin(time * 1.1) * 2 * bounce),
				Jaw = V(mouth, 0, 0), Tie = V(math.sin(time * 2.3) * 2 - math.abs(step) * 8, 0, step * 6),
				LegL = V(step * 34, 0, 0), LegR = V(-step * 34, 0, 0), ArmL = V(-step * 22, 0, 0), ArmR = V(step * 22, 0, 0),
			}
			if pose == BossBody.Poses.Wave and not calm then
				live.ForeL = V(0, 0, math.sin(time * 9) * 26)
			end
			local head = pieces.Head
			if target and head then
				local way = root:PointToObjectSpace(target) - head.joint * size
				local flat = math.sqrt(way.X ^ 2 + way.Z ^ 2)
				live.Head = (live.Head :: Vector3) + V(math.clamp(math.deg(-math.atan2(way.Y, flat)), -20, 32), math.clamp(math.deg(math.atan2(way.X, way.Z)), -60, 60), 0)
			end
			local world: { [string]: CFrame } = {}
			local lift = root * CFrame.new(0, math.abs(math.cos(stride * 2.2)) * 0.35 * pace * size * bounce, 0)
			for _, piece in order do
				local name = piece.name
				local goal = pose[name] or Vector3.zero
				local turn = (now[name] or Vector3.zero):Lerp(goal, share)
				now[name] = turn
				turn += live[name] or Vector3.zero
				if blink < 0 and (name == "LidL" or name == "LidR") then
					turn = V(OPEN, 0, 0)
				end
				local up = pieces[piece.under]
				local at = (if up then world[piece.under] else lift) * CFrame.new((piece.joint - (if up then up.joint else Vector3.zero)) * size) * degrees(turn)
				world[name] = at
				piece.part.CFrame = at * CFrame.new(piece.offset * size)
			end
			fist = if world.ForeR then root.Rotation + world.ForeR * (FIST * size) else nil
		end,
		hand = function()
			return fist
		end,
		destroy = function()
			model:Destroy()
		end,
	}
end

return BossBody
