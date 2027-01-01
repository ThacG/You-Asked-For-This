--!strict
-- Joints, voices and stand-in shapes of everything else that can be caught. Animals have their own pieces. Lunch, money and other things
-- are one body each and borrow their eyes, arms and legs from the Walker pieces, moved to where they belong. Used through CreatureArt.
-- awake: how far its eyes are open, more than they were modelled.
-- rolls: how high the middle of a wheel is above the body's joint. slides: runs on its belly.
-- moves: whose poses it uses in CreatureController. pitch: how high its voice is. trail: what it leaves behind when it runs.
local V = Vector3.new

local function voices(talk: string, yell: string, gasp: string, caught: string, pant: string?): { [string]: { any } } -- file, volume, how far it carries
	local function file(name: string, volume: number, far: number): { any }
		return { name, volume, far }
	end
	return {
		Talk = file(talk, 0.75, 90), Yell = file(yell, 0.9, 150), Gasp = file(gasp, 0.9, 110), Peep = file(talk, 0.3, 45),
		Pant = file(pant or "ThingPant", 0.8, 70), Caught = file(caught, 1, 150), Carried = file(yell, 0.7, 150),
		Warn = file(yell, 1, 130), Mine = file(yell, 1, 130), Hot = file(gasp, 1, 90), Flop = file(gasp, 1, 90), Layer = file(yell, 0.9, 120), Flush = file(yell, 1, 150), Bonk = file("SmashCans", 0.6, 90), -- see Tricks
	}
end

local Art: { [string]: any } = {}

-- Animals on four legs, built like the cat. eye and head: height and how far to the front. at: where the legs start.
local FOUR = { "Body", "Head", "Lids", "Tail", "TailTip", "PawFL", "PawFR", "PawBL", "PawBR" }
local function beast(name: string, color: string, look: any)
	local order, legs = {}, look.legs or { 1.75, 0.86, 0.95, 0.92, -1.4 } -- height, side and front of the front ones, side and front of the back ones
	for _, joint in FOUR do
		if not (look.without and table.find(look.without, joint)) then
			table.insert(order, joint)
		end
	end
	local function leg(x: number, z: number): { any }
		return { { size = V(0.9, legs[1], 0.9), at = V(x, legs[1] / 2, z), color = color } }
	end
	Art[name] = {
		moves = "Cat", pace = look.pace or 0.95, pitch = look.pitch, hop = look.hop, shell = look.shell, wag = look.wag, awake = look.awake, trail = look.trail, order = order, sounds = look.sounds,
		joints = {
			Body = { at = V(0, 1.5, -0.4) }, Head = { parent = "Body", at = V(0, look.head[1], look.head[2]) }, Lids = { parent = "Head", at = V(0, look.eye[1], look.eye[2]) },
			Tail = { parent = "Body", at = V(0, look.tail[1], look.tail[2]) }, TailTip = { parent = "Tail", at = V(0, look.tail[3] or 4, look.tail[4] or -2.7) },
			PawFL = { parent = "Body", at = V(legs[2], legs[1], legs[3]) }, PawFR = { parent = "Body", at = V(-legs[2], legs[1], legs[3]) },
			PawBL = { parent = "Body", at = V(legs[4], legs[1], legs[5]) }, PawBR = { parent = "Body", at = V(-legs[4], legs[1], legs[5]) },
		},
		plain = {
			Body = { { size = V(2.8, 2.4, 4.2), at = V(0, 2, -0.2), color = color } }, Head = { { size = V(2.2, 1.9, 1.8), at = V(0, look.eye[1], look.eye[2] - 0.7), color = color } },
			Lids = {}, Tail = { { size = V(0.5, 0.5, 0.9), at = V(0, look.tail[1], look.tail[2] - 0.4), color = color } }, TailTip = {},
			PawFL = leg(legs[2], legs[3]), PawFR = leg(-legs[2], legs[3]), PawBL = leg(legs[4], legs[5]), PawBR = leg(-legs[4], legs[5]),
		},
	}
end
beast("Dog", "C68A4E", { eye = { 3.45, 2.3 }, head = { 2.9, 1.1 }, tail = { 2.5, -1.96, 3.88, -2.7 }, awake = 0.8, wag = true, sounds = voices("DogBark", "DogBark", "DogWhine", "DogWhine") })
beast("Pig", "F29BB2", { eye = { 3, 2.34 }, head = { 2.5, 1.1 }, tail = { 2.6, -1.9 }, without = { "TailTip" }, legs = { 1.5, 0.86, 0.95, 0.92, -1.4 }, awake = 0.5, sounds = voices("PigOink", "PigSqueal", "PigOink", "PigSqueal") })
beast("Cow", "F1ECE0", { eye = { 3.7, 2.42 }, head = { 3, 1.2 }, tail = { 3, -2, 1.6, -2.6 }, legs = { 1.8, 0.86, 1.1, 0.92, -1.5 }, pace = 0.8, sounds = voices("CowMoo", "CowMoo", "CowMoo", "CowMoo") })
beast("Rabbit", "F0E4CB", { eye = { 2.94, 2.12 }, head = { 2.3, 0.9 }, tail = { 1.7, -1.7 }, without = { "TailTip" }, legs = { 1.3, 0.62, 0.95, 0.98, -0.8 }, awake = 0.9, hop = true, pace = 0.6, sounds = voices("RabbitSqueak", "RabbitSqueak", "RabbitSqueak", "RabbitSqueak") })
beast("Monkey", "6B4226", { eye = { 3.34, 2.24 }, head = { 2.7, 1.1 }, tail = { 2.5, -1.9, 4, -2.7 }, legs = { 1.75, 0.84, 0.95, 0.84, -1.4 }, awake = 0.7, sounds = voices("MonkeyChatter", "MonkeyScream", "MonkeyChatter", "MonkeyScream") })
beast("Capybara", "8A5A33", { eye = { 3.32, 2.05 }, head = { 2.5, 1.1 }, tail = { 2.3, -2 }, without = { "TailTip" }, legs = { 1.5, 0.86, 0.95, 0.92, -1.4 }, pace = 0.9, pitch = 0.62, sounds = voices("RabbitSqueak", "PigSqueal", "RabbitSqueak", "PigOink") })

-- Birds, built like the chicken.
local function bird(name: string, color: string, look: any)
	local wing, leg = look.wing, look.leg
	Art[name] = {
		moves = "Chicken", awake = 0.7, slides = look.slides, pace = look.pace, pitch = look.pitch, trail = look.trail, sounds = look.sounds,
		order = { "Body", "Head", "Jaw", "Lids", "WingL", "WingR", "LegL", "LegR" },
		joints = {
			Body = { at = V(0, 1.55, 0) }, Head = { parent = "Body", at = V(0, look.head, 0) }, Jaw = { parent = "Head", at = V(0, look.jaw, 0.86) }, Lids = { parent = "Head", at = V(0, look.eye[1], look.eye[2]) },
			WingL = { parent = "Body", at = V(wing[1], wing[2], 0) }, WingR = { parent = "Body", at = V(-wing[1], wing[2], 0) }, LegL = { at = V(leg[1], leg[2], -0.06) }, LegR = { at = V(-leg[1], leg[2], -0.06) },
		},
		plain = {
			Body = { { size = V(2.2, 2.2, 2.2), at = V(0, 2.1, 0), color = color } }, Head = { { size = V(1.6, 1.5, 1.6), at = V(0, look.head + 0.6, 0), color = color } }, Jaw = { { size = V(0.7, 0.3, 0.9), at = V(0, look.jaw, 1.2), color = "F5772A" } }, Lids = {},
			WingL = { { size = V(0.3, 1.3, 1.1), at = V(wing[1], wing[2] - 0.7, 0), color = color } }, WingR = { { size = V(0.3, 1.3, 1.1), at = V(-wing[1], wing[2] - 0.7, 0), color = color } },
			LegL = { { size = V(0.7, 1, 1.1), at = V(leg[1], 0.5, 0.1), color = "F5772A" } }, LegR = { { size = V(0.7, 1, 1.1), at = V(-leg[1], 0.5, 0.1), color = "F5772A" } },
		},
	}
end
bird("Duck", "FFC933", { eye = { 3.62, 0.86 }, head = 3, jaw = 3.26, wing = { 1.02, 2.62 }, leg = { 0.55, 1.25 }, pace = 1.3, trail = "FFC933", sounds = voices("DuckQuack", "DuckQuack", "DuckQuack", "DuckQuack") })
bird("Penguin", "22346B", { eye = { 3.9, 0.86 }, head = 3.15, jaw = 3.46, wing = { 0.98, 2.85 }, leg = { 0.5, 0.88 }, pace = 1.7, trail = "F4F9FF", slides = true, sounds = voices("PenguinHonk", "PenguinHonk", "PenguinHonk", "PenguinHonk") })

-- Things. eye: height and how far to the front. arm: how far to the side, height, and how far to the front.
local WALKER = { Eyes = V(0, 2.6, 1), Lids = V(0, 2.6, 1), WingL = V(1.1, 2.3, 0), WingR = V(-1.1, 2.3, 0), LegL = V(0.42, 1.3, 0), LegR = V(-0.42, 1.3, 0) } -- where they are modelled
local function thing(name: string, color: string, eye: { number }, arm: { number }, look: any?)
	local more = look or {}
	local side, high, front = arm[1], arm[2] or 2.3, arm[3] or 0
	Art[name] = {
		moves = "Thing", pace = 1.25, rolls = more.rolls, pitch = more.pitch, trail = more.trail or color, glow = more.glow, borrow = if more.own then nil else { from = "Walker", at = WALKER }, sounds = more.sounds or voices("ThingMumble", "ThingScream", "ThingGasp", "ThingCaught"),
		order = { "Body", "Eyes", "Lids", "WingL", "WingR", "LegL", "LegR" },
		joints = {
			Body = { at = V(0, 1.3, 0) }, Eyes = { parent = "Body", at = V(0, eye[1], eye[2]) }, Lids = { parent = "Body", at = V(0, eye[1], eye[2]) },
			WingL = { parent = "Body", at = V(side, high, front) }, WingR = { parent = "Body", at = V(-side, high, front) }, LegL = { at = WALKER.LegL }, LegR = { at = WALKER.LegR },
		},
		plain = {
			Body = { { size = V(2.4, 2.8, 1.6), at = V(0, 2.6, 0), color = color } }, Lids = {},
			Eyes = { { size = V(0.6, 0.7, 0.3), at = V(0.42, 2.6, 1), color = "FFFFFF" }, { size = V(0.6, 0.7, 0.3), at = V(-0.42, 2.6, 1), color = "FFFFFF" } },
			WingL = { { size = V(0.3, 1.2, 0.3), at = V(1.4, 1.7, 0), color = "202440" } }, WingR = { { size = V(0.3, 1.2, 0.3), at = V(-1.4, 1.7, 0), color = "202440" } },
			LegL = { { size = V(0.4, 1.3, 0.8), at = V(0.42, 0.65, 0.1), color = "E03A30" } }, LegR = { { size = V(0.4, 1.3, 0.8), at = V(-0.42, 0.65, 0.1), color = "E03A30" } },
		},
	}
end
local function own(talk: string, yell: string?): { [string]: { any } }
	return voices(talk, yell or "ThingScream", "ThingGasp", "ThingCaught")
end
thing("Pizza", "FFC933", { 2.85, 0.2 }, { 0.9 })
thing("Burger", "C68A4E", { 2.85, 1.38 }, { 1.4 }, { pitch = 0.85, trail = "5FDB4E" })
thing("Donut", "F29BB2", { 3.47, 0.55 }, { 1.4, 2.5 }, { pitch = 1.1, rolls = 1.35 })
thing("Banana", "FFE14A", { 2.75, 0.86 }, { 0.62 }, { pitch = 1.05 })
thing("Taco", "F0B040", { 2.3, 0.6 }, { 1.3, 1.9 }, { pitch = 1.1, trail = "5FDB4E" })
thing("Cake", "F1ECE0", { 2.2, 0.98 }, { 1.1 }, { pitch = 0.95 })
thing("IceCream", "F9D8E0", { 3.1, 1.05 }, { 1 }, { pitch = 1.12 })
thing("Cheese", "FFC933", { 2.22, 0.78 }, { 1.25 }, { pitch = 1.08 })
thing("Coffee", "6B4226", { 2.75, 0.95 }, { 1 }, { pitch = 1.3 })
thing("Phone", "2B2440", { 2.75, 0.3 }, { 1.05 }, { sounds = own("PhoneRing", "PhoneRing"), trail = "7FE6FF" })
thing("Toilet", "F4F9FF", { 3.3, -0.3 }, { 1, 2.6, -0.7 }, { pitch = 0.8, sounds = own("ToiletFlush", "ToiletFlush"), trail = "7FC8F2" })
thing("Money", "4E9A57", { 2.65, 1 }, { 1.3 }, { sounds = own("CoinJingle") })
thing("Diamond", "7FE6FF", { 2.7, 1.4 }, { 1.4, 2.6 }, { pitch = 1.25, sounds = own("CoinJingle"), glow = "7FE6FF" })
thing("Sock", "E03A30", { 2.75, 0.72 }, { 0.75 }, { pitch = 1.15, trail = "FFFFFF" })
thing("Homework", "F1ECE0", { 2.7, 0.52 }, { 1.15 }, { pitch = 0.9 })
thing("Fish", "F5772A", { 2.85, 1.1 }, { 1.05 }, { pitch = 1.2, trail = "7FC8F2" })
thing("Balloon", "F0455A", { 2.75, 0.86 }, { 1.2 }, { pitch = 1.4, trail = "FFFFFF" })
thing("Football", "F4F6F8", { 2.75, 0.86 }, { 1.2 }, { pitch = 0.95, rolls = 1.3 })
thing("Magnet", "D93A3A", { 4.05, 0.72 }, { 1.88, 2.7 }, { pitch = 0.8, trail = "B8C4CC" })
Art.Magnet.joints.LegL.at = V(1.35, 1.3, 0)
Art.Magnet.joints.LegR.at = V(-1.35, 1.3, 0)
-- own: these came with their own eyes, arms and legs, modelled where they belong.
thing("Pumpkin", "F5882A", { 2.75, 0.6 }, { 1.05 }, { own = true, pitch = 0.95, glow = "FFC933" })
thing("Piano", "2B2440", { 2.75, 0.8 }, { 1.05 }, { own = true, pitch = 0.7, trail = "F4F9FF" })
thing("Train", "C4332B", { 2.75, 1.02 }, { 1.05 }, { own = true, pitch = 0.75, trail = "B8C4CC" })
thing("Potato", "C79A5B", { 2.55, 1.12 }, { 1.45, 2.15 }, { own = true, pitch = 1.1, glow = "FFC933" })
thing("NestEgg", "F4EBD0", { 2.85, 1.24 }, { 1.32, 2.1 }, { own = true, pitch = 1.5 }) -- its eyes are two drops of ink, so it has no lids
beast("Unicorn", "F4F9FF", { eye = { 3.2, 2.06 }, head = { 2, 1.1 }, tail = { 2, -1.35 }, without = { "TailTip" }, legs = { 1.2, 0.65, 0.75, 0.65, -0.9 }, awake = 1.05, pitch = 1.3, sounds = own("ThingMumble") })
thing("Teddy", "A8703F", { 2.98, 1.05 }, { 0.95, 2.05 }, { own = true, pitch = 1.2 }) -- buttons do not blink
beast("ToyCar", "E03A30", { eye = { 1.45, 1.98 }, head = { 1.5, 1 }, tail = { 1.5, -1.9 }, without = { "Head", "Lids", "Tail", "TailTip" }, legs = { 0.52, 1.4, 1.05, 1.4, -1.19 }, pitch = 1.4, sounds = own("ThingMumble") }) -- four wheels on their axles

thing("LuckyBlock", "FFC933", { 2.84, 1.08 }, { 1.5, 2 }, { own = true, pitch = 1.3 })
thing("Umbrella", "3E9C96", { 2.5, 0.44 }, { 0.22, 1.75 }, { own = true, pitch = 1 })
Art.Umbrella.grip = 0.5 -- carried by its handle, not by its skirt
Art.Umbrella.order = { "Body", "Eyes", "Lids", "WingL", "WingR" } -- its hook is all it stands on
thing("Star", "FFC933", { 2.5, 0.88 }, { 1.18, 1.85 }, { own = true, pitch = 1.5, trail = "FFF4D3", glow = "FFE9A0" })
thing("Crown", "F2B630", { 2.16, 1.3 }, { 1.4, 1.85 }, { own = true, pitch = 0.9 })

-- Stand-ins until they have models, see "Wave 7 in detail" in docs/plans/MORE_WORDS.md.
thing("Trophy", "F2B630", { 2.5, 0.95 }, { 1.2, 2 }, { own = true, pitch = 1 })
beast("Turtle", "6B8E4E", { eye = { 2.1, 2.5 }, head = { 1.6, 1.5 }, tail = { 1.1, -2 }, without = { "TailTip" }, shell = true, legs = { 0.9, 1.2, 1, 1.2, -1.4 }, pace = 1.3, pitch = 0.6, sounds = voices("ThingMumble", "ThingGasp", "ProblemYawn", "ThingMumble") })
thing("TreasureMap", "D9C08C", { 2.18, 0.21 }, { 1, 1.7 }, { own = true, pitch = 0.8 })
thing("Chest", "B5793A", { 2.2, 0.64 }, { 1.5, 1.6 }, { own = true, pitch = 0.7, trail = "FFC933" }) -- what is under the cross of the map
beast("RobotDog", "8FD9C0", { eye = { 2.9, 2 }, head = { 2.3, 1 }, tail = { 2.2, -1.5 }, without = { "TailTip" }, legs = { 1.3, 0.7, 0.85, 0.7, -1.1 }, wag = true, awake = 0.6, trail = "8FD9C0", sounds = voices("RobotBeep", "DogBarkTin", "RobotCharge", "RobotBeep") })
Art.RobotDog.sounds.Warn, Art.RobotDog.sounds.Low, Art.RobotDog.sounds.Fetch = { "DogBarkTin", 1, 140 }, { "DogWhine", 0.8, 90 }, { "RobotBeep", 0.8, 90 }
Art.RobotDog.sounds.Wind = { "DogWind", 0.9, 80 }
-- The fifth one: made for it, so it is not played lower like the borrowed voices.
Art.Turtle.sounds.Salad = { "SnackCrunch", 0.7, 60 }
Art.Turtle.sounds.Gasp, Art.Turtle.sounds.Peep, Art.Turtle.sounds.Step = { "TurtlePop", 0.9, 110, 1, true }, { "TurtlePop", 0.4, 60, 1, true }, { "TurtleStep", 0.5, 70, 1, true }

return Art
