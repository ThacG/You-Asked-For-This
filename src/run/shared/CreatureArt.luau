--!strict
-- Joints, sounds and stand-in shapes of every creature. The pieces are MeshParts in ReplicatedStorage.CreaturePieces, all modelled
-- in one shared space: feet at 0, front towards +Z. Without them CreatureController builds the stand-in from plain parts.
-- The sound paths are local copies that only work in Studio on the computer that staged them, until uploads are approved.
local V = Vector3.new

export type Joint = { parent: string?, at: Vector3 }
export type Plain = { size: Vector3, at: Vector3, color: string, ball: boolean? }
export type Shape = { part: BasePart, at: CFrame }
export type Art = { joints: { [string]: Joint }, order: { string }, sounds: { [string]: { any } }, plain: { [string]: { Plain } }, pace: number, rig: string?, style: any, clear: number?, glow: string?, mood: string?, shy: boolean?, boxed: boolean?, heap: boolean?, lamp: { range: number, angle: number }?,
	moves: string?, pitch: number?, trail: string?, hop: boolean?, wag: boolean?, awake: number?, borrow: { from: string, at: { [string]: Vector3 } }? } -- the last ones: see CrowdArt and PetArt

local Art: { [string]: any } = {
	Chicken = {
		pace = 1.15, -- how far the legs turn for every stud
		joints = {
			Body = { at = V(0, 1.55, 0) },
			Head = { parent = "Body", at = V(0, 3.12, 0.08) },
			Jaw = { parent = "Head", at = V(0, 3.39, 0.71) },
			Lids = { parent = "Head", at = V(0, 3.72, 0.62) },
			WingL = { parent = "Body", at = V(1.08, 2.85, 0.05) },
			WingR = { parent = "Body", at = V(-1.08, 2.85, 0.05) },
			LegL = { at = V(0.55, 1.48, -0.11) },
			LegR = { at = V(-0.55, 1.48, -0.11) },
		},
		order = { "Body", "Head", "Jaw", "Lids", "WingL", "WingR", "LegL", "LegR" },
		sounds = { -- file, volume, how far it carries
			Cluck = { "ChickenCluck", 0.7, 90 },
			Startle = { "ChickenStartle", 0.9, 110 },
			Squawk = { "ChickenSquawk", 0.9, 150 },
			Peep = { "ChickenCluck", 0.3, 45 },
			Pant = { "ChickenPant", 0.8, 70 },
			Caught = { "ChickenCaught", 1, 150 },
			Carried = { "ChickenSquawk", 0.7, 150 },
		},
		plain = {
			Body = { { size = V(2, 2, 2), at = V(0, 2.1, 0), color = "F1ECE0" } },
			Head = { { size = V(1.2, 1.2, 1.2), at = V(0, 3.6, 0.3), color = "F1ECE0" }, { size = V(0.3, 0.7, 1), at = V(0, 4.4, 0.2), color = "E03A30" } },
			Jaw = { { size = V(0.5, 0.3, 0.6), at = V(0, 3.5, 1.1), color = "FFC933" } },
			Lids = {},
			WingL = { { size = V(0.3, 1.2, 1.2), at = V(1, 2.2, -0.3), color = "E6E3DB" } },
			WingR = { { size = V(0.3, 1.2, 1.2), at = V(-1, 2.2, -0.3), color = "E6E3DB" } },
			LegL = { { size = V(0.6, 1.4, 1), at = V(0.43, 0.7, 0), color = "F5772A" } },
			LegR = { { size = V(0.6, 1.4, 1), at = V(-0.43, 0.7, 0), color = "F5772A" } },
		},
	},
	Cat = {
		pace = 0.95,
		joints = {
			Body = { at = V(0, 1.5, -0.4) },
			Head = { parent = "Body", at = V(0, 2.6, 1.15) },
			Lids = { parent = "Head", at = V(0, 3.12, 2.4) },
			Tail = { parent = "Body", at = V(0, 2.4, -2.1) },
			TailTip = { parent = "Tail", at = V(0, 4.2, -2.95) },
			PawFL = { parent = "Body", at = V(0.86, 1.75, 0.95) },
			PawFR = { parent = "Body", at = V(-0.86, 1.75, 0.95) },
			PawBL = { parent = "Body", at = V(0.92, 1.75, -1.4) },
			PawBR = { parent = "Body", at = V(-0.92, 1.75, -1.4) },
		},
		order = { "Body", "Head", "Lids", "Tail", "TailTip", "PawFL", "PawFR", "PawBL", "PawBR" },
		sounds = {
			Meow = { "CatMeow", 0.45, 90 },
			Purr = { "CatPurr", 0.9, 60 },
			Hiss = { "CatHiss", 0.9, 110 },
			Yowl = { "CatYowl", 0.9, 150 },
			Peep = { "CatMeow", 0.15, 45 },
			Pant = { "CatPurr", 0.4, 60 },
			Caught = { "CatCaught", 1, 150 },
			Carried = { "CatCaught", 0.75, 150 },
		},
		plain = {
			Body = { { size = V(3, 2.6, 4.4), at = V(0, 2, -0.3), color = "7B7499" } },
			Head = { { size = V(2.6, 2, 1.8), at = V(0, 2.8, 1.8), color = "7B7499" }, { size = V(0.7, 1.2, 0.2), at = V(0, 1.4, 2.2), color = "2F7FF2" } },
			Lids = {},
			Tail = { { size = V(0.9, 1.8, 0.9), at = V(0, 3.3, -2.8), color = "373248" } },
			TailTip = { { size = V(1.1, 1.1, 1.8), at = V(0, 4.6, -2.2), color = "7B7499" } },
			PawFL = { { size = V(1, 1.6, 1), at = V(0.86, 0.8, 1), color = "F0E4CB" } },
			PawFR = { { size = V(1, 1.6, 1), at = V(-0.86, 0.8, 1), color = "F0E4CB" } },
			PawBL = { { size = V(1, 1.6, 1), at = V(0.92, 0.8, -1.4), color = "F0E4CB" } },
			PawBR = { { size = V(1, 1.6, 1), at = V(-0.92, 0.8, -1.4), color = "F0E4CB" } },
		},
	},
	-- Never walks in anywhere: SurpriseController puts its foot through the roof, SceneryController stands it outside the window.
	Kaiju = {
		pace = 0.3,
		joints = {
			Body = { at = V(0, 4.8, -0.6) },
			Head = { parent = "Body", at = V(0, 10.1, 1.6) },
			Jaw = { parent = "Head", at = V(0, 10.1, 2.0) },
			Tail = { parent = "Body", at = V(0, 4.8, -2) },
			TailTip = { parent = "Tail", at = V(0, 2.3, -5.8) },
			ArmL = { parent = "Body", at = V(2.6, 8.3, 0.8) },
			ArmR = { parent = "Body", at = V(-2.6, 8.3, 0.8) },
			LegL = { at = V(2.2, 5.4, -0.3) },
			LegR = { at = V(-2.2, 5.4, -0.3) },
			ShinL = { parent = "LegL", at = V(2.4, 3.1, 0) },
			ShinR = { parent = "LegR", at = V(-2.4, 3.1, 0) },
		},
		order = { "Body", "Head", "Jaw", "Tail", "TailTip", "ArmL", "ArmR", "LegL", "LegR", "ShinL", "ShinR" },
		sounds = {
			Step = { "KaijuStep", 1, 420 },
			Roar = { "KaijuRoar", 0.9, 600 },
		},
		plain = {
			Body = { { size = V(5, 6.5, 5), at = V(0, 7, 0), color = "2A313B" }, { size = V(1.6, 4.5, 0.6), at = V(0, 11, -2.4), color = "2F86E0" } },
			Head = { { size = V(3.8, 1.8, 4), at = V(0, 11.2, 3.4), color = "2A313B" } },
			Jaw = { { size = V(3, 0.9, 3.2), at = V(0, 9.6, 3.4), color = "2A313B" } },
			Tail = { { size = V(3, 3, 4), at = V(0, 3.4, -4), color = "2A313B" } },
			TailTip = { { size = V(2.8, 2.8, 2.8), at = V(0, 2, -10.5), color = "2A313B" } },
			ArmL = { { size = V(1.8, 4, 1.8), at = V(3.3, 6.5, 1.5), color = "2A313B" } },
			ArmR = { { size = V(1.8, 4, 1.8), at = V(-3.3, 6.5, 1.5), color = "2A313B" } },
			LegL = { { size = V(3, 4, 3.6), at = V(2.3, 4.4, -0.3), color = "2A313B" } },
			LegR = { { size = V(3, 4, 3.6), at = V(-2.3, 4.4, -0.3), color = "2A313B" } },
			ShinL = { { size = V(3.2, 3, 4.6), at = V(2.4, 1.5, 0.4), color = "2A313B" } },
			ShinR = { { size = V(3.2, 3, 4.6), at = V(-2.4, 1.5, 0.4), color = "2A313B" } },
		},
	},
	Dinosaur = {
		pace = 0.45,
		joints = {
			Body = { at = V(0, 4.8, -1) },
			Head = { parent = "Body", at = V(0, 8.7, 1.55) },
			Jaw = { parent = "Head", at = V(0, 8.35, 1.9) },
			Tail = { parent = "Body", at = V(0, 4.9, -2) },
			TailTip = { parent = "Tail", at = V(0, 4.45, -4.15) },
			ArmL = { parent = "Body", at = V(1.6, 6.4, 2.1) },
			ArmR = { parent = "Body", at = V(-1.6, 6.4, 2.1) },
			LegL = { at = V(1.95, 4.9, -0.7) },
			LegR = { at = V(-1.95, 4.9, -0.7) },
			ShinL = { parent = "LegL", at = V(2, 3.2, -0.5) },
			ShinR = { parent = "LegR", at = V(-2, 3.2, -0.5) },
		},
		order = { "Body", "Head", "Jaw", "Tail", "TailTip", "ArmL", "ArmR", "LegL", "LegR", "ShinL", "ShinR" },
		sounds = {
			Step = { "DinosaurStep", 0.8, 85, 2 },
			Spot = { "DinosaurScream", 1, 190, 2 },
			Breath = { "DinosaurBreath", 0.8, 46 }, -- only when it creeps up on somebody
			Sniff = { "DinosaurGrunt", 0.6, 90, 2 },
			Roar = { "DinosaurRoar", 1, 230, 2 },
			Snap = { "DinosaurSnap", 1, 110, 2 },
			Snort = { "DinosaurGrunt", 0.9, 110, 2 },
			Crash = { "DinosaurCrash", 1, 170 },
			Grumble = { "DinosaurGrunt", 0.6, 90, 2 },
			Munch = { "DinosaurMunch", 0.9, 90, 2 },
		},
		plain = {
			Body = { { size = V(3.6, 5, 4), at = V(0, 6, 0), color = "22346B" } },
			Head = { { size = V(2.4, 2, 4.6), at = V(0, 9.8, 3), color = "B5573E" }, { size = V(2.8, 0.9, 2.6), at = V(0, 11, 1.6), color = "22346B" } },
			Jaw = { { size = V(2, 0.6, 3.2), at = V(0, 8.4, 3.5), color = "9E211F" } },
			Tail = { { size = V(2, 2, 2.8), at = V(0, 4.6, -3.2), color = "B5573E" } },
			TailTip = { { size = V(1, 1, 3), at = V(0, 4.5, -5.8), color = "F5772A" } },
			ArmL = { { size = V(0.7, 0.7, 1.6), at = V(1.5, 6.4, 2.2), color = "B5573E" } },
			ArmR = { { size = V(0.7, 0.7, 1.6), at = V(-1.5, 6.4, 2.2), color = "B5573E" } },
			LegL = { { size = V(1.8, 3.2, 2.6), at = V(1.55, 4.1, -0.7), color = "B5573E" } },
			LegR = { { size = V(1.8, 3.2, 2.6), at = V(-1.55, 4.1, -0.7), color = "B5573E" } },
			ShinL = { { size = V(1.4, 3, 2.6), at = V(1.6, 1.5, -0.2), color = "B5573E" } },
			ShinR = { { size = V(1.4, 3, 2.6), at = V(-1.6, 1.5, -0.2), color = "B5573E" } },
		},
	},
}

for _, more in { require(script.Parent:WaitForChild("CrowdArt")) :: any, require(script.Parent:WaitForChild("PetArt")) :: any, require(script.Parent:WaitForChild("HugeBodies")) :: any } do
	for name, look in more do
		Art[name] = look
	end
end

-- A monster that is a much bigger animal: the same joints and poses, another colour and other voices. Stand-ins until they have models.
-- Its name has no modelled pieces, so it is always built from the plain ones.
local function huge(of: string, times: number, paint: { [string]: string }, sounds: { [string]: { any } }): any
	local from = Art[of]
	local joints, plain = {}, {}
	for name, joint in from.joints do
		joints[name] = { parent = joint.parent, at = joint.at * times }
	end
	for name, shapes in from.plain do
		plain[name] = {}
		for _, shape in shapes do
			table.insert(plain[name], { size = shape.size * times, at = shape.at * times, color = paint[shape.color] or shape.color })
		end
	end
	return { moves = "Cat", pace = from.pace / times, order = from.order, joints = joints, plain = plain, sounds = sounds }
end
Art.Tiger = huge("Cat", 1.6, { ["7B7499"] = "E8862A", ["373248"] = "2B2440" }, {
	Spot = { "CatHiss", 1, 150 }, Attack = { "CatYowl", 0.9, 130 }, Purr = { "CatPurr", 1, 90 }, Idle = { "CatMeow", 0.45, 110 }, Sniff = { "CatPurr", 0.5, 60 },
})
Art.Tiger.joints.Tail.at, Art.Tiger.joints.TailTip.at = V(0, 3.35, -2.7), V(0, 5.8, -4.8) -- where its own model bends
for name, shapes in { Body = { -0.9, 0.3 }, Tail = { -2.8 } } :: { [string]: { number } } do -- stripes
	for _, z in shapes do
		local high = if name == "Tail" then 3.9 else 2
		table.insert(Art.Tiger.plain[name], { size = (if name == "Tail" then V(0.98, 0.4, 0.98) else V(3.06, 2.66, 0.45)) * 1.6, at = V(0, high, z) * 1.6, color = "2B2440" })
	end
end
Art.Loafer = huge("Capybara", 1.35, {}, {
	Idle = { "RabbitSqueak", 0.7, 70 }, Sniff = { "PigOink", 0.6, 70 }, Munch = { "PigOink", 0.8, 80 }, Spot = { "RabbitSqueak", 0.5, 60 }, Attack = { "RabbitSqueak", 0.5, 60 },
})

-- Clones the pieces of one joint, or its stand-in, at full size. at: where each one goes in the shared space. For CreatureController and
-- everything else that shows part of an animal.
local folder: Folder?
local function pieces(kind: string, joint: string): { Shape }
	folder = folder or game:GetService("ReplicatedStorage"):FindFirstChild("CreaturePieces") :: Folder?
	local parts: { Shape } = {}
	local borrow, shift = Art[kind].borrow, Vector3.zero
	local from = kind
	if borrow and borrow.at[joint] then -- shared by many, modelled in one place and moved to where this one has it
		from, shift = borrow.from, Art[kind].joints[joint].at - borrow.at[joint]
	end
	for _, ready in if folder then folder:GetChildren() else {} do -- a joint can have glowing parts too
		if ready.Name == from .. (Art[kind].joints[joint].like or joint) then -- like: fourteen bees, one model
			table.insert(parts, { part = ready:Clone() :: BasePart, at = CFrame.new(ready:GetAttribute("Centre") :: Vector3 + shift) })
		end
	end
	if #parts == 0 then -- a stand-in when the modelled pieces are not in the place
		for _, shape in Art[kind].plain[joint] do
			local part = Instance.new("Part")
			part.Size, part.Color, part.Material = shape.size, Color3.fromHex(shape.color), Enum.Material.SmoothPlastic
			if shape.ball then
				part.Shape = Enum.PartType.Ball
			end
			table.insert(parts, { part = part :: BasePart, at = CFrame.new(shape.at + shift) })
		end
	end
	for _, item in parts do
		item.part.Anchored, item.part.CanCollide, item.part.CanTouch, item.part.CanQuery = true, false, false, false
	end
	return parts
end

-- Where every joint ends up when each one is bent like this.
local function solve(kind: string, bend: { [string]: CFrame }): { [string]: CFrame }
	local placed: { [string]: CFrame } = {}
	for _, joint in Art[kind].order do
		local info = Art[kind].joints[joint]
		local under = if info.parent then placed[info.parent] else CFrame.identity
		placed[joint] = under * CFrame.new(info.at) * (bend[joint] or CFrame.identity) * CFrame.new(-info.at)
	end
	return placed
end

return { Kinds = Art :: { [string]: Art }, pieces = pieces, solve = solve }
