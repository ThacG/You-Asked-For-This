--!strict
-- The shapes behind two kinds of looks: footprints (Steps) and what flies into the air (Cheer). Only data and sums. Names, prices and
-- colours are in Shop, src/common/client/FlairShow draws them in the world, Icons on the cards.
local Flair = {}

-- One piece of a footprint in studs, looking forward: x to the right, z ahead, how wide, how long, turned by degrees, and round or not.
export type Bit = { number | boolean }
Flair.Steps = {
	StepsMud = { { 0, 0.2, 0.52, 0.72 }, { 0, -0.46, 0.44, 0.34 } },
	StepsDuck = { { 0, 0.2, 0.13, 0.62 }, { -0.24, 0.14, 0.13, 0.6, -28 }, { 0.24, 0.14, 0.13, 0.6, 28 }, { 0, 0.06, 0.6, 0.4 }, { 0, -0.3, 0.13, 0.36 } },
	StepsNotes = { { 0, 0, 0.85, 0.85, 7 } },
	StepsPaw = { { 0, -0.15, 0.55, 0.55, 0, true }, { -0.32, 0.24, 0.24, 0.24, 0, true }, { 0, 0.38, 0.26, 0.26, 0, true }, { 0.32, 0.24, 0.24, 0.24, 0, true } },
	StepsRings = { { 0, 0.4, 0.42, 0.1 }, { 0.35, 0.2, 0.42, 0.1, 60 }, { 0.35, -0.2, 0.42, 0.1, 120 }, { 0, -0.4, 0.42, 0.1 }, { -0.35, -0.2, 0.42, 0.1, 60 }, { -0.35, 0.2, 0.42, 0.1, 120 } },
	StepsDino = { { 0, -0.2, 0.6, 0.5, 0, true }, { 0, 0.35, 0.2, 0.7 }, { -0.35, 0.22, 0.2, 0.6, -32 }, { 0.35, 0.22, 0.2, 0.6, 32 } },
	StepsStar = { { 0, 0, 0.62, 0.62 }, { 0, 0, 0.62, 0.62, 45 } },
} :: { [string]: { Bit } }

Flair.Stride = 3.4 -- studs from one print to the next
Flair.Side = 0.6 -- how far each foot is from the middle
Flair.Scale = 1.6 -- how much bigger than the drawing above, so that it can be read from standing height
Flair.Rim = 0.16 -- studs of a pale or dark edge around it, or brown would be lost on a brown floor
Flair.Lasts = 4 -- seconds. Too short to find the way by it
Flair.Most = 48 -- prints at once on a good computer, the oldest go first
Flair.Reach = 90 -- studs from the camera

-- count: bits, up and out: how fast they start, fall: how fast they come down again, lasts: seconds, size and shape of one of them.
-- from: how high above the middle of the body they begin. colors: more than the two in the shop.
export type Cheer = { count: number, up: number, out: number, fall: number, lasts: number, size: { number }, shape: string, material: string, clear: number?, from: number?, colors: { string }? }
Flair.Cheers = {
	CheerPaper = { count = 26, up = 15, out = 7, fall = 20, lasts = 2.2, size = { 0.3, 0.05, 0.42 }, shape = "Block", material = "SmoothPlastic", colors = { "FF8AA8", "65D8F5", "FFE27A", "8FE0A8", "FFFFFF" } },
	CheerStars = { count = 14, up = 13, out = 8, fall = 16, lasts = 2, size = { 0.32, 0.32, 0.32 }, shape = "Block", material = "Neon", colors = { "FFD24A", "FFF1B0" } },
	CheerBubbles = { count = 16, up = 3.5, out = 3, fall = -1, lasts = 3.2, size = { 0.5, 0.5, 0.5 }, shape = "Ball", material = "SmoothPlastic", clear = 0.55, colors = { "D8F4FF", "FFD9F0", "E4FFE0" } },
	CheerCoins = { count = 20, up = 18, out = 6, fall = 34, lasts = 1.7, size = { 0.09, 0.5, 0.5 }, shape = "Cylinder", material = "Metal" },
	CheerSnow = { count = 28, up = 1, out = 4.5, fall = 3, lasts = 3, size = { 0.2, 0.2, 0.2 }, shape = "Ball", material = "SmoothPlastic", from = 6 },
	CheerRocket = { count = 32, up = 6, out = 13, fall = 9, lasts = 2, size = { 0.16, 0.16, 0.6 }, shape = "Block", material = "Neon", from = 7, colors = { "FF7AC8", "7AE0FF", "FFE27A", "B08CFF" } },
} :: { [string]: Cheer }
Flair.Rest = 3 -- seconds between two cheers of one player

-- The colours of a cheer. item: its row in the shop
function Flair.colors(id: string, item: { [string]: any }): { string }
	local cheer = Flair.Cheers[id]
	return cheer and cheer.colors or { item.color, item.color2 }
end

-- Which way bit number i of a cheer sets off: x, y and z in studs a second. Spread evenly, so it looks alike for everybody without a word
-- from the server.
function Flair.start(cheer: Cheer, i: number): (number, number, number)
	local turn, share = i * 2.4, (i - 0.5) / cheer.count -- 2.4: the golden angle, so that no two go the same way
	local out = cheer.out * (0.45 + 0.55 * math.sqrt(share))
	return math.cos(turn) * out, cheer.up * (1 - 0.35 * share), math.sin(turn) * out
end

-- Where it is after t seconds, seen from where it began.
function Flair.at(cheer: Cheer, i: number, t: number): (number, number, number)
	local x, y, z = Flair.start(cheer, i)
	return x * t, y * t - cheer.fall * t * t / 2, z * t
end

return Flair
