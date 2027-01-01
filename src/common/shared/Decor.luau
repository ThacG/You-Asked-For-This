--!strict
-- The decorations from the shop: where each one stands, what of it moves and how. Only numbers and sums, DecorShow on the client draws them.
-- The models are in ReplicatedStorage.DecorPieces, built by scripts/blender/decor. What moves is a model of its own that fits when both stand
-- on the same spot, so every place below is measured from the foot of the whole thing, in studs.
local Decor = {}

export type Move = { kind: "Nod" | "Shake" | "Swing" | "Bird" | "Wax", piece: string, at: { number }? } -- at: what it turns around
export type Row = { spot: "Desk" | "Wall" | "Hand", piece: string, low: number?, back: number?, moves: { Move }? }

Decor.List = {
	MugBoss = { spot = "Hand", piece = "DecorMugBoss" },
	MugDuck = { spot = "Hand", piece = "DecorMugDuck" },
	BobbleBoss = { spot = "Desk", piece = "DecorBobbleBoss", moves = { { kind = "Nod", piece = "DecorBobbleBossHead", at = { 0, 0.68, -0.02 } } } },
	BobbleDuck = { spot = "Desk", piece = "DecorBobbleDuck", moves = { { kind = "Shake", piece = "DecorBobbleDuckHead", at = { 0, 0.76, 0.024 } } } },
	LavaLamp = { spot = "Desk", piece = "DecorLavaLamp", moves = { { kind = "Wax", piece = "DecorLavaBlob" } } },
	DeskPlant = { spot = "Desk", piece = "DecorDeskPlant" },
	FilingCabinet = { spot = "Desk", piece = "DecorFilingCabinet" },
	PosterDuck = { spot = "Wall", piece = "DecorPosterDuck", low = 1.53, back = 0.12 },
	PosterCalm = { spot = "Wall", piece = "DecorPosterCalm", low = 1.53, back = 0.12 },
	CuckooClock = { spot = "Wall", piece = "DecorCuckooClock", low = 0.46, back = 0.4, moves = { { kind = "Swing", piece = "DecorCuckooPendulum", at = { 0, 0.05, 0.19 } }, { kind = "Bird", piece = "DecorCuckooBird" } } },
} :: { [string]: Row }

-- In the capsule, from the middle of its floor, the door towards +Z: on the sill under the window, and over the left cargo shelf, where
-- the sign with the days without an incident hangs otherwise. low: how far the foot is under the middle, back: how far it stands out.
Decor.Desk = { 0, 3.86, -6.3 }
Decor.Wall = { -8.35, 8.75, 6.74 }

Decor.Every = 42 -- seconds from one visit of the bird to the next
Decor.Visit = 5
Decor.Inside = 0.45 -- so far back it is in its house
Decor.Blobs = { { 0, 0.3, 0 }, { -0.14, 0.2, 0.37 }, { 0.15, 0.17, 0.62 }, { -0.04, 0.12, 0.8 }, { 0.08, 0.11, 0.17 } } -- to the side, size, when

-- A head on a spring: pushed every few seconds, then it calms down. Radians. The boss nods, the duck shakes its head.
function Decor.bobble(t: number, calm: boolean): number
	if calm then
		return 0
	end
	local s = t % 7
	return 0.2 * math.exp(-0.75 * s) * math.sin(s * 8.5)
end

-- Radians to the side. Half as far when effects are reduced.
function Decor.swing(t: number, calm: boolean): number
	return (if calm then 0.11 else 0.22) * math.sin(t * math.pi)
end

-- How far the bird is out of its house, 0 to 1. It looks out three times each visit. With reduced effects it just stays out.
function Decor.bird(t: number, calm: boolean): number
	if calm then
		return 1
	end
	local s = t % Decor.Every
	if s >= Decor.Visit then
		return 0
	end
	local call = s / Decor.Visit * 3 % 1
	return math.clamp(math.min(call, 1 - call) * 7, 0, 1)
end

-- Where a blob of wax is: to the side, height and towards you in studs, and its size. It rises, cools down at the top and sinks again.
function Decor.wax(i: number, t: number, calm: boolean): (number, number, number, number)
	local blob = Decor.Blobs[i]
	local turn = (t / (if calm then 60 else 24) + blob[3]) % 1
	local up = 0.5 - math.cos(turn * 2 * math.pi) / 2
	local y = 0.86 + up * 0.6 -- the glass is widest at .9 and narrow at 1.5
	local room = 1 - up * 0.55
	return blob[1] * room + math.sin(t * 0.3 + i) * 0.02, y, math.cos(i * 2.4) * 0.08 * room, blob[2] * (1 - up * 0.15)
end

return Decor
