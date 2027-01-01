--!strict
-- The bodies of the sandworm, the cyclops and the haunted house: every piece found by the name of its joint. Finished models come from
-- CreatureArt as soon as it has a kind with that name. Until then each joint is a few plain blocks. Either way a joint is placed by its
-- own frame, so HugeController never has to know which of the two it moves.
-- In the space of a model its front is +Z, its left is +X, its feet stand on 0, and it is as big as it is in the game.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CreatureArt = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("CreatureArt"))

local HugeArt = {}

type Piece = { part: BasePart, at: CFrame } -- at: from its joint
type Joint = { parent: string?, at: Vector3, pieces: { Piece }, frame: CFrame }
export type Rig = { kind: string, folder: Folder, joints: { [string]: Joint }, order: { string }, scale: number, parts: { BasePart }, frames: { CFrame } }

local V, NEW = Vector3.new, CFrame.new
local AWAY = NEW(0, -500, 0)
type Plain = { any } -- size, where its middle is from the joint, colour, shape or material, turn
type Kind = { order: { string }, joints: { [string]: { any } }, plain: { [string]: { Plain } } }

local HIDE, GUM, TOOTH, EARTH = "B98A55", "C65B54", "F3E7CC", "8D6B42"
local SKIN, CLOTH, WHITE = "7D9A76", "6B5138", "F6F1E2"
local WOOD, DARK, ROOF, TRIM, GLOW = "6C6480", "3A3448", "4B3B5E", "B7A58A", "FFC85A"

-- One half of a pointed roof: a wedge, turned to its side.
local function slope(side: number): Plain
	return { V(20, 7, 10.4), V(side * 5.2, 15.5, 0), ROOF, "Wedge", CFrame.Angles(0, -side * math.pi / 2, 0) }
end

local KINDS: { [string]: Kind } = {
	Sandworm = {
		order = { "Head", "Petal1", "Petal2", "Petal3", "Petal4", "Seg1", "Seg2", "Seg3", "Seg4", "Seg5", "Seg6", "Seg7", "Seg8", "Seg9", "Seg10", "Mound" },
		joints = { Head = { V(0, 6, 0) }, Mound = { V(0, 0, 0) } }, -- the rest is filled in below
		plain = {
			Head = { { V(12, 9, 9), V(0, 0, 0), HIDE, "Cylinder", CFrame.Angles(0, math.pi / 2, 0) }, { V(1, 7.6, 7.6), V(0, 0, 4.9), GUM, "Cylinder", CFrame.Angles(0, math.pi / 2, 0) } },
			Mound = { { V(20, 5, 20), V(0, 0, 0), EARTH, "Ball" }, { V(13, 4, 13), V(0, 0, -9), EARTH, "Ball" }, { V(3, 2, 3), V(5, 2, 4), "A5834F", "Ball" }, { V(2, 1.6, 2), V(-4, 2.4, 2), "A5834F", "Ball" } },
		},
	},
	Cyclops = {
		order = { "Body", "Head", "Eye", "Lid", "ArmL", "ArmR", "HandL", "HandR", "LegL", "LegR", "ShinL", "ShinR" },
		joints = {
			Body = { V(0, 24, 0) }, Head = { V(0, 41, 1), "Body" }, Eye = { V(0, 46.5, 6), "Head" }, Lid = { V(0, 46.5, 6), "Head" },
			ArmL = { V(10, 38, 0), "Body" }, ArmR = { V(-10, 38, 0), "Body" }, HandL = { V(13, 23, 1), "ArmL" }, HandR = { V(-13, 23, 1), "ArmR" },
			LegL = { V(5.5, 24, 0) }, LegR = { V(-5.5, 24, 0) }, ShinL = { V(6.5, 13, 1), "LegL" }, ShinR = { V(-6.5, 13, 1), "LegR" },
		},
		plain = {
			Body = { { V(18, 17, 11), V(0, 8, 0), SKIN }, { V(19, 8, 12), V(0, -0.5, 0), CLOTH }, { V(3, 20, 12.6), V(4, 8, 0), CLOTH, nil, CFrame.Angles(0, 0, 0.5) } },
			Head = { { V(11, 12, 11), V(0, 5, 0), SKIN }, { V(7, 2, 2), V(0, 1, 5), "5A2F2B" }, { V(1.2, 1.6, 0.8), V(1.6, 2, 5.6), TOOTH }, { V(2, 5, 2), V(0, 12.5, 0), TOOTH } },
			Eye = { { V(6.5, 6.5, 6.5), V(0, 0, -1.4), WHITE, "Ball" }, { V(3, 3, 3), V(0, 0, 0.8), "3C7BC0", "Ball" }, { V(1.6, 1.6, 1.6), V(0, 0, 1.7), "1A1A1A", "Ball" } },
			Lid = { { V(7.4, 7.4, 4), V(0, 0, 0.9), "6C8866", "Ball" } },
			ArmL = { { V(5, 15, 5), V(1.5, -7, 0.5), SKIN } }, ArmR = { { V(5, 15, 5), V(-1.5, -7, 0.5), SKIN } },
			HandL = { { V(6, 7, 6), V(0, -3, 0), SKIN } }, HandR = { { V(6, 7, 6), V(0, -3, 0), SKIN } },
			LegL = { { V(7, 12, 7.5), V(0.5, -5.5, 0.5), SKIN } }, LegR = { { V(7, 12, 7.5), V(-0.5, -5.5, 0.5), SKIN } },
			ShinL = { { V(6, 11, 6), V(0, -6, 0), SKIN }, { V(8, 3.4, 12), V(0, -11.3, 2), SKIN } }, ShinR = { { V(6, 11, 6), V(0, -6, 0), SKIN }, { V(8, 3.4, 12), V(0, -11.3, 2), SKIN } },
		},
	},
	HauntedHouse = {
		order = { "Body", "Door", "ShutterL", "ShutterR", "Chimney", "LegFL", "LegFR", "LegBL", "LegBR", "ShinFL", "ShinFR", "ShinBL", "ShinBR" },
		joints = { -- of a house that sits: its floor is on 0. The legs are measured from there too, hanging down
			Body = { V(0, 0, 0) }, Door = { V(2.6, 0.4, 9), "Body" }, ShutterL = { V(1.8, 15, 9.9), "Body" }, ShutterR = { V(-1.8, 15, 9.9), "Body" }, Chimney = { V(-5, 17, -3), "Body" },
			LegFL = { V(6, 0, 6), "Body" }, LegFR = { V(-6, 0, 6), "Body" }, LegBL = { V(6, 0, -6), "Body" }, LegBR = { V(-6, 0, -6), "Body" },
			ShinFL = { V(7.5, -10, 8), "LegFL" }, ShinFR = { V(-7.5, -10, 8), "LegFR" }, ShinBL = { V(7.5, -10, -8), "LegBL" }, ShinBR = { V(-7.5, -10, -8), "LegBR" },
		},
		plain = {
			Body = {
				{ V(18, 0.6, 18), V(0, 0.1, 0), TRIM }, { V(18, 11, 0.8), V(0, 5.8, -9), WOOD }, { V(0.8, 11, 18), V(9, 5.8, 0), WOOD }, { V(0.8, 11, 18), V(-9, 5.8, 0), WOOD },
				{ V(6.4, 11, 0.8), V(5.8, 5.8, 9), WOOD }, { V(6.4, 11, 0.8), V(-5.8, 5.8, 9), WOOD }, { V(5.2, 3, 0.8), V(0, 9.8, 9), WOOD }, { V(18, 1, 18), V(0, 11.5, 0), DARK },
				slope(1), slope(-1), { V(6, 7, 1.2), V(0, 15, 9.2), WOOD }, { V(3.6, 4, 0.4), V(0, 15, 9.9), GLOW, "Neon" },
				{ V(3, 3.4, 0.5), V(5.8, 6, 9.3), GLOW, "Neon" }, { V(3, 3.4, 0.5), V(-5.8, 6, 9.3), GLOW, "Neon" }, { V(5, 0.35, 2.4), V(0, 0, 10.2), TRIM },
				{ V(1.2, 0.3, 1.2), V(0, 9, 0), GLOW, "Neon" }, { V(4, 4, 2), V(-5, 2.4, -7), DARK }, { V(5, 0.3, 6), V(2, 0.5, 0), "8C3B3B" },
			},
			Door = { { V(5.2, 8, 0.5), V(-2.6, 4, 0), "7A3E2E" }, { V(0.5, 0.5, 0.9), V(-4.6, 4, 0.2), "E8C45A", "Ball" } },
			ShutterL = { { V(1.8, 4, 0.35), V(0.9, 0, 0), DARK } }, ShutterR = { { V(1.8, 4, 0.35), V(-0.9, 0, 0), DARK } },
			Chimney = { { V(2.8, 7, 2.8), V(0, 2.5, 0), "7E5148" }, { V(3.6, 0.9, 3.6), V(0, 6, 0), DARK } },
		},
	},
}
do -- what comes in rows
	local worm, house = KINDS.Sandworm, KINDS.HauntedHouse
	for i = 1, 4 do
		local turn = (i - 0.5) * math.pi / 2
		local out = V(math.cos(turn), math.sin(turn), 0)
		worm.joints["Petal" .. i] = { V(0, 6, 5.4) + out * 3.7, "Head" }
		worm.plain["Petal" .. i] = { { V(5.4, 1.1, 7), -out * 0.6 + V(0, 0, 3.2), HIDE, nil, CFrame.Angles(0, 0, turn - math.pi / 2) }, { V(0.9, 1.6, 0.9), -out * 1.6 + V(0, 0, 5), TOOTH, nil, CFrame.Angles(0, 0, turn - math.pi / 2) } }
	end
	for i = 1, 10 do
		local wide = if i < 6 then 9.4 else 9.4 - (i - 5) * 1.35
		worm.joints["Seg" .. i] = { V(0, 6, -7 * i) }
		worm.plain["Seg" .. i] = { { V(8, wide, wide), Vector3.zero, if i % 2 == 0 then HIDE else "A87A48", "Cylinder", CFrame.Angles(0, math.pi / 2, 0) }, { V(1.4, wide + 1, wide + 1), V(0, 0, 2.8), "8F653B", "Cylinder", CFrame.Angles(0, math.pi / 2, 0) } }
	end
	for _, corner in { "FL", "FR", "BL", "BR" } do
		house.plain["Leg" .. corner] = { { V(2.6, 11, 2.6), (house.joints["Shin" .. corner][1] - house.joints["Leg" .. corner][1]) / 2, WOOD } }
		house.plain["Shin" .. corner] = { { V(2, 10, 2), V(0, -4.6, 0), DARK }, { V(4.6, 1.2, 5.6), V(0, -9.4, 0.8), DARK } }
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

-- Whoever came later brings its own plain blocks, see HugeBodies.
function HugeArt.add(name: string, kind: any)
	KINDS[name] = kind
end

-- Is there a body for this one at all?
function HugeArt.has(kind: string): boolean
	return KINDS[kind] ~= nil
end

function HugeArt.build(kind: string, scale: number): Rig
	local art, own = (CreatureArt.Kinds :: any)[kind], KINDS[kind]
	local folder = Instance.new("Folder")
	folder.Name = kind
	local rig: Rig = { kind = kind, folder = folder, joints = {}, order = if art then art.order else own.order, scale = scale, parts = {}, frames = {} }
	for _, name in rig.order do
		local at: Vector3 = if art then art.joints[name].at else own.joints[name][1]
		local joint: Joint = { parent = if art then art.joints[name].parent else own.joints[name][2], at = at, pieces = {}, frame = AWAY }
		if art then
			for _, item in CreatureArt.pieces(kind, name) do
				table.insert(joint.pieces, { part = item.part, at = NEW(-at) * item.at })
			end
		else
			for _, row in own.plain[name] do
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
