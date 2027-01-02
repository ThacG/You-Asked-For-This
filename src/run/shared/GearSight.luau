--!strict
-- What is in the way, and which spot on the ground somebody looks at. The server decides with it, and the client draws its aiming help with
-- the same sums, so the ring is where the thing will land.
local Players = game:GetService("Players")

local Sight = {}

export type Hit = { Position: Vector3, Normal: Vector3, Instance: BasePart }
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
Sight.Eyes = UP * 1.5 -- over the middle of the body

-- The first solid thing on this way. People are in nobody's way.
function Sight.cast(from: Vector3, way: Vector3): Hit?
	local list: { Instance } = {}
	for _, player in Players:GetPlayers() do
		table.insert(list, player.Character :: Instance)
	end
	local params = RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances, params.RespectCanCollide, params.IgnoreWater = Enum.RaycastFilterType.Exclude, list, true, true
	return workspace:Raycast(from, way, params) :: any
end

function Sight.clear(from: Vector3, to: Vector3): boolean
	local way = to - from
	return way.Magnitude < 0.5 or Sight.cast(from, way - way.Unit * 0.5) == nil
end

-- The ground under a point, or nothing when there is none for so many studs.
function Sight.ground(at: Vector3, deep: number): Vector3?
	local hit = Sight.cast(at, UP * -deep)
	return if hit and hit.Normal.Y > 0.5 then hit.Position else nil
end

-- The spot on the ground somebody looks at. On a wall it is the ground in front of it.
function Sight.spot(from: Vector3, way: Vector3, range: number): Vector3?
	local hit = Sight.cast(from, way * range)
	if hit and hit.Normal.Y > 0.6 then
		return hit.Position
	end
	local over = if hit then hit.Position + hit.Normal * FLAT * 2.5 else from + way * range
	if hit and hit.Normal.Y < -0.5 then -- the ceiling
		over -= UP
	end
	return Sight.ground(over, 60)
end

-- Can a staple hold on to this? Not to a ceiling, the edge of the world, or something right in front of the nose. The solid parts inside
-- of models are invisible too, so the edge is told by CanQuery, which every map turns off for it.
Sight.Nose = 7
function Sight.holds(from: Vector3, hit: Hit?): string?
	if not hit or hit.Normal.Y < -0.3 or (hit.Instance.Transparency >= 1 and not hit.Instance.CanQuery) then
		return "GearFar"
	end
	return if (hit.Position - from).Magnitude < Sight.Nose then "GearClose" else nil
end

-- Where the ground ends on the way from here: the last place at this height, or the same spot when it goes on for longer than far.
local function lip(at: Vector3, way: Vector3, far: number): Vector3
	local last = at
	for i = 1, far * 2 do
		local on = at + way * (i / 2)
		local hit = Sight.ground(on + UP * 1.5, 2.7)
		if not hit then
			return last
		end
		last = hit
	end
	return at
end

-- The emergency slide: from the feet to where somebody looks, on the floor, over a gap, down from an edge or up to one. middle: of the body.
-- Gives both ends, or why not.
Sight.Slide = { Least = 8, Steep = 1.15, Ledge = 9, Edge = 8 } -- studs long, rise for each stud, how far an edge may be over the spot on the wall, and how far away the own edge
function Sight.slide(middle: Vector3, way: Vector3, range: number): (Vector3?, Vector3?, string?)
	local flat, from = way * FLAT, middle + Sight.Eyes
	local own = Sight.ground(middle, 12)
	if flat.Magnitude < 0.02 or not own then
		return nil, nil, "GearFar"
	end
	flat = flat.Unit
	local hit, there = Sight.cast(from, way * range), nil :: Vector3?
	if hit and hit.Normal.Y > 0.6 then
		there = hit.Position
	elseif hit and math.abs(hit.Normal.Y) < 0.4 then -- a wall: its upper edge, or its foot
		local out = (hit.Normal * FLAT).Unit
		there = Sight.ground(hit.Position - out * 1.3 + UP * Sight.Slide.Ledge, Sight.Slide.Ledge + 0.5) or Sight.ground(hit.Position + out * 2, 60)
	elseif not hit then
		there = Sight.ground(from + way * range, 60)
	end
	if not there then
		return nil, nil, "GearFar"
	end
	local start = Sight.ground(own + flat * 2.2 + UP * 1.5, 3) or own
	if there.Y < own.Y - 1.5 then -- down: it begins at the edge
		start = lip(own, flat, Sight.Slide.Edge)
	elseif there.Y > own.Y + 1.5 then -- up: it ends at the edge
		there = lip(there, -flat, Sight.Slide.Edge)
	end
	local go = there - start
	local wide = (go * FLAT).Magnitude
	if go.Magnitude < Sight.Slide.Least then
		return start, there, "GearClose"
	elseif go.Magnitude > range + 4 then
		return start, there, "GearFar"
	elseif math.abs(go.Y) > wide * Sight.Slide.Steep then
		return start, there, "GearSteep"
	end
	local side = (go * FLAT).Unit:Cross(UP) * 1.7
	for _, off in { Vector3.zero, side, -side } do
		if not Sight.clear(start + off + UP * 1.2, there + off + UP * 1.2) then
			return start, there, "GearRoom"
		end
	end
	return start, there, nil
end

-- The revolving doors: one where somebody looks, and the other in the nearest wall beside them. A door stands in front of its wall with its
-- back a little inside of it, or on its own where there is none. face: the way out of it.
export type Door = { at: Vector3, face: Vector3 }
Sight.Doors = { Deep = 2.8, Beside = 13, Apart = 12, Radius = 3.7, Out = 5.6, Room = 5.2 } -- from the wall to its middle, how far away the near wall may be, studs between the two, how wide one is, from its middle to where somebody comes out, and how far it stays from whoever puts it there, so that it does not swallow them
local function against(from: Vector3, hit: Hit): Door?
	local flat = hit.Normal * FLAT
	if math.abs(hit.Normal.Y) > 0.35 or (hit.Instance.Transparency >= 1 and not hit.Instance.CanQuery) then
		return nil
	end
	local out = flat.Unit
	local foot = Sight.ground(hit.Position + out * Sight.Doors.Deep, 60)
	local there = foot and foot + UP * 3 - out * (Sight.Doors.Deep + 1)
	if not foot or not there or not Sight.cast(foot + UP * 3, there - (foot + UP * 3)) then -- a wall as far down as the door
		return nil
	end
	return { at = foot, face = out }
end
function Sight.doors(middle: Vector3, way: Vector3, range: number): (Door?, Door?, string?)
	local from, flat = middle + Sight.Eyes, way * FLAT
	flat = if flat.Magnitude > 0.02 then flat.Unit else Vector3.zAxis
	local hit = Sight.cast(from, way * range)
	local first = if hit then against(from, hit) else nil
	if not first then
		local spot = Sight.spot(from, way, range)
		first = if spot then { at = spot, face = -flat } else nil
	end
	if not first then
		return nil, nil, "GearFar"
	elseif ((first.at - middle) * FLAT).Magnitude < Sight.Doors.Apart - 3 then
		return first, nil, "GearClose"
	end
	local own, best, near = Sight.ground(middle, 12), nil :: Door?, math.huge
	for i = 0, 11 do
		local turn = i * math.pi / 6
		local to = flat * math.cos(turn) + flat:Cross(UP) * math.sin(turn)
		local wall = Sight.cast(middle, to * Sight.Doors.Beside)
		local door = if wall then against(from, wall) else nil
		if wall and door and ((door.at - middle) * FLAT).Magnitude < Sight.Doors.Room then -- too close to the wall: a step to the side along it
			local along = door.face:Cross(UP) * (Sight.Doors.Room + 0.6)
			if along:Dot(flat) > 0 then
				along = -along
			end
			door = nil
			for _, aside in { along, -along } do
				local from2 = middle + aside
				local there = if door or not Sight.clear(middle, from2) then nil else Sight.cast(from2, -(wall.Normal * FLAT).Unit * Sight.Doors.Beside)
				door = if there then against(from2 + Sight.Eyes, there) else door
			end
		end
		local far = if wall then (wall.Position - middle).Magnitude + math.max(0, math.cos(turn)) * 4 else 0 -- rather behind or beside than in front
		if door and far < near and (door.at - first.at).Magnitude >= Sight.Doors.Apart and own and math.abs(door.at.Y - own.Y) < 3 then
			best, near = door, far
		end
	end
	for _, turn in if best then {} else { 90, -90, 180 } do
		local side = CFrame.Angles(0, math.rad(turn), 0) * flat
		local foot = Sight.ground(middle + side * 6.5, 7)
		if foot and not best and Sight.clear(middle, middle + side * 9) and (foot - first.at).Magnitude >= Sight.Doors.Apart then
			best = { at = foot, face = -side }
		end
	end
	return first, best, if best then nil else "GearRoom"
end

return Sight
