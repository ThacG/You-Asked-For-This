--!strict
-- All measures of the course: six cardboard rooms in a row in a box on the boss's desk, after assets/previews/Concept_Tutorial_A.png.
-- Every player gets a copy of their own. x runs from the entrance to the capsule, y = 0 is the floor, z = 0 the middle, -z the painted back
-- wall. The server builds what is solid from this, the client puts the looks over it, see Dress. Nothing here has a Roblox part.
local V = Vector3.new

local Course = {}

export type Thing = { piece: string, room: number, at: Vector3, size: Vector3, solid: boolean?, turn: number?, glass: boolean? } -- at: the middle of its underside, from the start of its room. glass: looks that lie on a wall, which the camera turns to glass together with it
export type Wall = { name: string, at: Vector3, size: Vector3, shown: boolean, color: string? } -- at: its middle, in the course

Course.Wide = 36 -- from the back wall to the front rim
Course.Door = { Wide = 8, High = 9 }
Course.High = { Back = 18, Side = 12, Front = 4, Air = 34 } -- Air: how high the invisible edge goes, so nobody jumps off the desk
Course.Ledge = { Z = -21.5, Deep = 6 } -- the edge of the box behind the back wall, where the boss walks, see BossController
Course.Apart = 1400 -- between two copies, further than anybody can see
Course.PerRow = 8

-- floor: what it is painted like. id: see Steps.
Course.Rooms = {
	{ id = "Reception", long = 40, floor = "5B4A86", wall = "7A5FA8" },
	{ id = "Books", long = 52, floor = "6D5A8F", wall = "4A4F7C" },
	{ id = "Shop", long = 56, floor = "D9C7B2", wall = "6C8FC4" },
	{ id = "Dino", long = 52, floor = "4B4763", wall = "5A4F84" },
	{ id = "Yard", long = 44, floor = "57536F", wall = "6FA9C9" },
	{ id = "Capsule", long = 48, floor = "6A5C93", wall = "8A6B52" },
} :: { { id: string, long: number, floor: string, wall: string } }

Course.Starts = {} :: { number }
Course.Long = 0
for i, room in Course.Rooms do
	Course.Starts[i] = Course.Long
	Course.Long += room.long
end

Course.Flag = V(5, 0, 0) -- in every room: where somebody starts, and where the toy sends them back to
Course.Reach = 12 -- how close somebody has to be to use something. The server allows a little more, see LessonService
Course.Grab = 7 -- the same for the chicken, which has to be caught up with first
Course.Ring = { Dino = V(26, 0, 0), Yard = V(22, 0, 0) } -- the middle of both circles, in their room
Course.Mug = V(20, 3, 2) -- where the mug stands at first, in the shop

-- Everything one can walk to or use, measured from the start of its room. The arrow points at these.
Course.Anchors = {
	Carpet = { room = 1, at = V(20, 0, 0) },
	Bell = { room = 1, at = V(24, 4.6, -8) },
	BooksEnd = { room = 2, at = V(32, 0, 0) },
	BooksDoor = { room = 2, at = V(48, 0, 0) },
	Mug = { room = 3, at = Course.Mug + V(0, 0.45, 0) },
	Counter = { room = 3, at = V(41, 4.6, -4) },
	DinoFlag = { room = 4, at = V(46, 0, 0) },
	Hen = { room = 5, at = Course.Ring.Yard },
	Pad = { room = 6, at = V(27, 1, 0) },
} :: { [string]: { room: number, at: Vector3 } }

-- x in its room at which a task that is only about getting somewhere is done.
Course.Lines = { Jump = 29.5, Pass = 42, Carry = 16 } :: { [string]: number }

local function thing(room: number, piece: string, x: number, y: number, z: number, w: number, h: number, d: number, solid: boolean?, turn: number?): Thing
	return { room = room, piece = piece, at = V(x, y, z), size = V(w, h, d), solid = solid, turn = turn }
end

-- piece: its name in ReplicatedStorage.CoursePieces, and in Pieces for the stand-in. A solid one gets a plain invisible box of this size.
Course.Things = {
	thing(1, "FrontDesk", 27, 0, -9, 14, 4, 5, true), thing(1, "Computer", 30, 4, -9, 3, 3, 2), thing(1, "Bell", 24, 4, -8, 1.4, 1, 1.4),
	thing(1, "PlantPot", 36, 0, -14, 3.6, 6, 3.6, true), thing(1, "WallClock", 27, 10, -17.2, 5, 5, 0.6), thing(1, "BossDoor", 10, 0, -17, 7, 10, 1.2),
	thing(1, "Carpet", 20, 0, 0, 26, 0.12, 8), thing(1, "RopePost", 9, 0, -5.5, 1.4, 4, 1.4, true), thing(1, "RopePost", 9, 0, 5.5, 1.4, 4, 1.4, true),
	thing(1, "WallLamp", 17, 9, -17, 1.6, 3, 1.6), thing(1, "WallLamp", 36, 9, -17, 1.6, 3, 1.6),

	thing(2, "BookRow", 14, 0, 0, 5, 3, 35, true), thing(2, "BookRowHigh", 25, 0, 0, 6, 4.5, 35, true), thing(2, "Ruler", 17.6, 3, -11, 9, 0.6, 3, true),
	thing(2, "JumpBoard", 26, 6, -17.2, 12, 8, 0.6), thing(2, "TapeRoll", 45, 0, -14, 5, 3, 5, true), thing(2, "FloorArrow", 36, 0.03, 0, 6, 0.1, 3), thing(2, "FloorArrow", 44, 0.03, 0, 6, 0.1, 3),

	thing(3, "ShelfBlue", 13, 0, -14, 10, 9, 4, true), thing(3, "ShelfGreen", 26, 0, -14, 10, 9, 4, true), thing(3, "ShelfPurple", 50, 0, -14, 8, 9, 4, true),
	thing(3, "MugStand", 20, 0, 2, 4, 3, 4, true), thing(3, "Checkout", 41, 0, -4, 10, 4, 4, true), thing(3, "Awning", 28, 12, -16, 30, 4, 4),
	thing(3, "CardboardCrowd", 38, 0, -17, 12, 8, 0.6), thing(3, "FloorArrow", 11, 0.03, 5, 6, 0.1, 3), thing(3, "FloorArrow", 33, 0.03, 5, 6, 0.1, 3),

	thing(4, "CrateMiddle", 26, 0, 0, 5, 5, 5, true), thing(4, "CrateSide", 26, 0, -15.4, 7, 6, 5.2, true), thing(4, "CrateSide", 26, 0, 15.4, 7, 6, 5.2, true),
	thing(4, "Locker", 7, 0, -15.5, 4, 8, 4, true), thing(4, "PaintedRing", 26, 0.03, 0, 20, 0.1, 20), thing(4, "Flag", 46, 0, -4.5, 3, 7, 1), thing(4, "HangingLamp", 26, 11, 0, 5, 6, 5),

	thing(5, "PaintedRing", 22, 0.03, 0, 26, 0.1, 26), thing(5, "PaintedTrees", 22, 0, -17, 36, 13, 0.6), thing(5, "FloorStar", 8, 0.03, 12, 3, 0.1, 3), thing(5, "FloorStar", 36, 0.03, -13, 3, 0.1, 3),
	thing(5, "FloorArrow", 37, 0.03, 0, 6, 0.1, 3),

	thing(6, "LunchCapsule", 39.5, 0, 0, 13, 15, 20, true), thing(6, "HomePad", 27, 0, 0, 10, 0.6, 10), thing(6, "FloorArrow", 14, 0.03, 0, 6, 0.1, 3),
	thing(6, "PencilRest", 14, 0, -14, 16, 2.4, 2.4, true),

	-- The box itself: what its walls and floors look like. The solid walls are in Course.walls, these lie a hair over them
	thing(1, "WallReception", 20, 0, -18, 40, 18, 0.6), thing(2, "WallBooks", 26, 0, -18, 52, 18, 0.6), thing(3, "WallShop", 28, 0, -18, 56, 18, 0.6),
	thing(4, "WallToys", 26, 0, -18, 52, 18, 0.6), thing(5, "WallYard", 22, 0, -18, 44, 18, 0.6), thing(6, "WallCapsule", 24, 0, -18, 48, 18, 0.6),
	thing(1, "FloorReception", 20, 0, 0, 40, 0.1, 36), thing(2, "FloorBooks", 26, 0, 0, 52, 0.1, 36), thing(3, "FloorShop", 28, 0, 0, 56, 0.1, 36),
	thing(4, "FloorToys", 26, 0, 0, 52, 0.1, 36), thing(5, "FloorYard", 22, 0, 0, 44, 0.1, 36), thing(6, "FloorCapsule", 24, 0, 0, 48, 0.1, 36),
	thing(1, "OfficeWindowSide", -276, -150, 30, 526, 420, 20, false, 90), thing(6, "OfficeWindowSide", 324, -150, 30, 526, 420, 20, false, -90), -- the office behind the desk
} :: { Thing }
for i = 1, #Course.Rooms - 1 do -- both sides of each door, and over it
	local long, one, other = Course.Rooms[i].long, if i % 2 == 0 then "DividerA" else "DividerB", if i % 2 == 0 then "DividerB" else "DividerA"
	table.insert(Course.Things, thing(i, one, long, 0, -11, 1.4, 12.4, 14.2))
	table.insert(Course.Things, thing(i, other, long, 0, 11, 1.4, 12.4, 14.2, false, 180))
	table.insert(Course.Things, thing(i, "DoorTop", long, Course.Door.High, 0, 1.4, 3.3, 10.2))
end
for _, item in Course.Things do
	item.glass = string.find(item.piece, "^Divider") ~= nil or item.piece == "DoorTop" or string.find(item.piece, "^Wall") ~= nil and item.size.Y == Course.High.Back
end

-- Over the whole course, and around it. at is measured from the start of the course.
Course.Scenery = {
	{ piece = "Banner", at = V(150, 21, -18.5), size = V(44, 8, 1) },
	{ piece = "Lantern", at = V(60, 19, -17), size = V(5, 7, 5) }, { piece = "Lantern", at = V(110, 19, -17), size = V(5, 7, 5) }, { piece = "Lantern", at = V(196, 19, -17), size = V(5, 7, 5) }, { piece = "Lantern", at = V(236, 19, -17), size = V(5, 7, 5) },
	{ piece = "LanternString", at = V(146, 12, -17), size = V(292, 16, 2) }, -- what the lanterns and the banner hang from
	{ piece = "DeskPencil", at = V(40, -9, 62), size = V(60, 6, 6) }, { piece = "DeskTape", at = V(250, -9, 58), size = V(26, 12, 26) }, { piece = "DeskMug", at = V(270, -9, -70), size = V(26, 32, 22) },
	{ piece = "DeskBooks", at = V(225, -9, -75), size = V(50, 26, 32) }, { piece = "DeskLamp", at = V(-34, -9, -58), size = V(40, 70, 40) },
	{ piece = "BoxFront", at = V(146, -9, 18.5), size = V(292, 13.5, 1.4), glass = true }, { piece = "BoxTop", at = V(146, 16, -21.25), size = V(292, 2.5, 7), glass = true },
	{ piece = "BoxEndLeft", at = V(-0.5, -9, 0), size = V(1.6, 27.5, 38.4), glass = true }, { piece = "BoxEndRight", at = V(292.5, -9, 0), size = V(1.6, 27.5, 38.4), glass = true },
	{ piece = "OfficeWindow", at = V(146, -150, -240), size = V(846, 420, 20) },
} :: { { piece: string, at: Vector3, size: Vector3, glass: boolean? } }
Course.Desk = { at = V(146, -11, 0), size = V(640, 4, 300) } -- the table top under everything

-- From the middle of a room to the whole course.
function Course.place(room: number, at: Vector3): Vector3
	return V(Course.Starts[room] + at.X, at.Y, at.Z)
end

function Course.anchor(name: string): Vector3
	local anchor = Course.Anchors[name]
	return Course.place(anchor.room, anchor.at)
end

function Course.origin(copy: number): Vector3 -- copy: 1, 2, 3 ...
	return V((copy - 1) % Course.PerRow * Course.Apart, 200, (copy - 1) // Course.PerRow * Course.Apart)
end

-- In which room is this x, 1 to 6.
function Course.roomAt(x: number): number
	for i = #Course.Rooms, 1, -1 do
		if x >= Course.Starts[i] then
			return i
		end
	end
	return 1
end

-- Where a thing comes to lie when it is dropped here: on the floor of this room, out of the walls and out of everything solid, and in front
-- of the counter, never behind it.
function Course.lay(room: number, at: Vector3): Vector3
	local long, side = Course.Rooms[room].long, Course.Wide / 2
	local x, z = math.clamp(at.X - Course.Starts[room], 3, long - 3), math.clamp(at.Z, -side + 7, side - 3)
	for _, item in Course.Things do
		if item.solid and item.room == room then
			local halfX, halfZ = item.size.X / 2 + 1, item.size.Z / 2 + 1
			local dx, dz = x - item.at.X, z - item.at.Z
			if math.abs(dx) < halfX and math.abs(dz) < halfZ then
				z = item.at.Z + halfZ -- towards the front, where there is always room
			end
		end
	end
	return Course.place(room, V(x, 0, z))
end

-- Walls, doors, rims and the invisible edge. Doors are called Door1 to Door5 and stand at the end of that room.
function Course.walls(): { Wall }
	local list: { Wall } = {}
	local half, air = Course.Wide / 2, Course.High.Air
	local function add(name: string, from: Vector3, to: Vector3, shown: boolean, color: string?)
		table.insert(list, { name = name, at = (from + to) / 2, size = to - from, shown = shown, color = color })
	end
	local door, high = Course.Door, Course.High
	for i, room in Course.Rooms do
		local a, b = Course.Starts[i], Course.Starts[i] + room.long
		add("Floor", V(a, -1, -half), V(b, 0, half), true, room.floor)
		add("Back", V(a, 0, -half - 1), V(b, high.Back, -half), true, room.wall)
		add("Ledge", V(a, high.Back - 0.8, Course.Ledge.Z - Course.Ledge.Deep / 2), V(b, high.Back, -half - 1), true)
		if i < #Course.Rooms then
			for _, side in { -1, 1 } do
				add("Partition", V(b - 0.5, 0, if side < 0 then -half else door.Wide / 2), V(b + 0.5, high.Side, if side < 0 then -door.Wide / 2 else half), true)
			end
			add("Lintel", V(b - 0.5, door.High, -door.Wide / 2), V(b + 0.5, high.Side, door.Wide / 2), true)
			add("Edge", V(b - 0.5, high.Side, -half), V(b + 0.5, air, half), false)
			add(`Door{i}`, V(b - 0.4, 0, -door.Wide / 2), V(b + 0.4, door.High, door.Wide / 2), false)
		end
	end
	add("End", V(-1, 0, -half - 1), V(0, high.Side, half + 1), true)
	add("End", V(Course.Long, 0, -half - 1), V(Course.Long + 1, high.Side, half + 1), true)
	add("Rim", V(0, 0, half), V(Course.Long, high.Front, half + 1), true)
	add("Edge", V(0, high.Front, half), V(Course.Long, air, half + 1), false)
	add("Edge", V(0, high.Back, -half - 1), V(Course.Long, air, -half), false)
	add("Edge", V(-1, high.Side, -half), V(0, air, half), false)
	add("Edge", V(Course.Long, high.Side, -half), V(Course.Long + 1, air, half), false)
	add("Edge", V(0, air, -half), V(Course.Long, air + 1, half), false)
	add("Box", V(0, -9, half), V(Course.Long, 0, half + 1), true)
	return list
end

return Course
