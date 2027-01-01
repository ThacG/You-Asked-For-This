--!strict
-- Joints, voices and stand-in shapes of every monster that Hunter plays. Figures on two legs share one skeleton. rig: which set of
-- movements in the client's Rigs brings it to life, style: what makes it move like itself. cast: what its arms do before an attack. Used through CreatureArt.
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
local COOKIE = table.clone(PERSON) :: any -- its elbows and knees sit further out, and it can lie there in pieces
COOKIE.ForeL, COOKIE.ForeR = { parent = "ArmL", at = V(1.96, 3.23, 0) }, { parent = "ArmR", at = V(-1.96, 3.23, 0) }
COOKIE.ShinL, COOKIE.ShinR = { parent = "LegL", at = V(0.94, 1.19, 0) }, { parent = "LegR", at = V(-0.94, 1.19, 0) }
COOKIE.Pieces = { at = V(0, 0, 0) }
local LIMBS = { "Body", "Head", "Jaw", "ArmL", "ArmR", "ForeL", "ForeR", "LegL", "LegR", "ShinL", "ShinR" }
local CRUMBS = table.clone(LIMBS)
table.insert(CRUMBS, "Pieces")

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
local function crumbs(plain: any): any -- without the models it only falls into its own limbs
	plain.Pieces = {}
	return plain
end

local function one(x: number, y: number, z: number, w: number, h: number, d: number, color: string)
	return { size = V(w, h, d), at = V(x, y, z), color = color }
end
local croissant: any = { -- short arms and shins without a second joint. The same numbers as in scripts/blender/creatures/crowd.py
	order = { "Body", "Head", "Jaw", "ArmL", "ArmR", "LegL", "LegR", "ShinL", "ShinR" },
	joints = {
		Body = { at = V(0, 1.9, 0) }, Head = { parent = "Body", at = V(0, 4.6, 0.1) }, Jaw = { parent = "Head", at = V(0, 5.2, 0.5) },
		ArmL = { parent = "Body", at = V(1.2, 3.6, 0) }, ArmR = { parent = "Body", at = V(-1.2, 3.6, 0) },
		LegL = { at = V(0.65, 1.7, 0) }, LegR = { at = V(-0.65, 1.7, 0) }, ShinL = { parent = "LegL", at = V(0.65, 0.95, 0) }, ShinR = { parent = "LegR", at = V(-0.65, 0.95, 0) },
	},
	plain = {
		Body = { one(0, 2.2, 0, 2.2, 0.9, 1.5, "D98A3A"), one(0, 3.1, 0, 2.7, 0.9, 1.8, "E9A94F"), one(0, 4, 0, 2.3, 0.9, 1.6, "D98A3A") },
		Head = { one(0, 5.4, 0, 1.7, 1.5, 1.5, "E9A94F"), one(0, 6.35, 0, 1.3, 0.4, 1.3, "F4EFE4") }, Jaw = { one(0, 5.05, 0.95, 0.9, 0.3, 0.7, "F5772A") },
		ArmL = { one(1.7, 3.4, 0, 1.2, 0.7, 0.7, "C9772C") }, ArmR = { one(-1.7, 3.4, 0, 1.2, 0.7, 0.7, "C9772C") },
		LegL = { one(0.65, 1.4, 0, 0.35, 0.9, 0.35, "F5772A") }, LegR = { one(-0.65, 1.4, 0, 0.35, 0.9, 0.35, "F5772A") },
		ShinL = { one(0.65, 0.45, 0.35, 1.1, 0.9, 2.2, "5FE0B7") }, ShinR = { one(-0.65, 0.45, 0.35, 1.1, 0.9, 2.2, "5FE0B7") },
	},
}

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

local function block(x: number, y: number, z: number, w: number, h: number, d: number, color: string): any
	return { { size = V(w, h, d), at = V(x, y, z), color = color } }
end
local dragon: any = {
	joints = {
		Body = { at = V(0, 3.6, 0) }, Neck = { parent = "Body", at = V(0, 4.4, 1.9) }, Head = { parent = "Neck", at = V(0, 7.0, 3.1) }, Jaw = { parent = "Head", at = V(0, 6.9, 3.4) },
		Tail = { parent = "Body", at = V(0, 3.55, -2.1) }, TailTip = { parent = "Tail", at = V(0, 2.2, -4.9) },
		WingL = { parent = "Body", at = V(0.8, 4.9, 0.4) }, WingR = { parent = "Body", at = V(-0.8, 4.9, 0.4) }, TipL = { parent = "WingL", at = V(2.9, 6.6, 0.2) }, TipR = { parent = "WingR", at = V(-2.9, 6.6, 0.2) },
		LegFL = { parent = "Body", at = V(1.15, 3.3, 1.35) }, LegFR = { parent = "Body", at = V(-1.15, 3.3, 1.35) }, LegBL = { parent = "Body", at = V(1.2, 3.4, -1.45) }, LegBR = { parent = "Body", at = V(-1.2, 3.4, -1.45) },
	},
	order = { "Body", "Neck", "Head", "Jaw", "Tail", "TailTip", "WingL", "WingR", "TipL", "TipR", "LegFL", "LegFR", "LegBL", "LegBR" },
	plain = {
		Body = block(0, 3.6, 0, 2.8, 2.8, 5, "1F6B3F"), Neck = block(0, 5.6, 2.4, 1.3, 3, 1.4, "1F6B3F"), Head = block(0, 7.6, 4, 1.8, 1.4, 2.6, "1F6B3F"), Jaw = block(0, 6.7, 4.3, 1.3, 0.4, 2, "1F6B3F"), Tail = block(0, 2.9, -3.5, 1.4, 1.4, 3, "1F6B3F"), TailTip = block(0, 1.9, -6.2, 0.7, 0.7, 2.8, "FFC933"),
		WingL = block(2, 5.4, 0.2, 2.4, 1.8, 0.2, "F5772A"), WingR = block(-2, 5.4, 0.2, 2.4, 1.8, 0.2, "F5772A"), TipL = block(4, 5.9, 0.1, 2, 1.6, 0.2, "F5772A"), TipR = block(-4, 5.9, 0.1, 2, 1.6, 0.2, "F5772A"),
		LegFL = block(1.4, 1.7, 1.4, 1.1, 3.4, 1.2, "1F6B3F"), LegFR = block(-1.4, 1.7, 1.4, 1.1, 3.4, 1.2, "1F6B3F"), LegBL = block(1.4, 1.7, -1.5, 1.1, 3.4, 1.2, "1F6B3F"), LegBR = block(-1.4, 1.7, -1.5, 1.1, 3.4, 1.2, "1F6B3F"),
	},
}
local snake: any = {
	joints = { Neck = { at = V(0, 0.9, 0) }, Head = { parent = "Neck", at = V(0, 4.5, 0.5) }, Jaw = { parent = "Head", at = V(0, 4.5, 0.2) }, Bulge = { at = V(0, 0, 0) } }, order = { "Neck", "Head", "Jaw", "Bulge" },
	plain = { Neck = block(0, 2.6, 0.3, 1.8, 3.8, 1, "17A398"), Head = block(0, 5, 0.9, 1.7, 1, 2.2, "17A398"), Jaw = block(0, 4.3, 0.9, 1.4, 0.3, 1.8, "17A398"), Bulge = block(0, 1.2, 0, 2.6, 2.4, 2.6, "17A398") },
}
for i = 1, 10 do
	local name = `Coil{i}`
	snake.joints[name] = { at = V(0, 0, 0) }
	snake.plain[name] = block(0, 0.7, 0, 1.6 - i * 0.12, 1.4 - i * 0.1, 1.8, "17A398")
	table.insert(snake.order, name)
end
local bees: any = { joints = { Queen = { at = V(0, 0, 0) } }, order = { "Queen" }, plain = { Queen = block(0, 0, 0, 1, 1, 1.5, "FFC933") } }
for i = 2, 14 do
	local name = `Bee{i}`
	bees.joints[name] = { at = V(0, 0, 0), like = "One" }
	bees.plain[name] = block(0, 0, 0, 0.9, 0.9, 1.3, "FFC933")
	table.insert(bees.order, name)
end

return {
	Dragon = {
		rig = "Dragon", pace = 0.5, joints = dragon.joints, order = dragon.order, plain = dragon.plain, style = { warn = 1.15 }, heavy = 0.5,
		sounds = { Step = { "DinosaurStep", 0.45, 75 }, Spot = { "DragonRoar", 1, 220 }, Attack = { "DinosaurBreath", 1, 120 }, Idle = { "DinosaurGrunt", 0.5, 80 }, Sniff = { "DinosaurGrunt", 0.6, 90 } }, -- file, volume, how far it carries
	},
	Bear = {
		rig = "Person", pace = 0.85, joints = PERSON, order = LIMBS, plain = figure("7A4B2A", "7A4B2A", "6A4732"), heavy = 0.3,
		style = { warn = 0.85, arms = -0.7, bend = -0.4, hunch = 0.18, loll = 0.1, limp = 0, lunge = 1, stride = 0.7, cast = "Slam", quad = 1 },
		sounds = { Step = { "DinosaurStep", 0.25, 50 }, Spot = { "BearRoar", 1, 190 }, Attack = { "BearRoar", 0.7, 130 }, Munch = { "DinosaurMunch", 1, 110 }, Sniff = { "WolfSniff", 0.9, 80 }, Idle = { "DinosaurGrunt", 0.5, 70 } },
	},
	Gorilla = {
		rig = "Person", pace = 0.9, joints = PERSON, order = LIMBS, plain = figure("2A313B", "F5772A", "2A313B"), heavy = 0.25,
		style = { warn = 1.1, arms = -0.5, bend = -0.3, hunch = 0.3, loll = 0.08, limp = 0, lunge = 1, stride = 0.7, cast = "Heave", quad = 1, drum = 1 },
		sounds = { Step = { "DinosaurStep", 0.22, 45 }, Spot = { "GorillaRoar", 1, 190 }, Attack = { "BoneThrow", 0.9, 120 }, Idle = { "MonkeyChatter", 0.5, 70 }, Sniff = { "MonkeyChatter", 0.5, 70 } },
	},
	Snake = {
		rig = "Snake", pace = 0.5, joints = snake.joints, order = snake.order, plain = snake.plain, style = { warn = 0.7 },
		sounds = { Spot = { "SnakeHiss", 1, 150 }, Attack = { "SnakeHiss", 0.8, 110 }, Idle = { "SnakeHiss", 0.35, 60 }, Sniff = { "SnakeHiss", 0.5, 70 } },
	},
	Bees = {
		rig = "Bees", pace = 0.5, joints = bees.joints, order = bees.order, plain = bees.plain, style = { warn = 0.6 }, glow = "FFD23F",
		sounds = { Hum = { "BeesBuzz", 0.6, 75 }, Spot = { "BeesAngry", 1, 140 }, Attack = { "BeesAngry", 0.9, 110 } },
	},
	Wizard = {
		rig = "Person", pace = 1.3, joints = PERSON, order = LIMBS, plain = figure("E3A982", "22346B", "22346B"),
		style = { warn = 0.9, arms = -0.7, bend = -0.8, hunch = 0.16, loll = 0.14, limp = 0.15, lunge = 1, stride = 0.5, cast = "Conjure" },
		sounds = { Spot = { "WizardMumble", 1, 130 }, Attack = { "WizardMumble", 0.7, 100 }, Idle = { "WizardMumble", 0.4, 60 }, Own = { "ThingScream", 1, 130 }, Sniff = { "WizardMumble", 0.5, 65 } },
	},
	Devil = {
		rig = "Person", pace = 1.1, joints = PERSON, order = LIMBS, plain = figure("E03A30", "12161D", "12161D"),
		style = { warn = 0.75, arms = -0.4, bend = -0.9, hunch = 0.04, loll = 0.08, limp = 0, lunge = 1, stride = 0.65, cast = "Summon", grin = 0.2 },
		sounds = { Spot = { "DevilLaugh", 1, 160 }, Attack = { "DevilLaugh", 0.7, 120 }, Idle = { "DevilLaugh", 0.35, 60 }, Step = { "ClownStep", 0.12, 30 } },
	},
	Brainrot = { -- half croissant, half trainer, all nonsense. What its song does is in the client's Songs.
		rig = "Person", pace = 1.1, joints = croissant.joints, order = croissant.order, plain = croissant.plain, heavy = 0.12,
		style = { warn = 1.8, arms = -1.2, bend = 0, hunch = 0.02, loll = 0.2, limp = 0, lunge = 1, stride = 0.75, bounce = 0.5, cast = "Chorus", grin = 0.25 },
		sounds = { Spot = { "MonkeyChatter", 0.8, 120 }, Idle = { "MonkeyChatter", 0.35, 60 }, Beat = { "DinosaurStep", 0.6, 90 }, Step = { "SlimeSquish", 0.14, 34 } },
	},
	Goose = { -- far too big, and it knows. The same numbers as in scripts/blender/creatures/crowd2.py
		rig = "Goose", pace = 0.85, heavy = 0.12, beak = V(0, 8.15, 2.35),
		order = { "Body", "NeckA", "NeckB", "Head", "Beak", "WingL", "WingR", "LegL", "LegR", "FootL", "FootR" },
		joints = {
			Body = { at = V(0, 2.9, -0.2) }, NeckA = { parent = "Body", at = V(0, 5.5, 0.8) }, NeckB = { parent = "NeckA", at = V(0, 6.95, 0.72) },
			Head = { parent = "NeckB", at = V(0, 8.1, 0.66) }, Beak = { parent = "Head", at = V(0, 8.42, 1) },
			WingL = { parent = "Body", at = V(1.55, 4.8, 1) }, WingR = { parent = "Body", at = V(-1.55, 4.8, 1) },
			LegL = { at = V(1.25, 2.15, -0.1) }, LegR = { at = V(-1.25, 2.15, -0.1) },
			FootL = { parent = "LegL", at = V(1.32, 0.62, -0.1) }, FootR = { parent = "LegR", at = V(-1.32, 0.62, -0.1) },
		},
		plain = {
			Body = { one(0, 4, -0.4, 3.4, 3, 5, "F1ECE0") }, NeckA = { one(0, 6.2, 0.8, 1.5, 1.6, 1.5, "F1ECE0") }, NeckB = { one(0, 7.5, 0.7, 1.3, 1.4, 1.3, "F1ECE0") },
			Head = { one(0, 8.6, 0.9, 1.6, 1.4, 1.8, "F1ECE0") }, Beak = { one(0, 8.3, 2, 0.9, 0.5, 1.2, "F5772A") },
			WingL = { one(1.9, 4, -0.6, 0.4, 2.2, 3.6, "E6E3DB") }, WingR = { one(-1.9, 4, -0.6, 0.4, 2.2, 3.6, "E6E3DB") },
			LegL = { one(1.28, 1.4, -0.1, 0.5, 1.5, 0.5, "F5772A") }, LegR = { one(-1.28, 1.4, -0.1, 0.5, 1.5, 0.5, "F5772A") },
			FootL = { one(1.32, 0.2, 0.4, 1.3, 0.4, 1.8, "F5772A") }, FootR = { one(-1.32, 0.2, 0.4, 1.3, 0.4, 1.8, "F5772A") },
		},
		style = { warn = 0.55 },
		sounds = {
			Honk = { "GooseHonk", 0.9, 130, 2 }, Spot = { "GooseHonk", 1, 150, 2 }, Attack = { "GooseHiss", 0.9, 90 }, Hiss = { "GooseHiss", 0.6, 80 }, Idle = { "GooseHonk", 0.3, 60, 2 },
			Sniff = { "GooseHiss", 0.35, 50 }, Step = { "SlimeSquish", 0.12, 34 },
		},
	},
	Crow = { -- three of them belong to the scarecrow
		pace = 1, sounds = {}, order = { "Body", "WingL", "WingR" },
		joints = { Body = { at = V(0, 0.29, 0) }, WingL = { parent = "Body", at = V(0.13, 0.29, 0) }, WingR = { parent = "Body", at = V(-0.13, 0.29, 0) } },
		plain = {
			Body = { { size = V(0.45, 0.4, 0.9), at = V(0, 0.29, 0), color = "1C1D26" }, { size = V(0.16, 0.16, 0.3), at = V(0, 0.32, 0.55), color = "F5A62A" } },
			WingL = { { size = V(0.8, 0.08, 0.4), at = V(0.52, 0.3, 0), color = "1C1D26" } }, WingR = { { size = V(0.8, 0.08, 0.4), at = V(-0.52, 0.3, 0), color = "1C1D26" } },
		},
	},
	Teacher = {
		rig = "Person", pace = 1.1, joints = PERSON, order = LIMBS, plain = figure("E3A982", "6D4FD6", "2A313B"),
		style = { warn = 0.7, arms = -0.2, bend = -0.4, hunch = 0.04, loll = 0.04, limp = 0, lunge = 1, stride = 0.6, cast = "Point" },
		sounds = { Spot = { "WizardMumble", 0.7, 90 }, Attack = { "TeacherWhistle", 0.8, 130 }, Idle = { "WizardMumble", 0.25, 50 }, Step = { "ClownStep", 0.14, 34 } },
	},
	Scarecrow = { -- The crows are drawn by CreatureController.
		rig = "Person", pace = 0.9, joints = PERSON, order = LIMBS, plain = figure("C8A15A", "7A4B2A", "22346B"),
		style = { warn = 0.6, arms = -1.3, bend = -0.2, hunch = 0.05, loll = 0.35, limp = 0.3, lunge = 1, stride = 0.6 },
		sounds = { Caw = { "GooseHonk", 0.8, 120, 2 }, Spot = { "GooseHonk", 0.6, 110, 2 }, Attack = { "BoneThrow", 0.7, 90 }, Step = { "ZombieStep", 0.2, 34 } },
	},
	Gingerbread = { -- The line it draws and its crumbs are drawn by CreatureController.
		rig = "Person", pace = 1.2, joints = COOKIE, order = CRUMBS, plain = crumbs(figure("C07A3A", "B86E30", "C07A3A")),
		style = { warn = 1.2, arms = -0.4, bend = -0.2, hunch = 0.15, loll = 0.05, limp = 0, lunge = 1, stride = 0.8 },
		sounds = { Attack = { "ClownHonk", 0.8, 130 }, Crumble = { "SmashWood", 0.6, 100 }, Whole = { "SlimeSquish", 0.5, 60 }, Step = { "ZombieStep", 0.25, 45 }, Idle = { "WizardMumble", 0.2, 45 } },
	},
	Gnome = { -- Knee high, and silent until it is seen.
		rig = "Person", pace = 0.9, order = { "Body", "Head", "LegL", "LegR" },
		joints = { Body = { at = V(0, 0.6, 0) }, Head = { parent = "Body", at = V(0, 1.5, 0) }, LegL = { at = V(0.25, 0.6, 0) }, LegR = { at = V(-0.25, 0.6, 0) } },
		plain = {
			Body = { one(0, 1.05, 0, 1, 0.9, 0.7, "3D7BD9"), one(0, 1.25, 0.4, 0.8, 0.6, 0.2, "F4F9FF") },
			Head = { one(0, 1.85, 0, 0.8, 0.7, 0.7, "E3A982"), one(0, 2.35, 0, 0.9, 0.3, 0.9, "E03A30"), one(0, 2.65, 0, 0.5, 0.35, 0.5, "E03A30") },
			LegL = { one(0.25, 0.3, 0.05, 0.3, 0.6, 0.5, "2A313B") }, LegR = { one(-0.25, 0.3, 0.05, 0.3, 0.6, 0.5, "2A313B") },
		},
		style = { warn = 0.6, arms = 0, bend = 0, hunch = 0.1, loll = 0, limp = 0, lunge = 0.6, stride = 0.4 },
		sounds = { Giggle = { "DoubleGiggle", 0.7, 70 }, Rustle = { "SlimeSquish", 0.25, 30 } },
	},
	Tornado = { -- A removal man made of wind. StormController moves him. Suck, HandL and Arm are not in the order: they belong to another mood than his picture.
		rig = "Person", pace = 1, order = { "Low", "Waist", "Chest", "Head", "Shout", "EyeL", "EyeR", "PupilL", "PupilR", "Lids", "BrowL", "BrowR", "Nose", "Moustache", "HandR", "Fist", "Cone", "Belt" },
		joints = {
			Low = { at = V(0, 0, 0) }, Waist = { at = V(0, 2.4, 0) }, Chest = { at = V(0, 4, 0) }, Belt = { at = V(0, 3.17, 0) },
			Head = { at = V(0, 6.4, 0) }, Shout = { parent = "Head", at = V(0, 7.2, -1) }, Suck = { parent = "Head", at = V(0, 6.5, 0) }, Lids = { parent = "Head", at = V(0, 9.2, 2.78) },
			EyeL = { parent = "Head", at = V(1.2, 9.2, 2.78) }, EyeR = { parent = "Head", at = V(-1.2, 9.2, 2.78) }, PupilL = { parent = "Head", at = V(1.2, 9.2, 2.78) }, PupilR = { parent = "Head", at = V(-1.2, 9.2, 2.78) },
			BrowL = { parent = "Head", at = V(0.5, 9.58, 3.5) }, BrowR = { parent = "Head", at = V(-0.5, 9.58, 3.5) }, Nose = { parent = "Head", at = V(0.06, 8.42, 3.4) }, Moustache = { parent = "Head", at = V(0, 7.9, 3.4) },
			Cone = { parent = "Head", at = V(0.5, 10.98, 0.75) }, HandL = { at = V(4.75, 5.6, 0.35) }, HandR = { at = V(-4.75, 5.6, 0.35) }, Fist = { at = V(5.55, 6.2, 0.1) }, Arm = { at = V(0, 0, 0) },
		},
		plain = {
			Low = { one(0, 1.3, 0, 2.2, 2.6, 2.2, "C6AC92") }, Waist = { one(0, 3.4, 0, 4.2, 2, 4.2, "C6AC92") }, Chest = { one(0, 5.2, 0, 5.2, 2.4, 5.2, "A08872") }, Belt = { one(0, 3.17, 0, 5, 0.9, 5, "E03A30") },
			Head = { { size = V(7.2, 5, 6.2), at = V(0, 8.75, 0), color = "8D837D", ball = true } }, Shout = { one(0, 6.7, 1.6, 4, 2.6, 3.4, "C6AC92"), one(0, 6.7, 3.4, 3, 1.9, 0.3, "4E3322") }, Suck = { one(0, 6.6, 1.4, 6, 3, 4, "C6AC92"), one(0, 6.2, 3.6, 1.3, 1.2, 0.6, "4E3322") },
			EyeL = { one(1.2, 9.2, 3, 1.9, 1.8, 0.6, "FFE169") }, EyeR = { one(-1.2, 9.2, 3, 1.9, 1.8, 0.6, "FFE169") }, PupilL = { one(1, 9, 3.4, 0.4, 0.5, 0.1, "12161D") }, PupilR = { one(-1, 9, 3.4, 0.4, 0.5, 0.1, "12161D") }, Lids = { one(0, 9.9, 2.9, 3.6, 0.2, 0.9, "6C625D") },
			BrowL = { one(1.7, 10.4, 3.1, 2.4, 0.7, 0.8, "2A313B") }, BrowR = { one(-1.7, 10.4, 3.1, 2.4, 0.7, 0.8, "2A313B") }, Nose = { one(0, 8.42, 3.9, 2.1, 1.5, 1.4, "B27745") }, Moustache = { one(0, 7.5, 3.4, 8, 1, 0.9, "F0DEC6") },
			HandL = { one(5.6, 5.7, 0.6, 2.6, 2.6, 1.4, "D2C0AB") }, HandR = { one(-5.6, 5.7, 0.6, 2.6, 2.6, 1.4, "D2C0AB") }, Fist = { one(6, 7.4, 0.6, 2.4, 2.8, 2, "D2C0AB") }, Arm = { one(0, 0, 0, 1.6, 1.1, 1.6, "C6AC92") },
			Cone = { one(0.5, 11.1, 0.75, 2.6, 0.2, 2.6, "F5772A"), one(0.5, 11.9, 0.75, 1.2, 1.6, 1.2, "F5772A") },
		},
		style = { warn = 1, arms = 0, bend = 0, hunch = 0, loll = 0, limp = 0, lunge = 1, stride = 0 },
		sounds = { Idle = { "GhostWail", 0.3, 90 } },
	},
	Octopus = { -- it holds tools in six arms and slides on the other two, which never move
		rig = "Person", pace = 0.6, order = { "Body", "Head", "ArmL", "ArmR", "ForeL", "ForeR", "CurlL", "CurlR" },
		joints = {
			Body = { at = V(0, 1.2, 0) }, Head = { parent = "Body", at = V(0, 2.4, 0) }, CurlL = { at = V(0, 0, 0) }, CurlR = { at = V(0, 0, 0) },
			ArmL = { parent = "Body", at = V(0.85, 1.35, 0) }, ArmR = { parent = "Body", at = V(-0.85, 1.35, 0) }, ForeL = { parent = "Body", at = V(0.95, 2, -0.6) }, ForeR = { parent = "Body", at = V(-0.95, 2, -0.6) },
		},
		plain = {
			Body = { one(0, 1.6, 0, 2.6, 1.6, 2.6, "6D4FD6") },
			Head = { one(0, 3.3, 0, 3, 2.4, 3, "6D4FD6"), one(0.6, 3.3, 1.5, 0.6, 0.6, 0.2, "F4F9FF"), one(-0.6, 3.3, 1.5, 0.6, 0.6, 0.2, "F4F9FF") },
			ArmL = { one(2.2, 1.6, 0.2, 2.6, 0.6, 0.6, "6D4FD6") }, ArmR = { one(-2.2, 1.6, 0.2, 2.6, 0.6, 0.6, "6D4FD6") },
			ForeL = { one(2, 3.4, -0.7, 0.6, 2.4, 0.6, "6D4FD6") }, ForeR = { one(-2, 3.4, -0.7, 0.6, 2.4, 0.6, "6D4FD6") },
			CurlL = { one(1.4, 0.4, 1, 0.8, 0.8, 1.6, "5A3FB8") }, CurlR = { one(-1.4, 0.4, 1, 0.8, 0.8, 1.6, "5A3FB8") },
		},
		style = { warn = 0.9, arms = -0.3, bend = 0.5, hunch = 0, loll = 0.2, limp = 0, lunge = 1, stride = 0.3 },
		sounds = { Attack = { "SlimeSquish", 0.7, 90 }, Startle = { "DoubleGiggle", 0.6, 80 }, Idle = { "WizardMumble", 0.2, 45 } },
	},
	Frog = { -- CreatureController draws the line of its tongue
		rig = "Person", pace = 1, order = { "Body", "Head", "Jaw", "ArmL", "ArmR", "LegL", "LegR" },
		joints = {
			Body = { at = V(0, 1, 0) }, Head = { parent = "Body", at = V(0, 2, 0) }, Jaw = { parent = "Head", at = V(0, 2.3, 0.6) }, ArmL = { parent = "Body", at = V(1.05, 1.25, 0.7) },
			ArmR = { parent = "Body", at = V(-1.05, 1.25, 0.7) }, LegL = { at = V(1.2, 0.8, 0) }, LegR = { at = V(-1.2, 0.8, 0) },
		},
		plain = {
			Body = { one(0, 1.3, 0, 2.6, 1.8, 2.8, "8E8C24"), one(0, 1, 1.45, 1.8, 1, 0.2, "E9C09A") },
			Head = { one(0, 2.7, 0.4, 2.6, 1.2, 2, "8E8C24"), one(0.8, 3.5, 0.6, 0.7, 0.7, 0.7, "F4F9FF"), one(-0.8, 3.5, 0.6, 0.7, 0.7, 0.7, "F4F9FF") }, Jaw = { one(0, 2, 1, 1.4, 0.4, 1, "E9C09A") },
			ArmL = { one(1.3, 0.6, 1.1, 0.6, 1.2, 0.6, "8E8C24") }, ArmR = { one(-1.3, 0.6, 1.1, 0.6, 1.2, 0.6, "8E8C24") },
			LegL = { one(1.6, 0.4, -0.2, 0.9, 0.8, 2.4, "6F6E1C") }, LegR = { one(-1.6, 0.4, -0.2, 0.9, 0.8, 2.4, "6F6E1C") },
		},
		style = { warn = 1, arms = 0, bend = 0, hunch = 0, loll = 0, limp = 0, low = -0.04, lunge = 0.8, stride = 0.8 },
		sounds = { Attack = { "SlimeSquish", 0.8, 100 }, Idle = { "GooseHonk", 0.2, 45 } },
	},
	Grandma = { -- a fist on her left, the handbag on her right
		rig = "Person", pace = 0.55, order = LIMBS, plain = figure("E3A982", "B5573E", "56632F"),
		joints = {
			Body = { at = V(0, 2, 0) }, Head = { parent = "Body", at = V(0, 4.1, 0) }, Jaw = { parent = "Head", at = V(0, 4.55, 0) }, ArmL = { parent = "Body", at = V(0.95, 3.65, 0) }, ArmR = { parent = "Body", at = V(-0.95, 3.65, 0) },
			ForeL = { parent = "ArmL", at = V(1.82, 2.85, 0.04) }, ForeR = { parent = "ArmR", at = V(-1.82, 2.85, 0.04) }, LegL = { at = V(0.74, 1.9, 0) }, LegR = { at = V(-0.74, 1.9, 0) },
			ShinL = { parent = "LegL", at = V(0.78, 1.1, 0) }, ShinR = { parent = "LegR", at = V(-0.78, 1.1, 0) },
		},
		style = { warn = 1, arms = -0.1, bend = 0.1, hunch = 0.15, loll = 0.1, limp = 0.1, lunge = 0.8, stride = 0.3 },
		sounds = { Ask = { "WizardMumble", 0.5, 60 }, Tut = { "WizardMumble", 0.4, 50 }, Attack = { "SmashWood", 0.6, 80 }, Idle = { "WizardMumble", 0.2, 40 } },
	},
	Crocodile = { -- a long low log with eyes and teeth. Its back legs belong to the log.
		rig = "Person", pace = 0.8, order = { "Body", "Head", "Jaw", "LegL", "LegR" },
		joints = { Body = { at = V(0, 0.6, 0) }, Head = { parent = "Body", at = V(0, 1, 2) }, Jaw = { parent = "Head", at = V(0, 0.8, 2.2) }, LegL = { at = V(1.4, 0.8, 1.25) }, LegR = { at = V(-1.4, 0.8, 1.25) } },
		plain = {
			Body = { one(0, 0.6, -0.4, 3, 1.1, 5.4, "4C6B33"), one(0, 1.25, -1, 1.2, 0.3, 3.4, "3A5226"), one(0, 0.4, -4.2, 1.2, 0.6, 2.4, "4C6B33") },
			Head = { one(0, 0.9, 3.8, 2.2, 0.7, 2.8, "4C6B33"), one(0.6, 1.5, 2.9, 0.5, 0.5, 0.5, "F4E27A"), one(-0.6, 1.5, 2.9, 0.5, 0.5, 0.5, "F4E27A") },
			LegL = { one(1.6, 0.4, 1.4, 0.8, 0.8, 1.2, "4C6B33") }, LegR = { one(-1.6, 0.4, 1.4, 0.8, 0.8, 1.2, "4C6B33") },
			Jaw = { one(0, 0.4, 3.8, 2, 0.35, 2.8, "8FA36A"), one(0, 0.65, 5.1, 1.8, 0.2, 0.2, "F4F9FF") },
		},
		style = { warn = 0.45, arms = 0, bend = 0, hunch = 0, loll = 0, limp = 0, low = -0.04, lunge = 1, stride = 0.45 },
		sounds = { Attack = { "SmashWood", 0.6, 90 }, Idle = { "WizardMumble", 0.12, 30 } },
	},
	Santa = { -- the sack on his back, the clipboard in his left hand. His jaw is the beard, which wags while he counts.
		rig = "Person", pace = 0.7, order = { "Body", "Head", "Jaw", "ArmL", "ArmR", "ForeL", "ForeR", "LegL", "LegR" }, plain = figure("C4332B", "E3A982", "C4332B"),
		joints = {
			Body = { at = V(0, 1.9, 0) }, Head = { parent = "Body", at = V(0, 4, 0) }, Jaw = { parent = "Head", at = V(0, 4.4, 1) }, LegL = { at = V(0.98, 1.4, 0) }, LegR = { at = V(-0.98, 1.4, 0) },
			ArmL = { parent = "Body", at = V(1.3, 3.6, -0.05) }, ArmR = { parent = "Body", at = V(-1.3, 3.6, -0.05) }, ForeL = { parent = "ArmL", at = V(2.05, 2.88, 0.1) }, ForeR = { parent = "ArmR", at = V(-2.05, 2.88, 0.1) },
		},
		style = { warn = 1.5, arms = -0.1, bend = 0.1, hunch = 0.1, loll = 0, limp = 0, low = -0.04, lunge = 0.5, stride = 0.6 },
		sounds = { Attack = { "WizardMumble", 0.6, 70 }, Idle = { "DoubleGiggle", 0.2, 50 } },
	},
	Rat = { -- on its hind legs, both hands on its hips
		rig = "Person", pace = 1.6, order = { "Body", "Head", "LegL", "LegR" },
		joints = { Body = { at = V(0, 0.4, 0) }, Head = { parent = "Body", at = V(0, 0.8, 0) }, LegL = { at = V(0.2, 0.3, 0) }, LegR = { at = V(-0.2, 0.3, 0) } },
		plain = {
			Body = { one(0, 0.45, -0.1, 0.8, 0.7, 1.3, "6E6478"), one(0, 0.35, -1.2, 0.15, 0.15, 1, "E3A0A0") },
			LegL = { one(0.2, 0.08, 0.15, 0.2, 0.16, 0.4, "E3A0A0") }, LegR = { one(-0.2, 0.08, 0.15, 0.2, 0.16, 0.4, "E3A0A0") },
			Head = { one(0, 0.6, 0.85, 0.6, 0.55, 0.7, "6E6478"), one(0.25, 1, 0.7, 0.3, 0.3, 0.1, "E3A0A0"), one(-0.25, 1, 0.7, 0.3, 0.3, 0.1, "E3A0A0") },
		},
		style = { warn = 1, arms = 0, bend = 0, hunch = 0, loll = 0, limp = 0, low = -0.04, lunge = 0.3, stride = 1 },
		sounds = { Idle = { "DoubleGiggle", 0.08, 30 } },
	},
	-- The joints are the same as in scripts/blender/creatures/joints7.py. The plain shapes stand in until the models are in place, see "Wave 7 in detail" in docs/plans/MORE_WORDS.md. mood: poses of their own, see the client's Moods.
	Baby = { -- modelled sitting, legs stretched out to the front
		rig = "Person", pace = 0.5, mood = "Baby", order = { "Body", "Head", "Jaw", "ArmL", "ArmR", "ForeL", "ForeR", "LegL", "LegR" },
		joints = {
			Body = { at = V(0, 1.2, 0) }, Head = { parent = "Body", at = V(0, 5.2, 0) }, Jaw = { parent = "Head", at = V(0, 6.4, 1.6) }, LegL = { at = V(1.4, 1.3, 0.5) }, LegR = { at = V(-1.4, 1.3, 0.5) },
			ArmL = { parent = "Body", at = V(2, 4.3, 0) }, ArmR = { parent = "Body", at = V(-2, 4.3, 0) }, ForeL = { parent = "ArmL", at = V(3, 3.3, 0.35) }, ForeR = { parent = "ArmR", at = V(-3, 3.3, 0.35) },
		},
		plain = {
			Body = { one(0, 2.9, 0, 4.6, 4.6, 3.8, "8FB8DE"), one(0, 2.9, 1.95, 3.4, 0.5, 0.1, "FFF4D3") },
			Head = { one(0, 7.4, 0.1, 4.6, 4.2, 4.2, "F0BE9A"), one(0, 9.7, 0.4, 0.9, 0.6, 1.4, "F2CF5B"), one(1, 7.8, 2.25, 0.6, 0.7, 0.2, "2B2440"), one(-1, 7.8, 2.25, 0.6, 0.7, 0.2, "2B2440") },
			Jaw = { one(0, 6.4, 2.4, 1.5, 0.9, 0.4, "4B8BD0"), one(0, 6.4, 2.8, 0.7, 0.7, 0.4, "F2CF5B") },
			ArmL = { one(2.6, 3.9, 0.2, 1.4, 1.6, 1.4, "8FB8DE") }, ArmR = { one(-2.6, 3.9, 0.2, 1.4, 1.6, 1.4, "8FB8DE") },
			ForeL = { one(3.3, 2.8, 0.6, 1.2, 1.6, 1.2, "F0BE9A") }, ForeR = { one(-3.3, 2.8, 0.6, 1.2, 1.6, 1.2, "F0BE9A") },
			LegL = { one(1.5, 0.9, 2.4, 1.8, 1.7, 3.6, "8FB8DE"), one(1.5, 1, 4.4, 1.5, 1.7, 0.7, "F0BE9A") }, LegR = { one(-1.5, 0.9, 2.4, 1.8, 1.7, 3.6, "8FB8DE"), one(-1.5, 1, 4.4, 1.5, 1.7, 0.7, "F0BE9A") },
		},
		style = { warn = 1.5, arms = -0.8, bend = -0.4, hunch = 0, loll = 0.1, limp = 0, low = -0.04, lunge = 0.6, stride = 0.25 },
		sounds = { Stir = { "ProblemYawn", 0.5, 60 }, Attack = { "BabyCry", 0.7, 130 }, Cry = { "BabyCry", 0.7, 130 }, Lullaby = { "BabyLullaby", 0.5, 45 }, Drowsy = { "ProblemYawn", 0.5, 50 }, Asleep = { "ProblemYawn", 0.6, 60 }, Snore = { "BabySnore", 0.45, 70 } },
	},
	Elephant = { -- the trunk is its jaw, and the vest on its back is where the load goes
		rig = "Person", pace = 0.45, mood = "Elephant", order = { "Body", "Head", "Jaw", "ArmL", "ArmR", "LegL", "LegR" },
		joints = {
			Body = { at = V(0, 3.6, 0) }, Head = { parent = "Body", at = V(0, 6, 2.4) }, Jaw = { parent = "Head", at = V(0, 5.3, 4.5) }, LegL = { at = V(1.45, 3.4, -2) }, LegR = { at = V(-1.45, 3.4, -2) },
			ArmL = { at = V(1.45, 3.4, 1.9) }, ArmR = { at = V(-1.45, 3.4, 1.9) },
		},
		plain = {
			Body = { one(0, 5, -0.2, 4.4, 4, 6.6, "8C93A0"), one(0, 6.2, -0.2, 4.7, 2.2, 3.4, "F2CF5B"), one(0, 4.6, -3.7, 0.3, 2, 0.3, "767D8A") },
			Head = { one(0, 6.2, 4, 3, 3, 2.6, "8C93A0"), one(2.3, 6.3, 3.3, 2, 2.8, 0.3, "A3A9B5"), one(-2.3, 6.3, 3.3, 2, 2.8, 0.3, "A3A9B5"), one(0, 7.4, 5.35, 1, 0.7, 0.2, "C9A24B"), one(0.9, 4.8, 5.4, 0.3, 0.3, 1.4, "F4F0E0"), one(-0.9, 4.8, 5.4, 0.3, 0.3, 1.4, "F4F0E0") },
			Jaw = { one(0, 3.9, 5.5, 0.9, 3.2, 0.9, "8C93A0"), one(0, 2.2, 5.8, 0.7, 0.7, 1.2, "8C93A0") },
			ArmL = { one(1.4, 1.7, 1.9, 1.4, 3.4, 1.4, "767D8A") }, ArmR = { one(-1.4, 1.7, 1.9, 1.4, 3.4, 1.4, "767D8A") }, LegL = { one(1.4, 1.7, -2, 1.4, 3.4, 1.4, "767D8A") }, LegR = { one(-1.4, 1.7, -2, 1.4, 3.4, 1.4, "767D8A") },
		},
		style = { warn = 1, arms = 0, bend = 0, hunch = 0, loll = 0.05, limp = 0, low = -0.04, lunge = 0.6, stride = 0.45 },
		sounds = { Attack = { "ElephantLean", 0.8, 90 }, Spot = { "ElephantTrumpet", 0.5, 90 }, Friend = { "ElephantTrumpet", 0.7, 100 }, Done = { "LootThud", 0.7, 70 }, Step = { "DinosaurStep", 0.35, 70 } },
	},
	Troll = { -- modelled sitting. His right hand is the one that is held out
		rig = "Person", pace = 0.5, mood = "Troll", order = { "Body", "Head", "Jaw", "ArmL", "ArmR", "ForeL", "ForeR", "LegL", "LegR" },
		joints = {
			Body = { at = V(0, 1.2, 0) }, Head = { parent = "Body", at = V(0, 4.9, 0.4) }, Jaw = { parent = "Head", at = V(0, 5.4, 0.6) }, LegL = { at = V(1.4, 1.3, 0.5) }, LegR = { at = V(-1.4, 1.3, 0.5) },
			ArmL = { parent = "Body", at = V(2.3, 4.2, 0) }, ArmR = { parent = "Body", at = V(-2.3, 4.2, 0) }, ForeL = { parent = "ArmL", at = V(3, 2.9, 0.3) }, ForeR = { parent = "ArmR", at = V(-3, 2.9, 0.3) },
		},
		plain = {
			Body = { one(0, 2.9, 0, 4.2, 3.8, 3.2, "6B8E4E"), one(0, 3, 1.8, 1.4, 1, 0.8, "B5573E") },
			Head = { one(0, 6.2, 0.6, 2.8, 2.4, 2.6, "7FA35C"), one(0, 5.9, 2.2, 0.7, 1.1, 0.9, "8FB36A"), one(0, 7.6, 0.6, 2.6, 0.7, 2.6, "3C4A78"), one(0, 7.3, 2, 2.2, 0.2, 0.8, "2B2440"), one(1.4, 4.9, -0.6, 0.7, 0.6, 0.7, "D95B4A") },
			Jaw = { one(0, 5, 1.2, 2.4, 0.6, 1.8, "6B8E4E"), one(0.7, 5.5, 2, 0.3, 0.5, 0.3, "F4F0E0"), one(-0.7, 5.5, 2, 0.3, 0.5, 0.3, "F4F0E0") },
			ArmL = { one(2.5, 3.5, 0.1, 1.2, 1.8, 1.2, "6B8E4E") }, ArmR = { one(-2.5, 3.5, 0.1, 1.2, 1.8, 1.2, "6B8E4E") }, ForeL = { one(2.8, 2, 0.5, 1.2, 1.8, 1.3, "7FA35C") }, ForeR = { one(-2.8, 2, 0.5, 1.2, 1.8, 1.3, "7FA35C") },
			LegL = { one(1.4, 0.9, 2, 1.5, 1.6, 3.2, "6B8E4E"), one(1.4, 1, 3.8, 1.6, 2, 0.8, "7FA35C") }, LegR = { one(-1.4, 0.9, 2, 1.5, 1.6, 3.2, "6B8E4E"), one(-1.4, 1, 3.8, 1.6, 2, 0.8, "7FA35C") },
		},
		style = { warn = 1, arms = -0.3, bend = -0.3, hunch = 0, loll = 0.1, limp = 0, low = -0.04, lunge = 0.8, stride = 0.2 },
		sounds = { Ask = { "TrollAsk", 0.8, 70 }, Attack = { "BearRoar", 0.5, 100 }, Paid = { "TrollPaid", 0.8, 80 }, More = { "CoinJingle", 0.5, 60 }, Sigh = { "ProblemYawn", 0.5, 60 } },
	},
	GiantCrab = { -- the chest of drawers is its body. Claws are arms, the two legs are the front pairs
		rig = "Person", pace = 0.9, mood = "Crab", order = { "Body", "Head", "Jaw", "ArmL", "ArmR", "ForeL", "ForeR", "LegL", "LegR" },
		joints = {
			Body = { at = V(0, 1.6, 0) }, Head = { parent = "Body", at = V(0, 2.5, 1.6) }, Jaw = { parent = "Body", at = V(1.2, 4.4, 0.4) }, LegL = { at = V(1.9, 1.8, -0.1) }, LegR = { at = V(-1.9, 1.8, -0.1) },
			ArmL = { parent = "Body", at = V(1.9, 2.1, 1.2) }, ArmR = { parent = "Body", at = V(-1.9, 2.1, 1.2) }, ForeL = { parent = "ArmL", at = V(3.1, 2.5, 2.1) }, ForeR = { parent = "ArmR", at = V(-3.1, 2.5, 2.1) },
		},
		plain = {
			Body = { one(0, 1.7, 0.2, 4.4, 1.4, 3.4, "C4432F"), one(0, 4.4, -0.4, 3.8, 4, 2.8, "9A6B43"), one(0, 3.6, 1.05, 3.2, 0.9, 0.2, "B98757") },
			Jaw = { one(0, 5.2, 1.4, 3.2, 0.9, 1.2, "B98757"), one(0.5, 5.8, 1.7, 1, 0.5, 0.6, "F4F9FF") },
			Head = { one(0.5, 3, 1.9, 0.3, 1.2, 0.3, "C4432F"), one(-0.5, 3, 1.9, 0.3, 1.2, 0.3, "C4432F"), one(0.5, 3.8, 1.9, 0.6, 0.6, 0.6, "F4F9FF"), one(-0.5, 3.8, 1.9, 0.6, 0.6, 0.6, "F4F9FF") },
			ArmL = { one(2.9, 2.4, 1.5, 1.8, 0.8, 0.8, "C4432F") }, ArmR = { one(-2.9, 2.4, 1.5, 1.8, 0.8, 0.8, "C4432F") }, ForeL = { one(4, 3.2, 2.2, 1.3, 2, 1, "D95B4A") }, ForeR = { one(-4, 3.2, 2.2, 1.3, 2, 1, "D95B4A") },
			LegL = { one(2.9, 0.8, -0.2, 2, 0.5, 0.5, "A83725"), one(2.9, 0.8, 0.8, 2, 0.5, 0.5, "A83725"), one(3.8, 0.4, 0.3, 0.4, 0.9, 1.6, "A83725") }, LegR = { one(-2.9, 0.8, -0.2, 2, 0.5, 0.5, "A83725"), one(-2.9, 0.8, 0.8, 2, 0.5, 0.5, "A83725"), one(-3.8, 0.4, 0.3, 0.4, 0.9, 1.6, "A83725") },
		},
		style = { warn = 3, arms = 0, bend = 0, hunch = 0, loll = 0.05, limp = 0, low = -0.04, lunge = 1, stride = 0.5 },
		sounds = { Attack = { "CrabClicks", 0.8, 90 }, Run = { "CrabScuttle", 0.45, 55 } },
	},
	Bat = { -- wings are arms, wing tips are forearms. Upside down it is the same model, turned over
		rig = "Person", pace = 1.6, mood = "Bat", order = { "Body", "Head", "Jaw", "ArmL", "ArmR", "ForeL", "ForeR", "LegL", "LegR" },
		joints = {
			Body = { at = V(0, 2, 0) }, Head = { parent = "Body", at = V(0, 2.9, 0) }, Jaw = { parent = "Head", at = V(0, 3.1, 0.7) }, LegL = { parent = "Body", at = V(0.4, 1.1, 0) }, LegR = { parent = "Body", at = V(-0.4, 1.1, 0) },
			ArmL = { parent = "Body", at = V(0.8, 2.6, 0) }, ArmR = { parent = "Body", at = V(-0.8, 2.6, 0) }, ForeL = { parent = "ArmL", at = V(2.5, 2.9, 0) }, ForeR = { parent = "ArmR", at = V(-2.5, 2.9, 0) },
		},
		plain = {
			Body = { one(0, 2, 0, 1.9, 2, 1.6, "7A4FA3") },
			Head = { one(0, 3.7, 0.1, 1.9, 1.6, 1.6, "8C5FB8"), one(0.9, 5, 0, 0.8, 1.6, 0.3, "F0A0B8"), one(-0.9, 5, 0, 0.8, 1.6, 0.3, "F0A0B8"), one(1.1, 3.8, 0, 0.5, 0.9, 0.9, "F2CF5B"), one(-1.1, 3.8, 0, 0.5, 0.9, 0.9, "F2CF5B") },
			Jaw = { one(0, 3.2, 0.95, 0.8, 0.3, 0.3, "5A3880"), one(0.25, 3.1, 1.1, 0.15, 0.3, 0.1, "F4F9FF"), one(-0.25, 3.1, 1.1, 0.15, 0.3, 0.1, "F4F9FF") },
			ArmL = { one(1.7, 2.3, 0, 1.8, 1.8, 0.15, "5A3880") }, ArmR = { one(-1.7, 2.3, 0, 1.8, 1.8, 0.15, "5A3880") }, ForeL = { one(3.2, 2.4, 0, 1.6, 1.5, 0.15, "6B4592") }, ForeR = { one(-3.2, 2.4, 0, 1.6, 1.5, 0.15, "6B4592") },
			LegL = { one(0.4, 0.7, 0, 0.3, 0.8, 0.3, "5A3880") }, LegR = { one(-0.4, 0.7, 0, 0.3, 0.8, 0.3, "5A3880") },
		},
		style = { warn = 0.8, arms = 0, bend = 0, hunch = 0, loll = 0, limp = 0, low = -0.04, lunge = 1, stride = 0 },
		sounds = { Ping = { "BatPing", 0.5, 70 }, Attack = { "BatsSwarm", 0.6, 80 }, Furniture = { "ThingMumble", 0.4, 40 } },
	},
	Nutcracker = { -- a stiff wooden man. The drum hangs at his left side and belongs to the body
		rig = "Person", pace = 0.75, mood = "Nutcracker", order = LIMBS, plain = figure("E8B98C", "2F8F8A", "F4F0E0"),
		joints = {
			Body = { at = V(0, 2.45, 0) }, Head = { parent = "Body", at = V(0, 4.6, 0) }, Jaw = { parent = "Head", at = V(0, 5, 0) }, LegL = { at = V(0.52, 2.3, 0) }, LegR = { at = V(-0.52, 2.3, 0) }, ShinL = { parent = "LegL", at = V(0.52, 1.55, 0) }, ShinR = { parent = "LegR", at = V(-0.52, 1.55, 0) },
			ArmL = { parent = "Body", at = V(1.35, 4.15, 0) }, ArmR = { parent = "Body", at = V(-1.35, 4.15, 0) }, ForeL = { parent = "ArmL", at = V(1.4, 3.1, 0) }, ForeR = { parent = "ArmR", at = V(-1.4, 3.1, 0) },
		},
		style = { warn = 1.2, arms = -0.2, bend = -0.1, hunch = -0.05, loll = 0, limp = 0, lunge = 0.9, stride = 1 },
		sounds = { Beat = { "NutDrum", 0.4, 60 }, Salute = { "ClownStep", 0.6, 60 }, Attack = { "TeacherWhistle", 0.7, 150 }, Crack = { "NutCrack", 0.9, 90 }, Dismissed = { "NutDrum", 0.5, 50 } },
	},
	Noob = { -- round, blue and keen. The backpack belongs to the body, the map to the left forearm
		rig = "Person", pace = 1.1, mood = "Noob", order = LIMBS, plain = figure("5B9BD5", "5B9BD5", "E08A3C"),
		joints = {
			Body = { at = V(0, 1.7, 0) }, Head = { parent = "Body", at = V(0, 3.1, 0) }, Jaw = { parent = "Head", at = V(0, 3.6, 0.2) }, LegL = { at = V(0.7, 1.5, 0) }, LegR = { at = V(-0.7, 1.5, 0) }, ShinL = { parent = "LegL", at = V(0.75, 0.8, 0) }, ShinR = { parent = "LegR", at = V(-0.75, 0.8, 0) },
			ArmL = { parent = "Body", at = V(1.15, 3, 0) }, ArmR = { parent = "Body", at = V(-1.15, 3, 0) }, ForeL = { parent = "ArmL", at = V(1.5, 2.25, 0) }, ForeR = { parent = "ArmR", at = V(-1.5, 2.25, 0) },
		},
		style = { warn = 1, arms = -0.5, bend = -0.8, hunch = 0, loll = 0.25, limp = 0, lunge = 0.6, stride = 0.9, bounce = 0.5 },
		sounds = { Friend = { "NoobHello1", 0.7, 60, 3 }, Attack = { "SurpriseBeep", 0.7, 90 }, PickUp = { "LootThud", 0.5, 50 }, Done = { "SurpriseChime", 0.5, 60 }, Wrong = { "SurpriseJam", 0.5, 60 }, Nod = { "DoubleGiggle", 0.4, 50 }, Huh = { "ThingMumble", 0.5, 50 }, Idle = { "NoobHello1", 0.3, 45, 3 } },
	},
	Snowman = { -- stand-in until it has a model. Three balls of snow, the bottom one rolls, see CreatureController.
		rig = "Person", pace = 0.45, shy = true, order = { "Ball", "Body", "Head", "ArmL", "ArmR" },
		joints = {
			Ball = { at = V(0, 1.7, 0) }, Body = { at = V(0, 3.1, 0) }, Head = { parent = "Body", at = V(0, 5.2, 0) },
			ArmL = { parent = "Body", at = V(1.2, 4.2, 0) }, ArmR = { parent = "Body", at = V(-1.2, 4.2, 0) },
		},
		plain = {
			Ball = { { size = V(3.6, 3.6, 3.6), at = V(0, 1.8, 0), color = "F4F9FF", ball = true }, one(0, 2.3, 1.7, 0.4, 0.4, 0.3, "2B2440"), one(0, 1, -1.7, 0.6, 0.5, 0.3, "C9D8EA") },
			Body = { { size = V(2.7, 2.7, 2.7), at = V(0, 4.1, 0), color = "F4F9FF", ball = true }, one(0, 4.6, 1.3, 0.3, 0.3, 0.2, "2B2440"), one(0, 3.9, 1.35, 0.3, 0.3, 0.2, "2B2440") },
			Head = { { size = V(1.9, 1.9, 1.9), at = V(0, 6.1, 0), color = "F4F9FF", ball = true }, one(0.38, 6.45, 0.85, 0.28, 0.28, 0.2, "2B2440"), one(-0.38, 6.45, 0.85, 0.28, 0.28, 0.2, "2B2440"), one(0, 6, 1.3, 0.3, 0.3, 1, "F5772A"), one(0, 7.15, 0, 1.3, 0.5, 1.3, "E03A30") },
			ArmL = { one(2, 4.5, 0, 1.8, 0.22, 0.22, "7A4B2A") }, ArmR = { one(-2, 4.5, 0, 1.8, 0.22, 0.22, "7A4B2A") },
		},
		style = { warn = 0.65, arms = -1.2, bend = -0.2, hunch = 0, loll = 0.15, limp = 0, lunge = 1, stride = 0.5 },
		sounds = { Spot = { "YetiRoar", 0.6, 120 }, Attack = { "SlimeSquish", 1, 100 }, Melt = { "SlimeSquish", 0.8, 80 }, Idle = { "WizardMumble", 0.2, 45 }, Step = { "SlimeSquish", 0.14, 40 } },
	},
	Doppelganger = { -- wears somebody's avatar, see the client's Doubles. The figure is only there while no avatar has loaded.
		rig = "Person", pace = 1, joints = PERSON, order = LIMBS, plain = figure("B9BDC6", "8B93A3", "5C6474"), double = true,
		style = { warn = 0.8, arms = -0.3, bend = -0.3, hunch = 0, loll = 0, limp = 0, lunge = 1, stride = 0.6 },
		sounds = { Spot = { "DoubleGiggle", 0.7, 90 }, Attack = { "DoubleTag", 0.9, 90 }, Step = { "ClownStep", 0.1, 26 } },
	},
	Yeti = {
		rig = "Person", pace = 0.95, joints = PERSON, order = LIMBS, plain = figure("2F6FE0", "F4F9FF", "F4F9FF"), heavy = 0.25,
		style = { warn = 1, arms = -0.9, bend = -0.5, hunch = 0.2, loll = 0.12, limp = 0, lunge = 1, stride = 0.7, cast = "Roll" },
		sounds = { Step = { "DinosaurStep", 0.22, 45 }, Spot = { "YetiRoar", 1, 180 }, Attack = { "YetiRoar", 0.7, 120 }, Idle = { "YetiRoar", 0.35, 60 }, Sniff = { "YetiRoar", 0.4, 60 } },
	},
	Zombie = {
		rig = "Person", pace = 1.35, joints = PERSON, order = LIMBS, plain = figure("93A874", "E6E3DB", "22346B"),
		style = { warn = 0.65, arms = -1.42, bend = -0.12, hunch = 0.2, loll = 0.3, limp = 0.4, lunge = 1, stride = 0.5 },
		sounds = { Idle = { "ZombieGroan", 0.7, 70 }, Sniff = { "ZombieGroan", 0.6, 60 }, Spot = { "ZombieSpot", 0.9, 110 }, Attack = { "ZombieGrab", 0.9, 70 }, Step = { "ZombieStep", 0.28, 36 } },
	},
	Ghost = {
		rig = "Ghost", pace = 0.5, clear = 0.18, glow = "9FE8FF",
		joints = { Body = { at = V(0, 3.6, 0) }, Hem = { parent = "Body", at = V(0, 2.9, 0) }, ArmL = { parent = "Body", at = V(1.2, 5, 0) }, ArmR = { parent = "Body", at = V(-1.2, 5, 0) } },
		order = { "Body", "Hem", "ArmL", "ArmR" }, style = {},
		plain = { Body = { { size = V(2.6, 4.2, 2.4), at = V(0, 4.9, 0), color = "F4F9FF" } }, Hem = { { size = V(2.8, 2, 2.6), at = V(0, 1.9, -0.2), color = "F4F9FF" } }, ArmL = { { size = V(0.9, 1.6, 0.9), at = V(1.7, 4.1, 0.5), color = "F4F9FF" } }, ArmR = { { size = V(0.9, 1.6, 0.9), at = V(-1.7, 4.1, 0.5), color = "F4F9FF" } } },
		sounds = { Idle = { "GhostMoan", 0.6, 80 }, Sniff = { "GhostMoan", 0.6, 80 }, Spot = { "GhostBoo", 0.9, 130 }, Attack = { "GhostWail", 0.9, 90 } },
	},
	Statue = {
		rig = "Person", pace = 0.9, joints = PERSON, order = LIMBS, plain = figure("8B93A3", "8B93A3", "5C6474"), shy = true,
		style = { warn = 0.4, arms = -0.3, bend = -0.4, hunch = 0.1, loll = 0, limp = 0, lunge = 1, stride = 0.8 },
		sounds = { Run = { "StatueScrape", 0.75, 95 }, Attack = { "StatueScrape", 1, 95 } },
	},
	Clown = {
		rig = "Person", pace = 0.95, joints = boxes, order = { "Body", "Head", "Jaw", "ArmL", "ArmR", "ForeL", "ForeR", "LegL", "LegR", "ShinL", "ShinR", "Box", "Lid" }, plain = wrapped, boxed = true,
		style = { warn = 0.42, arms = -0.5, bend = -1.2, hunch = -0.08, loll = 0.16, limp = 0, lunge = 1, stride = 0.85, bounce = 0.5, grin = 0.3 },
		sounds = { Jingle = { "ClownJingle", 0.8, 75 }, Spot = { "ClownPop", 1, 150 }, Attack = { "ClownHonk", 1, 110 }, Giggle = { "ClownGiggle", 0.9, 110 }, Step = { "ClownStep", 0.45, 60 } },
	},
	Spider = {
		rig = "Spider", pace = 1.1, joints = spider.joints, order = spider.order, plain = spider.plain, style = {},
		sounds = { Run = { "SpiderStep", 0.4, 60 }, Spot = { "SpiderHiss", 1, 130 }, Attack = { "SpiderHiss", 0.8, 100 }, Land = { "SpiderLand", 0.9, 90 }, Idle = { "SpiderStep", 0.4, 60 } },
	},
	Shark = {
		rig = "Shark", pace = 0.42, clear = 0, style = {},
		joints = {
			Body = { at = V(0, 2.4, 0) }, Jaw = { parent = "Body", at = V(0, 1.95, 2) }, Hat = { parent = "Body", at = V(0, 3.7, 2.2) }, Tail = { parent = "Body", at = V(0, 2.5, -1.35) }, TailTip = { parent = "Tail", at = V(0, 2.8, -3.8) },
			FinL = { parent = "Body", at = V(1.35, 1.6, 0.2) }, FinR = { parent = "Body", at = V(-1.35, 1.6, 0.2) },
		},
		order = { "Body", "Jaw", "Hat", "Tail", "TailTip", "FinL", "FinR" },
		plain = { Body = { { size = V(3, 3, 6), at = V(0, 2.5, 1.4), color = "1F4E79" }, { size = V(0.3, 2.4, 2), at = V(0, 5, -0.7), color = "1F4E79" } }, Jaw = { { size = V(2, 0.6, 2), at = V(0, 1.6, 3), color = "F1ECE0" } }, Hat = { { size = V(1.6, 1, 1.8), at = V(0, 4.2, 2.7), color = "2B2440" } }, Tail = { { size = V(1.6, 1.6, 2.6), at = V(0, 2.6, -2.6), color = "1F4E79" } }, TailTip = { { size = V(0.3, 3.8, 1.4), at = V(0, 3.2, -4.7), color = "1F4E79" } }, FinL = { { size = V(2, 0.3, 1.4), at = V(2.3, 1.2, -0.2), color = "1F4E79" } }, FinR = { { size = V(2, 0.3, 1.4), at = V(-2.3, 1.2, -0.2), color = "1F4E79" } } },
		sounds = { Run = { "SharkSwim", 0.6, 75 }, Spot = { "SharkSpot", 0.9, 140 }, Attack = { "SharkRumble", 1, 110 }, Land = { "SharkBurst", 1, 200 } },
	},
	Robot = {
		rig = "Robot", pace = 0.8, style = {}, lamp = { range = 60, angle = 64 },
		joints = { Base = { at = V(0, 0, 0) }, Body = { at = V(0, 1.6, 0) }, Head = { parent = "Body", at = V(0, 4.4, 0) }, ArmL = { parent = "Body", at = V(1.5, 3.6, 0) }, ArmR = { parent = "Body", at = V(-1.5, 3.6, 0) } },
		order = { "Base", "Body", "Head", "ArmL", "ArmR" },
		plain = { Base = { { size = V(2.8, 1.4, 2.6), at = V(0, 0.7, 0), color = "2A313B" } }, Body = { { size = V(2.7, 2.7, 2.7), at = V(0, 2.95, 0), color = "17A398" } }, Head = { { size = V(2, 1.5, 2), at = V(0, 5.2, 0), color = "E6E3DB" }, { size = V(0.8, 0.8, 0.3), at = V(0, 5.1, 1.1), color = "FFC933" } }, ArmL = { { size = V(0.6, 0.6, 2.2), at = V(1.8, 2.7, 1.1), color = "FFC933" } }, ArmR = { { size = V(0.8, 1, 1), at = V(-1.8, 2.6, 1), color = "A66B3D" } } },
		sounds = { Run = { "RobotRoll", 0.35, 60 }, Idle = { "RobotBeep", 0.6, 80 }, Sniff = { "RobotBeep", 0.7, 90 }, Scan = { "RobotScan", 0.9, 110 }, Spot = { "RobotAlarm", 0.9, 180 }, Attack = { "RobotCharge", 0.9, 120 } },
	},
	Slime = {
		rig = "Slime", pace = 0.62, style = {}, clear = 0,
		joints = { Body = { at = V(0, 0, 0) }, Face = { parent = "Body", at = V(0, 2.3, 1.8) }, Bits = { parent = "Body", at = V(0, 2, 0) } },
		order = { "Body", "Face", "Bits" },
		plain = { Body = { { size = V(5, 4, 5), at = V(0, 2, 0), color = "5FDB4E" } }, Face = { { size = V(2.2, 1, 0.4), at = V(0, 2.6, 2.6), color = "12161D" } }, Bits = {} },
		sounds = { Step = { "SlimeSquish", 0.5, 65 }, Spot = { "SlimeBlorp", 0.9, 110 }, Attack = { "SlimeBlorp", 0.8, 90 }, Land = { "SlimeSplat", 1, 130 }, Split = { "SlimeBlorp", 0.8, 100 }, Idle = { "SlimeSquish", 0.4, 50 } },
	},
	Skeleton = {
		rig = "Person", pace = 1.3, joints = PERSON, order = LIMBS, plain = figure("F0E4CB", "F0E4CB", "F0E4CB"), heap = true,
		style = { warn = 0.7, arms = -0.9, bend = -0.6, hunch = 0.08, loll = 0.22, limp = 0.12, lunge = 1, stride = 0.75, cast = "Throw" },
		sounds = { Idle = { "SkeletonRattle", 0.5, 60 }, Step = { "SkeletonRattle", 0.16, 36 }, Spot = { "SkeletonSpot", 0.9, 110 }, Attack = { "BoneThrow", 0.9, 110 }, Fall = { "SkeletonRattle", 0.9, 80 }, Sniff = { "SkeletonRattle", 0.5, 60 } },
	},
	Vampire = {
		rig = "Person", pace = 1.1, joints = PERSON, order = LIMBS, plain = figure("AE98F0", "262B45", "12161D"),
		style = { warn = 0.8, arms = -0.25, bend = -0.9, hunch = 0.02, loll = 0.04, limp = 0, lunge = 1, stride = 0.6, cast = "Cape", grin = 0.15 },
		sounds = { Spot = { "VampireHiss", 0.9, 120 }, Attack = { "VampireHiss", 0.8, 100 }, Land = { "BatsSwarm", 1, 150 }, Fed = { "VampireHiss", 0.9, 110 }, Idle = { "VampireHiss", 0.35, 55 } },
	},
	Alien = {
		rig = "Person", pace = 1.35, joints = PERSON, order = LIMBS, plain = figure("17A398", "D3D8DC", "A9B1B8"),
		style = { warn = 2.1, arms = -0.7, bend = -0.7, hunch = 0, loll = 0.12, limp = 0, lunge = 1, stride = 0.7, cast = "Point", bounce = 0.35 },
		sounds = { Spot = { "AlienChatter", 0.9, 120 }, Attack = { "SaucerHum", 1, 150 }, Idle = { "AlienChatter", 0.5, 70 }, Sniff = { "AlienChatter", 0.6, 80 } },
	},
	Werewolf = {
		rig = "Person", pace = 0.8, joints = PERSON, order = LIMBS, plain = figure("6A4732", "E9E2CF", "22346B"),
		style = { warn = 0.5, arms = -0.6, bend = -0.5, hunch = 0.24, loll = 0.06, limp = 0, lunge = 1, stride = 0.8, cast = "Claws", howl = 1, quad = 1 },
		sounds = { Spot = { "WolfHowl", 1, 260 }, Attack = { "WolfClaws", 1, 110 }, Sniff = { "WolfSniff", 0.8, 75 }, Idle = { "WolfSniff", 0.5, 60 } },
	},
	Mummy = {
		rig = "Person", pace = 1.35, joints = PERSON, order = LIMBS, plain = figure("F0E4CB", "E9E2CF", "F0E4CB"),
		style = { warn = 0.85, arms = -1.35, bend = -0.1, hunch = 0.06, loll = 0.2, limp = 0.3, lunge = 1, stride = 0.45, cast = "Pull" },
		sounds = { Idle = { "MummyGroan", 0.6, 75 }, Spot = { "MummyGroan", 1, 110 }, Attack = { "MummyWrap", 1, 110 }, Sniff = { "MummyGroan", 0.5, 60 }, Step = { "ZombieStep", 0.24, 36 } },
	},
	Witch = {
		rig = "Person", pace = 1.35, joints = PERSON, order = LIMBS, plain = figure("58A852", "2B2440", "F5772A"),
		style = { warn = 1.05, arms = -0.7, bend = -1.1, hunch = 0.2, loll = 0.12, limp = 0, lunge = 1, stride = 0.6, cast = "Throw", grin = 0.1 },
		sounds = { Spot = { "WitchCackle", 1, 140 }, Attack = { "WitchCackle", 0.6, 100 }, Idle = { "WitchCackle", 0.35, 60 } },
	},
	Pirate = {
		rig = "Person", pace = 1.2, joints = PERSON, order = LIMBS, plain = figure("E3A982", "22346B", "6E442A"),
		style = { warn = 1.05, arms = -0.3, bend = -0.4, hunch = 0.02, loll = 0.16, limp = 0.55, lunge = 1, stride = 0.6, cast = "Command" },
		sounds = { Spot = { "PirateArr", 1, 140 }, Attack = { "CannonFire", 1, 190 }, Loot = { "ChestLoot", 0.9, 90 }, Idle = { "PirateArr", 0.4, 65 }, Sniff = { "PirateArr", 0.4, 60 } },
	},
	Ninja = {
		rig = "Person", pace = 0.95, joints = PERSON, order = LIMBS, plain = figure("22346B", "22346B", "262B45"),
		style = { warn = 0.65, arms = 0.75, bend = -0.15, hunch = 0.3, loll = 0, limp = 0, lunge = 1, stride = 0.95, cast = "Throw", low = 0.35 },
		sounds = { Smoke = { "NinjaSmoke", 1, 110 }, Land = { "NinjaHiya", 1, 120 } },
	},
} :: { [string]: any }
