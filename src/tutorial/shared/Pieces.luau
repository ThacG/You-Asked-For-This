--!strict
-- Plain stand-ins for everything on the course, until ReplicatedStorage.CoursePieces has a model of the same name. Every one fits into the
-- size it has in Course. A model lies the way it stands there: +X towards the capsule, +Z towards the open front, and what moves by itself
-- (WindUpDinosaur, Mug, Flag) looks to +Z.
export type Bit = {
	at: Vector3, size: Vector3, color: string, -- at: its middle, measured from the middle of the underside of the whole thing
	name: string?, -- parts with a name move: Key and Wheel of the toy, Dome of the bell, Light of the pad
	shape: string?, turn: Vector3?, material: string?, light: number?, -- shape: Ball, Cylinder or Wedge. A cylinder lies along x. turn: in degrees. light: how far it shines
}
local V = Vector3.new
local CARD, DARK, WHITE, GOLD, RED, INK = "C79A66", "9A6E42", "F6EEDC", "F2B632", "C8402F", "2A2438"

local function bit(x: number, y: number, z: number, w: number, h: number, d: number, color: string, more: { [string]: any }?): Bit
	local new: any = { at = V(x, y, z), size = V(w, h, d), color = color }
	for key, value in more or {} do
		new[key] = value
	end
	return new
end
local UP = V(0, 0, 90) -- stands a cylinder up
local function round(x: number, y: number, z: number, wide: number, high: number, color: string, more: { [string]: any }?): Bit
	local new = bit(x, y, z, high, wide, wide, color, more)
	new.shape, new.turn = "Cylinder", UP
	return new
end
local function disc(x: number, y: number, z: number, wide: number, deep: number, color: string): Bit -- a coin that looks to the front
	return bit(x, y, z, deep, wide, wide, color, { shape = "Cylinder", turn = V(0, 90, 0) })
end

local Pieces: { [string]: { Bit } } = {}

local function shelf(name: string, wide: number, color: string)
	local list = { bit(0, 4.5, -1.7, wide, 9, 0.6, color), bit(-wide / 2 + 0.3, 4.5, 0, 0.6, 9, 4, color), bit(wide / 2 - 0.3, 4.5, 0, 0.6, 9, 4, color), bit(0, 0.4, 0, wide, 0.8, 4, color), bit(0, 8.7, 0, wide, 0.6, 4, color) }
	for row, y in { 0.8, 3.4, 6 } do
		if row > 1 then
			table.insert(list, bit(0, y - 0.2, 0.2, wide - 1, 0.4, 3.4, WHITE))
		end
		local count = math.floor((wide - 2) / 1.8)
		for i = 1, count do
			table.insert(list, round((i - (count + 1) / 2) * 1.8, y + 0.8, 0.6, 1.3, 1.6, if row == 2 then GOLD else RED))
		end
	end
	Pieces[name] = list
end
shelf("ShelfBlue", 10, "3F6FC0")
shelf("ShelfGreen", 10, "5E9B3C")
shelf("ShelfPurple", 8, "8B53B5")

local function books(name: string, high: number, deep: number, colors: { string })
	local list = {}
	local long = 35 / #colors
	for i, color in colors do
		local z = (i - (#colors + 1) / 2) * long
		table.insert(list, bit(0, high / 2, z, deep - 0.6, high - 0.8, long - 0.7, WHITE))
		table.insert(list, bit(0, 0.25, z, deep, 0.5, long - 0.3, color))
		table.insert(list, bit(0, high - 0.25, z, deep, 0.5, long - 0.3, color))
		table.insert(list, bit(-deep / 2 + 0.25, high / 2, z, 0.5, high, long - 0.3, color))
	end
	Pieces[name] = list
end
books("BookRow", 3, 5, { "4E63A8", "B0473A", "3F7F78" })
books("BookRowHigh", 4.5, 6, { "8E4A3C", "5C6FB5", "7A5594", "4C7D52" })

local function crate(name: string, w: number, h: number, d: number)
	local list = { bit(0, h / 2, 0, w - 0.5, h - 0.4, d - 0.5, "B98148") }
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			table.insert(list, bit(x * (w / 2 - 0.3), h / 2, z * (d / 2 - 0.3), 0.6, h, 0.6, DARK))
		end
	end
	for _, y in { 0.3, h - 0.3 } do
		table.insert(list, bit(0, y, 0, w - 0.1, 0.6, d - 0.1, DARK))
	end
	Pieces[name] = list
end
crate("CrateMiddle", 5, 5, 5)
crate("CrateSide", 7, 6, 5.2)

local function ring(size: number): { Bit } -- painted dashes
	local list = {}
	for i = 1, 20 do
		local turn = i / 20 * math.pi * 2
		table.insert(list, bit(math.cos(turn) * (size - 0.5) / 2, 0.05, math.sin(turn) * (size - 0.5) / 2, size * 0.09, 0.1, 0.5, WHITE, { turn = V(0, -math.deg(turn) - 90, 0) }))
	end
	return list
end
Pieces.PaintedRing = ring(19) -- the small one. Dress makes it as wide as the course says

Pieces.FrontDesk = { bit(0, 1.9, 0, 13, 3.8, 4.2, "4B3F78"), bit(0, 3.7, 0, 14, 0.6, 5, WHITE), bit(0, 0.5, 0.2, 13.4, 0.5, 4.4, GOLD, { material = "Neon", light = 9 }) }
Pieces.Computer = { bit(0, 0.2, 0, 1.6, 0.4, 1.4, WHITE), bit(0, 1.7, 0, 3, 2.6, 1.2, WHITE), bit(0, 1.75, 0.62, 2.5, 1.9, 0.1, "1F3A44"), bit(-0.5, 2, 0.7, 0.3, 0.4, 0.1, "7DF0D0", { material = "Neon" }), bit(0.5, 2, 0.7, 0.3, 0.4, 0.1, "7DF0D0", { material = "Neon" }), bit(0, 1.35, 0.7, 1, 0.2, 0.1, "7DF0D0", { material = "Neon" }) }
Pieces.Bell = { round(0, 0.1, 0, 1.4, 0.2, INK), bit(0, 0.4, 0, 1.1, 0.8, 1.1, GOLD, { shape = "Ball", name = "Dome", material = "Metal" }), round(0, 0.9, 0, 0.25, 0.2, WHITE, { name = "Dome" }) }
Pieces.PlantPot = { round(0, 0.9, 0, 2.4, 1.8, WHITE), bit(0, 3.6, 0, 3.2, 3.2, 3.2, "4E9A4B", { shape = "Ball" }), bit(0.5, 4.9, 0.3, 2.1, 2.1, 2.1, "63B45C", { shape = "Ball" }) }
Pieces.WallClock = { disc(0, 2.5, -0.05, 5, 0.4, GOLD), disc(0, 2.5, 0.08, 4.3, 0.4, WHITE), bit(0, 3.2, 0.29, 0.25, 1.5, 0.02, INK), bit(0.5, 2.5, 0.29, 1.2, 0.25, 0.02, INK) }
Pieces.BossDoor = { bit(0, 5, -0.2, 7, 10, 0.8, DARK), bit(0, 4.6, 0.2, 5.6, 9.2, 0.7, RED), bit(1.9, 4.5, 0.5, 0.4, 0.4, 0.2, GOLD) }
-- Half of a door between two rooms. It hangs from its hinge at 0 along +Z.
Pieces.DoorFlap = { bit(0, 4.5, 2, 0.4, 8.8, 3.9, CARD), bit(0, 4.5, 3.4, 0.5, 2, 0.5, DARK) }
Pieces.Carpet = { bit(0, 0.05, 0, 26, 0.1, 8, "B2352F"), bit(0, 0.07, 3.5, 26, 0.1, 0.4, GOLD), bit(0, 0.07, -3.5, 26, 0.1, 0.4, GOLD) }
Pieces.RopePost = { round(0, 0.15, 0, 1.4, 0.3, GOLD), round(0, 1.8, 0, 0.4, 3.2, GOLD), bit(0, 3.6, 0, 0.8, 0.8, 0.8, GOLD, { shape = "Ball" }) }
Pieces.WallLamp = { bit(0, 1.5, -0.6, 0.8, 2, 0.4, INK), bit(0, 1.5, 0.1, 1.2, 1.6, 1.2, "FFD98A", { material = "Neon", light = 16 }) }

Pieces.Ruler = { bit(0, 0.25, 0, 9, 0.5, 3, GOLD), bit(0, 0.55, 1.2, 8, 0.05, 0.3, INK) }
Pieces.JumpBoard = { bit(0, 4, -0.1, 12, 8, 0.4, DARK), bit(0, 4, 0.1, 11.2, 7.2, 0.3, "353B5E"), disc(1, 6.2, 0.26, 1.3, 0.05, WHITE), bit(0.4, 4.6, 0.26, 0.6, 2.4, 0.05, WHITE, { turn = V(0, 0, -20) }), bit(-0.6, 3, 0.26, 0.5, 2.2, 0.05, WHITE, { turn = V(0, 0, -50) }), bit(1.2, 3.2, 0.26, 0.5, 2, 0.05, WHITE, { turn = V(0, 0, 40) }) }
Pieces.TapeRoll = { round(0, 1.5, 0, 5, 3, "D9B06C"), round(0, 1.52, 0, 3, 2.96, WHITE) }
Pieces.FloorArrow = { bit(-1, 0.05, 0, 4, 0.1, 0.8, WHITE), bit(1.8, 0.05, 0.55, 2, 0.1, 0.7, WHITE, { turn = V(0, 40, 0) }), bit(1.8, 0.05, -0.55, 2, 0.1, 0.7, WHITE, { turn = V(0, -40, 0) }) }
Pieces.FloorStar = { bit(0, 0.05, 0, 2, 0.1, 2, GOLD), bit(0, 0.05, 0, 2, 0.1, 2, GOLD, { turn = V(0, 45, 0) }) }

Pieces.MugStand = { round(0, 1.4, 0, 3.8, 2.8, "7B4FB0"), round(0, 0.3, 0, 4, 0.3, GOLD, { material = "Neon", light = 9 }), round(0, 2.9, 0, 4, 0.2, WHITE) }
Pieces.Mug = { round(0, 0.45, 0, 0.9, 0.9, WHITE), bit(0.55, 0.45, 0, 0.3, 0.5, 0.2, WHITE), bit(0, 0.5, 0.44, 0.4, 0.12, 0.05, INK) }
Pieces.Checkout = { bit(0, 1.7, 0, 10, 3.4, 4, RED), bit(0, 3.6, 0, 10, 0.4, 4, "3A3F4A"), bit(3.6, 3.85, -0.8, 2, 0.3, 1.4, WHITE) }
Pieces.Awning = {}
for i = 1, 10 do
	table.insert(Pieces.Awning, bit((i - 5.5) * 3, 2, 0, 3, 0.4, 4.2, if i % 2 == 0 then WHITE else RED, { turn = V(28, 0, 0) }))
end
Pieces.CardboardCrowd = {}
for i, color in { "5B78B8", "C8724A", "6BA06A" } do
	table.insert(Pieces.CardboardCrowd, bit((i - 2) * 3.8, 2.4, 0, 3, 4.8, 0.3, color))
	table.insert(Pieces.CardboardCrowd, disc((i - 2) * 3.8, 5.9, 0, 2.8, 0.3, if i == 2 then "8A5A3C" else "E9B98F"))
	table.insert(Pieces.CardboardCrowd, bit((i - 2) * 3.8, 5.5, 0.2, 1, 0.2, 0.1, INK))
end

Pieces.Locker = { bit(0, 4, 0, 4, 8, 3.6, "4A6A9E"), bit(0, 6.4, 1.85, 2, 0.3, 0.1, INK), bit(0, 5.8, 1.85, 2, 0.3, 0.1, INK), bit(1.3, 4, 1.9, 0.3, 0.9, 0.2, GOLD) }
Pieces.Flag = { round(-1.3, 3.5, 0, 0.3, 7, WHITE), bit(0.1, 5.8, 0, 2.6, 1.9, 0.15, "65F5BE") }
Pieces.HangingLamp = { round(0, 4.2, 0, 0.2, 3.6, INK), round(0, 1.9, 0, 4.6, 1.2, GOLD), bit(0, 1.3, 0, 2, 1.4, 2, "FFE2A0", { shape = "Ball", material = "Neon", light = 28 }) }
-- 5 wide, 8 high, 9 long. Key turns at its side of the back, the wheels turn around x.
Pieces.WindUpDinosaur = {
	bit(0, 3, -0.4, 3, 3, 4.4, CARD), bit(0, 5.6, 1.6, 2.6, 2.4, 3.2, CARD), bit(0, 4.3, 2.2, 2.2, 0.5, 2.6, DARK, { name = "Jaw" }), bit(0, 4.4, 1.1, 1.8, 2.4, 1.8, CARD),
	bit(-1.32, 6, 2.2, 0.1, 0.8, 0.8, INK), bit(1.32, 6, 2.2, 0.1, 0.8, 0.8, INK), bit(0, 4.66, 2.7, 2.3, 0.35, 1.2, WHITE),
	bit(0, 2.8, -3.4, 1.8, 1.8, 2, CARD), bit(0, 2.6, -4, 1, 1, 1, DARK), bit(1.7, 3.2, 1.3, 0.5, 0.5, 1.2, DARK), bit(-1.7, 3.2, 1.3, 0.5, 0.5, 1.2, DARK),
	bit(0, 7, 0.6, 0.4, 1, 1, "4E9A4B"), bit(0, 6, -0.4, 0.4, 1.2, 1, "4E9A4B"), bit(0, 4.8, -2, 0.4, 1, 1, "4E9A4B"),
	bit(0, 6, -1.3, 0.3, 2.4, 0.3, GOLD, { name = "Key" }), bit(0, 7.3, -1.3, 2.4, 1.2, 0.3, GOLD, { name = "Key" }),
	bit(-1.9, 0.9, 1.2, 0.6, 1.8, 1.8, RED, { shape = "Cylinder", name = "Wheel" }), bit(1.9, 0.9, 1.2, 0.6, 1.8, 1.8, RED, { shape = "Cylinder", name = "Wheel" }),
	bit(-1.9, 0.9, -1.8, 0.6, 1.8, 1.8, RED, { shape = "Cylinder", name = "Wheel" }), bit(1.9, 0.9, -1.8, 0.6, 1.8, 1.8, RED, { shape = "Cylinder", name = "Wheel" }),
}

Pieces.PaintedTrees = { bit(0, 6.5, -0.15, 36, 13, 0.3, "5FA3D6"), bit(0, 1.4, 0.05, 36, 2.8, 0.2, "6FAE58"), disc(8, 10.6, 0.1, 3, 0.2, GOLD), bit(-9, 11, 0.1, 6, 1.6, 0.2, WHITE) }
for _, x in { -13, 12 } do
	table.insert(Pieces.PaintedTrees, bit(x, 4, 0.15, 1.2, 4, 0.2, DARK))
	table.insert(Pieces.PaintedTrees, disc(x, 7.6, 0.18, 6, 0.2, "3F8A46"))
end
for i = 1, 9 do
	table.insert(Pieces.PaintedTrees, bit((i - 5) * 2, 3, 0.2, 0.5, 2.6, 0.2, CARD))
end

Pieces.LunchCapsule = {
	bit(0.4, 6.2, 0, 12, 12.4, 20, "2F5FB0"), bit(0.4, 12.6, 0, 12.2, 0.6, 20, "23488A"), bit(0.4, 14.4, 0, 1.4, 1, 9, GOLD), bit(0.4, 13.4, -4, 1.4, 1.6, 1.2, GOLD), bit(0.4, 13.4, 4, 1.4, 1.6, 1.2, GOLD),
	bit(-5.75, 4.9, 0, 0.6, 9.8, 8.6, "C9D2D8"), bit(-6.1, 4.6, 0, 0.3, 8.8, 7, "FFC873", { material = "Neon", light = 22 }), bit(-6, 9.9, 0, 0.5, 0.5, 5, "65F5BE", { material = "Neon" }),
	bit(-5.8, 6.4, 7.4, 0.3, 3.4, 3.4, WHITE), bit(-6, 6.4, 7.4, 0.2, 2.4, 0.5, RED),
}
Pieces.HomePad = { round(0, 0.15, 0, 10, 0.3, GOLD), round(0, 0.3, 0, 8.6, 0.4, "4B565F"), round(0, 0.45, 0, 6.4, 0.3, "65F5BE", { name = "Light", material = "Neon", light = 14 }) }
Pieces.PencilRest = { bit(-0.8, 1.2, 0, 12, 1.8, 1.8, GOLD), bit(6.2, 1.2, 0, 2, 1.2, 1.2, CARD), bit(-7.4, 1.2, 0, 1.2, 1.8, 1.8, "E68A9A") }

-- Around the course
Pieces.Banner = { bit(0, 4, 0, 44, 7, 0.3, WHITE), bit(0, 7, 0.2, 42, 0.2, 0.1, RED), bit(0, 1, 0.2, 42, 0.2, 0.1, RED) }
Pieces.LanternString = { bit(0, 14, 0, 292, 0.2, 0.2, INK) }
Pieces.Lantern = { bit(0, 3, 0, 5, 5, 5, "FFC56B", { shape = "Ball", material = "Neon", light = 40 }), round(0, 6.2, 0, 1.6, 1, INK), round(0, 0.4, 0, 1.4, 0.6, INK) }
Pieces.DeskPencil = { bit(-3, 3, 0, 46, 5, 5, GOLD), bit(23, 3, 0, 8, 3.6, 3.6, CARD), bit(28, 3, 0, 3, 1.6, 1.6, INK), bit(-28, 3, 0, 4, 5, 5, "E68A9A") }
Pieces.DeskTape = { round(0, 6, 0, 26, 12, "D9B06C"), round(0, 6.1, 0, 15, 11.8, WHITE) }
Pieces.DeskMug = { round(-2, 16, 0, 22, 32, "26263A"), bit(11, 17, 0, 4, 16, 4, "26263A") }
Pieces.DeskBooks = { bit(0, 4, 0, 50, 8, 32, "4E5FA0"), bit(-2, 12.5, 0, 44, 9, 30, "8F4A5E"), bit(1, 21.5, 0, 40, 9, 28, "3F6F72") }
Pieces.DeskLamp = { round(0, 2, 0, 28, 4, GOLD), bit(-6, 28, 0, 3, 50, 3, GOLD, { turn = V(0, 0, 10) }), bit(5, 55, 0, 3, 28, 3, GOLD, { turn = V(0, 0, -70) }), bit(13, 56, 0, 12, 8, 14, INK), bit(13, 51.6, 0, 9, 1, 11, "FFE2A0", { material = "Neon" }) }

-- The box itself. The server's own walls and floors are the stand-in for most of it, so these are only its edges
for name, long in { Reception = 40, Books = 52, Shop = 56, Toys = 52, Yard = 44, Capsule = 48 } do
	Pieces["Wall" .. name] = { bit(0, 15.9, 0.1, long, 0.3, 0.2, WHITE) }
	Pieces["Floor" .. name] = { bit(0, 0.02, 17.8, long, 0.04, 0.3, DARK) }
end
Pieces.DividerA = { bit(0, 12.05, 0, 1.1, 0.1, 14, DARK) }
Pieces.DividerB = Pieces.DividerA
Pieces.DoorTop = { bit(0, 3.05, 0, 1.1, 0.1, 8, DARK) }
Pieces.BoxFront = { bit(0, 13.05, 0, 292, 0.1, 1.1, DARK) }
Pieces.BoxTop = { bit(0, 2.05, 2.75, 292, 0.1, 1.1, DARK) }
Pieces.BoxEndLeft = { bit(0, 4.5, 0, 1, 9, 38, CARD) }
Pieces.BoxEndRight = Pieces.BoxEndLeft
local function window(wide: number, posts: { number }): { Bit }
	local list = { bit(0, 66, 0, wide, 132, 4, "211A38") }
	for _, x in posts do
		table.insert(list, bit(x, 276, 0, 16, 288, 10, "2B2348"))
		table.insert(list, bit(x + 9, 276, 1, 1.6, 288, 5, "6A45E0", { material = "Neon" }))
	end
	return list
end
Pieces.OfficeWindow = window(840, { -410, -150, 130, 410 })
Pieces.OfficeWindowSide = window(520, { -250, -60, 120, 250 })

return Pieces
