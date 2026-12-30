--!strict
-- Joints, sounds and stand-in shapes of every creature. The pieces are MeshParts in ReplicatedStorage.CreaturePieces, all modelled
-- in one shared space: feet at 0, front towards +Z. Without them CreatureController builds the stand-in from plain parts.
-- The sound paths are local copies that only work in Studio on the computer that staged them, until uploads are approved.
local BASE = "rbxasset://textures/doubleg_run/"
local V = Vector3.new

export type Joint = { parent: string?, at: Vector3 }
export type Plain = { size: Vector3, at: Vector3, color: string }
export type Shape = { part: BasePart, at: CFrame }
export type Art = { joints: { [string]: Joint }, order: { string }, sounds: { [string]: { any } }, plain: { [string]: { Plain } }, pace: number, rig: string?, style: any, clear: number?, glow: string?, shy: boolean?, boxed: boolean?, heap: boolean?, lamp: { range: number, angle: number }?,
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
			Cluck = { BASE .. "ChickenCluck.mp3", 0.7, 90 },
			Startle = { BASE .. "ChickenStartle.mp3", 0.9, 110 },
			Squawk = { BASE .. "ChickenSquawk.mp3", 0.9, 150 },
			Peep = { BASE .. "ChickenCluck.mp3", 0.3, 45 },
			Pant = { BASE .. "ChickenPant.mp3", 0.8, 70 },
			Caught = { BASE .. "ChickenCaught.mp3", 1, 150 },
			Carried = { BASE .. "ChickenSquawk.mp3", 0.7, 150 },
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
			Meow = { BASE .. "CatMeow.mp3", 0.8, 90 },
			Purr = { BASE .. "CatPurr.mp3", 0.9, 60 },
			Hiss = { BASE .. "CatHiss.mp3", 0.9, 110 },
			Yowl = { BASE .. "CatYowl.mp3", 0.9, 150 },
			Peep = { BASE .. "CatMeow.mp3", 0.3, 45 },
			Pant = { BASE .. "CatPurr.mp3", 0.4, 60 },
			Caught = { BASE .. "CatCaught.mp3", 1, 150 },
			Carried = { BASE .. "CatCaught.mp3", 0.75, 150 },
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
			Step = { BASE .. "KaijuStep.mp3", 1, 420 },
			Roar = { BASE .. "KaijuRoar.mp3", 0.9, 600 },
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
			Step = { BASE .. "DinosaurStep.mp3", 0.8, 85, 2 },
			Spot = { BASE .. "DinosaurScream.mp3", 1, 190, 2 },
			Breath = { BASE .. "DinosaurBreath.mp3", 0.8, 46 }, -- only when it creeps up on somebody
			Sniff = { BASE .. "DinosaurGrunt.mp3", 0.6, 90, 2 },
			Roar = { BASE .. "DinosaurRoar.mp3", 1, 230, 2 },
			Snap = { BASE .. "DinosaurSnap.mp3", 1, 110, 2 },
			Snort = { BASE .. "DinosaurGrunt.mp3", 0.9, 110, 2 },
			Crash = { BASE .. "DinosaurCrash.mp3", 1, 170 },
			Grumble = { BASE .. "DinosaurGrunt.mp3", 0.6, 90, 2 },
			Munch = { BASE .. "DinosaurMunch.mp3", 0.9, 90, 2 },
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

for _, more in { require(script.Parent:WaitForChild("CrowdArt")) :: any, require(script.Parent:WaitForChild("PetArt")) :: any } do
	for name, look in more do
		Art[name] = look
	end
end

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
