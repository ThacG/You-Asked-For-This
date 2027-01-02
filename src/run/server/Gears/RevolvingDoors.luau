--!strict
-- Two doors for two walls. One stands where somebody looks, the other in the nearest wall beside them. What they do with whoever walks in is
-- in Passage. Nobody ever comes out at the capsule or where there is no way home. A new pair takes the place of the one somebody had before.
local Passage = require(script.Parent.Passage)
local Reach = require(script.Parent.Reach)
local Sight = require(game:GetService("ReplicatedStorage").Run.GearSight)

local RevolvingDoors = {}

local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local INSIDE = 3 -- this close to its middle somebody is in the door
local HIPS, HIGH = 3, 9

local doors = Passage.make({
	kind = "RevolvingDoors", mark = "Doors", out = Sight.Doors.Out, hop = Vector3.new(0, 12, 18),
	inside = function(door, feet, more)
		return ((feet - door.at) * FLAT).Magnitude <= INSIDE + more and math.abs(feet.Y - door.at.Y) < 5
	end,
})

function RevolvingDoors.use(ask: Reach.Ask): string?
	local grade = ask.grade
	local first, second, why = Reach.doors(ask.root.Position, ask.way, grade.range)
	if why or not first or not second then
		return why or "GearFar"
	end
	for _, door in { first, second } do
		if not Reach.safe(door.at, grade.radius) or not Reach.safe(doors.way(door), 1) then
			return "GearHome"
		end
		local feet = Reach.ground(doors.way(door) + UP * 1.5, 3)
		if not feet or not Reach.free(feet + UP * HIPS) or not Reach.home(feet) or not Reach.roomy(door.at + door.face * 1.9, 2.6, HIGH) then
			return "GearRoom"
		end
		for _, other in doors.Pairs do
			for _, there in if other.player == ask.player then {} else other.doors do
				if (there.at - door.at).Magnitude < 2 * grade.radius + 1 then
					return "GearRoom"
				end
			end
		end
	end
	local begins = ask.now + grade.begins
	doors.begin(ask, first, second, begins, begins + grade.lasts)
	return nil
end

RevolvingDoors.step, RevolvingDoors.drop, RevolvingDoors.clear = doors.step, doors.drop, doors.clear

return RevolvingDoors
