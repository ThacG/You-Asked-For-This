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

return Sight
