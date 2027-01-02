--!strict
-- The staff entrance. A grey office door falls down in front of somebody and opens right beside the capsule. For everybody, in both
-- directions, and everybody means monsters too, see Passage. The target can walk in as well, and then the door locks itself behind it.
-- It does not work in the last seconds: nobody may be led away from the capsule while its doors shut.
local CapsuleService = require(script.Parent.Parent.Services.CapsuleService)
local Passage = require(script.Parent.Passage)
local Reach = require(script.Parent.Reach)
local Rules = require(game:GetService("ReplicatedStorage").Run.GearRules)

local StaffEntrance = {}

local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local HIPS, HIGH = 3, 9.5
local AWAY = { 8.5, 7, 5.5 } -- studs in front of whoever calls it
local WIDE, DEEP, BEHIND = 2.1, 1.5, 0.4 -- half the opening, and how far before and behind it somebody is in it
local STEP = 2.5 -- not on a counter and not in a pit
local LAST = 5 -- it is locked this long before the doors of the capsule shut
local SHORT = 6 -- it has to be open for this long at least
local CLOSER = 20 -- and as far away from the capsule as this
-- Where the other one may stand, seen from the capsule's door: to the side and away from it
local BESIDE = { { 10, 9 }, { -10, 9 }, { 12, 13 }, { -12, 13 }, { 8, 15 }, { -8, 15 }, { 0, 17 } }

local doors
doors = Passage.make({
	kind = "StaffEntrance", mark = "Staff", out = 4, hop = Vector3.new(0, 8, 14),
	inside = function(door, feet, more)
		local off = feet - door.at
		local out = (off * FLAT):Dot(door.face)
		return math.abs(off:Dot(door.face:Cross(UP))) <= WIDE + more * 0.5 and out <= DEEP + more and out >= -BEHIND and math.abs(off.Y) < 5
	end,
	prey = function(one, now)
		doors.shut(one, now, false)
	end,
})

local function free(door: Passage.Door, player: Player): boolean
	local feet = Reach.ground(doors.way(door) + UP * 1.5, 3)
	if not feet or not Reach.free(feet + UP * HIPS) or not Reach.home(feet) or not Reach.roomy(door.at + door.face * 1.2, 1.9, HIGH) then
		return false
	end
	for _, other in doors.Pairs do
		for _, there in if other.player == player then {} else other.doors do
			if (there.at - door.at).Magnitude < 6 then
				return false
			end
		end
	end
	return true
end

-- Where it stands at the capsule. nil: everything there is full.
local function beside(player: Player): Passage.Door?
	for _, row in BESIDE do
		local spot = CapsuleService.Threshold * CFrame.new(row[1], 0, row[2])
		local foot = Reach.ground(spot.Position + UP * 2, 5)
		local back = (CapsuleService.Threshold * CFrame.new(0, 0, 3)).Position - spot.Position -- it looks to where the way in is
		local door = if foot then { at = foot, face = (back * FLAT).Unit } else nil
		if door and free(door, player) then
			return door
		end
	end
	return nil
end

function StaffEntrance.use(ask: Reach.Ask): string?
	local grade = ask.grade
	local begins = ask.now + grade.begins
	local left = if Reach.Left then Reach.Left(ask.now) else math.huge
	if left < Rules.Late or left - grade.begins - LAST < SHORT then
		return "GearLocked"
	elseif ((ask.root.Position - CapsuleService.Threshold.Position) * FLAT).Magnitude < CLOSER + 10 then
		return "GearHome" -- it is right there
	end
	local way = ask.way * FLAT
	way = if way.Magnitude > 0.02 then way.Unit else ask.root.CFrame.LookVector
	local own = Reach.ground(ask.root.Position, 7)
	local first: Passage.Door?
	for _, turn in { 0, 35, -35, 75, -75, 180 } do
		local to = CFrame.Angles(0, math.rad(turn), 0) * way
		for _, far in AWAY do
			local spot = ask.root.Position + to * far
			local foot = if not first and Reach.clear(ask.root.Position, spot + to) then Reach.ground(spot + UP, 7) else nil
			local door = if foot then { at = foot, face = -to } else nil
			if door and (not own or math.abs(door.at.Y - own.Y) <= STEP) and Reach.safe(door.at, 2) and free(door, ask.player) then
				first = door
			end
		end
	end
	local second = if first then beside(ask.player) else nil
	if not first or not second then
		return "GearRoom"
	end
	doors.begin(ask, first, second, begins, math.min(begins + grade.lasts, ask.now + left - LAST))
	return nil
end

StaffEntrance.step, StaffEntrance.drop, StaffEntrance.clear = doors.step, doors.drop, doors.clear

return StaffEntrance
