--!strict
-- Joints of those that are huge by nature, used through CreatureArt. In studs of the game at scale 1: left, up, front. The models are
-- smaller and grow when they are staged, see scripts/blender/creatures/joints_huge.py, which prints these numbers.
-- Nothing stands in here. Until the models are in the place, HugeArt builds its plain blocks on the same joints.
-- sole: how far the end of a lower leg is under its joint.
local V = Vector3.new

local function kind(order: { string }, joints: { [string]: { any } }, sole: number?): any
	local art = { pace = 1, order = order, joints = {} :: { [string]: any }, plain = {} :: { [string]: { any } }, sounds = {}, sole = sole }
	for _, name in order do
		art.joints[name] = { at = joints[name][1], parent = joints[name][2], like = joints[name][3] } -- like: whose model it shows
		art.plain[name] = {}
	end
	return art
end

-- L and R, and what is the same on both sides only once.
local function both(joints: { [string]: { any } }): { [string]: { any } }
	local out = table.clone(joints)
	for name, joint in joints do
		if string.sub(name, -1) == "L" then
			local at, parent = joint[1], joint[2]
			out[string.sub(name, 1, -2) .. "R"] = { V(-at.X, at.Y, at.Z), if parent and string.sub(parent, -1) == "L" then string.sub(parent, 1, -2) .. "R" else parent }
		end
	end
	return out
end

-- The hydra: a body, and five times the same neck of five pieces with a head of its own on it.
local function hydra(): any
	local order = { "Body", "Tail", "TailTip", "LegFL", "LegFR", "LegBL", "LegBR", "Bubble" }
	local joints: { [string]: { any } } = {
		Body = { V(0, 8, 0) }, Tail = { V(0, 6, -11), "Body" }, TailTip = { V(0, 4, -21), "Tail" }, Bubble = { V(0, 0, 0) },
		LegFL = { V(8, 5, 6), "Body" }, LegFR = { V(-8, 5, 6), "Body" }, LegBL = { V(8, 5, -7), "Body" }, LegBR = { V(-8, 5, -7), "Body" },
	}
	for i = 1, 5 do
		for n, piece in { "A", "B", "C", "D", "E" } do -- each begins at its joint and goes to the front
			table.insert(order, "Neck" .. i .. piece)
			joints["Neck" .. i .. piece] = { V((i - 3) * 3, 12 + n * 4, 8), nil, if i > 1 then "Neck1" .. piece else nil }
		end
		table.insert(order, "Head" .. i)
		table.insert(order, "Jaw" .. i)
		joints["Head" .. i] = { V((i - 3) * 9, 36, 12) }
		joints["Jaw" .. i] = { V((i - 3) * 9, 34.8, 12.6), "Head" .. i }
	end
	return kind(order, joints)
end

-- The jellyfish of the sky: what hangs from it is only a few models, over and over.
local function jellyfish(): any
	local order = { "Bell", "Rim", "Lamp", "LampOff" }
	local joints: { [string]: { any } } = { Bell = { V(0, 52, 0) }, Rim = { V(0, 48, 0), "Bell" }, Lamp = { V(0, 50, 0), "Bell" }, LampOff = { V(0, 50, 0), "Bell" } }
	local function add(name: string, like: string)
		table.insert(order, name)
		joints[name] = { V(0, 0, 0), nil, if name ~= like then like else nil }
	end
	for i = 1, 6 do
		for _, piece in { "A", "B", "C", "D", "E" } do -- each begins at its joint and goes to the front
			add("Thread" .. i .. piece, "Thread1A")
		end
		add("Hook" .. i, "Hook1") -- its joint is in the middle of the grip
	end
	for i = 1, 5 do
		add("Cord" .. i, "Cord1")
	end
	add("Cord6", "Cord6") -- the ball at the end of the chain
	return kind(order, joints)
end

-- The centipede: a head, a tail, and sixteen times the same shell. Its eight shoes come round again after four shells.
local function centipede(): any
	local order = { "Head", "FeelerL", "FeelerR", "PincerL", "PincerR", "Glasses", "Tail" }
	local joints: { [string]: { any } } = {
		Head = { V(0, 8, 0) }, FeelerL = { V(1.8, 14, 2), "Head" }, FeelerR = { V(-1.8, 14, 2), "Head" }, PincerL = { V(3.6, 4.6, 5.4), "Head" }, PincerR = { V(-3.6, 4.6, 5.4), "Head" },
		Glasses = { V(0, 8.6, 7.2), "Head" }, Tail = { V(0, 7, -121) },
	}
	local function add(name: string, joint: { any })
		table.insert(order, name)
		joints[name] = joint
	end
	for i = 1, 16 do
		local back = -2 - 7 * i
		add("Seg" .. i, { V(0, 7, back), nil, if i > 1 then "Seg1" else nil })
		for n, side in { L = 1, R = -1 } do
			add(`Shoe{n}{i}`, { V(side * 4.84, 5, back), "Seg" .. i, if i > 4 then `Shoe{n}{(i - 1) % 4 + 1}` else nil })
		end
	end
	for i = 1, 3 do -- what players tie: one of the two is shown
		add("Lace" .. i, { V(0, 0, 0), nil, if i > 1 then "Lace1" else nil })
		add("LaceTied" .. i, { V(0, 0, 0), nil, if i > 1 then "LaceTied1" else nil })
	end
	return kind(order, joints)
end


return {
	Hydra = hydra(), Jellyfish = jellyfish(), Centipede = centipede(),
	WalkingVolcano = kind( -- its arms are modelled as they lie on its belly, and one of its two mouths is shown
		{ "Body", "Crater", "Brows", "EyeL", "EyeR", "CheekL", "CheekR", "Mouth", "MouthOpen", "Hut", "Woods", "ArmL", "ArmR", "HandL", "HandR", "LegL", "LegR", "ShinL", "ShinR", "Smoke" },
		both({
			Body = { V(0, 17, 0) }, Crater = { V(0, 46, 0), "Body" }, Smoke = { V(0, 52, 0), "Crater" }, Brows = { V(0, 40.9, 11), "Body" }, Mouth = { V(0, 32.4, 14.9), "Body" }, MouthOpen = { V(0, 32.4, 14.9), "Body" },
			Hut = { V(-15, 33, 6), "Body" }, Woods = { V(0, 34, 0), "Body" }, EyeL = { V(3.2, 37.8, 11.4), "Body" }, CheekL = { V(6.6, 33.2, 12.6), "Body" },
			ArmL = { V(16.8, 28.6, 1.4), "Body" }, HandL = { V(18.6, 21.3, 15), "ArmL" }, LegL = { V(8, 17, 0), "Body" }, ShinL = { V(8, 9, 0), "LegL" },
		})
	),
	SkyWhale = kind( -- its tail hangs one piece behind the other. Room, Mill and MillTop have no model here, they only say where the room is
		{ "Body", "Head", "Jaw", "Chimney", "Vane", "FinL", "FinR", "Tail", "TailB", "Fluke", "Room", "Mill", "MillTop" },
		both({
			Body = { V(0, 48, 0) }, Head = { V(0, 49, 12), "Body" }, Jaw = { V(0, 43.4, 11), "Body" }, Chimney = { V(0, 58.9, 3), "Body" }, Vane = { V(0, 59.3, 10.6), "Body" }, FinL = { V(13, 43.5, 4.6), "Body" },
			Tail = { V(0, 48, -14), "Body" }, TailB = { V(0, 52, -27), "Tail" }, Fluke = { V(0, 61.5, -39.8), "TailB" }, Room = { V(0, 44, 0), "Body" }, Mill = { V(0, 46.4, -1), "Room" }, MillTop = { V(0, 48.9, -1), "Mill" },
		})
	),
	SkyWhaleRoom = kind( -- the room in its belly, only there for whoever sits in it or looks into its open mouth
		{ "Room", "Shell", "Chair1", "Chair2", "Chair3", "Chair4", "Mill", "MillTop" },
		{
			Room = { V(0, 0, 0) }, Shell = { V(0, 0, 0), "Room" }, Mill = { V(0, 2.4, -1), "Room" }, MillTop = { V(0, 4.9, -1), "Mill" },
			Chair1 = { V(5.4, 0, 3), "Room" }, Chair2 = { V(-5.4, 0, 3), "Room", "Chair1" }, Chair3 = { V(5.4, 0, -5), "Room", "Chair1" }, Chair4 = { V(-5.4, 0, -5), "Room", "Chair1" },
		}
	),
	Sandworm = kind( -- every collar is centred on itself, so that it can follow the one before it along a line
		{ "Head", "Petal1", "Petal2", "Petal3", "Petal4", "Petal5", "Seg1", "Seg2", "Seg3", "Seg4", "Seg5", "Seg6", "Seg7", "Seg8", "Seg9", "Seg10", "Mound" },
		{
			Head = { V(0, 11, 0) },
			Petal1 = { V(0, 19.71, 4.4), "Head" }, Petal2 = { V(8.29, 13.69, 4.4), "Head" }, Petal3 = { V(5.12, 3.95, 4.4), "Head" }, Petal4 = { V(-5.12, 3.95, 4.4), "Head" }, Petal5 = { V(-8.29, 13.69, 4.4), "Head" },
			Seg1 = { V(0, 11, -3.56) }, Seg2 = { V(0, 11, -10.78) }, Seg3 = { V(0, 11, -18.04) }, Seg4 = { V(0, 11, -25.08) }, Seg5 = { V(0, 11, -31.7) },
			Seg6 = { V(0, 11, -37.75) }, Seg7 = { V(0, 11, -43.16) }, Seg8 = { V(0, 11, -47.96) }, Seg9 = { V(0, 11, -52.18) }, Seg10 = { V(0, 11, -56.91) },
			Mound = { V(0, 0, 9.88) }, -- its steep end is in front
		}
	),
	Cyclops = kind(
		{ "Body", "Head", "Eye", "Lid", "ArmL", "ArmR", "HandL", "HandR", "LegL", "LegR", "ShinL", "ShinR" },
		both({
			Body = { V(0, 24, 0) }, Head = { V(0, 41, 1), "Body" }, Eye = { V(0, 46.53, 5.95), "Head" }, Lid = { V(0, 46.53, 5.95), "Head" },
			ArmL = { V(10, 38, 0), "Body" }, HandL = { V(17, 21.81, 1.33), "ArmL" }, LegL = { V(5.5, 24, 0) }, ShinL = { V(6.68, 12.02, -0.22), "LegL" },
		}),
		12.02
	),
	HauntedHouse = kind( -- its floor is on 0, and the legs hang down from there
		{ "Body", "DoorL", "DoorR", "ShutOutL", "ShutInL", "ShutOutR", "ShutInR", "Chimney", "Tongue", "LegFL", "LegFR", "LegBL", "LegBR", "ShinFL", "ShinFR", "ShinBL", "ShinBR" },
		both({
			Body = { V(0, 0, 0) }, DoorL = { V(3.24, 0.54, 9.29), "Body" }, ShutOutL = { V(9.14, 14.08, 10.66), "Body" }, ShutInL = { V(5.11, 14.08, 10.66), "Body" },
			Chimney = { V(9.79, 17.96, -4.32), "Body" }, Tongue = { V(0, 0.68, 14.26), "Body" }, -- the end of the carpet
			LegFL = { V(6, 0, 6), "Body" }, LegBL = { V(6, 0, -6), "Body" }, ShinFL = { V(7.5, -10.5, 8), "LegFL" }, ShinBL = { V(7.5, -10.5, -8), "LegBL" },
		}),
		10.44
	),
	Colossus = kind( -- it sits on 0, and the grass its guests stand on is 24. Its legs hang down as if it stood
		{ "Body", "Head", "Lids", "ArmL", "ArmR", "HandL", "HandR", "LegL", "LegR", "ShinL", "ShinR", "Ladder", "Chest" },
		both({
			Body = { V(0, 8, 0) }, Head = { V(-5.5, 21, 8), "Body" }, Lids = { V(-5.5, 24, 14.6), "Head" }, -- its head sits at its right side, the camp takes the rest
			ArmL = { V(14, 18.5, 0.5), "Body" }, HandL = { V(16.2, 2.6, 1.5), "ArmL" }, LegL = { V(7, 8, 1), "Body" }, ShinL = { V(8, -7, 2), "LegL" },
			Ladder = { V(0, 24, -12), "Body" }, Chest = { V(11.6, 24, 4.5), "Body" }, -- the chest falls over its left edge
		}),
		14
	),
	Flytrap = kind( -- every piece of the stem begins at its joint and goes to the front, as the code lays them along a bow
		{ "Pot", "Stem1", "Stem2", "Stem3", "Stem4", "Stem5", "Head", "Jaw", "Leaf1", "Leaf2", "Leaf3" },
		{
			Pot = { V(0, 0, 0) }, Head = { V(0, 30, 0) }, Jaw = { V(0, 29, 0.5), "Head" },
			Stem1 = { V(0, 7, 0) }, Stem2 = { V(0, 11.6, 0) }, Stem3 = { V(0, 16.2, 0) }, Stem4 = { V(0, 20.8, 0) }, Stem5 = { V(0, 25.4, 0) },
			Leaf1 = { V(0, 7, 4), "Pot" }, Leaf2 = { V(3.6, 7, -2), "Pot", "Leaf1" }, Leaf3 = { V(-3.6, 7, -2), "Pot", "Leaf1" }, -- one model for all three
		}
	),
	FlytrapVine = kind( -- one piece of vine, and up to 46 of it on a map
		{ "VineA", "VineB", "Flower", "Bud" },
		{ VineA = { V(0, 0.6, 0) }, VineB = { V(0, 0.6, 12) }, Flower = { V(0, 2, 22) }, Bud = { V(0, 2, 22) } }
	),
} :: { [string]: any }
