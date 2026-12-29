--!strict
-- Joints, sounds and stand-in shapes of every creature. The pieces are MeshParts in ReplicatedStorage.CreaturePieces, all modelled
-- in one shared space: feet at 0, front towards +Z. Without them CreatureController builds the stand-in from plain parts.
-- The sound paths are local copies that only work in Studio on the computer that staged them, until uploads are approved.
local BASE = "rbxasset://textures/doubleg_run/"
local V = Vector3.new

export type Joint = { parent: string?, at: Vector3 }
export type Plain = { size: Vector3, at: Vector3, color: string }
export type Art = { joints: { [string]: Joint }, order: { string }, sounds: { [string]: { any } }, plain: { [string]: { Plain } }, pace: number }

local Art: { [string]: Art } = {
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
			Tattle = { BASE .. "ChickenSquawk.mp3", 1, 190 },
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
			Step = { BASE .. "DinosaurStep.mp3", 0.8, 85 },
			Spot = { BASE .. "DinosaurScream.mp3", 1, 190 },
			Breath = { BASE .. "DinosaurBreath.mp3", 0.8, 46 }, -- only when it creeps up on somebody
			Sniff = { BASE .. "DinosaurGrunt.mp3", 0.6, 90 },
			Roar = { BASE .. "DinosaurRoar.mp3", 1, 230 },
			Snap = { BASE .. "DinosaurSnap.mp3", 1, 110 },
			Snort = { BASE .. "DinosaurGrunt.mp3", 0.9, 110 },
			Crash = { BASE .. "DinosaurCrash.mp3", 1, 170 },
			Grumble = { BASE .. "DinosaurGrunt.mp3", 0.6, 90 },
			Munch = { BASE .. "DinosaurMunch.mp3", 0.9, 90 },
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

return Art
