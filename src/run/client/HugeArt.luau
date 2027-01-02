--!strict
-- The bodies of the sandworm, the cyclops and the haunted house: every piece found by the name of its joint. Where the joints are is in
-- HugeBodies, through CreatureArt. In a place without their models each joint is a few plain blocks. Either way a joint is placed by its
-- own frame, so HugeController never has to know which of the two it moves.
-- In the space of a model its front is +Z, its left is +X, its feet stand on 0, and it is as big as it is in the game.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CreatureArt = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("CreatureArt"))
local Props = require(script.Parent:WaitForChild("Props"))

local HugeArt = {}

type Piece = { part: BasePart, at: CFrame } -- at: from its joint
type Joint = { parent: string?, at: Vector3, pieces: { Piece }, frame: CFrame, longer: number? }
export type Rig = { kind: string, folder: Folder, joints: { [string]: Joint }, order: { string }, scale: number, parts: { BasePart }, frames: { CFrame }, sole: number } -- sole: how far the end of a lower leg is under its joint

local V, NEW = Vector3.new, CFrame.new
local AWAY = NEW(0, -500, 0)
type Plain = { any } -- size, where its middle is from the joint, colour, shape or material, turn
type Kind = { [string]: { Plain } } -- the blocks of every joint

local HIDE, GUM, TOOTH, EARTH = "B98A55", "C65B54", "F3E7CC", "8D6B42"
local SKIN, CLOTH, WHITE = "7D9A76", "6B5138", "F6F1E2"
local WOOD, DARK, ROOF, TRIM, GLOW = "6C6480", "3A3448", "4B3B5E", "B7A58A", "FFC85A"

-- One half of a pointed roof: a wedge, turned to its side.
local function slope(side: number): Plain
	return { V(20, 7, 10.4), V(side * 5.2, 15.5, 0), ROOF, "Wedge", CFrame.Angles(0, -side * math.pi / 2, 0) }
end

local KINDS: { [string]: Kind } = {
	Sandworm = {
		Head = { { V(5, 19, 19), V(0, 0, 1), HIDE, "Cylinder", CFrame.Angles(0, math.pi / 2, 0) }, { V(1, 15, 15), V(0, 0, 3.4), GUM, "Cylinder", CFrame.Angles(0, math.pi / 2, 0) } },
		Mound = { { V(20, 5, 20), V(0, 0, 0), EARTH, "Ball" }, { V(13, 4, 13), V(0, 0, -9), EARTH, "Ball" }, { V(3, 2, 3), V(5, 2, 4), "A5834F", "Ball" }, { V(2, 1.6, 2), V(-4, 2.4, 2), "A5834F", "Ball" } },
	},
	Cyclops = {
		Body = { { V(18, 17, 11), V(0, 8, 0), SKIN }, { V(19, 8, 12), V(0, -0.5, 0), CLOTH }, { V(3, 20, 12.6), V(4, 8, 0), CLOTH, nil, CFrame.Angles(0, 0, 0.5) } },
		Head = { { V(11, 12, 11), V(0, 5, 0), SKIN }, { V(7, 2, 2), V(0, 1, 5), "5A2F2B" }, { V(1.2, 1.6, 0.8), V(1.6, 2, 5.6), TOOTH }, { V(2, 5, 2), V(0, 12.5, 0), TOOTH } },
		Eye = { { V(6.5, 6.5, 6.5), V(0, 0, -1.4), WHITE, "Ball" }, { V(3, 3, 3), V(0, 0, 0.8), "3C7BC0", "Ball" }, { V(1.6, 1.6, 1.6), V(0, 0, 1.7), "1A1A1A", "Ball" } },
		Lid = { { V(7.4, 7.4, 4), V(0, 0, 0.9), "6C8866", "Ball" } },
		ArmL = { { V(5, 15, 5), V(1.5, -7, 0.5), SKIN } }, ArmR = { { V(5, 15, 5), V(-1.5, -7, 0.5), SKIN } },
		HandL = { { V(6, 7, 6), V(0, -3, 0), SKIN } }, HandR = { { V(6, 7, 6), V(0, -3, 0), SKIN } },
		LegL = { { V(7, 12, 7.5), V(0.5, -5.5, 0.5), SKIN } }, LegR = { { V(7, 12, 7.5), V(-0.5, -5.5, 0.5), SKIN } },
		ShinL = { { V(6, 11, 6), V(0, -6, 0), SKIN }, { V(8, 3.4, 12), V(0, -11.3, 2), SKIN } }, ShinR = { { V(6, 11, 6), V(0, -6, 0), SKIN }, { V(8, 3.4, 12), V(0, -11.3, 2), SKIN } },
	},
	HauntedHouse = {
		Body = {
			{ V(18, 0.6, 18), V(0, 0.1, 0), TRIM }, { V(18, 11, 0.8), V(0, 5.8, -9), WOOD }, { V(0.8, 11, 18), V(9, 5.8, 0), WOOD }, { V(0.8, 11, 18), V(-9, 5.8, 0), WOOD },
			{ V(6.4, 11, 0.8), V(5.8, 5.8, 9), WOOD }, { V(6.4, 11, 0.8), V(-5.8, 5.8, 9), WOOD }, { V(5.2, 3, 0.8), V(0, 9.8, 9), WOOD }, { V(18, 1, 18), V(0, 11.5, 0), DARK },
			slope(1), slope(-1), { V(6, 7, 1.2), V(0, 15, 9.2), WOOD }, { V(3.6, 4, 0.4), V(0, 15, 9.9), GLOW, "Neon" },
			{ V(3, 3.4, 0.5), V(5.8, 6, 9.3), GLOW, "Neon" }, { V(3, 3.4, 0.5), V(-5.8, 6, 9.3), GLOW, "Neon" }, { V(5, 0.35, 2.4), V(0, 0, 10.2), TRIM },
			{ V(1.2, 0.3, 1.2), V(0, 9, 0), GLOW, "Neon" }, { V(4, 4, 2), V(-5, 2.4, -7), DARK }, { V(5, 0.3, 6), V(2, 0.5, 0), "8C3B3B" },
		},
		DoorL = { { V(3.2, 8, 0.5), V(-1.6, 4, 0), "7A3E2E" }, { V(0.5, 0.5, 0.9), V(-2.8, 4, 0.2), "E8C45A", "Ball" } }, DoorR = { { V(3.2, 8, 0.5), V(1.6, 4, 0), "7A3E2E" } },
		ShutOutL = { { V(1.8, 4, 0.35), V(0.9, 0, 0), DARK } }, ShutInL = { { V(1.8, 4, 0.35), V(-0.9, 0, 0), DARK } }, ShutOutR = { { V(1.8, 4, 0.35), V(-0.9, 0, 0), DARK } }, ShutInR = { { V(1.8, 4, 0.35), V(0.9, 0, 0), DARK } },
		Tongue = { { V(5, 0.3, 4), V(0, 0, 2), "8C3B3B" } },
		Chimney = { { V(2.8, 7, 2.8), V(0, 2.5, 0), "7E5148" }, { V(3.6, 0.9, 3.6), V(0, 6, 0), DARK } },
	},
}
do -- what comes in rows
	local worm, house = KINDS.Sandworm, KINDS.HauntedHouse
	local long, legs = (CreatureArt.Kinds :: any).Sandworm.joints, (CreatureArt.Kinds :: any).HauntedHouse.joints
	for i = 1, 5 do
		local out = (long["Petal" .. i].at - long.Head.at) * V(1, 1, 0)
		local turn = CFrame.Angles(0, 0, math.atan2(out.Y, out.X) - math.pi / 2)
		worm["Petal" .. i] = { { V(8, 1.6, 9), V(0, 0, 4.2), HIDE, nil, turn } }
	end
	for i = 1, 10 do
		local wide = if i < 6 then 20 else 20 - (i - 5) * 2.6
		worm["Seg" .. i] = { { V(6.4, wide, wide), Vector3.zero, if i % 2 == 0 then HIDE else "A87A48", "Cylinder", CFrame.Angles(0, math.pi / 2, 0) }, { V(1.4, wide + 1, wide + 1), V(0, 0, 2.4), "8F653B", "Cylinder", CFrame.Angles(0, math.pi / 2, 0) } }
	end
	for _, corner in { "FL", "FR", "BL", "BR" } do
		house["Leg" .. corner] = { { V(2.6, 11, 2.6), (legs["Shin" .. corner].at - legs["Leg" .. corner].at) / 2, WOOD } }
		house["Shin" .. corner] = { { V(2, 10, 2), V(0, -5, 0), DARK }, { V(4.6, 1.2, 5.6), V(0, -9.8, 0.8), DARK } }
	end
end

local function plain(row: Plain): Piece
	local wedge = row[4] == "Wedge"
	local part: BasePart = if wedge then Instance.new("WedgePart") else Instance.new("Part")
	part.Size, part.Color, part.Material = row[1], Color3.fromHex(row[3]), if row[4] == "Neon" then Enum.Material.Neon else Enum.Material.SmoothPlastic
	if row[4] == "Ball" then -- a sphere that may be wider than it is high
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType, mesh.Parent = Enum.MeshType.Sphere, part
	elseif row[4] == "Cylinder" then
		(part :: Part).Shape = Enum.PartType.Cylinder
	end
	return { part = part, at = NEW(row[2]) * (row[5] or CFrame.identity) }
end

-- Whoever came later brings its own plain blocks, see the folder HugeBodies, with the joints for as long as it has no model:
-- { order, joints = { [name] = { at, parent } }, plain = { [name] = blocks }, sole }
function HugeArt.add(name: string, kind: any)
	KINDS[name] = kind
end

-- Is there a body for this one at all?
function HugeArt.has(kind: string): boolean
	return KINDS[kind] ~= nil
end

function HugeArt.build(kind: string, scale: number): Rig
	local art, own = (CreatureArt.Kinds :: any)[kind], KINDS[kind] :: any
	local folder = Instance.new("Folder")
	folder.Name = kind
	local rig: Rig = { kind = kind, folder = folder, joints = {}, order = if art then art.order else own.order, scale = scale, parts = {}, frames = {}, sole = (if art then art.sole else own.sole) or 0 }
	for _, name in rig.order do
		local at: Vector3 = if art then art.joints[name].at else own.joints[name][1]
		local joint: Joint = { parent = if art then art.joints[name].parent else own.joints[name][2], at = at, pieces = {}, frame = AWAY }
		local like = if art then art.joints[name].like else nil
		local from: Vector3 = if like then art.joints[like].at else at -- three leaves, one model: it stands where the first one is
		for _, item in if art then CreatureArt.pieces(kind, name) else {} do
			table.insert(joint.pieces, { part = item.part, at = NEW(-from) * item.at })
		end
		if #joint.pieces == 0 then -- its models are not in this place
			for _, row in (own.plain or own)[name] do
				table.insert(joint.pieces, plain(row))
			end
		end
		for _, piece in joint.pieces do
			local part = piece.part
			part.Size *= scale
			piece.at = NEW(piece.at.Position * scale) * piece.at.Rotation
			part.Name = name
			part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, name ~= "Mound"
			part.CFrame, part.Parent = AWAY, folder
		end
		rig.joints[name] = joint
	end
	if kind == "HauntedHouse" then -- the lamp of its room, warm enough to walk towards
		local piece = rig.joints.Body.pieces[1]
		local spot, lamp = Instance.new("Attachment"), Instance.new("PointLight")
		spot.CFrame = piece.at:Inverse() * NEW(0, 7.5 * scale, 0)
		lamp.Color, lamp.Brightness, lamp.Range, lamp.Shadows = Color3.fromHex("FFC27A"), 0.85, 17 * scale, true
		lamp.Parent, spot.Parent = spot, piece.part
		for _, item in rig.joints.Body.pieces do -- neon burns brighter than its colour, so its windows are a deep amber. The small one is the fireplace: dark, with flames in front
			if item.part:IsA("MeshPart") and item.part.Material == Enum.Material.Neon then
				local fire = item.part.Size.X < 8 * scale
				item.part.Color = Color3.fromHex(if fire then "6A2A10" else "B3671B")
				if fire then
					item.part.Material = Enum.Material.SmoothPlastic
					Props.flames(item.part, 2 * scale, 7).ZOffset = 1.6 * scale
				end
			end
		end
	end
	folder.Parent = workspace
	return rig
end

-- Where a joint is when nothing is bent, from the one above it. In studs of the game.
function HugeArt.rest(rig: Rig, name: string): CFrame
	local joint = rig.joints[name]
	local above = if joint.parent then rig.joints[joint.parent] else nil
	return NEW((joint.at - (if above then above.at else Vector3.zero)) * rig.scale)
end

-- Sets a joint by its own frame in the world. HugeArt.hang puts it on the one above it, bent like this.
function HugeArt.set(rig: Rig, name: string, frame: CFrame)
	local joint = rig.joints[name]
	if joint then
		joint.frame = frame
	end
end
function HugeArt.hang(rig: Rig, name: string, bend: CFrame?): CFrame
	local joint = rig.joints[name]
	if not joint then
		return CFrame.identity
	end
	local above = if joint.parent then rig.joints[joint.parent].frame else CFrame.identity
	joint.frame = above * HugeArt.rest(rig, name) * (bend or CFrame.identity)
	return joint.frame
end
-- A frame for a piece that lies along a way: +Z goes there, and its top is where back points while it stands upright. It turns evenly, without a jump when the way
-- passes straight up.
function HugeArt.lay(at: Vector3, way: Vector3, back: Vector3): CFrame
	local w = if way.Magnitude > 1e-3 then way.Unit else Vector3.yAxis
	local axis = Vector3.yAxis:Cross(w)
	local up = if axis.Magnitude < 1e-3 then back else CFrame.fromAxisAngle(axis.Unit, math.acos(math.clamp(w.Y, -1, 1))):VectorToWorldSpace(back)
	return CFrame.lookAlong(at, w, up) * CFrame.Angles(0, math.pi, 0)
end
-- Makes the pieces of a joint longer along its +Z, for a neck or a thread that reaches. Small changes are left out.
function HugeArt.stretch(rig: Rig, name: string, longer: number)
	local joint = rig.joints[name]
	longer = math.clamp(math.round(longer * 25) / 25, 0.2, 4)
	if not joint or (joint.longer or 1) == longer then
		return
	end
	local change = longer / (joint.longer or 1)
	joint.longer = longer
	for _, piece in joint.pieces do
		local along = piece.at:VectorToObjectSpace(Vector3.zAxis)
		piece.part.Size *= V(1, 1, 1) + V(math.abs(along.X), math.abs(along.Y), math.abs(along.Z)) * (change - 1)
		piece.at = NEW(piece.at.Position * V(1, 1, change)) * piece.at.Rotation
	end
end
function HugeArt.hide(rig: Rig, name: string)
	HugeArt.set(rig, name, AWAY)
end

-- Everything to where its joint is, in one go.
function HugeArt.draw(rig: Rig)
	table.clear(rig.parts)
	table.clear(rig.frames)
	for _, joint in rig.joints do
		for _, piece in joint.pieces do
			table.insert(rig.parts, piece.part)
			table.insert(rig.frames, joint.frame * piece.at)
		end
	end
	workspace:BulkMoveTo(rig.parts, rig.frames, Enum.BulkMoveMode.FireCFrameChanged)
end

local function between(a: Vector3, b: Vector3): CFrame -- turns what pointed one way so that it points the other
	local axis, dot = a:Cross(b), a.Unit:Dot(b.Unit)
	return if axis.Magnitude < 1e-4 then CFrame.identity else CFrame.fromAxisAngle(axis.Unit, math.acos(math.clamp(dot, -1, 1)))
end

-- A leg of two pieces from where it hangs to a foot on the ground. hip: the frame it hangs from, unbent. knee: which way the knee points.
-- ankle: how far the end of the lower piece is under its joint, in the model.
function HugeArt.leg(rig: Rig, upper: string, lower: string, hip: CFrame, foot: Vector3, knee: Vector3, ankle: Vector3)
	local thigh = (rig.joints[lower].at - rig.joints[upper].at) * rig.scale
	local shin = ankle * rig.scale
	local to = hip:PointToObjectSpace(foot)
	local long = math.clamp(to.Magnitude, math.abs(thigh.Magnitude - shin.Magnitude) + 0.5, thigh.Magnitude + shin.Magnitude - 0.05)
	local way = if to.Magnitude > 0.1 then to.Unit else -Vector3.yAxis
	local front = hip:VectorToObjectSpace(knee)
	front -= way * front:Dot(way)
	front = if front.Magnitude > 0.05 then front.Unit else Vector3.zAxis
	local cos = math.clamp((thigh.Magnitude ^ 2 + long ^ 2 - shin.Magnitude ^ 2) / (2 * thigh.Magnitude * long), -1, 1)
	local bent = way * thigh.Magnitude * cos + front * thigh.Magnitude * math.sqrt(1 - cos * cos)
	rig.joints[upper].frame = hip * between(thigh, bent)
	rig.joints[lower].frame = hip * NEW(bent) * between(shin, way * long - bent)
end

function HugeArt.destroy(rig: Rig)
	rig.folder:Destroy()
end

return HugeArt
