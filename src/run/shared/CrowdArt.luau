--!strict
-- Joints, voices and stand-in shapes of every monster that Hunter plays. Figures on two legs share one skeleton. rig: which set of
-- movements in the client's Rigs brings it to life, style: what makes it move like itself. cast: what its arms do before an attack. Used through CreatureArt.
local BASE = "rbxasset://textures/doubleg_run/"
local V = Vector3.new

local PERSON = { -- the same numbers as in scripts/blender/creatures/people.py
	Body = { at = V(0, 2.3, 0) },
	Head = { parent = "Body", at = V(0, 4.1, 0) },
	Jaw = { parent = "Head", at = V(0, 4.6, -0.55) },
	ArmL = { parent = "Body", at = V(1.1, 3.75, 0) },
	ArmR = { parent = "Body", at = V(-1.1, 3.75, 0) },
	ForeL = { parent = "ArmL", at = V(1.3, 2.85, 0) },
	ForeR = { parent = "ArmR", at = V(-1.3, 2.85, 0) },
	LegL = { at = V(0.52, 2.25, 0) },
	LegR = { at = V(-0.52, 2.25, 0) },
	ShinL = { parent = "LegL", at = V(0.56, 1.22, 0) },
	ShinR = { parent = "LegR", at = V(-0.56, 1.22, 0) },
}
local LIMBS = { "Body", "Head", "Jaw", "ArmL", "ArmR", "ForeL", "ForeR", "LegL", "LegR", "ShinL", "ShinR" }

local function figure(skin: string, shirt: string, trousers: string): any
	local function box(x: number, y: number, w: number, h: number, d: number, color: string, z: number?)
		return { { size = V(w, h, d), at = V(x, y, z or 0), color = color } }
	end
	return {
		Body = box(0, 3.1, 1.9, 2, 1.2, shirt), Head = box(0, 5.3, 1.7, 1.3, 1.6, skin), Jaw = box(0, 4.4, 1.5, 0.4, 1.4, skin),
		ArmL = box(1.2, 3.3, 0.6, 1.1, 0.6, shirt), ArmR = box(-1.2, 3.3, 0.6, 1.1, 0.6, shirt), ForeL = box(1.33, 2.2, 0.5, 1.3, 0.5, skin), ForeR = box(-1.33, 2.2, 0.5, 1.3, 0.5, skin),
		LegL = box(0.52, 1.75, 0.7, 1.1, 0.7, trousers), LegR = box(-0.52, 1.75, 0.7, 1.1, 0.7, trousers), ShinL = box(0.56, 0.6, 0.6, 1.2, 1.1, trousers, 0.15), ShinR = box(-0.56, 0.6, 0.6, 1.2, 1.1, trousers, 0.15),
	}
end

local function voices(list: { [string]: { any } }): { [string]: { any } } -- file, volume, how far it carries
	for _, voice in list do
		voice[1] = `{BASE}{voice[1]}.mp3`
	end
	return list
end

local boxes = table.clone(PERSON) :: { [string]: any }
boxes.Box, boxes.Lid = { at = V(0, 0, 0) }, { at = V(0, 2.5, -1.5) }
local wrapped = figure("E6E3DB", "FFC933", "6D4FD6")
wrapped.Box, wrapped.Lid = { { size = V(3, 2.5, 3), at = V(0, 1.25, 0), color = "E03A30" } }, { { size = V(3.2, 0.4, 3.2), at = V(0, 2.6, 0), color = "FFC933" } }

local spider: any = { joints = { Body = { at = V(0, 2.4, 0.3) }, Jaw = { parent = "Body", at = V(0, 2.3, 2.1) }, Back = { parent = "Body", at = V(0, 2.5, -0.7) } }, order = { "Body", "Jaw", "Back" }, plain = {
	Body = { { size = V(2.4, 1.8, 3), at = V(0, 2.5, 0.8), color = "6D4FD6" } }, Jaw = { { size = V(1, 1, 0.5), at = V(0, 1.8, 2.3), color = "2B2440" } }, Back = { { size = V(3, 2.8, 3.6), at = V(0, 3.3, -2.2), color = "6D4FD6" } },
} }
for i, z in { 1.15, 0.6, 0, -0.55 } do
	for side, x in { L = 1, R = -1 } do
		local name = `Leg{side}{i}`
		spider.joints[name] = { parent = "Body", at = V(0.85 * x, 2.45, z) }
		spider.plain[name] = { { size = V(3, 0.4, 0.4), at = V(2.2 * x, 3.4, z * 1.8), color = "6D4FD6" }, { size = V(0.4, 3.6, 0.4), at = V(3.8 * x, 1.8, z * 2.4), color = "2B2440" } }
		table.insert(spider.order, name)
	end
end

return {
	Zombie = {
		rig = "Person", pace = 1.35, joints = PERSON, order = LIMBS, plain = figure("93A874", "E6E3DB", "22346B"),
		style = { warn = 0.65, arms = -1.42, bend = -0.12, hunch = 0.2, loll = 0.3, limp = 0.4, lunge = 1, stride = 0.5 },
		sounds = voices({ Idle = { "ZombieGroan", 0.7, 70 }, Sniff = { "ZombieGroan", 0.6, 60 }, Spot = { "ZombieSpot", 0.9, 110 }, Attack = { "ZombieGrab", 0.9, 70 }, Step = { "ZombieStep", 0.28, 36 } }),
	},
	Ghost = {
		rig = "Ghost", pace = 0.5, clear = 0.18, glow = "9FE8FF",
		joints = { Body = { at = V(0, 3.6, 0) }, Hem = { parent = "Body", at = V(0, 2.9, 0) }, ArmL = { parent = "Body", at = V(1.2, 5, 0) }, ArmR = { parent = "Body", at = V(-1.2, 5, 0) } },
		order = { "Body", "Hem", "ArmL", "ArmR" }, style = {},
		plain = { Body = { { size = V(2.6, 4.2, 2.4), at = V(0, 4.9, 0), color = "F4F9FF" } }, Hem = { { size = V(2.8, 2, 2.6), at = V(0, 1.9, -0.2), color = "F4F9FF" } }, ArmL = { { size = V(0.9, 1.6, 0.9), at = V(1.7, 4.1, 0.5), color = "F4F9FF" } }, ArmR = { { size = V(0.9, 1.6, 0.9), at = V(-1.7, 4.1, 0.5), color = "F4F9FF" } } },
		sounds = voices({ Idle = { "GhostMoan", 0.6, 80 }, Sniff = { "GhostMoan", 0.6, 80 }, Spot = { "GhostBoo", 0.9, 130 }, Attack = { "GhostWail", 0.9, 90 } }),
	},
	Statue = {
		rig = "Person", pace = 0.9, joints = PERSON, order = LIMBS, plain = figure("8B93A3", "8B93A3", "5C6474"), shy = true,
		style = { warn = 0.4, arms = -0.3, bend = -0.4, hunch = 0.1, loll = 0, limp = 0, lunge = 1, stride = 0.8 },
		sounds = voices({ Step = { "StatueScrape", 0.75, 95 }, Attack = { "StatueScrape", 1, 95 } }),
	},
	Clown = {
		rig = "Person", pace = 0.95, joints = boxes, order = { "Body", "Head", "Jaw", "ArmL", "ArmR", "ForeL", "ForeR", "LegL", "LegR", "ShinL", "ShinR", "Box", "Lid" }, plain = wrapped, boxed = true,
		style = { warn = 0.42, arms = -0.5, bend = -1.2, hunch = -0.08, loll = 0.16, limp = 0, lunge = 1, stride = 0.85, bounce = 0.5, grin = 0.3 },
		sounds = voices({ Jingle = { "ClownJingle", 0.8, 75 }, Spot = { "ClownPop", 1, 150 }, Attack = { "ClownHonk", 1, 110 }, Giggle = { "ClownGiggle", 0.9, 110 }, Step = { "ClownStep", 0.45, 60 } }),
	},
	Spider = {
		rig = "Spider", pace = 1.1, joints = spider.joints, order = spider.order, plain = spider.plain, style = {},
		sounds = voices({ Step = { "SpiderStep", 0.4, 60 }, Spot = { "SpiderHiss", 1, 130 }, Attack = { "SpiderHiss", 0.8, 100 }, Land = { "SpiderLand", 0.9, 90 }, Idle = { "SpiderStep", 0.4, 60 } }),
	},
	Shark = {
		rig = "Shark", pace = 0.42, clear = 0, style = {},
		joints = {
			Body = { at = V(0, 2.4, 0) }, Jaw = { parent = "Body", at = V(0, 1.95, 2) }, Hat = { parent = "Body", at = V(0, 3.7, 2.2) }, Tail = { parent = "Body", at = V(0, 2.5, -1.35) }, TailTip = { parent = "Tail", at = V(0, 2.8, -3.8) },
			FinL = { parent = "Body", at = V(1.35, 1.6, 0.2) }, FinR = { parent = "Body", at = V(-1.35, 1.6, 0.2) },
		},
		order = { "Body", "Jaw", "Hat", "Tail", "TailTip", "FinL", "FinR" },
		plain = { Body = { { size = V(3, 3, 6), at = V(0, 2.5, 1.4), color = "1F4E79" }, { size = V(0.3, 2.4, 2), at = V(0, 5, -0.7), color = "1F4E79" } }, Jaw = { { size = V(2, 0.6, 2), at = V(0, 1.6, 3), color = "F1ECE0" } }, Hat = { { size = V(1.6, 1, 1.8), at = V(0, 4.2, 2.7), color = "2B2440" } }, Tail = { { size = V(1.6, 1.6, 2.6), at = V(0, 2.6, -2.6), color = "1F4E79" } }, TailTip = { { size = V(0.3, 3.8, 1.4), at = V(0, 3.2, -4.7), color = "1F4E79" } }, FinL = { { size = V(2, 0.3, 1.4), at = V(2.3, 1.2, -0.2), color = "1F4E79" } }, FinR = { { size = V(2, 0.3, 1.4), at = V(-2.3, 1.2, -0.2), color = "1F4E79" } } },
		sounds = voices({ Step = { "SharkSwim", 0.6, 75 }, Spot = { "SharkSpot", 0.9, 140 }, Attack = { "SharkRumble", 1, 110 }, Land = { "SharkBurst", 1, 200 } }),
	},
	Robot = {
		rig = "Robot", pace = 0.8, style = {}, lamp = { range = 60, angle = 64 },
		joints = { Base = { at = V(0, 0, 0) }, Body = { at = V(0, 1.6, 0) }, Head = { parent = "Body", at = V(0, 4.4, 0) }, ArmL = { parent = "Body", at = V(1.5, 3.6, 0) }, ArmR = { parent = "Body", at = V(-1.5, 3.6, 0) } },
		order = { "Base", "Body", "Head", "ArmL", "ArmR" },
		plain = { Base = { { size = V(2.8, 1.4, 2.6), at = V(0, 0.7, 0), color = "2A313B" } }, Body = { { size = V(2.7, 2.7, 2.7), at = V(0, 2.95, 0), color = "17A398" } }, Head = { { size = V(2, 1.5, 2), at = V(0, 5.2, 0), color = "E6E3DB" }, { size = V(0.8, 0.8, 0.3), at = V(0, 5.1, 1.1), color = "FFC933" } }, ArmL = { { size = V(0.6, 0.6, 2.2), at = V(1.8, 2.7, 1.1), color = "FFC933" } }, ArmR = { { size = V(0.8, 1, 1), at = V(-1.8, 2.6, 1), color = "A66B3D" } } },
		sounds = voices({ Step = { "RobotRoll", 0.35, 60 }, Idle = { "RobotBeep", 0.6, 80 }, Sniff = { "RobotBeep", 0.7, 90 }, Scan = { "RobotScan", 0.9, 110 }, Spot = { "RobotAlarm", 0.9, 180 }, Attack = { "RobotCharge", 0.9, 120 } }),
	},
	Slime = {
		rig = "Slime", pace = 0.62, style = {}, clear = 0,
		joints = { Body = { at = V(0, 0, 0) }, Face = { parent = "Body", at = V(0, 2.3, 1.8) }, Bits = { parent = "Body", at = V(0, 2, 0) } },
		order = { "Body", "Face", "Bits" },
		plain = { Body = { { size = V(5, 4, 5), at = V(0, 2, 0), color = "5FDB4E" } }, Face = { { size = V(2.2, 1, 0.4), at = V(0, 2.6, 2.6), color = "12161D" } }, Bits = {} },
		sounds = voices({ Step = { "SlimeSquish", 0.5, 65 }, Spot = { "SlimeBlorp", 0.9, 110 }, Attack = { "SlimeBlorp", 0.8, 90 }, Land = { "SlimeSplat", 1, 130 }, Split = { "SlimeBlorp", 0.8, 100 }, Idle = { "SlimeSquish", 0.4, 50 } }),
	},
	Skeleton = {
		rig = "Person", pace = 1.3, joints = PERSON, order = LIMBS, plain = figure("F0E4CB", "F0E4CB", "F0E4CB"), heap = true,
		style = { warn = 0.7, arms = -0.9, bend = -0.6, hunch = 0.08, loll = 0.22, limp = 0.12, lunge = 1, stride = 0.75, cast = "Throw" },
		sounds = voices({ Idle = { "SkeletonRattle", 0.5, 60 }, Step = { "SkeletonRattle", 0.16, 36 }, Spot = { "SkeletonSpot", 0.9, 110 }, Attack = { "BoneThrow", 0.9, 110 }, Fall = { "SkeletonRattle", 0.9, 80 }, Sniff = { "SkeletonRattle", 0.5, 60 } }),
	},
	Vampire = {
		rig = "Person", pace = 1.1, joints = PERSON, order = LIMBS, plain = figure("AE98F0", "262B45", "12161D"),
		style = { warn = 0.8, arms = -0.25, bend = -0.9, hunch = 0.02, loll = 0.04, limp = 0, lunge = 1, stride = 0.6, cast = "Cape", grin = 0.15 },
		sounds = voices({ Spot = { "VampireHiss", 0.9, 120 }, Attack = { "VampireHiss", 0.8, 100 }, Land = { "BatsSwarm", 1, 150 }, Fed = { "VampireHiss", 0.9, 110 }, Idle = { "VampireHiss", 0.35, 55 } }),
	},
	Alien = {
		rig = "Person", pace = 1.35, joints = PERSON, order = LIMBS, plain = figure("17A398", "D3D8DC", "A9B1B8"),
		style = { warn = 2.1, arms = -0.7, bend = -0.7, hunch = 0, loll = 0.12, limp = 0, lunge = 1, stride = 0.7, cast = "Point", bounce = 0.35 },
		sounds = voices({ Spot = { "AlienChatter", 0.9, 120 }, Attack = { "SaucerHum", 1, 150 }, Idle = { "AlienChatter", 0.5, 70 }, Sniff = { "AlienChatter", 0.6, 80 } }),
	},
	Werewolf = {
		rig = "Person", pace = 0.8, joints = PERSON, order = LIMBS, plain = figure("6A4732", "E9E2CF", "22346B"),
		style = { warn = 0.5, arms = -0.6, bend = -0.5, hunch = 0.24, loll = 0.06, limp = 0, lunge = 1, stride = 0.8, cast = "Claws", howl = 1, quad = 1 },
		sounds = voices({ Spot = { "WolfHowl", 1, 260 }, Attack = { "WolfClaws", 1, 110 }, Sniff = { "WolfSniff", 0.8, 75 }, Idle = { "WolfSniff", 0.5, 60 } }),
	},
	Mummy = {
		rig = "Person", pace = 1.35, joints = PERSON, order = LIMBS, plain = figure("F0E4CB", "E9E2CF", "F0E4CB"),
		style = { warn = 0.85, arms = -1.35, bend = -0.1, hunch = 0.06, loll = 0.2, limp = 0.3, lunge = 1, stride = 0.45, cast = "Pull" },
		sounds = voices({ Idle = { "MummyGroan", 0.6, 75 }, Spot = { "MummyGroan", 1, 110 }, Attack = { "MummyWrap", 1, 110 }, Sniff = { "MummyGroan", 0.5, 60 }, Step = { "ZombieStep", 0.24, 36 } }),
	},
	Witch = {
		rig = "Person", pace = 1.35, joints = PERSON, order = LIMBS, plain = figure("58A852", "2B2440", "F5772A"),
		style = { warn = 1.05, arms = -0.7, bend = -1.1, hunch = 0.2, loll = 0.12, limp = 0, lunge = 1, stride = 0.6, cast = "Throw", grin = 0.1 },
		sounds = voices({ Spot = { "WitchCackle", 1, 140 }, Attack = { "WitchCackle", 0.6, 100 }, Idle = { "WitchCackle", 0.35, 60 } }),
	},
	Pirate = {
		rig = "Person", pace = 1.2, joints = PERSON, order = LIMBS, plain = figure("E3A982", "22346B", "6E442A"),
		style = { warn = 1.05, arms = -0.3, bend = -0.4, hunch = 0.02, loll = 0.16, limp = 0.55, lunge = 1, stride = 0.6, cast = "Command" },
		sounds = voices({ Spot = { "PirateArr", 1, 140 }, Attack = { "CannonFire", 1, 190 }, Loot = { "ChestLoot", 0.9, 90 }, Idle = { "PirateArr", 0.4, 65 }, Sniff = { "PirateArr", 0.4, 60 } }),
	},
	Ninja = {
		rig = "Person", pace = 0.95, joints = PERSON, order = LIMBS, plain = figure("22346B", "22346B", "262B45"),
		style = { warn = 0.65, arms = 0.75, bend = -0.15, hunch = 0.3, loll = 0, limp = 0, lunge = 1, stride = 0.95, cast = "Throw", low = 0.35 },
		sounds = voices({ Smoke = { "NinjaSmoke", 1, 110 }, Land = { "NinjaHiya", 1, 120 } }),
	},
} :: { [string]: any }
