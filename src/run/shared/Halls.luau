--!strict
-- The tall halls of the prison, school, station, hospital and mansion: what stands where, the numbers of their small rules and the rules
-- themselves. No parts and no players in here, so the suite "halls" tests it without Studio. Server: Maps/Halls and HallActs.
-- Coordinates of a hall: u runs along the back wall (0 is the middle), v from the back wall to the front (0 to 80).
local Halls = {}

Halls.Size = 80
Halls.Tall = 44
Halls.Gallery = 12 -- how high its floor is
Halls.Deep = 9 -- how far it comes out of the back wall
Halls.Run = 22 -- length of a stair
Halls.Front = 9.85 -- the edge of the gallery, where the stairs begin: the plan keeps a gap from the wall and between pieces
Halls.StairAt = 34.8 -- u of the two stairs
Halls.Wide = 9 -- their width
Halls.Reach = 9 -- how close a prompt is used
Halls.Patience = 0.6 -- between two presses by the same player
-- The double staircase of the mansion, in front of the middle of the gallery: two flights swing up to a landing, then one goes on up the middle to the gallery.
-- split: v where the lower flights meet the landing, turn: where the upper one leaves it, front: v of the lowest step
Halls.Grand = { wide = 34, middle = 14, lower = 7.5, landing = 6, split = 22, turn = 18, front = Halls.Front + 26 }

-- A piece: { kind, u, v, quarter turns (0 faces the front) }. All of them are placed, none is left to chance.
local function mirrored(list: { { any } }, kind: string, u: number, v: number, turn: number?)
	table.insert(list, { kind, -u, v, turn and (4 - turn) % 4 or 0 })
	table.insert(list, { kind, u, v, turn or 0 })
end

local function pieces(bay: string, stair: string, wide: boolean): { { any } }
	local list: { { any } } = {}
	for _, u in if wide then { 30.7 } else { 6.57, 19.71, 32.85 } do
		mirrored(list, bay, u, 5.15)
	end
	mirrored(list, stair, Halls.StairAt, Halls.Front + Halls.Run / 2)
	return list
end

local function prison(): { { any } }
	local list = pieces("CellInside", "YardStair", false)
	table.insert(list, { "GuardTower", 0, 40, 0 })
	table.insert(list, { "MessTable", 0, 58, 0 })
	table.insert(list, { "VisitBooth", 0, 70, 2 })
	mirrored(list, "WeightBench", 30, 37)
	mirrored(list, "LaundryCart", 30, 70)
	return list
end

local function school(): { { any } }
	local list = pieces("SchoolBay", "GymStair", true)
	table.insert(list, { "GymStage", 0, 9.65, 0 })
	mirrored(list, "BasketHoop", 35, 48.7, 3)
	mirrored(list, "ClimbRope", 16, 30)
	mirrored(list, "SchoolLocker", 15, 24)
	table.insert(list, { "BallCart", 0, 42, 0 })
	table.insert(list, { "GymMat", 0, 51, 0 })
	table.insert(list, { "VaultingBox", 0, 59, 0 })
	table.insert(list, { "GymBleachers", 0, 24, 0 })
	table.insert(list, { "GymLocker", -33.5, 76, 2 })
	table.insert(list, { "TrophyCase", 33.5, 76, 2 })
	mirrored(list, "WallBars", 38.6, 38.2, 3)
	return list
end

local function station(): { { any } }
	local list = pieces("HallBay", "DeckStair", false)
	table.insert(list, { "ReactorColumn", 0, 40, 0 })
	table.insert(list, { "HoloTable", 0, 63, 0 })
	table.insert(list, { "PilotDesk", 0, 75, 2 })
	mirrored(list, "GreenShelf", 36, 46, 3)
	mirrored(list, "SleepPod", 35, 74, 2)
	mirrored(list, "SuitLocker", 36, 35, 3)
	return list
end

local function mansion(): { { any } }
	local list = pieces("HallBay", "ManorStair", false)
	table.insert(list, { "GrandStair", 0, Halls.Front + 13, 0 })
	table.insert(list, { "PipeOrgan", 0, 75, 2 })
	mirrored(list, "BigFireplace", 36.5, 44, 3)
	mirrored(list, "ArmourStand", 31, 76, 2)
	mirrored(list, "CandleStand", 22, 40)
	mirrored(list, "CandleStand", 8, 62)
	return list
end

local function hospital(): { { any } }
	local list = pieces("HallBay", "WardStair", false)
	table.insert(list, { "RoundReception", 0, 40, 0 })
	table.insert(list, { "TubeStation", 0, 66, 0 })
	table.insert(list, { "FloorSign", 0, 57, 0 })
	mirrored(list, "WaitingSofa", 36, 46, 3)
	mirrored(list, "RoundPlanter", 34, 73)
	mirrored(list, "WheelBed", 22, 19, 0)
	mirrored(list, "DripStand", 16, 36)
	return list
end

export type Fall = { kind: string, u: number, v: number, high: number, drop: number, reach: number, crush: number, w: number, d: number, lever: { number }, bounce: boolean?, what: string, action: string, knocks: number?, stun: number? }
export type Hall = { name: string, landmark: string, pieces: { { any } }, models: { string }, fall: Fall, rule: string, [string]: any }

Halls.List = {
	Prison = {
		name = "CELL BLOCK", landmark = "GuardTower", rule = "Search", pieces = prison(),
		models = { "GuardTower", "CellFront", "CellInside", "CatwalkRail", "YardStair", "BarWindow", "MessTable", "WeightBench", "VisitBooth", "LaundryCart", "HornLamp", "TowerLever", "Door", "Lamp" },
		-- the lamp of the tower comes off its front edge
		fall = { kind = "TowerLamp", u = 0, v = 53, high = 30, drop = 30, reach = 8, crush = 3, w = 6, d = 6, lever = { 26, 7 }, what = "Lamp cable", action = "Cut it" },
		-- the spot walks a circle round the tower: once round in period seconds, caught after dwell, a horn that rest seconds cannot repeat
		round = 25, period = 16, radius = 7, dwell = 1, loud = 130, rest = 6, off = 30, blind = 2, again = 8, hurts = 12,
	},
	School = {
		name = "GYM", landmark = "GymStage", rule = "Basket", pieces = school(),
		models = { "GymStage", "PaperDino", "BasketHoop", "WallBars", "ClimbRope", "GymBleachers", "VaultingBox", "GymMat", "ScoreBoard", "TrophyCase", "GymLocker", "BallCart", "GymStair" },
		fall = { kind = "PaperDino", u = 0, v = 11, high = 12, drop = 0.5, reach = 10, crush = 0, -- it bursts apart, and its stage stays
			 w = 18, d = 10, lever = { -26, 6 }, what = "Guy rope", action = "Let go" },
		balls = { { -10, 36 }, { 9, 45 }, { -18, 52 }, { 20, 33 }, { 4, 64 } }, -- u, v
		hoops = { { -35.6, 48.7 }, { 35.6, 48.7 } }, near = 6, far = 36, aim = 0.97, -- cosine of the widest miss
		flight = 1.1, settle = 2, bell = 60, gone = 8, ward = 62, hurts = 12,
	},
	Station = {
		name = "OBSERVATION DECK", landmark = "ReactorColumn", rule = "Grip", pieces = station(),
		models = { "ReactorColumn", "PlanetWindow", "DeckRail", "DeckStair", "HangingSatellite", "HoloTable", "PilotDesk", "GreenShelf", "SleepPod", "SuitLocker", "PipeRun", "GripBar", "RingPlanet", "SpaceRocks" },
		fall = { kind = "HangingSatellite", u = 0, v = 56, high = 30, drop = 30, reach = 12, crush = 8, w = 24, d = 14, lever = { -26, 6 }, what = "Cable winch", action = "Let go" },
		-- low bars pull up to the gallery, high bars along the glass pull sideways to the next one
		bars = { { -24, 9.6, 5 }, { 24, 9.6, 5 }, { -24, 1, 14 }, { -8, 1, 14 }, { 8, 1, 14 }, { 24, 1, 14 } }, -- u, v, y
		pull = 1.2, hurts = 15,
	},
	Hospital = {
		name = "ATRIUM", landmark = "RoundReception", rule = "Post", pieces = hospital(),
		models = { "RescueHelicopter", "GlassDome", "HeartModel", "RoundReception", "TubeStation", "WaitingSofa", "RoundPlanter", "WheelBed", "DripStand", "GlassRail", "WardDoor", "FloorSign", "WardStair" },
		fall = { kind = "HeartModel", u = 0, v = 40, high = 22, drop = 16, reach = 9, crush = 0, w = 14, d = 11, lever = { 26, 6 }, bounce = true, what = "Ribbon", action = "Untie it" },
		send = 20, hurts = 8,
	},
	Mansion = {
		name = "ENTRANCE HALL", landmark = "GrandStair", rule = "Manners", pieces = mansion(),
		models = { "GrandStair", "GrandChandelier", "TallClock", "BigFireplace", "ArmourStand", "EyePortrait", "Eyes", "MirrorFrame", "PipeOrgan", "CandleStand", "MoonWindow", "BellPull", "OldRail", "ManorStair", "GrandRug", "OldRib" },
		-- it hangs over the lowest steps and lands without breaking them
		fall = { kind = "GrandChandelier", u = 0, v = 42, high = 24, drop = 24, reach = 10, crush = 0, w = 20, d = 20, lever = { 26, 7 }, what = "Chandelier rope", action = "Knock", knocks = 3, stun = 6 },
		-- the bell pull at u, v: once in wait seconds for everybody. lit: seconds of candles, hunters outside a circle of ward. dark: seconds without
		bell = { 12, 12.5 }, wait = 60, lit = 20, dark = 20, ward = 62, hurts = 12,
	},
} :: { [string]: Hall }

-- The great role of a place for Themes. A hall that is wide against its back wall has no openings there, see "clear" in Maze.
function Halls.role(id: string): any
	local row = Halls.List[id]
	return { name = row.name, clear = true, fixed = true, great = row.pieces }
end

-- Are all the models of a hall here? Outside Studio a hall stays the old room until they are.
function Halls.ready(id: string, has: (string) -> boolean): boolean
	for _, name in Halls.List[id].models do
		if not has(name) then
			return false
		end
	end
	return true
end

local DIRS = { [0] = { 0, 1 }, { 1, 0 }, { 0, -1 }, { -1, 0 } }

-- box: the hall in map space. back: the way its back wall looks, see Maze. Mirrored for side walls, as Maze does with the pieces.
function Halls.point(box: any, back: number, u: number, v: number): (number, number)
	local way = DIRS[back]
	if way[1] ~= 0 then
		u = -u
	end
	return box.x + way[1] * (v - 40) + way[2] * u, box.z + way[2] * (v - 40) + way[1] * u
end

function Halls.from(box: any, back: number, x: number, z: number): (number, number)
	local way, dx, dz = DIRS[back], x - box.x, z - box.z
	local u, v = way[2] * dx + way[1] * dz, way[1] * dx + way[2] * dz + 40
	return if way[1] ~= 0 then -u else u, v
end

-- How far from the middle a lower flight of the double staircase is on its step with this height. The solids in Furniture and the model follow it.
function Halls.sway(up: number): number
	return 10.75 + 2.5 * math.sin(math.pi * (6.5 - up) / 6)
end

-- How high the floor is at a place in the hall: the gallery, the steps of the two stairs, or the ground.
function Halls.height(u: number, v: number, id: string?): number
	local side = math.abs(u)
	if side > 39.5 or v < 0 then
		return 0
	elseif v <= Halls.Front or (id == "School" and side <= 22 and v <= 18.65) then -- the stage is deeper than the gallery
		return Halls.Gallery
	elseif id == "Mansion" and side <= Halls.Grand.wide / 2 and v <= Halls.Grand.front then
		local grand, half = Halls.Grand, Halls.Grand.landing
		if v > grand.split then
			local up = math.clamp(math.ceil((grand.front - v) / ((grand.front - grand.split) / half)), 1, half)
			return if math.abs(side - Halls.sway(up)) <= grand.lower / 2 then up else 0
		end
		return if v > grand.turn or side > grand.middle / 2 then half else half + math.clamp(math.ceil((grand.turn - v) / ((grand.turn - Halls.Front) / half)), 1, half)
	elseif v <= Halls.Front + Halls.Run and math.abs(side - Halls.StairAt) <= Halls.Wide / 2 then
		return math.clamp(math.ceil((Halls.Front + Halls.Run - v) / (Halls.Run / Halls.Gallery)), 1, Halls.Gallery)
	end
	return 0
end

-- May this press count? Every prompt of a hall asks here.
function Halls.may(person: { alive: boolean, busy: boolean, distance: number }, reach: number, now: number, readyAt: number): boolean
	return person.alive and not person.busy and person.distance <= reach + 3 and now >= readyAt
end

-- The manners of the mansion ---------------------------------------------------------------------------------------

export type Manners = { ready: number, lit: number, dark: number } -- the times until which
function Halls.manners(): Manners
	return { ready = 0, lit = 0, dark = 0 }
end

-- May the bell be pulled now? If so the candles are lit, and the bell rests for everybody.
function Halls.pull(row: any, house: Manners, now: number): boolean
	if now < house.ready or now < house.dark then
		return false
	end
	house.ready, house.lit = now + row.wait, now + row.lit
	return true
end

-- Something in the hall broke. True if the candles were not out already.
function Halls.broke(row: any, house: Manners, now: number): boolean
	local fresh = now >= house.dark
	house.dark, house.lit = now + row.dark, 0
	return fresh
end

function Halls.candles(house: Manners, now: number): "Lit" | "Dark" | "Normal"
	return if now < house.dark then "Dark" elseif now < house.lit then "Lit" else "Normal"
end

-- One more knock on a rope: how many there have been, and whether that was the last one it needed.
function Halls.knock(count: number, need: number): (number, boolean)
	return count + 1, count + 1 >= need
end

-- Is this spot of the map in the hall, its walls included?
function Halls.inside(box: any, x: number, z: number): boolean
	return math.abs(x - box.x) <= box.w / 2 + 1 and math.abs(z - box.z) <= box.d / 2 + 1
end

-- The searchlight ---------------------------------------------------------------------------------------------------

function Halls.spot(row: any, time: number): (number, number) -- u, v of the middle of the light on the floor
	local turn = time / row.period * math.pi * 2
	return math.cos(turn) * row.round, 40 + math.sin(turn) * row.round
end

export type Watch = { inside: { [any]: number }, quiet: number, off: number }
function Halls.watch(): Watch
	return { inside = {}, quiet = 0, off = 0 }
end

-- people: who stands where, { [who] = { u, v, high } }. Returns who set off the horn, or nil.
function Halls.search(row: any, watch: Watch, now: number, people: { [any]: { number } }): any
	if now < watch.off then
		table.clear(watch.inside)
		return nil
	end
	local u, v = Halls.spot(row, now)
	for who in watch.inside do
		if not people[who] then
			watch.inside[who] = nil
		end
	end
	local caught: any = nil
	for who, at in people do
		if (at[1] - u) ^ 2 + (at[2] - v) ^ 2 < row.radius ^ 2 and at[3] < 3 then
			watch.inside[who] = watch.inside[who] or now
			if now - watch.inside[who] >= row.dwell and now >= watch.quiet then
				caught, watch.quiet = who, now + row.rest
			end
		else
			watch.inside[who] = nil
		end
	end
	return caught
end

-- The baskets ------------------------------------------------------------------------------------------------------

-- Does a ball kicked from (u, v) along (du, dv) go through a hoop?
function Halls.shot(row: any, u: number, v: number, du: number, dv: number): number?
	local long = math.sqrt(du * du + dv * dv)
	if long < 0.01 then
		return nil
	end
	for i, hoop in row.hoops do
		local x, z = hoop[1] - u, hoop[2] - v
		local far = math.sqrt(x * x + z * z)
		if far >= row.near and far <= row.far and (x * du + z * dv) / (far * long) >= row.aim then
			return i
		end
	end
	return nil
end

return Halls
